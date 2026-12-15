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

![Hot Path Engineering Banner](docs/hotpath_engineering_banner.jpg)

# ⚡ Hot Path Engineering — Production Low-Latency Systems Library

[![YouTube Channel](https://img.shields.io/badge/YouTube-Hot%20Path%20Engineering-red?logo=youtube)](https://youtube.com/@HotPathEng)
[![C++20](https://img.shields.io/badge/C%2B%2B-20-blue.svg)](https://en.cppreference.com/w/cpp/20)
[![Rust](https://img.shields.io/badge/Rust-1.91-orange.svg)](https://www.rust-lang.org/)
[![Java 21 & 25 LTS](https://img.shields.io/badge/Java-21_%26_25_LTS-purple.svg)](https://openjdk.org/)
[![Bazel 9](https://img.shields.io/badge/Bazel-9.3.3-green.svg)](https://bazel.build/)
[![Google Benchmark](https://img.shields.io/badge/Google_Benchmark-1.9.5-brightgreen.svg)](https://github.com/google/benchmark)
[![CI](https://github.com/ktgorekore/hotpathcplusplus/actions/workflows/ci.yml/badge.svg)](https://github.com/ktgorekore/hotpathcplusplus/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

> **Official companion code repository for the [Hot Path Engineering YouTube Channel](https://youtube.com/@HotPathEng) (`@HotPathEng`).**  
> *(Formerly **Hot Path C++** — repository URL kept as `hotpathcplusplus` so existing video links never break.)*  
> We deconstruct bare-metal systems engineering across **C++20, Rust, and Java (JVM)** — tracing real production workloads from language semantics, compilers, and HotSpot JIT down to SIMD, CPU caches, store buffers, allocators, and Linux `perf` PMUs.

---

## 📺 Featured Deep-Dive Tracks & Episodes

All episode companion benchmarks, challenges, and hardware verification suites are organized into two dedicated tracks under [`episodes/`](episodes/) to prevent path collisions:

### 🏎️ Track 1: High-Performance Systems & Bare-Metal Microarchitecture — C++, Rust & Java (`episodes/high_performance/`)

| Episode | Title | Directory / Bazel Package | Companion Video |
| :--- | :--- | :--- | :--- |
| **Episode 03** | **Zero-Copy IPC at 286 GiB/s in C++20 (The Linux MMU Magic Mirror Hack!)** | [`common/shared_memory/`](common/shared_memory/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 04** | **Stop Locking Your Hash Maps! (perf, pprof & 831M Ops/Sec RCU Teaser)** | [`common/concurrency/`](common/concurrency/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 05** | **How to Measure C++ Performance Without Fooling Yourself (Microbenchmarks & PMUs)** | [`common/measurement/`](common/measurement/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 06** | **Stop Chasing Pointers: The Cost of Abstraction (OOP vs. std::variant)** | [`episodes/high_performance/06_cost_of_abstraction/`](episodes/high_performance/06_cost_of_abstraction/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 07** | **The Silicon Time Machine: Out-of-Order Execution & The Superscalar Pipeline** | [`episodes/high_performance/07_out_of_order_execution/`](episodes/high_performance/07_out_of_order_execution/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 08** | **The Concurrency Mystery: Store Buffers, Total Store Order & C++20 Atomics** | [`episodes/high_performance/08_store_buffers_and_reordering/`](episodes/high_performance/08_store_buffers_and_reordering/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 09** | **Scaling Lock-Free C++ Across 16 Cores (MESI Coherency, RFO Traffic & Production Patterns)** | [`episodes/high_performance/09_mesi_and_atomics/`](episodes/high_performance/09_mesi_and_atomics/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 10** | **Locks Under the Hood — Why `std::shared_mutex` Is Slower Than `std::mutex`, Seqlocks, `futex` & 64-Shard Maps** | [`episodes/high_performance/10_locks_under_the_hood/`](episodes/high_performance/10_locks_under_the_hood/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 11** | **Every Pointer Is a Lie: Syscalls, Page Faults & the Hardware MMU in C++20** | [`episodes/high_performance/11_syscalls_traps_and_mmu/`](episodes/high_performance/11_syscalls_traps_and_mmu/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 12** | **Why Our C++ Code Got 7.5x Slower Hours Later (`malloc`, Arenas, Slab Pools & C++17 `std::pmr`)** | [`episodes/high_performance/12_memory_allocators_and_pmr/`](episodes/high_performance/12_memory_allocators_and_pmr/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 13** | **Is C++ Actually Faster Than Java? (When the JIT Wins, Why It Loses & What 'Fast' Means in Production)** | [`episodes/high_performance/13_cpp_vs_java_jit/`](episodes/high_performance/13_cpp_vs_java_jit/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 14** | **The Physics of Memory Safety: C++20 vs. Rust 1.91 vs. Java 21 (Spatial Bounds, AVX-512 & Temporal Lifetimes)** | [`episodes/high_performance/14_memory_safety_physics/`](episodes/high_performance/14_memory_safety_physics/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 15** | **C++ vs. Rust vs. Java Hash Maps — How Memory Layout Decides Everything** | [`episodes/high_performance/15_hash_maps_across_languages/`](episodes/high_performance/15_hash_maps_across_languages/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 16** | **Production C++ Hash Maps: Abseil vs. Folly F14 vs. Boost (And What Actually Breaks)** | [`episodes/high_performance/16_cpp_hash_maps_deep_dive/`](episodes/high_performance/16_cpp_hash_maps_deep_dive/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 17** | **Sequence Containers on Real Hardware: Arrays, Linked Lists & Ring Buffers (C++20, Rust 1.91 & Java 21)** | [`episodes/high_performance/17_sequence_containers_physics/`](episodes/high_performance/17_sequence_containers_physics/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 18** | **Engineering a Lock-Free Ring Buffer in Modern Java 25 — From First Principles to Bare Metal (FFM Magic Mirror & C++20 IPC)** | [`episodes/high_performance/18_java_ring_buffer_from_first_principles/`](episodes/high_performance/18_java_ring_buffer_from_first_principles/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 19** | **Concurrent Hash Maps on 16 Cores: Abseil, oneTBB, Boost, Folly, RCU & Java 25 LTS** | [`episodes/high_performance/19_concurrent_hash_maps/`](episodes/high_performance/19_concurrent_hash_maps/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 20** | **Ordered Maps, From the CPU Up: `std::map`, `flat_map`, Cache-Line B-Trees & Java 25 LTS** | [`episodes/high_performance/20_trees_and_ordered_maps/`](episodes/high_performance/20_trees_and_ordered_maps/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 21** | **Modular Software Without the Performance Tax: Borrowed Views, Columnar Batches & Error Boundaries (C++20 & Java 25 LTS)** | [`episodes/high_performance/21_clean_architecture_without_tax/`](episodes/high_performance/21_clean_architecture_without_tax/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 22** | **Strategy vs. State Machines: Open Plugins vs. Closed Domain Rules (`std::variant`, Java 25 `sealed interface` & 16-Core Payment Engine)** | [`episodes/high_performance/22_strategy_and_state_machines/`](episodes/high_performance/22_strategy_and_state_machines/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |

### 🧠 Track 2: AI & Deep Learning Systems (`episodes/ai/`)

| Episode | Title | Directory / Bazel Package | Companion Video |
| :--- | :--- | :--- | :--- |
| **Episode 01 (AI)** | **Deep Learning Foundations & Shortcut Learning Audits (Depth vs. Shallow & Grad-CAM)** | [`episodes/ai/01_deep_learning_foundations/`](episodes/ai/01_deep_learning_foundations/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |
| **Episode 02 (AI)** | **How AI Actually Learns: Feed-Forward, Backprop, Mini-Batch SGD & C++ Kernels** | [`episodes/ai/02_how_ai_learns/`](episodes/ai/02_how_ai_learns/) | [![Watch on YouTube](https://img.shields.io/badge/Watch-YouTube_Video-red?logo=youtube)](https://youtube.com/@HotPathEng) |

---

## 🚀 Module Overview: Single-Producer Multi-Consumer (SPMC) Broadcast Ring Buffer

Located under [`common/shared_memory/`](common/shared_memory/), this package provides a production-grade, zero-copy, lock-free SPMC broadcast ring buffer engineered for ultra-low-latency market data dissemination and high-throughput inter-process communication (IPC).

### Architectural Highlights

1. **The Virtual Memory "Magic Mirror" (`MAP_SHARED | MAP_FIXED`):**  
   Maps the underlying physical shared RAM page twice into two adjacent virtual memory ranges (`2 * capacity`). When a reader accesses a message that straddles the end of the buffer, the CPU Memory Management Unit (MMU) automatically wraps the virtual pointer back to the beginning in silicon hardware. This allows returning contiguous `absl::Span<const uint8_t>` views across buffer boundaries with **zero buffer-wrap branches** and **zero memcpy splitting**.

2. **Process Isolation via Dual POSIX Shared Memory Segments:**  
   - `_meta` segment: Mapped `PROT_READ | PROT_WRITE` for producer commit cursors and consumer heartbeat tracking.
   - `_data` segment: Mapped `PROT_READ` (Read-Only) in consumer processes, guaranteeing that rogue or crashing consumers cannot corrupt the ring buffer payload data.

3. **SeqLock Atomic Protocol & Hardware Memory Fences:**  
   Uses an atomic sequence lock with version bit-masking. Consumers detect concurrent producer overwrites via acquire loads on the sequence counter before and after reading, coupled with `std::atomic_thread_fence(std::memory_order_release)` on commits.

4. **MESI Cache-Line Hygiene (`alignas(64)`):**  
   Every consumer `ReaderSlot` is padded with an explicit 35-byte moat (`alignas(64)`) to ensure each consumer's heartbeat, PID, and cursor occupy a dedicated 64-byte hardware cache line, preventing False Sharing and Read For Ownership (RFO) bus storms between CPU cores.

5. **Hardware TSC Eviction (`__rdtsc()`):**  
   Producers monitor consumer heartbeats using invariant CPU cycle counters (`__rdtsc()`). Sluggish, deadlocked, or crashed consumers (e.g., timed out past 500ms) are safely evicted via atomic CAS on `generation_id`, preventing zombie consumers from stalling producer backpressure.

---

## 📐 Memory Architecture

### The Virtual Memory Magic Mirror
```text
Virtual Address Space (2 * Capacity):
┌──────────────────────────────────────┬──────────────────────────────────────┐
│       Primary Virtual Map            │         Mirror Virtual Map           │
│       [base .. base + Capacity)      │  [base + Capacity .. base + 2*Cap)   │
└──────────────────────────────────────┴──────────────────────────────────────┘
                   │                                      │
                   ▼                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                    Single Physical Shared RAM Block                         │
│                    [Physical Page 0 .. Physical Page N)                     │
└─────────────────────────────────────────────────────────────────────────────┘
```

### ReaderSlot Cache-Line Hygiene (64-Byte Moat)
```text
Bytes 0..28: Active Fields (29 Bytes)
┌───────┬───────────────┬──────────────────┬──────────┬─────────────────┐
│active │ cursor        │ heartbeat_ts     │ pid      │ generation_id   │
│(1B)   │ (8B)          │ (8B)             │ (4B)     │ (4B)            │
└───────┴───────────────┴──────────────────┴──────────┴─────────────────┘
Bytes 29..63: Cache Moat (35 Bytes Explicit Padding)
┌───────────────────────────────────────────────────────────────────────┐
│ char padding[35] — Explicit alignment to 64-byte boundary             │
└───────────────────────────────────────────────────────────────────────┘
Total: Exactly 64 Bytes (alignas(64)) — Zero false sharing across cores!
```

---

## 📊 Bare-Metal Hardware Telemetry

*Audited on AMD Ryzen 9 9950X (16 Cores, 32 Threads @ 5.7 GHz boost) running Linux 6.8 with GCC 13 `-O3 -march=native`:*

| Benchmark Variant | Message Size | Latency | Throughput | Kernel Syscalls | Branch Misses |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Magic Mirror Zero-Copy (Batch)** | 8,192 Bytes | 27.2 ns | **286.9 GiB/s** | **0** | **0.00%** |
| **Copy-Batch (Amortized)** | 8 Bytes | **6.1 ns** | 1.22 GiB/s | **0** | **0.00%** |
| **Single Zero-Copy** | 8 Bytes | 26.0 ns | 293.4 MiB/s | **0** | **0.00%** |
| **SeqLock Uncontended Read** | 64 Bytes | **0.18 ns** | **5.41 G ops/s** | **0** | **0.00%** |
| **SeqLock Contended Read (4T)**| 64 Bytes | **5.6 ns** | **707.3 M ops/s** | **0** | **0.00%** |
| **Traditional POSIX Pipe** | 8 Bytes | 1,240.0 ns | 6.2 MiB/s | 2 (read/write) | 4.8% |

---

## 🔒 Module Overview: Sequence Lock (`common/concurrency/seqlock.h`)

Located under [`common/concurrency/`](common/concurrency/), this header provides an industrial-strength **Sequence Lock (SeqLock)** for lock-free, zero-copy optimistic concurrency in Single-Producer Multi-Consumer (SPMC) systems.

### Key Architectural Characteristics:
* **The Odd/Even Counter:**
  * `Counter & 1 == 0` (EVEN): Data is 100% consistent and safe to read.
  * `Counter & 1 == 1` (ODD): Producer is actively modifying memory; readers pause via `_mm_pause()` and retry.
* **CPU Out-of-Order Memory Fencing:**
  * Uses `std::atomic_thread_fence(std::memory_order_acquire)` in `ReadRetry()` to prevent out-of-order CPUs from speculatively loading payload fields *before* checking the counter.
* **Hardware Cache-Line Isolation:**
  * Annotated with `alignas(64)` to ensure the atomic counter occupies a dedicated L1/L2 cache line, eliminating false sharing.

---

## 🛠️ Quick Start & Building with Bazel 9

### Prerequisites
- **Operating System:** Linux (Kernel 5.4+ recommended for POSIX shm, `futex`, and MMU/PMU support)
- **Compiler:** GCC 13+ or Clang 18+ with `-std=c++20` support
- **Build System:** [Bazel 9](https://bazel.build/) (`9.3.3` via [`.bazelversion`](.bazelversion)) or [Bazelisk](https://github.com/bazelbuild/bazelisk)
- **Java Toolchains:** Provisioned hermetically by Bazel (`remotejdk_21` by default for Episodes 13–17; `--config=java25` / `remotejdk_25` for Episodes 18–22)
- **Optional:** Rust `1.91+` (`rustc`) for Rust parity suites in Episodes 14, 15, and 17; Python 3 + PyTorch for Track 2 AI scripts

### 1. Clone the Repository
```bash
git clone https://github.com/ktgorekore/hotpathcplusplus.git
cd hotpathcplusplus
```

### 2. Build All Targets
```bash
bazel build //...
```

### 3. Run the Unit Test Suite
```bash
# Run all C++20 (GoogleTest) and Java (JUnit 5) unit tests across all episodes
bazel test //...

# Run Episodes 18–22 Java 25 LTS JUnit 5 suites under hermetic OpenJDK 25
bazel test --config=java25 \
  //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_test \
  //episodes/high_performance/19_concurrent_hash_maps:java_map_test \
  //episodes/high_performance/20_trees_and_ordered_maps:java_ordered_map_test \
  //episodes/high_performance/21_clean_architecture_without_tax:java_modular_telemetry_test \
  //episodes/high_performance/22_strategy_and_state_machines:java_payment_orchestrator_test

# Run a single module test specifically
bazel test //common/concurrency:seqlock_test
```

### 4. Run the Bare-Metal Microarchitecture Benchmarks
```bash
# Run SeqLock benchmark harness
bazel run -c opt //:seqlock_benchmark

# Run Broadcast Ring Buffer benchmark harness
bazel run -c opt //:benchmark

# Profile CPU hardware PMU counters with Linux perf
perf stat -e cycles,instructions,cache-misses,branch-misses \
    ./bazel-bin/common/shared_memory/broadcast_ring_buffer_benchmark
```

---

## 💻 C++20 Usage Example

### Producer (Writer Process)
```cpp
#include "common/shared_memory/broadcast_ring_buffer.h"

using cognitas::trading::BroadcastRingBuffer;

int main() {
  // Create 16MB ring buffer with virtual memory magic mirror
  auto ring_or = BroadcastRingBuffer::Create("/market_data_shm", 16 * 1024 * 1024);
  if (!ring_or.ok()) return 1;
  auto& ring = *ring_or;

  // Reserve space for payload (zero-copy buffer pointer)
  size_t payload_len = 256;
  auto buf_or = ring->Reserve(payload_len, /*msg_type=*/1);
  if (buf_or.ok()) {
    uint8_t* dest = *buf_or;
    // Direct write to shared memory...
    std::memcpy(dest, "HOT_PATH_TELEMETRY", 18);

    // Atomic release commit
    ring->Commit();
  }
  return 0;
}
```

### Consumer (Reader Process)
```cpp
#include "common/shared_memory/broadcast_ring_buffer.h"

using cognitas::trading::BroadcastReader;
using cognitas::trading::BroadcastRingBuffer;

int main() {
  // Attach as Read-Only consumer
  auto ring_or = BroadcastRingBuffer::Attach("/market_data_shm");
  if (!ring_or.ok()) return 1;
  auto& ring = *ring_or;

  BroadcastReader reader;
  ring->RegisterReader(reader);

  while (true) {
    // Zero-copy read spanning array boundary safely thanks to Magic Mirror!
    auto frame_or = ring->PollZeroCopy(reader);
    if (frame_or.ok()) {
      absl::Span<const uint8_t> payload = frame_or->payload;
      // Process payload directly from physical RAM without copying...
      (void)payload;
      ring->Advance(reader, frame_or->metadata.TotalFrameSize());
    }
  }

  ring->UnregisterReader(reader);
  return 0;
}
```

---

## ⚡ Module Overview: Wait-Free Concurrent RCU Hash Map & EBR Engine

Located under [`common/concurrency/`](common/concurrency/), this package provides an industrial-strength, wait-free read concurrent hash map using **Epoch-Based Reclamation (EBR)** and optimistic **Seqlocks**.

### Architectural Highlights

1. **100% Wait-Free Reads (`RcuHashMap::Get`):**  
   Readers execute zero atomic writes to shared memory (`ZERO lock cmpxchg`, `ZERO lock xadd`). All CPU cores keep container memory lines in the **Shared (S)** cache state, completely eliminating cross-core cache line bouncing and MESI invalidation storms.

2. **Zero-Dependency Epoch-Based Reclamation (`EpochBasedReclamation`):**  
   Tracks reader quiescence through thread-local epoch registration. Retired nodes are deferred in epoch batches and reclaimed only after older epochs have quiesced, guaranteeing memory safety without atomic reference counting.

3. **Optimistic Seqlock Value Protection:**  
   Node values are guarded by a 32-bit sequence counter. Reads perform an optimistic validation loop using `_mm_pause()` if a write is actively committing, ensuring atomic value snapshot isolation without blocking.

4. **Copy-On-Write (COW) Mutation:**  
   Writers take an internal mutex to serialize structural updates, splice replacement nodes into bucket chains with `std::memory_order_release`, and retire obsolete nodes through EBR. Writers never block readers!

### 📊 Multi-Threaded Benchmark Results (16 Reader Threads)

```text
Benchmark                                    Latency      Throughput
--------------------------------------------------------------------
BM_AbslFlatHashMap_SharedMutex/16          553.0 ns    28.9M ops/sec
BM_StdUnorderedMap_SharedMutex/16          440.0 ns    36.3M ops/sec
BM_RcuHashMap_WaitFree_Reads/16             19.2 ns   831.6M ops/sec 🚀 (28.7x SPEEDUP!)
```

### Usage Example

```cpp
#include "common/concurrency/rcu_hash_map.h"

using cognitas::trading::EpochBasedReclamation;
using cognitas::trading::RcuHashMap;

int main() {
  RcuHashMap<std::string, int> map(1024);

  // Writers insert/update
  map.Put("AAPL", 225);
  map.Put("NVDA", 120);

  // Thread participation in EBR
  EpochBasedReclamation::RegisterThread();

  // 100% Wait-free read lookup
  auto price = map.Get("AAPL");
  if (price.has_value()) {
    // Process price...
  }

  EpochBasedReclamation::UnregisterThread();
  return 0;
}
```

---

## 🔬 Module Overview: Empirical Microbenchmarking & Silicon Measurement Suite

Located under [`common/measurement/`](common/measurement/), this package provides an industrial-grade benchmarking harness designed to prevent the 4 classic microarchitectural measurement traps in high-frequency and low-latency C++20 systems.

### The 4 Microbenchmarking Pitfalls

1. **The Compiler Trap (Dead Code Elimination under ISO "as-if" rule):**  
   Optimizing compilers (`-O3`) detect unobserved loop results and evaporate multi-stage computations down to `0.00 ns` (`xor eax, eax; ret`).  
   - **Remedy:** `ForceOptimizationBarrier(val)` and `benchmark::DoNotOptimize(val)` establish an inline assembly constraint barrier, forcing values to materialize in registers/memory without adding synthetic instruction overhead.

2. **The CPU Trap (Branch Predictor Omniscience & Zero Entropy):**  
   Modern TAGE and Branch Target Buffer (BTB) predictors memorize repetitive test data patterns, exhibiting >99% prediction accuracy that evaporates in production.  
   - **Remedy:** `DatasetGenerator::GenerateUniformRandom` generates high-entropy inputs to measure realistic pipeline stall penalties (15–20 cycles per misprediction).

3. **The Memory Trap (Cache Residency Illusion & Hardware Prefetchers):**  
   Testing small buffers repeatedly measures L1/L2 cache latency (~1–3 ns) rather than cold DRAM access latency (~65–85 ns). Hardware stream prefetchers mask memory latency on sequential arrays.  
   - **Remedy:** `DatasetGenerator::GeneratePointerChaseRing` constructs pseudo-random Hamiltonian cycles that defeat stride prefetchers across L1 (16 KiB), L2 (256 KiB), L3 (8 MiB), and DRAM (64 MiB). `FlushCacheRange` leverages `_mm_clflush` + `_mm_mfence` to force cache evictions.

4. **The Setup & Timer Overhead Trap:**  
   Allocating dynamic buffers inside the hot measurement loop measures OS page faults, `mmap` kernel locks, and heap allocation rather than algorithm latency.  
   - **Remedy:** Pre-warming buffers outside the timed scope, and using hardware cycle counters (`ReadTscSerialized` / `__rdtscp`) for sub-nanosecond timestamping.

### 📊 Empirical Silicon Measurement Results

*Measured on 32-core x86-64 Linux Host with GCC 13.3 (`-O3 -march=native`):*

```text
---------------------------------------------------------------------------
Benchmark                                 Time             CPU   Iterations
---------------------------------------------------------------------------
BM_DeadCode_Eliminated                0.000 ns        0.000 ns   1000000000000  <-- Evaporated!
BM_DeadCode_DoNotOptimize              67.7 ns         67.7 ns     10026811     <-- Real compute
BM_DeadCode_ForceBarrier               67.0 ns         67.0 ns     10350584     <-- Hardware materialized
BM_Branch_BranchlessCmov               4459 ns         4459 ns       160997     <-- Immune to entropy (3.67G items/s)
BM_Cache_L1Resident                    0.93 ns/hop     0.93 ns      7527093     <-- L1 Data Cache
BM_Cache_L2Resident                    2.47 ns/hop     2.47 ns      2853544     <-- L2 Unified Cache
BM_Cache_L3Resident                    10.5 ns/hop     10.5 ns       671279     <-- L3 Shared Cache
BM_Cache_DRAM                          85.2 ns/hop     85.2 ns        81415     <-- DRAM Wall (91x L1 latency!)
BM_TimerOverhead_StdChrono             17.0 ns         17.0 ns     41614245
BM_TimerOverhead_RDTSCP                13.1 ns         13.1 ns     52924453
BM_Trap_SetupAllocationPollution        121 ns          121 ns      5754914     <-- 4x slower from heap in loop
BM_Trap_SetupPreAllocated              30.8 ns         30.8 ns     23280655     <-- Pure compute
```

### 🏆 Episode 05 Community Measurement Challenge (3 Hidden Traps)

Featured in [Episode 05](https://youtube.com/@HotPathEng), [`common/measurement/challenge.cc`](common/measurement/challenge.cc) presents three subtle, real-world microbenchmarking traps designed to audit your intuition against optimizing compilers and bare-metal CPU silicon:

1. **Trap 1: The Invisible Workload (Dead Code Elimination):**  
   The accumulator `sum` is never escaped outside the benchmark loop. At `-O3`, the compiler evaporates the entire 500-iteration loop under the ISO "as-if" rule into `0.00 ns` (`xor eax, eax; ret`).  
   - **Fix:** Prevent dead code elimination with `benchmark::DoNotOptimize(sum)`.

2. **Trap 2: Measuring the Allocator (Setup Overhead):**  
   Allocating and deallocating `std::vector<int64_t>(1024)` *inside* the benchmark loop pollutes timing with heap allocation, `malloc` thread lock contention, and OS page faults, dominating pure compute latency by ~4x.  
   - **Fix:** Pre-allocate and populate the vector outside the timed benchmark loop.

3. **Trap 3: The All-Knowing CPU (Predictor Omniscience / Zero Entropy):**  
   Evaluating a conditional branch against a repeating pattern (`[1, -1, 1, -1]`) allows the hardware branch predictor (TAGE/BTB) to learn the history pattern and achieve ~0% mispredictions, hiding the catastrophic 15–20 cycle pipeline flush penalty.  
   - **Fix:** Inject uniform pseudo-random entropy via `DatasetGenerator::GenerateUniformRandom`.

### Running Tests & Benchmarks

```bash
# Run unit tests
bazel test //common/measurement/...

# Run optimized microbenchmarks
bazel run -c opt //common/measurement:measurement_benchmark

# Run Episode 05 Community Measurement Challenge (all 3 traps)
bazel run -c opt //:challenge

# Filter specific challenge traps:
bazel-bin/common/measurement/challenge --benchmark_filter="BM_Challenge_Trap1.*"
bazel-bin/common/measurement/challenge --benchmark_filter="BM_Challenge_Trap2.*"
bazel-bin/common/measurement/challenge --benchmark_filter="BM_Challenge_Trap3.*"
```

---

## 🏎️ Module Overview: Dynamic Dispatch & Data-Oriented Design (`common/dispatch/`)

Located under [`common/dispatch/`](common/dispatch/), this package provides production-grade dynamic dispatch comparisons and market order matching engines contrasting classical Object-Oriented polymorphism against modern C++17/C++20 Data-Oriented Design (`std::variant` & `std::visit`).

### The Silicon Cost of Classical OOP Abstraction

1. **The Double-Pointer Dereference Penalty:**  
   Classical virtual dispatch requires dereferencing an object instance pointer to locate its 8-byte `vptr`, then dereferencing the `vtable` to obtain the target function pointer before issuing `call *%rax`. In a polymorphic vector of `std::unique_ptr<BaseOrder>`, every single call forces two dependent memory loads before instruction execution can even begin.

2. **Cache-Line Fragmentation:**  
   Heap-allocated polymorphic objects scatter memory allocations randomly across DRAM pages. When iterating through a vector of 100,000 pointers, the CPU hardware stream prefetcher cannot anticipate pointer destinations, resulting in massive L1 data cache line misses and TLB churn.

3. **Indirect Branch Target Buffer (BTB) Mispredictions:**  
   While standard `if` statements are direct branches with two static targets, virtual function calls compile to indirect jumps (`call *%rax`). If the order stream contains interleaved types (`BuyLimit`, `SellMarket`, `Cancel`), the CPU branch target buffer cannot predict the destination, suffering 15–20 cycle pipeline flushes per misprediction.

### Data-Oriented Design (DOD) with `std::variant`

- **Contiguous Cache Packing:** All order variants (`OrderVariant`) are stored inline in flat arrays. Contiguous layout ensures sequential cache line prefetching (64 bytes per line transfers 2 complete 32-byte variants into L1 cache per bus transaction).
- **Zero Heap Chasing:** Zero individual heap allocations; no pointer chasing across the heap.
- **Predictable Jump Tables:** Compilers generate dense switch/jump tables for `std::visit`, allowing the branch predictor to achieve near-100% accuracy when data streams are sorted or clustered.

### 📊 Bare-Metal Microarchitecture Benchmarks (100,000 Batch)

*Audited on AMD Zen 5 (32 vCPUs @ 4.8 GHz boost, 48 KiB L1D, 1 MiB L2, 32 MiB L3) running Linux 6.8 with GCC 13.3 `-O3 -march=native`:*

| Benchmark Variant | Latency (ns/batch) | Throughput (Items/s) | Bandwidth (GiB/s) | Speedup Factor |
| :--- | :--- | :--- | :--- | :--- |
| **OOP Virtual Dispatch (Randomized)** | 588,198 ns | 170.0M items/s | 1.27 GiB/s | 1.0x (Baseline) |
| **OOP Virtual Dispatch (Sorted by Type)** | 269,731 ns | 370.8M items/s | 2.76 GiB/s | 2.18x |
| **Data-Oriented `std::variant` (Randomized)**| 446,413 ns | 224.0M items/s | 6.68 GiB/s | 1.32x |
| **Data-Oriented `std::variant` (Sorted)** | **72,823 ns** | **1,373.2M items/s** | **40.93 GiB/s** | **8.08x 🚀** |
| **Financial Feed OOP (Randomized)** | 630,866 ns | 158.5M items/s | 1.18 GiB/s | 1.0x |
| **Financial Feed `std::variant`** | **365,758 ns** | **273.4M items/s** | **10.19 GiB/s** | **1.72x** |

### 🏆 Episode 06 Community Challenge: The Accidental Copy Trap

Featured in [Episode 06](https://youtube.com/@HotPathEng), [`common/dispatch/challenge.cc`](common/dispatch/challenge.cc) presents a subtle, high-impact performance bug frequently introduced when refactoring from OOP to `std::variant`:

- **The Trap:** Writing `[](auto item) { return item.Process(); }` inside `std::visit` forces an accidental pass-by-value copy of the entire 40+ byte variant payload onto the stack on every iteration.
- **The Silicon Fix:** Change the visitor lambda parameter signature to `[](const auto& item)` to pass variant elements directly by reference, eliminating all stack copies and memory bandwidth waste.

### Running Tests & Benchmarks

```bash
# Run unit tests
bazel test //common/dispatch/...

# Run dynamic dispatch benchmarks (direct & episode alias)
bazel run -c opt //common/dispatch:dispatch_benchmark
bazel run -c opt //episodes/high_performance/06_cost_of_abstraction:benchmark

# Run Episode 06 Community Challenge
bazel run -c opt //common/dispatch:challenge
bazel run -c opt //episodes/high_performance/06_cost_of_abstraction:challenge
```

---

## ⚡ Episode 07: Out-of-Order Execution & The Superscalar Pipeline

Located under [`common/execution/`](common/execution/) and [`episodes/high_performance/07_out_of_order_execution/`](episodes/high_performance/07_out_of_order_execution/), this module demonstrates how modern superscalar processors execute C++ instructions out of order and how software dependency chains dictate real silicon throughput.

### Microarchitectural Fundamentals

1. **Frontend vs. Backend Separation:**
   - **Frontend:** Instruction fetch (L1-I Cache), pre-decoding, branch prediction, and decoding complex x86 instructions into simpler RISC-like micro-operations ($\mu$ops).
   - **Backend:** Execution engine containing reservation stations, load/store queues, and parallel execution ports (ALUs, FPUs, AGUs).
   - **Frontend Stalls (`stalled-cycles-frontend`):** When code is branchy or code size causes instruction cache misses, the frontend stops emitting $\mu$ops, starving multi-gigahertz execution units.

2. **Register Renaming (Eliminating False WAW & WAR Dependencies):**
   - Architectural registers (e.g., the 16 general-purpose registers in x86-64) create artificial bottlenecks when reused.
   - The **Register Alias Table (RAT)** dynamically maps architectural registers to a much larger hidden pool of hardware registers in the **Physical Register File (PRF)** (e.g., 448 entries on AMD Zen 5, 512 entries on Intel Golden Cove).
   - This completely eliminates Write-After-Write (WAW) and Write-After-Read (WAR) hazards, enabling massive Instruction-Level Parallelism.

3. **The Reorder Buffer (ROB) & In-Order Retirement:**
   - Instructions execute out of order across execution ports as soon as operands are ready.
   - Results are temporarily buffered in the **Reorder Buffer (ROB)**.
   - Instructions only commit/retire to architectural state in strict program order, guaranteeing precise exceptions and clean branch misprediction recovery.

4. **Loop-Carried True Dependencies (RAW):**
   - Naive accumulations like `acc = (acc * 33) ^ data[i]` or floating point `sum += array[i]` create Read-After-Write (RAW) dependency chains.
   - The CPU physically cannot start iteration $i+1$ until iteration $i$ completes its retirement, collapsing superscalar execution width down to 1 (IPC $\approx$ 1.0).
   - **The Multi-Accumulator Fix:** Splitting accumulation into 4 or 8 independent variables (`acc0..acc3`) exposes independent instruction streams, allowing the out-of-order scheduler to flood all execution ports simultaneously (IPC $\ge$ 3.8).

### 📊 Bare-Metal Benchmarks (AMD Ryzen 9 9950X Zen 5, 65,536 Batch)

*Audited on AMD Zen 5 (32 vCPUs @ 5.1 GHz boost, 48 KiB L1D, 32 KiB L1I, 1 MiB L2, 32 MiB L3) with GCC 13.3 `-O3 -march=native`:*

| Benchmark Variant | Latency (ns) | Throughput (Items/s) | IPC Efficiency | Speedup Factor |
| :--- | :--- | :--- | :--- | :--- |
| **BM_DependentChain (Hash Recurrence)** | 36,353 ns | 1.80 G items/s | 1.01 IPC (Serialized) | 1.0x (Baseline) |
| **BM_IndependentSum4Way (4-Way Multi-Acc)** | **3,250 ns** | **20.16 G items/s** | **3.85 IPC (Superscalar)** | **11.19x 🚀** |
| **BM_IndependentSum8Way (8-Way Multi-Acc)** | **3,325 ns** | **19.71 G items/s** | **3.78 IPC** | **10.93x 🚀** |
| **BM_DependentFloatSum (IEEE 754 Serial)** | 24,093 ns | 2.72 G items/s | 1.02 IPC (Unreordered) | 1.0x (Baseline) |
| **BM_IndependentFloatSum4Way (4-Way Float)** | **6,116 ns** | **10.71 G items/s** | **3.65 IPC** | **3.94x 🚀** |

### 🏆 Episode 07 Community Challenge: Lookahead Recurrence Filter

[`common/execution/challenge.cc`](common/execution/challenge.cc) challenges engineers to optimize a 1st-order autoregressive IIR filter ($y[i] = x[i] + \alpha \cdot y[i-1]$). By applying a 4-step lookahead algebraic expansion, sub-terms are computed in parallel across ALUs, slashing runtime by **1.90x** while maintaining exact numerical precision.

### Running Episode 07 Tests & Benchmarks

```bash
# Run execution unit tests
bazel test //common/execution:execution_pipeline_test

# Run benchmarks (direct & episode alias)
bazel run -c opt //common/execution:execution_benchmark
bazel run -c opt //episodes/high_performance/07_out_of_order_execution:benchmark

# Run Episode 07 Community Challenge
bazel run -c opt //common/execution:challenge
bazel run -c opt //episodes/high_performance/07_out_of_order_execution:challenge
```

---

## 🧠 Episode 08: Store Buffers, Hardware Reordering & C++20 Atomics

Located under [`common/store_buffer/`](common/store_buffer/) and [`episodes/high_performance/08_store_buffers_and_reordering/`](episodes/high_performance/08_store_buffers_and_reordering/), this module demonstrates how hardware Store Buffers and MESI cache coherency cause observable Store-Load reordering on real x86-64 silicon—and how C++20 `std::atomic` memory orderings (`relaxed`, `acquire`/`release`, and `seq_cst`) map to native CPU instructions.

### Microarchitectural Fundamentals

1. **The Hardware Store Buffer (Private FIFO Outbox):**
   - Writing directly to L1D/L3 cache requires acquiring Exclusive/Modified ownership of the 64-byte cache line via the MESI coherency protocol (~12–40+ ns across cores).
   - To avoid stalling the execution pipeline, each CPU core writes into its private **Store Buffer** in ~1 cycle and immediately moves on to subsequent instructions.
2. **Store Forwarding vs. Store-Load Reordering:**
   - A core snoops its own Store Buffer before querying L1D (**Store Forwarding**), preserving the single-threaded illusion.
   - However, a core *cannot* see another core's Store Buffer. In Dekker's 4-line litmus test (`x = 1; r1 = y` on Core 0 and `y = 1; r2 = x` on Core 1), both loads bypass the buffered stores, reading `r1 == 0 && r2 == 0` from L1D before the Store Buffers drain!
3. **x86-64 Total Store Order (TSO) vs. Weakly Ordered ARM64:**
   - Under x86-64 TSO, hardware naturally preserves `Load->Load`, `Load->Store`, and `Store->Store` ordering, making `std::memory_order_acquire` and `std::memory_order_release` compile to plain `mov` instructions with **zero hardware fence overhead**.
   - Only `std::memory_order_seq_cst` stores emit a locked `xchg` (or `mfence`), stalling the core until its entire Store Buffer drains to L1D.

### 📊 Bare-Metal Benchmarks (AMD Ryzen 9 9950X Zen 5, 4,096 Ops/Batch)

*Audited on AMD Ryzen 9 9950X 16-Core / 32-Thread (Zen 5 @ 5.1 GHz, 48 KiB L1D, 1 MiB L2, 64 MiB L3) with GCC 13.3 `-O3 -std=c++20 -march=native`:*

| Benchmark Variant | Batch Latency | Per-Op / Per-Msg | Throughput | Speedup vs `seq_cst` |
| :--- | :--- | :--- | :--- | :--- |
| **`BM_StoreLoad_Relaxed`** | 812 ns | 0.20 ns/op | 5.04 G ops/s | **18.59x 🚀** |
| **`BM_StoreLoad_AcquireRelease`** | **834 ns** | **0.20 ns/op** | **4.91 G ops/s** | **18.10x 🚀** |
| **`BM_StoreLoad_SeqCst` (`xchg` drain)** | 15,094 ns | 3.69 ns/op | 271.39 M ops/s | 1.0x (Baseline) |
| **`BM_SpscQueue_AcquireRelease`** | **3,717 ns** | **0.91 ns/msg** | **1.10 G msgs/s** | **8.82x 🚀** |
| **`BM_SpscQueue_SeqCst`** | 32,802 ns | 8.01 ns/msg | 124.89 M msgs/s | 1.0x (Baseline) |
| **`BM_AtomicRMW_FetchAdd` (1T / 2T / 4T)** | 15.1 / 45.1 / 86.4 µs | 3.69 / 11.01 / 21.11 ns/op | 270.9 / 90.8 / 47.4 M/s | `lock xadd` MESI Scaling |

### 🏆 Episode 08 Community Challenge: Dekker Litmus & 2-Core SPSC Handoff

[`common/store_buffer/challenge.cc`](common/store_buffer/challenge.cc) runs two live multi-threaded hardware experiments:
- **Part 1 (Dekker 4-Line Store-Load Litmus Test, 200,000 trials):** Observes **755 / 200,000** impossible `r1 == 0 && r2 == 0` outcomes under `memory_order_relaxed` on Zen 5 silicon, and **0 / 200,000** under `memory_order_seq_cst`.
- **Part 2 (2-Core SPSC Ring Buffer Handoff, 2,000,000 messages):** Replacing `seq_cst` (`61.93 ms`, `32.30 M msgs/s`) with `acquire`/`release` (`14.02 ms`, `142.61 M msgs/s`) delivers a **4.42x cross-core speedup** with verified checksum integrity (`0xac387236efc80`).

### Running Episode 08 Tests & Benchmarks

```bash
# Run store_buffer unit tests
bazel test //common/store_buffer:store_buffer_test

# Run benchmarks (direct & episode alias)
bazel run -c opt //common/store_buffer:store_buffer_benchmark
bazel run -c opt //episodes/high_performance/08_store_buffers_and_reordering:benchmark

# Run Episode 08 Community Challenge
bazel run -c opt //common/store_buffer:challenge
bazel run -c opt //episodes/high_performance/08_store_buffers_and_reordering:challenge
```

---

## 🔄 Episode 09: Scaling Lock-Free C++ Across 16 Cores (MESI Coherency, RFO Traffic & Production Patterns)

Located under [`common/mesi_coherency/`](common/mesi_coherency/) and [`episodes/high_performance/09_mesi_and_atomics/`](episodes/high_performance/09_mesi_and_atomics/), this module anchors multi-core cache coherency inside a realistic **`HttpRouter::handle_request`** service on **AMD Ryzen 9 9950X** (`16` cores / dual `CCD`) to show why "lock-free" atomics collapse under contention and how Envoy, Linux, and `tcmalloc` fix them:

### Microarchitectural Fundamentals & Production Patterns

1. **MESI / MOESI Coherency, Topology & Request For Ownership (RFO):**
   - **Shared (`S`) Read Scaling:** Up to 16 cores simultaneously read a 64-byte line at L1D speed (**`0.20–0.24 ns/load`**, **`69.25 G loads/s`** aggregate) with **zero interconnect RFO traffic**.
   - **CCD Topology (`Intra-CCD` vs. `Cross-CCD`):** 2-core `fetch_add` ping-pong runs at **`11.32 ns/RMW`** inside CCD 0 (shared 32 MiB L3) vs. **`15.50 ns/RMW`** (`1.37x` slower) across the Infinity Fabric (GMI3) between CCD 0 and CCD 1.
2. **Global Telemetry Counters & Trace IDs (`fetch_add(1, relaxed)`):**
   - Even `std::memory_order_relaxed` emits `lock xadd` on x86-64, collapsing from **`3.67 ns/op`** (1T) to **`114.81 ns/op`** (16T, `0.013 IPC`, `52.4%` cache misses).
   - **Production Fix 1A (`ShardedCounter<64>`):** `alignas(64)` per-core sharded counters hit **`3.85 ns/op` (`4.16 G ops/s` — `28.4x` faster)**.
   - **Production Fix 1B (`BatchedIdGenerator<64>`):** Leasing 64 IDs per `fetch_add(64)` hits **`4.79 ns/op` (`3.34 G ops/s` — `22.8x` faster)**.
3. **Contended Buffer Pool (`compare_exchange_weak`) & `ThreadMagazine<32>`:**
   - On x86-64, even a *failed* `lock cmpxchg` demands `Modified (M)` ownership before comparing, stalling 16 cores at **`3,529 ns`** (`4.53 M ops/s`). `_mm_pause()` + relaxed `Shared (S)` read backoff improves this to **`1,914 ns`** (`1.84x`), while a `tcmalloc`-style **`ThreadMagazine<32>`** leaps to **`81.8 ns/op` per-thread / `4.76 ns/op` aggregate (`195.59 M ops/s` — `43.1x` faster)**.
4. **Zero-Copy `#pragma pack(1)` Wire Header Split Lock (`std::atomic_ref` at Byte Offset `60`):**
   - Straddling two 64-byte cache lines (`Bytes 60..63` and `64..67`) triggers a global interconnect **Bus Lock** (**`864.79 ns/op`** vs. `3.70–3.71 ns/op` aligned — **`215x` slower!**), caught at compile time via `static_assert(offsetof(WireHeader, seq_num) % std::atomic_ref<uint64_t>::required_alignment == 0)`.

### Running Episode 09 Tests & Benchmarks

```bash
# Run mesi_coherency unit tests
bazel test //common/mesi_coherency:mesi_coherency_test

# Run benchmarks (direct & episode alias)
bazel run -c opt //common/mesi_coherency:mesi_coherency_benchmark
bazel run -c opt //episodes/high_performance/09_mesi_and_atomics:benchmark

# Run Episode 09 3-Part Production Retrofit Challenge
bazel run -c opt //common/mesi_coherency:challenge
bazel run -c opt //episodes/high_performance/09_mesi_and_atomics:challenge
```

---

## 🔐 Episode 10: Locks Under the Hood — Why `std::shared_mutex` Is Slower Than `std::mutex`, Seqlocks, `futex` & 64-Shard Maps

Located under [`common/locks_under_the_hood/`](common/locks_under_the_hood/) and [`episodes/high_performance/10_locks_under_the_hood/`](episodes/high_performance/10_locks_under_the_hood/) ([Live Godbolt Assembly](https://godbolt.org/z/vxdcdefxd)), this module traces what C++20 synchronization primitives actually compile to on **AMD Ryzen 9 9950X** (`16` cores / `32` threads):

### Microarchitectural & OS Kernel Fundamentals

1. **Workload A (`99%` Read / `1%` Write Routing Cache @ 16T — `std::shared_mutex` vs. `SeqlockRouteCache`):**
   - `std::shared_mutex::lock_shared()` performs atomic RMW updates to a shared reader count on every read, triggering cross-core MESI RFO contention (**`973 ns` / `15.43 M ops/s`**) — **slower than exclusive `std::mutex`** (**`601 ns` / `26.37 M ops/s`**, `1.62x` faster).
   - A tear-free Linux-kernel-style **`SeqlockRouteCache`** executes zero reader atomic writes and keeps the cache line in MESI **`Shared (S)`**, reaching **`24.4 ns` (`1.55 ns/op` agg / `645.60 M ops/s` — `39.9x` faster)**.
2. **Uncontended Ring 3 Fast Path vs. `SYS_futex` (`1` Thread):**
   - Uncontended `std::mutex` (**`9.73 ns`**), `RawFutexMutex` (**`8.46 ns`**), and C++20 `std::atomic::wait` (`Cpp20AtomicWaitLock`, **`8.45 ns`**) execute a single Ring 3 `lock cmpxchg` (`0 -> 1 -> 0`) with **zero syscalls** — **`4.8x` faster** than an empty `48.80 ns` `SYS_futex` syscall.
3. **Workload B (`16T` Contention, `32T` Oversubscription & `ShardedHashMap<64>`):**
   - A 3-line `NaiveTASLock` (`lock xchg`) stalls 16 cores at **`3,231 ns` (`5.19 M ops/s`, `0.017 IPC`, `76.5%` cache misses)** — **`2.99x` slower** than `std::mutex` (**`982 ns` / `15.51 M ops/s`**). Adding `_mm_pause()` in `TTASPauseLock` cuts retired spin instructions **`20x`** (`4.12B` $\rightarrow$ `201M`), while `AdaptiveFutexMutex` (`915 ns` @ 16T) and `std::mutex` (`1,901 ns` @ 32T) survive 32-thread oversubscription **`3.9x–4.1x` faster** than pure spinlocks (`5,651–7,592 ns`).
   - Partitioning contention across `alignas(64)` buckets in **`ShardedHashMap<64>`** delivers **`250 ns` (`63.99 M ops/s`)** at 16T (**`12.9x` faster** than Naive TAS / `4.1x` over `std::mutex`) and **`528 ns` (`57.31 M ops/s`)** at 32T (**`14.4x` faster** than Naive TAS).

### Running Episode 10 Tests & Benchmarks

```bash
# Run locks_under_the_hood unit tests
bazel test //common/locks_under_the_hood:locks_under_the_hood_test

# Run benchmarks (direct & episode alias)
bazel run -c opt //common/locks_under_the_hood:locks_under_the_hood_benchmark
bazel run -c opt //episodes/high_performance/10_locks_under_the_hood:benchmark

# Run Episode 10 3-Part Lock & Sharding Challenge
bazel run -c opt //common/locks_under_the_hood:challenge
bazel run -c opt //episodes/high_performance/10_locks_under_the_hood:challenge
```

---

## 🗺️ Episode 11: Every Pointer Is a Lie (Syscalls, Demand Paging `#PF` Traps & the Hardware MMU)

Located under [`common/syscalls_traps_and_mmu/`](common/syscalls_traps_and_mmu/) and [`episodes/high_performance/11_syscalls_traps_and_mmu/`](episodes/high_performance/11_syscalls_traps_and_mmu/), this module crosses the silicon border from Ring 3 userspace into Ring 0 kernel mode on AMD Zen 5 (`AMD Ryzen 9 9950X`), demonstrating:
1. **Ring 3 `vDSO` & `%fs` TLS vs. Ring 0 Syscalls:** How `clock_gettime(CLOCK_MONOTONIC)` reads kernel time in **`16.3 ns`** (`0` syscalls via `[vvar]` Seqlock + `rdtsc`, **3.61x faster** than `58.8 ns` `syscall(SYS_clock_gettime)`), how caching `SYS_gettid` (`37.6 ns`) in a `thread_local` variable (`mov eax, fs:[offset]`) executes in **`0.19 ns`** (**196x faster**), and why interleaving a single syscall with a `48 KiB` L1D working set imposes an **`80.8 ns` effective latency tax** (**2.15x worse** than tight-loop microbenchmarks).
2. **Optimistic Demand Paging, Interrupt Vector 14 (`#PF`) & `MAP_POPULATE` Pools:** Why `mmap(2 MiB)` returns a virtual `vm_area_struct` IOU in **`0.72 µs` (`0.85 µs` w/ `munmap`)** with `0` bytes of physical RAM wired, while the first write pass across `512` $\times$ `4 KiB` pages fires **`512` hardware `#PF` traps** (`do_anonymous_page()` + `clear_page_erms` `rep stosb`), stalling the thread for **`198.4 µs` (`387.5 ns/page`)**—and why `std::vector<uint8_t>(2 MiB)` hits `glibc`'s `128 KiB` `M_MMAP_THRESHOLD` and calls `munmap()` on every scope exit (`278.5 µs/call` and `513` minor faults/call vs `316 ns` and `0` faults at `64 KiB`), whereas reusing a vector via `.clear()` drops latency to **`18.1 µs` (`15.4x` faster, `0` faults)** and a `MAP_POPULATE` + `mlock` pool completes all `512` page writes in **`3.27 µs` (`6.39 ns/page` — `60.6x` faster)**.
3. **4-Level Radix Page Walks, L2 `dTLB` Thrashing & `2 MiB` HugePages (`MADV_HUGEPAGE`):** Why Zen 5's `3,072`-entry L2 `dTLB` only covers **`12 MiB`** at `4 KiB` page granularity—causing a `32 MiB` L3-resident table to suffer a **`50.9%` `dTLB` miss rate** (`7.67–9.09 ns` $\rightarrow$ **`7.02–7.05 ns`**, **`-99.85%` `dTLB` misses** with `2 MiB` HugePages) and a `512 MiB` order book (`131,072` pages) to suffer a **`93.4%` `dTLB` miss rate** (`13,866,978` misses), which `madvise(..., MADV_HUGEPAGE)` (`256` HugePages) slashes to **`28,560` misses (`-99.79%`)**, accelerating random lookups from **`15.2–16.2 ns` (`24.9 ns` cold-pass) to `8.66–9.79 ns` (`13.6 ns` cold-pass — `1.55x`–`1.87x` faster)**.

### Running Episode 11 Tests & Benchmarks

```bash
# Run syscalls_traps_and_mmu unit tests
bazel test -c opt //common/syscalls_traps_and_mmu:syscalls_traps_and_mmu_test

# Run benchmarks (direct & episode alias)
bazel run -c opt //common/syscalls_traps_and_mmu:syscalls_traps_and_mmu_benchmark
bazel run -c opt //episodes/high_performance/11_syscalls_traps_and_mmu:benchmark

# Run Episode 11 Community Challenge
bazel run -c opt //common/syscalls_traps_and_mmu:challenge
bazel run -c opt //episodes/high_performance/11_syscalls_traps_and_mmu:challenge
```

---

## 🧱 Episode 12: Why Our C++ Code Got 7.5x Slower Hours Later (Arenas, Slab Pools & C++17 `std::pmr`)

Located under [`common/memory_allocators/`](common/memory_allocators/) and [`episodes/high_performance/12_memory_allocators_and_pmr/`](episodes/high_performance/12_memory_allocators_and_pmr/), this suite benchmarks **`glibc 2.39` (`ptmalloc2`)**, **`jemalloc 5.3.0`**, custom C++20 **`BumpArena`**, zero-header intrusive **`FixedSlabPool`**, **`ThreadMagazinePool<32>`**, and C++17 **`std::pmr`** on a 16-core **AMD Ryzen 9 8945HX** (`Linux 7.0`, `GCC 13.3` & `Clang 18.1`) with two-pass unmultiplexed `perf stat` counters ([Live Godbolt Assembly](https://godbolt.org/z/7hTYGsWjb)):

1. **Battle 1 — `glibc` `16B` Chunk Headers, `7`-Slot `tcache` Spillover & Cross-Thread Magazines:**
   - Single `32B` `OrderNode` alloc/free: `new`/`delete` = **`8.02 ns`** vs. `FixedSlabPool` (`0B` header `union Slot`) = **`1.39 ns` (`5.77x`)** vs. `BumpArena` (`4` inline instructions) = **`0.739 ns` (`10.85x`)**. Burst of `1,024` objects: `10,240 ns` (`new`/`delete`) vs. **`738 ns` (`BumpArena + O(1) Reset` — `13.88x` faster!)**.
   - On `4P/4C` cross-thread handoffs over lock-free SPSC rings, `ThreadMagazinePool<32>` boosts Google Benchmark throughput by **`1.49x`** (`5.87 ms` $\rightarrow$ `3.95 ms`; **`91.1M ops/s`** vs. `70.3M/s` `glibc` & `47.2M/s` `jemalloc`).
2. **Battle 2 — The Fresh Heap Illusion vs. Production "Heap Aging" (`65,536` `OrderNode`s):**
   - A fresh startup scan runs in **`58.2 µs` (`0.88–0.91 ns/node`)** (`48B` sequential `glibc` stride, `98.8%` same `4 KiB` page, `1.62` IPC). After mixed-size market churn, scanning the *exact same* list collapses **`7.5x` slower** to **`433.7 µs` (`6.57–6.89 ns/node`)** (`405.4 µs` under `jemalloc`), with a `1.12 MiB` average pointer jump, **`95.23M` cache misses (`10.7x`)**, **`2.93M` `dTLB` misses (`16.0x`)**, and `0.29` IPC.
   - Compacted `BumpArena` (`32B` stride) and chained `std::pmr` restore **`57.6–58.0 µs`** (`1.70` IPC, `-91.1%` cache misses, `-94.0%` `dTLB` misses), while request-scoped `std::pmr::unordered_map` on `monotonic_buffer_resource` cuts lifecycle latency **`2.77x`** (`109.9 µs` $\rightarrow$ **`39.6 µs`**).
3. **Battle 3 — C++17 `std::pmr` Stack Scratchpads & The Nested `std::string` Trap (`24` Fills/Packet):**
   - Omitting `using allocator_type = std::pmr::polymorphic_allocator<>;` leaves `std::uses_allocator_v` `false`, leaking **`24` secret `::operator new` calls per packet (`434 ns`)** whenever strings exceed `15` bytes (SSO). Declaring `allocator_type` drops global allocations to **`0`**, hitting **`146 ns/packet`** (**`3.14x` faster** than `459 ns` `std::vector`, **`-74.8%` retired instructions**), with an honest `+0.40 ns` virtual `do_allocate` calibration (`0.55 ns` raw inline vs. `0.95 ns` virtual).

### Running Episode 12 Tests, Reproducer & Benchmarks

```bash
# Run memory_allocators unit tests
bazel test -c opt //common/memory_allocators:memory_allocators_test

# Run Cold-Open Heap Aging & std::pmr Nested-String Escape Reproducer
bazel run -c opt //:memory_allocators_heap_aging_repro

# Run Google Benchmarks & Forensic Challenge
bazel run -c opt //:memory_allocators_benchmark -- --benchmark_min_time=0.25s
bazel run -c opt //:memory_allocators_challenge
./episodes/high_performance/12_memory_allocators_and_pmr/run_ep12_forensics.sh
```

---

## ⚔️ Episode 13: Is C++ Actually Faster Than Java? (C++20 vs. Java 21 C2 JIT, Cache Physics & Tail Latency)

Located under [`common/cpp_vs_java_jit/`](common/cpp_vs_java_jit/) and [`episodes/high_performance/13_cpp_vs_java_jit/`](episodes/high_performance/13_cpp_vs_java_jit/), this multi-language benchmarking and forensic suite puts **C++20 (`GCC 13.3 -O3 -march=native`)** and **Java 21 LTS (`OpenJDK 21.0.2 HotSpot C2 + JMH 1.37`)** on the exact same **AMD Ryzen 9 9950X (Zen 5)** testbed across three architectural battles:

### 1. Battle 1 — Allocation & Polymorphic Dispatch (`16.8 ns` Naive C++ vs. `0.53 ns` Java C2 vs. `0.55 ns` Flat C++)
- **When Java's C2 JIT Crushes Naive OOP C++ (up to `31.7x` faster):** Calling `std::make_unique<OrderResult>` across a translation-unit boundary in a hot loop costs **`16.8 ns/op`** (`15.2 ns/op` even with `-flto`). On a monomorphic stream (`100% LimitOrderEvent`), HotSpot's Tier-4 C2 compiler observes runtime receiver type profiles, injects a class-word guard (`cmp dword ptr [rsi+8], 0x...; jne uncommon_trap`), inlines the target, and uses **Escape Analysis Scalar Replacement** to evaporate `new OrderResult(...)` into registers in **`0.73 ns/op`** (`0.89 ns/op` JMH — **22.9x faster**) and **`0.53 ns/op`** (`0.67 ns/op` JMH — **31.7x faster**) when allocating both the event and result inside the loop.
- **The Megamorphic Cliff (`-XX:TypeProfileWidth=2`):** Once 5 concrete subtypes arrive at 20% each, Java's call site transitions from Monomorphic (`0.73 ns`) $\rightarrow$ Bimodal PIC (`2.66 ns`) $\rightarrow$ Megamorphic (`3.32 ns` / `3.52 ns` JMH), disabling Escape Analysis and falling back to an 11-byte Thread-Local Allocation Buffer (`TLAB`) pointer bump (`add rcx, 24`).
- **Idiomatic Flat C++20 Value Semantics:** Replacing pointers and `vptr`s with a contiguous `24-byte` `FlatEvent` struct + `[[gnu::always_inline]]` branchless switch runs at **`0.56 ns/op`** (`0.55 ns/op` with `-flto`, `1.82 G ops/s`) across all 5 event types with zero warmup and zero uncommon-trap risk.

### 2. Battle 2 — Cache-Line Physics & The TLAB Microbenchmark Illusion (`4,000,000` Orders)
- **The TLAB Contiguity Illusion (`6.1x` slowdown after heap churn):** Allocating `4,000,000` `OrderRecord` instances linearly inside a fresh `ArrayList<OrderRecord>` bumps the TLAB cursor sequentially (`5.24 ms / scan`, `10.7%` LLC miss rate). After production order churn/replacement across the heap, scanning the exact same `ArrayList<OrderRecord>` (`52 bytes/order`: `4B` compressed oop + `24B` boxed array slot + `24B` object) collapses to **`32.21 ms / scan`** (`32.25 ms` JMH, **`49.4%` LLC miss rate**, **`204.6M` `dTLB` load misses**, `0.38 IPC`).
- **Value Layouts & Structure-of-Arrays (`SoA`):** C++20 `std::vector<Order>` (`32B` contiguous `AoS`, `128 MB`) scans in **`4.74 ms`** (**6.8x faster** than Churned Java `ArrayList`, `25.18 GiB/s`). Refactoring into flat primitive `SoA` arrays (`prices[]`, `qtys[]`, `active_masks[]`, `96 MB` total) unlocks `AVX-512` `vpmullq zmm` vectorization: **C++20 `OrderBookSoA` finishes in `1.56 ms` (`57.26 GiB/s`, `1.5%` LLC miss rate — `20.6x` faster)** and **Java 21 `long[]` primitive `SoA` finishes in `1.55 ms` (`1.56 ms` JMH — `20.8x` faster)**, proving memory layout beats language religion.

### 3. Battle 3 — Streaming State Tail Latency (`p50` to `p99.99` + `Max`) & C2 Uncommon Traps (`2,097,152` Live Orders)
- **Sustained Mutation (`50,000` batches $\times$ `256` updates = `12.8M` allocations):**
  - **C++20 Pre-Faulted Slab Pool (`O(1)` intrusive freelist):** `p50 = 0.401 µs` | `p99 = 1.744 µs` | `p99.99 = 8.166 µs` | `Max = 24.096 µs` (`0` GC cycles).
  - **Java 21 Default G1GC (`-Xms4g -Xmx4g`):** `p50 = 1.543 µs` | `p99 = 5.050 µs` | `p99.99 = 58.352 µs` | **`Max = 11,163.784 µs` (`11.16 ms` Stop-The-World evacuation pause — `463x` worse than C++ Slab)**.
  - **Java 21 Generational ZGC (`-Xms4g -Xmx4g`):** Slashes `Max` stall by **41.5x** vs. G1GC down to **`268.693 µs` (`0.27 ms`)**, while trading higher `p99` (`8.176 µs`) and `p99.99` (`90.733 µs`) due to colored-pointer load barriers (`test`/`jcc` on every reference load). Under a tight `1.5 GiB` heap (`-Xms1536m -Xmx1536m`), allocation pressure raises `p50` to `2.836 µs` and `Max` to `618.732 µs`.
- **The First Rare Event (`MarketHaltEvent` Uncommon Trap):** After warming up on `100,000` normal orders, the very first `MarketHaltEvent` fires a C2 **Uncommon Trap**, bailing out to the Tier-0 interpreter for **`35,407 ns` (`35.41 µs` on G1GC / `37.95 µs` on ZGC)** while C++ flat dispatch executes the exact same first halt in **`0.14 ns/op`** (`0` deoptimizations).

### Running Episode 13 C++20 & Java 21 Tests, Benchmarks & Challenges

```bash
# Run both C++20 (GoogleTest) and Java 21 (JUnit 5) unit tests
bazel test -c opt //common/cpp_vs_java_jit:cpp_vs_java_jit_test //episodes/high_performance/13_cpp_vs_java_jit:hotpath_java_test

# Run C++20 Google Benchmarks (Standard Separate TU vs. Link-Time Optimization -flto)
bazel run -c opt //common/cpp_vs_java_jit:cpp_vs_java_jit_benchmark
bazel run -c opt //common/cpp_vs_java_jit:cpp_vs_java_jit_benchmark_lto

# Run Java 21 JMH Benchmarks (formatted as Google Benchmark tables)
bazel run -c opt //episodes/high_performance/13_cpp_vs_java_jit:java_benchmarks

# Run C++20 and Java 21 Forensic Challenges (G1GC, Generational ZGC 4 GiB, ZGC 1.5 GiB Tight)
bazel run -c opt //common/cpp_vs_java_jit:challenge
bazel run -c opt //episodes/high_performance/13_cpp_vs_java_jit:java_challenge
bazel run -c opt //episodes/high_performance/13_cpp_vs_java_jit:java_challenge_zgc
bazel run -c opt //episodes/high_performance/13_cpp_vs_java_jit:java_challenge_zgc_tight
```

---

## 🛡️ Episode 14: The Physics of Memory Safety (C++20 vs. Rust 1.91 vs. Java 21)

Located under [`common/memory_safety/`](common/memory_safety/) and [`episodes/high_performance/14_memory_safety_physics/`](episodes/high_performance/14_memory_safety_physics/), this multi-language benchmarking and forensic suite dissects the microarchitectural physics of **spatial bounds checking** and **temporal lifetime safety** across **C++20 (`Clang 18.1` & `GCC 13.3`)**, **Rust `1.91.1`**, and **Java 21 LTS (`OpenJDK 21.0.2 HotSpot C2 + G1GC / Generational ZGC`)** on **AMD Ryzen 9 9950X (Zen 5)**:

### 1. Spatial Memory Safety: Range Check Elimination, `ud2` Traps & AVX-512 `vpgatherqq`
- **Battle 1A — Sequential Scan (`65,536` Orders):** When loop indices follow a monotonic induction variable (`for (size_t i = 0; i < N; ++i)`), compiler Range Check Elimination (RCE) hoists bounds checks out of the hot loop across Clang 18 (`0.558 ns` vs `0.564 ns`), GCC 13 (`0.265 ns` vs `0.275 ns`), Rust 1.91 (`0.309 ns` vs `0.315 ns`), and Java 21 (`0.062 ns/op` on primitive `long[]` SoA via SuperWord AVX-512 `vpmullq`).
- **Battle 1B — Independent Random Batch Gather (`65,536` Indirections):** Without loop pragmas, unchecked random gathers (`orders[indices[i]]`) auto-vectorize into AVX-512 `vpgatherqq zmm` (`0.538 ns/op` GCC, `0.720 ns/op` Rust, `0.755 ns/op` Clang, retiring **`435.8M` instructions** across `262.14M` lookups). Injecting an in-loop bounds check (`idx >= N ? __builtin_trap()`) forbids speculative `vpgatherqq` across potentially trapping lanes, forcing scalar execution (`0.896 ns/op` Clang, `0.794 ns/op` Rust, retiring **`2.67B` instructions — `6.12x` more instructions!**). Replacing conditional branches with **power-of-two bitmask indexing (`orders[idx & 0xFFFF]`)** guarantees 100% spatial safety with zero branches and restores full AVX-512 `vpandd` + `vpgatherqq` in both C++20 (`0.760 ns/op`, `468.9M` instructions) and 100% safe Rust (`0.714 ns/op`, `433.3M` instructions).
- **Battle 1C — Dependent Probe Chain (`65,536` Serial Steps):** When lookup `i` depends on lookup `i-1`, neither loop can auto-vectorize; Zen 5's out-of-order engine and branch predictor (`0.00%` miss rate) hide `cmp + jbe ud2` inside the ~40-cycle L2 load stall (`8.763 ns` unchecked vs `8.747 ns` hardened in Clang).

### 2. Temporal Memory Safety: `tcache` Use-After-Free, ASan, Rust Borrow Checking & Generational Slab Handles
- **Battle 2 — Silent Use-After-Free via `64B` `glibc` `tcache` Reuse:** Holding `const Order* best_bid = &book[0]` across `book.push_back()` compiles with **0 warnings** under `-Wall -Wextra -Wdangling`, recycles the freed 64-byte chunk into `std::vector<AuditEntry>`, and silently corrupts `best_bid->price_ticks` from `$1,052.50` to `$9,999,999.00`. AddressSanitizer catches the read via shadow memory (`*(addr >> 3) + 0x7fff8000 == 0xfd`), and Rust rejects it at compile time with `error[E0502]`.
- **Battle 3 — Temporal Safety Under 25% Order Cancellation & ABA Slot Recycling:** Raw slot indices suffer **`16,384` (`25.0%`) silent ABA corruptions** when canceled slots are reused by new orders. A 64-bit generational slab handle (`OrderSlabPool::Get(OrderHandle {index, generation})`) catches **`100%` of stale handles in O(1)** at **`2.18–2.57 ns/lookup`** (`2.5x` faster than `std::weak_ptr<Order>::lock()` at `5.51–5.99 ns/lookup`, which retires `2.31x` more instructions and `2.33x` more L1D loads). In Java 21 (`512 MB` heap), `PrimitiveGenerationalSlab` runs at **`3.11 ns/lookup` with `0` GC pauses** vs `4.14 ns/lookup` (`20` ZGC cycles / `34 ms` GC pause time) for churned `OrderObj[]`.

### Running Episode 14 C++20, Rust 1.91 & Java 21 Tests, Benchmarks & Challenges

```bash
# Run both C++20 (GoogleTest) and Java 21 (JUnit 5) unit tests
bazel test -c opt //common/memory_safety:memory_safety_test //episodes/high_performance/14_memory_safety_physics:hotpath_java_test

# Run C++20 Google Benchmarks (Standard vs. Hardened -D_GLIBCXX_ASSERTIONS)
bazel run -c opt //common/memory_safety:memory_safety_benchmark
bazel run -c opt //common/memory_safety:memory_safety_benchmark_hardened

# Run Battle 2 Temporal Use-After-Free & tcache Reuse Reproducer
bazel run -c opt //common/memory_safety:live_uaf_repro -- --mode=uaf
bazel run -c opt //common/memory_safety:live_uaf_repro -- --mode=safe

# Run Java 21 JMH Benchmarks and Forensic Challenges (G1GC & Generational ZGC)
bazel run -c opt //episodes/high_performance/14_memory_safety_physics:java_benchmarks
bazel run -c opt //episodes/high_performance/14_memory_safety_physics:java_challenge
bazel run -c opt //episodes/high_performance/14_memory_safety_physics:java_challenge_zgc

# Run C++20 Forensic Challenge
bazel run -c opt //common/memory_safety:challenge
```

---

## 🗺️ Episode 15: C++ vs. Rust vs. Java Hash Maps — How Memory Layout Decides Everything

Located under [`common/hash_maps/`](common/hash_maps/) and [`episodes/high_performance/15_hash_maps_across_languages/`](episodes/high_performance/15_hash_maps_across_languages/), this bare-metal benchmark, unmultiplexed `perf stat` PMU, and disassembly suite goes deep on **C++20 (`std::unordered_map` vs. `absl::flat_hash_map`)**, **Rust `1.91.0` (`SipHash-1-3` vs. `FxHash`)**, and **Java 21 LTS (`java.util.HashMap` vs. `fastutil` `8.5.19`)** across five real production workloads on **AMD Ryzen 9 8945HX Zen 4** (Live Godbolt: [`https://godbolt.org/z/hfchvGWGe`](https://godbolt.org/z/hfchvGWGe); Go/Python lab baselines preserved in `BENCHMARK_REPORT.md`):

- **Story 1 — Edge Rate-Limiter Lookups (`2M` Aged `80/20` & `100%` Bot Misses):**
  - On aged `2,000,000`-entry maps, `Rust FxHash` (`83.03M/s`), `absl::flat_hash_map` (`68.94M/s`), and `Java fastutil` (`47.18M/s`) lead `Java HashMap` (`29.12M/s`) and `std::unordered_map` (`26.56M/s`); on `100%` negative misses, SwissTable `0x80` EMPTY early-exit pushes `Rust FxHash` to **`270.9M/s`**, `absl` to **`161.7M/s`**, and even `Rust SipHash-1-3` (`109.2M/s`) **`3.8×`** ahead of `std::unordered_map` (`28.83M/s`). Unmultiplexed `perf stat` (`80M` probes) exposes `std::unordered_map` stalled at **`0.25 IPC`** (`206.9M` dTLB, `360.2M` LLC) vs. `Rust` (`174.3M–180.3M` LLC) and `absl` (`225.2M` LLC).
- **Story 2 — `60s` Metrics Flush (`2M` Full) vs. `3 AM` `90%`-Evicted Flip (`200K` Sparse):**
  - Walking all `2M` live counters, `Rust` finishes in **`2.45 ms`** (`1.51 IPC`) and `absl` in **`8.34 ms`**, while `std::unordered_map` stalls to **`78.83 ms`** (`0.13 IPC`, **`32×` slower**). After `90%` idle eviction inside unshrunk `4.19M` capacity, `std::unordered_map` walks only live nodes (`2.08B` insns) and jumps **`20.4×`** to **`3.86 ms`**—edging out standalone `absl` (`3.94 ms`, `7.10B` insns)—while Rust's SIMD `RawIter` stays fastest at **`1.15–1.26 ms`**.
- **Story 3 — JVM Stream Processor RAM (`16B`) & The `32B` Struct Cliff:**
  - `16B` counters (`32 MB` / `30.5 MiB` raw): **`fastutil` (`66.0 MiB`, `34.6 B/entry`)** is leanest overall ahead of `Rust`/`absl` (`68.1 MiB`, `35.7 B/entry`) and `std::unordered_map` (`77.5 MiB`), cutting boxed `Java HashMap` (`169.3 MiB`, `88.7 B/entry`, `6M` extra GC objects) by **`61%`**. For `32B` (`8B + 24B`), `std::unordered_map` (`108.0 MiB`) uses **`18%` less RAM** than flat power-of-two `Rust`/`absl` (`132.0–132.1 MiB`).
- **Story 4 — Cold-Start Warmup Freezes (`0 -> 2M` Inserts):**
  - Unreserved inserts spike to **`70.00 ms`** (`std::unordered_map`), **`57.80 ms`** (`Java G1GC`), **`44.38 ms`** (`Java Generational ZGC` — mutator-thread resize copy!), **`35.71 ms`** (`Rust`), and **`25.16 ms`** (`absl`), all flattened to **`6.8–351.6 µs`** with upfront pre-sizing (`reserve()` / `with_capacity()` / initial capacity).
- **Story 5 — Public JSON Batch API HashDoS (`40,000` Keys):**
  - Multiples of GCC prime `42,043` collapse `std::unordered_map` **`1,251×`** (`0.83 ms` $\rightarrow$ **`1,043.32 ms`**; `11.3 s` in `GBench`) with `40,000/40,000` entries in `bucket(0)`, and `K^-1` targeting collapses `Rust FxHash` **`1,072×`** (`689.36 ms`), while salted `absl` (`0.43 ms`), keyed `Rust SipHash-1-3` (`0.64 ms`), and `Java 21 HashMap` `JEP 180` Red-Black trees (`5.86 ms`) stay resilient.

### Running Episode 15 C++20, Rust & Java 21 Tests & Benchmarks

```bash
# Run C++20 GoogleTest & Java 21 JUnit 5 tests
bazel test -c opt //common/hash_maps:hash_maps_test //episodes/high_performance/15_hash_maps_across_languages:hotpath_java_test

# Run C++20 Google Benchmarks & Java 21 OpenJDK JMH Suite
bazel run -c opt //common/hash_maps:hash_maps_benchmark
bazel run -c opt //episodes/high_performance/15_hash_maps_across_languages:java_benchmarks

# Run Live HashDoS Reproducer & Forensic Challenges
bazel run -c opt //common/hash_maps:live_hashdos_repro
bazel run -c opt //common/hash_maps:challenge
bazel run -c opt //episodes/high_performance/15_hash_maps_across_languages:java_challenge
bazel run -c opt //episodes/high_performance/15_hash_maps_across_languages:java_challenge_zgc
```

---

## 🧩 Episode 16: Production C++ Hash Maps — Abseil vs. Folly F14 vs. Boost (And What Actually Breaks)

Located under [`common/cpp_hash_maps/`](common/cpp_hash_maps/) and [`episodes/high_performance/16_cpp_hash_maps_deep_dive/`](episodes/high_performance/16_cpp_hash_maps_deep_dive/), this bare-metal benchmark, allocation audit, AddressSanitizer UAF reproducer, isolated `VmRSS`, unmultiplexed `perf stat` PMU, and Zen 4 disassembly suite (Google C++ Style Guide, Doxygen API docs, Abseil `LOG(INFO)`/`ABSL_FLAG`/`absl::StrFormat`/`absl::Span`) steps inside an **Envoy-style Edge HTTP/RPC Gateway & Connection Router** comparing **C++20 `std::unordered_map` / `std::pmr`**, **Google Abseil (`20260526.0`)**, **Meta Folly F14 (`2026.08.31.00`)**, and **Boost.Unordered (`1.90.0.bcr.1`)** (Live Godbolt: [`https://godbolt.org/z/babYarMhf`](https://godbolt.org/z/babYarMhf)):

- **Story 1 — Before Adding Dependencies (Hidden Lookup Allocs, GCC's `noexcept` Trap & Shared-Hasher Control):**
  - Querying `100K` `78–82B` multi-tenant non-SSO routes via plain `const char*` (`routes.find(path)`) triggers **`1,000,000` `operator new` calls (`81.67 MB`)** per million finds in default `std::unordered_map`, half-transparent maps missing `std::equal_to<>`, and default `boost::unordered_flat_map`. Zero-dependency C++20 `is_transparent` + `std::equal_to<>` (`P0919R3`/`P1690R1`) drops allocations to **`0`**, cuts instructions **`-41%`**, and speeds up 404 misses **`1.78×`** (`13.73` $\rightarrow$ `24.48 M/s`)—unless the custom string hasher is marked `noexcept`, which drops GCC `libstdc++`'s 8B node hash cache (`bits/hashtable.h:47-52`), forces single-linked-list bucket-boundary re-hashing of stored heap strings, and deterministically plunges 404 misses **`2.29×`** (`10.68 M/s`, ~22% slower than allocating!). With default production hashers, SIMD flat maps (`absl`, `folly::F14FastMap`, `boost`) deliver **`30.3–43.3 M/s`** Zipfian lookups and **`86.0–120.9 M/s`** 404 misses (`6×–9×`); even when normalized onto identical `std::hash<std::string_view>` (`--mode=s1_shared_hash_control`), SIMD flat maps still beat transparent `std::unordered_map` **`1.4×–1.6×`** on Zipfian traffic and **`2.6×–3.2×`** on 404 misses from layout alone.
- **Story 2 — Per-Request Small Maps (`N = 4..128` HTTP/2 Headers):**
  - At `N = 16`, even with `reserve(16)`, `std::unordered_map` executes **`17` heap allocations per request** (`403 ns`, `2.48 M req/s`), whereas a stack-inlined `FlatInlinedSmallMap<16>` runs in **`124 ns` (`8.03 M req/s`, `0` heap allocs — `3.2×` faster)** and leads every hash map through `N = 16`, before SIMD flat maps cross over past `N ≈ 20–24`.
- **Story 3 — Large-Value RAM Cliff & Dense Iteration (`1M × 32B / 128B / 256B`):**
  - On `1M × 256B` `UpstreamEndpointProfile`, inline flat maps double into **`514.0 MiB`** (`absl::flat_hash_map`) and **`482.0 MiB`** (`boost::unordered_flat_map`), whereas **`folly::F14FastMap`** auto-switches to `F14VectorMap`, cutting RSS **`-51%`** (`252.3 MiB`) and sweeping 1M entries in **`5.13 ms`** (`4.81M` LLC misses = `-92.4%`, **`3.8×–13.1×` faster**)—while inline flat maps keep a `1.24×–1.34×` edge on random `80/20` hits.
- **Story 4 — Steady-State Eviction Churn (`4,000,000` Cycles Across Dual High-Fill Bands):**
  - Exposes the **tail-latency vs. lookup-drift triangle**: Folly F14 (`21–28 µs` max stall, zero rehashes, drifts `3.3×` on misses if packed at `81.4%`), Boost `group15` (`268.7 -> 272.0 M/s` zero drift via `15.3–15.7 ms` anti-drift rehashes), and Abseil SwissTable (`5.1–5.8 ms` tombstone cleanups, `~2×` miss slowdown between cleanups).
- **Story 5 — 1-Line C++17 `RoutePolicy` Struct Migration UAF & SIMD Node Maps (`1M × 128B`):**
  - Live ASan reproduction of Abseil Tip #136 (`policies[child_id] = policies[1ULL]` at `live_uaf_migration_repro.cc:122` under C++17 `[expr.ass]/1`, where class `operator=` binds a `const RoutePolicy&` before LHS rehash frees the backing array) vs. **`folly::F14NodeMap` (`37.1–42.4` / `257.3 M/s`)**, **`boost::unordered_node_map` (`39.4` / `323.0 M/s`)**, and **`absl::node_hash_map` (`33.3–42.3` / `181.0 M/s`)** preserving 100% stable addresses at **`2.0×–2.5×` lookups & `5.9×–10.5×` negative misses** over `std::unordered_map`.

### Running Episode 16 C++20 Tests, Benchmarks & Forensics

```bash
# Run C++20 GoogleTest cross-container parity & pointer-stability tests
bazel test -c opt //common/cpp_hash_maps:cpp_hash_maps_test

# Run Episode 16 Google Benchmarks
bazel run -c opt //episodes/high_performance/16_cpp_hash_maps_deep_dive:benchmark

# Run Allocation Audit, Pointer-Stability Audit, Live ASan UAF, GCC noexcept Demo & Shared-Hasher Control
bazel run -c opt //episodes/high_performance/16_cpp_hash_maps_deep_dive:live_alloc_audit
bazel run -c opt //episodes/high_performance/16_cpp_hash_maps_deep_dive:live_uaf_migration_repro
bazel run --copt=-fsanitize=address --linkopt=-fsanitize=address --copt=-g \
  //episodes/high_performance/16_cpp_hash_maps_deep_dive:live_uaf_migration_repro -- --trigger_uaf
bazel run -c opt //episodes/high_performance/16_cpp_hash_maps_deep_dive:challenge -- --mode=s1_noexcept_demo --iters=5
bazel run -c opt //episodes/high_performance/16_cpp_hash_maps_deep_dive:challenge -- --mode=s1_shared_hash_control --iters=5
bazel run -c opt //episodes/high_performance/16_cpp_hash_maps_deep_dive:challenge -- --mode=all
```

---

## 📦 Episode 17: Sequence Containers on Real Hardware — Arrays, Linked Lists & Ring Buffers (C++20, Rust 1.91 & Java 21 LTS)

Located under [`common/sequence_containers/`](common/sequence_containers/) and [`episodes/high_performance/17_sequence_containers_physics/`](episodes/high_performance/17_sequence_containers_physics/), this bare-metal benchmark, allocation auditor, isolated `VmRSS`, unmultiplexed `perf stat` PMU, and dual-compiler Zen 4 disassembly suite steps inside **`RealtimeGatewayService`** to compare **C++20 (`std::vector`, `std::list`, `std::deque`, `CompactRingDeque`, `boost::intrusive::list`, `boost::circular_buffer`, `folly::fbvector`)**, **Rust 1.91 (`Vec`, `LinkedList`, `VecDeque`, safe `u32` slab lists, `Vec<Box<T>>`)**, and **OpenJDK 21 LTS (`ArrayList`, `LinkedList`, `ArrayDeque`, Caffeine-style intrusive links)** with identical 64-bit checksums across all three languages (Live Godbolt: [`https://godbolt.org/z/9e95Kc4hh`](https://godbolt.org/z/9e95Kc4hh)):

- **Story 1 — Memory Layout vs. Big-O (`SubscriptionRule` Alert Router & Dual-Queue `ActiveConnection`s):**
  - Scanning `16,384` `64B` `SubscriptionRule` records on a pre-aged heap drops `std::list` IPC from **`2.93`** (`std::vector`, `4.54–4.85 ms`, Rust `Vec` `4.37 ms`) to **`0.22`** (`84.1–84.4 ms`, **`17.3×–18.6×` slower**) via **`33.4×` more LLC misses** and **`191.6×` more `dTLB` page-walk misses**. Across `512` mid-table unsubscribes + `65` sweeps (`N = 8,192`), **Sparse-Set `vector + map` (`0.23–0.43 ms` C++, `0.56 ms` Rust, `0.89 ms` Java)** and order-preserving **Tombstone + `std::erase_if` (`0.55–0.77 ms` C++, `0.87 ms` Rust)** decisively outpace `std::list` even with an $O(1)$ `absl::flat_hash_map` iterator index (`2.05–2.19 ms`).
  - Conversely, when `16,384` OS-pinned `256B` `ActiveConnection` contexts move simultaneously across LRU and idle-timeout queues (`200,000` events), even an **`O(1)` indexed `std::vector<uint32_t>` shift (zero linear search)** stalls for **`362.9–464.2 ms`** (`499.8 ms` Java, `600.8 ms` Rust), whereas embedded intrusive links complete in **`1.29–1.46 ms`** in C++ (`boost::intrusive::list`, **`248×–360×` faster**), **`0.877 ms`** in Safe Rust (`u32` slab hooks, **`685×` faster**), and **`4.24 ms`** in Java 21 (Caffeine-style intrusive refs, **`118×` faster**).
- **Story 2 — Linux `libstdc++` `std::deque` & Contiguous Ring Buffers (`100K` Idle Queues & `8M` FIFO Stream):**
  - `100,000` empty `std::deque<OutboundMessage>` instances consume **`+68.61 MiB` `VmRSS`** on Linux `libstdc++` (`200,001` heap allocations) vs. **`+3.18 MiB`** (`21.6×` leaner) for growable `CompactRingDeque`, `0` per-queue allocations for Rust `VecDeque::new()`, and `+11.08 MiB` vs. `+2.67 MiB` (`+8.41 MiB` extra) for Java's eager `ArrayDeque` `Object[17]` (`88B` under `4B` Compressed OOPs). Multiplexing `8,000,000` messages across `1,024` active sockets eliminates `1,000,000` chunk allocations, lifts C++ throughput **`+36%`–`+60%`**, and cuts LLC misses **`-81%` (`5.3×` fewer)**, with Rust `VecDeque` leading at **`37.16 ms` (`215.3 M msgs/s`)**.
- **Story 3 — `150,000`-Session Reconnect Wave & The 3-Language Resize Triangle:**
  - Embedding `std::queue` (`std::deque`) inside a Rule-of-Zero `ClientSession` makes `std::is_nothrow_move_constructible_v` evaluate to **`false`** on Linux `libstdc++`—triggering **`1,948,591` heap allocations (`505.85 MiB`, `182.1 ms`)** on unreserved growth and still leaving **`900,001` allocations (`51.4 ms`)** even with `.reserve(150'000)`. Swapping in `CompactRingDeque` drops allocations **`-76.9%`** (`450,019`, `19.2 ms`, **`9.5×` faster**; **`9.86 ms` / `15.2 M/s`** with `folly::fbvector` + `IsRelocatable`). Direct pointer-indirection controls (`std::vector<std::unique_ptr<Session>>` at `26.8 ms`, Rust `Vec<Box<ClientSession>>` at `47.1 ms`) contrast directly with **OpenJDK 21 `ArrayList<ClientSession>` (`8.68–9.13 ms`, `16.4–17.3 M/s`)** via `4B` Compressed OOP `System.arraycopy` and TLAB bump allocation.

### Running Episode 17 C++20, Rust & Java 21 Tests & Benchmarks

```bash
# Run C++20 GoogleTest parity & compile-time static_assert checks (GCC & Clang)
bazel test -c opt //common/sequence_containers:sequence_containers_test

# Run Episode 17 Allocation Audit, Google Benchmarks & Bare-Metal Forensic Challenge
bazel run -c opt //episodes/high_performance/17_sequence_containers_physics:live_alloc_audit
bazel run -c opt //episodes/high_performance/17_sequence_containers_physics:benchmark
bazel run -c opt //episodes/high_performance/17_sequence_containers_physics:challenge -- --mode=all

# Run Rust 1.91 & OpenJDK 21 LTS 3-story parity suites
rustc -C opt-level=3 -C target-cpu=native \
  episodes/high_performance/17_sequence_containers_physics/rust_sequence_bench.rs -o /tmp/ep17_rust && /tmp/ep17_rust
bazel run -c opt //episodes/high_performance/17_sequence_containers_physics:java_challenge
```

---

## 🔁 Episode 18: Engineering a Lock-Free Ring Buffer in Modern Java 25 — From First Principles to Bare Metal

Located under [`common/java_ring_buffer/`](common/java_ring_buffer/) and [`episodes/high_performance/18_java_ring_buffer_from_first_principles/`](episodes/high_performance/18_java_ring_buffer_from_first_principles/), this progressive **Java 25 LTS (`--config=java25`, zero preview flags, zero `sun.misc.Unsafe`)** & **C++20** bare-metal suite builds a broadcast ring buffer step-by-step (`V0` $\rightarrow$ `V7`) inside `TelemetryIngestService`, benchmarks fairly against **LMAX Disruptor 4.0**, **Real Logic Agrona 2.7**, and **JCTools 4.0**, and culminates in a live zero-copy **Java 25 $\rightarrow$ C++20** Linux MMU Magic-Mirror IPC pipeline on pinned **AMD Ryzen 9 8945HX** CCD 0 cores:

- **Progressive Java 25 Build & Aged-Heap Discovery (`1P -> 3C`):** `V0/V0b ArrayBlockingQueue` (`5.86–9.68 M/s`, `112.9K–124.9K` context switches) $\rightarrow$ `V1` (`8.94 M/s`, `0.24 IPC` false sharing) $\rightarrow$ `V2` (`17.31 M/s`, `128B` padding + bitmask + cached min consumer) $\rightarrow$ `V3` (`24.23 M/s`, `VarHandle.setRelease` eliminating x86 `lock add [rsp-0x40], 0`) $\rightarrow$ `V4` (**`233.29 M/s`** fresh TLAB, dropping **`-41.7%` to `136.10 M/s`** with **`177×` more `dTLB` misses** on an aged/scattered heap) $\rightarrow$ `V5` Off-Heap `MemorySegment` (**`181.59–190.46 M/s`**, `3.07 IPC`, immune to heap scatter).
- **Pure Java 25 FFM Linux MMU Magic Mirror (`V6` — `0` JNI, `0` `Unsafe`) & Live Cross-Process IPC:** Sustains **`110.67–114.09 M/s`** (`64B`, `142 ns` `p50` / `237 ns` `p99`), **`67.72 GiB/s`** (`4 KiB`, silicon parity with C++20 at **`67.95 GiB/s`**), and **`97.25 GiB/s`** (`8 KiB`) inside CCD 0 L3—and streams `1M × 4 KiB` (`3.81 GiB`) over `/dev/shm` from a Java 25 producer to a separate **C++20 consumer process** at **`34.86 GiB/s`** (and `5M × 512B` simultaneously to C++20 + Java 25 sinks at **`18.30 GiB/s`**) with 100% matching 64-bit checksums.
- **Balanced Trade-Offs:** C++20 wins tiny `64B` loops (`150.29–182.24 M/s`) and cold start by **`211×`** (`0.22 ms` vs. `46.39 ms`); one accidental `4 KiB` hot-path allocation spikes Java G1GC `p99.9` **`1,299×`** (`1.93 µs` $\rightarrow$ `2.51 ms`, reduced `38×` to `66.2 µs` by Generational ZGC); and mixing 3 FFM `Arena` scopes at one hot call site costs `~37%` (`184.62 M/s` monomorphic vs. `114.20–117.42 M/s` polymorphic).

### Running Episode 18 Java 25 LTS & C++20 Tests, Benchmarks & Live IPC

```bash
# Run C++20 GoogleTest and Java 25 LTS JUnit 5 suites
bazel test -c opt --config=java25 \
  //common/java_ring_buffer:cpp_ring_parity_test \
  //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_test

# Run C++20 Google Benchmark & bare-metal parity harness
bazel run -c opt //episodes/high_performance/18_java_ring_buffer_from_first_principles:benchmark
bazel run -c opt //episodes/high_performance/18_java_ring_buffer_from_first_principles:cpp_ring_parity -- --events=10000000 --batch=64

# Run Java 25 LTS progression, JEP 519 Compact Object Headers & Generational ZGC
bazel run -c opt --config=java25 //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_forensics -- --mode=all --events=10000000
bazel run -c opt --config=java25 //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_forensics_compact_headers -- --mode=progression --events=10000000
bazel run -c opt --config=java25 //episodes/high_performance/18_java_ring_buffer_from_first_principles:java_ring_forensics_zgc -- --mode=latency
```

---

## 📦 Episode 19: Concurrent Hash Maps on 16 Cores (`CloudEdgeGateway` — C++20 & Java 25 LTS)

Located under [`common/concurrent_maps/`](common/concurrent_maps/) and [`episodes/high_performance/19_concurrent_hash_maps/`](episodes/high_performance/19_concurrent_hash_maps/), this bare-metal 16-core benchmark, live concurrency trap suite, isolated `VmRSS` & `JEP 519` memory audit, unmultiplexed Linux `perf stat` PMU harness, and dual-compiler Zen 4 disassembly suite evaluates **four concurrent map workflows** inside `CloudEdgeGateway` across **C++20 (`std::shared_mutex`, `Sharded absl::flat_hash_map`, `oneTBB`, `Boost.Unordered`, `Meta Folly`, RCU & Shard-Per-Core)** and **OpenJDK 25 LTS (`ConcurrentHashMap`)** (Live Godbolt: [`https://godbolt.org/z/48Yq3h8vM`](https://godbolt.org/z/48Yq3h8vM)):

- **Workflow 1 — Sharing a Single-Threaded `RoutePolicyCache` (`524,288` Aged `64B` Entries):**
  - `std::shared_mutex` turns a `21 ns` single-core Zipfian lookup (`48.12 M/s`) into `4.5 µs` of wasted CPU core time (**`3.56 M/s`** across 16 cores) via shared reader-counter writes, while `256`-shard `absl::flat_hash_map` delivers **`115.52 M/s`** uniform (`14 ns`, `0.54 ms` max resize) before trading off empty-table RAM and hot-tenant spikes (`21.76 M/s`). On uniform `95R/5W` reads, inline open-addressed **`boost::concurrent_flat_map`** leads at **`239.82 M/s`**.
- **Workflow 2 — Per-Node `ConnectionRateTable` Churn (`50R/25I/25E`) & QUIC Connection Migration:**
  - Under high insert/erase churn, inline **`boost::concurrent_flat_map` (`160.68 M/s` `8T` / `99.95 M/s` `16T`)**, **`256-Shard absl::flat_hash_map` (`109.09 M/s`, `0.54 ms` max resize)**, and **Java 25 `ConcurrentHashMap` (`99.42 M/s` uniform / `72.75 M/s` Zipf, `9.41 µs` `p99.9` cooperative `helpTransfer`)** outperform Hazard-Pointer node retirement (`folly_chm_simd` `19.75 M/s`). For `256B` `ExtendedStreamDiagnostics` values, **`boost::concurrent_node_map`** cuts RAM **`-70%`** (`76.2` vs. `251.3 MiB`) at `79.59 M/s`.
  - Live reproducers (`live_concurrency_traps`) freeze 8 threads after **`981`** RFC 9000 QUIC migrations with unordered `tbb::accessor` pairs vs. **`22.90 ms`** with `std::minmax` ordering and **`32.96 ms`** with iterator-free `boost::concurrent_flat_map::visit` closures.
- **Workflow 3 — Surviving Hot-Key Spikes & Safe Reclamation:**
  - `live_unsafe_erase_tsan_repro` proves under ThreadSanitizer why unlinking without deferred reclamation races lock-free readers. Under a `25%` hot-route spike, **Java 25 `ConcurrentHashMap` (`328.93 M/s`, `-12.3%` live heap via `-XX:+UseCompactObjectHeaders`)** and **Meta Folly `ConcurrentHashMapSIMD` (`325.47 M/s`, `1.22 IPC`)** keep hot nodes in MESI `Shared (S)`, while Java's `computeIfAbsent` RPC bin-monitor trap stalls colliding puts for **`14,742 µs`**.
- **Workflow 4 — Rethinking Data Ownership (`16T`):**
  - Envoy-style **`RcuSnapshotDirectory`** reaches **`2,065.61 M/s`** viral reads (`1.30 ms` CoW publish at `64K`, `44.04 ms` at `512K`); Seastar-style **`ShardPerCoreConnectionEngine`** reaches **`436.22 M/s`** key-affine (`-95%` `dTLB` misses) and **`188.91 M/s`** over a `16×16` SPSC mesh—yet caps on 1 owner core (`126.14 M/s`) under a `100%` 1-key hot-read burst where **`folly_chm_simd` (`1,432.81 M/s`)** and **Java 25 (`3,339.75 M/s`)** scale across all 16 cores.

### Running Episode 19 C++20 & Java 25 LTS Tests, Benchmarks & Trap Reproducers

```bash
# Run C++20 GoogleTest (GCC & Clang) and Java 25 LTS JUnit 5 suites
bazel test -c opt --config=java25 \
  //common/concurrent_maps:concurrent_maps_test \
  //episodes/high_performance/19_concurrent_hash_maps:java_map_test
CC=clang CXX=clang++ bazel test -c opt //common/concurrent_maps:concurrent_maps_test

# Run Google Benchmarks, live TBB/Boost/TSan trap reproducers & bare-metal challenge
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:benchmark -- --benchmark_min_time=0.20s
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:live_concurrency_traps -- --mode=all
bazel run -c opt --copt=-fsanitize=thread --linkopt=-fsanitize=thread --copt=-g \
  //episodes/high_performance/19_concurrent_hash_maps:live_unsafe_erase_tsan_repro
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=workflow1_route_cache

# Run Java 25 LTS ConcurrentHashMap suite & JEP 519 Compact Object Headers audit
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics -- --mode=all
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics_compact -- --mode=mem_audit --label=java25_compact_jep519 --keys=1000000
```

---

## 🌲 Episode 20: Ordered Maps, From the CPU Up (`EventWindowEngine` — C++20/23 & Java 25 LTS)

Located under [`common/ordered_maps/`](common/ordered_maps/) and [`episodes/high_performance/20_trees_and_ordered_maps/`](episodes/high_performance/20_trees_and_ordered_maps/), this bare-metal macro trade-off suite, AddressSanitizer node-split UAF reproducer, Chromium-style `.text` binary-size probe, Linux `perf stat` PMU harness, and dual-compiler Zen 4 disassembly suite evolves one service (**`EventWindowEngine`**) across **three ordered designs** (`std::map` & `TreeMap` $\rightarrow$ Flat / Buffered Columnar Snapshots $\rightarrow$ Cache-Line B-Trees) in **C++20/23** and **OpenJDK 25 LTS** (Live Godbolt: [`https://godbolt.org/z/ffae7on1s`](https://godbolt.org/z/ffae7on1s)):

- **Stage 0 — Macro Service Reality Filter & Envoy Maglev Sidebar:**
  - One ordered lookup inside a `2.0 ms` RPC (`N=4,096`) takes `47.56 ns` in C++ `std::map` (`0.0024%`) and `63.47 ns` in Java 25 `TreeMap` (`0.0032%`) — leave cold once-per-request maps alone. Conversely, Envoy's **Maglev** spends a fixed `256 KiB` array to turn a `262,144`-token `RingHash` search (`88.57 ns` route / `9.77 ms` sort) into $O(1)$ routing (**`1.50 ns`**, `59x` faster; **`0.84 ms`** rebuild, `11.6x` faster).
- **Stage 1 — Aged `2,048`-Event Window Scans (`N=524,288`) & Hardware PMU Proof:**
  - On aged heaps, **C++ `std::map` (`111.86 µs`, `0.12 IPC`, `58.99M` `dTLB` misses)** and **Java 25 `TreeMap` (`110.56 µs`)** tie within `1.3 µs` (`~9,000 QPS/core`). Split columnar arrays reach **`0.83 µs` in C++23 `SoaFlatMap` (`1.66 IPC`, `150x` fewer `dTLB` misses)** and **`0.52 µs` in pure Java 25 `long[]` columns** (`1.93M QPS`, beating `ArrayList<ScheduledEvent>` at `5.96 µs` by `11.5x`).
  - Live Godbolt disassembly shows GCC 13 emitting branchless `cmovb` (`19.34` vs. `30.76 ns` in `32 KiB` L1d) while Clang 18 reverts to branchy `jb` — and on `128 MiB` DDR5 DRAM, speculative `jb` wins (`281.40` vs. `328.25 ns`).
- **Stage 2 — Live Writes, Delta+Snapshot Buffering & Cache-Line B-Trees (`N=262,144`):**
  - Naive flat arrays stall to `12.39 µs` under `85R/15W` writes due to $O(N)$ `memmove`; **`BufferedFlatWindow`** cuts latency **`5.8x` to `2.12 µs` C++ (`4.97 µs` Java)** at `2x` merge RAM. Cache-line B-Trees deliver smooth live reads + writes at **`1x` steady RAM**: **`absl::btree_map`** (`14.93 µs` scans, **`2.24 µs`** live `85R/15W`) and pure Java 25 **`PrimitiveBPlusTree`** (**`1.97 µs`** scans `56x` faster, **`-70.8%` heap** at `31.13` vs. `106.51 MiB`, alongside `-XX:+UseCompactObjectHeaders` `JEP 519` trimming `TreeMap` **`-21.5%`** to `83.60 MiB`).
- **Stage 3 — Redis `ZSET` Dual-Index, ASan UAF & Chromium `.text` Size:**
  - Live ASan (`live_iterator_invalidation_asan`) proves `absl::btree_map` leaf splits trigger `heap-use-after-free` if raw handles are cached; safe 2-step `HashMap<JobId, tsKey>` + B-Tree erase beats stable `std::map` iterators **`3.84x` in C++ (`1.73` vs. `6.65 µs`)** and **`11.18x` in Java 25 (`0.63` vs. `7.01 µs`)**. Red-Black Trees still win on intrusive zero-alloc $O(1)$ unlink and Chromium-style cold `.text` footprint (**`79,816 B`** `std::map` vs. **`153,170 B`, `+91.9%`** `absl::btree_map` across 12 cold map types).

### Running Episode 20 C++20/23 & Java 25 LTS Tests, Benchmarks & Probes

```bash
# Run C++20/23 GoogleTest (GCC & Clang) and Java 25 LTS JUnit 5 suites
bazel test -c opt --config=java25 \
  //common/ordered_maps:ordered_maps_test \
  //episodes/high_performance/20_trees_and_ordered_maps:java_ordered_map_test
CC=clang CXX=clang++ bazel test -c opt //common/ordered_maps:ordered_maps_test

# Run Google Benchmarks, bare-metal macro challenge & ASan / Chromium .text probes
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:benchmark -- --benchmark_min_time=0.20s
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=window_scans
bazel run -c opt --copt=-fsanitize=address --linkopt=-fsanitize=address --copt=-g \
  //episodes/high_performance/20_trees_and_ordered_maps:live_iterator_invalidation_asan -- --mode=absl_btree

# Run Java 25 LTS macro suite & JEP 519 Compact Object Headers audit
bazel run -c opt --config=java25 //episodes/high_performance/20_trees_and_ordered_maps:java_ordered_map_forensics_compact -- --mode=macro_suite
```

---

## 🧠 Track 2: AI & Deep Learning Systems (`episodes/ai/`)

- **Episode 01 (AI) — Deep Learning Foundations & Shortcut Learning Audits ([`episodes/ai/01_deep_learning_foundations/`](episodes/ai/01_deep_learning_foundations/)):** Benchmarks hierarchical depth compression (`15.4x` fewer parameters/FLOPs and `4.53x` faster GPU execution on RTX 5060 Ti) alongside a Grad-CAM Husky vs. Wolf shortcut learning audit (`>81%` gradient attention on snow background).
- **Episode 02 (AI) — How AI Actually Learns ([`episodes/ai/02_how_ai_learns/`](episodes/ai/02_how_ai_learns/)):** Pairs C++20 Google Benchmarks (`BM_Backprop_ReverseMode_OW` **`3,988x` faster** than finite differences; tiled mini-batch GEMM **`2.47x`** faster than batch-1 GEMV; fused Bias+ReLU **`2.0x`** faster) with PyTorch CUDA scripts auditing training VRAM activation caching (`36.5x`), Kaiming initialization, vanishing gradients vs. residual skip connections, and momentum in narrow ravines.

```bash
# Run AI Episode 02 C++20 Google Benchmark & Challenge
bazel run -c opt //episodes/ai/02_how_ai_learns:benchmark
bazel run -c opt //episodes/ai/02_how_ai_learns:challenge

# Run AI Episode 01 & 02 PyTorch verification scripts
python3 episodes/ai/01_deep_learning_foundations/benchmark_depth_reduction.py
python3 episodes/ai/02_how_ai_learns/vram_activation_benchmark.py
```

---

## 📜 License

Licensed under the [Apache License, Version 2.0](LICENSE).  
Copyright 2026 Hot Path C++ Authors.

