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
- **Realistic Skewed Traffic & Cross-Language Golden Parity (`N = 8,388,608` spans across `512` concurrent tasks on `16` physical cores):** Zipfian tenant traffic (`60%` top-16 hot tenants, `25%` next-64 medium, `15%` 432 long-tail), skewed HTTP API routes, interleaved heap-aging churn, configurable `TelemetryPolicyDefaults`, semantic parameter/return structs (`TenantPolicyQuery`, `ResolvedRouteSloQuery`, `ServiceRouteSloQuery`, `BillingWorkInput`), and active `512`-tenant, `7`-route, and `4`-service policy lookups produce **`5,742,889` accepted spans**, **`4,977,687` PII-redacted URLs**, **`4,043,675` SLO breaches**, and **`695,951,658` billable units** bit-identically across all five C++20 and Java 25 architectures.

---

## 1. Investigation 1 & 2 — `8,388,608` Spans Across `16` Physical Cores (Multi-GB RAM, Throughput & Multi-Wave `p50`/`p99`)

Each wave dispatches **`512` concurrent tasks of `16,384` spans (`8,388,608` spans/wave; `9` sustained waves = `75.5M` spans in Java 25)** across **`16` physical Zen 4 cores**. Every span runs four real domain rules (`Sanitize -> TenantPolicy -> RouteSlo -> RegionalBilling`) performing HTTP query-string PII redaction (`?client=ios&token=...`), `512`-tenant quota & tail-sampling lookup, `7`-route SLO + `4`-service weight lookup (`absl::flat_hash_map` / `java.util.HashMap`), and regional usage billing:

### A. Live Resident Heap / Dataset Memory Footprint (`8,388,608` Spans)

| Memory Representation (`8,388,608` Spans) | C++20 Live RAM | Java 25 Default Headers (`41.9M` Objects) | Java 25 `JEP 519` Compact Headers | Live RAM Saved by Columnar Chunks |
| :--- | :---: | :---: | :---: | :---: |
| **Row-Oriented Objects (`RawTelemetrySpan`)** | `1,760.0 MB` (`1.76 GB`) | `1,856.2 MB` (`1.86 GB`) | `1,700.2 MB` (`1.70 GB`, **`-156.0 MB`**) | Baseline (`27–29x` larger than `64 MiB` L3!) |
| **Columnar `1,024`-Span Chunks (`ColumnarSpanChunk`)** | **`719.7 MB` (`0.72 GB`)** | **`731.2 MB` (`0.73 GB`)** | **`728.1 MB` (`0.73 GB`)** | **Saves `1.04 GB` (C++) / `1.13 GB` (Java Default) / `0.97 GB` (`JEP 519`)** |

### B. C++20 (`GCC 13.3 -O3`) 16-Core Throughput, Multi-Wave Task `p50`/`p99` & Requested RAM

| Architecture (`8,388,608` Spans / Wave, `16` Cores) | 16-Core Throughput (`CV`) | Wave Time | Task `p50` / `p99` | Live RAM | Requested RAM / Wave | What Happens Zoomed Out at Scale |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`[1] FusedMonolith_OwnedDto`** (`0` virtual calls, `0` DTO wrappers, local `clean_route`) | `251.4 M/s` (`3.87%`) | `33.4 ms` | `0.94 ms` / `3.96 ms` | `1.76 GB` | `256.0 MB` *(recycled in `tcache`)* | Steelmanned monolith avoids DTO copies and recycles one local redacted string per iteration via thread-local `tcache`—at the cost of collapsing 4 team-owned files into one untestable loop while keeping `1.76 GB` live RAM. |
| **`[2] Modular4Stage_ValueDto`** (`4` separate-TU `IValueSpanStage` + `std::move`) | `114.2 M/s` (`2.48%`) | `73.4 ms` | `2.09 ms` / `5.07 ms` | `1.76 GB` | **`928.0 MB`** | Clean 4-stage Version 1 baseline; constructing `OwnedSpanDto` copies non-SSO URL & service strings (`928 MB/wave`) and moves DTOs across 4 virtual boundaries (`2.2x` slower task `p50`). |
| **`[3] Modular4Stage_BorrowedView`** (`4` separate-TU `IViewSpanStage` + `string_view`) | **`240.4 M/s`** (`3.51%`, **`2.10x`**) | `34.9 ms` | **`0.93 ms`** / **`3.93 ms`** | `1.76 GB` | **`0 MB`** | **Keeps all 4 separate-TU virtual plugins & 5-line unit tests**, matches the zero-virtual-call monolith within `4%` (with slightly lower `p50` & `p99`), and proves 33M virtual calls cost virtually zero once boundary copies drop to `0 MB`! |
| **`[4] Modular4Stage_RowBatch1024`** (`4` `IBatchSpanStage` over `1.76 GB` row array) | `197.1 M/s` (`3.93%`) | `42.6 ms` | `1.06 ms` / `4.09 ms` | `1.76 GB` | **`0 MB`** | **Scale lesson:** batching calls over `1.76 GB` of scattered row structs drops **`-18%` behind `BorrowedView`** because 4 batch passes re-fetch scattered DRAM lines instead of keeping 1 span hot in registers. |
| **`[5] Modular4Stage_ColumnarBatch1024`** (`4` `IBatchSpanStage` + `ColumnarSpanChunk`) | **`475.0 M/s`** (`2.99%`, **`4.16x`**) | **`17.7 ms`** | **`0.49 ms`** / **`0.70 ms`** (`1.37 ms` mean) | **`0.72 GB`** | **`0 MB`** | **`OTel-Arrow` / `DuckDB` layout:** keeps 4 clean batch plugins, **saves `1.04 GB` live RAM**, and beats Version 1 **`4.16x`** and the steelmanned Fused Monolith **`1.89x` (`+89%`)**! |

