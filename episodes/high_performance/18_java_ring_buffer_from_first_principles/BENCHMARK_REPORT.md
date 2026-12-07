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

# Episode 18 Bare-Metal Benchmark & Hardware Telemetry Report

- **Machine:** AMD Ryzen 9 8945HX (16 physical cores / 32 threads, 2 × 8-core Zen 4 CCDs, 64 MiB total L3 = `32 MiB` per CCD, AVX-512, Linux 7.0)
- **CPU Affinity Control:** `1P -> 3C` / `1P -> 1C` runs pinned to **CCD 0 physical cores (`taskset -c 0-7`)** to eliminate SMT sibling collisions and random cross-CCD Infinity Fabric scheduler variance; `4P/8P` MPMC scaling pinned across all **16 physical cores (`taskset -c 0-15`)**.
- **Java Runtime:** Hermetic Bazel `remotejdk_25` (**OpenJDK 25.0.4 LTS**), `-Xms512m -Xmx512m` (G1GC default, Compact Object Headers `JEP 519`, and Generational ZGC `JEP 474`/`490`)
- **C++ Compiler:** GCC 13.3 (`-std=c++20 -O3 -march=native`)
- **Integrity Gate:** Every producer and every consumer sink validates a deterministic 64-bit XOR checksum across every event/frame (`PASS` required on 100% of runs). Reproduce all tables end-to-end via [`./run_ep18_forensics.sh`](./run_ep18_forensics.sh); JIT vs. C++20 disassembly is archived in [`assembly/jit_vs_cpp_comparison.s`](./assembly/jit_vs_cpp_comparison.s).

---

## 1. Progressive Build Ladder (`1 Producer -> 3 Telemetry Sinks`, Pinned CCD 0 `CPUs 0-7`)

| Stage | Isolated `perf stat` | Full-Suite (`mode=all`) | Context Switches | `IPC` | `cache-misses` / 1M ev | `dTLB` Misses | GC Pauses |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **V0: `ArrayBlockingQueue` (per-item `take` + `new`)** | **`9.68 M/s`** (`4M`) | `5.86 M/s` | **`112,943`** | `1.19` | `13.60M` | `936,607` | `1` (`1 ms`) |
| **V0b: `ArrayBlockingQueue` (`drainTo=64` + `new`)** | **`9.01 M/s`** (`4M`) | **`7.06 M/s`** (`+20.5%`) | **`124,875`** | `1.39` | `14.65M` | `1,058,212` | `1` (`1 ms`) |
| **V1: Shared Ring (`volatile` + packed + `% 65521`)** | **`8.94 M/s`** (`8M`) | `7.78 M/s` | **`467`** (`-99.6%`) | **`0.24`** | **`21.02M`** | `291,988` | `0` |
| **V2: `128B` Pad + Bitmask + Cached Min (`volatile`)** | **`15.30 M/s`** (`15M`) | **`17.31 M/s`** | `471` | `0.31` | `18.35M` | `305,349` | `0` |
| **V3: `VarHandle` Acq/Rel + `BusySpin` (`AdaptivePark`)** | **`19.92 M/s`** (`15M`) | **`24.23 M/s`** (`24.00 M/s`) | `466` | **`0.41`** | `16.50M` | `271,270` | `0` |
| **V4: Batched On-Heap (`batch=64`, fresh TLAB)** | **`233.29 M/s`** (`30M`) | **`232.31 M/s`** | `516` | **`2.51`** | **`2.17M`** (`-89.7%`) | **`207,500`** | `0` |
| **V4b: Batched On-Heap (`batch=64`, aged/scattered heap)** | **`136.10 M/s`** (`30M`) | **`128.79 M/s`** (`-44.6%`) | `613` | **`1.68`** | **`9.02M`** (`4.16x`) | **`36,773,594`** (**`177x`!**) | `0` |
| **V5: Java 25 FFM Off-Heap `MemorySegment` (`AUTO`)** | **`181.59 M/s`** (`30M`) | `190.46 M/s` *(compact run)* | `651` | **`3.07`** | **`2.31M`** | **`334,332`** | `0` |
| **V6: Pure Java 25 FFM Magic Mirror (`64B` var-frame)** | **`114.09 M/s`** (`30M`) | **`108.21–110.88 M/s`** | `891` | **`3.22`** | `2.39M` | `528,161` | `0` |

