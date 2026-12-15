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
 * @file payment_rail_plugins.cc
 * @brief Separate compilation unit for the five open `IPaymentRailStrategy`
 *        payment rail plugins.
 *
 * Keeping concrete rail plugins in their own Bazel `cc_library` models real
 * multi-team plugin architecture: new payment providers can be added and
 * linked independently without editing or recompiling the core state engine,
 * and virtual dispatch across the plugin boundary reflects real cross-TU code.
 */

#include <cstddef>
#include <memory>
#include <span>

#include "common/payment_orchestrator/payment_orchestrator.h"
#include "common/payment_orchestrator/payment_rail_rules.h"

namespace hotpath::episode22 {
namespace {

/** @brief Open Strategy plugin for Card + PSD2 3DS payment processing. */
class Card3dsRailPlugin final : public IPaymentRailStrategy {
 public:
  PaymentRailId RailId() const noexcept override {
    return PaymentRailId::kCard3ds;
  }

  RailEvaluationResult Evaluate(
      const RailEvaluationRequest& request) const noexcept override {
    return EvaluateCard3dsRule(request);
  }

  void EvaluateBatch(
      std::span<const RailEvaluationRequest> requests,
      std::span<RailEvaluationResult> results) const noexcept override {
    const size_t count = requests.size();
    for (size_t i = 0; i < count; ++i) {
      results[i] = EvaluateCard3dsRule(requests[i]);
    }
  }
};

/** @brief Open Strategy plugin for tokenized Digital Wallets. */
class DigitalWalletRailPlugin final : public IPaymentRailStrategy {
 public:
  PaymentRailId RailId() const noexcept override {
    return PaymentRailId::kDigitalWallet;
  }

  RailEvaluationResult Evaluate(
      const RailEvaluationRequest& request) const noexcept override {
    return EvaluateDigitalWalletRule(request);
  }

  void EvaluateBatch(
      std::span<const RailEvaluationRequest> requests,
      std::span<RailEvaluationResult> results) const noexcept override {
    const size_t count = requests.size();
    for (size_t i = 0; i < count; ++i) {
      results[i] = EvaluateDigitalWalletRule(requests[i]);
    }
  }
};

/** @brief Open Strategy plugin for SEPA / ACH Direct Bank Debit. */
class SepaBankDebitRailPlugin final : public IPaymentRailStrategy {
 public:
  PaymentRailId RailId() const noexcept override {
    return PaymentRailId::kSepaBankDebit;
  }

  RailEvaluationResult Evaluate(
      const RailEvaluationRequest& request) const noexcept override {
    return EvaluateSepaDebitRule(request);
  }

  void EvaluateBatch(
      std::span<const RailEvaluationRequest> requests,
      std::span<RailEvaluationResult> results) const noexcept override {
    const size_t count = requests.size();
    for (size_t i = 0; i < count; ++i) {
      results[i] = EvaluateSepaDebitRule(requests[i]);
    }
  }
};

/** @brief Open Strategy plugin for BNPL 4-installment checkout. */
class BnplInstallmentRailPlugin final : public IPaymentRailStrategy {
 public:
  PaymentRailId RailId() const noexcept override {
    return PaymentRailId::kBnplInstallment;
  }

  RailEvaluationResult Evaluate(
      const RailEvaluationRequest& request) const noexcept override {
    return EvaluateBnplRule(request);
  }

  void EvaluateBatch(
      std::span<const RailEvaluationRequest> requests,
      std::span<RailEvaluationResult> results) const noexcept override {
    const size_t count = requests.size();
    for (size_t i = 0; i < count; ++i) {
      results[i] = EvaluateBnplRule(requests[i]);
    }
  }
};

/** @brief Open Strategy plugin for Corporate Net-30 B2B Invoices. */
class CorporateInvoiceRailPlugin final : public IPaymentRailStrategy {
 public:
  PaymentRailId RailId() const noexcept override {
    return PaymentRailId::kCorporateInvoice;
  }

  RailEvaluationResult Evaluate(
      const RailEvaluationRequest& request) const noexcept override {
    return EvaluateCorporateInvoiceRule(request);
  }

  void EvaluateBatch(
      std::span<const RailEvaluationRequest> requests,
      std::span<RailEvaluationResult> results) const noexcept override {
    const size_t count = requests.size();
    for (size_t i = 0; i < count; ++i) {
      results[i] = EvaluateCorporateInvoiceRule(requests[i]);
    }
  }
};

}  // namespace

OpenRailStrategyRegistry CreateOpenRailStrategyRegistry() {
  OpenRailStrategyRegistry registry;
  registry.rails[static_cast<size_t>(PaymentRailId::kCard3ds)] =
      std::make_unique<Card3dsRailPlugin>();
  registry.rails[static_cast<size_t>(PaymentRailId::kDigitalWallet)] =
      std::make_unique<DigitalWalletRailPlugin>();
  registry.rails[static_cast<size_t>(PaymentRailId::kSepaBankDebit)] =
      std::make_unique<SepaBankDebitRailPlugin>();
  registry.rails[static_cast<size_t>(PaymentRailId::kBnplInstallment)] =
      std::make_unique<BnplInstallmentRailPlugin>();
  registry.rails[static_cast<size_t>(PaymentRailId::kCorporateInvoice)] =
      std::make_unique<CorporateInvoiceRailPlugin>();
  return registry;
}

}  // namespace hotpath::episode22
