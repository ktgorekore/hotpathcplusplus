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
# EPISODE 20: ORDERED MAPS FROM THE CPU UP — INTEL-SYNTAX DISASSEMBLY
# Source: episodes/high_performance/20_trees_and_ordered_maps/godbolt_snippets.cc
# Live Compiler Explorer (GCC 13 vs. Clang 18): https://godbolt.org/z/ffae7on1s
#   1. LookupStdMap          (dependent pointer chase through _Rb_tree_node)
#   2. LowerBoundBranchy     (std::lower_bound with data-dependent jb/jge)
#   3. LowerBoundBranchless  (GCC cmovb vs. Clang deliberate jb branch!)
#   4. BTreeNodeLinearScan   (256B intra-node sequential scan)
# ==============================================================================

# --- 1. GCC 13.3.0 (-std=c++20 -O3 -march=native -masm=intel) ---
	.file	"godbolt_snippets.cc"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm
	.type	_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm, @function
_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm:
.LFB2086:
	.cfi_startproc
	endbr64
	mov	rax, QWORD PTR 16[rdi]
	lea	r8, 8[rdi]
	test	rax, rax
	je	.L5
	mov	rdi, r8
	jmp	.L4
	.p2align 4
	.p2align 3
.L11:
	mov	rdi, rax
	mov	rax, rcx
	test	rax, rax
	je	.L10
.L4:
	mov	rcx, QWORD PTR 16[rax]
	mov	rdx, QWORD PTR 24[rax]
	cmp	QWORD PTR 32[rax], rsi
	jnb	.L11
	mov	rax, rdx
	test	rax, rax
	jne	.L4
.L10:
	cmp	r8, rdi
	je	.L1
	mov	rax, QWORD PTR 40[rdi]
	ret
	.p2align 4
	.p2align 3
.L5:
	xor	eax, eax
.L1:
	ret
	.cfi_endproc
.LFE2086:
	.size	_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm, .-_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm
	.p2align 4
	.globl	_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm
	.type	_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm, @function
_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm:
.LFB2090:
	.cfi_startproc
	endbr64
	sal	rsi, 3
	sar	rsi, 3
	mov	rax, rdi
	.p2align 4
	.p2align 3
.L14:
	test	rsi, rsi
	jle	.L17
.L15:
	mov	rcx, rsi
	sar	rcx
	lea	r8, [rax+rcx*8]
	cmp	QWORD PTR [r8], rdx
	jnb	.L16
	sub	rsi, rcx
	lea	rax, 8[r8]
	dec	rsi
	test	rsi, rsi
	jg	.L15
.L17:
	sub	rax, rdi
	sar	rax, 3
	ret
	.p2align 4
	.p2align 3
.L16:
	mov	rsi, rcx
	jmp	.L14
	.cfi_endproc
.LFE2090:
	.size	_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm, .-_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm
	.p2align 4
	.globl	_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm
	.type	_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm, @function
_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm:
.LFB2091:
	.cfi_startproc
	endbr64
	xor	eax, eax
	test	rsi, rsi
	je	.L18
	mov	rax, rdi
	cmp	rsi, 1
	je	.L20
	.p2align 4
	.p2align 3
.L22:
	mov	rcx, rsi
	shr	rcx
	lea	r8, [rax+rcx*8]
	cmp	QWORD PTR [r8], rdx
	cmovb	rax, r8
	sub	rsi, rcx
	cmp	rsi, 1
	ja	.L22
.L20:
	cmp	QWORD PTR [rax], rdx
	setb	dl
	movzx	edx, dl
	lea	rax, [rax+rdx*8]
	sub	rax, rdi
	sar	rax, 3
.L18:
	ret
	.cfi_endproc
.LFE2091:
	.size	_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm, .-_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm
	.p2align 4
	.globl	_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm
	.type	_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm, @function
_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm:
.LFB2092:
	.cfi_startproc
	endbr64
	mov	rax, rsi
	xor	ecx, ecx
	test	rsi, rsi
	jne	.L28
	ret
	.p2align 4
	.p2align 3
.L30:
	inc	rcx
	cmp	rax, rcx
	je	.L29
.L28:
	cmp	QWORD PTR [rdi+rcx*8], rdx
	jb	.L30
	mov	rax, rcx
.L29:
	ret
	.cfi_endproc
.LFE2092:
	.size	_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm, .-_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm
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
	.globl	_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm # -- Begin function _ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm
	.p2align	4, 0x90
	.type	_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm,@function
_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm: # @_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm
	.cfi_startproc
# %bb.0:
	mov	rax, qword ptr [rdi + 16]
	test	rax, rax
	je	.LBB0_1
