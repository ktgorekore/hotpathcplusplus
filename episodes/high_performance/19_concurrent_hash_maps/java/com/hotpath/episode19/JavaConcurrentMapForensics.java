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

package com.hotpath.episode19;

import java.io.BufferedReader;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CyclicBarrier;
import java.util.concurrent.locks.ReentrantReadWriteLock;

/**
 * Episode 19 Java 25 LTS gateway workflow benchmark &amp; {@code computeIfAbsent} trap suite for
 * {@code CloudEdgeGateway}.
 *
 * <p>Mirrors the C++20 {@code challenge.cc} stateless-safe gateway workflows bit-for-bit:
 *
 * <ul>
 *   <li>Workflow 1 ({@code RoutePolicyCache}): Read-through local cache of route and tenant
 *       policies backed by the control plane across Uniform, YCSB Zipfian ({@code s = 0.99}), and
 *       Hot-Route Spike ({@code 25%} of lookups hitting one popular route).
 *   <li>Workflow 2 ({@code ConnectionRateTable}): Ephemeral per-node active HTTP/2 &amp; QUIC
 *       stream and local DDoS token-bucket rate-limiter churn ({@code 40%} read, {@code 10%}
 *       in-place token decrement, {@code 25%} new stream insert, {@code 25%} disconnect/TTL erase),
 *       plus cooperative {@code helpTransfer} resize tail latency and {@code JEP 519} Compact
 *       Object Headers memory audit.
 *   <li>Workflow 3 ({@code computeIfAbsent} Read-Through Cache Miss Traps): Demonstrates why
 *       fetching from the control plane over a blocking RPC or querying a fallback policy key
 *       inside {@code computeIfAbsent} stalls colliding keys or throws {@code
 *       IllegalStateException: Recursive update}.
 * </ul>
 */
public final class JavaConcurrentMapForensics {

  /** Deterministic seed for read-through Route Policy Cache keys. */
  public static final long SEED_POLICIES = 0x504F4C49435919L;

  /** Deterministic seed for per-node Connection & Rate-Limit keys. */
  public static final long SEED_CONNECTIONS = 0x434F4E4E524154L;

  /** Deterministic seed for pre-timed heap aging fragmentation noise. */
  public static final long SEED_HEAP_AGING = 0x4147454448454150L;

  private JavaConcurrentMapForensics() {}

  /**
   * Mixes a 64-bit integer using Sebastiano Vigna's SplitMix64 finalizer.
   *
   * @param x input 64-bit word
   * @return well-avalanched 64-bit mixed integer
   */
  public static long splitMix64(long x) {
    x += 0x9E3779B97F4A7C15L;
    x = (x ^ (x >>> 30)) * 0xBF58476D1CE4E5B9L;
    x = (x ^ (x >>> 27)) * 0x94D049BB133111EBL;
    return x ^ (x >>> 31);
  }

  /** Deterministic PRNG matching C++20 {@code DeterministicRng}. */
  public static final class DeterministicRng {
    private long state;

    /**
     * Constructs the PRNG with an explicit seed.
     *
     * @param seed non-zero initial generator state
     */
    public DeterministicRng(long seed) {
      this.state = seed;
    }

    /**
     * Generates the next 64-bit pseudo-random word.
     *
     * @return next 64-bit word
     */
    public long nextU64() {
      state += 0x9E3779B97F4A7C15L;
      long z = state;
      z = (z ^ (z >>> 30)) * 0xBF58476D1CE4E5B9L;
      z = (z ^ (z >>> 27)) * 0x94D049BB133111EBL;
      return z ^ (z >>> 31);
    }

    /**
     * Generates a uniform double in {@code [0.0, 1.0)}.
     *
     * @return uniform floating-point sample
     */
    public double nextUnitDouble() {
      return (double) (nextU64() >>> 11) * (1.0 / 9007199254740992.0);
    }
  }

  /**
   * Composite 16B route key matching C++20 {@code RoutePolicyKey}.
   *
   * @param tenantId hashed tenant identifier
   * @param routeId route identifier
   */
  public record RoutePolicyKey(long tenantId, long routeId) {
    @Override
    public int hashCode() {
      long h1 = splitMix64(tenantId);
      long h2 = splitMix64(routeId ^ 0xD6E8FEB86659FD93L);
      long mixed = splitMix64(h1 ^ h2);
      return (int) (mixed ^ (mixed >>> 32));
    }
  }

  /**
   * Read-through route &amp; rate-tier policy matching C++20 {@code RoutePolicyValue}.
   *
   * @param policyRevision monotonic policy revision
   * @param rateLimitRps allowed requests per second
   * @param burstCapacity burst allowance tokens
   * @param featureBitmap feature rollout mask
   * @param circuitBreakerFlags circuit breaker state bits
   * @param syncedEpochNs last control-plane sync timestamp in nanoseconds
   * @param clusterFirstByte leading upstream cluster byte
   */
  public record RoutePolicyValue(
      long policyRevision,
      int rateLimitRps,
      int burstCapacity,
      long featureBitmap,
      long circuitBreakerFlags,
      long syncedEpochNs,
      byte clusterFirstByte) {
    /**
     * Computes a deterministic 64-bit observation digest.
     *
     * @return checksum contribution matching C++20 {@code RoutePolicyValue::Digest}
     */
    public long digest() {
      return policyRevision
          ^ (Integer.toUnsignedLong(rateLimitRps) << 16)
          ^ (Integer.toUnsignedLong(burstCapacity) << 32)
          ^ featureBitmap
          ^ circuitBreakerFlags
          ^ Byte.toUnsignedLong(clusterFirstByte);
    }
  }

