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
 * Episode 19 Java 25 LTS forensic benchmark &amp; production concurrency trap suite for {@code
 * CloudEdgeGateway}.
 *
 * <p>Mirrors the C++20 {@code challenge.cc} workloads bit-for-bit (SplitMix64 key generation, YCSB
 * Scrambled Zipfian {@code s = 0.99}, Viral Single-Key Surge {@code 25%}, pre-timed heap aging,
 * {@code 50R/25I/25E} session eviction churn, unreserved 16-thread cooperative resize tail latency,
 * isolated {@code VmRSS} under standard &amp; {@code JEP 519} Compact Object Headers, and live
 * {@code computeIfAbsent} bin-lock / recursive-update demonstrations).
 */
public final class JavaConcurrentMapForensics {

  /** Deterministic seed for Story 1 Tenant Feature-Flag dataset. */
  public static final long SEED_POLICIES = 0x504F4C49435919L;

  /** Deterministic seed for Story 2 Session Eviction Cache dataset. */
  public static final long SEED_SESSIONS = 0x53455353494F4E19L;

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
   * Composite 16B payload key matching C++20 {@code TenantPolicyKey}.
   *
   * @param tenantId hashed tenant identifier
   * @param routeGroupId route group bucket identifier
   */
  public record TenantPolicyKey(long tenantId, long routeGroupId) {
    @Override
    public int hashCode() {
      long h1 = splitMix64(tenantId);
      long h2 = splitMix64(routeGroupId ^ 0xD6E8FEB86659FD93L);
      long mixed = splitMix64(h1 ^ h2);
      return (int) (mixed ^ (mixed >>> 32));
    }
  }

  /**
   * Feature-flag &amp; rate-limit policy matching C++20 {@code FeaturePolicyValue}.
   *
   * @param policyVersion monotonic policy revision
   * @param rateLimitRps allowed requests per second
   * @param burstTokens burst allowance tokens
   * @param rolloutBitmap feature rollout mask
   * @param circuitBreakerFlags circuit breaker state bits
   * @param updatedEpochNs last update timestamp in nanoseconds
   * @param regionFirstByte leading region tag byte
   */
  public record FeaturePolicyValue(
      long policyVersion,
      int rateLimitRps,
      int burstTokens,
      long rolloutBitmap,
      long circuitBreakerFlags,
      long updatedEpochNs,
      byte regionFirstByte) {
    /**
     * Computes a deterministic 64-bit observation digest.
     *
     * @return checksum contribution matching C++20 {@code FeaturePolicyValue::Digest}
     */
    public long digest() {
      return policyVersion
          ^ (Integer.toUnsignedLong(rateLimitRps) << 16)
          ^ (Integer.toUnsignedLong(burstTokens) << 32)
          ^ rolloutBitmap
          ^ circuitBreakerFlags
          ^ Byte.toUnsignedLong(regionFirstByte);
    }
  }

  /**
   * Session &amp; OAuth token record matching C++20 {@code SessionState}.
   *
   * @param sessionEpoch session generation epoch
   * @param userId authenticated user identifier
   * @param lastSeenNs last activity timestamp in nanoseconds
   * @param quotaRemaining remaining rate quota
   * @param requestsServed cumulative requests served
   * @param authScopeFlags OAuth scope bitset
   * @param statusCode HTTP status code
   * @param deviceFirstByte leading device fingerprint byte
   */
  public record SessionState(
      long sessionEpoch,
      long userId,
      long lastSeenNs,
      long quotaRemaining,
      long requestsServed,
      int authScopeFlags,
      int statusCode,
      byte deviceFirstByte) {
    /**
     * Computes a deterministic 64-bit verification digest.
     *
     * @return checksum contribution matching C++20 {@code SessionState::Digest}
     */
    public long digest() {
      return sessionEpoch
          ^ userId
          ^ quotaRemaining
          ^ (requestsServed << 7)
          ^ Integer.toUnsignedLong(authScopeFlags)
          ^ Byte.toUnsignedLong(deviceFirstByte);
    }

    /**
     * Returns an updated immutable {@code SessionState} with decremented quota and incremented
     * request counter.
     *
     * @return new {@code SessionState} snapshot
     */
    public SessionState decrementQuota() {
      long nextQuota = (quotaRemaining > 0) ? (quotaRemaining - 1) : 0;
      return new SessionState(
          sessionEpoch,
          userId,
          lastSeenNs,
          nextQuota,
          requestsServed + 1,
          authScopeFlags,
          statusCode,
          deviceFirstByte);
    }
  }

