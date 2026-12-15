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

package com.hotpath.episode22;

import static com.hotpath.episode22.PaymentDomain.EXTERNAL_BANK_ROUND_TRIP_MS;
import static com.hotpath.episode22.PaymentDomain.SCALE_INTENT_COUNT;
import static com.hotpath.episode22.PaymentDomain.TASK_SLICE_COUNT;
import static com.hotpath.episode22.PaymentDomain.WORKER_THREAD_COUNT;

import com.hotpath.episode22.PaymentDomain.MerchantPolicyCatalog;
import com.hotpath.episode22.PaymentDomain.PaymentLedgerSummary;
import com.hotpath.episode22.PaymentDomain.PaymentWorkload;
import com.hotpath.episode22.PaymentDomain.WorkloadBuildConfig;
import com.hotpath.episode22.PaymentOrchestratorEngine.CompactTaggedSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.FlagSoupSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.FlyweightGofSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.GatewayCheckResult;
import com.hotpath.episode22.PaymentOrchestratorEngine.GatewayIdempotencyIndex;
import com.hotpath.episode22.PaymentOrchestratorEngine.LiveGatewayRunConfig;
import com.hotpath.episode22.PaymentOrchestratorEngine.OrchestratorRunResult;
import com.hotpath.episode22.PaymentOrchestratorEngine.SealedRecordSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.SessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.StatefulGofSessionPool;
import com.hotpath.episode22.PaymentOrchestratorEngine.WaveExecutionConfig;
import com.hotpath.episode22.PaymentRailStrategy.OpenRegistry;
import java.lang.management.ManagementFactory;
import java.util.Arrays;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.function.Function;
import java.util.function.Supplier;

/**
 * Production-scale Java 25 LTS steady-state forensics runner for Episode 22 ({@code 4,194,304}
 * active payment intents across {@code 1,024} task slices, {@code 16,777,216} interleaved lifecycle
 * events on {@code 16} physical Zen 4 cores).
 */
public final class JavaPaymentForensics {

  private static final int WARMUP_WAVES = 3;
  private static final int MEASURED_WAVES = 7;
  private static final double BYTES_PER_MIB = 1024.0 * 1024.0;
  private static final double EVENTS_PER_100M = 100_000_000.0;
  private static final double EVENTS_PER_MILLION = 1_000_000.0;
  private static final double MS_PER_SECOND = 1_000.0;
  private static final double NANOS_PER_MS = 1_000_000.0;
  private static final double PERCENT_SCALE = 100.0;
  private static final int GC_SETTLE_PASSES = 3;
  private static final long GC_SETTLE_SLEEP_MS = 120L;
  private static final int HEX_RADIX = 16;

  private JavaPaymentForensics() {}

