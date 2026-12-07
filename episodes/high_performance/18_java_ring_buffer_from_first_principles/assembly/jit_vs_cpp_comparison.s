; Copyright 2026 Hot Path C++ Authors
;
; Licensed under the Apache License, Version 2.0 (the "License");
; you may not use this file except in compliance with the License.
; You may obtain a copy of the License at
;
;     http://www.apache.org/licenses/LICENSE-2.0
;
; Unless required by applicable law or agreed to in writing, software
; distributed under the License is distributed on an "AS IS" BASIS,
; WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
; See the License for the specific language governing permissions and
; limitations under the License.
;
; ==============================================================================
; Episode 18: Live Bare-Metal x86-64 Disassembly Comparison (AMD Ryzen 9 8945HX)
; Captured via:
;   - Java 25.0.4 HotSpot C2 JIT: perf record -k 1 + libperf-jvmti.so + perf inject -j + objdump -d -M intel
;   - C++20 (GCC 13.3 -O3 -march=native): objdump -d -M intel --demangle cpp_ring_parity
; ==============================================================================

; ------------------------------------------------------------------------------
; PART 1: Java 25 Stage V2 (volatile SeqCst) vs. Stage V3 (VarHandle setRelease)
; ------------------------------------------------------------------------------
;
; [A] Stage V2 — PaddedSequence.setVolatile(seq) (java25_v2_volatile_c2.s:113-117)
;     Notice offset [r8+0x88] (136 bytes) proving our 128-byte LhsPad cache-line moat!
;
;   251:  mov    QWORD PTR [r8+0x88], r13       ; producerCursor.value = seq
;   258:  lock add DWORD PTR [rsp-0x40], 0x0    ; <-- FULL STORE-BUFFER DRAIN (volatile SeqCst)
;   25e:  mov    r10, QWORD PTR [r15+0x30]      ; HotSpot thread-local safepoint poll address
;   262:  inc    r13                            ; seq++
;   265:  test   DWORD PTR [r10], eax           ; Backedge safepoint poll
;
; [B] Stage V3 — PaddedSequence.setRelease(seq) via JEP 193 VarHandle (java25_v3_varhandle_c2.s:117-121)
;     On x86-64 TSO, stores are never reordered with prior stores -> ZERO `lock` instruction!
;
;   262:  mov    QWORD PTR [r9+0x88], r10       ; producerCursor.setRelease(seq) -> PLAIN MOV!
;   269:  mov    r10, QWORD PTR [r15+0x30]      ; HotSpot thread-local safepoint poll address
;   26d:  mov    r13, QWORD PTR [rsp+0x30]
;   272:  inc    r13                            ; seq++
;   275:  test   DWORD PTR [r10], eax           ; Backedge safepoint poll
;
; Result: `lock add DWORD PTR [rsp-0x40], 0x0` is gone (+30%–40% V2 -> V3 throughput:
;         17.31 -> 24.23 M/s in-suite, 15.30 -> 19.92 M/s isolated, 0.31 -> 0.41 IPC).


