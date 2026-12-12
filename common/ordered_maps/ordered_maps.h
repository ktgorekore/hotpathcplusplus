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
 * @file ordered_maps.h
 * @brief Core data structures, macro workflow engines (`BufferedFlatWindow`,
 *        `EnvoyRingHashLb`, `EnvoyMaglevLb`, `DualIndexStdMapEngine`,
 *        `DualIndexBtreeEngine`), deterministic PRNG, and heap-aging utilities
 *        for Episode 20 ("Ordered Maps, From the CPU Up").
 */

#ifndef HOTPATH_COMMON_ORDERED_MAPS_ORDERED_MAPS_H_
#define HOTPATH_COMMON_ORDERED_MAPS_ORDERED_MAPS_H_

#include <pthread.h>
#include <sched.h>

#include <algorithm>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <map>
#include <memory>
#include <new>
#include <string>
#include <type_traits>
#include <utility>
#include <vector>

#include "absl/container/btree_map.h"
#include "absl/container/flat_hash_map.h"
#include "absl/container/flat_hash_set.h"

namespace hotpath::episode20 {

/**
 * @brief Timestamped usage/scheduled-task record in `EventWindowEngine` (32B).
 *
 * Models an active event in a real-time metering window or delayed-job service
 * (analogous to Redis ZSET / Prometheus TSDB / ScyllaDB & Cassandra rows).
 * Keyed by a unique 64-bit `timestamp_key = (timestamp_us << 20) | seq`.
 */
struct alignas(8) ScheduledEvent {
  uint64_t job_id = 0;
  uint64_t tenant_id = 0;
  uint64_t usage_units = 0;
  uint32_t route_tier = 0;
  uint32_t status_flags = 0;
};
static_assert(sizeof(ScheduledEvent) == 32,
              "ScheduledEvent must stay 32 bytes.");
static_assert(std::is_trivially_copyable_v<ScheduledEvent>);

/**
 * @brief Large 256-byte event payload demonstrating B-Tree inline fanout decay
 *        versus storing an 8-byte out-of-line slab handle.
 */
struct alignas(8) FatScheduledEvent {
  uint64_t job_id = 0;
  uint64_t tenant_id = 0;
  uint64_t usage_units = 0;
  uint64_t metadata_words[29] = {};
};
static_assert(sizeof(FatScheduledEvent) == 256,
              "FatScheduledEvent must stay 256 bytes.");

/**
 * @brief Shared physical backend host descriptor in Envoy load balancing (32B).
 *
 * Stored ONCE per physical backend host in a shared host vector—never
 * duplicated by value across virtual consistent-hash ring tokens.
 */
struct alignas(8) EnvoyHost {
  uint64_t host_id = 0;
  uint64_t ewma_latency_ns = 0;
  uint32_t ipv4_addr = 0;
  uint16_t port = 0;
  uint16_t weight = 1;
  uint32_t zone_id = 0;
  uint32_t health_flags = 1;
};
static_assert(sizeof(EnvoyHost) == 32, "EnvoyHost must stay 32 bytes.");

/**
 * @brief Compact virtual token on an Envoy Ketama consistent-hash ring (16B).
 *
 * Matches Envoy's `ring_hash_lb.h` architecture: maps a 64-bit ring hash to a
 * shared `host_index` rather than duplicating mutable host telemetry.
 */
struct alignas(8) EnvoyRingEntry {
  uint64_t hash = 0;
  uint32_t host_index = 0;
  uint32_t flags = 0;
};
static_assert(sizeof(EnvoyRingEntry) == 16,
              "EnvoyRingEntry must stay 16 bytes.");

/**
 * @brief Fast, deterministic SplitMix64 PRNG for reproducible C++/Java parity.
 */
class SplitMix64 {
 public:
  /**
   * @brief Constructs a SplitMix64 generator with a deterministic seed.
   * @param seed Initial 64-bit state.
   */
  explicit constexpr SplitMix64(uint64_t seed) noexcept : state_(seed) {}

