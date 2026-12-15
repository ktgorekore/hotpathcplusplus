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

import static com.hotpath.episode22.PaymentDomain.AUDIT_SHIFT_ACTION_ATTEMPT;
import static com.hotpath.episode22.PaymentDomain.AUDIT_SHIFT_AMOUNT;
import static com.hotpath.episode22.PaymentDomain.AUDIT_SHIFT_ATTEMPT;
import static com.hotpath.episode22.PaymentDomain.AUDIT_SHIFT_FEE;
import static com.hotpath.episode22.PaymentDomain.AUDIT_SHIFT_REASON;
import static com.hotpath.episode22.PaymentDomain.AUDIT_SHIFT_SETTLE_DAYS;
import static com.hotpath.episode22.PaymentDomain.AUTHORIZATION_HOLD_SECONDS;
import static com.hotpath.episode22.PaymentDomain.CUSTOMER_CHALLENGE_TTL_SECONDS;
import static com.hotpath.episode22.PaymentDomain.INITIAL_CONFIRMATION_ATTEMPT;
import static com.hotpath.episode22.PaymentDomain.MAX_CONFIRMATION_ATTEMPTS;

import com.hotpath.episode22.PaymentDomain.LedgerSummaryAccumulator;
import com.hotpath.episode22.PaymentDomain.MerchantPolicy;
import com.hotpath.episode22.PaymentDomain.MerchantPolicyCatalog;
import com.hotpath.episode22.PaymentDomain.PaymentEventType;
import com.hotpath.episode22.PaymentDomain.PaymentRailId;
import com.hotpath.episode22.PaymentDomain.PaymentStateTag;
import com.hotpath.episode22.PaymentDomain.RailEvaluationRequest;
import com.hotpath.episode22.PaymentDomain.RailEvaluationResult;
import com.hotpath.episode22.PaymentDomain.ReasonCode;
import com.hotpath.episode22.PaymentRailStrategy.OpenRegistry;
import com.hotpath.episode22.PaymentState.TransitionCommand;

/**
 * Stage 1 Boolean-Flag baseline plus both honest Stage 2 Classic GoF State designs in Java 25 LTS:
 *
 * <ul>
 *   <li>Stage 2A ({@link StatefulGofState}): open OOP interface with stateful concrete state
 *       classes allocating successor instances on transitions (single {@code handleEvent} virtual
 *       call per event, mirroring Resilience4j {@code CircuitBreakerState}).
 *   <li>Stage 2B ({@link FlyweightGofState}): stateless singleton state instances operating on a
 *       shared mutable {@link FlyweightPaymentContext} holding all nine states' fields
 *       simultaneously.
 * </ul>
 */
public final class ClassicGofStates {

  private ClassicGofStates() {}

  /**
   * Reusable per-slice context bundling event command, catalog, open strategy registry & ledger.
   */
  public static final class OpenTransitionContext {
    public final TransitionCommand cmd = new TransitionCommand();
    public final MerchantPolicyCatalog catalog;
    public final OpenRegistry registry;
    public final LedgerSummaryAccumulator ledger;

    public OpenTransitionContext(
        MerchantPolicyCatalog catalog, OpenRegistry registry, LedgerSummaryAccumulator ledger) {
      this.catalog = catalog;
      this.registry = registry;
      this.ledger = ledger;
    }

    public void evaluateOpenStrategy(int expectedAmountCents, int nextAttempt) {
      MerchantPolicy policy = catalog.findOrFallback(cmd.merchantId);
      cmd.autoCapture = policy.autoCapture();
      cmd.nextAttempt = nextAttempt;
      RailEvaluationRequest req =
          new RailEvaluationRequest(
              cmd.intentId,
              cmd.merchantId,
              cmd.eventEpochS,
              expectedAmountCents,
              cmd.riskScore,
              nextAttempt,
              cmd.issuerRegion,
              policy);
      cmd.railResult = registry.get(cmd.railId).evaluate(req);
    }
  }

  // ===========================================================================
  // Stage 1: Boolean-Flag Record + Monolithic Rail Switch
  // ===========================================================================

  public static final class FlagSoupRecord {
    public long intentId;
    public long createdEpochS;
    public long challengeId;
    public long challengeDeadlineEpochS;
    public long providerRefId;
    public long submittedEpochS;
    public long authCode;
    public long authExpiresEpochS;
    public long captureId;
    public long capturedEpochS;
    public long settlementBatchId;
    public long settledEpochS;
    public long refundId;
    public long refundedEpochS;
    public long terminatedEpochS;
    public int expectedAmountCents;
    public int activeAmountCents;
    public int feeCents;
    public int netPayoutCents;
    public int refundedCents;
    public int settlementDays;
    public int attemptCount;
    public PaymentRailId railId = PaymentRailId.CARD_3DS;
    public ReasonCode reason = ReasonCode.NONE;

    // 8 operational boolean flags -> 2^8 = 256 combinations (247 illegal combinations).
    public boolean requiresAction;
    public boolean isAuthorizing;
    public boolean isAuthorized;
    public boolean isCaptured;
    public boolean isSettled;
    public boolean isRefunded;
    public boolean isCanceled;
    public boolean isDeclined;

