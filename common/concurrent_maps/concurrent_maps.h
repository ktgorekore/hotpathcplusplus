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

#ifndef HOTPATH_COMMON_CONCURRENT_MAPS_CONCURRENT_MAPS_H_
#define HOTPATH_COMMON_CONCURRENT_MAPS_CONCURRENT_MAPS_H_

/**
 * @file concurrent_maps.h
 * @brief Episode 19 ("Concurrent Hash Maps on 16 Cores") production workloads,
 *        industrial concurrent map adapters, and shared-nothing engines.
 *
 * Models `CloudEdgeGateway` across three connected multi-core subsystems:
 *   - Story 1: Tenant Feature-Flag & Rate-Policy Directory (`95%` Read / `5%`
 *     Write, plus `20%` negative `404` misses) comparing Uniform vs. YCSB
 *     Zipfian (`s = 0.99`) vs. Viral Single-Key Surge (`25%` hot flag) across
 *     `1..16` physical Zen 4 cores, plus an append-only (`95%` Read / `5%`
 *     Insert / `0%` Erase) Metric-Tag Interning showcase for
 *     `tbb::concurrent_unordered_map`.
 *   - Story 2: Active User Session & OAuth Token Eviction Cache (`50%` Read /
 *     `25%` Insert / `25%` Erase + in-place quota updates), testing `64B`
 *     `SessionState` and `256B` `RichSessionProfile` structs on pre-aged heaps,
 *     isolated `VmRSS`, `32T` SMT oversubscription, and concurrent `1K -> 1M`
 *     growth tail latency (`p50`, `p99`, `p99.9`).
 *   - Story 3: Shared-Nothing Architectures (`RcuSnapshotDirectory` modeled on
 *     Envoy `ThreadLocal` / C++26 RCU, and `ShardPerCoreEngine` modeled on
 *     ScyllaDB/Seastar & DragonflyDB) across Key-Affine Local Routing,
 *     Cross-Core Batched SPSC Dispatch, and Adversarial Viral Hot-Key Skew.
 */

#include <pthread.h>
#include <sched.h>

#include <algorithm>
#include <array>
#include <atomic>
#include <barrier>
#include <chrono>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <fstream>
#include <functional>
#include <memory>
#include <mutex>
#include <shared_mutex>
#include <string>
#include <thread>
#include <type_traits>
#include <unordered_map>
#include <utility>
#include <vector>

#include "absl/container/flat_hash_map.h"
#include "absl/hash/hash.h"
#include "boost/container_hash/hash.hpp"
#include "boost/unordered/concurrent_flat_map.hpp"
#include "boost/unordered/concurrent_node_map.hpp"
#include "folly/concurrency/ConcurrentHashMap.h"
#include "oneapi/tbb/concurrent_hash_map.h"
#include "oneapi/tbb/concurrent_unordered_map.h"

namespace hotpath::episode19 {

/** @brief Deterministic seed for Story 1 Tenant Feature-Flag dataset. */
inline constexpr std::uint64_t kSeedPolicies = 0x504F4C49435919ULL;
/** @brief Deterministic seed for Story 2 Session Eviction Cache dataset. */
inline constexpr std::uint64_t kSeedSessions = 0x53455353494F4E19ULL;
/** @brief Deterministic seed for pre-timed heap aging fragmentation noise. */
inline constexpr std::uint64_t kSeedHeapAging = 0x4147454448454150ULL;

/**
 * @brief Mixes a 64-bit integer using Sebastiano Vigna's SplitMix64 finalizer.
 * @param x Input 64-bit word.
 * @return Well-avalanched 64-bit hash/PRNG word.
 */
inline constexpr std::uint64_t SplitMix64(std::uint64_t x) noexcept {
  x += 0x9E3779B97F4A7C15ULL;
  x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ULL;
  x = (x ^ (x >> 27)) * 0x94D049BB133111EBULL;
  return x ^ (x >> 31);
}

/**
 * @brief Lightweight deterministic PRNG for trace generation outside timers.
 */
class DeterministicRng {
 public:
  /**
   * @brief Constructs PRNG with explicit seed.
   * @param seed Non-zero initial state.
   */
  explicit constexpr DeterministicRng(std::uint64_t seed) noexcept
      : state_(seed) {}

  /**
   * @brief Generates next 64-bit random integer.
   * @return 64-bit pseudo-random word.
   */
  constexpr std::uint64_t NextU64() noexcept {
    state_ += 0x9E3779B97F4A7C15ULL;
    std::uint64_t z = state_;
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
  }

  /**
   * @brief Generates uniform double in `[0.0, 1.0)`.
   * @return Uniform floating-point sample.
   */
  double NextUnitDouble() noexcept {
    return static_cast<double>(NextU64() >> 11) * (1.0 / 9007199254740992.0);
  }

 private:
  std::uint64_t state_;
};

// =============================================================================
// 1. Domain Keys, Realistic 64B / 256B Gateway Values & Hash Adapters
// =============================================================================

/**
 * @brief Composite 16-byte key identifying a tenant and route policy group in
 *        `CloudEdgeGateway`.
 */
struct TenantPolicyKey {
  std::uint64_t tenant_id = 0;
  std::uint64_t route_group_id = 0;

  /**
   * @brief Compares two policy keys for exact tenant and route-group equality.
   * @param o Right-hand policy key.
   * @return `true` if both `tenant_id` and `route_group_id` match.
   */
  constexpr bool operator==(const TenantPolicyKey& o) const noexcept {
    return tenant_id == o.tenant_id && route_group_id == o.route_group_id;
  }

  /**
   * @brief Lexicographical ordering over `(tenant_id, route_group_id)`.
   * @param o Right-hand policy key.
   * @return `true` if `*this` precedes `o`.
   */
  constexpr bool operator<(const TenantPolicyKey& o) const noexcept {
    return (tenant_id < o.tenant_id) ||
           (tenant_id == o.tenant_id && route_group_id < o.route_group_id);
  }

  /**
   * @brief Abseil hashing hook combining `tenant_id` and `route_group_id`.
   * @tparam H Abseil hash state type.
   * @param h Incoming hash state.
   * @param k Policy key to hash.
   * @return Updated Abseil hash state.
   */
  template <typename H>
  friend H AbslHashValue(H h, const TenantPolicyKey& k) {
    return H::combine(std::move(h), k.tenant_id, k.route_group_id);
  }
};
static_assert(sizeof(TenantPolicyKey) == 16);
static_assert(std::is_nothrow_copy_constructible_v<TenantPolicyKey>);

/**
 * @brief Computes a deterministic 64-bit SplitMix64 hash for `TenantPolicyKey`.
 * @param k Composite tenant/route key.
 * @return 64-bit mixed hash code.
 */
inline constexpr std::size_t HashTenantPolicyKey(
    const TenantPolicyKey& k) noexcept {
  const std::uint64_t h1 = SplitMix64(k.tenant_id);
  const std::uint64_t h2 = SplitMix64(k.route_group_id ^ 0xD6E8FEB86659FD93ULL);
  return static_cast<std::size_t>(SplitMix64(h1 ^ h2));
}

/**
 * @brief Boost `hash_value` overload for `TenantPolicyKey` (ADL lookup).
 * @param k Composite tenant/route key.
 * @return Mixed hash value.
 */
inline std::size_t hash_value(const TenantPolicyKey& k) noexcept {
  std::size_t seed = 0;
  boost::hash_combine(seed, k.tenant_id);
  boost::hash_combine(seed, k.route_group_id);
  return seed;
}

/**
 * @brief Constructs a deterministic non-sequential `TenantPolicyKey` from a
 *        logical slot index so keys are distributed realistically across bits.
 * @param slot Logical index in `[0, num_keys)`.
 * @return Populated `TenantPolicyKey`.
 */
inline constexpr TenantPolicyKey MakePolicyKey(std::uint64_t slot) noexcept {
  return TenantPolicyKey{
      .tenant_id = SplitMix64(slot ^ kSeedPolicies),
      .route_group_id =
          (SplitMix64((slot + 1ULL) * 0x517CC1B727220A95ULL) & 0xFFFFULL),
  };
}

/**
 * @brief 64-byte cache-line-sized feature-flag and rate-limit configuration
 *        stored in `CloudEdgeGateway` (Story 1).
 */
struct FeaturePolicyValue {
  std::uint64_t policy_version = 1;
  std::uint32_t rate_limit_rps = 1000;
  std::uint32_t burst_tokens = 250;
  std::uint64_t rollout_bitmap = 0;
  std::uint64_t circuit_breaker_flags = 0;
  std::uint64_t updated_epoch_ns = 0;
  std::array<char, 24> region_tag = {};

