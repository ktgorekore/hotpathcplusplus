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

import static com.hotpath.episode22.PaymentDomain.GATEWAY_CHECK_REQUEST_COUNT;
import static com.hotpath.episode22.PaymentDomain.GATEWAY_IDEMPOTENT_REPLAY_PCT;
import static com.hotpath.episode22.PaymentDomain.GATEWAY_TOTAL_IDEMPOTENCY_ENTRIES;
import static com.hotpath.episode22.PaymentDomain.INITIAL_CONFIRMATION_ATTEMPT;
import static com.hotpath.episode22.PaymentDomain.MAX_CONFIRMATION_ATTEMPTS;
import static com.hotpath.episode22.PaymentDomain.MISSING_SLOT_INDEX;
import static com.hotpath.episode22.PaymentDomain.PAYMENT_RAIL_COUNT;
import static com.hotpath.episode22.PaymentDomain.RAIL_BATCH_CAPACITY;

import com.hotpath.episode22.ClassicGofStates.FlagSoupRecord;
import com.hotpath.episode22.ClassicGofStates.FlyweightPaymentContext;
import com.hotpath.episode22.ClassicGofStates.OpenTransitionContext;
import com.hotpath.episode22.ClassicGofStates.StatefulCreated;
import com.hotpath.episode22.ClassicGofStates.StatefulGofState;
import com.hotpath.episode22.PaymentDomain.LedgerSummaryAccumulator;
import com.hotpath.episode22.PaymentDomain.MerchantPolicy;
import com.hotpath.episode22.PaymentDomain.MerchantPolicyCatalog;
import com.hotpath.episode22.PaymentDomain.PaymentEventType;
import com.hotpath.episode22.PaymentDomain.PaymentLedgerSummary;
import com.hotpath.episode22.PaymentDomain.PaymentRailId;
import com.hotpath.episode22.PaymentDomain.PaymentWorkload;
import com.hotpath.episode22.PaymentDomain.PrimitiveLongIntMap;
import com.hotpath.episode22.PaymentDomain.RailEvaluationRequest;
import com.hotpath.episode22.PaymentDomain.RailEvaluationResult;
import com.hotpath.episode22.PaymentDomain.SliceWorkload;
import com.hotpath.episode22.PaymentRailStrategy.ClosedRailPolicy;
import com.hotpath.episode22.PaymentRailStrategy.OpenRegistry;
import com.hotpath.episode22.PaymentState.Created;
import com.hotpath.episode22.PaymentState.Declined;
import com.hotpath.episode22.PaymentState.TransitionCommand;
import com.sun.management.ThreadMXBean;
import java.lang.management.GarbageCollectorMXBean;
import java.lang.management.ManagementFactory;
import java.util.Arrays;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Steady-state multi-core Java 25 LTS execution engine running all Episode 22 architectures (Stages
 * 1 through 4) across {@code 1,024} independent work slices with real {@code intentId} primitive
 * hash-table resolution, pre-allocated {@link SessionPool} tables, and JVM allocation/GC forensics.
 */
public final class PaymentOrchestratorEngine {

  private static final double NANOS_PER_MS = 1_000_000.0;
  private static final double PERCENTILE_P50 = 0.50;
  private static final double PERCENTILE_P99 = 0.99;
  private static final long PERCENT_SCALE = 100L;
  private static final int INITIAL_BATCH_GENERATION = 1;

  private static final ThreadMXBean THREAD_MX_BEAN =
      (ThreadMXBean) ManagementFactory.getThreadMXBean();
  private static final List<GarbageCollectorMXBean> GC_BEANS =
      ManagementFactory.getGarbageCollectorMXBeans();

  private PaymentOrchestratorEngine() {}

  // ===========================================================================
  // Cohesive Configuration & Result Records
  // ===========================================================================

  public record WaveExecutionConfig(
      PaymentWorkload workload,
      MerchantPolicyCatalog catalog,
      OpenRegistry registry,
      ExecutorService executor,
      int workerThreads) {}

  public record LiveGatewayRunConfig(
      PaymentWorkload workload,
      MerchantPolicyCatalog catalog,
      OpenRegistry registry,
      GatewayIdempotencyIndex idempotencyIndex,
      boolean useOpenInterface,
      ExecutorService executor,
      int workerThreads) {}

  public record OrchestratorRunResult(
      PaymentLedgerSummary summary,
      double wallMs,
      double taskP50Ms,
      double taskP99Ms,
      long allocatedBytes,
      long gcCount,
      long gcTimeMs) {}

  public record GatewayCheckResult(
      long processedRequests,
      long idempotentReplays,
      long totalFeeCents,
      double wallMs,
      double taskP50Ms,
      double taskP99Ms,
      double nsPerRequestCluster,
      long allocatedBytes) {}

  /** Unboxed per-slice idempotency cache for Stage 4 live gateway checks. */
  public static final class GatewayIdempotencyIndex {
    public final int requestsPerSlice;
    public final PrimitiveLongIntMap[] slices;

