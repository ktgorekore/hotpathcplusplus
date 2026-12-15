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
import com.hotpath.episode22.PaymentDomain.PaymentStateTag;
import com.hotpath.episode22.PaymentDomain.RailEvaluationResult;
import com.hotpath.episode22.PaymentDomain.ReasonCode;
import com.hotpath.episode22.PaymentDomain.SliceWorkload;
import com.hotpath.episode22.PaymentState.TransitionCommand;
import java.util.Arrays;

/**
 * Stage 3B (JVM Memory-Density Option Before Project Valhalla JEP 401): Per-slice inline-packed
 * closed tagged-union state pool ({@code 4,096} intents per slice -> {@code 32 KiB} per {@code
 * long[]} column, far below G1GC's humongous-object threshold) storing {@code intentId} plus
 * overlapping union-like primitive slots gated strictly by {@link PaymentStateTag} with zero
 * per-transition heap allocations.
 */
public final class CompactTaggedStatePool {

  private final int intentCount;
  private final long[] intentIds;
  private final byte[] stateTags;
  // Union slot A: authCode / challengeId / providerRefId / settlementBatchId / refundId
  private final long[] primaryRefs;
  // Union slot B: captureId (used only in CAPTURED)
  private final long[] secondaryRefs;
  // Union slot C: created / deadline / submitted / expires / captured / settled / refunded / term
  private final long[] epochs;
  // Union slot D: expectedAmount / amountCents / authorizedCents / capturedCents / netPayout / ref
  private final int[] amounts;
  private final int[] fees;
  private final byte[] rails;
  private final byte[] settlementDays;
  private final byte[] attempts;
  private final byte[] reasons;

  public CompactTaggedStatePool(SliceWorkload slice) {
    this.intentCount = slice.intentCount;
    this.intentIds = new long[intentCount];
    this.stateTags = new byte[intentCount];
    this.primaryRefs = new long[intentCount];
    this.secondaryRefs = new long[intentCount];
    this.epochs = new long[intentCount];
    this.amounts = new int[intentCount];
    this.fees = new int[intentCount];
    this.rails = new byte[intentCount];
    this.settlementDays = new byte[intentCount];
    this.attempts = new byte[intentCount];
    this.reasons = new byte[intentCount];
    resetFromSlice(slice);
  }

  public void resetFromSlice(SliceWorkload slice) {
    System.arraycopy(slice.intentIds, 0, this.intentIds, 0, intentCount);
    Arrays.fill(this.stateTags, (byte) PaymentStateTag.CREATED.ordinal());
    Arrays.fill(this.primaryRefs, 0L);
    Arrays.fill(this.secondaryRefs, 0L);
    System.arraycopy(slice.createdEpochsS, 0, this.epochs, 0, intentCount);
    System.arraycopy(slice.initialAmountsCents, 0, this.amounts, 0, intentCount);
    Arrays.fill(this.fees, 0);
    Arrays.fill(this.rails, (byte) 0);
    Arrays.fill(this.settlementDays, (byte) 0);
    Arrays.fill(this.attempts, (byte) 0);
    Arrays.fill(this.reasons, (byte) 0);
  }

  public long intentId(int idx) {
    return intentIds[idx];
  }

  public boolean canEvaluateConfirmation(int idx) {
    PaymentStateTag tag = PaymentStateTag.VALUES[stateTags[idx]];
    if (tag == PaymentStateTag.CREATED) {
      return true;
    }
    return tag == PaymentStateTag.DECLINED
        && Byte.toUnsignedInt(attempts[idx]) < MAX_CONFIRMATION_ATTEMPTS;
  }

  public int expectedAmountCents(int idx) {
    return amounts[idx];
  }

  public int nextAttemptCount(int idx) {
    PaymentStateTag tag = PaymentStateTag.VALUES[stateTags[idx]];
    return tag == PaymentStateTag.CREATED
        ? INITIAL_CONFIRMATION_ATTEMPT
        : Byte.toUnsignedInt(attempts[idx]) + 1;
  }

