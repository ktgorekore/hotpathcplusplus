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
 * @file payment_gof_states.cc
 * @brief Separate compilation unit implementing both honest Classic GoF State
 *        architectures (Stage 2A Stateful Heap Objects and Stage 2B Stateless
 *        Flyweight Singletons + Shared Mutable Context).
 *
 * Each concrete stateful GoF class wraps its semantic `*StateData` struct (zero
 * multi-scalar constructors) and performs a single `HandleEvent` virtual
 * dispatch per event, calling `IPaymentRailStrategy::Evaluate` directly inside
 * `Created` and `Declined`.
 */

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <utility>

#include "common/payment_orchestrator/payment_orchestrator.h"
#include "common/payment_orchestrator/payment_rail_rules.h"

namespace hotpath::episode22 {
namespace {

/** @brief glibc 64-bit malloc alignment granularity for heap accounting. */
constexpr size_t kMallocAlignmentBytes = 16;

/** @brief glibc 64-bit malloc per-chunk metadata overhead (size header). */
constexpr size_t kMallocChunkHeaderBytes = 8;

/** @brief Minimum usable glibc 64-bit malloc chunk footprint. */
constexpr size_t kMallocMinChunkBytes = 32;

constexpr size_t EstimateHeapBlockBytes(size_t object_bytes) noexcept {
  const size_t raw = object_bytes + kMallocChunkHeaderBytes;
  const size_t rounded =
      ((raw + kMallocAlignmentBytes - 1) / kMallocAlignmentBytes) *
      kMallocAlignmentBytes;
  return rounded < kMallocMinChunkBytes ? kMallocMinChunkBytes : rounded;
}

// =============================================================================
// Stage 2A: Stateful Heap-Allocated GoF Payment States (Single Virtual Call)
// =============================================================================

template <typename ConcreteState, typename StatePayload>
StatefulGofTransitionOutcome MakeStatefulTransition(
    const TransitionLedgerDelta& delta, StatePayload payload) {
  StatefulGofTransitionOutcome out{};
  out.next_state = std::make_unique<ConcreteState>(payload);
  out.delta = delta;
  out.allocated_bytes = EstimateHeapBlockBytes(sizeof(ConcreteState));
  out.alloc_count = 1;
  return out;
}

class StatefulCanceledState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulCanceledState(CanceledStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kCanceled;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return static_cast<uint64_t>(data_.canceled_epoch_s) ^
           (static_cast<uint64_t>(data_.cancel_reason) << kAuditShiftReason);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& /*ctx*/) const override {
    return StatefulGofTransitionOutcome{};
  }

 private:
  CanceledStateData data_;
};

class StatefulRefundedState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulRefundedState(RefundedStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kRefunded;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return data_.refund_id ^ static_cast<uint64_t>(data_.refunded_epoch_s) ^
           data_.refunded_cents ^
           (static_cast<uint64_t>(data_.refund_reason) << kAuditShiftReason);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& /*ctx*/) const override {
    return StatefulGofTransitionOutcome{};
  }

 private:
  RefundedStateData data_;
};

class StatefulSettledState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulSettledState(SettledStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kSettled;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return data_.settlement_batch_id ^
           static_cast<uint64_t>(data_.settled_epoch_s) ^
           data_.net_payout_cents ^
           (static_cast<uint64_t>(data_.fee_cents) << kAuditShiftFee) ^
           static_cast<uint64_t>(data_.rail_id);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const override {
    const PaymentEvent& ev = ctx.event;
    if (ev.type != PaymentEventType::kRefundPayment) {
      return StatefulGofTransitionOutcome{};
    }
    const uint32_t gross_settled = data_.net_payout_cents + data_.fee_cents;
    const uint32_t refund_cents =
        (ev.amount_cents > 0 && ev.amount_cents <= gross_settled)
            ? ev.amount_cents
            : gross_settled;
    return MakeStatefulTransition<StatefulRefundedState>(
        TransitionLedgerDelta{.refunded_cents = refund_cents, .accepted = true},
        RefundedStateData{
            .refund_id = ev.external_ref_id,
            .refunded_epoch_s = ev.event_epoch_s,
            .refunded_cents = refund_cents,
            .refund_reason = ev.reason,
        });
  }

 private:
  SettledStateData data_;
};

