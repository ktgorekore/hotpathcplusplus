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

package com.hotpath.episode18.bench;

import com.hotpath.episode18.model.TelemetryEvent;
import com.hotpath.episode18.model.TelemetryFrameLayout;
import com.hotpath.episode18.model.TelemetrySlot;
import com.hotpath.episode18.ref.IndustrialLibraryBenchmarks;
import com.hotpath.episode18.ring.PaddedSequence;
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
import java.lang.management.GarbageCollectorMXBean;
import java.lang.management.ManagementFactory;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicLong;
import java.util.concurrent.atomic.AtomicLongArray;
import org.HdrHistogram.Histogram;

/**
 * Bare-metal Java 25 LTS Forensic Harness for Episode 18.
 *
 * <p>Executes every stage of our first-principles ring buffer build ladder ({@code V0 -> V7}),
 * Arena liveness audits ({@code SHARED / AUTO / GLOBAL}), variable-length Magic-Mirror framing
 * ({@code 64B / 512B / 4096B / 8192B}), battle-tested library anchors (Disruptor, Agrona, JCTools),
 * coordinated-omission-corrected latency histograms ({@link Histogram}), cold-vs-warm JIT curves,
 * and cross-process POSIX shared-memory IPC producer/consumer modes!
 *
 * <p>Usage: {@code --mode=all|progression|arena|magic_mirror|mpmc|industrial|latency|cold_vs_warm|
 * ipc_producer|ipc_consumer [--events=N] [--shm=/hotpath_ep18_ipc] [--payload=512] [--sinks=1]}
 */
public final class JavaRingForensics {

  private static final int RING_SLOTS = 65_536; // 65,536 * 64B = 4 MiB
  private static final long MIRROR_CAPACITY_BYTES = 4L * 1024L * 1024L; // 4 MiB (1024 x 4KiB pages)
  private static final int NUM_SINKS = 3; // AlertEngine, MetricsRollup, BatchArchiver
  private static final int DEFAULT_BATCH = 64;

  private JavaRingForensics() {}

  public static void main(String[] args) throws Exception {
    Locale.setDefault(Locale.US);
    String mode = argValue(args, "--mode", "all");
    long events = Long.parseLong(argValue(args, "--events", "10000000"));
    String shmName = argValue(args, "--shm", "/hotpath_ep18_ipc");
    int payloadBytes = Integer.parseInt(argValue(args, "--payload", "512"));
    int ipcSinks = Integer.parseInt(argValue(args, "--sinks", "1"));
    int batchSize = Integer.parseInt(argValue(args, "--batch", String.valueOf(DEFAULT_BATCH)));
    String stage = argValue(args, "--stage", "v6");
    String arenaArg = argValue(args, "--arena", "AUTO");

    System.out.printf(
        "=== Episode 18 Java %s Bare-Metal Forensic Harness (mode=%s, events=%,d) ===%n",
        System.getProperty("java.version"), mode, events);

    switch (mode) {
      case "single" -> runSingleIsolatedStage(stage, events, batchSize);
      case "arena_single" -> {
        ArenaMode am = ArenaMode.valueOf(arenaArg.toUpperCase(Locale.ROOT));
        runStageV5(1_000_000L, batchSize, am);
        printStageResult(runStageV5(events, batchSize, am));
      }
      case "progression" -> runProgressionLadder(events, batchSize);
      case "ablation" -> runV1ToV2Ablation(Math.min(events, 8_000_000L));
      case "arena" -> runArenaScopeAudit(events, batchSize);
      case "magic_mirror" -> runMagicMirrorPayloads(events, batchSize);
      case "mpmc" -> runMultiProducerScaling(events / 2L);
      case "industrial" -> runIndustrialAnchors(events, batchSize);
      case "latency" -> runPacedLatencyComparison();
      case "cold_vs_warm" -> runColdVsWarmAudit();
      case "ipc_producer" -> runIpcProducer(shmName, events, payloadBytes, ipcSinks, batchSize);
      case "ipc_consumer" -> runIpcConsumer(shmName, batchSize);
      case "all" -> {
        runColdVsWarmAudit();
        runProgressionLadder(events, batchSize);
        runV1ToV2Ablation(Math.min(events, 6_000_000L));
        runArenaScopeAudit(events, batchSize);
        runMagicMirrorPayloads(Math.min(events, 5_000_000L), batchSize);
        runIndustrialAnchors(events, batchSize);
        runPacedLatencyComparison();
      }
      default -> throw new IllegalArgumentException("Unknown mode: " + mode);
    }
  }

  private static void runSingleIsolatedStage(String stage, long events, int batchSize)
      throws Exception {
    StageMetric m =
        switch (stage.toLowerCase()) {
          case "v0" -> {
            runStageV0(Math.min(200_000L, events));
            yield runStageV0(events);
          }
          case "v0b" -> {
            runStageV0Batched(Math.min(200_000L, events), batchSize);
            yield runStageV0Batched(events, batchSize);
          }
          case "v1" -> {
            runStageV1(Math.min(250_000L, events));
            yield runStageV1(events);
          }
          case "v2" -> {
            runStageV2(500_000L);
            yield runStageV2(events);
          }
          case "v3" -> {
            runStageV3(500_000L, new WaitStrategy.BusySpin());
            yield runStageV3(events, new WaitStrategy.BusySpin());
          }
          case "v4" -> {
            runStageV4(1_000_000L, batchSize, false);
            yield runStageV4(events, batchSize, false);
          }
          case "v4_aged" -> {
            runStageV4(1_000_000L, batchSize, true);
            yield runStageV4(events, batchSize, true);
          }
          case "v5" -> {
            runStageV5(1_000_000L, batchSize, ArenaMode.AUTO);
            yield runStageV5(events, batchSize, ArenaMode.AUTO);
          }
          case "v6" -> {
            runStageV6(1_000_000L, batchSize, 32, ArenaMode.AUTO);
            yield runStageV6(events, batchSize, 32, ArenaMode.AUTO);
          }
          default -> throw new IllegalArgumentException("Unknown stage: " + stage);
        };
    printStageResult(m);
  }

  // ---------------------------------------------------------------------------
  // 1. Progressive Build Ladder (V0 -> V6, 1 Producer -> 3 Telemetry Sinks)
  // ---------------------------------------------------------------------------