  /**
   * Constructs a deterministic non-sequential {@code TenantPolicyKey} for a logical slot index.
   *
   * @param slot logical index
   * @return populated {@code TenantPolicyKey}
   */
  public static TenantPolicyKey makePolicyKey(long slot) {
    long tid = splitMix64(slot ^ SEED_POLICIES);
    long rg = splitMix64((slot + 1L) * 0x517CC1B727220A95L) & 0xFFFFL;
    return new TenantPolicyKey(tid, rg);
  }

  /**
   * Constructs an initial {@code FeaturePolicyValue} for logical slot {@code slot}.
   *
   * @param slot logical index
   * @return populated {@code FeaturePolicyValue}
   */
  public static FeaturePolicyValue makePolicyValue(long slot) {
    return new FeaturePolicyValue(
        1L + (slot & 0xFFL),
        (int) (500 + Long.remainderUnsigned(slot, 4500)),
        (int) (100 + Long.remainderUnsigned(slot, 900)),
        splitMix64(slot ^ 0xABCDEF0123456789L),
        slot & 0x7L,
        1700000000000000000L + slot * 1000L,
        (byte) ('A' + Long.remainderUnsigned(slot, 26)));
  }

  /**
   * Constructs a deterministic 64-bit session token ID for logical slot {@code slot}.
   *
   * @param slot logical session index
   * @return non-sequential 64-bit session key
   */
  public static long makeSessionKey(long slot) {
    return splitMix64(slot ^ SEED_SESSIONS);
  }