  public void applyTransition(int idx, TransitionCommand cmd, LedgerSummaryAccumulator ledger) {
    PaymentStateTag tag = PaymentStateTag.VALUES[stateTags[idx]];
    switch (tag) {
      case CREATED -> {
        if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT && cmd.railResult != null) {
          cmd.nextAttempt = INITIAL_CONFIRMATION_ATTEMPT;
          applyConfirm(idx, cmd, ledger);
          return;
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          setCanceled(idx, cmd.eventEpochS, cmd.reason);
          return;
        }
        ledger.rejectedIllegalTransitions++;
      }
      case REQUIRES_CUSTOMER_ACTION -> {
        if (cmd.eventType == PaymentEventType.COMPLETE_CUSTOMER_ACTION) {
          if (cmd.providerApproved && cmd.eventEpochS <= epochs[idx]) {
            int amt = amounts[idx];
            stateTags[idx] = (byte) PaymentStateTag.AUTHORIZED.ordinal();
            primaryRefs[idx] = cmd.externalRefId;
            epochs[idx] = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
            ledger.totalAuthorizedCents += amt;
            return;
          }
          setDeclined(idx, cmd.eventEpochS, ReasonCode.CHALLENGE_FAILED_OR_EXPIRED);
          return;
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          setCanceled(idx, cmd.eventEpochS, cmd.reason);
          return;
        }
        ledger.rejectedIllegalTransitions++;
      }
      case AUTHORIZING -> {
        if (cmd.eventType == PaymentEventType.PROVIDER_AUTH_WEBHOOK) {
          if (cmd.providerApproved) {
            int amt = amounts[idx];
            stateTags[idx] = (byte) PaymentStateTag.AUTHORIZED.ordinal();
            primaryRefs[idx] = cmd.externalRefId;
            epochs[idx] = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
            ledger.totalAuthorizedCents += amt;
            return;
          }
          setDeclined(idx, cmd.eventEpochS, ReasonCode.BANK_REJECTED_MANDATE);
          return;
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          setCanceled(idx, cmd.eventEpochS, cmd.reason);
          return;
        }
        ledger.rejectedIllegalTransitions++;
      }
      case AUTHORIZED -> {
        if (cmd.eventType == PaymentEventType.CAPTURE_FUNDS) {
          if (cmd.eventEpochS <= epochs[idx]) {
            int authAmt = amounts[idx];
            int captureCents =
                (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= authAmt)
                    ? cmd.eventAmountCents
                    : authAmt;
            int effectiveFee = Math.min(fees[idx], captureCents);
            stateTags[idx] = (byte) PaymentStateTag.CAPTURED.ordinal();
            secondaryRefs[idx] = cmd.externalRefId;
            epochs[idx] = cmd.eventEpochS;
            amounts[idx] = captureCents;
            fees[idx] = effectiveFee;
            ledger.totalCapturedCents += captureCents;
            ledger.totalFeeCents += effectiveFee;
            return;
          }
          setCanceled(idx, cmd.eventEpochS, ReasonCode.CUSTOMER_ABANDONED);
          return;
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          setCanceled(idx, cmd.eventEpochS, cmd.reason);
          return;
        }
        ledger.rejectedIllegalTransitions++;
      }
      case CAPTURED -> {
        if (cmd.eventType == PaymentEventType.SETTLE_BATCH) {
          int netPayout = amounts[idx] - fees[idx];
          stateTags[idx] = (byte) PaymentStateTag.SETTLED.ordinal();
          primaryRefs[idx] = cmd.externalRefId;
          epochs[idx] = cmd.eventEpochS;
          amounts[idx] = netPayout;
          ledger.totalSettledNetCents += netPayout;
          return;
        }
        if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
          int capAmt = amounts[idx];
          int refundCents =
              (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= capAmt)
                  ? cmd.eventAmountCents
                  : capAmt;
          setRefunded(idx, cmd, refundCents);
          ledger.totalRefundedCents += refundCents;
          return;
        }
        ledger.rejectedIllegalTransitions++;
      }
      case SETTLED -> {
        if (cmd.eventType == PaymentEventType.REFUND_PAYMENT) {
          int gross = amounts[idx] + fees[idx];
          int refundCents =
              (cmd.eventAmountCents > 0 && cmd.eventAmountCents <= gross)
                  ? cmd.eventAmountCents
                  : gross;
          setRefunded(idx, cmd, refundCents);
          ledger.totalRefundedCents += refundCents;
          return;
        }
        ledger.rejectedIllegalTransitions++;
      }
      case REFUNDED, CANCELED -> ledger.rejectedIllegalTransitions++;
      case DECLINED -> {
        int currentAttempt = Byte.toUnsignedInt(attempts[idx]);
        if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT
            && currentAttempt < MAX_CONFIRMATION_ATTEMPTS
            && cmd.railResult != null) {
          cmd.nextAttempt = currentAttempt + 1;
          applyConfirm(idx, cmd, ledger);
          return;
        }
        if (cmd.eventType == PaymentEventType.CANCEL_INTENT) {
          setCanceled(idx, cmd.eventEpochS, cmd.reason);
          return;
        }
        ledger.rejectedIllegalTransitions++;
      }
    }
  }

  private void applyConfirm(int idx, TransitionCommand cmd, LedgerSummaryAccumulator ledger) {
    RailEvaluationResult res = cmd.railResult;
    int amountCents = amounts[idx];
    fees[idx] = res.feeCents();
    rails[idx] = (byte) cmd.railId.ordinal();
    settlementDays[idx] = (byte) res.settlementDays();
    attempts[idx] = (byte) cmd.nextAttempt;
    switch (res.verdict()) {
      case APPROVE_IMMEDIATE -> {
        primaryRefs[idx] = res.referenceToken();
        ledger.totalAuthorizedCents += amountCents;
        if (cmd.autoCapture) {
          stateTags[idx] = (byte) PaymentStateTag.CAPTURED.ordinal();
          secondaryRefs[idx] = cmd.externalRefId;
          epochs[idx] = cmd.eventEpochS;
          ledger.totalCapturedCents += amountCents;
          ledger.totalFeeCents += res.feeCents();
        } else {
          stateTags[idx] = (byte) PaymentStateTag.AUTHORIZED.ordinal();
          epochs[idx] = cmd.eventEpochS + AUTHORIZATION_HOLD_SECONDS;
        }
      }
      case REQUIRE_CUSTOMER_ACTION -> {
        stateTags[idx] = (byte) PaymentStateTag.REQUIRES_CUSTOMER_ACTION.ordinal();
        primaryRefs[idx] = res.referenceToken();
        epochs[idx] = cmd.eventEpochS + CUSTOMER_CHALLENGE_TTL_SECONDS;
      }
      case PENDING_ASYNC_BANK -> {
        stateTags[idx] = (byte) PaymentStateTag.AUTHORIZING.ordinal();
        primaryRefs[idx] = res.referenceToken();
        epochs[idx] = cmd.eventEpochS;
      }
      case DECLINE -> setDeclined(idx, cmd.eventEpochS, res.declineReason());
    }
  }

  private void setCanceled(int idx, long canceledEpochS, ReasonCode reason) {
    stateTags[idx] = (byte) PaymentStateTag.CANCELED.ordinal();
    epochs[idx] = canceledEpochS;
    reasons[idx] = (byte) reason.ordinal();
  }

  private void setRefunded(int idx, TransitionCommand cmd, int refundedCents) {
    stateTags[idx] = (byte) PaymentStateTag.REFUNDED.ordinal();
    primaryRefs[idx] = cmd.externalRefId;
    epochs[idx] = cmd.eventEpochS;
    amounts[idx] = refundedCents;
    reasons[idx] = (byte) cmd.reason.ordinal();
  }

  private void setDeclined(int idx, long declinedEpochS, ReasonCode reason) {
    stateTags[idx] = (byte) PaymentStateTag.DECLINED.ordinal();
    epochs[idx] = declinedEpochS;
    reasons[idx] = (byte) reason.ordinal();
  }

  public void tallyFinalStates(LedgerSummaryAccumulator ledger) {
    for (int idx = 0; idx < intentCount; idx++) {
      PaymentStateTag tag = PaymentStateTag.VALUES[stateTags[idx]];
      ledger.finalStateCounts[tag.ordinal()]++;
      ledger.stateAuditChecksum ^= auditFingerprint(idx, tag);
    }
  }

  public int size() {
    return intentCount;
  }

  private long auditFingerprint(int idx, PaymentStateTag tag) {
    return switch (tag) {
      case CREATED -> epochs[idx] ^ (Integer.toUnsignedLong(amounts[idx]) << AUDIT_SHIFT_AMOUNT);
      case REQUIRES_CUSTOMER_ACTION, AUTHORIZING ->
          primaryRefs[idx]
              ^ epochs[idx]
              ^ Integer.toUnsignedLong(amounts[idx])
              ^ (Integer.toUnsignedLong(fees[idx]) << AUDIT_SHIFT_FEE)
              ^ (((long) Byte.toUnsignedInt(settlementDays[idx])) << AUDIT_SHIFT_SETTLE_DAYS)
              ^ (((long) Byte.toUnsignedInt(attempts[idx])) << AUDIT_SHIFT_ACTION_ATTEMPT)
              ^ Byte.toUnsignedInt(rails[idx]);
      case AUTHORIZED ->
          primaryRefs[idx]
              ^ epochs[idx]
              ^ Integer.toUnsignedLong(amounts[idx])
              ^ (Integer.toUnsignedLong(fees[idx]) << AUDIT_SHIFT_FEE)
              ^ (((long) Byte.toUnsignedInt(settlementDays[idx])) << AUDIT_SHIFT_SETTLE_DAYS)
              ^ Byte.toUnsignedInt(rails[idx]);
      case CAPTURED ->
          primaryRefs[idx]
              ^ secondaryRefs[idx]
              ^ epochs[idx]
              ^ Integer.toUnsignedLong(amounts[idx])
              ^ (Integer.toUnsignedLong(fees[idx]) << AUDIT_SHIFT_FEE)
              ^ (((long) Byte.toUnsignedInt(settlementDays[idx])) << AUDIT_SHIFT_SETTLE_DAYS)
              ^ Byte.toUnsignedInt(rails[idx]);
      case SETTLED ->
          primaryRefs[idx]
              ^ epochs[idx]
              ^ Integer.toUnsignedLong(amounts[idx])
              ^ (Integer.toUnsignedLong(fees[idx]) << AUDIT_SHIFT_FEE)
              ^ Byte.toUnsignedInt(rails[idx]);
      case REFUNDED ->
          primaryRefs[idx]
              ^ epochs[idx]
              ^ Integer.toUnsignedLong(amounts[idx])
              ^ (((long) Byte.toUnsignedInt(reasons[idx])) << AUDIT_SHIFT_REASON);
      case CANCELED ->
          epochs[idx] ^ (((long) Byte.toUnsignedInt(reasons[idx])) << AUDIT_SHIFT_REASON);
      case DECLINED ->
          epochs[idx]
              ^ Integer.toUnsignedLong(amounts[idx])
              ^ (((long) Byte.toUnsignedInt(reasons[idx])) << AUDIT_SHIFT_REASON)
              ^ (((long) Byte.toUnsignedInt(attempts[idx])) << AUDIT_SHIFT_ATTEMPT);
    };
  }
}