# %bb.3:
	add	rdi, 8
	mov	rcx, rdi
	.p2align	4, 0x90
.LBB0_4:                                # =>This Inner Loop Header: Depth=1
	xor	edx, edx
	cmp	qword ptr [rax + 32], rsi
	setb	dl
	cmovae	rcx, rax
	mov	rax, qword ptr [rax + 8*rdx + 16]
	test	rax, rax
	jne	.LBB0_4
# %bb.5:
	cmp	rcx, rdi
	je	.LBB0_1
# %bb.6:
	mov	rax, qword ptr [rcx + 40]
	ret
.LBB0_1:
	xor	eax, eax
	ret
.Lfunc_end0:
	.size	_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm, .Lfunc_end0-_ZN7hotpath9episode207godbolt12LookupStdMapERKSt3mapImmSt4lessImESaISt4pairIKmmEEEm
	.cfi_endproc
                                        # -- End function
	.globl	_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm # -- Begin function _ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm
	.p2align	4, 0x90
	.type	_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm,@function
_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm: # @_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm
	.cfi_startproc
# %bb.0:
	mov	rax, rdi
	test	rsi, rsi
	jle	.LBB1_5
# %bb.1:
	mov	rax, rdi
	mov	rcx, rsi
	jmp	.LBB1_2
	.p2align	4, 0x90
.LBB1_4:                                #   in Loop: Header=BB1_2 Depth=1
	mov	rsi, rcx
	test	rcx, rcx
	jle	.LBB1_5
.LBB1_2:                                # =>This Inner Loop Header: Depth=1
	shr	rcx
	cmp	qword ptr [rax + 8*rcx], rdx
	jae	.LBB1_4
# %bb.3:                                #   in Loop: Header=BB1_2 Depth=1
	lea	rax, [rax + 8*rcx + 8]
	not	rcx
	add	rcx, rsi
	jmp	.LBB1_4
.LBB1_5:
	sub	rax, rdi
	sar	rax, 3
	ret
.Lfunc_end1:
	.size	_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm, .Lfunc_end1-_ZN7hotpath9episode207godbolt17LowerBoundBranchyEPKmmm
	.cfi_endproc
                                        # -- End function
	.globl	_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm # -- Begin function _ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm
	.p2align	4, 0x90
	.type	_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm,@function
_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm: # @_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm
	.cfi_startproc
# %bb.0:
	mov	rax, rsi
	test	rsi, rsi
	je	.LBB2_7
# %bb.1:
	mov	rcx, rdi
	cmp	rax, 1
	jne	.LBB2_2
.LBB2_6:
	xor	eax, eax
	cmp	qword ptr [rcx], rdx
	setb	al
	lea	rax, [rcx + 8*rax]
	sub	rax, rdi
	sar	rax, 3
.LBB2_7:
	ret
.LBB2_2:
	mov	rcx, rdi
	jmp	.LBB2_3
	.p2align	4, 0x90
.LBB2_5:                                #   in Loop: Header=BB2_3 Depth=1
	lea	rcx, [rcx + 8*r8]
	sub	rax, rsi
	cmp	rax, 1
	jbe	.LBB2_6
.LBB2_3:                                # =>This Inner Loop Header: Depth=1
	mov	rsi, rax
	shr	rsi
	mov	r8, rsi
	cmp	qword ptr [rcx + 8*rsi], rdx
	jb	.LBB2_5
# %bb.4:                                #   in Loop: Header=BB2_3 Depth=1
	xor	r8d, r8d
	jmp	.LBB2_5
.Lfunc_end2:
	.size	_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm, .Lfunc_end2-_ZN7hotpath9episode207godbolt20LowerBoundBranchlessEPKmmm
	.cfi_endproc
                                        # -- End function
	.globl	_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm # -- Begin function _ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm
	.p2align	4, 0x90
	.type	_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm,@function
_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm: # @_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm
	.cfi_startproc
# %bb.0:
	xor	eax, eax
	test	rsi, rsi
	je	.LBB3_4
	.p2align	4, 0x90
.LBB3_1:                                # =>This Inner Loop Header: Depth=1
	cmp	qword ptr [rdi + 8*rax], rdx
	jae	.LBB3_4
# %bb.2:                                #   in Loop: Header=BB3_1 Depth=1
	inc	rax
	cmp	rsi, rax
	jne	.LBB3_1
# %bb.3:
	mov	rax, rsi
.LBB3_4:
	ret
.Lfunc_end3:
	.size	_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm, .Lfunc_end3-_ZN7hotpath9episode207godbolt19BTreeNodeLinearScanEPKmmm
	.cfi_endproc
                                        # -- End function
	.section	".linker-options","e",@llvm_linker_options
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym __gxx_personality_v0
