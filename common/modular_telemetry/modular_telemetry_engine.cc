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

#include <unistd.h>

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <thread>
#include <utility>
#include <vector>

#include "absl/strings/str_cat.h"
#include "common/modular_telemetry/modular_telemetry.h"

namespace hotpath::episode21 {
namespace {

constexpr std::array<std::string_view, 8> kHttpTargets = {
    "/api/v2/checkout/authorize?client=ios&token=9f81c2e4a7b3",
    "/api/v2/checkout/confirm?order_ref=88219&session=ab41f90c",
    "/api/v2/payments/settle",
    "/api/v2/catalog/reserve?sku=SKU-99214&warehouse=eu-west-1",
    "/api/v2/search/query?q=mechanical+keyboard&page=1",
    "/api/v2/accounts/refresh?device_id=441092a",
    "/api/v2/billing/rollup",
    "/internal/healthz/readiness?probe=kubelet",
};

constexpr std::array<std::string_view, kServiceDictionarySize> kServiceNames = {
    "checkout-edge-gateway-prod",
    "payments-settlement-engine",
    "catalog-inventory-service",
    "search-discovery-backend",
};

constexpr std::array<uint16_t, 8> kStatuses = {200, 200, 200, 201,
                                               200, 404, 500, 503};
constexpr uint64_t kStatusesIndexMask = kStatuses.size() - 1;

// libstdc++ / libc++ x86-64 SSO inline capacity threshold + glibc ptmalloc2
// 64-bit request2size (8-byte mchunk_size header, 16-byte alignment, 32B min).
constexpr size_t kSsoInlineChars = 15;
constexpr uint64_t kPtmallocChunkHeaderBytes = 8ULL;
constexpr uint64_t kPtmallocMinChunkBytes = 32ULL;
constexpr uint64_t kPtmallocAlignmentMask = 15ULL;

// Zipfian tenant distribution constants (60% traffic -> top 16 tenants,
// 25% traffic -> warm 64 tenants, 15% traffic -> long-tail 432 tenants).
constexpr uint64_t kCatalogTenantCount = 512ULL;
constexpr uint64_t kSuspendedTenantModulus = 17ULL;
constexpr uint64_t kEnterpriseTenantModulus = 5ULL;
constexpr uint64_t kFallbackActiveTenantId = 1ULL;
constexpr uint64_t kZipfPercentScale = 100ULL;
constexpr uint64_t kZipfHotCutoffPct = 60ULL;
constexpr uint64_t kZipfWarmCutoffPct = 85ULL;
constexpr uint64_t kZipfSubBucketShift = 8ULL;
constexpr uint64_t kZipfHotTenantStart = 1ULL;
constexpr uint64_t kZipfHotTenantMask = 15ULL;
constexpr uint64_t kZipfWarmTenantStart = 17ULL;
constexpr uint64_t kZipfWarmTenantMask = 63ULL;
constexpr uint64_t kZipfColdTenantStart = 81ULL;
constexpr uint64_t kZipfColdTenantCount = 432ULL;

constexpr std::array<uint8_t, 16> kSkewedTargetSlots = {
    0, 0, 0, 1, 1, 2, 3, 3, 3, 4, 4, 4, 4, 5, 6, 7,
};
constexpr uint64_t kSkewedTargetSlotMask = kSkewedTargetSlots.size() - 1;

// Deterministic SplitMix64 & synthetic workload generation constants.
constexpr uint64_t kSplitMixGamma = 0x9E3779B97F4A7C15ULL;
constexpr uint64_t kSplitMixMul1 = 0xBF58476D1CE4E5B9ULL;
constexpr uint64_t kSplitMixMul2 = 0x94D049BB133111EBULL;
constexpr uint64_t kSplitMixShift1 = 30ULL;
constexpr uint64_t kSplitMixShift2 = 27ULL;
constexpr uint64_t kSplitMixShift3 = 31ULL;

constexpr size_t kSpanHeapAgingRingSize = 256;
constexpr size_t kSpanHeapAgingStride = 7;
constexpr size_t kSpanHeapAgingMinChars = 36;
constexpr uint64_t kSpanHeapAgingExtraMask = 63ULL;
constexpr size_t kSpanHeapAgingAlphabetCycle = 23;
constexpr size_t kEstimatedTargetArenaBytesPerRow = 48;

constexpr uint64_t kBaseEpochTimestampNs = 1'700'000'000'000'000'000ULL;
constexpr uint64_t kInterSpanTimestampStepNs = 25'000ULL;
constexpr uint64_t kNonZeroTraceHighBit = 0x8000000000000000ULL;
constexpr uint64_t kMinSpanDurationUs = 150ULL;
constexpr uint64_t kSpanDurationRangeUs = 28'000ULL;
constexpr uint64_t kMinSpanRequestBytes = 256ULL;
constexpr uint64_t kSpanRequestBytesRange = 32'768ULL;
constexpr uint64_t kRequestBytesPrngShift = 16ULL;
constexpr uint64_t kStatusPrngShift = 20ULL;
constexpr uint64_t kRegionPrngShift = 40ULL;
constexpr uint64_t kServicePrngShift = 8ULL;

constexpr size_t kWireHeapAgingRingSize = 128;
constexpr size_t kWireHeapAgingStride = 5;
constexpr size_t kWireHeapAgingMinChars = 48;
constexpr uint64_t kWireHeapAgingExtraMask = 31ULL;
constexpr size_t kW3cHex64BufferChars = 16;
constexpr int kHexLastNibbleIndex = 15;
constexpr uint64_t kHexNibbleMask = 0xFULL;
constexpr uint32_t kBitsPerHexNibble = 4u;
constexpr uint64_t kNonZeroTraceHiTag = 0x1000ULL;
constexpr uint64_t kNonZeroTraceLoTag = 0x2000ULL;
constexpr uint64_t kNonZeroSpanIdTag = 0x1ULL;
constexpr uint64_t kMinWireDurationUs = 120ULL;
constexpr uint64_t kWireDurationRangeUs = 18'000ULL;
constexpr uint64_t kWireBytesPrngShift = 12ULL;
constexpr uint64_t kWireRequestBytesRange = 8'192ULL;
constexpr uint64_t kErrorSchedulePrimeMul = 7'919ULL;
constexpr uint64_t kErrorSchedulePrimeAdd = 104'729ULL;
constexpr uint64_t kWireFaultKindMask = 3ULL;
constexpr size_t kCorruptHexCharIndex = 7;

constexpr size_t kP99PercentileNumerator = 99;
constexpr size_t kPercentileDenominator = 100;
constexpr double kNanosecondsPerMillisecond = 1'000'000.0;
constexpr long kFallbackPageSizeBytes = 4096;
constexpr int kExpectedStatmFields = 2;

struct TaskLatencyPercentilesMs {
  double p50_ms = 0.0;
  double p99_ms = 0.0;
};

inline uint64_t AlignedMallocBytes(size_t payload_bytes) noexcept {
  const uint64_t req =
      static_cast<uint64_t>(payload_bytes) + kPtmallocChunkHeaderBytes;
  return std::max<uint64_t>(
      kPtmallocMinChunkBytes,
      (req + kPtmallocAlignmentMask) & ~kPtmallocAlignmentMask);
}

inline uint64_t SelectZipfianTenant(uint64_t r) noexcept {
  const uint64_t bucket = r % kZipfPercentScale;
  const uint64_t sub = r >> kZipfSubBucketShift;
  if (bucket < kZipfHotCutoffPct) {
    return kZipfHotTenantStart + (sub & kZipfHotTenantMask);
  }
  if (bucket < kZipfWarmCutoffPct) {
    return kZipfWarmTenantStart + (sub & kZipfWarmTenantMask);
  }
  return kZipfColdTenantStart + (sub % kZipfColdTenantCount);
}

inline size_t SelectSkewedTargetIndex(uint64_t r) noexcept {
  return kSkewedTargetSlots[r & kSkewedTargetSlotMask];
}

inline uint64_t SplitMix64(uint64_t& state) noexcept {
  uint64_t z = (state += kSplitMixGamma);
  z = (z ^ (z >> kSplitMixShift1)) * kSplitMixMul1;
  z = (z ^ (z >> kSplitMixShift2)) * kSplitMixMul2;
  return z ^ (z >> kSplitMixShift3);
}

inline void FormatHex64(uint64_t val,
                        std::array<char, kW3cHex64BufferChars>& out) noexcept {
  constexpr std::string_view kHexDigits = "0123456789abcdef";
  for (int i = kHexLastNibbleIndex; i >= 0; --i) {
    out[static_cast<size_t>(i)] = kHexDigits[val & kHexNibbleMask];
    val >>= kBitsPerHexNibble;
  }
}

inline TaskLatencyPercentilesMs ComputePercentilesMs(
    std::vector<uint64_t>& latencies_ns) noexcept {
  if (latencies_ns.empty()) {
    return TaskLatencyPercentilesMs{};
  }
  std::sort(latencies_ns.begin(), latencies_ns.end());
  const size_t i50 = latencies_ns.size() / 2;
  const size_t i99 = std::min(
      latencies_ns.size() - 1,
      (latencies_ns.size() * kP99PercentileNumerator) / kPercentileDenominator);
  return TaskLatencyPercentilesMs{
      .p50_ms =
          static_cast<double>(latencies_ns[i50]) / kNanosecondsPerMillisecond,
      .p99_ms =
          static_cast<double>(latencies_ns[i99]) / kNanosecondsPerMillisecond,
  };
}

}  // namespace

// =============================================================================
// Lock-Free C++20 `std::atomic::wait` Persistent Worker Pool
// =============================================================================

ParallelWorkerPool::ParallelWorkerPool(size_t num_threads) {
  const size_t n = std::max<size_t>(1, num_threads);
  workers_.reserve(n);
  for (size_t i = 0; i < n; ++i) {
    workers_.emplace_back([this, i]() { WorkerLoop(i); });
  }
}

ParallelWorkerPool::~ParallelWorkerPool() {
  stop_.store(true, std::memory_order_release);
  epoch_.fetch_add(1, std::memory_order_acq_rel);
  epoch_.notify_all();
  for (std::thread& t : workers_) {
    if (t.joinable()) {
      t.join();
    }
  }
}

void ParallelWorkerPool::ExecuteTasks(
    size_t num_tasks, const std::function<void(size_t, size_t)>& fn,
    std::vector<uint64_t>& task_latencies_ns) {
  task_latencies_ns.assign(num_tasks, 0ULL);
  if (num_tasks == 0) {
    return;
  }
  num_tasks_ = num_tasks;
  current_fn_ = &fn;
  current_latencies_ = &task_latencies_ns;
  next_task_.store(0, std::memory_order_relaxed);
  active_workers_.store(workers_.size(), std::memory_order_release);

  epoch_.fetch_add(1, std::memory_order_acq_rel);
  epoch_.notify_all();

  size_t rem = active_workers_.load(std::memory_order_acquire);
  while (rem != 0) {
    active_workers_.wait(rem, std::memory_order_acquire);
    rem = active_workers_.load(std::memory_order_acquire);
  }
}

void ParallelWorkerPool::WorkerLoop(size_t worker_id) {
  uint64_t seen_epoch = 0;
  while (true) {
    epoch_.wait(seen_epoch, std::memory_order_acquire);
    seen_epoch = epoch_.load(std::memory_order_acquire);
    if (stop_.load(std::memory_order_acquire)) {
      return;
    }

    while (true) {
      const size_t task_id = next_task_.fetch_add(1, std::memory_order_relaxed);
      if (task_id >= num_tasks_) {
        break;
      }
      const auto t0 = std::chrono::steady_clock::now();
      (*current_fn_)(task_id, worker_id);
      const auto t1 = std::chrono::steady_clock::now();
      (*current_latencies_)[task_id] = static_cast<uint64_t>(
          std::chrono::duration_cast<std::chrono::nanoseconds>(t1 - t0)
              .count());
    }

    if (active_workers_.fetch_sub(1, std::memory_order_acq_rel) == 1) {
      active_workers_.notify_all();
    }
  }
}

// =============================================================================
// Policy Catalog & Single-Thread / Per-Slice Pipeline Runners
// =============================================================================

TelemetryPolicyCatalog BuildProductionPolicyCatalog() {
  TelemetryPolicyCatalog catalog;
  catalog.tenants.reserve(kCatalogTenantCount);
  for (uint64_t tid = 1; tid <= kCatalogTenantCount; ++tid) {
    const bool active = (tid % kSuspendedTenantModulus) != 0ULL;
    const bool enterprise = (tid % kEnterpriseTenantModulus) == 0ULL;
    catalog.tenants.emplace(
        tid, TenantPolicy{
                 .active = active,
                 .tier = enterprise ? TenantTier::kEnterprise
                                    : TenantTier::kStandard,
                 .sample_modulus = enterprise ? kDefaultEnterpriseSampleModulus
                                              : kDefaultStandardSampleModulus,
                 .rate_multiplier_bps =
                     enterprise ? kDefaultEnterpriseRateBps : kBasisPointsScale,
             });
  }

  catalog.route_slos.emplace(
      "/api/v2/checkout/authorize",
      RouteSloPolicy{
          .slo_threshold_us = 5000, .base_weight = 25, .critical_route = true});
  catalog.route_slos.emplace(
      "/api/v2/checkout/confirm",
      RouteSloPolicy{
          .slo_threshold_us = 6000, .base_weight = 30, .critical_route = true});
  catalog.route_slos.emplace(
      "/api/v2/payments/settle",
      RouteSloPolicy{
          .slo_threshold_us = 8000, .base_weight = 35, .critical_route = true});
  catalog.route_slos.emplace("/api/v2/catalog/reserve",
                             RouteSloPolicy{.slo_threshold_us = 12000,
                                            .base_weight = 15,
                                            .critical_route = false});
  catalog.route_slos.emplace("/api/v2/search/query",
                             RouteSloPolicy{.slo_threshold_us = 20000,
                                            .base_weight = 12,
                                            .critical_route = false});
  catalog.route_slos.emplace("/api/v2/accounts/refresh",
                             RouteSloPolicy{.slo_threshold_us = 10000,
                                            .base_weight = 10,
                                            .critical_route = false});
  catalog.route_slos.emplace("/api/v2/billing/rollup",
                             RouteSloPolicy{.slo_threshold_us = 40000,
                                            .base_weight = 20,
                                            .critical_route = false});

  catalog.service_weights.emplace("checkout-edge-gateway-prod", 6u);
  catalog.service_weights.emplace("payments-settlement-engine", 8u);
  catalog.service_weights.emplace("catalog-inventory-service", 4u);
  catalog.service_weights.emplace("search-discovery-backend", 3u);
  return catalog;
}

PipelineMetricsSnapshot ExecuteValueSpanPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IValueSpanStage>>& stages) {
  PipelineMetricsSnapshot out{};
  for (const RawTelemetrySpan& raw : spans) {
    std::optional<OwnedSpanDto> cur = OwnedSpanDto{
        .timestamp_ns = raw.timestamp_ns,
        .tenant_id = raw.tenant_id,
        .trace_id_lo = raw.trace_id_lo,
        .duration_us = raw.duration_us,
        .request_bytes = raw.request_bytes,
        .http_status = raw.http_status,
        .region_id = raw.region_id,
        .sanitized_route = raw.http_target,
        .service_name = raw.service_name,
    };
    for (const auto& stage : stages) {
      cur = stage->Process(std::move(*cur));
      if (!cur.has_value()) {
        break;
      }
    }
    if (cur.has_value()) {
      out.RecordSpan(CompletedSpanMetrics{
          .flags = cur->flags,
          .request_bytes = cur->request_bytes,
          .billable_units = cur->billable_units,
          .latency_bucket = cur->latency_bucket,
      });
    }
  }
  return out;
}