  /**
   * @brief Advances state and returns the next 64-bit pseudo-random integer.
   * @return 64-bit unsigned pseudo-random value.
   */
  constexpr uint64_t Next() noexcept {
    uint64_t z = (state_ += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
  }

  /**
   * @brief Returns a deterministic value in `[0, bound)`.
   * @param bound Exclusive upper bound (must be > 0).
   * @return Pseudo-random index in `[0, bound)`.
   */
  constexpr size_t NextBounded(size_t bound) noexcept {
    return static_cast<size_t>(Next() % bound);
  }

 private:
  uint64_t state_;
};

/**
 * @brief Bijective 64-bit avalanche mixer matching Sebastiano Vigna's
 * SplitMix64.
 * @param x Input 64-bit integer.
 * @return Mixed 64-bit integer.
 */
inline constexpr uint64_t MixKey64(uint64_t x) noexcept {
  x += 0x9e3779b97f4a7c15ULL;
  x = (x ^ (x >> 30)) * 0xbf58476d1ce4e5b9ULL;
  x = (x ^ (x >> 27)) * 0x94d049bb133111ebULL;
  return x ^ (x >> 31);
}

/**
 * @brief Creates a ScheduledEvent deterministically from its timestamp key.
 * @param ts_key Unique 64-bit timestamp key.
 * @param job_id Logical job/event identifier.
 * @return Populated 32-byte ScheduledEvent.
 */
inline constexpr ScheduledEvent MakeScheduledEvent(uint64_t ts_key,
                                                   uint64_t job_id) noexcept {
  return ScheduledEvent{
      .job_id = job_id,
      .tenant_id = (ts_key >> 12) & 0x3FFFULL,
      .usage_units = 10ULL + (ts_key & 0xFFULL),
      .route_tier = static_cast<uint32_t>((job_id >> 4) & 0x7U),
      .status_flags = 1U,
  };
}

/**
 * @brief Pins the calling thread to a specific Linux CPU core.
 * @param cpu_id Target logical CPU ID.
 * @return True if affinity succeeded.
 */
inline bool PinCurrentThreadToCpu(int cpu_id) {
  cpu_set_t cpuset;
  CPU_ZERO(&cpuset);
  CPU_SET(cpu_id, &cpuset);
  return pthread_setaffinity_np(pthread_self(), sizeof(cpu_set_t), &cpuset) ==
         0;
}

/**
 * @brief Reads current process resident set size (VmRSS) from
 * /proc/self/status.
 * @return Resident memory in KiB, or 0 if unavailable.
 */
inline size_t ReadProcessVmRssKib() {
  std::ifstream in("/proc/self/status");
  std::string line;
  while (std::getline(in, line)) {
    if (line.rfind("VmRSS:", 0) == 0) {
      return static_cast<size_t>(std::strtoull(line.c_str() + 6, nullptr, 10));
    }
  }
  return 0;
}

/**
 * @brief Fragments glibc allocator bins realistically before tree population.
 */
class HeapAgingGuard {
 public:
  /**
   * @brief Allocates and partially frees mixed-size blocks to age heap bins.
   * @param num_blocks Number of temporary allocations.
   * @param seed PRNG seed.
   */
  explicit HeapAgingGuard(size_t num_blocks, uint64_t seed = 0xE20A6EULL) {
    SplitMix64 rng(seed);
    std::vector<void*> all_ptrs;
    all_ptrs.reserve(num_blocks);
    static constexpr size_t kSizes[6] = {32, 48, 64, 96, 160, 320};
    for (size_t i = 0; i < num_blocks; ++i) {
      const size_t sz = kSizes[rng.NextBounded(6)];
      void* p = ::operator new(sz);
      *static_cast<uint8_t*>(p) = static_cast<uint8_t>(i & 0xFFU);
      all_ptrs.push_back(p);
    }
    for (size_t i = all_ptrs.size(); i > 1; --i) {
      std::swap(all_ptrs[i - 1], all_ptrs[rng.NextBounded(i)]);
    }
    const size_t half = all_ptrs.size() / 2;
    for (size_t i = 0; i < half; ++i) {
      ::operator delete(all_ptrs[i]);
    }
    survivors_.assign(all_ptrs.begin() + static_cast<std::ptrdiff_t>(half),
                      all_ptrs.end());
  }

  /**
   * @brief Destroys the guard and frees remaining aging blocks.
   */
  ~HeapAgingGuard() { Release(); }

  HeapAgingGuard(const HeapAgingGuard&) = delete;
  HeapAgingGuard& operator=(const HeapAgingGuard&) = delete;

  /**
   * @brief Frees remaining aging scaffolding blocks.
   */
  void Release() {
    for (void* p : survivors_) {
      ::operator delete(p);
    }
    survivors_.clear();
  }

 private:
  std::vector<void*> survivors_;
};

/**
 * @brief Tracks live and peak heap bytes requested through CountingAllocator.
 */
struct AllocStats {
  std::atomic<size_t> live_bytes{0};
  std::atomic<size_t> peak_bytes{0};
  std::atomic<size_t> live_allocs{0};
  std::atomic<size_t> total_allocs{0};

  /**
   * @brief Resets all live and cumulative allocation counters to zero.
   */
  void Reset() noexcept {
    live_bytes.store(0, std::memory_order_relaxed);
    peak_bytes.store(0, std::memory_order_relaxed);
    live_allocs.store(0, std::memory_order_relaxed);
    total_allocs.store(0, std::memory_order_relaxed);
  }

  /**
   * @brief Records an allocation of `bytes`.
   * @param bytes Requested byte count.
   */
  void RecordAlloc(size_t bytes) noexcept {
    const size_t cur =
        live_bytes.fetch_add(bytes, std::memory_order_relaxed) + bytes;
    size_t prev = peak_bytes.load(std::memory_order_relaxed);
    while (cur > prev && !peak_bytes.compare_exchange_weak(
                             prev, cur, std::memory_order_relaxed)) {
    }
    live_allocs.fetch_add(1, std::memory_order_relaxed);
    total_allocs.fetch_add(1, std::memory_order_relaxed);
  }