  /**
   * Ephemeral per-node connection &amp; local token-bucket state matching C++20 {@code
   * ConnectionRateState}.
   *
   * @param connectedEpochNs connection open timestamp
   * @param clientHash hashed client endpoint identifier
   * @param lastPacketNs last packet timestamp in nanoseconds
   * @param tokensRemaining remaining local token-bucket credits
   * @param packetsForwarded cumulative packets forwarded on this stream
   * @param streamFlags HTTP/2 or QUIC stream bitset
   * @param protocolCode negotiated protocol status code
   * @param alpnFirstByte leading ALPN protocol byte
   */
  public record ConnectionRateState(
      long connectedEpochNs,
      long clientHash,
      long lastPacketNs,
      long tokensRemaining,
      long packetsForwarded,
      int streamFlags,
      int protocolCode,
      byte alpnFirstByte) {
    /**
     * Computes a deterministic 64-bit verification digest.
     *
     * @return checksum contribution matching C++20 {@code ConnectionRateState::Digest}
     */
    public long digest() {
      return connectedEpochNs
          ^ clientHash
          ^ tokensRemaining
          ^ (packetsForwarded << 7)
          ^ Integer.toUnsignedLong(streamFlags)
          ^ Byte.toUnsignedLong(alpnFirstByte);
    }

    /**
     * Returns an updated immutable {@code ConnectionRateState} with decremented token bucket and
     * incremented packet counter.
     *
     * @return updated {@code ConnectionRateState} snapshot
     */
    public ConnectionRateState consumeToken() {
      long nextTokens = (tokensRemaining > 0) ? (tokensRemaining - 1) : 0;
      return new ConnectionRateState(
          connectedEpochNs,
          clientHash,
          lastPacketNs,
          nextTokens,
          packetsForwarded + 1,
          streamFlags,
          protocolCode,
          alpnFirstByte);
    }
  }

  /**
   * Constructs a deterministic non-sequential {@code RoutePolicyKey} for a logical slot index.
   *
   * @param slot logical index
   * @return populated {@code RoutePolicyKey}
   */
  public static RoutePolicyKey makePolicyKey(long slot) {
    long tid = splitMix64(slot ^ SEED_POLICIES);
    long rid = splitMix64((slot + 1L) * 0x517CC1B727220A95L) & 0xFFFFL;
    return new RoutePolicyKey(tid, rid);
  }

  /**
   * Constructs an initial {@code RoutePolicyValue} for logical slot {@code slot}.
   *
   * @param slot logical index
   * @return populated {@code RoutePolicyValue}
   */
  public static RoutePolicyValue makePolicyValue(long slot) {
    return new RoutePolicyValue(
        1L + (slot & 0xFFL),
        (int) (500 + Long.remainderUnsigned(slot, 4500)),
        (int) (100 + Long.remainderUnsigned(slot, 900)),
        splitMix64(slot ^ 0xABCDEF0123456789L),
        slot & 0x7L,
        1700000000000000000L + slot * 1000L,
        (byte) ('A' + Long.remainderUnsigned(slot, 26)));
  }

  /**
   * Constructs a deterministic 64-bit connection/client-bucket ID for logical slot {@code slot}.
   *
   * @param slot logical connection index
   * @return non-sequential 64-bit connection key
   */
  public static long makeConnectionKey(long slot) {
    return splitMix64(slot ^ SEED_CONNECTIONS);
  }

  /**
   * Constructs an initial {@code ConnectionRateState} for logical slot {@code slot}.
   *
   * @param slot logical connection index
   * @return populated {@code ConnectionRateState}
   */
  public static ConnectionRateState makeConnectionValue(long slot) {
    return new ConnectionRateState(
        1L + (slot & 0x3FL),
        1000000L + Long.remainderUnsigned(slot, 500000),
        1700000000000000000L + slot * 500L,
        5000L + Long.remainderUnsigned(slot, 5000),
        slot & 0x1FL,
        (int) (1L + (slot & 0xFL)),
        200,
        (byte) ('a' + Long.remainderUnsigned(slot, 26)));
  }

  /** YCSB Scrambled Zipfian generator ({@code theta = 0.99}). */
  public static final class YcsbScrambledZipfian {
    private final int items;
    private final double alpha;
    private final double zeta2;
    private final double zetaN;
    private final double eta;

    /**
     * Precomputes Zeta normalization constants for {@code itemCount} items.
     *
     * @param itemCount number of items ({@code >= 2})
     * @param theta Zipfian skew exponent ({@code 0.99} in YCSB)
     */
    public YcsbScrambledZipfian(int itemCount, double theta) {
      this.items = itemCount;
      this.alpha = 1.0 / (1.0 - theta);
      this.zeta2 = 1.0 + Math.pow(0.5, theta);
      double sum = 0.0;
      for (int i = 1; i <= itemCount; i++) {
        sum += 1.0 / Math.pow(i, theta);
      }
      this.zetaN = sum;
      this.eta = (1.0 - Math.pow(2.0 / itemCount, 1.0 - theta)) / (1.0 - zeta2 / zetaN);
    }

    /**
     * Samples a scrambled power-law slot index in {@code [0, items)}.
     *
     * @param rng caller's deterministic PRNG
     * @return scrambled key index
     */
    public int nextIndex(DeterministicRng rng) {
      double u = rng.nextUnitDouble();
      double uz = u * zetaN;
      int rank;
      if (uz < 1.0) {
        rank = 0;
      } else if (uz < zeta2) {
        rank = 1;
      } else {
        rank = (int) (items * Math.pow(eta * u - eta + 1.0, alpha));
        if (rank >= items) {
          rank = items - 1;
        }
      }
      long scrambled = splitMix64(rank ^ 0x7F4A7C159E3779B9L);
      return (int) Long.remainderUnsigned(scrambled, items);
    }
  }

  /** Key skew distribution regimes mirrored from C++20 {@code KeySkewMode}. */
  public enum SkewMode {
    UNIFORM,
    ZIPF_099,
    HOT_ROUTE_25PCT
  }

  /** Pre-generated Workflow 1 route policy trace arrays per thread. */
  public static final class PolicyThreadTrace {
    public final RoutePolicyKey[] keys;
    public final int[] newRps;
    public final byte[] kinds; // 0 = Read, 1 = Upsert

    /**
     * Allocates trace arrays for {@code len} operations.
     *
     * @param len number of trace operations
     */
    public PolicyThreadTrace(int len) {
      this.keys = new RoutePolicyKey[len];
      this.newRps = new int[len];
      this.kinds = new byte[len];
    }
  }

  /** Pre-generated Workflow 2 connection &amp; rate-limit churn trace arrays per thread. */
  public static final class ConnectionThreadTrace {
    public final long[] rawKeys;
    public final Long[] preBoxedKeys;
    public final long[] args;
    public final byte[] kinds; // 0 = Read, 1 = Upsert, 2 = Erase, 3 = ConsumeToken

    /**
     * Allocates connection churn trace arrays for {@code len} operations.
     *
     * @param len number of trace operations
     */
    public ConnectionThreadTrace(int len) {
      this.rawKeys = new long[len];
      this.preBoxedKeys = new Long[len];
      this.args = new long[len];
      this.kinds = new byte[len];
    }
  }