class StatefulCapturedState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulCapturedState(CapturedStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kCaptured;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return data_.auth_code ^ data_.capture_id ^
           static_cast<uint64_t>(data_.captured_epoch_s) ^
           data_.captured_cents ^
           (static_cast<uint64_t>(data_.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(data_.settlement_days)
            << kAuditShiftSettleDays) ^
           static_cast<uint64_t>(data_.rail_id);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const override {
    const PaymentEvent& ev = ctx.event;
    if (ev.type == PaymentEventType::kSettleBatch) {
      const uint32_t net_payout = data_.captured_cents - data_.fee_cents;
      return MakeStatefulTransition<StatefulSettledState>(
          TransitionLedgerDelta{.settled_net_cents = net_payout,
                                .accepted = true},
          SettledStateData{
              .settlement_batch_id = ev.external_ref_id,
              .settled_epoch_s = ev.event_epoch_s,
              .net_payout_cents = net_payout,
              .fee_cents = data_.fee_cents,
              .rail_id = data_.rail_id,
          });
    }
    if (ev.type == PaymentEventType::kRefundPayment) {
      const uint32_t refund_cents =
          (ev.amount_cents > 0 && ev.amount_cents <= data_.captured_cents)
              ? ev.amount_cents
              : data_.captured_cents;
      return MakeStatefulTransition<StatefulRefundedState>(
          TransitionLedgerDelta{.refunded_cents = refund_cents,
                                .accepted = true},
          RefundedStateData{
              .refund_id = ev.external_ref_id,
              .refunded_epoch_s = ev.event_epoch_s,
              .refunded_cents = refund_cents,
              .refund_reason = ev.reason,
          });
    }
    return StatefulGofTransitionOutcome{};
  }

 private:
  CapturedStateData data_;
};

class StatefulAuthorizedState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulAuthorizedState(AuthorizedStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kAuthorized;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return data_.auth_code ^ static_cast<uint64_t>(data_.auth_expires_epoch_s) ^
           data_.authorized_cents ^
           (static_cast<uint64_t>(data_.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(data_.settlement_days)
            << kAuditShiftSettleDays) ^
           static_cast<uint64_t>(data_.rail_id);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const override {
    const PaymentEvent& ev = ctx.event;
    if (ev.type == PaymentEventType::kCaptureFunds) {
      if (ev.event_epoch_s <= data_.auth_expires_epoch_s) {
        const uint32_t capture_cents =
            (ev.amount_cents > 0 && ev.amount_cents <= data_.authorized_cents)
                ? ev.amount_cents
                : data_.authorized_cents;
        const uint32_t effective_fee = std::min(data_.fee_cents, capture_cents);
        return MakeStatefulTransition<StatefulCapturedState>(
            TransitionLedgerDelta{.captured_cents = capture_cents,
                                  .fee_cents = effective_fee,
                                  .accepted = true},
            CapturedStateData{
                .auth_code = data_.auth_code,
                .capture_id = ev.external_ref_id,
                .captured_epoch_s = ev.event_epoch_s,
                .captured_cents = capture_cents,
                .fee_cents = effective_fee,
                .settlement_days = data_.settlement_days,
                .rail_id = data_.rail_id,
            });
      }
      return MakeStatefulTransition<StatefulCanceledState>(
          TransitionLedgerDelta{.accepted = true},
          CanceledStateData{
              .canceled_epoch_s = ev.event_epoch_s,
              .cancel_reason = ReasonCode::kCustomerAbandoned,
          });
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      return MakeStatefulTransition<StatefulCanceledState>(
          TransitionLedgerDelta{.accepted = true},
          CanceledStateData{
              .canceled_epoch_s = ev.event_epoch_s,
              .cancel_reason = ev.reason,
          });
    }
    return StatefulGofTransitionOutcome{};
  }

 private:
  AuthorizedStateData data_;
};

class StatefulDeclinedState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulDeclinedState(DeclinedStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kDeclined;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return static_cast<uint64_t>(data_.declined_epoch_s) ^
           data_.expected_amount_cents ^
           (static_cast<uint64_t>(data_.decline_reason) << kAuditShiftReason) ^
           (static_cast<uint64_t>(data_.attempt_count) << kAuditShiftAttempt);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const override;

 private:
  DeclinedStateData data_;
};

class StatefulRequiresActionState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulRequiresActionState(RequiresCustomerActionStateData data)
      : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kRequiresCustomerAction;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return data_.challenge_id ^
           static_cast<uint64_t>(data_.challenge_deadline_epoch_s) ^
           data_.amount_cents ^
           (static_cast<uint64_t>(data_.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(data_.settlement_days)
            << kAuditShiftSettleDays) ^
           (static_cast<uint64_t>(data_.attempt_count)
            << kAuditShiftActionAttempt) ^
           static_cast<uint64_t>(data_.rail_id);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const override {
    const PaymentEvent& ev = ctx.event;
    if (ev.type == PaymentEventType::kCompleteCustomerAction) {
      if (ev.provider_approved &&
          ev.event_epoch_s <= data_.challenge_deadline_epoch_s) {
        return MakeStatefulTransition<StatefulAuthorizedState>(
            TransitionLedgerDelta{.authorized_cents = data_.amount_cents,
                                  .accepted = true},
            AuthorizedStateData{
                .auth_code = ev.external_ref_id,
                .auth_expires_epoch_s =
                    ev.event_epoch_s + kAuthorizationHoldSeconds,
                .authorized_cents = data_.amount_cents,
                .fee_cents = data_.fee_cents,
                .settlement_days = data_.settlement_days,
                .rail_id = data_.rail_id,
            });
      }
      return MakeStatefulTransition<StatefulDeclinedState>(
          TransitionLedgerDelta{.accepted = true},
          DeclinedStateData{
              .declined_epoch_s = ev.event_epoch_s,
              .expected_amount_cents = data_.amount_cents,
              .decline_reason = ReasonCode::kChallengeFailedOrExpired,
              .attempt_count = data_.attempt_count,
          });
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      return MakeStatefulTransition<StatefulCanceledState>(
          TransitionLedgerDelta{.accepted = true},
          CanceledStateData{
              .canceled_epoch_s = ev.event_epoch_s,
              .cancel_reason = ev.reason,
          });
    }
    return StatefulGofTransitionOutcome{};
  }

 private:
  RequiresCustomerActionStateData data_;
};

class StatefulAuthorizingState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulAuthorizingState(AuthorizingStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kAuthorizing;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return data_.provider_ref_id ^
           static_cast<uint64_t>(data_.submitted_epoch_s) ^ data_.amount_cents ^
           (static_cast<uint64_t>(data_.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(data_.settlement_days)
            << kAuditShiftSettleDays) ^
           (static_cast<uint64_t>(data_.attempt_count)
            << kAuditShiftActionAttempt) ^
           static_cast<uint64_t>(data_.rail_id);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const override {
    const PaymentEvent& ev = ctx.event;
    if (ev.type == PaymentEventType::kProviderAuthWebhook) {
      if (ev.provider_approved) {
        return MakeStatefulTransition<StatefulAuthorizedState>(
            TransitionLedgerDelta{.authorized_cents = data_.amount_cents,
                                  .accepted = true},
            AuthorizedStateData{
                .auth_code = ev.external_ref_id,
                .auth_expires_epoch_s =
                    ev.event_epoch_s + kAuthorizationHoldSeconds,
                .authorized_cents = data_.amount_cents,
                .fee_cents = data_.fee_cents,
                .settlement_days = data_.settlement_days,
                .rail_id = data_.rail_id,
            });
      }
      return MakeStatefulTransition<StatefulDeclinedState>(
          TransitionLedgerDelta{.accepted = true},
          DeclinedStateData{
              .declined_epoch_s = ev.event_epoch_s,
              .expected_amount_cents = data_.amount_cents,
              .decline_reason = ReasonCode::kBankRejectedMandate,
              .attempt_count = data_.attempt_count,
          });
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      return MakeStatefulTransition<StatefulCanceledState>(
          TransitionLedgerDelta{.accepted = true},
          CanceledStateData{
              .canceled_epoch_s = ev.event_epoch_s,
              .cancel_reason = ev.reason,
          });
    }
    return StatefulGofTransitionOutcome{};
  }

 private:
  AuthorizingStateData data_;
};

StatefulGofTransitionOutcome EvaluateAndBuildStatefulConfirm(
    uint32_t expected_amount_cents, uint8_t next_attempt,
    const OpenTransitionContext& ctx) {
  const PaymentEvent& ev = ctx.event;
  const MerchantPolicy& policy = ctx.catalog->FindOrFallback(ev.merchant_id);
  const RailEvaluationResult rail =
      ctx.registry->Get(ev.rail_id)
          .Evaluate(RailEvaluationRequest{
              .intent_id = ev.intent_id,
              .merchant_id = ev.merchant_id,
              .event_epoch_s = ev.event_epoch_s,
              .amount_cents = expected_amount_cents,
              .risk_score = ev.risk_score,
              .attempt_count = next_attempt,
              .issuer_region = ev.issuer_region,
              .merchant_policy = policy,
          });

  switch (rail.verdict) {
    case RailVerdict::kApproveImmediate:
      if (policy.auto_capture) {
        return MakeStatefulTransition<StatefulCapturedState>(
            TransitionLedgerDelta{
                .authorized_cents = expected_amount_cents,
                .captured_cents = expected_amount_cents,
                .fee_cents = rail.fee_cents,
                .accepted = true,
            },
            CapturedStateData{
                .auth_code = rail.reference_token,
                .capture_id = ev.external_ref_id,
                .captured_epoch_s = ev.event_epoch_s,
                .captured_cents = expected_amount_cents,
                .fee_cents = rail.fee_cents,
                .settlement_days = rail.settlement_days,
                .rail_id = ev.rail_id,
            });
      }
      return MakeStatefulTransition<StatefulAuthorizedState>(
          TransitionLedgerDelta{.authorized_cents = expected_amount_cents,
                                .accepted = true},
          AuthorizedStateData{
              .auth_code = rail.reference_token,
              .auth_expires_epoch_s =
                  ev.event_epoch_s + kAuthorizationHoldSeconds,
              .authorized_cents = expected_amount_cents,
              .fee_cents = rail.fee_cents,
              .settlement_days = rail.settlement_days,
              .rail_id = ev.rail_id,
          });
    case RailVerdict::kRequireCustomerAction:
      return MakeStatefulTransition<StatefulRequiresActionState>(
          TransitionLedgerDelta{.accepted = true},
          RequiresCustomerActionStateData{
              .challenge_id = rail.reference_token,
              .challenge_deadline_epoch_s =
                  ev.event_epoch_s + kCustomerChallengeTtlSeconds,
              .amount_cents = expected_amount_cents,
              .fee_cents = rail.fee_cents,
              .settlement_days = rail.settlement_days,
              .attempt_count = next_attempt,
              .rail_id = ev.rail_id,
          });
    case RailVerdict::kPendingAsyncBank:
      return MakeStatefulTransition<StatefulAuthorizingState>(
          TransitionLedgerDelta{.accepted = true},
          AuthorizingStateData{
              .provider_ref_id = rail.reference_token,
              .submitted_epoch_s = ev.event_epoch_s,
              .amount_cents = expected_amount_cents,
              .fee_cents = rail.fee_cents,
              .settlement_days = rail.settlement_days,
              .attempt_count = next_attempt,
              .rail_id = ev.rail_id,
          });
    case RailVerdict::kDecline:
      return MakeStatefulTransition<StatefulDeclinedState>(
          TransitionLedgerDelta{.accepted = true},
          DeclinedStateData{
              .declined_epoch_s = ev.event_epoch_s,
              .expected_amount_cents = expected_amount_cents,
              .decline_reason = rail.decline_reason,
              .attempt_count = next_attempt,
          });
  }
  return StatefulGofTransitionOutcome{};
}

StatefulGofTransitionOutcome StatefulDeclinedState::HandleEvent(
    const OpenTransitionContext& ctx) const {
  const PaymentEvent& ev = ctx.event;
  if (ev.type == PaymentEventType::kConfirmPayment &&
      data_.attempt_count < kMaxConfirmationAttempts &&
      ctx.catalog != nullptr && ctx.registry != nullptr) {
    return EvaluateAndBuildStatefulConfirm(
        data_.expected_amount_cents,
        static_cast<uint8_t>(data_.attempt_count + 1), ctx);
  }
  if (ev.type == PaymentEventType::kCancelIntent) {
    return MakeStatefulTransition<StatefulCanceledState>(
        TransitionLedgerDelta{.accepted = true},
        CanceledStateData{
            .canceled_epoch_s = ev.event_epoch_s,
            .cancel_reason = ev.reason,
        });
  }
  return StatefulGofTransitionOutcome{};
}

class StatefulCreatedState final : public IStatefulGofPaymentState {
 public:
  explicit StatefulCreatedState(CreatedStateData data) : data_(data) {}

  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kCreated;
  }
  size_t DynamicSizeBytes() const noexcept override {
    return EstimateHeapBlockBytes(sizeof(*this));
  }
  uint64_t AuditFingerprint() const noexcept override {
    return static_cast<uint64_t>(data_.created_epoch_s) ^
           (static_cast<uint64_t>(data_.expected_amount_cents)
            << kAuditShiftAmount);
  }
  StatefulGofTransitionOutcome HandleEvent(
      const OpenTransitionContext& ctx) const override {
    const PaymentEvent& ev = ctx.event;
    if (ev.type == PaymentEventType::kConfirmPayment &&
        ctx.catalog != nullptr && ctx.registry != nullptr) {
      return EvaluateAndBuildStatefulConfirm(data_.expected_amount_cents,
                                             kInitialConfirmationAttempt, ctx);
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      return MakeStatefulTransition<StatefulCanceledState>(
          TransitionLedgerDelta{.accepted = true},
          CanceledStateData{
              .canceled_epoch_s = ev.event_epoch_s,
              .cancel_reason = ev.reason,
          });
    }
    return StatefulGofTransitionOutcome{};
  }

 private:
  CreatedStateData data_;
};

// =============================================================================
// Stage 2B: Stateless Flyweight GoF State Singletons + Shared Mutable Context
// =============================================================================

const IFlyweightGofPaymentState* GetFlyweightState(
    PaymentStateTag tag) noexcept;

TransitionLedgerDelta ApplyFlyweightConfirm(
    FlyweightPaymentContext& ctx, uint8_t next_attempt,
    const OpenTransitionContext& input) noexcept {
  const PaymentEvent& ev = input.event;
  const MerchantPolicy& policy = input.catalog->FindOrFallback(ev.merchant_id);
  const RailEvaluationResult rail =
      input.registry->Get(ev.rail_id)
          .Evaluate(RailEvaluationRequest{
              .intent_id = ctx.intent_id,
              .merchant_id = ev.merchant_id,
              .event_epoch_s = ev.event_epoch_s,
              .amount_cents = ctx.expected_amount_cents,
              .risk_score = ev.risk_score,
              .attempt_count = next_attempt,
              .issuer_region = ev.issuer_region,
              .merchant_policy = policy,
          });

  ctx.attempt_count = next_attempt;
  ctx.rail_id = ev.rail_id;
  ctx.active_amount_cents = ctx.expected_amount_cents;
  ctx.fee_cents = rail.fee_cents;
  ctx.settlement_days = rail.settlement_days;

  switch (rail.verdict) {
    case RailVerdict::kApproveImmediate:
      ctx.auth_code = rail.reference_token;
      if (policy.auto_capture) {
        ctx.capture_id = ev.external_ref_id;
        ctx.captured_epoch_s = ev.event_epoch_s;
        ctx.current_state = GetFlyweightState(PaymentStateTag::kCaptured);
        return TransitionLedgerDelta{
            .authorized_cents = ctx.expected_amount_cents,
            .captured_cents = ctx.expected_amount_cents,
            .fee_cents = rail.fee_cents,
            .accepted = true,
        };
      }
      ctx.auth_expires_epoch_s = ev.event_epoch_s + kAuthorizationHoldSeconds;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kAuthorized);
      return TransitionLedgerDelta{
          .authorized_cents = ctx.expected_amount_cents,
          .accepted = true,
      };
    case RailVerdict::kRequireCustomerAction:
      ctx.challenge_id = rail.reference_token;
      ctx.challenge_deadline_epoch_s =
          ev.event_epoch_s + kCustomerChallengeTtlSeconds;
      ctx.current_state =
          GetFlyweightState(PaymentStateTag::kRequiresCustomerAction);
      return TransitionLedgerDelta{.accepted = true};
    case RailVerdict::kPendingAsyncBank:
      ctx.provider_ref_id = rail.reference_token;
      ctx.submitted_epoch_s = ev.event_epoch_s;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kAuthorizing);
      return TransitionLedgerDelta{.accepted = true};
    case RailVerdict::kDecline:
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = rail.decline_reason;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kDeclined);
      return TransitionLedgerDelta{.accepted = true};
  }
  return TransitionLedgerDelta{};
}

