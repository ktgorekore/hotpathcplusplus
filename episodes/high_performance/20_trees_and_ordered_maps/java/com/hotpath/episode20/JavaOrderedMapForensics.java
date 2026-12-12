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

package com.hotpath.episode20;

import it.unimi.dsi.fastutil.longs.Long2LongOpenHashMap;
import it.unimi.dsi.fastutil.longs.LongOpenHashSet;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.ConcurrentModificationException;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.NavigableMap;
import java.util.TreeMap;

/**
 * Episode 20 Java 25 LTS macro ordered-map benchmark &amp; trade-off suite for {@code
 * EventWindowEngine}.
 *
 * <p>Mirrors the C++20/23 {@code challenge.cc} macro service experiments across the three core
 * ordered designs:
 *
 * <ul>
 *   <li><b>Design 1 (Pointer-Linked Red-Black Tree):</b> {@link java.util.TreeMap} on an aged JVM
 *       heap (evaluated under both standard headers and {@code JEP 519} {@code
 *       -XX:+UseCompactObjectHeaders}).
 *   <li><b>Design 2 (Flat Sorted Arrays &amp; Buffered Snapshots):</b> Contrasts {@link ArrayList}
 *       of {@link ScheduledEvent} records (which still chases scattered heap object references on
 *       every step) against {@link ColumnarFlatSnapshot} ({@code long[]} Structure-of-Arrays,
 *       Apache Lucene / Prometheus TSDB style) and {@link BufferedColumnarWindow} (delta buffer +
 *       snapshot merge).
 *   <li><b>Design 3 (Array-Packed In-Memory B+Tree):</b> {@link PrimitiveBPlusTree} (32 primitive
 *       {@code long} slots per node, zero {@code Entry} or boxed {@code Long} objects, inspired by
 *       {@code org.apache.cassandra.utils.btree.BTree}).
 *   <li><b>Redis ZSET-Style Dual-Index Workflow:</b> Contrasts {@code TreeMap + HashMap<JobId,
 *       TsKey>} against {@code PrimitiveBPlusTree + Long2LongOpenHashMap} under mixed {@code
 *       WindowScan + Schedule + CancelByJobId} traffic, plus {@code TreeMap}'s fail-fast {@link
 *       ConcurrentModificationException} iterator invalidation check.
 * </ul>
 */
public final class JavaOrderedMapForensics {

  /** Realistic 2.0 ms HTTP/RPC service budget in nanoseconds for macro share filtering. */
  public static final double RPC_BUDGET_NS = 2_000_000.0;

  private JavaOrderedMapForensics() {}

  /**
   * Immutable scheduled event / usage record stored in {@code EventWindowEngine}.
   *
   * @param tsKey unique 64-bit sort key {@code (timestampUs << 20) | seq}
   * @param jobId logical scheduled job identifier
   * @param tenantId owning tenant identifier
   * @param usageUnits metered units aggregated by window queries
   * @param routeTier service routing tier
   * @param statusFlags active event bitmask
   */
  public record ScheduledEvent(
      long tsKey, long jobId, long tenantId, long usageUnits, int routeTier, int statusFlags) {}

  /** Comparator ordering {@link ScheduledEvent} records by unsigned/signed 64-bit {@code tsKey}. */
  public static final Comparator<ScheduledEvent> BY_TS_KEY =
      Comparator.comparingLong(ScheduledEvent::tsKey);

  /**
   * Sebastiano Vigna's SplitMix64 avalanche mixer (signed 64-bit order in Java; deterministic).
   *
   * @param x input 64-bit integer
   * @return avalanched 64-bit integer
   */
  public static long mixKey64(long x) {
    x += 0x9E3779B97F4A7C15L;
    x = (x ^ (x >>> 30)) * 0xBF58476D1CE4E5B9L;
    x = (x ^ (x >>> 27)) * 0x94D049BB133111EBL;
    return (x ^ (x >>> 31)) & Long.MAX_VALUE;
  }

  /** Deterministic SplitMix64 PRNG producing non-negative 64-bit sort keys. */
  public static final class SplitMixRng {
    private long state;

    /**
     * Constructs a deterministic PRNG.
     *
     * @param seed initial 64-bit seed
     */
    public SplitMixRng(long seed) {
      this.state = seed;
    }

    /**
     * Returns next non-negative 64-bit pseudo-random integer.
     *
     * @return non-negative {@code long}
     */
    public long nextPositiveLong() {
      long z = (state += 0x9E3779B97F4A7C15L);
      z = (z ^ (z >>> 30)) * 0xBF58476D1CE4E5B9L;
      z = (z ^ (z >>> 27)) * 0x94D049BB133111EBL;
      return (z ^ (z >>> 31)) & Long.MAX_VALUE;
    }

    /**
     * Returns deterministic index in {@code [0, bound)}.
     *
     * @param bound positive upper bound
     * @return index in {@code [0, bound)}
     */
    public int nextBounded(int bound) {
      return (int) (nextPositiveLong() % bound);
    }
  }

  /**
   * Builds a {@link ScheduledEvent} deterministically from its timestamp key and job ID.
   *
   * @param tsKey non-negative timestamp sort key
   * @param jobId logical job ID
   * @return populated {@link ScheduledEvent}
   */
  public static ScheduledEvent makeEvent(long tsKey, long jobId) {
    return new ScheduledEvent(
        tsKey,
        jobId,
        (tsKey >>> 12) & 0x3FFFL,
        10L + (tsKey & 0xFFL),
        (int) ((jobId >>> 4) & 0x7L),
        1);
  }

  /**
   * Generates {@code n} unique, non-negative 64-bit timestamp keys in pseudo-random order.
   *
   * @param n number of keys
   * @param seed deterministic seed
   * @return array of {@code n} unique keys
   */
  public static long[] generateUniqueKeys(int n, long seed) {
    SplitMixRng rng = new SplitMixRng(seed);
    long offset = rng.nextPositiveLong();
    long[] keys = new long[n];
    for (int i = 0; i < n; i++) {
      keys[i] = mixKey64(offset + i);
    }
    return keys;
  }

  /**
   * Generates {@code count} window query targets mixing exact hits and gaps.
   *
   * @param keys existing dataset keys
   * @param count query count
   * @param seed deterministic seed
   * @return query key array
   */
  public static long[] generateWindowQueries(long[] keys, int count, long seed) {
    SplitMixRng rng = new SplitMixRng(seed);
    long[] q = new long[count];
    for (int i = 0; i < count; i++) {
      if ((i & 1) == 0 && keys.length > 0) {
        q[i] = keys[rng.nextBounded(keys.length)];
      } else {
        q[i] = rng.nextPositiveLong();
      }
    }
    return q;
  }

