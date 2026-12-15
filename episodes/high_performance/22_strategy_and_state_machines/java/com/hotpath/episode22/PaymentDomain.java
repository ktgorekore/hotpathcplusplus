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

import java.util.Arrays;
import java.util.Objects;

/**
 * Shared domain types, named constants, pure payment-rail rules, unboxed open-addressing primitive
 * hash tables, and deterministic SplitMix64 {@code 1,024}-slice workload synthesis for Episode 22,
 * matching the C++20 engine bit-for-bit.
 */
public final class PaymentDomain {

  private PaymentDomain() {}

  // ===========================================================================
  // Named Domain, Scale & Protocol Constants (Zero Magic Numbers)
  // ===========================================================================

  public static final int PAYMENT_RAIL_COUNT = 5;
  public static final int PAYMENT_STATE_COUNT = 9;
  public static final int WORKER_THREAD_COUNT = 16;
  public static final int TASK_SLICE_COUNT = 1_024;
  public static final int SCALE_INTENT_COUNT = 4_194_304;
  public static final int LIFECYCLE_WAVE_COUNT = 4;
  public static final int SCALE_EVENT_COUNT = SCALE_INTENT_COUNT * LIFECYCLE_WAVE_COUNT;
  public static final int MERCHANT_CATALOG_SIZE = 512;
  public static final int INITIAL_CONFIRMATION_ATTEMPT = 1;
  public static final int MAX_CONFIRMATION_ATTEMPTS = 3;
  public static final byte REJECTED_FLAG_BYTE = 0;
  public static final byte APPROVED_FLAG_BYTE = 1;
  public static final long BASIS_POINTS_SCALE = 10_000L;
  public static final long AUTHORIZATION_HOLD_SECONDS = 7L * 24L * 3600L;
  public static final long CUSTOMER_CHALLENGE_TTL_SECONDS = 900L;
  public static final long BASE_EPOCH_SECONDS = 1_764_000_000L;
  public static final long DEFAULT_PAYMENT_DATASET_SEED = 0xE22C0FFEEL;
  public static final int RAIL_BATCH_CAPACITY = 512;
  public static final int GATEWAY_CHECK_REQUEST_COUNT = 2_097_152;
  public static final int GATEWAY_TOTAL_IDEMPOTENCY_ENTRIES = 524_288;
  public static final double EXTERNAL_BANK_ROUND_TRIP_MS = 120.0;
  public static final int MISSING_SLOT_INDEX = -1;

  // Payment Rail Rule Constants (exact match with payment_rail_rules.h)
  public static final int CARD_BASE_RATE_BPS = 290;
  public static final int CARD_MIN_RATE_BPS = 140;
  public static final int CARD_CROSS_BORDER_SURCHARGE_BPS = 100;
  public static final int CARD_FIXED_FEE_CENTS = 30;
  public static final int CARD_TRA_RISK_THRESHOLD = 320;
  public static final int CARD_SETTLEMENT_DAYS = 2;

  public static final int WALLET_BASE_RATE_BPS = 245;
  public static final int WALLET_MIN_RATE_BPS = 120;
  public static final int WALLET_FIXED_FEE_CENTS = 25;
  public static final int WALLET_BIOMETRIC_RISK_CREDIT = 120;
  public static final int WALLET_SETTLEMENT_DAYS = 1;

  public static final int SEPA_RATE_BPS = 80;
  public static final int SEPA_MIN_FEE_CENTS = 20;
  public static final int SEPA_MAX_FEE_CENTS = 500;
  public static final int SEPA_MAX_MANDATE_AMOUNT_CENTS = 1_000_000;
  public static final int SEPA_SETTLEMENT_DAYS = 3;

  public static final int BNPL_BASE_RATE_BPS = 499;
  public static final int BNPL_MIN_RATE_BPS = 300;
  public static final int BNPL_FIXED_FEE_CENTS = 30;
  public static final int BNPL_MIN_TICKET_CENTS = 3_500;
  public static final int BNPL_MAX_TICKET_CENTS = 250_000;
  public static final int BNPL_REDIRECT_THRESHOLD_CENTS = 20_000;
  public static final int BNPL_STRICTER_RISK_MARGIN = 150;
  public static final int BNPL_SETTLEMENT_DAYS = 1;
  public static final int BNPL_DISCOUNT_DIVISOR = 2;

  public static final int INVOICE_RATE_BPS = 50;
  public static final int INVOICE_FIXED_FEE_CENTS = 100;
  public static final int INVOICE_MAX_FEE_CENTS = 2_500;
  public static final int INVOICE_MIN_TICKET_CENTS = 10_000;
  public static final int INVOICE_MAX_RISK_SCORE = 600;
  public static final int INVOICE_SETTLEMENT_DAYS = 30;

  // SplitMix64 & Token Mixing Constants
  private static final long SPLITMIX_GAMMA = 0x9E3779B97F4A7C15L;
  private static final long SPLITMIX_MUL_1 = 0xBF58476D1CE4E5B9L;
  private static final long SPLITMIX_MUL_2 = 0x94D049BB133111EBL;
  private static final int SPLITMIX_SHIFT_1 = 30;
  private static final int SPLITMIX_SHIFT_2 = 27;
  private static final int SPLITMIX_SHIFT_3 = 31;
  private static final long NON_ZERO_TOKEN_FALLBACK = 1L;

  private static final long TOKEN_SALT_CARD = 0x4341524400000001L;
  private static final long TOKEN_SALT_WALLET = 0x57414C4C00000002L;
  private static final long TOKEN_SALT_SEPA = 0x5345504100000003L;
  private static final long TOKEN_SALT_BNPL = 0x424E504C00000004L;
  private static final long TOKEN_SALT_INVOICE = 0x494E564300000005L;

  // Audit Fingerprint Shifts (matching C++ bit-for-bit)
  public static final int AUDIT_SHIFT_AMOUNT = 17;
  public static final int AUDIT_SHIFT_FEE = 11;
  public static final int AUDIT_SHIFT_ATTEMPT = 9;
  public static final int AUDIT_SHIFT_ACTION_ATTEMPT = 7;
  public static final int AUDIT_SHIFT_REASON = 5;
  public static final int AUDIT_SHIFT_SETTLE_DAYS = 3;

  // Workload Synthesis Constants (matching payment_orchestrator.cc bit-for-bit)
  private static final long PERCENT_SCALE = 100L;
  private static final long ZIPF_HOT_MERCHANT_PCT = 60L;
  private static final long ZIPF_WARM_MERCHANT_PCT = 85L;
  private static final long ZIPF_HOT_MERCHANT_START = 1L;
  private static final long ZIPF_HOT_MERCHANT_COUNT = 16L;
  private static final long ZIPF_WARM_MERCHANT_START = 17L;
  private static final long ZIPF_WARM_MERCHANT_COUNT = 64L;
  private static final long ZIPF_COLD_MERCHANT_START = 81L;
  private static final long ZIPF_COLD_MERCHANT_COUNT = 432L;

