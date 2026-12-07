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
 * @brief Reproducible QUIC connection-migration deadlock in handle-locked maps
 *        (`tbb::concurrent_hash_map::accessor`) vs. canonical key ordering
 *        (`std::minmax`) and Boost's handle-free closure visitation
 *        (`boost::concurrent_flat_map::visit`).
 *
 * Models RFC 9000 QUIC / HTTP/3 connection migration when a mobile client
 * switches networks (Wi-Fi -> 5G) on the same edge gateway node, migrating
 * in-flight stream flow-control credits from `old_conn_id` to `new_conn_id`.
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

using TbbConnectionMap =
    oneapi::tbb::concurrent_hash_map<std::uint64_t, ConnectionRateState>;
using BoostConnectionMap =
    boost::concurrent_flat_map<std::uint64_t, ConnectionRateState>;

/**
 * @brief Demonstrates how holding two `tbb::concurrent_hash_map::accessor`
 *        guards (`acc_old`, `acc_new`) during QUIC connection migration passes
 *        single-threaded unit tests yet deadlocks when concurrent retry packets
 *        migrate overlapping connection pairs in opposite order.
 * @param timeout_ms Maximum watchdog wait in milliseconds before declaring a
 *        circular lock-order deadlock.
 * @return Process exit code (`0` when demo finishes or detects deadlock).
 */
int RunTbbTwoAccessorDeadlockDemo(int timeout_ms) {
  TbbConnectionMap connections(64);
  constexpr std::uint64_t kPool = 8;
  for (std::uint64_t i = 0; i < kPool; ++i) {
    TbbConnectionMap::accessor acc;
    connections.insert(acc, MakeConnectionKey(i));
    acc->second = MakeConnectionValue(i);
    acc->second.tokens_remaining = 10000;
  }

  // Single-threaded unit test check: succeeds cleanly!
  {
    TbbConnectionMap::accessor acc_old, acc_new;
    if (connections.find(acc_old, MakeConnectionKey(0)) &&
        connections.find(acc_new, MakeConnectionKey(1))) {
      acc_old->second.tokens_remaining -= 10;
      acc_new->second.tokens_remaining += 10;
    }
  }
  absl::PrintF(
      "[UnitCheck] Single-threaded 2-accessor QUIC stream credit migration: "
      "PASS\n");
  std::fflush(stdout);

  // Multi-threaded overlapping migrations: deadlocks on lock-order inversion!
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
        const std::uint64_t a = MakeConnectionKey((iter + t) % kPool);
        const std::uint64_t b = MakeConnectionKey((iter + t + 1) % kPool);
        const std::uint64_t old_conn = ((t & 1) == 0) ? a : b;
        const std::uint64_t new_conn = ((t & 1) == 0) ? b : a;

        // BUG: Acquiring two exclusive node locks in caller argument order!
        TbbConnectionMap::accessor acc_old, acc_new;
        if (connections.find(acc_old, old_conn) &&
            connections.find(acc_new, new_conn)) {
          if (acc_old->second.tokens_remaining > 0) {
            --acc_old->second.tokens_remaining;
            ++acc_new->second.tokens_remaining;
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
        "[DEADLOCK DETECTED] 8 threads froze after %llu stream migrations "
        "(circular wait on tbb::concurrent_hash_map::accessor locks)!\n",
        static_cast<unsigned long long>(
            completed_ops.load(std::memory_order_relaxed)));
    std::fflush(stdout);
    std::_Exit(0);
  }

  stop.store(true, std::memory_order_relaxed);
  for (auto& th : workers) th.join();
  return 0;
}

/**
 * @brief Fixes the TBB two-accessor connection migration by enforcing canonical
 *        key ordering (`std::minmax(old_conn, new_conn)`) before locking.
 */