  private static void runProgressionLadder(long events, int batchSize) throws Exception {
    System.out.println("\n--- [1] Progressive Build Ladder (1 Producer -> 3 Telemetry Sinks) ---");
    System.out.printf(
        "%-46s | %10s | %10s | %8s | %8s | %s%n",
        "Stage", "Time (ms)", "M events/s", "GC #", "GC (ms)", "Checksum");
    System.out.println("-".repeat(108));

    // V0 runs fewer events so it completes in seconds rather than minutes while remaining accurate
    long v0Events = Math.min(events, 2_000_000L);
    runStageV0(Math.min(200_000L, v0Events)); // Warmup
    printStageResult(runStageV0(v0Events));

    runStageV0Batched(Math.min(200_000L, v0Events), batchSize); // Fair drainTo(64) check!
    printStageResult(runStageV0Batched(v0Events, batchSize));

    long v1Events = Math.min(events, 4_000_000L);
    runStageV1(Math.min(250_000L, v1Events)); // Warmup
    printStageResult(runStageV1(v1Events));

    runStageV2(500_000L);
    printStageResult(runStageV2(events));

    runStageV3(500_000L, new WaitStrategy.BusySpin());
    printStageResult(runStageV3(events, new WaitStrategy.BusySpin()));

    // Also show AdaptivePark trade-off on V3
    runStageV3(500_000L, new WaitStrategy.AdaptivePark());
    printStageResult(runStageV3(events, new WaitStrategy.AdaptivePark()));

    runStageV4(1_000_000L, batchSize, false);
    printStageResult(runStageV4(events, batchSize, false));

    // Realistic Aged/Scattered Heap check on V4 (defeats artificial fresh-TLAB contiguity!)
    runStageV4(1_000_000L, batchSize, true);
    printStageResult(runStageV4(events, batchSize, true));

    runStageV5(1_000_000L, batchSize, ArenaMode.AUTO);
    printStageResult(runStageV5(events, batchSize, ArenaMode.AUTO));

    runStageV6(1_000_000L, batchSize, 32, ArenaMode.AUTO); // 32B header + 32B payload = 64B frame!
    printStageResult(runStageV6(events, batchSize, 32, ArenaMode.AUTO));
  }

  private record StageMetric(
      String name,
      double elapsedMs,
      double mEventsPerSec,
      long gcCount,
      long gcTimeMs,
      boolean checksumOk,
      long checksum) {}

  private static void printStageResult(StageMetric m) {
    System.out.printf(
        "%-46s | %10.2f | %10.2f | %8d | %8d | %s (0x%016x)%n",
        m.name(),
        m.elapsedMs(),
        m.mEventsPerSec(),
        m.gcCount(),
        m.gcTimeMs(),
        m.checksumOk() ? "PASS" : "FAIL",
        m.checksum());
  }

  private static StageMetric runStageV0(long totalEvents) throws Exception {
    V0BlockingQueuePipe pipe = new V0BlockingQueuePipe(RING_SLOTS, NUM_SINKS);
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v0-c" + id)
              .start(
                  () -> {
                    try {
                      for (long s = 0; s < totalEvents; s++) {
                        sinks[id].accept(pipe.take(id));
                      }
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                    }
                  });
    }
    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    long expected = 0L;
    for (long s = 0; s < totalEvents; s++) {
      pipe.publish(s, t0);
      expected ^= TelemetryEvent.synthetic(s, t0).checksum();
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();
    return makeMetric(
        "V0: ArrayBlockingQueue (3x queues + new)", totalEvents, t0, t1, gc0, gc1, sinks, expected);
  }

  private static StageMetric runStageV0Batched(long totalEvents, int batchSize) throws Exception {
    V0BlockingQueuePipe pipe = new V0BlockingQueuePipe(RING_SLOTS, NUM_SINKS);
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v0b-c" + id)
              .start(
                  () -> {
                    try {
                      ArrayList<TelemetryEvent> batch = new ArrayList<>(batchSize);
                      while (sinks[id].eventsConsumed < totalEvents) {
                        int max = (int) Math.min(batchSize, totalEvents - sinks[id].eventsConsumed);
                        pipe.takeBatch(id, batch, max);
                        for (int k = 0; k < batch.size(); k++) {
                          sinks[id].accept(batch.get(k));
                        }
                      }
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                    }
                  });
    }
    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    long expected = 0L;
    for (long s = 0; s < totalEvents; s++) {
      pipe.publish(s, t0);
      expected ^= TelemetryEvent.synthetic(s, t0).checksum();
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();
    return makeMetric(
        "V0b: ArrayBlockingQueue (drainTo=" + batchSize + " + new)",
        totalEvents,
        t0,
        t1,
        gc0,
        gc1,
        sinks,
        expected);
  }

  private static StageMetric runStageV1(long totalEvents) throws Exception {
    // Non-power-of-two capacity (65,521 prime) exposes x86 idiv in V1!
    V1NaiveVolatileRing ring = new V1NaiveVolatileRing(65_521, NUM_SINKS);
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v1-c" + id)
              .start(
                  () -> {
                    for (long s = 0; s < totalEvents; s++) {
                      ring.consumeNext(id, s, sinks[id]);
                    }
                  });
    }
    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    for (long s = 0; s < totalEvents; s++) {
      ring.publish(s, t0);
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();
    return makeMetric(
        "V1: Pre-alloc Ring (volatile + false sharing)",
        totalEvents,
        t0,
        t1,
        gc0,
        gc1,
        sinks,
        expectedSyntheticChecksum(totalEvents, t0));
  }

  private static StageMetric runStageV2(long totalEvents) throws Exception {
    V2PaddedMaskedRing ring = new V2PaddedMaskedRing(RING_SLOTS, NUM_SINKS);
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v2-c" + id)
              .start(
                  () -> {
                    for (long s = 0; s < totalEvents; s++) {
                      ring.consumeNext(id, s, sinks[id]);
                    }
                  });
    }
    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    for (long s = 0; s < totalEvents; s++) {
      ring.publish(s, t0);
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();
    return makeMetric(
        "V2: 128B Pad + Bitmask + Cached Min (volatile)",
        totalEvents,
        t0,
        t1,
        gc0,
        gc1,
        sinks,
        expectedSyntheticChecksum(totalEvents, t0));
  }