  private static final long RAIL_CUTOFF_CARD_PCT = 52L;
  private static final long RAIL_CUTOFF_WALLET_PCT = 75L;
  private static final long RAIL_CUTOFF_SEPA_PCT = 88L;
  private static final long RAIL_CUTOFF_BNPL_PCT = 96L;

  private static final int FALLBACK_SCA_EXEMPTION_CENTS = 10_000;
  private static final int FALLBACK_NEGOTIATED_DISCOUNT_BPS = 15;
  private static final int FALLBACK_MAX_RISK_SCORE = 720;
  private static final int SCA_EXEMPTION_BASE_CENTS = 3_000;
  private static final int SCA_EXEMPTION_STEP_CENTS = 2_500;
  private static final int SCA_EXEMPTION_BUCKETS = 9;
  private static final int MAX_NEGOTIATED_DISCOUNT_BPS = 95;
  private static final int DISCOUNT_PRIME_STEP = 11;
  private static final int BASE_MERCHANT_MAX_RISK = 620;
  private static final int MERCHANT_MAX_RISK_SPAN = 260;
  private static final int RISK_PRIME_STEP = 37;
  private static final int AUTO_CAPTURE_MERCHANT_MOD = 3;
  private static final int REGION_COUNT = 4;

  private static final int SHIFT_SUB_BUCKET = 8;
  private static final int SHIFT_WAVE_ROLL = 12;
  private static final int SHIFT_RAIL_SELECT = 20;
  private static final int SHIFT_RISK_SCORE = 28;
  private static final int SHIFT_CREATED_OFFSET = 32;
  private static final int SHIFT_SLICE_ID_BITS = 32;
  private static final int SHIFT_ISSUER_REGION = 40;
  private static final int SHIFT_INTENT_ID_SALT = 48;
  private static final long INTENT_ID_SALT_MASK = 0xFFFFL;
  private static final long CREATED_JITTER_WINDOW_SECONDS = 3_600L;
  private static final long NON_ZERO_REF_BIT = 1L;

  private static final int SMALL_TICKET_MIN_CENTS = 1_200;
  private static final int SMALL_TICKET_SPAN_CENTS = 8_800;
  private static final int MEDIUM_TICKET_MIN_CENTS = 10_000;
  private static final int MEDIUM_TICKET_SPAN_CENTS = 45_000;
  private static final int LARGE_TICKET_MIN_CENTS = 55_000;
  private static final int LARGE_TICKET_SPAN_CENTS = 280_000;
  private static final long SMALL_TICKET_CUTOFF_PCT = 45L;
  private static final long MEDIUM_TICKET_CUTOFF_PCT = 85L;
  private static final int MAX_RISK_SCORE_VALUE = 1_000;
  private static final int RETRY_RISK_REDUCTION = 280;

  private static final long WAVE1_OFFSET_MIN_S = 5L;
  private static final long WAVE1_OFFSET_SPAN_S = 30L;
  private static final long WAVE2_OFFSET_MIN_S = 40L;
  private static final long WAVE2_OFFSET_SPAN_S = 400L;
  private static final long WAVE3_OFFSET_MIN_S = 1_800L;
  private static final long WAVE3_OFFSET_SPAN_S = 7_200L;
  private static final long WAVE4_OFFSET_MIN_S = 86_400L;
  private static final long WAVE4_OFFSET_SPAN_S = 86_400L;
  private static final long WAVE2_DUPLICATE_CONFIRM_PCT = 4L;
  private static final long WAVE2_CUSTOMER_CANCEL_PCT = 10L;
  private static final long WAVE2_ACTION_APPROVE_PCT = 88L;
  private static final long WAVE2_BANK_APPROVE_PCT = 91L;
  private static final long WAVE3_ILLEGAL_RACE_PCT = 3L;
  private static final long WAVE4_REFUND_PCT = 14L;
  private static final long WAVE4_ILLEGAL_REFUND_PCT = 2L;

  private static final long WAVE_PERMUTATION_STRIDE_0 = 2_593L;
  private static final long WAVE_PERMUTATION_STRIDE_1 = 5_179L;
  private static final long WAVE_PERMUTATION_STRIDE_2 = 7_753L;
  private static final long WAVE_PERMUTATION_STRIDE_3 = 10_333L;
  private static final long FALLBACK_COPRIME_STRIDE = 17L;
  private static final long WAVE_OFFSET_STEP = 977L;
  private static final long WAVE2_OFFSET_MULTIPLIER = 2L;
  private static final long WAVE3_OFFSET_MULTIPLIER = 3L;
  private static final long WAVE4_OFFSET_MULTIPLIER = 4L;

  public static final long GATEWAY_IDEMPOTENT_REPLAY_PCT = 8L;
  private static final int HASH_CODE_MULTIPLIER = 31;

  // ===========================================================================
  // Domain Enumerations
  // ===========================================================================

  public enum RegionCode {
    US,
    EU_PSD2,
    UK,
    APAC;

    public static final RegionCode[] VALUES = values();
  }

  public enum PaymentRailId {
    CARD_3DS,
    DIGITAL_WALLET,
    SEPA_BANK_DEBIT,
    BNPL_INSTALLMENT,
    CORPORATE_INVOICE;

    public static final PaymentRailId[] VALUES = values();
  }

  public enum PaymentEventType {
    CONFIRM_PAYMENT,
    COMPLETE_CUSTOMER_ACTION,
    PROVIDER_AUTH_WEBHOOK,
    CAPTURE_FUNDS,
    SETTLE_BATCH,
    REFUND_PAYMENT,
    CANCEL_INTENT;

    public static final PaymentEventType[] VALUES = values();
  }

  public enum RailVerdict {
    APPROVE_IMMEDIATE,
    REQUIRE_CUSTOMER_ACTION,
    PENDING_ASYNC_BANK,
    DECLINE;

    public static final RailVerdict[] VALUES = values();
  }

  public enum ReasonCode {
    NONE,
    RISK_THRESHOLD_EXCEEDED,
    MANDATE_LIMIT_EXCEEDED,
    TICKET_OUT_OF_BOUNDS,
    CUSTOMER_ABANDONED,
    CHALLENGE_FAILED_OR_EXPIRED,
    BANK_REJECTED_MANDATE,
    MERCHANT_REQUESTED_VOID,
    CUSTOMER_REQUESTED_REFUND,
    RETRY_LIMIT_EXCEEDED;

