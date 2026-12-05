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

# Episode 19 Bare-Metal Benchmark & PMU Telemetry Report

- **Machine:** `AMD Ryzen 9 8945HX` (`Zen 4`, `16` physical cores / `32` threads across two 8-core CCDs: `CPUs 0–7` on `L3:0` `32 MiB`, `CPUs 8–15` on `L3:1` `32 MiB`; `16 × 1 MiB` L2, `16 × 32 KiB` L1d)
- **OS & Toolchains:** `Linux x86_64`, `GCC 13.3.0` & `Clang 18.1.3` (`-std=c++20 -O3 -march=native`), Hermetic `OpenJDK 25 LTS` (`--config=java25`, `-Xms4g -Xmx4g -XX:+AlwaysPreTouch`)
- **BCR Libraries:** `abseil-cpp 20260526.0`, `boost.unordered 1.90.0.bcr.1`, `folly 2026.08.31.00`, `onetbb 2023.2.0`, `google_benchmark 1.9.5`
- **Reproducible Forensic Runner:** [`./run_ep19_forensics.sh`](./run_ep19_forensics.sh) (`assembly/godbolt_comparison.s`)
- **Live Compiler Explorer (Godbolt):** [`https://godbolt.org/z/48Yq3h8vM`](https://godbolt.org/z/48Yq3h8vM)

---

## 1. Story 1 — Tenant Feature-Flag & Rate-Policy Directory (`524,288` Aged `64B` Entries)

### 1.1 Uniform Random Keys (`95%` Read / `5%` Write + `20%` Negative `404` Misses, `M ops/s`)

| Engine | `1T` | `2T` | `4T` | `8T` (`CCD 0`) | `16T` (`2 CCDs`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `std_umap_shared_mtx` | `8.45` | `4.09` | `3.56` | `3.53` | `2.82` |
| `absl_flat_shared_mtx` | `25.23` | `5.17` | `4.40` | `4.16` | `3.40` |
| `absl_flat_excl_mtx` | `24.59` | `10.30` | `9.19` | `7.89` | `6.48` |
| `sharded64_absl_mtx` | `19.02` | `27.86` | `40.48` | `58.87` | `69.53` |
| `sharded256_absl_mtx` | `19.78` | `33.07` | `57.86` | `92.07` | `116.56` |
| `sharded256_absl_rwmtx` | `18.14` | `36.45` | `65.46` | `110.53` | `137.77` |
| `tbb_concurrent_hash_map` | `12.85` | `24.12` | `46.78` | `88.75` | `128.48` |
| **`boost_concurrent_flat`** | **`25.00`** | **`46.63`** | **`91.07`** | **`171.00`** | **`226.19`** |
| `folly_chm_bucket` | `11.33` | `22.24` | `39.23` | `75.14` | `118.60` |
| `folly_chm_simd` | `13.30` | `24.84` | `46.77` | `90.64` | `137.93` |
| `java_rwlock_hashmap` | `4.75` | `4.56` | `4.28` | `4.07` | `3.39` |
| `java25_chm_aged_heap` *(Fresh TLAB: `109.22`)* | `12.22` | `23.25` | `41.38` | `78.59` | `111.28` |

### 1.2 YCSB Scrambled Zipfian Skew (`s = 0.99`, `95%` Read / `5%` Write, `M ops/s`)

| Engine | `1T` | `2T` | `4T` | `8T` (`CCD 0`) | `16T` (`2 CCDs`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `std_umap_shared_mtx` | `15.54` | `5.04` | `4.16` | `3.92` | `3.04` |
| `absl_flat_shared_mtx` | `46.91` | `5.90` | `4.94` | `4.70` | `3.58` |
| `absl_flat_excl_mtx` | `49.75` | `19.62` | `16.99` | `14.08` | `9.04` |
| `sharded64_absl_mtx` | `41.03` | `41.61` | `60.05` | `75.71` | `56.35` |
| `sharded256_absl_mtx` | `40.35` | `54.72` | `80.33` | `109.15` | `68.55` |
| `sharded256_absl_rwmtx` | `28.67` | `54.20` | `86.44` | `81.95` | `37.85` |
| `tbb_concurrent_hash_map` | `23.31` | `40.47` | `76.90` | `134.28` | `92.61` |
| `boost_concurrent_flat` | `43.47` | `79.49` | `150.83` | **`271.84`** | `147.35` |
| **`folly_chm_bucket`** | `19.78` | `33.80` | `63.42` | `117.71` | **`150.97`** |
| `folly_chm_simd` | `27.22` | `46.40` | `89.19` | `161.96` | `123.29` |
| `java_rwlock_hashmap` | `13.40` | `7.75` | `6.01` | `5.40` | `4.76` |
| **`java25_chm_aged_heap`** *(Fresh TLAB: `182.90`)* | `21.92` | `38.56` | `65.33` | `125.95` | **`198.43`** |

### 1.3 Viral Single-Tenant Surge (`25%` Hits on `1` Global Flag, `99%` Read / `1%` Write, `M ops/s`)

| Engine | `1T` | `2T` | `4T` | `8T` (`CCD 0`) | `16T` (`2 CCDs`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `absl_flat_shared_mtx` | `63.28` | `21.50` | `15.10` | `14.31` | `10.46` |
| `sharded256_absl_mtx` | `57.75` | `42.41` | `47.10` | `44.76` | `22.14` |
| `sharded256_absl_rwmtx` | `35.07` | `68.23` | `86.15` | `82.96` | `36.56` |
| `tbb_concurrent_hash_map` | `30.39` | `43.55` | `60.94` | `63.08` | `35.06` |
| `boost_concurrent_flat` | `50.14` | `65.24` | `132.35` | `177.72` | `64.57` |
| `folly_chm_bucket` | `23.82` | `52.69` | `99.89` | `179.95` | `283.92` |
| **`folly_chm_simd`** | `35.67` | `59.25` | `116.55` | **`220.36`** | **`363.74`** |
| **`java25_chm_aged_heap`** *(Fresh TLAB: `325.31`)* | `21.80` | `59.72` | `100.67` | `198.94` | **`358.43`** |

### 1.4 Normalized Hash Control & Append-Only Metric-Tag Interning (`16T`, `Zipf s = 0.99`)
- **Normalized Hasher (`Default` vs. `SplitMix64`):** `sharded256_absl_mtx` (`67.60` vs. `67.97 M/s`), `tbb_concurrent_hash_map` (`91.69` vs. `78.93 M/s`), `boost_concurrent_flat` (`149.94` vs. `150.73 M/s`), `folly_chm_simd` (`123.47` vs. `125.48 M/s`).
- **Append-Only Interning (`95%` Read / `5%` Insert / `0%` Erase):** **`tbb::concurrent_unordered_map` = `202.04 M/s`** vs. `boost_concurrent_flat` (`149.87 M/s`), `folly_chm_simd` (`116.42 M/s`), and `tbb_concurrent_hash_map` (`103.40 M/s`).

---

## 2. Story 2 — Active Session Eviction Cache (`50%` Read / `25%` Insert / `25%` Erase)

### 2.1 `1T -> 16T` Churn Throughput (`524,288` Initial `64B` Sessions, `M ops/s`)

| Engine | Uniform `1T` | Uniform `8T` | Uniform `16T` | Zipf `1T` | Zipf `8T` | Zipf `16T` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `std_umap_shared_mtx` | `11.57` | `2.79` | `2.08` | `20.87` | `3.89` | `2.51` |
| `sharded64_absl_mtx` | `23.60` | `65.59` | `64.34` | `42.37` | `69.09` | `36.82` |
| **`sharded256_absl_mtx`** | `24.04` | `100.95` | **`107.73`** | `38.11` | `83.89` | `40.69` |
| `tbb_concurrent_hash_map` | `13.93` | `57.69` | `35.10` | `17.14` | `59.82` | `30.49` |
| **`boost_concurrent_flat`** | **`26.54`** | **`151.44`** | **`98.62`** | **`42.50`** | **`141.20`** | **`47.36`** |
| `boost_concurrent_node` | `22.47` | `125.56` | `96.08` | `34.67` | `129.53` | `45.78` |
| `folly_chm_bucket` | `9.76` | `45.21` | `19.62` | `13.57` | `57.43` | `19.43` |
| `folly_chm_simd` | `13.14` | `55.35` | `19.17` | `22.42` | `66.07` | `18.69` |
| **`java25_chm_preboxed_key`** | `10.21` | `68.59` | **`123.06`** | `13.52` | `73.11` | **`88.33`** |
| `java25_chm_autobox_long` | `9.64` | `66.85` | `119.53` | `14.29` | `71.17` | `87.77` |

### 2.2 Secondary Story 2 Audits (`256B` Values, Unreserved `16T` Resize Tail & `32T` Oversubscription)
- **`256B` `RichSessionProfile` (`16T` Uniform, `262,144` init):** `boost_concurrent_flat_256B` (`91.28 M/s`, `251.3 MiB`) vs. **`boost_concurrent_node_256B` (`86.17 M/s`, `76.2 MiB` = `-70%` RAM)** vs. `folly_chm_simd_256B` (`16.41 M/s`, `15.6 MiB`).
- **Unreserved Concurrent Growth (`16T`, `64 -> 1,048,576` Inserts):**
  - `sharded256_absl_mtx`: `20.35 M/s` | `p50 = 291 ns` | `p99 = 2,145 ns` | `p99.9 = 171.89 µs` | **`Max = 577.38 µs`**
  - `java25_chm_help_transfer`: `16.41 M/s` | `p50 = 270 ns` | `p99 = 5,130 ns` | **`p99.9 = 8.67 µs`** | `Max = 5,804.38 µs`
  - `tbb_concurrent_hash_map`: `13.09 M/s` | `p50 = 982 ns` | `p99 = 3,978 ns` | **`p99.9 = 7.14 µs`** | `Max = 5,829.40 µs`
  - `folly_chm_simd`: `22.30 M/s` | `p50 = 220 ns` | `p99 = 2,766 ns` | `p99.9 = 52.16 µs` | `Max = 15,089.97 µs`
  - `boost_concurrent_flat`: `6.45 M/s` | `p50 = 481 ns` | `p99 = 912 ns` | `p99.9 = 3.72 µs` | **`Max = 59,081.88 µs` (`59.08 ms`)**
- **`16T` Physical vs. `32T` SMT vs. `32T-on-16C` Oversubscription (`Zipf s = 0.99`):** `sharded256_absl_mtx` (`42.48` / `41.54` / `39.80 M/s`), `tbb` (`30.41` / `32.40` / `28.94 M/s`), `boost_flat` (`47.77` / `41.81` / `50.66 M/s` thanks to Peter Dimov's `rw_spinlock::yield` backoff!), `folly_simd` (`18.60` / `14.19` / `17.31 M/s`).

---

## 3. Story 3 — Shared-Nothing vs. Wait-Free Shared Maps (`16T`)

- **`RcuSnapshotDirectory` (`99.9%` Read Viral Flag):** **`1,358.53 M/s`** (`16T` reads), with Copy-on-Write update latency of **`1.75 ms`** (`64K` entries) and **`46.85 ms`** (`512K` entries).
- **`ShardPerCoreSessionEngine` vs. Shared Maps (`16T`):**
  - **Key-Affine Ingress Routing (`Uniform 50R/25I/25E`):** **`420.31 M/s`** (`0` locks, `0` cross-core hops; `3.37 G/s` on `256K` L2-resident Google Benchmark!).
  - **Unrouted `16x16` SPSC Mesh (`Uniform 50R/25I/25E`):** **`194.61 M/s`** (`176.59 M/s` on `Viral25pct` mixed churn).
  - **Adversarial `100%` Single-Key Hot Read (`16T`):**
    - `tbb_concurrent_hash_map`: `10.06 M/s`
    - `boost_concurrent_flat`: `18.67 M/s`
    - `spc_spsc_mesh_100pct_1key` (`Shard-Per-Core` capped on `1` owner core): `126.35 M/s`
    - **`folly_chm_simd` (Hazard Pointers in MESI `Shared S`)**: **`1,230.45 M/s`**
    - **`java25_chm` (GC + `tabAt` in MESI `Shared S`)**: **`3,551.04 M/s`**

---

## 4. Isolated `1,000,000 × 64B` Memory Footprint & Unmultiplexed `16T` `perf stat` (`33,554,432` Ops)

### 4.1 Isolated `1,000,000`-Entry Memory Audit
- **C++20 `VmRSS` Delta:** `boost_node` = **`94.51 MiB` (`99.1 B/entry`)** | `std_umap` = `99.74 MiB` (`104.6 B`) | `tbb_chm` = `107.72 MiB` (`113.0 B`) | `folly_simd` = `123.11 MiB` (`129.1 B`) | `folly_bucket` = `130.39 MiB` (`136.7 B`) | `boost_flat` = `138.22 MiB` (`144.9 B`) | `sharded256_absl` = `146.17 MiB` (`153.3 B`) | `shard_per_core` = `152.13 MiB` (`159.5 B`).
- **Java 25 Live Heap Delta (`1,000,000` `Long` + `SessionState` + `Node`):** Default Headers = `124.64 MiB` (`130.7 B/entry`) vs. **`-XX:+UseCompactObjectHeaders` (`JEP 519`) = `109.36 MiB` (`114.7 B/entry`, `-12.3%` live heap)** inside a pre-touched `-Xms4g` JVM heap.

### 4.2 Unmultiplexed `16T` Zen 4 `perf stat` Highlights (`33,554,432` Operations; `3,145,728` on `absl_shared_mtx`)

| Workload & Engine | `Pass A` `M/s` | `IPC` | `LLC Misses` | `Context Switches` | `dTLB Load Misses` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **`s1_viral` — `absl_shared_mtx`** *(3.15M ops)* | `8.31` | `0.86` *(futex)* | `14.78M` | `93,766` *(`284,388` Zipf)* | `3.60M` |
| **`s1_viral` — `sharded256_absl`** | `22.19` | `0.22` | `227.86M` | **`560,456`** | `16.48M` |
| **`s1_viral` — `tbb_chm`** | `30.71` | **`0.10`** | `232.27M` | `92` | `26.51M` |
| **`s1_viral` — `boost_flat`** | `63.50` | **`0.18`** | `134.97M` | `87` | `16.03M` |
| **`s1_viral` — `folly_simd`** | **`379.86`** | **`1.23`** | **`82.82M`** | `231` | `26.29M` |
| **`s1_viral` — `java25_chm`** | **`430.40`** | `0.47` | `184.47M` | `2,468` | `43.26M` |
| **`s2_churn` — `sharded256_absl`** | `119.35` | `0.47` | `198.78M` | `29,017` | `34.60M` |
| **`s2_churn` — `tbb_chm`** | `59.24` | `0.17` | `177.66M` | `102` | `50.47M` |
| **`s2_churn` — `boost_flat`** | **`170.13`** | `0.42` | `164.99M` | `65` | **`24.83M`** |
| **`s2_churn` — `folly_simd`** | `21.51` | `0.35` | `277.85M` | `3,231` | `52.09M` |
| **`s2_churn` — `java25_chm`** | `93.43` | `0.66` | `346.08M` | `3,206` | `91.79M` |
| **`s2_churn` — `shard_per_core`** | **`686.11`** | **`1.13`** | **`64.02M`** | **`72`** | **`2.14M`** |

### 4.3 Live Concurrency Traps ### 4.3 Live Concurrency Traps & Safety Verification (`telemetry/06_live_traps_output.txt` & `08_java25_full.txt`) Safety Verification (`live_concurrency_traps`, `live_unsafe_erase_tsan_repro` ### 4.3 Live Concurrency Traps & Safety Verification (`telemetry/06_live_traps_output.txt` & `08_java25_full.txt`) `java_map_forensics --mode=traps`)
- **`tbb::concurrent_hash_map` Unordered Two-`accessor` Rotation (`8T`):** Single-threaded unit check `PASS`; under 8-thread contention on overlapping session pairs, all 8 threads froze in a circular lock-order deadlock after **`459`** operations.
- **Canonical Key Ordering (`std::minmax` + Two `tbb::accessor`s, `8T`):** Completed `200,000` concurrent session transfers in **`23.08 ms`** (`0` deadlocks).
- **Iterator-Free Closure Visitation (`boost::concurrent_flat_map::visit`, `8T`):** Completed `200,000` concurrent session transfers in **`33.94 ms`** (`0` deadlocks + debug `BOOST_UNORDERED_CONCURRENT_REENTRANCY_CHECK` guard).
- **`tbb::concurrent_unordered_map::unsafe_erase` Under GCC `ThreadSanitizer`:** Caught live `WARNING: ThreadSanitizer: data race` (`operator delete` freeing a `list_node` concurrently read by `find()` via `order_key()`).
- **Java 25 `ConcurrentHashMap.computeIfAbsent` Bin-Monitor Audits:** Nested `computeIfAbsent` on the same bin threw `IllegalStateException: Recursive update`; a simulated `15 ms` blocking lookup inside `computeIfAbsent` stalled an unrelated key's `put()` in that colliding bin for **`14,763 µs`**.
