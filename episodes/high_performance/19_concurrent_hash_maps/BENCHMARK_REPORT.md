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

# Episode 19 Bare-Metal Workflow Benchmark & PMU Telemetry Report

- **Machine:** `AMD Ryzen 9 8945HX` (`Zen 4`, `16` physical cores / `32` threads across two 8-core CCDs: `CPUs 0–7` on `L3:0` `32 MiB`, `CPUs 8–15` on `L3:1` `32 MiB`)
- **OS & Toolchains:** `Linux x86_64`, `GCC 13.3.0` & `Clang 18.1.3` (`-std=c++20 -O3 -march=native`), Hermetic `OpenJDK 25 LTS` (`--config=java25`, `-Xms4g -Xmx4g -XX:+AlwaysPreTouch`)
- **BCR Libraries:** `abseil-cpp 20260526.0`, `boost.unordered 1.90.0.bcr.1`, `folly 2026.08.31.00`, `onetbb 2023.2.0`, `google_benchmark 1.9.5`
- **Reproducible Forensic Runner:** [`./run_ep19_forensics.sh`](./run_ep19_forensics.sh) (`assembly/godbolt_comparison.s`)
- **Live Compiler Explorer (Godbolt):** [`https://godbolt.org/z/48Yq3h8vM`](https://godbolt.org/z/48Yq3h8vM)

---

## 1. Workflow 1 & 3 — Read-Through Route Policy Cache (`524,288` Aged `64B` Entries)

### 1.1 Uniform Random Keys (`95%` Read / `5%` Refresh + `20%` Cache Misses, `M ops/s`)

| Engine | `1T` | `2T` | `4T` | `8T` (`CCD 0`) | `16T` (`2 CCDs`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `absl_flat_shared_mtx` | `26.40` | `4.97` | `4.33` | `4.14` | `3.36` |
| `absl_flat_excl_mtx` | `24.92` | `10.89` | `9.28` | `8.36` | `6.70` |
| `sharded256_absl_mtx` | `18.92` | `34.53` | `58.11` | `93.02` | `115.52` |
| `tbb_concurrent_hash_map` | `10.53` | `24.71` | `45.80` | `90.55` | `137.75` |
| **`boost_concurrent_flat`** | **`24.91`** | **`47.07`** | **`86.37`** | **`175.37`** | **`239.82`** |
| `folly_chm_simd` | `14.38` | `25.82` | `49.71` | `93.71` | `135.35` |
| `java_rwlock_hashmap` | `6.11` | `5.08` | `4.50` | `4.13` | `3.66` |
| `java25_chm_aged_heap` | `11.69` | `24.26` | `44.47` | `81.83` | `117.77` |

### 1.2 YCSB Scrambled Zipfian Skew (`s = 0.99`, `95%` Read / `5%` Refresh, `M ops/s`)

| Engine | `1T` | `2T` | `4T` | `8T` (`CCD 0`) | `16T` (`2 CCDs`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `absl_flat_shared_mtx` | `48.12` | `6.75` | `4.87` | `4.63` | `3.56` |
| `absl_flat_excl_mtx` | `51.45` | `18.44` | `15.59` | `14.49` | `8.98` |
| `sharded256_absl_mtx` | `37.15` | `49.90` | `79.89` | `111.84` | `68.66` |
| `tbb_concurrent_hash_map` | `23.25` | `41.58` | `78.26` | `136.08` | `93.54` |
| `boost_concurrent_flat` | `44.10` | `78.73` | `151.52` | **`284.47`** | `151.71` |
| `folly_chm_simd` | `20.36` | `46.17` | `87.13` | `160.05` | `124.48` |
| `java_rwlock_hashmap` | `13.05` | `6.19` | `6.38` | `5.47` | `4.88` |
| **`java25_chm_aged_heap`** | `21.93` | `41.13` | `66.27` | `138.60` | **`212.15`** |

### 1.3 Customer Flash-Sale / Hot-Route Spike (`25%` Reads Hit `1` Route, `99%` Read / `1%` Refresh, `M ops/s`)

| Engine | `1T` | `2T` | `4T` | `8T` (`CCD 0`) | `16T` (`2 CCDs`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `absl_flat_shared_mtx` | `73.00` | `26.34` | `16.26` | `14.59` | `10.22` |
| `sharded256_absl_mtx` | `58.77` | `42.33` | `45.37` | `44.01` | `21.76` |
| `tbb_concurrent_hash_map` | `31.72` | `44.72` | `60.18` | `63.37` | `34.28` |
| `boost_concurrent_flat` | `52.34` | `84.54` | `134.90` | `174.97` | `67.55` |
| **`folly_chm_simd`** | `36.11` | `62.20` | `118.47` | **`218.62`** | **`325.47`** |
| **`java25_chm_aged_heap`** | `31.95` | `57.83` | `110.06` | `151.88` | **`328.93`** |

- **Normalized Hasher Control (`16T` `Zipf s = 0.99`, Default vs. `SplitMix64`):** `sharded256_absl_mtx` (`68.81` vs. `68.34 M/s`), `tbb_concurrent_hash_map` (`101.56` vs. `102.61 M/s`), `boost_concurrent_flat` (`150.92` vs. `154.65 M/s`), `folly_chm_simd` (`124.05` vs. `122.89 M/s`).

---

## 2. Workflow 2 — Ephemeral Per-Node Connection & Rate-Limiter Table (`50%` Read+Token / `25%` Insert / `25%` Erase)

| Engine | Uniform `1T` | Uniform `8T` | Uniform `16T` | Zipf `1T` | Zipf `8T` | Zipf `16T` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`sharded256_absl_mtx`** | `24.23` | `103.42` | **`109.09`** | `42.77` | `86.22` | `43.40` |
| `tbb_concurrent_hash_map` | `13.30` | `58.63` | `35.43` | `22.48` | `60.75` | `30.57` |
| **`boost_concurrent_flat`** | **`24.88`** | **`160.68`** | **`99.95`** | **`44.51`** | **`139.25`** | **`47.79`** |
| `boost_concurrent_node` | `23.03` | `132.02` | `97.59` | `38.57` | `129.44` | `46.87` |
| `folly_chm_simd` | `15.07` | `55.39` | `19.75` | `23.85` | `69.04` | `18.20` |
| **`java25_chm`** | `9.35` | `60.78` | **`99.42`** | `14.05` | `64.28` | **`72.75`** |

- **Unreserved Startup Growth Tail (`16T`, `64 -> 1,048,576` Inserts):**
  - `sharded256_absl_mtx`: `Max = 539.59 µs` (`0.54 ms`)
  - `java25_chm_help_transfer`: `p99.9 = 9.41 µs` | `Max = 6,361.56 µs`
  - `boost_concurrent_flat` (without `.reserve()`): `Max = 62,359.43 µs` (`62.36 ms`)
- **Large `256B` `ExtendedStreamDiagnostics` (`16T` Uniform):** `boost_concurrent_flat_256B` (`91.70 M/s`, `251.3 MiB`) vs. `boost_concurrent_node_256B` (`79.59 M/s`, **`76.2 MiB`**).
- **`1,000,000`-Entry Memory Audit:** Java 25 default object headers = `124.64 MiB` vs. **`-XX:+UseCompactObjectHeaders` (`JEP 519`) = `109.36 MiB` (`-12.3%`)**; C++ `VmRSS` delta: `boost_node` (`94.48 MiB`), `tbb_chm` (`107.68 MiB`), `folly_simd` (`122.99 MiB`), `boost_flat` (`138.11 MiB`), `sharded256_absl` (`146.11 MiB`).

---

## 3. Workflow 4 — Ownership Alternatives & Concurrency Bug Reproducers

- **`RcuSnapshotDirectory` (`16T` Hot Route Read):** **`2,065.61 M/s`**, with Copy-on-Write publish latency of **`1.30 ms`** (`64K` routes) and **`44.04 ms`** (`512K` routes).
- **`ShardPerCoreConnectionEngine` (`16T`):**
  - **Key-Affine Socket Routing (`Uniform 50R/25I/25E`):** **`436.22 M/s`** (`674.21 M/s` in `perf stat` at `1.11 IPC`, `2,150,151` `dTLB` misses vs. `46,768,442` on Folly).
  - **Unrouted `16x16` SPSC Forwarding Mesh (`Uniform`):** **`188.91 M/s`**.
  - **`100%` Single-Hot-Key Read Stress Test (`16T`):** `tbb_concurrent_hash_map` = `9.16 M/s` | `boost_concurrent_flat` = `17.48 M/s` | `Shard-Per-Core` (1 owner core cap) = `126.14 M/s` | **`folly_chm_simd` = `1,432.81 M/s`** | **`java25_chm` = `3,339.75 M/s`**.
- **Reproducible Concurrency Traps:**
  - **QUIC Connection Migration (`live_concurrency_traps.cc`):** Unordered two-`accessor` migration froze all 8 threads after **`981`** operations; `std::minmax` canonical ordering finished `200,000` migrations in **`22.90 ms`** and `boost::concurrent_flat_map::visit` finished in **`32.96 ms`**.
  - **Java 25 `computeIfAbsent` Cache-Miss Traps (`JavaConcurrentMapForensics.java`):** `15 ms` control-plane RPC inside `computeIfAbsent` stalled an unrelated colliding route's `put()` for **`14,742 µs`**; nested fallback `computeIfAbsent` in the same bin threw `IllegalStateException: Recursive update`.

---

## 4. Unmultiplexed `16T` Zen 4 `perf stat` Hardware Telemetry (`33,554,432` Ops)

| Workload & Engine | `Pass A` `M/s` | `IPC` | `LLC Misses` | `Context Switches` | `dTLB Load Misses` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **`w1_zipf` — `absl_shared_mtx`** *(3.15M ops)* | `2.59` | `0.77` | `25,853,657` | **`287,046`** | `5,509,745` |
| **`w1_hot` — `sharded256_absl`** | `22.19` | `0.23` | `225,937,556` | **`528,210`** | `16,844,182` |
| **`w1_hot` — `tbb_chm`** | `30.43` | **`0.10`** | `236,029,150` | `83` | `26,695,640` |
| **`w1_hot` — `boost_flat`** | `62.32` | **`0.18`** | `135,719,083` | `81` | `15,869,933` |
| **`w1_hot` — `folly_simd`** | **`379.94`** | **`1.22`** | **`84,454,065`** | `183` | `26,112,201` |
| **`w1_hot` — `java25_chm`** | **`306.89`** | `0.45` | `195,388,322` | `2,830` | `44,725,692` |
| **`w2_churn` — `boost_flat`** | **`174.87`** | `0.40` | `163,437,672` | `72` | `26,857,840` |
| **`w2_churn` — `folly_simd`** | `17.04` | `0.25` | `361,123,196` | `1,860` | `46,768,442` |
| **`w2_churn` — `java25_chm`** | `104.10` | `0.66` | `346,574,009` | `3,118` | `82,334,638` |
| **`w2_churn` — `shard_per_core`** | **`674.21`** | **`1.11`** | **`64,637,944`** | **`52`** | **`2,150,151`** |