  /**
   * @brief Records a deallocation of `bytes`.
   * @param bytes Released byte count.
   */
  void RecordFree(size_t bytes) noexcept {
    live_bytes.fetch_sub(bytes, std::memory_order_relaxed);
    live_allocs.fetch_sub(1, std::memory_order_relaxed);
  }
};

/**
 * @brief Standard C++ stateful allocator accounting exact container heap bytes.
 * @tparam T Element type.
 */
template <typename T>
class CountingAllocator {
 public:
  using value_type = T;

  /**
   * @brief Binds allocator to an AllocStats counter sink.
   * @param stats Non-owning pointer to counters.
   */
  explicit CountingAllocator(AllocStats* stats) noexcept : stats_(stats) {}

  /**
   * @brief Rebinding copy constructor sharing the underlying AllocStats sink.
   * @tparam U Source element type.
   * @param other Source CountingAllocator.
   */
  template <typename U>
  CountingAllocator(const CountingAllocator<U>& other) noexcept
      : stats_(other.stats()) {}

  /**
   * @brief Allocates storage for `n` items of type T.
   * @param n Element count.
   * @return Uninitialized pointer.
   */
  [[nodiscard]] T* allocate(size_t n) {
    const size_t bytes = n * sizeof(T);
    if (stats_ != nullptr) stats_->RecordAlloc(bytes);
    if constexpr (alignof(T) > __STDCPP_DEFAULT_NEW_ALIGNMENT__) {
      return static_cast<T*>(
          ::operator new(bytes, std::align_val_t{alignof(T)}));
    } else {
      return static_cast<T*>(::operator new(bytes));
    }
  }

  /**
   * @brief Deallocates storage for `n` items of type T.
   * @param p Pointer previously allocated.
   * @param n Element count.
   */
  void deallocate(T* p, size_t n) noexcept {
    const size_t bytes = n * sizeof(T);
    if (stats_ != nullptr) stats_->RecordFree(bytes);
    if constexpr (alignof(T) > __STDCPP_DEFAULT_NEW_ALIGNMENT__) {
      ::operator delete(p, std::align_val_t{alignof(T)});
    } else {
      ::operator delete(p);
    }
  }

  /**
   * @brief Returns bound AllocStats pointer.
   * @return Non-owning AllocStats pointer.
   */
  AllocStats* stats() const noexcept { return stats_; }

  /**
   * @brief Equality comparison required by C++ Allocator named requirements.
   * @tparam U Right-hand element type.
   * @param rhs Right-hand allocator.
   * @return True if both allocators share the same AllocStats sink.
   */
  template <typename U>
  bool operator==(const CountingAllocator<U>& rhs) const noexcept {
    return stats_ == rhs.stats();
  }

  /**
   * @brief Inequality comparison required by C++ Allocator named requirements.
   * @tparam U Right-hand element type.
   * @param rhs Right-hand allocator.
   * @return True if allocators refer to different AllocStats sinks.
   */
  template <typename U>
  bool operator!=(const CountingAllocator<U>& rhs) const noexcept {
    return stats_ != rhs.stats();
  }

 private:
  AllocStats* stats_;
};

/**
 * @brief Branchless lower_bound index search (Khuong & Morin / Skarupke).
 *
 * Used strictly in our cautionary micro-vs-macro cache/DRAM experiment showing
 * where `cmov` eliminates branch misses in L1/L2 yet stalls in DRAM.
 *
 * @tparam Key Ordered key type.
 * @param data Pointer to sorted array.
 * @param n Array length.
 * @param target Search key.
 * @return First index with `data[idx] >= target`, or `n`.
 */
template <typename Key>
inline size_t BranchlessLowerBoundIndex(const Key* data, size_t n,
                                        const Key& target) noexcept {
  if (n == 0) return 0;
  const Key* base = data;
  size_t len = n;
  while (len > 1) {
    const size_t half = len >> 1;
    base += (base[half] < target) ? half : 0;
    len -= half;
  }
  base += (*base < target) ? 1 : 0;
  return static_cast<size_t>(base - data);
}

/**
 * @brief C++23 WG21 P0429R9-faithful Structure-of-Arrays flat sorted map.
 *
 * Separates sorted `keys_` from `values_` so binary searches pack 8 64-bit keys
 * per 64-byte cache line without dragging 32B payloads into L1/L2 cache, while
 * ordered window scans stream sequentially across `values_`.
 *
 * @tparam Key Ordered key type.
 * @tparam Value Mapped value type.
 * @tparam KeyAlloc Key vector allocator.
 * @tparam ValAlloc Value vector allocator.
 */
template <typename Key, typename Value, typename KeyAlloc = std::allocator<Key>,
          typename ValAlloc = std::allocator<Value>>
class SoaFlatMap {
 public:
  /**
   * @brief Constructs an empty SoaFlatMap with default allocators.
   */
  SoaFlatMap() = default;

