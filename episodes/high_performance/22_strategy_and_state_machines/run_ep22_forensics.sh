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
# Hot Path Engineering — Episode 22 Production Scale Forensics Runner
#   - 4,194,304 Active Concurrent PaymentIntents Across 1,024 Work Slices
#   - Real 64-bit intent_id Hash-Table Lookup on Every Event
#   - 16,777,216 Interleaved Lifecycle Events Across 16 Physical Zen 4 Cores
#   - 2,097,152 Live Checkout Gateway Requests (Macro Budget Verification)
#   - Java 25 LTS G1GC Default, JEP 519 Compact Headers G1GC, & JEP 519 ZGC
#   - Non-Multiplexed Linux perf stat Hardware PMU Forensics (1-Core & 16-Core)
# ==============================================================================
set -euo pipefail

EP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${EP_DIR}/../../.." && pwd)"
OUT_DIR="${EP_DIR}/telemetry"
mkdir -p "${OUT_DIR}" "${EP_DIR}/assembly"

cd "${REPO_ROOT}"

echo "=== [1/6] Formatting Check & Clang 18, GCC 13, and Java 25 LTS Unit Tests ==="
clang-format --dry-run --Werror -style=Google \
  "${REPO_ROOT}/common/payment_orchestrator/payment_orchestrator.h" \
  "${REPO_ROOT}/common/payment_orchestrator/payment_rail_rules.h" \
  "${REPO_ROOT}/common/payment_orchestrator/payment_rail_plugins.cc" \
  "${REPO_ROOT}/common/payment_orchestrator/payment_gof_states.cc" \
  "${REPO_ROOT}/common/payment_orchestrator/payment_orchestrator.cc" \
  "${REPO_ROOT}/common/payment_orchestrator/payment_orchestrator_test.cc" \
  "${EP_DIR}/benchmark.cc"

bazel run //tools:format_java -- --check "${EP_DIR}"
CC=clang CXX=clang++ bazel test -c opt //common/payment_orchestrator:payment_orchestrator_test --test_output=errors
bazel test -c opt --config=java25 \
  //common/payment_orchestrator:payment_orchestrator_test \
  //episodes/high_performance/22_strategy_and_state_machines:java_payment_orchestrator_test \
  --test_output=errors

echo "=== [2/6] Capturing Real Production Archive Disassembly (Clang 18 & GCC 13) ==="
ASM_OUT="${EP_DIR}/assembly/godbolt_comparison.s"
PLUGINS_LIB="bazel-bin/common/payment_orchestrator/libpayment_rail_plugins.a"
GOF_LIB="bazel-bin/common/payment_orchestrator/libpayment_gof_states.a"
ENGINE_LIB="bazel-bin/common/payment_orchestrator/libpayment_orchestrator.a"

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
# EPISODE 22: STRATEGY VS. STATE MACHINES — PRODUCTION ARCHIVE DISASSEMBLY
# Disassembled directly from Bazel `-c opt` production libraries:
#   - libpayment_rail_plugins.a
#   - libpayment_gof_states.a
#   - libpayment_orchestrator.a
# ==============================================================================

# --- 1. Clang 18.1.3 Bazel `-c opt` Production Archive Disassembly ---
EOF

CC=clang CXX=clang++ bazel build -c opt \
  //common/payment_orchestrator:payment_rail_plugins \
  //common/payment_orchestrator:payment_gof_states \
  //common/payment_orchestrator:payment_orchestrator
objdump -d -M intel --demangle --no-show-raw-insn "${PLUGINS_LIB}" "${GOF_LIB}" "${ENGINE_LIB}" >> "${ASM_OUT}"

cat <<'EOF' >> "${ASM_OUT}"

# --- 2. GCC 13.3.0 Bazel `-c opt` Production Archive Disassembly ---
EOF

bazel build -c opt --config=java25 \
  //common/payment_orchestrator/... \
  //episodes/high_performance/22_strategy_and_state_machines/...
objdump -d -M intel --demangle --no-show-raw-insn "${PLUGINS_LIB}" "${GOF_LIB}" "${ENGINE_LIB}" >> "${ASM_OUT}"

BENCH="${REPO_ROOT}/bazel-bin/episodes/high_performance/22_strategy_and_state_machines/benchmark"
JAVA_BIN="${REPO_ROOT}/bazel-bin/episodes/high_performance/22_strategy_and_state_machines/java_payment_forensics"
JAVA_COMPACT_BIN="${REPO_ROOT}/bazel-bin/episodes/high_performance/22_strategy_and_state_machines/java_payment_forensics_compact"
JAVA_ZGC_BIN="${REPO_ROOT}/bazel-bin/episodes/high_performance/22_strategy_and_state_machines/java_payment_forensics_zgc"
PIN_16CORE="taskset -c 0-15"
PIN_1CORE="taskset -c 0"

rm -f "${OUT_DIR}"/01_*.txt "${OUT_DIR}"/01_*.json "${OUT_DIR}"/02_*.txt "${OUT_DIR}"/03_*.txt

echo "=== [3/6] Running C++20 16-Core Production Google Benchmark Suite (7 Repetitions) ==="
${PIN_16CORE} "${BENCH}" \
  --benchmark_filter="^(BM_Scale16M_16Core_|BM_Gateway2M_16Core_)" \
  --benchmark_min_time=0.35s \
  --benchmark_repetitions=7 \
  --benchmark_report_aggregates_only=true \
  --benchmark_out="${OUT_DIR}/01_cpp_16core_benchmark.json" \
  --benchmark_out_format=json 2>&1 | tee "${OUT_DIR}/01_cpp_google_benchmark.txt"

