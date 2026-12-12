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

package com.hotpath.episode18.model;

/**
 * Immutable 64-byte logical distributed telemetry event (span/log record).
 *
 * <p>Used in our idiomatic Java baseline (V0 {@code ArrayBlockingQueue} fan-out) to model what
 * teams write first: clean, immutable value records allocated per incoming telemetry span.
 *
 * <p>Domain: {@code TelemetryIngestService} (non-financial distributed observability pipeline
 * feeding Live Alerting, Streaming Metrics Rollup, and Batch Storage Archiver sinks).
 */
public record TelemetryEvent(
    long sequence,
    long timestampNs,
    long traceIdHi,
    long traceIdLo,
    long spanId,
    int serviceId,
    int endpointId,
    int latencyUs,
    int statusFlags,
    int payloadBytes,
    int payloadTag) {

  /** Flag bit indicating an HTTP 5xx / SLO error span inspected by the Alerting sink. */
  public static final int FLAG_ERROR = 1;

  /** Flag bit indicating high-latency tail anomaly inspected by the Alerting sink. */
  public static final int FLAG_SLOW_SPAN = 1 << 1;

  /** 64-bit Fibonacci mixing constant shared across Java 25 and C++20 checksum verifiers. */
  public static final long GOLDEN_RATIO_64 = 0x9E3779B97F4A7C15L;

  public static final int TRACE_HI_ROTATE_LEFT = 13;
  public static final int TRACE_LO_ROTATE_RIGHT = 7;
  public static final int WORD_32_SHIFT = 32;
  public static final long UNSIGNED_INT_MASK = 0xFFFF_FFFFL;

  // Named synthetic workload derivation constants (shared across heap, off-heap, and IPC stages)
  public static final long SYNTHETIC_SERVICE_MASK = 63L;
  public static final int SYNTHETIC_ENDPOINT_SHIFT = 6;
  public static final long SYNTHETIC_ENDPOINT_MASK = 255L;
  public static final int SYNTHETIC_BASE_LATENCY_US = 120;
  public static final long SYNTHETIC_LATENCY_STRIDE = 37L;
  public static final long SYNTHETIC_LATENCY_MASK = 4095L;
  public static final long SYNTHETIC_ERROR_PERIOD_MASK = 127L;
  public static final int SYNTHETIC_SLOW_SPAN_THRESHOLD_US = 3500;
  public static final int SYNTHETIC_FIXED_PAYLOAD_BYTES = 64;
  public static final long SYNTHETIC_PAYLOAD_TAG_XOR = 0x5A5A5A5AL;
  public static final long SYNTHETIC_TRACE_HI_BASE = 0x1000_0000_0000_0000L;
  public static final long SYNTHETIC_TRACE_LO_BASE = 0x2000_0000_0000_0000L;
  public static final long SYNTHETIC_TRACE_LO_MIX = 0xBF58476D1CE4E5B9L;
  public static final long SYNTHETIC_SPAN_ID_BASE = 0x3000_0000_0000_0000L;
  public static final long SYNTHETIC_SPAN_ID_STRIDE = 17L;

  public static int syntheticServiceId(long seq) {
    return (int) (seq & SYNTHETIC_SERVICE_MASK);
  }

  public static int syntheticEndpointId(long seq) {
    return (int) ((seq >>> SYNTHETIC_ENDPOINT_SHIFT) & SYNTHETIC_ENDPOINT_MASK);
  }

  public static int syntheticLatencyUs(long seq) {
    return SYNTHETIC_BASE_LATENCY_US
        + (int) ((seq * SYNTHETIC_LATENCY_STRIDE) & SYNTHETIC_LATENCY_MASK);
  }

  public static int syntheticStatusFlags(long seq, int latencyUs) {
    if ((seq & SYNTHETIC_ERROR_PERIOD_MASK) == 0L) {
      return FLAG_ERROR;
    }
    return latencyUs > SYNTHETIC_SLOW_SPAN_THRESHOLD_US ? FLAG_SLOW_SPAN : 0;
  }

  public static long syntheticTraceHi(long seq) {
    return SYNTHETIC_TRACE_HI_BASE + seq;
  }

  public static long syntheticTraceLo(long seq) {
    return SYNTHETIC_TRACE_LO_BASE ^ (seq * SYNTHETIC_TRACE_LO_MIX);
  }

  public static long syntheticSpanId(long seq) {
    return SYNTHETIC_SPAN_ID_BASE + (seq * SYNTHETIC_SPAN_ID_STRIDE);
  }

  public static int syntheticPayloadTag(long seq) {
    return (int) (seq ^ SYNTHETIC_PAYLOAD_TAG_XOR);
  }

  /**
   * Computes a deterministic 64-bit integrity checksum for an immutable {@link TelemetryEvent}.
   *
   * <p>Every consumer sink accumulates this checksum across all received events so we can verify
   * zero lost messages, zero torn reads, and prevent JIT dead-code elimination.
   */
  public static long checksumOf(TelemetryEvent event) {
    return event.checksum();
  }

  /** Computes the deterministic checksum for this immutable record. */
  public long checksum() {
    long h = sequence * GOLDEN_RATIO_64;
    h ^= timestampNs;
    h ^= Long.rotateLeft(traceIdHi, TRACE_HI_ROTATE_LEFT);
    h ^= Long.rotateRight(traceIdLo, TRACE_LO_ROTATE_RIGHT);
    h ^= spanId;
    h ^= ((long) serviceId << WORD_32_SHIFT) | (endpointId & UNSIGNED_INT_MASK);
    h ^= ((long) latencyUs << WORD_32_SHIFT) | (statusFlags & UNSIGNED_INT_MASK);
    h ^= ((long) payloadBytes << WORD_32_SHIFT) | (payloadTag & UNSIGNED_INT_MASK);
    return h;
  }

  /** Creates a realistic synthetic observability span for sequence {@code seq}. */
  public static TelemetryEvent synthetic(long seq, long timestampNs) {
    int svc = syntheticServiceId(seq);
    int ep = syntheticEndpointId(seq);
    int lat = syntheticLatencyUs(seq);
    int flags = syntheticStatusFlags(seq, lat);
    return new TelemetryEvent(
        seq,
        timestampNs,
        syntheticTraceHi(seq),
        syntheticTraceLo(seq),
        syntheticSpanId(seq),
        svc,
        ep,
        lat,
        flags,
        SYNTHETIC_FIXED_PAYLOAD_BYTES,
        syntheticPayloadTag(seq));
  }
}
