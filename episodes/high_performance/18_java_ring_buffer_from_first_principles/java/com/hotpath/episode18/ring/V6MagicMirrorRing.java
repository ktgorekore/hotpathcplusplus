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

import static com.hotpath.episode18.model.TelemetryFrameLayout.CONSUMER_OFF_ACTIVE;
import static com.hotpath.episode18.model.TelemetryFrameLayout.CONSUMER_OFF_CHECKSUM;
import static com.hotpath.episode18.model.TelemetryFrameLayout.CONSUMER_OFF_CURSOR;
import static com.hotpath.episode18.model.TelemetryFrameLayout.CONSUMER_OFF_FRAMES;
import static com.hotpath.episode18.model.TelemetryFrameLayout.CONSUMER_OFF_ID;
import static com.hotpath.episode18.model.TelemetryFrameLayout.FRAME_HEADER_BYTES;
import static com.hotpath.episode18.model.TelemetryFrameLayout.FRAME_OFF_FLAGS_TAG;
import static com.hotpath.episode18.model.TelemetryFrameLayout.FRAME_OFF_LATENCY_US;
import static com.hotpath.episode18.model.TelemetryFrameLayout.FRAME_OFF_PAYLOAD_LEN;
import static com.hotpath.episode18.model.TelemetryFrameLayout.FRAME_OFF_SEQ;
import static com.hotpath.episode18.model.TelemetryFrameLayout.FRAME_OFF_SERVICE_ID;
import static com.hotpath.episode18.model.TelemetryFrameLayout.FRAME_OFF_TS;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_COMMIT_CURSOR;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_DATA_CAPACITY;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_MAGIC;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_MAX_CONSUMERS;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_PRODUCED_FRAMES;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_PRODUCER_CHECKSUM;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_PRODUCER_CURSOR;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_SHUTDOWN_FLAG;
import static com.hotpath.episode18.model.TelemetryFrameLayout.HDR_VERSION;
import static com.hotpath.episode18.model.TelemetryFrameLayout.INT_LE;
import static com.hotpath.episode18.model.TelemetryFrameLayout.LONG_LE;
import static com.hotpath.episode18.model.TelemetryFrameLayout.LONG_LE_UNALIGNED;
import static com.hotpath.episode18.model.TelemetryFrameLayout.MAX_CONSUMERS;
import static com.hotpath.episode18.model.TelemetryFrameLayout.PROTOCOL_VERSION;
import static com.hotpath.episode18.model.TelemetryFrameLayout.RING_MAGIC;
import static com.hotpath.episode18.model.TelemetryFrameLayout.VH_INT;
import static com.hotpath.episode18.model.TelemetryFrameLayout.VH_LONG;
import static com.hotpath.episode18.model.TelemetryFrameLayout.alignedFrameSize;
import static com.hotpath.episode18.model.TelemetryFrameLayout.checksumVariableFrame;
import static com.hotpath.episode18.model.TelemetryFrameLayout.consumerSlotOffset;

import com.hotpath.episode18.model.TelemetryEvent;
import com.hotpath.episode18.nativeinterop.LinuxMagicMirror;
import com.hotpath.episode18.ring.V5OffHeapSegmentRing.ArenaMode;
import com.hotpath.episode18.wait.WaitStrategy;
import java.lang.foreign.MemorySegment;

/**
 * Stage V6 (The Climax): Pure Java 25 Variable-Length Magic-Mirror Broadcast Ring Buffer.
 *
 * <p>Direct Java 25 FFM counterpart to Episode 03's C++20 {@code BroadcastRingBuffer}:
 *
 * <ul>
 *   <li>Handles variable-length telemetry frames ({@code 64B}, {@code 512B}, {@code 4,096B}, {@code
 *       8,192B}) as contiguous, zero-copy slices—EVEN when a frame straddles the end of the ring!
 *   <li>Uses the exact 4 KiB shared control header and 32B {@code FrameHeader} wire protocol shared
 *       with {@code cpp/telemetry_wire_protocol.h}, enabling LIVE cross-process Java 25 &lt;-&gt;
 *       C++20 zero-copy IPC!
 *   <li>All synchronization uses standard Java {@code VarHandle} {@code getAcquire}/{@code
 *       setRelease} on the off-heap {@code headerSegment}—ZERO locks, ZERO JNI, ZERO {@code
 *       Unsafe}, ZERO steady-state GC allocations.
 * </ul>
 */
public final class V6MagicMirrorRing implements AutoCloseable {

  private final LinuxMagicMirror mirror;
  private final MemorySegment header;
  private final MemorySegment data;
  private final long capacity;
  private final long dataMask;
  private final WaitStrategy waitStrategy;

