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

package com.hotpath.episode18.ref;

import com.hotpath.episode18.model.TelemetryEvent;
import com.hotpath.episode18.model.TelemetryFrameLayout;
import com.hotpath.episode18.model.TelemetrySlot;
import com.hotpath.episode18.ring.TelemetrySinkState;
import com.lmax.disruptor.BatchEventProcessor;
import com.lmax.disruptor.BatchEventProcessorBuilder;
import com.lmax.disruptor.BusySpinWaitStrategy;
import com.lmax.disruptor.EventHandler;
import com.lmax.disruptor.RingBuffer;
import com.lmax.disruptor.SequenceBarrier;
import java.nio.ByteBuffer;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicLong;
import org.agrona.MutableDirectBuffer;
import org.agrona.concurrent.UnsafeBuffer;
import org.agrona.concurrent.ringbuffer.ManyToOneRingBuffer;
import org.agrona.concurrent.ringbuffer.OneToOneRingBuffer;
import org.agrona.concurrent.ringbuffer.RingBufferDescriptor;
import org.jctools.queues.MpmcArrayQueue;
import org.jctools.queues.SpscArrayQueue;

/**
 * Battle-tested industrial Java library adapters (LMAX Disruptor 4.0, Real Logic Agrona 2.7,
 * JCTools 4.0) running the exact same {@code TelemetryIngestService} workload &amp; checksums.
 *
 * <p>Anchored to our upfront engineering principle: in production, evaluate proven libraries before
 * rolling custom concurrency infrastructure.
 */
public final class IndustrialLibraryBenchmarks {

  private IndustrialLibraryBenchmarks() {}

  public record BenchResult(
      String label,
      long totalEvents,
      double elapsedMs,
      double millionEventsPerSec,
      long checksum,
      boolean checksumMatched) {}

  /**
   * Benchmarks LMAX Disruptor 4.0.0 ({@code 1P -> C} broadcast fan-out) with {@code
   * BusySpinWaitStrategy} and pre-allocated {@link TelemetrySlot} entries.
   */
  public static BenchResult runDisruptor1P3C(
      int capacity, int numConsumers, long totalEvents, int batchSize) throws Exception {
    RingBuffer<TelemetrySlot> rb =
        RingBuffer.createSingleProducer(TelemetrySlot::new, capacity, new BusySpinWaitStrategy());
    SequenceBarrier barrier = rb.newBarrier();

    TelemetrySinkState[] sinks = new TelemetrySinkState[numConsumers];
    @SuppressWarnings({"unchecked", "rawtypes"})
    BatchEventProcessor<TelemetrySlot>[] processors = new BatchEventProcessor[numConsumers];
    CountDownLatch doneLatch = new CountDownLatch(numConsumers);

    for (int i = 0; i < numConsumers; i++) {
      final int idx = i;
      sinks[idx] = new TelemetrySinkState(idx);
      EventHandler<TelemetrySlot> handler =
          (event, sequence, endOfBatch) -> {
            sinks[idx].accept(event);
            if (sequence == totalEvents - 1L) {
              doneLatch.countDown();
            }
          };
      processors[idx] = new BatchEventProcessorBuilder().build(rb, barrier, handler);
      rb.addGatingSequences(processors[idx].getSequence());
    }

    Thread[] consumerThreads = new Thread[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      consumerThreads[i] = Thread.ofPlatform().name("disruptor-c" + i).start(processors[i]);
    }

    long expectedChecksum = 0L;
    long t0 = System.nanoTime();
    long seq = 0L;
    while (seq < totalEvents) {
      int n = (int) Math.min(batchSize, totalEvents - seq);
      long hi = rb.next(n);
      long lo = hi - (n - 1L);
      try {
        for (long s = lo; s <= hi; s++) {
          TelemetrySlot slot = rb.get(s);
          slot.populateSynthetic(s, t0);
          expectedChecksum ^= slot.checksum();
        }
      } finally {
        rb.publish(lo, hi);
      }
      seq += n;
    }

    doneLatch.await();
    long t1 = System.nanoTime();

    for (int i = 0; i < numConsumers; i++) {
      processors[i].halt();
      consumerThreads[i].join();
    }

    boolean ok = true;
    for (int i = 0; i < numConsumers; i++) {
      if (sinks[i].eventsConsumed != totalEvents || sinks[i].checksum != expectedChecksum) {
        ok = false;
      }
    }
    double ms = (t1 - t0) / 1_000_000.0;
    double mops = (totalEvents / 1_000_000.0) / ((t1 - t0) / 1_000_000_000.0);
    return new BenchResult(
        "LMAX Disruptor 4.0 (1P->" + numConsumers + "C, batch=" + batchSize + ")",
        totalEvents,
        ms,
        mops,
        sinks[0].checksum,
        ok);
  }