void RunTbbCanonicalOrderedFix() {
  TbbConnectionMap connections(64);
  constexpr std::uint64_t kPool = 8;
  std::uint64_t initial_total = 0;
  for (std::uint64_t i = 0; i < kPool; ++i) {
    TbbConnectionMap::accessor acc;
    connections.insert(acc, MakeConnectionKey(i));
    acc->second = MakeConnectionValue(i);
    acc->second.tokens_remaining = 10000;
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
        const std::uint64_t a = MakeConnectionKey((iter + t) % kPool);
        const std::uint64_t b = MakeConnectionKey((iter + t + 1) % kPool);
        const std::uint64_t old_conn = ((t & 1) == 0) ? a : b;
        const std::uint64_t new_conn = ((t & 1) == 0) ? b : a;
        if (old_conn == new_conn) continue;

        const auto [first_k, second_k] = std::minmax(old_conn, new_conn);
        TbbConnectionMap::accessor acc_first, acc_second;
        if (connections.find(acc_first, first_k) &&
            connections.find(acc_second, second_k)) {
          auto& from_state =
              (old_conn == first_k) ? acc_first->second : acc_second->second;
          auto& to_state =
              (old_conn == first_k) ? acc_second->second : acc_first->second;
          if (from_state.tokens_remaining > 0) {
            --from_state.tokens_remaining;
            ++to_state.tokens_remaining;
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
    TbbConnectionMap::const_accessor acc;
    if (connections.find(acc, MakeConnectionKey(i))) {
      final_total += acc->second.tokens_remaining;
    }
  }
  absl::PrintF(
      "[TBB Ordered Fix]   200,000 migrations completed in %.2f ms | "
      "Credit invariant %llu == %llu (0 deadlocks)\n",
      ms, static_cast<unsigned long long>(final_total),
      static_cast<unsigned long long>(initial_total));
  std::fflush(stdout);
}

/**
 * @brief Demonstrates how `boost::concurrent_flat_map` prevents multi-handle
 *        deadlocks by API design: no lock handles escape `visit`, each step
 *        holds at most one group lock, and credit conservation stays exact.
 */
void RunBoostClosureSafeMigration() {
  BoostConnectionMap connections(64);
  constexpr std::uint64_t kPool = 8;
  std::uint64_t initial_total = 0;
  for (std::uint64_t i = 0; i < kPool; ++i) {
    auto c = MakeConnectionValue(i);
    c.tokens_remaining = 10000;
    connections.emplace(MakeConnectionKey(i), c);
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
        const std::uint64_t a = MakeConnectionKey((iter + t) % kPool);
        const std::uint64_t b = MakeConnectionKey((iter + t + 1) % kPool);
        const std::uint64_t old_conn = ((t & 1) == 0) ? a : b;
        const std::uint64_t new_conn = ((t & 1) == 0) ? b : a;
        if (old_conn == new_conn) continue;

        bool claimed = false;
        connections.visit(old_conn, [&](auto& kv) {
          if (kv.second.tokens_remaining > 0) {
            --kv.second.tokens_remaining;
            claimed = true;
          }
        });
        if (claimed) {
          const std::size_t attached = connections.visit(
              new_conn, [](auto& kv) { ++kv.second.tokens_remaining; });
          if (attached == 0) {
            connections.visit(old_conn,
                              [](auto& kv) { ++kv.second.tokens_remaining; });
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
  connections.cvisit_all(
      [&](const auto& kv) { final_total += kv.second.tokens_remaining; });
  absl::PrintF(
      "[Boost visit Safe]  200,000 migrations completed in %.2f ms | "
      "Credit invariant %llu == %llu (0 escaped lock handles)\n",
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
    hotpath::episode19::RunBoostClosureSafeMigration();
    return 0;
  }
  if (mode == "tbb_deadlock") {
    return hotpath::episode19::RunTbbTwoAccessorDeadlockDemo(timeout_ms);
  }

  hotpath::episode19::RunTbbCanonicalOrderedFix();
  hotpath::episode19::RunBoostClosureSafeMigration();
  return hotpath::episode19::RunTbbTwoAccessorDeadlockDemo(timeout_ms);
}
