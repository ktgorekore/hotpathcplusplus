#!/usr/bin/env bash
# Copyright 2026 Hot Path C++ Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# ==============================================================================
# Hot Path Engineering (@HotPathEng) — Episode 20 Macro Service Forensic Runner
# ==============================================================================
set -euo pipefail

EP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${EP_DIR}/../../.." && pwd)"
OUT_DIR="/tmp/ep20_telemetry"
mkdir -p "${OUT_DIR}" "${EP_DIR}/assembly"

cd "${REPO_ROOT}"

echo "=== [1/9] Verifying Google C++ & Java Style + GCC, Clang & Java 25 Unit Tests ==="
clang-format --dry-run --Werror -style=Google \
  "${REPO_ROOT}/common/ordered_maps/ordered_maps.h" \
  "${REPO_ROOT}/common/ordered_maps/ordered_maps_test.cc" \
  "${EP_DIR}/benchmark.cc" \
  "${EP_DIR}/challenge.cc" \
  "${EP_DIR}/live_iterator_invalidation_asan.cc" \
  "${EP_DIR}/binary_size_probe.cc" \
  "${EP_DIR}/godbolt_snippets.cc"

bazel run //tools:format_java -- --check

PKG="//episodes/high_performance/20_trees_and_ordered_maps"
CC=clang CXX=clang++ bazel test -c opt //common/ordered_maps:ordered_maps_test --test_output=errors
bazel test -c opt --config=java25 \
  //common/ordered_maps:ordered_maps_test \
  "${PKG}:java_ordered_map_test" \
  --test_output=errors

echo "=== [2/9] Building Optimized C++20/23 & Java 25 LTS Binaries ==="
bazel build -c opt --config=java25 //common/ordered_maps/... "${PKG}/..."

BIN_DIR="${REPO_ROOT}/bazel-bin/episodes/high_performance/20_trees_and_ordered_maps"
CHALLENGE="${BIN_DIR}/challenge"
BENCH="${BIN_DIR}/benchmark"
JAVA_BIN="${BIN_DIR}/java_ordered_map_forensics"
JAVA_COMPACT_BIN="${BIN_DIR}/java_ordered_map_forensics_compact"
PIN_CORE="taskset -c 0"

echo "=== [3/9] Capturing Dual-Compiler Intel Disassembly (assembly/godbolt_comparison.s) ==="
ASM_OUT="${EP_DIR}/assembly/godbolt_comparison.s"
cat <<'EOF' > "${ASM_OUT}"
# Copyright 2026 Hot Path C++ Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# ==============================================================================
# EPISODE 20: ORDERED MAPS FROM THE CPU UP — INTEL-SYNTAX DISASSEMBLY
# Source: episodes/high_performance/20_trees_and_ordered_maps/godbolt_snippets.cc
# Live Compiler Explorer (GCC 13 vs. Clang 18): https://godbolt.org/z/ffae7on1s
#   1. LookupStdMap          (dependent pointer chase through _Rb_tree_node)
#   2. LowerBoundBranchy     (std::lower_bound with data-dependent jb/jge)
#   3. LowerBoundBranchless  (GCC cmovb vs. Clang deliberate jb branch!)
#   4. BTreeNodeLinearScan   (256B intra-node sequential scan)
# ==============================================================================

# --- 1. GCC (-std=c++20 -O3 -march=native -masm=intel) ---
EOF
g++ -std=c++20 -O3 -march=native -Wall -Wextra -Wpessimizing-move -S -masm=intel \
  "${EP_DIR}/godbolt_snippets.cc" -o - >> "${ASM_OUT}"
cat <<'EOF' >> "${ASM_OUT}"

# --- 2. Clang (-std=c++20 -O3 -march=native -masm=intel) ---
EOF
clang++ -std=c++20 -O3 -march=native -Wall -Wextra -Wpessimizing-move -S -masm=intel \
  "${EP_DIR}/godbolt_snippets.cc" -o - >> "${ASM_OUT}"

echo "=== [4/9] Running C++20 Macro Reality Filter, Envoy Maglev & Window Scans ==="
{
  ${PIN_CORE} "${CHALLENGE}" --mode=macro_filter --iters=3
  echo ""
  ${PIN_CORE} "${CHALLENGE}" --mode=envoy_maglev --iters=3
  echo ""
  ${PIN_CORE} "${CHALLENGE}" --mode=window_scans --iters=3
} 2>&1 | tee "${OUT_DIR}/01_cpp_macro_filter_and_windows.txt"

