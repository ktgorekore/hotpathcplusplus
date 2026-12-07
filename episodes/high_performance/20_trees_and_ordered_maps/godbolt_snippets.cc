// Copyright 2026 Hot Path C++ Authors
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

/**
 * @file godbolt_snippets.cc
 * @brief Self-contained Compiler Explorer (Godbolt) comparison functions for
 *        Episode 20: Red-Black Tree pointer chase vs. branchy std::lower_bound
 *        vs. branchless cmov lower_bound vs. B-Tree 256B node linear scan.
 *
 * Compile flags: -std=c++20 -O3 -march=native -masm=intel
 */

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <map>

namespace hotpath::episode20::godbolt {

/**
 * @brief 1. Pointer-chasing lower_bound inside std::map (Red-Black Tree).
 *
 * Notice the dependent pointer load inside the loop (`mov rax, [rax+16/24]`):
 * the CPU cannot know the next node's address until DRAM returns the current
 * node, serializing cache misses one hop at a time.
 *
 * @param ring Ordered std::map ring.
 * @param target 64-bit lookup key.
 * @return Mapped endpoint value, or 0 if not found.
 */
uint64_t LookupStdMap(const std::map<uint64_t, uint64_t>& ring,
                      uint64_t target) noexcept {
  auto it = ring.lower_bound(target);
  return it != ring.end() ? it->second : 0;
}

/**
 * @brief 2. Classic branchy std::lower_bound on a contiguous key array.
 *
 * Compiles to a conditional jump (`jb`/`jge`) on every binary-search split.
 * Random keys look like a 50/50 coin flip to the branch predictor—paying
 * ~15-cycle pipeline flushes in cache, yet allowing speculative prefetch in
 * DRAM.
 *
 * @param keys Pointer to sorted 64-bit keys.
 * @param n Number of keys.
 * @param target 64-bit lookup key.
 * @return Index of first key >= target.
 */
size_t LowerBoundBranchy(const uint64_t* keys, size_t n,
                         uint64_t target) noexcept {
  const uint64_t* it = std::lower_bound(keys, keys + n, target);
  return static_cast<size_t>(it - keys);
}

/**
 * @brief 3. Branchless cmov lower_bound on a contiguous key array.
 *
 * Compiles to `cmp` + `cmovb`/`cmovae` with zero data-dependent branches inside
 * the search loop—eliminating branch mispredictions when the key array fits in
 * L1/L2/L3 cache, while creating a serial address chain when spilled to DRAM.
 *
 * @param keys Pointer to sorted 64-bit keys.
 * @param n Number of keys.
 * @param target 64-bit lookup key.
 * @return Index of first key >= target.
 */
size_t LowerBoundBranchless(const uint64_t* keys, size_t n,
                            uint64_t target) noexcept {
  if (n == 0) return 0;
  const uint64_t* base = keys;
  size_t len = n;
  while (len > 1) {
    const size_t half = len >> 1;
    base += (base[half] < target) ? half : 0;
    len -= half;
  }
  base += (*base < target) ? 1 : 0;
  return static_cast<size_t>(base - keys);
}

/**
 * @brief 4. Cache-line B-Tree intra-node linear scan (Abseil 256B node model).
 *
 * Inside a 256-byte node (4 contiguous cache lines, ~15–30 sorted keys),
 * Abseil's `prefers_linear_node_search` chooses a straight sequential scan over
 * binary search for integer keys, avoiding unpredictable intra-node jumps.
 *
 * @param node_keys Pointer to sorted keys inside one 256B B-Tree node.
 * @param count Active slot count in this node (typically <= 30).
 * @param target 64-bit lookup key.
 * @return Slot index of first key >= target.
 */
size_t BTreeNodeLinearScan(const uint64_t* node_keys, size_t count,
                           uint64_t target) noexcept {
  size_t i = 0;
  while (i < count && node_keys[i] < target) {
    ++i;
  }
  return i;
}

}  // namespace hotpath::episode20::godbolt