  /**
   * @brief Computes deterministic digest word to prevent dead-code elimination.
   * @return 64-bit observation checksum contribution.
   */
  constexpr std::uint64_t Digest() const noexcept {
    return policy_version ^ (static_cast<std::uint64_t>(rate_limit_rps) << 16) ^
           (static_cast<std::uint64_t>(burst_tokens) << 32) ^ rollout_bitmap ^
           circuit_breaker_flags ^ static_cast<std::uint8_t>(region_tag[0]);
  }
};
static_assert(sizeof(FeaturePolicyValue) == 64);
static_assert(alignof(FeaturePolicyValue) <= alignof(std::max_align_t));
static_assert(std::is_nothrow_copy_constructible_v<FeaturePolicyValue>);
static_assert(std::is_nothrow_move_constructible_v<FeaturePolicyValue>);

/**
 * @brief Constructs an initial `FeaturePolicyValue` for logical key `slot`.
 * @param slot Logical index.
 * @return Populated 64-byte `FeaturePolicyValue`.
 */
inline FeaturePolicyValue MakePolicyValue(std::uint64_t slot) noexcept {
  FeaturePolicyValue v{};
  v.policy_version = 1ULL + (slot & 0xFFULL);
  v.rate_limit_rps = static_cast<std::uint32_t>(500 + (slot % 4500));
  v.burst_tokens = static_cast<std::uint32_t>(100 + (slot % 900));
  v.rollout_bitmap = SplitMix64(slot ^ 0xABCDEF0123456789ULL);
  v.circuit_breaker_flags = slot & 0x7ULL;
  v.updated_epoch_ns = 1700000000000000000ULL + slot * 1000ULL;
  v.region_tag[0] = static_cast<char>('A' + (slot % 26));
  v.region_tag[1] = '-';
  v.region_tag[2] = static_cast<char>('0' + (slot % 10));
  return v;
}

/**
 * @brief 64-byte active authenticated session & OAuth token state stored in
 *        `CloudEdgeGateway` (Story 2 & Story 3).
 */
struct SessionState {
  std::uint64_t session_epoch = 1;
  std::uint64_t user_id = 0;
  std::uint64_t last_seen_ns = 0;
  std::uint64_t quota_remaining = 10000;
  std::uint64_t requests_served = 0;
  std::uint32_t auth_scope_flags = 0;
  std::uint32_t status_code = 200;
  std::array<char, 16> device_fingerprint = {};

  /**
   * @brief Computes deterministic digest word for read verification.
   * @return 64-bit checksum contribution.
   */
  constexpr std::uint64_t Digest() const noexcept {
    return session_epoch ^ user_id ^ quota_remaining ^ (requests_served << 7) ^
           auth_scope_flags ^ static_cast<std::uint8_t>(device_fingerprint[0]);
  }
};
static_assert(sizeof(SessionState) == 64);
static_assert(alignof(SessionState) <= alignof(std::max_align_t));
static_assert(std::is_nothrow_copy_constructible_v<SessionState>);
static_assert(std::is_nothrow_move_constructible_v<SessionState>);

/**
 * @brief 256-byte extended session profile (TLS cipher + routing metadata) to
 *        evaluate inline `boost::concurrent_flat_map` vs. node-based
 *        `boost::concurrent_node_map` and `folly::ConcurrentHashMapSIMD`.
 */
struct RichSessionProfile {
  SessionState core;
  std::array<std::uint64_t, 24> route_telemetry = {};

  /**
   * @brief Computes deterministic digest across core state and route telemetry.
   * @return 64-bit checksum contribution.
   */
  constexpr std::uint64_t Digest() const noexcept {
    return core.Digest() ^ route_telemetry[0] ^ route_telemetry[23];
  }
};
static_assert(sizeof(RichSessionProfile) == 256);
static_assert(alignof(RichSessionProfile) <= alignof(std::max_align_t));
static_assert(std::is_nothrow_copy_constructible_v<RichSessionProfile>);
static_assert(std::is_nothrow_move_constructible_v<RichSessionProfile>);

/**
 * @brief Constructs a deterministic 64-bit session token ID from logical slot.
 * @param slot Logical session index.
 * @return Non-sequential 64-bit token ID.
 */
inline constexpr std::uint64_t MakeSessionKey(std::uint64_t slot) noexcept {
  return SplitMix64(slot ^ kSeedSessions);
}

/**
 * @brief Constructs initial `SessionState` for logical session `slot`.
 * @param slot Logical session index.
 * @return Populated 64-byte `SessionState`.
 */
inline SessionState MakeSessionValue(std::uint64_t slot) noexcept {
  SessionState s{};
  s.session_epoch = 1ULL + (slot & 0x3FULL);
  s.user_id = 1000000ULL + (slot % 500000ULL);
  s.last_seen_ns = 1700000000000000000ULL + slot * 500ULL;
  s.quota_remaining = 5000ULL + (slot % 5000ULL);
  s.requests_served = slot & 0x1FULL;
  s.auth_scope_flags = static_cast<std::uint32_t>(1U + (slot & 0xFU));
  s.status_code = 200;
  s.device_fingerprint[0] = static_cast<char>('a' + (slot % 26));
  return s;
}

/**
 * @brief Constructs initial 256-byte `RichSessionProfile` for `slot`.
 * @param slot Logical session index.
 * @return Populated 256-byte `RichSessionProfile`.
 */
inline RichSessionProfile MakeRichSessionValue(std::uint64_t slot) noexcept {
  RichSessionProfile r{};
  r.core = MakeSessionValue(slot);
  r.route_telemetry[0] = SplitMix64(slot + 17ULL);
  r.route_telemetry[23] = SplitMix64(slot + 99ULL);
  return r;
}

}  // namespace hotpath::episode19

namespace std {
template <>
struct hash<hotpath::episode19::TenantPolicyKey> {
  constexpr std::size_t operator()(
      const hotpath::episode19::TenantPolicyKey& k) const noexcept {
    return hotpath::episode19::HashTenantPolicyKey(k);
  }
};
}  // namespace std

namespace hotpath::episode19 {

/**
 * @brief Normalized SplitMix64 hasher usable across `std`, `Abseil`, `Folly`,
 *        `Boost`, and `oneTBB` to isolate synchronization & layout from hash
 *        arithmetic.
 */
struct SplitMix64Hasher {
  /**
   * @brief Hashes a 64-bit session token using SplitMix64.
   * @param k 64-bit session token key.
   * @return Mixed `std::size_t` hash value.
   */
  constexpr std::size_t operator()(std::uint64_t k) const noexcept {
    return static_cast<std::size_t>(SplitMix64(k));
  }

  /**
   * @brief Hashes a composite `TenantPolicyKey` using SplitMix64.
   * @param k Composite tenant/route key.
   * @return Mixed `std::size_t` hash value.
   */
  constexpr std::size_t operator()(const TenantPolicyKey& k) const noexcept {
    return HashTenantPolicyKey(k);
  }
};

/**
 * @brief Adapter bridging any standard functor `HashFn` to Intel `oneTBB`
 *        `concurrent_hash_map`'s `HashCompare` concept.
 * @tparam Key Key type stored in the TBB hash map.
 * @tparam HashFn Stateless or default-constructible hash functor.
 */
template <typename Key, typename HashFn = std::hash<Key>>
struct TbbHashCompareAdapter {
  HashFn hasher{};

  /**
   * @brief Computes hash code for `k`.
   * @param k Key to hash.
   * @return Hash code produced by `HashFn`.
   */
  std::size_t hash(const Key& k) const noexcept { return hasher(k); }

  /**
   * @brief Checks equality between two keys.
   * @param a Left-hand key.
   * @param b Right-hand key.
   * @return `true` if `a == b`.
   */
  bool equal(const Key& a, const Key& b) const noexcept { return a == b; }
};

// =============================================================================
// 2. Hardware Affinity, VmRSS Telemetry, Heap Aging & YCSB Zipfian Traces
// =============================================================================

/**
 * @brief Pins the calling thread to a specific Linux logical CPU core.
 *
 * On AMD Ryzen 9 8945HX:
 *   - Logical CPUs `0..7` = physical Zen 4 cores on CCD 0 (`L3:0`, 32 MiB)
 *   - Logical CPUs `8..15` = physical Zen 4 cores on CCD 1 (`L3:1`, 32 MiB)
 *   - Logical CPUs `16..31` = SMT sibling threads of cores `0..15`
 *
 * Safely wraps `cpu_id` modulo the available hardware concurrency (clamped to
 * `CPU_SETSIZE`) and ignores negative values.
 *
 * @param cpu_id Non-negative logical OS CPU index.
 */
inline void PinCurrentThreadToCpu(int cpu_id) noexcept {
  if (cpu_id < 0) return;
  const int hw =
      static_cast<int>(std::max(1U, std::thread::hardware_concurrency()));
  const int bound = std::min(hw, static_cast<int>(CPU_SETSIZE));
  cpu_set_t cpuset;
  CPU_ZERO(&cpuset);
  CPU_SET(cpu_id % bound, &cpuset);
  (void)pthread_setaffinity_np(pthread_self(), sizeof(cpu_set_t), &cpuset);
}

/**
 * @brief Reads current process Resident Set Size (`VmRSS`) in bytes from
 *        `/proc/self/status`.
 * @return Resident memory in bytes, or `0` if unavailable.
 */
inline std::size_t ReadProcessVmRssBytes() {
  std::ifstream status("/proc/self/status");
  std::string line;
  while (std::getline(status, line)) {
    if (line.rfind("VmRSS:", 0) == 0) {
      std::size_t kb = 0;
      const char* p = line.c_str() + 6;
      while (*p == ' ' || *p == '\t') ++p;
      while (*p >= '0' && *p <= '9') {
        kb = kb * 10 + static_cast<std::size_t>(*p - '0');
        ++p;
      }
      return kb * 1024ULL;
    }
  }
  return 0;
}

/**
 * @brief Fragments allocator bins during table setup and releases transient
 *        allocations strictly before benchmark timing begins.
 */
class HeapChurnGuard {
 public:
  /** @brief Initializes the fragmentation guard with a deterministic seed. */
  HeapChurnGuard() : rng_(kSeedHeapAging) {}