PipelineMetricsSnapshot ExecuteViewSpanPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IViewSpanStage>>& stages) {
  PipelineMetricsSnapshot out{};
  for (const RawTelemetrySpan& raw : spans) {
    BorrowedSpanView view{
        .timestamp_ns = raw.timestamp_ns,
        .tenant_id = raw.tenant_id,
        .trace_id_lo = raw.trace_id_lo,
        .duration_us = raw.duration_us,
        .request_bytes = raw.request_bytes,
        .http_status = raw.http_status,
        .region_id = raw.region_id,
        .sanitized_route = raw.http_target,
        .service_name = raw.service_name,
    };
    bool keep = true;
    for (const auto& stage : stages) {
      if (!stage->Process(view)) {
        keep = false;
        break;
      }
    }
    if (keep) {
      out.RecordSpan(CompletedSpanMetrics{
          .flags = view.flags,
          .request_bytes = view.request_bytes,
          .billable_units = view.billable_units,
          .latency_bucket = view.latency_bucket,
      });
    }
  }
  return out;
}

PipelineMetricsSnapshot ExecuteRowBatchSpanPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages) {
  PipelineMetricsSnapshot out{};
  SpanBatch batch;
  batch.columnar = nullptr;

  size_t offset = 0;
  while (offset < spans.size()) {
    const size_t chunk = std::min(kSpanBatchSize, spans.size() - offset);
    batch.raw_spans = spans.subspan(offset, chunk);
    for (uint16_t i = 0; i < static_cast<uint16_t>(chunk); ++i) {
      batch.sel[i] = i;
    }
    batch.size = chunk;

    for (const auto& stage : stages) {
      stage->ProcessBatch(batch);
      if (batch.size == 0) {
        break;
      }
    }

    for (size_t s = 0; s < batch.size; ++s) {
      out.RecordSpan(CompletedSpanMetrics{
          .flags = batch.flags[s],
          .request_bytes = batch.request_bytes[s],
          .billable_units = batch.billable_units[s],
          .latency_bucket = batch.latency_bucket[s],
      });
    }
    offset += chunk;
  }
  return out;
}

