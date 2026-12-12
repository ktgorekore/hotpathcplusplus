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
 * @file cpp_ring_parity.cc
 * @brief Bare-metal C++20 parity runner for Episode 18 (Java 25 vs. C++20
 * showdown).
 *
 * Benchmarks:
 *   1. Naive C++20 baseline (std::mutex + 3x std::queue<TelemetryRecord> +
 * condvar) to prove mechanically sympathetic Java 25 crushes naive C++.
 *   2. Episode 03-derived CppMagicMirrorRing across 64B, 512B, 4096B, 8192B
 * wire frames (1P -> 3C broadcast) with identical 64-bit checksums to Java 25
 * V6.
 *   3. Cold-start first-100K window curve (zero JIT warmup in C++20).
 *   4. Coordinated-omission-corrected paced end-to-end latency (500K events/s,
 * 1M samples).
 */

#include <algorithm>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <deque>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "common/java_ring_buffer/telemetry_wire_protocol.h"

namespace hotpath::episode18 {

using Clock = std::chrono::steady_clock;

inline int64_t NowNs() {
  return std::chrono::duration_cast<std::chrono::nanoseconds>(
             Clock::now().time_since_epoch())
      .count();
}

struct NaiveTelemetryRecord {
  int64_t sequence;
  int64_t timestamp_ns;
  int32_t service_id;
  int32_t latency_us;
  int32_t payload_length;
  int32_t flags_and_tag;
  uint64_t first_word;
  uint64_t last_word;
};

struct BoundedMutexQueue {
  std::mutex mu;
  std::condition_variable not_empty;
  std::condition_variable not_full;
  std::deque<NaiveTelemetryRecord> q;
  size_t max_size{65536};

  void Push(const NaiveTelemetryRecord& r) {
    std::unique_lock<std::mutex> lk(mu);
    not_full.wait(lk, [&] { return q.size() < max_size; });
    q.push_back(r);
    lk.unlock();
    not_empty.notify_one();
  }

  NaiveTelemetryRecord Pop() {
    std::unique_lock<std::mutex> lk(mu);
    not_empty.wait(lk, [&] { return !q.empty(); });
    NaiveTelemetryRecord r = q.front();
    q.pop_front();
    lk.unlock();
    not_full.notify_one();
    return r;
  }
};

void RunNaiveCppBaseline(int64_t total_events) {
  constexpr int kConsumers = 3;
  std::vector<std::unique_ptr<BoundedMutexQueue>> queues;
  for (int i = 0; i < kConsumers; ++i) {
    queues.push_back(std::make_unique<BoundedMutexQueue>());
  }

  std::vector<TelemetrySinkStats> stats(kConsumers);
  std::vector<std::thread> consumers;
  for (int i = 0; i < kConsumers; ++i) {
    consumers.emplace_back([&, i] {
      for (int64_t s = 0; s < total_events; ++s) {
        auto r = queues[i]->Pop();
        uint64_t csum = ComputeFrameChecksum(FrameChecksumFields{
            r.sequence, r.timestamp_ns, r.service_id, r.latency_us,
            r.payload_length, r.flags_and_tag, r.first_word, r.last_word});
        stats[i].frames_consumed++;
        stats[i].checksum ^= csum;
      }
    });
  }

  int64_t t0 = NowNs();
  uint64_t expected = 0;
  static constexpr int32_t kDefaultPayloadBytes = 32;
  for (int64_t seq = 0; seq < total_events; ++seq) {
    int32_t svc = static_cast<int32_t>(seq & kSyntheticServiceMask);
    int32_t lat = kSyntheticBaseLatencyUs +
                  static_cast<int32_t>((seq * kSyntheticLatencyStride) &
                                       kSyntheticLatencyMask);
    int32_t flags = ((seq & kSyntheticErrorPeriodMask) == 0)
                        ? static_cast<int32_t>(kFlagError)
                        : (lat > kSyntheticSlowSpanThresholdUs
                               ? static_cast<int32_t>(kFlagSlowSpan)
                               : 0);
    uint64_t w0 = kFirstPayloadSentinel ^
                  (static_cast<uint64_t>(seq) * kFrameChecksumGoldenRatio);
    uint64_t w1 = kLastPayloadSentinel ^
                  std::rotl(static_cast<uint64_t>(seq), kLastSentinelSeqRot);
    NaiveTelemetryRecord rec{seq,   t0, svc, lat, kDefaultPayloadBytes,
                             flags, w0, w1};
    expected ^= ComputeFrameChecksum(FrameChecksumFields{
        seq, t0, svc, lat, kDefaultPayloadBytes, flags, w0, w1});
    for (int i = 0; i < kConsumers; ++i) {
      queues[i]->Push(rec);
    }
  }
  for (auto& c : consumers) c.join();
  int64_t t1 = NowNs();

  bool ok = true;
  for (const auto& s : stats) {
    if (s.frames_consumed != static_cast<uint64_t>(total_events) ||
        s.checksum != expected) {
      ok = false;
    }
  }
  double sec = static_cast<double>(t1 - t0) / 1e9;
  double mops = (static_cast<double>(total_events) / 1e6) / sec;
  std::printf("%-42s | %10.2f ms | %10.2f M/s | %8.2f GiB/s | %s\n",
              "C++20 Mutex Queue (batch=1, 3x deque)", sec * 1000.0, mops,
              (static_cast<double>(total_events) * 64.0) /
                  (1024.0 * 1024.0 * 1024.0) / sec,
              ok ? "PASS" : "FAIL");
}

struct BatchedMutexQueue {
  std::mutex mu;
  std::condition_variable not_empty;
  std::condition_variable not_full;
  std::deque<NaiveTelemetryRecord> q;
  size_t max_size{65536};

