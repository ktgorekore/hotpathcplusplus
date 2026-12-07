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

  /**
   * Computes a deterministic 64-bit integrity checksum for a telemetry record.
   *
   * <p>Every consumer sink accumulates this checksum across all received events so we can verify
   * zero lost messages, zero torn reads, and prevent JIT dead-code elimination.
   */
  public static long checksumOf(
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
    long h = sequence * 0x9E3779B97F4A7C15L;
    h ^= timestampNs;
    h ^= Long.rotateLeft(traceIdHi, 13);
    h ^= Long.rotateRight(traceIdLo, 7);
    h ^= spanId;
    h ^= ((long) serviceId << 32) | (endpointId & 0xFFFFFFFFL);
    h ^= ((long) latencyUs << 32) | (statusFlags & 0xFFFFFFFFL);
    h ^= ((long) payloadBytes << 32) | (payloadTag & 0xFFFFFFFFL);
    return h;
  }

  /** Computes the deterministic checksum for this immutable record. */
  public long checksum() {
    return checksumOf(
        sequence,
        timestampNs,
        traceIdHi,
        traceIdLo,
        spanId,
        serviceId,
        endpointId,
        latencyUs,
        statusFlags,
        payloadBytes,
        payloadTag);
  }

  /** Creates a realistic synthetic observability span for sequence {@code seq}. */
  public static TelemetryEvent synthetic(long seq, long timestampNs) {
    int serviceId = (int) (seq & 63L);
    int endpointId = (int) ((seq >>> 6) & 255L);
    int latencyUs = 120 + (int) ((seq * 37L) & 4095L);
    int flags = ((seq & 127L) == 0) ? FLAG_ERROR : (latencyUs > 3500 ? FLAG_SLOW_SPAN : 0);
    int payloadBytes = 64;
    int payloadTag = (int) (seq ^ 0x5A5A5A5AL);
    long traceHi = 0x1000_0000_0000_0000L + seq;
    long traceLo = 0x2000_0000_0000_0000L ^ (seq * 0xBF58476D1CE4E5B9L);
    long spanId = 0x3000_0000_0000_0000L + (seq * 17L);
    return new TelemetryEvent(
        seq,
        timestampNs,
        traceHi,
        traceLo,
        spanId,
        serviceId,
        endpointId,
        latencyUs,
        flags,
        payloadBytes,
        payloadTag);
  }
}
