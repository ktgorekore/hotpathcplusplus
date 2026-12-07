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

import static org.assertj.core.api.Assertions.assertThat;

import com.hotpath.episode20.JavaOrderedMapForensics.BufferedColumnarWindow;
import com.hotpath.episode20.JavaOrderedMapForensics.ColumnarFlatSnapshot;
import com.hotpath.episode20.JavaOrderedMapForensics.DualIndexPrimitiveBTreeEngine;
import com.hotpath.episode20.JavaOrderedMapForensics.DualIndexTreeMapEngine;
import com.hotpath.episode20.JavaOrderedMapForensics.ObjectArrayListWindow;
import com.hotpath.episode20.JavaOrderedMapForensics.PrimitiveBPlusTree;
import com.hotpath.episode20.JavaOrderedMapForensics.ScheduledEvent;
import com.hotpath.episode20.JavaOrderedMapForensics.SplitMixRng;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeMap;
import org.junit.jupiter.api.Test;

/**
 * JUnit 5 correctness &amp; parity suite for Episode 20 Java 25 LTS ordered-map engines ({@link
 * TreeMap}, {@link ObjectArrayListWindow}, {@link ColumnarFlatSnapshot}, {@link
 * BufferedColumnarWindow}, {@link PrimitiveBPlusTree}, and dual-index engines).
 */
public class JavaOrderedMapTest {

  @Test
  void windowQueriesMatchExactlyAcrossTreeMapArrayListColumnarAndPrimitiveBTree() {
    long[] keys = JavaOrderedMapForensics.generateUniqueKeys(2048, 0x1234L);
    long[] queries = JavaOrderedMapForensics.generateWindowQueries(keys, 500, 0x5678L);

    TreeMap<Long, ScheduledEvent> ref = new TreeMap<>();
    JavaOrderedMapForensics.populateAgedTreeMap(ref, keys, false);
    ObjectArrayListWindow objList = new ObjectArrayListWindow(keys, false);
    ColumnarFlatSnapshot colFlat = new ColumnarFlatSnapshot();
    colFlat.buildFromKeys(keys);
    PrimitiveBPlusTree btree = new PrimitiveBPlusTree();
    for (int i = 0; i < keys.length; i++) {
      btree.put(keys[i], i + 1L, 10L + (keys[i] & 0xFFL));
    }

    assertThat(btree.size()).isEqualTo(keys.length);
    assertThat(colFlat.size()).isEqualTo(keys.length);

    for (long q : queries) {
      long expected = 0L;
      int c = 0;
      for (ScheduledEvent ev : ref.tailMap(q, true).values()) {
        if (c++ >= 64) {
          break;
        }
        expected += ev.usageUnits();
      }
      assertThat(objList.queryWindowUnits(q, 64)).isEqualTo(expected);
      assertThat(colFlat.queryWindowUnits(q, 64)).isEqualTo(expected);
      assertThat(btree.queryWindowUnits(q, 64)).isEqualTo(expected);
    }
  }

  @Test
  void bufferedColumnarWindowAndPrimitiveBTreeMatchTreeMapUnderChurn() {
    long[] initKeys = JavaOrderedMapForensics.generateUniqueKeys(300, 0xAAAAL);
    TreeMap<Long, ScheduledEvent> ref = new TreeMap<>();
    JavaOrderedMapForensics.populateAgedTreeMap(ref, initKeys, false);

    BufferedColumnarWindow buffered = new BufferedColumnarWindow(32);
    buffered.bulkLoad(initKeys);

    PrimitiveBPlusTree btree = new PrimitiveBPlusTree();
    for (int i = 0; i < initKeys.length; i++) {
      btree.put(initKeys[i], i + 1L, 10L + (initKeys[i] & 0xFFL));
    }

    SplitMixRng rng = new SplitMixRng(0xBBBBL);
    for (int step = 0; step < 1200; step++) {
      long k =
          (step % 3 == 0)
              ? initKeys[rng.nextBounded(initKeys.length)]
              : JavaOrderedMapForensics.mixKey64(0x900000L + step);
      if (step % 4 == 0) {
        ref.remove(k);
        buffered.expire(k);
        btree.remove(k);
      } else {
        ScheduledEvent ev = JavaOrderedMapForensics.makeEvent(k, step + 500L);
        ref.put(k, ev);
        buffered.ingest(k, ev.jobId(), ev.usageUnits());
        btree.put(k, ev.jobId(), ev.usageUnits());
      }
      assertThat(btree.size()).isEqualTo(ref.size());

      if (step % 19 == 0) {
        long q = rng.nextPositiveLong();
        long expected = 0L;
        int c = 0;
        for (ScheduledEvent ev : ref.tailMap(q, true).values()) {
          if (c++ >= 40) {
            break;
          }
          expected += ev.usageUnits();
        }
        assertThat(buffered.queryWindowUnits(q, 40)).isEqualTo(expected);
        assertThat(btree.queryWindowUnits(q, 40)).isEqualTo(expected);
      }
    }
    assertThat(buffered.compactions()).isGreaterThan(0);
  }

  @Test
  void dualIndexEnginesMatchAcrossScheduleCancelAndWindowScans() {
    DualIndexTreeMapEngine treeEng = new DualIndexTreeMapEngine(512);
    DualIndexPrimitiveBTreeEngine btEng = new DualIndexPrimitiveBTreeEngine(512);
    List<Long> activeJobs = new ArrayList<>();
    SplitMixRng rng = new SplitMixRng(0xCCCCL);
    long nextJob = 1L;

    for (int step = 0; step < 1500; step++) {
      int op = rng.nextBounded(10);
      if (op < 6 || activeJobs.isEmpty()) {
        long jid = nextJob++;
        long tk = JavaOrderedMapForensics.mixKey64(0xABCD0000L + jid);
        ScheduledEvent ev = JavaOrderedMapForensics.makeEvent(tk, jid);
        treeEng.schedule(tk, ev);
        btEng.schedule(tk, jid, ev.usageUnits());
        activeJobs.add(jid);
      } else if (op < 8) {
        int idx = rng.nextBounded(activeJobs.size());
        long jid = activeJobs.get(idx);
        activeJobs.set(idx, activeJobs.get(activeJobs.size() - 1));
        activeJobs.remove(activeJobs.size() - 1);
        assertThat(treeEng.cancelByJobId(jid)).isTrue();
        assertThat(btEng.cancelByJobId(jid)).isTrue();
      } else {
        long q = rng.nextPositiveLong();
        assertThat(btEng.queryWindowUnits(q, 64)).isEqualTo(treeEng.queryWindowUnits(q, 64));
      }
      assertThat(btEng.size()).isEqualTo(treeEng.size());
    }

    assertThat(JavaOrderedMapForensics.verifyTreeMapFailFastIteratorTrap())
        .isEqualTo("CAUGHT_ConcurrentModificationException");
  }
}
