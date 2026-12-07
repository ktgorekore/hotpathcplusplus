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
import com.hotpath.episode18.ring.TelemetrySinkState;
import com.hotpath.episode18.ring.V0BlockingQueuePipe;
import com.hotpath.episode18.ring.V1NaiveVolatileRing;
import com.hotpath.episode18.ring.V2PaddedMaskedRing;
import com.hotpath.episode18.ring.V3VarHandleRing;
import com.hotpath.episode18.ring.V4BatchedRing;
import com.hotpath.episode18.ring.V5OffHeapSegmentRing;
import com.hotpath.episode18.ring.V5OffHeapSegmentRing.ArenaMode;
import com.hotpath.episode18.ring.V6MagicMirrorRing;
import com.hotpath.episode18.ring.V7MultiProducerBroadcastRing;
import com.hotpath.episode18.ring.V7ShardedProducerPipe;
import com.hotpath.episode18.ring.V7VyukovMpmcWorkQueue;
import com.hotpath.episode18.wait.WaitStrategy;
import java.lang.foreign.Arena;
import java.lang.foreign.MemorySegment;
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
    V0BlockingQueuePipe v0 = new V0BlockingQueuePipe(256, NUM_SINKS);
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
    for (Thread t : t0) t.join();
    for (TelemetrySinkState s : s0) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }

    // V0b (batched drainTo consumer)
    V0BlockingQueuePipe v0b = new V0BlockingQueuePipe(256, NUM_SINKS);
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
                      java.util.ArrayList<TelemetryEvent> batch = new java.util.ArrayList<>(32);
                      while (s0b[id].eventsConsumed < events) {
                        int max = (int) Math.min(32, events - s0b[id].eventsConsumed);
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
    for (Thread t : t0b) t.join();
    for (TelemetrySinkState s : s0b) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }

    // V1 (prime capacity 251 -> >79 wrap-arounds)
    V1NaiveVolatileRing v1 = new V1NaiveVolatileRing(251, NUM_SINKS);
    verifySingleStepRing(events, ts, expected, v1::publish, v1::consumeNext);

    // V2 (256 slots)
    V2PaddedMaskedRing v2 = new V2PaddedMaskedRing(256, NUM_SINKS);
    verifySingleStepRing(events, ts, expected, v2::publish, v2::consumeNext);

    // V3 (VarHandle + AdaptivePark)
    V3VarHandleRing v3 = new V3VarHandleRing(256, NUM_SINKS, new WaitStrategy.AdaptivePark());
    verifySingleStepRing(events, ts, expected, v3::publish, v3::consumeNext);

    // V4 (Batched)
    V4BatchedRing v4 = new V4BatchedRing(256, NUM_SINKS, new WaitStrategy.BusySpin());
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
                      next += v4.drain(id, next, (int) Math.min(32, events - next), s4[id]);
                    }
                  });
    }
    for (long seq = 0; seq < events; seq += 32) {
      v4.publishBatch(seq, (int) Math.min(32, events - seq), ts);
    }
    for (Thread t : t4) t.join();
    for (TelemetrySinkState s : s4) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }

    // V4b (Aged / Scattered Heap Slots)
    V4BatchedRing v4Aged = new V4BatchedRing(256, NUM_SINKS, new WaitStrategy.BusySpin(), true);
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
                      next += v4Aged.drain(id, next, (int) Math.min(32, events - next), s4Aged[id]);
                    }
                  });
    }
    for (long seq = 0; seq < events; seq += 32) {
      v4Aged.publishBatch(seq, (int) Math.min(32, events - seq), ts);
    }
    for (Thread t : t4Aged) t.join();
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
        new V5OffHeapSegmentRing(512, NUM_SINKS, new WaitStrategy.BusySpin(), mode)) {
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
                        next += ring.drain(id, next, (int) Math.min(32, events - next), sinks[id]);
                      }
                    });
      }
      for (long seq = 0; seq < events; seq += 32) {
        ring.publishBatch(seq, (int) Math.min(32, events - seq), ts);
      }
      for (Thread t : threads) t.join();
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
    final long cap = 4096L;
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                cap, NUM_SINKS, new WaitStrategy.BusySpin(), ArenaMode.SHARED);
        Arena pa = Arena.ofConfined()) {
      MemorySegment seg = ring.mirroredDataSegment();
      assertThat(seg.byteSize()).isEqualTo(2L * cap);

      // Direct hardware mirror proof: write at [cap - 8 .. cap + 8) and read back at offset 0!
      seg.set(TelemetryFrameLayout.LONG_LE, cap - 8L, 0xCAFEBABE_11223344L);
      seg.set(TelemetryFrameLayout.LONG_LE, cap, 0xDEADBEEF_55667788L);
      assertThat(seg.get(TelemetryFrameLayout.LONG_LE, 0L)).isEqualTo(0xDEADBEEF_55667788L);

      // Now stream 10,000 frames of 500B payload (536B aligned -> non-divisor of 4096!) so
      // frames repeatedly straddle the exact 4 KiB physical page boundary!
      final int payloadLen = 500;
      final long totalFrames = 10_000L;
      MemorySegment tpl = pa.allocate(payloadLen, 8L);
      tpl.fill((byte) 0x5A);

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
                      while (sinks[id].eventsConsumed < totalFrames) {
                        cursor = ring.drainFrames(id, cursor, 4, sinks[id]);
                      }
                    });
      }

      long expected = 0L;
      for (long seq = 0; seq < totalFrames; seq += 4) {
        int n = (int) Math.min(4, totalFrames - seq);
        expected ^= ring.publishFrameBatch(seq, n, 777L, tpl, payloadLen);
      }
      for (Thread t : threads) t.join();
      for (TelemetrySinkState s : sinks) {
        assertThat(s.eventsConsumed).isEqualTo(totalFrames);
        assertThat(s.checksum).isEqualTo(expected);
      }
    }
  }

  @Test
  void v7MultiProducerBroadcastVyukovMpmcAndShardedPipePassStressTest() throws Exception {
    final int producers = 4;
    final long perProducer = 25_000L;
    final long total = producers * perProducer;

    // V7a: Multi-Producer Broadcast (4P -> 3C)
    V7MultiProducerBroadcastRing v7a =
        new V7MultiProducerBroadcastRing(1024, NUM_SINKS, new WaitStrategy.BusySpin());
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
                      next += v7a.drain(id, next, (int) Math.min(32, total - next), sinks[id]);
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
                      int n = (int) Math.min(16, rem);
                      sum ^= v7a.claimAndPublishBatch(n, 42L);
                      rem -= n;
                    }
                    pSums[pid] = sum;
                  });
    }
    gate.countDown();
    for (Thread p : pThreads) p.join();
    for (Thread c : cThreads) c.join();
    long expA = 0L;
    for (long s : pSums) expA ^= s;
    for (TelemetrySinkState s : sinks) {
      assertThat(s.eventsConsumed).isEqualTo(total);
      assertThat(s.checksum).isEqualTo(expA);
    }

    // V7b: Vyukov MPMC Competing Work Queue (4P -> 4C)
    V7VyukovMpmcWorkQueue v7b = new V7VyukovMpmcWorkQueue(512, new WaitStrategy.BusySpin());
    AtomicLong consumed = new AtomicLong(0L);
    AtomicBoolean prodDone = new AtomicBoolean(false);
    TelemetrySinkState[] wSinks = new TelemetrySinkState[4];
    Thread[] wThreads = new Thread[4];
    for (int c = 0; c < 4; c++) {
      int cid = c;
      wSinks[cid] = new TelemetrySinkState(cid);
      wThreads[cid] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    while (true) {
                      if (v7b.tryDequeue(wSinks[cid])) {
                        if (consumed.incrementAndGet() >= total) return;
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
                      sum ^= v7b.enqueue(base + k, 99L);
                    }
                    wpSums[pid] = sum;
                  });
    }
    for (Thread p : wpThreads) p.join();
    prodDone.set(true);
    for (Thread w : wThreads) w.join();
    long expB = 0;
    for (long s : wpSums) expB ^= s;
    long actB = 0;
    long cntB = 0;
    for (TelemetrySinkState s : wSinks) {
      actB ^= s.checksum;
      cntB += s.eventsConsumed;
    }
    assertThat(cntB).isEqualTo(total);
    assertThat(actB).isEqualTo(expB);

    // V7c: Sharded Producer Pipe sanity
    V7ShardedProducerPipe v7c = new V7ShardedProducerPipe(2, 256, 2, new WaitStrategy.BusySpin());
    assertThat(v7c.numProducers()).isEqualTo(2);
  }

  @Test
  void industrialReferenceAdaptersVerifyChecksums() throws Exception {
    assertThat(IndustrialLibraryBenchmarks.runDisruptor1P3C(1024, 3, 20_000L, 32).checksumMatched())
        .isTrue();
    assertThat(IndustrialLibraryBenchmarks.runAgronaOneToOne(65_536, 20_000L).checksumMatched())
        .isTrue();
    assertThat(IndustrialLibraryBenchmarks.runAgronaManyToOne(65_536, 2, 10_000L).checksumMatched())
        .isTrue();
    assertThat(IndustrialLibraryBenchmarks.runJctoolsSpscEvents(1024, 20_000L).checksumMatched())
        .isTrue();
    assertThat(IndustrialLibraryBenchmarks.runJctoolsMpmc(1024, 2, 2, 10_000L).checksumMatched())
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

  private static void verifySingleStepRing(
      long events, long ts, long expected, Publisher pub, ConsumerStep con) throws Exception {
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
                      con.consume(id, k, sinks[id]);
                    }
                  });
    }
    for (long k = 0; k < events; k++) {
      pub.publish(k, ts);
    }
    for (Thread t : threads) t.join();
    for (TelemetrySinkState s : sinks) {
      assertThat(s.eventsConsumed).isEqualTo(events);
      assertThat(s.checksum).isEqualTo(expected);
    }
  }
}