echo "=== [4/6] Running C++20 1-Core Scaling Baseline Suite (3 Repetitions) ==="
${PIN_1CORE} "${BENCH}" \
  --benchmark_filter="^BM_Scale16M_1Core_" \
  --benchmark_min_time=1x \
  --benchmark_repetitions=3 \
  --benchmark_report_aggregates_only=true \
  --benchmark_out="${OUT_DIR}/01_cpp_1core_benchmark.json" \
  --benchmark_out_format=json 2>&1 | tee -a "${OUT_DIR}/01_cpp_google_benchmark.txt"

echo "=== [5/6] Running Java 25 LTS 16-Core Forensics (G1GC Default, JEP 519 G1GC, JEP 519 ZGC) ==="
{
  echo "--- Java 25 LTS (Default Object Headers, G1GC, -Xms6g -Xmx6g, 16 Physical Cores) ---"
  ${PIN_16CORE} "${JAVA_BIN}"
  echo ""
  echo "--- Java 25 LTS (JEP 519 Compact Object Headers + G1GC, -Xms6g -Xmx6g, 16 Physical Cores) ---"
  ${PIN_16CORE} "${JAVA_COMPACT_BIN}"
  echo ""
  echo "--- Java 25 LTS (JEP 519 Compact Object Headers + Generational ZGC, -Xms6g -Xmx6g, 16 Physical Cores) ---"
  ${PIN_16CORE} "${JAVA_ZGC_BIN}"
} 2>&1 | tee "${OUT_DIR}/02_java25_macro_stories.txt"

echo "=== [6/6] Running Non-Multiplexed Linux perf stat Hardware PMU Forensics ==="
PERF_CORE_EVENTS="cycles,instructions,branches,branch-misses,cache-references"
PERF_MEM_EVENTS="cycles,instructions,cache-references,cache-misses,dTLB-load-misses"
{
  echo "=== PERF STAT 1-CORE PMU FORENSICS (4.19M ACTIVE INTENTS, 16.78M LIFECYCLE EVENTS) ==="
  for BM_NAME in \
    "BM_Scale16M_1Core_Stage1_FlagBased/real_time" \
    "BM_Scale16M_1Core_Stage2A_StatefulGoF/real_time" \
    "BM_Scale16M_1Core_Stage2B_FlyweightGoF/real_time" \
    "BM_Scale16M_1Core_Stage3_OpenStrategy_ClosedVariant/real_time" \
    "BM_Scale16M_1Core_Stage4A_StaticConceptStrategy/real_time" \
    "BM_Scale16M_1Core_Stage4B_BatchedOpenStrategy/real_time"; do
    echo ">>> 1-CORE [CACHE & dTLB PMU] ${BM_NAME} <<<"
    perf stat -e "${PERF_MEM_EVENTS}" ${PIN_1CORE} "${BENCH}" \
      --benchmark_filter="^${BM_NAME}\$" --benchmark_min_time=1x --benchmark_repetitions=1 2>&1
    echo ">>> 1-CORE [CORE & BRANCH PMU] ${BM_NAME} <<<"
    perf stat -e "${PERF_CORE_EVENTS}" ${PIN_1CORE} "${BENCH}" \
      --benchmark_filter="^${BM_NAME}\$" --benchmark_min_time=1x --benchmark_repetitions=1 2>&1
  done

  echo ""
  echo "=== PERF STAT 16-CORE PMU FORENSICS (4.19M INTENTS, 16.78M EVENTS, 16 CORES, 5 WAVES) ==="
  for BM_NAME in \
    "BM_Scale16M_16Core_Stage1_FlagBased/real_time" \
    "BM_Scale16M_16Core_Stage2A_StatefulGoF/real_time" \
    "BM_Scale16M_16Core_Stage2B_FlyweightGoF/real_time" \
    "BM_Scale16M_16Core_Stage3_OpenStrategy_ClosedVariant/real_time" \
    "BM_Scale16M_16Core_Stage4A_ClosedVariantStrategy/real_time" \
    "BM_Scale16M_16Core_Stage4A_StaticConceptStrategy/real_time" \
    "BM_Scale16M_16Core_Stage4B_BatchedOpenStrategy/real_time"; do
    echo ">>> 16-CORE [CACHE & dTLB PMU] ${BM_NAME} <<<"
    perf stat -e "${PERF_MEM_EVENTS}" ${PIN_16CORE} "${BENCH}" \
      --benchmark_filter="^${BM_NAME}\$" --benchmark_min_time=5x --benchmark_repetitions=1 2>&1
    echo ">>> 16-CORE [CORE & BRANCH PMU] ${BM_NAME} <<<"
    perf stat -e "${PERF_CORE_EVENTS}" ${PIN_16CORE} "${BENCH}" \
      --benchmark_filter="^${BM_NAME}\$" --benchmark_min_time=5x --benchmark_repetitions=1 2>&1
  done
} 2>&1 | tee "${OUT_DIR}/03_perf_stat_pmu.txt"

echo "=== Episode 22 Production Scale & PMU Forensics Complete ==="
