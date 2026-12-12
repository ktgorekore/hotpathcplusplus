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

package com.hotpath.episode21;

import static org.assertj.core.api.Assertions.assertThat;

import com.hotpath.episode21.JavaModularTelemetryForensics.BillingWorkInput;
import com.hotpath.episode21.JavaModularTelemetryForensics.ChunkSlice;
import com.hotpath.episode21.JavaModularTelemetryForensics.ColumnarSpanChunk;
import com.hotpath.episode21.JavaModularTelemetryForensics.EndToEndCollectorReport;
import com.hotpath.episode21.JavaModularTelemetryForensics.PipelineMetricsSnapshot;
import com.hotpath.episode21.JavaModularTelemetryForensics.RawTelemetrySpan;
import com.hotpath.episode21.JavaModularTelemetryForensics.RouteSloEvaluation;
import com.hotpath.episode21.JavaModularTelemetryForensics.ServiceRouteSloQuery;
import com.hotpath.episode21.JavaModularTelemetryForensics.SpanSlice;
import com.hotpath.episode21.JavaModularTelemetryForensics.TelemetryPolicyCatalog;
import com.hotpath.episode21.JavaModularTelemetryForensics.TelemetryPolicyDefaults;
import com.hotpath.episode21.JavaModularTelemetryForensics.TenantPolicy;
import com.hotpath.episode21.JavaModularTelemetryForensics.TenantPolicyDecision;
import com.hotpath.episode21.JavaModularTelemetryForensics.TenantPolicyQuery;
import com.hotpath.episode21.JavaModularTelemetryForensics.TenantTier;
import com.hotpath.episode21.JavaModularTelemetryForensics.ValidatedWireOutcome;
import com.hotpath.episode21.JavaModularTelemetryForensics.WireDatasetOptions;
import com.hotpath.episode21.JavaModularTelemetryForensics.WireFrameSlice;
import com.hotpath.episode21.JavaModularTelemetryForensics.WireIngestSummary;
import com.hotpath.episode21.JavaModularTelemetryForensics.WireIngressController;
import com.hotpath.episode21.JavaModularTelemetryForensics.WireParseFailure;
import org.junit.jupiter.api.Test;

/** JUnit 5 correctness &amp; cross-language golden parity suite for Episode 21 pipelines. */
public class JavaModularTelemetryTest {

  private static final int PARITY_SPAN_COUNT = 65536;
  private static final int PARTIAL_TAIL_SPAN_COUNT = 19007;
  private static final long PARTIAL_TAIL_SEED = 0x12345678L;
  private static final int[] FAILURE_RATES_BPS = {0, 1, 100, 500};

  @Test
  void domainRuleFunctionsHonorSemanticRecordsAndCustomDefaults() {
    assertThat(
            JavaModularTelemetryForensics.findCleanRouteEnd(
                "/internal/healthz/readiness?probe=kubelet"))
        .isEqualTo(-1);
    assertThat(
            JavaModularTelemetryForensics.findCleanRouteEnd(
                "/api/v2/checkout/authorize?token=secret123"))
        .isEqualTo(26);

    TelemetryPolicyDefaults customDefaults =
        new TelemetryPolicyDefaults(
            2_500,
            42,
            JavaModularTelemetryForensics.BASIS_POINTS_SCALE,
            JavaModularTelemetryForensics.MAX_CLAMP_REQUEST_BYTES,
            108,
            JavaModularTelemetryForensics.MAX_VALID_SPAN_DURATION_US);
    TelemetryPolicyCatalog customCatalog = new TelemetryPolicyCatalog(customDefaults);
    customCatalog.tenants.put(7L, new TenantPolicy(true, TenantTier.STANDARD, 2, 12_000));
    customCatalog.addServiceWeight("custom-edge-svc", 5);

    assertThat(
            JavaModularTelemetryForensics.evaluateTenantPolicy(
                customCatalog, new TenantPolicyQuery(7L, 3L, 200)))
        .isNull();

    TenantPolicyDecision errKept =
        JavaModularTelemetryForensics.evaluateTenantPolicy(
            customCatalog, new TenantPolicyQuery(7L, 3L, 503));
    assertThat(errKept).isNotNull();
    assertThat(errKept.rateMultiplierBps()).isEqualTo(12_000);

    RouteSloEvaluation slo =
        JavaModularTelemetryForensics.evaluateServiceRouteSlo(
            customCatalog,
            new ServiceRouteSloQuery("/api/v2/unlisted/endpoint", "custom-edge-svc", 3_000, 200));
    assertThat(slo.effectiveWeight()).isEqualTo(47);
    assertThat(slo.addedFlags() & JavaModularTelemetryForensics.FLAG_SLO_BREACH).isNotZero();

    long units =
        JavaModularTelemetryForensics.computeBillableUnits(
            new BillingWorkInput(1_000, 2_048, 14, 15_000, 12_000));
    assertThat(units).isEqualTo(36L);

    WireIngressController[] customControllers =
        JavaModularTelemetryForensics.makePolymorphicIngressControllers(customCatalog);
    String oversized =
        "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
            + "|t=7|s=200|d=900|b=512|r=1|svc=custom-edge-svc"
            + "|/api/v2/unlisted/endpoint/exceeding/one_hundred_and_eight";
    ValidatedWireOutcome outcome = customControllers[0].handleSealed(oversized);
    assertThat(outcome)
        .isEqualTo(
            new WireParseFailure(JavaModularTelemetryForensics.ERR_EMPTY_OR_OVERSIZED_FRAME));
  }

