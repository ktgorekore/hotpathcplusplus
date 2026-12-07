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

ISO C++ ships zero concurrent hash maps in `std`. Anchored inside **`CloudEdgeGateway`**—where durable user sessions and billing quotas live externally, and process RAM holds strictly a **read-through `RoutePolicyCache`** and an **ephemeral per-node `ConnectionRateTable`**—Episode 19 evaluates four concurrent map designs across `1` to `16` pinned physical AMD Ryzen 9 8945HX (`Zen 4`, `CCD 0` `CPUs 0–7` & `CCD 0+1` `CPUs 0–15`) cores across **C++20 (`Abseil`, `Intel oneTBB`, `Boost.Unordered`, `Meta Folly`, RCU & Shard-Per-Core)** and **OpenJDK 25 LTS (`ConcurrentHashMap`, `JEP 519` Compact Object Headers)**:

1. **Workflow 1 — Sharing a Single-Threaded Route Cache (`524,288` Aged `64B` Entries):**
   - `std::shared_mutex` turns a `21 ns` single-core Zipfian lookup (`48.12 M/s`) into `4.5 µs` of wasted CPU core time (**`3.56 M/s`** across 16 cores) via shared reader-counter writes, while `256`-shard `absl::flat_hash_map` delivers **`115.52 M/s`** uniform (`14 ns`, `0.54 ms` max resize) before trading off empty-table RAM and hot-tenant spikes (`21.76 M/s`). On uniform `95R/5W` reads, inline **`boost::concurrent_flat_map`** leads at **`239.82 M/s`**.
2. **Workflow 2 — Per-Node Connection Churn & RFC 9000 QUIC Connection Migration (`50R/25I/25E`):**
   - Live reproducers (`live_concurrency_traps`) show how holding two `tbb::concurrent_hash_map::accessor` handles freezes all 8 threads after **`981`** migrations unless canonically ordered via `std::minmax` (`22.90 ms`), contrasted with `boost::concurrent_flat_map::visit` short closures (`32.96 ms`, **`99.95 M/s`** uniform churn & **`160.68 M/s`** @ 8T)—alongside Boost's explicit trade-offs (`62.36 ms` unreserved growth stall and `256B` `boost::concurrent_node_map` cutting RAM **`-70%`**: `76.2 MiB` vs. `251.3 MiB`).
3. **Workflow 3 — Surviving Hot-Key Spikes & Paying for Safe Reclamation:**
   - ThreadSanitizer (`live_unsafe_erase_tsan_repro`) proves why unlinking without deferred reclamation races lock-free readers. Under a `25%` hot-route spike, **Java 25 `ConcurrentHashMap`** (**`328.93 M/s`**, `-12.3%` live heap with `-XX:+UseCompactObjectHeaders`) and **Meta Folly `ConcurrentHashMapSIMD`** (**`325.47 M/s`**, `1.22 IPC` via Hazard Pointers) scale cleanly across both CCDs—while Hazard Pointer node retirement makes Folly `5x` slower than inline Boost on heavy write churn (`19.75 M/s`), and Java's `computeIfAbsent` RPC bin-monitor trap stalls colliding puts for **`14,742 µs`**.
4. **Workflow 4 — Rethinking Data Ownership (`RcuSnapshotDirectory` & `ShardPerCoreConnectionEngine`):**
   - Envoy-style **`RcuSnapshotDirectory`** reaches **`2,065.61 M/s`** viral reads (paid for by `2x` swap RAM and `44.04 ms` CoW publish at `512K` routes); Seastar-style **`ShardPerCoreConnectionEngine`** reaches **`436.22 M/s`** key-affine (`-95%` `dTLB` misses vs. Folly) and **`188.91 M/s`** over a `16×16` SPSC mesh—yet caps on 1 owner core (`126.14 M/s`) under a `100%` single-hot-key burst where **`folly_chm_simd` (`1,432.81 M/s`)** and **Java 25 (`3,339.75 M/s`)** scale across all 16 cores.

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

# 3. Run C++20 bare-metal workflow challenge modes & isolated VmRSS audit
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=workflow1_route_cache
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=workflow2_connection_churn
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=workflow4_ownership
bazel run -c opt //episodes/high_performance/19_concurrent_hash_maps:challenge -- --mode=rss_isolated --engine=boost_flat --keys=1000000

# 4. Run Java 25 LTS ConcurrentHashMap parity suite, traps & JEP 519 Compact Object Headers audit
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics -- --mode=all
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics -- --mode=mem_audit --label=java25_default_headers --keys=1000000
bazel run -c opt --config=java25 //episodes/high_performance/19_concurrent_hash_maps:java_map_forensics_compact -- --mode=mem_audit --label=java25_compact_jep519 --keys=1000000

# 5. Run full end-to-end bare-metal forensic & unmultiplexed Linux perf stat suite
./episodes/high_performance/19_concurrent_hash_maps/run_ep19_forensics.sh
```
