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

# Episode 21 — Multi-Million-Task, Multi-GB & 16-Core Bare-Metal Telemetry Report (`C++20` & `Java 25 LTS`)

- **Hardware:** `AMD Ryzen 9 8945HX` (16 physical Zen 4 cores `CPUs 0–15`, `AVX-512`, `32 KiB` L1D, `1 MiB` L2, `64 MiB` total L3, `60 GiB` DDR5 RAM)
- **OS & Build:** `Linux 7.0.0-44-generic`, `Bazel 9.3.3`, `GCC 13.3.0 (-std=c++20 -O3 -march=native)`, `Clang 18.1.3 (-std=c++20 -O3 -march=native)`
- **JVM:** `OpenJDK 25.0.4+7-LTS` (`-Xms6g -Xmx6g`, measured under both Default 12-Byte Object Headers and `JEP 519 -XX:+UseCompactObjectHeaders`)
- **Live Compiler Explorer (Godbolt):** [`https://godbolt.org/z/aPd9znWfK`](https://godbolt.org/z/aPd9znWfK) (plus production `.a` archive disassembly in [`assembly/godbolt_comparison.s`](assembly/godbolt_comparison.s))
- **Unified End-to-End Wire-to-Columnar Collector & Cross-Language Golden Parity (`N = 8,388,608` spans across `512` concurrent tasks on `16` physical cores):** Zipfian tenant traffic (`60%` top-16 hot tenants, `25%` next-64 medium, `15%` 432 long-tail), skewed HTTP API routes, interleaved heap-aging churn, configurable `TelemetryPolicyDefaults`, semantic parameter/return structs (`TenantPolicyQuery`, `ResolvedRouteSloQuery`, `ServiceRouteSloQuery`, `BillingWorkInput`), unified W3C wire frames (`00-<32hex>-<16hex>-01|t=<tenant>|s=<status>|d=<dur_us>|b=<bytes>|r=<region>|svc=<service_name>|<raw_http_target>`), and `ExecuteEndToEndWireCollector` produce **`5,742,889` accepted spans**, **`4,977,687` PII-redacted URLs**, **`4,043,675` SLO breaches**, and **`695,951,658` billable units** bit-identically across all C++20 and Java 25 architectures.

---

## 1. Investigation 1 & 2 — `8,388,608` Spans Across `16` Physical Cores (Multi-GB RAM, Throughput & Multi-Wave `p50`/`p99`)

Each wave dispatches **`512` concurrent tasks of `16,384` spans (`8,388,608` spans/wave; `9` sustained waves = `75.5M` spans in Java 25)** across **`16` physical Zen 4 cores**. Every span runs four real domain rules (`Sanitize -> TenantPolicy -> RouteSlo -> RegionalBilling`) performing HTTP query-string PII redaction (`?client=ios&token=...`), `512`-tenant quota & tail-sampling lookup, `7`-route SLO + `4`-service weight lookup (`absl::flat_hash_map` / `java.util.HashMap`), and regional usage billing:

### A. Live Resident Heap / Dataset Memory Footprint (`8,388,608` Spans)

| Memory Representation (`8,388,608` Spans) | C++20 Live RAM (`term_03`) | Java 25 Default Headers (`term_04`, `41.9M` Objects) | Java 25 `JEP 519` Compact Headers (`term_05`) | Live RAM Saved by Columnar Chunks |
| :--- | :---: | :---: | :---: | :---: |
| **Row-Oriented Objects (`RawTelemetrySpan`)** | `1,760.0 MB` (`1.76 GB`) | `1,856.3 MB` (`1.86 GB`) | `1,700.3 MB` (`1.70 GB`, **`-156.0 MB`**) | Baseline (`27–29x` larger than `64 MiB` L3!) |
| **Columnar `1,024`-Span Chunks (`ColumnarSpanChunk`)** | **`719.7 MB` (`0.72 GB`)** | **`731.3 MB` (`0.73 GB`)** | **`728.1 MB` (`0.73 GB`)** | **Saves `1.04 GB` (C++) / `1.13 GB` (Java Default) / `0.97 GB` (`JEP 519`)** |

### B. C++20 (`GCC 13.3 -O3`) Live 16-Core Terminal Telemetry (`term_02` & `term_03`)

| Architecture (`8,388,608` Spans / Wave, `16` Cores) | 16-Core Throughput (`term_03`) | Wave Time | Task `p50` / `p99` | Live RAM | Requested RAM / Wave | What Happens Zoomed Out at Scale |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`[1] FusedMonolith_OwnedDto`** (`0` virtual calls, `0` DTO wrappers, local `clean_route`) | `237.4 M/s` (`215.4 M/s` on `term_02`) | `35.3 ms` | `0.89 ms` / `3.94 ms` | `1.76 GB` | `256.0 MB` *(recycled in `tcache`)* | Steelmanned monolith avoids DTO copies and recycles one local redacted string per iteration via thread-local `tcache`—sacrificing 4 modular team files while keeping `1.76 GB` live RAM. |
| **`[2] Modular4Stage_ValueDto`** (`4` separate-TU `IValueSpanStage` + `std::move`) | `105.8 M/s` (`105.1 M/s` on `term_02`) | `79.3 ms` | `2.04 ms` / `6.13 ms` | `1.76 GB` | **`928.0 MB`** | Clean 4-stage Version 1 baseline; constructing `OwnedSpanDto` copies non-SSO URL & service strings (`928 MB/wave`) and moves DTOs across 4 virtual boundaries. |
| **`[3] Modular4Stage_BorrowedView`** (`4` separate-TU `IViewSpanStage` + `string_view`) | **`259.6 M/s`** (**`2.45x` vs V1, `+9%` vs Monolith!**) | `32.3 ms` | **`0.93 ms`** / **`3.85 ms`** | `1.76 GB` | **`0 MB`** | **Keeps all 4 separate-TU virtual plugins & 5-line unit tests**, eliminates `928 MB/wave` of boundary copies, and matches/beats the zero-virtual-call monolith! |
| **`[4] Modular4Stage_RowBatch1024`** (`4` `IBatchSpanStage` over `1.76 GB` row array) | `194.7 M/s` (`-25%` vs `BorrowedView`) | `43.1 ms` | `1.08 ms` / `4.43 ms` | `1.76 GB` | **`0 MB`** | **Scale lesson:** batching calls over `1.76 GB` of scattered row structs drops **`-25%` behind `BorrowedView`** because 4 batch passes evict L1 cache lines across scattered heap strings. |
| **`[5] Modular4Stage_ColumnarBatch1024`** (`4` `IBatchSpanStage` + `ColumnarSpanChunk`) | **`499.1 M/s`** (**`4.72x` vs V1, `2.10x` vs Monolith!**) | **`16.8 ms`** | **`0.49 ms`** / **`0.60 ms`** | **`0.72 GB`** | **`0 MB`** | **`OTel-Arrow` / `DuckDB` layout:** keeps 4 clean batch plugins, **saves `1.04 GB` live RAM**, and reaches nearly **`500 million spans/s` (`+110%` vs Fused Monolith)**! |

### C. Java 25 LTS (`-Xms6g -Xmx6g`) Live 16-Core `75M`-Span Telemetry (`term_04` Default & `term_05` `JEP 519`)

| Architecture (`8,388,608` Spans / Wave, `16` Cores) | `JEP 519` Throughput (`Default`) | `JEP 519` Wave (`Default`) | `JEP 519` Task `p99` (`Default`) | `JEP 519` Live RAM (`Default`) | `JEP 519` ReqRAM / Wave (`Default`) | What Happens Zoomed Out on the JVM |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`[1] FusedMonolith_OwnedDto`** (`0` interface calls, `0` DTO wrappers) | `159.4 M/s` (`144.7 M/s`) | `52.6 ms` (`58.0 ms`) | `4.94 ms` (`5.08 ms`) | `1.70 GB` (`1.86 GB`) | `416.1 MB` (`452.1 MB`) | Even with zero DTO wrappers, `target.substring(0, cleanEnd)` allocates `416–452 MB/wave` in Eden while sacrificing modular tests. |
| **`[2] Modular4Stage_ValueDto`** (`4` clean `ValueSpanStage` plugins) | `51.5 M/s` (`46.3 M/s`) | `162.7 ms` (`181.1 ms`) | **`10.50 ms`** (`11.75 ms`) | `1.70 GB` (`1.86 GB`) | **`2,970.5 MB`** (`3,261.9 MB`) | Requests **`2.97–3.26 GB` of transient heap RAM per wave**, triggering `7 ms` G1GC pauses and **`10.5–11.8 ms` task `p99` spikes**. |
| **`[3] Modular4Stage_BorrowedView`** (`4` clean `ViewSpanStage` + `RouteSlice`) | **`223.7 M/s`** (`227.1 M/s`, **`4.34–4.90x`**) | `37.5 ms` (`36.9 ms`) | **`1.44 ms`** (`1.72 ms`) | `1.70 GB` (`1.86 GB`) | **`16.2 MB`** (`24.1 MB`, **`0 ms` GC**) | **Keeps 4 clean plugins** and **beats the Java Fused Monolith by `+40%` to `+57%`** (`1.44–1.72 ms` `p99`)! |
| **`[4] Modular4Stage_RowBatch1024`** (`4` `BatchSpanStage` over `RawSpan[]`) | `142.2 M/s` (`132.5 M/s`) | `59.0 ms` (`63.3 ms`) | `2.45 ms` (`5.03 ms`) | `1.70 GB` (`1.86 GB`) | `39.2 MB` (`47.2 MB`) | Batching calls over `41.9M` scattered heap objects drops `-36%` to `-42%` behind `BorrowedView` due to 4-pass DRAM pointer chasing. |
| **`[5] Modular4Stage_Columnar1024`** (`4` `BatchSpanStage` + `ColumnarSpanChunk`) | **`219.9 M/s`** (`224.0 M/s`, **`4.27–4.84x`**) | **`38.1 ms`** (`37.5 ms`) | **`1.28 ms`** (`1.23 ms`) | **`0.73 GB`** (`0.73 GB`) | `39.5 MB` (`47.5 MB`, **`0 ms` GC**) | **Saves `1.13 GB` live RAM (vs Default) / `0.97 GB` (`JEP 519`)**, beats the Java Monolith by **`+38%` to `+55%`**, and runs `75M` spans with **`0 ms` GC pauses**. |

### D. Linux `perf stat` Multi-GB DRAM & `dTLB` Diagnosis (`term_06a` & `term_06b`, `3` Timed Passes = `4` Total Passes)

| Single-Core `8.39M`-Span Target (`--benchmark_min_time=3x`) | Median Time (`Throughput`) | Total Cycles | Total Retired Instructions | Total Branches | `cache-misses` | `dTLB-load-misses` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`BM_Scale8M_1Core_BorrowedView`** (`1.76 GB` live, `0` req) | `330 ms` (`25.43 M/s`) | `10.27 B` | `20.46 B` | `3.42 B` | `8,558,790` | `2,545,251` |
| **`BM_Scale8M_1Core_ColumnarBatch1024`** (`0.72 GB` live, `0` req) | **`209 ms` (`40.22 M/s`)** | **`5.11 B` (`-50%`!)** | **`8.90 B` (`-57%`!)** | **`1.21 B` (`-65%`!)** | **`6,982,756` (`-18%`)** | **`1,228,113` (`-52%` — >2x lower!)** |

---

## 2. Investigation 3 — `4,194,304` Unified W3C `traceparent` Wire Frames Across `16` Physical Cores (`832–856 MB` Wire Text)

Each wave validates and authorizes **`4,194,304` serialized W3C `traceparent` frames** (`855.6 MB` C++ on `term_07` / `832 MB` Java 25 `JEP 519` on `term_09` across `1,024` concurrent tasks on `16` physical cores) through 3 decoupled Clean Architecture layers (`Controller -> UseCase -> WireParser`), carrying all fields needed to pack accepted spans straight into `ColumnarSpanChunk`:

| Edge Rejection Rate (`Bad / 4,194,304`) | C++ `try/catch` (`term_07`) | C++ `absl::StatusOr` (`term_07`) | C++ `Expected<T,E>` (`term_07`) | C++ `1,024`-Batch (`term_07`) | Java 25 `JEP 519` Full-Stack `throw` (`ReqRAM`, `p99`) | Java 25 `JEP 519` Stackless `throw` (`ReqRAM`, `p99`) | Java 25 `JEP 519` `sealed switch` (`ReqRAM`, `p99`) | Java 25 `JEP 519` `1,024`-Batch (`ReqRAM`, `p99`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`0.00%` (`0` bad)** | `73.0 M/s` | `74.6 M/s` | `76.6 M/s` | **`77.6 M/s`** | `37.4 M/s` (`296.2 MB`, `2.29 ms`) | `41.3 M/s` (`552.2 MB`, `2.34 ms`) | `41.2 M/s` (`552.2 MB`, `2.36 ms`) | **`43.0 M/s`** (`8.3 MB`, `4.35 ms`) |
| **`0.01%` (`419` bad)** | `71.0 M/s` | `71.7 M/s` | `74.7 M/s` | **`78.5 M/s`** | `37.7 M/s` (`552.4 MB`, `4.41 ms`) | `37.7 M/s` (`552.2 MB`, `2.72 ms`) | `38.7 M/s` (`552.1 MB`, `2.24 ms`) | **`39.9 M/s`** (`8.3 MB`, `2.01 ms`) |
| **`1.00%` (`41,943` bad)** | — | — | — | — | `42.4 M/s` (`576.1 MB`, `2.85 ms`) | `42.5 M/s` (`548.9 MB`, `2.63 ms`) | `41.8 M/s` (`548.0 MB`, `2.16 ms`) | `41.9 M/s` (`8.2 MB`, `2.39 ms`) |
| **`5.00%` (`209,716` bad)** | **`60.7 M/s` (`69.0 ms`)** | **`72.6 M/s` (`+20%`)** | **`79.2 M/s` (`+30%`, `53.0 ms`)** | **`80.0 M/s` (`+32%`, `52.4 ms`)** | **`38.6 M/s` (`671.8 MB` = `+136–141 MB` stack traces, `4.49 ms` `p99`!)** | `42.8 M/s` (`535.8 MB`, `2.29 ms`) | **`43.0 M/s` (`531.0 MB`, `2.25 ms` `p99`!)** | **`42.5 M/s` (`7.9 MB`, `2.00 ms` `p99`!)** |

*(Live 16-core Linux `perf stat` across `5` timed waves on `term_08a` vs `term_08b` at `5.00%` / `209,716` rejects: `WireExceptions/500` retires **`59.37 Billion` instructions** [`27.50B` cycles, `12.10B` branches] versus **`43.85 Billion` instructions** [`22.34B` cycles, `8.73B` branches] for `WireExpected/500` — burning **`+15.52 Billion` extra instructions** [`~3.1 Billion` extra DWARF stack-unwinding instructions per wave] across 16 cores.)*
