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
import java.util.concurrent.atomic.AtomicLongArray;

/**
 * Stage V1 (Naive Lock-Free Ring): Single shared pre-allocated ring, zero locks, zero GC allocs.
 *
 * <p>Single change over V0: Replace {@code ArrayBlockingQueue} + per-event {@code new} with ONE
 * pre-allocated circular {@code TelemetrySlot[]} shared across all consumers, using a single
 * producer cursor and an {@link AtomicLongArray} of per-consumer read cursors.
 *
 * <p>Why it STILL hits a severe hardware ceiling (diagnosed in Act 1):
 *
 * <ol>
 *   <li><b>False Sharing (MESI RFO storm):</b> All consumer cursors sit 8 bytes apart inside {@code
 *       AtomicLongArray}—up to 8 independent consumer threads hammer the exact same 64-byte cache
 *       line!
 *   <li><b>Heavy {@code volatile} ({@code SeqCst}) stores:</b> Every {@code producerCursor = seq}
 *       and {@code consumerCursors.set(id, seq)} emits an x86 {@code lock addl $0, [rsp]} full
 *       store-buffer drain.
 *   <li><b>Integer modulo ({@code % capacity}) &amp; uncached consumer scanning:</b> Non-power-of-2
 *       modulo emits {@code idiv}, and the producer scans EVERY consumer cursor on EVERY publish.
 * </ol>
 */
public final class V1NaiveVolatileRing {

  private final TelemetrySlot[] slots;
  private final int capacity;

  // Intentionally packed fields—demonstrates false sharing in Act 1!
  private volatile long producerCursor = -1L;
  private final AtomicLongArray consumerCursors;

  public V1NaiveVolatileRing(int capacity, int numConsumers) {
    if (capacity <= 0) {
      throw new IllegalArgumentException("capacity must be positive");
    }
    this.capacity = capacity;
    this.slots = new TelemetrySlot[capacity];
    for (int i = 0; i < capacity; i++) {
      this.slots[i] = new TelemetrySlot();
    }
    this.consumerCursors = new AtomicLongArray(numConsumers);
    for (int i = 0; i < numConsumers; i++) {
      this.consumerCursors.set(i, -1L);
    }
  }

  /** Publishes one synthetic telemetry event with lossless backpressure on the slowest sink. */
  public void publish(long seq, long timestampNs) {
    long wrapPoint = seq - capacity;
    // Trap: scans every consumer's volatile cursor on EVERY publish (cross-core coherency traffic)
    while (minConsumerSeq() < wrapPoint) {
      Thread.onSpinWait();
    }
    // Trap: non-power-of-two '%' compiles to multi-cycle x86 idiv
    TelemetrySlot slot = slots[(int) (seq % capacity)];
    slot.populateSynthetic(seq, timestampNs);
    // Trap: volatile write emits full x86 store-load fence (lock addl $0, [rsp])
    producerCursor = seq;
  }

  /** Consumes the next event for sink {@code consumerId} (1-by-1 with volatile cursor update). */
  public void consumeNext(int consumerId, long nextSeq, TelemetrySinkState sink) {
    while (producerCursor < nextSeq) {
      Thread.onSpinWait();
    }
    TelemetrySlot slot = slots[(int) (nextSeq % capacity)];
    sink.accept(slot);
    // Trap: adjacent consumerIds live on the SAME 64B cache line -> MESI false sharing!
    consumerCursors.set(consumerId, nextSeq);
  }

  private long minConsumerSeq() {
    long min = Long.MAX_VALUE;
    int n = consumerCursors.length();
    for (int i = 0; i < n; i++) {
      long c = consumerCursors.get(i);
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
