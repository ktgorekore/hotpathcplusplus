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

# Episode 20: Ordered Maps, From the CPU Up (`EventWindowEngine` — C++20/23 & Java 25 LTS)

> **Official Companion Code, Benchmarks, Live AddressSanitizer & Chromium `.text` Probes, Dual-Compiler Assembly & Linux `perf stat` Suite for [Hot Path Engineering (`@HotPathEng`)](https://youtube.com/@HotPathEng) Episode 20.**  
> **Live Compiler Explorer (Godbolt):** [`https://godbolt.org/z/ffae7on1s`](https://godbolt.org/z/ffae7on1s) ([`assembly/godbolt_comparison.s`](./assembly/godbolt_comparison.s))  
> **Full Bare-Metal Telemetry Report:** [`BENCHMARK_REPORT.md`](./BENCHMARK_REPORT.md)

Anchored inside one evolving backend service (**`EventWindowEngine`** — time-window metering, delayed job scheduling, and instant `CancelByJobId`), Episode 20 traces **three ordered physical designs** (`std::map` & `TreeMap` $\rightarrow$ Flat / Buffered Columnar Snapshots $\rightarrow$ Cache-Line B-Trees) across **C++20/23 (`libstdc++`, `SoaFlatMap`, `BufferedFlatWindow`, `absl::btree_map`, `boost::container::flat_map`)** and **OpenJDK 25 LTS (`java.util.TreeMap`, `ArrayList`, `ColumnarFlatSnapshot`, `PrimitiveBPlusTree`, `fastutil`, `JEP 519` Compact Object Headers)** on pinned bare-metal AMD Ryzen 9 8945HX (`Zen 4`):

1. **Stage 0 — Macro Service Reality Filter & Envoy Maglev Sidebar:**
   - One ordered lookup inside a `2.0 ms` RPC (`N=4,096`) takes `47.56 ns` in C++ `std::map` (`0.0024%` of RPC) and `63.47 ns` in Java 25 `TreeMap` (`0.0032%`) — **leave cold single-lookup maps alone**.
   - Conversely, Envoy Proxy's **Maglev** table intentionally spends fixed `256 KiB` memory to replace a `262,144`-token `RingHash` binary search (`88.57 ns` route / `9.77 ms` rebuild) with an $O(1)$ lookup array (**`1.50 ns` route, `59x` faster**; **`0.84 ms` rebuild, `11.6x` faster**).
2. **Stage 1 — Aged `2,048`-Event Window Scans (`N=524,288`) & Hardware PMU Proof:**
   - On aged fragmented heaps, **C++ `std::map` (`111.86 µs`, `0.12 IPC`, `58.99M` `dTLB` misses)** and **Java 25 `TreeMap` (`110.56 µs`)** tie within `1.3 µs` (`~9,000 QPS/core`), proving pointer chasing—not the language runtime—dominates.
   - Switching to split columnar layouts reaches **`0.83 µs` in C++23 `SoaFlatMap` (`1.66 IPC`, `150x` fewer `dTLB` misses)** and **`0.52 µs` in pure Java 25 `long[]` columns** (`1.93M QPS`, beating `ArrayList<ScheduledEvent>` at `5.96 µs` by `11.5x`).
   - Compiler Explorer proof (`https://godbolt.org/z/ffae7on1s`): on `LowerBoundBranchless`, GCC 13 emits branchless `cmovb` (`19.34` vs. `30.76 ns` in `32 KiB` L1d), while Clang 18 deliberately reverts to branchy `jb` — and on `128 MiB` DDR5 DRAM, speculative `jb` beats `cmov` (`281.40` vs. `328.25 ns`) via memory-level parallelism.
3. **Stage 2 — Live Writes, Delta+Snapshot Buffering & Cache-Line B-Trees (`N=262,144`):**
   - Naive `SoaFlatMap` stalls to `12.39 µs` on `85R/15W` churn due to $O(N)$ `memmove`; Prometheus/RocksDB-style **`BufferedFlatWindow`** cuts latency **`5.8x` to `2.12 µs` C++ (`4.97 µs` Java)** at `2x` transient merge RAM.
   - Cache-line B-Trees deliver smooth live reads + writes at **`1x` steady RAM**: **`absl::btree_map`** hits `14.93 µs` scans (`7.5x` vs. `std::map`) and **`2.24 µs` live `85R/15W`**, while pure Java 25 **`PrimitiveBPlusTree`** hits **`1.97 µs` scans (`56x` vs. `TreeMap`)** and trims `1M`-event heap by **`-70.8%`** (`31.13` vs. `106.51 MiB`, alongside `-XX:+UseCompactObjectHeaders` `JEP 519` trimming `TreeMap` **`-21.5%`** to `83.60 MiB` for free).
   - Two-sided `256B` payload trade-off: moving `256B` structs to an out-of-line slab speeds point lookups `1.77x` (`149.80 -> 84.46 ns`) yet slows `512`-row payload scans `18%` (`4.48 -> 5.30 µs`).
4. **Stage 3 — Redis `ZSET` Dual-Index, ASan Node-Split UAF & Chromium `.text` Size:**
   - Live AddressSanitizer (`live_iterator_invalidation_asan`) proves `absl::btree_map` leaf splits trigger `heap-use-after-free` inside `clear_and_delete()` when raw pointers/iterators are stored in a secondary `HashMap`, whereas Java's `TreeMap` throws `ConcurrentModificationException`.
   - Storing the 8-byte `tsKey` in a secondary `HashMap` for safe 2-step erase beats stable `std::map` iterators **`3.84x` in C++ (`1.73` vs. `6.65 µs`)** and **`11.18x` in Java 25 (`0.63` vs. `7.01 µs`)**.
   - Where Red-Black Trees still win: intrusive zero-allocation $O(1)$ unlink (`epoll`, Linux `rbtree`) and Chromium-style cold `.text` size (`std::map` **`79,816 B`** vs. `absl::btree_map` **`153,170 B`, `+91.9%`** across 12 cold map types).

---

## Reproduction Commands

```bash
# 1. Run C++20/23 GoogleTest (GCC & Clang) and Java 25 LTS JUnit 5 suites
bazel test -c opt --config=java25 \
  //common/ordered_maps:ordered_maps_test \
  //episodes/high_performance/20_trees_and_ordered_maps:java_ordered_map_test
CC=clang CXX=clang++ bazel test -c opt //common/ordered_maps:ordered_maps_test

# 2. Run official Google Benchmark suite & bare-metal workflow challenge modes
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:benchmark -- --benchmark_min_time=0.20s
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=macro_filter
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=envoy_maglev
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=window_scans
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=buffered_vs_live
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=dual_index_zset
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=fat_payload_fanout
bazel run -c opt //episodes/high_performance/20_trees_and_ordered_maps:challenge -- --mode=cmov_cache_vs_dram

# 3. Reproduce AddressSanitizer B-Tree node-split UAF & Chromium .text size probes
bazel run -c opt --copt=-fsanitize=address --linkopt=-fsanitize=address --copt=-g \
  //episodes/high_performance/20_trees_and_ordered_maps:live_iterator_invalidation_asan -- --mode=std_map
bazel run -c opt --copt=-fsanitize=address --linkopt=-fsanitize=address --copt=-g \
  //episodes/high_performance/20_trees_and_ordered_maps:live_iterator_invalidation_asan -- --mode=absl_btree

bazel build -c opt //episodes/high_performance/20_trees_and_ordered_maps:binary_size_probe_{std_map,soa_flat_map,boost_flat_map,absl_btree_map}
size bazel-bin/episodes/high_performance/20_trees_and_ordered_maps/binary_size_probe_{std_map,soa_flat_map,boost_flat_map,absl_btree_map}

# 4. Run Java 25 LTS macro suite & JEP 519 Compact Object Headers audit
bazel run -c opt --config=java25 //episodes/high_performance/20_trees_and_ordered_maps:java_ordered_map_forensics_compact -- --mode=macro_suite
bazel run -c opt --config=java25 //episodes/high_performance/20_trees_and_ordered_maps:java_ordered_map_forensics -- --mode=heap_isolated --engine=tree_map --keys=1000000
bazel run -c opt --config=java25 //episodes/high_performance/20_trees_and_ordered_maps:java_ordered_map_forensics_compact -- --mode=heap_isolated --engine=tree_map --keys=1000000

# 5. Run full end-to-end bare-metal forensic & Linux perf stat runner
./episodes/high_performance/20_trees_and_ordered_maps/run_ep20_forensics.sh
```