class FlyweightCreatedState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kCreated;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return static_cast<uint64_t>(ctx.created_epoch_s) ^
           (static_cast<uint64_t>(ctx.expected_amount_cents)
            << kAuditShiftAmount);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept override {
    const PaymentEvent& ev = input.event;
    if (ev.type == PaymentEventType::kConfirmPayment &&
        input.catalog != nullptr && input.registry != nullptr) {
      return ApplyFlyweightConfirm(ctx, kInitialConfirmationAttempt, input);
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ev.reason;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kCanceled);
      return TransitionLedgerDelta{.accepted = true};
    }
    return TransitionLedgerDelta{};
  }
};

class FlyweightRequiresActionState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kRequiresCustomerAction;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return ctx.challenge_id ^
           static_cast<uint64_t>(ctx.challenge_deadline_epoch_s) ^
           ctx.active_amount_cents ^
           (static_cast<uint64_t>(ctx.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(ctx.settlement_days)
            << kAuditShiftSettleDays) ^
           (static_cast<uint64_t>(ctx.attempt_count)
            << kAuditShiftActionAttempt) ^
           static_cast<uint64_t>(ctx.rail_id);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept override {
    const PaymentEvent& ev = input.event;
    if (ev.type == PaymentEventType::kCompleteCustomerAction) {
      if (ev.provider_approved &&
          ev.event_epoch_s <= ctx.challenge_deadline_epoch_s) {
        ctx.auth_code = ev.external_ref_id;
        ctx.auth_expires_epoch_s = ev.event_epoch_s + kAuthorizationHoldSeconds;
        ctx.current_state = GetFlyweightState(PaymentStateTag::kAuthorized);
        return TransitionLedgerDelta{
            .authorized_cents = ctx.active_amount_cents,
            .accepted = true,
        };
      }
      // Note: challenge_id remains non-zero on ctx (stale cross-state field).
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ReasonCode::kChallengeFailedOrExpired;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kDeclined);
      return TransitionLedgerDelta{.accepted = true};
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ev.reason;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kCanceled);
      return TransitionLedgerDelta{.accepted = true};
    }
    return TransitionLedgerDelta{};
  }
};