  /**
   * Populates a {@link TreeMap} while interleaving mixed-size transient heap allocations so {@code
   * TreeMap.Entry} and {@link ScheduledEvent} nodes scatter across aged GC regions rather than
   * sitting contiguously in a fresh TLAB bump buffer.
   *
   * @param map target {@link TreeMap}
   * @param keys insertion keys
   * @param ageHeap whether to interleave heap-aging allocations
   */
  public static void populateAgedTreeMap(
      TreeMap<Long, ScheduledEvent> map, long[] keys, boolean ageHeap) {
    map.clear();
    if (!ageHeap) {
      for (int i = 0; i < keys.length; i++) {
        map.put(keys[i], makeEvent(keys[i], i + 1L));
      }
      return;
    }
    Object[] ring = new Object[4096];
    for (int i = 0; i < keys.length; i++) {
      map.put(keys[i], makeEvent(keys[i], i + 1L));
      if ((i & 3) == 0) {
        ring[(i >>> 2) & 4095] = new byte[48 + (i & 63)];
      }
    }
    Arrays.fill(ring, null);
  }

  // ===========================================================================
  // Design 2A: Naive Sorted ArrayList<ScheduledEvent> (Still Chases References)
  // ===========================================================================

  /**
   * Sorted {@link ArrayList} of {@link ScheduledEvent} records demonstrating why object-reference
   * arrays still suffer pointer-chasing cache misses on aged JVM heaps.
   */
  public static final class ObjectArrayListWindow {
    private final ArrayList<ScheduledEvent> events;

    /**
     * Bulk-sorts {@code events} after aging object allocations across the heap.
     *
     * @param keys timestamp keys
     * @param ageHeap whether to scatter record allocations across TLABs
     */
    public ObjectArrayListWindow(long[] keys, boolean ageHeap) {
      this.events = new ArrayList<>(keys.length);
      Object[] noise = ageHeap ? new Object[2048] : null;
      for (int i = 0; i < keys.length; i++) {
        events.add(makeEvent(keys[i], i + 1L));
        if (ageHeap && (i & 3) == 0) {
          noise[(i >>> 2) & 2047] = new long[8 + (i & 7)];
        }
      }
      if (noise != null) {
        Arrays.fill(noise, null);
      }
      events.sort(BY_TS_KEY);
    }

    /**
     * Finds index of first event with {@code tsKey >= target}.
     *
     * @param target lookup timestamp key
     * @return index in {@code [0, size()]}
     */
    public int lowerBoundIndex(long target) {
      int lo = 0;
      int hi = events.size();
      while (lo < hi) {
        int mid = (lo + hi) >>> 1;
        if (events.get(mid).tsKey() < target) {
          lo = mid + 1;
        } else {
          hi = mid;
        }
      }
      return lo;
    }

    /**
     * Aggregates {@code usageUnits} across up to {@code maxRows} ordered events from {@code
     * startTs}.
     *
     * @param startTs lower-bound timestamp
     * @param maxRows maximum rows scanned
     * @return sum of {@code usageUnits}
     */
    public long queryWindowUnits(long startTs, int maxRows) {
      int st = lowerBoundIndex(startTs);
      int en = Math.min(events.size(), st + maxRows);
      long sum = 0L;
      for (int i = st; i < en; i++) {
        sum += events.get(i).usageUnits();
      }
      return sum;
    }
  }

  // ===========================================================================
  // Design 2B: Columnar Primitive Flat Snapshot & BufferedColumnarWindow
  // ===========================================================================

  /**
   * Pure Java 25 Structure-of-Arrays flat sorted snapshot ({@code long[] keys}, {@code long[]
   * jobIds}, {@code long[] usageUnits}) mirroring C++23 {@code std::flat_map} and Apache Lucene /
   * Prometheus TSDB postings arrays with zero per-entry object headers.
   */
  public static final class ColumnarFlatSnapshot {
    private long[] keys;
    private long[] jobIds;
    private long[] usageUnits;
    private int size;

    /** Constructs an empty columnar snapshot. */
    public ColumnarFlatSnapshot() {
      this.keys = new long[0];
      this.jobIds = new long[0];
      this.usageUnits = new long[0];
      this.size = 0;
    }

    /**
     * Bulk-builds a sorted columnar snapshot from unsorted {@code keys}.
     *
     * @param rawKeys unsorted unique keys
     */
    public void buildFromKeys(long[] rawKeys) {
      int n = rawKeys.length;
      Integer[] order = new Integer[n];
      for (int i = 0; i < n; i++) {
        order[i] = i;
      }
      Arrays.sort(order, (a, b) -> Long.compare(rawKeys[a], rawKeys[b]));
      this.keys = new long[n];
      this.jobIds = new long[n];
      this.usageUnits = new long[n];
      this.size = n;
      for (int i = 0; i < n; i++) {
        int idx = order[i];
        long k = rawKeys[idx];
        this.keys[i] = k;
        this.jobIds[i] = idx + 1L;
        this.usageUnits[i] = 10L + (k & 0xFFL);
      }
    }

    /** Cohesive bundle of pre-sorted parallel primitive columns. */
    public record SortedColumns(
        long[] sortedKeys, long[] sortedJobs, long[] sortedUnits, int count) {}

    /**
     * Assigns pre-sorted primitive buffers directly.
     *
     * @param columns pre-sorted parallel primitive columns and active count
     */
    public void assignSorted(SortedColumns columns) {
      this.keys = columns.sortedKeys();
      this.jobIds = columns.sortedJobs();
      this.usageUnits = columns.sortedUnits();
      this.size = columns.count();
    }

    /**
     * Returns active element count.
     *
     * @return stored event count
     */
    public int size() {
      return size;
    }

    /**
     * Binary-searches {@code keys} for the first index {@code >= target}.
     *
     * @param target lookup timestamp
     * @return first index in {@code [0, size]}
     */
    public int lowerBoundIndex(long target) {
      int idx = Arrays.binarySearch(keys, 0, size, target);
      return idx >= 0 ? idx : -idx - 1;
    }

    /**
     * Reads {@code usageUnits} at {@code idx}.
     *
     * @param idx element index
     * @return usage units
     */
    public long usageAt(int idx) {
      return usageUnits[idx];
    }

    /**
     * Sums {@code usageUnits} across up to {@code maxRows} contiguous entries from {@code startTs}.
     *
     * @param startTs lower-bound timestamp
     * @param maxRows maximum window length
     * @return aggregated usage units
     */
    public long queryWindowUnits(long startTs, int maxRows) {
      int st = lowerBoundIndex(startTs);
      int en = Math.min(size, st + maxRows);
      long sum = 0L;
      for (int i = st; i < en; i++) {
        sum += usageUnits[i];
      }
      return sum;
    }

