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

#ifndef HOTPATH_COMMON_JAVA_RING_BUFFER_TELEMETRY_WIRE_PROTOCOL_H_
#define HOTPATH_COMMON_JAVA_RING_BUFFER_TELEMETRY_WIRE_PROTOCOL_H_

/**
 * @file telemetry_wire_protocol.h
 * @brief Shared C++20 / Java 25 FFM binary wire protocol and Linux MMU
 * Magic-Mirror ring buffer.
 *
 * Adapted directly from Episode 03's BroadcastRingBuffer to match Episode 18's
 * TelemetryFrameLayout.java bit-for-bit, enabling:
 *   1. Fair apples-to-apples Java 25 vs. C++20 throughput & latency parity.
 *   2. Live zero-copy cross-process Java 25 <-> C++20 shared-memory telemetry
 * IPC!
 */

#include <fcntl.h>
#include <immintrin.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

#include <atomic>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <memory>
#include <string>

namespace hotpath::episode18 {

inline constexpr uint64_t kRingMagic = 0x48505452494E4731ULL;  // "HPTRING1"
inline constexpr uint32_t kProtocolVersion = 1;
inline constexpr uint32_t kMaxConsumers = 16;
inline constexpr size_t kHeaderSizeBytes = 4096;
inline constexpr size_t kCacheMoatBytes = 128;  // 2x 64B cache lines

inline constexpr uint32_t kFlagError = 1u;
inline constexpr uint32_t kFlagSlowSpan = 1u << 1;

/**
 * @brief 128-byte isolated consumer control slot inside the 4 KiB shared
 * header.
 */
struct alignas(kCacheMoatBytes) ConsumerSlot {
  std::atomic<int32_t> active{0};
  int32_t consumer_id{0};
  std::atomic<int64_t> cursor{0};
  std::atomic<int64_t> frames_consumed{0};
  std::atomic<int64_t> checksum{0};
  std::atomic<int64_t> heartbeat_ns{0};
  uint8_t padding[88];
};

static_assert(sizeof(ConsumerSlot) == 128,
              "ConsumerSlot must be exactly 128 bytes");
static_assert(offsetof(ConsumerSlot, active) == 0);
static_assert(offsetof(ConsumerSlot, consumer_id) == 4);
static_assert(offsetof(ConsumerSlot, cursor) == 8);
static_assert(offsetof(ConsumerSlot, frames_consumed) == 16);
static_assert(offsetof(ConsumerSlot, checksum) == 24);
static_assert(offsetof(ConsumerSlot, heartbeat_ns) == 32);

/**
 * @brief 4,096-byte page-aligned shared control header matching
 * TelemetryFrameLayout.java.
 */
struct alignas(kHeaderSizeBytes) SharedRingHeader {
  // Block 0 [0..127]: Static metadata
  std::atomic<uint64_t> magic{0};
  uint32_t version{0};
  uint32_t reserved0{0};
  uint64_t data_capacity{0};
  uint32_t max_consumers{0};
  uint32_t reserved1{0};
  uint8_t pad0[96];

  // Block 1 [128..255]: Producer cursor
  std::atomic<int64_t> producer_cursor{0};
  uint8_t pad1[120];

  // Block 2 [256..383]: Commit cursor
  std::atomic<int64_t> commit_cursor{0};
  uint8_t pad2[120];

  // Block 3 [384..511]: Shutdown & producer totals
  std::atomic<int32_t> shutdown_flag{0};
  int32_t reserved2{0};
  std::atomic<int64_t> produced_frames{0};
  std::atomic<int64_t> producer_checksum{0};
  uint8_t pad3[104];

  // Blocks 4..19 [512..2559]: 16 x 128B ConsumerSlots
  ConsumerSlot consumers[kMaxConsumers];