  /**
   * @brief Constructs an empty SoaFlatMap with explicit key/value allocators.
   * @param k_alloc Allocator for `keys_`.
   * @param v_alloc Allocator for `values_`.
   */
  SoaFlatMap(const KeyAlloc& k_alloc, const ValAlloc& v_alloc)
      : keys_(k_alloc), values_(v_alloc) {}

  /**
   * @brief Bulk-builds the sorted map in O(N log N) from unsorted pairs.
   * @param entries Unsorted (key, value) vector.
   */
  void BuildFromUnsorted(std::vector<std::pair<Key, Value>> entries) {
    std::sort(entries.begin(), entries.end(),
              [](const auto& a, const auto& b) { return a.first < b.first; });
    keys_.clear();
    values_.clear();
    keys_.reserve(entries.size());
    values_.reserve(entries.size());
    for (auto& kv : entries) {
      if (!keys_.empty() && keys_.back() == kv.first) {
        values_.back() = std::move(kv.second);
      } else {
        keys_.push_back(std::move(kv.first));
        values_.push_back(std::move(kv.second));
      }
    }
  }

  /**
   * @brief Assigns pre-sorted, deduplicated key and value buffers directly.
   * @param sorted_keys Sorted unique keys.
   * @param sorted_vals Parallel mapped values.
   */
  void AssignSorted(std::vector<Key, KeyAlloc> sorted_keys,
                    std::vector<Value, ValAlloc> sorted_vals) {
    keys_ = std::move(sorted_keys);
    values_ = std::move(sorted_vals);
  }

  /**
   * @brief Pre-allocates capacity in both underlying key and value vectors.
   * @param cap Desired element capacity.
   */
  void reserve(size_t cap) {
    keys_.reserve(cap);
    values_.reserve(cap);
  }

  /**
   * @brief Returns the number of stored entries.
   * @return Active entry count.
   */
  size_t size() const noexcept { return keys_.size(); }

  /**
   * @brief Returns whether the map holds zero entries.
   * @return True if `size() == 0`.
   */
  bool empty() const noexcept { return keys_.empty(); }

  /**
   * @brief Removes all entries while retaining vector capacity.
   */
  void clear() noexcept {
    keys_.clear();
    values_.clear();
  }

  /**
   * @brief Returns read-only view of the contiguous sorted key vector.
   * @return Const reference to `keys_`.
   */
  const std::vector<Key, KeyAlloc>& keys() const noexcept { return keys_; }

  /**
   * @brief Returns read-only view of the contiguous mapped-value vector.
   * @return Const reference to `values_`.
   */
  const std::vector<Value, ValAlloc>& values() const noexcept {
    return values_;
  }

  /**
   * @brief Standard std::lower_bound index lookup.
   * @param key Target key.
   * @return First index >= `key`, or `size()`.
   */
  size_t LowerBoundIndex(const Key& key) const noexcept {
    auto it = std::lower_bound(keys_.begin(), keys_.end(), key);
    return static_cast<size_t>(it - keys_.begin());
  }

  /**
   * @brief Exact key lookup returning const pointer or nullptr.
   * @param key Target key.
   * @return Pointer to mapped value, or nullptr if absent.
   */
  const Value* Find(const Key& key) const noexcept {
    const size_t idx = LowerBoundIndex(key);
    if (idx < keys_.size() && keys_[idx] == key) {
      return &values_[idx];
    }
    return nullptr;
  }

  /**
   * @brief Single-element sorted insert/update (O(N) memmove shift).
   * @param key Key to insert or assign.
   * @param value Payload to store.
   * @return True if newly inserted, false if updated.
   */
  bool InsertOrAssign(const Key& key, const Value& value) {
    const size_t idx = LowerBoundIndex(key);
    if (idx < keys_.size() && keys_[idx] == key) {
      values_[idx] = value;
      return false;
    }
    const auto diff = static_cast<std::ptrdiff_t>(idx);
    keys_.insert(keys_.begin() + diff, key);
    values_.insert(values_.begin() + diff, value);
    return true;
  }

  /**
   * @brief Single-element erase (O(N) memmove shift).
   * @param key Key to remove.
   * @return True if removed.
   */
  bool Erase(const Key& key) {
    const size_t idx = LowerBoundIndex(key);
    if (idx == keys_.size() || keys_[idx] != key) {
      return false;
    }
    const auto diff = static_cast<std::ptrdiff_t>(idx);
    keys_.erase(keys_.begin() + diff);
    values_.erase(values_.begin() + diff);
    return true;
  }

