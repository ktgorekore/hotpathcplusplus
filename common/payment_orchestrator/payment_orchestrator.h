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

#ifndef HOTPATH_COMMON_PAYMENT_ORCHESTRATOR_PAYMENT_ORCHESTRATOR_H_
#define HOTPATH_COMMON_PAYMENT_ORCHESTRATOR_PAYMENT_ORCHESTRATOR_H_

/**
 * @file payment_orchestrator.h
 * @brief Production-scale Multi-Rail Payment Intent & Reconciliation Engine
 *        for Episode 22 ("Strategy vs. State Machines: Open Plugins vs. Closed
 *        Domain Rules").
 *
 * Evolves one Multi-Rail Payment Intent & Reconciliation Engine across four
 * progressive engineering stages:
 *   - Stage 1 (`FlagBased`): Flat record with 8 operational boolean flags and
 *     an inline monolithic payment-rail switch.
 *   - Stage 2 (`ClassicGoF`): Extracts the open `IPaymentRailStrategy` plugin
 *     boundary, paired with both honest Classic GoF State designs:
 *       * `StatefulGoF`: Heap-allocated concrete state objects per transition
 *         (`std::unique_ptr<IStatefulGofPaymentState>`).
 *       * `FlyweightGoF`: Stateless singleton state objects mutating a shared
 *         `FlyweightPaymentContext` holding all 9 states' fields at once.
 *   - Stage 3 (`ModernVariant`): Keeps `IPaymentRailStrategy` open while
 *     closing `PaymentState` as an inline `std::variant` sum type with
 *     centralized, compiler-exhaustive `std::visit` transitions.
 *   - Stage 4 (`MacroRealityChecks`): Evaluates closing `Strategy`
 * (`std::variant` or C++20 `PaymentRailConcept`) and buffering per-rail batches
 *     (`EvaluateBatch`) both in a 16.78M-event replay and in a 2.10M-request
 *     live checkout gateway path.
 */

#include <array>
#include <concepts>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <variant>
#include <vector>

#include "absl/container/flat_hash_map.h"