    /**
     * Naive single-element sorted insert shifting trailing primitive slots ({@code
     * System.arraycopy}).
     *
     * @param tsKey sort key
     * @param jobId job ID
     * @param units usage units
     */
    public void insertOrAssign(long tsKey, long jobId, long units) {
      int idx = lowerBoundIndex(tsKey);
      if (idx < size && keys[idx] == tsKey) {
        jobIds[idx] = jobId;
        usageUnits[idx] = units;
        return;
      }
      if (size == keys.length) {
        int newCap = Math.max(16, keys.length * 2);
        keys = Arrays.copyOf(keys, newCap);
        jobIds = Arrays.copyOf(jobIds, newCap);
        usageUnits = Arrays.copyOf(usageUnits, newCap);
      }
      int move = size - idx;
      if (move > 0) {
        System.arraycopy(keys, idx, keys, idx + 1, move);
        System.arraycopy(jobIds, idx, jobIds, idx + 1, move);
        System.arraycopy(usageUnits, idx, usageUnits, idx + 1, move);
      }
      keys[idx] = tsKey;
      jobIds[idx] = jobId;
      usageUnits[idx] = units;
      size++;
    }

    /**
     * Naive single-element sorted erase shifting trailing slots left.
     *
     * @param tsKey key to remove
     * @return true if removed
     */
    public boolean erase(long tsKey) {
      int idx = lowerBoundIndex(tsKey);
      if (idx >= size || keys[idx] != tsKey) {
        return false;
      }
      int move = size - idx - 1;
      if (move > 0) {
        System.arraycopy(keys, idx + 1, keys, idx, move);
        System.arraycopy(jobIds, idx + 1, jobIds, idx, move);
        System.arraycopy(usageUnits, idx + 1, usageUnits, idx, move);
      }
      size--;
      return true;
    }
  }

  /**
   * Prometheus TSDB / RocksDB-style Buffered Columnar Snapshot Engine in Java 25: pairs an
   * immutable {@link ColumnarFlatSnapshot} with a small bounded delta buffer + primitive tombstone
   * set.
   */
  public static final class BufferedColumnarWindow {
    private final int maxDelta;
    private final ColumnarFlatSnapshot snapshot = new ColumnarFlatSnapshot();
    private ColumnarFlatSnapshot delta = new ColumnarFlatSnapshot();
    private final LongOpenHashSet tombstones;
    private int compactions;

    /**
     * Constructs a buffered snapshot engine.
     *
     * @param maxDelta maximum buffered writes before linear merge compaction
     */
    public BufferedColumnarWindow(int maxDelta) {
      this.maxDelta = maxDelta;
      this.tombstones = new LongOpenHashSet(maxDelta * 2);
    }

    /**
     * Bulk-loads initial sorted snapshot.
     *
     * @param rawKeys initial unsorted keys
     */
    public void bulkLoad(long[] rawKeys) {
      snapshot.buildFromKeys(rawKeys);
      delta = new ColumnarFlatSnapshot();
      tombstones.clear();
    }

    /**
     * Buffers a live event write, compacting linearly only when {@code delta} reaches {@code
     * maxDelta}.
     *
     * @param tsKey event timestamp key
     * @param jobId job ID
     * @param units usage units
     */
    public void ingest(long tsKey, long jobId, long units) {
      tombstones.remove(tsKey);
      delta.insertOrAssign(tsKey, jobId, units);
      if (delta.size() >= maxDelta) {
        compact();
      }
    }

    /**
     * Expires {@code tsKey} via delta removal and/or primitive tombstone.
     *
     * @param tsKey key to expire
     */
    public void expire(long tsKey) {
      delta.erase(tsKey);
      int idx = snapshot.lowerBoundIndex(tsKey);
      if (idx < snapshot.size && snapshot.keys[idx] == tsKey) {
        tombstones.add(tsKey);
        if (tombstones.size() >= maxDelta) {
          compact();
        }
      }
    }

    /**
     * Queries up to {@code maxRows} ordered events starting at {@code startTs}.
     *
     * @param startTs lower-bound timestamp
     * @param maxRows maximum window rows
     * @return aggregated usage units
     */
    public long queryWindowUnits(long startTs, int maxRows) {
      int si = snapshot.lowerBoundIndex(startTs);
      int di = delta.lowerBoundIndex(startTs);
      long sum = 0L;
      int taken = 0;
      while (taken < maxRows && (si < snapshot.size || di < delta.size)) {
        boolean useSnap =
            (di >= delta.size) || (si < snapshot.size && snapshot.keys[si] < delta.keys[di]);
        if (useSnap) {
          long k = snapshot.keys[si];
          long u = snapshot.usageUnits[si];
          si++;
          if (!tombstones.contains(k)) {
            sum += u;
            taken++;
          }
        } else {
          long dk = delta.keys[di];
          sum += delta.usageUnits[di];
          di++;
          if (si < snapshot.size && snapshot.keys[si] == dk) {
            si++;
          }
          taken++;
        }
      }
      return sum;
    }

    /** Executes one linear {@code O(N + delta)} merge pass building a fresh snapshot. */
    public void compact() {
      int maxCap = snapshot.size + delta.size;
      long[] mk = new long[maxCap];
      long[] mj = new long[maxCap];
      long[] mu = new long[maxCap];
      int out = 0;
      int si = 0;
      int di = 0;
      while (si < snapshot.size || di < delta.size) {
        if (di >= delta.size || (si < snapshot.size && snapshot.keys[si] < delta.keys[di])) {
          if (!tombstones.contains(snapshot.keys[si])) {
            mk[out] = snapshot.keys[si];
            mj[out] = snapshot.jobIds[si];
            mu[out] = snapshot.usageUnits[si];
            out++;
          }
          si++;
        } else if (si < snapshot.size && snapshot.keys[si] == delta.keys[di]) {
          mk[out] = delta.keys[di];
          mj[out] = delta.jobIds[di];
          mu[out] = delta.usageUnits[di];
          out++;
          si++;
          di++;
        } else {
          mk[out] = delta.keys[di];
          mj[out] = delta.jobIds[di];
          mu[out] = delta.usageUnits[di];
          out++;
          di++;
        }
      }
      snapshot.assignSorted(new ColumnarFlatSnapshot.SortedColumns(mk, mj, mu, out));
      delta = new ColumnarFlatSnapshot();
      tombstones.clear();
      compactions++;
    }

    /**
     * Returns number of compactions performed.
     *
     * @return compaction count
     */
    public int compactions() {
      return compactions;
    }
  }