  /** Default control-plane refresh write percentage for Workflow 1. */
  public static final int DEFAULT_POLICY_WRITE_PCT = 5;

  private static final double DEFAULT_ZIPF_THETA = 0.99;
  private static final int PERCENT_SCALE = 100;
  private static final int POLICY_MISS_PCT = 20;
  private static final int HOT_ROUTE_READ_DIVISOR = 4;
  private static final int BASE_REFRESH_RPS = 500;
  private static final int REFRESH_RPS_MODULUS = 4000;
  private static final int CHURN_READ_THRESHOLD_PCT = 40;
  private static final int CHURN_READ_PLUS_UPDATE_PCT = 50;
  private static final int CHURN_UPSERT_THRESHOLD_PCT = 75;
  private static final long POLICY_THREAD_SEED_STRIDE = 0x9E3779B97F4A7C15L;
  private static final long CONN_THREAD_SEED_STRIDE = 0xBF58476D1CE4E5B9L;

  /**
   * Cohesive trace generation configuration for Workflow 1 route policy caches.
   *
   * @param numThreads worker thread count
   * @param opsPerThread operations per thread
   * @param numKeys active policy population size
   * @param skew key distribution regime
   * @param writePct write percentage ({@code 0..100})
   */
  public record PolicyTraceOptions(
      int numThreads, int opsPerThread, int numKeys, SkewMode skew, int writePct) {}

  /**
   * Cohesive trace generation configuration for Workflow 2 connection churn tables.
   *
   * @param numThreads worker thread count
   * @param opsPerThread operations per thread
   * @param initialKeys initial active connection count
   * @param skew key distribution regime
   */
  public record ConnectionTraceOptions(
      int numThreads, int opsPerThread, int initialKeys, SkewMode skew) {}

  /**
   * Pre-generates Workflow 1 route policy cache traces matching C++20 {@code BuildPolicyTraces}.
   *
   * @param options trace generation configuration
   * @return per-thread trace array
   */
  public static PolicyThreadTrace[] buildPolicyTraces(PolicyTraceOptions options) {
    final int numThreads = options.numThreads();
    final int opsPerThread = options.opsPerThread();
    final int numKeys = options.numKeys();
    final SkewMode skew = options.skew();
    final int writePct = options.writePct();
    YcsbScrambledZipfian zipf = new YcsbScrambledZipfian(numKeys, DEFAULT_ZIPF_THETA);
    RoutePolicyKey hotRouteKey = makePolicyKey(0);
    RoutePolicyKey[] canonicalKeys = new RoutePolicyKey[numKeys];
    for (int i = 0; i < numKeys; i++) {
      canonicalKeys[i] = makePolicyKey(i);
    }

    PolicyThreadTrace[] traces = new PolicyThreadTrace[numThreads];
    for (int t = 0; t < numThreads; t++) {
      DeterministicRng rng =
          new DeterministicRng(SEED_POLICIES ^ ((t + 1L) * POLICY_THREAD_SEED_STRIDE));
      PolicyThreadTrace tr = new PolicyThreadTrace(opsPerThread);
      for (int i = 0; i < opsPerThread; i++) {
        long roll = Long.remainderUnsigned(rng.nextU64(), PERCENT_SCALE);
        boolean isWrite = roll < writePct;
        boolean isMiss =
            !isWrite
                && Long.remainderUnsigned(rng.nextU64(), PERCENT_SCALE) < POLICY_MISS_PCT
                && skew != SkewMode.HOT_ROUTE_25PCT;

        RoutePolicyKey k;
        if (isMiss) {
          long missSlot = numKeys + Long.remainderUnsigned(rng.nextU64(), numKeys);
          k = makePolicyKey(missSlot);
        } else if (skew == SkewMode.UNIFORM) {
          k = canonicalKeys[(int) Long.remainderUnsigned(rng.nextU64(), numKeys)];
        } else if (skew == SkewMode.ZIPF_099) {
          k = canonicalKeys[zipf.nextIndex(rng)];
        } else {
          if (!isWrite && Long.remainderUnsigned(rng.nextU64(), HOT_ROUTE_READ_DIVISOR) == 0) {
            k = hotRouteKey;
          } else {
            k = canonicalKeys[zipf.nextIndex(rng)];
          }
        }
        tr.keys[i] = k;
        tr.newRps[i] = BASE_REFRESH_RPS + ((i + t) % REFRESH_RPS_MODULUS);
        tr.kinds[i] = (byte) (isWrite ? 1 : 0);
      }
      traces[t] = tr;
    }
    return traces;
  }

  /**
   * Pre-generates Workflow 2 connection churn traces matching C++20 {@code
   * BuildConnectionChurnTraces}.
   *
   * @param options connection churn trace configuration
   * @return per-thread connection churn trace array
   */
  public static ConnectionThreadTrace[] buildConnectionTraces(ConnectionTraceOptions options) {
    final int numThreads = options.numThreads();
    final int opsPerThread = options.opsPerThread();
    final int initialKeys = options.initialKeys();
    final SkewMode skew = options.skew();
    int universe = initialKeys * 2;
    YcsbScrambledZipfian zipf = new YcsbScrambledZipfian(universe, DEFAULT_ZIPF_THETA);
    long hotKey = makeConnectionKey(0);
    Long[] canonicalBoxed = new Long[universe];
    long[] canonicalRaw = new long[universe];
    for (int i = 0; i < universe; i++) {
      long rk = makeConnectionKey(i);
      canonicalRaw[i] = rk;
      canonicalBoxed[i] = Long.valueOf(rk);
    }

    ConnectionThreadTrace[] traces = new ConnectionThreadTrace[numThreads];
    for (int t = 0; t < numThreads; t++) {
      DeterministicRng rng =
          new DeterministicRng(SEED_CONNECTIONS ^ ((t + 1L) * CONN_THREAD_SEED_STRIDE));
      ConnectionThreadTrace tr = new ConnectionThreadTrace(opsPerThread);
      for (int i = 0; i < opsPerThread; i++) {
        long opRoll = Long.remainderUnsigned(rng.nextU64(), PERCENT_SCALE);
        byte kind;
        if (opRoll < CHURN_READ_THRESHOLD_PCT) {
          kind = 0;
        } else if (opRoll < CHURN_READ_PLUS_UPDATE_PCT) {
          kind = 3;
        } else if (opRoll < CHURN_UPSERT_THRESHOLD_PCT) {
          kind = 1;
        } else {
          kind = 2;
        }

        int idx;
        if (skew == SkewMode.HOT_ROUTE_25PCT
            && kind == 0
            && Long.remainderUnsigned(rng.nextU64(), 2) == 0) {
          tr.rawKeys[i] = hotKey;
          tr.preBoxedKeys[i] = canonicalBoxed[0];
        } else {
          idx =
              (skew == SkewMode.UNIFORM)
                  ? (int) Long.remainderUnsigned(rng.nextU64(), universe)
                  : zipf.nextIndex(rng);
          tr.rawKeys[i] = canonicalRaw[idx];
          tr.preBoxedKeys[i] = canonicalBoxed[idx];
        }
        tr.args[i] = i + 1L;
        tr.kinds[i] = kind;
      }
      traces[t] = tr;
    }
    return traces;
  }