namespace hotpath::episode22 {

// =============================================================================
// Named Domain, Scale & Protocol Constants (Zero Magic Numbers)
// =============================================================================

/** @brief Number of distinct payment rail strategies in the orchestrator. */
inline constexpr size_t kPaymentRailCount = 5;

/** @brief Number of legal lifecycle states in the closed PaymentIntent FSM. */
inline constexpr size_t kPaymentStateCount = 9;

/** @brief Number of physical worker threads for 16-core production runs. */
inline constexpr size_t kNodeWorkerThreads = 16;

/** @brief Number of independent ledger task slices per pass (`1,024` slices).
 */
inline constexpr size_t kParallelSliceCount = 1'024;

/** @brief Production-scale active concurrent payment intents (`4,194,304`). */
inline constexpr size_t kScaleIntentCount = 4'194'304;

/** @brief Four interleaved lifecycle waves per reconciliation pass. */
inline constexpr size_t kLifecycleWaveCount = 4;

/** @brief Total lifecycle events per pass (`16,777,216` events). */
inline constexpr size_t kScaleEventCount =
    kScaleIntentCount * kLifecycleWaveCount;

/** @brief Number of merchants in the Zipfian merchant policy catalog. */
inline constexpr size_t kMerchantCatalogSize = 512;

/** @brief First confirmation attempt ordinal when leaving `Created`. */
inline constexpr uint8_t kInitialConfirmationAttempt = 1;

/** @brief Maximum confirmation attempts permitted after soft declines. */
inline constexpr uint8_t kMaxConfirmationAttempts = 3;

/** @brief Basis-point denominator (`100% = 10,000 bps`). */
inline constexpr uint32_t kBasisPointsScale = 10'000;

/** @brief Authorization hold window in seconds (`7` days). */
inline constexpr int64_t kAuthorizationHoldSeconds = 7LL * 24LL * 3600LL;

/** @brief Customer 3DS / redirect challenge expiry window (`15` minutes). */
inline constexpr int64_t kCustomerChallengeTtlSeconds = 900LL;

/** @brief Base Unix epoch timestamp for deterministic event synthesis. */
inline constexpr int64_t kBaseEpochSeconds = 1'764'000'000LL;

/** @brief Default deterministic dataset seed shared bit-for-bit with Java. */
inline constexpr uint64_t kDefaultPaymentDatasetSeed = 0xE22C0FFEEULL;

/** @brief Batch slice capacity for rail-partitioned open strategy dispatch. */
inline constexpr size_t kRailBatchCapacity = 256;

/** @brief Number of live checkout requests in the Stage 4 gateway check. */
inline constexpr size_t kGatewayCheckRequestCount = 2'097'152;

/** @brief Total pre-populated idempotency records across all slices. */
inline constexpr size_t kGatewayTotalIdempotencyEntries = 524'288;

/** @brief Representative external card-network authorization RTT (`120 ms`). */
inline constexpr double kExternalBankRoundTripMs = 120.0;

// =============================================================================
// Domain Enumerations
// =============================================================================

/** @brief Geographic regulatory regions affecting PSD2 / SCA and fees. */
enum class RegionCode : uint8_t {
  kUs = 0,
  kEuPsd2 = 1,
  kUk = 2,
  kApac = 3,
};

/** @brief Identifier for the five registered payment rail plugins. */
enum class PaymentRailId : uint8_t {
  kCard3ds = 0,
  kDigitalWallet = 1,
  kSepaBankDebit = 2,
  kBnplInstallment = 3,
  kCorporateInvoice = 4,
};

/** @brief Discrete lifecycle event types driving the payment state machine. */
enum class PaymentEventType : uint8_t {
  kConfirmPayment = 0,
  kCompleteCustomerAction = 1,
  kProviderAuthWebhook = 2,
  kCaptureFunds = 3,
  kSettleBatch = 4,
  kRefundPayment = 5,
  kCancelIntent = 6,
};

/** @brief Outcome returned by a `PaymentRailStrategy` evaluation. */
enum class RailVerdict : uint8_t {
  kApproveImmediate = 0,
  kRequireCustomerAction = 1,
  kPendingAsyncBank = 2,
  kDecline = 3,
};

/** @brief Standardized decline / cancellation / refund reason codes. */
enum class ReasonCode : uint8_t {
  kNone = 0,
  kRiskThresholdExceeded = 1,
  kMandateLimitExceeded = 2,
  kTicketOutOfBounds = 3,
  kCustomerAbandoned = 4,
  kChallengeFailedOrExpired = 5,
  kBankRejectedMandate = 6,
  kMerchantRequestedVoid = 7,
  kCustomerRequestedRefund = 8,
  kRetryLimitExceeded = 9,
};

/** @brief Closed index tag for histogram accounting across all 9 states. */
enum class PaymentStateTag : uint8_t {
  kCreated = 0,
  kRequiresCustomerAction = 1,
  kAuthorizing = 2,
  kAuthorized = 3,
  kCaptured = 4,
  kSettled = 5,
  kRefunded = 6,
  kCanceled = 7,
  kDeclined = 8,
};

// =============================================================================
// Merchant Policy & Semantic Request / Result Structs
// =============================================================================

/**
 * @brief Merchant-level risk, SCA exemption, fee discount, and capture mode.
 *
 * Mirrors Stripe's `capture_method`: when `auto_capture` is `true`, immediate
 * rail approvals transition straight into `Captured`; when `false`, funds hold
 * in `Authorized` awaiting an explicit `kCaptureFunds` event.
 */
struct MerchantPolicy {
  uint64_t merchant_id = 0;
  uint32_t sca_exemption_limit_cents = 0;
  uint16_t negotiated_discount_bps = 0;
  uint16_t max_risk_score = 0;
  RegionCode merchant_region = RegionCode::kUs;
  bool auto_capture = false;
};

/** @brief Immutable catalog mapping merchant IDs to production policies. */
struct MerchantPolicyCatalog {
  absl::flat_hash_map<uint64_t, MerchantPolicy> policies;
  MerchantPolicy fallback_policy;

