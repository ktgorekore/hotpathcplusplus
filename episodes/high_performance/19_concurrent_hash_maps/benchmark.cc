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
 * @brief Google Benchmark suite for Episode 19 ("Concurrent Hash Maps on 16
 *        Cores") across `CloudEdgeGateway` Workflow 1 (Read-Through
 *        `RoutePolicyCache`), Workflow 2 (Per-Node `ConnectionRateTable`
 *        Churn), and Workflow 4 (`ShardPerCoreConnectionEngine`).
 */

#include "benchmark/benchmark.h"

#include <cstddef>
#include <cstdint>
#include <memory>
#include <mutex>
#include <vector>

#include "common/concurrent_maps/concurrent_maps.h"

namespace hotpath::episode19 {
namespace {

constexpr std::size_t kBenchPolicyKeys = 262144;
constexpr std::size_t kBenchConnectionKeys = 262144;
constexpr std::size_t kTraceBatchSize = 4096;
constexpr std::size_t kMaxBenchThreads = 16;

/**
 * @brief Thread-safe lazy-initialized `RoutePolicyCache` map and trace bundle
 *        shared across Google Benchmark worker threads.
 * @tparam MapT Concurrent policy map adapter under test.
 * @tparam Skew Key skew regime for pre-generated trace operations.
 */
template <typename MapT, KeySkewMode Skew>
struct PolicySharedState {
  std::once_flag init_flag;
  std::unique_ptr<MapT> map;
  std::vector<std::vector<PolicyTraceOp>> traces;

  /**
   * @brief Populates the aged policy cache and traces once before timing.
   */
  void EnsureInit() {
    std::call_once(init_flag, [this]() {
      map = std::make_unique<MapT>(kBenchPolicyKeys * 2);
      PopulateAgedPolicyMap(*map, kBenchPolicyKeys, /*age_heap=*/true);
      const std::uint32_t write_pct =
          (Skew == KeySkewMode::kHotRoute25Pct) ? 1U : kDefaultPolicyWritePct;
      traces = BuildPolicyTraces(PolicyTraceOptions{
          .num_threads = kMaxBenchThreads,
          .ops_per_thread = kTraceBatchSize,
          .num_keys = kBenchPolicyKeys,
          .skew = Skew,
          .write_pct = write_pct,
      });
    });
  }
};

/**
 * @brief Google Benchmark measuring read-through `RoutePolicyCache` throughput
 *        across pinned worker threads.
 * @tparam MapT Concurrent policy map adapter under test.
 * @tparam Skew Key skew regime (`kUniform`, `kZipfian099`, or
 * `kHotRoute25Pct`).
 * @param state Google Benchmark thread state and iteration driver.
 */
template <typename MapT, KeySkewMode Skew>
void BM_RoutePolicyCache(benchmark::State& state) {
  static PolicySharedState<MapT, Skew> shared;
  shared.EnsureInit();
  PinCurrentThreadToCpu(state.thread_index());

  const auto& my_trace =
      shared.traces[static_cast<std::size_t>(state.thread_index()) %
                    kMaxBenchThreads];
  std::size_t idx = 0;
  std::uint64_t sink = 0;

  for (auto _ : state) {
    const auto& op = my_trace[idx & (kTraceBatchSize - 1)];
    ++idx;
    if (op.kind == TraceOpKind::kRead) {
      shared.map->ReadVisit(
          op.key, [&](const RoutePolicyValue& v) { sink ^= v.Digest(); });
    } else {
      RoutePolicyValue v = MakePolicyValue(op.new_rps);
      v.rate_limit_rps = op.new_rps;
      shared.map->Upsert(op.key, v);
      sink ^= op.new_rps;
    }
  }
  benchmark::DoNotOptimize(sink);
  state.SetItemsProcessed(state.iterations());
}

/**
 * @brief Thread-safe lazy-initialized `ConnectionRateTable` and churn trace
 *        bundle shared across Google Benchmark worker threads.
 * @tparam MapT Concurrent connection map adapter under test.
 * @tparam Skew Key skew regime for pre-generated trace operations.
 */
template <typename MapT, KeySkewMode Skew>
struct ConnectionSharedState {
  std::once_flag init_flag;
  std::unique_ptr<MapT> map;
  std::vector<std::vector<ConnectionTraceOp>> traces;

  /**
   * @brief Populates the aged connection table and traces once before timing.
   */
  void EnsureInit() {
    std::call_once(init_flag, [this]() {
      map = std::make_unique<MapT>(kBenchConnectionKeys * 2);
      PopulateAgedConnectionMap(*map, kBenchConnectionKeys, /*age_heap=*/true);
      traces = BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
          .num_threads = kMaxBenchThreads,
          .ops_per_thread = kTraceBatchSize,
          .initial_keys = kBenchConnectionKeys,
          .skew = Skew,
      });
    });
  }
};

/**
 * @brief Google Benchmark measuring per-node `ConnectionRateTable` churn across
 *        pinned worker threads.
 * @tparam MapT Concurrent connection map adapter under test.
 * @tparam Skew Key skew regime.
 * @param state Google Benchmark thread state and iteration driver.
 */
