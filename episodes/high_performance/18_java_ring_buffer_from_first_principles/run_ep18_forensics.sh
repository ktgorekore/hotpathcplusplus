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
# Hot Path Engineering (@HotPathEng) — Episode 18 Bare-Metal Forensic Runner
# ==============================================================================

set -euo pipefail

EP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${EP_DIR}/../../.." && pwd)"
PKG="//episodes/high_performance/18_java_ring_buffer_from_first_principles"
OUT_DIR="/tmp/ep18_telemetry"
mkdir -p "${OUT_DIR}"

echo "=== [1/6] Building & Testing Episode 18 (Java 25 LTS + C++20) ==="
cd "${REPO_ROOT}"
bazel test -c opt --config=java25 \
  //common/java_ring_buffer:cpp_ring_parity_test \
  "${PKG}:java_ring_test"
bazel build -c opt --config=java25 "${PKG}/..."

BIN_DIR="${REPO_ROOT}/bazel-bin/episodes/high_performance/18_java_ring_buffer_from_first_principles"
JAVA_BIN="${BIN_DIR}/java_ring_forensics"
JAVA_COMPACT_BIN="${BIN_DIR}/java_ring_forensics_compact_headers"
JAVA_ZGC_BIN="${BIN_DIR}/java_ring_forensics_zgc"
CPP_PARITY_BIN="${BIN_DIR}/cpp_ring_parity"
CPP_BENCH_BIN="${BIN_DIR}/benchmark"
CPP_IPC_BIN="${BIN_DIR}/cpp_ipc_consumer"

# Pin 1P->3C / 1P->1C stages to CCD 0 physical cores (CPUs 0-7, shared 32 MiB L3:0).
# Pin multi-producer 8P->3C / 4P->4C scaling to all 16 physical Zen 4 cores (CPUs 0-15).
PIN_CCD0="taskset -c 0-7"
PIN_ALL_PHYS="taskset -c 0-15"
PIN_CROSS_CCD="taskset -c 0,1,8,9"

echo "=== [2/6] Running Java 25 Full Progression, Ablation, Arena, Magic Mirror, Industrial & Latency (Pinned CCD 0) ==="
{
  ${PIN_CCD0} "${JAVA_BIN}" --mode=all --events=10000000
  ${PIN_ALL_PHYS} "${JAVA_BIN}" --mode=mpmc --events=8000000
} | tee "${OUT_DIR}/java25_g1gc_full.txt"

echo "=== [2b/6] Isolated Monomorphic JVM Arena Audit (SHARED vs. AUTO vs. GLOBAL, Pinned CCD 0) ==="
{
  for AM in SHARED AUTO GLOBAL; do
    ${PIN_CCD0} "${JAVA_BIN}" --mode=arena_single --arena="${AM}" --events=20000000
  done
} | tee "${OUT_DIR}/java25_arena_monomorphic.txt"

echo "=== [2c/6] Dual-CCD Topology Check: Single-CCD L3 (CPUs 0-7) vs. Cross-CCD Infinity Fabric (CPUs 0,1,8,9) ==="
{
  echo "--- Single-CCD (CPUs 0-7, shared L3:0) ---"
  ${PIN_CCD0} "${JAVA_BIN}" --mode=magic_mirror --events=5000000
  echo "--- Cross-CCD (CPUs 0,1 on CCD0 + CPUs 8,9 on CCD1) ---"
  ${PIN_CROSS_CCD} "${JAVA_BIN}" --mode=magic_mirror --events=5000000
} | tee "${OUT_DIR}/java25_ccd_topology.txt"

echo "=== [3/6] Running Java 25 Compact Object Headers (JEP 519) & Generational ZGC Comparison (Pinned CCD 0) ==="
${PIN_CCD0} "${JAVA_COMPACT_BIN}" --mode=progression --events=10000000 | tee "${OUT_DIR}/java25_compact_headers.txt"
${PIN_CCD0} "${JAVA_ZGC_BIN}" --mode=latency | tee "${OUT_DIR}/java25_zgc_latency.txt"

echo "=== [4/6] Running C++20 Bare-Metal Parity & Google Benchmark (Pinned CCD 0) ==="
${PIN_CCD0} "${CPP_PARITY_BIN}" --events=10000000 --batch=64 | tee "${OUT_DIR}/cpp20_parity.txt"
${PIN_CCD0} "${CPP_BENCH_BIN}" | tee "${OUT_DIR}/cpp20_gbench.txt"