  // Remaining header page bytes [2560..4095]
  uint8_t trailing_pad[kHeaderSizeBytes - 512 -
                       (kMaxConsumers * sizeof(ConsumerSlot))];
};

static_assert(sizeof(SharedRingHeader) == kHeaderSizeBytes,
              "Header must be 4096 bytes");
static_assert(offsetof(SharedRingHeader, magic) == 0);
static_assert(offsetof(SharedRingHeader, version) == 8);
static_assert(offsetof(SharedRingHeader, data_capacity) == 16);
static_assert(offsetof(SharedRingHeader, max_consumers) == 24);
static_assert(offsetof(SharedRingHeader, producer_cursor) == 128);
static_assert(offsetof(SharedRingHeader, commit_cursor) == 256);
static_assert(offsetof(SharedRingHeader, shutdown_flag) == 384);
static_assert(offsetof(SharedRingHeader, produced_frames) == 392);
static_assert(offsetof(SharedRingHeader, producer_checksum) == 400);
static_assert(offsetof(SharedRingHeader, consumers) == 512);

/**
 * @brief 32-byte variable-length telemetry frame header matching Java
 * FrameHeader layout.
 */
struct alignas(8) TelemetryFrameHeader {
  int64_t sequence;
  int64_t timestamp_ns;
  int32_t service_id;
  int32_t latency_us;
  int32_t payload_length;
  int32_t flags_and_tag;
};

static_assert(sizeof(TelemetryFrameHeader) == 32,
              "FrameHeader must be 32 bytes");
static_assert(offsetof(TelemetryFrameHeader, sequence) == 0);
static_assert(offsetof(TelemetryFrameHeader, timestamp_ns) == 8);
static_assert(offsetof(TelemetryFrameHeader, service_id) == 16);
static_assert(offsetof(TelemetryFrameHeader, latency_us) == 20);
static_assert(offsetof(TelemetryFrameHeader, payload_length) == 24);
static_assert(offsetof(TelemetryFrameHeader, flags_and_tag) == 28);

inline constexpr uint64_t kFrameChecksumGoldenRatio = 0x9E3779B97F4A7C15ULL;
inline constexpr int kFirstPayloadWordRot = 11;
inline constexpr int kLastPayloadWordRot = 19;
inline constexpr int kLastSentinelSeqRot = 23;
inline constexpr uint64_t kFirstPayloadSentinel = 0xA11CE00000000000ULL;
inline constexpr uint64_t kLastPayloadSentinel = 0xB0B0000000000000ULL;
inline constexpr int32_t kMinEdgeWordPayloadBytes = 8;
inline constexpr int64_t kSyntheticServiceMask = 63LL;
inline constexpr int32_t kSyntheticBaseLatencyUs = 120;
inline constexpr int64_t kSyntheticLatencyStride = 37LL;
inline constexpr int64_t kSyntheticLatencyMask = 4095LL;
inline constexpr int64_t kSyntheticErrorPeriodMask = 127LL;
inline constexpr int32_t kSyntheticSlowSpanThresholdUs = 3500;

/**
 * @struct FrameChecksumFields
 * @brief Cohesive header and sentinel payload words for variable-frame hashing.
 */
struct FrameChecksumFields {
  int64_t sequence = 0;
  int64_t timestamp_ns = 0;
  int32_t service_id = 0;
  int32_t latency_us = 0;
  int32_t payload_length = 0;
  int32_t flags_and_tag = 0;
  uint64_t first_word = 0;
  uint64_t last_word = 0;
};

/**
 * @struct FrameBatchPublishSpec
 * @brief Cohesive parameters for publishing a contiguous batch of variable
 *        wire frames into `CppMagicMirrorRing`.
 */
struct FrameBatchPublishSpec {
  int64_t start_seq = 0;
  int count = 0;
  int64_t timestamp_ns = 0;
  const uint8_t* payload_template = nullptr;
  int32_t payload_length = 0;
};

/**
 * @struct ConsumerDrainRequest
 * @brief Cohesive consumer slot ID, byte cursor, and batch limit for draining.
 */
struct ConsumerDrainRequest {
  int consumer_id = 0;
  int64_t local_cursor = 0;
  int max_frames = 0;
};

/**
 * @brief Computes 8-byte aligned total wire frame size in bytes.
 */
[[nodiscard]] inline uint32_t AlignedFrameSize(int32_t payload_length) {
  static constexpr int32_t kWordAlignMask = 7;
  return static_cast<uint32_t>(
      sizeof(TelemetryFrameHeader) +
      ((payload_length + kWordAlignMask) & ~kWordAlignMask));
}

/**
 * @brief Computes deterministic 64-bit checksum matching
 * TelemetryFrameLayout.checksumVariableFrame.
 * @param fields Cohesive frame header and edge payload words.
 * @return 64-bit integrity checksum.
 */
[[nodiscard]] inline uint64_t ComputeFrameChecksum(
    const FrameChecksumFields& fields) {
  uint64_t h =
      static_cast<uint64_t>(fields.sequence) * kFrameChecksumGoldenRatio;
  h ^= static_cast<uint64_t>(fields.timestamp_ns);
  h ^= (static_cast<uint64_t>(static_cast<uint32_t>(fields.service_id)) << 32) |
       static_cast<uint32_t>(fields.latency_us);
  h ^= (static_cast<uint64_t>(static_cast<uint32_t>(fields.payload_length))
        << 32) |
       static_cast<uint32_t>(fields.flags_and_tag);
  h ^= std::rotl(fields.first_word, kFirstPayloadWordRot);
  h ^= std::rotr(fields.last_word, kLastPayloadWordRot);
  return h;
}

/**
 * @brief Sink accumulator mirroring Java TelemetrySinkState.
 */
struct TelemetrySinkStats {
  uint64_t frames_consumed{0};
  uint64_t checksum{0};
  uint64_t alert_count{0};
  uint64_t total_latency_us{0};
  uint64_t total_payload_bytes{0};
  int64_t last_timestamp_ns{0};
};

/**
 * @brief C++20 Magic-Mirror Broadcast Ring Buffer (Episode 03 lineage, Episode
 * 18 wire protocol).
 */
class CppMagicMirrorRing {
 public:
  static std::unique_ptr<CppMagicMirrorRing> CreateAnonymous(
      size_t capacity, int initial_consumers) {
    long page_size = sysconf(_SC_PAGESIZE);
    if (capacity == 0 || (capacity & (capacity - 1)) != 0 ||
        (capacity % static_cast<size_t>(page_size)) != 0) {
      return nullptr;
    }

    int fd = memfd_create("hotpath_ep18_cpp_ring", MFD_CLOEXEC);
    if (fd < 0) return nullptr;
    if (ftruncate(fd, static_cast<off_t>(capacity)) != 0) {
      close(fd);
      return nullptr;
    }

    uint8_t* mirrored = MapDoubleMirror(fd, capacity);
    close(fd);
    if (!mirrored) return nullptr;

    void* hdr_raw = nullptr;
    if (posix_memalign(&hdr_raw, kHeaderSizeBytes, kHeaderSizeBytes) != 0) {
      munmap(mirrored, 2 * capacity);
      return nullptr;
    }
    std::memset(hdr_raw, 0, kHeaderSizeBytes);
    std::memset(mirrored, 0, capacity);

    auto ring = std::unique_ptr<CppMagicMirrorRing>(new CppMagicMirrorRing());
    ring->header_ = new (hdr_raw) SharedRingHeader();
    ring->header_is_mmap_ = false;
    ring->data_ = mirrored;
    ring->capacity_ = capacity;
    ring->data_mask_ = capacity - 1;
    ring->num_active_consumers_ = initial_consumers;
    ring->InitHeader(initial_consumers);
    return ring;
  }

