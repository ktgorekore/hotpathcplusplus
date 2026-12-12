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
import static com.hotpath.episode18.model.TelemetryFrameLayout.MAX_CONSUMERS;
import static com.hotpath.episode18.model.TelemetryFrameLayout.PROTOCOL_VERSION;
import static com.hotpath.episode18.model.TelemetryFrameLayout.RING_MAGIC;
import static com.hotpath.episode18.model.TelemetryFrameLayout.VH_INT;
import static com.hotpath.episode18.model.TelemetryFrameLayout.VH_LONG;
import static com.hotpath.episode18.model.TelemetryFrameLayout.alignedFrameSize;
import static com.hotpath.episode18.model.TelemetryFrameLayout.consumerSlotOffset;
import static com.hotpath.episode18.model.TelemetryFrameLayout.observeVariableFrame;
import static com.hotpath.episode18.model.TelemetryFrameLayout.writeSyntheticVariableFrame;

import com.hotpath.episode18.model.TelemetryFrameLayout.VariableFrameWriteCursor;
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
 *       with {@code common/java_ring_buffer/telemetry_wire_protocol.h}, enabling LIVE cross-process
 *       Java 25 &lt;-&gt; C++20 zero-copy IPC!
 *   <li>All synchronization uses standard Java {@code VarHandle} {@code getAcquire}/{@code
 *       setRelease} on the off-heap {@code headerSegment}—ZERO locks, ZERO JNI, ZERO {@code
 *       Unsafe}, ZERO steady-state GC allocations.
 * </ul>
 */
public final class V6MagicMirrorRing implements AutoCloseable {

  private static final int SLOT_INACTIVE = 0;
  private static final int SLOT_ACTIVE = 1;
  private static final int NO_FREE_SLOT = -1;
  private static final int SHUTDOWN_CLEAR = 0;
  private static final int SHUTDOWN_SIGNALED = 1;
  private static final long INITIAL_BYTE_CURSOR = 0L;

  /** Configuration for creating an anonymous in-process Magic-Mirror ring. */
  public record AnonymousConfig(
      long dataCapacity, int numConsumers, WaitStrategy waitStrategy, ArenaMode arenaMode) {}

  /** Configuration for creating a named POSIX shared-memory IPC Magic-Mirror ring. */
  public record SharedIpcConfig(
      String shmBaseName,
      long dataCapacity,
      int numConsumers,
      WaitStrategy waitStrategy,
      ArenaMode arenaMode) {}

  /**
   * Reusable zero-allocation producer batch cursor specifying a contiguous batch of variable-length
   * telemetry frames to publish (mirrors C++20 {@code FrameBatchPublishSpec}).
   */
  public static final class FrameBatchPublishCursor {
    public long startSeq;
    public int count;
    public long timestampNs;
    public MemorySegment payloadTemplate;
    public int payloadLength;

    public FrameBatchPublishCursor(MemorySegment payloadTemplate, int payloadLength) {
      this.payloadTemplate = payloadTemplate;
      this.payloadLength = payloadLength;
    }

    public FrameBatchPublishCursor reset(long startSeq, int count, long timestampNs) {
      this.startSeq = startSeq;
      this.count = count;
      this.timestampNs = timestampNs;
      return this;
    }
  }

  private record RingInitSpec(
      LinuxMagicMirror mirror,
      int initialConsumers,
      WaitStrategy waitStrategy,
      boolean initializeHeader) {}

  private final LinuxMagicMirror mirror;
  private final MemorySegment header;
  private final MemorySegment data;
  private final long capacity;
  private final long dataMask;
  private final WaitStrategy waitStrategy;

  // Producer-local state (never touched by consumers -> zero false sharing!)
  private final VariableFrameWriteCursor frameWriteCursor = new VariableFrameWriteCursor();
  private long localProducerByteCursor = INITIAL_BYTE_CURSOR;
  private long cachedMinConsumerByteCursor = INITIAL_BYTE_CURSOR;
  private final int numActiveConsumers;

