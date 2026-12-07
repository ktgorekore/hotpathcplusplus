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
 * @file ordered_maps_test.cc
 * @brief GoogleTest correctness & parity suite for Episode 20 macro ordered-map
 *        engines (`SoaFlatMap`, `BufferedFlatWindow`, `DualIndexStdMapEngine`,
 *        `DualIndexBtreeEngine`, `EnvoyRingHashLb`, and `EnvoyMaglevLb`).
 */

#include "common/ordered_maps/ordered_maps.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <map>
#include <utility>
#include <vector>

#include "absl/container/btree_map.h"
#include "gtest/gtest.h"

namespace hotpath::episode20 {
namespace {

TEST(BranchlessLowerBoundTest, MatchesStdLowerBoundExhaustively) {
  for (size_t n = 0; n <= 128; ++n) {
    std::vector<uint64_t> data;
    data.reserve(n);
    for (size_t i = 0; i < n; ++i) {
      data.push_back(static_cast<uint64_t>(i * 3 + 10));
    }
    for (uint64_t q = 0; q <= static_cast<uint64_t>(n * 3 + 15); ++q) {
      const size_t expected = static_cast<size_t>(
          std::lower_bound(data.begin(), data.end(), q) - data.begin());
      const size_t actual = BranchlessLowerBoundIndex(data.data(), n, q);
      ASSERT_EQ(actual, expected) << "n=" << n << " q=" << q;
    }
  }
}

TEST(BufferedFlatWindowTest, MatchesStdMapAcrossIngestExpireAndCompaction) {
  std::map<uint64_t, ScheduledEvent> ref;
  BufferedFlatWindow buffered(/*max_delta=*/32);

  std::vector<std::pair<uint64_t, ScheduledEvent>> init;
  const auto init_keys = GenerateUniqueKeys(200, 0x1111ULL);
  for (size_t i = 0; i < init_keys.size(); ++i) {
    const auto ev = MakeScheduledEvent(init_keys[i], i + 1);
    ref.emplace(init_keys[i], ev);
    init.emplace_back(init_keys[i], ev);
  }
  buffered.BulkLoad(init);

  SplitMix64 rng(0x2222ULL);
  for (int step = 0; step < 600; ++step) {
    const uint64_t k =
        (step % 3 == 0) ? init_keys[rng.NextBounded(init_keys.size())]
                        : MixKey64(0x900000ULL + static_cast<uint64_t>(step));
    if (step % 4 == 0) {
      ref.erase(k);
      buffered.Expire(k);
    } else {
      const auto ev = MakeScheduledEvent(k, static_cast<uint64_t>(step + 500));
      ref.insert_or_assign(k, ev);
      buffered.Ingest(k, ev);
    }

    if (step % 17 == 0) {
      const uint64_t q = rng.Next();
      uint64_t ref_sum = 0;
      auto it = ref.lower_bound(q);
      for (size_t c = 0; it != ref.end() && c < 25; ++it, ++c) {
        ref_sum += it->second.usage_units;
      }
      ASSERT_EQ(buffered.QueryWindowUnits(q, 25), ref_sum) << "step=" << step;
    }
  }
  EXPECT_EQ(buffered.LogicalSize(), ref.size());
  EXPECT_GT(buffered.compactions(), 0U);
}

TEST(DualIndexEnginesTest, StdMapAndBtreeMatchAcrossScheduleCancelAndWindow) {
  DualIndexStdMapEngine std_eng;
  DualIndexBtreeEngine bt_eng;
  std_eng.ReserveIndex(1024);
  bt_eng.ReserveIndex(1024);

  std::vector<uint64_t> active_jobs;
  SplitMix64 rng(0x3333ULL);
  uint64_t next_job = 1;

  for (int step = 0; step < 1500; ++step) {
    const uint64_t op = rng.NextBounded(10);
    if (op < 6 || active_jobs.empty()) {
      const uint64_t job_id = next_job++;
      const uint64_t ts_key = MixKey64(0xABCD0000ULL + job_id);
      const auto ev = MakeScheduledEvent(ts_key, job_id);
      std_eng.Schedule(ts_key, ev);
      bt_eng.Schedule(ts_key, ev);
      active_jobs.push_back(job_id);
    } else if (op < 8) {
      const size_t idx = rng.NextBounded(active_jobs.size());
      const uint64_t job_id = active_jobs[idx];
      active_jobs[idx] = active_jobs.back();
      active_jobs.pop_back();
      ASSERT_TRUE(std_eng.CancelByJobId(job_id));
      ASSERT_TRUE(bt_eng.CancelByJobId(job_id));
      EXPECT_FALSE(std_eng.CancelByJobId(job_id));
      EXPECT_FALSE(bt_eng.CancelByJobId(job_id));
    } else {
      const uint64_t q = rng.Next();
      EXPECT_EQ(std_eng.QueryWindowUnits(q, 64),
                bt_eng.QueryWindowUnits(q, 64));
    }
    ASSERT_EQ(std_eng.size(), bt_eng.size());
  }
}

TEST(EnvoyRoutingTradeOffTest, RingHashAndMaglevDistributeAcrossAllHosts) {
  std::vector<EnvoyHost> hosts(32);
  for (size_t i = 0; i < hosts.size(); ++i) {
    hosts[i] = EnvoyHost{.host_id = 1000 + i, .ewma_latency_ns = 200000};
  }
  EnvoyRingHashLb ring;
  EnvoyMaglevLb maglev;
  ring.Rebuild(hosts, /*vnodes_per_host=*/1024);
  maglev.Rebuild(hosts, /*table_size=*/65537);

  std::vector<size_t> ring_hits(hosts.size(), 0);
  std::vector<size_t> maglev_hits(hosts.size(), 0);
  for (uint64_t q = 0; q < 32000; ++q) {
    const uint64_t h = MixKey64(q);
    ++ring_hits[ring.Route(h)];
    ++maglev_hits[maglev.Route(h)];
  }
  for (size_t i = 0; i < hosts.size(); ++i) {
    EXPECT_GT(ring_hits[i], 400U);
    EXPECT_GT(maglev_hits[i], 800U);
  }
}

TEST(CountingAllocatorTest, MeasuresStdMapOverheadVsBtree) {
  constexpr size_t kN = 10000;
  const auto keys = GenerateUniqueKeys(kN, 0x4242ULL);

  AllocStats std_stats;
  AllocStats btree_stats;
  {
    using StdAlloc = CountingAllocator<std::pair<const uint64_t, uint64_t>>;
    std::map<uint64_t, uint64_t, std::less<uint64_t>, StdAlloc> sm(
        StdAlloc{&std_stats});
    for (uint64_t k : keys) sm.emplace(k, k ^ 0xFFULL);

    using BtAlloc = CountingAllocator<std::pair<const uint64_t, uint64_t>>;
    absl::btree_map<uint64_t, uint64_t, std::less<uint64_t>, BtAlloc> bm(
        BtAlloc{&btree_stats});
    for (uint64_t k : keys) bm.emplace(k, k ^ 0xFFULL);

    EXPECT_GT(std_stats.live_bytes.load(), btree_stats.live_bytes.load() * 2);
  }
  EXPECT_EQ(std_stats.live_bytes.load(), 0U);
  EXPECT_EQ(btree_stats.live_bytes.load(), 0U);
}

}  // namespace
}  // namespace hotpath::episode20
