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

# Episode 21: Clean Architecture Without the Tax (`TelemetryIngestGateway` — C++20 & Java 25 LTS)

> **Official Companion Code, Unified End-to-End Wire-to-Columnar Collector, 16-Core Multi-GB Benchmarks, Dual-Compiler Archive Disassembly & Linux `perf stat` Suite for [Hot Path Engineering (`@HotPathEng`)](https://youtube.com/@HotPathEng) Episode 21.**  
> **Live Compiler Explorer (Godbolt):** [`https://godbolt.org/z/aPd9znWfK`](https://godbolt.org/z/aPd9znWfK) ([`assembly/godbolt_comparison.s`](./assembly/godbolt_comparison.s))  
> **Full Bare-Metal Telemetry Report:** [`BENCHMARK_REPORT.md`](./BENCHMARK_REPORT.md)

Anchored inside one cohesive production telemetry collector (**`TelemetryIngestGateway`** — processing **`4,194,304` serialized W3C `traceparent` wire frames across `1,024` tasks** and **`8,388,608` OpenTelemetry-style spans across `512` concurrent tasks** on **16 physical AMD Zen 4 cores**, connected end-to-end via `ExecuteEndToEndWireCollector` / `executeEndToEndWireCollector`), Episode 21 demonstrates how clean module boundaries, separate compilation units, and unit-testable plugin interfaces achieve top multi-core performance across **C++20 (`GCC 13.3` & `Clang 18.1`)** and **OpenJDK 25 LTS (`Default` vs. `JEP 519` Compact Object Headers)**:

1. **Pattern 1 — Borrowed Views vs. Value DTOs vs. Fused Monolith (`8,388,608` Spans, `16` Physical Cores):**
   - **Version 1 (`Modular4Stage_ValueDto`):** Four separately compiled plugin stages (`Sanitize -> TenantPolicy -> RouteSlo -> RegionalBilling`) passing owning DTOs allocate **`928.0 MB/wave` in C++20** (`105.8 M/s`, task `p99 6.13 ms`) and **`2.97–3.26 GB/wave` in Java 25** (`51.5 M/s` `JEP 519`, task `p99 10.50 ms`).
   - **Detour (`FusedMonolith_OwnedDto`):** Merging all four interfaces into one zero-virtual-call loop reaches `237.4 M/s` in C++ (still requesting `256.0 MB/wave` recycled in `tcache`) and `159.4 M/s` (`p99 4.94 ms`, `416.1 MB/wave`) in Java 25—sacrificing independent module tests.
   - **Clean Boundary Fix (`Modular4Stage_BorrowedView`):** Keeping all **four separately compiled virtual/interface plugins** while passing non-owning borrowed views (`std::string_view` / `RouteSlice`) drops requested transient RAM to **`0 MB/wave` in C++20 (`259.6 M/s`, `2.45x` over V1, `p99 3.85 ms` — outpacing the zero-virtual-call monolith by `+9%`)** and **`16.2 MB/wave` in Java 25 `JEP 519` (`223.7–227.1 M/s`, `0 ms` GC, `p99 1.44–1.72 ms` — beating the Java Fused Monolith by `+40%` to `+57%`)**.
2. **Pattern 2 — Row Batches vs. Columnar `1,024`-Span Chunks & Selection Vectors (`OTel-Arrow` / `DuckDB` Pattern):**
   - Batching interface calls alone over `1.76 GB` of scattered row structs (`Modular4Stage_RowBatch1024`) **slows down by `25%–42%`** relative to `BorrowedView` (`194.7 M/s` C++, `132.5–142.2 M/s` Java) because four batch loops evict L1 cache lines across scattered heap strings.
   - Packing `1,024`-span batches into **columnar chunks (`ColumnarSpanChunk`)** with `SpanBatch::sel[]` selection vectors keeps all four clean batch plugin interfaces while shrinking live resident memory from **`1.76 GB -> 0.72 GB` in C++20 (`-1.04 GB`)** and **`1.86 GB -> 0.73 GB` in Java 25 (`-1.13 GB`)**, cutting single-core CPU cycles by **`50%`** and `dTLB-load-misses` by **`52%`**, and propelling 16-core C++20 throughput to **`499.1 M/s` (`4.72x` over V1, `+110%` faster than the Fused Monolith, `p99 0.60 ms`)** and Java 25 to **`219.9–224.0 M/s` (`0 ms` GC pauses across `75M` spans)**.
3. **Pattern 3 — 3-Layer W3C `traceparent` Wire Ingress Error Boundaries (`4,194,304` Frames = `832–856 MB` Wire Text):**
   - On healthy traffic (`0.00%–0.01%` rejections), C++ `try/catch` (`71.0–73.0 M/s`) and `Expected<T, E>` (`74.7–76.6 M/s`) tie (`Zero-Cost Itanium ABI` happy path), while at **`5.00%` untrusted edge rejections (`209,716` bad frames/wave)**, C++ `try/catch` drops to `60.7 M/s` (retiring **`+3.1 Billion` extra stack-unwinding instructions/wave** vs. `Expected<T, E>` at **`79.2 M/s`, `+30%`** and `1,024-Batch` at **`80.0 M/s`, `+32%`**).
   - In Java 25 `JEP 519` at `5.00%` rejections, `Throwable.fillInStackTrace()` allocates **`+136–141 MB/wave` of stack-trace snapshots** (`38.6 M/s`, `p99 4.49 ms`) compared to Java 25 **`sealed interface` pattern-matching `switch` (`43.0 M/s`, cutting `p99` in half to `2.25 ms`)** and **`1,024`-Frame Batch Collectors (`42.5 M/s`, only `7.9 MB/wave` requested RAM)**.

---

## Reproduction Commands

```bash
# 1. Run C++20 GoogleTest (GCC & Clang) and Java 25 LTS JUnit 5 end-to-end parity suites
bazel test -c opt --config=java25 \
  //common/modular_telemetry:modular_telemetry_test \
  //episodes/high_performance/21_clean_architecture_without_tax:java_modular_telemetry_test
CC=clang CXX=clang++ bazel test -c opt //common/modular_telemetry:modular_telemetry_test

# 2. Run C++20 16-core multi-GB Google Benchmark suite
taskset -c 0-15 bazel run -c opt \
  //episodes/high_performance/21_clean_architecture_without_tax:benchmark -- \
  --benchmark_min_time=0.35s

# 3. Run Java 25 LTS 16-core multi-GB suite (Default 12B headers & JEP 519 Compact Object Headers)
taskset -c 0-15 bazel run -c opt --config=java25 \
  //episodes/high_performance/21_clean_architecture_without_tax:java_modular_telemetry_forensics
taskset -c 0-15 bazel run -c opt --config=java25 \
  //episodes/high_performance/21_clean_architecture_without_tax:java_modular_telemetry_forensics_compact
```
