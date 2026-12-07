
/home/kelvingorekore/.debug/jit/java-jit-20261128.XXyfa7Rd/jitted-3786958-1597.so:     file format elf64-x86-64


Disassembly of section .text:

0000000000000080 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J>:
      80:	66 90                	xchg   ax,ax
      82:	44 8b 56 08          	mov    r10d,DWORD PTR [rsi+0x8]
      86:	44 3b 50 08          	cmp    r10d,DWORD PTR [rax+0x8]
      8a:	0f 85 d0 05 83 ff    	jne    ffffffffff830660 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff8305e0>
      90:	89 84 24 00 c0 fe ff 	mov    DWORD PTR [rsp-0x14000],eax
      97:	55                   	push   rbp
      98:	48 81 ec d0 00 00 00 	sub    rsp,0xd0
      9f:	90                   	nop
      a0:	41 81 7f 20 01 00 00 	cmp    DWORD PTR [r15+0x20],0x1
      a7:	00 
      a8:	0f 85 0e 20 00 00    	jne    20bc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x203c>
      ae:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
      b3:	4c 89 44 24 70       	mov    QWORD PTR [rsp+0x70],r8
      b8:	48 89 54 24 08       	mov    QWORD PTR [rsp+0x8],rdx
      bd:	89 7c 24 04          	mov    DWORD PTR [rsp+0x4],edi
      c1:	89 0c 24             	mov    DWORD PTR [rsp],ecx
      c4:	4c 8b de             	mov    r11,rsi
      c7:	4c 8b 46 20          	mov    r8,QWORD PTR [rsi+0x20]
      cb:	4c 63 d1             	movsxd r10,ecx
      ce:	8d 4f 07             	lea    ecx,[rdi+0x7]
      d1:	83 e1 f8             	and    ecx,0xfffffff8
      d4:	83 c1 20             	add    ecx,0x20
      d7:	48 63 f1             	movsxd rsi,ecx
      da:	4c 0f af d6          	imul   r10,rsi
      de:	4d 03 d0             	add    r10,r8
      e1:	4d 8b ca             	mov    r9,r10
      e4:	4d 2b 4b 28          	sub    r9,QWORD PTR [r11+0x28]
      e8:	49 8b 9f 68 04 00 00 	mov    rbx,QWORD PTR [r15+0x468]
      ef:	48 8b 2b             	mov    rbp,QWORD PTR [rbx]
      f2:	4d 3b 4b 10          	cmp    r9,QWORD PTR [r11+0x10]
      f6:	0f 8f a8 0e 00 00    	jg     fa4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xf24>
      fc:	8b 3c 24             	mov    edi,DWORD PTR [rsp]
      ff:	85 ff                	test   edi,edi
     101:	0f 8e 95 0e 00 00    	jle    f9c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xf1c>
     107:	45 8b 4b 38          	mov    r9d,DWORD PTR [r11+0x38]
     10b:	49 8b 53 18          	mov    rdx,QWORD PTR [r11+0x18]
     10f:	45 8b 51 08          	mov    r10d,DWORD PTR [r9+0x8]
     113:	41 81 fa 30 e8 00 01 	cmp    r10d,0x100e830
     11a:	0f 85 a0 1c 00 00    	jne    1dc0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d40>
     120:	49 8b d9             	mov    rbx,r9
     123:	44 0f b6 53 0c       	movzx  r10d,BYTE PTR [rbx+0xc]
     128:	45 85 d2             	test   r10d,r10d
     12b:	0f 85 9a 1c 00 00    	jne    1dcb <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d4b>
     131:	48 8b 43 10          	mov    rax,QWORD PTR [rbx+0x10]
     135:	4c 8d 50 f9          	lea    r10,[rax-0x7]
     139:	4d 85 d2             	test   r10,r10
     13c:	0f 8c 94 1c 00 00    	jl     1dd6 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d56>
     142:	4d 8b ea             	mov    r13,r10
     145:	48 89 54 24 30       	mov    QWORD PTR [rsp+0x30],rdx
     14a:	c4 e1 f9 6e e5       	vmovq  xmm4,rbp
     14f:	c4 c1 f9 6e d0       	vmovq  xmm2,r8
     154:	44 8b 53 18          	mov    r10d,DWORD PTR [rbx+0x18]
     158:	c4 c1 79 6e f2       	vmovd  xmm6,r10d
     15d:	c4 e1 f9 6e eb       	vmovq  xmm5,rbx
     162:	45 8b 52 0c          	mov    r10d,DWORD PTR [r10+0xc]
     166:	45 85 d2             	test   r10d,r10d
     169:	0f 8c 72 1c 00 00    	jl     1de1 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d61>
     16f:	4c 8d 50 fd          	lea    r10,[rax-0x3]
     173:	49 8b d2             	mov    rdx,r10
     176:	4d 85 d2             	test   r10,r10
     179:	0f 8c 6d 1c 00 00    	jl     1dec <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d6c>
     17f:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
     183:	85 db                	test   ebx,ebx
     185:	0f 8e 71 1c 00 00    	jle    1dfc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d7c>
     18b:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
     190:	45 8b 42 08          	mov    r8d,DWORD PTR [r10+0x8]
     194:	41 81 f8 30 e8 00 01 	cmp    r8d,0x100e830
     19b:	0f 85 6a 1c 00 00    	jne    1e0b <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d8b>
     1a1:	85 db                	test   ebx,ebx
     1a3:	0f 8c 71 1c 00 00    	jl     1e1a <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d9a>
     1a9:	48 89 34 24          	mov    QWORD PTR [rsp],rsi
     1ad:	c5 f9 6e d9          	vmovd  xmm3,ecx
     1b1:	c4 c1 f9 6e ca       	vmovq  xmm1,r10
     1b6:	c4 c1 f9 6e c3       	vmovq  xmm0,r11
     1bb:	89 5c 24 78          	mov    DWORD PTR [rsp+0x78],ebx
     1bf:	89 7c 24 10          	mov    DWORD PTR [rsp+0x10],edi
     1c3:	c4 c1 f9 6e fa       	vmovq  xmm7,r10
     1c8:	4c 63 d3             	movsxd r10,ebx
     1cb:	4c 89 94 24 80 00 00 	mov    QWORD PTR [rsp+0x80],r10
     1d2:	00 
     1d3:	c4 c1 f9 7e fa       	vmovq  r10,xmm7
     1d8:	4d 8b 52 10          	mov    r10,QWORD PTR [r10+0x10]
     1dc:	4c 2b 94 24 80 00 00 	sub    r10,QWORD PTR [rsp+0x80]
     1e3:	00 
     1e4:	49 ff c2             	inc    r10
     1e7:	4d 85 d2             	test   r10,r10
     1ea:	0f 8c 39 1c 00 00    	jl     1e29 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1da9>
     1f0:	4d 85 d2             	test   r10,r10
     1f3:	0f 86 44 1c 00 00    	jbe    1e3d <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1dbd>
     1f9:	4c 8b d0             	mov    r10,rax
     1fc:	4c 2b 94 24 80 00 00 	sub    r10,QWORD PTR [rsp+0x80]
     203:	00 
     204:	49 ff c2             	inc    r10
     207:	4d 85 d2             	test   r10,r10
     20a:	0f 8c 41 1c 00 00    	jl     1e51 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1dd1>
     210:	4c 89 94 24 90 00 00 	mov    QWORD PTR [rsp+0x90],r10
     217:	00 
     218:	44 8d 5b ff          	lea    r11d,[rbx-0x1]
     21c:	41 83 fb 3f          	cmp    r11d,0x3f
     220:	0f 83 26 1b 00 00    	jae    1d4c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1ccc>
     226:	c4 c1 f9 7e fa       	vmovq  r10,xmm7
     22b:	49 8b 4a 20          	mov    rcx,QWORD PTR [r10+0x20]
     22f:	c4 c1 f9 7e ea       	vmovq  r10,xmm5
     234:	4d 8b 52 20          	mov    r10,QWORD PTR [r10+0x20]
     238:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
     23d:	4c 03 d0             	add    r10,rax
     240:	49 3b ca             	cmp    rcx,r10
     243:	0f 8c 1c 1c 00 00    	jl     1e65 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1de5>
     249:	83 fb 08             	cmp    ebx,0x8
     24c:	0f 8c 30 1c 00 00    	jl     1e82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1e02>
     252:	4d 8b d5             	mov    r10,r13
     255:	4c 89 94 24 a8 00 00 	mov    QWORD PTR [rsp+0xa8],r10
     25c:	00 
     25d:	4c 8b d2             	mov    r10,rdx
     260:	4c 89 94 24 98 00 00 	mov    QWORD PTR [rsp+0x98],r10
     267:	00 
     268:	c4 c1 79 7e f2       	vmovd  r10d,xmm6
     26d:	45 8b 52 18          	mov    r10d,DWORD PTR [r10+0x18]
     271:	c4 41 79 6e ca       	vmovd  xmm9,r10d
     276:	c4 41 f9 6e c2       	vmovq  xmm8,r10
     27b:	c4 c1 f9 7e fa       	vmovq  r10,xmm7
     280:	45 8b 52 18          	mov    r10d,DWORD PTR [r10+0x18]
     284:	c4 41 79 6e d2       	vmovd  xmm10,r10d
     289:	44 8b d3             	mov    r10d,ebx
     28c:	41 83 e2 38          	and    r10d,0x38
     290:	44 89 54 24 5c       	mov    DWORD PTR [rsp+0x5c],r10d
     295:	4c 8b 94 24 80 00 00 	mov    r10,QWORD PTR [rsp+0x80]
     29c:	00 
     29d:	49 c1 e2 20          	shl    r10,0x20
     2a1:	c4 41 f9 6e da       	vmovq  xmm11,r10
     2a6:	44 8b 54 24 5c       	mov    r10d,DWORD PTR [rsp+0x5c]
     2ab:	41 83 c2 e8          	add    r10d,0xffffffe8
     2af:	c4 41 79 6e e2       	vmovd  xmm12,r10d
     2b4:	45 33 d2             	xor    r10d,r10d
     2b7:	45 33 db             	xor    r11d,r11d
     2ba:	c4 41 f9 6e eb       	vmovq  xmm13,r11
     2bf:	e9 4e 01 00 00       	jmp    412 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x392>
     2c4:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     2ca:	49 63 f8             	movsxd rdi,r8d
     2cd:	4c 8b d6             	mov    r10,rsi
     2d0:	4d 8b 14 3a          	mov    r10,QWORD PTR [r10+rdi*1]
     2d4:	4c 89 54 3a 20       	mov    QWORD PTR [rdx+rdi*1+0x20],r10
     2d9:	41 83 c0 08          	add    r8d,0x8
     2dd:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     2e2:	7c e6                	jl     2ca <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x24a>
     2e4:	8b 7c 24 78          	mov    edi,DWORD PTR [rsp+0x78]
     2e8:	41 2b f8             	sub    edi,r8d
     2eb:	83 ff 04             	cmp    edi,0x4
     2ee:	0f 8d cc 17 00 00    	jge    1ac0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1a40>
     2f4:	83 ff 02             	cmp    edi,0x2
     2f7:	0f 8d 5b 18 00 00    	jge    1b58 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1ad8>
     2fd:	83 ff 01             	cmp    edi,0x1
     300:	0f 84 ea 18 00 00    	je     1bf0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1b70>
     306:	c4 61 f9 6e fe       	vmovq  xmm15,rsi
     30b:	48 8b f0             	mov    rsi,rax
     30e:	49 ba 15 7c 4a 7f b9 	movabs r10,0x9e3779b97f4a7c15
     315:	79 37 9e 
     318:	49 0f af f2          	imul   rsi,r10
     31c:	c4 63 fb f0 d0 29    	rorx   r10,rax,0x29
     322:	49 b8 00 00 00 00 00 	movabs r8,0xb0b0000000000000
     329:	00 b0 b0 
     32c:	4d 33 d0             	xor    r10,r8
     32f:	4c 8b c6             	mov    r8,rsi
     332:	48 bf 00 00 00 00 00 	movabs rdi,0xa11ce00000000000
     339:	e0 1c a1 
     33c:	4c 33 c7             	xor    r8,rdi
     33f:	48 3b 8c 24 a8 00 00 	cmp    rcx,QWORD PTR [rsp+0xa8]
     346:	00 
     347:	0f 83 63 11 00 00    	jae    14b0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1430>
     34d:	48 85 db             	test   rbx,rbx
     350:	0f 85 be 16 00 00    	jne    1a14 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1994>
     356:	c5 79 7e cf          	vmovd  edi,xmm9
     35a:	85 ff                	test   edi,edi
     35c:	0f 85 32 07 00 00    	jne    a94 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xa14>
     362:	4c 89 42 20          	mov    QWORD PTR [rdx+0x20],r8
     366:	4c 8b 8c 24 80 00 00 	mov    r9,QWORD PTR [rsp+0x80]
     36d:	00 
     36e:	4d 03 cb             	add    r9,r11
     371:	49 8d 49 18          	lea    rcx,[r9+0x18]
     375:	48 3b 8c 24 a8 00 00 	cmp    rcx,QWORD PTR [rsp+0xa8]
     37c:	00 
     37d:	0f 83 d1 11 00 00    	jae    1554 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x14d4>
     383:	4c 03 4c 24 18       	add    r9,QWORD PTR [rsp+0x18]
     388:	c4 41 79 7e cb       	vmovd  r11d,xmm9
     38d:	45 85 db             	test   r11d,r11d
     390:	0f 85 c2 07 00 00    	jne    b58 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xad8>
     396:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
     39b:	4c 33 de             	xor    r11,rsi
     39e:	c4 43 fb f0 c0 35    	rorx   r8,r8,0x35
     3a4:	48 c1 e5 20          	shl    rbp,0x20
     3a8:	4d 89 51 18          	mov    QWORD PTR [r9+0x18],r10
     3ac:	c4 43 fb f0 ca 13    	rorx   r9,r10,0x13
     3b2:	62 c1 fd 08 7e ca    	vmovq  r10,xmm17
     3b8:	49 83 c2 78          	add    r10,0x78
     3bc:	49 0b ea             	or     rbp,r10
     3bf:	4c 33 dd             	xor    r11,rbp
     3c2:	c4 c1 f9 7e d2       	vmovq  r10,xmm2
     3c7:	4c 03 14 24          	add    r10,QWORD PTR [rsp]
     3cb:	c4 c1 f9 6e d2       	vmovq  xmm2,r10
     3d0:	49 8b 4f 30          	mov    rcx,QWORD PTR [r15+0x30]
     3d4:	4c 63 54 24 7c       	movsxd r10,DWORD PTR [rsp+0x7c]
     3d9:	c4 61 f9 7e db       	vmovq  rbx,xmm11
     3de:	49 0b da             	or     rbx,r10
     3e1:	4c 33 db             	xor    r11,rbx
     3e4:	4d 33 d8             	xor    r11,r8
     3e7:	4d 33 d9             	xor    r11,r9
     3ea:	c4 41 f9 7e ea       	vmovq  r10,xmm13
     3ef:	4d 33 d3             	xor    r10,r11
     3f2:	c4 41 f9 6e ea       	vmovq  xmm13,r10
     3f7:	62 c1 7d 08 7e c2    	vmovd  r10d,xmm16
     3fd:	41 ff c2             	inc    r10d
     400:	85 01                	test   DWORD PTR [rcx],eax
     402:	44 3b 54 24 10       	cmp    r10d,DWORD PTR [rsp+0x10]
     407:	0f 8d 49 09 00 00    	jge    d56 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xcd6>
     40d:	c4 61 f9 7e f9       	vmovq  rcx,xmm15
     412:	49 63 c2             	movsxd rax,r10d
     415:	48 03 44 24 08       	add    rax,QWORD PTR [rsp+0x8]
     41a:	48 6b f0 25          	imul   rsi,rax,0x25
     41e:	48 81 e6 ff 0f 00 00 	and    rsi,0xfff
     425:	44 8b f6             	mov    r14d,esi
     428:	41 83 c6 78          	add    r14d,0x78
     42c:	a8 7f                	test   al,0x7f
     42e:	0f 84 e6 0a 00 00    	je     f1a <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xe9a>
     434:	41 81 fe ac 0d 00 00 	cmp    r14d,0xdac
     43b:	0f 8f 52 02 00 00    	jg     693 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x613>
     441:	45 33 db             	xor    r11d,r11d
     444:	44 89 5c 24 7c       	mov    DWORD PTR [rsp+0x7c],r11d
     449:	48 8b e8             	mov    rbp,rax
     44c:	48 83 e5 3f          	and    rbp,0x3f
     450:	c4 e1 f9 7e d2       	vmovq  rdx,xmm2
     455:	48 23 54 24 30       	and    rdx,QWORD PTR [rsp+0x30]
     45a:	44 8b dd             	mov    r11d,ebp
     45d:	c4 41 79 6e f3       	vmovd  xmm14,r11d
     462:	48 3b 94 24 a8 00 00 	cmp    rdx,QWORD PTR [rsp+0xa8]
     469:	00 
     46a:	0f 83 e5 0b 00 00    	jae    1055 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xfd5>
     470:	4c 8b da             	mov    r11,rdx
     473:	4d 8b cb             	mov    r9,r11
     476:	4c 03 4c 24 18       	add    r9,QWORD PTR [rsp+0x18]
     47b:	49 8b d9             	mov    rbx,r9
     47e:	48 83 e3 07          	and    rbx,0x7
     482:	45 33 c0             	xor    r8d,r8d
     485:	49 3b d8             	cmp    rbx,r8
     488:	41 bd ff ff ff ff    	mov    r13d,0xffffffff
     48e:	7c 08                	jl     498 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x418>
     490:	41 0f 95 c5          	setne  r13b
     494:	45 0f b6 ed          	movzx  r13d,r13b
     498:	48 85 db             	test   rbx,rbx
     49b:	0f 85 fe 11 00 00    	jne    169f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x161f>
     4a1:	c4 41 79 7e c8       	vmovd  r8d,xmm9
     4a6:	45 85 c0             	test   r8d,r8d
     4a9:	0f 85 f4 01 00 00    	jne    6a3 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x623>
     4af:	49 8d 7b 08          	lea    rdi,[r11+0x8]
     4b3:	49 8b d1             	mov    rdx,r9
     4b6:	48 89 02             	mov    QWORD PTR [rdx],rax
     4b9:	48 3b bc 24 a8 00 00 	cmp    rdi,QWORD PTR [rsp+0xa8]
     4c0:	00 
     4c1:	0f 83 21 0c 00 00    	jae    10e8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1068>
     4c7:	48 85 db             	test   rbx,rbx
     4ca:	0f 85 68 12 00 00    	jne    1738 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x16b8>
     4d0:	c4 41 79 7e c8       	vmovd  r8d,xmm9
     4d5:	45 85 c0             	test   r8d,r8d
     4d8:	0f 85 6a 02 00 00    	jne    748 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x6c8>
     4de:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
     4e3:	4c 89 42 08          	mov    QWORD PTR [rdx+0x8],r8
     4e7:	49 8d 7b 10          	lea    rdi,[r11+0x10]
     4eb:	48 3b bc 24 98 00 00 	cmp    rdi,QWORD PTR [rsp+0x98]
     4f2:	00 
     4f3:	0f 83 7f 0c 00 00    	jae    1178 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x10f8>
     4f9:	62 e1 fd 08 6e ce    	vmovq  xmm17,rsi
     4ff:	c4 61 f9 6e f9       	vmovq  xmm15,rcx
     504:	49 8b c9             	mov    rcx,r9
     507:	48 83 e1 03          	and    rcx,0x3
     50b:	45 33 c0             	xor    r8d,r8d
     50e:	49 3b c8             	cmp    rcx,r8
     511:	41 b8 ff ff ff ff    	mov    r8d,0xffffffff
     517:	7c 08                	jl     521 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x4a1>
     519:	41 0f 95 c0          	setne  r8b
     51d:	45 0f b6 c0          	movzx  r8d,r8b
     521:	48 85 c9             	test   rcx,rcx
     524:	0f 85 9a 12 00 00    	jne    17c4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1744>
     52a:	c5 79 7e cf          	vmovd  edi,xmm9
     52e:	85 ff                	test   edi,edi
     530:	0f 85 ae 02 00 00    	jne    7e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x764>
     536:	c5 79 7e f7          	vmovd  edi,xmm14
     53a:	89 7a 10             	mov    DWORD PTR [rdx+0x10],edi
     53d:	49 8d 7b 14          	lea    rdi,[r11+0x14]
     541:	48 3b bc 24 98 00 00 	cmp    rdi,QWORD PTR [rsp+0x98]
     548:	00 
     549:	0f 83 d1 0c 00 00    	jae    1220 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x11a0>
     54f:	48 85 c9             	test   rcx,rcx
     552:	0f 85 00 13 00 00    	jne    1858 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x17d8>
     558:	c5 79 7e cf          	vmovd  edi,xmm9
     55c:	85 ff                	test   edi,edi
     55e:	0f 85 2c 03 00 00    	jne    890 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x810>
     564:	44 89 72 14          	mov    DWORD PTR [rdx+0x14],r14d
     568:	49 8d 7b 18          	lea    rdi,[r11+0x18]
     56c:	48 3b bc 24 98 00 00 	cmp    rdi,QWORD PTR [rsp+0x98]
     573:	00 
     574:	0f 83 4e 0d 00 00    	jae    12c8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1248>
     57a:	48 85 c9             	test   rcx,rcx
     57d:	0f 85 69 13 00 00    	jne    18ec <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x186c>
     583:	c5 79 7e cf          	vmovd  edi,xmm9
     587:	85 ff                	test   edi,edi
     589:	0f 85 ad 03 00 00    	jne    93c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x8bc>
     58f:	8b 7c 24 78          	mov    edi,DWORD PTR [rsp+0x78]
     593:	89 7a 18             	mov    DWORD PTR [rdx+0x18],edi
     596:	49 8d 7b 1c          	lea    rdi,[r11+0x1c]
     59a:	48 3b bc 24 98 00 00 	cmp    rdi,QWORD PTR [rsp+0x98]
     5a1:	00 
     5a2:	0f 83 c8 0d 00 00    	jae    1370 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x12f0>
     5a8:	48 85 c9             	test   rcx,rcx
     5ab:	0f 85 cf 13 00 00    	jne    1980 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1900>
     5b1:	c4 41 79 7e c8       	vmovd  r8d,xmm9
     5b6:	45 85 c0             	test   r8d,r8d
     5b9:	0f 85 29 04 00 00    	jne    9e8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x968>
     5bf:	44 8b 44 24 7c       	mov    r8d,DWORD PTR [rsp+0x7c]
     5c4:	44 89 42 1c          	mov    DWORD PTR [rdx+0x1c],r8d
     5c8:	49 8d 4b 20          	lea    rcx,[r11+0x20]
     5cc:	48 3b 8c 24 90 00 00 	cmp    rcx,QWORD PTR [rsp+0x90]
     5d3:	00 
     5d4:	0f 83 3e 0e 00 00    	jae    1418 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1398>
     5da:	44 8b 44 24 5c       	mov    r8d,DWORD PTR [rsp+0x5c]
     5df:	45 85 c0             	test   r8d,r8d
     5e2:	7f 17                	jg     5fb <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x57b>
     5e4:	8b 7c 24 78          	mov    edi,DWORD PTR [rsp+0x78]
     5e8:	45 33 c0             	xor    r8d,r8d
     5eb:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     5f1:	c4 61 f9 7e fe       	vmovq  rsi,xmm15
     5f6:	e9 f0 fc ff ff       	jmp    2eb <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x26b>
     5fb:	c4 41 79 7e d0       	vmovd  r8d,xmm10
     600:	45 8b 40 0c          	mov    r8d,DWORD PTR [r8+0xc]
     604:	45 85 c0             	test   r8d,r8d
     607:	0f 8c fb 0f 00 00    	jl     1608 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1588>
     60d:	c4 41 79 7e d0       	vmovd  r8d,xmm10
     612:	45 8b 40 18          	mov    r8d,DWORD PTR [r8+0x18]
     616:	45 85 c0             	test   r8d,r8d
     619:	0f 85 f5 05 00 00    	jne    c14 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xb94>
     61f:	c4 41 79 7e c8       	vmovd  r8d,xmm9
     624:	45 85 c0             	test   r8d,r8d
     627:	0f 85 8d 06 00 00    	jne    cba <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xc3a>
     62d:	c4 61 f9 7e fe       	vmovq  rsi,xmm15
     632:	4c 8b c6             	mov    r8,rsi
     635:	4d 8b 00             	mov    r8,QWORD PTR [r8]
     638:	4c 89 42 20          	mov    QWORD PTR [rdx+0x20],r8
     63c:	c4 41 79 7e e0       	vmovd  r8d,xmm12
     641:	41 83 f8 08          	cmp    r8d,0x8
     645:	0f 8e 49 10 00 00    	jle    1694 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1614>
     64b:	4c 8b c6             	mov    r8,rsi
     64e:	4d 8b 40 08          	mov    r8,QWORD PTR [r8+0x8]
     652:	4c 89 42 28          	mov    QWORD PTR [rdx+0x28],r8
     656:	4c 8b c6             	mov    r8,rsi
     659:	4d 8b 40 10          	mov    r8,QWORD PTR [r8+0x10]
     65d:	4c 89 42 30          	mov    QWORD PTR [rdx+0x30],r8
     661:	4c 8b c6             	mov    r8,rsi
     664:	4d 8b 40 18          	mov    r8,QWORD PTR [r8+0x18]
     668:	4c 89 42 38          	mov    QWORD PTR [rdx+0x38],r8
     66c:	4c 8b c6             	mov    r8,rsi
     66f:	4d 8b 40 20          	mov    r8,QWORD PTR [r8+0x20]
     673:	4c 89 42 40          	mov    QWORD PTR [rdx+0x40],r8
     677:	41 b8 28 00 00 00    	mov    r8d,0x28
     67d:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     682:	0f 8c 3c fc ff ff    	jl     2c4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x244>
     688:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     68e:	e9 51 fc ff ff       	jmp    2e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x264>
     693:	41 bb 02 00 00 00    	mov    r11d,0x2
     699:	44 89 5c 24 7c       	mov    DWORD PTR [rsp+0x7c],r11d
     69e:	e9 a6 fd ff ff       	jmp    449 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x3c9>
     6a3:	c4 41 f9 7e c0       	vmovq  r8,xmm8
     6a8:	c4 e1 f9 7e e7       	vmovq  rdi,xmm4
     6ad:	4c 3b c7             	cmp    r8,rdi
     6b0:	0f 84 f9 fd ff ff    	je     4af <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x42f>
     6b6:	be 45 ff ff ff       	mov    esi,0xffffff45
     6bb:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     6c0:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
     6c5:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
     6c9:	44 8b 44 24 10       	mov    r8d,DWORD PTR [rsp+0x10]
     6ce:	44 89 44 24 08       	mov    DWORD PTR [rsp+0x8],r8d
     6d3:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
     6d8:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     6dd:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
     6e3:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
     6e8:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
     6ed:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     6f3:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     6f9:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     6ff:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     705:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
     70a:	48 89 54 24 50       	mov    QWORD PTR [rsp+0x50],rdx
     70f:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
     715:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
     71a:	c5 fa 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm6
     720:	4c 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],r9
     725:	48 89 44 24 70       	mov    QWORD PTR [rsp+0x70],rax
     72a:	c5 7a 11 4c 24 78    	vmovss DWORD PTR [rsp+0x78],xmm9
     730:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
     737:	00 
     738:	66 66 90             	data16 xchg ax,ax
     73b:	e8 20 4a 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     740:	0f 1f 84 00 b8 07 00 	nop    DWORD PTR [rax+rax*1+0x10007b8]
     747:	01 
     748:	c4 41 f9 7e c0       	vmovq  r8,xmm8
     74d:	c4 e1 f9 7e e7       	vmovq  rdi,xmm4
     752:	4c 3b c7             	cmp    r8,rdi
     755:	0f 84 83 fd ff ff    	je     4de <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x45e>
     75b:	49 83 c1 08          	add    r9,0x8
     75f:	be 45 ff ff ff       	mov    esi,0xffffff45
     764:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     769:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
     76e:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
     772:	8b 4c 24 10          	mov    ecx,DWORD PTR [rsp+0x10]
     776:	89 4c 24 08          	mov    DWORD PTR [rsp+0x8],ecx
     77a:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
     780:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
     785:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
     78a:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     790:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     796:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     79c:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     7a2:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
     7a7:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     7ac:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
     7b1:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
     7b7:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
     7bc:	c5 fa 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm6
     7c2:	4c 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],r9
     7c7:	c5 7a 11 4c 24 78    	vmovss DWORD PTR [rsp+0x78],xmm9
     7cd:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
     7d4:	00 
     7d5:	66 90                	xchg   ax,ax
     7d7:	e8 84 49 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     7dc:	0f 1f 84 00 54 08 00 	nop    DWORD PTR [rax+rax*1+0x2000854]
     7e3:	02 
     7e4:	c4 61 f9 7e c7       	vmovq  rdi,xmm8
     7e9:	c4 e1 f9 7e e6       	vmovq  rsi,xmm4
     7ee:	48 3b fe             	cmp    rdi,rsi
     7f1:	0f 84 3f fd ff ff    	je     536 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x4b6>
     7f7:	49 83 c1 10          	add    r9,0x10
     7fb:	be 45 ff ff ff       	mov    esi,0xffffff45
     800:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     805:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
     80a:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
     80e:	8b 4c 24 10          	mov    ecx,DWORD PTR [rsp+0x10]
     812:	89 4c 24 08          	mov    DWORD PTR [rsp+0x8],ecx
     816:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
     81b:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
     820:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
     826:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
     82b:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
     830:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     836:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     83c:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     842:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     848:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
     84d:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     852:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
     857:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
     85c:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
     861:	44 89 5c 24 60       	mov    DWORD PTR [rsp+0x60],r11d
     866:	c5 fa 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm6
     86c:	4c 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],r9
     871:	c5 7a 11 74 24 70    	vmovss DWORD PTR [rsp+0x70],xmm14
     877:	c5 7a 11 4c 24 74    	vmovss DWORD PTR [rsp+0x74],xmm9
     87d:	c5 fb 11 64 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm4
     883:	e8 d8 48 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     888:	0f 1f 84 00 00 09 00 	nop    DWORD PTR [rax+rax*1+0x3000900]
     88f:	03 
     890:	c4 61 f9 7e c7       	vmovq  rdi,xmm8
     895:	c4 e1 f9 7e e6       	vmovq  rsi,xmm4
     89a:	48 3b fe             	cmp    rdi,rsi
     89d:	0f 84 c1 fc ff ff    	je     564 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x4e4>
     8a3:	49 83 c1 14          	add    r9,0x14
     8a7:	be 45 ff ff ff       	mov    esi,0xffffff45
     8ac:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     8b1:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
     8b6:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
     8ba:	8b 4c 24 10          	mov    ecx,DWORD PTR [rsp+0x10]
     8be:	89 4c 24 08          	mov    DWORD PTR [rsp+0x8],ecx
     8c2:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
     8c7:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
     8cc:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
     8d2:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
     8d7:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
     8dc:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     8e2:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     8e8:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     8ee:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     8f4:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
     8f9:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     8fe:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
     903:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
     909:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
     90e:	44 89 54 24 60       	mov    DWORD PTR [rsp+0x60],r10d
     913:	c5 fa 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm6
     919:	4c 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],r9
     91e:	44 89 74 24 70       	mov    DWORD PTR [rsp+0x70],r14d
     923:	c5 7a 11 4c 24 74    	vmovss DWORD PTR [rsp+0x74],xmm9
     929:	c5 fb 11 64 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm4
     92f:	e8 2c 48 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     934:	0f 1f 84 00 ac 09 00 	nop    DWORD PTR [rax+rax*1+0x40009ac]
     93b:	04 
     93c:	c4 61 f9 7e c7       	vmovq  rdi,xmm8
     941:	c4 e1 f9 7e e6       	vmovq  rsi,xmm4
     946:	48 3b fe             	cmp    rdi,rsi
     949:	0f 84 40 fc ff ff    	je     58f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x50f>
     94f:	49 83 c1 18          	add    r9,0x18
     953:	be 45 ff ff ff       	mov    esi,0xffffff45
     958:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     95d:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
     962:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
     966:	44 8b 44 24 10       	mov    r8d,DWORD PTR [rsp+0x10]
     96b:	44 89 44 24 08       	mov    DWORD PTR [rsp+0x8],r8d
     970:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
     975:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
     97a:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
     980:	8b 4c 24 78          	mov    ecx,DWORD PTR [rsp+0x78]
     984:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     98a:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     990:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     996:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     99c:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
     9a1:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     9a6:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
     9ab:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
     9b1:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
     9b6:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
     9bb:	44 89 54 24 60       	mov    DWORD PTR [rsp+0x60],r10d
     9c0:	c5 fa 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm6
     9c6:	4c 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],r9
     9cb:	89 4c 24 70          	mov    DWORD PTR [rsp+0x70],ecx
     9cf:	c5 7a 11 4c 24 74    	vmovss DWORD PTR [rsp+0x74],xmm9
     9d5:	c5 fb 11 64 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm4
     9db:	e8 80 47 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     9e0:	0f 1f 84 00 58 0a 00 	nop    DWORD PTR [rax+rax*1+0x5000a58]
     9e7:	05 
     9e8:	c4 41 f9 7e c0       	vmovq  r8,xmm8
     9ed:	c4 e1 f9 7e e1       	vmovq  rcx,xmm4
     9f2:	4c 3b c1             	cmp    r8,rcx
     9f5:	0f 84 c4 fb ff ff    	je     5bf <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x53f>
     9fb:	49 83 c1 1c          	add    r9,0x1c
     9ff:	be 45 ff ff ff       	mov    esi,0xffffff45
     a04:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     a09:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
     a0e:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
     a12:	44 8b 44 24 10       	mov    r8d,DWORD PTR [rsp+0x10]
     a17:	44 89 44 24 08       	mov    DWORD PTR [rsp+0x8],r8d
     a1c:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
     a21:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
     a26:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
     a2c:	8b 4c 24 78          	mov    ecx,DWORD PTR [rsp+0x78]
     a30:	89 4c 24 0c          	mov    DWORD PTR [rsp+0xc],ecx
     a34:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     a3a:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     a40:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     a46:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     a4c:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
     a51:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     a56:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
     a5b:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
     a61:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
     a66:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
     a6b:	c5 fa 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm6
     a71:	4c 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],r9
     a76:	44 89 5c 24 70       	mov    DWORD PTR [rsp+0x70],r11d
     a7b:	c5 7a 11 4c 24 74    	vmovss DWORD PTR [rsp+0x74],xmm9
     a81:	c5 fb 11 64 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm4
     a87:	e8 d4 46 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     a8c:	0f 1f 84 00 04 0b 00 	nop    DWORD PTR [rax+rax*1+0x6000b04]
     a93:	06 
     a94:	c4 61 f9 7e c3       	vmovq  rbx,xmm8
     a99:	c4 e1 f9 7e e7       	vmovq  rdi,xmm4
     a9e:	48 3b df             	cmp    rbx,rdi
     aa1:	0f 84 bb f8 ff ff    	je     362 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x2e2>
     aa7:	49 83 c1 20          	add    r9,0x20
     aab:	be 45 ff ff ff       	mov    esi,0xffffff45
     ab0:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     ab5:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
     aba:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
     abe:	8b 5c 24 10          	mov    ebx,DWORD PTR [rsp+0x10]
     ac2:	89 5c 24 08          	mov    DWORD PTR [rsp+0x8],ebx
     ac6:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
     acb:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     ad0:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     ad6:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
     adb:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
     ae0:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     ae6:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     aec:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     af2:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     af8:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
     aff:	09 
     b00:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     b05:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
     b0b:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
     b10:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
     b15:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
     b1a:	48 89 4c 24 60       	mov    QWORD PTR [rsp+0x60],rcx
     b1f:	4c 89 54 24 70       	mov    QWORD PTR [rsp+0x70],r10
     b24:	c5 fa 11 74 24 5c    	vmovss DWORD PTR [rsp+0x5c],xmm6
     b2a:	4c 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],r9
     b2f:	4c 89 84 24 80 00 00 	mov    QWORD PTR [rsp+0x80],r8
     b36:	00 
     b37:	c5 7a 11 8c 24 88 00 	vmovss DWORD PTR [rsp+0x88],xmm9
     b3e:	00 00 
     b40:	48 89 bc 24 90 00 00 	mov    QWORD PTR [rsp+0x90],rdi
     b47:	00 
     b48:	66 66 90             	data16 xchg ax,ax
     b4b:	e8 10 46 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     b50:	0f 1f 84 00 c8 0b 00 	nop    DWORD PTR [rax+rax*1+0x7000bc8]
     b57:	07 
     b58:	c4 41 f9 7e c3       	vmovq  r11,xmm8
     b5d:	c4 e1 f9 7e e1       	vmovq  rcx,xmm4
     b62:	4c 3b d9             	cmp    r11,rcx
     b65:	0f 84 2b f8 ff ff    	je     396 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x316>
     b6b:	49 83 c1 18          	add    r9,0x18
     b6f:	be 45 ff ff ff       	mov    esi,0xffffff45
     b74:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     b79:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
     b7e:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
     b82:	8b 4c 24 10          	mov    ecx,DWORD PTR [rsp+0x10]
     b86:	89 4c 24 08          	mov    DWORD PTR [rsp+0x8],ecx
     b8a:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
     b8f:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     b94:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     b9a:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
     b9f:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
     ba4:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
     baa:	c5 fb 11 6c 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm5
     bb0:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
     bb6:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
     bbc:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
     bc3:	09 
     bc4:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     bc9:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
     bcf:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
     bd4:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
     bd9:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
     bde:	4c 89 44 24 60       	mov    QWORD PTR [rsp+0x60],r8
     be3:	c5 fa 11 74 24 5c    	vmovss DWORD PTR [rsp+0x5c],xmm6
     be9:	4c 89 4c 24 70       	mov    QWORD PTR [rsp+0x70],r9
     bee:	4c 89 54 24 78       	mov    QWORD PTR [rsp+0x78],r10
     bf3:	c5 7a 11 8c 24 80 00 	vmovss DWORD PTR [rsp+0x80],xmm9
     bfa:	00 00 
     bfc:	c5 fb 11 a4 24 88 00 	vmovsd QWORD PTR [rsp+0x88],xmm4
     c03:	00 00 
     c05:	66 90                	xchg   ax,ax
     c07:	e8 54 45 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     c0c:	0f 1f 84 00 84 0c 00 	nop    DWORD PTR [rax+rax*1+0x8000c84]
     c13:	08 
     c14:	c4 e1 f9 7e e7       	vmovq  rdi,xmm4
     c19:	4c 3b c7             	cmp    r8,rdi
     c1c:	0f 85 e6 09 00 00    	jne    1608 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1588>
     c22:	c4 41 79 7e c8       	vmovd  r8d,xmm9
     c27:	45 85 c0             	test   r8d,r8d
     c2a:	0f 85 55 02 00 00    	jne    e85 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xe05>
     c30:	c4 61 f9 7e fe       	vmovq  rsi,xmm15
     c35:	4c 8b c6             	mov    r8,rsi
     c38:	4d 8b 00             	mov    r8,QWORD PTR [r8]
     c3b:	4c 89 42 20          	mov    QWORD PTR [rdx+0x20],r8
     c3f:	c4 41 79 7e e0       	vmovd  r8d,xmm12
     c44:	41 83 f8 08          	cmp    r8d,0x8
     c48:	0f 8e 45 10 00 00    	jle    1c93 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1c13>
     c4e:	4c 8b c6             	mov    r8,rsi
     c51:	4d 8b 40 08          	mov    r8,QWORD PTR [r8+0x8]
     c55:	4c 89 42 28          	mov    QWORD PTR [rdx+0x28],r8
     c59:	4c 8b c6             	mov    r8,rsi
     c5c:	4d 8b 40 10          	mov    r8,QWORD PTR [r8+0x10]
     c60:	4c 89 42 30          	mov    QWORD PTR [rdx+0x30],r8
     c64:	4c 8b c6             	mov    r8,rsi
     c67:	4d 8b 40 18          	mov    r8,QWORD PTR [r8+0x18]
     c6b:	4c 89 42 38          	mov    QWORD PTR [rdx+0x38],r8
     c6f:	4c 8b c6             	mov    r8,rsi
     c72:	4d 8b 40 20          	mov    r8,QWORD PTR [r8+0x20]
     c76:	4c 89 42 40          	mov    QWORD PTR [rdx+0x40],r8
     c7a:	41 b8 28 00 00 00    	mov    r8d,0x28
     c80:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     c85:	7d 28                	jge    caf <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xc2f>
     c87:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     c8d:	66 66 90             	data16 xchg ax,ax
     c90:	49 63 f8             	movsxd rdi,r8d
     c93:	4c 8b d6             	mov    r10,rsi
     c96:	4d 8b 14 3a          	mov    r10,QWORD PTR [r10+rdi*1]
     c9a:	4c 89 54 3a 20       	mov    QWORD PTR [rdx+rdi*1+0x20],r10
     c9f:	41 83 c0 08          	add    r8d,0x8
     ca3:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     ca8:	7c e6                	jl     c90 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xc10>
     caa:	e9 35 f6 ff ff       	jmp    2e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x264>
     caf:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     cb5:	e9 2a f6 ff ff       	jmp    2e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x264>
     cba:	c4 41 f9 7e c0       	vmovq  r8,xmm8
     cbf:	c4 e1 f9 7e e7       	vmovq  rdi,xmm4
     cc4:	4c 3b c7             	cmp    r8,rdi
     cc7:	0f 85 3b 09 00 00    	jne    1608 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1588>
     ccd:	c4 61 f9 7e fe       	vmovq  rsi,xmm15
     cd2:	4c 8b c6             	mov    r8,rsi
     cd5:	4d 8b 00             	mov    r8,QWORD PTR [r8]
     cd8:	4c 89 42 20          	mov    QWORD PTR [rdx+0x20],r8
     cdc:	c4 41 79 7e e0       	vmovd  r8d,xmm12
     ce1:	41 83 f8 08          	cmp    r8d,0x8
     ce5:	0f 8e 9d 0f 00 00    	jle    1c88 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1c08>
     ceb:	4c 8b c6             	mov    r8,rsi
     cee:	4d 8b 40 08          	mov    r8,QWORD PTR [r8+0x8]
     cf2:	4c 89 42 28          	mov    QWORD PTR [rdx+0x28],r8
     cf6:	4c 8b c6             	mov    r8,rsi
     cf9:	4d 8b 40 10          	mov    r8,QWORD PTR [r8+0x10]
     cfd:	4c 89 42 30          	mov    QWORD PTR [rdx+0x30],r8
     d01:	4c 8b c6             	mov    r8,rsi
     d04:	4d 8b 40 18          	mov    r8,QWORD PTR [r8+0x18]
     d08:	4c 89 42 38          	mov    QWORD PTR [rdx+0x38],r8
     d0c:	4c 8b c6             	mov    r8,rsi
     d0f:	4d 8b 40 20          	mov    r8,QWORD PTR [r8+0x20]
     d13:	4c 89 42 40          	mov    QWORD PTR [rdx+0x40],r8
     d17:	41 b8 28 00 00 00    	mov    r8d,0x28
     d1d:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     d22:	7d 27                	jge    d4b <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xccb>
     d24:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     d2a:	66 90                	xchg   ax,ax
     d2c:	49 63 f8             	movsxd rdi,r8d
     d2f:	4c 8b d6             	mov    r10,rsi
     d32:	4d 8b 14 3a          	mov    r10,QWORD PTR [r10+rdi*1]
     d36:	4c 89 54 3a 20       	mov    QWORD PTR [rdx+rdi*1+0x20],r10
     d3b:	41 83 c0 08          	add    r8d,0x8
     d3f:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     d44:	7c e6                	jl     d2c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xcac>
     d46:	e9 99 f5 ff ff       	jmp    2e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x264>
     d4b:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     d51:	e9 8e f5 ff ff       	jmp    2e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x264>
     d56:	c4 c1 f9 7e c3       	vmovq  r11,xmm0
     d5b:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
     d60:	c4 e1 f9 7e e5       	vmovq  rbp,xmm4
     d65:	c4 41 f9 7e ea       	vmovq  r10,xmm13
     d6a:	4d 89 43 20          	mov    QWORD PTR [r11+0x20],r8
     d6e:	45 8b 4b 34          	mov    r9d,DWORD PTR [r11+0x34]
     d72:	41 8b 59 08          	mov    ebx,DWORD PTR [r9+0x8]
     d76:	81 fb 30 e8 00 01    	cmp    ebx,0x100e830
     d7c:	0f 85 46 12 00 00    	jne    1fc8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1f48>
     d82:	41 0f b6 49 0c       	movzx  ecx,BYTE PTR [r9+0xc]
     d87:	85 c9                	test   ecx,ecx
     d89:	0f 85 89 11 00 00    	jne    1f18 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1e98>
     d8f:	48 c7 c1 f9 ff ff ff 	mov    rcx,0xfffffffffffffff9
     d96:	48 c7 c3 f9 ff ff ff 	mov    rbx,0xfffffffffffffff9
     d9d:	49 03 59 10          	add    rbx,QWORD PTR [r9+0x10]
     da1:	48 85 db             	test   rbx,rbx
     da4:	0f 8c f4 0e 00 00    	jl     1c9e <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1c1e>
     daa:	48 81 fb 80 00 00 00 	cmp    rbx,0x80
     db1:	0f 86 15 0f 00 00    	jbe    1ccc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1c4c>
     db7:	49 8b 71 20          	mov    rsi,QWORD PTR [r9+0x20]
     dbb:	48 8b de             	mov    rbx,rsi
     dbe:	48 83 e3 07          	and    rbx,0x7
     dc2:	0f 85 e2 10 00 00    	jne    1eaa <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1e2a>
     dc8:	41 8b 59 18          	mov    ebx,DWORD PTR [r9+0x18]
     dcc:	48 8d 96 80 00 00 00 	lea    rdx,[rsi+0x80]
     dd3:	8b 7b 18             	mov    edi,DWORD PTR [rbx+0x18]
     dd6:	85 ff                	test   edi,edi
     dd8:	0f 85 4c 01 00 00    	jne    f2a <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xeaa>
     dde:	44 8b 4b 0c          	mov    r9d,DWORD PTR [rbx+0xc]
     de2:	45 85 c9             	test   r9d,r9d
     de5:	0f 8c 5d 11 00 00    	jl     1f48 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1ec8>
     deb:	4c 8b ce             	mov    r9,rsi
     dee:	4d 89 81 80 00 00 00 	mov    QWORD PTR [r9+0x80],r8
     df5:	45 8b 5b 34          	mov    r11d,DWORD PTR [r11+0x34]
     df9:	41 8b 5b 08          	mov    ebx,DWORD PTR [r11+0x8]
     dfd:	81 fb 30 e8 00 01    	cmp    ebx,0x100e830
     e03:	0f 85 e3 11 00 00    	jne    1fec <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1f6c>
     e09:	45 0f b6 4b 0c       	movzx  r9d,BYTE PTR [r11+0xc]
     e0e:	45 85 c9             	test   r9d,r9d
     e11:	0f 85 61 11 00 00    	jne    1f78 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1ef8>
     e17:	49 03 4b 10          	add    rcx,QWORD PTR [r11+0x10]
     e1b:	48 85 c9             	test   rcx,rcx
     e1e:	0f 8c d8 0e 00 00    	jl     1cfc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1c7c>
     e24:	48 81 f9 00 01 00 00 	cmp    rcx,0x100
     e2b:	0f 86 f3 0e 00 00    	jbe    1d24 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1ca4>
     e31:	49 8b 7b 20          	mov    rdi,QWORD PTR [r11+0x20]
     e35:	4c 8b cf             	mov    r9,rdi
     e38:	49 83 e1 07          	and    r9,0x7
     e3c:	0f 85 a2 10 00 00    	jne    1ee4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1e64>
     e42:	45 8b 5b 18          	mov    r11d,DWORD PTR [r11+0x18]
     e46:	4c 8d 8f 00 01 00 00 	lea    r9,[rdi+0x100]
     e4d:	41 8b 5b 18          	mov    ebx,DWORD PTR [r11+0x18]
     e51:	85 db                	test   ebx,ebx
     e53:	0f 85 0b 01 00 00    	jne    f64 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xee4>
     e59:	41 8b 4b 0c          	mov    ecx,DWORD PTR [r11+0xc]
     e5d:	85 c9                	test   ecx,ecx
     e5f:	0f 8c 3b 11 00 00    	jl     1fa0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1f20>
     e65:	4c 8b df             	mov    r11,rdi
     e68:	4d 89 83 00 01 00 00 	mov    QWORD PTR [r11+0x100],r8
     e6f:	49 8b c2             	mov    rax,r10
     e72:	48 81 c4 d0 00 00 00 	add    rsp,0xd0
     e79:	5d                   	pop    rbp
     e7a:	49 3b 67 28          	cmp    rsp,QWORD PTR [r15+0x28]
     e7e:	0f 87 22 12 00 00    	ja     20a6 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x2026>
     e84:	c3                   	ret
     e85:	c4 41 f9 7e c0       	vmovq  r8,xmm8
     e8a:	4c 3b c7             	cmp    r8,rdi
     e8d:	0f 85 75 07 00 00    	jne    1608 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1588>
     e93:	c4 61 f9 7e fe       	vmovq  rsi,xmm15
     e98:	4c 8b c6             	mov    r8,rsi
     e9b:	4d 8b 00             	mov    r8,QWORD PTR [r8]
     e9e:	4c 89 42 20          	mov    QWORD PTR [rdx+0x20],r8
     ea2:	c4 41 79 7e e0       	vmovd  r8d,xmm12
     ea7:	41 83 f8 08          	cmp    r8d,0x8
     eab:	0f 8e ee 0f 00 00    	jle    1e9f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1e1f>
     eb1:	4c 8b c6             	mov    r8,rsi
     eb4:	4d 8b 40 08          	mov    r8,QWORD PTR [r8+0x8]
     eb8:	4c 89 42 28          	mov    QWORD PTR [rdx+0x28],r8
     ebc:	4c 8b c6             	mov    r8,rsi
     ebf:	4d 8b 40 10          	mov    r8,QWORD PTR [r8+0x10]
     ec3:	4c 89 42 30          	mov    QWORD PTR [rdx+0x30],r8
     ec7:	4c 8b c6             	mov    r8,rsi
     eca:	4d 8b 40 18          	mov    r8,QWORD PTR [r8+0x18]
     ece:	4c 89 42 38          	mov    QWORD PTR [rdx+0x38],r8
     ed2:	4c 8b c6             	mov    r8,rsi
     ed5:	4d 8b 40 20          	mov    r8,QWORD PTR [r8+0x20]
     ed9:	4c 89 42 40          	mov    QWORD PTR [rdx+0x40],r8
     edd:	41 b8 28 00 00 00    	mov    r8d,0x28
     ee3:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     ee8:	7d 25                	jge    f0f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xe8f>
     eea:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     ef0:	49 63 f8             	movsxd rdi,r8d
     ef3:	4c 8b d6             	mov    r10,rsi
     ef6:	4d 8b 14 3a          	mov    r10,QWORD PTR [r10+rdi*1]
     efa:	4c 89 54 3a 20       	mov    QWORD PTR [rdx+rdi*1+0x20],r10
     eff:	41 83 c0 08          	add    r8d,0x8
     f03:	44 3b 44 24 5c       	cmp    r8d,DWORD PTR [rsp+0x5c]
     f08:	7c e6                	jl     ef0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xe70>
     f0a:	e9 d5 f3 ff ff       	jmp    2e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x264>
     f0f:	62 c1 7d 08 6e c2    	vmovd  xmm16,r10d
     f15:	e9 ca f3 ff ff       	jmp    2e4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x264>
     f1a:	41 bb 01 00 00 00    	mov    r11d,0x1
     f20:	44 89 5c 24 7c       	mov    DWORD PTR [rsp+0x7c],r11d
     f25:	e9 1f f5 ff ff       	jmp    449 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x3c9>
     f2a:	4c 8b cf             	mov    r9,rdi
     f2d:	4c 3b cd             	cmp    r9,rbp
     f30:	0f 84 a8 fe ff ff    	je     dde <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xd5e>
     f36:	be 45 ff ff ff       	mov    esi,0xffffff45
     f3b:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
     f3f:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     f44:	89 5c 24 18          	mov    DWORD PTR [rsp+0x18],ebx
     f48:	48 89 54 24 20       	mov    QWORD PTR [rsp+0x20],rdx
     f4d:	4c 89 44 24 28       	mov    QWORD PTR [rsp+0x28],r8
     f52:	89 7c 24 1c          	mov    DWORD PTR [rsp+0x1c],edi
     f56:	90                   	nop
     f57:	e8 04 42 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     f5c:	0f 1f 84 00 d4 0f 00 	nop    DWORD PTR [rax+rax*1+0x9000fd4]
     f63:	09 
     f64:	48 8b cb             	mov    rcx,rbx
     f67:	48 3b cd             	cmp    rcx,rbp
     f6a:	0f 84 e9 fe ff ff    	je     e59 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xdd9>
     f70:	be 45 ff ff ff       	mov    esi,0xffffff45
     f75:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
     f79:	44 89 5c 24 08       	mov    DWORD PTR [rsp+0x8],r11d
     f7e:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
     f83:	4c 89 44 24 18       	mov    QWORD PTR [rsp+0x18],r8
     f88:	89 5c 24 0c          	mov    DWORD PTR [rsp+0xc],ebx
     f8c:	66 66 90             	data16 xchg ax,ax
     f8f:	e8 cc 41 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
     f94:	0f 1f 84 00 0c 10 00 	nop    DWORD PTR [rax+rax*1+0xa00100c]
     f9b:	0a 
     f9c:	45 33 d2             	xor    r10d,r10d
     f9f:	e9 c6 fd ff ff       	jmp    d6a <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xcea>
     fa4:	48 89 74 24 30       	mov    QWORD PTR [rsp+0x30],rsi
     fa9:	89 4c 24 28          	mov    DWORD PTR [rsp+0x28],ecx
     fad:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     fb2:	4c 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],r11
     fb7:	49 8b f3             	mov    rsi,r11
     fba:	90                   	nop
     fbb:	e8 08 11 00 00       	call   20c8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x2048>
     fc0:	0f 1f 84 00 38 10 00 	nop    DWORD PTR [rax+rax*1+0xb001038]
     fc7:	0b 
     fc8:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
     fcd:	4c 2b d0             	sub    r10,rax
     fd0:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
     fd5:	4d 3b 53 10          	cmp    r10,QWORD PTR [r11+0x10]
     fd9:	7e 04                	jle    fdf <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xf5f>
     fdb:	33 d2                	xor    edx,edx
     fdd:	eb 25                	jmp    1004 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xf84>
     fdf:	49 89 43 28          	mov    QWORD PTR [r11+0x28],rax
     fe3:	4d 8b 43 20          	mov    r8,QWORD PTR [r11+0x20]
     fe7:	8b 4c 24 28          	mov    ecx,DWORD PTR [rsp+0x28]
     feb:	48 8b 74 24 30       	mov    rsi,QWORD PTR [rsp+0x30]
     ff0:	e9 07 f1 ff ff       	jmp    fc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x7c>
     ff5:	66 66 66 0f 1f 84 00 	data16 data16 nop WORD PTR [rax+rax*1+0x0]
     ffc:	00 00 00 00 
    1000:	8b 54 24 2c          	mov    edx,DWORD PTR [rsp+0x2c]
    1004:	45 8b 53 3c          	mov    r10d,DWORD PTR [r11+0x3c]
    1008:	4c 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],r11
    100d:	49 8b f2             	mov    rsi,r10
    1010:	90                   	nop
    1011:	48 b8 60 f4 12 64 2a 	movabs rax,0x7c2a6412f460
    1018:	7c 00 00 
    101b:	e8 40 00 83 ff       	call   ffffffffff831060 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff830fe0>
    1020:	0f 1f 84 00 98 10 00 	nop    DWORD PTR [rax+rax*1+0xc001098]
    1027:	0c 
    1028:	89 44 24 2c          	mov    DWORD PTR [rsp+0x2c],eax
    102c:	48 8b 74 24 18       	mov    rsi,QWORD PTR [rsp+0x18]
    1031:	66 90                	xchg   ax,ax
    1033:	e8 28 fb 82 ff       	call   ffffffffff830b60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff830ae0>
    1038:	0f 1f 84 00 b0 10 00 	nop    DWORD PTR [rax+rax*1+0xd0010b0]
    103f:	0d 
    1040:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
    1045:	4c 2b d0             	sub    r10,rax
    1048:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
    104d:	4d 3b 53 10          	cmp    r10,QWORD PTR [r11+0x10]
    1051:	7f ad                	jg     1000 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xf80>
    1053:	eb 8a                	jmp    fdf <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xf5f>
    1055:	be e4 ff ff ff       	mov    esi,0xffffffe4
    105a:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    105f:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
    1064:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
    1068:	44 8b 44 24 10       	mov    r8d,DWORD PTR [rsp+0x10]
    106d:	44 89 44 24 08       	mov    DWORD PTR [rsp+0x8],r8d
    1072:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
    1077:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    107c:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1082:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
    1087:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    108c:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1092:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1098:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    109e:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    10a3:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    10a9:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    10ae:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
    10b3:	44 89 54 24 60       	mov    DWORD PTR [rsp+0x60],r10d
    10b8:	48 89 54 24 68       	mov    QWORD PTR [rsp+0x68],rdx
    10bd:	48 89 44 24 70       	mov    QWORD PTR [rsp+0x70],rax
    10c2:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    10c8:	c5 fb 11 ac 24 80 00 	vmovsd QWORD PTR [rsp+0x80],xmm5
    10cf:	00 00 
    10d1:	48 89 94 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdx
    10d8:	00 
    10d9:	66 90                	xchg   ax,ax
    10db:	e8 80 40 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    10e0:	0f 1f 84 00 58 11 00 	nop    DWORD PTR [rax+rax*1+0xe001158]
    10e7:	0e 
    10e8:	be e4 ff ff ff       	mov    esi,0xffffffe4
    10ed:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    10f2:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
    10f7:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    10fb:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    1100:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    1105:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    110b:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
    1110:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    1115:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    111b:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1121:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1127:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    112c:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1131:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    1136:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    113c:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    1141:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
    1146:	44 89 54 24 60       	mov    DWORD PTR [rsp+0x60],r10d
    114b:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    1151:	c5 fb 11 ac 24 80 00 	vmovsd QWORD PTR [rsp+0x80],xmm5
    1158:	00 00 
    115a:	48 89 bc 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdi
    1161:	00 
    1162:	48 89 bc 24 90 00 00 	mov    QWORD PTR [rsp+0x90],rdi
    1169:	00 
    116a:	90                   	nop
    116b:	e8 f0 3f 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1170:	0f 1f 84 00 e8 11 00 	nop    DWORD PTR [rax+rax*1+0xf0011e8]
    1177:	0f 
    1178:	be e4 ff ff ff       	mov    esi,0xffffffe4
    117d:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1182:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
    1187:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    118b:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    1190:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    1195:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
    119a:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    119f:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    11a5:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
    11aa:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    11af:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    11b5:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    11bb:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    11c1:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    11c6:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    11cb:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    11d0:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    11d5:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    11da:	44 89 5c 24 60       	mov    DWORD PTR [rsp+0x60],r11d
    11df:	c5 7a 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm14
    11e5:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    11eb:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    11f1:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    11f8:	00 
    11f9:	48 89 bc 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdi
    1200:	00 
    1201:	4c 8b 94 24 98 00 00 	mov    r10,QWORD PTR [rsp+0x98]
    1208:	00 
    1209:	4c 89 94 24 90 00 00 	mov    QWORD PTR [rsp+0x90],r10
    1210:	00 
    1211:	66 90                	xchg   ax,ax
    1213:	e8 48 3f 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1218:	0f 1f 84 00 90 12 00 	nop    DWORD PTR [rax+rax*1+0x10001290]
    121f:	10 
    1220:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1225:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    122a:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
    122f:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    1233:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    1238:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    123d:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
    1242:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1247:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    124d:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
    1252:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    1257:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    125d:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1263:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1269:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    126e:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1273:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    1278:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    127e:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    1283:	44 89 5c 24 60       	mov    DWORD PTR [rsp+0x60],r11d
    1288:	44 89 74 24 64       	mov    DWORD PTR [rsp+0x64],r14d
    128d:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    1293:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    1299:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    12a0:	00 
    12a1:	48 89 bc 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdi
    12a8:	00 
    12a9:	4c 8b 94 24 98 00 00 	mov    r10,QWORD PTR [rsp+0x98]
    12b0:	00 
    12b1:	4c 89 94 24 90 00 00 	mov    QWORD PTR [rsp+0x90],r10
    12b8:	00 
    12b9:	66 90                	xchg   ax,ax
    12bb:	e8 a0 3e 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    12c0:	0f 1f 84 00 38 13 00 	nop    DWORD PTR [rax+rax*1+0x11001338]
    12c7:	11 
    12c8:	be e4 ff ff ff       	mov    esi,0xffffffe4
    12cd:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    12d2:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
    12d7:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    12db:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    12e0:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    12e5:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
    12ea:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    12ef:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    12f5:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
    12fa:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    12ff:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1305:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    130b:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1311:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    1316:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    131b:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    1320:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    1326:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    132b:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
    1330:	44 89 54 24 60       	mov    DWORD PTR [rsp+0x60],r10d
    1335:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    133b:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    1341:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    1348:	00 
    1349:	48 89 bc 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdi
    1350:	00 
    1351:	4c 8b 94 24 98 00 00 	mov    r10,QWORD PTR [rsp+0x98]
    1358:	00 
    1359:	4c 89 94 24 90 00 00 	mov    QWORD PTR [rsp+0x90],r10
    1360:	00 
    1361:	66 90                	xchg   ax,ax
    1363:	e8 f8 3d 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1368:	0f 1f 84 00 e0 13 00 	nop    DWORD PTR [rax+rax*1+0x120013e0]
    136f:	12 
    1370:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1375:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    137a:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
    137f:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    1383:	44 8b 44 24 10       	mov    r8d,DWORD PTR [rsp+0x10]
    1388:	44 89 44 24 08       	mov    DWORD PTR [rsp+0x8],r8d
    138d:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
    1392:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1397:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    139d:	44 8b 4c 24 78       	mov    r9d,DWORD PTR [rsp+0x78]
    13a2:	44 89 4c 24 0c       	mov    DWORD PTR [rsp+0xc],r9d
    13a7:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    13ad:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    13b3:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    13b9:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    13be:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    13c3:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    13c8:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    13ce:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    13d3:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
    13d8:	44 89 54 24 64       	mov    DWORD PTR [rsp+0x64],r10d
    13dd:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    13e3:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    13e9:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    13f0:	00 
    13f1:	48 89 bc 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdi
    13f8:	00 
    13f9:	4c 8b 94 24 98 00 00 	mov    r10,QWORD PTR [rsp+0x98]
    1400:	00 
    1401:	4c 89 94 24 90 00 00 	mov    QWORD PTR [rsp+0x90],r10
    1408:	00 
    1409:	66 90                	xchg   ax,ax
    140b:	e8 50 3d 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1410:	0f 1f 84 00 88 14 00 	nop    DWORD PTR [rax+rax*1+0x13001488]
    1417:	13 
    1418:	45 8b ca             	mov    r9d,r10d
    141b:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1420:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1425:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
    142a:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    142e:	44 8b 54 24 10       	mov    r10d,DWORD PTR [rsp+0x10]
    1433:	44 89 54 24 08       	mov    DWORD PTR [rsp+0x8],r10d
    1438:	4c 8b 54 24 70       	mov    r10,QWORD PTR [rsp+0x70]
    143d:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1442:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1448:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
    144d:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
    1452:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1458:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    145e:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1464:	44 89 4c 24 24       	mov    DWORD PTR [rsp+0x24],r9d
    1469:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    146e:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    1474:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    1479:	44 89 44 24 58       	mov    DWORD PTR [rsp+0x58],r8d
    147e:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1484:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    148a:	48 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],rcx
    148f:	48 89 8c 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rcx
    1496:	00 
    1497:	c5 fb 11 ac 24 98 00 	vmovsd QWORD PTR [rsp+0x98],xmm5
    149e:	00 00 
    14a0:	66 66 90             	data16 xchg ax,ax
    14a3:	e8 b8 3c 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    14a8:	0f 1f 84 00 20 15 00 	nop    DWORD PTR [rax+rax*1+0x14001520]
    14af:	14 
    14b0:	be e4 ff ff ff       	mov    esi,0xffffffe4
    14b5:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    14ba:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
    14bf:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
    14c3:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    14c8:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    14cd:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
    14d2:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    14d7:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
    14dd:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
    14e2:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
    14e7:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    14ed:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    14f3:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    14f9:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
    1500:	09 
    1501:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1506:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    150c:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    1511:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    1516:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
    151b:	4c 89 54 24 70       	mov    QWORD PTR [rsp+0x70],r10
    1520:	48 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],rcx
    1525:	4c 89 84 24 80 00 00 	mov    QWORD PTR [rsp+0x80],r8
    152c:	00 
    152d:	c5 fb 11 ac 24 88 00 	vmovsd QWORD PTR [rsp+0x88],xmm5
    1534:	00 00 
    1536:	c5 fb 11 ac 24 90 00 	vmovsd QWORD PTR [rsp+0x90],xmm5
    153d:	00 00 
    153f:	48 89 8c 24 98 00 00 	mov    QWORD PTR [rsp+0x98],rcx
    1546:	00 
    1547:	e8 14 3c 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    154c:	0f 1f 84 00 c4 15 00 	nop    DWORD PTR [rax+rax*1+0x150015c4]
    1553:	15 
    1554:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1559:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    155e:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
    1563:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
    1567:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    156c:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    1571:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
    1576:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    157b:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
    1581:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
    1586:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
    158b:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1591:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1597:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    159d:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
    15a4:	09 
    15a5:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    15aa:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    15b0:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    15b5:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    15ba:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
    15bf:	4c 89 44 24 60       	mov    QWORD PTR [rsp+0x60],r8
    15c4:	4c 89 54 24 78       	mov    QWORD PTR [rsp+0x78],r10
    15c9:	c5 fb 11 ac 24 80 00 	vmovsd QWORD PTR [rsp+0x80],xmm5
    15d0:	00 00 
    15d2:	c5 fb 11 ac 24 88 00 	vmovsd QWORD PTR [rsp+0x88],xmm5
    15d9:	00 00 
    15db:	48 89 8c 24 90 00 00 	mov    QWORD PTR [rsp+0x90],rcx
    15e2:	00 
    15e3:	48 89 8c 24 98 00 00 	mov    QWORD PTR [rsp+0x98],rcx
    15ea:	00 
    15eb:	4c 8b 94 24 a8 00 00 	mov    r10,QWORD PTR [rsp+0xa8]
    15f2:	00 
    15f3:	4c 89 94 24 a0 00 00 	mov    QWORD PTR [rsp+0xa0],r10
    15fa:	00 
    15fb:	e8 60 3b 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1600:	0f 1f 84 00 78 16 00 	nop    DWORD PTR [rax+rax*1+0x16001678]
    1607:	16 
    1608:	45 8b c2             	mov    r8d,r10d
    160b:	be 6e ff ff ff       	mov    esi,0xffffff6e
    1610:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1615:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
    161a:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    161e:	44 8b 5c 24 10       	mov    r11d,DWORD PTR [rsp+0x10]
    1623:	44 89 5c 24 08       	mov    DWORD PTR [rsp+0x8],r11d
    1628:	4c 8b 54 24 70       	mov    r10,QWORD PTR [rsp+0x70]
    162d:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1632:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1638:	44 8b 54 24 78       	mov    r10d,DWORD PTR [rsp+0x78]
    163d:	44 89 54 24 0c       	mov    DWORD PTR [rsp+0xc],r10d
    1642:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1648:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    164e:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1654:	44 89 44 24 24       	mov    DWORD PTR [rsp+0x24],r8d
    1659:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    165e:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    1664:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    1669:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    166e:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
    1673:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1679:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    167f:	48 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],rcx
    1684:	66 66 90             	data16 xchg ax,ax
    1687:	e8 d4 3a 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    168c:	0f 1f 84 00 04 17 00 	nop    DWORD PTR [rax+rax*1+0x17001704]
    1693:	17 
    1694:	41 b8 08 00 00 00    	mov    r8d,0x8
    169a:	e9 de ef ff ff       	jmp    67d <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x5fd>
    169f:	be 45 ff ff ff       	mov    esi,0xffffff45
    16a4:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    16a9:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
    16ae:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    16b2:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    16b7:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    16bc:	4c 8b 44 24 70       	mov    r8,QWORD PTR [rsp+0x70]
    16c1:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    16c6:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    16cc:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
    16d1:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    16d6:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    16dc:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    16e2:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    16e8:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    16ed:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    16f3:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    16f8:	44 8b 44 24 7c       	mov    r8d,DWORD PTR [rsp+0x7c]
    16fd:	44 89 44 24 60       	mov    DWORD PTR [rsp+0x60],r8d
    1702:	48 89 54 24 68       	mov    QWORD PTR [rsp+0x68],rdx
    1707:	48 89 44 24 70       	mov    QWORD PTR [rsp+0x70],rax
    170c:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    1712:	c5 fb 11 ac 24 80 00 	vmovsd QWORD PTR [rsp+0x80],xmm5
    1719:	00 00 
    171b:	4c 89 9c 24 88 00 00 	mov    QWORD PTR [rsp+0x88],r11
    1722:	00 
    1723:	44 89 6c 24 64       	mov    DWORD PTR [rsp+0x64],r13d
    1728:	66 66 90             	data16 xchg ax,ax
    172b:	e8 30 3a 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1730:	0f 1f 84 00 a8 17 00 	nop    DWORD PTR [rax+rax*1+0x180017a8]
    1737:	18 
    1738:	be 45 ff ff ff       	mov    esi,0xffffff45
    173d:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1742:	4c 8b 44 24 08       	mov    r8,QWORD PTR [rsp+0x8]
    1747:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    174b:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    1750:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    1755:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    175b:	44 8b 44 24 78       	mov    r8d,DWORD PTR [rsp+0x78]
    1760:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    1765:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    176b:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1771:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1777:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    177c:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1781:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    1786:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    178c:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    1791:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    1796:	44 89 5c 24 60       	mov    DWORD PTR [rsp+0x60],r11d
    179b:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    17a1:	c5 fb 11 ac 24 80 00 	vmovsd QWORD PTR [rsp+0x80],xmm5
    17a8:	00 00 
    17aa:	48 89 bc 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rdi
    17b1:	00 
    17b2:	44 89 6c 24 64       	mov    DWORD PTR [rsp+0x64],r13d
    17b7:	e8 a4 39 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    17bc:	0f 1f 84 00 34 18 00 	nop    DWORD PTR [rax+rax*1+0x19001834]
    17c3:	19 
    17c4:	be 45 ff ff ff       	mov    esi,0xffffff45
    17c9:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    17ce:	4c 8b 4c 24 08       	mov    r9,QWORD PTR [rsp+0x8]
    17d3:	4c 89 0c 24          	mov    QWORD PTR [rsp],r9
    17d7:	8b 4c 24 10          	mov    ecx,DWORD PTR [rsp+0x10]
    17db:	89 4c 24 08          	mov    DWORD PTR [rsp+0x8],ecx
    17df:	4c 8b 4c 24 70       	mov    r9,QWORD PTR [rsp+0x70]
    17e4:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
    17e9:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    17ef:	44 8b 4c 24 78       	mov    r9d,DWORD PTR [rsp+0x78]
    17f4:	44 89 4c 24 0c       	mov    DWORD PTR [rsp+0xc],r9d
    17f9:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    17ff:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1805:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    180b:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    1810:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1815:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    181a:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    181f:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
    1824:	44 89 54 24 60       	mov    DWORD PTR [rsp+0x60],r10d
    1829:	c5 7a 11 74 24 64    	vmovss DWORD PTR [rsp+0x64],xmm14
    182f:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    1835:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    183b:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    1842:	00 
    1843:	44 89 84 24 88 00 00 	mov    DWORD PTR [rsp+0x88],r8d
    184a:	00 
    184b:	e8 10 39 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1850:	0f 1f 84 00 c8 18 00 	nop    DWORD PTR [rax+rax*1+0x1a0018c8]
    1857:	1a 
    1858:	be 45 ff ff ff       	mov    esi,0xffffff45
    185d:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1862:	4c 8b 4c 24 08       	mov    r9,QWORD PTR [rsp+0x8]
    1867:	4c 89 0c 24          	mov    QWORD PTR [rsp],r9
    186b:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    1870:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    1875:	4c 8b 4c 24 70       	mov    r9,QWORD PTR [rsp+0x70]
    187a:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
    187f:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1885:	8b 4c 24 78          	mov    ecx,DWORD PTR [rsp+0x78]
    1889:	89 4c 24 0c          	mov    DWORD PTR [rsp+0xc],ecx
    188d:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1893:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1899:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    189f:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    18a4:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    18a9:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    18ae:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    18b4:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    18b9:	44 89 5c 24 60       	mov    DWORD PTR [rsp+0x60],r11d
    18be:	44 89 74 24 64       	mov    DWORD PTR [rsp+0x64],r14d
    18c3:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    18c9:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    18cf:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    18d6:	00 
    18d7:	44 89 84 24 88 00 00 	mov    DWORD PTR [rsp+0x88],r8d
    18de:	00 
    18df:	e8 7c 38 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    18e4:	0f 1f 84 00 5c 19 00 	nop    DWORD PTR [rax+rax*1+0x1b00195c]
    18eb:	1b 
    18ec:	be 45 ff ff ff       	mov    esi,0xffffff45
    18f1:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    18f6:	4c 8b 4c 24 08       	mov    r9,QWORD PTR [rsp+0x8]
    18fb:	4c 89 0c 24          	mov    QWORD PTR [rsp],r9
    18ff:	8b 4c 24 10          	mov    ecx,DWORD PTR [rsp+0x10]
    1903:	89 4c 24 08          	mov    DWORD PTR [rsp+0x8],ecx
    1907:	4c 8b 4c 24 70       	mov    r9,QWORD PTR [rsp+0x70]
    190c:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
    1911:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1917:	44 8b 4c 24 78       	mov    r9d,DWORD PTR [rsp+0x78]
    191c:	44 89 4c 24 0c       	mov    DWORD PTR [rsp+0xc],r9d
    1921:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1927:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    192d:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1933:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    1938:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    193d:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    1942:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    1948:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    194d:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    1952:	44 89 5c 24 60       	mov    DWORD PTR [rsp+0x60],r11d
    1957:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    195d:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    1963:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    196a:	00 
    196b:	44 89 84 24 88 00 00 	mov    DWORD PTR [rsp+0x88],r8d
    1972:	00 
    1973:	e8 e8 37 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1978:	0f 1f 84 00 f0 19 00 	nop    DWORD PTR [rax+rax*1+0x1c0019f0]
    197f:	1c 
    1980:	be 45 ff ff ff       	mov    esi,0xffffff45
    1985:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    198a:	4c 8b 4c 24 08       	mov    r9,QWORD PTR [rsp+0x8]
    198f:	4c 89 0c 24          	mov    QWORD PTR [rsp],r9
    1993:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    1998:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    199d:	4c 8b 4c 24 70       	mov    r9,QWORD PTR [rsp+0x70]
    19a2:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
    19a7:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    19ad:	8b 4c 24 78          	mov    ecx,DWORD PTR [rsp+0x78]
    19b1:	89 4c 24 0c          	mov    DWORD PTR [rsp+0xc],ecx
    19b5:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    19bb:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    19c1:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    19c7:	44 89 54 24 24       	mov    DWORD PTR [rsp+0x24],r10d
    19cc:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    19d1:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
    19d6:	c5 7a 11 74 24 58    	vmovss DWORD PTR [rsp+0x58],xmm14
    19dc:	44 89 74 24 5c       	mov    DWORD PTR [rsp+0x5c],r14d
    19e1:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    19e6:	44 89 5c 24 64       	mov    DWORD PTR [rsp+0x64],r11d
    19eb:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    19f1:	c5 fb 11 6c 24 78    	vmovsd QWORD PTR [rsp+0x78],xmm5
    19f7:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
    19fe:	00 
    19ff:	44 89 84 24 88 00 00 	mov    DWORD PTR [rsp+0x88],r8d
    1a06:	00 
    1a07:	e8 54 37 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1a0c:	0f 1f 84 00 84 1a 00 	nop    DWORD PTR [rax+rax*1+0x1d001a84]
    1a13:	1d 
    1a14:	be 45 ff ff ff       	mov    esi,0xffffff45
    1a19:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1a1e:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
    1a23:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
    1a27:	44 8b 4c 24 10       	mov    r9d,DWORD PTR [rsp+0x10]
    1a2c:	44 89 4c 24 08       	mov    DWORD PTR [rsp+0x8],r9d
    1a31:	4c 8b 5c 24 70       	mov    r11,QWORD PTR [rsp+0x70]
    1a36:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    1a3b:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
    1a41:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
    1a46:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
    1a4b:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1a51:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1a57:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1a5d:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
    1a64:	09 
    1a65:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1a6a:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    1a70:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    1a75:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    1a7a:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
    1a7f:	4c 89 54 24 70       	mov    QWORD PTR [rsp+0x70],r10
    1a84:	48 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],rcx
    1a89:	4c 89 84 24 80 00 00 	mov    QWORD PTR [rsp+0x80],r8
    1a90:	00 
    1a91:	c5 fb 11 ac 24 88 00 	vmovsd QWORD PTR [rsp+0x88],xmm5
    1a98:	00 00 
    1a9a:	c5 fb 11 ac 24 90 00 	vmovsd QWORD PTR [rsp+0x90],xmm5
    1aa1:	00 00 
    1aa3:	48 89 8c 24 98 00 00 	mov    QWORD PTR [rsp+0x98],rcx
    1aaa:	00 
    1aab:	44 89 6c 24 5c       	mov    DWORD PTR [rsp+0x5c],r13d
    1ab0:	66 66 90             	data16 xchg ax,ax
    1ab3:	e8 a8 36 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1ab8:	0f 1f 84 00 30 1b 00 	nop    DWORD PTR [rax+rax*1+0x1e001b30]
    1abf:	1e 
    1ac0:	be 45 ff ff ff       	mov    esi,0xffffff45
    1ac5:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1aca:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
    1acf:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    1ad3:	44 8b 5c 24 10       	mov    r11d,DWORD PTR [rsp+0x10]
    1ad8:	44 89 5c 24 08       	mov    DWORD PTR [rsp+0x8],r11d
    1add:	4c 8b 54 24 70       	mov    r10,QWORD PTR [rsp+0x70]
    1ae2:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1ae7:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1aed:	44 8b 54 24 78       	mov    r10d,DWORD PTR [rsp+0x78]
    1af2:	44 89 54 24 0c       	mov    DWORD PTR [rsp+0xc],r10d
    1af7:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1afd:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1b03:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1b09:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
    1b10:	09 
    1b11:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1b16:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    1b1c:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    1b21:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
    1b26:	44 89 54 24 58       	mov    DWORD PTR [rsp+0x58],r10d
    1b2b:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1b31:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    1b37:	48 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],rcx
    1b3c:	44 89 44 24 5c       	mov    DWORD PTR [rsp+0x5c],r8d
    1b41:	89 bc 24 84 00 00 00 	mov    DWORD PTR [rsp+0x84],edi
    1b48:	66 66 90             	data16 xchg ax,ax
    1b4b:	e8 10 36 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1b50:	0f 1f 84 00 c8 1b 00 	nop    DWORD PTR [rax+rax*1+0x1f001bc8]
    1b57:	1f 
    1b58:	be 45 ff ff ff       	mov    esi,0xffffff45
    1b5d:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1b62:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
    1b67:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    1b6b:	44 8b 54 24 10       	mov    r10d,DWORD PTR [rsp+0x10]
    1b70:	44 89 54 24 08       	mov    DWORD PTR [rsp+0x8],r10d
    1b75:	4c 8b 54 24 70       	mov    r10,QWORD PTR [rsp+0x70]
    1b7a:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1b7f:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1b85:	44 8b 54 24 78       	mov    r10d,DWORD PTR [rsp+0x78]
    1b8a:	44 89 54 24 0c       	mov    DWORD PTR [rsp+0xc],r10d
    1b8f:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1b95:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1b9b:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1ba1:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
    1ba8:	09 
    1ba9:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1bae:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    1bb4:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    1bb9:	44 8b 54 24 7c       	mov    r10d,DWORD PTR [rsp+0x7c]
    1bbe:	44 89 54 24 58       	mov    DWORD PTR [rsp+0x58],r10d
    1bc3:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1bc9:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    1bcf:	48 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],rcx
    1bd4:	44 89 44 24 5c       	mov    DWORD PTR [rsp+0x5c],r8d
    1bd9:	89 bc 24 84 00 00 00 	mov    DWORD PTR [rsp+0x84],edi
    1be0:	66 66 90             	data16 xchg ax,ax
    1be3:	e8 78 35 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1be8:	0f 1f 84 00 60 1c 00 	nop    DWORD PTR [rax+rax*1+0x20001c60]
    1bef:	20 
    1bf0:	be 45 ff ff ff       	mov    esi,0xffffff45
    1bf5:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1bfa:	4c 8b 54 24 08       	mov    r10,QWORD PTR [rsp+0x8]
    1bff:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    1c03:	44 8b 5c 24 10       	mov    r11d,DWORD PTR [rsp+0x10]
    1c08:	44 89 5c 24 08       	mov    DWORD PTR [rsp+0x8],r11d
    1c0d:	4c 8b 54 24 70       	mov    r10,QWORD PTR [rsp+0x70]
    1c12:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1c17:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1c1d:	44 8b 5c 24 78       	mov    r11d,DWORD PTR [rsp+0x78]
    1c22:	44 89 5c 24 0c       	mov    DWORD PTR [rsp+0xc],r11d
    1c27:	c5 fa 11 5c 24 20    	vmovss DWORD PTR [rsp+0x20],xmm3
    1c2d:	c5 fb 11 54 24 38    	vmovsd QWORD PTR [rsp+0x38],xmm2
    1c33:	c5 7b 11 6c 24 40    	vmovsd QWORD PTR [rsp+0x40],xmm13
    1c39:	62 e1 7e 08 11 44 24 	vmovss DWORD PTR [rsp+0x24],xmm16
    1c40:	09 
    1c41:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
    1c46:	c5 7a 11 74 24 50    	vmovss DWORD PTR [rsp+0x50],xmm14
    1c4c:	44 89 74 24 54       	mov    DWORD PTR [rsp+0x54],r14d
    1c51:	44 8b 5c 24 7c       	mov    r11d,DWORD PTR [rsp+0x7c]
    1c56:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
    1c5b:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1c61:	c5 fb 11 6c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm5
    1c67:	48 89 4c 24 78       	mov    QWORD PTR [rsp+0x78],rcx
    1c6c:	44 89 44 24 5c       	mov    DWORD PTR [rsp+0x5c],r8d
    1c71:	89 bc 24 80 00 00 00 	mov    DWORD PTR [rsp+0x80],edi
    1c78:	66 66 90             	data16 xchg ax,ax
    1c7b:	e8 e0 34 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1c80:	0f 1f 84 00 f8 1c 00 	nop    DWORD PTR [rax+rax*1+0x21001cf8]
    1c87:	21 
    1c88:	41 b8 08 00 00 00    	mov    r8d,0x8
    1c8e:	e9 8a f0 ff ff       	jmp    d1d <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xc9d>
    1c93:	41 b8 08 00 00 00    	mov    r8d,0x8
    1c99:	e9 e2 ef ff ff       	jmp    c80 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xc00>
    1c9e:	be cc ff ff ff       	mov    esi,0xffffffcc
    1ca3:	49 8b eb             	mov    rbp,r11
    1ca6:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1cab:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1cb0:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
    1cb5:	48 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],rbx
    1cba:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    1cbf:	e8 9c 34 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1cc4:	0f 1f 84 00 3c 1d 00 	nop    DWORD PTR [rax+rax*1+0x22001d3c]
    1ccb:	22 
    1ccc:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1cd1:	49 8b eb             	mov    rbp,r11
    1cd4:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1cd9:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1cde:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
    1ce3:	48 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],rbx
    1ce8:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    1ced:	66 90                	xchg   ax,ax
    1cef:	e8 6c 34 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1cf4:	0f 1f 84 00 6c 1d 00 	nop    DWORD PTR [rax+rax*1+0x23001d6c]
    1cfb:	23 
    1cfc:	be cc ff ff ff       	mov    esi,0xffffffcc
    1d01:	49 8b ea             	mov    rbp,r10
    1d04:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    1d08:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    1d0d:	48 89 4c 24 18       	mov    QWORD PTR [rsp+0x18],rcx
    1d12:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1d17:	e8 44 34 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1d1c:	0f 1f 84 00 94 1d 00 	nop    DWORD PTR [rax+rax*1+0x24001d94]
    1d23:	24 
    1d24:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1d29:	49 8b ea             	mov    rbp,r10
    1d2c:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    1d30:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    1d35:	48 89 4c 24 18       	mov    QWORD PTR [rsp+0x18],rcx
    1d3a:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1d3f:	e8 1c 34 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1d44:	0f 1f 84 00 bc 1d 00 	nop    DWORD PTR [rax+rax*1+0x25001dbc]
    1d4b:	25 
    1d4c:	c4 c1 f9 7e c3       	vmovq  r11,xmm0
    1d51:	c4 c1 f9 7e ca       	vmovq  r10,xmm1
    1d56:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1d5b:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1d60:	eb 20                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1d62:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1d67:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1d6c:	eb 14                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1d6e:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
    1d72:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1d77:	eb 09                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1d79:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
    1d7d:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1d82:	be 6e ff ff ff       	mov    esi,0xffffff6e
    1d87:	49 8b eb             	mov    rbp,r11
    1d8a:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
    1d8f:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
    1d93:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    1d98:	89 5c 24 0c          	mov    DWORD PTR [rsp+0xc],ebx
    1d9c:	89 4c 24 20          	mov    DWORD PTR [rsp+0x20],ecx
    1da0:	44 89 4c 24 24       	mov    DWORD PTR [rsp+0x24],r9d
    1da5:	48 89 54 24 28       	mov    QWORD PTR [rsp+0x28],rdx
    1daa:	4c 89 44 24 30       	mov    QWORD PTR [rsp+0x30],r8
    1daf:	89 7c 24 38          	mov    DWORD PTR [rsp+0x38],edi
    1db3:	e8 a8 33 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1db8:	0f 1f 84 00 30 1e 00 	nop    DWORD PTR [rax+rax*1+0x26001e30]
    1dbf:	26 
    1dc0:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
    1dc4:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1dc9:	eb b7                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1dcb:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
    1dcf:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1dd4:	eb ac                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1dd6:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
    1dda:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1ddf:	eb a1                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1de1:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
    1de5:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1dea:	eb 96                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1dec:	8b 5c 24 04          	mov    ebx,DWORD PTR [rsp+0x4]
    1df0:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1df5:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1dfa:	eb 86                	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1dfc:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1e01:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e06:	e9 77 ff ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e0b:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1e10:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e15:	e9 68 ff ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e1a:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1e1f:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e24:	e9 59 ff ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e29:	c4 c1 f9 7e ca       	vmovq  r10,xmm1
    1e2e:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1e33:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e38:	e9 45 ff ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e3d:	c4 c1 f9 7e ca       	vmovq  r10,xmm1
    1e42:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1e47:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e4c:	e9 31 ff ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e51:	c4 c1 f9 7e ca       	vmovq  r10,xmm1
    1e56:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1e5b:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e60:	e9 1d ff ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e65:	c4 c1 f9 7e c3       	vmovq  r11,xmm0
    1e6a:	c4 c1 f9 7e ca       	vmovq  r10,xmm1
    1e6f:	c5 f9 7e d9          	vmovd  ecx,xmm3
    1e73:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1e78:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e7d:	e9 00 ff ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e82:	c4 c1 f9 7e c3       	vmovq  r11,xmm0
    1e87:	c4 c1 f9 7e ca       	vmovq  r10,xmm1
    1e8c:	c5 f9 7e d9          	vmovd  ecx,xmm3
    1e90:	c4 c1 f9 7e d0       	vmovq  r8,xmm2
    1e95:	48 8b 54 24 30       	mov    rdx,QWORD PTR [rsp+0x30]
    1e9a:	e9 e3 fe ff ff       	jmp    1d82 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1d02>
    1e9f:	41 b8 08 00 00 00    	mov    r8d,0x8
    1ea5:	e9 39 f0 ff ff       	jmp    ee3 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xe63>
    1eaa:	33 c9                	xor    ecx,ecx
    1eac:	48 3b d9             	cmp    rbx,rcx
    1eaf:	bd ff ff ff ff       	mov    ebp,0xffffffff
    1eb4:	7c 08                	jl     1ebe <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1e3e>
    1eb6:	40 0f 95 c5          	setne  bpl
    1eba:	40 0f b6 ed          	movzx  ebp,bpl
    1ebe:	be 45 ff ff ff       	mov    esi,0xffffff45
    1ec3:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
    1ec7:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1ecc:	4c 89 44 24 18       	mov    QWORD PTR [rsp+0x18],r8
    1ed1:	4c 89 4c 24 28       	mov    QWORD PTR [rsp+0x28],r9
    1ed6:	90                   	nop
    1ed7:	e8 84 32 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1edc:	0f 1f 84 00 54 1f 00 	nop    DWORD PTR [rax+rax*1+0x27001f54]
    1ee3:	27 
    1ee4:	33 c9                	xor    ecx,ecx
    1ee6:	4c 3b c9             	cmp    r9,rcx
    1ee9:	bd ff ff ff ff       	mov    ebp,0xffffffff
    1eee:	7c 08                	jl     1ef8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x1e78>
    1ef0:	40 0f 95 c5          	setne  bpl
    1ef4:	40 0f b6 ed          	movzx  ebp,bpl
    1ef8:	be 45 ff ff ff       	mov    esi,0xffffff45
    1efd:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    1f01:	4c 89 44 24 08       	mov    QWORD PTR [rsp+0x8],r8
    1f06:	4c 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],r11
    1f0b:	e8 50 32 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1f10:	0f 1f 84 00 88 1f 00 	nop    DWORD PTR [rax+rax*1+0x28001f88]
    1f17:	28 
    1f18:	be 45 ff ff ff       	mov    esi,0xffffff45
    1f1d:	49 8b eb             	mov    rbp,r11
    1f20:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1f25:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1f2a:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
    1f2f:	4c 89 4c 24 28       	mov    QWORD PTR [rsp+0x28],r9
    1f34:	89 4c 24 30          	mov    DWORD PTR [rsp+0x30],ecx
    1f38:	66 66 90             	data16 xchg ax,ax
    1f3b:	e8 20 32 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1f40:	0f 1f 84 00 b8 1f 00 	nop    DWORD PTR [rax+rax*1+0x29001fb8]
    1f47:	29 
    1f48:	be 45 ff ff ff       	mov    esi,0xffffff45
    1f4d:	49 8b eb             	mov    rbp,r11
    1f50:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1f55:	89 5c 24 10          	mov    DWORD PTR [rsp+0x10],ebx
    1f59:	48 89 54 24 18       	mov    QWORD PTR [rsp+0x18],rdx
    1f5e:	4c 89 44 24 20       	mov    QWORD PTR [rsp+0x20],r8
    1f63:	44 89 4c 24 14       	mov    DWORD PTR [rsp+0x14],r9d
    1f68:	66 66 90             	data16 xchg ax,ax
    1f6b:	e8 f0 31 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1f70:	0f 1f 84 00 e8 1f 00 	nop    DWORD PTR [rax+rax*1+0x2a001fe8]
    1f77:	2a 
    1f78:	be 45 ff ff ff       	mov    esi,0xffffff45
    1f7d:	49 8b ea             	mov    rbp,r10
    1f80:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    1f84:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    1f89:	4c 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],r11
    1f8e:	44 89 4c 24 20       	mov    DWORD PTR [rsp+0x20],r9d
    1f93:	e8 c8 31 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1f98:	0f 1f 84 00 10 20 00 	nop    DWORD PTR [rax+rax*1+0x2b002010]
    1f9f:	2b 
    1fa0:	be 45 ff ff ff       	mov    esi,0xffffff45
    1fa5:	49 8b ea             	mov    rbp,r10
    1fa8:	44 89 1c 24          	mov    DWORD PTR [rsp],r11d
    1fac:	4c 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],r9
    1fb1:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1fb6:	89 4c 24 04          	mov    DWORD PTR [rsp+0x4],ecx
    1fba:	90                   	nop
    1fbb:	e8 a0 31 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1fc0:	0f 1f 84 00 38 20 00 	nop    DWORD PTR [rax+rax*1+0x2c002038]
    1fc7:	2c 
    1fc8:	be 5e ff ff ff       	mov    esi,0xffffff5e
    1fcd:	49 8b eb             	mov    rbp,r11
    1fd0:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1fd5:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1fda:	44 89 4c 24 18       	mov    DWORD PTR [rsp+0x18],r9d
    1fdf:	e8 7c 31 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    1fe4:	0f 1f 84 00 5c 20 00 	nop    DWORD PTR [rax+rax*1+0x2d00205c]
    1feb:	2d 
    1fec:	be 5e ff ff ff       	mov    esi,0xffffff5e
    1ff1:	49 8b ea             	mov    rbp,r10
    1ff4:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    1ff8:	44 89 5c 24 08       	mov    DWORD PTR [rsp+0x8],r11d
    1ffd:	66 90                	xchg   ax,ax
    1fff:	e8 5c 31 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    2004:	0f 1f 84 00 7c 20 00 	nop    DWORD PTR [rax+rax*1+0x2e00207c]
    200b:	2e 
    200c:	be 54 ff ff ff       	mov    esi,0xffffff54
    2011:	49 8b eb             	mov    rbp,r11
    2014:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    2019:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    201e:	90                   	nop
    201f:	e8 3c 31 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    2024:	0f 1f 84 00 9c 20 00 	nop    DWORD PTR [rax+rax*1+0x2f00209c]
    202b:	2f 
    202c:	be 54 ff ff ff       	mov    esi,0xffffff54
    2031:	49 8b eb             	mov    rbp,r11
    2034:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    2039:	48 89 54 24 10       	mov    QWORD PTR [rsp+0x10],rdx
    203e:	4c 89 44 24 18       	mov    QWORD PTR [rsp+0x18],r8
    2043:	e8 18 31 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    2048:	0f 1f 84 00 c0 20 00 	nop    DWORD PTR [rax+rax*1+0x300020c0]
    204f:	30 
    2050:	be 54 ff ff ff       	mov    esi,0xffffff54
    2055:	49 8b ea             	mov    rbp,r10
    2058:	4c 89 04 24          	mov    QWORD PTR [rsp],r8
    205c:	66 66 90             	data16 xchg ax,ax
    205f:	e8 fc 30 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    2064:	0f 1f 84 00 dc 20 00 	nop    DWORD PTR [rax+rax*1+0x310020dc]
    206b:	31 
    206c:	be 54 ff ff ff       	mov    esi,0xffffff54
    2071:	49 8b ea             	mov    rbp,r10
    2074:	4c 89 0c 24          	mov    QWORD PTR [rsp],r9
    2078:	4c 89 44 24 08       	mov    QWORD PTR [rsp+0x8],r8
    207d:	66 90                	xchg   ax,ax
    207f:	e8 dc 30 91 ff       	call   ffffffffff915160 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9150e0>
    2084:	0f 1f 84 00 fc 20 00 	nop    DWORD PTR [rax+rax*1+0x320020fc]
    208b:	32 
    208c:	48 8b f0             	mov    rsi,rax
    208f:	eb 08                	jmp    2099 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x2019>
    2091:	48 8b f0             	mov    rsi,rax
    2094:	eb 03                	jmp    2099 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x2019>
    2096:	48 8b f0             	mov    rsi,rax
    2099:	48 81 c4 d0 00 00 00 	add    rsp,0xd0
    20a0:	5d                   	pop    rbp
    20a1:	e9 3a d3 91 ff       	jmp    ffffffffff91f3e0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff91f360>
    20a6:	49 ba fa 5d 03 a8 2a 	movabs r10,0x7c2aa8035dfa
    20ad:	7c 00 00 
    20b0:	4d 89 97 38 05 00 00 	mov    QWORD PTR [r15+0x538],r10
    20b7:	e9 24 1b 83 ff       	jmp    ffffffffff833be0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff833b60>
    20bc:	e8 7f 85 81 ff       	call   ffffffffff81a640 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff81a5c0>
    20c1:	e9 e8 df ff ff       	jmp    ae <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x2e>
    20c6:	f4                   	hlt
    20c7:	f4                   	hlt
    20c8:	48 bb d8 4c 41 70 2a 	movabs rbx,0x7c2a70414cd8
    20cf:	7c 00 00 
    20d2:	e9 5b 25 83 ff       	jmp    ffffffffff834632 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff8345b2>
    20d7:	e9 84 33 91 ff       	jmp    ffffffffff915460 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff9153e0>
    20dc:	e8 00 00 00 00       	call   20e1 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0x2061>
    20e1:	48 83 2c 24 05       	sub    QWORD PTR [rsp],0x5
    20e6:	e9 75 02 83 ff       	jmp    ffffffffff832360 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;publishFrameBatch(JIJLjava/lang/foreign/MemorySegment;I)J+0xffffffffff8322e0>
    20eb:	f4                   	hlt
    20ec:	f4                   	hlt
    20ed:	f4                   	hlt
    20ee:	f4                   	hlt
    20ef:	f4                   	hlt
