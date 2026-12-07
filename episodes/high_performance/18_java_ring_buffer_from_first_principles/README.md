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

# Episode 18: Engineering a Lock-Free Ring Buffer in Modern Java 25 — From First Principles to Bare Metal

> **Official Companion Code, Progressive Java 25 LTS Ring Buffers (`V0`–`V7`), Pure-Java Linux MMU Magic Mirror, Live Cross-Process Java 25 $\rightarrow$ C++20 IPC, Disassembly & Linux `perf stat` Suite for [Hot Path Engineering (`@HotPathEng`)](https://youtube.com/@HotPathEng) Episode 18.**  
> **Domain:** Distributed Observability Telemetry Pipeline (`TelemetryIngestService`: Producer $\rightarrow$ Alerting, Metrics Rollup & Batch Storage Sinks)  
> **Runtimes:** Hermetic **OpenJDK 25 LTS** (`--config=java25`, zero preview flags, zero `sun.misc.Unsafe`) & **C++20** (`GCC 13.3 -O3 -march=native`) pinned to **AMD Ryzen 9 8945HX Zen 4 Linux**  
> **Full Bare-Metal Telemetry Report:** [`BENCHMARK_REPORT.md`](./BENCHMARK_REPORT.md)

In production systems, start by evaluating proven libraries (**LMAX Disruptor**, **Real Logic Agrona**, **JCTools**) or standard `ArrayBlockingQueue` with `drainTo` when rates are modest. Here we build a ring buffer step-by-step (`V0` $\rightarrow$ `V7`) to learn the hardware mechanics, measure real trade-offs (including aged-heap TLB scatter and chiplet locality), and compare fairly alongside—and across shared-memory IPC with—our Episode 03 C++20 Magic-Mirror Ring Buffer.

---

## Key Verified Bare-Metal Highlights (Pinned AMD Ryzen 9 8945HX CCD 0 Linux)

- **Step-by-Step Java 25 Build & Aged-Heap Discovery (`1P -> 3C`):** `V0/V0b ArrayBlockingQueue` (`5.86–9.68 M/s` per-item, `7.06–9.01 M/s` with `drainTo(64)`, `112.9K–124.9K` context switches) $\rightarrow$ `V1` (`8.94 M/s`, `0.24 IPC` false-sharing stall) $\rightarrow$ `V1->V2` Ablation (`7.96` $\rightarrow$ `10.13` `+Bitmask` $\rightarrow$ `10.72` `+128B Pad` $\rightarrow$ `16.68–17.31 M/s` `+Cached Min`) $\rightarrow$ `V3` (`24.23 M/s`, `VarHandle.setRelease` removing x86 `lock add [rsp-0x40], 0`) $\rightarrow$ `V4` (**`233.29 M/s`** on fresh startup TLABs, dropping **`-41.7%` to `136.10 M/s`** with **`177x` more dTLB misses** on an aged/scattered heap) $\rightarrow$ `V5` Flat Off-Heap `MemorySegment` (**`181.59–190.46 M/s`**, `3.07 IPC`, immune to heap scatter).
- **Pure Java 25 Linux MMU Magic Mirror (`V6` — `0` JNI, `0` `Unsafe`):** Sustains **`110.67–114.09 M/s`** (`64B`, `3.22 IPC`, `142 ns` `p50` / `237 ns` `p99` paced latency), **`32.72 GiB/s`** (`512B`), **`67.72 GiB/s`** (`4 KiB` — dead-even parity with C++20 at **`67.95 GiB/s`**), and **`97.25 GiB/s`** (`8 KiB`) inside CCD 0 L3 (vs. **`43.61 GiB/s`** across dual CCDs over Infinity Fabric).
- **Live Zero-Copy Cross-Process Java 25 $\rightarrow$ C++20 IPC Finale:** Streams `1,000,000 × 4,096B` (`3.81 GiB`) across separate OS processes over `/dev/shm` at **`34.86 GiB/s`** and `5,000,000 × 512B` (`2.38 GiB`) simultaneously to both a **C++20 sink** and a **Java 25 sink** at **`18.30 GiB/s`** with **100% matching 64-bit checksums**.
- **Balanced Engineering Trade-Offs:** C++20 leads on tiny `64B` tight loops (`150.29–182.24 M/s`) and wins cold start by **`211x`** (`0.22 ms` vs. `46.39 ms` first `100K` frames); one accidental `4 KiB` hot-path allocation raises Java G1GC `p99.9` **`1,299x`** (`1.93 µs` $\rightarrow$ `2.51 ms`, reduced `38x` to `66.2 µs` by Generational ZGC); and mixing three FFM `Arena` types at one hot call site costs `~37%` (`184.62 M/s` monomorphic vs. `114.20–117.42 M/s` polymorphic).

---

## Directory Contents

- **Java 25 LTS Progressive Build ([`java/com/hotpath/episode18/`](java/com/hotpath/episode18/)):**
  - Domain & Wire Protocol: [`model/TelemetryEvent.java`](java/com/hotpath/episode18/model/TelemetryEvent.java), [`model/TelemetrySlot.java`](java/com/hotpath/episode18/model/TelemetrySlot.java), [`model/TelemetryFrameLayout.java`](java/com/hotpath/episode18/model/TelemetryFrameLayout.java)
  - Modern Wait Trade-Offs: [`wait/WaitStrategy.java`](java/com/hotpath/episode18/wait/WaitStrategy.java) (`sealed interface` + `Thread.onSpinWait()`)
  - Progressive Rings: [`ring/PaddedSequence.java`](java/com/hotpath/episode18/ring/PaddedSequence.java), [`ring/V0BlockingQueuePipe.java`](java/com/hotpath/episode18/ring/V0BlockingQueuePipe.java) through [`ring/V7ShardedProducerPipe.java`](java/com/hotpath/episode18/ring/V7ShardedProducerPipe.java)
  - Pure-Java MMU Magic Mirror: [`nativeinterop/LinuxMagicMirror.java`](java/com/hotpath/episode18/nativeinterop/LinuxMagicMirror.java) (FFM `Linker` $\rightarrow$ `memfd_create`/`shm_open`/`mmap`)
  - Fair Industrial Anchors & Forensics: [`ref/IndustrialLibraryBenchmarks.java`](java/com/hotpath/episode18/ref/IndustrialLibraryBenchmarks.java) (Disruptor 4.0, Agrona 2.7 `tryClaim`, JCTools 4.0) & [`bench/JavaRingForensics.java`](java/com/hotpath/episode18/bench/JavaRingForensics.java)
  - JUnit 5 Suite: [`javatests/com/hotpath/episode18/RingBufferEvolutionTest.java`](javatests/com/hotpath/episode18/RingBufferEvolutionTest.java)
- **C++20 Parity Library, Benchmarks & Live IPC Consumer:**
  - [`../../../common/java_ring_buffer/telemetry_wire_protocol.h`](../../../common/java_ring_buffer/telemetry_wire_protocol.h) & [`../../../common/java_ring_buffer/cpp_ring_parity_test.cc`](../../../common/java_ring_buffer/cpp_ring_parity_test.cc)
  - [`cpp/benchmark.cc`](cpp/benchmark.cc), [`cpp/cpp_ring_parity.cc`](cpp/cpp_ring_parity.cc), [`cpp/cpp_ipc_consumer.cc`](cpp/cpp_ipc_consumer.cc)
- **Assembly, Telemetry Report & Automated Runner:**
  - [`assembly/jit_vs_cpp_comparison.s`](assembly/jit_vs_cpp_comparison.s) (HotSpot C2 `V2`/`V3`/`V6` JIT vs. GCC 13.3 C++20 disassembly)
  - [`BENCHMARK_REPORT.md`](BENCHMARK_REPORT.md) • [`run_ep18_forensics.sh`](run_ep18_forensics.sh)

---

## Reproducing Locally With Bazel 9

```bash
# 1. Run Java 25 JUnit 5 & C++20 GoogleTest verification suites
bazel test -c opt --config=java25 \
  //common/java_ring_buffer:cpp_ring_parity_test \
  //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_test

# 2. Run C++20 Google Benchmark & bare-metal parity harness
bazel run -c opt //episodes/high_performance/18_java_ring_buffer_from_first_principles:benchmark
bazel run -c opt //episodes/high_performance/18_java_ring_buffer_from_first_principles:cpp_ring_parity -- --events=10000000 --batch=64

# 3. Run Java 25 LTS progression, Compact Object Headers (JEP 519) & Generational ZGC
bazel run -c opt --config=java25 //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_forensics -- --mode=all --events=10000000
bazel run -c opt --config=java25 //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_forensics_compact_headers -- --mode=progression --events=10000000
bazel run -c opt --config=java25 //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_forensics_zgc -- --mode=latency

# 4. Run the full pinned bare-metal forensics, cross-process IPC & Linux perf stat suite
./episodes/high_performance/18_java_ring_buffer_from_first_principles/run_ep18_forensics.sh
```
