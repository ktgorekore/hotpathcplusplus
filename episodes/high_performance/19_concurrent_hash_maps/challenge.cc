// Copyright 2026 Hot Path C++ Authors
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

/**
 * @file challenge.cc
 * @brief Bare-metal multi-core workflow runner for Episode 19 ("Concurrent Hash
 *        Maps on 16 Cores").
 *
 * Executes core-pinned (`CCD 0` `CPUs 0..7` & `CCD 0+1` `CPUs 0..15`)
 * experiments across `CloudEdgeGateway`'s focused contenders:
 *   - `workflow1_route_cache`: Read-through `RoutePolicyCache` scaling (`1T,
 *     2T, 4T, 8T, 16T`) across Uniform, YCSB Zipfian (`s = 0.99`), and Hot
 *     Route Spike (`25%` of lookups hitting one popular tenant route).
 *   - `workflow1_hash_control`: Confirms default production hashers match a
 *     normalized `SplitMix64Hasher` across Abseil, TBB, Boost, and Folly.
 *   - `workflow2_connection_churn`: Per-node `ConnectionRateTable` (`40%` Read,
 *     `10%` in-place token decrement, `25%` new stream insert, `25%` disconnect
 *     erase) across `1T, 4T, 8T, 16T`.
 *   - `workflow2_large256b`: `256B` `ExtendedStreamDiagnostics` comparing
 *     inline `boost::concurrent_flat_map` vs. `boost::concurrent_node_map`.
 *   - `workflow2_resize_tail`: Unreserved concurrent growth (`64 -> 1,048,576`
 *     inserts across 16 threads) recording `p50`, `p99`, `p99.9`, and `Max`
 *     tail latency.
 *   - `workflow4_ownership`: `RcuSnapshotDirectory` (read throughput vs.
 *     Copy-on-Write publish latency) and `ShardPerCoreConnectionEngine`
 *     (key-affine local, unrouted SPSC mesh, and `100%` single-hot-key stress
 *     test vs. shared concurrent maps).
 *   - `rss_isolated`: Single-engine `VmRSS` delta for `1,000,000` `64B`
 *     connection records in a fresh OS process.
 *   - `perf_single`: Single-engine steady-state `16T` pass for unmultiplexed
 *     Linux `perf stat` hardware PMU capture.
 */

#include <algorithm>
#include <array>
#include <barrier>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <functional>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "absl/flags/flag.h"
#include "absl/flags/parse.h"
#include "absl/hash/hash.h"
#include "absl/strings/str_format.h"
#include "boost/container_hash/hash.hpp"
#include "common/concurrent_maps/concurrent_maps.h"

ABSL_FLAG(std::string, mode, "workflow1_route_cache",
          "Workflow benchmark mode to execute.");
ABSL_FLAG(std::string, engine, "boost_flat",
          "Engine selector for rss_isolated / perf_single.");
ABSL_FLAG(std::string, workload, "w1_zipf",
          "Workload selector for perf_single: w1_unif | w1_zipf | w1_hot | "
          "w2_churn.");
ABSL_FLAG(int, iters, 3, "Number of timed repetitions (takes median).");
ABSL_FLAG(std::size_t, keys, 524288,
          "Initial map population (default 524,288 = 32 MiB raw 64B payload).");
ABSL_FLAG(std::size_t, ops_per_thread, 250000,
          "Operations executed per worker thread.");

