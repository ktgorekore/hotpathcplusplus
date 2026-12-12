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
import com.hotpath.episode18.ref.IndustrialLibraryBenchmarks.DisruptorBenchConfig;
import com.hotpath.episode18.ref.IndustrialLibraryBenchmarks.MpmcBenchConfig;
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
import com.hotpath.episode18.ring.V6MagicMirrorRing.FrameBatchPublishCursor;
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
  private static final int V1_PRIME_RING_SLOTS = 65_521;
  private static final int MIN_SHARD_RING_SLOTS = 4096;
  private static final long MIRROR_CAPACITY_BYTES = 4L * 1024L * 1024L; // 4 MiB (1024 x 4KiB pages)
  private static final int NUM_SINKS = 3; // AlertEngine, MetricsRollup, BatchArchiver
  private static final int DEFAULT_BATCH = 64;
  private static final int V6_DEFAULT_PAYLOAD_BYTES = 32; // 32B header + 32B payload = 64B frame
  private static final int[] MAGIC_MIRROR_PAYLOAD_SIZES = {32, 480, 4064, 8160};
  private static final int[] MPMC_PRODUCER_COUNTS = {1, 4, 8};
  private static final int COMPETING_MPMC_WORKERS = 4;
  private static final byte PAYLOAD_TEMPLATE_FILL_BYTE = (byte) 0x5A;
  private static final long PAYLOAD_ALIGNMENT_BYTES = 8L;
  private static final int MIN_TEMPLATE_ALLOC_BYTES = 8;

  private static final long V0_WARMUP_EVENTS = 200_000L;
  private static final long V0_MAX_PROGRESSION_EVENTS = 2_000_000L;
  private static final long V1_WARMUP_EVENTS = 250_000L;
  private static final long V1_MAX_PROGRESSION_EVENTS = 4_000_000L;
  private static final long V2_V3_WARMUP_EVENTS = 500_000L;
  private static final long V4_V6_WARMUP_EVENTS = 1_000_000L;
  private static final long ABLATION_MAX_EVENTS = 8_000_000L;
  private static final long ALL_MODE_ABLATION_MAX_EVENTS = 6_000_000L;
  private static final long ALL_MODE_MIRROR_MAX_EVENTS = 5_000_000L;
  private static final long LARGE_FRAME_MIN_EVENTS = 500_000L;
  private static final int SMALL_WIRE_THRESHOLD_BYTES = 512;
  private static final long LARGE_FRAME_EVENT_DIVISOR = 4L;
  private static final long SINGLE_PUBLISH_PER_PROD_CAP = 500_000L;
  private static final long SINGLE_PUBLISH_WARMUP_CAP = 100_000L;
  private static final long BATCHED_MP_WARMUP_CAP = 200_000L;
  private static final long VYUKOV_PER_PROD_CAP = 1_000_000L;
  private static final long VYUKOV_WARMUP_EVENTS = 100_000L;
  private static final long AGRONA_MPSC_WARMUP_PER_PROD = 250_000L;
  private static final int AGRONA_MPSC_PRODUCERS = 4;
  private static final long JCTOOLS_SPSC_MAX_EVENTS = 5_000_000L;

  private static final int PACED_LATENCY_WARMUP = 100_000;
  private static final int PACED_LATENCY_SAMPLES = 1_000_000;
  private static final long PACED_INTERVAL_NS = 2_000L; // 500,000 events/sec sustained rate
  private static final long HIST_MIN_TRACKABLE_NS = 1L;
  private static final long HIST_MAX_TRACKABLE_NS = 10_000_000_000L;
  private static final int HIST_SIGNIFICANT_DIGITS = 3;
  private static final double PCT_P50 = 50.0;
  private static final double PCT_P99 = 99.0;
  private static final double PCT_P999 = 99.9;
  private static final double PCT_P9999 = 99.99;
  private static final int ACCIDENTAL_GARBAGE_SLOTS = 1024;
  private static final int ACCIDENTAL_GARBAGE_MASK = ACCIDENTAL_GARBAGE_SLOTS - 1;
  private static final int ACCIDENTAL_GARBAGE_BYTES = 4096;

  private static final long COLD_WARM_WINDOW_FRAMES = 100_000L;
  private static final int COLD_WARM_TOTAL_WINDOWS = 10;
  private static final long IPC_CONSUMER_WAIT_SLEEP_MS = 5L;

  private static final int PROGRESS_DIVIDER_WIDTH = 108;
  private static final int MIRROR_DIVIDER_WIDTH = 86;
  private static final int LATENCY_DIVIDER_WIDTH = 96;
  private static final double BYTES_PER_GIB = 1024.0 * 1024.0 * 1024.0;
  private static final double MILLIS_PER_SECOND = 1000.0;
  private static final double NANOS_PER_MILLISECOND = 1_000_000.0;
  private static final double NANOS_PER_SECOND = 1_000_000_000.0;
  private static final double EVENTS_PER_MILLION = 1_000_000.0;

  private JavaRingForensics() {}

  private record V6StageConfig(
      long totalEvents, int batchSize, int payloadBytes, ArenaMode arenaMode) {}

  private record MultiProducerRunConfig(
      int numProducers, int numConsumers, long eventsPerProducer, int batchSize) {}

  private record PacedV4Config(int samples, long intervalNs, boolean accidentalAllocTrap) {}

  private record IpcProducerConfig(
      String shmName, long totalFrames, int payloadBytes, int expectedSinks, int batchSize) {}

  private record StageRunSummary(
      String name,
      long totalEvents,
      long startNs,
      long endNs,
      GcSnap gcBefore,
      GcSnap gcAfter,
      TelemetrySinkState[] sinks,
      long expectedChecksum) {}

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
        runStageV5(V4_V6_WARMUP_EVENTS, batchSize, am);
        printStageResult(runStageV5(events, batchSize, am));
      }
      case "progression" -> runProgressionLadder(events, batchSize);
      case "ablation" -> runV1ToV2Ablation(Math.min(events, ABLATION_MAX_EVENTS));
      case "arena" -> runArenaScopeAudit(events, batchSize);
      case "magic_mirror" -> runMagicMirrorPayloads(events, batchSize);
      case "mpmc" -> runMultiProducerScaling(events / 2L);
      case "industrial" -> runIndustrialAnchors(events, batchSize);
      case "latency" -> runPacedLatencyComparison();
      case "cold_vs_warm" -> runColdVsWarmAudit();
      case "ipc_producer" ->
          runIpcProducer(new IpcProducerConfig(shmName, events, payloadBytes, ipcSinks, batchSize));
      case "ipc_consumer" -> runIpcConsumer(shmName, batchSize);
      case "all" -> {
        runColdVsWarmAudit();
        runProgressionLadder(events, batchSize);
        runV1ToV2Ablation(Math.min(events, ALL_MODE_ABLATION_MAX_EVENTS));
        runArenaScopeAudit(events, batchSize);
        runMagicMirrorPayloads(Math.min(events, ALL_MODE_MIRROR_MAX_EVENTS), batchSize);
        runIndustrialAnchors(events, batchSize);
        runPacedLatencyComparison();
      }
      default -> throw new IllegalArgumentException("Unknown mode: " + mode);
    }
  }

  private static void runSingleIsolatedStage(String stage, long events, int batchSize)
      throws Exception {
    StageMetric m =
        switch (stage.toLowerCase(Locale.ROOT)) {
          case "v0" -> {
            runStageV0(Math.min(V0_WARMUP_EVENTS, events));
            yield runStageV0(events);
          }
          case "v0b" -> {
            runStageV0Batched(Math.min(V0_WARMUP_EVENTS, events), batchSize);
            yield runStageV0Batched(events, batchSize);
          }
          case "v1" -> {
            runStageV1(Math.min(V1_WARMUP_EVENTS, events));
            yield runStageV1(events);
          }
          case "v2" -> {
            runStageV2(V2_V3_WARMUP_EVENTS);
            yield runStageV2(events);
          }
          case "v3" -> {
            runStageV3(V2_V3_WARMUP_EVENTS, new WaitStrategy.BusySpin());
            yield runStageV3(events, new WaitStrategy.BusySpin());
          }
          case "v4" -> {
            runStageV4(V4_V6_WARMUP_EVENTS, batchSize, false);
            yield runStageV4(events, batchSize, false);
          }
          case "v4_aged" -> {
            runStageV4(V4_V6_WARMUP_EVENTS, batchSize, true);
            yield runStageV4(events, batchSize, true);
          }
          case "v5" -> {
            runStageV5(V4_V6_WARMUP_EVENTS, batchSize, ArenaMode.AUTO);
            yield runStageV5(events, batchSize, ArenaMode.AUTO);
          }
          case "v6" -> {
            runStageV6(
                new V6StageConfig(
                    V4_V6_WARMUP_EVENTS, batchSize, V6_DEFAULT_PAYLOAD_BYTES, ArenaMode.AUTO));
            yield runStageV6(
                new V6StageConfig(events, batchSize, V6_DEFAULT_PAYLOAD_BYTES, ArenaMode.AUTO));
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
    System.out.println("-".repeat(PROGRESS_DIVIDER_WIDTH));

    // V0 runs fewer events so it completes in seconds rather than minutes while remaining accurate
    long v0Events = Math.min(events, V0_MAX_PROGRESSION_EVENTS);
    runStageV0(Math.min(V0_WARMUP_EVENTS, v0Events)); // Warmup
    printStageResult(runStageV0(v0Events));

    runStageV0Batched(Math.min(V0_WARMUP_EVENTS, v0Events), batchSize); // Fair drainTo(64) check!
    printStageResult(runStageV0Batched(v0Events, batchSize));

    long v1Events = Math.min(events, V1_MAX_PROGRESSION_EVENTS);
    runStageV1(Math.min(V1_WARMUP_EVENTS, v1Events)); // Warmup
    printStageResult(runStageV1(v1Events));

    runStageV2(V2_V3_WARMUP_EVENTS);
    printStageResult(runStageV2(events));

    runStageV3(V2_V3_WARMUP_EVENTS, new WaitStrategy.BusySpin());
    printStageResult(runStageV3(events, new WaitStrategy.BusySpin()));

    // Also show AdaptivePark trade-off on V3
    runStageV3(V2_V3_WARMUP_EVENTS, new WaitStrategy.AdaptivePark());
    printStageResult(runStageV3(events, new WaitStrategy.AdaptivePark()));

    runStageV4(V4_V6_WARMUP_EVENTS, batchSize, false);
    printStageResult(runStageV4(events, batchSize, false));

    // Realistic Aged/Scattered Heap check on V4 (defeats artificial fresh-TLAB contiguity!)
    runStageV4(V4_V6_WARMUP_EVENTS, batchSize, true);
    printStageResult(runStageV4(events, batchSize, true));

    runStageV5(V4_V6_WARMUP_EVENTS, batchSize, ArenaMode.AUTO);
    printStageResult(runStageV5(events, batchSize, ArenaMode.AUTO));

    runStageV6(
        new V6StageConfig(
            V4_V6_WARMUP_EVENTS, batchSize, V6_DEFAULT_PAYLOAD_BYTES, ArenaMode.AUTO));
    printStageResult(
        runStageV6(new V6StageConfig(events, batchSize, V6_DEFAULT_PAYLOAD_BYTES, ArenaMode.AUTO)));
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
        new StageRunSummary(
            "V0: ArrayBlockingQueue (3x queues + new)",
            totalEvents,
            t0,
            t1,
            gc0,
            gc1,
            sinks,
            expected));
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
        new StageRunSummary(
            "V0b: ArrayBlockingQueue (drainTo=" + batchSize + " + new)",
            totalEvents,
            t0,
            t1,
            gc0,
            gc1,
            sinks,
            expected));
  }

  private static StageMetric runStageV1(long totalEvents) throws Exception {
    // Non-power-of-two capacity (65,521 prime) exposes x86 idiv in V1!
    V1NaiveVolatileRing ring = new V1NaiveVolatileRing(V1_PRIME_RING_SLOTS, NUM_SINKS);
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
        new StageRunSummary(
            "V1: Pre-alloc Ring (volatile + false sharing)",
            totalEvents,
            t0,
            t1,
            gc0,
            gc1,
            sinks,
            expectedSyntheticChecksum(totalEvents, t0)));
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
        new StageRunSummary(
            "V2: 128B Pad + Bitmask + Cached Min (volatile)",
            totalEvents,
            t0,
            t1,
            gc0,
            gc1,
            sinks,
            expectedSyntheticChecksum(totalEvents, t0)));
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
        new StageRunSummary(
            "V3: VarHandle Acq/Rel + " + wsLabel,
            totalEvents,
            t0,
            t1,
            gc0,
            gc1,
            sinks,
            expectedSyntheticChecksum(totalEvents, t0)));
  }

  private static StageMetric runStageV4(long totalEvents, int batchSize, boolean scatterHeap)
      throws Exception {
    V4BatchedRing ring =
        new V4BatchedRing(
            new V4BatchedRing.Config(
                RING_SLOTS, NUM_SINKS, new WaitStrategy.BusySpin(), scatterHeap));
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
                      next += ring.drain(sinks[id], next, max);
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
        new StageRunSummary(
            label,
            totalEvents,
            t0,
            t1,
            gc0,
            gc1,
            sinks,
            expectedSyntheticChecksum(totalEvents, t0)));
  }

  // ---------------------------------------------------------------------------
  // 1b. One-Change-at-a-Time Ablation From V1 to V2 (Isolating Bitmask, Padding, Cache)
  // ---------------------------------------------------------------------------

  private static void runV1ToV2Ablation(long events) throws Exception {
    System.out.println(
        "\n--- [1b] Stage V1 -> V2 Single-Variable Ablation (1P -> 3C, volatile) ---");
    long v1Ev = Math.min(events, V1_MAX_PROGRESSION_EVENTS);
    runStageV1(V1_WARMUP_EVENTS);
    printStageResult(runStageV1(v1Ev));

    runAblationStep(V1_WARMUP_EVENTS, false, false);
    printStageResult(runAblationStep(events, false, false));

    runAblationStep(V1_WARMUP_EVENTS, true, false);
    printStageResult(runAblationStep(events, true, false));

    runStageV2(V2_V3_WARMUP_EVENTS);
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
        new StageRunSummary(
            label,
            totalEvents,
            t0,
            t1,
            gc0,
            gc1,
            sinks,
            expectedSyntheticChecksum(totalEvents, t0)));
  }

  private static StageMetric runStageV5(long totalEvents, int batchSize, ArenaMode arenaMode)
      throws Exception {
    try (V5OffHeapSegmentRing ring =
        new V5OffHeapSegmentRing(
            new V5OffHeapSegmentRing.Config(
                RING_SLOTS, NUM_SINKS, new WaitStrategy.BusySpin(), arenaMode))) {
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
                        next += ring.drain(sinks[id], next, max);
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
          new StageRunSummary(
              "V5: FFM Off-Heap MemorySegment (" + arenaMode + ")",
              totalEvents,
              t0,
              t1,
              gc0,
              gc1,
              sinks,
              expectedSyntheticChecksum(totalEvents, t0)));
    }
  }

  private static StageMetric runStageV6(V6StageConfig config) throws Exception {
    long totalEvents = config.totalEvents();
    int batchSize = config.batchSize();
    int payloadBytes = config.payloadBytes();
    ArenaMode arenaMode = config.arenaMode();

    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                new V6MagicMirrorRing.AnonymousConfig(
                    MIRROR_CAPACITY_BYTES, NUM_SINKS, new WaitStrategy.BusySpin(), arenaMode));
        Arena payloadArena = Arena.ofConfined()) {
      MemorySegment template =
          payloadArena.allocate(
              Math.max(payloadBytes, MIN_TEMPLATE_ALLOC_BYTES), PAYLOAD_ALIGNMENT_BYTES);
      template.fill(PAYLOAD_TEMPLATE_FILL_BYTE);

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
                        byteCursor = ring.drainFrames(sinks[id], byteCursor, batchSize);
                      }
                    });
      }

      FrameBatchPublishCursor batchSpec = new FrameBatchPublishCursor(template, payloadBytes);
      GcSnap gc0 = GcSnap.capture();
      long t0 = System.nanoTime();
      long expected = 0L;
      long seq = 0L;
      while (seq < totalEvents) {
        int n = (int) Math.min(batchSize, totalEvents - seq);
        expected ^= ring.publishFrameBatch(batchSpec.reset(seq, n, t0));
        seq += n;
      }
      for (Thread c : consumers) {
        c.join();
      }
      long t1 = System.nanoTime();
      GcSnap gc1 = GcSnap.capture();
      int wireSize = TelemetryFrameLayout.alignedFrameSize(payloadBytes);
      return makeMetric(
          new StageRunSummary(
              "V6: FFM Magic Mirror (" + wireSize + "B frame, " + arenaMode + ")",
              totalEvents,
              t0,
              t1,
              gc0,
              gc1,
              sinks,
              expected));
    }
  }

  // ---------------------------------------------------------------------------
  // 2. Arena Scope C2 JIT Liveness Audit (SHARED vs. AUTO vs. GLOBAL)
  // ---------------------------------------------------------------------------

  private static void runArenaScopeAudit(long events, int batchSize) throws Exception {
    System.out.println("\n--- [2] Java 25 FFM Arena Scope C2 Liveness-Check Audit ---");
    for (ArenaMode mode : ArenaMode.values()) {
      runStageV5(V4_V6_WARMUP_EVENTS, batchSize, mode);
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
    System.out.println("-".repeat(MIRROR_DIVIDER_WIDTH));

    for (int payload : MAGIC_MIRROR_PAYLOAD_SIZES) {
      int wireSize = TelemetryFrameLayout.alignedFrameSize(payload);
      long frames =
          (wireSize <= SMALL_WIRE_THRESHOLD_BYTES)
              ? baseEvents
              : Math.max(LARGE_FRAME_MIN_EVENTS, baseEvents / LARGE_FRAME_EVENT_DIVISOR);
      runStageV6(
          new V6StageConfig(
              Math.min(V0_WARMUP_EVENTS, frames), batchSize, payload, ArenaMode.AUTO));
      StageMetric m = runStageV6(new V6StageConfig(frames, batchSize, payload, ArenaMode.AUTO));
      double wireGiBPerSec =
          ((double) frames * wireSize) / BYTES_PER_GIB / (m.elapsedMs() / MILLIS_PER_SECOND);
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
    // Part A: Single-event publishing (batch=1) exposes the lock xadd MESI RFO wall cleanly!
    for (int pCount : MPMC_PRODUCER_COUNTS) {
      long perProd = Math.min(totalEvents / pCount, SINGLE_PUBLISH_PER_PROD_CAP);
      runV7MultiProducerBroadcast(
          new MultiProducerRunConfig(
              pCount, NUM_SINKS, Math.min(SINGLE_PUBLISH_WARMUP_CAP, perProd), 1));
      var m1 =
          runV7MultiProducerBroadcast(new MultiProducerRunConfig(pCount, NUM_SINKS, perProd, 1));
      System.out.printf(
          "%-48s | %9.2f ms | %8.2f M/s | %s%n",
          "V7a MultiProducer batch=1 (" + pCount + "P->" + NUM_SINKS + "C, lock xadd)",
          m1.elapsedMs(),
          m1.mEventsPerSec(),
          m1.checksumOk() ? "PASS" : "FAIL");
    }
    // Part B: Batched multi-producer (batch=64) vs. Shard-Per-Producer (non-blocking tryDrain)
    for (int pCount : MPMC_PRODUCER_COUNTS) {
      long perProd = totalEvents / pCount;
      runV7MultiProducerBroadcast(
          new MultiProducerRunConfig(
              pCount, NUM_SINKS, Math.min(BATCHED_MP_WARMUP_CAP, perProd), DEFAULT_BATCH));
      var m =
          runV7MultiProducerBroadcast(
              new MultiProducerRunConfig(pCount, NUM_SINKS, perProd, DEFAULT_BATCH));
      System.out.printf(
          "%-48s | %9.2f ms | %8.2f M/s | %s%n",
          "V7a MultiProducer batch=64 (" + pCount + "P->" + NUM_SINKS + "C)",
          m.elapsedMs(),
          m.mEventsPerSec(),
          m.checksumOk() ? "PASS" : "FAIL");

      runV7ShardedBroadcast(
          new MultiProducerRunConfig(
              pCount, NUM_SINKS, Math.min(BATCHED_MP_WARMUP_CAP, perProd), DEFAULT_BATCH));
      var s =
          runV7ShardedBroadcast(
              new MultiProducerRunConfig(pCount, NUM_SINKS, perProd, DEFAULT_BATCH));
      System.out.printf(
          "%-48s | %9.2f ms | %8.2f M/s | %s%n",
          "V7c Sharded-Per-Producer (" + pCount + "P->" + NUM_SINKS + "C, tryDrain)",
          s.elapsedMs(),
          s.mEventsPerSec(),
          s.checksumOk() ? "PASS" : "FAIL");
    }

    // Competing-consumer MPMC work queue (4P -> 4C): Vyukov V7b vs. JCTools MpmcArrayQueue
    long perProd = Math.min(totalEvents / COMPETING_MPMC_WORKERS, VYUKOV_PER_PROD_CAP);
    runV7VyukovMpmc(COMPETING_MPMC_WORKERS, COMPETING_MPMC_WORKERS, VYUKOV_WARMUP_EVENTS);
    var v7b = runV7VyukovMpmc(COMPETING_MPMC_WORKERS, COMPETING_MPMC_WORKERS, perProd);
    System.out.printf(
        "%-48s | %9.2f ms | %8.2f M/s | %s%n",
        "V7b Vyukov MPMC WorkQueue (4P->4C)",
        v7b.elapsedMs(),
        v7b.mEventsPerSec(),
        v7b.checksumOk() ? "PASS" : "FAIL");

    IndustrialLibraryBenchmarks.runJctoolsMpmc(
        new MpmcBenchConfig(
            RING_SLOTS, COMPETING_MPMC_WORKERS, COMPETING_MPMC_WORKERS, VYUKOV_WARMUP_EVENTS));
    var jct =
        IndustrialLibraryBenchmarks.runJctoolsMpmc(
            new MpmcBenchConfig(
                RING_SLOTS, COMPETING_MPMC_WORKERS, COMPETING_MPMC_WORKERS, perProd));
    System.out.printf(
        "%-48s | %9.2f ms | %8.2f M/s | %s%n",
        jct.label(),
        jct.elapsedMs(),
        jct.millionEventsPerSec(),
        jct.checksumMatched() ? "PASS" : "FAIL");
  }

  private static StageMetric runV7MultiProducerBroadcast(MultiProducerRunConfig config)
      throws Exception {
    int numProducers = config.numProducers();
    int numConsumers = config.numConsumers();
    long eventsPerProducer = config.eventsPerProducer();
    int batchSize = config.batchSize();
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
                      next += ring.drain(sinks[id], next, max);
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
    return makeMetric(new StageRunSummary("V7a", totalEvents, t0, t1, gc0, gc1, sinks, expected));
  }

  private static StageMetric runV7ShardedBroadcast(MultiProducerRunConfig config) throws Exception {
    int numProducers = config.numProducers();
    int numConsumers = config.numConsumers();
    long eventsPerProducer = config.eventsPerProducer();
    int batchSize = config.batchSize();
    final long totalEvents = numProducers * eventsPerProducer;

    int capPerShard = Math.max(MIN_SHARD_RING_SLOTS, RING_SLOTS / numProducers);
    V7ShardedProducerPipe pipe =
        new V7ShardedProducerPipe(
            new V7ShardedProducerPipe.Config(
                numProducers, capPerShard, numConsumers, new WaitStrategy.BusySpin()));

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
                          int drained = pipe.shard(p).tryDrain(sinks[id], cursors[p], max);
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
    return makeMetric(new StageRunSummary("V7c", totalEvents, t0, t1, gc0, gc1, sinks, expected));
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
    double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
    double mops = (totalEvents / EVENTS_PER_MILLION) / ((t1 - t0) / NANOS_PER_SECOND);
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
    IndustrialLibraryBenchmarks.runDisruptor1P3C(
        new DisruptorBenchConfig(RING_SLOTS, NUM_SINKS, V4_V6_WARMUP_EVENTS, batchSize));
    printRef(
        IndustrialLibraryBenchmarks.runDisruptor1P3C(
            new DisruptorBenchConfig(RING_SLOTS, NUM_SINKS, events, batchSize)));

    IndustrialLibraryBenchmarks.runAgronaOneToOne((int) MIRROR_CAPACITY_BYTES, V4_V6_WARMUP_EVENTS);
    printRef(IndustrialLibraryBenchmarks.runAgronaOneToOne((int) MIRROR_CAPACITY_BYTES, events));

    IndustrialLibraryBenchmarks.runAgronaManyToOne(
        (int) MIRROR_CAPACITY_BYTES, AGRONA_MPSC_PRODUCERS, AGRONA_MPSC_WARMUP_PER_PROD);
    printRef(
        IndustrialLibraryBenchmarks.runAgronaManyToOne(
            (int) MIRROR_CAPACITY_BYTES, AGRONA_MPSC_PRODUCERS, events / AGRONA_MPSC_PRODUCERS));

    IndustrialLibraryBenchmarks.runJctoolsSpscEvents(RING_SLOTS, V4_V6_WARMUP_EVENTS);
    printRef(
        IndustrialLibraryBenchmarks.runJctoolsSpscEvents(
            RING_SLOTS, Math.min(events, JCTOOLS_SPSC_MAX_EVENTS)));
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
    System.out.println("-".repeat(LATENCY_DIVIDER_WIDTH));

    // V0 ArrayBlockingQueue paced latency
    printHist(
        "V0 ArrayBlockingQueue (1P->3C)", measurePacedV0(PACED_LATENCY_SAMPLES, PACED_INTERVAL_NS));

    // V4 On-Heap Batched (0 allocs)
    printHist(
        "V4 On-Heap VarHandle Ring (0 alloc)",
        measurePacedV4(new PacedV4Config(PACED_LATENCY_SAMPLES, PACED_INTERVAL_NS, false)));

    // V4 with ONE accidental heap allocation per event (demonstrates the JVM GC tail cliff!)
    printHist(
        "V4 + Accidental Alloc Trap",
        measurePacedV4(new PacedV4Config(PACED_LATENCY_SAMPLES, PACED_INTERVAL_NS, true)));

    // V6 FFM Magic Mirror (0 allocs, off-heap)
    printHist(
        "V6 FFM Magic Mirror (off-heap)", measurePacedV6(PACED_LATENCY_SAMPLES, PACED_INTERVAL_NS));
  }

  private static void printHist(String name, Histogram h) {
    System.out.printf(
        "%-36s | %8d | %8d | %9d | %10d | %10d%n",
        name,
        h.getValueAtPercentile(PCT_P50),
        h.getValueAtPercentile(PCT_P99),
        h.getValueAtPercentile(PCT_P999),
        h.getValueAtPercentile(PCT_P9999),
        h.getMaxValue());
  }

  private static Histogram measurePacedV0(int samples, long intervalNs) throws Exception {
    final int total = PACED_LATENCY_WARMUP + samples;
    V0BlockingQueuePipe pipe = new V0BlockingQueuePipe(RING_SLOTS, NUM_SINKS);
    Histogram hist =
        new Histogram(HIST_MIN_TRACKABLE_NS, HIST_MAX_TRACKABLE_NS, HIST_SIGNIFICANT_DIGITS);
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
                        if (id == 0 && s >= PACED_LATENCY_WARMUP) {
                          long lat =
                              Math.max(HIST_MIN_TRACKABLE_NS, System.nanoTime() - ev.timestampNs());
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

  private static Histogram measurePacedV4(PacedV4Config config) throws Exception {
    int samples = config.samples();
    long intervalNs = config.intervalNs();
    boolean accidentalAllocTrap = config.accidentalAllocTrap();
    final byte[][] garbageChurn = accidentalAllocTrap ? new byte[ACCIDENTAL_GARBAGE_SLOTS][] : null;

    final int total = PACED_LATENCY_WARMUP + samples;
    V4BatchedRing ring = new V4BatchedRing(RING_SLOTS, NUM_SINKS, new WaitStrategy.BusySpin());
    Histogram hist =
        new Histogram(HIST_MIN_TRACKABLE_NS, HIST_MAX_TRACKABLE_NS, HIST_SIGNIFICANT_DIGITS);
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
                      int drained = ring.drain(sink, next, 1);
                      if (id == 0 && next >= PACED_LATENCY_WARMUP && drained > 0) {
                        long lat =
                            Math.max(
                                HIST_MIN_TRACKABLE_NS, System.nanoTime() - sink.lastTimestampNs);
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
        garbageChurn[s & ACCIDENTAL_GARBAGE_MASK] = new byte[ACCIDENTAL_GARBAGE_BYTES];
      }
      ring.publishOne(s, scheduled);
    }
    for (Thread c : consumers) {
      c.join();
    }
    return hist;
  }

  private static Histogram measurePacedV6(int samples, long intervalNs) throws Exception {
    final int total = PACED_LATENCY_WARMUP + samples;
    Histogram hist =
        new Histogram(HIST_MIN_TRACKABLE_NS, HIST_MAX_TRACKABLE_NS, HIST_SIGNIFICANT_DIGITS);
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                new V6MagicMirrorRing.AnonymousConfig(
                    MIRROR_CAPACITY_BYTES,
                    NUM_SINKS,
                    new WaitStrategy.BusySpin(),
                    ArenaMode.AUTO));
        Arena payloadArena = Arena.ofConfined()) {
      MemorySegment template =
          payloadArena.allocate(V6_DEFAULT_PAYLOAD_BYTES, PAYLOAD_ALIGNMENT_BYTES);
      template.fill(PAYLOAD_TEMPLATE_FILL_BYTE);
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
                        byteCursor = ring.drainFrames(sink, byteCursor, 1);
                        if (id == 0
                            && before >= PACED_LATENCY_WARMUP
                            && sink.eventsConsumed > before) {
                          long lat =
                              Math.max(
                                  HIST_MIN_TRACKABLE_NS, System.nanoTime() - sink.lastTimestampNs);
                          hist.recordValue(lat);
                        }
                      }
                    });
      }
      FrameBatchPublishCursor batchSpec =
          new FrameBatchPublishCursor(template, V6_DEFAULT_PAYLOAD_BYTES);
      long scheduled = System.nanoTime();
      for (int s = 0; s < total; s++) {
        scheduled += intervalNs;
        while (System.nanoTime() < scheduled) {
          Thread.onSpinWait();
        }
        ring.publishFrameBatch(batchSpec.reset(s, 1, scheduled));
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
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createAnonymous(
                new V6MagicMirrorRing.AnonymousConfig(
                    MIRROR_CAPACITY_BYTES, 1, new WaitStrategy.BusySpin(), ArenaMode.AUTO));
        Arena pa = Arena.ofConfined()) {
      MemorySegment template = pa.allocate(V6_DEFAULT_PAYLOAD_BYTES, PAYLOAD_ALIGNMENT_BYTES);
      template.fill(PAYLOAD_TEMPLATE_FILL_BYTE);
      TelemetrySinkState sink = new TelemetrySinkState(0);
      Thread consumer =
          Thread.ofPlatform()
              .name("cold-c0")
              .start(
                  () -> {
                    long cursor = 0L;
                    while (sink.eventsConsumed
                        < COLD_WARM_TOTAL_WINDOWS * COLD_WARM_WINDOW_FRAMES) {
                      cursor = ring.drainFrames(sink, cursor, DEFAULT_BATCH);
                    }
                  });
      FrameBatchPublishCursor batchSpec =
          new FrameBatchPublishCursor(template, V6_DEFAULT_PAYLOAD_BYTES);
      long seq = 0L;
      for (int w = 1; w <= COLD_WARM_TOTAL_WINDOWS; w++) {
        long t0 = System.nanoTime();
        for (long i = 0; i < COLD_WARM_WINDOW_FRAMES; i += DEFAULT_BATCH) {
          int n = (int) Math.min(DEFAULT_BATCH, COLD_WARM_WINDOW_FRAMES - i);
          ring.publishFrameBatch(batchSpec.reset(seq, n, t0));
          seq += n;
        }
        long t1 = System.nanoTime();
        double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
        double mops =
            (COLD_WARM_WINDOW_FRAMES / EVENTS_PER_MILLION) / ((t1 - t0) / NANOS_PER_SECOND);
        if (w == 1 || w == 2 || w == 5 || w == COLD_WARM_TOTAL_WINDOWS) {
          System.out.printf(
              "  Window #%02d (%,d frames): %6.2f ms | %6.2f M/s%n",
              w, COLD_WARM_WINDOW_FRAMES, ms, mops);
        }
      }
      consumer.join();
    }
  }

  // ---------------------------------------------------------------------------
  // 8. Cross-Process POSIX Shared-Memory IPC (Java 25 <-> C++20 Zero-Copy Finale!)
  // ---------------------------------------------------------------------------

  private static void runIpcProducer(IpcProducerConfig config) throws Exception {
    String shmName = config.shmName();
    long totalFrames = config.totalFrames();
    int payloadBytes = config.payloadBytes();
    int expectedSinks = config.expectedSinks();
    int batchSize = config.batchSize();

    System.out.printf(
        "[Java 25 IPC Producer] Creating POSIX shm MagicMirror '%s' (cap=4MiB, payload=%dB,"
            + " waiting for %d sink(s))...%n",
        shmName, payloadBytes, expectedSinks);
    try (V6MagicMirrorRing ring =
            V6MagicMirrorRing.createSharedIpc(
                new V6MagicMirrorRing.SharedIpcConfig(
                    shmName,
                    MIRROR_CAPACITY_BYTES,
                    0,
                    new WaitStrategy.BusySpin(),
                    ArenaMode.SHARED));
        Arena pa = Arena.ofConfined()) {
      MemorySegment template =
          pa.allocate(Math.max(payloadBytes, MIN_TEMPLATE_ALLOC_BYTES), PAYLOAD_ALIGNMENT_BYTES);
      template.fill(PAYLOAD_TEMPLATE_FILL_BYTE);

      // Signal readiness on stdout so test orchestrator/script can spawn C++20 & Java sinks
      System.out.println("IPC_READY " + shmName);
      System.out.flush();

      // Wait until expectedSinks have registered active consumer slots in the shared 4KiB header
      while (countActiveConsumers(ring) < expectedSinks) {
        Thread.sleep(IPC_CONSUMER_WAIT_SLEEP_MS);
      }

      FrameBatchPublishCursor batchSpec = new FrameBatchPublishCursor(template, payloadBytes);
      long t0 = System.nanoTime();
      long checksum = 0L;
      long seq = 0L;
      while (seq < totalFrames) {
        int n = (int) Math.min(batchSize, totalFrames - seq);
        checksum ^= ring.publishFrameBatch(batchSpec.reset(seq, n, t0));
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
      double sec = (t1 - t0) / NANOS_PER_SECOND;
      double mfps = (totalFrames / EVENTS_PER_MILLION) / sec;
      double gibs = ((double) totalFrames * wireSize) / BYTES_PER_GIB / sec;
      System.out.printf(
          "[Java 25 IPC Producer] DONE frames=%,d wire=%dB time=%.2f ms rate=%.2f M/s bw=%.2f GiB/s"
              + " checksum=0x%016x%n",
          totalFrames, wireSize, sec * MILLIS_PER_SECOND, mfps, gibs, checksum);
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
        long nextCursor = ring.drainFrames(sink, byteCursor, batchSize);
        if (nextCursor == byteCursor
            && ring.isShutdown()
            && byteCursor >= ring.commitByteCursor()) {
          break;
        }
        byteCursor = nextCursor;
      }
      long t1 = System.nanoTime();
      ring.publishConsumerSummary(sink);

      long expFrames = ring.expectedProducerFrames();
      long expCsum = ring.expectedProducerChecksum();
      boolean ok = (sink.eventsConsumed == expFrames) && (sink.checksum == expCsum);
      double ms = (t1 - t0) / NANOS_PER_MILLISECOND;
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
    return ring.activeConsumerCount();
  }

  private static boolean allActiveConsumersReached(V6MagicMirrorRing ring, long targetByteCursor) {
    return ring.allActiveConsumersReached(targetByteCursor);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  private static long expectedSyntheticChecksum(long totalEvents, long tsNs) {
    TelemetrySlot scratch = new TelemetrySlot();
    long h = 0L;
    for (long s = 0; s < totalEvents; s++) {
      scratch.populateSynthetic(s, tsNs);
      h ^= scratch.checksum();
    }
    return h;
  }

  private static StageMetric makeMetric(StageRunSummary summary) {
    boolean ok = true;
    for (TelemetrySinkState s : summary.sinks()) {
      if (s.eventsConsumed != summary.totalEvents() || s.checksum != summary.expectedChecksum()) {
        ok = false;
      }
    }
    long elapsedNs = summary.endNs() - summary.startNs();
    double ms = elapsedNs / NANOS_PER_MILLISECOND;
    double mops = (summary.totalEvents() / EVENTS_PER_MILLION) / (elapsedNs / NANOS_PER_SECOND);
    return new StageMetric(
        summary.name(),
        ms,
        mops,
        summary.gcAfter().count - summary.gcBefore().count,
        summary.gcAfter().timeMs - summary.gcBefore().timeMs,
        ok,
        summary.sinks()[0].checksum);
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
