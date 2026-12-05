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
 * @file live_concurrency_traps.cc
 * @brief Reproducible production concurrency API hazards for Episode 19 IDE
 *        walkthroughs (`tbb::accessor` two-key rotation deadlock vs. canonical
 *        lock ordering vs. `boost::concurrent_flat_map::visit` single-lock
 *        closures, plus `tbb::concurrent_unordered_map::unsafe_erase` hazard).
 */

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <thread>
#include <vector>

#include "absl/flags/flag.h"
#include "absl/flags/parse.h"
#include "absl/strings/str_format.h"
#include "boost/unordered/concurrent_flat_map.hpp"
#include "common/concurrent_maps/concurrent_maps.h"
#include "oneapi/tbb/concurrent_hash_map.h"

ABSL_FLAG(std::string, mode, "all",
          "Trap demo mode: tbb_deadlock | tbb_ordered_fix | boost_visit_safe | "
          "all");
ABSL_FLAG(int, timeout_ms, 350,
          "Watchdog timeout in milliseconds for detecting live deadlock.");

namespace hotpath::episode19 {
namespace {

using TbbSessionMap =
    oneapi::tbb::concurrent_hash_map<std::uint64_t, SessionState>;
using BoostSessionMap = boost::concurrent_flat_map<std::uint64_t, SessionState>;

/**
 * @brief Demonstrates how holding two `tbb::concurrent_hash_map::accessor`
 *        guards (`acc_from`, `acc_to`) in caller argument order passes single-
 *        threaded unit tests yet deadlocks under concurrent bidirectional
 *        session token rotations `(K_a -> K_b)` and `(K_b -> K_a)`.
 * @param timeout_ms Maximum watchdog wait in milliseconds before declaring a
 *        circular lock-order deadlock.
 * @return Process exit code (`0` when demo finishes or detects deadlock).
 */
int RunTbbTwoAccessorDeadlockDemo(int timeout_ms) {
  TbbSessionMap sessions(64);
  constexpr std::uint64_t kPool = 8;
  for (std::uint64_t i = 0; i < kPool; ++i) {
    TbbSessionMap::accessor acc;
    sessions.insert(acc, MakeSessionKey(i));
    acc->second = MakeSessionValue(i);
    acc->second.quota_remaining = 10000;
  }

  // Single-threaded unit test check: succeeds cleanly!
  {
    TbbSessionMap::accessor acc_from, acc_to;
    if (sessions.find(acc_from, MakeSessionKey(0)) &&
        sessions.find(acc_to, MakeSessionKey(1))) {
      acc_from->second.quota_remaining -= 10;
      acc_to->second.quota_remaining += 10;
    }
  }
  absl::PrintF(
      "[UnitCheck] Single-threaded 2-accessor session quota transfer: PASS\n");
  std::fflush(stdout);

  // Multi-threaded bidirectional rotation: deadlocks on lock-order inversion!
  std::atomic<bool> stop{false};
  std::atomic<std::uint64_t> completed_ops{0};
  constexpr int kThreads = 8;
  std::atomic<int> finished_threads{0};

  std::vector<std::thread> workers;
  workers.reserve(kThreads);
  for (int t = 0; t < kThreads; ++t) {
    workers.emplace_back([&, t]() {
      std::uint64_t iter = 0;
      while (!stop.load(std::memory_order_relaxed) && iter < 50000) {
        const std::uint64_t a = MakeSessionKey((iter + t) % kPool);
        const std::uint64_t b = MakeSessionKey((iter + t + 1) % kPool);
        const std::uint64_t src = ((t & 1) == 0) ? a : b;
        const std::uint64_t dst = ((t & 1) == 0) ? b : a;

        // BUG: Acquiring two exclusive node locks without a global key order!
        TbbSessionMap::accessor acc_src, acc_dst;
        if (sessions.find(acc_src, src) && sessions.find(acc_dst, dst)) {
          if (acc_src->second.quota_remaining > 0) {
            --acc_src->second.quota_remaining;
            ++acc_dst->second.quota_remaining;
          }
        }
        completed_ops.fetch_add(1, std::memory_order_relaxed);
        ++iter;
      }
      finished_threads.fetch_add(1, std::memory_order_release);
    });
  }

  const auto deadline =
      std::chrono::steady_clock::now() + std::chrono::milliseconds(timeout_ms);
  std::uint64_t last_progress = completed_ops.load(std::memory_order_relaxed);
  int stalled_ticks = 0;
  while (std::chrono::steady_clock::now() < deadline) {
    if (finished_threads.load(std::memory_order_acquire) == kThreads) break;
    std::this_thread::sleep_for(std::chrono::milliseconds(15));
    const std::uint64_t cur = completed_ops.load(std::memory_order_relaxed);
    if (cur == last_progress) {
      ++stalled_ticks;
      if (stalled_ticks >= 4) break;
    } else {
      last_progress = cur;
      stalled_ticks = 0;
    }
  }

  if (finished_threads.load(std::memory_order_acquire) < kThreads) {
    absl::PrintF(
        "[DEADLOCK DETECTED] 8 threads froze after %llu quota transfers "
        "(circular wait on tbb::concurrent_hash_map::accessor locks)!\n",
        static_cast<unsigned long long>(
            completed_ops.load(std::memory_order_relaxed)));
    std::fflush(stdout);
    // Exit process cleanly without invoking destructors of deadlocked threads.
    std::_Exit(0);
  }

  stop.store(true, std::memory_order_relaxed);
  for (auto& th : workers) th.join();
  return 0;
}

/**
 * @brief Fixes the TBB two-accessor rotation by enforcing strict canonical key
 *        ordering (`std::minmax(src, dst)`) before acquiring locks.
 */
void RunTbbCanonicalOrderedFix() {
  TbbSessionMap sessions(64);
  constexpr std::uint64_t kPool = 8;
  std::uint64_t initial_total = 0;
  for (std::uint64_t i = 0; i < kPool; ++i) {
    TbbSessionMap::accessor acc;
    sessions.insert(acc, MakeSessionKey(i));
    acc->second = MakeSessionValue(i);
    acc->second.quota_remaining = 10000;
    initial_total += 10000;
  }

  const auto t0 = std::chrono::steady_clock::now();
  constexpr int kThreads = 8;
  constexpr std::size_t kOpsPerThread = 25000;
  std::vector<std::thread> workers;
  workers.reserve(kThreads);
  for (int t = 0; t < kThreads; ++t) {
    workers.emplace_back([&, t]() {
      for (std::size_t iter = 0; iter < kOpsPerThread; ++iter) {
        const std::uint64_t a = MakeSessionKey((iter + t) % kPool);
        const std::uint64_t b = MakeSessionKey((iter + t + 1) % kPool);
        const std::uint64_t src = ((t & 1) == 0) ? a : b;
        const std::uint64_t dst = ((t & 1) == 0) ? b : a;
        if (src == dst) continue;

        const auto [first_k, second_k] = std::minmax(src, dst);
        TbbSessionMap::accessor acc_first, acc_second;
        if (sessions.find(acc_first, first_k) &&
            sessions.find(acc_second, second_k)) {
          auto& from_state =
              (src == first_k) ? acc_first->second : acc_second->second;
          auto& to_state =
              (src == first_k) ? acc_second->second : acc_first->second;
          if (from_state.quota_remaining > 0) {
            --from_state.quota_remaining;
            ++to_state.quota_remaining;
          }
        }
      }
    });
  }
  for (auto& th : workers) th.join();
  const double ms = std::chrono::duration<double, std::milli>(
                        std::chrono::steady_clock::now() - t0)
                        .count();

  std::uint64_t final_total = 0;
  for (std::uint64_t i = 0; i < kPool; ++i) {
    TbbSessionMap::const_accessor acc;
    if (sessions.find(acc, MakeSessionKey(i))) {
      final_total += acc->second.quota_remaining;
    }
  }
  absl::PrintF(
      "[TBB Ordered Fix]   200,000 transfers completed in %.2f ms | "
      "Quota invariant %llu == %llu (0 deadlocks)\n",
      ms, static_cast<unsigned long long>(final_total),
      static_cast<unsigned long long>(initial_total));
  std::fflush(stdout);
}

/**
 * @brief Demonstrates how `boost::concurrent_flat_map` prevents multi-handle
 *        deadlocks by construction: no lock handles escape `visit`, each step
 *        holds at most one group lock, and quota conservation stays exact.
 */
void RunBoostClosureSafeRotation() {
  BoostSessionMap sessions(64);
  constexpr std::uint64_t kPool = 8;
  std::uint64_t initial_total = 0;
  for (std::uint64_t i = 0; i < kPool; ++i) {
    auto s = MakeSessionValue(i);
    s.quota_remaining = 10000;
    sessions.emplace(MakeSessionKey(i), s);
    initial_total += 10000;
  }

  const auto t0 = std::chrono::steady_clock::now();
  constexpr int kThreads = 8;
  constexpr std::size_t kOpsPerThread = 25000;
  std::vector<std::thread> workers;
  workers.reserve(kThreads);
  for (int t = 0; t < kThreads; ++t) {
    workers.emplace_back([&, t]() {
      for (std::size_t iter = 0; iter < kOpsPerThread; ++iter) {
        const std::uint64_t a = MakeSessionKey((iter + t) % kPool);
        const std::uint64_t b = MakeSessionKey((iter + t + 1) % kPool);
        const std::uint64_t src = ((t & 1) == 0) ? a : b;
        const std::uint64_t dst = ((t & 1) == 0) ? b : a;
        if (src == dst) continue;

        // Step 1: Debit source inside a bounded single-group closure.
        bool debited = false;
        sessions.visit(src, [&](auto& kv) {
          if (kv.second.quota_remaining > 0) {
            --kv.second.quota_remaining;
            debited = true;
          }
        });
        // Step 2: Credit destination (compensate source if dst was evicted).
        if (debited) {
          const std::size_t credited = sessions.visit(
              dst, [](auto& kv) { ++kv.second.quota_remaining; });
          if (credited == 0) {
            sessions.visit(src, [](auto& kv) { ++kv.second.quota_remaining; });
          }
        }
      }
    });
  }
  for (auto& th : workers) th.join();
  const double ms = std::chrono::duration<double, std::milli>(
                        std::chrono::steady_clock::now() - t0)
                        .count();

  std::uint64_t final_total = 0;
  sessions.cvisit_all(
      [&](const auto& kv) { final_total += kv.second.quota_remaining; });
  absl::PrintF(
      "[Boost visit Safe]  200,000 transfers completed in %.2f ms | "
      "Quota invariant %llu == %llu (0 escaped lock handles)\n",
      ms, static_cast<unsigned long long>(final_total),
      static_cast<unsigned long long>(initial_total));
  std::fflush(stdout);
}

}  // namespace
}  // namespace hotpath::episode19

int main(int argc, char** argv) {
  absl::ParseCommandLine(argc, argv);
  const std::string mode = absl::GetFlag(FLAGS_mode);
  const int timeout_ms = absl::GetFlag(FLAGS_timeout_ms);

  if (mode == "tbb_ordered_fix") {
    hotpath::episode19::RunTbbCanonicalOrderedFix();
    return 0;
  }
  if (mode == "boost_visit_safe") {
    hotpath::episode19::RunBoostClosureSafeRotation();
    return 0;
  }
  if (mode == "tbb_deadlock") {
    return hotpath::episode19::RunTbbTwoAccessorDeadlockDemo(timeout_ms);
  }

  // Default "all": run safe fixes first, then trigger the watchdog-caught
  // deadlock demo last!
  hotpath::episode19::RunTbbCanonicalOrderedFix();
  hotpath::episode19::RunBoostClosureSafeRotation();
  return hotpath::episode19::RunTbbTwoAccessorDeadlockDemo(timeout_ms);
}
