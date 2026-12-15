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

package com.hotpath.episode22;

import static org.assertj.core.api.Assertions.assertThat;

import com.hotpath.episode22.ClassicGofStates.FlagSoupRecord;
import com.hotpath.episode22.ClassicGofStates.FlyweightPaymentContext;
import com.hotpath.episode22.ClassicGofStates.OpenTransitionContext;
import com.hotpath.episode22.PaymentDomain.LedgerSummaryAccumulator;
import com.hotpath.episode22.PaymentDomain.MerchantPolicy;
import com.hotpath.episode22.PaymentDomain.MerchantPolicyCatalog;
import com.hotpath.episode22.PaymentDomain.PaymentEventType;
import com.hotpath.episode22.PaymentDomain.PaymentLedgerSummary;
import com.hotpath.episode22.PaymentDomain.PaymentRailId;
import com.hotpath.episode22.PaymentDomain.PaymentStateTag;
import com.hotpath.episode22.PaymentDomain.PaymentWorkload;
import com.hotpath.episode22.PaymentDomain.RailEvaluationRequest;
import com.hotpath.episode22.PaymentDomain.RailEvaluationResult;
import com.hotpath.episode22.PaymentDomain.RailVerdict;
import com.hotpath.episode22.PaymentDomain.ReasonCode;
import com.hotpath.episode22.PaymentDomain.RegionCode;
import com.hotpath.episode22.PaymentDomain.WorkloadBuildConfig;
import com.hotpath.episode22.PaymentOrchestratorEngine.CompactTaggedSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.FlagSoupSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.FlyweightGofSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.GatewayCheckResult;
import com.hotpath.episode22.PaymentOrchestratorEngine.GatewayIdempotencyIndex;
import com.hotpath.episode22.PaymentOrchestratorEngine.LiveGatewayRunConfig;
import com.hotpath.episode22.PaymentOrchestratorEngine.OrchestratorRunResult;
import com.hotpath.episode22.PaymentOrchestratorEngine.SealedRecordSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.StatefulGofSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.WaveExecutionConfig;
import com.hotpath.episode22.PaymentRailStrategy.OpenRegistry;
import com.hotpath.episode22.PaymentState.Authorized;
import com.hotpath.episode22.PaymentState.Canceled;
import com.hotpath.episode22.PaymentState.Captured;
import com.hotpath.episode22.PaymentState.Created;
import com.hotpath.episode22.PaymentState.Declined;
import com.hotpath.episode22.PaymentState.TransitionCommand;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.Test;

/**
 * JUnit 5 correctness &amp; cross-language golden parity suite for Episode 22 ({@code
 * PaymentOrchestrator} — Strategy plugins vs. closed state machines).
 */
public class JavaPaymentOrchestratorTest {

  private static final int PARITY_TEST_INTENTS = 65_536;
  private static final int PARITY_TEST_SLICES = 64;
  private static final int PARITY_TEST_THREADS = 4;
  private static final long PARITY_TEST_SEED = 0x22BEEF001L;
  private static final int HEX_RADIX = 16;
  private static final String EXPECTED_64K_AUDIT_HEX = "56aceaaef95096b5";

  private static void populateEu3dsConfirmCommand(TransitionCommand cmd) {
    cmd.intentId = 5001L;
    cmd.merchantId = 2L;
    cmd.riskScore = 450;
    cmd.issuerRegion = RegionCode.EU_PSD2;
    cmd.eventType = PaymentEventType.CONFIRM_PAYMENT;
    cmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 15L;
    cmd.eventAmountCents = 45_000;
    cmd.externalRefId = 8801L;
    cmd.railId = PaymentRailId.CARD_3DS;
  }

  @Test
  void euPsd2CardTriggers3dsWhileWalletBypasses() {
    OpenRegistry registry = OpenRegistry.createProductionRegistry();
    MerchantPolicy euPolicy = new MerchantPolicy(42L, 5_000, 20, 800, RegionCode.EU_PSD2, false);
    RailEvaluationRequest req =
        new RailEvaluationRequest(
            1001L,
            42L,
            PaymentDomain.BASE_EPOCH_SECONDS + 100L,
            15_000,
            450,
            PaymentDomain.INITIAL_CONFIRMATION_ATTEMPT,
            RegionCode.EU_PSD2,
            euPolicy);

    RailEvaluationResult card = registry.get(PaymentRailId.CARD_3DS).evaluate(req);
    assertThat(card.verdict()).isEqualTo(RailVerdict.REQUIRE_CUSTOMER_ACTION);
    assertThat(card.feeCents()).isPositive();

    RailEvaluationResult wallet = registry.get(PaymentRailId.DIGITAL_WALLET).evaluate(req);
    assertThat(wallet.verdict()).isEqualTo(RailVerdict.APPROVE_IMMEDIATE);
    assertThat(wallet.feeCents()).isLessThan(card.feeCents());
  }