  // ===========================================================================
  // Design 3: Cassandra-Inspired Array-Packed In-Memory B+Tree (Java 25)
  // ===========================================================================

  /**
   * Pure Java 25 array-packed B+Tree ({@code MAX_KEYS = 32} primitive {@code long} keys per node =
   * {@code 256B} key array) inspired by {@code org.apache.cassandra.utils.btree.BTree}.
   *
   * <p>Eliminates per-entry {@code TreeMap.Entry} and boxed {@code Long} objects while supporting
   * immediate live sorted insertions, deletions, and linked-leaf window scans.
   */
  public static final class PrimitiveBPlusTree {
    private static final int MAX_KEYS = 32;
    private static final int HALF_KEYS = MAX_KEYS / 2;

    private abstract static class Node {
      int numKeys;
      final long[] keys = new long[MAX_KEYS + 1];

      abstract boolean isLeaf();
    }

    private static final class InternalNode extends Node {
      final Node[] children = new Node[MAX_KEYS + 2];

      @Override
      boolean isLeaf() {
        return false;
      }
    }

    private static final class LeafNode extends Node {
      final long[] jobIds = new long[MAX_KEYS + 1];
      final long[] usageUnits = new long[MAX_KEYS + 1];
      LeafNode next;

      @Override
      boolean isLeaf() {
        return true;
      }
    }

    private Node root = new LeafNode();
    private int size;

    /**
     * Returns active key count.
     *
     * @return stored element count
     */
    public int size() {
      return size;
    }

    private static int findFirstGe(long[] arr, int len, long target) {
      int i = 0;
      while (i < len && arr[i] < target) {
        i++;
      }
      return i;
    }

    private static int childIndex(long[] keys, int len, long target) {
      int i = 0;
      while (i < len && target >= keys[i]) {
        i++;
      }
      return i;
    }

    private LeafNode findLeaf(long key) {
      Node cur = root;
      while (!cur.isLeaf()) {
        InternalNode in = (InternalNode) cur;
        cur = in.children[childIndex(in.keys, in.numKeys, key)];
      }
      return (LeafNode) cur;
    }

    private static final class InsertEntry {
      long tsKey;
      long jobId;
      long units;
    }

    private final InsertEntry insertCursor = new InsertEntry();

    /**
     * Inserts or updates {@code (tsKey, jobId, units)} in sorted order.
     *
     * @param tsKey 64-bit timestamp key
     * @param jobId logical job ID
     * @param units usage units
     */
    public void put(long tsKey, long jobId, long units) {
      insertCursor.tsKey = tsKey;
      insertCursor.jobId = jobId;
      insertCursor.units = units;
      Split split = insertRec(root, insertCursor);
      if (split != null) {
        InternalNode newRoot = new InternalNode();
        newRoot.numKeys = 1;
        newRoot.keys[0] = split.promoteKey;
        newRoot.children[0] = root;
        newRoot.children[1] = split.rightNode;
        root = newRoot;
      }
    }

    private record Split(long promoteKey, Node rightNode) {}

    private Split insertRec(Node node, InsertEntry entry) {
      final long tsKey = entry.tsKey;
      final long jobId = entry.jobId;
      final long units = entry.units;
      if (node.isLeaf()) {
        LeafNode leaf = (LeafNode) node;
        int pos = findFirstGe(leaf.keys, leaf.numKeys, tsKey);
        if (pos < leaf.numKeys && leaf.keys[pos] == tsKey) {
          leaf.jobIds[pos] = jobId;
          leaf.usageUnits[pos] = units;
          return null;
        }
        int move = leaf.numKeys - pos;
        if (move > 0) {
          System.arraycopy(leaf.keys, pos, leaf.keys, pos + 1, move);
          System.arraycopy(leaf.jobIds, pos, leaf.jobIds, pos + 1, move);
          System.arraycopy(leaf.usageUnits, pos, leaf.usageUnits, pos + 1, move);
        }
        leaf.keys[pos] = tsKey;
        leaf.jobIds[pos] = jobId;
        leaf.usageUnits[pos] = units;
        leaf.numKeys++;
        size++;
        if (leaf.numKeys <= MAX_KEYS) {
          return null;
        }
        LeafNode right = new LeafNode();
        int splitIdx = (MAX_KEYS + 1) / 2;
        int rightCount = leaf.numKeys - splitIdx;
        System.arraycopy(leaf.keys, splitIdx, right.keys, 0, rightCount);
        System.arraycopy(leaf.jobIds, splitIdx, right.jobIds, 0, rightCount);
        System.arraycopy(leaf.usageUnits, splitIdx, right.usageUnits, 0, rightCount);
        right.numKeys = rightCount;
        leaf.numKeys = splitIdx;
        right.next = leaf.next;
        leaf.next = right;
        return new Split(right.keys[0], right);
      }

      InternalNode in = (InternalNode) node;
      int ci = childIndex(in.keys, in.numKeys, tsKey);
      Split childSplit = insertRec(in.children[ci], entry);
      if (childSplit == null) {
        return null;
      }
      int moveKeys = in.numKeys - ci;
      if (moveKeys > 0) {
        System.arraycopy(in.keys, ci, in.keys, ci + 1, moveKeys);
        System.arraycopy(in.children, ci + 1, in.children, ci + 2, moveKeys);
      }
      in.keys[ci] = childSplit.promoteKey;
      in.children[ci + 1] = childSplit.rightNode;
      in.numKeys++;
      if (in.numKeys <= MAX_KEYS) {
        return null;
      }
      InternalNode right = new InternalNode();
      int mid = MAX_KEYS / 2;
      long upKey = in.keys[mid];
      int rightKeys = in.numKeys - mid - 1;
      System.arraycopy(in.keys, mid + 1, right.keys, 0, rightKeys);
      System.arraycopy(in.children, mid + 1, right.children, 0, rightKeys + 1);
      Arrays.fill(in.children, mid + 1, in.numKeys + 1, null);
      right.numKeys = rightKeys;
      in.numKeys = mid;
      return new Split(upKey, right);
    }

    /**
     * Removes {@code tsKey} if present, rebalancing underflowing nodes via sibling borrow/merge.
     *
     * @param tsKey key to delete
     * @return true if found and deleted
     */
    public boolean remove(long tsKey) {
      boolean removed = removeRec(root, tsKey);
      if (!root.isLeaf() && root.numKeys == 0) {
        root = ((InternalNode) root).children[0];
      }
      return removed;
    }

