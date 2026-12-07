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

package com.hotpath.episode18.wait;

import java.util.concurrent.locks.LockSupport;

/**
 * Modern Java 25 {@code sealed interface} modeling the CPU-vs-latency wait trade-off.
 *
 * <p>There is no "perfect" wait strategy:
 *
 * <ul>
 *   <li>{@link BusySpin}: Uses {@link Thread#onSpinWait()} (JEP 285, compiling to x86 {@code
 *       PAUSE}) for lowest single-digit nanosecond wake-up latency, at the cost of burning 100% of
 *       a dedicated CPU core even while idle.
 *   <li>{@link Yielding}: Spins briefly with {@code onSpinWait()}, then calls {@link
 *       Thread#yield()} to cooperate on shared cores.
 *   <li>{@link AdaptivePark}: Spins &rarr; yields &rarr; parks via {@link
 *       LockSupport#parkNanos(long)}, saving idle CPU/power at the cost of microsecond wake-up tail
 *       latency.
 * </ul>
 */
public sealed interface WaitStrategy
    permits WaitStrategy.BusySpin, WaitStrategy.Yielding, WaitStrategy.AdaptivePark {

  /** Executes one idle backoff step and returns the updated spin counter. */
  int idle(int spinCount);

  /** Pure busy-spin using hardware PAUSE hint ({@code Thread.onSpinWait()}, JEP 285). */
  record BusySpin() implements WaitStrategy {
    @Override
    public int idle(int spinCount) {
      Thread.onSpinWait();
      return spinCount + 1;
    }
  }

  /** Spins for {@code spinTries} iterations using {@code PAUSE}, then yields the OS timeslice. */
  record Yielding(int spinTries) implements WaitStrategy {
    public Yielding() {
      this(100);
    }

    @Override
    public int idle(int spinCount) {
      if (spinCount < spinTries) {
        Thread.onSpinWait();
      } else {
        Thread.yield();
      }
      return spinCount + 1;
    }
  }

  /** Progressive 3-tier backoff: spin ({@code PAUSE}) &rarr; yield &rarr; kernel park. */
  record AdaptivePark(int spinTries, int yieldTries, long parkNanos) implements WaitStrategy {
    public AdaptivePark() {
      this(200, 100, 1_000L);
    }

    @Override
    public int idle(int spinCount) {
      if (spinCount < spinTries) {
        Thread.onSpinWait();
      } else if (spinCount < spinTries + yieldTries) {
        Thread.yield();
      } else {
        LockSupport.parkNanos(parkNanos);
      }
      return spinCount + 1;
    }
  }

  /** Factory demonstrating Java 21/25 exhaustive switch expressions. */
  static WaitStrategy of(String name) {
    return switch (name.toLowerCase()) {
      case "spin", "busyspin" -> new BusySpin();
      case "yield", "yielding" -> new Yielding();
      case "park", "adaptive", "adaptivepark" -> new AdaptivePark();
      default -> throw new IllegalArgumentException("Unknown WaitStrategy: " + name);
    };
  }

  /** Returns a concise human-readable trade-off label using sealed pattern matching. */
  static String tradeoffSummary(WaitStrategy strategy) {
    return switch (strategy) {
      case BusySpin() -> "Min wake latency (ns) | 100% dedicated CPU core";
      case Yielding(int spins) -> "Low latency after " + spins + " PAUSE spins | shared-core safe";
      case AdaptivePark(int s, int y, long ns) ->
          "Low idle CPU (" + ns + "ns park after " + (s + y) + " tries) | us wake tail";
    };
  }
}