  /**
   * @brief Looks up a merchant's policy, falling back to platform defaults.
   * @param merchant_id Target merchant identifier.
   * @return Const reference to the resolved policy.
   */
  const MerchantPolicy& FindOrFallback(uint64_t merchant_id) const noexcept {
    const auto it = policies.find(merchant_id);
    return it != policies.end() ? it->second : fallback_policy;
  }
};

/** @brief Semantic input struct for evaluating a payment rail strategy. */
struct RailEvaluationRequest {
  uint64_t intent_id = 0;
  uint64_t merchant_id = 0;
  int64_t event_epoch_s = 0;
  uint32_t amount_cents = 0;
  uint16_t risk_score = 0;
  uint8_t attempt_count = 0;
  RegionCode issuer_region = RegionCode::kUs;
  MerchantPolicy merchant_policy{};
};

/** @brief Semantic value result returned by a payment rail strategy. */
struct RailEvaluationResult {
  RailVerdict verdict = RailVerdict::kDecline;
  uint32_t fee_cents = 0;
  uint32_t net_merchant_cents = 0;
  uint8_t settlement_days = 0;
  ReasonCode decline_reason = ReasonCode::kNone;
  uint64_t reference_token = 0;
};

/**
 * @brief Incoming lifecycle event carrying a real `uint64_t intent_id`
 *        (never a pre-resolved array offset) that must be looked up in the
 *        partition's open-addressed `intent_id -> slot` index.
 */
struct PaymentEvent {
  uint64_t intent_id = 0;
  uint64_t merchant_id = 0;
  int64_t event_epoch_s = 0;
  uint64_t external_ref_id = 0;
  uint32_t amount_cents = 0;
  uint16_t risk_score = 0;
  PaymentEventType type = PaymentEventType::kConfirmPayment;
  PaymentRailId rail_id = PaymentRailId::kCard3ds;
  RegionCode issuer_region = RegionCode::kUs;
  bool provider_approved = false;
  ReasonCode reason = ReasonCode::kNone;
};

/**
 * @brief One independent task partition (`4,096` intents, `16,384` events at
 *        scale) with its own open-addressed `intent_id -> slot` lookup table.
 */
struct PaymentSliceWorkload {
  uint32_t slice_id = 0;
  uint32_t intent_count = 0;
  std::vector<uint64_t> intent_ids;
  std::vector<uint32_t> initial_amounts_cents;
  std::vector<int64_t> created_epochs_s;
  absl::flat_hash_map<uint64_t, uint32_t> intent_index;
  std::vector<PaymentEvent> events;
};

/** @brief Full `1,024`-slice workload shared across all architectures. */
struct PaymentWorkload {
  size_t total_intents = 0;
  size_t total_events = 0;
  std::vector<PaymentSliceWorkload> slices;
};

/** @brief Authoritative domain audit checksum verified across all variants. */
struct PaymentLedgerSummary {
  uint64_t total_authorized_cents = 0;
  uint64_t total_captured_cents = 0;
  uint64_t total_settled_net_cents = 0;
  uint64_t total_fee_cents = 0;
  uint64_t total_refunded_cents = 0;
  uint64_t rejected_illegal_transitions = 0;
  uint64_t state_audit_checksum = 0;
  std::array<uint64_t, kPaymentStateCount> final_state_counts{};

  bool operator==(const PaymentLedgerSummary& other) const = default;
};

/** @brief Execution telemetry returned by a multi-core transition wave. */
struct OrchestratorRunResult {
  PaymentLedgerSummary summary;
  double wall_ms = 0.0;
  double task_p50_ms = 0.0;
  double task_p99_ms = 0.0;
  size_t live_intent_ram_bytes = 0;
  size_t transition_alloc_bytes = 0;
  uint64_t transition_alloc_count = 0;
};

// =============================================================================
// OPEN BOUNDARY: Pluggable Payment Rail Strategy Interface & C++20 Concept
// =============================================================================

/**
 * @brief Open runtime plugin boundary for payment rails (Card, Wallet, SEPA,
 *        BNPL, Invoice). New payment providers implement this interface in
 *        separate compilation units without modifying the core state machine.
 */
class IPaymentRailStrategy {
 public:
  virtual ~IPaymentRailStrategy() = default;

  /**
   * @brief Returns the stable identifier of this rail plugin.
   * @return Registered `PaymentRailId` enum tag.
   */
  virtual PaymentRailId RailId() const noexcept = 0;

  /**
   * @brief Evaluates a single payment confirmation request against rail rules.
   * @param request Semantic confirmation request and merchant policy.
   * @return Deterministic verdict, fee calculation, and settlement timing.
   */
  virtual RailEvaluationResult Evaluate(
      const RailEvaluationRequest& request) const noexcept = 0;

  /**
   * @brief Coarse-grained batched evaluation over homogeneous rail requests.
   * @param requests Contiguous span of requests routed to this rail.
   * @param results Pre-allocated output span matching `requests.size()`.
   */
  virtual void EvaluateBatch(
      std::span<const RailEvaluationRequest> requests,
      std::span<RailEvaluationResult> results) const noexcept = 0;
};

/** @brief Registry of the five open payment rail plugin implementations. */
struct OpenRailStrategyRegistry {
  std::array<std::unique_ptr<IPaymentRailStrategy>, kPaymentRailCount> rails;

