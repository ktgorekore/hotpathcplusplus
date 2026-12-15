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

#ifndef HOTPATH_COMMON_PAYMENT_ORCHESTRATOR_PAYMENT_RAIL_RULES_H_
#define HOTPATH_COMMON_PAYMENT_ORCHESTRATOR_PAYMENT_RAIL_RULES_H_

/**
 * @file payment_rail_rules.h
 * @brief Shared authoritative business rules and SplitMix64 mixing constants
 *        for all five payment rails (zero magic numbers, zero multi-scalar
 *        signatures).
 */

#include <algorithm>
#include <cstdint>

#include "common/payment_orchestrator/payment_orchestrator.h"

namespace hotpath::episode22 {

// =============================================================================
// Named SplitMix64 & Audit Fingerprint Constants (Zero Magic Numbers)
// =============================================================================

inline constexpr uint64_t kSplitMixGamma = 0x9E3779B97F4A7C15ULL;
inline constexpr uint64_t kSplitMixMul1 = 0xBF58476D1CE4E5B9ULL;
inline constexpr uint64_t kSplitMixMul2 = 0x94D049BB133111EBULL;
inline constexpr int kSplitMixShift1 = 30;
inline constexpr int kSplitMixShift2 = 27;
inline constexpr int kSplitMixShift3 = 31;

inline constexpr int kAuditShiftAmount = 17;
inline constexpr int kAuditShiftFee = 11;
inline constexpr int kAuditShiftAttempt = 9;
inline constexpr int kAuditShiftActionAttempt = 7;
inline constexpr int kAuditShiftReason = 5;
inline constexpr int kAuditShiftSettleDays = 3;

// =============================================================================
// Named Payment Rail Fee, Risk & Settlement Rule Constants (Zero Magic Numbers)
// =============================================================================

// Card + 3DS (PSD2 / SCA)
inline constexpr uint32_t kCardBaseRateBps = 290;
inline constexpr uint32_t kCardMinRateBps = 140;
inline constexpr uint32_t kCardCrossBorderSurchargeBps = 100;
inline constexpr uint32_t kCardFixedFeeCents = 30;
inline constexpr uint16_t kCardTraRiskThreshold = 320;
inline constexpr uint8_t kCardSettlementDays = 2;

// Digital Wallet (Apple Pay / Google Pay biometric token)
inline constexpr uint32_t kWalletBaseRateBps = 245;
inline constexpr uint32_t kWalletMinRateBps = 120;
inline constexpr uint32_t kWalletFixedFeeCents = 25;
inline constexpr uint16_t kWalletBiometricRiskCredit = 120;
inline constexpr uint8_t kWalletSettlementDays = 1;

// SEPA / ACH Direct Bank Debit
inline constexpr uint32_t kSepaRateBps = 80;
inline constexpr uint32_t kSepaMinFeeCents = 20;
inline constexpr uint32_t kSepaMaxFeeCents = 500;
inline constexpr uint32_t kSepaMaxMandateAmountCents = 1'000'000;
inline constexpr uint8_t kSepaSettlementDays = 3;

// BNPL 4-Installment Plan (Klarna / Affirm style)
inline constexpr uint32_t kBnplBaseRateBps = 499;
inline constexpr uint32_t kBnplMinRateBps = 300;
inline constexpr uint32_t kBnplFixedFeeCents = 30;
inline constexpr uint32_t kBnplMinTicketCents = 3'500;
inline constexpr uint32_t kBnplMaxTicketCents = 250'000;
inline constexpr uint32_t kBnplRedirectThresholdCents = 20'000;
inline constexpr uint16_t kBnplDiscountDivisor = 2;
inline constexpr uint16_t kBnplStricterRiskMargin = 150;
inline constexpr uint8_t kBnplSettlementDays = 1;

// Corporate B2B Net-30 Invoice
inline constexpr uint32_t kInvoiceRateBps = 50;
inline constexpr uint32_t kInvoiceFixedFeeCents = 100;
inline constexpr uint32_t kInvoiceMaxFeeCents = 2'500;
inline constexpr uint32_t kInvoiceMinTicketCents = 10'000;
inline constexpr uint16_t kInvoiceMaxRiskScore = 600;
inline constexpr uint8_t kInvoiceSettlementDays = 30;

// Deterministic domain salts for provider auth/challenge/mandate tokens
inline constexpr uint64_t kTokenSaltCard = 0x4341524400000001ULL;
inline constexpr uint64_t kTokenSaltWallet = 0x57414C4C00000002ULL;
inline constexpr uint64_t kTokenSaltSepa = 0x5345504100000003ULL;
inline constexpr uint64_t kTokenSaltBnpl = 0x424E504C00000004ULL;
inline constexpr uint64_t kTokenSaltInvoice = 0x494E564300000005ULL;
inline constexpr uint64_t kFallbackNonZeroToken = 1ULL;

/** @brief Semantic input struct for deterministic provider reference tokens. */
struct RailTokenInput {
  uint64_t intent_id = 0;
  int64_t event_epoch_s = 0;
  uint8_t attempt_count = 0;
  uint64_t rail_salt = 0;
};

/**
 * @brief Computes a deterministic non-zero reference token for provider auth,
 *        3DS challenges, or bank mandates.
 * @param in Cohesive token synthesis inputs (`intent_id`, timestamp, attempt,
 *        and per-rail domain salt).
 * @return Non-zero 64-bit SplitMix64 reference token.
 */
inline uint64_t ComputeRailReferenceToken(const RailTokenInput& in) noexcept {
  uint64_t z = (in.intent_id ^ in.rail_salt) +
               static_cast<uint64_t>(in.event_epoch_s) * kSplitMixGamma +
               static_cast<uint64_t>(in.attempt_count);
  z = (z ^ (z >> kSplitMixShift1)) * kSplitMixMul1;
  z = (z ^ (z >> kSplitMixShift2)) * kSplitMixMul2;
  z = z ^ (z >> kSplitMixShift3);
  return z == 0 ? kFallbackNonZeroToken : z;
}

/**
 * @brief Computes percentage basis-point fee safely in 64-bit integer math.
 * @param amount_cents Gross payment amount in minor currency units (cents).
 * @param rate_bps Fee rate in basis points (`10,000 bps = 100%`).
 * @return Calculated percentage fee component in cents.
 */
inline uint32_t ComputeBpsFeeCents(uint32_t amount_cents,
                                   uint32_t rate_bps) noexcept {
  return static_cast<uint32_t>(
      (static_cast<uint64_t>(amount_cents) * rate_bps) / kBasisPointsScale);
}

/**
 * @brief Pure domain rule for Card + PSD2 3DS payments.
 * @param req Semantic rail evaluation request and merchant policy.
 * @return Verdict (`ApproveImmediate`, `RequireCustomerAction`, or `Decline`),
 *         clamped processing fee, settlement horizon, and reference token.
 */
inline RailEvaluationResult EvaluateCard3dsRule(
    const RailEvaluationRequest& req) noexcept {
  RailEvaluationResult out{};
  if (req.risk_score > req.merchant_policy.max_risk_score) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kRiskThresholdExceeded;
    return out;
  }

