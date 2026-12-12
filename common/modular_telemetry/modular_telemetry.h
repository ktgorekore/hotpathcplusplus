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
 * @file modular_telemetry.h
 * @brief Production-scale OpenTelemetry-style pipelines (`8.39M` spans,
 *        multi-GB live & requested RAM, 16-core throughput & `p99` latency) and
 *        3-layer Clean Architecture W3C `traceparent` wire ingestion (`4.19M`
 *        frames) for Episode 21 ("Modular Software Without the Performance
 *        Tax").
 */

#ifndef HOTPATH_COMMON_MODULAR_TELEMETRY_MODULAR_TELEMETRY_H_
#define HOTPATH_COMMON_MODULAR_TELEMETRY_MODULAR_TELEMETRY_H_

#include <algorithm>
#include <array>
#include <atomic>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <limits>
#include <memory>
#include <optional>
#include <span>
#include <stdexcept>
#include <string>
#include <string_view>
#include <thread>
#include <vector>

#include "absl/container/flat_hash_map.h"
#include "absl/status/statusor.h"

namespace hotpath::episode21 {

// =============================================================================
// Named Domain, Protocol & Execution Constants (Zero Magic Numbers)
// =============================================================================

/** @brief Vectorized batch chunk width (`1,024` spans, DuckDB / OTel-Arrow). */
inline constexpr size_t kSpanBatchSize = 1024;

/** @brief Task slice width dispatched to concurrent worker threads (`16,384`).
 */
inline constexpr size_t kParallelTaskSpanSlice = 16384;

/** @brief Wire task slice width dispatched to concurrent workers (`4,096`). */
inline constexpr size_t kParallelWireTaskSlice = 4096;

/** @brief Number of logarithmic latency histogram buckets (`<1ms`..`>=64ms`).
 */
inline constexpr size_t kLatencyHistogramBuckets = 8;

/** @brief Bitmask guarding latency histogram bucket indices (`0..7`). */
inline constexpr uint8_t kLatencyHistogramBucketMask =
    static_cast<uint8_t>(kLatencyHistogramBuckets - 1);

/** @brief Number of deployment regions in `TelemetryPolicyCatalog`. */
inline constexpr size_t kRegionCount = 4;

/** @brief Bitmask guarding region indices (`0..3`). */
inline constexpr uint16_t kRegionIndexMask =
    static_cast<uint16_t>(kRegionCount - 1);

/** @brief Per-chunk Arrow service dictionary cardinality (`4` services). */
inline constexpr size_t kServiceDictionarySize = 4;

/** @brief Bitmask guarding service dictionary IDs (`0..3`). */
inline constexpr uint8_t kServiceDictionaryMask =
    static_cast<uint8_t>(kServiceDictionarySize - 1);

/** @brief Number of structured `WireParseError` enumerators (`0..7`). */
inline constexpr size_t kWireErrorCodeCount = 8;

/** @brief Fixed-point basis-points denominator (`10,000 bps = 100.00%`). */
inline constexpr uint32_t kBasisPointsScale = 10'000u;

/** @brief Default enterprise tier billing rate multiplier (`15,000 bps`). */
inline constexpr uint32_t kDefaultEnterpriseRateBps = 15'000u;

/** @brief Default tail-sampling modulus for standard tier (`1 in 2`). */
inline constexpr uint32_t kDefaultStandardSampleModulus = 2u;

/** @brief Default tail-sampling modulus for enterprise tier (`100%` kept). */
inline constexpr uint32_t kDefaultEnterpriseSampleModulus = 1u;

/** @brief Default fallback SLO latency threshold (`15,000 us = 15 ms`). */
inline constexpr uint32_t kDefaultFallbackSloThresholdUs = 15'000u;

/** @brief Default fallback route billing weight (`10` base work units). */
inline constexpr uint32_t kDefaultFallbackRouteWeight = 10u;

/** @brief Default payload size clamp (`16 MiB`) guarding billing overflow. */
inline constexpr uint32_t kDefaultMaxClampRequestBytes = 16u * 1024u * 1024u;

/** @brief Default maximum accepted serialized W3C wire frame size (`4 KiB`). */
inline constexpr size_t kDefaultMaxWireFrameBytes = 4096u;

/** @brief Default maximum valid span duration accepted on wire (`60 s`). */
inline constexpr uint32_t kDefaultMaxWireDurationUs = 60'000'000u;

/** @brief Public API v2 route prefix retained by Stage 1 sanitization. */
inline constexpr std::string_view kPublicApiRoutePrefix = "/api/v2/";

/** @brief Default HTTP status code (`200 OK`). */
inline constexpr uint16_t kHttpStatusOk = 200u;

/** @brief Lowest valid HTTP status code (`100 Continue`). */
inline constexpr uint16_t kHttpMinValidStatus = 100u;

/** @brief HTTP client/server error boundary (`400 Bad Request`) bypassing tail
 * sampling. */
inline constexpr uint16_t kHttpErrorSampleBypassStatus = 400u;

/** @brief HTTP server error threshold (`500 Internal Server Error`) triggering
 * SLO breach. */
inline constexpr uint16_t kHttpServerErrorStatus = 500u;

/** @brief Highest valid HTTP status code (`599`). */
inline constexpr uint16_t kHttpMaxValidStatus = 599u;

/** @brief Microseconds per millisecond (`1,000 us = 1 ms`). */
inline constexpr uint32_t kMicrosecondsPerMillisecond = 1'000u;

/** @brief Microseconds per billing duration work tick (`250 us`). */
inline constexpr uint32_t kMicrosecondsPerBillingTick = 250u;

/** @brief Bit shift converting request bytes to KiB (`1024 B = 1 << 10`). */
inline constexpr uint32_t kRequestBytesPerKiBShift = 10u;

/** @brief Deterministic default PRNG seed for span dataset synthesis. */
inline constexpr uint64_t kDefaultSpanDatasetSeed = 0xE21C0FFEEULL;

/** @brief Deterministic default PRNG seed for W3C wire dataset synthesis. */
inline constexpr uint64_t kDefaultWireDatasetSeed = 0xBADC0DE21ULL;

/** @brief Enriched span bitflags set across pipeline stages. */
inline constexpr uint32_t kSpanFlagEnterprise = 1u << 0;
inline constexpr uint32_t kSpanFlagSloBreach = 1u << 1;
inline constexpr uint32_t kSpanFlagCriticalRoute = 1u << 2;
inline constexpr uint32_t kSpanFlagQueryRedacted = 1u << 3;

// =============================================================================
// Policy Configuration & Shared Domain Evaluation Types
// =============================================================================

/** @brief Customer account subscription tier in `TenantPolicy`. */
enum class TenantTier : uint8_t {
  kStandard = 0,
  kEnterprise = 1,
};

/**
 * @brief Per-tenant ingestion, tail-sampling, and billing configuration stored
 *        in `TelemetryPolicyCatalog::tenants`.
 */
struct TenantPolicy {
  bool active = true;
  TenantTier tier = TenantTier::kStandard;
  uint32_t sample_modulus = kDefaultStandardSampleModulus;
  uint32_t rate_multiplier_bps = kBasisPointsScale;
};

/**
 * @brief Per-route SLO latency threshold and weight stored in
 *        `TelemetryPolicyCatalog::route_slos`.
 */
struct RouteSloPolicy {
  uint32_t slo_threshold_us = kDefaultFallbackSloThresholdUs;
  uint32_t base_weight = kDefaultFallbackRouteWeight;
  bool critical_route = false;
};

/**
 * @brief Configurable fallback thresholds and frame safety bounds owned by
 *        `TelemetryPolicyCatalog`, eliminating hardcoded magic numbers inside
 *        stage evaluators and allowing direct unit testing with custom rules.
 */
struct TelemetryPolicyDefaults {
  uint32_t fallback_slo_threshold_us = kDefaultFallbackSloThresholdUs;
  uint32_t fallback_route_weight = kDefaultFallbackRouteWeight;
  uint32_t default_rate_bps = kBasisPointsScale;
  uint32_t max_clamp_request_bytes = kDefaultMaxClampRequestBytes;
  size_t max_wire_frame_bytes = kDefaultMaxWireFrameBytes;
  uint32_t max_wire_duration_us = kDefaultMaxWireDurationUs;
};

/**
 * @brief Immutable control-plane catalog shared across worker threads.
 */
struct TelemetryPolicyCatalog {
  TelemetryPolicyDefaults defaults{};
  absl::flat_hash_map<uint64_t, TenantPolicy> tenants;
  absl::flat_hash_map<std::string, RouteSloPolicy> route_slos;
  absl::flat_hash_map<std::string, uint32_t> service_weights;
  std::array<uint32_t, kRegionCount> region_rate_bps{10'000u, 11'500u, 12'500u,
                                                     10'500u};
};

/**
 * @brief Result of Stage 1 HTTP target validation and PII query redaction.
 */
struct RedactionOutcome {
  std::string_view clean_route;
  bool keep = false;
  bool query_redacted = false;
};

/**
 * @brief Semantic input query for Stage 2 tenant authorization and sampling.
 */
struct TenantPolicyQuery {
  uint64_t tenant_id = 0;
  uint64_t trace_id_lo = 0;
  uint16_t http_status = kHttpStatusOk;
};

/**
 * @brief Stage 2 evaluation output returned by value when a span is retained.
 */
struct TenantPolicyDecision {
  uint32_t rate_multiplier_bps = kBasisPointsScale;
  uint32_t added_flags = 0;
};

/**
 * @brief Semantic input query for Stage 3 route SLO evaluation when the caller
 *        has already resolved `service_weight` (e.g., per-chunk dictionary).
 */
struct ResolvedRouteSloQuery {
  std::string_view sanitized_route;
  uint32_t service_weight = 0;
  uint32_t duration_us = 0;
  uint16_t http_status = kHttpStatusOk;
};

/**
 * @brief Semantic input query for Stage 3 route SLO evaluation resolving both
 *        `sanitized_route` and `service_name` against `TelemetryPolicyCatalog`.
 */
struct ServiceRouteSloQuery {
  std::string_view sanitized_route;
  std::string_view service_name;
  uint32_t duration_us = 0;
  uint16_t http_status = kHttpStatusOk;
};

/**
 * @brief Stage 3 route SLO evaluation output returned by value.
 */
struct RouteSloEvaluation {
  uint32_t effective_weight = kDefaultFallbackRouteWeight;
  uint8_t latency_bucket = 0;
  uint32_t added_flags = 0;
};

/**
 * @brief Semantic input work and rate multipliers for Stage 4 regional billing.
 */
struct BillingWorkInput {
  uint32_t duration_us = 0;
  uint32_t request_bytes = 0;
  uint32_t base_weight = kDefaultFallbackRouteWeight;
  uint32_t tenant_rate_bps = kBasisPointsScale;
  uint32_t region_rate_bps = kBasisPointsScale;
};

/**
 * @brief Enriched span fields accumulated into `PipelineMetricsSnapshot`.
 */
struct CompletedSpanMetrics {
  uint32_t flags = 0;
  uint32_t request_bytes = 0;
  uint64_t billable_units = 0;
  uint8_t latency_bucket = 0;
};

/**
 * @brief Scrubs query-string PII tokens from `/api/v2/` HTTP targets and
 *        filters internal non-API health probes.
 * @param target Raw unredacted HTTP target (e.g. `/api/v2/checkout?token=...`).
 * @return `RedactionOutcome` carrying zero-copy `clean_route` and status flags.
 */
inline RedactionOutcome SanitizeHttpTarget(std::string_view target) noexcept {
  if (target.size() < kPublicApiRoutePrefix.size() ||
      target.substr(0, kPublicApiRoutePrefix.size()) != kPublicApiRoutePrefix) {
    return RedactionOutcome{};
  }
  const size_t query_pos = target.find('?');
  if (query_pos != std::string_view::npos) {
    return RedactionOutcome{
        .clean_route = target.substr(0, query_pos),
        .keep = true,
        .query_redacted = true,
    };
  }
  return RedactionOutcome{
      .clean_route = target,
      .keep = true,
      .query_redacted = false,
  };
}

/**
 * @brief Evaluates tenant active status, subscription tier, and tail-sampling.
 * @param catalog Shared control-plane policy catalog.
 * @param query Semantic tenant lookup and trace-sampling parameters.
 * @return `TenantPolicyDecision` if retained, or `std::nullopt` if dropped.
 */
inline std::optional<TenantPolicyDecision> EvaluateTenantPolicy(
    const TelemetryPolicyCatalog& catalog, TenantPolicyQuery query) noexcept {
  const auto it = catalog.tenants.find(query.tenant_id);
  if (it == catalog.tenants.end() || !it->second.active) {
    return std::nullopt;
  }
  const TenantPolicy& policy = it->second;
  if (query.http_status < kHttpErrorSampleBypassStatus &&
      policy.sample_modulus > kDefaultEnterpriseSampleModulus &&
      (query.trace_id_lo % policy.sample_modulus) != 0ULL) {
    return std::nullopt;
  }
  return TenantPolicyDecision{
      .rate_multiplier_bps = policy.rate_multiplier_bps,
      .added_flags =
          (policy.tier == TenantTier::kEnterprise) ? kSpanFlagEnterprise : 0u,
  };
}

/**
 * @brief Maps a span duration in microseconds into logarithmic bucket `0..7`.
 * @param duration_us Span execution duration in microseconds.
 * @return Histogram bucket index in `[0, kLatencyHistogramBuckets - 1]`.
 */
inline uint8_t ClassifyLatencyBucket(uint32_t duration_us) noexcept {
  if (duration_us < kMicrosecondsPerMillisecond) {
    return 0;
  }
  constexpr int kUint32MsbIndex = std::numeric_limits<uint32_t>::digits - 1;
  constexpr int kMaxBucketIdx = static_cast<int>(kLatencyHistogramBuckets - 1);
  const uint32_t duration_ms = duration_us / kMicrosecondsPerMillisecond;
  const int log2_ms = kUint32MsbIndex - std::countl_zero(duration_ms);
  return static_cast<uint8_t>(std::min(kMaxBucketIdx, 1 + log2_ms));
}

/**
 * @brief Evaluates route SLO breach, critical-route flag, latency bucket, and
 *        combined route + pre-resolved service billing weight.
 * @param catalog Shared control-plane policy catalog.
 * @param query Route SLO query carrying pre-resolved `service_weight`.
 * @return `RouteSloEvaluation` value struct.
 */
inline RouteSloEvaluation EvaluateResolvedRouteSlo(
    const TelemetryPolicyCatalog& catalog,
    ResolvedRouteSloQuery query) noexcept {
  uint32_t slo_threshold_us = catalog.defaults.fallback_slo_threshold_us;
  uint32_t weight = catalog.defaults.fallback_route_weight;
  uint32_t added_flags = 0u;

  const auto it = catalog.route_slos.find(query.sanitized_route);
  if (it != catalog.route_slos.end()) {
    slo_threshold_us = it->second.slo_threshold_us;
    weight = it->second.base_weight;
    if (it->second.critical_route) {
      added_flags |= kSpanFlagCriticalRoute;
    }
  }
  weight += query.service_weight;
  if (query.duration_us > slo_threshold_us ||
      query.http_status >= kHttpServerErrorStatus) {
    added_flags |= kSpanFlagSloBreach;
  }
  return RouteSloEvaluation{
      .effective_weight = weight,
      .latency_bucket = ClassifyLatencyBucket(query.duration_us),
      .added_flags = added_flags,
  };
}

/**
 * @brief Evaluates route SLO breach, critical-route flag, latency bucket, and
 *        combined route + `service_name` billing weight.
 * @param catalog Shared control-plane policy catalog.
 * @param query Route SLO query carrying `sanitized_route` and `service_name`.
 * @return `RouteSloEvaluation` value struct.
 */
inline RouteSloEvaluation EvaluateServiceRouteSlo(
    const TelemetryPolicyCatalog& catalog,
    ServiceRouteSloQuery query) noexcept {
  const auto svc_it = catalog.service_weights.find(query.service_name);
  const uint32_t service_weight =
      (svc_it != catalog.service_weights.end()) ? svc_it->second : 0u;
  return EvaluateResolvedRouteSlo(catalog,
                                  ResolvedRouteSloQuery{
                                      .sanitized_route = query.sanitized_route,
                                      .service_weight = service_weight,
                                      .duration_us = query.duration_us,
                                      .http_status = query.http_status,
                                  });
}

/**
 * @brief Computes integer regional billable work units for an accepted span.
 * @param input Semantic billing work quantities and basis-point multipliers.
 * @return Computed billable units.
 */
inline uint64_t ComputeBillableUnits(BillingWorkInput input) noexcept {
  const uint64_t work_units =
      static_cast<uint64_t>(input.base_weight) +
      (input.duration_us / kMicrosecondsPerBillingTick) +
      (input.request_bytes >> kRequestBytesPerKiBShift);
  const uint64_t tenant_scaled =
      (work_units * input.tenant_rate_bps) / kBasisPointsScale;
  return (tenant_scaled * input.region_rate_bps) / kBasisPointsScale;
}

// =============================================================================
// Span Layouts, Pipeline Stage Contracts & Metrics Rollups
// =============================================================================

/**
 * @brief Row-oriented incoming RPC telemetry span (`96` bytes inline + two
 *        non-SSO heap strings = `~208` bytes live heap footprint per span).
 */
struct RawTelemetrySpan {
  uint64_t timestamp_ns = 0;
  uint64_t tenant_id = 0;
  uint64_t trace_id_lo = 0;
  uint32_t duration_us = 0;
  uint32_t request_bytes = 0;
  uint16_t http_status = kHttpStatusOk;
  uint16_t region_id = 0;
  std::string http_target;
  std::string service_name;
};

/**
 * @brief Columnar 1,024-span ingestion block modeled on CNCF OpenTelemetry
 *        `OTel-Arrow` and DuckDB `DataChunk`.
 *
 * Stores the exact same unredacted UTF-8 HTTP targets (`http_target_arena` +
 * `http_target_offsets`, zero pre-redacted strings or pre-computed enums) and
 * an Arrow-style per-chunk string dictionary (`service_dictionary` +
 * `service_dict_id`) resolved at runtime during stage lookups.
 */
struct alignas(64) ColumnarSpanChunk {
  std::array<uint64_t, kSpanBatchSize> timestamp_ns{};
  std::array<uint64_t, kSpanBatchSize> tenant_id{};
  std::array<uint64_t, kSpanBatchSize> trace_id_lo{};
  std::array<uint32_t, kSpanBatchSize> duration_us{};
  std::array<uint32_t, kSpanBatchSize> request_bytes{};
  std::array<uint16_t, kSpanBatchSize> http_status{};
  std::array<uint16_t, kSpanBatchSize> region_id{};
  std::array<uint32_t, kSpanBatchSize + 1> http_target_offsets{};
  std::string http_target_arena;
  std::array<std::string, kServiceDictionarySize> service_dictionary{};
  std::array<uint8_t, kSpanBatchSize> service_dict_id{};
  size_t count = 0;

  /**
   * @brief Returns the raw unredacted HTTP target slice at `idx`.
   * @param idx Row index (`0 <= idx < count`).
   * @return Zero-copy `std::string_view` into `http_target_arena`.
   */
  std::string_view TargetAt(size_t idx) const noexcept {
    const uint32_t start = http_target_offsets[idx];
    const uint32_t end = http_target_offsets[idx + 1];
    return std::string_view(http_target_arena.data() + start, end - start);
  }

  /**
   * @brief Resolves the Arrow dictionary-encoded `service.name` slice at `idx`.
   * @param idx Row index (`0 <= idx < count`).
   * @return Zero-copy `std::string_view` into `service_dictionary`.
   */
  std::string_view ServiceAt(size_t idx) const noexcept {
    return service_dictionary[service_dict_id[idx] & kServiceDictionaryMask];
  }
};

/**
 * @brief Owned domain DTO passed across `IValueSpanStage` boundaries via
 *        idiomatic `std::move`.
 */
struct OwnedSpanDto {
  uint64_t timestamp_ns = 0;
  uint64_t tenant_id = 0;
  uint64_t trace_id_lo = 0;
  uint32_t duration_us = 0;
  uint32_t request_bytes = 0;
  uint32_t tenant_rate_bps = kBasisPointsScale;
  uint32_t base_weight = kDefaultFallbackRouteWeight;
  uint32_t flags = 0;
  uint64_t billable_units = 0;
  uint16_t http_status = kHttpStatusOk;
  uint16_t region_id = 0;
  uint8_t latency_bucket = 0;
  std::string sanitized_route;
  std::string service_name;
};

/**
 * @brief Zero-copy borrowed span view passed across `IViewSpanStage` plugins.
 */
struct BorrowedSpanView {
  uint64_t timestamp_ns = 0;
  uint64_t tenant_id = 0;
  uint64_t trace_id_lo = 0;
  uint32_t duration_us = 0;
  uint32_t request_bytes = 0;
  uint32_t tenant_rate_bps = kBasisPointsScale;
  uint32_t base_weight = kDefaultFallbackRouteWeight;
  uint32_t flags = 0;
  uint64_t billable_units = 0;
  uint16_t http_status = kHttpStatusOk;
  uint16_t region_id = 0;
  uint8_t latency_bucket = 0;
  std::string_view sanitized_route;
  std::string_view service_name;
};

/**
 * @brief L1/L2-resident 1,024-span vectorized workspace modeled on DuckDB
 *        `SelectionVector` and Meta Velox lazy projection.
 *
 * Operates over either a `ColumnarSpanChunk` (`columnar != nullptr`) or a
 * row-oriented `std::span<const RawTelemetrySpan>` (`raw_spans`), allowing the
 * exact same `IBatchSpanStage` plugins to process both memory layouts.
 */
struct alignas(64) SpanBatch {
  const ColumnarSpanChunk* columnar = nullptr;
  std::span<const RawTelemetrySpan> raw_spans;
  std::array<uint16_t, kSpanBatchSize> sel{};
  std::array<std::string_view, kSpanBatchSize> sanitized_route{};
  std::array<uint32_t, kSpanBatchSize> flags{};
  std::array<uint32_t, kSpanBatchSize> tenant_rate_bps{};
  std::array<uint32_t, kSpanBatchSize> base_weight{};
  std::array<uint32_t, kSpanBatchSize> duration_us{};
  std::array<uint32_t, kSpanBatchSize> request_bytes{};
  std::array<uint32_t, kSpanBatchSize> region_rate_bps{};
  std::array<uint64_t, kSpanBatchSize> billable_units{};
  std::array<uint8_t, kSpanBatchSize> latency_bucket{};
  size_t size = 0;
};

/**
 * @brief Deterministic query output verified bit-for-bit across all C++ and
 *        Java 25 pipeline designs at both small and multi-million-span scale.
 */
struct PipelineMetricsSnapshot {
  uint64_t accepted_spans = 0;
  uint64_t redacted_routes = 0;
  uint64_t slo_breaches = 0;
  uint64_t critical_request_bytes = 0;
  uint64_t total_billable_units = 0;
  std::array<uint64_t, kLatencyHistogramBuckets> histogram{};

  bool operator==(const PipelineMetricsSnapshot& other) const = default;

  /**
   * @brief Accumulates one enriched accepted span into this rollup snapshot.
   * @param span Completed span flags, payload bytes, billing units, and bucket.
   */
  void RecordSpan(const CompletedSpanMetrics& span) noexcept {
    ++accepted_spans;
    total_billable_units += span.billable_units;
    ++histogram[span.latency_bucket & kLatencyHistogramBucketMask];
    if ((span.flags & kSpanFlagQueryRedacted) != 0u) {
      ++redacted_routes;
    }
    if ((span.flags & kSpanFlagSloBreach) != 0u) {
      ++slo_breaches;
    }
    if ((span.flags & kSpanFlagCriticalRoute) != 0u) {
      critical_request_bytes += span.request_bytes;
    }
  }

  /**
   * @brief Merges partial worker metrics into this snapshot.
   * @param other Partial thread/task snapshot.
   */
  void MergeFrom(const PipelineMetricsSnapshot& other) noexcept {
    accepted_spans += other.accepted_spans;
    redacted_routes += other.redacted_routes;
    slo_breaches += other.slo_breaches;
    critical_request_bytes += other.critical_request_bytes;
    total_billable_units += other.total_billable_units;
    for (size_t i = 0; i < kLatencyHistogramBuckets; ++i) {
      histogram[i] += other.histogram[i];
    }
  }
};

/**
 * @brief Latency and memory telemetry recorded across concurrent task
 * execution.
 */
struct ScaleExecutionStats {
  PipelineMetricsSnapshot metrics;
  double p50_task_ms = 0.0;
  double p99_task_ms = 0.0;
  uint64_t transient_requested_bytes = 0;
};

/**
 * @brief Lock-free C++20 `std::atomic::wait` worker pool reused across
 *        benchmark iterations (eliminating `pthread_create` noise and mutexes).
 */
class ParallelWorkerPool {
 public:
  /**
   * @brief Spawns `num_threads` persistent worker threads.
   * @param num_threads Worker count (`>= 1`).
   */
  explicit ParallelWorkerPool(size_t num_threads);

  ~ParallelWorkerPool();

  ParallelWorkerPool(const ParallelWorkerPool&) = delete;
  ParallelWorkerPool& operator=(const ParallelWorkerPool&) = delete;

  /**
   * @brief Returns configured worker thread count.
   * @return Number of threads.
   */
  size_t num_threads() const noexcept { return workers_.size(); }

  /**
   * @brief Executes `num_tasks` tasks (`0..num_tasks-1`) across workers and
   *        records per-task execution latency in nanoseconds into `latencies`.
   * @param num_tasks Number of tasks to dispatch via atomic work-stealing.
   * @param fn Callback `void(size_t task_id, size_t worker_id)`.
   * @param task_latencies_ns Output vector sized to `num_tasks`.
   */
  void ExecuteTasks(size_t num_tasks,
                    const std::function<void(size_t, size_t)>& fn,
                    std::vector<uint64_t>& task_latencies_ns);

 private:
  void WorkerLoop(size_t worker_id);

  std::vector<std::thread> workers_;
  std::atomic<uint64_t> epoch_{0};
  std::atomic<size_t> next_task_{0};
  std::atomic<size_t> active_workers_{0};
  std::atomic<bool> stop_{false};
  size_t num_tasks_ = 0;
  const std::function<void(size_t, size_t)>* current_fn_ = nullptr;
  std::vector<uint64_t>* current_latencies_ = nullptr;
};

/**
 * @brief Decoupled per-span DTO plugin interface (idiomatic `std::move` chain).
 */
class IValueSpanStage {
 public:
  virtual ~IValueSpanStage() = default;

  /**
   * @brief Processes one owned `OwnedSpanDto`, moving it forward or dropping
   * it.
   * @param span Owned DTO moved from the caller or previous stage.
   * @return Enriched `OwnedSpanDto`, or `std::nullopt` if filtered/sampled out.
   */
  virtual std::optional<OwnedSpanDto> Process(OwnedSpanDto span) const = 0;
};

/**
 * @brief Decoupled per-span borrowed-view plugin interface.
 */
class IViewSpanStage {
 public:
  virtual ~IViewSpanStage() = default;

  /**
   * @brief Processes one borrowed `BorrowedSpanView` in place.
   * @param span Mutable borrowed view referencing the raw span buffer.
   * @return True if retained, false if filtered/sampled out.
   */
  virtual bool Process(BorrowedSpanView& span) const = 0;
};

/**
 * @brief Decoupled 1,024-span vectorized batch plugin interface.
 */
class IBatchSpanStage {
 public:
  virtual ~IBatchSpanStage() = default;

  /**
   * @brief Processes an active 1,024-span `SpanBatch` in place using `sel`.
   * @param batch Batch workspace referencing `columnar` or `raw_spans`.
   */
  virtual void ProcessBatch(SpanBatch& batch) const = 0;
};

/**
 * @brief Builds the deterministic production policy catalog (`512` tenants and
 *        `7` service route SLOs).
 * @return Populated `TelemetryPolicyCatalog`.
 */
TelemetryPolicyCatalog BuildProductionPolicyCatalog();

/**
 * @brief Creates the 4-stage `IValueSpanStage` plugin chain (separate TU).
 * @param catalog Shared policy catalog outliving the pipeline.
 * @return Vector of 4 polymorphic `IValueSpanStage` plugins.
 */
std::vector<std::unique_ptr<IValueSpanStage>> MakeValueSpanPipeline(
    const TelemetryPolicyCatalog& catalog);

/**
 * @brief Creates the 4-stage `IViewSpanStage` plugin chain (separate TU).
 * @param catalog Shared policy catalog outliving the pipeline.
 * @return Vector of 4 polymorphic `IViewSpanStage` plugins.
 */
std::vector<std::unique_ptr<IViewSpanStage>> MakeViewSpanPipeline(
    const TelemetryPolicyCatalog& catalog);

/**
 * @brief Creates the 4-stage `IBatchSpanStage` plugin chain (separate TU).
 * @param catalog Shared policy catalog outliving the pipeline.
 * @return Vector of 4 polymorphic `IBatchSpanStage` plugins.
 */
std::vector<std::unique_ptr<IBatchSpanStage>> MakeBatchSpanPipeline(
    const TelemetryPolicyCatalog& catalog);

/**
 * @brief Executes all 4 domain stages fused into a single monolithic function
 *        with zero virtual calls and zero `OwnedSpanDto` wrappers—allocating
 *        only redacted `clean_route` strings to isolate virtual-call overhead
 *        from heap allocation cost.
 * @param spans Slice of `RawTelemetrySpan` records.
 * @param catalog Shared policy catalog.
 * @return `PipelineMetricsSnapshot`.
 */
PipelineMetricsSnapshot ExecuteFusedMonolithOwnedPipeline(
    std::span<const RawTelemetrySpan> spans,
    const TelemetryPolicyCatalog& catalog);

/**
 * @brief Executes the 4-stage `IValueSpanStage` pipeline using idiomatic
 *        `std::move` between decoupled virtual plugins.
 * @param spans Slice of `RawTelemetrySpan` records.
 * @param stages Polymorphic 4-stage value pipeline.
 * @return `PipelineMetricsSnapshot`.
 */
PipelineMetricsSnapshot ExecuteValueSpanPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IValueSpanStage>>& stages);

/**
 * @brief Executes the 4-stage `IViewSpanStage` pipeline using zero-copy
 *        `std::string_view` slices.
 * @param spans Slice of `RawTelemetrySpan` records.
 * @param stages Polymorphic 4-stage borrowed-view pipeline.
 * @return `PipelineMetricsSnapshot`.
 */
PipelineMetricsSnapshot ExecuteViewSpanPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IViewSpanStage>>& stages);

/**
 * @brief Executes the 4-stage `IBatchSpanStage` pipeline over row-oriented
 *        `RawTelemetrySpan` structs.
 * @param spans Slice of `RawTelemetrySpan` records.
 * @param stages Polymorphic 4-stage batch pipeline.
 * @return `PipelineMetricsSnapshot`.
 */
PipelineMetricsSnapshot ExecuteRowBatchSpanPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages);