  /**
   * @brief Allocates mixed-size chunks interleaved with container population,
   *        retaining ~50% until `ReleaseSetupNoise()` so node allocators cannot
   *        carve unrealistic sequential bump runs.
   * @param step Iteration counter.
   */
  void InterleaveStep(std::size_t step) {
    if ((step & 3U) != 0U) return;
    const std::size_t sz = 48ULL + (rng_.NextU64() % 320ULL);
    auto chunk = std::make_unique<std::uint8_t[]>(sz);
    chunk[0] = static_cast<std::uint8_t>(step);
    chunk[sz - 1] = static_cast<std::uint8_t>(step >> 8);
    if ((rng_.NextU64() & 1ULL) == 0ULL) {
      retained_.push_back(std::move(chunk));
    }
  }

  /**
   * @brief Frees all setup fragmentation buffers prior to starting stopwatch.
   */
  void ReleaseSetupNoise() noexcept {
    retained_.clear();
    retained_.shrink_to_fit();
  }

 private:
  DeterministicRng rng_;
  std::vector<std::unique_ptr<std::uint8_t[]>> retained_;
};

/**
 * @brief YCSB Scrambled Zipfian generator (`Cooper et al., ACM SoCC 2010`,
 *        default `theta = 0.99`) producing power-law key indices in `[0, n)`.
 */
class YcsbScrambledZipfian {
 public:
  /**
   * @brief Precomputes Zeta normalization constants for `item_count` keys.
   * @param item_count Number of keys (`>= 2`).
   * @param theta Zipfian skew parameter (`0.99` in YCSB).
   */
  explicit YcsbScrambledZipfian(std::size_t item_count, double theta = 0.99)
      : items_(item_count),
        theta_(theta),
        alpha_(1.0 / (1.0 - theta)),
        zeta_2_(1.0 + std::pow(0.5, theta)) {
    double sum = 0.0;
    for (std::size_t i = 1; i <= item_count; ++i) {
      sum += 1.0 / std::pow(static_cast<double>(i), theta_);
    }
    zeta_n_ = sum;
    eta_ =
        (1.0 - std::pow(2.0 / static_cast<double>(item_count), 1.0 - theta_)) /
        (1.0 - zeta_2_ / zeta_n_);
  }

  /**
   * @brief Samples a scrambled Zipfian slot index in `[0, items_)`.
   * @param rng Caller's deterministic PRNG.
   * @return Scrambled key index following power-law skew.
   */
  std::size_t NextIndex(DeterministicRng& rng) const noexcept {
    const double u = rng.NextUnitDouble();
    const double uz = u * zeta_n_;
    std::size_t rank = 0;
    if (uz < 1.0) {
      rank = 0;
    } else if (uz < zeta_2_) {
      rank = 1;
    } else {
      rank = static_cast<std::size_t>(static_cast<double>(items_) *
                                      std::pow(eta_ * u - eta_ + 1.0, alpha_));
      if (rank >= items_) rank = items_ - 1;
    }
    // Scramble rank so popular keys map uniformly across hash space rather than
    // clustering artificially at integer 0, 1, 2.
    return static_cast<std::size_t>(SplitMix64(rank ^ 0x7F4A7C159E3779B9ULL) %
                                    items_);
  }

 private:
  std::size_t items_;
  double theta_;
  double alpha_;
  double zeta_2_;
  double zeta_n_ = 1.0;
  double eta_ = 0.0;
};

/** @brief Skew regimes tested in Story 1 and Story 3. */
enum class KeySkewMode : std::uint8_t {
  kUniform = 0,
  kZipfian099 = 1,
  kViralSingleKey25Pct = 2,
};

/** @brief Operation codes for pre-generated gateway benchmark traces. */
enum class TraceOpKind : std::uint8_t {
  kRead = 0,
  kUpsert = 1,
  kErase = 2,
  kUpdateQuotaInPlace = 3,
};

/**
 * @brief Single pre-generated trace operation for Story 1 (`TenantPolicyKey`).
 */
struct PolicyTraceOp {
  TenantPolicyKey key;
  std::uint32_t new_rps = 0;
  TraceOpKind kind = TraceOpKind::kRead;
};

/**
 * @brief Single pre-generated trace operation for Story 2/3 (`uint64_t` token).
 */
struct SessionTraceOp {
  std::uint64_t key = 0;
  std::uint64_t arg = 0;
  TraceOpKind kind = TraceOpKind::kRead;
};

/**
 * @brief Pre-generates per-thread Story 1 Feature-Flag traces (`95%` Read with
 *        `20%` negative `404` misses, `5%` Upsert) outside timed regions.
 * @param num_threads Number of worker threads.
 * @param ops_per_thread Operations per thread.
 * @param num_keys Active policy population in map.
 * @param skew Key distribution mode.
 * @param write_pct Percentage of upsert operations (`0..100`, default `5`).
 * @return Vector of `num_threads` operation vectors.
 */
inline std::vector<std::vector<PolicyTraceOp>> BuildPolicyTraces(
    std::size_t num_threads, std::size_t ops_per_thread, std::size_t num_keys,
    KeySkewMode skew, std::uint32_t write_pct = 5) {
  YcsbScrambledZipfian zipf(num_keys, 0.99);
  const TenantPolicyKey viral_key = MakePolicyKey(0);
  std::vector<std::vector<PolicyTraceOp>> traces(num_threads);
  for (std::size_t t = 0; t < num_threads; ++t) {
    DeterministicRng rng(kSeedPolicies ^ (static_cast<std::uint64_t>(t + 1) *
                                          0x9E3779B97F4A7C15ULL));
    auto& vec = traces[t];
    vec.resize(ops_per_thread);
    for (std::size_t i = 0; i < ops_per_thread; ++i) {
      const std::uint64_t roll = rng.NextU64() % 100ULL;
      const bool is_write = (roll < write_pct);
      const bool is_miss = (!is_write && ((rng.NextU64() % 100ULL) < 20ULL) &&
                            skew != KeySkewMode::kViralSingleKey25Pct);

      TenantPolicyKey k{};
      if (is_miss) {
        const std::size_t miss_slot =
            num_keys + static_cast<std::size_t>(rng.NextU64() % num_keys);
        k = MakePolicyKey(miss_slot);
      } else if (skew == KeySkewMode::kUniform) {
        k = MakePolicyKey(rng.NextU64() % num_keys);
      } else if (skew == KeySkewMode::kZipfian099) {
        k = MakePolicyKey(zipf.NextIndex(rng));
      } else {
        // Viral Single-Tenant Surge: 25% of reads hit 1 global killswitch flag,
        // remaining 75% follow YCSB Zipfian s=0.99 across all tenants.
        if (!is_write && (rng.NextU64() % 4ULL) == 0ULL) {
          k = viral_key;
        } else {
          k = MakePolicyKey(zipf.NextIndex(rng));
        }
      }
      vec[i] = PolicyTraceOp{
          .key = k,
          .new_rps = static_cast<std::uint32_t>(500 + ((i + t) % 4000)),
          .kind = is_write ? TraceOpKind::kUpsert : TraceOpKind::kRead,
      };
    }
  }
  return traces;
}

/**
 * @brief Pre-generates per-thread Story 2/3 Session Eviction Churn traces
 *        (`50%` Read, `25%` Insert/Upsert, `25%` Erase — or configurable mix)
 *        spanning `[0, key_universe)` so live occupancy stabilizes near ~50% of
 *        `key_universe` (`~1M` live sessions when `key_universe = 2M`).
 * @param num_threads Number of worker threads.
 * @param ops_per_thread Operations per thread.
 * @param initial_keys Initial populated sessions (`[0, initial_keys)`).
 * @param skew Uniform vs. Zipfian vs. Viral Surge.
 * @return Vector of `num_threads` session trace vectors.
 */
inline std::vector<std::vector<SessionTraceOp>> BuildSessionChurnTraces(
    std::size_t num_threads, std::size_t ops_per_thread,
    std::size_t initial_keys, KeySkewMode skew) {
  const std::size_t universe = initial_keys * 2ULL;
  YcsbScrambledZipfian zipf(universe, 0.99);
  const std::uint64_t viral_session = MakeSessionKey(0);
  std::vector<std::vector<SessionTraceOp>> traces(num_threads);
  for (std::size_t t = 0; t < num_threads; ++t) {
    DeterministicRng rng(kSeedSessions ^ (static_cast<std::uint64_t>(t + 1) *
                                          0xBF58476D1CE4E5B9ULL));
    auto& vec = traces[t];
    vec.resize(ops_per_thread);
    for (std::size_t i = 0; i < ops_per_thread; ++i) {
      const std::uint64_t op_roll = rng.NextU64() % 100ULL;
      TraceOpKind kind = TraceOpKind::kRead;
      if (op_roll < 50ULL) {
        // 40% pure read, 10% in-place session quota decrement
        kind = (op_roll < 40ULL) ? TraceOpKind::kRead
                                 : TraceOpKind::kUpdateQuotaInPlace;
      } else if (op_roll < 75ULL) {
        kind = TraceOpKind::kUpsert;
      } else {
        kind = TraceOpKind::kErase;
      }

      std::uint64_t key = 0;
      if (skew == KeySkewMode::kViralSingleKey25Pct &&
          kind == TraceOpKind::kRead && (rng.NextU64() % 2ULL) == 0ULL) {
        // Half of pure reads (~20-25% of total ops) target the viral stream key
        key = viral_session;
      } else if (skew == KeySkewMode::kUniform) {
        key = MakeSessionKey(rng.NextU64() % universe);
      } else {
        key = MakeSessionKey(zipf.NextIndex(rng));
      }

      vec[i] = SessionTraceOp{
          .key = key,
          .arg = static_cast<std::uint64_t>(i + 1),
          .kind = kind,
      };
    }
  }
  return traces;
}

// =============================================================================
// 3. Industrial Concurrent Map Adapters (Uniform Gateway Interface)
// =============================================================================

/**
 * @brief Baseline 0A: `std::unordered_map` guarded by a cache-line-isolated
 *        `std::shared_mutex`.
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, typename Hash = std::hash<K>>
class StdUnorderedSharedMutexMap {
 public:
  /**
   * @brief Constructs the map and reserves `initial_capacity` buckets.
   * @param initial_capacity Initial bucket reservation target.
   */
  explicit StdUnorderedSharedMutexMap(std::size_t initial_capacity = 1024) {
    map_.reserve(initial_capacity);
  }