### 1b. Single-Variable Ablation (`V1 -> V2`, `6M` Events on Pinned CCD 0)
- **`V1.0` (`% 65521` + packed `AtomicLongArray` + uncached scan):** **`7.96 M/s`**
- **`V1.1` (+ Power-of-two `& mask` only):** **`10.13 M/s`** (`+27.3%` from removing `idiv`)
- **`V1.2` (+ `128B` `PaddedSequence` moats, still uncached producer scan):** **`10.72 M/s`** (`+5.8%` alone while producer still reads all 3 consumer cursors per publish)
- **`V2.0` (+ Producer-local `cachedMinConsumerSeq`):** **`16.68 M/s`** (`+55.6%` jump once cursor padding and producer gating-cache reuse eliminate cross-core coherency traffic together; `17.31 M/s` over `10M` events)

### 1c. Java 25 Compact Object Headers (`JEP 519`) & FFM `Arena` Scope Audit
- **Compact Object Headers (`-XX:+UseCompactObjectHeaders`):** `V4` fresh TLAB runs at **`229.71 M/s`**, while aged/scattered `V4b` still drops **`-45.5%`** to **`125.17 M/s`**, whereas flat off-heap `V5` runs at **`190.46 M/s`** (`+52.2%` faster than aged `V4b`).
- **Monomorphic vs. Polymorphic `Arena` Call Sites:** Isolated monomorphic `Arena.ofShared()` reaches **`184.62 M/s`** (`108.33 ms` over `20M` events), `Arena.ofAuto()` reaches **`181.59–190.46 M/s`** (`123.27 M/s` in `20M` run), and `Arena.global()` reaches **`131.84 M/s`**. Passing all three `Arena` types through one hot `MemorySegment` method inside the same JVM (`mode=all`) drops all three to **`114.20–117.42 M/s`** (`-36%` to `-38%`) due to polymorphic `MemorySessionImpl` receiver checks in HotSpot C2.

---

## 2. Fair Head-to-Head Comparison: Java 25 LTS vs. C++20 (`1P -> 3C`, Pinned CCD 0 `CPUs 0-7`)

