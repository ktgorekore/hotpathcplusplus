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
 * @brief Macro-first bare-metal forensic CLI for Episode 20 ("Ordered Maps,
 *        From the CPU Up") evaluating `EventWindowEngine` across the 3 core
 *        ordered designs (`std::map`, `SoaFlatMap` / `BufferedFlatWindow`, and
 *        `absl::btree_map`), Envoy `RingHash` vs. `Maglev`, and Redis `ZSET`
 *        dual-index cancellation trade-offs.
 */

#include <algorithm>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "absl/container/btree_map.h"
#include "absl/flags/flag.h"
#include "absl/flags/parse.h"
#include "absl/strings/str_format.h"
#include "common/ordered_maps/ordered_maps.h"

ABSL_FLAG(std::string, mode, "macro_filter",
          "Forensic mode: macro_filter | envoy_maglev | window_scans | "
          "buffered_vs_live | dual_index_zset | fat_payload_fanout | "
          "cmov_cache_vs_dram | rss_isolated | perf_workload");
ABSL_FLAG(std::string, engine, "std_map",
          "Engine for rss_isolated / perf_workload: std_map | soa_flat | "
          "absl_btree");
ABSL_FLAG(std::string, workload, "window_2048",
          "Workload for perf_workload: window_2048 | dual_index");
ABSL_FLAG(size_t, keys, 1000000, "Number of entries.");
ABSL_FLAG(size_t, ops, 200000, "Number of timed operations.");
ABSL_FLAG(int, iters, 3, "Number of timed passes (median reported).");

namespace hotpath::episode20 {
namespace {

using Clock = std::chrono::steady_clock;

/**
 * @brief Measures median nanoseconds per operation across `iters` passes after
 *        a single warmup run.
 * @tparam Fn Zero-arg callable returning a uint64_t sink checksum.
 * @param iters Timed pass count.
 * @param ops Logical operations executed inside `fn()`.
 * @param fn Workload body.
 * @return Median nanoseconds per logical operation.
 */
template <typename Fn>
double MeasureMedianNsPerOp(int iters, size_t ops, Fn&& fn) {
  std::vector<double> samples;
  samples.reserve(static_cast<size_t>(iters));
  volatile uint64_t warm = fn();
  (void)warm;
  for (int i = 0; i < iters; ++i) {
    const auto t0 = Clock::now();
    volatile uint64_t sink = fn();
    const auto t1 = Clock::now();
    (void)sink;
    const double ns = std::chrono::duration<double, std::nano>(t1 - t0).count();
    samples.push_back(ns / static_cast<double>(ops));
  }
  std::sort(samples.begin(), samples.end());
  return samples[samples.size() / 2];
}

/**
 * @brief Stage 0: Contrasts a once-per-request config lookup (`N=4,096`)
 *        against a `2,048`-event time-window query (`N=524,288` aged) inside a
 *        realistic `2 ms` (`2,000,000 ns`) HTTP/RPC budget across the 3 core
 *        ordered containers.
 * @param iters Timed iterations per measurement.
 */
void RunMacroFilter(int iters) {
  constexpr double kRpcBudgetNs = 2000000.0;  // 2.0 ms realistic service RPC
  constexpr size_t kQueryPool = 65536;
  constexpr size_t kMask = kQueryPool - 1;

  // Part A: Once-per-request config/rule lookup (N = 4,096 aged)
  const auto cfg_keys = GenerateUniqueKeys(4096, 0x2001ULL);
  const auto cfg_q = GenerateWindowQueries(cfg_keys, kQueryPool, 0x9001ULL);
  constexpr size_t kCfgOps = 2000000;

  std::map<uint64_t, ScheduledEvent> cfg_std;
  PopulateAgedTree(
      &cfg_std, TreePopulationOptions{cfg_keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  absl::btree_map<uint64_t, ScheduledEvent> cfg_bt;
  PopulateAgedTree(
      &cfg_bt, TreePopulationOptions{cfg_keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  std::vector<std::pair<uint64_t, ScheduledEvent>> cfg_raw;
  cfg_raw.reserve(4096);
  for (size_t i = 0; i < cfg_keys.size(); ++i) {
    cfg_raw.emplace_back(cfg_keys[i], MakeScheduledEvent(cfg_keys[i], i));
  }
  SoaFlatMap<uint64_t, ScheduledEvent> cfg_flat;
  cfg_flat.BuildFromUnsorted(std::move(cfg_raw));

  const double cfg_std_ns = MeasureMedianNsPerOp(iters, kCfgOps, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < kCfgOps; ++i) {
      auto it = cfg_std.lower_bound(cfg_q[i & kMask]);
      if (it != cfg_std.end()) s += it->second.usage_units;
    }
    return s;
  });
  const double cfg_flat_ns = MeasureMedianNsPerOp(iters, kCfgOps, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < kCfgOps; ++i) {
      const size_t idx = cfg_flat.LowerBoundIndex(cfg_q[i & kMask]);
      if (idx < cfg_flat.size()) s += cfg_flat.values()[idx].usage_units;
    }
    return s;
  });
  const double cfg_bt_ns = MeasureMedianNsPerOp(iters, kCfgOps, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < kCfgOps; ++i) {
      auto it = cfg_bt.lower_bound(cfg_q[i & kMask]);
      if (it != cfg_bt.end()) s += it->second.usage_units;
    }
    return s;
  });

  // Part B: 2,048-event window query on N = 524,288 aged events
  constexpr size_t kWinN = 524288;
  constexpr size_t kSpan = 2048;
  constexpr size_t kWinOps = 30000;
  const auto win_keys = GenerateUniqueKeys(kWinN, 0x5CA1ULL);
  const auto win_q = GenerateWindowQueries(win_keys, kQueryPool, 0x5CA2ULL);

  std::map<uint64_t, ScheduledEvent> win_std;
  PopulateAgedTree(
      &win_std, TreePopulationOptions{win_keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  absl::btree_map<uint64_t, ScheduledEvent> win_bt;
  PopulateAgedTree(
      &win_bt, TreePopulationOptions{win_keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  std::vector<std::pair<uint64_t, ScheduledEvent>> win_raw;
  win_raw.reserve(kWinN);
  for (size_t i = 0; i < kWinN; ++i) {
    win_raw.emplace_back(win_keys[i], MakeScheduledEvent(win_keys[i], i));
  }
  SoaFlatMap<uint64_t, ScheduledEvent> win_flat;
  win_flat.BuildFromUnsorted(std::move(win_raw));

  const double win_std_ns = MeasureMedianNsPerOp(iters, kWinOps, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < kWinOps; ++i) {
      auto it = win_std.lower_bound(win_q[i & kMask]);
      for (size_t c = 0; it != win_std.end() && c < kSpan; ++it, ++c) {
        s += it->second.usage_units;
      }
    }
    return s;
  });
  const double win_flat_ns = MeasureMedianNsPerOp(iters, kWinOps, [&]() {
    uint64_t s = 0;
    const auto& vals = win_flat.values();
    for (size_t i = 0; i < kWinOps; ++i) {
      const size_t st = win_flat.LowerBoundIndex(win_q[i & kMask]);
      const size_t en = std::min(win_flat.size(), st + kSpan);
      for (size_t j = st; j < en; ++j) s += vals[j].usage_units;
    }
    return s;
  });
  const double win_bt_ns = MeasureMedianNsPerOp(iters, kWinOps, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < kWinOps; ++i) {
      auto it = win_bt.lower_bound(win_q[i & kMask]);
      for (size_t c = 0; it != win_bt.end() && c < kSpan; ++it, ++c) {
        s += it->second.usage_units;
      }
    }
    return s;
  });

  absl::PrintF(
      "=== STAGE 0: MACRO SERVICE REALITY FILTER (Inside a 2.0 ms HTTP/RPC "
      "Budget) ===\n");
  absl::PrintF("%-18s | %22s | %26s | %15s\n", "Ordered Design",
               "1 Config Lookup (4K)", "2,048-Event Window (524K)",
               "1-Core Max QPS");
  absl::PrintF(
      "-------------------|------------------------|--------------------------"
      "--|----------------\n");
  absl::PrintF(
      "%-18s | %7.2f ns (%6.4f%%)   | %8.2f us (%5.2f%% RPC)  | "
      "%9.0f QPS\n",
      "std::map (RB-Tree)", cfg_std_ns, 100.0 * cfg_std_ns / kRpcBudgetNs,
      win_std_ns / 1000.0, 100.0 * win_std_ns / kRpcBudgetNs, 1e9 / win_std_ns);
  absl::PrintF(
      "%-18s | %7.2f ns (%6.4f%%)   | %8.2f us (%5.2f%% RPC)  | "
      "%9.0f QPS\n",
      "absl::btree_map", cfg_bt_ns, 100.0 * cfg_bt_ns / kRpcBudgetNs,
      win_bt_ns / 1000.0, 100.0 * win_bt_ns / kRpcBudgetNs, 1e9 / win_bt_ns);
  absl::PrintF(
      "%-18s | %7.2f ns (%6.4f%%)   | %8.2f us (%5.2f%% RPC)  | "
      "%9.0f QPS\n",
      "SoaFlatMap (C++23)", cfg_flat_ns, 100.0 * cfg_flat_ns / kRpcBudgetNs,
      win_flat_ns / 1000.0, 100.0 * win_flat_ns / kRpcBudgetNs,
      1e9 / win_flat_ns);
}

/**
 * @brief Demonstrates Envoy's real macro memory-for-latency trade-off:
 *        RingHash (`std::lower_bound` on 262,144 virtual nodes) vs. Maglev
 *        (spending fixed lookup-table slots for O(1) routing & fast rebuilds).
 * @param iters Timed iterations.
 */
void RunEnvoyMaglev(int iters) {
  std::vector<EnvoyHost> hosts(256);
  for (size_t i = 0; i < hosts.size(); ++i) {
    hosts[i] = EnvoyHost{.host_id = 10000 + i, .ewma_latency_ns = 250000};
  }
  constexpr size_t kVnodes = 1024;       // 262,144 ring entries
  constexpr size_t kMaglevSize = 65537;  // Envoy default prime table size
  constexpr size_t kRouteOps = 4000000;

  EnvoyRingHashLb ring;
  EnvoyMaglevLb maglev;

  const double ring_build_ms =
      MeasureMedianNsPerOp(iters, 1,
                           [&]() {
                             ring.Rebuild(hosts, kVnodes);
                             return ring.MemoryBytes();
                           }) /
      1e6;
  const double maglev_build_ms =
      MeasureMedianNsPerOp(iters, 1,
                           [&]() {
                             maglev.Rebuild(hosts, kMaglevSize);
                             return maglev.MemoryBytes();
                           }) /
      1e6;

  std::vector<uint64_t> reqs = GenerateUniqueKeys(65536, 0xE170ULL);
  const double ring_route_ns = MeasureMedianNsPerOp(iters, kRouteOps, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < kRouteOps; ++i) {
      s += hosts[ring.Route(reqs[i & 65535])].ewma_latency_ns;
    }
    return s;
  });
  const double maglev_route_ns = MeasureMedianNsPerOp(iters, kRouteOps, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < kRouteOps; ++i) {
      s += hosts[maglev.Route(reqs[i & 65535])].ewma_latency_ns;
    }
    return s;
  });

  absl::PrintF(
      "=== ENVOY CONSISTENT HASHING: RingHash (O(log N) lower_bound) VS. "
      "Maglev (O(1) Table) ===\n");
  absl::PrintF(
      "  RingHash (256 hosts x 1024 vnodes = 262,144 tokens, %6.1f "
      "KiB): route=%6.2f ns  rebuild=%6.2f ms\n",
      static_cast<double>(ring.MemoryBytes()) / 1024.0, ring_route_ns,
      ring_build_ms);
  absl::PrintF(
      "  Maglev   (fixed 65,537-slot O(1) permutation table, %6.1f "
      "KiB): route=%6.2f ns  rebuild=%6.2f ms\n",
      static_cast<double>(maglev.MemoryBytes()) / 1024.0, maglev_route_ns,
      maglev_build_ms);
}