namespace hotpath::episode19 {
namespace {

/**
 * @brief Executes `fn` for `max(1, iters)` trials and returns the median
 *        throughput sample.
 * @tparam Fn Callable returning `WorkloadRunMetrics`.
 * @param iters Requested trial count.
 * @param fn Trial execution callback.
 * @return Median `WorkloadRunMetrics` sample.
 */
template <typename Fn>
WorkloadRunMetrics RunMedian(int iters, Fn&& fn) {
  const int count = std::max(1, iters);
  std::vector<WorkloadRunMetrics> runs;
  runs.reserve(static_cast<std::size_t>(count));
  for (int i = 0; i < count; ++i) {
    runs.push_back(fn());
  }
  std::sort(runs.begin(), runs.end(),
            [](const WorkloadRunMetrics& a, const WorkloadRunMetrics& b) {
              return a.million_ops_per_sec < b.million_ops_per_sec;
            });
  return runs[runs.size() / 2];
}

/**
 * @brief Maps a `KeySkewMode` enum value to its table header label.
 * @param s Skew regime enum value.
 * @return Null-terminated human-readable label.
 */
const char* SkewLabel(KeySkewMode s) {
  switch (s) {
    case KeySkewMode::kUniform:
      return "Uniform";
    case KeySkewMode::kZipfian099:
      return "Zipf_s0.99";
    case KeySkewMode::kHotRoute25Pct:
      return "HotRoute_25pct";
  }
  return "Unknown";
}

/**
 * @brief Runs Workflow 1 (`RoutePolicyCache`) scaling (`1T..16T`) across our
 *        focused contender set (`std::shared_mutex`, `std::mutex`, 256-Shard
 *        Abseil, `oneTBB`, `Boost concurrent_flat_map`, and `Folly SIMD`).
 * @param num_keys Initial aged policy entry count.
 * @param ops_per_thread Operations executed by each worker thread.
 * @param iters Timed trial count per engine (reports median).
 */
void RunWorkflow1RouteCache(std::size_t num_keys, std::size_t ops_per_thread,
                            int iters) {
  const std::array<std::size_t, 5> thread_counts = {1, 2, 4, 8, 16};
  const std::array<KeySkewMode, 3> skews = {
      KeySkewMode::kUniform,
      KeySkewMode::kZipfian099,
      KeySkewMode::kHotRoute25Pct,
  };

  for (KeySkewMode skew : skews) {
    const std::uint32_t write_pct =
        (skew == KeySkewMode::kHotRoute25Pct) ? 1U : 5U;
    absl::PrintF(
        "\n=== WORKFLOW 1 ROUTE POLICY CACHE (%s, %uR/%uW, keys=%zu, "
        "ops/T=%zu) ===\n",
        SkewLabel(skew), 100U - write_pct, write_pct, num_keys, ops_per_thread);
    absl::PrintF("%-26s | %9s | %9s | %9s | %9s | %9s\n", "Engine", "1T (M/s)",
                 "2T (M/s)", "4T (M/s)", "8T CCD0", "16T 2CCD");
    absl::PrintF("%s\n", std::string(86, '-'));

    std::array<std::vector<std::vector<PolicyTraceOp>>, 5> traces_by_tc;
    for (std::size_t idx = 0; idx < thread_counts.size(); ++idx) {
      traces_by_tc[idx] = BuildPolicyTraces(PolicyTraceOptions{
          .num_threads = thread_counts[idx],
          .ops_per_thread = ops_per_thread,
          .num_keys = num_keys,
          .skew = skew,
          .write_pct = write_pct,
      });
    }

    auto bench_engine = [&](const char* label, auto factory) {
      std::array<double, 5> mops{};
      for (std::size_t idx = 0; idx < thread_counts.size(); ++idx) {
        auto map = factory();
        PopulateAgedPolicyMap(*map, num_keys, /*age_heap=*/true);
        const auto res = RunMedian(iters, [&]() {
          return ExecutePolicyWorkload(*map, traces_by_tc[idx],
                                       /*pin_cores=*/true);
        });
        mops[idx] = res.million_ops_per_sec;
      }
      absl::PrintF("%-26s | %9.2f | %9.2f | %9.2f | %9.2f | %9.2f\n", label,
                   mops[0], mops[1], mops[2], mops[3], mops[4]);
      std::fflush(stdout);
    };

    bench_engine("absl_flat_shared_mtx", [&]() {
      return std::make_unique<
          LockedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, true>>(num_keys *
                                                                     2);
    });
    bench_engine("absl_flat_excl_mtx", [&]() {
      return std::make_unique<
          LockedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, false>>(num_keys *
                                                                      2);
    });
    bench_engine("sharded256_absl_mtx", [&]() {
      return std::make_unique<
          ShardedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, 256, false>>(
          num_keys * 2);
    });
    bench_engine("tbb_concurrent_hash_map", [&]() {
      return std::make_unique<
          TbbConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>>(
          num_keys * 2);
    });
    bench_engine("boost_concurrent_flat", [&]() {
      return std::make_unique<
          BoostConcurrentFlatMapAdapter<RoutePolicyKey, RoutePolicyValue>>(
          num_keys * 2);
    });
    bench_engine("folly_chm_simd", [&]() {
      return std::make_unique<
          FollyConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>>(
          num_keys * 2);
    });
  }
}

/**
 * @brief Compares each contender's default production hasher against an
 *        identical `SplitMix64Hasher` at `16T` under YCSB Zipfian `s = 0.99`.
 * @param num_keys Initial aged policy entry count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per configuration (reports median).
 */
void RunWorkflow1HashControl(std::size_t num_keys, std::size_t ops_per_thread,
                             int iters) {
  absl::PrintF(
      "\n=== WORKFLOW 1 NORMALIZED HASH CONTROL (16T, Zipf_s0.99, keys=%zu) "
      "===\n",
      num_keys);
  static constexpr std::size_t kMaxWorkers = 16;
  const auto traces = BuildPolicyTraces(PolicyTraceOptions{
      .num_threads = kMaxWorkers,
      .ops_per_thread = ops_per_thread,
      .num_keys = num_keys,
      .skew = KeySkewMode::kZipfian099,
      .write_pct = kDefaultPolicyWritePct,
  });

  auto run_pair = [&](const char* name, auto def_factory, auto norm_factory) {
    auto m_def = def_factory();
    PopulateAgedPolicyMap(*m_def, num_keys, true);
    const auto r_def = RunMedian(
        iters, [&]() { return ExecutePolicyWorkload(*m_def, traces, true); });

    auto m_norm = norm_factory();
    PopulateAgedPolicyMap(*m_norm, num_keys, true);
    const auto r_norm = RunMedian(
        iters, [&]() { return ExecutePolicyWorkload(*m_norm, traces, true); });

    absl::PrintF("%-26s | DefaultHasher: %8.2f M/s | SplitMix64: %8.2f M/s\n",
                 name, r_def.million_ops_per_sec, r_norm.million_ops_per_sec);
    std::fflush(stdout);
  };

  run_pair(
      "sharded256_absl_mtx",
      [&]() {
        return std::make_unique<
            ShardedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, 256, false,
                               absl::Hash<RoutePolicyKey>>>(num_keys * 2);
      },
      [&]() {
        return std::make_unique<ShardedAbslFlatMap<
            RoutePolicyKey, RoutePolicyValue, 256, false, SplitMix64Hasher>>(
            num_keys * 2);
      });
  run_pair(
      "tbb_concurrent_hash_map",
      [&]() {
        return std::make_unique<TbbConcurrentHashMapAdapter<
            RoutePolicyKey, RoutePolicyValue, std::hash<RoutePolicyKey>>>(
            num_keys * 2);
      },
      [&]() {
        return std::make_unique<TbbConcurrentHashMapAdapter<
            RoutePolicyKey, RoutePolicyValue, SplitMix64Hasher>>(num_keys * 2);
      });
  run_pair(
      "boost_concurrent_flat",
      [&]() {
        return std::make_unique<BoostConcurrentFlatMapAdapter<
            RoutePolicyKey, RoutePolicyValue, boost::hash<RoutePolicyKey>>>(
            num_keys * 2);
      },
      [&]() {
        return std::make_unique<BoostConcurrentFlatMapAdapter<
            RoutePolicyKey, RoutePolicyValue, SplitMix64Hasher>>(num_keys * 2);
      });
  run_pair(
      "folly_chm_simd",
      [&]() {
        return std::make_unique<FollyConcurrentHashMapAdapter<
            RoutePolicyKey, RoutePolicyValue, std::hash<RoutePolicyKey>>>(
            num_keys * 2);
      },
      [&]() {
        return std::make_unique<FollyConcurrentHashMapAdapter<
            RoutePolicyKey, RoutePolicyValue, SplitMix64Hasher>>(num_keys * 2);
      });
}

/**
 * @brief Runs Workflow 2 (`ConnectionRateTable` `50R/25I/25E` churn) across
 *        `1T..16T` for Uniform and YCSB Zipfian `s = 0.99` traffic.
 * @param num_keys Initial active connection count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per engine (reports median).
 */
void RunWorkflow2ConnectionChurn(std::size_t num_keys,
                                 std::size_t ops_per_thread, int iters) {
  const std::array<std::size_t, 4> thread_counts = {1, 4, 8, 16};
  const std::array<KeySkewMode, 2> skews = {
      KeySkewMode::kUniform,
      KeySkewMode::kZipfian099,
  };

  for (KeySkewMode skew : skews) {
    absl::PrintF(
        "\n=== WORKFLOW 2 CONNECTION & RATE-LIMIT CHURN (%s, 50R/25I/25E, "
        "init=%zu, ops/T=%zu) ===\n",
        SkewLabel(skew), num_keys, ops_per_thread);
    absl::PrintF("%-26s | %9s | %9s | %9s | %9s\n", "Engine", "1T (M/s)",
                 "4T (M/s)", "8T CCD0", "16T 2CCD");
    absl::PrintF("%s\n", std::string(74, '-'));

    std::array<std::vector<std::vector<ConnectionTraceOp>>, 4> traces_by_tc;
    for (std::size_t idx = 0; idx < thread_counts.size(); ++idx) {
      traces_by_tc[idx] =
          BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
              .num_threads = thread_counts[idx],
              .ops_per_thread = ops_per_thread,
              .initial_keys = num_keys,
              .skew = skew,
          });
    }