  /**
   * @brief Looks up `key` under a shared lock and invokes `fn(value)` on hit.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback executed while holding the shared lock.
   * @return `true` if `key` was present; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    std::shared_lock<std::shared_mutex> lock(mu_);
    auto it = map_.find(key);
    if (it == map_.end()) return false;
    fn(it->second);
    return true;
  }

  /**
   * @brief Inserts or overwrites `key` with `val` under an exclusive lock.
   * @param key Key to insert or assign.
   * @param val Value to store.
   */
  void Upsert(const K& key, const V& val) {
    std::unique_lock<std::shared_mutex> lock(mu_);
    map_.insert_or_assign(key, val);
  }

  /**
   * @brief Mutates an existing entry in place under an exclusive lock.
   * @tparam MutFn Callable accepting `V&`.
   * @param key Key to update.
   * @param fn Mutation callback invoked on hit.
   * @return `true` if `key` existed and was updated; `false` otherwise.
   */
  template <typename MutFn>
  bool UpdateInPlace(const K& key, MutFn&& fn) {
    std::unique_lock<std::shared_mutex> lock(mu_);
    auto it = map_.find(key);
    if (it == map_.end()) return false;
    fn(it->second);
    return true;
  }

  /**
   * @brief Removes `key` from the map under an exclusive lock.
   * @param key Key to erase.
   * @return `true` if an entry was removed; `false` otherwise.
   */
  bool Erase(const K& key) {
    std::unique_lock<std::shared_mutex> lock(mu_);
    return map_.erase(key) > 0;
  }

  /**
   * @brief Returns the current entry count under a shared lock.
   * @return Number of stored entries.
   */
  std::size_t ApproxSize() const {
    std::shared_lock<std::shared_mutex> lock(mu_);
    return map_.size();
  }

 private:
  alignas(128) mutable std::shared_mutex mu_;
  std::unordered_map<K, V, Hash> map_;
};

/**
 * @brief Baseline 0B: `absl::flat_hash_map` guarded by a single
 *        `std::shared_mutex` or `std::mutex` (separates Ep 16 memory layout
 *        from Ep 10 lock RFOs).
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam UseSharedMutex Selects `std::shared_mutex` when `true`, else
 *         `std::mutex`.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, bool UseSharedMutex = true,
          typename Hash = absl::Hash<K>>
class LockedAbslFlatMap {
 public:
  /**
   * @brief Constructs the flat map and reserves `initial_capacity` slots.
   * @param initial_capacity Initial slot reservation target.
   */
  explicit LockedAbslFlatMap(std::size_t initial_capacity = 1024) {
    map_.reserve(initial_capacity);
  }

  /**
   * @brief Looks up `key` and invokes `fn(value)` while holding the map lock.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked on hit.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    if constexpr (UseSharedMutex) {
      std::shared_lock<std::shared_mutex> lock(mu_);
      auto it = map_.find(key);
      if (it == map_.end()) return false;
      fn(it->second);
      return true;
    } else {
      std::lock_guard<std::mutex> lock(mu_);
      auto it = map_.find(key);
      if (it == map_.end()) return false;
      fn(it->second);
      return true;
    }
  }

  /**
   * @brief Inserts or overwrites `key` with `val` under an exclusive lock.
   * @param key Key to insert or assign.
   * @param val Value to store.
   */
  void Upsert(const K& key, const V& val) {
    if constexpr (UseSharedMutex) {
      std::unique_lock<std::shared_mutex> lock(mu_);
      map_.insert_or_assign(key, val);
    } else {
      std::lock_guard<std::mutex> lock(mu_);
      map_.insert_or_assign(key, val);
    }
  }

  /**
   * @brief Mutates an existing entry in place under an exclusive lock.
   * @tparam MutFn Callable accepting `V&`.
   * @param key Key to update.
   * @param fn Mutation callback invoked on hit.
   * @return `true` if `key` existed; `false` otherwise.
   */
  template <typename MutFn>
  bool UpdateInPlace(const K& key, MutFn&& fn) {
    if constexpr (UseSharedMutex) {
      std::unique_lock<std::shared_mutex> lock(mu_);
      auto it = map_.find(key);
      if (it == map_.end()) return false;
      fn(it->second);
      return true;
    } else {
      std::lock_guard<std::mutex> lock(mu_);
      auto it = map_.find(key);
      if (it == map_.end()) return false;
      fn(it->second);
      return true;
    }
  }

  /**
   * @brief Removes `key` from the map under an exclusive lock.
   * @param key Key to erase.
   * @return `true` if an entry was removed; `false` otherwise.
   */
  bool Erase(const K& key) {
    if constexpr (UseSharedMutex) {
      std::unique_lock<std::shared_mutex> lock(mu_);
      return map_.erase(key) > 0;
    } else {
      std::lock_guard<std::mutex> lock(mu_);
      return map_.erase(key) > 0;
    }
  }

  /**
   * @brief Returns the current entry count under the map lock.
   * @return Number of stored entries.
   */
  std::size_t ApproxSize() const {
    if constexpr (UseSharedMutex) {
      std::shared_lock<std::shared_mutex> lock(mu_);
      return map_.size();
    } else {
      std::lock_guard<std::mutex> lock(mu_);
      return map_.size();
    }
  }

 private:
  using LockT =
      std::conditional_t<UseSharedMutex, std::shared_mutex, std::mutex>;
  alignas(128) mutable LockT mu_;
  absl::flat_hash_map<K, V, Hash> map_;
};