    public void resetToCreated(long id, long createdEpoch, int expectedAmount) {
      this.intentId = id;
      this.createdEpochS = createdEpoch;
      this.challengeId = 0L;
      this.challengeDeadlineEpochS = 0L;
      this.providerRefId = 0L;
      this.submittedEpochS = 0L;
      this.authCode = 0L;
      this.authExpiresEpochS = 0L;
      this.captureId = 0L;
      this.capturedEpochS = 0L;
      this.settlementBatchId = 0L;
      this.settledEpochS = 0L;
      this.refundId = 0L;
      this.refundedEpochS = 0L;
      this.terminatedEpochS = 0L;
      this.expectedAmountCents = expectedAmount;
      this.activeAmountCents = 0;
      this.feeCents = 0;
      this.netPayoutCents = 0;
      this.refundedCents = 0;
      this.settlementDays = 0;
      this.attemptCount = 0;
      this.railId = PaymentRailId.CARD_3DS;
      this.reason = ReasonCode.NONE;
      clearFlags();
    }

    public void clearFlags() {
      requiresAction = false;
      isAuthorizing = false;
      isAuthorized = false;
      isCaptured = false;
      isSettled = false;
      isRefunded = false;
      isCanceled = false;
      isDeclined = false;
    }

    public PaymentStateTag classifyState() {
      if (isRefunded) return PaymentStateTag.REFUNDED;
      if (isCanceled) return PaymentStateTag.CANCELED;
      if (isSettled) return PaymentStateTag.SETTLED;
      if (isCaptured) return PaymentStateTag.CAPTURED;
      if (isAuthorized) return PaymentStateTag.AUTHORIZED;
      if (isAuthorizing) return PaymentStateTag.AUTHORIZING;
      if (requiresAction) return PaymentStateTag.REQUIRES_CUSTOMER_ACTION;
      if (isDeclined) return PaymentStateTag.DECLINED;
      return PaymentStateTag.CREATED;
    }

    public long auditFingerprint() {
      if (isRefunded) {
        return refundId
            ^ refundedEpochS
            ^ Integer.toUnsignedLong(refundedCents)
            ^ (((long) reason.ordinal()) << AUDIT_SHIFT_REASON);
      }
      if (isCanceled) {
        return terminatedEpochS ^ (((long) reason.ordinal()) << AUDIT_SHIFT_REASON);
      }
      if (isSettled) {
        return settlementBatchId
            ^ settledEpochS
            ^ Integer.toUnsignedLong(netPayoutCents)
            ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
            ^ railId.ordinal();
      }
      if (isCaptured) {
        return authCode
            ^ captureId
            ^ capturedEpochS
            ^ Integer.toUnsignedLong(activeAmountCents)
            ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
            ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
            ^ railId.ordinal();
      }
      if (isAuthorized) {
        return authCode
            ^ authExpiresEpochS
            ^ Integer.toUnsignedLong(activeAmountCents)
            ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
            ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
            ^ railId.ordinal();
      }
      if (isAuthorizing) {
        return providerRefId
            ^ submittedEpochS
            ^ Integer.toUnsignedLong(activeAmountCents)
            ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
            ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
            ^ (((long) attemptCount) << AUDIT_SHIFT_ACTION_ATTEMPT)
            ^ railId.ordinal();
      }
      if (requiresAction) {
        return challengeId
            ^ challengeDeadlineEpochS
            ^ Integer.toUnsignedLong(activeAmountCents)
            ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
            ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
            ^ (((long) attemptCount) << AUDIT_SHIFT_ACTION_ATTEMPT)
            ^ railId.ordinal();
      }
      if (isDeclined) {
        return terminatedEpochS
            ^ Integer.toUnsignedLong(expectedAmountCents)
            ^ (((long) reason.ordinal()) << AUDIT_SHIFT_REASON)
            ^ (((long) attemptCount) << AUDIT_SHIFT_ATTEMPT);
      }
      return createdEpochS ^ (Integer.toUnsignedLong(expectedAmountCents) << AUDIT_SHIFT_AMOUNT);
    }
  }

  public static void applyFlagSoupEvent(FlagSoupRecord rec, OpenTransitionContext ctx) {
    TransitionCommand cmd = ctx.cmd;
    LedgerSummaryAccumulator ledger = ctx.ledger;
    boolean inCreated =
        !rec.requiresAction
            && !rec.isAuthorizing
            && !rec.isAuthorized
            && !rec.isCaptured
            && !rec.isSettled
            && !rec.isRefunded
            && !rec.isCanceled
            && !rec.isDeclined;

    if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT) {
      boolean canRetry =
          rec.isDeclined
              && !rec.isCanceled
              && !rec.isRefunded
              && rec.attemptCount < MAX_CONFIRMATION_ATTEMPTS;
      if (!inCreated && !canRetry) {
        ledger.rejectedIllegalTransitions++;
        return;
      }
      int nextAttempt = inCreated ? INITIAL_CONFIRMATION_ATTEMPT : rec.attemptCount + 1;
      MerchantPolicy policy = ctx.catalog.findOrFallback(cmd.merchantId);
      RailEvaluationRequest req =
          new RailEvaluationRequest(
              rec.intentId,
              cmd.merchantId,
              cmd.eventEpochS,
              rec.expectedAmountCents,
              cmd.riskScore,
              nextAttempt,
              cmd.issuerRegion,
              policy);
      RailEvaluationResult rail = PaymentDomain.evaluateMonolithicRailSwitch(cmd.railId, req);
      rec.clearFlags();
      rec.attemptCount = nextAttempt;
      rec.railId = cmd.railId;
      rec.activeAmountCents = rec.expectedAmountCents;
      rec.feeCents = rail.feeCents();
      rec.settlementDays = rail.settlementDays();
      switch (rail.verdict()) {
        case APPROVE_IMMEDIATE -> {
          rec.authCode = rail.referenceToken();
          ledger.totalAuthorizedCents += rec.expectedAmountCents;
          if (policy.autoCapture()) {
            rec.isCaptured = true;
            rec.captureId = cmd.externalRefId;
            rec.capturedEpochS = cmd.eventEpochS;
            ledger.totalCapturedCents += rec.expectedAmountCents;
            ledger.totalFeeCents += rail.feeCents();
          } else {
            rec.isAuthorized = true;
            rec.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
          }
        }
        case REQUIRE_CUSTOMER_ACTION -> {
          rec.requiresAction = true;
          rec.challengeId = rail.referenceToken();
          rec.challengeDeadlineEpochS = cmd.eventEpochS + CUSTOMER_CHALLENGE_TTL_SECONDS;
        }
        case PENDING_ASYNC_BANK -> {
          rec.isAuthorizing = true;
          rec.providerRefId = rail.referenceToken();
          rec.submittedEpochS = cmd.eventEpochS;
        }
        case DECLINE -> {
          rec.isDeclined = true;
          rec.terminatedEpochS = cmd.eventEpochS;
          rec.reason = rail.declineReason();
        }
      }
      return;
    }