class FlyweightAuthorizingState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kAuthorizing;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return ctx.provider_ref_id ^ static_cast<uint64_t>(ctx.submitted_epoch_s) ^
           ctx.active_amount_cents ^
           (static_cast<uint64_t>(ctx.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(ctx.settlement_days)
            << kAuditShiftSettleDays) ^
           (static_cast<uint64_t>(ctx.attempt_count)
            << kAuditShiftActionAttempt) ^
           static_cast<uint64_t>(ctx.rail_id);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept override {
    const PaymentEvent& ev = input.event;
    if (ev.type == PaymentEventType::kProviderAuthWebhook) {
      if (ev.provider_approved) {
        ctx.auth_code = ev.external_ref_id;
        ctx.auth_expires_epoch_s = ev.event_epoch_s + kAuthorizationHoldSeconds;
        ctx.current_state = GetFlyweightState(PaymentStateTag::kAuthorized);
        return TransitionLedgerDelta{
            .authorized_cents = ctx.active_amount_cents,
            .accepted = true,
        };
      }
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ReasonCode::kBankRejectedMandate;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kDeclined);
      return TransitionLedgerDelta{.accepted = true};
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ev.reason;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kCanceled);
      return TransitionLedgerDelta{.accepted = true};
    }
    return TransitionLedgerDelta{};
  }
};

