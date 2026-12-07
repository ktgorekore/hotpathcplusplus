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

# Episode 20 Macro Service Benchmark, PMU & JVM Memory Report (`C++20/23` & `Java 25 LTS`)

- **Machine:** `AMD Ryzen 9 8945HX` (`Zen 4`, pinned to physical `CPU 0`; `32 KiB` L1d, `1 MiB` L2, `32 MiB` L3 per CCD)
- **OS & Toolchains:** `Linux 7.0.0-44-generic x86_64`, `GCC 13.3.0` & `Clang 18.1.3` (`-std=c++20 -O3 -march=native`), Hermetic `OpenJDK 25 LTS` (`--config=java25`, `-Xms4g -Xmx4g -XX:+AlwaysPreTouch`, Default & `JEP 519` `-XX:+UseCompactObjectHeaders`)
- **Libraries:** `abseil-cpp 20260526.0`, `boost.container 1.90.0.bcr.1`, `google_benchmark 1.9.5`, `fastutil 8.5.19`
- **Canonical Manifest:** [`telemetry/canonical_metrics.json`](telemetry/canonical_metrics.json)
- **Dual-Compiler Assembly & Live Compiler Explorer:** [`assembly/godbolt_comparison.s`](assembly/godbolt_comparison.s) • [`https://godbolt.org/z/ffae7on1s`](https://godbolt.org/z/ffae7on1s)

---

## 1. Stage 0 — The Macro Service Reality Filter (Inside a `2.0 ms` HTTP/RPC Budget)

Zooming out to an end-to-end `2.0 ms` (`2,000 µs`) service call separates **micro-noise to leave alone** from **macro bottlenecks that saturate servers**:

| Language & Ordered Design | 1 Config Lookup (`N = 4,096`) | `%` of `2.0 ms` RPC | `2,048`-Event Window (`N = 524,288` Aged) | `%` of `2.0 ms` RPC | 1-Core Max QPS |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **C++ `std::map` (Aged RB-Tree)** | `47.56 ns` | `0.0024%` | **`111.86 µs`** | **`5.59%`** | `8,940 QPS` |
| **C++ `absl::btree_map` (`256B` Nodes)** | `33.15 ns` | `0.0017%` | **`14.93 µs`** | **`0.75%`** | `66,990 QPS` |
| **C++ `SoaFlatMap` (C++23 `flat_map`)** | `33.52 ns` | `0.0017%` | **`0.83 µs`** | **`0.04%`** | `1,205,309 QPS` |
| **Java 25 `java.util.TreeMap` (Aged)** | `63.47 ns` | `0.0032%` | **`110.56 µs`** | **`5.53%`** | `9,045 QPS` |
| **Java 25 `ArrayList<ScheduledEvent>`** | — | — | `5.96 µs` *(chases aged refs!)* | `0.30%` | `167,656 QPS` |
| **Java 25 `PrimitiveBPlusTree` (`32`-slot)** | `28.33 ns` | `0.0014%` | **`1.97 µs`** | **`0.10%`** | `506,564 QPS` |
| **Java 25 `ColumnarFlatSnapshot` (`long[]`)** | `42.02 ns` | `0.0021%` | **`0.52 µs`** | **`0.03%`** | `1,933,871 QPS` |

- **Key Language Parity Finding:** On aged `2,048`-row window scans, **C++ `std::map` (`111.86 µs`) and Java 25 `TreeMap` (`110.56 µs`) tie almost identically** (`~9,000 QPS`/core), because both spend ~88% of their cycles (`0.12 IPC`, `59M` `dTLB` misses) waiting on cold DRAM pointers. Conversely, once object pointers are removed, **Java 25 `long[]` `ColumnarFlatSnapshot` (`0.52 µs`) and C++23 `SoaFlatMap` (`0.65–0.83 µs`) also tie at sub-microsecond speed**!
- **Envoy Routing Sidebar (Trading Table Slots *For* $O(1)$ Latency & Fast Rebuilds):**
  - `EnvoyRingHashLb` (`256` hosts $\times$ `1,024` vnodes = `262,144` sorted tokens, `4.0 MiB`): `88.57 ns` `lower_bound` route, **`9.77 ms` cluster rebuild sort**.
  - `EnvoyMaglevLb` (`65,537`-slot fixed permutation table, `256 KiB`): **`1.50 ns` $O(1)$ route (`59x` faster)**, **`0.84 ms` rebuild (`11.6x` faster)**.

---

## 2. Stage 2 — Flat Arrays Under Live Writes: Naive Shifting vs. Buffered Snapshots (`N = 262,144`)

Under `85%` `512`-row window reads + `15%` live event ingest/expire churn:

| Engine Architecture | Median Latency (`µs/op`) | Macro Architectural Trade-Off |
| :--- | :---: | :--- |
| **C++ Naive `SoaFlatMap` (per-event `memmove`)** | `12.39 µs` | **Slower than `std::map`**—15% `memmove` writes destroy flat-array read gains. |
| **C++ `std::map` (live pointer tree)** | `9.31 µs` | `1x` steady RAM & stable iterators, bottlenecked by pointer-chasing window reads. |
| **C++ `BufferedFlatWindow` (Prometheus / RocksDB pattern)** | **`2.12 µs`** | **`5.8x` faster than naive shifting**; trades `2x` transient merge RAM + delta buffer for microsecond reads. |
| **C++ `absl::btree_map` (`256B` cache-line nodes)** | **`2.24 µs`** | Matches buffered snapshots at `1x` compact RAM with immediate per-write sorted visibility. |
| **Java 25 `BufferedColumnarWindow` (`long[]` + delta)** | **`4.97 µs`** | Sustains live writes + fast columnar window scans with zero per-event heap object churn. |

---

## 3. Stage 3 — Spending Memory for Latency: Redis `ZSET` Dual-Index (`HashMap<JobId>` + Ordered Tree)

Deliberately adding a secondary `job_id` hash table (`N = 262,144` aged active jobs) to support fast `CancelJob(job_id)` alongside timestamp-ordered window queries:

- **C++ Mixed Service (`70%` `512`-row window + `30%` `CancelById` & `Schedule`):**
  - `std::map` + `HashMap<JobId, map::iterator>` (direct $O(1)$ stable iterator unlink): `6.65 µs/op`
  - **`absl::btree_map` + `HashMap<JobId, tsKey>`** (safe two-step lookup + erase, avoiding the ASan-proven node-split UAF): **`1.73 µs/op` (`3.84x` faster end-to-end)**!
- **C++ Pure Cancel-Before-Fire Timer Churn (`100%` `CancelById` + `Schedule`, `0%` range scans):**
  - `std::map` ($O(1)$ iterator unlink + `malloc` re-insert): `445.1 ns/op` vs. `absl::btree_map`: `359.7 ns/op` (`1.24x`)—explaining why Linux `epoll`/`hrtimer` (`rb_root_cached`) embeds `rb_node` **intrusively** inside existing structs to pay **zero** `malloc`/`free` calls!
- **Java 25 Mixed Dual-Index Service (`70%` `512`-row window + `30%` `CancelById` & `Schedule`):**
  - `java.util.TreeMap` + `HashMap<Long, Long>`: `7.01 µs/op` (and holding a `TreeMap` iterator across `put` throws `ConcurrentModificationException`!).
  - **`PrimitiveBPlusTree` + `Long2LongOpenHashMap` (`fastutil`)**: **`0.63 µs/op` (`11.18x` faster)**!

---

## 4. Macro Memory Economics (`1M` Singleton vs. `100M` Bulk Tier) & Cautionary Guardrails

| Language & Container (`32B` Event) | `1,000,000` Entries *(Singleton: Minor Impact)* | `100,000,000` Entries *(Bulk Tier: RAM vs. SSD/GC Cliff)* |
| :--- | :---: | :---: |
| **C++ `std::map`** | `76.42 MiB` (`80.1 B/entry`) | **`7.46 GiB`** (`100M` heap nodes) |
| **C++ `absl::btree_map`** | `56.29 MiB` (`59.0 B/entry`) | **`5.50 GiB`** (`-26.3%`; `-64.3%` on `16B` entries) |
| **C++ `SoaFlatMap`** | `38.28 MiB` (`40.1 B/entry`) | **`3.74 GiB`** (`2` contiguous buffers) |
| **Java 25 `TreeMap` (Default Headers)** | `106.51 MiB` (`111.7 B/entry`) | **`10.40 GiB`** (`300M` GC objects!) |
| **Java 25 `TreeMap` (`JEP 519` Compact Headers)** | **`83.60 MiB` (`-21.5%`, 1 JVM flag!)** | **`8.16 GiB`** |
| **Java 25 `ArrayList<ScheduledEvent>` (`JEP 519`)** | `41.81 MiB` (`-15.4%` vs. `49.44 MiB`) | `4.08 GiB` (`100M` record objects) |
| **Java 25 `PrimitiveBPlusTree` (`32`-slot)** | **`31.13 MiB` (`32.6 B/entry`)** | **`3.04 GiB` (`-70.8%` vs. default `TreeMap`)** |

### Cautionary Guardrails Against Blind Micro-Optimization
1. **Large `256B` Payload Trade-Off in `absl::btree_map` (`N = 262,144`):** Moving `256B` payloads out-of-line into a slab vector (`btree_map<u64, u32_id>`) speeds up **single point lookups by `1.77x` (`149.8 ns -> 84.5 ns`)** by restoring shallow tree fanout—yet **slows `512`-row value scans by `18%` (`4.48 µs -> 5.30 µs`)** because sorted keys dereference unsorted arrival slots in the slab!
2. **Branchless `cmov` Cache-vs.-DRAM Reversal:** Serial `cmov` binary search saves `11.4 ns` inside L1/L2 (`30.8 ns -> 19.3 ns` at `32 KiB`), then **loses in L3/DRAM (`281.4 ns -> 328.3 ns` at `128 MiB`)** by serializing load addresses (which is why `Clang 18.1` lowers the ternary back to `jb` in [`assembly/godbolt_comparison.s`](assembly/godbolt_comparison.s)).
3. **Chromium `.text` Binary Size (`12` Cold Non-Trivial Map Types at `-O3`):** `std::map` compiles to the smallest `.text` (`79,816 B`), vs. `boost::flat_map` (`85,683 B`, `+7.4%`), `SoaFlatMap` (`91,307 B`, `+14.4%`), and `absl::btree_map` (`153,154 B`, **`+91.9%`**).