  private static StageMetric runStageV3(long totalEvents, WaitStrategy ws) throws Exception {
    V3VarHandleRing ring = new V3VarHandleRing(RING_SLOTS, NUM_SINKS, ws);
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v3-c" + id)
              .start(
                  () -> {
                    for (long s = 0; s < totalEvents; s++) {
                      ring.consumeNext(id, s, sinks[id]);
                    }
                  });
    }
    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    for (long s = 0; s < totalEvents; s++) {
      ring.publish(s, t0);
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();
    String wsLabel = ws instanceof WaitStrategy.BusySpin ? "BusySpin" : "AdaptivePark";
    return makeMetric(
        "V3: VarHandle Acq/Rel + " + wsLabel,
        totalEvents,
        t0,
        t1,
        gc0,
        gc1,
        sinks,
        expectedSyntheticChecksum(totalEvents, t0));
  }

  private static StageMetric runStageV4(long totalEvents, int batchSize, boolean scatterHeap)
      throws Exception {
    V4BatchedRing ring =
        new V4BatchedRing(RING_SLOTS, NUM_SINKS, new WaitStrategy.BusySpin(), scatterHeap);
    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v4-c" + id)
              .start(
                  () -> {
                    long next = 0L;
                    while (next < totalEvents) {
                      int max = (int) Math.min(batchSize, totalEvents - next);
                      next += ring.drain(id, next, max, sinks[id]);
                    }
                  });
    }
    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    long seq = 0L;
    while (seq < totalEvents) {
      int n = (int) Math.min(batchSize, totalEvents - seq);
      ring.publishBatch(seq, n, t0);
      seq += n;
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();
    String label =
        scatterHeap
            ? "V4b: Batched On-Heap Ring (aged/scattered)"
            : "V4: Batched On-Heap Ring (batch=" + batchSize + ")";
    return makeMetric(
        label, totalEvents, t0, t1, gc0, gc1, sinks, expectedSyntheticChecksum(totalEvents, t0));
  }

  // ---------------------------------------------------------------------------
  // 1b. One-Change-at-a-Time Ablation From V1 to V2 (Isolating Bitmask, Padding, Cache)
  // ---------------------------------------------------------------------------

  private static void runV1ToV2Ablation(long events) throws Exception {
    System.out.println(
        "\n--- [1b] Stage V1 -> V2 Single-Variable Ablation (1P -> 3C, volatile) ---");
    long v1Ev = Math.min(events, 4_000_000L);
    runStageV1(250_000L);
    printStageResult(runStageV1(v1Ev));

    runAblationStep(250_000L, false, false);
    printStageResult(runAblationStep(events, false, false));

    runAblationStep(250_000L, true, false);
    printStageResult(runAblationStep(events, true, false));

    runStageV2(500_000L);
    printStageResult(runStageV2(events));
  }

  private static StageMetric runAblationStep(
      long totalEvents, boolean padCursors, boolean cacheMinSeq) throws Exception {
    final TelemetrySlot[] slots = new TelemetrySlot[RING_SLOTS];
    for (int i = 0; i < RING_SLOTS; i++) {
      slots[i] = new TelemetrySlot();
    }
    final int mask = RING_SLOTS - 1;
    final PaddedSequence paddedProd = new PaddedSequence(-1L);
    final AtomicLong packedProd = new AtomicLong(-1L);
    final PaddedSequence[] paddedCons = new PaddedSequence[NUM_SINKS];
    final AtomicLongArray packedCons = new AtomicLongArray(NUM_SINKS);
    for (int i = 0; i < NUM_SINKS; i++) {
      paddedCons[i] = new PaddedSequence(-1L);
      packedCons.set(i, -1L);
    }

    TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("abl-c" + id)
              .start(
                  () -> {
                    for (long s = 0; s < totalEvents; s++) {
                      if (padCursors) {
                        while (paddedProd.getVolatile() < s) {
                          Thread.onSpinWait();
                        }
                        sinks[id].accept(slots[(int) (s & mask)]);
                        paddedCons[id].setVolatile(s);
                      } else {
                        while (packedProd.get() < s) {
                          Thread.onSpinWait();
                        }
                        sinks[id].accept(slots[(int) (s & mask)]);
                        packedCons.set(id, s);
                      }
                    }
                  });
    }

    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    long cachedMin = -1L;
    for (long s = 0; s < totalEvents; s++) {
      long wrap = s - RING_SLOTS;
      if (!cacheMinSeq || wrap > cachedMin) {
        long min;
        while (true) {
          min = Long.MAX_VALUE;
          for (int i = 0; i < NUM_SINKS; i++) {
            long c = padCursors ? paddedCons[i].getVolatile() : packedCons.get(i);
            if (c < min) {
              min = c;
            }
          }
          if (wrap <= min) {
            break;
          }
          Thread.onSpinWait();
        }
        cachedMin = min;
      }
      slots[(int) (s & mask)].populateSynthetic(s, t0);
      if (padCursors) {
        paddedProd.setVolatile(s);
      } else {
        packedProd.set(s);
      }
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();
    String label =
        padCursors
            ? "V1.2: + 128B Padded Cursors (uncached scan)"
            : "V1.1: + Power-of-2 Bitmask Only (packed)";
    return makeMetric(
        label, totalEvents, t0, t1, gc0, gc1, sinks, expectedSyntheticChecksum(totalEvents, t0));
  }

  private static StageMetric runStageV5(long totalEvents, int batchSize, ArenaMode arenaMode)
      throws Exception {
    try (V5OffHeapSegmentRing ring =
        new V5OffHeapSegmentRing(RING_SLOTS, NUM_SINKS, new WaitStrategy.BusySpin(), arenaMode)) {
      TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
      Thread[] consumers = new Thread[NUM_SINKS];
      for (int i = 0; i < NUM_SINKS; i++) {
        final int id = i;
        sinks[id] = new TelemetrySinkState(id);
        consumers[id] =
            Thread.ofPlatform()
                .name("v5-c" + id)
                .start(
                    () -> {
                      long next = 0L;
                      while (next < totalEvents) {
                        int max = (int) Math.min(batchSize, totalEvents - next);
                        next += ring.drain(id, next, max, sinks[id]);
                      }
                    });
      }
      GcSnap gc0 = GcSnap.capture();
      long t0 = System.nanoTime();
      long seq = 0L;
      while (seq < totalEvents) {
        int n = (int) Math.min(batchSize, totalEvents - seq);
        ring.publishBatch(seq, n, t0);
        seq += n;
      }
      for (Thread c : consumers) {
        c.join();
      }
      long t1 = System.nanoTime();
      GcSnap gc1 = GcSnap.capture();
      return makeMetric(
          "V5: FFM Off-Heap MemorySegment (" + arenaMode + ")",
          totalEvents,
          t0,
          t1,
          gc0,
          gc1,
          sinks,
          expectedSyntheticChecksum(totalEvents, t0));
    }
  }

