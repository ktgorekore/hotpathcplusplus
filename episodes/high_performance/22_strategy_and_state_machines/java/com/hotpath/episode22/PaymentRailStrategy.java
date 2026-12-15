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

import com.hotpath.episode22.PaymentDomain.PaymentRailId;
import com.hotpath.episode22.PaymentDomain.RailEvaluationRequest;
import com.hotpath.episode22.PaymentDomain.RailEvaluationResult;

/**
 * OPEN BOUNDARY: Pluggable payment rail Strategy interface (plus a closed sealed alternative used
 * in Stage 4 to measure the architectural and performance trade-off of closing an open plugin
 * boundary).
 */
public interface PaymentRailStrategy {

  /** Stable identifier of this payment rail plugin. */
  PaymentRailId railId();

  /** Evaluates one payment confirmation against rail-specific fee, risk, and SCA rules. */
  RailEvaluationResult evaluate(RailEvaluationRequest request);

  /**
   * Coarse-grained batched evaluation over homogeneous requests for this rail, tested in Stage 4B
   * against single-pass stateful evaluation.
   */
  void evaluateBatch(RailEvaluationRequest[] requests, RailEvaluationResult[] results, int count);

  /** Registry holding the five open payment rail plugin implementations. */
  final class OpenRegistry {
    private final PaymentRailStrategy[] strategies;

    private OpenRegistry(PaymentRailStrategy[] strategies) {
      this.strategies = strategies;
    }

    public static OpenRegistry createProductionRegistry() {
      PaymentRailStrategy[] plugins = new PaymentRailStrategy[PaymentDomain.PAYMENT_RAIL_COUNT];
      plugins[PaymentRailId.CARD_3DS.ordinal()] = new Card3dsRailPlugin();
      plugins[PaymentRailId.DIGITAL_WALLET.ordinal()] = new DigitalWalletRailPlugin();
      plugins[PaymentRailId.SEPA_BANK_DEBIT.ordinal()] = new SepaBankDebitRailPlugin();
      plugins[PaymentRailId.BNPL_INSTALLMENT.ordinal()] = new BnplInstallmentRailPlugin();
      plugins[PaymentRailId.CORPORATE_INVOICE.ordinal()] = new CorporateInvoiceRailPlugin();
      return new OpenRegistry(plugins);
    }

    public PaymentRailStrategy get(PaymentRailId railId) {
      return strategies[railId.ordinal()];
    }

    public PaymentRailStrategy getByOrdinal(int railOrdinal) {
      return strategies[railOrdinal];
    }
  }

  final class Card3dsRailPlugin implements PaymentRailStrategy {
    @Override
    public PaymentRailId railId() {
      return PaymentRailId.CARD_3DS;
    }

    @Override
    public RailEvaluationResult evaluate(RailEvaluationRequest request) {
      return PaymentDomain.evaluateCard3dsRule(request);
    }

    @Override
    public void evaluateBatch(
        RailEvaluationRequest[] requests, RailEvaluationResult[] results, int count) {
      for (int i = 0; i < count; i++) {
        results[i] = PaymentDomain.evaluateCard3dsRule(requests[i]);
      }
    }
  }

  final class DigitalWalletRailPlugin implements PaymentRailStrategy {
    @Override
    public PaymentRailId railId() {
      return PaymentRailId.DIGITAL_WALLET;
    }

    @Override
    public RailEvaluationResult evaluate(RailEvaluationRequest request) {
      return PaymentDomain.evaluateDigitalWalletRule(request);
    }

    @Override
    public void evaluateBatch(
        RailEvaluationRequest[] requests, RailEvaluationResult[] results, int count) {
      for (int i = 0; i < count; i++) {
        results[i] = PaymentDomain.evaluateDigitalWalletRule(requests[i]);
      }
    }
  }

  final class SepaBankDebitRailPlugin implements PaymentRailStrategy {
    @Override
    public PaymentRailId railId() {
      return PaymentRailId.SEPA_BANK_DEBIT;
    }

    @Override
    public RailEvaluationResult evaluate(RailEvaluationRequest request) {
      return PaymentDomain.evaluateSepaDebitRule(request);
    }

    @Override
    public void evaluateBatch(
        RailEvaluationRequest[] requests, RailEvaluationResult[] results, int count) {
      for (int i = 0; i < count; i++) {
        results[i] = PaymentDomain.evaluateSepaDebitRule(requests[i]);
      }
    }
  }

  final class BnplInstallmentRailPlugin implements PaymentRailStrategy {
    @Override
    public PaymentRailId railId() {
      return PaymentRailId.BNPL_INSTALLMENT;
    }

    @Override
    public RailEvaluationResult evaluate(RailEvaluationRequest request) {
      return PaymentDomain.evaluateBnplRule(request);
    }

    @Override
    public void evaluateBatch(
        RailEvaluationRequest[] requests, RailEvaluationResult[] results, int count) {
      for (int i = 0; i < count; i++) {
        results[i] = PaymentDomain.evaluateBnplRule(requests[i]);
      }
    }
  }

  final class CorporateInvoiceRailPlugin implements PaymentRailStrategy {
    @Override
    public PaymentRailId railId() {
      return PaymentRailId.CORPORATE_INVOICE;
    }

    @Override
    public RailEvaluationResult evaluate(RailEvaluationRequest request) {
      return PaymentDomain.evaluateCorporateInvoiceRule(request);
    }

    @Override
    public void evaluateBatch(
        RailEvaluationRequest[] requests, RailEvaluationResult[] results, int count) {
      for (int i = 0; i < count; i++) {
        results[i] = PaymentDomain.evaluateCorporateInvoiceRule(requests[i]);
      }
    }
  }

  /**
   * Stage 4A comparison: closing the Strategy boundary using a sealed hierarchy + exhaustive switch
   * instead of keeping it open to plugins.
   */
  sealed interface ClosedRailPolicy
      permits ClosedRailPolicy.Card3ds,
          ClosedRailPolicy.DigitalWallet,
          ClosedRailPolicy.SepaDebit,
          ClosedRailPolicy.Bnpl,
          ClosedRailPolicy.CorporateInvoice {
    record Card3ds() implements ClosedRailPolicy {}

    record DigitalWallet() implements ClosedRailPolicy {}

    record SepaDebit() implements ClosedRailPolicy {}

    record Bnpl() implements ClosedRailPolicy {}

    record CorporateInvoice() implements ClosedRailPolicy {}

    ClosedRailPolicy[] SINGLETONS =
        new ClosedRailPolicy[] {
          new Card3ds(), new DigitalWallet(), new SepaDebit(), new Bnpl(), new CorporateInvoice()
        };

    static RailEvaluationResult evaluateClosed(
        PaymentRailId railId, RailEvaluationRequest request) {
      ClosedRailPolicy policy = SINGLETONS[railId.ordinal()];
      return switch (policy) {
        case Card3ds _ -> PaymentDomain.evaluateCard3dsRule(request);
        case DigitalWallet _ -> PaymentDomain.evaluateDigitalWalletRule(request);
        case SepaDebit _ -> PaymentDomain.evaluateSepaDebitRule(request);
        case Bnpl _ -> PaymentDomain.evaluateBnplRule(request);
        case CorporateInvoice _ -> PaymentDomain.evaluateCorporateInvoiceRule(request);
      };
    }
  }
}