  @Test
  void autoCaptureMerchantsTransitionStraightToCaptured() {
    OpenRegistry registry = OpenRegistry.createProductionRegistry();
    MerchantPolicyCatalog catalog = PaymentDomain.buildMerchantPolicyCatalog();
    MerchantPolicy autoPolicy = catalog.findOrFallback(3L);
    MerchantPolicy manualPolicy = catalog.findOrFallback(1L);
    assertThat(autoPolicy.autoCapture()).isTrue();
    assertThat(manualPolicy.autoCapture()).isFalse();

    PaymentState initial = new Created(PaymentDomain.BASE_EPOCH_SECONDS, 8_000);
    LedgerSummaryAccumulator autoLedger = new LedgerSummaryAccumulator();
    TransitionCommand autoCmd = new TransitionCommand();
    autoCmd.intentId = 7001L;
    autoCmd.merchantId = 3L;
    autoCmd.eventType = PaymentEventType.CONFIRM_PAYMENT;
    autoCmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 10L;
    autoCmd.eventAmountCents = 8_000;
    autoCmd.externalRefId = 9001L;
    autoCmd.railId = PaymentRailId.DIGITAL_WALLET;
    autoCmd.autoCapture = autoPolicy.autoCapture();
    autoCmd.railResult =
        registry
            .get(PaymentRailId.DIGITAL_WALLET)
            .evaluate(
                new RailEvaluationRequest(
                    7001L,
                    3L,
                    autoCmd.eventEpochS,
                    8_000,
                    120,
                    PaymentDomain.INITIAL_CONFIRMATION_ATTEMPT,
                    RegionCode.US,
                    autoPolicy));

    PaymentState autoNext = PaymentState.applyTransition(initial, autoCmd, autoLedger);
    assertThat(autoNext).isInstanceOf(Captured.class);
    assertThat(autoLedger.totalAuthorizedCents).isEqualTo(8_000L);
    assertThat(autoLedger.totalCapturedCents).isEqualTo(8_000L);
    assertThat(autoLedger.totalFeeCents).isPositive();

    LedgerSummaryAccumulator manualLedger = new LedgerSummaryAccumulator();
    TransitionCommand manualCmd = new TransitionCommand();
    manualCmd.intentId = 7002L;
    manualCmd.merchantId = 1L;
    manualCmd.eventType = PaymentEventType.CONFIRM_PAYMENT;
    manualCmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 10L;
    manualCmd.eventAmountCents = 8_000;
    manualCmd.externalRefId = 9002L;
    manualCmd.railId = PaymentRailId.DIGITAL_WALLET;
    manualCmd.autoCapture = manualPolicy.autoCapture();
    manualCmd.railResult =
        registry
            .get(PaymentRailId.DIGITAL_WALLET)
            .evaluate(
                new RailEvaluationRequest(
                    7002L,
                    1L,
                    manualCmd.eventEpochS,
                    8_000,
                    120,
                    PaymentDomain.INITIAL_CONFIRMATION_ATTEMPT,
                    RegionCode.US,
                    manualPolicy));
    PaymentState manualNext = PaymentState.applyTransition(initial, manualCmd, manualLedger);
    assertThat(manualNext).isInstanceOf(Authorized.class);
    assertThat(manualLedger.totalCapturedCents).isZero();
  }

