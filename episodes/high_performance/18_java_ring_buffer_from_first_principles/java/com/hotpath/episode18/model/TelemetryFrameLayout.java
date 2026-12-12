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

import com.hotpath.episode18.ring.TelemetrySinkState;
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
 * consumer ({@code common/java_ring_buffer/telemetry_wire_protocol.h}):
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

  /**
   * Reusable producer-local cursor specifying where and what to stamp into a fixed 64B off-heap
   * telemetry slot (zero per-event heap allocation).
   */
  public static final class FixedSlotWriteCursor {
    public long baseOffset;
    public long sequence;
    public long timestampNs;

    public FixedSlotWriteCursor set(long baseOffset, long sequence, long timestampNs) {
      this.baseOffset = baseOffset;
      this.sequence = sequence;
      this.timestampNs = timestampNs;
      return this;
    }
  }

  /** Writes a deterministic synthetic 64B telemetry record directly into an off-heap segment. */
  public static void writeSyntheticFixedSlot(MemorySegment seg, FixedSlotWriteCursor cursor) {
    long baseOffset = cursor.baseOffset;
    long seq = cursor.sequence;
    int lat = TelemetryEvent.syntheticLatencyUs(seq);
    seg.set(LONG_LE, baseOffset + OFF_SEQ, seq);
    seg.set(LONG_LE, baseOffset + OFF_TS, cursor.timestampNs);
    seg.set(LONG_LE, baseOffset + OFF_TRACE_HI, TelemetryEvent.syntheticTraceHi(seq));
    seg.set(LONG_LE, baseOffset + OFF_TRACE_LO, TelemetryEvent.syntheticTraceLo(seq));
    seg.set(LONG_LE, baseOffset + OFF_SPAN_ID, TelemetryEvent.syntheticSpanId(seq));
    seg.set(INT_LE, baseOffset + OFF_SERVICE_ID, TelemetryEvent.syntheticServiceId(seq));
    seg.set(INT_LE, baseOffset + OFF_ENDPOINT_ID, TelemetryEvent.syntheticEndpointId(seq));
    seg.set(INT_LE, baseOffset + OFF_LATENCY_US, lat);
    seg.set(INT_LE, baseOffset + OFF_STATUS_FLAGS, TelemetryEvent.syntheticStatusFlags(seq, lat));
    seg.set(INT_LE, baseOffset + OFF_PAYLOAD_BYTES, TelemetryEvent.SYNTHETIC_FIXED_PAYLOAD_BYTES);
    seg.set(INT_LE, baseOffset + OFF_PAYLOAD_TAG, TelemetryEvent.syntheticPayloadTag(seq));
  }

  /** Reads a 64B fixed off-heap record and computes the identical 64-bit checksum. */
  public static long checksumFixedSlot(MemorySegment seg, long baseOffset) {
    long seq = seg.get(LONG_LE, baseOffset + OFF_SEQ);
    long ts = seg.get(LONG_LE, baseOffset + OFF_TS);
    long th = seg.get(LONG_LE, baseOffset + OFF_TRACE_HI);
    long tl = seg.get(LONG_LE, baseOffset + OFF_TRACE_LO);
    long span = seg.get(LONG_LE, baseOffset + OFF_SPAN_ID);
    int svc = seg.get(INT_LE, baseOffset + OFF_SERVICE_ID);
    int ep = seg.get(INT_LE, baseOffset + OFF_ENDPOINT_ID);
    int latUs = seg.get(INT_LE, baseOffset + OFF_LATENCY_US);
    int flags = seg.get(INT_LE, baseOffset + OFF_STATUS_FLAGS);
    int payloadBytes = seg.get(INT_LE, baseOffset + OFF_PAYLOAD_BYTES);
    int ptag = seg.get(INT_LE, baseOffset + OFF_PAYLOAD_TAG);

    long h = seq * TelemetryEvent.GOLDEN_RATIO_64;
    h ^= ts;
    h ^= Long.rotateLeft(th, TelemetryEvent.TRACE_HI_ROTATE_LEFT);
    h ^= Long.rotateRight(tl, TelemetryEvent.TRACE_LO_ROTATE_RIGHT);
    h ^= span;
    h ^= ((long) svc << TelemetryEvent.WORD_32_SHIFT) | (ep & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) latUs << TelemetryEvent.WORD_32_SHIFT) | (flags & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) payloadBytes << TelemetryEvent.WORD_32_SHIFT)
            | (ptag & TelemetryEvent.UNSIGNED_INT_MASK);
    return h;
  }

  /**
   * Single-pass decode of a 64B fixed off-heap slot directly into {@code sink}'s reusable
   * observation cursor (zero redundant bounds checks, zero heap allocations).
   */
  public static void observeFixedSlot(MemorySegment seg, long baseOffset, TelemetrySinkState sink) {
    long seq = seg.get(LONG_LE, baseOffset + OFF_SEQ);
    long ts = seg.get(LONG_LE, baseOffset + OFF_TS);
    long th = seg.get(LONG_LE, baseOffset + OFF_TRACE_HI);
    long tl = seg.get(LONG_LE, baseOffset + OFF_TRACE_LO);
    long span = seg.get(LONG_LE, baseOffset + OFF_SPAN_ID);
    int svc = seg.get(INT_LE, baseOffset + OFF_SERVICE_ID);
    int ep = seg.get(INT_LE, baseOffset + OFF_ENDPOINT_ID);
    int latUs = seg.get(INT_LE, baseOffset + OFF_LATENCY_US);
    int flags = seg.get(INT_LE, baseOffset + OFF_STATUS_FLAGS);
    int payloadBytes = seg.get(INT_LE, baseOffset + OFF_PAYLOAD_BYTES);
    int ptag = seg.get(INT_LE, baseOffset + OFF_PAYLOAD_TAG);

    long h = seq * TelemetryEvent.GOLDEN_RATIO_64;
    h ^= ts;
    h ^= Long.rotateLeft(th, TelemetryEvent.TRACE_HI_ROTATE_LEFT);
    h ^= Long.rotateRight(tl, TelemetryEvent.TRACE_LO_ROTATE_RIGHT);
    h ^= span;
    h ^= ((long) svc << TelemetryEvent.WORD_32_SHIFT) | (ep & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) latUs << TelemetryEvent.WORD_32_SHIFT) | (flags & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) payloadBytes << TelemetryEvent.WORD_32_SHIFT)
            | (ptag & TelemetryEvent.UNSIGNED_INT_MASK);

    TelemetrySinkState.OffHeapObservation obs = sink.scratchObservation();
    obs.frameChecksum = h;
    obs.statusFlags = flags;
    obs.latencyUs = latUs;
    obs.payloadBytes = payloadBytes;
    obs.recordTimestamp = false;
    sink.acceptOffHeap(obs);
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
  public static final int FRAME_ALIGNMENT_BYTES = 8;
  public static final int FRAME_ALIGNMENT_MASK = FRAME_ALIGNMENT_BYTES - 1;
  public static final int MIN_SENTINEL_PAYLOAD_BYTES = 8;
  public static final long SENTINEL_FIRST_WORD_PREFIX = 0xA11CE000_00000000L;
  public static final long SENTINEL_LAST_WORD_PREFIX = 0xB0B00000_00000000L;
  public static final int SENTINEL_LAST_SEQ_ROTATE_LEFT = 23;
  public static final int FIRST_PAYLOAD_ROTATE_LEFT = 11;
  public static final int LAST_PAYLOAD_ROTATE_RIGHT = 19;

  public static final long FRAME_OFF_SEQ = 0L;
  public static final long FRAME_OFF_TS = 8L;
  public static final long FRAME_OFF_SERVICE_ID = 16L;
  public static final long FRAME_OFF_LATENCY_US = 20L;
  public static final long FRAME_OFF_PAYLOAD_LEN = 24L;
  public static final long FRAME_OFF_FLAGS_TAG = 28L;

  /** Value grouping for standalone variable-frame checksum verification. */
  public record VariableFrameFields(
      long sequence,
      long timestampNs,
      int serviceId,
      int latencyUs,
      int payloadLength,
      int flagsAndTag,
      long firstPayloadWord,
      long lastPayloadWord) {}

  /** Reusable zero-allocation producer cursor for stamping variable-length frames. */
  public static final class VariableFrameWriteCursor {
    public long sequence;
    public long timestampNs;
    public MemorySegment payloadTemplate;
    public int payloadLength;
  }

  /** Computes 8-byte-aligned total wire frame size in bytes. */
  public static int alignedFrameSize(int payloadLength) {
    return FRAME_HEADER_BYTES + ((payloadLength + FRAME_ALIGNMENT_MASK) & ~FRAME_ALIGNMENT_MASK);
  }

  /**
   * Computes a deterministic 64-bit checksum over header fields PLUS the first and last 8-byte
   * words of the payload. Matches C++20 {@code ComputeFrameChecksum} bit-for-bit.
   */
  public static long checksumVariableFrame(VariableFrameFields f) {
    long h = f.sequence() * TelemetryEvent.GOLDEN_RATIO_64;
    h ^= f.timestampNs();
    h ^=
        ((long) f.serviceId() << TelemetryEvent.WORD_32_SHIFT)
            | (f.latencyUs() & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) f.payloadLength() << TelemetryEvent.WORD_32_SHIFT)
            | (f.flagsAndTag() & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^= Long.rotateLeft(f.firstPayloadWord(), FIRST_PAYLOAD_ROTATE_LEFT);
    h ^= Long.rotateRight(f.lastPayloadWord(), LAST_PAYLOAD_ROTATE_RIGHT);
    return h;
  }

  /**
   * Writes one variable-length synthetic telemetry frame directly into mirrored native memory and
   * returns its 64-bit wire checksum (zero heap allocations, zero wrap-around branches).
   */
  public static long writeSyntheticVariableFrame(
      MemorySegment ringData, long offset, VariableFrameWriteCursor cursor) {
    long seq = cursor.sequence;
    long timestampNs = cursor.timestampNs;
    int payloadLength = cursor.payloadLength;
    int serviceId = TelemetryEvent.syntheticServiceId(seq);
    int latencyUs = TelemetryEvent.syntheticLatencyUs(seq);
    int flagsAndTag = TelemetryEvent.syntheticStatusFlags(seq, latencyUs);

    ringData.set(LONG_LE, offset + FRAME_OFF_SEQ, seq);
    ringData.set(LONG_LE, offset + FRAME_OFF_TS, timestampNs);
    ringData.set(INT_LE, offset + FRAME_OFF_SERVICE_ID, serviceId);
    ringData.set(INT_LE, offset + FRAME_OFF_LATENCY_US, latencyUs);
    ringData.set(INT_LE, offset + FRAME_OFF_PAYLOAD_LEN, payloadLength);
    ringData.set(INT_LE, offset + FRAME_OFF_FLAGS_TAG, flagsAndTag);

    long payloadOff = offset + FRAME_HEADER_BYTES;
    if (payloadLength > 0) {
      MemorySegment.copy(cursor.payloadTemplate, 0L, ringData, payloadOff, payloadLength);
    }

    long firstWord = 0L;
    long lastWord = 0L;
    if (payloadLength >= MIN_SENTINEL_PAYLOAD_BYTES) {
      firstWord = SENTINEL_FIRST_WORD_PREFIX ^ (seq * TelemetryEvent.GOLDEN_RATIO_64);
      lastWord = SENTINEL_LAST_WORD_PREFIX ^ Long.rotateLeft(seq, SENTINEL_LAST_SEQ_ROTATE_LEFT);
      ringData.set(LONG_LE, payloadOff, firstWord);
      ringData.set(
          LONG_LE_UNALIGNED, payloadOff + (payloadLength - MIN_SENTINEL_PAYLOAD_BYTES), lastWord);
    }

    long h = seq * TelemetryEvent.GOLDEN_RATIO_64;
    h ^= timestampNs;
    h ^=
        ((long) serviceId << TelemetryEvent.WORD_32_SHIFT)
            | (latencyUs & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) payloadLength << TelemetryEvent.WORD_32_SHIFT)
            | (flagsAndTag & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^= Long.rotateLeft(firstWord, FIRST_PAYLOAD_ROTATE_LEFT);
    h ^= Long.rotateRight(lastWord, LAST_PAYLOAD_ROTATE_RIGHT);
    return h;
  }

  /**
   * Zero-copy decode of one variable-length frame from mirrored native memory into {@code sink},
   * returning the 8-byte-aligned wire frame size in bytes.
   */
  public static int observeVariableFrame(
      MemorySegment ringData, long offset, TelemetrySinkState sink) {
    long seq = ringData.get(LONG_LE, offset + FRAME_OFF_SEQ);
    long ts = ringData.get(LONG_LE, offset + FRAME_OFF_TS);
    int serviceId = ringData.get(INT_LE, offset + FRAME_OFF_SERVICE_ID);
    int latencyUs = ringData.get(INT_LE, offset + FRAME_OFF_LATENCY_US);
    int payloadLen = ringData.get(INT_LE, offset + FRAME_OFF_PAYLOAD_LEN);
    int flagsAndTag = ringData.get(INT_LE, offset + FRAME_OFF_FLAGS_TAG);

    long firstWord = 0L;
    long lastWord = 0L;
    if (payloadLen >= MIN_SENTINEL_PAYLOAD_BYTES) {
      long payloadOff = offset + FRAME_HEADER_BYTES;
      firstWord = ringData.get(LONG_LE, payloadOff);
      lastWord =
          ringData.get(LONG_LE_UNALIGNED, payloadOff + (payloadLen - MIN_SENTINEL_PAYLOAD_BYTES));
    }

    long h = seq * TelemetryEvent.GOLDEN_RATIO_64;
    h ^= ts;
    h ^=
        ((long) serviceId << TelemetryEvent.WORD_32_SHIFT)
            | (latencyUs & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) payloadLen << TelemetryEvent.WORD_32_SHIFT)
            | (flagsAndTag & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^= Long.rotateLeft(firstWord, FIRST_PAYLOAD_ROTATE_LEFT);
    h ^= Long.rotateRight(lastWord, LAST_PAYLOAD_ROTATE_RIGHT);

    TelemetrySinkState.OffHeapObservation obs = sink.scratchObservation();
    obs.frameChecksum = h;
    obs.timestampNs = ts;
    obs.statusFlags = flagsAndTag;
    obs.latencyUs = latencyUs;
    obs.payloadBytes = payloadLen;
    obs.recordTimestamp = true;
    sink.acceptOffHeap(obs);
    return alignedFrameSize(payloadLen);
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
