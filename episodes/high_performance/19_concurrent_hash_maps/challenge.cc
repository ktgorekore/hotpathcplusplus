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
 * @brief Bare-metal multi-core forensic runner for Episode 19 ("Concurrent Hash
 *        Maps on 16 Cores").
 *
 * Executes deterministic, core-pinned (`CCD 0` `CPUs 0..7` & `CCD 0+1` `CPUs
 * 0..15`) experiments across `CloudEdgeGateway`:
 *   - `story1_scaling`: `1T, 2T, 4T, 8T, 16T` across Uniform, YCSB Zipfian
 *     (`s = 0.99`), and Viral Single-Tenant Surge (`25%` hot key) on `524,288`
 *     (`512K`) aged `64B` policies (`95%` Read / `5%` Write + `20%` 404 miss;
 *     plus `99%` Read / `1%` Write hot-flag stress).
 *   - `story1_hash_control`: Default production hashers vs. identical
 *     `SplitMix64Hasher` across all C++ contenders at `16T`.
 *   - `story1_intern_append`: `95%` Read / `5%` Insert / `0%` Erase Metric-Tag
 *     Interning showcasing `tbb::concurrent_unordered_map` (Shalev-Shavit
 *     split-ordered list).
 *   - `story2_churn`: `1T, 4T, 8T, 16T` `50%` Read (`40%` lookup + `10%`
 *     in-place quota update) / `25%` Insert / `25%` Erase across `524,288`
 *     aged `64B` sessions (Uniform & Zipfian `s = 0.99`).
 *   - `story2_large256b`: `256B` `RichSessionProfile` comparing inline
 *     `boost::concurrent_flat_map` vs. `boost::concurrent_node_map` and
 *     `folly::ConcurrentHashMapSIMD`.
 *   - `story2_resize_tail`: Unreserved concurrent growth (`1,024 -> 524,288`
 *     entries across 16 threads) recording per-insert `p50`, `p99`, `p99.9`,
 *     and `Max` latency.
 *   - `story2_oversubscribe32t`: `16T` physical cores vs. `32T` oversubscribed
 *     threads comparing spinlock vs. futex behavior.
 *   - `story3_shared_nothing`: `RcuSnapshotDirectory` (`99.9%` Read + writer
 *     copy cost) and `ShardPerCoreSessionEngine` across Key-Affine Local
 *     Routing, Unrouted Cross-Core SPSC Mesh, and Viral Hot-Key Skew.
 *   - `rss_isolated`: Single-engine `VmRSS` delta for `1,000,000` `64B`
 *     entries in a fresh OS process.
 *   - `perf_single`: Single-engine steady-state 16-core run for unmultiplexed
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

ABSL_FLAG(std::string, mode, "story1_scaling", "Forensic mode to execute.");
ABSL_FLAG(std::string, engine, "boost_flat",
          "Engine selector for rss_isolated / perf_single.");
ABSL_FLAG(std::string, workload, "s1_zipf",
          "Workload selector for perf_single: s1_unif | s1_zipf | s1_viral | "
          "s2_churn | s3_local.");
ABSL_FLAG(int, iters, 3, "Number of timed repetitions (takes median).");
ABSL_FLAG(std::size_t, keys, 524288,
          "Initial map population (default 524,288 = 32 MiB raw 64B payload).");
ABSL_FLAG(std::size_t, ops_per_thread, 250000,
          "Operations executed per worker thread.");

namespace hotpath::episode19 {
namespace {

/**
 * @brief Executes `fn` for `max(1, iters)` trials and returns the trial with
 *        the median throughput (`million_ops_per_sec`).
 * @tparam Fn Callable returning `WorkloadRunMetrics`.
 * @param iters Requested trial count (clamped to `>= 1`).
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
    case KeySkewMode::kViralSingleKey25Pct:
      return "Viral_25pct";
  }
  return "Unknown";
}

/**
 * @brief Runs Story 1 policy directory scaling (`1T..16T`) across Uniform,
 *        YCSB Zipfian `s = 0.99`, and Viral `25%` single-key surge regimes.
 * @param num_keys Initial aged policy entry count.
 * @param ops_per_thread Operations executed by each worker thread.
 * @param iters Timed trial count per engine (reports median).
 */
void RunStory1Scaling(std::size_t num_keys, std::size_t ops_per_thread,
                      int iters) {
  const std::array<std::size_t, 5> thread_counts = {1, 2, 4, 8, 16};
  const std::array<KeySkewMode, 3> skews = {
      KeySkewMode::kUniform,
      KeySkewMode::kZipfian099,
      KeySkewMode::kViralSingleKey25Pct,
  };

  for (KeySkewMode skew : skews) {
    const std::uint32_t write_pct =
        (skew == KeySkewMode::kViralSingleKey25Pct) ? 1U : 5U;
    absl::PrintF(
        "\n=== STORY 1 POLICY DIRECTORY (%s, %uR/%uW, keys=%zu, ops/T=%zu) "
        "===\n",
        SkewLabel(skew), 100U - write_pct, write_pct, num_keys, ops_per_thread);
    absl::PrintF("%-26s | %9s | %9s | %9s | %9s | %9s\n", "Engine", "1T (M/s)",
                 "2T (M/s)", "4T (M/s)", "8T CCD0", "16T 2CCD");
    absl::PrintF("%s\n", std::string(86, '-'));

    // Pre-build traces for each thread count once so all engines execute the
    // exact same instruction trace.
    std::array<std::vector<std::vector<PolicyTraceOp>>, 5> traces_by_tc;
    for (std::size_t idx = 0; idx < thread_counts.size(); ++idx) {
      traces_by_tc[idx] = BuildPolicyTraces(thread_counts[idx], ops_per_thread,
                                            num_keys, skew, write_pct);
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

    bench_engine("std_umap_shared_mtx", [&]() {
      return std::make_unique<
          StdUnorderedSharedMutexMap<TenantPolicyKey, FeaturePolicyValue>>(
          num_keys * 2);
    });
    bench_engine("absl_flat_shared_mtx", [&]() {
      return std::make_unique<
          LockedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, true>>(
          num_keys * 2);
    });
    bench_engine("absl_flat_excl_mtx", [&]() {
      return std::make_unique<
          LockedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, false>>(
          num_keys * 2);
    });
    bench_engine("sharded64_absl_mtx", [&]() {
      return std::make_unique<
          ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 64, false>>(
          num_keys * 2);
    });
    bench_engine("sharded256_absl_mtx", [&]() {
      return std::make_unique<
          ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 256, false>>(
          num_keys * 2);
    });
    bench_engine("sharded256_absl_rwmtx", [&]() {
      return std::make_unique<
          ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 256, true>>(
          num_keys * 2);
    });
    bench_engine("tbb_concurrent_hash_map", [&]() {
      return std::make_unique<
          TbbConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue>>(
          num_keys * 2);
    });
    bench_engine("boost_concurrent_flat", [&]() {
      return std::make_unique<
          BoostConcurrentFlatMapAdapter<TenantPolicyKey, FeaturePolicyValue>>(
          num_keys * 2);
    });
    bench_engine("folly_chm_bucket", [&]() {
      return std::make_unique<FollyConcurrentHashMapAdapter<
          TenantPolicyKey, FeaturePolicyValue, false>>(num_keys * 2);
    });
    bench_engine("folly_chm_simd", [&]() {
      return std::make_unique<FollyConcurrentHashMapAdapter<
          TenantPolicyKey, FeaturePolicyValue, true>>(num_keys * 2);
    });
  }
}

/**
 * @brief Compares each contender's default production hasher against a shared
 *        `SplitMix64Hasher` at `16T` under YCSB Zipfian `s = 0.99`.
 * @param num_keys Initial aged policy entry count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per configuration (reports median).
 */
void RunStory1HashControl(std::size_t num_keys, std::size_t ops_per_thread,
                          int iters) {
  absl::PrintF(
      "\n=== STORY 1 NORMALIZED HASH CONTROL (16T, Zipf_s0.99, keys=%zu) ===\n",
      num_keys);
  const auto traces = BuildPolicyTraces(16, ops_per_thread, num_keys,
                                        KeySkewMode::kZipfian099, 5);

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
            ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 256, false,
                               absl::Hash<TenantPolicyKey>>>(num_keys * 2);
      },
      [&]() {
        return std::make_unique<ShardedAbslFlatMap<
            TenantPolicyKey, FeaturePolicyValue, 256, false, SplitMix64Hasher>>(
            num_keys * 2);
      });
  run_pair(
      "tbb_concurrent_hash_map",
      [&]() {
        return std::make_unique<TbbConcurrentHashMapAdapter<
            TenantPolicyKey, FeaturePolicyValue, std::hash<TenantPolicyKey>>>(
            num_keys * 2);
      },
      [&]() {
        return std::make_unique<TbbConcurrentHashMapAdapter<
            TenantPolicyKey, FeaturePolicyValue, SplitMix64Hasher>>(num_keys *
                                                                    2);
      });
  run_pair(
      "boost_concurrent_flat",
      [&]() {
        return std::make_unique<BoostConcurrentFlatMapAdapter<
            TenantPolicyKey, FeaturePolicyValue, boost::hash<TenantPolicyKey>>>(
            num_keys * 2);
      },
      [&]() {
        return std::make_unique<BoostConcurrentFlatMapAdapter<
            TenantPolicyKey, FeaturePolicyValue, SplitMix64Hasher>>(num_keys *
                                                                    2);
      });
  run_pair(
      "folly_chm_simd",
      [&]() {
        return std::make_unique<
            FollyConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue,
                                          true, std::hash<TenantPolicyKey>>>(
            num_keys * 2);
      },
      [&]() {
        return std::make_unique<FollyConcurrentHashMapAdapter<
            TenantPolicyKey, FeaturePolicyValue, true, SplitMix64Hasher>>(
            num_keys * 2);
      });
}

/**
 * @brief Runs the Story 1B append-only (`95R/5I/0E`) Metric-Tag Interning
 *        workload comparing `tbb::concurrent_unordered_map` against general
 *        concurrent maps.
 * @param num_keys Initial populated entry count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per engine (reports median).
 */
void RunStory1AppendInterning(std::size_t num_keys, std::size_t ops_per_thread,
                              int iters) {
  absl::PrintF(
      "\n=== STORY 1B APPEND-ONLY METRIC-TAG INTERNING (16T, 95R/5I/0E, "
      "Zipf_s0.99) ===\n");
  const auto traces = BuildPolicyTraces(16, ops_per_thread, num_keys,
                                        KeySkewMode::kZipfian099, 5);

  // TBB concurrent_unordered_map (split-ordered list)
  {
    TbbConcurrentUnorderedMapAdapter<TenantPolicyKey, FeaturePolicyValue> umap(
        num_keys * 2);
    HeapChurnGuard churn;
    for (std::size_t i = 0; i < num_keys; ++i) {
      umap.InsertIfAbsent(MakePolicyKey(i), MakePolicyValue(i));
      churn.InterleaveStep(i);
    }
    churn.ReleaseSetupNoise();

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
            if (op.kind == TraceOpKind::kRead) {
              umap.ReadVisit(op.key, [&](const FeaturePolicyValue& v) {
                acc ^= v.Digest();
              });
            } else {
              umap.InsertIfAbsent(op.key, MakePolicyValue(op.new_rps));
              acc ^= 1ULL;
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
          .final_size = umap.ApproxSize(),
      };
    });
    absl::PrintF("%-26s | 16T Append-Intern: %8.2f M/s (size=%zu)\n",
                 "tbb_concurrent_unordered", m.million_ops_per_sec,
                 m.final_size);
  }

  auto run_ref = [&](const char* label, auto factory) {
    auto map = factory();
    PopulateAgedPolicyMap(*map, num_keys, true);
    const auto m = RunMedian(
        iters, [&]() { return ExecutePolicyWorkload(*map, traces, true); });
    absl::PrintF("%-26s | 16T Append-Intern: %8.2f M/s (size=%zu)\n", label,
                 m.million_ops_per_sec, m.final_size);
    std::fflush(stdout);
  };

  run_ref("tbb_concurrent_hash_map", [&]() {
    return std::make_unique<
        TbbConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue>>(
        num_keys * 2);
  });
  run_ref("boost_concurrent_flat", [&]() {
    return std::make_unique<
        BoostConcurrentFlatMapAdapter<TenantPolicyKey, FeaturePolicyValue>>(
        num_keys * 2);
  });
  run_ref("folly_chm_simd", [&]() {
    return std::make_unique<FollyConcurrentHashMapAdapter<
        TenantPolicyKey, FeaturePolicyValue, true>>(num_keys * 2);
  });
}

