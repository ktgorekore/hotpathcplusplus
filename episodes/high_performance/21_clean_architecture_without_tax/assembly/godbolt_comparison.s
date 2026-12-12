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
# EPISODE 21: MODULAR SOFTWARE WITHOUT THE PERFORMANCE TAX — INTEL DISASSEMBLY
# Disassembled directly from Bazel `-c opt` production archives:
#   - libmodular_telemetry_plugins.a
#   - libmodular_telemetry.a
# Live Compiler Explorer (GCC 13.2 vs. Clang 18.1): https://godbolt.org/z/aPd9znWfK
# ==============================================================================

In archive bazel-bin/episodes/21_clean_architecture_without_tax/libmodular_telemetry_plugins.a:

modular_telemetry_plugins.o:     file format elf64-x86-64


Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_124RegionalBillingViewStage7ProcessERNS0_16BorrowedSpanViewE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingViewStage::Process(hotpath::episode21::BorrowedSpanView&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	8b 56 18             	mov    edx,DWORD PTR [rsi+0x18]
   7:	b8 0a 00 00 00       	mov    eax,0xa
   c:	c4 e2 7b f7 46 1c    	shrx   eax,DWORD PTR [rsi+0x1c],eax
  12:	48 89 f1             	mov    rcx,rsi
  15:	48 8b 7f 08          	mov    rdi,QWORD PTR [rdi+0x8]
  19:	48 69 d2 d3 4d 62 10 	imul   rdx,rdx,0x10624dd3
  20:	48 c1 ea 24          	shr    rdx,0x24
  24:	48 01 c2             	add    rdx,rax
  27:	8b 46 24             	mov    eax,DWORD PTR [rsi+0x24]
  2a:	48 01 c2             	add    rdx,rax
  2d:	8b 46 20             	mov    eax,DWORD PTR [rsi+0x20]
  30:	48 be 4b 59 86 38 d6 	movabs rsi,0x346dc5d63886594b
  37:	c5 6d 34 
  3a:	48 0f af d0          	imul   rdx,rax
  3e:	48 89 d0             	mov    rax,rdx
  41:	48 f7 e6             	mul    rsi
  44:	0f b7 41 3a          	movzx  eax,WORD PTR [rcx+0x3a]
  48:	48 c1 ea 0b          	shr    rdx,0xb
  4c:	83 e0 03             	and    eax,0x3
  4f:	8b 44 87 68          	mov    eax,DWORD PTR [rdi+rax*4+0x68]
  53:	48 0f af d0          	imul   rdx,rax
  57:	48 89 d0             	mov    rax,rdx
  5a:	48 f7 e6             	mul    rsi
  5d:	b8 01 00 00 00       	mov    eax,0x1
  62:	48 c1 ea 0b          	shr    rdx,0xb
  66:	48 89 51 30          	mov    QWORD PTR [rcx+0x30],rdx
  6a:	c3                   	ret

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_125RegionalBillingBatchStage12ProcessBatchERNS0_9SpanBatchE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	4c 8b 86 18 cc 00 00 	mov    r8,QWORD PTR [rsi+0xcc18]
   b:	4d 85 c0             	test   r8,r8
   e:	74 78                	je     88 <hotpath::episode21::(anonymous namespace)::RegionalBillingBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x88>
  10:	31 c9                	xor    ecx,ecx
  12:	48 bf 4b 59 86 38 d6 	movabs rdi,0x346dc5d63886594b
  19:	c5 6d 34 
  1c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
  20:	8b 94 8e 18 78 00 00 	mov    edx,DWORD PTR [rsi+rcx*4+0x7818]
  27:	b8 0a 00 00 00       	mov    eax,0xa
  2c:	c4 e2 7b f7 84 8e 18 	shrx   eax,DWORD PTR [rsi+rcx*4+0x8818],eax
  33:	88 00 00 
  36:	48 69 d2 d3 4d 62 10 	imul   rdx,rdx,0x10624dd3
  3d:	48 c1 ea 24          	shr    rdx,0x24
  41:	48 01 c2             	add    rdx,rax
  44:	8b 84 8e 18 68 00 00 	mov    eax,DWORD PTR [rsi+rcx*4+0x6818]
  4b:	48 01 c2             	add    rdx,rax
  4e:	8b 84 8e 18 58 00 00 	mov    eax,DWORD PTR [rsi+rcx*4+0x5818]
  55:	48 0f af d0          	imul   rdx,rax
  59:	48 89 d0             	mov    rax,rdx
  5c:	48 f7 e7             	mul    rdi
  5f:	8b 84 8e 18 98 00 00 	mov    eax,DWORD PTR [rsi+rcx*4+0x9818]
  66:	48 c1 ea 0b          	shr    rdx,0xb
  6a:	48 0f af d0          	imul   rdx,rax
  6e:	48 89 d0             	mov    rax,rdx
  71:	48 f7 e7             	mul    rdi
  74:	48 c1 ea 0b          	shr    rdx,0xb
  78:	48 89 94 ce 18 a8 00 	mov    QWORD PTR [rsi+rcx*8+0xa818],rdx
  7f:	00 
  80:	48 ff c1             	inc    rcx
  83:	49 39 c8             	cmp    r8,rcx
  86:	75 98                	jne    20 <hotpath::episode21::(anonymous namespace)::RegionalBillingBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x20>
  88:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118SanitizeValueStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::~SanitizeValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_122TenantPolicyValueStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::~TenantPolicyValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118RouteSloValueStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::~RouteSloValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_125RegionalBillingValueStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::~RegionalBillingValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_117SanitizeViewStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::~SanitizeViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_121TenantPolicyViewStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::~TenantPolicyViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_117RouteSloViewStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::~RouteSloViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_124RegionalBillingViewStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingViewStage::~RegionalBillingViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118SanitizeBatchStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::~SanitizeBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_122TenantPolicyBatchStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::~TenantPolicyBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118RouteSloBatchStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::~RouteSloBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_125RegionalBillingBatchStageD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingBatchStage::~RegionalBillingBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_124ProductionSpanWireParserD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::~ProductionSpanWireParser()>:
   0:	f3 0f 1e fa          	endbr64
   4:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCaseD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::~ProductionWireIngestUseCase()>:
   0:	f3 0f 1e fa          	endbr64
   4:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::~ProductionWireIngestUseCase()+0xb>
   b:	48 89 07             	mov    QWORD PTR [rdi],rax
   e:	48 8b 7f 10          	mov    rdi,QWORD PTR [rdi+0x10]
  12:	48 85 ff             	test   rdi,rdi
  15:	74 09                	je     20 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::~ProductionWireIngestUseCase()+0x20>
  17:	48 8b 07             	mov    rax,QWORD PTR [rdi]
  1a:	ff 60 08             	jmp    QWORD PTR [rax+0x8]
  1d:	0f 1f 00             	nop    DWORD PTR [rax]
  20:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressControllerD2Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::~ProductionWireIngressController()>:
   0:	f3 0f 1e fa          	endbr64
   4:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # b <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::~ProductionWireIngressController()+0xb>
   b:	48 89 07             	mov    QWORD PTR [rdi],rax
   e:	48 8b 7f 10          	mov    rdi,QWORD PTR [rdi+0x10]
  12:	48 85 ff             	test   rdi,rdi
  15:	74 09                	je     20 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::~ProductionWireIngressController()+0x20>
  17:	48 8b 07             	mov    rax,QWORD PTR [rdi]
  1a:	ff 60 08             	jmp    QWORD PTR [rax+0x8]
  1d:	0f 1f 00             	nop    DWORD PTR [rax]
  20:	c3                   	ret

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118SanitizeValueStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::~SanitizeValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_122TenantPolicyValueStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::~TenantPolicyValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118RouteSloValueStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::~RouteSloValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_125RegionalBillingValueStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::~RegionalBillingValueStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_117SanitizeViewStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::~SanitizeViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_121TenantPolicyViewStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::~TenantPolicyViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_117RouteSloViewStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::~RouteSloViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_124RegionalBillingViewStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingViewStage::~RegionalBillingViewStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118SanitizeBatchStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::~SanitizeBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 08 00 00 00       	mov    esi,0x8
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_122TenantPolicyBatchStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::~TenantPolicyBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_118RouteSloBatchStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::~RouteSloBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_125RegionalBillingBatchStageD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingBatchStage::~RegionalBillingBatchStage()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 08 00 00 00       	mov    esi,0x8
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_124ProductionSpanWireParserD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::~ProductionSpanWireParser()>:
   0:	f3 0f 1e fa          	endbr64
   4:	be 10 00 00 00       	mov    esi,0x10
   9:	e9 00 00 00 00       	jmp    e <.LC6+0x1>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCaseD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::~ProductionWireIngestUseCase()>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::~ProductionWireIngestUseCase()+0xc>
   c:	48 89 e5             	mov    rbp,rsp
   f:	53                   	push   rbx
  10:	48 89 fb             	mov    rbx,rdi
  13:	48 83 ec 08          	sub    rsp,0x8
  17:	48 89 07             	mov    QWORD PTR [rdi],rax
  1a:	48 8b 7f 10          	mov    rdi,QWORD PTR [rdi+0x10]
  1e:	48 85 ff             	test   rdi,rdi
  21:	74 06                	je     29 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::~ProductionWireIngestUseCase()+0x29>
  23:	48 8b 07             	mov    rax,QWORD PTR [rdi]
  26:	ff 50 08             	call   QWORD PTR [rax+0x8]
  29:	48 89 df             	mov    rdi,rbx
  2c:	48 8b 5d f8          	mov    rbx,QWORD PTR [rbp-0x8]
  30:	be 18 00 00 00       	mov    esi,0x18
  35:	c9                   	leave
  36:	e9 00 00 00 00       	jmp    3b <.LC8+0x28>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressControllerD0Ev:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::~ProductionWireIngressController()>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::~ProductionWireIngressController()+0xc>
   c:	48 89 e5             	mov    rbp,rsp
   f:	53                   	push   rbx
  10:	48 89 fb             	mov    rbx,rdi
  13:	48 83 ec 08          	sub    rsp,0x8
  17:	48 89 07             	mov    QWORD PTR [rdi],rax
  1a:	48 8b 7f 10          	mov    rdi,QWORD PTR [rdi+0x10]
  1e:	48 85 ff             	test   rdi,rdi
  21:	74 06                	je     29 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::~ProductionWireIngressController()+0x29>
  23:	48 8b 07             	mov    rax,QWORD PTR [rdi]
  26:	ff 50 08             	call   QWORD PTR [rax+0x8]
  29:	48 89 df             	mov    rdi,rbx
  2c:	48 8b 5d f8          	mov    rbx,QWORD PTR [rbp-0x8]
  30:	be 18 00 00 00       	mov    esi,0x18
  35:	c9                   	leave
  36:	e9 00 00 00 00       	jmp    3b <.LC8+0x28>

Disassembly of section .text._ZN7hotpath9episode2118WireParseExceptionD2Ev:

0000000000000000 <hotpath::episode21::WireParseException::~WireParseException()>:
   0:	f3 0f 1e fa          	endbr64
   4:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # b <hotpath::episode21::WireParseException::~WireParseException()+0xb>
   b:	48 89 07             	mov    QWORD PTR [rdi],rax
   e:	e9 00 00 00 00       	jmp    13 <.LC8>

Disassembly of section .text._ZN7hotpath9episode2118WireParseExceptionD0Ev:

0000000000000000 <hotpath::episode21::WireParseException::~WireParseException()>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # c <hotpath::episode21::WireParseException::~WireParseException()+0xc>
   c:	48 89 e5             	mov    rbp,rsp
   f:	53                   	push   rbx
  10:	48 89 fb             	mov    rbx,rdi
  13:	48 83 ec 08          	sub    rsp,0x8
  17:	48 89 07             	mov    QWORD PTR [rdi],rax
  1a:	e8 00 00 00 00       	call   1f <hotpath::episode21::WireParseException::~WireParseException()+0x1f>
  1f:	48 89 df             	mov    rdi,rbx
  22:	48 8b 5d f8          	mov    rbx,QWORD PTR [rbp-0x8]
  26:	be 18 00 00 00       	mov    esi,0x18
  2b:	c9                   	leave
  2c:	e9 00 00 00 00       	jmp    31 <.LC8+0x1e>

Disassembly of section .text._ZNKSt17basic_string_viewIcSt11char_traitsIcEE6substrEmm.isra.0:

0000000000000000 <std::basic_string_view<char, std::char_traits<char> >::substr(unsigned long, unsigned long) const [clone .isra.0]>:
   0:	48 39 d7             	cmp    rdi,rdx
   3:	72 11                	jb     16 <std::basic_string_view<char, std::char_traits<char> >::substr(unsigned long, unsigned long) const [clone .isra.0]+0x16>
   5:	48 29 d7             	sub    rdi,rdx
   8:	48 89 c8             	mov    rax,rcx
   b:	48 39 cf             	cmp    rdi,rcx
   e:	48 0f 46 c7          	cmovbe rax,rdi
  12:	48 01 f2             	add    rdx,rsi
  15:	c3                   	ret
  16:	55                   	push   rbp
  17:	48 89 f9             	mov    rcx,rdi
  1a:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 21 <std::basic_string_view<char, std::char_traits<char> >::substr(unsigned long, unsigned long) const [clone .isra.0]+0x21>
  21:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 28 <std::basic_string_view<char, std::char_traits<char> >::substr(unsigned long, unsigned long) const [clone .isra.0]+0x28>
  28:	48 89 e5             	mov    rbp,rsp
  2b:	31 c0                	xor    eax,eax
  2d:	e8 00 00 00 00       	call   32 <.LC8+0x1f>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_125RegionalBillingValueStage7ProcessENS0_12OwnedSpanDtoE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	c5 fa 6f 42 18       	vmovdqu xmm0,XMMWORD PTR [rdx+0x18]
   9:	48 89 d1             	mov    rcx,rdx
   c:	44 8b 52 38          	mov    r10d,DWORD PTR [rdx+0x38]
  10:	49 b8 4b 59 86 38 d6 	movabs r8,0x346dc5d63886594b
  17:	c5 6d 34 
  1a:	4c 8b 4e 08          	mov    r9,QWORD PTR [rsi+0x8]
  1e:	c5 fa 6f 09          	vmovdqu xmm1,XMMWORD PTR [rcx]
  22:	48 8d 77 50          	lea    rsi,[rdi+0x50]
  26:	c5 f9 7e c2          	vmovd  edx,xmm0
  2a:	c4 e3 79 16 c0 01    	vpextrd eax,xmm0,0x1
  30:	48 69 d2 d3 4d 62 10 	imul   rdx,rdx,0x10624dd3
  37:	c1 e8 0a             	shr    eax,0xa
  3a:	48 c1 ea 24          	shr    rdx,0x24
  3e:	48 01 c2             	add    rdx,rax
  41:	c4 e3 79 16 c0 03    	vpextrd eax,xmm0,0x3
  47:	48 01 c2             	add    rdx,rax
  4a:	c4 e3 79 16 c0 02    	vpextrd eax,xmm0,0x2
  50:	48 0f af d0          	imul   rdx,rax
  54:	48 89 d0             	mov    rax,rdx
  57:	49 f7 e0             	mul    r8
  5a:	0f b7 41 3a          	movzx  eax,WORD PTR [rcx+0x3a]
  5e:	48 c1 ea 0b          	shr    rdx,0xb
  62:	83 e0 03             	and    eax,0x3
  65:	41 8b 44 81 68       	mov    eax,DWORD PTR [r9+rax*4+0x68]
  6a:	48 0f af d0          	imul   rdx,rax
  6e:	48 89 d0             	mov    rax,rdx
  71:	49 f7 e0             	mul    r8
  74:	48 8b 41 10          	mov    rax,QWORD PTR [rcx+0x10]
  78:	48 c1 ea 0b          	shr    rdx,0xb
  7c:	48 89 51 30          	mov    QWORD PTR [rcx+0x30],rdx
  80:	48 89 47 10          	mov    QWORD PTR [rdi+0x10],rax
  84:	8b 41 28             	mov    eax,DWORD PTR [rcx+0x28]
  87:	48 89 57 30          	mov    QWORD PTR [rdi+0x30],rdx
  8b:	c5 fa 7f 0f          	vmovdqu XMMWORD PTR [rdi],xmm1
  8f:	44 89 57 38          	mov    DWORD PTR [rdi+0x38],r10d
  93:	c5 fa 7f 47 18       	vmovdqu XMMWORD PTR [rdi+0x18],xmm0
  98:	89 47 28             	mov    DWORD PTR [rdi+0x28],eax
  9b:	0f b6 41 3c          	movzx  eax,BYTE PTR [rcx+0x3c]
  9f:	48 89 77 40          	mov    QWORD PTR [rdi+0x40],rsi
  a3:	88 47 3c             	mov    BYTE PTR [rdi+0x3c],al
  a6:	48 8b 51 40          	mov    rdx,QWORD PTR [rcx+0x40]
  aa:	48 8d 41 50          	lea    rax,[rcx+0x50]
  ae:	48 39 c2             	cmp    rdx,rax
  b1:	74 6d                	je     120 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x120>
  b3:	48 89 57 40          	mov    QWORD PTR [rdi+0x40],rdx
  b7:	48 8b 51 50          	mov    rdx,QWORD PTR [rcx+0x50]
  bb:	48 89 57 50          	mov    QWORD PTR [rdi+0x50],rdx
  bf:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
  c3:	48 8d 77 70          	lea    rsi,[rdi+0x70]
  c7:	48 89 57 48          	mov    QWORD PTR [rdi+0x48],rdx
  cb:	48 89 41 40          	mov    QWORD PTR [rcx+0x40],rax
  cf:	48 c7 41 48 00 00 00 	mov    QWORD PTR [rcx+0x48],0x0
  d6:	00 
  d7:	c6 41 50 00          	mov    BYTE PTR [rcx+0x50],0x0
  db:	48 89 77 60          	mov    QWORD PTR [rdi+0x60],rsi
  df:	48 8b 51 60          	mov    rdx,QWORD PTR [rcx+0x60]
  e3:	48 8d 41 70          	lea    rax,[rcx+0x70]
  e7:	48 39 c2             	cmp    rdx,rax
  ea:	0f 84 80 00 00 00    	je     170 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x170>
  f0:	48 89 57 60          	mov    QWORD PTR [rdi+0x60],rdx
  f4:	48 8b 51 70          	mov    rdx,QWORD PTR [rcx+0x70]
  f8:	48 89 57 70          	mov    QWORD PTR [rdi+0x70],rdx
  fc:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 100:	48 89 41 60          	mov    QWORD PTR [rcx+0x60],rax
 104:	48 89 57 68          	mov    QWORD PTR [rdi+0x68],rdx
 108:	48 c7 41 68 00 00 00 	mov    QWORD PTR [rcx+0x68],0x0
 10f:	00 
 110:	c6 41 70 00          	mov    BYTE PTR [rcx+0x70],0x0
 114:	48 89 f8             	mov    rax,rdi
 117:	c6 87 80 00 00 00 01 	mov    BYTE PTR [rdi+0x80],0x1
 11e:	c3                   	ret
 11f:	90                   	nop
 120:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
 124:	4c 8d 42 01          	lea    r8,[rdx+0x1]
 128:	41 83 f8 08          	cmp    r8d,0x8
 12c:	0f 83 8e 00 00 00    	jae    1c0 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1c0>
 132:	41 f6 c0 04          	test   r8b,0x4
 136:	0f 85 54 01 00 00    	jne    290 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x290>
 13c:	45 85 c0             	test   r8d,r8d
 13f:	74 82                	je     c3 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xc3>
 141:	0f b6 51 50          	movzx  edx,BYTE PTR [rcx+0x50]
 145:	88 57 50             	mov    BYTE PTR [rdi+0x50],dl
 148:	41 f6 c0 02          	test   r8b,0x2
 14c:	0f 84 6d ff ff ff    	je     bf <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xbf>
 152:	45 89 c0             	mov    r8d,r8d
 155:	42 0f b7 54 00 fe    	movzx  edx,WORD PTR [rax+r8*1-0x2]
 15b:	66 42 89 54 06 fe    	mov    WORD PTR [rsi+r8*1-0x2],dx
 161:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
 165:	e9 59 ff ff ff       	jmp    c3 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xc3>
 16a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 170:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 174:	4c 8d 42 01          	lea    r8,[rdx+0x1]
 178:	41 83 f8 08          	cmp    r8d,0x8
 17c:	0f 83 9e 00 00 00    	jae    220 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x220>
 182:	41 f6 c0 04          	test   r8b,0x4
 186:	0f 85 e8 00 00 00    	jne    274 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x274>
 18c:	45 85 c0             	test   r8d,r8d
 18f:	0f 84 6b ff ff ff    	je     100 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x100>
 195:	0f b6 51 70          	movzx  edx,BYTE PTR [rcx+0x70]
 199:	88 57 70             	mov    BYTE PTR [rdi+0x70],dl
 19c:	41 f6 c0 02          	test   r8b,0x2
 1a0:	0f 84 56 ff ff ff    	je     fc <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xfc>
 1a6:	45 89 c0             	mov    r8d,r8d
 1a9:	42 0f b7 54 00 fe    	movzx  edx,WORD PTR [rax+r8*1-0x2]
 1af:	66 42 89 54 06 fe    	mov    WORD PTR [rsi+r8*1-0x2],dx
 1b5:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 1b9:	e9 42 ff ff ff       	jmp    100 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x100>
 1be:	66 90                	xchg   ax,ax
 1c0:	48 8b 51 50          	mov    rdx,QWORD PTR [rcx+0x50]
 1c4:	49 89 c3             	mov    r11,rax
 1c7:	48 89 57 50          	mov    QWORD PTR [rdi+0x50],rdx
 1cb:	44 89 c2             	mov    edx,r8d
 1ce:	4c 8b 4c 10 f8       	mov    r9,QWORD PTR [rax+rdx*1-0x8]
 1d3:	4c 89 4c 16 f8       	mov    QWORD PTR [rsi+rdx*1-0x8],r9
 1d8:	4c 8d 4f 58          	lea    r9,[rdi+0x58]
 1dc:	49 83 e1 f8          	and    r9,0xfffffffffffffff8
 1e0:	4c 29 ce             	sub    rsi,r9
 1e3:	41 01 f0             	add    r8d,esi
 1e6:	49 29 f3             	sub    r11,rsi
 1e9:	41 83 e0 f8          	and    r8d,0xfffffff8
 1ed:	41 83 f8 08          	cmp    r8d,0x8
 1f1:	0f 82 c8 fe ff ff    	jb     bf <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xbf>
 1f7:	41 83 e0 f8          	and    r8d,0xfffffff8
 1fb:	31 d2                	xor    edx,edx
 1fd:	89 d6                	mov    esi,edx
 1ff:	83 c2 08             	add    edx,0x8
 202:	4d 8b 14 33          	mov    r10,QWORD PTR [r11+rsi*1]
 206:	4d 89 14 31          	mov    QWORD PTR [r9+rsi*1],r10
 20a:	44 39 c2             	cmp    edx,r8d
 20d:	72 ee                	jb     1fd <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1fd>
 20f:	e9 ab fe ff ff       	jmp    bf <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xbf>
 214:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 21b:	00 00 00 00 
 21f:	90                   	nop
 220:	48 8b 51 70          	mov    rdx,QWORD PTR [rcx+0x70]
 224:	49 89 c3             	mov    r11,rax
 227:	48 89 57 70          	mov    QWORD PTR [rdi+0x70],rdx
 22b:	44 89 c2             	mov    edx,r8d
 22e:	4c 8b 4c 10 f8       	mov    r9,QWORD PTR [rax+rdx*1-0x8]
 233:	4c 89 4c 16 f8       	mov    QWORD PTR [rsi+rdx*1-0x8],r9
 238:	4c 8d 4f 78          	lea    r9,[rdi+0x78]
 23c:	49 83 e1 f8          	and    r9,0xfffffffffffffff8
 240:	4c 29 ce             	sub    rsi,r9
 243:	41 01 f0             	add    r8d,esi
 246:	49 29 f3             	sub    r11,rsi
 249:	41 83 e0 f8          	and    r8d,0xfffffff8
 24d:	41 83 f8 08          	cmp    r8d,0x8
 251:	0f 82 a5 fe ff ff    	jb     fc <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xfc>
 257:	41 83 e0 f8          	and    r8d,0xfffffff8
 25b:	31 d2                	xor    edx,edx
 25d:	89 d6                	mov    esi,edx
 25f:	83 c2 08             	add    edx,0x8
 262:	4d 8b 14 33          	mov    r10,QWORD PTR [r11+rsi*1]
 266:	4d 89 14 31          	mov    QWORD PTR [r9+rsi*1],r10
 26a:	44 39 c2             	cmp    edx,r8d
 26d:	72 ee                	jb     25d <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x25d>
 26f:	e9 88 fe ff ff       	jmp    fc <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xfc>
 274:	8b 51 70             	mov    edx,DWORD PTR [rcx+0x70]
 277:	45 89 c0             	mov    r8d,r8d
 27a:	89 57 70             	mov    DWORD PTR [rdi+0x70],edx
 27d:	42 8b 54 00 fc       	mov    edx,DWORD PTR [rax+r8*1-0x4]
 282:	42 89 54 06 fc       	mov    DWORD PTR [rsi+r8*1-0x4],edx
 287:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 28b:	e9 70 fe ff ff       	jmp    100 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x100>
 290:	8b 51 50             	mov    edx,DWORD PTR [rcx+0x50]
 293:	45 89 c0             	mov    r8d,r8d
 296:	89 57 50             	mov    DWORD PTR [rdi+0x50],edx
 299:	42 8b 54 00 fc       	mov    edx,DWORD PTR [rax+r8*1-0x4]
 29e:	42 89 54 06 fc       	mov    DWORD PTR [rsi+r8*1-0x4],edx
 2a3:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
 2a7:	e9 17 fe ff ff       	jmp    c3 <hotpath::episode21::(anonymous namespace)::RegionalBillingValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xc3>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_122TenantPolicyValueStage7ProcessENS0_12OwnedSpanDtoE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 f0             	mov    rax,rsi
   8:	48 89 d1             	mov    rcx,rdx
   b:	48 89 e5             	mov    rbp,rsp
   e:	41 57                	push   r15
  10:	41 56                	push   r14
  12:	41 55                	push   r13
  14:	41 54                	push   r12
  16:	53                   	push   rbx
  17:	4c 8b 48 08          	mov    r9,QWORD PTR [rax+0x8]
  1b:	48 8b 72 08          	mov    rsi,QWORD PTR [rdx+0x8]
  1f:	4c 8b 7a 10          	mov    r15,QWORD PTR [rdx+0x10]
  23:	44 0f b7 42 38       	movzx  r8d,WORD PTR [rdx+0x38]
  28:	41 0f b6 41 20       	movzx  eax,BYTE PTR [r9+0x20]
  2d:	3c 01                	cmp    al,0x1
  2f:	0f 86 fb 01 00 00    	jbe    230 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x230>
  35:	45 0f b6 51 21       	movzx  r10d,BYTE PTR [r9+0x21]
  3a:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
  41:	f9 d5 79 
  44:	49 8b 59 28          	mov    rbx,QWORD PTR [r9+0x28]
  48:	4d 8b 61 30          	mov    r12,QWORD PTR [r9+0x30]
  4c:	45 31 ed             	xor    r13d,r13d
  4f:	49 31 f2             	xor    r10,rsi
  52:	0f 18 1b             	prefetcht2 BYTE PTR [rbx]
  55:	c4 42 ab f6 da       	mulx   r11,r10,r10
  5a:	4c 89 da             	mov    rdx,r11
  5d:	44 0f b6 d8          	movzx  r11d,al
  61:	4c 31 d2             	xor    rdx,r10
  64:	c4 e2 f8 f5 c2       	bzhi   rax,rdx,rax
  69:	48 c1 ea 39          	shr    rdx,0x39
  6d:	62 f2 7d 08 7a c2    	vpbroadcastb xmm0,edx
  73:	c5 fa 6f 0c 03       	vmovdqu xmm1,XMMWORD PTR [rbx+rax*1]
  78:	48 8d 14 40          	lea    rdx,[rax+rax*2]
  7c:	41 0f 18 0c d4       	prefetcht0 BYTE PTR [r12+rdx*8]
  81:	c5 f9 74 d9          	vpcmpeqb xmm3,xmm0,xmm1
  85:	c5 79 d7 d3          	vpmovmskb r10d,xmm3
  89:	45 85 d2             	test   r10d,r10d
  8c:	0f 84 de 01 00 00    	je     270 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x270>
  92:	f3 41 0f bc d2       	tzcnt  edx,r10d
  97:	48 01 c2             	add    rdx,rax
  9a:	c4 e2 a0 f5 d2       	bzhi   rdx,rdx,r11
  9f:	48 8d 14 52          	lea    rdx,[rdx+rdx*2]
  a3:	4d 8d 0c d4          	lea    r9,[r12+rdx*8]
  a7:	49 3b 31             	cmp    rsi,QWORD PTR [r9]
  aa:	0f 85 b0 01 00 00    	jne    260 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x260>
  b0:	45 31 d2             	xor    r10d,r10d
  b3:	41 80 79 08 00       	cmp    BYTE PTR [r9+0x8],0x0
  b8:	75 26                	jne    e0 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xe0>
  ba:	44 88 55 cc          	mov    BYTE PTR [rbp-0x34],r10b
  be:	45 84 d2             	test   r10b,r10b
  c1:	75 6e                	jne    131 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x131>
  c3:	c6 87 80 00 00 00 00 	mov    BYTE PTR [rdi+0x80],0x0
  ca:	5b                   	pop    rbx
  cb:	48 89 f8             	mov    rax,rdi
  ce:	41 5c                	pop    r12
  d0:	41 5d                	pop    r13
  d2:	41 5e                	pop    r14
  d4:	41 5f                	pop    r15
  d6:	5d                   	pop    rbp
  d7:	c3                   	ret
  d8:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
  df:	00 
  e0:	66 41 81 f8 8f 01    	cmp    r8w,0x18f
  e6:	77 28                	ja     110 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x110>
  e8:	41 8b 41 0c          	mov    eax,DWORD PTR [r9+0xc]
  ec:	83 f8 01             	cmp    eax,0x1
  ef:	76 1f                	jbe    110 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x110>
  f1:	41 89 c3             	mov    r11d,eax
  f4:	31 d2                	xor    edx,edx
  f6:	4c 89 f8             	mov    rax,r15
  f9:	49 f7 f3             	div    r11
  fc:	48 85 d2             	test   rdx,rdx
  ff:	75 b9                	jne    ba <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xba>
 101:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 108:	00 00 00 00 
 10c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 110:	45 31 f6             	xor    r14d,r14d
 113:	41 80 79 09 01       	cmp    BYTE PTR [r9+0x9],0x1
 118:	41 ba 01 00 00 00    	mov    r10d,0x1
 11e:	c4 c1 79 6e 51 10    	vmovd  xmm2,DWORD PTR [r9+0x10]
 124:	44 88 55 cc          	mov    BYTE PTR [rbp-0x34],r10b
 128:	41 0f 94 c6          	sete   r14b
 12c:	45 84 d2             	test   r10b,r10b
 12f:	74 92                	je     c3 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xc3>
 131:	44 0b 71 28          	or     r14d,DWORD PTR [rcx+0x28]
 135:	48 8b 41 30          	mov    rax,QWORD PTR [rcx+0x30]
 139:	c5 f9 7e 51 20       	vmovd  DWORD PTR [rcx+0x20],xmm2
 13e:	c5 fa 7e 21          	vmovq  xmm4,QWORD PTR [rcx]
 142:	41 0f b7 d0          	movzx  edx,r8w
 146:	c4 e3 69 22 51 24 01 	vpinsrd xmm2,xmm2,DWORD PTR [rcx+0x24],0x1
 14d:	c5 f9 6e 69 18       	vmovd  xmm5,DWORD PTR [rcx+0x18]
 152:	44 89 71 28          	mov    DWORD PTR [rcx+0x28],r14d
 156:	48 89 47 30          	mov    QWORD PTR [rdi+0x30],rax
 15a:	0f b7 41 3a          	movzx  eax,WORD PTR [rcx+0x3a]
 15e:	4c 89 7f 10          	mov    QWORD PTR [rdi+0x10],r15
 162:	c4 e3 d9 22 c6 01    	vpinsrq xmm0,xmm4,rsi,0x1
 168:	48 8d 77 50          	lea    rsi,[rdi+0x50]
 16c:	44 89 77 28          	mov    DWORD PTR [rdi+0x28],r14d
 170:	c5 fa 7f 07          	vmovdqu XMMWORD PTR [rdi],xmm0
 174:	c4 e3 51 22 41 1c 01 	vpinsrd xmm0,xmm5,DWORD PTR [rcx+0x1c],0x1
 17b:	c1 e0 10             	shl    eax,0x10
 17e:	41 89 c0             	mov    r8d,eax
 181:	0f b6 41 3c          	movzx  eax,BYTE PTR [rcx+0x3c]
 185:	48 89 77 40          	mov    QWORD PTR [rdi+0x40],rsi
 189:	41 09 d0             	or     r8d,edx
 18c:	c5 f9 6c c2          	vpunpcklqdq xmm0,xmm0,xmm2
 190:	c5 fa 7f 47 18       	vmovdqu XMMWORD PTR [rdi+0x18],xmm0
 195:	44 89 47 38          	mov    DWORD PTR [rdi+0x38],r8d
 199:	88 47 3c             	mov    BYTE PTR [rdi+0x3c],al
 19c:	48 8b 51 40          	mov    rdx,QWORD PTR [rcx+0x40]
 1a0:	48 8d 41 50          	lea    rax,[rcx+0x50]
 1a4:	48 39 c2             	cmp    rdx,rax
 1a7:	0f 84 33 01 00 00    	je     2e0 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x2e0>
 1ad:	48 89 57 40          	mov    QWORD PTR [rdi+0x40],rdx
 1b1:	48 8b 51 50          	mov    rdx,QWORD PTR [rcx+0x50]
 1b5:	48 89 57 50          	mov    QWORD PTR [rdi+0x50],rdx
 1b9:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
 1bd:	48 8d 77 70          	lea    rsi,[rdi+0x70]
 1c1:	48 89 57 48          	mov    QWORD PTR [rdi+0x48],rdx
 1c5:	48 89 41 40          	mov    QWORD PTR [rcx+0x40],rax
 1c9:	48 c7 41 48 00 00 00 	mov    QWORD PTR [rcx+0x48],0x0
 1d0:	00 
 1d1:	c6 41 50 00          	mov    BYTE PTR [rcx+0x50],0x0
 1d5:	48 89 77 60          	mov    QWORD PTR [rdi+0x60],rsi
 1d9:	48 8b 51 60          	mov    rdx,QWORD PTR [rcx+0x60]
 1dd:	48 8d 41 70          	lea    rax,[rcx+0x70]
 1e1:	48 39 c2             	cmp    rdx,rax
 1e4:	0f 84 a6 00 00 00    	je     290 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x290>
 1ea:	48 89 57 60          	mov    QWORD PTR [rdi+0x60],rdx
 1ee:	48 8b 51 70          	mov    rdx,QWORD PTR [rcx+0x70]
 1f2:	48 89 57 70          	mov    QWORD PTR [rdi+0x70],rdx
 1f6:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 1fa:	48 89 41 60          	mov    QWORD PTR [rcx+0x60],rax
 1fe:	48 89 57 68          	mov    QWORD PTR [rdi+0x68],rdx
 202:	48 c7 41 68 00 00 00 	mov    QWORD PTR [rcx+0x68],0x0
 209:	00 
 20a:	c6 41 70 00          	mov    BYTE PTR [rcx+0x70],0x0
 20e:	c6 87 80 00 00 00 01 	mov    BYTE PTR [rdi+0x80],0x1
 215:	5b                   	pop    rbx
 216:	48 89 f8             	mov    rax,rdi
 219:	41 5c                	pop    r12
 21b:	41 5d                	pop    r13
 21d:	41 5e                	pop    r14
 21f:	41 5f                	pop    r15
 221:	5d                   	pop    rbp
 222:	c3                   	ret
 223:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 22a:	00 00 00 00 
 22e:	66 90                	xchg   ax,ax
 230:	49 8b 41 20          	mov    rax,QWORD PTR [r9+0x20]
 234:	45 31 d2             	xor    r10d,r10d
 237:	48 c1 e8 11          	shr    rax,0x11
 23b:	0f 84 79 fe ff ff    	je     ba <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xba>
 241:	4d 8b 49 30          	mov    r9,QWORD PTR [r9+0x30]
 245:	49 3b 31             	cmp    rsi,QWORD PTR [r9]
 248:	0f 84 62 fe ff ff    	je     b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xb0>
 24e:	e9 67 fe ff ff       	jmp    ba <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xba>
 253:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 25a:	00 00 00 00 
 25e:	66 90                	xchg   ax,ax
 260:	c4 c2 28 f3 ca       	blsr   r10d,r10d
 265:	0f 85 27 fe ff ff    	jne    92 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x92>
 26b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 270:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 275:	c5 f9 d7 d1          	vpmovmskb edx,xmm1
 279:	85 d2                	test   edx,edx
 27b:	0f 84 63 01 00 00    	je     3e4 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x3e4>
 281:	45 31 d2             	xor    r10d,r10d
 284:	e9 31 fe ff ff       	jmp    ba <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xba>
 289:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 290:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 294:	4c 8d 42 01          	lea    r8,[rdx+0x1]
 298:	41 83 f8 08          	cmp    r8d,0x8
 29c:	0f 83 ee 00 00 00    	jae    390 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x390>
 2a2:	41 f6 c0 04          	test   r8b,0x4
 2a6:	0f 85 65 01 00 00    	jne    411 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x411>
 2ac:	45 85 c0             	test   r8d,r8d
 2af:	0f 84 45 ff ff ff    	je     1fa <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1fa>
 2b5:	0f b6 51 70          	movzx  edx,BYTE PTR [rcx+0x70]
 2b9:	88 57 70             	mov    BYTE PTR [rdi+0x70],dl
 2bc:	41 f6 c0 02          	test   r8b,0x2
 2c0:	0f 84 30 ff ff ff    	je     1f6 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1f6>
 2c6:	45 89 c0             	mov    r8d,r8d
 2c9:	42 0f b7 54 00 fe    	movzx  edx,WORD PTR [rax+r8*1-0x2]
 2cf:	66 42 89 54 06 fe    	mov    WORD PTR [rsi+r8*1-0x2],dx
 2d5:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 2d9:	e9 1c ff ff ff       	jmp    1fa <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1fa>
 2de:	66 90                	xchg   ax,ax
 2e0:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
 2e4:	4c 8d 42 01          	lea    r8,[rdx+0x1]
 2e8:	41 83 f8 08          	cmp    r8d,0x8
 2ec:	73 42                	jae    330 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x330>
 2ee:	41 f6 c0 04          	test   r8b,0x4
 2f2:	0f 85 fd 00 00 00    	jne    3f5 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x3f5>
 2f8:	45 85 c0             	test   r8d,r8d
 2fb:	0f 84 bc fe ff ff    	je     1bd <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1bd>
 301:	0f b6 51 50          	movzx  edx,BYTE PTR [rcx+0x50]
 305:	88 57 50             	mov    BYTE PTR [rdi+0x50],dl
 308:	41 f6 c0 02          	test   r8b,0x2
 30c:	0f 84 a7 fe ff ff    	je     1b9 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1b9>
 312:	45 89 c0             	mov    r8d,r8d
 315:	42 0f b7 54 00 fe    	movzx  edx,WORD PTR [rax+r8*1-0x2]
 31b:	66 42 89 54 06 fe    	mov    WORD PTR [rsi+r8*1-0x2],dx
 321:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
 325:	e9 93 fe ff ff       	jmp    1bd <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1bd>
 32a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 330:	48 8b 51 50          	mov    rdx,QWORD PTR [rcx+0x50]
 334:	49 89 c3             	mov    r11,rax
 337:	48 89 57 50          	mov    QWORD PTR [rdi+0x50],rdx
 33b:	44 89 c2             	mov    edx,r8d
 33e:	4c 8b 4c 10 f8       	mov    r9,QWORD PTR [rax+rdx*1-0x8]
 343:	4c 89 4c 16 f8       	mov    QWORD PTR [rsi+rdx*1-0x8],r9
 348:	4c 8d 4f 58          	lea    r9,[rdi+0x58]
 34c:	49 83 e1 f8          	and    r9,0xfffffffffffffff8
 350:	4c 29 ce             	sub    rsi,r9
 353:	41 01 f0             	add    r8d,esi
 356:	49 29 f3             	sub    r11,rsi
 359:	41 83 e0 f8          	and    r8d,0xfffffff8
 35d:	41 83 f8 08          	cmp    r8d,0x8
 361:	0f 82 52 fe ff ff    	jb     1b9 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1b9>
 367:	41 83 e0 f8          	and    r8d,0xfffffff8
 36b:	31 d2                	xor    edx,edx
 36d:	89 d6                	mov    esi,edx
 36f:	83 c2 08             	add    edx,0x8
 372:	4d 8b 14 33          	mov    r10,QWORD PTR [r11+rsi*1]
 376:	4d 89 14 31          	mov    QWORD PTR [r9+rsi*1],r10
 37a:	44 39 c2             	cmp    edx,r8d
 37d:	72 ee                	jb     36d <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x36d>
 37f:	e9 35 fe ff ff       	jmp    1b9 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1b9>
 384:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 38b:	00 00 00 00 
 38f:	90                   	nop
 390:	48 8b 51 70          	mov    rdx,QWORD PTR [rcx+0x70]
 394:	49 89 c3             	mov    r11,rax
 397:	48 89 57 70          	mov    QWORD PTR [rdi+0x70],rdx
 39b:	44 89 c2             	mov    edx,r8d
 39e:	4c 8b 4c 10 f8       	mov    r9,QWORD PTR [rax+rdx*1-0x8]
 3a3:	4c 89 4c 16 f8       	mov    QWORD PTR [rsi+rdx*1-0x8],r9
 3a8:	4c 8d 4f 78          	lea    r9,[rdi+0x78]
 3ac:	49 83 e1 f8          	and    r9,0xfffffffffffffff8
 3b0:	4c 29 ce             	sub    rsi,r9
 3b3:	41 01 f0             	add    r8d,esi
 3b6:	49 29 f3             	sub    r11,rsi
 3b9:	41 83 e0 f8          	and    r8d,0xfffffff8
 3bd:	41 83 f8 08          	cmp    r8d,0x8
 3c1:	0f 82 2f fe ff ff    	jb     1f6 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1f6>
 3c7:	41 83 e0 f8          	and    r8d,0xfffffff8
 3cb:	31 d2                	xor    edx,edx
 3cd:	89 d6                	mov    esi,edx
 3cf:	83 c2 08             	add    edx,0x8
 3d2:	4d 8b 14 33          	mov    r10,QWORD PTR [r11+rsi*1]
 3d6:	4d 89 14 31          	mov    QWORD PTR [r9+rsi*1],r10
 3da:	44 39 c2             	cmp    edx,r8d
 3dd:	72 ee                	jb     3cd <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x3cd>
 3df:	e9 12 fe ff ff       	jmp    1f6 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1f6>
 3e4:	49 83 c5 10          	add    r13,0x10
 3e8:	4c 01 e8             	add    rax,r13
 3eb:	c4 e2 a0 f5 c0       	bzhi   rax,rax,r11
 3f0:	e9 7e fc ff ff       	jmp    73 <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x73>
 3f5:	8b 51 50             	mov    edx,DWORD PTR [rcx+0x50]
 3f8:	45 89 c0             	mov    r8d,r8d
 3fb:	89 57 50             	mov    DWORD PTR [rdi+0x50],edx
 3fe:	42 8b 54 00 fc       	mov    edx,DWORD PTR [rax+r8*1-0x4]
 403:	42 89 54 06 fc       	mov    DWORD PTR [rsi+r8*1-0x4],edx
 408:	48 8b 51 48          	mov    rdx,QWORD PTR [rcx+0x48]
 40c:	e9 ac fd ff ff       	jmp    1bd <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1bd>
 411:	8b 51 70             	mov    edx,DWORD PTR [rcx+0x70]
 414:	45 89 c0             	mov    r8d,r8d
 417:	89 57 70             	mov    DWORD PTR [rdi+0x70],edx
 41a:	42 8b 54 00 fc       	mov    edx,DWORD PTR [rax+r8*1-0x4]
 41f:	42 89 54 06 fc       	mov    DWORD PTR [rsi+r8*1-0x4],edx
 424:	48 8b 51 68          	mov    rdx,QWORD PTR [rcx+0x68]
 428:	e9 cd fd ff ff       	jmp    1fa <hotpath::episode21::(anonymous namespace)::TenantPolicyValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1fa>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_118SanitizeValueStage7ProcessENS0_12OwnedSpanDtoE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	49 89 fd             	mov    r13,rdi
  14:	48 83 ec 18          	sub    rsp,0x18
  18:	44 8b 62 18          	mov    r12d,DWORD PTR [rdx+0x18]
  1c:	45 85 e4             	test   r12d,r12d
  1f:	75 1f                	jne    40 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x40>
  21:	41 c6 85 80 00 00 00 	mov    BYTE PTR [r13+0x80],0x0
  28:	00 
  29:	48 83 c4 18          	add    rsp,0x18
  2d:	4c 89 e8             	mov    rax,r13
  30:	5b                   	pop    rbx
  31:	41 5c                	pop    r12
  33:	41 5d                	pop    r13
  35:	41 5e                	pop    r14
  37:	41 5f                	pop    r15
  39:	5d                   	pop    rbp
  3a:	c3                   	ret
  3b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
  40:	4c 8b 7a 48          	mov    r15,QWORD PTR [rdx+0x48]
  44:	48 8b 4a 40          	mov    rcx,QWORD PTR [rdx+0x40]
  48:	48 89 d3             	mov    rbx,rdx
  4b:	49 83 ff 07          	cmp    r15,0x7
  4f:	76 d0                	jbe    21 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x21>
  51:	48 b8 2f 61 70 69 2f 	movabs rax,0x2f32762f6970612f
  58:	76 32 2f 
  5b:	48 39 01             	cmp    QWORD PTR [rcx],rax
  5e:	75 c1                	jne    21 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x21>
  60:	49 89 f6             	mov    r14,rsi
  63:	4c 89 fa             	mov    rdx,r15
  66:	be 3f 00 00 00       	mov    esi,0x3f
  6b:	48 89 4d c8          	mov    QWORD PTR [rbp-0x38],rcx
  6f:	48 89 cf             	mov    rdi,rcx
  72:	e8 00 00 00 00       	call   77 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x77>
  77:	48 85 c0             	test   rax,rax
  7a:	74 30                	je     ac <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xac>
  7c:	48 8b 4d c8          	mov    rcx,QWORD PTR [rbp-0x38]
  80:	48 29 c8             	sub    rax,rcx
  83:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
  87:	74 23                	je     ac <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xac>
  89:	49 39 c7             	cmp    r15,rax
  8c:	49 0f 46 c7          	cmovbe rax,r15
  90:	4c 39 f8             	cmp    rax,r15
  93:	73 0c                	jae    a1 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xa1>
  95:	48 89 43 48          	mov    QWORD PTR [rbx+0x48],rax
  99:	c6 04 01 00          	mov    BYTE PTR [rcx+rax*1],0x0
  9d:	44 8b 63 18          	mov    r12d,DWORD PTR [rbx+0x18]
  a1:	8b 43 28             	mov    eax,DWORD PTR [rbx+0x28]
  a4:	83 c8 08             	or     eax,0x8
  a7:	89 43 28             	mov    DWORD PTR [rbx+0x28],eax
  aa:	eb 03                	jmp    af <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0xaf>
  ac:	8b 43 28             	mov    eax,DWORD PTR [rbx+0x28]
  af:	49 8b 56 08          	mov    rdx,QWORD PTR [r14+0x8]
  b3:	c5 f9 6e 4b 1c       	vmovd  xmm1,DWORD PTR [rbx+0x1c]
  b8:	48 8b 4b 10          	mov    rcx,QWORD PTR [rbx+0x10]
  bc:	c5 f9 6e 53 20       	vmovd  xmm2,DWORD PTR [rbx+0x20]
  c1:	c5 fa 6f 23          	vmovdqu xmm4,XMMWORD PTR [rbx]
  c5:	c4 c1 79 6e dc       	vmovd  xmm3,r12d
  ca:	c5 f9 6e 42 0c       	vmovd  xmm0,DWORD PTR [rdx+0xc]
  cf:	c4 e2 79 3b c1       	vpminud xmm0,xmm0,xmm1
  d4:	c4 e3 69 22 4b 24 01 	vpinsrd xmm1,xmm2,DWORD PTR [rbx+0x24],0x1
  db:	c5 f9 7e 43 1c       	vmovd  DWORD PTR [rbx+0x1c],xmm0
  e0:	41 89 45 28          	mov    DWORD PTR [r13+0x28],eax
  e4:	48 8b 43 30          	mov    rax,QWORD PTR [rbx+0x30]
  e8:	c5 f9 7e c2          	vmovd  edx,xmm0
  ec:	49 89 4d 10          	mov    QWORD PTR [r13+0x10],rcx
  f0:	49 8d 4d 50          	lea    rcx,[r13+0x50]
  f4:	c4 e3 61 22 c2 01    	vpinsrd xmm0,xmm3,edx,0x1
  fa:	c4 c1 7a 7f 65 00    	vmovdqu XMMWORD PTR [r13+0x0],xmm4
 100:	49 89 45 30          	mov    QWORD PTR [r13+0x30],rax
 104:	8b 43 38             	mov    eax,DWORD PTR [rbx+0x38]
 107:	c5 f9 6c c1          	vpunpcklqdq xmm0,xmm0,xmm1
 10b:	c4 c1 7a 7f 45 18    	vmovdqu XMMWORD PTR [r13+0x18],xmm0
 111:	41 89 45 38          	mov    DWORD PTR [r13+0x38],eax
 115:	0f b6 43 3c          	movzx  eax,BYTE PTR [rbx+0x3c]
 119:	49 89 4d 40          	mov    QWORD PTR [r13+0x40],rcx
 11d:	41 88 45 3c          	mov    BYTE PTR [r13+0x3c],al
 121:	48 8b 53 40          	mov    rdx,QWORD PTR [rbx+0x40]
 125:	48 8d 43 50          	lea    rax,[rbx+0x50]
 129:	48 39 c2             	cmp    rdx,rax
 12c:	0f 84 ae 00 00 00    	je     1e0 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1e0>
 132:	49 89 55 40          	mov    QWORD PTR [r13+0x40],rdx
 136:	48 8b 53 50          	mov    rdx,QWORD PTR [rbx+0x50]
 13a:	49 89 55 50          	mov    QWORD PTR [r13+0x50],rdx
 13e:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 142:	49 8d 4d 70          	lea    rcx,[r13+0x70]
 146:	49 89 55 48          	mov    QWORD PTR [r13+0x48],rdx
 14a:	48 89 43 40          	mov    QWORD PTR [rbx+0x40],rax
 14e:	48 c7 43 48 00 00 00 	mov    QWORD PTR [rbx+0x48],0x0
 155:	00 
 156:	c6 43 50 00          	mov    BYTE PTR [rbx+0x50],0x0
 15a:	49 89 4d 60          	mov    QWORD PTR [r13+0x60],rcx
 15e:	48 8b 53 60          	mov    rdx,QWORD PTR [rbx+0x60]
 162:	48 8d 43 70          	lea    rax,[rbx+0x70]
 166:	48 39 c2             	cmp    rdx,rax
 169:	74 35                	je     1a0 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1a0>
 16b:	49 89 55 60          	mov    QWORD PTR [r13+0x60],rdx
 16f:	48 8b 53 70          	mov    rdx,QWORD PTR [rbx+0x70]
 173:	49 89 55 70          	mov    QWORD PTR [r13+0x70],rdx
 177:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 17b:	49 89 55 68          	mov    QWORD PTR [r13+0x68],rdx
 17f:	48 89 43 60          	mov    QWORD PTR [rbx+0x60],rax
 183:	48 c7 43 68 00 00 00 	mov    QWORD PTR [rbx+0x68],0x0
 18a:	00 
 18b:	c6 43 70 00          	mov    BYTE PTR [rbx+0x70],0x0
 18f:	41 c6 85 80 00 00 00 	mov    BYTE PTR [r13+0x80],0x1
 196:	01 
 197:	e9 8d fe ff ff       	jmp    29 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x29>
 19c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 1a0:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 1a4:	48 8d 72 01          	lea    rsi,[rdx+0x1]
 1a8:	83 fe 08             	cmp    esi,0x8
 1ab:	0f 83 7f 00 00 00    	jae    230 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x230>
 1b1:	40 f6 c6 04          	test   sil,0x4
 1b5:	0f 85 13 01 00 00    	jne    2ce <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x2ce>
 1bb:	85 f6                	test   esi,esi
 1bd:	74 bc                	je     17b <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x17b>
 1bf:	0f b6 53 70          	movzx  edx,BYTE PTR [rbx+0x70]
 1c3:	41 88 55 70          	mov    BYTE PTR [r13+0x70],dl
 1c7:	40 f6 c6 02          	test   sil,0x2
 1cb:	74 aa                	je     177 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x177>
 1cd:	89 f6                	mov    esi,esi
 1cf:	0f b7 54 30 fe       	movzx  edx,WORD PTR [rax+rsi*1-0x2]
 1d4:	66 89 54 31 fe       	mov    WORD PTR [rcx+rsi*1-0x2],dx
 1d9:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 1dd:	eb 9c                	jmp    17b <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x17b>
 1df:	90                   	nop
 1e0:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 1e4:	48 8d 72 01          	lea    rsi,[rdx+0x1]
 1e8:	83 fe 08             	cmp    esi,0x8
 1eb:	0f 83 8f 00 00 00    	jae    280 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x280>
 1f1:	40 f6 c6 04          	test   sil,0x4
 1f5:	0f 85 ed 00 00 00    	jne    2e8 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x2e8>
 1fb:	85 f6                	test   esi,esi
 1fd:	0f 84 3f ff ff ff    	je     142 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x142>
 203:	0f b6 53 50          	movzx  edx,BYTE PTR [rbx+0x50]
 207:	41 88 55 50          	mov    BYTE PTR [r13+0x50],dl
 20b:	40 f6 c6 02          	test   sil,0x2
 20f:	0f 84 29 ff ff ff    	je     13e <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x13e>
 215:	89 f6                	mov    esi,esi
 217:	0f b7 54 30 fe       	movzx  edx,WORD PTR [rax+rsi*1-0x2]
 21c:	66 89 54 31 fe       	mov    WORD PTR [rcx+rsi*1-0x2],dx
 221:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 225:	e9 18 ff ff ff       	jmp    142 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x142>
 22a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 230:	48 8b 53 70          	mov    rdx,QWORD PTR [rbx+0x70]
 234:	49 89 c1             	mov    r9,rax
 237:	49 89 55 70          	mov    QWORD PTR [r13+0x70],rdx
 23b:	89 f2                	mov    edx,esi
 23d:	48 8b 7c 10 f8       	mov    rdi,QWORD PTR [rax+rdx*1-0x8]
 242:	48 89 7c 11 f8       	mov    QWORD PTR [rcx+rdx*1-0x8],rdi
 247:	49 8d 7d 78          	lea    rdi,[r13+0x78]
 24b:	48 83 e7 f8          	and    rdi,0xfffffffffffffff8
 24f:	48 29 f9             	sub    rcx,rdi
 252:	01 ce                	add    esi,ecx
 254:	49 29 c9             	sub    r9,rcx
 257:	83 e6 f8             	and    esi,0xfffffff8
 25a:	83 fe 08             	cmp    esi,0x8
 25d:	0f 82 14 ff ff ff    	jb     177 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x177>
 263:	83 e6 f8             	and    esi,0xfffffff8
 266:	31 d2                	xor    edx,edx
 268:	89 d1                	mov    ecx,edx
 26a:	83 c2 08             	add    edx,0x8
 26d:	4d 8b 04 09          	mov    r8,QWORD PTR [r9+rcx*1]
 271:	4c 89 04 0f          	mov    QWORD PTR [rdi+rcx*1],r8
 275:	39 f2                	cmp    edx,esi
 277:	72 ef                	jb     268 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x268>
 279:	e9 f9 fe ff ff       	jmp    177 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x177>
 27e:	66 90                	xchg   ax,ax
 280:	48 8b 53 50          	mov    rdx,QWORD PTR [rbx+0x50]
 284:	49 89 c1             	mov    r9,rax
 287:	49 89 55 50          	mov    QWORD PTR [r13+0x50],rdx
 28b:	89 f2                	mov    edx,esi
 28d:	48 8b 7c 10 f8       	mov    rdi,QWORD PTR [rax+rdx*1-0x8]
 292:	48 89 7c 11 f8       	mov    QWORD PTR [rcx+rdx*1-0x8],rdi
 297:	49 8d 7d 58          	lea    rdi,[r13+0x58]
 29b:	48 83 e7 f8          	and    rdi,0xfffffffffffffff8
 29f:	48 29 f9             	sub    rcx,rdi
 2a2:	01 ce                	add    esi,ecx
 2a4:	49 29 c9             	sub    r9,rcx
 2a7:	83 e6 f8             	and    esi,0xfffffff8
 2aa:	83 fe 08             	cmp    esi,0x8
 2ad:	0f 82 8b fe ff ff    	jb     13e <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x13e>
 2b3:	83 e6 f8             	and    esi,0xfffffff8
 2b6:	31 d2                	xor    edx,edx
 2b8:	89 d1                	mov    ecx,edx
 2ba:	83 c2 08             	add    edx,0x8
 2bd:	4d 8b 04 09          	mov    r8,QWORD PTR [r9+rcx*1]
 2c1:	4c 89 04 0f          	mov    QWORD PTR [rdi+rcx*1],r8
 2c5:	39 f2                	cmp    edx,esi
 2c7:	72 ef                	jb     2b8 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x2b8>
 2c9:	e9 70 fe ff ff       	jmp    13e <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x13e>
 2ce:	8b 53 70             	mov    edx,DWORD PTR [rbx+0x70]
 2d1:	89 f6                	mov    esi,esi
 2d3:	41 89 55 70          	mov    DWORD PTR [r13+0x70],edx
 2d7:	8b 54 30 fc          	mov    edx,DWORD PTR [rax+rsi*1-0x4]
 2db:	89 54 31 fc          	mov    DWORD PTR [rcx+rsi*1-0x4],edx
 2df:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 2e3:	e9 93 fe ff ff       	jmp    17b <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x17b>
 2e8:	8b 53 50             	mov    edx,DWORD PTR [rbx+0x50]
 2eb:	89 f6                	mov    esi,esi
 2ed:	41 89 55 50          	mov    DWORD PTR [r13+0x50],edx
 2f1:	8b 54 30 fc          	mov    edx,DWORD PTR [rax+rsi*1-0x4]
 2f5:	89 54 31 fc          	mov    DWORD PTR [rcx+rsi*1-0x4],edx
 2f9:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 2fd:	e9 40 fe ff ff       	jmp    142 <hotpath::episode21::(anonymous namespace)::SanitizeValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x142>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_118SanitizeBatchStage12ProcessBatchERNS0_9SpanBatchE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	49 89 f4             	mov    r12,rsi
  14:	48 83 ec 48          	sub    rsp,0x48
  18:	4c 8b 36             	mov    r14,QWORD PTR [rsi]
  1b:	4c 8b 86 18 cc 00 00 	mov    r8,QWORD PTR [rsi+0xcc18]
  22:	4d 85 f6             	test   r14,r14
  25:	0f 84 25 01 00 00    	je     150 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x150>
  2b:	4d 85 c0             	test   r8,r8
  2e:	0f 84 fc 01 00 00    	je     230 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x230>
  34:	31 db                	xor    ebx,ebx
  36:	31 c9                	xor    ecx,ecx
  38:	49 b9 2f 61 70 69 2f 	movabs r9,0x2f32762f6970612f
  3f:	76 32 2f 
  42:	eb 18                	jmp    5c <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x5c>
  44:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
  4b:	00 00 00 00 
  4f:	90                   	nop
  50:	48 ff c3             	inc    rbx
  53:	49 39 d8             	cmp    r8,rbx
  56:	0f 84 ce 00 00 00    	je     12a <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x12a>
  5c:	45 0f b7 6c 5c 18    	movzx  r13d,WORD PTR [r12+rbx*2+0x18]
  62:	43 8b 94 ae 00 60 00 	mov    edx,DWORD PTR [r14+r13*4+0x6000]
  69:	00 
  6a:	4d 89 ef             	mov    r15,r13
  6d:	4b 8d 04 ae          	lea    rax,[r14+r13*4]
  71:	85 d2                	test   edx,edx
  73:	74 db                	je     50 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x50>
  75:	8b b0 00 90 00 00    	mov    esi,DWORD PTR [rax+0x9000]
  7b:	8b 90 04 90 00 00    	mov    edx,DWORD PTR [rax+0x9004]
  81:	49 8b 86 08 a0 00 00 	mov    rax,QWORD PTR [r14+0xa008]
  88:	29 f2                	sub    edx,esi
  8a:	48 83 fa 07          	cmp    rdx,0x7
  8e:	76 c0                	jbe    50 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x50>
  90:	48 8d 3c 30          	lea    rdi,[rax+rsi*1]
  94:	4c 39 0f             	cmp    QWORD PTR [rdi],r9
  97:	75 b7                	jne    50 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x50>
  99:	be 3f 00 00 00       	mov    esi,0x3f
  9e:	4c 89 45 90          	mov    QWORD PTR [rbp-0x70],r8
  a2:	48 89 4d 98          	mov    QWORD PTR [rbp-0x68],rcx
  a6:	48 89 55 a0          	mov    QWORD PTR [rbp-0x60],rdx
  aa:	48 89 7d a8          	mov    QWORD PTR [rbp-0x58],rdi
  ae:	e8 00 00 00 00       	call   b3 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xb3>
  b3:	48 8b 7d a8          	mov    rdi,QWORD PTR [rbp-0x58]
  b7:	48 8b 55 a0          	mov    rdx,QWORD PTR [rbp-0x60]
  bb:	48 85 c0             	test   rax,rax
  be:	48 8b 4d 98          	mov    rcx,QWORD PTR [rbp-0x68]
  c2:	4c 8b 45 90          	mov    r8,QWORD PTR [rbp-0x70]
  c6:	49 b9 2f 61 70 69 2f 	movabs r9,0x2f32762f6970612f
  cd:	76 32 2f 
  d0:	0f 84 61 01 00 00    	je     237 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x237>
  d6:	48 29 f8             	sub    rax,rdi
  d9:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
  dd:	0f 84 54 01 00 00    	je     237 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x237>
  e3:	48 39 c2             	cmp    rdx,rax
  e6:	48 89 7d b8          	mov    QWORD PTR [rbp-0x48],rdi
  ea:	48 0f 46 c2          	cmovbe rax,rdx
  ee:	ba 08 00 00 00       	mov    edx,0x8
  f3:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
  f7:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
  fc:	4c 89 e8             	mov    rax,r13
  ff:	48 ff c3             	inc    rbx
 102:	66 45 89 7c 4c 18    	mov    WORD PTR [r12+rcx*2+0x18],r15w
 108:	48 c1 e0 04          	shl    rax,0x4
 10c:	48 ff c1             	inc    rcx
 10f:	c4 c1 7a 7f 84 04 18 	vmovdqu XMMWORD PTR [r12+rax*1+0x818],xmm0
 116:	08 00 00 
 119:	43 89 94 ac 18 48 00 	mov    DWORD PTR [r12+r13*4+0x4818],edx
 120:	00 
 121:	49 39 d8             	cmp    r8,rbx
 124:	0f 85 32 ff ff ff    	jne    5c <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x5c>
 12a:	49 89 8c 24 18 cc 00 	mov    QWORD PTR [r12+0xcc18],rcx
 131:	00 
 132:	48 83 c4 48          	add    rsp,0x48
 136:	5b                   	pop    rbx
 137:	41 5c                	pop    r12
 139:	41 5d                	pop    r13
 13b:	41 5e                	pop    r14
 13d:	41 5f                	pop    r15
 13f:	5d                   	pop    rbp
 140:	c3                   	ret
 141:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 148:	00 00 00 00 
 14c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 150:	4c 8b 7e 08          	mov    r15,QWORD PTR [rsi+0x8]
 154:	4d 85 c0             	test   r8,r8
 157:	0f 84 d3 00 00 00    	je     230 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x230>
 15d:	31 db                	xor    ebx,ebx
 15f:	31 c9                	xor    ecx,ecx
 161:	49 b9 2f 61 70 69 2f 	movabs r9,0x2f32762f6970612f
 168:	76 32 2f 
 16b:	eb 0b                	jmp    178 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x178>
 16d:	0f 1f 00             	nop    DWORD PTR [rax]
 170:	48 ff c3             	inc    rbx
 173:	49 39 d8             	cmp    r8,rbx
 176:	74 b2                	je     12a <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x12a>
 178:	45 0f b7 6c 5c 18    	movzx  r13d,WORD PTR [r12+rbx*2+0x18]
 17e:	49 6b c5 68          	imul   rax,r13,0x68
 182:	4d 89 ee             	mov    r14,r13
 185:	49 8d 14 07          	lea    rdx,[r15+rax*1]
 189:	41 8b 44 07 18       	mov    eax,DWORD PTR [r15+rax*1+0x18]
 18e:	85 c0                	test   eax,eax
 190:	74 de                	je     170 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 192:	4c 8b 52 30          	mov    r10,QWORD PTR [rdx+0x30]
 196:	48 8b 7a 28          	mov    rdi,QWORD PTR [rdx+0x28]
 19a:	49 83 fa 07          	cmp    r10,0x7
 19e:	76 d0                	jbe    170 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 1a0:	4c 39 0f             	cmp    QWORD PTR [rdi],r9
 1a3:	75 cb                	jne    170 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 1a5:	4c 89 d2             	mov    rdx,r10
 1a8:	be 3f 00 00 00       	mov    esi,0x3f
 1ad:	4c 89 45 90          	mov    QWORD PTR [rbp-0x70],r8
 1b1:	48 89 4d 98          	mov    QWORD PTR [rbp-0x68],rcx
 1b5:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
 1b9:	48 89 7d a8          	mov    QWORD PTR [rbp-0x58],rdi
 1bd:	e8 00 00 00 00       	call   1c2 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1c2>
 1c2:	48 8b 7d a8          	mov    rdi,QWORD PTR [rbp-0x58]
 1c6:	48 85 c0             	test   rax,rax
 1c9:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
 1cd:	48 8b 4d 98          	mov    rcx,QWORD PTR [rbp-0x68]
 1d1:	49 b9 2f 61 70 69 2f 	movabs r9,0x2f32762f6970612f
 1d8:	76 32 2f 
 1db:	4c 8b 45 90          	mov    r8,QWORD PTR [rbp-0x70]
 1df:	74 65                	je     246 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x246>
 1e1:	48 29 f8             	sub    rax,rdi
 1e4:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
 1e8:	74 5c                	je     246 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x246>
 1ea:	49 39 c2             	cmp    r10,rax
 1ed:	ba 08 00 00 00       	mov    edx,0x8
 1f2:	48 89 7d b8          	mov    QWORD PTR [rbp-0x48],rdi
 1f6:	49 0f 46 c2          	cmovbe rax,r10
 1fa:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 1fe:	c5 f9 6f 4d b0       	vmovdqa xmm1,XMMWORD PTR [rbp-0x50]
 203:	4c 89 e8             	mov    rax,r13
 206:	66 45 89 74 4c 18    	mov    WORD PTR [r12+rcx*2+0x18],r14w
 20c:	48 ff c1             	inc    rcx
 20f:	48 c1 e0 04          	shl    rax,0x4
 213:	c4 c1 7a 7f 8c 04 18 	vmovdqu XMMWORD PTR [r12+rax*1+0x818],xmm1
 21a:	08 00 00 
 21d:	43 89 94 ac 18 48 00 	mov    DWORD PTR [r12+r13*4+0x4818],edx
 224:	00 
 225:	e9 46 ff ff ff       	jmp    170 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 22a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 230:	31 c9                	xor    ecx,ecx
 232:	e9 f3 fe ff ff       	jmp    12a <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x12a>
 237:	48 89 55 b0          	mov    QWORD PTR [rbp-0x50],rdx
 23b:	48 89 7d b8          	mov    QWORD PTR [rbp-0x48],rdi
 23f:	31 d2                	xor    edx,edx
 241:	e9 b1 fe ff ff       	jmp    f7 <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xf7>
 246:	31 d2                	xor    edx,edx
 248:	4c 89 55 b0          	mov    QWORD PTR [rbp-0x50],r10
 24c:	48 89 7d b8          	mov    QWORD PTR [rbp-0x48],rdi
 250:	eb ac                	jmp    1fe <hotpath::episode21::(anonymous namespace)::SanitizeBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1fe>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_117SanitizeViewStage7ProcessERNS0_16BorrowedSpanViewE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	8b 46 18             	mov    eax,DWORD PTR [rsi+0x18]
   7:	85 c0                	test   eax,eax
   9:	75 05                	jne    10 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x10>
   b:	31 c0                	xor    eax,eax
   d:	c3                   	ret
   e:	66 90                	xchg   ax,ax
  10:	55                   	push   rbp
  11:	48 89 e5             	mov    rbp,rsp
  14:	41 56                	push   r14
  16:	41 55                	push   r13
  18:	41 54                	push   r12
  1a:	53                   	push   rbx
  1b:	48 89 f3             	mov    rbx,rsi
  1e:	48 83 ec 20          	sub    rsp,0x20
  22:	4c 8b 6e 40          	mov    r13,QWORD PTR [rsi+0x40]
  26:	4c 8b 76 48          	mov    r14,QWORD PTR [rsi+0x48]
  2a:	49 83 fd 07          	cmp    r13,0x7
  2e:	77 10                	ja     40 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x40>
  30:	48 83 c4 20          	add    rsp,0x20
  34:	31 c0                	xor    eax,eax
  36:	5b                   	pop    rbx
  37:	41 5c                	pop    r12
  39:	41 5d                	pop    r13
  3b:	41 5e                	pop    r14
  3d:	5d                   	pop    rbp
  3e:	c3                   	ret
  3f:	90                   	nop
  40:	48 b8 2f 61 70 69 2f 	movabs rax,0x2f32762f6970612f
  47:	76 32 2f 
  4a:	49 39 06             	cmp    QWORD PTR [r14],rax
  4d:	75 e1                	jne    30 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x30>
  4f:	49 89 fc             	mov    r12,rdi
  52:	4c 89 ea             	mov    rdx,r13
  55:	be 3f 00 00 00       	mov    esi,0x3f
  5a:	4c 89 f7             	mov    rdi,r14
  5d:	e8 00 00 00 00       	call   62 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x62>
  62:	48 85 c0             	test   rax,rax
  65:	74 51                	je     b8 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xb8>
  67:	4c 29 f0             	sub    rax,r14
  6a:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
  6e:	74 48                	je     b8 <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xb8>
  70:	4c 39 e8             	cmp    rax,r13
  73:	4c 89 75 c8          	mov    QWORD PTR [rbp-0x38],r14
  77:	49 0f 47 c5          	cmova  rax,r13
  7b:	83 4b 28 08          	or     DWORD PTR [rbx+0x28],0x8
  7f:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
  83:	c5 f9 6f 55 c0       	vmovdqa xmm2,XMMWORD PTR [rbp-0x40]
  88:	c5 fa 7f 53 40       	vmovdqu XMMWORD PTR [rbx+0x40],xmm2
  8d:	49 8b 44 24 08       	mov    rax,QWORD PTR [r12+0x8]
  92:	c5 f9 6e 43 1c       	vmovd  xmm0,DWORD PTR [rbx+0x1c]
  97:	c5 f9 6e 48 0c       	vmovd  xmm1,DWORD PTR [rax+0xc]
  9c:	b8 01 00 00 00       	mov    eax,0x1
  a1:	c4 e2 79 3b c1       	vpminud xmm0,xmm0,xmm1
  a6:	c5 f9 7e 43 1c       	vmovd  DWORD PTR [rbx+0x1c],xmm0
  ab:	48 83 c4 20          	add    rsp,0x20
  af:	5b                   	pop    rbx
  b0:	41 5c                	pop    r12
  b2:	41 5d                	pop    r13
  b4:	41 5e                	pop    r14
  b6:	5d                   	pop    rbp
  b7:	c3                   	ret
  b8:	4c 89 6d c0          	mov    QWORD PTR [rbp-0x40],r13
  bc:	4c 89 75 c8          	mov    QWORD PTR [rbp-0x38],r14
  c0:	c5 f9 6f 5d c0       	vmovdqa xmm3,XMMWORD PTR [rbp-0x40]
  c5:	c5 fa 7f 5b 40       	vmovdqu XMMWORD PTR [rbx+0x40],xmm3
  ca:	eb c1                	jmp    8d <hotpath::episode21::(anonymous namespace)::SanitizeViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x8d>

Disassembly of section .text._ZZN7hotpath9episode2112_GLOBAL__N_117ParseWireSpanLineESt17basic_string_viewIcSt11char_traitsIcEERKNS0_23TelemetryPolicyDefaultsEENKUlS5_E_clES5_:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	55                   	push   rbp
   1:	48 89 e5             	mov    rbp,rsp
   4:	41 57                	push   r15
   6:	41 56                	push   r14
   8:	41 55                	push   r13
   a:	41 54                	push   r12
   c:	53                   	push   rbx
   d:	49 89 d6             	mov    r14,rdx
  10:	49 89 fd             	mov    r13,rdi
  13:	48 83 ec 28          	sub    rsp,0x28
  17:	48 8b 06             	mov    rax,QWORD PTR [rsi]
  1a:	48 8b 5e 08          	mov    rbx,QWORD PTR [rsi+0x8]
  1e:	48 89 4d c0          	mov    QWORD PTR [rbp-0x40],rcx
  22:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
  25:	48 8b 10             	mov    rdx,QWORD PTR [rax]
  28:	4c 8b 60 08          	mov    r12,QWORD PTR [rax+0x8]
  2c:	49 39 d7             	cmp    r15,rdx
  2f:	73 46                	jae    77 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0x77>
  31:	4c 29 fa             	sub    rdx,r15
  34:	4b 8d 3c 3c          	lea    rdi,[r12+r15*1]
  38:	be 7c 00 00 00       	mov    esi,0x7c
  3d:	48 89 7d b8          	mov    QWORD PTR [rbp-0x48],rdi
  41:	48 89 55 c8          	mov    QWORD PTR [rbp-0x38],rdx
  45:	e8 00 00 00 00       	call   4a <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0x4a>
  4a:	48 85 c0             	test   rax,rax
  4d:	74 28                	je     77 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0x77>
  4f:	4c 29 e0             	sub    rax,r12
  52:	48 8b 55 c8          	mov    rdx,QWORD PTR [rbp-0x38]
  56:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
  5a:	74 1b                	je     77 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0x77>
  5c:	48 89 c6             	mov    rsi,rax
  5f:	4c 29 fe             	sub    rsi,r15
  62:	48 39 d6             	cmp    rsi,rdx
  65:	48 0f 46 d6          	cmovbe rdx,rsi
  69:	48 ff c0             	inc    rax
  6c:	49 89 d7             	mov    r15,rdx
  6f:	48 89 03             	mov    QWORD PTR [rbx],rax
  72:	49 39 d6             	cmp    r14,rdx
  75:	72 19                	jb     90 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0x90>
  77:	41 c6 45 10 00       	mov    BYTE PTR [r13+0x10],0x0
  7c:	48 83 c4 28          	add    rsp,0x28
  80:	4c 89 e8             	mov    rax,r13
  83:	5b                   	pop    rbx
  84:	41 5c                	pop    r12
  86:	41 5d                	pop    r13
  88:	41 5e                	pop    r14
  8a:	41 5f                	pop    r15
  8c:	5d                   	pop    rbp
  8d:	c3                   	ret
  8e:	66 90                	xchg   ax,ax
  90:	4d 85 f6             	test   r14,r14
  93:	74 14                	je     a9 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0xa9>
  95:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
  99:	48 8b 7d b8          	mov    rdi,QWORD PTR [rbp-0x48]
  9d:	4c 89 f2             	mov    rdx,r14
  a0:	e8 00 00 00 00       	call   a5 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0xa5>
  a5:	85 c0                	test   eax,eax
  a7:	75 ce                	jne    77 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0x77>
  a9:	4c 8b 65 b8          	mov    r12,QWORD PTR [rbp-0x48]
  ad:	4c 89 fe             	mov    rsi,r15
  b0:	41 c6 45 10 01       	mov    BYTE PTR [r13+0x10],0x1
  b5:	4c 29 f6             	sub    rsi,r14
  b8:	49 89 75 00          	mov    QWORD PTR [r13+0x0],rsi
  bc:	4d 01 f4             	add    r12,r14
  bf:	4d 89 65 08          	mov    QWORD PTR [r13+0x8],r12
  c3:	eb b7                	jmp    7c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)::{lambda(std::basic_string_view<char, std::char_traits<char> >)#1}::operator()(std::basic_string_view<char, std::char_traits<char> >) const+0x7c>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_122TenantPolicyBatchStage12ProcessBatchERNS0_9SpanBatchE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 f1             	mov    rcx,rsi
   8:	48 89 e5             	mov    rbp,rsp
   b:	41 57                	push   r15
   d:	41 56                	push   r14
   f:	41 55                	push   r13
  11:	41 54                	push   r12
  13:	53                   	push   rbx
  14:	48 8b 86 18 cc 00 00 	mov    rax,QWORD PTR [rsi+0xcc18]
  1b:	48 8b 1e             	mov    rbx,QWORD PTR [rsi]
  1e:	48 89 45 b8          	mov    QWORD PTR [rbp-0x48],rax
  22:	48 85 db             	test   rbx,rbx
  25:	0f 84 35 02 00 00    	je     260 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x260>
  2b:	48 85 c0             	test   rax,rax
  2e:	0f 84 5c 04 00 00    	je     490 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x490>
  34:	4c 8b 6f 08          	mov    r13,QWORD PTR [rdi+0x8]
  38:	41 bc 01 00 00 00    	mov    r12d,0x1
  3e:	45 31 c0             	xor    r8d,r8d
  41:	41 0f b6 45 20       	movzx  eax,BYTE PTR [r13+0x20]
  46:	c4 c1 f9 6e d5       	vmovq  xmm2,r13
  4b:	c4 42 f9 f7 e4       	shlx   r12,r12,rax
  50:	88 45 a8             	mov    BYTE PTR [rbp-0x58],al
  53:	49 8d 74 24 0f       	lea    rsi,[r12+0xf]
  58:	44 0f b6 e0          	movzx  r12d,al
  5c:	49 8b 45 20          	mov    rax,QWORD PTR [r13+0x20]
  60:	48 89 75 a0          	mov    QWORD PTR [rbp-0x60],rsi
  64:	49 8d 75 20          	lea    rsi,[r13+0x20]
  68:	48 89 75 98          	mov    QWORD PTR [rbp-0x68],rsi
  6c:	31 f6                	xor    esi,esi
  6e:	0f b6 fc             	movzx  edi,ah
  71:	48 c1 e8 11          	shr    rax,0x11
  75:	48 89 7d 90          	mov    QWORD PTR [rbp-0x70],rdi
  79:	48 89 45 80          	mov    QWORD PTR [rbp-0x80],rax
  7d:	0f 1f 00             	nop    DWORD PTR [rax]
  80:	0f b7 7c 71 18       	movzx  edi,WORD PTR [rcx+rsi*2+0x18]
  85:	80 7d a8 01          	cmp    BYTE PTR [rbp-0x58],0x1
  89:	0f b7 94 7b 00 80 00 	movzx  edx,WORD PTR [rbx+rdi*2+0x8000]
  90:	00 
  91:	4c 8b 94 fb 00 20 00 	mov    r10,QWORD PTR [rbx+rdi*8+0x2000]
  98:	00 
  99:	48 8b 84 fb 00 40 00 	mov    rax,QWORD PTR [rbx+rdi*8+0x4000]
  a0:	00 
  a1:	49 89 f9             	mov    r9,rdi
  a4:	66 89 55 b6          	mov    WORD PTR [rbp-0x4a],dx
  a8:	0f 86 52 01 00 00    	jbe    200 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x200>
  ae:	4c 8b 75 90          	mov    r14,QWORD PTR [rbp-0x70]
  b2:	c4 e1 f9 7e d2       	vmovq  rdx,xmm2
  b7:	c4 c1 f9 7e d3       	vmovq  r11,xmm2
  bc:	4c 8b 6a 28          	mov    r13,QWORD PTR [rdx+0x28]
  c0:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
  c7:	f9 d5 79 
  ca:	4d 8b 5b 30          	mov    r11,QWORD PTR [r11+0x30]
  ce:	4d 31 d6             	xor    r14,r10
  d1:	c4 42 8b f6 fe       	mulx   r15,r14,r14
  d6:	4c 89 fa             	mov    rdx,r15
  d9:	41 0f 18 5d 00       	prefetcht2 BYTE PTR [r13+0x0]
  de:	48 c7 45 88 00 00 00 	mov    QWORD PTR [rbp-0x78],0x0
  e5:	00 
  e6:	4c 31 f2             	xor    rdx,r14
  e9:	c4 62 98 f5 f2       	bzhi   r14,rdx,r12
  ee:	48 c1 ea 39          	shr    rdx,0x39
  f2:	62 f2 7d 08 7a fa    	vpbroadcastb xmm7,edx
  f8:	48 89 ca             	mov    rdx,rcx
  fb:	4c 89 d1             	mov    rcx,r10
  fe:	c4 81 7a 6f 74 35 00 	vmovdqu xmm6,XMMWORD PTR [r13+r14*1+0x0]
 105:	4f 8d 14 76          	lea    r10,[r14+r14*2]
 109:	43 0f 18 0c d3       	prefetcht0 BYTE PTR [r11+r10*8]
 10e:	c5 c1 74 ce          	vpcmpeqb xmm1,xmm7,xmm6
 112:	c5 79 d7 d1          	vpmovmskb r10d,xmm1
 116:	45 85 d2             	test   r10d,r10d
 119:	0f 84 21 01 00 00    	je     240 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x240>
 11f:	f3 45 0f bc fa       	tzcnt  r15d,r10d
 124:	4d 01 f7             	add    r15,r14
 127:	c4 42 98 f5 ff       	bzhi   r15,r15,r12
 12c:	4f 8d 3c 7f          	lea    r15,[r15+r15*2]
 130:	4f 8d 3c fb          	lea    r15,[r11+r15*8]
 134:	49 3b 0f             	cmp    rcx,QWORD PTR [r15]
 137:	0f 85 f3 00 00 00    	jne    230 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x230>
 13d:	48 89 d1             	mov    rcx,rdx
 140:	45 31 f6             	xor    r14d,r14d
 143:	41 80 7f 08 00       	cmp    BYTE PTR [r15+0x8],0x0
 148:	74 26                	je     170 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 14a:	66 81 7d b6 8f 01    	cmp    WORD PTR [rbp-0x4a],0x18f
 150:	77 5e                	ja     1b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1b0>
 152:	45 8b 57 0c          	mov    r10d,DWORD PTR [r15+0xc]
 156:	41 83 fa 01          	cmp    r10d,0x1
 15a:	76 54                	jbe    1b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1b0>
 15c:	31 d2                	xor    edx,edx
 15e:	49 f7 f2             	div    r10
 161:	48 85 d2             	test   rdx,rdx
 164:	74 4a                	je     1b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1b0>
 166:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 16d:	00 00 00 
 170:	44 88 75 cc          	mov    BYTE PTR [rbp-0x34],r14b
 174:	45 84 f6             	test   r14b,r14b
 177:	74 5a                	je     1d3 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1d3>
 179:	48 8d 04 b9          	lea    rax,[rcx+rdi*4]
 17d:	48 ff c6             	inc    rsi
 180:	c5 79 7e cf          	vmovd  edi,xmm9
 184:	c5 79 7e 90 18 58 00 	vmovd  DWORD PTR [rax+0x5818],xmm10
 18b:	00 
 18c:	09 b8 18 48 00 00    	or     DWORD PTR [rax+0x4818],edi
 192:	49 8d 40 01          	lea    rax,[r8+0x1]
 196:	66 46 89 4c 41 18    	mov    WORD PTR [rcx+r8*2+0x18],r9w
 19c:	48 39 75 b8          	cmp    QWORD PTR [rbp-0x48],rsi
 1a0:	74 41                	je     1e3 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1e3>
 1a2:	49 89 c0             	mov    r8,rax
 1a5:	e9 d6 fe ff ff       	jmp    80 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x80>
 1aa:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 1b0:	31 c0                	xor    eax,eax
 1b2:	41 80 7f 09 01       	cmp    BYTE PTR [r15+0x9],0x1
 1b7:	41 be 01 00 00 00    	mov    r14d,0x1
 1bd:	c4 41 79 6e 57 10    	vmovd  xmm10,DWORD PTR [r15+0x10]
 1c3:	44 88 75 cc          	mov    BYTE PTR [rbp-0x34],r14b
 1c7:	0f 94 c0             	sete   al
 1ca:	c5 79 6e c8          	vmovd  xmm9,eax
 1ce:	45 84 f6             	test   r14b,r14b
 1d1:	75 a6                	jne    179 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x179>
 1d3:	48 ff c6             	inc    rsi
 1d6:	48 39 75 b8          	cmp    QWORD PTR [rbp-0x48],rsi
 1da:	0f 85 a0 fe ff ff    	jne    80 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x80>
 1e0:	4c 89 c0             	mov    rax,r8
 1e3:	48 89 81 18 cc 00 00 	mov    QWORD PTR [rcx+0xcc18],rax
 1ea:	5b                   	pop    rbx
 1eb:	41 5c                	pop    r12
 1ed:	41 5d                	pop    r13
 1ef:	41 5e                	pop    r14
 1f1:	41 5f                	pop    r15
 1f3:	5d                   	pop    rbp
 1f4:	c3                   	ret
 1f5:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1fc:	00 00 00 00 
 200:	45 31 f6             	xor    r14d,r14d
 203:	48 83 7d 80 00       	cmp    QWORD PTR [rbp-0x80],0x0
 208:	0f 84 62 ff ff ff    	je     170 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 20e:	c4 e1 f9 7e d2       	vmovq  rdx,xmm2
 213:	4c 8b 7a 30          	mov    r15,QWORD PTR [rdx+0x30]
 217:	4d 3b 17             	cmp    r10,QWORD PTR [r15]
 21a:	0f 84 20 ff ff ff    	je     140 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x140>
 220:	e9 4b ff ff ff       	jmp    170 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 225:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 22c:	00 00 00 00 
 230:	c4 c2 28 f3 ca       	blsr   r10d,r10d
 235:	0f 85 e4 fe ff ff    	jne    11f <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x11f>
 23b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 240:	c4 e2 49 08 f6       	vpsignb xmm6,xmm6,xmm6
 245:	c5 79 d7 d6          	vpmovmskb r10d,xmm6
 249:	45 85 d2             	test   r10d,r10d
 24c:	0f 84 45 02 00 00    	je     497 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x497>
 252:	48 89 d1             	mov    rcx,rdx
 255:	45 31 f6             	xor    r14d,r14d
 258:	e9 13 ff ff ff       	jmp    170 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 25d:	0f 1f 00             	nop    DWORD PTR [rax]
 260:	48 83 7d b8 00       	cmp    QWORD PTR [rbp-0x48],0x0
 265:	c5 fa 7e 7e 08       	vmovq  xmm7,QWORD PTR [rsi+0x8]
 26a:	0f 84 20 02 00 00    	je     490 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x490>
 270:	4c 8b 7f 08          	mov    r15,QWORD PTR [rdi+0x8]
 274:	b8 01 00 00 00       	mov    eax,0x1
 279:	31 f6                	xor    esi,esi
 27b:	45 31 d2             	xor    r10d,r10d
 27e:	41 0f b6 5f 20       	movzx  ebx,BYTE PTR [r15+0x20]
 283:	4d 89 fe             	mov    r14,r15
 286:	c4 e2 e1 f7 c0       	shlx   rax,rax,rbx
 28b:	48 83 c0 0f          	add    rax,0xf
 28f:	88 5d b6             	mov    BYTE PTR [rbp-0x4a],bl
 292:	48 89 45 a8          	mov    QWORD PTR [rbp-0x58],rax
 296:	49 8d 47 20          	lea    rax,[r15+0x20]
 29a:	48 89 45 a0          	mov    QWORD PTR [rbp-0x60],rax
 29e:	49 8b 47 20          	mov    rax,QWORD PTR [r15+0x20]
 2a2:	0f b6 fc             	movzx  edi,ah
 2a5:	48 c1 e8 11          	shr    rax,0x11
 2a9:	48 89 7d 98          	mov    QWORD PTR [rbp-0x68],rdi
 2ad:	48 89 45 88          	mov    QWORD PTR [rbp-0x78],rax
 2b1:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 2b8:	00 00 00 00 
 2bc:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 2c0:	0f b7 7c 71 18       	movzx  edi,WORD PTR [rcx+rsi*2+0x18]
 2c5:	c4 e1 f9 7e f8       	vmovq  rax,xmm7
 2ca:	48 6b d7 68          	imul   rdx,rdi,0x68
 2ce:	49 89 f8             	mov    r8,rdi
 2d1:	48 01 c2             	add    rdx,rax
 2d4:	80 7d b6 01          	cmp    BYTE PTR [rbp-0x4a],0x1
 2d8:	c5 fa 7e 4a 10       	vmovq  xmm1,QWORD PTR [rdx+0x10]
 2dd:	4c 8b 4a 08          	mov    r9,QWORD PTR [rdx+0x8]
 2e1:	44 0f b7 5a 20       	movzx  r11d,WORD PTR [rdx+0x20]
 2e6:	0f 86 44 01 00 00    	jbe    430 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x430>
 2ec:	4c 8b 65 98          	mov    r12,QWORD PTR [rbp-0x68]
 2f0:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 2f7:	f9 d5 79 
 2fa:	4d 8b 7e 28          	mov    r15,QWORD PTR [r14+0x28]
 2fe:	49 8b 46 30          	mov    rax,QWORD PTR [r14+0x30]
 302:	4d 31 cc             	xor    r12,r9
 305:	41 0f 18 1f          	prefetcht2 BYTE PTR [r15]
 309:	48 c7 45 90 00 00 00 	mov    QWORD PTR [rbp-0x70],0x0
 310:	00 
 311:	c4 42 9b f6 ec       	mulx   r13,r12,r12
 316:	4c 89 ea             	mov    rdx,r13
 319:	4c 31 e2             	xor    rdx,r12
 31c:	c4 62 e0 f5 e2       	bzhi   r12,rdx,rbx
 321:	48 c1 ea 39          	shr    rdx,0x39
 325:	62 f2 7d 08 7a ea    	vpbroadcastb xmm5,edx
 32b:	48 89 ca             	mov    rdx,rcx
 32e:	44 89 d9             	mov    ecx,r11d
 331:	4d 89 cb             	mov    r11,r9
 334:	c4 81 7a 6f 24 27    	vmovdqu xmm4,XMMWORD PTR [r15+r12*1]
 33a:	4f 8d 0c 64          	lea    r9,[r12+r12*2]
 33e:	42 0f 18 0c c8       	prefetcht0 BYTE PTR [rax+r9*8]
 343:	c5 d1 74 c4          	vpcmpeqb xmm0,xmm5,xmm4
 347:	c5 79 d7 c8          	vpmovmskb r9d,xmm0
 34b:	45 85 c9             	test   r9d,r9d
 34e:	0f 84 1c 01 00 00    	je     470 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x470>
 354:	f3 45 0f bc e9       	tzcnt  r13d,r9d
 359:	4d 01 e5             	add    r13,r12
 35c:	c4 42 e0 f5 ed       	bzhi   r13,r13,rbx
 361:	4f 8d 6c 6d 00       	lea    r13,[r13+r13*2+0x0]
 366:	4e 8d 2c e8          	lea    r13,[rax+r13*8]
 36a:	4d 3b 5d 00          	cmp    r11,QWORD PTR [r13+0x0]
 36e:	0f 85 ec 00 00 00    	jne    460 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x460>
 374:	41 89 cb             	mov    r11d,ecx
 377:	48 89 d1             	mov    rcx,rdx
 37a:	45 31 e4             	xor    r12d,r12d
 37d:	41 80 7d 08 00       	cmp    BYTE PTR [r13+0x8],0x0
 382:	74 2c                	je     3b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3b0>
 384:	66 41 81 fb 8f 01    	cmp    r11w,0x18f
 38a:	77 64                	ja     3f0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3f0>
 38c:	45 8b 4d 0c          	mov    r9d,DWORD PTR [r13+0xc]
 390:	41 83 f9 01          	cmp    r9d,0x1
 394:	76 5a                	jbe    3f0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3f0>
 396:	c4 e1 f9 7e c8       	vmovq  rax,xmm1
 39b:	31 d2                	xor    edx,edx
 39d:	49 f7 f1             	div    r9
 3a0:	48 85 d2             	test   rdx,rdx
 3a3:	74 4b                	je     3f0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3f0>
 3a5:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 3ac:	00 00 00 00 
 3b0:	44 88 65 cc          	mov    BYTE PTR [rbp-0x34],r12b
 3b4:	45 84 e4             	test   r12b,r12b
 3b7:	74 5a                	je     413 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x413>
 3b9:	48 8d 04 b9          	lea    rax,[rcx+rdi*4]
 3bd:	48 ff c6             	inc    rsi
 3c0:	c5 79 7e c7          	vmovd  edi,xmm8
 3c4:	c5 79 7e 98 18 58 00 	vmovd  DWORD PTR [rax+0x5818],xmm11
 3cb:	00 
 3cc:	09 b8 18 48 00 00    	or     DWORD PTR [rax+0x4818],edi
 3d2:	49 8d 42 01          	lea    rax,[r10+0x1]
 3d6:	66 46 89 44 51 18    	mov    WORD PTR [rcx+r10*2+0x18],r8w
 3dc:	48 39 75 b8          	cmp    QWORD PTR [rbp-0x48],rsi
 3e0:	0f 84 fd fd ff ff    	je     1e3 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1e3>
 3e6:	49 89 c2             	mov    r10,rax
 3e9:	e9 d2 fe ff ff       	jmp    2c0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x2c0>
 3ee:	66 90                	xchg   ax,ax
 3f0:	31 c0                	xor    eax,eax
 3f2:	41 80 7d 09 01       	cmp    BYTE PTR [r13+0x9],0x1
 3f7:	41 bc 01 00 00 00    	mov    r12d,0x1
 3fd:	c4 41 79 6e 5d 10    	vmovd  xmm11,DWORD PTR [r13+0x10]
 403:	44 88 65 cc          	mov    BYTE PTR [rbp-0x34],r12b
 407:	0f 94 c0             	sete   al
 40a:	c5 79 6e c0          	vmovd  xmm8,eax
 40e:	45 84 e4             	test   r12b,r12b
 411:	75 a6                	jne    3b9 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3b9>
 413:	48 ff c6             	inc    rsi
 416:	48 39 75 b8          	cmp    QWORD PTR [rbp-0x48],rsi
 41a:	0f 85 a0 fe ff ff    	jne    2c0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x2c0>
 420:	4c 89 d0             	mov    rax,r10
 423:	e9 bb fd ff ff       	jmp    1e3 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1e3>
 428:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 42f:	00 
 430:	45 31 e4             	xor    r12d,r12d
 433:	48 83 7d 88 00       	cmp    QWORD PTR [rbp-0x78],0x0
 438:	0f 84 72 ff ff ff    	je     3b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3b0>
 43e:	4d 8b 6e 30          	mov    r13,QWORD PTR [r14+0x30]
 442:	4d 3b 4d 00          	cmp    r9,QWORD PTR [r13+0x0]
 446:	0f 84 2e ff ff ff    	je     37a <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x37a>
 44c:	e9 5f ff ff ff       	jmp    3b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3b0>
 451:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 458:	00 00 00 00 
 45c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 460:	c4 c2 30 f3 c9       	blsr   r9d,r9d
 465:	0f 85 e9 fe ff ff    	jne    354 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x354>
 46b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 470:	c4 e2 59 08 e4       	vpsignb xmm4,xmm4,xmm4
 475:	c5 79 d7 cc          	vpmovmskb r9d,xmm4
 479:	45 85 c9             	test   r9d,r9d
 47c:	74 2f                	je     4ad <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x4ad>
 47e:	48 89 d1             	mov    rcx,rdx
 481:	45 31 e4             	xor    r12d,r12d
 484:	e9 27 ff ff ff       	jmp    3b0 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x3b0>
 489:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 490:	31 c0                	xor    eax,eax
 492:	e9 4c fd ff ff       	jmp    1e3 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1e3>
 497:	48 83 45 88 10       	add    QWORD PTR [rbp-0x78],0x10
 49c:	4c 8b 55 88          	mov    r10,QWORD PTR [rbp-0x78]
 4a0:	4d 01 d6             	add    r14,r10
 4a3:	c4 42 98 f5 f6       	bzhi   r14,r14,r12
 4a8:	e9 51 fc ff ff       	jmp    fe <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xfe>
 4ad:	48 83 45 90 10       	add    QWORD PTR [rbp-0x70],0x10
 4b2:	4c 8b 4d 90          	mov    r9,QWORD PTR [rbp-0x70]
 4b6:	4d 01 cc             	add    r12,r9
 4b9:	c4 42 e0 f5 e4       	bzhi   r12,r12,rbx
 4be:	e9 71 fe ff ff       	jmp    334 <hotpath::episode21::(anonymous namespace)::TenantPolicyBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x334>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_121TenantPolicyViewStage7ProcessERNS0_16BorrowedSpanViewE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 fa             	mov    rdx,rdi
   8:	48 89 f7             	mov    rdi,rsi
   b:	48 89 e5             	mov    rbp,rsp
   e:	41 57                	push   r15
  10:	41 56                	push   r14
  12:	41 55                	push   r13
  14:	41 54                	push   r12
  16:	53                   	push   rbx
  17:	48 8b 5e 08          	mov    rbx,QWORD PTR [rsi+0x8]
  1b:	48 8b 46 10          	mov    rax,QWORD PTR [rsi+0x10]
  1f:	44 0f b7 46 38       	movzx  r8d,WORD PTR [rsi+0x38]
  24:	48 8b 72 08          	mov    rsi,QWORD PTR [rdx+0x8]
  28:	44 0f b6 6e 20       	movzx  r13d,BYTE PTR [rsi+0x20]
  2d:	41 80 fd 01          	cmp    r13b,0x1
  31:	0f 86 e9 00 00 00    	jbe    120 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x120>
  37:	44 0f b6 56 21       	movzx  r10d,BYTE PTR [rsi+0x21]
  3c:	48 b9 f5 8c 1e de e0 	movabs rcx,0x79d5f9e0de1e8cf5
  43:	f9 d5 79 
  46:	4c 8b 4e 28          	mov    r9,QWORD PTR [rsi+0x28]
  4a:	4c 8b 66 30          	mov    r12,QWORD PTR [rsi+0x30]
  4e:	49 31 da             	xor    r10,rbx
  51:	41 0f 18 19          	prefetcht2 BYTE PTR [r9]
  55:	4c 89 d2             	mov    rdx,r10
  58:	c4 62 ab f6 d9       	mulx   r11,r10,rcx
  5d:	4c 89 d9             	mov    rcx,r11
  60:	45 0f b6 dd          	movzx  r11d,r13b
  64:	4c 31 d1             	xor    rcx,r10
  67:	c4 e2 90 f5 d1       	bzhi   rdx,rcx,r13
  6c:	48 c1 e9 39          	shr    rcx,0x39
  70:	45 31 ed             	xor    r13d,r13d
  73:	62 f2 7d 08 7a c1    	vpbroadcastb xmm0,ecx
  79:	c4 c1 7a 6f 0c 11    	vmovdqu xmm1,XMMWORD PTR [r9+rdx*1]
  7f:	48 8d 0c 52          	lea    rcx,[rdx+rdx*2]
  83:	41 0f 18 0c cc       	prefetcht0 BYTE PTR [r12+rcx*8]
  88:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
  8c:	c5 79 d7 d2          	vpmovmskb r10d,xmm2
  90:	45 85 d2             	test   r10d,r10d
  93:	0f 84 b7 00 00 00    	je     150 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x150>
  99:	f3 41 0f bc ca       	tzcnt  ecx,r10d
  9e:	48 01 d1             	add    rcx,rdx
  a1:	c4 e2 a0 f5 c9       	bzhi   rcx,rcx,r11
  a6:	48 8d 0c 49          	lea    rcx,[rcx+rcx*2]
  aa:	49 8d 34 cc          	lea    rsi,[r12+rcx*8]
  ae:	48 3b 1e             	cmp    rbx,QWORD PTR [rsi]
  b1:	0f 85 89 00 00 00    	jne    140 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x140>
  b7:	31 c9                	xor    ecx,ecx
  b9:	80 7e 08 00          	cmp    BYTE PTR [rsi+0x8],0x0
  bd:	75 21                	jne    e0 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xe0>
  bf:	84 c9                	test   cl,cl
  c1:	74 08                	je     cb <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xcb>
  c3:	44 89 77 20          	mov    DWORD PTR [rdi+0x20],r14d
  c7:	44 09 7f 28          	or     DWORD PTR [rdi+0x28],r15d
  cb:	5b                   	pop    rbx
  cc:	89 c8                	mov    eax,ecx
  ce:	41 5c                	pop    r12
  d0:	41 5d                	pop    r13
  d2:	41 5e                	pop    r14
  d4:	41 5f                	pop    r15
  d6:	5d                   	pop    rbp
  d7:	c3                   	ret
  d8:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
  df:	00 
  e0:	66 41 81 f8 8f 01    	cmp    r8w,0x18f
  e6:	77 18                	ja     100 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x100>
  e8:	8b 56 0c             	mov    edx,DWORD PTR [rsi+0xc]
  eb:	83 fa 01             	cmp    edx,0x1
  ee:	76 10                	jbe    100 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x100>
  f0:	41 89 d0             	mov    r8d,edx
  f3:	31 d2                	xor    edx,edx
  f5:	49 f7 f0             	div    r8
  f8:	48 85 d2             	test   rdx,rdx
  fb:	75 c2                	jne    bf <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xbf>
  fd:	0f 1f 00             	nop    DWORD PTR [rax]
 100:	45 31 ff             	xor    r15d,r15d
 103:	80 7e 09 01          	cmp    BYTE PTR [rsi+0x9],0x1
 107:	44 8b 76 10          	mov    r14d,DWORD PTR [rsi+0x10]
 10b:	b9 01 00 00 00       	mov    ecx,0x1
 110:	41 0f 94 c7          	sete   r15b
 114:	eb a9                	jmp    bf <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xbf>
 116:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 11d:	00 00 00 
 120:	48 8b 56 20          	mov    rdx,QWORD PTR [rsi+0x20]
 124:	31 c9                	xor    ecx,ecx
 126:	48 c1 ea 11          	shr    rdx,0x11
 12a:	74 93                	je     bf <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xbf>
 12c:	48 8b 76 30          	mov    rsi,QWORD PTR [rsi+0x30]
 130:	48 3b 1e             	cmp    rbx,QWORD PTR [rsi]
 133:	0f 84 7e ff ff ff    	je     b7 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xb7>
 139:	eb 84                	jmp    bf <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xbf>
 13b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 140:	c4 c2 28 f3 ca       	blsr   r10d,r10d
 145:	0f 85 4e ff ff ff    	jne    99 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x99>
 14b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 150:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 155:	c5 f9 d7 c9          	vpmovmskb ecx,xmm1
 159:	85 c9                	test   ecx,ecx
 15b:	74 07                	je     164 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x164>
 15d:	31 c9                	xor    ecx,ecx
 15f:	e9 5b ff ff ff       	jmp    bf <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xbf>
 164:	49 83 c5 10          	add    r13,0x10
 168:	4c 01 ea             	add    rdx,r13
 16b:	c4 e2 a0 f5 d2       	bzhi   rdx,rdx,r11
 170:	e9 04 ff ff ff       	jmp    79 <hotpath::episode21::(anonymous namespace)::TenantPolicyViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x79>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_124ProductionSpanWireParser13ParseExpectedESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	49 89 fd             	mov    r13,rdi
  14:	48 81 ec 38 01 00 00 	sub    rsp,0x138
  1b:	4c 8b 76 08          	mov    r14,QWORD PTR [rsi+0x8]
  1f:	48 89 54 24 30       	mov    QWORD PTR [rsp+0x30],rdx
  24:	48 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],rcx
  29:	48 83 fa 3f          	cmp    rdx,0x3f
  2d:	77 41                	ja     70 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x70>
  2f:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
  33:	49 c7 45 40 00 00 00 	mov    QWORD PTR [r13+0x40],0x0
  3a:	00 
  3b:	41 c6 45 40 02       	mov    BYTE PTR [r13+0x40],0x2
  40:	62 d1 7f 48 7f 45 00 	vmovdqu8 ZMMWORD PTR [r13+0x0],zmm0
  47:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
  4e:	c5 f8 77             	vzeroupper
  51:	48 81 c4 38 01 00 00 	add    rsp,0x138
  58:	4c 89 e8             	mov    rax,r13
  5b:	5b                   	pop    rbx
  5c:	41 5c                	pop    r12
  5e:	41 5d                	pop    r13
  60:	41 5e                	pop    r14
  62:	41 5f                	pop    r15
  64:	5d                   	pop    rbp
  65:	c3                   	ret
  66:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
  6d:	00 00 00 
  70:	66 81 39 30 30       	cmp    WORD PTR [rcx],0x3030
  75:	49 89 cf             	mov    r15,rcx
  78:	75 b5                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  7a:	80 79 02 2d          	cmp    BYTE PTR [rcx+0x2],0x2d
  7e:	75 af                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  80:	80 79 23 2d          	cmp    BYTE PTR [rcx+0x23],0x2d
  84:	75 a9                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  86:	80 79 34 2d          	cmp    BYTE PTR [rcx+0x34],0x2d
  8a:	75 a3                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  8c:	80 79 37 7c          	cmp    BYTE PTR [rcx+0x37],0x7c
  90:	75 9d                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  92:	0f be 51 03          	movsx  edx,BYTE PTR [rcx+0x3]
  96:	8d 4a d0             	lea    ecx,[rdx-0x30]
  99:	80 f9 09             	cmp    cl,0x9
  9c:	0f 86 cf 09 00 00    	jbe    a71 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa71>
  a2:	8d 4a 9f             	lea    ecx,[rdx-0x61]
  a5:	80 f9 05             	cmp    cl,0x5
  a8:	0f 87 bc 09 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
  ae:	83 ea 57             	sub    edx,0x57
  b1:	41 0f be 4f 04       	movsx  ecx,BYTE PTR [r15+0x4]
  b6:	48 63 d2             	movsxd rdx,edx
  b9:	8d 71 d0             	lea    esi,[rcx-0x30]
  bc:	40 80 fe 09          	cmp    sil,0x9
  c0:	0f 86 9c 09 00 00    	jbe    a62 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa62>
  c6:	8d 71 9f             	lea    esi,[rcx-0x61]
  c9:	40 80 fe 05          	cmp    sil,0x5
  cd:	0f 87 97 09 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
  d3:	83 e9 57             	sub    ecx,0x57
  d6:	48 c1 e2 04          	shl    rdx,0x4
  da:	48 63 c9             	movsxd rcx,ecx
  dd:	48 09 ca             	or     rdx,rcx
  e0:	41 0f be 4f 05       	movsx  ecx,BYTE PTR [r15+0x5]
  e5:	8d 71 d0             	lea    esi,[rcx-0x30]
  e8:	40 80 fe 09          	cmp    sil,0x9
  ec:	0f 86 68 09 00 00    	jbe    a5a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa5a>
  f2:	8d 71 9f             	lea    esi,[rcx-0x61]
  f5:	40 80 fe 05          	cmp    sil,0x5
  f9:	0f 87 6b 09 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
  ff:	83 e9 57             	sub    ecx,0x57
 102:	48 c1 e2 04          	shl    rdx,0x4
 106:	48 63 c9             	movsxd rcx,ecx
 109:	48 09 ca             	or     rdx,rcx
 10c:	41 0f be 4f 06       	movsx  ecx,BYTE PTR [r15+0x6]
 111:	8d 71 d0             	lea    esi,[rcx-0x30]
 114:	40 80 fe 09          	cmp    sil,0x9
 118:	0f 86 34 09 00 00    	jbe    a52 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa52>
 11e:	8d 71 9f             	lea    esi,[rcx-0x61]
 121:	40 80 fe 05          	cmp    sil,0x5
 125:	0f 87 3f 09 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 12b:	83 e9 57             	sub    ecx,0x57
 12e:	48 c1 e2 04          	shl    rdx,0x4
 132:	48 63 c9             	movsxd rcx,ecx
 135:	48 09 ca             	or     rdx,rcx
 138:	41 0f be 4f 07       	movsx  ecx,BYTE PTR [r15+0x7]
 13d:	8d 71 d0             	lea    esi,[rcx-0x30]
 140:	40 80 fe 09          	cmp    sil,0x9
 144:	0f 86 00 09 00 00    	jbe    a4a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa4a>
 14a:	8d 71 9f             	lea    esi,[rcx-0x61]
 14d:	40 80 fe 05          	cmp    sil,0x5
 151:	0f 87 13 09 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 157:	83 e9 57             	sub    ecx,0x57
 15a:	48 c1 e2 04          	shl    rdx,0x4
 15e:	48 63 c9             	movsxd rcx,ecx
 161:	48 09 ca             	or     rdx,rcx
 164:	41 0f be 4f 08       	movsx  ecx,BYTE PTR [r15+0x8]
 169:	8d 71 d0             	lea    esi,[rcx-0x30]
 16c:	40 80 fe 09          	cmp    sil,0x9
 170:	0f 86 0b 09 00 00    	jbe    a81 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa81>
 176:	8d 71 9f             	lea    esi,[rcx-0x61]
 179:	40 80 fe 05          	cmp    sil,0x5
 17d:	0f 87 e7 08 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 183:	83 e9 57             	sub    ecx,0x57
 186:	48 c1 e2 04          	shl    rdx,0x4
 18a:	48 63 c9             	movsxd rcx,ecx
 18d:	48 09 ca             	or     rdx,rcx
 190:	41 0f be 4f 09       	movsx  ecx,BYTE PTR [r15+0x9]
 195:	8d 71 d0             	lea    esi,[rcx-0x30]
 198:	40 80 fe 09          	cmp    sil,0x9
 19c:	0f 86 d7 08 00 00    	jbe    a79 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa79>
 1a2:	8d 71 9f             	lea    esi,[rcx-0x61]
 1a5:	40 80 fe 05          	cmp    sil,0x5
 1a9:	0f 87 bb 08 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 1af:	83 e9 57             	sub    ecx,0x57
 1b2:	48 c1 e2 04          	shl    rdx,0x4
 1b6:	48 63 c9             	movsxd rcx,ecx
 1b9:	48 09 ca             	or     rdx,rcx
 1bc:	41 0f be 4f 0a       	movsx  ecx,BYTE PTR [r15+0xa]
 1c1:	8d 71 d0             	lea    esi,[rcx-0x30]
 1c4:	40 80 fe 09          	cmp    sil,0x9
 1c8:	0f 86 13 09 00 00    	jbe    ae1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xae1>
 1ce:	8d 71 9f             	lea    esi,[rcx-0x61]
 1d1:	40 80 fe 05          	cmp    sil,0x5
 1d5:	0f 87 8f 08 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 1db:	83 e9 57             	sub    ecx,0x57
 1de:	48 c1 e2 04          	shl    rdx,0x4
 1e2:	48 63 c9             	movsxd rcx,ecx
 1e5:	48 09 ca             	or     rdx,rcx
 1e8:	41 0f be 4f 0b       	movsx  ecx,BYTE PTR [r15+0xb]
 1ed:	8d 71 d0             	lea    esi,[rcx-0x30]
 1f0:	40 80 fe 09          	cmp    sil,0x9
 1f4:	0f 86 df 08 00 00    	jbe    ad9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xad9>
 1fa:	8d 71 9f             	lea    esi,[rcx-0x61]
 1fd:	40 80 fe 05          	cmp    sil,0x5
 201:	0f 87 63 08 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 207:	83 e9 57             	sub    ecx,0x57
 20a:	48 c1 e2 04          	shl    rdx,0x4
 20e:	48 63 c9             	movsxd rcx,ecx
 211:	48 09 ca             	or     rdx,rcx
 214:	41 0f be 4f 0c       	movsx  ecx,BYTE PTR [r15+0xc]
 219:	8d 71 d0             	lea    esi,[rcx-0x30]
 21c:	40 80 fe 09          	cmp    sil,0x9
 220:	0f 86 ab 08 00 00    	jbe    ad1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xad1>
 226:	8d 71 9f             	lea    esi,[rcx-0x61]
 229:	40 80 fe 05          	cmp    sil,0x5
 22d:	0f 87 37 08 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 233:	83 e9 57             	sub    ecx,0x57
 236:	48 c1 e2 04          	shl    rdx,0x4
 23a:	48 63 c9             	movsxd rcx,ecx
 23d:	48 09 ca             	or     rdx,rcx
 240:	41 0f be 4f 0d       	movsx  ecx,BYTE PTR [r15+0xd]
 245:	8d 71 d0             	lea    esi,[rcx-0x30]
 248:	40 80 fe 09          	cmp    sil,0x9
 24c:	0f 86 77 08 00 00    	jbe    ac9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xac9>
 252:	8d 71 9f             	lea    esi,[rcx-0x61]
 255:	40 80 fe 05          	cmp    sil,0x5
 259:	0f 87 0b 08 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 25f:	83 e9 57             	sub    ecx,0x57
 262:	48 c1 e2 04          	shl    rdx,0x4
 266:	48 63 c9             	movsxd rcx,ecx
 269:	48 09 ca             	or     rdx,rcx
 26c:	41 0f be 4f 0e       	movsx  ecx,BYTE PTR [r15+0xe]
 271:	8d 71 d0             	lea    esi,[rcx-0x30]
 274:	40 80 fe 09          	cmp    sil,0x9
 278:	0f 86 43 08 00 00    	jbe    ac1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xac1>
 27e:	8d 71 9f             	lea    esi,[rcx-0x61]
 281:	40 80 fe 05          	cmp    sil,0x5
 285:	0f 87 df 07 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 28b:	83 e9 57             	sub    ecx,0x57
 28e:	48 c1 e2 04          	shl    rdx,0x4
 292:	48 63 c9             	movsxd rcx,ecx
 295:	48 09 ca             	or     rdx,rcx
 298:	41 0f be 4f 0f       	movsx  ecx,BYTE PTR [r15+0xf]
 29d:	8d 71 d0             	lea    esi,[rcx-0x30]
 2a0:	40 80 fe 09          	cmp    sil,0x9
 2a4:	0f 86 a7 08 00 00    	jbe    b51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb51>
 2aa:	8d 71 9f             	lea    esi,[rcx-0x61]
 2ad:	40 80 fe 05          	cmp    sil,0x5
 2b1:	0f 87 b3 07 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 2b7:	83 e9 57             	sub    ecx,0x57
 2ba:	48 c1 e2 04          	shl    rdx,0x4
 2be:	48 63 c9             	movsxd rcx,ecx
 2c1:	48 09 ca             	or     rdx,rcx
 2c4:	41 0f be 4f 10       	movsx  ecx,BYTE PTR [r15+0x10]
 2c9:	8d 71 d0             	lea    esi,[rcx-0x30]
 2cc:	40 80 fe 09          	cmp    sil,0x9
 2d0:	0f 86 73 08 00 00    	jbe    b49 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb49>
 2d6:	8d 71 9f             	lea    esi,[rcx-0x61]
 2d9:	40 80 fe 05          	cmp    sil,0x5
 2dd:	0f 87 87 07 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 2e3:	83 e9 57             	sub    ecx,0x57
 2e6:	48 c1 e2 04          	shl    rdx,0x4
 2ea:	48 63 c9             	movsxd rcx,ecx
 2ed:	48 09 ca             	or     rdx,rcx
 2f0:	41 0f be 4f 11       	movsx  ecx,BYTE PTR [r15+0x11]
 2f5:	8d 71 d0             	lea    esi,[rcx-0x30]
 2f8:	40 80 fe 09          	cmp    sil,0x9
 2fc:	0f 86 3f 08 00 00    	jbe    b41 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb41>
 302:	8d 71 9f             	lea    esi,[rcx-0x61]
 305:	40 80 fe 05          	cmp    sil,0x5
 309:	0f 87 5b 07 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 30f:	83 e9 57             	sub    ecx,0x57
 312:	48 c1 e2 04          	shl    rdx,0x4
 316:	48 63 c9             	movsxd rcx,ecx
 319:	48 09 ca             	or     rdx,rcx
 31c:	41 0f be 4f 12       	movsx  ecx,BYTE PTR [r15+0x12]
 321:	8d 71 d0             	lea    esi,[rcx-0x30]
 324:	40 80 fe 09          	cmp    sil,0x9
 328:	0f 86 03 08 00 00    	jbe    b31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb31>
 32e:	8d 71 9f             	lea    esi,[rcx-0x61]
 331:	40 80 fe 05          	cmp    sil,0x5
 335:	0f 87 2f 07 00 00    	ja     a6a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa6a>
 33b:	83 e9 57             	sub    ecx,0x57
 33e:	48 c1 e2 04          	shl    rdx,0x4
 342:	48 63 c9             	movsxd rcx,ecx
 345:	48 09 ca             	or     rdx,rcx
 348:	49 89 d2             	mov    r10,rdx
 34b:	ba 01 00 00 00       	mov    edx,0x1
 350:	88 54 24 48          	mov    BYTE PTR [rsp+0x48],dl
 354:	41 0f be 57 13       	movsx  edx,BYTE PTR [r15+0x13]
 359:	8d 4a d0             	lea    ecx,[rdx-0x30]
 35c:	80 f9 09             	cmp    cl,0x9
 35f:	0f 86 dd 06 00 00    	jbe    a42 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa42>
 365:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 368:	80 f9 05             	cmp    cl,0x5
 36b:	0f 87 ca 06 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 371:	83 ea 57             	sub    edx,0x57
 374:	41 0f be 4f 14       	movsx  ecx,BYTE PTR [r15+0x14]
 379:	48 63 d2             	movsxd rdx,edx
 37c:	8d 71 d0             	lea    esi,[rcx-0x30]
 37f:	40 80 fe 09          	cmp    sil,0x9
 383:	0f 86 aa 06 00 00    	jbe    a33 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa33>
 389:	8d 71 9f             	lea    esi,[rcx-0x61]
 38c:	40 80 fe 05          	cmp    sil,0x5
 390:	0f 87 a5 06 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 396:	83 e9 57             	sub    ecx,0x57
 399:	48 c1 e2 04          	shl    rdx,0x4
 39d:	48 63 c9             	movsxd rcx,ecx
 3a0:	48 09 ca             	or     rdx,rcx
 3a3:	41 0f be 4f 15       	movsx  ecx,BYTE PTR [r15+0x15]
 3a8:	8d 71 d0             	lea    esi,[rcx-0x30]
 3ab:	40 80 fe 09          	cmp    sil,0x9
 3af:	0f 86 76 06 00 00    	jbe    a2b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa2b>
 3b5:	8d 71 9f             	lea    esi,[rcx-0x61]
 3b8:	40 80 fe 05          	cmp    sil,0x5
 3bc:	0f 87 79 06 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 3c2:	83 e9 57             	sub    ecx,0x57
 3c5:	48 c1 e2 04          	shl    rdx,0x4
 3c9:	48 63 c9             	movsxd rcx,ecx
 3cc:	48 09 ca             	or     rdx,rcx
 3cf:	41 0f be 4f 16       	movsx  ecx,BYTE PTR [r15+0x16]
 3d4:	8d 71 d0             	lea    esi,[rcx-0x30]
 3d7:	40 80 fe 09          	cmp    sil,0x9
 3db:	0f 86 42 06 00 00    	jbe    a23 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa23>
 3e1:	8d 71 9f             	lea    esi,[rcx-0x61]
 3e4:	40 80 fe 05          	cmp    sil,0x5
 3e8:	0f 87 4d 06 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 3ee:	83 e9 57             	sub    ecx,0x57
 3f1:	48 c1 e2 04          	shl    rdx,0x4
 3f5:	48 63 c9             	movsxd rcx,ecx
 3f8:	48 09 ca             	or     rdx,rcx
 3fb:	41 0f be 4f 17       	movsx  ecx,BYTE PTR [r15+0x17]
 400:	8d 71 d0             	lea    esi,[rcx-0x30]
 403:	40 80 fe 09          	cmp    sil,0x9
 407:	0f 86 0e 06 00 00    	jbe    a1b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa1b>
 40d:	8d 71 9f             	lea    esi,[rcx-0x61]
 410:	40 80 fe 05          	cmp    sil,0x5
 414:	0f 87 21 06 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 41a:	83 e9 57             	sub    ecx,0x57
 41d:	48 c1 e2 04          	shl    rdx,0x4
 421:	48 63 c9             	movsxd rcx,ecx
 424:	48 09 ca             	or     rdx,rcx
 427:	41 0f be 4f 18       	movsx  ecx,BYTE PTR [r15+0x18]
 42c:	8d 71 d0             	lea    esi,[rcx-0x30]
 42f:	40 80 fe 09          	cmp    sil,0x9
 433:	0f 86 b0 06 00 00    	jbe    ae9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xae9>
 439:	8d 71 9f             	lea    esi,[rcx-0x61]
 43c:	40 80 fe 05          	cmp    sil,0x5
 440:	0f 87 f5 05 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 446:	83 e9 57             	sub    ecx,0x57
 449:	48 c1 e2 04          	shl    rdx,0x4
 44d:	48 63 c9             	movsxd rcx,ecx
 450:	48 09 ca             	or     rdx,rcx
 453:	41 0f be 4f 19       	movsx  ecx,BYTE PTR [r15+0x19]
 458:	8d 71 d0             	lea    esi,[rcx-0x30]
 45b:	40 80 fe 09          	cmp    sil,0x9
 45f:	0f 86 b4 06 00 00    	jbe    b19 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb19>
 465:	8d 71 9f             	lea    esi,[rcx-0x61]
 468:	40 80 fe 05          	cmp    sil,0x5
 46c:	0f 87 c9 05 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 472:	83 e9 57             	sub    ecx,0x57
 475:	48 c1 e2 04          	shl    rdx,0x4
 479:	48 63 c9             	movsxd rcx,ecx
 47c:	48 09 ca             	or     rdx,rcx
 47f:	41 0f be 4f 1a       	movsx  ecx,BYTE PTR [r15+0x1a]
 484:	8d 71 d0             	lea    esi,[rcx-0x30]
 487:	40 80 fe 09          	cmp    sil,0x9
 48b:	0f 86 80 06 00 00    	jbe    b11 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb11>
 491:	8d 71 9f             	lea    esi,[rcx-0x61]
 494:	40 80 fe 05          	cmp    sil,0x5
 498:	0f 87 9d 05 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 49e:	83 e9 57             	sub    ecx,0x57
 4a1:	48 c1 e2 04          	shl    rdx,0x4
 4a5:	48 63 c9             	movsxd rcx,ecx
 4a8:	48 09 ca             	or     rdx,rcx
 4ab:	41 0f be 4f 1b       	movsx  ecx,BYTE PTR [r15+0x1b]
 4b0:	8d 71 d0             	lea    esi,[rcx-0x30]
 4b3:	40 80 fe 09          	cmp    sil,0x9
 4b7:	0f 86 4c 06 00 00    	jbe    b09 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb09>
 4bd:	8d 71 9f             	lea    esi,[rcx-0x61]
 4c0:	40 80 fe 05          	cmp    sil,0x5
 4c4:	0f 87 71 05 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 4ca:	83 e9 57             	sub    ecx,0x57
 4cd:	48 c1 e2 04          	shl    rdx,0x4
 4d1:	48 63 c9             	movsxd rcx,ecx
 4d4:	48 09 ca             	or     rdx,rcx
 4d7:	41 0f be 4f 1c       	movsx  ecx,BYTE PTR [r15+0x1c]
 4dc:	8d 71 d0             	lea    esi,[rcx-0x30]
 4df:	40 80 fe 09          	cmp    sil,0x9
 4e3:	0f 86 18 06 00 00    	jbe    b01 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb01>
 4e9:	8d 71 9f             	lea    esi,[rcx-0x61]
 4ec:	40 80 fe 05          	cmp    sil,0x5
 4f0:	0f 87 45 05 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 4f6:	83 e9 57             	sub    ecx,0x57
 4f9:	48 c1 e2 04          	shl    rdx,0x4
 4fd:	48 63 c9             	movsxd rcx,ecx
 500:	48 09 ca             	or     rdx,rcx
 503:	41 0f be 4f 1d       	movsx  ecx,BYTE PTR [r15+0x1d]
 508:	8d 71 d0             	lea    esi,[rcx-0x30]
 50b:	40 80 fe 09          	cmp    sil,0x9
 50f:	0f 86 e4 05 00 00    	jbe    af9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xaf9>
 515:	8d 71 9f             	lea    esi,[rcx-0x61]
 518:	40 80 fe 05          	cmp    sil,0x5
 51c:	0f 87 19 05 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 522:	83 e9 57             	sub    ecx,0x57
 525:	48 c1 e2 04          	shl    rdx,0x4
 529:	48 63 c9             	movsxd rcx,ecx
 52c:	48 09 ca             	or     rdx,rcx
 52f:	41 0f be 4f 1e       	movsx  ecx,BYTE PTR [r15+0x1e]
 534:	8d 71 d0             	lea    esi,[rcx-0x30]
 537:	40 80 fe 09          	cmp    sil,0x9
 53b:	0f 86 b0 05 00 00    	jbe    af1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xaf1>
 541:	8d 71 9f             	lea    esi,[rcx-0x61]
 544:	40 80 fe 05          	cmp    sil,0x5
 548:	0f 87 ed 04 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 54e:	83 e9 57             	sub    ecx,0x57
 551:	48 c1 e2 04          	shl    rdx,0x4
 555:	48 63 c9             	movsxd rcx,ecx
 558:	48 09 ca             	or     rdx,rcx
 55b:	41 0f be 4f 1f       	movsx  ecx,BYTE PTR [r15+0x1f]
 560:	8d 71 d0             	lea    esi,[rcx-0x30]
 563:	40 80 fe 09          	cmp    sil,0x9
 567:	0f 86 bc 05 00 00    	jbe    b29 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb29>
 56d:	8d 71 9f             	lea    esi,[rcx-0x61]
 570:	40 80 fe 05          	cmp    sil,0x5
 574:	0f 87 c1 04 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 57a:	83 e9 57             	sub    ecx,0x57
 57d:	48 c1 e2 04          	shl    rdx,0x4
 581:	48 63 c9             	movsxd rcx,ecx
 584:	48 09 ca             	or     rdx,rcx
 587:	41 0f be 4f 20       	movsx  ecx,BYTE PTR [r15+0x20]
 58c:	8d 71 d0             	lea    esi,[rcx-0x30]
 58f:	40 80 fe 09          	cmp    sil,0x9
 593:	0f 86 88 05 00 00    	jbe    b21 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb21>
 599:	8d 71 9f             	lea    esi,[rcx-0x61]
 59c:	40 80 fe 05          	cmp    sil,0x5
 5a0:	0f 87 95 04 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 5a6:	83 e9 57             	sub    ecx,0x57
 5a9:	48 c1 e2 04          	shl    rdx,0x4
 5ad:	48 63 c9             	movsxd rcx,ecx
 5b0:	48 09 ca             	or     rdx,rcx
 5b3:	41 0f be 4f 21       	movsx  ecx,BYTE PTR [r15+0x21]
 5b8:	8d 71 d0             	lea    esi,[rcx-0x30]
 5bb:	40 80 fe 09          	cmp    sil,0x9
 5bf:	0f 86 b4 05 00 00    	jbe    b79 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb79>
 5c5:	8d 71 9f             	lea    esi,[rcx-0x61]
 5c8:	40 80 fe 05          	cmp    sil,0x5
 5cc:	0f 87 69 04 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 5d2:	83 e9 57             	sub    ecx,0x57
 5d5:	48 c1 e2 04          	shl    rdx,0x4
 5d9:	48 63 c9             	movsxd rcx,ecx
 5dc:	48 09 ca             	or     rdx,rcx
 5df:	41 0f be 4f 22       	movsx  ecx,BYTE PTR [r15+0x22]
 5e4:	8d 71 d0             	lea    esi,[rcx-0x30]
 5e7:	40 80 fe 09          	cmp    sil,0x9
 5eb:	0f 86 80 05 00 00    	jbe    b71 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb71>
 5f1:	8d 71 9f             	lea    esi,[rcx-0x61]
 5f4:	40 80 fe 05          	cmp    sil,0x5
 5f8:	0f 87 3d 04 00 00    	ja     a3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa3b>
 5fe:	83 e9 57             	sub    ecx,0x57
 601:	48 c1 e2 04          	shl    rdx,0x4
 605:	48 63 c9             	movsxd rcx,ecx
 608:	48 09 ca             	or     rdx,rcx
 60b:	b9 01 00 00 00       	mov    ecx,0x1
 610:	48 89 14 24          	mov    QWORD PTR [rsp],rdx
 614:	41 0f be 57 24       	movsx  edx,BYTE PTR [r15+0x24]
 619:	8d 72 d0             	lea    esi,[rdx-0x30]
 61c:	40 80 fe 09          	cmp    sil,0x9
 620:	0f 86 dd 03 00 00    	jbe    a03 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa03>
 626:	8d 72 9f             	lea    esi,[rdx-0x61]
 629:	40 80 fe 05          	cmp    sil,0x5
 62d:	0f 87 c9 03 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 633:	83 ea 57             	sub    edx,0x57
 636:	41 0f be 77 25       	movsx  esi,BYTE PTR [r15+0x25]
 63b:	48 63 d2             	movsxd rdx,edx
 63e:	8d 7e d0             	lea    edi,[rsi-0x30]
 641:	40 80 ff 09          	cmp    dil,0x9
 645:	0f 86 c8 03 00 00    	jbe    a13 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa13>
 64b:	8d 7e 9f             	lea    edi,[rsi-0x61]
 64e:	40 80 ff 05          	cmp    dil,0x5
 652:	0f 87 a4 03 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 658:	83 ee 57             	sub    esi,0x57
 65b:	48 c1 e2 04          	shl    rdx,0x4
 65f:	48 63 f6             	movsxd rsi,esi
 662:	48 09 f2             	or     rdx,rsi
 665:	41 0f be 77 26       	movsx  esi,BYTE PTR [r15+0x26]
 66a:	8d 7e d0             	lea    edi,[rsi-0x30]
 66d:	40 80 ff 09          	cmp    dil,0x9
 671:	0f 86 94 03 00 00    	jbe    a0b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa0b>
 677:	8d 7e 9f             	lea    edi,[rsi-0x61]
 67a:	40 80 ff 05          	cmp    dil,0x5
 67e:	0f 87 78 03 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 684:	83 ee 57             	sub    esi,0x57
 687:	48 c1 e2 04          	shl    rdx,0x4
 68b:	48 63 f6             	movsxd rsi,esi
 68e:	48 09 f2             	or     rdx,rsi
 691:	41 0f be 77 27       	movsx  esi,BYTE PTR [r15+0x27]
 696:	8d 7e d0             	lea    edi,[rsi-0x30]
 699:	40 80 ff 09          	cmp    dil,0x9
 69d:	0f 86 51 03 00 00    	jbe    9f4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9f4>
 6a3:	8d 7e 9f             	lea    edi,[rsi-0x61]
 6a6:	40 80 ff 05          	cmp    dil,0x5
 6aa:	0f 87 4c 03 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 6b0:	83 ee 57             	sub    esi,0x57
 6b3:	48 c1 e2 04          	shl    rdx,0x4
 6b7:	48 63 f6             	movsxd rsi,esi
 6ba:	48 09 f2             	or     rdx,rsi
 6bd:	41 0f be 77 28       	movsx  esi,BYTE PTR [r15+0x28]
 6c2:	8d 7e d0             	lea    edi,[rsi-0x30]
 6c5:	40 80 ff 09          	cmp    dil,0x9
 6c9:	0f 86 1d 03 00 00    	jbe    9ec <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9ec>
 6cf:	8d 7e 9f             	lea    edi,[rsi-0x61]
 6d2:	40 80 ff 05          	cmp    dil,0x5
 6d6:	0f 87 20 03 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 6dc:	83 ee 57             	sub    esi,0x57
 6df:	48 c1 e2 04          	shl    rdx,0x4
 6e3:	48 63 f6             	movsxd rsi,esi
 6e6:	48 09 f2             	or     rdx,rsi
 6e9:	41 0f be 77 29       	movsx  esi,BYTE PTR [r15+0x29]
 6ee:	8d 7e d0             	lea    edi,[rsi-0x30]
 6f1:	40 80 ff 09          	cmp    dil,0x9
 6f5:	0f 86 be 03 00 00    	jbe    ab9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xab9>
 6fb:	8d 7e 9f             	lea    edi,[rsi-0x61]
 6fe:	40 80 ff 05          	cmp    dil,0x5
 702:	0f 87 f4 02 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 708:	83 ee 57             	sub    esi,0x57
 70b:	48 c1 e2 04          	shl    rdx,0x4
 70f:	48 63 f6             	movsxd rsi,esi
 712:	48 09 f2             	or     rdx,rsi
 715:	41 0f be 77 2a       	movsx  esi,BYTE PTR [r15+0x2a]
 71a:	8d 7e d0             	lea    edi,[rsi-0x30]
 71d:	40 80 ff 09          	cmp    dil,0x9
 721:	0f 86 8a 03 00 00    	jbe    ab1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xab1>
 727:	8d 7e 9f             	lea    edi,[rsi-0x61]
 72a:	40 80 ff 05          	cmp    dil,0x5
 72e:	0f 87 c8 02 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 734:	83 ee 57             	sub    esi,0x57
 737:	48 c1 e2 04          	shl    rdx,0x4
 73b:	48 63 f6             	movsxd rsi,esi
 73e:	48 09 f2             	or     rdx,rsi
 741:	41 0f be 77 2b       	movsx  esi,BYTE PTR [r15+0x2b]
 746:	8d 7e d0             	lea    edi,[rsi-0x30]
 749:	40 80 ff 09          	cmp    dil,0x9
 74d:	0f 86 56 03 00 00    	jbe    aa9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xaa9>
 753:	8d 7e 9f             	lea    edi,[rsi-0x61]
 756:	40 80 ff 05          	cmp    dil,0x5
 75a:	0f 87 9c 02 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 760:	83 ee 57             	sub    esi,0x57
 763:	48 c1 e2 04          	shl    rdx,0x4
 767:	48 63 f6             	movsxd rsi,esi
 76a:	48 09 f2             	or     rdx,rsi
 76d:	41 0f be 77 2c       	movsx  esi,BYTE PTR [r15+0x2c]
 772:	8d 7e d0             	lea    edi,[rsi-0x30]
 775:	40 80 ff 09          	cmp    dil,0x9
 779:	0f 86 22 03 00 00    	jbe    aa1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xaa1>
 77f:	8d 7e 9f             	lea    edi,[rsi-0x61]
 782:	40 80 ff 05          	cmp    dil,0x5
 786:	0f 87 70 02 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 78c:	83 ee 57             	sub    esi,0x57
 78f:	48 c1 e2 04          	shl    rdx,0x4
 793:	48 63 f6             	movsxd rsi,esi
 796:	48 09 f2             	or     rdx,rsi
 799:	41 0f be 77 2d       	movsx  esi,BYTE PTR [r15+0x2d]
 79e:	8d 7e d0             	lea    edi,[rsi-0x30]
 7a1:	40 80 ff 09          	cmp    dil,0x9
 7a5:	0f 86 ee 02 00 00    	jbe    a99 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa99>
 7ab:	8d 7e 9f             	lea    edi,[rsi-0x61]
 7ae:	40 80 ff 05          	cmp    dil,0x5
 7b2:	0f 87 44 02 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 7b8:	83 ee 57             	sub    esi,0x57
 7bb:	48 c1 e2 04          	shl    rdx,0x4
 7bf:	48 63 f6             	movsxd rsi,esi
 7c2:	48 09 f2             	or     rdx,rsi
 7c5:	41 0f be 77 2e       	movsx  esi,BYTE PTR [r15+0x2e]
 7ca:	8d 7e d0             	lea    edi,[rsi-0x30]
 7cd:	40 80 ff 09          	cmp    dil,0x9
 7d1:	0f 86 ba 02 00 00    	jbe    a91 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa91>
 7d7:	8d 7e 9f             	lea    edi,[rsi-0x61]
 7da:	40 80 ff 05          	cmp    dil,0x5
 7de:	0f 87 18 02 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 7e4:	83 ee 57             	sub    esi,0x57
 7e7:	48 c1 e2 04          	shl    rdx,0x4
 7eb:	48 63 f6             	movsxd rsi,esi
 7ee:	48 09 f2             	or     rdx,rsi
 7f1:	41 0f be 77 2f       	movsx  esi,BYTE PTR [r15+0x2f]
 7f6:	8d 7e d0             	lea    edi,[rsi-0x30]
 7f9:	40 80 ff 09          	cmp    dil,0x9
 7fd:	0f 86 86 02 00 00    	jbe    a89 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa89>
 803:	8d 7e 9f             	lea    edi,[rsi-0x61]
 806:	40 80 ff 05          	cmp    dil,0x5
 80a:	0f 87 ec 01 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 810:	83 ee 57             	sub    esi,0x57
 813:	48 c1 e2 04          	shl    rdx,0x4
 817:	48 63 f6             	movsxd rsi,esi
 81a:	48 09 f2             	or     rdx,rsi
 81d:	41 0f be 77 30       	movsx  esi,BYTE PTR [r15+0x30]
 822:	8d 7e d0             	lea    edi,[rsi-0x30]
 825:	40 80 ff 09          	cmp    dil,0x9
 829:	0f 86 0a 03 00 00    	jbe    b39 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb39>
 82f:	8d 7e 9f             	lea    edi,[rsi-0x61]
 832:	40 80 ff 05          	cmp    dil,0x5
 836:	0f 87 c0 01 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 83c:	83 ee 57             	sub    esi,0x57
 83f:	48 c1 e2 04          	shl    rdx,0x4
 843:	48 63 f6             	movsxd rsi,esi
 846:	48 09 f2             	or     rdx,rsi
 849:	41 0f be 77 31       	movsx  esi,BYTE PTR [r15+0x31]
 84e:	8d 7e d0             	lea    edi,[rsi-0x30]
 851:	40 80 ff 09          	cmp    dil,0x9
 855:	0f 86 0e 03 00 00    	jbe    b69 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb69>
 85b:	8d 7e 9f             	lea    edi,[rsi-0x61]
 85e:	40 80 ff 05          	cmp    dil,0x5
 862:	0f 87 94 01 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 868:	83 ee 57             	sub    esi,0x57
 86b:	48 c1 e2 04          	shl    rdx,0x4
 86f:	48 63 f6             	movsxd rsi,esi
 872:	48 09 f2             	or     rdx,rsi
 875:	41 0f be 77 32       	movsx  esi,BYTE PTR [r15+0x32]
 87a:	8d 7e d0             	lea    edi,[rsi-0x30]
 87d:	40 80 ff 09          	cmp    dil,0x9
 881:	0f 86 da 02 00 00    	jbe    b61 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb61>
 887:	8d 7e 9f             	lea    edi,[rsi-0x61]
 88a:	40 80 ff 05          	cmp    dil,0x5
 88e:	0f 87 68 01 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 894:	83 ee 57             	sub    esi,0x57
 897:	48 c1 e2 04          	shl    rdx,0x4
 89b:	48 63 f6             	movsxd rsi,esi
 89e:	48 09 f2             	or     rdx,rsi
 8a1:	41 0f be 77 33       	movsx  esi,BYTE PTR [r15+0x33]
 8a6:	8d 7e d0             	lea    edi,[rsi-0x30]
 8a9:	40 80 ff 09          	cmp    dil,0x9
 8ad:	0f 86 a6 02 00 00    	jbe    b59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb59>
 8b3:	8d 7e 9f             	lea    edi,[rsi-0x61]
 8b6:	40 80 ff 05          	cmp    dil,0x5
 8ba:	0f 87 3c 01 00 00    	ja     9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 8c0:	83 ee 57             	sub    esi,0x57
 8c3:	48 c1 e2 04          	shl    rdx,0x4
 8c7:	48 63 f6             	movsxd rsi,esi
 8ca:	48 09 f2             	or     rdx,rsi
 8cd:	49 89 d3             	mov    r11,rdx
 8d0:	ba 01 00 00 00       	mov    edx,0x1
 8d5:	80 7c 24 48 00       	cmp    BYTE PTR [rsp+0x48],0x0
 8da:	88 54 24 58          	mov    BYTE PTR [rsp+0x58],dl
 8de:	0f 84 4b f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8e4:	84 c9                	test   cl,cl
 8e6:	0f 84 43 f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8ec:	4c 0b 14 24          	or     r10,QWORD PTR [rsp]
 8f0:	0f 84 39 f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8f6:	80 7c 24 58 00       	cmp    BYTE PTR [rsp+0x58],0x0
 8fb:	0f 84 2e f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 901:	4d 85 db             	test   r11,r11
 904:	0f 84 25 f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 90a:	41 0f b6 57 35       	movzx  edx,BYTE PTR [r15+0x35]
 90f:	8d 4a d0             	lea    ecx,[rdx-0x30]
 912:	80 f9 09             	cmp    cl,0x9
 915:	76 0c                	jbe    923 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x923>
 917:	83 ea 61             	sub    edx,0x61
 91a:	80 fa 05             	cmp    dl,0x5
 91d:	0f 87 0c f7 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 923:	41 0f b6 57 36       	movzx  edx,BYTE PTR [r15+0x36]
 928:	8d 4a d0             	lea    ecx,[rdx-0x30]
 92b:	80 f9 09             	cmp    cl,0x9
 92e:	76 0c                	jbe    93c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x93c>
 930:	83 ea 61             	sub    edx,0x61
 933:	80 fa 05             	cmp    dl,0x5
 936:	0f 87 f3 f6 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 93c:	48 8d 44 24 30       	lea    rax,[rsp+0x30]
 941:	48 8d 54 24 28       	lea    rdx,[rsp+0x28]
 946:	48 8d 7c 24 70       	lea    rdi,[rsp+0x70]
 94b:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 952 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x952>
 952:	c4 e1 f9 6e c0       	vmovq  xmm0,rax
 957:	48 8d 44 24 60       	lea    rax,[rsp+0x60]
 95c:	48 c7 44 24 28 38 00 	mov    QWORD PTR [rsp+0x28],0x38
 963:	00 00 
 965:	c4 e3 f9 22 c2 01    	vpinsrq xmm0,xmm0,rdx,0x1
 96b:	48 89 c6             	mov    rsi,rax
 96e:	ba 02 00 00 00       	mov    edx,0x2
 973:	48 89 44 24 18       	mov    QWORD PTR [rsp+0x18],rax
 978:	c5 f9 7f 44 24 60    	vmovdqa XMMWORD PTR [rsp+0x60],xmm0
 97e:	e8 00 00 00 00       	call   983 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x983>
 983:	80 bc 24 80 00 00 00 	cmp    BYTE PTR [rsp+0x80],0x0
 98a:	00 
 98b:	74 42                	je     9cf <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9cf>
 98d:	48 8b 54 24 70       	mov    rdx,QWORD PTR [rsp+0x70]
 992:	48 85 d2             	test   rdx,rdx
 995:	74 38                	je     9cf <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9cf>
 997:	48 8b 4c 24 78       	mov    rcx,QWORD PTR [rsp+0x78]
 99c:	45 31 e4             	xor    r12d,r12d
 99f:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 9a3:	eb 1c                	jmp    9c1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9c1>
 9a5:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 9a8:	48 ff c1             	inc    rcx
 9ab:	8d 7a d0             	lea    edi,[rdx-0x30]
 9ae:	40 80 ff 09          	cmp    dil,0x9
 9b2:	77 1b                	ja     9cf <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9cf>
 9b4:	4d 6b e4 0a          	imul   r12,r12,0xa
 9b8:	83 ea 30             	sub    edx,0x30
 9bb:	48 63 d2             	movsxd rdx,edx
 9be:	49 01 d4             	add    r12,rdx
 9c1:	48 39 ce             	cmp    rsi,rcx
 9c4:	75 df                	jne    9a5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9a5>
 9c6:	4d 85 e4             	test   r12,r12
 9c9:	0f 85 b2 01 00 00    	jne    b81 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb81>
 9cf:	b9 12 00 00 00       	mov    ecx,0x12
 9d4:	31 c0                	xor    eax,eax
 9d6:	4c 89 ef             	mov    rdi,r13
 9d9:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 9db:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 9e2:	41 c6 45 40 03       	mov    BYTE PTR [r13+0x40],0x3
 9e7:	e9 65 f6 ff ff       	jmp    51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x51>
 9ec:	83 ee 30             	sub    esi,0x30
 9ef:	e9 eb fc ff ff       	jmp    6df <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x6df>
 9f4:	83 ee 30             	sub    esi,0x30
 9f7:	e9 b7 fc ff ff       	jmp    6b3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x6b3>
 9fc:	31 d2                	xor    edx,edx
 9fe:	e9 d2 fe ff ff       	jmp    8d5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x8d5>
 a03:	83 ea 30             	sub    edx,0x30
 a06:	e9 2b fc ff ff       	jmp    636 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x636>
 a0b:	83 ee 30             	sub    esi,0x30
 a0e:	e9 74 fc ff ff       	jmp    687 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x687>
 a13:	83 ee 30             	sub    esi,0x30
 a16:	e9 40 fc ff ff       	jmp    65b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x65b>
 a1b:	83 e9 30             	sub    ecx,0x30
 a1e:	e9 fa f9 ff ff       	jmp    41d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x41d>
 a23:	83 e9 30             	sub    ecx,0x30
 a26:	e9 c6 f9 ff ff       	jmp    3f1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x3f1>
 a2b:	83 e9 30             	sub    ecx,0x30
 a2e:	e9 92 f9 ff ff       	jmp    3c5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x3c5>
 a33:	83 e9 30             	sub    ecx,0x30
 a36:	e9 5e f9 ff ff       	jmp    399 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x399>
 a3b:	31 c9                	xor    ecx,ecx
 a3d:	e9 d2 fb ff ff       	jmp    614 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x614>
 a42:	83 ea 30             	sub    edx,0x30
 a45:	e9 2a f9 ff ff       	jmp    374 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x374>
 a4a:	83 e9 30             	sub    ecx,0x30
 a4d:	e9 08 f7 ff ff       	jmp    15a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x15a>
 a52:	83 e9 30             	sub    ecx,0x30
 a55:	e9 d4 f6 ff ff       	jmp    12e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x12e>
 a5a:	83 e9 30             	sub    ecx,0x30
 a5d:	e9 a0 f6 ff ff       	jmp    102 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x102>
 a62:	83 e9 30             	sub    ecx,0x30
 a65:	e9 6c f6 ff ff       	jmp    d6 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd6>
 a6a:	31 d2                	xor    edx,edx
 a6c:	e9 df f8 ff ff       	jmp    350 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x350>
 a71:	83 ea 30             	sub    edx,0x30
 a74:	e9 38 f6 ff ff       	jmp    b1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb1>
 a79:	83 e9 30             	sub    ecx,0x30
 a7c:	e9 31 f7 ff ff       	jmp    1b2 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1b2>
 a81:	83 e9 30             	sub    ecx,0x30
 a84:	e9 fd f6 ff ff       	jmp    186 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x186>
 a89:	83 ee 30             	sub    esi,0x30
 a8c:	e9 82 fd ff ff       	jmp    813 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x813>
 a91:	83 ee 30             	sub    esi,0x30
 a94:	e9 4e fd ff ff       	jmp    7e7 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x7e7>
 a99:	83 ee 30             	sub    esi,0x30
 a9c:	e9 1a fd ff ff       	jmp    7bb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x7bb>
 aa1:	83 ee 30             	sub    esi,0x30
 aa4:	e9 e6 fc ff ff       	jmp    78f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x78f>
 aa9:	83 ee 30             	sub    esi,0x30
 aac:	e9 b2 fc ff ff       	jmp    763 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x763>
 ab1:	83 ee 30             	sub    esi,0x30
 ab4:	e9 7e fc ff ff       	jmp    737 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x737>
 ab9:	83 ee 30             	sub    esi,0x30
 abc:	e9 4a fc ff ff       	jmp    70b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x70b>
 ac1:	83 e9 30             	sub    ecx,0x30
 ac4:	e9 c5 f7 ff ff       	jmp    28e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x28e>
 ac9:	83 e9 30             	sub    ecx,0x30
 acc:	e9 91 f7 ff ff       	jmp    262 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x262>
 ad1:	83 e9 30             	sub    ecx,0x30
 ad4:	e9 5d f7 ff ff       	jmp    236 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x236>
 ad9:	83 e9 30             	sub    ecx,0x30
 adc:	e9 29 f7 ff ff       	jmp    20a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x20a>
 ae1:	83 e9 30             	sub    ecx,0x30
 ae4:	e9 f5 f6 ff ff       	jmp    1de <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1de>
 ae9:	83 e9 30             	sub    ecx,0x30
 aec:	e9 58 f9 ff ff       	jmp    449 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x449>
 af1:	83 e9 30             	sub    ecx,0x30
 af4:	e9 58 fa ff ff       	jmp    551 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x551>
 af9:	83 e9 30             	sub    ecx,0x30
 afc:	e9 24 fa ff ff       	jmp    525 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x525>
 b01:	83 e9 30             	sub    ecx,0x30
 b04:	e9 f0 f9 ff ff       	jmp    4f9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x4f9>
 b09:	83 e9 30             	sub    ecx,0x30
 b0c:	e9 bc f9 ff ff       	jmp    4cd <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x4cd>
 b11:	83 e9 30             	sub    ecx,0x30
 b14:	e9 88 f9 ff ff       	jmp    4a1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x4a1>
 b19:	83 e9 30             	sub    ecx,0x30
 b1c:	e9 54 f9 ff ff       	jmp    475 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x475>
 b21:	83 e9 30             	sub    ecx,0x30
 b24:	e9 80 fa ff ff       	jmp    5a9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x5a9>
 b29:	83 e9 30             	sub    ecx,0x30
 b2c:	e9 4c fa ff ff       	jmp    57d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x57d>
 b31:	83 e9 30             	sub    ecx,0x30
 b34:	e9 05 f8 ff ff       	jmp    33e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x33e>
 b39:	83 ee 30             	sub    esi,0x30
 b3c:	e9 fe fc ff ff       	jmp    83f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x83f>
 b41:	83 e9 30             	sub    ecx,0x30
 b44:	e9 c9 f7 ff ff       	jmp    312 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x312>
 b49:	83 e9 30             	sub    ecx,0x30
 b4c:	e9 95 f7 ff ff       	jmp    2e6 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2e6>
 b51:	83 e9 30             	sub    ecx,0x30
 b54:	e9 61 f7 ff ff       	jmp    2ba <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2ba>
 b59:	83 ee 30             	sub    esi,0x30
 b5c:	e9 62 fd ff ff       	jmp    8c3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x8c3>
 b61:	83 ee 30             	sub    esi,0x30
 b64:	e9 2e fd ff ff       	jmp    897 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x897>
 b69:	83 ee 30             	sub    esi,0x30
 b6c:	e9 fa fc ff ff       	jmp    86b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x86b>
 b71:	83 e9 30             	sub    ecx,0x30
 b74:	e9 88 fa ff ff       	jmp    601 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x601>
 b79:	83 e9 30             	sub    ecx,0x30
 b7c:	e9 54 fa ff ff       	jmp    5d5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x5d5>
 b81:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 b86:	48 8d bc 24 90 00 00 	lea    rdi,[rsp+0x90]
 b8d:	00 
 b8e:	ba 02 00 00 00       	mov    edx,0x2
 b93:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # b9a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb9a>
 b9a:	e8 00 00 00 00       	call   b9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb9f>
 b9f:	80 bc 24 a0 00 00 00 	cmp    BYTE PTR [rsp+0xa0],0x0
 ba6:	00 
 ba7:	0f 84 b8 02 00 00    	je     e65 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe65>
 bad:	48 8b 94 24 90 00 00 	mov    rdx,QWORD PTR [rsp+0x90]
 bb4:	00 
 bb5:	48 85 d2             	test   rdx,rdx
 bb8:	0f 84 a7 02 00 00    	je     e65 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe65>
 bbe:	48 8b 8c 24 98 00 00 	mov    rcx,QWORD PTR [rsp+0x98]
 bc5:	00 
 bc6:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 bca:	31 d2                	xor    edx,edx
 bcc:	48 89 54 24 10       	mov    QWORD PTR [rsp+0x10],rdx
 bd1:	eb 27                	jmp    bfa <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfa>
 bd3:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 bd6:	48 ff c1             	inc    rcx
 bd9:	8d 7a d0             	lea    edi,[rdx-0x30]
 bdc:	40 80 ff 09          	cmp    dil,0x9
 be0:	0f 87 7f 02 00 00    	ja     e65 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe65>
 be6:	48 6b 44 24 10 0a    	imul   rax,QWORD PTR [rsp+0x10],0xa
 bec:	83 ea 30             	sub    edx,0x30
 bef:	48 63 d2             	movsxd rdx,edx
 bf2:	48 01 d0             	add    rax,rdx
 bf5:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 bfa:	48 39 ce             	cmp    rsi,rcx
 bfd:	75 d4                	jne    bd3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbd3>
 bff:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 c04:	48 8d 50 9c          	lea    rdx,[rax-0x64]
 c08:	48 81 fa f3 01 00 00 	cmp    rdx,0x1f3
 c0f:	0f 87 50 02 00 00    	ja     e65 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe65>
 c15:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 c1a:	48 8d bc 24 b0 00 00 	lea    rdi,[rsp+0xb0]
 c21:	00 
 c22:	ba 02 00 00 00       	mov    edx,0x2
 c27:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # c2e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xc2e>
 c2e:	e8 00 00 00 00       	call   c33 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xc33>
 c33:	80 bc 24 c0 00 00 00 	cmp    BYTE PTR [rsp+0xc0],0x0
 c3a:	00 
 c3b:	0f 84 41 02 00 00    	je     e82 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe82>
 c41:	48 8b 94 24 b0 00 00 	mov    rdx,QWORD PTR [rsp+0xb0]
 c48:	00 
 c49:	48 85 d2             	test   rdx,rdx
 c4c:	0f 84 30 02 00 00    	je     e82 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe82>
 c52:	48 8b 8c 24 b8 00 00 	mov    rcx,QWORD PTR [rsp+0xb8]
 c59:	00 
 c5a:	31 c0                	xor    eax,eax
 c5c:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
 c61:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 c65:	eb 27                	jmp    c8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xc8e>
 c67:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 c6a:	48 ff c1             	inc    rcx
 c6d:	8d 7a d0             	lea    edi,[rdx-0x30]
 c70:	40 80 ff 09          	cmp    dil,0x9
 c74:	0f 87 08 02 00 00    	ja     e82 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe82>
 c7a:	48 6b 44 24 08 0a    	imul   rax,QWORD PTR [rsp+0x8],0xa
 c80:	83 ea 30             	sub    edx,0x30
 c83:	48 63 d2             	movsxd rdx,edx
 c86:	48 01 d0             	add    rax,rdx
 c89:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
 c8e:	48 39 ce             	cmp    rsi,rcx
 c91:	75 d4                	jne    c67 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xc67>
 c93:	41 8b 56 18          	mov    edx,DWORD PTR [r14+0x18]
 c97:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 c9c:	48 39 c2             	cmp    rdx,rax
 c9f:	0f 82 dd 01 00 00    	jb     e82 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe82>
 ca5:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 caa:	48 8d bc 24 d0 00 00 	lea    rdi,[rsp+0xd0]
 cb1:	00 
 cb2:	ba 02 00 00 00       	mov    edx,0x2
 cb7:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # cbe <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xcbe>
 cbe:	e8 00 00 00 00       	call   cc3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xcc3>
 cc3:	80 bc 24 e0 00 00 00 	cmp    BYTE PTR [rsp+0xe0],0x0
 cca:	00 
 ccb:	0f 84 ce 01 00 00    	je     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 cd1:	48 8b b4 24 d0 00 00 	mov    rsi,QWORD PTR [rsp+0xd0]
 cd8:	00 
 cd9:	48 8b 8c 24 d8 00 00 	mov    rcx,QWORD PTR [rsp+0xd8]
 ce0:	00 
 ce1:	48 85 f6             	test   rsi,rsi
 ce4:	0f 84 b5 01 00 00    	je     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 cea:	48 01 ce             	add    rsi,rcx
 ced:	31 db                	xor    ebx,ebx
 cef:	eb 20                	jmp    d11 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd11>
 cf1:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 cf4:	48 ff c1             	inc    rcx
 cf7:	8d 7a d0             	lea    edi,[rdx-0x30]
 cfa:	40 80 ff 09          	cmp    dil,0x9
 cfe:	0f 87 9b 01 00 00    	ja     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 d04:	48 6b db 0a          	imul   rbx,rbx,0xa
 d08:	83 ea 30             	sub    edx,0x30
 d0b:	48 63 d2             	movsxd rdx,edx
 d0e:	48 01 d3             	add    rbx,rdx
 d11:	48 39 f1             	cmp    rcx,rsi
 d14:	75 db                	jne    cf1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xcf1>
 d16:	41 8b 56 0c          	mov    edx,DWORD PTR [r14+0xc]
 d1a:	48 39 da             	cmp    rdx,rbx
 d1d:	0f 82 7c 01 00 00    	jb     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 d23:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 d28:	48 8d bc 24 f0 00 00 	lea    rdi,[rsp+0xf0]
 d2f:	00 
 d30:	ba 02 00 00 00       	mov    edx,0x2
 d35:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # d3c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd3c>
 d3c:	e8 00 00 00 00       	call   d41 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd41>
 d41:	80 bc 24 00 01 00 00 	cmp    BYTE PTR [rsp+0x100],0x0
 d48:	00 
 d49:	0f 84 50 01 00 00    	je     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 d4f:	48 8b 94 24 f0 00 00 	mov    rdx,QWORD PTR [rsp+0xf0]
 d56:	00 
 d57:	48 8b 8c 24 f8 00 00 	mov    rcx,QWORD PTR [rsp+0xf8]
 d5e:	00 
 d5f:	48 85 d2             	test   rdx,rdx
 d62:	0f 84 37 01 00 00    	je     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 d68:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 d6c:	45 31 f6             	xor    r14d,r14d
 d6f:	eb 21                	jmp    d92 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd92>
 d71:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 d74:	48 ff c1             	inc    rcx
 d77:	8d 7a d0             	lea    edi,[rdx-0x30]
 d7a:	40 80 ff 09          	cmp    dil,0x9
 d7e:	0f 87 1b 01 00 00    	ja     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 d84:	4d 6b ce 0a          	imul   r9,r14,0xa
 d88:	83 ea 30             	sub    edx,0x30
 d8b:	48 63 d2             	movsxd rdx,edx
 d8e:	4d 8d 34 11          	lea    r14,[r9+rdx*1]
 d92:	48 39 f1             	cmp    rcx,rsi
 d95:	75 da                	jne    d71 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd71>
 d97:	49 83 fe 03          	cmp    r14,0x3
 d9b:	0f 87 fe 00 00 00    	ja     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 da1:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 da6:	48 8d bc 24 10 01 00 	lea    rdi,[rsp+0x110]
 dad:	00 
 dae:	ba 04 00 00 00       	mov    edx,0x4
 db3:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # dba <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xdba>
 dba:	e8 00 00 00 00       	call   dbf <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xdbf>
 dbf:	80 bc 24 20 01 00 00 	cmp    BYTE PTR [rsp+0x120],0x0
 dc6:	00 
 dc7:	0f 84 d2 00 00 00    	je     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 dcd:	48 8b 54 24 28       	mov    rdx,QWORD PTR [rsp+0x28]
 dd2:	48 8b 7c 24 30       	mov    rdi,QWORD PTR [rsp+0x30]
 dd7:	48 83 c9 ff          	or     rcx,0xffffffffffffffff
 ddb:	4c 89 fe             	mov    rsi,r15
 dde:	e8 00 00 00 00       	call   de3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xde3>
 de3:	48 89 c1             	mov    rcx,rax
 de6:	48 85 c0             	test   rax,rax
 de9:	0f 84 b0 00 00 00    	je     e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 def:	80 3a 2f             	cmp    BYTE PTR [rdx],0x2f
 df2:	0f 85 a7 00 00 00    	jne    e9f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe9f>
 df8:	c5 fa 7e 0c 24       	vmovq  xmm1,QWORD PTR [rsp]
 dfd:	48 8b 84 24 10 01 00 	mov    rax,QWORD PTR [rsp+0x110]
 e04:	00 
 e05:	c5 fa 7e 54 24 08    	vmovq  xmm2,QWORD PTR [rsp+0x8]
 e0b:	49 89 4d 30          	mov    QWORD PTR [r13+0x30],rcx
 e0f:	c5 fa 7e 5c 24 10    	vmovq  xmm3,QWORD PTR [rsp+0x10]
 e15:	49 89 55 38          	mov    QWORD PTR [r13+0x38],rdx
 e19:	66 41 c7 45 40 00 01 	mov    WORD PTR [r13+0x40],0x100
 e20:	49 89 45 20          	mov    QWORD PTR [r13+0x20],rax
 e24:	48 8b 84 24 18 01 00 	mov    rax,QWORD PTR [rsp+0x118]
 e2b:	00 
 e2c:	c4 c3 f1 22 c4 01    	vpinsrq xmm0,xmm1,r12,0x1
 e32:	c4 c1 7a 7f 45 00    	vmovdqu XMMWORD PTR [r13+0x0],xmm0
 e38:	c4 e3 e9 22 c3 01    	vpinsrq xmm0,xmm2,rbx,0x1
 e3e:	62 f2 7e 08 35 c0    	vpmovqd xmm0,xmm0
 e44:	c4 c1 79 d6 45 10    	vmovq  QWORD PTR [r13+0x10],xmm0
 e4a:	c4 c3 e1 22 c6 01    	vpinsrq xmm0,xmm3,r14,0x1
 e50:	62 f2 7e 08 34 c0    	vpmovqw xmm0,xmm0
 e56:	49 89 45 28          	mov    QWORD PTR [r13+0x28],rax
 e5a:	c4 c1 79 7e 45 18    	vmovd  DWORD PTR [r13+0x18],xmm0
 e60:	e9 ec f1 ff ff       	jmp    51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x51>
 e65:	b9 12 00 00 00       	mov    ecx,0x12
 e6a:	31 c0                	xor    eax,eax
 e6c:	4c 89 ef             	mov    rdi,r13
 e6f:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 e71:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 e78:	41 c6 45 40 04       	mov    BYTE PTR [r13+0x40],0x4
 e7d:	e9 cf f1 ff ff       	jmp    51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x51>
 e82:	b9 12 00 00 00       	mov    ecx,0x12
 e87:	31 c0                	xor    eax,eax
 e89:	4c 89 ef             	mov    rdi,r13
 e8c:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 e8e:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 e95:	41 c6 45 40 05       	mov    BYTE PTR [r13+0x40],0x5
 e9a:	e9 b2 f1 ff ff       	jmp    51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x51>
 e9f:	b9 12 00 00 00       	mov    ecx,0x12
 ea4:	31 c0                	xor    eax,eax
 ea6:	4c 89 ef             	mov    rdi,r13
 ea9:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 eab:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 eb2:	41 c6 45 40 06       	mov    BYTE PTR [r13+0x40],0x6
 eb7:	e9 95 f1 ff ff       	jmp    51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x51>

Disassembly of section .text._ZN7hotpath9episode2112_GLOBAL__N_117ParseWireSpanLineESt17basic_string_viewIcSt11char_traitsIcEERKNS0_23TelemetryPolicyDefaultsE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)>:
   0:	55                   	push   rbp
   1:	48 89 e5             	mov    rbp,rsp
   4:	41 57                	push   r15
   6:	41 56                	push   r14
   8:	41 55                	push   r13
   a:	41 54                	push   r12
   c:	53                   	push   rbx
   d:	49 89 fd             	mov    r13,rdi
  10:	48 81 ec 38 01 00 00 	sub    rsp,0x138
  17:	48 89 74 24 20       	mov    QWORD PTR [rsp+0x20],rsi
  1c:	48 89 54 24 28       	mov    QWORD PTR [rsp+0x28],rdx
  21:	48 83 fe 3f          	cmp    rsi,0x3f
  25:	77 39                	ja     60 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x60>
  27:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
  2b:	49 c7 45 40 00 00 00 	mov    QWORD PTR [r13+0x40],0x0
  32:	00 
  33:	41 c6 45 40 02       	mov    BYTE PTR [r13+0x40],0x2
  38:	62 d1 7f 48 7f 45 00 	vmovdqu8 ZMMWORD PTR [r13+0x0],zmm0
  3f:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
  46:	c5 f8 77             	vzeroupper
  49:	48 81 c4 38 01 00 00 	add    rsp,0x138
  50:	4c 89 e8             	mov    rax,r13
  53:	5b                   	pop    rbx
  54:	41 5c                	pop    r12
  56:	41 5d                	pop    r13
  58:	41 5e                	pop    r14
  5a:	41 5f                	pop    r15
  5c:	5d                   	pop    rbp
  5d:	c3                   	ret
  5e:	66 90                	xchg   ax,ax
  60:	66 81 3a 30 30       	cmp    WORD PTR [rdx],0x3030
  65:	49 89 d6             	mov    r14,rdx
  68:	75 bd                	jne    27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
  6a:	80 7a 02 2d          	cmp    BYTE PTR [rdx+0x2],0x2d
  6e:	75 b7                	jne    27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
  70:	80 7a 23 2d          	cmp    BYTE PTR [rdx+0x23],0x2d
  74:	75 b1                	jne    27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
  76:	80 7a 34 2d          	cmp    BYTE PTR [rdx+0x34],0x2d
  7a:	75 ab                	jne    27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
  7c:	80 7a 37 7c          	cmp    BYTE PTR [rdx+0x37],0x7c
  80:	75 a5                	jne    27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
  82:	0f be 52 03          	movsx  edx,BYTE PTR [rdx+0x3]
  86:	49 89 cf             	mov    r15,rcx
  89:	8d 4a d0             	lea    ecx,[rdx-0x30]
  8c:	80 f9 09             	cmp    cl,0x9
  8f:	0f 86 cf 09 00 00    	jbe    a64 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa64>
  95:	8d 4a 9f             	lea    ecx,[rdx-0x61]
  98:	80 f9 05             	cmp    cl,0x5
  9b:	0f 87 bc 09 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
  a1:	83 ea 57             	sub    edx,0x57
  a4:	41 0f be 4e 04       	movsx  ecx,BYTE PTR [r14+0x4]
  a9:	48 63 d2             	movsxd rdx,edx
  ac:	8d 71 d0             	lea    esi,[rcx-0x30]
  af:	40 80 fe 09          	cmp    sil,0x9
  b3:	0f 86 9c 09 00 00    	jbe    a55 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa55>
  b9:	8d 71 9f             	lea    esi,[rcx-0x61]
  bc:	40 80 fe 05          	cmp    sil,0x5
  c0:	0f 87 97 09 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
  c6:	83 e9 57             	sub    ecx,0x57
  c9:	48 c1 e2 04          	shl    rdx,0x4
  cd:	48 63 c9             	movsxd rcx,ecx
  d0:	48 09 ca             	or     rdx,rcx
  d3:	41 0f be 4e 05       	movsx  ecx,BYTE PTR [r14+0x5]
  d8:	8d 71 d0             	lea    esi,[rcx-0x30]
  db:	40 80 fe 09          	cmp    sil,0x9
  df:	0f 86 68 09 00 00    	jbe    a4d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa4d>
  e5:	8d 71 9f             	lea    esi,[rcx-0x61]
  e8:	40 80 fe 05          	cmp    sil,0x5
  ec:	0f 87 6b 09 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
  f2:	83 e9 57             	sub    ecx,0x57
  f5:	48 c1 e2 04          	shl    rdx,0x4
  f9:	48 63 c9             	movsxd rcx,ecx
  fc:	48 09 ca             	or     rdx,rcx
  ff:	41 0f be 4e 06       	movsx  ecx,BYTE PTR [r14+0x6]
 104:	8d 71 d0             	lea    esi,[rcx-0x30]
 107:	40 80 fe 09          	cmp    sil,0x9
 10b:	0f 86 34 09 00 00    	jbe    a45 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa45>
 111:	8d 71 9f             	lea    esi,[rcx-0x61]
 114:	40 80 fe 05          	cmp    sil,0x5
 118:	0f 87 3f 09 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 11e:	83 e9 57             	sub    ecx,0x57
 121:	48 c1 e2 04          	shl    rdx,0x4
 125:	48 63 c9             	movsxd rcx,ecx
 128:	48 09 ca             	or     rdx,rcx
 12b:	41 0f be 4e 07       	movsx  ecx,BYTE PTR [r14+0x7]
 130:	8d 71 d0             	lea    esi,[rcx-0x30]
 133:	40 80 fe 09          	cmp    sil,0x9
 137:	0f 86 00 09 00 00    	jbe    a3d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa3d>
 13d:	8d 71 9f             	lea    esi,[rcx-0x61]
 140:	40 80 fe 05          	cmp    sil,0x5
 144:	0f 87 13 09 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 14a:	83 e9 57             	sub    ecx,0x57
 14d:	48 c1 e2 04          	shl    rdx,0x4
 151:	48 63 c9             	movsxd rcx,ecx
 154:	48 09 ca             	or     rdx,rcx
 157:	41 0f be 4e 08       	movsx  ecx,BYTE PTR [r14+0x8]
 15c:	8d 71 d0             	lea    esi,[rcx-0x30]
 15f:	40 80 fe 09          	cmp    sil,0x9
 163:	0f 86 0b 09 00 00    	jbe    a74 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa74>
 169:	8d 71 9f             	lea    esi,[rcx-0x61]
 16c:	40 80 fe 05          	cmp    sil,0x5
 170:	0f 87 e7 08 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 176:	83 e9 57             	sub    ecx,0x57
 179:	48 c1 e2 04          	shl    rdx,0x4
 17d:	48 63 c9             	movsxd rcx,ecx
 180:	48 09 ca             	or     rdx,rcx
 183:	41 0f be 4e 09       	movsx  ecx,BYTE PTR [r14+0x9]
 188:	8d 71 d0             	lea    esi,[rcx-0x30]
 18b:	40 80 fe 09          	cmp    sil,0x9
 18f:	0f 86 d7 08 00 00    	jbe    a6c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa6c>
 195:	8d 71 9f             	lea    esi,[rcx-0x61]
 198:	40 80 fe 05          	cmp    sil,0x5
 19c:	0f 87 bb 08 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 1a2:	83 e9 57             	sub    ecx,0x57
 1a5:	48 c1 e2 04          	shl    rdx,0x4
 1a9:	48 63 c9             	movsxd rcx,ecx
 1ac:	48 09 ca             	or     rdx,rcx
 1af:	41 0f be 4e 0a       	movsx  ecx,BYTE PTR [r14+0xa]
 1b4:	8d 71 d0             	lea    esi,[rcx-0x30]
 1b7:	40 80 fe 09          	cmp    sil,0x9
 1bb:	0f 86 13 09 00 00    	jbe    ad4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xad4>
 1c1:	8d 71 9f             	lea    esi,[rcx-0x61]
 1c4:	40 80 fe 05          	cmp    sil,0x5
 1c8:	0f 87 8f 08 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 1ce:	83 e9 57             	sub    ecx,0x57
 1d1:	48 c1 e2 04          	shl    rdx,0x4
 1d5:	48 63 c9             	movsxd rcx,ecx
 1d8:	48 09 ca             	or     rdx,rcx
 1db:	41 0f be 4e 0b       	movsx  ecx,BYTE PTR [r14+0xb]
 1e0:	8d 71 d0             	lea    esi,[rcx-0x30]
 1e3:	40 80 fe 09          	cmp    sil,0x9
 1e7:	0f 86 df 08 00 00    	jbe    acc <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xacc>
 1ed:	8d 71 9f             	lea    esi,[rcx-0x61]
 1f0:	40 80 fe 05          	cmp    sil,0x5
 1f4:	0f 87 63 08 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 1fa:	83 e9 57             	sub    ecx,0x57
 1fd:	48 c1 e2 04          	shl    rdx,0x4
 201:	48 63 c9             	movsxd rcx,ecx
 204:	48 09 ca             	or     rdx,rcx
 207:	41 0f be 4e 0c       	movsx  ecx,BYTE PTR [r14+0xc]
 20c:	8d 71 d0             	lea    esi,[rcx-0x30]
 20f:	40 80 fe 09          	cmp    sil,0x9
 213:	0f 86 ab 08 00 00    	jbe    ac4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xac4>
 219:	8d 71 9f             	lea    esi,[rcx-0x61]
 21c:	40 80 fe 05          	cmp    sil,0x5
 220:	0f 87 37 08 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 226:	83 e9 57             	sub    ecx,0x57
 229:	48 c1 e2 04          	shl    rdx,0x4
 22d:	48 63 c9             	movsxd rcx,ecx
 230:	48 09 ca             	or     rdx,rcx
 233:	41 0f be 4e 0d       	movsx  ecx,BYTE PTR [r14+0xd]
 238:	8d 71 d0             	lea    esi,[rcx-0x30]
 23b:	40 80 fe 09          	cmp    sil,0x9
 23f:	0f 86 77 08 00 00    	jbe    abc <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xabc>
 245:	8d 71 9f             	lea    esi,[rcx-0x61]
 248:	40 80 fe 05          	cmp    sil,0x5
 24c:	0f 87 0b 08 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 252:	83 e9 57             	sub    ecx,0x57
 255:	48 c1 e2 04          	shl    rdx,0x4
 259:	48 63 c9             	movsxd rcx,ecx
 25c:	48 09 ca             	or     rdx,rcx
 25f:	41 0f be 4e 0e       	movsx  ecx,BYTE PTR [r14+0xe]
 264:	8d 71 d0             	lea    esi,[rcx-0x30]
 267:	40 80 fe 09          	cmp    sil,0x9
 26b:	0f 86 43 08 00 00    	jbe    ab4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xab4>
 271:	8d 71 9f             	lea    esi,[rcx-0x61]
 274:	40 80 fe 05          	cmp    sil,0x5
 278:	0f 87 df 07 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 27e:	83 e9 57             	sub    ecx,0x57
 281:	48 c1 e2 04          	shl    rdx,0x4
 285:	48 63 c9             	movsxd rcx,ecx
 288:	48 09 ca             	or     rdx,rcx
 28b:	41 0f be 4e 0f       	movsx  ecx,BYTE PTR [r14+0xf]
 290:	8d 71 d0             	lea    esi,[rcx-0x30]
 293:	40 80 fe 09          	cmp    sil,0x9
 297:	0f 86 a7 08 00 00    	jbe    b44 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb44>
 29d:	8d 71 9f             	lea    esi,[rcx-0x61]
 2a0:	40 80 fe 05          	cmp    sil,0x5
 2a4:	0f 87 b3 07 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 2aa:	83 e9 57             	sub    ecx,0x57
 2ad:	48 c1 e2 04          	shl    rdx,0x4
 2b1:	48 63 c9             	movsxd rcx,ecx
 2b4:	48 09 ca             	or     rdx,rcx
 2b7:	41 0f be 4e 10       	movsx  ecx,BYTE PTR [r14+0x10]
 2bc:	8d 71 d0             	lea    esi,[rcx-0x30]
 2bf:	40 80 fe 09          	cmp    sil,0x9
 2c3:	0f 86 73 08 00 00    	jbe    b3c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb3c>
 2c9:	8d 71 9f             	lea    esi,[rcx-0x61]
 2cc:	40 80 fe 05          	cmp    sil,0x5
 2d0:	0f 87 87 07 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 2d6:	83 e9 57             	sub    ecx,0x57
 2d9:	48 c1 e2 04          	shl    rdx,0x4
 2dd:	48 63 c9             	movsxd rcx,ecx
 2e0:	48 09 ca             	or     rdx,rcx
 2e3:	41 0f be 4e 11       	movsx  ecx,BYTE PTR [r14+0x11]
 2e8:	8d 71 d0             	lea    esi,[rcx-0x30]
 2eb:	40 80 fe 09          	cmp    sil,0x9
 2ef:	0f 86 3f 08 00 00    	jbe    b34 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb34>
 2f5:	8d 71 9f             	lea    esi,[rcx-0x61]
 2f8:	40 80 fe 05          	cmp    sil,0x5
 2fc:	0f 87 5b 07 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 302:	83 e9 57             	sub    ecx,0x57
 305:	48 c1 e2 04          	shl    rdx,0x4
 309:	48 63 c9             	movsxd rcx,ecx
 30c:	48 09 ca             	or     rdx,rcx
 30f:	41 0f be 4e 12       	movsx  ecx,BYTE PTR [r14+0x12]
 314:	8d 71 d0             	lea    esi,[rcx-0x30]
 317:	40 80 fe 09          	cmp    sil,0x9
 31b:	0f 86 03 08 00 00    	jbe    b24 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb24>
 321:	8d 71 9f             	lea    esi,[rcx-0x61]
 324:	40 80 fe 05          	cmp    sil,0x5
 328:	0f 87 2f 07 00 00    	ja     a5d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa5d>
 32e:	83 e9 57             	sub    ecx,0x57
 331:	48 c1 e2 04          	shl    rdx,0x4
 335:	48 63 c9             	movsxd rcx,ecx
 338:	48 09 ca             	or     rdx,rcx
 33b:	49 89 d2             	mov    r10,rdx
 33e:	ba 01 00 00 00       	mov    edx,0x1
 343:	88 54 24 48          	mov    BYTE PTR [rsp+0x48],dl
 347:	41 0f be 56 13       	movsx  edx,BYTE PTR [r14+0x13]
 34c:	8d 4a d0             	lea    ecx,[rdx-0x30]
 34f:	80 f9 09             	cmp    cl,0x9
 352:	0f 86 dd 06 00 00    	jbe    a35 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa35>
 358:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 35b:	80 f9 05             	cmp    cl,0x5
 35e:	0f 87 ca 06 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 364:	83 ea 57             	sub    edx,0x57
 367:	41 0f be 4e 14       	movsx  ecx,BYTE PTR [r14+0x14]
 36c:	48 63 d2             	movsxd rdx,edx
 36f:	8d 71 d0             	lea    esi,[rcx-0x30]
 372:	40 80 fe 09          	cmp    sil,0x9
 376:	0f 86 aa 06 00 00    	jbe    a26 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa26>
 37c:	8d 71 9f             	lea    esi,[rcx-0x61]
 37f:	40 80 fe 05          	cmp    sil,0x5
 383:	0f 87 a5 06 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 389:	83 e9 57             	sub    ecx,0x57
 38c:	48 c1 e2 04          	shl    rdx,0x4
 390:	48 63 c9             	movsxd rcx,ecx
 393:	48 09 ca             	or     rdx,rcx
 396:	41 0f be 4e 15       	movsx  ecx,BYTE PTR [r14+0x15]
 39b:	8d 71 d0             	lea    esi,[rcx-0x30]
 39e:	40 80 fe 09          	cmp    sil,0x9
 3a2:	0f 86 76 06 00 00    	jbe    a1e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa1e>
 3a8:	8d 71 9f             	lea    esi,[rcx-0x61]
 3ab:	40 80 fe 05          	cmp    sil,0x5
 3af:	0f 87 79 06 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 3b5:	83 e9 57             	sub    ecx,0x57
 3b8:	48 c1 e2 04          	shl    rdx,0x4
 3bc:	48 63 c9             	movsxd rcx,ecx
 3bf:	48 09 ca             	or     rdx,rcx
 3c2:	41 0f be 4e 16       	movsx  ecx,BYTE PTR [r14+0x16]
 3c7:	8d 71 d0             	lea    esi,[rcx-0x30]
 3ca:	40 80 fe 09          	cmp    sil,0x9
 3ce:	0f 86 42 06 00 00    	jbe    a16 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa16>
 3d4:	8d 71 9f             	lea    esi,[rcx-0x61]
 3d7:	40 80 fe 05          	cmp    sil,0x5
 3db:	0f 87 4d 06 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 3e1:	83 e9 57             	sub    ecx,0x57
 3e4:	48 c1 e2 04          	shl    rdx,0x4
 3e8:	48 63 c9             	movsxd rcx,ecx
 3eb:	48 09 ca             	or     rdx,rcx
 3ee:	41 0f be 4e 17       	movsx  ecx,BYTE PTR [r14+0x17]
 3f3:	8d 71 d0             	lea    esi,[rcx-0x30]
 3f6:	40 80 fe 09          	cmp    sil,0x9
 3fa:	0f 86 0e 06 00 00    	jbe    a0e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa0e>
 400:	8d 71 9f             	lea    esi,[rcx-0x61]
 403:	40 80 fe 05          	cmp    sil,0x5
 407:	0f 87 21 06 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 40d:	83 e9 57             	sub    ecx,0x57
 410:	48 c1 e2 04          	shl    rdx,0x4
 414:	48 63 c9             	movsxd rcx,ecx
 417:	48 09 ca             	or     rdx,rcx
 41a:	41 0f be 4e 18       	movsx  ecx,BYTE PTR [r14+0x18]
 41f:	8d 71 d0             	lea    esi,[rcx-0x30]
 422:	40 80 fe 09          	cmp    sil,0x9
 426:	0f 86 b0 06 00 00    	jbe    adc <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xadc>
 42c:	8d 71 9f             	lea    esi,[rcx-0x61]
 42f:	40 80 fe 05          	cmp    sil,0x5
 433:	0f 87 f5 05 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 439:	83 e9 57             	sub    ecx,0x57
 43c:	48 c1 e2 04          	shl    rdx,0x4
 440:	48 63 c9             	movsxd rcx,ecx
 443:	48 09 ca             	or     rdx,rcx
 446:	41 0f be 4e 19       	movsx  ecx,BYTE PTR [r14+0x19]
 44b:	8d 71 d0             	lea    esi,[rcx-0x30]
 44e:	40 80 fe 09          	cmp    sil,0x9
 452:	0f 86 b4 06 00 00    	jbe    b0c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb0c>
 458:	8d 71 9f             	lea    esi,[rcx-0x61]
 45b:	40 80 fe 05          	cmp    sil,0x5
 45f:	0f 87 c9 05 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 465:	83 e9 57             	sub    ecx,0x57
 468:	48 c1 e2 04          	shl    rdx,0x4
 46c:	48 63 c9             	movsxd rcx,ecx
 46f:	48 09 ca             	or     rdx,rcx
 472:	41 0f be 4e 1a       	movsx  ecx,BYTE PTR [r14+0x1a]
 477:	8d 71 d0             	lea    esi,[rcx-0x30]
 47a:	40 80 fe 09          	cmp    sil,0x9
 47e:	0f 86 80 06 00 00    	jbe    b04 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb04>
 484:	8d 71 9f             	lea    esi,[rcx-0x61]
 487:	40 80 fe 05          	cmp    sil,0x5
 48b:	0f 87 9d 05 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 491:	83 e9 57             	sub    ecx,0x57
 494:	48 c1 e2 04          	shl    rdx,0x4
 498:	48 63 c9             	movsxd rcx,ecx
 49b:	48 09 ca             	or     rdx,rcx
 49e:	41 0f be 4e 1b       	movsx  ecx,BYTE PTR [r14+0x1b]
 4a3:	8d 71 d0             	lea    esi,[rcx-0x30]
 4a6:	40 80 fe 09          	cmp    sil,0x9
 4aa:	0f 86 4c 06 00 00    	jbe    afc <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xafc>
 4b0:	8d 71 9f             	lea    esi,[rcx-0x61]
 4b3:	40 80 fe 05          	cmp    sil,0x5
 4b7:	0f 87 71 05 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 4bd:	83 e9 57             	sub    ecx,0x57
 4c0:	48 c1 e2 04          	shl    rdx,0x4
 4c4:	48 63 c9             	movsxd rcx,ecx
 4c7:	48 09 ca             	or     rdx,rcx
 4ca:	41 0f be 4e 1c       	movsx  ecx,BYTE PTR [r14+0x1c]
 4cf:	8d 71 d0             	lea    esi,[rcx-0x30]
 4d2:	40 80 fe 09          	cmp    sil,0x9
 4d6:	0f 86 18 06 00 00    	jbe    af4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xaf4>
 4dc:	8d 71 9f             	lea    esi,[rcx-0x61]
 4df:	40 80 fe 05          	cmp    sil,0x5
 4e3:	0f 87 45 05 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 4e9:	83 e9 57             	sub    ecx,0x57
 4ec:	48 c1 e2 04          	shl    rdx,0x4
 4f0:	48 63 c9             	movsxd rcx,ecx
 4f3:	48 09 ca             	or     rdx,rcx
 4f6:	41 0f be 4e 1d       	movsx  ecx,BYTE PTR [r14+0x1d]
 4fb:	8d 71 d0             	lea    esi,[rcx-0x30]
 4fe:	40 80 fe 09          	cmp    sil,0x9
 502:	0f 86 e4 05 00 00    	jbe    aec <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xaec>
 508:	8d 71 9f             	lea    esi,[rcx-0x61]
 50b:	40 80 fe 05          	cmp    sil,0x5
 50f:	0f 87 19 05 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 515:	83 e9 57             	sub    ecx,0x57
 518:	48 c1 e2 04          	shl    rdx,0x4
 51c:	48 63 c9             	movsxd rcx,ecx
 51f:	48 09 ca             	or     rdx,rcx
 522:	41 0f be 4e 1e       	movsx  ecx,BYTE PTR [r14+0x1e]
 527:	8d 71 d0             	lea    esi,[rcx-0x30]
 52a:	40 80 fe 09          	cmp    sil,0x9
 52e:	0f 86 b0 05 00 00    	jbe    ae4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xae4>
 534:	8d 71 9f             	lea    esi,[rcx-0x61]
 537:	40 80 fe 05          	cmp    sil,0x5
 53b:	0f 87 ed 04 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 541:	83 e9 57             	sub    ecx,0x57
 544:	48 c1 e2 04          	shl    rdx,0x4
 548:	48 63 c9             	movsxd rcx,ecx
 54b:	48 09 ca             	or     rdx,rcx
 54e:	41 0f be 4e 1f       	movsx  ecx,BYTE PTR [r14+0x1f]
 553:	8d 71 d0             	lea    esi,[rcx-0x30]
 556:	40 80 fe 09          	cmp    sil,0x9
 55a:	0f 86 bc 05 00 00    	jbe    b1c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb1c>
 560:	8d 71 9f             	lea    esi,[rcx-0x61]
 563:	40 80 fe 05          	cmp    sil,0x5
 567:	0f 87 c1 04 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 56d:	83 e9 57             	sub    ecx,0x57
 570:	48 c1 e2 04          	shl    rdx,0x4
 574:	48 63 c9             	movsxd rcx,ecx
 577:	48 09 ca             	or     rdx,rcx
 57a:	41 0f be 4e 20       	movsx  ecx,BYTE PTR [r14+0x20]
 57f:	8d 71 d0             	lea    esi,[rcx-0x30]
 582:	40 80 fe 09          	cmp    sil,0x9
 586:	0f 86 88 05 00 00    	jbe    b14 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb14>
 58c:	8d 71 9f             	lea    esi,[rcx-0x61]
 58f:	40 80 fe 05          	cmp    sil,0x5
 593:	0f 87 95 04 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 599:	83 e9 57             	sub    ecx,0x57
 59c:	48 c1 e2 04          	shl    rdx,0x4
 5a0:	48 63 c9             	movsxd rcx,ecx
 5a3:	48 09 ca             	or     rdx,rcx
 5a6:	41 0f be 4e 21       	movsx  ecx,BYTE PTR [r14+0x21]
 5ab:	8d 71 d0             	lea    esi,[rcx-0x30]
 5ae:	40 80 fe 09          	cmp    sil,0x9
 5b2:	0f 86 b4 05 00 00    	jbe    b6c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb6c>
 5b8:	8d 71 9f             	lea    esi,[rcx-0x61]
 5bb:	40 80 fe 05          	cmp    sil,0x5
 5bf:	0f 87 69 04 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 5c5:	83 e9 57             	sub    ecx,0x57
 5c8:	48 c1 e2 04          	shl    rdx,0x4
 5cc:	48 63 c9             	movsxd rcx,ecx
 5cf:	48 09 ca             	or     rdx,rcx
 5d2:	41 0f be 4e 22       	movsx  ecx,BYTE PTR [r14+0x22]
 5d7:	8d 71 d0             	lea    esi,[rcx-0x30]
 5da:	40 80 fe 09          	cmp    sil,0x9
 5de:	0f 86 80 05 00 00    	jbe    b64 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb64>
 5e4:	8d 71 9f             	lea    esi,[rcx-0x61]
 5e7:	40 80 fe 05          	cmp    sil,0x5
 5eb:	0f 87 3d 04 00 00    	ja     a2e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa2e>
 5f1:	83 e9 57             	sub    ecx,0x57
 5f4:	48 c1 e2 04          	shl    rdx,0x4
 5f8:	48 63 c9             	movsxd rcx,ecx
 5fb:	48 09 ca             	or     rdx,rcx
 5fe:	b9 01 00 00 00       	mov    ecx,0x1
 603:	48 89 14 24          	mov    QWORD PTR [rsp],rdx
 607:	41 0f be 56 24       	movsx  edx,BYTE PTR [r14+0x24]
 60c:	8d 72 d0             	lea    esi,[rdx-0x30]
 60f:	40 80 fe 09          	cmp    sil,0x9
 613:	0f 86 dd 03 00 00    	jbe    9f6 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9f6>
 619:	8d 72 9f             	lea    esi,[rdx-0x61]
 61c:	40 80 fe 05          	cmp    sil,0x5
 620:	0f 87 c9 03 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 626:	83 ea 57             	sub    edx,0x57
 629:	41 0f be 76 25       	movsx  esi,BYTE PTR [r14+0x25]
 62e:	48 63 d2             	movsxd rdx,edx
 631:	8d 7e d0             	lea    edi,[rsi-0x30]
 634:	40 80 ff 09          	cmp    dil,0x9
 638:	0f 86 c8 03 00 00    	jbe    a06 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa06>
 63e:	8d 7e 9f             	lea    edi,[rsi-0x61]
 641:	40 80 ff 05          	cmp    dil,0x5
 645:	0f 87 a4 03 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 64b:	83 ee 57             	sub    esi,0x57
 64e:	48 c1 e2 04          	shl    rdx,0x4
 652:	48 63 f6             	movsxd rsi,esi
 655:	48 09 f2             	or     rdx,rsi
 658:	41 0f be 76 26       	movsx  esi,BYTE PTR [r14+0x26]
 65d:	8d 7e d0             	lea    edi,[rsi-0x30]
 660:	40 80 ff 09          	cmp    dil,0x9
 664:	0f 86 94 03 00 00    	jbe    9fe <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9fe>
 66a:	8d 7e 9f             	lea    edi,[rsi-0x61]
 66d:	40 80 ff 05          	cmp    dil,0x5
 671:	0f 87 78 03 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 677:	83 ee 57             	sub    esi,0x57
 67a:	48 c1 e2 04          	shl    rdx,0x4
 67e:	48 63 f6             	movsxd rsi,esi
 681:	48 09 f2             	or     rdx,rsi
 684:	41 0f be 76 27       	movsx  esi,BYTE PTR [r14+0x27]
 689:	8d 7e d0             	lea    edi,[rsi-0x30]
 68c:	40 80 ff 09          	cmp    dil,0x9
 690:	0f 86 51 03 00 00    	jbe    9e7 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9e7>
 696:	8d 7e 9f             	lea    edi,[rsi-0x61]
 699:	40 80 ff 05          	cmp    dil,0x5
 69d:	0f 87 4c 03 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 6a3:	83 ee 57             	sub    esi,0x57
 6a6:	48 c1 e2 04          	shl    rdx,0x4
 6aa:	48 63 f6             	movsxd rsi,esi
 6ad:	48 09 f2             	or     rdx,rsi
 6b0:	41 0f be 76 28       	movsx  esi,BYTE PTR [r14+0x28]
 6b5:	8d 7e d0             	lea    edi,[rsi-0x30]
 6b8:	40 80 ff 09          	cmp    dil,0x9
 6bc:	0f 86 1d 03 00 00    	jbe    9df <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9df>
 6c2:	8d 7e 9f             	lea    edi,[rsi-0x61]
 6c5:	40 80 ff 05          	cmp    dil,0x5
 6c9:	0f 87 20 03 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 6cf:	83 ee 57             	sub    esi,0x57
 6d2:	48 c1 e2 04          	shl    rdx,0x4
 6d6:	48 63 f6             	movsxd rsi,esi
 6d9:	48 09 f2             	or     rdx,rsi
 6dc:	41 0f be 76 29       	movsx  esi,BYTE PTR [r14+0x29]
 6e1:	8d 7e d0             	lea    edi,[rsi-0x30]
 6e4:	40 80 ff 09          	cmp    dil,0x9
 6e8:	0f 86 be 03 00 00    	jbe    aac <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xaac>
 6ee:	8d 7e 9f             	lea    edi,[rsi-0x61]
 6f1:	40 80 ff 05          	cmp    dil,0x5
 6f5:	0f 87 f4 02 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 6fb:	83 ee 57             	sub    esi,0x57
 6fe:	48 c1 e2 04          	shl    rdx,0x4
 702:	48 63 f6             	movsxd rsi,esi
 705:	48 09 f2             	or     rdx,rsi
 708:	41 0f be 76 2a       	movsx  esi,BYTE PTR [r14+0x2a]
 70d:	8d 7e d0             	lea    edi,[rsi-0x30]
 710:	40 80 ff 09          	cmp    dil,0x9
 714:	0f 86 8a 03 00 00    	jbe    aa4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xaa4>
 71a:	8d 7e 9f             	lea    edi,[rsi-0x61]
 71d:	40 80 ff 05          	cmp    dil,0x5
 721:	0f 87 c8 02 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 727:	83 ee 57             	sub    esi,0x57
 72a:	48 c1 e2 04          	shl    rdx,0x4
 72e:	48 63 f6             	movsxd rsi,esi
 731:	48 09 f2             	or     rdx,rsi
 734:	41 0f be 76 2b       	movsx  esi,BYTE PTR [r14+0x2b]
 739:	8d 7e d0             	lea    edi,[rsi-0x30]
 73c:	40 80 ff 09          	cmp    dil,0x9
 740:	0f 86 56 03 00 00    	jbe    a9c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa9c>
 746:	8d 7e 9f             	lea    edi,[rsi-0x61]
 749:	40 80 ff 05          	cmp    dil,0x5
 74d:	0f 87 9c 02 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 753:	83 ee 57             	sub    esi,0x57
 756:	48 c1 e2 04          	shl    rdx,0x4
 75a:	48 63 f6             	movsxd rsi,esi
 75d:	48 09 f2             	or     rdx,rsi
 760:	41 0f be 76 2c       	movsx  esi,BYTE PTR [r14+0x2c]
 765:	8d 7e d0             	lea    edi,[rsi-0x30]
 768:	40 80 ff 09          	cmp    dil,0x9
 76c:	0f 86 22 03 00 00    	jbe    a94 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa94>
 772:	8d 7e 9f             	lea    edi,[rsi-0x61]
 775:	40 80 ff 05          	cmp    dil,0x5
 779:	0f 87 70 02 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 77f:	83 ee 57             	sub    esi,0x57
 782:	48 c1 e2 04          	shl    rdx,0x4
 786:	48 63 f6             	movsxd rsi,esi
 789:	48 09 f2             	or     rdx,rsi
 78c:	41 0f be 76 2d       	movsx  esi,BYTE PTR [r14+0x2d]
 791:	8d 7e d0             	lea    edi,[rsi-0x30]
 794:	40 80 ff 09          	cmp    dil,0x9
 798:	0f 86 ee 02 00 00    	jbe    a8c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa8c>
 79e:	8d 7e 9f             	lea    edi,[rsi-0x61]
 7a1:	40 80 ff 05          	cmp    dil,0x5
 7a5:	0f 87 44 02 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 7ab:	83 ee 57             	sub    esi,0x57
 7ae:	48 c1 e2 04          	shl    rdx,0x4
 7b2:	48 63 f6             	movsxd rsi,esi
 7b5:	48 09 f2             	or     rdx,rsi
 7b8:	41 0f be 76 2e       	movsx  esi,BYTE PTR [r14+0x2e]
 7bd:	8d 7e d0             	lea    edi,[rsi-0x30]
 7c0:	40 80 ff 09          	cmp    dil,0x9
 7c4:	0f 86 ba 02 00 00    	jbe    a84 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa84>
 7ca:	8d 7e 9f             	lea    edi,[rsi-0x61]
 7cd:	40 80 ff 05          	cmp    dil,0x5
 7d1:	0f 87 18 02 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 7d7:	83 ee 57             	sub    esi,0x57
 7da:	48 c1 e2 04          	shl    rdx,0x4
 7de:	48 63 f6             	movsxd rsi,esi
 7e1:	48 09 f2             	or     rdx,rsi
 7e4:	41 0f be 76 2f       	movsx  esi,BYTE PTR [r14+0x2f]
 7e9:	8d 7e d0             	lea    edi,[rsi-0x30]
 7ec:	40 80 ff 09          	cmp    dil,0x9
 7f0:	0f 86 86 02 00 00    	jbe    a7c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa7c>
 7f6:	8d 7e 9f             	lea    edi,[rsi-0x61]
 7f9:	40 80 ff 05          	cmp    dil,0x5
 7fd:	0f 87 ec 01 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 803:	83 ee 57             	sub    esi,0x57
 806:	48 c1 e2 04          	shl    rdx,0x4
 80a:	48 63 f6             	movsxd rsi,esi
 80d:	48 09 f2             	or     rdx,rsi
 810:	41 0f be 76 30       	movsx  esi,BYTE PTR [r14+0x30]
 815:	8d 7e d0             	lea    edi,[rsi-0x30]
 818:	40 80 ff 09          	cmp    dil,0x9
 81c:	0f 86 0a 03 00 00    	jbe    b2c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb2c>
 822:	8d 7e 9f             	lea    edi,[rsi-0x61]
 825:	40 80 ff 05          	cmp    dil,0x5
 829:	0f 87 c0 01 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 82f:	83 ee 57             	sub    esi,0x57
 832:	48 c1 e2 04          	shl    rdx,0x4
 836:	48 63 f6             	movsxd rsi,esi
 839:	48 09 f2             	or     rdx,rsi
 83c:	41 0f be 76 31       	movsx  esi,BYTE PTR [r14+0x31]
 841:	8d 7e d0             	lea    edi,[rsi-0x30]
 844:	40 80 ff 09          	cmp    dil,0x9
 848:	0f 86 0e 03 00 00    	jbe    b5c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb5c>
 84e:	8d 7e 9f             	lea    edi,[rsi-0x61]
 851:	40 80 ff 05          	cmp    dil,0x5
 855:	0f 87 94 01 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 85b:	83 ee 57             	sub    esi,0x57
 85e:	48 c1 e2 04          	shl    rdx,0x4
 862:	48 63 f6             	movsxd rsi,esi
 865:	48 09 f2             	or     rdx,rsi
 868:	41 0f be 76 32       	movsx  esi,BYTE PTR [r14+0x32]
 86d:	8d 7e d0             	lea    edi,[rsi-0x30]
 870:	40 80 ff 09          	cmp    dil,0x9
 874:	0f 86 da 02 00 00    	jbe    b54 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb54>
 87a:	8d 7e 9f             	lea    edi,[rsi-0x61]
 87d:	40 80 ff 05          	cmp    dil,0x5
 881:	0f 87 68 01 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 887:	83 ee 57             	sub    esi,0x57
 88a:	48 c1 e2 04          	shl    rdx,0x4
 88e:	48 63 f6             	movsxd rsi,esi
 891:	48 09 f2             	or     rdx,rsi
 894:	41 0f be 76 33       	movsx  esi,BYTE PTR [r14+0x33]
 899:	8d 7e d0             	lea    edi,[rsi-0x30]
 89c:	40 80 ff 09          	cmp    dil,0x9
 8a0:	0f 86 a6 02 00 00    	jbe    b4c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb4c>
 8a6:	8d 7e 9f             	lea    edi,[rsi-0x61]
 8a9:	40 80 ff 05          	cmp    dil,0x5
 8ad:	0f 87 3c 01 00 00    	ja     9ef <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9ef>
 8b3:	83 ee 57             	sub    esi,0x57
 8b6:	48 c1 e2 04          	shl    rdx,0x4
 8ba:	48 63 f6             	movsxd rsi,esi
 8bd:	48 09 f2             	or     rdx,rsi
 8c0:	49 89 d3             	mov    r11,rdx
 8c3:	ba 01 00 00 00       	mov    edx,0x1
 8c8:	80 7c 24 48 00       	cmp    BYTE PTR [rsp+0x48],0x0
 8cd:	88 54 24 58          	mov    BYTE PTR [rsp+0x58],dl
 8d1:	0f 84 50 f7 ff ff    	je     27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
 8d7:	84 c9                	test   cl,cl
 8d9:	0f 84 48 f7 ff ff    	je     27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
 8df:	4c 0b 14 24          	or     r10,QWORD PTR [rsp]
 8e3:	0f 84 3e f7 ff ff    	je     27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
 8e9:	80 7c 24 58 00       	cmp    BYTE PTR [rsp+0x58],0x0
 8ee:	0f 84 33 f7 ff ff    	je     27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
 8f4:	4d 85 db             	test   r11,r11
 8f7:	0f 84 2a f7 ff ff    	je     27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
 8fd:	41 0f b6 56 35       	movzx  edx,BYTE PTR [r14+0x35]
 902:	8d 4a d0             	lea    ecx,[rdx-0x30]
 905:	80 f9 09             	cmp    cl,0x9
 908:	76 0c                	jbe    916 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x916>
 90a:	83 ea 61             	sub    edx,0x61
 90d:	80 fa 05             	cmp    dl,0x5
 910:	0f 87 11 f7 ff ff    	ja     27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
 916:	41 0f b6 56 36       	movzx  edx,BYTE PTR [r14+0x36]
 91b:	8d 4a d0             	lea    ecx,[rdx-0x30]
 91e:	80 f9 09             	cmp    cl,0x9
 921:	76 0c                	jbe    92f <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x92f>
 923:	83 ea 61             	sub    edx,0x61
 926:	80 fa 05             	cmp    dl,0x5
 929:	0f 87 f8 f6 ff ff    	ja     27 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x27>
 92f:	48 8d 44 24 20       	lea    rax,[rsp+0x20]
 934:	48 8d 54 24 38       	lea    rdx,[rsp+0x38]
 939:	48 8d 7c 24 70       	lea    rdi,[rsp+0x70]
 93e:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 945 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x945>
 945:	c4 e1 f9 6e c0       	vmovq  xmm0,rax
 94a:	48 8d 44 24 60       	lea    rax,[rsp+0x60]
 94f:	48 c7 44 24 38 38 00 	mov    QWORD PTR [rsp+0x38],0x38
 956:	00 00 
 958:	c4 e3 f9 22 c2 01    	vpinsrq xmm0,xmm0,rdx,0x1
 95e:	48 89 c6             	mov    rsi,rax
 961:	ba 02 00 00 00       	mov    edx,0x2
 966:	48 89 44 24 18       	mov    QWORD PTR [rsp+0x18],rax
 96b:	c5 f9 7f 44 24 60    	vmovdqa XMMWORD PTR [rsp+0x60],xmm0
 971:	e8 00 00 00 00       	call   976 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x976>
 976:	80 bc 24 80 00 00 00 	cmp    BYTE PTR [rsp+0x80],0x0
 97d:	00 
 97e:	74 42                	je     9c2 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9c2>
 980:	48 8b 54 24 70       	mov    rdx,QWORD PTR [rsp+0x70]
 985:	48 85 d2             	test   rdx,rdx
 988:	74 38                	je     9c2 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9c2>
 98a:	48 8b 4c 24 78       	mov    rcx,QWORD PTR [rsp+0x78]
 98f:	45 31 e4             	xor    r12d,r12d
 992:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 996:	eb 1c                	jmp    9b4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9b4>
 998:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 99b:	48 ff c1             	inc    rcx
 99e:	8d 7a d0             	lea    edi,[rdx-0x30]
 9a1:	40 80 ff 09          	cmp    dil,0x9
 9a5:	77 1b                	ja     9c2 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x9c2>
 9a7:	4d 6b e4 0a          	imul   r12,r12,0xa
 9ab:	83 ea 30             	sub    edx,0x30
 9ae:	48 63 d2             	movsxd rdx,edx
 9b1:	49 01 d4             	add    r12,rdx
 9b4:	48 39 ce             	cmp    rsi,rcx
 9b7:	75 df                	jne    998 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x998>
 9b9:	4d 85 e4             	test   r12,r12
 9bc:	0f 85 b2 01 00 00    	jne    b74 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb74>
 9c2:	b9 12 00 00 00       	mov    ecx,0x12
 9c7:	31 c0                	xor    eax,eax
 9c9:	4c 89 ef             	mov    rdi,r13
 9cc:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 9ce:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 9d5:	41 c6 45 40 03       	mov    BYTE PTR [r13+0x40],0x3
 9da:	e9 6a f6 ff ff       	jmp    49 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x49>
 9df:	83 ee 30             	sub    esi,0x30
 9e2:	e9 eb fc ff ff       	jmp    6d2 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x6d2>
 9e7:	83 ee 30             	sub    esi,0x30
 9ea:	e9 b7 fc ff ff       	jmp    6a6 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x6a6>
 9ef:	31 d2                	xor    edx,edx
 9f1:	e9 d2 fe ff ff       	jmp    8c8 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x8c8>
 9f6:	83 ea 30             	sub    edx,0x30
 9f9:	e9 2b fc ff ff       	jmp    629 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x629>
 9fe:	83 ee 30             	sub    esi,0x30
 a01:	e9 74 fc ff ff       	jmp    67a <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x67a>
 a06:	83 ee 30             	sub    esi,0x30
 a09:	e9 40 fc ff ff       	jmp    64e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x64e>
 a0e:	83 e9 30             	sub    ecx,0x30
 a11:	e9 fa f9 ff ff       	jmp    410 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x410>
 a16:	83 e9 30             	sub    ecx,0x30
 a19:	e9 c6 f9 ff ff       	jmp    3e4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x3e4>
 a1e:	83 e9 30             	sub    ecx,0x30
 a21:	e9 92 f9 ff ff       	jmp    3b8 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x3b8>
 a26:	83 e9 30             	sub    ecx,0x30
 a29:	e9 5e f9 ff ff       	jmp    38c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x38c>
 a2e:	31 c9                	xor    ecx,ecx
 a30:	e9 d2 fb ff ff       	jmp    607 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x607>
 a35:	83 ea 30             	sub    edx,0x30
 a38:	e9 2a f9 ff ff       	jmp    367 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x367>
 a3d:	83 e9 30             	sub    ecx,0x30
 a40:	e9 08 f7 ff ff       	jmp    14d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x14d>
 a45:	83 e9 30             	sub    ecx,0x30
 a48:	e9 d4 f6 ff ff       	jmp    121 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x121>
 a4d:	83 e9 30             	sub    ecx,0x30
 a50:	e9 a0 f6 ff ff       	jmp    f5 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xf5>
 a55:	83 e9 30             	sub    ecx,0x30
 a58:	e9 6c f6 ff ff       	jmp    c9 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xc9>
 a5d:	31 d2                	xor    edx,edx
 a5f:	e9 df f8 ff ff       	jmp    343 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x343>
 a64:	83 ea 30             	sub    edx,0x30
 a67:	e9 38 f6 ff ff       	jmp    a4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xa4>
 a6c:	83 e9 30             	sub    ecx,0x30
 a6f:	e9 31 f7 ff ff       	jmp    1a5 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x1a5>
 a74:	83 e9 30             	sub    ecx,0x30
 a77:	e9 fd f6 ff ff       	jmp    179 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x179>
 a7c:	83 ee 30             	sub    esi,0x30
 a7f:	e9 82 fd ff ff       	jmp    806 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x806>
 a84:	83 ee 30             	sub    esi,0x30
 a87:	e9 4e fd ff ff       	jmp    7da <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x7da>
 a8c:	83 ee 30             	sub    esi,0x30
 a8f:	e9 1a fd ff ff       	jmp    7ae <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x7ae>
 a94:	83 ee 30             	sub    esi,0x30
 a97:	e9 e6 fc ff ff       	jmp    782 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x782>
 a9c:	83 ee 30             	sub    esi,0x30
 a9f:	e9 b2 fc ff ff       	jmp    756 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x756>
 aa4:	83 ee 30             	sub    esi,0x30
 aa7:	e9 7e fc ff ff       	jmp    72a <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x72a>
 aac:	83 ee 30             	sub    esi,0x30
 aaf:	e9 4a fc ff ff       	jmp    6fe <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x6fe>
 ab4:	83 e9 30             	sub    ecx,0x30
 ab7:	e9 c5 f7 ff ff       	jmp    281 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x281>
 abc:	83 e9 30             	sub    ecx,0x30
 abf:	e9 91 f7 ff ff       	jmp    255 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x255>
 ac4:	83 e9 30             	sub    ecx,0x30
 ac7:	e9 5d f7 ff ff       	jmp    229 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x229>
 acc:	83 e9 30             	sub    ecx,0x30
 acf:	e9 29 f7 ff ff       	jmp    1fd <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x1fd>
 ad4:	83 e9 30             	sub    ecx,0x30
 ad7:	e9 f5 f6 ff ff       	jmp    1d1 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x1d1>
 adc:	83 e9 30             	sub    ecx,0x30
 adf:	e9 58 f9 ff ff       	jmp    43c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x43c>
 ae4:	83 e9 30             	sub    ecx,0x30
 ae7:	e9 58 fa ff ff       	jmp    544 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x544>
 aec:	83 e9 30             	sub    ecx,0x30
 aef:	e9 24 fa ff ff       	jmp    518 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x518>
 af4:	83 e9 30             	sub    ecx,0x30
 af7:	e9 f0 f9 ff ff       	jmp    4ec <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x4ec>
 afc:	83 e9 30             	sub    ecx,0x30
 aff:	e9 bc f9 ff ff       	jmp    4c0 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x4c0>
 b04:	83 e9 30             	sub    ecx,0x30
 b07:	e9 88 f9 ff ff       	jmp    494 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x494>
 b0c:	83 e9 30             	sub    ecx,0x30
 b0f:	e9 54 f9 ff ff       	jmp    468 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x468>
 b14:	83 e9 30             	sub    ecx,0x30
 b17:	e9 80 fa ff ff       	jmp    59c <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x59c>
 b1c:	83 e9 30             	sub    ecx,0x30
 b1f:	e9 4c fa ff ff       	jmp    570 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x570>
 b24:	83 e9 30             	sub    ecx,0x30
 b27:	e9 05 f8 ff ff       	jmp    331 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x331>
 b2c:	83 ee 30             	sub    esi,0x30
 b2f:	e9 fe fc ff ff       	jmp    832 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x832>
 b34:	83 e9 30             	sub    ecx,0x30
 b37:	e9 c9 f7 ff ff       	jmp    305 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x305>
 b3c:	83 e9 30             	sub    ecx,0x30
 b3f:	e9 95 f7 ff ff       	jmp    2d9 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x2d9>
 b44:	83 e9 30             	sub    ecx,0x30
 b47:	e9 61 f7 ff ff       	jmp    2ad <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x2ad>
 b4c:	83 ee 30             	sub    esi,0x30
 b4f:	e9 62 fd ff ff       	jmp    8b6 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x8b6>
 b54:	83 ee 30             	sub    esi,0x30
 b57:	e9 2e fd ff ff       	jmp    88a <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x88a>
 b5c:	83 ee 30             	sub    esi,0x30
 b5f:	e9 fa fc ff ff       	jmp    85e <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x85e>
 b64:	83 e9 30             	sub    ecx,0x30
 b67:	e9 88 fa ff ff       	jmp    5f4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x5f4>
 b6c:	83 e9 30             	sub    ecx,0x30
 b6f:	e9 54 fa ff ff       	jmp    5c8 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x5c8>
 b74:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 b79:	48 8d bc 24 90 00 00 	lea    rdi,[rsp+0x90]
 b80:	00 
 b81:	ba 02 00 00 00       	mov    edx,0x2
 b86:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # b8d <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb8d>
 b8d:	e8 00 00 00 00       	call   b92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xb92>
 b92:	80 bc 24 a0 00 00 00 	cmp    BYTE PTR [rsp+0xa0],0x0
 b99:	00 
 b9a:	0f 84 b8 02 00 00    	je     e58 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe58>
 ba0:	48 8b 94 24 90 00 00 	mov    rdx,QWORD PTR [rsp+0x90]
 ba7:	00 
 ba8:	48 85 d2             	test   rdx,rdx
 bab:	0f 84 a7 02 00 00    	je     e58 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe58>
 bb1:	48 8b 8c 24 98 00 00 	mov    rcx,QWORD PTR [rsp+0x98]
 bb8:	00 
 bb9:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 bbd:	31 d2                	xor    edx,edx
 bbf:	48 89 54 24 10       	mov    QWORD PTR [rsp+0x10],rdx
 bc4:	eb 27                	jmp    bed <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xbed>
 bc6:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 bc9:	48 ff c1             	inc    rcx
 bcc:	8d 7a d0             	lea    edi,[rdx-0x30]
 bcf:	40 80 ff 09          	cmp    dil,0x9
 bd3:	0f 87 7f 02 00 00    	ja     e58 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe58>
 bd9:	48 6b 44 24 10 0a    	imul   rax,QWORD PTR [rsp+0x10],0xa
 bdf:	83 ea 30             	sub    edx,0x30
 be2:	48 63 d2             	movsxd rdx,edx
 be5:	48 01 d0             	add    rax,rdx
 be8:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 bed:	48 39 ce             	cmp    rsi,rcx
 bf0:	75 d4                	jne    bc6 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xbc6>
 bf2:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 bf7:	48 8d 50 9c          	lea    rdx,[rax-0x64]
 bfb:	48 81 fa f3 01 00 00 	cmp    rdx,0x1f3
 c02:	0f 87 50 02 00 00    	ja     e58 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe58>
 c08:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 c0d:	48 8d bc 24 b0 00 00 	lea    rdi,[rsp+0xb0]
 c14:	00 
 c15:	ba 02 00 00 00       	mov    edx,0x2
 c1a:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # c21 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xc21>
 c21:	e8 00 00 00 00       	call   c26 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xc26>
 c26:	80 bc 24 c0 00 00 00 	cmp    BYTE PTR [rsp+0xc0],0x0
 c2d:	00 
 c2e:	0f 84 41 02 00 00    	je     e75 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe75>
 c34:	48 8b 94 24 b0 00 00 	mov    rdx,QWORD PTR [rsp+0xb0]
 c3b:	00 
 c3c:	48 85 d2             	test   rdx,rdx
 c3f:	0f 84 30 02 00 00    	je     e75 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe75>
 c45:	48 8b 8c 24 b8 00 00 	mov    rcx,QWORD PTR [rsp+0xb8]
 c4c:	00 
 c4d:	31 c0                	xor    eax,eax
 c4f:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
 c54:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 c58:	eb 27                	jmp    c81 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xc81>
 c5a:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 c5d:	48 ff c1             	inc    rcx
 c60:	8d 7a d0             	lea    edi,[rdx-0x30]
 c63:	40 80 ff 09          	cmp    dil,0x9
 c67:	0f 87 08 02 00 00    	ja     e75 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe75>
 c6d:	48 6b 44 24 08 0a    	imul   rax,QWORD PTR [rsp+0x8],0xa
 c73:	83 ea 30             	sub    edx,0x30
 c76:	48 63 d2             	movsxd rdx,edx
 c79:	48 01 d0             	add    rax,rdx
 c7c:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
 c81:	48 39 ce             	cmp    rsi,rcx
 c84:	75 d4                	jne    c5a <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xc5a>
 c86:	41 8b 57 18          	mov    edx,DWORD PTR [r15+0x18]
 c8a:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 c8f:	48 39 c2             	cmp    rdx,rax
 c92:	0f 82 dd 01 00 00    	jb     e75 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe75>
 c98:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 c9d:	48 8d bc 24 d0 00 00 	lea    rdi,[rsp+0xd0]
 ca4:	00 
 ca5:	ba 02 00 00 00       	mov    edx,0x2
 caa:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # cb1 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xcb1>
 cb1:	e8 00 00 00 00       	call   cb6 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xcb6>
 cb6:	80 bc 24 e0 00 00 00 	cmp    BYTE PTR [rsp+0xe0],0x0
 cbd:	00 
 cbe:	0f 84 ce 01 00 00    	je     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 cc4:	48 8b b4 24 d0 00 00 	mov    rsi,QWORD PTR [rsp+0xd0]
 ccb:	00 
 ccc:	48 8b 8c 24 d8 00 00 	mov    rcx,QWORD PTR [rsp+0xd8]
 cd3:	00 
 cd4:	48 85 f6             	test   rsi,rsi
 cd7:	0f 84 b5 01 00 00    	je     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 cdd:	48 01 ce             	add    rsi,rcx
 ce0:	31 db                	xor    ebx,ebx
 ce2:	eb 20                	jmp    d04 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xd04>
 ce4:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 ce7:	48 ff c1             	inc    rcx
 cea:	8d 7a d0             	lea    edi,[rdx-0x30]
 ced:	40 80 ff 09          	cmp    dil,0x9
 cf1:	0f 87 9b 01 00 00    	ja     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 cf7:	48 6b db 0a          	imul   rbx,rbx,0xa
 cfb:	83 ea 30             	sub    edx,0x30
 cfe:	48 63 d2             	movsxd rdx,edx
 d01:	48 01 d3             	add    rbx,rdx
 d04:	48 39 f1             	cmp    rcx,rsi
 d07:	75 db                	jne    ce4 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xce4>
 d09:	41 8b 57 0c          	mov    edx,DWORD PTR [r15+0xc]
 d0d:	48 39 da             	cmp    rdx,rbx
 d10:	0f 82 7c 01 00 00    	jb     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 d16:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 d1b:	48 8d bc 24 f0 00 00 	lea    rdi,[rsp+0xf0]
 d22:	00 
 d23:	ba 02 00 00 00       	mov    edx,0x2
 d28:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # d2f <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xd2f>
 d2f:	e8 00 00 00 00       	call   d34 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xd34>
 d34:	80 bc 24 00 01 00 00 	cmp    BYTE PTR [rsp+0x100],0x0
 d3b:	00 
 d3c:	0f 84 50 01 00 00    	je     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 d42:	48 8b 94 24 f0 00 00 	mov    rdx,QWORD PTR [rsp+0xf0]
 d49:	00 
 d4a:	48 8b 8c 24 f8 00 00 	mov    rcx,QWORD PTR [rsp+0xf8]
 d51:	00 
 d52:	48 85 d2             	test   rdx,rdx
 d55:	0f 84 37 01 00 00    	je     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 d5b:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
 d5f:	45 31 ff             	xor    r15d,r15d
 d62:	eb 21                	jmp    d85 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xd85>
 d64:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 d67:	48 ff c1             	inc    rcx
 d6a:	8d 7a d0             	lea    edi,[rdx-0x30]
 d6d:	40 80 ff 09          	cmp    dil,0x9
 d71:	0f 87 1b 01 00 00    	ja     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 d77:	4d 6b cf 0a          	imul   r9,r15,0xa
 d7b:	83 ea 30             	sub    edx,0x30
 d7e:	48 63 d2             	movsxd rdx,edx
 d81:	4d 8d 3c 11          	lea    r15,[r9+rdx*1]
 d85:	48 39 f1             	cmp    rcx,rsi
 d88:	75 da                	jne    d64 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xd64>
 d8a:	49 83 ff 03          	cmp    r15,0x3
 d8e:	0f 87 fe 00 00 00    	ja     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 d94:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
 d99:	48 8d bc 24 10 01 00 	lea    rdi,[rsp+0x110]
 da0:	00 
 da1:	ba 04 00 00 00       	mov    edx,0x4
 da6:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # dad <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xdad>
 dad:	e8 00 00 00 00       	call   db2 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xdb2>
 db2:	80 bc 24 20 01 00 00 	cmp    BYTE PTR [rsp+0x120],0x0
 db9:	00 
 dba:	0f 84 d2 00 00 00    	je     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 dc0:	48 8b 54 24 38       	mov    rdx,QWORD PTR [rsp+0x38]
 dc5:	48 8b 7c 24 20       	mov    rdi,QWORD PTR [rsp+0x20]
 dca:	48 83 c9 ff          	or     rcx,0xffffffffffffffff
 dce:	4c 89 f6             	mov    rsi,r14
 dd1:	e8 00 00 00 00       	call   dd6 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xdd6>
 dd6:	48 89 c1             	mov    rcx,rax
 dd9:	48 85 c0             	test   rax,rax
 ddc:	0f 84 b0 00 00 00    	je     e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 de2:	80 3a 2f             	cmp    BYTE PTR [rdx],0x2f
 de5:	0f 85 a7 00 00 00    	jne    e92 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0xe92>
 deb:	c5 fa 7e 0c 24       	vmovq  xmm1,QWORD PTR [rsp]
 df0:	48 8b 84 24 10 01 00 	mov    rax,QWORD PTR [rsp+0x110]
 df7:	00 
 df8:	c5 fa 7e 54 24 08    	vmovq  xmm2,QWORD PTR [rsp+0x8]
 dfe:	49 89 4d 30          	mov    QWORD PTR [r13+0x30],rcx
 e02:	c5 fa 7e 5c 24 10    	vmovq  xmm3,QWORD PTR [rsp+0x10]
 e08:	49 89 55 38          	mov    QWORD PTR [r13+0x38],rdx
 e0c:	66 41 c7 45 40 00 01 	mov    WORD PTR [r13+0x40],0x100
 e13:	49 89 45 20          	mov    QWORD PTR [r13+0x20],rax
 e17:	48 8b 84 24 18 01 00 	mov    rax,QWORD PTR [rsp+0x118]
 e1e:	00 
 e1f:	c4 c3 f1 22 c4 01    	vpinsrq xmm0,xmm1,r12,0x1
 e25:	c4 c1 7a 7f 45 00    	vmovdqu XMMWORD PTR [r13+0x0],xmm0
 e2b:	c4 e3 e9 22 c3 01    	vpinsrq xmm0,xmm2,rbx,0x1
 e31:	62 f2 7e 08 35 c0    	vpmovqd xmm0,xmm0
 e37:	c4 c1 79 d6 45 10    	vmovq  QWORD PTR [r13+0x10],xmm0
 e3d:	c4 c3 e1 22 c7 01    	vpinsrq xmm0,xmm3,r15,0x1
 e43:	62 f2 7e 08 34 c0    	vpmovqw xmm0,xmm0
 e49:	49 89 45 28          	mov    QWORD PTR [r13+0x28],rax
 e4d:	c4 c1 79 7e 45 18    	vmovd  DWORD PTR [r13+0x18],xmm0
 e53:	e9 f1 f1 ff ff       	jmp    49 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x49>
 e58:	b9 12 00 00 00       	mov    ecx,0x12
 e5d:	31 c0                	xor    eax,eax
 e5f:	4c 89 ef             	mov    rdi,r13
 e62:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 e64:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 e6b:	41 c6 45 40 04       	mov    BYTE PTR [r13+0x40],0x4
 e70:	e9 d4 f1 ff ff       	jmp    49 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x49>
 e75:	b9 12 00 00 00       	mov    ecx,0x12
 e7a:	31 c0                	xor    eax,eax
 e7c:	4c 89 ef             	mov    rdi,r13
 e7f:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 e81:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 e88:	41 c6 45 40 05       	mov    BYTE PTR [r13+0x40],0x5
 e8d:	e9 b7 f1 ff ff       	jmp    49 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x49>
 e92:	b9 12 00 00 00       	mov    ecx,0x12
 e97:	31 c0                	xor    eax,eax
 e99:	4c 89 ef             	mov    rdi,r13
 e9c:	f3 ab                	rep stos DWORD PTR es:[rdi],eax
 e9e:	66 41 c7 45 18 c8 00 	mov    WORD PTR [r13+0x18],0xc8
 ea5:	41 c6 45 40 06       	mov    BYTE PTR [r13+0x40],0x6
 eaa:	e9 9a f1 ff ff       	jmp    49 <hotpath::episode21::(anonymous namespace)::ParseWireSpanLine(std::basic_string_view<char, std::char_traits<char> >, hotpath::episode21::TelemetryPolicyDefaults const&)+0x49>

Disassembly of section .text.unlikely._ZNK7hotpath9episode2112_GLOBAL__N_124ProductionSpanWireParser12ParseOrThrowESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]>:
   0:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 7 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x7>
   7:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xe>
   e:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 15 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x15>
  15:	48 89 df             	mov    rdi,rbx
  18:	48 89 03             	mov    QWORD PTR [rbx],rax
  1b:	44 88 63 10          	mov    BYTE PTR [rbx+0x10],r12b
  1f:	e8 00 00 00 00       	call   24 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x24>
  24:	48 89 df             	mov    rdi,rbx
  27:	c5 f8 77             	vzeroupper
  2a:	e8 00 00 00 00       	call   2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x2f>
  2f:	4c 89 e7             	mov    rdi,r12
  32:	e8 00 00 00 00       	call   37 <.LC8+0x24>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_124ProductionSpanWireParser12ParseOrThrowESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	48 81 ec 88 01 00 00 	sub    rsp,0x188
  18:	4c 8b 66 08          	mov    r12,QWORD PTR [rsi+0x8]
  1c:	48 89 54 24 30       	mov    QWORD PTR [rsp+0x30],rdx
  21:	48 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],rcx
  26:	48 83 fa 3f          	cmp    rdx,0x3f
  2a:	77 44                	ja     70 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x70>
  2c:	b8 02 00 00 00       	mov    eax,0x2
  31:	bf 18 00 00 00       	mov    edi,0x18
  36:	88 84 24 70 01 00 00 	mov    BYTE PTR [rsp+0x170],al
  3d:	e8 00 00 00 00       	call   42 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x42>
  42:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 49 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x49>
  49:	44 0f b6 a4 24 70 01 	movzx  r12d,BYTE PTR [rsp+0x170]
  50:	00 00 
  52:	48 89 c7             	mov    rdi,rax
  55:	48 89 c3             	mov    rbx,rax
  58:	e8 00 00 00 00       	call   5d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x5d>
  5d:	e9 00 00 00 00       	jmp    62 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x62>
  62:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
  69:	00 00 00 00 
  6d:	0f 1f 00             	nop    DWORD PTR [rax]
  70:	66 81 39 30 30       	cmp    WORD PTR [rcx],0x3030
  75:	49 89 cd             	mov    r13,rcx
  78:	75 b2                	jne    2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
  7a:	80 79 02 2d          	cmp    BYTE PTR [rcx+0x2],0x2d
  7e:	75 ac                	jne    2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
  80:	80 79 23 2d          	cmp    BYTE PTR [rcx+0x23],0x2d
  84:	75 a6                	jne    2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
  86:	80 79 34 2d          	cmp    BYTE PTR [rcx+0x34],0x2d
  8a:	75 a0                	jne    2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
  8c:	80 79 37 7c          	cmp    BYTE PTR [rcx+0x37],0x7c
  90:	75 9a                	jne    2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
  92:	0f be 41 03          	movsx  eax,BYTE PTR [rcx+0x3]
  96:	48 89 fb             	mov    rbx,rdi
  99:	8d 50 d0             	lea    edx,[rax-0x30]
  9c:	80 fa 09             	cmp    dl,0x9
  9f:	0f 86 bb 0c 00 00    	jbe    d60 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd60>
  a5:	8d 50 9f             	lea    edx,[rax-0x61]
  a8:	80 fa 05             	cmp    dl,0x5
  ab:	0f 87 a8 0c 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
  b1:	83 e8 57             	sub    eax,0x57
  b4:	41 0f be 55 04       	movsx  edx,BYTE PTR [r13+0x4]
  b9:	48 98                	cdqe
  bb:	8d 4a d0             	lea    ecx,[rdx-0x30]
  be:	80 f9 09             	cmp    cl,0x9
  c1:	0f 86 8a 0c 00 00    	jbe    d51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd51>
  c7:	8d 4a 9f             	lea    ecx,[rdx-0x61]
  ca:	80 f9 05             	cmp    cl,0x5
  cd:	0f 87 86 0c 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
  d3:	83 ea 57             	sub    edx,0x57
  d6:	48 c1 e0 04          	shl    rax,0x4
  da:	48 63 d2             	movsxd rdx,edx
  dd:	48 09 d0             	or     rax,rdx
  e0:	41 0f be 55 05       	movsx  edx,BYTE PTR [r13+0x5]
  e5:	8d 4a d0             	lea    ecx,[rdx-0x30]
  e8:	80 f9 09             	cmp    cl,0x9
  eb:	0f 86 58 0c 00 00    	jbe    d49 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd49>
  f1:	8d 4a 9f             	lea    ecx,[rdx-0x61]
  f4:	80 f9 05             	cmp    cl,0x5
  f7:	0f 87 5c 0c 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
  fd:	83 ea 57             	sub    edx,0x57
 100:	48 c1 e0 04          	shl    rax,0x4
 104:	48 63 d2             	movsxd rdx,edx
 107:	48 09 d0             	or     rax,rdx
 10a:	41 0f be 55 06       	movsx  edx,BYTE PTR [r13+0x6]
 10f:	8d 4a d0             	lea    ecx,[rdx-0x30]
 112:	80 f9 09             	cmp    cl,0x9
 115:	0f 86 26 0c 00 00    	jbe    d41 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd41>
 11b:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 11e:	80 f9 05             	cmp    cl,0x5
 121:	0f 87 32 0c 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 127:	83 ea 57             	sub    edx,0x57
 12a:	48 c1 e0 04          	shl    rax,0x4
 12e:	48 63 d2             	movsxd rdx,edx
 131:	48 09 d0             	or     rax,rdx
 134:	41 0f be 55 07       	movsx  edx,BYTE PTR [r13+0x7]
 139:	8d 4a d0             	lea    ecx,[rdx-0x30]
 13c:	80 f9 09             	cmp    cl,0x9
 13f:	0f 86 f4 0b 00 00    	jbe    d39 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd39>
 145:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 148:	80 f9 05             	cmp    cl,0x5
 14b:	0f 87 08 0c 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 151:	83 ea 57             	sub    edx,0x57
 154:	48 c1 e0 04          	shl    rax,0x4
 158:	48 63 d2             	movsxd rdx,edx
 15b:	48 09 d0             	or     rax,rdx
 15e:	41 0f be 55 08       	movsx  edx,BYTE PTR [r13+0x8]
 163:	8d 4a d0             	lea    ecx,[rdx-0x30]
 166:	80 f9 09             	cmp    cl,0x9
 169:	0f 86 61 0c 00 00    	jbe    dd0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdd0>
 16f:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 172:	80 f9 05             	cmp    cl,0x5
 175:	0f 87 de 0b 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 17b:	83 ea 57             	sub    edx,0x57
 17e:	48 c1 e0 04          	shl    rax,0x4
 182:	48 63 d2             	movsxd rdx,edx
 185:	48 09 d0             	or     rax,rdx
 188:	41 0f be 55 09       	movsx  edx,BYTE PTR [r13+0x9]
 18d:	8d 4a d0             	lea    ecx,[rdx-0x30]
 190:	80 f9 09             	cmp    cl,0x9
 193:	0f 86 2f 0c 00 00    	jbe    dc8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdc8>
 199:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 19c:	80 f9 05             	cmp    cl,0x5
 19f:	0f 87 b4 0b 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 1a5:	83 ea 57             	sub    edx,0x57
 1a8:	48 c1 e0 04          	shl    rax,0x4
 1ac:	48 63 d2             	movsxd rdx,edx
 1af:	48 09 d0             	or     rax,rdx
 1b2:	41 0f be 55 0a       	movsx  edx,BYTE PTR [r13+0xa]
 1b7:	8d 4a d0             	lea    ecx,[rdx-0x30]
 1ba:	80 f9 09             	cmp    cl,0x9
 1bd:	0f 86 fd 0b 00 00    	jbe    dc0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdc0>
 1c3:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 1c6:	80 f9 05             	cmp    cl,0x5
 1c9:	0f 87 8a 0b 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 1cf:	83 ea 57             	sub    edx,0x57
 1d2:	48 c1 e0 04          	shl    rax,0x4
 1d6:	48 63 d2             	movsxd rdx,edx
 1d9:	48 09 d0             	or     rax,rdx
 1dc:	41 0f be 55 0b       	movsx  edx,BYTE PTR [r13+0xb]
 1e1:	8d 4a d0             	lea    ecx,[rdx-0x30]
 1e4:	80 f9 09             	cmp    cl,0x9
 1e7:	0f 86 cb 0b 00 00    	jbe    db8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdb8>
 1ed:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 1f0:	80 f9 05             	cmp    cl,0x5
 1f3:	0f 87 60 0b 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 1f9:	83 ea 57             	sub    edx,0x57
 1fc:	48 c1 e0 04          	shl    rax,0x4
 200:	48 63 d2             	movsxd rdx,edx
 203:	48 09 d0             	or     rax,rdx
 206:	41 0f be 55 0c       	movsx  edx,BYTE PTR [r13+0xc]
 20b:	8d 4a d0             	lea    ecx,[rdx-0x30]
 20e:	80 f9 09             	cmp    cl,0x9
 211:	0f 86 99 0b 00 00    	jbe    db0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdb0>
 217:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 21a:	80 f9 05             	cmp    cl,0x5
 21d:	0f 87 36 0b 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 223:	83 ea 57             	sub    edx,0x57
 226:	48 c1 e0 04          	shl    rax,0x4
 22a:	48 63 d2             	movsxd rdx,edx
 22d:	48 09 d0             	or     rax,rdx
 230:	41 0f be 55 0d       	movsx  edx,BYTE PTR [r13+0xd]
 235:	8d 4a d0             	lea    ecx,[rdx-0x30]
 238:	80 f9 09             	cmp    cl,0x9
 23b:	0f 86 67 0b 00 00    	jbe    da8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xda8>
 241:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 244:	80 f9 05             	cmp    cl,0x5
 247:	0f 87 0c 0b 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 24d:	83 ea 57             	sub    edx,0x57
 250:	48 c1 e0 04          	shl    rax,0x4
 254:	48 63 d2             	movsxd rdx,edx
 257:	48 09 d0             	or     rax,rdx
 25a:	41 0f be 55 0e       	movsx  edx,BYTE PTR [r13+0xe]
 25f:	8d 4a d0             	lea    ecx,[rdx-0x30]
 262:	80 f9 09             	cmp    cl,0x9
 265:	0f 86 35 0b 00 00    	jbe    da0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xda0>
 26b:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 26e:	80 f9 05             	cmp    cl,0x5
 271:	0f 87 e2 0a 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 277:	83 ea 57             	sub    edx,0x57
 27a:	48 c1 e0 04          	shl    rax,0x4
 27e:	48 63 d2             	movsxd rdx,edx
 281:	48 09 d0             	or     rax,rdx
 284:	41 0f be 55 0f       	movsx  edx,BYTE PTR [r13+0xf]
 289:	8d 4a d0             	lea    ecx,[rdx-0x30]
 28c:	80 f9 09             	cmp    cl,0x9
 28f:	0f 86 9b 0b 00 00    	jbe    e30 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe30>
 295:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 298:	80 f9 05             	cmp    cl,0x5
 29b:	0f 87 b8 0a 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 2a1:	83 ea 57             	sub    edx,0x57
 2a4:	48 c1 e0 04          	shl    rax,0x4
 2a8:	48 63 d2             	movsxd rdx,edx
 2ab:	48 09 d0             	or     rax,rdx
 2ae:	41 0f be 55 10       	movsx  edx,BYTE PTR [r13+0x10]
 2b3:	8d 4a d0             	lea    ecx,[rdx-0x30]
 2b6:	80 f9 09             	cmp    cl,0x9
 2b9:	0f 86 69 0b 00 00    	jbe    e28 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe28>
 2bf:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 2c2:	80 f9 05             	cmp    cl,0x5
 2c5:	0f 87 8e 0a 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 2cb:	83 ea 57             	sub    edx,0x57
 2ce:	48 c1 e0 04          	shl    rax,0x4
 2d2:	48 63 d2             	movsxd rdx,edx
 2d5:	48 09 d0             	or     rax,rdx
 2d8:	41 0f be 55 11       	movsx  edx,BYTE PTR [r13+0x11]
 2dd:	8d 4a d0             	lea    ecx,[rdx-0x30]
 2e0:	80 f9 09             	cmp    cl,0x9
 2e3:	0f 86 37 0b 00 00    	jbe    e20 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe20>
 2e9:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 2ec:	80 f9 05             	cmp    cl,0x5
 2ef:	0f 87 64 0a 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 2f5:	83 ea 57             	sub    edx,0x57
 2f8:	48 c1 e0 04          	shl    rax,0x4
 2fc:	48 63 d2             	movsxd rdx,edx
 2ff:	48 09 d0             	or     rax,rdx
 302:	41 0f be 55 12       	movsx  edx,BYTE PTR [r13+0x12]
 307:	8d 4a d0             	lea    ecx,[rdx-0x30]
 30a:	80 f9 09             	cmp    cl,0x9
 30d:	0f 86 fd 0a 00 00    	jbe    e10 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe10>
 313:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 316:	80 f9 05             	cmp    cl,0x5
 319:	0f 87 3a 0a 00 00    	ja     d59 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd59>
 31f:	83 ea 57             	sub    edx,0x57
 322:	48 c1 e0 04          	shl    rax,0x4
 326:	48 63 d2             	movsxd rdx,edx
 329:	48 09 d0             	or     rax,rdx
 32c:	49 89 c0             	mov    r8,rax
 32f:	b8 01 00 00 00       	mov    eax,0x1
 334:	88 44 24 48          	mov    BYTE PTR [rsp+0x48],al
 338:	41 0f be 45 13       	movsx  eax,BYTE PTR [r13+0x13]
 33d:	8d 50 d0             	lea    edx,[rax-0x30]
 340:	80 fa 09             	cmp    dl,0x9
 343:	0f 86 e8 09 00 00    	jbe    d31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd31>
 349:	8d 50 9f             	lea    edx,[rax-0x61]
 34c:	80 fa 05             	cmp    dl,0x5
 34f:	0f 87 d5 09 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 355:	83 e8 57             	sub    eax,0x57
 358:	41 0f be 55 14       	movsx  edx,BYTE PTR [r13+0x14]
 35d:	48 98                	cdqe
 35f:	8d 4a d0             	lea    ecx,[rdx-0x30]
 362:	80 f9 09             	cmp    cl,0x9
 365:	0f 86 b7 09 00 00    	jbe    d22 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd22>
 36b:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 36e:	80 f9 05             	cmp    cl,0x5
 371:	0f 87 b3 09 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 377:	83 ea 57             	sub    edx,0x57
 37a:	48 c1 e0 04          	shl    rax,0x4
 37e:	48 63 d2             	movsxd rdx,edx
 381:	48 09 d0             	or     rax,rdx
 384:	41 0f be 55 15       	movsx  edx,BYTE PTR [r13+0x15]
 389:	8d 4a d0             	lea    ecx,[rdx-0x30]
 38c:	80 f9 09             	cmp    cl,0x9
 38f:	0f 86 85 09 00 00    	jbe    d1a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd1a>
 395:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 398:	80 f9 05             	cmp    cl,0x5
 39b:	0f 87 89 09 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 3a1:	83 ea 57             	sub    edx,0x57
 3a4:	48 c1 e0 04          	shl    rax,0x4
 3a8:	48 63 d2             	movsxd rdx,edx
 3ab:	48 09 d0             	or     rax,rdx
 3ae:	41 0f be 55 16       	movsx  edx,BYTE PTR [r13+0x16]
 3b3:	8d 4a d0             	lea    ecx,[rdx-0x30]
 3b6:	80 f9 09             	cmp    cl,0x9
 3b9:	0f 86 53 09 00 00    	jbe    d12 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd12>
 3bf:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 3c2:	80 f9 05             	cmp    cl,0x5
 3c5:	0f 87 5f 09 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 3cb:	83 ea 57             	sub    edx,0x57
 3ce:	48 c1 e0 04          	shl    rax,0x4
 3d2:	48 63 d2             	movsxd rdx,edx
 3d5:	48 09 d0             	or     rax,rdx
 3d8:	41 0f be 55 17       	movsx  edx,BYTE PTR [r13+0x17]
 3dd:	8d 4a d0             	lea    ecx,[rdx-0x30]
 3e0:	80 f9 09             	cmp    cl,0x9
 3e3:	0f 86 21 09 00 00    	jbe    d0a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd0a>
 3e9:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 3ec:	80 f9 05             	cmp    cl,0x5
 3ef:	0f 87 35 09 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 3f5:	83 ea 57             	sub    edx,0x57
 3f8:	48 c1 e0 04          	shl    rax,0x4
 3fc:	48 63 d2             	movsxd rdx,edx
 3ff:	48 09 d0             	or     rax,rdx
 402:	41 0f be 55 18       	movsx  edx,BYTE PTR [r13+0x18]
 407:	8d 4a d0             	lea    ecx,[rdx-0x30]
 40a:	80 f9 09             	cmp    cl,0x9
 40d:	0f 86 55 09 00 00    	jbe    d68 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd68>
 413:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 416:	80 f9 05             	cmp    cl,0x5
 419:	0f 87 0b 09 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 41f:	83 ea 57             	sub    edx,0x57
 422:	48 c1 e0 04          	shl    rax,0x4
 426:	48 63 d2             	movsxd rdx,edx
 429:	48 09 d0             	or     rax,rdx
 42c:	41 0f be 55 19       	movsx  edx,BYTE PTR [r13+0x19]
 431:	8d 4a d0             	lea    ecx,[rdx-0x30]
 434:	80 f9 09             	cmp    cl,0x9
 437:	0f 86 3b 09 00 00    	jbe    d78 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd78>
 43d:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 440:	80 f9 05             	cmp    cl,0x5
 443:	0f 87 e1 08 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 449:	83 ea 57             	sub    edx,0x57
 44c:	48 c1 e0 04          	shl    rax,0x4
 450:	48 63 d2             	movsxd rdx,edx
 453:	48 09 d0             	or     rax,rdx
 456:	41 0f be 55 1a       	movsx  edx,BYTE PTR [r13+0x1a]
 45b:	8d 4a d0             	lea    ecx,[rdx-0x30]
 45e:	80 f9 09             	cmp    cl,0x9
 461:	0f 86 09 09 00 00    	jbe    d70 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd70>
 467:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 46a:	80 f9 05             	cmp    cl,0x5
 46d:	0f 87 b7 08 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 473:	83 ea 57             	sub    edx,0x57
 476:	48 c1 e0 04          	shl    rax,0x4
 47a:	48 63 d2             	movsxd rdx,edx
 47d:	48 09 d0             	or     rax,rdx
 480:	41 0f be 55 1b       	movsx  edx,BYTE PTR [r13+0x1b]
 485:	8d 4a d0             	lea    ecx,[rdx-0x30]
 488:	80 f9 09             	cmp    cl,0x9
 48b:	0f 86 07 09 00 00    	jbe    d98 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd98>
 491:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 494:	80 f9 05             	cmp    cl,0x5
 497:	0f 87 8d 08 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 49d:	83 ea 57             	sub    edx,0x57
 4a0:	48 c1 e0 04          	shl    rax,0x4
 4a4:	48 63 d2             	movsxd rdx,edx
 4a7:	48 09 d0             	or     rax,rdx
 4aa:	41 0f be 55 1c       	movsx  edx,BYTE PTR [r13+0x1c]
 4af:	8d 4a d0             	lea    ecx,[rdx-0x30]
 4b2:	80 f9 09             	cmp    cl,0x9
 4b5:	0f 86 d5 08 00 00    	jbe    d90 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd90>
 4bb:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 4be:	80 f9 05             	cmp    cl,0x5
 4c1:	0f 87 63 08 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 4c7:	83 ea 57             	sub    edx,0x57
 4ca:	48 c1 e0 04          	shl    rax,0x4
 4ce:	48 63 d2             	movsxd rdx,edx
 4d1:	48 09 d0             	or     rax,rdx
 4d4:	41 0f be 55 1d       	movsx  edx,BYTE PTR [r13+0x1d]
 4d9:	8d 4a d0             	lea    ecx,[rdx-0x30]
 4dc:	80 f9 09             	cmp    cl,0x9
 4df:	0f 86 a3 08 00 00    	jbe    d88 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd88>
 4e5:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 4e8:	80 f9 05             	cmp    cl,0x5
 4eb:	0f 87 39 08 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 4f1:	83 ea 57             	sub    edx,0x57
 4f4:	48 c1 e0 04          	shl    rax,0x4
 4f8:	48 63 d2             	movsxd rdx,edx
 4fb:	48 09 d0             	or     rax,rdx
 4fe:	41 0f be 55 1e       	movsx  edx,BYTE PTR [r13+0x1e]
 503:	8d 4a d0             	lea    ecx,[rdx-0x30]
 506:	80 f9 09             	cmp    cl,0x9
 509:	0f 86 71 08 00 00    	jbe    d80 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd80>
 50f:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 512:	80 f9 05             	cmp    cl,0x5
 515:	0f 87 0f 08 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 51b:	83 ea 57             	sub    edx,0x57
 51e:	48 c1 e0 04          	shl    rax,0x4
 522:	48 63 d2             	movsxd rdx,edx
 525:	48 09 d0             	or     rax,rdx
 528:	41 0f be 55 1f       	movsx  edx,BYTE PTR [r13+0x1f]
 52d:	8d 4a d0             	lea    ecx,[rdx-0x30]
 530:	80 f9 09             	cmp    cl,0x9
 533:	0f 86 2f 09 00 00    	jbe    e68 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe68>
 539:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 53c:	80 f9 05             	cmp    cl,0x5
 53f:	0f 87 e5 07 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 545:	83 ea 57             	sub    edx,0x57
 548:	48 c1 e0 04          	shl    rax,0x4
 54c:	48 63 d2             	movsxd rdx,edx
 54f:	48 09 d0             	or     rax,rdx
 552:	41 0f be 55 20       	movsx  edx,BYTE PTR [r13+0x20]
 557:	8d 4a d0             	lea    ecx,[rdx-0x30]
 55a:	80 f9 09             	cmp    cl,0x9
 55d:	0f 86 fd 08 00 00    	jbe    e60 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe60>
 563:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 566:	80 f9 05             	cmp    cl,0x5
 569:	0f 87 bb 07 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 56f:	83 ea 57             	sub    edx,0x57
 572:	48 c1 e0 04          	shl    rax,0x4
 576:	48 63 d2             	movsxd rdx,edx
 579:	48 09 d0             	or     rax,rdx
 57c:	41 0f be 55 21       	movsx  edx,BYTE PTR [r13+0x21]
 581:	8d 4a d0             	lea    ecx,[rdx-0x30]
 584:	80 f9 09             	cmp    cl,0x9
 587:	0f 86 cb 08 00 00    	jbe    e58 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe58>
 58d:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 590:	80 f9 05             	cmp    cl,0x5
 593:	0f 87 91 07 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 599:	83 ea 57             	sub    edx,0x57
 59c:	48 c1 e0 04          	shl    rax,0x4
 5a0:	48 63 d2             	movsxd rdx,edx
 5a3:	48 09 d0             	or     rax,rdx
 5a6:	41 0f be 55 22       	movsx  edx,BYTE PTR [r13+0x22]
 5ab:	8d 4a d0             	lea    ecx,[rdx-0x30]
 5ae:	80 f9 09             	cmp    cl,0x9
 5b1:	0f 86 99 08 00 00    	jbe    e50 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe50>
 5b7:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 5ba:	80 f9 05             	cmp    cl,0x5
 5bd:	0f 87 67 07 00 00    	ja     d2a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd2a>
 5c3:	83 ea 57             	sub    edx,0x57
 5c6:	48 c1 e0 04          	shl    rax,0x4
 5ca:	48 63 d2             	movsxd rdx,edx
 5cd:	48 09 d0             	or     rax,rdx
 5d0:	ba 01 00 00 00       	mov    edx,0x1
 5d5:	49 89 c6             	mov    r14,rax
 5d8:	41 0f be 45 24       	movsx  eax,BYTE PTR [r13+0x24]
 5dd:	8d 48 d0             	lea    ecx,[rax-0x30]
 5e0:	80 f9 09             	cmp    cl,0x9
 5e3:	0f 86 19 07 00 00    	jbe    d02 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd02>
 5e9:	8d 48 9f             	lea    ecx,[rax-0x61]
 5ec:	80 f9 05             	cmp    cl,0x5
 5ef:	0f 87 06 07 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 5f5:	83 e8 57             	sub    eax,0x57
 5f8:	41 0f be 4d 25       	movsx  ecx,BYTE PTR [r13+0x25]
 5fd:	48 98                	cdqe
 5ff:	8d 71 d0             	lea    esi,[rcx-0x30]
 602:	40 80 fe 09          	cmp    sil,0x9
 606:	0f 86 e7 06 00 00    	jbe    cf3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcf3>
 60c:	8d 71 9f             	lea    esi,[rcx-0x61]
 60f:	40 80 fe 05          	cmp    sil,0x5
 613:	0f 87 e2 06 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 619:	83 e9 57             	sub    ecx,0x57
 61c:	48 c1 e0 04          	shl    rax,0x4
 620:	48 63 c9             	movsxd rcx,ecx
 623:	48 09 c8             	or     rax,rcx
 626:	41 0f be 4d 26       	movsx  ecx,BYTE PTR [r13+0x26]
 62b:	8d 71 d0             	lea    esi,[rcx-0x30]
 62e:	40 80 fe 09          	cmp    sil,0x9
 632:	0f 86 b3 06 00 00    	jbe    ceb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xceb>
 638:	8d 71 9f             	lea    esi,[rcx-0x61]
 63b:	40 80 fe 05          	cmp    sil,0x5
 63f:	0f 87 b6 06 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 645:	83 e9 57             	sub    ecx,0x57
 648:	48 c1 e0 04          	shl    rax,0x4
 64c:	48 63 c9             	movsxd rcx,ecx
 64f:	48 09 c8             	or     rax,rcx
 652:	41 0f be 4d 27       	movsx  ecx,BYTE PTR [r13+0x27]
 657:	8d 71 d0             	lea    esi,[rcx-0x30]
 65a:	40 80 fe 09          	cmp    sil,0x9
 65e:	0f 86 7f 06 00 00    	jbe    ce3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xce3>
 664:	8d 71 9f             	lea    esi,[rcx-0x61]
 667:	40 80 fe 05          	cmp    sil,0x5
 66b:	0f 87 8a 06 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 671:	83 e9 57             	sub    ecx,0x57
 674:	48 c1 e0 04          	shl    rax,0x4
 678:	48 63 c9             	movsxd rcx,ecx
 67b:	48 09 c8             	or     rax,rcx
 67e:	41 0f be 4d 28       	movsx  ecx,BYTE PTR [r13+0x28]
 683:	8d 71 d0             	lea    esi,[rcx-0x30]
 686:	40 80 fe 09          	cmp    sil,0x9
 68a:	0f 86 4b 06 00 00    	jbe    cdb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcdb>
 690:	8d 71 9f             	lea    esi,[rcx-0x61]
 693:	40 80 fe 05          	cmp    sil,0x5
 697:	0f 87 5e 06 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 69d:	83 e9 57             	sub    ecx,0x57
 6a0:	48 c1 e0 04          	shl    rax,0x4
 6a4:	48 63 c9             	movsxd rcx,ecx
 6a7:	48 09 c8             	or     rax,rcx
 6aa:	41 0f be 4d 29       	movsx  ecx,BYTE PTR [r13+0x29]
 6af:	8d 71 d0             	lea    esi,[rcx-0x30]
 6b2:	40 80 fe 09          	cmp    sil,0x9
 6b6:	0f 86 4c 07 00 00    	jbe    e08 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe08>
 6bc:	8d 71 9f             	lea    esi,[rcx-0x61]
 6bf:	40 80 fe 05          	cmp    sil,0x5
 6c3:	0f 87 32 06 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 6c9:	83 e9 57             	sub    ecx,0x57
 6cc:	48 c1 e0 04          	shl    rax,0x4
 6d0:	48 63 c9             	movsxd rcx,ecx
 6d3:	48 09 c8             	or     rax,rcx
 6d6:	41 0f be 4d 2a       	movsx  ecx,BYTE PTR [r13+0x2a]
 6db:	8d 71 d0             	lea    esi,[rcx-0x30]
 6de:	40 80 fe 09          	cmp    sil,0x9
 6e2:	0f 86 18 07 00 00    	jbe    e00 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe00>
 6e8:	8d 71 9f             	lea    esi,[rcx-0x61]
 6eb:	40 80 fe 05          	cmp    sil,0x5
 6ef:	0f 87 06 06 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 6f5:	83 e9 57             	sub    ecx,0x57
 6f8:	48 c1 e0 04          	shl    rax,0x4
 6fc:	48 63 c9             	movsxd rcx,ecx
 6ff:	48 09 c8             	or     rax,rcx
 702:	41 0f be 4d 2b       	movsx  ecx,BYTE PTR [r13+0x2b]
 707:	8d 71 d0             	lea    esi,[rcx-0x30]
 70a:	40 80 fe 09          	cmp    sil,0x9
 70e:	0f 86 e4 06 00 00    	jbe    df8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdf8>
 714:	8d 71 9f             	lea    esi,[rcx-0x61]
 717:	40 80 fe 05          	cmp    sil,0x5
 71b:	0f 87 da 05 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 721:	83 e9 57             	sub    ecx,0x57
 724:	48 c1 e0 04          	shl    rax,0x4
 728:	48 63 c9             	movsxd rcx,ecx
 72b:	48 09 c8             	or     rax,rcx
 72e:	41 0f be 4d 2c       	movsx  ecx,BYTE PTR [r13+0x2c]
 733:	8d 71 d0             	lea    esi,[rcx-0x30]
 736:	40 80 fe 09          	cmp    sil,0x9
 73a:	0f 86 b0 06 00 00    	jbe    df0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdf0>
 740:	8d 71 9f             	lea    esi,[rcx-0x61]
 743:	40 80 fe 05          	cmp    sil,0x5
 747:	0f 87 ae 05 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 74d:	83 e9 57             	sub    ecx,0x57
 750:	48 c1 e0 04          	shl    rax,0x4
 754:	48 63 c9             	movsxd rcx,ecx
 757:	48 09 c8             	or     rax,rcx
 75a:	41 0f be 4d 2d       	movsx  ecx,BYTE PTR [r13+0x2d]
 75f:	8d 71 d0             	lea    esi,[rcx-0x30]
 762:	40 80 fe 09          	cmp    sil,0x9
 766:	0f 86 7c 06 00 00    	jbe    de8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xde8>
 76c:	8d 71 9f             	lea    esi,[rcx-0x61]
 76f:	40 80 fe 05          	cmp    sil,0x5
 773:	0f 87 82 05 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 779:	83 e9 57             	sub    ecx,0x57
 77c:	48 c1 e0 04          	shl    rax,0x4
 780:	48 63 c9             	movsxd rcx,ecx
 783:	48 09 c8             	or     rax,rcx
 786:	41 0f be 4d 2e       	movsx  ecx,BYTE PTR [r13+0x2e]
 78b:	8d 71 d0             	lea    esi,[rcx-0x30]
 78e:	40 80 fe 09          	cmp    sil,0x9
 792:	0f 86 48 06 00 00    	jbe    de0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xde0>
 798:	8d 71 9f             	lea    esi,[rcx-0x61]
 79b:	40 80 fe 05          	cmp    sil,0x5
 79f:	0f 87 56 05 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 7a5:	83 e9 57             	sub    ecx,0x57
 7a8:	48 c1 e0 04          	shl    rax,0x4
 7ac:	48 63 c9             	movsxd rcx,ecx
 7af:	48 09 c8             	or     rax,rcx
 7b2:	41 0f be 4d 2f       	movsx  ecx,BYTE PTR [r13+0x2f]
 7b7:	8d 71 d0             	lea    esi,[rcx-0x30]
 7ba:	40 80 fe 09          	cmp    sil,0x9
 7be:	0f 86 14 06 00 00    	jbe    dd8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdd8>
 7c4:	8d 71 9f             	lea    esi,[rcx-0x61]
 7c7:	40 80 fe 05          	cmp    sil,0x5
 7cb:	0f 87 2a 05 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 7d1:	83 e9 57             	sub    ecx,0x57
 7d4:	48 c1 e0 04          	shl    rax,0x4
 7d8:	48 63 c9             	movsxd rcx,ecx
 7db:	48 09 c8             	or     rax,rcx
 7de:	41 0f be 4d 30       	movsx  ecx,BYTE PTR [r13+0x30]
 7e3:	8d 71 d0             	lea    esi,[rcx-0x30]
 7e6:	40 80 fe 09          	cmp    sil,0x9
 7ea:	0f 86 48 06 00 00    	jbe    e38 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe38>
 7f0:	8d 71 9f             	lea    esi,[rcx-0x61]
 7f3:	40 80 fe 05          	cmp    sil,0x5
 7f7:	0f 87 fe 04 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 7fd:	83 e9 57             	sub    ecx,0x57
 800:	48 c1 e0 04          	shl    rax,0x4
 804:	48 63 c9             	movsxd rcx,ecx
 807:	48 09 c8             	or     rax,rcx
 80a:	41 0f be 4d 31       	movsx  ecx,BYTE PTR [r13+0x31]
 80f:	8d 71 d0             	lea    esi,[rcx-0x30]
 812:	40 80 fe 09          	cmp    sil,0x9
 816:	0f 86 2c 06 00 00    	jbe    e48 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe48>
 81c:	8d 71 9f             	lea    esi,[rcx-0x61]
 81f:	40 80 fe 05          	cmp    sil,0x5
 823:	0f 87 d2 04 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 829:	83 e9 57             	sub    ecx,0x57
 82c:	48 c1 e0 04          	shl    rax,0x4
 830:	48 63 c9             	movsxd rcx,ecx
 833:	48 09 c8             	or     rax,rcx
 836:	41 0f be 4d 32       	movsx  ecx,BYTE PTR [r13+0x32]
 83b:	8d 71 d0             	lea    esi,[rcx-0x30]
 83e:	40 80 fe 09          	cmp    sil,0x9
 842:	0f 86 f8 05 00 00    	jbe    e40 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe40>
 848:	8d 71 9f             	lea    esi,[rcx-0x61]
 84b:	40 80 fe 05          	cmp    sil,0x5
 84f:	0f 87 a6 04 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 855:	83 e9 57             	sub    ecx,0x57
 858:	48 c1 e0 04          	shl    rax,0x4
 85c:	48 63 c9             	movsxd rcx,ecx
 85f:	48 09 c8             	or     rax,rcx
 862:	41 0f be 4d 33       	movsx  ecx,BYTE PTR [r13+0x33]
 867:	8d 71 d0             	lea    esi,[rcx-0x30]
 86a:	40 80 fe 09          	cmp    sil,0x9
 86e:	0f 86 a4 05 00 00    	jbe    e18 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe18>
 874:	8d 71 9f             	lea    esi,[rcx-0x61]
 877:	40 80 fe 05          	cmp    sil,0x5
 87b:	0f 87 7a 04 00 00    	ja     cfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xcfb>
 881:	83 e9 57             	sub    ecx,0x57
 884:	48 c1 e0 04          	shl    rax,0x4
 888:	48 63 c9             	movsxd rcx,ecx
 88b:	48 09 c8             	or     rax,rcx
 88e:	49 89 c1             	mov    r9,rax
 891:	b8 01 00 00 00       	mov    eax,0x1
 896:	80 7c 24 48 00       	cmp    BYTE PTR [rsp+0x48],0x0
 89b:	88 44 24 58          	mov    BYTE PTR [rsp+0x58],al
 89f:	0f 84 87 f7 ff ff    	je     2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
 8a5:	84 d2                	test   dl,dl
 8a7:	0f 84 7f f7 ff ff    	je     2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
 8ad:	4d 09 f0             	or     r8,r14
 8b0:	0f 84 76 f7 ff ff    	je     2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
 8b6:	80 7c 24 58 00       	cmp    BYTE PTR [rsp+0x58],0x0
 8bb:	0f 84 6b f7 ff ff    	je     2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
 8c1:	4d 85 c9             	test   r9,r9
 8c4:	0f 84 62 f7 ff ff    	je     2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
 8ca:	41 0f b6 45 35       	movzx  eax,BYTE PTR [r13+0x35]
 8cf:	8d 50 d0             	lea    edx,[rax-0x30]
 8d2:	80 fa 09             	cmp    dl,0x9
 8d5:	76 0b                	jbe    8e2 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x8e2>
 8d7:	83 e8 61             	sub    eax,0x61
 8da:	3c 05                	cmp    al,0x5
 8dc:	0f 87 4a f7 ff ff    	ja     2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
 8e2:	41 0f b6 45 36       	movzx  eax,BYTE PTR [r13+0x36]
 8e7:	8d 50 d0             	lea    edx,[rax-0x30]
 8ea:	80 fa 09             	cmp    dl,0x9
 8ed:	76 0b                	jbe    8fa <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x8fa>
 8ef:	83 e8 61             	sub    eax,0x61
 8f2:	3c 05                	cmp    al,0x5
 8f4:	0f 87 32 f7 ff ff    	ja     2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2c>
 8fa:	48 8d 44 24 30       	lea    rax,[rsp+0x30]
 8ff:	48 8d 7c 24 70       	lea    rdi,[rsp+0x70]
 904:	ba 02 00 00 00       	mov    edx,0x2
 909:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 910 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x910>
 910:	c4 e1 f9 6e c0       	vmovq  xmm0,rax
 915:	48 8d 44 24 28       	lea    rax,[rsp+0x28]
 91a:	48 c7 44 24 28 38 00 	mov    QWORD PTR [rsp+0x28],0x38
 921:	00 00 
 923:	c4 e3 f9 22 c0 01    	vpinsrq xmm0,xmm0,rax,0x1
 929:	48 8d 44 24 60       	lea    rax,[rsp+0x60]
 92e:	48 89 c6             	mov    rsi,rax
 931:	c5 f9 7f 44 24 60    	vmovdqa XMMWORD PTR [rsp+0x60],xmm0
 937:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 93c:	e8 00 00 00 00       	call   941 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x941>
 941:	80 bc 24 80 00 00 00 	cmp    BYTE PTR [rsp+0x80],0x0
 948:	00 
 949:	0f 84 21 05 00 00    	je     e70 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe70>
 94f:	48 8b 44 24 70       	mov    rax,QWORD PTR [rsp+0x70]
 954:	48 85 c0             	test   rax,rax
 957:	0f 84 13 05 00 00    	je     e70 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe70>
 95d:	48 8b 4c 24 78       	mov    rcx,QWORD PTR [rsp+0x78]
 962:	31 d2                	xor    edx,edx
 964:	48 8d 34 01          	lea    rsi,[rcx+rax*1]
 968:	eb 1f                	jmp    989 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x989>
 96a:	0f be 01             	movsx  eax,BYTE PTR [rcx]
 96d:	48 ff c1             	inc    rcx
 970:	8d 78 d0             	lea    edi,[rax-0x30]
 973:	40 80 ff 09          	cmp    dil,0x9
 977:	0f 87 f3 04 00 00    	ja     e70 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe70>
 97d:	48 6b d2 0a          	imul   rdx,rdx,0xa
 981:	83 e8 30             	sub    eax,0x30
 984:	48 98                	cdqe
 986:	48 01 c2             	add    rdx,rax
 989:	48 39 ce             	cmp    rsi,rcx
 98c:	75 dc                	jne    96a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x96a>
 98e:	c4 c1 f9 6e e6       	vmovq  xmm4,r14
 993:	b8 03 00 00 00       	mov    eax,0x3
 998:	c4 e3 d9 22 c2 01    	vpinsrq xmm0,xmm4,rdx,0x1
 99e:	48 85 d2             	test   rdx,rdx
 9a1:	0f 84 8a f6 ff ff    	je     31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x31>
 9a7:	48 8b 74 24 10       	mov    rsi,QWORD PTR [rsp+0x10]
 9ac:	48 8d bc 24 90 00 00 	lea    rdi,[rsp+0x90]
 9b3:	00 
 9b4:	ba 02 00 00 00       	mov    edx,0x2
 9b9:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 9c0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x9c0>
 9c0:	c5 f9 7f 04 24       	vmovdqa XMMWORD PTR [rsp],xmm0
 9c5:	e8 00 00 00 00       	call   9ca <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x9ca>
 9ca:	80 bc 24 a0 00 00 00 	cmp    BYTE PTR [rsp+0xa0],0x0
 9d1:	00 
 9d2:	0f 84 a2 04 00 00    	je     e7a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe7a>
 9d8:	48 8b 84 24 90 00 00 	mov    rax,QWORD PTR [rsp+0x90]
 9df:	00 
 9e0:	48 85 c0             	test   rax,rax
 9e3:	0f 84 91 04 00 00    	je     e7a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe7a>
 9e9:	48 8b 94 24 98 00 00 	mov    rdx,QWORD PTR [rsp+0x98]
 9f0:	00 
 9f1:	c5 f9 6f 04 24       	vmovdqa xmm0,XMMWORD PTR [rsp]
 9f6:	45 31 f6             	xor    r14d,r14d
 9f9:	48 8d 0c 02          	lea    rcx,[rdx+rax*1]
 9fd:	eb 1f                	jmp    a1e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xa1e>
 9ff:	0f be 02             	movsx  eax,BYTE PTR [rdx]
 a02:	48 ff c2             	inc    rdx
 a05:	8d 70 d0             	lea    esi,[rax-0x30]
 a08:	40 80 fe 09          	cmp    sil,0x9
 a0c:	0f 87 68 04 00 00    	ja     e7a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe7a>
 a12:	4d 6b f6 0a          	imul   r14,r14,0xa
 a16:	83 e8 30             	sub    eax,0x30
 a19:	48 98                	cdqe
 a1b:	49 01 c6             	add    r14,rax
 a1e:	48 39 d1             	cmp    rcx,rdx
 a21:	75 dc                	jne    9ff <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x9ff>
 a23:	49 8d 46 9c          	lea    rax,[r14-0x64]
 a27:	48 3d f3 01 00 00    	cmp    rax,0x1f3
 a2d:	0f 87 47 04 00 00    	ja     e7a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe7a>
 a33:	48 8b 74 24 10       	mov    rsi,QWORD PTR [rsp+0x10]
 a38:	48 8d bc 24 b0 00 00 	lea    rdi,[rsp+0xb0]
 a3f:	00 
 a40:	ba 02 00 00 00       	mov    edx,0x2
 a45:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # a4c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xa4c>
 a4c:	c5 f9 7f 04 24       	vmovdqa XMMWORD PTR [rsp],xmm0
 a51:	e8 00 00 00 00       	call   a56 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xa56>
 a56:	80 bc 24 c0 00 00 00 	cmp    BYTE PTR [rsp+0xc0],0x0
 a5d:	00 
 a5e:	0f 84 20 04 00 00    	je     e84 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe84>
 a64:	48 8b 84 24 b0 00 00 	mov    rax,QWORD PTR [rsp+0xb0]
 a6b:	00 
 a6c:	48 85 c0             	test   rax,rax
 a6f:	0f 84 0f 04 00 00    	je     e84 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe84>
 a75:	48 8b 94 24 b8 00 00 	mov    rdx,QWORD PTR [rsp+0xb8]
 a7c:	00 
 a7d:	c5 f9 6f 04 24       	vmovdqa xmm0,XMMWORD PTR [rsp]
 a82:	45 31 ff             	xor    r15d,r15d
 a85:	48 8d 0c 02          	lea    rcx,[rdx+rax*1]
 a89:	eb 1f                	jmp    aaa <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xaaa>
 a8b:	0f be 02             	movsx  eax,BYTE PTR [rdx]
 a8e:	48 ff c2             	inc    rdx
 a91:	8d 70 d0             	lea    esi,[rax-0x30]
 a94:	40 80 fe 09          	cmp    sil,0x9
 a98:	0f 87 e6 03 00 00    	ja     e84 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe84>
 a9e:	4d 6b ff 0a          	imul   r15,r15,0xa
 aa2:	83 e8 30             	sub    eax,0x30
 aa5:	48 98                	cdqe
 aa7:	49 01 c7             	add    r15,rax
 aaa:	48 39 d1             	cmp    rcx,rdx
 aad:	75 dc                	jne    a8b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xa8b>
 aaf:	41 8b 54 24 18       	mov    edx,DWORD PTR [r12+0x18]
 ab4:	b8 05 00 00 00       	mov    eax,0x5
 ab9:	4c 39 fa             	cmp    rdx,r15
 abc:	0f 82 6f f5 ff ff    	jb     31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x31>
 ac2:	48 8b 74 24 10       	mov    rsi,QWORD PTR [rsp+0x10]
 ac7:	48 8d bc 24 d0 00 00 	lea    rdi,[rsp+0xd0]
 ace:	00 
 acf:	ba 02 00 00 00       	mov    edx,0x2
 ad4:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # adb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xadb>
 adb:	c5 f9 7f 04 24       	vmovdqa XMMWORD PTR [rsp],xmm0
 ae0:	e8 00 00 00 00       	call   ae5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xae5>
 ae5:	80 bc 24 e0 00 00 00 	cmp    BYTE PTR [rsp+0xe0],0x0
 aec:	00 
 aed:	0f 84 9b 03 00 00    	je     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 af3:	48 8b 84 24 d0 00 00 	mov    rax,QWORD PTR [rsp+0xd0]
 afa:	00 
 afb:	48 8b 94 24 d8 00 00 	mov    rdx,QWORD PTR [rsp+0xd8]
 b02:	00 
 b03:	48 85 c0             	test   rax,rax
 b06:	0f 84 82 03 00 00    	je     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 b0c:	c5 f9 6f 04 24       	vmovdqa xmm0,XMMWORD PTR [rsp]
 b11:	48 8d 34 02          	lea    rsi,[rdx+rax*1]
 b15:	31 c9                	xor    ecx,ecx
 b17:	eb 1f                	jmp    b38 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xb38>
 b19:	0f be 02             	movsx  eax,BYTE PTR [rdx]
 b1c:	48 ff c2             	inc    rdx
 b1f:	8d 78 d0             	lea    edi,[rax-0x30]
 b22:	40 80 ff 09          	cmp    dil,0x9
 b26:	0f 87 62 03 00 00    	ja     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 b2c:	48 6b c9 0a          	imul   rcx,rcx,0xa
 b30:	83 e8 30             	sub    eax,0x30
 b33:	48 98                	cdqe
 b35:	48 01 c1             	add    rcx,rax
 b38:	48 39 f2             	cmp    rdx,rsi
 b3b:	75 dc                	jne    b19 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xb19>
 b3d:	41 8b 44 24 0c       	mov    eax,DWORD PTR [r12+0xc]
 b42:	c4 c1 f9 6e df       	vmovq  xmm3,r15
 b47:	c4 e3 e1 22 c9 01    	vpinsrq xmm1,xmm3,rcx,0x1
 b4d:	62 f2 7e 08 35 c9    	vpmovqd xmm1,xmm1
 b53:	c4 c1 f9 7e cf       	vmovq  r15,xmm1
 b58:	48 39 c8             	cmp    rax,rcx
 b5b:	0f 82 2d 03 00 00    	jb     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 b61:	48 8b 74 24 10       	mov    rsi,QWORD PTR [rsp+0x10]
 b66:	48 8d bc 24 f0 00 00 	lea    rdi,[rsp+0xf0]
 b6d:	00 
 b6e:	ba 02 00 00 00       	mov    edx,0x2
 b73:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # b7a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xb7a>
 b7a:	c5 f9 7f 04 24       	vmovdqa XMMWORD PTR [rsp],xmm0
 b7f:	e8 00 00 00 00       	call   b84 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xb84>
 b84:	80 bc 24 00 01 00 00 	cmp    BYTE PTR [rsp+0x100],0x0
 b8b:	00 
 b8c:	c5 f9 6f 04 24       	vmovdqa xmm0,XMMWORD PTR [rsp]
 b91:	0f 84 f7 02 00 00    	je     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 b97:	48 8b 84 24 f0 00 00 	mov    rax,QWORD PTR [rsp+0xf0]
 b9e:	00 
 b9f:	48 8b 94 24 f8 00 00 	mov    rdx,QWORD PTR [rsp+0xf8]
 ba6:	00 
 ba7:	48 85 c0             	test   rax,rax
 baa:	0f 84 de 02 00 00    	je     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 bb0:	48 8d 34 02          	lea    rsi,[rdx+rax*1]
 bb4:	31 c9                	xor    ecx,ecx
 bb6:	eb 1f                	jmp    bd7 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xbd7>
 bb8:	0f be 02             	movsx  eax,BYTE PTR [rdx]
 bbb:	48 ff c2             	inc    rdx
 bbe:	8d 78 d0             	lea    edi,[rax-0x30]
 bc1:	40 80 ff 09          	cmp    dil,0x9
 bc5:	0f 87 c3 02 00 00    	ja     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 bcb:	48 6b c9 0a          	imul   rcx,rcx,0xa
 bcf:	83 e8 30             	sub    eax,0x30
 bd2:	48 98                	cdqe
 bd4:	48 01 c1             	add    rcx,rax
 bd7:	48 39 f2             	cmp    rdx,rsi
 bda:	75 dc                	jne    bb8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xbb8>
 bdc:	c4 c1 f9 6e d6       	vmovq  xmm2,r14
 be1:	c4 e3 e9 22 c9 01    	vpinsrq xmm1,xmm2,rcx,0x1
 be7:	62 f2 7e 08 34 c9    	vpmovqw xmm1,xmm1
 bed:	c4 c1 79 7e cc       	vmovd  r12d,xmm1
 bf2:	48 83 f9 03          	cmp    rcx,0x3
 bf6:	0f 87 92 02 00 00    	ja     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 bfc:	48 8b 74 24 10       	mov    rsi,QWORD PTR [rsp+0x10]
 c01:	48 8d bc 24 10 01 00 	lea    rdi,[rsp+0x110]
 c08:	00 
 c09:	ba 04 00 00 00       	mov    edx,0x4
 c0e:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # c15 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xc15>
 c15:	c5 f9 7f 04 24       	vmovdqa XMMWORD PTR [rsp],xmm0
 c1a:	e8 00 00 00 00       	call   c1f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xc1f>
 c1f:	80 bc 24 20 01 00 00 	cmp    BYTE PTR [rsp+0x120],0x0
 c26:	00 
 c27:	c5 f9 6f 04 24       	vmovdqa xmm0,XMMWORD PTR [rsp]
 c2c:	0f 84 5c 02 00 00    	je     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 c32:	48 8b 54 24 28       	mov    rdx,QWORD PTR [rsp+0x28]
 c37:	48 8b 7c 24 30       	mov    rdi,QWORD PTR [rsp+0x30]
 c3c:	48 83 c9 ff          	or     rcx,0xffffffffffffffff
 c40:	4c 89 ee             	mov    rsi,r13
 c43:	c5 f9 7f 44 24 10    	vmovdqa XMMWORD PTR [rsp+0x10],xmm0
 c49:	e8 00 00 00 00       	call   c4e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xc4e>
 c4e:	48 89 c1             	mov    rcx,rax
 c51:	48 85 c0             	test   rax,rax
 c54:	0f 84 34 02 00 00    	je     e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 c5a:	80 3a 2f             	cmp    BYTE PTR [rdx],0x2f
 c5d:	c5 f9 6f 44 24 10    	vmovdqa xmm0,XMMWORD PTR [rsp+0x10]
 c63:	0f 85 25 02 00 00    	jne    e8e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xe8e>
 c69:	48 8b 84 24 10 01 00 	mov    rax,QWORD PTR [rsp+0x110]
 c70:	00 
 c71:	4c 89 bc 24 40 01 00 	mov    QWORD PTR [rsp+0x140],r15
 c78:	00 
 c79:	44 89 a4 24 48 01 00 	mov    DWORD PTR [rsp+0x148],r12d
 c80:	00 
 c81:	c5 f9 7f 84 24 30 01 	vmovdqa XMMWORD PTR [rsp+0x130],xmm0
 c88:	00 00 
 c8a:	48 89 8c 24 60 01 00 	mov    QWORD PTR [rsp+0x160],rcx
 c91:	00 
 c92:	48 89 94 24 68 01 00 	mov    QWORD PTR [rsp+0x168],rdx
 c99:	00 
 c9a:	48 89 84 24 50 01 00 	mov    QWORD PTR [rsp+0x150],rax
 ca1:	00 
 ca2:	48 8b 84 24 18 01 00 	mov    rax,QWORD PTR [rsp+0x118]
 ca9:	00 
 caa:	48 89 84 24 58 01 00 	mov    QWORD PTR [rsp+0x158],rax
 cb1:	00 
 cb2:	62 f1 fe 48 6f ac 24 	vmovdqu64 zmm5,ZMMWORD PTR [rsp+0x130]
 cb9:	30 01 00 00 
 cbd:	48 89 d8             	mov    rax,rbx
 cc0:	62 f1 fe 48 7f 2b    	vmovdqu64 ZMMWORD PTR [rbx],zmm5
 cc6:	c5 f8 77             	vzeroupper
 cc9:	48 81 c4 88 01 00 00 	add    rsp,0x188
 cd0:	5b                   	pop    rbx
 cd1:	41 5c                	pop    r12
 cd3:	41 5d                	pop    r13
 cd5:	41 5e                	pop    r14
 cd7:	41 5f                	pop    r15
 cd9:	5d                   	pop    rbp
 cda:	c3                   	ret
 cdb:	83 e9 30             	sub    ecx,0x30
 cde:	e9 bd f9 ff ff       	jmp    6a0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x6a0>
 ce3:	83 e9 30             	sub    ecx,0x30
 ce6:	e9 89 f9 ff ff       	jmp    674 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x674>
 ceb:	83 e9 30             	sub    ecx,0x30
 cee:	e9 55 f9 ff ff       	jmp    648 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x648>
 cf3:	83 e9 30             	sub    ecx,0x30
 cf6:	e9 21 f9 ff ff       	jmp    61c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x61c>
 cfb:	31 c0                	xor    eax,eax
 cfd:	e9 94 fb ff ff       	jmp    896 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x896>
 d02:	83 e8 30             	sub    eax,0x30
 d05:	e9 ee f8 ff ff       	jmp    5f8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x5f8>
 d0a:	83 ea 30             	sub    edx,0x30
 d0d:	e9 e6 f6 ff ff       	jmp    3f8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x3f8>
 d12:	83 ea 30             	sub    edx,0x30
 d15:	e9 b4 f6 ff ff       	jmp    3ce <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x3ce>
 d1a:	83 ea 30             	sub    edx,0x30
 d1d:	e9 82 f6 ff ff       	jmp    3a4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x3a4>
 d22:	83 ea 30             	sub    edx,0x30
 d25:	e9 50 f6 ff ff       	jmp    37a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x37a>
 d2a:	31 d2                	xor    edx,edx
 d2c:	e9 a7 f8 ff ff       	jmp    5d8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x5d8>
 d31:	83 e8 30             	sub    eax,0x30
 d34:	e9 1f f6 ff ff       	jmp    358 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x358>
 d39:	83 ea 30             	sub    edx,0x30
 d3c:	e9 13 f4 ff ff       	jmp    154 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x154>
 d41:	83 ea 30             	sub    edx,0x30
 d44:	e9 e1 f3 ff ff       	jmp    12a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x12a>
 d49:	83 ea 30             	sub    edx,0x30
 d4c:	e9 af f3 ff ff       	jmp    100 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x100>
 d51:	83 ea 30             	sub    edx,0x30
 d54:	e9 7d f3 ff ff       	jmp    d6 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xd6>
 d59:	31 c0                	xor    eax,eax
 d5b:	e9 d4 f5 ff ff       	jmp    334 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x334>
 d60:	83 e8 30             	sub    eax,0x30
 d63:	e9 4c f3 ff ff       	jmp    b4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xb4>
 d68:	83 ea 30             	sub    edx,0x30
 d6b:	e9 b2 f6 ff ff       	jmp    422 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x422>
 d70:	83 ea 30             	sub    edx,0x30
 d73:	e9 fe f6 ff ff       	jmp    476 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x476>
 d78:	83 ea 30             	sub    edx,0x30
 d7b:	e9 cc f6 ff ff       	jmp    44c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x44c>
 d80:	83 ea 30             	sub    edx,0x30
 d83:	e9 96 f7 ff ff       	jmp    51e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x51e>
 d88:	83 ea 30             	sub    edx,0x30
 d8b:	e9 64 f7 ff ff       	jmp    4f4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x4f4>
 d90:	83 ea 30             	sub    edx,0x30
 d93:	e9 32 f7 ff ff       	jmp    4ca <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x4ca>
 d98:	83 ea 30             	sub    edx,0x30
 d9b:	e9 00 f7 ff ff       	jmp    4a0 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x4a0>
 da0:	83 ea 30             	sub    edx,0x30
 da3:	e9 d2 f4 ff ff       	jmp    27a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x27a>
 da8:	83 ea 30             	sub    edx,0x30
 dab:	e9 a0 f4 ff ff       	jmp    250 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x250>
 db0:	83 ea 30             	sub    edx,0x30
 db3:	e9 6e f4 ff ff       	jmp    226 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x226>
 db8:	83 ea 30             	sub    edx,0x30
 dbb:	e9 3c f4 ff ff       	jmp    1fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1fc>
 dc0:	83 ea 30             	sub    edx,0x30
 dc3:	e9 0a f4 ff ff       	jmp    1d2 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1d2>
 dc8:	83 ea 30             	sub    edx,0x30
 dcb:	e9 d8 f3 ff ff       	jmp    1a8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1a8>
 dd0:	83 ea 30             	sub    edx,0x30
 dd3:	e9 a6 f3 ff ff       	jmp    17e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x17e>
 dd8:	83 e9 30             	sub    ecx,0x30
 ddb:	e9 f4 f9 ff ff       	jmp    7d4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x7d4>
 de0:	83 e9 30             	sub    ecx,0x30
 de3:	e9 c0 f9 ff ff       	jmp    7a8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x7a8>
 de8:	83 e9 30             	sub    ecx,0x30
 deb:	e9 8c f9 ff ff       	jmp    77c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x77c>
 df0:	83 e9 30             	sub    ecx,0x30
 df3:	e9 58 f9 ff ff       	jmp    750 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x750>
 df8:	83 e9 30             	sub    ecx,0x30
 dfb:	e9 24 f9 ff ff       	jmp    724 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x724>
 e00:	83 e9 30             	sub    ecx,0x30
 e03:	e9 f0 f8 ff ff       	jmp    6f8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x6f8>
 e08:	83 e9 30             	sub    ecx,0x30
 e0b:	e9 bc f8 ff ff       	jmp    6cc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x6cc>
 e10:	83 ea 30             	sub    edx,0x30
 e13:	e9 0a f5 ff ff       	jmp    322 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x322>
 e18:	83 e9 30             	sub    ecx,0x30
 e1b:	e9 64 fa ff ff       	jmp    884 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x884>
 e20:	83 ea 30             	sub    edx,0x30
 e23:	e9 d0 f4 ff ff       	jmp    2f8 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2f8>
 e28:	83 ea 30             	sub    edx,0x30
 e2b:	e9 9e f4 ff ff       	jmp    2ce <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2ce>
 e30:	83 ea 30             	sub    edx,0x30
 e33:	e9 6c f4 ff ff       	jmp    2a4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2a4>
 e38:	83 e9 30             	sub    ecx,0x30
 e3b:	e9 c0 f9 ff ff       	jmp    800 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x800>
 e40:	83 e9 30             	sub    ecx,0x30
 e43:	e9 10 fa ff ff       	jmp    858 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x858>
 e48:	83 e9 30             	sub    ecx,0x30
 e4b:	e9 dc f9 ff ff       	jmp    82c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x82c>
 e50:	83 ea 30             	sub    edx,0x30
 e53:	e9 6e f7 ff ff       	jmp    5c6 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x5c6>
 e58:	83 ea 30             	sub    edx,0x30
 e5b:	e9 3c f7 ff ff       	jmp    59c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x59c>
 e60:	83 ea 30             	sub    edx,0x30
 e63:	e9 0a f7 ff ff       	jmp    572 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x572>
 e68:	83 ea 30             	sub    edx,0x30
 e6b:	e9 d8 f6 ff ff       	jmp    548 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x548>
 e70:	b8 03 00 00 00       	mov    eax,0x3
 e75:	e9 b7 f1 ff ff       	jmp    31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x31>
 e7a:	b8 04 00 00 00       	mov    eax,0x4
 e7f:	e9 ad f1 ff ff       	jmp    31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x31>
 e84:	b8 05 00 00 00       	mov    eax,0x5
 e89:	e9 a3 f1 ff ff       	jmp    31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x31>
 e8e:	b8 06 00 00 00       	mov    eax,0x6
 e93:	e9 99 f1 ff ff       	jmp    31 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x31>
 e98:	f3 0f 1e fa          	endbr64
 e9c:	49 89 c4             	mov    r12,rax
 e9f:	e9 00 00 00 00       	jmp    ea4 <.LC8+0xe91>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_124ProductionSpanWireParser13ParseStatusOrESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	48 89 fb             	mov    rbx,rdi
  14:	48 81 ec 98 01 00 00 	sub    rsp,0x198
  1b:	4c 8b 66 08          	mov    r12,QWORD PTR [rsi+0x8]
  1f:	48 89 54 24 40       	mov    QWORD PTR [rsp+0x40],rdx
  24:	48 89 4c 24 48       	mov    QWORD PTR [rsp+0x48],rcx
  29:	48 83 fa 3f          	cmp    rdx,0x3f
  2d:	77 41                	ja     70 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x70>
  2f:	48 8d bc 24 40 01 00 	lea    rdi,[rsp+0x140]
  36:	00 
  37:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 3e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x3e>
  3e:	be 22 00 00 00       	mov    esi,0x22
  43:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 4a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x4a>
  4a:	e8 00 00 00 00       	call   4f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x4f>
  4f:	48 8b 84 24 40 01 00 	mov    rax,QWORD PTR [rsp+0x140]
  56:	00 
  57:	48 89 03             	mov    QWORD PTR [rbx],rax
  5a:	48 81 c4 98 01 00 00 	add    rsp,0x198
  61:	48 89 d8             	mov    rax,rbx
  64:	5b                   	pop    rbx
  65:	41 5c                	pop    r12
  67:	41 5d                	pop    r13
  69:	41 5e                	pop    r14
  6b:	41 5f                	pop    r15
  6d:	5d                   	pop    rbp
  6e:	c3                   	ret
  6f:	90                   	nop
  70:	66 81 39 30 30       	cmp    WORD PTR [rcx],0x3030
  75:	49 89 cd             	mov    r13,rcx
  78:	75 b5                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  7a:	80 79 02 2d          	cmp    BYTE PTR [rcx+0x2],0x2d
  7e:	75 af                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  80:	80 79 23 2d          	cmp    BYTE PTR [rcx+0x23],0x2d
  84:	75 a9                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  86:	80 79 34 2d          	cmp    BYTE PTR [rcx+0x34],0x2d
  8a:	75 a3                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  8c:	80 79 37 7c          	cmp    BYTE PTR [rcx+0x37],0x7c
  90:	75 9d                	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  92:	0f be 41 03          	movsx  eax,BYTE PTR [rcx+0x3]
  96:	8d 50 d0             	lea    edx,[rax-0x30]
  99:	80 fa 09             	cmp    dl,0x9
  9c:	0f 86 b9 0c 00 00    	jbe    d5b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd5b>
  a2:	8d 50 9f             	lea    edx,[rax-0x61]
  a5:	80 fa 05             	cmp    dl,0x5
  a8:	0f 87 a6 0c 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
  ae:	83 e8 57             	sub    eax,0x57
  b1:	41 0f be 55 04       	movsx  edx,BYTE PTR [r13+0x4]
  b6:	48 98                	cdqe
  b8:	8d 4a d0             	lea    ecx,[rdx-0x30]
  bb:	80 f9 09             	cmp    cl,0x9
  be:	0f 86 88 0c 00 00    	jbe    d4c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd4c>
  c4:	8d 4a 9f             	lea    ecx,[rdx-0x61]
  c7:	80 f9 05             	cmp    cl,0x5
  ca:	0f 87 84 0c 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
  d0:	83 ea 57             	sub    edx,0x57
  d3:	48 c1 e0 04          	shl    rax,0x4
  d7:	48 63 d2             	movsxd rdx,edx
  da:	48 09 d0             	or     rax,rdx
  dd:	41 0f be 55 05       	movsx  edx,BYTE PTR [r13+0x5]
  e2:	8d 4a d0             	lea    ecx,[rdx-0x30]
  e5:	80 f9 09             	cmp    cl,0x9
  e8:	0f 86 56 0c 00 00    	jbe    d44 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd44>
  ee:	8d 4a 9f             	lea    ecx,[rdx-0x61]
  f1:	80 f9 05             	cmp    cl,0x5
  f4:	0f 87 5a 0c 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
  fa:	83 ea 57             	sub    edx,0x57
  fd:	48 c1 e0 04          	shl    rax,0x4
 101:	48 63 d2             	movsxd rdx,edx
 104:	48 09 d0             	or     rax,rdx
 107:	41 0f be 55 06       	movsx  edx,BYTE PTR [r13+0x6]
 10c:	8d 4a d0             	lea    ecx,[rdx-0x30]
 10f:	80 f9 09             	cmp    cl,0x9
 112:	0f 86 24 0c 00 00    	jbe    d3c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd3c>
 118:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 11b:	80 f9 05             	cmp    cl,0x5
 11e:	0f 87 30 0c 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 124:	83 ea 57             	sub    edx,0x57
 127:	48 c1 e0 04          	shl    rax,0x4
 12b:	48 63 d2             	movsxd rdx,edx
 12e:	48 09 d0             	or     rax,rdx
 131:	41 0f be 55 07       	movsx  edx,BYTE PTR [r13+0x7]
 136:	8d 4a d0             	lea    ecx,[rdx-0x30]
 139:	80 f9 09             	cmp    cl,0x9
 13c:	0f 86 f2 0b 00 00    	jbe    d34 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd34>
 142:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 145:	80 f9 05             	cmp    cl,0x5
 148:	0f 87 06 0c 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 14e:	83 ea 57             	sub    edx,0x57
 151:	48 c1 e0 04          	shl    rax,0x4
 155:	48 63 d2             	movsxd rdx,edx
 158:	48 09 d0             	or     rax,rdx
 15b:	41 0f be 55 08       	movsx  edx,BYTE PTR [r13+0x8]
 160:	8d 4a d0             	lea    ecx,[rdx-0x30]
 163:	80 f9 09             	cmp    cl,0x9
 166:	0f 86 ff 0b 00 00    	jbe    d6b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd6b>
 16c:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 16f:	80 f9 05             	cmp    cl,0x5
 172:	0f 87 dc 0b 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 178:	83 ea 57             	sub    edx,0x57
 17b:	48 c1 e0 04          	shl    rax,0x4
 17f:	48 63 d2             	movsxd rdx,edx
 182:	48 09 d0             	or     rax,rdx
 185:	41 0f be 55 09       	movsx  edx,BYTE PTR [r13+0x9]
 18a:	8d 4a d0             	lea    ecx,[rdx-0x30]
 18d:	80 f9 09             	cmp    cl,0x9
 190:	0f 86 cd 0b 00 00    	jbe    d63 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd63>
 196:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 199:	80 f9 05             	cmp    cl,0x5
 19c:	0f 87 b2 0b 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 1a2:	83 ea 57             	sub    edx,0x57
 1a5:	48 c1 e0 04          	shl    rax,0x4
 1a9:	48 63 d2             	movsxd rdx,edx
 1ac:	48 09 d0             	or     rax,rdx
 1af:	41 0f be 55 0a       	movsx  edx,BYTE PTR [r13+0xa]
 1b4:	8d 4a d0             	lea    ecx,[rdx-0x30]
 1b7:	80 f9 09             	cmp    cl,0x9
 1ba:	0f 86 0b 0c 00 00    	jbe    dcb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdcb>
 1c0:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 1c3:	80 f9 05             	cmp    cl,0x5
 1c6:	0f 87 88 0b 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 1cc:	83 ea 57             	sub    edx,0x57
 1cf:	48 c1 e0 04          	shl    rax,0x4
 1d3:	48 63 d2             	movsxd rdx,edx
 1d6:	48 09 d0             	or     rax,rdx
 1d9:	41 0f be 55 0b       	movsx  edx,BYTE PTR [r13+0xb]
 1de:	8d 4a d0             	lea    ecx,[rdx-0x30]
 1e1:	80 f9 09             	cmp    cl,0x9
 1e4:	0f 86 d9 0b 00 00    	jbe    dc3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdc3>
 1ea:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 1ed:	80 f9 05             	cmp    cl,0x5
 1f0:	0f 87 5e 0b 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 1f6:	83 ea 57             	sub    edx,0x57
 1f9:	48 c1 e0 04          	shl    rax,0x4
 1fd:	48 63 d2             	movsxd rdx,edx
 200:	48 09 d0             	or     rax,rdx
 203:	41 0f be 55 0c       	movsx  edx,BYTE PTR [r13+0xc]
 208:	8d 4a d0             	lea    ecx,[rdx-0x30]
 20b:	80 f9 09             	cmp    cl,0x9
 20e:	0f 86 a7 0b 00 00    	jbe    dbb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdbb>
 214:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 217:	80 f9 05             	cmp    cl,0x5
 21a:	0f 87 34 0b 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 220:	83 ea 57             	sub    edx,0x57
 223:	48 c1 e0 04          	shl    rax,0x4
 227:	48 63 d2             	movsxd rdx,edx
 22a:	48 09 d0             	or     rax,rdx
 22d:	41 0f be 55 0d       	movsx  edx,BYTE PTR [r13+0xd]
 232:	8d 4a d0             	lea    ecx,[rdx-0x30]
 235:	80 f9 09             	cmp    cl,0x9
 238:	0f 86 75 0b 00 00    	jbe    db3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdb3>
 23e:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 241:	80 f9 05             	cmp    cl,0x5
 244:	0f 87 0a 0b 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 24a:	83 ea 57             	sub    edx,0x57
 24d:	48 c1 e0 04          	shl    rax,0x4
 251:	48 63 d2             	movsxd rdx,edx
 254:	48 09 d0             	or     rax,rdx
 257:	41 0f be 55 0e       	movsx  edx,BYTE PTR [r13+0xe]
 25c:	8d 4a d0             	lea    ecx,[rdx-0x30]
 25f:	80 f9 09             	cmp    cl,0x9
 262:	0f 86 43 0b 00 00    	jbe    dab <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdab>
 268:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 26b:	80 f9 05             	cmp    cl,0x5
 26e:	0f 87 e0 0a 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 274:	83 ea 57             	sub    edx,0x57
 277:	48 c1 e0 04          	shl    rax,0x4
 27b:	48 63 d2             	movsxd rdx,edx
 27e:	48 09 d0             	or     rax,rdx
 281:	41 0f be 55 0f       	movsx  edx,BYTE PTR [r13+0xf]
 286:	8d 4a d0             	lea    ecx,[rdx-0x30]
 289:	80 f9 09             	cmp    cl,0x9
 28c:	0f 86 a1 0b 00 00    	jbe    e33 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe33>
 292:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 295:	80 f9 05             	cmp    cl,0x5
 298:	0f 87 b6 0a 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 29e:	83 ea 57             	sub    edx,0x57
 2a1:	48 c1 e0 04          	shl    rax,0x4
 2a5:	48 63 d2             	movsxd rdx,edx
 2a8:	48 09 d0             	or     rax,rdx
 2ab:	41 0f be 55 10       	movsx  edx,BYTE PTR [r13+0x10]
 2b0:	8d 4a d0             	lea    ecx,[rdx-0x30]
 2b3:	80 f9 09             	cmp    cl,0x9
 2b6:	0f 86 87 0b 00 00    	jbe    e43 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe43>
 2bc:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 2bf:	80 f9 05             	cmp    cl,0x5
 2c2:	0f 87 8c 0a 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 2c8:	83 ea 57             	sub    edx,0x57
 2cb:	48 c1 e0 04          	shl    rax,0x4
 2cf:	48 63 d2             	movsxd rdx,edx
 2d2:	48 09 d0             	or     rax,rdx
 2d5:	41 0f be 55 11       	movsx  edx,BYTE PTR [r13+0x11]
 2da:	8d 4a d0             	lea    ecx,[rdx-0x30]
 2dd:	80 f9 09             	cmp    cl,0x9
 2e0:	0f 86 55 0b 00 00    	jbe    e3b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe3b>
 2e6:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 2e9:	80 f9 05             	cmp    cl,0x5
 2ec:	0f 87 62 0a 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 2f2:	83 ea 57             	sub    edx,0x57
 2f5:	48 c1 e0 04          	shl    rax,0x4
 2f9:	48 63 d2             	movsxd rdx,edx
 2fc:	48 09 d0             	or     rax,rdx
 2ff:	41 0f be 55 12       	movsx  edx,BYTE PTR [r13+0x12]
 304:	8d 4a d0             	lea    ecx,[rdx-0x30]
 307:	80 f9 09             	cmp    cl,0x9
 30a:	0f 86 fb 0a 00 00    	jbe    e0b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe0b>
 310:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 313:	80 f9 05             	cmp    cl,0x5
 316:	0f 87 38 0a 00 00    	ja     d54 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd54>
 31c:	83 ea 57             	sub    edx,0x57
 31f:	48 c1 e0 04          	shl    rax,0x4
 323:	48 63 d2             	movsxd rdx,edx
 326:	48 09 d0             	or     rax,rdx
 329:	49 89 c0             	mov    r8,rax
 32c:	b8 01 00 00 00       	mov    eax,0x1
 331:	88 44 24 58          	mov    BYTE PTR [rsp+0x58],al
 335:	41 0f be 45 13       	movsx  eax,BYTE PTR [r13+0x13]
 33a:	8d 50 d0             	lea    edx,[rax-0x30]
 33d:	80 fa 09             	cmp    dl,0x9
 340:	0f 86 e6 09 00 00    	jbe    d2c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd2c>
 346:	8d 50 9f             	lea    edx,[rax-0x61]
 349:	80 fa 05             	cmp    dl,0x5
 34c:	0f 87 d3 09 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 352:	83 e8 57             	sub    eax,0x57
 355:	41 0f be 55 14       	movsx  edx,BYTE PTR [r13+0x14]
 35a:	48 98                	cdqe
 35c:	8d 4a d0             	lea    ecx,[rdx-0x30]
 35f:	80 f9 09             	cmp    cl,0x9
 362:	0f 86 b5 09 00 00    	jbe    d1d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd1d>
 368:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 36b:	80 f9 05             	cmp    cl,0x5
 36e:	0f 87 b1 09 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 374:	83 ea 57             	sub    edx,0x57
 377:	48 c1 e0 04          	shl    rax,0x4
 37b:	48 63 d2             	movsxd rdx,edx
 37e:	48 09 d0             	or     rax,rdx
 381:	41 0f be 55 15       	movsx  edx,BYTE PTR [r13+0x15]
 386:	8d 4a d0             	lea    ecx,[rdx-0x30]
 389:	80 f9 09             	cmp    cl,0x9
 38c:	0f 86 83 09 00 00    	jbe    d15 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd15>
 392:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 395:	80 f9 05             	cmp    cl,0x5
 398:	0f 87 87 09 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 39e:	83 ea 57             	sub    edx,0x57
 3a1:	48 c1 e0 04          	shl    rax,0x4
 3a5:	48 63 d2             	movsxd rdx,edx
 3a8:	48 09 d0             	or     rax,rdx
 3ab:	41 0f be 55 16       	movsx  edx,BYTE PTR [r13+0x16]
 3b0:	8d 4a d0             	lea    ecx,[rdx-0x30]
 3b3:	80 f9 09             	cmp    cl,0x9
 3b6:	0f 86 51 09 00 00    	jbe    d0d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd0d>
 3bc:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 3bf:	80 f9 05             	cmp    cl,0x5
 3c2:	0f 87 5d 09 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 3c8:	83 ea 57             	sub    edx,0x57
 3cb:	48 c1 e0 04          	shl    rax,0x4
 3cf:	48 63 d2             	movsxd rdx,edx
 3d2:	48 09 d0             	or     rax,rdx
 3d5:	41 0f be 55 17       	movsx  edx,BYTE PTR [r13+0x17]
 3da:	8d 4a d0             	lea    ecx,[rdx-0x30]
 3dd:	80 f9 09             	cmp    cl,0x9
 3e0:	0f 86 1f 09 00 00    	jbe    d05 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd05>
 3e6:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 3e9:	80 f9 05             	cmp    cl,0x5
 3ec:	0f 87 33 09 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 3f2:	83 ea 57             	sub    edx,0x57
 3f5:	48 c1 e0 04          	shl    rax,0x4
 3f9:	48 63 d2             	movsxd rdx,edx
 3fc:	48 09 d0             	or     rax,rdx
 3ff:	41 0f be 55 18       	movsx  edx,BYTE PTR [r13+0x18]
 404:	8d 4a d0             	lea    ecx,[rdx-0x30]
 407:	80 f9 09             	cmp    cl,0x9
 40a:	0f 86 c3 09 00 00    	jbe    dd3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdd3>
 410:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 413:	80 f9 05             	cmp    cl,0x5
 416:	0f 87 09 09 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 41c:	83 ea 57             	sub    edx,0x57
 41f:	48 c1 e0 04          	shl    rax,0x4
 423:	48 63 d2             	movsxd rdx,edx
 426:	48 09 d0             	or     rax,rdx
 429:	41 0f be 55 19       	movsx  edx,BYTE PTR [r13+0x19]
 42e:	8d 4a d0             	lea    ecx,[rdx-0x30]
 431:	80 f9 09             	cmp    cl,0x9
 434:	0f 86 c9 09 00 00    	jbe    e03 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe03>
 43a:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 43d:	80 f9 05             	cmp    cl,0x5
 440:	0f 87 df 08 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 446:	83 ea 57             	sub    edx,0x57
 449:	48 c1 e0 04          	shl    rax,0x4
 44d:	48 63 d2             	movsxd rdx,edx
 450:	48 09 d0             	or     rax,rdx
 453:	41 0f be 55 1a       	movsx  edx,BYTE PTR [r13+0x1a]
 458:	8d 4a d0             	lea    ecx,[rdx-0x30]
 45b:	80 f9 09             	cmp    cl,0x9
 45e:	0f 86 97 09 00 00    	jbe    dfb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdfb>
 464:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 467:	80 f9 05             	cmp    cl,0x5
 46a:	0f 87 b5 08 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 470:	83 ea 57             	sub    edx,0x57
 473:	48 c1 e0 04          	shl    rax,0x4
 477:	48 63 d2             	movsxd rdx,edx
 47a:	48 09 d0             	or     rax,rdx
 47d:	41 0f be 55 1b       	movsx  edx,BYTE PTR [r13+0x1b]
 482:	8d 4a d0             	lea    ecx,[rdx-0x30]
 485:	80 f9 09             	cmp    cl,0x9
 488:	0f 86 65 09 00 00    	jbe    df3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdf3>
 48e:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 491:	80 f9 05             	cmp    cl,0x5
 494:	0f 87 8b 08 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 49a:	83 ea 57             	sub    edx,0x57
 49d:	48 c1 e0 04          	shl    rax,0x4
 4a1:	48 63 d2             	movsxd rdx,edx
 4a4:	48 09 d0             	or     rax,rdx
 4a7:	41 0f be 55 1c       	movsx  edx,BYTE PTR [r13+0x1c]
 4ac:	8d 4a d0             	lea    ecx,[rdx-0x30]
 4af:	80 f9 09             	cmp    cl,0x9
 4b2:	0f 86 33 09 00 00    	jbe    deb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xdeb>
 4b8:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 4bb:	80 f9 05             	cmp    cl,0x5
 4be:	0f 87 61 08 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 4c4:	83 ea 57             	sub    edx,0x57
 4c7:	48 c1 e0 04          	shl    rax,0x4
 4cb:	48 63 d2             	movsxd rdx,edx
 4ce:	48 09 d0             	or     rax,rdx
 4d1:	41 0f be 55 1d       	movsx  edx,BYTE PTR [r13+0x1d]
 4d6:	8d 4a d0             	lea    ecx,[rdx-0x30]
 4d9:	80 f9 09             	cmp    cl,0x9
 4dc:	0f 86 01 09 00 00    	jbe    de3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xde3>
 4e2:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 4e5:	80 f9 05             	cmp    cl,0x5
 4e8:	0f 87 37 08 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 4ee:	83 ea 57             	sub    edx,0x57
 4f1:	48 c1 e0 04          	shl    rax,0x4
 4f5:	48 63 d2             	movsxd rdx,edx
 4f8:	48 09 d0             	or     rax,rdx
 4fb:	41 0f be 55 1e       	movsx  edx,BYTE PTR [r13+0x1e]
 500:	8d 4a d0             	lea    ecx,[rdx-0x30]
 503:	80 f9 09             	cmp    cl,0x9
 506:	0f 86 cf 08 00 00    	jbe    ddb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xddb>
 50c:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 50f:	80 f9 05             	cmp    cl,0x5
 512:	0f 87 0d 08 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 518:	83 ea 57             	sub    edx,0x57
 51b:	48 c1 e0 04          	shl    rax,0x4
 51f:	48 63 d2             	movsxd rdx,edx
 522:	48 09 d0             	or     rax,rdx
 525:	41 0f be 55 1f       	movsx  edx,BYTE PTR [r13+0x1f]
 52a:	8d 4a d0             	lea    ecx,[rdx-0x30]
 52d:	80 f9 09             	cmp    cl,0x9
 530:	0f 86 ed 08 00 00    	jbe    e23 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe23>
 536:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 539:	80 f9 05             	cmp    cl,0x5
 53c:	0f 87 e3 07 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 542:	83 ea 57             	sub    edx,0x57
 545:	48 c1 e0 04          	shl    rax,0x4
 549:	48 63 d2             	movsxd rdx,edx
 54c:	48 09 d0             	or     rax,rdx
 54f:	41 0f be 55 20       	movsx  edx,BYTE PTR [r13+0x20]
 554:	8d 4a d0             	lea    ecx,[rdx-0x30]
 557:	80 f9 09             	cmp    cl,0x9
 55a:	0f 86 bb 08 00 00    	jbe    e1b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe1b>
 560:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 563:	80 f9 05             	cmp    cl,0x5
 566:	0f 87 b9 07 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 56c:	83 ea 57             	sub    edx,0x57
 56f:	48 c1 e0 04          	shl    rax,0x4
 573:	48 63 d2             	movsxd rdx,edx
 576:	48 09 d0             	or     rax,rdx
 579:	41 0f be 55 21       	movsx  edx,BYTE PTR [r13+0x21]
 57e:	8d 4a d0             	lea    ecx,[rdx-0x30]
 581:	80 f9 09             	cmp    cl,0x9
 584:	0f 86 d9 08 00 00    	jbe    e63 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe63>
 58a:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 58d:	80 f9 05             	cmp    cl,0x5
 590:	0f 87 8f 07 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 596:	83 ea 57             	sub    edx,0x57
 599:	48 c1 e0 04          	shl    rax,0x4
 59d:	48 63 d2             	movsxd rdx,edx
 5a0:	48 09 d0             	or     rax,rdx
 5a3:	41 0f be 55 22       	movsx  edx,BYTE PTR [r13+0x22]
 5a8:	8d 4a d0             	lea    ecx,[rdx-0x30]
 5ab:	80 f9 09             	cmp    cl,0x9
 5ae:	0f 86 a7 08 00 00    	jbe    e5b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe5b>
 5b4:	8d 4a 9f             	lea    ecx,[rdx-0x61]
 5b7:	80 f9 05             	cmp    cl,0x5
 5ba:	0f 87 65 07 00 00    	ja     d25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd25>
 5c0:	83 ea 57             	sub    edx,0x57
 5c3:	48 c1 e0 04          	shl    rax,0x4
 5c7:	48 63 d2             	movsxd rdx,edx
 5ca:	48 09 d0             	or     rax,rdx
 5cd:	ba 01 00 00 00       	mov    edx,0x1
 5d2:	49 89 c7             	mov    r15,rax
 5d5:	41 0f be 45 24       	movsx  eax,BYTE PTR [r13+0x24]
 5da:	8d 48 d0             	lea    ecx,[rax-0x30]
 5dd:	80 f9 09             	cmp    cl,0x9
 5e0:	0f 86 ff 06 00 00    	jbe    ce5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xce5>
 5e6:	8d 48 9f             	lea    ecx,[rax-0x61]
 5e9:	80 f9 05             	cmp    cl,0x5
 5ec:	0f 87 ec 06 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 5f2:	83 e8 57             	sub    eax,0x57
 5f5:	41 0f be 4d 25       	movsx  ecx,BYTE PTR [r13+0x25]
 5fa:	48 98                	cdqe
 5fc:	8d 71 d0             	lea    esi,[rcx-0x30]
 5ff:	40 80 fe 09          	cmp    sil,0x9
 603:	0f 86 ec 06 00 00    	jbe    cf5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcf5>
 609:	8d 71 9f             	lea    esi,[rcx-0x61]
 60c:	40 80 fe 05          	cmp    sil,0x5
 610:	0f 87 c8 06 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 616:	83 e9 57             	sub    ecx,0x57
 619:	48 c1 e0 04          	shl    rax,0x4
 61d:	48 63 c9             	movsxd rcx,ecx
 620:	48 09 c8             	or     rax,rcx
 623:	41 0f be 4d 26       	movsx  ecx,BYTE PTR [r13+0x26]
 628:	8d 71 d0             	lea    esi,[rcx-0x30]
 62b:	40 80 fe 09          	cmp    sil,0x9
 62f:	0f 86 b8 06 00 00    	jbe    ced <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xced>
 635:	8d 71 9f             	lea    esi,[rcx-0x61]
 638:	40 80 fe 05          	cmp    sil,0x5
 63c:	0f 87 9c 06 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 642:	83 e9 57             	sub    ecx,0x57
 645:	48 c1 e0 04          	shl    rax,0x4
 649:	48 63 c9             	movsxd rcx,ecx
 64c:	48 09 c8             	or     rax,rcx
 64f:	41 0f be 4d 27       	movsx  ecx,BYTE PTR [r13+0x27]
 654:	8d 71 d0             	lea    esi,[rcx-0x30]
 657:	40 80 fe 09          	cmp    sil,0x9
 65b:	0f 86 9c 06 00 00    	jbe    cfd <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcfd>
 661:	8d 71 9f             	lea    esi,[rcx-0x61]
 664:	40 80 fe 05          	cmp    sil,0x5
 668:	0f 87 70 06 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 66e:	83 e9 57             	sub    ecx,0x57
 671:	48 c1 e0 04          	shl    rax,0x4
 675:	48 63 c9             	movsxd rcx,ecx
 678:	48 09 c8             	or     rax,rcx
 67b:	41 0f be 4d 28       	movsx  ecx,BYTE PTR [r13+0x28]
 680:	8d 71 d0             	lea    esi,[rcx-0x30]
 683:	40 80 fe 09          	cmp    sil,0x9
 687:	0f 86 49 06 00 00    	jbe    cd6 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcd6>
 68d:	8d 71 9f             	lea    esi,[rcx-0x61]
 690:	40 80 fe 05          	cmp    sil,0x5
 694:	0f 87 44 06 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 69a:	83 e9 57             	sub    ecx,0x57
 69d:	48 c1 e0 04          	shl    rax,0x4
 6a1:	48 63 c9             	movsxd rcx,ecx
 6a4:	48 09 c8             	or     rax,rcx
 6a7:	41 0f be 4d 29       	movsx  ecx,BYTE PTR [r13+0x29]
 6ac:	8d 71 d0             	lea    esi,[rcx-0x30]
 6af:	40 80 fe 09          	cmp    sil,0x9
 6b3:	0f 86 ea 06 00 00    	jbe    da3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xda3>
 6b9:	8d 71 9f             	lea    esi,[rcx-0x61]
 6bc:	40 80 fe 05          	cmp    sil,0x5
 6c0:	0f 87 18 06 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 6c6:	83 e9 57             	sub    ecx,0x57
 6c9:	48 c1 e0 04          	shl    rax,0x4
 6cd:	48 63 c9             	movsxd rcx,ecx
 6d0:	48 09 c8             	or     rax,rcx
 6d3:	41 0f be 4d 2a       	movsx  ecx,BYTE PTR [r13+0x2a]
 6d8:	8d 71 d0             	lea    esi,[rcx-0x30]
 6db:	40 80 fe 09          	cmp    sil,0x9
 6df:	0f 86 b6 06 00 00    	jbe    d9b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd9b>
 6e5:	8d 71 9f             	lea    esi,[rcx-0x61]
 6e8:	40 80 fe 05          	cmp    sil,0x5
 6ec:	0f 87 ec 05 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 6f2:	83 e9 57             	sub    ecx,0x57
 6f5:	48 c1 e0 04          	shl    rax,0x4
 6f9:	48 63 c9             	movsxd rcx,ecx
 6fc:	48 09 c8             	or     rax,rcx
 6ff:	41 0f be 4d 2b       	movsx  ecx,BYTE PTR [r13+0x2b]
 704:	8d 71 d0             	lea    esi,[rcx-0x30]
 707:	40 80 fe 09          	cmp    sil,0x9
 70b:	0f 86 82 06 00 00    	jbe    d93 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd93>
 711:	8d 71 9f             	lea    esi,[rcx-0x61]
 714:	40 80 fe 05          	cmp    sil,0x5
 718:	0f 87 c0 05 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 71e:	83 e9 57             	sub    ecx,0x57
 721:	48 c1 e0 04          	shl    rax,0x4
 725:	48 63 c9             	movsxd rcx,ecx
 728:	48 09 c8             	or     rax,rcx
 72b:	41 0f be 4d 2c       	movsx  ecx,BYTE PTR [r13+0x2c]
 730:	8d 71 d0             	lea    esi,[rcx-0x30]
 733:	40 80 fe 09          	cmp    sil,0x9
 737:	0f 86 4e 06 00 00    	jbe    d8b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd8b>
 73d:	8d 71 9f             	lea    esi,[rcx-0x61]
 740:	40 80 fe 05          	cmp    sil,0x5
 744:	0f 87 94 05 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 74a:	83 e9 57             	sub    ecx,0x57
 74d:	48 c1 e0 04          	shl    rax,0x4
 751:	48 63 c9             	movsxd rcx,ecx
 754:	48 09 c8             	or     rax,rcx
 757:	41 0f be 4d 2d       	movsx  ecx,BYTE PTR [r13+0x2d]
 75c:	8d 71 d0             	lea    esi,[rcx-0x30]
 75f:	40 80 fe 09          	cmp    sil,0x9
 763:	0f 86 1a 06 00 00    	jbe    d83 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd83>
 769:	8d 71 9f             	lea    esi,[rcx-0x61]
 76c:	40 80 fe 05          	cmp    sil,0x5
 770:	0f 87 68 05 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 776:	83 e9 57             	sub    ecx,0x57
 779:	48 c1 e0 04          	shl    rax,0x4
 77d:	48 63 c9             	movsxd rcx,ecx
 780:	48 09 c8             	or     rax,rcx
 783:	41 0f be 4d 2e       	movsx  ecx,BYTE PTR [r13+0x2e]
 788:	8d 71 d0             	lea    esi,[rcx-0x30]
 78b:	40 80 fe 09          	cmp    sil,0x9
 78f:	0f 86 e6 05 00 00    	jbe    d7b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd7b>
 795:	8d 71 9f             	lea    esi,[rcx-0x61]
 798:	40 80 fe 05          	cmp    sil,0x5
 79c:	0f 87 3c 05 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 7a2:	83 e9 57             	sub    ecx,0x57
 7a5:	48 c1 e0 04          	shl    rax,0x4
 7a9:	48 63 c9             	movsxd rcx,ecx
 7ac:	48 09 c8             	or     rax,rcx
 7af:	41 0f be 4d 2f       	movsx  ecx,BYTE PTR [r13+0x2f]
 7b4:	8d 71 d0             	lea    esi,[rcx-0x30]
 7b7:	40 80 fe 09          	cmp    sil,0x9
 7bb:	0f 86 b2 05 00 00    	jbe    d73 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd73>
 7c1:	8d 71 9f             	lea    esi,[rcx-0x61]
 7c4:	40 80 fe 05          	cmp    sil,0x5
 7c8:	0f 87 10 05 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 7ce:	83 e9 57             	sub    ecx,0x57
 7d1:	48 c1 e0 04          	shl    rax,0x4
 7d5:	48 63 c9             	movsxd rcx,ecx
 7d8:	48 09 c8             	or     rax,rcx
 7db:	41 0f be 4d 30       	movsx  ecx,BYTE PTR [r13+0x30]
 7e0:	8d 71 d0             	lea    esi,[rcx-0x30]
 7e3:	40 80 fe 09          	cmp    sil,0x9
 7e7:	0f 86 3e 06 00 00    	jbe    e2b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe2b>
 7ed:	8d 71 9f             	lea    esi,[rcx-0x61]
 7f0:	40 80 fe 05          	cmp    sil,0x5
 7f4:	0f 87 e4 04 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 7fa:	83 e9 57             	sub    ecx,0x57
 7fd:	48 c1 e0 04          	shl    rax,0x4
 801:	48 63 c9             	movsxd rcx,ecx
 804:	48 09 c8             	or     rax,rcx
 807:	41 0f be 4d 31       	movsx  ecx,BYTE PTR [r13+0x31]
 80c:	8d 71 d0             	lea    esi,[rcx-0x30]
 80f:	40 80 fe 09          	cmp    sil,0x9
 813:	0f 86 3a 06 00 00    	jbe    e53 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe53>
 819:	8d 71 9f             	lea    esi,[rcx-0x61]
 81c:	40 80 fe 05          	cmp    sil,0x5
 820:	0f 87 b8 04 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 826:	83 e9 57             	sub    ecx,0x57
 829:	48 c1 e0 04          	shl    rax,0x4
 82d:	48 63 c9             	movsxd rcx,ecx
 830:	48 09 c8             	or     rax,rcx
 833:	41 0f be 4d 32       	movsx  ecx,BYTE PTR [r13+0x32]
 838:	8d 71 d0             	lea    esi,[rcx-0x30]
 83b:	40 80 fe 09          	cmp    sil,0x9
 83f:	0f 86 06 06 00 00    	jbe    e4b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe4b>
 845:	8d 71 9f             	lea    esi,[rcx-0x61]
 848:	40 80 fe 05          	cmp    sil,0x5
 84c:	0f 87 8c 04 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 852:	83 e9 57             	sub    ecx,0x57
 855:	48 c1 e0 04          	shl    rax,0x4
 859:	48 63 c9             	movsxd rcx,ecx
 85c:	48 09 c8             	or     rax,rcx
 85f:	41 0f be 4d 33       	movsx  ecx,BYTE PTR [r13+0x33]
 864:	8d 71 d0             	lea    esi,[rcx-0x30]
 867:	40 80 fe 09          	cmp    sil,0x9
 86b:	0f 86 a2 05 00 00    	jbe    e13 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xe13>
 871:	8d 71 9f             	lea    esi,[rcx-0x61]
 874:	40 80 fe 05          	cmp    sil,0x5
 878:	0f 87 60 04 00 00    	ja     cde <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcde>
 87e:	83 e9 57             	sub    ecx,0x57
 881:	48 c1 e0 04          	shl    rax,0x4
 885:	48 63 c9             	movsxd rcx,ecx
 888:	48 09 c8             	or     rax,rcx
 88b:	49 89 c1             	mov    r9,rax
 88e:	b8 01 00 00 00       	mov    eax,0x1
 893:	80 7c 24 58 00       	cmp    BYTE PTR [rsp+0x58],0x0
 898:	88 44 24 68          	mov    BYTE PTR [rsp+0x68],al
 89c:	0f 84 8d f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8a2:	84 d2                	test   dl,dl
 8a4:	0f 84 85 f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8aa:	4d 09 f8             	or     r8,r15
 8ad:	0f 84 7c f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8b3:	84 c0                	test   al,al
 8b5:	0f 84 74 f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8bb:	4d 85 c9             	test   r9,r9
 8be:	0f 84 6b f7 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8c4:	41 0f b6 45 35       	movzx  eax,BYTE PTR [r13+0x35]
 8c9:	8d 50 d0             	lea    edx,[rax-0x30]
 8cc:	80 fa 09             	cmp    dl,0x9
 8cf:	76 0b                	jbe    8dc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x8dc>
 8d1:	83 e8 61             	sub    eax,0x61
 8d4:	3c 05                	cmp    al,0x5
 8d6:	0f 87 53 f7 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8dc:	41 0f b6 45 36       	movzx  eax,BYTE PTR [r13+0x36]
 8e1:	8d 50 d0             	lea    edx,[rax-0x30]
 8e4:	80 fa 09             	cmp    dl,0x9
 8e7:	76 0b                	jbe    8f4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x8f4>
 8e9:	83 e8 61             	sub    eax,0x61
 8ec:	3c 05                	cmp    al,0x5
 8ee:	0f 87 3b f7 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 8f4:	48 8d 44 24 40       	lea    rax,[rsp+0x40]
 8f9:	4c 8d 74 24 70       	lea    r14,[rsp+0x70]
 8fe:	48 8d bc 24 80 00 00 	lea    rdi,[rsp+0x80]
 905:	00 
 906:	ba 02 00 00 00       	mov    edx,0x2
 90b:	c4 e1 f9 6e c0       	vmovq  xmm0,rax
 910:	48 8d 44 24 38       	lea    rax,[rsp+0x38]
 915:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 91c <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x91c>
 91c:	4c 89 f6             	mov    rsi,r14
 91f:	c4 e3 f9 22 c0 01    	vpinsrq xmm0,xmm0,rax,0x1
 925:	48 c7 44 24 38 38 00 	mov    QWORD PTR [rsp+0x38],0x38
 92c:	00 00 
 92e:	c5 f9 7f 44 24 70    	vmovdqa XMMWORD PTR [rsp+0x70],xmm0
 934:	e8 00 00 00 00       	call   939 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x939>
 939:	80 bc 24 90 00 00 00 	cmp    BYTE PTR [rsp+0x90],0x0
 940:	00 
 941:	0f 84 e8 f6 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 947:	48 8b 84 24 80 00 00 	mov    rax,QWORD PTR [rsp+0x80]
 94e:	00 
 94f:	48 85 c0             	test   rax,rax
 952:	0f 84 d7 f6 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 958:	48 8b 8c 24 88 00 00 	mov    rcx,QWORD PTR [rsp+0x88]
 95f:	00 
 960:	31 d2                	xor    edx,edx
 962:	48 8d 34 01          	lea    rsi,[rcx+rax*1]
 966:	eb 1f                	jmp    987 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x987>
 968:	0f be 01             	movsx  eax,BYTE PTR [rcx]
 96b:	48 ff c1             	inc    rcx
 96e:	8d 78 d0             	lea    edi,[rax-0x30]
 971:	40 80 ff 09          	cmp    dil,0x9
 975:	0f 87 b4 f6 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 97b:	48 6b d2 0a          	imul   rdx,rdx,0xa
 97f:	83 e8 30             	sub    eax,0x30
 982:	48 98                	cdqe
 984:	48 01 c2             	add    rdx,rax
 987:	48 39 ce             	cmp    rsi,rcx
 98a:	75 dc                	jne    968 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x968>
 98c:	c4 c1 f9 6e e7       	vmovq  xmm4,r15
 991:	c4 e3 d9 22 c2 01    	vpinsrq xmm0,xmm4,rdx,0x1
 997:	48 85 d2             	test   rdx,rdx
 99a:	0f 84 8f f6 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 9a0:	48 8d bc 24 a0 00 00 	lea    rdi,[rsp+0xa0]
 9a7:	00 
 9a8:	ba 02 00 00 00       	mov    edx,0x2
 9ad:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 9b4 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x9b4>
 9b4:	4c 89 f6             	mov    rsi,r14
 9b7:	c5 f9 7f 44 24 10    	vmovdqa XMMWORD PTR [rsp+0x10],xmm0
 9bd:	e8 00 00 00 00       	call   9c2 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x9c2>
 9c2:	80 bc 24 b0 00 00 00 	cmp    BYTE PTR [rsp+0xb0],0x0
 9c9:	00 
 9ca:	0f 84 5f f6 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 9d0:	48 8b 84 24 a0 00 00 	mov    rax,QWORD PTR [rsp+0xa0]
 9d7:	00 
 9d8:	48 85 c0             	test   rax,rax
 9db:	0f 84 4e f6 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 9e1:	48 8b 94 24 a8 00 00 	mov    rdx,QWORD PTR [rsp+0xa8]
 9e8:	00 
 9e9:	c5 f9 6f 44 24 10    	vmovdqa xmm0,XMMWORD PTR [rsp+0x10]
 9ef:	48 8d 0c 02          	lea    rcx,[rdx+rax*1]
 9f3:	31 c0                	xor    eax,eax
 9f5:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
 9fa:	eb 26                	jmp    a22 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xa22>
 9fc:	0f be 02             	movsx  eax,BYTE PTR [rdx]
 9ff:	48 ff c2             	inc    rdx
 a02:	8d 70 d0             	lea    esi,[rax-0x30]
 a05:	40 80 fe 09          	cmp    sil,0x9
 a09:	0f 87 20 f6 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 a0f:	4c 6b 7c 24 20 0a    	imul   r15,QWORD PTR [rsp+0x20],0xa
 a15:	83 e8 30             	sub    eax,0x30
 a18:	48 98                	cdqe
 a1a:	4c 01 f8             	add    rax,r15
 a1d:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
 a22:	48 39 d1             	cmp    rcx,rdx
 a25:	75 d5                	jne    9fc <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x9fc>
 a27:	48 8b 44 24 20       	mov    rax,QWORD PTR [rsp+0x20]
 a2c:	48 83 e8 64          	sub    rax,0x64
 a30:	48 3d f3 01 00 00    	cmp    rax,0x1f3
 a36:	0f 87 f3 f5 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 a3c:	48 8d bc 24 c0 00 00 	lea    rdi,[rsp+0xc0]
 a43:	00 
 a44:	ba 02 00 00 00       	mov    edx,0x2
 a49:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # a50 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xa50>
 a50:	4c 89 f6             	mov    rsi,r14
 a53:	c5 f9 7f 44 24 10    	vmovdqa XMMWORD PTR [rsp+0x10],xmm0
 a59:	e8 00 00 00 00       	call   a5e <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xa5e>
 a5e:	80 bc 24 d0 00 00 00 	cmp    BYTE PTR [rsp+0xd0],0x0
 a65:	00 
 a66:	0f 84 c3 f5 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 a6c:	48 8b 84 24 c0 00 00 	mov    rax,QWORD PTR [rsp+0xc0]
 a73:	00 
 a74:	48 85 c0             	test   rax,rax
 a77:	0f 84 b2 f5 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 a7d:	48 8b 8c 24 c8 00 00 	mov    rcx,QWORD PTR [rsp+0xc8]
 a84:	00 
 a85:	c5 f9 6f 44 24 10    	vmovdqa xmm0,XMMWORD PTR [rsp+0x10]
 a8b:	48 8d 34 01          	lea    rsi,[rcx+rax*1]
 a8f:	31 c0                	xor    eax,eax
 a91:	eb 20                	jmp    ab3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xab3>
 a93:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 a96:	48 ff c1             	inc    rcx
 a99:	8d 7a d0             	lea    edi,[rdx-0x30]
 a9c:	40 80 ff 09          	cmp    dil,0x9
 aa0:	0f 87 89 f5 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 aa6:	48 6b c0 0a          	imul   rax,rax,0xa
 aaa:	83 ea 30             	sub    edx,0x30
 aad:	48 63 d2             	movsxd rdx,edx
 ab0:	48 01 d0             	add    rax,rdx
 ab3:	48 39 ce             	cmp    rsi,rcx
 ab6:	75 db                	jne    a93 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xa93>
 ab8:	41 8b 54 24 18       	mov    edx,DWORD PTR [r12+0x18]
 abd:	48 39 c2             	cmp    rdx,rax
 ac0:	0f 82 69 f5 ff ff    	jb     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 ac6:	48 8d bc 24 e0 00 00 	lea    rdi,[rsp+0xe0]
 acd:	00 
 ace:	ba 02 00 00 00       	mov    edx,0x2
 ad3:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # ada <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xada>
 ada:	4c 89 f6             	mov    rsi,r14
 add:	c5 f9 7f 04 24       	vmovdqa XMMWORD PTR [rsp],xmm0
 ae2:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 ae7:	e8 00 00 00 00       	call   aec <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xaec>
 aec:	80 bc 24 f0 00 00 00 	cmp    BYTE PTR [rsp+0xf0],0x0
 af3:	00 
 af4:	0f 84 35 f5 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 afa:	48 8b 94 24 e0 00 00 	mov    rdx,QWORD PTR [rsp+0xe0]
 b01:	00 
 b02:	48 8b 8c 24 e8 00 00 	mov    rcx,QWORD PTR [rsp+0xe8]
 b09:	00 
 b0a:	48 85 d2             	test   rdx,rdx
 b0d:	0f 84 1c f5 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 b13:	c5 f9 6f 04 24       	vmovdqa xmm0,XMMWORD PTR [rsp]
 b18:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 b1d:	48 8d 3c 11          	lea    rdi,[rcx+rdx*1]
 b21:	31 f6                	xor    esi,esi
 b23:	eb 21                	jmp    b46 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xb46>
 b25:	0f be 11             	movsx  edx,BYTE PTR [rcx]
 b28:	48 ff c1             	inc    rcx
 b2b:	44 8d 42 d0          	lea    r8d,[rdx-0x30]
 b2f:	41 80 f8 09          	cmp    r8b,0x9
 b33:	0f 87 f6 f4 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 b39:	48 6b f6 0a          	imul   rsi,rsi,0xa
 b3d:	83 ea 30             	sub    edx,0x30
 b40:	48 63 d2             	movsxd rdx,edx
 b43:	48 01 d6             	add    rsi,rdx
 b46:	48 39 f9             	cmp    rcx,rdi
 b49:	75 da                	jne    b25 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xb25>
 b4b:	c4 e1 f9 6e d8       	vmovq  xmm3,rax
 b50:	41 8b 44 24 0c       	mov    eax,DWORD PTR [r12+0xc]
 b55:	c4 e3 e1 22 ce 01    	vpinsrq xmm1,xmm3,rsi,0x1
 b5b:	62 f2 7e 08 35 c9    	vpmovqd xmm1,xmm1
 b61:	c4 c1 f9 7e cf       	vmovq  r15,xmm1
 b66:	48 39 f0             	cmp    rax,rsi
 b69:	0f 82 c0 f4 ff ff    	jb     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 b6f:	48 8d bc 24 00 01 00 	lea    rdi,[rsp+0x100]
 b76:	00 
 b77:	ba 02 00 00 00       	mov    edx,0x2
 b7c:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # b83 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xb83>
 b83:	4c 89 f6             	mov    rsi,r14
 b86:	c5 f9 7f 44 24 10    	vmovdqa XMMWORD PTR [rsp+0x10],xmm0
 b8c:	e8 00 00 00 00       	call   b91 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xb91>
 b91:	80 bc 24 10 01 00 00 	cmp    BYTE PTR [rsp+0x110],0x0
 b98:	00 
 b99:	0f 84 90 f4 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 b9f:	48 8b 84 24 00 01 00 	mov    rax,QWORD PTR [rsp+0x100]
 ba6:	00 
 ba7:	48 8b 94 24 08 01 00 	mov    rdx,QWORD PTR [rsp+0x108]
 bae:	00 
 baf:	48 85 c0             	test   rax,rax
 bb2:	0f 84 77 f4 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 bb8:	c5 f9 6f 44 24 10    	vmovdqa xmm0,XMMWORD PTR [rsp+0x10]
 bbe:	48 8d 34 02          	lea    rsi,[rdx+rax*1]
 bc2:	31 c9                	xor    ecx,ecx
 bc4:	eb 1f                	jmp    be5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xbe5>
 bc6:	0f be 02             	movsx  eax,BYTE PTR [rdx]
 bc9:	48 ff c2             	inc    rdx
 bcc:	8d 78 d0             	lea    edi,[rax-0x30]
 bcf:	40 80 ff 09          	cmp    dil,0x9
 bd3:	0f 87 56 f4 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 bd9:	48 6b c9 0a          	imul   rcx,rcx,0xa
 bdd:	83 e8 30             	sub    eax,0x30
 be0:	48 98                	cdqe
 be2:	48 01 c1             	add    rcx,rax
 be5:	48 39 f2             	cmp    rdx,rsi
 be8:	75 dc                	jne    bc6 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xbc6>
 bea:	c5 fa 7e 54 24 20    	vmovq  xmm2,QWORD PTR [rsp+0x20]
 bf0:	c4 e3 e9 22 c9 01    	vpinsrq xmm1,xmm2,rcx,0x1
 bf6:	62 f2 7e 08 34 c9    	vpmovqw xmm1,xmm1
 bfc:	c4 c1 79 7e cc       	vmovd  r12d,xmm1
 c01:	48 83 f9 03          	cmp    rcx,0x3
 c05:	0f 87 24 f4 ff ff    	ja     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 c0b:	48 8d bc 24 20 01 00 	lea    rdi,[rsp+0x120]
 c12:	00 
 c13:	ba 04 00 00 00       	mov    edx,0x4
 c18:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # c1f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xc1f>
 c1f:	4c 89 f6             	mov    rsi,r14
 c22:	c5 f9 7f 44 24 20    	vmovdqa XMMWORD PTR [rsp+0x20],xmm0
 c28:	e8 00 00 00 00       	call   c2d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xc2d>
 c2d:	80 bc 24 30 01 00 00 	cmp    BYTE PTR [rsp+0x130],0x0
 c34:	00 
 c35:	0f 84 f4 f3 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 c3b:	48 8b 54 24 38       	mov    rdx,QWORD PTR [rsp+0x38]
 c40:	48 8b 7c 24 40       	mov    rdi,QWORD PTR [rsp+0x40]
 c45:	48 83 c9 ff          	or     rcx,0xffffffffffffffff
 c49:	4c 89 ee             	mov    rsi,r13
 c4c:	e8 00 00 00 00       	call   c51 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xc51>
 c51:	48 89 c1             	mov    rcx,rax
 c54:	48 85 c0             	test   rax,rax
 c57:	0f 84 d2 f3 ff ff    	je     2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 c5d:	80 3a 2f             	cmp    BYTE PTR [rdx],0x2f
 c60:	c5 f9 6f 44 24 20    	vmovdqa xmm0,XMMWORD PTR [rsp+0x20]
 c66:	0f 85 c3 f3 ff ff    	jne    2f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
 c6c:	48 8b 84 24 20 01 00 	mov    rax,QWORD PTR [rsp+0x120]
 c73:	00 
 c74:	c5 f9 7f 84 24 40 01 	vmovdqa XMMWORD PTR [rsp+0x140],xmm0
 c7b:	00 00 
 c7d:	4c 89 bc 24 50 01 00 	mov    QWORD PTR [rsp+0x150],r15
 c84:	00 
 c85:	44 89 a4 24 58 01 00 	mov    DWORD PTR [rsp+0x158],r12d
 c8c:	00 
 c8d:	48 89 8c 24 70 01 00 	mov    QWORD PTR [rsp+0x170],rcx
 c94:	00 
 c95:	48 89 94 24 78 01 00 	mov    QWORD PTR [rsp+0x178],rdx
 c9c:	00 
 c9d:	48 c7 03 01 00 00 00 	mov    QWORD PTR [rbx],0x1
 ca4:	48 89 84 24 60 01 00 	mov    QWORD PTR [rsp+0x160],rax
 cab:	00 
 cac:	48 8b 84 24 28 01 00 	mov    rax,QWORD PTR [rsp+0x128]
 cb3:	00 
 cb4:	48 89 84 24 68 01 00 	mov    QWORD PTR [rsp+0x168],rax
 cbb:	00 
 cbc:	62 f1 fe 48 6f 6c 24 	vmovdqu64 zmm5,ZMMWORD PTR [rsp+0x140]
 cc3:	05 
 cc4:	62 f1 fe 48 7f ab 08 	vmovdqu64 ZMMWORD PTR [rbx+0x8],zmm5
 ccb:	00 00 00 
 cce:	c5 f8 77             	vzeroupper
 cd1:	e9 84 f3 ff ff       	jmp    5a <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x5a>
 cd6:	83 e9 30             	sub    ecx,0x30
 cd9:	e9 bf f9 ff ff       	jmp    69d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x69d>
 cde:	31 c0                	xor    eax,eax
 ce0:	e9 ae fb ff ff       	jmp    893 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x893>
 ce5:	83 e8 30             	sub    eax,0x30
 ce8:	e9 08 f9 ff ff       	jmp    5f5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x5f5>
 ced:	83 e9 30             	sub    ecx,0x30
 cf0:	e9 50 f9 ff ff       	jmp    645 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x645>
 cf5:	83 e9 30             	sub    ecx,0x30
 cf8:	e9 1c f9 ff ff       	jmp    619 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x619>
 cfd:	83 e9 30             	sub    ecx,0x30
 d00:	e9 6c f9 ff ff       	jmp    671 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x671>
 d05:	83 ea 30             	sub    edx,0x30
 d08:	e9 e8 f6 ff ff       	jmp    3f5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x3f5>
 d0d:	83 ea 30             	sub    edx,0x30
 d10:	e9 b6 f6 ff ff       	jmp    3cb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x3cb>
 d15:	83 ea 30             	sub    edx,0x30
 d18:	e9 84 f6 ff ff       	jmp    3a1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x3a1>
 d1d:	83 ea 30             	sub    edx,0x30
 d20:	e9 52 f6 ff ff       	jmp    377 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x377>
 d25:	31 d2                	xor    edx,edx
 d27:	e9 a9 f8 ff ff       	jmp    5d5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x5d5>
 d2c:	83 e8 30             	sub    eax,0x30
 d2f:	e9 21 f6 ff ff       	jmp    355 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x355>
 d34:	83 ea 30             	sub    edx,0x30
 d37:	e9 15 f4 ff ff       	jmp    151 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x151>
 d3c:	83 ea 30             	sub    edx,0x30
 d3f:	e9 e3 f3 ff ff       	jmp    127 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x127>
 d44:	83 ea 30             	sub    edx,0x30
 d47:	e9 b1 f3 ff ff       	jmp    fd <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xfd>
 d4c:	83 ea 30             	sub    edx,0x30
 d4f:	e9 7f f3 ff ff       	jmp    d3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xd3>
 d54:	31 c0                	xor    eax,eax
 d56:	e9 d6 f5 ff ff       	jmp    331 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x331>
 d5b:	83 e8 30             	sub    eax,0x30
 d5e:	e9 4e f3 ff ff       	jmp    b1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xb1>
 d63:	83 ea 30             	sub    edx,0x30
 d66:	e9 3a f4 ff ff       	jmp    1a5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1a5>
 d6b:	83 ea 30             	sub    edx,0x30
 d6e:	e9 08 f4 ff ff       	jmp    17b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x17b>
 d73:	83 e9 30             	sub    ecx,0x30
 d76:	e9 56 fa ff ff       	jmp    7d1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x7d1>
 d7b:	83 e9 30             	sub    ecx,0x30
 d7e:	e9 22 fa ff ff       	jmp    7a5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x7a5>
 d83:	83 e9 30             	sub    ecx,0x30
 d86:	e9 ee f9 ff ff       	jmp    779 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x779>
 d8b:	83 e9 30             	sub    ecx,0x30
 d8e:	e9 ba f9 ff ff       	jmp    74d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x74d>
 d93:	83 e9 30             	sub    ecx,0x30
 d96:	e9 86 f9 ff ff       	jmp    721 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x721>
 d9b:	83 e9 30             	sub    ecx,0x30
 d9e:	e9 52 f9 ff ff       	jmp    6f5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x6f5>
 da3:	83 e9 30             	sub    ecx,0x30
 da6:	e9 1e f9 ff ff       	jmp    6c9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x6c9>
 dab:	83 ea 30             	sub    edx,0x30
 dae:	e9 c4 f4 ff ff       	jmp    277 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x277>
 db3:	83 ea 30             	sub    edx,0x30
 db6:	e9 92 f4 ff ff       	jmp    24d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x24d>
 dbb:	83 ea 30             	sub    edx,0x30
 dbe:	e9 60 f4 ff ff       	jmp    223 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x223>
 dc3:	83 ea 30             	sub    edx,0x30
 dc6:	e9 2e f4 ff ff       	jmp    1f9 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1f9>
 dcb:	83 ea 30             	sub    edx,0x30
 dce:	e9 fc f3 ff ff       	jmp    1cf <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1cf>
 dd3:	83 ea 30             	sub    edx,0x30
 dd6:	e9 44 f6 ff ff       	jmp    41f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x41f>
 ddb:	83 ea 30             	sub    edx,0x30
 dde:	e9 38 f7 ff ff       	jmp    51b <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x51b>
 de3:	83 ea 30             	sub    edx,0x30
 de6:	e9 06 f7 ff ff       	jmp    4f1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x4f1>
 deb:	83 ea 30             	sub    edx,0x30
 dee:	e9 d4 f6 ff ff       	jmp    4c7 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x4c7>
 df3:	83 ea 30             	sub    edx,0x30
 df6:	e9 a2 f6 ff ff       	jmp    49d <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x49d>
 dfb:	83 ea 30             	sub    edx,0x30
 dfe:	e9 70 f6 ff ff       	jmp    473 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x473>
 e03:	83 ea 30             	sub    edx,0x30
 e06:	e9 3e f6 ff ff       	jmp    449 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x449>
 e0b:	83 ea 30             	sub    edx,0x30
 e0e:	e9 0c f5 ff ff       	jmp    31f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x31f>
 e13:	83 e9 30             	sub    ecx,0x30
 e16:	e9 66 fa ff ff       	jmp    881 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x881>
 e1b:	83 ea 30             	sub    edx,0x30
 e1e:	e9 4c f7 ff ff       	jmp    56f <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x56f>
 e23:	83 ea 30             	sub    edx,0x30
 e26:	e9 1a f7 ff ff       	jmp    545 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x545>
 e2b:	83 e9 30             	sub    ecx,0x30
 e2e:	e9 ca f9 ff ff       	jmp    7fd <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x7fd>
 e33:	83 ea 30             	sub    edx,0x30
 e36:	e9 66 f4 ff ff       	jmp    2a1 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2a1>
 e3b:	83 ea 30             	sub    edx,0x30
 e3e:	e9 b2 f4 ff ff       	jmp    2f5 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2f5>
 e43:	83 ea 30             	sub    edx,0x30
 e46:	e9 80 f4 ff ff       	jmp    2cb <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2cb>
 e4b:	83 e9 30             	sub    ecx,0x30
 e4e:	e9 02 fa ff ff       	jmp    855 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x855>
 e53:	83 e9 30             	sub    ecx,0x30
 e56:	e9 ce f9 ff ff       	jmp    829 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x829>
 e5b:	83 ea 30             	sub    edx,0x30
 e5e:	e9 60 f7 ff ff       	jmp    5c3 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x5c3>
 e63:	83 ea 30             	sub    edx,0x30
 e66:	e9 2e f7 ff ff       	jmp    599 <hotpath::episode21::(anonymous namespace)::ProductionSpanWireParser::ParseStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x599>

Disassembly of section .text._ZN7hotpath9episode2124EvaluateResolvedRouteSloERKNS0_22TelemetryPolicyCatalogENS0_21ResolvedRouteSloQueryE:

0000000000000000 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	48 89 fb             	mov    rbx,rdi
  14:	48 83 e4 c0          	and    rsp,0xffffffffffffffc0
  18:	48 81 ec 00 01 00 00 	sub    rsp,0x100
  1f:	44 0f b6 67 38       	movzx  r12d,BYTE PTR [rdi+0x38]
  24:	4c 8b 6d 10          	mov    r13,QWORD PTR [rbp+0x10]
  28:	48 8b 75 18          	mov    rsi,QWORD PTR [rbp+0x18]
  2c:	8b 0f                	mov    ecx,DWORD PTR [rdi]
  2e:	44 8b 77 04          	mov    r14d,DWORD PTR [rdi+0x4]
  32:	41 80 fc 01          	cmp    r12b,0x1
  36:	0f 86 84 02 00 00    	jbe    2c0 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x2c0>
  3c:	4c 8b 4f 40          	mov    r9,QWORD PTR [rdi+0x40]
  40:	0f b6 7f 39          	movzx  edi,BYTE PTR [rdi+0x39]
  44:	41 0f 18 19          	prefetcht2 BYTE PTR [r9]
  48:	49 83 fd 08          	cmp    r13,0x8
  4c:	76 72                	jbe    c0 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0xc0>
  4e:	49 83 fd 10          	cmp    r13,0x10
  52:	0f 86 d8 02 00 00    	jbe    330 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x330>
  58:	49 83 fd 20          	cmp    r13,0x20
  5c:	0f 87 ce 00 00 00    	ja     130 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x130>
  62:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 69 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x69>
  69:	49 ba 44 73 70 03 2e 	movabs r10,0x13198a2e03707344
  70:	8a 19 13 
  73:	4c 33 16             	xor    r10,QWORD PTR [rsi]
  76:	4a 33 3c 28          	xor    rdi,QWORD PTR [rax+r13*1]
  7a:	48 8b 46 08          	mov    rax,QWORD PTR [rsi+0x8]
  7e:	48 31 f8             	xor    rax,rdi
  81:	48 89 c2             	mov    rdx,rax
  84:	48 b8 89 6c 4e ec 98 	movabs rax,0x82efa98ec4e6c89
  8b:	fa 2e 08 
  8e:	c4 42 ab f6 da       	mulx   r11,r10,r10
  93:	4a 8d 54 2e f0       	lea    rdx,[rsi+r13*1-0x10]
  98:	48 33 02             	xor    rax,QWORD PTR [rdx]
  9b:	48 33 7a 08          	xor    rdi,QWORD PTR [rdx+0x8]
  9f:	48 f7 e7             	mul    rdi
  a2:	48 89 44 24 70       	mov    QWORD PTR [rsp+0x70],rax
  a7:	48 8b 44 24 70       	mov    rax,QWORD PTR [rsp+0x70]
  ac:	48 89 54 24 78       	mov    QWORD PTR [rsp+0x78],rdx
  b1:	4c 31 da             	xor    rdx,r11
  b4:	49 31 c2             	xor    r10,rax
  b7:	49 31 d2             	xor    r10,rdx
  ba:	eb 5b                	jmp    117 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x117>
  bc:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
  c0:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # c7 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0xc7>
  c7:	4a 33 3c 28          	xor    rdi,QWORD PTR [rax+r13*1]
  cb:	49 89 fa             	mov    r10,rdi
  ce:	49 83 fd 03          	cmp    r13,0x3
  d2:	0f 87 f8 01 00 00    	ja     2d0 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x2d0>
  d8:	b8 57 00 00 00       	mov    eax,0x57
  dd:	4d 85 ed             	test   r13,r13
  e0:	74 1d                	je     ff <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0xff>
  e2:	0f b6 16             	movzx  edx,BYTE PTR [rsi]
  e5:	42 0f b6 44 2e ff    	movzx  eax,BYTE PTR [rsi+r13*1-0x1]
  eb:	c1 e2 10             	shl    edx,0x10
  ee:	09 d0                	or     eax,edx
  f0:	4c 89 ea             	mov    rdx,r13
  f3:	48 d1 ea             	shr    rdx,1
  f6:	0f b6 14 16          	movzx  edx,BYTE PTR [rsi+rdx*1]
  fa:	c1 e2 08             	shl    edx,0x8
  fd:	09 d0                	or     eax,edx
  ff:	49 31 c2             	xor    r10,rax
 102:	48 b8 f5 8c 1e de e0 	movabs rax,0x79d5f9e0de1e8cf5
 109:	f9 d5 79 
 10c:	4c 89 d2             	mov    rdx,r10
 10f:	c4 62 ab f6 d8       	mulx   r11,r10,rax
 114:	4d 31 da             	xor    r10,r11
 117:	4c 89 d0             	mov    rax,r10
 11a:	45 0f b6 fc          	movzx  r15d,r12b
 11e:	c4 42 98 f5 e2       	bzhi   r12,r10,r12
 123:	48 c1 e8 39          	shr    rax,0x39
 127:	eb 33                	jmp    15c <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x15c>
 129:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 130:	4c 89 ea             	mov    rdx,r13
 133:	89 4c 24 68          	mov    DWORD PTR [rsp+0x68],ecx
 137:	48 89 74 24 70       	mov    QWORD PTR [rsp+0x70],rsi
 13c:	e8 00 00 00 00       	call   141 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x141>
 141:	44 0f b6 7b 38       	movzx  r15d,BYTE PTR [rbx+0x38]
 146:	4c 8b 4b 40          	mov    r9,QWORD PTR [rbx+0x40]
 14a:	8b 4c 24 68          	mov    ecx,DWORD PTR [rsp+0x68]
 14e:	48 8b 74 24 70       	mov    rsi,QWORD PTR [rsp+0x70]
 153:	c4 62 80 f5 e0       	bzhi   r12,rax,r15
 158:	48 c1 e8 39          	shr    rax,0x39
 15c:	62 f2 7d 08 7a c0    	vpbroadcastb xmm0,eax
 162:	4c 8b 53 48          	mov    r10,QWORD PTR [rbx+0x48]
 166:	45 31 db             	xor    r11d,r11d
 169:	c4 81 7a 6f 0c 21    	vmovdqu xmm1,XMMWORD PTR [r9+r12*1]
 16f:	4b 8d 04 64          	lea    rax,[r12+r12*2]
 173:	48 c1 e0 04          	shl    rax,0x4
 177:	41 0f 18 0c 02       	prefetcht0 BYTE PTR [r10+rax*1]
 17c:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
 180:	c5 79 d7 c2          	vpmovmskb r8d,xmm2
 184:	45 85 c0             	test   r8d,r8d
 187:	74 37                	je     1c0 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x1c0>
 189:	f3 41 0f bc c0       	tzcnt  eax,r8d
 18e:	4c 01 e0             	add    rax,r12
 191:	c4 e2 80 f5 c0       	bzhi   rax,rax,r15
 196:	48 8d 1c 40          	lea    rbx,[rax+rax*2]
 19a:	48 c1 e3 04          	shl    rbx,0x4
 19e:	4c 01 d3             	add    rbx,r10
 1a1:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
 1a4:	4c 39 6b 08          	cmp    QWORD PTR [rbx+0x8],r13
 1a8:	74 36                	je     1e0 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x1e0>
 1aa:	c4 c2 38 f3 c8       	blsr   r8d,r8d
 1af:	75 d8                	jne    189 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x189>
 1b1:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1b8:	00 00 00 00 
 1bc:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 1c0:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 1c5:	c5 f9 d7 c1          	vpmovmskb eax,xmm1
 1c9:	85 c0                	test   eax,eax
 1cb:	0f 85 f9 00 00 00    	jne    2ca <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x2ca>
 1d1:	49 83 c3 10          	add    r11,0x10
 1d5:	4d 01 dc             	add    r12,r11
 1d8:	c4 42 80 f5 e4       	bzhi   r12,r12,r15
 1dd:	eb 8a                	jmp    169 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x169>
 1df:	90                   	nop
 1e0:	c5 f9 7f 4c 24 30    	vmovdqa XMMWORD PTR [rsp+0x30],xmm1
 1e6:	4c 89 5c 24 40       	mov    QWORD PTR [rsp+0x40],r11
 1eb:	4c 89 4c 24 48       	mov    QWORD PTR [rsp+0x48],r9
 1f0:	44 89 44 24 64       	mov    DWORD PTR [rsp+0x64],r8d
 1f5:	c5 f9 7f 44 24 50    	vmovdqa XMMWORD PTR [rsp+0x50],xmm0
 1fb:	4c 89 54 24 68       	mov    QWORD PTR [rsp+0x68],r10
 200:	89 4c 24 70          	mov    DWORD PTR [rsp+0x70],ecx
 204:	4d 85 ed             	test   r13,r13
 207:	74 3e                	je     247 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x247>
 209:	4c 89 ea             	mov    rdx,r13
 20c:	48 89 74 24 28       	mov    QWORD PTR [rsp+0x28],rsi
 211:	e8 00 00 00 00       	call   216 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x216>
 216:	c5 f9 6f 44 24 50    	vmovdqa xmm0,XMMWORD PTR [rsp+0x50]
 21c:	c5 f9 6f 4c 24 30    	vmovdqa xmm1,XMMWORD PTR [rsp+0x30]
 222:	48 8b 74 24 28       	mov    rsi,QWORD PTR [rsp+0x28]
 227:	85 c0                	test   eax,eax
 229:	8b 4c 24 70          	mov    ecx,DWORD PTR [rsp+0x70]
 22d:	4c 8b 54 24 68       	mov    r10,QWORD PTR [rsp+0x68]
 232:	44 8b 44 24 64       	mov    r8d,DWORD PTR [rsp+0x64]
 237:	4c 8b 4c 24 48       	mov    r9,QWORD PTR [rsp+0x48]
 23c:	4c 8b 5c 24 40       	mov    r11,QWORD PTR [rsp+0x40]
 241:	0f 85 63 ff ff ff    	jne    1aa <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x1aa>
 247:	0f b6 53 28          	movzx  edx,BYTE PTR [rbx+0x28]
 24b:	8b 4b 20             	mov    ecx,DWORD PTR [rbx+0x20]
 24e:	44 8b 73 24          	mov    r14d,DWORD PTR [rbx+0x24]
 252:	c1 e2 02             	shl    edx,0x2
 255:	8b 45 24             	mov    eax,DWORD PTR [rbp+0x24]
 258:	44 03 75 20          	add    r14d,DWORD PTR [rbp+0x20]
 25c:	39 c1                	cmp    ecx,eax
 25e:	72 08                	jb     268 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x268>
 260:	66 81 7d 28 f3 01    	cmp    WORD PTR [rbp+0x28],0x1f3
 266:	76 03                	jbe    26b <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x26b>
 268:	83 ca 02             	or     edx,0x2
 26b:	31 c9                	xor    ecx,ecx
 26d:	44 89 b4 24 f4 00 00 	mov    DWORD PTR [rsp+0xf4],r14d
 274:	00 
 275:	3d e7 03 00 00       	cmp    eax,0x3e7
 27a:	76 20                	jbe    29c <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x29c>
 27c:	48 69 c0 d3 4d 62 10 	imul   rax,rax,0x10624dd3
 283:	b9 20 00 00 00       	mov    ecx,0x20
 288:	48 c1 e8 26          	shr    rax,0x26
 28c:	f3 0f bd c0          	lzcnt  eax,eax
 290:	29 c1                	sub    ecx,eax
 292:	b8 07 00 00 00       	mov    eax,0x7
 297:	39 c1                	cmp    ecx,eax
 299:	0f 4f c8             	cmovg  ecx,eax
 29c:	88 8c 24 f8 00 00 00 	mov    BYTE PTR [rsp+0xf8],cl
 2a3:	48 8b 84 24 f4 00 00 	mov    rax,QWORD PTR [rsp+0xf4]
 2aa:	00 
 2ab:	48 8d 65 d8          	lea    rsp,[rbp-0x28]
 2af:	5b                   	pop    rbx
 2b0:	41 5c                	pop    r12
 2b2:	41 5d                	pop    r13
 2b4:	41 5e                	pop    r14
 2b6:	41 5f                	pop    r15
 2b8:	5d                   	pop    rbp
 2b9:	c3                   	ret
 2ba:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 2c0:	48 8b 47 38          	mov    rax,QWORD PTR [rdi+0x38]
 2c4:	48 c1 e8 11          	shr    rax,0x11
 2c8:	75 26                	jne    2f0 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x2f0>
 2ca:	31 d2                	xor    edx,edx
 2cc:	eb 87                	jmp    255 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x255>
 2ce:	66 90                	xchg   ax,ax
 2d0:	8b 16                	mov    edx,DWORD PTR [rsi]
 2d2:	42 8b 44 2e fc       	mov    eax,DWORD PTR [rsi+r13*1-0x4]
 2d7:	48 c1 e2 20          	shl    rdx,0x20
 2db:	48 09 d0             	or     rax,rdx
 2de:	e9 1c fe ff ff       	jmp    ff <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0xff>
 2e3:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 2ea:	00 00 00 00 
 2ee:	66 90                	xchg   ax,ax
 2f0:	48 8b 5f 48          	mov    rbx,QWORD PTR [rdi+0x48]
 2f4:	48 8b 53 08          	mov    rdx,QWORD PTR [rbx+0x8]
 2f8:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
 2fb:	4c 39 ea             	cmp    rdx,r13
 2fe:	75 ca                	jne    2ca <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x2ca>
 300:	89 4c 24 70          	mov    DWORD PTR [rsp+0x70],ecx
 304:	48 85 d2             	test   rdx,rdx
 307:	0f 84 3a ff ff ff    	je     247 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x247>
 30d:	e8 00 00 00 00       	call   312 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x312>
 312:	85 c0                	test   eax,eax
 314:	0f 84 2d ff ff ff    	je     247 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x247>
 31a:	8b 4c 24 70          	mov    ecx,DWORD PTR [rsp+0x70]
 31e:	31 d2                	xor    edx,edx
 320:	e9 30 ff ff ff       	jmp    255 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x255>
 325:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 32c:	00 00 00 00 
 330:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 337 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x337>
 337:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 33e:	f9 d5 79 
 341:	4a 33 54 2e f8       	xor    rdx,QWORD PTR [rsi+r13*1-0x8]
 346:	4a 8b 04 28          	mov    rax,QWORD PTR [rax+r13*1]
 34a:	48 33 06             	xor    rax,QWORD PTR [rsi]
 34d:	48 31 f8             	xor    rax,rdi
 350:	c4 e2 fb f6 d0       	mulx   rdx,rax,rax
 355:	49 89 d2             	mov    r10,rdx
 358:	49 31 c2             	xor    r10,rax
 35b:	e9 b7 fd ff ff       	jmp    117 <hotpath::episode21::EvaluateResolvedRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ResolvedRouteSloQuery)+0x117>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_117RouteSloViewStage7ProcessERNS0_16BorrowedSpanViewE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	41 52                	push   r10
  12:	53                   	push   rbx
  13:	48 89 f3             	mov    rbx,rsi
  16:	48 81 ec d0 00 00 00 	sub    rsp,0xd0
  1d:	4c 8b 67 08          	mov    r12,QWORD PTR [rdi+0x8]
  21:	48 8b 46 48          	mov    rax,QWORD PTR [rsi+0x48]
  25:	4c 8b 6e 50          	mov    r13,QWORD PTR [rsi+0x50]
  29:	4c 8b 76 58          	mov    r14,QWORD PTR [rsi+0x58]
  2d:	8b 4e 18             	mov    ecx,DWORD PTR [rsi+0x18]
  30:	48 8b 53 40          	mov    rdx,QWORD PTR [rbx+0x40]
  34:	0f b7 76 38          	movzx  esi,WORD PTR [rsi+0x38]
  38:	45 0f b6 54 24 50    	movzx  r10d,BYTE PTR [r12+0x50]
  3e:	48 89 45 a8          	mov    QWORD PTR [rbp-0x58],rax
  42:	48 89 55 a0          	mov    QWORD PTR [rbp-0x60],rdx
  46:	66 89 b5 5e ff ff ff 	mov    WORD PTR [rbp-0xa2],si
  4d:	41 80 fa 01          	cmp    r10b,0x1
  51:	0f 86 c9 02 00 00    	jbe    320 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x320>
  57:	4d 8b 7c 24 58       	mov    r15,QWORD PTR [r12+0x58]
  5c:	41 0f b6 7c 24 51    	movzx  edi,BYTE PTR [r12+0x51]
  62:	41 0f 18 1f          	prefetcht2 BYTE PTR [r15]
  66:	49 83 fd 08          	cmp    r13,0x8
  6a:	0f 86 80 00 00 00    	jbe    f0 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xf0>
  70:	49 83 fd 10          	cmp    r13,0x10
  74:	0f 86 f6 02 00 00    	jbe    370 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x370>
  7a:	49 83 fd 20          	cmp    r13,0x20
  7e:	0f 87 dc 00 00 00    	ja     160 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x160>
  84:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 8b <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x8b>
  8b:	49 b8 44 73 70 03 2e 	movabs r8,0x13198a2e03707344
  92:	8a 19 13 
  95:	48 be 89 6c 4e ec 98 	movabs rsi,0x82efa98ec4e6c89
  9c:	fa 2e 08 
  9f:	4d 33 06             	xor    r8,QWORD PTR [r14]
  a2:	4a 33 3c 28          	xor    rdi,QWORD PTR [rax+r13*1]
  a6:	49 8b 46 08          	mov    rax,QWORD PTR [r14+0x8]
  aa:	48 31 f8             	xor    rax,rdi
  ad:	48 89 c2             	mov    rdx,rax
  b0:	4b 8d 44 2e f0       	lea    rax,[r14+r13*1-0x10]
  b5:	48 33 30             	xor    rsi,QWORD PTR [rax]
  b8:	48 33 78 08          	xor    rdi,QWORD PTR [rax+0x8]
  bc:	c4 42 bb f6 c8       	mulx   r9,r8,r8
  c1:	48 89 f2             	mov    rdx,rsi
  c4:	c4 e2 fb f6 d7       	mulx   rdx,rax,rdi
  c9:	48 89 c6             	mov    rsi,rax
  cc:	4c 89 c8             	mov    rax,r9
  cf:	48 89 95 48 ff ff ff 	mov    QWORD PTR [rbp-0xb8],rdx
  d6:	48 89 b5 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],rsi
  dd:	48 8b b5 40 ff ff ff 	mov    rsi,QWORD PTR [rbp-0xc0]
  e4:	48 31 d0             	xor    rax,rdx
  e7:	49 31 f0             	xor    r8,rsi
  ea:	49 31 c0             	xor    r8,rax
  ed:	eb 5d                	jmp    14c <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x14c>
  ef:	90                   	nop
  f0:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # f7 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0xf7>
  f7:	4a 8b 34 28          	mov    rsi,QWORD PTR [rax+r13*1]
  fb:	48 31 fe             	xor    rsi,rdi
  fe:	49 83 fd 03          	cmp    r13,0x3
 102:	0f 87 48 02 00 00    	ja     350 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x350>
 108:	b8 57 00 00 00       	mov    eax,0x57
 10d:	4d 85 ed             	test   r13,r13
 110:	74 1f                	je     131 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x131>
 112:	41 0f b6 3e          	movzx  edi,BYTE PTR [r14]
 116:	43 0f b6 44 2e ff    	movzx  eax,BYTE PTR [r14+r13*1-0x1]
 11c:	c1 e7 10             	shl    edi,0x10
 11f:	09 f8                	or     eax,edi
 121:	4c 89 ef             	mov    rdi,r13
 124:	48 d1 ef             	shr    rdi,1
 127:	41 0f b6 3c 3e       	movzx  edi,BYTE PTR [r14+rdi*1]
 12c:	c1 e7 08             	shl    edi,0x8
 12f:	09 f8                	or     eax,edi
 131:	48 31 c6             	xor    rsi,rax
 134:	48 b8 f5 8c 1e de e0 	movabs rax,0x79d5f9e0de1e8cf5
 13b:	f9 d5 79 
 13e:	48 89 f2             	mov    rdx,rsi
 141:	c4 e2 cb f6 f8       	mulx   rdi,rsi,rax
 146:	49 89 f8             	mov    r8,rdi
 149:	49 31 f0             	xor    r8,rsi
 14c:	c4 42 a8 f5 d8       	bzhi   r11,r8,r10
 151:	45 0f b6 ca          	movzx  r9d,r10b
 155:	49 c1 e8 39          	shr    r8,0x39
 159:	eb 33                	jmp    18e <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x18e>
 15b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 160:	4c 89 ea             	mov    rdx,r13
 163:	4c 89 f6             	mov    rsi,r14
 166:	89 8d 40 ff ff ff    	mov    DWORD PTR [rbp-0xc0],ecx
 16c:	e8 00 00 00 00       	call   171 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x171>
 171:	45 0f b6 4c 24 50    	movzx  r9d,BYTE PTR [r12+0x50]
 177:	4d 8b 7c 24 58       	mov    r15,QWORD PTR [r12+0x58]
 17c:	8b 8d 40 ff ff ff    	mov    ecx,DWORD PTR [rbp-0xc0]
 182:	49 89 c0             	mov    r8,rax
 185:	49 c1 e8 39          	shr    r8,0x39
 189:	c4 62 b0 f5 d8       	bzhi   r11,rax,r9
 18e:	4d 8b 54 24 60       	mov    r10,QWORD PTR [r12+0x60]
 193:	62 d2 7d 08 7a c0    	vpbroadcastb xmm0,r8d
 199:	4c 89 ea             	mov    rdx,r13
 19c:	48 c7 85 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],0x0
 1a3:	00 00 00 00 
 1a7:	c4 81 7a 6f 0c 1f    	vmovdqu xmm1,XMMWORD PTR [r15+r11*1]
 1ad:	4b 8d 04 9b          	lea    rax,[r11+r11*4]
 1b1:	41 0f 18 0c c2       	prefetcht0 BYTE PTR [r10+rax*8]
 1b6:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
 1ba:	c5 79 d7 ea          	vpmovmskb r13d,xmm2
 1be:	45 85 ed             	test   r13d,r13d
 1c1:	74 2d                	je     1f0 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x1f0>
 1c3:	f3 41 0f bc c5       	tzcnt  eax,r13d
 1c8:	4c 01 d8             	add    rax,r11
 1cb:	c4 e2 b0 f5 c0       	bzhi   rax,rax,r9
 1d0:	48 8d 04 80          	lea    rax,[rax+rax*4]
 1d4:	4d 8d 04 c2          	lea    r8,[r10+rax*8]
 1d8:	49 8b 38             	mov    rdi,QWORD PTR [r8]
 1db:	49 39 50 08          	cmp    QWORD PTR [r8+0x8],rdx
 1df:	74 3f                	je     220 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x220>
 1e1:	c4 c2 10 f3 cd       	blsr   r13d,r13d
 1e6:	75 db                	jne    1c3 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x1c3>
 1e8:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 1ef:	00 
 1f0:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 1f5:	c5 f9 d7 c1          	vpmovmskb eax,xmm1
 1f9:	85 c0                	test   eax,eax
 1fb:	0f 85 3b 01 00 00    	jne    33c <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x33c>
 201:	48 83 85 40 ff ff ff 	add    QWORD PTR [rbp-0xc0],0x10
 208:	10 
 209:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
 210:	49 01 c3             	add    r11,rax
 213:	c4 42 b0 f5 db       	bzhi   r11,r11,r9
 218:	eb 8d                	jmp    1a7 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x1a7>
 21a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 220:	c5 f9 7f 8d 20 ff ff 	vmovdqa XMMWORD PTR [rbp-0xe0],xmm1
 227:	ff 
 228:	4c 89 9d 10 ff ff ff 	mov    QWORD PTR [rbp-0xf0],r11
 22f:	4c 89 95 18 ff ff ff 	mov    QWORD PTR [rbp-0xe8],r10
 236:	4c 89 8d 50 ff ff ff 	mov    QWORD PTR [rbp-0xb0],r9
 23d:	c5 f9 7f 85 30 ff ff 	vmovdqa XMMWORD PTR [rbp-0xd0],xmm0
 244:	ff 
 245:	48 85 d2             	test   rdx,rdx
 248:	74 5d                	je     2a7 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x2a7>
 24a:	4c 89 f6             	mov    rsi,r14
 24d:	4c 89 85 00 ff ff ff 	mov    QWORD PTR [rbp-0x100],r8
 254:	89 8d 58 ff ff ff    	mov    DWORD PTR [rbp-0xa8],ecx
 25a:	48 89 95 08 ff ff ff 	mov    QWORD PTR [rbp-0xf8],rdx
 261:	e8 00 00 00 00       	call   266 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x266>
 266:	c5 f9 6f 85 30 ff ff 	vmovdqa xmm0,XMMWORD PTR [rbp-0xd0]
 26d:	ff 
 26e:	c5 f9 6f 8d 20 ff ff 	vmovdqa xmm1,XMMWORD PTR [rbp-0xe0]
 275:	ff 
 276:	48 8b 95 08 ff ff ff 	mov    rdx,QWORD PTR [rbp-0xf8]
 27d:	85 c0                	test   eax,eax
 27f:	8b 8d 58 ff ff ff    	mov    ecx,DWORD PTR [rbp-0xa8]
 285:	4c 8b 85 00 ff ff ff 	mov    r8,QWORD PTR [rbp-0x100]
 28c:	4c 8b 8d 50 ff ff ff 	mov    r9,QWORD PTR [rbp-0xb0]
 293:	4c 8b 95 18 ff ff ff 	mov    r10,QWORD PTR [rbp-0xe8]
 29a:	4c 8b 9d 10 ff ff ff 	mov    r11,QWORD PTR [rbp-0xf0]
 2a1:	0f 85 3a ff ff ff    	jne    1e1 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x1e1>
 2a7:	c4 c1 79 6e 40 20    	vmovd  xmm0,DWORD PTR [r8+0x20]
 2ad:	c5 f9 6f 65 a0       	vmovdqa xmm4,XMMWORD PTR [rbp-0x60]
 2b2:	0f b7 85 5e ff ff ff 	movzx  eax,WORD PTR [rbp-0xa2]
 2b9:	c4 e3 79 22 c1 01    	vpinsrd xmm0,xmm0,ecx,0x1
 2bf:	48 83 ec 20          	sub    rsp,0x20
 2c3:	c5 f9 d6 45 90       	vmovq  QWORD PTR [rbp-0x70],xmm0
 2c8:	4c 89 e7             	mov    rdi,r12
 2cb:	66 89 45 98          	mov    WORD PTR [rbp-0x68],ax
 2cf:	c5 f9 7f 65 80       	vmovdqa XMMWORD PTR [rbp-0x80],xmm4
 2d4:	c5 fe 6f 6d 80       	vmovdqu ymm5,YMMWORD PTR [rbp-0x80]
 2d9:	c5 fe 7f 2c 24       	vmovdqu YMMWORD PTR [rsp],ymm5
 2de:	c5 f8 77             	vzeroupper
 2e1:	e8 00 00 00 00       	call   2e6 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x2e6>
 2e6:	0b 53 28             	or     edx,DWORD PTR [rbx+0x28]
 2e9:	48 89 c1             	mov    rcx,rax
 2ec:	c5 f9 6e d8          	vmovd  xmm3,eax
 2f0:	b8 01 00 00 00       	mov    eax,0x1
 2f5:	48 c1 e9 20          	shr    rcx,0x20
 2f9:	88 4b 3c             	mov    BYTE PTR [rbx+0x3c],cl
 2fc:	c4 e3 61 22 c2 01    	vpinsrd xmm0,xmm3,edx,0x1
 302:	c5 f9 d6 43 24       	vmovq  QWORD PTR [rbx+0x24],xmm0
 307:	48 8d 65 d0          	lea    rsp,[rbp-0x30]
 30b:	5b                   	pop    rbx
 30c:	41 5a                	pop    r10
 30e:	41 5c                	pop    r12
 310:	41 5d                	pop    r13
 312:	41 5e                	pop    r14
 314:	41 5f                	pop    r15
 316:	5d                   	pop    rbp
 317:	c3                   	ret
 318:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 31f:	00 
 320:	49 8b 44 24 50       	mov    rax,QWORD PTR [r12+0x50]
 325:	48 c1 e8 11          	shr    rax,0x11
 329:	74 11                	je     33c <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x33c>
 32b:	4d 8b 44 24 60       	mov    r8,QWORD PTR [r12+0x60]
 330:	49 8b 50 08          	mov    rdx,QWORD PTR [r8+0x8]
 334:	49 8b 38             	mov    rdi,QWORD PTR [r8]
 337:	4c 39 ea             	cmp    rdx,r13
 33a:	74 64                	je     3a0 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x3a0>
 33c:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
 340:	e9 68 ff ff ff       	jmp    2ad <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x2ad>
 345:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 34c:	00 00 00 00 
 350:	41 8b 3e             	mov    edi,DWORD PTR [r14]
 353:	43 8b 44 2e fc       	mov    eax,DWORD PTR [r14+r13*1-0x4]
 358:	48 c1 e7 20          	shl    rdi,0x20
 35c:	48 09 f8             	or     rax,rdi
 35f:	e9 cd fd ff ff       	jmp    131 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x131>
 364:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 36b:	00 00 00 00 
 36f:	90                   	nop
 370:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 377 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x377>
 377:	4a 33 3c 28          	xor    rdi,QWORD PTR [rax+r13*1]
 37b:	48 b8 f5 8c 1e de e0 	movabs rax,0x79d5f9e0de1e8cf5
 382:	f9 d5 79 
 385:	4b 33 44 2e f8       	xor    rax,QWORD PTR [r14+r13*1-0x8]
 38a:	49 33 3e             	xor    rdi,QWORD PTR [r14]
 38d:	48 89 fa             	mov    rdx,rdi
 390:	c4 e2 cb f6 f8       	mulx   rdi,rsi,rax
 395:	49 89 f8             	mov    r8,rdi
 398:	49 31 f0             	xor    r8,rsi
 39b:	e9 ac fd ff ff       	jmp    14c <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x14c>
 3a0:	48 85 d2             	test   rdx,rdx
 3a3:	0f 84 fe fe ff ff    	je     2a7 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x2a7>
 3a9:	4c 89 f6             	mov    rsi,r14
 3ac:	4c 89 85 30 ff ff ff 	mov    QWORD PTR [rbp-0xd0],r8
 3b3:	89 8d 40 ff ff ff    	mov    DWORD PTR [rbp-0xc0],ecx
 3b9:	e8 00 00 00 00       	call   3be <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x3be>
 3be:	8b 8d 40 ff ff ff    	mov    ecx,DWORD PTR [rbp-0xc0]
 3c4:	4c 8b 85 30 ff ff ff 	mov    r8,QWORD PTR [rbp-0xd0]
 3cb:	85 c0                	test   eax,eax
 3cd:	0f 84 d4 fe ff ff    	je     2a7 <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x2a7>
 3d3:	e9 64 ff ff ff       	jmp    33c <hotpath::episode21::(anonymous namespace)::RouteSloViewStage::Process(hotpath::episode21::BorrowedSpanView&) const+0x33c>

Disassembly of section .text._ZN7hotpath9episode2123EvaluateServiceRouteSloERKNS0_22TelemetryPolicyCatalogENS0_20ServiceRouteSloQueryE:

0000000000000000 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	4c 8d 6d 10          	lea    r13,[rbp+0x10]
  15:	48 89 fb             	mov    rbx,rdi
  18:	48 81 ec 98 00 00 00 	sub    rsp,0x98
  1f:	44 0f b6 67 50       	movzx  r12d,BYTE PTR [rdi+0x50]
  24:	4d 8b 75 10          	mov    r14,QWORD PTR [r13+0x10]
  28:	49 8b 75 18          	mov    rsi,QWORD PTR [r13+0x18]
  2c:	41 80 fc 01          	cmp    r12b,0x1
  30:	0f 86 5a 02 00 00    	jbe    290 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x290>
  36:	4c 8b 4f 58          	mov    r9,QWORD PTR [rdi+0x58]
  3a:	0f b6 7f 51          	movzx  edi,BYTE PTR [rdi+0x51]
  3e:	41 0f 18 19          	prefetcht2 BYTE PTR [r9]
  42:	49 83 fe 08          	cmp    r14,0x8
  46:	76 78                	jbe    c0 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0xc0>
  48:	49 83 fe 10          	cmp    r14,0x10
  4c:	0f 86 7e 02 00 00    	jbe    2d0 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x2d0>
  52:	49 83 fe 20          	cmp    r14,0x20
  56:	0f 87 d4 00 00 00    	ja     130 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x130>
  5c:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 63 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x63>
  63:	49 ba 44 73 70 03 2e 	movabs r10,0x13198a2e03707344
  6a:	8a 19 13 
  6d:	4c 33 16             	xor    r10,QWORD PTR [rsi]
  70:	4a 33 3c 30          	xor    rdi,QWORD PTR [rax+r14*1]
  74:	48 8b 46 08          	mov    rax,QWORD PTR [rsi+0x8]
  78:	48 31 f8             	xor    rax,rdi
  7b:	48 89 c2             	mov    rdx,rax
  7e:	48 b8 89 6c 4e ec 98 	movabs rax,0x82efa98ec4e6c89
  85:	fa 2e 08 
  88:	c4 42 ab f6 da       	mulx   r11,r10,r10
  8d:	4a 8d 54 36 f0       	lea    rdx,[rsi+r14*1-0x10]
  92:	48 33 02             	xor    rax,QWORD PTR [rdx]
  95:	48 33 7a 08          	xor    rdi,QWORD PTR [rdx+0x8]
  99:	48 f7 e7             	mul    rdi
  9c:	48 89 45 90          	mov    QWORD PTR [rbp-0x70],rax
  a0:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
  a4:	48 89 55 98          	mov    QWORD PTR [rbp-0x68],rdx
  a8:	4c 31 da             	xor    rdx,r11
  ab:	49 31 c2             	xor    r10,rax
  ae:	49 31 d2             	xor    r10,rdx
  b1:	eb 64                	jmp    117 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x117>
  b3:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
  ba:	00 00 00 00 
  be:	66 90                	xchg   ax,ax
  c0:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # c7 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0xc7>
  c7:	4a 33 3c 30          	xor    rdi,QWORD PTR [rax+r14*1]
  cb:	48 89 f8             	mov    rax,rdi
  ce:	49 83 fe 03          	cmp    r14,0x3
  d2:	0f 87 d8 01 00 00    	ja     2b0 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x2b0>
  d8:	ba 57 00 00 00       	mov    edx,0x57
  dd:	4d 85 f6             	test   r14,r14
  e0:	74 1d                	je     ff <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0xff>
  e2:	0f b6 0e             	movzx  ecx,BYTE PTR [rsi]
  e5:	42 0f b6 54 36 ff    	movzx  edx,BYTE PTR [rsi+r14*1-0x1]
  eb:	c1 e1 10             	shl    ecx,0x10
  ee:	09 ca                	or     edx,ecx
  f0:	4c 89 f1             	mov    rcx,r14
  f3:	48 d1 e9             	shr    rcx,1
  f6:	0f b6 0c 0e          	movzx  ecx,BYTE PTR [rsi+rcx*1]
  fa:	c1 e1 08             	shl    ecx,0x8
  fd:	09 ca                	or     edx,ecx
  ff:	48 31 d0             	xor    rax,rdx
 102:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 109:	f9 d5 79 
 10c:	c4 e2 fb f6 d0       	mulx   rdx,rax,rax
 111:	49 89 d2             	mov    r10,rdx
 114:	49 31 c2             	xor    r10,rax
 117:	4c 89 d0             	mov    rax,r10
 11a:	41 0f b6 cc          	movzx  ecx,r12b
 11e:	c4 42 98 f5 e2       	bzhi   r12,r10,r12
 123:	48 c1 e8 39          	shr    rax,0x39
 127:	eb 28                	jmp    151 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x151>
 129:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 130:	4c 89 f2             	mov    rdx,r14
 133:	48 89 75 90          	mov    QWORD PTR [rbp-0x70],rsi
 137:	e8 00 00 00 00       	call   13c <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x13c>
 13c:	0f b6 4b 50          	movzx  ecx,BYTE PTR [rbx+0x50]
 140:	4c 8b 4b 58          	mov    r9,QWORD PTR [rbx+0x58]
 144:	48 8b 75 90          	mov    rsi,QWORD PTR [rbp-0x70]
 148:	c4 62 f0 f5 e0       	bzhi   r12,rax,rcx
 14d:	48 c1 e8 39          	shr    rax,0x39
 151:	62 f2 7d 08 7a c0    	vpbroadcastb xmm0,eax
 157:	4c 8b 53 60          	mov    r10,QWORD PTR [rbx+0x60]
 15b:	45 31 db             	xor    r11d,r11d
 15e:	c4 81 7a 6f 0c 21    	vmovdqu xmm1,XMMWORD PTR [r9+r12*1]
 164:	4b 8d 04 a4          	lea    rax,[r12+r12*4]
 168:	41 0f 18 0c c2       	prefetcht0 BYTE PTR [r10+rax*8]
 16d:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
 171:	c5 79 d7 c2          	vpmovmskb r8d,xmm2
 175:	45 85 c0             	test   r8d,r8d
 178:	74 26                	je     1a0 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x1a0>
 17a:	f3 41 0f bc c0       	tzcnt  eax,r8d
 17f:	4c 01 e0             	add    rax,r12
 182:	c4 e2 f0 f5 c0       	bzhi   rax,rax,rcx
 187:	48 8d 04 80          	lea    rax,[rax+rax*4]
 18b:	4d 8d 3c c2          	lea    r15,[r10+rax*8]
 18f:	49 8b 3f             	mov    rdi,QWORD PTR [r15]
 192:	4d 39 77 08          	cmp    QWORD PTR [r15+0x8],r14
 196:	74 28                	je     1c0 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x1c0>
 198:	c4 c2 38 f3 c8       	blsr   r8d,r8d
 19d:	75 db                	jne    17a <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x17a>
 19f:	90                   	nop
 1a0:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 1a5:	c5 f9 d7 c1          	vpmovmskb eax,xmm1
 1a9:	85 c0                	test   eax,eax
 1ab:	0f 85 f9 00 00 00    	jne    2aa <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x2aa>
 1b1:	49 83 c3 10          	add    r11,0x10
 1b5:	4d 01 dc             	add    r12,r11
 1b8:	c4 42 f0 f5 e4       	bzhi   r12,r12,rcx
 1bd:	eb 9f                	jmp    15e <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x15e>
 1bf:	90                   	nop
 1c0:	c5 f9 7f 8d 50 ff ff 	vmovdqa XMMWORD PTR [rbp-0xb0],xmm1
 1c7:	ff 
 1c8:	4c 89 9d 60 ff ff ff 	mov    QWORD PTR [rbp-0xa0],r11
 1cf:	48 89 8d 68 ff ff ff 	mov    QWORD PTR [rbp-0x98],rcx
 1d6:	44 89 45 84          	mov    DWORD PTR [rbp-0x7c],r8d
 1da:	c5 f9 7f 85 70 ff ff 	vmovdqa XMMWORD PTR [rbp-0x90],xmm0
 1e1:	ff 
 1e2:	4c 89 55 88          	mov    QWORD PTR [rbp-0x78],r10
 1e6:	4c 89 4d 90          	mov    QWORD PTR [rbp-0x70],r9
 1ea:	4d 85 f6             	test   r14,r14
 1ed:	74 48                	je     237 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x237>
 1ef:	4c 89 f2             	mov    rdx,r14
 1f2:	48 89 b5 48 ff ff ff 	mov    QWORD PTR [rbp-0xb8],rsi
 1f9:	e8 00 00 00 00       	call   1fe <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x1fe>
 1fe:	c5 f9 6f 85 70 ff ff 	vmovdqa xmm0,XMMWORD PTR [rbp-0x90]
 205:	ff 
 206:	c5 f9 6f 8d 50 ff ff 	vmovdqa xmm1,XMMWORD PTR [rbp-0xb0]
 20d:	ff 
 20e:	48 8b b5 48 ff ff ff 	mov    rsi,QWORD PTR [rbp-0xb8]
 215:	85 c0                	test   eax,eax
 217:	4c 8b 4d 90          	mov    r9,QWORD PTR [rbp-0x70]
 21b:	4c 8b 55 88          	mov    r10,QWORD PTR [rbp-0x78]
 21f:	44 8b 45 84          	mov    r8d,DWORD PTR [rbp-0x7c]
 223:	48 8b 8d 68 ff ff ff 	mov    rcx,QWORD PTR [rbp-0x98]
 22a:	4c 8b 9d 60 ff ff ff 	mov    r11,QWORD PTR [rbp-0xa0]
 231:	0f 85 61 ff ff ff    	jne    198 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x198>
 237:	c4 c1 79 6e 47 20    	vmovd  xmm0,DWORD PTR [r15+0x20]
 23d:	c4 c1 7a 6f 5d 00    	vmovdqu xmm3,XMMWORD PTR [r13+0x0]
 243:	c4 c3 79 22 45 20 01 	vpinsrd xmm0,xmm0,DWORD PTR [r13+0x20],0x1
 24a:	41 0f b7 45 24       	movzx  eax,WORD PTR [r13+0x24]
 24f:	48 89 df             	mov    rdi,rbx
 252:	66 89 45 c8          	mov    WORD PTR [rbp-0x38],ax
 256:	c5 f9 7f 5d b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm3
 25b:	c5 f9 d6 45 c0       	vmovq  QWORD PTR [rbp-0x40],xmm0
 260:	c5 fe 6f 65 b0       	vmovdqu ymm4,YMMWORD PTR [rbp-0x50]
 265:	c4 c1 7e 7f 65 00    	vmovdqu YMMWORD PTR [r13+0x0],ymm4
 26b:	c5 f8 77             	vzeroupper
 26e:	48 81 c4 98 00 00 00 	add    rsp,0x98
 275:	5b                   	pop    rbx
 276:	41 5c                	pop    r12
 278:	41 5d                	pop    r13
 27a:	41 5e                	pop    r14
 27c:	41 5f                	pop    r15
 27e:	5d                   	pop    rbp
 27f:	e9 00 00 00 00       	jmp    284 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x284>
 284:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 28b:	00 00 00 00 
 28f:	90                   	nop
 290:	48 8b 47 50          	mov    rax,QWORD PTR [rdi+0x50]
 294:	48 c1 e8 11          	shr    rax,0x11
 298:	74 10                	je     2aa <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x2aa>
 29a:	4c 8b 7f 60          	mov    r15,QWORD PTR [rdi+0x60]
 29e:	49 8b 57 08          	mov    rdx,QWORD PTR [r15+0x8]
 2a2:	49 8b 3f             	mov    rdi,QWORD PTR [r15]
 2a5:	4c 39 f2             	cmp    rdx,r14
 2a8:	74 56                	je     300 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x300>
 2aa:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
 2ae:	eb 8d                	jmp    23d <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x23d>
 2b0:	8b 0e                	mov    ecx,DWORD PTR [rsi]
 2b2:	42 8b 54 36 fc       	mov    edx,DWORD PTR [rsi+r14*1-0x4]
 2b7:	48 c1 e1 20          	shl    rcx,0x20
 2bb:	48 09 ca             	or     rdx,rcx
 2be:	e9 3c fe ff ff       	jmp    ff <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0xff>
 2c3:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 2ca:	00 00 00 00 
 2ce:	66 90                	xchg   ax,ax
 2d0:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 2d7 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x2d7>
 2d7:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 2de:	f9 d5 79 
 2e1:	4a 33 54 36 f8       	xor    rdx,QWORD PTR [rsi+r14*1-0x8]
 2e6:	4a 8b 04 30          	mov    rax,QWORD PTR [rax+r14*1]
 2ea:	48 33 06             	xor    rax,QWORD PTR [rsi]
 2ed:	48 31 f8             	xor    rax,rdi
 2f0:	c4 e2 fb f6 d0       	mulx   rdx,rax,rax
 2f5:	49 89 d2             	mov    r10,rdx
 2f8:	49 31 c2             	xor    r10,rax
 2fb:	e9 17 fe ff ff       	jmp    117 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x117>
 300:	48 85 d2             	test   rdx,rdx
 303:	0f 84 2e ff ff ff    	je     237 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x237>
 309:	e8 00 00 00 00       	call   30e <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x30e>
 30e:	85 c0                	test   eax,eax
 310:	0f 84 21 ff ff ff    	je     237 <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x237>
 316:	eb 92                	jmp    2aa <hotpath::episode21::EvaluateServiceRouteSlo(hotpath::episode21::TelemetryPolicyCatalog const&, hotpath::episode21::ServiceRouteSloQuery)+0x2aa>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_118RouteSloValueStage7ProcessENS0_12OwnedSpanDtoE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 54                	push   r12
   a:	41 52                	push   r10
   c:	53                   	push   rbx
   d:	48 83 ec 78          	sub    rsp,0x78
  11:	48 8b 42 40          	mov    rax,QWORD PTR [rdx+0x40]
  15:	48 89 d3             	mov    rbx,rdx
  18:	48 8b 52 48          	mov    rdx,QWORD PTR [rdx+0x48]
  1c:	49 89 fc             	mov    r12,rdi
  1f:	48 8b 7e 08          	mov    rdi,QWORD PTR [rsi+0x8]
  23:	48 89 45 b8          	mov    QWORD PTR [rbp-0x48],rax
  27:	48 8b 43 60          	mov    rax,QWORD PTR [rbx+0x60]
  2b:	48 89 55 b0          	mov    QWORD PTR [rbp-0x50],rdx
  2f:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
  33:	48 89 45 c8          	mov    QWORD PTR [rbp-0x38],rax
  37:	8b 43 18             	mov    eax,DWORD PTR [rbx+0x18]
  3a:	48 89 55 c0          	mov    QWORD PTR [rbp-0x40],rdx
  3e:	c5 fe 6f 5d b0       	vmovdqu ymm3,YMMWORD PTR [rbp-0x50]
  43:	89 45 d0             	mov    DWORD PTR [rbp-0x30],eax
  46:	0f b7 43 38          	movzx  eax,WORD PTR [rbx+0x38]
  4a:	66 89 45 d4          	mov    WORD PTR [rbp-0x2c],ax
  4e:	c5 fe 7f 1c 24       	vmovdqu YMMWORD PTR [rsp],ymm3
  53:	48 8b 45 d0          	mov    rax,QWORD PTR [rbp-0x30]
  57:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
  5c:	c5 f8 77             	vzeroupper
  5f:	e8 00 00 00 00       	call   64 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x64>
  64:	c5 f9 6e 6b 20       	vmovd  xmm5,DWORD PTR [rbx+0x20]
  69:	89 55 ac             	mov    DWORD PTR [rbp-0x54],edx
  6c:	0b 53 28             	or     edx,DWORD PTR [rbx+0x28]
  6f:	c5 f9 6e c0          	vmovd  xmm0,eax
  73:	48 89 c1             	mov    rcx,rax
  76:	48 89 45 a4          	mov    QWORD PTR [rbp-0x5c],rax
  7a:	48 8b 43 10          	mov    rax,QWORD PTR [rbx+0x10]
  7e:	c5 f9 6e 53 18       	vmovd  xmm2,DWORD PTR [rbx+0x18]
  83:	c5 fa 6f 23          	vmovdqu xmm4,XMMWORD PTR [rbx]
  87:	48 83 c4 30          	add    rsp,0x30
  8b:	48 c1 e9 20          	shr    rcx,0x20
  8f:	c4 e3 79 22 ca 01    	vpinsrd xmm1,xmm0,edx,0x1
  95:	88 4b 3c             	mov    BYTE PTR [rbx+0x3c],cl
  98:	c5 f9 d6 4b 24       	vmovq  QWORD PTR [rbx+0x24],xmm1
  9d:	49 89 44 24 10       	mov    QWORD PTR [r12+0x10],rax
  a2:	48 8b 43 30          	mov    rax,QWORD PTR [rbx+0x30]
  a6:	c5 d1 62 c8          	vpunpckldq xmm1,xmm5,xmm0
  aa:	c4 e3 69 22 43 1c 01 	vpinsrd xmm0,xmm2,DWORD PTR [rbx+0x1c],0x1
  b1:	41 88 4c 24 3c       	mov    BYTE PTR [r12+0x3c],cl
  b6:	49 8d 4c 24 50       	lea    rcx,[r12+0x50]
  bb:	41 89 54 24 28       	mov    DWORD PTR [r12+0x28],edx
  c0:	c4 c1 7a 7f 24 24    	vmovdqu XMMWORD PTR [r12],xmm4
  c6:	49 89 44 24 30       	mov    QWORD PTR [r12+0x30],rax
  cb:	8b 43 38             	mov    eax,DWORD PTR [rbx+0x38]
  ce:	49 89 4c 24 40       	mov    QWORD PTR [r12+0x40],rcx
  d3:	48 8b 53 40          	mov    rdx,QWORD PTR [rbx+0x40]
  d7:	c5 f9 6c c1          	vpunpcklqdq xmm0,xmm0,xmm1
  db:	c4 c1 7a 7f 44 24 18 	vmovdqu XMMWORD PTR [r12+0x18],xmm0
  e2:	41 89 44 24 38       	mov    DWORD PTR [r12+0x38],eax
  e7:	48 8d 43 50          	lea    rax,[rbx+0x50]
  eb:	48 39 c2             	cmp    rdx,rax
  ee:	0f 84 8c 00 00 00    	je     180 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x180>
  f4:	49 89 54 24 40       	mov    QWORD PTR [r12+0x40],rdx
  f9:	48 8b 53 50          	mov    rdx,QWORD PTR [rbx+0x50]
  fd:	49 89 54 24 50       	mov    QWORD PTR [r12+0x50],rdx
 102:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 106:	49 8d 4c 24 70       	lea    rcx,[r12+0x70]
 10b:	49 89 54 24 48       	mov    QWORD PTR [r12+0x48],rdx
 110:	48 89 43 40          	mov    QWORD PTR [rbx+0x40],rax
 114:	48 c7 43 48 00 00 00 	mov    QWORD PTR [rbx+0x48],0x0
 11b:	00 
 11c:	c6 43 50 00          	mov    BYTE PTR [rbx+0x50],0x0
 120:	49 89 4c 24 60       	mov    QWORD PTR [r12+0x60],rcx
 125:	48 8b 53 60          	mov    rdx,QWORD PTR [rbx+0x60]
 129:	48 8d 43 70          	lea    rax,[rbx+0x70]
 12d:	48 39 c2             	cmp    rdx,rax
 130:	0f 84 9a 00 00 00    	je     1d0 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x1d0>
 136:	49 89 54 24 60       	mov    QWORD PTR [r12+0x60],rdx
 13b:	48 8b 53 70          	mov    rdx,QWORD PTR [rbx+0x70]
 13f:	49 89 54 24 70       	mov    QWORD PTR [r12+0x70],rdx
 144:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 148:	48 89 43 60          	mov    QWORD PTR [rbx+0x60],rax
 14c:	49 89 54 24 68       	mov    QWORD PTR [r12+0x68],rdx
 151:	48 c7 43 68 00 00 00 	mov    QWORD PTR [rbx+0x68],0x0
 158:	00 
 159:	c6 43 70 00          	mov    BYTE PTR [rbx+0x70],0x0
 15d:	41 c6 84 24 80 00 00 	mov    BYTE PTR [r12+0x80],0x1
 164:	00 01 
 166:	48 8d 65 e8          	lea    rsp,[rbp-0x18]
 16a:	4c 89 e0             	mov    rax,r12
 16d:	5b                   	pop    rbx
 16e:	41 5a                	pop    r10
 170:	41 5c                	pop    r12
 172:	5d                   	pop    rbp
 173:	c3                   	ret
 174:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 17b:	00 00 00 00 
 17f:	90                   	nop
 180:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 184:	48 8d 72 01          	lea    rsi,[rdx+0x1]
 188:	83 fe 08             	cmp    esi,0x8
 18b:	0f 83 8f 00 00 00    	jae    220 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x220>
 191:	40 f6 c6 04          	test   sil,0x4
 195:	0f 85 40 01 00 00    	jne    2db <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x2db>
 19b:	85 f6                	test   esi,esi
 19d:	0f 84 63 ff ff ff    	je     106 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x106>
 1a3:	0f b6 53 50          	movzx  edx,BYTE PTR [rbx+0x50]
 1a7:	41 88 54 24 50       	mov    BYTE PTR [r12+0x50],dl
 1ac:	40 f6 c6 02          	test   sil,0x2
 1b0:	0f 84 4c ff ff ff    	je     102 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x102>
 1b6:	89 f6                	mov    esi,esi
 1b8:	0f b7 54 30 fe       	movzx  edx,WORD PTR [rax+rsi*1-0x2]
 1bd:	66 89 54 31 fe       	mov    WORD PTR [rcx+rsi*1-0x2],dx
 1c2:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 1c6:	e9 3b ff ff ff       	jmp    106 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x106>
 1cb:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 1d0:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 1d4:	48 8d 72 01          	lea    rsi,[rdx+0x1]
 1d8:	83 fe 08             	cmp    esi,0x8
 1db:	0f 83 8f 00 00 00    	jae    270 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x270>
 1e1:	40 f6 c6 04          	test   sil,0x4
 1e5:	0f 85 d5 00 00 00    	jne    2c0 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x2c0>
 1eb:	85 f6                	test   esi,esi
 1ed:	0f 84 55 ff ff ff    	je     148 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x148>
 1f3:	0f b6 53 70          	movzx  edx,BYTE PTR [rbx+0x70]
 1f7:	41 88 54 24 70       	mov    BYTE PTR [r12+0x70],dl
 1fc:	40 f6 c6 02          	test   sil,0x2
 200:	0f 84 3e ff ff ff    	je     144 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x144>
 206:	89 f6                	mov    esi,esi
 208:	0f b7 54 30 fe       	movzx  edx,WORD PTR [rax+rsi*1-0x2]
 20d:	66 89 54 31 fe       	mov    WORD PTR [rcx+rsi*1-0x2],dx
 212:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 216:	e9 2d ff ff ff       	jmp    148 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x148>
 21b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 220:	48 8b 53 50          	mov    rdx,QWORD PTR [rbx+0x50]
 224:	49 89 c1             	mov    r9,rax
 227:	49 89 54 24 50       	mov    QWORD PTR [r12+0x50],rdx
 22c:	89 f2                	mov    edx,esi
 22e:	48 8b 7c 10 f8       	mov    rdi,QWORD PTR [rax+rdx*1-0x8]
 233:	48 89 7c 11 f8       	mov    QWORD PTR [rcx+rdx*1-0x8],rdi
 238:	49 8d 7c 24 58       	lea    rdi,[r12+0x58]
 23d:	48 83 e7 f8          	and    rdi,0xfffffffffffffff8
 241:	48 29 f9             	sub    rcx,rdi
 244:	01 ce                	add    esi,ecx
 246:	49 29 c9             	sub    r9,rcx
 249:	83 e6 f8             	and    esi,0xfffffff8
 24c:	83 fe 08             	cmp    esi,0x8
 24f:	0f 82 ad fe ff ff    	jb     102 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x102>
 255:	83 e6 f8             	and    esi,0xfffffff8
 258:	31 d2                	xor    edx,edx
 25a:	89 d1                	mov    ecx,edx
 25c:	83 c2 08             	add    edx,0x8
 25f:	4d 8b 04 09          	mov    r8,QWORD PTR [r9+rcx*1]
 263:	4c 89 04 0f          	mov    QWORD PTR [rdi+rcx*1],r8
 267:	39 f2                	cmp    edx,esi
 269:	72 ef                	jb     25a <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x25a>
 26b:	e9 92 fe ff ff       	jmp    102 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x102>
 270:	48 8b 53 70          	mov    rdx,QWORD PTR [rbx+0x70]
 274:	49 89 c1             	mov    r9,rax
 277:	49 89 54 24 70       	mov    QWORD PTR [r12+0x70],rdx
 27c:	89 f2                	mov    edx,esi
 27e:	48 8b 7c 10 f8       	mov    rdi,QWORD PTR [rax+rdx*1-0x8]
 283:	48 89 7c 11 f8       	mov    QWORD PTR [rcx+rdx*1-0x8],rdi
 288:	49 8d 7c 24 78       	lea    rdi,[r12+0x78]
 28d:	48 83 e7 f8          	and    rdi,0xfffffffffffffff8
 291:	48 29 f9             	sub    rcx,rdi
 294:	01 ce                	add    esi,ecx
 296:	49 29 c9             	sub    r9,rcx
 299:	83 e6 f8             	and    esi,0xfffffff8
 29c:	83 fe 08             	cmp    esi,0x8
 29f:	0f 82 9f fe ff ff    	jb     144 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x144>
 2a5:	83 e6 f8             	and    esi,0xfffffff8
 2a8:	31 d2                	xor    edx,edx
 2aa:	89 d1                	mov    ecx,edx
 2ac:	83 c2 08             	add    edx,0x8
 2af:	4d 8b 04 09          	mov    r8,QWORD PTR [r9+rcx*1]
 2b3:	4c 89 04 0f          	mov    QWORD PTR [rdi+rcx*1],r8
 2b7:	39 f2                	cmp    edx,esi
 2b9:	72 ef                	jb     2aa <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x2aa>
 2bb:	e9 84 fe ff ff       	jmp    144 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x144>
 2c0:	8b 53 70             	mov    edx,DWORD PTR [rbx+0x70]
 2c3:	89 f6                	mov    esi,esi
 2c5:	41 89 54 24 70       	mov    DWORD PTR [r12+0x70],edx
 2ca:	8b 54 30 fc          	mov    edx,DWORD PTR [rax+rsi*1-0x4]
 2ce:	89 54 31 fc          	mov    DWORD PTR [rcx+rsi*1-0x4],edx
 2d2:	48 8b 53 68          	mov    rdx,QWORD PTR [rbx+0x68]
 2d6:	e9 6d fe ff ff       	jmp    148 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x148>
 2db:	8b 53 50             	mov    edx,DWORD PTR [rbx+0x50]
 2de:	89 f6                	mov    esi,esi
 2e0:	41 89 54 24 50       	mov    DWORD PTR [r12+0x50],edx
 2e5:	8b 54 30 fc          	mov    edx,DWORD PTR [rax+rsi*1-0x4]
 2e9:	89 54 31 fc          	mov    DWORD PTR [rcx+rsi*1-0x4],edx
 2ed:	48 8b 53 48          	mov    rdx,QWORD PTR [rbx+0x48]
 2f1:	e9 10 fe ff ff       	jmp    106 <hotpath::episode21::(anonymous namespace)::RouteSloValueStage::Process(hotpath::episode21::OwnedSpanDto) const+0x106>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_118RouteSloBatchStage12ProcessBatchERNS0_9SpanBatchE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	41 52                	push   r10
  12:	53                   	push   rbx
  13:	48 81 ec 10 01 00 00 	sub    rsp,0x110
  1a:	48 8b 86 18 cc 00 00 	mov    rax,QWORD PTR [rsi+0xcc18]
  21:	48 8b 5f 08          	mov    rbx,QWORD PTR [rdi+0x8]
  25:	48 89 bd 60 ff ff ff 	mov    QWORD PTR [rbp-0xa0],rdi
  2c:	48 89 85 48 ff ff ff 	mov    QWORD PTR [rbp-0xb8],rax
  33:	48 8b 06             	mov    rax,QWORD PTR [rsi]
  36:	c5 f9 6e 4b 0c       	vmovd  xmm1,DWORD PTR [rbx+0xc]
  3b:	48 89 85 78 ff ff ff 	mov    QWORD PTR [rbp-0x88],rax
  42:	48 85 c0             	test   rax,rax
  45:	0f 84 c5 08 00 00    	je     910 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x910>
  4b:	44 0f b6 5b 50       	movzx  r11d,BYTE PTR [rbx+0x50]
  50:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
  54:	4c 8d 6d a0          	lea    r13,[rbp-0x60]
  58:	c5 f9 7f 45 a0       	vmovdqa XMMWORD PTR [rbp-0x60],xmm0
  5d:	4c 8d a0 28 a0 00 00 	lea    r12,[rax+0xa028]
  64:	4c 8d 7d b0          	lea    r15,[rbp-0x50]
  68:	c5 f9 7e 8d 70 ff ff 	vmovd  DWORD PTR [rbp-0x90],xmm1
  6f:	ff 
  70:	48 89 b5 68 ff ff ff 	mov    QWORD PTR [rbp-0x98],rsi
  77:	41 80 fb 01          	cmp    r11b,0x1
  7b:	0f 86 22 01 00 00    	jbe    1a3 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1a3>
  81:	48 8b 4b 58          	mov    rcx,QWORD PTR [rbx+0x58]
  85:	4d 8b 44 24 08       	mov    r8,QWORD PTR [r12+0x8]
  8a:	0f b6 7b 51          	movzx  edi,BYTE PTR [rbx+0x51]
  8e:	4d 8b 0c 24          	mov    r9,QWORD PTR [r12]
  92:	0f 18 19             	prefetcht2 BYTE PTR [rcx]
  95:	49 83 f8 08          	cmp    r8,0x8
  99:	0f 87 41 01 00 00    	ja     1e0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1e0>
  9f:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # a6 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xa6>
  a6:	4a 33 3c 00          	xor    rdi,QWORD PTR [rax+r8*1]
  aa:	49 83 f8 03          	cmp    r8,0x3
  ae:	0f 86 ec 07 00 00    	jbe    8a0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x8a0>
  b4:	41 8b 31             	mov    esi,DWORD PTR [r9]
  b7:	43 8b 44 01 fc       	mov    eax,DWORD PTR [r9+r8*1-0x4]
  bc:	48 c1 e6 20          	shl    rsi,0x20
  c0:	48 09 f0             	or     rax,rsi
  c3:	48 31 c7             	xor    rdi,rax
  c6:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
  cd:	f9 d5 79 
  d0:	c4 e2 cb f6 ff       	mulx   rdi,rsi,rdi
  d5:	48 31 fe             	xor    rsi,rdi
  d8:	c4 62 a0 f5 ce       	bzhi   r9,rsi,r11
  dd:	48 c1 ee 39          	shr    rsi,0x39
  e1:	45 0f b6 c3          	movzx  r8d,r11b
  e5:	45 31 d2             	xor    r10d,r10d
  e8:	4c 8b 5b 60          	mov    r11,QWORD PTR [rbx+0x60]
  ec:	62 f2 7d 08 7a de    	vpbroadcastb xmm3,esi
  f2:	48 89 cb             	mov    rbx,rcx
  f5:	4c 89 55 80          	mov    QWORD PTR [rbp-0x80],r10
  f9:	4d 89 ee             	mov    r14,r13
  fc:	4d 89 e2             	mov    r10,r12
  ff:	c4 a1 7a 6f 04 0b    	vmovdqu xmm0,XMMWORD PTR [rbx+r9*1]
 105:	4b 8d 04 89          	lea    rax,[r9+r9*4]
 109:	41 0f 18 0c c3       	prefetcht0 BYTE PTR [r11+rax*8]
 10e:	c5 e1 74 d0          	vpcmpeqb xmm2,xmm3,xmm0
 112:	c5 79 d7 e2          	vpmovmskb r12d,xmm2
 116:	45 85 e4             	test   r12d,r12d
 119:	74 30                	je     14b <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x14b>
 11b:	4d 8b 6a 08          	mov    r13,QWORD PTR [r10+0x8]
 11f:	49 8b 32             	mov    rsi,QWORD PTR [r10]
 122:	f3 41 0f bc c4       	tzcnt  eax,r12d
 127:	4c 01 c8             	add    rax,r9
 12a:	c4 e2 b8 f5 c0       	bzhi   rax,rax,r8
 12f:	48 8d 04 80          	lea    rax,[rax+rax*4]
 133:	49 8d 0c c3          	lea    rcx,[r11+rax*8]
 137:	48 8b 39             	mov    rdi,QWORD PTR [rcx]
 13a:	4c 3b 69 08          	cmp    r13,QWORD PTR [rcx+0x8]
 13e:	0f 84 4c 01 00 00    	je     290 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x290>
 144:	c4 c2 18 f3 cc       	blsr   r12d,r12d
 149:	75 d7                	jne    122 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x122>
 14b:	c4 e2 79 08 c0       	vpsignb xmm0,xmm0,xmm0
 150:	c5 f9 d7 c0          	vpmovmskb eax,xmm0
 154:	85 c0                	test   eax,eax
 156:	0f 84 06 09 00 00    	je     a62 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xa62>
 15c:	4d 89 d4             	mov    r12,r10
 15f:	4d 89 f5             	mov    r13,r14
 162:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 169:	00 00 00 00 
 16d:	0f 1f 00             	nop    DWORD PTR [rax]
 170:	41 c7 45 00 00 00 00 	mov    DWORD PTR [r13+0x0],0x0
 177:	00 
 178:	49 83 c5 04          	add    r13,0x4
 17c:	49 83 c4 20          	add    r12,0x20
 180:	4d 39 fd             	cmp    r13,r15
 183:	0f 84 b2 01 00 00    	je     33b <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x33b>
 189:	48 8b 85 60 ff ff ff 	mov    rax,QWORD PTR [rbp-0xa0]
 190:	48 8b 58 08          	mov    rbx,QWORD PTR [rax+0x8]
 194:	44 0f b6 5b 50       	movzx  r11d,BYTE PTR [rbx+0x50]
 199:	41 80 fb 01          	cmp    r11b,0x1
 19d:	0f 87 de fe ff ff    	ja     81 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x81>
 1a3:	48 8b 43 50          	mov    rax,QWORD PTR [rbx+0x50]
 1a7:	48 c1 e8 11          	shr    rax,0x11
 1ab:	74 c3                	je     170 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 1ad:	48 8b 5b 60          	mov    rbx,QWORD PTR [rbx+0x60]
 1b1:	49 8b 34 24          	mov    rsi,QWORD PTR [r12]
 1b5:	48 8b 53 08          	mov    rdx,QWORD PTR [rbx+0x8]
 1b9:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
 1bc:	49 39 54 24 08       	cmp    QWORD PTR [r12+0x8],rdx
 1c1:	75 ad                	jne    170 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 1c3:	48 85 d2             	test   rdx,rdx
 1c6:	0f 84 57 01 00 00    	je     323 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x323>
 1cc:	e8 00 00 00 00       	call   1d1 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1d1>
 1d1:	85 c0                	test   eax,eax
 1d3:	75 9b                	jne    170 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x170>
 1d5:	e9 49 01 00 00       	jmp    323 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x323>
 1da:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 1e0:	49 83 f8 10          	cmp    r8,0x10
 1e4:	0f 86 f6 06 00 00    	jbe    8e0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x8e0>
 1ea:	49 83 f8 20          	cmp    r8,0x20
 1ee:	77 70                	ja     260 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x260>
 1f0:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 1f7 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x1f7>
 1f7:	48 be 44 73 70 03 2e 	movabs rsi,0x13198a2e03707344
 1fe:	8a 19 13 
 201:	49 33 31             	xor    rsi,QWORD PTR [r9]
 204:	4a 33 3c 00          	xor    rdi,QWORD PTR [rax+r8*1]
 208:	48 89 f8             	mov    rax,rdi
 20b:	49 33 79 08          	xor    rdi,QWORD PTR [r9+0x8]
 20f:	4f 8d 4c 01 f0       	lea    r9,[r9+r8*1-0x10]
 214:	49 b8 89 6c 4e ec 98 	movabs r8,0x82efa98ec4e6c89
 21b:	fa 2e 08 
 21e:	4d 33 01             	xor    r8,QWORD PTR [r9]
 221:	49 33 41 08          	xor    rax,QWORD PTR [r9+0x8]
 225:	48 89 fa             	mov    rdx,rdi
 228:	c4 e2 cb f6 fe       	mulx   rdi,rsi,rsi
 22d:	48 89 75 80          	mov    QWORD PTR [rbp-0x80],rsi
 231:	48 8b 75 80          	mov    rsi,QWORD PTR [rbp-0x80]
 235:	4c 89 c2             	mov    rdx,r8
 238:	c4 62 bb f6 c8       	mulx   r9,r8,rax
 23d:	48 89 f8             	mov    rax,rdi
 240:	48 89 7d 88          	mov    QWORD PTR [rbp-0x78],rdi
 244:	4c 31 c8             	xor    rax,r9
 247:	4c 31 c6             	xor    rsi,r8
 24a:	48 31 c6             	xor    rsi,rax
 24d:	e9 86 fe ff ff       	jmp    d8 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xd8>
 252:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 259:	00 00 00 00 
 25d:	0f 1f 00             	nop    DWORD PTR [rax]
 260:	4c 89 ce             	mov    rsi,r9
 263:	4c 89 c2             	mov    rdx,r8
 266:	e8 00 00 00 00       	call   26b <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x26b>
 26b:	44 0f b6 43 50       	movzx  r8d,BYTE PTR [rbx+0x50]
 270:	48 8b 4b 58          	mov    rcx,QWORD PTR [rbx+0x58]
 274:	48 89 c6             	mov    rsi,rax
 277:	48 c1 ee 39          	shr    rsi,0x39
 27b:	c4 62 b8 f5 c8       	bzhi   r9,rax,r8
 280:	e9 60 fe ff ff       	jmp    e5 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xe5>
 285:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 28c:	00 00 00 00 
 290:	c5 f9 7f 85 30 ff ff 	vmovdqa XMMWORD PTR [rbp-0xd0],xmm0
 297:	ff 
 298:	4c 89 8d 10 ff ff ff 	mov    QWORD PTR [rbp-0xf0],r9
 29f:	4c 89 9d 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],r11
 2a6:	4c 89 85 20 ff ff ff 	mov    QWORD PTR [rbp-0xe0],r8
 2ad:	c5 f9 7f 9d 50 ff ff 	vmovdqa XMMWORD PTR [rbp-0xb0],xmm3
 2b4:	ff 
 2b5:	4d 85 ed             	test   r13,r13
 2b8:	0f 84 12 06 00 00    	je     8d0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x8d0>
 2be:	4c 89 ea             	mov    rdx,r13
 2c1:	4c 89 95 f8 fe ff ff 	mov    QWORD PTR [rbp-0x108],r10
 2c8:	48 89 b5 00 ff ff ff 	mov    QWORD PTR [rbp-0x100],rsi
 2cf:	48 89 8d f0 fe ff ff 	mov    QWORD PTR [rbp-0x110],rcx
 2d6:	e8 00 00 00 00       	call   2db <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x2db>
 2db:	c5 f9 6f 9d 50 ff ff 	vmovdqa xmm3,XMMWORD PTR [rbp-0xb0]
 2e2:	ff 
 2e3:	c5 f9 6f 85 30 ff ff 	vmovdqa xmm0,XMMWORD PTR [rbp-0xd0]
 2ea:	ff 
 2eb:	48 8b b5 00 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x100]
 2f2:	85 c0                	test   eax,eax
 2f4:	4c 8b 95 f8 fe ff ff 	mov    r10,QWORD PTR [rbp-0x108]
 2fb:	4c 8b 85 20 ff ff ff 	mov    r8,QWORD PTR [rbp-0xe0]
 302:	4c 8b 9d 40 ff ff ff 	mov    r11,QWORD PTR [rbp-0xc0]
 309:	4c 8b 8d 10 ff ff ff 	mov    r9,QWORD PTR [rbp-0xf0]
 310:	0f 85 2e fe ff ff    	jne    144 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x144>
 316:	48 8b 9d f0 fe ff ff 	mov    rbx,QWORD PTR [rbp-0x110]
 31d:	4d 89 d4             	mov    r12,r10
 320:	4d 89 f5             	mov    r13,r14
 323:	8b 43 20             	mov    eax,DWORD PTR [rbx+0x20]
 326:	49 83 c5 04          	add    r13,0x4
 32a:	49 83 c4 20          	add    r12,0x20
 32e:	41 89 45 fc          	mov    DWORD PTR [r13-0x4],eax
 332:	4d 39 ef             	cmp    r15,r13
 335:	0f 85 4e fe ff ff    	jne    189 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x189>
 33b:	45 31 c9             	xor    r9d,r9d
 33e:	48 83 bd 48 ff ff ff 	cmp    QWORD PTR [rbp-0xb8],0x0
 345:	00 
 346:	c5 f9 6e 8d 70 ff ff 	vmovd  xmm1,DWORD PTR [rbp-0x90]
 34d:	ff 
 34e:	4c 8b 95 68 ff ff ff 	mov    r10,QWORD PTR [rbp-0x98]
 355:	0f 84 38 03 00 00    	je     693 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x693>
 35b:	4c 8b 9d 78 ff ff ff 	mov    r11,QWORD PTR [rbp-0x88]
 362:	4c 89 cb             	mov    rbx,r9
 365:	4d 89 d4             	mov    r12,r10
 368:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 36f:	00 
 370:	45 0f b7 6c 5c 18    	movzx  r13d,WORD PTR [r12+rbx*2+0x18]
 376:	43 0f b6 84 2b a8 a0 	movzx  eax,BYTE PTR [r11+r13*1+0xa0a8]
 37d:	00 00 
 37f:	47 8b 94 ab 00 60 00 	mov    r10d,DWORD PTR [r11+r13*4+0x6000]
 386:	00 
 387:	83 e0 03             	and    eax,0x3
 38a:	8b 44 85 a0          	mov    eax,DWORD PTR [rbp+rax*4-0x60]
 38e:	89 85 50 ff ff ff    	mov    DWORD PTR [rbp-0xb0],eax
 394:	4c 89 e8             	mov    rax,r13
 397:	48 c1 e0 04          	shl    rax,0x4
 39b:	49 8d 84 04 18 08 00 	lea    rax,[r12+rax*1+0x818]
 3a2:	00 
 3a3:	4c 8b 38             	mov    r15,QWORD PTR [rax]
 3a6:	48 8b 40 08          	mov    rax,QWORD PTR [rax+0x8]
 3aa:	48 89 85 70 ff ff ff 	mov    QWORD PTR [rbp-0x90],rax
 3b1:	43 0f b7 84 6b 00 80 	movzx  eax,WORD PTR [r11+r13*2+0x8000]
 3b8:	00 00 
 3ba:	66 89 85 68 ff ff ff 	mov    WORD PTR [rbp-0x98],ax
 3c1:	48 8b 85 60 ff ff ff 	mov    rax,QWORD PTR [rbp-0xa0]
 3c8:	4c 8b 70 08          	mov    r14,QWORD PTR [rax+0x8]
 3cc:	41 8b 06             	mov    eax,DWORD PTR [r14]
 3cf:	4c 89 b5 30 ff ff ff 	mov    QWORD PTR [rbp-0xd0],r14
 3d6:	89 45 80             	mov    DWORD PTR [rbp-0x80],eax
 3d9:	41 8b 46 04          	mov    eax,DWORD PTR [r14+0x4]
 3dd:	89 85 78 ff ff ff    	mov    DWORD PTR [rbp-0x88],eax
 3e3:	41 0f b6 46 38       	movzx  eax,BYTE PTR [r14+0x38]
 3e8:	3c 01                	cmp    al,0x1
 3ea:	0f 86 b0 03 00 00    	jbe    7a0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x7a0>
 3f0:	49 8b 4e 40          	mov    rcx,QWORD PTR [r14+0x40]
 3f4:	41 0f b6 7e 39       	movzx  edi,BYTE PTR [r14+0x39]
 3f9:	0f 18 19             	prefetcht2 BYTE PTR [rcx]
 3fc:	49 83 ff 08          	cmp    r15,0x8
 400:	0f 87 aa 02 00 00    	ja     6b0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x6b0>
 406:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 40d <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x40d>
 40d:	4a 33 3c 3a          	xor    rdi,QWORD PTR [rdx+r15*1]
 411:	49 83 ff 03          	cmp    r15,0x3
 415:	0f 86 05 04 00 00    	jbe    820 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x820>
 41b:	48 8b b5 70 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x90]
 422:	42 8b 54 3e fc       	mov    edx,DWORD PTR [rsi+r15*1-0x4]
 427:	8b 36                	mov    esi,DWORD PTR [rsi]
 429:	48 c1 e6 20          	shl    rsi,0x20
 42d:	48 09 f2             	or     rdx,rsi
 430:	48 31 d7             	xor    rdi,rdx
 433:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 43a:	f9 d5 79 
 43d:	c4 e2 cb f6 ff       	mulx   rdi,rsi,rdi
 442:	49 89 f8             	mov    r8,rdi
 445:	49 31 f0             	xor    r8,rsi
 448:	c4 42 f8 f5 c8       	bzhi   r9,r8,rax
 44d:	49 c1 e8 39          	shr    r8,0x39
 451:	0f b6 f8             	movzx  edi,al
 454:	48 89 bd 20 ff ff ff 	mov    QWORD PTR [rbp-0xe0],rdi
 45b:	48 8b 85 30 ff ff ff 	mov    rax,QWORD PTR [rbp-0xd0]
 462:	62 d2 7d 08 7a d8    	vpbroadcastb xmm3,r8d
 468:	44 89 95 30 ff ff ff 	mov    DWORD PTR [rbp-0xd0],r10d
 46f:	4c 89 fa             	mov    rdx,r15
 472:	48 c7 85 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],0x0
 479:	00 00 00 00 
 47d:	48 8b 70 48          	mov    rsi,QWORD PTR [rax+0x48]
 481:	49 89 f2             	mov    r10,rsi
 484:	c4 a1 7a 6f 04 09    	vmovdqu xmm0,XMMWORD PTR [rcx+r9*1]
 48a:	4b 8d 04 49          	lea    rax,[r9+r9*2]
 48e:	48 c1 e0 04          	shl    rax,0x4
 492:	41 0f 18 0c 02       	prefetcht0 BYTE PTR [r10+rax*1]
 497:	c5 e1 74 d0          	vpcmpeqb xmm2,xmm3,xmm0
 49b:	c5 79 d7 c2          	vpmovmskb r8d,xmm2
 49f:	45 85 c0             	test   r8d,r8d
 4a2:	74 3c                	je     4e0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x4e0>
 4a4:	48 8b bd 20 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xe0]
 4ab:	f3 41 0f bc c0       	tzcnt  eax,r8d
 4b0:	4c 01 c8             	add    rax,r9
 4b3:	c4 e2 c0 f5 c0       	bzhi   rax,rax,rdi
 4b8:	4c 8d 3c 40          	lea    r15,[rax+rax*2]
 4bc:	49 c1 e7 04          	shl    r15,0x4
 4c0:	4d 01 d7             	add    r15,r10
 4c3:	49 8b 3f             	mov    rdi,QWORD PTR [r15]
 4c6:	49 39 57 08          	cmp    QWORD PTR [r15+0x8],rdx
 4ca:	74 34                	je     500 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x500>
 4cc:	c4 c2 38 f3 c8       	blsr   r8d,r8d
 4d1:	75 d1                	jne    4a4 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x4a4>
 4d3:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 4da:	00 00 00 00 
 4de:	66 90                	xchg   ax,ax
 4e0:	c4 e2 79 08 c0       	vpsignb xmm0,xmm0,xmm0
 4e5:	c5 f9 d7 c0          	vpmovmskb eax,xmm0
 4e9:	85 c0                	test   eax,eax
 4eb:	0f 84 4e 05 00 00    	je     a3f <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xa3f>
 4f1:	44 8b 95 30 ff ff ff 	mov    r10d,DWORD PTR [rbp-0xd0]
 4f8:	31 d2                	xor    edx,edx
 4fa:	e9 c1 00 00 00       	jmp    5c0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x5c0>
 4ff:	90                   	nop
 500:	c5 f9 7f 85 00 ff ff 	vmovdqa XMMWORD PTR [rbp-0x100],xmm0
 507:	ff 
 508:	4c 89 8d e0 fe ff ff 	mov    QWORD PTR [rbp-0x120],r9
 50f:	4c 89 95 e8 fe ff ff 	mov    QWORD PTR [rbp-0x118],r10
 516:	44 89 85 f0 fe ff ff 	mov    DWORD PTR [rbp-0x110],r8d
 51d:	c5 f9 7f 9d 10 ff ff 	vmovdqa XMMWORD PTR [rbp-0xf0],xmm3
 524:	ff 
 525:	48 89 8d f8 fe ff ff 	mov    QWORD PTR [rbp-0x108],rcx
 52c:	48 85 d2             	test   rdx,rdx
 52f:	74 6c                	je     59d <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x59d>
 531:	48 8b b5 70 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x90]
 538:	c5 f9 7e 8d d4 fe ff 	vmovd  DWORD PTR [rbp-0x12c],xmm1
 53f:	ff 
 540:	4c 89 9d c8 fe ff ff 	mov    QWORD PTR [rbp-0x138],r11
 547:	48 89 95 d8 fe ff ff 	mov    QWORD PTR [rbp-0x128],rdx
 54e:	e8 00 00 00 00       	call   553 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x553>
 553:	c5 f9 6e 8d d4 fe ff 	vmovd  xmm1,DWORD PTR [rbp-0x12c]
 55a:	ff 
 55b:	c5 f9 6f 9d 10 ff ff 	vmovdqa xmm3,XMMWORD PTR [rbp-0xf0]
 562:	ff 
 563:	48 8b 95 d8 fe ff ff 	mov    rdx,QWORD PTR [rbp-0x128]
 56a:	85 c0                	test   eax,eax
 56c:	c5 f9 6f 85 00 ff ff 	vmovdqa xmm0,XMMWORD PTR [rbp-0x100]
 573:	ff 
 574:	4c 8b 9d c8 fe ff ff 	mov    r11,QWORD PTR [rbp-0x138]
 57b:	48 8b 8d f8 fe ff ff 	mov    rcx,QWORD PTR [rbp-0x108]
 582:	44 8b 85 f0 fe ff ff 	mov    r8d,DWORD PTR [rbp-0x110]
 589:	4c 8b 95 e8 fe ff ff 	mov    r10,QWORD PTR [rbp-0x118]
 590:	4c 8b 8d e0 fe ff ff 	mov    r9,QWORD PTR [rbp-0x120]
 597:	0f 85 2f ff ff ff    	jne    4cc <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x4cc>
 59d:	44 8b 95 30 ff ff ff 	mov    r10d,DWORD PTR [rbp-0xd0]
 5a4:	4d 89 f8             	mov    r8,r15
 5a7:	41 8b 40 20          	mov    eax,DWORD PTR [r8+0x20]
 5ab:	41 0f b6 50 28       	movzx  edx,BYTE PTR [r8+0x28]
 5b0:	89 45 80             	mov    DWORD PTR [rbp-0x80],eax
 5b3:	41 8b 40 24          	mov    eax,DWORD PTR [r8+0x24]
 5b7:	c1 e2 02             	shl    edx,0x2
 5ba:	89 85 78 ff ff ff    	mov    DWORD PTR [rbp-0x88],eax
 5c0:	8b 85 78 ff ff ff    	mov    eax,DWORD PTR [rbp-0x88]
 5c6:	8b b5 50 ff ff ff    	mov    esi,DWORD PTR [rbp-0xb0]
 5cc:	01 c6                	add    esi,eax
 5ce:	66 81 bd 68 ff ff ff 	cmp    WORD PTR [rbp-0x98],0x1f3
 5d5:	f3 01 
 5d7:	0f 97 c0             	seta   al
 5da:	44 39 55 80          	cmp    DWORD PTR [rbp-0x80],r10d
 5de:	0f 92 c1             	setb   cl
 5e1:	09 c8                	or     eax,ecx
 5e3:	0f b6 c8             	movzx  ecx,al
 5e6:	8d 04 09             	lea    eax,[rcx+rcx*1]
 5e9:	31 c9                	xor    ecx,ecx
 5eb:	41 81 fa e7 03 00 00 	cmp    r10d,0x3e7
 5f2:	76 23                	jbe    617 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x617>
 5f4:	44 89 d1             	mov    ecx,r10d
 5f7:	bf 20 00 00 00       	mov    edi,0x20
 5fc:	48 69 c9 d3 4d 62 10 	imul   rcx,rcx,0x10624dd3
 603:	48 c1 e9 26          	shr    rcx,0x26
 607:	f3 0f bd c9          	lzcnt  ecx,ecx
 60b:	29 cf                	sub    edi,ecx
 60d:	b9 07 00 00 00       	mov    ecx,0x7
 612:	39 cf                	cmp    edi,ecx
 614:	0f 4e cf             	cmovle ecx,edi
 617:	45 89 94 9c 18 78 00 	mov    DWORD PTR [r12+rbx*4+0x7818],r10d
 61e:	00 
 61f:	c4 81 79 6e 84 ab 00 	vmovd  xmm0,DWORD PTR [r11+r13*4+0x7000]
 626:	70 00 00 
 629:	41 89 b4 9c 18 68 00 	mov    DWORD PTR [r12+rbx*4+0x6818],esi
 630:	00 
 631:	c4 e2 79 3b c1       	vpminud xmm0,xmm0,xmm1
 636:	c4 c1 79 7e 84 9c 18 	vmovd  DWORD PTR [r12+rbx*4+0x8818],xmm0
 63d:	88 00 00 
 640:	43 8b b4 ac 18 58 00 	mov    esi,DWORD PTR [r12+r13*4+0x5818]
 647:	00 
 648:	41 89 b4 9c 18 58 00 	mov    DWORD PTR [r12+rbx*4+0x5818],esi
 64f:	00 
 650:	43 0f b7 b4 6b 00 88 	movzx  esi,WORD PTR [r11+r13*2+0x8800]
 657:	00 00 
 659:	83 e6 03             	and    esi,0x3
 65c:	41 8b 74 b6 68       	mov    esi,DWORD PTR [r14+rsi*4+0x68]
 661:	41 89 b4 9c 18 98 00 	mov    DWORD PTR [r12+rbx*4+0x9818],esi
 668:	00 
 669:	43 0b 94 ac 18 48 00 	or     edx,DWORD PTR [r12+r13*4+0x4818]
 670:	00 
 671:	09 d0                	or     eax,edx
 673:	41 89 84 9c 18 48 00 	mov    DWORD PTR [r12+rbx*4+0x4818],eax
 67a:	00 
 67b:	41 88 8c 1c 18 c8 00 	mov    BYTE PTR [r12+rbx*1+0xc818],cl
 682:	00 
 683:	48 ff c3             	inc    rbx
 686:	48 39 9d 48 ff ff ff 	cmp    QWORD PTR [rbp-0xb8],rbx
 68d:	0f 85 dd fc ff ff    	jne    370 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x370>
 693:	48 8d 65 d0          	lea    rsp,[rbp-0x30]
 697:	5b                   	pop    rbx
 698:	41 5a                	pop    r10
 69a:	41 5c                	pop    r12
 69c:	41 5d                	pop    r13
 69e:	41 5e                	pop    r14
 6a0:	41 5f                	pop    r15
 6a2:	5d                   	pop    rbp
 6a3:	c3                   	ret
 6a4:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 6ab:	00 00 00 00 
 6af:	90                   	nop
 6b0:	49 83 ff 10          	cmp    r15,0x10
 6b4:	0f 86 a6 01 00 00    	jbe    860 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x860>
 6ba:	49 83 ff 20          	cmp    r15,0x20
 6be:	77 70                	ja     730 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x730>
 6c0:	48 8b b5 70 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x90]
 6c7:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 6ce <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x6ce>
 6ce:	49 b8 44 73 70 03 2e 	movabs r8,0x13198a2e03707344
 6d5:	8a 19 13 
 6d8:	4a 33 3c 3a          	xor    rdi,QWORD PTR [rdx+r15*1]
 6dc:	48 8b 56 08          	mov    rdx,QWORD PTR [rsi+0x8]
 6e0:	4c 33 06             	xor    r8,QWORD PTR [rsi]
 6e3:	48 31 fa             	xor    rdx,rdi
 6e6:	c4 42 bb f6 c8       	mulx   r9,r8,r8
 6eb:	4a 8d 54 3e f0       	lea    rdx,[rsi+r15*1-0x10]
 6f0:	48 be 89 6c 4e ec 98 	movabs rsi,0x82efa98ec4e6c89
 6f7:	fa 2e 08 
 6fa:	48 33 32             	xor    rsi,QWORD PTR [rdx]
 6fd:	48 33 7a 08          	xor    rdi,QWORD PTR [rdx+0x8]
 701:	48 89 f2             	mov    rdx,rsi
 704:	c4 e2 cb f6 ff       	mulx   rdi,rsi,rdi
 709:	4c 89 ca             	mov    rdx,r9
 70c:	48 89 b5 20 ff ff ff 	mov    QWORD PTR [rbp-0xe0],rsi
 713:	48 89 bd 28 ff ff ff 	mov    QWORD PTR [rbp-0xd8],rdi
 71a:	48 31 fa             	xor    rdx,rdi
 71d:	48 8b bd 20 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xe0]
 724:	49 31 f8             	xor    r8,rdi
 727:	49 31 d0             	xor    r8,rdx
 72a:	e9 19 fd ff ff       	jmp    448 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x448>
 72f:	90                   	nop
 730:	48 8b b5 70 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x90]
 737:	4c 89 fa             	mov    rdx,r15
 73a:	c5 f9 7e 8d 40 ff ff 	vmovd  DWORD PTR [rbp-0xc0],xmm1
 741:	ff 
 742:	4c 89 9d 00 ff ff ff 	mov    QWORD PTR [rbp-0x100],r11
 749:	44 89 95 10 ff ff ff 	mov    DWORD PTR [rbp-0xf0],r10d
 750:	e8 00 00 00 00       	call   755 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x755>
 755:	41 0f b6 7e 38       	movzx  edi,BYTE PTR [r14+0x38]
 75a:	49 8b 4e 40          	mov    rcx,QWORD PTR [r14+0x40]
 75e:	c5 f9 6e 8d 40 ff ff 	vmovd  xmm1,DWORD PTR [rbp-0xc0]
 765:	ff 
 766:	49 89 c0             	mov    r8,rax
 769:	44 8b 95 10 ff ff ff 	mov    r10d,DWORD PTR [rbp-0xf0]
 770:	4c 8b 9d 00 ff ff ff 	mov    r11,QWORD PTR [rbp-0x100]
 777:	49 c1 e8 39          	shr    r8,0x39
 77b:	c4 62 c0 f5 c8       	bzhi   r9,rax,rdi
 780:	48 8b 85 60 ff ff ff 	mov    rax,QWORD PTR [rbp-0xa0]
 787:	48 89 bd 20 ff ff ff 	mov    QWORD PTR [rbp-0xe0],rdi
 78e:	4c 8b 70 08          	mov    r14,QWORD PTR [rax+0x8]
 792:	e9 c4 fc ff ff       	jmp    45b <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x45b>
 797:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
 79e:	00 00 
 7a0:	49 8b 46 38          	mov    rax,QWORD PTR [r14+0x38]
 7a4:	48 c1 e8 11          	shr    rax,0x11
 7a8:	0f 84 4a fd ff ff    	je     4f8 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x4f8>
 7ae:	4d 8b 46 48          	mov    r8,QWORD PTR [r14+0x48]
 7b2:	49 8b 50 08          	mov    rdx,QWORD PTR [r8+0x8]
 7b6:	49 8b 38             	mov    rdi,QWORD PTR [r8]
 7b9:	4c 39 fa             	cmp    rdx,r15
 7bc:	0f 85 36 fd ff ff    	jne    4f8 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x4f8>
 7c2:	48 85 d2             	test   rdx,rdx
 7c5:	0f 84 dc fd ff ff    	je     5a7 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x5a7>
 7cb:	48 8b b5 70 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x90]
 7d2:	c5 f9 7e 8d 30 ff ff 	vmovd  DWORD PTR [rbp-0xd0],xmm1
 7d9:	ff 
 7da:	4c 89 9d 10 ff ff ff 	mov    QWORD PTR [rbp-0xf0],r11
 7e1:	4c 89 85 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],r8
 7e8:	44 89 95 20 ff ff ff 	mov    DWORD PTR [rbp-0xe0],r10d
 7ef:	e8 00 00 00 00       	call   7f4 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x7f4>
 7f4:	c5 f9 6e 8d 30 ff ff 	vmovd  xmm1,DWORD PTR [rbp-0xd0]
 7fb:	ff 
 7fc:	44 8b 95 20 ff ff ff 	mov    r10d,DWORD PTR [rbp-0xe0]
 803:	4c 8b 85 40 ff ff ff 	mov    r8,QWORD PTR [rbp-0xc0]
 80a:	85 c0                	test   eax,eax
 80c:	4c 8b 9d 10 ff ff ff 	mov    r11,QWORD PTR [rbp-0xf0]
 813:	0f 84 8e fd ff ff    	je     5a7 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x5a7>
 819:	31 d2                	xor    edx,edx
 81b:	e9 a0 fd ff ff       	jmp    5c0 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x5c0>
 820:	ba 57 00 00 00       	mov    edx,0x57
 825:	4d 85 ff             	test   r15,r15
 828:	0f 84 02 fc ff ff    	je     430 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x430>
 82e:	4c 8b 8d 70 ff ff ff 	mov    r9,QWORD PTR [rbp-0x90]
 835:	41 0f b6 31          	movzx  esi,BYTE PTR [r9]
 839:	43 0f b6 54 39 ff    	movzx  edx,BYTE PTR [r9+r15*1-0x1]
 83f:	c1 e6 10             	shl    esi,0x10
 842:	09 f2                	or     edx,esi
 844:	4c 89 fe             	mov    rsi,r15
 847:	48 d1 ee             	shr    rsi,1
 84a:	41 0f b6 34 31       	movzx  esi,BYTE PTR [r9+rsi*1]
 84f:	c1 e6 08             	shl    esi,0x8
 852:	09 f2                	or     edx,esi
 854:	e9 d7 fb ff ff       	jmp    430 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x430>
 859:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 860:	48 8b 95 70 ff ff ff 	mov    rdx,QWORD PTR [rbp-0x90]
 867:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 86e <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x86e>
 86e:	48 33 3a             	xor    rdi,QWORD PTR [rdx]
 871:	4a 33 3c 3e          	xor    rdi,QWORD PTR [rsi+r15*1]
 875:	48 89 fe             	mov    rsi,rdi
 878:	48 89 d7             	mov    rdi,rdx
 87b:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 882:	f9 d5 79 
 885:	4a 33 54 3f f8       	xor    rdx,QWORD PTR [rdi+r15*1-0x8]
 88a:	c4 e2 cb f6 fe       	mulx   rdi,rsi,rsi
 88f:	49 89 f8             	mov    r8,rdi
 892:	49 31 f0             	xor    r8,rsi
 895:	e9 ae fb ff ff       	jmp    448 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x448>
 89a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 8a0:	b8 57 00 00 00       	mov    eax,0x57
 8a5:	4d 85 c0             	test   r8,r8
 8a8:	0f 84 15 f8 ff ff    	je     c3 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xc3>
 8ae:	41 0f b6 31          	movzx  esi,BYTE PTR [r9]
 8b2:	43 0f b6 44 01 ff    	movzx  eax,BYTE PTR [r9+r8*1-0x1]
 8b8:	49 d1 e8             	shr    r8,1
 8bb:	c1 e6 10             	shl    esi,0x10
 8be:	09 f0                	or     eax,esi
 8c0:	43 0f b6 34 01       	movzx  esi,BYTE PTR [r9+r8*1]
 8c5:	c1 e6 08             	shl    esi,0x8
 8c8:	09 f0                	or     eax,esi
 8ca:	e9 f4 f7 ff ff       	jmp    c3 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xc3>
 8cf:	90                   	nop
 8d0:	4d 89 d4             	mov    r12,r10
 8d3:	48 89 cb             	mov    rbx,rcx
 8d6:	4d 89 f5             	mov    r13,r14
 8d9:	e9 45 fa ff ff       	jmp    323 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x323>
 8de:	66 90                	xchg   ax,ax
 8e0:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 8e7 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x8e7>
 8e7:	49 33 39             	xor    rdi,QWORD PTR [r9]
 8ea:	4a 33 3c 00          	xor    rdi,QWORD PTR [rax+r8*1]
 8ee:	48 b8 f5 8c 1e de e0 	movabs rax,0x79d5f9e0de1e8cf5
 8f5:	f9 d5 79 
 8f8:	4b 33 44 01 f8       	xor    rax,QWORD PTR [r9+r8*1-0x8]
 8fd:	48 89 fa             	mov    rdx,rdi
 900:	c4 e2 cb f6 f8       	mulx   rdi,rsi,rax
 905:	48 31 fe             	xor    rsi,rdi
 908:	e9 cb f7 ff ff       	jmp    d8 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xd8>
 90d:	0f 1f 00             	nop    DWORD PTR [rax]
 910:	48 83 bd 48 ff ff ff 	cmp    QWORD PTR [rbp-0xb8],0x0
 917:	00 
 918:	4c 8b 7e 08          	mov    r15,QWORD PTR [rsi+0x8]
 91c:	0f 84 71 fd ff ff    	je     693 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x693>
 922:	48 89 df             	mov    rdi,rbx
 925:	45 31 e4             	xor    r12d,r12d
 928:	48 8b 9d 60 ff ff ff 	mov    rbx,QWORD PTR [rbp-0xa0]
 92f:	c5 f9 7e 4d 80       	vmovd  DWORD PTR [rbp-0x80],xmm1
 934:	49 89 f5             	mov    r13,rsi
 937:	4c 89 bd 78 ff ff ff 	mov    QWORD PTR [rbp-0x88],r15
 93e:	eb 04                	jmp    944 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x944>
 940:	48 8b 7b 08          	mov    rdi,QWORD PTR [rbx+0x8]
 944:	47 0f b7 7c 65 18    	movzx  r15d,WORD PTR [r13+r12*2+0x18]
 94a:	48 8b 85 78 ff ff ff 	mov    rax,QWORD PTR [rbp-0x88]
 951:	48 83 ec 30          	sub    rsp,0x30
 955:	4d 6b f7 68          	imul   r14,r15,0x68
 959:	49 01 c6             	add    r14,rax
 95c:	4c 89 f8             	mov    rax,r15
 95f:	48 c1 e0 04          	shl    rax,0x4
 963:	c4 c1 7a 6f a4 05 18 	vmovdqu xmm4,XMMWORD PTR [r13+rax*1+0x818]
 96a:	08 00 00 
 96d:	49 8b 46 48          	mov    rax,QWORD PTR [r14+0x48]
 971:	49 8b 56 50          	mov    rdx,QWORD PTR [r14+0x50]
 975:	48 89 45 b8          	mov    QWORD PTR [rbp-0x48],rax
 979:	41 8b 46 18          	mov    eax,DWORD PTR [r14+0x18]
 97d:	48 89 55 b0          	mov    QWORD PTR [rbp-0x50],rdx
 981:	c5 f9 7f 65 a0       	vmovdqa XMMWORD PTR [rbp-0x60],xmm4
 986:	c5 fe 6f 6d a0       	vmovdqu ymm5,YMMWORD PTR [rbp-0x60]
 98b:	89 45 c0             	mov    DWORD PTR [rbp-0x40],eax
 98e:	41 0f b7 46 20       	movzx  eax,WORD PTR [r14+0x20]
 993:	66 89 45 c4          	mov    WORD PTR [rbp-0x3c],ax
 997:	c5 fe 7f 2c 24       	vmovdqu YMMWORD PTR [rsp],ymm5
 99c:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 9a0:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
 9a5:	c5 f8 77             	vzeroupper
 9a8:	e8 00 00 00 00       	call   9ad <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x9ad>
 9ad:	45 8b 46 18          	mov    r8d,DWORD PTR [r14+0x18]
 9b1:	48 89 c7             	mov    rdi,rax
 9b4:	48 89 45 94          	mov    QWORD PTR [rbp-0x6c],rax
 9b8:	89 55 9c             	mov    DWORD PTR [rbp-0x64],edx
 9bb:	48 83 c4 30          	add    rsp,0x30
 9bf:	48 c1 ef 20          	shr    rdi,0x20
 9c3:	47 89 84 a5 18 78 00 	mov    DWORD PTR [r13+r12*4+0x7818],r8d
 9ca:	00 
 9cb:	c4 c1 79 6e 46 1c    	vmovd  xmm0,DWORD PTR [r14+0x1c]
 9d1:	c4 e2 79 3b 45 80    	vpminud xmm0,xmm0,XMMWORD PTR [rbp-0x80]
 9d7:	43 89 84 a5 18 68 00 	mov    DWORD PTR [r13+r12*4+0x6818],eax
 9de:	00 
 9df:	4c 8b 43 08          	mov    r8,QWORD PTR [rbx+0x8]
 9e3:	c4 81 79 7e 84 a5 18 	vmovd  DWORD PTR [r13+r12*4+0x8818],xmm0
 9ea:	88 00 00 
 9ed:	43 8b 84 bd 18 58 00 	mov    eax,DWORD PTR [r13+r15*4+0x5818]
 9f4:	00 
 9f5:	43 89 84 a5 18 58 00 	mov    DWORD PTR [r13+r12*4+0x5818],eax
 9fc:	00 
 9fd:	41 0f b7 46 22       	movzx  eax,WORD PTR [r14+0x22]
 a02:	83 e0 03             	and    eax,0x3
 a05:	41 8b 44 80 68       	mov    eax,DWORD PTR [r8+rax*4+0x68]
 a0a:	43 89 84 a5 18 98 00 	mov    DWORD PTR [r13+r12*4+0x9818],eax
 a11:	00 
 a12:	43 0b 94 bd 18 48 00 	or     edx,DWORD PTR [r13+r15*4+0x4818]
 a19:	00 
 a1a:	43 89 94 a5 18 48 00 	mov    DWORD PTR [r13+r12*4+0x4818],edx
 a21:	00 
 a22:	43 88 bc 25 18 c8 00 	mov    BYTE PTR [r13+r12*1+0xc818],dil
 a29:	00 
 a2a:	49 ff c4             	inc    r12
 a2d:	4c 39 a5 48 ff ff ff 	cmp    QWORD PTR [rbp-0xb8],r12
 a34:	0f 85 06 ff ff ff    	jne    940 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x940>
 a3a:	e9 54 fc ff ff       	jmp    693 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x693>
 a3f:	48 83 85 40 ff ff ff 	add    QWORD PTR [rbp-0xc0],0x10
 a46:	10 
 a47:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
 a4e:	49 01 c1             	add    r9,rax
 a51:	48 8b 85 20 ff ff ff 	mov    rax,QWORD PTR [rbp-0xe0]
 a58:	c4 42 f8 f5 c9       	bzhi   r9,r9,rax
 a5d:	e9 22 fa ff ff       	jmp    484 <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0x484>
 a62:	48 83 45 80 10       	add    QWORD PTR [rbp-0x80],0x10
 a67:	48 8b 45 80          	mov    rax,QWORD PTR [rbp-0x80]
 a6b:	49 01 c1             	add    r9,rax
 a6e:	c4 42 b8 f5 c9       	bzhi   r9,r9,r8
 a73:	e9 87 f6 ff ff       	jmp    ff <hotpath::episode21::(anonymous namespace)::RouteSloBatchStage::ProcessBatch(hotpath::episode21::SpanBatch&) const+0xff>

Disassembly of section .text.unlikely._ZN7hotpath9episode2133ExecuteFusedMonolithOwnedPipelineESt4spanIKNS0_16RawTelemetrySpanELm18446744073709551615EERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]>:
   0:	48 8b 8d 40 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xc0]
   7:	48 8b bd 38 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc8]
   e:	45 31 c9             	xor    r9d,r9d
  11:	4d 89 f0             	mov    r8,r14
  14:	31 d2                	xor    edx,edx
  16:	48 89 ce             	mov    rsi,rcx
  19:	e8 00 00 00 00       	call   1e <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x1e>
  1e:	48 8b 4d a0          	mov    rcx,QWORD PTR [rbp-0x60]
  22:	e9 00 00 00 00       	jmp    27 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x27>
  27:	f3 0f 1e fa          	endbr64
  2b:	e9 00 00 00 00       	jmp    30 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x30>
  30:	48 8b 7d a0          	mov    rdi,QWORD PTR [rbp-0x60]
  34:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
  3b:	48 39 c7             	cmp    rdi,rax
  3e:	75 1a                	jne    5a <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x5a>
  40:	c5 f8 77             	vzeroupper
  43:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
  47:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
  4e:	00 00 
  50:	75 1a                	jne    6c <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x6c>
  52:	48 89 df             	mov    rdi,rbx
  55:	e8 00 00 00 00       	call   5a <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x5a>
  5a:	48 8b 45 b0          	mov    rax,QWORD PTR [rbp-0x50]
  5e:	48 8d 70 01          	lea    rsi,[rax+0x1]
  62:	c5 f8 77             	vzeroupper
  65:	e8 00 00 00 00       	call   6a <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x6a>
  6a:	eb d7                	jmp    43 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x43>
  6c:	e8 00 00 00 00       	call   71 <.LC8+0x5e>

Disassembly of section .text._ZN7hotpath9episode2133ExecuteFusedMonolithOwnedPipelineESt4spanIKNS0_16RawTelemetrySpanELm18446744073709551615EERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 6b d2 68          	imul   rdx,rdx,0x68
   9:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
   d:	48 89 e5             	mov    rbp,rsp
  10:	41 57                	push   r15
  12:	41 56                	push   r14
  14:	41 55                	push   r13
  16:	41 54                	push   r12
  18:	41 52                	push   r10
  1a:	53                   	push   rbx
  1b:	49 89 fc             	mov    r12,rdi
  1e:	48 81 ec c0 00 00 00 	sub    rsp,0xc0
  25:	64 48 8b 04 25 28 00 	mov    rax,QWORD PTR fs:0x28
  2c:	00 00 
  2e:	48 89 45 c8          	mov    QWORD PTR [rbp-0x38],rax
  32:	31 c0                	xor    eax,eax
  34:	62 f1 7f 48 7f 07    	vmovdqu8 ZMMWORD PTR [rdi],zmm0
  3a:	62 f1 7f 48 7f 87 28 	vmovdqu8 ZMMWORD PTR [rdi+0x28],zmm0
  41:	00 00 00 
  44:	8b 41 0c             	mov    eax,DWORD PTR [rcx+0xc]
  47:	89 85 34 ff ff ff    	mov    DWORD PTR [rbp-0xcc],eax
  4d:	48 8d 04 16          	lea    rax,[rsi+rdx*1]
  51:	48 89 85 48 ff ff ff 	mov    QWORD PTR [rbp-0xb8],rax
  58:	48 39 f0             	cmp    rax,rsi
  5b:	0f 84 2f 03 00 00    	je     390 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x390>
  61:	49 89 cd             	mov    r13,rcx
  64:	48 8d 5e 28          	lea    rbx,[rsi+0x28]
  68:	c5 f8 77             	vzeroupper
  6b:	eb 1b                	jmp    88 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x88>
  6d:	0f 1f 00             	nop    DWORD PTR [rax]
  70:	48 8d 43 68          	lea    rax,[rbx+0x68]
  74:	48 83 c3 40          	add    rbx,0x40
  78:	48 39 9d 48 ff ff ff 	cmp    QWORD PTR [rbp-0xb8],rbx
  7f:	0f 84 1b 03 00 00    	je     3a0 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x3a0>
  85:	48 89 c3             	mov    rbx,rax
  88:	8b 43 f0             	mov    eax,DWORD PTR [rbx-0x10]
  8b:	85 c0                	test   eax,eax
  8d:	74 e1                	je     70 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x70>
  8f:	4c 8b 73 08          	mov    r14,QWORD PTR [rbx+0x8]
  93:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
  96:	49 83 fe 07          	cmp    r14,0x7
  9a:	76 d4                	jbe    70 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x70>
  9c:	48 b8 2f 61 70 69 2f 	movabs rax,0x2f32762f6970612f
  a3:	76 32 2f 
  a6:	49 39 07             	cmp    QWORD PTR [r15],rax
  a9:	75 c5                	jne    70 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x70>
  ab:	4c 89 f2             	mov    rdx,r14
  ae:	be 3f 00 00 00       	mov    esi,0x3f
  b3:	4c 89 ff             	mov    rdi,r15
  b6:	e8 00 00 00 00       	call   bb <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0xbb>
  bb:	48 85 c0             	test   rax,rax
  be:	0f 84 28 04 00 00    	je     4ec <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x4ec>
  c4:	4c 29 f8             	sub    rax,r15
  c7:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
  cb:	0f 84 1b 04 00 00    	je     4ec <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x4ec>
  d1:	49 39 c6             	cmp    r14,rax
  d4:	48 c7 45 a8 00 00 00 	mov    QWORD PTR [rbp-0x58],0x0
  db:	00 
  dc:	c6 45 b0 00          	mov    BYTE PTR [rbp-0x50],0x0
  e0:	4c 0f 47 f0          	cmova  r14,rax
  e4:	48 8d 45 a0          	lea    rax,[rbp-0x60]
  e8:	48 89 85 38 ff ff ff 	mov    QWORD PTR [rbp-0xc8],rax
  ef:	48 8d 45 b0          	lea    rax,[rbp-0x50]
  f3:	48 89 85 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],rax
  fa:	48 89 45 a0          	mov    QWORD PTR [rbp-0x60],rax
  fe:	4d 85 f6             	test   r14,r14
 101:	0f 88 47 04 00 00    	js     54e <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x54e>
 107:	49 83 fe 0f          	cmp    r14,0xf
 10b:	0f 87 0f 03 00 00    	ja     420 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x420>
 111:	49 39 c7             	cmp    r15,rax
 114:	0f 84 00 00 00 00    	je     11a <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x11a>
 11a:	4d 85 f6             	test   r14,r14
 11d:	0f 85 dd 02 00 00    	jne    400 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x400>
 123:	48 8b 8d 40 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xc0]
 12a:	48 8b b5 38 ff ff ff 	mov    rsi,QWORD PTR [rbp-0xc8]
 131:	4c 89 75 a8          	mov    QWORD PTR [rbp-0x58],r14
 135:	c7 85 38 ff ff ff 08 	mov    DWORD PTR [rbp-0xc8],0x8
 13c:	00 00 00 
 13f:	42 c6 04 31 00       	mov    BYTE PTR [rcx+r14*1],0x0
 144:	45 0f b6 55 20       	movzx  r10d,BYTE PTR [r13+0x20]
 149:	c5 fa 7e 43 e8       	vmovq  xmm0,QWORD PTR [rbx-0x18]
 14e:	44 8b 7b f4          	mov    r15d,DWORD PTR [rbx-0xc]
 152:	48 8b 43 e0          	mov    rax,QWORD PTR [rbx-0x20]
 156:	0f b7 4b f8          	movzx  ecx,WORD PTR [rbx-0x8]
 15a:	41 80 fa 01          	cmp    r10b,0x1
 15e:	0f 86 6c 02 00 00    	jbe    3d0 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x3d0>
 164:	45 0f b6 45 21       	movzx  r8d,BYTE PTR [r13+0x21]
 169:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 170:	f9 d5 79 
 173:	4d 8b 5d 28          	mov    r11,QWORD PTR [r13+0x28]
 177:	4d 8b 75 30          	mov    r14,QWORD PTR [r13+0x30]
 17b:	49 31 c0             	xor    r8,rax
 17e:	41 0f 18 1b          	prefetcht2 BYTE PTR [r11]
 182:	48 c7 85 20 ff ff ff 	mov    QWORD PTR [rbp-0xe0],0x0
 189:	00 00 00 00 
 18d:	c4 42 bb f6 c8       	mulx   r9,r8,r8
 192:	4d 31 c8             	xor    r8,r9
 195:	45 0f b6 ca          	movzx  r9d,r10b
 199:	4c 89 c2             	mov    rdx,r8
 19c:	c4 c2 a8 f5 f8       	bzhi   rdi,r8,r10
 1a1:	48 c1 ea 39          	shr    rdx,0x39
 1a5:	62 f2 7d 08 7a e2    	vpbroadcastb xmm4,edx
 1ab:	c4 c1 7a 6f 14 3b    	vmovdqu xmm2,XMMWORD PTR [r11+rdi*1]
 1b1:	48 8d 14 7f          	lea    rdx,[rdi+rdi*2]
 1b5:	41 0f 18 0c d6       	prefetcht0 BYTE PTR [r14+rdx*8]
 1ba:	c5 d9 74 da          	vpcmpeqb xmm3,xmm4,xmm2
 1be:	c5 79 d7 c3          	vpmovmskb r8d,xmm3
 1c2:	45 85 c0             	test   r8d,r8d
 1c5:	0f 84 f5 02 00 00    	je     4c0 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x4c0>
 1cb:	f3 41 0f bc d0       	tzcnt  edx,r8d
 1d0:	48 01 fa             	add    rdx,rdi
 1d3:	c4 e2 b0 f5 d2       	bzhi   rdx,rdx,r9
 1d8:	48 8d 14 52          	lea    rdx,[rdx+rdx*2]
 1dc:	4d 8d 14 d6          	lea    r10,[r14+rdx*8]
 1e0:	49 3b 02             	cmp    rax,QWORD PTR [r10]
 1e3:	0f 85 c7 02 00 00    	jne    4b0 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x4b0>
 1e9:	31 ff                	xor    edi,edi
 1eb:	41 80 7a 08 00       	cmp    BYTE PTR [r10+0x8],0x0
 1f0:	74 4d                	je     23f <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x23f>
 1f2:	66 81 f9 8f 01       	cmp    cx,0x18f
 1f7:	77 27                	ja     220 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x220>
 1f9:	41 8b 42 0c          	mov    eax,DWORD PTR [r10+0xc]
 1fd:	83 f8 01             	cmp    eax,0x1
 200:	76 1e                	jbe    220 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x220>
 202:	41 89 c0             	mov    r8d,eax
 205:	31 d2                	xor    edx,edx
 207:	c4 e1 f9 7e c0       	vmovq  rax,xmm0
 20c:	49 f7 f0             	div    r8
 20f:	48 85 d2             	test   rdx,rdx
 212:	75 2b                	jne    23f <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x23f>
 214:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 21b:	00 00 00 00 
 21f:	90                   	nop
 220:	41 8b 42 10          	mov    eax,DWORD PTR [r10+0x10]
 224:	bf 01 00 00 00       	mov    edi,0x1
 229:	89 85 30 ff ff ff    	mov    DWORD PTR [rbp-0xd0],eax
 22f:	31 c0                	xor    eax,eax
 231:	41 80 7a 09 01       	cmp    BYTE PTR [r10+0x9],0x1
 236:	0f 94 c0             	sete   al
 239:	89 85 2c ff ff ff    	mov    DWORD PTR [rbp-0xd4],eax
 23f:	40 88 bd 60 ff ff ff 	mov    BYTE PTR [rbp-0xa0],dil
 246:	40 84 ff             	test   dil,dil
 249:	0f 84 12 01 00 00    	je     361 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x361>
 24f:	8b 85 34 ff ff ff    	mov    eax,DWORD PTR [rbp-0xcc]
 255:	48 8b 56 08          	mov    rdx,QWORD PTR [rsi+0x8]
 259:	66 89 4d 94          	mov    WORD PTR [rbp-0x6c],cx
 25d:	4c 89 ef             	mov    rdi,r13
 260:	44 39 f8             	cmp    eax,r15d
 263:	48 89 95 70 ff ff ff 	mov    QWORD PTR [rbp-0x90],rdx
 26a:	48 8b 53 28          	mov    rdx,QWORD PTR [rbx+0x28]
 26e:	4c 0f 46 f8          	cmovbe r15,rax
 272:	48 8b 06             	mov    rax,QWORD PTR [rsi]
 275:	48 83 ec 30          	sub    rsp,0x30
 279:	48 89 55 80          	mov    QWORD PTR [rbp-0x80],rdx
 27d:	48 89 85 78 ff ff ff 	mov    QWORD PTR [rbp-0x88],rax
 284:	48 8b 43 20          	mov    rax,QWORD PTR [rbx+0x20]
 288:	48 89 45 88          	mov    QWORD PTR [rbp-0x78],rax
 28c:	c5 fe 6f 8d 70 ff ff 	vmovdqu ymm1,YMMWORD PTR [rbp-0x90]
 293:	ff 
 294:	8b 43 f0             	mov    eax,DWORD PTR [rbx-0x10]
 297:	89 45 90             	mov    DWORD PTR [rbp-0x70],eax
 29a:	c5 fe 7f 0c 24       	vmovdqu YMMWORD PTR [rsp],ymm1
 29f:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
 2a3:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
 2a8:	c5 f8 77             	vzeroupper
 2ab:	e8 00 00 00 00       	call   2b0 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x2b0>
 2b0:	8b bd 38 ff ff ff    	mov    edi,DWORD PTR [rbp-0xc8]
 2b6:	89 95 6c ff ff ff    	mov    DWORD PTR [rbp-0x94],edx
 2bc:	48 89 c6             	mov    rsi,rax
 2bf:	48 89 85 64 ff ff ff 	mov    QWORD PTR [rbp-0x9c],rax
 2c6:	89 c0                	mov    eax,eax
 2c8:	48 c1 ee 20          	shr    rsi,0x20
 2cc:	49 ff 04 24          	inc    QWORD PTR [r12]
 2d0:	83 e6 07             	and    esi,0x7
 2d3:	48 83 c4 30          	add    rsp,0x30
 2d7:	09 d7                	or     edi,edx
 2d9:	8b 53 f0             	mov    edx,DWORD PTR [rbx-0x10]
 2dc:	49 ff 44 f4 28       	inc    QWORD PTR [r12+rsi*8+0x28]
 2e1:	89 f9                	mov    ecx,edi
 2e3:	8b bd 2c ff ff ff    	mov    edi,DWORD PTR [rbp-0xd4]
 2e9:	48 69 d2 d3 4d 62 10 	imul   rdx,rdx,0x10624dd3
 2f0:	09 f9                	or     ecx,edi
 2f2:	48 c1 ea 24          	shr    rdx,0x24
 2f6:	48 01 c2             	add    rdx,rax
 2f9:	44 89 f8             	mov    eax,r15d
 2fc:	c1 e8 0a             	shr    eax,0xa
 2ff:	48 01 c2             	add    rdx,rax
 302:	8b 85 30 ff ff ff    	mov    eax,DWORD PTR [rbp-0xd0]
 308:	48 0f af d0          	imul   rdx,rax
 30c:	48 b8 4b 59 86 38 d6 	movabs rax,0x346dc5d63886594b
 313:	c5 6d 34 
 316:	48 f7 e2             	mul    rdx
 319:	0f b7 43 fa          	movzx  eax,WORD PTR [rbx-0x6]
 31d:	48 c1 ea 0b          	shr    rdx,0xb
 321:	83 e0 03             	and    eax,0x3
 324:	41 8b 44 85 68       	mov    eax,DWORD PTR [r13+rax*4+0x68]
 329:	48 0f af d0          	imul   rdx,rax
 32d:	48 b8 4b 59 86 38 d6 	movabs rax,0x346dc5d63886594b
 334:	c5 6d 34 
 337:	48 f7 e2             	mul    rdx
 33a:	48 c1 ea 0b          	shr    rdx,0xb
 33e:	49 01 54 24 20       	add    QWORD PTR [r12+0x20],rdx
 343:	f6 c1 08             	test   cl,0x8
 346:	74 05                	je     34d <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x34d>
 348:	49 ff 44 24 08       	inc    QWORD PTR [r12+0x8]
 34d:	f6 c1 02             	test   cl,0x2
 350:	74 05                	je     357 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x357>
 352:	49 ff 44 24 10       	inc    QWORD PTR [r12+0x10]
 357:	83 e1 04             	and    ecx,0x4
 35a:	74 05                	je     361 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x361>
 35c:	4d 01 7c 24 18       	add    QWORD PTR [r12+0x18],r15
 361:	48 8b 7d a0          	mov    rdi,QWORD PTR [rbp-0x60]
 365:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
 36c:	48 39 c7             	cmp    rdi,rax
 36f:	0f 84 fb fc ff ff    	je     70 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x70>
 375:	48 8b 45 b0          	mov    rax,QWORD PTR [rbp-0x50]
 379:	48 8d 70 01          	lea    rsi,[rax+0x1]
 37d:	e8 00 00 00 00       	call   382 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x382>
 382:	e9 e9 fc ff ff       	jmp    70 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x70>
 387:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
 38e:	00 00 
 390:	c5 f8 77             	vzeroupper
 393:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 39a:	00 00 00 00 
 39e:	66 90                	xchg   ax,ax
 3a0:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
 3a4:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
 3ab:	00 00 
 3ad:	0f 85 96 01 00 00    	jne    549 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x549>
 3b3:	48 8d 65 d0          	lea    rsp,[rbp-0x30]
 3b7:	4c 89 e0             	mov    rax,r12
 3ba:	5b                   	pop    rbx
 3bb:	41 5a                	pop    r10
 3bd:	41 5c                	pop    r12
 3bf:	41 5d                	pop    r13
 3c1:	41 5e                	pop    r14
 3c3:	41 5f                	pop    r15
 3c5:	5d                   	pop    rbp
 3c6:	c3                   	ret
 3c7:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
 3ce:	00 00 
 3d0:	49 8b 55 20          	mov    rdx,QWORD PTR [r13+0x20]
 3d4:	31 ff                	xor    edi,edi
 3d6:	48 c1 ea 11          	shr    rdx,0x11
 3da:	0f 84 5f fe ff ff    	je     23f <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x23f>
 3e0:	4d 8b 55 30          	mov    r10,QWORD PTR [r13+0x30]
 3e4:	49 3b 02             	cmp    rax,QWORD PTR [r10]
 3e7:	0f 84 fc fd ff ff    	je     1e9 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x1e9>
 3ed:	e9 4d fe ff ff       	jmp    23f <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x23f>
 3f2:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 3f9:	00 00 00 00 
 3fd:	0f 1f 00             	nop    DWORD PTR [rax]
 400:	49 83 fe 01          	cmp    r14,0x1
 404:	0f 84 d6 00 00 00    	je     4e0 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x4e0>
 40a:	48 89 c7             	mov    rdi,rax
 40d:	4c 89 f2             	mov    rdx,r14
 410:	4c 89 fe             	mov    rsi,r15
 413:	e8 00 00 00 00       	call   418 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x418>
 418:	e9 06 fd ff ff       	jmp    123 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x123>
 41d:	0f 1f 00             	nop    DWORD PTR [rax]
 420:	49 83 fe 1d          	cmp    r14,0x1d
 424:	77 6a                	ja     490 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x490>
 426:	bf 1f 00 00 00       	mov    edi,0x1f
 42b:	48 c7 85 20 ff ff ff 	mov    QWORD PTR [rbp-0xe0],0x1e
 432:	1e 00 00 00 
 436:	e8 00 00 00 00       	call   43b <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x43b>
 43b:	48 89 c7             	mov    rdi,rax
 43e:	4c 89 f2             	mov    rdx,r14
 441:	4c 89 fe             	mov    rsi,r15
 444:	e8 00 00 00 00       	call   449 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x449>
 449:	48 8b 7d a0          	mov    rdi,QWORD PTR [rbp-0x60]
 44d:	48 89 c1             	mov    rcx,rax
 450:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
 457:	48 39 c7             	cmp    rdi,rax
 45a:	74 1b                	je     477 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x477>
 45c:	48 8b 45 b0          	mov    rax,QWORD PTR [rbp-0x50]
 460:	48 89 8d 18 ff ff ff 	mov    QWORD PTR [rbp-0xe8],rcx
 467:	48 8d 70 01          	lea    rsi,[rax+0x1]
 46b:	e8 00 00 00 00       	call   470 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x470>
 470:	48 8b 8d 18 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xe8]
 477:	48 8b 85 20 ff ff ff 	mov    rax,QWORD PTR [rbp-0xe0]
 47e:	48 89 4d a0          	mov    QWORD PTR [rbp-0x60],rcx
 482:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 486:	e9 9f fc ff ff       	jmp    12a <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x12a>
 48b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 490:	4c 89 f7             	mov    rdi,r14
 493:	48 ff c7             	inc    rdi
 496:	0f 88 7d 00 00 00    	js     519 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x519>
 49c:	4c 89 b5 20 ff ff ff 	mov    QWORD PTR [rbp-0xe0],r14
 4a3:	eb 91                	jmp    436 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x436>
 4a5:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 4ac:	00 00 00 00 
 4b0:	c4 c2 38 f3 c8       	blsr   r8d,r8d
 4b5:	0f 85 10 fd ff ff    	jne    1cb <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x1cb>
 4bb:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 4c0:	c4 e2 69 08 d2       	vpsignb xmm2,xmm2,xmm2
 4c5:	c5 f9 d7 d2          	vpmovmskb edx,xmm2
 4c9:	85 d2                	test   edx,edx
 4cb:	74 60                	je     52d <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x52d>
 4cd:	31 ff                	xor    edi,edi
 4cf:	e9 6b fd ff ff       	jmp    23f <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x23f>
 4d4:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 4db:	00 00 00 00 
 4df:	90                   	nop
 4e0:	41 0f b6 07          	movzx  eax,BYTE PTR [r15]
 4e4:	88 45 b0             	mov    BYTE PTR [rbp-0x50],al
 4e7:	e9 37 fc ff ff       	jmp    123 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x123>
 4ec:	48 8d 45 b0          	lea    rax,[rbp-0x50]
 4f0:	48 89 de             	mov    rsi,rbx
 4f3:	48 c7 45 a8 00 00 00 	mov    QWORD PTR [rbp-0x58],0x0
 4fa:	00 
 4fb:	c6 45 b0 00          	mov    BYTE PTR [rbp-0x50],0x0
 4ff:	48 89 85 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],rax
 506:	48 89 45 a0          	mov    QWORD PTR [rbp-0x60],rax
 50a:	c7 85 38 ff ff ff 00 	mov    DWORD PTR [rbp-0xc8],0x0
 511:	00 00 00 
 514:	e9 2b fc ff ff       	jmp    144 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x144>
 519:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
 51d:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
 524:	00 00 
 526:	75 21                	jne    549 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x549>
 528:	e8 00 00 00 00       	call   52d <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x52d>
 52d:	48 83 85 20 ff ff ff 	add    QWORD PTR [rbp-0xe0],0x10
 534:	10 
 535:	48 8b 95 20 ff ff ff 	mov    rdx,QWORD PTR [rbp-0xe0]
 53c:	48 01 d7             	add    rdi,rdx
 53f:	c4 e2 b0 f5 ff       	bzhi   rdi,rdi,r9
 544:	e9 62 fc ff ff       	jmp    1ab <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x1ab>
 549:	e8 00 00 00 00       	call   54e <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x54e>
 54e:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
 552:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
 559:	00 00 
 55b:	75 ec                	jne    549 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x549>
 55d:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 564 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x564>
 564:	e8 00 00 00 00       	call   569 <hotpath::episode21::ExecuteFusedMonolithOwnedPipeline(std::span<hotpath::episode21::RawTelemetrySpan const, 18446744073709551615ul>, hotpath::episode21::TelemetryPolicyCatalog const&)+0x569>
 569:	f3 0f 1e fa          	endbr64
 56d:	48 89 c3             	mov    rbx,rax
 570:	e9 00 00 00 00       	jmp    575 <.LC8+0x562>

Disassembly of section .text.unlikely._ZN7hotpath9episode2121MakeValueSpanPipelineERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]>:
   0:	49 8b 06             	mov    rax,QWORD PTR [r14]
   3:	4c 89 f7             	mov    rdi,r14
   6:	c5 f8 77             	vzeroupper
   9:	ff 50 08             	call   QWORD PTR [rax+0x8]
   c:	4c 8b 73 08          	mov    r14,QWORD PTR [rbx+0x8]
  10:	4c 8b 2b             	mov    r13,QWORD PTR [rbx]
  13:	4d 39 ee             	cmp    r14,r13
  16:	74 15                	je     2d <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x2d>
  18:	49 8b 7d 00          	mov    rdi,QWORD PTR [r13+0x0]
  1c:	48 85 ff             	test   rdi,rdi
  1f:	74 06                	je     27 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x27>
  21:	48 8b 07             	mov    rax,QWORD PTR [rdi]
  24:	ff 50 08             	call   QWORD PTR [rax+0x8]
  27:	49 83 c5 08          	add    r13,0x8
  2b:	eb e6                	jmp    13 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x13>
  2d:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  30:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  34:	48 29 fe             	sub    rsi,rdi
  37:	48 85 ff             	test   rdi,rdi
  3a:	74 05                	je     41 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x41>
  3c:	e8 00 00 00 00       	call   41 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x41>
  41:	4c 89 e7             	mov    rdi,r12
  44:	e8 00 00 00 00       	call   49 <.LC8+0x36>

Disassembly of section .text._ZN7hotpath9episode2121MakeValueSpanPipelineERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
   9:	48 89 e5             	mov    rbp,rsp
   c:	41 57                	push   r15
   e:	41 56                	push   r14
  10:	41 55                	push   r13
  12:	41 54                	push   r12
  14:	53                   	push   rbx
  15:	48 89 fb             	mov    rbx,rdi
  18:	49 89 f5             	mov    r13,rsi
  1b:	48 83 ec 28          	sub    rsp,0x28
  1f:	62 f1 7f 08 7f 07    	vmovdqu8 XMMWORD PTR [rdi],xmm0
  25:	48 c7 47 10 00 00 00 	mov    QWORD PTR [rdi+0x10],0x0
  2c:	00 
  2d:	bf 20 00 00 00       	mov    edi,0x20
  32:	e8 00 00 00 00       	call   37 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x37>
  37:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  3a:	48 8b 73 08          	mov    rsi,QWORD PTR [rbx+0x8]
  3e:	49 89 c4             	mov    r12,rax
  41:	62 f2 fd 08 7c c0    	vpbroadcastq xmm0,rax
  47:	48 89 c1             	mov    rcx,rax
  4a:	48 89 fa             	mov    rdx,rdi
  4d:	48 39 fe             	cmp    rsi,rdi
  50:	74 14                	je     66 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x66>
  52:	48 8b 02             	mov    rax,QWORD PTR [rdx]
  55:	48 83 c2 08          	add    rdx,0x8
  59:	48 83 c1 08          	add    rcx,0x8
  5d:	48 89 41 f8          	mov    QWORD PTR [rcx-0x8],rax
  61:	48 39 d6             	cmp    rsi,rdx
  64:	75 ec                	jne    52 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x52>
  66:	48 85 ff             	test   rdi,rdi
  69:	74 16                	je     81 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x81>
  6b:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  6f:	c5 f9 7f 45 c0       	vmovdqa XMMWORD PTR [rbp-0x40],xmm0
  74:	48 29 fe             	sub    rsi,rdi
  77:	e8 00 00 00 00       	call   7c <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x7c>
  7c:	c5 f9 6f 45 c0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x40]
  81:	49 83 c4 20          	add    r12,0x20
  85:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
  89:	bf 10 00 00 00       	mov    edi,0x10
  8e:	4c 89 63 10          	mov    QWORD PTR [rbx+0x10],r12
  92:	e8 00 00 00 00       	call   97 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x97>
  97:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
  9b:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
  9f:	49 89 c6             	mov    r14,rax
  a2:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # a9 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xa9>
  a9:	49 89 06             	mov    QWORD PTR [r14],rax
  ac:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
  b0:	49 39 fc             	cmp    r12,rdi
  b3:	0f 84 c7 00 00 00    	je     180 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x180>
  b9:	4d 89 34 24          	mov    QWORD PTR [r12],r14
  bd:	49 83 c4 08          	add    r12,0x8
  c1:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
  c5:	bf 10 00 00 00       	mov    edi,0x10
  ca:	e8 00 00 00 00       	call   cf <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xcf>
  cf:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
  d3:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  d7:	49 89 c6             	mov    r14,rax
  da:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # e1 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xe1>
  e1:	49 89 06             	mov    QWORD PTR [r14],rax
  e4:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
  e8:	49 39 f4             	cmp    r12,rsi
  eb:	0f 84 4f 01 00 00    	je     240 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x240>
  f1:	4d 89 34 24          	mov    QWORD PTR [r12],r14
  f5:	49 83 c4 08          	add    r12,0x8
  f9:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
  fd:	bf 10 00 00 00       	mov    edi,0x10
 102:	e8 00 00 00 00       	call   107 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x107>
 107:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
 10b:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 10f:	49 89 c6             	mov    r14,rax
 112:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 119 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x119>
 119:	49 89 06             	mov    QWORD PTR [r14],rax
 11c:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
 120:	49 39 f4             	cmp    r12,rsi
 123:	0f 84 d7 01 00 00    	je     300 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x300>
 129:	4d 89 34 24          	mov    QWORD PTR [r12],r14
 12d:	49 83 c4 08          	add    r12,0x8
 131:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
 135:	bf 10 00 00 00       	mov    edi,0x10
 13a:	e8 00 00 00 00       	call   13f <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x13f>
 13f:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
 143:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 147:	49 89 c6             	mov    r14,rax
 14a:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 151 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x151>
 151:	49 89 06             	mov    QWORD PTR [r14],rax
 154:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
 158:	49 39 fc             	cmp    r12,rdi
 15b:	0f 84 5f 02 00 00    	je     3c0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3c0>
 161:	4d 89 34 24          	mov    QWORD PTR [r12],r14
 165:	49 83 c4 08          	add    r12,0x8
 169:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
 16d:	48 83 c4 28          	add    rsp,0x28
 171:	48 89 d8             	mov    rax,rbx
 174:	5b                   	pop    rbx
 175:	41 5c                	pop    r12
 177:	41 5d                	pop    r13
 179:	41 5e                	pop    r14
 17b:	41 5f                	pop    r15
 17d:	5d                   	pop    rbp
 17e:	c3                   	ret
 17f:	90                   	nop
 180:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 183:	4c 89 e0             	mov    rax,r12
 186:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 18d:	ff ff 0f 
 190:	4c 29 f8             	sub    rax,r15
 193:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 197:	48 c1 f8 03          	sar    rax,0x3
 19b:	48 39 d0             	cmp    rax,rdx
 19e:	0f 84 5e 05 00 00    	je     702 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x702>
 1a4:	4d 39 fc             	cmp    r12,r15
 1a7:	0f 84 d3 02 00 00    	je     480 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x480>
 1ad:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 1b1:	48 39 c2             	cmp    rdx,rax
 1b4:	0f 82 26 04 00 00    	jb     5e0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5e0>
 1ba:	48 85 d2             	test   rdx,rdx
 1bd:	0f 85 02 05 00 00    	jne    6c5 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6c5>
 1c3:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 1c7:	45 31 c0             	xor    r8d,r8d
 1ca:	4c 89 30             	mov    QWORD PTR [rax],r14
 1cd:	31 c0                	xor    eax,eax
 1cf:	4d 29 fc             	sub    r12,r15
 1d2:	4c 89 f9             	mov    rcx,r15
 1d5:	48 89 c2             	mov    rdx,rax
 1d8:	49 01 c4             	add    r12,rax
 1db:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 1e0:	48 8b 31             	mov    rsi,QWORD PTR [rcx]
 1e3:	48 83 c2 08          	add    rdx,0x8
 1e7:	48 83 c1 08          	add    rcx,0x8
 1eb:	48 89 72 f8          	mov    QWORD PTR [rdx-0x8],rsi
 1ef:	49 39 d4             	cmp    r12,rdx
 1f2:	75 ec                	jne    1e0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1e0>
 1f4:	49 83 c4 08          	add    r12,0x8
 1f8:	c4 e1 f9 6e c8       	vmovq  xmm1,rax
 1fd:	c4 c3 f1 22 c4 01    	vpinsrq xmm0,xmm1,r12,0x1
 203:	4d 85 ff             	test   r15,r15
 206:	74 20                	je     228 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x228>
 208:	4c 29 ff             	sub    rdi,r15
 20b:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 210:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 214:	48 89 fe             	mov    rsi,rdi
 217:	4c 89 ff             	mov    rdi,r15
 21a:	e8 00 00 00 00       	call   21f <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x21f>
 21f:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 224:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 228:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 22c:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 230:	e9 90 fe ff ff       	jmp    c5 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xc5>
 235:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 23c:	00 00 00 00 
 240:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 243:	4c 89 e0             	mov    rax,r12
 246:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 24d:	ff ff 0f 
 250:	4c 29 f8             	sub    rax,r15
 253:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 257:	48 c1 f8 03          	sar    rax,0x3
 25b:	48 39 d0             	cmp    rax,rdx
 25e:	0f 84 86 04 00 00    	je     6ea <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6ea>
 264:	4d 39 fc             	cmp    r12,r15
 267:	0f 84 63 02 00 00    	je     4d0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4d0>
 26d:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 271:	48 39 c2             	cmp    rdx,rax
 274:	0f 82 86 03 00 00    	jb     600 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x600>
 27a:	48 85 d2             	test   rdx,rdx
 27d:	0f 85 d3 03 00 00    	jne    656 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x656>
 283:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 287:	31 ff                	xor    edi,edi
 289:	45 31 c0             	xor    r8d,r8d
 28c:	4c 89 30             	mov    QWORD PTR [rax],r14
 28f:	31 c0                	xor    eax,eax
 291:	4c 89 fa             	mov    rdx,r15
 294:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 29b:	00 00 00 00 
 29f:	90                   	nop
 2a0:	48 8b 0a             	mov    rcx,QWORD PTR [rdx]
 2a3:	48 83 c2 08          	add    rdx,0x8
 2a7:	48 83 c0 08          	add    rax,0x8
 2ab:	48 89 48 f8          	mov    QWORD PTR [rax-0x8],rcx
 2af:	49 39 d4             	cmp    r12,rdx
 2b2:	75 ec                	jne    2a0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2a0>
 2b4:	4d 29 fc             	sub    r12,r15
 2b7:	4a 8d 44 27 08       	lea    rax,[rdi+r12*1+0x8]
 2bc:	c4 e1 f9 6e d7       	vmovq  xmm2,rdi
 2c1:	c4 e3 e9 22 c0 01    	vpinsrq xmm0,xmm2,rax,0x1
 2c7:	4d 85 ff             	test   r15,r15
 2ca:	74 1d                	je     2e9 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2e9>
 2cc:	4c 29 fe             	sub    rsi,r15
 2cf:	4c 89 ff             	mov    rdi,r15
 2d2:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 2d7:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 2db:	e8 00 00 00 00       	call   2e0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2e0>
 2e0:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 2e5:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 2e9:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 2ed:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 2f1:	e9 07 fe ff ff       	jmp    fd <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xfd>
 2f6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 2fd:	00 00 00 
 300:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 303:	4c 89 e0             	mov    rax,r12
 306:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 30d:	ff ff 0f 
 310:	4c 29 f8             	sub    rax,r15
 313:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 317:	48 c1 f8 03          	sar    rax,0x3
 31b:	48 39 d0             	cmp    rax,rdx
 31e:	0f 84 d2 03 00 00    	je     6f6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6f6>
 324:	4d 39 fc             	cmp    r12,r15
 327:	0f 84 03 02 00 00    	je     530 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x530>
 32d:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 331:	48 39 c2             	cmp    rdx,rax
 334:	0f 82 e6 02 00 00    	jb     620 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x620>
 33a:	48 85 d2             	test   rdx,rdx
 33d:	0f 85 38 03 00 00    	jne    67b <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x67b>
 343:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 347:	31 ff                	xor    edi,edi
 349:	45 31 c0             	xor    r8d,r8d
 34c:	4c 89 30             	mov    QWORD PTR [rax],r14
 34f:	31 c0                	xor    eax,eax
 351:	4c 89 fa             	mov    rdx,r15
 354:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 35b:	00 00 00 00 
 35f:	90                   	nop
 360:	48 8b 0a             	mov    rcx,QWORD PTR [rdx]
 363:	48 83 c2 08          	add    rdx,0x8
 367:	48 83 c0 08          	add    rax,0x8
 36b:	48 89 48 f8          	mov    QWORD PTR [rax-0x8],rcx
 36f:	49 39 d4             	cmp    r12,rdx
 372:	75 ec                	jne    360 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x360>
 374:	4d 29 fc             	sub    r12,r15
 377:	4a 8d 44 27 08       	lea    rax,[rdi+r12*1+0x8]
 37c:	c4 e1 f9 6e df       	vmovq  xmm3,rdi
 381:	c4 e3 e1 22 c0 01    	vpinsrq xmm0,xmm3,rax,0x1
 387:	4d 85 ff             	test   r15,r15
 38a:	74 1d                	je     3a9 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3a9>
 38c:	4c 29 fe             	sub    rsi,r15
 38f:	4c 89 ff             	mov    rdi,r15
 392:	c5 f9 7f 45 c0       	vmovdqa XMMWORD PTR [rbp-0x40],xmm0
 397:	4c 89 45 b0          	mov    QWORD PTR [rbp-0x50],r8
 39b:	e8 00 00 00 00       	call   3a0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3a0>
 3a0:	c5 f9 6f 45 c0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x40]
 3a5:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 3a9:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 3ad:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 3b1:	e9 7f fd ff ff       	jmp    135 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x135>
 3b6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 3bd:	00 00 00 
 3c0:	4c 8b 2b             	mov    r13,QWORD PTR [rbx]
 3c3:	4d 89 e7             	mov    r15,r12
 3c6:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 3cd:	ff ff 0f 
 3d0:	4d 29 ef             	sub    r15,r13
 3d3:	4c 89 f8             	mov    rax,r15
 3d6:	48 c1 f8 03          	sar    rax,0x3
 3da:	48 39 d0             	cmp    rax,rdx
 3dd:	0f 84 2b 03 00 00    	je     70e <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x70e>
 3e3:	4d 39 ec             	cmp    r12,r13
 3e6:	0f 84 a4 01 00 00    	je     590 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x590>
 3ec:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 3f0:	48 39 c2             	cmp    rdx,rax
 3f3:	0f 82 47 02 00 00    	jb     640 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x640>
 3f9:	48 85 d2             	test   rdx,rdx
 3fc:	0f 85 9e 02 00 00    	jne    6a0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6a0>
 402:	31 c0                	xor    eax,eax
 404:	45 31 c0             	xor    r8d,r8d
 407:	4d 89 37             	mov    QWORD PTR [r15],r14
 40a:	4d 29 ec             	sub    r12,r13
 40d:	4c 89 e9             	mov    rcx,r13
 410:	48 89 c2             	mov    rdx,rax
 413:	49 01 c4             	add    r12,rax
 416:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 41d:	00 00 00 
 420:	48 8b 31             	mov    rsi,QWORD PTR [rcx]
 423:	48 83 c2 08          	add    rdx,0x8
 427:	48 83 c1 08          	add    rcx,0x8
 42b:	48 89 72 f8          	mov    QWORD PTR [rdx-0x8],rsi
 42f:	4c 39 e2             	cmp    rdx,r12
 432:	75 ec                	jne    420 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x420>
 434:	48 83 c2 08          	add    rdx,0x8
 438:	c4 e1 f9 6e e0       	vmovq  xmm4,rax
 43d:	c4 e3 d9 22 c2 01    	vpinsrq xmm0,xmm4,rdx,0x1
 443:	4d 85 ed             	test   r13,r13
 446:	74 20                	je     468 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x468>
 448:	4c 29 ef             	sub    rdi,r13
 44b:	c5 f9 7f 45 c0       	vmovdqa XMMWORD PTR [rbp-0x40],xmm0
 450:	4c 89 45 b0          	mov    QWORD PTR [rbp-0x50],r8
 454:	48 89 fe             	mov    rsi,rdi
 457:	4c 89 ef             	mov    rdi,r13
 45a:	e8 00 00 00 00       	call   45f <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x45f>
 45f:	c5 f9 6f 45 c0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x40]
 464:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 468:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 46c:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 470:	e9 f8 fc ff ff       	jmp    16d <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x16d>
 475:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 47c:	00 00 00 00 
 480:	48 83 c0 01          	add    rax,0x1
 484:	0f 82 56 01 00 00    	jb     5e0 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5e0>
 48a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 491:	ff ff 0f 
 494:	48 39 d0             	cmp    rax,rdx
 497:	48 0f 47 c2          	cmova  rax,rdx
 49b:	48 c1 e0 03          	shl    rax,0x3
 49f:	48 89 c7             	mov    rdi,rax
 4a2:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 4a6:	e8 00 00 00 00       	call   4ab <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4ab>
 4ab:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 4af:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
 4b3:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 4b7:	49 01 c0             	add    r8,rax
 4ba:	4c 89 34 30          	mov    QWORD PTR [rax+rsi*1],r14
 4be:	4d 39 fc             	cmp    r12,r15
 4c1:	0f 85 08 fd ff ff    	jne    1cf <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1cf>
 4c7:	4c 8d 60 08          	lea    r12,[rax+0x8]
 4cb:	e9 28 fd ff ff       	jmp    1f8 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1f8>
 4d0:	48 83 c0 01          	add    rax,0x1
 4d4:	0f 82 26 01 00 00    	jb     600 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x600>
 4da:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 4e1:	ff ff 0f 
 4e4:	48 39 d0             	cmp    rax,rdx
 4e7:	48 0f 47 c2          	cmova  rax,rdx
 4eb:	48 c1 e0 03          	shl    rax,0x3
 4ef:	48 89 c7             	mov    rdi,rax
 4f2:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 4f6:	e8 00 00 00 00       	call   4fb <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4fb>
 4fb:	48 8b 7d c0          	mov    rdi,QWORD PTR [rbp-0x40]
 4ff:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 503:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 507:	4c 89 34 38          	mov    QWORD PTR [rax+rdi*1],r14
 50b:	49 01 c0             	add    r8,rax
 50e:	48 89 c7             	mov    rdi,rax
 511:	4d 39 fc             	cmp    r12,r15
 514:	0f 85 77 fd ff ff    	jne    291 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x291>
 51a:	48 8d 40 08          	lea    rax,[rax+0x8]
 51e:	e9 99 fd ff ff       	jmp    2bc <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2bc>
 523:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 52a:	00 00 00 00 
 52e:	66 90                	xchg   ax,ax
 530:	48 83 c0 01          	add    rax,0x1
 534:	0f 82 e6 00 00 00    	jb     620 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x620>
 53a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 541:	ff ff 0f 
 544:	48 39 d0             	cmp    rax,rdx
 547:	48 0f 47 c2          	cmova  rax,rdx
 54b:	48 c1 e0 03          	shl    rax,0x3
 54f:	48 89 c7             	mov    rdi,rax
 552:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 556:	e8 00 00 00 00       	call   55b <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x55b>
 55b:	48 8b 7d c0          	mov    rdi,QWORD PTR [rbp-0x40]
 55f:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 563:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 567:	4c 89 34 38          	mov    QWORD PTR [rax+rdi*1],r14
 56b:	49 01 c0             	add    r8,rax
 56e:	48 89 c7             	mov    rdi,rax
 571:	4d 39 fc             	cmp    r12,r15
 574:	0f 85 d7 fd ff ff    	jne    351 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x351>
 57a:	48 8d 40 08          	lea    rax,[rax+0x8]
 57e:	e9 f9 fd ff ff       	jmp    37c <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x37c>
 583:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 58a:	00 00 00 00 
 58e:	66 90                	xchg   ax,ax
 590:	48 83 c0 01          	add    rax,0x1
 594:	0f 82 a6 00 00 00    	jb     640 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x640>
 59a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 5a1:	ff ff 0f 
 5a4:	48 39 d0             	cmp    rax,rdx
 5a7:	48 0f 47 c2          	cmova  rax,rdx
 5ab:	48 c1 e0 03          	shl    rax,0x3
 5af:	48 89 c7             	mov    rdi,rax
 5b2:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 5b6:	e8 00 00 00 00       	call   5bb <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5bb>
 5bb:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 5bf:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 5c3:	48 8d 50 08          	lea    rdx,[rax+0x8]
 5c7:	4e 89 34 38          	mov    QWORD PTR [rax+r15*1],r14
 5cb:	49 01 c0             	add    r8,rax
 5ce:	4d 39 ec             	cmp    r12,r13
 5d1:	0f 85 33 fe ff ff    	jne    40a <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x40a>
 5d7:	e9 5c fe ff ff       	jmp    438 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x438>
 5dc:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 5e0:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 5e7:	ff ff 7f 
 5ea:	48 89 c7             	mov    rdi,rax
 5ed:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 5f1:	e9 b0 fe ff ff       	jmp    4a6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4a6>
 5f6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 5fd:	00 00 00 
 600:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 607:	ff ff 7f 
 60a:	48 89 c7             	mov    rdi,rax
 60d:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 611:	e9 e0 fe ff ff       	jmp    4f6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4f6>
 616:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 61d:	00 00 00 
 620:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 627:	ff ff 7f 
 62a:	48 89 c7             	mov    rdi,rax
 62d:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 631:	e9 20 ff ff ff       	jmp    556 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x556>
 636:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 63d:	00 00 00 
 640:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 647:	ff ff 7f 
 64a:	48 89 c7             	mov    rdi,rax
 64d:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 651:	e9 60 ff ff ff       	jmp    5b6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5b6>
 656:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 65d:	ff ff 0f 
 660:	48 39 c2             	cmp    rdx,rax
 663:	48 0f 47 d0          	cmova  rdx,rax
 667:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 66e:	00 
 66f:	48 89 c7             	mov    rdi,rax
 672:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 676:	e9 7b fe ff ff       	jmp    4f6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4f6>
 67b:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 682:	ff ff 0f 
 685:	48 39 c2             	cmp    rdx,rax
 688:	48 0f 47 d0          	cmova  rdx,rax
 68c:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 693:	00 
 694:	48 89 c7             	mov    rdi,rax
 697:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 69b:	e9 b6 fe ff ff       	jmp    556 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x556>
 6a0:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 6a7:	ff ff 0f 
 6aa:	48 39 c2             	cmp    rdx,rax
 6ad:	48 0f 47 d0          	cmova  rdx,rax
 6b1:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 6b8:	00 
 6b9:	48 89 c7             	mov    rdi,rax
 6bc:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 6c0:	e9 f1 fe ff ff       	jmp    5b6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5b6>
 6c5:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 6cc:	ff ff 0f 
 6cf:	48 39 c2             	cmp    rdx,rax
 6d2:	48 0f 47 d0          	cmova  rdx,rax
 6d6:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 6dd:	00 
 6de:	48 89 c7             	mov    rdi,rax
 6e1:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 6e5:	e9 bc fd ff ff       	jmp    4a6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4a6>
 6ea:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6f1 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6f1>
 6f1:	e8 00 00 00 00       	call   6f6 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6f6>
 6f6:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6fd <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6fd>
 6fd:	e8 00 00 00 00       	call   702 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x702>
 702:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 709 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x709>
 709:	e8 00 00 00 00       	call   70e <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x70e>
 70e:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 715 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x715>
 715:	e8 00 00 00 00       	call   71a <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x71a>
 71a:	f3 0f 1e fa          	endbr64
 71e:	49 89 c4             	mov    r12,rax
 721:	e9 00 00 00 00       	jmp    726 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x726>
 726:	f3 0f 1e fa          	endbr64
 72a:	49 89 c4             	mov    r12,rax
 72d:	e9 00 00 00 00       	jmp    732 <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x732>
 732:	f3 0f 1e fa          	endbr64
 736:	49 89 c4             	mov    r12,rax
 739:	e9 00 00 00 00       	jmp    73e <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x73e>
 73e:	f3 0f 1e fa          	endbr64
 742:	49 89 c4             	mov    r12,rax
 745:	e9 00 00 00 00       	jmp    74a <hotpath::episode21::MakeValueSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x74a>
 74a:	f3 0f 1e fa          	endbr64
 74e:	49 89 c4             	mov    r12,rax
 751:	c5 f8 77             	vzeroupper
 754:	e9 00 00 00 00       	jmp    759 <.LC8+0x746>

Disassembly of section .text.unlikely._ZN7hotpath9episode2120MakeViewSpanPipelineERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]>:
   0:	49 8b 06             	mov    rax,QWORD PTR [r14]
   3:	4c 89 f7             	mov    rdi,r14
   6:	c5 f8 77             	vzeroupper
   9:	ff 50 08             	call   QWORD PTR [rax+0x8]
   c:	4c 8b 73 08          	mov    r14,QWORD PTR [rbx+0x8]
  10:	4c 8b 2b             	mov    r13,QWORD PTR [rbx]
  13:	4d 39 ee             	cmp    r14,r13
  16:	74 15                	je     2d <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x2d>
  18:	49 8b 7d 00          	mov    rdi,QWORD PTR [r13+0x0]
  1c:	48 85 ff             	test   rdi,rdi
  1f:	74 06                	je     27 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x27>
  21:	48 8b 07             	mov    rax,QWORD PTR [rdi]
  24:	ff 50 08             	call   QWORD PTR [rax+0x8]
  27:	49 83 c5 08          	add    r13,0x8
  2b:	eb e6                	jmp    13 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x13>
  2d:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  30:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  34:	48 29 fe             	sub    rsi,rdi
  37:	48 85 ff             	test   rdi,rdi
  3a:	74 05                	je     41 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x41>
  3c:	e8 00 00 00 00       	call   41 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x41>
  41:	4c 89 e7             	mov    rdi,r12
  44:	e8 00 00 00 00       	call   49 <.LC8+0x36>

Disassembly of section .text._ZN7hotpath9episode2120MakeViewSpanPipelineERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
   9:	48 89 e5             	mov    rbp,rsp
   c:	41 57                	push   r15
   e:	41 56                	push   r14
  10:	41 55                	push   r13
  12:	41 54                	push   r12
  14:	53                   	push   rbx
  15:	48 89 fb             	mov    rbx,rdi
  18:	49 89 f5             	mov    r13,rsi
  1b:	48 83 ec 28          	sub    rsp,0x28
  1f:	62 f1 7f 08 7f 07    	vmovdqu8 XMMWORD PTR [rdi],xmm0
  25:	48 c7 47 10 00 00 00 	mov    QWORD PTR [rdi+0x10],0x0
  2c:	00 
  2d:	bf 20 00 00 00       	mov    edi,0x20
  32:	e8 00 00 00 00       	call   37 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x37>
  37:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  3a:	48 8b 73 08          	mov    rsi,QWORD PTR [rbx+0x8]
  3e:	49 89 c4             	mov    r12,rax
  41:	62 f2 fd 08 7c c0    	vpbroadcastq xmm0,rax
  47:	48 89 c1             	mov    rcx,rax
  4a:	48 89 fa             	mov    rdx,rdi
  4d:	48 39 fe             	cmp    rsi,rdi
  50:	74 14                	je     66 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x66>
  52:	48 8b 02             	mov    rax,QWORD PTR [rdx]
  55:	48 83 c2 08          	add    rdx,0x8
  59:	48 83 c1 08          	add    rcx,0x8
  5d:	48 89 41 f8          	mov    QWORD PTR [rcx-0x8],rax
  61:	48 39 d6             	cmp    rsi,rdx
  64:	75 ec                	jne    52 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x52>
  66:	48 85 ff             	test   rdi,rdi
  69:	74 16                	je     81 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x81>
  6b:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  6f:	c5 f9 7f 45 c0       	vmovdqa XMMWORD PTR [rbp-0x40],xmm0
  74:	48 29 fe             	sub    rsi,rdi
  77:	e8 00 00 00 00       	call   7c <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x7c>
  7c:	c5 f9 6f 45 c0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x40]
  81:	49 83 c4 20          	add    r12,0x20
  85:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
  89:	bf 10 00 00 00       	mov    edi,0x10
  8e:	4c 89 63 10          	mov    QWORD PTR [rbx+0x10],r12
  92:	e8 00 00 00 00       	call   97 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x97>
  97:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
  9b:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
  9f:	49 89 c6             	mov    r14,rax
  a2:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # a9 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xa9>
  a9:	49 89 06             	mov    QWORD PTR [r14],rax
  ac:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
  b0:	49 39 fc             	cmp    r12,rdi
  b3:	0f 84 c7 00 00 00    	je     180 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x180>
  b9:	4d 89 34 24          	mov    QWORD PTR [r12],r14
  bd:	49 83 c4 08          	add    r12,0x8
  c1:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
  c5:	bf 10 00 00 00       	mov    edi,0x10
  ca:	e8 00 00 00 00       	call   cf <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xcf>
  cf:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
  d3:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  d7:	49 89 c6             	mov    r14,rax
  da:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # e1 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xe1>
  e1:	49 89 06             	mov    QWORD PTR [r14],rax
  e4:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
  e8:	49 39 f4             	cmp    r12,rsi
  eb:	0f 84 4f 01 00 00    	je     240 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x240>
  f1:	4d 89 34 24          	mov    QWORD PTR [r12],r14
  f5:	49 83 c4 08          	add    r12,0x8
  f9:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
  fd:	bf 10 00 00 00       	mov    edi,0x10
 102:	e8 00 00 00 00       	call   107 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x107>
 107:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
 10b:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 10f:	49 89 c6             	mov    r14,rax
 112:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 119 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x119>
 119:	49 89 06             	mov    QWORD PTR [r14],rax
 11c:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
 120:	49 39 f4             	cmp    r12,rsi
 123:	0f 84 d7 01 00 00    	je     300 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x300>
 129:	4d 89 34 24          	mov    QWORD PTR [r12],r14
 12d:	49 83 c4 08          	add    r12,0x8
 131:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
 135:	bf 10 00 00 00       	mov    edi,0x10
 13a:	e8 00 00 00 00       	call   13f <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x13f>
 13f:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
 143:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 147:	49 89 c6             	mov    r14,rax
 14a:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 151 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x151>
 151:	49 89 06             	mov    QWORD PTR [r14],rax
 154:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
 158:	49 39 fc             	cmp    r12,rdi
 15b:	0f 84 5f 02 00 00    	je     3c0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3c0>
 161:	4d 89 34 24          	mov    QWORD PTR [r12],r14
 165:	49 83 c4 08          	add    r12,0x8
 169:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
 16d:	48 83 c4 28          	add    rsp,0x28
 171:	48 89 d8             	mov    rax,rbx
 174:	5b                   	pop    rbx
 175:	41 5c                	pop    r12
 177:	41 5d                	pop    r13
 179:	41 5e                	pop    r14
 17b:	41 5f                	pop    r15
 17d:	5d                   	pop    rbp
 17e:	c3                   	ret
 17f:	90                   	nop
 180:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 183:	4c 89 e0             	mov    rax,r12
 186:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 18d:	ff ff 0f 
 190:	4c 29 f8             	sub    rax,r15
 193:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 197:	48 c1 f8 03          	sar    rax,0x3
 19b:	48 39 d0             	cmp    rax,rdx
 19e:	0f 84 5e 05 00 00    	je     702 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x702>
 1a4:	4d 39 fc             	cmp    r12,r15
 1a7:	0f 84 d3 02 00 00    	je     480 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x480>
 1ad:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 1b1:	48 39 c2             	cmp    rdx,rax
 1b4:	0f 82 26 04 00 00    	jb     5e0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5e0>
 1ba:	48 85 d2             	test   rdx,rdx
 1bd:	0f 85 02 05 00 00    	jne    6c5 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6c5>
 1c3:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 1c7:	45 31 c0             	xor    r8d,r8d
 1ca:	4c 89 30             	mov    QWORD PTR [rax],r14
 1cd:	31 c0                	xor    eax,eax
 1cf:	4d 29 fc             	sub    r12,r15
 1d2:	4c 89 f9             	mov    rcx,r15
 1d5:	48 89 c2             	mov    rdx,rax
 1d8:	49 01 c4             	add    r12,rax
 1db:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 1e0:	48 8b 31             	mov    rsi,QWORD PTR [rcx]
 1e3:	48 83 c2 08          	add    rdx,0x8
 1e7:	48 83 c1 08          	add    rcx,0x8
 1eb:	48 89 72 f8          	mov    QWORD PTR [rdx-0x8],rsi
 1ef:	49 39 d4             	cmp    r12,rdx
 1f2:	75 ec                	jne    1e0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1e0>
 1f4:	49 83 c4 08          	add    r12,0x8
 1f8:	c4 e1 f9 6e c8       	vmovq  xmm1,rax
 1fd:	c4 c3 f1 22 c4 01    	vpinsrq xmm0,xmm1,r12,0x1
 203:	4d 85 ff             	test   r15,r15
 206:	74 20                	je     228 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x228>
 208:	4c 29 ff             	sub    rdi,r15
 20b:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 210:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 214:	48 89 fe             	mov    rsi,rdi
 217:	4c 89 ff             	mov    rdi,r15
 21a:	e8 00 00 00 00       	call   21f <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x21f>
 21f:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 224:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 228:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 22c:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 230:	e9 90 fe ff ff       	jmp    c5 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xc5>
 235:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 23c:	00 00 00 00 
 240:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 243:	4c 89 e0             	mov    rax,r12
 246:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 24d:	ff ff 0f 
 250:	4c 29 f8             	sub    rax,r15
 253:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 257:	48 c1 f8 03          	sar    rax,0x3
 25b:	48 39 d0             	cmp    rax,rdx
 25e:	0f 84 86 04 00 00    	je     6ea <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6ea>
 264:	4d 39 fc             	cmp    r12,r15
 267:	0f 84 63 02 00 00    	je     4d0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4d0>
 26d:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 271:	48 39 c2             	cmp    rdx,rax
 274:	0f 82 86 03 00 00    	jb     600 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x600>
 27a:	48 85 d2             	test   rdx,rdx
 27d:	0f 85 d3 03 00 00    	jne    656 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x656>
 283:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 287:	31 ff                	xor    edi,edi
 289:	45 31 c0             	xor    r8d,r8d
 28c:	4c 89 30             	mov    QWORD PTR [rax],r14
 28f:	31 c0                	xor    eax,eax
 291:	4c 89 fa             	mov    rdx,r15
 294:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 29b:	00 00 00 00 
 29f:	90                   	nop
 2a0:	48 8b 0a             	mov    rcx,QWORD PTR [rdx]
 2a3:	48 83 c2 08          	add    rdx,0x8
 2a7:	48 83 c0 08          	add    rax,0x8
 2ab:	48 89 48 f8          	mov    QWORD PTR [rax-0x8],rcx
 2af:	49 39 d4             	cmp    r12,rdx
 2b2:	75 ec                	jne    2a0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2a0>
 2b4:	4d 29 fc             	sub    r12,r15
 2b7:	4a 8d 44 27 08       	lea    rax,[rdi+r12*1+0x8]
 2bc:	c4 e1 f9 6e d7       	vmovq  xmm2,rdi
 2c1:	c4 e3 e9 22 c0 01    	vpinsrq xmm0,xmm2,rax,0x1
 2c7:	4d 85 ff             	test   r15,r15
 2ca:	74 1d                	je     2e9 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2e9>
 2cc:	4c 29 fe             	sub    rsi,r15
 2cf:	4c 89 ff             	mov    rdi,r15
 2d2:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 2d7:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 2db:	e8 00 00 00 00       	call   2e0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2e0>
 2e0:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 2e5:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 2e9:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 2ed:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 2f1:	e9 07 fe ff ff       	jmp    fd <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xfd>
 2f6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 2fd:	00 00 00 
 300:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 303:	4c 89 e0             	mov    rax,r12
 306:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 30d:	ff ff 0f 
 310:	4c 29 f8             	sub    rax,r15
 313:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 317:	48 c1 f8 03          	sar    rax,0x3
 31b:	48 39 d0             	cmp    rax,rdx
 31e:	0f 84 d2 03 00 00    	je     6f6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6f6>
 324:	4d 39 fc             	cmp    r12,r15
 327:	0f 84 03 02 00 00    	je     530 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x530>
 32d:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 331:	48 39 c2             	cmp    rdx,rax
 334:	0f 82 e6 02 00 00    	jb     620 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x620>
 33a:	48 85 d2             	test   rdx,rdx
 33d:	0f 85 38 03 00 00    	jne    67b <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x67b>
 343:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 347:	31 ff                	xor    edi,edi
 349:	45 31 c0             	xor    r8d,r8d
 34c:	4c 89 30             	mov    QWORD PTR [rax],r14
 34f:	31 c0                	xor    eax,eax
 351:	4c 89 fa             	mov    rdx,r15
 354:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 35b:	00 00 00 00 
 35f:	90                   	nop
 360:	48 8b 0a             	mov    rcx,QWORD PTR [rdx]
 363:	48 83 c2 08          	add    rdx,0x8
 367:	48 83 c0 08          	add    rax,0x8
 36b:	48 89 48 f8          	mov    QWORD PTR [rax-0x8],rcx
 36f:	49 39 d4             	cmp    r12,rdx
 372:	75 ec                	jne    360 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x360>
 374:	4d 29 fc             	sub    r12,r15
 377:	4a 8d 44 27 08       	lea    rax,[rdi+r12*1+0x8]
 37c:	c4 e1 f9 6e df       	vmovq  xmm3,rdi
 381:	c4 e3 e1 22 c0 01    	vpinsrq xmm0,xmm3,rax,0x1
 387:	4d 85 ff             	test   r15,r15
 38a:	74 1d                	je     3a9 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3a9>
 38c:	4c 29 fe             	sub    rsi,r15
 38f:	4c 89 ff             	mov    rdi,r15
 392:	c5 f9 7f 45 c0       	vmovdqa XMMWORD PTR [rbp-0x40],xmm0
 397:	4c 89 45 b0          	mov    QWORD PTR [rbp-0x50],r8
 39b:	e8 00 00 00 00       	call   3a0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3a0>
 3a0:	c5 f9 6f 45 c0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x40]
 3a5:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 3a9:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 3ad:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 3b1:	e9 7f fd ff ff       	jmp    135 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x135>
 3b6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 3bd:	00 00 00 
 3c0:	4c 8b 2b             	mov    r13,QWORD PTR [rbx]
 3c3:	4d 89 e7             	mov    r15,r12
 3c6:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 3cd:	ff ff 0f 
 3d0:	4d 29 ef             	sub    r15,r13
 3d3:	4c 89 f8             	mov    rax,r15
 3d6:	48 c1 f8 03          	sar    rax,0x3
 3da:	48 39 d0             	cmp    rax,rdx
 3dd:	0f 84 2b 03 00 00    	je     70e <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x70e>
 3e3:	4d 39 ec             	cmp    r12,r13
 3e6:	0f 84 a4 01 00 00    	je     590 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x590>
 3ec:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 3f0:	48 39 c2             	cmp    rdx,rax
 3f3:	0f 82 47 02 00 00    	jb     640 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x640>
 3f9:	48 85 d2             	test   rdx,rdx
 3fc:	0f 85 9e 02 00 00    	jne    6a0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6a0>
 402:	31 c0                	xor    eax,eax
 404:	45 31 c0             	xor    r8d,r8d
 407:	4d 89 37             	mov    QWORD PTR [r15],r14
 40a:	4d 29 ec             	sub    r12,r13
 40d:	4c 89 e9             	mov    rcx,r13
 410:	48 89 c2             	mov    rdx,rax
 413:	49 01 c4             	add    r12,rax
 416:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 41d:	00 00 00 
 420:	48 8b 31             	mov    rsi,QWORD PTR [rcx]
 423:	48 83 c2 08          	add    rdx,0x8
 427:	48 83 c1 08          	add    rcx,0x8
 42b:	48 89 72 f8          	mov    QWORD PTR [rdx-0x8],rsi
 42f:	4c 39 e2             	cmp    rdx,r12
 432:	75 ec                	jne    420 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x420>
 434:	48 83 c2 08          	add    rdx,0x8
 438:	c4 e1 f9 6e e0       	vmovq  xmm4,rax
 43d:	c4 e3 d9 22 c2 01    	vpinsrq xmm0,xmm4,rdx,0x1
 443:	4d 85 ed             	test   r13,r13
 446:	74 20                	je     468 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x468>
 448:	4c 29 ef             	sub    rdi,r13
 44b:	c5 f9 7f 45 c0       	vmovdqa XMMWORD PTR [rbp-0x40],xmm0
 450:	4c 89 45 b0          	mov    QWORD PTR [rbp-0x50],r8
 454:	48 89 fe             	mov    rsi,rdi
 457:	4c 89 ef             	mov    rdi,r13
 45a:	e8 00 00 00 00       	call   45f <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x45f>
 45f:	c5 f9 6f 45 c0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x40]
 464:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 468:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 46c:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 470:	e9 f8 fc ff ff       	jmp    16d <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x16d>
 475:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 47c:	00 00 00 00 
 480:	48 83 c0 01          	add    rax,0x1
 484:	0f 82 56 01 00 00    	jb     5e0 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5e0>
 48a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 491:	ff ff 0f 
 494:	48 39 d0             	cmp    rax,rdx
 497:	48 0f 47 c2          	cmova  rax,rdx
 49b:	48 c1 e0 03          	shl    rax,0x3
 49f:	48 89 c7             	mov    rdi,rax
 4a2:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 4a6:	e8 00 00 00 00       	call   4ab <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4ab>
 4ab:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 4af:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
 4b3:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 4b7:	49 01 c0             	add    r8,rax
 4ba:	4c 89 34 30          	mov    QWORD PTR [rax+rsi*1],r14
 4be:	4d 39 fc             	cmp    r12,r15
 4c1:	0f 85 08 fd ff ff    	jne    1cf <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1cf>
 4c7:	4c 8d 60 08          	lea    r12,[rax+0x8]
 4cb:	e9 28 fd ff ff       	jmp    1f8 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1f8>
 4d0:	48 83 c0 01          	add    rax,0x1
 4d4:	0f 82 26 01 00 00    	jb     600 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x600>
 4da:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 4e1:	ff ff 0f 
 4e4:	48 39 d0             	cmp    rax,rdx
 4e7:	48 0f 47 c2          	cmova  rax,rdx
 4eb:	48 c1 e0 03          	shl    rax,0x3
 4ef:	48 89 c7             	mov    rdi,rax
 4f2:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 4f6:	e8 00 00 00 00       	call   4fb <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4fb>
 4fb:	48 8b 7d c0          	mov    rdi,QWORD PTR [rbp-0x40]
 4ff:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 503:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 507:	4c 89 34 38          	mov    QWORD PTR [rax+rdi*1],r14
 50b:	49 01 c0             	add    r8,rax
 50e:	48 89 c7             	mov    rdi,rax
 511:	4d 39 fc             	cmp    r12,r15
 514:	0f 85 77 fd ff ff    	jne    291 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x291>
 51a:	48 8d 40 08          	lea    rax,[rax+0x8]
 51e:	e9 99 fd ff ff       	jmp    2bc <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2bc>
 523:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 52a:	00 00 00 00 
 52e:	66 90                	xchg   ax,ax
 530:	48 83 c0 01          	add    rax,0x1
 534:	0f 82 e6 00 00 00    	jb     620 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x620>
 53a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 541:	ff ff 0f 
 544:	48 39 d0             	cmp    rax,rdx
 547:	48 0f 47 c2          	cmova  rax,rdx
 54b:	48 c1 e0 03          	shl    rax,0x3
 54f:	48 89 c7             	mov    rdi,rax
 552:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 556:	e8 00 00 00 00       	call   55b <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x55b>
 55b:	48 8b 7d c0          	mov    rdi,QWORD PTR [rbp-0x40]
 55f:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 563:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 567:	4c 89 34 38          	mov    QWORD PTR [rax+rdi*1],r14
 56b:	49 01 c0             	add    r8,rax
 56e:	48 89 c7             	mov    rdi,rax
 571:	4d 39 fc             	cmp    r12,r15
 574:	0f 85 d7 fd ff ff    	jne    351 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x351>
 57a:	48 8d 40 08          	lea    rax,[rax+0x8]
 57e:	e9 f9 fd ff ff       	jmp    37c <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x37c>
 583:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 58a:	00 00 00 00 
 58e:	66 90                	xchg   ax,ax
 590:	48 83 c0 01          	add    rax,0x1
 594:	0f 82 a6 00 00 00    	jb     640 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x640>
 59a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 5a1:	ff ff 0f 
 5a4:	48 39 d0             	cmp    rax,rdx
 5a7:	48 0f 47 c2          	cmova  rax,rdx
 5ab:	48 c1 e0 03          	shl    rax,0x3
 5af:	48 89 c7             	mov    rdi,rax
 5b2:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 5b6:	e8 00 00 00 00       	call   5bb <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5bb>
 5bb:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 5bf:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 5c3:	48 8d 50 08          	lea    rdx,[rax+0x8]
 5c7:	4e 89 34 38          	mov    QWORD PTR [rax+r15*1],r14
 5cb:	49 01 c0             	add    r8,rax
 5ce:	4d 39 ec             	cmp    r12,r13
 5d1:	0f 85 33 fe ff ff    	jne    40a <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x40a>
 5d7:	e9 5c fe ff ff       	jmp    438 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x438>
 5dc:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 5e0:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 5e7:	ff ff 7f 
 5ea:	48 89 c7             	mov    rdi,rax
 5ed:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 5f1:	e9 b0 fe ff ff       	jmp    4a6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4a6>
 5f6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 5fd:	00 00 00 
 600:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 607:	ff ff 7f 
 60a:	48 89 c7             	mov    rdi,rax
 60d:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 611:	e9 e0 fe ff ff       	jmp    4f6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4f6>
 616:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 61d:	00 00 00 
 620:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 627:	ff ff 7f 
 62a:	48 89 c7             	mov    rdi,rax
 62d:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 631:	e9 20 ff ff ff       	jmp    556 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x556>
 636:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 63d:	00 00 00 
 640:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 647:	ff ff 7f 
 64a:	48 89 c7             	mov    rdi,rax
 64d:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 651:	e9 60 ff ff ff       	jmp    5b6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5b6>
 656:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 65d:	ff ff 0f 
 660:	48 39 c2             	cmp    rdx,rax
 663:	48 0f 47 d0          	cmova  rdx,rax
 667:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 66e:	00 
 66f:	48 89 c7             	mov    rdi,rax
 672:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 676:	e9 7b fe ff ff       	jmp    4f6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4f6>
 67b:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 682:	ff ff 0f 
 685:	48 39 c2             	cmp    rdx,rax
 688:	48 0f 47 d0          	cmova  rdx,rax
 68c:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 693:	00 
 694:	48 89 c7             	mov    rdi,rax
 697:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 69b:	e9 b6 fe ff ff       	jmp    556 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x556>
 6a0:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 6a7:	ff ff 0f 
 6aa:	48 39 c2             	cmp    rdx,rax
 6ad:	48 0f 47 d0          	cmova  rdx,rax
 6b1:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 6b8:	00 
 6b9:	48 89 c7             	mov    rdi,rax
 6bc:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 6c0:	e9 f1 fe ff ff       	jmp    5b6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5b6>
 6c5:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 6cc:	ff ff 0f 
 6cf:	48 39 c2             	cmp    rdx,rax
 6d2:	48 0f 47 d0          	cmova  rdx,rax
 6d6:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 6dd:	00 
 6de:	48 89 c7             	mov    rdi,rax
 6e1:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 6e5:	e9 bc fd ff ff       	jmp    4a6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4a6>
 6ea:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6f1 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6f1>
 6f1:	e8 00 00 00 00       	call   6f6 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6f6>
 6f6:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6fd <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6fd>
 6fd:	e8 00 00 00 00       	call   702 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x702>
 702:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 709 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x709>
 709:	e8 00 00 00 00       	call   70e <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x70e>
 70e:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 715 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x715>
 715:	e8 00 00 00 00       	call   71a <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x71a>
 71a:	f3 0f 1e fa          	endbr64
 71e:	49 89 c4             	mov    r12,rax
 721:	e9 00 00 00 00       	jmp    726 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x726>
 726:	f3 0f 1e fa          	endbr64
 72a:	49 89 c4             	mov    r12,rax
 72d:	e9 00 00 00 00       	jmp    732 <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x732>
 732:	f3 0f 1e fa          	endbr64
 736:	49 89 c4             	mov    r12,rax
 739:	e9 00 00 00 00       	jmp    73e <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x73e>
 73e:	f3 0f 1e fa          	endbr64
 742:	49 89 c4             	mov    r12,rax
 745:	e9 00 00 00 00       	jmp    74a <hotpath::episode21::MakeViewSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x74a>
 74a:	f3 0f 1e fa          	endbr64
 74e:	49 89 c4             	mov    r12,rax
 751:	c5 f8 77             	vzeroupper
 754:	e9 00 00 00 00       	jmp    759 <.LC8+0x746>

Disassembly of section .text.unlikely._ZN7hotpath9episode2121MakeBatchSpanPipelineERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]>:
   0:	49 8b 45 00          	mov    rax,QWORD PTR [r13+0x0]
   4:	4c 89 ef             	mov    rdi,r13
   7:	c5 f8 77             	vzeroupper
   a:	ff 50 08             	call   QWORD PTR [rax+0x8]
   d:	4c 8b 73 08          	mov    r14,QWORD PTR [rbx+0x8]
  11:	4c 8b 2b             	mov    r13,QWORD PTR [rbx]
  14:	4d 39 ee             	cmp    r14,r13
  17:	74 23                	je     3c <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x3c>
  19:	49 8b 7d 00          	mov    rdi,QWORD PTR [r13+0x0]
  1d:	48 85 ff             	test   rdi,rdi
  20:	74 06                	je     28 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x28>
  22:	48 8b 07             	mov    rax,QWORD PTR [rdi]
  25:	ff 50 08             	call   QWORD PTR [rax+0x8]
  28:	49 83 c5 08          	add    r13,0x8
  2c:	eb e6                	jmp    14 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x14>
  2e:	49 8b 06             	mov    rax,QWORD PTR [r14]
  31:	4c 89 f7             	mov    rdi,r14
  34:	c5 f8 77             	vzeroupper
  37:	ff 50 08             	call   QWORD PTR [rax+0x8]
  3a:	eb d1                	jmp    d <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0xd>
  3c:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  3f:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  43:	48 29 fe             	sub    rsi,rdi
  46:	48 85 ff             	test   rdi,rdi
  49:	74 05                	je     50 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x50>
  4b:	e8 00 00 00 00       	call   50 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x50>
  50:	4c 89 e7             	mov    rdi,r12
  53:	e8 00 00 00 00       	call   58 <.LC8+0x45>

Disassembly of section .text._ZN7hotpath9episode2121MakeBatchSpanPipelineERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
   9:	48 89 e5             	mov    rbp,rsp
   c:	41 57                	push   r15
   e:	41 56                	push   r14
  10:	41 55                	push   r13
  12:	41 54                	push   r12
  14:	53                   	push   rbx
  15:	48 89 fb             	mov    rbx,rdi
  18:	49 89 f5             	mov    r13,rsi
  1b:	48 83 ec 28          	sub    rsp,0x28
  1f:	62 f1 7f 08 7f 07    	vmovdqu8 XMMWORD PTR [rdi],xmm0
  25:	48 c7 47 10 00 00 00 	mov    QWORD PTR [rdi+0x10],0x0
  2c:	00 
  2d:	bf 20 00 00 00       	mov    edi,0x20
  32:	e8 00 00 00 00       	call   37 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x37>
  37:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  3a:	48 8b 73 08          	mov    rsi,QWORD PTR [rbx+0x8]
  3e:	49 89 c4             	mov    r12,rax
  41:	62 f2 fd 08 7c c0    	vpbroadcastq xmm0,rax
  47:	48 89 c1             	mov    rcx,rax
  4a:	48 89 fa             	mov    rdx,rdi
  4d:	48 39 fe             	cmp    rsi,rdi
  50:	74 14                	je     66 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x66>
  52:	48 8b 02             	mov    rax,QWORD PTR [rdx]
  55:	48 83 c2 08          	add    rdx,0x8
  59:	48 83 c1 08          	add    rcx,0x8
  5d:	48 89 41 f8          	mov    QWORD PTR [rcx-0x8],rax
  61:	48 39 d6             	cmp    rsi,rdx
  64:	75 ec                	jne    52 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x52>
  66:	48 85 ff             	test   rdi,rdi
  69:	74 16                	je     81 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x81>
  6b:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  6f:	c5 f9 7f 45 c0       	vmovdqa XMMWORD PTR [rbp-0x40],xmm0
  74:	48 29 fe             	sub    rsi,rdi
  77:	e8 00 00 00 00       	call   7c <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x7c>
  7c:	c5 f9 6f 45 c0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x40]
  81:	49 83 c4 20          	add    r12,0x20
  85:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
  89:	bf 08 00 00 00       	mov    edi,0x8
  8e:	4c 89 63 10          	mov    QWORD PTR [rbx+0x10],r12
  92:	e8 00 00 00 00       	call   97 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x97>
  97:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
  9b:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
  9f:	49 89 c6             	mov    r14,rax
  a2:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # a9 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xa9>
  a9:	49 89 06             	mov    QWORD PTR [r14],rax
  ac:	49 39 fc             	cmp    r12,rdi
  af:	0f 84 cb 00 00 00    	je     180 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x180>
  b5:	4d 89 34 24          	mov    QWORD PTR [r12],r14
  b9:	49 83 c4 08          	add    r12,0x8
  bd:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
  c1:	bf 10 00 00 00       	mov    edi,0x10
  c6:	e8 00 00 00 00       	call   cb <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xcb>
  cb:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
  cf:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
  d3:	49 89 c6             	mov    r14,rax
  d6:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # dd <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xdd>
  dd:	49 89 06             	mov    QWORD PTR [r14],rax
  e0:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
  e4:	49 39 f4             	cmp    r12,rsi
  e7:	0f 84 53 01 00 00    	je     240 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x240>
  ed:	4d 89 34 24          	mov    QWORD PTR [r12],r14
  f1:	49 83 c4 08          	add    r12,0x8
  f5:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
  f9:	bf 10 00 00 00       	mov    edi,0x10
  fe:	e8 00 00 00 00       	call   103 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x103>
 103:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
 107:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 10b:	49 89 c6             	mov    r14,rax
 10e:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 115 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x115>
 115:	49 89 06             	mov    QWORD PTR [r14],rax
 118:	4d 89 6e 08          	mov    QWORD PTR [r14+0x8],r13
 11c:	49 39 f4             	cmp    r12,rsi
 11f:	0f 84 db 01 00 00    	je     300 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x300>
 125:	4d 89 34 24          	mov    QWORD PTR [r12],r14
 129:	49 83 c4 08          	add    r12,0x8
 12d:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
 131:	bf 08 00 00 00       	mov    edi,0x8
 136:	e8 00 00 00 00       	call   13b <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x13b>
 13b:	4c 8b 63 08          	mov    r12,QWORD PTR [rbx+0x8]
 13f:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 143:	49 89 c5             	mov    r13,rax
 146:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 14d <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x14d>
 14d:	49 89 45 00          	mov    QWORD PTR [r13+0x0],rax
 151:	49 39 fc             	cmp    r12,rdi
 154:	0f 84 56 02 00 00    	je     3b0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3b0>
 15a:	4d 89 2c 24          	mov    QWORD PTR [r12],r13
 15e:	49 83 c4 08          	add    r12,0x8
 162:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
 166:	48 83 c4 28          	add    rsp,0x28
 16a:	48 89 d8             	mov    rax,rbx
 16d:	5b                   	pop    rbx
 16e:	41 5c                	pop    r12
 170:	41 5d                	pop    r13
 172:	41 5e                	pop    r14
 174:	41 5f                	pop    r15
 176:	5d                   	pop    rbp
 177:	c3                   	ret
 178:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 17f:	00 
 180:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 183:	4c 89 e0             	mov    rax,r12
 186:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 18d:	ff ff 0f 
 190:	4c 29 f8             	sub    rax,r15
 193:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 197:	48 c1 f8 03          	sar    rax,0x3
 19b:	48 39 d0             	cmp    rax,rdx
 19e:	0f 84 3e 05 00 00    	je     6e2 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6e2>
 1a4:	4d 39 fc             	cmp    r12,r15
 1a7:	0f 84 c3 02 00 00    	je     470 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x470>
 1ad:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 1b1:	48 39 c2             	cmp    rdx,rax
 1b4:	0f 82 06 04 00 00    	jb     5c0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5c0>
 1ba:	48 85 d2             	test   rdx,rdx
 1bd:	0f 85 e2 04 00 00    	jne    6a5 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6a5>
 1c3:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 1c7:	45 31 c0             	xor    r8d,r8d
 1ca:	4c 89 30             	mov    QWORD PTR [rax],r14
 1cd:	31 c0                	xor    eax,eax
 1cf:	4d 29 fc             	sub    r12,r15
 1d2:	4c 89 f9             	mov    rcx,r15
 1d5:	48 89 c2             	mov    rdx,rax
 1d8:	49 01 c4             	add    r12,rax
 1db:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 1e0:	48 8b 31             	mov    rsi,QWORD PTR [rcx]
 1e3:	48 83 c2 08          	add    rdx,0x8
 1e7:	48 83 c1 08          	add    rcx,0x8
 1eb:	48 89 72 f8          	mov    QWORD PTR [rdx-0x8],rsi
 1ef:	49 39 d4             	cmp    r12,rdx
 1f2:	75 ec                	jne    1e0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1e0>
 1f4:	49 83 c4 08          	add    r12,0x8
 1f8:	c4 e1 f9 6e c8       	vmovq  xmm1,rax
 1fd:	c4 c3 f1 22 c4 01    	vpinsrq xmm0,xmm1,r12,0x1
 203:	4d 85 ff             	test   r15,r15
 206:	74 20                	je     228 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x228>
 208:	4c 29 ff             	sub    rdi,r15
 20b:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 210:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 214:	48 89 fe             	mov    rsi,rdi
 217:	4c 89 ff             	mov    rdi,r15
 21a:	e8 00 00 00 00       	call   21f <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x21f>
 21f:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 224:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 228:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 22c:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 230:	e9 8c fe ff ff       	jmp    c1 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xc1>
 235:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 23c:	00 00 00 00 
 240:	4c 8b 3b             	mov    r15,QWORD PTR [rbx]
 243:	4c 89 e0             	mov    rax,r12
 246:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 24d:	ff ff 0f 
 250:	4c 29 f8             	sub    rax,r15
 253:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 257:	48 c1 f8 03          	sar    rax,0x3
 25b:	48 39 d0             	cmp    rax,rdx
 25e:	0f 84 66 04 00 00    	je     6ca <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6ca>
 264:	4d 39 fc             	cmp    r12,r15
 267:	0f 84 53 02 00 00    	je     4c0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4c0>
 26d:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 271:	48 39 c2             	cmp    rdx,rax
 274:	0f 82 66 03 00 00    	jb     5e0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5e0>
 27a:	48 85 d2             	test   rdx,rdx
 27d:	0f 85 b3 03 00 00    	jne    636 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x636>
 283:	48 8b 45 c0          	mov    rax,QWORD PTR [rbp-0x40]
 287:	31 ff                	xor    edi,edi
 289:	45 31 c0             	xor    r8d,r8d
 28c:	4c 89 30             	mov    QWORD PTR [rax],r14
 28f:	31 c0                	xor    eax,eax
 291:	4c 89 fa             	mov    rdx,r15
 294:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 29b:	00 00 00 00 
 29f:	90                   	nop
 2a0:	48 8b 0a             	mov    rcx,QWORD PTR [rdx]
 2a3:	48 83 c2 08          	add    rdx,0x8
 2a7:	48 83 c0 08          	add    rax,0x8
 2ab:	48 89 48 f8          	mov    QWORD PTR [rax-0x8],rcx
 2af:	49 39 d4             	cmp    r12,rdx
 2b2:	75 ec                	jne    2a0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2a0>
 2b4:	4d 29 fc             	sub    r12,r15
 2b7:	4a 8d 44 27 08       	lea    rax,[rdi+r12*1+0x8]
 2bc:	c4 e1 f9 6e d7       	vmovq  xmm2,rdi
 2c1:	c4 e3 e9 22 c0 01    	vpinsrq xmm0,xmm2,rax,0x1
 2c7:	4d 85 ff             	test   r15,r15
 2ca:	74 1d                	je     2e9 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2e9>
 2cc:	4c 29 fe             	sub    rsi,r15
 2cf:	4c 89 ff             	mov    rdi,r15
 2d2:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 2d7:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 2db:	e8 00 00 00 00       	call   2e0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2e0>
 2e0:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 2e5:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 2e9:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 2ed:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 2f1:	e9 03 fe ff ff       	jmp    f9 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0xf9>
 2f6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 2fd:	00 00 00 
 300:	4c 8b 2b             	mov    r13,QWORD PTR [rbx]
 303:	4d 89 e7             	mov    r15,r12
 306:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 30d:	ff ff 0f 
 310:	4d 29 ef             	sub    r15,r13
 313:	4c 89 f8             	mov    rax,r15
 316:	48 c1 f8 03          	sar    rax,0x3
 31a:	48 39 d0             	cmp    rax,rdx
 31d:	0f 84 b3 03 00 00    	je     6d6 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6d6>
 323:	4d 39 ec             	cmp    r12,r13
 326:	0f 84 f4 01 00 00    	je     520 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x520>
 32c:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 330:	48 39 c2             	cmp    rdx,rax
 333:	0f 82 c7 02 00 00    	jb     600 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x600>
 339:	48 85 d2             	test   rdx,rdx
 33c:	0f 85 19 03 00 00    	jne    65b <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x65b>
 342:	31 ff                	xor    edi,edi
 344:	45 31 c0             	xor    r8d,r8d
 347:	31 c0                	xor    eax,eax
 349:	4d 89 37             	mov    QWORD PTR [r15],r14
 34c:	4c 89 ea             	mov    rdx,r13
 34f:	90                   	nop
 350:	48 8b 0a             	mov    rcx,QWORD PTR [rdx]
 353:	48 83 c2 08          	add    rdx,0x8
 357:	48 83 c0 08          	add    rax,0x8
 35b:	48 89 48 f8          	mov    QWORD PTR [rax-0x8],rcx
 35f:	49 39 d4             	cmp    r12,rdx
 362:	75 ec                	jne    350 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x350>
 364:	4d 29 ec             	sub    r12,r13
 367:	4a 8d 44 27 08       	lea    rax,[rdi+r12*1+0x8]
 36c:	c4 e1 f9 6e df       	vmovq  xmm3,rdi
 371:	c4 e3 e1 22 c0 01    	vpinsrq xmm0,xmm3,rax,0x1
 377:	4d 85 ed             	test   r13,r13
 37a:	74 1d                	je     399 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x399>
 37c:	4c 29 ee             	sub    rsi,r13
 37f:	4c 89 ef             	mov    rdi,r13
 382:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 387:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 38b:	e8 00 00 00 00       	call   390 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x390>
 390:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 395:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 399:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 39d:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 3a1:	e9 8b fd ff ff       	jmp    131 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x131>
 3a6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 3ad:	00 00 00 
 3b0:	4c 8b 33             	mov    r14,QWORD PTR [rbx]
 3b3:	4d 89 e7             	mov    r15,r12
 3b6:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 3bd:	ff ff 0f 
 3c0:	4d 29 f7             	sub    r15,r14
 3c3:	4c 89 f8             	mov    rax,r15
 3c6:	48 c1 f8 03          	sar    rax,0x3
 3ca:	48 39 d0             	cmp    rax,rdx
 3cd:	0f 84 1b 03 00 00    	je     6ee <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6ee>
 3d3:	4d 39 f4             	cmp    r12,r14
 3d6:	0f 84 94 01 00 00    	je     570 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x570>
 3dc:	48 8d 14 00          	lea    rdx,[rax+rax*1]
 3e0:	48 39 c2             	cmp    rdx,rax
 3e3:	0f 82 37 02 00 00    	jb     620 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x620>
 3e9:	48 85 d2             	test   rdx,rdx
 3ec:	0f 85 8e 02 00 00    	jne    680 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x680>
 3f2:	31 c0                	xor    eax,eax
 3f4:	45 31 c0             	xor    r8d,r8d
 3f7:	4d 89 2f             	mov    QWORD PTR [r15],r13
 3fa:	4d 29 f4             	sub    r12,r14
 3fd:	4c 89 f1             	mov    rcx,r14
 400:	48 89 c2             	mov    rdx,rax
 403:	49 01 c4             	add    r12,rax
 406:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 40d:	00 00 00 
 410:	48 8b 31             	mov    rsi,QWORD PTR [rcx]
 413:	48 83 c2 08          	add    rdx,0x8
 417:	48 83 c1 08          	add    rcx,0x8
 41b:	48 89 72 f8          	mov    QWORD PTR [rdx-0x8],rsi
 41f:	4c 39 e2             	cmp    rdx,r12
 422:	75 ec                	jne    410 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x410>
 424:	48 83 c2 08          	add    rdx,0x8
 428:	c4 e1 f9 6e e0       	vmovq  xmm4,rax
 42d:	c4 e3 d9 22 c2 01    	vpinsrq xmm0,xmm4,rdx,0x1
 433:	4d 85 f6             	test   r14,r14
 436:	74 20                	je     458 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x458>
 438:	4c 29 f7             	sub    rdi,r14
 43b:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 440:	4c 89 45 c0          	mov    QWORD PTR [rbp-0x40],r8
 444:	48 89 fe             	mov    rsi,rdi
 447:	4c 89 f7             	mov    rdi,r14
 44a:	e8 00 00 00 00       	call   44f <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x44f>
 44f:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 454:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 458:	c5 fa 7f 03          	vmovdqu XMMWORD PTR [rbx],xmm0
 45c:	4c 89 43 10          	mov    QWORD PTR [rbx+0x10],r8
 460:	e9 01 fd ff ff       	jmp    166 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x166>
 465:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 46c:	00 00 00 00 
 470:	48 83 c0 01          	add    rax,0x1
 474:	0f 82 46 01 00 00    	jb     5c0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5c0>
 47a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 481:	ff ff 0f 
 484:	48 39 d0             	cmp    rax,rdx
 487:	48 0f 47 c2          	cmova  rax,rdx
 48b:	48 c1 e0 03          	shl    rax,0x3
 48f:	48 89 c7             	mov    rdi,rax
 492:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 496:	e8 00 00 00 00       	call   49b <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x49b>
 49b:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 49f:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
 4a3:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 4a7:	49 01 c0             	add    r8,rax
 4aa:	4c 89 34 30          	mov    QWORD PTR [rax+rsi*1],r14
 4ae:	4d 39 fc             	cmp    r12,r15
 4b1:	0f 85 18 fd ff ff    	jne    1cf <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1cf>
 4b7:	4c 8d 60 08          	lea    r12,[rax+0x8]
 4bb:	e9 38 fd ff ff       	jmp    1f8 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1f8>
 4c0:	48 83 c0 01          	add    rax,0x1
 4c4:	0f 82 16 01 00 00    	jb     5e0 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x5e0>
 4ca:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 4d1:	ff ff 0f 
 4d4:	48 39 d0             	cmp    rax,rdx
 4d7:	48 0f 47 c2          	cmova  rax,rdx
 4db:	48 c1 e0 03          	shl    rax,0x3
 4df:	48 89 c7             	mov    rdi,rax
 4e2:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 4e6:	e8 00 00 00 00       	call   4eb <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4eb>
 4eb:	48 8b 7d c0          	mov    rdi,QWORD PTR [rbp-0x40]
 4ef:	4c 8b 45 b0          	mov    r8,QWORD PTR [rbp-0x50]
 4f3:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 4f7:	4c 89 34 38          	mov    QWORD PTR [rax+rdi*1],r14
 4fb:	49 01 c0             	add    r8,rax
 4fe:	48 89 c7             	mov    rdi,rax
 501:	4d 39 fc             	cmp    r12,r15
 504:	0f 85 87 fd ff ff    	jne    291 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x291>
 50a:	48 8d 40 08          	lea    rax,[rax+0x8]
 50e:	e9 a9 fd ff ff       	jmp    2bc <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2bc>
 513:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 51a:	00 00 00 00 
 51e:	66 90                	xchg   ax,ax
 520:	48 83 c0 01          	add    rax,0x1
 524:	0f 82 d6 00 00 00    	jb     600 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x600>
 52a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 531:	ff ff 0f 
 534:	48 39 d0             	cmp    rax,rdx
 537:	48 0f 47 c2          	cmova  rax,rdx
 53b:	48 c1 e0 03          	shl    rax,0x3
 53f:	48 89 c7             	mov    rdi,rax
 542:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 546:	e8 00 00 00 00       	call   54b <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x54b>
 54b:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 54f:	48 8b 73 10          	mov    rsi,QWORD PTR [rbx+0x10]
 553:	48 89 c7             	mov    rdi,rax
 556:	4e 89 34 38          	mov    QWORD PTR [rax+r15*1],r14
 55a:	49 01 c0             	add    r8,rax
 55d:	4d 39 ec             	cmp    r12,r13
 560:	0f 85 e6 fd ff ff    	jne    34c <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x34c>
 566:	48 8d 40 08          	lea    rax,[rax+0x8]
 56a:	e9 fd fd ff ff       	jmp    36c <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x36c>
 56f:	90                   	nop
 570:	48 83 c0 01          	add    rax,0x1
 574:	0f 82 a6 00 00 00    	jb     620 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x620>
 57a:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
 581:	ff ff 0f 
 584:	48 39 d0             	cmp    rax,rdx
 587:	48 0f 47 c2          	cmova  rax,rdx
 58b:	48 c1 e0 03          	shl    rax,0x3
 58f:	48 89 c7             	mov    rdi,rax
 592:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 596:	e8 00 00 00 00       	call   59b <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x59b>
 59b:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
 59f:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
 5a3:	48 8d 50 08          	lea    rdx,[rax+0x8]
 5a7:	4e 89 2c 38          	mov    QWORD PTR [rax+r15*1],r13
 5ab:	49 01 c0             	add    r8,rax
 5ae:	4d 39 f4             	cmp    r12,r14
 5b1:	0f 85 43 fe ff ff    	jne    3fa <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3fa>
 5b7:	e9 6c fe ff ff       	jmp    428 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x428>
 5bc:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 5c0:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 5c7:	ff ff 7f 
 5ca:	48 89 c7             	mov    rdi,rax
 5cd:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 5d1:	e9 c0 fe ff ff       	jmp    496 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x496>
 5d6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 5dd:	00 00 00 
 5e0:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 5e7:	ff ff 7f 
 5ea:	48 89 c7             	mov    rdi,rax
 5ed:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 5f1:	e9 f0 fe ff ff       	jmp    4e6 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4e6>
 5f6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 5fd:	00 00 00 
 600:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 607:	ff ff 7f 
 60a:	48 89 c7             	mov    rdi,rax
 60d:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 611:	e9 30 ff ff ff       	jmp    546 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x546>
 616:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 61d:	00 00 00 
 620:	48 b8 f8 ff ff ff ff 	movabs rax,0x7ffffffffffffff8
 627:	ff ff 7f 
 62a:	48 89 c7             	mov    rdi,rax
 62d:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 631:	e9 60 ff ff ff       	jmp    596 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x596>
 636:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 63d:	ff ff 0f 
 640:	48 39 c2             	cmp    rdx,rax
 643:	48 0f 47 d0          	cmova  rdx,rax
 647:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 64e:	00 
 64f:	48 89 c7             	mov    rdi,rax
 652:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 656:	e9 8b fe ff ff       	jmp    4e6 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x4e6>
 65b:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 662:	ff ff 0f 
 665:	48 39 c2             	cmp    rdx,rax
 668:	48 0f 47 d0          	cmova  rdx,rax
 66c:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 673:	00 
 674:	48 89 c7             	mov    rdi,rax
 677:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 67b:	e9 c6 fe ff ff       	jmp    546 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x546>
 680:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 687:	ff ff 0f 
 68a:	48 39 c2             	cmp    rdx,rax
 68d:	48 0f 47 d0          	cmova  rdx,rax
 691:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 698:	00 
 699:	48 89 c7             	mov    rdi,rax
 69c:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
 6a0:	e9 f1 fe ff ff       	jmp    596 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x596>
 6a5:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
 6ac:	ff ff 0f 
 6af:	48 39 c2             	cmp    rdx,rax
 6b2:	48 0f 47 d0          	cmova  rdx,rax
 6b6:	48 8d 04 d5 00 00 00 	lea    rax,[rdx*8+0x0]
 6bd:	00 
 6be:	48 89 c7             	mov    rdi,rax
 6c1:	48 89 45 b0          	mov    QWORD PTR [rbp-0x50],rax
 6c5:	e9 cc fd ff ff       	jmp    496 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x496>
 6ca:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6d1 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6d1>
 6d1:	e8 00 00 00 00       	call   6d6 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6d6>
 6d6:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6dd <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6dd>
 6dd:	e8 00 00 00 00       	call   6e2 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6e2>
 6e2:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6e9 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6e9>
 6e9:	e8 00 00 00 00       	call   6ee <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6ee>
 6ee:	48 8d 3d 00 00 00 00 	lea    rdi,[rip+0x0]        # 6f5 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6f5>
 6f5:	e8 00 00 00 00       	call   6fa <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x6fa>
 6fa:	f3 0f 1e fa          	endbr64
 6fe:	49 89 c4             	mov    r12,rax
 701:	e9 00 00 00 00       	jmp    706 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x706>
 706:	f3 0f 1e fa          	endbr64
 70a:	49 89 c4             	mov    r12,rax
 70d:	e9 00 00 00 00       	jmp    712 <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x712>
 712:	f3 0f 1e fa          	endbr64
 716:	49 89 c4             	mov    r12,rax
 719:	e9 00 00 00 00       	jmp    71e <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x71e>
 71e:	f3 0f 1e fa          	endbr64
 722:	49 89 c4             	mov    r12,rax
 725:	c5 f8 77             	vzeroupper
 728:	e9 00 00 00 00       	jmp    72d <hotpath::episode21::MakeBatchSpanPipeline(hotpath::episode21::TelemetryPolicyCatalog const&)+0x72d>
 72d:	f3 0f 1e fa          	endbr64
 731:	49 89 c4             	mov    r12,rax
 734:	e9 00 00 00 00       	jmp    739 <.LC8+0x726>

Disassembly of section .text.unlikely._ZN7hotpath9episode2135MakeProductionWireIngressControllerERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]>:
   0:	4c 89 f7             	mov    rdi,r14
   3:	be 10 00 00 00       	mov    esi,0x10
   8:	c5 f8 77             	vzeroupper
   b:	e8 00 00 00 00       	call   10 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x10>
  10:	48 89 df             	mov    rdi,rbx
  13:	e8 00 00 00 00       	call   18 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x18>
  18:	48 89 df             	mov    rdi,rbx
  1b:	c5 f8 77             	vzeroupper
  1e:	e8 00 00 00 00       	call   23 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&) [clone .cold]+0x23>
  23:	4c 89 e7             	mov    rdi,r12
  26:	e8 00 00 00 00       	call   2b <.LC8+0x18>

Disassembly of section .text._ZN7hotpath9episode2135MakeProductionWireIngressControllerERKNS0_22TelemetryPolicyCatalogE:

0000000000000000 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 56                	push   r14
   a:	41 55                	push   r13
   c:	49 89 fd             	mov    r13,rdi
   f:	41 54                	push   r12
  11:	bf 10 00 00 00       	mov    edi,0x10
  16:	53                   	push   rbx
  17:	49 89 f4             	mov    r12,rsi
  1a:	e8 00 00 00 00       	call   1f <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)+0x1f>
  1f:	bf 18 00 00 00       	mov    edi,0x18
  24:	49 89 c6             	mov    r14,rax
  27:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 2e <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)+0x2e>
  2e:	49 89 06             	mov    QWORD PTR [r14],rax
  31:	4d 89 66 08          	mov    QWORD PTR [r14+0x8],r12
  35:	e8 00 00 00 00       	call   3a <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)+0x3a>
  3a:	48 89 c3             	mov    rbx,rax
  3d:	bf 18 00 00 00       	mov    edi,0x18
  42:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 49 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)+0x49>
  49:	48 89 03             	mov    QWORD PTR [rbx],rax
  4c:	4c 89 63 08          	mov    QWORD PTR [rbx+0x8],r12
  50:	4c 89 73 10          	mov    QWORD PTR [rbx+0x10],r14
  54:	e8 00 00 00 00       	call   59 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)+0x59>
  59:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 60 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)+0x60>
  60:	4c 89 60 08          	mov    QWORD PTR [rax+0x8],r12
  64:	48 89 58 10          	mov    QWORD PTR [rax+0x10],rbx
  68:	49 89 45 00          	mov    QWORD PTR [r13+0x0],rax
  6c:	48 89 10             	mov    QWORD PTR [rax],rdx
  6f:	4c 89 e8             	mov    rax,r13
  72:	5b                   	pop    rbx
  73:	41 5c                	pop    r12
  75:	41 5d                	pop    r13
  77:	41 5e                	pop    r14
  79:	5d                   	pop    rbp
  7a:	c3                   	ret
  7b:	f3 0f 1e fa          	endbr64
  7f:	48 89 c3             	mov    rbx,rax
  82:	e9 00 00 00 00       	jmp    87 <hotpath::episode21::MakeProductionWireIngressController(hotpath::episode21::TelemetryPolicyCatalog const&)+0x87>
  87:	f3 0f 1e fa          	endbr64
  8b:	49 89 c4             	mov    r12,rax
  8e:	e9 00 00 00 00       	jmp    93 <.LC8+0x80>

Disassembly of section .text._ZN4absl12lts_2026052618container_internal12raw_hash_setINS1_17FlatHashMapPolicyINSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEjEEJEE4findISt17basic_string_viewIcS7_EEENSB_8iteratorERKT_:

0000000000000000 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	49 89 f4             	mov    r12,rsi
  14:	48 89 fb             	mov    rbx,rdi
  17:	48 83 ec 58          	sub    rsp,0x58
  1b:	0f b6 0f             	movzx  ecx,BYTE PTR [rdi]
  1e:	80 f9 01             	cmp    cl,0x1
  21:	0f 86 09 02 00 00    	jbe    230 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x230>
  27:	4c 8b 57 08          	mov    r10,QWORD PTR [rdi+0x8]
  2b:	48 8b 17             	mov    rdx,QWORD PTR [rdi]
  2e:	48 8b 06             	mov    rax,QWORD PTR [rsi]
  31:	4c 8b 46 08          	mov    r8,QWORD PTR [rsi+0x8]
  35:	0f b6 fe             	movzx  edi,dh
  38:	41 0f 18 1a          	prefetcht2 BYTE PTR [r10]
  3c:	48 83 f8 08          	cmp    rax,0x8
  40:	76 6e                	jbe    b0 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0xb0>
  42:	48 83 f8 10          	cmp    rax,0x10
  46:	0f 86 54 02 00 00    	jbe    2a0 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x2a0>
  4c:	48 83 f8 20          	cmp    rax,0x20
  50:	0f 87 ca 00 00 00    	ja     120 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x120>
  56:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 5d <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x5d>
  5d:	48 be 44 73 70 03 2e 	movabs rsi,0x13198a2e03707344
  64:	8a 19 13 
  67:	49 33 30             	xor    rsi,QWORD PTR [r8]
  6a:	48 33 3c 02          	xor    rdi,QWORD PTR [rdx+rax*1]
  6e:	49 8d 44 00 f0       	lea    rax,[r8+rax*1-0x10]
  73:	49 89 fb             	mov    r11,rdi
  76:	49 33 78 08          	xor    rdi,QWORD PTR [r8+0x8]
  7a:	49 b8 89 6c 4e ec 98 	movabs r8,0x82efa98ec4e6c89
  81:	fa 2e 08 
  84:	4c 33 00             	xor    r8,QWORD PTR [rax]
  87:	48 89 fa             	mov    rdx,rdi
  8a:	c4 e2 cb f6 fe       	mulx   rdi,rsi,rsi
  8f:	48 8b 50 08          	mov    rdx,QWORD PTR [rax+0x8]
  93:	48 89 f8             	mov    rax,rdi
  96:	4c 31 da             	xor    rdx,r11
  99:	c4 42 bb f6 c8       	mulx   r9,r8,r8
  9e:	4c 31 c8             	xor    rax,r9
  a1:	4c 31 c6             	xor    rsi,r8
  a4:	48 31 f0             	xor    rax,rsi
  a7:	eb 60                	jmp    109 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x109>
  a9:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
  b0:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # b7 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0xb7>
  b7:	48 33 3c 02          	xor    rdi,QWORD PTR [rdx+rax*1]
  bb:	48 89 fe             	mov    rsi,rdi
  be:	48 83 f8 03          	cmp    rax,0x3
  c2:	0f 87 88 01 00 00    	ja     250 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x250>
  c8:	ba 57 00 00 00       	mov    edx,0x57
  cd:	48 85 c0             	test   rax,rax
  d0:	74 1c                	je     ee <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0xee>
  d2:	41 0f b6 54 00 ff    	movzx  edx,BYTE PTR [r8+rax*1-0x1]
  d8:	41 0f b6 38          	movzx  edi,BYTE PTR [r8]
  dc:	48 d1 e8             	shr    rax,1
  df:	41 0f b6 04 00       	movzx  eax,BYTE PTR [r8+rax*1]
  e4:	c1 e7 10             	shl    edi,0x10
  e7:	09 fa                	or     edx,edi
  e9:	c1 e0 08             	shl    eax,0x8
  ec:	09 c2                	or     edx,eax
  ee:	48 31 d6             	xor    rsi,rdx
  f1:	48 b8 f5 8c 1e de e0 	movabs rax,0x79d5f9e0de1e8cf5
  f8:	f9 d5 79 
  fb:	48 89 f2             	mov    rdx,rsi
  fe:	c4 e2 cb f6 f8       	mulx   rdi,rsi,rax
 103:	48 89 f8             	mov    rax,rdi
 106:	48 31 f0             	xor    rax,rsi
 109:	c4 62 f0 f5 f8       	bzhi   r15,rax,rcx
 10e:	44 0f b6 f1          	movzx  r14d,cl
 112:	48 c1 e8 39          	shr    rax,0x39
 116:	eb 24                	jmp    13c <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x13c>
 118:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 11f:	00 
 120:	48 89 c2             	mov    rdx,rax
 123:	4c 89 c6             	mov    rsi,r8
 126:	e8 00 00 00 00       	call   12b <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x12b>
 12b:	44 0f b6 33          	movzx  r14d,BYTE PTR [rbx]
 12f:	4c 8b 53 08          	mov    r10,QWORD PTR [rbx+0x8]
 133:	c4 62 88 f5 f8       	bzhi   r15,rax,r14
 138:	48 c1 e8 39          	shr    rax,0x39
 13c:	62 f2 7d 08 7a c0    	vpbroadcastb xmm0,eax
 142:	4c 8b 43 10          	mov    r8,QWORD PTR [rbx+0x10]
 146:	45 31 c9             	xor    r9d,r9d
 149:	c4 81 7a 6f 0c 3a    	vmovdqu xmm1,XMMWORD PTR [r10+r15*1]
 14f:	4b 8d 04 bf          	lea    rax,[r15+r15*4]
 153:	41 0f 18 0c c0       	prefetcht0 BYTE PTR [r8+rax*8]
 158:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
 15c:	c5 f9 d7 ca          	vpmovmskb ecx,xmm2
 160:	85 c9                	test   ecx,ecx
 162:	74 3c                	je     1a0 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x1a0>
 164:	49 8b 14 24          	mov    rdx,QWORD PTR [r12]
 168:	49 8b 74 24 08       	mov    rsi,QWORD PTR [r12+0x8]
 16d:	f3 0f bc d9          	tzcnt  ebx,ecx
 171:	4c 01 fb             	add    rbx,r15
 174:	c4 e2 88 f5 db       	bzhi   rbx,rbx,r14
 179:	48 8d 04 9b          	lea    rax,[rbx+rbx*4]
 17d:	4d 8d 2c c0          	lea    r13,[r8+rax*8]
 181:	49 8b 7d 00          	mov    rdi,QWORD PTR [r13+0x0]
 185:	49 39 55 08          	cmp    QWORD PTR [r13+0x8],rdx
 189:	74 35                	je     1c0 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x1c0>
 18b:	c4 e2 70 f3 c9       	blsr   ecx,ecx
 190:	75 db                	jne    16d <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x16d>
 192:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 199:	00 00 00 00 
 19d:	0f 1f 00             	nop    DWORD PTR [rax]
 1a0:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 1a5:	c5 f9 d7 c1          	vpmovmskb eax,xmm1
 1a9:	85 c0                	test   eax,eax
 1ab:	0f 84 1f 01 00 00    	je     2d0 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x2d0>
 1b1:	31 c0                	xor    eax,eax
 1b3:	eb 63                	jmp    218 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x218>
 1b5:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1bc:	00 00 00 00 
 1c0:	c5 f9 7f 4d 90       	vmovdqa XMMWORD PTR [rbp-0x70],xmm1
 1c5:	4c 89 4d a8          	mov    QWORD PTR [rbp-0x58],r9
 1c9:	89 4d c4             	mov    DWORD PTR [rbp-0x3c],ecx
 1cc:	4c 89 45 c8          	mov    QWORD PTR [rbp-0x38],r8
 1d0:	c5 f9 7f 45 b0       	vmovdqa XMMWORD PTR [rbp-0x50],xmm0
 1d5:	48 85 d2             	test   rdx,rdx
 1d8:	74 3a                	je     214 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x214>
 1da:	4c 89 55 80          	mov    QWORD PTR [rbp-0x80],r10
 1de:	48 89 55 88          	mov    QWORD PTR [rbp-0x78],rdx
 1e2:	48 89 75 a0          	mov    QWORD PTR [rbp-0x60],rsi
 1e6:	e8 00 00 00 00       	call   1eb <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x1eb>
 1eb:	85 c0                	test   eax,eax
 1ed:	c5 f9 6f 45 b0       	vmovdqa xmm0,XMMWORD PTR [rbp-0x50]
 1f2:	c5 f9 6f 4d 90       	vmovdqa xmm1,XMMWORD PTR [rbp-0x70]
 1f7:	48 8b 75 a0          	mov    rsi,QWORD PTR [rbp-0x60]
 1fb:	48 8b 55 88          	mov    rdx,QWORD PTR [rbp-0x78]
 1ff:	4c 8b 55 80          	mov    r10,QWORD PTR [rbp-0x80]
 203:	4c 8b 45 c8          	mov    r8,QWORD PTR [rbp-0x38]
 207:	8b 4d c4             	mov    ecx,DWORD PTR [rbp-0x3c]
 20a:	4c 8b 4d a8          	mov    r9,QWORD PTR [rbp-0x58]
 20e:	0f 85 77 ff ff ff    	jne    18b <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x18b>
 214:	49 8d 04 1a          	lea    rax,[r10+rbx*1]
 218:	48 83 c4 58          	add    rsp,0x58
 21c:	4c 89 ea             	mov    rdx,r13
 21f:	5b                   	pop    rbx
 220:	41 5c                	pop    r12
 222:	41 5d                	pop    r13
 224:	41 5e                	pop    r14
 226:	41 5f                	pop    r15
 228:	5d                   	pop    rbp
 229:	c3                   	ret
 22a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 230:	48 8b 07             	mov    rax,QWORD PTR [rdi]
 233:	48 c1 e8 11          	shr    rax,0x11
 237:	75 37                	jne    270 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x270>
 239:	31 c0                	xor    eax,eax
 23b:	48 83 c4 58          	add    rsp,0x58
 23f:	4c 89 f2             	mov    rdx,r14
 242:	5b                   	pop    rbx
 243:	41 5c                	pop    r12
 245:	41 5d                	pop    r13
 247:	41 5e                	pop    r14
 249:	41 5f                	pop    r15
 24b:	5d                   	pop    rbp
 24c:	c3                   	ret
 24d:	0f 1f 00             	nop    DWORD PTR [rax]
 250:	41 8b 54 00 fc       	mov    edx,DWORD PTR [r8+rax*1-0x4]
 255:	41 8b 00             	mov    eax,DWORD PTR [r8]
 258:	48 c1 e0 20          	shl    rax,0x20
 25c:	48 09 c2             	or     rdx,rax
 25f:	e9 8a fe ff ff       	jmp    ee <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0xee>
 264:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 26b:	00 00 00 00 
 26f:	90                   	nop
 270:	4c 8b 77 10          	mov    r14,QWORD PTR [rdi+0x10]
 274:	48 8b 76 08          	mov    rsi,QWORD PTR [rsi+0x8]
 278:	49 8b 56 08          	mov    rdx,QWORD PTR [r14+0x8]
 27c:	49 8b 3e             	mov    rdi,QWORD PTR [r14]
 27f:	49 3b 14 24          	cmp    rdx,QWORD PTR [r12]
 283:	75 b4                	jne    239 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x239>
 285:	48 85 d2             	test   rdx,rdx
 288:	74 09                	je     293 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x293>
 28a:	e8 00 00 00 00       	call   28f <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x28f>
 28f:	85 c0                	test   eax,eax
 291:	75 a6                	jne    239 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x239>
 293:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 29a <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x29a>
 29a:	eb 9f                	jmp    23b <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x23b>
 29c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 2a0:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 2a7 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x2a7>
 2a7:	48 8b 34 02          	mov    rsi,QWORD PTR [rdx+rax*1]
 2ab:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 2b2:	f9 d5 79 
 2b5:	49 33 54 00 f8       	xor    rdx,QWORD PTR [r8+rax*1-0x8]
 2ba:	49 33 30             	xor    rsi,QWORD PTR [r8]
 2bd:	48 31 fe             	xor    rsi,rdi
 2c0:	c4 e2 cb f6 fe       	mulx   rdi,rsi,rsi
 2c5:	48 89 f8             	mov    rax,rdi
 2c8:	48 31 f0             	xor    rax,rsi
 2cb:	e9 39 fe ff ff       	jmp    109 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x109>
 2d0:	49 83 c1 10          	add    r9,0x10
 2d4:	4b 8d 0c 0f          	lea    rcx,[r15+r9*1]
 2d8:	c4 62 88 f5 f9       	bzhi   r15,rcx,r14
 2dd:	e9 67 fe ff ff       	jmp    149 <absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::iterator absl::lts_20260526::container_internal::raw_hash_set<absl::lts_20260526::container_internal::FlatHashMapPolicy<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >, unsigned int>>::find<std::basic_string_view<char, std::char_traits<char> > >(std::basic_string_view<char, std::char_traits<char> > const&)+0x149>

Disassembly of section .text.unlikely._ZNK7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressController14HandleStatusOrESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]>:
   0:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
   3:	40 f6 c7 01          	test   dil,0x1
   7:	75 28                	jne    31 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x31>
   9:	c5 f8 77             	vzeroupper
   c:	e8 00 00 00 00       	call   11 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x11>
  11:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
  16:	48 83 ff 01          	cmp    rdi,0x1
  1a:	75 08                	jne    24 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x24>
  1c:	4c 89 e7             	mov    rdi,r12
  1f:	e8 00 00 00 00       	call   24 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x24>
  24:	40 f6 c7 01          	test   dil,0x1
  28:	75 f2                	jne    1c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x1c>
  2a:	e8 00 00 00 00       	call   2f <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x2f>
  2f:	eb eb                	jmp    1c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x1c>
  31:	c5 f8 77             	vzeroupper
  34:	eb db                	jmp    11 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x11>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressController14HandleStatusOrESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 54                	push   r12
   a:	53                   	push   rbx
   b:	48 89 fb             	mov    rbx,rdi
   e:	48 81 ec b0 00 00 00 	sub    rsp,0xb0
  15:	48 85 d2             	test   rdx,rdx
  18:	0f 84 72 01 00 00    	je     190 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x190>
  1e:	48 89 c8             	mov    rax,rcx
  21:	48 8b 4e 08          	mov    rcx,QWORD PTR [rsi+0x8]
  25:	48 39 51 10          	cmp    QWORD PTR [rcx+0x10],rdx
  29:	0f 82 61 01 00 00    	jb     190 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x190>
  2f:	4c 8b 66 10          	mov    r12,QWORD PTR [rsi+0x10]
  33:	49 8b 0c 24          	mov    rcx,QWORD PTR [r12]
  37:	4c 8b 41 18          	mov    r8,QWORD PTR [rcx+0x18]
  3b:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x42>
  42:	49 39 c8             	cmp    r8,rcx
  45:	0f 85 e5 01 00 00    	jne    230 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x230>
  4b:	49 8b 74 24 10       	mov    rsi,QWORD PTR [r12+0x10]
  50:	48 8b 0e             	mov    rcx,QWORD PTR [rsi]
  53:	4c 8b 41 18          	mov    r8,QWORD PTR [rcx+0x18]
  57:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 5e <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x5e>
  5e:	49 39 c8             	cmp    r8,rcx
  61:	0f 85 d9 01 00 00    	jne    240 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x240>
  67:	48 8b 4e 08          	mov    rcx,QWORD PTR [rsi+0x8]
  6b:	48 8d 7c 24 60       	lea    rdi,[rsp+0x60]
  70:	48 89 d6             	mov    rsi,rdx
  73:	48 89 c2             	mov    rdx,rax
  76:	e8 00 00 00 00       	call   7b <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x7b>
  7b:	80 bc 24 a1 00 00 00 	cmp    BYTE PTR [rsp+0xa1],0x0
  82:	00 
  83:	0f 84 47 01 00 00    	je     1d0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1d0>
  89:	62 f1 fe 48 6f a4 24 	vmovdqu64 zmm4,ZMMWORD PTR [rsp+0x60]
  90:	60 00 00 00 
  94:	48 c7 44 24 10 01 00 	mov    QWORD PTR [rsp+0x10],0x1
  9b:	00 00 
  9d:	62 f1 fe 48 7f a4 24 	vmovdqu64 ZMMWORD PTR [rsp+0x18],zmm4
  a4:	18 00 00 00 
  a8:	c5 f8 77             	vzeroupper
  ab:	49 8b 4c 24 08       	mov    rcx,QWORD PTR [r12+0x8]
  b0:	0f b6 41 20          	movzx  eax,BYTE PTR [rcx+0x20]
  b4:	3c 01                	cmp    al,0x1
  b6:	0f 86 84 02 00 00    	jbe    340 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x340>
  bc:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
  c1:	44 0f b6 41 21       	movzx  r8d,BYTE PTR [rcx+0x21]
  c6:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
  cd:	f9 d5 79 
  d0:	48 8b 71 28          	mov    rsi,QWORD PTR [rcx+0x28]
  d4:	45 31 db             	xor    r11d,r11d
  d7:	4d 31 d0             	xor    r8,r10
  da:	0f 18 1e             	prefetcht2 BYTE PTR [rsi]
  dd:	c4 42 bb f6 c8       	mulx   r9,r8,r8
  e2:	4c 89 ca             	mov    rdx,r9
  e5:	4c 8b 49 30          	mov    r9,QWORD PTR [rcx+0x30]
  e9:	4c 31 c2             	xor    rdx,r8
  ec:	44 0f b6 c0          	movzx  r8d,al
  f0:	c4 e2 f8 f5 c2       	bzhi   rax,rdx,rax
  f5:	48 c1 ea 39          	shr    rdx,0x39
  f9:	62 f2 7d 08 7a c2    	vpbroadcastb xmm0,edx
  ff:	c5 fa 6f 0c 06       	vmovdqu xmm1,XMMWORD PTR [rsi+rax*1]
 104:	48 8d 14 40          	lea    rdx,[rax+rax*2]
 108:	41 0f 18 0c d1       	prefetcht0 BYTE PTR [r9+rdx*8]
 10d:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
 111:	c5 f9 d7 fa          	vpmovmskb edi,xmm2
 115:	85 ff                	test   edi,edi
 117:	0f 84 54 02 00 00    	je     371 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x371>
 11d:	f3 0f bc d7          	tzcnt  edx,edi
 121:	48 01 c2             	add    rdx,rax
 124:	c4 e2 b8 f5 d2       	bzhi   rdx,rdx,r8
 129:	48 8d 14 52          	lea    rdx,[rdx+rdx*2]
 12d:	4d 8d 24 d1          	lea    r12,[r9+rdx*8]
 131:	4d 39 14 24          	cmp    QWORD PTR [r12],r10
 135:	0f 85 2b 02 00 00    	jne    366 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x366>
 13b:	41 80 7c 24 08 00    	cmp    BYTE PTR [r12+0x8],0x0
 141:	0f 85 49 01 00 00    	jne    290 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x290>
 147:	48 8d 7c 24 60       	lea    rdi,[rsp+0x60]
 14c:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 153 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x153>
 153:	be 1e 00 00 00       	mov    esi,0x1e
 158:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 15f <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x15f>
 15f:	e8 00 00 00 00       	call   164 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x164>
 164:	48 8b 44 24 60       	mov    rax,QWORD PTR [rsp+0x60]
 169:	48 89 03             	mov    QWORD PTR [rbx],rax
 16c:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
 171:	48 83 ff 01          	cmp    rdi,0x1
 175:	74 3e                	je     1b5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1b5>
 177:	40 f6 c7 01          	test   dil,0x1
 17b:	75 38                	jne    1b5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1b5>
 17d:	e8 00 00 00 00       	call   182 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x182>
 182:	eb 31                	jmp    1b5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1b5>
 184:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 18b:	00 00 00 00 
 18f:	90                   	nop
 190:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 197 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x197>
 197:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 19e <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x19e>
 19e:	48 8d 7c 24 60       	lea    rdi,[rsp+0x60]
 1a3:	be 22 00 00 00       	mov    esi,0x22
 1a8:	e8 00 00 00 00       	call   1ad <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1ad>
 1ad:	48 8b 44 24 60       	mov    rax,QWORD PTR [rsp+0x60]
 1b2:	48 89 03             	mov    QWORD PTR [rbx],rax
 1b5:	48 81 c4 b0 00 00 00 	add    rsp,0xb0
 1bc:	48 89 d8             	mov    rax,rbx
 1bf:	5b                   	pop    rbx
 1c0:	41 5c                	pop    r12
 1c2:	5d                   	pop    rbp
 1c3:	c3                   	ret
 1c4:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1cb:	00 00 00 00 
 1cf:	90                   	nop
 1d0:	80 bc 24 a0 00 00 00 	cmp    BYTE PTR [rsp+0xa0],0x7
 1d7:	07 
 1d8:	48 8d 7c 24 08       	lea    rdi,[rsp+0x8]
 1dd:	0f 84 7d 00 00 00    	je     260 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x260>
 1e3:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 1ea <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1ea>
 1ea:	be 22 00 00 00       	mov    esi,0x22
 1ef:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 1f6 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1f6>
 1f6:	e8 00 00 00 00       	call   1fb <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1fb>
 1fb:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 200:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 205:	48 89 03             	mov    QWORD PTR [rbx],rax
 208:	a8 01                	test   al,0x1
 20a:	75 a9                	jne    1b5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1b5>
 20c:	f0 ff 00             	lock inc DWORD PTR [rax]
 20f:	48 83 3b 01          	cmp    QWORD PTR [rbx],0x1
 213:	0f 85 53 ff ff ff    	jne    16c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x16c>
 219:	48 89 df             	mov    rdi,rbx
 21c:	e8 00 00 00 00       	call   221 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x221>
 221:	e9 46 ff ff ff       	jmp    16c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x16c>
 226:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 22d:	00 00 00 
 230:	48 89 c1             	mov    rcx,rax
 233:	4c 89 e6             	mov    rsi,r12
 236:	41 ff d0             	call   r8
 239:	e9 77 ff ff ff       	jmp    1b5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1b5>
 23e:	66 90                	xchg   ax,ax
 240:	48 89 c1             	mov    rcx,rax
 243:	48 8d 7c 24 10       	lea    rdi,[rsp+0x10]
 248:	41 ff d0             	call   r8
 24b:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 250:	48 83 f8 01          	cmp    rax,0x1
 254:	75 af                	jne    205 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x205>
 256:	e9 50 fe ff ff       	jmp    ab <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xab>
 25b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 260:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 267 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x267>
 267:	be 1e 00 00 00       	mov    esi,0x1e
 26c:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 273 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x273>
 273:	e8 00 00 00 00       	call   278 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x278>
 278:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 27d:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 282:	e9 7e ff ff ff       	jmp    205 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x205>
 287:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
 28e:	00 00 
 290:	48 8d 79 50          	lea    rdi,[rcx+0x50]
 294:	48 8d 74 24 38       	lea    rsi,[rsp+0x38]
 299:	e8 00 00 00 00       	call   29e <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x29e>
 29e:	48 89 d7             	mov    rdi,rdx
 2a1:	48 89 c2             	mov    rdx,rax
 2a4:	31 c0                	xor    eax,eax
 2a6:	48 85 d2             	test   rdx,rdx
 2a9:	74 03                	je     2ae <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2ae>
 2ab:	8b 47 20             	mov    eax,DWORD PTR [rdi+0x20]
 2ae:	48 8b 54 24 28       	mov    rdx,QWORD PTR [rsp+0x28]
 2b3:	c4 c1 79 6e 5c 24 10 	vmovd  xmm3,DWORD PTR [r12+0x10]
 2ba:	c5 fa 6f 6c 24 18    	vmovdqu xmm5,XMMWORD PTR [rsp+0x18]
 2c0:	48 c7 03 01 00 00 00 	mov    QWORD PTR [rbx],0x1
 2c7:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
 2cc:	48 89 54 24 70       	mov    QWORD PTR [rsp+0x70],rdx
 2d1:	8b 54 24 30          	mov    edx,DWORD PTR [rsp+0x30]
 2d5:	c4 e3 61 22 c0 01    	vpinsrd xmm0,xmm3,eax,0x1
 2db:	c5 f9 7f 6c 24 60    	vmovdqa XMMWORD PTR [rsp+0x60],xmm5
 2e1:	48 8b 44 24 50       	mov    rax,QWORD PTR [rsp+0x50]
 2e6:	c5 f9 d6 44 24 7c    	vmovq  QWORD PTR [rsp+0x7c],xmm0
 2ec:	89 54 24 78          	mov    DWORD PTR [rsp+0x78],edx
 2f0:	48 8b 54 24 38       	mov    rdx,QWORD PTR [rsp+0x38]
 2f5:	48 89 84 24 a0 00 00 	mov    QWORD PTR [rsp+0xa0],rax
 2fc:	00 
 2fd:	48 89 43 48          	mov    QWORD PTR [rbx+0x48],rax
 301:	48 89 94 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdx
 308:	00 
 309:	48 8b 54 24 40       	mov    rdx,QWORD PTR [rsp+0x40]
 30e:	48 89 94 24 90 00 00 	mov    QWORD PTR [rsp+0x90],rdx
 315:	00 
 316:	48 8b 54 24 48       	mov    rdx,QWORD PTR [rsp+0x48]
 31b:	48 89 94 24 98 00 00 	mov    QWORD PTR [rsp+0x98],rdx
 322:	00 
 323:	62 f1 fe 48 6f b4 24 	vmovdqu64 zmm6,ZMMWORD PTR [rsp+0x60]
 32a:	60 00 00 00 
 32e:	62 f1 fe 48 7f b3 08 	vmovdqu64 ZMMWORD PTR [rbx+0x8],zmm6
 335:	00 00 00 
 338:	c5 f8 77             	vzeroupper
 33b:	e9 31 fe ff ff       	jmp    171 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x171>
 340:	48 8b 41 20          	mov    rax,QWORD PTR [rcx+0x20]
 344:	48 c1 e8 11          	shr    rax,0x11
 348:	0f 84 f9 fd ff ff    	je     147 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x147>
 34e:	4c 8b 61 30          	mov    r12,QWORD PTR [rcx+0x30]
 352:	48 8b 44 24 20       	mov    rax,QWORD PTR [rsp+0x20]
 357:	49 39 04 24          	cmp    QWORD PTR [r12],rax
 35b:	0f 84 da fd ff ff    	je     13b <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x13b>
 361:	e9 e1 fd ff ff       	jmp    147 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x147>
 366:	c4 e2 40 f3 cf       	blsr   edi,edi
 36b:	0f 85 ac fd ff ff    	jne    11d <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x11d>
 371:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 376:	c5 f9 d7 d1          	vpmovmskb edx,xmm1
 37a:	85 d2                	test   edx,edx
 37c:	0f 85 c5 fd ff ff    	jne    147 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x147>
 382:	49 83 c3 10          	add    r11,0x10
 386:	4c 01 d8             	add    rax,r11
 389:	c4 e2 b8 f5 c0       	bzhi   rax,rax,r8
 38e:	e9 6c fd ff ff       	jmp    ff <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xff>
 393:	f3 0f 1e fa          	endbr64
 397:	49 89 c4             	mov    r12,rax
 39a:	c5 f8 77             	vzeroupper
 39d:	e9 00 00 00 00       	jmp    3a2 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x3a2>
 3a2:	f3 0f 1e fa          	endbr64
 3a6:	49 89 c4             	mov    r12,rax
 3a9:	e9 00 00 00 00       	jmp    3ae <.LC8+0x39b>

Disassembly of section .text.unlikely._ZNK7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCase13IngestOrThrowESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]>:
   0:	bf 18 00 00 00       	mov    edi,0x18
   5:	e8 00 00 00 00       	call   a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xa>
   a:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 11 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x11>
  11:	48 89 c7             	mov    rdi,rax
  14:	48 89 c3             	mov    rbx,rax
  17:	e8 00 00 00 00       	call   1c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x1c>
  1c:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 23 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x23>
  23:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 2a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x2a>
  2a:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 31 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x31>
  31:	48 89 df             	mov    rdi,rbx
  34:	48 89 03             	mov    QWORD PTR [rbx],rax
  37:	c6 43 10 07          	mov    BYTE PTR [rbx+0x10],0x7
  3b:	e8 00 00 00 00       	call   40 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x40>
  40:	bf 18 00 00 00       	mov    edi,0x18
  45:	e8 00 00 00 00       	call   4a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x4a>
  4a:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 51 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x51>
  51:	44 0f b6 a4 24 80 00 	movzx  r12d,BYTE PTR [rsp+0x80]
  58:	00 00 
  5a:	48 89 c7             	mov    rdi,rax
  5d:	48 89 c3             	mov    rbx,rax
  60:	e8 00 00 00 00       	call   65 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x65>
  65:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 6c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x6c>
  6c:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 73 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x73>
  73:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 7a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x7a>
  7a:	48 89 df             	mov    rdi,rbx
  7d:	48 89 03             	mov    QWORD PTR [rbx],rax
  80:	44 88 63 10          	mov    BYTE PTR [rbx+0x10],r12b
  84:	e8 00 00 00 00       	call   89 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x89>
  89:	f3 0f 1e fa          	endbr64
  8d:	49 89 c4             	mov    r12,rax
  90:	48 89 df             	mov    rdi,rbx
  93:	c5 f8 77             	vzeroupper
  96:	e8 00 00 00 00       	call   9b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x9b>
  9b:	4c 89 e7             	mov    rdi,r12
  9e:	e8 00 00 00 00       	call   a3 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xa3>
  a3:	f3 0f 1e fa          	endbr64
  a7:	49 89 c4             	mov    r12,rax
  aa:	48 89 df             	mov    rdi,rbx
  ad:	c5 f8 77             	vzeroupper
  b0:	e8 00 00 00 00       	call   b5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xb5>
  b5:	4c 89 e7             	mov    rdi,r12
  b8:	e8 00 00 00 00       	call   bd <.LC8+0xaa>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCase13IngestOrThrowESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 54                	push   r12
   a:	49 89 f4             	mov    r12,rsi
   d:	53                   	push   rbx
   e:	48 81 ec 90 00 00 00 	sub    rsp,0x90
  15:	49 8b 44 24 10       	mov    rax,QWORD PTR [r12+0x10]
  1a:	48 89 d6             	mov    rsi,rdx
  1d:	48 89 fb             	mov    rbx,rdi
  20:	48 8b 10             	mov    rdx,QWORD PTR [rax]
  23:	4c 8b 42 10          	mov    r8,QWORD PTR [rdx+0x10]
  27:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 2e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2e>
  2e:	49 39 d0             	cmp    r8,rdx
  31:	0f 85 99 01 00 00    	jne    1d0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1d0>
  37:	48 8b 40 08          	mov    rax,QWORD PTR [rax+0x8]
  3b:	48 89 ca             	mov    rdx,rcx
  3e:	48 8d 7c 24 40       	lea    rdi,[rsp+0x40]
  43:	48 89 c1             	mov    rcx,rax
  46:	e8 00 00 00 00       	call   4b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x4b>
  4b:	80 bc 24 81 00 00 00 	cmp    BYTE PTR [rsp+0x81],0x0
  52:	00 
  53:	0f 84 00 00 00 00    	je     59 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x59>
  59:	62 f1 fe 48 6f 74 24 	vmovdqu64 zmm6,ZMMWORD PTR [rsp+0x40]
  60:	01 
  61:	62 f1 fe 48 7f 34 24 	vmovdqu64 ZMMWORD PTR [rsp],zmm6
  68:	c5 f8 77             	vzeroupper
  6b:	49 8b 4c 24 08       	mov    rcx,QWORD PTR [r12+0x8]
  70:	0f b6 41 20          	movzx  eax,BYTE PTR [rcx+0x20]
  74:	3c 01                	cmp    al,0x1
  76:	0f 86 24 01 00 00    	jbe    1a0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1a0>
  7c:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
  81:	44 0f b6 41 21       	movzx  r8d,BYTE PTR [rcx+0x21]
  86:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
  8d:	f9 d5 79 
  90:	48 8b 71 28          	mov    rsi,QWORD PTR [rcx+0x28]
  94:	45 31 db             	xor    r11d,r11d
  97:	4d 31 d0             	xor    r8,r10
  9a:	0f 18 1e             	prefetcht2 BYTE PTR [rsi]
  9d:	c4 42 bb f6 c8       	mulx   r9,r8,r8
  a2:	4c 89 ca             	mov    rdx,r9
  a5:	4c 8b 49 30          	mov    r9,QWORD PTR [rcx+0x30]
  a9:	4c 31 c2             	xor    rdx,r8
  ac:	44 0f b6 c0          	movzx  r8d,al
  b0:	c4 e2 f8 f5 c2       	bzhi   rax,rdx,rax
  b5:	48 c1 ea 39          	shr    rdx,0x39
  b9:	62 f2 7d 08 7a c2    	vpbroadcastb xmm0,edx
  bf:	c5 fa 6f 0c 06       	vmovdqu xmm1,XMMWORD PTR [rsi+rax*1]
  c4:	48 8d 14 40          	lea    rdx,[rax+rax*2]
  c8:	41 0f 18 0c d1       	prefetcht0 BYTE PTR [r9+rdx*8]
  cd:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
  d1:	c5 f9 d7 fa          	vpmovmskb edi,xmm2
  d5:	85 ff                	test   edi,edi
  d7:	0f 84 23 01 00 00    	je     200 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x200>
  dd:	f3 0f bc d7          	tzcnt  edx,edi
  e1:	48 01 c2             	add    rdx,rax
  e4:	c4 e2 b8 f5 d2       	bzhi   rdx,rdx,r8
  e9:	48 8d 14 52          	lea    rdx,[rdx+rdx*2]
  ed:	4d 8d 24 d1          	lea    r12,[r9+rdx*8]
  f1:	4d 39 14 24          	cmp    QWORD PTR [r12],r10
  f5:	0f 85 f5 00 00 00    	jne    1f0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1f0>
  fb:	41 80 7c 24 08 00    	cmp    BYTE PTR [r12+0x8],0x0
 101:	0f 84 00 00 00 00    	je     107 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x107>
 107:	48 8d 79 50          	lea    rdi,[rcx+0x50]
 10b:	48 8d 74 24 20       	lea    rsi,[rsp+0x20]
 110:	e8 00 00 00 00       	call   115 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x115>
 115:	48 89 d7             	mov    rdi,rdx
 118:	48 89 c2             	mov    rdx,rax
 11b:	31 c0                	xor    eax,eax
 11d:	48 85 d2             	test   rdx,rdx
 120:	74 03                	je     125 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x125>
 122:	8b 47 20             	mov    eax,DWORD PTR [rdi+0x20]
 125:	c4 c1 79 6e 5c 24 10 	vmovd  xmm3,DWORD PTR [r12+0x10]
 12c:	c5 f9 6f 24 24       	vmovdqa xmm4,XMMWORD PTR [rsp]
 131:	c4 e3 61 22 c0 01    	vpinsrd xmm0,xmm3,eax,0x1
 137:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 13c:	c5 f9 7f 64 24 40    	vmovdqa XMMWORD PTR [rsp+0x40],xmm4
 142:	c5 f9 d6 44 24 5c    	vmovq  QWORD PTR [rsp+0x5c],xmm0
 148:	48 89 44 24 50       	mov    QWORD PTR [rsp+0x50],rax
 14d:	8b 44 24 18          	mov    eax,DWORD PTR [rsp+0x18]
 151:	89 44 24 58          	mov    DWORD PTR [rsp+0x58],eax
 155:	48 8b 44 24 20       	mov    rax,QWORD PTR [rsp+0x20]
 15a:	48 89 44 24 68       	mov    QWORD PTR [rsp+0x68],rax
 15f:	48 8b 44 24 28       	mov    rax,QWORD PTR [rsp+0x28]
 164:	48 89 44 24 70       	mov    QWORD PTR [rsp+0x70],rax
 169:	48 8b 44 24 30       	mov    rax,QWORD PTR [rsp+0x30]
 16e:	48 89 44 24 78       	mov    QWORD PTR [rsp+0x78],rax
 173:	62 f1 fe 48 6f 6c 24 	vmovdqu64 zmm5,ZMMWORD PTR [rsp+0x40]
 17a:	01 
 17b:	48 8b 44 24 38       	mov    rax,QWORD PTR [rsp+0x38]
 180:	48 89 43 40          	mov    QWORD PTR [rbx+0x40],rax
 184:	48 89 d8             	mov    rax,rbx
 187:	62 f1 fe 48 7f 2b    	vmovdqu64 ZMMWORD PTR [rbx],zmm5
 18d:	c5 f8 77             	vzeroupper
 190:	48 81 c4 90 00 00 00 	add    rsp,0x90
 197:	5b                   	pop    rbx
 198:	41 5c                	pop    r12
 19a:	5d                   	pop    rbp
 19b:	c3                   	ret
 19c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 1a0:	48 8b 41 20          	mov    rax,QWORD PTR [rcx+0x20]
 1a4:	48 c1 e8 11          	shr    rax,0x11
 1a8:	0f 84 00 00 00 00    	je     1ae <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1ae>
 1ae:	4c 8b 61 30          	mov    r12,QWORD PTR [rcx+0x30]
 1b2:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 1b7:	49 39 04 24          	cmp    QWORD PTR [r12],rax
 1bb:	0f 85 00 00 00 00    	jne    1c1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1c1>
 1c1:	e9 35 ff ff ff       	jmp    fb <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xfb>
 1c6:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 1cd:	00 00 00 
 1d0:	48 89 f2             	mov    rdx,rsi
 1d3:	48 89 e7             	mov    rdi,rsp
 1d6:	48 89 c6             	mov    rsi,rax
 1d9:	41 ff d0             	call   r8
 1dc:	e9 8a fe ff ff       	jmp    6b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x6b>
 1e1:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1e8:	00 00 00 00 
 1ec:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 1f0:	c4 e2 40 f3 cf       	blsr   edi,edi
 1f5:	0f 85 e2 fe ff ff    	jne    dd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xdd>
 1fb:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 200:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 205:	c5 f9 d7 d1          	vpmovmskb edx,xmm1
 209:	85 d2                	test   edx,edx
 20b:	0f 85 00 00 00 00    	jne    211 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x211>
 211:	49 83 c3 10          	add    r11,0x10
 215:	4c 01 d8             	add    rax,r11
 218:	c4 e2 b8 f5 c0       	bzhi   rax,rax,r8
 21d:	e9 9d fe ff ff       	jmp    bf <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xbf>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCase11IngestBatchESt4spanIKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEELm18446744073709551615EERNS0_17WireIngestSummaryE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	48 81 ec b8 00 00 00 	sub    rsp,0xb8
  18:	48 8b 47 08          	mov    rax,QWORD PTR [rdi+0x8]
  1c:	48 c1 e2 05          	shl    rdx,0x5
  20:	4c 8d 34 16          	lea    r14,[rsi+rdx*1]
  24:	4c 8b 78 10          	mov    r15,QWORD PTR [rax+0x10]
  28:	4c 39 f6             	cmp    rsi,r14
  2b:	0f 84 8d 00 00 00    	je     be <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xbe>
  31:	49 89 fd             	mov    r13,rdi
  34:	48 89 f3             	mov    rbx,rsi
  37:	49 89 cc             	mov    r12,rcx
  3a:	eb 17                	jmp    53 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x53>
  3c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
  40:	49 ff 44 24 08       	inc    QWORD PTR [r12+0x8]
  45:	49 ff 44 24 30       	inc    QWORD PTR [r12+0x30]
  4a:	48 83 c3 20          	add    rbx,0x20
  4e:	49 39 de             	cmp    r14,rbx
  51:	74 6b                	je     be <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xbe>
  53:	48 8b 73 08          	mov    rsi,QWORD PTR [rbx+0x8]
  57:	48 8d 46 ff          	lea    rax,[rsi-0x1]
  5b:	4c 39 f8             	cmp    rax,r15
  5e:	73 e0                	jae    40 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x40>
  60:	49 8b 45 10          	mov    rax,QWORD PTR [r13+0x10]
  64:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  67:	48 8b 10             	mov    rdx,QWORD PTR [rax]
  6a:	4c 8b 42 20          	mov    r8,QWORD PTR [rdx+0x20]
  6e:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 75 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x75>
  75:	49 39 d0             	cmp    r8,rdx
  78:	0f 85 62 01 00 00    	jne    1e0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x1e0>
  7e:	48 8b 48 08          	mov    rcx,QWORD PTR [rax+0x8]
  82:	4c 8d 85 30 ff ff ff 	lea    r8,[rbp-0xd0]
  89:	48 89 fa             	mov    rdx,rdi
  8c:	4c 89 c7             	mov    rdi,r8
  8f:	e8 00 00 00 00       	call   94 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x94>
  94:	80 bd 71 ff ff ff 00 	cmp    BYTE PTR [rbp-0x8f],0x0
  9b:	75 33                	jne    d0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xd0>
  9d:	0f b6 85 70 ff ff ff 	movzx  eax,BYTE PTR [rbp-0x90]
  a4:	88 45 c8             	mov    BYTE PTR [rbp-0x38],al
  a7:	0f b6 45 c8          	movzx  eax,BYTE PTR [rbp-0x38]
  ab:	48 83 c3 20          	add    rbx,0x20
  af:	49 ff 44 24 08       	inc    QWORD PTR [r12+0x8]
  b4:	49 ff 44 c4 28       	inc    QWORD PTR [r12+rax*8+0x28]
  b9:	49 39 de             	cmp    r14,rbx
  bc:	75 95                	jne    53 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x53>
  be:	48 81 c4 b8 00 00 00 	add    rsp,0xb8
  c5:	5b                   	pop    rbx
  c6:	41 5c                	pop    r12
  c8:	41 5d                	pop    r13
  ca:	41 5e                	pop    r14
  cc:	41 5f                	pop    r15
  ce:	5d                   	pop    rbp
  cf:	c3                   	ret
  d0:	49 8b 45 08          	mov    rax,QWORD PTR [r13+0x8]
  d4:	44 0f b6 50 20       	movzx  r10d,BYTE PTR [rax+0x20]
  d9:	41 80 fa 01          	cmp    r10b,0x1
  dd:	0f 86 1d 01 00 00    	jbe    200 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x200>
  e3:	4c 8b 9d 38 ff ff ff 	mov    r11,QWORD PTR [rbp-0xc8]
  ea:	0f b6 70 21          	movzx  esi,BYTE PTR [rax+0x21]
  ee:	48 b9 f5 8c 1e de e0 	movabs rcx,0x79d5f9e0de1e8cf5
  f5:	f9 d5 79 
  f8:	4c 8b 40 28          	mov    r8,QWORD PTR [rax+0x28]
  fc:	45 0f b6 ca          	movzx  r9d,r10b
 100:	4c 31 de             	xor    rsi,r11
 103:	41 0f 18 18          	prefetcht2 BYTE PTR [r8]
 107:	48 89 f2             	mov    rdx,rsi
 10a:	c4 e2 cb f6 f9       	mulx   rdi,rsi,rcx
 10f:	48 89 f9             	mov    rcx,rdi
 112:	31 ff                	xor    edi,edi
 114:	48 31 f1             	xor    rcx,rsi
 117:	c4 e2 a8 f5 d1       	bzhi   rdx,rcx,r10
 11c:	4c 8b 50 30          	mov    r10,QWORD PTR [rax+0x30]
 120:	48 c1 e9 39          	shr    rcx,0x39
 124:	62 f2 7d 08 7a c1    	vpbroadcastb xmm0,ecx
 12a:	c4 c1 7a 6f 1c 10    	vmovdqu xmm3,XMMWORD PTR [r8+rdx*1]
 130:	48 8d 0c 52          	lea    rcx,[rdx+rdx*2]
 134:	41 0f 18 0c ca       	prefetcht0 BYTE PTR [r10+rcx*8]
 139:	c5 f9 74 e3          	vpcmpeqb xmm4,xmm0,xmm3
 13d:	c5 f9 d7 f4          	vpmovmskb esi,xmm4
 141:	85 f6                	test   esi,esi
 143:	0f 84 e9 00 00 00    	je     232 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x232>
 149:	f3 0f bc ce          	tzcnt  ecx,esi
 14d:	48 01 d1             	add    rcx,rdx
 150:	c4 e2 b0 f5 c9       	bzhi   rcx,rcx,r9
 155:	48 8d 0c 49          	lea    rcx,[rcx+rcx*2]
 159:	49 8d 0c ca          	lea    rcx,[r10+rcx*8]
 15d:	4c 3b 19             	cmp    r11,QWORD PTR [rcx]
 160:	0f 85 c1 00 00 00    	jne    227 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x227>
 166:	80 79 08 00          	cmp    BYTE PTR [rcx+0x8],0x0
 16a:	75 14                	jne    180 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x180>
 16c:	c6 45 c8 07          	mov    BYTE PTR [rbp-0x38],0x7
 170:	e9 32 ff ff ff       	jmp    a7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xa7>
 175:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 17c:	00 00 00 00 
 180:	48 8d b5 50 ff ff ff 	lea    rsi,[rbp-0xb0]
 187:	48 8d 78 50          	lea    rdi,[rax+0x50]
 18b:	48 89 8d 28 ff ff ff 	mov    QWORD PTR [rbp-0xd8],rcx
 192:	e8 00 00 00 00       	call   197 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x197>
 197:	48 8b 8d 28 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xd8]
 19e:	c4 e2 79 35 85 40 ff 	vpmovzxdq xmm0,QWORD PTR [rbp-0xc0]
 1a5:	ff ff 
 1a7:	c4 c1 79 d4 44 24 18 	vpaddq xmm0,xmm0,XMMWORD PTR [r12+0x18]
 1ae:	8b 41 10             	mov    eax,DWORD PTR [rcx+0x10]
 1b1:	49 ff 04 24          	inc    QWORD PTR [r12]
 1b5:	c4 c1 7a 7f 44 24 18 	vmovdqu XMMWORD PTR [r12+0x18],xmm0
 1bc:	3d 10 27 00 00       	cmp    eax,0x2710
 1c1:	0f 86 83 fe ff ff    	jbe    4a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x4a>
 1c7:	49 ff 44 24 10       	inc    QWORD PTR [r12+0x10]
 1cc:	e9 79 fe ff ff       	jmp    4a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x4a>
 1d1:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1d8:	00 00 00 00 
 1dc:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 1e0:	4c 8d 8d 30 ff ff ff 	lea    r9,[rbp-0xd0]
 1e7:	48 89 f2             	mov    rdx,rsi
 1ea:	48 89 f9             	mov    rcx,rdi
 1ed:	48 89 c6             	mov    rsi,rax
 1f0:	4c 89 cf             	mov    rdi,r9
 1f3:	41 ff d0             	call   r8
 1f6:	e9 99 fe ff ff       	jmp    94 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x94>
 1fb:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 200:	48 8b 50 20          	mov    rdx,QWORD PTR [rax+0x20]
 204:	48 c1 ea 11          	shr    rdx,0x11
 208:	0f 84 5e ff ff ff    	je     16c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x16c>
 20e:	48 8b 48 30          	mov    rcx,QWORD PTR [rax+0x30]
 212:	48 8b bd 38 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc8]
 219:	48 39 39             	cmp    QWORD PTR [rcx],rdi
 21c:	0f 84 44 ff ff ff    	je     166 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x166>
 222:	e9 45 ff ff ff       	jmp    16c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x16c>
 227:	c4 e2 48 f3 ce       	blsr   esi,esi
 22c:	0f 85 17 ff ff ff    	jne    149 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x149>
 232:	c4 e2 61 08 db       	vpsignb xmm3,xmm3,xmm3
 237:	c5 f9 d7 cb          	vpmovmskb ecx,xmm3
 23b:	85 c9                	test   ecx,ecx
 23d:	0f 85 29 ff ff ff    	jne    16c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x16c>
 243:	48 83 c7 10          	add    rdi,0x10
 247:	48 01 fa             	add    rdx,rdi
 24a:	c4 e2 b0 f5 d2       	bzhi   rdx,rdx,r9
 24f:	e9 d6 fe ff ff       	jmp    12a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x12a>

Disassembly of section .text.unlikely._ZNK7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressController13HandleOrThrowESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]>:
   0:	bf 18 00 00 00       	mov    edi,0x18
   5:	e8 00 00 00 00       	call   a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xa>
   a:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 11 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x11>
  11:	48 89 c7             	mov    rdi,rax
  14:	48 89 c3             	mov    rbx,rax
  17:	e8 00 00 00 00       	call   1c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x1c>
  1c:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 23 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x23>
  23:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 2a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x2a>
  2a:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 31 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x31>
  31:	48 89 df             	mov    rdi,rbx
  34:	48 89 03             	mov    QWORD PTR [rbx],rax
  37:	c6 43 10 01          	mov    BYTE PTR [rbx+0x10],0x1
  3b:	e8 00 00 00 00       	call   40 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x40>
  40:	bf 18 00 00 00       	mov    edi,0x18
  45:	e8 00 00 00 00       	call   4a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x4a>
  4a:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 51 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x51>
  51:	44 0f b6 a4 24 80 00 	movzx  r12d,BYTE PTR [rsp+0x80]
  58:	00 00 
  5a:	48 89 c7             	mov    rdi,rax
  5d:	48 89 c3             	mov    rbx,rax
  60:	e8 00 00 00 00       	call   65 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x65>
  65:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # 6c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x6c>
  6c:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 73 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x73>
  73:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 7a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x7a>
  7a:	48 89 df             	mov    rdi,rbx
  7d:	48 89 03             	mov    QWORD PTR [rbx],rax
  80:	44 88 63 10          	mov    BYTE PTR [rbx+0x10],r12b
  84:	e8 00 00 00 00       	call   89 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x89>
  89:	bf 18 00 00 00       	mov    edi,0x18
  8e:	e8 00 00 00 00       	call   93 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x93>
  93:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # 9a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x9a>
  9a:	48 89 c7             	mov    rdi,rax
  9d:	48 89 c3             	mov    rbx,rax
  a0:	e8 00 00 00 00       	call   a5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xa5>
  a5:	48 8d 05 00 00 00 00 	lea    rax,[rip+0x0]        # ac <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xac>
  ac:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # b3 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xb3>
  b3:	48 8d 35 00 00 00 00 	lea    rsi,[rip+0x0]        # ba <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xba>
  ba:	48 89 df             	mov    rdi,rbx
  bd:	48 89 03             	mov    QWORD PTR [rbx],rax
  c0:	c6 43 10 07          	mov    BYTE PTR [rbx+0x10],0x7
  c4:	e8 00 00 00 00       	call   c9 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xc9>
  c9:	f3 0f 1e fa          	endbr64
  cd:	49 89 c4             	mov    r12,rax
  d0:	48 89 df             	mov    rdi,rbx
  d3:	c5 f8 77             	vzeroupper
  d6:	e8 00 00 00 00       	call   db <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xdb>
  db:	4c 89 e7             	mov    rdi,r12
  de:	e8 00 00 00 00       	call   e3 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xe3>
  e3:	f3 0f 1e fa          	endbr64
  e7:	49 89 c4             	mov    r12,rax
  ea:	48 89 df             	mov    rdi,rbx
  ed:	c5 f8 77             	vzeroupper
  f0:	e8 00 00 00 00       	call   f5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xf5>
  f5:	4c 89 e7             	mov    rdi,r12
  f8:	e8 00 00 00 00       	call   fd <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0xfd>
  fd:	f3 0f 1e fa          	endbr64
 101:	49 89 c4             	mov    r12,rax
 104:	48 89 df             	mov    rdi,rbx
 107:	c5 f8 77             	vzeroupper
 10a:	e8 00 00 00 00       	call   10f <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x10f>
 10f:	4c 89 e7             	mov    rdi,r12
 112:	e8 00 00 00 00       	call   117 <.LC8+0x104>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressController13HandleOrThrowESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 54                	push   r12
   a:	53                   	push   rbx
   b:	48 81 ec 90 00 00 00 	sub    rsp,0x90
  12:	48 85 d2             	test   rdx,rdx
  15:	0f 84 00 00 00 00    	je     1b <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1b>
  1b:	48 89 f0             	mov    rax,rsi
  1e:	48 89 d6             	mov    rsi,rdx
  21:	48 8b 50 08          	mov    rdx,QWORD PTR [rax+0x8]
  25:	48 39 72 10          	cmp    QWORD PTR [rdx+0x10],rsi
  29:	0f 82 00 00 00 00    	jb     2f <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x2f>
  2f:	4c 8b 60 10          	mov    r12,QWORD PTR [rax+0x10]
  33:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 3a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x3a>
  3a:	48 89 fb             	mov    rbx,rdi
  3d:	48 89 cf             	mov    rdi,rcx
  40:	49 8b 04 24          	mov    rax,QWORD PTR [r12]
  44:	48 8b 40 10          	mov    rax,QWORD PTR [rax+0x10]
  48:	48 39 d0             	cmp    rax,rdx
  4b:	0f 85 bf 01 00 00    	jne    210 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x210>
  51:	49 8b 44 24 10       	mov    rax,QWORD PTR [r12+0x10]
  56:	48 8b 10             	mov    rdx,QWORD PTR [rax]
  59:	4c 8b 42 10          	mov    r8,QWORD PTR [rdx+0x10]
  5d:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 64 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x64>
  64:	49 39 d0             	cmp    r8,rdx
  67:	0f 85 c3 01 00 00    	jne    230 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x230>
  6d:	48 8b 48 08          	mov    rcx,QWORD PTR [rax+0x8]
  71:	4c 8d 44 24 40       	lea    r8,[rsp+0x40]
  76:	48 89 fa             	mov    rdx,rdi
  79:	4c 89 c7             	mov    rdi,r8
  7c:	e8 00 00 00 00       	call   81 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x81>
  81:	80 bc 24 81 00 00 00 	cmp    BYTE PTR [rsp+0x81],0x0
  88:	00 
  89:	0f 84 00 00 00 00    	je     8f <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x8f>
  8f:	62 f1 fe 48 6f 74 24 	vmovdqu64 zmm6,ZMMWORD PTR [rsp+0x40]
  96:	01 
  97:	62 f1 fe 48 7f 34 24 	vmovdqu64 ZMMWORD PTR [rsp],zmm6
  9e:	c5 f8 77             	vzeroupper
  a1:	49 8b 4c 24 08       	mov    rcx,QWORD PTR [r12+0x8]
  a6:	0f b6 41 20          	movzx  eax,BYTE PTR [rcx+0x20]
  aa:	3c 01                	cmp    al,0x1
  ac:	0f 86 2e 01 00 00    	jbe    1e0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1e0>
  b2:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
  b7:	44 0f b6 41 21       	movzx  r8d,BYTE PTR [rcx+0x21]
  bc:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
  c3:	f9 d5 79 
  c6:	48 8b 71 28          	mov    rsi,QWORD PTR [rcx+0x28]
  ca:	45 31 db             	xor    r11d,r11d
  cd:	4d 31 d0             	xor    r8,r10
  d0:	0f 18 1e             	prefetcht2 BYTE PTR [rsi]
  d3:	c4 42 bb f6 c8       	mulx   r9,r8,r8
  d8:	4c 89 ca             	mov    rdx,r9
  db:	4c 8b 49 30          	mov    r9,QWORD PTR [rcx+0x30]
  df:	4c 31 c2             	xor    rdx,r8
  e2:	44 0f b6 c0          	movzx  r8d,al
  e6:	c4 e2 f8 f5 c2       	bzhi   rax,rdx,rax
  eb:	48 c1 ea 39          	shr    rdx,0x39
  ef:	62 f2 7d 08 7a c2    	vpbroadcastb xmm0,edx
  f5:	c5 fa 6f 0c 06       	vmovdqu xmm1,XMMWORD PTR [rsi+rax*1]
  fa:	48 8d 14 40          	lea    rdx,[rax+rax*2]
  fe:	41 0f 18 0c d1       	prefetcht0 BYTE PTR [r9+rdx*8]
 103:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
 107:	c5 f9 d7 fa          	vpmovmskb edi,xmm2
 10b:	85 ff                	test   edi,edi
 10d:	0f 84 4d 01 00 00    	je     260 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x260>
 113:	f3 0f bc d7          	tzcnt  edx,edi
 117:	48 01 c2             	add    rdx,rax
 11a:	c4 e2 b8 f5 d2       	bzhi   rdx,rdx,r8
 11f:	48 8d 14 52          	lea    rdx,[rdx+rdx*2]
 123:	4d 8d 24 d1          	lea    r12,[r9+rdx*8]
 127:	4d 39 14 24          	cmp    QWORD PTR [r12],r10
 12b:	0f 85 1f 01 00 00    	jne    250 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x250>
 131:	41 80 7c 24 08 00    	cmp    BYTE PTR [r12+0x8],0x0
 137:	0f 84 00 00 00 00    	je     13d <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x13d>
 13d:	48 8d 79 50          	lea    rdi,[rcx+0x50]
 141:	48 8d 74 24 20       	lea    rsi,[rsp+0x20]
 146:	e8 00 00 00 00       	call   14b <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x14b>
 14b:	48 89 d7             	mov    rdi,rdx
 14e:	48 89 c2             	mov    rdx,rax
 151:	31 c0                	xor    eax,eax
 153:	48 85 d2             	test   rdx,rdx
 156:	74 03                	je     15b <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x15b>
 158:	8b 47 20             	mov    eax,DWORD PTR [rdi+0x20]
 15b:	c4 c1 79 6e 5c 24 10 	vmovd  xmm3,DWORD PTR [r12+0x10]
 162:	c5 f9 6f 24 24       	vmovdqa xmm4,XMMWORD PTR [rsp]
 167:	c4 e3 61 22 c0 01    	vpinsrd xmm0,xmm3,eax,0x1
 16d:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 172:	c5 f9 7f 64 24 40    	vmovdqa XMMWORD PTR [rsp+0x40],xmm4
 178:	c5 f9 d6 44 24 5c    	vmovq  QWORD PTR [rsp+0x5c],xmm0
 17e:	48 89 44 24 50       	mov    QWORD PTR [rsp+0x50],rax
 183:	8b 44 24 18          	mov    eax,DWORD PTR [rsp+0x18]
 187:	89 44 24 58          	mov    DWORD PTR [rsp+0x58],eax
 18b:	48 8b 44 24 20       	mov    rax,QWORD PTR [rsp+0x20]
 190:	48 89 44 24 68       	mov    QWORD PTR [rsp+0x68],rax
 195:	48 8b 44 24 28       	mov    rax,QWORD PTR [rsp+0x28]
 19a:	48 89 44 24 70       	mov    QWORD PTR [rsp+0x70],rax
 19f:	48 8b 44 24 30       	mov    rax,QWORD PTR [rsp+0x30]
 1a4:	48 89 44 24 78       	mov    QWORD PTR [rsp+0x78],rax
 1a9:	62 f1 fe 48 6f 6c 24 	vmovdqu64 zmm5,ZMMWORD PTR [rsp+0x40]
 1b0:	01 
 1b1:	48 8b 44 24 38       	mov    rax,QWORD PTR [rsp+0x38]
 1b6:	48 89 43 40          	mov    QWORD PTR [rbx+0x40],rax
 1ba:	48 89 d8             	mov    rax,rbx
 1bd:	62 f1 fe 48 7f 2b    	vmovdqu64 ZMMWORD PTR [rbx],zmm5
 1c3:	c5 f8 77             	vzeroupper
 1c6:	48 81 c4 90 00 00 00 	add    rsp,0x90
 1cd:	5b                   	pop    rbx
 1ce:	41 5c                	pop    r12
 1d0:	5d                   	pop    rbp
 1d1:	c3                   	ret
 1d2:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1d9:	00 00 00 00 
 1dd:	0f 1f 00             	nop    DWORD PTR [rax]
 1e0:	48 8b 41 20          	mov    rax,QWORD PTR [rcx+0x20]
 1e4:	48 c1 e8 11          	shr    rax,0x11
 1e8:	0f 84 00 00 00 00    	je     1ee <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x1ee>
 1ee:	4c 8b 61 30          	mov    r12,QWORD PTR [rcx+0x30]
 1f2:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 1f7:	49 39 04 24          	cmp    QWORD PTR [r12],rax
 1fb:	0f 85 00 00 00 00    	jne    201 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x201>
 201:	e9 2b ff ff ff       	jmp    131 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x131>
 206:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 20d:	00 00 00 
 210:	48 89 f2             	mov    rdx,rsi
 213:	48 89 df             	mov    rdi,rbx
 216:	4c 89 e6             	mov    rsi,r12
 219:	ff d0                	call   rax
 21b:	48 81 c4 90 00 00 00 	add    rsp,0x90
 222:	48 89 d8             	mov    rax,rbx
 225:	5b                   	pop    rbx
 226:	41 5c                	pop    r12
 228:	5d                   	pop    rbp
 229:	c3                   	ret
 22a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 230:	49 89 e1             	mov    r9,rsp
 233:	48 89 f2             	mov    rdx,rsi
 236:	48 89 c6             	mov    rsi,rax
 239:	4c 89 cf             	mov    rdi,r9
 23c:	41 ff d0             	call   r8
 23f:	e9 5d fe ff ff       	jmp    a1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xa1>
 244:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 24b:	00 00 00 00 
 24f:	90                   	nop
 250:	c4 e2 40 f3 cf       	blsr   edi,edi
 255:	0f 85 b8 fe ff ff    	jne    113 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x113>
 25b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 260:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 265:	c5 f9 d7 d1          	vpmovmskb edx,xmm1
 269:	85 d2                	test   edx,edx
 26b:	0f 85 00 00 00 00    	jne    271 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0x271>
 271:	49 83 c3 10          	add    r11,0x10
 275:	4c 01 d8             	add    rax,r11
 278:	c4 e2 b8 f5 c0       	bzhi   rax,rax,r8
 27d:	e9 73 fe ff ff       	jmp    f5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleOrThrow(std::basic_string_view<char, std::char_traits<char> >) const+0xf5>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressController11HandleBatchESt4spanIKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEELm18446744073709551615EERNS0_17WireIngestSummaryE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 57                	push   r15
   a:	41 56                	push   r14
   c:	41 55                	push   r13
   e:	41 54                	push   r12
  10:	53                   	push   rbx
  11:	49 89 cc             	mov    r12,rcx
  14:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 1b <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x1b>
  1b:	48 81 ec b8 00 00 00 	sub    rsp,0xb8
  22:	4c 8b 77 10          	mov    r14,QWORD PTR [rdi+0x10]
  26:	48 89 f3             	mov    rbx,rsi
  29:	49 8b 06             	mov    rax,QWORD PTR [r14]
  2c:	48 8b 40 28          	mov    rax,QWORD PTR [rax+0x28]
  30:	48 39 c8             	cmp    rax,rcx
  33:	0f 85 d7 01 00 00    	jne    210 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x210>
  39:	49 8b 46 08          	mov    rax,QWORD PTR [r14+0x8]
  3d:	48 c1 e2 05          	shl    rdx,0x5
  41:	4c 8d 2c 16          	lea    r13,[rsi+rdx*1]
  45:	4c 8b 78 10          	mov    r15,QWORD PTR [rax+0x10]
  49:	49 39 f5             	cmp    r13,rsi
  4c:	75 15                	jne    63 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x63>
  4e:	eb 7e                	jmp    ce <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xce>
  50:	49 ff 44 24 08       	inc    QWORD PTR [r12+0x8]
  55:	49 ff 44 24 30       	inc    QWORD PTR [r12+0x30]
  5a:	48 83 c3 20          	add    rbx,0x20
  5e:	49 39 dd             	cmp    r13,rbx
  61:	74 6b                	je     ce <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xce>
  63:	48 8b 73 08          	mov    rsi,QWORD PTR [rbx+0x8]
  67:	48 8d 46 ff          	lea    rax,[rsi-0x1]
  6b:	4c 39 f8             	cmp    rax,r15
  6e:	73 e0                	jae    50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x50>
  70:	49 8b 46 10          	mov    rax,QWORD PTR [r14+0x10]
  74:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
  77:	48 8b 10             	mov    rdx,QWORD PTR [rax]
  7a:	4c 8b 42 20          	mov    r8,QWORD PTR [rdx+0x20]
  7e:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 85 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x85>
  85:	49 39 d0             	cmp    r8,rdx
  88:	0f 85 62 01 00 00    	jne    1f0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x1f0>
  8e:	48 8b 48 08          	mov    rcx,QWORD PTR [rax+0x8]
  92:	4c 8d 85 30 ff ff ff 	lea    r8,[rbp-0xd0]
  99:	48 89 fa             	mov    rdx,rdi
  9c:	4c 89 c7             	mov    rdi,r8
  9f:	e8 00 00 00 00       	call   a4 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xa4>
  a4:	80 bd 71 ff ff ff 00 	cmp    BYTE PTR [rbp-0x8f],0x0
  ab:	75 33                	jne    e0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xe0>
  ad:	0f b6 85 70 ff ff ff 	movzx  eax,BYTE PTR [rbp-0x90]
  b4:	88 45 c8             	mov    BYTE PTR [rbp-0x38],al
  b7:	0f b6 45 c8          	movzx  eax,BYTE PTR [rbp-0x38]
  bb:	48 83 c3 20          	add    rbx,0x20
  bf:	49 ff 44 24 08       	inc    QWORD PTR [r12+0x8]
  c4:	49 ff 44 c4 28       	inc    QWORD PTR [r12+rax*8+0x28]
  c9:	49 39 dd             	cmp    r13,rbx
  cc:	75 95                	jne    63 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x63>
  ce:	48 81 c4 b8 00 00 00 	add    rsp,0xb8
  d5:	5b                   	pop    rbx
  d6:	41 5c                	pop    r12
  d8:	41 5d                	pop    r13
  da:	41 5e                	pop    r14
  dc:	41 5f                	pop    r15
  de:	5d                   	pop    rbp
  df:	c3                   	ret
  e0:	49 8b 46 08          	mov    rax,QWORD PTR [r14+0x8]
  e4:	44 0f b6 50 20       	movzx  r10d,BYTE PTR [rax+0x20]
  e9:	41 80 fa 01          	cmp    r10b,0x1
  ed:	0f 86 3d 01 00 00    	jbe    230 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x230>
  f3:	4c 8b 9d 38 ff ff ff 	mov    r11,QWORD PTR [rbp-0xc8]
  fa:	0f b6 70 21          	movzx  esi,BYTE PTR [rax+0x21]
  fe:	48 b9 f5 8c 1e de e0 	movabs rcx,0x79d5f9e0de1e8cf5
 105:	f9 d5 79 
 108:	4c 8b 40 28          	mov    r8,QWORD PTR [rax+0x28]
 10c:	45 0f b6 ca          	movzx  r9d,r10b
 110:	4c 31 de             	xor    rsi,r11
 113:	41 0f 18 18          	prefetcht2 BYTE PTR [r8]
 117:	48 89 f2             	mov    rdx,rsi
 11a:	c4 e2 cb f6 f9       	mulx   rdi,rsi,rcx
 11f:	48 89 f9             	mov    rcx,rdi
 122:	31 ff                	xor    edi,edi
 124:	48 31 f1             	xor    rcx,rsi
 127:	c4 e2 a8 f5 d1       	bzhi   rdx,rcx,r10
 12c:	4c 8b 50 30          	mov    r10,QWORD PTR [rax+0x30]
 130:	48 c1 e9 39          	shr    rcx,0x39
 134:	62 f2 7d 08 7a c1    	vpbroadcastb xmm0,ecx
 13a:	c4 c1 7a 6f 1c 10    	vmovdqu xmm3,XMMWORD PTR [r8+rdx*1]
 140:	48 8d 0c 52          	lea    rcx,[rdx+rdx*2]
 144:	41 0f 18 0c ca       	prefetcht0 BYTE PTR [r10+rcx*8]
 149:	c5 f9 74 e3          	vpcmpeqb xmm4,xmm0,xmm3
 14d:	c5 f9 d7 f4          	vpmovmskb esi,xmm4
 151:	85 f6                	test   esi,esi
 153:	0f 84 09 01 00 00    	je     262 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x262>
 159:	f3 0f bc ce          	tzcnt  ecx,esi
 15d:	48 01 d1             	add    rcx,rdx
 160:	c4 e2 b0 f5 c9       	bzhi   rcx,rcx,r9
 165:	48 8d 0c 49          	lea    rcx,[rcx+rcx*2]
 169:	49 8d 0c ca          	lea    rcx,[r10+rcx*8]
 16d:	4c 3b 19             	cmp    r11,QWORD PTR [rcx]
 170:	0f 85 e1 00 00 00    	jne    257 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x257>
 176:	80 79 08 00          	cmp    BYTE PTR [rcx+0x8],0x0
 17a:	75 14                	jne    190 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x190>
 17c:	c6 45 c8 07          	mov    BYTE PTR [rbp-0x38],0x7
 180:	e9 32 ff ff ff       	jmp    b7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xb7>
 185:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 18c:	00 00 00 00 
 190:	48 8d b5 50 ff ff ff 	lea    rsi,[rbp-0xb0]
 197:	48 8d 78 50          	lea    rdi,[rax+0x50]
 19b:	48 89 8d 28 ff ff ff 	mov    QWORD PTR [rbp-0xd8],rcx
 1a2:	e8 00 00 00 00       	call   1a7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x1a7>
 1a7:	48 8b 8d 28 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xd8]
 1ae:	c4 e2 79 35 85 40 ff 	vpmovzxdq xmm0,QWORD PTR [rbp-0xc0]
 1b5:	ff ff 
 1b7:	c4 c1 79 d4 44 24 18 	vpaddq xmm0,xmm0,XMMWORD PTR [r12+0x18]
 1be:	8b 41 10             	mov    eax,DWORD PTR [rcx+0x10]
 1c1:	49 ff 04 24          	inc    QWORD PTR [r12]
 1c5:	c4 c1 7a 7f 44 24 18 	vmovdqu XMMWORD PTR [r12+0x18],xmm0
 1cc:	3d 10 27 00 00       	cmp    eax,0x2710
 1d1:	0f 86 83 fe ff ff    	jbe    5a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x5a>
 1d7:	49 ff 44 24 10       	inc    QWORD PTR [r12+0x10]
 1dc:	e9 79 fe ff ff       	jmp    5a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x5a>
 1e1:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 1e8:	00 00 00 00 
 1ec:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 1f0:	4c 8d 8d 30 ff ff ff 	lea    r9,[rbp-0xd0]
 1f7:	48 89 f2             	mov    rdx,rsi
 1fa:	48 89 f9             	mov    rcx,rdi
 1fd:	48 89 c6             	mov    rsi,rax
 200:	4c 89 cf             	mov    rdi,r9
 203:	41 ff d0             	call   r8
 206:	e9 99 fe ff ff       	jmp    a4 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0xa4>
 20b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 210:	48 81 c4 b8 00 00 00 	add    rsp,0xb8
 217:	4c 89 e1             	mov    rcx,r12
 21a:	4c 89 f7             	mov    rdi,r14
 21d:	5b                   	pop    rbx
 21e:	41 5c                	pop    r12
 220:	41 5d                	pop    r13
 222:	41 5e                	pop    r14
 224:	41 5f                	pop    r15
 226:	5d                   	pop    rbp
 227:	ff e0                	jmp    rax
 229:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 230:	48 8b 50 20          	mov    rdx,QWORD PTR [rax+0x20]
 234:	48 c1 ea 11          	shr    rdx,0x11
 238:	0f 84 3e ff ff ff    	je     17c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x17c>
 23e:	48 8b 48 30          	mov    rcx,QWORD PTR [rax+0x30]
 242:	48 8b bd 38 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc8]
 249:	48 39 39             	cmp    QWORD PTR [rcx],rdi
 24c:	0f 84 24 ff ff ff    	je     176 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x176>
 252:	e9 25 ff ff ff       	jmp    17c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x17c>
 257:	c4 e2 48 f3 ce       	blsr   esi,esi
 25c:	0f 85 f7 fe ff ff    	jne    159 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x159>
 262:	c4 e2 61 08 db       	vpsignb xmm3,xmm3,xmm3
 267:	c5 f9 d7 cb          	vpmovmskb ecx,xmm3
 26b:	85 c9                	test   ecx,ecx
 26d:	0f 85 09 ff ff ff    	jne    17c <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x17c>
 273:	48 83 c7 10          	add    rdi,0x10
 277:	48 01 fa             	add    rdx,rdi
 27a:	c4 e2 b0 f5 d2       	bzhi   rdx,rdx,r9
 27f:	e9 b6 fe ff ff       	jmp    13a <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleBatch(std::span<std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> > const, 18446744073709551615ul>, hotpath::episode21::WireIngestSummary&) const+0x13a>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCase14IngestExpectedESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const>:
       0:	f3 0f 1e fa          	endbr64
       4:	55                   	push   rbp
       5:	48 89 e5             	mov    rbp,rsp
       8:	41 57                	push   r15
       a:	41 56                	push   r14
       c:	41 55                	push   r13
       e:	41 54                	push   r12
      10:	53                   	push   rbx
      11:	49 89 f7             	mov    r15,rsi
      14:	49 89 cc             	mov    r12,rcx
      17:	48 81 ec 98 01 00 00 	sub    rsp,0x198
      1e:	48 8b 76 10          	mov    rsi,QWORD PTR [rsi+0x10]
      22:	49 89 fd             	mov    r13,rdi
      25:	48 8b 0e             	mov    rcx,QWORD PTR [rsi]
      28:	4c 8b 51 20          	mov    r10,QWORD PTR [rcx+0x20]
      2c:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 33 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x33>
      33:	49 39 ca             	cmp    r10,rcx
      36:	0f 85 d4 0b 00 00    	jne    c10 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xc10>
      3c:	4c 8b 76 08          	mov    r14,QWORD PTR [rsi+0x8]
      40:	48 89 54 24 40       	mov    QWORD PTR [rsp+0x40],rdx
      45:	4c 89 64 24 48       	mov    QWORD PTR [rsp+0x48],r12
      4a:	48 83 fa 3f          	cmp    rdx,0x3f
      4e:	77 50                	ja     a0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa0>
      50:	ba 02 00 00 00       	mov    edx,0x2
      55:	88 94 24 80 01 00 00 	mov    BYTE PTR [rsp+0x180],dl
      5c:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
      60:	48 b8 c8 00 00 00 10 	movabs rax,0x2710000000c8
      67:	27 00 00 
      6a:	62 d1 7f 48 7f 45 00 	vmovdqu8 ZMMWORD PTR [r13+0x0],zmm0
      71:	49 89 45 18          	mov    QWORD PTR [r13+0x18],rax
      75:	0f b6 84 24 80 01 00 	movzx  eax,BYTE PTR [rsp+0x180]
      7c:	00 
      7d:	62 d1 7f 08 7f 45 04 	vmovdqu8 XMMWORD PTR [r13+0x40],xmm0
      84:	41 88 45 48          	mov    BYTE PTR [r13+0x48],al
      88:	c5 f8 77             	vzeroupper
      8b:	48 81 c4 98 01 00 00 	add    rsp,0x198
      92:	4c 89 e8             	mov    rax,r13
      95:	5b                   	pop    rbx
      96:	41 5c                	pop    r12
      98:	41 5d                	pop    r13
      9a:	41 5e                	pop    r14
      9c:	41 5f                	pop    r15
      9e:	5d                   	pop    rbp
      9f:	c3                   	ret
      a0:	66 41 81 3c 24 30 30 	cmp    WORD PTR [r12],0x3030
      a7:	75 a7                	jne    50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
      a9:	41 80 7c 24 02 2d    	cmp    BYTE PTR [r12+0x2],0x2d
      af:	75 9f                	jne    50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
      b1:	41 80 7c 24 23 2d    	cmp    BYTE PTR [r12+0x23],0x2d
      b7:	75 97                	jne    50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
      b9:	41 80 7c 24 34 2d    	cmp    BYTE PTR [r12+0x34],0x2d
      bf:	75 8f                	jne    50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
      c1:	41 80 7c 24 37 7c    	cmp    BYTE PTR [r12+0x37],0x7c
      c7:	75 87                	jne    50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
      c9:	41 0f be 54 24 03    	movsx  edx,BYTE PTR [r12+0x3]
      cf:	8d 4a d0             	lea    ecx,[rdx-0x30]
      d2:	80 f9 09             	cmp    cl,0x9
      d5:	0f 86 47 0d 00 00    	jbe    e22 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe22>
      db:	8d 4a 9f             	lea    ecx,[rdx-0x61]
      de:	80 f9 05             	cmp    cl,0x5
      e1:	0f 87 e9 0d 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
      e7:	83 ea 57             	sub    edx,0x57
      ea:	41 0f be 4c 24 04    	movsx  ecx,BYTE PTR [r12+0x4]
      f0:	48 63 d2             	movsxd rdx,edx
      f3:	8d 71 d0             	lea    esi,[rcx-0x30]
      f6:	40 80 fe 09          	cmp    sil,0x9
      fa:	0f 86 c8 0d 00 00    	jbe    ec8 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xec8>
     100:	8d 71 9f             	lea    esi,[rcx-0x61]
     103:	40 80 fe 05          	cmp    sil,0x5
     107:	0f 87 c3 0d 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     10d:	83 e9 57             	sub    ecx,0x57
     110:	48 c1 e2 04          	shl    rdx,0x4
     114:	48 63 c9             	movsxd rcx,ecx
     117:	48 09 ca             	or     rdx,rcx
     11a:	41 0f be 4c 24 05    	movsx  ecx,BYTE PTR [r12+0x5]
     120:	8d 71 d0             	lea    esi,[rcx-0x30]
     123:	40 80 fe 09          	cmp    sil,0x9
     127:	0f 86 93 0d 00 00    	jbe    ec0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xec0>
     12d:	8d 71 9f             	lea    esi,[rcx-0x61]
     130:	40 80 fe 05          	cmp    sil,0x5
     134:	0f 87 96 0d 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     13a:	83 e9 57             	sub    ecx,0x57
     13d:	48 c1 e2 04          	shl    rdx,0x4
     141:	48 63 c9             	movsxd rcx,ecx
     144:	48 09 ca             	or     rdx,rcx
     147:	41 0f be 4c 24 06    	movsx  ecx,BYTE PTR [r12+0x6]
     14d:	8d 71 d0             	lea    esi,[rcx-0x30]
     150:	40 80 fe 09          	cmp    sil,0x9
     154:	0f 86 5e 0d 00 00    	jbe    eb8 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xeb8>
     15a:	8d 71 9f             	lea    esi,[rcx-0x61]
     15d:	40 80 fe 05          	cmp    sil,0x5
     161:	0f 87 69 0d 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     167:	83 e9 57             	sub    ecx,0x57
     16a:	48 c1 e2 04          	shl    rdx,0x4
     16e:	48 63 c9             	movsxd rcx,ecx
     171:	48 09 ca             	or     rdx,rcx
     174:	41 0f be 4c 24 07    	movsx  ecx,BYTE PTR [r12+0x7]
     17a:	8d 71 d0             	lea    esi,[rcx-0x30]
     17d:	40 80 fe 09          	cmp    sil,0x9
     181:	0f 86 68 0d 00 00    	jbe    eef <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xeef>
     187:	8d 71 9f             	lea    esi,[rcx-0x61]
     18a:	40 80 fe 05          	cmp    sil,0x5
     18e:	0f 87 3c 0d 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     194:	83 e9 57             	sub    ecx,0x57
     197:	48 c1 e2 04          	shl    rdx,0x4
     19b:	48 63 c9             	movsxd rcx,ecx
     19e:	48 09 ca             	or     rdx,rcx
     1a1:	41 0f be 4c 24 08    	movsx  ecx,BYTE PTR [r12+0x8]
     1a7:	8d 71 d0             	lea    esi,[rcx-0x30]
     1aa:	40 80 fe 09          	cmp    sil,0x9
     1ae:	0f 86 33 0d 00 00    	jbe    ee7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xee7>
     1b4:	8d 71 9f             	lea    esi,[rcx-0x61]
     1b7:	40 80 fe 05          	cmp    sil,0x5
     1bb:	0f 87 0f 0d 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     1c1:	83 e9 57             	sub    ecx,0x57
     1c4:	48 c1 e2 04          	shl    rdx,0x4
     1c8:	48 63 c9             	movsxd rcx,ecx
     1cb:	48 09 ca             	or     rdx,rcx
     1ce:	41 0f be 4c 24 09    	movsx  ecx,BYTE PTR [r12+0x9]
     1d4:	8d 71 d0             	lea    esi,[rcx-0x30]
     1d7:	40 80 fe 09          	cmp    sil,0x9
     1db:	0f 86 fe 0c 00 00    	jbe    edf <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xedf>
     1e1:	8d 71 9f             	lea    esi,[rcx-0x61]
     1e4:	40 80 fe 05          	cmp    sil,0x5
     1e8:	0f 87 e2 0c 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     1ee:	83 e9 57             	sub    ecx,0x57
     1f1:	48 c1 e2 04          	shl    rdx,0x4
     1f5:	48 63 c9             	movsxd rcx,ecx
     1f8:	48 09 ca             	or     rdx,rcx
     1fb:	41 0f be 4c 24 0a    	movsx  ecx,BYTE PTR [r12+0xa]
     201:	8d 71 d0             	lea    esi,[rcx-0x30]
     204:	40 80 fe 09          	cmp    sil,0x9
     208:	0f 86 c9 0c 00 00    	jbe    ed7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed7>
     20e:	8d 71 9f             	lea    esi,[rcx-0x61]
     211:	40 80 fe 05          	cmp    sil,0x5
     215:	0f 87 b5 0c 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     21b:	83 e9 57             	sub    ecx,0x57
     21e:	48 c1 e2 04          	shl    rdx,0x4
     222:	48 63 c9             	movsxd rcx,ecx
     225:	48 09 ca             	or     rdx,rcx
     228:	41 0f be 4c 24 0b    	movsx  ecx,BYTE PTR [r12+0xb]
     22e:	8d 71 d0             	lea    esi,[rcx-0x30]
     231:	40 80 fe 09          	cmp    sil,0x9
     235:	0f 86 f4 0c 00 00    	jbe    f2f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf2f>
     23b:	8d 71 9f             	lea    esi,[rcx-0x61]
     23e:	40 80 fe 05          	cmp    sil,0x5
     242:	0f 87 88 0c 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     248:	83 e9 57             	sub    ecx,0x57
     24b:	48 c1 e2 04          	shl    rdx,0x4
     24f:	48 63 c9             	movsxd rcx,ecx
     252:	48 09 ca             	or     rdx,rcx
     255:	41 0f be 4c 24 0c    	movsx  ecx,BYTE PTR [r12+0xc]
     25b:	8d 71 d0             	lea    esi,[rcx-0x30]
     25e:	40 80 fe 09          	cmp    sil,0x9
     262:	0f 86 bf 0c 00 00    	jbe    f27 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf27>
     268:	8d 71 9f             	lea    esi,[rcx-0x61]
     26b:	40 80 fe 05          	cmp    sil,0x5
     26f:	0f 87 5b 0c 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     275:	83 e9 57             	sub    ecx,0x57
     278:	48 c1 e2 04          	shl    rdx,0x4
     27c:	48 63 c9             	movsxd rcx,ecx
     27f:	48 09 ca             	or     rdx,rcx
     282:	41 0f be 4c 24 0d    	movsx  ecx,BYTE PTR [r12+0xd]
     288:	8d 71 d0             	lea    esi,[rcx-0x30]
     28b:	40 80 fe 09          	cmp    sil,0x9
     28f:	0f 86 8a 0c 00 00    	jbe    f1f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf1f>
     295:	8d 71 9f             	lea    esi,[rcx-0x61]
     298:	40 80 fe 05          	cmp    sil,0x5
     29c:	0f 87 2e 0c 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     2a2:	83 e9 57             	sub    ecx,0x57
     2a5:	48 c1 e2 04          	shl    rdx,0x4
     2a9:	48 63 c9             	movsxd rcx,ecx
     2ac:	48 09 ca             	or     rdx,rcx
     2af:	41 0f be 4c 24 0e    	movsx  ecx,BYTE PTR [r12+0xe]
     2b5:	8d 71 d0             	lea    esi,[rcx-0x30]
     2b8:	40 80 fe 09          	cmp    sil,0x9
     2bc:	0f 86 55 0c 00 00    	jbe    f17 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf17>
     2c2:	8d 71 9f             	lea    esi,[rcx-0x61]
     2c5:	40 80 fe 05          	cmp    sil,0x5
     2c9:	0f 87 01 0c 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     2cf:	83 e9 57             	sub    ecx,0x57
     2d2:	48 c1 e2 04          	shl    rdx,0x4
     2d6:	48 63 c9             	movsxd rcx,ecx
     2d9:	48 09 ca             	or     rdx,rcx
     2dc:	41 0f be 4c 24 0f    	movsx  ecx,BYTE PTR [r12+0xf]
     2e2:	8d 71 d0             	lea    esi,[rcx-0x30]
     2e5:	40 80 fe 09          	cmp    sil,0x9
     2e9:	0f 86 60 0c 00 00    	jbe    f4f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf4f>
     2ef:	8d 71 9f             	lea    esi,[rcx-0x61]
     2f2:	40 80 fe 05          	cmp    sil,0x5
     2f6:	0f 87 d4 0b 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     2fc:	83 e9 57             	sub    ecx,0x57
     2ff:	48 c1 e2 04          	shl    rdx,0x4
     303:	48 63 c9             	movsxd rcx,ecx
     306:	48 09 ca             	or     rdx,rcx
     309:	41 0f be 4c 24 10    	movsx  ecx,BYTE PTR [r12+0x10]
     30f:	8d 71 d0             	lea    esi,[rcx-0x30]
     312:	40 80 fe 09          	cmp    sil,0x9
     316:	0f 86 2b 0c 00 00    	jbe    f47 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf47>
     31c:	8d 71 9f             	lea    esi,[rcx-0x61]
     31f:	40 80 fe 05          	cmp    sil,0x5
     323:	0f 87 a7 0b 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     329:	83 e9 57             	sub    ecx,0x57
     32c:	48 c1 e2 04          	shl    rdx,0x4
     330:	48 63 c9             	movsxd rcx,ecx
     333:	48 09 ca             	or     rdx,rcx
     336:	41 0f be 4c 24 11    	movsx  ecx,BYTE PTR [r12+0x11]
     33c:	8d 71 d0             	lea    esi,[rcx-0x30]
     33f:	40 80 fe 09          	cmp    sil,0x9
     343:	0f 86 f6 0b 00 00    	jbe    f3f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf3f>
     349:	8d 71 9f             	lea    esi,[rcx-0x61]
     34c:	40 80 fe 05          	cmp    sil,0x5
     350:	0f 87 7a 0b 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     356:	83 e9 57             	sub    ecx,0x57
     359:	48 c1 e2 04          	shl    rdx,0x4
     35d:	48 63 c9             	movsxd rcx,ecx
     360:	48 09 ca             	or     rdx,rcx
     363:	41 0f be 4c 24 12    	movsx  ecx,BYTE PTR [r12+0x12]
     369:	8d 71 d0             	lea    esi,[rcx-0x30]
     36c:	40 80 fe 09          	cmp    sil,0x9
     370:	0f 86 c1 0b 00 00    	jbe    f37 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf37>
     376:	8d 71 9f             	lea    esi,[rcx-0x61]
     379:	40 80 fe 05          	cmp    sil,0x5
     37d:	0f 87 4d 0b 00 00    	ja     ed0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xed0>
     383:	83 e9 57             	sub    ecx,0x57
     386:	48 c1 e2 04          	shl    rdx,0x4
     38a:	48 63 c9             	movsxd rcx,ecx
     38d:	48 09 ca             	or     rdx,rcx
     390:	49 89 d3             	mov    r11,rdx
     393:	ba 01 00 00 00       	mov    edx,0x1
     398:	88 54 24 58          	mov    BYTE PTR [rsp+0x58],dl
     39c:	41 0f be 54 24 13    	movsx  edx,BYTE PTR [r12+0x13]
     3a2:	8d 4a d0             	lea    ecx,[rdx-0x30]
     3a5:	80 f9 09             	cmp    cl,0x9
     3a8:	0f 86 84 0a 00 00    	jbe    e32 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe32>
     3ae:	8d 4a 9f             	lea    ecx,[rdx-0x61]
     3b1:	80 f9 05             	cmp    cl,0x5
     3b4:	0f 87 bf 0a 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     3ba:	83 ea 57             	sub    edx,0x57
     3bd:	41 0f be 4c 24 14    	movsx  ecx,BYTE PTR [r12+0x14]
     3c3:	48 63 d2             	movsxd rdx,edx
     3c6:	8d 71 d0             	lea    esi,[rcx-0x30]
     3c9:	40 80 fe 09          	cmp    sil,0x9
     3cd:	0f 86 b5 0a 00 00    	jbe    e88 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe88>
     3d3:	8d 71 9f             	lea    esi,[rcx-0x61]
     3d6:	40 80 fe 05          	cmp    sil,0x5
     3da:	0f 87 99 0a 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     3e0:	83 e9 57             	sub    ecx,0x57
     3e3:	48 c1 e2 04          	shl    rdx,0x4
     3e7:	48 63 c9             	movsxd rcx,ecx
     3ea:	48 09 ca             	or     rdx,rcx
     3ed:	41 0f be 4c 24 15    	movsx  ecx,BYTE PTR [r12+0x15]
     3f3:	8d 71 d0             	lea    esi,[rcx-0x30]
     3f6:	40 80 fe 09          	cmp    sil,0x9
     3fa:	0f 86 80 0a 00 00    	jbe    e80 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe80>
     400:	8d 71 9f             	lea    esi,[rcx-0x61]
     403:	40 80 fe 05          	cmp    sil,0x5
     407:	0f 87 6c 0a 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     40d:	83 e9 57             	sub    ecx,0x57
     410:	48 c1 e2 04          	shl    rdx,0x4
     414:	48 63 c9             	movsxd rcx,ecx
     417:	48 09 ca             	or     rdx,rcx
     41a:	41 0f be 4c 24 16    	movsx  ecx,BYTE PTR [r12+0x16]
     420:	8d 71 d0             	lea    esi,[rcx-0x30]
     423:	40 80 fe 09          	cmp    sil,0x9
     427:	0f 86 83 0a 00 00    	jbe    eb0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xeb0>
     42d:	8d 71 9f             	lea    esi,[rcx-0x61]
     430:	40 80 fe 05          	cmp    sil,0x5
     434:	0f 87 3f 0a 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     43a:	83 e9 57             	sub    ecx,0x57
     43d:	48 c1 e2 04          	shl    rdx,0x4
     441:	48 63 c9             	movsxd rcx,ecx
     444:	48 09 ca             	or     rdx,rcx
     447:	41 0f be 4c 24 17    	movsx  ecx,BYTE PTR [r12+0x17]
     44d:	8d 71 d0             	lea    esi,[rcx-0x30]
     450:	40 80 fe 09          	cmp    sil,0x9
     454:	0f 86 4e 0a 00 00    	jbe    ea8 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xea8>
     45a:	8d 71 9f             	lea    esi,[rcx-0x61]
     45d:	40 80 fe 05          	cmp    sil,0x5
     461:	0f 87 12 0a 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     467:	83 e9 57             	sub    ecx,0x57
     46a:	48 c1 e2 04          	shl    rdx,0x4
     46e:	48 63 c9             	movsxd rcx,ecx
     471:	48 09 ca             	or     rdx,rcx
     474:	41 0f be 4c 24 18    	movsx  ecx,BYTE PTR [r12+0x18]
     47a:	8d 71 d0             	lea    esi,[rcx-0x30]
     47d:	40 80 fe 09          	cmp    sil,0x9
     481:	0f 86 19 0a 00 00    	jbe    ea0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xea0>
     487:	8d 71 9f             	lea    esi,[rcx-0x61]
     48a:	40 80 fe 05          	cmp    sil,0x5
     48e:	0f 87 e5 09 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     494:	83 e9 57             	sub    ecx,0x57
     497:	48 c1 e2 04          	shl    rdx,0x4
     49b:	48 63 c9             	movsxd rcx,ecx
     49e:	48 09 ca             	or     rdx,rcx
     4a1:	41 0f be 4c 24 19    	movsx  ecx,BYTE PTR [r12+0x19]
     4a7:	8d 71 d0             	lea    esi,[rcx-0x30]
     4aa:	40 80 fe 09          	cmp    sil,0x9
     4ae:	0f 86 e4 09 00 00    	jbe    e98 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe98>
     4b4:	8d 71 9f             	lea    esi,[rcx-0x61]
     4b7:	40 80 fe 05          	cmp    sil,0x5
     4bb:	0f 87 b8 09 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     4c1:	83 e9 57             	sub    ecx,0x57
     4c4:	48 c1 e2 04          	shl    rdx,0x4
     4c8:	48 63 c9             	movsxd rcx,ecx
     4cb:	48 09 ca             	or     rdx,rcx
     4ce:	41 0f be 4c 24 1a    	movsx  ecx,BYTE PTR [r12+0x1a]
     4d4:	8d 71 d0             	lea    esi,[rcx-0x30]
     4d7:	40 80 fe 09          	cmp    sil,0x9
     4db:	0f 86 af 09 00 00    	jbe    e90 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe90>
     4e1:	8d 71 9f             	lea    esi,[rcx-0x61]
     4e4:	40 80 fe 05          	cmp    sil,0x5
     4e8:	0f 87 8b 09 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     4ee:	83 e9 57             	sub    ecx,0x57
     4f1:	48 c1 e2 04          	shl    rdx,0x4
     4f5:	48 63 c9             	movsxd rcx,ecx
     4f8:	48 09 ca             	or     rdx,rcx
     4fb:	41 0f be 4c 24 1b    	movsx  ecx,BYTE PTR [r12+0x1b]
     501:	8d 71 d0             	lea    esi,[rcx-0x30]
     504:	40 80 fe 09          	cmp    sil,0x9
     508:	0f 86 51 0a 00 00    	jbe    f5f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf5f>
     50e:	8d 71 9f             	lea    esi,[rcx-0x61]
     511:	40 80 fe 05          	cmp    sil,0x5
     515:	0f 87 5e 09 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     51b:	83 e9 57             	sub    ecx,0x57
     51e:	48 c1 e2 04          	shl    rdx,0x4
     522:	48 63 c9             	movsxd rcx,ecx
     525:	48 09 ca             	or     rdx,rcx
     528:	41 0f be 4c 24 1c    	movsx  ecx,BYTE PTR [r12+0x1c]
     52e:	8d 71 d0             	lea    esi,[rcx-0x30]
     531:	40 80 fe 09          	cmp    sil,0x9
     535:	0f 86 34 0a 00 00    	jbe    f6f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf6f>
     53b:	8d 71 9f             	lea    esi,[rcx-0x61]
     53e:	40 80 fe 05          	cmp    sil,0x5
     542:	0f 87 31 09 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     548:	83 e9 57             	sub    ecx,0x57
     54b:	48 c1 e2 04          	shl    rdx,0x4
     54f:	48 63 c9             	movsxd rcx,ecx
     552:	48 09 ca             	or     rdx,rcx
     555:	41 0f be 4c 24 1d    	movsx  ecx,BYTE PTR [r12+0x1d]
     55b:	8d 71 d0             	lea    esi,[rcx-0x30]
     55e:	40 80 fe 09          	cmp    sil,0x9
     562:	0f 86 ff 09 00 00    	jbe    f67 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf67>
     568:	8d 71 9f             	lea    esi,[rcx-0x61]
     56b:	40 80 fe 05          	cmp    sil,0x5
     56f:	0f 87 04 09 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     575:	83 e9 57             	sub    ecx,0x57
     578:	48 c1 e2 04          	shl    rdx,0x4
     57c:	48 63 c9             	movsxd rcx,ecx
     57f:	48 09 ca             	or     rdx,rcx
     582:	41 0f be 4c 24 1e    	movsx  ecx,BYTE PTR [r12+0x1e]
     588:	8d 71 d0             	lea    esi,[rcx-0x30]
     58b:	40 80 fe 09          	cmp    sil,0x9
     58f:	0f 86 1a 0a 00 00    	jbe    faf <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfaf>
     595:	8d 71 9f             	lea    esi,[rcx-0x61]
     598:	40 80 fe 05          	cmp    sil,0x5
     59c:	0f 87 d7 08 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     5a2:	83 e9 57             	sub    ecx,0x57
     5a5:	48 c1 e2 04          	shl    rdx,0x4
     5a9:	48 63 c9             	movsxd rcx,ecx
     5ac:	48 09 ca             	or     rdx,rcx
     5af:	41 0f be 4c 24 1f    	movsx  ecx,BYTE PTR [r12+0x1f]
     5b5:	8d 71 d0             	lea    esi,[rcx-0x30]
     5b8:	40 80 fe 09          	cmp    sil,0x9
     5bc:	0f 86 e5 09 00 00    	jbe    fa7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfa7>
     5c2:	8d 71 9f             	lea    esi,[rcx-0x61]
     5c5:	40 80 fe 05          	cmp    sil,0x5
     5c9:	0f 87 aa 08 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     5cf:	83 e9 57             	sub    ecx,0x57
     5d2:	48 c1 e2 04          	shl    rdx,0x4
     5d6:	48 63 c9             	movsxd rcx,ecx
     5d9:	48 09 ca             	or     rdx,rcx
     5dc:	41 0f be 4c 24 20    	movsx  ecx,BYTE PTR [r12+0x20]
     5e2:	8d 71 d0             	lea    esi,[rcx-0x30]
     5e5:	40 80 fe 09          	cmp    sil,0x9
     5e9:	0f 86 b0 09 00 00    	jbe    f9f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf9f>
     5ef:	8d 71 9f             	lea    esi,[rcx-0x61]
     5f2:	40 80 fe 05          	cmp    sil,0x5
     5f6:	0f 87 7d 08 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     5fc:	83 e9 57             	sub    ecx,0x57
     5ff:	48 c1 e2 04          	shl    rdx,0x4
     603:	48 63 c9             	movsxd rcx,ecx
     606:	48 09 ca             	or     rdx,rcx
     609:	41 0f be 4c 24 21    	movsx  ecx,BYTE PTR [r12+0x21]
     60f:	8d 71 d0             	lea    esi,[rcx-0x30]
     612:	40 80 fe 09          	cmp    sil,0x9
     616:	0f 86 7b 09 00 00    	jbe    f97 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf97>
     61c:	8d 71 9f             	lea    esi,[rcx-0x61]
     61f:	40 80 fe 05          	cmp    sil,0x5
     623:	0f 87 50 08 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     629:	83 e9 57             	sub    ecx,0x57
     62c:	48 c1 e2 04          	shl    rdx,0x4
     630:	48 63 c9             	movsxd rcx,ecx
     633:	48 09 ca             	or     rdx,rcx
     636:	41 0f be 4c 24 22    	movsx  ecx,BYTE PTR [r12+0x22]
     63c:	8d 71 d0             	lea    esi,[rcx-0x30]
     63f:	40 80 fe 09          	cmp    sil,0x9
     643:	0f 86 0e 09 00 00    	jbe    f57 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf57>
     649:	8d 71 9f             	lea    esi,[rcx-0x61]
     64c:	40 80 fe 05          	cmp    sil,0x5
     650:	0f 87 23 08 00 00    	ja     e79 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe79>
     656:	83 e9 57             	sub    ecx,0x57
     659:	48 c1 e2 04          	shl    rdx,0x4
     65d:	48 63 c9             	movsxd rcx,ecx
     660:	48 09 ca             	or     rdx,rcx
     663:	48 89 54 24 08       	mov    QWORD PTR [rsp+0x8],rdx
     668:	ba 01 00 00 00       	mov    edx,0x1
     66d:	41 0f be 4c 24 24    	movsx  ecx,BYTE PTR [r12+0x24]
     673:	8d 71 d0             	lea    esi,[rcx-0x30]
     676:	40 80 fe 09          	cmp    sil,0x9
     67a:	0f 86 aa 07 00 00    	jbe    e2a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe2a>
     680:	8d 71 9f             	lea    esi,[rcx-0x61]
     683:	40 80 fe 05          	cmp    sil,0x5
     687:	0f 87 b5 07 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     68d:	83 e9 57             	sub    ecx,0x57
     690:	48 63 f1             	movsxd rsi,ecx
     693:	41 0f be 4c 24 25    	movsx  ecx,BYTE PTR [r12+0x25]
     699:	8d 79 d0             	lea    edi,[rcx-0x30]
     69c:	40 80 ff 09          	cmp    dil,0x9
     6a0:	0f 86 94 07 00 00    	jbe    e3a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe3a>
     6a6:	8d 79 9f             	lea    edi,[rcx-0x61]
     6a9:	40 80 ff 05          	cmp    dil,0x5
     6ad:	0f 87 8f 07 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     6b3:	83 e9 57             	sub    ecx,0x57
     6b6:	48 c1 e6 04          	shl    rsi,0x4
     6ba:	48 63 c9             	movsxd rcx,ecx
     6bd:	48 09 ce             	or     rsi,rcx
     6c0:	41 0f be 4c 24 26    	movsx  ecx,BYTE PTR [r12+0x26]
     6c6:	8d 79 d0             	lea    edi,[rcx-0x30]
     6c9:	40 80 ff 09          	cmp    dil,0x9
     6cd:	0f 86 9e 07 00 00    	jbe    e71 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe71>
     6d3:	8d 79 9f             	lea    edi,[rcx-0x61]
     6d6:	40 80 ff 05          	cmp    dil,0x5
     6da:	0f 87 62 07 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     6e0:	83 e9 57             	sub    ecx,0x57
     6e3:	48 c1 e6 04          	shl    rsi,0x4
     6e7:	48 63 c9             	movsxd rcx,ecx
     6ea:	48 09 ce             	or     rsi,rcx
     6ed:	41 0f be 4c 24 27    	movsx  ecx,BYTE PTR [r12+0x27]
     6f3:	8d 79 d0             	lea    edi,[rcx-0x30]
     6f6:	40 80 ff 09          	cmp    dil,0x9
     6fa:	0f 86 69 07 00 00    	jbe    e69 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe69>
     700:	8d 79 9f             	lea    edi,[rcx-0x61]
     703:	40 80 ff 05          	cmp    dil,0x5
     707:	0f 87 35 07 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     70d:	83 e9 57             	sub    ecx,0x57
     710:	48 c1 e6 04          	shl    rsi,0x4
     714:	48 63 c9             	movsxd rcx,ecx
     717:	48 09 ce             	or     rsi,rcx
     71a:	41 0f be 4c 24 28    	movsx  ecx,BYTE PTR [r12+0x28]
     720:	8d 79 d0             	lea    edi,[rcx-0x30]
     723:	40 80 ff 09          	cmp    dil,0x9
     727:	0f 86 34 07 00 00    	jbe    e61 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe61>
     72d:	8d 79 9f             	lea    edi,[rcx-0x61]
     730:	40 80 ff 05          	cmp    dil,0x5
     734:	0f 87 08 07 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     73a:	83 e9 57             	sub    ecx,0x57
     73d:	48 c1 e6 04          	shl    rsi,0x4
     741:	48 63 c9             	movsxd rcx,ecx
     744:	48 09 ce             	or     rsi,rcx
     747:	41 0f be 4c 24 29    	movsx  ecx,BYTE PTR [r12+0x29]
     74d:	8d 79 d0             	lea    edi,[rcx-0x30]
     750:	40 80 ff 09          	cmp    dil,0x9
     754:	0f 86 ff 06 00 00    	jbe    e59 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe59>
     75a:	8d 79 9f             	lea    edi,[rcx-0x61]
     75d:	40 80 ff 05          	cmp    dil,0x5
     761:	0f 87 db 06 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     767:	83 e9 57             	sub    ecx,0x57
     76a:	48 c1 e6 04          	shl    rsi,0x4
     76e:	48 63 c9             	movsxd rcx,ecx
     771:	48 09 ce             	or     rsi,rcx
     774:	41 0f be 4c 24 2a    	movsx  ecx,BYTE PTR [r12+0x2a]
     77a:	8d 79 d0             	lea    edi,[rcx-0x30]
     77d:	40 80 ff 09          	cmp    dil,0x9
     781:	0f 86 ca 06 00 00    	jbe    e51 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe51>
     787:	8d 79 9f             	lea    edi,[rcx-0x61]
     78a:	40 80 ff 05          	cmp    dil,0x5
     78e:	0f 87 ae 06 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     794:	83 e9 57             	sub    ecx,0x57
     797:	48 c1 e6 04          	shl    rsi,0x4
     79b:	48 63 c9             	movsxd rcx,ecx
     79e:	48 09 ce             	or     rsi,rcx
     7a1:	41 0f be 4c 24 2b    	movsx  ecx,BYTE PTR [r12+0x2b]
     7a7:	8d 79 d0             	lea    edi,[rcx-0x30]
     7aa:	40 80 ff 09          	cmp    dil,0x9
     7ae:	0f 86 95 06 00 00    	jbe    e49 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe49>
     7b4:	8d 79 9f             	lea    edi,[rcx-0x61]
     7b7:	40 80 ff 05          	cmp    dil,0x5
     7bb:	0f 87 81 06 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     7c1:	83 e9 57             	sub    ecx,0x57
     7c4:	48 c1 e6 04          	shl    rsi,0x4
     7c8:	48 63 c9             	movsxd rcx,ecx
     7cb:	48 09 ce             	or     rsi,rcx
     7ce:	41 0f be 4c 24 2c    	movsx  ecx,BYTE PTR [r12+0x2c]
     7d4:	8d 79 d0             	lea    edi,[rcx-0x30]
     7d7:	40 80 ff 09          	cmp    dil,0x9
     7db:	0f 86 1e 07 00 00    	jbe    eff <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xeff>
     7e1:	8d 79 9f             	lea    edi,[rcx-0x61]
     7e4:	40 80 ff 05          	cmp    dil,0x5
     7e8:	0f 87 54 06 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     7ee:	83 e9 57             	sub    ecx,0x57
     7f1:	48 c1 e6 04          	shl    rsi,0x4
     7f5:	48 63 c9             	movsxd rcx,ecx
     7f8:	48 09 ce             	or     rsi,rcx
     7fb:	41 0f be 4c 24 2d    	movsx  ecx,BYTE PTR [r12+0x2d]
     801:	8d 79 d0             	lea    edi,[rcx-0x30]
     804:	40 80 ff 09          	cmp    dil,0x9
     808:	0f 86 e9 06 00 00    	jbe    ef7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xef7>
     80e:	8d 79 9f             	lea    edi,[rcx-0x61]
     811:	40 80 ff 05          	cmp    dil,0x5
     815:	0f 87 27 06 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     81b:	83 e9 57             	sub    ecx,0x57
     81e:	48 c1 e6 04          	shl    rsi,0x4
     822:	48 63 c9             	movsxd rcx,ecx
     825:	48 09 ce             	or     rsi,rcx
     828:	41 0f be 4c 24 2e    	movsx  ecx,BYTE PTR [r12+0x2e]
     82e:	8d 79 d0             	lea    edi,[rcx-0x30]
     831:	40 80 ff 09          	cmp    dil,0x9
     835:	0f 86 54 07 00 00    	jbe    f8f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf8f>
     83b:	8d 79 9f             	lea    edi,[rcx-0x61]
     83e:	40 80 ff 05          	cmp    dil,0x5
     842:	0f 87 fa 05 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     848:	83 e9 57             	sub    ecx,0x57
     84b:	48 c1 e6 04          	shl    rsi,0x4
     84f:	48 63 c9             	movsxd rcx,ecx
     852:	48 09 ce             	or     rsi,rcx
     855:	41 0f be 4c 24 2f    	movsx  ecx,BYTE PTR [r12+0x2f]
     85b:	8d 79 d0             	lea    edi,[rcx-0x30]
     85e:	40 80 ff 09          	cmp    dil,0x9
     862:	0f 86 1f 07 00 00    	jbe    f87 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf87>
     868:	8d 79 9f             	lea    edi,[rcx-0x61]
     86b:	40 80 ff 05          	cmp    dil,0x5
     86f:	0f 87 cd 05 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     875:	83 e9 57             	sub    ecx,0x57
     878:	48 c1 e6 04          	shl    rsi,0x4
     87c:	48 63 c9             	movsxd rcx,ecx
     87f:	48 09 ce             	or     rsi,rcx
     882:	41 0f be 4c 24 30    	movsx  ecx,BYTE PTR [r12+0x30]
     888:	8d 79 d0             	lea    edi,[rcx-0x30]
     88b:	40 80 ff 09          	cmp    dil,0x9
     88f:	0f 86 ea 06 00 00    	jbe    f7f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf7f>
     895:	8d 79 9f             	lea    edi,[rcx-0x61]
     898:	40 80 ff 05          	cmp    dil,0x5
     89c:	0f 87 a0 05 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     8a2:	83 e9 57             	sub    ecx,0x57
     8a5:	48 c1 e6 04          	shl    rsi,0x4
     8a9:	48 63 c9             	movsxd rcx,ecx
     8ac:	48 09 ce             	or     rsi,rcx
     8af:	41 0f be 4c 24 31    	movsx  ecx,BYTE PTR [r12+0x31]
     8b5:	8d 79 d0             	lea    edi,[rcx-0x30]
     8b8:	40 80 ff 09          	cmp    dil,0x9
     8bc:	0f 86 b5 06 00 00    	jbe    f77 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf77>
     8c2:	8d 79 9f             	lea    edi,[rcx-0x61]
     8c5:	40 80 ff 05          	cmp    dil,0x5
     8c9:	0f 87 73 05 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     8cf:	83 e9 57             	sub    ecx,0x57
     8d2:	48 c1 e6 04          	shl    rsi,0x4
     8d6:	48 63 c9             	movsxd rcx,ecx
     8d9:	48 09 ce             	or     rsi,rcx
     8dc:	41 0f be 4c 24 32    	movsx  ecx,BYTE PTR [r12+0x32]
     8e2:	8d 79 d0             	lea    edi,[rcx-0x30]
     8e5:	40 80 ff 09          	cmp    dil,0x9
     8e9:	0f 86 20 06 00 00    	jbe    f0f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf0f>
     8ef:	8d 79 9f             	lea    edi,[rcx-0x61]
     8f2:	40 80 ff 05          	cmp    dil,0x5
     8f6:	0f 87 46 05 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     8fc:	83 e9 57             	sub    ecx,0x57
     8ff:	48 c1 e6 04          	shl    rsi,0x4
     903:	48 63 c9             	movsxd rcx,ecx
     906:	48 09 ce             	or     rsi,rcx
     909:	41 0f be 4c 24 33    	movsx  ecx,BYTE PTR [r12+0x33]
     90f:	8d 79 d0             	lea    edi,[rcx-0x30]
     912:	40 80 ff 09          	cmp    dil,0x9
     916:	0f 86 eb 05 00 00    	jbe    f07 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xf07>
     91c:	8d 79 9f             	lea    edi,[rcx-0x61]
     91f:	40 80 ff 05          	cmp    dil,0x5
     923:	0f 87 19 05 00 00    	ja     e42 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe42>
     929:	83 e9 57             	sub    ecx,0x57
     92c:	48 c1 e6 04          	shl    rsi,0x4
     930:	48 63 c9             	movsxd rcx,ecx
     933:	48 89 f3             	mov    rbx,rsi
     936:	48 09 cb             	or     rbx,rcx
     939:	b9 01 00 00 00       	mov    ecx,0x1
     93e:	80 7c 24 58 00       	cmp    BYTE PTR [rsp+0x58],0x0
     943:	88 4c 24 68          	mov    BYTE PTR [rsp+0x68],cl
     947:	0f 84 03 f7 ff ff    	je     50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
     94d:	84 d2                	test   dl,dl
     94f:	0f 84 fb f6 ff ff    	je     50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
     955:	4c 0b 5c 24 08       	or     r11,QWORD PTR [rsp+0x8]
     95a:	0f 84 f0 f6 ff ff    	je     50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
     960:	80 7c 24 68 00       	cmp    BYTE PTR [rsp+0x68],0x0
     965:	0f 84 e5 f6 ff ff    	je     50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
     96b:	48 85 db             	test   rbx,rbx
     96e:	0f 84 dc f6 ff ff    	je     50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
     974:	41 0f b6 54 24 35    	movzx  edx,BYTE PTR [r12+0x35]
     97a:	8d 4a d0             	lea    ecx,[rdx-0x30]
     97d:	80 f9 09             	cmp    cl,0x9
     980:	76 0c                	jbe    98e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x98e>
     982:	83 ea 61             	sub    edx,0x61
     985:	80 fa 05             	cmp    dl,0x5
     988:	0f 87 c2 f6 ff ff    	ja     50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
     98e:	41 0f b6 54 24 36    	movzx  edx,BYTE PTR [r12+0x36]
     994:	8d 4a d0             	lea    ecx,[rdx-0x30]
     997:	80 f9 09             	cmp    cl,0x9
     99a:	76 0c                	jbe    9a8 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9a8>
     99c:	83 ea 61             	sub    edx,0x61
     99f:	80 fa 05             	cmp    dl,0x5
     9a2:	0f 87 a8 f6 ff ff    	ja     50 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x50>
     9a8:	48 8d 44 24 40       	lea    rax,[rsp+0x40]
     9ad:	48 8d 54 24 38       	lea    rdx,[rsp+0x38]
     9b2:	48 8d bc 24 80 00 00 	lea    rdi,[rsp+0x80]
     9b9:	00 
     9ba:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 9c1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9c1>
     9c1:	c4 e1 f9 6e c0       	vmovq  xmm0,rax
     9c6:	48 8d 44 24 70       	lea    rax,[rsp+0x70]
     9cb:	48 c7 44 24 38 38 00 	mov    QWORD PTR [rsp+0x38],0x38
     9d2:	00 00 
     9d4:	c4 e3 f9 22 c2 01    	vpinsrq xmm0,xmm0,rdx,0x1
     9da:	48 89 c6             	mov    rsi,rax
     9dd:	ba 02 00 00 00       	mov    edx,0x2
     9e2:	48 89 44 24 28       	mov    QWORD PTR [rsp+0x28],rax
     9e7:	c5 f9 7f 44 24 70    	vmovdqa XMMWORD PTR [rsp+0x70],xmm0
     9ed:	e8 00 00 00 00       	call   9f2 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x9f2>
     9f2:	80 bc 24 90 00 00 00 	cmp    BYTE PTR [rsp+0x90],0x0
     9f9:	00 
     9fa:	0f 84 b7 05 00 00    	je     fb7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfb7>
     a00:	48 8b 94 24 80 00 00 	mov    rdx,QWORD PTR [rsp+0x80]
     a07:	00 
     a08:	48 85 d2             	test   rdx,rdx
     a0b:	0f 84 a6 05 00 00    	je     fb7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfb7>
     a11:	48 8b 8c 24 88 00 00 	mov    rcx,QWORD PTR [rsp+0x88]
     a18:	00 
     a19:	31 ff                	xor    edi,edi
     a1b:	48 89 7c 24 20       	mov    QWORD PTR [rsp+0x20],rdi
     a20:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
     a24:	eb 27                	jmp    a4d <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa4d>
     a26:	0f be 11             	movsx  edx,BYTE PTR [rcx]
     a29:	48 ff c1             	inc    rcx
     a2c:	8d 7a d0             	lea    edi,[rdx-0x30]
     a2f:	40 80 ff 09          	cmp    dil,0x9
     a33:	0f 87 7e 05 00 00    	ja     fb7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfb7>
     a39:	48 6b 44 24 20 0a    	imul   rax,QWORD PTR [rsp+0x20],0xa
     a3f:	83 ea 30             	sub    edx,0x30
     a42:	48 63 d2             	movsxd rdx,edx
     a45:	48 01 d0             	add    rax,rdx
     a48:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
     a4d:	48 39 ce             	cmp    rsi,rcx
     a50:	75 d4                	jne    a26 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa26>
     a52:	48 83 7c 24 20 00    	cmp    QWORD PTR [rsp+0x20],0x0
     a58:	ba 03 00 00 00       	mov    edx,0x3
     a5d:	0f 84 f2 f5 ff ff    	je     55 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x55>
     a63:	48 8b 74 24 28       	mov    rsi,QWORD PTR [rsp+0x28]
     a68:	48 8d bc 24 a0 00 00 	lea    rdi,[rsp+0xa0]
     a6f:	00 
     a70:	ba 02 00 00 00       	mov    edx,0x2
     a75:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # a7c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa7c>
     a7c:	e8 00 00 00 00       	call   a81 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xa81>
     a81:	80 bc 24 b0 00 00 00 	cmp    BYTE PTR [rsp+0xb0],0x0
     a88:	00 
     a89:	0f 84 32 05 00 00    	je     fc1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfc1>
     a8f:	48 8b 94 24 a0 00 00 	mov    rdx,QWORD PTR [rsp+0xa0]
     a96:	00 
     a97:	48 85 d2             	test   rdx,rdx
     a9a:	0f 84 21 05 00 00    	je     fc1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfc1>
     aa0:	48 8b 8c 24 a8 00 00 	mov    rcx,QWORD PTR [rsp+0xa8]
     aa7:	00 
     aa8:	48 8d 34 11          	lea    rsi,[rcx+rdx*1]
     aac:	31 d2                	xor    edx,edx
     aae:	48 89 54 24 18       	mov    QWORD PTR [rsp+0x18],rdx
     ab3:	eb 27                	jmp    adc <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xadc>
     ab5:	0f be 11             	movsx  edx,BYTE PTR [rcx]
     ab8:	48 ff c1             	inc    rcx
     abb:	8d 7a d0             	lea    edi,[rdx-0x30]
     abe:	40 80 ff 09          	cmp    dil,0x9
     ac2:	0f 87 f9 04 00 00    	ja     fc1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfc1>
     ac8:	48 6b 44 24 18 0a    	imul   rax,QWORD PTR [rsp+0x18],0xa
     ace:	83 ea 30             	sub    edx,0x30
     ad1:	48 63 d2             	movsxd rdx,edx
     ad4:	48 01 d0             	add    rax,rdx
     ad7:	48 89 44 24 18       	mov    QWORD PTR [rsp+0x18],rax
     adc:	48 39 ce             	cmp    rsi,rcx
     adf:	75 d4                	jne    ab5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xab5>
     ae1:	48 8b 44 24 18       	mov    rax,QWORD PTR [rsp+0x18]
     ae6:	48 8d 50 9c          	lea    rdx,[rax-0x64]
     aea:	48 81 fa f3 01 00 00 	cmp    rdx,0x1f3
     af1:	0f 87 ca 04 00 00    	ja     fc1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfc1>
     af7:	48 8b 74 24 28       	mov    rsi,QWORD PTR [rsp+0x28]
     afc:	48 8d bc 24 c0 00 00 	lea    rdi,[rsp+0xc0]
     b03:	00 
     b04:	ba 02 00 00 00       	mov    edx,0x2
     b09:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # b10 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb10>
     b10:	e8 00 00 00 00       	call   b15 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb15>
     b15:	80 bc 24 d0 00 00 00 	cmp    BYTE PTR [rsp+0xd0],0x0
     b1c:	00 
     b1d:	0f 84 a8 04 00 00    	je     fcb <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfcb>
     b23:	48 8b b4 24 c0 00 00 	mov    rsi,QWORD PTR [rsp+0xc0]
     b2a:	00 
     b2b:	48 85 f6             	test   rsi,rsi
     b2e:	0f 84 97 04 00 00    	je     fcb <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfcb>
     b34:	48 8b 8c 24 c8 00 00 	mov    rcx,QWORD PTR [rsp+0xc8]
     b3b:	00 
     b3c:	31 c0                	xor    eax,eax
     b3e:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
     b43:	48 01 ce             	add    rsi,rcx
     b46:	eb 27                	jmp    b6f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb6f>
     b48:	0f be 11             	movsx  edx,BYTE PTR [rcx]
     b4b:	48 ff c1             	inc    rcx
     b4e:	8d 7a d0             	lea    edi,[rdx-0x30]
     b51:	40 80 ff 09          	cmp    dil,0x9
     b55:	0f 87 70 04 00 00    	ja     fcb <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfcb>
     b5b:	48 6b 44 24 10 0a    	imul   rax,QWORD PTR [rsp+0x10],0xa
     b61:	83 ea 30             	sub    edx,0x30
     b64:	48 63 d2             	movsxd rdx,edx
     b67:	48 01 d0             	add    rax,rdx
     b6a:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
     b6f:	48 39 ce             	cmp    rsi,rcx
     b72:	75 d4                	jne    b48 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb48>
     b74:	41 8b 4e 18          	mov    ecx,DWORD PTR [r14+0x18]
     b78:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
     b7d:	ba 05 00 00 00       	mov    edx,0x5
     b82:	48 39 c1             	cmp    rcx,rax
     b85:	0f 82 ca f4 ff ff    	jb     55 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x55>
     b8b:	48 8b 74 24 28       	mov    rsi,QWORD PTR [rsp+0x28]
     b90:	48 8d bc 24 e0 00 00 	lea    rdi,[rsp+0xe0]
     b97:	00 
     b98:	ba 02 00 00 00       	mov    edx,0x2
     b9d:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # ba4 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xba4>
     ba4:	e8 00 00 00 00       	call   ba9 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xba9>
     ba9:	80 bc 24 f0 00 00 00 	cmp    BYTE PTR [rsp+0xf0],0x0
     bb0:	00 
     bb1:	74 4a                	je     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
     bb3:	48 8b b4 24 e0 00 00 	mov    rsi,QWORD PTR [rsp+0xe0]
     bba:	00 
     bbb:	48 8b 8c 24 e8 00 00 	mov    rcx,QWORD PTR [rsp+0xe8]
     bc2:	00 
     bc3:	48 85 f6             	test   rsi,rsi
     bc6:	74 35                	je     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
     bc8:	48 01 ce             	add    rsi,rcx
     bcb:	31 db                	xor    ebx,ebx
     bcd:	eb 1c                	jmp    beb <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbeb>
     bcf:	0f be 11             	movsx  edx,BYTE PTR [rcx]
     bd2:	48 ff c1             	inc    rcx
     bd5:	8d 7a d0             	lea    edi,[rdx-0x30]
     bd8:	40 80 ff 09          	cmp    dil,0x9
     bdc:	77 1f                	ja     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
     bde:	48 6b db 0a          	imul   rbx,rbx,0xa
     be2:	83 ea 30             	sub    edx,0x30
     be5:	48 63 d2             	movsxd rdx,edx
     be8:	48 01 d3             	add    rbx,rdx
     beb:	48 39 f1             	cmp    rcx,rsi
     bee:	75 df                	jne    bcf <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbcf>
     bf0:	41 8b 56 0c          	mov    edx,DWORD PTR [r14+0xc]
     bf4:	48 39 da             	cmp    rdx,rbx
     bf7:	0f 83 d8 03 00 00    	jae    fd5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfd5>
     bfd:	ba 06 00 00 00       	mov    edx,0x6
     c02:	e9 4e f4 ff ff       	jmp    55 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x55>
     c07:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
     c0e:	00 00 
     c10:	48 8d bc 24 40 01 00 	lea    rdi,[rsp+0x140]
     c17:	00 
     c18:	4c 89 e1             	mov    rcx,r12
     c1b:	41 ff d2             	call   r10
     c1e:	80 bc 24 81 01 00 00 	cmp    BYTE PTR [rsp+0x181],0x0
     c25:	00 
     c26:	0f 84 30 f4 ff ff    	je     5c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x5c>
     c2c:	49 8b 4f 08          	mov    rcx,QWORD PTR [r15+0x8]
     c30:	0f b6 59 20          	movzx  ebx,BYTE PTR [rcx+0x20]
     c34:	80 fb 01             	cmp    bl,0x1
     c37:	0f 86 83 01 00 00    	jbe    dc0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xdc0>
     c3d:	4c 8b a4 24 48 01 00 	mov    r12,QWORD PTR [rsp+0x148]
     c44:	00 
     c45:	44 0f b6 51 21       	movzx  r10d,BYTE PTR [rcx+0x21]
     c4a:	48 b8 f5 8c 1e de e0 	movabs rax,0x79d5f9e0de1e8cf5
     c51:	f9 d5 79 
     c54:	48 8b 71 28          	mov    rsi,QWORD PTR [rcx+0x28]
     c58:	44 0f b6 cb          	movzx  r9d,bl
     c5c:	4d 31 e2             	xor    r10,r12
     c5f:	0f 18 1e             	prefetcht2 BYTE PTR [rsi]
     c62:	4c 89 d2             	mov    rdx,r10
     c65:	c4 62 ab f6 d8       	mulx   r11,r10,rax
     c6a:	4c 89 d8             	mov    rax,r11
     c6d:	45 31 db             	xor    r11d,r11d
     c70:	4c 31 d0             	xor    rax,r10
     c73:	4c 8b 51 30          	mov    r10,QWORD PTR [rcx+0x30]
     c77:	c4 e2 e0 f5 d0       	bzhi   rdx,rax,rbx
     c7c:	48 c1 e8 39          	shr    rax,0x39
     c80:	62 f2 7d 08 7a c0    	vpbroadcastb xmm0,eax
     c86:	c5 fa 6f 0c 16       	vmovdqu xmm1,XMMWORD PTR [rsi+rdx*1]
     c8b:	48 8d 04 52          	lea    rax,[rdx+rdx*2]
     c8f:	41 0f 18 0c c2       	prefetcht0 BYTE PTR [r10+rax*8]
     c94:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
     c98:	c5 f9 d7 fa          	vpmovmskb edi,xmm2
     c9c:	85 ff                	test   edi,edi
     c9e:	0f 84 5c 01 00 00    	je     e00 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xe00>
     ca4:	f3 0f bc c7          	tzcnt  eax,edi
     ca8:	48 01 d0             	add    rax,rdx
     cab:	c4 e2 b0 f5 c0       	bzhi   rax,rax,r9
     cb0:	48 8d 04 40          	lea    rax,[rax+rax*2]
     cb4:	49 8d 1c c2          	lea    rbx,[r10+rax*8]
     cb8:	4c 39 23             	cmp    QWORD PTR [rbx],r12
     cbb:	0f 85 2f 01 00 00    	jne    df0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xdf0>
     cc1:	80 7b 08 00          	cmp    BYTE PTR [rbx+0x8],0x0
     cc5:	75 59                	jne    d20 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd20>
     cc7:	49 c7 45 00 00 00 00 	mov    QWORD PTR [r13+0x0],0x0
     cce:	00 
     ccf:	49 c7 45 08 00 00 00 	mov    QWORD PTR [r13+0x8],0x0
     cd6:	00 
     cd7:	49 c7 45 10 00 00 00 	mov    QWORD PTR [r13+0x10],0x0
     cde:	00 
     cdf:	41 c7 45 18 c8 00 00 	mov    DWORD PTR [r13+0x18],0xc8
     ce6:	00 
     ce7:	49 c7 45 1c 10 27 00 	mov    QWORD PTR [r13+0x1c],0x2710
     cee:	00 
     cef:	49 c7 45 28 00 00 00 	mov    QWORD PTR [r13+0x28],0x0
     cf6:	00 
     cf7:	49 c7 45 30 00 00 00 	mov    QWORD PTR [r13+0x30],0x0
     cfe:	00 
     cff:	49 c7 45 38 00 00 00 	mov    QWORD PTR [r13+0x38],0x0
     d06:	00 
     d07:	49 c7 45 40 00 00 00 	mov    QWORD PTR [r13+0x40],0x0
     d0e:	00 
     d0f:	66 41 c7 45 48 07 00 	mov    WORD PTR [r13+0x48],0x7
     d16:	e9 70 f3 ff ff       	jmp    8b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x8b>
     d1b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
     d20:	48 8d 79 50          	lea    rdi,[rcx+0x50]
     d24:	48 8d b4 24 60 01 00 	lea    rsi,[rsp+0x160]
     d2b:	00 
     d2c:	e8 00 00 00 00       	call   d31 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd31>
     d31:	48 89 d7             	mov    rdi,rdx
     d34:	48 89 c2             	mov    rdx,rax
     d37:	31 c0                	xor    eax,eax
     d39:	48 85 d2             	test   rdx,rdx
     d3c:	74 03                	je     d41 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xd41>
     d3e:	8b 47 20             	mov    eax,DWORD PTR [rdi+0x20]
     d41:	c5 f9 6e 5b 10       	vmovd  xmm3,DWORD PTR [rbx+0x10]
     d46:	c5 f9 6f bc 24 40 01 	vmovdqa xmm7,XMMWORD PTR [rsp+0x140]
     d4d:	00 00 
     d4f:	66 41 c7 45 48 00 01 	mov    WORD PTR [r13+0x48],0x100
     d56:	c4 e3 61 22 c0 01    	vpinsrd xmm0,xmm3,eax,0x1
     d5c:	48 8b 84 24 50 01 00 	mov    rax,QWORD PTR [rsp+0x150]
     d63:	00 
     d64:	c4 c1 7a 7f 7d 00    	vmovdqu XMMWORD PTR [r13+0x0],xmm7
     d6a:	c4 c1 79 d6 45 1c    	vmovq  QWORD PTR [r13+0x1c],xmm0
     d70:	49 89 45 10          	mov    QWORD PTR [r13+0x10],rax
     d74:	8b 84 24 58 01 00 00 	mov    eax,DWORD PTR [rsp+0x158]
     d7b:	41 89 45 18          	mov    DWORD PTR [r13+0x18],eax
     d7f:	48 8b 84 24 60 01 00 	mov    rax,QWORD PTR [rsp+0x160]
     d86:	00 
     d87:	49 89 45 28          	mov    QWORD PTR [r13+0x28],rax
     d8b:	48 8b 84 24 68 01 00 	mov    rax,QWORD PTR [rsp+0x168]
     d92:	00 
     d93:	49 89 45 30          	mov    QWORD PTR [r13+0x30],rax
     d97:	48 8b 84 24 70 01 00 	mov    rax,QWORD PTR [rsp+0x170]
     d9e:	00 
     d9f:	49 89 45 38          	mov    QWORD PTR [r13+0x38],rax
     da3:	48 8b 84 24 78 01 00 	mov    rax,QWORD PTR [rsp+0x178]
     daa:	00 
     dab:	49 89 45 40          	mov    QWORD PTR [r13+0x40],rax
     daf:	e9 d7 f2 ff ff       	jmp    8b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x8b>
     db4:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
     dbb:	00 00 00 00 
     dbf:	90                   	nop
     dc0:	48 8b 41 20          	mov    rax,QWORD PTR [rcx+0x20]
     dc4:	48 c1 e8 11          	shr    rax,0x11
     dc8:	0f 84 f9 fe ff ff    	je     cc7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xcc7>
     dce:	48 8b 59 30          	mov    rbx,QWORD PTR [rcx+0x30]
     dd2:	48 8b 84 24 48 01 00 	mov    rax,QWORD PTR [rsp+0x148]
     dd9:	00 
     dda:	48 39 03             	cmp    QWORD PTR [rbx],rax
     ddd:	0f 84 de fe ff ff    	je     cc1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xcc1>
     de3:	e9 df fe ff ff       	jmp    cc7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xcc7>
     de8:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
     def:	00 
     df0:	c4 e2 40 f3 cf       	blsr   edi,edi
     df5:	0f 85 a9 fe ff ff    	jne    ca4 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xca4>
     dfb:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
     e00:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
     e05:	c5 f9 d7 c1          	vpmovmskb eax,xmm1
     e09:	85 c0                	test   eax,eax
     e0b:	0f 85 b6 fe ff ff    	jne    cc7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xcc7>
     e11:	49 83 c3 10          	add    r11,0x10
     e15:	4c 01 da             	add    rdx,r11
     e18:	c4 e2 b0 f5 d2       	bzhi   rdx,rdx,r9
     e1d:	e9 64 fe ff ff       	jmp    c86 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xc86>
     e22:	83 ea 30             	sub    edx,0x30
     e25:	e9 c0 f2 ff ff       	jmp    ea <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xea>
     e2a:	83 e9 30             	sub    ecx,0x30
     e2d:	e9 5e f8 ff ff       	jmp    690 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x690>
     e32:	83 ea 30             	sub    edx,0x30
     e35:	e9 83 f5 ff ff       	jmp    3bd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x3bd>
     e3a:	83 e9 30             	sub    ecx,0x30
     e3d:	e9 74 f8 ff ff       	jmp    6b6 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x6b6>
     e42:	31 c9                	xor    ecx,ecx
     e44:	e9 f5 fa ff ff       	jmp    93e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x93e>
     e49:	83 e9 30             	sub    ecx,0x30
     e4c:	e9 73 f9 ff ff       	jmp    7c4 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x7c4>
     e51:	83 e9 30             	sub    ecx,0x30
     e54:	e9 3e f9 ff ff       	jmp    797 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x797>
     e59:	83 e9 30             	sub    ecx,0x30
     e5c:	e9 09 f9 ff ff       	jmp    76a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x76a>
     e61:	83 e9 30             	sub    ecx,0x30
     e64:	e9 d4 f8 ff ff       	jmp    73d <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x73d>
     e69:	83 e9 30             	sub    ecx,0x30
     e6c:	e9 9f f8 ff ff       	jmp    710 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x710>
     e71:	83 e9 30             	sub    ecx,0x30
     e74:	e9 6a f8 ff ff       	jmp    6e3 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x6e3>
     e79:	31 d2                	xor    edx,edx
     e7b:	e9 ed f7 ff ff       	jmp    66d <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x66d>
     e80:	83 e9 30             	sub    ecx,0x30
     e83:	e9 88 f5 ff ff       	jmp    410 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x410>
     e88:	83 e9 30             	sub    ecx,0x30
     e8b:	e9 53 f5 ff ff       	jmp    3e3 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x3e3>
     e90:	83 e9 30             	sub    ecx,0x30
     e93:	e9 59 f6 ff ff       	jmp    4f1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x4f1>
     e98:	83 e9 30             	sub    ecx,0x30
     e9b:	e9 24 f6 ff ff       	jmp    4c4 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x4c4>
     ea0:	83 e9 30             	sub    ecx,0x30
     ea3:	e9 ef f5 ff ff       	jmp    497 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x497>
     ea8:	83 e9 30             	sub    ecx,0x30
     eab:	e9 ba f5 ff ff       	jmp    46a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x46a>
     eb0:	83 e9 30             	sub    ecx,0x30
     eb3:	e9 85 f5 ff ff       	jmp    43d <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x43d>
     eb8:	83 e9 30             	sub    ecx,0x30
     ebb:	e9 aa f2 ff ff       	jmp    16a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x16a>
     ec0:	83 e9 30             	sub    ecx,0x30
     ec3:	e9 75 f2 ff ff       	jmp    13d <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x13d>
     ec8:	83 e9 30             	sub    ecx,0x30
     ecb:	e9 40 f2 ff ff       	jmp    110 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x110>
     ed0:	31 d2                	xor    edx,edx
     ed2:	e9 c1 f4 ff ff       	jmp    398 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x398>
     ed7:	83 e9 30             	sub    ecx,0x30
     eda:	e9 3f f3 ff ff       	jmp    21e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x21e>
     edf:	83 e9 30             	sub    ecx,0x30
     ee2:	e9 0a f3 ff ff       	jmp    1f1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1f1>
     ee7:	83 e9 30             	sub    ecx,0x30
     eea:	e9 d5 f2 ff ff       	jmp    1c4 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1c4>
     eef:	83 e9 30             	sub    ecx,0x30
     ef2:	e9 a0 f2 ff ff       	jmp    197 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x197>
     ef7:	83 e9 30             	sub    ecx,0x30
     efa:	e9 1f f9 ff ff       	jmp    81e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x81e>
     eff:	83 e9 30             	sub    ecx,0x30
     f02:	e9 ea f8 ff ff       	jmp    7f1 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x7f1>
     f07:	83 e9 30             	sub    ecx,0x30
     f0a:	e9 1d fa ff ff       	jmp    92c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x92c>
     f0f:	83 e9 30             	sub    ecx,0x30
     f12:	e9 e8 f9 ff ff       	jmp    8ff <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x8ff>
     f17:	83 e9 30             	sub    ecx,0x30
     f1a:	e9 b3 f3 ff ff       	jmp    2d2 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2d2>
     f1f:	83 e9 30             	sub    ecx,0x30
     f22:	e9 7e f3 ff ff       	jmp    2a5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2a5>
     f27:	83 e9 30             	sub    ecx,0x30
     f2a:	e9 49 f3 ff ff       	jmp    278 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x278>
     f2f:	83 e9 30             	sub    ecx,0x30
     f32:	e9 14 f3 ff ff       	jmp    24b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x24b>
     f37:	83 e9 30             	sub    ecx,0x30
     f3a:	e9 47 f4 ff ff       	jmp    386 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x386>
     f3f:	83 e9 30             	sub    ecx,0x30
     f42:	e9 12 f4 ff ff       	jmp    359 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x359>
     f47:	83 e9 30             	sub    ecx,0x30
     f4a:	e9 dd f3 ff ff       	jmp    32c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x32c>
     f4f:	83 e9 30             	sub    ecx,0x30
     f52:	e9 a8 f3 ff ff       	jmp    2ff <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2ff>
     f57:	83 e9 30             	sub    ecx,0x30
     f5a:	e9 fa f6 ff ff       	jmp    659 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x659>
     f5f:	83 e9 30             	sub    ecx,0x30
     f62:	e9 b7 f5 ff ff       	jmp    51e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x51e>
     f67:	83 e9 30             	sub    ecx,0x30
     f6a:	e9 09 f6 ff ff       	jmp    578 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x578>
     f6f:	83 e9 30             	sub    ecx,0x30
     f72:	e9 d4 f5 ff ff       	jmp    54b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x54b>
     f77:	83 e9 30             	sub    ecx,0x30
     f7a:	e9 53 f9 ff ff       	jmp    8d2 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x8d2>
     f7f:	83 e9 30             	sub    ecx,0x30
     f82:	e9 1e f9 ff ff       	jmp    8a5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x8a5>
     f87:	83 e9 30             	sub    ecx,0x30
     f8a:	e9 e9 f8 ff ff       	jmp    878 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x878>
     f8f:	83 e9 30             	sub    ecx,0x30
     f92:	e9 b4 f8 ff ff       	jmp    84b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x84b>
     f97:	83 e9 30             	sub    ecx,0x30
     f9a:	e9 8d f6 ff ff       	jmp    62c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x62c>
     f9f:	83 e9 30             	sub    ecx,0x30
     fa2:	e9 58 f6 ff ff       	jmp    5ff <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x5ff>
     fa7:	83 e9 30             	sub    ecx,0x30
     faa:	e9 23 f6 ff ff       	jmp    5d2 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x5d2>
     faf:	83 e9 30             	sub    ecx,0x30
     fb2:	e9 ee f5 ff ff       	jmp    5a5 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x5a5>
     fb7:	ba 03 00 00 00       	mov    edx,0x3
     fbc:	e9 94 f0 ff ff       	jmp    55 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x55>
     fc1:	ba 04 00 00 00       	mov    edx,0x4
     fc6:	e9 8a f0 ff ff       	jmp    55 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x55>
     fcb:	ba 05 00 00 00       	mov    edx,0x5
     fd0:	e9 80 f0 ff ff       	jmp    55 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x55>
     fd5:	48 8b 74 24 28       	mov    rsi,QWORD PTR [rsp+0x28]
     fda:	48 8d bc 24 00 01 00 	lea    rdi,[rsp+0x100]
     fe1:	00 
     fe2:	ba 02 00 00 00       	mov    edx,0x2
     fe7:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # fee <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xfee>
     fee:	e8 00 00 00 00       	call   ff3 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xff3>
     ff3:	80 bc 24 10 01 00 00 	cmp    BYTE PTR [rsp+0x110],0x0
     ffa:	00 
     ffb:	0f 84 fc fb ff ff    	je     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
    1001:	48 8b b4 24 00 01 00 	mov    rsi,QWORD PTR [rsp+0x100]
    1008:	00 
    1009:	48 8b 8c 24 08 01 00 	mov    rcx,QWORD PTR [rsp+0x108]
    1010:	00 
    1011:	48 85 f6             	test   rsi,rsi
    1014:	0f 84 e3 fb ff ff    	je     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
    101a:	48 01 ce             	add    rsi,rcx
    101d:	45 31 f6             	xor    r14d,r14d
    1020:	eb 21                	jmp    1043 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1043>
    1022:	0f be 11             	movsx  edx,BYTE PTR [rcx]
    1025:	48 ff c1             	inc    rcx
    1028:	8d 7a d0             	lea    edi,[rdx-0x30]
    102b:	40 80 ff 09          	cmp    dil,0x9
    102f:	0f 87 c8 fb ff ff    	ja     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
    1035:	4d 6b d6 0a          	imul   r10,r14,0xa
    1039:	83 ea 30             	sub    edx,0x30
    103c:	48 63 d2             	movsxd rdx,edx
    103f:	4d 8d 34 12          	lea    r14,[r10+rdx*1]
    1043:	48 39 f1             	cmp    rcx,rsi
    1046:	75 da                	jne    1022 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1022>
    1048:	49 83 fe 03          	cmp    r14,0x3
    104c:	0f 87 ab fb ff ff    	ja     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
    1052:	48 8b 74 24 28       	mov    rsi,QWORD PTR [rsp+0x28]
    1057:	48 8d bc 24 20 01 00 	lea    rdi,[rsp+0x120]
    105e:	00 
    105f:	ba 04 00 00 00       	mov    edx,0x4
    1064:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 106b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x106b>
    106b:	e8 00 00 00 00       	call   1070 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1070>
    1070:	80 bc 24 30 01 00 00 	cmp    BYTE PTR [rsp+0x130],0x0
    1077:	00 
    1078:	0f 84 7f fb ff ff    	je     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
    107e:	48 8b 54 24 38       	mov    rdx,QWORD PTR [rsp+0x38]
    1083:	48 8b 7c 24 40       	mov    rdi,QWORD PTR [rsp+0x40]
    1088:	48 83 c9 ff          	or     rcx,0xffffffffffffffff
    108c:	4c 89 e6             	mov    rsi,r12
    108f:	e8 00 00 00 00       	call   1094 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1094>
    1094:	48 89 c1             	mov    rcx,rax
    1097:	48 85 c0             	test   rax,rax
    109a:	0f 84 5d fb ff ff    	je     bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
    10a0:	80 3a 2f             	cmp    BYTE PTR [rdx],0x2f
    10a3:	0f 85 54 fb ff ff    	jne    bfd <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xbfd>
    10a9:	48 8b 84 24 20 01 00 	mov    rax,QWORD PTR [rsp+0x120]
    10b0:	00 
    10b1:	c5 fa 7e 64 24 08    	vmovq  xmm4,QWORD PTR [rsp+0x8]
    10b7:	c5 fa 7e 6c 24 10    	vmovq  xmm5,QWORD PTR [rsp+0x10]
    10bd:	48 89 8c 24 70 01 00 	mov    QWORD PTR [rsp+0x170],rcx
    10c4:	00 
    10c5:	c4 e3 d9 22 44 24 20 	vpinsrq xmm0,xmm4,QWORD PTR [rsp+0x20],0x1
    10cc:	01 
    10cd:	c5 fa 7e 74 24 18    	vmovq  xmm6,QWORD PTR [rsp+0x18]
    10d3:	48 89 94 24 78 01 00 	mov    QWORD PTR [rsp+0x178],rdx
    10da:	00 
    10db:	66 c7 84 24 80 01 00 	mov    WORD PTR [rsp+0x180],0x100
    10e2:	00 00 01 
    10e5:	48 89 84 24 60 01 00 	mov    QWORD PTR [rsp+0x160],rax
    10ec:	00 
    10ed:	48 8b 84 24 28 01 00 	mov    rax,QWORD PTR [rsp+0x128]
    10f4:	00 
    10f5:	c5 f9 7f 84 24 40 01 	vmovdqa XMMWORD PTR [rsp+0x140],xmm0
    10fc:	00 00 
    10fe:	c4 e3 d1 22 c3 01    	vpinsrq xmm0,xmm5,rbx,0x1
    1104:	62 f2 7e 08 35 c0    	vpmovqd xmm0,xmm0
    110a:	c5 f9 d6 84 24 50 01 	vmovq  QWORD PTR [rsp+0x150],xmm0
    1111:	00 00 
    1113:	c4 c3 c9 22 c6 01    	vpinsrq xmm0,xmm6,r14,0x1
    1119:	62 f2 7e 08 34 c0    	vpmovqw xmm0,xmm0
    111f:	48 89 84 24 68 01 00 	mov    QWORD PTR [rsp+0x168],rax
    1126:	00 
    1127:	c5 f9 7e 84 24 58 01 	vmovd  DWORD PTR [rsp+0x158],xmm0
    112e:	00 00 
    1130:	e9 f7 fa ff ff       	jmp    c2c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xc2c>

Disassembly of section .text.unlikely._ZNK7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCase14IngestStatusOrESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]>:
   0:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
   3:	40 f6 c7 01          	test   dil,0x1
   7:	75 1b                	jne    24 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x24>
   9:	c5 f8 77             	vzeroupper
   c:	e8 00 00 00 00       	call   11 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x11>
  11:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
  16:	48 83 ff 01          	cmp    rdi,0x1
  1a:	75 0d                	jne    29 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x29>
  1c:	4c 89 e7             	mov    rdi,r12
  1f:	e8 00 00 00 00       	call   24 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x24>
  24:	c5 f8 77             	vzeroupper
  27:	eb e8                	jmp    11 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x11>
  29:	40 f6 c7 01          	test   dil,0x1
  2d:	75 ed                	jne    1c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x1c>
  2f:	e8 00 00 00 00       	call   34 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x34>
  34:	eb e6                	jmp    1c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const [clone .cold]+0x1c>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_127ProductionWireIngestUseCase14IngestStatusOrESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 54                	push   r12
   a:	49 89 f4             	mov    r12,rsi
   d:	53                   	push   rbx
   e:	48 81 ec b0 00 00 00 	sub    rsp,0xb0
  15:	49 8b 44 24 10       	mov    rax,QWORD PTR [r12+0x10]
  1a:	48 89 d6             	mov    rsi,rdx
  1d:	48 89 fb             	mov    rbx,rdi
  20:	48 8b 10             	mov    rdx,QWORD PTR [rax]
  23:	4c 8b 42 18          	mov    r8,QWORD PTR [rdx+0x18]
  27:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 2e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x2e>
  2e:	49 39 d0             	cmp    r8,rdx
  31:	0f 85 99 01 00 00    	jne    1d0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1d0>
  37:	48 8b 40 08          	mov    rax,QWORD PTR [rax+0x8]
  3b:	48 89 ca             	mov    rdx,rcx
  3e:	48 8d 7c 24 60       	lea    rdi,[rsp+0x60]
  43:	48 89 c1             	mov    rcx,rax
  46:	e8 00 00 00 00       	call   4b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x4b>
  4b:	80 bc 24 a1 00 00 00 	cmp    BYTE PTR [rsp+0xa1],0x0
  52:	00 
  53:	0f 84 07 01 00 00    	je     160 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x160>
  59:	62 f1 fe 48 6f a4 24 	vmovdqu64 zmm4,ZMMWORD PTR [rsp+0x60]
  60:	60 00 00 00 
  64:	48 c7 44 24 10 01 00 	mov    QWORD PTR [rsp+0x10],0x1
  6b:	00 00 
  6d:	62 f1 fe 48 7f a4 24 	vmovdqu64 ZMMWORD PTR [rsp+0x18],zmm4
  74:	18 00 00 00 
  78:	c5 f8 77             	vzeroupper
  7b:	49 8b 4c 24 08       	mov    rcx,QWORD PTR [r12+0x8]
  80:	0f b6 41 20          	movzx  eax,BYTE PTR [rcx+0x20]
  84:	3c 01                	cmp    al,0x1
  86:	0f 86 94 01 00 00    	jbe    220 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x220>
  8c:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
  91:	44 0f b6 41 21       	movzx  r8d,BYTE PTR [rcx+0x21]
  96:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
  9d:	f9 d5 79 
  a0:	48 8b 71 28          	mov    rsi,QWORD PTR [rcx+0x28]
  a4:	45 31 db             	xor    r11d,r11d
  a7:	4d 31 d0             	xor    r8,r10
  aa:	0f 18 1e             	prefetcht2 BYTE PTR [rsi]
  ad:	c4 42 bb f6 c8       	mulx   r9,r8,r8
  b2:	4c 89 ca             	mov    rdx,r9
  b5:	4c 8b 49 30          	mov    r9,QWORD PTR [rcx+0x30]
  b9:	4c 31 c2             	xor    rdx,r8
  bc:	44 0f b6 c0          	movzx  r8d,al
  c0:	c4 e2 f8 f5 c2       	bzhi   rax,rdx,rax
  c5:	48 c1 ea 39          	shr    rdx,0x39
  c9:	62 f2 7d 08 7a c2    	vpbroadcastb xmm0,edx
  cf:	c5 fa 6f 0c 06       	vmovdqu xmm1,XMMWORD PTR [rsi+rax*1]
  d4:	48 8d 14 40          	lea    rdx,[rax+rax*2]
  d8:	41 0f 18 0c d1       	prefetcht0 BYTE PTR [r9+rdx*8]
  dd:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
  e1:	c5 f9 d7 fa          	vpmovmskb edi,xmm2
  e5:	85 ff                	test   edi,edi
  e7:	0f 84 23 02 00 00    	je     310 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x310>
  ed:	f3 0f bc d7          	tzcnt  edx,edi
  f1:	48 01 c2             	add    rdx,rax
  f4:	c4 e2 b8 f5 d2       	bzhi   rdx,rdx,r8
  f9:	48 8d 14 52          	lea    rdx,[rdx+rdx*2]
  fd:	4d 8d 24 d1          	lea    r12,[r9+rdx*8]
 101:	4d 39 14 24          	cmp    QWORD PTR [r12],r10
 105:	0f 85 f5 01 00 00    	jne    300 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x300>
 10b:	41 80 7c 24 08 00    	cmp    BYTE PTR [r12+0x8],0x0
 111:	0f 85 39 01 00 00    	jne    250 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x250>
 117:	48 8d 7c 24 60       	lea    rdi,[rsp+0x60]
 11c:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 123 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x123>
 123:	be 1e 00 00 00       	mov    esi,0x1e
 128:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 12f <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x12f>
 12f:	e8 00 00 00 00       	call   134 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x134>
 134:	48 8b 44 24 60       	mov    rax,QWORD PTR [rsp+0x60]
 139:	48 89 03             	mov    QWORD PTR [rbx],rax
 13c:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
 141:	48 83 ff 01          	cmp    rdi,0x1
 145:	75 69                	jne    1b0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1b0>
 147:	48 81 c4 b0 00 00 00 	add    rsp,0xb0
 14e:	48 89 d8             	mov    rax,rbx
 151:	5b                   	pop    rbx
 152:	41 5c                	pop    r12
 154:	5d                   	pop    rbp
 155:	c3                   	ret
 156:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 15d:	00 00 00 
 160:	80 bc 24 a0 00 00 00 	cmp    BYTE PTR [rsp+0xa0],0x7
 167:	07 
 168:	48 8d 7c 24 08       	lea    rdi,[rsp+0x8]
 16d:	0f 84 7d 00 00 00    	je     1f0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1f0>
 173:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 17a <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x17a>
 17a:	be 22 00 00 00       	mov    esi,0x22
 17f:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 186 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x186>
 186:	e8 00 00 00 00       	call   18b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x18b>
 18b:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 190:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 195:	48 89 03             	mov    QWORD PTR [rbx],rax
 198:	a8 01                	test   al,0x1
 19a:	75 ab                	jne    147 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x147>
 19c:	f0 ff 00             	lock inc DWORD PTR [rax]
 19f:	48 83 3b 01          	cmp    QWORD PTR [rbx],0x1
 1a3:	75 97                	jne    13c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x13c>
 1a5:	48 89 df             	mov    rdi,rbx
 1a8:	e8 00 00 00 00       	call   1ad <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1ad>
 1ad:	eb 8d                	jmp    13c <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x13c>
 1af:	90                   	nop
 1b0:	40 f6 c7 01          	test   dil,0x1
 1b4:	75 91                	jne    147 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x147>
 1b6:	e8 00 00 00 00       	call   1bb <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1bb>
 1bb:	48 81 c4 b0 00 00 00 	add    rsp,0xb0
 1c2:	48 89 d8             	mov    rax,rbx
 1c5:	5b                   	pop    rbx
 1c6:	41 5c                	pop    r12
 1c8:	5d                   	pop    rbp
 1c9:	c3                   	ret
 1ca:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 1d0:	48 89 f2             	mov    rdx,rsi
 1d3:	48 8d 7c 24 10       	lea    rdi,[rsp+0x10]
 1d8:	48 89 c6             	mov    rsi,rax
 1db:	41 ff d0             	call   r8
 1de:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 1e3:	48 83 f8 01          	cmp    rax,0x1
 1e7:	75 ac                	jne    195 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x195>
 1e9:	e9 8d fe ff ff       	jmp    7b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x7b>
 1ee:	66 90                	xchg   ax,ax
 1f0:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 1f7 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x1f7>
 1f7:	be 1e 00 00 00       	mov    esi,0x1e
 1fc:	48 8d 15 00 00 00 00 	lea    rdx,[rip+0x0]        # 203 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x203>
 203:	e8 00 00 00 00       	call   208 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x208>
 208:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 20d:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
 212:	e9 7e ff ff ff       	jmp    195 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x195>
 217:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
 21e:	00 00 
 220:	48 8b 41 20          	mov    rax,QWORD PTR [rcx+0x20]
 224:	48 c1 e8 11          	shr    rax,0x11
 228:	0f 84 e9 fe ff ff    	je     117 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x117>
 22e:	4c 8b 61 30          	mov    r12,QWORD PTR [rcx+0x30]
 232:	48 8b 44 24 20       	mov    rax,QWORD PTR [rsp+0x20]
 237:	49 39 04 24          	cmp    QWORD PTR [r12],rax
 23b:	0f 84 ca fe ff ff    	je     10b <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x10b>
 241:	e9 d1 fe ff ff       	jmp    117 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x117>
 246:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
 24d:	00 00 00 
 250:	48 8d 79 50          	lea    rdi,[rcx+0x50]
 254:	48 8d 74 24 38       	lea    rsi,[rsp+0x38]
 259:	e8 00 00 00 00       	call   25e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x25e>
 25e:	48 89 d7             	mov    rdi,rdx
 261:	48 89 c2             	mov    rdx,rax
 264:	31 c0                	xor    eax,eax
 266:	48 85 d2             	test   rdx,rdx
 269:	74 03                	je     26e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x26e>
 26b:	8b 47 20             	mov    eax,DWORD PTR [rdi+0x20]
 26e:	48 8b 54 24 28       	mov    rdx,QWORD PTR [rsp+0x28]
 273:	c4 c1 79 6e 5c 24 10 	vmovd  xmm3,DWORD PTR [r12+0x10]
 27a:	c5 fa 6f 6c 24 18    	vmovdqu xmm5,XMMWORD PTR [rsp+0x18]
 280:	48 c7 03 01 00 00 00 	mov    QWORD PTR [rbx],0x1
 287:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
 28c:	48 89 54 24 70       	mov    QWORD PTR [rsp+0x70],rdx
 291:	8b 54 24 30          	mov    edx,DWORD PTR [rsp+0x30]
 295:	c4 e3 61 22 c0 01    	vpinsrd xmm0,xmm3,eax,0x1
 29b:	c5 f9 7f 6c 24 60    	vmovdqa XMMWORD PTR [rsp+0x60],xmm5
 2a1:	48 8b 44 24 50       	mov    rax,QWORD PTR [rsp+0x50]
 2a6:	c5 f9 d6 44 24 7c    	vmovq  QWORD PTR [rsp+0x7c],xmm0
 2ac:	89 54 24 78          	mov    DWORD PTR [rsp+0x78],edx
 2b0:	48 8b 54 24 38       	mov    rdx,QWORD PTR [rsp+0x38]
 2b5:	48 89 84 24 a0 00 00 	mov    QWORD PTR [rsp+0xa0],rax
 2bc:	00 
 2bd:	48 89 43 48          	mov    QWORD PTR [rbx+0x48],rax
 2c1:	48 89 94 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdx
 2c8:	00 
 2c9:	48 8b 54 24 40       	mov    rdx,QWORD PTR [rsp+0x40]
 2ce:	48 89 94 24 90 00 00 	mov    QWORD PTR [rsp+0x90],rdx
 2d5:	00 
 2d6:	48 8b 54 24 48       	mov    rdx,QWORD PTR [rsp+0x48]
 2db:	48 89 94 24 98 00 00 	mov    QWORD PTR [rsp+0x98],rdx
 2e2:	00 
 2e3:	62 f1 fe 48 6f b4 24 	vmovdqu64 zmm6,ZMMWORD PTR [rsp+0x60]
 2ea:	60 00 00 00 
 2ee:	62 f1 fe 48 7f b3 08 	vmovdqu64 ZMMWORD PTR [rbx+0x8],zmm6
 2f5:	00 00 00 
 2f8:	c5 f8 77             	vzeroupper
 2fb:	e9 41 fe ff ff       	jmp    141 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x141>
 300:	c4 e2 40 f3 cf       	blsr   edi,edi
 305:	0f 85 e2 fd ff ff    	jne    ed <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xed>
 30b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 310:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 315:	c5 f9 d7 d1          	vpmovmskb edx,xmm1
 319:	85 d2                	test   edx,edx
 31b:	0f 85 f6 fd ff ff    	jne    117 <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x117>
 321:	49 83 c3 10          	add    r11,0x10
 325:	4c 01 d8             	add    rax,r11
 328:	c4 e2 b8 f5 c0       	bzhi   rax,rax,r8
 32d:	e9 9d fd ff ff       	jmp    cf <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0xcf>
 332:	f3 0f 1e fa          	endbr64
 336:	49 89 c4             	mov    r12,rax
 339:	e9 00 00 00 00       	jmp    33e <hotpath::episode21::(anonymous namespace)::ProductionWireIngestUseCase::IngestStatusOr(std::basic_string_view<char, std::char_traits<char> >) const+0x33e>
 33e:	f3 0f 1e fa          	endbr64
 342:	49 89 c4             	mov    r12,rax
 345:	c5 f8 77             	vzeroupper
 348:	e9 00 00 00 00       	jmp    34d <.LC8+0x33a>

Disassembly of section .text._ZNK7hotpath9episode2112_GLOBAL__N_131ProductionWireIngressController14HandleExpectedESt17basic_string_viewIcSt11char_traitsIcEE:

0000000000000000 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const>:
   0:	f3 0f 1e fa          	endbr64
   4:	55                   	push   rbp
   5:	48 89 e5             	mov    rbp,rsp
   8:	41 54                	push   r12
   a:	53                   	push   rbx
   b:	48 89 fb             	mov    rbx,rdi
   e:	48 83 ec 50          	sub    rsp,0x50
  12:	48 85 d2             	test   rdx,rdx
  15:	74 0d                	je     24 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x24>
  17:	48 89 c8             	mov    rax,rcx
  1a:	48 8b 4e 08          	mov    rcx,QWORD PTR [rsi+0x8]
  1e:	48 39 51 10          	cmp    QWORD PTR [rcx+0x10],rdx
  22:	73 5c                	jae    80 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x80>
  24:	48 c7 03 00 00 00 00 	mov    QWORD PTR [rbx],0x0
  2b:	48 c7 43 08 00 00 00 	mov    QWORD PTR [rbx+0x8],0x0
  32:	00 
  33:	48 c7 43 10 00 00 00 	mov    QWORD PTR [rbx+0x10],0x0
  3a:	00 
  3b:	c7 43 18 c8 00 00 00 	mov    DWORD PTR [rbx+0x18],0xc8
  42:	48 c7 43 1c 10 27 00 	mov    QWORD PTR [rbx+0x1c],0x2710
  49:	00 
  4a:	48 c7 43 28 00 00 00 	mov    QWORD PTR [rbx+0x28],0x0
  51:	00 
  52:	48 c7 43 30 00 00 00 	mov    QWORD PTR [rbx+0x30],0x0
  59:	00 
  5a:	48 c7 43 38 00 00 00 	mov    QWORD PTR [rbx+0x38],0x0
  61:	00 
  62:	48 c7 43 40 00 00 00 	mov    QWORD PTR [rbx+0x40],0x0
  69:	00 
  6a:	66 c7 43 48 01 00    	mov    WORD PTR [rbx+0x48],0x1
  70:	48 83 c4 50          	add    rsp,0x50
  74:	48 89 d8             	mov    rax,rbx
  77:	5b                   	pop    rbx
  78:	41 5c                	pop    r12
  7a:	5d                   	pop    rbp
  7b:	c3                   	ret
  7c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
  80:	4c 8b 66 10          	mov    r12,QWORD PTR [rsi+0x10]
  84:	49 8b 0c 24          	mov    rcx,QWORD PTR [r12]
  88:	4c 8b 41 20          	mov    r8,QWORD PTR [rcx+0x20]
  8c:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # 93 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x93>
  93:	49 39 c8             	cmp    r8,rcx
  96:	0f 85 a4 01 00 00    	jne    240 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x240>
  9c:	49 8b 74 24 10       	mov    rsi,QWORD PTR [r12+0x10]
  a1:	48 89 e7             	mov    rdi,rsp
  a4:	48 8b 0e             	mov    rcx,QWORD PTR [rsi]
  a7:	4c 8b 41 20          	mov    r8,QWORD PTR [rcx+0x20]
  ab:	48 8d 0d 00 00 00 00 	lea    rcx,[rip+0x0]        # b2 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xb2>
  b2:	49 39 c8             	cmp    r8,rcx
  b5:	0f 85 45 01 00 00    	jne    200 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x200>
  bb:	48 8b 4e 08          	mov    rcx,QWORD PTR [rsi+0x8]
  bf:	48 89 d6             	mov    rsi,rdx
  c2:	48 89 c2             	mov    rdx,rax
  c5:	e8 00 00 00 00       	call   ca <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xca>
  ca:	80 7c 24 41 00       	cmp    BYTE PTR [rsp+0x41],0x0
  cf:	75 3f                	jne    110 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x110>
  d1:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
  d5:	48 b8 c8 00 00 00 10 	movabs rax,0x2710000000c8
  dc:	27 00 00 
  df:	62 f1 7f 48 7f 03    	vmovdqu8 ZMMWORD PTR [rbx],zmm0
  e5:	48 89 43 18          	mov    QWORD PTR [rbx+0x18],rax
  e9:	0f b6 44 24 40       	movzx  eax,BYTE PTR [rsp+0x40]
  ee:	62 f1 7f 08 7f 43 04 	vmovdqu8 XMMWORD PTR [rbx+0x40],xmm0
  f5:	88 43 48             	mov    BYTE PTR [rbx+0x48],al
  f8:	c5 f8 77             	vzeroupper
  fb:	48 83 c4 50          	add    rsp,0x50
  ff:	48 89 d8             	mov    rax,rbx
 102:	5b                   	pop    rbx
 103:	41 5c                	pop    r12
 105:	5d                   	pop    rbp
 106:	c3                   	ret
 107:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
 10e:	00 00 
 110:	49 8b 4c 24 08       	mov    rcx,QWORD PTR [r12+0x8]
 115:	0f b6 41 20          	movzx  eax,BYTE PTR [rcx+0x20]
 119:	3c 01                	cmp    al,0x1
 11b:	0f 86 ef 00 00 00    	jbe    210 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x210>
 121:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
 126:	44 0f b6 41 21       	movzx  r8d,BYTE PTR [rcx+0x21]
 12b:	48 ba f5 8c 1e de e0 	movabs rdx,0x79d5f9e0de1e8cf5
 132:	f9 d5 79 
 135:	48 8b 71 28          	mov    rsi,QWORD PTR [rcx+0x28]
 139:	45 31 db             	xor    r11d,r11d
 13c:	4d 31 d0             	xor    r8,r10
 13f:	0f 18 1e             	prefetcht2 BYTE PTR [rsi]
 142:	c4 42 bb f6 c8       	mulx   r9,r8,r8
 147:	4c 89 ca             	mov    rdx,r9
 14a:	4c 8b 49 30          	mov    r9,QWORD PTR [rcx+0x30]
 14e:	4c 31 c2             	xor    rdx,r8
 151:	44 0f b6 c0          	movzx  r8d,al
 155:	c4 e2 f8 f5 c2       	bzhi   rax,rdx,rax
 15a:	48 c1 ea 39          	shr    rdx,0x39
 15e:	62 f2 7d 08 7a c2    	vpbroadcastb xmm0,edx
 164:	c5 fa 6f 0c 06       	vmovdqu xmm1,XMMWORD PTR [rsi+rax*1]
 169:	48 8d 14 40          	lea    rdx,[rax+rax*2]
 16d:	41 0f 18 0c d1       	prefetcht0 BYTE PTR [r9+rdx*8]
 172:	c5 f9 74 d1          	vpcmpeqb xmm2,xmm0,xmm1
 176:	c5 f9 d7 fa          	vpmovmskb edi,xmm2
 17a:	85 ff                	test   edi,edi
 17c:	0f 84 51 01 00 00    	je     2d3 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2d3>
 182:	f3 0f bc d7          	tzcnt  edx,edi
 186:	48 01 c2             	add    rdx,rax
 189:	c4 e2 b8 f5 d2       	bzhi   rdx,rdx,r8
 18e:	48 8d 14 52          	lea    rdx,[rdx+rdx*2]
 192:	4d 8d 24 d1          	lea    r12,[r9+rdx*8]
 196:	4d 3b 14 24          	cmp    r10,QWORD PTR [r12]
 19a:	0f 85 28 01 00 00    	jne    2c8 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x2c8>
 1a0:	41 80 7c 24 08 00    	cmp    BYTE PTR [r12+0x8],0x0
 1a6:	0f 85 a4 00 00 00    	jne    250 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x250>
 1ac:	48 c7 03 00 00 00 00 	mov    QWORD PTR [rbx],0x0
 1b3:	48 c7 43 08 00 00 00 	mov    QWORD PTR [rbx+0x8],0x0
 1ba:	00 
 1bb:	48 c7 43 10 00 00 00 	mov    QWORD PTR [rbx+0x10],0x0
 1c2:	00 
 1c3:	c7 43 18 c8 00 00 00 	mov    DWORD PTR [rbx+0x18],0xc8
 1ca:	48 c7 43 1c 10 27 00 	mov    QWORD PTR [rbx+0x1c],0x2710
 1d1:	00 
 1d2:	48 c7 43 28 00 00 00 	mov    QWORD PTR [rbx+0x28],0x0
 1d9:	00 
 1da:	48 c7 43 30 00 00 00 	mov    QWORD PTR [rbx+0x30],0x0
 1e1:	00 
 1e2:	48 c7 43 38 00 00 00 	mov    QWORD PTR [rbx+0x38],0x0
 1e9:	00 
 1ea:	48 c7 43 40 00 00 00 	mov    QWORD PTR [rbx+0x40],0x0
 1f1:	00 
 1f2:	66 c7 43 48 07 00    	mov    WORD PTR [rbx+0x48],0x7
 1f8:	e9 73 fe ff ff       	jmp    70 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x70>
 1fd:	0f 1f 00             	nop    DWORD PTR [rax]
 200:	48 89 c1             	mov    rcx,rax
 203:	41 ff d0             	call   r8
 206:	e9 bf fe ff ff       	jmp    ca <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0xca>
 20b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
 210:	48 8b 41 20          	mov    rax,QWORD PTR [rcx+0x20]
 214:	48 c1 e8 11          	shr    rax,0x11
 218:	74 92                	je     1ac <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1ac>
 21a:	4c 8b 61 30          	mov    r12,QWORD PTR [rcx+0x30]
 21e:	48 8b 44 24 08       	mov    rax,QWORD PTR [rsp+0x8]
 223:	49 39 04 24          	cmp    QWORD PTR [r12],rax
 227:	0f 84 73 ff ff ff    	je     1a0 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1a0>
 22d:	e9 7a ff ff ff       	jmp    1ac <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1ac>
 232:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
 239:	00 00 00 00 
 23d:	0f 1f 00             	nop    DWORD PTR [rax]
 240:	48 89 c1             	mov    rcx,rax
 243:	4c 89 e6             	mov    rsi,r12
 246:	41 ff d0             	call   r8
 249:	e9 22 fe ff ff       	jmp    70 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x70>
 24e:	66 90                	xchg   ax,ax
 250:	48 8d 79 50          	lea    rdi,[rcx+0x50]
 254:	48 8d 74 24 20       	lea    rsi,[rsp+0x20]
 259:	e8 00 00 00 00       	call   25e <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x25e>
 25e:	48 89 d7             	mov    rdi,rdx
 261:	48 89 c2             	mov    rdx,rax
 264:	31 c0                	xor    eax,eax
 266:	48 85 d2             	test   rdx,rdx
 269:	74 03                	je     26e <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x26e>
 26b:	8b 47 20             	mov    eax,DWORD PTR [rdi+0x20]
 26e:	c4 c1 79 6e 5c 24 10 	vmovd  xmm3,DWORD PTR [r12+0x10]
 275:	c5 f9 6f 24 24       	vmovdqa xmm4,XMMWORD PTR [rsp]
 27a:	66 c7 43 48 00 01    	mov    WORD PTR [rbx+0x48],0x100
 280:	c4 e3 61 22 c0 01    	vpinsrd xmm0,xmm3,eax,0x1
 286:	48 8b 44 24 10       	mov    rax,QWORD PTR [rsp+0x10]
 28b:	c5 fa 7f 23          	vmovdqu XMMWORD PTR [rbx],xmm4
 28f:	c5 f9 d6 43 1c       	vmovq  QWORD PTR [rbx+0x1c],xmm0
 294:	48 89 43 10          	mov    QWORD PTR [rbx+0x10],rax
 298:	8b 44 24 18          	mov    eax,DWORD PTR [rsp+0x18]
 29c:	89 43 18             	mov    DWORD PTR [rbx+0x18],eax
 29f:	48 8b 44 24 20       	mov    rax,QWORD PTR [rsp+0x20]
 2a4:	48 89 43 28          	mov    QWORD PTR [rbx+0x28],rax
 2a8:	48 8b 44 24 28       	mov    rax,QWORD PTR [rsp+0x28]
 2ad:	48 89 43 30          	mov    QWORD PTR [rbx+0x30],rax
 2b1:	48 8b 44 24 30       	mov    rax,QWORD PTR [rsp+0x30]
 2b6:	48 89 43 38          	mov    QWORD PTR [rbx+0x38],rax
 2ba:	48 8b 44 24 38       	mov    rax,QWORD PTR [rsp+0x38]
 2bf:	48 89 43 40          	mov    QWORD PTR [rbx+0x40],rax
 2c3:	e9 a8 fd ff ff       	jmp    70 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x70>
 2c8:	c4 e2 40 f3 cf       	blsr   edi,edi
 2cd:	0f 85 af fe ff ff    	jne    182 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x182>
 2d3:	c4 e2 71 08 c9       	vpsignb xmm1,xmm1,xmm1
 2d8:	c5 f9 d7 d1          	vpmovmskb edx,xmm1
 2dc:	85 d2                	test   edx,edx
 2de:	0f 85 c8 fe ff ff    	jne    1ac <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x1ac>
 2e4:	49 83 c3 10          	add    r11,0x10
 2e8:	4c 01 d8             	add    rax,r11
 2eb:	c4 e2 b8 f5 c0       	bzhi   rax,rax,r8
 2f0:	e9 6f fe ff ff       	jmp    164 <hotpath::episode21::(anonymous namespace)::ProductionWireIngressController::HandleExpected(std::basic_string_view<char, std::char_traits<char> >) const+0x164>