    private boolean removeRec(Node node, long tsKey) {
      if (node.isLeaf()) {
        LeafNode leaf = (LeafNode) node;
        int pos = findFirstGe(leaf.keys, leaf.numKeys, tsKey);
        if (pos >= leaf.numKeys || leaf.keys[pos] != tsKey) {
          return false;
        }
        int move = leaf.numKeys - pos - 1;
        if (move > 0) {
          System.arraycopy(leaf.keys, pos + 1, leaf.keys, pos, move);
          System.arraycopy(leaf.jobIds, pos + 1, leaf.jobIds, pos, move);
          System.arraycopy(leaf.usageUnits, pos + 1, leaf.usageUnits, pos, move);
        }
        leaf.numKeys--;
        size--;
        return true;
      }

      InternalNode in = (InternalNode) node;
      int ci = childIndex(in.keys, in.numKeys, tsKey);
      Node child = in.children[ci];
      if (!removeRec(child, tsKey)) {
        return false;
      }
      if (child.numKeys >= HALF_KEYS) {
        return true;
      }
      rebalanceChild(in, ci);
      return true;
    }

    private static void rebalanceChild(InternalNode parent, int ci) {
      Node child = parent.children[ci];
      if (child.isLeaf()) {
        LeafNode lc = (LeafNode) child;
        if (ci > 0 && parent.children[ci - 1].numKeys > HALF_KEYS) {
          LeafNode left = (LeafNode) parent.children[ci - 1];
          System.arraycopy(lc.keys, 0, lc.keys, 1, lc.numKeys);
          System.arraycopy(lc.jobIds, 0, lc.jobIds, 1, lc.numKeys);
          System.arraycopy(lc.usageUnits, 0, lc.usageUnits, 1, lc.numKeys);
          lc.keys[0] = left.keys[left.numKeys - 1];
          lc.jobIds[0] = left.jobIds[left.numKeys - 1];
          lc.usageUnits[0] = left.usageUnits[left.numKeys - 1];
          left.numKeys--;
          lc.numKeys++;
          parent.keys[ci - 1] = lc.keys[0];
          return;
        }
        if (ci < parent.numKeys && parent.children[ci + 1].numKeys > HALF_KEYS) {
          LeafNode right = (LeafNode) parent.children[ci + 1];
          lc.keys[lc.numKeys] = right.keys[0];
          lc.jobIds[lc.numKeys] = right.jobIds[0];
          lc.usageUnits[lc.numKeys] = right.usageUnits[0];
          lc.numKeys++;
          int move = right.numKeys - 1;
          System.arraycopy(right.keys, 1, right.keys, 0, move);
          System.arraycopy(right.jobIds, 1, right.jobIds, 0, move);
          System.arraycopy(right.usageUnits, 1, right.usageUnits, 0, move);
          right.numKeys--;
          parent.keys[ci] = right.keys[0];
          return;
        }
        int leftIdx = (ci > 0) ? (ci - 1) : ci;
        LeafNode left = (LeafNode) parent.children[leftIdx];
        LeafNode right = (LeafNode) parent.children[leftIdx + 1];
        System.arraycopy(right.keys, 0, left.keys, left.numKeys, right.numKeys);
        System.arraycopy(right.jobIds, 0, left.jobIds, left.numKeys, right.numKeys);
        System.arraycopy(right.usageUnits, 0, left.usageUnits, left.numKeys, right.numKeys);
        left.numKeys += right.numKeys;
        left.next = right.next;
        removeParentSeparator(parent, leftIdx);
        return;
      }

      InternalNode ic = (InternalNode) child;
      if (ci > 0 && parent.children[ci - 1].numKeys > HALF_KEYS) {
        InternalNode left = (InternalNode) parent.children[ci - 1];
        System.arraycopy(ic.keys, 0, ic.keys, 1, ic.numKeys);
        System.arraycopy(ic.children, 0, ic.children, 1, ic.numKeys + 1);
        ic.keys[0] = parent.keys[ci - 1];
        ic.children[0] = left.children[left.numKeys];
        left.children[left.numKeys] = null;
        parent.keys[ci - 1] = left.keys[left.numKeys - 1];
        left.numKeys--;
        ic.numKeys++;
        return;
      }
      if (ci < parent.numKeys && parent.children[ci + 1].numKeys > HALF_KEYS) {
        InternalNode right = (InternalNode) parent.children[ci + 1];
        ic.keys[ic.numKeys] = parent.keys[ci];
        ic.children[ic.numKeys + 1] = right.children[0];
        ic.numKeys++;
        parent.keys[ci] = right.keys[0];
        System.arraycopy(right.keys, 1, right.keys, 0, right.numKeys - 1);
        System.arraycopy(right.children, 1, right.children, 0, right.numKeys);
        right.children[right.numKeys] = null;
        right.numKeys--;
        return;
      }
      int leftIdx = (ci > 0) ? (ci - 1) : ci;
      InternalNode left = (InternalNode) parent.children[leftIdx];
      InternalNode right = (InternalNode) parent.children[leftIdx + 1];
      left.keys[left.numKeys] = parent.keys[leftIdx];
      System.arraycopy(right.keys, 0, left.keys, left.numKeys + 1, right.numKeys);
      System.arraycopy(right.children, 0, left.children, left.numKeys + 1, right.numKeys + 1);
      left.numKeys += 1 + right.numKeys;
      removeParentSeparator(parent, leftIdx);
    }

    private static void removeParentSeparator(InternalNode parent, int sepIdx) {
      int move = parent.numKeys - sepIdx - 1;
      if (move > 0) {
        System.arraycopy(parent.keys, sepIdx + 1, parent.keys, sepIdx, move);
        System.arraycopy(parent.children, sepIdx + 2, parent.children, sepIdx + 1, move);
      }
      parent.children[parent.numKeys] = null;
      parent.numKeys--;
    }

    /**
     * Finds the {@code usageUnits} of the first entry {@code >= target}, or {@code 0}.
     *
     * @param target lookup key
     * @return matched {@code usageUnits}, or {@code 0}
     */
    public long ceilingUsage(long target) {
      LeafNode leaf = findLeaf(target);
      int pos = findFirstGe(leaf.keys, leaf.numKeys, target);
      if (pos < leaf.numKeys) {
        return leaf.usageUnits[pos];
      }
      return (leaf.next != null && leaf.next.numKeys > 0) ? leaf.next.usageUnits[0] : 0L;
    }

    /**
     * Sums {@code usageUnits} across up to {@code maxRows} ordered entries starting at {@code
     * startTs} by streaming directly across linked {@code long[32]} leaf arrays.
     *
     * @param startTs lower-bound timestamp
     * @param maxRows maximum scanned rows
     * @return sum of {@code usageUnits}
     */
    public long queryWindowUnits(long startTs, int maxRows) {
      LeafNode leaf = findLeaf(startTs);
      int pos = findFirstGe(leaf.keys, leaf.numKeys, startTs);
      long sum = 0L;
      int taken = 0;
      while (leaf != null && taken < maxRows) {
        int lim = Math.min(leaf.numKeys, pos + (maxRows - taken));
        for (int i = pos; i < lim; i++) {
          sum += leaf.usageUnits[i];
        }
        taken += (lim - pos);
        leaf = leaf.next;
        pos = 0;
      }
      return sum;
    }
  }