 private:
  std::vector<Key, KeyAlloc> keys_;
  std::vector<Value, ValAlloc> values_;
};

/**
 * @brief Prometheus TSDB / RocksDB-style Buffered Flat Snapshot Engine.
 *
 * Demonstrates how production systems actually use flat sorted arrays under
 * live writes: instead of shifting a multi-megabyte array on every event, new
 * writes land in a tiny bounded delta buffer (`max_delta` entries) and deleted
 * keys enter a small tombstone set. Once `delta_` reaches `max_delta`, a single
 * linear O(N + delta) merge builds a fresh flat snapshot—deliberately trading
 * 2x transient merge RAM for microsecond range scans and low amortized write
 * cost.
 */
class BufferedFlatWindow {
 public:
  /**
   * @brief Constructs a buffered snapshot engine with `max_delta` write buffer.
   * @param max_delta Maximum delta entries before linear snapshot merge.
   */
  explicit BufferedFlatWindow(size_t max_delta = 1024)
      : max_delta_(max_delta) {}

  /**
   * @brief Bulk-loads the initial immutable flat snapshot.
   * @param entries Initial unsorted events.
   */
  void BulkLoad(std::vector<std::pair<uint64_t, ScheduledEvent>> entries) {
    snapshot_.BuildFromUnsorted(std::move(entries));
    delta_.clear();
    tombstones_.clear();
    live_size_ = snapshot_.size();
  }

  /**
   * @brief Appends/updates an event in the small sorted delta buffer,
   *        triggering a linear snapshot merge only when `delta_` fills.
   * @param ts_key Event timestamp key.
   * @param ev Event payload.
   */
  void Ingest(uint64_t ts_key, const ScheduledEvent& ev) {
    const bool was_tomb = (tombstones_.erase(ts_key) > 0);
    const bool new_in_delta = delta_.InsertOrAssign(ts_key, ev);
    if (was_tomb) {
      ++live_size_;
    } else if (new_in_delta && snapshot_.Find(ts_key) == nullptr) {
      ++live_size_;
    }
    if (delta_.size() >= max_delta_) {
      Compact();
    }
  }

  /**
   * @brief Marks `ts_key` deleted via tombstone (and removes from `delta_`).
   * @param ts_key Event timestamp key to expire/remove.
   */
  void Expire(uint64_t ts_key) {
    const bool in_delta = delta_.Erase(ts_key);
    const bool in_snap = (snapshot_.Find(ts_key) != nullptr);
    if (in_snap) {
      const auto [it, added] = tombstones_.insert(ts_key);
      (void)it;
      if (added) {
        --live_size_;
      }
      if (tombstones_.size() >= max_delta_) {
        Compact();
      }
    } else if (in_delta) {
      --live_size_;
    }
  }

  /**
   * @brief Aggregates `usage_units` across up to `max_rows` ordered events
   *        starting at `start_ts`, merging the flat snapshot with `delta_`.
   * @param start_ts Lower-bound timestamp key.
   * @param max_rows Window scan limit.
   * @return Sum of `usage_units` in the ordered window.
   */
  uint64_t QueryWindowUnits(uint64_t start_ts, size_t max_rows) const {
    const auto& sk = snapshot_.keys();
    const auto& sv = snapshot_.values();
    const auto& dk = delta_.keys();
    const auto& dv = delta_.values();
    size_t si = snapshot_.LowerBoundIndex(start_ts);
    size_t di = delta_.LowerBoundIndex(start_ts);

    uint64_t sum = 0;
    size_t taken = 0;
    while (taken < max_rows && (si < sk.size() || di < dk.size())) {
      const bool use_snap =
          (di >= dk.size()) || (si < sk.size() && sk[si] < dk[di]);
      if (use_snap) {
        const uint64_t k = sk[si];
        const uint64_t u = sv[si].usage_units;
        ++si;
        if (!tombstones_.contains(k)) {
          sum += u;
          ++taken;
        }
      } else {
        const uint64_t dk_cur = dk[di];
        sum += dv[di].usage_units;
        ++di;
        if (si < sk.size() && sk[si] == dk_cur) {
          ++si;
        }
        ++taken;
      }
    }
    return sum;
  }

  /**
   * @brief Merges `snapshot_` and `delta_` in one linear O(N + delta) pass.
   */
  void Compact() {
    const auto& sk = snapshot_.keys();
    const auto& sv = snapshot_.values();
    const auto& dk = delta_.keys();
    const auto& dv = delta_.values();
    std::vector<uint64_t> mk;
    std::vector<ScheduledEvent> mv;
    mk.reserve(sk.size() + dk.size());
    mv.reserve(sk.size() + dk.size());

    size_t si = 0;
    size_t di = 0;
    while (si < sk.size() || di < dk.size()) {
      if (di >= dk.size() || (si < sk.size() && sk[si] < dk[di])) {
        if (!tombstones_.contains(sk[si])) {
          mk.push_back(sk[si]);
          mv.push_back(sv[si]);
        }
        ++si;
      } else if (si < sk.size() && sk[si] == dk[di]) {
        mk.push_back(dk[di]);
        mv.push_back(dv[di]);
        ++si;
        ++di;
      } else {
        mk.push_back(dk[di]);
        mv.push_back(dv[di]);
        ++di;
      }
    }
    snapshot_.AssignSorted(std::move(mk), std::move(mv));
    delta_ = SoaFlatMap<uint64_t, ScheduledEvent>{};
    tombstones_.clear();
    live_size_ = snapshot_.size();
    ++compactions_;
  }

