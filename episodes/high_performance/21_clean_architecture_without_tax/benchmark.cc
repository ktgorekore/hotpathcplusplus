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
 * @brief Production-scale Google Benchmark suite for Episode 21 ("Modular
 *        Software Without the Performance Tax").
 *
 * Benchmarks millions of telemetry spans (`8,388,608` spans = `~1.75 GB` live
 * row heap vs. `~0.71 GB` live columnar heap, plus `~0.97 GB` of transient
 * requested heap RAM per pass) and `4,194,304` W3C `traceparent` wire frames
 * (`~0.60 GB` wire text) across all 16 physical Zen 4 cores, reporting
 * sustained cluster throughput (`items_per_second`), task `p99` tail latency,
 * live RAM (`LiveRAM_MB`), and transient requested RAM (`ReqRAM_MB`).
 */

#include "benchmark/benchmark.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "common/modular_telemetry/modular_telemetry.h"

namespace hotpath::episode21 {
namespace {

/** @brief 8,388,608 spans (`8,192` batches of `1,024`, `~1.75 GB` row RAM). */
constexpr size_t kScaleSpanCount = 8'388'608;

/** @brief 4,194,304 W3C wire frames (`~0.60 GB` serialized wire strings). */
constexpr size_t kScaleWireCount = 4'194'304;

/** @brief 16 physical Zen 4 worker threads for concurrent node throughput. */
constexpr size_t kNodeWorkerThreads = 16;

/** @brief Pre-reserved sample capacity for per-wave percentile buffers. */
constexpr size_t kInitialWaveSampleCapacity = 64;

/** @brief Wire rejection-rate sweep arguments in basis points (`0%..5%`). */
constexpr int64_t kWireRejectBpsHealthy = 0;
constexpr int64_t kWireRejectBpsTraceNoise = 1;
constexpr int64_t kWireRejectBpsModerate = 100;
constexpr int64_t kWireRejectBpsBadDeploy = 500;

constexpr double kBytesPerMiB = 1024.0 * 1024.0;

/**
 * @brief Returns the shared immutable telemetry policy catalog singleton.
 * @return Shared `TelemetryPolicyCatalog` reference.
 */
const TelemetryPolicyCatalog& GetSharedCatalog() {
  static const TelemetryPolicyCatalog* const kCatalog =
      new TelemetryPolicyCatalog(BuildProductionPolicyCatalog());
  return *kCatalog;
}

/**
 * @brief Returns the shared `8,388,608`-span aged row dataset (`~1.75 GB`).
 * @return Shared `std::vector<RawTelemetrySpan>` reference.
 */
const std::vector<RawTelemetrySpan>& GetScaleRowSpans() {
  static const std::vector<RawTelemetrySpan>* const kSpans =
      new std::vector<RawTelemetrySpan>(
          BuildAgedSpanDataset(kScaleSpanCount, kDefaultSpanDatasetSeed));
  return *kSpans;
}

/**
 * @brief Returns the shared `8,388,608`-span columnar dataset (`~0.71 GB`).
 * @return Shared `std::vector<ColumnarSpanChunk>` reference.
 */
const std::vector<ColumnarSpanChunk>& GetScaleColumnarChunks() {
  static const std::vector<ColumnarSpanChunk>* const kChunks =
      new std::vector<ColumnarSpanChunk>(
          BuildColumnarSpanDataset(kScaleSpanCount, kDefaultSpanDatasetSeed));
  return *kChunks;
}

/**
 * @brief Computes the median across per-wave latency samples.
 * @param samples Per-wave latency measurements in milliseconds.
 * @return Median latency in milliseconds (or `0.0` if empty).
 */
double MedianWaveSample(std::vector<double> samples) {
  if (samples.empty()) {
    return 0.0;
  }
  std::sort(samples.begin(), samples.end());
  return samples[samples.size() / 2];
}

/**
 * @brief Collects per-wave `p50` and `p99` task latency observations across
 *        Google Benchmark iterations.
 */
struct WaveLatencyRecorder {
  std::vector<double> p50_waves_ms;
  std::vector<double> p99_waves_ms;

  WaveLatencyRecorder() {
    p50_waves_ms.reserve(kInitialWaveSampleCapacity);
    p99_waves_ms.reserve(kInitialWaveSampleCapacity);
  }

  void RecordWave(double p50_ms, double p99_ms) {
    p50_waves_ms.push_back(p50_ms);
    p99_waves_ms.push_back(p99_ms);
  }
};

/**
 * @brief Semantic counter summary exported after an 8.39M-span benchmark run.
 */
struct SpanScaleCounterSummary {
  uint64_t live_bytes = 0;
  uint64_t requested_bytes_per_wave = 0;
  const WaveLatencyRecorder* latency_waves = nullptr;
};

/**
 * @brief Semantic counter summary exported after a 4.19M-frame wire benchmark.
 */
struct WireScaleCounterSummary {
  uint64_t live_bytes = 0;
  uint64_t rejected_lines = 0;
  const WaveLatencyRecorder* latency_waves = nullptr;
};

/**
 * @brief Records multi-wave span throughput, live RAM, requested RAM, and
 *        median task `p50`/`p99` counters in Google Benchmark state.
 * @param state Google Benchmark state loop.
 * @param summary Semantic span counter summary.
 */
void RecordScaleCounters(benchmark::State& state,
                         const SpanScaleCounterSummary& summary) {
  state.SetItemsProcessed(state.iterations() *
                          static_cast<int64_t>(kScaleSpanCount));
  state.counters["LiveRAM_MB"] =
      static_cast<double>(summary.live_bytes) / kBytesPerMiB;
  state.counters["ReqRAM_MB"] =
      static_cast<double>(summary.requested_bytes_per_wave) / kBytesPerMiB;
  if (summary.latency_waves != nullptr) {
    state.counters["p50_ms"] =
        MedianWaveSample(summary.latency_waves->p50_waves_ms);
    state.counters["p99_ms"] =
        MedianWaveSample(summary.latency_waves->p99_waves_ms);
  }
}

// =============================================================================
// Scale Investigation 1 & 2 (16 Physical Cores, 8.39 Million Spans, Multi-GB)
// =============================================================================

/**
 * @brief 16-Core Fused Monolith (0 virtual calls, zero DTO wrappers, allocating
 *        only redacted `clean_route` strings for surviving spans): Tests
 *        whether collapsing clean modular interfaces into one monolithic loop
 *        eliminates heap allocation pressure across 16 cores.
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_16Core_FusedMonolith_OwnedDto(benchmark::State& state) {
  const auto& spans = GetScaleRowSpans();
  const auto& catalog = GetSharedCatalog();
  const uint64_t live_bytes = ComputeRowDatasetLiveBytes(spans);
  const uint64_t req_bytes = ComputeFusedMonolithRequestedBytesPerPass(spans);
  ParallelWorkerPool pool(kNodeWorkerThreads);
  ScaleExecutionStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelFusedMonolith(spans, catalog, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordScaleCounters(state, SpanScaleCounterSummary{
                                 .live_bytes = live_bytes,
                                 .requested_bytes_per_wave = req_bytes,
                                 .latency_waves = &waves,
                             });
}
BENCHMARK(BM_Scale8M_16Core_FusedMonolith_OwnedDto)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

/**
 * @brief 16-Core 4-Stage Modular Virtual Pipeline (`IValueSpanStage` with
 *        idiomatic `std::move` across separate-TU plugins).
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_16Core_Modular4Stage_ValueDto(benchmark::State& state) {
  const auto& spans = GetScaleRowSpans();
  const auto stages = MakeValueSpanPipeline(GetSharedCatalog());
  const uint64_t live_bytes = ComputeRowDatasetLiveBytes(spans);
  const uint64_t req_bytes = ComputeOwnedDtoRequestedBytesPerPass(spans);
  ParallelWorkerPool pool(kNodeWorkerThreads);
  ScaleExecutionStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelValuePipeline(spans, stages, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordScaleCounters(state, SpanScaleCounterSummary{
                                 .live_bytes = live_bytes,
                                 .requested_bytes_per_wave = req_bytes,
                                 .latency_waves = &waves,
                             });
}
BENCHMARK(BM_Scale8M_16Core_Modular4Stage_ValueDto)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

/**
 * @brief 16-Core 4-Stage Modular Borrowed-View Pipeline (`IViewSpanStage`,
 *        `0 MB` transient requested RAM over `1.75 GB` row-oriented spans).
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_16Core_Modular4Stage_BorrowedView(benchmark::State& state) {
  const auto& spans = GetScaleRowSpans();
  const auto stages = MakeViewSpanPipeline(GetSharedCatalog());
  const uint64_t live_bytes = ComputeRowDatasetLiveBytes(spans);
  ParallelWorkerPool pool(kNodeWorkerThreads);
  ScaleExecutionStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelViewPipeline(spans, stages, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordScaleCounters(state, SpanScaleCounterSummary{
                                 .live_bytes = live_bytes,
                                 .requested_bytes_per_wave = 0ULL,
                                 .latency_waves = &waves,
                             });
}
BENCHMARK(BM_Scale8M_16Core_Modular4Stage_BorrowedView)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

/**
 * @brief 16-Core 4-Stage Modular `IBatchSpanStage` over `1.75 GB` row structs
 *        (batching calls without changing underlying row memory layout).
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_16Core_Modular4Stage_RowBatch1024(benchmark::State& state) {
  const auto& spans = GetScaleRowSpans();
  const auto stages = MakeBatchSpanPipeline(GetSharedCatalog());
  const uint64_t live_bytes = ComputeRowDatasetLiveBytes(spans);
  ParallelWorkerPool pool(kNodeWorkerThreads);
  ScaleExecutionStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelRowBatchPipeline(spans, stages, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordScaleCounters(state, SpanScaleCounterSummary{
                                 .live_bytes = live_bytes,
                                 .requested_bytes_per_wave = 0ULL,
                                 .latency_waves = &waves,
                             });
}
BENCHMARK(BM_Scale8M_16Core_Modular4Stage_RowBatch1024)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

/**
 * @brief 16-Core 4-Stage Modular `IBatchSpanStage` over `ColumnarSpanChunk`
 *        (`OTel-Arrow` / `DuckDB` layout: shrinks live RAM by `> 1 GB` to
 *        `~0.71 GB` with `0 MB` requested transient RAM).
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_16Core_Modular4Stage_ColumnarBatch1024(
    benchmark::State& state) {
  const auto& chunks = GetScaleColumnarChunks();
  const auto stages = MakeBatchSpanPipeline(GetSharedCatalog());
  const uint64_t live_bytes = ComputeColumnarDatasetLiveBytes(chunks);
  ParallelWorkerPool pool(kNodeWorkerThreads);
  ScaleExecutionStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelColumnarBatchPipeline(chunks, stages, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordScaleCounters(state, SpanScaleCounterSummary{
                                 .live_bytes = live_bytes,
                                 .requested_bytes_per_wave = 0ULL,
                                 .latency_waves = &waves,
                             });
}
BENCHMARK(BM_Scale8M_16Core_Modular4Stage_ColumnarBatch1024)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

// =============================================================================
// Single-Core Multi-GB `8.39M`-Span Runners for Exact `perf stat` DRAM Counters
// =============================================================================

/**
 * @brief Single-core `8.39M`-span `ValueSpanPipeline` (`1.75 GB` live +
 *        `0.97 GB` requested RAM) for `perf stat` DRAM/TLB profiling.
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_1Core_ValueDto(benchmark::State& state) {
  const auto& spans = GetScaleRowSpans();
  const auto stages = MakeValueSpanPipeline(GetSharedCatalog());
  for (auto _ : state) {
    PipelineMetricsSnapshot snap = ExecuteValueSpanPipeline(spans, stages);
    benchmark::DoNotOptimize(snap);
  }
  state.SetItemsProcessed(state.iterations() *
                          static_cast<int64_t>(kScaleSpanCount));
}
BENCHMARK(BM_Scale8M_1Core_ValueDto)->Unit(benchmark::kMillisecond);

/**
 * @brief Single-core `8.39M`-span `ViewSpanPipeline` (`1.75 GB` live row RAM,
 *        `0 MB` requested RAM) for `perf stat` DRAM/TLB profiling.
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_1Core_BorrowedView(benchmark::State& state) {
  const auto& spans = GetScaleRowSpans();
  const auto stages = MakeViewSpanPipeline(GetSharedCatalog());
  for (auto _ : state) {
    PipelineMetricsSnapshot snap = ExecuteViewSpanPipeline(spans, stages);
    benchmark::DoNotOptimize(snap);
  }
  state.SetItemsProcessed(state.iterations() *
                          static_cast<int64_t>(kScaleSpanCount));
}
BENCHMARK(BM_Scale8M_1Core_BorrowedView)->Unit(benchmark::kMillisecond);

/**
 * @brief Single-core `8.39M`-span `ColumnarBatch1024` (`0.71 GB` live columnar
 *        RAM, `0 MB` requested RAM) for `perf stat` DRAM/TLB profiling.
 * @param state Google Benchmark state loop.
 */
void BM_Scale8M_1Core_ColumnarBatch1024(benchmark::State& state) {
  const auto& chunks = GetScaleColumnarChunks();
  const auto stages = MakeBatchSpanPipeline(GetSharedCatalog());
  for (auto _ : state) {
    PipelineMetricsSnapshot snap = ExecuteColumnarBatchPipeline(chunks, stages);
    benchmark::DoNotOptimize(snap);
  }
  state.SetItemsProcessed(state.iterations() *
                          static_cast<int64_t>(kScaleSpanCount));
}
BENCHMARK(BM_Scale8M_1Core_ColumnarBatch1024)->Unit(benchmark::kMillisecond);

// =============================================================================
// Scale Investigation 3: 4.19 Million W3C Wire Lines Across 16 Physical Cores
// =============================================================================

/**
 * @brief Records multi-wave W3C wire ingestion throughput, live RAM, rejected
 *        frames, and median task `p50`/`p99` counters in Google Benchmark.
 * @param state Google Benchmark state loop.
 * @param summary Semantic wire counter summary.
 */
void RecordWireScaleCounters(benchmark::State& state,
                             const WireScaleCounterSummary& summary) {
  state.SetItemsProcessed(state.iterations() *
                          static_cast<int64_t>(kScaleWireCount));
  state.counters["LiveRAM_MB"] =
      static_cast<double>(summary.live_bytes) / kBytesPerMiB;
  state.counters["Rejected"] = static_cast<double>(summary.rejected_lines);
  if (summary.latency_waves != nullptr) {
    state.counters["p50_ms"] =
        MedianWaveSample(summary.latency_waves->p50_waves_ms);
    state.counters["p99_ms"] =
        MedianWaveSample(summary.latency_waves->p99_waves_ms);
  }
}

/**
 * @brief 16-Core W3C wire ingestion throwing `WireParseException` across 3
 *        Clean Architecture layers (`4.19M` lines; `209,716` throws at 5%).
 * @param state Google Benchmark state loop (`state.range(0)` = `error_bps`).
 */
void BM_Scale4M_16Core_WireExceptions(benchmark::State& state) {
  const uint32_t bps = static_cast<uint32_t>(state.range(0));
  const auto lines = BuildAgedWireLineDataset(
      WireDatasetOptions{.count = kScaleWireCount, .error_bps = bps});
  const uint64_t live_bytes = ComputeWireDatasetLiveBytes(lines);
  const auto controller =
      MakeProductionWireIngressController(GetSharedCatalog());
  ParallelWorkerPool pool(kNodeWorkerThreads);
  WireScaleStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelWireExceptions(lines, *controller, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordWireScaleCounters(state,
                          WireScaleCounterSummary{
                              .live_bytes = live_bytes,
                              .rejected_lines = stats.summary.rejected_lines,
                              .latency_waves = &waves,
                          });
}
BENCHMARK(BM_Scale4M_16Core_WireExceptions)
    ->Arg(kWireRejectBpsHealthy)
    ->Arg(kWireRejectBpsTraceNoise)
    ->Arg(kWireRejectBpsModerate)
    ->Arg(kWireRejectBpsBadDeploy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

/**
 * @brief 16-Core W3C wire ingestion returning `absl::StatusOr` across 3 layers.
 * @param state Google Benchmark state loop (`state.range(0)` = `error_bps`).
 */
void BM_Scale4M_16Core_WireAbseilStatusOr(benchmark::State& state) {
  const uint32_t bps = static_cast<uint32_t>(state.range(0));
  const auto lines = BuildAgedWireLineDataset(
      WireDatasetOptions{.count = kScaleWireCount, .error_bps = bps});
  const uint64_t live_bytes = ComputeWireDatasetLiveBytes(lines);
  const auto controller =
      MakeProductionWireIngressController(GetSharedCatalog());
  ParallelWorkerPool pool(kNodeWorkerThreads);
  WireScaleStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelWireStatusOr(lines, *controller, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordWireScaleCounters(state,
                          WireScaleCounterSummary{
                              .live_bytes = live_bytes,
                              .rejected_lines = stats.summary.rejected_lines,
                              .latency_waves = &waves,
                          });
}
BENCHMARK(BM_Scale4M_16Core_WireAbseilStatusOr)
    ->Arg(kWireRejectBpsHealthy)
    ->Arg(kWireRejectBpsTraceNoise)
    ->Arg(kWireRejectBpsModerate)
    ->Arg(kWireRejectBpsBadDeploy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

/**
 * @brief 16-Core W3C wire ingestion returning `Expected<T, E>` across 3 layers.
 * @param state Google Benchmark state loop (`state.range(0)` = `error_bps`).
 */
void BM_Scale4M_16Core_WireExpected(benchmark::State& state) {
  const uint32_t bps = static_cast<uint32_t>(state.range(0));
  const auto lines = BuildAgedWireLineDataset(
      WireDatasetOptions{.count = kScaleWireCount, .error_bps = bps});
  const uint64_t live_bytes = ComputeWireDatasetLiveBytes(lines);
  const auto controller =
      MakeProductionWireIngressController(GetSharedCatalog());
  ParallelWorkerPool pool(kNodeWorkerThreads);
  WireScaleStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelWireExpected(lines, *controller, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordWireScaleCounters(state,
                          WireScaleCounterSummary{
                              .live_bytes = live_bytes,
                              .rejected_lines = stats.summary.rejected_lines,
                              .latency_waves = &waves,
                          });
}
BENCHMARK(BM_Scale4M_16Core_WireExpected)
    ->Arg(kWireRejectBpsHealthy)
    ->Arg(kWireRejectBpsTraceNoise)
    ->Arg(kWireRejectBpsModerate)
    ->Arg(kWireRejectBpsBadDeploy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

/**
 * @brief 16-Core W3C wire ingestion using 1,024-line batch collectors across
 *        3 Clean Architecture layers.
 * @param state Google Benchmark state loop (`state.range(0)` = `error_bps`).
 */
void BM_Scale4M_16Core_WireBatchCollector(benchmark::State& state) {
  const uint32_t bps = static_cast<uint32_t>(state.range(0));
  const auto lines = BuildAgedWireLineDataset(
      WireDatasetOptions{.count = kScaleWireCount, .error_bps = bps});
  const uint64_t live_bytes = ComputeWireDatasetLiveBytes(lines);
  const auto controller =
      MakeProductionWireIngressController(GetSharedCatalog());
  ParallelWorkerPool pool(kNodeWorkerThreads);
  WireScaleStats stats{};
  WaveLatencyRecorder waves;

  for (auto _ : state) {
    stats = ExecuteParallelWireBatchCollector(lines, *controller, pool);
    waves.RecordWave(stats.p50_task_ms, stats.p99_task_ms);
    benchmark::DoNotOptimize(stats);
  }
  RecordWireScaleCounters(state,
                          WireScaleCounterSummary{
                              .live_bytes = live_bytes,
                              .rejected_lines = stats.summary.rejected_lines,
                              .latency_waves = &waves,
                          });
}
BENCHMARK(BM_Scale4M_16Core_WireBatchCollector)
    ->Arg(kWireRejectBpsHealthy)
    ->Arg(kWireRejectBpsTraceNoise)
    ->Arg(kWireRejectBpsModerate)
    ->Arg(kWireRejectBpsBadDeploy)
    ->UseRealTime()
    ->Unit(benchmark::kMillisecond);

}  // namespace
}  // namespace hotpath::episode21
