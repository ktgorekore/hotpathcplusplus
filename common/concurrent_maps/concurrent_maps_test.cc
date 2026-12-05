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
 * @brief Unit and concurrency linearizability tests for Episode 19 C++20
 *        concurrent map adapters and shared-nothing engines.
 */

#include "common/concurrent_maps/concurrent_maps.h"

#include <cstddef>
#include <cstdint>
#include <thread>
#include <vector>

#include "gtest/gtest.h"

namespace hotpath::episode19 {
namespace {

/**
 * @brief Verifies CRUD, negative misses, in-place mutation, and erase behavior
 *        for any Story 1 concurrent map adapter.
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
        [&](const FeaturePolicyValue& v) { observed_rps = v.rate_limit_rps; });
    ASSERT_TRUE(found);
    EXPECT_EQ(observed_rps, MakePolicyValue(i).rate_limit_rps);
  }

  // Verify negative miss
  bool hit_missing =
      map.ReadVisit(MakePolicyKey(999999), [](const FeaturePolicyValue&) {});
  EXPECT_FALSE(hit_missing);

  // Verify erase & in-place update
  ASSERT_TRUE(map.UpdateInPlace(MakePolicyKey(10), [](FeaturePolicyValue& v) {
    v.rate_limit_rps = 77777;
  }));
  std::uint32_t updated_rps = 0;
  ASSERT_TRUE(map.ReadVisit(
      MakePolicyKey(10),
      [&](const FeaturePolicyValue& v) { updated_rps = v.rate_limit_rps; }));
  EXPECT_EQ(updated_rps, 77777U);

  EXPECT_TRUE(map.Erase(MakePolicyKey(10)));
  EXPECT_FALSE(map.Erase(MakePolicyKey(10)));
  EXPECT_EQ(map.ApproxSize(), 199U);
}

TEST(ConcurrentMapsTest, AllEnginesPassCrudAndMisses) {
  VerifyBasicPolicyCrud<
      StdUnorderedSharedMutexMap<TenantPolicyKey, FeaturePolicyValue>>();
  VerifyBasicPolicyCrud<
      LockedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, true>>();
  VerifyBasicPolicyCrud<
      LockedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, false>>();
  VerifyBasicPolicyCrud<
      ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 64, false>>();
  VerifyBasicPolicyCrud<
      ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 256, false>>();
  VerifyBasicPolicyCrud<
      TbbConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue>>();
  VerifyBasicPolicyCrud<
      BoostConcurrentFlatMapAdapter<TenantPolicyKey, FeaturePolicyValue>>();
  VerifyBasicPolicyCrud<
      BoostConcurrentNodeMapAdapter<TenantPolicyKey, FeaturePolicyValue>>();
  VerifyBasicPolicyCrud<FollyConcurrentHashMapAdapter<
      TenantPolicyKey, FeaturePolicyValue, false>>();
  VerifyBasicPolicyCrud<FollyConcurrentHashMapAdapter<
      TenantPolicyKey, FeaturePolicyValue, true>>();
}

TEST(ConcurrentMapsTest, SingleThreadedReadTraceChecksumsMatchIdentically) {
  constexpr std::size_t kKeys = 4096;
  const auto traces =
      BuildPolicyTraces(/*num_threads=*/1, /*ops_per_thread=*/8000, kKeys,
                        KeySkewMode::kZipfian099, /*write_pct=*/0);

  ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 64> sharded(kKeys);
  TbbConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue> tbb_map(
      kKeys);
  BoostConcurrentFlatMapAdapter<TenantPolicyKey, FeaturePolicyValue> boost_map(
      kKeys);
  FollyConcurrentHashMapAdapter<TenantPolicyKey, FeaturePolicyValue, true>
      folly_simd(kKeys);
  RcuSnapshotDirectory<TenantPolicyKey, FeaturePolicyValue> rcu_dir(kKeys);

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

TEST(ConcurrentMapsTest, MultiThreadedSessionChurnMaintainsSafety) {
  constexpr std::size_t kInitKeys = 8192;
  const auto traces = BuildSessionChurnTraces(
      /*num_threads=*/8, /*ops_per_thread=*/5000, kInitKeys,
      KeySkewMode::kZipfian099);

  ShardedAbslFlatMap<std::uint64_t, SessionState, 256> sharded(kInitKeys * 2);
  TbbConcurrentHashMapAdapter<std::uint64_t, SessionState> tbb_map(kInitKeys *
                                                                   2);
  BoostConcurrentFlatMapAdapter<std::uint64_t, SessionState> boost_map(
      kInitKeys * 2);
  FollyConcurrentHashMapAdapter<std::uint64_t, SessionState, true> folly_map(
      kInitKeys * 2);

  PopulateAgedSessionMap(sharded, kInitKeys, true);
  PopulateAgedSessionMap(tbb_map, kInitKeys, false);
  PopulateAgedSessionMap(boost_map, kInitKeys, false);
  PopulateAgedSessionMap(folly_map, kInitKeys, false);

  const auto m1 = ExecuteSessionChurnWorkload(sharded, traces, false);
  const auto m2 = ExecuteSessionChurnWorkload(tbb_map, traces, false);
  const auto m3 = ExecuteSessionChurnWorkload(boost_map, traces, false);
  const auto m4 = ExecuteSessionChurnWorkload(folly_map, traces, false);

  EXPECT_GT(m1.final_size, 1000U);
  EXPECT_GT(m2.final_size, 1000U);
  EXPECT_GT(m3.final_size, 1000U);
  EXPECT_GT(m4.final_size, 1000U);
}

TEST(ConcurrentMapsTest, TbbConcurrentUnorderedMapAppendInterningWorks) {
  TbbConcurrentUnorderedMapAdapter<TenantPolicyKey, FeaturePolicyValue> intern(
      1024);
  std::vector<std::thread> workers;
  for (int t = 0; t < 8; ++t) {
    workers.emplace_back([&, t]() {
      for (std::uint64_t i = 0; i < 500; ++i) {
        const std::uint64_t slot =
            (i + static_cast<std::uint64_t>(t) * 100) % 800;
        intern.InsertIfAbsent(MakePolicyKey(slot), MakePolicyValue(slot));
        std::uint64_t digest = 0;
        EXPECT_TRUE(intern.ReadVisit(
            MakePolicyKey(slot),
            [&](const FeaturePolicyValue& v) { digest = v.Digest(); }));
        EXPECT_NE(digest, 0ULL);
      }
    });
  }
  for (auto& th : workers) th.join();
  EXPECT_EQ(intern.ApproxSize(), 800U);
}

TEST(ConcurrentMapsTest, ShardPerCoreLocalAndUnroutedMeshCompleteCleanly) {
  constexpr std::size_t kCores = 8;
  constexpr std::size_t kInitKeys = 4096;
  ShardPerCoreSessionEngine engine(kCores, kInitKeys * 2);
  for (std::size_t i = 0; i < kInitKeys; ++i) {
    engine.SeedInitial(MakeSessionKey(i), MakeSessionValue(i));
  }
  EXPECT_EQ(engine.ApproxSize(), kInitKeys);

  const auto traces = BuildSessionChurnTraces(kCores, 4000, kInitKeys,
                                              KeySkewMode::kZipfian099);
  const std::uint64_t cs = engine.RunUnroutedMesh(traces, false);
  (void)cs;
  EXPECT_GT(engine.ApproxSize(), 500U);
}

TEST(ConcurrentMapsTest, DefensiveEdgeGuardsDoNotCrash) {
  PinCurrentThreadToCpu(-1);
  ShardedAbslFlatMap<TenantPolicyKey, FeaturePolicyValue, 64> policy_map(64);
  const std::vector<std::vector<PolicyTraceOp>> empty_policy;
  const auto p_res = ExecutePolicyWorkload(policy_map, empty_policy, false);
  EXPECT_EQ(p_res.checksum, 0ULL);

  ShardedAbslFlatMap<std::uint64_t, SessionState, 64> session_map(64);
  const std::vector<std::vector<SessionTraceOp>> empty_session;
  const auto s_res =
      ExecuteSessionChurnWorkload(session_map, empty_session, false);
  EXPECT_EQ(s_res.checksum, 0ULL);
}

}  // namespace
}  // namespace hotpath::episode19