    auto bench_engine = [&](const char* label, auto factory) {
      std::array<double, 4> mops{};
      for (std::size_t idx = 0; idx < thread_counts.size(); ++idx) {
        auto map = factory();
        PopulateAgedConnectionMap(*map, num_keys, true);
        const auto res = RunMedian(iters, [&]() {
          return ExecuteConnectionChurnWorkload(*map, traces_by_tc[idx], true);
        });
        mops[idx] = res.million_ops_per_sec;
      }
      absl::PrintF("%-26s | %9.2f | %9.2f | %9.2f | %9.2f\n", label, mops[0],
                   mops[1], mops[2], mops[3]);
      std::fflush(stdout);
    };

    bench_engine("sharded256_absl_mtx", [&]() {
      return std::make_unique<
          ShardedAbslFlatMap<std::uint64_t, ConnectionRateState, 256, false>>(
          num_keys * 2);
    });
    bench_engine("tbb_concurrent_hash_map", [&]() {
      return std::make_unique<
          TbbConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
          num_keys * 2);
    });
    bench_engine("boost_concurrent_flat", [&]() {
      return std::make_unique<
          BoostConcurrentFlatMapAdapter<std::uint64_t, ConnectionRateState>>(
          num_keys * 2);
    });
    bench_engine("boost_concurrent_node", [&]() {
      return std::make_unique<
          BoostConcurrentNodeMapAdapter<std::uint64_t, ConnectionRateState>>(
          num_keys * 2);
    });
    bench_engine("folly_chm_simd", [&]() {
      return std::make_unique<
          FollyConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
          num_keys * 2);
    });
  }
}

/**
 * @brief Runs `256B` `ExtendedStreamDiagnostics` churn (`16T` Uniform),
 *        comparing inline open addressing (`boost::concurrent_flat_map`) vs.
 *        node-allocated `boost::concurrent_node_map`.
 * @param num_keys Initial active connection count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per engine (reports median).
 */