class FlyweightAuthorizedState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kAuthorized;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return ctx.auth_code ^ static_cast<uint64_t>(ctx.auth_expires_epoch_s) ^
           ctx.active_amount_cents ^
           (static_cast<uint64_t>(ctx.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(ctx.settlement_days)
            << kAuditShiftSettleDays) ^
           static_cast<uint64_t>(ctx.rail_id);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept override {
    const PaymentEvent& ev = input.event;
    if (ev.type == PaymentEventType::kCaptureFunds) {
      if (ev.event_epoch_s <= ctx.auth_expires_epoch_s) {
        const uint32_t capture_cents =
            (ev.amount_cents > 0 && ev.amount_cents <= ctx.active_amount_cents)
                ? ev.amount_cents
                : ctx.active_amount_cents;
        const uint32_t effective_fee = std::min(ctx.fee_cents, capture_cents);
        ctx.capture_id = ev.external_ref_id;
        ctx.captured_epoch_s = ev.event_epoch_s;
        ctx.active_amount_cents = capture_cents;
        ctx.fee_cents = effective_fee;
        ctx.current_state = GetFlyweightState(PaymentStateTag::kCaptured);
        return TransitionLedgerDelta{
            .captured_cents = capture_cents,
            .fee_cents = effective_fee,
            .accepted = true,
        };
      }
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ReasonCode::kCustomerAbandoned;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kCanceled);
      return TransitionLedgerDelta{.accepted = true};
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ev.reason;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kCanceled);
      return TransitionLedgerDelta{.accepted = true};
    }
    return TransitionLedgerDelta{};
  }
};

