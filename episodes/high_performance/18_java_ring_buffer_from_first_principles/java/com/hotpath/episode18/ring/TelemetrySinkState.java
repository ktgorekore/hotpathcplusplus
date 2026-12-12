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

package com.hotpath.episode18.ring;

import com.hotpath.episode18.model.TelemetryEvent;
import com.hotpath.episode18.model.TelemetrySlot;

/**
 * Shared telemetry sink consumer logic executed identically across all benchmark stages.
 *
 * <p>Simulates the real lightweight work of our three observability sinks:
 *
 * <ul>
 *   <li>Sink 0 ({@code AlertEngine}): counts error/slow spans and mixes checksum.
 *   <li>Sink 1 ({@code MetricsRollup}): accumulates total latency and mixes checksum.
 *   <li>Sink 2 ({@code BatchArchiver}): accumulates payload bytes and mixes checksum.
 * </ul>
 *
 * <p>All sinks compute the exact same deterministic 64-bit checksum so our harness proves zero lost
 * or corrupted events across every stage and language.
 */
public final class TelemetrySinkState {

  private static final int ALERT_FLAGS_MASK =
      TelemetryEvent.FLAG_ERROR | TelemetryEvent.FLAG_SLOW_SPAN;

  /**
   * Reusable zero-allocation flyweight cursor carrying pre-decoded off-heap frame observations into
   * {@link #acceptOffHeap(OffHeapObservation)} without per-event heap allocation.
   */
  public static final class OffHeapObservation {
    public long frameChecksum;
    public long timestampNs;
    public int statusFlags;
    public int latencyUs;
    public int payloadBytes;
    public boolean recordTimestamp;
  }

  public final int sinkId;
  public long eventsConsumed;
  public long checksum;
  public long alertCount;
  public long totalLatencyUs;
  public long totalPayloadBytes;
  public long lastTimestampNs;

  private final OffHeapObservation scratchObservation = new OffHeapObservation();

  public TelemetrySinkState(int sinkId) {
    this.sinkId = sinkId;
  }

  /** Returns this consumer thread's reusable zero-allocation observation cursor. */
  public OffHeapObservation scratchObservation() {
    return scratchObservation;
  }

  /** Processes an immutable record (Stage V0 baseline). */
  public void accept(TelemetryEvent e) {
    eventsConsumed++;
    lastTimestampNs = e.timestampNs();
    checksum ^= e.checksum();
    if ((e.statusFlags() & ALERT_FLAGS_MASK) != 0) {
      alertCount++;
    }
    totalLatencyUs += e.latencyUs();
    totalPayloadBytes += e.payloadBytes();
  }

  /** Processes a pre-allocated mutable slot (Stages V1–V4 &amp; Disruptor). */
  public void accept(TelemetrySlot s) {
    eventsConsumed++;
    lastTimestampNs = s.timestampNs;
    checksum ^= s.checksum();
    if ((s.statusFlags & ALERT_FLAGS_MASK) != 0) {
      alertCount++;
    }
    totalLatencyUs += s.latencyUs;
    totalPayloadBytes += s.payloadBytes;
  }

  /** Processes an off-heap frame observation decoded from a {@code MemorySegment} or buffer. */
  public void acceptOffHeap(OffHeapObservation obs) {
    if (obs.recordTimestamp) {
      lastTimestampNs = obs.timestampNs;
    }
    eventsConsumed++;
    checksum ^= obs.frameChecksum;
    if ((obs.statusFlags & ALERT_FLAGS_MASK) != 0) {
      alertCount++;
    }
    totalLatencyUs += obs.latencyUs;
    totalPayloadBytes += obs.payloadBytes;
  }
}