    if (cmd.eventType == PaymentEventType.COMPLETE_CUSTOMER_ACTION) {
      if (!rec.requiresAction
          || rec.isCanceled
          || rec.isAuthorized
          || rec.isCaptured
          || rec.isRefunded) {
        ledger.rejectedIllegalTransitions++;
        return;
      }
      rec.clearFlags();
      if (cmd.providerApproved && cmd.eventEpochS <= rec.challengeDeadlineEpochS) {
        rec.isAuthorized = true;
        rec.authCode = cmd.externalRefId;
        rec.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
        ledger.totalAuthorizedCents += rec.activeAmountCents;
      } else {
        // Note: challengeId lingers non-zero on rec (stale cross-state field hazard).
        rec.isDeclined = true;
        rec.terminatedEpochS = cmd.eventEpochS;
        rec.reason = ReasonCode.CHALLENGE_FAILED_OR_EXPIRED;
      }
      return;
    }

    if (cmd.eventType == PaymentEventType.PROVIDER_AUTH_WEBHOOK) {
      if (!rec.isAuthorizing
          || rec.isCanceled
          || rec.isAuthorized
          || rec.isCaptured
          || rec.isRefunded) {
        ledger.rejectedIllegalTransitions++;
        return;
      }
      rec.clearFlags();
      if (cmd.providerApproved) {
        rec.isAuthorized = true;
        rec.authCode = cmd.externalRefId;
        rec.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
        ledger.totalAuthorizedCents += rec.activeAmountCents;
      } else {
        rec.isDeclined = true;
        rec.terminatedEpochS = cmd.eventEpochS;
        rec.reason = ReasonCode.BANK_REJECTED_MANDATE;
      }
      return;
    }

    if (cmd.eventType == PaymentEventType.CAPTURE_FUNDS) {
      if (!rec.isAuthorized
          || rec.isCaptured
          || rec.isCanceled
          || rec.isRefunded
          || rec.isSettled) {
        ledger.rejectedIllegalTransitions++;
        return;
      }
      rec.clearFlags();
      if (cmd.eventEpochS <= rec.authExpiresEpochS) {
        int captureCents =
            (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= rec.activeAmountCents)
                ? cmd.eventAmountCents
                : rec.activeAmountCents;
        int effectiveFee = Math.min(rec.feeCents, captureCents);
        rec.isCaptured = true;
        rec.captureId = cmd.externalRefId;
        rec.capturedEpochS = cmd.eventEpochS;
        rec.activeAmountCents = captureCents;
        rec.feeCents = effectiveFee;
        ledger.totalCapturedCents += captureCents;
        ledger.totalFeeCents += effectiveFee;
      } else {
        rec.isCanceled = true;
        rec.terminatedEpochS = cmd.eventEpochS;
        rec.reason = ReasonCode.CUSTOMER_ABANDONED;
      }
      return;
    }

    if (cmd.eventType == PaymentEventType.SETTLE_BATCH) {
      if (!rec.isCaptured || rec.isSettled || rec.isRefunded || rec.isCanceled) {
        ledger.rejectedIllegalTransitions++;
        return;
      }
      rec.clearFlags();
      int netPayout = rec.activeAmountCents - rec.feeCents;
      rec.isSettled = true;
      rec.settlementBatchId = cmd.externalRefId;
      rec.settledEpochS = cmd.eventEpochS;
      rec.netPayoutCents = netPayout;
      ledger.totalSettledNetCents += netPayout;
      return;
    }