  private static StageMetric runStageV6(
      long totalEvents, int batchSize, int payloadBytes, ArenaMode arenaMode) throws Exception {
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                MIRROR_CAPACITY_BYTES, NUM_SINKS, new WaitStrategy.BusySpin(), arenaMode);
        Arena payloadArena = Arena.ofConfined()) {
      MemorySegment template = payloadArena.allocate(Math.max(payloadBytes, 8), 8L);
      template.fill((byte) 0x5A);

      TelemetrySinkState[] sinks = new TelemetrySinkState[NUM_SINKS];
      Thread[] consumers = new Thread[NUM_SINKS];
      for (int i = 0; i < NUM_SINKS; i++) {
        final int id = i;
        sinks[id] = new TelemetrySinkState(id);
        consumers[id] =
            Thread.ofPlatform()
                .name("v6-c" + id)
                .start(
                    () -> {
                      long byteCursor = 0L;
                      while (sinks[id].eventsConsumed < totalEvents) {
                        byteCursor = ring.drainFrames(id, byteCursor, batchSize, sinks[id]);
                      }
                    });
      }

      GcSnap gc0 = GcSnap.capture();
      long t0 = System.nanoTime();
      long expected = 0L;
      long seq = 0L;
      while (seq < totalEvents) {
        int n = (int) Math.min(batchSize, totalEvents - seq);
        expected ^= ring.publishFrameBatch(seq, n, t0, template, payloadBytes);
        seq += n;
      }
      for (Thread c : consumers) {
        c.join();
      }
      long t1 = System.nanoTime();
      GcSnap gc1 = GcSnap.capture();
      int wireSize = TelemetryFrameLayout.alignedFrameSize(payloadBytes);
      return makeMetric(
          "V6: FFM Magic Mirror (" + wireSize + "B frame, " + arenaMode + ")",
          totalEvents,
          t0,
          t1,
          gc0,
          gc1,
          sinks,
          expected);
    }
  }

  // ---------------------------------------------------------------------------
  // 2. Arena Scope C2 JIT Liveness Audit (SHARED vs. AUTO vs. GLOBAL)
  // ---------------------------------------------------------------------------

  private static void runArenaScopeAudit(long events, int batchSize) throws Exception {
    System.out.println("\n--- [2] Java 25 FFM Arena Scope C2 Liveness-Check Audit ---");
    for (ArenaMode mode : ArenaMode.values()) {
      runStageV5(1_000_000L, batchSize, mode);
      printStageResult(runStageV5(events, batchSize, mode));
    }
  }

  // ---------------------------------------------------------------------------
  // 3. Variable-Length Magic Mirror Payloads (64B / 512B / 4096B / 8192B)
  // ---------------------------------------------------------------------------

  private static void runMagicMirrorPayloads(long baseEvents, int batchSize) throws Exception {
    System.out.println(
        "\n--- [3] Stage V6 Pure-Java MMU Magic Mirror Bandwidth (1P -> 3C Broadcast) ---");
    System.out.printf(
        "%-36s | %10s | %10s | %10s | %s%n",
        "Wire Frame Size", "Time (ms)", "M frames/s", "Agg GiB/s", "Checksum");
    System.out.println("-".repeat(86));

    int[] payloadSizes = {32, 480, 4064, 8160}; // -> wire sizes 64B, 512B, 4096B, 8192B
    for (int payload : payloadSizes) {
      int wireSize = TelemetryFrameLayout.alignedFrameSize(payload);
      long frames = (wireSize <= 512) ? baseEvents : Math.max(500_000L, baseEvents / 4L);
      runStageV6(Math.min(200_000L, frames), batchSize, payload, ArenaMode.AUTO);
      StageMetric m = runStageV6(frames, batchSize, payload, ArenaMode.AUTO);
      // Aggregate broadcast throughput = 1 write + 3 reads across wireSize bytes (report producer
      // wire rate AND aggregate 4x stream bandwidth explicitly!)
      double wireGiBPerSec =
          ((double) frames * wireSize) / (1024.0 * 1024.0 * 1024.0) / (m.elapsedMs() / 1000.0);
      System.out.printf(
          "%-36s | %10.2f | %10.2f | %10.2f | %s%n",
          "V6 MagicMirror " + wireSize + "B (" + payload + "B payload)",
          m.elapsedMs(),
          m.mEventsPerSec(),
          wireGiBPerSec,
          m.checksumOk() ? "PASS" : "FAIL");
    }
  }

  // ---------------------------------------------------------------------------
  // 4. Multi-Producer & Competing-Consumer Scaling (V7a, V7b, V7c)
  // ---------------------------------------------------------------------------

  private static void runMultiProducerScaling(long totalEvents) throws Exception {
    System.out.println("\n--- [4] Stage V7 High-Concurrency Multi-Producer & MPMC Scaling ---");
    int[] producerCounts = {1, 4, 8};
    // Part A: Single-event publishing (batch=1) exposes the lock xadd MESI RFO wall cleanly!
    for (int pCount : producerCounts) {
      long perProd = Math.min(totalEvents / pCount, 500_000L);
      runV7MultiProducerBroadcast(pCount, NUM_SINKS, Math.min(100_000L, perProd), 1);
      var m1 = runV7MultiProducerBroadcast(pCount, NUM_SINKS, perProd, 1);
      System.out.printf(
          "%-48s | %9.2f ms | %8.2f M/s | %s%n",
          "V7a MultiProducer batch=1 (" + pCount + "P->" + NUM_SINKS + "C, lock xadd)",
          m1.elapsedMs(),
          m1.mEventsPerSec(),
          m1.checksumOk() ? "PASS" : "FAIL");
    }
    // Part B: Batched multi-producer (batch=64) vs. Shard-Per-Producer (non-blocking tryDrain)
    for (int pCount : producerCounts) {
      long perProd = totalEvents / pCount;
      runV7MultiProducerBroadcast(pCount, NUM_SINKS, Math.min(200_000L, perProd), 64);
      var m = runV7MultiProducerBroadcast(pCount, NUM_SINKS, perProd, 64);
      System.out.printf(
          "%-48s | %9.2f ms | %8.2f M/s | %s%n",
          "V7a MultiProducer batch=64 (" + pCount + "P->" + NUM_SINKS + "C)",
          m.elapsedMs(),
          m.mEventsPerSec(),
          m.checksumOk() ? "PASS" : "FAIL");

      runV7ShardedBroadcast(pCount, NUM_SINKS, Math.min(200_000L, perProd), 64);
      var s = runV7ShardedBroadcast(pCount, NUM_SINKS, perProd, 64);
      System.out.printf(
          "%-48s | %9.2f ms | %8.2f M/s | %s%n",
          "V7c Sharded-Per-Producer (" + pCount + "P->" + NUM_SINKS + "C, tryDrain)",
          s.elapsedMs(),
          s.mEventsPerSec(),
          s.checksumOk() ? "PASS" : "FAIL");
    }

    // Competing-consumer MPMC work queue (4P -> 4C): Vyukov V7b vs. JCTools MpmcArrayQueue
    long perProd = Math.min(totalEvents / 4L, 1_000_000L);
    runV7VyukovMpmc(4, 4, 100_000L);
    var v7b = runV7VyukovMpmc(4, 4, perProd);
    System.out.printf(
        "%-48s | %9.2f ms | %8.2f M/s | %s%n",
        "V7b Vyukov MPMC WorkQueue (4P->4C)",
        v7b.elapsedMs(),
        v7b.mEventsPerSec(),
        v7b.checksumOk() ? "PASS" : "FAIL");

    IndustrialLibraryBenchmarks.runJctoolsMpmc(RING_SLOTS, 4, 4, 100_000L);
    var jct = IndustrialLibraryBenchmarks.runJctoolsMpmc(RING_SLOTS, 4, 4, perProd);
    System.out.printf(
        "%-48s | %9.2f ms | %8.2f M/s | %s%n",
        jct.label(),
        jct.elapsedMs(),
        jct.millionEventsPerSec(),
        jct.checksumMatched() ? "PASS" : "FAIL");
  }

  private static StageMetric runV7MultiProducerBroadcast(
      int numProducers, int numConsumers, long eventsPerProducer, int batchSize) throws Exception {
    final long totalEvents = numProducers * eventsPerProducer;
    V7MultiProducerBroadcastRing ring =
        new V7MultiProducerBroadcastRing(RING_SLOTS, numConsumers, new WaitStrategy.BusySpin());
    TelemetrySinkState[] sinks = new TelemetrySinkState[numConsumers];
    Thread[] consumers = new Thread[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v7a-c" + id)
              .start(
                  () -> {
                    long next = 0L;
                    while (next < totalEvents) {
                      int max = (int) Math.min(batchSize, totalEvents - next);
                      next += ring.drain(id, next, max, sinks[id]);
                    }
                  });
    }

    CountDownLatch startGate = new CountDownLatch(1);
    long[] prodChecksums = new long[numProducers];
    Thread[] producers = new Thread[numProducers];
    long tsBase = System.nanoTime();
    for (int p = 0; p < numProducers; p++) {
      final int pid = p;
      producers[pid] =
          Thread.ofPlatform()
              .name("v7a-p" + pid)
              .start(
                  () -> {
                    try {
                      startGate.await();
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                      return;
                    }
                    long csum = 0L;
                    long remaining = eventsPerProducer;
                    while (remaining > 0) {
                      int n = (int) Math.min(batchSize, remaining);
                      csum ^= ring.claimAndPublishBatch(n, tsBase);
                      remaining -= n;
                    }
                    prodChecksums[pid] = csum;
                  });
    }

    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    startGate.countDown();
    for (Thread p : producers) {
      p.join();
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();

    long expected = 0L;
    for (long c : prodChecksums) {
      expected ^= c;
    }
    return makeMetric("V7a", totalEvents, t0, t1, gc0, gc1, sinks, expected);
  }

  private static StageMetric runV7ShardedBroadcast(
      int numProducers, int numConsumers, long eventsPerProducer, int batchSize) throws Exception {
    final long totalEvents = numProducers * eventsPerProducer;
    int capPerShard = Math.max(4096, RING_SLOTS / numProducers);
    V7ShardedProducerPipe pipe =
        new V7ShardedProducerPipe(
            numProducers, capPerShard, numConsumers, new WaitStrategy.BusySpin());

    TelemetrySinkState[] sinks = new TelemetrySinkState[numConsumers];
    Thread[] consumers = new Thread[numConsumers];
    for (int i = 0; i < numConsumers; i++) {
      final int id = i;
      sinks[id] = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("v7c-c" + id)
              .start(
                  () -> {
                    long[] cursors = new long[numProducers];
                    long remaining = totalEvents;
                    while (remaining > 0) {
                      int progressed = 0;
                      for (int p = 0; p < numProducers; p++) {
                        if (cursors[p] < eventsPerProducer) {
                          int max = (int) Math.min(batchSize, eventsPerProducer - cursors[p]);
                          int drained = pipe.shard(p).tryDrain(id, cursors[p], max, sinks[id]);
                          if (drained > 0) {
                            cursors[p] += drained;
                            remaining -= drained;
                            progressed += drained;
                          }
                        }
                      }
                      if (progressed == 0) {
                        Thread.onSpinWait();
                      }
                    }
                  });
    }

    CountDownLatch startGate = new CountDownLatch(1);
    Thread[] producers = new Thread[numProducers];
    long tsBase = System.nanoTime();
    for (int p = 0; p < numProducers; p++) {
      final int pid = p;
      producers[pid] =
          Thread.ofPlatform()
              .name("v7c-p" + pid)
              .start(
                  () -> {
                    try {
                      startGate.await();
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                      return;
                    }
                    long seq = 0L;
                    while (seq < eventsPerProducer) {
                      int n = (int) Math.min(batchSize, eventsPerProducer - seq);
                      pipe.shard(pid).publishBatch(seq, n, tsBase);
                      seq += n;
                    }
                  });
    }

    GcSnap gc0 = GcSnap.capture();
    long t0 = System.nanoTime();
    startGate.countDown();
    for (Thread p : producers) {
      p.join();
    }
    for (Thread c : consumers) {
      c.join();
    }
    long t1 = System.nanoTime();
    GcSnap gc1 = GcSnap.capture();

    // Since each shard runs 0..eventsPerProducer-1 with identical tsBase, even producer counts XOR
    // to 0 and odd producer counts XOR to single-shard checksum.
    long shardCsum = expectedSyntheticChecksum(eventsPerProducer, tsBase);
    long expected = ((numProducers & 1) == 1) ? shardCsum : 0L;
    return makeMetric("V7c", totalEvents, t0, t1, gc0, gc1, sinks, expected);
  }

  private static StageMetric runV7VyukovMpmc(
      int numProducers, int numConsumers, long eventsPerProducer) throws Exception {
    final long totalEvents = numProducers * eventsPerProducer;
    V7VyukovMpmcWorkQueue queue =
        new V7VyukovMpmcWorkQueue(RING_SLOTS, new WaitStrategy.BusySpin());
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
              .name("v7b-c" + cid)
              .start(
                  () -> {
                    while (true) {
                      if (queue.tryDequeue(sinks[cid])) {
                        if (consumedTotal.incrementAndGet() >= totalEvents) {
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
              .name("v7b-p" + pid)
              .start(
                  () -> {
                    try {
                      startGate.await();
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                      return;
                    }
                    long csum = 0L;
                    long base = pid * eventsPerProducer;
                    for (long i = 0; i < eventsPerProducer; i++) {
                      csum ^= queue.enqueue(base + i, tsBase);
                    }
                    pChecksums[pid] = csum;
                  });
    }

    GcSnap gc0 = GcSnap.capture();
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
    GcSnap gc1 = GcSnap.capture();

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
    return new StageMetric(
        "V7b",
        ms,
        mops,
        gc1.count - gc0.count,
        gc1.timeMs - gc0.timeMs,
        count == totalEvents && actual == expected,
        actual);
  }

  // ---------------------------------------------------------------------------
  // 5. Industrial Battle-Tested Reference Anchors (Disruptor, Agrona, JCTools)
  // ---------------------------------------------------------------------------

  private static void runIndustrialAnchors(long events, int batchSize) throws Exception {
    System.out.println(
        "\n--- [5] Battle-Tested Production Library Anchors (Assess Before Building!) ---");
    IndustrialLibraryBenchmarks.runDisruptor1P3C(RING_SLOTS, NUM_SINKS, 1_000_000L, batchSize);
    printRef(
        IndustrialLibraryBenchmarks.runDisruptor1P3C(RING_SLOTS, NUM_SINKS, events, batchSize));

    IndustrialLibraryBenchmarks.runAgronaOneToOne((int) MIRROR_CAPACITY_BYTES, 1_000_000L);
    printRef(IndustrialLibraryBenchmarks.runAgronaOneToOne((int) MIRROR_CAPACITY_BYTES, events));

    IndustrialLibraryBenchmarks.runAgronaManyToOne((int) MIRROR_CAPACITY_BYTES, 4, 250_000L);
    printRef(
        IndustrialLibraryBenchmarks.runAgronaManyToOne(
            (int) MIRROR_CAPACITY_BYTES, 4, events / 4L));

    IndustrialLibraryBenchmarks.runJctoolsSpscEvents(RING_SLOTS, 1_000_000L);
    printRef(
        IndustrialLibraryBenchmarks.runJctoolsSpscEvents(RING_SLOTS, Math.min(events, 5_000_000L)));
  }

  private static void printRef(IndustrialLibraryBenchmarks.BenchResult r) {
    System.out.printf(
        "%-54s | %9.2f ms | %8.2f M/s | %s%n",
        r.label(), r.elapsedMs(), r.millionEventsPerSec(), r.checksumMatched() ? "PASS" : "FAIL");
  }

  // ---------------------------------------------------------------------------
  // 6. Coordinated-Omission-Corrected Paced Tail Latency (HdrHistogram)
  // ---------------------------------------------------------------------------

  private static void runPacedLatencyComparison() throws Exception {
    System.out.println(
        "\n"
            + "--- [6] Coordinated-Omission-Corrected End-to-End Tail Latency (1M events @ 500K/s"
            + " paced) ---");
    System.out.printf(
        "%-36s | %8s | %8s | %9s | %10s | %10s%n",
        "Pipeline", "p50 (ns)", "p99 (ns)", "p99.9 ns", "p99.99 ns", "Max (ns)");
    System.out.println("-".repeat(96));

    final int samples = 1_000_000;
    final long intervalNs = 2_000L; // 500,000 events/sec sustained telemetry rate

    // V0 ArrayBlockingQueue paced latency
    printHist("V0 ArrayBlockingQueue (1P->3C)", measurePacedV0(samples, intervalNs));

    // V4 On-Heap Batched (0 allocs)
    printHist("V4 On-Heap VarHandle Ring (0 alloc)", measurePacedV4(samples, intervalNs, false));

    // V4 with ONE accidental heap allocation per event (demonstrates the JVM GC tail cliff!)
    printHist("V4 + Accidental Alloc Trap", measurePacedV4(samples, intervalNs, true));

    // V6 FFM Magic Mirror (0 allocs, off-heap)
    printHist("V6 FFM Magic Mirror (off-heap)", measurePacedV6(samples, intervalNs));
  }

  private static void printHist(String name, Histogram h) {
    System.out.printf(
        "%-36s | %8d | %8d | %9d | %10d | %10d%n",
        name,
        h.getValueAtPercentile(50.0),
        h.getValueAtPercentile(99.0),
        h.getValueAtPercentile(99.9),
        h.getValueAtPercentile(99.99),
        h.getMaxValue());
  }

  private static Histogram measurePacedV0(int samples, long intervalNs) throws Exception {
    final int warmup = 100_000;
    final int total = warmup + samples;
    V0BlockingQueuePipe pipe = new V0BlockingQueuePipe(RING_SLOTS, NUM_SINKS);
    Histogram hist = new Histogram(1L, 10_000_000_000L, 3);
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      consumers[id] =
          Thread.ofPlatform()
              .name("lat-v0-c" + id)
              .start(
                  () -> {
                    try {
                      for (int s = 0; s < total; s++) {
                        TelemetryEvent ev = pipe.take(id);
                        if (id == 0 && s >= warmup) {
                          long lat = Math.max(1L, System.nanoTime() - ev.timestampNs());
                          hist.recordValue(lat);
                        }
                      }
                    } catch (InterruptedException e) {
                      Thread.currentThread().interrupt();
                    }
                  });
    }
    long scheduled = System.nanoTime();
    for (int s = 0; s < total; s++) {
      scheduled += intervalNs;
      while (System.nanoTime() < scheduled) {
        Thread.onSpinWait();
      }
      // Stamp SCHEDULED time (not post-enqueue time) -> prevents Coordinated Omission!
      pipe.publish(s, scheduled);
    }
    for (Thread c : consumers) {
      c.join();
    }
    return hist;
  }

  private static Histogram measurePacedV4(int samples, long intervalNs, boolean accidentalAllocTrap)
      throws Exception {
    final byte[][] garbageChurn = accidentalAllocTrap ? new byte[1024][] : null;
    return measurePacedV4Exact(samples, intervalNs, accidentalAllocTrap, garbageChurn);
  }

  private static Histogram measurePacedV4Exact(
      int samples, long intervalNs, boolean accidentalAllocTrap, byte[][] garbageChurn)
      throws Exception {
    final int warmup = 100_000;
    final int total = warmup + samples;
    V4BatchedRing ring = new V4BatchedRing(RING_SLOTS, NUM_SINKS, new WaitStrategy.BusySpin());
    Histogram hist = new Histogram(1L, 10_000_000_000L, 3);
    Thread[] consumers = new Thread[NUM_SINKS];
    for (int i = 0; i < NUM_SINKS; i++) {
      final int id = i;
      TelemetrySinkState sink = new TelemetrySinkState(id);
      consumers[id] =
          Thread.ofPlatform()
              .name("lat-v4-c" + id)
              .start(
                  () -> {
                    long next = 0L;
                    while (next < total) {
                      int drained = ring.drain(id, next, 1, sink);
                      if (id == 0 && next >= warmup && drained > 0) {
                        long lat = Math.max(1L, System.nanoTime() - sink.lastTimestampNs);
                        hist.recordValue(lat);
                      }
                      next += drained;
                    }
                  });
    }
    long scheduled = System.nanoTime();
    for (int s = 0; s < total; s++) {
      scheduled += intervalNs;
      while (System.nanoTime() < scheduled) {
        Thread.onSpinWait();
      }
      if (accidentalAllocTrap) {
        // Simulates accidental 4 KiB per-event JSON/attribute allocation on a tight 512 MiB heap!
        garbageChurn[s & 1023] = new byte[4096];
      }
      ring.publishOne(s, scheduled);
    }
    for (Thread c : consumers) {
      c.join();
    }
    return hist;
  }

  private static Histogram measurePacedV6(int samples, long intervalNs) throws Exception {
    final int warmup = 100_000;
    final int total = warmup + samples;
    Histogram hist = new Histogram(1L, 10_000_000_000L, 3);
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                MIRROR_CAPACITY_BYTES, NUM_SINKS, new WaitStrategy.BusySpin(), ArenaMode.AUTO);
        Arena payloadArena = Arena.ofConfined()) {
      MemorySegment template = payloadArena.allocate(32L, 8L);
      template.fill((byte) 0x5A);
      Thread[] consumers = new Thread[NUM_SINKS];
      for (int i = 0; i < NUM_SINKS; i++) {
        final int id = i;
        TelemetrySinkState sink = new TelemetrySinkState(id);
        consumers[id] =
            Thread.ofPlatform()
                .name("lat-v6-c" + id)
                .start(
                    () -> {
                      long byteCursor = 0L;
                      while (sink.eventsConsumed < total) {
                        long before = sink.eventsConsumed;
                        byteCursor = ring.drainFrames(id, byteCursor, 1, sink);
                        if (id == 0 && before >= warmup && sink.eventsConsumed > before) {
                          long lat = Math.max(1L, System.nanoTime() - sink.lastTimestampNs);
                          hist.recordValue(lat);
                        }
                      }
                    });
      }
      long scheduled = System.nanoTime();
      for (int s = 0; s < total; s++) {
        scheduled += intervalNs;
        while (System.nanoTime() < scheduled) {
          Thread.onSpinWait();
        }
        ring.publishFrameBatch(s, 1, scheduled, template, 32);
      }
      for (Thread c : consumers) {
        c.join();
      }
    }
    return hist;
  }

  // ---------------------------------------------------------------------------
  // 7. Cold-Start vs. Warmed JIT Curve (Honest Comparison vs. C++20)
  // ---------------------------------------------------------------------------

  private static void runColdVsWarmAudit() throws Exception {
    System.out.println(
        "\n--- [7] Honest Cold-Start vs. C2-Warmed Throughput Curve (V6 Magic Mirror) ---");
    final long window = 100_000L;
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                MIRROR_CAPACITY_BYTES, 1, new WaitStrategy.BusySpin(), ArenaMode.AUTO);
        Arena pa = Arena.ofConfined()) {
      MemorySegment template = pa.allocate(32L, 8L);
      template.fill((byte) 0x5A);
      TelemetrySinkState sink = new TelemetrySinkState(0);
      final long totalWindows = 10;
      Thread consumer =
          Thread.ofPlatform()
              .name("cold-c0")
              .start(
                  () -> {
                    long cursor = 0L;
                    while (sink.eventsConsumed < totalWindows * window) {
                      cursor = ring.drainFrames(0, cursor, 64, sink);
                    }
                  });
      long seq = 0L;
      for (int w = 1; w <= totalWindows; w++) {
        long t0 = System.nanoTime();
        for (long i = 0; i < window; i += 64) {
          int n = (int) Math.min(64, window - i);
          ring.publishFrameBatch(seq, n, t0, template, 32);
          seq += n;
        }
        long t1 = System.nanoTime();
        double ms = (t1 - t0) / 1_000_000.0;
        double mops = (window / 1_000_000.0) / ((t1 - t0) / 1_000_000_000.0);
        if (w == 1 || w == 2 || w == 5 || w == 10) {
          System.out.printf(
              "  Window #%02d (%,d frames): %6.2f ms | %6.2f M/s%n", w, window, ms, mops);
        }
      }
      consumer.join();
    }
  }

  // ---------------------------------------------------------------------------
  // 8. Cross-Process POSIX Shared-Memory IPC (Java 25 <-> C++20 Zero-Copy Finale!)
  // ---------------------------------------------------------------------------

  private static void runIpcProducer(
      String shmName, long totalFrames, int payloadBytes, int expectedSinks, int batchSize)
      throws Exception {
    System.out.printf(
        "[Java 25 IPC Producer] Creating POSIX shm MagicMirror '%s' (cap=4MiB, payload=%dB,"
            + " waiting for %d sink(s))...%n",
        shmName, payloadBytes, expectedSinks);
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createSharedIpc(
                shmName, MIRROR_CAPACITY_BYTES, 0, new WaitStrategy.BusySpin(), ArenaMode.SHARED);
        Arena pa = Arena.ofConfined()) {
      MemorySegment template = pa.allocate(Math.max(payloadBytes, 8), 8L);
      template.fill((byte) 0x5A);

      // Signal readiness on stdout so test orchestrator/script can spawn C++20 & Java sinks
      System.out.println("IPC_READY " + shmName);
      System.out.flush();

      // Wait until expectedSinks have registered active consumer slots in the shared 4KiB header
      MemorySegment hdr = null; // poll via commit / consumer slots helper
      while (countActiveConsumers(ring) < expectedSinks) {
        Thread.sleep(5);
      }

      long t0 = System.nanoTime();
      long checksum = 0L;
      long seq = 0L;
      while (seq < totalFrames) {
        int n = (int) Math.min(batchSize, totalFrames - seq);
        checksum ^= ring.publishFrameBatch(seq, n, t0, template, payloadBytes);
        seq += n;
      }
      ring.signalShutdown(totalFrames, checksum);

      // Wait for all registered sinks to finish draining before unlinking shared memory
      long targetBytes = ring.commitByteCursor();
      while (!allActiveConsumersReached(ring, targetBytes)) {
        Thread.onSpinWait();
      }
      long t1 = System.nanoTime();

      int wireSize = TelemetryFrameLayout.alignedFrameSize(payloadBytes);
      double sec = (t1 - t0) / 1_000_000_000.0;
      double mfps = (totalFrames / 1_000_000.0) / sec;
      double gibs = ((double) totalFrames * wireSize) / (1024.0 * 1024.0 * 1024.0) / sec;
      System.out.printf(
          "[Java 25 IPC Producer] DONE frames=%,d wire=%dB time=%.2f ms rate=%.2f M/s bw=%.2f GiB/s"
              + " checksum=0x%016x%n",
          totalFrames, wireSize, sec * 1000.0, mfps, gibs, checksum);
    }
  }

  private static void runIpcConsumer(String shmName, int batchSize) throws Exception {
    try (V6MagicMirrorRing ring =
        V6MagicMirrorRing.attachSharedIpc(shmName, new WaitStrategy.BusySpin(), ArenaMode.SHARED)) {
      int slotId = ring.registerConsumer();
      if (slotId < 0) {
        throw new IllegalStateException("No free consumer slots in " + shmName);
      }
      TelemetrySinkState sink = new TelemetrySinkState(slotId);
      long t0 = System.nanoTime();
      long byteCursor = 0L;
      while (true) {
        long nextCursor = ring.drainFrames(slotId, byteCursor, batchSize, sink);
        if (nextCursor == byteCursor
            && ring.isShutdown()
            && byteCursor >= ring.commitByteCursor()) {
          break;
        }
        byteCursor = nextCursor;
      }
      long t1 = System.nanoTime();
      ring.publishConsumerSummary(slotId, sink);

      long expFrames = ring.expectedProducerFrames();
      long expCsum = ring.expectedProducerChecksum();
      boolean ok = (sink.eventsConsumed == expFrames) && (sink.checksum == expCsum);
      double ms = (t1 - t0) / 1_000_000.0;
      System.out.printf(
          "[Java 25 IPC Consumer slot=%d] DONE frames=%,d time=%.2f ms checksum=0x%016x match=%s%n",
          slotId, sink.eventsConsumed, ms, sink.checksum, ok ? "PASS" : "FAIL");
      if (!ok) {
        throw new IllegalStateException(
            String.format(
                "IPC checksum/count mismatch: got frames=%d csum=0x%016x, expected frames=%d"
                    + " csum=0x%016x",
                sink.eventsConsumed, sink.checksum, expFrames, expCsum));
      }
    }
  }

  private static int countActiveConsumers(V6MagicMirrorRing ring) {
    // Package-safe helper using reflection-free public access? Let's add a helper on V6 if needed;
    // for now read via shared header accessor we will expose on V6MagicMirrorRing.
    return ring.activeConsumerCount();
  }

  private static boolean allActiveConsumersReached(V6MagicMirrorRing ring, long targetByteCursor) {
    return ring.allActiveConsumersReached(targetByteCursor);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  private static long expectedSyntheticChecksum(long totalEvents, long tsNs) {
    long h = 0L;
    for (long s = 0; s < totalEvents; s++) {
      int svc = (int) (s & 63L);
      int ep = (int) ((s >>> 6) & 255L);
      int lat = 120 + (int) ((s * 37L) & 4095L);
      int flags =
          ((s & 127L) == 0)
              ? TelemetryEvent.FLAG_ERROR
              : (lat > 3500 ? TelemetryEvent.FLAG_SLOW_SPAN : 0);
      long th = 0x1000_0000_0000_0000L + s;
      long tl = 0x2000_0000_0000_0000L ^ (s * 0xBF58476D1CE4E5B9L);
      long span = 0x3000_0000_0000_0000L + (s * 17L);
      int ptag = (int) (s ^ 0x5A5A5A5AL);
      h ^= TelemetryEvent.checksumOf(s, tsNs, th, tl, span, svc, ep, lat, flags, 64, ptag);
    }
    return h;
  }

  private static StageMetric makeMetric(
      String name,
      long totalEvents,
      long t0,
      long t1,
      GcSnap gc0,
      GcSnap gc1,
      TelemetrySinkState[] sinks,
      long expectedChecksum) {
    boolean ok = true;
    for (TelemetrySinkState s : sinks) {
      if (s.eventsConsumed != totalEvents || s.checksum != expectedChecksum) {
        ok = false;
      }
    }
    double ms = (t1 - t0) / 1_000_000.0;
    double mops = (totalEvents / 1_000_000.0) / ((t1 - t0) / 1_000_000_000.0);
    return new StageMetric(
        name, ms, mops, gc1.count - gc0.count, gc1.timeMs - gc0.timeMs, ok, sinks[0].checksum);
  }

  private record GcSnap(long count, long timeMs) {
    static GcSnap capture() {
      long c = 0;
      long t = 0;
      List<GarbageCollectorMXBean> beans = ManagementFactory.getGarbageCollectorMXBeans();
      for (GarbageCollectorMXBean b : beans) {
        long bc = b.getCollectionCount();
        long bt = b.getCollectionTime();
        if (bc > 0) {
          c += bc;
        }
        if (bt > 0) {
          t += bt;
        }
      }
      return new GcSnap(c, t);
    }
  }

  private static String argValue(String[] args, String prefix, String defaultValue) {
    String eq = prefix + "=";
    for (String a : args) {
      if (a.startsWith(eq)) {
        return a.substring(eq.length());
      }
    }
    return defaultValue;
  }
}