  /**
   * Constructs an initial {@code SessionState} for logical slot {@code slot}.
   *
   * @param slot logical session index
   * @return populated {@code SessionState}
   */
  public static SessionState makeSessionValue(long slot) {
    return new SessionState(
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
    VIRAL_25PCT
  }

  /** Pre-generated Story 1 trace arrays per thread (avoids benchmark harness boxing overhead). */
  public static final class PolicyThreadTrace {
    public final TenantPolicyKey[] keys;
    public final int[] newRps;
    public final byte[] kinds; // 0 = Read, 1 = Upsert

    /**
     * Allocates trace arrays for {@code len} operations.
     *
     * @param len number of trace operations
     */
    public PolicyThreadTrace(int len) {
      this.keys = new TenantPolicyKey[len];
      this.newRps = new int[len];
      this.kinds = new byte[len];
    }
  }

  /** Pre-generated Story 2 session churn trace arrays per thread. */
  public static final class SessionThreadTrace {
    public final long[] rawKeys;
    public final Long[] preBoxedKeys;
    public final long[] args;
    public final byte[] kinds; // 0 = Read, 1 = Upsert, 2 = Erase, 3 = UpdateQuota

    /**
     * Allocates session churn trace arrays for {@code len} operations.
     *
     * @param len number of trace operations
     */
    public SessionThreadTrace(int len) {
      this.rawKeys = new long[len];
      this.preBoxedKeys = new Long[len];
      this.args = new long[len];
      this.kinds = new byte[len];
    }
  }

  /**
   * Pre-generates Story 1 policy directory traces matching C++20 {@code BuildPolicyTraces}.
   *
   * @param numThreads worker thread count
   * @param opsPerThread operations per thread
   * @param numKeys active policy population size
   * @param skew key distribution regime
   * @param writePct write percentage ({@code 0..100})
   * @return per-thread trace array
   */
  public static PolicyThreadTrace[] buildPolicyTraces(
      int numThreads, int opsPerThread, int numKeys, SkewMode skew, int writePct) {
    YcsbScrambledZipfian zipf = new YcsbScrambledZipfian(numKeys, 0.99);
    TenantPolicyKey viralKey = makePolicyKey(0);
    TenantPolicyKey[] canonicalKeys = new TenantPolicyKey[numKeys];
    for (int i = 0; i < numKeys; i++) {
      canonicalKeys[i] = makePolicyKey(i);
    }

    PolicyThreadTrace[] traces = new PolicyThreadTrace[numThreads];
    for (int t = 0; t < numThreads; t++) {
      DeterministicRng rng = new DeterministicRng(SEED_POLICIES ^ ((t + 1L) * 0x9E3779B97F4A7C15L));
      PolicyThreadTrace tr = new PolicyThreadTrace(opsPerThread);
      for (int i = 0; i < opsPerThread; i++) {
        long roll = Long.remainderUnsigned(rng.nextU64(), 100);
        boolean isWrite = roll < writePct;
        boolean isMiss =
            !isWrite
                && Long.remainderUnsigned(rng.nextU64(), 100) < 20
                && skew != SkewMode.VIRAL_25PCT;

        TenantPolicyKey k;
        if (isMiss) {
          long missSlot = numKeys + Long.remainderUnsigned(rng.nextU64(), numKeys);
          k = makePolicyKey(missSlot);
        } else if (skew == SkewMode.UNIFORM) {
          k = canonicalKeys[(int) Long.remainderUnsigned(rng.nextU64(), numKeys)];
        } else if (skew == SkewMode.ZIPF_099) {
          k = canonicalKeys[zipf.nextIndex(rng)];
        } else {
          if (!isWrite && Long.remainderUnsigned(rng.nextU64(), 4) == 0) {
            k = viralKey;
          } else {
            k = canonicalKeys[zipf.nextIndex(rng)];
          }
        }
        tr.keys[i] = k;
        tr.newRps[i] = 500 + ((i + t) % 4000);
        tr.kinds[i] = (byte) (isWrite ? 1 : 0);
      }
      traces[t] = tr;
    }
    return traces;
  }

  /**
   * Pre-generates Story 2 session eviction churn traces matching C++20 {@code
   * BuildSessionChurnTraces}.
   *
   * @param numThreads worker thread count
   * @param opsPerThread operations per thread
   * @param initialKeys initial active session count
   * @param skew key distribution regime
   * @return per-thread session churn trace array
   */
  public static SessionThreadTrace[] buildSessionTraces(
      int numThreads, int opsPerThread, int initialKeys, SkewMode skew) {
    int universe = initialKeys * 2;
    YcsbScrambledZipfian zipf = new YcsbScrambledZipfian(universe, 0.99);
    long viralKey = makeSessionKey(0);
    Long[] canonicalBoxed = new Long[universe];
    long[] canonicalRaw = new long[universe];
    for (int i = 0; i < universe; i++) {
      long rk = makeSessionKey(i);
      canonicalRaw[i] = rk;
      canonicalBoxed[i] = Long.valueOf(rk);
    }

    SessionThreadTrace[] traces = new SessionThreadTrace[numThreads];
    for (int t = 0; t < numThreads; t++) {
      DeterministicRng rng = new DeterministicRng(SEED_SESSIONS ^ ((t + 1L) * 0xBF58476D1CE4E5B9L));
      SessionThreadTrace tr = new SessionThreadTrace(opsPerThread);
      for (int i = 0; i < opsPerThread; i++) {
        long opRoll = Long.remainderUnsigned(rng.nextU64(), 100);
        byte kind;
        if (opRoll < 40) {
          kind = 0;
        } else if (opRoll < 50) {
          kind = 3;
        } else if (opRoll < 75) {
          kind = 1;
        } else {
          kind = 2;
        }

        int idx;
        if (skew == SkewMode.VIRAL_25PCT
            && kind == 0
            && Long.remainderUnsigned(rng.nextU64(), 2) == 0) {
          tr.rawKeys[i] = viralKey;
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
   * Populates {@code numKeys} policy entries and optionally ages the JVM heap before clearing
   * transient setup buffers.
   *
   * @param map target policy map
   * @param numKeys initial entry count
   * @param ageHeap whether to interleave transient fragmentation allocations
   */
  public static void populateAgedPolicyChm(
      Map<TenantPolicyKey, FeaturePolicyValue> map, int numKeys, boolean ageHeap) {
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
   * Populates {@code numKeys} session entries and optionally ages the JVM heap before timing.
   *
   * @param map target session map
   * @param numKeys initial entry count
   * @param ageHeap whether to interleave transient fragmentation allocations
   */
  public static void populateAgedSessionChm(
      ConcurrentHashMap<Long, SessionState> map, int numKeys, boolean ageHeap) {
    List<byte[]> retainedNoise = ageHeap ? new ArrayList<>(numKeys / 8) : List.of();
    DeterministicRng rng = new DeterministicRng(SEED_HEAP_AGING);
    for (int i = 0; i < numKeys; i++) {
      map.put(Long.valueOf(makeSessionKey(i)), makeSessionValue(i));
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
   * Executes Story 1 on {@code ConcurrentHashMap} (lock-free {@code tabAt} reads).
   *
   * @param map populated policy map under test
   * @param traces per-thread pre-generated operation traces
   * @return throughput, verification checksum, and final entry count
   * @throws Exception if barrier synchronization or worker join is interrupted
   */
  public static RunResult executeChmPolicyWorkload(
      ConcurrentHashMap<TenantPolicyKey, FeaturePolicyValue> map, PolicyThreadTrace[] traces)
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
                        FeaturePolicyValue v = map.get(tr.keys[i]);
                        if (v != null) {
                          acc ^= v.digest();
                        }
                      } else {
                        int rps = tr.newRps[i];
                        FeaturePolicyValue base = makePolicyValue(rps);
                        map.put(
                            tr.keys[i],
                            new FeaturePolicyValue(
                                base.policyVersion(),
                                rps,
                                base.burstTokens(),
                                base.rolloutBitmap(),
                                base.circuitBreakerFlags(),
                                base.updatedEpochNs(),
                                base.regionFirstByte()));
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
   * Executes Story 1 on a {@code ReentrantReadWriteLock}-guarded {@code HashMap} baseline.
   *
   * @param map populated policy map
   * @param rwLock shared read-write lock protecting {@code map}
   * @param traces per-thread pre-generated operation traces
   * @return throughput, verification checksum, and final entry count
   * @throws Exception if barrier synchronization or worker join is interrupted
   */
  public static RunResult executeRwLockPolicyWorkload(
      HashMap<TenantPolicyKey, FeaturePolicyValue> map,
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
                          FeaturePolicyValue v = map.get(tr.keys[i]);
                          if (v != null) {
                            acc ^= v.digest();
                          }
                        } finally {
                          rLock.unlock();
                        }
                      } else {
                        int rps = tr.newRps[i];
                        FeaturePolicyValue v = makePolicyValue(rps);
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
   * Executes Story 2 session eviction churn on {@code ConcurrentHashMap}.
   *
   * @param map populated session map under test
   * @param traces per-thread pre-generated session churn traces
   * @param autoBoxRawLong when {@code true}, boxes raw {@code long} keys on every op
   * @return throughput, verification checksum, and final entry count
   * @throws Exception if barrier synchronization or worker join is interrupted
   */
  public static RunResult executeChmSessionChurn(
      ConcurrentHashMap<Long, SessionState> map,
      SessionThreadTrace[] traces,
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
                    SessionThreadTrace tr = traces[tid];
                    long acc = 0;
                    for (int i = 0; i < tr.rawKeys.length; i++) {
                      Long key = autoBoxRawLong ? Long.valueOf(tr.rawKeys[i]) : tr.preBoxedKeys[i];
                      byte kind = tr.kinds[i];
                      if (kind == 0) {
                        SessionState s = map.get(key);
                        if (s != null) {
                          acc ^= s.digest();
                        }
                      } else if (kind == 3) {
                        SessionState updated =
                            map.computeIfPresent(key, (k, old) -> old.decrementQuota());
                        if (updated != null) {
                          acc ^= updated.quotaRemaining();
                        }
                      } else if (kind == 1) {
                        map.put(key, makeSessionValue(tr.args[i]));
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
   * Reads current process Resident Set Size ({@code VmRSS}) from {@code /proc/self/status}, falling
   * back to JVM used heap bytes if unavailable.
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

  private static void runStory1Scaling(int numKeys, int opsPerThread, int iters) throws Exception {
    int[] threadCounts = {1, 2, 4, 8, 16};

    // C2 JIT Warmup
    {
      ConcurrentHashMap<TenantPolicyKey, FeaturePolicyValue> warm = new ConcurrentHashMap<>(16384);
      populateAgedPolicyChm(warm, 8192, false);
      PolicyThreadTrace[] wt = buildPolicyTraces(4, 25000, 8192, SkewMode.ZIPF_099, 5);
      for (int w = 0; w < 3; w++) {
        executeChmPolicyWorkload(warm, wt);
      }
    }

    for (SkewMode skew : SkewMode.values()) {
      int writePct = (skew == SkewMode.VIRAL_25PCT) ? 1 : 5;
      System.out.printf(
          "%n=== JAVA 25 STORY 1 POLICY DIRECTORY (%s, %dR/%dW, keys=%d, ops/T=%d) ===%n",
          skew.name(), 100 - writePct, writePct, numKeys, opsPerThread);
      System.out.printf(
          "%-28s | %9s | %9s | %9s | %9s | %9s%n",
          "Engine", "1T (M/s)", "2T (M/s)", "4T (M/s)", "8T CCD0", "16T 2CCD");
      System.out.println("-".repeat(88));

      PolicyThreadTrace[][] tracesByTc = new PolicyThreadTrace[threadCounts.length][];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        tracesByTc[idx] =
            buildPolicyTraces(threadCounts[idx], opsPerThread, numKeys, skew, writePct);
      }

      // 1. ReentrantReadWriteLock + HashMap
      double[] rwMops = new double[threadCounts.length];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        HashMap<TenantPolicyKey, FeaturePolicyValue> hm = new HashMap<>(numKeys * 2);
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

      // 2. ConcurrentHashMap (Fresh TLAB vs Pre-Aged Heap)
      for (boolean aged : new boolean[] {false, true}) {
        double[] chmMops = new double[threadCounts.length];
        for (int idx = 0; idx < threadCounts.length; idx++) {
          ConcurrentHashMap<TenantPolicyKey, FeaturePolicyValue> chm =
              new ConcurrentHashMap<>(numKeys * 2);
          populateAgedPolicyChm(chm, numKeys, aged);
          double[] reps = new double[iters];
          for (int r = 0; r < iters; r++) {
            reps[r] = executeChmPolicyWorkload(chm, tracesByTc[idx]).mOpsPerSec();
          }
          chmMops[idx] = median(reps);
        }
        System.out.printf(
            "%-28s | %9.2f | %9.2f | %9.2f | %9.2f | %9.2f%n",
            aged ? "java25_chm_aged_heap" : "java25_chm_fresh_tlab",
            chmMops[0],
            chmMops[1],
            chmMops[2],
            chmMops[3],
            chmMops[4]);
      }
    }
  }

  private static void runStory2Churn(int numKeys, int opsPerThread, int iters) throws Exception {
    int[] threadCounts = {1, 4, 8, 16};

    // Warmup
    {
      ConcurrentHashMap<Long, SessionState> warm = new ConcurrentHashMap<>(16384);
      populateAgedSessionChm(warm, 8192, false);
      SessionThreadTrace[] wt = buildSessionTraces(4, 25000, 8192, SkewMode.UNIFORM);
      for (int w = 0; w < 3; w++) {
        executeChmSessionChurn(warm, wt, true);
      }
    }

    for (SkewMode skew : new SkewMode[] {SkewMode.UNIFORM, SkewMode.ZIPF_099}) {
      System.out.printf(
          "%n=== JAVA 25 STORY 2 SESSION EVICTION CHURN (%s, 50R/25I/25E, init=%d) ===%n",
          skew.name(), numKeys);
      System.out.printf(
          "%-28s | %9s | %9s | %9s | %9s%n",
          "Engine", "1T (M/s)", "4T (M/s)", "8T CCD0", "16T 2CCD");
      System.out.println("-".repeat(76));

      SessionThreadTrace[][] tracesByTc = new SessionThreadTrace[threadCounts.length][];
      for (int idx = 0; idx < threadCounts.length; idx++) {
        tracesByTc[idx] = buildSessionTraces(threadCounts[idx], opsPerThread, numKeys, skew);
      }

      for (boolean autoBox : new boolean[] {false, true}) {
        double[] mops = new double[threadCounts.length];
        for (int idx = 0; idx < threadCounts.length; idx++) {
          double[] reps = new double[iters];
          for (int r = 0; r < iters; r++) {
            ConcurrentHashMap<Long, SessionState> chm = new ConcurrentHashMap<>(numKeys * 2);
            populateAgedSessionChm(chm, numKeys, true);
            reps[r] = executeChmSessionChurn(chm, tracesByTc[idx], autoBox).mOpsPerSec();
          }
          mops[idx] = median(reps);
        }
        System.out.printf(
            "%-28s | %9.2f | %9.2f | %9.2f | %9.2f%n",
            autoBox ? "java25_chm_autobox_long" : "java25_chm_preboxed_key",
            mops[0],
            mops[1],
            mops[2],
            mops[3]);
      }
    }

    // Also run Story 3 Viral 25% & 100% 1-Key Read comparison on Java 25 CHM
    SessionThreadTrace[] viralTraces =
        buildSessionTraces(16, opsPerThread, numKeys, SkewMode.VIRAL_25PCT);
    SessionThreadTrace[] oneKeyTraces = new SessionThreadTrace[16];
    Long hotBoxed = Long.valueOf(makeSessionKey(0));
    long hotRaw = makeSessionKey(0);
    for (int t = 0; t < 16; t++) {
      SessionThreadTrace st = new SessionThreadTrace(opsPerThread);
      Arrays.fill(st.rawKeys, hotRaw);
      Arrays.fill(st.preBoxedKeys, hotBoxed);
      Arrays.fill(st.kinds, (byte) 0);
      oneKeyTraces[t] = st;
    }

    ConcurrentHashMap<Long, SessionState> chmV = new ConcurrentHashMap<>(numKeys * 2);
    populateAgedSessionChm(chmV, numKeys, true);
    double[] rv = new double[iters];
    for (int r = 0; r < iters; r++) {
      rv[r] = executeChmSessionChurn(chmV, viralTraces, false).mOpsPerSec();
    }

    ConcurrentHashMap<Long, SessionState> chm1 = new ConcurrentHashMap<>(numKeys * 2);
    populateAgedSessionChm(chm1, numKeys, true);
    double[] r1 = new double[iters];
    for (int r = 0; r < iters; r++) {
      r1[r] = executeChmSessionChurn(chm1, oneKeyTraces, false).mOpsPerSec();
    }

    System.out.printf(
        "%nJAVA25_SKEW_CHECK | Viral25pct: %8.2f M/s | 100pct_1Key_Read: %8.2f M/s%n",
        median(rv), median(r1));
  }

  private static void runResizeTail() throws Exception {
    final int nThreads = 16;
    final int insertsPerThread = 65536; // 1,048,576 total inserts
    Long[][] keys = new Long[nThreads][insertsPerThread];
    SessionState[][] vals = new SessionState[nThreads][insertsPerThread];
    for (int t = 0; t < nThreads; t++) {
      int base = t * insertsPerThread;
      for (int i = 0; i < insertsPerThread; i++) {
        keys[t][i] = Long.valueOf(makeSessionKey(base + i));
        vals[t][i] = makeSessionValue(base + i);
      }
    }

    // Warmup cooperative transfer()
    for (int w = 0; w < 2; w++) {
      ConcurrentHashMap<Long, SessionState> warm = new ConcurrentHashMap<>(64);
      for (int i = 0; i < 32768; i++) {
        warm.put(keys[0][i], vals[0][i]);
      }
    }
    System.gc();

    ConcurrentHashMap<Long, SessionState> map = new ConcurrentHashMap<>(64);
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
   * Demonstrates {@code ConcurrentHashMap.computeIfAbsent} recursive update and bin-monitor
   * blocking traps on colliding keys.
   *
   * @throws Exception if worker threads are interrupted
   */
  public static void runComputeIfAbsentTrapsDemo() throws Exception {
    System.out.println("\n=== JAVA 25 CONCURRENTHASHMAP.COMPUTEIFABSENT PRODUCTION TRAPS ===");
    record CollidingKey(int id) {
      @Override
      public int hashCode() {
        return 0x12345678; // Force distinct keys into the exact same hash bin
      }
    }

    // 1. Recursive update inside computeIfAbsent throws IllegalStateException on colliding bin
    ConcurrentHashMap<CollidingKey, Integer> routes = new ConcurrentHashMap<>(16);
    try {
      routes.computeIfAbsent(
          new CollidingKey(10),
          k -> {
            // Populating fallback route that hashes to the same bin while holding reservation!
            return routes.computeIfAbsent(new CollidingKey(20), k2 -> 100) + 1;
          });
    } catch (IllegalStateException ex) {
      System.out.printf(
          "[Trap 1: Recursive computeIfAbsent] Caught %s: \"%s\"%n",
          ex.getClass().getSimpleName(), ex.getMessage());
    }

    // 2. Slow callback inside computeIfAbsent blocks sibling keys sharing the bin monitor

    ConcurrentHashMap<CollidingKey, Long> authCache = new ConcurrentHashMap<>(64);
    authCache.put(new CollidingKey(1), 42L); // Establish bin head node `f`

    CyclicBarrier bar = new CyclicBarrier(2);
    long[] unrelatedPutLatencyUs = new long[1];

    Thread slowLoader =
        Thread.ofPlatform()
            .start(
                () -> {
                  try {
                    bar.await();
                  } catch (Exception ignored) {
                  }
                  authCache.computeIfAbsent(
                      new CollidingKey(2),
                      k -> {
                        // Simulate 15 ms remote JWKS / DB lookup inside computeIfAbsent!
                        try {
                          Thread.sleep(15);
                        } catch (InterruptedException ignored) {
                        }
                        return 99L;
                      });
                });

    Thread siblingWriter =
        Thread.ofPlatform()
            .start(
                () -> {
                  try {
                    bar.await();
                    Thread.sleep(1); // Let slowLoader enter synchronized(f) on bin head
                  } catch (Exception ignored) {
                  }
                  long t0 = System.nanoTime();
                  // Updating key #3 (unrelated key in same bin!) stalls waiting on synchronized(f)!
                  authCache.put(new CollidingKey(3), 77L);
                  unrelatedPutLatencyUs[0] = (System.nanoTime() - t0) / 1000L;
                });

    slowLoader.join();
    siblingWriter.join();
    System.out.printf(
        "[Trap 2: Slow I/O in computeIfAbsent] Unrelated key put() stalled for %d us behind bin"
            + " monitor!%n",
        unrelatedPutLatencyUs[0]);
  }

  private static void runIsolatedHeapAudit(String label, int numKeys) throws Exception {
    System.gc();
    Thread.sleep(50);
    Runtime rt = Runtime.getRuntime();
    long usedBefore = rt.totalMemory() - rt.freeMemory();
    long rssBefore = readProcessVmRssBytes();

    ConcurrentHashMap<Long, SessionState> map =
        new ConcurrentHashMap<>((int) (numKeys / 0.75) + 16);
    for (int i = 0; i < numKeys; i++) {
      map.put(Long.valueOf(makeSessionKey(i)), makeSessionValue(i));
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

    if (workload.equals("s1_zipf") || workload.equals("s1_unif") || workload.equals("s1_viral")) {
      SkewMode skew =
          workload.equals("s1_unif")
              ? SkewMode.UNIFORM
              : (workload.equals("s1_zipf") ? SkewMode.ZIPF_099 : SkewMode.VIRAL_25PCT);
      int wp = workload.equals("s1_viral") ? 1 : 5;
      ConcurrentHashMap<TenantPolicyKey, FeaturePolicyValue> chm =
          new ConcurrentHashMap<>(numKeys * 2);
      populateAgedPolicyChm(chm, numKeys, true);
      PolicyThreadTrace[] base = buildPolicyTraces(16, chunk, numKeys, skew, wp);
      // Full 3-round HotSpot C2 Tier-4 warmup before steady-state measurement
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
    if (workload.equals("s2_churn")) {
      ConcurrentHashMap<Long, SessionState> chm = new ConcurrentHashMap<>(numKeys * 2);
      populateAgedSessionChm(chm, numKeys, true);
      SessionThreadTrace[] base = buildSessionTraces(16, chunk, numKeys, SkewMode.UNIFORM);
      for (int w = 0; w < 3; w++) {
        executeChmSessionChurn(chm, base, false);
      }

      SessionThreadTrace[] tr = new SessionThreadTrace[16];
      for (int t = 0; t < 16; t++) {
        SessionThreadTrace full = new SessionThreadTrace(chunk * passes);
        for (int p = 0; p < passes; p++) {
          int off = p * chunk;
          System.arraycopy(base[t].rawKeys, 0, full.rawKeys, off, chunk);
          System.arraycopy(base[t].preBoxedKeys, 0, full.preBoxedKeys, off, chunk);
          System.arraycopy(base[t].args, 0, full.args, off, chunk);
          System.arraycopy(base[t].kinds, 0, full.kinds, off, chunk);
        }
        tr[t] = full;
      }
      RunResult r = executeChmSessionChurn(chm, tr, false);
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
    String workload = "s1_zipf";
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
      case "story1_scaling" -> runStory1Scaling(keys, opsPerThread, iters);
      case "story2_churn" -> runStory2Churn(keys, opsPerThread, iters);
      case "resize_tail" -> runResizeTail();
      case "traps" -> runComputeIfAbsentTrapsDemo();
      case "mem_audit" -> runIsolatedHeapAudit(label, keys);
      case "perf_single" -> runPerfSingle(workload, keys, opsPerThread);
      case "all" -> {
        runStory1Scaling(keys, opsPerThread, iters);
        runStory2Churn(keys, opsPerThread, iters);
        runResizeTail();
        runComputeIfAbsentTrapsDemo();
      }
      default -> throw new IllegalArgumentException("Unknown --mode=" + mode);
    }
  }
}