/**
 * @brief Design 1: Cache-line-isolated (`128B`) Sharded `absl::flat_hash_map`
 *        (`NumShards = 64` or `256` matching Folly's `ShardBits = 8`).
 *
 * Uses an independent SplitMix64 shard-routing mix so shard bits are completely
 * decorrelated from Abseil's internal `H1`/`H2` hash bits.
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam NumShards Power-of-two number of independent shards.
 * @tparam UseSharedMutex Selects `std::shared_mutex` per shard when `true`.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, std::size_t NumShards = 64,
          bool UseSharedMutex = false, typename Hash = absl::Hash<K>>
class ShardedAbslFlatMap {
  static_assert((NumShards & (NumShards - 1)) == 0,
                "NumShards must be a power of two");

 public:
  /**
   * @brief Constructs all `NumShards` shards and divides `initial_capacity`
   *        evenly across them.
   * @param initial_capacity Total target entry reservation across all shards.
   */
  explicit ShardedAbslFlatMap(std::size_t initial_capacity = 1024) {
    const std::size_t per_shard = std::max<std::size_t>(
        16, (initial_capacity + NumShards - 1) / NumShards);
    for (auto& shard : shards_) {
      shard.map.reserve(per_shard);
    }
  }

  /**
   * @brief Looks up `key` in its owning shard and invokes `fn(value)` on hit.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked while holding the shard lock.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    const Shard& s = shards_[PickShard(key)];
    if constexpr (UseSharedMutex) {
      std::shared_lock<std::shared_mutex> lock(s.mu);
      auto it = s.map.find(key);
      if (it == s.map.end()) return false;
      fn(it->second);
      return true;
    } else {
      std::lock_guard<std::mutex> lock(s.mu);
      auto it = s.map.find(key);
      if (it == s.map.end()) return false;
      fn(it->second);
      return true;
    }
  }

  /**
   * @brief Inserts or overwrites `key` with `val` in its owning shard.
   * @param key Key to insert or assign.
   * @param val Value to store.
   */
  void Upsert(const K& key, const V& val) {
    Shard& s = shards_[PickShard(key)];
    if constexpr (UseSharedMutex) {
      std::unique_lock<std::shared_mutex> lock(s.mu);
      s.map.insert_or_assign(key, val);
    } else {
      std::lock_guard<std::mutex> lock(s.mu);
      s.map.insert_or_assign(key, val);
    }
  }

  /**
   * @brief Mutates an existing entry in place within its owning shard.
   * @tparam MutFn Callable accepting `V&`.
   * @param key Key to update.
   * @param fn Mutation callback invoked on hit.
   * @return `true` if `key` existed; `false` otherwise.
   */
  template <typename MutFn>
  bool UpdateInPlace(const K& key, MutFn&& fn) {
    Shard& s = shards_[PickShard(key)];
    if constexpr (UseSharedMutex) {
      std::unique_lock<std::shared_mutex> lock(s.mu);
      auto it = s.map.find(key);
      if (it == s.map.end()) return false;
      fn(it->second);
      return true;
    } else {
      std::lock_guard<std::mutex> lock(s.mu);
      auto it = s.map.find(key);
      if (it == s.map.end()) return false;
      fn(it->second);
      return true;
    }
  }

  /**
   * @brief Erases `key` from its owning shard.
   * @param key Key to erase.
   * @return `true` if an entry was removed; `false` otherwise.
   */
  bool Erase(const K& key) {
    Shard& s = shards_[PickShard(key)];
    if constexpr (UseSharedMutex) {
      std::unique_lock<std::shared_mutex> lock(s.mu);
      return s.map.erase(key) > 0;
    } else {
      std::lock_guard<std::mutex> lock(s.mu);
      return s.map.erase(key) > 0;
    }
  }

  /**
   * @brief Sums per-shard sizes sequentially (approximate under concurrent
   *        writers).
   * @return Approximate total entry count across all shards.
   */
  std::size_t ApproxSize() const {
    std::size_t total = 0;
    for (const auto& s : shards_) {
      if constexpr (UseSharedMutex) {
        std::shared_lock<std::shared_mutex> lock(s.mu);
        total += s.map.size();
      } else {
        std::lock_guard<std::mutex> lock(s.mu);
        total += s.map.size();
      }
    }
    return total;
  }

 private:
  using LockT =
      std::conditional_t<UseSharedMutex, std::shared_mutex, std::mutex>;
  struct alignas(128) Shard {
    mutable LockT mu;
    absl::flat_hash_map<K, V, Hash> map;
  };

  std::size_t PickShard(const K& key) const noexcept {
    const std::size_t raw = hasher_(key);
    return static_cast<std::size_t>(SplitMix64(raw ^ 0x517CC1B727220A95ULL)) &
           (NumShards - 1);
  }

  Hash hasher_{};
  std::array<Shard, NumShards> shards_;
};

/**
 * @brief Design 2A: Intel `oneTBB` `tbb::concurrent_hash_map` using per-bucket
 *        and per-node `spin_rw_mutex` RAII `const_accessor` / `accessor`
 *        guards.
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam Hash Hash functor type adapted via `TbbHashCompareAdapter`.
 */
template <typename K, typename V, typename Hash = std::hash<K>>
class TbbConcurrentHashMapAdapter {
 public:
  using MapType =
      oneapi::tbb::concurrent_hash_map<K, V, TbbHashCompareAdapter<K, Hash>>;

  /**
   * @brief Constructs the TBB map with `initial_capacity` buckets.
   * @param initial_capacity Initial bucket count hint.
   */
  explicit TbbConcurrentHashMapAdapter(std::size_t initial_capacity = 1024)
      : map_(initial_capacity) {}

  /**
   * @brief Looks up `key` via a `const_accessor` reader spinlock and invokes
   *        `fn(value)` on hit.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked on hit.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    typename MapType::const_accessor acc;
    if (!map_.find(acc, key)) return false;
    fn(acc->second);
    return true;
  }

  /**
   * @brief Inserts or overwrites `key` with `val` using an exclusive
   *        `accessor`.
   * @param key Key to insert or assign.
   * @param val Value to store.
   */
  void Upsert(const K& key, const V& val) {
    typename MapType::accessor acc;
    map_.insert(acc, key);
    acc->second = val;
  }

  /**
   * @brief Mutates an existing entry in place under an exclusive `accessor`.
   * @tparam MutFn Callable accepting `V&`.
   * @param key Key to update.
   * @param fn Mutation callback invoked on hit.
   * @return `true` if `key` existed; `false` otherwise.
   */
  template <typename MutFn>
  bool UpdateInPlace(const K& key, MutFn&& fn) {
    typename MapType::accessor acc;
    if (!map_.find(acc, key)) return false;
    fn(acc->second);
    return true;
  }

  /**
   * @brief Removes `key` from the TBB map.
   * @param key Key to erase.
   * @return `true` if an entry was erased; `false` otherwise.
   */
  bool Erase(const K& key) { return map_.erase(key); }

  /**
   * @brief Returns the current entry count reported by `oneTBB`.
   * @return Number of stored entries.
   */
  std::size_t ApproxSize() const { return map_.size(); }

  /**
   * @brief Exposes the underlying `oneapi::tbb::concurrent_hash_map` instance.
   * @return Reference to the raw `oneTBB` container.
   */
  MapType& Raw() noexcept { return map_; }

 private:
  MapType map_;
};

/**
 * @brief Design 2B: Intel `oneTBB` `tbb::concurrent_unordered_map` (Shalev &
 *        Shavit 2006 split-ordered list: lock-free `find` and `insert`, NO
 *        concurrent-safe `erase` — evaluated strictly on append-mostly symbol /
 *        tag interning).
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, typename Hash = std::hash<K>>
class TbbConcurrentUnorderedMapAdapter {
 public:
  using MapType = oneapi::tbb::concurrent_unordered_map<K, V, Hash>;

  /**
   * @brief Constructs the split-ordered map with `initial_capacity` buckets.
   * @param initial_capacity Initial bucket count hint.
   */
  explicit TbbConcurrentUnorderedMapAdapter(std::size_t initial_capacity = 1024)
      : map_(initial_capacity) {}

  /**
   * @brief Performs a lock-free `find` and invokes `fn(value)` on hit.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked on hit.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    auto it = map_.find(key);
    if (it == map_.end()) return false;
    fn(it->second);
    return true;
  }

  /**
   * @brief Inserts `(key, val)` lock-free if `key` is not already present.
   * @param key Key to insert.
   * @param val Value to emplace on insertion.
   * @return `true` if a new entry was inserted; `false` if already present.
   */
  bool InsertIfAbsent(const K& key, const V& val) {
    return map_.emplace(key, val).second;
  }

  /**
   * @brief Returns the current entry count.
   * @return Number of stored entries.
   */
  std::size_t ApproxSize() const { return map_.size(); }

 private:
  MapType map_;
};

/**
 * @brief Design 3A: Boost.Unordered `boost::concurrent_flat_map` (Boost 1.83+ /
 *        1.90: open-addressed 15-slot SIMD groups + per-group `rw_spinlock` +
 *        iterator-free closure visitation).
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, typename Hash = boost::hash<K>>
class BoostConcurrentFlatMapAdapter {
 public:
  using MapType = boost::concurrent_flat_map<K, V, Hash>;

  /**
   * @brief Constructs and reserves `initial_capacity` inline slots.
   * @param initial_capacity Initial entry capacity to reserve.
   */
  explicit BoostConcurrentFlatMapAdapter(std::size_t initial_capacity = 1024)
      : map_(initial_capacity) {
    map_.reserve(initial_capacity);
  }

  /**
   * @brief Visits `key` via `cvisit` under a per-group reader spinlock.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked inside the group lock.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    return map_.cvisit(key, [&](const auto& kv) { fn(kv.second); }) > 0;
  }

  /**
   * @brief Inserts or overwrites `key` with `val`.
   * @param key Key to insert or assign.
   * @param val Value to store.
   */
  void Upsert(const K& key, const V& val) { map_.insert_or_assign(key, val); }

  /**
   * @brief Mutates an existing entry inside a bounded `visit` closure.
   * @tparam MutFn Callable accepting `V&`.
   * @param key Key to update.
   * @param fn Mutation callback invoked on hit.
   * @return `true` if `key` existed; `false` otherwise.
   */
  template <typename MutFn>
  bool UpdateInPlace(const K& key, MutFn&& fn) {
    return map_.visit(key, [&](auto& kv) { fn(kv.second); }) > 0;
  }

  /**
   * @brief Erases `key` from the table.
   * @param key Key to erase.
   * @return `true` if an entry was removed; `false` otherwise.
   */
  bool Erase(const K& key) { return map_.erase(key) > 0; }

  /**
   * @brief Returns the current entry count.
   * @return Number of stored entries.
   */
  std::size_t ApproxSize() const { return map_.size(); }

  /**
   * @brief Exposes the underlying `boost::concurrent_flat_map` instance.
   * @return Reference to the raw Boost container.
   */
  MapType& Raw() noexcept { return map_; }

 private:
  MapType map_;
};

