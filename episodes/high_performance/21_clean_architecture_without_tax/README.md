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

# Episode 21: Modular Software Without the Performance Tax (`TelemetryIngestGateway` — C++20 & Java 25 LTS)

> **Official Companion Code, 16-Core Multi-GB Benchmarks, Dual-Compiler Archive Disassembly & Linux `perf stat` Suite for [Hot Path Engineering (`@HotPathEng`)](https://youtube.com/@HotPathEng) Episode 21.**  
> **Live Compiler Explorer (Godbolt):** [`https://godbolt.org/z/aPd9znWfK`](https://godbolt.org/z/aPd9znWfK) ([`assembly/godbolt_comparison.s`](./assembly/godbolt_comparison.s))  
> **Full Bare-Metal Telemetry Report:** [`BENCHMARK_REPORT.md`](./BENCHMARK_REPORT.md)

Anchored inside one cohesive production telemetry gateway (**`TelemetryIngestGateway`** — processing **`8,388,608` OpenTelemetry-style spans across `512` concurrent tasks** and **`4,194,304` serialized W3C `traceparent` wire frames across `1,024` tasks** on **16 physical AMD Zen 4 cores**), Episode 21 tests whether clean module boundaries, separate compilation units, and unit-testable plugin interfaces force a performance tax—or whether **how data and errors cross those boundaries** determines throughput, `p99` tail latency, and multi-gigabyte RAM footprint across **C++20 (`GCC 13.3` & `Clang 18.1`)** and **OpenJDK 25 LTS (`Default` vs. `JEP 519` Compact Object Headers)**:

1. **Investigation 1 — Borrowed Views vs. Value DTOs vs. Fused Monolith (`8,388,608` Spans, `16` Physical Cores):**
   - **Version 1 (`Modular4Stage_ValueDto`):** Four separately compiled plugin stages (`Sanitize -> TenantPolicy -> RouteSlo -> RegionalBilling`) passing owning DTOs allocate **`928.0 MB/wave` in C++20** (`114.2 M/s`, task `p99 5.07 ms`) and **`2.97–3.26 GB/wave` in Java 25** (`52.6 M/s` `JEP 519`, task `p99 10.16 ms`).
   - **False Fix (`FusedMonolith_OwnedDto`):** Tearing down all four interfaces into one zero-virtual-call loop reaches `251.4 M/s` in C++ (still requesting `256.0 MB/wave` recycled in `tcache`) and `162.1 M/s` (`p99 7.20 ms`, `416.1 MB/wave`) in Java 25—at the cost of losing independent module tests.
   - **Clean Boundary Fix (`Modular4Stage_BorrowedView`):** Restoring all **four separately compiled virtual/interface plugins** while passing non-owning borrowed views (`std::string_view` / `RouteSlice`) drops requested transient RAM to **`0 MB/wave` in C++20 (`240.4 M/s`, `2.10x` over V1, `p99 3.93 ms` — matching the zero-virtual-call monolith within `4%`)** and **`16.2 MB/wave` in Java 25 `JEP 519` (`223.6 M/s`, `4.25x` over V1, `p99 1.48 ms` — beating the Java Fused Monolith by `+38%`)**.
2. **Investigation 2 — Row Batches vs. Columnar `1,024`-Span Chunks (`OTel-Arrow` / `DuckDB` Pattern):**
   - Simply batching interface calls over `1.76 GB` of scattered row structs (`Modular4Stage_RowBatch1024`) actually **slows down** relative to `BorrowedView` (`197.1 M/s` C++, `150.3 M/s` Java) because four batch loops re-fetch cold DRAM lines four times instead of keeping one span hot in registers.
   - Packing `1,024`-span batches into **columnar chunks (`ColumnarSpanChunk`)** keeps all four clean batch plugin interfaces while shrinking live resident memory from **`1.76 GB -> 0.72 GB` in C++20 (`-1.04 GB`)** and **`1.86 GB -> 0.73 GB` in Java 25 (`-1.13 GB`)**, cutting single-core `dTLB-load-misses` **`2.5x–2.7x`** (`~302k` vs. `~757k–828k`/pass) and propelling 16-core C++20 throughput to **`475.0 M/s` (`4.16x` over V1, `+89%` faster than the Fused Monolith, `p99 0.70 ms`)** and Java 25 to **`212.9–217.7 M/s` (`0 ms` GC pauses across `75M` spans)**.
3. **Investigation 3 — 3-Layer W3C `traceparent` Wire Ingress Error Boundaries (`4,194,304` Frames = `~724 MB` Wire Text):**
   - On clean internal traffic (`0.00%–0.01%` rejections), C++ `try/catch` (`76.7–77.4 M/s`) and `Expected<T, E>` (`78.5 M/s`) perform identically (`Zero-Cost Itanium ABI` happy path), while at **`5.00%` untrusted edge rejections (`209,716` bad frames/wave)**, C++ `try/catch` drops to `64.8 M/s` (retiring **`+5.70 Billion` extra stack-unwinding instructions/wave** vs. `Expected<T, E>` at **`80.5 M/s`** and `1,024-Batch` at **`80.7 M/s`**).
   - In Java 25 `JEP 519` at `5.00%` rejections, `Throwable.fillInStackTrace()` allocates **`+137 MB/wave` of stack-trace snapshots** (`44.5 M/s`) compared to Java 25 **`sealed interface` pattern-matching `switch` (`52.6 M/s`, `+18%`)** and **`1,024`-Frame Batch Collectors (`50.8 M/s`, only `7.9 MB/wave` requested RAM)**.

---

## Reproduction Commands

```bash
# 1. Run C++20 GoogleTest (GCC & Clang) and Java 25 LTS JUnit 5 parity suites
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

# 4. Run full end-to-end bare-metal forensic, dual-compiler archive disassembly & Linux perf stat runner
./episodes/high_performance/21_clean_architecture_without_tax/run_ep21_forensics.sh
```
