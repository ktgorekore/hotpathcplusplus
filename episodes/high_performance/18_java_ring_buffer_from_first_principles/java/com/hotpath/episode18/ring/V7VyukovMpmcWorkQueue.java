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

/**
 * Stage V7b (MPMC Competing-Consumer Work Queue): Dmitry Vyukov's bounded lock-free MPMC ring
 * buffer implemented in pure modern Java 25 ({@code VarHandle} + padded per-slot sequences).
 *
 * <p>Unlike Broadcast rings (where every consumer reads every event), a Work Queue distributes
 * incoming telemetry events across {@code C} competing decoder workers so each event is processed
 * <b>exactly once</b>.
 *
 * <p>Algorithm (Vyukov, 1024cores.net):
 *
 * <ul>
 *   <li>Every slot {@code i} holds a monotonic sequence number initialized to {@code i}.
 *   <li>Producer checks {@code diff = slotSeq - pos}: {@code diff == 0} means free to claim via CAS
 *       ({@code enqueuePos -> pos + 1}), then publishes {@code slotSeq = pos + 1} with {@code
 *       setRelease}.
 *   <li>Consumer checks {@code diff = slotSeq - (pos + 1)}: {@code diff == 0} means ready to claim
 *       via CAS ({@code dequeuePos -> pos + 1}), copies out fields, then releases slot back to next
 *       lap via {@code slotSeq = pos + capacity} ({@code setRelease}).
 * </ul>
 *
 * <p>Eliminates ABA completely and uses zero locks / zero steady-state GC allocations.
 */
public final class V7VyukovMpmcWorkQueue {

  private static final VarHandle LONG_ARRAY_VH = MethodHandles.arrayElementVarHandle(long[].class);

  // Stride of 8 longs (64 bytes) per sequence entry to avoid false sharing between adjacent slots
  private static final int SEQ_STRIDE_SHIFT = 3;

  private final TelemetrySlot[] slots;
  private final long[] paddedSlotSequences;
  private final int capacity;
  private final int mask;
  private final WaitStrategy waitStrategy;

  private final PaddedSequence enqueuePos = new PaddedSequence(0L);
  private final PaddedSequence dequeuePos = new PaddedSequence(0L);

  public V7VyukovMpmcWorkQueue(int capacity, WaitStrategy waitStrategy) {
    if (capacity <= 0 || (capacity & (capacity - 1)) != 0) {
      throw new IllegalArgumentException("capacity must be a power of two");
    }
    this.capacity = capacity;
    this.mask = capacity - 1;
    this.waitStrategy = waitStrategy;
    this.slots = new TelemetrySlot[capacity];
    this.paddedSlotSequences = new long[capacity << SEQ_STRIDE_SHIFT];
    for (int i = 0; i < capacity; i++) {
      this.slots[i] = new TelemetrySlot();
      LONG_ARRAY_VH.setRelease(this.paddedSlotSequences, i << SEQ_STRIDE_SHIFT, (long) i);
    }
  }

  /**
   * Lock-free enqueue of one synthetic telemetry event by any concurrent producer thread.
   *
   * @return the sequence checksum of the enqueued telemetry event.
   */
  public long enqueue(long logicalEventId, long timestampNs) {
    final long[] seqs = this.paddedSlotSequences;
    final int localMask = this.mask;
    int spin = 0;

    while (true) {
      long pos = enqueuePos.getOpaque();
      int idx = (int) (pos & localMask);
      int seqIdx = idx << SEQ_STRIDE_SHIFT;
      long seq = (long) LONG_ARRAY_VH.getAcquire(seqs, seqIdx);
      long diff = seq - pos;

      if (diff == 0L) {
        if (enqueuePos.compareAndSet(pos, pos + 1L)) {
          TelemetrySlot slot = slots[idx];
          slot.populateSynthetic(logicalEventId, timestampNs);
          long csum = slot.checksum();
          LONG_ARRAY_VH.setRelease(seqs, seqIdx, pos + 1L);
          return csum;
        }
      } else if (diff < 0L) {
        // Queue full: apply wait strategy backpressure
        spin = waitStrategy.idle(spin);
      } else {
        // Another producer raced ahead; reload pos
        Thread.onSpinWait();
      }
    }
  }

  /**
   * Non-blocking poll attempt for a competing worker consumer.
   *
   * @return {@code true} if an event was claimed and processed into {@code sink}, {@code false} if
   *     the queue was momentarily empty.
   */
  public boolean tryDequeue(TelemetrySinkState sink) {
    final long[] seqs = this.paddedSlotSequences;
    final int localMask = this.mask;

    while (true) {
      long pos = dequeuePos.getOpaque();
      int idx = (int) (pos & localMask);
      int seqIdx = idx << SEQ_STRIDE_SHIFT;
      long seq = (long) LONG_ARRAY_VH.getAcquire(seqs, seqIdx);
      long diff = seq - (pos + 1L);

      if (diff == 0L) {
        if (dequeuePos.compareAndSet(pos, pos + 1L)) {
          sink.accept(slots[idx]);
          LONG_ARRAY_VH.setRelease(seqs, seqIdx, pos + capacity);
          return true;
        }
      } else if (diff < 0L) {
        return false; // Empty
      } else {
        Thread.onSpinWait();
      }
    }
  }

  public int capacity() {
    return capacity;
  }
}
