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
 *        Cores") across `CloudEdgeGateway` Story 1 (Uniform & YCSB Zipfian
 *        `s = 0.99` `95R/5W`), Story 2 (`50R/25I/25E` Session Eviction Churn),
 *        and Story 3 (`RcuSnapshotDirectory` & `ShardPerCoreSessionEngine`).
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
constexpr std::size_t kBenchSessionKeys = 262144;
constexpr std::size_t kTraceBatchSize = 4096;
constexpr std::size_t kMaxBenchThreads = 16;

/**
 * @brief Thread-safe lazy-initialized Story 1 policy map and trace bundle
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
   * @brief Populates the aged policy map and traces exactly once before timing.
   */
  void EnsureInit() {
    std::call_once(init_flag, [this]() {
      map = std::make_unique<MapT>(kBenchPolicyKeys * 2);
      PopulateAgedPolicyMap(*map, kBenchPolicyKeys, /*age_heap=*/true);
      traces = BuildPolicyTraces(kMaxBenchThreads, kTraceBatchSize,
                                 kBenchPolicyKeys, Skew, 5);
    });
  }
};

/**
 * @brief Google Benchmark measuring Story 1 `95R/5W` tenant feature-flag &
 *        rate-policy throughput across pinned worker threads.
 * @tparam MapT Concurrent policy map adapter under test.
 * @tparam Skew Key skew regime (`kUniform`, `kZipfian099`, or viral surge).
 * @param state Google Benchmark thread state and iteration driver.
 */
template <typename MapT, KeySkewMode Skew>
void BM_PolicyDirectory(benchmark::State& state) {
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
          op.key, [&](const FeaturePolicyValue& v) { sink ^= v.Digest(); });
    } else {
      FeaturePolicyValue v = MakePolicyValue(op.new_rps);
      v.rate_limit_rps = op.new_rps;
      shared.map->Upsert(op.key, v);
      sink ^= op.new_rps;
    }
  }
  benchmark::DoNotOptimize(sink);
  state.SetItemsProcessed(state.iterations());
}

/**
 * @brief Thread-safe lazy-initialized Story 2 session cache and churn trace
 *        bundle shared across Google Benchmark worker threads.
 * @tparam MapT Concurrent session map adapter under test.
 * @tparam Skew Key skew regime for pre-generated trace operations.
 */
template <typename MapT, KeySkewMode Skew>
struct SessionSharedState {
  std::once_flag init_flag;
  std::unique_ptr<MapT> map;
  std::vector<std::vector<SessionTraceOp>> traces;

  /**
   * @brief Populates the aged session cache and traces once before timing.
   */
  void EnsureInit() {
    std::call_once(init_flag, [this]() {
      map = std::make_unique<MapT>(kBenchSessionKeys * 2);
      PopulateAgedSessionMap(*map, kBenchSessionKeys, /*age_heap=*/true);
      traces = BuildSessionChurnTraces(kMaxBenchThreads, kTraceBatchSize,
                                       kBenchSessionKeys, Skew);
    });
  }
};

/**
 * @brief Google Benchmark measuring Story 2 `50R/25I/25E` active session
 *        eviction churn across pinned worker threads.
 * @tparam MapT Concurrent session map adapter under test.
 * @tparam Skew Key skew regime.
 * @param state Google Benchmark thread state and iteration driver.
 */
template <typename MapT, KeySkewMode Skew>
void BM_SessionChurn(benchmark::State& state) {
  static SessionSharedState<MapT, Skew> shared;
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
            op.key, [&](const SessionState& s) { sink ^= s.Digest(); });
        break;
      case TraceOpKind::kUpdateQuotaInPlace:
        shared.map->UpdateInPlace(op.key, [&](SessionState& s) {
          if (s.quota_remaining > 0) --s.quota_remaining;
          ++s.requests_served;
          sink ^= s.quota_remaining;
        });
        break;
      case TraceOpKind::kUpsert:
        shared.map->Upsert(op.key, MakeSessionValue(op.arg));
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
 * @brief Thread-safe lazy-initialized state for Story 3 key-affine
 *        `ShardPerCoreSessionEngine` benchmarking.
 */
struct ShardPerCoreBenchState {
  std::once_flag init_flag;
  std::unique_ptr<ShardPerCoreSessionEngine> engine;
  std::vector<std::vector<SessionTraceOp>> affine_traces;

  /**
   * @brief Seeds per-core partitions and builds key-affine traces once.
   */
  void EnsureInit() {
    std::call_once(init_flag, [this]() {
      engine = std::make_unique<ShardPerCoreSessionEngine>(
          kMaxBenchThreads, kBenchSessionKeys * 2);
      for (std::size_t i = 0; i < kBenchSessionKeys; ++i) {
        engine->SeedInitial(MakeSessionKey(i), MakeSessionValue(i));
      }
      affine_traces.assign(kMaxBenchThreads, {});
      auto raw =
          BuildSessionChurnTraces(kMaxBenchThreads, kTraceBatchSize * 2,
                                  kBenchSessionKeys, KeySkewMode::kUniform);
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
 * @brief Benchmark: Key-Affine Shard-Per-Core Session Cache (zero locks, zero
 *        atomics when ingress routes keys directly to owner core).
 * @param state Google Benchmark thread state and iteration driver.
 */
void BM_SessionChurn_ShardPerCoreKeyAffine(benchmark::State& state) {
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

// Story 1: Zipfian s=0.99 Read-Heavy (95R / 5W) Scaling Across 1, 8, 16T
using StdSharedPolicy =
    StdUnorderedSharedMutexMap<TenantPolicyKey, FeaturePolicyValue>;
using AbslSharedPolicy =
    LockedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, true>;
using Shard256Policy =
    ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 256, false>;
using TbbChmPolicy =
    TbbConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue>;
using BoostFlatPolicy =
    BoostConcurrentFlatMapAdapter<TenantPolicyKey, FeaturePolicyValue>;
using FollyBucketPolicy =
    FollyConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue, false>;
using FollySimdPolicy =
    FollyConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue, true>;

BENCHMARK(BM_PolicyDirectory<StdSharedPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_PolicyDirectory<AbslSharedPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_PolicyDirectory<Shard256Policy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_PolicyDirectory<TbbChmPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_PolicyDirectory<BoostFlatPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_PolicyDirectory<FollyBucketPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_PolicyDirectory<FollySimdPolicy, KeySkewMode::kZipfian099>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();

// Story 2: High-Churn Session Cache (50R / 25I / 25E) Scaling
using Shard256Session = ShardedAbslFlatMap<std::uint64_t, SessionState, 256>;
using TbbChmSession = TbbConcurrentHashMapAdapter<std::uint64_t, SessionState>;
using BoostFlatSession =
    BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState>;
using FollySimdSession =
    FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true>;

BENCHMARK(BM_SessionChurn<Shard256Session, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_SessionChurn<TbbChmSession, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_SessionChurn<BoostFlatSession, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_SessionChurn<FollySimdSession, KeySkewMode::kUniform>)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();
BENCHMARK(BM_SessionChurn_ShardPerCoreKeyAffine)
    ->Threads(1)
    ->Threads(8)
    ->Threads(16)
    ->UseRealTime();

}  // namespace
}  // namespace hotpath::episode19
