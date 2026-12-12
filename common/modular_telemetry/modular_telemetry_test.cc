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

#include "common/modular_telemetry/modular_telemetry.h"

#include <cstdint>
#include <numeric>
#include <string>

#include "gtest/gtest.h"

namespace hotpath::episode21 {
namespace {

TEST(ModularTelemetryTest, DomainRuleFunctionsHonorSemanticStructsAndDefaults) {
  // Stage 1: SanitizeHttpTarget filters non-API health probes and scrubs PII.
  const RedactionOutcome probe =
      SanitizeHttpTarget("/internal/healthz/readiness?probe=kubelet");
  EXPECT_FALSE(probe.keep);

  const RedactionOutcome redacted =
      SanitizeHttpTarget("/api/v2/checkout/authorize?token=secret123");
  EXPECT_TRUE(redacted.keep);
  EXPECT_TRUE(redacted.query_redacted);
  EXPECT_EQ(redacted.clean_route, "/api/v2/checkout/authorize");

  const RedactionOutcome clean = SanitizeHttpTarget("/api/v2/payments/settle");
  EXPECT_TRUE(clean.keep);
  EXPECT_FALSE(clean.query_redacted);
  EXPECT_EQ(clean.clean_route, "/api/v2/payments/settle");

  // Stage 2 & Stage 3: Custom non-default TelemetryPolicyDefaults verify zero
  // hidden magic numbers inside domain evaluators.
  TelemetryPolicyCatalog custom_catalog;
  custom_catalog.defaults.fallback_slo_threshold_us = 2500u;
  custom_catalog.defaults.fallback_route_weight = 42u;
  custom_catalog.defaults.max_wire_frame_bytes = 96u;
  custom_catalog.tenants.emplace(7ULL,
                                 TenantPolicy{.active = true,
                                              .tier = TenantTier::kStandard,
                                              .sample_modulus = 2u,
                                              .rate_multiplier_bps = 12'000u});
  custom_catalog.service_weights.emplace("custom-edge-svc", 5u);

  // Odd trace_id_lo with HTTP 200 is sampled out, while HTTP 503 bypasses tail
  // sampling so errors are never dropped.
  EXPECT_FALSE(EvaluateTenantPolicy(custom_catalog,
                                    TenantPolicyQuery{.tenant_id = 7ULL,
                                                      .trace_id_lo = 3ULL,
                                                      .http_status = 200u})
                   .has_value());
  const auto kept_err = EvaluateTenantPolicy(
      custom_catalog,
      TenantPolicyQuery{
          .tenant_id = 7ULL, .trace_id_lo = 3ULL, .http_status = 503u});
  ASSERT_TRUE(kept_err.has_value());
  EXPECT_EQ(kept_err->rate_multiplier_bps, 12'000u);
  EXPECT_EQ(kept_err->added_flags, 0u);

  // Unlisted route uses custom fallback_slo_threshold_us (2,500 us) and custom
  // fallback_route_weight (42) + service_weight (5) = 47.
  const RouteSloEvaluation custom_slo = EvaluateServiceRouteSlo(
      custom_catalog,
      ServiceRouteSloQuery{.sanitized_route = "/api/v2/unlisted/endpoint",
                           .service_name = "custom-edge-svc",
                           .duration_us = 3000u,
                           .http_status = 200u});
  EXPECT_EQ(custom_slo.effective_weight, 47u);
  EXPECT_NE(custom_slo.added_flags & kSpanFlagSloBreach, 0u);

  // Stage 4: ComputeBillableUnits takes semantic BillingWorkInput.
  const uint64_t units = ComputeBillableUnits(BillingWorkInput{
      .duration_us = 1000u,       // 4 duration ticks (250 us/tick)
      .request_bytes = 2048u,     // 2 KiB ticks
      .base_weight = 14u,         // 14 + 4 + 2 = 20 work units
      .tenant_rate_bps = 15000u,  // 20 * 1.5 = 30
      .region_rate_bps = 12000u,  // 30 * 1.2 = 36
  });
  EXPECT_EQ(units, 36u);

  // Custom max_wire_frame_bytes (96B) is enforced by 3-layer wire controller.
  const auto custom_ctrl = MakeProductionWireIngressController(custom_catalog);
  const std::string oversized_line(
      "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
      "|t=7|s=200|d=900|b=512|r=0|svc=custom-edge-svc|/api/v2/unlisted/long");
  const auto wire_res = custom_ctrl->HandleExpected(oversized_line);
  EXPECT_FALSE(wire_res.has_value());
  EXPECT_EQ(wire_res.error(), WireParseError::kEmptyOrOversizedFrame);
}

TEST(ModularTelemetryTest, AllFivePipelinesAndParallelPoolMatchGoldenCounts) {
  const TelemetryPolicyCatalog catalog = BuildProductionPolicyCatalog();
  const auto spans = BuildAgedSpanDataset(65536, kDefaultSpanDatasetSeed);
  const auto chunks = BuildColumnarSpanDataset(65536, kDefaultSpanDatasetSeed);

  const auto val_stages = MakeValueSpanPipeline(catalog);
  const auto view_stages = MakeViewSpanPipeline(catalog);
  const auto batch_stages = MakeBatchSpanPipeline(catalog);

  const PipelineMetricsSnapshot snap_mono =
      ExecuteFusedMonolithOwnedPipeline(spans, catalog);
  const PipelineMetricsSnapshot snap_val =
      ExecuteValueSpanPipeline(spans, val_stages);
  const PipelineMetricsSnapshot snap_view =
      ExecuteViewSpanPipeline(spans, view_stages);
  const PipelineMetricsSnapshot snap_row_batch =
      ExecuteRowBatchSpanPipeline(spans, batch_stages);
  const PipelineMetricsSnapshot snap_col_batch =
      ExecuteColumnarBatchPipeline(chunks, batch_stages);

  EXPECT_EQ(snap_val.accepted_spans, 44818u);
  EXPECT_EQ(snap_val.redacted_routes, 38827u);
  EXPECT_EQ(snap_val.slo_breaches, 31756u);
  EXPECT_EQ(snap_val.total_billable_units, 5410595u);

  const uint64_t hist_sum = std::accumulate(snap_val.histogram.begin(),
                                            snap_val.histogram.end(), 0ULL);
  EXPECT_EQ(hist_sum, snap_val.accepted_spans);

  EXPECT_EQ(snap_val, snap_mono);
  EXPECT_EQ(snap_val, snap_view);
  EXPECT_EQ(snap_val, snap_row_batch);
  EXPECT_EQ(snap_val, snap_col_batch);

  // Verify parallel multi-thread worker pool matches single-thread bit-for-bit:
  ParallelWorkerPool pool(4);
  EXPECT_EQ(snap_val,
            ExecuteParallelFusedMonolith(spans, catalog, pool).metrics);
  EXPECT_EQ(snap_val,
            ExecuteParallelValuePipeline(spans, val_stages, pool).metrics);
  EXPECT_EQ(snap_val,
            ExecuteParallelViewPipeline(spans, view_stages, pool).metrics);
  EXPECT_EQ(snap_val,
            ExecuteParallelRowBatchPipeline(spans, batch_stages, pool).metrics);
  EXPECT_EQ(
      snap_val,
      ExecuteParallelColumnarBatchPipeline(chunks, batch_stages, pool).metrics);

  // Verify columnar layout uses substantially less live RAM than row structs:
  const uint64_t row_bytes = ComputeRowDatasetLiveBytes(spans);
  const uint64_t col_bytes = ComputeColumnarDatasetLiveBytes(chunks);
  EXPECT_GT(row_bytes, col_bytes * 2);

  // Verify monolith redaction allocations are strictly bounded below full DTO
  // copies, and OS RSS introspection reports live resident pages:
  const uint64_t mono_req = ComputeFusedMonolithRequestedBytesPerPass(spans);
  const uint64_t dto_req = ComputeOwnedDtoRequestedBytesPerPass(spans);
  EXPECT_GT(mono_req, 0u);
  EXPECT_LT(mono_req, dto_req);
  EXPECT_GT(ReadProcessRssBytes(), 0u);
}

TEST(ModularTelemetryTest, HandlesPartialTailChunksAcrossLayoutsAndWorkers) {
  const TelemetryPolicyCatalog catalog = BuildProductionPolicyCatalog();
  constexpr size_t kPartialSpanCount = 19007;
  constexpr uint64_t kPartialSeed = 0x12345678ULL;
  const auto spans = BuildAgedSpanDataset(kPartialSpanCount, kPartialSeed);
  const auto chunks = BuildColumnarSpanDataset(kPartialSpanCount, kPartialSeed);
  ParallelWorkerPool pool(4);

  const PipelineMetricsSnapshot snap_val =
      ExecuteValueSpanPipeline(spans, MakeValueSpanPipeline(catalog));
  const PipelineMetricsSnapshot snap_col =
      ExecuteParallelColumnarBatchPipeline(chunks,
                                           MakeBatchSpanPipeline(catalog), pool)
          .metrics;

  EXPECT_EQ(snap_val, snap_col);
}

TEST(ModularTelemetryTest, ParallelThreeLayerW3CWireIngressMatchesAcrossRates) {
  const TelemetryPolicyCatalog catalog = BuildProductionPolicyCatalog();
  const auto controller = MakeProductionWireIngressController(catalog);
  ParallelWorkerPool pool(4);

  for (uint32_t bps : {0u, 1u, 100u, 500u}) {
    const auto lines = BuildAgedWireLineDataset(
        WireDatasetOptions{.count = 65536, .error_bps = bps});
    const WireIngestSummary s_exc =
        ExecuteParallelWireExceptions(lines, *controller, pool).summary;
    const WireIngestSummary s_status =
        ExecuteParallelWireStatusOr(lines, *controller, pool).summary;
    const WireIngestSummary s_exp =
        ExecuteParallelWireExpected(lines, *controller, pool).summary;
    const WireIngestSummary s_batch =
        ExecuteParallelWireBatchCollector(lines, *controller, pool).summary;

    EXPECT_EQ(s_exc.accepted_lines + s_exc.rejected_lines, 65536u);
    EXPECT_EQ(s_exc, s_exp) << "Mismatch at error_bps=" << bps;
    EXPECT_EQ(s_exc, s_batch) << "Mismatch at error_bps=" << bps;
    EXPECT_EQ(s_exc.accepted_lines, s_status.accepted_lines);
    EXPECT_EQ(s_exc.rejected_lines, s_status.rejected_lines);
    EXPECT_EQ(s_exc.enterprise_lines, s_status.enterprise_lines);
    EXPECT_EQ(s_exc.total_duration_us, s_status.total_duration_us);
    EXPECT_EQ(s_exc.total_request_bytes, s_status.total_request_bytes);
  }
}

TEST(ModularTelemetryTest,
     EndToEndWireToColumnarCollectorMatchesRowPipelineBitForBit) {
  const TelemetryPolicyCatalog catalog = BuildProductionPolicyCatalog();
  const auto spans = BuildAgedSpanDataset(65536, kDefaultSpanDatasetSeed);
  const auto expected_snap =
      ExecuteValueSpanPipeline(spans, MakeValueSpanPipeline(catalog));

  std::vector<std::string> wire_frames;
  wire_frames.reserve(spans.size() + 4);
  wire_frames.emplace_back("");  // Empty frame rejected at Layer 3.
  wire_frames.emplace_back(
      "00-zzzz2f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
      "|t=1|s=200|d=900|b=512|r=0|svc=checkout-edge-gateway-prod|/api/v2/pay");
  for (const RawTelemetrySpan& span : spans) {
    wire_frames.push_back(SerializeSpanToW3cWireFrame(span));
  }
  wire_frames.emplace_back(
      "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
      "|t=1|s=999|d=900|b=512|r=0|svc=checkout-edge-gateway-prod|/api/v2/pay");
  wire_frames.emplace_back(
      "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
      "|t=1|s=200|d=-5|b=512|r=0|svc=checkout-edge-gateway-prod|/api/v2/pay");

  const auto controller = MakeProductionWireIngressController(catalog);
  const auto batch_stages = MakeBatchSpanPipeline(catalog);
  const EndToEndCollectorReport report =
      ExecuteEndToEndWireCollector(wire_frames, *controller, batch_stages);

  EXPECT_EQ(report.wire.accepted_lines + report.wire.rejected_lines,
            wire_frames.size());
  EXPECT_GE(report.wire.rejected_lines, 4u);
  EXPECT_EQ(report.pipeline, expected_snap);
}

}  // namespace
}  // namespace hotpath::episode21