  // ===========================================================================
  // Redis ZSET-Style Dual-Index Engines in Java 25
  // ===========================================================================

  /** Standard JDK dual-index scheduler ({@link TreeMap} + {@link HashMap}). */
  public static final class DualIndexTreeMapEngine {
    private final TreeMap<Long, ScheduledEvent> ordered = new TreeMap<>();
    private final HashMap<Long, Long> byJobId;

    /**
     * Constructs a JDK dual-index engine.
     *
     * @param expectedCap expected job capacity
     */
    public DualIndexTreeMapEngine(int expectedCap) {
      this.byJobId = new HashMap<>(expectedCap * 2);
    }

    /**
     * Schedules an event in both indexes.
     *
     * @param tsKey timestamp sort key
     * @param ev event record
     */
    public void schedule(long tsKey, ScheduledEvent ev) {
      ordered.put(tsKey, ev);
      byJobId.put(ev.jobId(), tsKey);
    }

    /**
     * Cancels an active job via {@code jobId -> tsKey} lookup + {@code TreeMap.remove}.
     *
     * @param jobId target job ID
     * @return true if removed
     */
    public boolean cancelByJobId(long jobId) {
      Long tsKey = byJobId.remove(jobId);
      if (tsKey == null) {
        return false;
      }
      return ordered.remove(tsKey) != null;
    }

    /**
     * Sums {@code usageUnits} over up to {@code maxRows} ordered entries from {@code startTs}.
     *
     * @param startTs lower-bound timestamp
     * @param maxRows maximum window rows
     * @return aggregated usage units
     */
    public long queryWindowUnits(long startTs, int maxRows) {
      NavigableMap<Long, ScheduledEvent> tail = ordered.tailMap(startTs, true);
      long sum = 0L;
      int c = 0;
      for (ScheduledEvent ev : tail.values()) {
        if (c++ >= maxRows) {
          break;
        }
        sum += ev.usageUnits();
      }
      return sum;
    }

    /**
     * Returns active entry count.
     *
     * @return map size
     */
    public int size() {
      return ordered.size();
    }
  }

  /**
   * Unboxed primitive dual-index scheduler ({@link PrimitiveBPlusTree} + {@link
   * Long2LongOpenHashMap}).
   */
  public static final class DualIndexPrimitiveBTreeEngine {
    private final PrimitiveBPlusTree ordered = new PrimitiveBPlusTree();
    private final Long2LongOpenHashMap byJobId;

    /**
     * Constructs a primitive dual-index engine.
     *
     * @param expectedCap expected job capacity
     */
    public DualIndexPrimitiveBTreeEngine(int expectedCap) {
      this.byJobId = new Long2LongOpenHashMap(expectedCap);
      this.byJobId.defaultReturnValue(-1L);
    }

    /**
     * Schedules an event in both primitive indexes.
     *
     * @param tsKey timestamp sort key
     * @param jobId job identifier
     * @param units usage units
     */
    public void schedule(long tsKey, long jobId, long units) {
      ordered.put(tsKey, jobId, units);
      byJobId.put(jobId, tsKey);
    }

    /**
     * Cancels an active job without boxing via {@code Long2LongOpenHashMap} + B+Tree remove.
     *
     * @param jobId target job ID
     * @return true if removed
     */
    public boolean cancelByJobId(long jobId) {
      long tsKey = byJobId.remove(jobId);
      if (tsKey == -1L) {
        return false;
      }
      return ordered.remove(tsKey);
    }

    /**
     * Sums {@code usageUnits} over up to {@code maxRows} ordered entries from {@code startTs}.
     *
     * @param startTs lower-bound timestamp
     * @param maxRows maximum window rows
     * @return aggregated usage units
     */
    public long queryWindowUnits(long startTs, int maxRows) {
      return ordered.queryWindowUnits(startTs, maxRows);
    }

    /**
     * Returns active entry count.
     *
     * @return tree size
     */
    public int size() {
      return ordered.size();
    }
  }

  /**
   * Demonstrates why {@link TreeMap} iterators cannot act as stable long-lived handles across
   * mutations (throwing {@link ConcurrentModificationException}, unlike C++ {@code std::map}).
   *
   * @return descriptive verification message
   */
  public static String verifyTreeMapFailFastIteratorTrap() {
    TreeMap<Long, ScheduledEvent> map = new TreeMap<>();
    map.put(100L, makeEvent(100L, 1L));
    map.put(200L, makeEvent(200L, 2L));
    Iterator<Map.Entry<Long, ScheduledEvent>> savedIt = map.entrySet().iterator();
    savedIt.next();
    map.put(150L, makeEvent(150L, 3L));
    try {
      savedIt.next();
      return "UNEXPECTED_NO_THROW";
    } catch (ConcurrentModificationException ex) {
      return "CAUGHT_ConcurrentModificationException";
    }
  }

  @FunctionalInterface
  private interface LongWorkload {
    long run();
  }

  private record MedianNsPlan(int warmup, int iters, int ops) {}

  private static volatile long blackholeSink;

  private static double measureMedianNs(MedianNsPlan plan, LongWorkload fn) {
    final int warmup = plan.warmup();
    final int iters = plan.iters();
    final int ops = plan.ops();
    for (int w = 0; w < warmup; w++) {
      blackholeSink ^= fn.run();
    }
    double[] samples = new double[iters];
    for (int i = 0; i < iters; i++) {
      long t0 = System.nanoTime();
      blackholeSink ^= fn.run();
      long t1 = System.nanoTime();
      samples[i] = (double) (t1 - t0) / ops;
    }
    Arrays.sort(samples);
    return samples[iters / 2];
  }

  private static long forceGcAndMeasureUsedBytes() throws InterruptedException {
    for (int i = 0; i < 3; i++) {
      System.gc();
      Thread.sleep(40);
    }
    Runtime rt = Runtime.getRuntime();
    return rt.totalMemory() - rt.freeMemory();
  }

