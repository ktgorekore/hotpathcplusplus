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
 * @file concurrent_maps_test.cc
 * @brief Unit and concurrency correctness tests for Episode 19 C++20 gateway
 *        concurrent map adapters and ownership engines.
 */

#include "common/concurrent_maps/concurrent_maps.h"

#include <cstddef>
#include <cstdint>
#include <vector>

#include "gtest/gtest.h"

namespace hotpath::episode19 {
namespace {

/**
 * @brief Verifies CRUD, negative misses, in-place mutation, and erase behavior
 *        for any concurrent map adapter.
 * @tparam MapT Adapter type supporting `Upsert`, `ReadVisit`, `UpdateInPlace`,
 *         `Erase`, and `ApproxSize`.
 */
template <typename MapT>
void VerifyBasicPolicyCrud() {
  MapT map(256);
  for (std::uint64_t i = 0; i < 200; ++i) {
    map.Upsert(MakePolicyKey(i), MakePolicyValue(i));
  }
  EXPECT_EQ(map.ApproxSize(), 200U);

  for (std::uint64_t i = 0; i < 200; ++i) {
    std::uint32_t observed_rps = 0;
    const bool found = map.ReadVisit(
        MakePolicyKey(i),
        [&](const RoutePolicyValue& v) { observed_rps = v.rate_limit_rps; });
    ASSERT_TRUE(found);
    EXPECT_EQ(observed_rps, MakePolicyValue(i).rate_limit_rps);
  }

  bool hit_missing =
      map.ReadVisit(MakePolicyKey(999999), [](const RoutePolicyValue&) {});
  EXPECT_FALSE(hit_missing);

  ASSERT_TRUE(map.UpdateInPlace(MakePolicyKey(10), [](RoutePolicyValue& v) {
    v.rate_limit_rps = 77777;
  }));
  std::uint32_t updated_rps = 0;
  ASSERT_TRUE(map.ReadVisit(MakePolicyKey(10), [&](const RoutePolicyValue& v) {
    updated_rps = v.rate_limit_rps;
  }));
  EXPECT_EQ(updated_rps, 77777U);

  EXPECT_TRUE(map.Erase(MakePolicyKey(10)));
  EXPECT_FALSE(map.Erase(MakePolicyKey(10)));
  EXPECT_EQ(map.ApproxSize(), 199U);
}

TEST(ConcurrentMapsTest, FocusedEnginesPassCrudAndMisses) {
  VerifyBasicPolicyCrud<
      LockedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, true>>();
  VerifyBasicPolicyCrud<
      LockedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, false>>();
  VerifyBasicPolicyCrud<
      ShardedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, 256, false>>();
  VerifyBasicPolicyCrud<
      TbbConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>>();
  VerifyBasicPolicyCrud<
      BoostConcurrentFlatMapAdapter<RoutePolicyKey, RoutePolicyValue>>();
  VerifyBasicPolicyCrud<
      BoostConcurrentNodeMapAdapter<RoutePolicyKey, RoutePolicyValue>>();
  VerifyBasicPolicyCrud<
      FollyConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue>>();
}

TEST(ConcurrentMapsTest, SingleThreadedReadTraceChecksumsMatchIdentically) {
  constexpr std::size_t kKeys = 4096;
  constexpr std::size_t kReadOps = 8000;
  const auto traces = BuildPolicyTraces(PolicyTraceOptions{
      .num_threads = 1,
      .ops_per_thread = kReadOps,
      .num_keys = kKeys,
      .skew = KeySkewMode::kZipfian099,
      .write_pct = 0,
  });

  ShardedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, 256> sharded(kKeys);
  TbbConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue> tbb_map(kKeys);
  BoostConcurrentFlatMapAdapter<RoutePolicyKey, RoutePolicyValue> boost_map(
      kKeys);
  FollyConcurrentHashMapAdapter<RoutePolicyKey, RoutePolicyValue> folly_simd(
      kKeys);
  RcuSnapshotDirectory<RoutePolicyKey, RoutePolicyValue> rcu_dir(kKeys);

  PopulateAgedPolicyMap(sharded, kKeys, false);
  PopulateAgedPolicyMap(tbb_map, kKeys, false);
  PopulateAgedPolicyMap(boost_map, kKeys, false);
  PopulateAgedPolicyMap(folly_simd, kKeys, false);
  for (std::size_t i = 0; i < kKeys; ++i) {
    rcu_dir.BulkInsertInitial(MakePolicyKey(i), MakePolicyValue(i));
  }

  const auto r_sharded = ExecutePolicyWorkload(sharded, traces, false);
  const auto r_tbb = ExecutePolicyWorkload(tbb_map, traces, false);
  const auto r_boost = ExecutePolicyWorkload(boost_map, traces, false);
  const auto r_folly = ExecutePolicyWorkload(folly_simd, traces, false);
  const auto r_rcu = ExecutePolicyWorkload(rcu_dir, traces, false);

  EXPECT_NE(r_sharded.checksum, 0ULL);
  EXPECT_EQ(r_sharded.checksum, r_tbb.checksum);
  EXPECT_EQ(r_sharded.checksum, r_boost.checksum);
  EXPECT_EQ(r_sharded.checksum, r_folly.checksum);
  EXPECT_EQ(r_sharded.checksum, r_rcu.checksum);
}

TEST(ConcurrentMapsTest, MultiThreadedConnectionChurnMaintainsSafety) {
  constexpr std::size_t kInitKeys = 8192;
  constexpr std::size_t kChurnThreads = 8;
  constexpr std::size_t kChurnOpsPerThread = 5000;
  const auto traces = BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
      .num_threads = kChurnThreads,
      .ops_per_thread = kChurnOpsPerThread,
      .initial_keys = kInitKeys,
      .skew = KeySkewMode::kZipfian099,
  });

