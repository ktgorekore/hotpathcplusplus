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

/**
 * Stage V2 (Cache-Line Hygiene): 128B-padded cursors + power-of-2 bitmask + cached gating cursor.
 *
 * <p>Focused change over V1:
 *
 * <ol>
 *   <li>Every cursor lives in its own {@link PaddedSequence} with 128-byte left/right moats,
 *       killing false sharing across producer and consumer cores.
 *   <li>Capacity is constrained to a power of two so {@code seq & mask} replaces {@code idiv} with
 *       a 1-cycle {@code and}.
 *   <li>Producer caches {@code cachedMinConsumerSeq} locally and only reads consumer cursors when
 *       the ring appears full, eliminating cross-core cache invalidations on the happy path.
 * </ol>
 *
 * <p>Still intentionally uses {@code setVolatile}/{@code getVolatile} ({@code SeqCst}) so Stage V3
 * cleanly isolates the speedup from {@code VarHandle} acquire/release + {@code onSpinWait()}.
 *
 * <p>Trade-off introduced: +256B RAM per cursor; capacity restricted strictly to powers of two.
 */
public final class V2PaddedMaskedRing {

  private final TelemetrySlot[] slots;
  private final int capacity;
  private final int mask;

  private final PaddedSequence producerCursor = new PaddedSequence(-1L);
  private final PaddedSequence[] consumerCursors;

  // Producer-private cache of the slowest consumer (zero volatile/atomic access on fast path)
  private long cachedMinConsumerSeq = -1L;

  public V2PaddedMaskedRing(int capacity, int numConsumers) {
    if (capacity <= 0 || (capacity & (capacity - 1)) != 0) {
      throw new IllegalArgumentException("capacity must be a power of two");
    }
    this.capacity = capacity;
    this.mask = capacity - 1;
    this.slots = new TelemetrySlot[capacity];
    for (int i = 0; i < capacity; i++) {
      this.slots[i] = new TelemetrySlot();
    }
    this.consumerCursors = new PaddedSequence[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      this.consumerCursors[i] = new PaddedSequence(-1L);
    }
  }

  /** Publishes one telemetry event using bitmask indexing and cached slowest-consumer gating. */
  public void publish(long seq, long timestampNs) {
    long wrapPoint = seq - capacity;
    if (wrapPoint > cachedMinConsumerSeq) {
      long minSeq;
      while (wrapPoint > (minSeq = minConsumerSeq())) {
        Thread.onSpinWait();
      }
      cachedMinConsumerSeq = minSeq;
    }

    TelemetrySlot slot = slots[(int) (seq & mask)];
    slot.populateSynthetic(seq, timestampNs);
    // Still full volatile (SeqCst) — upgraded to setRelease in V3!
    producerCursor.setVolatile(seq);
  }

  /** Consumes one telemetry event using bitmask indexing and an isolated 128B consumer cursor. */
  public void consumeNext(int consumerId, long nextSeq, TelemetrySinkState sink) {
    while (producerCursor.getVolatile() < nextSeq) {
      Thread.onSpinWait();
    }
    TelemetrySlot slot = slots[(int) (nextSeq & mask)];
    sink.accept(slot);
    consumerCursors[consumerId].setVolatile(nextSeq);
  }

  private long minConsumerSeq() {
    long min = Long.MAX_VALUE;
    for (int i = 0; i < consumerCursors.length; i++) {
      long c = consumerCursors[i].getVolatile();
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
