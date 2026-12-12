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
# Hot Path Engineering — Episode 21 Production Scale Forensics Runner
#   - 8,388,608 Spans (~1.75-2.0 GB Live RAM + ~1.0+ GB Requested RAM/wave)
#   - 4,194,304 W3C traceparent Wire Frames (~0.72 GB Wire Text)
#   - Pinned to 16 Physical Zen 4 Cores (CPUs 0-15)
# ==============================================================================
set -euo pipefail

EP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${EP_DIR}/../../.." && pwd)"
OUT_DIR="${EP_DIR}/telemetry"
mkdir -p "${OUT_DIR}" "${EP_DIR}/assembly"

cd "${REPO_ROOT}"

echo "=== [1/5] Formatting Check & Clang 18, GCC 13, and Java 25 LTS Unit Tests ==="
clang-format --dry-run --Werror -style=Google \
  "${REPO_ROOT}/common/modular_telemetry/modular_telemetry.h" \
  "${REPO_ROOT}/common/modular_telemetry/modular_telemetry_plugins.cc" \
  "${REPO_ROOT}/common/modular_telemetry/modular_telemetry_engine.cc" \
  "${REPO_ROOT}/common/modular_telemetry/modular_telemetry_test.cc" \
  "${EP_DIR}/benchmark.cc"

CC=clang CXX=clang++ bazel test -c opt //common/modular_telemetry:modular_telemetry_test --test_output=errors
bazel test -c opt --config=java25 \
  //common/modular_telemetry:modular_telemetry_test \
  //episodes/high_performance/21_clean_architecture_without_tax:java_modular_telemetry_test \
  --test_output=errors

echo "=== [2/5] Capturing Real Production Archive Disassembly (Clang 18 & GCC 13) ==="
ASM_OUT="${EP_DIR}/assembly/godbolt_comparison.s"
PLUGINS_LIB="bazel-bin/common/modular_telemetry/libmodular_telemetry_plugins.a"
ENGINE_LIB="bazel-bin/common/modular_telemetry/libmodular_telemetry.a"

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
# EPISODE 21: MODULAR SOFTWARE WITHOUT THE PERFORMANCE TAX — INTEL DISASSEMBLY
# Disassembled directly from Bazel `-c opt` production archives:
#   - libmodular_telemetry_plugins.a
#   - libmodular_telemetry.a
# Live Compiler Explorer (GCC 13.2 vs. Clang 18.1): https://godbolt.org/z/aPd9znWfK
# ==============================================================================

# --- 1. Clang 18.1.3 Bazel `-c opt` Production Archive Disassembly ---
EOF

CC=clang CXX=clang++ bazel build -c opt \
  //common/modular_telemetry:modular_telemetry_plugins \
  //common/modular_telemetry:modular_telemetry
objdump -d -M intel --demangle --no-show-raw-insn "${PLUGINS_LIB}" "${ENGINE_LIB}" >> "${ASM_OUT}"

cat <<'EOF' >> "${ASM_OUT}"

# --- 2. GCC 13.3.0 Bazel `-c opt` Production Archive Disassembly ---
EOF

bazel build -c opt --config=java25 \
  //common/modular_telemetry/... \
  //episodes/high_performance/21_clean_architecture_without_tax/...
objdump -d -M intel --demangle --no-show-raw-insn "${PLUGINS_LIB}" "${ENGINE_LIB}" >> "${ASM_OUT}"

BENCH="${REPO_ROOT}/bazel-bin/episodes/high_performance/21_clean_architecture_without_tax/benchmark"
JAVA_BIN="${REPO_ROOT}/bazel-bin/episodes/high_performance/21_clean_architecture_without_tax/java_modular_telemetry_forensics"
JAVA_COMPACT_BIN="${REPO_ROOT}/bazel-bin/episodes/high_performance/21_clean_architecture_without_tax/java_modular_telemetry_forensics_compact"
PIN_16CORE="taskset -c 0-15"
PIN_1CORE="taskset -c 0"

rm -f "${OUT_DIR}"/01_*.txt "${OUT_DIR}"/02_*.txt "${OUT_DIR}"/03_*.txt

echo "=== [3/5] Running C++20 16-Core Multi-GB Google Benchmark Suite (5 Repetitions) ==="
${PIN_16CORE} "${BENCH}" \
  --benchmark_min_time=0.35s \
  --benchmark_repetitions=5 \
  --benchmark_report_aggregates_only=true 2>&1 | tee "${OUT_DIR}/01_cpp_google_benchmark.txt"

echo "=== [4/5] Running Java 25 LTS 16-Core Multi-GB Scale Suite (Default & JEP 519) ==="
{
  echo "--- Java 25 LTS (Default Object Headers, -Xms6g -Xmx6g, 16 Physical Cores) ---"
  ${PIN_16CORE} "${JAVA_BIN}"
  echo ""
  echo "--- Java 25 LTS (JEP 519 Compact Object Headers: -XX:+UseCompactObjectHeaders, 16 Physical Cores) ---"
  ${PIN_16CORE} "${JAVA_COMPACT_BIN}"
} 2>&1 | tee "${OUT_DIR}/02_java25_macro_stories.txt"

echo "=== [5/5] Running Linux perf stat Hardware PMU Forensics at Multi-GB Scale ==="
PERF_CORE_EVENTS="cycles,instructions,branches,branch-misses,cache-references"
PERF_MEM_EVENTS="cycles,instructions,cache-references,cache-misses,dTLB-load-misses"
{
  echo "=== PERF STAT MULTI-GB DRAM & TLB FORENSICS (8.39M SPANS = 1.76 GB ROW vs 0.72 GB COLUMNAR) ==="
  for BM_NAME in \
    "BM_Scale8M_1Core_ValueDto" \
    "BM_Scale8M_1Core_BorrowedView" \
    "BM_Scale8M_1Core_ColumnarBatch1024"; do
    echo ">>> 8.39M SPANS [CACHE & dTLB PMU] ${BM_NAME} <<<"
    perf stat -e "${PERF_MEM_EVENTS}" ${PIN_1CORE} "${BENCH}" \
      --benchmark_filter="^${BM_NAME}\$" --benchmark_min_time=0.8s 2>&1
    echo ">>> 8.39M SPANS [CORE & BRANCH PMU] ${BM_NAME} <<<"
    perf stat -e "${PERF_CORE_EVENTS}" ${PIN_1CORE} "${BENCH}" \
      --benchmark_filter="^${BM_NAME}\$" --benchmark_min_time=0.8s 2>&1
  done

  echo ""
  echo "=== PERF STAT 16-CORE W3C WIRE INGRESS (4.19M FRAMES @ 5% REJECTS = 209,716 REJECTS/WAVE) ==="
  for BM_NAME in \
    "BM_Scale4M_16Core_WireExceptions/500/real_time" \
    "BM_Scale4M_16Core_WireAbseilStatusOr/500/real_time" \
    "BM_Scale4M_16Core_WireExpected/500/real_time" \
    "BM_Scale4M_16Core_WireBatchCollector/500/real_time"; do
    echo ">>> 16-CORE W3C INGRESS [CORE PMU, 5% REJECTS] ${BM_NAME} <<<"
    perf stat -e "${PERF_CORE_EVENTS}" ${PIN_16CORE} "${BENCH}" \
      --benchmark_filter="^${BM_NAME}\$" --benchmark_min_time=0.8s 2>&1
  done
} 2>&1 | tee "${OUT_DIR}/03_perf_stat_pmu.txt"

echo "=== Episode 21 Multi-Million-Task & Multi-GB Scale Forensics Complete ==="
