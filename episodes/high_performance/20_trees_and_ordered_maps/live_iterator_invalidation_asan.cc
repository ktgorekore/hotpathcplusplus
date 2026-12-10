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
 * @file live_iterator_invalidation_asan.cc
 * @brief Live AddressSanitizer reproducer showing why storing a direct iterator
 *        or pointer in a secondary `job_id -> handle` index works safely on
 *        `std::map` yet crashes immediately on `absl::btree_map` node splits
 *        and `SoaFlatMap` vector reallocations.
 */

#include <cstdint>
#include <map>
#include <string>

#include "absl/container/btree_map.h"
#include "absl/flags/flag.h"
#include "absl/flags/parse.h"
#include "absl/strings/str_format.h"
#include "common/ordered_maps/ordered_maps.h"

ABSL_FLAG(std::string, mode, "std_map",
          "Container to test: std_map | absl_btree | soa_flat_map");

namespace hotpath::episode20 {
namespace {

/**
 * @brief Verifies that `std::map` preserves element pointer stability across
 *        subsequent tree insertions and rotations.
 *
 * @return Zero if the pinned element retains its expected `job_id`, one
 *         otherwise.
 */
int RunStdMapStability() {
  std::map<uint64_t, ScheduledEvent> events;
  constexpr uint64_t kPinnedTs = 0x100000ULL;
  auto [it, inserted] =
      events.emplace(kPinnedTs, MakeScheduledEvent(kPinnedTs, /*job_id=*/42));
  (void)inserted;
  const ScheduledEvent* pinned = &it->second;
  const uint64_t expected_job = pinned->job_id;

  for (uint64_t i = 1; i <= 512; ++i) {
    const uint64_t ts = kPinnedTs + i * 100ULL;
    events.emplace(ts, MakeScheduledEvent(ts, 1000 + i));
  }

  absl::PrintF(
      "[std::map]        Pinned event handle after 512 inserts: job_id=%llu "
      "(expected=%llu) -> VALID (strict node stability)\n",
      static_cast<unsigned long long>(pinned->job_id),
      static_cast<unsigned long long>(expected_job));
  return pinned->job_id == expected_job ? 0 : 1;
}

/**
 * @brief Demonstrates `absl::btree_map` pointer invalidation when leaf splits
 *        relocate or free existing nodes (triggers ASan heap-use-after-free).
 *
 * @return Zero if execution completes without sanitizer termination.
 */
int RunAbseilBtreeInvalidation() {
  absl::btree_map<uint64_t, ScheduledEvent> events;
  constexpr uint64_t kPinnedTs = 0x100000ULL;
  auto [it, inserted] =
      events.emplace(kPinnedTs, MakeScheduledEvent(kPinnedTs, /*job_id=*/42));
  (void)inserted;
  const ScheduledEvent* pinned = &it->second;
  const uint64_t expected_job = pinned->job_id;

  absl::PrintF(
      "[absl::btree_map] Saved pointer %p (expected job_id=%llu). "
      "Inserting 512 scheduled events to trigger B-Tree node splits...\n",
      static_cast<const void*>(pinned),
      static_cast<unsigned long long>(expected_job));

  for (uint64_t i = 1; i <= 512; ++i) {
    const uint64_t ts = kPinnedTs + i * 100ULL;
    events.emplace(ts, MakeScheduledEvent(ts, 1000 + i));
  }

  volatile uint64_t observed = pinned->job_id;
  absl::PrintF("[absl::btree_map] Observed job_id=%llu (expected=%llu)\n",
               static_cast<unsigned long long>(observed),
               static_cast<unsigned long long>(expected_job));
  return 0;
}

/**
 * @brief Demonstrates `SoaFlatMap` pointer invalidation when contiguous vector
 *        growth reallocates the value buffer (triggers ASan UAF).
 *
 * @return Zero if execution completes without sanitizer termination.
 */
int RunSoaFlatMapInvalidation() {
  SoaFlatMap<uint64_t, ScheduledEvent> events;
  constexpr uint64_t kPinnedTs = 0x100000ULL;
  events.InsertOrAssign(kPinnedTs,
                        MakeScheduledEvent(kPinnedTs, /*job_id=*/42));
  const ScheduledEvent* pinned = events.Find(kPinnedTs);
  const uint64_t expected_job = pinned->job_id;

  absl::PrintF(
      "[SoaFlatMap]      Saved pointer %p (expected job_id=%llu). "
      "Inserting 512 scheduled events to trigger vector reallocation...\n",
      static_cast<const void*>(pinned),
      static_cast<unsigned long long>(expected_job));

  for (uint64_t i = 1; i <= 512; ++i) {
    const uint64_t ts = kPinnedTs + i * 100ULL;
    events.InsertOrAssign(ts, MakeScheduledEvent(ts, 1000 + i));
  }

  volatile uint64_t observed = pinned->job_id;
  absl::PrintF("[SoaFlatMap]      Observed job_id=%llu (expected=%llu)\n",
               static_cast<unsigned long long>(observed),
               static_cast<unsigned long long>(expected_job));
  return 0;
}

}  // namespace
}  // namespace hotpath::episode20

/**
 * @brief CLI entry point demonstrating `std::map` iterator stability vs.
 *        `absl::btree_map` and `SoaFlatMap` invalidation under ASan.
 *
 * @param argc Command-line argument count.
 * @param argv Command-line argument vector.
 * @return Zero on valid handle dereference, non-zero (or ASan abort) otherwise.
 */
int main(int argc, char** argv) {
  absl::ParseCommandLine(argc, argv);
  const std::string mode = absl::GetFlag(FLAGS_mode);
  if (mode == "std_map") return hotpath::episode20::RunStdMapStability();
  if (mode == "absl_btree") {
    return hotpath::episode20::RunAbseilBtreeInvalidation();
  }
  if (mode == "soa_flat_map") {
    return hotpath::episode20::RunSoaFlatMapInvalidation();
  }
  absl::FPrintF(stderr, "Unknown --mode=%s\n", mode);
  return 2;
}