  uint32_t effective_bps =
      req.merchant_policy.negotiated_discount_bps < kCardBaseRateBps
          ? kCardBaseRateBps - req.merchant_policy.negotiated_discount_bps
          : kCardMinRateBps;
  effective_bps = std::max(effective_bps, kCardMinRateBps);
  if (req.issuer_region != req.merchant_policy.merchant_region) {
    effective_bps += kCardCrossBorderSurchargeBps;
  }

  const uint32_t fee_cents =
      ComputeBpsFeeCents(req.amount_cents, effective_bps) + kCardFixedFeeCents;
  const uint32_t clamped_fee = std::min(fee_cents, req.amount_cents);
  out.fee_cents = clamped_fee;
  out.net_merchant_cents = req.amount_cents - clamped_fee;
  out.settlement_days = kCardSettlementDays;
  out.reference_token = ComputeRailReferenceToken(RailTokenInput{
      .intent_id = req.intent_id,
      .event_epoch_s = req.event_epoch_s,
      .attempt_count = req.attempt_count,
      .rail_salt = kTokenSaltCard,
  });

  const bool sca_regulated_region =
      req.merchant_policy.merchant_region == RegionCode::kEuPsd2 ||
      req.merchant_policy.merchant_region == RegionCode::kUk;
  const bool needs_3ds =
      sca_regulated_region &&
      req.amount_cents > req.merchant_policy.sca_exemption_limit_cents &&
      req.risk_score >= kCardTraRiskThreshold;
  out.verdict = needs_3ds ? RailVerdict::kRequireCustomerAction
                          : RailVerdict::kApproveImmediate;
  return out;
}

