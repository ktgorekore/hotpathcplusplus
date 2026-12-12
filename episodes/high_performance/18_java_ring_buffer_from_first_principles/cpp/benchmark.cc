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
 * @file benchmark.cc
 * @brief Official Google Benchmark harness for Episode 18 C++20 Magic-Mirror
 * Ring Buffer.
 */

#include <benchmark/benchmark.h>

#include <cstdint>
#include <vector>

#include "common/java_ring_buffer/telemetry_wire_protocol.h"

namespace hotpath::episode18 {

static void BM_CppMagicMirror_PublishAndDrainBatch(benchmark::State& state) {
  const int32_t payload_bytes = static_cast<int32_t>(state.range(0));
  constexpr int kBatch = 64;
  constexpr size_t kCapacity = 4ULL * 1024ULL * 1024ULL;
  auto ring = CppMagicMirrorRing::CreateAnonymous(kCapacity, 1);
  std::vector<uint8_t> payload(static_cast<size_t>(payload_bytes), 0x5A);
  TelemetrySinkStats stats;
  int64_t seq = 0;
  int64_t consumer_cursor = 0;
  uint64_t prod_csum = 0;

  static constexpr int64_t kSampleTimestampNs = 1000;
  for (auto _ : state) {
    prod_csum ^= ring->PublishFrameBatch(FrameBatchPublishSpec{
        .start_seq = seq,
        .count = kBatch,
        .timestamp_ns = kSampleTimestampNs,
        .payload_template = payload.data(),
        .payload_length = payload_bytes,
    });
    seq += kBatch;
    consumer_cursor = ring->DrainFrames(
        ConsumerDrainRequest{0, consumer_cursor, kBatch}, stats);
    benchmark::DoNotOptimize(stats.checksum);
  }
  benchmark::DoNotOptimize(prod_csum);
  const uint32_t wire = AlignedFrameSize(payload_bytes);
  state.SetItemsProcessed(static_cast<int64_t>(state.iterations()) * kBatch);
  state.SetBytesProcessed(static_cast<int64_t>(state.iterations()) * kBatch *
                          wire);
}
BENCHMARK(BM_CppMagicMirror_PublishAndDrainBatch)
    ->Arg(32)
    ->Arg(480)
    ->Arg(4064)
    ->Arg(8160);

}  // namespace hotpath::episode18