class FlyweightCapturedState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kCaptured;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return ctx.auth_code ^ ctx.capture_id ^
           static_cast<uint64_t>(ctx.captured_epoch_s) ^
           ctx.active_amount_cents ^
           (static_cast<uint64_t>(ctx.fee_cents) << kAuditShiftFee) ^
           (static_cast<uint64_t>(ctx.settlement_days)
            << kAuditShiftSettleDays) ^
           static_cast<uint64_t>(ctx.rail_id);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept override {
    const PaymentEvent& ev = input.event;
    if (ev.type == PaymentEventType::kSettleBatch) {
      const uint32_t net_payout = ctx.active_amount_cents - ctx.fee_cents;
      ctx.settlement_batch_id = ev.external_ref_id;
      ctx.settled_epoch_s = ev.event_epoch_s;
      ctx.net_payout_cents = net_payout;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kSettled);
      return TransitionLedgerDelta{
          .settled_net_cents = net_payout,
          .accepted = true,
      };
    }
    if (ev.type == PaymentEventType::kRefundPayment) {
      const uint32_t refund_cents =
          (ev.amount_cents > 0 && ev.amount_cents <= ctx.active_amount_cents)
              ? ev.amount_cents
              : ctx.active_amount_cents;
      ctx.refund_id = ev.external_ref_id;
      ctx.refunded_epoch_s = ev.event_epoch_s;
      ctx.refunded_cents = refund_cents;
      ctx.reason = ev.reason;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kRefunded);
      return TransitionLedgerDelta{
          .refunded_cents = refund_cents,
          .accepted = true,
      };
    }
    return TransitionLedgerDelta{};
  }
};

