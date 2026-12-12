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

#include <algorithm>
#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <limits>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "absl/status/status.h"
#include "absl/status/statusor.h"
#include "common/modular_telemetry/modular_telemetry.h"

namespace hotpath::episode21 {
namespace {

// W3C `traceparent` (`00-<32-hex-trace-id>-<16-hex-span-id>-<2-hex-flags>|...`)
// protocol layout constants (https://www.w3.org/TR/trace-context/).
constexpr std::string_view kW3cVersionPrefix = "00-";
constexpr size_t kW3cHex64Chars = 16;
constexpr size_t kW3cTraceIdHiOffset = 3;
constexpr size_t kW3cTraceIdLoOffset = 19;
constexpr size_t kW3cTraceSpanDashOffset = 35;
constexpr size_t kW3cSpanIdOffset = 36;
constexpr size_t kW3cSpanFlagsDashOffset = 52;
constexpr size_t kW3cFlagsHiOffset = 53;
constexpr size_t kW3cFlagsLoOffset = 54;
constexpr size_t kW3cHeaderDelimiterOffset = 55;
constexpr size_t kW3cFieldsStartOffset = 56;
constexpr size_t kMinWireFrameChars = 64;

constexpr int kHexAlphaValueBase = 10;
constexpr uint32_t kBitsPerHexNibble = 4u;
constexpr uint64_t kDecimalRadix = 10ULL;

// =============================================================================
// Stage 1: HTTP Target PII Query Redaction & Internal Health Probe Filter
// =============================================================================

class SanitizeValueStage final : public IValueSpanStage {
 public:
  explicit SanitizeValueStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  std::optional<OwnedSpanDto> Process(OwnedSpanDto span) const override {
    if (span.duration_us == 0u) {
      return std::nullopt;
    }
    const RedactionOutcome red = SanitizeHttpTarget(span.sanitized_route);
    if (!red.keep) {
      return std::nullopt;
    }
    if (red.query_redacted) {
      span.sanitized_route.resize(red.clean_route.size());
      span.flags |= kSpanFlagQueryRedacted;
    }
    span.request_bytes =
        std::min(span.request_bytes, catalog_.defaults.max_clamp_request_bytes);
    return span;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class SanitizeViewStage final : public IViewSpanStage {
 public:
  explicit SanitizeViewStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  bool Process(BorrowedSpanView& span) const override {
    if (span.duration_us == 0u) {
      return false;
    }
    const RedactionOutcome red = SanitizeHttpTarget(span.sanitized_route);
    if (!red.keep) {
      return false;
    }
    span.sanitized_route = red.clean_route;
    if (red.query_redacted) {
      span.flags |= kSpanFlagQueryRedacted;
    }
    span.request_bytes =
        std::min(span.request_bytes, catalog_.defaults.max_clamp_request_bytes);
    return true;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class SanitizeBatchStage final : public IBatchSpanStage {
 public:
  void ProcessBatch(SpanBatch& batch) const override {
    size_t out = 0;
    const size_t n = batch.size;
    if (batch.columnar != nullptr) {
      const ColumnarSpanChunk& col = *batch.columnar;
      for (size_t s = 0; s < n; ++s) {
        const uint16_t idx = batch.sel[s];
        if (col.duration_us[idx] == 0u) {
          continue;
        }
        const RedactionOutcome red = SanitizeHttpTarget(col.TargetAt(idx));
        if (!red.keep) {
          continue;
        }
        batch.sel[out++] = idx;
        batch.sanitized_route[idx] = red.clean_route;
        batch.flags[idx] = red.query_redacted ? kSpanFlagQueryRedacted : 0u;
      }
    } else {
      const auto raw = batch.raw_spans;
      for (size_t s = 0; s < n; ++s) {
        const uint16_t idx = batch.sel[s];
        if (raw[idx].duration_us == 0u) {
          continue;
        }
        const RedactionOutcome red = SanitizeHttpTarget(raw[idx].http_target);
        if (!red.keep) {
          continue;
        }
        batch.sel[out++] = idx;
        batch.sanitized_route[idx] = red.clean_route;
        batch.flags[idx] = red.query_redacted ? kSpanFlagQueryRedacted : 0u;
      }
    }
    batch.size = out;
  }
};

// =============================================================================
// Stage 2: Tenant Catalog Lookup & Tail-Sampling Policy
// =============================================================================

class TenantPolicyValueStage final : public IValueSpanStage {
 public:
  explicit TenantPolicyValueStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  std::optional<OwnedSpanDto> Process(OwnedSpanDto span) const override {
    const std::optional<TenantPolicyDecision> decision = EvaluateTenantPolicy(
        catalog_, TenantPolicyQuery{.tenant_id = span.tenant_id,
                                    .trace_id_lo = span.trace_id_lo,
                                    .http_status = span.http_status});
    if (!decision.has_value()) {
      return std::nullopt;
    }
    span.tenant_rate_bps = decision->rate_multiplier_bps;
    span.flags |= decision->added_flags;
    return span;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class TenantPolicyViewStage final : public IViewSpanStage {
 public:
  explicit TenantPolicyViewStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  bool Process(BorrowedSpanView& span) const override {
    const std::optional<TenantPolicyDecision> decision = EvaluateTenantPolicy(
        catalog_, TenantPolicyQuery{.tenant_id = span.tenant_id,
                                    .trace_id_lo = span.trace_id_lo,
                                    .http_status = span.http_status});
    if (!decision.has_value()) {
      return false;
    }
    span.tenant_rate_bps = decision->rate_multiplier_bps;
    span.flags |= decision->added_flags;
    return true;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class TenantPolicyBatchStage final : public IBatchSpanStage {
 public:
  explicit TenantPolicyBatchStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  void ProcessBatch(SpanBatch& batch) const override {
    size_t out = 0;
    const size_t n = batch.size;
    if (batch.columnar != nullptr) {
      const ColumnarSpanChunk& col = *batch.columnar;
      for (size_t s = 0; s < n; ++s) {
        const uint16_t idx = batch.sel[s];
        const std::optional<TenantPolicyDecision> decision =
            EvaluateTenantPolicy(
                catalog_,
                TenantPolicyQuery{.tenant_id = col.tenant_id[idx],
                                  .trace_id_lo = col.trace_id_lo[idx],
                                  .http_status = col.http_status[idx]});
        if (!decision.has_value()) {
          continue;
        }
        batch.tenant_rate_bps[idx] = decision->rate_multiplier_bps;
        batch.flags[idx] |= decision->added_flags;
        batch.sel[out++] = idx;
      }
    } else {
      const auto raw = batch.raw_spans;
      for (size_t s = 0; s < n; ++s) {
        const uint16_t idx = batch.sel[s];
        const RawTelemetrySpan& r = raw[idx];
        const std::optional<TenantPolicyDecision> decision =
            EvaluateTenantPolicy(
                catalog_, TenantPolicyQuery{.tenant_id = r.tenant_id,
                                            .trace_id_lo = r.trace_id_lo,
                                            .http_status = r.http_status});
        if (!decision.has_value()) {
          continue;
        }
        batch.tenant_rate_bps[idx] = decision->rate_multiplier_bps;
        batch.flags[idx] |= decision->added_flags;
        batch.sel[out++] = idx;
      }
    }
    batch.size = out;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

// =============================================================================
// Stage 3: Service Route SLO Lookup & Lazy Dense Column Projection
// =============================================================================

class RouteSloValueStage final : public IValueSpanStage {
 public:
  explicit RouteSloValueStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  std::optional<OwnedSpanDto> Process(OwnedSpanDto span) const override {
    const RouteSloEvaluation slo = EvaluateServiceRouteSlo(
        catalog_, ServiceRouteSloQuery{.sanitized_route = span.sanitized_route,
                                       .service_name = span.service_name,
                                       .duration_us = span.duration_us,
                                       .http_status = span.http_status});
    span.base_weight = slo.effective_weight;
    span.latency_bucket = slo.latency_bucket;
    span.flags |= slo.added_flags;
    return span;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class RouteSloViewStage final : public IViewSpanStage {
 public:
  explicit RouteSloViewStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  bool Process(BorrowedSpanView& span) const override {
    const RouteSloEvaluation slo = EvaluateServiceRouteSlo(
        catalog_, ServiceRouteSloQuery{.sanitized_route = span.sanitized_route,
                                       .service_name = span.service_name,
                                       .duration_us = span.duration_us,
                                       .http_status = span.http_status});
    span.base_weight = slo.effective_weight;
    span.latency_bucket = slo.latency_bucket;
    span.flags |= slo.added_flags;
    return true;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class RouteSloBatchStage final : public IBatchSpanStage {
 public:
  explicit RouteSloBatchStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  void ProcessBatch(SpanBatch& batch) const override {
    const size_t n = batch.size;
    const uint32_t max_clamp_bytes = catalog_.defaults.max_clamp_request_bytes;
    if (batch.columnar != nullptr) {
      const ColumnarSpanChunk& col = *batch.columnar;
      // Dictionary-encoded column evaluation (Velox / OTel-Arrow): resolve the
      // chunk's 4-entry service dictionary against catalog_.service_weights
      // once per 1,024-span chunk, then index O(1) by service_dict_id[idx].
      std::array<uint32_t, kServiceDictionarySize> dict_svc_weights{};
      for (size_t d = 0; d < col.service_dictionary.size(); ++d) {
        const auto svc_it =
            catalog_.service_weights.find(col.service_dictionary[d]);
        dict_svc_weights[d] =
            (svc_it != catalog_.service_weights.end()) ? svc_it->second : 0u;
      }
      for (size_t s = 0; s < n; ++s) {
        const uint16_t idx = batch.sel[s];
        const uint32_t dur = col.duration_us[idx];
        const uint32_t svc_w =
            dict_svc_weights[col.service_dict_id[idx] & kServiceDictionaryMask];
        const RouteSloEvaluation slo = EvaluateResolvedRouteSlo(
            catalog_,
            ResolvedRouteSloQuery{.sanitized_route = batch.sanitized_route[idx],
                                  .service_weight = svc_w,
                                  .duration_us = dur,
                                  .http_status = col.http_status[idx]});
        batch.duration_us[s] = dur;
        batch.request_bytes[s] =
            std::min(col.request_bytes[idx], max_clamp_bytes);
        batch.base_weight[s] = slo.effective_weight;
        batch.tenant_rate_bps[s] = batch.tenant_rate_bps[idx];
        batch.region_rate_bps[s] =
            catalog_.region_rate_bps[col.region_id[idx] & kRegionIndexMask];
        batch.flags[s] = batch.flags[idx] | slo.added_flags;
        batch.latency_bucket[s] = slo.latency_bucket;
      }
    } else {
      const auto raw = batch.raw_spans;
      for (size_t s = 0; s < n; ++s) {
        const uint16_t idx = batch.sel[s];
        const RawTelemetrySpan& r = raw[idx];
        const RouteSloEvaluation slo = EvaluateServiceRouteSlo(
            catalog_,
            ServiceRouteSloQuery{.sanitized_route = batch.sanitized_route[idx],
                                 .service_name = r.service_name,
                                 .duration_us = r.duration_us,
                                 .http_status = r.http_status});
        batch.duration_us[s] = r.duration_us;
        batch.request_bytes[s] = std::min(r.request_bytes, max_clamp_bytes);
        batch.base_weight[s] = slo.effective_weight;
        batch.tenant_rate_bps[s] = batch.tenant_rate_bps[idx];
        batch.region_rate_bps[s] =
            catalog_.region_rate_bps[r.region_id & kRegionIndexMask];
        batch.flags[s] = batch.flags[idx] | slo.added_flags;
        batch.latency_bucket[s] = slo.latency_bucket;
      }
    }
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

// =============================================================================
// Stage 4: Regional Billing & Cost Unit Enrichment (Dense SIMD Loop in Batch)
// =============================================================================

class RegionalBillingValueStage final : public IValueSpanStage {
 public:
  explicit RegionalBillingValueStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  std::optional<OwnedSpanDto> Process(OwnedSpanDto span) const override {
    const uint32_t reg_bps =
        catalog_.region_rate_bps[span.region_id & kRegionIndexMask];
    span.billable_units = ComputeBillableUnits(BillingWorkInput{
        .duration_us = span.duration_us,
        .request_bytes = span.request_bytes,
        .base_weight = span.base_weight,
        .tenant_rate_bps = span.tenant_rate_bps,
        .region_rate_bps = reg_bps,
    });
    return span;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class RegionalBillingViewStage final : public IViewSpanStage {
 public:
  explicit RegionalBillingViewStage(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  bool Process(BorrowedSpanView& span) const override {
    const uint32_t reg_bps =
        catalog_.region_rate_bps[span.region_id & kRegionIndexMask];
    span.billable_units = ComputeBillableUnits(BillingWorkInput{
        .duration_us = span.duration_us,
        .request_bytes = span.request_bytes,
        .base_weight = span.base_weight,
        .tenant_rate_bps = span.tenant_rate_bps,
        .region_rate_bps = reg_bps,
    });
    return true;
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class RegionalBillingBatchStage final : public IBatchSpanStage {
 public:
  void ProcessBatch(SpanBatch& batch) const override {
    const size_t n = batch.size;
    for (size_t s = 0; s < n; ++s) {
      batch.billable_units[s] = ComputeBillableUnits(BillingWorkInput{
          .duration_us = batch.duration_us[s],
          .request_bytes = batch.request_bytes[s],
          .base_weight = batch.base_weight[s],
          .tenant_rate_bps = batch.tenant_rate_bps[s],
          .region_rate_bps = batch.region_rate_bps[s],
      });
    }
  }
};

// =============================================================================
// Story 3: 3-Layer Clean Architecture W3C `traceparent` Wire Ingestion
// =============================================================================

inline int DecodeHexNibble(char c) noexcept {
  if (c >= '0' && c <= '9') {
    return c - '0';
  }
  if (c >= 'a' && c <= 'f') {
    return kHexAlphaValueBase + (c - 'a');
  }
  return -1;
}

inline std::optional<uint64_t> ParseHex64(std::string_view hex16) noexcept {
  if (hex16.size() != kW3cHex64Chars) {
    return std::nullopt;
  }
  uint64_t val = 0;
  for (char c : hex16) {
    const int nibble = DecodeHexNibble(c);
    if (nibble < 0) {
      return std::nullopt;
    }
    val = (val << kBitsPerHexNibble) | static_cast<uint64_t>(nibble);
  }
  return val;
}

inline std::optional<uint64_t> ParsePositiveUint64(
    std::string_view digits) noexcept {
  if (digits.empty()) {
    return std::nullopt;
  }
  uint64_t val = 0;
  for (char c : digits) {
    if (c < '0' || c > '9') {
      return std::nullopt;
    }
    val = val * kDecimalRadix + static_cast<uint64_t>(c - '0');
  }
  return val;
}

inline Expected<ParsedWireSpan, WireParseError> ParseWireSpanLine(
    std::string_view line, const TelemetryPolicyDefaults& defaults) noexcept {
  if (line.size() < kMinWireFrameChars ||
      line.substr(0, kW3cVersionPrefix.size()) != kW3cVersionPrefix ||
      line[kW3cTraceSpanDashOffset] != '-' ||
      line[kW3cSpanFlagsDashOffset] != '-' ||
      line[kW3cHeaderDelimiterOffset] != '|') {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kMalformedTraceparent);
  }
  const std::optional<uint64_t> trace_hi =
      ParseHex64(line.substr(kW3cTraceIdHiOffset, kW3cHex64Chars));
  const std::optional<uint64_t> trace_lo =
      ParseHex64(line.substr(kW3cTraceIdLoOffset, kW3cHex64Chars));
  const std::optional<uint64_t> span_id =
      ParseHex64(line.substr(kW3cSpanIdOffset, kW3cHex64Chars));
  if (!trace_hi.has_value() || !trace_lo.has_value() ||
      (*trace_hi == 0ULL && *trace_lo == 0ULL) || !span_id.has_value() ||
      *span_id == 0ULL || DecodeHexNibble(line[kW3cFlagsHiOffset]) < 0 ||
      DecodeHexNibble(line[kW3cFlagsLoOffset]) < 0) {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kMalformedTraceparent);
  }

  size_t pos = kW3cFieldsStartOffset;
  auto next_token =
      [&](std::string_view prefix) -> std::optional<std::string_view> {
    const size_t bar = line.find('|', pos);
    if (bar == std::string_view::npos) {
      return std::nullopt;
    }
    const std::string_view seg = line.substr(pos, bar - pos);
    pos = bar + 1;
    if (seg.size() <= prefix.size() || seg.substr(0, prefix.size()) != prefix) {
      return std::nullopt;
    }
    return seg.substr(prefix.size());
  };

  const std::optional<std::string_view> s_tenant = next_token("t=");
  const std::optional<uint64_t> tenant_id =
      s_tenant.has_value() ? ParsePositiveUint64(*s_tenant) : std::nullopt;
  if (!tenant_id.has_value() || *tenant_id == 0ULL) {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kInvalidTenantField);
  }

  const std::optional<std::string_view> s_status = next_token("s=");
  const std::optional<uint64_t> status =
      s_status.has_value() ? ParsePositiveUint64(*s_status) : std::nullopt;
  if (!status.has_value() || *status < kHttpMinValidStatus ||
      *status > kHttpMaxValidStatus) {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kInvalidStatusField);
  }

  const std::optional<std::string_view> s_dur = next_token("d=");
  const std::optional<uint64_t> dur_us =
      s_dur.has_value() ? ParsePositiveUint64(*s_dur) : std::nullopt;
  if (!dur_us.has_value() || *dur_us > defaults.max_wire_duration_us) {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kInvalidDurationField);
  }

  const std::optional<std::string_view> s_bytes = next_token("b=");
  const std::optional<uint64_t> req_bytes =
      s_bytes.has_value() ? ParsePositiveUint64(*s_bytes) : std::nullopt;
  if (!req_bytes.has_value() || *req_bytes > defaults.max_clamp_request_bytes) {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kInvalidBytesOrTarget);
  }

  const std::optional<std::string_view> s_region = next_token("r=");
  const std::optional<uint64_t> region_id =
      s_region.has_value() ? ParsePositiveUint64(*s_region) : std::nullopt;
  if (!region_id.has_value() || *region_id >= kRegionCount) {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kInvalidBytesOrTarget);
  }

  const std::optional<std::string_view> s_service = next_token("svc=");
  if (!s_service.has_value()) {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kInvalidBytesOrTarget);
  }

  const std::string_view target = line.substr(pos);
  if (target.empty() || target[0] != '/') {
    return Expected<ParsedWireSpan, WireParseError>::Unexpected(
        WireParseError::kInvalidBytesOrTarget);
  }
  return ParsedWireSpan{
      .trace_id_lo = *trace_lo,
      .tenant_id = *tenant_id,
      .duration_us = static_cast<uint32_t>(*dur_us),
      .request_bytes = static_cast<uint32_t>(*req_bytes),
      .http_status = static_cast<uint16_t>(*status),
      .region_id = static_cast<uint16_t>(*region_id),
      .service_name = *s_service,
      .raw_http_target = target,
  };
}

inline Expected<ValidatedWireSpan, WireParseError> AuthorizeWireSpan(
    const TelemetryPolicyCatalog& catalog,
    const ParsedWireSpan& parsed) noexcept {
  const auto t_it = catalog.tenants.find(parsed.tenant_id);
  if (t_it == catalog.tenants.end() || !t_it->second.active) {
    return Expected<ValidatedWireSpan, WireParseError>::Unexpected(
        WireParseError::kSuspendedTenant);
  }
  const auto s_it = catalog.service_weights.find(parsed.service_name);
  const uint32_t service_weight =
      (s_it != catalog.service_weights.end()) ? s_it->second : 0u;
  return ValidatedWireSpan{
      .trace_id_lo = parsed.trace_id_lo,
      .tenant_id = parsed.tenant_id,
      .duration_us = parsed.duration_us,
      .request_bytes = parsed.request_bytes,
      .http_status = parsed.http_status,
      .region_id = parsed.region_id,
      .tenant_rate_bps = t_it->second.rate_multiplier_bps,
      .service_weight = service_weight,
      .service_name = parsed.service_name,
      .raw_http_target = parsed.raw_http_target,
  };
}

inline absl::Status ToAbseilWireError(WireParseError err) {
  if (err == WireParseError::kSuspendedTenant) {
    return absl::PermissionDeniedError("Suspended or unknown tenant ID");
  }
  return absl::InvalidArgumentError("Malformed W3C telemetry wire frame");
}

class ProductionSpanWireParser final : public ISpanWireParser {
 public:
  explicit ProductionSpanWireParser(const TelemetryPolicyCatalog& catalog)
      : catalog_(catalog) {}

  ParsedWireSpan ParseOrThrow(std::string_view line) const override {
    const auto parsed = ParseWireSpanLine(line, catalog_.defaults);
    if (!parsed.has_value()) {
      throw WireParseException(parsed.error());
    }
    return parsed.value();
  }

  absl::StatusOr<ParsedWireSpan> ParseStatusOr(
      std::string_view line) const override {
    const auto parsed = ParseWireSpanLine(line, catalog_.defaults);
    if (!parsed.has_value()) {
      return ToAbseilWireError(parsed.error());
    }
    return parsed.value();
  }

  Expected<ParsedWireSpan, WireParseError> ParseExpected(
      std::string_view line) const noexcept override {
    return ParseWireSpanLine(line, catalog_.defaults);
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
};

class ProductionWireIngestUseCase final : public IWireIngestUseCase {
 public:
  ProductionWireIngestUseCase(const TelemetryPolicyCatalog& catalog,
                              std::unique_ptr<ISpanWireParser> parser)
      : catalog_(catalog), parser_(std::move(parser)) {}

  ValidatedWireSpan IngestOrThrow(std::string_view line) const override {
    const ParsedWireSpan parsed = parser_->ParseOrThrow(line);
    const auto valid = AuthorizeWireSpan(catalog_, parsed);
    if (!valid.has_value()) {
      throw WireParseException(valid.error());
    }
    return valid.value();
  }

  absl::StatusOr<ValidatedWireSpan> IngestStatusOr(
      std::string_view line) const override {
    absl::StatusOr<ParsedWireSpan> parsed = parser_->ParseStatusOr(line);
    if (!parsed.ok()) {
      return parsed.status();
    }
    const auto valid = AuthorizeWireSpan(catalog_, *parsed);
    if (!valid.has_value()) {
      return ToAbseilWireError(valid.error());
    }
    return valid.value();
  }

  Expected<ValidatedWireSpan, WireParseError> IngestExpected(
      std::string_view line) const noexcept override {
    const auto parsed = parser_->ParseExpected(line);
    if (!parsed.has_value()) {
      return Expected<ValidatedWireSpan, WireParseError>::Unexpected(
          parsed.error());
    }
    return AuthorizeWireSpan(catalog_, parsed.value());
  }

  void IngestBatch(std::span<const std::string> lines,
                   WireIngestSummary& summary) const noexcept override {
    const size_t max_frame_bytes = catalog_.defaults.max_wire_frame_bytes;
    for (const std::string& frame : lines) {
      if (frame.empty() || frame.size() > max_frame_bytes) {
        ++summary.rejected_lines;
        ++summary.error_counts[static_cast<size_t>(
            WireParseError::kEmptyOrOversizedFrame)];
        continue;
      }
      const auto res = IngestExpected(frame);
      if (res.has_value()) {
        const ValidatedWireSpan& v = res.value();
        ++summary.accepted_lines;
        summary.total_duration_us += v.duration_us;
        summary.total_request_bytes += v.request_bytes;
        if (v.tenant_rate_bps > kBasisPointsScale) {
          ++summary.enterprise_lines;
        }
      } else {
        ++summary.rejected_lines;
        ++summary.error_counts[static_cast<size_t>(res.error())];
      }
    }
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
  std::unique_ptr<ISpanWireParser> parser_;
};

class ProductionWireIngressController final : public IWireIngressController {
 public:
  ProductionWireIngressController(const TelemetryPolicyCatalog& catalog,
                                  std::unique_ptr<IWireIngestUseCase> use_case)
      : catalog_(catalog), use_case_(std::move(use_case)) {}

  ValidatedWireSpan HandleOrThrow(std::string_view frame) const override {
    if (frame.empty() ||
        frame.size() > catalog_.defaults.max_wire_frame_bytes) {
      throw WireParseException(WireParseError::kEmptyOrOversizedFrame);
    }
    return use_case_->IngestOrThrow(frame);
  }

  absl::StatusOr<ValidatedWireSpan> HandleStatusOr(
      std::string_view frame) const override {
    if (frame.empty() ||
        frame.size() > catalog_.defaults.max_wire_frame_bytes) {
      return ToAbseilWireError(WireParseError::kEmptyOrOversizedFrame);
    }
    return use_case_->IngestStatusOr(frame);
  }

  Expected<ValidatedWireSpan, WireParseError> HandleExpected(
      std::string_view frame) const noexcept override {
    if (frame.empty() ||
        frame.size() > catalog_.defaults.max_wire_frame_bytes) {
      return Expected<ValidatedWireSpan, WireParseError>::Unexpected(
          WireParseError::kEmptyOrOversizedFrame);
    }
    return use_case_->IngestExpected(frame);
  }

  void HandleBatch(std::span<const std::string> frames,
                   WireIngestSummary& summary) const noexcept override {
    use_case_->IngestBatch(frames, summary);
  }

 private:
  const TelemetryPolicyCatalog& catalog_;
  std::unique_ptr<IWireIngestUseCase> use_case_;
};

}  // namespace

PipelineMetricsSnapshot ExecuteFusedMonolithOwnedPipeline(
    std::span<const RawTelemetrySpan> spans,
    const TelemetryPolicyCatalog& catalog) {
  PipelineMetricsSnapshot out{};
  const uint32_t max_clamp_bytes = catalog.defaults.max_clamp_request_bytes;
  for (const RawTelemetrySpan& raw : spans) {
    if (raw.duration_us == 0u) {
      continue;
    }
    const RedactionOutcome red = SanitizeHttpTarget(raw.http_target);
    if (!red.keep) {
      continue;
    }
    std::string redacted_storage;
    if (red.query_redacted) {
      redacted_storage.assign(red.clean_route.data(), red.clean_route.size());
    }
    const std::string& clean_route =
        red.query_redacted ? redacted_storage : raw.http_target;
    uint32_t flags = red.query_redacted ? kSpanFlagQueryRedacted : 0u;
    const uint32_t clamped_bytes = std::min(raw.request_bytes, max_clamp_bytes);

    const std::optional<TenantPolicyDecision> tenant = EvaluateTenantPolicy(
        catalog, TenantPolicyQuery{.tenant_id = raw.tenant_id,
                                   .trace_id_lo = raw.trace_id_lo,
                                   .http_status = raw.http_status});
    if (!tenant.has_value()) {
      continue;
    }
    flags |= tenant->added_flags;

    const RouteSloEvaluation slo = EvaluateServiceRouteSlo(
        catalog, ServiceRouteSloQuery{.sanitized_route = clean_route,
                                      .service_name = raw.service_name,
                                      .duration_us = raw.duration_us,
                                      .http_status = raw.http_status});
    flags |= slo.added_flags;

    const uint32_t reg_bps =
        catalog.region_rate_bps[raw.region_id & kRegionIndexMask];
    const uint64_t units = ComputeBillableUnits(BillingWorkInput{
        .duration_us = raw.duration_us,
        .request_bytes = clamped_bytes,
        .base_weight = slo.effective_weight,
        .tenant_rate_bps = tenant->rate_multiplier_bps,
        .region_rate_bps = reg_bps,
    });

    out.RecordSpan(CompletedSpanMetrics{
        .flags = flags,
        .request_bytes = clamped_bytes,
        .billable_units = units,
        .latency_bucket = slo.latency_bucket,
    });
  }
  return out;
}

std::vector<std::unique_ptr<IValueSpanStage>> MakeValueSpanPipeline(
    const TelemetryPolicyCatalog& catalog) {
  std::vector<std::unique_ptr<IValueSpanStage>> stages;
  stages.reserve(4);
  stages.push_back(std::make_unique<SanitizeValueStage>(catalog));
  stages.push_back(std::make_unique<TenantPolicyValueStage>(catalog));
  stages.push_back(std::make_unique<RouteSloValueStage>(catalog));
  stages.push_back(std::make_unique<RegionalBillingValueStage>(catalog));
  return stages;
}

std::vector<std::unique_ptr<IViewSpanStage>> MakeViewSpanPipeline(
    const TelemetryPolicyCatalog& catalog) {
  std::vector<std::unique_ptr<IViewSpanStage>> stages;
  stages.reserve(4);
  stages.push_back(std::make_unique<SanitizeViewStage>(catalog));
  stages.push_back(std::make_unique<TenantPolicyViewStage>(catalog));
  stages.push_back(std::make_unique<RouteSloViewStage>(catalog));
  stages.push_back(std::make_unique<RegionalBillingViewStage>(catalog));
  return stages;
}

std::vector<std::unique_ptr<IBatchSpanStage>> MakeBatchSpanPipeline(
    const TelemetryPolicyCatalog& catalog) {
  std::vector<std::unique_ptr<IBatchSpanStage>> stages;
  stages.reserve(4);
  stages.push_back(std::make_unique<SanitizeBatchStage>());
  stages.push_back(std::make_unique<TenantPolicyBatchStage>(catalog));
  stages.push_back(std::make_unique<RouteSloBatchStage>(catalog));
  stages.push_back(std::make_unique<RegionalBillingBatchStage>());
  return stages;
}

std::unique_ptr<IWireIngressController> MakeProductionWireIngressController(
    const TelemetryPolicyCatalog& catalog) {
  auto parser = std::make_unique<ProductionSpanWireParser>(catalog);
  auto use_case =
      std::make_unique<ProductionWireIngestUseCase>(catalog, std::move(parser));
  return std::make_unique<ProductionWireIngressController>(catalog,
                                                           std::move(use_case));
}

}  // namespace hotpath::episode21