/**
 * @brief Runs Story 2 `50R/25I/25E` session eviction churn (`1T..16T`) across
 *        Uniform and YCSB Zipfian `s = 0.99` key distributions.
 * @param num_keys Initial active session count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per engine (reports median).
 */
void RunStory2Churn(std::size_t num_keys, std::size_t ops_per_thread,
                    int iters) {
  const std::array<std::size_t, 4> thread_counts = {1, 4, 8, 16};
  const std::array<KeySkewMode, 2> skews = {
      KeySkewMode::kUniform,
      KeySkewMode::kZipfian099,
  };

  for (KeySkewMode skew : skews) {
    absl::PrintF(
        "\n=== STORY 2 SESSION EVICTION CHURN (%s, 50R/25I/25E, init=%zu, "
        "ops/T=%zu) ===\n",
        SkewLabel(skew), num_keys, ops_per_thread);
    absl::PrintF("%-26s | %9s | %9s | %9s | %9s\n", "Engine", "1T (M/s)",
                 "4T (M/s)", "8T CCD0", "16T 2CCD");
    absl::PrintF("%s\n", std::string(74, '-'));

    std::array<std::vector<std::vector<SessionTraceOp>>, 4> traces_by_tc;
    for (std::size_t idx = 0; idx < thread_counts.size(); ++idx) {
      traces_by_tc[idx] = BuildSessionChurnTraces(
          thread_counts[idx], ops_per_thread, num_keys, skew);
    }

    auto bench_engine = [&](const char* label, auto factory) {
      std::array<double, 4> mops{};
      for (std::size_t idx = 0; idx < thread_counts.size(); ++idx) {
        auto map = factory();
        PopulateAgedSessionMap(*map, num_keys, true);
        const auto res = RunMedian(iters, [&]() {
          return ExecuteSessionChurnWorkload(*map, traces_by_tc[idx], true);
        });
        mops[idx] = res.million_ops_per_sec;
      }
      absl::PrintF("%-26s | %9.2f | %9.2f | %9.2f | %9.2f\n", label, mops[0],
                   mops[1], mops[2], mops[3]);
      std::fflush(stdout);
    };

    bench_engine("std_umap_shared_mtx", [&]() {
      return std::make_unique<
          StdUnorderedSharedMutexMap<std::uint64_t, SessionState>>(num_keys *
                                                                   2);
    });
    bench_engine("sharded64_absl_mtx", [&]() {
      return std::make_unique<
          ShardedAbslFlatMap<std::uint64_t, SessionState, 64, false>>(num_keys *
                                                                      2);
    });
    bench_engine("sharded256_absl_mtx", [&]() {
      return std::make_unique<
          ShardedAbslFlatMap<std::uint64_t, SessionState, 256, false>>(
          num_keys * 2);
    });
    bench_engine("tbb_concurrent_hash_map", [&]() {
      return std::make_unique<
          TbbConcurrentHashMapAdapter<std::uint64_t, SessionState>>(num_keys *
                                                                    2);
    });
    bench_engine("boost_concurrent_flat", [&]() {
      return std::make_unique<
          BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState>>(num_keys *
                                                                      2);
    });
    bench_engine("boost_concurrent_node", [&]() {
      return std::make_unique<
          BoostConcurrentNodeMapAdapter<std::uint64_t, SessionState>>(num_keys *
                                                                      2);
    });
    bench_engine("folly_chm_bucket", [&]() {
      return std::make_unique<
          FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, false>>(
          num_keys * 2);
    });
    bench_engine("folly_chm_simd", [&]() {
      return std::make_unique<
          FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true>>(
          num_keys * 2);
    });
  }
}