    public static final ReasonCode[] VALUES = values();
  }

  public enum PaymentStateTag {
    CREATED,
    REQUIRES_CUSTOMER_ACTION,
    AUTHORIZING,
    AUTHORIZED,
    CAPTURED,
    SETTLED,
    REFUNDED,
    CANCELED,
    DECLINED;

    public static final PaymentStateTag[] VALUES = values();
  }

  // ===========================================================================
  // Unboxed Open-Addressing Primitive Hash Maps (Zero Boxing, Zero Allocations)
  // ===========================================================================

  private static final int MIN_HASH_TABLE_CAPACITY = 8;
  private static final int LOAD_FACTOR_RECIPROCAL = 2;

  private static int nextPowerOfTwoCapacity(int expectedEntries) {
    int target = Math.max(MIN_HASH_TABLE_CAPACITY, expectedEntries * LOAD_FACTOR_RECIPROCAL);
    int highest = Integer.highestOneBit(target - 1);
    return highest << 1;
  }

  private static int mixKeyHash(long key) {
    long z = key * SPLITMIX_GAMMA;
    z ^= (z >>> SPLITMIX_SHIFT_1);
    return (int) z;
  }

  /** Unboxed {@code long -> int} open-addressing hash map (Fibonacci-mixed linear probing). */
  public static final class PrimitiveLongIntMap {
    private final long[] keys;
    private final int[] values;
    private final int mask;
    private final int defaultValue;
    private boolean hasZeroKey;
    private int zeroKeyValue;

    public PrimitiveLongIntMap(int expectedEntries, int defaultValue) {
      int capacity = nextPowerOfTwoCapacity(expectedEntries);
      this.keys = new long[capacity];
      this.values = new int[capacity];
      this.mask = capacity - 1;
      this.defaultValue = defaultValue;
      this.zeroKeyValue = defaultValue;
    }

    public void put(long key, int value) {
      if (key == 0L) {
        hasZeroKey = true;
        zeroKeyValue = value;
        return;
      }
      int pos = mixKeyHash(key) & mask;
      while (true) {
        long existing = keys[pos];
        if (existing == 0L || existing == key) {
          keys[pos] = key;
          values[pos] = value;
          return;
        }
        pos = (pos + 1) & mask;
      }
    }

    public int getOrDefault(long key) {
      if (key == 0L) {
        return hasZeroKey ? zeroKeyValue : defaultValue;
      }
      int pos = mixKeyHash(key) & mask;
      while (true) {
        long existing = keys[pos];
        if (existing == key) {
          return values[pos];
        }
        if (existing == 0L) {
          return defaultValue;
        }
        pos = (pos + 1) & mask;
      }
    }
  }

  /** Unboxed {@code long -> V} open-addressing hash map avoiding {@link Long} key autoboxing. */
  public static final class PrimitiveLongObjectMap<V> {
    private final long[] keys;
    private final Object[] values;
    private final int mask;

    public PrimitiveLongObjectMap(int expectedEntries) {
      int capacity = nextPowerOfTwoCapacity(expectedEntries);
      this.keys = new long[capacity];
      this.values = new Object[capacity];
      this.mask = capacity - 1;
    }

    public void put(long key, V value) {
      Objects.requireNonNull(value, "value");
      int pos = mixKeyHash(key) & mask;
      while (true) {
        Object existingVal = values[pos];
        if (existingVal == null || keys[pos] == key) {
          keys[pos] = key;
          values[pos] = value;
          return;
        }
        pos = (pos + 1) & mask;
      }
    }

    @SuppressWarnings("unchecked")
    public V get(long key) {
      int pos = mixKeyHash(key) & mask;
      while (true) {
        Object existingVal = values[pos];
        if (existingVal == null) {
          return null;
        }
        if (keys[pos] == key) {
          return (V) existingVal;
        }
        pos = (pos + 1) & mask;
      }
    }
  }

  // ===========================================================================
  // Semantic Domain Records & Unboxed Merchant Policy Catalog
  // ===========================================================================

  public record MerchantPolicy(
      long merchantId,
      int scaExemptionLimitCents,
      int negotiatedDiscountBps,
      int maxRiskScore,
      RegionCode merchantRegion,
      boolean autoCapture) {}

  /** Read-only merchant policy catalog backed by an unboxed {@link PrimitiveLongObjectMap}. */
  public static final class MerchantPolicyCatalog {
    private final PrimitiveLongObjectMap<MerchantPolicy> policies;
    private final MerchantPolicy fallbackPolicy;

    public MerchantPolicyCatalog(
        PrimitiveLongObjectMap<MerchantPolicy> policies, MerchantPolicy fallbackPolicy) {
      this.policies = policies;
      this.fallbackPolicy = fallbackPolicy;
    }

    public MerchantPolicy findOrFallback(long merchantId) {
      MerchantPolicy found = policies.get(merchantId);
      return found != null ? found : fallbackPolicy;
    }
  }

  public record RailEvaluationRequest(
      long intentId,
      long merchantId,
      long eventEpochS,
      int amountCents,
      int riskScore,
      int attemptCount,
      RegionCode issuerRegion,
      MerchantPolicy merchantPolicy) {}

  public record RailEvaluationResult(
      RailVerdict verdict,
      int feeCents,
      int netMerchantCents,
      int settlementDays,
      ReasonCode declineReason,
      long referenceToken) {
    /** Semantic factory for declined evaluations avoiding positional zero literals. */
    public static RailEvaluationResult declined(ReasonCode reason) {
      return new RailEvaluationResult(RailVerdict.DECLINE, 0, 0, 0, reason, 0L);
    }
  }

  /** Cohesive input record for deterministic rail reference token synthesis. */
  public record RailTokenInput(long intentId, long eventEpochS, int attemptCount, long railSalt) {}

  /** Cohesive configuration record for building deterministic payment workloads. */
  public record WorkloadBuildConfig(int totalIntents, int sliceCount, long seed) {
    public static WorkloadBuildConfig productionScale() {
      return new WorkloadBuildConfig(
          SCALE_INTENT_COUNT, TASK_SLICE_COUNT, DEFAULT_PAYMENT_DATASET_SEED);
    }
  }

  /** Mutable accumulator for zero-allocation hot-loop ledger tallying per task slice. */
  public static final class LedgerSummaryAccumulator {
    public long totalAuthorizedCents;
    public long totalCapturedCents;
    public long totalSettledNetCents;
    public long totalFeeCents;
    public long totalRefundedCents;
    public long rejectedIllegalTransitions;
    public long stateAuditChecksum;
    public final long[] finalStateCounts = new long[PAYMENT_STATE_COUNT];