  private V6MagicMirrorRing(RingInitSpec spec) {
    this.mirror = spec.mirror();
    this.header = this.mirror.headerSegment();
    this.data = this.mirror.mirroredDataSegment();
    this.capacity = this.mirror.dataCapacity();
    this.dataMask = this.capacity - 1L;
    this.waitStrategy = spec.waitStrategy();
    this.numActiveConsumers = spec.initialConsumers();

    if (spec.initializeHeader()) {
      header.set(LONG_LE, HDR_DATA_CAPACITY, capacity);
      header.set(INT_LE, HDR_VERSION, PROTOCOL_VERSION);
      header.set(INT_LE, HDR_MAX_CONSUMERS, MAX_CONSUMERS);
      VH_LONG.setRelease(header, HDR_PRODUCER_CURSOR, INITIAL_BYTE_CURSOR);
      VH_LONG.setRelease(header, HDR_COMMIT_CURSOR, INITIAL_BYTE_CURSOR);
      VH_INT.setRelease(header, HDR_SHUTDOWN_FLAG, SHUTDOWN_CLEAR);
      VH_LONG.setRelease(header, HDR_PRODUCED_FRAMES, 0L);
      VH_LONG.setRelease(header, HDR_PRODUCER_CHECKSUM, 0L);

      for (int i = 0; i < this.numActiveConsumers; i++) {
        long slotOff = consumerSlotOffset(i);
        header.set(INT_LE, slotOff + CONSUMER_OFF_ID, i);
        VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CURSOR, INITIAL_BYTE_CURSOR);
        VH_INT.setRelease(header, slotOff + CONSUMER_OFF_ACTIVE, SLOT_ACTIVE);
      }
      // Publish RING_MAGIC last with release semantics so IPC attachers see initialized metadata.
      VH_LONG.setRelease(header, HDR_MAGIC, RING_MAGIC);
    }
  }

  /** Creates an in-process Magic-Mirror broadcast ring backed by Linux {@code memfd_create}. */
  public static V6MagicMirrorRing createAnonymous(AnonymousConfig config) {
    LinuxMagicMirror mirror =
        LinuxMagicMirror.createAnonymous(config.dataCapacity(), config.arenaMode());
    return new V6MagicMirrorRing(
        new RingInitSpec(mirror, config.numConsumers(), config.waitStrategy(), true));
  }

  /** Creates a cross-process POSIX shared-memory Magic-Mirror ring for Java &lt;-&gt; C++ IPC. */
  public static V6MagicMirrorRing createSharedIpc(SharedIpcConfig config) {
    LinuxMagicMirror mirror =
        LinuxMagicMirror.createSharedIpc(
            config.shmBaseName(), config.dataCapacity(), config.arenaMode());
    return new V6MagicMirrorRing(
        new RingInitSpec(mirror, config.numConsumers(), config.waitStrategy(), true));
  }

  /** Attaches a telemetry sink process to an existing POSIX shared-memory Magic-Mirror ring. */
  public static V6MagicMirrorRing attachSharedIpc(
      String shmBaseName, WaitStrategy waitStrategy, ArenaMode arenaMode) {
    LinuxMagicMirror mirror = LinuxMagicMirror.attachSharedIpc(shmBaseName, arenaMode);
    return new V6MagicMirrorRing(new RingInitSpec(mirror, 0, waitStrategy, false));
  }

  /**
   * Registers a dynamic consumer slot in the shared control header (for cross-process attach).
   *
   * @return assigned slot id {@code [0, MAX_CONSUMERS)}, or {@code -1} if full.
   */
  public int registerConsumer() {
    for (int i = 0; i < MAX_CONSUMERS; i++) {
      long slotOff = consumerSlotOffset(i);
      if (VH_INT.compareAndSet(header, slotOff + CONSUMER_OFF_ACTIVE, SLOT_INACTIVE, SLOT_ACTIVE)) {
        header.set(INT_LE, slotOff + CONSUMER_OFF_ID, i);
        VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CURSOR, INITIAL_BYTE_CURSOR);
        return i;
      }
    }
    return NO_FREE_SLOT;
  }

  /**
   * Publishes a batch of {@code batch.count} variable-length telemetry frames with ONE {@code
   * setRelease} on {@code commitCursor}. Thanks to the Magic Mirror, every frame write is
   * contiguous even when it physically wraps past {@code capacity}!
   *
   * @return XOR checksum accumulated over all published frames in this batch.
   */
  public long publishFrameBatch(FrameBatchPublishCursor batch) {
    final int payloadLength = batch.payloadLength;
    final int count = batch.count;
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
    final VariableFrameWriteCursor writeCursor = this.frameWriteCursor;
    writeCursor.timestampNs = batch.timestampNs;
    writeCursor.payloadTemplate = batch.payloadTemplate;
    writeCursor.payloadLength = payloadLength;

    long cursor = localProducerByteCursor;
    long batchChecksum = 0L;
    final long startSeq = batch.startSeq;

    for (int i = 0; i < count; i++) {
      writeCursor.sequence = startSeq + i;
      long offset = cursor & mask;
      batchChecksum ^= writeSyntheticVariableFrame(ringData, offset, writeCursor);
      cursor += frameSize;
    }

    localProducerByteCursor = cursor;
    // Single release store publishes all frames atomically to all Java AND C++20 sinks!
    VH_LONG.setRelease(header, HDR_PRODUCER_CURSOR, cursor);
    VH_LONG.setRelease(header, HDR_COMMIT_CURSOR, cursor);
    return batchChecksum;
  }

  /**
   * Drains up to {@code maxFrames} variable-length frames for {@code sink} ({@code sink.sinkId})
   * with ONE {@code getAcquire} on {@code commitCursor} and ONE {@code setRelease} on the consumer
   * cursor.
   *
   * @return updated consumer byte cursor after draining available frames (or unchanged if shutdown
   *     was observed with zero remaining bytes).
   */
  public long drainFrames(TelemetrySinkState sink, long localConsumerByteCursor, int maxFrames) {
    long commit = (long) VH_LONG.getAcquire(header, HDR_COMMIT_CURSOR);
    int spin = 0;
    while (localConsumerByteCursor >= commit) {
      if ((int) VH_INT.getAcquire(header, HDR_SHUTDOWN_FLAG) != SHUTDOWN_CLEAR) {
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
      cursor += observeVariableFrame(ringData, offset, sink);
      drained++;
    }

    // Amortized single release store for the consumer's cursor
    long slotOff = consumerSlotOffset(sink.sinkId);
    VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CURSOR, cursor);
    return cursor;
  }

  /** Marks producer completion and publishes expected total frames + checksum into header. */
  public void signalShutdown(long totalFramesProduced, long producerChecksum) {
    VH_LONG.setRelease(header, HDR_PRODUCED_FRAMES, totalFramesProduced);
    VH_LONG.setRelease(header, HDR_PRODUCER_CHECKSUM, producerChecksum);
    VH_INT.setRelease(header, HDR_SHUTDOWN_FLAG, SHUTDOWN_SIGNALED);
  }

  /**
   * Publishes consumer summary stats into its shared header slot (for cross-process verification).
   */
  public void publishConsumerSummary(TelemetrySinkState sink) {
    long slotOff = consumerSlotOffset(sink.sinkId);
    VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_FRAMES, sink.eventsConsumed);
    VH_LONG.setRelease(header, slotOff + CONSUMER_OFF_CHECKSUM, sink.checksum);
  }

  public boolean isShutdown() {
    return (int) VH_INT.getAcquire(header, HDR_SHUTDOWN_FLAG) != SHUTDOWN_CLEAR;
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
      if ((int) VH_INT.getAcquire(header, slotOff + CONSUMER_OFF_ACTIVE) != SLOT_INACTIVE) {
        count++;
      }
    }
    return count;
  }

  /** Returns {@code true} once every active consumer slot has reached {@code targetByteCursor}. */
  public boolean allActiveConsumersReached(long targetByteCursor) {
    for (int i = 0; i < MAX_CONSUMERS; i++) {
      long slotOff = consumerSlotOffset(i);
      if ((int) VH_INT.getAcquire(header, slotOff + CONSUMER_OFF_ACTIVE) != SLOT_INACTIVE) {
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
      if ((int) VH_INT.getAcquire(header, slotOff + CONSUMER_OFF_ACTIVE) != SLOT_INACTIVE) {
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
