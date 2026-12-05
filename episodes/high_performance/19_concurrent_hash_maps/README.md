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

# Episode 19: Concurrent Hash Maps on 16 Cores (`CloudEdgeGateway` — C++20 & Java 25 LTS)

> **Official Companion Code, Benchmarks, Live Concurrency Trap Reproducers, Dual-Compiler Assembly & Linux `perf stat` Suite for [Hot Path Engineering (`@HotPathEng`)](https://youtube.com/@HotPathEng) Episode 19.**  
> **Live Compiler Explorer (Godbolt):** [`https://godbolt.org/z/48Yq3h8vM`](https://godbolt.org/z/48Yq3h8vM) ([`assembly/godbolt_comparison.s`](./assembly/godbolt_comparison.s))  
> **Full Bare-Metal Telemetry Report:** [`BENCHMARK_REPORT.md`](./BENCHMARK_REPORT.md)

ISO C++ ships zero concurrent hash maps in `std`. Anchored inside **`CloudEdgeGateway`**—a multi-core API policy and session edge service—this benchmark suite evaluates **five concurrent map architectures** across `1` to `16` pinned physical AMD Ryzen 9 8945HX (`Zen 4`, `CCD 0` `CPUs 0–7` & `CCD 0+1` `CPUs 0–15`) cores across **C++20 (`Abseil`, `Intel oneTBB`, `Boost.Unordered`, `Meta Folly`, RCU & Shard-Per-Core)** and **OpenJDK 25 LTS (`ConcurrentHashMap`, `JEP 519` Compact Object Headers)**:

1. **Story 1 — Read-Heavy Tenant Feature Flags & Rate Policies (`95R/5W` & `99R/1W`, `524,288` Aged `64B` Entries):**
   - **Uniform Keys:** Open-addressed inline **`boost::concurrent_flat_map`** leads at **`226.19 M/s`** (`16T`), outpacing `folly::ConcurrentHashMapSIMD` (`137.93 M/s`), `256-Shard absl::flat_hash_map` (`116.56–137.77 M/s`), `tbb::concurrent_hash_map` (`128.48 M/s`), and Java 25 `ConcurrentHashMap` (`111.28 M/s`).
   - **YCSB Zipfian (`s = 0.99`) & Viral `25%` Single-Key Surge:** Reader-writer spinlocks (`tbb::const_accessor`, `boost::detail::foa::rw_spinlock`) emit `lock cmpxchg` / `lock dec` writes onto shared bucket cache lines, stalling cross-CCD scaling at **`0.10–0.18 IPC`** (`35.06–64.57 M/s`). Wait-free Hazard Pointers in **`folly::ConcurrentHashMapSIMD` (`363.74 M/s`, `1.23 IPC`)** and lock-free `tabAt` reads in **Java 25 `ConcurrentHashMap` (`358.43 M/s`)** keep hot nodes in MESI `Shared (S)` state.
   - **Append-Only Metric-Tag Interning (`95R/5I/0E`):** **`tbb::concurrent_unordered_map`** (Shalev-Shavit split-ordered list) leads at **`202.04 M/s`**, whereas calling `unsafe_erase` concurrently triggers an immediate `ThreadSanitizer` data race / use-after-free (`live_unsafe_erase_tsan_repro`).
2. **Story 2 — Active Session Eviction Cache (`50R/25I/25E`), Memory, Resize Tail & API Traps:**
   - Under heavy insert/erase churn (`524,288` `64B` sessions), inline **`boost::concurrent_flat_map` (`151.44 M/s` `8T` / `98.62 M/s` `16T`)**, **`256-Shard absl::flat_hash_map` (`107.73 M/s`, `577.38 µs` max resize)**, and **Java 25 `ConcurrentHashMap` (`123.06 M/s`, `8.67 µs` `p99.9` cooperative `helpTransfer`, `-12.3%` heap via `-XX:+UseCompactObjectHeaders`)** decisively beat Hazard-Pointer node retirement (`folly_chm_simd` `19.17 M/s`).
   - For `256B` `RichSessionProfile` payloads, **`boost::concurrent_node_map`** saves **`-70%` RAM** (`76.2 MiB` vs. `251.3 MiB`) at `86.17 M/s` (`94.51 MiB` isolated `VmRSS` on `1M × 64B`).
   - Live reproducers demonstrate `tbb::concurrent_hash_map::accessor` two-key circular deadlocks vs. `std::minmax` canonical ordering vs. `boost::concurrent_flat_map::visit` iterator-free closures (`live_concurrency_traps`), plus Java 25 `computeIfAbsent` recursive-update `IllegalStateException` and `14.76 ms` bin-monitor stalls.
3. **Story 3 — Shared-Nothing Architectures vs. Wait-Free Shared Maps (`16T`):**
   - Envoy-style **`RcuSnapshotDirectory`** reaches **`1,358.53 M/s`** (`16T` viral reads, `0` atomic RMWs), trading off Copy-on-Write update latency (`1.75 ms` at `64K`, `46.85 ms` at `512K`).
   - ScyllaDB/DragonflyDB-style **`ShardPerCoreSessionEngine`** reaches **`420.31 M/s`** with key-affine ingress (`-96%` `dTLB` misses vs. `folly_simd`) and **`194.61 M/s`** over a `16×16` SPSC mesh—while exposing its exact failure mode under a `100%` 1-key hot-read burst (`126.35 M/s` owner-core cap vs. **`1,230.45 M/s`** on `folly_chm_simd` and **`3,551.04 M/s`** on Java 25 `ConcurrentHashMap`).

---

## Reproduction Commands

```bash
# 1. Run C++20 GoogleTest (GCC & Clang) and Java 25 LTS JUnit 5 suites
bazel test -c opt --config=java25 \
  //common/concurrent_maps:concurrent_maps_test \
  //episodes/high_performance/19_concurrent_hash_maps:java_map_test
CC=clang CXX=clang++ bazel test -c opt //common/concurrent_maps:concurrent_maps_test

# 2. Run official Google Benchmark suite & live concurrency trap reproducers
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:benchmark -- --benchmark_min_time=0.20s
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:live_concurrency_traps -- --mode=all
bazel run -c opt --copt=-fsanitize=thread --linkopt=-fsanitize=thread --copt=-g \
  //episodes/high_performance/19_concurrent_hash_maps:live_unsafe_erase_tsan_repro

# 3. Run C++20 bare-metal challenge modes (Story 1, Story 2, Story 3, isolated VmRSS)
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=story1_scaling
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=story2_churn
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=story3_shared_nothing
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=rss_isolated --engine=boost_flat --keys=1000000

# 4. Run Java 25 LTS ConcurrentHashMap parity suite, traps & JEP 519 Compact Object Headers audit
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics -- --mode=all
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics -- --mode=mem_audit --label=java25_default_headers --keys=1000000
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics_compact -- --mode=mem_audit --label=java25_compact_jep519 --keys=1000000

# 5. Run full end-to-end bare-metal forensic & unmultiplexed Linux perf stat suite
./episodes/high_performance/19_concurrent_hash_maps/run_ep19_forensics.sh
```