void RunWorkflow2Large256B(std::size_t num_keys, std::size_t ops_per_thread,
                           int iters) {
  absl::PrintF(
      "\n=== WORKFLOW 2B LARGE 256B STREAM DIAGNOSTICS CHURN (16T, Uniform, "
      "init=%zu) ===\n",
      num_keys);
  static constexpr std::size_t kMaxWorkers = 16;
  const auto traces = BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
      .num_threads = kMaxWorkers,
      .ops_per_thread = ops_per_thread,
      .initial_keys = num_keys,
      .skew = KeySkewMode::kUniform,
  });

  auto run_rich = [&](const char* label, auto factory) {
    auto map = factory();
    const std::size_t rss_before = ReadProcessVmRssBytes();
    HeapChurnGuard churn;
    for (std::size_t i = 0; i < num_keys; ++i) {
      map->Upsert(MakeConnectionKey(i), MakeExtendedDiagnosticsValue(i));
      churn.InterleaveStep(i);
    }
    churn.ReleaseSetupNoise();
    const std::size_t rss_after = ReadProcessVmRssBytes();
    const double delta_mib =
        (rss_after > rss_before)
            ? static_cast<double>(rss_after - rss_before) / (1024.0 * 1024.0)
            : 0.0;

    const auto m = RunMedian(iters, [&]() {
      std::barrier start_bar(17);
      std::vector<std::uint64_t> sums(16, 0);
      std::vector<std::thread> ths;
      for (std::size_t t = 0; t < 16; ++t) {
        ths.emplace_back([&, t]() {
          PinCurrentThreadToCpu(static_cast<int>(t));
          start_bar.arrive_and_wait();
          std::uint64_t acc = 0;
          for (const auto& op : traces[t]) {
            switch (op.kind) {
              case TraceOpKind::kRead:
                map->ReadVisit(op.key, [&](const ExtendedStreamDiagnostics& d) {
                  acc ^= d.Digest();
                });
                break;
              case TraceOpKind::kUpdateTokensInPlace:
                map->UpdateInPlace(op.key, [&](ExtendedStreamDiagnostics& d) {
                  ++d.core.packets_forwarded;
                  acc ^= d.core.packets_forwarded;
                });
                break;
              case TraceOpKind::kUpsert:
                map->Upsert(op.key, MakeExtendedDiagnosticsValue(op.arg));
                acc ^= 1ULL;
                break;
              case TraceOpKind::kErase:
                if (map->Erase(op.key)) acc ^= 2ULL;
                break;
            }
          }
          sums[t] = acc;
        });
      }
      start_bar.arrive_and_wait();
      const auto t0 = std::chrono::steady_clock::now();
      for (auto& th : ths) th.join();
      const double sec =
          std::chrono::duration<double>(std::chrono::steady_clock::now() - t0)
              .count();
      std::uint64_t cs = 0;
      for (auto s : sums) cs ^= s;
      return WorkloadRunMetrics{
          .elapsed_sec = sec,
          .million_ops_per_sec = (16.0 * ops_per_thread / sec) / 1.0e6,
          .checksum = cs,
          .final_size = map->ApproxSize(),
      };
    });

    absl::PrintF("%-26s | 16T 256B Churn: %8.2f M/s | Setup Delta ~%6.1f MiB\n",
                 label, m.million_ops_per_sec, delta_mib);
    std::fflush(stdout);
  };

  run_rich("boost_concurrent_flat_256B", [&]() {
    return std::make_unique<BoostConcurrentFlatMapAdapter<
        std::uint64_t, ExtendedStreamDiagnostics>>(num_keys * 2);
  });
  run_rich("boost_concurrent_node_256B", [&]() {
    return std::make_unique<BoostConcurrentNodeMapAdapter<
        std::uint64_t, ExtendedStreamDiagnostics>>(num_keys * 2);
  });
  run_rich("folly_chm_simd_256B", [&]() {
    return std::make_unique<FollyConcurrentHashMapAdapter<
        std::uint64_t, ExtendedStreamDiagnostics>>(num_keys * 2);
  });
}

/**
 * @brief Runs unreserved `16T` concurrent growth (`64 -> 1,048,576`) recording
 *        per-insert `p50`, `p99`, `p99.9`, and `Max` tail latency when a
 *        developer omits `reserve()`.
 */
void RunWorkflow2ResizeTail() {
  constexpr std::size_t kThreads = 16;
  constexpr std::size_t kInsertsPerThread = 65536;  // 1,048,576 total inserts
  absl::PrintF(
      "\n=== WORKFLOW 2C UNRESERVED CONCURRENT RESIZE TAIL LATENCY (16T, "
      "64 -> 1,048,576) ===\n");
  absl::PrintF("%-26s | %9s | %9s | %9s | %9s | %10s\n", "Engine", "M ops/s",
               "p50 (ns)", "p99 (ns)", "p99.9(us)", "Max (us)");
  absl::PrintF("%s\n", std::string(86, '-'));

  auto measure_growth = [&](const char* label, auto factory) {
    auto map = factory();
    std::vector<std::vector<std::uint32_t>> lat_ns(
        kThreads, std::vector<std::uint32_t>(kInsertsPerThread, 0));
    std::barrier start_bar(static_cast<std::ptrdiff_t>(kThreads + 1));
    std::vector<std::thread> ths;

    for (std::size_t t = 0; t < kThreads; ++t) {
      ths.emplace_back([&, t]() {
        PinCurrentThreadToCpu(static_cast<int>(t));
        start_bar.arrive_and_wait();
        const std::size_t base = t * kInsertsPerThread;
        for (std::size_t i = 0; i < kInsertsPerThread; ++i) {
          const std::uint64_t key = MakeConnectionKey(base + i);
          const ConnectionRateState val = MakeConnectionValue(base + i);
          const auto t0 = std::chrono::steady_clock::now();
          map->Upsert(key, val);
          const auto t1 = std::chrono::steady_clock::now();
          const std::int64_t ns =
              std::chrono::duration_cast<std::chrono::nanoseconds>(t1 - t0)
                  .count();
          lat_ns[t][i] = static_cast<std::uint32_t>(
              std::min<std::int64_t>(ns, 2000000000LL));
        }
      });
    }

    start_bar.arrive_and_wait();
    const auto w0 = std::chrono::steady_clock::now();
    for (auto& th : ths) th.join();
    const double sec =
        std::chrono::duration<double>(std::chrono::steady_clock::now() - w0)
            .count();

    std::vector<std::uint32_t> all;
    all.reserve(kThreads * kInsertsPerThread);
    for (const auto& v : lat_ns) {
      all.insert(all.end(), v.begin(), v.end());
    }
    std::sort(all.begin(), all.end());
    const double mops = (static_cast<double>(all.size()) / sec) / 1.0e6;
    const double p50_ns = static_cast<double>(all[all.size() * 50 / 100]);
    const double p99_ns = static_cast<double>(all[all.size() * 99 / 100]);
    const double p999_us =
        static_cast<double>(all[all.size() * 999 / 1000]) / 1000.0;
    const double max_us = static_cast<double>(all.back()) / 1000.0;

    absl::PrintF("%-26s | %9.2f | %9.0f | %9.0f | %9.2f | %10.2f\n", label,
                 mops, p50_ns, p99_ns, p999_us, max_us);
    std::fflush(stdout);
  };

  measure_growth("sharded256_absl_mtx", []() {
    return std::make_unique<
        ShardedAbslFlatMap<std::uint64_t, ConnectionRateState, 256, false>>(64);
  });
  measure_growth("tbb_concurrent_hash_map", []() {
    return std::make_unique<
        TbbConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(64);
  });
  measure_growth("boost_concurrent_flat", []() {
    return std::make_unique<
        BoostConcurrentFlatMapAdapter<std::uint64_t, ConnectionRateState>>(
        64, /*pre_reserve=*/false);
  });
  measure_growth("folly_chm_simd", []() {
    return std::make_unique<
        FollyConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(64);
  });
}