echo "=== [5/6] Running Live Cross-Process Java 25 -> C++20 + Java 25 Zero-Copy IPC Demo (Pinned CCD 0) ==="
{
  echo "--- Cross-Language IPC Run A: 5,000,000 x 512B frames (Java 25 Producer -> 1 C++20 Sink + 1 Java 25 Sink) ---"
  SHM_A="/hotpath_ep18_ipc_512"
  ${PIN_CCD0} "${JAVA_BIN}" --mode=ipc_producer --shm="${SHM_A}" --events=5000000 --payload=480 --sinks=2 --batch=64 > "${OUT_DIR}/ipc_prod_a.log" 2>&1 &
  PROD_PID=$!
  for _ in $(seq 1 100); do
    if grep -q "IPC_READY" "${OUT_DIR}/ipc_prod_a.log" 2>/dev/null; then break; fi
    sleep 0.05
  done
  ${PIN_CCD0} "${CPP_IPC_BIN}" --shm="${SHM_A}" --batch=64 > "${OUT_DIR}/ipc_cpp_a.log" 2>&1 &
  CPP_PID=$!
  ${PIN_CCD0} "${JAVA_BIN}" --mode=ipc_consumer --shm="${SHM_A}" --batch=64 > "${OUT_DIR}/ipc_java_a.log" 2>&1 &
  JAVA_CONS_PID=$!
  wait "${CPP_PID}"
  wait "${JAVA_CONS_PID}"
  wait "${PROD_PID}"
  cat "${OUT_DIR}/ipc_prod_a.log" "${OUT_DIR}/ipc_cpp_a.log" "${OUT_DIR}/ipc_java_a.log"

  echo ""
  echo "--- Cross-Language IPC Run B: 1,000,000 x 4,096B frames (Java 25 Producer -> C++20 Sink) ---"
  SHM_B="/hotpath_ep18_ipc_4k"
  ${PIN_CCD0} "${JAVA_BIN}" --mode=ipc_producer --shm="${SHM_B}" --events=1000000 --payload=4064 --sinks=1 --batch=64 > "${OUT_DIR}/ipc_prod_b.log" 2>&1 &
  PROD_PID=$!
  for _ in $(seq 1 100); do
    if grep -q "IPC_READY" "${OUT_DIR}/ipc_prod_b.log" 2>/dev/null; then break; fi
    sleep 0.05
  done
  ${PIN_CCD0} "${CPP_IPC_BIN}" --shm="${SHM_B}" --batch=64 > "${OUT_DIR}/ipc_cpp_b.log" 2>&1 &
  CPP_PID=$!
  wait "${CPP_PID}"
  wait "${PROD_PID}"
  cat "${OUT_DIR}/ipc_prod_b.log" "${OUT_DIR}/ipc_cpp_b.log"
  rm -f "${OUT_DIR}"/ipc_*.log
} | tee "${OUT_DIR}/cross_language_ipc.txt"

echo "=== [6/6] Running Linux perf stat Hardware PMU Telemetry (V0..V6 & C++20, Pinned CCD 0) ==="
{
  PERF_EVENTS="cycles,instructions,cache-references,cache-misses,L1-dcache-load-misses,dTLB-load-misses,branch-misses,context-switches"
  for STG in v0 v0b v1 v2 v3 v4 v4_aged v5 v6; do
    EV=30000000
    if [[ "${STG}" == "v0" || "${STG}" == "v0b" ]]; then EV=4000000; fi
    if [[ "${STG}" == "v1" ]]; then EV=8000000; fi
    if [[ "${STG}" == "v2" || "${STG}" == "v3" ]]; then EV=15000000; fi
    echo ""
    echo ">>> perf stat Java 25 stage=${STG} (events=${EV}) <<<"
    perf stat -e "${PERF_EVENTS}" ${PIN_CCD0} "${JAVA_BIN}" --mode=single --stage="${STG}" --events="${EV}" 2>&1
  done
  echo ""
  echo ">>> perf stat C++20 MagicMirror 64B (events=30000000) <<<"
  perf stat -e "${PERF_EVENTS}" ${PIN_CCD0} "${CPP_PARITY_BIN}" --only=64 --events=30000000 --batch=64 2>&1
} | tee "${OUT_DIR}/perf_stat_stages.txt"

echo "=== Episode 18 Bare-Metal Forensics Complete! Logs archived in ${OUT_DIR} ==="