  /**
   * Populates {@code numKeys} route policy entries and optionally ages the JVM heap before timing.
   *
   * @param map target policy map
   * @param numKeys initial entry count
   * @param ageHeap whether to interleave transient fragmentation allocations
   */
  public static void populateAgedPolicyChm(
      Map<RoutePolicyKey, RoutePolicyValue> map, int numKeys, boolean ageHeap) {
    List<byte[]> retainedNoise = ageHeap ? new ArrayList<>(numKeys / 8) : List.of();
    DeterministicRng rng = new DeterministicRng(SEED_HEAP_AGING);
    for (int i = 0; i < numKeys; i++) {
      map.put(makePolicyKey(i), makePolicyValue(i));
      if (ageHeap && (i & 3) == 0) {
        byte[] noise = new byte[64 + (int) Long.remainderUnsigned(rng.nextU64(), 256)];
        noise[0] = (byte) i;
        if ((rng.nextU64() & 1L) == 0L) {
          retainedNoise.add(noise);
        }
      }
    }
    if (ageHeap) {
      retainedNoise.clear();
      System.gc();
    }
  }

  /**
   * Populates {@code numKeys} connection entries and optionally ages the JVM heap before timing.
   *
   * @param map target connection map
   * @param numKeys initial entry count
   * @param ageHeap whether to interleave transient fragmentation allocations
   */
  public static void populateAgedConnectionChm(
      ConcurrentHashMap<Long, ConnectionRateState> map, int numKeys, boolean ageHeap) {
    List<byte[]> retainedNoise = ageHeap ? new ArrayList<>(numKeys / 8) : List.of();
    DeterministicRng rng = new DeterministicRng(SEED_HEAP_AGING);
    for (int i = 0; i < numKeys; i++) {
      map.put(Long.valueOf(makeConnectionKey(i)), makeConnectionValue(i));
      if (ageHeap && (i & 3) == 0) {
        byte[] noise = new byte[64 + (int) Long.remainderUnsigned(rng.nextU64(), 256)];
        noise[0] = (byte) i;
        if ((rng.nextU64() & 1L) == 0L) {
          retainedNoise.add(noise);
        }
      }
    }
    if (ageHeap) {
      retainedNoise.clear();
      System.gc();
    }
  }

  /**
   * Summary metrics returned by a multi-threaded benchmark workload execution.
   *
   * @param mOpsPerSec aggregate throughput in millions of operations per second
   * @param checksum combined XOR verification digest
   * @param finalSize map entry count at completion
   */
  public record RunResult(double mOpsPerSec, long checksum, int finalSize) {}