/**
 * @brief Runs Workflow 4 ownership alternatives: `RcuSnapshotDirectory` read
 *        throughput + Copy-on-Write publish latency, and
 *        `ShardPerCoreConnectionEngine` across key-affine local routing,
 *        unrouted SPSC mesh forwarding, and single-hot-key read saturation.
 * @param num_keys Initial populated entry count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per configuration (reports median).
 */
void RunWorkflow4Ownership(std::size_t num_keys, std::size_t ops_per_thread,
                           int iters) {
  absl::PrintF(
      "\n=== WORKFLOW 4A RCU SNAPSHOT DIRECTORY (16T, Hot Route Read + "
      "Copy-on-Write Cost) ===\n");
  static constexpr std::size_t kMaxWorkers = 16;
  static constexpr std::size_t kRcuSmallDirectoryKeys = 65536;
  const auto hot_read_traces = BuildPolicyTraces(PolicyTraceOptions{
      .num_threads = kMaxWorkers,
      .ops_per_thread = ops_per_thread,
      .num_keys = kRcuSmallDirectoryKeys,
      .skew = KeySkewMode::kHotRoute25Pct,
      .write_pct = 0,
  });

  {
    RcuSnapshotDirectory<RoutePolicyKey, RoutePolicyValue> rcu(65536 * 2);
    for (std::size_t i = 0; i < 65536; ++i) {
      rcu.BulkInsertInitial(MakePolicyKey(i), MakePolicyValue(i));
    }
    const auto r_rcu = RunMedian(iters, [&]() {
      return ExecutePolicyWorkload(rcu, hot_read_traces, true);
    });

    const auto w0 = std::chrono::steady_clock::now();
    for (int u = 0; u < 20; ++u) {
      rcu.Upsert(MakePolicyKey(u), MakePolicyValue(u + 100));
    }
    const double cow_64k_ms = std::chrono::duration<double, std::milli>(
                                  std::chrono::steady_clock::now() - w0)
                                  .count() /
                              20.0;

    RcuSnapshotDirectory<RoutePolicyKey, RoutePolicyValue> rcu_large(num_keys *
                                                                     2);
    for (std::size_t i = 0; i < num_keys; ++i) {
      rcu_large.BulkInsertInitial(MakePolicyKey(i), MakePolicyValue(i));
    }
    const auto wl0 = std::chrono::steady_clock::now();
    for (int u = 0; u < 5; ++u) {
      rcu_large.Upsert(MakePolicyKey(u), MakePolicyValue(u + 100));
    }
    const double cow_large_ms = std::chrono::duration<double, std::milli>(
                                    std::chrono::steady_clock::now() - wl0)
                                    .count() /
                                5.0;

    absl::PrintF(
        "rcu_snapshot_directory     | 16T Hot Read: %8.2f M/s | CoW Publish "
        "(64K): %.2f ms | CoW Publish (%zuK): %.2f ms\n",
        r_rcu.million_ops_per_sec, cow_64k_ms, num_keys / 1024, cow_large_ms);
  }

  absl::PrintF(
      "\n=== WORKFLOW 4B SHARD-PER-CORE vs SHARED CONCURRENT MAPS (16T, "
      "init=%zu) ===\n",
      num_keys);

  // 1. Key-Affine Routed Local (Uniform Churn 50R/25I/25E)
  {
    const auto raw = BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
        .num_threads = kMaxWorkers,
        .ops_per_thread = ops_per_thread * 2,
        .initial_keys = num_keys,
        .skew = KeySkewMode::kUniform,
    });
    ShardPerCoreConnectionEngine probe_eng(16, 1024);
    std::vector<std::vector<ConnectionTraceOp>> affine(16);
    for (const auto& vec : raw) {
      for (const auto& op : vec) {
        const std::size_t dst = probe_eng.OwnerCore(op.key);
        if (affine[dst].size() < ops_per_thread) affine[dst].push_back(op);
      }
    }
    for (std::size_t c = 0; c < 16; ++c) {
      while (affine[c].size() < ops_per_thread) {
        affine[c].push_back(affine[c][0]);
      }
    }

    const auto m_local = RunMedian(iters, [&]() {
      ShardPerCoreConnectionEngine eng(16, num_keys * 2);
      for (std::size_t i = 0; i < num_keys; ++i) {
        eng.SeedInitial(MakeConnectionKey(i), MakeConnectionValue(i));
      }
      std::barrier bar(17);
      std::vector<std::uint64_t> sums(16, 0);
      std::vector<std::thread> ths;
      for (std::size_t c = 0; c < 16; ++c) {
        ths.emplace_back([&, c]() {
          PinCurrentThreadToCpu(static_cast<int>(c));
          bar.arrive_and_wait();
          std::uint64_t acc = 0;
          for (const auto& op : affine[c]) {
            acc ^= eng.ExecuteLocalOp(c, op);
          }
          sums[c] = acc;
        });
      }
      bar.arrive_and_wait();
      const auto t0 = std::chrono::steady_clock::now();
      for (auto& th : ths) th.join();
      const double sec =
          std::chrono::duration<double>(std::chrono::steady_clock::now() - t0)
              .count();
      return WorkloadRunMetrics{
          .elapsed_sec = sec,
          .million_ops_per_sec = (16.0 * ops_per_thread / sec) / 1.0e6,
          .checksum = sums[0],
          .final_size = eng.ApproxSize(),
      };
    });
    absl::PrintF(
        "shard_per_core_key_affine  | 16T Uniform 50R/25I/25E: %8.2f M/s "
        "(0 locks, 0 cross-core hops)\n",
        m_local.million_ops_per_sec);
  }

  // 2. Unrouted SPSC Mesh vs. Single-Key Hot Read (where 100% of queries ask
  //    for one hot key across all 16 worker threads)
  const auto unif_traces =
      BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
          .num_threads = kMaxWorkers,
          .ops_per_thread = ops_per_thread,
          .initial_keys = num_keys,
          .skew = KeySkewMode::kUniform,
      });
  const auto hot25_traces =
      BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
          .num_threads = kMaxWorkers,
          .ops_per_thread = ops_per_thread,
          .initial_keys = num_keys,
          .skew = KeySkewMode::kHotRoute25Pct,
      });

  std::vector<std::vector<ConnectionTraceOp>> single_hot_read(
      16, std::vector<ConnectionTraceOp>(
              ops_per_thread, ConnectionTraceOp{.key = MakeConnectionKey(0),
                                                .arg = 1,
                                                .kind = TraceOpKind::kRead}));

  auto run_mesh = [&](const char* label, const auto& tr) {
    const auto m = RunMedian(iters, [&]() {
      ShardPerCoreConnectionEngine eng(16, num_keys * 2);
      for (std::size_t i = 0; i < num_keys; ++i) {
        eng.SeedInitial(MakeConnectionKey(i), MakeConnectionValue(i));
      }
      const auto t0 = std::chrono::steady_clock::now();
      const std::uint64_t cs = eng.RunUnroutedMesh(tr, /*pin_cores=*/true);
      const double sec =
          std::chrono::duration<double>(std::chrono::steady_clock::now() - t0)
              .count();
      return WorkloadRunMetrics{
          .elapsed_sec = sec,
          .million_ops_per_sec = (16.0 * ops_per_thread / sec) / 1.0e6,
          .checksum = cs,
          .final_size = eng.ApproxSize(),
      };
    });
    absl::PrintF("%-26s | %8.2f M/s\n", label, m.million_ops_per_sec);
    std::fflush(stdout);
  };

  run_mesh("spc_spsc_mesh_uniform", unif_traces);
  run_mesh("spc_spsc_mesh_hot25pct", hot25_traces);
  run_mesh("spc_spsc_mesh_100pct_1key", single_hot_read);

  auto run_shared_skew = [&](const char* label, auto factory) {
    auto m_v = factory();
    PopulateAgedConnectionMap(*m_v, num_keys, false);
    const auto rv = RunMedian(iters, [&]() {
      return ExecuteConnectionChurnWorkload(*m_v, hot25_traces, true);
    });

    auto m_1k = factory();
    PopulateAgedConnectionMap(*m_1k, num_keys, false);
    const auto r1k = RunMedian(iters, [&]() {
      return ExecuteConnectionChurnWorkload(*m_1k, single_hot_read, true);
    });

    absl::PrintF("%-26s | Hot25pct: %8.2f M/s | 100pct_1Key_Read: %8.2f M/s\n",
                 label, rv.million_ops_per_sec, r1k.million_ops_per_sec);
    std::fflush(stdout);
  };

  run_shared_skew("boost_concurrent_flat", [&]() {
    return std::make_unique<
        BoostConcurrentFlatMapAdapter<std::uint64_t, ConnectionRateState>>(
        num_keys * 2);
  });
  run_shared_skew("tbb_concurrent_hash_map", [&]() {
    return std::make_unique<
        TbbConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
        num_keys * 2);
  });
  run_shared_skew("folly_chm_simd", [&]() {
    return std::make_unique<
        FollyConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
        num_keys * 2);
  });
}

