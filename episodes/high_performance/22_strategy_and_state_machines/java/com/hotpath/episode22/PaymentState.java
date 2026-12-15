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
import com.hotpath.episode22.PaymentDomain.PaymentEventType;
import com.hotpath.episode22.PaymentDomain.PaymentRailId;
import com.hotpath.episode22.PaymentDomain.PaymentStateTag;
import com.hotpath.episode22.PaymentDomain.RailEvaluationResult;
import com.hotpath.episode22.PaymentDomain.ReasonCode;
import com.hotpath.episode22.PaymentDomain.RegionCode;
import com.hotpath.episode22.PaymentDomain.SliceWorkload;

/**
 * CLOSED BOUNDARY (Java 25 LTS Data-Oriented Programming — JEP 409, JEP 440, JEP 441, JEP 456):
 * Closed algebraic sum type modeling the nine legal {@code PaymentIntent} states. Illegal field
 * combinations are unrepresentable at compile time, and adding a tenth state fails {@code javac}
 * across every exhaustive {@code switch}.
 */
public sealed interface PaymentState
    permits PaymentState.Created,
        PaymentState.RequiresCustomerAction,
        PaymentState.Authorizing,
        PaymentState.Authorized,
        PaymentState.Captured,
        PaymentState.Settled,
        PaymentState.Refunded,
        PaymentState.Canceled,
        PaymentState.Declined {

  /** Reusable per-slice transition command avoiding long positional parameter lists. */
  final class TransitionCommand {
    public long intentId;
    public long merchantId;
    public int riskScore;
    public RegionCode issuerRegion = RegionCode.US;
    public PaymentEventType eventType = PaymentEventType.CONFIRM_PAYMENT;
    public long eventEpochS;
    public int eventAmountCents;
    public long externalRefId;
    public PaymentRailId railId = PaymentRailId.CARD_3DS;
    public boolean providerApproved;
    public ReasonCode reason = ReasonCode.NONE;
    public boolean autoCapture;
    public int nextAttempt;
    public RailEvaluationResult railResult;

    public void loadFromSlice(SliceWorkload slice, int eventPos) {
      this.intentId = slice.evIntentId[eventPos];
      this.merchantId = slice.evMerchantId[eventPos];
      this.riskScore = slice.evRiskScore[eventPos];
      this.issuerRegion = RegionCode.VALUES[slice.evIssuerRegion[eventPos]];
      this.eventType = PaymentEventType.VALUES[slice.evType[eventPos]];
      this.eventEpochS = slice.evEpochS[eventPos];
      this.eventAmountCents = slice.evAmountCents[eventPos];
      this.externalRefId = slice.evExternalRefId[eventPos];
      this.railId = PaymentRailId.VALUES[slice.evRailId[eventPos]];
      this.providerApproved = slice.evProviderApproved[eventPos] != 0;
      this.reason = ReasonCode.VALUES[slice.evReason[eventPos]];
      this.autoCapture = false;
      this.nextAttempt = 0;
      this.railResult = null;
    }
  }

  record Created(long createdEpochS, int expectedAmountCents) implements PaymentState {}

  record RequiresCustomerAction(
      long challengeId,
      long challengeDeadlineEpochS,
      int amountCents,
      int feeCents,
      int settlementDays,
      int attemptCount,
      PaymentRailId railId)
      implements PaymentState {}

  record Authorizing(
      long providerRefId,
      long submittedEpochS,
      int amountCents,
      int feeCents,
      int settlementDays,
      int attemptCount,
      PaymentRailId railId)
      implements PaymentState {}

  record Authorized(
      long authCode,
      long authExpiresEpochS,
      int authorizedCents,
      int feeCents,
      int settlementDays,
      PaymentRailId railId)
      implements PaymentState {}

  record Captured(
      long authCode,
      long captureId,
      long capturedEpochS,
      int capturedCents,
      int feeCents,
      int settlementDays,
      PaymentRailId railId)
      implements PaymentState {}

  record Settled(
      long settlementBatchId,
      long settledEpochS,
      int netPayoutCents,
      int feeCents,
      PaymentRailId railId)
      implements PaymentState {}

  record Refunded(long refundId, long refundedEpochS, int refundedCents, ReasonCode refundReason)
      implements PaymentState {}

  record Canceled(long canceledEpochS, ReasonCode cancelReason) implements PaymentState {}

  record Declined(
      long declinedEpochS, int expectedAmountCents, ReasonCode declineReason, int attemptCount)
      implements PaymentState {}

  /** Compiler-exhaustive state tag mapping (zero default branch). */
  static PaymentStateTag tagOf(PaymentState state) {
    return switch (state) {
      case Created _ -> PaymentStateTag.CREATED;
      case RequiresCustomerAction _ -> PaymentStateTag.REQUIRES_CUSTOMER_ACTION;
      case Authorizing _ -> PaymentStateTag.AUTHORIZING;
      case Authorized _ -> PaymentStateTag.AUTHORIZED;
      case Captured _ -> PaymentStateTag.CAPTURED;
      case Settled _ -> PaymentStateTag.SETTLED;
      case Refunded _ -> PaymentStateTag.REFUNDED;
      case Canceled _ -> PaymentStateTag.CANCELED;
      case Declined _ -> PaymentStateTag.DECLINED;
    };
  }

  /** Compiler-exhaustive audit fingerprint matching C++ bit-for-bit. */
  static long auditFingerprint(PaymentState state) {
    return switch (state) {
      case Created(var createdEpochS, var expectedAmount) ->
          createdEpochS ^ (Integer.toUnsignedLong(expectedAmount) << AUDIT_SHIFT_AMOUNT);
      case RequiresCustomerAction(
              var challengeId,
              var deadline,
              var amount,
              var fee,
              var settleDays,
              var attempt,
              var rail) ->
          challengeId
              ^ deadline
              ^ Integer.toUnsignedLong(amount)
              ^ (Integer.toUnsignedLong(fee) << AUDIT_SHIFT_FEE)
              ^ (((long) settleDays) << AUDIT_SHIFT_SETTLE_DAYS)
              ^ (((long) attempt) << AUDIT_SHIFT_ACTION_ATTEMPT)
              ^ rail.ordinal();
      case Authorizing(
              var refId,
              var submitted,
              var amount,
              var fee,
              var settleDays,
              var attempt,
              var rail) ->
          refId
              ^ submitted
              ^ Integer.toUnsignedLong(amount)
              ^ (Integer.toUnsignedLong(fee) << AUDIT_SHIFT_FEE)
              ^ (((long) settleDays) << AUDIT_SHIFT_SETTLE_DAYS)
              ^ (((long) attempt) << AUDIT_SHIFT_ACTION_ATTEMPT)
              ^ rail.ordinal();
      case Authorized(var authCode, var expires, var amount, var fee, var settleDays, var rail) ->
          authCode
              ^ expires
              ^ Integer.toUnsignedLong(amount)
              ^ (Integer.toUnsignedLong(fee) << AUDIT_SHIFT_FEE)
              ^ (((long) settleDays) << AUDIT_SHIFT_SETTLE_DAYS)
              ^ rail.ordinal();
      case Captured(
              var authCode,
              var captureId,
              var capturedEpoch,
              var amount,
              var fee,
              var settleDays,
              var rail) ->
          authCode
              ^ captureId
              ^ capturedEpoch
              ^ Integer.toUnsignedLong(amount)
              ^ (Integer.toUnsignedLong(fee) << AUDIT_SHIFT_FEE)
              ^ (((long) settleDays) << AUDIT_SHIFT_SETTLE_DAYS)
              ^ rail.ordinal();
      case Settled(var batchId, var settledEpoch, var netPayout, var fee, var rail) ->
          batchId
              ^ settledEpoch
              ^ Integer.toUnsignedLong(netPayout)
              ^ (Integer.toUnsignedLong(fee) << AUDIT_SHIFT_FEE)
              ^ rail.ordinal();
      case Refunded(var refundId, var refundedEpoch, var refundedCents, var reason) ->
          refundId
              ^ refundedEpoch
              ^ Integer.toUnsignedLong(refundedCents)
              ^ (((long) reason.ordinal()) << AUDIT_SHIFT_REASON);
      case Canceled(var canceledEpoch, var reason) ->
          canceledEpoch ^ (((long) reason.ordinal()) << AUDIT_SHIFT_REASON);
      case Declined(var declinedEpoch, var expectedAmount, var reason, var attempt) ->
          declinedEpoch
              ^ Integer.toUnsignedLong(expectedAmount)
              ^ (((long) reason.ordinal()) << AUDIT_SHIFT_REASON)
              ^ (((long) attempt) << AUDIT_SHIFT_ATTEMPT);
    };
  }

  /**
   * Centralized, compiler-exhaustive state transition engine using Java 25 record patterns and
   * pattern-matching switch (zero default loophole).
   */
  static PaymentState applyTransition(
      PaymentState current, TransitionCommand cmd, LedgerSummaryAccumulator ledger) {
    return switch (current) {
      case Created(_, var expectedAmount) -> {
        if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT && cmd.railResult != null) {
          cmd.nextAttempt = INITIAL_CONFIRMATION_ATTEMPT;
          yield buildConfirmNextState(expectedAmount, cmd, ledger);
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          yield new Canceled(cmd.eventEpochS, cmd.reason);
        }
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case RequiresCustomerAction(
          _,
          var deadlineEpochS,
          var amountCents,
          var feeCents,
          var settleDays,
          var attemptCount,
          var activeRail) -> {
        if (cmd.eventType == PaymentEventType.COMPLETE_CUSTOMER_ACTION) {
          if (cmd.providerApproved && cmd.eventEpochS <= deadlineEpochS) {
            ledger.totalAuthorizedCents += amountCents;
            yield new Authorized(
                cmd.externalRefId,
                cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS,
                amountCents,
                feeCents,
                settleDays,
                activeRail);
          }
          yield new Declined(
              cmd.eventEpochS, amountCents, ReasonCode.CHALLENGE_FAILED_OR_EXPIRED, attemptCount);
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          yield new Canceled(cmd.eventEpochS, cmd.reason);
        }
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case Authorizing(
          _,
          _,
          var amountCents,
          var feeCents,
          var settleDays,
          var attemptCount,
          var activeRail) -> {
        if (cmd.eventType == PaymentEventType.PROVIDER_AUTH_WEBHOOK) {
          if (cmd.providerApproved) {
            ledger.totalAuthorizedCents += amountCents;
            yield new Authorized(
                cmd.externalRefId,
                cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS,
                amountCents,
                feeCents,
                settleDays,
                activeRail);
          }
          yield new Declined(
              cmd.eventEpochS, amountCents, ReasonCode.BANK_REJECTED_MANDATE, attemptCount);
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          yield new Canceled(cmd.eventEpochS, cmd.reason);
        }
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case Authorized(
          var authCode,
          var expiresEpochS,
          var authorizedCents,
          var feeCents,
          var settleDays,
          var activeRail) -> {
        if (cmd.eventType == PaymentEventType.CAPTURE_FUNDS) {
          if (cmd.eventEpochS <= expiresEpochS) {
            int captureCents =
                (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= authorizedCents)
                    ? cmd.eventAmountCents
                    : authorizedCents;
            int effectiveFee = Math.min(feeCents, captureCents);
            ledger.totalCapturedCents += captureCents;
            ledger.totalFeeCents += effectiveFee;
            yield new Captured(
                authCode,
                cmd.externalRefId,
                cmd.eventEpochS,
                captureCents,
                effectiveFee,
                settleDays,
                activeRail);
          }
          yield new Canceled(cmd.eventEpochS, ReasonCode.CUSTOMER_ABANDONED);
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          yield new Canceled(cmd.eventEpochS, cmd.reason);
        }
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case Captured(_, _, _, var capturedCents, var feeCents, _, var activeRail) -> {
        if (cmd.eventType == PaymentEventType.SETTLE_BATCH) {
          int netPayout = capturedCents - feeCents;
          ledger.totalSettledNetCents += netPayout;
          yield new Settled(cmd.externalRefId, cmd.eventEpochS, netPayout, feeCents, activeRail);
        }
        if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
          int refundCents =
              (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= capturedCents)
                  ? cmd.eventAmountCents
                  : capturedCents;
          ledger.totalRefundedCents += refundCents;
          yield new Refunded(cmd.externalRefId, cmd.eventEpochS, refundCents, cmd.reason);
        }
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case Settled(_, _, var netPayoutCents, var feeCents, _) -> {
        if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
          int grossSettled = netPayoutCents + feeCents;
          int refundCents =
              (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= grossSettled)
                  ? cmd.eventAmountCents
                  : grossSettled;
          ledger.totalRefundedCents += refundCents;
          yield new Refunded(cmd.externalRefId, cmd.eventEpochS, refundCents, cmd.reason);
        }
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case Refunded _ -> {
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case Canceled _ -> {
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
      case Declined(_, var expectedAmount, _, var attemptCount) -> {
        if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT
            && attemptCount < MAX_CONFIRMATION_ATTEMPTS
            && cmd.railResult != null) {
          cmd.nextAttempt = attemptCount + 1;
          yield buildConfirmNextState(expectedAmount, cmd, ledger);
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          yield new Canceled(cmd.eventEpochS, cmd.reason);
        }
        ledger.rejectedIllegalTransitions++;
        yield current;
      }
    };
  }

  private static PaymentState buildConfirmNextState(
      int amountCents, TransitionCommand cmd, LedgerSummaryAccumulator ledger) {
    RailEvaluationResult railResult = cmd.railResult;
    return switch (railResult.verdict()) {
      case APPROVE_IMMEDIATE -> {
        ledger.totalAuthorizedCents += amountCents;
        if (cmd.autoCapture) {
          ledger.totalCapturedCents += amountCents;
          ledger.totalFeeCents += railResult.feeCents();
          yield new Captured(
              railResult.referenceToken(),
              cmd.externalRefId,
              cmd.eventEpochS,
              amountCents,
              railResult.feeCents(),
              railResult.settlementDays(),
              cmd.railId);
        }
        yield new Authorized(
            railResult.referenceToken(),
            cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS,
            amountCents,
            railResult.feeCents(),
            railResult.settlementDays(),
            cmd.railId);
      }
      case REQUIRE_CUSTOMER_ACTION ->
          new RequiresCustomerAction(
              railResult.referenceToken(),
              cmd.eventEpochS + CUSTOMER_CHALLENGE_TTL_SECONDS,
              amountCents,
              railResult.feeCents(),
              railResult.settlementDays(),
              cmd.nextAttempt,
              cmd.railId);
      case PENDING_ASYNC_BANK ->
          new Authorizing(
              railResult.referenceToken(),
              cmd.eventEpochS,
              amountCents,
              railResult.feeCents(),
              railResult.settlementDays(),
              cmd.nextAttempt,
              cmd.railId);
      case DECLINE ->
          new Declined(cmd.eventEpochS, amountCents, railResult.declineReason(), cmd.nextAttempt);
    };
  }
}
