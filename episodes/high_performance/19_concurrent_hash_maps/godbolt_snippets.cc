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
 * @file godbolt_snippets.cc
 * @brief Self-contained C++20 Compiler Explorer (Godbolt) comparison of the
 *        three core hot-key read paths on x86-64:
 *          1. Reader-Writer Spinlock (`lock cmpxchg` + `lock xadd` RFO writes
 *             mutating the shared bucket/group cache line on every lookup).
 *          2. Hazard-Pointer / Acquire-Protected Read (writes only to the
 *             caller's thread-local hazard slot; shared bucket/node stays in
 *             MESI `Shared (S)` state with zero `lock` instructions).
 *          3. Shard-Per-Core Local Read (zero atomics, constant-stride probe).
 */

#include <immintrin.h>

#include <atomic>
#include <cstddef>
#include <cstdint>

namespace hotpath::episode19::godbolt {

/**
 * @brief 64-byte cache-line-aligned policy node matching `FeaturePolicyValue`
 *        for x86-64 hot-key read-path disassembly comparisons.
 */
struct alignas(64) PolicyNode {
  std::uint64_t tenant_id;
  std::uint64_t route_group_id;
  std::uint64_t policy_version;
  std::uint32_t rate_limit_rps;
  std::uint32_t burst_tokens;
  std::atomic<PolicyNode*> next;
};

/**
 * @brief 64-byte cache-line-aligned bucket holding a shared reader-writer
 *        spinlock word (`rw_state`) alongside its inline `PolicyNode*` pointer.
 */
struct alignas(64) GroupRwSpinlockBucket {
  std::atomic<std::uint32_t> rw_state{0};
  PolicyNode* inline_slot = nullptr;
};

/**
 * @brief Path 1: Group/Bucket Reader-Writer Spinlock Lookup (models
 *        `tbb::const_accessor` and `boost::detail::foa::rw_spinlock`).
 *        Notice the two atomic RMW (`lock cmpxchg` / `lock xadd`) instructions
 *        invalidating other cores' L1/L2 copies of `rw_state` on hot keys.
 * @param bucket Shared bucket protected by reader-writer spinlock `rw_state`.
 * @param tenant_id Target tenant identifier to match.
 * @return Matching `rate_limit_rps`, or `0` if absent.
 */
std::uint32_t LookupWithGroupRwSpinlock(GroupRwSpinlockBucket& bucket,
                                        std::uint64_t tenant_id) noexcept {
  for (;;) {
    std::uint32_t st = bucket.rw_state.load(std::memory_order_relaxed);
    if ((st & 0xC0000000U) == 0U && bucket.rw_state.compare_exchange_weak(
                                        st, st + 1U, std::memory_order_acquire,
                                        std::memory_order_relaxed)) {
      break;
    }
    _mm_pause();
  }

  std::uint32_t rps = 0;
  const PolicyNode* node = bucket.inline_slot;
  if (node != nullptr && node->tenant_id == tenant_id) {
    rps = node->rate_limit_rps;
  }

  bucket.rw_state.fetch_sub(1U, std::memory_order_release);
  return rps;
}

/**
 * @brief Cache-line-isolated thread-local hazard pointer publication slot.
 */
struct alignas(64) ThreadLocalHazardSlot {
  std::atomic<const PolicyNode*> active_ptr{nullptr};
};

/**
 * @brief Path 2: Wait-Free Reader via Thread-Local Hazard Slot (models
 *        `folly::ConcurrentHashMap` & C++26 `std::hazard_pointer` fast path).
 *        Writes only to `tls_slot` (core-local Modified `M` line); reads
 *        `bucket_head` and `*node` via plain x86-64 `mov` in MESI `Shared (S)`.
 * @param bucket_head Atomic pointer to the bucket's head policy node.
 * @param tls_slot Caller's core-local hazard pointer publication slot.
 * @param tenant_id Target tenant identifier to match.
 * @return Matching `rate_limit_rps`, or `0` if absent.
 */
std::uint32_t LookupWithHazardSlot(const std::atomic<PolicyNode*>& bucket_head,
                                   ThreadLocalHazardSlot& tls_slot,
                                   std::uint64_t tenant_id) noexcept {
  PolicyNode* candidate = bucket_head.load(std::memory_order_acquire);
  for (;;) {
    tls_slot.active_ptr.store(candidate, std::memory_order_release);
    // Asymmetric / store-load validation against bucket_head
    std::atomic_signal_fence(std::memory_order_seq_cst);
    PolicyNode* confirm = bucket_head.load(std::memory_order_acquire);
    if (candidate == confirm) break;
    candidate = confirm;
  }

  std::uint32_t rps = 0;
  if (candidate != nullptr && candidate->tenant_id == tenant_id) {
    rps = candidate->rate_limit_rps;
  }
  tls_slot.active_ptr.store(nullptr, std::memory_order_release);
  return rps;
}

/**
 * @struct ShardLocalLookupQuery
 * @brief Core-private partition table view and precomputed key hash/tenant ID.
 */
struct ShardLocalLookupQuery {
  const PolicyNode* local_slots = nullptr;
  std::size_t mask = 0;
  std::uint64_t hash = 0;
  std::uint64_t tenant_id = 0;
};

/**
 * @brief Path 3: Shard-Per-Core Private Partition Lookup (models ScyllaDB /
 *        Seastar & DragonflyDB when key is routed to its owner core).
 *        Zero atomic fences, zero locks, pure L1/L2 loads.
 * @param query Core-private table view, power-of-two mask, hash, and tenant ID.
 * @return Matching `rate_limit_rps`, or `0` if absent.
 */
std::uint32_t LookupShardPerCoreLocal(ShardLocalLookupQuery query) noexcept {
  const PolicyNode& slot = query.local_slots[query.hash & query.mask];
  return (slot.tenant_id == query.tenant_id) ? slot.rate_limit_rps : 0U;
}

}  // namespace hotpath::episode19::godbolt