    public void mergeFrom(LedgerSummaryAccumulator other) {
      totalAuthorizedCents += other.totalAuthorizedCents;
      totalCapturedCents += other.totalCapturedCents;
      totalSettledNetCents += other.totalSettledNetCents;
      totalFeeCents += other.totalFeeCents;
      totalRefundedCents += other.totalRefundedCents;
      rejectedIllegalTransitions += other.rejectedIllegalTransitions;
      stateAuditChecksum ^= other.stateAuditChecksum;
      for (int i = 0; i < PAYMENT_STATE_COUNT; i++) {
        finalStateCounts[i] += other.finalStateCounts[i];
      }
    }

    public PaymentLedgerSummary toImmutable() {
      return new PaymentLedgerSummary(
          totalAuthorizedCents,
          totalCapturedCents,
          totalSettledNetCents,
          totalFeeCents,
          totalRefundedCents,
          rejectedIllegalTransitions,
          stateAuditChecksum,
          Arrays.copyOf(finalStateCounts, finalStateCounts.length));
    }
  }

  public record PaymentLedgerSummary(
      long totalAuthorizedCents,
      long totalCapturedCents,
      long totalSettledNetCents,
      long totalFeeCents,
      long totalRefundedCents,
      long rejectedIllegalTransitions,
      long stateAuditChecksum,
      long[] finalStateCounts) {

    @Override
    public boolean equals(Object obj) {
      if (this == obj) {
        return true;
      }
      if (!(obj instanceof PaymentLedgerSummary other)) {
        return false;
      }
      return totalAuthorizedCents == other.totalAuthorizedCents
          && totalCapturedCents == other.totalCapturedCents
          && totalSettledNetCents == other.totalSettledNetCents
          && totalFeeCents == other.totalFeeCents
          && totalRefundedCents == other.totalRefundedCents
          && rejectedIllegalTransitions == other.rejectedIllegalTransitions
          && stateAuditChecksum == other.stateAuditChecksum
          && Arrays.equals(finalStateCounts, other.finalStateCounts);
    }

    @Override
    public int hashCode() {
      int result = Long.hashCode(totalAuthorizedCents);
      result = HASH_CODE_MULTIPLIER * result + Long.hashCode(totalCapturedCents);
      result = HASH_CODE_MULTIPLIER * result + Long.hashCode(totalSettledNetCents);
      result = HASH_CODE_MULTIPLIER * result + Long.hashCode(totalFeeCents);
      result = HASH_CODE_MULTIPLIER * result + Long.hashCode(totalRefundedCents);
      result = HASH_CODE_MULTIPLIER * result + Long.hashCode(rejectedIllegalTransitions);
      result = HASH_CODE_MULTIPLIER * result + Long.hashCode(stateAuditChecksum);
      result = HASH_CODE_MULTIPLIER * result + Arrays.hashCode(finalStateCounts);
      return result;
    }
  }

  // ===========================================================================
  // Pure Authoritative Payment Rail Rules (Matching C++ payment_rail_rules.h)
  // ===========================================================================

  public static long computeRailReferenceToken(RailTokenInput in) {
    long z =
        (in.intentId() ^ in.railSalt()) + in.eventEpochS() * SPLITMIX_GAMMA + in.attemptCount();
    z = (z ^ (z >>> SPLITMIX_SHIFT_1)) * SPLITMIX_MUL_1;
    z = (z ^ (z >>> SPLITMIX_SHIFT_2)) * SPLITMIX_MUL_2;
    z = z ^ (z >>> SPLITMIX_SHIFT_3);
    return z == 0L ? NON_ZERO_TOKEN_FALLBACK : z;
  }

  public static int computeBpsFeeCents(int amountCents, int rateBps) {
    return (int) ((Integer.toUnsignedLong(amountCents) * rateBps) / BASIS_POINTS_SCALE);
  }

  public static RailEvaluationResult evaluateCard3dsRule(RailEvaluationRequest req) {
    if (req.riskScore() > req.merchantPolicy().maxRiskScore()) {
      return RailEvaluationResult.declined(ReasonCode.RISK_THRESHOLD_EXCEEDED);
    }
    int effectiveBps =
        req.merchantPolicy().negotiatedDiscountBps() < CARD_BASE_RATE_BPS
            ? CARD_BASE_RATE_BPS - req.merchantPolicy().negotiatedDiscountBps()
            : CARD_MIN_RATE_BPS;
    effectiveBps = Math.max(effectiveBps, CARD_MIN_RATE_BPS);
    if (req.issuerRegion() != req.merchantPolicy().merchantRegion()) {
      effectiveBps += CARD_CROSS_BORDER_SURCHARGE_BPS;
    }
    int feeCents =
        Math.min(
            computeBpsFeeCents(req.amountCents(), effectiveBps) + CARD_FIXED_FEE_CENTS,
            req.amountCents());
    long token =
        computeRailReferenceToken(
            new RailTokenInput(
                req.intentId(), req.eventEpochS(), req.attemptCount(), TOKEN_SALT_CARD));
    boolean scaRegulated =
        req.merchantPolicy().merchantRegion() == RegionCode.EU_PSD2
            || req.merchantPolicy().merchantRegion() == RegionCode.UK;
    boolean needs3ds =
        scaRegulated
            && req.amountCents() > req.merchantPolicy().scaExemptionLimitCents()
            && req.riskScore() >= CARD_TRA_RISK_THRESHOLD;
    return new RailEvaluationResult(
        needs3ds ? RailVerdict.REQUIRE_CUSTOMER_ACTION : RailVerdict.APPROVE_IMMEDIATE,
        feeCents,
        req.amountCents() - feeCents,
        CARD_SETTLEMENT_DAYS,
        ReasonCode.NONE,
        token);
  }

  public static RailEvaluationResult evaluateDigitalWalletRule(RailEvaluationRequest req) {
    int adjustedRisk =
        req.riskScore() > WALLET_BIOMETRIC_RISK_CREDIT
            ? req.riskScore() - WALLET_BIOMETRIC_RISK_CREDIT
            : 0;
    if (adjustedRisk > req.merchantPolicy().maxRiskScore()) {
      return RailEvaluationResult.declined(ReasonCode.RISK_THRESHOLD_EXCEEDED);
    }
    int effectiveBps =
        req.merchantPolicy().negotiatedDiscountBps() < WALLET_BASE_RATE_BPS
            ? WALLET_BASE_RATE_BPS - req.merchantPolicy().negotiatedDiscountBps()
            : WALLET_MIN_RATE_BPS;
    effectiveBps = Math.max(effectiveBps, WALLET_MIN_RATE_BPS);
    int feeCents =
        Math.min(
            computeBpsFeeCents(req.amountCents(), effectiveBps) + WALLET_FIXED_FEE_CENTS,
            req.amountCents());
    long token =
        computeRailReferenceToken(
            new RailTokenInput(
                req.intentId(), req.eventEpochS(), req.attemptCount(), TOKEN_SALT_WALLET));
    return new RailEvaluationResult(
        RailVerdict.APPROVE_IMMEDIATE,
        feeCents,
        req.amountCents() - feeCents,
        WALLET_SETTLEMENT_DAYS,
        ReasonCode.NONE,
        token);
  }