  @Test
  void allFivePipelinesMatchCrossLanguageGoldenCounts() {
    TelemetryPolicyCatalog catalog = JavaModularTelemetryForensics.buildProductionPolicyCatalog();
    RawTelemetrySpan[] spans =
        JavaModularTelemetryForensics.buildAgedSpanDataset(
            PARITY_SPAN_COUNT, JavaModularTelemetryForensics.DEFAULT_SPAN_DATASET_SEED);
    ColumnarSpanChunk[] chunks =
        JavaModularTelemetryForensics.buildColumnarSpanDataset(
            PARITY_SPAN_COUNT, JavaModularTelemetryForensics.DEFAULT_SPAN_DATASET_SEED);

    SpanSlice allSpans = SpanSlice.ofAll(spans);
    ChunkSlice allChunks = ChunkSlice.ofAll(chunks);

    PipelineMetricsSnapshot snapMono =
        JavaModularTelemetryForensics.executeFusedMonolithSlice(allSpans, catalog);
    PipelineMetricsSnapshot snapVal =
        JavaModularTelemetryForensics.executeValueSpanSlice(
            allSpans, JavaModularTelemetryForensics.makeValueSpanPipeline(catalog));
    PipelineMetricsSnapshot snapView =
        JavaModularTelemetryForensics.executeViewSpanSlice(
            allSpans, JavaModularTelemetryForensics.makeViewSpanPipeline(catalog));
    PipelineMetricsSnapshot snapRowBatch =
        JavaModularTelemetryForensics.executeRowBatchSlice(
            allSpans, JavaModularTelemetryForensics.makeBatchSpanPipeline(catalog));
    PipelineMetricsSnapshot snapColBatch =
        JavaModularTelemetryForensics.executeColumnarBatchSlice(
            allChunks, JavaModularTelemetryForensics.makeBatchSpanPipeline(catalog));

    assertThat(snapVal.acceptedSpans()).isEqualTo(44_818L);
    assertThat(snapVal.redactedRoutes()).isEqualTo(38_827L);
    assertThat(snapVal.sloBreaches()).isEqualTo(31_756L);
    assertThat(snapVal.totalBillableUnits()).isEqualTo(5_410_595L);
    assertThat(snapMono).isEqualTo(snapVal);
    assertThat(snapView).isEqualTo(snapVal);
    assertThat(snapRowBatch).isEqualTo(snapVal);
    assertThat(snapColBatch).isEqualTo(snapVal);
  }

  @Test
  void handlesPartialTailChunksIdentically() {
    TelemetryPolicyCatalog catalog = JavaModularTelemetryForensics.buildProductionPolicyCatalog();
    RawTelemetrySpan[] spans =
        JavaModularTelemetryForensics.buildAgedSpanDataset(
            PARTIAL_TAIL_SPAN_COUNT, PARTIAL_TAIL_SEED);
    ColumnarSpanChunk[] chunks =
        JavaModularTelemetryForensics.buildColumnarSpanDataset(
            PARTIAL_TAIL_SPAN_COUNT, PARTIAL_TAIL_SEED);

    PipelineMetricsSnapshot snapVal =
        JavaModularTelemetryForensics.executeValueSpanSlice(
            SpanSlice.ofAll(spans), JavaModularTelemetryForensics.makeValueSpanPipeline(catalog));
    PipelineMetricsSnapshot snapCol =
        JavaModularTelemetryForensics.executeColumnarBatchSlice(
            ChunkSlice.ofAll(chunks), JavaModularTelemetryForensics.makeBatchSpanPipeline(catalog));

    assertThat(snapCol).isEqualTo(snapVal);
  }

