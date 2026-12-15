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
 * @file payment_orchestrator_test.cc
 * @brief Unit, invariant, stale-field, and cross-architecture bit-parity tests
 *        for Episode 22's Multi-Rail Payment Intent & Reconciliation Engine.
 */

#include "common/payment_orchestrator/payment_orchestrator.h"

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <variant>

#include "gtest/gtest.h"

namespace hotpath::episode22 {
namespace {

constexpr size_t kParityTestIntents = 65'536;
constexpr size_t kParityTestSlices = 64;
constexpr size_t kParityTestWorkers = 4;
constexpr uint64_t kParityTestSeed = 0x22BEEF001ULL;
constexpr size_t kSingleCpuCacheLineBytes = 64;

TEST(PaymentOrchestratorTest, EuPsd2CardTriggers3dsWhileWalletBypasses) {
  const OpenRailStrategyRegistry registry = CreateOpenRailStrategyRegistry();
  const MerchantPolicy eu_policy{
      .merchant_id = 42,
      .sca_exemption_limit_cents = 5'000,
      .negotiated_discount_bps = 20,
      .max_risk_score = 800,
      .merchant_region = RegionCode::kEuPsd2,
      .auto_capture = false,
  };
  const RailEvaluationRequest req{
      .intent_id = 1001,
      .merchant_id = 42,
      .event_epoch_s = kBaseEpochSeconds + 100,
      .amount_cents = 15'000,
      .risk_score = 450,
      .attempt_count = 1,
      .issuer_region = RegionCode::kEuPsd2,
      .merchant_policy = eu_policy,
  };

  const RailEvaluationResult card_res =
      registry.Get(PaymentRailId::kCard3ds).Evaluate(req);
  EXPECT_EQ(card_res.verdict, RailVerdict::kRequireCustomerAction);
  EXPECT_GT(card_res.fee_cents, 0U);

  const RailEvaluationResult wallet_res =
      registry.Get(PaymentRailId::kDigitalWallet).Evaluate(req);
  EXPECT_EQ(wallet_res.verdict, RailVerdict::kApproveImmediate);
  EXPECT_LT(wallet_res.fee_cents, card_res.fee_cents);
}

TEST(PaymentOrchestratorTest,
     AutoCaptureMerchantsTransitionStraightToCaptured) {
  const OpenRailStrategyRegistry registry = CreateOpenRailStrategyRegistry();
  MerchantPolicyCatalog catalog = BuildMerchantPolicyCatalog();
  // Merchant 3 has auto_capture == true (3 % 3 == 0); Merchant 1 has false.
  ASSERT_TRUE(catalog.FindOrFallback(3).auto_capture);
  ASSERT_FALSE(catalog.FindOrFallback(1).auto_capture);

  const PaymentState initial = CreatedStateData{
      .created_epoch_s = kBaseEpochSeconds,
      .expected_amount_cents = 8'000,
  };

  PaymentEvent auto_ev{};
  auto_ev.intent_id = 5001;
  auto_ev.merchant_id = 3;
  auto_ev.amount_cents = 8'000;
  auto_ev.risk_score = 100;
  auto_ev.event_epoch_s = kBaseEpochSeconds + 10;
  auto_ev.external_ref_id = 9001;
  auto_ev.type = PaymentEventType::kConfirmPayment;
  auto_ev.rail_id = PaymentRailId::kDigitalWallet;

  const VariantTransitionOutcome auto_out =
      ApplyClosedTransition(initial, OpenTransitionContext{
                                         .event = auto_ev,
                                         .catalog = &catalog,
                                         .registry = &registry,
                                     });
  ASSERT_TRUE(auto_out.delta.accepted);
  EXPECT_TRUE(std::holds_alternative<CapturedStateData>(auto_out.next_state));
  EXPECT_EQ(auto_out.delta.authorized_cents, 8'000U);
  EXPECT_EQ(auto_out.delta.captured_cents, 8'000U);

  PaymentEvent manual_ev = auto_ev;
  manual_ev.merchant_id = 1;
  const VariantTransitionOutcome manual_out =
      ApplyClosedTransition(initial, OpenTransitionContext{
                                         .event = manual_ev,
                                         .catalog = &catalog,
                                         .registry = &registry,
                                     });
  ASSERT_TRUE(manual_out.delta.accepted);
  EXPECT_TRUE(
      std::holds_alternative<AuthorizedStateData>(manual_out.next_state));
  EXPECT_EQ(manual_out.delta.authorized_cents, 8'000U);
  EXPECT_EQ(manual_out.delta.captured_cents, 0U);
}

TEST(PaymentOrchestratorTest, SepaAndBnplEnforceDomainLimits) {
  const OpenRailStrategyRegistry registry = CreateOpenRailStrategyRegistry();
  const MerchantPolicy us_policy{
      .merchant_id = 7,
      .sca_exemption_limit_cents = 10'000,
      .negotiated_discount_bps = 10,
      .max_risk_score = 850,
      .merchant_region = RegionCode::kUs,
      .auto_capture = false,
  };

  RailEvaluationRequest huge_sepa{
      .intent_id = 2001,
      .merchant_id = 7,
      .event_epoch_s = kBaseEpochSeconds + 50,
      .amount_cents = 1'500'000,
      .risk_score = 100,
      .attempt_count = 1,
      .issuer_region = RegionCode::kEuPsd2,
      .merchant_policy = us_policy,
  };
  const RailEvaluationResult sepa_decline =
      registry.Get(PaymentRailId::kSepaBankDebit).Evaluate(huge_sepa);
  EXPECT_EQ(sepa_decline.verdict, RailVerdict::kDecline);
  EXPECT_EQ(sepa_decline.decline_reason, ReasonCode::kMandateLimitExceeded);

  RailEvaluationRequest tiny_bnpl = huge_sepa;
  tiny_bnpl.amount_cents = 1'500;
  const RailEvaluationResult bnpl_decline =
      registry.Get(PaymentRailId::kBnplInstallment).Evaluate(tiny_bnpl);
  EXPECT_EQ(bnpl_decline.verdict, RailVerdict::kDecline);
  EXPECT_EQ(bnpl_decline.decline_reason, ReasonCode::kTicketOutOfBounds);
}

TEST(PaymentOrchestratorTest, ClosedStateMachineRejectsIllegalTransitions) {
  const OpenRailStrategyRegistry registry = CreateOpenRailStrategyRegistry();
  const MerchantPolicyCatalog catalog = BuildMerchantPolicyCatalog();

  PaymentState state = CreatedStateData{
      .created_epoch_s = kBaseEpochSeconds,
      .expected_amount_cents = 12'500,
  };

  PaymentEvent illegal_capture{};
  illegal_capture.intent_id = 99;
  illegal_capture.type = PaymentEventType::kCaptureFunds;
  illegal_capture.event_epoch_s = kBaseEpochSeconds + 10;
  const VariantTransitionOutcome cap_before_auth = ApplyClosedTransition(
      state, OpenTransitionContext{.event = illegal_capture});
  EXPECT_FALSE(cap_before_auth.delta.accepted);
  EXPECT_TRUE(
      std::holds_alternative<CreatedStateData>(cap_before_auth.next_state));

  // Merchant 1 has auto_capture == false -> transitions to Authorized
  PaymentEvent confirm{};
  confirm.intent_id = 99;
  confirm.type = PaymentEventType::kConfirmPayment;
  confirm.rail_id = PaymentRailId::kDigitalWallet;
  confirm.merchant_id = 1;
  confirm.amount_cents = 12'500;
  confirm.risk_score = 100;
  confirm.event_epoch_s = kBaseEpochSeconds + 20;
  const VariantTransitionOutcome confirmed =
      ApplyClosedTransition(state, OpenTransitionContext{
                                       .event = confirm,
                                       .catalog = &catalog,
                                       .registry = &registry,
                                   });
  ASSERT_TRUE(confirmed.delta.accepted);
  ASSERT_TRUE(
      std::holds_alternative<AuthorizedStateData>(confirmed.next_state));
  state = confirmed.next_state;

  PaymentEvent cancel{};
  cancel.intent_id = 99;
  cancel.type = PaymentEventType::kCancelIntent;
  cancel.event_epoch_s = kBaseEpochSeconds + 30;
  cancel.reason = ReasonCode::kCustomerAbandoned;
  const VariantTransitionOutcome canceled =
      ApplyClosedTransition(state, OpenTransitionContext{.event = cancel});
  ASSERT_TRUE(canceled.delta.accepted);
  ASSERT_TRUE(std::holds_alternative<CanceledStateData>(canceled.next_state));
  state = canceled.next_state;

  PaymentEvent late_capture{};
  late_capture.intent_id = 99;
  late_capture.type = PaymentEventType::kCaptureFunds;
  late_capture.event_epoch_s = kBaseEpochSeconds + 35;
  late_capture.external_ref_id = 777;
  const VariantTransitionOutcome rejected = ApplyClosedTransition(
      state, OpenTransitionContext{.event = late_capture});
  EXPECT_FALSE(rejected.delta.accepted);
  EXPECT_TRUE(std::holds_alternative<CanceledStateData>(rejected.next_state));
  EXPECT_EQ(rejected.delta.captured_cents, 0U);
}

TEST(PaymentOrchestratorTest,
     FlatRecordsRetainStaleFieldsAcrossTransitionsWhileVariantCannot) {
  // Demonstrates why even replacing 8 booleans with an enum on a flat struct
  // leaves stale cross-state data accessible in memory, whereas std::variant
  // overwrites the union with only the active state's legal fields.
  MerchantPolicyCatalog catalog;
  catalog.fallback_policy = MerchantPolicy{
      .merchant_id = 1,
      .sca_exemption_limit_cents = 2'000,
      .negotiated_discount_bps = 0,
      .max_risk_score = 800,
      .merchant_region = RegionCode::kEuPsd2,
      .auto_capture = false,
  };
  const OpenRailStrategyRegistry registry = CreateOpenRailStrategyRegistry();

  FlagSoupPaymentRecord flag_rec{};
  flag_rec.intent_id = 777;
  flag_rec.created_epoch_s = kBaseEpochSeconds;
  flag_rec.expected_amount_cents = 15'000;

  FlyweightPaymentContext fly_ctx{};
  fly_ctx.intent_id = 777;
  fly_ctx.current_state = GetInitialFlyweightGofState();
  fly_ctx.created_epoch_s = kBaseEpochSeconds;
  fly_ctx.expected_amount_cents = 15'000;

  PaymentState var_state = CreatedStateData{
      .created_epoch_s = kBaseEpochSeconds,
      .expected_amount_cents = 15'000,
  };

  // Step 1: EU Card checkout triggers 3DS challenge -> challenge_id populated.
  PaymentEvent confirm_3ds{};
  confirm_3ds.intent_id = 777;
  confirm_3ds.merchant_id = 1;
  confirm_3ds.amount_cents = 15'000;
  confirm_3ds.risk_score = 500;
  confirm_3ds.event_epoch_s = kBaseEpochSeconds + 10;
  confirm_3ds.type = PaymentEventType::kConfirmPayment;
  confirm_3ds.rail_id = PaymentRailId::kCard3ds;
  confirm_3ds.issuer_region = RegionCode::kEuPsd2;

  ASSERT_TRUE(ApplyFlagSoupEvent(flag_rec, confirm_3ds, catalog).accepted);
  ASSERT_TRUE(
      fly_ctx.current_state
          ->HandleEvent(fly_ctx, OpenTransitionContext{.event = confirm_3ds,
                                                       .catalog = &catalog,
                                                       .registry = &registry})
          .accepted);
  var_state = ApplyClosedTransition(
                  var_state, OpenTransitionContext{.event = confirm_3ds,
                                                   .catalog = &catalog,
                                                   .registry = &registry})
                  .next_state;

  EXPECT_NE(flag_rec.challenge_id, 0U);
  EXPECT_NE(fly_ctx.challenge_id, 0U);
  ASSERT_TRUE(
      std::holds_alternative<RequiresCustomerActionStateData>(var_state));

  // Step 2: Customer fails 3DS challenge -> transitions to Declined.
  PaymentEvent fail_3ds = confirm_3ds;
  fail_3ds.type = PaymentEventType::kCompleteCustomerAction;
  fail_3ds.provider_approved = false;
  fail_3ds.event_epoch_s = kBaseEpochSeconds + 45;

  ASSERT_TRUE(ApplyFlagSoupEvent(flag_rec, fail_3ds, catalog).accepted);
  ASSERT_TRUE(
      fly_ctx.current_state
          ->HandleEvent(fly_ctx, OpenTransitionContext{.event = fail_3ds})
          .accepted);
  var_state =
      ApplyClosedTransition(var_state, OpenTransitionContext{.event = fail_3ds})
          .next_state;

  // Flat records remain in Declined YET still retain non-zero stale
  // challenge_id! Meanwhile DeclinedStateData in std::variant has no
  // challenge_id member at all.
  EXPECT_TRUE(flag_rec.is_declined);
  EXPECT_NE(flag_rec.challenge_id, 0U);
  EXPECT_EQ(fly_ctx.current_state->Tag(), PaymentStateTag::kDeclined);
  EXPECT_NE(fly_ctx.challenge_id, 0U);
  EXPECT_TRUE(std::holds_alternative<DeclinedStateData>(var_state));
}

TEST(PaymentOrchestratorTest,
     StructLayoutDemonstratesSingleCacheLineVariantCompactness) {
  EXPECT_LE(sizeof(VariantPaymentIntent), kSingleCpuCacheLineBytes);
  EXPECT_LT(sizeof(VariantPaymentIntent), sizeof(FlyweightPaymentContext));
  EXPECT_LT(sizeof(VariantPaymentIntent), sizeof(FlagSoupPaymentRecord));
}

TEST(PaymentOrchestratorTest, AllSevenArchitecturesProduceBitIdenticalLedgers) {
  const MerchantPolicyCatalog catalog = BuildMerchantPolicyCatalog();
  const OpenRailStrategyRegistry registry = CreateOpenRailStrategyRegistry();
  const PaymentWorkload workload = BuildPaymentWorkload(WorkloadBuildConfig{
      .total_intents = kParityTestIntents,
      .slice_count = kParityTestSlices,
      .seed = kParityTestSeed,
  });

  const WaveExecutionConfig wave_cfg{
      .workload = &workload,
      .catalog = &catalog,
      .registry = &registry,
      .worker_threads = kParityTestWorkers,
  };

  FlagSoupSessionPool flag_pool;
  flag_pool.ResetToInitialCreated(workload);
  const OrchestratorRunResult v0 = ExecuteFlagSoupWave(wave_cfg, flag_pool);

  StatefulGofSessionPool stateful_pool;
  stateful_pool.ResetToInitialCreated(workload);
  const OrchestratorRunResult v1a =
      ExecuteStatefulGofWave(wave_cfg, stateful_pool);

  FlyweightGofSessionPool fly_pool;
  fly_pool.ResetToInitialCreated(workload);
  const OrchestratorRunResult v1b = ExecuteFlyweightGofWave(wave_cfg, fly_pool);

  VariantSessionPool var_pool;
  var_pool.ResetToInitialCreated(workload);
  const OrchestratorRunResult v2 = ExecuteModernVariantWave(wave_cfg, var_pool);

  var_pool.ResetToInitialCreated(workload);
  const OrchestratorRunResult v3a =
      ExecuteClosedVariantStrategyWave(wave_cfg, var_pool);

  var_pool.ResetToInitialCreated(workload);
  const OrchestratorRunResult v3b =
      ExecuteStaticConceptStrategyWave(wave_cfg, var_pool);

  var_pool.ResetToInitialCreated(workload);
  const OrchestratorRunResult v4 =
      ExecuteBatchedOpenStrategyWave(wave_cfg, var_pool);

  EXPECT_GT(v2.summary.total_authorized_cents, 0U);
  EXPECT_GT(v2.summary.total_captured_cents, 0U);
  EXPECT_GT(v2.summary.total_settled_net_cents, 0U);
  EXPECT_GT(v2.summary.total_fee_cents, 0U);
  EXPECT_GT(v2.summary.total_refunded_cents, 0U);
  EXPECT_GT(v2.summary.rejected_illegal_transitions, 0U);

  uint64_t total_final_intents = 0;
  for (uint64_t count : v2.summary.final_state_counts) {
    total_final_intents += count;
  }
  EXPECT_EQ(total_final_intents, kParityTestIntents);

  EXPECT_EQ(v0.summary, v2.summary);
  EXPECT_EQ(v1a.summary, v2.summary);
  EXPECT_EQ(v1b.summary, v2.summary);
  EXPECT_EQ(v3a.summary, v2.summary);
  EXPECT_EQ(v3b.summary, v2.summary);
  EXPECT_EQ(v4.summary, v2.summary);

  EXPECT_GT(v1a.transition_alloc_count, kParityTestIntents);
  EXPECT_GT(v1a.transition_alloc_bytes, 0U);
  EXPECT_EQ(v2.transition_alloc_count, 0U);
  EXPECT_EQ(v2.transition_alloc_bytes, 0U);
  EXPECT_LT(v2.live_intent_ram_bytes, v1b.live_intent_ram_bytes);

  std::printf(
      "CPP_PARITY_OK  auth=%llu cap=%llu settle=%llu fee=%llu ref=%llu "
      "rej=%llu audit=%llx\n",
      static_cast<unsigned long long>(v2.summary.total_authorized_cents),
      static_cast<unsigned long long>(v2.summary.total_captured_cents),
      static_cast<unsigned long long>(v2.summary.total_settled_net_cents),
      static_cast<unsigned long long>(v2.summary.total_fee_cents),
      static_cast<unsigned long long>(v2.summary.total_refunded_cents),
      static_cast<unsigned long long>(v2.summary.rejected_illegal_transitions),
      static_cast<unsigned long long>(v2.summary.state_audit_checksum));
}

TEST(PaymentOrchestratorTest, LiveGatewayModesProduceIdenticalFeesAndReplays) {
  const MerchantPolicyCatalog catalog = BuildMerchantPolicyCatalog();
  const OpenRailStrategyRegistry registry = CreateOpenRailStrategyRegistry();
  const PaymentWorkload workload = BuildPaymentWorkload(WorkloadBuildConfig{
      .total_intents = kParityTestIntents,
      .slice_count = kParityTestSlices,
      .seed = kParityTestSeed,
  });
  const GatewayIdempotencyIndex idem = BuildGatewayIdempotencyIndex(workload);

  const GatewayCheckResult open_res =
      ExecuteLiveGatewayCheck(LiveGatewayRunConfig{
          .workload = &workload,
          .catalog = &catalog,
          .registry = &registry,
          .idempotency_index = &idem,
          .mode = GatewayStrategyMode::kOpenVirtualPlugin,
          .worker_threads = kParityTestWorkers,
      });
  const GatewayCheckResult closed_var =
      ExecuteLiveGatewayCheck(LiveGatewayRunConfig{
          .workload = &workload,
          .catalog = &catalog,
          .registry = &registry,
          .idempotency_index = &idem,
          .mode = GatewayStrategyMode::kClosedVariantDispatch,
          .worker_threads = kParityTestWorkers,
      });
  const GatewayCheckResult static_concept =
      ExecuteLiveGatewayCheck(LiveGatewayRunConfig{
          .workload = &workload,
          .catalog = &catalog,
          .registry = &registry,
          .idempotency_index = &idem,
          .mode = GatewayStrategyMode::kStaticConceptDispatch,
          .worker_threads = kParityTestWorkers,
      });

  EXPECT_GT(open_res.processed_requests, 0U);
  EXPECT_GT(open_res.idempotent_replays, 0U);
  EXPECT_GT(open_res.total_fee_cents, 0U);
  EXPECT_EQ(open_res.processed_requests, closed_var.processed_requests);
  EXPECT_EQ(open_res.idempotent_replays, closed_var.idempotent_replays);
  EXPECT_EQ(open_res.total_fee_cents, closed_var.total_fee_cents);
  EXPECT_EQ(open_res.total_fee_cents, static_concept.total_fee_cents);
}

}  // namespace
}  // namespace hotpath::episode22