/**
 * @brief Executes the exact same 4-stage `IBatchSpanStage` plugins over
 *        `ColumnarSpanChunk` blocks (`OTel-Arrow` / `DuckDB` memory layout).
 * @param chunks Slice of 1,024-span columnar chunks.
 * @param stages Polymorphic 4-stage batch pipeline.
 * @return `PipelineMetricsSnapshot`.
 */
PipelineMetricsSnapshot ExecuteColumnarBatchPipeline(
    std::span<const ColumnarSpanChunk> chunks,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages);

/**
 * @brief Runs `ExecuteFusedMonolithOwnedPipeline` concurrently across `pool`,
 *        measuring 16-core throughput, task `p99` latency, and requested RAM.
 * @param spans Multi-million-span row dataset.
 * @param catalog Shared policy catalog.
 * @param pool Persistent worker pool.
 * @return `ScaleExecutionStats`.
 */
ScaleExecutionStats ExecuteParallelFusedMonolith(
    std::span<const RawTelemetrySpan> spans,
    const TelemetryPolicyCatalog& catalog, ParallelWorkerPool& pool);

/**
 * @brief Runs `ExecuteValueSpanPipeline` concurrently across `pool`.
 * @param spans Multi-million-span row dataset.
 * @param stages Polymorphic 4-stage value pipeline.
 * @param pool Persistent worker pool.
 * @return `ScaleExecutionStats`.
 */