  public static RailEvaluationResult evaluateSepaDebitRule(RailEvaluationRequest req) {
    if (req.amountCents() > SEPA_MAX_MANDATE_AMOUNT_CENTS) {
      return RailEvaluationResult.declined(ReasonCode.MANDATE_LIMIT_EXCEEDED);
    }
    if (req.riskScore() > req.merchantPolicy().maxRiskScore()) {
      return RailEvaluationResult.declined(ReasonCode.RISK_THRESHOLD_EXCEEDED);
    }
    int feeCents =
        Math.clamp(
            computeBpsFeeCents(req.amountCents(), SEPA_RATE_BPS),
            SEPA_MIN_FEE_CENTS,
            SEPA_MAX_FEE_CENTS);
    feeCents = Math.min(feeCents, req.amountCents());
    long token =
        computeRailReferenceToken(
            new RailTokenInput(
                req.intentId(), req.eventEpochS(), req.attemptCount(), TOKEN_SALT_SEPA));
    return new RailEvaluationResult(
        RailVerdict.PENDING_ASYNC_BANK,
        feeCents,
        req.amountCents() - feeCents,
        SEPA_SETTLEMENT_DAYS,
        ReasonCode.NONE,
        token);
  }

  public static RailEvaluationResult evaluateBnplRule(RailEvaluationRequest req) {
    if (req.amountCents() < BNPL_MIN_TICKET_CENTS || req.amountCents() > BNPL_MAX_TICKET_CENTS) {
      return RailEvaluationResult.declined(ReasonCode.TICKET_OUT_OF_BOUNDS);
    }
    int maxBnplRisk =
        req.merchantPolicy().maxRiskScore() > BNPL_STRICTER_RISK_MARGIN
            ? req.merchantPolicy().maxRiskScore() - BNPL_STRICTER_RISK_MARGIN
            : 0;
    if (req.riskScore() > maxBnplRisk) {
      return RailEvaluationResult.declined(ReasonCode.RISK_THRESHOLD_EXCEEDED);
    }
    int halfDiscount = req.merchantPolicy().negotiatedDiscountBps() / BNPL_DISCOUNT_DIVISOR;
    int effectiveBps =
        halfDiscount < BNPL_BASE_RATE_BPS ? BNPL_BASE_RATE_BPS - halfDiscount : BNPL_MIN_RATE_BPS;
    effectiveBps = Math.max(effectiveBps, BNPL_MIN_RATE_BPS);
    int feeCents =
        Math.min(
            computeBpsFeeCents(req.amountCents(), effectiveBps) + BNPL_FIXED_FEE_CENTS,
            req.amountCents());
    long token =
        computeRailReferenceToken(
            new RailTokenInput(
                req.intentId(), req.eventEpochS(), req.attemptCount(), TOKEN_SALT_BNPL));
    return new RailEvaluationResult(
        req.amountCents() >= BNPL_REDIRECT_THRESHOLD_CENTS
            ? RailVerdict.REQUIRE_CUSTOMER_ACTION
            : RailVerdict.APPROVE_IMMEDIATE,
        feeCents,
        req.amountCents() - feeCents,
        BNPL_SETTLEMENT_DAYS,
        ReasonCode.NONE,
        token);
  }

  public static RailEvaluationResult evaluateCorporateInvoiceRule(RailEvaluationRequest req) {
    if (req.amountCents() < INVOICE_MIN_TICKET_CENTS) {
      return RailEvaluationResult.declined(ReasonCode.TICKET_OUT_OF_BOUNDS);
    }
    int allowedRisk = Math.min(req.merchantPolicy().maxRiskScore(), INVOICE_MAX_RISK_SCORE);
    if (req.riskScore() > allowedRisk) {
      return RailEvaluationResult.declined(ReasonCode.RISK_THRESHOLD_EXCEEDED);
    }
    int feeCents =
        Math.min(
            computeBpsFeeCents(req.amountCents(), INVOICE_RATE_BPS) + INVOICE_FIXED_FEE_CENTS,
            INVOICE_MAX_FEE_CENTS);
    feeCents = Math.min(feeCents, req.amountCents());
    long token =
        computeRailReferenceToken(
            new RailTokenInput(
                req.intentId(), req.eventEpochS(), req.attemptCount(), TOKEN_SALT_INVOICE));
    return new RailEvaluationResult(
        RailVerdict.APPROVE_IMMEDIATE,
        feeCents,
        req.amountCents() - feeCents,
        INVOICE_SETTLEMENT_DAYS,
        ReasonCode.NONE,
        token);
  }

  public static RailEvaluationResult evaluateMonolithicRailSwitch(
      PaymentRailId railId, RailEvaluationRequest req) {
    return switch (railId) {
      case CARD_3DS -> evaluateCard3dsRule(req);
      case DIGITAL_WALLET -> evaluateDigitalWalletRule(req);
      case SEPA_BANK_DEBIT -> evaluateSepaDebitRule(req);
      case BNPL_INSTALLMENT -> evaluateBnplRule(req);
      case CORPORATE_INVOICE -> evaluateCorporateInvoiceRule(req);
    };
  }

  // ===========================================================================
  // 1,024-Slice Workload with Real 64-Bit intentId & Unboxed Hash Index
  // ===========================================================================

  /**
   * Independent partition slice ({@code 1,024} slices across {@code 16} cores -> {@code 4,096}
   * intents/slice) storing real {@code long evIntentId} keys and an unboxed {@link
   * PrimitiveLongIntMap} index.
   */
  public static final class SliceWorkload {
    public final int sliceId;
    public final int intentCount;
    public final int eventCount;
    public final long[] intentIds;
    public final int[] initialAmountsCents;
    public final long[] createdEpochsS;
    public final PrimitiveLongIntMap intentIndex;

    // Flat event arrays carrying real 64-bit intent IDs (never pre-indexed array slots).
    public final long[] evIntentId;
    public final int[] evAmountCents;
    public final long[] evMerchantId;
    public final long[] evEpochS;
    public final long[] evExternalRefId;
    public final short[] evRiskScore;
    public final byte[] evType;
    public final byte[] evRailId;
    public final byte[] evIssuerRegion;
    public final byte[] evProviderApproved;
    public final byte[] evReason;