  /**
   * @brief Resolves a rail plugin by ID.
   * @param id Target payment rail identifier.
   * @return Const reference to the registered `IPaymentRailStrategy` plugin.
   */
  const IPaymentRailStrategy& Get(PaymentRailId id) const noexcept {
    return *rails[static_cast<size_t>(id)];
  }
};

/**
 * @brief Creates the production open plugin registry (implemented in separate
 *        translation unit `payment_rail_plugins.cc`).
 * @return Initialized `OpenRailStrategyRegistry` owning all five rail plugins.
 */
OpenRailStrategyRegistry CreateOpenRailStrategyRegistry();

/**
 * @brief C++20 Concept defining the compile-time contract for static rail
 *        strategies (used in Stage 4 to evaluate closing the plugin boundary).
 */
template <typename T>
concept PaymentRailConcept =
    requires(const T& rail, const RailEvaluationRequest& req) {
      { rail.RailId() } noexcept -> std::same_as<PaymentRailId>;
      { rail.Evaluate(req) } noexcept -> std::same_as<RailEvaluationResult>;
    };

// =============================================================================
// CLOSED BOUNDARY: Algebraic Sum-Type Payment State Machine (`std::variant`)
// =============================================================================

/** @brief Initial state: intent created, no payment method confirmed yet. */
struct CreatedStateData {
  int64_t created_epoch_s = 0;
  uint32_t expected_amount_cents = 0;
};

/** @brief Paused awaiting customer 3DS / SCA or BNPL redirect completion. */
struct RequiresCustomerActionStateData {
  uint64_t challenge_id = 0;
  int64_t challenge_deadline_epoch_s = 0;
  uint32_t amount_cents = 0;
  uint32_t fee_cents = 0;
  uint8_t settlement_days = 0;
  uint8_t attempt_count = 0;
  PaymentRailId rail_id = PaymentRailId::kCard3ds;
};

/** @brief Dispatched to external bank/mandate network; awaiting webhook. */
struct AuthorizingStateData {
  uint64_t provider_ref_id = 0;
  int64_t submitted_epoch_s = 0;
  uint32_t amount_cents = 0;
  uint32_t fee_cents = 0;
  uint8_t settlement_days = 0;
  uint8_t attempt_count = 0;
  PaymentRailId rail_id = PaymentRailId::kSepaBankDebit;
};

/** @brief Funds held on customer account; eligible for capture or cancel. */
struct AuthorizedStateData {
  uint64_t auth_code = 0;
  int64_t auth_expires_epoch_s = 0;
  uint32_t authorized_cents = 0;
  uint32_t fee_cents = 0;
  uint8_t settlement_days = 0;
  PaymentRailId rail_id = PaymentRailId::kCard3ds;
};

/** @brief Funds captured; awaiting settlement payout or pre-settle refund. */
struct CapturedStateData {
  uint64_t auth_code = 0;
  uint64_t capture_id = 0;
  int64_t captured_epoch_s = 0;
  uint32_t captured_cents = 0;
  uint32_t fee_cents = 0;
  uint8_t settlement_days = 0;
  PaymentRailId rail_id = PaymentRailId::kCard3ds;
};

/** @brief Net payout settled to merchant; eligible for post-settle refund. */
struct SettledStateData {
  uint64_t settlement_batch_id = 0;
  int64_t settled_epoch_s = 0;
  uint32_t net_payout_cents = 0;
  uint32_t fee_cents = 0;
  PaymentRailId rail_id = PaymentRailId::kCard3ds;
};

/** @brief Terminal reversal state after refunding captured or settled funds. */
struct RefundedStateData {
  uint64_t refund_id = 0;
  int64_t refunded_epoch_s = 0;
  uint32_t refunded_cents = 0;
  ReasonCode refund_reason = ReasonCode::kCustomerRequestedRefund;
};

/** @brief Terminal void state before funds were captured. */
struct CanceledStateData {
  int64_t canceled_epoch_s = 0;
  ReasonCode cancel_reason = ReasonCode::kCustomerAbandoned;
};

/** @brief Declined authorization state; permits retries up to retry cap. */
struct DeclinedStateData {
  int64_t declined_epoch_s = 0;
  uint32_t expected_amount_cents = 0;
  ReasonCode decline_reason = ReasonCode::kRiskThresholdExceeded;
  uint8_t attempt_count = 0;
};

/**
 * @brief Closed algebraic sum type representing the exact legal states of a
 *        PaymentIntent. Illegal field combinations are unrepresentable at
 *        compile time, stale fields from prior states cannot linger across
 *        transitions, and active state data lives inline by value (`48B`).
 */
using PaymentState =
    std::variant<CreatedStateData, RequiresCustomerActionStateData,
                 AuthorizingStateData, AuthorizedStateData, CapturedStateData,
                 SettledStateData, RefundedStateData, CanceledStateData,
                 DeclinedStateData>;

/** @brief Inline value-oriented `PaymentIntent` (`56B`, 1 CPU cache line). */
struct VariantPaymentIntent {
  uint64_t intent_id = 0;
  PaymentState state;
};

/** @brief Side-effect deltas emitted by a single state transition. */
struct TransitionLedgerDelta {
  uint64_t authorized_cents = 0;
  uint64_t captured_cents = 0;
  uint64_t settled_net_cents = 0;
  uint64_t fee_cents = 0;
  uint64_t refunded_cents = 0;
  bool accepted = false;
};

/** @brief Pure transition output for the closed `std::variant` state machine.
 */
struct VariantTransitionOutcome {
  PaymentState next_state;
  TransitionLedgerDelta delta;
};

/**
 * @brief Semantic context passed into state transition handlers so `Created`
 *        and `Declined` can evaluate the rail strategy on confirmation events
 *        without extra pre-check virtual calls.
 */
struct OpenTransitionContext {
  PaymentEvent event{};
  const MerchantPolicyCatalog* catalog = nullptr;
  const OpenRailStrategyRegistry* registry = nullptr;
};

/**
 * @brief Centralized, pure, compiler-exhaustive state transition function.
 * @param current Current closed `PaymentState`.
 * @param ctx Semantic event plus merchant catalog and open rail registry.
 * @return Next `PaymentState` plus financial ledger delta.
 */
VariantTransitionOutcome ApplyClosedTransition(
    const PaymentState& current, const OpenTransitionContext& ctx) noexcept;

/**
 * @brief Cohesive input bundle when a `RailEvaluationResult` has already been
 *        computed ahead of state transition (e.g., Stage 4 `EvaluateBatch` or
 *        live checkout gateway).
 */
struct PreEvaluatedTransitionContext {
  PaymentEvent event{};
  MerchantPolicy policy{};
  RailEvaluationResult rail_result{};
};

/**
 * @brief Applies a transition when a `RailEvaluationResult` has already been
 *        computed (e.g., after `EvaluateBatch` in Stage 4).
 * @param current Current closed `PaymentState`.
 * @param ctx Cohesive event, merchant policy, and pre-evaluated rail result.
 * @return Next `PaymentState` plus financial ledger delta.
 */
VariantTransitionOutcome ApplyPreEvaluatedClosedTransition(
    const PaymentState& current,
    const PreEvaluatedTransitionContext& ctx) noexcept;

/**
 * @brief Maps any closed `PaymentState` to its `PaymentStateTag` index.
 * @param state Active `PaymentState` variant value.
 * @return Zero-based `PaymentStateTag` enumerator (`0..8`).
 */
PaymentStateTag GetStateTag(const PaymentState& state) noexcept;

/**
 * @brief Computes deterministic 64-bit payload audit fingerprint.
 * @param state Active `PaymentState` variant value.
 * @return 64-bit payload fingerprint matching Java 25 bit-for-bit.
 */
uint64_t ComputeVariantAuditFingerprint(const PaymentState& state) noexcept;

// =============================================================================
// Stage 1: Day-1 Boolean-Flag Payment Record (`152B`, 8 Operational Booleans)
// =============================================================================

/**
 * @brief Day-1 flat record tracking lifecycle progress with eight operational
 *        boolean flags and shared fields across all states. Exposes 2^8 = 256
 *        flag combinations (247 illegal) and retains stale fields across
 *        transitions (e.g., `challenge_id` remaining non-zero after decline).
 */
struct FlagSoupPaymentRecord {
  uint64_t intent_id = 0;
  int64_t created_epoch_s = 0;
  uint64_t challenge_id = 0;
  int64_t challenge_deadline_epoch_s = 0;
  uint64_t provider_ref_id = 0;
  int64_t submitted_epoch_s = 0;
  uint64_t auth_code = 0;
  int64_t auth_expires_epoch_s = 0;
  uint64_t capture_id = 0;
  int64_t captured_epoch_s = 0;
  uint64_t settlement_batch_id = 0;
  int64_t settled_epoch_s = 0;
  uint64_t refund_id = 0;
  int64_t refunded_epoch_s = 0;
  int64_t terminated_epoch_s = 0;
  uint32_t expected_amount_cents = 0;
  uint32_t active_amount_cents = 0;
  uint32_t fee_cents = 0;
  uint32_t net_payout_cents = 0;
  uint32_t refunded_cents = 0;
  uint8_t settlement_days = 0;
  uint8_t attempt_count = 0;
  PaymentRailId rail_id = PaymentRailId::kCard3ds;
  ReasonCode reason = ReasonCode::kNone;
  // Eight operational booleans -> 2^8 = 256 combinations (247 illegal).
  bool requires_action = false;
  bool is_authorizing = false;
  bool is_authorized = false;
  bool is_captured = false;
  bool is_settled = false;
  bool is_refunded = false;
  bool is_canceled = false;
  bool is_declined = false;
};

/**
 * @brief Applies one `PaymentEvent` to a `FlagSoupPaymentRecord` in place.
 * @param rec Mutable boolean-flag payment record updated in place.
 * @param ev Incoming lifecycle event.
 * @param catalog Read-only merchant policy catalog.
 * @return Financial ledger delta emitted by the event.
 */
TransitionLedgerDelta ApplyFlagSoupEvent(
    FlagSoupPaymentRecord& rec, const PaymentEvent& ev,
    const MerchantPolicyCatalog& catalog) noexcept;

// =============================================================================
// Stage 2A & 2B: Classic GoF State Interfaces (Separate Compilation Unit)
// =============================================================================

class IStatefulGofPaymentState;

/** @brief Value-returned transition result for stateful GoF states. */
struct StatefulGofTransitionOutcome {
  std::unique_ptr<IStatefulGofPaymentState> next_state;
  TransitionLedgerDelta delta;
  size_t allocated_bytes = 0;
  uint64_t alloc_count = 0;
};

/** @brief Value-returned initial allocation result (zero out-pointers). */
struct InitialStatefulGofAllocation {
  std::unique_ptr<IStatefulGofPaymentState> state;
  size_t allocated_bytes = 0;
};

/**
 * @brief Stage 2A Classic GoF State interface where each concrete subclass
 *        owns only its legal state fields and allocates the successor state
 *        object on the heap (single `HandleEvent` virtual dispatch per event).
 */
class IStatefulGofPaymentState {
 public:
  virtual ~IStatefulGofPaymentState() = default;