  ShardedAbslFlatMap<std::uint64_t, ConnectionRateState, 256> sharded(
      kInitKeys * 2);
  TbbConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState> tbb_map(
      kInitKeys * 2);
  BoostConcurrentFlatMapAdapter<std::uint64_t, ConnectionRateState> boost_map(
      kInitKeys * 2);
  FollyConcurrentHashMapAdapter<std::uint64_t, ConnectionRateState> folly_map(
      kInitKeys * 2);

  PopulateAgedConnectionMap(sharded, kInitKeys, true);
  PopulateAgedConnectionMap(tbb_map, kInitKeys, false);
  PopulateAgedConnectionMap(boost_map, kInitKeys, false);
  PopulateAgedConnectionMap(folly_map, kInitKeys, false);

  const auto m1 = ExecuteConnectionChurnWorkload(sharded, traces, false);
  const auto m2 = ExecuteConnectionChurnWorkload(tbb_map, traces, false);
  const auto m3 = ExecuteConnectionChurnWorkload(boost_map, traces, false);
  const auto m4 = ExecuteConnectionChurnWorkload(folly_map, traces, false);

  EXPECT_GT(m1.final_size, 1000U);
  EXPECT_GT(m2.final_size, 1000U);
  EXPECT_GT(m3.final_size, 1000U);
  EXPECT_GT(m4.final_size, 1000U);
}

TEST(ConcurrentMapsTest, ShardPerCoreLocalAndUnroutedMeshCompleteCleanly) {
  constexpr std::size_t kCores = 8;
  constexpr std::size_t kInitKeys = 4096;
  ShardPerCoreConnectionEngine engine(kCores, kInitKeys * 2);
  for (std::size_t i = 0; i < kInitKeys; ++i) {
    engine.SeedInitial(MakeConnectionKey(i), MakeConnectionValue(i));
  }
  EXPECT_EQ(engine.ApproxSize(), kInitKeys);

  constexpr std::size_t kMeshOpsPerCore = 4000;
  const auto traces = BuildConnectionChurnTraces(ConnectionChurnTraceOptions{
      .num_threads = kCores,
      .ops_per_thread = kMeshOpsPerCore,
      .initial_keys = kInitKeys,
      .skew = KeySkewMode::kZipfian099,
  });
  const std::uint64_t cs = engine.RunUnroutedMesh(traces, false);
  (void)cs;
  EXPECT_GT(engine.ApproxSize(), 500U);
}

TEST(ConcurrentMapsTest, DefensiveEdgeGuardsDoNotCrash) {
  PinCurrentThreadToCpu(-1);
  ShardedAbslFlatMap<RoutePolicyKey, RoutePolicyValue, 256> policy_map(64);
  const std::vector<std::vector<PolicyTraceOp>> empty_policy;
  const auto p_res = ExecutePolicyWorkload(policy_map, empty_policy, false);
  EXPECT_EQ(p_res.checksum, 0ULL);

  ShardedAbslFlatMap<std::uint64_t, ConnectionRateState, 256> conn_map(64);
  const std::vector<std::vector<ConnectionTraceOp>> empty_conn;
  const auto c_res =
      ExecuteConnectionChurnWorkload(conn_map, empty_conn, false);
  EXPECT_EQ(c_res.checksum, 0ULL);
}

}  // namespace
}  // namespace hotpath::episode19