  private static void runHeapAudit(String engine, int n) throws InterruptedException {
    long[] keys = generateUniqueKeys(n, 0x202600L ^ n);
    long base = forceGcAndMeasureUsedBytes();
    Object holder;
    if ("tree_map".equals(engine)) {
      TreeMap<Long, ScheduledEvent> m = new TreeMap<>();
      for (int i = 0; i < n; i++) {
        m.put(keys[i], makeEvent(keys[i], i + 1L));
      }
      holder = m;
    } else if ("array_list".equals(engine)) {
      holder = new ObjectArrayListWindow(keys, false);
    } else if ("columnar_flat".equals(engine)) {
      ColumnarFlatSnapshot s = new ColumnarFlatSnapshot();
      s.buildFromKeys(keys);
      holder = s;
    } else if ("primitive_btree".equals(engine)) {
      PrimitiveBPlusTree bt = new PrimitiveBPlusTree();
      for (int i = 0; i < n; i++) {
        bt.put(keys[i], i + 1L, 10L + (keys[i] & 0xFFL));
      }
      holder = bt;
    } else {
      throw new IllegalArgumentException("Unknown engine: " + engine);
    }
    keys = null;
    long after = forceGcAndMeasureUsedBytes();
    long delta = Math.max(0L, after - base);
    double mib = delta / (1024.0 * 1024.0);
    double bPerEntry = (double) delta / n;
    System.out.printf(
        "JAVA_HEAP engine=%-15s n=%d  live_heap=%6.2f MiB (%6.2f B/entry)  projected_100M=%5.2f"
            + " GiB  keep=%d%n",
        engine,
        n,
        mib,
        bPerEntry,
        (bPerEntry * 100_000_000.0) / (1024.0 * 1024.0 * 1024.0),
        holder.hashCode() & 1);
  }