  /**
   * @brief Handles an incoming event in a single virtual dispatch.
   * @param ctx Event, merchant policy catalog, and open rail strategy registry.
   * @return Heap-allocated successor state (if transitioned) and ledger delta.
   */
  virtual StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const = 0;

  /**
   * @brief Returns the tag of this concrete state for post-run auditing.
   * @return Closed `PaymentStateTag` identifier.
   */
  virtual PaymentStateTag Tag() const noexcept = 0;

  /**
   * @brief Returns the heap size of this concrete state instance.
   * @return Estimated glibc allocator chunk footprint in bytes.
   */
  virtual size_t DynamicSizeBytes() const noexcept = 0;

  /**
   * @brief Computes deterministic audit fingerprint over this state's fields.
   * @return 64-bit state payload fingerprint.
   */
  virtual uint64_t AuditFingerprint() const noexcept = 0;
};

/**
 * @brief Allocates the initial `Created` stateful GoF state object.
 * @param initial_data Creation timestamp and expected payment amount.
 * @return Heap-allocated initial GoF state and allocator byte estimate.
 */
InitialStatefulGofAllocation CreateInitialStatefulGofState(
    CreatedStateData initial_data);

class IFlyweightGofPaymentState;

/**
 * @brief Stage 2B Shared mutable context required when GoF states become
 *        stateless flyweight singletons (`152B` per intent, 3 cache lines).
 */
struct FlyweightPaymentContext {
  uint64_t intent_id = 0;
  const IFlyweightGofPaymentState* current_state = nullptr;
  int64_t created_epoch_s = 0;
  uint64_t challenge_id = 0;
  int64_t challenge_deadline_epoch_s = 0;
  uint64_t provider_ref_id = 0;
  int64_t submitted_epoch_s = 0;
  uint64_t auth_code = 0;
  int64_t auth_expires_epoch_s = 0;
  uint64_t capture_id = 0;
  int64_t captured_epoch_s = 0;
  uint64_t settlement_batch_id = 0;
  int64_t settled_epoch_s = 0;
  uint64_t refund_id = 0;
  int64_t refunded_epoch_s = 0;
  int64_t terminated_epoch_s = 0;
  uint32_t expected_amount_cents = 0;
  uint32_t active_amount_cents = 0;
  uint32_t fee_cents = 0;
  uint32_t net_payout_cents = 0;
  uint32_t refunded_cents = 0;
  uint8_t settlement_days = 0;
  uint8_t attempt_count = 0;
  PaymentRailId rail_id = PaymentRailId::kCard3ds;
  ReasonCode reason = ReasonCode::kNone;
};

/**
 * @brief Stage 2B Stateless Flyweight GoF State singleton interface (single
 *        `HandleEvent` virtual dispatch per event, zero transition allocs).
 */
class IFlyweightGofPaymentState {
 public:
  virtual ~IFlyweightGofPaymentState() = default;

