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
import java.lang.invoke.MethodHandles;
import java.lang.invoke.VarHandle;
import java.util.Arrays;

/**
 * Stage V7a (Multi-Producer Broadcast Ring): Wait-free {@code getAndAdd} claim + availability lap
 * buffer (LMAX Disruptor {@code MultiProducerSequencer} pattern in modern Java 25).
 *
 * <p>Why single-producer {@code setRelease(seq)} breaks with multiple producers: Producer B may
 * claim slot 101 and finish writing BEFORE Producer A finishes writing slot 100! If Producer B
 * simply published {@code producerCursor = 101}, consumers would read half-written garbage from
 * slot 100.
 *
 * <p>Solution:
 *
 * <ol>
 *   <li>Producers claim sequence numbers atomically via {@code claimCursor.getAndAdd(n)} ({@code
 *       lock xadd} on x86-64).
 *   <li>After writing slot {@code s}, the producer marks {@code availableLap[s & mask] = (int)(s
 *       >>> indexShift)} using {@code VarHandle.setRelease}.
 *   <li>Consumers scan contiguous committed slots in {@code availableLap} using {@code getAcquire},
 *       never reading past an uncommitted gap!
 * </ol>
 *
 * <p>Trade-off: Guarantees a single global total order across all producers, at the cost of
 * cross-core MESI RFO contention on {@code claimCursor} ({@code lock xadd}) as producer count
 * scales (4P &rarr; 8P). Compare against {@link V7ShardedProducerPipe}!
 */
public final class V7MultiProducerBroadcastRing {

  private static final VarHandle INT_ARRAY_VH = MethodHandles.arrayElementVarHandle(int[].class);
  private static final long INITIAL_CLAIM_CURSOR = 0L;
  private static final long INITIAL_CONSUMER_CURSOR = -1L;
  private static final int UNPUBLISHED_LAP = -1;

  private final TelemetrySlot[] slots;
  private final int[] availableLap;
  private final int capacity;
  private final int mask;
  private final int indexShift;
  private final WaitStrategy waitStrategy;

  private final PaddedSequence claimCursor = new PaddedSequence(INITIAL_CLAIM_CURSOR);
  private final PaddedSequence gatingSequenceCache = new PaddedSequence(INITIAL_CONSUMER_CURSOR);
  private final PaddedSequence[] consumerCursors;

  public V7MultiProducerBroadcastRing(int capacity, int numConsumers, WaitStrategy waitStrategy) {
    if (capacity <= 0 || (capacity & (capacity - 1)) != 0) {
      throw new IllegalArgumentException("capacity must be a power of two");
    }
    this.capacity = capacity;
    this.mask = capacity - 1;
    this.indexShift = Integer.numberOfTrailingZeros(capacity);
    this.waitStrategy = waitStrategy;

    this.slots = new TelemetrySlot[capacity];
    for (int i = 0; i < capacity; i++) {
      this.slots[i] = new TelemetrySlot();
    }
    this.availableLap = new int[capacity];
    Arrays.fill(this.availableLap, UNPUBLISHED_LAP);

    this.consumerCursors = new PaddedSequence[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      this.consumerCursors[i] = new PaddedSequence(INITIAL_CONSUMER_CURSOR);
    }
  }

  /**
   * Atomically claims {@code batchSize} sequences for a concurrent producer, waits for free ring
   * capacity, populates the slots, and publishes each slot's lap number via {@code setRelease}.
   *
   * @return XOR checksum of all events published in this claimed batch.
   */
  public long claimAndPublishBatch(int batchSize, long timestampNs) {
    long startSeq = claimCursor.getAndAdd(batchSize);
    long endSeq = startSeq + batchSize - 1L;
    long wrapPoint = endSeq - capacity;

    long cachedGating = gatingSequenceCache.getAcquire();
    if (wrapPoint > cachedGating || cachedGating > startSeq) {
      int spin = 0;
      long minSeq;
      while (wrapPoint > (minSeq = minConsumerSeq())) {
        spin = waitStrategy.idle(spin);
      }
      // Monotonic CAS update so a preempted producer never regresses gatingSequenceCache backward.
      long prev = gatingSequenceCache.getOpaque();
      while (minSeq > prev && !gatingSequenceCache.compareAndSet(prev, minSeq)) {
        prev = gatingSequenceCache.getOpaque();
      }
    }

    long batchChecksum = 0L;
    final TelemetrySlot[] localSlots = this.slots;
    final int[] localAvail = this.availableLap;
    final int localMask = this.mask;
    final int shift = this.indexShift;

    for (long s = startSeq; s <= endSeq; s++) {
      int idx = (int) (s & localMask);
      TelemetrySlot slot = localSlots[idx];
      slot.populateSynthetic(s, timestampNs);
      batchChecksum ^= slot.checksum();
      // Mark this exact lap committed with release fence!
      INT_ARRAY_VH.setRelease(localAvail, idx, (int) (s >>> shift));
    }
    return batchChecksum;
  }

  /** Drains up to {@code maxBatch} contiguously committed events for {@code sink}. */
  public int drain(TelemetrySinkState sink, long nextSeq, int maxBatch) {
    final int[] localAvail = this.availableLap;
    final int localMask = this.mask;
    final int shift = this.indexShift;

    // Wait until at least nextSeq is published
    int spin = 0;
    while ((int) INT_ARRAY_VH.getAcquire(localAvail, (int) (nextSeq & localMask))
        != (int) (nextSeq >>> shift)) {
      spin = waitStrategy.idle(spin);
    }

    // Find highest contiguous committed sequence up to maxBatch
    long limit = nextSeq;
    long maxSeq = nextSeq + maxBatch - 1L;
    while (limit < maxSeq) {
      long candidate = limit + 1L;
      if ((int) INT_ARRAY_VH.getAcquire(localAvail, (int) (candidate & localMask))
          != (int) (candidate >>> shift)) {
        break;
      }
      limit = candidate;
    }

    final TelemetrySlot[] localSlots = this.slots;
    for (long s = nextSeq; s <= limit; s++) {
      sink.accept(localSlots[(int) (s & localMask)]);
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

  public int capacity() {
    return capacity;
  }
}