/**
 * @brief Stage 1: Sweeps ordered window-scan sizes (`64`, `512`, `2,048` rows)
 *        across the 3 core structures on `524,288` aged `ScheduledEvent`s,
 *        plus Fresh vs. Aged heap sanity check on `std::map`.
 * @param iters Timed iterations.
 */
void RunWindowScans(int iters) {
  constexpr size_t kN = 524288;
  constexpr size_t kQueryPool = 65536;
  constexpr size_t kMask = kQueryPool - 1;
  const auto keys = GenerateUniqueKeys(kN, 0x5CA1ULL);
  const auto starts = GenerateWindowQueries(keys, kQueryPool, 0x5CA2ULL);

  std::map<uint64_t, ScheduledEvent> fresh_sm;
  PopulateAgedTree(
      &fresh_sm, TreePopulationOptions{keys, /*age_heap=*/false},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });
  const double fresh_2048_us =
      MeasureMedianNsPerOp(
          iters, 20000,
          [&]() {
            uint64_t s = 0;
            for (size_t i = 0; i < 20000; ++i) {
              auto it = fresh_sm.lower_bound(starts[i & kMask]);
              for (size_t c = 0; it != fresh_sm.end() && c < 2048; ++it, ++c) {
                s += it->second.usage_units;
              }
            }
            return s;
          }) /
      1000.0;
  fresh_sm.clear();

  std::map<uint64_t, ScheduledEvent> sm;
  PopulateAgedTree(
      &sm, TreePopulationOptions{keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  absl::btree_map<uint64_t, ScheduledEvent> bm;
  PopulateAgedTree(
      &bm, TreePopulationOptions{keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  std::vector<std::pair<uint64_t, ScheduledEvent>> raw;
  raw.reserve(kN);
  for (size_t i = 0; i < kN; ++i) {
    raw.emplace_back(keys[i], MakeScheduledEvent(keys[i], i));
  }
  SoaFlatMap<uint64_t, ScheduledEvent> sf;
  sf.BuildFromUnsorted(std::move(raw));

  absl::PrintF(
      "=== STAGE 1: ORDERED TIME-WINDOW AGGREGATION [t_start, t_end] "
      "(N=524,288 Aged 32B Events) ===\n");
  absl::PrintF("  (Fresh-Heap std::map 2,048-row illusion = %.2f us)\n",
               fresh_2048_us);
  absl::PrintF("%-12s | %18s | %18s | %18s\n", "Window Rows", "std::map (Aged)",
               "absl::btree_map", "SoaFlatMap (C++23)");
  absl::PrintF(
      "-------------|--------------------|--------------------|----------------"
      "----\n");

  for (size_t span : {size_t{64}, size_t{512}, size_t{2048}}) {
    const size_t ops = (span >= 2048) ? 25000 : 80000;
    const double sm_us =
        MeasureMedianNsPerOp(iters, ops,
                             [&]() {
                               uint64_t s = 0;
                               for (size_t i = 0; i < ops; ++i) {
                                 auto it = sm.lower_bound(starts[i & kMask]);
                                 for (size_t c = 0; it != sm.end() && c < span;
                                      ++it, ++c) {
                                   s += it->second.usage_units;
                                 }
                               }
                               return s;
                             }) /
        1000.0;
    const double bm_us =
        MeasureMedianNsPerOp(iters, ops,
                             [&]() {
                               uint64_t s = 0;
                               for (size_t i = 0; i < ops; ++i) {
                                 auto it = bm.lower_bound(starts[i & kMask]);
                                 for (size_t c = 0; it != bm.end() && c < span;
                                      ++it, ++c) {
                                   s += it->second.usage_units;
                                 }
                               }
                               return s;
                             }) /
        1000.0;
    const double sf_us =
        MeasureMedianNsPerOp(
            iters, ops,
            [&]() {
              uint64_t s = 0;
              const auto& vals = sf.values();
              for (size_t i = 0; i < ops; ++i) {
                const size_t st = sf.LowerBoundIndex(starts[i & kMask]);
                const size_t en = std::min(sf.size(), st + span);
                for (size_t j = st; j < en; ++j) s += vals[j].usage_units;
              }
              return s;
            }) /
        1000.0;
    absl::PrintF("%7zu rows | %13.2f us   | %13.2f us   | %13.2f us\n", span,
                 sm_us, bm_us, sf_us);
  }
}

/**
 * @brief Stage 2: Contrasts naive per-event `SoaFlatMap` shifting against
 *        `BufferedFlatWindow` (Prometheus/RocksDB snapshot + 1,024-entry delta
 *        buffer) and live `absl::btree_map` / `std::map` on `N = 262,144`
 *        active events (`85%` 512-row window queries + `15%` live
 *        ingest/expire).
 * @param iters Timed iterations.
 */
void RunBufferedVsLive(int iters) {
  constexpr size_t kN = 262144;
  constexpr size_t kOps = 20000;
  constexpr size_t kWindow = 512;
  const auto init_keys = GenerateUniqueKeys(kN, 0xB0FFULL);

  auto run_std = [&]() {
    std::vector<uint64_t> active = init_keys;
    std::map<uint64_t, ScheduledEvent> m;
    PopulateAgedTree(
        &m, TreePopulationOptions{active, /*age_heap=*/true},
        [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });
    SplitMix64 rng(0xB100ULL);
    uint64_t seq = kN + 1;
    return MeasureMedianNsPerOp(
               iters, kOps,
               [&]() {
                 uint64_t s = 0;
                 for (size_t i = 0; i < kOps; ++i) {
                   if ((i % 20) < 17) {
                     auto it = m.lower_bound(rng.Next());
                     for (size_t c = 0; it != m.end() && c < kWindow;
                          ++it, ++c) {
                       s += it->second.usage_units;
                     }
                   } else {
                     const size_t v = rng.NextBounded(kN);
                     m.erase(active[v]);
                     const uint64_t nk = MixKey64(0xCC000000ULL + seq++);
                     m.emplace(nk, MakeScheduledEvent(nk, seq));
                     active[v] = nk;
                   }
                 }
                 return s;
               }) /
           1000.0;
  };

  auto run_naive_flat = [&]() {
    std::vector<uint64_t> active = init_keys;
    std::vector<std::pair<uint64_t, ScheduledEvent>> raw;
    raw.reserve(kN);
    for (size_t i = 0; i < kN; ++i) {
      raw.emplace_back(active[i], MakeScheduledEvent(active[i], i));
    }
    SoaFlatMap<uint64_t, ScheduledEvent> m;
    m.BuildFromUnsorted(std::move(raw));
    SplitMix64 rng(0xB100ULL);
    uint64_t seq = kN + 1;
    return MeasureMedianNsPerOp(
               iters, kOps,
               [&]() {
                 uint64_t s = 0;
                 for (size_t i = 0; i < kOps; ++i) {
                   if ((i % 20) < 17) {
                     const size_t st = m.LowerBoundIndex(rng.Next());
                     const size_t en = std::min(m.size(), st + kWindow);
                     for (size_t j = st; j < en; ++j)
                       s += m.values()[j].usage_units;
                   } else {
                     const size_t v = rng.NextBounded(kN);
                     m.Erase(active[v]);
                     const uint64_t nk = MixKey64(0xCC000000ULL + seq++);
                     m.InsertOrAssign(nk, MakeScheduledEvent(nk, seq));
                     active[v] = nk;
                   }
                 }
                 return s;
               }) /
           1000.0;
  };

  auto run_buffered_flat = [&]() {
    std::vector<uint64_t> active = init_keys;
    std::vector<std::pair<uint64_t, ScheduledEvent>> raw;
    raw.reserve(kN);
    for (size_t i = 0; i < kN; ++i) {
      raw.emplace_back(active[i], MakeScheduledEvent(active[i], i));
    }
    BufferedFlatWindow m(/*max_delta=*/2048);
    m.BulkLoad(std::move(raw));
    SplitMix64 rng(0xB100ULL);
    uint64_t seq = kN + 1;
    return MeasureMedianNsPerOp(
               iters, kOps,
               [&]() {
                 uint64_t s = 0;
                 for (size_t i = 0; i < kOps; ++i) {
                   if ((i % 20) < 17) {
                     s += m.QueryWindowUnits(rng.Next(), kWindow);
                   } else {
                     const size_t v = rng.NextBounded(kN);
                     m.Expire(active[v]);
                     const uint64_t nk = MixKey64(0xCC000000ULL + seq++);
                     m.Ingest(nk, MakeScheduledEvent(nk, seq));
                     active[v] = nk;
                   }
                 }
                 return s;
               }) /
           1000.0;
  };

  auto run_btree = [&]() {
    std::vector<uint64_t> active = init_keys;
    absl::btree_map<uint64_t, ScheduledEvent> m;
    PopulateAgedTree(
        &m, TreePopulationOptions{active, /*age_heap=*/true},
        [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });
    SplitMix64 rng(0xB100ULL);
    uint64_t seq = kN + 1;
    return MeasureMedianNsPerOp(
               iters, kOps,
               [&]() {
                 uint64_t s = 0;
                 for (size_t i = 0; i < kOps; ++i) {
                   if ((i % 20) < 17) {
                     auto it = m.lower_bound(rng.Next());
                     for (size_t c = 0; it != m.end() && c < kWindow;
                          ++it, ++c) {
                       s += it->second.usage_units;
                     }
                   } else {
                     const size_t v = rng.NextBounded(kN);
                     m.erase(active[v]);
                     const uint64_t nk = MixKey64(0xCC000000ULL + seq++);
                     m.emplace(nk, MakeScheduledEvent(nk, seq));
                     active[v] = nk;
                   }
                 }
                 return s;
               }) /
           1000.0;
  };

  absl::PrintF(
      "=== STAGE 2: MIXED STREAMING WORKLOAD (85%% 512-Row Window Read + 15%% "
      "Live Write, N=262,144) ===\n");
  absl::PrintF(
      "  std::map (live pointer tree, 1x RAM)           : %7.2f us/op\n",
      run_std());
  absl::PrintF(
      "  Naive SoaFlatMap (per-event memmove shift)     : %7.2f us/op\n",
      run_naive_flat());
  absl::PrintF(
      "  BufferedFlatWindow (delta + 2x merge snapshot) : %7.2f us/op\n",
      run_buffered_flat());
  absl::PrintF(
      "  absl::btree_map (live 256B nodes, 1x RAM)      : %7.2f us/op\n",
      run_btree());
}

/**
 * @brief Stage 3: Evaluates the Redis ZSET-style Dual-Index (`HashMap` +
 *        Ordered Tree) under (A) Window-Dominant Service Traffic (`70%` 512-row
 *        window scan + `30%` `CancelByJobId` & `Schedule`) and (B) Pure
 *        Timer-Cancel Churn (`100%` `CancelByJobId` + `Schedule`, modeling
 *        Linux `epoll`/`hrtimer` timeouts canceled before firing).
 * @param iters Timed iterations.
 */
void RunDualIndexZset(int iters) {
  constexpr size_t kN = 262144;
  constexpr size_t kOps = 40000;
  const auto keys = GenerateUniqueKeys(kN, 0xD0A1ULL);

  auto measure_mixed = [&](bool use_btree, size_t window_pct) {
    std::vector<uint64_t> active_jobs(kN);
    DualIndexStdMapEngine std_eng;
    DualIndexBtreeEngine bt_eng;
    if (use_btree) {
      bt_eng.ReserveIndex(kN * 2);
      HeapAgingGuard guard(131072, 0xD0A2ULL);
      for (size_t i = 0; i < kN; ++i) {
        active_jobs[i] = i + 1;
        bt_eng.Schedule(keys[i], MakeScheduledEvent(keys[i], i + 1));
      }
    } else {
      std_eng.ReserveIndex(kN * 2);
      HeapAgingGuard guard(131072, 0xD0A2ULL);
      for (size_t i = 0; i < kN; ++i) {
        active_jobs[i] = i + 1;
        std_eng.Schedule(keys[i], MakeScheduledEvent(keys[i], i + 1));
      }
    }

    SplitMix64 rng(0xD0A3ULL);
    uint64_t next_job = kN + 100;
    return MeasureMedianNsPerOp(iters, kOps, [&]() {
      uint64_t s = 0;
      for (size_t i = 0; i < kOps; ++i) {
        if ((i % 100) < window_pct) {
          s += use_btree ? bt_eng.QueryWindowUnits(rng.Next(), 512)
                         : std_eng.QueryWindowUnits(rng.Next(), 512);
        } else {
          const size_t v = rng.NextBounded(kN);
          if (use_btree) {
            bt_eng.CancelByJobId(active_jobs[v]);
          } else {
            std_eng.CancelByJobId(active_jobs[v]);
          }
          const uint64_t jid = next_job++;
          const uint64_t tk = MixKey64(0xFEED0000ULL + jid);
          if (use_btree) {
            bt_eng.Schedule(tk, MakeScheduledEvent(tk, jid));
          } else {
            std_eng.Schedule(tk, MakeScheduledEvent(tk, jid));
          }
          active_jobs[v] = jid;
          s += jid & 1ULL;
        }
      }
      return s;
    });
  };

  const double std_win = measure_mixed(/*use_btree=*/false, 70);
  const double bt_win = measure_mixed(/*use_btree=*/true, 70);
  const double std_cancel = measure_mixed(/*use_btree=*/false, 0);
  const double bt_cancel = measure_mixed(/*use_btree=*/true, 0);

  absl::PrintF(
      "=== STAGE 3: REDIS ZSET-STYLE DUAL INDEX (HashMap<JobId> + Ordered "
      "Tree, N=262,144 Aged) ===\n");
  absl::PrintF(
      "  A. Mixed Window + Cancel Service (70%% 512-row window, 30%% "
      "CancelById+Schedule):\n");
  absl::PrintF("     std::map + HashMap<JobId, iterator>     : %8.2f ns/op\n",
               std_win);
  absl::PrintF(
      "     absl::btree_map + HashMap<JobId, tsKey> : %8.2f ns/op "
      "(%4.2fx faster)\n",
      bt_win, std_win / bt_win);
  absl::PrintF(
      "  B. Pure Cancel-Before-Fire Timer Churn (100%% CancelById + "
      "Schedule):\n");
  absl::PrintF("     std::map (O(1) stable iterator unlink)  : %8.2f ns/op\n",
               std_cancel);
  absl::PrintF(
      "     absl::btree_map (2-step tsKey lookup)   : %8.2f ns/op "
      "(%4.2fx)\n",
      bt_cancel, std_cancel / bt_cancel);
}

/**
 * @brief Demonstrates why storing a 256-byte `FatScheduledEvent` inline inside
 *        `absl::btree_map` destroys 256B node fanout—and how storing an 8-byte
 *        out-of-line slab index restores compact B-Tree speed.
 * @param iters Timed iterations.
 */
void RunFatPayloadFanout(int iters) {
  constexpr size_t kN = 262144;
  constexpr size_t kOps = 25000;
  constexpr size_t kSpan = 512;
  const auto keys = GenerateUniqueKeys(kN, 0xFA70ULL);
  const auto starts = GenerateWindowQueries(keys, 65536, 0xFA71ULL);

  // 1. Inline 256B payload inside absl::btree_map (collapses to ~1 slot/node!)
  absl::btree_map<uint64_t, FatScheduledEvent> inline_bt;
  PopulateAgedTree(&inline_bt, TreePopulationOptions{keys, /*age_heap=*/true},
                   [](uint64_t k, size_t i) {
                     FatScheduledEvent ev{};
                     ev.job_id = i;
                     ev.usage_units = 10 + (k & 0xFFULL);
                     return ev;
                   });

  const double inline_lookup_ns = MeasureMedianNsPerOp(iters, 500000, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < 500000; ++i) {
      auto it = inline_bt.lower_bound(starts[i & 65535]);
      if (it != inline_bt.end()) s += it->second.usage_units;
    }
    return s;
  });

  const double inline_us =
      MeasureMedianNsPerOp(
          iters, kOps,
          [&]() {
            uint64_t s = 0;
            for (size_t i = 0; i < kOps; ++i) {
              auto it = inline_bt.lower_bound(starts[i & 65535]);
              for (size_t c = 0; it != inline_bt.end() && c < kSpan;
                   ++it, ++c) {
                s += it->second.usage_units;
              }
            }
            return s;
          }) /
      1000.0;

  // 2. Out-of-line 256B payload in a slab vector + 4B handle in absl::btree_map
  std::vector<FatScheduledEvent> slab(kN);
  for (size_t i = 0; i < kN; ++i) {
    slab[i].job_id = i;
    slab[i].usage_units = 10 + (keys[i] & 0xFFULL);
  }
  absl::btree_map<uint64_t, uint32_t> handle_bt;
  PopulateAgedTree(&handle_bt, TreePopulationOptions{keys, /*age_heap=*/true},
                   [](uint64_t, size_t i) { return static_cast<uint32_t>(i); });

  const double handle_lookup_ns = MeasureMedianNsPerOp(iters, 500000, [&]() {
    uint64_t s = 0;
    for (size_t i = 0; i < 500000; ++i) {
      auto it = handle_bt.lower_bound(starts[i & 65535]);
      if (it != handle_bt.end()) s += slab[it->second].usage_units;
    }
    return s;
  });

  const double handle_us =
      MeasureMedianNsPerOp(
          iters, kOps,
          [&]() {
            uint64_t s = 0;
            for (size_t i = 0; i < kOps; ++i) {
              auto it = handle_bt.lower_bound(starts[i & 65535]);
              for (size_t c = 0; it != handle_bt.end() && c < kSpan;
                   ++it, ++c) {
                s += slab[it->second].usage_units;
              }
            }
            return s;
          }) /
      1000.0;

  absl::PrintF(
      "=== LARGE 256B PAYLOAD TRADE-OFF IN absl::btree_map (N=262,144 Aged) "
      "===\n");
  absl::PrintF(
      "  Inline btree_map<u64, FatEvent(256B)>     : 1-lookup=%6.2f ns | "
      "512-row-scan=%6.2f us\n",
      inline_lookup_ns, inline_us);
  absl::PrintF(
      "  Out-of-line slab + btree_map<u64, u32_id> : 1-lookup=%6.2f ns | "
      "512-row-scan=%6.2f us\n",
      handle_lookup_ns, handle_us);
}

/**
 * @brief Cautionary Micro-Check: Serial single-request `std::lower_bound` vs.
 *        branchless `cmov` binary search across L1 -> L2 -> L3 -> DRAM.
 * @param iters Timed iterations.
 */
void RunCmovCacheVsDram(int iters) {
  const std::vector<size_t> sizes = {64,     512,     4096,    32768,
                                     262144, 1048576, 4194304, 16777216};
  constexpr size_t kQueryPool = 131072;
  constexpr size_t kMask = kQueryPool - 1;

  absl::PrintF(
      "=== CAUTIONARY MICRO-CHECK: BRANCHY VS. BRANCHLESS cmov (Serial "
      "Latency) ===\n");
  absl::PrintF("%-10s | %10s | %11s | %11s | %10s\n", "N keys", "Key Array",
               "branchy", "cmov", "cmov ratio");
  absl::PrintF(
      "-----------|------------|-------------|-------------|-----------\n");

  for (size_t n : sizes) {
    const size_t ops = (n >= 4194304) ? 1000000 : 4000000;
    std::vector<uint64_t> keys = GenerateUniqueKeys(n, 0xC0001ULL ^ n);
    std::sort(keys.begin(), keys.end());
    const auto queries =
        GenerateWindowQueries(keys, kQueryPool, 0xC0002ULL ^ n);

    const double branchy_ns = MeasureMedianNsPerOp(iters, ops, [&]() {
      uint64_t sink = 0;
      for (size_t i = 0; i < ops; ++i) {
        const uint64_t q = queries[(i ^ (sink & 0xFFULL)) & kMask];
        auto it = std::lower_bound(keys.begin(), keys.end(), q);
        sink += static_cast<uint64_t>(it - keys.begin());
      }
      return sink;
    });
    const double cmov_ns = MeasureMedianNsPerOp(iters, ops, [&]() {
      uint64_t sink = 0;
      for (size_t i = 0; i < ops; ++i) {
        const uint64_t q = queries[(i ^ (sink & 0xFFULL)) & kMask];
        sink += BranchlessLowerBoundIndex(keys.data(), keys.size(), q);
      }
      return sink;
    });

    const double bytes = static_cast<double>(n) * sizeof(uint64_t);
    const std::string sz_label =
        bytes >= 1048576.0
            ? absl::StrFormat("%.1f MiB", bytes / 1048576.0)
            : (bytes >= 1024.0 ? absl::StrFormat("%.1f KiB", bytes / 1024.0)
                               : absl::StrFormat("%.0f B", bytes));
    absl::PrintF("%10zu | %10s | %8.2f ns | %8.2f ns | %8.2fx\n", n, sz_label,
                 branchy_ns, cmov_ns, branchy_ns / cmov_ns);
  }
}

/**
 * @brief Isolated subprocess `/proc/self/status` `VmRSS` audit at `n` entries
 *        for `ScheduledEvent` (`32B` value, `40B` logical entry).
 * @param engine Engine identifier (`std_map`, `absl_btree`, `soa_flat`).
 * @param n Entry count.
 */
void RunRssIsolated(const std::string& engine, size_t n) {
  const uint64_t offset = SplitMix64(0x202600ULL ^ n).Next();
  const size_t rss_before = ReadProcessVmRssKib();
  AllocStats stats;
  size_t rss_after = rss_before;

  if (engine == "std_map") {
    using Alloc = CountingAllocator<std::pair<const uint64_t, ScheduledEvent>>;
    std::map<uint64_t, ScheduledEvent, std::less<uint64_t>, Alloc> m(
        Alloc{&stats});
    for (size_t i = 0; i < n; ++i) {
      const uint64_t k = MixKey64(offset + i);
      m.emplace(k, MakeScheduledEvent(k, i));
    }
    rss_after = ReadProcessVmRssKib();
  } else if (engine == "absl_btree") {
    using Alloc = CountingAllocator<std::pair<const uint64_t, ScheduledEvent>>;
    absl::btree_map<uint64_t, ScheduledEvent, std::less<uint64_t>, Alloc> m(
        Alloc{&stats});
    for (size_t i = 0; i < n; ++i) {
      const uint64_t k = MixKey64(offset + i);
      m.emplace(k, MakeScheduledEvent(k, i));
    }
    rss_after = ReadProcessVmRssKib();
  } else if (engine == "soa_flat") {
    std::vector<std::pair<uint64_t, ScheduledEvent>> raw;
    raw.reserve(n);
    for (size_t i = 0; i < n; ++i) {
      const uint64_t k = MixKey64(offset + i);
      raw.emplace_back(k, MakeScheduledEvent(k, i));
    }
    using KAlloc = CountingAllocator<uint64_t>;
    using VAlloc = CountingAllocator<ScheduledEvent>;
    SoaFlatMap<uint64_t, ScheduledEvent, KAlloc, VAlloc> m(KAlloc{&stats},
                                                           VAlloc{&stats});
    m.BuildFromUnsorted(std::move(raw));
    rss_after = ReadProcessVmRssKib();
  }

  const double rss_mib =
      static_cast<double>(rss_after > rss_before ? rss_after - rss_before : 0) /
      1024.0;
  const double rss_b = (rss_mib * 1048576.0) / static_cast<double>(n);
  absl::PrintF(
      "RSS_ISOLATED engine=%-11s n=%zu  1M_VmRSS=%6.2f MiB (%5.2f B/entry)  "
      "projected_100M=%5.2f GiB  allocs=%zu\n",
      engine, n, rss_mib, rss_b, (rss_b * 100000000.0) / (1024.0 * 1048576.0),
      stats.total_allocs.load());
}

/**
 * @brief Executes a steady-state loop for Linux `perf stat` hardware PMU
 *        profiling on `2,048`-row window scans across the 3 ordered designs.
 * @param engine Engine identifier (`std_map`, `soa_flat`, `absl_btree`).
 * @param n Dataset size.
 * @param ops Number of `2,048`-row window queries.
 */
void RunPerfWorkload(const std::string& engine, size_t n, size_t ops) {
  constexpr size_t kQueryPool = 65536;
  constexpr size_t kMask = kQueryPool - 1;
  constexpr size_t kSpan = 2048;
  const auto keys = GenerateUniqueKeys(n, 0x5CA1ULL);
  const auto queries = GenerateWindowQueries(keys, kQueryPool, 0x5CA2ULL);

  uint64_t sink = 0;
  auto t0 = Clock::now();
  auto t1 = t0;

  if (engine == "std_map") {
    std::map<uint64_t, ScheduledEvent> m;
    PopulateAgedTree(
        &m, TreePopulationOptions{keys, /*age_heap=*/true},
        [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });
    t0 = Clock::now();
    for (size_t i = 0; i < ops; ++i) {
      auto it = m.lower_bound(queries[i & kMask]);
      for (size_t c = 0; it != m.end() && c < kSpan; ++it, ++c) {
        sink += it->second.usage_units;
      }
    }
    t1 = Clock::now();
  } else if (engine == "soa_flat") {
    std::vector<std::pair<uint64_t, ScheduledEvent>> raw;
    raw.reserve(n);
    for (size_t i = 0; i < n; ++i) {
      raw.emplace_back(keys[i], MakeScheduledEvent(keys[i], i));
    }
    SoaFlatMap<uint64_t, ScheduledEvent> m;
    m.BuildFromUnsorted(std::move(raw));
    const auto& vals = m.values();
    t0 = Clock::now();
    for (size_t i = 0; i < ops; ++i) {
      const size_t st = m.LowerBoundIndex(queries[i & kMask]);
      const size_t en = std::min(m.size(), st + kSpan);
      for (size_t j = st; j < en; ++j) sink += vals[j].usage_units;
    }
    t1 = Clock::now();
  } else if (engine == "absl_btree") {
    absl::btree_map<uint64_t, ScheduledEvent> m;
    PopulateAgedTree(
        &m, TreePopulationOptions{keys, /*age_heap=*/true},
        [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });
    t0 = Clock::now();
    for (size_t i = 0; i < ops; ++i) {
      auto it = m.lower_bound(queries[i & kMask]);
      for (size_t c = 0; it != m.end() && c < kSpan; ++it, ++c) {
        sink += it->second.usage_units;
      }
    }
    t1 = Clock::now();
  }

  const double us = std::chrono::duration<double, std::micro>(t1 - t0).count();
  absl::PrintF(
      "PERF_RUN engine=%s keys=%zu ops=%zu us_per_2048_window=%.2f sink=%llu\n",
      engine, n, ops, us / static_cast<double>(ops),
      static_cast<unsigned long long>(sink));
}

}  // namespace
}  // namespace hotpath::episode20