  /**
   * @brief Mutates `ctx` in place and updates `ctx.current_state`.
   * @param ctx Mutable shared flyweight payment context.
   * @param input Incoming event, merchant policy catalog, and rail registry.
   * @return Financial ledger delta emitted by the transition.
   */
  virtual TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept = 0;

  /**
   * @brief Returns the tag of this singleton state for post-run auditing.
   * @return Closed `PaymentStateTag` identifier.
   */
  virtual PaymentStateTag Tag() const noexcept = 0;

  /**
   * @brief Computes deterministic audit fingerprint over active state fields.
   * @param ctx Shared flyweight payment context holding active fields.
   * @return 64-bit state payload fingerprint.
   */
  virtual uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept = 0;
};

/**
 * @brief Returns the singleton `Created` flyweight GoF state pointer.
 * @return Non-owning pointer to the static `Created` flyweight state.
 */
const IFlyweightGofPaymentState* GetInitialFlyweightGofState() noexcept;

// =============================================================================
// Pre-Allocated Active Session Pools (Separating Pool Setup From Steady State)
// =============================================================================

/** @brief Pre-allocated `4.19M`-intent session pool for Stage 1 (`FlagBased`).
 */
struct FlagSoupSessionPool {
  std::vector<std::vector<FlagSoupPaymentRecord>> slices;