  /**
   * @brief Returns exact live logical event count across snapshot, delta, and
   *        tombstones.
   * @return Live logical event count.
   */
  size_t LogicalSize() const noexcept { return live_size_; }

  /**
   * @brief Returns cumulative snapshot compaction count.
   * @return Number of linear snapshot merges executed.
   */
  size_t compactions() const noexcept { return compactions_; }

 private:
  size_t max_delta_;
  size_t live_size_ = 0;
  size_t compactions_ = 0;
  SoaFlatMap<uint64_t, ScheduledEvent> snapshot_;
  SoaFlatMap<uint64_t, ScheduledEvent> delta_;
  absl::flat_hash_set<uint64_t> tombstones_;
};

/**
 * @brief Envoy-style Ketama consistent-hash ring (`std::lower_bound` lookup).
 */
class EnvoyRingHashLb {
 public:
  /**
   * @brief Builds a sorted virtual-node ring across `hosts`.
   * @param hosts Physical backend hosts.
   * @param vnodes_per_host Virtual tokens per physical host.
   */
  void Rebuild(const std::vector<EnvoyHost>& hosts, size_t vnodes_per_host) {
    ring_.clear();
    ring_.reserve(hosts.size() * vnodes_per_host);
    for (uint32_t hi = 0; hi < static_cast<uint32_t>(hosts.size()); ++hi) {
      for (size_t v = 0; v < vnodes_per_host; ++v) {
        const uint64_t h =
            MixKey64((hosts[hi].host_id << 16) ^ static_cast<uint64_t>(v));
        ring_.push_back(
            EnvoyRingEntry{.hash = h, .host_index = hi, .flags = 1U});
      }
    }
    std::sort(ring_.begin(), ring_.end(),
              [](const EnvoyRingEntry& a, const EnvoyRingEntry& b) {
                return a.hash < b.hash;
              });
  }

  /**
   * @brief Selects upstream host index via O(log N) std::lower_bound.
   * @param req_hash Request routing hash.
   * @return Index into shared `hosts` vector.
   */
  uint32_t Route(uint64_t req_hash) const noexcept {
    auto it = std::lower_bound(
        ring_.begin(), ring_.end(), req_hash,
        [](const EnvoyRingEntry& e, uint64_t h) { return e.hash < h; });
    if (it == ring_.end()) it = ring_.begin();
    return it->host_index;
  }

  /**
   * @brief Returns total ring vector capacity in bytes.
   * @return Allocated ring buffer footprint in bytes.
   */
  size_t MemoryBytes() const noexcept {
    return ring_.capacity() * sizeof(EnvoyRingEntry);
  }

 private:
  std::vector<EnvoyRingEntry> ring_;
};

/**
 * @brief Google/Envoy Maglev consistent-hash lookup table (`O(1)` lookup).
 *
 * Deliberately allocates a prime-sized flat slot table (`table_size = 65537`
 * default in Envoy) to eliminate binary-search tree/array hops and avoid
 * O(N log N) ring sorts during cluster membership changes.
 */
class EnvoyMaglevLb {
 public:
  /**
   * @brief Populates the prime-sized Maglev permutation lookup table.
   * @param hosts Physical backend hosts.
   * @param table_size Prime lookup table length (e.g., 65537).
   */
  void Rebuild(const std::vector<EnvoyHost>& hosts, size_t table_size = 65537) {
    const size_t n = hosts.size();
    table_.assign(table_size, UINT32_MAX);
    if (n == 0) return;

    std::vector<size_t> offset(n);
    std::vector<size_t> skip(n);
    std::vector<size_t> next(n, 0);
    for (size_t i = 0; i < n; ++i) {
      offset[i] = MixKey64(hosts[i].host_id ^ 0xA5A5ULL) % table_size;
      skip[i] = (MixKey64(hosts[i].host_id ^ 0x5A5AULL) % (table_size - 1)) + 1;
    }

    size_t filled = 0;
    while (filled < table_size) {
      for (uint32_t i = 0; i < static_cast<uint32_t>(n); ++i) {
        size_t c = (offset[i] + next[i] * skip[i]) % table_size;
        while (table_[c] != UINT32_MAX) {
          ++next[i];
          c = (offset[i] + next[i] * skip[i]) % table_size;
        }
        table_[c] = i;
        ++next[i];
        if (++filled == table_size) break;
      }
    }
  }