  static std::unique_ptr<CppMagicMirrorRing> AttachSharedIpc(
      const std::string& shm_base_name) {
    std::string meta_name = shm_base_name + "_meta";
    std::string data_name = shm_base_name + "_data";

    int meta_fd = shm_open(meta_name.c_str(), O_RDWR, 0);
    if (meta_fd < 0) return nullptr;
    void* hdr_raw = mmap(nullptr, kHeaderSizeBytes, PROT_READ | PROT_WRITE,
                         MAP_SHARED, meta_fd, 0);
    close(meta_fd);
    if (hdr_raw == MAP_FAILED) return nullptr;

    auto* hdr = reinterpret_cast<SharedRingHeader*>(hdr_raw);
    if (hdr->magic.load(std::memory_order_acquire) != kRingMagic) {
      munmap(hdr_raw, kHeaderSizeBytes);
      return nullptr;
    }
    size_t capacity = static_cast<size_t>(hdr->data_capacity);
    int data_fd = shm_open(data_name.c_str(), O_RDWR, 0);
    if (data_fd < 0) {
      munmap(hdr_raw, kHeaderSizeBytes);
      return nullptr;
    }
    uint8_t* mirrored = MapDoubleMirror(data_fd, capacity);
    close(data_fd);
    if (!mirrored) {
      munmap(hdr_raw, kHeaderSizeBytes);
      return nullptr;
    }

    auto ring = std::unique_ptr<CppMagicMirrorRing>(new CppMagicMirrorRing());
    ring->header_ = hdr;
    ring->header_is_mmap_ = true;
    ring->data_ = mirrored;
    ring->capacity_ = capacity;
    ring->data_mask_ = capacity - 1;
    return ring;
  }