/**
 * @brief Measures isolated `VmRSS` memory footprint delta for inserting
 *        `num_keys` `64B` `ConnectionRateState` records in a fresh OS process.
 * @param engine Engine identifier (`sharded256_absl`, `tbb_chm`, `boost_flat`,
 *        `boost_node`, `folly_simd`, or `shard_per_core`).
 * @param num_keys Number of connection records to insert.
 */
void RunIsolatedRssAudit(const std::string& engine, std::size_t num_keys) {
  const std::size_t rss_base = ReadProcessVmRssBytes();
  std::size_t rss_after = rss_base;
  std::size_t sz = 0;

  auto populate_only = [&](auto map_ptr) {
    for (std::size_t i = 0; i < num_keys; ++i) {
      map_ptr->Upsert(MakeConnectionKey(i), MakeConnectionValue(i));
    }
    rss_after = ReadProcessVmRssBytes();
    sz = map_ptr->ApproxSize();
  };

  if (engine == "sharded256_absl") {
    populate_only(std::make_unique<
                  ShardedAbslFlatMap<std::uint64_t, ConnectionRateState, 256>>(
        num_keys));
  } else if (engine == "tbb_chm") {
    populate_only(
        std::make_unique<
            TbbConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
            num_keys));
  } else if (engine == "boost_flat") {
    populate_only(
        std::make_unique<
            BoostConcurrentFlatMapAdapter<std::uint64_t, ConnectionRateState>>(
            num_keys));
  } else if (engine == "boost_node") {
    populate_only(
        std::make_unique<
            BoostConcurrentNodeMapAdapter<std::uint64_t, ConnectionRateState>>(
            num_keys));
  } else if (engine == "folly_simd") {
    populate_only(
        std::make_unique<
            FollyConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
            num_keys));
  } else if (engine == "shard_per_core") {
    ShardPerCoreConnectionEngine spc(16, num_keys);
    for (std::size_t i = 0; i < num_keys; ++i) {
      spc.SeedInitial(MakeConnectionKey(i), MakeConnectionValue(i));
    }
    rss_after = ReadProcessVmRssBytes();
    sz = spc.ApproxSize();
  }

  const std::size_t delta =
      (rss_after > rss_base) ? (rss_after - rss_base) : 0ULL;
  const double delta_mib = static_cast<double>(delta) / (1024.0 * 1024.0);
  const double bytes_per_entry =
      (sz > 0) ? (static_cast<double>(delta) / static_cast<double>(sz)) : 0.0;
  absl::PrintF(
      "RSS_AUDIT | %-18s | entries=%zu | delta_mib=%.2f | "
      "bytes_per_entry=%.1f\n",
      engine, sz, delta_mib, bytes_per_entry);
}