echo "=== [5/9] Running C++20 Buffered Snapshot, Redis ZSET Dual-Index & Guardrail Checks ==="
{
  ${PIN_CORE} "${CHALLENGE}" --mode=buffered_vs_live --iters=3
  echo ""
  ${PIN_CORE} "${CHALLENGE}" --mode=dual_index_zset --iters=3
  echo ""
  ${PIN_CORE} "${CHALLENGE}" --mode=fat_payload_fanout --iters=3
  echo ""
  ${PIN_CORE} "${CHALLENGE}" --mode=cmov_cache_vs_dram --iters=3
} 2>&1 | tee "${OUT_DIR}/02_cpp_snapshots_dual_index_and_checks.txt"

echo "=== [6/9] Running Isolated C++ VmRSS & Java 25 LTS (Default vs. JEP 519) Memory Audits ==="
{
  echo "--- C++20 Isolated VmRSS (1,000,000 x 32B ScheduledEvent) ---"
  for ENG in std_map absl_btree soa_flat; do
    ${PIN_CORE} "${CHALLENGE}" --mode=rss_isolated --engine="${ENG}" --keys=1000000
  done
  echo ""
  echo "--- Java 25 LTS Default Object Headers (1,000,000 ScheduledEvent) ---"
  for ENG in tree_map array_list primitive_btree columnar_flat; do
    ${PIN_CORE} "${JAVA_BIN}" --mode=heap_isolated --engine="${ENG}" --keys=1000000
  done
  echo ""
  echo "--- Java 25 LTS JEP 519 Compact Object Headers (-XX:+UseCompactObjectHeaders) ---"
  for ENG in tree_map array_list primitive_btree columnar_flat; do
    ${PIN_CORE} "${JAVA_COMPACT_BIN}" --mode=heap_isolated --engine="${ENG}" --keys=1000000
  done
} 2>&1 | tee "${OUT_DIR}/03_cpp_and_java25_memory_audit.txt"

echo "=== [7/9] Running Java 25 LTS Macro Workflow Suite ==="
${PIN_CORE} "${JAVA_COMPACT_BIN}" --mode=macro_suite 2>&1 | tee "${OUT_DIR}/04_java25_macro_workflows.txt"

echo "=== [8/9] Running AddressSanitizer Stability Reproducer & Chromium .text Binary Size Probes ==="
bazel build -c opt --copt=-fsanitize=address --linkopt=-fsanitize=address --copt=-g \
  "${PKG}:live_iterator_invalidation_asan" >/dev/null 2>&1
ASAN_BIN="${BIN_DIR}/live_iterator_invalidation_asan"
{
  echo "--- [A] std::map (Strict Pointer Stability: Expected PASS) ---"
  "${ASAN_BIN}" --mode=std_map
  echo ""
  echo "--- [B] absl::btree_map (Node Split Invalidation: Expected ASan UAF) ---"
  set +e
  "${ASAN_BIN}" --mode=absl_btree 2>&1 | head -n 30
  echo "absl_btree exit_code=$?"
  echo ""
  echo "--- [C] SoaFlatMap (Vector Reallocation Invalidation: Expected ASan UAF) ---"
  "${ASAN_BIN}" --mode=soa_flat_map 2>&1 | head -n 30
  echo "soa_flat_map exit_code=$?"
  set -e
} 2>&1 | tee "${OUT_DIR}/05_asan_iterator_stability.txt"

bazel build -c opt --config=java25 "${PKG}/..." >/dev/null 2>&1
{
  echo "=== CHROMIUM-STYLE .text BINARY SIZE PROBE (12 Cold Map Instantiations, -O3) ==="
  size \
    "${BIN_DIR}/binary_size_probe_std_map" \
    "${BIN_DIR}/binary_size_probe_soa_flat_map" \
    "${BIN_DIR}/binary_size_probe_boost_flat_map" \
    "${BIN_DIR}/binary_size_probe_absl_btree_map"
} 2>&1 | tee "${OUT_DIR}/06_binary_size_probe.txt"

echo "=== [9/9] Running Linux perf stat PMU Counters & Google Benchmark Verification ==="
PERF_EVENTS="cycles,instructions,branches,branch-misses,cache-references,cache-misses,L1-dcache-load-misses,dTLB-load-misses"
{
  echo "--- perf stat: 2,048-Event Time-Window Aggregation on N=524,288 Aged Events (30,000 queries) ---"
  for ENG in std_map absl_btree soa_flat; do
    echo ">>> ENGINE=${ENG} (2,048-row window) <<<"
    perf stat -e "${PERF_EVENTS}" ${PIN_CORE} "${CHALLENGE}" \
      --mode=perf_workload --engine="${ENG}" --keys=524288 --ops=30000 2>&1
  done
} 2>&1 | tee "${OUT_DIR}/07_perf_pmu_counters.txt"

${PIN_CORE} "${BENCH}" --benchmark_min_time=0.2s 2>&1 | tee "${OUT_DIR}/08_google_benchmark.txt"

echo "=== Episode 20 Macro C++20/23 & Java 25 Forensics Complete (Logs in ${OUT_DIR}) ==="