/**
 * @brief Design 3B: Boost.Unordered `boost::concurrent_node_map`
 *        (node-allocated open-addressed SIMD groups preserving address
 *        stability & compact slot pointers for larger 256B+ values).
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, typename Hash = boost::hash<K>>
class BoostConcurrentNodeMapAdapter {
 public:
  using MapType = boost::concurrent_node_map<K, V, Hash>;

  /**
   * @brief Constructs and reserves `initial_capacity` node-pointer slots.
   * @param initial_capacity Initial entry capacity to reserve.
   */
  explicit BoostConcurrentNodeMapAdapter(std::size_t initial_capacity = 1024)
      : map_(initial_capacity) {
    map_.reserve(initial_capacity);
  }

  /**
   * @brief Visits `key` via `cvisit` under a per-group reader spinlock.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked on hit.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    return map_.cvisit(key, [&](const auto& kv) { fn(kv.second); }) > 0;
  }

  /**
   * @brief Inserts or overwrites `key` with `val`.
   * @param key Key to insert or assign.
   * @param val Value to store.
   */
  void Upsert(const K& key, const V& val) { map_.insert_or_assign(key, val); }

  /**
   * @brief Mutates an existing node in place inside a bounded `visit` closure.
   * @tparam MutFn Callable accepting `V&`.
   * @param key Key to update.
   * @param fn Mutation callback invoked on hit.
   * @return `true` if `key` existed; `false` otherwise.
   */
  template <typename MutFn>
  bool UpdateInPlace(const K& key, MutFn&& fn) {
    return map_.visit(key, [&](auto& kv) { fn(kv.second); }) > 0;
  }

  /**
   * @brief Erases `key` and destroys its heap node.
   * @param key Key to erase.
   * @return `true` if an entry was removed; `false` otherwise.
   */
  bool Erase(const K& key) { return map_.erase(key) > 0; }

  /**
   * @brief Returns the current entry count.
   * @return Number of stored entries.
   */
  std::size_t ApproxSize() const { return map_.size(); }

 private:
  MapType map_;
};

/**
 * @brief Design 4A/4B: Meta Folly `folly::ConcurrentHashMap` (`BucketTable`)
 *        and `folly::ConcurrentHashMapSIMD` (`SIMDTable` F14 14-slot chunks),
 *        featuring 256 writer segments + Seqlock table headers + wait-free
 *        Hazard Pointer readers (`folly/synchronization/Hazptr.h`).
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam UseSimdTable Selects `ConcurrentHashMapSIMD` when `true`, else
 *         classic `ConcurrentHashMap`.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, bool UseSimdTable = true,
          typename Hash = std::hash<K>>
class FollyConcurrentHashMapAdapter {
 public:
  using MapType =
      std::conditional_t<UseSimdTable, folly::ConcurrentHashMapSIMD<K, V, Hash>,
                         folly::ConcurrentHashMap<K, V, Hash>>;

  /**
   * @brief Constructs the Folly concurrent map with `initial_capacity` hint.
   * @param initial_capacity Initial entry capacity hint.
   */
  explicit FollyConcurrentHashMapAdapter(std::size_t initial_capacity = 1024)
      : map_(initial_capacity) {}

  /**
   * @brief Performs a wait-free Hazard-Pointer-protected lookup and invokes
   *        `fn(value)` on hit.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked while the Hazard Pointer guard lives.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    auto it = map_.find(key);
    if (it == map_.cend()) return false;
    fn(it->second);
    return true;
  }

  /**
   * @brief Inserts or publishes a replacement node for `key`.
   * @param key Key to insert or assign.
   * @param val Value to publish.
   */
  void Upsert(const K& key, const V& val) { map_.insert_or_assign(key, val); }

  /**
   * @brief Performs a read-copy-replace update of `key` via `insert_or_assign`.
   * @tparam MutFn Callable accepting `V&`.
   * @param key Key to update.
   * @param fn Callback mutating a local copy before publishing.
   * @return `true` if `key` existed; `false` otherwise.
   */
  template <typename MutFn>
  bool UpdateInPlace(const K& key, MutFn&& fn) {
    // Folly nodes are immutable once published for wait-free Hazard Pointer
    // readers; atomic updates read-copy-replace via assign_if_equal or
    // insert_or_assign.
    auto it = map_.find(key);
    if (it == map_.cend()) return false;
    V updated = it->second;
    fn(updated);
    map_.insert_or_assign(key, updated);
    return true;
  }

  /**
   * @brief Unlinks `key` and retires its node for deferred Hazard Pointer
   *        reclamation.
   * @param key Key to erase.
   * @return `true` if an entry was removed; `false` otherwise.
   */
  bool Erase(const K& key) { return map_.erase(key) > 0; }

  /**
   * @brief Returns the approximate entry count across segments.
   * @return Approximate number of stored entries.
   */
  std::size_t ApproxSize() const { return map_.size(); }

 private:
  MapType map_;
};

// =============================================================================
// 4. Shared-Nothing Architectures (Envoy RCU Snapshot & Scylla/Dragonfly
// Shards)
// =============================================================================

/**
 * @brief Design 5A: Read-Local RCU / Thread-Local Snapshot Directory (modeled
 *        on Envoy Proxy `ThreadLocal::Slot` & C++26 `<rcu>` `P2545R4`).
 *
 * Readers check a single `memory_order_acquire` version integer and cache a
 * thread-local `std::shared_ptr<const FlatMap>` snapshot — performing zero
 * locks and zero atomic RMWs per lookup even on 100% single-key skew.
 * Control-plane writers clone and swap the immutable map under `writer_mu_`.
 * @tparam K Key type.
 * @tparam V Mapped value type.
 * @tparam Hash Hash functor type.
 */
template <typename K, typename V, typename Hash = absl::Hash<K>>
class RcuSnapshotDirectory {
 public:
  using FlatMap = absl::flat_hash_map<K, V, Hash>;

  /**
   * @brief Constructs an empty published snapshot reserving `initial_capacity`.
   * @param initial_capacity Initial flat-map reservation target.
   */
  explicit RcuSnapshotDirectory(std::size_t initial_capacity = 1024) {
    auto initial = std::make_shared<FlatMap>();
    initial->reserve(initial_capacity);
    published_ = std::move(initial);
    version_.store(1, std::memory_order_release);
  }

  /**
   * @brief Bulk-loads initial dataset prior to multi-threaded reads without
   *        copying `N` times.
   * @param key Key to insert during single-threaded setup.
   * @param val Value to store during setup.
   */
  void BulkInsertInitial(const K& key, const V& val) {
    std::lock_guard<std::mutex> lock(writer_mu_);
    // Safe during single-threaded setup when unique.
    auto mutable_copy = std::const_pointer_cast<FlatMap>(published_);
    mutable_copy->insert_or_assign(key, val);
  }

  /**
   * @brief Reads `key` from the caller's cached thread-local immutable snapshot
   *        with zero locks and zero atomic RMWs.
   * @tparam Fn Callable accepting `const V&`.
   * @param key Key to locate.
   * @param fn Read-only callback invoked on hit.
   * @return `true` if found; `false` otherwise.
   */
  template <typename Fn>
  bool ReadVisit(const K& key, Fn&& fn) const {
    const FlatMap& snap = GetThreadLocalSnapshot();
    auto it = snap.find(key);
    if (it == snap.end()) return false;
    fn(it->second);
    return true;
  }

  /**
   * @brief Performs a serialized Copy-on-Write clone, updates `key`, and
   *        publishes a new immutable snapshot version.
   * @param key Key to insert or assign.
   * @param val Value to store in the new snapshot.
   */
  void Upsert(const K& key, const V& val) {
    std::lock_guard<std::mutex> lock(writer_mu_);
    auto next = std::make_shared<FlatMap>(*published_);
    next->insert_or_assign(key, val);
    {
      std::lock_guard<std::mutex> ptr_lock(publish_ptr_mu_);
      published_ = std::move(next);
    }
    version_.fetch_add(1, std::memory_order_release);
  }

  /**
   * @brief Returns the entry count of the caller's current snapshot.
   * @return Number of entries in the active snapshot.
   */
  std::size_t ApproxSize() const { return GetThreadLocalSnapshot().size(); }