PipelineMetricsSnapshot ExecuteColumnarBatchPipeline(
    std::span<const ColumnarSpanChunk> chunks,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages) {
  PipelineMetricsSnapshot out{};
  SpanBatch batch;

  for (const ColumnarSpanChunk& col : chunks) {
    batch.columnar = &col;
    const size_t n = col.count;
    for (uint16_t i = 0; i < static_cast<uint16_t>(n); ++i) {
      batch.sel[i] = i;
    }
    batch.size = n;

    for (const auto& stage : stages) {
      stage->ProcessBatch(batch);
      if (batch.size == 0) {
        break;
      }
    }

    for (size_t s = 0; s < batch.size; ++s) {
      out.RecordSpan(CompletedSpanMetrics{
          .flags = batch.flags[s],
          .request_bytes = batch.request_bytes[s],
          .billable_units = batch.billable_units[s],
          .latency_bucket = batch.latency_bucket[s],
      });
    }
  }
  return out;
}

// =============================================================================
// Multi-Core Parallel Scale Runners (Throughput, Task p99, Requested RAM)
// =============================================================================

ScaleExecutionStats ExecuteParallelFusedMonolith(
    std::span<const RawTelemetrySpan> spans,
    const TelemetryPolicyCatalog& catalog, ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (spans.size() + kParallelTaskSpanSlice - 1) / kParallelTaskSpanSlice;
  std::vector<PipelineMetricsSnapshot> worker_snaps(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelTaskSpanSlice;
        const size_t len =
            std::min(kParallelTaskSpanSlice, spans.size() - start);
        worker_snaps[worker_id].MergeFrom(ExecuteFusedMonolithOwnedPipeline(
            spans.subspan(start, len), catalog));
      },
      latencies_ns);

  ScaleExecutionStats stats{};
  for (const auto& ws : worker_snaps) {
    stats.metrics.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  return stats;
}