/**
 * @struct PerfSingleOptions
 * @brief Cohesive parameters selecting a single `16T` `perf stat` workload.
 */
struct PerfSingleOptions {
  std::string engine;
  std::string workload;
  std::size_t num_keys = 0;
  std::size_t ops_per_thread = 0;
};

/**
 * @brief Runs a single steady-state `16T` workload for unmultiplexed Linux
 *        `perf stat` hardware PMU capture.
 * @param options Engine, workload, initial key count, and ops per thread.
 */
void RunPerfSingle(const PerfSingleOptions& options) {
  static constexpr std::size_t kPerfWorkers = 16;
  constexpr std::size_t kTraceChunk = 65536;
  const std::string& engine = options.engine;
  const std::string& workload = options.workload;
  const std::size_t num_keys = options.num_keys;
  const std::size_t ops_per_thread = options.ops_per_thread;
  const std::size_t passes =
      (engine == "absl_shared_mtx")
          ? 3ULL
          : std::max<std::size_t>(
                1ULL, (ops_per_thread + kTraceChunk - 1) / kTraceChunk);

  if (workload == "w1_unif" || workload == "w1_zipf" || workload == "w1_hot") {
    const KeySkewMode skew =
        (workload == "w1_unif")
            ? KeySkewMode::kUniform
            : ((workload == "w1_zipf") ? KeySkewMode::kZipfian099
                                       : KeySkewMode::kHotRoute25Pct);
    const std::uint32_t wp =
        (workload == "w1_hot") ? 1U : kDefaultPolicyWritePct;
    const auto base_traces = BuildPolicyTraces(PolicyTraceOptions{
        .num_threads = kPerfWorkers,
        .ops_per_thread = kTraceChunk,
        .num_keys = num_keys,
        .skew = skew,
        .write_pct = wp,
    });
    std::vector<std::vector<PolicyTraceOp>> traces(16);
    for (std::size_t t = 0; t < 16; ++t) {
      traces[t].reserve(kTraceChunk * passes);
      for (std::size_t p = 0; p < passes; ++p) {
        traces[t].insert(traces[t].end(), base_traces[t].begin(),
                         base_traces[t].end());
      }
    }

    auto exec_p = [&](auto map_ptr) {
      PopulateAgedPolicyMap(*map_ptr, num_keys, true);
      const auto r = ExecutePolicyWorkload(*map_ptr, traces, true);
      absl::PrintF(
          "PERF_SINGLE | %s | %s | 16T=%.2f M/s | ops=%zu | cs=0x%016llx\n",
          engine, workload, r.million_ops_per_sec, 16ULL * traces[0].size(),
          static_cast<unsigned long long>(r.checksum));
    };

    if (engine == "absl_shared_mtx") {
      exec_p(std::make_unique<
             LockedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, true>>(
          num_keys * 2));
    } else if (engine == "sharded256_absl") {
      exec_p(std::make_unique<
             ShardedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, 256>>(
          num_keys * 2));
    } else if (engine == "tbb_chm") {
      exec_p(std::make_unique<
             TbbConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>>(
          num_keys * 2));
    } else if (engine == "boost_flat") {
      exec_p(std::make_unique<
             BoostConcurrentFlatMapAdapter<RoutePolicyKey, RoutePolicyValue>>(
          num_keys * 2));
    } else if (engine == "folly_simd") {
      exec_p(std::make_unique<
             FollyConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>>(
          num_keys * 2));
    }
    return;
  }

  if (workload == "w2_churn") {
    const auto base_traces =
        BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
            .num_threads = kPerfWorkers,
            .ops_per_thread = kTraceChunk,
            .initial_keys = num_keys,
            .skew = KeySkewMode::kUniform,
        });
    std::vector<std::vector<ConnectionTraceOp>> traces(16);
    for (std::size_t t = 0; t < 16; ++t) {
      traces[t].reserve(kTraceChunk * passes);
      for (std::size_t p = 0; p < passes; ++p) {
        traces[t].insert(traces[t].end(), base_traces[t].begin(),
                         base_traces[t].end());
      }
    }

    if (engine == "shard_per_core") {
      ShardPerCoreConnectionEngine eng(16, num_keys * 2);
      for (std::size_t i = 0; i < num_keys; ++i) {
        eng.SeedInitial(MakeConnectionKey(i), MakeConnectionValue(i));
      }
      std::vector<std::vector<ConnectionTraceOp>> affine(16);
      for (const auto& vec : base_traces) {
        for (const auto& op : vec) {
          affine[eng.OwnerCore(op.key)].push_back(op);
        }
      }
      for (std::size_t c = 0; c < 16; ++c) {
        const auto copy = affine[c];
        affine[c].clear();
        affine[c].reserve(copy.size() * passes);
        for (std::size_t p = 0; p < passes; ++p) {
          affine[c].insert(affine[c].end(), copy.begin(), copy.end());
        }
      }
      std::barrier bar(17);
      std::vector<std::uint64_t> sums(16, 0);
      std::vector<std::thread> ths;
      std::size_t total_ops = 0;
      for (std::size_t c = 0; c < 16; ++c) {
        total_ops += affine[c].size();
        ths.emplace_back([&, c]() {
          PinCurrentThreadToCpu(static_cast<int>(c));
          bar.arrive_and_wait();
          std::uint64_t acc = 0;
          for (const auto& op : affine[c]) {
            acc ^= eng.ExecuteLocalOp(c, op);
          }
          sums[c] = acc;
        });
      }
      bar.arrive_and_wait();
      const auto t0 = std::chrono::steady_clock::now();
      for (auto& th : ths) th.join();
      const double sec =
          std::chrono::duration<double>(std::chrono::steady_clock::now() - t0)
              .count();
      absl::PrintF(
          "PERF_SINGLE | %s | %s | 16T=%.2f M/s | ops=%zu | cs=0x%016llx\n",
          engine, workload, (static_cast<double>(total_ops) / sec) / 1.0e6,
          total_ops, static_cast<unsigned long long>(sums[0]));
      return;
    }

    auto exec_c = [&](auto map_ptr) {
      PopulateAgedConnectionMap(*map_ptr, num_keys, true);
      const auto r = ExecuteConnectionChurnWorkload(*map_ptr, traces, true);
      absl::PrintF(
          "PERF_SINGLE | %s | %s | 16T=%.2f M/s | ops=%zu | cs=0x%016llx\n",
          engine, workload, r.million_ops_per_sec, 16ULL * traces[0].size(),
          static_cast<unsigned long long>(r.checksum));
    };

    if (engine == "sharded256_absl") {
      exec_c(std::make_unique<
             ShardedAbslFlatMap<std::uint64_t, ConnectionRateState, 256>>(
          num_keys * 2));
    } else if (engine == "tbb_chm") {
      exec_c(std::make_unique<
             TbbConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
          num_keys * 2));
    } else if (engine == "boost_flat") {
      exec_c(std::make_unique<
             BoostConcurrentFlatMapAdapter<std::uint64_t, ConnectionRateState>>(
          num_keys * 2));
    } else if (engine == "folly_simd") {
      exec_c(std::make_unique<
             FollyConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>>(
          num_keys * 2));
    }
  }
}

}  // namespace
}  // namespace hotpath::episode19