  /**
   * @brief Selects upstream host index in O(1) via direct table indexing.
   * @param req_hash Request routing hash.
   * @return Index into shared `hosts` vector.
   */
  uint32_t Route(uint64_t req_hash) const noexcept {
    return table_[req_hash % table_.size()];
  }

  /**
   * @brief Returns total Maglev lookup table capacity in bytes.
   * @return Allocated slot table footprint in bytes.
   */
  size_t MemoryBytes() const noexcept {
    return table_.capacity() * sizeof(uint32_t);
  }

 private:
  std::vector<uint32_t> table_;
};

/**
 * @brief Dual-index scheduler pairing `std::map` with a `job_id -> iterator`
 *        hash table.
 *
 * Spends extra RAM on `by_job_id_` to support fast `CancelByJobId(job_id)`.
 * Leverages `std::map`'s C++98 node/iterator stability so cancellation unlinks
 * the node in O(1) amortized time (`ordered_.erase(it)`) without a second tree
 * search—trading off slower pointer-chasing `[start_ts, end_ts]` window scans.
 */
class DualIndexStdMapEngine {
 public:
  using OrderedMap = std::map<uint64_t, ScheduledEvent>;
  using MapIter = OrderedMap::iterator;

  /**
   * @brief Reserves capacity in the secondary job_id hash index.
   * @param cap Expected active job count.
   */
  void ReserveIndex(size_t cap) { by_job_id_.reserve(cap); }

  /**
   * @brief Inserts a scheduled event into both the ordered tree and ID map.
   * @param ts_key Unique timestamp sort key.
   * @param ev Event record.
   */
  void Schedule(uint64_t ts_key, const ScheduledEvent& ev) {
    auto [it, ok] = ordered_.insert_or_assign(ts_key, ev);
    (void)ok;
    by_job_id_[ev.job_id] = it;
  }

  /**
   * @brief Cancels an active job in O(1) tree-relink time via stable iterator.
   * @param job_id Target job identifier.
   * @return True if found and erased.
   */
  bool CancelByJobId(uint64_t job_id) {
    auto hit = by_job_id_.find(job_id);
    if (hit == by_job_id_.end()) return false;
    ordered_.erase(hit->second);
    by_job_id_.erase(hit);
    return true;
  }

  /**
   * @brief Sums `usage_units` over `max_rows` ordered events from `start_ts`.
   * @param start_ts Lower-bound timestamp key.
   * @param max_rows Maximum events to scan.
   * @return Aggregated usage units.
   */
  uint64_t QueryWindowUnits(uint64_t start_ts, size_t max_rows) const {
    auto it = ordered_.lower_bound(start_ts);
    uint64_t sum = 0;
    size_t c = 0;
    while (it != ordered_.end() && c < max_rows) {
      sum += it->second.usage_units;
      ++it;
      ++c;
    }
    return sum;
  }

  /**
   * @brief Returns active scheduled event count.
   * @return Number of live entries in `ordered_`.
   */
  size_t size() const noexcept { return ordered_.size(); }

 private:
  OrderedMap ordered_;
  absl::flat_hash_map<uint64_t, MapIter> by_job_id_;
};

/**
 * @brief Dual-index scheduler pairing `absl::btree_map` with a safe
 *        `job_id -> timestamp_key` hash table.
 *
 * Because B-Tree node splits invalidate iterators and pointers, `by_job_id_`
 * stores the 64-bit `timestamp_key` rather than an iterator. Cancellation pays
 * a second O(log_B N) B-Tree lookup (`ordered_.erase(ts_key)`), in exchange for
 * 6x faster cache-line window scans and dramatically lower tree memory.
 */
class DualIndexBtreeEngine {
 public:
  /**
   * @brief Reserves capacity in the secondary job_id hash index.
   * @param cap Expected active job count.
   */
  void ReserveIndex(size_t cap) { by_job_id_.reserve(cap); }

  /**
   * @brief Inserts a scheduled event into both the B-Tree and ID->ts_key map.
   * @param ts_key Unique timestamp sort key.
   * @param ev Event record.
   */
  void Schedule(uint64_t ts_key, const ScheduledEvent& ev) {
    ordered_.insert_or_assign(ts_key, ev);
    by_job_id_[ev.job_id] = ts_key;
  }

  /**
   * @brief Cancels an active job safely via `job_id -> ts_key` lookup + erase.
   * @param job_id Target job identifier.
   * @return True if found and erased.
   */
  bool CancelByJobId(uint64_t job_id) {
    auto hit = by_job_id_.find(job_id);
    if (hit == by_job_id_.end()) return false;
    const uint64_t ts_key = hit->second;
    by_job_id_.erase(hit);
    return ordered_.erase(ts_key) > 0;
  }