ScaleExecutionStats ExecuteParallelValuePipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IValueSpanStage>>& stages,
    ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (spans.size() + kParallelTaskSpanSlice - 1) / kParallelTaskSpanSlice;
  std::vector<PipelineMetricsSnapshot> worker_snaps(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelTaskSpanSlice;
        const size_t len =
            std::min(kParallelTaskSpanSlice, spans.size() - start);
        worker_snaps[worker_id].MergeFrom(
            ExecuteValueSpanPipeline(spans.subspan(start, len), stages));
      },
      latencies_ns);

  ScaleExecutionStats stats{};
  for (const auto& ws : worker_snaps) {
    stats.metrics.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  return stats;
}

ScaleExecutionStats ExecuteParallelViewPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IViewSpanStage>>& stages,
    ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (spans.size() + kParallelTaskSpanSlice - 1) / kParallelTaskSpanSlice;
  std::vector<PipelineMetricsSnapshot> worker_snaps(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelTaskSpanSlice;
        const size_t len =
            std::min(kParallelTaskSpanSlice, spans.size() - start);
        worker_snaps[worker_id].MergeFrom(
            ExecuteViewSpanPipeline(spans.subspan(start, len), stages));
      },
      latencies_ns);

  ScaleExecutionStats stats{};
  for (const auto& ws : worker_snaps) {
    stats.metrics.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  stats.transient_requested_bytes = 0ULL;
  return stats;
}

ScaleExecutionStats ExecuteParallelRowBatchPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages,
    ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (spans.size() + kParallelTaskSpanSlice - 1) / kParallelTaskSpanSlice;
  std::vector<PipelineMetricsSnapshot> worker_snaps(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelTaskSpanSlice;
        const size_t len =
            std::min(kParallelTaskSpanSlice, spans.size() - start);
        worker_snaps[worker_id].MergeFrom(
            ExecuteRowBatchSpanPipeline(spans.subspan(start, len), stages));
      },
      latencies_ns);

  ScaleExecutionStats stats{};
  for (const auto& ws : worker_snaps) {
    stats.metrics.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  stats.transient_requested_bytes = 0ULL;
  return stats;
}

ScaleExecutionStats ExecuteParallelColumnarBatchPipeline(
    std::span<const ColumnarSpanChunk> chunks,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages,
    ParallelWorkerPool& pool) {
  constexpr size_t kChunksPerTask = kParallelTaskSpanSlice / kSpanBatchSize;
  const size_t num_tasks =
      (chunks.size() + kChunksPerTask - 1) / kChunksPerTask;
  std::vector<PipelineMetricsSnapshot> worker_snaps(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kChunksPerTask;
        const size_t len = std::min(kChunksPerTask, chunks.size() - start);
        worker_snaps[worker_id].MergeFrom(
            ExecuteColumnarBatchPipeline(chunks.subspan(start, len), stages));
      },
      latencies_ns);

  ScaleExecutionStats stats{};
  for (const auto& ws : worker_snaps) {
    stats.metrics.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  stats.transient_requested_bytes = 0ULL;
  return stats;
}

