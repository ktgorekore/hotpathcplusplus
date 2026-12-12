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

#include <gtest/gtest.h>

#include <cstdint>
#include <thread>
#include <vector>

#include "common/java_ring_buffer/telemetry_wire_protocol.h"

namespace hotpath::episode18 {
namespace {

TEST(CppMagicMirrorRingTest, WrapAroundBoundaryStraddleIsContiguous) {
  // Use 4 KiB capacity (1 OS page) and 512B wire frames + odd offset to force
  // boundary straddle!
  constexpr size_t kCap = 4096;
  auto ring = CppMagicMirrorRing::CreateAnonymous(kCap, 1);
  ASSERT_NE(ring, nullptr);

  // Write directly across [kCap - 16 .. kCap + 16) and verify mirroring at [0
  // .. 16)
  uint8_t* raw = ring->raw_data();
  const uint64_t magic_hi = 0xDEADBEEFCAFEBABEULL;
  const uint64_t magic_lo = 0x1122334455667788ULL;
  std::memcpy(raw + kCap - 8, &magic_hi, sizeof(uint64_t));
  std::memcpy(raw + kCap, &magic_lo, sizeof(uint64_t));

  uint64_t read_mirror = 0;
  std::memcpy(&read_mirror, raw, sizeof(uint64_t));
  EXPECT_EQ(read_mirror, magic_lo);
}

TEST(CppMagicMirrorRingTest,
     MultiConsumerBroadcastChecksumParityAcrossManyLaps) {
  constexpr size_t kCap =
      64 * 1024;  // 64 KiB -> forces >100 full ring wraparounds!
  constexpr int kConsumers = 3;
  constexpr int64_t kFrames = 20000;
  constexpr int32_t kPayload = 480;  // 512B wire frame -> 128 frames per lap

  auto ring = CppMagicMirrorRing::CreateAnonymous(kCap, kConsumers);
  ASSERT_NE(ring, nullptr);
  std::vector<uint8_t> tpl(kPayload, 0x5A);
  std::vector<TelemetrySinkStats> stats(kConsumers);
  std::vector<std::thread> threads;
  static constexpr int kBatchSize = 16;
  static constexpr int64_t kFixedTimestampNs = 123456789LL;
  for (int i = 0; i < kConsumers; ++i) {
    threads.emplace_back([&, i] {
      int64_t cursor = 0;
      while (stats[i].frames_consumed < static_cast<uint64_t>(kFrames)) {
        cursor = ring->DrainFrames(ConsumerDrainRequest{i, cursor, kBatchSize},
                                   stats[i]);
      }
    });
  }

  uint64_t expected = 0;
  for (int64_t seq = 0; seq < kFrames; seq += kBatchSize) {
    int n = static_cast<int>(std::min<int64_t>(kBatchSize, kFrames - seq));
    expected ^= ring->PublishFrameBatch(FrameBatchPublishSpec{
        .start_seq = seq,
        .count = n,
        .timestamp_ns = kFixedTimestampNs,
        .payload_template = tpl.data(),
        .payload_length = kPayload,
    });
  }
  for (auto& t : threads) t.join();

  for (int i = 0; i < kConsumers; ++i) {
    EXPECT_EQ(stats[i].frames_consumed, static_cast<uint64_t>(kFrames));
    EXPECT_EQ(stats[i].checksum, expected);
  }
}

}  // namespace
}  // namespace hotpath::episode18