ScaleExecutionStats ExecuteParallelValuePipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IValueSpanStage>>& stages,
    ParallelWorkerPool& pool);

/**
 * @brief Runs `ExecuteViewSpanPipeline` concurrently across `pool`.
 * @param spans Multi-million-span row dataset.
 * @param stages Polymorphic 4-stage view pipeline.
 * @param pool Persistent worker pool.
 * @return `ScaleExecutionStats`.
 */
ScaleExecutionStats ExecuteParallelViewPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IViewSpanStage>>& stages,
    ParallelWorkerPool& pool);

/**
 * @brief Runs `ExecuteRowBatchSpanPipeline` concurrently across `pool`.
 * @param spans Multi-million-span row dataset.
 * @param stages Polymorphic 4-stage batch pipeline.
 * @param pool Persistent worker pool.
 * @return `ScaleExecutionStats`.
 */
ScaleExecutionStats ExecuteParallelRowBatchPipeline(
    std::span<const RawTelemetrySpan> spans,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages,
    ParallelWorkerPool& pool);

/**
 * @brief Runs `ExecuteColumnarBatchPipeline` concurrently across `pool`.
 * @param chunks Multi-million-span columnar dataset.
 * @param stages Polymorphic 4-stage batch pipeline.
 * @param pool Persistent worker pool.
 * @return `ScaleExecutionStats`.
 */