  ~CppMagicMirrorRing() {
    if (data_) {
      munmap(data_, 2 * capacity_);
    }
    if (header_) {
      if (header_is_mmap_) {
        munmap(header_, kHeaderSizeBytes);
      } else {
        header_->~SharedRingHeader();
        free(header_);
      }
    }
  }

  int RegisterConsumer() {
    for (uint32_t i = 0; i < kMaxConsumers; ++i) {
      int32_t expected = 0;
      if (header_->consumers[i].active.compare_exchange_strong(
              expected, 1, std::memory_order_acq_rel)) {
        header_->consumers[i].consumer_id = static_cast<int32_t>(i);
        header_->consumers[i].cursor.store(0, std::memory_order_release);
        return static_cast<int>(i);
      }
    }
    return -1;
  }

  uint64_t PublishFrameBatch(const FrameBatchPublishSpec& spec) {
    const int64_t start_seq = spec.start_seq;
    const int count = spec.count;
    const int64_t timestamp_ns = spec.timestamp_ns;
    const uint8_t* payload_template = spec.payload_template;
    const int32_t payload_length = spec.payload_length;
    const uint32_t frame_size = AlignedFrameSize(payload_length);
    const int64_t target_end =
        local_producer_cursor_ + static_cast<int64_t>(count) * frame_size;

    if (target_end - cached_min_consumer_cursor_ >
        static_cast<int64_t>(capacity_)) {
      int64_t min_cons = 0;
      while (target_end - (min_cons = MinActiveConsumerCursor()) >
             static_cast<int64_t>(capacity_)) {
        _mm_pause();
      }
      cached_min_consumer_cursor_ = min_cons;
    }

    int64_t cursor = local_producer_cursor_;
    uint64_t batch_checksum = 0;
    for (int i = 0; i < count; ++i) {
      const int64_t seq = start_seq + i;
      const size_t offset = static_cast<size_t>(cursor) & data_mask_;
      const int32_t service_id =
          static_cast<int32_t>(seq & kSyntheticServiceMask);
      const int32_t latency_us =
          kSyntheticBaseLatencyUs +
          static_cast<int32_t>((seq * kSyntheticLatencyStride) &
                               kSyntheticLatencyMask);
      const int32_t flags = ((seq & kSyntheticErrorPeriodMask) == 0)
                                ? static_cast<int32_t>(kFlagError)
                                : (latency_us > kSyntheticSlowSpanThresholdUs
                                       ? static_cast<int32_t>(kFlagSlowSpan)
                                       : 0);

      auto* fh = reinterpret_cast<TelemetryFrameHeader*>(data_ + offset);
      fh->sequence = seq;
      fh->timestamp_ns = timestamp_ns;
      fh->service_id = service_id;
      fh->latency_us = latency_us;
      fh->payload_length = payload_length;
      fh->flags_and_tag = flags;

      uint8_t* payload_ptr = data_ + offset + sizeof(TelemetryFrameHeader);
      if (payload_length > 0) {
        std::memcpy(payload_ptr, payload_template,
                    static_cast<size_t>(payload_length));
      }

      uint64_t first_word = 0;
      uint64_t last_word = 0;
      if (payload_length >= kMinEdgeWordPayloadBytes) {
        first_word = kFirstPayloadSentinel ^
                     (static_cast<uint64_t>(seq) * kFrameChecksumGoldenRatio);
        last_word = kLastPayloadSentinel ^
                    std::rotl(static_cast<uint64_t>(seq), kLastSentinelSeqRot);
        std::memcpy(payload_ptr, &first_word, sizeof(uint64_t));
        std::memcpy(payload_ptr + (payload_length - kMinEdgeWordPayloadBytes),
                    &last_word, sizeof(uint64_t));
      }

      batch_checksum ^= ComputeFrameChecksum(FrameChecksumFields{
          .sequence = seq,
          .timestamp_ns = timestamp_ns,
          .service_id = service_id,
          .latency_us = latency_us,
          .payload_length = payload_length,
          .flags_and_tag = flags,
          .first_word = first_word,
          .last_word = last_word,
      });
      cursor += frame_size;
    }

    local_producer_cursor_ = cursor;
    header_->producer_cursor.store(cursor, std::memory_order_release);
    header_->commit_cursor.store(cursor, std::memory_order_release);
    return batch_checksum;
  }

