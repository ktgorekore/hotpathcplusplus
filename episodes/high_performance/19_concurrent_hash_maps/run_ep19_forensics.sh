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
# Hot Path Engineering (@HotPathEng) — Episode 19 Bare-Metal Forensic Runner
# ==============================================================================
set -euo pipefail

EP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${EP_DIR}/../../.." && pwd)"
OUT_DIR="/tmp/ep19_telemetry"
mkdir -p "${OUT_DIR}" "${EP_DIR}/assembly"

cd "${REPO_ROOT}"

echo "=== [1/8] Checking C++20 Formatting & Running GCC/Clang + Java 25 Unit Tests ==="
clang-format --dry-run --Werror -style=Google \
  "${REPO_ROOT}/common/concurrent_maps/concurrent_maps.h" \
  "${REPO_ROOT}/common/concurrent_maps/concurrent_maps_test.cc" \
  "${EP_DIR}/benchmark.cc" \
  "${EP_DIR}/challenge.cc" \
  "${EP_DIR}/live_concurrency_traps.cc" \
  "${EP_DIR}/live_unsafe_erase_tsan_repro.cc" \
  "${EP_DIR}/godbolt_snippets.cc"

PKG="//episodes/high_performance/19_concurrent_hash_maps"
bazel test -c opt --config=java25 \
  //common/concurrent_maps:concurrent_maps_test \
  "${PKG}:java_map_test" \
  --test_output=errors
CC=clang CXX=clang++ bazel test -c opt \
  //common/concurrent_maps:concurrent_maps_test \
  --test_output=errors

echo "=== [2/8] Building Optimized C++20 & Java 25 Binaries ==="
bazel build -c opt --config=java25 "${PKG}/..."

BIN_DIR="${REPO_ROOT}/bazel-bin/episodes/high_performance/19_concurrent_hash_maps"
CPP_CHALLENGE="${BIN_DIR}/challenge"
CPP_BENCH="${BIN_DIR}/benchmark"
CPP_TRAPS="${BIN_DIR}/live_concurrency_traps"
JAVA_BIN="${BIN_DIR}/java_map_forensics"
JAVA_COMPACT_BIN="${BIN_DIR}/java_map_forensics_compact"

PIN_16_PHYS="taskset -c 0-15"

echo "=== [3/8] Capturing Dual-Compiler Intel Disassembly (assembly/godbolt_comparison.s) ==="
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
# EPISODE 19: CONCURRENT HASH MAPS ON 16 CORES — INTEL-SYNTAX DISASSEMBLY
# Live Compiler Explorer Permalink: https://godbolt.org/z/48Yq3h8vM
# Source: episodes/high_performance/19_concurrent_hash_maps/godbolt_snippets.cc
#   1. LookupWithGroupRwSpinlock (lock cmpxchg + lock dec RFO writes)
#   2. LookupWithHazardSlot (TLS hazard store + MESI Shared 'mov' reads, 0 lock)
#   3. LookupShardPerCoreLocal (zero-atomic private partition lookup)
# ==============================================================================

# --- 1. GCC 13.3.0 (-std=c++20 -O3 -march=native -masm=intel) ---
EOF
g++ -std=c++20 -O3 -march=native -Wall -Wextra -Wpessimizing-move -S -masm=intel \
  "${EP_DIR}/godbolt_snippets.cc" -o - >> "${ASM_OUT}"
cat <<'EOF' >> "${ASM_OUT}"

# --- 2. Clang 18.1.3 (-std=c++20 -O3 -march=native -masm=intel) ---
EOF
clang++ -std=c++20 -O3 -march=native -Wall -Wextra -Wpessimizing-move -S -masm=intel \
  "${EP_DIR}/godbolt_snippets.cc" -o - >> "${ASM_OUT}"

echo "=== [4/8] Running C++20 Story 1 Scaling, Hash Control & Split-Ordered Interning ==="
"${CPP_CHALLENGE}" --mode=story1_scaling --keys=524288 --ops_per_thread=250000 --iters=3 \
  2>&1 | tee "${OUT_DIR}/01_cpp_story1_scaling.txt"

{
  "${CPP_CHALLENGE}" --mode=story1_hash_control --keys=524288 --ops_per_thread=250000 --iters=3
  "${CPP_CHALLENGE}" --mode=story1_intern_append --keys=524288 --ops_per_thread=250000 --iters=3
} 2>&1 | tee "${OUT_DIR}/02_cpp_story1_controls.txt"

echo "=== [5/8] Running C++20 Story 2 Session Churn, 256B, Resize Tail & 32T Oversubscription ==="
{
  "${CPP_CHALLENGE}" --mode=story2_churn --keys=524288 --ops_per_thread=250000 --iters=3
  "${CPP_CHALLENGE}" --mode=story2_large256b --keys=524288 --ops_per_thread=250000 --iters=3
  "${CPP_CHALLENGE}" --mode=story2_resize_tail
  "${CPP_CHALLENGE}" --mode=story2_oversubscribe32t --keys=524288 --ops_per_thread=200000 --iters=3
} 2>&1 | tee "${OUT_DIR}/03_cpp_story2_churn.txt"

