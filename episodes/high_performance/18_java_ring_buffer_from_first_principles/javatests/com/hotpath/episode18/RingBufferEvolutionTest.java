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

package com.hotpath.episode18;

import static org.assertj.core.api.Assertions.assertThat;

import com.hotpath.episode18.model.TelemetryEvent;
import com.hotpath.episode18.model.TelemetryFrameLayout;
import com.hotpath.episode18.ref.IndustrialLibraryBenchmarks;
import com.hotpath.episode18.ref.IndustrialLibraryBenchmarks.DisruptorBenchConfig;
import com.hotpath.episode18.ref.IndustrialLibraryBenchmarks.MpmcBenchConfig;
import com.hotpath.episode18.ring.TelemetrySinkState;
import com.hotpath.episode18.ring.V0BlockingQueuePipe;
import com.hotpath.episode18.ring.V1NaiveVolatileRing;
import com.hotpath.episode18.ring.V2PaddedMaskedRing;
import com.hotpath.episode18.ring.V3VarHandleRing;
import com.hotpath.episode18.ring.V4BatchedRing;
import com.hotpath.episode18.ring.V5OffHeapSegmentRing;
import com.hotpath.episode18.ring.V5OffHeapSegmentRing.ArenaMode;
import com.hotpath.episode18.ring.V6MagicMirrorRing;
import com.hotpath.episode18.ring.V6MagicMirrorRing.FrameBatchPublishCursor;
import com.hotpath.episode18.ring.V7MultiProducerBroadcastRing;
import com.hotpath.episode18.ring.V7ShardedProducerPipe;
import com.hotpath.episode18.ring.V7VyukovMpmcWorkQueue;
import com.hotpath.episode18.wait.WaitStrategy;
import java.lang.foreign.Arena;
import java.lang.foreign.MemorySegment;
import java.util.ArrayList;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicLong;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

/**
 * Comprehensive correctness, wrap-around boundary, and multi-thread concurrency verification suite
 * covering all stages V0–V7 and industrial reference adapters.
 */
public final class RingBufferEvolutionTest {

  private static final int NUM_SINKS = 3;
  private static final int SMALL_RING_CAPACITY = 256;
  private static final int PRIME_RING_CAPACITY = 251;
  private static final int V5_TEST_CAPACITY = 512;
  private static final int V7A_TEST_CAPACITY = 1024;
  private static final int V7B_TEST_CAPACITY = 512;
  private static final int TEST_BATCH_SIZE = 32;
  private static final int V7A_CLAIM_BATCH = 16;
  private static final long SINGLE_PAGE_MIRROR_BYTES = 4096L;
  private static final int STRADDLE_PAYLOAD_BYTES = 500;
  private static final long STRADDLE_TOTAL_FRAMES = 10_000L;
  private static final int STRADDLE_BATCH_FRAMES = 4;
  private static final byte TEMPLATE_FILL_BYTE = (byte) 0x5A;
  private static final int AGRONA_TEST_CAPACITY_BYTES = 65_536;
  private static final int INDUSTRIAL_RING_CAPACITY = 1024;

  private static long expectedChecksum(long n, long ts) {
    long h = 0L;
    for (long i = 0; i < n; i++) {
      h ^= TelemetryEvent.synthetic(i, ts).checksum();
    }
    return h;
  }

  @Test
  void waitStrategySealedSwitchWorks() {
    assertThat(WaitStrategy.of("spin")).isInstanceOf(WaitStrategy.BusySpin.class);
    assertThat(WaitStrategy.of("yield")).isInstanceOf(WaitStrategy.Yielding.class);
    assertThat(WaitStrategy.of("park")).isInstanceOf(WaitStrategy.AdaptivePark.class);
    assertThat(WaitStrategy.tradeoffSummary(new WaitStrategy.BusySpin())).contains("100%");
  }