    public SliceWorkload(int sliceId, int intentCount) {
      this.sliceId = sliceId;
      this.intentCount = intentCount;
      this.eventCount = intentCount * LIFECYCLE_WAVE_COUNT;
      this.intentIds = new long[intentCount];
      this.initialAmountsCents = new int[intentCount];
      this.createdEpochsS = new long[intentCount];
      this.intentIndex = new PrimitiveLongIntMap(intentCount, MISSING_SLOT_INDEX);
      this.evIntentId = new long[eventCount];
      this.evAmountCents = new int[eventCount];
      this.evMerchantId = new long[eventCount];
      this.evEpochS = new long[eventCount];
      this.evExternalRefId = new long[eventCount];
      this.evRiskScore = new short[eventCount];
      this.evType = new byte[eventCount];
      this.evRailId = new byte[eventCount];
      this.evIssuerRegion = new byte[eventCount];
      this.evProviderApproved = new byte[eventCount];
      this.evReason = new byte[eventCount];
    }
  }

  public record PaymentWorkload(int totalIntents, int totalEvents, SliceWorkload[] slices) {}

  private static final class SplitMix64 {
    private long state;

    SplitMix64(long seed) {
      this.state = seed;
    }

    long next() {
      state += SPLITMIX_GAMMA;
      long z = state;
      z = (z ^ (z >>> SPLITMIX_SHIFT_1)) * SPLITMIX_MUL_1;
      z = (z ^ (z >>> SPLITMIX_SHIFT_2)) * SPLITMIX_MUL_2;
      return z ^ (z >>> SPLITMIX_SHIFT_3);
    }
  }

  public static MerchantPolicyCatalog buildMerchantPolicyCatalog() {
    PrimitiveLongObjectMap<MerchantPolicy> map =
        new PrimitiveLongObjectMap<>(MERCHANT_CATALOG_SIZE);
    MerchantPolicy fallback =
        new MerchantPolicy(
            0L,
            FALLBACK_SCA_EXEMPTION_CENTS,
            FALLBACK_NEGOTIATED_DISCOUNT_BPS,
            FALLBACK_MAX_RISK_SCORE,
            RegionCode.US,
            false);
    for (int i = 1; i <= MERCHANT_CATALOG_SIZE; i++) {
      long mid = i;
      int sca = SCA_EXEMPTION_BASE_CENTS + (i % SCA_EXEMPTION_BUCKETS) * SCA_EXEMPTION_STEP_CENTS;
      int discount = (i * DISCOUNT_PRIME_STEP) % (MAX_NEGOTIATED_DISCOUNT_BPS + 1);
      int maxRisk = BASE_MERCHANT_MAX_RISK + ((i * RISK_PRIME_STEP) % (MERCHANT_MAX_RISK_SPAN + 1));
      RegionCode region = RegionCode.VALUES[i % REGION_COUNT];
      boolean autoCapture = (i % AUTO_CAPTURE_MERCHANT_MOD) == 0;
      map.put(mid, new MerchantPolicy(mid, sca, discount, maxRisk, region, autoCapture));
    }
    return new MerchantPolicyCatalog(map, fallback);
  }

  private record PermutationQuery(int step, int intentsPerSlice, long stride, long offset) {}

  private static int permuteIndex(PermutationQuery q) {
    boolean isPow2 = (q.intentsPerSlice() & (q.intentsPerSlice() - 1)) == 0;
    if (isPow2) {
      return (int) ((q.step() * q.stride() + q.offset()) & (q.intentsPerSlice() - 1));
    }
    return (int)
        Long.remainderUnsigned(
            q.step() * FALLBACK_COPRIME_STRIDE + q.offset(), q.intentsPerSlice());
  }

