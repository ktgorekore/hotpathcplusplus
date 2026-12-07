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

import com.hotpath.episode18.model.TelemetrySlot;
import com.hotpath.episode18.wait.WaitStrategy;

/**
 * Stage V4 (Amortized Batching): Producer batch publish + Consumer {@code drain(maxBatch)} loop.
 *
 * <p>Focused change over V3 (Direct callback to Episode 03's 6.1 ns revelation!):
 *
 * <ul>
 *   <li>Even with {@code setRelease}/{@code getAcquire}, publishing and committing cursors on EVERY
 *       single 64-byte event causes cross-core MESI cache-line ownership transfers every few
 *       nanoseconds.
 *   <li>Batch claiming on the producer and draining all available events {@code [nextSeq ..
 *       available]} on each consumer amortizes cursor updates by {@code 64x–256x}.
 * </ul>
 *
 * <p>Trade-off introduced: Producer-side batching increases single-event latency when traffic is
 * sparse (waiting to fill a batch), whereas consumer-side drain batching is essentially free
 * because consumers only batch events that are ALREADY sitting in the ring!
 */
public final class V4BatchedRing {

  private final TelemetrySlot[] slots;

  // Retained live spacer objects when simulating aged/scattered heap object addresses
  @SuppressWarnings("unused")
  private final Object[] heapAgingRetainer;

  private final int capacity;
  private final int mask;
  private final WaitStrategy waitStrategy;

  private final PaddedSequence producerCursor = new PaddedSequence(-1L);
  private final PaddedSequence[] consumerCursors;

  private long cachedMinConsumerSeq = -1L;

  public V4BatchedRing(int capacity, int numConsumers, WaitStrategy waitStrategy) {
    this(capacity, numConsumers, waitStrategy, false);
  }

  /**
   * Constructs Stage V4 either with pristine startup TLAB allocation ({@code scatterHeapSlots =
   * false}) or pre-aged, non-contiguous heap slot addresses ({@code scatterHeapSlots = true}) to
   * model long-lived JVM services after interleaved allocations and promotion scatter.
   */
  public V4BatchedRing(
      int capacity, int numConsumers, WaitStrategy waitStrategy, boolean scatterHeapSlots) {
    if (capacity <= 0 || (capacity & (capacity - 1)) != 0) {
      throw new IllegalArgumentException("capacity must be a power of two");
    }
    this.capacity = capacity;
    this.mask = capacity - 1;
    this.waitStrategy = waitStrategy;
    this.slots = new TelemetrySlot[capacity];
    if (!scatterHeapSlots) {
      this.heapAgingRetainer = null;
      for (int i = 0; i < capacity; i++) {
        this.slots[i] = new TelemetrySlot();
      }
    } else {
      // Interleave each TelemetrySlot with retained spacer allocations (~384B stride across pages)
      // and deterministically permute array references so sequential ring indices no longer walk
      // bump-pointer-contiguous TLAB addresses!
      Object[] spacers = new Object[capacity];
      for (int i = 0; i < capacity; i++) {
        spacers[i] = new byte[384];
        this.slots[i] = new TelemetrySlot();
      }
      long rng = 0x9E3779B97F4A7C15L;
      for (int i = capacity - 1; i > 0; i--) {
        rng ^= (rng << 13);
        rng ^= (rng >>> 7);
        rng ^= (rng << 17);
        int j = (int) (Long.remainderUnsigned(rng, i + 1L));
        TelemetrySlot tmp = this.slots[i];
        this.slots[i] = this.slots[j];
        this.slots[j] = tmp;
      }
      this.heapAgingRetainer = spacers;
    }
    this.consumerCursors = new PaddedSequence[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      this.consumerCursors[i] = new PaddedSequence(-1L);
    }
  }

  /** Publishes a single event (used for latency-paced runs with zero producer batch delay). */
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
    slots[(int) (seq & mask)].populateSynthetic(seq, timestampNs);
    producerCursor.setRelease(seq);
  }

  /**
   * Claims and publishes {@code count} events {@code [startSeq .. startSeq + count - 1]} with ONE
   * {@code setRelease} fence at the end of the batch.
   */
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

    final TelemetrySlot[] localSlots = this.slots;
    final int localMask = this.mask;
    for (long s = startSeq; s <= endSeq; s++) {
      localSlots[(int) (s & localMask)].populateSynthetic(s, timestampNs);
    }
    // Single release publish amortized across the entire batch!
    producerCursor.setRelease(endSeq);
  }

  /**
   * Drains up to {@code maxBatch} already-available events for sink {@code consumerId} with ONE
   * {@code getAcquire} at entry and ONE {@code setRelease} at exit.
   *
   * @return number of events drained (&gt;= 1).
   */
  public int drain(int consumerId, long nextSeq, int maxBatch, TelemetrySinkState sink) {
    long available = producerCursor.getAcquire();
    int spin = 0;
    while (available < nextSeq) {
      spin = waitStrategy.idle(spin);
      available = producerCursor.getAcquire();
    }

    long limit = Math.min(available, nextSeq + maxBatch - 1L);
    final TelemetrySlot[] localSlots = this.slots;
    final int localMask = this.mask;
    for (long s = nextSeq; s <= limit; s++) {
      sink.accept(localSlots[(int) (s & localMask)]);
    }
    // Single consumer release commit amortized over (limit - nextSeq + 1) events!
    consumerCursors[consumerId].setRelease(limit);
    return (int) (limit - nextSeq + 1L);
  }

  /**
   * Non-blocking drain for multi-shard consumers ({@link V7ShardedProducerPipe}) so a sink never
   * stalls on an empty producer shard while other shards have ready batches.
   */
  public int tryDrain(int consumerId, long nextSeq, int maxBatch, TelemetrySinkState sink) {
    long available = producerCursor.getAcquire();
    if (available < nextSeq) {
      return 0;
    }
    long limit = Math.min(available, nextSeq + maxBatch - 1L);
    final TelemetrySlot[] localSlots = this.slots;
    final int localMask = this.mask;
    for (long s = nextSeq; s <= limit; s++) {
      sink.accept(localSlots[(int) (s & localMask)]);
    }
    consumerCursors[consumerId].setRelease(limit);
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

  public int capacity() {
    return capacity;
  }
}
