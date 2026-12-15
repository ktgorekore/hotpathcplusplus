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
 * @file payment_orchestrator.cc
 * @brief Core Multi-Rail Payment Intent & Reconciliation Engine implementing
 *        Stages 1 through 4 across `1,024` task partitions with real
 *        `uint64_t intent_id` hash-table resolution, Stripe-style
 *        `auto_capture`, and pre-allocated steady-state session pools.
 */

#include "common/payment_orchestrator/payment_orchestrator.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <span>
#include <thread>
#include <utility>
#include <variant>
#include <vector>

#include "absl/container/flat_hash_map.h"
#include "common/payment_orchestrator/payment_rail_rules.h"

namespace hotpath::episode22 {
namespace {

// =============================================================================
// Named Workload Synthesis & Execution Constants (Zero Magic Numbers)
// =============================================================================

// Zipfian merchant selection buckets (60% top 16, 25% next 64, 15% rest 432)
constexpr uint64_t kPercentScale = 100;
constexpr uint64_t kZipfHotMerchantPct = 60;
constexpr uint64_t kZipfWarmMerchantPct = 85;
constexpr uint64_t kZipfHotMerchantStart = 1;
constexpr uint64_t kZipfHotMerchantCount = 16;
constexpr uint64_t kZipfWarmMerchantStart = 17;
constexpr uint64_t kZipfWarmMerchantCount = 64;
constexpr uint64_t kZipfColdMerchantStart = 81;
constexpr uint64_t kZipfColdMerchantCount = 432;

// Realistic Zipfian payment rail distribution (52/23/13/8/4%)
constexpr uint64_t kRailCutoffCardPct = 52;
constexpr uint64_t kRailCutoffWalletPct = 75;
constexpr uint64_t kRailCutoffSepaPct = 88;
constexpr uint64_t kRailCutoffBnplPct = 96;

// Merchant catalog synthesis constants
constexpr uint32_t kFallbackScaExemptionCents = 10'000;
constexpr uint16_t kFallbackNegotiatedDiscountBps = 15;
constexpr uint16_t kFallbackMaxRiskScore = 720;
constexpr uint32_t kScaExemptionBaseCents = 3'000;
constexpr uint32_t kScaExemptionStepCents = 2'500;
constexpr uint32_t kScaExemptionBuckets = 9;
constexpr uint16_t kMaxNegotiatedDiscountBps = 95;
constexpr size_t kDiscountPrimeStep = 11;
constexpr uint16_t kBaseMerchantMaxRisk = 620;
constexpr uint16_t kMerchantMaxRiskSpan = 260;
constexpr size_t kRiskPrimeStep = 37;
constexpr uint64_t kAutoCaptureMerchantMod = 3;
constexpr uint64_t kRegionCount = 4;

// Deterministic PRNG bit-field extraction shifts
constexpr int kShiftSubBucket = 8;
constexpr int kShiftWaveRoll = 12;
constexpr int kShiftRailSelect = 20;
constexpr int kShiftRiskScore = 28;
constexpr int kShiftCreatedOffset = 32;
constexpr int kShiftSliceIdBits = 32;
constexpr int kShiftIssuerRegion = 40;
constexpr int kShiftIntentIdSalt = 48;
constexpr uint64_t kIntentIdSaltMask = 0xFFFFULL;
constexpr uint64_t kCreatedJitterWindowSeconds = 3'600;
constexpr uint64_t kNonZeroRefBit = 1ULL;

// Event amount & risk synthesis ranges
constexpr uint32_t kSmallTicketMinCents = 1'200;
constexpr uint32_t kSmallTicketSpanCents = 8'800;
constexpr uint32_t kMediumTicketMinCents = 10'000;
constexpr uint32_t kMediumTicketSpanCents = 45'000;
constexpr uint32_t kLargeTicketMinCents = 55'000;
constexpr uint32_t kLargeTicketSpanCents = 280'000;
constexpr uint64_t kSmallTicketCutoffPct = 45;
constexpr uint64_t kMediumTicketCutoffPct = 85;
constexpr uint16_t kMaxRiskScoreValue = 1'000;
constexpr uint16_t kRetryRiskReduction = 280;

// Lifecycle wave progression timing & branch probabilities
constexpr int64_t kWave1OffsetMinS = 5;
constexpr int64_t kWave1OffsetSpanS = 30;
constexpr int64_t kWave2OffsetMinS = 40;
constexpr int64_t kWave2OffsetSpanS = 400;
constexpr int64_t kWave3OffsetMinS = 1'800;
constexpr int64_t kWave3OffsetSpanS = 7'200;
constexpr int64_t kWave4OffsetMinS = 86'400;
constexpr int64_t kWave4OffsetSpanS = 86'400;
constexpr uint64_t kWave2DuplicateConfirmPct = 4;
constexpr uint64_t kWave2CustomerCancelPct = 10;
constexpr uint64_t kWave2ActionApprovePct = 88;
constexpr uint64_t kWave2BankApprovePct = 91;
constexpr uint64_t kWave3IllegalRacePct = 3;
constexpr uint64_t kWave4RefundPct = 14;
constexpr uint64_t kWave4IllegalRefundPct = 2;

// Odd coprime permutation strides for interleaved intent access per slice
constexpr uint64_t kWavePermutationStride0 = 2'593ULL;
constexpr uint64_t kWavePermutationStride1 = 5'179ULL;
constexpr uint64_t kWavePermutationStride2 = 7'753ULL;
constexpr uint64_t kWavePermutationStride3 = 10'333ULL;
constexpr uint64_t kFallbackCoprimeStride = 17ULL;
constexpr uint64_t kWaveOffsetStep = 977ULL;
constexpr uint64_t kWave2OffsetMultiplier = 2ULL;
constexpr uint64_t kWave3OffsetMultiplier = 3ULL;
constexpr uint64_t kWave4OffsetMultiplier = 4ULL;

// Live gateway & batch generation constants
constexpr uint32_t kInitialBatchGeneration = 1;
constexpr uint64_t kGatewayIdempotentReplayPct = 8;
constexpr double kNanosecondsPerMillisecond = 1'000'000.0;
constexpr double kPercentileP50 = 0.50;
constexpr double kPercentileP99 = 0.99;

/** @brief Deterministic SplitMix64 PRNG shared bit-for-bit with Java 25. */
struct SplitMix64 {
  uint64_t state = 0;

  explicit SplitMix64(uint64_t seed) noexcept : state(seed) {}