  public static PaymentWorkload buildPaymentWorkload(WorkloadBuildConfig config) {
    int safeSlices = Math.max(1, config.sliceCount());
    int intentsPerSlice = config.totalIntents() / safeSlices;
    SliceWorkload[] slices = new SliceWorkload[safeSlices];
    MerchantPolicyCatalog catalog = buildMerchantPolicyCatalog();

    for (int s = 0; s < safeSlices; s++) {
      SliceWorkload slice = new SliceWorkload(s, intentsPerSlice);
      long[] intentMerchants = new long[intentsPerSlice];
      byte[] intentRails = new byte[intentsPerSlice];
      byte[] intentIssuerRegions = new byte[intentsPerSlice];
      short[] intentRisks = new short[intentsPerSlice];
      byte[] wave1Verdicts = new byte[intentsPerSlice];
      boolean[] wave1AutoCaptured = new boolean[intentsPerSlice];

      SplitMix64 rng = new SplitMix64(config.seed() ^ ((s + 1L) * SPLITMIX_GAMMA));

      for (int i = 0; i < intentsPerSlice; i++) {
        long r1 = rng.next();
        long r2 = rng.next();
        long rawId = (((long) (s + 1)) << SHIFT_SLICE_ID_BITS) | Integer.toUnsignedLong(i + 1);
        long intentId = rawId ^ ((r1 & INTENT_ID_SALT_MASK) << SHIFT_INTENT_ID_SALT);

        long mPct = Long.remainderUnsigned(r1, PERCENT_SCALE);
        long merchantId;
        if (mPct < ZIPF_HOT_MERCHANT_PCT) {
          merchantId =
              ZIPF_HOT_MERCHANT_START
                  + Long.remainderUnsigned(r1 >>> SHIFT_SUB_BUCKET, ZIPF_HOT_MERCHANT_COUNT);
        } else if (mPct < ZIPF_WARM_MERCHANT_PCT) {
          merchantId =
              ZIPF_WARM_MERCHANT_START
                  + Long.remainderUnsigned(r1 >>> SHIFT_SUB_BUCKET, ZIPF_WARM_MERCHANT_COUNT);
        } else {
          merchantId =
              ZIPF_COLD_MERCHANT_START
                  + Long.remainderUnsigned(r1 >>> SHIFT_SUB_BUCKET, ZIPF_COLD_MERCHANT_COUNT);
        }

        long railPct = Long.remainderUnsigned(r1 >>> SHIFT_RAIL_SELECT, PERCENT_SCALE);
        byte railOrdinal;
        if (railPct < RAIL_CUTOFF_CARD_PCT) {
          railOrdinal = (byte) PaymentRailId.CARD_3DS.ordinal();
        } else if (railPct < RAIL_CUTOFF_WALLET_PCT) {
          railOrdinal = (byte) PaymentRailId.DIGITAL_WALLET.ordinal();
        } else if (railPct < RAIL_CUTOFF_SEPA_PCT) {
          railOrdinal = (byte) PaymentRailId.SEPA_BANK_DEBIT.ordinal();
        } else if (railPct < RAIL_CUTOFF_BNPL_PCT) {
          railOrdinal = (byte) PaymentRailId.BNPL_INSTALLMENT.ordinal();
        } else {
          railOrdinal = (byte) PaymentRailId.CORPORATE_INVOICE.ordinal();
        }

        long amtPct = Long.remainderUnsigned(r2, PERCENT_SCALE);
        int amountCents;
        if (amtPct < SMALL_TICKET_CUTOFF_PCT) {
          amountCents =
              SMALL_TICKET_MIN_CENTS
                  + (int) Long.remainderUnsigned(r2 >>> SHIFT_SUB_BUCKET, SMALL_TICKET_SPAN_CENTS);
        } else if (amtPct < MEDIUM_TICKET_CUTOFF_PCT) {
          amountCents =
              MEDIUM_TICKET_MIN_CENTS
                  + (int) Long.remainderUnsigned(r2 >>> SHIFT_SUB_BUCKET, MEDIUM_TICKET_SPAN_CENTS);
        } else {
          amountCents =
              LARGE_TICKET_MIN_CENTS
                  + (int) Long.remainderUnsigned(r2 >>> SHIFT_SUB_BUCKET, LARGE_TICKET_SPAN_CENTS);
        }

        short riskScore =
            (short) Long.remainderUnsigned(r2 >>> SHIFT_RISK_SCORE, MAX_RISK_SCORE_VALUE + 1L);
        byte issuerRegion = (byte) Long.remainderUnsigned(r2 >>> SHIFT_ISSUER_REGION, REGION_COUNT);
        long createdEpoch =
            BASE_EPOCH_SECONDS
                + Long.remainderUnsigned(
                    r1 >>> SHIFT_CREATED_OFFSET, CREATED_JITTER_WINDOW_SECONDS);

        slice.intentIds[i] = intentId;
        slice.initialAmountsCents[i] = amountCents;
        slice.createdEpochsS[i] = createdEpoch;
        slice.intentIndex.put(intentId, i);
        intentMerchants[i] = merchantId;
        intentRails[i] = railOrdinal;
        intentIssuerRegions[i] = issuerRegion;
        intentRisks[i] = riskScore;
      }

      int outPos = 0;

      // Wave 1: ConfirmPayment across all intents in interleaved order
      for (int step = 0; step < intentsPerSlice; step++) {
        int idx =
            permuteIndex(
                new PermutationQuery(
                    step, intentsPerSlice, WAVE_PERMUTATION_STRIDE_0, WAVE_OFFSET_STEP));
        long r = rng.next();
        long ts =
            slice.createdEpochsS[idx]
                + WAVE1_OFFSET_MIN_S
                + Long.remainderUnsigned(r, WAVE1_OFFSET_SPAN_S);

        slice.evIntentId[outPos] = slice.intentIds[idx];
        slice.evAmountCents[outPos] = slice.initialAmountsCents[idx];
        slice.evMerchantId[outPos] = intentMerchants[idx];
        slice.evEpochS[outPos] = ts;
        slice.evExternalRefId[outPos] = r | NON_ZERO_REF_BIT;
        slice.evRiskScore[outPos] = intentRisks[idx];
        slice.evType[outPos] = (byte) PaymentEventType.CONFIRM_PAYMENT.ordinal();
        slice.evRailId[outPos] = intentRails[idx];
        slice.evIssuerRegion[outPos] = intentIssuerRegions[idx];
        slice.evProviderApproved[outPos] = APPROVED_FLAG_BYTE;
        slice.evReason[outPos] = (byte) ReasonCode.NONE.ordinal();

        MerchantPolicy policy = catalog.findOrFallback(intentMerchants[idx]);
        RailEvaluationRequest probe =
            new RailEvaluationRequest(
                slice.intentIds[idx],
                intentMerchants[idx],
                ts,
                slice.initialAmountsCents[idx],
                intentRisks[idx],
                INITIAL_CONFIRMATION_ATTEMPT,
                RegionCode.VALUES[intentIssuerRegions[idx]],
                policy);
        RailVerdict verdict =
            evaluateMonolithicRailSwitch(PaymentRailId.VALUES[intentRails[idx]], probe).verdict();
        wave1Verdicts[idx] = (byte) verdict.ordinal();
        wave1AutoCaptured[idx] = (verdict == RailVerdict.APPROVE_IMMEDIATE) && policy.autoCapture();
        outPos++;
      }

      // Wave 2: Async 3DS, SEPA webhooks, decline retries, cancels & duplicates
      for (int step = 0; step < intentsPerSlice; step++) {
        int idx =
            permuteIndex(
                new PermutationQuery(
                    step,
                    intentsPerSlice,
                    WAVE_PERMUTATION_STRIDE_1,
                    WAVE_OFFSET_STEP * WAVE2_OFFSET_MULTIPLIER));
        long r = rng.next();
        long ts =
            slice.createdEpochsS[idx]
                + WAVE2_OFFSET_MIN_S
                + Long.remainderUnsigned(r, WAVE2_OFFSET_SPAN_S);
        long roll = Long.remainderUnsigned(r >>> SHIFT_WAVE_ROLL, PERCENT_SCALE);

        slice.evIntentId[outPos] = slice.intentIds[idx];
        slice.evAmountCents[outPos] = slice.initialAmountsCents[idx];
        slice.evMerchantId[outPos] = intentMerchants[idx];
        slice.evEpochS[outPos] = ts;
        slice.evExternalRefId[outPos] = r | NON_ZERO_REF_BIT;
        slice.evRiskScore[outPos] = intentRisks[idx];
        slice.evRailId[outPos] = intentRails[idx];
        slice.evIssuerRegion[outPos] = intentIssuerRegions[idx];
        slice.evProviderApproved[outPos] = 0;
        slice.evReason[outPos] = (byte) ReasonCode.NONE.ordinal();

        RailVerdict w1 = RailVerdict.VALUES[wave1Verdicts[idx]];
        switch (w1) {
          case REQUIRE_CUSTOMER_ACTION -> {
            if (roll < WAVE2_CUSTOMER_CANCEL_PCT) {
              slice.evType[outPos] = (byte) PaymentEventType.CANCEL_INTENT.ordinal();
              slice.evReason[outPos] = (byte) ReasonCode.CUSTOMER_ABANDONED.ordinal();
            } else {
              slice.evType[outPos] = (byte) PaymentEventType.COMPLETE_CUSTOMER_ACTION.ordinal();
              slice.evProviderApproved[outPos] =
                  Long.remainderUnsigned(r >>> SHIFT_RAIL_SELECT, PERCENT_SCALE)
                          < WAVE2_ACTION_APPROVE_PCT
                      ? APPROVED_FLAG_BYTE
                      : REJECTED_FLAG_BYTE;
            }
          }
          case PENDING_ASYNC_BANK -> {
            slice.evType[outPos] = (byte) PaymentEventType.PROVIDER_AUTH_WEBHOOK.ordinal();
            slice.evProviderApproved[outPos] =
                Long.remainderUnsigned(r >>> SHIFT_RAIL_SELECT, PERCENT_SCALE)
                        < WAVE2_BANK_APPROVE_PCT
                    ? APPROVED_FLAG_BYTE
                    : REJECTED_FLAG_BYTE;
          }
          case DECLINE -> {
            if (roll < WAVE2_CUSTOMER_CANCEL_PCT) {
              slice.evType[outPos] = (byte) PaymentEventType.CANCEL_INTENT.ordinal();
              slice.evReason[outPos] = (byte) ReasonCode.CUSTOMER_ABANDONED.ordinal();
            } else {
              slice.evType[outPos] = (byte) PaymentEventType.CONFIRM_PAYMENT.ordinal();
              slice.evRailId[outPos] = (byte) PaymentRailId.DIGITAL_WALLET.ordinal();
              slice.evRiskScore[outPos] =
                  intentRisks[idx] > RETRY_RISK_REDUCTION
                      ? (short) (intentRisks[idx] - RETRY_RISK_REDUCTION)
                      : 0;
            }
          }
          case APPROVE_IMMEDIATE -> {
            if (roll < WAVE2_DUPLICATE_CONFIRM_PCT) {
              slice.evType[outPos] = (byte) PaymentEventType.CONFIRM_PAYMENT.ordinal();
            } else if (roll < WAVE2_DUPLICATE_CONFIRM_PCT + WAVE2_CUSTOMER_CANCEL_PCT) {
              slice.evType[outPos] = (byte) PaymentEventType.CANCEL_INTENT.ordinal();
              slice.evReason[outPos] = (byte) ReasonCode.MERCHANT_REQUESTED_VOID.ordinal();
            } else {
              slice.evType[outPos] =
                  (byte)
                      (wave1AutoCaptured[idx]
                          ? PaymentEventType.SETTLE_BATCH.ordinal()
                          : PaymentEventType.CAPTURE_FUNDS.ordinal());
            }
          }
        }
        outPos++;
      }

      // Wave 3: Capture manual holds / settle auto-captured + ~3% illegal cancel races
      for (int step = 0; step < intentsPerSlice; step++) {
        int idx =
            permuteIndex(
                new PermutationQuery(
                    step,
                    intentsPerSlice,
                    WAVE_PERMUTATION_STRIDE_2,
                    WAVE_OFFSET_STEP * WAVE3_OFFSET_MULTIPLIER));
        long r = rng.next();
        long ts =
            slice.createdEpochsS[idx]
                + WAVE3_OFFSET_MIN_S
                + Long.remainderUnsigned(r, WAVE3_OFFSET_SPAN_S);
        long roll = Long.remainderUnsigned(r >>> SHIFT_WAVE_ROLL, PERCENT_SCALE);

        slice.evIntentId[outPos] = slice.intentIds[idx];
        slice.evAmountCents[outPos] = slice.initialAmountsCents[idx];
        slice.evMerchantId[outPos] = intentMerchants[idx];
        slice.evEpochS[outPos] = ts;
        slice.evExternalRefId[outPos] = r | NON_ZERO_REF_BIT;
        slice.evRiskScore[outPos] = intentRisks[idx];
        slice.evRailId[outPos] = intentRails[idx];
        slice.evIssuerRegion[outPos] = intentIssuerRegions[idx];
        slice.evProviderApproved[outPos] = 0;
        slice.evType[outPos] =
            (byte)
                (roll < WAVE3_ILLEGAL_RACE_PCT
                    ? PaymentEventType.CANCEL_INTENT.ordinal()
                    : PaymentEventType.CAPTURE_FUNDS.ordinal());
        slice.evReason[outPos] = (byte) ReasonCode.MERCHANT_REQUESTED_VOID.ordinal();
        outPos++;
      }

      // Wave 4: Settlement batches and customer refunds (~14% refunds)
      for (int step = 0; step < intentsPerSlice; step++) {
        int idx =
            permuteIndex(
                new PermutationQuery(
                    step,
                    intentsPerSlice,
                    WAVE_PERMUTATION_STRIDE_3,
                    WAVE_OFFSET_STEP * WAVE4_OFFSET_MULTIPLIER));
        long r = rng.next();
        long ts =
            slice.createdEpochsS[idx]
                + WAVE4_OFFSET_MIN_S
                + Long.remainderUnsigned(r, WAVE4_OFFSET_SPAN_S);
        long roll = Long.remainderUnsigned(r >>> SHIFT_WAVE_ROLL, PERCENT_SCALE);

        slice.evIntentId[outPos] = slice.intentIds[idx];
        slice.evAmountCents[outPos] = slice.initialAmountsCents[idx];
        slice.evMerchantId[outPos] = intentMerchants[idx];
        slice.evEpochS[outPos] = ts;
        slice.evExternalRefId[outPos] = r | NON_ZERO_REF_BIT;
        slice.evRiskScore[outPos] = intentRisks[idx];
        slice.evRailId[outPos] = intentRails[idx];
        slice.evIssuerRegion[outPos] = intentIssuerRegions[idx];
        slice.evProviderApproved[outPos] = 0;
        slice.evReason[outPos] = (byte) ReasonCode.NONE.ordinal();
        if (roll < WAVE4_REFUND_PCT) {
          slice.evType[outPos] = (byte) PaymentEventType.REFUND_PAYMENT.ordinal();
          slice.evReason[outPos] = (byte) ReasonCode.CUSTOMER_REQUESTED_REFUND.ordinal();
        } else if (roll < WAVE4_REFUND_PCT + WAVE4_ILLEGAL_REFUND_PCT) {
          slice.evType[outPos] = (byte) PaymentEventType.CAPTURE_FUNDS.ordinal();
        } else {
          slice.evType[outPos] = (byte) PaymentEventType.SETTLE_BATCH.ordinal();
        }
        outPos++;
      }

      slices[s] = slice;
    }

    int effectiveIntents = intentsPerSlice * safeSlices;
    return new PaymentWorkload(effectiveIntents, effectiveIntents * LIFECYCLE_WAVE_COUNT, slices);
  }
}