  /**
   * @brief Resets all pre-allocated slice slots to initial `Created` state.
   * @param workload Partitioned workload supplying IDs, amounts, and epochs.
   */
  void ResetToInitialCreated(const PaymentWorkload& workload);
};

/** @brief Pre-allocated `4.19M`-intent session pool for Stage 2A
 * (`StatefulGoF`). */
struct StatefulGofSessionPool {
  /** @brief Per-intent slot pairing identity with a heap-allocated GoF state.
   */
  struct Slot {
    uint64_t intent_id = 0;
    std::unique_ptr<IStatefulGofPaymentState> state;
  };
  std::vector<std::vector<Slot>> slices;

  /**
   * @brief Resets all slice slots to freshly allocated `Created` GoF states.
   * @param workload Partitioned workload supplying IDs, amounts, and epochs.
   */
  void ResetToInitialCreated(const PaymentWorkload& workload);
};

/** @brief Pre-allocated `4.19M`-intent session pool for Stage 2B
 * (`FlyweightGoF`). */
struct FlyweightGofSessionPool {
  std::vector<std::vector<FlyweightPaymentContext>> slices;

  /**
   * @brief Resets all slice contexts to point to the `Created` singleton state.
   * @param workload Partitioned workload supplying IDs, amounts, and epochs.
   */
  void ResetToInitialCreated(const PaymentWorkload& workload);
};

/** @brief Pre-allocated `4.19M`-intent session pool for Stage 3 & 4
 * (`std::variant`). */
struct VariantSessionPool {
  std::vector<std::vector<VariantPaymentIntent>> slices;

  /**
   * @brief Resets all inline `VariantPaymentIntent` slots to
   * `CreatedStateData`.
   * @param workload Partitioned workload supplying IDs, amounts, and epochs.
   */
  void ResetToInitialCreated(const PaymentWorkload& workload);
};

// =============================================================================
// Dataset Synthesis & Steady-State Wave Execution Entrypoints
// =============================================================================

/**
 * @brief Builds the deterministic 512-merchant policy catalog.
 * @return Populated `MerchantPolicyCatalog` matching Java 25 bit-for-bit.
 */
MerchantPolicyCatalog BuildMerchantPolicyCatalog();

/** @brief Semantic configuration for `BuildPaymentWorkload`. */
struct WorkloadBuildConfig {
  size_t total_intents = kScaleIntentCount;
  size_t slice_count = kParallelSliceCount;
  uint64_t seed = kDefaultPaymentDatasetSeed;
};

/**
 * @brief Generates a realistic, Zipfian, interleaved multi-wave payment
 *        workload with real `uint64_t intent_id` keys matching Java
 *        bit-for-bit.
 * @param config Intent scale, slice count, and deterministic SplitMix64 seed.
 * @return Partitioned `PaymentWorkload` with per-slice hash indexes and events.
 */
PaymentWorkload BuildPaymentWorkload(const WorkloadBuildConfig& config);

/**
 * @brief Cohesive configuration bundle for steady-state multi-core wave runs
 *        (eliminating 4-5 loose positional arguments across wave entrypoints).
 */
struct WaveExecutionConfig {
  const PaymentWorkload* workload = nullptr;
  const MerchantPolicyCatalog* catalog = nullptr;
  const OpenRailStrategyRegistry* registry = nullptr;
  size_t worker_threads = kNodeWorkerThreads;
};

/**
 * @brief Stage 1: Executes steady-state transition waves on
 *        `FlagSoupSessionPool`.
 * @param config Workload, merchant catalog, and worker thread count.
 * @param pool Pre-allocated boolean-flag session pool.
 * @return Multi-core throughput, task latency, RAM, and ledger summary.
 */
OrchestratorRunResult ExecuteFlagSoupWave(const WaveExecutionConfig& config,
                                          FlagSoupSessionPool& pool);

/**
 * @brief Stage 2A: Open Strategy + stateful heap-allocated GoF State objects.
 * @param config Workload, merchant catalog, open rail registry, and threads.
 * @param pool Pre-allocated stateful GoF session pool.
 * @return Multi-core throughput, task latency, heap churn, and ledger summary.
 */
OrchestratorRunResult ExecuteStatefulGofWave(const WaveExecutionConfig& config,
                                             StatefulGofSessionPool& pool);

/**
 * @brief Stage 2B: Open Strategy + stateless Flyweight GoF State singletons.
 * @param config Workload, merchant catalog, open rail registry, and threads.
 * @param pool Pre-allocated flyweight context session pool.
 * @return Multi-core throughput, task latency, RAM, and ledger summary.
 */
OrchestratorRunResult ExecuteFlyweightGofWave(const WaveExecutionConfig& config,
                                              FlyweightGofSessionPool& pool);

/**
 * @brief Stage 3: Open Strategy + closed inline `std::variant` state machine.
 * @param config Workload, merchant catalog, open rail registry, and threads.
 * @param pool Pre-allocated inline `std::variant` session pool.
 * @return Multi-core throughput, task latency, RAM, and ledger summary.
 */
OrchestratorRunResult ExecuteModernVariantWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool);

