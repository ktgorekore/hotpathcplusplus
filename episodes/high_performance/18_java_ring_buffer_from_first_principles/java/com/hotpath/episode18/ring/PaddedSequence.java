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

package com.hotpath.episode18.ring;

import java.lang.invoke.MethodHandles;
import java.lang.invoke.VarHandle;

/**
 * Cache-line-isolated monotonic 64-bit sequence counter using explicit 128-byte padding moats.
 *
 * <p>Why explicit inheritance padding instead of {@code @jdk.internal.vm.annotation.Contended} (JEP
 * 142)?
 *
 * <ul>
 *   <li>{@code @Contended} is an internal JDK annotation requiring {@code -XX:-RestrictContended}
 *       for application code, which production libraries (LMAX Disruptor, JCTools, Agrona) cannot
 *       force on every user's JVM command line.
 *   <li>Explicit superclass/value/subclass padding guarantees field layout isolation (128 bytes
 *       before and after the hot {@code value} field) to defeat BOTH 64-byte cache-line false
 *       sharing AND 128-byte adjacent-cache-line hardware prefetchers across all JVMs with zero
 *       special flags.
 * </ul>
 *
 * <p>Supports BOTH legacy {@code volatile} ({@code SeqCst}) access (for Stage V2 comparison) AND
 * modern {@link VarHandle} (JEP 193) {@code getOpaque} / {@code getAcquire} / {@code setRelease} /
 * {@code getAndAdd} access (for Stages V3–V7) with zero {@code sun.misc.Unsafe}.
 */
abstract class LhsPad {
  // 15 longs = 120 bytes (+ 8-16B HotSpot object header >= 128B left moat)
  protected long p1, p2, p3, p4, p5, p6, p7;
  protected long p8, p9, p10, p11, p12, p13, p14, p15;
}

abstract class SequenceValue extends LhsPad {
  protected volatile long value;
}

abstract class RhsPad extends SequenceValue {
  // 15 longs = 120 bytes right moat protecting any adjacent object on the heap
  protected long r1, r2, r3, r4, r5, r6, r7;
  protected long r8, r9, r10, r11, r12, r13, r14, r15;
}

/** Public 128B-isolated sequence counter backed by {@code static final VarHandle} (JEP 193). */
public final class PaddedSequence extends RhsPad {

  private static final VarHandle VALUE_VH;

  static {
    try {
      VALUE_VH = MethodHandles.lookup().findVarHandle(SequenceValue.class, "value", long.class);
    } catch (ReflectiveOperationException e) {
      throw new ExceptionInInitializerError(e);
    }
  }

  /** Constructs a padded sequence initialized to {@code initialValue}. */
  public PaddedSequence(long initialValue) {
    VALUE_VH.setRelease(this, initialValue);
  }

  /** Full sequentially-consistent volatile load (Stage V2 comparison). */
  public long getVolatile() {
    return (long) VALUE_VH.getVolatile(this);
  }

  /**
   * Full sequentially-consistent volatile store (emits x86 {@code lock addl $0, [rsp]} store-buffer
   * drain on HotSpot C2; used in Stage V2 before upgrading to {@link #setRelease(long)} in V3).
   */
  public void setVolatile(long newValue) {
    VALUE_VH.setVolatile(this, newValue);
  }

  /** Acquire load (C++ {@code memory_order_acquire}): prevents later reads/writes floating up. */
  public long getAcquire() {
    return (long) VALUE_VH.getAcquire(this);
  }

  /**
   * Release store (C++ {@code memory_order_release}): ensures prior slot writes are visible before
   * publishing the sequence. Compiles to a plain {@code mov} on x86-64 TSO (zero {@code lock}!).
   */
  public void setRelease(long newValue) {
    VALUE_VH.setRelease(this, newValue);
  }

  /**
   * Opaque load (C++ {@code memory_order_relaxed}): prevents compiler hoisting without cross-core
   * fences; ideal when the single writer reads its own cursor.
   */
  public long getOpaque() {
    return (long) VALUE_VH.getOpaque(this);
  }

  /** Atomic fetch-and-add ({@code lock xadd} on x86-64) for multi-producer slot claiming (V7). */
  public long getAndAdd(long delta) {
    return (long) VALUE_VH.getAndAdd(this, delta);
  }

  /** Atomic compare-and-set ({@code lock cmpxchg} on x86-64) for lock-free claiming (V7). */
  public boolean compareAndSet(long expected, long update) {
    return VALUE_VH.compareAndSet(this, expected, update);
  }

  /** Prevents dead-store elimination of padding fields by returning a side-effect-free checksum. */
  public long paddingChecksum() {
    return p1 + p8 + r1 + r8;
  }
}