    if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
      if ((!rec.isCaptured && !rec.isSettled) || rec.isRefunded || rec.isCanceled) {
        ledger.rejectedIllegalTransitions++;
        return;
      }
      int gross = rec.isSettled ? (rec.netPayoutCents + rec.feeCents) : rec.activeAmountCents;
      int refundCents =
          (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= gross)
              ? cmd.eventAmountCents
              : gross;
      rec.clearFlags();
      rec.isRefunded = true;
      rec.refundId = cmd.externalRefId;
      rec.refundedEpochS = cmd.eventEpochS;
      rec.refundedCents = refundCents;
      rec.reason = cmd.reason;
      ledger.totalRefundedCents += refundCents;
      return;
    }

    if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
      if (rec.isCaptured || rec.isSettled || rec.isRefunded || rec.isCanceled) {
        ledger.rejectedIllegalTransitions++;
        return;
      }
      rec.clearFlags();
      rec.isCanceled = true;
      rec.terminatedEpochS = cmd.eventEpochS;
      rec.reason = cmd.reason;
      return;
    }

    ledger.rejectedIllegalTransitions++;
  }

  // ===========================================================================
  // Stage 2A: Open Stateful GoF Payment States (Single Virtual Call Per Event)
  // ===========================================================================

  public interface StatefulGofState {
    PaymentStateTag tag();

    long auditFingerprint();

    StatefulGofState handleEvent(OpenTransitionContext ctx);
  }

  private static StatefulGofState buildStatefulConfirm(int amountCents, OpenTransitionContext ctx) {
    TransitionCommand cmd = ctx.cmd;
    LedgerSummaryAccumulator ledger = ctx.ledger;
    RailEvaluationResult res = cmd.railResult;
    return switch (res.verdict()) {
      case APPROVE_IMMEDIATE -> {
        ledger.totalAuthorizedCents += amountCents;
        if (cmd.autoCapture) {
          ledger.totalCapturedCents += amountCents;
          ledger.totalFeeCents += res.feeCents();
          yield new StatefulCaptured(cmd, amountCents);
        }
        yield new StatefulAuthorized(cmd, amountCents);
      }
      case REQUIRE_CUSTOMER_ACTION -> new StatefulRequiresAction(cmd, amountCents);
      case PENDING_ASYNC_BANK -> new StatefulAuthorizing(cmd, amountCents);
      case DECLINE -> new StatefulDeclined(cmd, amountCents, res.declineReason());
    };
  }

  public static final class StatefulCreated implements StatefulGofState {
    private final long createdEpochS;
    private final int expectedAmountCents;

    public StatefulCreated(PaymentState.Created data) {
      this.createdEpochS = data.createdEpochS();
      this.expectedAmountCents = data.expectedAmountCents();
    }

    public StatefulCreated(long createdEpochS, int expectedAmountCents) {
      this.createdEpochS = createdEpochS;
      this.expectedAmountCents = expectedAmountCents;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.CREATED;
    }

    @Override
    public long auditFingerprint() {
      return createdEpochS ^ (Integer.toUnsignedLong(expectedAmountCents) << AUDIT_SHIFT_AMOUNT);
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT) {
        ctx.evaluateOpenStrategy(expectedAmountCents, INITIAL_CONFIRMATION_ATTEMPT);
        return buildStatefulConfirm(expectedAmountCents, ctx);
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        return new StatefulCanceled(cmd.eventEpochS, cmd.reason);
      }
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulRequiresAction implements StatefulGofState {
    final long challengeId;
    final long deadlineEpochS;
    final int amountCents;
    final int feeCents;
    final int settlementDays;
    final int attemptCount;
    final PaymentRailId railId;

    public StatefulRequiresAction(PaymentState.RequiresCustomerAction data) {
      this.challengeId = data.challengeId();
      this.deadlineEpochS = data.challengeDeadlineEpochS();
      this.amountCents = data.amountCents();
      this.feeCents = data.feeCents();
      this.settlementDays = data.settlementDays();
      this.attemptCount = data.attemptCount();
      this.railId = data.railId();
    }

    private StatefulRequiresAction(TransitionCommand cmd, int amountCents) {
      RailEvaluationResult res = cmd.railResult;
      this.challengeId = res.referenceToken();
      this.deadlineEpochS = cmd.eventEpochS + CUSTOMER_CHALLENGE_TTL_SECONDS;
      this.amountCents = amountCents;
      this.feeCents = res.feeCents();
      this.settlementDays = res.settlementDays();
      this.attemptCount = cmd.nextAttempt;
      this.railId = cmd.railId;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.REQUIRES_CUSTOMER_ACTION;
    }

    @Override
    public long auditFingerprint() {
      return challengeId
          ^ deadlineEpochS
          ^ Integer.toUnsignedLong(amountCents)
          ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ (((long) attemptCount) << AUDIT_SHIFT_ACTION_ATTEMPT)
          ^ railId.ordinal();
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.COMPLETE_CUSTOMER_ACTION) {
        if (cmd.providerApproved && cmd.eventEpochS <= deadlineEpochS) {
          ctx.ledger.totalAuthorizedCents += amountCents;
          return new StatefulAuthorized(cmd, this);
        }
        cmd.nextAttempt = attemptCount;
        return new StatefulDeclined(cmd, amountCents, ReasonCode.CHALLENGE_FAILED_OR_EXPIRED);
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        return new StatefulCanceled(cmd.eventEpochS, cmd.reason);
      }
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulAuthorizing implements StatefulGofState {
    final long providerRefId;
    final long submittedEpochS;
    final int amountCents;
    final int feeCents;
    final int settlementDays;
    final int attemptCount;
    final PaymentRailId railId;

    public StatefulAuthorizing(PaymentState.Authorizing data) {
      this.providerRefId = data.providerRefId();
      this.submittedEpochS = data.submittedEpochS();
      this.amountCents = data.amountCents();
      this.feeCents = data.feeCents();
      this.settlementDays = data.settlementDays();
      this.attemptCount = data.attemptCount();
      this.railId = data.railId();
    }

    private StatefulAuthorizing(TransitionCommand cmd, int amountCents) {
      RailEvaluationResult res = cmd.railResult;
      this.providerRefId = res.referenceToken();
      this.submittedEpochS = cmd.eventEpochS;
      this.amountCents = amountCents;
      this.feeCents = res.feeCents();
      this.settlementDays = res.settlementDays();
      this.attemptCount = cmd.nextAttempt;
      this.railId = cmd.railId;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.AUTHORIZING;
    }

    @Override
    public long auditFingerprint() {
      return providerRefId
          ^ submittedEpochS
          ^ Integer.toUnsignedLong(amountCents)
          ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ (((long) attemptCount) << AUDIT_SHIFT_ACTION_ATTEMPT)
          ^ railId.ordinal();
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.PROVIDER_AUTH_WEBHOOK) {
        if (cmd.providerApproved) {
          ctx.ledger.totalAuthorizedCents += amountCents;
          return new StatefulAuthorized(cmd, this);
        }
        cmd.nextAttempt = attemptCount;
        return new StatefulDeclined(cmd, amountCents, ReasonCode.BANK_REJECTED_MANDATE);
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        return new StatefulCanceled(cmd.eventEpochS, cmd.reason);
      }
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulAuthorized implements StatefulGofState {
    final long authCode;
    final long authExpiresEpochS;
    final int authorizedCents;
    final int feeCents;
    final int settlementDays;
    final PaymentRailId railId;

    public StatefulAuthorized(PaymentState.Authorized data) {
      this.authCode = data.authCode();
      this.authExpiresEpochS = data.authExpiresEpochS();
      this.authorizedCents = data.authorizedCents();
      this.feeCents = data.feeCents();
      this.settlementDays = data.settlementDays();
      this.railId = data.railId();
    }

    private StatefulAuthorized(TransitionCommand cmd, int authorizedCents) {
      RailEvaluationResult res = cmd.railResult;
      this.authCode = res.referenceToken();
      this.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
      this.authorizedCents = authorizedCents;
      this.feeCents = res.feeCents();
      this.settlementDays = res.settlementDays();
      this.railId = cmd.railId;
    }

    private StatefulAuthorized(TransitionCommand cmd, StatefulRequiresAction prev) {
      this.authCode = cmd.externalRefId;
      this.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
      this.authorizedCents = prev.amountCents;
      this.feeCents = prev.feeCents;
      this.settlementDays = prev.settlementDays;
      this.railId = prev.railId;
    }

    private StatefulAuthorized(TransitionCommand cmd, StatefulAuthorizing prev) {
      this.authCode = cmd.externalRefId;
      this.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
      this.authorizedCents = prev.amountCents;
      this.feeCents = prev.feeCents;
      this.settlementDays = prev.settlementDays;
      this.railId = prev.railId;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.AUTHORIZED;
    }

    @Override
    public long auditFingerprint() {
      return authCode
          ^ authExpiresEpochS
          ^ Integer.toUnsignedLong(authorizedCents)
          ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ railId.ordinal();
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.CAPTURE_FUNDS) {
        if (cmd.eventEpochS <= authExpiresEpochS) {
          int captureCents =
              (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= authorizedCents)
                  ? cmd.eventAmountCents
                  : authorizedCents;
          int effectiveFee = Math.min(feeCents, captureCents);
          ctx.ledger.totalCapturedCents += captureCents;
          ctx.ledger.totalFeeCents += effectiveFee;
          return new StatefulCaptured(cmd, this, captureCents);
        }
        return new StatefulCanceled(cmd.eventEpochS, ReasonCode.CUSTOMER_ABANDONED);
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        return new StatefulCanceled(cmd.eventEpochS, cmd.reason);
      }
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulCaptured implements StatefulGofState {
    final long authCode;
    final long captureId;
    final long capturedEpochS;
    final int capturedCents;
    final int feeCents;
    final int settlementDays;
    final PaymentRailId railId;

    public StatefulCaptured(PaymentState.Captured data) {
      this.authCode = data.authCode();
      this.captureId = data.captureId();
      this.capturedEpochS = data.capturedEpochS();
      this.capturedCents = data.capturedCents();
      this.feeCents = data.feeCents();
      this.settlementDays = data.settlementDays();
      this.railId = data.railId();
    }

    private StatefulCaptured(TransitionCommand cmd, int capturedCents) {
      RailEvaluationResult res = cmd.railResult;
      this.authCode = res.referenceToken();
      this.captureId = cmd.externalRefId;
      this.capturedEpochS = cmd.eventEpochS;
      this.capturedCents = capturedCents;
      this.feeCents = res.feeCents();
      this.settlementDays = res.settlementDays();
      this.railId = cmd.railId;
    }

    private StatefulCaptured(TransitionCommand cmd, StatefulAuthorized prev, int captureCents) {
      this.authCode = prev.authCode;
      this.captureId = cmd.externalRefId;
      this.capturedEpochS = cmd.eventEpochS;
      this.capturedCents = captureCents;
      this.feeCents = Math.min(prev.feeCents, captureCents);
      this.settlementDays = prev.settlementDays;
      this.railId = prev.railId;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.CAPTURED;
    }

    @Override
    public long auditFingerprint() {
      return authCode
          ^ captureId
          ^ capturedEpochS
          ^ Integer.toUnsignedLong(capturedCents)
          ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ railId.ordinal();
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.SETTLE_BATCH) {
        int netPayout = capturedCents - feeCents;
        ctx.ledger.totalSettledNetCents += netPayout;
        return new StatefulSettled(cmd, this, netPayout);
      }
      if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
        int refundCents =
            (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= capturedCents)
                ? cmd.eventAmountCents
                : capturedCents;
        ctx.ledger.totalRefundedCents += refundCents;
        return new StatefulRefunded(cmd, refundCents);
      }
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulSettled implements StatefulGofState {
    private final long settlementBatchId;
    private final long settledEpochS;
    private final int netPayoutCents;
    private final int feeCents;
    private final PaymentRailId railId;

    public StatefulSettled(PaymentState.Settled data) {
      this.settlementBatchId = data.settlementBatchId();
      this.settledEpochS = data.settledEpochS();
      this.netPayoutCents = data.netPayoutCents();
      this.feeCents = data.feeCents();
      this.railId = data.railId();
    }

    private StatefulSettled(TransitionCommand cmd, StatefulCaptured prev, int netPayoutCents) {
      this.settlementBatchId = cmd.externalRefId;
      this.settledEpochS = cmd.eventEpochS;
      this.netPayoutCents = netPayoutCents;
      this.feeCents = prev.feeCents;
      this.railId = prev.railId;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.SETTLED;
    }

    @Override
    public long auditFingerprint() {
      return settlementBatchId
          ^ settledEpochS
          ^ Integer.toUnsignedLong(netPayoutCents)
          ^ (Integer.toUnsignedLong(feeCents) << AUDIT_SHIFT_FEE)
          ^ railId.ordinal();
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
        int gross = netPayoutCents + feeCents;
        int refundCents =
            (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= gross)
                ? cmd.eventAmountCents
                : gross;
        ctx.ledger.totalRefundedCents += refundCents;
        return new StatefulRefunded(cmd, refundCents);
      }
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulRefunded implements StatefulGofState {
    private final long refundId;
    private final long refundedEpochS;
    private final int refundedCents;
    private final ReasonCode refundReason;

    public StatefulRefunded(PaymentState.Refunded data) {
      this.refundId = data.refundId();
      this.refundedEpochS = data.refundedEpochS();
      this.refundedCents = data.refundedCents();
      this.refundReason = data.refundReason();
    }

    private StatefulRefunded(TransitionCommand cmd, int refundedCents) {
      this.refundId = cmd.externalRefId;
      this.refundedEpochS = cmd.eventEpochS;
      this.refundedCents = refundedCents;
      this.refundReason = cmd.reason;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.REFUNDED;
    }

    @Override
    public long auditFingerprint() {
      return refundId
          ^ refundedEpochS
          ^ Integer.toUnsignedLong(refundedCents)
          ^ (((long) refundReason.ordinal()) << AUDIT_SHIFT_REASON);
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulCanceled implements StatefulGofState {
    private final long canceledEpochS;
    private final ReasonCode cancelReason;

    public StatefulCanceled(PaymentState.Canceled data) {
      this.canceledEpochS = data.canceledEpochS();
      this.cancelReason = data.cancelReason();
    }

    public StatefulCanceled(long canceledEpochS, ReasonCode cancelReason) {
      this.canceledEpochS = canceledEpochS;
      this.cancelReason = cancelReason;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.CANCELED;
    }

    @Override
    public long auditFingerprint() {
      return canceledEpochS ^ (((long) cancelReason.ordinal()) << AUDIT_SHIFT_REASON);
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  public static final class StatefulDeclined implements StatefulGofState {
    private final long declinedEpochS;
    private final int expectedAmountCents;
    private final ReasonCode declineReason;
    private final int attemptCount;

    public StatefulDeclined(PaymentState.Declined data) {
      this.declinedEpochS = data.declinedEpochS();
      this.expectedAmountCents = data.expectedAmountCents();
      this.declineReason = data.declineReason();
      this.attemptCount = data.attemptCount();
    }

    private StatefulDeclined(
        TransitionCommand cmd, int expectedAmountCents, ReasonCode declineReason) {
      this.declinedEpochS = cmd.eventEpochS;
      this.expectedAmountCents = expectedAmountCents;
      this.declineReason = declineReason;
      this.attemptCount = cmd.nextAttempt;
    }

    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.DECLINED;
    }

    @Override
    public long auditFingerprint() {
      return declinedEpochS
          ^ Integer.toUnsignedLong(expectedAmountCents)
          ^ (((long) declineReason.ordinal()) << AUDIT_SHIFT_REASON)
          ^ (((long) attemptCount) << AUDIT_SHIFT_ATTEMPT);
    }

    @Override
    public StatefulGofState handleEvent(OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT
          && attemptCount < MAX_CONFIRMATION_ATTEMPTS) {
        ctx.evaluateOpenStrategy(expectedAmountCents, attemptCount + 1);
        return buildStatefulConfirm(expectedAmountCents, ctx);
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        return new StatefulCanceled(cmd.eventEpochS, cmd.reason);
      }
      ctx.ledger.rejectedIllegalTransitions++;
      return this;
    }
  }

  // ===========================================================================
  // Stage 2B: Stateless Flyweight GoF State Singletons + Shared Mutable Context
  // ===========================================================================

  public static final class FlyweightPaymentContext {
    public long intentId;
    public FlyweightGofState currentState;
    public long createdEpochS;
    public long challengeId;
    public long challengeDeadlineEpochS;
    public long providerRefId;
    public long submittedEpochS;
    public long authCode;
    public long authExpiresEpochS;
    public long captureId;
    public long capturedEpochS;
    public long settlementBatchId;
    public long settledEpochS;
    public long refundId;
    public long refundedEpochS;
    public long terminatedEpochS;
    public int expectedAmountCents;
    public int activeAmountCents;
    public int feeCents;
    public int netPayoutCents;
    public int refundedCents;
    public int settlementDays;
    public int attemptCount;
    public PaymentRailId railId = PaymentRailId.CARD_3DS;
    public ReasonCode reason = ReasonCode.NONE;

    public void resetToCreated(long id, long createdEpoch, int expectedAmount) {
      this.intentId = id;
      this.currentState = FLY_CREATED;
      this.createdEpochS = createdEpoch;
      this.challengeId = 0L;
      this.challengeDeadlineEpochS = 0L;
      this.providerRefId = 0L;
      this.submittedEpochS = 0L;
      this.authCode = 0L;
      this.authExpiresEpochS = 0L;
      this.captureId = 0L;
      this.capturedEpochS = 0L;
      this.settlementBatchId = 0L;
      this.settledEpochS = 0L;
      this.refundId = 0L;
      this.refundedEpochS = 0L;
      this.terminatedEpochS = 0L;
      this.expectedAmountCents = expectedAmount;
      this.activeAmountCents = 0;
      this.feeCents = 0;
      this.netPayoutCents = 0;
      this.refundedCents = 0;
      this.settlementDays = 0;
      this.attemptCount = 0;
      this.railId = PaymentRailId.CARD_3DS;
      this.reason = ReasonCode.NONE;
    }
  }

  public interface FlyweightGofState {
    PaymentStateTag tag();

    long auditFingerprint(FlyweightPaymentContext entity);

    void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx);
  }

  public static final FlyweightGofState FLY_CREATED = new FlyCreated();
  public static final FlyweightGofState FLY_REQUIRES_ACTION = new FlyRequiresAction();
  public static final FlyweightGofState FLY_AUTHORIZING = new FlyAuthorizing();
  public static final FlyweightGofState FLY_AUTHORIZED = new FlyAuthorized();
  public static final FlyweightGofState FLY_CAPTURED = new FlyCaptured();
  public static final FlyweightGofState FLY_SETTLED = new FlySettled();
  public static final FlyweightGofState FLY_REFUNDED = new FlyRefunded();
  public static final FlyweightGofState FLY_CANCELED = new FlyCanceled();
  public static final FlyweightGofState FLY_DECLINED = new FlyDeclined();

  private static void applyFlyConfirm(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
    TransitionCommand cmd = ctx.cmd;
    LedgerSummaryAccumulator ledger = ctx.ledger;
    RailEvaluationResult res = cmd.railResult;
    entity.attemptCount = cmd.nextAttempt;
    entity.railId = cmd.railId;
    entity.activeAmountCents = entity.expectedAmountCents;
    entity.feeCents = res.feeCents();
    entity.settlementDays = res.settlementDays();
    switch (res.verdict()) {
      case APPROVE_IMMEDIATE -> {
        entity.authCode = res.referenceToken();
        ledger.totalAuthorizedCents += entity.expectedAmountCents;
        if (cmd.autoCapture) {
          entity.captureId = cmd.externalRefId;
          entity.capturedEpochS = cmd.eventEpochS;
          entity.currentState = FLY_CAPTURED;
          ledger.totalCapturedCents += entity.expectedAmountCents;
          ledger.totalFeeCents += res.feeCents();
        } else {
          entity.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
          entity.currentState = FLY_AUTHORIZED;
        }
      }
      case REQUIRE_CUSTOMER_ACTION -> {
        entity.challengeId = res.referenceToken();
        entity.challengeDeadlineEpochS = cmd.eventEpochS + CUSTOMER_CHALLENGE_TTL_SECONDS;
        entity.currentState = FLY_REQUIRES_ACTION;
      }
      case PENDING_ASYNC_BANK -> {
        entity.providerRefId = res.referenceToken();
        entity.submittedEpochS = cmd.eventEpochS;
        entity.currentState = FLY_AUTHORIZING;
      }
      case DECLINE -> {
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = res.declineReason();
        entity.currentState = FLY_DECLINED;
      }
    }
  }

  private static final class FlyCreated implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.CREATED;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.createdEpochS
          ^ (Integer.toUnsignedLong(entity.expectedAmountCents) << AUDIT_SHIFT_AMOUNT);
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT) {
        ctx.evaluateOpenStrategy(entity.expectedAmountCents, INITIAL_CONFIRMATION_ATTEMPT);
        applyFlyConfirm(entity, ctx);
        return;
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = cmd.reason;
        entity.currentState = FLY_CANCELED;
        return;
      }
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlyRequiresAction implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.REQUIRES_CUSTOMER_ACTION;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.challengeId
          ^ entity.challengeDeadlineEpochS
          ^ Integer.toUnsignedLong(entity.activeAmountCents)
          ^ (Integer.toUnsignedLong(entity.feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) entity.settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ (((long) entity.attemptCount) << AUDIT_SHIFT_ACTION_ATTEMPT)
          ^ entity.railId.ordinal();
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.COMPLETE_CUSTOMER_ACTION) {
        if (cmd.providerApproved && cmd.eventEpochS <= entity.challengeDeadlineEpochS) {
          entity.authCode = cmd.externalRefId;
          entity.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
          entity.currentState = FLY_AUTHORIZED;
          ctx.ledger.totalAuthorizedCents += entity.activeAmountCents;
          return;
        }
        // Note: entity.challengeId remains non-zero on the fat Flyweight context (stale field).
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = ReasonCode.CHALLENGE_FAILED_OR_EXPIRED;
        entity.currentState = FLY_DECLINED;
        return;
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = cmd.reason;
        entity.currentState = FLY_CANCELED;
        return;
      }
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlyAuthorizing implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.AUTHORIZING;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.providerRefId
          ^ entity.submittedEpochS
          ^ Integer.toUnsignedLong(entity.activeAmountCents)
          ^ (Integer.toUnsignedLong(entity.feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) entity.settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ (((long) entity.attemptCount) << AUDIT_SHIFT_ACTION_ATTEMPT)
          ^ entity.railId.ordinal();
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.PROVIDER_AUTH_WEBHOOK) {
        if (cmd.providerApproved) {
          entity.authCode = cmd.externalRefId;
          entity.authExpiresEpochS = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
          entity.currentState = FLY_AUTHORIZED;
          ctx.ledger.totalAuthorizedCents += entity.activeAmountCents;
          return;
        }
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = ReasonCode.BANK_REJECTED_MANDATE;
        entity.currentState = FLY_DECLINED;
        return;
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = cmd.reason;
        entity.currentState = FLY_CANCELED;
        return;
      }
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlyAuthorized implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.AUTHORIZED;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.authCode
          ^ entity.authExpiresEpochS
          ^ Integer.toUnsignedLong(entity.activeAmountCents)
          ^ (Integer.toUnsignedLong(entity.feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) entity.settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ entity.railId.ordinal();
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.CAPTURE_FUNDS) {
        if (cmd.eventEpochS <= entity.authExpiresEpochS) {
          int captureCents =
              (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= entity.activeAmountCents)
                  ? cmd.eventAmountCents
                  : entity.activeAmountCents;
          int effectiveFee = Math.min(entity.feeCents, captureCents);
          entity.captureId = cmd.externalRefId;
          entity.capturedEpochS = cmd.eventEpochS;
          entity.activeAmountCents = captureCents;
          entity.feeCents = effectiveFee;
          entity.currentState = FLY_CAPTURED;
          ctx.ledger.totalCapturedCents += captureCents;
          ctx.ledger.totalFeeCents += effectiveFee;
          return;
        }
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = ReasonCode.CUSTOMER_ABANDONED;
        entity.currentState = FLY_CANCELED;
        return;
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = cmd.reason;
        entity.currentState = FLY_CANCELED;
        return;
      }
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlyCaptured implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.CAPTURED;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.authCode
          ^ entity.captureId
          ^ entity.capturedEpochS
          ^ Integer.toUnsignedLong(entity.activeAmountCents)
          ^ (Integer.toUnsignedLong(entity.feeCents) << AUDIT_SHIFT_FEE)
          ^ (((long) entity.settlementDays) << AUDIT_SHIFT_SETTLE_DAYS)
          ^ entity.railId.ordinal();
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.SETTLE_BATCH) {
        int netPayout = entity.activeAmountCents - entity.feeCents;
        entity.settlementBatchId = cmd.externalRefId;
        entity.settledEpochS = cmd.eventEpochS;
        entity.netPayoutCents = netPayout;
        entity.currentState = FLY_SETTLED;
        ctx.ledger.totalSettledNetCents += netPayout;
        return;
      }
      if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
        int refundCents =
            (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= entity.activeAmountCents)
                ? cmd.eventAmountCents
                : entity.activeAmountCents;
        entity.refundId = cmd.externalRefId;
        entity.refundedEpochS = cmd.eventEpochS;
        entity.refundedCents = refundCents;
        entity.reason = cmd.reason;
        entity.currentState = FLY_REFUNDED;
        ctx.ledger.totalRefundedCents += refundCents;
        return;
      }
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlySettled implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.SETTLED;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.settlementBatchId
          ^ entity.settledEpochS
          ^ Integer.toUnsignedLong(entity.netPayoutCents)
          ^ (Integer.toUnsignedLong(entity.feeCents) << AUDIT_SHIFT_FEE)
          ^ entity.railId.ordinal();
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
        int gross = entity.netPayoutCents + entity.feeCents;
        int refundCents =
            (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= gross)
                ? cmd.eventAmountCents
                : gross;
        entity.refundId = cmd.externalRefId;
        entity.refundedEpochS = cmd.eventEpochS;
        entity.refundedCents = refundCents;
        entity.reason = cmd.reason;
        entity.currentState = FLY_REFUNDED;
        ctx.ledger.totalRefundedCents += refundCents;
        return;
      }
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlyRefunded implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.REFUNDED;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.refundId
          ^ entity.refundedEpochS
          ^ Integer.toUnsignedLong(entity.refundedCents)
          ^ (((long) entity.reason.ordinal()) << AUDIT_SHIFT_REASON);
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlyCanceled implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.CANCELED;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.terminatedEpochS ^ (((long) entity.reason.ordinal()) << AUDIT_SHIFT_REASON);
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }

  private static final class FlyDeclined implements FlyweightGofState {
    @Override
    public PaymentStateTag tag() {
      return PaymentStateTag.DECLINED;
    }

    @Override
    public long auditFingerprint(FlyweightPaymentContext entity) {
      return entity.terminatedEpochS
          ^ Integer.toUnsignedLong(entity.expectedAmountCents)
          ^ (((long) entity.reason.ordinal()) << AUDIT_SHIFT_REASON)
          ^ (((long) entity.attemptCount) << AUDIT_SHIFT_ATTEMPT);
    }

    @Override
    public void handleEvent(FlyweightPaymentContext entity, OpenTransitionContext ctx) {
      TransitionCommand cmd = ctx.cmd;
      if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT
          && entity.attemptCount < MAX_CONFIRMATION_ATTEMPTS) {
        ctx.evaluateOpenStrategy(entity.expectedAmountCents, entity.attemptCount + 1);
        applyFlyConfirm(entity, ctx);
        return;
      }
      if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
        entity.terminatedEpochS = cmd.eventEpochS;
        entity.reason = cmd.reason;
        entity.currentState = FLY_CANCELED;
        return;
      }
      ctx.ledger.rejectedIllegalTransitions++;
    }
  }
}