| Workload (`1P -> 3C`, Identical `32B` Header + Payload Checksum) | **Java 25 LTS** (Pure FFM, `0` JNI, `0` `Unsafe`) | **C++20** (GCC 13.3 `-O3 -march=native`) | Engineering Takeaway |
| :--- | :---: | :---: | :--- |
| **Unbatched Locked Queue (`batch=1`, `3x` Queues)** | `V0 ArrayBlockingQueue`: **`5.86–9.68 M/s`** | `3x std::mutex + std::deque`: **`3.31 M/s`** (`0.20 GiB/s`) | Comparable order of magnitude; Java `V3` (`19.92–24.23 M/s`) beats unbatched mutex C++ by `6.0x–7.3x`. |
| **Batched Locked Queue (`batch=64`, `3x` Queues)** | `V0b ArrayBlockingQueue (drainTo=64)`: **`7.06–9.01 M/s`** | `3x std::mutex + std::deque (batch=64)`: **`11.60 M/s`** (`0.69 GiB/s`) | Fair `64`-batching helps mutexes `3.5x`, yet lock-free broadcast (`>110 M/s`) wins by `9.5x–20x` in both languages. |
| **Magic Mirror `64B` Frame (`32B` payload)** | **`110.67–114.09 M/s`** (`6.60 GiB/s`, **`3.22 IPC`**) | **`150.29–182.24 M/s`** (`8.96–10.86 GiB/s`, `1.80 IPC`) | C++20 leads on tiny frames (`7.4B` vs. `28.3B` C2 bounds-checked insns); Zen 4 OoO narrows `3.8x` insn gap at `3.22 IPC`. |
| **Magic Mirror `512B` Frame (`480B` payload)** | **`68.62 M/s`** (**`32.72 GiB/s`**) | **`93.82 M/s`** (**`44.74 GiB/s`**) | C++20 leads `1.37x` on medium `memcpy` frames (`0xa3579623b2071f1a`). |
| **Magic Mirror `4,096B` Frame (`4,064B` payload)** | **`17.75 M/s`** (**`67.72 GiB/s`**) | **`17.81 M/s`** (**`67.95 GiB/s`**) | **Silicon Parity (`99.7%`)** — L3 cache-bandwidth bound (`0xa26139cf7905549d`). |
| **Magic Mirror `8,192B` Frame (`8,160B` payload)** | **`12.75 M/s`** (**`97.25 GiB/s`**) | **`6.75 M/s`** (`51.52 GiB/s`) | HotSpot AVX-512 bulk copy stub shines inside shared `32 MiB` L3. |
| **Dual-CCD Infinity Fabric Penalty (`CPUs 0,1,8,9`)** | `64B`: **`46.09 M/s`** (`-57%`) • `8 KiB`: **`43.61 GiB/s`** (`-50%`) | *(Cross-CCD interconnect bound)* | Splitting producer & sinks across Zen 4 CCDs halves bandwidth vs. single-CCD (`108.24 M/s` / `86.58 GiB/s`). |
| **Cold-Start (`Window #01`, First `100K` frames)** | **`46.39 ms`** (`2.16 M/s`) $\rightarrow$ **`0.92 ms`** (`108.63 M/s`) Win #5 | **`0.22 ms`** (**`462.69 M/s`**) immediately | **Clear C++20 Advantage:** `211x` faster cold start prior to C2 compilation. |

---

## 3. Live Cross-Process, Cross-Language Zero-Copy IPC Finale

Separate OS processes sharing `/dev/shm/hotpath_ep18_ipc_*` on CCD 0 via pure Java 25 FFM `Linker` (`shm_open` + double `mmap`) and C++20 (`shm_open` + double `mmap`):

| Cross-Process IPC Test | Process & Role | Frames | Elapsed | Throughput | Wire Bandwidth | 64-Bit Checksum |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **Run A (`512B` frames, `2.38 GiB`, 1P $\rightarrow$ 2 Sinks)** | **Java 25 Producer** | `5,000,000` | `130.82 ms` | `38.22 M/s` | **`18.23 GiB/s`** | `0xa3579623b2071f1a` |
| | **C++20 Sink (`slot=0`)** | `5,000,000` | `130.32 ms` | **`38.37 M/s`** | **`18.30 GiB/s`** | `0xa3579623b2071f1a` (**PASS**) |
| | **Java 25 Sink (`slot=1`)** | `5,000,000` | `134.38 ms` | `37.21 M/s` | **`17.74 GiB/s`** | `0xa3579623b2071f1a` (**PASS**) |
| **Run B (`4,096B` frames, `3.81 GiB`, 1P $\rightarrow$ 1 Sink)** | **Java 25 Producer** | `1,000,000` | `109.89 ms` | `9.10 M/s` | **`34.71 GiB/s`** | `0x120ed75b5f6905e0` |
| | **C++20 Sink (`slot=0`)** | `1,000,000` | `109.43 ms` | **`9.14 M/s`** | **`34.86 GiB/s`** | `0x120ed75b5f6905e0` (**PASS**) |

---

## 4. Coordinated-Omission-Corrected Paced Tail Latency (`1M` Events @ `500K/s`, `512 MiB` Heap, Pinned CCD 0)