ScaleExecutionStats ExecuteParallelColumnarBatchPipeline(
    std::span<const ColumnarSpanChunk> chunks,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& stages,
    ParallelWorkerPool& pool);

/**
 * @brief Generates a deterministic, heap-aged dataset of `RawTelemetrySpan`s.
 * @param count Number of spans (e.g., `8,388,608`).
 * @param seed Deterministic PRNG seed.
 * @return Vector of `RawTelemetrySpan`.
 */
std::vector<RawTelemetrySpan> BuildAgedSpanDataset(
    size_t count, uint64_t seed = kDefaultSpanDatasetSeed);

/**
 * @brief Builds `ColumnarSpanChunk` blocks containing the exact same raw
 *        unredacted spans as `BuildAgedSpanDataset(count, seed)`.
 * @param count Number of spans (e.g., `8,388,608`).
 * @param seed Deterministic PRNG seed.
 * @return Vector of `ColumnarSpanChunk` blocks.
 */
std::vector<ColumnarSpanChunk> BuildColumnarSpanDataset(
    size_t count, uint64_t seed = kDefaultSpanDatasetSeed);

/**
 * @brief Computes exact live heap footprint (including allocator chunk headers)
 *        of a `RawTelemetrySpan` dataset.
 * @param spans Row-oriented span dataset.
 * @return Live allocated bytes.
 */
