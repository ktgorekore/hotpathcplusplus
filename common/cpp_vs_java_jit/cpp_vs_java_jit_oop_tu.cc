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
 * @file cpp_vs_java_jit_oop_tu.cc
 * @brief Separate translation unit defining concrete `Event` subclasses
 * (`LimitOrderEvent`, `CancelOrderEvent`, `ModifyOrderEvent`,
 * `PeggedOrderEvent`, `MarketHaltEvent`) and cross-TU factories
 * (`MakeEventByType`, `ConstructEventInPlace`).
 */

#include <cstdint>
#include <memory>
#include <new>

#include "common/cpp_vs_java_jit/cpp_vs_java_jit.h"

namespace hotpath::cpp_vs_java_jit {
namespace {

/**
 * @brief Limit Order event subclass (`type_tag == 0`, 99.9% of monomorphic
 * traffic).
 */
struct LimitOrderEvent final : Event {
  using Event::Event;

  [[nodiscard]] std::unique_ptr<OrderResult> ProcessHeapAlloc() const override {
    const std::int64_t gross = price * qty;
    return std::make_unique<OrderResult>(OrderResult{gross, gross >> 10});
  }

  [[nodiscard]] std::int64_t ProcessNoAlloc() const noexcept override {
    const std::int64_t gross = price * qty;
    return gross - (gross >> 10);
  }
};

/**
 * @brief Cancel Order event subclass (`type_tag == 1`).
 */
struct CancelOrderEvent final : Event {
  using Event::Event;

  [[nodiscard]] std::unique_ptr<OrderResult> ProcessHeapAlloc() const override {
    const std::int64_t gross = -(price * qty);
    return std::make_unique<OrderResult>(OrderResult{gross, 0});
  }

  [[nodiscard]] std::int64_t ProcessNoAlloc() const noexcept override {
    return -(price * qty);
  }
};

/**
 * @brief Modify Order event subclass (`type_tag == 2`).
 */
struct ModifyOrderEvent final : Event {
  using Event::Event;

  [[nodiscard]] std::unique_ptr<OrderResult> ProcessHeapAlloc() const override {
    const std::int64_t gross = price * (qty + 1);
    return std::make_unique<OrderResult>(OrderResult{gross, gross >> 9});
  }

  [[nodiscard]] std::int64_t ProcessNoAlloc() const noexcept override {
    return (price * (qty + 1)) - ((price * qty) >> 9);
  }
};

/**
 * @brief Pegged Order event subclass (`type_tag == 3`).
 */
struct PeggedOrderEvent final : Event {
  using Event::Event;

  [[nodiscard]] std::unique_ptr<OrderResult> ProcessHeapAlloc() const override {
    const std::int64_t gross = (price + 2) * qty;
    return std::make_unique<OrderResult>(OrderResult{gross, 1});
  }

  [[nodiscard]] std::int64_t ProcessNoAlloc() const noexcept override {
    return (price + 2) * qty;
  }
};

/**
 * @brief Market Halt emergency circuit-breaker event subclass (`type_tag ==
 * 4`).
 */
struct MarketHaltEvent final : Event {
  using Event::Event;

  [[nodiscard]] std::unique_ptr<OrderResult> ProcessHeapAlloc() const override {
    const std::int64_t gross =
        (price * qty * 3) ^ static_cast<std::int64_t>(symbol_id);
    return std::make_unique<OrderResult>(OrderResult{gross, 0});
  }

  [[nodiscard]] std::int64_t ProcessNoAlloc() const noexcept override {
    return (price * qty * 3) ^ static_cast<std::int64_t>(symbol_id);
  }
};

}  // namespace

std::unique_ptr<Event> MakeEventByType(EventSpec spec) {
  switch (spec.type_tag) {
    case kEventTagLimitOrder:
      return std::make_unique<LimitOrderEvent>(spec.price, spec.qty,
                                               spec.symbol_id, spec.type_tag);
    case kEventTagCancelOrder:
      return std::make_unique<CancelOrderEvent>(spec.price, spec.qty,
                                                spec.symbol_id, spec.type_tag);
    case kEventTagModifyOrder:
      return std::make_unique<ModifyOrderEvent>(spec.price, spec.qty,
                                                spec.symbol_id, spec.type_tag);
    case kEventTagPeggedOrder:
      return std::make_unique<PeggedOrderEvent>(spec.price, spec.qty,
                                                spec.symbol_id, spec.type_tag);
    default:
      return std::make_unique<MarketHaltEvent>(spec.price, spec.qty,
                                               spec.symbol_id, spec.type_tag);
  }
}

void ConstructEventInPlace(void* arena_slot, EventSpec spec) {
  switch (spec.type_tag) {
    case kEventTagLimitOrder:
      new (arena_slot)
          LimitOrderEvent(spec.price, spec.qty, spec.symbol_id, spec.type_tag);
      break;
    case kEventTagCancelOrder:
      new (arena_slot)
          CancelOrderEvent(spec.price, spec.qty, spec.symbol_id, spec.type_tag);
      break;
    case kEventTagModifyOrder:
      new (arena_slot)
          ModifyOrderEvent(spec.price, spec.qty, spec.symbol_id, spec.type_tag);
      break;
    case kEventTagPeggedOrder:
      new (arena_slot)
          PeggedOrderEvent(spec.price, spec.qty, spec.symbol_id, spec.type_tag);
      break;
    default:
      new (arena_slot)
          MarketHaltEvent(spec.price, spec.qty, spec.symbol_id, spec.type_tag);
      break;
  }
}

}  // namespace hotpath::cpp_vs_java_jit