  /**
   * Benchmarks Real Logic Agrona 2.7.1 {@link OneToOneRingBuffer} (off-heap DirectByteBuffer,
   * 64-byte binary telemetry frames, zero GC allocations).
   */
  public static BenchResult runAgronaOneToOne(int dataCapacityBytes, long totalEvents)
      throws Exception {
    UnsafeBuffer backing =
        new UnsafeBuffer(
            ByteBuffer.allocateDirect(dataCapacityBytes + RingBufferDescriptor.TRAILER_LENGTH));
    OneToOneRingBuffer rb = new OneToOneRingBuffer(backing);
    final TelemetrySinkState sink = new TelemetrySinkState(0);
    final CountDownLatch done = new CountDownLatch(1);

    Thread consumer =
        Thread.ofPlatform()
            .name("agrona-c0")
            .start(
                () -> {
                  while (sink.eventsConsumed < totalEvents) {
                    int read =
                        rb.read(
                            (msgTypeId, buf, index, length) -> {
                              long seq = buf.getLong(index);
                              long ts = buf.getLong(index + 8);
                              long th = buf.getLong(index + 16);
                              long tl = buf.getLong(index + 24);
                              long span = buf.getLong(index + 32);
                              int svc = buf.getInt(index + 40);
                              int ep = buf.getInt(index + 44);
                              int lat = buf.getInt(index + 48);
                              int flags = buf.getInt(index + 52);
                              int pbytes = buf.getInt(index + 56);
                              int ptag = buf.getInt(index + 60);
                              long csum =
                                  TelemetryEvent.checksumOf(
                                      seq, ts, th, tl, span, svc, ep, lat, flags, pbytes, ptag);
                              sink.acceptOffHeap(csum, flags, lat, pbytes);
                            },
                            256);
                    if (read == 0) {
                      Thread.onSpinWait();
                    }
                  }
                  done.countDown();
                });

    final MutableDirectBuffer ringBuf = rb.buffer();
    long expectedChecksum = 0L;
    long t0 = System.nanoTime();
    for (long seq = 0; seq < totalEvents; seq++) {
      int svc = (int) (seq & 63L);
      int ep = (int) ((seq >>> 6) & 255L);
      int lat = 120 + (int) ((seq * 37L) & 4095L);
      int flags =
          ((seq & 127L) == 0)
              ? TelemetryEvent.FLAG_ERROR
              : (lat > 3500 ? TelemetryEvent.FLAG_SLOW_SPAN : 0);
      long th = 0x1000_0000_0000_0000L + seq;
      long tl = 0x2000_0000_0000_0000L ^ (seq * 0xBF58476D1CE4E5B9L);
      long span = 0x3000_0000_0000_0000L + (seq * 17L);
      int ptag = (int) (seq ^ 0x5A5A5A5AL);

      int claimIdx;
      while ((claimIdx = rb.tryClaim(1, (int) TelemetryFrameLayout.FIXED_SLOT_BYTES)) <= 0) {
        Thread.onSpinWait();
      }
      ringBuf.putLong(claimIdx, seq);
      ringBuf.putLong(claimIdx + 8, t0);
      ringBuf.putLong(claimIdx + 16, th);
      ringBuf.putLong(claimIdx + 24, tl);
      ringBuf.putLong(claimIdx + 32, span);
      ringBuf.putInt(claimIdx + 40, svc);
      ringBuf.putInt(claimIdx + 44, ep);
      ringBuf.putInt(claimIdx + 48, lat);
      ringBuf.putInt(claimIdx + 52, flags);
      ringBuf.putInt(claimIdx + 56, 64);
      ringBuf.putInt(claimIdx + 60, ptag);
      rb.commit(claimIdx);

      expectedChecksum ^=
          TelemetryEvent.checksumOf(seq, t0, th, tl, span, svc, ep, lat, flags, 64, ptag);
    }
    done.await();
    long t1 = System.nanoTime();
    consumer.join();

    double ms = (t1 - t0) / 1_000_000.0;
    double mops = (totalEvents / 1_000_000.0) / ((t1 - t0) / 1_000_000_000.0);
    return new BenchResult(
        "Agrona 2.7 OneToOneRingBuffer (1P->1C, 64B tryClaim)",
        totalEvents,
        ms,
        mops,
        sink.checksum,
        sink.eventsConsumed == totalEvents && sink.checksum == expectedChecksum);
  }