/**
 * @brief Runs Story 2B `256B` `RichSessionProfile` churn (`16T` Uniform),
 *        comparing inline open addressing vs. node-allocated concurrent maps.
 * @param num_keys Initial active session count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per engine (reports median).
 */
void RunStory2Large256B(std::size_t num_keys, std::size_t ops_per_thread,
                        int iters) {
  absl::PrintF(
      "\n=== STORY 2B LARGE 256B SESSION PROFILE CHURN (16T, Uniform, "
      "init=%zu) ===\n",
      num_keys);
  const auto traces = BuildSessionChurnTraces(16, ops_per_thread, num_keys,
                                              KeySkewMode::kUniform);

  auto run_rich = [&](const char* label, auto factory) {
    auto map = factory();
    const std::size_t rss_before = ReadProcessVmRssBytes();
    HeapChurnGuard churn;
    for (std::size_t i = 0; i < num_keys; ++i) {
      map->Upsert(MakeSessionKey(i), MakeRichSessionValue(i));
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
                map->ReadVisit(op.key, [&](const RichSessionProfile& r) {
                  acc ^= r.Digest();
                });
                break;
              case TraceOpKind::kUpdateQuotaInPlace:
                map->UpdateInPlace(op.key, [&](RichSessionProfile& r) {
                  ++r.core.requests_served;
                  acc ^= r.core.requests_served;
                });
                break;
              case TraceOpKind::kUpsert:
                map->Upsert(op.key, MakeRichSessionValue(op.arg));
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
    return std::make_unique<
        BoostConcurrentFlatMapAdapter<std::uint64_t, RichSessionProfile>>(
        num_keys * 2);
  });
  run_rich("boost_concurrent_node_256B", [&]() {
    return std::make_unique<
        BoostConcurrentNodeMapAdapter<std::uint64_t, RichSessionProfile>>(
        num_keys * 2);
  });
  run_rich("folly_chm_simd_256B", [&]() {
    return std::make_unique<
        FollyConcurrentHashMapAdapter<std::uint64_t, RichSessionProfile, true>>(
        num_keys * 2);
  });
}