/**
 * @brief CLI entry point dispatching Episode 20 macro ordered-map forensic
 *        modes.
 *
 * @param argc Command-line argument count.
 * @param argv Command-line argument vector.
 * @return Zero on success, non-zero on invalid mode.
 */
int main(int argc, char** argv) {
  absl::ParseCommandLine(argc, argv);
  hotpath::episode20::PinCurrentThreadToCpu(0);

  const std::string mode = absl::GetFlag(FLAGS_mode);
  const int iters = absl::GetFlag(FLAGS_iters);
  const size_t keys = absl::GetFlag(FLAGS_keys);
  const size_t ops = absl::GetFlag(FLAGS_ops);

  if (mode == "macro_filter") {
    hotpath::episode20::RunMacroFilter(iters);
  } else if (mode == "envoy_maglev") {
    hotpath::episode20::RunEnvoyMaglev(iters);
  } else if (mode == "window_scans") {
    hotpath::episode20::RunWindowScans(iters);
  } else if (mode == "buffered_vs_live") {
    hotpath::episode20::RunBufferedVsLive(iters);
  } else if (mode == "dual_index_zset") {
    hotpath::episode20::RunDualIndexZset(iters);
  } else if (mode == "fat_payload_fanout") {
    hotpath::episode20::RunFatPayloadFanout(iters);
  } else if (mode == "cmov_cache_vs_dram") {
    hotpath::episode20::RunCmovCacheVsDram(iters);
  } else if (mode == "rss_isolated") {
    hotpath::episode20::RunRssIsolated(absl::GetFlag(FLAGS_engine), keys);
  } else if (mode == "perf_workload") {
    hotpath::episode20::RunPerfWorkload(absl::GetFlag(FLAGS_engine), keys, ops);
  } else {
    absl::FPrintF(stderr, "Unknown --mode=%s\n", mode);
    return 1;
  }
  return 0;
}