  int64_t DrainFrames(ConsumerDrainRequest request, TelemetrySinkStats& stats) {
    const int consumer_id = request.consumer_id;
    const int64_t local_cursor = request.local_cursor;
    const int max_frames = request.max_frames;
    int64_t commit = header_->commit_cursor.load(std::memory_order_acquire);
    while (local_cursor >= commit) {
      if (header_->shutdown_flag.load(std::memory_order_acquire) != 0) {
        commit = header_->commit_cursor.load(std::memory_order_acquire);
        if (local_cursor >= commit) {
          return local_cursor;
        }
        break;
      }
      _mm_pause();
      commit = header_->commit_cursor.load(std::memory_order_acquire);
    }

    int64_t cursor = local_cursor;
    int drained = 0;
    while (cursor < commit && drained < max_frames) {
      const size_t offset = static_cast<size_t>(cursor) & data_mask_;
      const auto* fh =
          reinterpret_cast<const TelemetryFrameHeader*>(data_ + offset);
      const int32_t payload_len = fh->payload_length;

      uint64_t first_word = 0;
      uint64_t last_word = 0;
      if (payload_len >= kMinEdgeWordPayloadBytes) {
        const uint8_t* payload_ptr =
            data_ + offset + sizeof(TelemetryFrameHeader);
        std::memcpy(&first_word, payload_ptr, sizeof(uint64_t));
        std::memcpy(&last_word,
                    payload_ptr + (payload_len - kMinEdgeWordPayloadBytes),
                    sizeof(uint64_t));
      }
      const uint64_t csum = ComputeFrameChecksum(FrameChecksumFields{
          .sequence = fh->sequence,
          .timestamp_ns = fh->timestamp_ns,
          .service_id = fh->service_id,
          .latency_us = fh->latency_us,
          .payload_length = payload_len,
          .flags_and_tag = fh->flags_and_tag,
          .first_word = first_word,
          .last_word = last_word,
      });

      stats.frames_consumed++;
      stats.last_timestamp_ns = fh->timestamp_ns;
      stats.checksum ^= csum;
      if ((static_cast<uint32_t>(fh->flags_and_tag) &
           (kFlagError | kFlagSlowSpan)) != 0) {
        stats.alert_count++;
      }
      stats.total_latency_us += static_cast<uint64_t>(fh->latency_us);
      stats.total_payload_bytes += static_cast<uint64_t>(payload_len);

      cursor += AlignedFrameSize(payload_len);
      drained++;
    }

    header_->consumers[consumer_id].cursor.store(cursor,
                                                 std::memory_order_release);
    return cursor;
  }