/**
 * @brief Pure domain rule for tokenized Digital Wallet (Apple/Google Pay).
 * @param req Semantic rail evaluation request and merchant policy.
 * @return Immediate approval or risk decline with biometric risk credit
 * applied.
 */
inline RailEvaluationResult EvaluateDigitalWalletRule(
    const RailEvaluationRequest& req) noexcept {
  RailEvaluationResult out{};
  const uint16_t adjusted_risk =
      req.risk_score > kWalletBiometricRiskCredit
          ? static_cast<uint16_t>(req.risk_score - kWalletBiometricRiskCredit)
          : 0;
  if (adjusted_risk > req.merchant_policy.max_risk_score) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kRiskThresholdExceeded;
    return out;
  }

  uint32_t effective_bps =
      req.merchant_policy.negotiated_discount_bps < kWalletBaseRateBps
          ? kWalletBaseRateBps - req.merchant_policy.negotiated_discount_bps
          : kWalletMinRateBps;
  effective_bps = std::max(effective_bps, kWalletMinRateBps);

  const uint32_t fee_cents =
      ComputeBpsFeeCents(req.amount_cents, effective_bps) +
      kWalletFixedFeeCents;
  const uint32_t clamped_fee = std::min(fee_cents, req.amount_cents);
  out.fee_cents = clamped_fee;
  out.net_merchant_cents = req.amount_cents - clamped_fee;
  out.settlement_days = kWalletSettlementDays;
  out.reference_token = ComputeRailReferenceToken(RailTokenInput{
      .intent_id = req.intent_id,
      .event_epoch_s = req.event_epoch_s,
      .attempt_count = req.attempt_count,
      .rail_salt = kTokenSaltWallet,
  });
  out.verdict = RailVerdict::kApproveImmediate;
  return out;
}

/**
 * @brief Pure domain rule for SEPA / ACH Direct Bank Debit.
 * @param req Semantic rail evaluation request and merchant policy.
 * @return Asynchronous bank-pending verdict or mandate/risk decline.
 */
inline RailEvaluationResult EvaluateSepaDebitRule(
    const RailEvaluationRequest& req) noexcept {
  RailEvaluationResult out{};
  if (req.amount_cents > kSepaMaxMandateAmountCents) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kMandateLimitExceeded;
    return out;
  }
  if (req.risk_score > req.merchant_policy.max_risk_score) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kRiskThresholdExceeded;
    return out;
  }

  uint32_t fee_cents = ComputeBpsFeeCents(req.amount_cents, kSepaRateBps);
  fee_cents = std::clamp(fee_cents, kSepaMinFeeCents, kSepaMaxFeeCents);
  const uint32_t clamped_fee = std::min(fee_cents, req.amount_cents);
  out.fee_cents = clamped_fee;
  out.net_merchant_cents = req.amount_cents - clamped_fee;
  out.settlement_days = kSepaSettlementDays;
  out.reference_token = ComputeRailReferenceToken(RailTokenInput{
      .intent_id = req.intent_id,
      .event_epoch_s = req.event_epoch_s,
      .attempt_count = req.attempt_count,
      .rail_salt = kTokenSaltSepa,
  });
  out.verdict = RailVerdict::kPendingAsyncBank;
  return out;
}