echo "=== [6/8] Running C++20 Story 3 Shared-Nothing, Isolated VmRSS, Traps & Google Benchmark ==="
"${CPP_CHALLENGE}" --mode=story3_shared_nothing --keys=524288 --ops_per_thread=250000 --iters=3 \
  2>&1 | tee "${OUT_DIR}/04_cpp_story3_shared_nothing.txt"

{
  for ENG in std_umap sharded256_absl tbb_chm boost_flat boost_node folly_bucket folly_simd shard_per_core; do
    "${CPP_CHALLENGE}" --mode=rss_isolated --engine="${ENG}" --keys=1000000
  done
} 2>&1 | tee "${OUT_DIR}/05_cpp_rss_isolated.txt"

{
  echo "--- TBB Two-Accessor Deadlock vs Ordered Fix vs Boost visit ---"
  "${CPP_TRAPS}" --mode=all --timeout_ms=350
} 2>&1 | tee "${OUT_DIR}/06_live_traps_output.txt"

bazel build -c opt --copt=-fsanitize=thread --linkopt=-fsanitize=thread --copt=-g \
  "${PKG}:live_unsafe_erase_tsan_repro" >/dev/null 2>&1
{
  echo ""
  echo "--- ThreadSanitizer Runtime Report on tbb::concurrent_unordered_map::unsafe_erase ---"
  setarch x86_64 -R "${BIN_DIR}/live_unsafe_erase_tsan_repro" 2>&1 | head -n 35 || true
} 2>&1 | tee -a "${OUT_DIR}/06_live_traps_output.txt"

# Rebuild opt binaries after TSan invocation so bazel-bin points to non-TSan opt
bazel build -c opt --config=java25 "${PKG}/..."

"${CPP_BENCH}" --benchmark_min_time=0.20s \
  2>&1 | tee "${OUT_DIR}/07_google_benchmark.txt"

echo "=== [7/8] Running Java 25 LTS ConcurrentHashMap Suite & JEP 519 Memory Audit ==="
${PIN_16_PHYS} "${JAVA_BIN}" --mode=all --keys=524288 --ops_per_thread=250000 --iters=3 \
  2>&1 | tee "${OUT_DIR}/08_java25_full.txt"

{
  ${PIN_16_PHYS} "${JAVA_BIN}" --mode=mem_audit --label=java25_default_headers --keys=1000000
  ${PIN_16_PHYS} "${JAVA_COMPACT_BIN}" --mode=mem_audit --label=java25_compact_jep519 --keys=1000000
} 2>&1 | tee "${OUT_DIR}/09_java25_mem_audit.txt"

echo "=== [8/8] Capturing Unmultiplexed Zen 4 16-Core perf stat Hardware Telemetry ==="
{
  for WL in s1_viral s1_zipf s2_churn; do
    echo "==================== WORKLOAD: ${WL} ===================="
    for ENG in absl_shared_mtx sharded256_absl tbb_chm boost_flat folly_simd shard_per_core; do
      if [[ "${WL}" != "s2_churn" && "${ENG}" == "shard_per_core" ]]; then
        continue
      fi
      if [[ "${WL}" == "s2_churn" && "${ENG}" == "absl_shared_mtx" ]]; then
        continue
      fi
      echo "--- [C++ ${ENG} | ${WL}] Pass A (Core IPC, LLC & Context Switches) ---"
      perf stat -e cycles,instructions,cache-references,cache-misses,context-switches \
        "${CPP_CHALLENGE}" --mode=perf_single --engine="${ENG}" --workload="${WL}" \
        --keys=524288 --ops_per_thread=2097152 2>&1
      echo "--- [C++ ${ENG} | ${WL}] Pass B (dTLB & L1D Cache) ---"
      perf stat -e dTLB-loads,dTLB-load-misses,L1-dcache-loads,L1-dcache-load-misses \
        "${CPP_CHALLENGE}" --mode=perf_single --engine="${ENG}" --workload="${WL}" \
        --keys=524288 --ops_per_thread=2097152 2>&1
    done
    echo "--- [Java 25 CHM | ${WL}] Pass A (Core IPC, LLC & Context Switches) ---"
    perf stat -e cycles,instructions,cache-references,cache-misses,context-switches \
      ${PIN_16_PHYS} "${JAVA_BIN}" --mode=perf_single --workload="${WL}" \
      --keys=524288 --ops_per_thread=2097152 2>&1
    echo "--- [Java 25 CHM | ${WL}] Pass B (dTLB & L1D Cache) ---"
    perf stat -e dTLB-loads,dTLB-load-misses,L1-dcache-loads,L1-dcache-load-misses \
      ${PIN_16_PHYS} "${JAVA_BIN}" --mode=perf_single --workload="${WL}" \
      --keys=524288 --ops_per_thread=2097152 2>&1
  done
} 2>&1 | tee "${OUT_DIR}/10_perf_stat_16t.txt"

echo "=== Episode 19 Bare-Metal Forensics Complete! Logs archived in ${OUT_DIR} ==="
