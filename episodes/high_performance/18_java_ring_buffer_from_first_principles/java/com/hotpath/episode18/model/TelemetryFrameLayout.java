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

import java.lang.foreign.MemoryLayout;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.StructLayout;
import java.lang.foreign.ValueLayout;
import java.lang.invoke.VarHandle;
import java.nio.ByteOrder;

/**
 * Shared binary wire layouts for Java 25 FFM ({@code java.lang.foreign}, JEP 454) and C++20 IPC.
 *
 * <p>Defines three exact native byte layouts shared bit-for-bit with our C++20 parity &amp; IPC
 * consumer ({@code cpp/telemetry_wire_protocol.h}):
 *
 * <ol>
 *   <li>{@link #FIXED_SLOT_LAYOUT}: 64-byte flat telemetry slot for Stage V5 off-heap ring.
 *   <li>{@link #FRAME_HEADER_LAYOUT}: 32-byte header + 8-byte-aligned variable payload for Stage V6
 *       MMU Magic-Mirror ring and cross-process Java 25 &lt;-&gt; C++20 IPC.
 *   <li>{@link #HEADER_SIZE_BYTES}: 4,096-byte page-aligned shared control header with 128-byte
 *       cache-line-isolated producer/commit/consumer cursors.
 * </ol>
 */
public final class TelemetryFrameLayout {

  private TelemetryFrameLayout() {}

  // ---------------------------------------------------------------------------
  // Native Little-Endian Value Layouts (Aligned for x86-64 / AArch64)
  // ---------------------------------------------------------------------------

  public static final ValueLayout.OfLong LONG_LE =
      ValueLayout.JAVA_LONG.withOrder(ByteOrder.LITTLE_ENDIAN);
  public static final ValueLayout.OfLong LONG_LE_UNALIGNED =
      ValueLayout.JAVA_LONG_UNALIGNED.withOrder(ByteOrder.LITTLE_ENDIAN);
  public static final ValueLayout.OfInt INT_LE =
      ValueLayout.JAVA_INT.withOrder(ByteOrder.LITTLE_ENDIAN);

  /** Direct byte-offset VarHandles for MemorySegment atomic operations (0 Unsafe!). */
  public static final VarHandle VH_LONG = LONG_LE.varHandle();

  public static final VarHandle VH_INT = INT_LE.varHandle();

  // ---------------------------------------------------------------------------
  // 1. Fixed 64-Byte Telemetry Record Layout (Stage V5 Off-Heap Ring)
  // ---------------------------------------------------------------------------

  public static final StructLayout FIXED_SLOT_LAYOUT =
      MemoryLayout.structLayout(
          LONG_LE.withName("sequence"), // 0
          LONG_LE.withName("timestampNs"), // 8
          LONG_LE.withName("traceIdHi"), // 16
          LONG_LE.withName("traceIdLo"), // 24
          LONG_LE.withName("spanId"), // 32
          INT_LE.withName("serviceId"), // 40
          INT_LE.withName("endpointId"), // 44
          INT_LE.withName("latencyUs"), // 48
          INT_LE.withName("statusFlags"), // 52
          INT_LE.withName("payloadBytes"), // 56
          INT_LE.withName("payloadTag")); // 60 -> total 64 bytes (1 cache line)

  public static final long FIXED_SLOT_BYTES = FIXED_SLOT_LAYOUT.byteSize();

  public static final long OFF_SEQ = 0L;
  public static final long OFF_TS = 8L;
  public static final long OFF_TRACE_HI = 16L;
  public static final long OFF_TRACE_LO = 24L;
  public static final long OFF_SPAN_ID = 32L;
  public static final long OFF_SERVICE_ID = 40L;
  public static final long OFF_ENDPOINT_ID = 44L;
  public static final long OFF_LATENCY_US = 48L;
  public static final long OFF_STATUS_FLAGS = 52L;
  public static final long OFF_PAYLOAD_BYTES = 56L;
  public static final long OFF_PAYLOAD_TAG = 60L;

  /** Writes a deterministic synthetic 64B telemetry record directly into an off-heap segment. */
  public static void writeSyntheticFixedSlot(
      MemorySegment seg, long baseOffset, long seq, long tsNs) {
    int svc = (int) (seq & 63L);
    int ep = (int) ((seq >>> 6) & 255L);
    int lat = 120 + (int) ((seq * 37L) & 4095L);
    int flags =
        ((seq & 127L) == 0)
            ? TelemetryEvent.FLAG_ERROR
            : (lat > 3500 ? TelemetryEvent.FLAG_SLOW_SPAN : 0);
    seg.set(LONG_LE, baseOffset + OFF_SEQ, seq);
    seg.set(LONG_LE, baseOffset + OFF_TS, tsNs);
    seg.set(LONG_LE, baseOffset + OFF_TRACE_HI, 0x1000_0000_0000_0000L + seq);
    seg.set(
        LONG_LE, baseOffset + OFF_TRACE_LO, 0x2000_0000_0000_0000L ^ (seq * 0xBF58476D1CE4E5B9L));
    seg.set(LONG_LE, baseOffset + OFF_SPAN_ID, 0x3000_0000_0000_0000L + (seq * 17L));
    seg.set(INT_LE, baseOffset + OFF_SERVICE_ID, svc);
    seg.set(INT_LE, baseOffset + OFF_ENDPOINT_ID, ep);
    seg.set(INT_LE, baseOffset + OFF_LATENCY_US, lat);
    seg.set(INT_LE, baseOffset + OFF_STATUS_FLAGS, flags);
    seg.set(INT_LE, baseOffset + OFF_PAYLOAD_BYTES, 64);
    seg.set(INT_LE, baseOffset + OFF_PAYLOAD_TAG, (int) (seq ^ 0x5A5A5A5AL));
  }