class FlyweightSettledState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kSettled;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return ctx.settlement_batch_id ^
           static_cast<uint64_t>(ctx.settled_epoch_s) ^ ctx.net_payout_cents ^
           (static_cast<uint64_t>(ctx.fee_cents) << kAuditShiftFee) ^
           static_cast<uint64_t>(ctx.rail_id);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept override {
    const PaymentEvent& ev = input.event;
    if (ev.type != PaymentEventType::kRefundPayment) {
      return TransitionLedgerDelta{};
    }
    const uint32_t gross_settled = ctx.net_payout_cents + ctx.fee_cents;
    const uint32_t refund_cents =
        (ev.amount_cents > 0 && ev.amount_cents <= gross_settled)
            ? ev.amount_cents
            : gross_settled;
    ctx.refund_id = ev.external_ref_id;
    ctx.refunded_epoch_s = ev.event_epoch_s;
    ctx.refunded_cents = refund_cents;
    ctx.reason = ev.reason;
    ctx.current_state = GetFlyweightState(PaymentStateTag::kRefunded);
    return TransitionLedgerDelta{
        .refunded_cents = refund_cents,
        .accepted = true,
    };
  }
};

class FlyweightRefundedState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kRefunded;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return ctx.refund_id ^ static_cast<uint64_t>(ctx.refunded_epoch_s) ^
           ctx.refunded_cents ^
           (static_cast<uint64_t>(ctx.reason) << kAuditShiftReason);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& /*ctx*/,
      const OpenTransitionContext& /*input*/) const noexcept override {
    return TransitionLedgerDelta{};
  }
};