// =============================================================================
// Multi-Million-Span Dataset Builders & Exact Memory Accounting
// =============================================================================

std::vector<RawTelemetrySpan> BuildAgedSpanDataset(size_t count,
                                                   uint64_t seed) {
  std::vector<RawTelemetrySpan> dataset;
  dataset.reserve(count);

  std::vector<std::string> heap_aging_ring(kSpanHeapAgingRingSize);
  constexpr size_t kRingMask = kSpanHeapAgingRingSize - 1;
  uint64_t rng = seed;

  for (size_t i = 0; i < count; ++i) {
    const uint64_t r1 = SplitMix64(rng);
    const uint64_t r2 = SplitMix64(rng);

    heap_aging_ring[(i * kSpanHeapAgingStride) & kRingMask] =
        std::string(kSpanHeapAgingMinChars + (r1 & kSpanHeapAgingExtraMask),
                    static_cast<char>('a' + (i % kSpanHeapAgingAlphabetCycle)));

    RawTelemetrySpan span;
    span.timestamp_ns = kBaseEpochTimestampNs + i * kInterSpanTimestampStepNs;
    span.tenant_id = SelectZipfianTenant(r1);
    span.trace_id_lo = (r2 | kNonZeroTraceHighBit);
    span.duration_us =
        static_cast<uint32_t>(kMinSpanDurationUs + (r2 % kSpanDurationRangeUs));
    span.request_bytes = static_cast<uint32_t>(
        kMinSpanRequestBytes +
        ((r1 >> kRequestBytesPrngShift) % kSpanRequestBytesRange));
    span.http_status = kStatuses[(r2 >> kStatusPrngShift) & kStatusesIndexMask];
    span.region_id =
        static_cast<uint16_t>((r1 >> kRegionPrngShift) & kRegionIndexMask);
    span.http_target = std::string(kHttpTargets[SelectSkewedTargetIndex(r1)]);
    span.service_name = std::string(
        kServiceNames[(r2 >> kServicePrngShift) & kServiceDictionaryMask]);
    dataset.push_back(std::move(span));
  }
  return dataset;
}

std::vector<ColumnarSpanChunk> BuildColumnarSpanDataset(size_t count,
                                                        uint64_t seed) {
  const size_t num_chunks = (count + kSpanBatchSize - 1) / kSpanBatchSize;
  std::vector<ColumnarSpanChunk> chunks(num_chunks);
  uint64_t rng = seed;

  for (size_t c = 0; c < num_chunks; ++c) {
    ColumnarSpanChunk& chunk = chunks[c];
    const size_t base = c * kSpanBatchSize;
    const size_t n = std::min(kSpanBatchSize, count - base);
    chunk.count = n;
    for (size_t d = 0; d < kServiceNames.size(); ++d) {
      chunk.service_dictionary[d] = std::string(kServiceNames[d]);
    }
    chunk.http_target_arena.reserve(n * kEstimatedTargetArenaBytesPerRow);
    chunk.http_target_offsets[0] = 0;

    for (size_t i = 0; i < n; ++i) {
      const uint64_t r1 = SplitMix64(rng);
      const uint64_t r2 = SplitMix64(rng);
      const size_t global_i = base + i;

      chunk.timestamp_ns[i] =
          kBaseEpochTimestampNs + global_i * kInterSpanTimestampStepNs;
      chunk.tenant_id[i] = SelectZipfianTenant(r1);
      chunk.trace_id_lo[i] = (r2 | kNonZeroTraceHighBit);
      chunk.duration_us[i] = static_cast<uint32_t>(kMinSpanDurationUs +
                                                   (r2 % kSpanDurationRangeUs));
      chunk.request_bytes[i] = static_cast<uint32_t>(
          kMinSpanRequestBytes +
          ((r1 >> kRequestBytesPrngShift) % kSpanRequestBytesRange));
      chunk.http_status[i] =
          kStatuses[(r2 >> kStatusPrngShift) & kStatusesIndexMask];
      chunk.region_id[i] =
          static_cast<uint16_t>((r1 >> kRegionPrngShift) & kRegionIndexMask);

      const std::string_view target = kHttpTargets[SelectSkewedTargetIndex(r1)];
      chunk.http_target_arena.append(target.data(), target.size());
      chunk.http_target_offsets[i + 1] =
          static_cast<uint32_t>(chunk.http_target_arena.size());
      chunk.service_dict_id[i] = static_cast<uint8_t>(
          (r2 >> kServicePrngShift) & kServiceDictionaryMask);
    }
    chunk.http_target_arena.shrink_to_fit();
  }
  return chunks;
}

uint64_t ComputeRowDatasetLiveBytes(
    std::span<const RawTelemetrySpan> spans) noexcept {
  uint64_t total = spans.size() * sizeof(RawTelemetrySpan);
  for (const RawTelemetrySpan& s : spans) {
    if (s.http_target.capacity() > kSsoInlineChars) {
      total += AlignedMallocBytes(s.http_target.capacity() + 1);
    }
    if (s.service_name.capacity() > kSsoInlineChars) {
      total += AlignedMallocBytes(s.service_name.capacity() + 1);
    }
  }
  return total;
}

uint64_t ComputeFusedMonolithRequestedBytesPerPass(
    std::span<const RawTelemetrySpan> spans) noexcept {
  uint64_t total = 0;
  for (const RawTelemetrySpan& s : spans) {
    if (s.duration_us == 0u) {
      continue;
    }
    const RedactionOutcome red = SanitizeHttpTarget(s.http_target);
    if (red.keep && red.query_redacted &&
        red.clean_route.size() > kSsoInlineChars) {
      total += AlignedMallocBytes(red.clean_route.size() + 1);
    }
  }
  return total;
}