uint64_t ComputeRowDatasetLiveBytes(
    std::span<const RawTelemetrySpan> spans) noexcept;

/**
 * @brief Computes exact transient heap bytes requested during one pass of
 *        `ExecuteFusedMonolithOwnedPipeline` over `spans` (early-filtering
 *        health probes and allocating only `clean_route` strings).
 * @param spans Row-oriented span dataset.
 * @return Requested transient heap bytes per pass.
 */
uint64_t ComputeFusedMonolithRequestedBytesPerPass(
    std::span<const RawTelemetrySpan> spans) noexcept;

/**
 * @brief Computes exact transient heap bytes requested during one pass of
 *        `OwnedSpanDto` construction over `spans` in `ValueSpanPipeline`.
 * @param spans Row-oriented span dataset.
 * @return Requested transient heap bytes per pass.
 */
uint64_t ComputeOwnedDtoRequestedBytesPerPass(
    std::span<const RawTelemetrySpan> spans) noexcept;

/**
 * @brief Computes exact live heap footprint of a `ColumnarSpanChunk` dataset.
 * @param chunks Columnar span chunks.
 * @return Live allocated bytes.
 */
uint64_t ComputeColumnarDatasetLiveBytes(
    std::span<const ColumnarSpanChunk> chunks) noexcept;