  /**
   * Benchmarks Real Logic Agrona 2.7.1 {@link ManyToOneRingBuffer} ({@code P -> 1C} off-heap
   * zero-copy {@code tryClaim}).
   */
  public static BenchResult runAgronaManyToOne(
      int dataCapacityBytes, int numProducers, long eventsPerProducer) throws Exception {
    final long totalEvents = numProducers * eventsPerProducer;
    UnsafeBuffer backing =
        new UnsafeBuffer(
            ByteBuffer.allocateDirect(dataCapacityBytes + RingBufferDescriptor.TRAILER_LENGTH));
    ManyToOneRingBuffer rb = new ManyToOneRingBuffer(backing);
    final MutableDirectBuffer ringBuf = rb.buffer();
    final TelemetrySinkState sink = new TelemetrySinkState(0);
    final CountDownLatch done = new CountDownLatch(1);
    final CountDownLatch startGate = new CountDownLatch(1);

    Thread consumer =
        Thread.ofPlatform()
            .name("agrona-mpsc-c0")
            .start(
                () -> {
                  while (sink.eventsConsumed < totalEvents) {
                    int read =
                        rb.read(
                            (msgTypeId, buf, index, length) -> {
                              long seq = buf.getLong(index);
                              long ts = buf.getLong(index + 8);
                              long th = buf.getLong(index + 16);
                              long tl = buf.getLong(index + 24);
                              long span = buf.getLong(index + 32);
                              int svc = buf.getInt(index + 40);
                              int ep = buf.getInt(index + 44);
                              int lat = buf.getInt(index + 48);
                              int flags = buf.getInt(index + 52);
                              int pbytes = buf.getInt(index + 56);
                              int ptag = buf.getInt(index + 60);
                              long csum =
                                  TelemetryEvent.checksumOf(
                                      seq, ts, th, tl, span, svc, ep, lat, flags, pbytes, ptag);
                              sink.acceptOffHeap(csum, flags, lat, pbytes);
                            },
                            256);
                    if (read == 0) {
                      Thread.onSpinWait();
                    }
                  }
                  done.countDown();
                });

    long[] producerChecksums = new long[numProducers];
    Thread[] producers = new Thread[numProducers];
    long tsBase = System.nanoTime();
    for (int p = 0; p < numProducers; p++) {
      final int pid = p;
      producers[p] =
          Thread.ofPlatform()
              .name("agrona-p" + pid)
              .start(
                  () -> {
                    long csum = 0L;
                    long baseSeq = pid * eventsPerProducer;
                    try {
                      startGate.await();
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                      return;
                    }
                    for (long i = 0; i < eventsPerProducer; i++) {
                      long seq = baseSeq + i;
                      int svc = (int) (seq & 63L);
                      int ep = (int) ((seq >>> 6) & 255L);
                      int lat = 120 + (int) ((seq * 37L) & 4095L);
                      int flags =
                          ((seq & 127L) == 0)
                              ? TelemetryEvent.FLAG_ERROR
                              : (lat > 3500 ? TelemetryEvent.FLAG_SLOW_SPAN : 0);
                      long th = 0x1000_0000_0000_0000L + seq;
                      long tl = 0x2000_0000_0000_0000L ^ (seq * 0xBF58476D1CE4E5B9L);
                      long span = 0x3000_0000_0000_0000L + (seq * 17L);
                      int ptag = (int) (seq ^ 0x5A5A5A5AL);

                      int claimIdx;
                      while ((claimIdx = rb.tryClaim(1, 64)) <= 0) {
                        Thread.onSpinWait();
                      }
                      ringBuf.putLong(claimIdx, seq);
                      ringBuf.putLong(claimIdx + 8, tsBase);
                      ringBuf.putLong(claimIdx + 16, th);
                      ringBuf.putLong(claimIdx + 24, tl);
                      ringBuf.putLong(claimIdx + 32, span);
                      ringBuf.putInt(claimIdx + 40, svc);
                      ringBuf.putInt(claimIdx + 44, ep);
                      ringBuf.putInt(claimIdx + 48, lat);
                      ringBuf.putInt(claimIdx + 52, flags);
                      ringBuf.putInt(claimIdx + 56, 64);
                      ringBuf.putInt(claimIdx + 60, ptag);
                      rb.commit(claimIdx);

                      csum ^=
                          TelemetryEvent.checksumOf(
                              seq, tsBase, th, tl, span, svc, ep, lat, flags, 64, ptag);
                    }
                    producerChecksums[pid] = csum;
                  });
    }

    long t0 = System.nanoTime();
    startGate.countDown();
    for (Thread t : producers) {
      t.join();
    }
    done.await();
    long t1 = System.nanoTime();
    consumer.join();

    long expected = 0L;
    for (long c : producerChecksums) {
      expected ^= c;
    }
    double ms = (t1 - t0) / 1_000_000.0;
    double mops = (totalEvents / 1_000_000.0) / ((t1 - t0) / 1_000_000_000.0);
    return new BenchResult(
        "Agrona 2.7 ManyToOneRingBuffer (" + numProducers + "P->1C, 64B tryClaim)",
        totalEvents,
        ms,
        mops,
        sink.checksum,
        sink.eventsConsumed == totalEvents && sink.checksum == expected);
  }