uint64_t ComputeOwnedDtoRequestedBytesPerPass(
    std::span<const RawTelemetrySpan> spans) noexcept {
  uint64_t total = 0;
  for (const RawTelemetrySpan& s : spans) {
    if (s.http_target.size() > kSsoInlineChars) {
      total += AlignedMallocBytes(s.http_target.size() + 1);
    }
    if (s.service_name.size() > kSsoInlineChars) {
      total += AlignedMallocBytes(s.service_name.size() + 1);
    }
  }
  return total;
}

uint64_t ComputeColumnarDatasetLiveBytes(
    std::span<const ColumnarSpanChunk> chunks) noexcept {
  uint64_t total = chunks.size() * sizeof(ColumnarSpanChunk);
  for (const ColumnarSpanChunk& c : chunks) {
    if (c.http_target_arena.capacity() > kSsoInlineChars) {
      total += AlignedMallocBytes(c.http_target_arena.capacity() + 1);
    }
    for (const std::string& dict_entry : c.service_dictionary) {
      if (dict_entry.capacity() > kSsoInlineChars) {
        total += AlignedMallocBytes(dict_entry.capacity() + 1);
      }
    }
  }
  return total;
}

uint64_t ReadProcessRssBytes() noexcept {
  FILE* f = std::fopen("/proc/self/statm", "r");
  if (f == nullptr) {
    return 0;
  }
  unsigned long vm_pages = 0;
  unsigned long rss_pages = 0;
  const int matched = std::fscanf(f, "%lu %lu", &vm_pages, &rss_pages);
  std::fclose(f);
  if (matched != kExpectedStatmFields) {
    return 0;
  }
  const long page_sz = ::sysconf(_SC_PAGESIZE);
  return static_cast<uint64_t>(rss_pages) *
         static_cast<uint64_t>(page_sz > 0 ? page_sz : kFallbackPageSizeBytes);
}

// =============================================================================
// Story 3: Single-Slice & Parallel Multi-Core W3C Wire Ingestion
// =============================================================================

WireIngestSummary IngestWireWithExceptions(
    std::span<const std::string> lines,
    const IWireIngressController& controller) {
  WireIngestSummary summary{};
  for (const std::string& line : lines) {
    try {
      const ValidatedWireSpan span = controller.HandleOrThrow(line);
      ++summary.accepted_lines;
      summary.total_duration_us += span.duration_us;
      summary.total_request_bytes += span.request_bytes;
      if (span.tenant_rate_bps > kBasisPointsScale) {
        ++summary.enterprise_lines;
      }
    } catch (const WireParseException& ex) {
      ++summary.rejected_lines;
      ++summary.error_counts[static_cast<size_t>(ex.code())];
    }
  }
  return summary;
}

WireIngestSummary IngestWireWithStatusOr(
    std::span<const std::string> lines,
    const IWireIngressController& controller) {
  WireIngestSummary summary{};
  for (const std::string& line : lines) {
    const absl::StatusOr<ValidatedWireSpan> res =
        controller.HandleStatusOr(line);
    if (res.ok()) {
      ++summary.accepted_lines;
      summary.total_duration_us += res->duration_us;
      summary.total_request_bytes += res->request_bytes;
      if (res->tenant_rate_bps > kBasisPointsScale) {
        ++summary.enterprise_lines;
      }
    } else {
      ++summary.rejected_lines;
    }
  }
  return summary;
}

WireIngestSummary IngestWireWithExpected(
    std::span<const std::string> lines,
    const IWireIngressController& controller) noexcept {
  WireIngestSummary summary{};
  for (const std::string& line : lines) {
    const auto res = controller.HandleExpected(line);
    if (res.has_value()) {
      ++summary.accepted_lines;
      summary.total_duration_us += res.value().duration_us;
      summary.total_request_bytes += res.value().request_bytes;
      if (res.value().tenant_rate_bps > kBasisPointsScale) {
        ++summary.enterprise_lines;
      }
    } else {
      ++summary.rejected_lines;
      ++summary.error_counts[static_cast<size_t>(res.error())];
    }
  }
  return summary;
}

WireIngestSummary IngestWireWithBatchCollector(
    std::span<const std::string> lines,
    const IWireIngressController& controller) noexcept {
  WireIngestSummary summary{};
  size_t offset = 0;
  while (offset < lines.size()) {
    const size_t chunk = std::min(kSpanBatchSize, lines.size() - offset);
    controller.HandleBatch(lines.subspan(offset, chunk), summary);
    offset += chunk;
  }
  return summary;
}

WireScaleStats ExecuteParallelWireExceptions(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (lines.size() + kParallelWireTaskSlice - 1) / kParallelWireTaskSlice;
  std::vector<WireIngestSummary> worker_sums(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelWireTaskSlice;
        const size_t len =
            std::min(kParallelWireTaskSlice, lines.size() - start);
        worker_sums[worker_id].MergeFrom(
            IngestWireWithExceptions(lines.subspan(start, len), controller));
      },
      latencies_ns);

  WireScaleStats stats{};
  for (const auto& ws : worker_sums) {
    stats.summary.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  return stats;
}

WireScaleStats ExecuteParallelWireStatusOr(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (lines.size() + kParallelWireTaskSlice - 1) / kParallelWireTaskSlice;
  std::vector<WireIngestSummary> worker_sums(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelWireTaskSlice;
        const size_t len =
            std::min(kParallelWireTaskSlice, lines.size() - start);
        worker_sums[worker_id].MergeFrom(
            IngestWireWithStatusOr(lines.subspan(start, len), controller));
      },
      latencies_ns);

  WireScaleStats stats{};
  for (const auto& ws : worker_sums) {
    stats.summary.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  return stats;
}