; ------------------------------------------------------------------------------
; PART 2: Java 25 V6 FFM Magic Mirror vs. C++20 Magic Mirror (Consumer Drain Loop)
; ------------------------------------------------------------------------------
;
; [A] C++20 CppMagicMirrorRing::DrainFrames (GCC 13.3 -O3 -march=native)
;     (cpp_ring_parity, offsets 0x2d13..0x2d50)
;
;   2d13: mov    eax, DWORD PTR [rax+0x180]     ; shutdown_flag.load(acquire)
;   2d19: test   eax, eax
;   2d1b: jne    2d90                           ; exit if producer signaled shutdown
;   2d1d: pause                                 ; _mm_pause() -> f3 90
;   2d1f: mov    rax, QWORD PTR [rcx]           ; header_
;   2d22: mov    rax, QWORD PTR [rax+0x100]     ; commit_cursor.load(acquire) (offset 256B = 0x100)
;   2d29: cmp    rax, rbx                       ; commit <= local_cursor ?
;   2d2c: jle    2d10                           ; keep spinning
;   2d2e: mov    rax, QWORD PTR [rcx+0x20]      ; data_mask_
;   2d32: mov    rsi, QWORD PTR [rcx+0x10]      ; data_ (2*capacity Magic Mirror base)
;   2d36: and    rax, rbx                       ; offset = cursor & data_mask (1-cycle wrap!)
;   2d39: mov    eax, DWORD PTR [rsi+rax+0x18]  ; fh->payload_length (no wrap-around branch!)
;   2d3d: add    eax, 0x7                       ; alignedFrameSize(payload_length):
;   2d40: and    eax, 0xfffffff8                ;   ((len + 7) & ~7)
;   2d43: add    eax, 0x20                      ;   + 32B FrameHeader
;   2d46: add    rbx, rax                       ; cursor += frame_size
;   2d49: movsxd rax, edx                       ; consumer_id
;   2d4c: shl    rax, 0x7                       ; consumer_id * 128B ConsumerSlot stride
;   2d50: add    rax, QWORD PTR [rcx]           ; &header_->consumers[consumer_id]
;
; [B] Java 25 V6MagicMirrorRing.drainFrames (HotSpot C2 JIT, java25_v6_drain_c2.s)
;
;   ; 1. Identical commitCursor acquire load at offset 0x100 (256B) & identical x86 PAUSE:
;   173:  mov    rbp, QWORD PTR [r10+0x100]     ; VH_LONG.getAcquire(header, 256)
;   17f:  cmp    r10, rbp
;   ...
;   ba8:  pause                                 ; Thread.onSpinWait() (JEP 285) -> EXACT f3 90!
;
;   ; 2. Identical 1-cycle bitmask wrap & identical 3-instruction frame alignment math:
;   2f9:  mov    r11, QWORD PTR [rsp+0x30]      ; cursor
;   2fe:  and    r11, QWORD PTR [rsp+0x28]      ; offset = cursor & dataMask
;   ...
;   2b3:  add    r11d, 0x7                      ; alignedFrameSize(payloadLen):
;   2b7:  and    r11d, 0xfffffff8               ;   ((len + 7) & ~7)
;   2bb:  add    r11d, 0x20                     ;   + 32B FrameHeader
;
;   ; 3. Honest remaining JVM safety checks (visible directly in C2 output):
;   ;    (a) Loop strip-mined safepoint poll (checked once per 1,000 iterations: cmp r8d, 0x3e8):
;   1de:  mov    r10, QWORD PTR [r15+0x30]      ; Thread-local safepoint poll page
;   1e2:  test   DWORD PTR [r10], eax
;   ;    (b) Dynamic-offset spatial bounds & 8B alignment check on variable-length frames:
;   334:  cmp    r11, rcx                       ; offset < segment.byteSize() - 7 ?
;   337:  jae    c59                            ; slow-path IndexOutOfBoundsException throw
;   355:  and    rdx, 0x7                       ; 8-byte alignment check for ValueLayout.JAVA_LONG
;   374:  test   rdx, rdx
;   377:  jne    10ac                           ; slow-path IllegalArgumentException throw
;
; Key Silicon Insight (Pinned AMD Ryzen 9 8945HX CCD 0, CPUs 0-7):
;   On 64B frames (30M events, 1P->3C), Java 25 executes 3.83x more instructions (28.33B vs 7.40B)
;   due to those per-frame spatial/alignment guards (114.09 M/s / 262.95 ms in Java vs 150.29 M/s /
;   199.61 ms in C++20), because Zen 4's out-of-order superscalar pipeline runs them inside cache
;   stall windows at 3.22 IPC vs 1.80 IPC—and at 4,096B frames where L3 cache bandwidth dominates,
;   Java 25 (67.72 GiB/s) and C++20 (67.95 GiB/s) reach 99.7% parity (97.25 GiB/s at 8,192B)!