  void PushBatch(const NaiveTelemetryRecord* batch, size_t count) {
    std::unique_lock<std::mutex> lk(mu);
    not_full.wait(lk, [&] { return q.size() + count <= max_size; });
    for (size_t i = 0; i < count; ++i) {
      q.push_back(batch[i]);
    }
    lk.unlock();
    not_empty.notify_one();
  }

  size_t PopBatch(std::vector<NaiveTelemetryRecord>& out, size_t max_count) {
    out.clear();
    std::unique_lock<std::mutex> lk(mu);
    not_empty.wait(lk, [&] { return !q.empty(); });
    size_t n = std::min(max_count, q.size());
    for (size_t i = 0; i < n; ++i) {
      out.push_back(q.front());
      q.pop_front();
    }
    lk.unlock();
    not_full.notify_one();
    return n;
  }
};

void RunBatchedMutexCppBaseline(int64_t total_events, int batch_size) {
  constexpr int kConsumers = 3;
  std::vector<std::unique_ptr<BatchedMutexQueue>> queues;
  for (int i = 0; i < kConsumers; ++i) {
    queues.push_back(std::make_unique<BatchedMutexQueue>());
  }

  std::vector<TelemetrySinkStats> stats(kConsumers);
  std::vector<std::thread> consumers;
  for (int i = 0; i < kConsumers; ++i) {
    consumers.emplace_back([&, i] {
      std::vector<NaiveTelemetryRecord> local_batch;
      local_batch.reserve(static_cast<size_t>(batch_size));
      while (stats[i].frames_consumed < static_cast<uint64_t>(total_events)) {
        queues[i]->PopBatch(local_batch, static_cast<size_t>(batch_size));
        for (const auto& r : local_batch) {
          uint64_t csum = ComputeFrameChecksum(FrameChecksumFields{
              r.sequence, r.timestamp_ns, r.service_id, r.latency_us,
              r.payload_length, r.flags_and_tag, r.first_word, r.last_word});
          stats[i].frames_consumed++;
          stats[i].checksum ^= csum;
        }
      }
    });
  }

  int64_t t0 = NowNs();
  uint64_t expected = 0;
  static constexpr int32_t kDefaultPayloadBytes = 32;
  std::vector<NaiveTelemetryRecord> prod_batch;
  prod_batch.reserve(static_cast<size_t>(batch_size));
  int64_t seq = 0;
  while (seq < total_events) {
    int n = static_cast<int>(std::min<int64_t>(batch_size, total_events - seq));
    prod_batch.clear();
    for (int k = 0; k < n; ++k) {
      int64_t s = seq + k;
      int32_t svc = static_cast<int32_t>(s & kSyntheticServiceMask);
      int32_t lat = kSyntheticBaseLatencyUs +
                    static_cast<int32_t>((s * kSyntheticLatencyStride) &
                                         kSyntheticLatencyMask);
      int32_t flags = ((s & kSyntheticErrorPeriodMask) == 0)
                          ? static_cast<int32_t>(kFlagError)
                          : (lat > kSyntheticSlowSpanThresholdUs
                                 ? static_cast<int32_t>(kFlagSlowSpan)
                                 : 0);
      uint64_t w0 = kFirstPayloadSentinel ^
                    (static_cast<uint64_t>(s) * kFrameChecksumGoldenRatio);
      uint64_t w1 = kLastPayloadSentinel ^
                    std::rotl(static_cast<uint64_t>(s), kLastSentinelSeqRot);
      prod_batch.push_back(NaiveTelemetryRecord{
          s, t0, svc, lat, kDefaultPayloadBytes, flags, w0, w1});
      expected ^= ComputeFrameChecksum(FrameChecksumFields{
          s, t0, svc, lat, kDefaultPayloadBytes, flags, w0, w1});
    }
    for (int i = 0; i < kConsumers; ++i) {
      queues[i]->PushBatch(prod_batch.data(), prod_batch.size());
    }
    seq += n;
  }
  for (auto& c : consumers) c.join();
  int64_t t1 = NowNs();

  bool ok = true;
  for (const auto& s : stats) {
    if (s.frames_consumed != static_cast<uint64_t>(total_events) ||
        s.checksum != expected) {
      ok = false;
    }
  }
  double sec = static_cast<double>(t1 - t0) / 1e9;
  double mops = (static_cast<double>(total_events) / 1e6) / sec;
  std::printf("%-42s | %10.2f ms | %10.2f M/s | %8.2f GiB/s | %s\n",
              "C++20 Mutex Queue (batch=64, 3x deque)", sec * 1000.0, mops,
              (static_cast<double>(total_events) * 64.0) /
                  (1024.0 * 1024.0 * 1024.0) / sec,
              ok ? "PASS" : "FAIL");
}

void RunMagicMirrorPayload(int64_t total_frames, int32_t payload_bytes,
                           int batch_size) {
  constexpr size_t kCapacity = 4ULL * 1024ULL * 1024ULL;
  constexpr int kConsumers = 3;
  auto ring = CppMagicMirrorRing::CreateAnonymous(kCapacity, kConsumers);
  std::vector<uint8_t> payload_tpl(std::max<int32_t>(payload_bytes, 8), 0x5A);

  std::vector<TelemetrySinkStats> stats(kConsumers);
  std::vector<std::thread> consumers;
  for (int i = 0; i < kConsumers; ++i) {
    consumers.emplace_back([&, i] {
      int64_t cursor = 0;
      while (stats[i].frames_consumed < static_cast<uint64_t>(total_frames)) {
        cursor = ring->DrainFrames(ConsumerDrainRequest{i, cursor, batch_size},
                                   stats[i]);
      }
    });
  }

  int64_t t0 = NowNs();
  uint64_t expected = 0;
  int64_t seq = 0;
  while (seq < total_frames) {
    int n = static_cast<int>(std::min<int64_t>(batch_size, total_frames - seq));
    expected ^= ring->PublishFrameBatch(
        FrameBatchPublishSpec{seq, n, t0, payload_tpl.data(), payload_bytes});
    seq += n;
  }
  for (auto& c : consumers) c.join();
  int64_t t1 = NowNs();

  bool ok = true;
  for (const auto& s : stats) {
    if (s.frames_consumed != static_cast<uint64_t>(total_frames) ||
        s.checksum != expected) {
      ok = false;
    }
  }
  uint32_t wire = AlignedFrameSize(payload_bytes);
  double sec = static_cast<double>(t1 - t0) / 1e9;
  double mops = (static_cast<double>(total_frames) / 1e6) / sec;
  double gibs = (static_cast<double>(total_frames) * wire) /
                (1024.0 * 1024.0 * 1024.0) / sec;
  char label[64];
  std::snprintf(label, sizeof(label), "C++20 MagicMirror %uB (%dB payload)",
                wire, payload_bytes);
  std::printf("%-42s | %10.2f ms | %10.2f M/s | %8.2f GiB/s | %s (0x%016llx)\n",
              label, sec * 1000.0, mops, gibs, ok ? "PASS" : "FAIL",
              static_cast<unsigned long long>(stats[0].checksum));
}

void RunColdStartCurve() {
  std::printf(
      "\n--- C++20 Cold-Start First-Window Curve (Zero JIT Warmup) ---\n");
  constexpr size_t kCapacity = 4ULL * 1024ULL * 1024ULL;
  constexpr int64_t kWindow = 100000;
  constexpr int kWindows = 10;
  auto ring = CppMagicMirrorRing::CreateAnonymous(kCapacity, 1);
  std::vector<uint8_t> payload_tpl(32, 0x5A);
  TelemetrySinkStats stats;

  static constexpr int kColdBatchSize = 64;
  static constexpr int32_t kColdPayloadBytes = 32;
  std::thread consumer([&] {
    int64_t cursor = 0;
    while (stats.frames_consumed < static_cast<uint64_t>(kWindow * kWindows)) {
      cursor = ring->DrainFrames(
          ConsumerDrainRequest{0, cursor, kColdBatchSize}, stats);
    }
  });

  int64_t seq = 0;
  for (int w = 1; w <= kWindows; ++w) {
    int64_t t0 = NowNs();
    for (int64_t i = 0; i < kWindow; i += kColdBatchSize) {
      int n = static_cast<int>(std::min<int64_t>(kColdBatchSize, kWindow - i));
      ring->PublishFrameBatch(FrameBatchPublishSpec{
          seq, n, t0, payload_tpl.data(), kColdPayloadBytes});
      seq += n;
    }
    int64_t t1 = NowNs();
    if (w == 1 || w == 2 || w == 5 || w == 10) {
      double sec = static_cast<double>(t1 - t0) / 1e9;
      std::printf("  Window #%02d (%ld frames): %6.2f ms | %6.2f M/s\n", w,
                  static_cast<long>(kWindow), sec * 1000.0,
                  (static_cast<double>(kWindow) / 1e6) / sec);
    }
  }
  consumer.join();
}

void RunPacedLatency() {
  std::printf(
      "\n--- C++20 Coordinated-Omission-Corrected Paced Latency (1M @ 500K/s, "
      "1P->3C) ---\n");
  constexpr int kWarmup = 100000;
  constexpr int kSamples = 1000000;
  constexpr int kTotal = kWarmup + kSamples;
  constexpr int64_t kIntervalNs = 2000;
  constexpr int kConsumers = 3;

  auto ring =
      CppMagicMirrorRing::CreateAnonymous(4ULL * 1024ULL * 1024ULL, kConsumers);
  std::vector<uint8_t> payload_tpl(32, 0x5A);
  std::vector<int64_t> latencies;
  latencies.reserve(kSamples);

  std::vector<std::thread> consumers;
  for (int i = 0; i < kConsumers; ++i) {
    consumers.emplace_back([&, i] {
      TelemetrySinkStats st;
      int64_t cursor = 0;
      while (st.frames_consumed < static_cast<uint64_t>(kTotal)) {
        uint64_t before = st.frames_consumed;
        cursor = ring->DrainFrames(ConsumerDrainRequest{i, cursor, 1}, st);
        if (i == 0 && before >= static_cast<uint64_t>(kWarmup) &&
            st.frames_consumed > before) {
          int64_t lat = std::max<int64_t>(1, NowNs() - st.last_timestamp_ns);
          latencies.push_back(lat);
        }
      }
    });
  }

  static constexpr int32_t kPacedPayloadBytes = 32;
  int64_t scheduled = NowNs();
  for (int s = 0; s < kTotal; ++s) {
    scheduled += kIntervalNs;
    while (NowNs() < scheduled) {
      _mm_pause();
    }
    ring->PublishFrameBatch(FrameBatchPublishSpec{
        s, 1, scheduled, payload_tpl.data(), kPacedPayloadBytes});
  }
  for (auto& c : consumers) c.join();

  std::sort(latencies.begin(), latencies.end());
  auto pct = [&](double p) -> int64_t {
    size_t idx = static_cast<size_t>((p / 100.0) *
                                     static_cast<double>(latencies.size() - 1));
    return latencies[idx];
  };
  std::printf(
      "%-36s | p50=%5lld ns | p99=%6lld ns | p99.9=%7lld ns | p99.99=%8lld ns "
      "| Max=%9lld ns\n",
      "C++20 MagicMirror (1P->3C)", static_cast<long long>(pct(50.0)),
      static_cast<long long>(pct(99.0)), static_cast<long long>(pct(99.9)),
      static_cast<long long>(pct(99.99)),
      static_cast<long long>(latencies.back()));
}

}  // namespace hotpath::episode18