/**
 * @brief Runs Story 2C unreserved `16T` concurrent growth (`64 -> 1,048,576`)
 *        recording per-insert `p50`, `p99`, `p99.9`, and `Max` tail latency.
 */
void RunStory2ResizeTail() {
  constexpr std::size_t kThreads = 16;
  constexpr std::size_t kInsertsPerThread = 65536;  // 1,048,576 total inserts
  absl::PrintF(
      "\n=== STORY 2C UNRESERVED CONCURRENT RESIZE TAIL LATENCY (16T, "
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
          const std::uint64_t key = MakeSessionKey(base + i);
          const SessionState val = MakeSessionValue(base + i);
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
        ShardedAbslFlatMap<std::uint64_t, SessionState, 256, false>>(64);
  });
  measure_growth("tbb_concurrent_hash_map", []() {
    return std::make_unique<
        TbbConcurrentHashMapAdapter<std::uint64_t, SessionState>>(64);
  });
  measure_growth("boost_concurrent_flat", []() {
    return std::make_unique<
        BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState>>(64);
  });
  measure_growth("folly_chm_simd", []() {
    return std::make_unique<
        FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true>>(64);
  });
}

/**
 * @brief Runs Story 2D comparing `16T` physical cores vs. `32T` SMT vs.
 *        `32T` oversubscribed onto `16` physical cores (`CPUs 0..15`).
 * @param num_keys Initial active session count.
 * @param ops_per_thread Operations executed per worker thread at `16T`.
 * @param iters Timed trial count per configuration (reports median).
 */