WireScaleStats ExecuteParallelWireExpected(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (lines.size() + kParallelWireTaskSlice - 1) / kParallelWireTaskSlice;
  std::vector<WireIngestSummary> worker_sums(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelWireTaskSlice;
        const size_t len =
            std::min(kParallelWireTaskSlice, lines.size() - start);
        worker_sums[worker_id].MergeFrom(
            IngestWireWithExpected(lines.subspan(start, len), controller));
      },
      latencies_ns);

  WireScaleStats stats{};
  for (const auto& ws : worker_sums) {
    stats.summary.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  return stats;
}

WireScaleStats ExecuteParallelWireBatchCollector(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool) {
  const size_t num_tasks =
      (lines.size() + kParallelWireTaskSlice - 1) / kParallelWireTaskSlice;
  std::vector<WireIngestSummary> worker_sums(pool.num_threads());
  std::vector<uint64_t> latencies_ns;

  pool.ExecuteTasks(
      num_tasks,
      [&](size_t task_id, size_t worker_id) {
        const size_t start = task_id * kParallelWireTaskSlice;
        const size_t len =
            std::min(kParallelWireTaskSlice, lines.size() - start);
        worker_sums[worker_id].MergeFrom(IngestWireWithBatchCollector(
            lines.subspan(start, len), controller));
      },
      latencies_ns);

  WireScaleStats stats{};
  for (const auto& ws : worker_sums) {
    stats.summary.MergeFrom(ws);
  }
  const TaskLatencyPercentilesMs pct = ComputePercentilesMs(latencies_ns);
  stats.p50_task_ms = pct.p50_ms;
  stats.p99_task_ms = pct.p99_ms;
  return stats;
}

std::vector<std::string> BuildAgedWireLineDataset(
    const WireDatasetOptions& options) {
  std::vector<std::string> lines;
  lines.reserve(options.count);
  std::vector<std::string> churn_ring(kWireHeapAgingRingSize);
  constexpr size_t kChurnRingMask = kWireHeapAgingRingSize - 1;
  uint64_t rng = options.seed;

  std::array<char, kW3cHex64BufferChars> trace_hi{};
  std::array<char, kW3cHex64BufferChars> trace_lo{};
  std::array<char, kW3cHex64BufferChars> span_hex{};

  for (size_t i = 0; i < options.count; ++i) {
    const uint64_t r1 = SplitMix64(rng);
    const uint64_t r2 = SplitMix64(rng);

    churn_ring[(i * kWireHeapAgingStride) & kChurnRingMask] = std::string(
        kWireHeapAgingMinChars + (r1 & kWireHeapAgingExtraMask), 'x');

    FormatHex64((r1 | kNonZeroTraceHiTag), trace_hi);
    FormatHex64((r2 | kNonZeroTraceLoTag), trace_lo);
    FormatHex64(((r1 ^ r2) | kNonZeroSpanIdTag), span_hex);

    uint64_t tenant = SelectZipfianTenant(r1);
    if ((tenant % kSuspendedTenantModulus) == 0ULL) {
      tenant = kFallbackActiveTenantId;
    }
    const uint32_t status = kHttpStatusOk;
    const uint32_t dur_us =
        static_cast<uint32_t>(kMinWireDurationUs + (r2 % kWireDurationRangeUs));
    const uint32_t bytes = static_cast<uint32_t>(
        kMinSpanRequestBytes +
        ((r1 >> kWireBytesPrngShift) % kWireRequestBytesRange));
    const uint16_t region_id =
        static_cast<uint16_t>((r1 >> kRegionPrngShift) & kRegionIndexMask);
    const std::string_view service =
        kServiceNames[(r2 >> kServicePrngShift) & kServiceDictionaryMask];
    const std::string_view target = kHttpTargets[SelectSkewedTargetIndex(r1)];

    const std::string_view hi_sv(trace_hi.data(), trace_hi.size());
    const std::string_view span_sv(span_hex.data(), span_hex.size());

    std::string line;
    const uint64_t fault_slot =
        (i * kErrorSchedulePrimeMul + kErrorSchedulePrimeAdd) %
        kBasisPointsScale;
    if (options.error_bps > 0 && fault_slot < options.error_bps) {
      switch (i & kWireFaultKindMask) {
        case 0:
          trace_lo[kCorruptHexCharIndex] = 'z';
          line = absl::StrCat(
              "00-", hi_sv, std::string_view(trace_lo.data(), trace_lo.size()),
              "-", span_sv, "-01|t=", tenant, "|s=", status, "|d=", dur_us,
              "|b=", bytes, "|r=", region_id, "|svc=", service, "|", target);
          break;
        case 1:
          line = absl::StrCat(
              "00-", hi_sv, std::string_view(trace_lo.data(), trace_lo.size()),
              "-", span_sv, "-01|t=", tenant, "|s=999|d=", dur_us, "|b=", bytes,
              "|r=", region_id, "|svc=", service, "|", target);
          break;
        case 2:
          line = absl::StrCat(
              "00-", hi_sv, std::string_view(trace_lo.data(), trace_lo.size()),
              "-", span_sv, "-01|t=", tenant, "|s=", status, "|d=-45|b=", bytes,
              "|r=", region_id, "|svc=", service, "|", target);
          break;
        default:
          line = absl::StrCat(
              "00-", hi_sv, std::string_view(trace_lo.data(), trace_lo.size()),
              "-", span_sv, "-01|t=", kSuspendedTenantModulus, "|s=", status,
              "|d=", dur_us, "|b=", bytes, "|r=", region_id, "|svc=", service,
              "|", target);
          break;
      }
    } else {
      line = absl::StrCat(
          "00-", hi_sv, std::string_view(trace_lo.data(), trace_lo.size()), "-",
          span_sv, "-01|t=", tenant, "|s=", status, "|d=", dur_us, "|b=", bytes,
          "|r=", region_id, "|svc=", service, "|", target);
    }
    lines.push_back(std::move(line));
  }
  return lines;
}