  void SignalShutdown(int64_t total_frames, uint64_t checksum) {
    header_->produced_frames.store(total_frames, std::memory_order_release);
    header_->producer_checksum.store(static_cast<int64_t>(checksum),
                                     std::memory_order_release);
    header_->shutdown_flag.store(1, std::memory_order_release);
  }

  void PublishConsumerSummary(int consumer_id,
                              const TelemetrySinkStats& stats) {
    header_->consumers[consumer_id].frames_consumed.store(
        static_cast<int64_t>(stats.frames_consumed), std::memory_order_release);
    header_->consumers[consumer_id].checksum.store(
        static_cast<int64_t>(stats.checksum), std::memory_order_release);
  }

  [[nodiscard]] bool IsShutdown() const {
    return header_->shutdown_flag.load(std::memory_order_acquire) != 0;
  }
  [[nodiscard]] int64_t CommitCursor() const {
    return header_->commit_cursor.load(std::memory_order_acquire);
  }
  [[nodiscard]] int64_t ExpectedProducerFrames() const {
    return header_->produced_frames.load(std::memory_order_acquire);
  }
  [[nodiscard]] uint64_t ExpectedProducerChecksum() const {
    return static_cast<uint64_t>(
        header_->producer_checksum.load(std::memory_order_acquire));
  }
  [[nodiscard]] size_t capacity() const { return capacity_; }
  [[nodiscard]] uint8_t* raw_data() const { return data_; }

 private:
  CppMagicMirrorRing() = default;

  void InitHeader(int initial_consumers) {
    header_->version = kProtocolVersion;
    header_->data_capacity = capacity_;
    header_->max_consumers = kMaxConsumers;
    header_->producer_cursor.store(0, std::memory_order_release);
    header_->commit_cursor.store(0, std::memory_order_release);
    header_->shutdown_flag.store(0, std::memory_order_release);
    for (int i = 0; i < initial_consumers; ++i) {
      header_->consumers[i].consumer_id = i;
      header_->consumers[i].cursor.store(0, std::memory_order_release);
      header_->consumers[i].active.store(1, std::memory_order_release);
    }
    header_->magic.store(kRingMagic, std::memory_order_release);
  }

  static uint8_t* MapDoubleMirror(int fd, size_t capacity) {
    void* base = mmap(nullptr, 2 * capacity, PROT_NONE,
                      MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (base == MAP_FAILED) return nullptr;
    if (mmap(base, capacity, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_FIXED, fd,
             0) == MAP_FAILED) {
      munmap(base, 2 * capacity);
      return nullptr;
    }
    if (mmap(static_cast<uint8_t*>(base) + capacity, capacity,
             PROT_READ | PROT_WRITE, MAP_SHARED | MAP_FIXED, fd,
             0) == MAP_FAILED) {
      munmap(base, 2 * capacity);
      return nullptr;
    }
    return static_cast<uint8_t*>(base);
  }

  int64_t MinActiveConsumerCursor() const {
    int64_t min_val = INT64_MAX;
    uint32_t limit = std::max<uint32_t>(
        static_cast<uint32_t>(num_active_consumers_), kMaxConsumers);
    for (uint32_t i = 0; i < limit; ++i) {
      if (header_->consumers[i].active.load(std::memory_order_acquire) != 0) {
        int64_t c =
            header_->consumers[i].cursor.load(std::memory_order_acquire);
        if (c < min_val) min_val = c;
      }
    }
    return min_val == INT64_MAX ? local_producer_cursor_ : min_val;
  }

  SharedRingHeader* header_{nullptr};
  bool header_is_mmap_{false};
  uint8_t* data_{nullptr};
  size_t capacity_{0};
  size_t data_mask_{0};
  int num_active_consumers_{0};
  int64_t local_producer_cursor_{0};
  int64_t cached_min_consumer_cursor_{0};
};

}  // namespace hotpath::episode18

#endif  // HOTPATH_COMMON_JAVA_RING_BUFFER_TELEMETRY_WIRE_PROTOCOL_H_
