# Copyright 2026 Hot Path C++ Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# ==============================================================================
# EPISODE 19: CONCURRENT HASH MAPS ON 16 CORES — INTEL-SYNTAX DISASSEMBLY
# Live Compiler Explorer Permalink: https://godbolt.org/z/48Yq3h8vM
# Source: episodes/high_performance/19_concurrent_hash_maps/godbolt_snippets.cc
#   1. LookupWithGroupRwSpinlock (lock cmpxchg + lock dec RFO writes)
#   2. LookupWithHazardSlot (TLS hazard store + MESI Shared 'mov' reads, 0 lock)
#   3. LookupShardPerCoreLocal (zero-atomic private partition lookup)
# ==============================================================================

# --- 1. GCC 13.3.0 (-std=c++20 -O3 -march=native -masm=intel) ---
	.file	"godbolt_snippets.cc"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm
	.type	_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm, @function
_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm:
.LFB7092:
	.cfi_startproc
	.cfi_personality 0x9b,DW.ref.__gxx_personality_v0
	endbr64
.L5:
	mov	eax, DWORD PTR [rdi]
	cmp	eax, 1073741823
	ja	.L2
	lea	edx, 1[rax]
	lock cmpxchg	DWORD PTR [rdi], edx
	jne	.L2
	mov	rax, QWORD PTR 8[rdi]
	xor	edx, edx
	test	rax, rax
	je	.L4
	cmp	QWORD PTR [rax], rsi
	jne	.L4
	mov	edx, DWORD PTR 24[rax]
.L4:
	lock dec	DWORD PTR [rdi]
	mov	eax, edx
	ret
	.p2align 4
	.p2align 3
.L2:
	rep nop
	jmp	.L5
	.cfi_endproc
.LFE7092:
	.size	_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm, .-_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm
	.p2align 4
	.globl	_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm
	.type	_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm, @function
_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm:
.LFB7093:
	.cfi_startproc
	endbr64
	mov	rax, QWORD PTR [rdi]
	.p2align 4
	.p2align 3
.L12:
	mov	QWORD PTR [rsi], rax
	mov	r8, QWORD PTR [rdi]
	mov	rcx, rax
	mov	rax, r8
	cmp	rcx, r8
	jne	.L12
	xor	ecx, ecx
	test	r8, r8
	je	.L13
	cmp	QWORD PTR [r8], rdx
	je	.L18
.L13:
	mov	eax, ecx
	mov	QWORD PTR [rsi], 0
	ret
	.p2align 4
	.p2align 3
.L18:
	mov	ecx, DWORD PTR 24[r8]
	jmp	.L13
	.cfi_endproc
.LFE7093:
	.size	_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm, .-_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm
	.p2align 4
	.globl	_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm
	.type	_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm, @function
_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm:
.LFB7094:
	.cfi_startproc
	endbr64
	and	rdx, rsi
	xor	eax, eax
	sal	rdx, 6
	add	rdi, rdx
	cmp	QWORD PTR [rdi], rcx
	je	.L22
	ret
	.p2align 4
	.p2align 3
.L22:
	mov	eax, DWORD PTR 24[rdi]
	ret
	.cfi_endproc
.LFE7094:
	.size	_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm, .-_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm
	.hidden	DW.ref.__gxx_personality_v0
	.weak	DW.ref.__gxx_personality_v0
	.section	.data.rel.local.DW.ref.__gxx_personality_v0,"awG",@progbits,DW.ref.__gxx_personality_v0,comdat
	.align 8
	.type	DW.ref.__gxx_personality_v0, @object
	.size	DW.ref.__gxx_personality_v0, 8
DW.ref.__gxx_personality_v0:
	.quad	__gxx_personality_v0
	.ident	"GCC: (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:

# --- 2. Clang 18.1.3 (-std=c++20 -O3 -march=native -masm=intel) ---
	.text
	.intel_syntax noprefix
	.file	"godbolt_snippets.cc"
	.globl	_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm # -- Begin function _ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm
	.p2align	4, 0x90
	.type	_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm,@function
_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm: # @_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm
	.cfi_startproc
# %bb.0:
	jmp	.LBB0_1
	.p2align	4, 0x90
.LBB0_3:                                #   in Loop: Header=BB0_1 Depth=1
	pause
.LBB0_1:                                # =>This Inner Loop Header: Depth=1
	mov	eax, dword ptr [rdi]
	cmp	eax, 1073741823
	ja	.LBB0_3
# %bb.2:                                #   in Loop: Header=BB0_1 Depth=1
	lea	ecx, [rax + 1]
                                        # kill: def $eax killed $eax killed $rax
	lock		cmpxchg	dword ptr [rdi], ecx
	jne	.LBB0_3
# %bb.4:
	mov	rcx, qword ptr [rdi + 8]
	xor	eax, eax
	test	rcx, rcx
	je	.LBB0_7
# %bb.5:
	cmp	qword ptr [rcx], rsi
	jne	.LBB0_7
# %bb.6:
	mov	eax, dword ptr [rcx + 24]
.LBB0_7:
	lock		dec	dword ptr [rdi]
	ret
.Lfunc_end0:
	.size	_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm, .Lfunc_end0-_ZN7hotpath9episode197godbolt25LookupWithGroupRwSpinlockERNS1_21GroupRwSpinlockBucketEm
	.cfi_endproc
                                        # -- End function
	.globl	_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm # -- Begin function _ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm
	.p2align	4, 0x90
	.type	_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm,@function
_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm: # @_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm
	.cfi_startproc
# %bb.0:
	mov	r8, qword ptr [rdi]
	.p2align	4, 0x90
.LBB1_1:                                # =>This Inner Loop Header: Depth=1
	mov	qword ptr [rsi], r8
	mov	rcx, r8
	#MEMBARRIER
	mov	r8, qword ptr [rdi]
	cmp	rcx, r8
	jne	.LBB1_1
# %bb.2:
	xor	eax, eax
	test	r8, r8
	je	.LBB1_5
# %bb.3:
	cmp	qword ptr [rcx], rdx
	jne	.LBB1_5
# %bb.4:
	mov	eax, dword ptr [rcx + 24]
.LBB1_5:
	mov	qword ptr [rsi], 0
	ret
.Lfunc_end1:
	.size	_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm, .Lfunc_end1-_ZN7hotpath9episode197godbolt20LookupWithHazardSlotERKSt6atomicIPNS1_10PolicyNodeEERNS1_21ThreadLocalHazardSlotEm
	.cfi_endproc
                                        # -- End function
	.globl	_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm # -- Begin function _ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm
	.p2align	4, 0x90
	.type	_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm,@function
_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm: # @_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm
	.cfi_startproc
# %bb.0:
	and	rsi, rdx
	xor	eax, eax
	shl	rsi, 6
	cmp	qword ptr [rdi + rsi], rcx
	jne	.LBB2_2
# %bb.1:
	mov	eax, dword ptr [rdi + rsi + 24]
.LBB2_2:
	ret
.Lfunc_end2:
	.size	_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm, .Lfunc_end2-_ZN7hotpath9episode197godbolt23LookupShardPerCoreLocalEPKNS1_10PolicyNodeEmmm
	.cfi_endproc
                                        # -- End function
	.section	".linker-options","e",@llvm_linker_options
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym __gxx_personality_v0