  private static long settledUsedHeapBytes() {
    Runtime rt = Runtime.getRuntime();
    for (int i = 0; i < GC_SETTLE_PASSES; i++) {
      System.gc();
      try {
        Thread.sleep(GC_SETTLE_SLEEP_MS);
      } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
      }
    }
    return rt.totalMemory() - rt.freeMemory();
  }

  private static double median(double[] values) {
    double[] copy = Arrays.copyOf(values, values.length);
    Arrays.sort(copy);
    return copy[copy.length / 2];
  }

  private static long medianLong(long[] values) {
    long[] copy = Arrays.copyOf(values, values.length);
    Arrays.sort(copy);
    return copy[copy.length / 2];
  }

  private record ArchitectureSpec<P extends SessionPool>(
      String label, Supplier<P> poolFactory, Function<P, OrchestratorRunResult> waveRunner) {}

  private static <P extends SessionPool> void benchmarkArchitecture(
      PaymentWorkload workload, PaymentLedgerSummary expectedBaseline, ArchitectureSpec<P> spec) {
    // 1. Measure genuine retained live heap holding all 4.19M active intents after 1 full wave.
    long baselineHeap = settledUsedHeapBytes();
    P pool = spec.poolFactory().get();
    OrchestratorRunResult initialWave = spec.waveRunner().apply(pool);
    if (expectedBaseline != null && !initialWave.summary().equals(expectedBaseline)) {
      throw new IllegalStateException("Initial wave parity mismatch for " + spec.label());
    }
    long withPoolHeap = settledUsedHeapBytes();
    double liveHeapMb = Math.max(0.0, (withPoolHeap - baselineHeap) / BYTES_PER_MIB);

    // 2. Warmup C2 JIT on steady-state transitions (pool reset happens outside timed wave).
    for (int i = 0; i < WARMUP_WAVES; i++) {
      pool.resetToInitialCreated(workload);
      OrchestratorRunResult warm = spec.waveRunner().apply(pool);
      if (expectedBaseline != null && !warm.summary().equals(expectedBaseline)) {
        throw new IllegalStateException("Warmup parity mismatch for " + spec.label());
      }
    }

    // 3. Measure steady-state wave throughput, 1,024-task p50/p99, transition allocs, and GC.
    double[] wallSamples = new double[MEASURED_WAVES];
    double[] p50Samples = new double[MEASURED_WAVES];
    double[] p99Samples = new double[MEASURED_WAVES];
    long[] allocSamples = new long[MEASURED_WAVES];
    long totalGcCount = 0L;
    long totalGcMs = 0L;

    for (int i = 0; i < MEASURED_WAVES; i++) {
      pool.resetToInitialCreated(workload);
      OrchestratorRunResult run = spec.waveRunner().apply(pool);
      if (expectedBaseline != null && !run.summary().equals(expectedBaseline)) {
        throw new IllegalStateException(
            "Measured parity mismatch on wave " + i + " for " + spec.label());
      }
      wallSamples[i] = run.wallMs();
      p50Samples[i] = run.taskP50Ms();
      p99Samples[i] = run.taskP99Ms();
      allocSamples[i] = run.allocatedBytes();
      totalGcCount += run.gcCount();
      totalGcMs += run.gcTimeMs();
    }

    // Release pool before testing next architecture.
    pool = null;
    settledUsedHeapBytes();

    double medWallMs = median(wallSamples);
    double medP50Ms = median(p50Samples);
    double medP99Ms = median(p99Samples);
    double medAllocMb = medianLong(allocSamples) / BYTES_PER_MIB;
    double throughputMEventsPerSec =
        (workload.totalEvents() / EVENTS_PER_MILLION) / (medWallMs / MS_PER_SECOND);
    double reconcile100mSec = (EVENTS_PER_100M / EVENTS_PER_MILLION) / throughputMEventsPerSec;

    System.out.printf(
        Locale.US,
        "%-40s | wall=%7.2f ms | thru=%6.2f M/s | task_p50=%5.3f ms | task_p99=%6.3f ms"
            + " | LiveHeap=%6.1f MB | TransAlloc=%7.1f MB/wave | GC=%3d (%4d ms) | 100M=%5.2f s%n",
        spec.label(),
        medWallMs,
        throughputMEventsPerSec,
        medP50Ms,
        medP99Ms,
        liveHeapMb,
        medAllocMb,
        totalGcCount,
        totalGcMs,
        reconcile100mSec);
  }

  private static void benchmarkGateway(String label, Supplier<GatewayCheckResult> run) {
    long warmupSink = 0L;
    for (int i = 0; i < WARMUP_WAVES; i++) {
      warmupSink ^= run.get().totalFeeCents();
    }
    if (warmupSink == Long.MIN_VALUE) {
      System.out.println(warmupSink);
    }
    double[] wallSamples = new double[MEASURED_WAVES];
    double[] p99Samples = new double[MEASURED_WAVES];
    long[] allocSamples = new long[MEASURED_WAVES];
    GatewayCheckResult last = null;
    for (int i = 0; i < MEASURED_WAVES; i++) {
      last = run.get();
      wallSamples[i] = last.wallMs();
      p99Samples[i] = last.taskP99Ms();
      allocSamples[i] = last.allocatedBytes();
    }
    double medWallMs = median(wallSamples);
    double medP99Ms = median(p99Samples);
    double cpuNsPerReq =
        ((medWallMs * NANOS_PER_MS) / last.processedRequests()) * WORKER_THREAD_COUNT;
    double shareOf120msPct =
        (cpuNsPerReq / (EXTERNAL_BANK_ROUND_TRIP_MS * NANOS_PER_MS)) * PERCENT_SCALE;
    double medAllocMb = medianLong(allocSamples) / BYTES_PER_MIB;

    System.out.printf(
        Locale.US,
        "%-40s | wall=%7.2f ms | task_p99=%5.3f ms | cpu_ns/req=%6.1f ns"
            + " | share_120ms_bank=%.6f%% | Alloc=%6.1f MB/wave | fees=%d%n",
        label,
        medWallMs,
        medP99Ms,
        cpuNsPerReq,
        shareOf120msPct,
        medAllocMb,
        last.totalFeeCents());
  }

  public static void main(String[] args) {
    System.out.printf(
        Locale.US,
        "=== Episode 22 Java %s Multi-Rail Payment Engine (%,d Intents, %,d Events, %,d Slices,"
            + " %d Cores) ===%nJVM Flags: %s%n",
        System.getProperty("java.version"),
        SCALE_INTENT_COUNT,
        PaymentDomain.SCALE_EVENT_COUNT,
        TASK_SLICE_COUNT,
        WORKER_THREAD_COUNT,
        ManagementFactory.getRuntimeMXBean().getInputArguments());

    MerchantPolicyCatalog catalog = PaymentDomain.buildMerchantPolicyCatalog();
    OpenRegistry registry = OpenRegistry.createProductionRegistry();
    PaymentWorkload workload =
        PaymentDomain.buildPaymentWorkload(WorkloadBuildConfig.productionScale());
    GatewayIdempotencyIndex idem = new GatewayIdempotencyIndex(workload);

    ExecutorService executor = Executors.newFixedThreadPool(WORKER_THREAD_COUNT);
    try {
      WaveExecutionConfig waveCfg =
          new WaveExecutionConfig(workload, catalog, registry, executor, WORKER_THREAD_COUNT);

      SealedRecordSessionPool refPool = new SealedRecordSessionPool(workload);
      PaymentLedgerSummary expected =
          PaymentOrchestratorEngine.executeSealedRecordOpenStrategy(waveCfg, refPool).summary();
      refPool = null;
      settledUsedHeapBytes();

      System.out.printf(
          Locale.US,
          "Canonical Ledger Parity Anchor: auth=%d cap=%d settle=%d fee=%d ref=%d rej=%d"
              + " audit=%s%n",
          expected.totalAuthorizedCents(),
          expected.totalCapturedCents(),
          expected.totalSettledNetCents(),
          expected.totalFeeCents(),
          expected.totalRefundedCents(),
          expected.rejectedIllegalTransitions(),
          Long.toUnsignedString(expected.stateAuditChecksum(), HEX_RADIX));

      System.out.println(
          "\n--- Steady-State 16-Core Wave Forensics (4.19M Intents / 16.78M Events / 1,024"
              + " Slices) ---");
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage1_FlagBased_Monolithic",
              () -> new FlagSoupSessionPool(workload),
              p -> PaymentOrchestratorEngine.executeFlagSoup(waveCfg, p)));
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage2A_ClassicGoF_StatefulHeap",
              () -> new StatefulGofSessionPool(workload),
              p -> PaymentOrchestratorEngine.executeStatefulGof(waveCfg, p)));
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage2B_ClassicGoF_FlyweightContext",
              () -> new FlyweightGofSessionPool(workload),
              p -> PaymentOrchestratorEngine.executeFlyweightGof(waveCfg, p)));
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage3A_OpenStrategy_SealedRecord",
              () -> new SealedRecordSessionPool(workload),
              p -> PaymentOrchestratorEngine.executeSealedRecordOpenStrategy(waveCfg, p)));
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage3B_OpenStrategy_CompactTagged",
              () -> new CompactTaggedSessionPool(workload),
              p -> PaymentOrchestratorEngine.executeCompactTaggedOpenStrategy(waveCfg, p)));
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage4A_ClosedSealedStrategy_SealedFSM",
              () -> new SealedRecordSessionPool(workload),
              p -> PaymentOrchestratorEngine.executeClosedSealedStrategy(waveCfg, p)));
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage4B_BatchedOpenStrategy_SealedFSM",
              () -> new SealedRecordSessionPool(workload, true),
              p -> PaymentOrchestratorEngine.executeBatchedOpenStrategySealed(waveCfg, p)));
      benchmarkArchitecture(
          workload,
          expected,
          new ArchitectureSpec<>(
              "Stage4C_BatchedOpenStrategy_CompactFSM",
              () -> new CompactTaggedSessionPool(workload, true),
              p -> PaymentOrchestratorEngine.executeBatchedOpenStrategyCompact(waveCfg, p)));

      System.out.println(
          "\n--- Stage 4 Macro Reality Check: Live Checkout Gateway (2.10M Requests, 16 Cores)"
              + " ---");
      benchmarkGateway(
          "Gateway_OpenInterfaceStrategy",
          () ->
              PaymentOrchestratorEngine.executeLiveGatewayCheck(
                  new LiveGatewayRunConfig(
                      workload, catalog, registry, idem, true, executor, WORKER_THREAD_COUNT)));
      benchmarkGateway(
          "Gateway_ClosedSealedStrategy",
          () ->
              PaymentOrchestratorEngine.executeLiveGatewayCheck(
                  new LiveGatewayRunConfig(
                      workload, catalog, registry, idem, false, executor, WORKER_THREAD_COUNT)));
    } finally {
      executor.shutdownNow();
    }
  }
}