 private:
  struct ThreadCache {
    const RcuSnapshotDirectory* owner = nullptr;
    std::uint64_t seen_version = 0;
    std::shared_ptr<const FlatMap> snapshot;
  };

  const FlatMap& GetThreadLocalSnapshot() const {
    thread_local ThreadCache tls;
    const std::uint64_t cur_ver = version_.load(std::memory_order_acquire);
    if (tls.owner != this || tls.seen_version != cur_ver || !tls.snapshot) {
      std::lock_guard<std::mutex> ptr_lock(publish_ptr_mu_);
      tls.snapshot = published_;
      tls.owner = this;
      tls.seen_version = cur_ver;
    }
    return *tls.snapshot;
  }

  alignas(128) std::atomic<std::uint64_t> version_{0};
  mutable std::mutex publish_ptr_mu_;
  std::mutex writer_mu_;
  std::shared_ptr<const FlatMap> published_;
};

/**
 * @brief Bounded single-producer single-consumer (SPSC) ring channel used for
 *        cross-core request dispatch in `ShardPerCoreEngine` (Episode 18 link).
 * @tparam Msg Trivially copyable message payload type.
 * @tparam Capacity Power-of-two ring slot capacity.
 */
template <typename Msg, std::size_t Capacity = 1024>
class alignas(128) SpscCoreChannel {
  static_assert((Capacity & (Capacity - 1)) == 0,
                "Capacity must be a power of two");

 public:
  /**
   * @brief Attempts to enqueue `m` without blocking using cached consumer
   *        progress to avoid cross-core cache misses on the fast path.
   * @param m Message to copy into the ring slot.
   * @return `true` if enqueued; `false` if the channel is full.
   */
  bool TryPush(const Msg& m) noexcept {
    const std::uint64_t w = write_pos_.load(std::memory_order_relaxed);
    if (w - cached_read_ >= Capacity) {
      cached_read_ = read_pos_.load(std::memory_order_acquire);
      if (w - cached_read_ >= Capacity) return false;
    }
    slots_[w & (Capacity - 1)] = m;
    write_pos_.store(w + 1, std::memory_order_release);
    return true;
  }

  /**
   * @brief Attempts to dequeue the oldest pending message without blocking.
   * @param out Destination receiving the dequeued message on success.
   * @return `true` if a message was popped; `false` if empty.
   */
  bool TryPop(Msg& out) noexcept {
    const std::uint64_t r = read_pos_.load(std::memory_order_relaxed);
    if (r == cached_write_) {
      cached_write_ = write_pos_.load(std::memory_order_acquire);
      if (r == cached_write_) return false;
    }
    out = slots_[r & (Capacity - 1)];
    read_pos_.store(r + 1, std::memory_order_release);
    return true;
  }

 private:
  alignas(128) std::atomic<std::uint64_t> write_pos_{0};
  std::uint64_t cached_read_ = 0;
  alignas(128) std::atomic<std::uint64_t> read_pos_{0};
  std::uint64_t cached_write_ = 0;
  std::array<Msg, Capacity> slots_{};
};

/**
 * @brief Design 5B: Partitioned Shard-Per-Core Engine (modeled on ScyllaDB /
 *        Seastar & DragonflyDB `DashTable`).
 *
 * Core `c` exclusively owns `partitions_[c]` (a plain single-threaded
 * `absl::flat_hash_map`, zero locks, zero atomics, `1x` total RAM).
 * Supports both:
 *   1. Key-Affine Ingress Routing (`OwnerCore(key) == core_id` -> 100% local),
 *   2. Unrouted Cross-Core SPSC Dispatch (any worker thread forwards remote
 *      operations over `SpscCoreChannel` to the owner core).
 */
class ShardPerCoreSessionEngine {
 public:
  static constexpr std::size_t kMaxCores = 16;

  /**
   * @brief Constructs `num_cores` isolated partitions (clamped to
   *        `[1, kMaxCores]`) and allocates the all-to-all SPSC dispatch mesh.
   * @param num_cores Active core partition count.
   * @param total_initial_capacity Total initial entry capacity across cores.
   */
  explicit ShardPerCoreSessionEngine(std::size_t num_cores,
                                     std::size_t total_initial_capacity)
      : num_cores_(std::clamp<std::size_t>(num_cores, 1, kMaxCores)),
        channels_(kMaxCores * kMaxCores) {
    const std::size_t per_core =
        std::max<std::size_t>(64, total_initial_capacity / num_cores_);
    for (std::size_t c = 0; c < num_cores_; ++c) {
      partitions_[c].map.reserve(per_core);
    }
  }

  /**
   * @brief Computes deterministic owner core in `[0, num_cores_)` for `key`.
   * @param key 64-bit session key.
   * @return Owning partition core index in `[0, num_cores_)`.
   */
  std::size_t OwnerCore(std::uint64_t key) const noexcept {
    return static_cast<std::size_t>(SplitMix64(key ^ 0xA5A5A5A55A5A5A5AULL) %
                                    num_cores_);
  }

  /**
   * @brief Populates initial session directly into its owner partition prior to
   *        starting worker threads.
   * @param key Session token key.
   * @param s Initial session state value.
   */
  void SeedInitial(std::uint64_t key, const SessionState& s) {
    partitions_[OwnerCore(key)].map.insert_or_assign(key, s);
  }

  /**
   * @brief Executes a single operation directly on `core_id`'s private map
   *        (zero locks, zero atomics).
   * @param core_id Owning partition index in `[0, num_cores_)`.
   * @param op Session trace operation to apply.
   * @return Deterministic 64-bit checksum contribution for `op`.
   */
  std::uint64_t ExecuteLocalOp(std::size_t core_id, const SessionTraceOp& op) {
    auto& map = partitions_[core_id].map;
    switch (op.kind) {
      case TraceOpKind::kRead: {
        auto it = map.find(op.key);
        return (it != map.end()) ? it->second.Digest() : 0ULL;
      }
      case TraceOpKind::kUpdateQuotaInPlace: {
        auto it = map.find(op.key);
        if (it == map.end()) return 0ULL;
        if (it->second.quota_remaining > 0) --it->second.quota_remaining;
        ++it->second.requests_served;
        return it->second.quota_remaining;
      }
      case TraceOpKind::kUpsert: {
        map.insert_or_assign(op.key, MakeSessionValue(op.arg));
        return 1ULL;
      }
      case TraceOpKind::kErase: {
        return map.erase(op.key) > 0 ? 1ULL : 0ULL;
      }
    }
    return 0ULL;
  }

  /**
   * @brief Executes an unrouted worker batch across `num_cores_` cooperative
   *        pinned cores using lock-free SPSC channels when `OwnerCore != tid`.
   * @param traces Per-core incoming operation batches (size `>= num_cores_`).
   * @param pin_cores If `true`, pins each worker thread to its matching CPU ID.
   * @return Combined XOR verification checksum across all cores.
   */
  std::uint64_t RunUnroutedMesh(
      const std::vector<std::vector<SessionTraceOp>>& traces, bool pin_cores) {
    if (traces.size() < num_cores_) return 0ULL;
    std::atomic<std::size_t> finished_producers{0};
    std::vector<std::uint64_t> core_checksums(num_cores_, 0ULL);
    std::barrier sync_start(static_cast<std::ptrdiff_t>(num_cores_));

    auto drain_inbox = [&](std::size_t me) -> std::uint64_t {
      std::uint64_t acc = 0;
      SessionTraceOp incoming{};
      for (std::size_t src = 0; src < num_cores_; ++src) {
        if (src == me) continue;
        std::size_t drained = 0;
        while (drained < 64 && Channel(src, me).TryPop(incoming)) {
          acc ^= ExecuteLocalOp(me, incoming);
          ++drained;
        }
      }
      return acc;
    };

    std::vector<std::thread> workers;
    workers.reserve(num_cores_);
    for (std::size_t c = 0; c < num_cores_; ++c) {
      workers.emplace_back([&, c]() {
        if (pin_cores) PinCurrentThreadToCpu(static_cast<int>(c));
        sync_start.arrive_and_wait();

        std::uint64_t local_sum = 0;
        const auto& my_ops = traces[c];
        for (std::size_t i = 0; i < my_ops.size(); ++i) {
          if ((i & 31U) == 0U) {
            local_sum ^= drain_inbox(c);
          }
          const auto& op = my_ops[i];
          const std::size_t dst = OwnerCore(op.key);
          if (dst == c) {
            local_sum ^= ExecuteLocalOp(c, op);
          } else {
            while (!Channel(c, dst).TryPush(op)) {
              local_sum ^= drain_inbox(c);
            }
          }
        }
        finished_producers.fetch_add(1, std::memory_order_release);
        while (finished_producers.load(std::memory_order_acquire) <
               num_cores_) {
          local_sum ^= drain_inbox(c);
        }
        // Final drain pass after all producers finish
        for (int pass = 0; pass < 4; ++pass) {
          for (std::size_t src = 0; src < num_cores_; ++src) {
            if (src == c) continue;
            SessionTraceOp incoming{};
            while (Channel(src, c).TryPop(incoming)) {
              local_sum ^= ExecuteLocalOp(c, incoming);
            }
          }
        }
        core_checksums[c] = local_sum;
      });
    }
    for (auto& th : workers) th.join();

    std::uint64_t total = 0;
    for (std::uint64_t cs : core_checksums) total ^= cs;
    return total;
  }