/**
 * @brief Reads current process Resident Set Size (`VmRSS`) from
 * `/proc/self/statm`.
 * @return Process RSS in bytes.
 */
uint64_t ReadProcessRssBytes() noexcept;

// =============================================================================
// Story 3: 3-Layer Clean Architecture W3C `traceparent` Wire Ingestion at Scale
// =============================================================================

/** @brief Structured rejection codes across wire parsing and tenant policy. */
enum class WireParseError : uint8_t {
  kOk = 0,
  kEmptyOrOversizedFrame = 1,
  kMalformedTraceparent = 2,
  kInvalidTenantField = 3,
  kInvalidStatusField = 4,
  kInvalidDurationField = 5,
  kInvalidBytesOrTarget = 6,
  kSuspendedTenant = 7,
};

/**
 * @brief Parsed wire span produced by Layer 1 (`ISpanWireParser`).
 *
 * Carries zero-copy `std::string_view` slices directly into the raw W3C wire
 * frame (`service_name` and unredacted `raw_http_target`), keeping wire syntax
 * decoding cleanly decoupled from Stage 1 PII query-string redaction.
 */
struct ParsedWireSpan {
  uint64_t trace_id_lo = 0;
  uint64_t tenant_id = 0;
  uint32_t duration_us = 0;
  uint32_t request_bytes = 0;
  uint16_t http_status = kHttpStatusOk;
  uint16_t region_id = 0;
  std::string_view service_name;
  std::string_view raw_http_target;
};

/**
 * @brief Tenant-authenticated ingress span returned by Layer 2 & Layer 3,
 *        ready to pack directly into a `1,024`-span `ColumnarSpanChunk`.
 */
struct ValidatedWireSpan {
  uint64_t trace_id_lo = 0;
  uint64_t tenant_id = 0;
  uint32_t duration_us = 0;
  uint32_t request_bytes = 0;
  uint16_t http_status = kHttpStatusOk;
  uint16_t region_id = 0;
  uint32_t tenant_rate_bps = kBasisPointsScale;
  uint32_t service_weight = 0;
  std::string_view service_name;
  std::string_view raw_http_target;
};

/**
 * @brief Domain exception thrown across Clean Architecture layers.
 */
class WireParseException : public std::runtime_error {
 public:
  /**
   * @brief Constructs a parse/policy exception carrying a `WireParseError`.
   * @param code Specific wire syntax or tenant policy rejection code.
   */
  explicit WireParseException(WireParseError code)
      : std::runtime_error("Rejected telemetry wire frame"), code_(code) {}

  /**
   * @brief Returns the structured rejection code.
   * @return `WireParseError` enum value.
   */
  WireParseError code() const noexcept { return code_; }

 private:
  WireParseError code_;
};

/**
 * @brief Compact zero-allocation value-or-error return type matching ISO C++23
 *        `std::expected<T, E>` (WG21 P0323R12).
 */
