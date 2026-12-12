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

import com.hotpath.episode18.wait.WaitStrategy;

/**
 * Stage V7c (The Architectural Trade-Off): Shard-Per-Producer Telemetry Pipe.
 *
 * <p>Rather than forcing 4 or 8 producer cores to fight over one shared {@code lock xadd} / {@code
 * lock cmpxchg} cache line (Episode 09 MESI RFO storm), each producer owns its own dedicated
 * Single-Writer {@link V4BatchedRing} shard, and downstream consumers round-robin / multiplex
 * across all shards!
 *
 * <p><b>The Fundamental Engineering Trade-Off:</b>
 *
 * <ul>
 *   <li><b>Gains:</b> Zero cross-producer atomic contention &rarr; near-linear multi-core scaling
 *       as you add producer threads (4P, 8P).
 *   <li><b>Gives Up:</b> Strict global total ordering across producers (you preserve strict FIFO
 *       order <i>per producer / partition key</i>, just like Apache Kafka partitions or Aeron
 *       streams!).
 * </ul>
 */
public final class V7ShardedProducerPipe {

  /** Configuration grouping for constructing a {@link V7ShardedProducerPipe}. */
  public record Config(
      int numProducers, int capacityPerShard, int numConsumers, WaitStrategy waitStrategy) {}

  private final V4BatchedRing[] producerShards;

  public V7ShardedProducerPipe(Config config) {
    int producers = config.numProducers();
    this.producerShards = new V4BatchedRing[producers];
    V4BatchedRing.Config shardConfig =
        new V4BatchedRing.Config(
            config.capacityPerShard(), config.numConsumers(), config.waitStrategy(), false);
    for (int p = 0; p < producers; p++) {
      this.producerShards[p] = new V4BatchedRing(shardConfig);
    }
  }

  /** Returns the dedicated single-writer ring owned exclusively by producer {@code producerId}. */
  public V4BatchedRing shard(int producerId) {
    return producerShards[producerId];
  }

  public int numProducers() {
    return producerShards.length;
  }
}