template <typename MapT, KeySkewMode Skew>
void BM_ConnectionRateChurn(benchmark::State& state) {
  static ConnectionSharedState<MapT, Skew> shared;
  shared.EnsureInit();
  PinCurrentThreadToCpu(state.thread_index());

  const auto& my_trace =
      shared.traces[static_cast<std::size_t>(state.thread_index()) %
                    kMaxBenchThreads];
  std::size_t idx = 0;
  std::uint64_t sink = 0;

  for (auto _ : state) {
    const auto& op = my_trace[idx & (kTraceBatchSize - 1)];
    ++idx;
    switch (op.kind) {
      case TraceOpKind::kRead:
        shared.map->ReadVisit(
            op.key, [&](const ConnectionRateState& c) { sink ^= c.Digest(); });
        break;
      case TraceOpKind::kUpdateTokensInPlace:
        shared.map->UpdateInPlace(op.key, [&](ConnectionRateState& c) {
          if (c.tokens_remaining > 0) --c.tokens_remaining;
          ++c.packets_forwarded;
          sink ^= c.tokens_remaining;
        });
        break;
      case TraceOpKind::kUpsert:
        shared.map->Upsert(op.key, MakeConnectionValue(op.arg));
        sink ^= 1ULL;
        break;
      case TraceOpKind::kErase:
        if (shared.map->Erase(op.key)) sink ^= 2ULL;
        break;
    }
  }
  benchmark::DoNotOptimize(sink);
  state.SetItemsProcessed(state.iterations());
}

/**
 * @brief Thread-safe lazy-initialized state for key-affine
 *        `ShardPerCoreConnectionEngine` benchmarking.
 */
struct ShardPerCoreBenchState {
  std::once_flag init_flag;
  std::unique_ptr<ShardPerCoreConnectionEngine> engine;
  std::vector<std::vector<ConnectionTraceOp>> affine_traces;

  /**
   * @brief Seeds per-core partitions and builds key-affine traces once.
   */
  void EnsureInit() {
    std::call_once(init_flag, [this]() {
      engine = std::make_unique<ShardPerCoreConnectionEngine>(
          kMaxBenchThreads, kBenchConnectionKeys * 2);
      for (std::size_t i = 0; i < kBenchConnectionKeys; ++i) {
        engine->SeedInitial(MakeConnectionKey(i), MakeConnectionValue(i));
      }
      affine_traces.assign(kMaxBenchThreads, {});
      auto raw = BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
          .num_threads = kMaxBenchThreads,
          .ops_per_thread = kTraceBatchSize * 2,
          .initial_keys = kBenchConnectionKeys,
          .skew = KeySkewMode::kUniform,
      });
      for (const auto& vec : raw) {
        for (const auto& op : vec) {
          const std::size_t owner = engine->OwnerCore(op.key);
          if (affine_traces[owner].size() < kTraceBatchSize) {
            affine_traces[owner].push_back(op);
          }
        }
      }
      for (std::size_t c = 0; c < kMaxBenchThreads; ++c) {
        if (affine_traces[c].empty()) continue;
        while (affine_traces[c].size() < kTraceBatchSize) {
          affine_traces[c].push_back(affine_traces[c][0]);
        }
      }
    });
  }
};

/**
 * @brief Benchmark: Key-Affine Shard-Per-Core Connection Table (zero locks,
 *        zero atomics when NIC/RSS routes connections to their owner core).
 * @param state Google Benchmark thread state and iteration driver.
 */
void BM_ConnectionChurn_ShardPerCoreKeyAffine(benchmark::State& state) {
  static ShardPerCoreBenchState shared;
  shared.EnsureInit();
  PinCurrentThreadToCpu(state.thread_index());

  const auto tid =
      static_cast<std::size_t>(state.thread_index()) % kMaxBenchThreads;
  const auto& my_trace = shared.affine_traces[tid];
  std::size_t idx = 0;
  std::uint64_t sink = 0;
  for (auto _ : state) {
    const auto& op = my_trace[idx & (kTraceBatchSize - 1)];
    ++idx;
    sink ^= shared.engine->ExecuteLocalOp(tid, op);
  }
  benchmark::DoNotOptimize(sink);
  state.SetItemsProcessed(state.iterations());
}

// Focused Contender Set Across Workflows 1, 2, 3 & 4
using AbslSharedPolicy =
    LockedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, true>;
using Shard256Policy =
    ShardedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, 256, false>;
using TbbChmPolicy =
    TbbConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>;
using BoostFlatPolicy =
    BoostConcurrentFlatMapAdapter<RoutePolicyKey, RoutePolicyValue>;
using FollySimdPolicy =
    FollyConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>;

BENCHMARK(BM_RoutePolicyCache<AbslSharedPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_RoutePolicyCache<Shard256Policy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_RoutePolicyCache<BoostFlatPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_RoutePolicyCache<FollySimdPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_RoutePolicyCache<BoostFlatPolicy, KeySkewMode::kHotRoute25Pct>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_RoutePolicyCache<FollySimdPolicy, KeySkewMode::kHotRoute25Pct>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_RoutePolicyCache<TbbChmPolicy, KeySkewMode::kHotRoute25Pct>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();

using Shard256Conn =
    ShardedAbslFlatMap<std::uint64_t, ConnectionRateState, 256>;
using TbbChmConn =
    TbbConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>;
using BoostFlatConn =
    BoostConcurrentFlatMapAdapter<std::uint64_t, ConnectionRateState>;
using FollySimdConn =
    FollyConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState>;

BENCHMARK(BM_ConnectionRateChurn<Shard256Conn, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_ConnectionRateChurn<TbbChmConn, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_ConnectionRateChurn<BoostFlatConn, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_ConnectionRateChurn<FollySimdConn, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_ConnectionChurn_ShardPerCoreKeyAffine)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();

}  // namespace
}  // namespace hotpath::episode19