| Pipeline (`1P -> 3C`) | `p50` | `p99` | `p99.9` | `p99.99` | `Max` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Java 25 V0 `ArrayBlockingQueue` (G1GC)** | `2,383 ns` | `10,967 ns` | `467.5 µs` | `1,729.5 µs` | `1,924.1 µs` |
| **Java 25 V4 Batched Ring (`0` allocs, G1GC)** | **`103 ns`** | **`192 ns`** | **`1,930 ns`** (`1.93 µs`) | `32.6 µs` | `142.0 µs` |
| **Java 25 V4 Batched Ring (`0` allocs, Gen ZGC)** | **`105 ns`** | **`228 ns`** | **`2,283 ns`** (`2.28 µs`) | `14.8 µs` | `122.4 µs` |
| **Java 25 V4 + Accidental `4 KiB` Alloc (G1GC)** | `146 ns` | **`486.7 µs`** | **`2,506.8 µs`** (`2.51 ms`, **`1,299x`**) | `4,096.0 µs` | `4,292.6 µs` |
| **Java 25 V4 + Accidental `4 KiB` Alloc (Gen ZGC)** | `225 ns` | `1,322 ns` | **`66.2 µs`** (`38x` lower vs. G1GC) | `137.2 µs` | `211.2 µs` |
| **Java 25 V6 FFM Magic Mirror (G1GC / Gen ZGC)** | **`142 / 151 ns`** | **`237 / 274 ns`** | **`2,809 / 2,987 ns`** | **`13.6 / 11.6 µs`** | `73.5 / 63.0 µs` |
| **C++20 Magic Mirror (`1P -> 3C`, GCC 13.3)** | **`178 ns`** | **`348 ns`** | **`3,154 ns`** (`3.15 µs`) | `23.8 µs` | `86.8 µs` |

---

## 5. Multi-Producer Scaling (`V7`, 16 Physical Cores) & Fair Industrial Library Anchors

| Contender | Topology | Throughput | Java 25 `Unsafe` / Module Notes |
| :--- | :---: | :---: | :--- |
| **V7a MultiProducer `batch=1` (`lock xadd`)** | `1P -> 3C` / `4P -> 3C` / `8P -> 3C` | `13.59` $\rightarrow$ `13.03` $\rightarrow$ **`17.42 M/s`** *(RFO contention)* | **Zero** (`VarHandle` only) |
| **V7a MultiProducer `batch=64`** | `1P -> 3C` / `4P -> 3C` / `8P -> 3C` | `17.55` $\rightarrow$ `69.81` $\rightarrow$ **`211.37 M/s`** | **Zero** (preserves global total order) |
| **V7c Sharded-Per-Producer (`tryDrain`)** | `1P -> 3C` / `4P -> 3C` / `8P -> 3C` | **`84.18`** $\rightarrow$ **`82.45`** $\rightarrow$ **`172.05 M/s`** | **Zero** (per-producer order only) |
| **V7b Vyukov MPMC WorkQueue** | `4P -> 4C` competing | **`13.22 M/s`** | **Zero** (`VarHandle` only) |
| **JCTools `4.0.7` `MpmcArrayQueue`** | `4P -> 4C` competing | **`13.69 M/s`** | Prints **JDK 25 `JEP 498` `sun.misc.Unsafe` warning** |
| **JCTools `4.0.7` `SpscArrayQueue`** | `1P -> 1C` (`record`) | **`68.73 M/s`** | Prints **JDK 25 `JEP 498` `sun.misc.Unsafe` warning** |
| **LMAX Disruptor `4.0.0`** | `1P -> 3C` (`batch=64`) | **`159.70 M/s`** | Clean on Java 25 |
| **Real Logic Agrona `2.7.1` (`tryClaim` zero-copy)** | `1P -> 1C` / `4P -> 1C` (`64B` off-heap) | **`62.87 M/s`** / **`38.90 M/s`** | Requires `--add-opens/--add-exports java.base/jdk.internal.misc` on JDK 25 |