  // Producer-local state (never touched by consumers -> zero false sharing!)
  private long localProducerByteCursor = 0L;
  private long cachedMinConsumerByteCursor = 0L;
  private int numActiveConsumers;

  private V6MagicMirrorRing(
      LinuxMagicMirror mirror,
      int initialConsumers,
      WaitStrategy waitStrategy,
      boolean initializeHeader) {
    this.mirror = mirror;
    this.header = mirror.headerSegment();
    this.data = mirror.mirroredDataSegment();
    this.capacity = mirror.dataCapacity();
    this.dataMask = capacity - 1L;
    this.waitStrategy = waitStrategy;
    this.numActiveConsumers = initialConsumers;

    if (initializeHeader) {
      header.set(LONG_LE, HDR_DATA_CAPACITY, capacity);
      header.set(INT_LE, HDR_VERSION, PROTOCOL_VERSION);
      header.set(INT_LE, HDR_MAX_CONSUMERS, MAX_CONSUMERS);
      VH_LONG.setRelease(header, HDR_PRODUCER_CURSOR, 0L);
      VH_LONG.setRelease(header, HDR_COMMIT_CURSOR, 0L);
      VH_INT.setRelease(header, HDR_SHUTDOWN_FLAG, 0);
      VH_LONG.setRelease(header, HDR_PRODUCED_FRAMES, 0L);
      VH_LONG.setRelease(header, HDR_PRODUCER_CHECKSUM, 0L);

      for (int i = 0; i < initialConsumers; i++) {
        long slotOff = consumerSlotOffset(i);
        header.set(INT_LE, slotOff + CONSUMER_OFF_ID, i);
        VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CURSOR, 0L);
        VH_INT.setRelease(header, slotOff + CONSUMER_OFF_ACTIVE, 1);
      }
      // Publish RING_MAGIC last with release semantics so IPC attachers see initialized metadata.
      VH_LONG.setRelease(header, HDR_MAGIC, RING_MAGIC);
    }
  }

  /** Creates an in-process Magic-Mirror broadcast ring backed by Linux {@code memfd_create}. */
  public static V6MagicMirrorRing createAnonymous(
      long dataCapacity, int numConsumers, WaitStrategy waitStrategy, ArenaMode arenaMode) {
    LinuxMagicMirror mirror = LinuxMagicMirror.createAnonymous(dataCapacity, arenaMode);
    return new V6MagicMirrorRing(mirror, numConsumers, waitStrategy, true);
  }

  /** Creates a cross-process POSIX shared-memory Magic-Mirror ring for Java &lt;-&gt; C++ IPC. */
  public static V6MagicMirrorRing createSharedIpc(
      String shmBaseName,
      long dataCapacity,
      int numConsumers,
      WaitStrategy waitStrategy,
      ArenaMode arenaMode) {
    LinuxMagicMirror mirror =
        LinuxMagicMirror.createSharedIpc(shmBaseName, dataCapacity, arenaMode);
    return new V6MagicMirrorRing(mirror, numConsumers, waitStrategy, true);
  }

  /** Attaches a telemetry sink process to an existing POSIX shared-memory Magic-Mirror ring. */
  public static V6MagicMirrorRing attachSharedIpc(
      String shmBaseName, WaitStrategy waitStrategy, ArenaMode arenaMode) {
    LinuxMagicMirror mirror = LinuxMagicMirror.attachSharedIpc(shmBaseName, arenaMode);
    return new V6MagicMirrorRing(mirror, 0, waitStrategy, false);
  }

  /**
   * Registers a dynamic consumer slot in the shared control header (for cross-process attach).
   *
   * @return assigned slot id {@code [0, MAX_CONSUMERS)}, or {@code -1} if full.
   */
  public int registerConsumer() {
    for (int i = 0; i < MAX_CONSUMERS; i++) {
      long slotOff = consumerSlotOffset(i);
      if (VH_INT.compareAndSet(header, slotOff + CONSUMER_OFF_ACTIVE, 0, 1)) {
        header.set(INT_LE, slotOff + CONSUMER_OFF_ID, i);
        VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CURSOR, 0L);
        return i;
      }
    }
    return -1;
  }

  /**
   * Publishes a batch of {@code count} variable-length telemetry frames with ONE {@code setRelease}
   * on {@code commitCursor}. Thanks to the Magic Mirror, every frame write is contiguous even when
   * it physically wraps past {@code capacity}!
   *
   * @param payloadTemplate pre-filled off-heap payload template ({@code payloadLength} bytes).
   * @return XOR checksum accumulated over all published frames in this batch.
   */
  public long publishFrameBatch(
      long startSeq,
      int count,
      long timestampNs,
      MemorySegment payloadTemplate,
      int payloadLength) {
    final int frameSize = alignedFrameSize(payloadLength);
    final long totalBytes = (long) count * frameSize;
    final long targetEndByte = localProducerByteCursor + totalBytes;

    // Lossless backpressure against the slowest active consumer (cached to avoid cross-core polls)
    if (targetEndByte - cachedMinConsumerByteCursor > capacity) {
      int spin = 0;
      long minCons;
      while (targetEndByte - (minCons = minActiveConsumerByteCursor()) > capacity) {
        spin = waitStrategy.idle(spin);
      }
      cachedMinConsumerByteCursor = minCons;
    }

    final MemorySegment ringData = this.data;
    final long mask = this.dataMask;
    long cursor = localProducerByteCursor;
    long batchChecksum = 0L;

    for (int i = 0; i < count; i++) {
      long seq = startSeq + i;
      long offset = cursor & mask;
      int serviceId = (int) (seq & 63L);
      int latencyUs = 120 + (int) ((seq * 37L) & 4095L);
      int flagsAndTag =
          ((seq & 127L) == 0)
              ? TelemetryEvent.FLAG_ERROR
              : (latencyUs > 3500 ? TelemetryEvent.FLAG_SLOW_SPAN : 0);

      // Write 32B aligned FrameHeader directly into mirrored native memory
      ringData.set(LONG_LE, offset + FRAME_OFF_SEQ, seq);
      ringData.set(LONG_LE, offset + FRAME_OFF_TS, timestampNs);
      ringData.set(INT_LE, offset + FRAME_OFF_SERVICE_ID, serviceId);
      ringData.set(INT_LE, offset + FRAME_OFF_LATENCY_US, latencyUs);
      ringData.set(INT_LE, offset + FRAME_OFF_PAYLOAD_LEN, payloadLength);
      ringData.set(INT_LE, offset + FRAME_OFF_FLAGS_TAG, flagsAndTag);

      // Write contiguous payload across boundary with ZERO wrap-around branch!
      long payloadOff = offset + FRAME_HEADER_BYTES;
      if (payloadLength > 0) {
        MemorySegment.copy(payloadTemplate, 0L, ringData, payloadOff, payloadLength);
      }
      // Stamp unique per-sequence sentinel words at BOTH start and end of payload to catch any
      // wrap-around tearing or truncation across Java <-> C++!
      long firstWord = 0xA11CE000_00000000L ^ (seq * 0x9E3779B97F4A7C15L);
      long lastWord = 0xB0B00000_00000000L ^ Long.rotateLeft(seq, 23);
      if (payloadLength >= 8) {
        ringData.set(LONG_LE, payloadOff, firstWord);
        ringData.set(LONG_LE_UNALIGNED, payloadOff + (payloadLength - 8L), lastWord);
      } else {
        firstWord = 0L;
        lastWord = 0L;
      }

      batchChecksum ^=
          checksumVariableFrame(
              seq,
              timestampNs,
              serviceId,
              latencyUs,
              payloadLength,
              flagsAndTag,
              firstWord,
              lastWord);
      cursor += frameSize;
    }

    localProducerByteCursor = cursor;
    // Single release store publishes all frames atomically to all Java AND C++20 sinks!
    VH_LONG.setRelease(header, HDR_PRODUCER_CURSOR, cursor);
    VH_LONG.setRelease(header, HDR_COMMIT_CURSOR, cursor);
    return batchChecksum;
  }

  /**
   * Drains up to {@code maxFrames} variable-length frames for sink {@code consumerId} with ONE
   * {@code getAcquire} on {@code commitCursor} and ONE {@code setRelease} on the consumer cursor.
   *
   * @return updated consumer byte cursor after draining available frames (or unchanged if shutdown
   *     was observed with zero remaining bytes).
   */
  public long drainFrames(
      int consumerId, long localConsumerByteCursor, int maxFrames, TelemetrySinkState sink) {
    long commit = (long) VH_LONG.getAcquire(header, HDR_COMMIT_CURSOR);
    int spin = 0;
    while (localConsumerByteCursor >= commit) {
      if ((int) VH_INT.getAcquire(header, HDR_SHUTDOWN_FLAG) != 0) {
        commit = (long) VH_LONG.getAcquire(header, HDR_COMMIT_CURSOR);
        if (localConsumerByteCursor >= commit) {
          return localConsumerByteCursor;
        }
        break;
      }
      spin = waitStrategy.idle(spin);
      commit = (long) VH_LONG.getAcquire(header, HDR_COMMIT_CURSOR);
    }

    final MemorySegment ringData = this.data;
    final long mask = this.dataMask;
    long cursor = localConsumerByteCursor;
    int drained = 0;

    while (cursor < commit && drained < maxFrames) {
      long offset = cursor & mask;
      // Thanks to the Magic Mirror, header + payload are 100% contiguous even across capacity!
      long seq = ringData.get(LONG_LE, offset + FRAME_OFF_SEQ);
      long ts = ringData.get(LONG_LE, offset + FRAME_OFF_TS);
      int serviceId = ringData.get(INT_LE, offset + FRAME_OFF_SERVICE_ID);
      int latencyUs = ringData.get(INT_LE, offset + FRAME_OFF_LATENCY_US);
      int payloadLen = ringData.get(INT_LE, offset + FRAME_OFF_PAYLOAD_LEN);
      int flagsAndTag = ringData.get(INT_LE, offset + FRAME_OFF_FLAGS_TAG);

      long firstWord = 0L;
      long lastWord = 0L;
      if (payloadLen >= 8) {
        long payloadOff = offset + FRAME_HEADER_BYTES;
        firstWord = ringData.get(LONG_LE, payloadOff);
        lastWord = ringData.get(LONG_LE_UNALIGNED, payloadOff + (payloadLen - 8L));
      }
      long csum =
          checksumVariableFrame(
              seq, ts, serviceId, latencyUs, payloadLen, flagsAndTag, firstWord, lastWord);
      sink.acceptOffHeap(csum, ts, flagsAndTag, latencyUs, payloadLen);

      cursor += alignedFrameSize(payloadLen);
      drained++;
    }

    // Amortized single release store for the consumer's cursor
    long slotOff = consumerSlotOffset(consumerId);
    VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CURSOR, cursor);
    return cursor;
  }

  /** Marks producer completion and publishes expected total frames + checksum into header. */
  public void signalShutdown(long totalFramesProduced, long producerChecksum) {
    VH_LONG.setRelease(header, HDR_PRODUCED_FRAMES, totalFramesProduced);
    VH_LONG.setRelease(header, HDR_PRODUCER_CHECKSUM, producerChecksum);
    VH_INT.setRelease(header, HDR_SHUTDOWN_FLAG, 1);
  }

  /**
   * Publishes consumer summary stats into its shared header slot (for cross-process verification).
   */
  public void publishConsumerSummary(int consumerId, TelemetrySinkState sink) {
    long slotOff = consumerSlotOffset(consumerId);
    VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_FRAMES, sink.eventsConsumed);
    VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CHECKSUM, sink.checksum);
  }

  public boolean isShutdown() {
    return (int) VH_INT.getAcquire(header, HDR_SHUTDOWN_FLAG) != 0;
  }

  public long commitByteCursor() {
    return (long) VH_LONG.getAcquire(header, HDR_COMMIT_CURSOR);
  }

  public long expectedProducerFrames() {
    return (long) VH_LONG.getAcquire(header, HDR_PRODUCED_FRAMES);
  }

  public long expectedProducerChecksum() {
    return (long) VH_LONG.getAcquire(header, HDR_PRODUCER_CHECKSUM);
  }

  /**
   * Direct access to the mirrored 2*capacity native MemorySegment (for boundary-straddle tests).
   */
  public MemorySegment mirroredDataSegment() {
    return data;
  }

  public long dataCapacity() {
    return capacity;
  }

  /** Returns the number of currently active consumer slots registered in the shared header. */
  public int activeConsumerCount() {
    int count = 0;
    for (int i = 0; i < MAX_CONSUMERS; i++) {
      long slotOff = consumerSlotOffset(i);
      if ((int) VH_INT.getAcquire(header, slotOff + CONSUMER_OFF_ACTIVE) != 0) {
        count++;
      }
    }
    return count;
  }

  /** Returns {@code true} once every active consumer slot has reached {@code targetByteCursor}. */
  public boolean allActiveConsumersReached(long targetByteCursor) {
    for (int i = 0; i < MAX_CONSUMERS; i++) {
      long slotOff = consumerSlotOffset(i);
      if ((int) VH_INT.getAcquire(header, slotOff + CONSUMER_OFF_ACTIVE) != 0) {
        long c = (long) VH_LONG.getAcquire(header, slotOff + CONSUMER_OFF_CURSOR);
        if (c < targetByteCursor) {
          return false;
        }
      }
    }
    return true;
  }

  private long minActiveConsumerByteCursor() {
    long min = Long.MAX_VALUE;
    int limit = Math.max(numActiveConsumers, MAX_CONSUMERS);
    for (int i = 0; i < limit; i++) {
      long slotOff = consumerSlotOffset(i);
      if ((int) VH_INT.getAcquire(header, slotOff + CONSUMER_OFF_ACTIVE) != 0) {
        long c = (long) VH_LONG.getAcquire(header, slotOff + CONSUMER_OFF_CURSOR);
        if (c < min) {
          min = c;
        }
      }
    }
    return min == Long.MAX_VALUE ? localProducerByteCursor : min;
  }

  @Override
  public void close() {
    mirror.close();
  }
}