int main(int argc, char** argv) {
  absl::ParseCommandLine(argc, argv);
  const std::string mode = absl::GetFlag(FLAGS_mode);
  const int iters = absl::GetFlag(FLAGS_iters);
  const std::size_t keys = absl::GetFlag(FLAGS_keys);
  const std::size_t ops = absl::GetFlag(FLAGS_ops_per_thread);

  if (mode == "workflow1_route_cache") {
    hotpath::episode19::RunWorkflow1RouteCache(keys, ops, iters);
  } else if (mode == "workflow1_hash_control") {
    hotpath::episode19::RunWorkflow1HashControl(keys, ops, iters);
  } else if (mode == "workflow2_connection_churn") {
    hotpath::episode19::RunWorkflow2ConnectionChurn(keys, ops, iters);
  } else if (mode == "workflow2_large256b") {
    hotpath::episode19::RunWorkflow2Large256B(keys / 2, ops / 2, iters);
  } else if (mode == "workflow2_resize_tail") {
    hotpath::episode19::RunWorkflow2ResizeTail();
  } else if (mode == "workflow4_ownership") {
    hotpath::episode19::RunWorkflow4Ownership(keys, ops, iters);
  } else if (mode == "rss_isolated") {
    hotpath::episode19::RunIsolatedRssAudit(absl::GetFlag(FLAGS_engine), keys);
  } else if (mode == "perf_single") {
    hotpath::episode19::RunPerfSingle(hotpath::episode19::PerfSingleOptions{
        .engine = absl::GetFlag(FLAGS_engine),
        .workload = absl::GetFlag(FLAGS_workload),
        .num_keys = keys,
        .ops_per_thread = ops,
    });
  } else {
    absl::FPrintF(stderr, "Unknown --mode=%s\n", mode);
    return 1;
  }
  return 0;
}
