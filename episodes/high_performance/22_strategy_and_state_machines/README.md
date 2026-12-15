<!--
  Copyright 2026 Hot Path C++ Authors

  Licensed under the Apache License, Version 2.0 (the "License");
  you may not use this file except in compliance with the License.
  You may obtain a copy of the License at

      http://www.apache.org/licenses/LICENSE-2.0

  Unless required by applicable law or agreed to in writing, software
  distributed under the License is distributed on an "AS IS" BASIS,
  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  See the License for the specific language governing permissions and
  limitations under the License.
-->

# Episode 22: Strategy vs. State Machines — Open Plugins vs. Closed Domain Rules (`PaymentOrchestrator` — C++20 & Java 25 LTS)

> **Official Companion Code, Multi-Rail Payment Intent & Reconciliation Engine, 16-Core Multi-Million-Intent Benchmarks, Dual-Compiler Archive Disassembly & Linux `perf stat` Suite for [Hot Path Engineering (`@HotPathEng`)](https://youtube.com/@HotPathEng) Episode 22.**  
> **Production Archive Disassembly (`Clang 18` & `GCC 13`):** [`assembly/godbolt_comparison.s`](./assembly/godbolt_comparison.s)  
> **Full Bare-Metal Telemetry Report:** [`BENCHMARK_REPORT.md`](./BENCHMARK_REPORT.md)

In the 1994 *Design Patterns* book, **Strategy** and **State** share the exact same UML class diagram: an open polymorphic interface with one concrete subclass per case. Anchored inside one realistic **Multi-Rail Payment Intent & Reconciliation Engine** (**`4,194,304` active concurrent `PaymentIntent` sessions** across **`1,024` partitions** with real `64-bit intent_id` hash-table lookups, **`16,777,216` interleaved lifecycle events**, and **`2,097,152` live checkout gateway requests** on **16 physical AMD Zen 4 cores**), Episode 22 demonstrates why matching each boundary to *how it grows* (Wadler's Expression Problem) produces cleaner, safer, and faster software in both **C++20 (`GCC 13.3` & `Clang 18.1`)** and **OpenJDK 25 LTS (`Default`, `JEP 519` Compact Object Headers & Generational ZGC)**:

1. **Stage 1 — Day-1 Flat Record Without Patterns (`FlagSoupPaymentRecord`, `152 B`):**
   - Eight operational boolean flags (`requires_action`, `is_authorizing`, `is_authorized`, `is_captured`, `is_settled`, `is_refunded`, `is_canceled`, `is_declined`) expose `2^8 = 256` combinations (`247` illegal), leave stale cross-state tokens (such as `challenge_id`) lingering on declined or canceled orders, and consume **`608.0 MB` live RAM in C++20** (`297.8 M/s`) and **`720.3 MB` live heap in Java 25** (`206.8 M/s` `JEP 519`).
2. **Stage 2 — Open `IPaymentRailStrategy` Plugins + Both Classic GoF State Designs:**
   - Extracting the five payment methods (`Card + PSD2 3DS`, `Digital Wallet`, `SEPA Bank Debit`, `BNPL 4-Installment`, `Corporate Net-30 Invoice`) behind an open `IPaymentRailStrategy` / `PaymentRailStrategy` plugin interface lets independent teams ship new providers in separate compilation units without touching checkout orchestration (mirroring Envoy Proxy's `TypedLoadBalancerFactory`).
   - Applying that same open interface pattern to the closed 9-state order lifecycle forces an architectural trade-off:
     - **Stage 2A (`StatefulGoF` — heap state objects per transition):** Eliminates stale fields (`250.5 MB` live C++ / `262.6 MB` Java `JEP 519`), but churns **`12.76M` heap allocations/wave (`619.0 MB/wave`) in C++20**—dropping 16-core throughput **`5.2x` to `56.9 M/s`** (`29.55M` `dTLB-load-misses`, `2.83 ms` task `p99`)—and allocates **`976.0–1,031.0 MB/wave` in Java 25**.
     - **Stage 2B (`FlyweightGoF` — stateless singletons + shared context):** Eliminates per-transition allocations (`294.0 M/s` C++, `187.5 M/s` Java `JEP 519`), but pushes all 24 cross-state fields back onto a fat `152 B` `FlyweightPaymentContext` (`608.0 MB` C++ / `688.3–720.3 MB` Java), re-exposing stale cross-state fields and incurring `3.06x` more single-core LLC cache misses than inline value states.
3. **Stage 3 — Open Strategy Plugins + Closed Algebraic State Machine (`std::variant` & Java 25 `sealed interface`):**
   - **C++20 (`Stage 3`):** Keeping `IPaymentRailStrategy` open while closing `PaymentState` as an inline `56 B` `std::variant` (`1` CPU cache line) + exhaustive `std::visit` cuts live RAM **`-63%` (`608.0 MB -> 224.0 MB`)**, incurs **`0` transition heap allocations**, cuts 16-core `dTLB` misses **`8.1x`** vs. `Stage 2A`, and reaches **`443.1 M/s` (`7.78x` faster than `Stage 2A`, `1.51x` faster than `Stage 2B`, `p99 0.71 ms`)**.
   - **Java 25 LTS (`Stage 3A` & `Stage 3B`):** `sealed interface PaymentState` + immutable `record` variants + exhaustive pattern-matching `switch` (`Stage 3A`) cuts live heap **`-63%` (`720.3 MB -> 262.6 MB` under `JEP 519`, `210.7 M/s`)** with compile-time exhaustiveness for typical services; for multi-million-intent stateful JVM shards, `CompactTaggedStatePool` (`Stage 3B`) packs union slots into per-slice primitive arrays (`180.8 MB` live heap `-75%`, **`330.9–335.4 M/s`**, **`1 ms` GC across 7 waves**, `p99 0.86–0.90 ms`).
4. **Stage 4 — Macro Engineering Reality Checks (Knowing When to Stop):**
   - **Closing `Strategy` (`std::variant` / C++20 `Concept` / Java `sealed`):** Saves `< 1%` in pure CPU replay (`443.1` vs. `444.6–446.9 M/s` C++; `210.7` vs. `212.7 M/s` Java) and **`~1.2 ns` per request** on the `2.10M`-request live checkout gateway (**`0.000001%`** of a `120 ms` external card-network RTT)—not worth coupling five payment-provider teams into one closed type.
   - **Per-Rail Request Batching (`EvaluateBatch`):** Buffering interleaved confirmations into five rail buckets *slows* C++20 by **`10.1%` (`443.1 -> 398.2 M/s`, `+4.6B` extra instructions, `+8.0M` LLC misses)** and Java 25 `CompactTagged` by **`9.3%` (`330.9 -> 300.2 M/s`, `+250 MB` scratch heap)** because intents cool out of L1 cache between queueing and transition application.

---

## Reproduction Commands

```bash
# 1. Run C++20 GoogleTest (GCC & Clang) and Java 25 LTS JUnit 5 end-to-end parity suites
bazel test -c opt --config=java25 \
  //common/payment_orchestrator:payment_orchestrator_test \
  //episodes/high_performance/22_strategy_and_state_machines:java_payment_orchestrator_test
CC=clang CXX=clang++ bazel test -c opt //common/payment_orchestrator:payment_orchestrator_test

# 2. Run C++20 16-core steady-state & live checkout gateway Google Benchmark suite
taskset -c 0-15 bazel run -c opt \
  //episodes/high_performance/22_strategy_and_state_machines:benchmark -- \
  --benchmark_filter="^(BM_Scale16M_16Core_|BM_Gateway2M_16Core_)" \
  --benchmark_min_time=0.35s

# 3. Run Java 25 LTS 16-core suite (Default 12B headers, JEP 519 Compact Headers & ZGC)
taskset -c 0-15 bazel run -c opt --config=java25 \
  //episodes/high_performance/22_strategy_and_state_machines:java_payment_forensics
taskset -c 0-15 bazel run -c opt --config=java25 \
  //episodes/high_performance/22_strategy_and_state_machines:java_payment_forensics_compact
taskset -c 0-15 bazel run -c opt --config=java25 \
  //episodes/high_performance/22_strategy_and_state_machines:java_payment_forensics_zgc
```