### C. Java 25 LTS (`-Xms6g -Xmx6g`) 16-Core Sustained `75M`-Span Throughput, `p99` & Exact Thread-Allocated RAM

| Architecture (`8,388,608` Spans / Wave, `16` Cores) | `JEP 519` Throughput (Default) | `JEP 519` Wave Time | `JEP 519` Task `p99` (Default) | `JEP 519` Live RAM (Default) | `JEP 519` ReqRAM / Wave (Default) | What Happens Zoomed Out on the JVM |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`[1] FusedMonolith_OwnedDto`** (`0` interface calls, `0` DTO wrappers) | `162.1 M/s` (`146.3 M/s`) | `51.8 ms` | `7.20 ms` (`5.17 ms`) | `1.70 GB` (`1.86 GB`) | `416.1 MB` (`452.1 MB`) | Even with zero DTO wrappers, JVM TLABs cannot pop/reuse `target.substring(0, cleanEnd)` per iteration—allocating `416–452 MB/wave` in Eden while sacrificing modular tests. |
| **`[2] Modular4Stage_ValueDto`** (`4` clean `ValueSpanStage` plugins) | `52.6 M/s` (`47.7 M/s`) | `159.4 ms` | **`10.16 ms`** (`11.60 ms`) | `1.70 GB` (`1.86 GB`) | **`2,970.5 MB`** (`3,261.9 MB`) | Requests **`2.97–3.26 GB` of transient heap RAM per wave** (`>18 GB/s` churn!), triggering G1GC pauses and **`10.2–11.6 ms` task `p99` spikes**. (`JEP 519` saves `291 MB/wave`). |
| **`[3] Modular4Stage_BorrowedView`** (`4` clean `ViewSpanStage` + `RouteSlice`) | **`223.6 M/s`** (`222.8 M/s`, **`4.25–4.67x`**) | `37.5 ms` | **`1.48 ms`** (`2.02 ms`) | `1.70 GB` (`1.86 GB`) | **`16.2 MB`** (`24.1 MB`) | **Keeps 4 clean plugins** and **beats the Java Fused Monolith by `+38%` to `+52%`** (`1.48 ms` `p99`)! Cuts requested RAM **`183x`–`200x`** vs V1 and **`26x`** vs Monolith (`24.1 -> 16.2 MB` is an exact `33%` `JEP 519` drop on boxed `Long` keys for long-tail tenants `> 127`). |
| **`[4] Modular4Stage_RowBatch1024`** (`4` `BatchSpanStage` over `RawSpan[]`) | `150.3 M/s` (`134.0 M/s`) | `55.8 ms` | `4.17 ms` (`4.67 ms`) | `1.70 GB` (`1.86 GB`) | `39.2 MB` (`47.2 MB`) | Batching calls over `41.9M` scattered heap objects drops `-33%` to `-40%` behind `BorrowedView` due to 4-pass DRAM pointer chasing across 16 cores. |
| **`[5] Modular4Stage_Columnar1024`** (`4` `BatchSpanStage` + `ColumnarSpanChunk`) | **`212.9 M/s`** (`217.7 M/s`, **`4.05–4.56x`**) | **`39.4 ms`** | `4.11 ms` (`4.11 ms`) | **`0.73 GB`** (`0.73 GB`) | `39.5 MB` (`47.5 MB`) | **Saves `1.13 GB` live RAM (vs Default) / `0.97 GB` (`JEP 519`)**, beats the Java Monolith by **`+31%` to `+49%`**, and runs with **`0 ms` GC pauses** across `75M` sustained spans. |

### D. Linux `perf stat` Multi-GB DRAM & `dTLB` Diagnosis (`8,388,608` Spans, `--benchmark_min_time=0.8s`)

