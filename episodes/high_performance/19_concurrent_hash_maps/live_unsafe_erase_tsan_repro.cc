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
 * @file live_unsafe_erase_tsan_repro.cc
 * @brief Minimal ThreadSanitizer (`-fsanitize=thread`) reproducer showing why
 *        `tbb::concurrent_unordered_map::unsafe_erase` is explicitly documented
 *        as non-thread-safe alongside concurrent lock-free `find()` readers.
 */

#include <atomic>
#include <cstdint>
#include <cstdio>
#include <thread>

#include "oneapi/tbb/concurrent_unordered_map.h"

/**
 * @brief Launches one concurrent `find()` reader against one `unsafe_erase()`
 *        writer on `tbb::concurrent_unordered_map` to expose the documented
 *        data race / use-after-free under ThreadSanitizer.
 * @return `0` on completion when run without sanitizers.
 */
int main() {
  oneapi::tbb::concurrent_unordered_map<std::uint64_t, std::uint64_t> map(64);
  for (std::uint64_t k = 1; k <= 128; ++k) {
    map.emplace(k, k * 100ULL);
  }

  std::atomic<bool> start{false};
  std::atomic<std::uint64_t> checksum{0};

  std::thread reader([&]() {
    while (!start.load(std::memory_order_acquire)) {
    }
    std::uint64_t sum = 0;
    for (int round = 0; round < 2000; ++round) {
      for (std::uint64_t k = 1; k <= 128; ++k) {
        auto it = map.find(k);
        if (it != map.end()) {
          sum += it->second;
        }
      }
    }
    checksum.store(sum, std::memory_order_relaxed);
  });

  std::thread eraser([&]() {
    while (!start.load(std::memory_order_acquire)) {
    }
    for (std::uint64_t k = 1; k <= 128; ++k) {
      // DATA RACE / UAF: unsafe_erase unlinks and destroys split-ordered list
      // nodes without deferred reclamation while reader walks raw pointers!
      map.unsafe_erase(k);
    }
  });

  start.store(true, std::memory_order_release);
  reader.join();
  eraser.join();

  std::printf("Completed unsafe_erase reproducer (checksum=%llu)\n",
              static_cast<unsigned long long>(
                  checksum.load(std::memory_order_relaxed)));
  return 0;
}