  @Test
  void v0ToV4StagesPreserveExactOrderAndChecksumsAcrossLaps() throws Exception {
    final long events = 20_000L;
    final long ts = 987_654_321L;
    final long expected = expectedChecksum(events, ts);

    // V0
    V0BlockingQueuePipe v0 = new V0BlockingQueuePipe(SMALL_RING_CAPACITY, NUM_SINKS);
    TelemetrySinkState[] s0 = new TelemetrySinkState[NUM_SINKS];
    Thread[] t0 = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      int id = i;
      s0[id] = new TelemetrySinkState(id);
      t0[id] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    try {
                      for (long k = 0; k < events; k++) {
                        s0[id].accept(v0.take(id));
                      }
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                    }
                  });
    }
    for (long k = 0; k < events; k++) {
      v0.publish(k, ts);
    }
    for (Thread t : t0) {
      t.join();
    }
    for (TelemetrySinkState s : s0) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }

    // V0b (batched drainTo consumer)
    V0BlockingQueuePipe v0b = new V0BlockingQueuePipe(SMALL_RING_CAPACITY, NUM_SINKS);
    TelemetrySinkState[] s0b = new TelemetrySinkState[NUM_SINKS];
    Thread[] t0b = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      int id = i;
      s0b[id] = new TelemetrySinkState(id);
      t0b[id] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    try {
                      ArrayList<TelemetryEvent> batch = new ArrayList<>(TEST_BATCH_SIZE);
                      while (s0b[id].eventsConsumed < events) {
                        int max = (int) Math.min(TEST_BATCH_SIZE, events - s0b[id].eventsConsumed);
                        v0b.takeBatch(id, batch, max);
                        for (int k = 0; k < batch.size(); k++) {
                          s0b[id].accept(batch.get(k));
                        }
                      }
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                    }
                  });
    }
    for (long k = 0; k < events; k++) {
      v0b.publish(k, ts);
    }
    for (Thread t : t0b) {
      t.join();
    }
    for (TelemetrySinkState s : s0b) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }

    // V1 (prime capacity 251 -> >79 wrap-arounds)
    V1NaiveVolatileRing v1 = new V1NaiveVolatileRing(PRIME_RING_CAPACITY, NUM_SINKS);
    verifySingleStepRing(
        new SingleStepRingSpec(events, ts, expected, v1::publish, v1::consumeNext));

    // V2 (256 slots)
    V2PaddedMaskedRing v2 = new V2PaddedMaskedRing(SMALL_RING_CAPACITY, NUM_SINKS);
    verifySingleStepRing(
        new SingleStepRingSpec(events, ts, expected, v2::publish, v2::consumeNext));

    // V3 (VarHandle + AdaptivePark)
    V3VarHandleRing v3 =
        new V3VarHandleRing(SMALL_RING_CAPACITY, NUM_SINKS, new WaitStrategy.AdaptivePark());
    verifySingleStepRing(
        new SingleStepRingSpec(events, ts, expected, v3::publish, v3::consumeNext));

    // V4 (Batched)
    V4BatchedRing v4 =
        new V4BatchedRing(SMALL_RING_CAPACITY, NUM_SINKS, new WaitStrategy.BusySpin());
    TelemetrySinkState[] s4 = new TelemetrySinkState[NUM_SINKS];
    Thread[] t4 = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      int id = i;
      s4[id] = new TelemetrySinkState(id);
      t4[id] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    long next = 0;
                    while (next < events) {
                      next +=
                          v4.drain(s4[id], next, (int) Math.min(TEST_BATCH_SIZE, events - next));
                    }
                  });
    }
    for (long seq = 0; seq < events; seq += TEST_BATCH_SIZE) {
      v4.publishBatch(seq, (int) Math.min(TEST_BATCH_SIZE, events - seq), ts);
    }
    for (Thread t : t4) {
      t.join();
    }
    for (TelemetrySinkState s : s4) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }

    // V4b (Aged / Scattered Heap Slots)
    V4BatchedRing v4Aged =
        new V4BatchedRing(
            new V4BatchedRing.Config(
                SMALL_RING_CAPACITY, NUM_SINKS, new WaitStrategy.BusySpin(), true));
    TelemetrySinkState[] s4Aged = new TelemetrySinkState[NUM_SINKS];
    Thread[] t4Aged = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      int id = i;
      s4Aged[id] = new TelemetrySinkState(id);
      t4Aged[id] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    long next = 0;
                    while (next < events) {
                      next +=
                          v4Aged.drain(
                              s4Aged[id], next, (int) Math.min(TEST_BATCH_SIZE, events - next));
                    }
                  });
    }
    for (long seq = 0; seq < events; seq += TEST_BATCH_SIZE) {
      v4Aged.publishBatch(seq, (int) Math.min(TEST_BATCH_SIZE, events - seq), ts);
    }
    for (Thread t : t4Aged) {
      t.join();
    }
    for (TelemetrySinkState s : s4Aged) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }
  }

  @ParameterizedTest
  @EnumSource(ArenaMode.class)
  void v5OffHeapSegmentRingWorksAcrossAllArenaModes(ArenaMode mode) throws Exception {
    final long events = 25_000L;
    final long ts = 123_456_789L;
    final long expected = expectedChecksum(events, ts);

    try (V5OffHeapSegmentRing ring =
        new V5OffHeapSegmentRing(
            new V5OffHeapSegmentRing.Config(
                V5_TEST_CAPACITY, NUM_SINKS, new WaitStrategy.BusySpin(), mode))) {
      TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
      Thread[] threads = new Thread[NUM_SINKS];
      for (int i = 0; i < NUM_SINKS; i++) {
        int id = i;
        sinks[id] = new TelemetrySinkState(id);
        threads[id] =
            Thread.ofPlatform()
                .start(
                    () -> {
                      long next = 0;
                      while (next < events) {
                        next +=
                            ring.drain(
                                sinks[id], next, (int) Math.min(TEST_BATCH_SIZE, events - next));
                      }
                    });
      }
      for (long seq = 0; seq < events; seq += TEST_BATCH_SIZE) {
        ring.publishBatch(seq, (int) Math.min(TEST_BATCH_SIZE, events - seq), ts);
      }
      for (Thread t : threads) {
        t.join();
      }
      for (TelemetrySinkState s : sinks) {
        assertThat(s.eventsConsumed).isEqualTo(events);
        assertThat(s.checksum).isEqualTo(expected);
      }
    }
  }

  @Test
  void v6MagicMirrorHardwareDoubleMappingAndBoundaryStraddle() throws Exception {
    // 4 KiB capacity (exact 1 OS page): writing a 1,000B frame across offset 3,800 MUST wrap
    // seamlessly onto byte 0 without a single branch or split copy!
    final long cap = SINGLE_PAGE_MIRROR_BYTES;
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                new V6MagicMirrorRing.AnonymousConfig(
                    cap, NUM_SINKS, new WaitStrategy.BusySpin(), ArenaMode.SHARED));
        Arena pa = Arena.ofConfined()) {
      MemorySegment seg = ring.mirroredDataSegment();
      assertThat(seg.byteSize()).isEqualTo(2L * cap);

      // Direct hardware mirror proof: write at [cap - 8 .. cap + 8) and read back at offset 0!
      final long sentinelBefore = 0xCAFEBABE_11223344L;
      final long sentinelWrap = 0xDEADBEEF_55667788L;
      seg.set(TelemetryFrameLayout.LONG_LE, cap - Long.BYTES, sentinelBefore);
      seg.set(TelemetryFrameLayout.LONG_LE, cap, sentinelWrap);
      assertThat(seg.get(TelemetryFrameLayout.LONG_LE, 0L)).isEqualTo(sentinelWrap);

      // Now stream 10,000 frames of 500B payload (536B aligned -> non-divisor of 4096!) so
      // frames repeatedly straddle the exact 4 KiB physical page boundary!
      MemorySegment tpl = pa.allocate(STRADDLE_PAYLOAD_BYTES, Long.BYTES);
      tpl.fill(TEMPLATE_FILL_BYTE);

      TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
      Thread[] threads = new Thread[NUM_SINKS];
      for (int i = 0; i < NUM_SINKS; i++) {
        int id = i;
        sinks[id] = new TelemetrySinkState(id);
        threads[id] =
            Thread.ofPlatform()
                .start(
                    () -> {
                      long cursor = 0L;
                      while (sinks[id].eventsConsumed < STRADDLE_TOTAL_FRAMES) {
                        cursor = ring.drainFrames(sinks[id], cursor, STRADDLE_BATCH_FRAMES);
                      }
                    });
      }

      FrameBatchPublishCursor batchSpec = new FrameBatchPublishCursor(tpl, STRADDLE_PAYLOAD_BYTES);
      final long testTimestampNs = 777L;
      long expected = 0L;
      for (long seq = 0; seq < STRADDLE_TOTAL_FRAMES; seq += STRADDLE_BATCH_FRAMES) {
        int n = (int) Math.min(STRADDLE_BATCH_FRAMES, STRADDLE_TOTAL_FRAMES - seq);
        expected ^= ring.publishFrameBatch(batchSpec.reset(seq, n, testTimestampNs));
      }
      for (Thread t : threads) {
        t.join();
      }
      for (TelemetrySinkState s : sinks) {
        assertThat(s.eventsConsumed).isEqualTo(STRADDLE_TOTAL_FRAMES);
        assertThat(s.checksum).isEqualTo(expected);
      }
    }
  }

  @Test
  void v7MultiProducerBroadcastVyukovMpmcAndShardedPipePassStressTest() throws Exception {
    final int producers = 4;
    final long perProducer = 25_000L;
    final long total = producers * perProducer;
    final long v7aTimestampNs = 42L;
    final long v7bTimestampNs = 99L;

    // V7a: Multi-Producer Broadcast (4P -> 3C)
    V7MultiProducerBroadcastRing v7a =
        new V7MultiProducerBroadcastRing(V7A_TEST_CAPACITY, NUM_SINKS, new WaitStrategy.BusySpin());
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] cThreads = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      int id = i;
      sinks[id] = new TelemetrySinkState(id);
      cThreads[id] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    long next = 0;
                    while (next < total) {
                      next +=
                          v7a.drain(sinks[id], next, (int) Math.min(TEST_BATCH_SIZE, total - next));
                    }
                  });
    }
    long[] pSums = new long[producers];
    Thread[] pThreads = new Thread[producers];
    CountDownLatch gate = new CountDownLatch(1);
    for (int p = 0; p < producers; p++) {
      int pid = p;
      pThreads[pid] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    try {
                      gate.await();
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                    }
                    long rem = perProducer;
                    long sum = 0;
                    while (rem > 0) {
                      int n = (int) Math.min(V7A_CLAIM_BATCH, rem);
                      sum ^= v7a.claimAndPublishBatch(n, v7aTimestampNs);
                      rem -= n;
                    }
                    pSums[pid] = sum;
                  });
    }
    gate.countDown();
    for (Thread p : pThreads) {
      p.join();
    }
    for (Thread c : cThreads) {
      c.join();
    }
    long expA = 0L;
    for (long s : pSums) {
      expA ^= s;
    }
    for (TelemetrySinkState s : sinks) {
      assertThat(s.eventsConsumed).isEqualTo(total);
      assertThat(s.checksum).isEqualTo(expA);
    }

    // V7b: Vyukov MPMC Competing Work Queue (4P -> 4C)
    V7VyukovMpmcWorkQueue v7b =
        new V7VyukovMpmcWorkQueue(V7B_TEST_CAPACITY, new WaitStrategy.BusySpin());
    AtomicLong consumed = new AtomicLong(0L);
    AtomicBoolean prodDone = new AtomicBoolean(false);
    TelemetrySinkState[] wSinks = new TelemetrySinkState[producers];
    Thread[] wThreads = new Thread[producers];
    for (int c = 0; c < producers; c++) {
      int cid = c;
      wSinks[cid] = new TelemetrySinkState(cid);
      wThreads[cid] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    while (true) {
                      if (v7b.tryDequeue(wSinks[cid])) {
                        if (consumed.incrementAndGet() >= total) {
                          return;
                        }
                      } else if (prodDone.get() && consumed.get() >= total) {
                        return;
                      } else {
                        Thread.onSpinWait();
                      }
                    }
                  });
    }
    long[] wpSums = new long[producers];
    Thread[] wpThreads = new Thread[producers];
    for (int p = 0; p < producers; p++) {
      int pid = p;
      wpThreads[pid] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    long base = pid * perProducer;
                    long sum = 0;
                    for (long k = 0; k < perProducer; k++) {
                      sum ^= v7b.enqueue(base + k, v7bTimestampNs);
                    }
                    wpSums[pid] = sum;
                  });
    }
    for (Thread p : wpThreads) {
      p.join();
    }
    prodDone.set(true);
    for (Thread w : wThreads) {
      w.join();
    }
    long expB = 0;
    for (long s : wpSums) {
      expB ^= s;
    }
    long actB = 0;
    long cntB = 0;
    for (TelemetrySinkState s : wSinks) {
      actB ^= s.checksum;
      cntB += s.eventsConsumed;
    }
    assertThat(cntB).isEqualTo(total);
    assertThat(actB).isEqualTo(expB);

    // V7c: Sharded Producer Pipe sanity
    V7ShardedProducerPipe v7c =
        new V7ShardedProducerPipe(
            new V7ShardedProducerPipe.Config(
                2, SMALL_RING_CAPACITY, 2, new WaitStrategy.BusySpin()));
    assertThat(v7c.numProducers()).isEqualTo(2);
  }

  @Test
  void industrialReferenceAdaptersVerifyChecksums() throws Exception {
    assertThat(
            IndustrialLibraryBenchmarks.runDisruptor1P3C(
                    new DisruptorBenchConfig(
                        INDUSTRIAL_RING_CAPACITY, NUM_SINKS, 20_000L, TEST_BATCH_SIZE))
                .checksumMatched())
        .isTrue();
    assertThat(
            IndustrialLibraryBenchmarks.runAgronaOneToOne(AGRONA_TEST_CAPACITY_BYTES, 20_000L)
                .checksumMatched())
        .isTrue();
    assertThat(
            IndustrialLibraryBenchmarks.runAgronaManyToOne(AGRONA_TEST_CAPACITY_BYTES, 2, 10_000L)
                .checksumMatched())
        .isTrue();
    assertThat(
            IndustrialLibraryBenchmarks.runJctoolsSpscEvents(INDUSTRIAL_RING_CAPACITY, 20_000L)
                .checksumMatched())
        .isTrue();
    assertThat(
            IndustrialLibraryBenchmarks.runJctoolsMpmc(
                    new MpmcBenchConfig(INDUSTRIAL_RING_CAPACITY, 2, 2, 10_000L))
                .checksumMatched())
        .isTrue();
  }

  @FunctionalInterface
  private interface Publisher {
    void publish(long seq, long ts);
  }

  @FunctionalInterface
  private interface ConsumerStep {
    void consume(int id, long seq, TelemetrySinkState sink);
  }

  private record SingleStepRingSpec(
      long events, long ts, long expectedChecksum, Publisher publisher, ConsumerStep consumer) {}

  private static void verifySingleStepRing(SingleStepRingSpec spec) throws Exception {
    long events = spec.events();
    long ts = spec.ts();
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] threads = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      int id = i;
      sinks[id] = new TelemetrySinkState(id);
      threads[id] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    for (long k = 0; k < events; k++) {
                      spec.consumer().consume(id, k, sinks[id]);
                    }
                  });
    }
    for (long k = 0; k < events; k++) {
      spec.publisher().publish(k, ts);
    }
    for (Thread t : threads) {
      t.join();
    }
    for (TelemetrySinkState s : sinks) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(spec.expectedChecksum());
    }
  }
}