  private static void runFullMacroSuite() {
    final int qPool = 65536;
    final int qMask = qPool - 1;

    // 1. Stage 0 & 1: 1 Config Lookup (4K) vs 2,048-Event Window (524K Aged)
    long[] cfgKeys = generateUniqueKeys(4096, 0x2001L);
    long[] cfgQ = generateWindowQueries(cfgKeys, qPool, 0x9001L);
    TreeMap<Long, ScheduledEvent> cfgTree = new TreeMap<>();
    populateAgedTreeMap(cfgTree, cfgKeys, true);
    ColumnarFlatSnapshot cfgFlat = new ColumnarFlatSnapshot();
    cfgFlat.buildFromKeys(cfgKeys);
    PrimitiveBPlusTree cfgBt = new PrimitiveBPlusTree();
    for (int i = 0; i < cfgKeys.length; i++) {
      cfgBt.put(cfgKeys[i], i + 1L, 10L + (cfgKeys[i] & 0xFFL));
    }

    final int cfgOps = 1_000_000;
    final MedianNsPlan cfgPlan = new MedianNsPlan(2, 3, cfgOps);
    double cfgTreeNs =
        measureMedianNs(
            cfgPlan,
            () -> {
              long s = 0;
              for (int i = 0; i < cfgOps; i++) {
                Map.Entry<Long, ScheduledEvent> e = cfgTree.ceilingEntry(cfgQ[i & qMask]);
                if (e != null) {
                  s += e.getValue().usageUnits();
                }
              }
              return s;
            });
    double cfgBtNs =
        measureMedianNs(
            cfgPlan,
            () -> {
              long s = 0;
              for (int i = 0; i < cfgOps; i++) {
                s += cfgBt.ceilingUsage(cfgQ[i & qMask]);
              }
              return s;
            });
    double cfgFlatNs =
        measureMedianNs(
            cfgPlan,
            () -> {
              long s = 0;
              for (int i = 0; i < cfgOps; i++) {
                int idx = cfgFlat.lowerBoundIndex(cfgQ[i & qMask]);
                if (idx < cfgFlat.size()) {
                  s += cfgFlat.usageAt(idx);
                }
              }
              return s;
            });

    final int winN = 524288;
    final int span = 2048;
    final int winOps = 20000;
    long[] winKeys = generateUniqueKeys(winN, 0x5CA1L);
    long[] winQ = generateWindowQueries(winKeys, qPool, 0x5CA2L);

    TreeMap<Long, ScheduledEvent> winTree = new TreeMap<>();
    populateAgedTreeMap(winTree, winKeys, true);
    ObjectArrayListWindow winObjList = new ObjectArrayListWindow(winKeys, true);
    ColumnarFlatSnapshot winColFlat = new ColumnarFlatSnapshot();
    winColFlat.buildFromKeys(winKeys);
    PrimitiveBPlusTree winBt = new PrimitiveBPlusTree();
    Object[] btAge = new Object[2048];
    for (int i = 0; i < winN; i++) {
      winBt.put(winKeys[i], i + 1L, 10L + (winKeys[i] & 0xFFL));
      if ((i & 7) == 0) {
        btAge[(i >>> 3) & 2047] = new byte[64];
      }
    }
    Arrays.fill(btAge, null);

    final MedianNsPlan winPlan = new MedianNsPlan(2, 3, winOps);
    double winTreeUs =
        measureMedianNs(
                winPlan,
                () -> {
                  long s = 0;
                  for (int i = 0; i < winOps; i++) {
                    int c = 0;
                    for (ScheduledEvent ev : winTree.tailMap(winQ[i & qMask], true).values()) {
                      if (c++ >= span) {
                        break;
                      }
                      s += ev.usageUnits();
                    }
                  }
                  return s;
                })
            / 1000.0;
    double winObjListUs =
        measureMedianNs(
                winPlan,
                () -> {
                  long s = 0;
                  for (int i = 0; i < winOps; i++) {
                    s += winObjList.queryWindowUnits(winQ[i & qMask], span);
                  }
                  return s;
                })
            / 1000.0;
    double winBtUs =
        measureMedianNs(
                winPlan,
                () -> {
                  long s = 0;
                  for (int i = 0; i < winOps; i++) {
                    s += winBt.queryWindowUnits(winQ[i & qMask], span);
                  }
                  return s;
                })
            / 1000.0;
    double winColFlatUs =
        measureMedianNs(
                winPlan,
                () -> {
                  long s = 0;
                  for (int i = 0; i < winOps; i++) {
                    s += winColFlat.queryWindowUnits(winQ[i & qMask], span);
                  }
                  return s;
                })
            / 1000.0;

    System.out.println(
        "=== JAVA 25 STAGE 0 & 1: MACRO FILTER & 2,048-ROW WINDOW SCAN (524,288 Aged) ===");
    System.out.printf(
        "  java.util.TreeMap (Aged)     : 1-lookup=%6.2f ns (%6.4f%% RPC) | 2048-window=%7.2f us"
            + " (%5.0f QPS)%n",
        cfgTreeNs, 100.0 * cfgTreeNs / RPC_BUDGET_NS, winTreeUs, 1e6 / winTreeUs);
    System.out.printf(
        "  ArrayList<ScheduledEvent>    : (chases aged record refs!)     | 2048-window=%7.2f us"
            + " (%5.0f QPS)%n",
        winObjListUs, 1e6 / winObjListUs);
    System.out.printf(
        "  PrimitiveBPlusTree (32-slot) : 1-lookup=%6.2f ns (%6.4f%% RPC) | 2048-window=%7.2f us"
            + " (%5.0f QPS)%n",
        cfgBtNs, 100.0 * cfgBtNs / RPC_BUDGET_NS, winBtUs, 1e6 / winBtUs);
    System.out.printf(
        "  ColumnarFlatSnapshot (long[]): 1-lookup=%6.2f ns (%6.4f%% RPC) | 2048-window=%7.2f us"
            + " (%5.0f QPS)%n",
        cfgFlatNs, 100.0 * cfgFlatNs / RPC_BUDGET_NS, winColFlatUs, 1e6 / winColFlatUs);

    // 2. Stage 2: BufferedColumnarWindow vs Live PrimitiveBPlusTree vs TreeMap (N=262,144)
    final int mixN = 262144;
    final int mixOps = 20000;
    long[] initKeys = generateUniqueKeys(mixN, 0xB0FFL);

    double bufMixUs =
        measureMedianNs(
                new MedianNsPlan(1, 3, mixOps),
                () -> {
                  long[] active = initKeys.clone();
                  BufferedColumnarWindow buf = new BufferedColumnarWindow(2048);
                  buf.bulkLoad(active);
                  SplitMixRng rng = new SplitMixRng(0xB100L);
                  long seq = mixN + 1L;
                  long s = 0;
                  for (int i = 0; i < mixOps; i++) {
                    if ((i % 20) < 17) {
                      s += buf.queryWindowUnits(rng.nextPositiveLong(), 512);
                    } else {
                      int v = rng.nextBounded(mixN);
                      buf.expire(active[v]);
                      long nk = mixKey64(0xCC000000L + seq++);
                      buf.ingest(nk, seq, 10L + (nk & 0xFFL));
                      active[v] = nk;
                    }
                  }
                  return s;
                })
            / 1000.0;

    // 3. Stage 3: Redis ZSET Dual-Index Mixed (70% 512-window + 30% CancelById & Schedule)
    final int dualOps = 30000;
    long[] dualKeys = generateUniqueKeys(mixN, 0xD0A1L);
    DualIndexTreeMapEngine dualTree = new DualIndexTreeMapEngine(mixN);
    DualIndexPrimitiveBTreeEngine dualBt = new DualIndexPrimitiveBTreeEngine(mixN);
    long[] jobsTree = new long[mixN];
    long[] jobsBt = new long[mixN];
    Object[] ageNoise = new Object[2048];
    for (int i = 0; i < mixN; i++) {
      long jid = i + 1L;
      jobsTree[i] = jid;
      jobsBt[i] = jid;
      dualTree.schedule(dualKeys[i], makeEvent(dualKeys[i], jid));
      dualBt.schedule(dualKeys[i], jid, 10L + (dualKeys[i] & 0xFFL));
      if ((i & 3) == 0) {
        ageNoise[(i >>> 2) & 2047] = new byte[48];
      }
    }
    Arrays.fill(ageNoise, null);

    final long[] treeSeq = {mixN + 100L};
    double dualTreeNs =
        measureMedianNs(
            new MedianNsPlan(1, 3, dualOps),
            () -> {
              SplitMixRng rng = new SplitMixRng(0xD0A3L + treeSeq[0]);
              long s = 0;
              for (int i = 0; i < dualOps; i++) {
                if ((i % 10) < 7) {
                  s += dualTree.queryWindowUnits(rng.nextPositiveLong(), 512);
                } else {
                  int v = rng.nextBounded(mixN);
                  dualTree.cancelByJobId(jobsTree[v]);
                  long jid = treeSeq[0]++;
                  long tk = mixKey64(0xFEED0000L + jid);
                  dualTree.schedule(tk, makeEvent(tk, jid));
                  jobsTree[v] = jid;
                }
              }
              return s;
            });

    final long[] btSeq = {mixN + 100L};
    double dualBtNs =
        measureMedianNs(
            new MedianNsPlan(1, 3, dualOps),
            () -> {
              SplitMixRng rng = new SplitMixRng(0xD0A3L + btSeq[0]);
              long s = 0;
              for (int i = 0; i < dualOps; i++) {
                if ((i % 10) < 7) {
                  s += dualBt.queryWindowUnits(rng.nextPositiveLong(), 512);
                } else {
                  int v = rng.nextBounded(mixN);
                  dualBt.cancelByJobId(jobsBt[v]);
                  long jid = btSeq[0]++;
                  long tk = mixKey64(0xFEED0000L + jid);
                  dualBt.schedule(tk, jid, 10L + (tk & 0xFFL));
                  jobsBt[v] = jid;
                }
              }
              return s;
            });

    System.out.println(
        "=== JAVA 25 STAGE 2 & 3: BUFFERED SNAPSHOT & REDIS ZSET DUAL-INDEX WORKFLOWS ===");
    System.out.printf(
        "  BufferedColumnarWindow (85%% 512-window + 15%% write, N=262K): %7.2f us/op%n", bufMixUs);
    System.out.printf(
        "  DualIndex TreeMap + HashMap (70%% 512-window + 30%% cancel) : %7.2f us/op%n",
        dualTreeNs / 1000.0);
    System.out.printf(
        "  DualIndex PrimitiveBPlusTree + Long2LongOpenHashMap        : %7.2f us/op (%4.2fx"
            + " faster)%n",
        dualBtNs / 1000.0, dualTreeNs / dualBtNs);
    System.out.printf(
        "  TreeMap saved-iterator mutation trap                       : %s%n",
        verifyTreeMapFailFastIteratorTrap());
  }

  /**
   * CLI entry point supporting {@code --mode=macro_suite} and {@code --mode=heap_isolated
   * --engine=... --keys=...}.
   *
   * @param args command-line arguments
   * @throws Exception if GC sleep is interrupted
   */
  public static void main(String[] args) throws Exception {
    String mode = "macro_suite";
    String engine = "tree_map";
    int keys = 1_000_000;
    for (String arg : args) {
      if (arg.startsWith("--mode=")) {
        mode = arg.substring("--mode=".length());
      } else if (arg.startsWith("--engine=")) {
        engine = arg.substring("--engine=".length());
      } else if (arg.startsWith("--keys=")) {
        keys = Integer.parseInt(arg.substring("--keys=".length()));
      }
    }
    if ("heap_isolated".equals(mode)) {
      runHeapAudit(engine, keys);
    } else {
      runFullMacroSuite();
    }
  }
}
