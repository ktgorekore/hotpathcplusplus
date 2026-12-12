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
 * @file cpp_ipc_consumer.cc
 * @brief Live C++20 Telemetry Sink Process reading zero-copy from Java 25's
 * POSIX Magic Mirror!
 *
 * Demonstrates Episode 18's cross-language finale:
 *   Process 1 (Java 25 FFM Linker) creates /hotpath_ep18_ipc_{meta,data}
 *   Process 2 (this C++20 binary) attaches via shm_open + double mmap, reads
 * every variable-length telemetry frame zero-copy across wrap-around
 * boundaries, and validates exact 64-bit checksum parity with Java 25!
 */

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <thread>

#include "common/java_ring_buffer/telemetry_wire_protocol.h"

int main(int argc, char** argv) {
  std::string shm_name = "/hotpath_ep18_ipc";
  int batch_size = 64;
  for (int i = 1; i < argc; ++i) {
    std::string a(argv[i]);
    if (a.rfind("--shm=", 0) == 0) shm_name = a.substr(6);
    if (a.rfind("--batch=", 0) == 0) batch_size = std::stoi(a.substr(8));
  }

  std::unique_ptr<hotpath::episode18::CppMagicMirrorRing> ring;
  for (int attempt = 0; attempt < 400; ++attempt) {
    ring = hotpath::episode18::CppMagicMirrorRing::AttachSharedIpc(shm_name);
    if (ring) break;
    std::this_thread::sleep_for(std::chrono::milliseconds(10));
  }
  if (!ring) {
    std::fprintf(stderr, "[C++20 IPC Consumer] Failed to attach to %s\n",
                 shm_name.c_str());
    return 1;
  }

  int slot_id = ring->RegisterConsumer();
  if (slot_id < 0) {
    std::fprintf(stderr, "[C++20 IPC Consumer] No free consumer slots\n");
    return 1;
  }

  hotpath::episode18::TelemetrySinkStats stats;
  // Wait for first committed byte so timer measures pure streaming IPC (not
  // multi-sink attach sync)
  while (ring->CommitCursor() == 0 && !ring->IsShutdown()) {
    _mm_pause();
  }
  auto t0 = std::chrono::steady_clock::now();
  int64_t byte_cursor = 0;
  while (true) {
    int64_t next_cursor = ring->DrainFrames(
        hotpath::episode18::ConsumerDrainRequest{slot_id, byte_cursor,
                                                 batch_size},
        stats);
    if (next_cursor == byte_cursor && ring->IsShutdown() &&
        byte_cursor >= ring->CommitCursor()) {
      break;
    }
    byte_cursor = next_cursor;
  }
  auto t1 = std::chrono::steady_clock::now();
  ring->PublishConsumerSummary(slot_id, stats);

  int64_t exp_frames = ring->ExpectedProducerFrames();
  uint64_t exp_csum = ring->ExpectedProducerChecksum();
  bool ok = (static_cast<int64_t>(stats.frames_consumed) == exp_frames) &&
            (stats.checksum == exp_csum);
  double ms = std::chrono::duration<double, std::milli>(t1 - t0).count();
  double sec = ms / 1000.0;
  double mfps = (static_cast<double>(stats.frames_consumed) / 1e6) / sec;
  double gibs =
      (static_cast<double>(byte_cursor) / (1024.0 * 1024.0 * 1024.0)) / sec;

  std::printf(
      "[C++20 IPC Consumer slot=%d] DONE frames=%llu time=%.2f ms rate=%.2f "
      "M/s bw=%.2f GiB/s"
      " checksum=0x%016llx match=%s\n",
      slot_id, static_cast<unsigned long long>(stats.frames_consumed), ms, mfps,
      gibs, static_cast<unsigned long long>(stats.checksum),
      ok ? "PASS" : "FAIL");
  return ok ? 0 : 2;
}
