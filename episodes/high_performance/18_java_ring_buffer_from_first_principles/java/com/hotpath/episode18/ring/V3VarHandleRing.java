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
 * Stage V3 (Modern Memory Ordering): {@code VarHandle} acquire/release (JEP 193) + {@code
 * Thread.onSpinWait()} (JEP 285).
 *
 * <p>Focused change over V2:
 *
 * <ol>
 *   <li>Replaces {@code setVolatile}/{@code getVolatile} with {@code setRelease}/{@code getAcquire}
 *       on our {@code static final VarHandle}. On x86-64 TSO, {@code setRelease} compiles to a
 *       plain {@code mov} with ZERO {@code lock addl} store-buffer drain!
 *   <li>Replaces blunt {@code Thread.yield()} with a pluggable Java 25 {@code sealed interface}
 *       {@link WaitStrategy} defaulting to {@link WaitStrategy.BusySpin} ({@code
 *       Thread.onSpinWait()} &rarr; x86 {@code PAUSE}).
 * </ol>
 *
 * <p>Trade-off introduced: Acquire/release contracts require careful verification (unlike full
 * {@code volatile}); {@code BusySpin} burns 100% CPU while idle, whereas {@code AdaptivePark} saves
 * idle CPU at the cost of microsecond wake-up jitter.
 */
public final class V3VarHandleRing {

  private final TelemetrySlot[] slots;
  private final int capacity;
  private final int mask;
  private final WaitStrategy waitStrategy;

  private final PaddedSequence producerCursor = new PaddedSequence(-1L);
  private final PaddedSequence[] consumerCursors;

  private long cachedMinConsumerSeq = -1L;

  public V3VarHandleRing(int capacity, int numConsumers, WaitStrategy waitStrategy) {
    if (capacity <= 0 || (capacity & (capacity - 1)) != 0) {
      throw new IllegalArgumentException("capacity must be a power of two");
    }
    this.capacity = capacity;
    this.mask = capacity - 1;
    this.waitStrategy = waitStrategy;
    this.slots = new TelemetrySlot[capacity];
    for (int i = 0; i < capacity; i++) {
      this.slots[i] = new TelemetrySlot();
    }
    this.consumerCursors = new PaddedSequence[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      this.consumerCursors[i] = new PaddedSequence(-1L);
    }
  }

  /** Publishes one telemetry event using {@code VarHandle.setRelease} (zero x86 lock fence). */
  public void publish(long seq, long timestampNs) {
    long wrapPoint = seq - capacity;
    if (wrapPoint > cachedMinConsumerSeq) {
      int spin = 0;
      long minSeq;
      while (wrapPoint > (minSeq = minConsumerSeq())) {
        spin = waitStrategy.idle(spin);
      }
      cachedMinConsumerSeq = minSeq;
    }

    TelemetrySlot slot = slots[(int) (seq & mask)];
    slot.populateSynthetic(seq, timestampNs);
    // JEP 193: Release semantics ensure all slot writes are visible BEFORE producerCursor advances.
    producerCursor.setRelease(seq);
  }

  /** Consumes one telemetry event using {@code getAcquire} + {@code setRelease} + PAUSE spin. */
  public void consumeNext(int consumerId, long nextSeq, TelemetrySinkState sink) {
    int spin = 0;
    while (producerCursor.getAcquire() < nextSeq) {
      spin = waitStrategy.idle(spin);
    }
    TelemetrySlot slot = slots[(int) (nextSeq & mask)];
    sink.accept(slot);
    consumerCursors[consumerId].setRelease(nextSeq);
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