  /**
   * @brief Sums `usage_units` over `max_rows` ordered events from `start_ts`.
   * @param start_ts Lower-bound timestamp key.
   * @param max_rows Maximum events to scan.
   * @return Aggregated usage units.
   */
  uint64_t QueryWindowUnits(uint64_t start_ts, size_t max_rows) const {
    auto it = ordered_.lower_bound(start_ts);
    uint64_t sum = 0;
    size_t c = 0;
    while (it != ordered_.end() && c < max_rows) {
      sum += it->second.usage_units;
      ++it;
      ++c;
    }
    return sum;
  }

  /**
   * @brief Returns active scheduled event count.
   * @return Number of live entries in `ordered_`.
   */
  size_t size() const noexcept { return ordered_.size(); }

 private:
  absl::btree_map<uint64_t, ScheduledEvent> ordered_;
  absl::flat_hash_map<uint64_t, uint64_t> by_job_id_;
};

/**
 * @brief Generates `n` unique 64-bit timestamp keys in pseudo-random order.
 * @param n Key count.
 * @param seed PRNG seed.
 * @return Vector of `n` unique 64-bit keys.
 */
inline std::vector<uint64_t> GenerateUniqueKeys(size_t n, uint64_t seed) {
  SplitMix64 rng(seed);
  std::vector<uint64_t> keys;
  keys.reserve(n);
  const uint64_t offset = rng.Next();
  for (size_t i = 0; i < n; ++i) {
    keys.push_back(MixKey64(offset + static_cast<uint64_t>(i)));
  }
  return keys;
}

/**
 * @brief Generates `num_queries` lookup targets mixing exact hits and range
 *        gaps.
 * @param keys Existing keys.
 * @param num_queries Output query count.
 * @param seed PRNG seed.
 * @return Vector of 64-bit query targets.
 */
inline std::vector<uint64_t> GenerateWindowQueries(
    const std::vector<uint64_t>& keys, size_t num_queries, uint64_t seed) {
  SplitMix64 rng(seed);
  std::vector<uint64_t> queries;
  queries.reserve(num_queries);
  for (size_t i = 0; i < num_queries; ++i) {
    if ((i & 1U) == 0 && !keys.empty()) {
      queries.push_back(keys[rng.NextBounded(keys.size())]);
    } else {
      queries.push_back(rng.Next());
    }
  }
  return queries;
}

inline constexpr size_t kMaxTreeAgingPreBlocks = 262144;
inline constexpr size_t kMaxTreeInterleavedNoiseBlocks = 131072;
inline constexpr uint64_t kTreeAgingSeedBase = 0xA6E0001ULL;
inline constexpr uint64_t kTreeScatterSeedBase = 0x5CA77E2ULL;
inline constexpr size_t kSmallNoiseAllocBytes = 64;
inline constexpr size_t kLargeNoiseAllocBytes = 128;

/**
 * @struct TreePopulationOptions
 * @brief Cohesive key-set view and heap-aging flag for populating an ordered
 *        tree container.
 */
struct TreePopulationOptions {
  const std::vector<uint64_t>& keys;
  bool age_heap = true;
};

/**
 * @brief Populates a tree container (`std::map` or `absl::btree_map`) on a
 *        realistically fragmented heap (Google C++ Style pointer out-param).
 * @tparam MapType Associative map supporting `clear()` and `emplace(key, val)`.
 * @tparam ValueFactory Callable taking `(uint64_t key, size_t idx) -> Value`.
 * @param map Non-null output container pointer.
 * @param options Key sequence and heap-aging flag.
 * @param make_val Payload factory.
 */
template <typename MapType, typename ValueFactory>
inline void PopulateAgedTree(MapType* map, TreePopulationOptions options,
                             ValueFactory&& make_val) {
  const auto& keys = options.keys;
  map->clear();
  if (!options.age_heap) {
    for (size_t i = 0; i < keys.size(); ++i) {
      map->emplace(keys[i], make_val(keys[i], i));
    }
    return;
  }
  const size_t pre_blocks =
      std::min<size_t>(keys.size(), kMaxTreeAgingPreBlocks);
  HeapAgingGuard guard(pre_blocks, kTreeAgingSeedBase ^ keys.size());
  std::vector<void*> noise;
  noise.reserve(std::min<size_t>(keys.size(), kMaxTreeInterleavedNoiseBlocks));
  SplitMix64 rng(kTreeScatterSeedBase ^ keys.size());
  for (size_t i = 0; i < keys.size(); ++i) {
    map->emplace(keys[i], make_val(keys[i], i));
    if ((i & 3U) == 0 && noise.size() < kMaxTreeInterleavedNoiseBlocks) {
      const size_t sz =
          (rng.Next() & 1U) ? kSmallNoiseAllocBytes : kLargeNoiseAllocBytes;
      void* p = ::operator new(sz);
      *static_cast<uint8_t*>(p) = static_cast<uint8_t>(i);
      noise.push_back(p);
    }
  }
  for (void* p : noise) {
    ::operator delete(p);
  }
  guard.Release();
}

}  // namespace hotpath::episode20

#endif  // HOTPATH_COMMON_ORDERED_MAPS_ORDERED_MAPS_H_
