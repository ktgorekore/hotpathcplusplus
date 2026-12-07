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

  public final int sinkId;
  public long eventsConsumed;
  public long checksum;
  public long alertCount;
  public long totalLatencyUs;
  public long totalPayloadBytes;
  public long lastTimestampNs;

  public TelemetrySinkState(int sinkId) {
    this.sinkId = sinkId;
  }

  /** Processes an immutable record (Stage V0 baseline). */
  public void accept(TelemetryEvent e) {
    eventsConsumed++;
    lastTimestampNs = e.timestampNs();
    checksum ^= e.checksum();
    if ((e.statusFlags() & (TelemetryEvent.FLAG_ERROR | TelemetryEvent.FLAG_SLOW_SPAN)) != 0) {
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
    if ((s.statusFlags & (TelemetryEvent.FLAG_ERROR | TelemetryEvent.FLAG_SLOW_SPAN)) != 0) {
      alertCount++;
    }
    totalLatencyUs += s.latencyUs;
    totalPayloadBytes += s.payloadBytes;
  }

  /** Processes pre-extracted fields from an off-heap {@code MemorySegment} (Stages V5–V6). */
  public void acceptOffHeap(long frameChecksum, int statusFlags, int latencyUs, int payloadBytes) {
    eventsConsumed++;
    checksum ^= frameChecksum;
    if ((statusFlags & (TelemetryEvent.FLAG_ERROR | TelemetryEvent.FLAG_SLOW_SPAN)) != 0) {
      alertCount++;
    }
    totalLatencyUs += latencyUs;
    totalPayloadBytes += payloadBytes;
  }

  /** Overload recording frame timestamp for zero-allocation paced latency histograms. */
  public void acceptOffHeap(
      long frameChecksum, long timestampNs, int statusFlags, int latencyUs, int payloadBytes) {
    lastTimestampNs = timestampNs;
    acceptOffHeap(frameChecksum, statusFlags, latencyUs, payloadBytes);
  }
}