  /** Reads a 64B fixed off-heap record and computes the identical 64-bit checksum. */
  public static long checksumFixedSlot(MemorySegment seg, long baseOffset) {
    return TelemetryEvent.checksumOf(
        seg.get(LONG_LE, baseOffset + OFF_SEQ),
        seg.get(LONG_LE, baseOffset + OFF_TS),
        seg.get(LONG_LE, baseOffset + OFF_TRACE_HI),
        seg.get(LONG_LE, baseOffset + OFF_TRACE_LO),
        seg.get(LONG_LE, baseOffset + OFF_SPAN_ID),
        seg.get(INT_LE, baseOffset + OFF_SERVICE_ID),
        seg.get(INT_LE, baseOffset + OFF_ENDPOINT_ID),
        seg.get(INT_LE, baseOffset + OFF_LATENCY_US),
        seg.get(INT_LE, baseOffset + OFF_STATUS_FLAGS),
        seg.get(INT_LE, baseOffset + OFF_PAYLOAD_BYTES),
        seg.get(INT_LE, baseOffset + OFF_PAYLOAD_TAG));
  }

  // ---------------------------------------------------------------------------
  // 2. Variable-Length Telemetry Frame Wire Format (Stage V6 & C++20 IPC)
  // ---------------------------------------------------------------------------

  public static final StructLayout FRAME_HEADER_LAYOUT =
      MemoryLayout.structLayout(
          LONG_LE.withName("sequence"), // 0
          LONG_LE.withName("timestampNs"), // 8
          INT_LE.withName("serviceId"), // 16
          INT_LE.withName("latencyUs"), // 20
          INT_LE.withName("payloadLength"), // 24
          INT_LE.withName("flagsAndTag")); // 28 -> total 32 bytes

  public static final int FRAME_HEADER_BYTES = 32;
  public static final long FRAME_OFF_SEQ = 0L;
  public static final long FRAME_OFF_TS = 8L;
  public static final long FRAME_OFF_SERVICE_ID = 16L;
  public static final long FRAME_OFF_LATENCY_US = 20L;
  public static final long FRAME_OFF_PAYLOAD_LEN = 24L;
  public static final long FRAME_OFF_FLAGS_TAG = 28L;

  /** Computes 8-byte-aligned total wire frame size in bytes. */
  public static int alignedFrameSize(int payloadLength) {
    return FRAME_HEADER_BYTES + ((payloadLength + 7) & ~7);
  }

  /**
   * Computes a deterministic 64-bit checksum over header fields PLUS the first and last 8-byte
   * words of the payload. Matches C++20 {@code ComputeFrameChecksum} bit-for-bit.
   */
  public static long checksumVariableFrame(
      long sequence,
      long timestampNs,
      int serviceId,
      int latencyUs,
      int payloadLength,
      int flagsAndTag,
      long firstPayloadWord,
      long lastPayloadWord) {
    long h = sequence * 0x9E3779B97F4A7C15L;
    h ^= timestampNs;
    h ^= ((long) serviceId << 32) | (latencyUs & 0xFFFFFFFFL);
    h ^= ((long) payloadLength << 32) | (flagsAndTag & 0xFFFFFFFFL);
    h ^= Long.rotateLeft(firstPayloadWord, 11);
    h ^= Long.rotateRight(lastPayloadWord, 19);
    return h;
  }

  // ---------------------------------------------------------------------------
  // 3. Shared 4,096-Byte Control Header Layout (128B Cache-Line Moat Per Cursor)
  // ---------------------------------------------------------------------------

  public static final long RING_MAGIC = 0x48505452494E4731L; // "HPTRING1"
  public static final int PROTOCOL_VERSION = 1;
  public static final int MAX_CONSUMERS = 16;
  public static final long HEADER_SIZE_BYTES = 4096L;

  public static final long HDR_MAGIC = 0L;
  public static final long HDR_VERSION = 8L;
  public static final long HDR_DATA_CAPACITY = 16L;
  public static final long HDR_MAX_CONSUMERS = 24L;

  // Isolated 128-byte blocks (defeating 64B line sharing + 128B adjacent-line prefetcher)
  public static final long HDR_PRODUCER_CURSOR = 128L;
  public static final long HDR_COMMIT_CURSOR = 256L;
  public static final long HDR_SHUTDOWN_FLAG = 384L;
  public static final long HDR_PRODUCED_FRAMES = 392L;
  public static final long HDR_PRODUCER_CHECKSUM = 400L;

  public static final long HDR_CONSUMERS_BASE = 512L;
  public static final long CONSUMER_SLOT_STRIDE = 128L;
  public static final long CONSUMER_OFF_ACTIVE = 0L;
  public static final long CONSUMER_OFF_ID = 4L;
  public static final long CONSUMER_OFF_CURSOR = 8L;
  public static final long CONSUMER_OFF_FRAMES = 16L;
  public static final long CONSUMER_OFF_CHECKSUM = 24L;
  public static final long CONSUMER_OFF_HEARTBEAT = 32L;

  /** Byte offset of consumer slot {@code slotId} inside the 4 KiB control header. */
  public static long consumerSlotOffset(int slotId) {
    return HDR_CONSUMERS_BASE + (slotId * CONSUMER_SLOT_STRIDE);
  }
}