template <typename T, typename E>
class Expected {
 public:
  /**
   * @brief Wraps a valid value `val`.
   * @param val Successful payload.
   */
  // NOLINTNEXTLINE(google-explicit-constructor)
  constexpr Expected(T val) noexcept : value_(val), error_{}, ok_(true) {}

  /**
   * @brief Constructs an error outcome holding `err`.
   * @param err Structured error enum.
   * @return Failed `Expected<T, E>`.
   */
  static constexpr Expected Unexpected(E err) noexcept {
    Expected out;
    out.error_ = err;
    out.ok_ = false;
    return out;
  }

  /**
   * @brief Checks whether a valid value is present.
   * @return True if valid, false if holding an error.
   */
  constexpr bool has_value() const noexcept { return ok_; }

  /**
   * @brief Accesses the valid value payload.
   * @return Const reference to `T`.
   */
  constexpr const T& value() const noexcept { return value_; }

  /**
   * @brief Accesses the structured error code.
   * @return Error enum `E`.
   */
  constexpr E error() const noexcept { return error_; }

 private:
  constexpr Expected() noexcept : value_{}, error_{}, ok_(false) {}
  T value_;
  E error_;
  bool ok_;
};

/**
 * @brief Aggregated wire ingestion counters verified across all error styles.
 */
struct WireIngestSummary {
  uint64_t accepted_lines = 0;
  uint64_t rejected_lines = 0;
  uint64_t enterprise_lines = 0;
  uint64_t total_duration_us = 0;
  uint64_t total_request_bytes = 0;
  std::array<uint64_t, kWireErrorCodeCount> error_counts{};

  bool operator==(const WireIngestSummary& other) const = default;

  /**
   * @brief Merges partial worker summary into this summary.
   * @param other Partial task summary.
   */
  void MergeFrom(const WireIngestSummary& other) noexcept {
    accepted_lines += other.accepted_lines;
    rejected_lines += other.rejected_lines;
    enterprise_lines += other.enterprise_lines;
    total_duration_us += other.total_duration_us;
    total_request_bytes += other.total_request_bytes;
    for (size_t i = 0; i < error_counts.size(); ++i) {
      error_counts[i] += other.error_counts[i];
    }
  }
};

/**
 * @brief Combined output of the unified end-to-end API trace collector
 *        (`3-Layer W3C Front Door -> ColumnarSpanChunk -> 4 Batch Stages`).
 */
struct EndToEndCollectorReport {
  WireIngestSummary wire;
  PipelineMetricsSnapshot pipeline;
};

/**
 * @brief Multi-core wire ingestion stats with task `p50` / `p99` latency.
 */
struct WireScaleStats {
  WireIngestSummary summary;
  double p50_task_ms = 0.0;
  double p99_task_ms = 0.0;
};

/**
 * @brief Layer 1 (Protocol Adapter): Parses raw W3C `traceparent` wire text.
 */
class ISpanWireParser {
 public:
  virtual ~ISpanWireParser() = default;

  /**
   * @brief Parses one wire line or throws `WireParseException` on syntax error.
   * @param line Raw serialized W3C `traceparent` frame.
   * @return Decoded `ParsedWireSpan`.
   */
  virtual ParsedWireSpan ParseOrThrow(std::string_view line) const = 0;

  /**
   * @brief Parses one wire line returning `absl::StatusOr<ParsedWireSpan>`.
   * @param line Raw serialized W3C `traceparent` frame.
   * @return `ParsedWireSpan` or invalid-argument `absl::Status`.
   */
  virtual absl::StatusOr<ParsedWireSpan> ParseStatusOr(
      std::string_view line) const = 0;

  /**
   * @brief Parses one wire line returning `Expected<ParsedWireSpan, E>`.
   * @param line Raw serialized W3C `traceparent` frame.
   * @return `ParsedWireSpan` or `WireParseError`.
   */
  virtual Expected<ParsedWireSpan, WireParseError> ParseExpected(
      std::string_view line) const noexcept = 0;
};

/**
 * @brief Layer 2 (Application Use Case): Tenant authorization & route SLOs.
 */
class IWireIngestUseCase {
 public:
  virtual ~IWireIngestUseCase() = default;

  /**
   * @brief Parses and authorizes `line`, throwing `WireParseException` on fail.
   * @param line Raw serialized W3C frame.
   * @return Authorized `ValidatedWireSpan`.
   */
  virtual ValidatedWireSpan IngestOrThrow(std::string_view line) const = 0;

  /**
   * @brief Parses and authorizes `line` returning `absl::StatusOr`.
   * @param line Raw serialized W3C frame.
   * @return Authorized `ValidatedWireSpan` or error `absl::Status`.
   */
  virtual absl::StatusOr<ValidatedWireSpan> IngestStatusOr(
      std::string_view line) const = 0;

  /**
   * @brief Parses and authorizes `line` returning `Expected`.
   * @param line Raw serialized W3C frame.
   * @return Authorized `ValidatedWireSpan` or `WireParseError`.
   */
  virtual Expected<ValidatedWireSpan, WireParseError> IngestExpected(
      std::string_view line) const noexcept = 0;

  /**
   * @brief Parses and authorizes a batch of wire lines into `summary`.
   * @param lines Slice of raw serialized W3C frames.
   * @param summary Output ingestion summary accumulator.
   */
  virtual void IngestBatch(std::span<const std::string> lines,
                           WireIngestSummary& summary) const noexcept = 0;
};

/**
 * @brief Layer 3 (Edge Controller): Frame envelope guard & use-case caller.
 */
class IWireIngressController {
 public:
  virtual ~IWireIngressController() = default;

  /**
   * @brief Validates frame bounds and dispatches via exceptions.
   * @param frame Raw network text frame.
   * @return Authorized `ValidatedWireSpan`.
   */
  virtual ValidatedWireSpan HandleOrThrow(std::string_view frame) const = 0;

  /**
   * @brief Validates frame bounds and dispatches via `absl::StatusOr`.
   * @param frame Raw network text frame.
   * @return Authorized `ValidatedWireSpan` or error `absl::Status`.
   */
  virtual absl::StatusOr<ValidatedWireSpan> HandleStatusOr(
      std::string_view frame) const = 0;

  /**
   * @brief Validates frame bounds and dispatches via `Expected`.
   * @param frame Raw network text frame.
   * @return Authorized `ValidatedWireSpan` or `WireParseError`.
   */
  virtual Expected<ValidatedWireSpan, WireParseError> HandleExpected(
      std::string_view frame) const noexcept = 0;

