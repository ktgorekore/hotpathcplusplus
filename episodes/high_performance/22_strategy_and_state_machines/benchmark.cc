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
 * @brief Production-scale Google Benchmark suite for Episode 22 ("Strategy vs.
 *        State Machines: Open Plugins vs. Closed Domain Rules").
 *
 * Pre-allocates `4,194,304` active concurrent `PaymentIntent` sessions across
 * `1,024` partitions (`absl::flat_hash_map<uint64_t, uint32_t>` real
 * `intent_id` lookup) and measures pure steady-state execution across
 * `16,777,216` interleaved lifecycle events on 16 physical Zen 4 cores. Reports
 * cluster throughput (`items_per_second`), `1,024`-task `p50` & `p99` latency
 * (`ms`), live intent RAM (`LiveRAM_MB`), steady-state transition heap churn
 * (`TransAlloc_MB`, `TransAllocs_M`), and live checkout gateway macro impact.
 */

#include "benchmark/benchmark.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "common/payment_orchestrator/payment_orchestrator.h"

namespace hotpath::episode22 {
namespace {

constexpr double kBytesPerMiB = 1024.0 * 1024.0;
constexpr double kEventsPer100M = 100'000'000.0;
constexpr double kMillisecondsPerSecond = 1'000.0;
constexpr double kNanosecondsPerMillisecond = 1'000'000.0;
constexpr double kMillionsDivisor = 1'000'000.0;
constexpr double kPercentScaleFactor = 100.0;
constexpr size_t kInitialWaveSampleCapacity = 32;
constexpr size_t kSingleCoreThreads = 1;

const MerchantPolicyCatalog& GetSharedCatalog() {
  static const MerchantPolicyCatalog* const kCatalog =
      new MerchantPolicyCatalog(BuildMerchantPolicyCatalog());
  return *kCatalog;
}

const OpenRailStrategyRegistry& GetSharedRegistry() {
  static const OpenRailStrategyRegistry* const kRegistry =
      new OpenRailStrategyRegistry(CreateOpenRailStrategyRegistry());
  return *kRegistry;
}

const PaymentWorkload& GetScaleWorkload() {
  static const PaymentWorkload* const kWorkload =
      new PaymentWorkload(BuildPaymentWorkload(WorkloadBuildConfig{
          .total_intents = kScaleIntentCount,
          .slice_count = kParallelSliceCount,
          .seed = kDefaultPaymentDatasetSeed,
      }));
  return *kWorkload;
}

const GatewayIdempotencyIndex& GetScaleGatewayIdempotency() {
  static const GatewayIdempotencyIndex* const kIndex =
      new GatewayIdempotencyIndex(
          BuildGatewayIdempotencyIndex(GetScaleWorkload()));
  return *kIndex;
}

double MedianSample(std::vector<double> samples) {
  if (samples.empty()) {
    return 0.0;
  }
  std::sort(samples.begin(), samples.end());
  return samples[samples.size() / 2];
}

struct WaveMetricsRecorder {
  std::vector<double> wall_ms;
  std::vector<double> task_p50_ms;
  std::vector<double> task_p99_ms;
  size_t live_ram_bytes = 0;
  size_t trans_alloc_bytes = 0;
  uint64_t trans_allocs = 0;

  WaveMetricsRecorder() {
    wall_ms.reserve(kInitialWaveSampleCapacity);
    task_p50_ms.reserve(kInitialWaveSampleCapacity);
    task_p99_ms.reserve(kInitialWaveSampleCapacity);
  }

  void Record(const OrchestratorRunResult& res) {
    wall_ms.push_back(res.wall_ms);
    task_p50_ms.push_back(res.task_p50_ms);
    task_p99_ms.push_back(res.task_p99_ms);
    live_ram_bytes = res.live_intent_ram_bytes;
    trans_alloc_bytes = res.transition_alloc_bytes;
    trans_allocs = res.transition_alloc_count;
  }

  void PublishCounters(benchmark::State& state, size_t events_per_wave) const {
    const double med_wall_ms = MedianSample(wall_ms);
    const double events_per_sec =
        med_wall_ms > 0.0
            ? (static_cast<double>(events_per_wave) * kMillisecondsPerSecond) /
                  med_wall_ms
            : 0.0;
    const double reconcile_100m_sec =
        events_per_sec > 0.0 ? (kEventsPer100M / events_per_sec) : 0.0;
    state.SetItemsProcessed(static_cast<int64_t>(state.iterations()) *
                            static_cast<int64_t>(events_per_wave));
    state.counters["LiveRAM_MB"] =
        static_cast<double>(live_ram_bytes) / kBytesPerMiB;
    state.counters["TransAlloc_MB"] =
        static_cast<double>(trans_alloc_bytes) / kBytesPerMiB;
    state.counters["TransAllocs_M"] =
        static_cast<double>(trans_allocs) / kMillionsDivisor;
    state.counters["task_p50_ms"] = MedianSample(task_p50_ms);
    state.counters["task_p99_ms"] = MedianSample(task_p99_ms);
    state.counters["Reconcile100M_s"] = reconcile_100m_sec;
  }
};

template <typename SessionPoolType, typename RunWaveFn>
void RunSteadyStateBenchmark(benchmark::State& state, RunWaveFn&& run_wave) {
  const PaymentWorkload& workload = GetScaleWorkload();
  SessionPoolType pool;
  // Pre-initialize before timing so `--benchmark_min_time=1x` perf stat runs
  // execute zero resets and zero PauseTiming calls inside the timed region.
  pool.ResetToInitialCreated(workload);

  WaveMetricsRecorder rec;
  size_t iter_idx = 0;
  for (auto _ : state) {
    if (iter_idx++ > 0) {
      state.PauseTiming();
      pool.ResetToInitialCreated(workload);
      state.ResumeTiming();
    }
    OrchestratorRunResult res = run_wave(workload, pool);
    benchmark::DoNotOptimize(res.summary.state_audit_checksum);
    rec.Record(res);
  }
  rec.PublishCounters(state, workload.total_events);
}

// =============================================================================
// 16-Core Production Scale Steady-State Benchmarks (4.19M Intents, 1,024 Tasks)
// =============================================================================

/**
 * @brief 16-core steady-state benchmark for Stage 1 (`FlagSoupPaymentRecord` +
 *        monolithic rail switch).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_16Core_Stage1_FlagBased(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  RunSteadyStateBenchmark<FlagSoupSessionPool>(
      state, [&](const PaymentWorkload& wl, FlagSoupSessionPool& pool) {
        return ExecuteFlagSoupWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .worker_threads = kNodeWorkerThreads,
            },
            pool);
      });
}

/**
 * @brief 16-core steady-state benchmark for Stage 2A (open Strategy +
 *        heap-allocated stateful GoF State objects).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_16Core_Stage2A_StatefulGoF(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<StatefulGofSessionPool>(
      state, [&](const PaymentWorkload& wl, StatefulGofSessionPool& pool) {
        return ExecuteStatefulGofWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kNodeWorkerThreads,
            },
            pool);
      });
}

/**
 * @brief 16-core steady-state benchmark for Stage 2B (open Strategy +
 *        stateless Flyweight GoF State singletons over fat context).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_16Core_Stage2B_FlyweightGoF(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<FlyweightGofSessionPool>(
      state, [&](const PaymentWorkload& wl, FlyweightGofSessionPool& pool) {
        return ExecuteFlyweightGofWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kNodeWorkerThreads,
            },
            pool);
      });
}

/**
 * @brief 16-core steady-state benchmark for Stage 3 (open Strategy + closed
 *        inline `std::variant` payment state machine).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_16Core_Stage3_OpenStrategy_ClosedVariant(
    benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<VariantSessionPool>(
      state, [&](const PaymentWorkload& wl, VariantSessionPool& pool) {
        return ExecuteModernVariantWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kNodeWorkerThreads,
            },
            pool);
      });
}

/**
 * @brief 16-core steady-state benchmark for Stage 4A Check 1 (closing Strategy
 *        with `std::variant` + closed inline `std::variant` state machine).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_16Core_Stage4A_ClosedVariantStrategy(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  RunSteadyStateBenchmark<VariantSessionPool>(
      state, [&](const PaymentWorkload& wl, VariantSessionPool& pool) {
        return ExecuteClosedVariantStrategyWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .worker_threads = kNodeWorkerThreads,
            },
            pool);
      });
}

/**
 * @brief 16-core steady-state benchmark for Stage 4A Check 2 (closing Strategy
 *        with C++20 `PaymentRailConcept` + closed `std::variant` FSM).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_16Core_Stage4A_StaticConceptStrategy(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  RunSteadyStateBenchmark<VariantSessionPool>(
      state, [&](const PaymentWorkload& wl, VariantSessionPool& pool) {
        return ExecuteStaticConceptStrategyWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .worker_threads = kNodeWorkerThreads,
            },
            pool);
      });
}

/**
 * @brief 16-core steady-state benchmark for Stage 4B (rail-partitioned batched
 *        open Strategy `EvaluateBatch` + closed `std::variant` FSM).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_16Core_Stage4B_BatchedOpenStrategy(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<VariantSessionPool>(
      state, [&](const PaymentWorkload& wl, VariantSessionPool& pool) {
        return ExecuteBatchedOpenStrategyWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kNodeWorkerThreads,
            },
            pool);
      });
}

// =============================================================================
// Single-Core Steady-State PMU Forensic Benchmarks (`--benchmark_min_time=1x`)
// =============================================================================

/**
 * @brief Single-core PMU forensic benchmark for Stage 1 (`FlagBased`).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_1Core_Stage1_FlagBased(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  RunSteadyStateBenchmark<FlagSoupSessionPool>(
      state, [&](const PaymentWorkload& wl, FlagSoupSessionPool& pool) {
        return ExecuteFlagSoupWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .worker_threads = kSingleCoreThreads,
            },
            pool);
      });
}

/**
 * @brief Single-core PMU forensic benchmark for Stage 2A (`StatefulGoF`).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_1Core_Stage2A_StatefulGoF(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<StatefulGofSessionPool>(
      state, [&](const PaymentWorkload& wl, StatefulGofSessionPool& pool) {
        return ExecuteStatefulGofWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kSingleCoreThreads,
            },
            pool);
      });
}

/**
 * @brief Single-core PMU forensic benchmark for Stage 2B (`FlyweightGoF`).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_1Core_Stage2B_FlyweightGoF(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<FlyweightGofSessionPool>(
      state, [&](const PaymentWorkload& wl, FlyweightGofSessionPool& pool) {
        return ExecuteFlyweightGofWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kSingleCoreThreads,
            },
            pool);
      });
}

/**
 * @brief Single-core PMU forensic benchmark for Stage 3 (`OpenStrategy` +
 *        closed inline `std::variant` FSM).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_1Core_Stage3_OpenStrategy_ClosedVariant(
    benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<VariantSessionPool>(
      state, [&](const PaymentWorkload& wl, VariantSessionPool& pool) {
        return ExecuteModernVariantWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kSingleCoreThreads,
            },
            pool);
      });
}

/**
 * @brief Single-core PMU forensic benchmark for Stage 4A (`StaticConcept`).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_1Core_Stage4A_StaticConceptStrategy(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  RunSteadyStateBenchmark<VariantSessionPool>(
      state, [&](const PaymentWorkload& wl, VariantSessionPool& pool) {
        return ExecuteStaticConceptStrategyWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .worker_threads = kSingleCoreThreads,
            },
            pool);
      });
}

/**
 * @brief Single-core PMU forensic benchmark for Stage 4B (`BatchedOpen`).
 * @param state Google Benchmark execution state.
 */
void BM_Scale16M_1Core_Stage4B_BatchedOpenStrategy(benchmark::State& state) {
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  RunSteadyStateBenchmark<VariantSessionPool>(
      state, [&](const PaymentWorkload& wl, VariantSessionPool& pool) {
        return ExecuteBatchedOpenStrategyWave(
            WaveExecutionConfig{
                .workload = &wl,
                .catalog = &catalog,
                .registry = &registry,
                .worker_threads = kSingleCoreThreads,
            },
            pool);
      });
}

// =============================================================================
// Stage 4 Macro Reality Check: Live Checkout Gateway Request Path (16 Cores)
// =============================================================================

/**
 * @brief Shared 16-core runner for the 2.10M-request live checkout gateway.
 * @param state Google Benchmark execution state.
 * @param mode Open virtual plugin vs. closed variant vs. static concept mode.
 */
void RunGatewayBenchmark(benchmark::State& state, GatewayStrategyMode mode) {
  const PaymentWorkload& workload = GetScaleWorkload();
  const MerchantPolicyCatalog& catalog = GetSharedCatalog();
  const OpenRailStrategyRegistry& registry = GetSharedRegistry();
  const GatewayIdempotencyIndex& idem = GetScaleGatewayIdempotency();

  std::vector<double> wall_samples;
  std::vector<double> p99_samples;
  wall_samples.reserve(kInitialWaveSampleCapacity);
  p99_samples.reserve(kInitialWaveSampleCapacity);
  uint64_t requests_per_wave = 0;

  for (auto _ : state) {
    GatewayCheckResult res = ExecuteLiveGatewayCheck(LiveGatewayRunConfig{
        .workload = &workload,
        .catalog = &catalog,
        .registry = &registry,
        .idempotency_index = &idem,
        .mode = mode,
        .worker_threads = kNodeWorkerThreads,
    });
    benchmark::DoNotOptimize(res.total_fee_cents);
    wall_samples.push_back(res.wall_ms);
    p99_samples.push_back(res.task_p99_ms);
    requests_per_wave = res.processed_requests;
  }
  const double med_wall_ms = MedianSample(wall_samples);
  const double ns_per_req_cluster =
      requests_per_wave > 0 ? (med_wall_ms * kNanosecondsPerMillisecond) /
                                  static_cast<double>(requests_per_wave)
                            : 0.0;
  const double cpu_ns_per_req =
      ns_per_req_cluster * static_cast<double>(kNodeWorkerThreads);
  const double share_of_120ms_pct =
      (cpu_ns_per_req /
       (kExternalBankRoundTripMs * kNanosecondsPerMillisecond)) *
      kPercentScaleFactor;

  state.SetItemsProcessed(static_cast<int64_t>(state.iterations()) *
                          static_cast<int64_t>(requests_per_wave));
  state.counters["CPU_ns_per_req"] = cpu_ns_per_req;
  state.counters["task_p99_ms"] = MedianSample(p99_samples);
  state.counters["ShareOf120msBankRTT_pct"] = share_of_120ms_pct;
}

/**
 * @brief 16-core live checkout gateway benchmark keeping `IPaymentRailStrategy`
 *        open via virtual plugin dispatch.
 * @param state Google Benchmark execution state.
 */
void BM_Gateway2M_16Core_OpenVirtualStrategy(benchmark::State& state) {
  RunGatewayBenchmark(state, GatewayStrategyMode::kOpenVirtualPlugin);
}

/**
 * @brief 16-core live checkout gateway benchmark closing Strategy via
 *        `std::variant` + `std::visit`.
 * @param state Google Benchmark execution state.
 */
void BM_Gateway2M_16Core_ClosedVariantStrategy(benchmark::State& state) {
  RunGatewayBenchmark(state, GatewayStrategyMode::kClosedVariantDispatch);
}

/**
 * @brief 16-core live checkout gateway benchmark closing Strategy via static
 *        C++20 `PaymentRailConcept` dispatch.
 * @param state Google Benchmark execution state.
 */
void BM_Gateway2M_16Core_StaticConceptStrategy(benchmark::State& state) {
  RunGatewayBenchmark(state, GatewayStrategyMode::kStaticConceptDispatch);
}

BENCHMARK(BM_Scale16M_16Core_Stage1_FlagBased)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_16Core_Stage2A_StatefulGoF)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_16Core_Stage2B_FlyweightGoF)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_16Core_Stage3_OpenStrategy_ClosedVariant)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_16Core_Stage4A_ClosedVariantStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_16Core_Stage4A_StaticConceptStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_16Core_Stage4B_BatchedOpenStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

BENCHMARK(BM_Scale16M_1Core_Stage1_FlagBased)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_1Core_Stage2A_StatefulGoF)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_1Core_Stage2B_FlyweightGoF)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_1Core_Stage3_OpenStrategy_ClosedVariant)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_1Core_Stage4A_StaticConceptStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Scale16M_1Core_Stage4B_BatchedOpenStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

BENCHMARK(BM_Gateway2M_16Core_OpenVirtualStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Gateway2M_16Core_ClosedVariantStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);
BENCHMARK(BM_Gateway2M_16Core_StaticConceptStrategy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

}  // namespace
}  // namespace hotpath::episode22