  /** Benchmarks JCTools 4.0.7 {@link SpscArrayQueue} passing immutable {@link TelemetryEvent}s. */
  public static BenchResult runJctoolsSpscEvents(int capacity, long totalEvents) throws Exception {
    SpscArrayQueue<TelemetryEvent> queue = new SpscArrayQueue<>(capacity);
    final TelemetrySinkState sink = new TelemetrySinkState(0);
    final CountDownLatch done = new CountDownLatch(1);

    Thread consumer =
        Thread.ofPlatform()
            .name("jctools-spsc-c0")
            .start(
                () -> {
                  while (sink.eventsConsumed < totalEvents) {
                    int drained = queue.drain(sink::accept, 256);
                    if (drained == 0) {
                      Thread.onSpinWait();
                    }
                  }
                  done.countDown();
                });

    long expectedChecksum = 0L;
    long t0 = System.nanoTime();
    for (long seq = 0; seq < totalEvents; seq++) {
      TelemetryEvent ev = TelemetryEvent.synthetic(seq, t0);
      expectedChecksum ^= ev.checksum();
      while (!queue.offer(ev)) {
        Thread.onSpinWait();
      }
    }
    done.await();
    long t1 = System.nanoTime();
    consumer.join();

    double ms = (t1 - t0) / 1_000_000.0;
    double mops = (totalEvents / 1_000_000.0) / ((t1 - t0) / 1_000_000_000.0);
    return new BenchResult(
        "JCTools 4.0 SpscArrayQueue (1P->1C, record TelemetryEvent)",
        totalEvents,
        ms,
        mops,
        sink.checksum,
        sink.eventsConsumed == totalEvents && sink.checksum == expectedChecksum);
  }