void RunStory2Oversubscription32T(std::size_t num_keys,
                                  std::size_t ops_per_thread, int iters) {
  absl::PrintF(
      "\n=== STORY 2D 16T PHYSICAL vs 32T SMT/OVERSUBSCRIBED CHURN "
      "(Zipf_s0.99) ===\n");
  const auto tr16 = BuildSessionChurnTraces(16, ops_per_thread, num_keys,
                                            KeySkewMode::kZipfian099);
  const auto tr32 = BuildSessionChurnTraces(32, ops_per_thread / 2, num_keys,
                                            KeySkewMode::kZipfian099);
  // Also test true 2x CPU oversubscription: 32 threads pinned onto the 16
  // physical cores (0..15) so OS preemption occurs!
  auto run_pinned_mod16 = [](auto& map, const auto& traces) {
    const std::size_t n = traces.size();
    std::barrier bar(static_cast<std::ptrdiff_t>(n + 1));
    std::vector<std::uint64_t> sums(n, 0);
    std::vector<std::thread> ths;
    for (std::size_t t = 0; t < n; ++t) {
      ths.emplace_back([&, t]() {
        PinCurrentThreadToCpu(static_cast<int>(t % 16));
        bar.arrive_and_wait();
        std::uint64_t acc = 0;
        for (const auto& op : traces[t]) {
          switch (op.kind) {
            case TraceOpKind::kRead:
              map.ReadVisit(op.key,
                            [&](const SessionState& s) { acc ^= s.Digest(); });
              break;
            case TraceOpKind::kUpdateQuotaInPlace:
              map.UpdateInPlace(op.key, [&](SessionState& s) {
                ++s.requests_served;
                acc ^= s.requests_served;
              });
              break;
            case TraceOpKind::kUpsert:
              map.Upsert(op.key, MakeSessionValue(op.arg));
              acc ^= 1ULL;
              break;
            case TraceOpKind::kErase:
              if (map.Erase(op.key)) acc ^= 2ULL;
              break;
          }
        }
        sums[t] = acc;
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
        .million_ops_per_sec =
            (static_cast<double>(n * traces[0].size()) / sec) / 1.0e6,
        .checksum = sums[0],
        .final_size = map.ApproxSize(),
    };
  };

  auto check = [&](const char* label, auto factory) {
    auto m16 = factory();
    PopulateAgedSessionMap(*m16, num_keys, true);
    const auto r16 = RunMedian(
        iters, [&]() { return ExecuteSessionChurnWorkload(*m16, tr16, true); });

    auto m32_smt = factory();
    PopulateAgedSessionMap(*m32_smt, num_keys, true);
    const auto r32_smt = RunMedian(iters, [&]() {
      return ExecuteSessionChurnWorkload(*m32_smt, tr32, true);
    });

    auto m32_over = factory();
    PopulateAgedSessionMap(*m32_over, num_keys, true);
    const auto r32_over =
        RunMedian(iters, [&]() { return run_pinned_mod16(*m32_over, tr32); });

    absl::PrintF(
        "%-26s | 16T Phys: %8.2f M/s | 32T SMT: %8.2f M/s | 32T-on-16C Over: "
        "%8.2f M/s\n",
        label, r16.million_ops_per_sec, r32_smt.million_ops_per_sec,
        r32_over.million_ops_per_sec);
    std::fflush(stdout);
  };

  check("sharded256_absl_mtx", [&]() {
    return std::make_unique<
        ShardedAbslFlatMap<std::uint64_t, SessionState, 256, false>>(num_keys *
                                                                     2);
  });
  check("tbb_concurrent_hash_map", [&]() {
    return std::make_unique<
        TbbConcurrentHashMapAdapter<std::uint64_t, SessionState>>(num_keys * 2);
  });
  check("boost_concurrent_flat", [&]() {
    return std::make_unique<
        BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState>>(num_keys *
                                                                    2);
  });
  check("folly_chm_simd", [&]() {
    return std::make_unique<
        FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true>>(
        num_keys * 2);
  });
}

/**
 * @brief Runs Story 3 shared-nothing benchmarks: `RcuSnapshotDirectory` read
 *        throughput + CoW writer latency, and `ShardPerCoreSessionEngine`
 *        (key-affine local, unrouted SPSC mesh, and adversarial 100% 1-key
 *        read burst vs. shared concurrent maps).
 * @param num_keys Initial populated entry count.
 * @param ops_per_thread Operations executed per worker thread.
 * @param iters Timed trial count per configuration (reports median).
 */
void RunStory3SharedNothing(std::size_t num_keys, std::size_t ops_per_thread,
                            int iters) {
  absl::PrintF(
      "\n=== STORY 3A RCU SNAPSHOT DIRECTORY (16T, 99.9R/0.1W Viral "
      "Hot Flag + Writer Cost) ===\n");
  // 99.9% Read (`write_pct = 0` pure hot read + measured writer snapshot cost)
  const auto viral_read_traces = BuildPolicyTraces(
      16, ops_per_thread, 65536, KeySkewMode::kViralSingleKey25Pct, 0);

  {
    RcuSnapshotDirectory<TenantPolicyKey, FeaturePolicyValue> rcu(65536 * 2);
    for (std::size_t i = 0; i < 65536; ++i) {
      rcu.BulkInsertInitial(MakePolicyKey(i), MakePolicyValue(i));
    }
    const auto r_rcu = RunMedian(iters, [&]() {
      return ExecutePolicyWorkload(rcu, viral_read_traces, true);
    });

    // Measure single writer Copy-On-Write update latency at 65,536 vs 524,288
    const auto w0 = std::chrono::steady_clock::now();
    for (int u = 0; u < 20; ++u) {
      rcu.Upsert(MakePolicyKey(u), MakePolicyValue(u + 100));
    }
    const double cow_64k_ms = std::chrono::duration<double, std::milli>(
                                  std::chrono::steady_clock::now() - w0)
                                  .count() /
                              20.0;

    RcuSnapshotDirectory<TenantPolicyKey, FeaturePolicyValue> rcu_large(
        num_keys * 2);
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
        "rcu_snapshot_directory     | 16T Viral Read: %8.2f M/s | CoW Write "
        "(64K): %.2f ms | CoW Write (%zuK): %.2f ms\n",
        r_rcu.million_ops_per_sec, cow_64k_ms, num_keys / 1024, cow_large_ms);
  }

  absl::PrintF(
      "\n=== STORY 3B SHARD-PER-CORE vs SHARED CONCURRENT MAPS (16T, "
      "init=%zu) ===\n",
      num_keys);

  // 1. Key-Affine Routed Local (Uniform Churn 50R/25I/25E)
  {
    const auto raw = BuildSessionChurnTraces(16, ops_per_thread * 2, num_keys,
                                             KeySkewMode::kUniform);
    ShardPerCoreSessionEngine probe_eng(16, 1024);
    std::vector<std::vector<SessionTraceOp>> affine(16);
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
      ShardPerCoreSessionEngine eng(16, num_keys * 2);
      for (std::size_t i = 0; i < num_keys; ++i) {
        eng.SeedInitial(MakeSessionKey(i), MakeSessionValue(i));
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

  // 2. Unrouted SPSC Mesh: Uniform vs. Viral 25% Single-Key Skew vs. Pure
  //    Single-Key Hot Read (where 100% of reads target 1 viral session key!)
  const auto unif_traces = BuildSessionChurnTraces(16, ops_per_thread, num_keys,
                                                   KeySkewMode::kUniform);
  const auto viral_traces = BuildSessionChurnTraces(
      16, ops_per_thread, num_keys, KeySkewMode::kViralSingleKey25Pct);

  std::vector<std::vector<SessionTraceOp>> single_hot_read(
      16, std::vector<SessionTraceOp>(
              ops_per_thread, SessionTraceOp{.key = MakeSessionKey(0),
                                             .arg = 1,
                                             .kind = TraceOpKind::kRead}));

  auto run_mesh = [&](const char* label, const auto& tr) {
    const auto m = RunMedian(iters, [&]() {
      ShardPerCoreSessionEngine eng(16, num_keys * 2);
      for (std::size_t i = 0; i < num_keys; ++i) {
        eng.SeedInitial(MakeSessionKey(i), MakeSessionValue(i));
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
  run_mesh("spc_spsc_mesh_viral25pct", viral_traces);
  run_mesh("spc_spsc_mesh_100pct_1key", single_hot_read);

  // Compare shared concurrent maps on the exact same Viral 25% & 100% 1-Key!
  auto run_shared_skew = [&](const char* label, auto factory) {
    auto m_v = factory();
    PopulateAgedSessionMap(*m_v, num_keys, false);
    const auto rv = RunMedian(iters, [&]() {
      return ExecuteSessionChurnWorkload(*m_v, viral_traces, true);
    });

    auto m_1k = factory();
    PopulateAgedSessionMap(*m_1k, num_keys, false);
    const auto r1k = RunMedian(iters, [&]() {
      return ExecuteSessionChurnWorkload(*m_1k, single_hot_read, true);
    });

    absl::PrintF(
        "%-26s | Viral25pct: %8.2f M/s | 100pct_1Key_Read: %8.2f M/s\n", label,
        rv.million_ops_per_sec, r1k.million_ops_per_sec);
    std::fflush(stdout);
  };

  run_shared_skew("boost_concurrent_flat", [&]() {
    return std::make_unique<
        BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState>>(num_keys *
                                                                    2);
  });
  run_shared_skew("tbb_concurrent_hash_map", [&]() {
    return std::make_unique<
        TbbConcurrentHashMapAdapter<std::uint64_t, SessionState>>(num_keys * 2);
  });
  run_shared_skew("folly_chm_simd", [&]() {
    return std::make_unique<
        FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true>>(
        num_keys * 2);
  });
}

/**
 * @brief Measures isolated `VmRSS` memory footprint delta for inserting
 *        `num_keys` `64B` `SessionState` records into a single selected engine.
 * @param engine Engine identifier (`std_umap`, `sharded256_absl`, `tbb_chm`,
 *        `boost_flat`, `boost_node`, `folly_bucket`, `folly_simd`, or
 *        `shard_per_core`).
 * @param num_keys Number of session records to insert.
 */
void RunIsolatedRssAudit(const std::string& engine, std::size_t num_keys) {
  const std::size_t rss_base = ReadProcessVmRssBytes();
  std::size_t rss_after = rss_base;
  std::size_t sz = 0;

  auto populate_only = [&](auto map_ptr) {
    for (std::size_t i = 0; i < num_keys; ++i) {
      map_ptr->Upsert(MakeSessionKey(i), MakeSessionValue(i));
    }
    rss_after = ReadProcessVmRssBytes();
    sz = map_ptr->ApproxSize();
  };

  if (engine == "std_umap") {
    populate_only(
        std::make_unique<
            StdUnorderedSharedMutexMap<std::uint64_t, SessionState>>(num_keys));
  } else if (engine == "sharded256_absl") {
    populate_only(
        std::make_unique<ShardedAbslFlatMap<std::uint64_t, SessionState, 256>>(
            num_keys));
  } else if (engine == "tbb_chm") {
    populate_only(std::make_unique<
                  TbbConcurrentHashMapAdapter<std::uint64_t, SessionState>>(
        num_keys));
  } else if (engine == "boost_flat") {
    populate_only(std::make_unique<
                  BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState>>(
        num_keys));
  } else if (engine == "boost_node") {
    populate_only(std::make_unique<
                  BoostConcurrentNodeMapAdapter<std::uint64_t, SessionState>>(
        num_keys));
  } else if (engine == "folly_bucket") {
    populate_only(
        std::make_unique<
            FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, false>>(
            num_keys));
  } else if (engine == "folly_simd") {
    populate_only(
        std::make_unique<
            FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true>>(
            num_keys));
  } else if (engine == "shard_per_core") {
    ShardPerCoreSessionEngine spc(16, num_keys);
    for (std::size_t i = 0; i < num_keys; ++i) {
      spc.SeedInitial(MakeSessionKey(i), MakeSessionValue(i));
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
 * @brief Runs a single steady-state `16T` workload for unmultiplexed Linux
 *        `perf stat` hardware PMU capture.
 * @param engine Engine identifier (`absl_shared_mtx`, `sharded256_absl`,
 *        `tbb_chm`, `boost_flat`, `folly_simd`, or `shard_per_core`).
 * @param workload Workload identifier (`s1_unif`, `s1_zipf`, `s1_viral`, or
 *        `s2_churn`).
 * @param num_keys Initial map entry count.
 * @param ops_per_thread Target operations executed per worker thread.
 */
void RunPerfSingle(const std::string& engine, const std::string& workload,
                   std::size_t num_keys, std::size_t ops_per_thread) {
  // Build compact 65,536-op trace per thread rapidly (<15 ms), then repeat
  // across `passes` so 16-core steady-state execution dominates `perf stat`.
  constexpr std::size_t kTraceChunk = 65536;
  const std::size_t passes =
      (engine == "absl_shared_mtx")
          ? 3ULL
          : std::max<std::size_t>(
                1ULL, (ops_per_thread + kTraceChunk - 1) / kTraceChunk);

  if (workload == "s1_unif" || workload == "s1_zipf" ||
      workload == "s1_viral") {
    const KeySkewMode skew =
        (workload == "s1_unif")
            ? KeySkewMode::kUniform
            : ((workload == "s1_zipf") ? KeySkewMode::kZipfian099
                                       : KeySkewMode::kViralSingleKey25Pct);
    const std::uint32_t wp = (workload == "s1_viral") ? 1U : 5U;
    const auto base_traces =
        BuildPolicyTraces(16, kTraceChunk, num_keys, skew, wp);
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
             LockedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, true>>(
          num_keys * 2));
    } else if (engine == "sharded256_absl") {
      exec_p(std::make_unique<
             ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 256>>(
          num_keys * 2));
    } else if (engine == "tbb_chm") {
      exec_p(std::make_unique<
             TbbConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue>>(
          num_keys * 2));
    } else if (engine == "boost_flat") {
      exec_p(std::make_unique<BoostConcurrentFlatMapAdapter<
                 TenantPolicyKey, FeaturePolicyValue>>(num_keys * 2));
    } else if (engine == "folly_simd") {
      exec_p(std::make_unique<FollyConcurrentHashMapAdapter<
                 TenantPolicyKey, FeaturePolicyValue, true>>(num_keys * 2));
    }
    return;
  }

  if (workload == "s2_churn") {
    const auto base_traces = BuildSessionChurnTraces(16, kTraceChunk, num_keys,
                                                     KeySkewMode::kUniform);
    std::vector<std::vector<SessionTraceOp>> traces(16);
    for (std::size_t t = 0; t < 16; ++t) {
      traces[t].reserve(kTraceChunk * passes);
      for (std::size_t p = 0; p < passes; ++p) {
        traces[t].insert(traces[t].end(), base_traces[t].begin(),
                         base_traces[t].end());
      }
    }

    if (engine == "shard_per_core") {
      ShardPerCoreSessionEngine eng(16, num_keys * 2);
      for (std::size_t i = 0; i < num_keys; ++i) {
        eng.SeedInitial(MakeSessionKey(i), MakeSessionValue(i));
      }
      std::vector<std::vector<SessionTraceOp>> affine(16);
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

    auto exec_s = [&](auto map_ptr) {
      PopulateAgedSessionMap(*map_ptr, num_keys, true);
      const auto r = ExecuteSessionChurnWorkload(*map_ptr, traces, true);
      absl::PrintF(
          "PERF_SINGLE | %s | %s | 16T=%.2f M/s | ops=%zu | cs=0x%016llx\n",
          engine, workload, r.million_ops_per_sec, 16ULL * traces[0].size(),
          static_cast<unsigned long long>(r.checksum));
    };

    if (engine == "sharded256_absl") {
      exec_s(std::make_unique<
             ShardedAbslFlatMap<std::uint64_t, SessionState, 256>>(num_keys *
                                                                   2));
    } else if (engine == "tbb_chm") {
      exec_s(std::make_unique<
             TbbConcurrentHashMapAdapter<std::uint64_t, SessionState>>(
          num_keys * 2));
    } else if (engine == "boost_flat") {
      exec_s(std::make_unique<
             BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState>>(
          num_keys * 2));
    } else if (engine == "folly_simd") {
      exec_s(std::make_unique<
             FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true>>(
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

  if (mode == "story1_scaling") {
    hotpath::episode19::RunStory1Scaling(keys, ops, iters);
  } else if (mode == "story1_hash_control") {
    hotpath::episode19::RunStory1HashControl(keys, ops, iters);
  } else if (mode == "story1_intern_append") {
    hotpath::episode19::RunStory1AppendInterning(keys, ops, iters);
  } else if (mode == "story2_churn") {
    hotpath::episode19::RunStory2Churn(keys, ops, iters);
  } else if (mode == "story2_large256b") {
    hotpath::episode19::RunStory2Large256B(keys / 2, ops / 2, iters);
  } else if (mode == "story2_resize_tail") {
    hotpath::episode19::RunStory2ResizeTail();
  } else if (mode == "story2_oversubscribe32t") {
    hotpath::episode19::RunStory2Oversubscription32T(keys, ops, iters);
  } else if (mode == "story3_shared_nothing") {
    hotpath::episode19::RunStory3SharedNothing(keys, ops, iters);
  } else if (mode == "rss_isolated") {
    hotpath::episode19::RunIsolatedRssAudit(absl::GetFlag(FLAGS_engine), keys);
  } else if (mode == "perf_single") {
    hotpath::episode19::RunPerfSingle(absl::GetFlag(FLAGS_engine),
                                      absl::GetFlag(FLAGS_workload), keys, ops);
  } else {
    absl::FPrintF(stderr, "Unknown --mode=%s\n", mode);
    return 1;
  }
  return 0;
}
