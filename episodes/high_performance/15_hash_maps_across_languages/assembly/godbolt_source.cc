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
 * @file godbolt_source.cc
 * @brief Self-contained Compiler Explorer (Godbolt) comparison file
 * contrasting x86-64 codegen (`-std=c++20 -O3 -march=znver4`) for:
 *   1. `std::unordered_map<uint64_t, uint64_t>::find` (identity hash, prime
 *      modulo / libdivide, and linked-node pointer chasing),
 *   2. SwissTable 16-slot SIMD control-byte group probing (`vpcmpeqb` +
 *      `vpmovmskb` + `tzcnt`), and
 *   3. `FxHash` single-multiply vs. SipHash-1-3 ARX compression round.
 */

#include <immintrin.h>

#include <bit>
#include <cstdint>
#include <unordered_map>

namespace hotpath::godbolt_ep15 {

/**
 * @brief Standard C++20 node-chaining lookup (libstdc++ identity hash).
 * @param table Hash table to probe.
 * @param key 64-bit lookup key.
 * @return Associated value if found, or 0 otherwise.
 */
std::uint64_t FindStdUnorderedMap(
    const std::unordered_map<std::uint64_t, std::uint64_t>& table,
    std::uint64_t key) noexcept {
  const auto it = table.find(key);
  return (it != table.end()) ? it->second : 0ULL;
}

/**
 * @struct ProbeResult
 * @brief Result of a 16-slot SSE2 SwissTable control-byte probe.
 */
struct ProbeResult {
  std::uint32_t match_mask;
  bool has_empty;
};

/**
 * @brief Probes 16 SwissTable H2 control bytes in parallel using SSE2 SIMD.
 * @param ctrl_group Pointer to 16-byte control group.
 * @param h2_tag 7-bit H2 fingerprint tag.
 * @return Bitmask of matching slots and empty-slot termination indicator.
 */
[[nodiscard]] ProbeResult ProbeSwissGroup16(const std::int8_t* ctrl_group,
                                            std::int8_t h2_tag) noexcept {
  const __m128i ctrl =
      _mm_loadu_si128(reinterpret_cast<const __m128i*>(ctrl_group));
  const __m128i match_vec = _mm_cmpeq_epi8(ctrl, _mm_set1_epi8(h2_tag));
  const __m128i empty_vec = _mm_cmpeq_epi8(ctrl, _mm_set1_epi8(-128));
  return ProbeResult{
      static_cast<std::uint32_t>(_mm_movemask_epi8(match_vec)),
      _mm_movemask_epi8(empty_vec) != 0,
  };
}

/**
 * @brief Extracts and clears the lowest set bit from a SwissTable match mask.
 * @param mask Non-zero bitmask updated in-place to clear the lowest set bit.
 * @return Zero-based candidate slot index (`0..15`).
 */
[[nodiscard]] int NextCandidateSlot(std::uint32_t& mask) noexcept {
  const int bit = std::countr_zero(mask);
  mask &= (mask - 1U);
  return bit;
}

inline constexpr std::uint64_t kFxHashMultiplier = 0x517cc1b727220a95ULL;
inline constexpr int kSipRot1 = 13;
inline constexpr int kSipRot2 = 16;
inline constexpr int kSipRot3 = 21;
inline constexpr int kSipRot4 = 17;
inline constexpr int kSipHalfWordRot = 32;

/**
 * @brief Computes a 1-cycle multiplicative FxHash digest for a 64-bit key.
 * @param key 64-bit integer key.
 * @return Mixed 64-bit FxHash value.
 */
[[nodiscard]] std::uint64_t HashFxU64(std::uint64_t key) noexcept {
  return key * kFxHashMultiplier;
}

/**
 * @struct SipState
 * @brief Internal 256-bit (4 x 64-bit word) SipHash state vector.
 */
struct SipState {
  std::uint64_t v0 = 0;
  std::uint64_t v1 = 0;
  std::uint64_t v2 = 0;
  std::uint64_t v3 = 0;
};

/**
 * @brief Executes one SipHash-1-3 Add-Rotate-XOR (ARX) compression round.
 * @param state Four-word internal SipHash state passed by value in registers.
 * @return XOR fold of the four mixed state words.
 */
[[nodiscard]] std::uint64_t SipRoundMix(SipState state) noexcept {
  state.v0 += state.v1;
  state.v1 = std::rotl(state.v1, kSipRot1) ^ state.v0;
  state.v0 = std::rotl(state.v0, kSipHalfWordRot);
  state.v2 += state.v3;
  state.v3 = std::rotl(state.v3, kSipRot2) ^ state.v2;
  state.v0 += state.v3;
  state.v3 = std::rotl(state.v3, kSipRot3) ^ state.v0;
  state.v2 += state.v1;
  state.v1 = std::rotl(state.v1, kSipRot4) ^ state.v2;
  state.v2 = std::rotl(state.v2, kSipHalfWordRot);
  return state.v0 ^ state.v1 ^ state.v2 ^ state.v3;
}

}  // namespace hotpath::godbolt_ep15