/**
 * @brief Stage 4 Check A1: Closed `std::variant` rail strategy + variant FSM.
 * @param config Workload, merchant catalog, and worker thread count.
 * @param pool Pre-allocated inline `std::variant` session pool.
 * @return Multi-core throughput, task latency, RAM, and ledger summary.
 */
OrchestratorRunResult ExecuteClosedVariantStrategyWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool);

/**
 * @brief Stage 4 Check A2: Static C++20 `Concept` rail strategy + variant FSM.
 * @param config Workload, merchant catalog, and worker thread count.
 * @param pool Pre-allocated inline `std::variant` session pool.
 * @return Multi-core throughput, task latency, RAM, and ledger summary.
 */
OrchestratorRunResult ExecuteStaticConceptStrategyWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool);

/**
 * @brief Stage 4 Check B: Rail-partitioned batched open Strategy + variant FSM.
 * @param config Workload, merchant catalog, open rail registry, and threads.
 * @param pool Pre-allocated inline `std::variant` session pool.
 * @return Multi-core throughput, task latency, RAM, and ledger summary.
 */
OrchestratorRunResult ExecuteBatchedOpenStrategyWave(
    const WaveExecutionConfig& config, VariantSessionPool& pool);

// =============================================================================
// Stage 4 Macro Reality Check: Live Checkout Gateway Request Path
// =============================================================================

/** @brief Mode selecting open vs. closed rail strategy in the live gateway. */
enum class GatewayStrategyMode : uint8_t {
  kOpenVirtualPlugin = 0,
  kClosedVariantDispatch = 1,
  kStaticConceptDispatch = 2,
};

/** @brief Pre-populated per-slice idempotency hash tables for gateway checks.
 */
struct GatewayIdempotencyIndex {
  size_t requests_per_slice = 0;
  std::vector<absl::flat_hash_map<uint64_t, uint32_t>> slices;
};

/** @brief Semantic configuration bundle for `ExecuteLiveGatewayCheck`. */
struct LiveGatewayRunConfig {
  const PaymentWorkload* workload = nullptr;
  const MerchantPolicyCatalog* catalog = nullptr;
  const OpenRailStrategyRegistry* registry = nullptr;
  const GatewayIdempotencyIndex* idempotency_index = nullptr;
  GatewayStrategyMode mode = GatewayStrategyMode::kOpenVirtualPlugin;
  size_t worker_threads = kNodeWorkerThreads;
};

/** @brief Output summary for the Stage 4 live gateway request check. */
struct GatewayCheckResult {
  uint64_t processed_requests = 0;
  uint64_t idempotent_replays = 0;
  uint64_t total_fee_cents = 0;
  double wall_ms = 0.0;
  double task_p50_ms = 0.0;
  double task_p99_ms = 0.0;
  double ns_per_request = 0.0;
};

/**
 * @brief Builds the realistic per-slice idempotency index off the hot path.
 * @param workload Partitioned payment workload.
 * @return Populated `GatewayIdempotencyIndex` across all `1,024` task slices.
 */
GatewayIdempotencyIndex BuildGatewayIdempotencyIndex(
    const PaymentWorkload& workload);

/**
 * @brief Runs realistic live checkout gateway requests (idempotency hash-map
 *        lookup + merchant policy hash-map lookup + rail strategy evaluation +
 *        closed state transition) across `1,024` task slices.
 * @param config Workload, catalog, registry, idempotency index, and dispatch
 *        mode.
 * @return Gateway throughput, task tail latency, and fee verification summary.
 */
GatewayCheckResult ExecuteLiveGatewayCheck(const LiveGatewayRunConfig& config);

}  // namespace hotpath::episode22

#endif  // HOTPATH_COMMON_PAYMENT_ORCHESTRATOR_PAYMENT_ORCHESTRATOR_H_
