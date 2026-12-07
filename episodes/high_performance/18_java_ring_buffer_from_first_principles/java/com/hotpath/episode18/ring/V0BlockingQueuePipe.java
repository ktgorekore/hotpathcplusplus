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

import com.hotpath.episode18.model.TelemetryEvent;
import java.util.Collection;
import java.util.concurrent.ArrayBlockingQueue;

/**
 * Stage V0 (Baseline): Idiomatic Java {@code ArrayBlockingQueue} fan-out + per-event allocation.
 *
 * <p>A clean, pragmatic starting point in standard Java—for modest rates (&lt; 100K–500K events/s),
 * bounded blocking queues provide readability, bounded memory, and near-zero idle CPU without
 * custom concurrency code.
 *
 * <p>Where time goes at millions of telemetry spans/sec:
 *
 * <ol>
 *   <li>Single {@code ReentrantLock} per queue guards BOTH producer and consumer, triggering kernel
 *       {@code futex} park/unpark context switches under contention.
 *   <li>Broadcasting to {@code C} telemetry sinks requires {@code C} separate queues and {@code C}
 *       lock acquisitions per published event.
 *   <li>Allocating a fresh {@link TelemetryEvent} record on every span creates steady young-gen GC
 *       pressure.
 * </ol>
 */
public final class V0BlockingQueuePipe {

  private final ArrayBlockingQueue<TelemetryEvent>[] queues;

  @SuppressWarnings({"unchecked", "rawtypes"})
  public V0BlockingQueuePipe(int capacity, int numConsumers) {
    this.queues = new ArrayBlockingQueue[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      this.queues[i] = new ArrayBlockingQueue<>(capacity);
    }
  }

  /** Allocates a fresh immutable TelemetryEvent and enqueues it to every sink queue. */
  public void publish(long seq, long timestampNs) throws InterruptedException {
    TelemetryEvent event = TelemetryEvent.synthetic(seq, timestampNs);
    for (int i = 0; i < queues.length; i++) {
      queues[i].put(event);
    }
  }

  /** Blocks until the next event arrives for sink {@code consumerId} and returns it. */
  public TelemetryEvent take(int consumerId) throws InterruptedException {
    return queues[consumerId].take();
  }

  /**
   * Idiomatic batched consumer drain: blocks on {@code take()} only when empty, then amortizes the
   * consumer lock acquisition across up to {@code maxElements} queued events via {@code drainTo}.
   */
  public int takeBatch(int consumerId, Collection<TelemetryEvent> batch, int maxElements)
      throws InterruptedException {
    batch.clear();
    ArrayBlockingQueue<TelemetryEvent> q = queues[consumerId];
    TelemetryEvent first = q.take();
    batch.add(first);
    if (maxElements > 1) {
      q.drainTo(batch, maxElements - 1);
    }
    return batch.size();
  }

  public int numConsumers() {
    return queues.length;
  }
}