  /**
   * @brief Validates and dispatches a batch of frames into `summary`.
   * @param frames Slice of raw network text frames.
   * @param summary Output ingestion summary accumulator.
   */
  virtual void HandleBatch(std::span<const std::string> frames,
                           WireIngestSummary& summary) const noexcept = 0;
};

/**
 * @brief Wires up the production 3-layer Clean Architecture ingress stack.
 * @param catalog Shared tenant and route-SLO policy catalog.
 * @return Owned `IWireIngressController`.
 */
std::unique_ptr<IWireIngressController> MakeProductionWireIngressController(
    const TelemetryPolicyCatalog& catalog);

/**
 * @brief Ingests a slice of wire lines using `try`/`catch` exceptions.
 * @param lines Slice of serialized W3C wire lines.
 * @param controller 3-layer Clean Architecture controller.
 * @return Aggregated `WireIngestSummary`.
 */
WireIngestSummary IngestWireWithExceptions(
    std::span<const std::string> lines,
    const IWireIngressController& controller);

/**
 * @brief Ingests a slice of wire lines using `absl::StatusOr`.
 * @param lines Slice of serialized W3C wire lines.
 * @param controller 3-layer Clean Architecture controller.
 * @return Aggregated `WireIngestSummary`.
 */
WireIngestSummary IngestWireWithStatusOr(
    std::span<const std::string> lines,
    const IWireIngressController& controller);

/**
 * @brief Ingests a slice of wire lines using `Expected<T, E>`.
 * @param lines Slice of serialized W3C wire lines.
 * @param controller 3-layer Clean Architecture controller.
 * @return Aggregated `WireIngestSummary`.
 */
WireIngestSummary IngestWireWithExpected(
    std::span<const std::string> lines,
    const IWireIngressController& controller) noexcept;

/**
 * @brief Ingests a slice of wire lines in 1,024-line batch chunks.
 * @param lines Slice of serialized W3C wire lines.
 * @param controller 3-layer Clean Architecture controller.
 * @return Aggregated `WireIngestSummary`.
 */
WireIngestSummary IngestWireWithBatchCollector(
    std::span<const std::string> lines,
    const IWireIngressController& controller) noexcept;

/**
 * @brief Executes parallel multi-core exception ingestion across `pool`.
 * @param lines Full multi-million-line wire dataset.
 * @param controller Shared thread-safe 3-layer controller.
 * @param pool Persistent worker pool.
 * @return `WireScaleStats` including task `p50`/`p99`.
 */
WireScaleStats ExecuteParallelWireExceptions(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool);

/**
 * @brief Executes parallel multi-core `absl::StatusOr` ingestion across `pool`.
 * @param lines Full multi-million-line wire dataset.
 * @param controller Shared thread-safe 3-layer controller.
 * @param pool Persistent worker pool.
 * @return `WireScaleStats` including task `p50`/`p99`.
 */
WireScaleStats ExecuteParallelWireStatusOr(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool);

/**
 * @brief Executes parallel multi-core `Expected<T, E>` ingestion across `pool`.
 * @param lines Full multi-million-line wire dataset.
 * @param controller Shared thread-safe 3-layer controller.
 * @param pool Persistent worker pool.
 * @return `WireScaleStats` including task `p50`/`p99`.
 */
WireScaleStats ExecuteParallelWireExpected(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool);

/**
 * @brief Executes parallel multi-core 1,024-line batch ingestion across `pool`.
 * @param lines Full multi-million-line wire dataset.
 * @param controller Shared thread-safe 3-layer controller.
 * @param pool Persistent worker pool.
 * @return `WireScaleStats` including task `p50`/`p99`.
 */
WireScaleStats ExecuteParallelWireBatchCollector(
    std::span<const std::string> lines,
    const IWireIngressController& controller, ParallelWorkerPool& pool);

/**
 * @brief Options controlling W3C `traceparent` wire dataset synthesis.
 */
struct WireDatasetOptions {
  size_t count = 0;
  uint32_t error_bps = 0;
  uint64_t seed = kDefaultWireDatasetSeed;
};

/**
 * @brief Generates a dataset of serialized W3C `traceparent` wire lines from
 *        structured `WireDatasetOptions`.
 * @param options Line count, failure rate in basis points, and PRNG seed.
 * @return Vector of serialized wire line strings.
 */
std::vector<std::string> BuildAgedWireLineDataset(
    const WireDatasetOptions& options);

/**
 * @brief Convenience overload generating `count` serialized W3C wire lines.
 * @param count Number of wire lines (e.g., `4,194,304`).
 * @param error_bps Rejection rate in basis points (`0`..`10000`).
 * @param seed Deterministic PRNG seed.
 * @return Vector of serialized wire line strings.
 */
inline std::vector<std::string> BuildAgedWireLineDataset(
    size_t count, uint32_t error_bps, uint64_t seed = kDefaultWireDatasetSeed) {
  return BuildAgedWireLineDataset(
      WireDatasetOptions{.count = count, .error_bps = error_bps, .seed = seed});
}

/**
 * @brief Computes live allocated bytes of a serialized wire line dataset.
 * @param lines Wire line vector.
 * @return Live allocated bytes.
 */
uint64_t ComputeWireDatasetLiveBytes(
    std::span<const std::string> lines) noexcept;

/**
 * @brief Serializes a `RawTelemetrySpan` into a W3C `traceparent` wire frame
 *        (`00-<trace>-<span>-01|t=...|s=...|d=...|b=...|r=...|svc=...|/url`).
 * @param span Raw telemetry span record.
 * @return Serialized W3C UTF-8 wire line.
 */
std::string SerializeSpanToW3cWireFrame(const RawTelemetrySpan& span);

/**
 * @brief Runs the complete unified trace collector end to end: validates raw
 *        W3C wire frames through the 3-layer explicit-error Front Door, packs
 *        accepted spans into `1,024`-span `ColumnarSpanChunk`s, and executes
 *        all 4 decoupled `IBatchSpanStage` plugins into
 * `PipelineMetricsSnapshot`.
 * @param wire_frames Raw untrusted W3C wire frames.
 * @param ingress_controller 3-layer Clean Architecture front-door controller.
 * @param pipeline_stages 4-stage `IBatchSpanStage` enrichment & billing
 * plugins.
 * @return `EndToEndCollectorReport` combining `wire` and `pipeline` rollups.
 */
EndToEndCollectorReport ExecuteEndToEndWireCollector(
    std::span<const std::string> wire_frames,
    const IWireIngressController& ingress_controller,
    const std::vector<std::unique_ptr<IBatchSpanStage>>& pipeline_stages);

}  // namespace hotpath::episode21

#endif  // HOTPATH_COMMON_MODULAR_TELEMETRY_MODULAR_TELEMETRY_H_
