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
 * @file benchmark.cc
 * @brief Google Benchmark suite for Episode 20 ("Ordered Maps, From the CPU
 *        Up") evaluating `EventWindowEngine` macro service trade-offs across
 *        `std::map`, C++23-style `SoaFlatMap` / `BufferedFlatWindow`, and
 *        `absl::btree_map`.
 */

#include "benchmark/benchmark.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <map>
#include <utility>
#include <vector>

#include "absl/container/btree_map.h"
#include "common/ordered_maps/ordered_maps.h"

namespace hotpath::episode20 {
namespace {

constexpr size_t kQueryPool = 65536;
constexpr size_t kQueryMask = kQueryPool - 1;

/**
 * @brief Benchmarks a single once-per-request ordered config lookup (`N=4096`)
 *        on an aged `std::map` (macro baseline filter).
 * @param state Google Benchmark iteration state.
 */
void BM_SingleConfigLookup_StdMap_4K(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  const auto keys = GenerateUniqueKeys(4096, 0x2001ULL);
  const auto queries = GenerateWindowQueries(keys, kQueryPool, 0x9001ULL);
  std::map<uint64_t, ScheduledEvent> m;
  PopulateAgedTree(
      &m, TreePopulationOptions{keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  size_t qi = 0;
  uint64_t sink = 0;
  for (auto _ : state) {
    auto it = m.lower_bound(queries[qi++ & kQueryMask]);
    if (it != m.end()) sink += it->second.usage_units;
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_SingleConfigLookup_StdMap_4K);

/**
 * @brief Benchmarks a single once-per-request ordered config lookup (`N=4096`)
 *        on a contiguous `SoaFlatMap`.
 * @param state Google Benchmark iteration state.
 */
void BM_SingleConfigLookup_SoaFlatMap_4K(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  const auto keys = GenerateUniqueKeys(4096, 0x2001ULL);
  const auto queries = GenerateWindowQueries(keys, kQueryPool, 0x9001ULL);
  std::vector<std::pair<uint64_t, ScheduledEvent>> raw;
  raw.reserve(4096);
  for (size_t i = 0; i < keys.size(); ++i) {
    raw.emplace_back(keys[i], MakeScheduledEvent(keys[i], i));
  }
  SoaFlatMap<uint64_t, ScheduledEvent> m;
  m.BuildFromUnsorted(std::move(raw));

  size_t qi = 0;
  uint64_t sink = 0;
  for (auto _ : state) {
    const size_t idx = m.LowerBoundIndex(queries[qi++ & kQueryMask]);
    if (idx < m.size()) sink += m.values()[idx].usage_units;
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_SingleConfigLookup_SoaFlatMap_4K);

/**
 * @brief Benchmarks a single once-per-request ordered config lookup (`N=4096`)
 *        on an aged `absl::btree_map`.
 * @param state Google Benchmark iteration state.
 */
void BM_SingleConfigLookup_AbseilBtree_4K(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  const auto keys = GenerateUniqueKeys(4096, 0x2001ULL);
  const auto queries = GenerateWindowQueries(keys, kQueryPool, 0x9001ULL);
  absl::btree_map<uint64_t, ScheduledEvent> m;
  PopulateAgedTree(
      &m, TreePopulationOptions{keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  size_t qi = 0;
  uint64_t sink = 0;
  for (auto _ : state) {
    auto it = m.lower_bound(queries[qi++ & kQueryMask]);
    if (it != m.end()) sink += it->second.usage_units;
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_SingleConfigLookup_AbseilBtree_4K);

/**
 * @brief Benchmarks a `2,048`-event ordered time-window aggregation scan across
 *        `524,288` aged `std::map` entries.
 * @param state Google Benchmark iteration state.
 */
void BM_WindowQuery2048_StdMap_524K(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  constexpr size_t kN = 524288;
  constexpr size_t kSpan = 2048;
  const auto keys = GenerateUniqueKeys(kN, 0x5CA1ULL);
  const auto queries = GenerateWindowQueries(keys, kQueryPool, 0x5CA2ULL);
  std::map<uint64_t, ScheduledEvent> m;
  PopulateAgedTree(
      &m, TreePopulationOptions{keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  size_t qi = 0;
  uint64_t sink = 0;
  for (auto _ : state) {
    auto it = m.lower_bound(queries[qi++ & kQueryMask]);
    for (size_t c = 0; it != m.end() && c < kSpan; ++it, ++c) {
      sink += it->second.usage_units;
    }
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_WindowQuery2048_StdMap_524K);

/**
 * @brief Benchmarks a `2,048`-event ordered time-window aggregation scan across
 *        `524,288` contiguous `SoaFlatMap` entries.
 * @param state Google Benchmark iteration state.
 */
void BM_WindowQuery2048_SoaFlatMap_524K(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  constexpr size_t kN = 524288;
  constexpr size_t kSpan = 2048;
  const auto keys = GenerateUniqueKeys(kN, 0x5CA1ULL);
  const auto queries = GenerateWindowQueries(keys, kQueryPool, 0x5CA2ULL);
  std::vector<std::pair<uint64_t, ScheduledEvent>> raw;
  raw.reserve(kN);
  for (size_t i = 0; i < kN; ++i) {
    raw.emplace_back(keys[i], MakeScheduledEvent(keys[i], i));
  }
  SoaFlatMap<uint64_t, ScheduledEvent> m;
  m.BuildFromUnsorted(std::move(raw));

  size_t qi = 0;
  uint64_t sink = 0;
  for (auto _ : state) {
    const size_t s = m.LowerBoundIndex(queries[qi++ & kQueryMask]);
    const size_t e = std::min(m.size(), s + kSpan);
    const auto& vals = m.values();
    for (size_t j = s; j < e; ++j) sink += vals[j].usage_units;
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_WindowQuery2048_SoaFlatMap_524K);

/**
 * @brief Benchmarks a `2,048`-event ordered time-window aggregation scan across
 *        `524,288` aged `absl::btree_map` entries.
 * @param state Google Benchmark iteration state.
 */
void BM_WindowQuery2048_AbseilBtree_524K(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  constexpr size_t kN = 524288;
  constexpr size_t kSpan = 2048;
  const auto keys = GenerateUniqueKeys(kN, 0x5CA1ULL);
  const auto queries = GenerateWindowQueries(keys, kQueryPool, 0x5CA2ULL);
  absl::btree_map<uint64_t, ScheduledEvent> m;
  PopulateAgedTree(
      &m, TreePopulationOptions{keys, /*age_heap=*/true},
      [](uint64_t k, size_t i) { return MakeScheduledEvent(k, i); });

  size_t qi = 0;
  uint64_t sink = 0;
  for (auto _ : state) {
    auto it = m.lower_bound(queries[qi++ & kQueryMask]);
    for (size_t c = 0; it != m.end() && c < kSpan; ++it, ++c) {
      sink += it->second.usage_units;
    }
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_WindowQuery2048_AbseilBtree_524K);

/**
 * @brief Benchmarks the Redis ZSET-style dual-index mixed workflow (`70%` 512-
 *        row window query, `30%` CancelByJobId + Schedule) using `std::map`
 *        with stable O(1) iterator handles.
 * @param state Google Benchmark iteration state.
 */
void BM_DualIndexMixed_StdMap(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  constexpr size_t kN = 262144;
  std::vector<uint64_t> active_jobs(kN);
  const auto keys = GenerateUniqueKeys(kN, 0xD0A1ULL);
  DualIndexStdMapEngine eng;
  eng.ReserveIndex(kN * 2);
  {
    HeapAgingGuard guard(131072, 0xD0A2ULL);
    for (size_t i = 0; i < kN; ++i) {
      active_jobs[i] = i + 1;
      eng.Schedule(keys[i], MakeScheduledEvent(keys[i], i + 1));
    }
  }

  SplitMix64 rng(0xD0A3ULL);
  uint64_t next_job = kN + 100;
  uint64_t sink = 0;
  size_t step = 0;
  for (auto _ : state) {
    const size_t slot = step++ % 10;
    if (slot < 7) {
      sink += eng.QueryWindowUnits(rng.Next(), 512);
    } else {
      const size_t victim = rng.NextBounded(kN);
      eng.CancelByJobId(active_jobs[victim]);
      const uint64_t jid = next_job++;
      const uint64_t tk = MixKey64(0xFEED0000ULL + jid);
      eng.Schedule(tk, MakeScheduledEvent(tk, jid));
      active_jobs[victim] = jid;
    }
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_DualIndexMixed_StdMap);

/**
 * @brief Benchmarks the Redis ZSET-style dual-index mixed workflow (`70%` 512-
 *        row window query, `30%` CancelByJobId + Schedule) using
 *        `absl::btree_map` with safe `job_id -> timestamp_key` handles.
 * @param state Google Benchmark iteration state.
 */
void BM_DualIndexMixed_AbseilBtree(benchmark::State& state) {
  PinCurrentThreadToCpu(0);
  constexpr size_t kN = 262144;
  std::vector<uint64_t> active_jobs(kN);
  const auto keys = GenerateUniqueKeys(kN, 0xD0A1ULL);
  DualIndexBtreeEngine eng;
  eng.ReserveIndex(kN * 2);
  {
    HeapAgingGuard guard(131072, 0xD0A2ULL);
    for (size_t i = 0; i < kN; ++i) {
      active_jobs[i] = i + 1;
      eng.Schedule(keys[i], MakeScheduledEvent(keys[i], i + 1));
    }
  }

  SplitMix64 rng(0xD0A3ULL);
  uint64_t next_job = kN + 100;
  uint64_t sink = 0;
  size_t step = 0;
  for (auto _ : state) {
    const size_t slot = step++ % 10;
    if (slot < 7) {
      sink += eng.QueryWindowUnits(rng.Next(), 512);
    } else {
      const size_t victim = rng.NextBounded(kN);
      eng.CancelByJobId(active_jobs[victim]);
      const uint64_t jid = next_job++;
      const uint64_t tk = MixKey64(0xFEED0000ULL + jid);
      eng.Schedule(tk, MakeScheduledEvent(tk, jid));
      active_jobs[victim] = jid;
    }
    benchmark::DoNotOptimize(sink);
  }
}
BENCHMARK(BM_DualIndexMixed_AbseilBtree);

}  // namespace
}  // namespace hotpath::episode20