  /**
   * Executes Workflow 1 on {@code ConcurrentHashMap} (lock-free {@code tabAt} reads).
   *
   * @param map populated policy map under test
   * @param traces per-thread pre-generated operation traces
   * @return throughput, verification checksum, and final entry count
   * @throws Exception if barrier synchronization or worker join is interrupted
   */
  public static RunResult executeChmPolicyWorkload(
      ConcurrentHashMap<RoutePolicyKey, RoutePolicyValue> map, PolicyThreadTrace[] traces)
      throws Exception {
    int nThreads = traces.length;
    CyclicBarrier barrier = new CyclicBarrier(nThreads + 1);
    long[] sums = new long[nThreads];
    Thread[] workers = new Thread[nThreads];

    for (int t = 0; t < nThreads; t++) {
      final int tid = t;
      workers[t] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    try {
                      barrier.await();
                    } catch (Exception e) {
                      throw new RuntimeException(e);
                    }
                    PolicyThreadTrace tr = traces[tid];
                    long acc = 0;
                    for (int i = 0; i < tr.keys.length; i++) {
                      if (tr.kinds[i] == 0) {
                        RoutePolicyValue v = map.get(tr.keys[i]);
                        if (v != null) {
                          acc ^= v.digest();
                        }
                      } else {
                        int rps = tr.newRps[i];
                        RoutePolicyValue base = makePolicyValue(rps);
                        map.put(
                            tr.keys[i],
                            new RoutePolicyValue(
                                base.policyRevision(),
                                rps,
                                base.burstCapacity(),
                                base.featureBitmap(),
                                base.circuitBreakerFlags(),
                                base.syncedEpochNs(),
                                base.clusterFirstByte()));
                        acc ^= rps;
                      }
                    }
                    sums[tid] = acc;
                  });
    }

    barrier.await();
    long t0 = System.nanoTime();
    for (Thread w : workers) {
      w.join();
    }
    double sec = (System.nanoTime() - t0) / 1.0e9;
    long cs = 0;
    for (long s : sums) {
      cs ^= s;
    }
    double totalOps = (double) nThreads * traces[0].keys.length;
    return new RunResult((totalOps / sec) / 1.0e6, cs, map.size());
  }

  /**
   * Executes Workflow 1 on a {@code ReentrantReadWriteLock}-guarded {@code HashMap} baseline.
   *
   * @param map populated policy map
   * @param rwLock shared read-write lock protecting {@code map}
   * @param traces per-thread pre-generated operation traces
   * @return throughput, verification checksum, and final entry count
   * @throws Exception if barrier synchronization or worker join is interrupted
   */
  public static RunResult executeRwLockPolicyWorkload(
      HashMap<RoutePolicyKey, RoutePolicyValue> map,
      ReentrantReadWriteLock rwLock,
      PolicyThreadTrace[] traces)
      throws Exception {
    int nThreads = traces.length;
    CyclicBarrier barrier = new CyclicBarrier(nThreads + 1);
    long[] sums = new long[nThreads];
    Thread[] workers = new Thread[nThreads];
    var rLock = rwLock.readLock();
    var wLock = rwLock.writeLock();

    for (int t = 0; t < nThreads; t++) {
      final int tid = t;
      workers[t] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    try {
                      barrier.await();
                    } catch (Exception e) {
                      throw new RuntimeException(e);
                    }
                    PolicyThreadTrace tr = traces[tid];
                    long acc = 0;
                    for (int i = 0; i < tr.keys.length; i++) {
                      if (tr.kinds[i] == 0) {
                        rLock.lock();
                        try {
                          RoutePolicyValue v = map.get(tr.keys[i]);
                          if (v != null) {
                            acc ^= v.digest();
                          }
                        } finally {
                          rLock.unlock();
                        }
                      } else {
                        int rps = tr.newRps[i];
                        RoutePolicyValue v = makePolicyValue(rps);
                        wLock.lock();
                        try {
                          map.put(tr.keys[i], v);
                        } finally {
                          wLock.unlock();
                        }
                        acc ^= rps;
                      }
                    }
                    sums[tid] = acc;
                  });
    }

    barrier.await();
    long t0 = System.nanoTime();
    for (Thread w : workers) {
      w.join();
    }
    double sec = (System.nanoTime() - t0) / 1.0e9;
    long cs = 0;
    for (long s : sums) {
      cs ^= s;
    }
    double totalOps = (double) nThreads * traces[0].keys.length;
    return new RunResult((totalOps / sec) / 1.0e6, cs, map.size());
  }

  /**
   * Executes Workflow 2 connection &amp; rate-limit churn on {@code ConcurrentHashMap}.
   *
   * @param map populated connection map under test
   * @param traces per-thread pre-generated connection churn traces
   * @param autoBoxRawLong when {@code true}, boxes raw {@code long} keys on every op
   * @return throughput, verification checksum, and final entry count
   * @throws Exception if barrier synchronization or worker join is interrupted
   */
  public static RunResult executeChmConnectionChurn(
      ConcurrentHashMap<Long, ConnectionRateState> map,
      ConnectionThreadTrace[] traces,
      boolean autoBoxRawLong)
      throws Exception {
    int nThreads = traces.length;
    CyclicBarrier barrier = new CyclicBarrier(nThreads + 1);
    long[] sums = new long[nThreads];
    Thread[] workers = new Thread[nThreads];

    for (int t = 0; t < nThreads; t++) {
      final int tid = t;
      workers[t] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    try {
                      barrier.await();
                    } catch (Exception e) {
                      throw new RuntimeException(e);
                    }
                    ConnectionThreadTrace tr = traces[tid];
                    long acc = 0;
                    for (int i = 0; i < tr.rawKeys.length; i++) {
                      Long key = autoBoxRawLong ? Long.valueOf(tr.rawKeys[i]) : tr.preBoxedKeys[i];
                      byte kind = tr.kinds[i];
                      if (kind == 0) {
                        ConnectionRateState c = map.get(key);
                        if (c != null) {
                          acc ^= c.digest();
                        }
                      } else if (kind == 3) {
                        ConnectionRateState updated =
                            map.computeIfPresent(key, (k, old) -> old.consumeToken());
                        if (updated != null) {
                          acc ^= updated.tokensRemaining();
                        }
                      } else if (kind == 1) {
                        map.put(key, makeConnectionValue(tr.args[i]));
                        acc ^= 1L;
                      } else {
                        if (map.remove(key) != null) {
                          acc ^= 2L;
                        }
                      }
                    }
                    sums[tid] = acc;
                  });
    }

    barrier.await();
    long t0 = System.nanoTime();
    for (Thread w : workers) {
      w.join();
    }
    double sec = (System.nanoTime() - t0) / 1.0e9;
    long cs = 0;
    for (long s : sums) {
      cs ^= s;
    }
    double totalOps = (double) nThreads * traces[0].rawKeys.length;
    return new RunResult((totalOps / sec) / 1.0e6, cs, map.size());
  }

  /**
   * Reads current process Resident Set Size ({@code VmRSS}) from {@code /proc/self/status}.
   *
   * @return resident memory in bytes
   */
  public static long readProcessVmRssBytes() {
    try (BufferedReader br = Files.newBufferedReader(Path.of("/proc/self/status"))) {
      String line;
      while ((line = br.readLine()) != null) {
        if (line.startsWith("VmRSS:")) {
          String digits = line.replaceAll("[^0-9]", "");
          return Long.parseLong(digits) * 1024L;
        }
      }
    } catch (Exception ignored) {
      // Fallback to JVM used heap if /proc unavailable
    }
    Runtime rt = Runtime.getRuntime();
    return rt.totalMemory() - rt.freeMemory();
  }

  private static double median(double[] vals) {
    double[] copy = vals.clone();
    Arrays.sort(copy);
    return copy[copy.length / 2];
  }

  private static void runWorkflow1RouteCache(int numKeys, int opsPerThread, int iters)
      throws Exception {
    int[] threadCounts = {1, 2, 4, 8, 16};

    // C2 JIT Warmup
    {
      ConcurrentHashMap<RoutePolicyKey, RoutePolicyValue> warm = new ConcurrentHashMap<>(16384);
      populateAgedPolicyChm(warm, 8192, false);
      PolicyThreadTrace[] wt =
          buildPolicyTraces(
              new PolicyTraceOptions(4, 25000, 8192, SkewMode.ZIPF_099, DEFAULT_POLICY_WRITE_PCT));
      for (int w = 0; w < 3; w++) {
        executeChmPolicyWorkload(warm, wt);
      }
    }

    for (SkewMode skew : SkewMode.values()) {
      int writePct = (skew == SkewMode.HOT_ROUTE_25PCT) ? 1 : DEFAULT_POLICY_WRITE_PCT;
      String label =
          switch (skew) {
            case UNIFORM -> "Uniform";
            case ZIPF_099 -> "Zipf_s0.99";
            case HOT_ROUTE_25PCT -> "HotRoute_25pct";
          };
      System.out.printf(
          "%n=== JAVA 25 WORKFLOW 1 ROUTE POLICY CACHE (%s, %dR/%dW, keys=%d, ops/T=%d) ===%n",
          label, PERCENT_SCALE - writePct, writePct, numKeys, opsPerThread);
      System.out.printf(
          "%-28s | %9s | %9s | %9s | %9s | %9s%n",
          "Engine", "1T (M/s)", "2T (M/s)", "4T (M/s)", "8T CCD0", "16T 2CCD");
      System.out.println("-".repeat(88));

      PolicyThreadTrace[][] tracesByTc = new PolicyThreadTrace[threadCounts.length][];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        tracesByTc[idx] =
            buildPolicyTraces(
                new PolicyTraceOptions(threadCounts[idx], opsPerThread, numKeys, skew, writePct));
      }

      // 1. ReentrantReadWriteLock + HashMap
      double[] rwMops = new double[threadCounts.length];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        HashMap<RoutePolicyKey, RoutePolicyValue> hm = new HashMap<>(numKeys * 2);
        populateAgedPolicyChm(hm, numKeys, false);
        ReentrantReadWriteLock rwl = new ReentrantReadWriteLock();
        double[] reps = new double[iters];
        for (int r = 0; r < iters; r++) {
          reps[r] = executeRwLockPolicyWorkload(hm, rwl, tracesByTc[idx]).mOpsPerSec();
        }
        rwMops[idx] = median(reps);
      }
      System.out.printf(
          "%-28s | %9.2f | %9.2f | %9.2f | %9.2f | %9.2f%n",
          "java_rwlock_hashmap", rwMops[0], rwMops[1], rwMops[2], rwMops[3], rwMops[4]);

      // 2. ConcurrentHashMap on Pre-Aged Heap
      double[] chmMops = new double[threadCounts.length];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        ConcurrentHashMap<RoutePolicyKey, RoutePolicyValue> chm =
            new ConcurrentHashMap<>(numKeys * 2);
        populateAgedPolicyChm(chm, numKeys, true);
        double[] reps = new double[iters];
        for (int r = 0; r < iters; r++) {
          reps[r] = executeChmPolicyWorkload(chm, tracesByTc[idx]).mOpsPerSec();
        }
        chmMops[idx] = median(reps);
      }
      System.out.printf(
          "%-28s | %9.2f | %9.2f | %9.2f | %9.2f | %9.2f%n",
          "java25_chm_aged_heap", chmMops[0], chmMops[1], chmMops[2], chmMops[3], chmMops[4]);
    }
  }

  private static void runWorkflow2ConnectionChurn(int numKeys, int opsPerThread, int iters)
      throws Exception {
    int[] threadCounts = {1, 4, 8, 16};

    // Warmup
    {
      ConcurrentHashMap<Long, ConnectionRateState> warm = new ConcurrentHashMap<>(16384);
      populateAgedConnectionChm(warm, 8192, false);
      ConnectionThreadTrace[] wt =
          buildConnectionTraces(new ConnectionTraceOptions(4, 25000, 8192, SkewMode.UNIFORM));
      for (int w = 0; w < 3; w++) {
        executeChmConnectionChurn(warm, wt, true);
      }
    }

    for (SkewMode skew : new SkewMode[] {SkewMode.UNIFORM, SkewMode.ZIPF_099}) {
      String label = (skew == SkewMode.UNIFORM) ? "Uniform" : "Zipf_s0.99";
      System.out.printf(
          "%n=== JAVA 25 WORKFLOW 2 CONNECTION & RATE-LIMIT CHURN (%s, 50R/25I/25E, init=%d)"
              + " ===%n",
          label, numKeys);
      System.out.printf(
          "%-28s | %9s | %9s | %9s | %9s%n",
          "Engine", "1T (M/s)", "4T (M/s)", "8T CCD0", "16T 2CCD");
      System.out.println("-".repeat(76));

      ConnectionThreadTrace[][] tracesByTc = new ConnectionThreadTrace[threadCounts.length][];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        tracesByTc[idx] =
            buildConnectionTraces(
                new ConnectionTraceOptions(threadCounts[idx], opsPerThread, numKeys, skew));
      }

      double[] mops = new double[threadCounts.length];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        double[] reps = new double[iters];
        for (int r = 0; r < iters; r++) {
          ConcurrentHashMap<Long, ConnectionRateState> chm = new ConcurrentHashMap<>(numKeys * 2);
          populateAgedConnectionChm(chm, numKeys, true);
          reps[r] = executeChmConnectionChurn(chm, tracesByTc[idx], false).mOpsPerSec();
        }
        mops[idx] = median(reps);
      }
      System.out.printf(
          "%-28s | %9.2f | %9.2f | %9.2f | %9.2f%n",
          "java25_chm", mops[0], mops[1], mops[2], mops[3]);
    }

    // Also run Workflow 4 Hot 25% & 100% 1-Key Read comparison on Java 25 CHM
    ConnectionThreadTrace[] hot25Traces =
        buildConnectionTraces(
            new ConnectionTraceOptions(16, opsPerThread, numKeys, SkewMode.HOT_ROUTE_25PCT));
    ConnectionThreadTrace[] oneKeyTraces = new ConnectionThreadTrace[16];
    Long hotBoxed = Long.valueOf(makeConnectionKey(0));
    long hotRaw = makeConnectionKey(0);
    for (int t = 0; t < 16; t++) {
      ConnectionThreadTrace ct = new ConnectionThreadTrace(opsPerThread);
      Arrays.fill(ct.rawKeys, hotRaw);
      Arrays.fill(ct.preBoxedKeys, hotBoxed);
      Arrays.fill(ct.kinds, (byte) 0);
      oneKeyTraces[t] = ct;
    }

    ConcurrentHashMap<Long, ConnectionRateState> chmH = new ConcurrentHashMap<>(numKeys * 2);
    populateAgedConnectionChm(chmH, numKeys, true);
    double[] rh = new double[iters];
    for (int r = 0; r < iters; r++) {
      rh[r] = executeChmConnectionChurn(chmH, hot25Traces, false).mOpsPerSec();
    }

    ConcurrentHashMap<Long, ConnectionRateState> chm1 = new ConcurrentHashMap<>(numKeys * 2);
    populateAgedConnectionChm(chm1, numKeys, true);
    double[] r1 = new double[iters];
    for (int r = 0; r < iters; r++) {
      r1[r] = executeChmConnectionChurn(chm1, oneKeyTraces, false).mOpsPerSec();
    }

    System.out.printf(
        "%nJAVA25_SKEW_CHECK | Hot25pct: %8.2f M/s | 100pct_1Key_Read: %8.2f M/s%n",
        median(rh), median(r1));
  }

  private static void runResizeTail() throws Exception {
    final int nThreads = 16;
    final int insertsPerThread = 65536; // 1,048,576 total inserts
    Long[][] keys = new Long[nThreads][insertsPerThread];
    ConnectionRateState[][] vals = new ConnectionRateState[nThreads][insertsPerThread];
    for (int t = 0; t < nThreads; t++) {
      int base = t * insertsPerThread;
      for (int i = 0; i < insertsPerThread; i++) {
        keys[t][i] = Long.valueOf(makeConnectionKey(base + i));
        vals[t][i] = makeConnectionValue(base + i);
      }
    }

    for (int w = 0; w < 2; w++) {
      ConcurrentHashMap<Long, ConnectionRateState> warm = new ConcurrentHashMap<>(64);
      for (int i = 0; i < 32768; i++) {
        warm.put(keys[0][i], vals[0][i]);
      }
    }
    System.gc();

    ConcurrentHashMap<Long, ConnectionRateState> map = new ConcurrentHashMap<>(64);
    int[][] latNs = new int[nThreads][insertsPerThread];
    CyclicBarrier barrier = new CyclicBarrier(nThreads + 1);
    Thread[] workers = new Thread[nThreads];

    for (int t = 0; t < nThreads; t++) {
      final int tid = t;
      workers[t] =
          Thread.ofPlatform()
              .start(
                  () -> {
                    try {
                      barrier.await();
                    } catch (Exception e) {
                      throw new RuntimeException(e);
                    }
                    for (int i = 0; i < insertsPerThread; i++) {
                      long s0 = System.nanoTime();
                      map.put(keys[tid][i], vals[tid][i]);
                      long ns = System.nanoTime() - s0;
                      latNs[tid][i] = (int) Math.min(ns, 2_000_000_000L);
                    }
                  });
    }

    barrier.await();
    long w0 = System.nanoTime();
    for (Thread w : workers) {
      w.join();
    }
    double sec = (System.nanoTime() - w0) / 1.0e9;

    int[] all = new int[nThreads * insertsPerThread];
    int pos = 0;
    for (int t = 0; t < nThreads; t++) {
      System.arraycopy(latNs[t], 0, all, pos, insertsPerThread);
      pos += insertsPerThread;
    }
    Arrays.sort(all);
    double mops = (all.length / sec) / 1.0e6;
    double p50Ns = all[(int) (all.length * 0.50)];
    double p99Ns = all[(int) (all.length * 0.99)];
    double p999Us = all[(int) (all.length * 0.999)] / 1000.0;
    double maxUs = all[all.length - 1] / 1000.0;

    System.out.println(
        "\n=== JAVA 25 UNRESERVED CONCURRENT RESIZE TAIL (16T, 64 -> 1,048,576, helpTransfer) ===");
    System.out.printf(
        "%-28s | %9.2f M/s | p50=%6.0f ns | p99=%6.0f ns | p99.9=%7.2f us | max=%8.2f us%n",
        "java25_chm_help_transfer", mops, p50Ns, p99Ns, p999Us, maxUs);
  }

  /**
   * Demonstrates real-world {@code ConcurrentHashMap.computeIfAbsent} read-through cache traps on
   * colliding hash bins (fallback route lookup throwing {@code IllegalStateException: Recursive
   * update}, and a 15 ms control-plane RPC fetch blocking unrelated routes in the same bin).
   *
   * @throws Exception if worker threads are interrupted
   */
  public static void runComputeIfAbsentTrapsDemo() throws Exception {
    System.out.println("\n=== JAVA 25 READ-THROUGH CACHE COMPUTEIFABSENT PRODUCTION TRAPS ===");
    record CollidingRouteKey(String route) {
      @Override
      public int hashCode() {
        return 0x12345678; // Distinct routes landing in the same hash bin
      }
    }

    // 1. Looking up a fallback default route inside computeIfAbsent throws on bin collision
    ConcurrentHashMap<CollidingRouteKey, Integer> policyCache = new ConcurrentHashMap<>(16);
    try {
      policyCache.computeIfAbsent(
          new CollidingRouteKey("/v2/tenant-payments"),
          k -> {
            int baseRps =
                policyCache.computeIfAbsent(new CollidingRouteKey("/v2/default-policy"), d -> 500);
            return baseRps * 2;
          });
    } catch (IllegalStateException ex) {
      System.out.printf(
          "[Trap 1: Fallback Lookup in computeIfAbsent] Caught %s: \"%s\"%n",
          ex.getClass().getSimpleName(), ex.getMessage());
    }

    // 2. Blocking 15 ms control-plane RPC inside computeIfAbsent stalls unrelated routes in bin
    ConcurrentHashMap<CollidingRouteKey, Integer> liveCache = new ConcurrentHashMap<>(64);
    liveCache.put(new CollidingRouteKey("/v2/existing-tenant"), 1000);

    CyclicBarrier bar = new CyclicBarrier(2);
    long[] unrelatedPutLatencyUs = new long[1];

    Thread controlPlaneFetcher =
        Thread.ofPlatform()
            .start(
                () -> {
                  try {
                    bar.await();
                  } catch (Exception ignored) {
                  }
                  liveCache.computeIfAbsent(
                      new CollidingRouteKey("/v2/cold-tenant"),
                      k -> {
                        // Simulate 15 ms control-plane RPC on cache miss while holding bin lock!
                        try {
                          Thread.sleep(15);
                        } catch (InterruptedException ignored) {
                        }
                        return 2500;
                      });
                });

    Thread unrelatedTenantUpdater =
        Thread.ofPlatform()
            .start(
                () -> {
                  try {
                    bar.await();
                    Thread.sleep(1);
                  } catch (Exception ignored) {
                  }
                  long t0 = System.nanoTime();
                  liveCache.put(new CollidingRouteKey("/v2/unrelated-tenant"), 4000);
                  unrelatedPutLatencyUs[0] = (System.nanoTime() - t0) / 1000L;
                });

    controlPlaneFetcher.join();
    unrelatedTenantUpdater.join();
    System.out.printf(
        "[Trap 2: Control-Plane RPC in computeIfAbsent] Unrelated route put() stalled for %d us"
            + " behind bin monitor!%n",
        unrelatedPutLatencyUs[0]);
  }

  private static void runIsolatedHeapAudit(String label, int numKeys) throws Exception {
    System.gc();
    Thread.sleep(50);
    Runtime rt = Runtime.getRuntime();
    long usedBefore = rt.totalMemory() - rt.freeMemory();
    long rssBefore = readProcessVmRssBytes();

    ConcurrentHashMap<Long, ConnectionRateState> map =
        new ConcurrentHashMap<>((int) (numKeys / 0.75) + 16);
    for (int i = 0; i < numKeys; i++) {
      map.put(Long.valueOf(makeConnectionKey(i)), makeConnectionValue(i));
    }

    System.gc();
    Thread.sleep(80);
    long usedAfter = rt.totalMemory() - rt.freeMemory();
    long rssAfter = readProcessVmRssBytes();
    long heapDelta = Math.max(0L, usedAfter - usedBefore);
    double heapMib = heapDelta / (1024.0 * 1024.0);
    double bytesPerEntry = (double) heapDelta / map.size();
    double rssMib = Math.max(0L, rssAfter - rssBefore) / (1024.0 * 1024.0);

    System.out.printf(
        "JAVA_MEM_AUDIT | %-22s | entries=%d | live_heap_mib=%.2f | bytes_per_entry=%.1f |"
            + " rss_delta_mib=%.2f%n",
        label, map.size(), heapMib, bytesPerEntry, rssMib);
  }

  private static void runPerfSingle(String workload, int numKeys, int opsPerThread)
      throws Exception {
    final int chunk = 65536;
    final int passes = Math.max(1, (opsPerThread + chunk - 1) / chunk);

    if (workload.equals("w1_zipf") || workload.equals("w1_unif") || workload.equals("w1_hot")) {
      SkewMode skew =
          workload.equals("w1_unif")
              ? SkewMode.UNIFORM
              : (workload.equals("w1_zipf") ? SkewMode.ZIPF_099 : SkewMode.HOT_ROUTE_25PCT);
      int wp = workload.equals("w1_hot") ? 1 : DEFAULT_POLICY_WRITE_PCT;
      ConcurrentHashMap<RoutePolicyKey, RoutePolicyValue> chm =
          new ConcurrentHashMap<>(numKeys * 2);
      populateAgedPolicyChm(chm, numKeys, true);
      PolicyThreadTrace[] base =
          buildPolicyTraces(new PolicyTraceOptions(16, chunk, numKeys, skew, wp));
      for (int w = 0; w < 3; w++) {
        executeChmPolicyWorkload(chm, base);
      }

      PolicyThreadTrace[] tr = new PolicyThreadTrace[16];
      for (int t = 0; t < 16; t++) {
        PolicyThreadTrace full = new PolicyThreadTrace(chunk * passes);
        for (int p = 0; p < passes; p++) {
          int off = p * chunk;
          System.arraycopy(base[t].keys, 0, full.keys, off, chunk);
          System.arraycopy(base[t].newRps, 0, full.newRps, off, chunk);
          System.arraycopy(base[t].kinds, 0, full.kinds, off, chunk);
        }
        tr[t] = full;
      }
      RunResult r = executeChmPolicyWorkload(chm, tr);
      System.out.printf(
          "PERF_SINGLE | java25_chm | %s | 16T=%.2f M/s | ops=%d | cs=0x%016x%n",
          workload, r.mOpsPerSec(), 16L * tr[0].keys.length, r.checksum());
      return;
    }
    if (workload.equals("w2_churn")) {
      ConcurrentHashMap<Long, ConnectionRateState> chm = new ConcurrentHashMap<>(numKeys * 2);
      populateAgedConnectionChm(chm, numKeys, true);
      ConnectionThreadTrace[] base =
          buildConnectionTraces(new ConnectionTraceOptions(16, chunk, numKeys, SkewMode.UNIFORM));
      for (int w = 0; w < 3; w++) {
        executeChmConnectionChurn(chm, base, false);
      }

      ConnectionThreadTrace[] tr = new ConnectionThreadTrace[16];
      for (int t = 0; t < 16; t++) {
        ConnectionThreadTrace full = new ConnectionThreadTrace(chunk * passes);
        for (int p = 0; p < passes; p++) {
          int off = p * chunk;
          System.arraycopy(base[t].rawKeys, 0, full.rawKeys, off, chunk);
          System.arraycopy(base[t].preBoxedKeys, 0, full.preBoxedKeys, off, chunk);
          System.arraycopy(base[t].args, 0, full.args, off, chunk);
          System.arraycopy(base[t].kinds, 0, full.kinds, off, chunk);
        }
        tr[t] = full;
      }
      RunResult r = executeChmConnectionChurn(chm, tr, false);
      System.out.printf(
          "PERF_SINGLE | java25_chm | %s | 16T=%.2f M/s | ops=%d | cs=0x%016x%n",
          workload, r.mOpsPerSec(), 16L * tr[0].rawKeys.length, r.checksum());
    }
  }

  /**
   * CLI entry point for Episode 19 Java 25 LTS benchmarks, memory audits, and trap demos.
   *
   * @param args CLI flags ({@code --mode}, {@code --workload}, {@code --label}, {@code --keys},
   *     {@code --ops_per_thread}, {@code --iters})
   * @throws Exception if a benchmark mode or thread barrier fails
   */
  public static void main(String[] args) throws Exception {
    String mode = "all";
    String workload = "w1_zipf";
    String label = "java25_default_headers";
    int keys = 524288;
    int opsPerThread = 250000;
    int iters = 3;

    for (String arg : args) {
      if (arg.startsWith("--mode=")) {
        mode = arg.substring("--mode=".length());
      } else if (arg.startsWith("--workload=")) {
        workload = arg.substring("--workload=".length());
      } else if (arg.startsWith("--label=")) {
        label = arg.substring("--label=".length());
      } else if (arg.startsWith("--keys=")) {
        keys = Integer.parseInt(arg.substring("--keys=".length()));
      } else if (arg.startsWith("--ops_per_thread=")) {
        opsPerThread = Integer.parseInt(arg.substring("--ops_per_thread=".length()));
      } else if (arg.startsWith("--iters=")) {
        iters = Integer.parseInt(arg.substring("--iters=".length()));
      }
    }

    switch (mode) {
      case "workflow1_route_cache" -> runWorkflow1RouteCache(keys, opsPerThread, iters);
      case "workflow2_connection_churn" -> runWorkflow2ConnectionChurn(keys, opsPerThread, iters);
      case "resize_tail" -> runResizeTail();
      case "traps" -> runComputeIfAbsentTrapsDemo();
      case "mem_audit" -> runIsolatedHeapAudit(label, keys);
      case "perf_single" -> runPerfSingle(workload, keys, opsPerThread);
      case "all" -> {
        runWorkflow1RouteCache(keys, opsPerThread, iters);
        runWorkflow2ConnectionChurn(keys, opsPerThread, iters);
        runResizeTail();
        runComputeIfAbsentTrapsDemo();
      }
      default -> throw new IllegalArgumentException("Unknown --mode=" + mode);
    }
  }
}
