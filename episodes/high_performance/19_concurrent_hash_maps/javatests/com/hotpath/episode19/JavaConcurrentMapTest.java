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

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.hotpath.episode19.JavaConcurrentMapForensics.FeaturePolicyValue;
import com.hotpath.episode19.JavaConcurrentMapForensics.PolicyThreadTrace;
import com.hotpath.episode19.JavaConcurrentMapForensics.RunResult;
import com.hotpath.episode19.JavaConcurrentMapForensics.SessionState;
import com.hotpath.episode19.JavaConcurrentMapForensics.SessionThreadTrace;
import com.hotpath.episode19.JavaConcurrentMapForensics.SkewMode;
import com.hotpath.episode19.JavaConcurrentMapForensics.TenantPolicyKey;
import java.util.HashMap;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.locks.ReentrantReadWriteLock;
import org.junit.jupiter.api.Test;

/** JUnit 5 parity &amp; concurrency correctness suite for Episode 19 Java 25 LTS benchmarks. */
public class JavaConcurrentMapTest {

  @Test
  void splitMixKeyAndReadChecksumsMatchBetweenRwLockAndChm() throws Exception {
    final int numKeys = 4096;
    PolicyThreadTrace[] traces =
        JavaConcurrentMapForensics.buildPolicyTraces(1, 8000, numKeys, SkewMode.ZIPF_099, 0);

    ConcurrentHashMap<TenantPolicyKey, FeaturePolicyValue> chm = new ConcurrentHashMap<>(numKeys);
    HashMap<TenantPolicyKey, FeaturePolicyValue> hm = new HashMap<>(numKeys);
    JavaConcurrentMapForensics.populateAgedPolicyChm(chm, numKeys, false);
    JavaConcurrentMapForensics.populateAgedPolicyChm(hm, numKeys, false);

    RunResult rChm = JavaConcurrentMapForensics.executeChmPolicyWorkload(chm, traces);
    RunResult rRwl =
        JavaConcurrentMapForensics.executeRwLockPolicyWorkload(
            hm, new ReentrantReadWriteLock(), traces);

    assertThat(rChm.checksum()).isNotZero();
    assertThat(rChm.checksum()).isEqualTo(rRwl.checksum());
    assertThat(rChm.finalSize()).isEqualTo(numKeys);
  }

  @Test
  void multiThreadedSessionChurnMaintainsMapInvariants() throws Exception {
    final int initKeys = 4096;
    ConcurrentHashMap<Long, SessionState> chm = new ConcurrentHashMap<>(initKeys * 2);
    JavaConcurrentMapForensics.populateAgedSessionChm(chm, initKeys, true);

    SessionThreadTrace[] traces =
        JavaConcurrentMapForensics.buildSessionTraces(8, 4000, initKeys, SkewMode.ZIPF_099);
    RunResult res = JavaConcurrentMapForensics.executeChmSessionChurn(chm, traces, true);
    assertThat(res.finalSize()).isGreaterThan(500);
    assertThat(res.mOpsPerSec()).isGreaterThan(0.1);
  }

  @Test
  void recursiveComputeIfAbsentOnSameBinThrowsIllegalStateException() {
    record SameBinKey(int id) {
      @Override
      public int hashCode() {
        return 42;
      }
    }

    ConcurrentHashMap<SameBinKey, Integer> map = new ConcurrentHashMap<>(16);
    assertThatThrownBy(
            () ->
                map.computeIfAbsent(
                    new SameBinKey(1), k -> map.computeIfAbsent(new SameBinKey(2), k2 -> 10) + 1))
        .isInstanceOf(IllegalStateException.class)
        .hasMessageContaining("Recursive update");
  }
}
