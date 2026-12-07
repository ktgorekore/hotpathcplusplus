
/home/kelvingorekore/.debug/jit/java-jit-20261128.XXJT1y92/jitted-3786867-920.so:     file format elf64-x86-64


Disassembly of section .text:

0000000000000080 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;>:
  80:	e8 bb 4a e3 16       	call   16e34b40 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x16e34ac0>
  85:	66 66 66 0f 1f 84 00 	data16 data16 nop WORD PTR [rax+rax*1+0x0]
  8c:	00 00 00 00 
  90:	89 84 24 00 c0 fe ff 	mov    DWORD PTR [rsp-0x14000],eax
  97:	55                   	push   rbp
  98:	48 83 ec 70          	sub    rsp,0x70
  9c:	41 81 7f 20 01 00 00 	cmp    DWORD PTR [r15+0x20],0x1
  a3:	00 
  a4:	0f 85 25 0e 00 00    	jne    ecf <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe4f>
  aa:	48 8b 5e 48          	mov    rbx,QWORD PTR [rsi+0x48]
  ae:	48 8b 6e 40          	mov    rbp,QWORD PTR [rsi+0x40]
  b2:	4c 8b 6e 10          	mov    r13,QWORD PTR [rsi+0x10]
  b6:	4c 8b 76 38          	mov    r14,QWORD PTR [rsi+0x38]
  ba:	4c 8b 56 30          	mov    r10,QWORD PTR [rsi+0x30]
  be:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
  c2:	4c 8b 56 50          	mov    r10,QWORD PTR [rsi+0x50]
  c6:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
  cb:	4c 8b 56 20          	mov    r10,QWORD PTR [rsi+0x20]
  cf:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
  d4:	48 8b fe             	mov    rdi,rsi
  d7:	49 ba 10 f5 ef b2 78 	movabs r10,0x7978b2eff510
  de:	79 00 00 
  e1:	41 ff d2             	call   r10
  e4:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
  eb:	00 
  ec:	48 85 db             	test   rbx,rbx
  ef:	0f 84 e2 0a 00 00    	je     bd7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb57>
  f5:	4c 8b cb             	mov    r9,rbx
  f8:	44 8b 5b 08          	mov    r11d,DWORD PTR [rbx+0x8]
  fc:	41 81 fb 18 04 04 01 	cmp    r11d,0x1040418
 103:	0f 85 df 0b 00 00    	jne    ce8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc68>
 109:	48 8b cb             	mov    rcx,rbx
 10c:	4c 8b d5             	mov    r10,rbp
 10f:	48 85 ed             	test   rbp,rbp
 112:	0f 84 c9 0a 00 00    	je     be1 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb61>
 118:	44 8b 5d 08          	mov    r11d,DWORD PTR [rbp+0x8]
 11c:	41 81 fb 30 30 04 01 	cmp    r11d,0x1043030
 123:	0f 85 cb 0b 00 00    	jne    cf4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc74>
 129:	48 8b fd             	mov    rdi,rbp
 12c:	49 8b de             	mov    rbx,r14
 12f:	4d 85 f6             	test   r14,r14
 132:	0f 84 b0 0a 00 00    	je     be8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb68>
 138:	45 8b 46 08          	mov    r8d,DWORD PTR [r14+0x8]
 13c:	49 bb b0 47 00 29 00 	movabs r11,0x290047b0
 143:	00 00 00 
 146:	ba 00 00 00 28       	mov    edx,0x28000000
 14b:	49 03 d0             	add    rdx,r8
 14e:	4c 8b 42 40          	mov    r8,QWORD PTR [rdx+0x40]
 152:	4d 3b c3             	cmp    r8,r11
 155:	0f 85 a2 0b 00 00    	jne    cfd <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc7d>
 15b:	4d 8b c6             	mov    r8,r14
 15e:	4c 8b 34 24          	mov    r14,QWORD PTR [rsp]
 162:	4d 85 f6             	test   r14,r14
 165:	0f 84 85 0a 00 00    	je     bf0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb70>
 16b:	45 8b 5e 08          	mov    r11d,DWORD PTR [r14+0x8]
 16f:	41 81 fb 60 34 04 01 	cmp    r11d,0x1043460
 176:	0f 85 85 0b 00 00    	jne    d01 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc81>
 17c:	48 85 c9             	test   rcx,rcx
 17f:	0f 84 33 0b 00 00    	je     cb8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc38>
 185:	41 bb 01 00 00 00    	mov    r11d,0x1
 18b:	e9 ef 00 00 00       	jmp    27f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1ff>
 190:	45 33 c9             	xor    r9d,r9d
 193:	44 89 49 40          	mov    DWORD PTR [rcx+0x40],r9d
 197:	44 89 41 3c          	mov    DWORD PTR [rcx+0x3c],r8d
 19b:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
 1a0:	4c 89 51 18          	mov    QWORD PTR [rcx+0x18],r10
 1a4:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
 1a9:	4c 89 51 10          	mov    QWORD PTR [rcx+0x10],r10
 1ad:	c7 41 44 40 00 00 00 	mov    DWORD PTR [rcx+0x44],0x40
 1b4:	49 b8 00 00 00 00 00 	movabs r8,0x1000000000000000
 1bb:	00 00 10 
 1be:	4d 03 d0             	add    r10,r8
 1c1:	4c 89 51 20          	mov    QWORD PTR [rcx+0x20],r10
 1c5:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
 1ca:	49 b8 b9 e5 e4 1c 6d 	movabs r8,0xbf58476d1ce4e5b9
 1d1:	47 58 bf 
 1d4:	4d 0f af d0          	imul   r10,r8
 1d8:	45 8b 43 20          	mov    r8d,DWORD PTR [r11+0x20]
 1dc:	49 b9 00 00 00 00 00 	movabs r9,0x2000000000000000
 1e3:	00 00 20 
 1e6:	4d 33 d1             	xor    r10,r9
 1e9:	4c 89 51 28          	mov    QWORD PTR [rcx+0x28],r10
 1ed:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
 1f2:	49 c1 e2 04          	shl    r10,0x4
 1f6:	4c 03 54 24 28       	add    r10,QWORD PTR [rsp+0x28]
 1fb:	49 b9 00 00 00 00 00 	movabs r9,0x3000000000000000
 202:	00 00 30 
 205:	4d 03 d1             	add    r10,r9
 208:	4c 89 51 30          	mov    QWORD PTR [rcx+0x30],r10
 20c:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
 211:	49 81 f2 5a 5a 5a 5a 	xor    r10,0x5a5a5a5a
 218:	45 8b d2             	mov    r10d,r10d
 21b:	44 89 51 48          	mov    DWORD PTR [rcx+0x48],r10d
 21f:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
 224:	49 c1 ea 06          	shr    r10,0x6
 228:	45 0f b6 d2          	movzx  r10d,r10b
 22c:	45 8b ca             	mov    r9d,r10d
 22f:	44 89 49 38          	mov    DWORD PTR [rcx+0x38],r9d
 233:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
 238:	49 83 e2 3f          	and    r10,0x3f
 23c:	45 8b ca             	mov    r9d,r10d
 23f:	44 89 49 0c          	mov    DWORD PTR [rcx+0xc],r9d
 243:	45 85 c0             	test   r8d,r8d
 246:	0f 84 5c 09 00 00    	je     ba8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb28>
 24c:	4c 8b 6c 24 28       	mov    r13,QWORD PTR [rsp+0x28]
 251:	4d 89 a8 88 00 00 00 	mov    QWORD PTR [r8+0x88],r13
 258:	f0 83 44 24 c0 00    	lock add DWORD PTR [rsp-0x40],0x0
 25e:	4d 8b 57 30          	mov    r10,QWORD PTR [r15+0x30]
 262:	49 ff c5             	inc    r13
 265:	41 85 02             	test   DWORD PTR [r10],eax
 268:	4c 8b 74 24 18       	mov    r14,QWORD PTR [rsp+0x18]
 26d:	49 8b cb             	mov    rcx,r11
 270:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
 275:	4c 8b 44 24 30       	mov    r8,QWORD PTR [rsp+0x30]
 27a:	44 8b 5c 24 38       	mov    r11d,DWORD PTR [rsp+0x38]
 27f:	4c 3b 6c 24 08       	cmp    r13,QWORD PTR [rsp+0x8]
 284:	0f 8d e1 00 00 00    	jge    36b <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2eb>
 28a:	44 89 5c 24 38       	mov    DWORD PTR [rsp+0x38],r11d
 28f:	4c 89 44 24 30       	mov    QWORD PTR [rsp+0x30],r8
 294:	48 89 7c 24 10       	mov    QWORD PTR [rsp+0x10],rdi
 299:	4c 89 74 24 18       	mov    QWORD PTR [rsp+0x18],r14
 29e:	4c 89 6c 24 28       	mov    QWORD PTR [rsp+0x28],r13
 2a3:	4c 63 51 0c          	movsxd r10,DWORD PTR [rcx+0xc]
 2a7:	48 89 0c 24          	mov    QWORD PTR [rsp],rcx
 2ab:	49 8b ed             	mov    rbp,r13
 2ae:	49 2b ea             	sub    rbp,r10
 2b1:	48 3b 69 10          	cmp    rbp,QWORD PTR [rcx+0x10]
 2b5:	7f 6f                	jg     326 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2a6>
 2b7:	4c 8b d9             	mov    r11,rcx
 2ba:	45 8b 43 1c          	mov    r8d,DWORD PTR [r11+0x1c]
 2be:	4d 63 53 18          	movsxd r10,DWORD PTR [r11+0x18]
 2c2:	4c 23 54 24 28       	and    r10,QWORD PTR [rsp+0x28]
 2c7:	45 8b d2             	mov    r10d,r10d
 2ca:	45 8b 48 0c          	mov    r9d,DWORD PTR [r8+0xc]
 2ce:	45 3b d1             	cmp    r10d,r9d
 2d1:	0f 83 7c 08 00 00    	jae    b53 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xad3>
 2d7:	43 8b 4c 90 10       	mov    ecx,DWORD PTR [r8+r10*4+0x10]
 2dc:	85 c9                	test   ecx,ecx
 2de:	0f 84 ac 08 00 00    	je     b90 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb10>
 2e4:	4c 6b 54 24 28 25    	imul   r10,QWORD PTR [rsp+0x28],0x25
 2ea:	49 81 e2 ff 0f 00 00 	and    r10,0xfff
 2f1:	45 8b c2             	mov    r8d,r10d
 2f4:	41 83 c0 78          	add    r8d,0x78
 2f8:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
 2fd:	41 f6 c2 7f          	test   r10b,0x7f
 301:	74 18                	je     31b <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x29b>
 303:	41 81 f8 ac 0d 00 00 	cmp    r8d,0xdac
 30a:	0f 8e 80 fe ff ff    	jle    190 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x110>
 310:	41 b9 02 00 00 00    	mov    r9d,0x2
 316:	e9 78 fe ff ff       	jmp    193 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x113>
 31b:	41 b9 01 00 00 00    	mov    r9d,0x1
 321:	e9 6d fe ff ff       	jmp    193 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x113>
 326:	48 8b f1             	mov    rsi,rcx
 329:	66 90                	xchg   ax,ax
 32b:	e8 10 1b 86 ff       	call   ffffffffff861e40 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff861dc0>
 330:	0f 1f 84 00 c8 03 00 	nop    DWORD PTR [rax+rax*1+0x10003c8]
 337:	01 
 338:	48 3b e8             	cmp    rbp,rax
 33b:	7f 13                	jg     350 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2d0>
 33d:	4c 8b 1c 24          	mov    r11,QWORD PTR [rsp]
 341:	49 89 43 10          	mov    QWORD PTR [r11+0x10],rax
 345:	e9 70 ff ff ff       	jmp    2ba <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x23a>
 34a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 350:	f3 90                	pause
 352:	48 8b 34 24          	mov    rsi,QWORD PTR [rsp]
 356:	90                   	nop
 357:	e8 e4 1a 86 ff       	call   ffffffffff861e40 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff861dc0>
 35c:	0f 1f 84 00 f4 03 00 	nop    DWORD PTR [rax+rax*1+0x20003f4]
 363:	02 
 364:	48 3b e8             	cmp    rbp,rax
 367:	7f e7                	jg     350 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2d0>
 369:	eb d2                	jmp    33d <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2bd>
 36b:	45 8b 50 0c          	mov    r10d,DWORD PTR [r8+0xc]
 36f:	45 85 d2             	test   r10d,r10d
 372:	76 5e                	jbe    3d2 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x352>
 374:	44 89 54 24 2c       	mov    DWORD PTR [rsp+0x2c],r10d
 379:	44 89 5c 24 28       	mov    DWORD PTR [rsp+0x28],r11d
 37e:	4c 89 44 24 18       	mov    QWORD PTR [rsp+0x18],r8
 383:	48 89 3c 24          	mov    QWORD PTR [rsp],rdi
 387:	4c 89 74 24 10       	mov    QWORD PTR [rsp+0x10],r14
 38c:	41 ff ca             	dec    r10d
 38f:	44 3b 54 24 2c       	cmp    r10d,DWORD PTR [rsp+0x2c]
 394:	0f 83 d6 09 00 00    	jae    d70 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xcf0>
 39a:	33 ed                	xor    ebp,ebp
 39c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
 3a0:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
 3a5:	45 8b 5c aa 10       	mov    r11d,DWORD PTR [r10+rbp*4+0x10]
 3aa:	45 85 db             	test   r11d,r11d
 3ad:	0f 84 f1 08 00 00    	je     ca4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc24>
 3b3:	49 8b f3             	mov    rsi,r11
 3b6:	33 d2                	xor    edx,edx
 3b8:	66 66 90             	data16 xchg ax,ax
 3bb:	e8 80 1a 86 ff       	call   ffffffffff861e40 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff861dc0>
 3c0:	0f 1f 84 00 58 04 00 	nop    DWORD PTR [rax+rax*1+0x3000458]
 3c7:	03 
 3c8:	ff c5                	inc    ebp
 3ca:	3b 6c 24 2c          	cmp    ebp,DWORD PTR [rsp+0x2c]
 3ce:	7c d0                	jl     3a0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x320>
 3d0:	eb 0e                	jmp    3e0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x360>
 3d2:	4c 89 74 24 10       	mov    QWORD PTR [rsp+0x10],r14
 3d7:	48 89 3c 24          	mov    QWORD PTR [rsp],rdi
 3db:	44 89 5c 24 28       	mov    DWORD PTR [rsp+0x28],r11d
 3e0:	49 ba 50 9f e3 b2 78 	movabs r10,0x7978b2e39f50
 3e7:	79 00 00 
 3ea:	41 ff d2             	call   r10
 3ed:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 3f4:	00 
 3f5:	48 89 44 24 18       	mov    QWORD PTR [rsp+0x18],rax
 3fa:	48 be 60 33 50 ff 00 	movabs rsi,0xff503360
 401:	00 00 00 
 404:	66 66 90             	data16 xchg ax,ax
 407:	e8 34 24 86 ff       	call   ffffffffff862840 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff8627c0>
 40c:	0f 1f 84 00 a4 04 00 	nop    DWORD PTR [rax+rax*1+0x40004a4]
 413:	04 
 414:	48 8b f0             	mov    rsi,rax
 417:	66 90                	xchg   ax,ax
 419:	48 b8 b0 ae 2f 50 78 	movabs rax,0x7978502faeb0
 420:	79 00 00 
 423:	e8 18 1f 86 ff       	call   ffffffffff862340 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff8622c0>
 428:	0f 1f 84 00 c0 04 00 	nop    DWORD PTR [rax+rax*1+0x50004c0]
 42f:	05 
 430:	48 89 44 24 30       	mov    QWORD PTR [rsp+0x30],rax
 435:	48 8b f0             	mov    rsi,rax
 438:	90                   	nop
 439:	48 b8 d8 ae 2f 50 78 	movabs rax,0x7978502faed8
 440:	79 00 00 
 443:	e8 f8 1e 86 ff       	call   ffffffffff862340 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff8622c0>
 448:	0f 1f 84 00 e0 04 00 	nop    DWORD PTR [rax+rax*1+0x60004e0]
 44f:	06 
 450:	85 c0                	test   eax,eax
 452:	0f 84 f1 06 00 00    	je     b49 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xac9>
 458:	45 33 d2             	xor    r10d,r10d
 45b:	45 33 db             	xor    r11d,r11d
 45e:	e9 b9 00 00 00       	jmp    51c <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x49c>
 463:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 46a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 470:	45 8b 5a 08          	mov    r11d,DWORD PTR [r10+0x8]
 474:	41 b8 00 00 00 28    	mov    r8d,0x28000000
 47a:	4d 03 c3             	add    r8,r11
 47d:	4d 8b 58 48          	mov    r11,QWORD PTR [r8+0x48]
 481:	49 b8 70 de 00 29 00 	movabs r8,0x2900de70
 488:	00 00 00 
 48b:	4d 3b d8             	cmp    r11,r8
 48e:	0f 85 c9 07 00 00    	jne    c5d <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xbdd>
 494:	49 8b ea             	mov    rbp,r10
 497:	49 8b f2             	mov    rsi,r10
 49a:	90                   	nop
 49b:	e8 a0 19 86 ff       	call   ffffffffff861e40 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff861dc0>
 4a0:	0f 1f 84 00 38 05 00 	nop    DWORD PTR [rax+rax*1+0x7000538]
 4a7:	07 
 4a8:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
 4ad:	48 8b f5             	mov    rsi,rbp
 4b0:	66 66 90             	data16 xchg ax,ax
 4b3:	e8 88 19 86 ff       	call   ffffffffff861e40 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff861dc0>
 4b8:	0f 1f 84 00 50 05 00 	nop    DWORD PTR [rax+rax*1+0x8000550]
 4bf:	08 
 4c0:	48 8b 6c 24 40       	mov    rbp,QWORD PTR [rsp+0x40]
 4c5:	48 03 e8             	add    rbp,rax
 4c8:	48 85 c0             	test   rax,rax
 4cb:	48 0f 4e 6c 24 40    	cmovle rbp,QWORD PTR [rsp+0x40]
 4d1:	4c 8b 54 24 38       	mov    r10,QWORD PTR [rsp+0x38]
 4d6:	4c 03 54 24 48       	add    r10,QWORD PTR [rsp+0x48]
 4db:	4c 8b 5c 24 48       	mov    r11,QWORD PTR [rsp+0x48]
 4e0:	4d 85 db             	test   r11,r11
 4e3:	4c 0f 4e 54 24 38    	cmovle r10,QWORD PTR [rsp+0x38]
 4e9:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
 4ee:	48 8b 74 24 30       	mov    rsi,QWORD PTR [rsp+0x30]
 4f3:	66 90                	xchg   ax,ax
 4f5:	48 b8 00 af 2f 50 78 	movabs rax,0x7978502faf00
 4fc:	79 00 00 
 4ff:	e8 3c 1e 86 ff       	call   ffffffffff862340 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff8622c0>
 504:	0f 1f 84 00 9c 05 00 	nop    DWORD PTR [rax+rax*1+0x900059c]
 50b:	09 
 50c:	85 c0                	test   eax,eax
 50e:	0f 84 bc 00 00 00    	je     5d0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x550>
 514:	4c 8b 54 24 38       	mov    r10,QWORD PTR [rsp+0x38]
 519:	4c 8b dd             	mov    r11,rbp
 51c:	4c 89 5c 24 40       	mov    QWORD PTR [rsp+0x40],r11
 521:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
 526:	48 8b 74 24 30       	mov    rsi,QWORD PTR [rsp+0x30]
 52b:	66 90                	xchg   ax,ax
 52d:	48 b8 28 af 2f 50 78 	movabs rax,0x7978502faf28
 534:	79 00 00 
 537:	e8 04 1e 86 ff       	call   ffffffffff862340 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff8622c0>
 53c:	0f 1f 84 00 d4 05 00 	nop    DWORD PTR [rax+rax*1+0xa0005d4]
 543:	0a 
 544:	4c 8b d0             	mov    r10,rax
 547:	44 8b 58 08          	mov    r11d,DWORD PTR [rax+0x8]
 54b:	be 00 00 00 28       	mov    esi,0x28000000
 550:	49 03 f3             	add    rsi,r11
 553:	4c 8b 5e 20          	mov    r11,QWORD PTR [rsi+0x20]
 557:	49 b8 90 5b 00 29 00 	movabs r8,0x29005b90
 55e:	00 00 00 
 561:	4d 3b d8             	cmp    r11,r8
 564:	0f 84 06 ff ff ff    	je     470 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x3f0>
 56a:	48 b8 90 5b 00 29 00 	movabs rax,0x29005b90
 571:	00 00 00 
 574:	48 33 ff             	xor    rdi,rdi
 577:	4c 8b 9e a8 00 00 00 	mov    r11,QWORD PTR [rsi+0xa8]
 57e:	49 8b d3             	mov    rdx,r11
 581:	48 c1 e2 35          	shl    rdx,0x35
 585:	0f 89 21 00 00 00    	jns    5ac <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x52c>
 58b:	f3 48 0f b8 d2       	popcnt rdx,rdx
 590:	48 8b 5e 28          	mov    rbx,QWORD PTR [rsi+0x28]
 594:	48 3b 04 d3          	cmp    rax,QWORD PTR [rbx+rdx*8]
 598:	74 15                	je     5af <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x52f>
 59a:	49 0f ba e3 0b       	bt     r11,0xb
 59f:	73 0b                	jae    5ac <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x52c>
 5a1:	49 c1 cb 0a          	ror    r11,0xa
 5a5:	e8 23 b5 84 ff       	call   ffffffffff84bacd <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff84ba4d>
 5aa:	eb 03                	jmp    5af <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x52f>
 5ac:	48 ff c7             	inc    rdi
 5af:	48 85 ff             	test   rdi,rdi
 5b2:	0f 84 b8 fe ff ff    	je     470 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x3f0>
 5b8:	be de ff ff ff       	mov    esi,0xffffffde
 5bd:	49 8b ea             	mov    rbp,r10
 5c0:	66 66 90             	data16 xchg ax,ax
 5c3:	e8 f8 58 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 5c8:	0f 1f 84 00 60 06 00 	nop    DWORD PTR [rax+rax*1+0xb000660]
 5cf:	0b 
 5d0:	48 8b dd             	mov    rbx,rbp
 5d3:	4c 8b 4c 24 38       	mov    r9,QWORD PTR [rsp+0x38]
 5d8:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 5dd:	48 85 ed             	test   rbp,rbp
 5e0:	0f 8e 70 06 00 00    	jle    c56 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xbd6>
 5e6:	c4 c1 f9 6e c9       	vmovq  xmm1,r9
 5eb:	c4 e1 f9 6e c3       	vmovq  xmm0,rbx
 5f0:	33 f6                	xor    esi,esi
 5f2:	33 c9                	xor    ecx,ecx
 5f4:	33 db                	xor    ebx,ebx
 5f6:	45 33 c9             	xor    r9d,r9d
 5f9:	45 33 c0             	xor    r8d,r8d
 5fc:	45 33 ed             	xor    r13d,r13d
 5ff:	e9 96 01 00 00       	jmp    79a <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x71a>
 604:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 60a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
 610:	45 33 c9             	xor    r9d,r9d
 613:	49 63 d9             	movsxd rbx,r9d
 616:	49 63 fa             	movsxd rdi,r10d
 619:	48 c1 e2 20          	shl    rdx,0x20
 61d:	49 b8 00 00 00 00 78 	movabs r8,0x7800000000
 624:	00 00 00 
 627:	49 03 d0             	add    rdx,r8
 62a:	48 0b da             	or     rbx,rdx
 62d:	48 8b f7             	mov    rsi,rdi
 630:	48 03 74 24 40       	add    rsi,QWORD PTR [rsp+0x40]
 635:	4c 8b c7             	mov    r8,rdi
 638:	49 c1 e0 0d          	shl    r8,0xd
 63c:	4c 03 44 24 38       	add    r8,QWORD PTR [rsp+0x38]
 641:	48 c1 e7 04          	shl    rdi,0x4
 645:	48 03 7c 24 30       	add    rdi,QWORD PTR [rsp+0x30]
 64a:	48 03 fe             	add    rdi,rsi
 64d:	49 b9 00 00 00 00 00 	movabs r9,0x3000000000000000
 654:	00 00 30 
 657:	49 03 f9             	add    rdi,r9
 65a:	4c 8b ce             	mov    r9,rsi
 65d:	49 81 f1 5a 5a 5a 5a 	xor    r9,0x5a5a5a5a
 664:	45 8b c9             	mov    r9d,r9d
 667:	48 ba 00 00 00 00 40 	movabs rdx,0x4000000000
 66e:	00 00 00 
 671:	4c 0b ca             	or     r9,rdx
 674:	48 8b d6             	mov    rdx,rsi
 677:	48 c1 ea 06          	shr    rdx,0x6
 67b:	0f b6 ea             	movzx  ebp,dl
 67e:	48 8b c6             	mov    rax,rsi
 681:	48 ba b9 e5 e4 1c 6d 	movabs rdx,0xbf58476d1ce4e5b9
 688:	47 58 bf 
 68b:	48 0f af c2          	imul   rax,rdx
 68f:	48 ba 00 00 00 00 00 	movabs rdx,0x2000000000000000
 696:	00 00 20 
 699:	48 33 c2             	xor    rax,rdx
 69c:	c4 e3 fb f0 d0 07    	rorx   rdx,rax,0x7
 6a2:	48 8b c6             	mov    rax,rsi
 6a5:	49 bd 00 00 00 00 00 	movabs r13,0x1000000000000000
 6ac:	00 00 10 
 6af:	49 03 c5             	add    rax,r13
 6b2:	48 c1 e8 33          	shr    rax,0x33
 6b6:	49 0b c0             	or     rax,r8
 6b9:	4c 8b c6             	mov    r8,rsi
 6bc:	49 bd 15 7c 4a 7f b9 	movabs r13,0x9e3779b97f4a7c15
 6c3:	79 37 9e 
 6c6:	4d 0f af c5          	imul   r8,r13
 6ca:	4c 33 44 24 20       	xor    r8,QWORD PTR [rsp+0x20]
 6cf:	4c 33 c0             	xor    r8,rax
 6d2:	4c 33 c2             	xor    r8,rdx
 6d5:	49 33 f8             	xor    rdi,r8
 6d8:	48 6b d6 25          	imul   rdx,rsi,0x25
 6dc:	48 83 c2 25          	add    rdx,0x25
 6e0:	48 81 e2 ff 0f 00 00 	and    rdx,0xfff
 6e7:	48 8d 46 01          	lea    rax,[rsi+0x1]
 6eb:	48 83 e6 3f          	and    rsi,0x3f
 6ef:	48 c1 e6 20          	shl    rsi,0x20
 6f3:	48 0b ee             	or     rbp,rsi
 6f6:	48 33 fd             	xor    rdi,rbp
 6f9:	48 33 fb             	xor    rdi,rbx
 6fc:	49 33 f9             	xor    rdi,r9
 6ff:	48 33 cf             	xor    rcx,rdi
 702:	48 8b f0             	mov    rsi,rax
 705:	48 83 e6 7f          	and    rsi,0x7f
 709:	41 ff c2             	inc    r10d
 70c:	45 3b d3             	cmp    r10d,r11d
 70f:	7d 2f                	jge    740 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6c0>
 711:	48 85 f6             	test   rsi,rsi
 714:	74 1f                	je     735 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6b5>
 716:	44 8b c2             	mov    r8d,edx
 719:	41 83 c0 78          	add    r8d,0x78
 71d:	41 81 f8 ac 0d 00 00 	cmp    r8d,0xdac
 724:	0f 8e e6 fe ff ff    	jle    610 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x590>
 72a:	41 b9 02 00 00 00    	mov    r9d,0x2
 730:	e9 de fe ff ff       	jmp    613 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x593>
 735:	41 b9 01 00 00 00    	mov    r9d,0x1
 73b:	e9 d3 fe ff ff       	jmp    613 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x593>
 740:	4d 8b 5f 30          	mov    r11,QWORD PTR [r15+0x30]
 744:	41 85 03             	test   DWORD PTR [r11],eax
 747:	44 3b 54 24 2c       	cmp    r10d,DWORD PTR [rsp+0x2c]
 74c:	7d 2d                	jge    77b <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6fb>
 74e:	44 8b 5c 24 2c       	mov    r11d,DWORD PTR [rsp+0x2c]
 753:	45 2b da             	sub    r11d,r10d
 756:	44 8b 44 24 2c       	mov    r8d,DWORD PTR [rsp+0x2c]
 75b:	45 33 c9             	xor    r9d,r9d
 75e:	45 3b c2             	cmp    r8d,r10d
 761:	45 0f 4c d9          	cmovl  r11d,r9d
 765:	41 81 fb e8 03 00 00 	cmp    r11d,0x3e8
 76c:	41 b9 e8 03 00 00    	mov    r9d,0x3e8
 772:	45 0f 47 d9          	cmova  r11d,r9d
 776:	45 03 da             	add    r11d,r10d
 779:	eb 96                	jmp    711 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x691>
 77b:	48 3b 44 24 08       	cmp    rax,QWORD PTR [rsp+0x8]
 780:	0f 8d 94 01 00 00    	jge    91a <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x89a>
 786:	4c 8b c0             	mov    r8,rax
 789:	49 c1 e0 0d          	shl    r8,0xd
 78d:	4c 8b c8             	mov    r9,rax
 790:	49 c1 e1 04          	shl    r9,0x4
 794:	48 8b da             	mov    rbx,rdx
 797:	4c 8b e8             	mov    r13,rax
 79a:	48 85 f6             	test   rsi,rsi
 79d:	0f 84 6c 01 00 00    	je     90f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x88f>
 7a3:	44 8b d3             	mov    r10d,ebx
 7a6:	41 83 c2 78          	add    r10d,0x78
 7aa:	41 81 fa ac 0d 00 00 	cmp    r10d,0xdac
 7b1:	0f 8f 4d 01 00 00    	jg     904 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x884>
 7b7:	45 33 db             	xor    r11d,r11d
 7ba:	4c 89 44 24 38       	mov    QWORD PTR [rsp+0x38],r8
 7bf:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
 7c4:	4d 63 d3             	movsxd r10,r11d
 7c7:	49 6b d5 25          	imul   rdx,r13,0x25
 7cb:	48 83 c2 25          	add    rdx,0x25
 7cf:	48 81 e2 ff 0f 00 00 	and    rdx,0xfff
 7d6:	49 8b 7f 30          	mov    rdi,QWORD PTR [r15+0x30]
 7da:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
 7df:	4d 2b dd             	sub    r11,r13
 7e2:	4c 8b 4c 24 08       	mov    r9,QWORD PTR [rsp+0x8]
 7e7:	45 33 c0             	xor    r8d,r8d
 7ea:	4d 3b cd             	cmp    r9,r13
 7ed:	4d 0f 4c d8          	cmovl  r11,r8
 7f1:	49 81 fb fd ff ff 7f 	cmp    r11,0x7ffffffd
 7f8:	41 b8 fd ff ff 7f    	mov    r8d,0x7ffffffd
 7fe:	4d 0f 47 d8          	cmova  r11,r8
 802:	45 8b db             	mov    r11d,r11d
 805:	44 89 5c 24 2c       	mov    DWORD PTR [rsp+0x2c],r11d
 80a:	49 8b ed             	mov    rbp,r13
 80d:	48 83 e5 3f          	and    rbp,0x3f
 811:	48 c1 e5 20          	shl    rbp,0x20
 815:	4d 8b dd             	mov    r11,r13
 818:	49 81 f3 5a 5a 5a 5a 	xor    r11,0x5a5a5a5a
 81f:	45 8b db             	mov    r11d,r11d
 822:	45 8b c3             	mov    r8d,r11d
 825:	49 bb 00 00 00 00 40 	movabs r11,0x4000000000
 82c:	00 00 00 
 82f:	4d 0b c3             	or     r8,r11
 832:	4d 8b dd             	mov    r11,r13
 835:	49 c1 eb 06          	shr    r11,0x6
 839:	45 0f b6 db          	movzx  r11d,r11b
 83d:	49 0b eb             	or     rbp,r11
 840:	4d 8b dd             	mov    r11,r13
 843:	49 c1 e3 0d          	shl    r11,0xd
 847:	4d 8b cd             	mov    r9,r13
 84a:	49 c1 e1 04          	shl    r9,0x4
 84e:	4d 03 cd             	add    r9,r13
 851:	48 be 00 00 00 00 00 	movabs rsi,0x3000000000000000
 858:	00 00 30 
 85b:	4c 03 ce             	add    r9,rsi
 85e:	49 8d 45 01          	lea    rax,[r13+0x1]
 862:	48 c1 e3 20          	shl    rbx,0x20
 866:	48 be 00 00 00 00 78 	movabs rsi,0x7800000000
 86d:	00 00 00 
 870:	48 03 de             	add    rbx,rsi
 873:	49 0b da             	or     rbx,r10
 876:	48 8b f0             	mov    rsi,rax
 879:	48 83 e6 7f          	and    rsi,0x7f
 87d:	4d 8b f5             	mov    r14,r13
 880:	49 ba 00 00 00 00 00 	movabs r10,0x1000000000000000
 887:	00 00 10 
 88a:	4d 03 f2             	add    r14,r10
 88d:	49 c1 ee 33          	shr    r14,0x33
 891:	4d 0b f3             	or     r14,r11
 894:	4d 8b dd             	mov    r11,r13
 897:	49 ba b9 e5 e4 1c 6d 	movabs r10,0xbf58476d1ce4e5b9
 89e:	47 58 bf 
 8a1:	4d 0f af da          	imul   r11,r10
 8a5:	49 ba 00 00 00 00 00 	movabs r10,0x2000000000000000
 8ac:	00 00 20 
 8af:	4d 33 da             	xor    r11,r10
 8b2:	c4 43 fb f0 db 07    	rorx   r11,r11,0x7
 8b8:	4d 8b d5             	mov    r10,r13
 8bb:	4c 89 6c 24 40       	mov    QWORD PTR [rsp+0x40],r13
 8c0:	49 bd 15 7c 4a 7f b9 	movabs r13,0x9e3779b97f4a7c15
 8c7:	79 37 9e 
 8ca:	4d 0f af d5          	imul   r10,r13
 8ce:	4c 33 54 24 20       	xor    r10,QWORD PTR [rsp+0x20]
 8d3:	4d 33 f2             	xor    r14,r10
 8d6:	4d 33 de             	xor    r11,r14
 8d9:	4d 33 d9             	xor    r11,r9
 8dc:	49 33 eb             	xor    rbp,r11
 8df:	48 33 eb             	xor    rbp,rbx
 8e2:	4c 33 c5             	xor    r8,rbp
 8e5:	49 33 c8             	xor    rcx,r8
 8e8:	85 07                	test   DWORD PTR [rdi],eax
 8ea:	44 8b 54 24 2c       	mov    r10d,DWORD PTR [rsp+0x2c]
 8ef:	41 83 fa 01          	cmp    r10d,0x1
 8f3:	0f 8e 82 fe ff ff    	jle    77b <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6fb>
 8f9:	41 ba 01 00 00 00    	mov    r10d,0x1
 8ff:	e9 4a fe ff ff       	jmp    74e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6ce>
 904:	41 bb 02 00 00 00    	mov    r11d,0x2
 90a:	e9 ab fe ff ff       	jmp    7ba <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x73a>
 90f:	41 bb 01 00 00 00    	mov    r11d,0x1
 915:	e9 a0 fe ff ff       	jmp    7ba <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x73a>
 91a:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 91f:	c4 e1 f9 7e c3       	vmovq  rbx,xmm0
 924:	c4 c1 f9 7e c9       	vmovq  r9,xmm1
 929:	48 8b 3c 24          	mov    rdi,QWORD PTR [rsp]
 92d:	44 8b 5f 0c          	mov    r11d,DWORD PTR [rdi+0xc]
 931:	45 85 db             	test   r11d,r11d
 934:	0f 86 f4 00 00 00    	jbe    a2e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9ae>
 93a:	45 8d 43 ff          	lea    r8d,[r11-0x1]
 93e:	45 3b c3             	cmp    r8d,r11d
 941:	0f 83 5d 04 00 00    	jae    da4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xd24>
 947:	44 8b 57 10          	mov    r10d,DWORD PTR [rdi+0x10]
 94b:	49 8b 52 10          	mov    rdx,QWORD PTR [r10+0x10]
 94f:	48 3b d5             	cmp    rdx,rbp
 952:	0f 84 68 02 00 00    	je     bc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb40>
 958:	33 d2                	xor    edx,edx
 95a:	41 83 f8 01          	cmp    r8d,0x1
 95e:	0f 8e 9f 00 00 00    	jle    a03 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x983>
 964:	b8 d0 07 00 00       	mov    eax,0x7d0
 969:	48 8b f3             	mov    rsi,rbx
 96c:	4d 8b e9             	mov    r13,r9
 96f:	41 8b db             	mov    ebx,r11d
 972:	2b 5c 24 28          	sub    ebx,DWORD PTR [rsp+0x28]
 976:	ff cb                	dec    ebx
 978:	45 33 c9             	xor    r9d,r9d
 97b:	44 3b 44 24 28       	cmp    r8d,DWORD PTR [rsp+0x28]
 980:	41 0f 4c d9          	cmovl  ebx,r9d
 984:	81 fb d0 07 00 00    	cmp    ebx,0x7d0
 98a:	0f 47 d8             	cmova  ebx,eax
 98d:	03 5c 24 28          	add    ebx,DWORD PTR [rsp+0x28]
 991:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
 998:	00 
 999:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
 9a0:	44 8b 4c 24 28       	mov    r9d,DWORD PTR [rsp+0x28]
 9a5:	46 8b 54 8f 10       	mov    r10d,DWORD PTR [rdi+r9*4+0x10]
 9aa:	4d 8b 4a 10          	mov    r9,QWORD PTR [r10+0x10]
 9ae:	4c 3b cd             	cmp    r9,rbp
 9b1:	0f 84 5c 01 00 00    	je     b13 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa93>
 9b7:	45 33 d2             	xor    r10d,r10d
 9ba:	41 8b d2             	mov    edx,r10d
 9bd:	44 8b 54 24 28       	mov    r10d,DWORD PTR [rsp+0x28]
 9c2:	46 8b 54 97 14       	mov    r10d,DWORD PTR [rdi+r10*4+0x14]
 9c7:	4d 8b 4a 10          	mov    r9,QWORD PTR [r10+0x10]
 9cb:	4c 3b cd             	cmp    r9,rbp
 9ce:	0f 84 51 01 00 00    	je     b25 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xaa5>
 9d4:	45 33 d2             	xor    r10d,r10d
 9d7:	41 8b d2             	mov    edx,r10d
 9da:	44 8b 4c 24 28       	mov    r9d,DWORD PTR [rsp+0x28]
 9df:	41 83 c1 02          	add    r9d,0x2
 9e3:	44 89 4c 24 28       	mov    DWORD PTR [rsp+0x28],r9d
 9e8:	44 3b cb             	cmp    r9d,ebx
 9eb:	7c b3                	jl     9a0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x920>
 9ed:	4d 8b 57 30          	mov    r10,QWORD PTR [r15+0x30]
 9f1:	41 85 02             	test   DWORD PTR [r10],eax
 9f4:	45 3b c8             	cmp    r9d,r8d
 9f7:	0f 8c 72 ff ff ff    	jl     96f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x8ef>
 9fd:	48 8b de             	mov    rbx,rsi
 a00:	4d 8b cd             	mov    r9,r13
 a03:	44 8b 44 24 28       	mov    r8d,DWORD PTR [rsp+0x28]
 a08:	45 3b c3             	cmp    r8d,r11d
 a0b:	7d 26                	jge    a33 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9b3>
 a0d:	66 66 90             	data16 xchg ax,ax
 a10:	46 8b 54 87 10       	mov    r10d,DWORD PTR [rdi+r8*4+0x10]
 a15:	49 8b 72 10          	mov    rsi,QWORD PTR [r10+0x10]
 a19:	48 3b f5             	cmp    rsi,rbp
 a1c:	0f 84 15 01 00 00    	je     b37 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xab7>
 a22:	33 d2                	xor    edx,edx
 a24:	41 ff c0             	inc    r8d
 a27:	45 3b c3             	cmp    r8d,r11d
 a2a:	7c e4                	jl     a10 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x990>
 a2c:	eb 05                	jmp    a33 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9b3>
 a2e:	ba 01 00 00 00       	mov    edx,0x1
 a33:	49 8b 87 c8 01 00 00 	mov    rax,QWORD PTR [r15+0x1c8]
 a3a:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
 a3f:	4c 2b 54 24 20       	sub    r10,QWORD PTR [rsp+0x20]
 a44:	4c 8b c0             	mov    r8,rax
 a47:	49 83 c0 40          	add    r8,0x40
 a4b:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
 a4f:	c4 e1 fb 2a c5       	vcvtsi2sd xmm0,xmm0,rbp
 a54:	c5 f1 ef c9          	vpxor  xmm1,xmm1,xmm1
 a58:	c4 c1 f3 2a ca       	vcvtsi2sd xmm1,xmm1,r10
 a5d:	c5 f3 5e 15 fb f5 ff 	vdivsd xmm2,xmm1,QWORD PTR [rip+0xfffffffffffff5fb]        # 60 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;-0x20>
 a64:	ff 
 a65:	c5 f3 5e 0d fb f5 ff 	vdivsd xmm1,xmm1,QWORD PTR [rip+0xfffffffffffff5fb]        # 68 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;-0x18>
 a6c:	ff 
 a6d:	c5 fb 5e 05 eb f5 ff 	vdivsd xmm0,xmm0,QWORD PTR [rip+0xfffffffffffff5eb]        # 60 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;-0x20>
 a74:	ff 
 a75:	c5 fb 5e c9          	vdivsd xmm1,xmm0,xmm1
 a79:	4d 3b 87 d8 01 00 00 	cmp    r8,QWORD PTR [r15+0x1d8]
 a80:	0f 83 72 01 00 00    	jae    bf8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb78>
 a86:	4d 89 87 c8 01 00 00 	mov    QWORD PTR [r15+0x1c8],r8
 a8d:	41 0f 18 80 00 01 00 	prefetchnta BYTE PTR [r8+0x100]
 a94:	00 
 a95:	48 c7 00 01 00 00 00 	mov    QWORD PTR [rax],0x1
 a9c:	4c 8b d0             	mov    r10,rax
 a9f:	49 83 c2 10          	add    r10,0x10
 aa3:	c7 40 08 80 38 04 01 	mov    DWORD PTR [rax+0x8],0x1043880
 aaa:	44 89 60 0c          	mov    DWORD PTR [rax+0xc],r12d
 aae:	c5 fd ef c0          	vpxor  ymm0,ymm0,ymm0
 ab2:	62 d1 fe 28 7f 02    	vmovdqu64 YMMWORD PTR [r10],ymm0
 ab8:	62 d1 fe 08 7f 42 02 	vmovdqu64 XMMWORD PTR [r10+0x20],xmm0
 abf:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
 ac4:	4d 2b 4a 10          	sub    r9,QWORD PTR [r10+0x10]
 ac8:	49 2b 5a 18          	sub    rbx,QWORD PTR [r10+0x18]
 acc:	45 85 db             	test   r11d,r11d
 acf:	0f 86 67 02 00 00    	jbe    d3c <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xcbc>
 ad5:	44 8b 5f 10          	mov    r11d,DWORD PTR [rdi+0x10]
 ad9:	4d 8b 53 18          	mov    r10,QWORD PTR [r11+0x18]
 add:	4c 89 50 30          	mov    QWORD PTR [rax+0x30],r10
 ae1:	88 50 0c             	mov    BYTE PTR [rax+0xc],dl
 ae4:	48 89 58 28          	mov    QWORD PTR [rax+0x28],rbx
 ae8:	4c 89 48 20          	mov    QWORD PTR [rax+0x20],r9
 aec:	c5 fb 11 48 18       	vmovsd QWORD PTR [rax+0x18],xmm1
 af1:	c5 fb 11 50 10       	vmovsd QWORD PTR [rax+0x10],xmm2
 af6:	41 ba 00 00 30 ff    	mov    r10d,0xff300000
 afc:	4c 8d 40 38          	lea    r8,[rax+0x38]
 b00:	45 89 10             	mov    DWORD PTR [r8],r10d
 b03:	48 83 c4 70          	add    rsp,0x70
 b07:	5d                   	pop    rbp
 b08:	49 3b 67 28          	cmp    rsp,QWORD PTR [r15+0x28]
 b0c:	0f 87 a7 03 00 00    	ja     eb9 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe39>
 b12:	c3                   	ret
 b13:	4d 8b 52 18          	mov    r10,QWORD PTR [r10+0x18]
 b17:	4c 3b d1             	cmp    r10,rcx
 b1a:	0f 85 97 fe ff ff    	jne    9b7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x937>
 b20:	e9 98 fe ff ff       	jmp    9bd <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x93d>
 b25:	4d 8b 52 18          	mov    r10,QWORD PTR [r10+0x18]
 b29:	4c 3b d1             	cmp    r10,rcx
 b2c:	0f 85 a2 fe ff ff    	jne    9d4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x954>
 b32:	e9 a3 fe ff ff       	jmp    9da <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x95a>
 b37:	4d 8b 52 18          	mov    r10,QWORD PTR [r10+0x18]
 b3b:	4c 3b d1             	cmp    r10,rcx
 b3e:	0f 85 de fe ff ff    	jne    a22 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9a2>
 b44:	e9 db fe ff ff       	jmp    a24 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9a4>
 b49:	33 db                	xor    ebx,ebx
 b4b:	45 33 c9             	xor    r9d,r9d
 b4e:	e9 85 fa ff ff       	jmp    5d8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x558>
 b53:	be e4 ff ff ff       	mov    esi,0xffffffe4
 b58:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 b5d:	4c 8b 4c 24 10       	mov    r9,QWORD PTR [rsp+0x10]
 b62:	4c 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],r9
 b67:	4c 8b 4c 24 30       	mov    r9,QWORD PTR [rsp+0x30]
 b6c:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
 b71:	4c 89 5c 24 30       	mov    QWORD PTR [rsp+0x30],r11
 b76:	44 89 44 24 48       	mov    DWORD PTR [rsp+0x48],r8d
 b7b:	44 89 54 24 4c       	mov    DWORD PTR [rsp+0x4c],r10d
 b80:	66 66 90             	data16 xchg ax,ax
 b83:	e8 38 53 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 b88:	0f 1f 84 00 20 0c 00 	nop    DWORD PTR [rax+rax*1+0xf000c20]
 b8f:	0f 
 b90:	be f6 ff ff ff       	mov    esi,0xfffffff6
 b95:	48 8b 6c 24 28       	mov    rbp,QWORD PTR [rsp+0x28]
 b9a:	90                   	nop
 b9b:	e8 20 53 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 ba0:	0f 1f 84 00 38 0c 00 	nop    DWORD PTR [rax+rax*1+0x10000c38]
 ba7:	10 
 ba8:	be f6 ff ff ff       	mov    esi,0xfffffff6
 bad:	48 8b 6c 24 28       	mov    rbp,QWORD PTR [rsp+0x28]
 bb2:	90                   	nop
 bb3:	e8 08 53 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 bb8:	0f 1f 84 00 50 0c 00 	nop    DWORD PTR [rax+rax*1+0x11000c50]
 bbf:	11 
 bc0:	4d 8b 52 18          	mov    r10,QWORD PTR [r10+0x18]
 bc4:	4c 3b d1             	cmp    r10,rcx
 bc7:	0f 85 8b fd ff ff    	jne    958 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x8d8>
 bcd:	ba 01 00 00 00       	mov    edx,0x1
 bd2:	e9 83 fd ff ff       	jmp    95a <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x8da>
 bd7:	33 c9                	xor    ecx,ecx
 bd9:	4c 8b cb             	mov    r9,rbx
 bdc:	e9 2b f5 ff ff       	jmp    10c <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x8c>
 be1:	33 ff                	xor    edi,edi
 be3:	e9 44 f5 ff ff       	jmp    12c <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xac>
 be8:	45 33 c0             	xor    r8d,r8d
 beb:	e9 6e f5 ff ff       	jmp    15e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xde>
 bf0:	45 33 f6             	xor    r14d,r14d
 bf3:	e9 84 f5 ff ff       	jmp    17c <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xfc>
 bf8:	c5 fb 11 4c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm1
 bfe:	c5 fb 11 54 24 20    	vmovsd QWORD PTR [rsp+0x20],xmm2
 c04:	89 54 24 1c          	mov    DWORD PTR [rsp+0x1c],edx
 c08:	44 89 5c 24 18       	mov    DWORD PTR [rsp+0x18],r11d
 c0d:	4c 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],r9
 c12:	48 89 1c 24          	mov    QWORD PTR [rsp],rbx
 c16:	48 8b ef             	mov    rbp,rdi
 c19:	48 be 80 38 04 29 00 	movabs rsi,0x29043880
 c20:	00 00 00 
 c23:	e8 98 55 94 ff       	call   ffffffffff9461c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff946140>
 c28:	0f 1f 84 00 c0 0c 00 	nop    DWORD PTR [rax+rax*1+0x12000cc0]
 c2f:	12 
 c30:	48 8b fd             	mov    rdi,rbp
 c33:	48 8b 1c 24          	mov    rbx,QWORD PTR [rsp]
 c37:	4c 8b 4c 24 08       	mov    r9,QWORD PTR [rsp+0x8]
 c3c:	44 8b 5c 24 18       	mov    r11d,DWORD PTR [rsp+0x18]
 c41:	8b 54 24 1c          	mov    edx,DWORD PTR [rsp+0x1c]
 c45:	c5 fb 10 54 24 20    	vmovsd xmm2,QWORD PTR [rsp+0x20]
 c4b:	c5 fb 10 4c 24 28    	vmovsd xmm1,QWORD PTR [rsp+0x28]
 c51:	e9 69 fe ff ff       	jmp    abf <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa3f>
 c56:	33 c9                	xor    ecx,ecx
 c58:	e9 cc fc ff ff       	jmp    929 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x8a9>
 c5d:	be df ff ff ff       	mov    esi,0xffffffdf
 c62:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 c67:	4c 8b 5c 24 10       	mov    r11,QWORD PTR [rsp+0x10]
 c6c:	4c 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],r11
 c71:	4c 8b 5c 24 20       	mov    r11,QWORD PTR [rsp+0x20]
 c76:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
 c7b:	4c 8b 5c 24 38       	mov    r11,QWORD PTR [rsp+0x38]
 c80:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
 c85:	4c 8b 5c 24 40       	mov    r11,QWORD PTR [rsp+0x40]
 c8a:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
 c8f:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
 c94:	66 66 90             	data16 xchg ax,ax
 c97:	e8 24 52 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 c9c:	0f 1f 84 00 34 0d 00 	nop    DWORD PTR [rax+rax*1+0x13000d34]
 ca3:	13 
 ca4:	be f6 ff ff ff       	mov    esi,0xfffffff6
 ca9:	66 90                	xchg   ax,ax
 cab:	e8 10 52 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 cb0:	0f 1f 84 00 48 0d 00 	nop    DWORD PTR [rax+rax*1+0x14000d48]
 cb7:	14 
 cb8:	be be ff ff ff       	mov    esi,0xffffffbe
 cbd:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 cc2:	48 89 0c 24          	mov    QWORD PTR [rsp],rcx
 cc6:	48 89 7c 24 08       	mov    QWORD PTR [rsp+0x8],rdi
 ccb:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
 cd0:	4c 89 74 24 18       	mov    QWORD PTR [rsp+0x18],r14
 cd5:	4c 89 6c 24 28       	mov    QWORD PTR [rsp+0x28],r13
 cda:	90                   	nop
 cdb:	e8 e0 51 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 ce0:	0f 1f 84 00 78 0d 00 	nop    DWORD PTR [rax+rax*1+0x15000d78]
 ce7:	15 
 ce8:	4c 8b d5             	mov    r10,rbp
 ceb:	49 8b de             	mov    rbx,r14
 cee:	4c 8b 34 24          	mov    r14,QWORD PTR [rsp]
 cf2:	eb 0d                	jmp    d01 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc81>
 cf4:	49 8b de             	mov    rbx,r14
 cf7:	4c 8b 34 24          	mov    r14,QWORD PTR [rsp]
 cfb:	eb 04                	jmp    d01 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc81>
 cfd:	4c 8b 34 24          	mov    r14,QWORD PTR [rsp]
 d01:	be 85 ff ff ff       	mov    esi,0xffffff85
 d06:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 d0b:	4c 89 34 24          	mov    QWORD PTR [rsp],r14
 d0f:	4c 8b 5c 24 20       	mov    r11,QWORD PTR [rsp+0x20]
 d14:	4c 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],r11
 d19:	4c 89 6c 24 10       	mov    QWORD PTR [rsp+0x10],r13
 d1e:	4c 89 4c 24 18       	mov    QWORD PTR [rsp+0x18],r9
 d23:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
 d28:	48 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],rbx
 d2d:	66 90                	xchg   ax,ax
 d2f:	e8 8c 51 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 d34:	0f 1f 84 00 cc 0d 00 	nop    DWORD PTR [rax+rax*1+0x16000dcc]
 d3b:	16 
 d3c:	be e4 ff ff ff       	mov    esi,0xffffffe4
 d41:	49 8b e9             	mov    rbp,r9
 d44:	48 89 1c 24          	mov    QWORD PTR [rsp],rbx
 d48:	48 89 7c 24 08       	mov    QWORD PTR [rsp+0x8],rdi
 d4d:	48 89 44 24 18       	mov    QWORD PTR [rsp+0x18],rax
 d52:	c5 fb 11 54 24 20    	vmovsd QWORD PTR [rsp+0x20],xmm2
 d58:	c5 fb 11 4c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm1
 d5e:	89 54 24 30          	mov    DWORD PTR [rsp+0x30],edx
 d62:	90                   	nop
 d63:	e8 58 51 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 d68:	0f 1f 84 00 00 0e 00 	nop    DWORD PTR [rax+rax*1+0x17000e00]
 d6f:	17 
 d70:	be 6e ff ff ff       	mov    esi,0xffffff6e
 d75:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 d7a:	4c 89 74 24 08       	mov    QWORD PTR [rsp+0x8],r14
 d7f:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
 d84:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
 d89:	44 8b 5c 24 2c       	mov    r11d,DWORD PTR [rsp+0x2c]
 d8e:	45 8b d3             	mov    r10d,r11d
 d91:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
 d96:	90                   	nop
 d97:	e8 24 51 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 d9c:	0f 1f 84 00 34 0e 00 	nop    DWORD PTR [rax+rax*1+0x18000e34]
 da3:	18 
 da4:	be 6e ff ff ff       	mov    esi,0xffffff6e
 da9:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
 dae:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
 db2:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
 db7:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
 dbc:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
 dc1:	48 89 7c 24 28       	mov    QWORD PTR [rsp+0x28],rdi
 dc6:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
 dcb:	48 89 5c 24 38       	mov    QWORD PTR [rsp+0x38],rbx
 dd0:	44 89 5c 24 44       	mov    DWORD PTR [rsp+0x44],r11d
 dd5:	66 90                	xchg   ax,ax
 dd7:	e8 e4 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 ddc:	0f 1f 84 00 74 0e 00 	nop    DWORD PTR [rax+rax*1+0x19000e74]
 de3:	19 
 de4:	be f6 ff ff ff       	mov    esi,0xfffffff6
 de9:	41 8b ea             	mov    ebp,r10d
 dec:	66 66 90             	data16 xchg ax,ax
 def:	e8 cc 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 df4:	0f 1f 84 00 8c 0e 00 	nop    DWORD PTR [rax+rax*1+0x1a000e8c]
 dfb:	1a 
 dfc:	be f6 ff ff ff       	mov    esi,0xfffffff6
 e01:	66 90                	xchg   ax,ax
 e03:	e8 b8 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 e08:	0f 1f 84 00 a0 0e 00 	nop    DWORD PTR [rax+rax*1+0x1b000ea0]
 e0f:	1b 
 e10:	be f4 ff ff ff       	mov    esi,0xfffffff4
 e15:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
 e1a:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
 e1f:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
 e24:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
 e29:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
 e2e:	90                   	nop
 e2f:	e8 8c 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 e34:	0f 1f 84 00 cc 0e 00 	nop    DWORD PTR [rax+rax*1+0x1c000ecc]
 e3b:	1c 
 e3c:	be f6 ff ff ff       	mov    esi,0xfffffff6
 e41:	66 90                	xchg   ax,ax
 e43:	e8 78 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 e48:	0f 1f 84 00 e0 0e 00 	nop    DWORD PTR [rax+rax*1+0x1d000ee0]
 e4f:	1d 
 e50:	be f6 ff ff ff       	mov    esi,0xfffffff6
 e55:	66 90                	xchg   ax,ax
 e57:	e8 64 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 e5c:	0f 1f 84 00 f4 0e 00 	nop    DWORD PTR [rax+rax*1+0x1e000ef4]
 e63:	1e 
 e64:	be f6 ff ff ff       	mov    esi,0xfffffff6
 e69:	66 90                	xchg   ax,ax
 e6b:	e8 50 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 e70:	0f 1f 84 00 08 0f 00 	nop    DWORD PTR [rax+rax*1+0x1f000f08]
 e77:	1f 
 e78:	be f6 ff ff ff       	mov    esi,0xfffffff6
 e7d:	66 90                	xchg   ax,ax
 e7f:	e8 3c 50 94 ff       	call   ffffffffff945ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945e40>
 e84:	0f 1f 84 00 1c 0f 00 	nop    DWORD PTR [rax+rax*1+0x20000f1c]
 e8b:	20 
 e8c:	48 8b f0             	mov    rsi,rax
 e8f:	eb 1e                	jmp    eaf <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe2f>
 e91:	eb 14                	jmp    ea7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe27>
 e93:	eb 12                	jmp    ea7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe27>
 e95:	eb 10                	jmp    ea7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe27>
 e97:	48 8b f0             	mov    rsi,rax
 e9a:	eb 13                	jmp    eaf <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe2f>
 e9c:	48 8b f0             	mov    rsi,rax
 e9f:	eb 0e                	jmp    eaf <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe2f>
 ea1:	eb 04                	jmp    ea7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe27>
 ea3:	eb 02                	jmp    ea7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe27>
 ea5:	eb 00                	jmp    ea7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe27>
 ea7:	48 8b f0             	mov    rsi,rax
 eaa:	eb 03                	jmp    eaf <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe2f>
 eac:	48 8b f0             	mov    rsi,rax
 eaf:	48 83 c4 70          	add    rsp,0x70
 eb3:	5d                   	pop    rbp
 eb4:	e9 07 da 94 ff       	jmp    ffffffffff94e8c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff94e840>
 eb9:	49 ba a8 47 00 9c 78 	movabs r10,0x79789c0047a8
 ec0:	79 00 00 
 ec3:	4d 89 97 38 05 00 00 	mov    QWORD PTR [r15+0x538],r10
 eca:	e9 f1 3f 86 ff       	jmp    ffffffffff864ec0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff864e40>
 ecf:	e8 4c aa 84 ff       	call   ffffffffff84b920 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff84b8a0>
 ed4:	e9 d1 f1 ff ff       	jmp    aa <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2a>
 ed9:	f4                   	hlt
 eda:	f4                   	hlt
 edb:	f4                   	hlt
 edc:	f4                   	hlt
 edd:	f4                   	hlt
 ede:	f4                   	hlt
 edf:	f4                   	hlt
 ee0:	48 bb 00 00 00 00 00 	movabs rbx,0x0
 ee7:	00 00 00 
 eea:	e9 fb ff ff ff       	jmp    eea <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe6a>
 eef:	48 bb 00 00 00 00 00 	movabs rbx,0x0
 ef6:	00 00 00 
 ef9:	e9 fb ff ff ff       	jmp    ef9 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe79>
 efe:	48 bb 00 00 00 00 00 	movabs rbx,0x0
 f05:	00 00 00 
 f08:	e9 fb ff ff ff       	jmp    f08 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe88>
 f0d:	48 bb 00 00 00 00 00 	movabs rbx,0x0
 f14:	00 00 00 
 f17:	e9 fb ff ff ff       	jmp    f17 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe97>
 f1c:	48 bb 00 00 00 00 00 	movabs rbx,0x0
 f23:	00 00 00 
 f26:	e9 fb ff ff ff       	jmp    f26 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xea6>
 f2b:	e9 90 46 94 ff       	jmp    ffffffffff9455c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff945540>
 f30:	e8 00 00 00 00       	call   f35 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xeb5>
 f35:	48 83 2c 24 05       	sub    QWORD PTR [rsp],0x5
 f3a:	e9 01 27 86 ff       	jmp    ffffffffff863640 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV2(J)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff8635c0>
 f3f:	f4                   	hlt
