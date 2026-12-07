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
 * @file binary_size_probe.cc
 * @brief Chromium-style .text binary-size comparison across 12 distinct
 *        non-trivial map instantiations (`std::map`, `SoaFlatMap`,
 *        `boost::container::flat_map`, and `absl::btree_map`).
 */

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "absl/container/btree_map.h"
#include "boost/container/flat_map.hpp"
#include "common/ordered_maps/ordered_maps.h"

#ifndef PROBE_KIND
#define PROBE_KIND 1
#endif

namespace hotpath::episode20 {
namespace {

/**
 * @brief Distinct non-trivial payload struct tagged by `Tag` so every
 *        instantiation emits unique move/copy/comparison codegen.
 * @tparam Tag Compile-time discriminator creating 12 distinct C++ types.
 */
template <int Tag>
struct ConfigPayload {
  std::string label;
  std::vector<uint64_t> buckets;
  uint64_t revision = Tag;
  uint32_t timeout_ms = 500 + Tag;
  bool enabled = true;
};

/**
 * @brief Constructs a populated ConfigPayload instance.
 * @tparam Tag Type discriminator.
 * @param id Numeric entry identifier.
 * @return Populated ConfigPayload.
 */
template <int Tag>
ConfigPayload<Tag> MakeConfig(uint64_t id) {
  ConfigPayload<Tag> cfg;
  cfg.label = "route-policy-" + std::to_string(Tag) + "-" + std::to_string(id);
  cfg.buckets = {id, id + Tag, id * 3 + 1};
  cfg.revision = id + Tag;
  return cfg;
}

/**
 * @brief Exercises insert, lower_bound, and erase for integer-keyed maps.
 * @tparam Tag Distinct payload discriminator.
 * @tparam Key Integer key type.
 * @param seed Runtime seed preventing constant-folding.
 * @return Accumulated checksum.
 */
template <int Tag, typename Key>
__attribute__((noinline)) uint64_t ExerciseType(uint64_t seed) {
  using Val = ConfigPayload<Tag>;
  uint64_t acc = 0;

#if PROBE_KIND == 1
  std::map<Key, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    Key k = static_cast<Key>(seed + ((i * 7 + Tag) & 31));
    m.insert_or_assign(k, MakeConfig<Tag>(i));
  }
  auto it = m.lower_bound(static_cast<Key>(seed + 5));
  if (it != m.end()) acc += it->second.revision + it->second.label.size();
  m.erase(static_cast<Key>(seed + 7));
  acc += m.size();
#elif PROBE_KIND == 2
  SoaFlatMap<Key, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    Key k = static_cast<Key>(seed + ((i * 7 + Tag) & 31));
    m.InsertOrAssign(k, MakeConfig<Tag>(i));
  }
  const size_t idx = m.LowerBoundIndex(static_cast<Key>(seed + 5));
  if (idx < m.size()) {
    acc += m.values()[idx].revision + m.values()[idx].label.size();
  }
  m.Erase(static_cast<Key>(seed + 7));
  acc += m.size();
#elif PROBE_KIND == 3
  boost::container::flat_map<Key, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    Key k = static_cast<Key>(seed + ((i * 7 + Tag) & 31));
    m.insert_or_assign(k, MakeConfig<Tag>(i));
  }
  auto it = m.lower_bound(static_cast<Key>(seed + 5));
  if (it != m.end()) acc += it->second.revision + it->second.label.size();
  m.erase(static_cast<Key>(seed + 7));
  acc += m.size();
#elif PROBE_KIND == 4
  absl::btree_map<Key, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    Key k = static_cast<Key>(seed + ((i * 7 + Tag) & 31));
    m.insert_or_assign(k, MakeConfig<Tag>(i));
  }
  auto it = m.lower_bound(static_cast<Key>(seed + 5));
  if (it != m.end()) acc += it->second.revision + it->second.label.size();
  m.erase(static_cast<Key>(seed + 7));
  acc += m.size();
#endif
  return acc;
}

/**
 * @brief Exercises insert, lower_bound, and erase for string-keyed maps.
 * @tparam Tag Distinct payload discriminator.
 * @param seed Runtime seed preventing constant-folding.
 * @return Accumulated checksum.
 */
template <int Tag>
__attribute__((noinline)) uint64_t ExerciseStringKey(uint64_t seed) {
  using Val = ConfigPayload<Tag>;
  uint64_t acc = 0;
  auto mk = [&](uint64_t i) {
    return "svc-" + std::to_string(Tag) + "-" + std::to_string(seed + i);
  };

#if PROBE_KIND == 1
  std::map<std::string, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    m.insert_or_assign(mk(i), MakeConfig<Tag>(i));
  }
  auto it = m.lower_bound(mk(5));
  if (it != m.end()) acc += it->second.revision;
  m.erase(mk(7));
  acc += m.size();
#elif PROBE_KIND == 2
  SoaFlatMap<std::string, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    m.InsertOrAssign(mk(i), MakeConfig<Tag>(i));
  }
  const size_t idx = m.LowerBoundIndex(mk(5));
  if (idx < m.size()) acc += m.values()[idx].revision;
  m.Erase(mk(7));
  acc += m.size();
#elif PROBE_KIND == 3
  boost::container::flat_map<std::string, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    m.insert_or_assign(mk(i), MakeConfig<Tag>(i));
  }
  auto it = m.lower_bound(mk(5));
  if (it != m.end()) acc += it->second.revision;
  m.erase(mk(7));
  acc += m.size();
#elif PROBE_KIND == 4
  absl::btree_map<std::string, Val> m;
  for (uint64_t i = 0; i < 16; ++i) {
    m.insert_or_assign(mk(i), MakeConfig<Tag>(i));
  }
  auto it = m.lower_bound(mk(5));
  if (it != m.end()) acc += it->second.revision;
  m.erase(mk(7));
  acc += m.size();
#endif
  return acc;
}

}  // namespace
}  // namespace hotpath::episode20

/**
 * @brief Entry point exercising 12 distinct ordered-map instantiations so the
 *        linker retains all `.text` machine code for size comparison.
 *
 * @param argc Argument count.
 * @param argv Argument vector.
 * @return Zero on non-zero checksum, 1 otherwise.
 */
int main(int argc, char** argv) {
  (void)argv;
  const uint64_t s = static_cast<uint64_t>(argc) * 13ULL;
  uint64_t total = 0;
  total += hotpath::episode20::ExerciseType<1, uint64_t>(s);
  total += hotpath::episode20::ExerciseType<2, uint64_t>(s);
  total += hotpath::episode20::ExerciseType<3, uint64_t>(s);
  total += hotpath::episode20::ExerciseType<4, int64_t>(s);
  total += hotpath::episode20::ExerciseType<5, uint32_t>(s);
  total += hotpath::episode20::ExerciseType<6, int32_t>(s);
  total += hotpath::episode20::ExerciseType<7, uint64_t>(s);
  total += hotpath::episode20::ExerciseType<8, uint32_t>(s);
  total += hotpath::episode20::ExerciseStringKey<9>(s);
  total += hotpath::episode20::ExerciseStringKey<10>(s);
  total += hotpath::episode20::ExerciseStringKey<11>(s);
  total += hotpath::episode20::ExerciseStringKey<12>(s);
  std::printf("probe_kind=%d checksum=%llu\n", PROBE_KIND,
              static_cast<unsigned long long>(total));
  return 0;
}
