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

import static com.hotpath.episode18.model.TelemetryFrameLayout.FIXED_SLOT_BYTES;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_ENDPOINT_ID;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_LATENCY_US;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_PAYLOAD_BYTES;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_PAYLOAD_TAG;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_SEQ;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_SERVICE_ID;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_SPAN_ID;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_STATUS_FLAGS;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_TRACE_HI;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_TRACE_LO;
import static com.hotpath.episode18.model.TelemetryFrameLayout.OFF_TS;

import com.hotpath.episode18.model.TelemetryEvent;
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
import org.agrona.DirectBuffer;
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

  private static final int AGRONA_TELEMETRY_MSG_TYPE_ID = 1;
  private static final int AGRONA_READ_BATCH_LIMIT = 256;
  private static final int JCTOOLS_SPSC_DRAIN_LIMIT = 256;
  private static final int JCTOOLS_MPMC_DRAIN_LIMIT = 64;
  private static final double NANOS_PER_MILLISECOND = 1_000_000.0;
  private static final double NANOS_PER_SECOND = 1_000_000_000.0;
  private static final double EVENTS_PER_MILLION = 1_000_000.0;

  private IndustrialLibraryBenchmarks() {}

  /** Summary metrics returned by each industrial reference benchmark run. */
  public record BenchResult(
      String label,
      long totalEvents,
      double elapsedMs,
      double millionEventsPerSec,
      long checksum,
      boolean checksumMatched) {}

  /** Parameters for benchmarking LMAX Disruptor {@code 1P -> C} broadcast fan-out. */
  public record DisruptorBenchConfig(
      int capacity, int numConsumers, long totalEvents, int batchSize) {}

  /** Parameters for benchmarking JCTools {@code P -> C} competing-consumer MPMC queue. */
  public record MpmcBenchConfig(
      int capacity, int numProducers, int numConsumers, long eventsPerProducer) {}

  private static void writeAgronaFixedSlot(
      MutableDirectBuffer ringBuf, int claimIdx, TelemetrySlot slot) {
    ringBuf.putLong(claimIdx + (int) OFF_SEQ, slot.sequence);
    ringBuf.putLong(claimIdx + (int) OFF_TS, slot.timestampNs);
    ringBuf.putLong(claimIdx + (int) OFF_TRACE_HI, slot.traceIdHi);
    ringBuf.putLong(claimIdx + (int) OFF_TRACE_LO, slot.traceIdLo);
    ringBuf.putLong(claimIdx + (int) OFF_SPAN_ID, slot.spanId);
    ringBuf.putInt(claimIdx + (int) OFF_SERVICE_ID, slot.serviceId);
    ringBuf.putInt(claimIdx + (int) OFF_ENDPOINT_ID, slot.endpointId);
    ringBuf.putInt(claimIdx + (int) OFF_LATENCY_US, slot.latencyUs);
    ringBuf.putInt(claimIdx + (int) OFF_STATUS_FLAGS, slot.statusFlags);
    ringBuf.putInt(claimIdx + (int) OFF_PAYLOAD_BYTES, slot.payloadBytes);
    ringBuf.putInt(claimIdx + (int) OFF_PAYLOAD_TAG, slot.payloadTag);
  }

  private static void observeAgronaFixedSlot(DirectBuffer buf, int index, TelemetrySinkState sink) {
    long seq = buf.getLong(index + (int) OFF_SEQ);
    long ts = buf.getLong(index + (int) OFF_TS);
    long th = buf.getLong(index + (int) OFF_TRACE_HI);
    long tl = buf.getLong(index + (int) OFF_TRACE_LO);
    long span = buf.getLong(index + (int) OFF_SPAN_ID);
    int svc = buf.getInt(index + (int) OFF_SERVICE_ID);
    int ep = buf.getInt(index + (int) OFF_ENDPOINT_ID);
    int lat = buf.getInt(index + (int) OFF_LATENCY_US);
    int flags = buf.getInt(index + (int) OFF_STATUS_FLAGS);
    int pbytes = buf.getInt(index + (int) OFF_PAYLOAD_BYTES);
    int ptag = buf.getInt(index + (int) OFF_PAYLOAD_TAG);

    long h = seq * TelemetryEvent.GOLDEN_RATIO_64;
    h ^= ts;
    h ^= Long.rotateLeft(th, TelemetryEvent.TRACE_HI_ROTATE_LEFT);
    h ^= Long.rotateRight(tl, TelemetryEvent.TRACE_LO_ROTATE_RIGHT);
    h ^= span;
    h ^= ((long) svc << TelemetryEvent.WORD_32_SHIFT) | (ep & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^= ((long) lat << TelemetryEvent.WORD_32_SHIFT) | (flags & TelemetryEvent.UNSIGNED_INT_MASK);
    h ^=
        ((long) pbytes << TelemetryEvent.WORD_32_SHIFT) | (ptag & TelemetryEvent.UNSIGNED_INT_MASK);

    TelemetrySinkState.OffHeapObservation obs = sink.scratchObservation();
    obs.frameChecksum = h;
    obs.statusFlags = flags;
    obs.latencyUs = lat;
    obs.payloadBytes = pbytes;
    obs.recordTimestamp = false;
    sink.acceptOffHeap(obs);
  }

  /**
   * Benchmarks LMAX Disruptor 4.0.0 ({@code 1P -> C} broadcast fan-out) with {@code
   * BusySpinWaitStrategy} and pre-allocated {@link TelemetrySlot} entries.
   */
  public static BenchResult runDisruptor1P3C(DisruptorBenchConfig config) throws Exception {
    int capacity = config.capacity();
    int numConsumers = config.numConsumers();
    long totalEvents = config.totalEvents();
    int batchSize = config.batchSize();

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
    double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
    double mops = (totalEvents / EVENTS_PER_MILLION) / ((t1 - t0) / NANOS_PER_SECOND);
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
                            (msgTypeId, buf, index, length) ->
                                observeAgronaFixedSlot(buf, index, sink),
                            AGRONA_READ_BATCH_LIMIT);
                    if (read == 0) {
                      Thread.onSpinWait();
                    }
                  }
                  done.countDown();
                });

    final MutableDirectBuffer ringBuf = rb.buffer();
    final TelemetrySlot scratchSlot = new TelemetrySlot();
    final int fixedBytes = (int) FIXED_SLOT_BYTES;
    long expectedChecksum = 0L;
    long t0 = System.nanoTime();
    for (long seq = 0; seq < totalEvents; seq++) {
      scratchSlot.populateSynthetic(seq, t0);
      int claimIdx;
      while ((claimIdx = rb.tryClaim(AGRONA_TELEMETRY_MSG_TYPE_ID, fixedBytes)) <= 0) {
        Thread.onSpinWait();
      }
      writeAgronaFixedSlot(ringBuf, claimIdx, scratchSlot);
      rb.commit(claimIdx);
      expectedChecksum ^= scratchSlot.checksum();
    }
    done.await();
    long t1 = System.nanoTime();
    consumer.join();

    double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
    double mops = (totalEvents / EVENTS_PER_MILLION) / ((t1 - t0) / NANOS_PER_SECOND);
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
                            (msgTypeId, buf, index, length) ->
                                observeAgronaFixedSlot(buf, index, sink),
                            AGRONA_READ_BATCH_LIMIT);
                    if (read == 0) {
                      Thread.onSpinWait();
                    }
                  }
                  done.countDown();
                });

    long[] producerChecksums = new long[numProducers];
    Thread[] producers = new Thread[numProducers];
    final int fixedBytes = (int) FIXED_SLOT_BYTES;
    long tsBase = System.nanoTime();
    for (int p = 0; p < numProducers; p++) {
      final int pid = p;
      producers[p] =
          Thread.ofPlatform()
              .name("agrona-p" + pid)
              .start(
                  () -> {
                    TelemetrySlot scratchSlot = new TelemetrySlot();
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
                      scratchSlot.populateSynthetic(seq, tsBase);
                      int claimIdx;
                      while ((claimIdx = rb.tryClaim(AGRONA_TELEMETRY_MSG_TYPE_ID, fixedBytes))
                          <= 0) {
                        Thread.onSpinWait();
                      }
                      writeAgronaFixedSlot(ringBuf, claimIdx, scratchSlot);
                      rb.commit(claimIdx);
                      csum ^= scratchSlot.checksum();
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
    double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
    double mops = (totalEvents / EVENTS_PER_MILLION) / ((t1 - t0) / NANOS_PER_SECOND);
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
                    int drained = queue.drain(sink::accept, JCTOOLS_SPSC_DRAIN_LIMIT);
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

    double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
    double mops = (totalEvents / EVENTS_PER_MILLION) / ((t1 - t0) / NANOS_PER_SECOND);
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
  public static BenchResult runJctoolsMpmc(MpmcBenchConfig config) throws Exception {
    int capacity = config.capacity();
    int numProducers = config.numProducers();
    int numConsumers = config.numConsumers();
    long eventsPerProducer = config.eventsPerProducer();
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
                      int drained = queue.drain(sinks[cid]::accept, JCTOOLS_MPMC_DRAIN_LIMIT);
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
    double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
    double mops = (totalEvents / EVENTS_PER_MILLION) / ((t1 - t0) / NANOS_PER_SECOND);
    return new BenchResult(
        "JCTools 4.0 MpmcArrayQueue (" + numProducers + "P->" + numConsumers + "C)",
        totalEvents,
        ms,
        mops,
        actual,
        count == totalEvents && actual == expected);
  }
}