  /**
   * Benchmarks JCTools 4.0.7 {@link MpmcArrayQueue} ({@code P -> C} competing work-queue) directly
   * alongside our Stage V7b {@code V7VyukovMpmcWorkQueue}.
   */
  public static BenchResult runJctoolsMpmc(
      int capacity, int numProducers, int numConsumers, long eventsPerProducer) throws Exception {
    final long totalEvents = numProducers * eventsPerProducer;
    MpmcArrayQueue<TelemetryEvent> queue = new MpmcArrayQueue<>(capacity);
    final AtomicLong consumedTotal = new AtomicLong(0L);
    final AtomicBoolean producersDone = new AtomicBoolean(false);
    final CountDownLatch startGate = new CountDownLatch(1);

    TelemetrySinkState[] sinks = new TelemetrySinkState[numConsumers];
    Thread[] consumers = new Thread[numConsumers];
    for (int c = 0; c < numConsumers; c++) {
      final int cid = c;
      sinks[cid] = new TelemetrySinkState(cid);
      consumers[cid] =
          Thread.ofPlatform()
              .name("jctools-mpmc-c" + cid)
              .start(
                  () -> {
                    while (true) {
                      int drained = queue.drain(sinks[cid]::accept, 64);
                      if (drained > 0) {
                        if (consumedTotal.addAndGet(drained) >= totalEvents) {
                          return;
                        }
                      } else if (producersDone.get() && consumedTotal.get() >= totalEvents) {
                        return;
                      } else {
                        Thread.onSpinWait();
                      }
                    }
                  });
    }

    long[] pChecksums = new long[numProducers];
    Thread[] producers = new Thread[numProducers];
    long tsBase = System.nanoTime();
    for (int p = 0; p < numProducers; p++) {
      final int pid = p;
      producers[pid] =
          Thread.ofPlatform()
              .name("jctools-mpmc-p" + pid)
              .start(
                  () -> {
                    long csum = 0L;
                    long base = pid * eventsPerProducer;
                    try {
                      startGate.await();
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                      return;
                    }
                    for (long i = 0; i < eventsPerProducer; i++) {
                      TelemetryEvent ev = TelemetryEvent.synthetic(base + i, tsBase);
                      csum ^= ev.checksum();
                      while (!queue.offer(ev)) {
                        Thread.onSpinWait();
                      }
                    }
                    pChecksums[pid] = csum;
                  });
    }

    long t0 = System.nanoTime();
    startGate.countDown();
    for (Thread p : producers) {
      p.join();
    }
    producersDone.set(true);
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();

    long expected = 0L;
    for (long c : pChecksums) {
      expected ^= c;
    }
    long actual = 0L;
    long count = 0L;
    for (TelemetrySinkState s : sinks) {
      actual ^= s.checksum;
      count += s.eventsConsumed;
    }
    double ms = (t1 - t0) / 1_000_000.0;
    double mops = (totalEvents / 1_000_000.0) / ((t1 - t0) / 1_000_000_000.0);
    return new BenchResult(
        "JCTools 4.0 MpmcArrayQueue (" + numProducers + "P->" + numConsumers + "C)",
        totalEvents,
        ms,
        mops,
        actual,
        count == totalEvents && actual == expected);
  }
}