  uint64_t Next() noexcept {
    state += kSplitMixGamma;
    uint64_t z = state;
    z = (z ^ (z >> kSplitMixShift1)) * kSplitMixMul1;
    z = (z ^ (z >> kSplitMixShift2)) * kSplitMixMul2;
    return z ^ (z >> kSplitMixShift3);
  }
};

/** @brief C++20 overload set helper for compiler-exhaustive `std::visit`. */
template <class... Ts>
struct Overloaded : Ts... {
  using Ts::operator()...;
};
template <class... Ts>
Overloaded(Ts...) -> Overloaded<Ts...>;

/** @brief Accumulates a single transition's delta into a ledger summary. */
inline void AccumulateDelta(const TransitionLedgerDelta& delta,
                            PaymentLedgerSummary& summary) noexcept {
  if (!delta.accepted) {
    ++summary.rejected_illegal_transitions;
    return;
  }
  summary.total_authorized_cents += delta.authorized_cents;
  summary.total_captured_cents += delta.captured_cents;
  summary.total_settled_net_cents += delta.settled_net_cents;
  summary.total_fee_cents += delta.fee_cents;
  summary.total_refunded_cents += delta.refunded_cents;
}

/** @brief Merges one slice's summary into the cluster-wide audit summary. */
void MergeSummary(const PaymentLedgerSummary& slice_summary,
                  PaymentLedgerSummary& total) noexcept {
  total.total_authorized_cents += slice_summary.total_authorized_cents;
  total.total_captured_cents += slice_summary.total_captured_cents;
  total.total_settled_net_cents += slice_summary.total_settled_net_cents;
  total.total_fee_cents += slice_summary.total_fee_cents;
  total.total_refunded_cents += slice_summary.total_refunded_cents;
  total.rejected_illegal_transitions +=
      slice_summary.rejected_illegal_transitions;
  total.state_audit_checksum ^= slice_summary.state_audit_checksum;
  for (size_t i = 0; i < kPaymentStateCount; ++i) {
    total.final_state_counts[i] += slice_summary.final_state_counts[i];
  }
}

/** @brief Computes nearest-rank percentile across `1,024` task durations. */
double ComputePercentileMs(std::vector<double> samples, double quantile) {
  if (samples.empty()) {
    return 0.0;
  }
  std::sort(samples.begin(), samples.end());
  const size_t idx = std::min(
      samples.size() - 1,
      static_cast<size_t>(quantile * static_cast<double>(samples.size() - 1)));
  return samples[idx];
}

/** @brief Cohesive work-slice dispatch settings for `RunSlicesDynamic`. */
struct SliceDispatchConfig {
  size_t slice_count = 0;
  size_t worker_threads = 1;
};

/**
 * @brief Dispatches `config.slice_count` independent work slices (`1,024` at
 *        scale) dynamically across `config.worker_threads`, returning every
 *        task's wall duration by value (zero mutable out-parameters).
 */
template <typename SliceFn>
std::vector<double> RunSlicesDynamic(const SliceDispatchConfig& config,
                                     SliceFn&& slice_fn) {
  std::vector<double> task_latencies_ms(config.slice_count, 0.0);
  if (config.slice_count == 0) {
    return task_latencies_ms;
  }
  const size_t effective_threads =
      std::max<size_t>(1, std::min(config.worker_threads, config.slice_count));

  if (effective_threads == 1) {
    for (size_t s = 0; s < config.slice_count; ++s) {
      const auto t0 = std::chrono::steady_clock::now();
      slice_fn(s);
      const auto t1 = std::chrono::steady_clock::now();
      task_latencies_ms[s] =
          std::chrono::duration<double, std::milli>(t1 - t0).count();
    }
    return task_latencies_ms;
  }

  std::atomic<size_t> next_slice{0};
  std::vector<std::thread> threads;
  threads.reserve(effective_threads);
  for (size_t t = 0; t < effective_threads; ++t) {
    threads.emplace_back([&]() {
      while (true) {
        const size_t s = next_slice.fetch_add(1, std::memory_order_relaxed);
        if (s >= config.slice_count) {
          break;
        }
        const auto t0 = std::chrono::steady_clock::now();
        slice_fn(s);
        const auto t1 = std::chrono::steady_clock::now();
        task_latencies_ms[s] =
            std::chrono::duration<double, std::milli>(t1 - t0).count();
      }
    });
  }
  for (auto& th : threads) {
    th.join();
  }
  return task_latencies_ms;
}

/** @brief Cohesive input bundle for constructing a post-confirmation state. */
struct ClosedConfirmBuildInput {
  uint32_t amount_cents = 0;
  uint8_t next_attempt = 1;
  const PaymentEvent* event = nullptr;
  const MerchantPolicy* policy = nullptr;
  const RailEvaluationResult* rail = nullptr;
};

/** @brief Builds the shared next-state outcome after rail confirmation. */
inline VariantTransitionOutcome BuildClosedConfirmOutcome(
    const ClosedConfirmBuildInput& in) noexcept {
  const PaymentEvent& ev = *in.event;
  const MerchantPolicy& policy = *in.policy;
  const RailEvaluationResult& rail = *in.rail;
  const uint32_t amount_cents = in.amount_cents;
  const uint8_t next_attempt = in.next_attempt;
  switch (rail.verdict) {
    case RailVerdict::kApproveImmediate:
      if (policy.auto_capture) {
        return VariantTransitionOutcome{
            .next_state =
                CapturedStateData{
                    .auth_code = rail.reference_token,
                    .capture_id = ev.external_ref_id,
                    .captured_epoch_s = ev.event_epoch_s,
                    .captured_cents = amount_cents,
                    .fee_cents = rail.fee_cents,
                    .settlement_days = rail.settlement_days,
                    .rail_id = ev.rail_id,
                },
            .delta =
                TransitionLedgerDelta{
                    .authorized_cents = amount_cents,
                    .captured_cents = amount_cents,
                    .fee_cents = rail.fee_cents,
                    .accepted = true,
                },
        };
      }
      return VariantTransitionOutcome{
          .next_state =
              AuthorizedStateData{
                  .auth_code = rail.reference_token,
                  .auth_expires_epoch_s =
                      ev.event_epoch_s + kAuthorizationHoldSeconds,
                  .authorized_cents = amount_cents,
                  .fee_cents = rail.fee_cents,
                  .settlement_days = rail.settlement_days,
                  .rail_id = ev.rail_id,
              },
          .delta =
              TransitionLedgerDelta{
                  .authorized_cents = amount_cents,
                  .accepted = true,
              },
      };
    case RailVerdict::kRequireCustomerAction:
      return VariantTransitionOutcome{
          .next_state =
              RequiresCustomerActionStateData{
                  .challenge_id = rail.reference_token,
                  .challenge_deadline_epoch_s =
                      ev.event_epoch_s + kCustomerChallengeTtlSeconds,
                  .amount_cents = amount_cents,
                  .fee_cents = rail.fee_cents,
                  .settlement_days = rail.settlement_days,
                  .attempt_count = next_attempt,
                  .rail_id = ev.rail_id,
              },
          .delta = TransitionLedgerDelta{.accepted = true},
      };
    case RailVerdict::kPendingAsyncBank:
      return VariantTransitionOutcome{
          .next_state =
              AuthorizingStateData{
                  .provider_ref_id = rail.reference_token,
                  .submitted_epoch_s = ev.event_epoch_s,
                  .amount_cents = amount_cents,
                  .fee_cents = rail.fee_cents,
                  .settlement_days = rail.settlement_days,
                  .attempt_count = next_attempt,
                  .rail_id = ev.rail_id,
              },
          .delta = TransitionLedgerDelta{.accepted = true},
      };
    case RailVerdict::kDecline:
      return VariantTransitionOutcome{
          .next_state =
              DeclinedStateData{
                  .declined_epoch_s = ev.event_epoch_s,
                  .expected_amount_cents = amount_cents,
                  .decline_reason = rail.decline_reason,
                  .attempt_count = next_attempt,
              },
          .delta = TransitionLedgerDelta{.accepted = true},
      };
  }
  return VariantTransitionOutcome{.next_state = DeclinedStateData{},
                                  .delta = TransitionLedgerDelta{}};
}

/** @brief Stage 1 monolithic rail switch sharing authoritative rail rules. */
inline RailEvaluationResult EvaluateMonolithicRailSwitch(
    PaymentRailId rail_id, const RailEvaluationRequest& req) noexcept {
  switch (rail_id) {
    case PaymentRailId::kCard3ds:
      return EvaluateCard3dsRule(req);
    case PaymentRailId::kDigitalWallet:
      return EvaluateDigitalWalletRule(req);
    case PaymentRailId::kSepaBankDebit:
      return EvaluateSepaDebitRule(req);
    case PaymentRailId::kBnplInstallment:
      return EvaluateBnplRule(req);
    case PaymentRailId::kCorporateInvoice:
      return EvaluateCorporateInvoiceRule(req);
  }
  return RailEvaluationResult{};
}

inline PaymentStateTag ClassifyFlagSoupState(
    const FlagSoupPaymentRecord& rec) noexcept {
  if (rec.is_refunded) return PaymentStateTag::kRefunded;
  if (rec.is_canceled) return PaymentStateTag::kCanceled;
  if (rec.is_settled) return PaymentStateTag::kSettled;
  if (rec.is_captured) return PaymentStateTag::kCaptured;
  if (rec.is_authorized) return PaymentStateTag::kAuthorized;
  if (rec.is_authorizing) return PaymentStateTag::kAuthorizing;
  if (rec.requires_action) return PaymentStateTag::kRequiresCustomerAction;
  if (rec.is_declined) return PaymentStateTag::kDeclined;
  return PaymentStateTag::kCreated;
}

inline void ClearFlagSoupBooleans(FlagSoupPaymentRecord& rec) noexcept {
  rec.requires_action = false;
  rec.is_authorizing = false;
  rec.is_authorized = false;
  rec.is_captured = false;
  rec.is_settled = false;
  rec.is_refunded = false;
  rec.is_canceled = false;
  rec.is_declined = false;
}

inline uint64_t ComputeFlagSoupAuditFingerprint(
    const FlagSoupPaymentRecord& rec) noexcept {
  if (rec.is_refunded) {
    return rec.refund_id ^ static_cast<uint64_t>(rec.refunded_epoch_s) ^
           rec.refunded_cents ^
           (static_cast<uint64_t>(rec.reason) << kAuditShiftReason);
  }
  if (rec.is_canceled) {
    return static_cast<uint64_t>(rec.terminated_epoch_s) ^
           (static_cast<uint64_t>(rec.reason) << kAuditShiftReason);
  }
  if (rec.is_settled) {
    return rec.settlement_batch_id ^
           static_cast<uint64_t>(rec.settled_epoch_s) ^ rec.net_payout_cents ^
           (static_cast<uint64_t>(rec.fee_cents) << kAuditShiftFee) ^
           static_cast<uint64_t>(rec.rail_id);
  }
  if (rec.is_captured) {
    return rec.auth_code ^ rec.capture_id ^
           static_cast<uint64_t>(rec.captured_epoch_s) ^
           rec.active_amount_cents ^
           (static_cast<uint64_t>(rec.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(rec.settlement_days)
            << kAuditShiftSettleDays) ^
           static_cast<uint64_t>(rec.rail_id);
  }
  if (rec.is_authorized) {
    return rec.auth_code ^ static_cast<uint64_t>(rec.auth_expires_epoch_s) ^
           rec.active_amount_cents ^
           (static_cast<uint64_t>(rec.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(rec.settlement_days)
            << kAuditShiftSettleDays) ^
           static_cast<uint64_t>(rec.rail_id);
  }
  if (rec.is_authorizing) {
    return rec.provider_ref_id ^ static_cast<uint64_t>(rec.submitted_epoch_s) ^
           rec.active_amount_cents ^
           (static_cast<uint64_t>(rec.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(rec.settlement_days)
            << kAuditShiftSettleDays) ^
           (static_cast<uint64_t>(rec.attempt_count)
            << kAuditShiftActionAttempt) ^
           static_cast<uint64_t>(rec.rail_id);
  }
  if (rec.requires_action) {
    return rec.challenge_id ^
           static_cast<uint64_t>(rec.challenge_deadline_epoch_s) ^
           rec.active_amount_cents ^
           (static_cast<uint64_t>(rec.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(rec.settlement_days)
            << kAuditShiftSettleDays) ^
           (static_cast<uint64_t>(rec.attempt_count)
            << kAuditShiftActionAttempt) ^
           static_cast<uint64_t>(rec.rail_id);
  }
  if (rec.is_declined) {
    return static_cast<uint64_t>(rec.terminated_epoch_s) ^
           rec.expected_amount_cents ^
           (static_cast<uint64_t>(rec.reason) << kAuditShiftReason) ^
           (static_cast<uint64_t>(rec.attempt_count) << kAuditShiftAttempt);
  }
  return static_cast<uint64_t>(rec.created_epoch_s) ^
         (static_cast<uint64_t>(rec.expected_amount_cents)
          << kAuditShiftAmount);
}

// =============================================================================
// Stage 4: Closed `std::variant` & Static C++20 `Concept` Rail Strategies
// =============================================================================

struct ClosedCard3dsStrategy {
  PaymentRailId RailId() const noexcept { return PaymentRailId::kCard3ds; }
  RailEvaluationResult Evaluate(const RailEvaluationRequest& r) const noexcept {
    return EvaluateCard3dsRule(r);
  }
};

struct ClosedDigitalWalletStrategy {
  PaymentRailId RailId() const noexcept {
    return PaymentRailId::kDigitalWallet;
  }
  RailEvaluationResult Evaluate(const RailEvaluationRequest& r) const noexcept {
    return EvaluateDigitalWalletRule(r);
  }
};

struct ClosedSepaDebitStrategy {
  PaymentRailId RailId() const noexcept {
    return PaymentRailId::kSepaBankDebit;
  }
  RailEvaluationResult Evaluate(const RailEvaluationRequest& r) const noexcept {
    return EvaluateSepaDebitRule(r);
  }
};

struct ClosedBnplStrategy {
  PaymentRailId RailId() const noexcept {
    return PaymentRailId::kBnplInstallment;
  }
  RailEvaluationResult Evaluate(const RailEvaluationRequest& r) const noexcept {
    return EvaluateBnplRule(r);
  }
};

struct ClosedCorporateInvoiceStrategy {
  PaymentRailId RailId() const noexcept {
    return PaymentRailId::kCorporateInvoice;
  }
  RailEvaluationResult Evaluate(const RailEvaluationRequest& r) const noexcept {
    return EvaluateCorporateInvoiceRule(r);
  }
};

static_assert(PaymentRailConcept<ClosedCard3dsStrategy>);
static_assert(PaymentRailConcept<ClosedDigitalWalletStrategy>);
static_assert(PaymentRailConcept<ClosedSepaDebitStrategy>);
static_assert(PaymentRailConcept<ClosedBnplStrategy>);
static_assert(PaymentRailConcept<ClosedCorporateInvoiceStrategy>);

using ClosedRailStrategyVariant =
    std::variant<ClosedCard3dsStrategy, ClosedDigitalWalletStrategy,
                 ClosedSepaDebitStrategy, ClosedBnplStrategy,
                 ClosedCorporateInvoiceStrategy>;

inline ClosedRailStrategyVariant MakeClosedRailVariant(
    PaymentRailId rail_id) noexcept {
  switch (rail_id) {
    case PaymentRailId::kCard3ds:
      return ClosedCard3dsStrategy{};
    case PaymentRailId::kDigitalWallet:
      return ClosedDigitalWalletStrategy{};
    case PaymentRailId::kSepaBankDebit:
      return ClosedSepaDebitStrategy{};
    case PaymentRailId::kBnplInstallment:
      return ClosedBnplStrategy{};
    case PaymentRailId::kCorporateInvoice:
      return ClosedCorporateInvoiceStrategy{};
  }
  return ClosedCard3dsStrategy{};
}

template <PaymentRailConcept Strategy>
inline RailEvaluationResult EvaluateWithConcept(
    const Strategy& strategy, const RailEvaluationRequest& req) noexcept {
  return strategy.Evaluate(req);
}

inline RailEvaluationResult DispatchStaticConceptRail(
    PaymentRailId rail_id, const RailEvaluationRequest& req) noexcept {
  switch (rail_id) {
    case PaymentRailId::kCard3ds:
      return EvaluateWithConcept(ClosedCard3dsStrategy{}, req);
    case PaymentRailId::kDigitalWallet:
      return EvaluateWithConcept(ClosedDigitalWalletStrategy{}, req);
    case PaymentRailId::kSepaBankDebit:
      return EvaluateWithConcept(ClosedSepaDebitStrategy{}, req);
    case PaymentRailId::kBnplInstallment:
      return EvaluateWithConcept(ClosedBnplStrategy{}, req);
    case PaymentRailId::kCorporateInvoice:
      return EvaluateWithConcept(ClosedCorporateInvoiceStrategy{}, req);
  }
  return RailEvaluationResult{};
}

/** @brief Cohesive transition input pairing an event with merchant policies. */
struct CatalogTransitionInput {
  const PaymentEvent* event = nullptr;
  const MerchantPolicyCatalog* catalog = nullptr;
};

/**
 * @brief Internal transition helper parameterized by rail evaluation functor so
 *        Stage 3 (`OpenStrategy`) and Stage 4 (`ClosedVariant` / `Concept`)
 *        share the exact same state-transition logic without duplication.
 */
template <typename EvaluateRailFn>
VariantTransitionOutcome ApplyTransitionWithEvaluator(
    const PaymentState& current, const CatalogTransitionInput& input,
    EvaluateRailFn&& evaluate_rail) noexcept {
  const PaymentEvent& ev = *input.event;
  const MerchantPolicyCatalog& catalog = *input.catalog;
  return std::visit(
      Overloaded{
          [&](const CreatedStateData& s) -> VariantTransitionOutcome {
            if (ev.type == PaymentEventType::kConfirmPayment) {
              const MerchantPolicy& policy =
                  catalog.FindOrFallback(ev.merchant_id);
              const RailEvaluationResult rail = evaluate_rail(
                  ev.rail_id, RailEvaluationRequest{
                                  .intent_id = ev.intent_id,
                                  .merchant_id = ev.merchant_id,
                                  .event_epoch_s = ev.event_epoch_s,
                                  .amount_cents = s.expected_amount_cents,
                                  .risk_score = ev.risk_score,
                                  .attempt_count = kInitialConfirmationAttempt,
                                  .issuer_region = ev.issuer_region,
                                  .merchant_policy = policy,
                              });
              return BuildClosedConfirmOutcome(ClosedConfirmBuildInput{
                  .amount_cents = s.expected_amount_cents,
                  .next_attempt = kInitialConfirmationAttempt,
                  .event = &ev,
                  .policy = &policy,
                  .rail = &rail,
              });
            }
            if (ev.type == PaymentEventType::kCancelIntent) {
              return VariantTransitionOutcome{
                  .next_state =
                      CanceledStateData{
                          .canceled_epoch_s = ev.event_epoch_s,
                          .cancel_reason = ev.reason,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const RequiresCustomerActionStateData& s)
              -> VariantTransitionOutcome {
            if (ev.type == PaymentEventType::kCompleteCustomerAction) {
              if (ev.provider_approved &&
                  ev.event_epoch_s <= s.challenge_deadline_epoch_s) {
                return VariantTransitionOutcome{
                    .next_state =
                        AuthorizedStateData{
                            .auth_code = ev.external_ref_id,
                            .auth_expires_epoch_s =
                                ev.event_epoch_s + kAuthorizationHoldSeconds,
                            .authorized_cents = s.amount_cents,
                            .fee_cents = s.fee_cents,
                            .settlement_days = s.settlement_days,
                            .rail_id = s.rail_id,
                        },
                    .delta =
                        TransitionLedgerDelta{
                            .authorized_cents = s.amount_cents,
                            .accepted = true,
                        },
                };
              }
              return VariantTransitionOutcome{
                  .next_state =
                      DeclinedStateData{
                          .declined_epoch_s = ev.event_epoch_s,
                          .expected_amount_cents = s.amount_cents,
                          .decline_reason =
                              ReasonCode::kChallengeFailedOrExpired,
                          .attempt_count = s.attempt_count,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            if (ev.type == PaymentEventType::kCancelIntent) {
              return VariantTransitionOutcome{
                  .next_state =
                      CanceledStateData{
                          .canceled_epoch_s = ev.event_epoch_s,
                          .cancel_reason = ev.reason,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const AuthorizingStateData& s) -> VariantTransitionOutcome {
            if (ev.type == PaymentEventType::kProviderAuthWebhook) {
              if (ev.provider_approved) {
                return VariantTransitionOutcome{
                    .next_state =
                        AuthorizedStateData{
                            .auth_code = ev.external_ref_id,
                            .auth_expires_epoch_s =
                                ev.event_epoch_s + kAuthorizationHoldSeconds,
                            .authorized_cents = s.amount_cents,
                            .fee_cents = s.fee_cents,
                            .settlement_days = s.settlement_days,
                            .rail_id = s.rail_id,
                        },
                    .delta =
                        TransitionLedgerDelta{
                            .authorized_cents = s.amount_cents,
                            .accepted = true,
                        },
                };
              }
              return VariantTransitionOutcome{
                  .next_state =
                      DeclinedStateData{
                          .declined_epoch_s = ev.event_epoch_s,
                          .expected_amount_cents = s.amount_cents,
                          .decline_reason = ReasonCode::kBankRejectedMandate,
                          .attempt_count = s.attempt_count,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            if (ev.type == PaymentEventType::kCancelIntent) {
              return VariantTransitionOutcome{
                  .next_state =
                      CanceledStateData{
                          .canceled_epoch_s = ev.event_epoch_s,
                          .cancel_reason = ev.reason,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const AuthorizedStateData& s) -> VariantTransitionOutcome {
            if (ev.type == PaymentEventType::kCaptureFunds) {
              if (ev.event_epoch_s <= s.auth_expires_epoch_s) {
                const uint32_t capture_cents =
                    (ev.amount_cents > 0 &&
                     ev.amount_cents <= s.authorized_cents)
                        ? ev.amount_cents
                        : s.authorized_cents;
                const uint32_t effective_fee =
                    std::min(s.fee_cents, capture_cents);
                return VariantTransitionOutcome{
                    .next_state =
                        CapturedStateData{
                            .auth_code = s.auth_code,
                            .capture_id = ev.external_ref_id,
                            .captured_epoch_s = ev.event_epoch_s,
                            .captured_cents = capture_cents,
                            .fee_cents = effective_fee,
                            .settlement_days = s.settlement_days,
                            .rail_id = s.rail_id,
                        },
                    .delta =
                        TransitionLedgerDelta{
                            .captured_cents = capture_cents,
                            .fee_cents = effective_fee,
                            .accepted = true,
                        },
                };
              }
              return VariantTransitionOutcome{
                  .next_state =
                      CanceledStateData{
                          .canceled_epoch_s = ev.event_epoch_s,
                          .cancel_reason = ReasonCode::kCustomerAbandoned,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            if (ev.type == PaymentEventType::kCancelIntent) {
              return VariantTransitionOutcome{
                  .next_state =
                      CanceledStateData{
                          .canceled_epoch_s = ev.event_epoch_s,
                          .cancel_reason = ev.reason,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const CapturedStateData& s) -> VariantTransitionOutcome {
            if (ev.type == PaymentEventType::kSettleBatch) {
              const uint32_t net_payout = s.captured_cents - s.fee_cents;
              return VariantTransitionOutcome{
                  .next_state =
                      SettledStateData{
                          .settlement_batch_id = ev.external_ref_id,
                          .settled_epoch_s = ev.event_epoch_s,
                          .net_payout_cents = net_payout,
                          .fee_cents = s.fee_cents,
                          .rail_id = s.rail_id,
                      },
                  .delta =
                      TransitionLedgerDelta{
                          .settled_net_cents = net_payout,
                          .accepted = true,
                      },
              };
            }
            if (ev.type == PaymentEventType::kRefundPayment) {
              const uint32_t refund_cents =
                  (ev.amount_cents > 0 && ev.amount_cents <= s.captured_cents)
                      ? ev.amount_cents
                      : s.captured_cents;
              return VariantTransitionOutcome{
                  .next_state =
                      RefundedStateData{
                          .refund_id = ev.external_ref_id,
                          .refunded_epoch_s = ev.event_epoch_s,
                          .refunded_cents = refund_cents,
                          .refund_reason = ev.reason,
                      },
                  .delta =
                      TransitionLedgerDelta{
                          .refunded_cents = refund_cents,
                          .accepted = true,
                      },
              };
            }
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const SettledStateData& s) -> VariantTransitionOutcome {
            if (ev.type == PaymentEventType::kRefundPayment) {
              const uint32_t gross_settled = s.net_payout_cents + s.fee_cents;
              const uint32_t refund_cents =
                  (ev.amount_cents > 0 && ev.amount_cents <= gross_settled)
                      ? ev.amount_cents
                      : gross_settled;
              return VariantTransitionOutcome{
                  .next_state =
                      RefundedStateData{
                          .refund_id = ev.external_ref_id,
                          .refunded_epoch_s = ev.event_epoch_s,
                          .refunded_cents = refund_cents,
                          .refund_reason = ev.reason,
                      },
                  .delta =
                      TransitionLedgerDelta{
                          .refunded_cents = refund_cents,
                          .accepted = true,
                      },
              };
            }
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const RefundedStateData& s) -> VariantTransitionOutcome {
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const CanceledStateData& s) -> VariantTransitionOutcome {
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
          [&](const DeclinedStateData& s) -> VariantTransitionOutcome {
            if (ev.type == PaymentEventType::kConfirmPayment &&
                s.attempt_count < kMaxConfirmationAttempts) {
              const uint8_t next_attempt =
                  static_cast<uint8_t>(s.attempt_count + 1);
              const MerchantPolicy& policy =
                  catalog.FindOrFallback(ev.merchant_id);
              const RailEvaluationResult rail = evaluate_rail(
                  ev.rail_id, RailEvaluationRequest{
                                  .intent_id = ev.intent_id,
                                  .merchant_id = ev.merchant_id,
                                  .event_epoch_s = ev.event_epoch_s,
                                  .amount_cents = s.expected_amount_cents,
                                  .risk_score = ev.risk_score,
                                  .attempt_count = next_attempt,
                                  .issuer_region = ev.issuer_region,
                                  .merchant_policy = policy,
                              });
              return BuildClosedConfirmOutcome(ClosedConfirmBuildInput{
                  .amount_cents = s.expected_amount_cents,
                  .next_attempt = next_attempt,
                  .event = &ev,
                  .policy = &policy,
                  .rail = &rail,
              });
            }
            if (ev.type == PaymentEventType::kCancelIntent) {
              return VariantTransitionOutcome{
                  .next_state =
                      CanceledStateData{
                          .canceled_epoch_s = ev.event_epoch_s,
                          .cancel_reason = ev.reason,
                      },
                  .delta = TransitionLedgerDelta{.accepted = true},
              };
            }
            return VariantTransitionOutcome{.next_state = s,
                                            .delta = TransitionLedgerDelta{}};
          },
      },
      current);
}

/** @brief Shared steady-state `std::variant` wave runner across `1,024` slices.
 */
template <typename EvaluateRailFn>
OrchestratorRunResult RunClosedVariantWaveImpl(
    const WaveExecutionConfig& config, VariantSessionPool& pool,
    EvaluateRailFn&& evaluate_rail) {
  const PaymentWorkload& workload = *config.workload;
  const MerchantPolicyCatalog& catalog = *config.catalog;
  const size_t slice_count = workload.slices.size();
  std::vector<PaymentLedgerSummary> slice_summaries(slice_count);
  std::vector<size_t> slice_live_bytes(slice_count, 0);

  const auto wall_t0 = std::chrono::steady_clock::now();
  const std::vector<double> task_latencies_ms = RunSlicesDynamic(
      SliceDispatchConfig{
          .slice_count = slice_count,
          .worker_threads = config.worker_threads,
      },
      [&](size_t s) {
        const PaymentSliceWorkload& slice = workload.slices[s];
        std::vector<VariantPaymentIntent>& intents = pool.slices[s];
        slice_live_bytes[s] = intents.size() * sizeof(VariantPaymentIntent);

        PaymentLedgerSummary local_summary{};
        for (const PaymentEvent& ev : slice.events) {
          const auto it = slice.intent_index.find(ev.intent_id);
          if (it == slice.intent_index.end()) {
            ++local_summary.rejected_illegal_transitions;
            continue;
          }
          VariantPaymentIntent& intent = intents[it->second];
          VariantTransitionOutcome outcome = ApplyTransitionWithEvaluator(
              intent.state,
              CatalogTransitionInput{.event = &ev, .catalog = &catalog},
              evaluate_rail);
          if (outcome.delta.accepted) {
            intent.state = outcome.next_state;
          }
          AccumulateDelta(outcome.delta, local_summary);
        }

        for (const VariantPaymentIntent& intent : intents) {
          ++local_summary.final_state_counts[static_cast<size_t>(
              GetStateTag(intent.state))];
          local_summary.state_audit_checksum ^=
              ComputeVariantAuditFingerprint(intent.state);
        }
        slice_summaries[s] = local_summary;
      });
  const auto wall_t1 = std::chrono::steady_clock::now();

  OrchestratorRunResult result{};
  for (size_t s = 0; s < slice_count; ++s) {
    MergeSummary(slice_summaries[s], result.summary);
    result.live_intent_ram_bytes += slice_live_bytes[s];
  }
  result.wall_ms =
      std::chrono::duration<double, std::milli>(wall_t1 - wall_t0).count();
  result.task_p50_ms = ComputePercentileMs(task_latencies_ms, kPercentileP50);
  result.task_p99_ms = ComputePercentileMs(task_latencies_ms, kPercentileP99);
  return result;
}

}  // namespace

// =============================================================================
// Public Closed State Machine API (`std::variant` + Exhaustive `std::visit`)
// =============================================================================

PaymentStateTag GetStateTag(const PaymentState& state) noexcept {
  return static_cast<PaymentStateTag>(state.index());
}

uint64_t ComputeVariantAuditFingerprint(const PaymentState& state) noexcept {
  return std::visit(
      Overloaded{
          [](const CreatedStateData& s) noexcept -> uint64_t {
            return static_cast<uint64_t>(s.created_epoch_s) ^
                   (static_cast<uint64_t>(s.expected_amount_cents)
                    << kAuditShiftAmount);
          },
          [](const RequiresCustomerActionStateData& s) noexcept -> uint64_t {
            return s.challenge_id ^
                   static_cast<uint64_t>(s.challenge_deadline_epoch_s) ^
                   s.amount_cents ^
                   (static_cast<uint64_t>(s.fee_cents) << kAuditShiftFee) ^
                   (static_cast<uint64_t>(s.settlement_days)
                    << kAuditShiftSettleDays) ^
                   (static_cast<uint64_t>(s.attempt_count)
                    << kAuditShiftActionAttempt) ^
                   static_cast<uint64_t>(s.rail_id);
          },
          [](const AuthorizingStateData& s) noexcept -> uint64_t {
            return s.provider_ref_id ^
                   static_cast<uint64_t>(s.submitted_epoch_s) ^ s.amount_cents ^
                   (static_cast<uint64_t>(s.fee_cents) << kAuditShiftFee) ^
                   (static_cast<uint64_t>(s.settlement_days)
                    << kAuditShiftSettleDays) ^
                   (static_cast<uint64_t>(s.attempt_count)
                    << kAuditShiftActionAttempt) ^
                   static_cast<uint64_t>(s.rail_id);
          },
          [](const AuthorizedStateData& s) noexcept -> uint64_t {
            return s.auth_code ^ static_cast<uint64_t>(s.auth_expires_epoch_s) ^
                   s.authorized_cents ^
                   (static_cast<uint64_t>(s.fee_cents) << kAuditShiftFee) ^
                   (static_cast<uint64_t>(s.settlement_days)
                    << kAuditShiftSettleDays) ^
                   static_cast<uint64_t>(s.rail_id);
          },
          [](const CapturedStateData& s) noexcept -> uint64_t {
            return s.auth_code ^ s.capture_id ^
                   static_cast<uint64_t>(s.captured_epoch_s) ^
                   s.captured_cents ^
                   (static_cast<uint64_t>(s.fee_cents) << kAuditShiftFee) ^
                   (static_cast<uint64_t>(s.settlement_days)
                    << kAuditShiftSettleDays) ^
                   static_cast<uint64_t>(s.rail_id);
          },
          [](const SettledStateData& s) noexcept -> uint64_t {
            return s.settlement_batch_id ^
                   static_cast<uint64_t>(s.settled_epoch_s) ^
                   s.net_payout_cents ^
                   (static_cast<uint64_t>(s.fee_cents) << kAuditShiftFee) ^
                   static_cast<uint64_t>(s.rail_id);
          },
          [](const RefundedStateData& s) noexcept -> uint64_t {
            return s.refund_id ^ static_cast<uint64_t>(s.refunded_epoch_s) ^
                   s.refunded_cents ^
                   (static_cast<uint64_t>(s.refund_reason)
                    << kAuditShiftReason);
          },
          [](const CanceledStateData& s) noexcept -> uint64_t {
            return static_cast<uint64_t>(s.canceled_epoch_s) ^
                   (static_cast<uint64_t>(s.cancel_reason)
                    << kAuditShiftReason);
          },
          [](const DeclinedStateData& s) noexcept -> uint64_t {
            return static_cast<uint64_t>(s.declined_epoch_s) ^
                   s.expected_amount_cents ^
                   (static_cast<uint64_t>(s.decline_reason)
                    << kAuditShiftReason) ^
                   (static_cast<uint64_t>(s.attempt_count)
                    << kAuditShiftAttempt);
          },
      },
      state);
}

VariantTransitionOutcome ApplyClosedTransition(
    const PaymentState& current, const OpenTransitionContext& ctx) noexcept {
  if (ctx.catalog == nullptr || ctx.registry == nullptr) {
    // Non-confirmation transitions (cancel, capture, settle, refund) do not
    // require rail strategy evaluation; provide a safe empty fallback if null.
    static const MerchantPolicyCatalog* const kEmptyCatalog =
        new MerchantPolicyCatalog();
    const MerchantPolicyCatalog& cat =
        ctx.catalog != nullptr ? *ctx.catalog : *kEmptyCatalog;
    return ApplyTransitionWithEvaluator(
        current, CatalogTransitionInput{.event = &ctx.event, .catalog = &cat},
        [&](PaymentRailId rail_id,
            const RailEvaluationRequest& req) noexcept -> RailEvaluationResult {
          if (ctx.registry == nullptr) {
            return RailEvaluationResult{};
          }
          return ctx.registry->Get(rail_id).Evaluate(req);
        });
  }
  return ApplyTransitionWithEvaluator(
      current,
      CatalogTransitionInput{.event = &ctx.event, .catalog = ctx.catalog},
      [&](PaymentRailId rail_id,
          const RailEvaluationRequest& req) noexcept -> RailEvaluationResult {
        return ctx.registry->Get(rail_id).Evaluate(req);
      });
}

VariantTransitionOutcome ApplyPreEvaluatedClosedTransition(
    const PaymentState& current,
    const PreEvaluatedTransitionContext& ctx) noexcept {
  if (const auto* created = std::get_if<CreatedStateData>(&current)) {
    if (ctx.event.type == PaymentEventType::kConfirmPayment) {
      return BuildClosedConfirmOutcome(ClosedConfirmBuildInput{
          .amount_cents = created->expected_amount_cents,
          .next_attempt = kInitialConfirmationAttempt,
          .event = &ctx.event,
          .policy = &ctx.policy,
          .rail = &ctx.rail_result,
      });
    }
  }
  if (const auto* declined = std::get_if<DeclinedStateData>(&current)) {
    if (ctx.event.type == PaymentEventType::kConfirmPayment &&
        declined->attempt_count < kMaxConfirmationAttempts) {
      return BuildClosedConfirmOutcome(ClosedConfirmBuildInput{
          .amount_cents = declined->expected_amount_cents,
          .next_attempt = static_cast<uint8_t>(declined->attempt_count + 1),
          .event = &ctx.event,
          .policy = &ctx.policy,
          .rail = &ctx.rail_result,
      });
    }
  }
  return ApplyClosedTransition(current,
                               OpenTransitionContext{.event = ctx.event});
}

// =============================================================================
// Stage 1 Public Handler (`FlagSoupPaymentRecord` — 8 Operational Booleans)
// =============================================================================

TransitionLedgerDelta ApplyFlagSoupEvent(
    FlagSoupPaymentRecord& rec, const PaymentEvent& ev,
    const MerchantPolicyCatalog& catalog) noexcept {
  const bool in_created = !rec.requires_action && !rec.is_authorizing &&
                          !rec.is_authorized && !rec.is_captured &&
                          !rec.is_settled && !rec.is_refunded &&
                          !rec.is_canceled && !rec.is_declined;

  if (ev.type == PaymentEventType::kConfirmPayment) {
    const bool can_retry_declined =
        rec.is_declined && !rec.is_canceled && !rec.is_refunded &&
        rec.attempt_count < kMaxConfirmationAttempts;
    if (!in_created && !can_retry_declined) {
      return TransitionLedgerDelta{};
    }
    const uint8_t next_attempt =
        in_created ? kInitialConfirmationAttempt
                   : static_cast<uint8_t>(rec.attempt_count + 1);
    const MerchantPolicy& policy = catalog.FindOrFallback(ev.merchant_id);
    const RailEvaluationRequest req{
        .intent_id = rec.intent_id,
        .merchant_id = ev.merchant_id,
        .event_epoch_s = ev.event_epoch_s,
        .amount_cents = rec.expected_amount_cents,
        .risk_score = ev.risk_score,
        .attempt_count = next_attempt,
        .issuer_region = ev.issuer_region,
        .merchant_policy = policy,
    };
    const RailEvaluationResult rail =
        EvaluateMonolithicRailSwitch(ev.rail_id, req);

    ClearFlagSoupBooleans(rec);
    rec.attempt_count = next_attempt;
    rec.rail_id = ev.rail_id;
    rec.active_amount_cents = rec.expected_amount_cents;
    rec.fee_cents = rail.fee_cents;
    rec.settlement_days = rail.settlement_days;

    switch (rail.verdict) {
      case RailVerdict::kApproveImmediate:
        rec.auth_code = rail.reference_token;
        if (policy.auto_capture) {
          rec.is_captured = true;
          rec.capture_id = ev.external_ref_id;
          rec.captured_epoch_s = ev.event_epoch_s;
          return TransitionLedgerDelta{
              .authorized_cents = rec.expected_amount_cents,
              .captured_cents = rec.expected_amount_cents,
              .fee_cents = rail.fee_cents,
              .accepted = true,
          };
        }
        rec.is_authorized = true;
        rec.auth_expires_epoch_s = ev.event_epoch_s + kAuthorizationHoldSeconds;
        return TransitionLedgerDelta{
            .authorized_cents = rec.expected_amount_cents,
            .accepted = true,
        };
      case RailVerdict::kRequireCustomerAction:
        rec.requires_action = true;
        rec.challenge_id = rail.reference_token;
        rec.challenge_deadline_epoch_s =
            ev.event_epoch_s + kCustomerChallengeTtlSeconds;
        return TransitionLedgerDelta{.accepted = true};
      case RailVerdict::kPendingAsyncBank:
        rec.is_authorizing = true;
        rec.provider_ref_id = rail.reference_token;
        rec.submitted_epoch_s = ev.event_epoch_s;
        return TransitionLedgerDelta{.accepted = true};
      case RailVerdict::kDecline:
        rec.is_declined = true;
        rec.terminated_epoch_s = ev.event_epoch_s;
        rec.reason = rail.decline_reason;
        return TransitionLedgerDelta{.accepted = true};
    }
    return TransitionLedgerDelta{};
  }

  if (ev.type == PaymentEventType::kCompleteCustomerAction) {
    if (!rec.requires_action || rec.is_canceled || rec.is_authorized ||
        rec.is_captured || rec.is_refunded) {
      return TransitionLedgerDelta{};
    }
    ClearFlagSoupBooleans(rec);
    if (ev.provider_approved &&
        ev.event_epoch_s <= rec.challenge_deadline_epoch_s) {
      rec.is_authorized = true;
      rec.auth_code = ev.external_ref_id;
      rec.auth_expires_epoch_s = ev.event_epoch_s + kAuthorizationHoldSeconds;
      return TransitionLedgerDelta{
          .authorized_cents = rec.active_amount_cents,
          .accepted = true,
      };
    }
    // Note: challenge_id remains non-zero on rec (stale cross-state field).
    rec.is_declined = true;
    rec.terminated_epoch_s = ev.event_epoch_s;
    rec.reason = ReasonCode::kChallengeFailedOrExpired;
    return TransitionLedgerDelta{.accepted = true};
  }

  if (ev.type == PaymentEventType::kProviderAuthWebhook) {
    if (!rec.is_authorizing || rec.is_canceled || rec.is_authorized ||
        rec.is_captured || rec.is_refunded) {
      return TransitionLedgerDelta{};
    }
    ClearFlagSoupBooleans(rec);
    if (ev.provider_approved) {
      rec.is_authorized = true;
      rec.auth_code = ev.external_ref_id;
      rec.auth_expires_epoch_s = ev.event_epoch_s + kAuthorizationHoldSeconds;
      return TransitionLedgerDelta{
          .authorized_cents = rec.active_amount_cents,
          .accepted = true,
      };
    }
    rec.is_declined = true;
    rec.terminated_epoch_s = ev.event_epoch_s;
    rec.reason = ReasonCode::kBankRejectedMandate;
    return TransitionLedgerDelta{.accepted = true};
  }

  if (ev.type == PaymentEventType::kCaptureFunds) {
    if (!rec.is_authorized || rec.is_captured || rec.is_canceled ||
        rec.is_refunded || rec.is_settled) {
      return TransitionLedgerDelta{};
    }
    ClearFlagSoupBooleans(rec);
    if (ev.event_epoch_s <= rec.auth_expires_epoch_s) {
      const uint32_t capture_cents =
          (ev.amount_cents > 0 && ev.amount_cents <= rec.active_amount_cents)
              ? ev.amount_cents
              : rec.active_amount_cents;
      const uint32_t effective_fee = std::min(rec.fee_cents, capture_cents);
      rec.is_captured = true;
      rec.capture_id = ev.external_ref_id;
      rec.captured_epoch_s = ev.event_epoch_s;
      rec.active_amount_cents = capture_cents;
      rec.fee_cents = effective_fee;
      return TransitionLedgerDelta{
          .captured_cents = capture_cents,
          .fee_cents = effective_fee,
          .accepted = true,
      };
    }
    rec.is_canceled = true;
    rec.terminated_epoch_s = ev.event_epoch_s;
    rec.reason = ReasonCode::kCustomerAbandoned;
    return TransitionLedgerDelta{.accepted = true};
  }

  if (ev.type == PaymentEventType::kSettleBatch) {
    if (!rec.is_captured || rec.is_settled || rec.is_refunded ||
        rec.is_canceled) {
      return TransitionLedgerDelta{};
    }
    ClearFlagSoupBooleans(rec);
    const uint32_t net_payout = rec.active_amount_cents - rec.fee_cents;
    rec.is_settled = true;
    rec.settlement_batch_id = ev.external_ref_id;
    rec.settled_epoch_s = ev.event_epoch_s;
    rec.net_payout_cents = net_payout;
    return TransitionLedgerDelta{
        .settled_net_cents = net_payout,
        .accepted = true,
    };
  }

  if (ev.type == PaymentEventType::kRefundPayment) {
    if ((!rec.is_captured && !rec.is_settled) || rec.is_refunded ||
        rec.is_canceled) {
      return TransitionLedgerDelta{};
    }
    const uint32_t gross_amount = rec.is_settled
                                      ? (rec.net_payout_cents + rec.fee_cents)
                                      : rec.active_amount_cents;
    const uint32_t refund_cents =
        (ev.amount_cents > 0 && ev.amount_cents <= gross_amount)
            ? ev.amount_cents
            : gross_amount;
    ClearFlagSoupBooleans(rec);
    rec.is_refunded = true;
    rec.refund_id = ev.external_ref_id;
    rec.refunded_epoch_s = ev.event_epoch_s;
    rec.refunded_cents = refund_cents;
    rec.reason = ev.reason;
    return TransitionLedgerDelta{
        .refunded_cents = refund_cents,
        .accepted = true,
    };
  }

  if (ev.type == PaymentEventType::kCancelIntent) {
    if (rec.is_captured || rec.is_settled || rec.is_refunded ||
        rec.is_canceled) {
      return TransitionLedgerDelta{};
    }
    // Note: auth_code or challenge_id remains non-zero on rec (stale field).
    ClearFlagSoupBooleans(rec);
    rec.is_canceled = true;
    rec.terminated_epoch_s = ev.event_epoch_s;
    rec.reason = ev.reason;
    return TransitionLedgerDelta{.accepted = true};
  }

  return TransitionLedgerDelta{};
}

// =============================================================================
// Session Pool Initialization & Steady-State Reset Methods
// =============================================================================

void FlagSoupSessionPool::ResetToInitialCreated(
    const PaymentWorkload& workload) {
  const size_t slice_count = workload.slices.size();
  slices.resize(slice_count);
  for (size_t s = 0; s < slice_count; ++s) {
    const PaymentSliceWorkload& sw = workload.slices[s];
    auto& vec = slices[s];
    vec.assign(sw.intent_count, FlagSoupPaymentRecord{});
    for (size_t i = 0; i < sw.intent_count; ++i) {
      vec[i].intent_id = sw.intent_ids[i];
      vec[i].created_epoch_s = sw.created_epochs_s[i];
      vec[i].expected_amount_cents = sw.initial_amounts_cents[i];
    }
  }
}

void StatefulGofSessionPool::ResetToInitialCreated(
    const PaymentWorkload& workload) {
  const size_t slice_count = workload.slices.size();
  slices.resize(slice_count);
  for (size_t s = 0; s < slice_count; ++s) {
    const PaymentSliceWorkload& sw = workload.slices[s];
    auto& vec = slices[s];
    vec.resize(sw.intent_count);
    for (size_t i = 0; i < sw.intent_count; ++i) {
      vec[i].intent_id = sw.intent_ids[i];
      vec[i].state =
          CreateInitialStatefulGofState(
              CreatedStateData{
                  .created_epoch_s = sw.created_epochs_s[i],
                  .expected_amount_cents = sw.initial_amounts_cents[i],
              })
              .state;
    }
  }
}

void FlyweightGofSessionPool::ResetToInitialCreated(
    const PaymentWorkload& workload) {
  const size_t slice_count = workload.slices.size();
  const IFlyweightGofPaymentState* initial = GetInitialFlyweightGofState();
  slices.resize(slice_count);
  for (size_t s = 0; s < slice_count; ++s) {
    const PaymentSliceWorkload& sw = workload.slices[s];
    auto& vec = slices[s];
    vec.assign(sw.intent_count, FlyweightPaymentContext{});
    for (size_t i = 0; i < sw.intent_count; ++i) {
      vec[i].intent_id = sw.intent_ids[i];
      vec[i].current_state = initial;
      vec[i].created_epoch_s = sw.created_epochs_s[i];
      vec[i].expected_amount_cents = sw.initial_amounts_cents[i];
    }
  }
}

void VariantSessionPool::ResetToInitialCreated(
    const PaymentWorkload& workload) {
  const size_t slice_count = workload.slices.size();
  slices.resize(slice_count);
  for (size_t s = 0; s < slice_count; ++s) {
    const PaymentSliceWorkload& sw = workload.slices[s];
    auto& vec = slices[s];
    vec.resize(sw.intent_count);
    for (size_t i = 0; i < sw.intent_count; ++i) {
      vec[i].intent_id = sw.intent_ids[i];
      vec[i].state = CreatedStateData{
          .created_epoch_s = sw.created_epochs_s[i],
          .expected_amount_cents = sw.initial_amounts_cents[i],
      };
    }
  }
}

// =============================================================================
// Deterministic Catalog & `1,024`-Slice Workload Synthesis (Real `intent_id`)
// =============================================================================

MerchantPolicyCatalog BuildMerchantPolicyCatalog() {
  MerchantPolicyCatalog catalog;
  catalog.policies.reserve(kMerchantCatalogSize);
  catalog.fallback_policy = MerchantPolicy{
      .merchant_id = 0,
      .sca_exemption_limit_cents = kFallbackScaExemptionCents,
      .negotiated_discount_bps = kFallbackNegotiatedDiscountBps,
      .max_risk_score = kFallbackMaxRiskScore,
      .merchant_region = RegionCode::kUs,
      .auto_capture = false,
  };

  for (size_t i = 1; i <= kMerchantCatalogSize; ++i) {
    const uint64_t mid = static_cast<uint64_t>(i);
    MerchantPolicy policy{};
    policy.merchant_id = mid;
    policy.sca_exemption_limit_cents =
        kScaExemptionBaseCents +
        static_cast<uint32_t>(i % kScaExemptionBuckets) *
            kScaExemptionStepCents;
    policy.negotiated_discount_bps = static_cast<uint16_t>(
        (i * kDiscountPrimeStep) % (kMaxNegotiatedDiscountBps + 1));
    policy.max_risk_score = static_cast<uint16_t>(
        kBaseMerchantMaxRisk +
        ((i * kRiskPrimeStep) % (kMerchantMaxRiskSpan + 1)));
    policy.merchant_region = static_cast<RegionCode>(i % kRegionCount);
    policy.auto_capture = (i % kAutoCaptureMerchantMod) == 0;
    catalog.policies.emplace(mid, policy);
  }
  return catalog;
}

PaymentWorkload BuildPaymentWorkload(const WorkloadBuildConfig& config) {
  const size_t safe_slices = std::max<size_t>(1, config.slice_count);
  const size_t intents_per_slice = config.total_intents / safe_slices;

  PaymentWorkload workload{};
  workload.total_intents = intents_per_slice * safe_slices;
  workload.total_events = workload.total_intents * kLifecycleWaveCount;
  workload.slices.resize(safe_slices);

  const MerchantPolicyCatalog catalog = BuildMerchantPolicyCatalog();

  for (size_t s = 0; s < safe_slices; ++s) {
    PaymentSliceWorkload& slice = workload.slices[s];
    slice.slice_id = static_cast<uint32_t>(s);
    slice.intent_count = static_cast<uint32_t>(intents_per_slice);
    slice.intent_ids.resize(intents_per_slice);
    slice.initial_amounts_cents.resize(intents_per_slice);
    slice.created_epochs_s.resize(intents_per_slice);
    slice.intent_index.reserve(intents_per_slice);
    slice.events.reserve(intents_per_slice * kLifecycleWaveCount);

    std::vector<uint64_t> intent_merchants(intents_per_slice);
    std::vector<PaymentRailId> intent_rails(intents_per_slice);
    std::vector<RegionCode> intent_issuer_regions(intents_per_slice);
    std::vector<uint16_t> intent_risks(intents_per_slice);
    std::vector<RailVerdict> wave1_verdicts(intents_per_slice);
    std::vector<bool> wave1_auto_captured(intents_per_slice, false);

    SplitMix64 rng(config.seed ^
                   (static_cast<uint64_t>(s + 1) * kSplitMixGamma));

    for (size_t i = 0; i < intents_per_slice; ++i) {
      const uint64_t r1 = rng.Next();
      const uint64_t r2 = rng.Next();
      // Mix slice and local ordinal into a realistic non-sequential 64-bit ID.
      const uint64_t raw_id =
          (static_cast<uint64_t>(s + 1) << kShiftSliceIdBits) |
          static_cast<uint64_t>(i + 1);
      const uint64_t intent_id =
          raw_id ^ ((r1 & kIntentIdSaltMask) << kShiftIntentIdSalt);

      const uint64_t m_pct = r1 % kPercentScale;
      uint64_t merchant_id = kZipfHotMerchantStart;
      if (m_pct < kZipfHotMerchantPct) {
        merchant_id = kZipfHotMerchantStart +
                      ((r1 >> kShiftSubBucket) % kZipfHotMerchantCount);
      } else if (m_pct < kZipfWarmMerchantPct) {
        merchant_id = kZipfWarmMerchantStart +
                      ((r1 >> kShiftSubBucket) % kZipfWarmMerchantCount);
      } else {
        merchant_id = kZipfColdMerchantStart +
                      ((r1 >> kShiftSubBucket) % kZipfColdMerchantCount);
      }

      const uint64_t rail_pct = (r1 >> kShiftRailSelect) % kPercentScale;
      PaymentRailId rail = PaymentRailId::kCard3ds;
      if (rail_pct < kRailCutoffCardPct) {
        rail = PaymentRailId::kCard3ds;
      } else if (rail_pct < kRailCutoffWalletPct) {
        rail = PaymentRailId::kDigitalWallet;
      } else if (rail_pct < kRailCutoffSepaPct) {
        rail = PaymentRailId::kSepaBankDebit;
      } else if (rail_pct < kRailCutoffBnplPct) {
        rail = PaymentRailId::kBnplInstallment;
      } else {
        rail = PaymentRailId::kCorporateInvoice;
      }

      const uint64_t amt_pct = r2 % kPercentScale;
      uint32_t amount_cents = kSmallTicketMinCents;
      if (amt_pct < kSmallTicketCutoffPct) {
        amount_cents = kSmallTicketMinCents +
                       static_cast<uint32_t>((r2 >> kShiftSubBucket) %
                                             kSmallTicketSpanCents);
      } else if (amt_pct < kMediumTicketCutoffPct) {
        amount_cents = kMediumTicketMinCents +
                       static_cast<uint32_t>((r2 >> kShiftSubBucket) %
                                             kMediumTicketSpanCents);
      } else {
        amount_cents = kLargeTicketMinCents +
                       static_cast<uint32_t>((r2 >> kShiftSubBucket) %
                                             kLargeTicketSpanCents);
      }

      const uint16_t risk_score = static_cast<uint16_t>(
          (r2 >> kShiftRiskScore) % (kMaxRiskScoreValue + 1));
      const RegionCode issuer_region =
          static_cast<RegionCode>((r2 >> kShiftIssuerRegion) % kRegionCount);
      const int64_t created_epoch =
          kBaseEpochSeconds + static_cast<int64_t>((r1 >> kShiftCreatedOffset) %
                                                   kCreatedJitterWindowSeconds);

      slice.intent_ids[i] = intent_id;
      slice.initial_amounts_cents[i] = amount_cents;
      slice.created_epochs_s[i] = created_epoch;
      slice.intent_index.emplace(intent_id, static_cast<uint32_t>(i));
      intent_merchants[i] = merchant_id;
      intent_rails[i] = rail;
      intent_issuer_regions[i] = issuer_region;
      intent_risks[i] = risk_score;
    }

    const bool is_pow2 = (intents_per_slice & (intents_per_slice - 1)) == 0;
    const auto permute_index = [&](size_t step, uint64_t stride,
                                   uint64_t offset) -> uint32_t {
      if (is_pow2) {
        return static_cast<uint32_t>((step * stride + offset) &
                                     (intents_per_slice - 1));
      }
      return static_cast<uint32_t>((step * kFallbackCoprimeStride + offset) %
                                   intents_per_slice);
    };

    // Wave 1: ConfirmPayment across all intents in interleaved order
    for (size_t step = 0; step < intents_per_slice; ++step) {
      const uint32_t idx =
          permute_index(step, kWavePermutationStride0, kWaveOffsetStep);
      const uint64_t r = rng.Next();
      const int64_t ts = slice.created_epochs_s[idx] + kWave1OffsetMinS +
                         static_cast<int64_t>(r % kWave1OffsetSpanS);

      PaymentEvent ev{};
      ev.intent_id = slice.intent_ids[idx];
      ev.amount_cents = slice.initial_amounts_cents[idx];
      ev.merchant_id = intent_merchants[idx];
      ev.event_epoch_s = ts;
      ev.external_ref_id = r | kNonZeroRefBit;
      ev.risk_score = intent_risks[idx];
      ev.type = PaymentEventType::kConfirmPayment;
      ev.rail_id = intent_rails[idx];
      ev.issuer_region = intent_issuer_regions[idx];
      ev.provider_approved = true;
      ev.reason = ReasonCode::kNone;
      slice.events.push_back(ev);

      const MerchantPolicy& policy = catalog.FindOrFallback(ev.merchant_id);
      const RailEvaluationRequest probe_req{
          .intent_id = ev.intent_id,
          .merchant_id = ev.merchant_id,
          .event_epoch_s = ev.event_epoch_s,
          .amount_cents = ev.amount_cents,
          .risk_score = ev.risk_score,
          .attempt_count = kInitialConfirmationAttempt,
          .issuer_region = ev.issuer_region,
          .merchant_policy = policy,
      };
      wave1_verdicts[idx] =
          EvaluateMonolithicRailSwitch(ev.rail_id, probe_req).verdict;
      wave1_auto_captured[idx] =
          (wave1_verdicts[idx] == RailVerdict::kApproveImmediate) &&
          policy.auto_capture;
    }

    // Wave 2: 3DS callbacks, SEPA webhooks, decline retries, cancels, dupes
    for (size_t step = 0; step < intents_per_slice; ++step) {
      const uint32_t idx =
          permute_index(step, kWavePermutationStride1,
                        kWaveOffsetStep * kWave2OffsetMultiplier);
      const uint64_t r = rng.Next();
      const int64_t ts = slice.created_epochs_s[idx] + kWave2OffsetMinS +
                         static_cast<int64_t>(r % kWave2OffsetSpanS);
      const uint64_t roll = (r >> kShiftWaveRoll) % kPercentScale;

      PaymentEvent ev{};
      ev.intent_id = slice.intent_ids[idx];
      ev.amount_cents = slice.initial_amounts_cents[idx];
      ev.merchant_id = intent_merchants[idx];
      ev.event_epoch_s = ts;
      ev.external_ref_id = r | kNonZeroRefBit;
      ev.risk_score = intent_risks[idx];
      ev.rail_id = intent_rails[idx];
      ev.issuer_region = intent_issuer_regions[idx];

      switch (wave1_verdicts[idx]) {
        case RailVerdict::kRequireCustomerAction:
          if (roll < kWave2CustomerCancelPct) {
            ev.type = PaymentEventType::kCancelIntent;
            ev.reason = ReasonCode::kCustomerAbandoned;
          } else {
            ev.type = PaymentEventType::kCompleteCustomerAction;
            ev.provider_approved = ((r >> kShiftRailSelect) % kPercentScale) <
                                   kWave2ActionApprovePct;
          }
          break;
        case RailVerdict::kPendingAsyncBank:
          ev.type = PaymentEventType::kProviderAuthWebhook;
          ev.provider_approved =
              ((r >> kShiftRailSelect) % kPercentScale) < kWave2BankApprovePct;
          break;
        case RailVerdict::kDecline:
          if (roll < kWave2CustomerCancelPct) {
            ev.type = PaymentEventType::kCancelIntent;
            ev.reason = ReasonCode::kCustomerAbandoned;
          } else {
            ev.type = PaymentEventType::kConfirmPayment;
            ev.rail_id = PaymentRailId::kDigitalWallet;
            ev.risk_score = intent_risks[idx] > kRetryRiskReduction
                                ? static_cast<uint16_t>(intent_risks[idx] -
                                                        kRetryRiskReduction)
                                : 0;
          }
          break;
        case RailVerdict::kApproveImmediate:
          if (roll < kWave2DuplicateConfirmPct) {
            ev.type = PaymentEventType::kConfirmPayment;
          } else if (roll <
                     kWave2DuplicateConfirmPct + kWave2CustomerCancelPct) {
            ev.type = PaymentEventType::kCancelIntent;
            ev.reason = ReasonCode::kMerchantRequestedVoid;
          } else {
            ev.type = wave1_auto_captured[idx]
                          ? PaymentEventType::kSettleBatch
                          : PaymentEventType::kCaptureFunds;
          }
          break;
      }
      slice.events.push_back(ev);
    }

    // Wave 3: Capture manual holds / settle auto-captured + ~3% cancel races
    for (size_t step = 0; step < intents_per_slice; ++step) {
      const uint32_t idx =
          permute_index(step, kWavePermutationStride2,
                        kWaveOffsetStep * kWave3OffsetMultiplier);
      const uint64_t r = rng.Next();
      const int64_t ts = slice.created_epochs_s[idx] + kWave3OffsetMinS +
                         static_cast<int64_t>(r % kWave3OffsetSpanS);
      const uint64_t roll = (r >> kShiftWaveRoll) % kPercentScale;

      PaymentEvent ev{};
      ev.intent_id = slice.intent_ids[idx];
      ev.amount_cents = slice.initial_amounts_cents[idx];
      ev.merchant_id = intent_merchants[idx];
      ev.event_epoch_s = ts;
      ev.external_ref_id = r | kNonZeroRefBit;
      ev.risk_score = intent_risks[idx];
      ev.rail_id = intent_rails[idx];
      ev.issuer_region = intent_issuer_regions[idx];
      ev.type = roll < kWave3IllegalRacePct ? PaymentEventType::kCancelIntent
                                            : PaymentEventType::kCaptureFunds;
      ev.reason = ReasonCode::kMerchantRequestedVoid;
      slice.events.push_back(ev);
    }

    // Wave 4: Settlement batches and customer refunds (~14% refunds)
    for (size_t step = 0; step < intents_per_slice; ++step) {
      const uint32_t idx =
          permute_index(step, kWavePermutationStride3,
                        kWaveOffsetStep * kWave4OffsetMultiplier);
      const uint64_t r = rng.Next();
      const int64_t ts = slice.created_epochs_s[idx] + kWave4OffsetMinS +
                         static_cast<int64_t>(r % kWave4OffsetSpanS);
      const uint64_t roll = (r >> kShiftWaveRoll) % kPercentScale;

      PaymentEvent ev{};
      ev.intent_id = slice.intent_ids[idx];
      ev.amount_cents = slice.initial_amounts_cents[idx];
      ev.merchant_id = intent_merchants[idx];
      ev.event_epoch_s = ts;
      ev.external_ref_id = r | kNonZeroRefBit;
      ev.risk_score = intent_risks[idx];
      ev.rail_id = intent_rails[idx];
      ev.issuer_region = intent_issuer_regions[idx];
      if (roll < kWave4RefundPct) {
        ev.type = PaymentEventType::kRefundPayment;
        ev.reason = ReasonCode::kCustomerRequestedRefund;
      } else if (roll < kWave4RefundPct + kWave4IllegalRefundPct) {
        ev.type = PaymentEventType::kCaptureFunds;
      } else {
        ev.type = PaymentEventType::kSettleBatch;
      }
      slice.events.push_back(ev);
    }
  }

  return workload;
}

// =============================================================================
// Stage 1: Boolean-Flag Record + Monolithic Rail Switch
// =============================================================================

OrchestratorRunResult ExecuteFlagSoupWave(const WaveExecutionConfig& config,
                                          FlagSoupSessionPool& pool) {
  const PaymentWorkload& workload = *config.workload;
  const MerchantPolicyCatalog& catalog = *config.catalog;
  const size_t slice_count = workload.slices.size();
  std::vector<PaymentLedgerSummary> slice_summaries(slice_count);
  std::vector<size_t> slice_live_bytes(slice_count, 0);

  const auto wall_t0 = std::chrono::steady_clock::now();
  const std::vector<double> task_latencies_ms = RunSlicesDynamic(
      SliceDispatchConfig{
          .slice_count = slice_count,
          .worker_threads = config.worker_threads,
      },
      [&](size_t s) {
        const PaymentSliceWorkload& slice = workload.slices[s];
        std::vector<FlagSoupPaymentRecord>& records = pool.slices[s];
        slice_live_bytes[s] = records.size() * sizeof(FlagSoupPaymentRecord);

        PaymentLedgerSummary local_summary{};
        for (const PaymentEvent& ev : slice.events) {
          const auto it = slice.intent_index.find(ev.intent_id);
          if (it == slice.intent_index.end()) {
            ++local_summary.rejected_illegal_transitions;
            continue;
          }
          const TransitionLedgerDelta delta =
              ApplyFlagSoupEvent(records[it->second], ev, catalog);
          AccumulateDelta(delta, local_summary);
        }

        for (const FlagSoupPaymentRecord& rec : records) {
          ++local_summary.final_state_counts[static_cast<size_t>(
              ClassifyFlagSoupState(rec))];
          local_summary.state_audit_checksum ^=
              ComputeFlagSoupAuditFingerprint(rec);
        }
        slice_summaries[s] = local_summary;
      });
  const auto wall_t1 = std::chrono::steady_clock::now();

  OrchestratorRunResult result{};
  for (size_t s = 0; s < slice_count; ++s) {
    MergeSummary(slice_summaries[s], result.summary);
    result.live_intent_ram_bytes += slice_live_bytes[s];
  }
  result.wall_ms =
      std::chrono::duration<double, std::milli>(wall_t1 - wall_t0).count();
  result.task_p50_ms = ComputePercentileMs(task_latencies_ms, kPercentileP50);
  result.task_p99_ms = ComputePercentileMs(task_latencies_ms, kPercentileP99);
  return result;
}

// =============================================================================
// Stage 2A: Open Strategy + Stateful Heap-Allocated GoF State Objects
// =============================================================================

OrchestratorRunResult ExecuteStatefulGofWave(const WaveExecutionConfig& config,
                                             StatefulGofSessionPool& pool) {
  const PaymentWorkload& workload = *config.workload;
  const MerchantPolicyCatalog& catalog = *config.catalog;
  const OpenRailStrategyRegistry& registry = *config.registry;
  const size_t slice_count = workload.slices.size();
  std::vector<PaymentLedgerSummary> slice_summaries(slice_count);
  std::vector<size_t> slice_live_bytes(slice_count, 0);
  std::vector<size_t> slice_alloc_bytes(slice_count, 0);
  std::vector<uint64_t> slice_alloc_counts(slice_count, 0);

  const auto wall_t0 = std::chrono::steady_clock::now();
  const std::vector<double> task_latencies_ms = RunSlicesDynamic(
      SliceDispatchConfig{
          .slice_count = slice_count,
          .worker_threads = config.worker_threads,
      },
      [&](size_t s) {
        const PaymentSliceWorkload& slice = workload.slices[s];
        auto& slots = pool.slices[s];
        size_t transition_bytes = 0;
        uint64_t alloc_count = 0;
        PaymentLedgerSummary local_summary{};

        OpenTransitionContext ctx{
            .event = PaymentEvent{},
            .catalog = &catalog,
            .registry = &registry,
        };
        for (const PaymentEvent& ev : slice.events) {
          const auto it = slice.intent_index.find(ev.intent_id);
          if (it == slice.intent_index.end()) {
            ++local_summary.rejected_illegal_transitions;
            continue;
          }
          auto& slot = slots[it->second];
          ctx.event = ev;
          StatefulGofTransitionOutcome outcome = slot.state->HandleEvent(ctx);
          if (outcome.next_state != nullptr) {
            slot.state = std::move(outcome.next_state);
            transition_bytes += outcome.allocated_bytes;
            alloc_count += outcome.alloc_count;
          }
          AccumulateDelta(outcome.delta, local_summary);
        }

        size_t live_bytes = slots.size() * sizeof(StatefulGofSessionPool::Slot);
        for (const auto& slot : slots) {
          live_bytes += slot.state->DynamicSizeBytes();
          ++local_summary
                .final_state_counts[static_cast<size_t>(slot.state->Tag())];
          local_summary.state_audit_checksum ^= slot.state->AuditFingerprint();
        }
        slice_live_bytes[s] = live_bytes;
        slice_alloc_bytes[s] = transition_bytes;
        slice_alloc_counts[s] = alloc_count;
        slice_summaries[s] = local_summary;
      });
  const auto wall_t1 = std::chrono::steady_clock::now();

  OrchestratorRunResult result{};
  for (size_t s = 0; s < slice_count; ++s) {
    MergeSummary(slice_summaries[s], result.summary);
    result.live_intent_ram_bytes += slice_live_bytes[s];
    result.transition_alloc_bytes += slice_alloc_bytes[s];
    result.transition_alloc_count += slice_alloc_counts[s];
  }
  result.wall_ms =
      std::chrono::duration<double, std::milli>(wall_t1 - wall_t0).count();
  result.task_p50_ms = ComputePercentileMs(task_latencies_ms, kPercentileP50);
  result.task_p99_ms = ComputePercentileMs(task_latencies_ms, kPercentileP99);
  return result;
}

// =============================================================================
// Stage 2B: Open Strategy + Stateless Flyweight GoF State Singletons
// =============================================================================

OrchestratorRunResult ExecuteFlyweightGofWave(const WaveExecutionConfig& config,
                                              FlyweightGofSessionPool& pool) {
  const PaymentWorkload& workload = *config.workload;
  const MerchantPolicyCatalog& catalog = *config.catalog;
  const OpenRailStrategyRegistry& registry = *config.registry;
  const size_t slice_count = workload.slices.size();
  std::vector<PaymentLedgerSummary> slice_summaries(slice_count);
  std::vector<size_t> slice_live_bytes(slice_count, 0);

  const auto wall_t0 = std::chrono::steady_clock::now();
  const std::vector<double> task_latencies_ms = RunSlicesDynamic(
      SliceDispatchConfig{
          .slice_count = slice_count,
          .worker_threads = config.worker_threads,
      },
      [&](size_t s) {
        const PaymentSliceWorkload& slice = workload.slices[s];
        std::vector<FlyweightPaymentContext>& contexts = pool.slices[s];
        slice_live_bytes[s] = contexts.size() * sizeof(FlyweightPaymentContext);

        PaymentLedgerSummary local_summary{};
        OpenTransitionContext input{
            .event = PaymentEvent{},
            .catalog = &catalog,
            .registry = &registry,
        };
        for (const PaymentEvent& ev : slice.events) {
          const auto it = slice.intent_index.find(ev.intent_id);
          if (it == slice.intent_index.end()) {
            ++local_summary.rejected_illegal_transitions;
            continue;
          }
          FlyweightPaymentContext& ctx = contexts[it->second];
          input.event = ev;
          const TransitionLedgerDelta delta =
              ctx.current_state->HandleEvent(ctx, input);
          AccumulateDelta(delta, local_summary);
        }

        for (const FlyweightPaymentContext& ctx : contexts) {
          ++local_summary.final_state_counts[static_cast<size_t>(
              ctx.current_state->Tag())];
          local_summary.state_audit_checksum ^=
              ctx.current_state->AuditFingerprint(ctx);
        }
        slice_summaries[s] = local_summary;
      });
  const auto wall_t1 = std::chrono::steady_clock::now();

  OrchestratorRunResult result{};
  for (size_t s = 0; s < slice_count; ++s) {
    MergeSummary(slice_summaries[s], result.summary);
    result.live_intent_ram_bytes += slice_live_bytes[s];
  }
  result.wall_ms =
      std::chrono::duration<double, std::milli>(wall_t1 - wall_t0).count();
  result.task_p50_ms = ComputePercentileMs(task_latencies_ms, kPercentileP50);
  result.task_p99_ms = ComputePercentileMs(task_latencies_ms, kPercentileP99);
  return result;
}

// =============================================================================
// Stage 3 & Stage 4: Closed Inline `std::variant` State Machine Waves
// =============================================================================

OrchestratorRunResult ExecuteModernVariantWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool) {
  const OpenRailStrategyRegistry& registry = *config.registry;
  return RunClosedVariantWaveImpl(
      config, pool,
      [&](PaymentRailId rail_id, const RailEvaluationRequest& req) noexcept {
        return registry.Get(rail_id).Evaluate(req);
      });
}

OrchestratorRunResult ExecuteClosedVariantStrategyWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool) {
  return RunClosedVariantWaveImpl(
      config, pool,
      [](PaymentRailId rail_id, const RailEvaluationRequest& req) noexcept {
        const ClosedRailStrategyVariant strategy =
            MakeClosedRailVariant(rail_id);
        return std::visit(
            [&](const auto& concrete) noexcept {
              return concrete.Evaluate(req);
            },
            strategy);
      });
}

OrchestratorRunResult ExecuteStaticConceptStrategyWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool) {
  return RunClosedVariantWaveImpl(
      config, pool,
      [](PaymentRailId rail_id, const RailEvaluationRequest& req) noexcept {
        return DispatchStaticConceptRail(rail_id, req);
      });
}

OrchestratorRunResult ExecuteBatchedOpenStrategyWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool) {
  struct PendingRailItem {
    uint32_t slot_idx = 0;
    const PaymentEvent* event = nullptr;
  };
  struct PendingRailBatch {
    std::vector<RailEvaluationRequest> requests;
    std::vector<RailEvaluationResult> results;
    std::vector<PendingRailItem> items;

    PendingRailBatch() {
      requests.reserve(kRailBatchCapacity);
      results.resize(kRailBatchCapacity);
      items.reserve(kRailBatchCapacity);
    }

    bool Empty() const noexcept { return requests.empty(); }
    bool Full() const noexcept { return requests.size() >= kRailBatchCapacity; }
    void Clear() noexcept {
      requests.clear();
      items.clear();
    }
  };

  const PaymentWorkload& workload = *config.workload;
  const MerchantPolicyCatalog& catalog = *config.catalog;
  const OpenRailStrategyRegistry& registry = *config.registry;
  const size_t slice_count = workload.slices.size();
  std::vector<PaymentLedgerSummary> slice_summaries(slice_count);
  std::vector<size_t> slice_live_bytes(slice_count, 0);

  const auto wall_t0 = std::chrono::steady_clock::now();
  const std::vector<double> task_latencies_ms = RunSlicesDynamic(
      SliceDispatchConfig{
          .slice_count = slice_count,
          .worker_threads = config.worker_threads,
      },
      [&](size_t s) {
        const PaymentSliceWorkload& slice = workload.slices[s];
        std::vector<VariantPaymentIntent>& intents = pool.slices[s];
        const size_t n = intents.size();
        slice_live_bytes[s] = n * sizeof(VariantPaymentIntent);

        std::vector<uint32_t> queued_generation(n, 0);
        uint32_t active_generation = kInitialBatchGeneration;
        std::array<PendingRailBatch, kPaymentRailCount> rail_batches;
        PaymentLedgerSummary local_summary{};

        const auto flush_rail_bucket = [&](size_t rail_idx) {
          PendingRailBatch& bucket = rail_batches[rail_idx];
          if (bucket.Empty()) {
            return;
          }
          const size_t count = bucket.requests.size();
          registry.Get(static_cast<PaymentRailId>(rail_idx))
              .EvaluateBatch(std::span<const RailEvaluationRequest>(
                                 bucket.requests.data(), count),
                             std::span<RailEvaluationResult>(
                                 bucket.results.data(), count));
          for (size_t i = 0; i < count; ++i) {
            const PendingRailItem& item = bucket.items[i];
            VariantPaymentIntent& intent = intents[item.slot_idx];
            const VariantTransitionOutcome outcome =
                ApplyPreEvaluatedClosedTransition(
                    intent.state,
                    PreEvaluatedTransitionContext{
                        .event = *item.event,
                        .policy = bucket.requests[i].merchant_policy,
                        .rail_result = bucket.results[i],
                    });
            if (outcome.delta.accepted) {
              intent.state = outcome.next_state;
            }
            AccumulateDelta(outcome.delta, local_summary);
          }
          bucket.Clear();
        };

        const auto flush_all_buckets = [&]() {
          for (size_t r = 0; r < kPaymentRailCount; ++r) {
            flush_rail_bucket(r);
          }
          ++active_generation;
          if (active_generation == 0) {
            std::fill(queued_generation.begin(), queued_generation.end(), 0);
            active_generation = kInitialBatchGeneration;
          }
        };

        for (const PaymentEvent& ev : slice.events) {
          const auto it = slice.intent_index.find(ev.intent_id);
          if (it == slice.intent_index.end()) {
            ++local_summary.rejected_illegal_transitions;
            continue;
          }
          const uint32_t slot_idx = it->second;
          if (queued_generation[slot_idx] == active_generation) {
            flush_all_buckets();
          }

          VariantPaymentIntent& intent = intents[slot_idx];
          if (ev.type == PaymentEventType::kConfirmPayment) {
            uint32_t expected_amount = 0;
            uint8_t next_attempt = 0;
            if (const auto* c = std::get_if<CreatedStateData>(&intent.state)) {
              expected_amount = c->expected_amount_cents;
              next_attempt = kInitialConfirmationAttempt;
            } else if (const auto* d =
                           std::get_if<DeclinedStateData>(&intent.state);
                       d != nullptr &&
                       d->attempt_count < kMaxConfirmationAttempts) {
              expected_amount = d->expected_amount_cents;
              next_attempt = static_cast<uint8_t>(d->attempt_count + 1);
            } else {
              ++local_summary.rejected_illegal_transitions;
              continue;
            }

            const size_t rail_idx = static_cast<size_t>(ev.rail_id);
            PendingRailBatch& bucket = rail_batches[rail_idx];
            bucket.requests.push_back(RailEvaluationRequest{
                .intent_id = intent.intent_id,
                .merchant_id = ev.merchant_id,
                .event_epoch_s = ev.event_epoch_s,
                .amount_cents = expected_amount,
                .risk_score = ev.risk_score,
                .attempt_count = next_attempt,
                .issuer_region = ev.issuer_region,
                .merchant_policy = catalog.FindOrFallback(ev.merchant_id),
            });
            bucket.items.push_back(
                PendingRailItem{.slot_idx = slot_idx, .event = &ev});
            queued_generation[slot_idx] = active_generation;
            if (bucket.Full()) {
              flush_rail_bucket(rail_idx);
            }
            continue;
          }

          const VariantTransitionOutcome outcome = ApplyClosedTransition(
              intent.state, OpenTransitionContext{.event = ev});
          if (outcome.delta.accepted) {
            intent.state = outcome.next_state;
          }
          AccumulateDelta(outcome.delta, local_summary);
        }
        flush_all_buckets();

        for (const VariantPaymentIntent& intent : intents) {
          ++local_summary.final_state_counts[static_cast<size_t>(
              GetStateTag(intent.state))];
          local_summary.state_audit_checksum ^=
              ComputeVariantAuditFingerprint(intent.state);
        }
        slice_summaries[s] = local_summary;
      });
  const auto wall_t1 = std::chrono::steady_clock::now();

  OrchestratorRunResult result{};
  for (size_t s = 0; s < slice_count; ++s) {
    MergeSummary(slice_summaries[s], result.summary);
    result.live_intent_ram_bytes += slice_live_bytes[s];
  }
  result.wall_ms =
      std::chrono::duration<double, std::milli>(wall_t1 - wall_t0).count();
  result.task_p50_ms = ComputePercentileMs(task_latencies_ms, kPercentileP50);
  result.task_p99_ms = ComputePercentileMs(task_latencies_ms, kPercentileP99);
  return result;
}

// =============================================================================
// Stage 4 Macro Reality Check: Live Checkout Gateway Request Path
// =============================================================================

GatewayIdempotencyIndex BuildGatewayIdempotencyIndex(
    const PaymentWorkload& workload) {
  const size_t slice_count = workload.slices.size();
  GatewayIdempotencyIndex index{};
  if (slice_count == 0) {
    return index;
  }
  index.requests_per_slice = std::min<size_t>(
      kGatewayCheckRequestCount / slice_count, workload.slices[0].intent_count);
  const size_t idem_per_slice = std::min<size_t>(
      std::max<size_t>(1, kGatewayTotalIdempotencyEntries / slice_count),
      index.requests_per_slice);
  index.slices.resize(slice_count);
  for (size_t s = 0; s < slice_count; ++s) {
    auto& idem = index.slices[s];
    idem.reserve(idem_per_slice);
    const PaymentSliceWorkload& slice = workload.slices[s];
    for (size_t i = 0; i < idem_per_slice; ++i) {
      if ((i % kPercentScale) < kGatewayIdempotentReplayPct) {
        idem.emplace(slice.events[i].external_ref_id,
                     slice.events[i].amount_cents);
      }
    }
  }
  return index;
}

GatewayCheckResult ExecuteLiveGatewayCheck(const LiveGatewayRunConfig& config) {
  const PaymentWorkload& workload = *config.workload;
  const MerchantPolicyCatalog& catalog = *config.catalog;
  const OpenRailStrategyRegistry& registry = *config.registry;
  const GatewayIdempotencyIndex& idem_index = *config.idempotency_index;
  const size_t slice_count = workload.slices.size();
  const size_t reqs_per_slice = idem_index.requests_per_slice;

  std::vector<uint64_t> slice_processed(slice_count, 0);
  std::vector<uint64_t> slice_replays(slice_count, 0);
  std::vector<uint64_t> slice_fees(slice_count, 0);

  const auto wall_t0 = std::chrono::steady_clock::now();
  const std::vector<double> task_latencies_ms = RunSlicesDynamic(
      SliceDispatchConfig{
          .slice_count = slice_count,
          .worker_threads = config.worker_threads,
      },
      [&](size_t s) {
        const PaymentSliceWorkload& slice = workload.slices[s];
        const auto& idem = idem_index.slices[s];
        uint64_t processed = 0;
        uint64_t replays = 0;
        uint64_t fees = 0;

        for (size_t i = 0; i < reqs_per_slice; ++i) {
          const PaymentEvent& ev = slice.events[i];
          ++processed;
          if (const auto it = idem.find(ev.external_ref_id); it != idem.end()) {
            ++replays;
            fees += it->second;
            continue;
          }
          const auto slot_it = slice.intent_index.find(ev.intent_id);
          if (slot_it == slice.intent_index.end()) {
            continue;
          }
          const uint32_t idx = slot_it->second;
          const PaymentState initial = CreatedStateData{
              .created_epoch_s = slice.created_epochs_s[idx],
              .expected_amount_cents = slice.initial_amounts_cents[idx],
          };
          const MerchantPolicy& policy = catalog.FindOrFallback(ev.merchant_id);
          const RailEvaluationRequest req{
              .intent_id = ev.intent_id,
              .merchant_id = ev.merchant_id,
              .event_epoch_s = ev.event_epoch_s,
              .amount_cents = slice.initial_amounts_cents[idx],
              .risk_score = ev.risk_score,
              .attempt_count = kInitialConfirmationAttempt,
              .issuer_region = ev.issuer_region,
              .merchant_policy = policy,
          };

          RailEvaluationResult rail_res{};
          switch (config.mode) {
            case GatewayStrategyMode::kOpenVirtualPlugin:
              rail_res = registry.Get(ev.rail_id).Evaluate(req);
              break;
            case GatewayStrategyMode::kClosedVariantDispatch: {
              const ClosedRailStrategyVariant strategy =
                  MakeClosedRailVariant(ev.rail_id);
              rail_res = std::visit(
                  [&](const auto& concrete) noexcept {
                    return concrete.Evaluate(req);
                  },
                  strategy);
              break;
            }
            case GatewayStrategyMode::kStaticConceptDispatch:
              rail_res = DispatchStaticConceptRail(ev.rail_id, req);
              break;
          }

          const VariantTransitionOutcome outcome =
              ApplyPreEvaluatedClosedTransition(initial,
                                                PreEvaluatedTransitionContext{
                                                    .event = ev,
                                                    .policy = policy,
                                                    .rail_result = rail_res,
                                                });
          if (outcome.delta.accepted) {
            fees += rail_res.fee_cents;
          }
        }
        slice_processed[s] = processed;
        slice_replays[s] = replays;
        slice_fees[s] = fees;
      });
  const auto wall_t1 = std::chrono::steady_clock::now();

  GatewayCheckResult out{};
  for (size_t s = 0; s < slice_count; ++s) {
    out.processed_requests += slice_processed[s];
    out.idempotent_replays += slice_replays[s];
    out.total_fee_cents += slice_fees[s];
  }
  out.wall_ms =
      std::chrono::duration<double, std::milli>(wall_t1 - wall_t0).count();
  out.task_p50_ms = ComputePercentileMs(task_latencies_ms, kPercentileP50);
  out.task_p99_ms = ComputePercentileMs(task_latencies_ms, kPercentileP99);
  out.ns_per_request = out.processed_requests > 0
                           ? (out.wall_ms * kNanosecondsPerMillisecond) /
                                 static_cast<double>(out.processed_requests)
                           : 0.0;
  return out;
}

}  // namespace hotpath::episode22