int main(int argc, char** argv) {
  int64_t events = 10000000;
  int batch = 64;
  std::string only = "all";
  for (int i = 1; i < argc; ++i) {
    std::string a(argv[i]);
    if (a.rfind("--events=", 0) == 0) events = std::stoll(a.substr(9));
    if (a.rfind("--batch=", 0) == 0) batch = std::stoi(a.substr(8));
    if (a.rfind("--only=", 0) == 0) only = a.substr(7);
  }

  std::printf(
      "=== Episode 18 C++20 Bare-Metal Parity Runner (events=%lld, batch=%d, "
      "only=%s) ===\n",
      static_cast<long long>(events), batch, only.c_str());
  if (only == "64") {
    hotpath::episode18::RunMagicMirrorPayload(events, 32, batch);
    return 0;
  }
  if (only == "512") {
    hotpath::episode18::RunMagicMirrorPayload(events, 480, batch);
    return 0;
  }
  if (only == "4096") {
    hotpath::episode18::RunMagicMirrorPayload(events, 4064, batch);
    return 0;
  }
  if (only == "naive") {
    hotpath::episode18::RunNaiveCppBaseline(events);
    hotpath::episode18::RunBatchedMutexCppBaseline(events, batch);
    return 0;
  }
  hotpath::episode18::RunColdStartCurve();
  std::printf(
      "\n--- C++20 1P->3C Broadcast Throughput & Mutex Baselines ---\n");
  hotpath::episode18::RunNaiveCppBaseline(std::min<int64_t>(events, 2000000));
  hotpath::episode18::RunBatchedMutexCppBaseline(
      std::min<int64_t>(events, 5000000), batch);
  hotpath::episode18::RunMagicMirrorPayload(events, 32, batch);
  hotpath::episode18::RunMagicMirrorPayload(std::min<int64_t>(events, 5000000),
                                            480, batch);
  hotpath::episode18::RunMagicMirrorPayload(std::min<int64_t>(events, 1250000),
                                            4064, batch);
  hotpath::episode18::RunMagicMirrorPayload(std::min<int64_t>(events, 1250000),
                                            8160, batch);
  hotpath::episode18::RunPacedLatency();
  return 0;
}