uint64_t ComputeWireDatasetLiveBytes(
    std::span<const std::string> lines) noexcept {
  uint64_t total = lines.size() * sizeof(std::string);
  for (const std::string& s : lines) {
    if (s.capacity() > kSsoInlineChars) {
      total += AlignedMallocBytes(s.capacity() + 1);
    }
  }
  return total;
}

std::string SerializeSpanToW3cWireFrame(const RawTelemetrySpan& span) {
  std::array<char, kW3cHex64BufferChars> trace_hi{};
  std::array<char, kW3cHex64BufferChars> trace_lo{};
  std::array<char, kW3cHex64BufferChars> span_hex{};
  FormatHex64((span.timestamp_ns | kNonZeroTraceHiTag), trace_hi);
  FormatHex64(
      (span.trace_id_lo != 0ULL ? span.trace_id_lo : kNonZeroTraceLoTag),
      trace_lo);
  FormatHex64(((span.trace_id_lo ^ span.tenant_id) | kNonZeroSpanIdTag),
              span_hex);
  return absl::StrCat("00-", std::string_view(trace_hi.data(), trace_hi.size()),
                      std::string_view(trace_lo.data(), trace_lo.size()), "-",
                      std::string_view(span_hex.data(), span_hex.size()),
                      "-01|t=", span.tenant_id, "|s=", span.http_status,
                      "|d=", span.duration_us, "|b=", span.request_bytes,
                      "|r=", (span.region_id & kRegionIndexMask),
                      "|svc=", span.service_name, "|", span.http_target);
}

namespace {

inline void ResetColumnarChunkForIngest(ColumnarSpanChunk& chunk,
                                        size_t& dict_used) {
  chunk.count = 0;
  chunk.http_target_arena.clear();
  chunk.http_target_offsets[0] = 0;
  for (std::string& entry : chunk.service_dictionary) {
    entry.clear();
  }
  dict_used = 0;
}

inline uint8_t ResolveChunkServiceSlot(ColumnarSpanChunk& chunk,
                                       size_t& dict_used,
                                       std::string_view service_name) {
  for (size_t d = 0; d < dict_used; ++d) {
    if (chunk.service_dictionary[d] == service_name) {
      return static_cast<uint8_t>(d);
    }
  }
  if (dict_used < kServiceDictionarySize) {
    const uint8_t slot = static_cast<uint8_t>(dict_used++);
    chunk.service_dictionary[slot].assign(service_name.data(),
                                          service_name.size());
    return slot;
  }
  return 0;
}

inline void FlushColumnarChunkToPipeline(
    const ColumnarSpanChunk& chunk, SpanBatch& batch,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages,
    PipelineMetricsSnapshot& out) {
  if (chunk.count == 0) {
    return;
  }
  batch.columnar = &chunk;
  for (uint16_t i = 0; i < static_cast<uint16_t>(chunk.count); ++i) {
    batch.sel[i] = i;
  }
  batch.size = chunk.count;
  for (const auto& stage : stages) {
    stage->ProcessBatch(batch);
    if (batch.size == 0) {
      return;
    }
  }
  for (size_t s = 0; s < batch.size; ++s) {
    out.RecordSpan(CompletedSpanMetrics{
        .flags = batch.flags[s],
        .request_bytes = batch.request_bytes[s],
        .billable_units = batch.billable_units[s],
        .latency_bucket = batch.latency_bucket[s],
    });
  }
}

}  // namespace

EndToEndCollectorReport ExecuteEndToEndWireCollector(
    std::span<const std::string> wire_frames,
    const IWireIngressController& ingress_controller,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& pipeline_stages) {
  EndToEndCollectorReport report{};
  ColumnarSpanChunk chunk;
  chunk.http_target_arena.reserve(kSpanBatchSize *
                                  kEstimatedTargetArenaBytesPerRow);
  SpanBatch batch;
  size_t dict_used = 0;
  ResetColumnarChunkForIngest(chunk, dict_used);

  for (const std::string& frame : wire_frames) {
    const auto res = ingress_controller.HandleExpected(frame);
    if (!res.has_value()) {
      ++report.wire.rejected_lines;
      ++report.wire.error_counts[static_cast<size_t>(res.error())];
      continue;
    }
    const ValidatedWireSpan& valid = res.value();
    ++report.wire.accepted_lines;
    report.wire.total_duration_us += valid.duration_us;
    report.wire.total_request_bytes += valid.request_bytes;
    if (valid.tenant_rate_bps > kBasisPointsScale) {
      ++report.wire.enterprise_lines;
    }

    const size_t idx = chunk.count;
    chunk.timestamp_ns[idx] = 0ULL;
    chunk.tenant_id[idx] = valid.tenant_id;
    chunk.trace_id_lo[idx] = valid.trace_id_lo;
    chunk.duration_us[idx] = valid.duration_us;
    chunk.request_bytes[idx] = valid.request_bytes;
    chunk.http_status[idx] = valid.http_status;
    chunk.region_id[idx] = valid.region_id;
    chunk.http_target_arena.append(valid.raw_http_target.data(),
                                   valid.raw_http_target.size());
    chunk.http_target_offsets[idx + 1] =
        static_cast<uint32_t>(chunk.http_target_arena.size());
    chunk.service_dict_id[idx] =
        ResolveChunkServiceSlot(chunk, dict_used, valid.service_name);
    chunk.count = idx + 1;

    if (chunk.count == kSpanBatchSize) {
      FlushColumnarChunkToPipeline(chunk, batch, pipeline_stages,
                                   report.pipeline);
      ResetColumnarChunkForIngest(chunk, dict_used);
    }
  }
  FlushColumnarChunkToPipeline(chunk, batch, pipeline_stages, report.pipeline);
  return report;
}

}  // namespace hotpath::episode21
