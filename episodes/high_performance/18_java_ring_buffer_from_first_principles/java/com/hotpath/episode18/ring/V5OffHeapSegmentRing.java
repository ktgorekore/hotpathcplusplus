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

import static com.hotpath.episode18.model.TelemetryFrameLayout.FIXED_SLOT_BYTES;
import static com.hotpath.episode18.model.TelemetryFrameLayout.observeFixedSlot;
import static com.hotpath.episode18.model.TelemetryFrameLayout.writeSyntheticFixedSlot;

import com.hotpath.episode18.model.TelemetryFrameLayout.FixedSlotWriteCursor;
import com.hotpath.episode18.wait.WaitStrategy;
import java.lang.foreign.Arena;
import java.lang.foreign.MemorySegment;

/**
 * Stage V5 (Off-Heap Flat Layout): Java 25 FFM API ({@code java.lang.foreign}, JEP 454).
 *
 * <p>Focused change over V4: Replaces the on-heap {@code TelemetrySlot[]} object graph with a
 * single flat, 64-byte-aligned off-heap {@link MemorySegment} storing every 64-byte telemetry
 * record inline—ZERO 2-hop Compressed OOP indirection, ZERO object headers, ZERO GC barriers, and
 * ZERO {@code sun.misc.Unsafe} (JEP 498 compliant!).
 *
 * <p>Also exposes {@link ArenaMode} ({@code SHARED} vs. {@code AUTO} vs. {@code GLOBAL}) so we can
 * empirically measure HotSpot C2's scoped-memory liveness-check cost on bare metal!
 *
 * <p>Trade-off introduced: Leaves standard JVM heap tooling behind and requires explicit native
 * memory lifecycle discipline ({@code try-with-resources} via {@link AutoCloseable}).
 */
public final class V5OffHeapSegmentRing implements AutoCloseable {

  private static final long INITIAL_CURSOR_VALUE = -1L;
  private static final long SEGMENT_ALIGNMENT_BYTES = 64L;

  /** Selectable FFM Arena lifetime model for empirical C2 JIT liveness-check comparison. */
  public enum ArenaMode {
    /** Multi-threaded + deterministic {@link #close()} via thread-local safepoint handshake. */
    SHARED,
    /** Multi-threaded + GC-managed Cleaner; no explicit close() handshake in C2 hot loops. */
    AUTO,
    /** Multi-threaded + immortal scope; zero liveness checks, reclaimed only on JVM exit. */
    GLOBAL
  }

  /** Configuration parameters for constructing a {@link V5OffHeapSegmentRing}. */
  public record Config(
      int capacity, int numConsumers, WaitStrategy waitStrategy, ArenaMode arenaMode) {}

  private final Arena arena;
  private final ArenaMode arenaMode;
  private final MemorySegment dataSegment;
  private final int capacity;
  private final int mask;
  private final WaitStrategy waitStrategy;

  private final PaddedSequence producerCursor = new PaddedSequence(INITIAL_CURSOR_VALUE);
  private final PaddedSequence[] consumerCursors;
  private final FixedSlotWriteCursor writeCursor = new FixedSlotWriteCursor();
  private long cachedMinConsumerSeq = INITIAL_CURSOR_VALUE;

  public V5OffHeapSegmentRing(Config config) {
    int ringCapacity = config.capacity();
    if (ringCapacity <= 0 || (ringCapacity & (ringCapacity - 1)) != 0) {
      throw new IllegalArgumentException("capacity must be a power of two");
    }
    this.capacity = ringCapacity;
    this.mask = ringCapacity - 1;
    this.waitStrategy = config.waitStrategy();
    this.arenaMode = config.arenaMode();
    this.arena =
        switch (this.arenaMode) {
          case SHARED -> Arena.ofShared();
          case AUTO -> Arena.ofAuto();
          case GLOBAL -> Arena.global();
        };
    long totalBytes = ringCapacity * FIXED_SLOT_BYTES;
    this.dataSegment = this.arena.allocate(totalBytes, SEGMENT_ALIGNMENT_BYTES);
    // Pre-touch native pages so startup demand-paging #PF traps never skew steady-state runs.
    this.dataSegment.fill((byte) 0);

    int numConsumers = config.numConsumers();
    this.consumerCursors = new PaddedSequence[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      this.consumerCursors[i] = new PaddedSequence(INITIAL_CURSOR_VALUE);
    }
  }

  /** Publishes one 64B telemetry record directly into off-heap memory (zero heap allocations). */
  public void publishOne(long seq, long timestampNs) {
    long wrapPoint = seq - capacity;
    if (wrapPoint > cachedMinConsumerSeq) {
      int spin = 0;
      long minSeq;
      while (wrapPoint > (minSeq = minConsumerSeq())) {
        spin = waitStrategy.idle(spin);
      }
      cachedMinConsumerSeq = minSeq;
    }
    long offset = (seq & mask) * FIXED_SLOT_BYTES;
    writeSyntheticFixedSlot(dataSegment, writeCursor.set(offset, seq, timestampNs));
    producerCursor.setRelease(seq);
  }

  /** Publishes a batch of {@code count} 64B records into contiguous off-heap cache lines. */
  public void publishBatch(long startSeq, int count, long timestampNs) {
    long endSeq = startSeq + count - 1L;
    long wrapPoint = endSeq - capacity;
    if (wrapPoint > cachedMinConsumerSeq) {
      int spin = 0;
      long minSeq;
      while (wrapPoint > (minSeq = minConsumerSeq())) {
        spin = waitStrategy.idle(spin);
      }
      cachedMinConsumerSeq = minSeq;
    }
    final MemorySegment seg = this.dataSegment;
    final int localMask = this.mask;
    final FixedSlotWriteCursor cursor = this.writeCursor;
    for (long s = startSeq; s <= endSeq; s++) {
      long offset = (s & localMask) * FIXED_SLOT_BYTES;
      writeSyntheticFixedSlot(seg, cursor.set(offset, s, timestampNs));
    }
    producerCursor.setRelease(endSeq);
  }

  /** Drains up to {@code maxBatch} contiguous off-heap 64B telemetry records zero-copy. */
  public int drain(TelemetrySinkState sink, long nextSeq, int maxBatch) {
    long available = producerCursor.getAcquire();
    int spin = 0;
    while (available < nextSeq) {
      spin = waitStrategy.idle(spin);
      available = producerCursor.getAcquire();
    }

    long limit = Math.min(available, nextSeq + maxBatch - 1L);
    final MemorySegment seg = this.dataSegment;
    final int localMask = this.mask;
    for (long s = nextSeq; s <= limit; s++) {
      long offset = (s & localMask) * FIXED_SLOT_BYTES;
      observeFixedSlot(seg, offset, sink);
    }
    consumerCursors[sink.sinkId].setRelease(limit);
    return (int) (limit - nextSeq + 1L);
  }

  private long minConsumerSeq() {
    long min = Long.MAX_VALUE;
    for (int i = 0; i < consumerCursors.length; i++) {
      long c = consumerCursors[i].getAcquire();
      if (c < min) {
        min = c;
      }
    }
    return min;
  }

  public ArenaMode arenaMode() {
    return arenaMode;
  }

  @Override
  public void close() {
    if (arenaMode == ArenaMode.SHARED) {
      arena.close();
    }
  }
}