| Single-Core `8.39M`-Span Target | Median Time (`Throughput`) | Timed Passes (`Total w/ Warmup`) | Total Retired Instructions (`Approx / Pass`) | Total Branches (`Approx / Pass`) | `dTLB-load-misses` (`Approx / Pass`) | `cache-misses` (`Approx / Pass`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`BM_Scale8M_1Core_ValueDto`** (`1.76 GB` live + `0.93 GB` req) | `880 ms` (`9.54 M/s`) | `1` (`2`) | `22.04 B` (`~11.02 B`) | `3.67 B` (`~1.84 B`) | `1,656,265` (`~828k`) | `9,138,025` (`~4.57M`) |
| **`BM_Scale8M_1Core_BorrowedView`** (`1.76 GB` live, `0` req) | `380 ms` (`22.10 M/s`) | `3` (`4`) | `24.32 B` (`~6.08 B`) | `3.97 B` (`~992M`) | `3,026,585` (`~757k`) | `13,330,291` (`~3.33M`) |
| **`BM_Scale8M_1Core_ColumnarBatch1024`** (`0.72 GB` live, `0` req) | **`209 ms` (`40.21 M/s`)** | **`5` (`6` — `+50%` more passes!)** | **`15.72 B` (`~2.62 B` — `-57%` vs View!)** | **`2.11 B` (`~352M` — `-65%` vs View!)** | **`1,809,304` (`~302k` — `2.5x–2.7x` lower!)** | **`10,805,715` (`~1.80M` — `-61%` vs V1!)** |

---

## 2. Investigation 3 — `4,194,304` W3C `traceparent` Wire Frames Across `16` Physical Cores (`~724 MB` Wire Text)

Each wave validates and authorizes **`4,194,304` serialized `~115`-byte W3C `traceparent` frames** (`~724 MB` C++ / `~692–720 MB` Java aged live wire text across `1,024` concurrent tasks on `16` physical cores) through 3 decoupled Clean Architecture layers (`Controller -> UseCase -> WireParser`):

| Edge Rejection Rate (`Bad / 4,194,304`) | C++ `try/catch` (`p50`) | C++ `absl::StatusOr` (`p50`) | C++ `Expected<T,E>` (`p50`) | C++ `1,024`-Batch (`p50`) | Java 25 `JEP 519` Full-Stack `throw` (`ReqRAM`) | Java 25 `JEP 519` Stackless `throw` (`ReqRAM`) | Java 25 `JEP 519` `sealed switch` (`ReqRAM`) | Java 25 `JEP 519` `1,024`-Batch (`ReqRAM`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`0.00%` (`0` bad)** | `76.7 M/s` (`0.79 ms`) | **`79.4 M/s`** (`0.80 ms`) | `78.5 M/s` (`0.76 ms`) | `77.7 M/s` (`0.77 ms`) | `51.8 M/s` (`136 MB`) | `54.6 M/s` (`328 MB`) | **`56.6 M/s`** (`328 MB`) | `53.7 M/s` (`8.3 MB`) |
| **`0.01%` (`419` bad)** | `77.4 M/s` (`0.79 ms`) | `75.0 M/s` (`0.79 ms`) | `78.5 M/s` (`0.77 ms`) | **`79.6 M/s`** (`0.78 ms`) | **`55.0 M/s`** (`328 MB`) | `54.3 M/s` (`328 MB`) | `54.8 M/s` (`328 MB`) | `53.5 M/s` (`8.3 MB`) |
| **`1.00%` (`41,943` bad)** | `73.9 M/s` (`0.84 ms`) | `77.1 M/s` (`0.80 ms`) | `78.4 M/s` (`0.77 ms`) | **`79.9 M/s`** (`0.77 ms`) | `49.3 M/s` (`164 MB`) | `51.5 M/s` (`327 MB`) | **`52.3 M/s`** (`326 MB`) | `49.7 M/s` (`8.2 MB`) |
| **`5.00%` (`209,716` bad)** | **`64.8 M/s` (`-16%` to `-20%`, `p50 0.97 ms`)** | **`79.0 M/s` (`+22%`, `p50 0.80 ms`)** | **`80.5 M/s` (`+24%`, `p50 0.76 ms`)** | **`80.7 M/s` (`+25%`, `p50 0.77 ms`)** | **`44.5 M/s` (`273.4 MB` = `+137 MB` stack traces!)** | `52.2 M/s` (`322.2 MB`) | **`52.6 M/s` (`+18%`)** (`317.4 MB`) | **`50.8 M/s` (`+14%`, `7.9 MB`!)** |

*(Default 12-byte Java header results at `5.00%`: `Full-Stack` `48.5 M/s` [`524.8 MB` = `+137.6 MB` stack traces over `Stackless` `387.2 MB`], `Stackless` `53.8 M/s` [`387.2 MB`], `Sealed` `54.4 M/s` [`382.4 MB`], `1,024-Batch` `50.8 M/s` [`11.7 MB`]; Linux `perf stat` at `5.00%` C++ shows `try/catch` retires **`+5.70 Billion` extra instructions per wave** [`~27,200` extra unwinding instructions per rejected message] across 16 cores.)*