  @Test
  void threeLayerW3CWireIngressMatchesAcrossFailureRates() {
    TelemetryPolicyCatalog catalog = JavaModularTelemetryForensics.buildProductionPolicyCatalog();
    WireIngressController[] controllers =
        JavaModularTelemetryForensics.makePolymorphicIngressControllers(catalog);
    for (int bps : FAILURE_RATES_BPS) {
      String[] lines =
          JavaModularTelemetryForensics.buildAgedWireLineDataset(
              new WireDatasetOptions(
                  PARITY_SPAN_COUNT, bps, JavaModularTelemetryForensics.DEFAULT_WIRE_DATASET_SEED));
      WireFrameSlice allLines = WireFrameSlice.ofAll(lines);

      WireIngestSummary sFull =
          JavaModularTelemetryForensics.ingestWireExceptionsSlice(allLines, controllers);
      WireIngestSummary sNoStack =
          JavaModularTelemetryForensics.ingestWireStacklessSlice(allLines, controllers);
      WireIngestSummary sSealed =
          JavaModularTelemetryForensics.ingestWireSealedSlice(allLines, controllers);
      WireIngestSummary sBatch =
          JavaModularTelemetryForensics.ingestWireBatchSlice(allLines, controllers);

      assertThat(sFull.acceptedLines() + sFull.rejectedLines()).isEqualTo(PARITY_SPAN_COUNT);
      assertThat(sNoStack).isEqualTo(sFull);
      assertThat(sSealed).isEqualTo(sFull);
      assertThat(sBatch).isEqualTo(sFull);
    }
  }

  @Test
  void endToEndWireToColumnarCollectorMatchesRowPipelineBitForBit() {
    TelemetryPolicyCatalog catalog = JavaModularTelemetryForensics.buildProductionPolicyCatalog();
    RawTelemetrySpan[] spans =
        JavaModularTelemetryForensics.buildAgedSpanDataset(
            PARITY_SPAN_COUNT, JavaModularTelemetryForensics.DEFAULT_SPAN_DATASET_SEED);
    String[] wireFrames = new String[spans.length + 4];
    wireFrames[0] = "";
    wireFrames[1] =
        "00-zzzz2f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
            + "|t=1|s=200|d=900|b=512|r=0|svc=checkout-edge-gateway-prod|/api/v2/pay";
    for (int i = 0; i < spans.length; i++) {
      wireFrames[i + 2] = JavaModularTelemetryForensics.serializeSpanToW3cWireFrame(spans[i]);
    }
    wireFrames[spans.length + 2] =
        "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
            + "|t=1|s=999|d=900|b=512|r=0|svc=checkout-edge-gateway-prod|/api/v2/pay";
    wireFrames[spans.length + 3] =
        "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
            + "|t=1|s=200|d=-5|b=512|r=0|svc=checkout-edge-gateway-prod|/api/v2/pay";

    WireIngressController[] controllers =
        JavaModularTelemetryForensics.makePolymorphicIngressControllers(catalog);
    EndToEndCollectorReport report =
        JavaModularTelemetryForensics.executeEndToEndWireCollector(
            WireFrameSlice.ofAll(wireFrames),
            controllers[0],
            JavaModularTelemetryForensics.makeBatchSpanPipeline(catalog));

    PipelineMetricsSnapshot expected =
        JavaModularTelemetryForensics.executeViewSpanSlice(
            SpanSlice.ofAll(spans), JavaModularTelemetryForensics.makeViewSpanPipeline(catalog));

    assertThat(report.wire().acceptedLines() + report.wire().rejectedLines())
        .isEqualTo(PARITY_SPAN_COUNT + 4L);
    assertThat(report.pipeline()).isEqualTo(expected);
  }
}