  @Test
  void flatRecordsRetainStaleFieldsAcrossTransitions() {
    OpenRegistry registry = OpenRegistry.createProductionRegistry();
    MerchantPolicyCatalog catalog = PaymentDomain.buildMerchantPolicyCatalog();
    FlagSoupRecord flagRec = new FlagSoupRecord();
    flagRec.resetToCreated(5001L, PaymentDomain.BASE_EPOCH_SECONDS, 45_000);
    FlyweightPaymentContext flyCtx = new FlyweightPaymentContext();
    flyCtx.resetToCreated(5001L, PaymentDomain.BASE_EPOCH_SECONDS, 45_000);
    PaymentState sealedState = new Created(PaymentDomain.BASE_EPOCH_SECONDS, 45_000);

    OpenTransitionContext flagCtx =
        new OpenTransitionContext(catalog, registry, new LedgerSummaryAccumulator());
    populateEu3dsConfirmCommand(flagCtx.cmd);

    ClassicGofStates.applyFlagSoupEvent(flagRec, flagCtx);
    assertThat(flagRec.requiresAction).isTrue();
    assertThat(flagRec.challengeId).isNotZero();

    OpenTransitionContext flyOpenCtx =
        new OpenTransitionContext(catalog, registry, new LedgerSummaryAccumulator());
    populateEu3dsConfirmCommand(flyOpenCtx.cmd);
    flyCtx.currentState.handleEvent(flyCtx, flyOpenCtx);
    assertThat(flyCtx.currentState.tag()).isEqualTo(PaymentStateTag.REQUIRES_CUSTOMER_ACTION);

    flagCtx.cmd.eventType = PaymentEventType.COMPLETE_CUSTOMER_ACTION;
    flagCtx.cmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 2_000L;
    flagCtx.cmd.providerApproved = false;
    ClassicGofStates.applyFlagSoupEvent(flagRec, flagCtx);
    assertThat(flagRec.isDeclined).isTrue();
    assertThat(flagRec.challengeId).isNotZero();

    flyOpenCtx.cmd.eventType = PaymentEventType.COMPLETE_CUSTOMER_ACTION;
    flyOpenCtx.cmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 2_000L;
    flyOpenCtx.cmd.providerApproved = false;
    flyCtx.currentState.handleEvent(flyCtx, flyOpenCtx);
    assertThat(flyCtx.currentState.tag()).isEqualTo(PaymentStateTag.DECLINED);
    assertThat(flyCtx.challengeId).isNotZero();

    LedgerSummaryAccumulator sealedLedger = new LedgerSummaryAccumulator();
    TransitionCommand sealedCmd = new TransitionCommand();
    sealedCmd.intentId = 5001L;
    sealedCmd.merchantId = 2L;
    sealedCmd.eventType = PaymentEventType.CONFIRM_PAYMENT;
    sealedCmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 15L;
    sealedCmd.railId = PaymentRailId.CARD_3DS;
    sealedCmd.railResult =
        registry
            .get(PaymentRailId.CARD_3DS)
            .evaluate(
                new RailEvaluationRequest(
                    5001L,
                    2L,
                    sealedCmd.eventEpochS,
                    45_000,
                    450,
                    PaymentDomain.INITIAL_CONFIRMATION_ATTEMPT,
                    RegionCode.EU_PSD2,
                    catalog.findOrFallback(2L)));
    sealedState = PaymentState.applyTransition(sealedState, sealedCmd, sealedLedger);
    sealedCmd.eventType = PaymentEventType.COMPLETE_CUSTOMER_ACTION;
    sealedCmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 2_000L;
    sealedCmd.providerApproved = false;
    sealedCmd.railResult = null;
    sealedState = PaymentState.applyTransition(sealedState, sealedCmd, sealedLedger);
    assertThat(sealedState).isInstanceOf(Declined.class);
  }

  @Test
  void closedStateMachineRejectsIllegalTransitions() {
    OpenRegistry registry = OpenRegistry.createProductionRegistry();
    MerchantPolicyCatalog catalog = PaymentDomain.buildMerchantPolicyCatalog();
    LedgerSummaryAccumulator ledger = new LedgerSummaryAccumulator();
    TransitionCommand cmd = new TransitionCommand();

    PaymentState state = new Created(PaymentDomain.BASE_EPOCH_SECONDS, 12_500);

    cmd.eventType = PaymentEventType.CAPTURE_FUNDS;
    cmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 10L;
    cmd.eventAmountCents = 12_500;
    cmd.externalRefId = 55L;
    cmd.railId = PaymentRailId.DIGITAL_WALLET;
    cmd.reason = ReasonCode.NONE;
    cmd.railResult = null;
    PaymentState afterIllegalCap = PaymentState.applyTransition(state, cmd, ledger);
    assertThat(afterIllegalCap).isInstanceOf(Created.class);
    assertThat(ledger.rejectedIllegalTransitions).isEqualTo(1L);

    MerchantPolicy policy = catalog.findOrFallback(1L);
    RailEvaluationRequest req =
        new RailEvaluationRequest(
            99L,
            1L,
            PaymentDomain.BASE_EPOCH_SECONDS + 20L,
            12_500,
            100,
            PaymentDomain.INITIAL_CONFIRMATION_ATTEMPT,
            RegionCode.US,
            policy);
    cmd.eventType = PaymentEventType.CONFIRM_PAYMENT;
    cmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 20L;
    cmd.autoCapture = policy.autoCapture();
    cmd.railResult = registry.get(PaymentRailId.DIGITAL_WALLET).evaluate(req);
    state = PaymentState.applyTransition(state, cmd, ledger);
    assertThat(state).isInstanceOf(Authorized.class);

    cmd.eventType = PaymentEventType.CANCEL_INTENT;
    cmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 30L;
    cmd.reason = ReasonCode.CUSTOMER_ABANDONED;
    cmd.railResult = null;
    state = PaymentState.applyTransition(state, cmd, ledger);
    assertThat(state).isInstanceOf(Canceled.class);

    cmd.eventType = PaymentEventType.CAPTURE_FUNDS;
    cmd.eventEpochS = PaymentDomain.BASE_EPOCH_SECONDS + 35L;
    cmd.externalRefId = 777L;
    PaymentState afterLateCap = PaymentState.applyTransition(state, cmd, ledger);
    assertThat(afterLateCap).isInstanceOf(Canceled.class);
    assertThat(ledger.totalCapturedCents).isZero();
    assertThat(ledger.rejectedIllegalTransitions).isEqualTo(2L);
  }

