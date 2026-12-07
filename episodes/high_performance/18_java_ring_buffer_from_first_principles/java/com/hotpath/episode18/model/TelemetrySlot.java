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
 * Mutable, pre-allocated 64-byte logical telemetry slot reused in-place across ring laps.
 *
 * <p>Eliminates per-event heap allocation (0 B/op steady-state GC pressure) for stages V1–V4 and
 * our LMAX Disruptor reference adapter.
 *
 * <p>Trade-off: On the HotSpot JVM (prior to Project Valhalla JEP 401 value arrays), a {@code
 * TelemetrySlot[]} array stores 4-byte Compressed OOP references pointing out to separate heap
 * objects—each carrying an object header (12–16B default, or 8B with Java 25 Compact Object Headers
 * JEP 519). Stage V5 removes this pointer indirection via off-heap {@code MemorySegment}.
 */
public final class TelemetrySlot {

  public long sequence;
  public long timestampNs;
  public long traceIdHi;
  public long traceIdLo;
  public long spanId;
  public int serviceId;
  public int endpointId;
  public int latencyUs;
  public int statusFlags;
  public int payloadBytes;
  public int payloadTag;

  /** Populates this pre-allocated slot in place with deterministic synthetic telemetry fields. */
  public void populateSynthetic(long seq, long tsNs) {
    int svc = (int) (seq & 63L);
    int ep = (int) ((seq >>> 6) & 255L);
    int lat = 120 + (int) ((seq * 37L) & 4095L);
    int flags =
        ((seq & 127L) == 0)
            ? TelemetryEvent.FLAG_ERROR
            : (lat > 3500 ? TelemetryEvent.FLAG_SLOW_SPAN : 0);
    this.sequence = seq;
    this.timestampNs = tsNs;
    this.traceIdHi = 0x1000_0000_0000_0000L + seq;
    this.traceIdLo = 0x2000_0000_0000_0000L ^ (seq * 0xBF58476D1CE4E5B9L);
    this.spanId = 0x3000_0000_0000_0000L + (seq * 17L);
    this.serviceId = svc;
    this.endpointId = ep;
    this.latencyUs = lat;
    this.statusFlags = flags;
    this.payloadBytes = 64;
    this.payloadTag = (int) (seq ^ 0x5A5A5A5AL);
  }

  /** Copies fields from an immutable {@link TelemetryEvent} into this pre-allocated slot. */
  public void copyFrom(TelemetryEvent e) {
    this.sequence = e.sequence();
    this.timestampNs = e.timestampNs();
    this.traceIdHi = e.traceIdHi();
    this.traceIdLo = e.traceIdLo();
    this.spanId = e.spanId();
    this.serviceId = e.serviceId();
    this.endpointId = e.endpointId();
    this.latencyUs = e.latencyUs();
    this.statusFlags = e.statusFlags();
    this.payloadBytes = e.payloadBytes();
    this.payloadTag = e.payloadTag();
  }

  /** Computes the deterministic 64-bit checksum matching {@link TelemetryEvent#checksum()}. */
  public long checksum() {
    return TelemetryEvent.checksumOf(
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
}