/**
 * @brief Pure domain rule for BNPL 4-installment financing.
 * @param req Semantic rail evaluation request and merchant policy.
 * @return Immediate approval, redirect action for high tickets, or decline.
 */
inline RailEvaluationResult EvaluateBnplRule(
    const RailEvaluationRequest& req) noexcept {
  RailEvaluationResult out{};
  if (req.amount_cents < kBnplMinTicketCents ||
      req.amount_cents > kBnplMaxTicketCents) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kTicketOutOfBounds;
    return out;
  }
  const uint16_t max_bnpl_risk =
      req.merchant_policy.max_risk_score > kBnplStricterRiskMargin
          ? static_cast<uint16_t>(req.merchant_policy.max_risk_score -
                                  kBnplStricterRiskMargin)
          : 0;
  if (req.risk_score > max_bnpl_risk) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kRiskThresholdExceeded;
    return out;
  }

  const uint32_t half_discount = static_cast<uint32_t>(
      req.merchant_policy.negotiated_discount_bps / kBnplDiscountDivisor);
  uint32_t effective_bps = half_discount < kBnplBaseRateBps
                               ? kBnplBaseRateBps - half_discount
                               : kBnplMinRateBps;
  effective_bps = std::max(effective_bps, kBnplMinRateBps);

  const uint32_t fee_cents =
      ComputeBpsFeeCents(req.amount_cents, effective_bps) + kBnplFixedFeeCents;
  const uint32_t clamped_fee = std::min(fee_cents, req.amount_cents);
  out.fee_cents = clamped_fee;
  out.net_merchant_cents = req.amount_cents - clamped_fee;
  out.settlement_days = kBnplSettlementDays;
  out.reference_token = ComputeRailReferenceToken(RailTokenInput{
      .intent_id = req.intent_id,
      .event_epoch_s = req.event_epoch_s,
      .attempt_count = req.attempt_count,
      .rail_salt = kTokenSaltBnpl,
  });
  out.verdict = req.amount_cents >= kBnplRedirectThresholdCents
                    ? RailVerdict::kRequireCustomerAction
                    : RailVerdict::kApproveImmediate;
  return out;
}

/**
 * @brief Pure domain rule for Corporate Net-30 B2B Invoice payments.
 * @param req Semantic rail evaluation request and merchant policy.
 * @return Net-30 invoice approval or ticket/credit-risk decline.
 */
inline RailEvaluationResult EvaluateCorporateInvoiceRule(
    const RailEvaluationRequest& req) noexcept {
  RailEvaluationResult out{};
  if (req.amount_cents < kInvoiceMinTicketCents) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kTicketOutOfBounds;
    return out;
  }
  const uint16_t allowed_risk =
      std::min(req.merchant_policy.max_risk_score, kInvoiceMaxRiskScore);
  if (req.risk_score > allowed_risk) {
    out.verdict = RailVerdict::kDecline;
    out.decline_reason = ReasonCode::kRiskThresholdExceeded;
    return out;
  }

  uint32_t fee_cents = ComputeBpsFeeCents(req.amount_cents, kInvoiceRateBps) +
                       kInvoiceFixedFeeCents;
  fee_cents = std::min(fee_cents, kInvoiceMaxFeeCents);
  const uint32_t clamped_fee = std::min(fee_cents, req.amount_cents);
  out.fee_cents = clamped_fee;
  out.net_merchant_cents = req.amount_cents - clamped_fee;
  out.settlement_days = kInvoiceSettlementDays;
  out.reference_token = ComputeRailReferenceToken(RailTokenInput{
      .intent_id = req.intent_id,
      .event_epoch_s = req.event_epoch_s,
      .attempt_count = req.attempt_count,
      .rail_salt = kTokenSaltInvoice,
  });
  out.verdict = RailVerdict::kApproveImmediate;
  return out;
}

}  // namespace hotpath::episode22

#endif  // HOTPATH_COMMON_PAYMENT_ORCHESTRATOR_PAYMENT_RAIL_RULES_H_
