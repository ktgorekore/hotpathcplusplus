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

# Episode 06: Stop Chasing Pointers — The Cost of Abstraction (OOP vs. `std::variant`)

> **Official Companion Code, Benchmarks & Challenge Suite for [Hot Path Engineering (`@HotPathEng`)](https://youtube.com/@HotPathEng) Episode 06.**

[![C++20](https://img.shields.io/badge/C%2B%2B-20-blue.svg)](https://en.cppreference.com/w/cpp/20)
[![Bazel 9](https://img.shields.io/badge/Bazel-9.3.3-green.svg)](https://bazel.build/)
[![Google Benchmark](https://img.shields.io/badge/Google_Benchmark-1.9.5-brightgreen.svg)](https://github.com/google/benchmark)

---

## Directory Contents

- [`../../../common/dispatch/order_dispatcher.h`](../../../common/dispatch/order_dispatcher.h) — Classical heap-allocated OOP (`BaseOrder` + `std::unique_ptr<BaseOrder>`) vs. contiguous Data-Oriented Design (`std::variant` + `std::visit`).
- [`../../../common/dispatch/instrument_feed.h`](../../../common/dispatch/instrument_feed.h) — Financial market data feed dispatch comparing polymorphic pointers against inline `std::variant` payloads.
- [`../../../common/dispatch/dispatch_benchmark.cc`](../../../common/dispatch/dispatch_benchmark.cc) — Google Benchmark suite across randomized and type-sorted 100,000-element batches.
- [`../../../common/dispatch/challenge.cc`](../../../common/dispatch/challenge.cc) — Episode 06 Community Challenge ("The Accidental Copy Trap": `[](auto item)` vs. `[](const auto& item)` inside `std::visit`).
- [`../../../common/dispatch/order_dispatcher_test.cc`](../../../common/dispatch/order_dispatcher_test.cc) — GoogleTest verification suite.

---

## Verified Hardware Telemetry (AMD Zen 5, 100,000-Element Batch)

*Audited on AMD Zen 5 (32 vCPUs @ 4.8 GHz boost, 48 KiB L1D, 1 MiB L2, 32 MiB L3) with GCC 13.3 `-O3 -std=c++20 -march=native`:*

| Benchmark Variant | Latency (ns/batch) | Throughput (Items/s) | Bandwidth (GiB/s) | Speedup Factor |
| :--- | :---: | :---: | :---: | :---: |
| **OOP Virtual Dispatch (Randomized)** | 588,198 ns | 170.0M items/s | 1.27 GiB/s | 1.00x (Baseline) |
| **OOP Virtual Dispatch (Sorted by Type)** | 269,731 ns | 370.8M items/s | 2.76 GiB/s | 2.18x |
| **Data-Oriented `std::variant` (Randomized)** | 446,413 ns | 224.0M items/s | 6.68 GiB/s | 1.32x |
| **Data-Oriented `std::variant` (Sorted)** | **72,823 ns** | **1,373.2M items/s** | **40.93 GiB/s** | **8.08x** |
| **Financial Feed OOP (Randomized)** | 630,866 ns | 158.5M items/s | 1.18 GiB/s | 1.00x |
| **Financial Feed `std::variant`** | **365,758 ns** | **273.4M items/s** | **10.19 GiB/s** | **1.72x** |

---

## Reproduction Commands (Bazel 9)

```bash
# 1. Run GoogleTest verification suite
bazel test //common/dispatch/...

# 2. Run Google Benchmark suite (episode alias or direct target)
bazel run -c opt //episodes/high_performance/06_cost_of_abstraction:benchmark
bazel run -c opt //common/dispatch:dispatch_benchmark

# 3. Run Episode 06 Community Challenge (The Accidental Copy Trap)
bazel run -c opt //episodes/high_performance/06_cost_of_abstraction:challenge
```