class FlyweightCanceledState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kCanceled;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return static_cast<uint64_t>(ctx.terminated_epoch_s) ^
           (static_cast<uint64_t>(ctx.reason) << kAuditShiftReason);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& /*ctx*/,
      const OpenTransitionContext& /*input*/) const noexcept override {
    return TransitionLedgerDelta{};
  }
};

class FlyweightDeclinedState final : public IFlyweightGofPaymentState {
 public:
  PaymentStateTag Tag() const noexcept override {
    return PaymentStateTag::kDeclined;
  }
  uint64_t AuditFingerprint(
      const FlyweightPaymentContext& ctx) const noexcept override {
    return static_cast<uint64_t>(ctx.terminated_epoch_s) ^
           ctx.expected_amount_cents ^
           (static_cast<uint64_t>(ctx.reason) << kAuditShiftReason) ^
           (static_cast<uint64_t>(ctx.attempt_count) << kAuditShiftAttempt);
  }
  TransitionLedgerDelta HandleEvent(
      FlyweightPaymentContext& ctx,
      const OpenTransitionContext& input) const noexcept override {
    const PaymentEvent& ev = input.event;
    if (ev.type == PaymentEventType::kConfirmPayment &&
        ctx.attempt_count < kMaxConfirmationAttempts &&
        input.catalog != nullptr && input.registry != nullptr) {
      return ApplyFlyweightConfirm(
          ctx, static_cast<uint8_t>(ctx.attempt_count + 1), input);
    }
    if (ev.type == PaymentEventType::kCancelIntent) {
      ctx.terminated_epoch_s = ev.event_epoch_s;
      ctx.reason = ev.reason;
      ctx.current_state = GetFlyweightState(PaymentStateTag::kCanceled);
      return TransitionLedgerDelta{.accepted = true};
    }
    return TransitionLedgerDelta{};
  }
};

const IFlyweightGofPaymentState* GetFlyweightState(
    PaymentStateTag tag) noexcept {
  static const FlyweightCreatedState kCreated;
  static const FlyweightRequiresActionState kRequiresAction;
  static const FlyweightAuthorizingState kAuthorizing;
  static const FlyweightAuthorizedState kAuthorized;
  static const FlyweightCapturedState kCaptured;
  static const FlyweightSettledState kSettled;
  static const FlyweightRefundedState kRefunded;
  static const FlyweightCanceledState kCanceled;
  static const FlyweightDeclinedState kDeclined;

  switch (tag) {
    case PaymentStateTag::kCreated:
      return &kCreated;
    case PaymentStateTag::kRequiresCustomerAction:
      return &kRequiresAction;
    case PaymentStateTag::kAuthorizing:
      return &kAuthorizing;
    case PaymentStateTag::kAuthorized:
      return &kAuthorized;
    case PaymentStateTag::kCaptured:
      return &kCaptured;
    case PaymentStateTag::kSettled:
      return &kSettled;
    case PaymentStateTag::kRefunded:
      return &kRefunded;
    case PaymentStateTag::kCanceled:
      return &kCanceled;
    case PaymentStateTag::kDeclined:
      return &kDeclined;
  }
  return &kCreated;
}

}  // namespace

InitialStatefulGofAllocation CreateInitialStatefulGofState(
    CreatedStateData initial_data) {
  return InitialStatefulGofAllocation{
      .state = std::make_unique<StatefulCreatedState>(initial_data),
      .allocated_bytes = EstimateHeapBlockBytes(sizeof(StatefulCreatedState)),
  };
}

const IFlyweightGofPaymentState* GetInitialFlyweightGofState() noexcept {
  return GetFlyweightState(PaymentStateTag::kCreated);
}

}  // namespace hotpath::episode22