  /**
   * @brief Sums entry counts across all core-local partitions (call when
   *        quiescent).
   * @return Total number of sessions stored across all cores.
   */
  std::size_t ApproxSize() const {
    std::size_t sum = 0;
    for (std::size_t c = 0; c < num_cores_; ++c) {
      sum += partitions_[c].map.size();
    }
    return sum;
  }

 private:
  struct alignas(128) CorePartition {
    absl::flat_hash_map<std::uint64_t, SessionState, SplitMix64Hasher> map;
  };

  SpscCoreChannel<SessionTraceOp, 1024>& Channel(std::size_t src,
                                                 std::size_t dst) noexcept {
    return channels_[src * kMaxCores + dst];
  }

  std::size_t num_cores_;
  std::array<CorePartition, kMaxCores> partitions_;
  std::vector<SpscCoreChannel<SessionTraceOp, 1024>> channels_;
};

// =============================================================================
// 5. Generic Multi-Threaded Workload Execution Helpers (Pinned + Verified)
// =============================================================================

/** @brief Summary result returned by multi-threaded gateway benchmark runs. */
struct WorkloadRunMetrics {
  double elapsed_sec = 0.0;
  double million_ops_per_sec = 0.0;
  std::uint64_t checksum = 0;
  std::size_t final_size = 0;
};

/**
 * @brief Populates `num_keys` initial `FeaturePolicyValue` entries into `map`
 *        with pre-timed `HeapChurnGuard` aging.
 * @tparam MapT Concurrent policy map adapter type.
 * @param map Target map instance to populate.
 * @param num_keys Number of initial policy entries to insert.
 * @param age_heap When `true`, interleaves mixed-size allocator churn before
 *        releasing setup buffers.
 */
template <typename MapT>
void PopulateAgedPolicyMap(MapT& map, std::size_t num_keys, bool age_heap) {
  HeapChurnGuard churn;
  for (std::size_t i = 0; i < num_keys; ++i) {
    map.Upsert(MakePolicyKey(i), MakePolicyValue(i));
    if (age_heap) churn.InterleaveStep(i);
  }
  churn.ReleaseSetupNoise();
}

/**
 * @brief Populates `num_keys` initial `SessionState` entries into `map` with
 *        pre-timed `HeapChurnGuard` aging.
 * @tparam MapT Concurrent session map adapter type.
 * @param map Target map instance to populate.
 * @param num_keys Number of initial session entries to insert.
 * @param age_heap When `true`, interleaves mixed-size allocator churn before
 *        releasing setup buffers.
 */
template <typename MapT>
void PopulateAgedSessionMap(MapT& map, std::size_t num_keys, bool age_heap) {
  HeapChurnGuard churn;
  for (std::size_t i = 0; i < num_keys; ++i) {
    map.Upsert(MakeSessionKey(i), MakeSessionValue(i));
    if (age_heap) churn.InterleaveStep(i);
  }
  churn.ReleaseSetupNoise();
}

/**
 * @brief Executes Story 1 Policy traces across `traces.size()` synchronized,
 *        optionally core-pinned worker threads.
 * @tparam MapT Concurrent policy map adapter type.
 * @param map Target policy map under test.
 * @param traces Per-thread pre-generated policy operation traces.
 * @param pin_cores If `true`, pins thread `t` to logical CPU `t`.
 * @return Aggregated timing, throughput, checksum, and final size metrics.
 */
template <typename MapT>
WorkloadRunMetrics ExecutePolicyWorkload(
    MapT& map, const std::vector<std::vector<PolicyTraceOp>>& traces,
    bool pin_cores = true) {
  if (traces.empty()) return {};
  const std::size_t num_threads = traces.size();
  std::barrier start_barrier(static_cast<std::ptrdiff_t>(num_threads + 1));
  std::vector<std::uint64_t> thread_sums(num_threads, 0ULL);
  std::vector<std::thread> threads;
  threads.reserve(num_threads);

  for (std::size_t t = 0; t < num_threads; ++t) {
    threads.emplace_back([&, t]() {
      if (pin_cores) PinCurrentThreadToCpu(static_cast<int>(t));
      start_barrier.arrive_and_wait();
      std::uint64_t acc = 0;
      for (const auto& op : traces[t]) {
        if (op.kind == TraceOpKind::kRead) {
          std::uint64_t d = 0;
          if (map.ReadVisit(op.key, [&](const FeaturePolicyValue& v) {
                d = v.Digest();
              })) {
            acc ^= d;
          }
        } else {
          FeaturePolicyValue v = MakePolicyValue(op.new_rps);
          v.rate_limit_rps = op.new_rps;
          map.Upsert(op.key, v);
          acc ^= static_cast<std::uint64_t>(op.new_rps);
        }
      }
      thread_sums[t] = acc;
    });
  }

  start_barrier.arrive_and_wait();
  const auto t0 = std::chrono::steady_clock::now();
  for (auto& th : threads) th.join();
  const auto t1 = std::chrono::steady_clock::now();

  const double sec =
      std::max(1e-12, std::chrono::duration<double>(t1 - t0).count());
  const std::size_t total_ops = num_threads * traces[0].size();
  std::uint64_t cs = 0;
  for (std::uint64_t s : thread_sums) cs ^= s;

  return WorkloadRunMetrics{
      .elapsed_sec = sec,
      .million_ops_per_sec = (static_cast<double>(total_ops) / sec) / 1.0e6,
      .checksum = cs,
      .final_size = map.ApproxSize(),
  };
}

/**
 * @brief Executes Story 2 Session Eviction Churn traces across `traces.size()`
 *        synchronized, optionally core-pinned worker threads.
 * @tparam MapT Concurrent session map adapter type.
 * @param map Target session map under test.
 * @param traces Per-thread pre-generated session churn traces.
 * @param pin_cores If `true`, pins thread `t` to logical CPU `t`.
 * @return Aggregated timing, throughput, checksum, and final size metrics.
 */
template <typename MapT>
WorkloadRunMetrics ExecuteSessionChurnWorkload(
    MapT& map, const std::vector<std::vector<SessionTraceOp>>& traces,
    bool pin_cores = true) {
  if (traces.empty()) return {};
  const std::size_t num_threads = traces.size();
  std::barrier start_barrier(static_cast<std::ptrdiff_t>(num_threads + 1));
  std::vector<std::uint64_t> thread_sums(num_threads, 0ULL);
  std::vector<std::thread> threads;
  threads.reserve(num_threads);

  for (std::size_t t = 0; t < num_threads; ++t) {
    threads.emplace_back([&, t]() {
      if (pin_cores) PinCurrentThreadToCpu(static_cast<int>(t));
      start_barrier.arrive_and_wait();
      std::uint64_t acc = 0;
      for (const auto& op : traces[t]) {
        switch (op.kind) {
          case TraceOpKind::kRead: {
            std::uint64_t d = 0;
            if (map.ReadVisit(op.key,
                              [&](const SessionState& s) { d = s.Digest(); })) {
              acc ^= d;
            }
            break;
          }
          case TraceOpKind::kUpdateQuotaInPlace: {
            std::uint64_t q = 0;
            if (map.UpdateInPlace(op.key, [&](SessionState& s) {
                  if (s.quota_remaining > 0) --s.quota_remaining;
                  ++s.requests_served;
                  q = s.quota_remaining;
                })) {
              acc ^= q;
            }
            break;
          }
          case TraceOpKind::kUpsert: {
            map.Upsert(op.key, MakeSessionValue(op.arg));
            acc ^= 1ULL;
            break;
          }
          case TraceOpKind::kErase: {
            if (map.Erase(op.key)) acc ^= 2ULL;
            break;
          }
        }
      }
      thread_sums[t] = acc;
    });
  }

  start_barrier.arrive_and_wait();
  const auto t0 = std::chrono::steady_clock::now();
  for (auto& th : threads) th.join();
  const auto t1 = std::chrono::steady_clock::now();

  const double sec =
      std::max(1e-12, std::chrono::duration<double>(t1 - t0).count());
  const std::size_t total_ops = num_threads * traces[0].size();
  std::uint64_t cs = 0;
  for (std::uint64_t s : thread_sums) cs ^= s;

  return WorkloadRunMetrics{
      .elapsed_sec = sec,
      .million_ops_per_sec = (static_cast<double>(total_ops) / sec) / 1.0e6,
      .checksum = cs,
      .final_size = map.ApproxSize(),
  };
}

}  // namespace hotpath::episode19

#endif  // HOTPATH_COMMON_CONCURRENT_MAPS_CONCURRENT_MAPS_H_