    public GatewayIdempotencyIndex(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      this.requestsPerSlice =
          Math.min(
              GATEWAY_CHECK_REQUEST_COUNT / Math.max(1, sliceCount),
              workload.slices()[0].intentCount);
      int idemPerSlice =
          Math.min(
              Math.max(1, GATEWAY_TOTAL_IDEMPOTENCY_ENTRIES / Math.max(1, sliceCount)),
              requestsPerSlice);
      this.slices = new PrimitiveLongIntMap[sliceCount];
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload slice = workload.slices()[s];
        PrimitiveLongIntMap map = new PrimitiveLongIntMap(idemPerSlice, MISSING_SLOT_INDEX);
        for (int i = 0; i < idemPerSlice; i++) {
          if ((i % PERCENT_SCALE) < GATEWAY_IDEMPOTENT_REPLAY_PCT) {
            map.put(slice.evExternalRefId[i], slice.evAmountCents[i]);
          }
        }
        this.slices[s] = map;
      }
    }
  }

  // ===========================================================================
  // Pre-Allocated Steady-State Session Pools (Separating Setup From Transitions)
  // ===========================================================================

  public interface SessionPool {
    void resetToInitialCreated(PaymentWorkload workload);
  }

  public static final class FlagSoupSessionPool implements SessionPool {
    public final FlagSoupRecord[][] slices;

    public FlagSoupSessionPool(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      this.slices = new FlagSoupRecord[sliceCount][];
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        FlagSoupRecord[] arr = new FlagSoupRecord[sw.intentCount];
        for (int i = 0; i < sw.intentCount; i++) {
          FlagSoupRecord rec = new FlagSoupRecord();
          rec.resetToCreated(sw.intentIds[i], sw.createdEpochsS[i], sw.initialAmountsCents[i]);
          arr[i] = rec;
        }
        this.slices[s] = arr;
      }
    }

    @Override
    public void resetToInitialCreated(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        FlagSoupRecord[] arr = slices[s];
        for (int i = 0; i < sw.intentCount; i++) {
          arr[i].resetToCreated(sw.intentIds[i], sw.createdEpochsS[i], sw.initialAmountsCents[i]);
        }
      }
    }
  }

  /** Production entity shell owning intent identity alongside classic GoF state reference. */
  public static final class StatefulPaymentIntent {
    public long intentId;
    public StatefulGofState state;

    public StatefulPaymentIntent(long intentId, StatefulGofState initialState) {
      this.intentId = intentId;
      this.state = initialState;
    }
  }

  public static final class StatefulGofSessionPool implements SessionPool {
    public final StatefulPaymentIntent[][] slices;

    public StatefulGofSessionPool(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      this.slices = new StatefulPaymentIntent[sliceCount][];
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        StatefulPaymentIntent[] arr = new StatefulPaymentIntent[sw.intentCount];
        for (int i = 0; i < sw.intentCount; i++) {
          arr[i] =
              new StatefulPaymentIntent(
                  sw.intentIds[i],
                  new StatefulCreated(sw.createdEpochsS[i], sw.initialAmountsCents[i]));
        }
        this.slices[s] = arr;
      }
    }

    @Override
    public void resetToInitialCreated(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        StatefulPaymentIntent[] arr = slices[s];
        for (int i = 0; i < sw.intentCount; i++) {
          arr[i].intentId = sw.intentIds[i];
          arr[i].state = new StatefulCreated(sw.createdEpochsS[i], sw.initialAmountsCents[i]);
        }
      }
    }
  }

  public static final class FlyweightGofSessionPool implements SessionPool {
    public final FlyweightPaymentContext[][] slices;

    public FlyweightGofSessionPool(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      this.slices = new FlyweightPaymentContext[sliceCount][];
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        FlyweightPaymentContext[] arr = new FlyweightPaymentContext[sw.intentCount];
        for (int i = 0; i < sw.intentCount; i++) {
          FlyweightPaymentContext ctx = new FlyweightPaymentContext();
          ctx.resetToCreated(sw.intentIds[i], sw.createdEpochsS[i], sw.initialAmountsCents[i]);
          arr[i] = ctx;
        }
        this.slices[s] = arr;
      }
    }

    @Override
    public void resetToInitialCreated(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        FlyweightPaymentContext[] arr = slices[s];
        for (int i = 0; i < sw.intentCount; i++) {
          arr[i].resetToCreated(sw.intentIds[i], sw.createdEpochsS[i], sw.initialAmountsCents[i]);
        }
      }
    }
  }

  /** Production entity shell owning intent identity alongside Java 25 sealed state record. */
  public static final class SealedPaymentIntent {
    public long intentId;
    public PaymentState state;

    public SealedPaymentIntent(long intentId, PaymentState initialState) {
      this.intentId = intentId;
      this.state = initialState;
    }
  }

  private static final class PendingRailBucket {
    final RailEvaluationRequest[] requests = new RailEvaluationRequest[RAIL_BATCH_CAPACITY];
    final RailEvaluationResult[] results = new RailEvaluationResult[RAIL_BATCH_CAPACITY];
    final int[] slotIndices = new int[RAIL_BATCH_CAPACITY];
    final int[] eventPositions = new int[RAIL_BATCH_CAPACITY];
    final boolean[] autoCaptures = new boolean[RAIL_BATCH_CAPACITY];
    int size = 0;
  }

  public static final class SealedRecordSessionPool implements SessionPool {
    public final SealedPaymentIntent[][] slices;
    final int[][] batchGenerationSlices;
    final PendingRailBucket[][] batchBucketSlices;

    public SealedRecordSessionPool(PaymentWorkload workload) {
      this(workload, false);
    }

    public SealedRecordSessionPool(PaymentWorkload workload, boolean enableBatchScratch) {
      int sliceCount = workload.slices().length;
      this.slices = new SealedPaymentIntent[sliceCount][];
      this.batchGenerationSlices = enableBatchScratch ? new int[sliceCount][] : null;
      this.batchBucketSlices = enableBatchScratch ? new PendingRailBucket[sliceCount][] : null;
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        SealedPaymentIntent[] arr = new SealedPaymentIntent[sw.intentCount];
        for (int i = 0; i < sw.intentCount; i++) {
          arr[i] =
              new SealedPaymentIntent(
                  sw.intentIds[i], new Created(sw.createdEpochsS[i], sw.initialAmountsCents[i]));
        }
        this.slices[s] = arr;
        if (enableBatchScratch) {
          this.batchGenerationSlices[s] = new int[sw.intentCount];
          PendingRailBucket[] buckets = new PendingRailBucket[PAYMENT_RAIL_COUNT];
          for (int r = 0; r < PAYMENT_RAIL_COUNT; r++) {
            buckets[r] = new PendingRailBucket();
          }
          this.batchBucketSlices[s] = buckets;
        }
      }
    }

    @Override
    public void resetToInitialCreated(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        SealedPaymentIntent[] arr = slices[s];
        for (int i = 0; i < sw.intentCount; i++) {
          arr[i].intentId = sw.intentIds[i];
          arr[i].state = new Created(sw.createdEpochsS[i], sw.initialAmountsCents[i]);
        }
        if (batchGenerationSlices != null) {
          Arrays.fill(batchGenerationSlices[s], 0);
          for (int r = 0; r < PAYMENT_RAIL_COUNT; r++) {
            batchBucketSlices[s][r].size = 0;
          }
        }
      }
    }
  }

  public static final class CompactTaggedSessionPool implements SessionPool {
    public final CompactTaggedStatePool[] slices;
    final int[][] batchGenerationSlices;
    final PendingRailBucket[][] batchBucketSlices;

    public CompactTaggedSessionPool(PaymentWorkload workload) {
      this(workload, false);
    }

    public CompactTaggedSessionPool(PaymentWorkload workload, boolean enableBatchScratch) {
      int sliceCount = workload.slices().length;
      this.slices = new CompactTaggedStatePool[sliceCount];
      this.batchGenerationSlices = enableBatchScratch ? new int[sliceCount][] : null;
      this.batchBucketSlices = enableBatchScratch ? new PendingRailBucket[sliceCount][] : null;
      for (int s = 0; s < sliceCount; s++) {
        SliceWorkload sw = workload.slices()[s];
        this.slices[s] = new CompactTaggedStatePool(sw);
        if (enableBatchScratch) {
          this.batchGenerationSlices[s] = new int[sw.intentCount];
          PendingRailBucket[] buckets = new PendingRailBucket[PAYMENT_RAIL_COUNT];
          for (int r = 0; r < PAYMENT_RAIL_COUNT; r++) {
            buckets[r] = new PendingRailBucket();
          }
          this.batchBucketSlices[s] = buckets;
        }
      }
    }

    @Override
    public void resetToInitialCreated(PaymentWorkload workload) {
      int sliceCount = workload.slices().length;
      for (int s = 0; s < sliceCount; s++) {
        slices[s].resetFromSlice(workload.slices()[s]);
        if (batchGenerationSlices != null) {
          Arrays.fill(batchGenerationSlices[s], 0);
          for (int r = 0; r < PAYMENT_RAIL_COUNT; r++) {
            batchBucketSlices[s][r].size = 0;
          }
        }
      }
    }
  }

  // ===========================================================================
  // Dynamic 1,024-Slice Work-Stealing Execution & Telemetry Harness
  // ===========================================================================

  @FunctionalInterface
  private interface SliceWorker {
    void runSlice(int sliceIndex, LedgerSummaryAccumulator ledger);
  }

  @FunctionalInterface
  private interface RailEvaluator {
    RailEvaluationResult evaluate(PaymentRailId railId, RailEvaluationRequest req);
  }

  private static long totalGcCount() {
    long total = 0L;
    for (GarbageCollectorMXBean bean : GC_BEANS) {
      long count = bean.getCollectionCount();
      if (count > 0L) {
        total += count;
      }
    }
    return total;
  }

  private static long totalGcTimeMs() {
    long total = 0L;
    for (GarbageCollectorMXBean bean : GC_BEANS) {
      long time = bean.getCollectionTime();
      if (time > 0L) {
        total += time;
      }
    }
    return total;
  }

  private static double computePercentile(double[] values, double quantile) {
    if (values.length == 0) {
      return 0.0;
    }
    double[] copy = Arrays.copyOf(values, values.length);
    Arrays.sort(copy);
    int idx = Math.min(copy.length - 1, (int) (quantile * (copy.length - 1)));
    return copy[idx];
  }

  private static OrchestratorRunResult runSlices(WaveExecutionConfig cfg, SliceWorker worker) {
    int sliceCount = cfg.workload().slices().length;
    LedgerSummaryAccumulator[] sliceLedgers = new LedgerSummaryAccumulator[sliceCount];
    double[] taskLatenciesMs = new double[sliceCount];
    AtomicLong totalAllocatedBytes = new AtomicLong(0L);

    long gcCountBefore = totalGcCount();
    long gcTimeBefore = totalGcTimeMs();
    long wallStart = System.nanoTime();

    if (cfg.workerThreads() <= 1 || cfg.executor() == null) {
      long allocStart = THREAD_MX_BEAN.getCurrentThreadAllocatedBytes();
      for (int s = 0; s < sliceCount; s++) {
        LedgerSummaryAccumulator ledger = new LedgerSummaryAccumulator();
        long t0 = System.nanoTime();
        worker.runSlice(s, ledger);
        long t1 = System.nanoTime();
        taskLatenciesMs[s] = (t1 - t0) / NANOS_PER_MS;
        sliceLedgers[s] = ledger;
      }
      totalAllocatedBytes.set(THREAD_MX_BEAN.getCurrentThreadAllocatedBytes() - allocStart);
    } else {
      int effectiveThreads = Math.min(cfg.workerThreads(), sliceCount);
      AtomicInteger nextSlice = new AtomicInteger(0);
      CountDownLatch latch = new CountDownLatch(effectiveThreads);
      for (int t = 0; t < effectiveThreads; t++) {
        cfg.executor()
            .execute(
                () -> {
                  long allocStart = THREAD_MX_BEAN.getCurrentThreadAllocatedBytes();
                  try {
                    int s;
                    while ((s = nextSlice.getAndIncrement()) < sliceCount) {
                      LedgerSummaryAccumulator ledger = new LedgerSummaryAccumulator();
                      long t0 = System.nanoTime();
                      worker.runSlice(s, ledger);
                      long t1 = System.nanoTime();
                      taskLatenciesMs[s] = (t1 - t0) / NANOS_PER_MS;
                      sliceLedgers[s] = ledger;
                    }
                  } finally {
                    totalAllocatedBytes.addAndGet(
                        THREAD_MX_BEAN.getCurrentThreadAllocatedBytes() - allocStart);
                    latch.countDown();
                  }
                });
      }
      try {
        latch.await();
      } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
        throw new IllegalStateException("Slice worker interrupted", e);
      }
    }

    long wallEnd = System.nanoTime();
    long gcCountDelta = totalGcCount() - gcCountBefore;
    long gcTimeDelta = totalGcTimeMs() - gcTimeBefore;

    LedgerSummaryAccumulator merged = new LedgerSummaryAccumulator();
    for (int s = 0; s < sliceCount; s++) {
      merged.mergeFrom(sliceLedgers[s]);
    }
    return new OrchestratorRunResult(
        merged.toImmutable(),
        (wallEnd - wallStart) / NANOS_PER_MS,
        computePercentile(taskLatenciesMs, PERCENTILE_P50),
        computePercentile(taskLatenciesMs, PERCENTILE_P99),
        totalAllocatedBytes.get(),
        gcCountDelta,
        gcTimeDelta);
  }

  private static RailEvaluationRequest prepareConfirmRequest(
      TransitionCommand cmd, MerchantPolicyCatalog catalog, int expectedAmountCents) {
    MerchantPolicy policy = catalog.findOrFallback(cmd.merchantId);
    cmd.autoCapture = policy.autoCapture();
    return new RailEvaluationRequest(
        cmd.intentId,
        cmd.merchantId,
        cmd.eventEpochS,
        expectedAmountCents,
        cmd.riskScore,
        cmd.nextAttempt,
        cmd.issuerRegion,
        policy);
  }

  // ===========================================================================
  // Stage 1: Boolean-Flag Record + Monolithic Rail Switch
  // ===========================================================================

  public static OrchestratorRunResult executeFlagSoup(
      WaveExecutionConfig cfg, FlagSoupSessionPool pool) {
    return runSlices(
        cfg,
        (s, ledger) -> {
          SliceWorkload slice = cfg.workload().slices()[s];
          FlagSoupRecord[] records = pool.slices[s];
          OpenTransitionContext ctx =
              new OpenTransitionContext(cfg.catalog(), cfg.registry(), ledger);
          int eventCount = slice.eventCount;
          for (int e = 0; e < eventCount; e++) {
            int idx = slice.intentIndex.getOrDefault(slice.evIntentId[e]);
            if (idx < 0) {
              ledger.rejectedIllegalTransitions++;
              continue;
            }
            ctx.cmd.loadFromSlice(slice, e);
            ClassicGofStates.applyFlagSoupEvent(records[idx], ctx);
          }

          int n = slice.intentCount;
          for (int i = 0; i < n; i++) {
            FlagSoupRecord rec = records[i];
            ledger.finalStateCounts[rec.classifyState().ordinal()]++;
            ledger.stateAuditChecksum ^= rec.auditFingerprint();
          }
        });
  }

  // ===========================================================================
  // Stage 2A: Open Strategy + Stateful Heap-Allocated GoF States
  // ===========================================================================

  public static OrchestratorRunResult executeStatefulGof(
      WaveExecutionConfig cfg, StatefulGofSessionPool pool) {
    return runSlices(
        cfg,
        (s, ledger) -> {
          SliceWorkload slice = cfg.workload().slices()[s];
          StatefulPaymentIntent[] intents = pool.slices[s];
          OpenTransitionContext ctx =
              new OpenTransitionContext(cfg.catalog(), cfg.registry(), ledger);
          int eventCount = slice.eventCount;
          for (int e = 0; e < eventCount; e++) {
            int idx = slice.intentIndex.getOrDefault(slice.evIntentId[e]);
            if (idx < 0) {
              ledger.rejectedIllegalTransitions++;
              continue;
            }
            StatefulPaymentIntent intent = intents[idx];
            ctx.cmd.loadFromSlice(slice, e);
            intent.state = intent.state.handleEvent(ctx);
          }

          int n = slice.intentCount;
          for (int i = 0; i < n; i++) {
            StatefulGofState st = intents[i].state;
            ledger.finalStateCounts[st.tag().ordinal()]++;
            ledger.stateAuditChecksum ^= st.auditFingerprint();
          }
        });
  }

  // ===========================================================================
  // Stage 2B: Open Strategy + Stateless Flyweight GoF Singletons + Fat Context
  // ===========================================================================

  public static OrchestratorRunResult executeFlyweightGof(
      WaveExecutionConfig cfg, FlyweightGofSessionPool pool) {
    return runSlices(
        cfg,
        (s, ledger) -> {
          SliceWorkload slice = cfg.workload().slices()[s];
          FlyweightPaymentContext[] contexts = pool.slices[s];
          OpenTransitionContext ctx =
              new OpenTransitionContext(cfg.catalog(), cfg.registry(), ledger);
          int eventCount = slice.eventCount;
          for (int e = 0; e < eventCount; e++) {
            int idx = slice.intentIndex.getOrDefault(slice.evIntentId[e]);
            if (idx < 0) {
              ledger.rejectedIllegalTransitions++;
              continue;
            }
            FlyweightPaymentContext entity = contexts[idx];
            ctx.cmd.loadFromSlice(slice, e);
            entity.currentState.handleEvent(entity, ctx);
          }

          int n = slice.intentCount;
          for (int i = 0; i < n; i++) {
            FlyweightPaymentContext entity = contexts[i];
            ledger.finalStateCounts[entity.currentState.tag().ordinal()]++;
            ledger.stateAuditChecksum ^= entity.currentState.auditFingerprint(entity);
          }
        });
  }

  // ===========================================================================
  // Stage 3A & Stage 4A: Closed Java 25 `sealed interface` + `record`
  // ===========================================================================

  private static OrchestratorRunResult executeSealedRecordWithEvaluator(
      WaveExecutionConfig cfg, SealedRecordSessionPool pool, RailEvaluator evaluator) {
    return runSlices(
        cfg,
        (s, ledger) -> {
          SliceWorkload slice = cfg.workload().slices()[s];
          SealedPaymentIntent[] intents = pool.slices[s];
          TransitionCommand cmd = new TransitionCommand();
          int eventCount = slice.eventCount;
          for (int e = 0; e < eventCount; e++) {
            int idx = slice.intentIndex.getOrDefault(slice.evIntentId[e]);
            if (idx < 0) {
              ledger.rejectedIllegalTransitions++;
              continue;
            }
            SealedPaymentIntent intent = intents[idx];
            PaymentState current = intent.state;
            cmd.loadFromSlice(slice, e);
            if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT) {
              if (current instanceof Created(_, var expectedAmount)) {
                cmd.nextAttempt = INITIAL_CONFIRMATION_ATTEMPT;
                RailEvaluationRequest req =
                    prepareConfirmRequest(cmd, cfg.catalog(), expectedAmount);
                cmd.railResult = evaluator.evaluate(cmd.railId, req);
              } else if (current instanceof Declined(_, var expectedAmount, _, var attemptCount)
                  && attemptCount < MAX_CONFIRMATION_ATTEMPTS) {
                cmd.nextAttempt = attemptCount + 1;
                RailEvaluationRequest req =
                    prepareConfirmRequest(cmd, cfg.catalog(), expectedAmount);
                cmd.railResult = evaluator.evaluate(cmd.railId, req);
              }
            }
            intent.state = PaymentState.applyTransition(current, cmd, ledger);
          }

          int n = slice.intentCount;
          for (int i = 0; i < n; i++) {
            PaymentState st = intents[i].state;
            ledger.finalStateCounts[PaymentState.tagOf(st).ordinal()]++;
            ledger.stateAuditChecksum ^= PaymentState.auditFingerprint(st);
          }
        });
  }

  /** Stage 3A: Open Strategy interface + Closed Java 25 sealed interface & records. */
  public static OrchestratorRunResult executeSealedRecordOpenStrategy(
      WaveExecutionConfig cfg, SealedRecordSessionPool pool) {
    return executeSealedRecordWithEvaluator(
        cfg, pool, (railId, req) -> cfg.registry().get(railId).evaluate(req));
  }

  /** Stage 4A: Closed sealed Strategy + Closed Java 25 sealed state machine. */
  public static OrchestratorRunResult executeClosedSealedStrategy(
      WaveExecutionConfig cfg, SealedRecordSessionPool pool) {
    return executeSealedRecordWithEvaluator(cfg, pool, ClosedRailPolicy::evaluateClosed);
  }

  // ===========================================================================
  // Stage 3B: Open Strategy + Flat Compact Tagged-Union State Pool
  // ===========================================================================

  public static OrchestratorRunResult executeCompactTaggedOpenStrategy(
      WaveExecutionConfig cfg, CompactTaggedSessionPool pool) {
    return runSlices(
        cfg,
        (s, ledger) -> {
          SliceWorkload slice = cfg.workload().slices()[s];
          CompactTaggedStatePool slicePool = pool.slices[s];
          TransitionCommand cmd = new TransitionCommand();
          int eventCount = slice.eventCount;
          for (int e = 0; e < eventCount; e++) {
            int idx = slice.intentIndex.getOrDefault(slice.evIntentId[e]);
            if (idx < 0) {
              ledger.rejectedIllegalTransitions++;
              continue;
            }
            cmd.loadFromSlice(slice, e);
            if (cmd.eventType == PaymentEventType.CONFIRM_PAYMENT
                && slicePool.canEvaluateConfirmation(idx)) {
              cmd.nextAttempt = slicePool.nextAttemptCount(idx);
              RailEvaluationRequest req =
                  prepareConfirmRequest(cmd, cfg.catalog(), slicePool.expectedAmountCents(idx));
              cmd.railResult = cfg.registry().get(cmd.railId).evaluate(req);
            }
            slicePool.applyTransition(idx, cmd, ledger);
          }

          slicePool.tallyFinalStates(ledger);
        });
  }

  // ===========================================================================
  // Stage 4B & Stage 4C: Rail-Partitioned Batched Open Strategy (`evaluateBatch`)
  // ===========================================================================

  private static PendingRailBucket[] resolveOrAllocateBuckets(
      PendingRailBucket[][] poolBuckets, int sliceIndex) {
    if (poolBuckets != null) {
      return poolBuckets[sliceIndex];
    }
    PendingRailBucket[] buckets = new PendingRailBucket[PAYMENT_RAIL_COUNT];
    for (int r = 0; r < PAYMENT_RAIL_COUNT; r++) {
      buckets[r] = new PendingRailBucket();
    }
    return buckets;
  }

  private record SliceExecutionContext(
      WaveExecutionConfig config, int sliceIndex, LedgerSummaryAccumulator ledger) {}

  private static final class SealedBatchContext {
    final SliceWorkload slice;
    final SealedPaymentIntent[] intents;
    final PendingRailBucket[] buckets;
    final int[] queuedGen;
    final OpenRegistry registry;
    final TransitionCommand cmd = new TransitionCommand();
    final LedgerSummaryAccumulator ledger;
    int activeGen = INITIAL_BATCH_GENERATION;

    SealedBatchContext(SliceExecutionContext ctx, SealedRecordSessionPool pool) {
      int s = ctx.sliceIndex();
      this.slice = ctx.config().workload().slices()[s];
      this.intents = pool.slices[s];
      this.buckets = resolveOrAllocateBuckets(pool.batchBucketSlices, s);
      this.queuedGen =
          pool.batchGenerationSlices != null
              ? pool.batchGenerationSlices[s]
              : new int[this.slice.intentCount];
      this.registry = ctx.config().registry();
      this.ledger = ctx.ledger();
    }

    void flushBucket(int railOrd) {
      PendingRailBucket bucket = buckets[railOrd];
      int count = bucket.size;
      if (count == 0) {
        return;
      }
      registry.getByOrdinal(railOrd).evaluateBatch(bucket.requests, bucket.results, count);
      for (int i = 0; i < count; i++) {
        int slotIdx = bucket.slotIndices[i];
        int evPos = bucket.eventPositions[i];
        cmd.loadFromSlice(slice, evPos);
        cmd.autoCapture = bucket.autoCaptures[i];
        cmd.railResult = bucket.results[i];
        intents[slotIdx].state = PaymentState.applyTransition(intents[slotIdx].state, cmd, ledger);
      }
      bucket.size = 0;
    }

    void flushAll() {
      for (int r = 0; r < PAYMENT_RAIL_COUNT; r++) {
        flushBucket(r);
      }
      activeGen++;
      if (activeGen == 0) {
        Arrays.fill(queuedGen, 0);
        activeGen = INITIAL_BATCH_GENERATION;
      }
    }
  }

  /** Stage 4B: Rail-partitioned batched open Strategy + Java 25 sealed records. */
  public static OrchestratorRunResult executeBatchedOpenStrategySealed(
      WaveExecutionConfig cfg, SealedRecordSessionPool pool) {
    return runSlices(
        cfg,
        (s, ledger) -> {
          SealedBatchContext batchCtx =
              new SealedBatchContext(new SliceExecutionContext(cfg, s, ledger), pool);
          SliceWorkload slice = batchCtx.slice;
          SealedPaymentIntent[] intents = batchCtx.intents;
          PendingRailBucket[] buckets = batchCtx.buckets;
          int[] queuedGen = batchCtx.queuedGen;
          int n = slice.intentCount;
          int eventCount = slice.eventCount;
          for (int e = 0; e < eventCount; e++) {
            int idx = slice.intentIndex.getOrDefault(slice.evIntentId[e]);
            if (idx < 0) {
              ledger.rejectedIllegalTransitions++;
              continue;
            }
            if (queuedGen[idx] == batchCtx.activeGen) {
              batchCtx.flushAll();
            }

            PaymentEventType evType = PaymentEventType.VALUES[slice.evType[e]];
            if (evType == PaymentEventType.CONFIRM_PAYMENT) {
              PaymentState current = intents[idx].state;
              int expectedAmount;
              int nextAttempt;
              if (current instanceof Created(_, var amt)) {
                expectedAmount = amt;
                nextAttempt = INITIAL_CONFIRMATION_ATTEMPT;
              } else if (current instanceof Declined(_, var amt, _, var attemptCount)
                  && attemptCount < MAX_CONFIRMATION_ATTEMPTS) {
                expectedAmount = amt;
                nextAttempt = attemptCount + 1;
              } else {
                ledger.rejectedIllegalTransitions++;
                continue;
              }

              batchCtx.cmd.loadFromSlice(slice, e);
              batchCtx.cmd.nextAttempt = nextAttempt;
              RailEvaluationRequest req =
                  prepareConfirmRequest(batchCtx.cmd, cfg.catalog(), expectedAmount);
              int railOrd = slice.evRailId[e];
              PendingRailBucket bucket = buckets[railOrd];
              int pos = bucket.size++;
              bucket.requests[pos] = req;
              bucket.slotIndices[pos] = idx;
              bucket.eventPositions[pos] = e;
              bucket.autoCaptures[pos] = batchCtx.cmd.autoCapture;
              queuedGen[idx] = batchCtx.activeGen;
              if (bucket.size == RAIL_BATCH_CAPACITY) {
                batchCtx.flushBucket(railOrd);
              }
              continue;
            }

            batchCtx.cmd.loadFromSlice(slice, e);
            intents[idx].state =
                PaymentState.applyTransition(intents[idx].state, batchCtx.cmd, ledger);
          }

          batchCtx.flushAll();

          for (int i = 0; i < n; i++) {
            PaymentState st = intents[i].state;
            ledger.finalStateCounts[PaymentState.tagOf(st).ordinal()]++;
            ledger.stateAuditChecksum ^= PaymentState.auditFingerprint(st);
          }
        });
  }

  private static final class CompactBatchContext {
    final SliceWorkload slice;
    final CompactTaggedStatePool slicePool;
    final PendingRailBucket[] buckets;
    final int[] queuedGen;
    final OpenRegistry registry;
    final TransitionCommand cmd = new TransitionCommand();
    final LedgerSummaryAccumulator ledger;
    int activeGen = INITIAL_BATCH_GENERATION;

    CompactBatchContext(SliceExecutionContext ctx, CompactTaggedSessionPool pool) {
      int s = ctx.sliceIndex();
      this.slice = ctx.config().workload().slices()[s];
      this.slicePool = pool.slices[s];
      this.buckets = resolveOrAllocateBuckets(pool.batchBucketSlices, s);
      this.queuedGen =
          pool.batchGenerationSlices != null
              ? pool.batchGenerationSlices[s]
              : new int[this.slice.intentCount];
      this.registry = ctx.config().registry();
      this.ledger = ctx.ledger();
    }

    void flushBucket(int railOrd) {
      PendingRailBucket bucket = buckets[railOrd];
      int count = bucket.size;
      if (count == 0) {
        return;
      }
      registry.getByOrdinal(railOrd).evaluateBatch(bucket.requests, bucket.results, count);
      for (int i = 0; i < count; i++) {
        int slotIdx = bucket.slotIndices[i];
        int evPos = bucket.eventPositions[i];
        cmd.loadFromSlice(slice, evPos);
        cmd.autoCapture = bucket.autoCaptures[i];
        cmd.railResult = bucket.results[i];
        slicePool.applyTransition(slotIdx, cmd, ledger);
      }
      bucket.size = 0;
    }

    void flushAll() {
      for (int r = 0; r < PAYMENT_RAIL_COUNT; r++) {
        flushBucket(r);
      }
      activeGen++;
      if (activeGen == 0) {
        Arrays.fill(queuedGen, 0);
        activeGen = INITIAL_BATCH_GENERATION;
      }
    }
  }

  /** Stage 4C: Rail-partitioned batched open Strategy + Compact tagged state pool. */
  public static OrchestratorRunResult executeBatchedOpenStrategyCompact(
      WaveExecutionConfig cfg, CompactTaggedSessionPool pool) {
    return runSlices(
        cfg,
        (s, ledger) -> {
          CompactBatchContext batchCtx =
              new CompactBatchContext(new SliceExecutionContext(cfg, s, ledger), pool);
          SliceWorkload slice = batchCtx.slice;
          CompactTaggedStatePool slicePool = batchCtx.slicePool;
          PendingRailBucket[] buckets = batchCtx.buckets;
          int[] queuedGen = batchCtx.queuedGen;
          int eventCount = slice.eventCount;
          for (int e = 0; e < eventCount; e++) {
            int idx = slice.intentIndex.getOrDefault(slice.evIntentId[e]);
            if (idx < 0) {
              ledger.rejectedIllegalTransitions++;
              continue;
            }
            if (queuedGen[idx] == batchCtx.activeGen) {
              batchCtx.flushAll();
            }

            PaymentEventType evType = PaymentEventType.VALUES[slice.evType[e]];
            if (evType == PaymentEventType.CONFIRM_PAYMENT) {
              if (!slicePool.canEvaluateConfirmation(idx)) {
                ledger.rejectedIllegalTransitions++;
                continue;
              }
              batchCtx.cmd.loadFromSlice(slice, e);
              batchCtx.cmd.nextAttempt = slicePool.nextAttemptCount(idx);
              RailEvaluationRequest req =
                  prepareConfirmRequest(
                      batchCtx.cmd, cfg.catalog(), slicePool.expectedAmountCents(idx));
              int railOrd = slice.evRailId[e];
              PendingRailBucket bucket = buckets[railOrd];
              int pos = bucket.size++;
              bucket.requests[pos] = req;
              bucket.slotIndices[pos] = idx;
              bucket.eventPositions[pos] = e;
              bucket.autoCaptures[pos] = batchCtx.cmd.autoCapture;
              queuedGen[idx] = batchCtx.activeGen;
              if (bucket.size == RAIL_BATCH_CAPACITY) {
                batchCtx.flushBucket(railOrd);
              }
              continue;
            }

            batchCtx.cmd.loadFromSlice(slice, e);
            slicePool.applyTransition(idx, batchCtx.cmd, ledger);
          }

          batchCtx.flushAll();
          slicePool.tallyFinalStates(ledger);
        });
  }

  // ===========================================================================
  // Stage 4 Macro Reality Check: Live Checkout Gateway Request Path
  // ===========================================================================

  public static GatewayCheckResult executeLiveGatewayCheck(LiveGatewayRunConfig cfg) {
    int sliceCount = cfg.workload().slices().length;
    int reqsPerSlice = cfg.idempotencyIndex().requestsPerSlice;
    long[] sliceProcessed = new long[sliceCount];
    long[] sliceReplays = new long[sliceCount];
    long[] sliceFees = new long[sliceCount];
    double[] taskLatenciesMs = new double[sliceCount];
    AtomicLong totalAllocatedBytes = new AtomicLong(0L);

    long wallStart = System.nanoTime();
    int effectiveThreads = Math.max(1, Math.min(cfg.workerThreads(), sliceCount));
    AtomicInteger nextSlice = new AtomicInteger(0);
    CountDownLatch latch = new CountDownLatch(effectiveThreads);

    for (int t = 0; t < effectiveThreads; t++) {
      cfg.executor()
          .execute(
              () -> {
                long allocStart = THREAD_MX_BEAN.getCurrentThreadAllocatedBytes();
                try {
                  TransitionCommand cmd = new TransitionCommand();
                  LedgerSummaryAccumulator localLedger = new LedgerSummaryAccumulator();
                  int s;
                  while ((s = nextSlice.getAndIncrement()) < sliceCount) {
                    long t0 = System.nanoTime();
                    SliceWorkload slice = cfg.workload().slices()[s];
                    PrimitiveLongIntMap idem = cfg.idempotencyIndex().slices[s];
                    long processed = 0L;
                    long replays = 0L;
                    long fees = 0L;

                    for (int i = 0; i < reqsPerSlice; i++) {
                      processed++;
                      int cachedAmount = idem.getOrDefault(slice.evExternalRefId[i]);
                      if (cachedAmount != MISSING_SLOT_INDEX) {
                        replays++;
                        fees += cachedAmount;
                        continue;
                      }
                      int idx = slice.intentIndex.getOrDefault(slice.evIntentId[i]);
                      if (idx < 0) {
                        continue;
                      }
                      PaymentState initial =
                          new Created(slice.createdEpochsS[idx], slice.initialAmountsCents[idx]);
                      cmd.loadFromSlice(slice, i);
                      cmd.nextAttempt = INITIAL_CONFIRMATION_ATTEMPT;
                      RailEvaluationRequest req =
                          prepareConfirmRequest(cmd, cfg.catalog(), slice.initialAmountsCents[idx]);
                      RailEvaluationResult railRes =
                          cfg.useOpenInterface()
                              ? cfg.registry().get(cmd.railId).evaluate(req)
                              : ClosedRailPolicy.evaluateClosed(cmd.railId, req);
                      cmd.railResult = railRes;
                      PaymentState next = PaymentState.applyTransition(initial, cmd, localLedger);
                      if (next != initial) {
                        fees += railRes.feeCents();
                      }
                    }
                    sliceProcessed[s] = processed;
                    sliceReplays[s] = replays;
                    sliceFees[s] = fees;
                    taskLatenciesMs[s] = (System.nanoTime() - t0) / NANOS_PER_MS;
                  }
                } finally {
                  totalAllocatedBytes.addAndGet(
                      THREAD_MX_BEAN.getCurrentThreadAllocatedBytes() - allocStart);
                  latch.countDown();
                }
              });
    }

    try {
      latch.await();
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      throw new IllegalStateException("Gateway slice worker interrupted", e);
    }

    long wallEnd = System.nanoTime();
    long totalProcessed = 0L;
    long totalReplays = 0L;
    long totalFees = 0L;
    for (int s = 0; s < sliceCount; s++) {
      totalProcessed += sliceProcessed[s];
      totalReplays += sliceReplays[s];
      totalFees += sliceFees[s];
    }
    double wallMs = (wallEnd - wallStart) / NANOS_PER_MS;
    double nsPerReq = totalProcessed > 0L ? (wallMs * NANOS_PER_MS) / totalProcessed : 0.0;
    return new GatewayCheckResult(
        totalProcessed,
        totalReplays,
        totalFees,
        wallMs,
        computePercentile(taskLatenciesMs, PERCENTILE_P50),
        computePercentile(taskLatenciesMs, PERCENTILE_P99),
        nsPerReq,
        totalAllocatedBytes.get());
  }
}