  @Test
  void allEightJavaArchitecturesMatchCpp20BitForBit() {
    MerchantPolicyCatalog catalog = PaymentDomain.buildMerchantPolicyCatalog();
    OpenRegistry registry = OpenRegistry.createProductionRegistry();
    PaymentWorkload workload =
        PaymentDomain.buildPaymentWorkload(
            new WorkloadBuildConfig(PARITY_TEST_INTENTS, PARITY_TEST_SLICES, PARITY_TEST_SEED));
    GatewayIdempotencyIndex idem = new GatewayIdempotencyIndex(workload);

    ExecutorService executor = Executors.newFixedThreadPool(PARITY_TEST_THREADS);
    try {
      WaveExecutionConfig waveCfg =
          new WaveExecutionConfig(workload, catalog, registry, executor, PARITY_TEST_THREADS);

      OrchestratorRunResult s1 =
          PaymentOrchestratorEngine.executeFlagSoup(waveCfg, new FlagSoupSessionPool(workload));
      OrchestratorRunResult s2a =
          PaymentOrchestratorEngine.executeStatefulGof(
              waveCfg, new StatefulGofSessionPool(workload));
      OrchestratorRunResult s2b =
          PaymentOrchestratorEngine.executeFlyweightGof(
              waveCfg, new FlyweightGofSessionPool(workload));
      OrchestratorRunResult s3a =
          PaymentOrchestratorEngine.executeSealedRecordOpenStrategy(
              waveCfg, new SealedRecordSessionPool(workload));
      OrchestratorRunResult s3b =
          PaymentOrchestratorEngine.executeCompactTaggedOpenStrategy(
              waveCfg, new CompactTaggedSessionPool(workload));
      OrchestratorRunResult s4a =
          PaymentOrchestratorEngine.executeClosedSealedStrategy(
              waveCfg, new SealedRecordSessionPool(workload));
      OrchestratorRunResult s4b =
          PaymentOrchestratorEngine.executeBatchedOpenStrategySealed(
              waveCfg, new SealedRecordSessionPool(workload, true));
      OrchestratorRunResult s4c =
          PaymentOrchestratorEngine.executeBatchedOpenStrategyCompact(
              waveCfg, new CompactTaggedSessionPool(workload, true));

      PaymentLedgerSummary ref = s3a.summary();
      assertThat(ref.totalAuthorizedCents()).isPositive();
      assertThat(ref.totalCapturedCents()).isPositive();
      assertThat(ref.totalSettledNetCents()).isPositive();
      assertThat(ref.totalFeeCents()).isPositive();
      assertThat(ref.totalRefundedCents()).isPositive();
      assertThat(ref.rejectedIllegalTransitions()).isPositive();

      long totalIntents = 0L;
      for (long c : ref.finalStateCounts()) {
        totalIntents += c;
      }
      assertThat(totalIntents).isEqualTo(PARITY_TEST_INTENTS);

      assertThat(s1.summary()).isEqualTo(ref);
      assertThat(s2a.summary()).isEqualTo(ref);
      assertThat(s2b.summary()).isEqualTo(ref);
      assertThat(s3b.summary()).isEqualTo(ref);
      assertThat(s4a.summary()).isEqualTo(ref);
      assertThat(s4b.summary()).isEqualTo(ref);
      assertThat(s4c.summary()).isEqualTo(ref);
      assertThat(Long.toUnsignedString(ref.stateAuditChecksum(), HEX_RADIX))
          .isEqualTo(EXPECTED_64K_AUDIT_HEX);

      GatewayCheckResult openGw =
          PaymentOrchestratorEngine.executeLiveGatewayCheck(
              new LiveGatewayRunConfig(
                  workload, catalog, registry, idem, true, executor, PARITY_TEST_THREADS));
      GatewayCheckResult closedGw =
          PaymentOrchestratorEngine.executeLiveGatewayCheck(
              new LiveGatewayRunConfig(
                  workload, catalog, registry, idem, false, executor, PARITY_TEST_THREADS));
      assertThat(openGw.processedRequests()).isEqualTo(closedGw.processedRequests());
      assertThat(openGw.idempotentReplays()).isEqualTo(closedGw.idempotentReplays());
      assertThat(openGw.totalFeeCents()).isEqualTo(closedGw.totalFeeCents());
    } finally {
      executor.shutdownNow();
    }
  }
}
