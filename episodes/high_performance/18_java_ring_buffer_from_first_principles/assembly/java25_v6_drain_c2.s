
/home/kelvingorekore/.debug/jit/java-jit-20261128.XXyfa7Rd/jitted-3786958-1594.so:     file format elf64-x86-64


Disassembly of section .text:

0000000000000080 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J>:
      80:	66 90                	xchg   ax,ax
      82:	44 8b 56 08          	mov    r10d,DWORD PTR [rsi+0x8]
      86:	44 3b 50 08          	cmp    r10d,DWORD PTR [rax+0x8]
      8a:	0f 85 d0 4e 83 ff    	jne    ffffffffff834f60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff834ee0>
      90:	89 84 24 00 c0 fe ff 	mov    DWORD PTR [rsp-0x14000],eax
      97:	55                   	push   rbp
      98:	48 81 ec b0 00 00 00 	sub    rsp,0xb0
      9f:	90                   	nop
      a0:	41 81 7f 20 01 00 00 	cmp    DWORD PTR [r15+0x20],0x1
      a7:	00 
      a8:	0f 85 30 1b 00 00    	jne    1bde <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1b5e>
      ae:	c4 c1 f9 6e c9       	vmovq  xmm1,r9
      b3:	48 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],rcx
      b8:	c4 e1 f9 6e c6       	vmovq  xmm0,rsi
      bd:	44 8b 5e 34          	mov    r11d,DWORD PTR [rsi+0x34]
      c1:	45 8b 4b 08          	mov    r9d,DWORD PTR [r11+0x8]
      c5:	41 81 f9 30 e8 00 01 	cmp    r9d,0x100e830
      cc:	0f 85 42 18 00 00    	jne    1914 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1894>
      d2:	49 c7 c2 f9 ff ff ff 	mov    r10,0xfffffffffffffff9
      d9:	4d 03 53 10          	add    r10,QWORD PTR [r11+0x10]
      dd:	4d 85 d2             	test   r10,r10
      e0:	0f 8c 3e 13 00 00    	jl     1424 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x13a4>
      e6:	49 81 fa 00 01 00 00 	cmp    r10,0x100
      ed:	0f 86 6d 13 00 00    	jbe    1460 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x13e0>
      f3:	49 8b 7b 20          	mov    rdi,QWORD PTR [r11+0x20]
      f7:	4c 8b d7             	mov    r10,rdi
      fa:	49 83 e2 07          	and    r10,0x7
      fe:	0f 85 f8 13 00 00    	jne    14fc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x147c>
     104:	45 8b 53 18          	mov    r10d,DWORD PTR [r11+0x18]
     108:	48 8d 9f 00 01 00 00 	lea    rbx,[rdi+0x100]
     10f:	45 8b 4a 18          	mov    r9d,DWORD PTR [r10+0x18]
     113:	4d 8b 9f 68 04 00 00 	mov    r11,QWORD PTR [r15+0x468]
     11a:	4d 8b 1b             	mov    r11,QWORD PTR [r11]
     11d:	45 85 c9             	test   r9d,r9d
     120:	74 42                	je     164 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xe4>
     122:	49 8b c9             	mov    rcx,r9
     125:	49 3b cb             	cmp    rcx,r11
     128:	74 3a                	je     164 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xe4>
     12a:	be 45 ff ff ff       	mov    esi,0xffffff45
     12f:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     134:	89 14 24             	mov    DWORD PTR [rsp],edx
     137:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
     13c:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
     142:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
     147:	48 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],rbx
     14c:	44 89 4c 24 1c       	mov    DWORD PTR [rsp+0x1c],r9d
     151:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     156:	90                   	nop
     157:	e8 04 99 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     15c:	0f 1f 84 00 d4 01 00 	nop    DWORD PTR [rax+rax*1+0x1d4]
     163:	00 
     164:	41 8b 4a 0c          	mov    ecx,DWORD PTR [r10+0xc]
     168:	85 c9                	test   ecx,ecx
     16a:	0f 8c 04 14 00 00    	jl     1574 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x14f4>
     170:	4c 8b d7             	mov    r10,rdi
     173:	49 8b aa 00 01 00 00 	mov    rbp,QWORD PTR [r10+0x100]
     17a:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     17f:	4c 3b d5             	cmp    r10,rbp
     182:	0f 8d 65 09 00 00    	jge    aed <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xa6d>
     188:	48 c7 c1 f9 ff ff ff 	mov    rcx,0xfffffffffffffff9
     18f:	45 85 c0             	test   r8d,r8d
     192:	0f 8e b7 0a 00 00    	jle    c4f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xbcf>
     198:	48 89 6c 24 18       	mov    QWORD PTR [rsp+0x18],rbp
     19d:	c4 c1 f9 6e e3       	vmovq  xmm4,r11
     1a2:	c4 e1 f9 6e d9       	vmovq  xmm3,rcx
     1a7:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
     1ac:	c5 f9 6e d2          	vmovd  xmm2,edx
     1b0:	c4 c1 f9 7e c2       	vmovq  r10,xmm0
     1b5:	45 8b 52 38          	mov    r10d,DWORD PTR [r10+0x38]
     1b9:	c4 c1 f9 7e c3       	vmovq  r11,xmm0
     1be:	4d 8b 5b 18          	mov    r11,QWORD PTR [r11+0x18]
     1c2:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     1c7:	4d 8b da             	mov    r11,r10
     1ca:	c4 c1 f9 6e eb       	vmovq  xmm5,r11
     1cf:	c4 c1 79 6e f2       	vmovd  xmm6,r10d
     1d4:	45 33 d2             	xor    r10d,r10d
     1d7:	44 89 54 24 38       	mov    DWORD PTR [rsp+0x38],r10d
     1dc:	eb 1c                	jmp    1fa <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x17a>
     1de:	4d 8b 57 30          	mov    r10,QWORD PTR [r15+0x30]
     1e2:	41 85 02             	test   DWORD PTR [r10],eax
     1e5:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
     1ea:	44 3b 54 24 0c       	cmp    r10d,DWORD PTR [rsp+0xc]
     1ef:	0f 8d 05 08 00 00    	jge    9fa <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x97a>
     1f5:	48 89 44 24 30       	mov    QWORD PTR [rsp+0x30],rax
     1fa:	44 8b 44 24 0c       	mov    r8d,DWORD PTR [rsp+0xc]
     1ff:	44 2b 44 24 38       	sub    r8d,DWORD PTR [rsp+0x38]
     204:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
     209:	45 33 c9             	xor    r9d,r9d
     20c:	44 3b 54 24 38       	cmp    r10d,DWORD PTR [rsp+0x38]
     211:	45 0f 4c c1          	cmovl  r8d,r9d
     215:	41 81 f8 e8 03 00 00 	cmp    r8d,0x3e8
     21c:	41 bb e8 03 00 00    	mov    r11d,0x3e8
     222:	45 0f 47 c3          	cmova  r8d,r11d
     226:	44 03 44 24 38       	add    r8d,DWORD PTR [rsp+0x38]
     22b:	44 89 04 24          	mov    DWORD PTR [rsp],r8d
     22f:	e9 c5 00 00 00       	jmp    2f9 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x279>
     234:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
     23a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
     240:	49 ba 15 7c 4a 7f b9 	movabs r10,0x9e3779b97f4a7c15
     247:	79 37 9e 
     24a:	4d 0f af f2          	imul   r14,r10
     24e:	4c 33 74 24 50       	xor    r14,QWORD PTR [rsp+0x50]
     253:	c4 e3 fb f0 cf 35    	rorx   rcx,rdi,0x35
     259:	4d 63 c9             	movsxd r9,r9d
     25c:	4c 8b d2             	mov    r10,rdx
     25f:	c4 43 fb f0 52 18 13 	rorx   r10,QWORD PTR [r10+0x18],0x13
     266:	49 c1 e1 20          	shl    r9,0x20
     26a:	4c 63 44 24 58       	movsxd r8,DWORD PTR [rsp+0x58]
     26f:	48 8b fe             	mov    rdi,rsi
     272:	48 c1 e7 20          	shl    rdi,0x20
     276:	41 8b d0             	mov    edx,r8d
     279:	4c 0b ca             	or     r9,rdx
     27c:	4d 33 ce             	xor    r9,r14
     27f:	8b d3                	mov    edx,ebx
     281:	48 0b d7             	or     rdx,rdi
     284:	4c 33 ca             	xor    r9,rdx
     287:	4c 33 c9             	xor    r9,rcx
     28a:	4d 33 ca             	xor    r9,r10
     28d:	c4 c1 f9 7e ca       	vmovq  r10,xmm1
     292:	4d 8b 52 28          	mov    r10,QWORD PTR [r10+0x28]
     296:	f6 c3 03             	test   bl,0x3
     299:	0f 85 4d 07 00 00    	jne    9ec <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x96c>
     29f:	4d 03 d0             	add    r10,r8
     2a2:	c4 c1 f9 7e c8       	vmovq  r8,xmm1
     2a7:	4d 89 50 28          	mov    QWORD PTR [r8+0x28],r10
     2ab:	4d 31 48 18          	xor    QWORD PTR [r8+0x18],r9
     2af:	49 ff 40 10          	inc    QWORD PTR [r8+0x10]
     2b3:	41 83 c3 07          	add    r11d,0x7
     2b7:	41 83 e3 f8          	and    r11d,0xfffffff8
     2bb:	41 83 c3 20          	add    r11d,0x20
     2bf:	49 63 c3             	movsxd rax,r11d
     2c2:	48 03 44 24 30       	add    rax,QWORD PTR [rsp+0x30]
     2c7:	4d 8b 50 30          	mov    r10,QWORD PTR [r8+0x30]
     2cb:	4c 03 d6             	add    r10,rsi
     2ce:	4d 89 50 30          	mov    QWORD PTR [r8+0x30],r10
     2d2:	48 3b 44 24 18       	cmp    rax,QWORD PTR [rsp+0x18]
     2d7:	0f 8d fd 07 00 00    	jge    ada <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xa5a>
     2dd:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
     2e2:	41 ff c2             	inc    r10d
     2e5:	44 89 54 24 38       	mov    DWORD PTR [rsp+0x38],r10d
     2ea:	44 3b 14 24          	cmp    r10d,DWORD PTR [rsp]
     2ee:	0f 8d ea fe ff ff    	jge    1de <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x15e>
     2f4:	48 89 44 24 30       	mov    QWORD PTR [rsp+0x30],rax
     2f9:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
     2fe:	4c 23 5c 24 28       	and    r11,QWORD PTR [rsp+0x28]
     303:	c4 c1 79 7e f2       	vmovd  r10d,xmm6
     308:	45 8b 52 08          	mov    r10d,DWORD PTR [r10+0x8]
     30c:	41 81 fa 30 e8 00 01 	cmp    r10d,0x100e830
     313:	0f 85 83 0c 00 00    	jne    f9c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xf1c>
     319:	c4 c1 f9 7e ea       	vmovq  r10,xmm5
     31e:	c4 c1 f9 6e fa       	vmovq  xmm7,r10
     323:	49 8b 7a 10          	mov    rdi,QWORD PTR [r10+0x10]
     327:	48 8d 4f f9          	lea    rcx,[rdi-0x7]
     32b:	48 85 c9             	test   rcx,rcx
     32e:	0f 8c c8 0c 00 00    	jl     ffc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xf7c>
     334:	4c 3b d9             	cmp    r11,rcx
     337:	0f 83 1c 09 00 00    	jae    c59 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xbd9>
     33d:	4d 8b d3             	mov    r10,r11
     340:	c4 c1 f9 7e f8       	vmovq  r8,xmm7
     345:	4d 8b 40 20          	mov    r8,QWORD PTR [r8+0x20]
     349:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
     34e:	4b 8d 04 02          	lea    rax,[r10+r8*1]
     352:	48 8b d0             	mov    rdx,rax
     355:	48 83 e2 07          	and    rdx,0x7
     359:	45 33 c0             	xor    r8d,r8d
     35c:	49 3b d0             	cmp    rdx,r8
     35f:	41 b8 ff ff ff ff    	mov    r8d,0xffffffff
     365:	7c 08                	jl     36f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x2ef>
     367:	41 0f 95 c0          	setne  r8b
     36b:	45 0f b6 c0          	movzx  r8d,r8b
     36f:	c4 41 79 6e c8       	vmovd  xmm9,r8d
     374:	48 85 d2             	test   rdx,rdx
     377:	0f 85 2f 0d 00 00    	jne    10ac <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x102c>
     37d:	c4 c1 f9 7e f8       	vmovq  r8,xmm7
     382:	45 8b 40 18          	mov    r8d,DWORD PTR [r8+0x18]
     386:	c4 41 79 6e c0       	vmovd  xmm8,r8d
     38b:	45 8b 40 18          	mov    r8d,DWORD PTR [r8+0x18]
     38f:	4d 8b c8             	mov    r9,r8
     392:	c4 41 f9 6e d1       	vmovq  xmm10,r9
     397:	45 85 c0             	test   r8d,r8d
     39a:	0f 84 80 00 00 00    	je     420 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x3a0>
     3a0:	c4 e1 f9 7e e3       	vmovq  rbx,xmm4
     3a5:	4c 3b cb             	cmp    r9,rbx
     3a8:	74 76                	je     420 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x3a0>
     3aa:	be 45 ff ff ff       	mov    esi,0xffffff45
     3af:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     3b4:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     3b9:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
     3be:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
     3c3:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     3c9:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     3ce:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     3d3:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     3d9:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     3de:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     3e3:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     3e8:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
     3ed:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
     3f2:	44 89 54 24 30       	mov    DWORD PTR [rsp+0x30],r10d
     3f7:	4c 89 5c 24 38       	mov    QWORD PTR [rsp+0x38],r11
     3fc:	c5 7a 11 44 24 34    	vmovss DWORD PTR [rsp+0x34],xmm8
     402:	48 89 44 24 40       	mov    QWORD PTR [rsp+0x40],rax
     407:	44 89 44 24 48       	mov    DWORD PTR [rsp+0x48],r8d
     40c:	48 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],rbx
     411:	66 90                	xchg   ax,ax
     413:	e8 48 96 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     418:	0f 1f 84 00 90 04 00 	nop    DWORD PTR [rax+rax*1+0x2000490]
     41f:	02 
     420:	c5 79 7e c3          	vmovd  ebx,xmm8
     424:	8b 5b 0c             	mov    ebx,DWORD PTR [rbx+0xc]
     427:	85 db                	test   ebx,ebx
     429:	0f 8c 85 0f 00 00    	jl     13b4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1334>
     42f:	4d 8d 4a 08          	lea    r9,[r10+0x8]
     433:	48 8b f0             	mov    rsi,rax
     436:	4c 8b 36             	mov    r14,QWORD PTR [rsi]
     439:	4c 3b c9             	cmp    r9,rcx
     43c:	0f 83 86 08 00 00    	jae    cc8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xc48>
     442:	48 85 d2             	test   rdx,rdx
     445:	0f 85 d1 0c 00 00    	jne    111c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x109c>
     44b:	45 85 c0             	test   r8d,r8d
     44e:	0f 84 94 00 00 00    	je     4e8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x468>
     454:	c4 41 f9 7e d3       	vmovq  r11,xmm10
     459:	c4 c1 f9 7e e1       	vmovq  r9,xmm4
     45e:	4d 3b d9             	cmp    r11,r9
     461:	0f 84 81 00 00 00    	je     4e8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x468>
     467:	48 83 c0 08          	add    rax,0x8
     46b:	be 45 ff ff ff       	mov    esi,0xffffff45
     470:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     475:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     47a:	44 8b 4c 24 0c       	mov    r9d,DWORD PTR [rsp+0xc]
     47f:	44 89 4c 24 04       	mov    DWORD PTR [rsp+0x4],r9d
     484:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     48a:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
     48f:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     494:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     49a:	4c 8b 5c 24 28       	mov    r11,QWORD PTR [rsp+0x28]
     49f:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
     4a4:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
     4a9:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     4ae:	44 8b 5c 24 38       	mov    r11d,DWORD PTR [rsp+0x38]
     4b3:	44 89 5c 24 30       	mov    DWORD PTR [rsp+0x30],r11d
     4b8:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
     4bd:	4c 89 74 24 40       	mov    QWORD PTR [rsp+0x40],r14
     4c2:	c5 7a 11 44 24 34    	vmovss DWORD PTR [rsp+0x34],xmm8
     4c8:	48 89 44 24 48       	mov    QWORD PTR [rsp+0x48],rax
     4cd:	44 89 44 24 50       	mov    DWORD PTR [rsp+0x50],r8d
     4d2:	c5 fb 11 64 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm4
     4d8:	66 66 90             	data16 xchg ax,ax
     4db:	e8 80 95 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     4e0:	0f 1f 84 00 58 05 00 	nop    DWORD PTR [rax+rax*1+0x3000558]
     4e7:	03 
     4e8:	4c 8b 5e 08          	mov    r11,QWORD PTR [rsi+0x8]
     4ec:	4c 89 5c 24 50       	mov    QWORD PTR [rsp+0x50],r11
     4f1:	49 8d 6a 10          	lea    rbp,[r10+0x10]
     4f5:	48 83 c7 fd          	add    rdi,0xfffffffffffffffd
     4f9:	48 85 ff             	test   rdi,rdi
     4fc:	0f 8c 6a 0b 00 00    	jl     106c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xfec>
     502:	48 3b ef             	cmp    rbp,rdi
     505:	0f 83 39 08 00 00    	jae    d44 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xcc4>
     50b:	4c 8b e8             	mov    r13,rax
     50e:	49 83 e5 03          	and    r13,0x3
     512:	45 33 db             	xor    r11d,r11d
     515:	4d 3b eb             	cmp    r13,r11
     518:	bb ff ff ff ff       	mov    ebx,0xffffffff
     51d:	7c 06                	jl     525 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x4a5>
     51f:	0f 95 c3             	setne  bl
     522:	0f b6 db             	movzx  ebx,bl
     525:	4d 85 ed             	test   r13,r13
     528:	0f 85 66 0c 00 00    	jne    1194 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1114>
     52e:	45 85 c0             	test   r8d,r8d
     531:	0f 84 9d 00 00 00    	je     5d4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x554>
     537:	c4 41 f9 7e d3       	vmovq  r11,xmm10
     53c:	c4 c1 f9 7e e1       	vmovq  r9,xmm4
     541:	4d 3b d9             	cmp    r11,r9
     544:	0f 84 8a 00 00 00    	je     5d4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x554>
     54a:	48 83 c0 10          	add    rax,0x10
     54e:	be 45 ff ff ff       	mov    esi,0xffffff45
     553:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     558:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     55d:	44 8b 5c 24 0c       	mov    r11d,DWORD PTR [rsp+0xc]
     562:	44 89 5c 24 04       	mov    DWORD PTR [rsp+0x4],r11d
     567:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     56d:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
     572:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     577:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     57d:	4c 8b 5c 24 28       	mov    r11,QWORD PTR [rsp+0x28]
     582:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
     587:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
     58c:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     591:	44 8b 5c 24 38       	mov    r11d,DWORD PTR [rsp+0x38]
     596:	44 89 5c 24 30       	mov    DWORD PTR [rsp+0x30],r11d
     59b:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
     5a0:	4c 89 74 24 40       	mov    QWORD PTR [rsp+0x40],r14
     5a5:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     5aa:	4c 89 54 24 48       	mov    QWORD PTR [rsp+0x48],r10
     5af:	c5 7a 11 44 24 34    	vmovss DWORD PTR [rsp+0x34],xmm8
     5b5:	48 89 44 24 50       	mov    QWORD PTR [rsp+0x50],rax
     5ba:	44 89 44 24 58       	mov    DWORD PTR [rsp+0x58],r8d
     5bf:	4c 89 4c 24 60       	mov    QWORD PTR [rsp+0x60],r9
     5c4:	66 66 90             	data16 xchg ax,ax
     5c7:	e8 94 94 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     5cc:	0f 1f 84 00 44 06 00 	nop    DWORD PTR [rax+rax*1+0x4000644]
     5d3:	04 
     5d4:	44 8b 4e 10          	mov    r9d,DWORD PTR [rsi+0x10]
     5d8:	49 8d 6a 14          	lea    rbp,[r10+0x14]
     5dc:	48 3b ef             	cmp    rbp,rdi
     5df:	0f 83 9f 07 00 00    	jae    d84 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xd04>
     5e5:	4d 85 ed             	test   r13,r13
     5e8:	0f 85 e6 0b 00 00    	jne    11d4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1154>
     5ee:	45 85 c0             	test   r8d,r8d
     5f1:	0f 84 9d 00 00 00    	je     694 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x614>
     5f7:	c4 41 f9 7e d3       	vmovq  r11,xmm10
     5fc:	c4 e1 f9 7e e5       	vmovq  rbp,xmm4
     601:	4c 3b dd             	cmp    r11,rbp
     604:	0f 84 8a 00 00 00    	je     694 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x614>
     60a:	48 83 c0 14          	add    rax,0x14
     60e:	be 45 ff ff ff       	mov    esi,0xffffff45
     613:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     618:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     61d:	8b 4c 24 0c          	mov    ecx,DWORD PTR [rsp+0xc]
     621:	89 4c 24 04          	mov    DWORD PTR [rsp+0x4],ecx
     625:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     62b:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
     630:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     635:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     63b:	4c 8b 5c 24 28       	mov    r11,QWORD PTR [rsp+0x28]
     640:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
     645:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
     64a:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     64f:	8b 4c 24 38          	mov    ecx,DWORD PTR [rsp+0x38]
     653:	89 4c 24 30          	mov    DWORD PTR [rsp+0x30],ecx
     657:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
     65c:	4c 89 74 24 40       	mov    QWORD PTR [rsp+0x40],r14
     661:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     666:	4c 89 54 24 48       	mov    QWORD PTR [rsp+0x48],r10
     66b:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
     670:	c5 7a 11 44 24 50    	vmovss DWORD PTR [rsp+0x50],xmm8
     676:	48 89 44 24 58       	mov    QWORD PTR [rsp+0x58],rax
     67b:	44 89 44 24 54       	mov    DWORD PTR [rsp+0x54],r8d
     680:	c5 fb 11 64 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm4
     686:	90                   	nop
     687:	e8 d4 93 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     68c:	0f 1f 84 00 04 07 00 	nop    DWORD PTR [rax+rax*1+0x5000704]
     693:	05 
     694:	44 8b 5e 14          	mov    r11d,DWORD PTR [rsi+0x14]
     698:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
     69d:	49 8d 6a 18          	lea    rbp,[r10+0x18]
     6a1:	48 3b ef             	cmp    rbp,rdi
     6a4:	0f 83 1e 07 00 00    	jae    dc8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xd48>
     6aa:	4d 85 ed             	test   r13,r13
     6ad:	0f 85 65 0b 00 00    	jne    1218 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1198>
     6b3:	45 85 c0             	test   r8d,r8d
     6b6:	0f 84 a8 00 00 00    	je     764 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x6e4>
     6bc:	c4 41 f9 7e d3       	vmovq  r11,xmm10
     6c1:	c4 e1 f9 7e e5       	vmovq  rbp,xmm4
     6c6:	4c 3b dd             	cmp    r11,rbp
     6c9:	0f 84 95 00 00 00    	je     764 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x6e4>
     6cf:	48 83 c0 18          	add    rax,0x18
     6d3:	be 45 ff ff ff       	mov    esi,0xffffff45
     6d8:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     6dd:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     6e2:	44 8b 5c 24 0c       	mov    r11d,DWORD PTR [rsp+0xc]
     6e7:	44 89 5c 24 04       	mov    DWORD PTR [rsp+0x4],r11d
     6ec:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     6f2:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
     6f7:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     6fc:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     702:	4c 8b 5c 24 28       	mov    r11,QWORD PTR [rsp+0x28]
     707:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
     70c:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
     711:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     716:	8b 4c 24 38          	mov    ecx,DWORD PTR [rsp+0x38]
     71a:	89 4c 24 30          	mov    DWORD PTR [rsp+0x30],ecx
     71e:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
     723:	4c 89 74 24 40       	mov    QWORD PTR [rsp+0x40],r14
     728:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     72d:	4c 89 54 24 48       	mov    QWORD PTR [rsp+0x48],r10
     732:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
     737:	44 8b 5c 24 58       	mov    r11d,DWORD PTR [rsp+0x58]
     73c:	44 89 5c 24 50       	mov    DWORD PTR [rsp+0x50],r11d
     741:	c5 7a 11 44 24 54    	vmovss DWORD PTR [rsp+0x54],xmm8
     747:	48 89 44 24 58       	mov    QWORD PTR [rsp+0x58],rax
     74c:	44 89 44 24 60       	mov    DWORD PTR [rsp+0x60],r8d
     751:	c5 fb 11 64 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm4
     757:	e8 04 93 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     75c:	0f 1f 84 00 d4 07 00 	nop    DWORD PTR [rax+rax*1+0x60007d4]
     763:	06 
     764:	44 8b 5e 18          	mov    r11d,DWORD PTR [rsi+0x18]
     768:	49 8d 6a 1c          	lea    rbp,[r10+0x1c]
     76c:	48 3b ef             	cmp    rbp,rdi
     76f:	0f 83 9b 06 00 00    	jae    e10 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xd90>
     775:	4d 85 ed             	test   r13,r13
     778:	0f 85 de 0a 00 00    	jne    125c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x11dc>
     77e:	45 85 c0             	test   r8d,r8d
     781:	0f 84 ad 00 00 00    	je     834 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x7b4>
     787:	c4 61 f9 7e d3       	vmovq  rbx,xmm10
     78c:	c4 e1 f9 7e e7       	vmovq  rdi,xmm4
     791:	48 3b df             	cmp    rbx,rdi
     794:	0f 84 9a 00 00 00    	je     834 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x7b4>
     79a:	48 83 c0 1c          	add    rax,0x1c
     79e:	be 45 ff ff ff       	mov    esi,0xffffff45
     7a3:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     7a8:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     7ad:	8b 5c 24 0c          	mov    ebx,DWORD PTR [rsp+0xc]
     7b1:	89 5c 24 04          	mov    DWORD PTR [rsp+0x4],ebx
     7b5:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     7bb:	48 8b 4c 24 18       	mov    rcx,QWORD PTR [rsp+0x18]
     7c0:	48 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],rcx
     7c5:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     7cb:	48 8b 4c 24 28       	mov    rcx,QWORD PTR [rsp+0x28]
     7d0:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
     7d5:	48 8b 4c 24 30       	mov    rcx,QWORD PTR [rsp+0x30]
     7da:	48 89 4c 24 28       	mov    QWORD PTR [rsp+0x28],rcx
     7df:	8b 4c 24 38          	mov    ecx,DWORD PTR [rsp+0x38]
     7e3:	89 4c 24 30          	mov    DWORD PTR [rsp+0x30],ecx
     7e7:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
     7ec:	4c 89 74 24 40       	mov    QWORD PTR [rsp+0x40],r14
     7f1:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     7f6:	4c 89 54 24 48       	mov    QWORD PTR [rsp+0x48],r10
     7fb:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
     800:	44 8b 4c 24 58       	mov    r9d,DWORD PTR [rsp+0x58]
     805:	44 89 4c 24 50       	mov    DWORD PTR [rsp+0x50],r9d
     80a:	44 89 5c 24 54       	mov    DWORD PTR [rsp+0x54],r11d
     80f:	c5 7a 11 44 24 58    	vmovss DWORD PTR [rsp+0x58],xmm8
     815:	48 89 44 24 60       	mov    QWORD PTR [rsp+0x60],rax
     81a:	44 89 44 24 5c       	mov    DWORD PTR [rsp+0x5c],r8d
     81f:	48 89 7c 24 68       	mov    QWORD PTR [rsp+0x68],rdi
     824:	66 66 90             	data16 xchg ax,ax
     827:	e8 34 92 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     82c:	0f 1f 84 00 a4 08 00 	nop    DWORD PTR [rax+rax*1+0x70008a4]
     833:	07 
     834:	8b 5e 1c             	mov    ebx,DWORD PTR [rsi+0x1c]
     837:	41 83 fb 08          	cmp    r11d,0x8
     83b:	0f 8c 63 0a 00 00    	jl     12a4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1224>
     841:	49 8d 7a 20          	lea    rdi,[r10+0x20]
     845:	48 3b f9             	cmp    rdi,rcx
     848:	0f 83 0e 06 00 00    	jae    e5c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xddc>
     84e:	48 85 d2             	test   rdx,rdx
     851:	0f 85 c5 0a 00 00    	jne    131c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x129c>
     857:	45 85 c0             	test   r8d,r8d
     85a:	0f 84 b4 00 00 00    	je     914 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x894>
     860:	c4 61 f9 7e d2       	vmovq  rdx,xmm10
     865:	c4 e1 f9 7e e5       	vmovq  rbp,xmm4
     86a:	48 3b d5             	cmp    rdx,rbp
     86d:	0f 84 a1 00 00 00    	je     914 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x894>
     873:	48 83 c0 20          	add    rax,0x20
     877:	be 45 ff ff ff       	mov    esi,0xffffff45
     87c:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     881:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     886:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
     88b:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
     890:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     896:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     89b:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     8a0:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     8a6:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     8ab:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     8b0:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     8b5:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
     8ba:	8b 4c 24 38          	mov    ecx,DWORD PTR [rsp+0x38]
     8be:	89 4c 24 30          	mov    DWORD PTR [rsp+0x30],ecx
     8c2:	4c 89 74 24 38       	mov    QWORD PTR [rsp+0x38],r14
     8c7:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     8cc:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     8d1:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
     8d6:	44 8b 54 24 58       	mov    r10d,DWORD PTR [rsp+0x58]
     8db:	44 89 54 24 48       	mov    DWORD PTR [rsp+0x48],r10d
     8e0:	44 89 5c 24 4c       	mov    DWORD PTR [rsp+0x4c],r11d
     8e5:	89 5c 24 50          	mov    DWORD PTR [rsp+0x50],ebx
     8e9:	48 89 7c 24 58       	mov    QWORD PTR [rsp+0x58],rdi
     8ee:	c5 7a 11 44 24 54    	vmovss DWORD PTR [rsp+0x54],xmm8
     8f4:	48 89 44 24 60       	mov    QWORD PTR [rsp+0x60],rax
     8f9:	44 89 44 24 68       	mov    DWORD PTR [rsp+0x68],r8d
     8fe:	c5 fb 11 64 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm4
     904:	66 66 90             	data16 xchg ax,ax
     907:	e8 54 91 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     90c:	0f 1f 84 00 84 09 00 	nop    DWORD PTR [rax+rax*1+0x8000984]
     913:	08 
     914:	48 8b 7e 20          	mov    rdi,QWORD PTR [rsi+0x20]
     918:	49 63 f3             	movsxd rsi,r11d
     91b:	4a 8d 14 16          	lea    rdx,[rsi+r10*1]
     91f:	48 8d 42 18          	lea    rax,[rdx+0x18]
     923:	48 3b c1             	cmp    rax,rcx
     926:	0f 83 cc 05 00 00    	jae    ef8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xe78>
     92c:	48 03 54 24 10       	add    rdx,QWORD PTR [rsp+0x10]
     931:	45 85 c0             	test   r8d,r8d
     934:	0f 84 06 f9 ff ff    	je     240 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1c0>
     93a:	c4 41 f9 7e d2       	vmovq  r10,xmm10
     93f:	c4 e1 f9 7e e1       	vmovq  rcx,xmm4
     944:	4c 3b d1             	cmp    r10,rcx
     947:	0f 84 f3 f8 ff ff    	je     240 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1c0>
     94d:	48 83 c2 18          	add    rdx,0x18
     951:	be 45 ff ff ff       	mov    esi,0xffffff45
     956:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     95b:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     960:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
     965:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
     96a:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     970:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     975:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     97a:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
     980:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     985:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     98a:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     98f:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
     994:	8b 4c 24 38          	mov    ecx,DWORD PTR [rsp+0x38]
     998:	89 4c 24 30          	mov    DWORD PTR [rsp+0x30],ecx
     99c:	4c 89 74 24 38       	mov    QWORD PTR [rsp+0x38],r14
     9a1:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     9a6:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     9ab:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
     9b0:	44 8b 54 24 58       	mov    r10d,DWORD PTR [rsp+0x58]
     9b5:	44 89 54 24 48       	mov    DWORD PTR [rsp+0x48],r10d
     9ba:	44 89 5c 24 4c       	mov    DWORD PTR [rsp+0x4c],r11d
     9bf:	89 5c 24 50          	mov    DWORD PTR [rsp+0x50],ebx
     9c3:	48 89 7c 24 58       	mov    QWORD PTR [rsp+0x58],rdi
     9c8:	c5 7a 11 44 24 54    	vmovss DWORD PTR [rsp+0x54],xmm8
     9ce:	48 89 54 24 60       	mov    QWORD PTR [rsp+0x60],rdx
     9d3:	44 89 44 24 68       	mov    DWORD PTR [rsp+0x68],r8d
     9d8:	c5 fb 11 64 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm4
     9de:	90                   	nop
     9df:	e8 7c 90 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     9e4:	0f 1f 84 00 5c 0a 00 	nop    DWORD PTR [rax+rax*1+0x9000a5c]
     9eb:	09 
     9ec:	c4 e1 f9 7e c9       	vmovq  rcx,xmm1
     9f1:	48 ff 41 20          	inc    QWORD PTR [rcx+0x20]
     9f5:	e9 a5 f8 ff ff       	jmp    29f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x21f>
     9fa:	c5 f9 7e d2          	vmovd  edx,xmm2
     9fe:	c4 e1 f9 7e d9       	vmovq  rcx,xmm3
     a03:	c4 c1 f9 7e e3       	vmovq  r11,xmm4
     a08:	c4 c1 f9 7e c2       	vmovq  r10,xmm0
     a0d:	45 8b 4a 34          	mov    r9d,DWORD PTR [r10+0x34]
     a11:	48 63 da             	movsxd rbx,edx
     a14:	48 c1 e3 07          	shl    rbx,0x7
     a18:	4c 8d 83 08 02 00 00 	lea    r8,[rbx+0x208]
     a1f:	41 8b 79 08          	mov    edi,DWORD PTR [r9+0x8]
     a23:	81 ff 30 e8 00 01    	cmp    edi,0x100e830
     a29:	0f 85 6d 0f 00 00    	jne    199c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x191c>
     a2f:	45 0f b6 51 0c       	movzx  r10d,BYTE PTR [r9+0xc]
     a34:	45 85 d2             	test   r10d,r10d
     a37:	0f 85 6b 0b 00 00    	jne    15a8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1528>
     a3d:	49 03 49 10          	add    rcx,QWORD PTR [r9+0x10]
     a41:	48 85 c9             	test   rcx,rcx
     a44:	0f 8c 82 0a 00 00    	jl     14cc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x144c>
     a4a:	4c 3b c1             	cmp    r8,rcx
     a4d:	0f 83 49 0a 00 00    	jae    149c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x141c>
     a53:	4d 8b 51 20          	mov    r10,QWORD PTR [r9+0x20]
     a57:	49 8b ca             	mov    rcx,r10
     a5a:	48 83 e1 07          	and    rcx,0x7
     a5e:	0f 85 d8 0a 00 00    	jne    153c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x14bc>
     a64:	45 8b 49 18          	mov    r9d,DWORD PTR [r9+0x18]
     a68:	49 03 da             	add    rbx,r10
     a6b:	48 8d 8b 08 02 00 00 	lea    rcx,[rbx+0x208]
     a72:	45 8b 41 18          	mov    r8d,DWORD PTR [r9+0x18]
     a76:	45 85 c0             	test   r8d,r8d
     a79:	74 35                	je     ab0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xa30>
     a7b:	4d 8b d0             	mov    r10,r8
     a7e:	4d 3b d3             	cmp    r10,r11
     a81:	74 2d                	je     ab0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xa30>
     a83:	be 45 ff ff ff       	mov    esi,0xffffff45
     a88:	44 89 0c 24          	mov    DWORD PTR [rsp],r9d
     a8c:	48 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],rcx
     a91:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
     a96:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
     a9b:	4c 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],r11
     aa0:	66 66 90             	data16 xchg ax,ax
     aa3:	e8 b8 8f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     aa8:	0f 1f 84 00 20 0b 00 	nop    DWORD PTR [rax+rax*1+0xa000b20]
     aaf:	0a 
     ab0:	45 8b 51 0c          	mov    r10d,DWORD PTR [r9+0xc]
     ab4:	45 85 d2             	test   r10d,r10d
     ab7:	0f 8c 1b 0b 00 00    	jl     15d8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1558>
     abd:	4c 8b d3             	mov    r10,rbx
     ac0:	49 89 82 08 02 00 00 	mov    QWORD PTR [r10+0x208],rax
     ac7:	48 81 c4 b0 00 00 00 	add    rsp,0xb0
     ace:	5d                   	pop    rbp
     acf:	49 3b 67 28          	cmp    rsp,QWORD PTR [r15+0x28]
     ad3:	0f 87 ef 10 00 00    	ja     1bc8 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1b48>
     ad9:	c3                   	ret
     ada:	c5 f9 7e d2          	vmovd  edx,xmm2
     ade:	c4 e1 f9 7e d9       	vmovq  rcx,xmm3
     ae3:	c4 c1 f9 7e e3       	vmovq  r11,xmm4
     ae8:	e9 1b ff ff ff       	jmp    a08 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x988>
     aed:	45 33 d2             	xor    r10d,r10d
     af0:	48 c7 c1 f9 ff ff ff 	mov    rcx,0xfffffffffffffff9
     af7:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
     afe:	00 00 
     b00:	c4 c1 f9 7e c1       	vmovq  r9,xmm0
     b05:	45 8b 49 34          	mov    r9d,DWORD PTR [r9+0x34]
     b09:	41 8b 59 08          	mov    ebx,DWORD PTR [r9+0x8]
     b0d:	81 fb 30 e8 00 01    	cmp    ebx,0x100e830
     b13:	0f 85 27 0e 00 00    	jne    1940 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x18c0>
     b19:	48 c7 c5 fd ff ff ff 	mov    rbp,0xfffffffffffffffd
     b20:	49 03 69 10          	add    rbp,QWORD PTR [r9+0x10]
     b24:	48 85 ed             	test   rbp,rbp
     b27:	0f 8c d3 0a 00 00    	jl     1600 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1580>
     b2d:	48 81 fd 80 01 00 00 	cmp    rbp,0x180
     b34:	0f 86 06 0b 00 00    	jbe    1640 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x15c0>
     b3a:	49 8b 59 20          	mov    rbx,QWORD PTR [r9+0x20]
     b3e:	48 8b fb             	mov    rdi,rbx
     b41:	48 83 e7 03          	and    rdi,0x3
     b45:	0f 85 e1 0b 00 00    	jne    172c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x16ac>
     b4b:	45 8b 49 18          	mov    r9d,DWORD PTR [r9+0x18]
     b4f:	41 8b 79 18          	mov    edi,DWORD PTR [r9+0x18]
     b53:	85 ff                	test   edi,edi
     b55:	74 1b                	je     b72 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xaf2>
     b57:	44 8b ef             	mov    r13d,edi
     b5a:	41 8b f9             	mov    edi,r9d
     b5d:	4c 8b cb             	mov    r9,rbx
     b60:	49 8b dd             	mov    rbx,r13
     b63:	49 3b db             	cmp    rbx,r11
     b66:	0f 85 08 0d 00 00    	jne    1874 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x17f4>
     b6c:	49 8b d9             	mov    rbx,r9
     b6f:	44 8b cf             	mov    r9d,edi
     b72:	41 8b 79 0c          	mov    edi,DWORD PTR [r9+0xc]
     b76:	85 ff                	test   edi,edi
     b78:	0f 8c 4e 0c 00 00    	jl     17cc <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x174c>
     b7e:	4c 8b cb             	mov    r9,rbx
     b81:	41 8b a9 80 01 00 00 	mov    ebp,DWORD PTR [r9+0x180]
     b88:	85 ed                	test   ebp,ebp
     b8a:	0f 85 7c 0c 00 00    	jne    180c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x178c>
     b90:	c4 c1 f9 7e c1       	vmovq  r9,xmm0
     b95:	41 8b 69 3c          	mov    ebp,DWORD PTR [r9+0x3c]
     b99:	8b 5d 08             	mov    ebx,DWORD PTR [rbp+0x8]
     b9c:	81 fb 00 1a 04 01    	cmp    ebx,0x1041a00
     ba2:	0f 85 d8 0a 00 00    	jne    1680 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1600>
     ba8:	f3 90                	pause
     baa:	41 8b 69 34          	mov    ebp,DWORD PTR [r9+0x34]
     bae:	41 ff c2             	inc    r10d
     bb1:	44 8b 4d 08          	mov    r9d,DWORD PTR [rbp+0x8]
     bb5:	41 81 f9 30 e8 00 01 	cmp    r9d,0x100e830
     bbc:	0f 85 ae 0d 00 00    	jne    1970 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x18f0>
     bc2:	4c 8b cd             	mov    r9,rbp
     bc5:	48 c7 c5 f9 ff ff ff 	mov    rbp,0xfffffffffffffff9
     bcc:	49 03 69 10          	add    rbp,QWORD PTR [r9+0x10]
     bd0:	48 85 ed             	test   rbp,rbp
     bd3:	0f 8c d3 0a 00 00    	jl     16ac <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x162c>
     bd9:	48 81 fd 00 01 00 00 	cmp    rbp,0x100
     be0:	0f 86 06 0b 00 00    	jbe    16ec <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x166c>
     be6:	49 8b 59 20          	mov    rbx,QWORD PTR [r9+0x20]
     bea:	48 8b fb             	mov    rdi,rbx
     bed:	48 83 e7 07          	and    rdi,0x7
     bf1:	0f 85 85 0b 00 00    	jne    177c <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x16fc>
     bf7:	45 8b 49 18          	mov    r9d,DWORD PTR [r9+0x18]
     bfb:	41 8b 71 18          	mov    esi,DWORD PTR [r9+0x18]
     bff:	85 f6                	test   esi,esi
     c01:	74 1b                	je     c1e <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xb9e>
     c03:	44 8b ee             	mov    r13d,esi
     c06:	41 8b f9             	mov    edi,r9d
     c09:	4c 8b cb             	mov    r9,rbx
     c0c:	48 8b de             	mov    rbx,rsi
     c0f:	49 3b db             	cmp    rbx,r11
     c12:	0f 85 ac 0c 00 00    	jne    18c4 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1844>
     c18:	49 8b d9             	mov    rbx,r9
     c1b:	44 8b cf             	mov    r9d,edi
     c1e:	41 8b 79 0c          	mov    edi,DWORD PTR [r9+0xc]
     c22:	85 ff                	test   edi,edi
     c24:	0f 8c 0a 0c 00 00    	jl     1834 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x17b4>
     c2a:	4c 8b cb             	mov    r9,rbx
     c2d:	49 8b a9 00 01 00 00 	mov    rbp,QWORD PTR [r9+0x100]
     c34:	4d 8b 6f 30          	mov    r13,QWORD PTR [r15+0x30]
     c38:	48 8b 7c 24 30       	mov    rdi,QWORD PTR [rsp+0x30]
     c3d:	41 85 45 00          	test   DWORD PTR [r13+0x0],eax
     c41:	48 3b fd             	cmp    rdi,rbp
     c44:	0f 8d b6 fe ff ff    	jge    b00 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xa80>
     c4a:	e9 40 f5 ff ff       	jmp    18f <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x10f>
     c4f:	48 8b 44 24 30       	mov    rax,QWORD PTR [rsp+0x30]
     c54:	e9 af fd ff ff       	jmp    a08 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x988>
     c59:	be e4 ff ff ff       	mov    esi,0xffffffe4
     c5e:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     c63:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     c68:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
     c6d:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
     c72:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     c78:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     c7d:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     c82:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     c87:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     c8c:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     c91:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
     c96:	44 8b 44 24 38       	mov    r8d,DWORD PTR [rsp+0x38]
     c9b:	44 89 44 24 30       	mov    DWORD PTR [rsp+0x30],r8d
     ca0:	4c 89 5c 24 40       	mov    QWORD PTR [rsp+0x40],r11
     ca5:	c5 fb 11 7c 24 48    	vmovsd QWORD PTR [rsp+0x48],xmm7
     cab:	c5 fb 11 7c 24 50    	vmovsd QWORD PTR [rsp+0x50],xmm7
     cb1:	4c 89 5c 24 58       	mov    QWORD PTR [rsp+0x58],r11
     cb6:	48 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],rcx
     cbb:	e8 a0 8d 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     cc0:	0f 1f 84 00 38 0d 00 	nop    DWORD PTR [rax+rax*1+0xc000d38]
     cc7:	0c 
     cc8:	be e4 ff ff ff       	mov    esi,0xffffffe4
     ccd:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     cd2:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     cd7:	44 8b 5c 24 0c       	mov    r11d,DWORD PTR [rsp+0xc]
     cdc:	44 89 5c 24 04       	mov    DWORD PTR [rsp+0x4],r11d
     ce1:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     ce7:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
     cec:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     cf1:	4c 8b 5c 24 28       	mov    r11,QWORD PTR [rsp+0x28]
     cf6:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
     cfb:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
     d00:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     d05:	44 8b 44 24 38       	mov    r8d,DWORD PTR [rsp+0x38]
     d0a:	44 89 44 24 30       	mov    DWORD PTR [rsp+0x30],r8d
     d0f:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
     d14:	4c 89 74 24 40       	mov    QWORD PTR [rsp+0x40],r14
     d19:	c5 fb 11 7c 24 50    	vmovsd QWORD PTR [rsp+0x50],xmm7
     d1f:	c5 fb 11 7c 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm7
     d25:	4c 89 4c 24 60       	mov    QWORD PTR [rsp+0x60],r9
     d2a:	4c 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],r9
     d2f:	48 89 4c 24 70       	mov    QWORD PTR [rsp+0x70],rcx
     d34:	66 66 90             	data16 xchg ax,ax
     d37:	e8 24 8d 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     d3c:	0f 1f 84 00 b4 0d 00 	nop    DWORD PTR [rax+rax*1+0xd000db4]
     d43:	0d 
     d44:	be e4 ff ff ff       	mov    esi,0xffffffe4
     d49:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
     d4e:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
     d54:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
     d5a:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     d5f:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
     d64:	c5 fb 11 7c 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm7
     d6a:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
     d70:	48 89 7c 24 78       	mov    QWORD PTR [rsp+0x78],rdi
     d75:	66 90                	xchg   ax,ax
     d77:	e8 e4 8c 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     d7c:	0f 1f 84 00 f4 0d 00 	nop    DWORD PTR [rax+rax*1+0xe000df4]
     d83:	0e 
     d84:	be e4 ff ff ff       	mov    esi,0xffffffe4
     d89:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
     d8e:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
     d94:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
     d9a:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     d9f:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
     da4:	44 89 4c 24 3c       	mov    DWORD PTR [rsp+0x3c],r9d
     da9:	c5 fb 11 7c 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm7
     daf:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
     db5:	48 89 7c 24 78       	mov    QWORD PTR [rsp+0x78],rdi
     dba:	90                   	nop
     dbb:	e8 a0 8c 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     dc0:	0f 1f 84 00 38 0e 00 	nop    DWORD PTR [rax+rax*1+0xf000e38]
     dc7:	0f 
     dc8:	be e4 ff ff ff       	mov    esi,0xffffffe4
     dcd:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
     dd2:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
     dd8:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
     dde:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     de3:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
     de8:	44 89 4c 24 3c       	mov    DWORD PTR [rsp+0x3c],r9d
     ded:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
     df3:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
     df9:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
     e00:	00 
     e01:	66 90                	xchg   ax,ax
     e03:	e8 58 8c 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     e08:	0f 1f 84 00 80 0e 00 	nop    DWORD PTR [rax+rax*1+0x10000e80]
     e0f:	10 
     e10:	be e4 ff ff ff       	mov    esi,0xffffffe4
     e15:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
     e1a:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
     e20:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
     e26:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     e2b:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
     e30:	44 89 4c 24 3c       	mov    DWORD PTR [rsp+0x3c],r9d
     e35:	44 89 5c 24 5c       	mov    DWORD PTR [rsp+0x5c],r11d
     e3a:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
     e40:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
     e46:	48 89 bc 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rdi
     e4d:	00 
     e4e:	90                   	nop
     e4f:	e8 0c 8c 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     e54:	0f 1f 84 00 cc 0e 00 	nop    DWORD PTR [rax+rax*1+0x11000ecc]
     e5b:	11 
     e5c:	be e4 ff ff ff       	mov    esi,0xffffffe4
     e61:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     e66:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     e6b:	44 8b 44 24 0c       	mov    r8d,DWORD PTR [rsp+0xc]
     e70:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
     e75:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     e7b:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     e80:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     e85:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     e8a:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     e8f:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     e94:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
     e99:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
     e9e:	44 89 54 24 30       	mov    DWORD PTR [rsp+0x30],r10d
     ea3:	4c 89 74 24 38       	mov    QWORD PTR [rsp+0x38],r14
     ea8:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     ead:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     eb2:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
     eb7:	44 8b 54 24 58       	mov    r10d,DWORD PTR [rsp+0x58]
     ebc:	44 89 54 24 48       	mov    DWORD PTR [rsp+0x48],r10d
     ec1:	44 89 5c 24 4c       	mov    DWORD PTR [rsp+0x4c],r11d
     ec6:	89 5c 24 50          	mov    DWORD PTR [rsp+0x50],ebx
     eca:	48 89 7c 24 60       	mov    QWORD PTR [rsp+0x60],rdi
     ecf:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
     ed5:	c5 fb 11 7c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm7
     edb:	48 89 7c 24 78       	mov    QWORD PTR [rsp+0x78],rdi
     ee0:	48 89 8c 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rcx
     ee7:	00 
     ee8:	66 66 90             	data16 xchg ax,ax
     eeb:	e8 70 8b 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     ef0:	0f 1f 84 00 68 0f 00 	nop    DWORD PTR [rax+rax*1+0x12000f68]
     ef7:	12 
     ef8:	be e4 ff ff ff       	mov    esi,0xffffffe4
     efd:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     f02:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     f07:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
     f0c:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
     f11:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     f17:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     f1c:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     f21:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     f26:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     f2b:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     f30:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
     f35:	44 8b 44 24 38       	mov    r8d,DWORD PTR [rsp+0x38]
     f3a:	44 89 44 24 30       	mov    DWORD PTR [rsp+0x30],r8d
     f3f:	4c 89 74 24 38       	mov    QWORD PTR [rsp+0x38],r14
     f44:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
     f49:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     f4e:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
     f53:	44 8b 44 24 58       	mov    r8d,DWORD PTR [rsp+0x58]
     f58:	44 89 44 24 48       	mov    DWORD PTR [rsp+0x48],r8d
     f5d:	44 89 5c 24 4c       	mov    DWORD PTR [rsp+0x4c],r11d
     f62:	89 5c 24 50          	mov    DWORD PTR [rsp+0x50],ebx
     f66:	48 89 7c 24 58       	mov    QWORD PTR [rsp+0x58],rdi
     f6b:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
     f71:	c5 fb 11 7c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm7
     f77:	48 89 44 24 78       	mov    QWORD PTR [rsp+0x78],rax
     f7c:	48 89 84 24 80 00 00 	mov    QWORD PTR [rsp+0x80],rax
     f83:	00 
     f84:	48 89 8c 24 88 00 00 	mov    QWORD PTR [rsp+0x88],rcx
     f8b:	00 
     f8c:	66 66 90             	data16 xchg ax,ax
     f8f:	e8 cc 8a 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     f94:	0f 1f 84 00 0c 10 00 	nop    DWORD PTR [rax+rax*1+0x1300100c]
     f9b:	13 
     f9c:	be de ff ff ff       	mov    esi,0xffffffde
     fa1:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
     fa6:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
     fab:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
     fb0:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
     fb5:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
     fbb:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     fc0:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
     fc5:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     fca:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     fcf:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     fd4:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
     fd9:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
     fde:	44 89 54 24 1c       	mov    DWORD PTR [rsp+0x1c],r10d
     fe3:	c5 fa 11 74 24 38    	vmovss DWORD PTR [rsp+0x38],xmm6
     fe9:	4c 89 5c 24 40       	mov    QWORD PTR [rsp+0x40],r11
     fee:	90                   	nop
     fef:	e8 6c 8a 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
     ff4:	0f 1f 84 00 6c 10 00 	nop    DWORD PTR [rax+rax*1+0x1400106c]
     ffb:	14 
     ffc:	be cc ff ff ff       	mov    esi,0xffffffcc
    1001:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1006:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
    100b:	44 8b 44 24 0c       	mov    r8d,DWORD PTR [rsp+0xc]
    1010:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1015:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
    101b:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    1020:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1025:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    102a:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    102f:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    1034:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
    1039:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
    103e:	44 89 54 24 30       	mov    DWORD PTR [rsp+0x30],r10d
    1043:	4c 89 5c 24 40       	mov    QWORD PTR [rsp+0x40],r11
    1048:	c5 fb 11 7c 24 48    	vmovsd QWORD PTR [rsp+0x48],xmm7
    104e:	c5 fb 11 7c 24 50    	vmovsd QWORD PTR [rsp+0x50],xmm7
    1054:	4c 89 5c 24 58       	mov    QWORD PTR [rsp+0x58],r11
    1059:	48 89 4c 24 68       	mov    QWORD PTR [rsp+0x68],rcx
    105e:	90                   	nop
    105f:	e8 fc 89 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1064:	0f 1f 84 00 dc 10 00 	nop    DWORD PTR [rax+rax*1+0x150010dc]
    106b:	15 
    106c:	be cc ff ff ff       	mov    esi,0xffffffcc
    1071:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    1076:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
    107c:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1082:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    1087:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
    108c:	c5 fb 11 7c 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm7
    1092:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
    1098:	48 89 7c 24 78       	mov    QWORD PTR [rsp+0x78],rdi
    109d:	66 90                	xchg   ax,ax
    109f:	e8 bc 89 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    10a4:	0f 1f 84 00 1c 11 00 	nop    DWORD PTR [rax+rax*1+0x1600111c]
    10ab:	16 
    10ac:	be 45 ff ff ff       	mov    esi,0xffffff45
    10b1:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    10b6:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
    10bb:	44 8b 4c 24 0c       	mov    r9d,DWORD PTR [rsp+0xc]
    10c0:	44 89 4c 24 04       	mov    DWORD PTR [rsp+0x4],r9d
    10c5:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
    10cb:	4c 8b 44 24 18       	mov    r8,QWORD PTR [rsp+0x18]
    10d0:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    10d5:	4c 8b 44 24 28       	mov    r8,QWORD PTR [rsp+0x28]
    10da:	4c 89 44 24 20       	mov    QWORD PTR [rsp+0x20],r8
    10df:	4c 8b 44 24 30       	mov    r8,QWORD PTR [rsp+0x30]
    10e4:	4c 89 44 24 28       	mov    QWORD PTR [rsp+0x28],r8
    10e9:	44 8b 44 24 38       	mov    r8d,DWORD PTR [rsp+0x38]
    10ee:	44 89 44 24 30       	mov    DWORD PTR [rsp+0x30],r8d
    10f3:	4c 89 5c 24 40       	mov    QWORD PTR [rsp+0x40],r11
    10f8:	c5 fb 11 7c 24 48    	vmovsd QWORD PTR [rsp+0x48],xmm7
    10fe:	c5 fb 11 7c 24 50    	vmovsd QWORD PTR [rsp+0x50],xmm7
    1104:	4c 89 54 24 58       	mov    QWORD PTR [rsp+0x58],r10
    1109:	c5 7a 11 4c 24 34    	vmovss DWORD PTR [rsp+0x34],xmm9
    110f:	e8 4c 89 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1114:	0f 1f 84 00 8c 11 00 	nop    DWORD PTR [rax+rax*1+0x1700118c]
    111b:	17 
    111c:	be 45 ff ff ff       	mov    esi,0xffffff45
    1121:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1126:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
    112b:	44 8b 44 24 0c       	mov    r8d,DWORD PTR [rsp+0xc]
    1130:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1135:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
    113b:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
    1140:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
    1145:	4c 8b 5c 24 28       	mov    r11,QWORD PTR [rsp+0x28]
    114a:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    114f:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
    1154:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
    1159:	44 8b 5c 24 38       	mov    r11d,DWORD PTR [rsp+0x38]
    115e:	44 89 5c 24 30       	mov    DWORD PTR [rsp+0x30],r11d
    1163:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
    1168:	4c 89 74 24 40       	mov    QWORD PTR [rsp+0x40],r14
    116d:	c5 fb 11 7c 24 50    	vmovsd QWORD PTR [rsp+0x50],xmm7
    1173:	c5 fb 11 7c 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm7
    1179:	4c 89 4c 24 60       	mov    QWORD PTR [rsp+0x60],r9
    117e:	c5 7a 11 4c 24 34    	vmovss DWORD PTR [rsp+0x34],xmm9
    1184:	66 66 90             	data16 xchg ax,ax
    1187:	e8 d4 88 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    118c:	0f 1f 84 00 04 12 00 	nop    DWORD PTR [rax+rax*1+0x18001204]
    1193:	18 
    1194:	be 45 ff ff ff       	mov    esi,0xffffff45
    1199:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    119e:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
    11a4:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    11aa:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    11af:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
    11b4:	c5 fb 11 7c 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm7
    11ba:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
    11c0:	89 5c 24 3c          	mov    DWORD PTR [rsp+0x3c],ebx
    11c4:	66 66 90             	data16 xchg ax,ax
    11c7:	e8 94 88 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    11cc:	0f 1f 84 00 44 12 00 	nop    DWORD PTR [rax+rax*1+0x19001244]
    11d3:	19 
    11d4:	be 45 ff ff ff       	mov    esi,0xffffff45
    11d9:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    11de:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
    11e4:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    11ea:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    11ef:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
    11f4:	44 89 4c 24 3c       	mov    DWORD PTR [rsp+0x3c],r9d
    11f9:	c5 fb 11 7c 24 58    	vmovsd QWORD PTR [rsp+0x58],xmm7
    11ff:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
    1205:	89 5c 24 70          	mov    DWORD PTR [rsp+0x70],ebx
    1209:	66 90                	xchg   ax,ax
    120b:	e8 50 88 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1210:	0f 1f 84 00 88 12 00 	nop    DWORD PTR [rax+rax*1+0x1a001288]
    1217:	1a 
    1218:	be 45 ff ff ff       	mov    esi,0xffffff45
    121d:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    1222:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
    1228:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    122e:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    1233:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
    1238:	44 89 4c 24 3c       	mov    DWORD PTR [rsp+0x3c],r9d
    123d:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
    1243:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1249:	89 5c 24 5c          	mov    DWORD PTR [rsp+0x5c],ebx
    124d:	66 90                	xchg   ax,ax
    124f:	e8 0c 88 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1254:	0f 1f 84 00 cc 12 00 	nop    DWORD PTR [rax+rax*1+0x1b0012cc]
    125b:	1b 
    125c:	be 45 ff ff ff       	mov    esi,0xffffff45
    1261:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    1266:	c5 fa 11 54 24 08    	vmovss DWORD PTR [rsp+0x8],xmm2
    126c:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1272:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    1277:	4c 89 74 24 48       	mov    QWORD PTR [rsp+0x48],r14
    127c:	44 89 4c 24 3c       	mov    DWORD PTR [rsp+0x3c],r9d
    1281:	44 89 5c 24 5c       	mov    DWORD PTR [rsp+0x5c],r11d
    1286:	c5 fb 11 7c 24 60    	vmovsd QWORD PTR [rsp+0x60],xmm7
    128c:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1292:	89 5c 24 78          	mov    DWORD PTR [rsp+0x78],ebx
    1296:	90                   	nop
    1297:	e8 c4 87 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    129c:	0f 1f 84 00 14 13 00 	nop    DWORD PTR [rax+rax*1+0x1c001314]
    12a3:	1c 
    12a4:	be 45 ff ff ff       	mov    esi,0xffffff45
    12a9:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    12ae:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
    12b3:	44 8b 44 24 0c       	mov    r8d,DWORD PTR [rsp+0xc]
    12b8:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    12bd:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
    12c3:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    12c8:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    12cd:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
    12d3:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    12d8:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    12dd:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    12e2:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
    12e7:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
    12ec:	44 89 54 24 30       	mov    DWORD PTR [rsp+0x30],r10d
    12f1:	4c 89 74 24 38       	mov    QWORD PTR [rsp+0x38],r14
    12f6:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
    12fb:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    1300:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
    1305:	89 5c 24 50          	mov    DWORD PTR [rsp+0x50],ebx
    1309:	44 89 5c 24 54       	mov    DWORD PTR [rsp+0x54],r11d
    130e:	90                   	nop
    130f:	e8 4c 87 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1314:	0f 1f 84 00 8c 13 00 	nop    DWORD PTR [rax+rax*1+0x1d00138c]
    131b:	1d 
    131c:	be 45 ff ff ff       	mov    esi,0xffffff45
    1321:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1326:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
    132b:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
    1330:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
    1335:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
    133b:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    1340:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1345:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    134a:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    134f:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    1354:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
    1359:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
    135e:	44 89 54 24 30       	mov    DWORD PTR [rsp+0x30],r10d
    1363:	4c 89 74 24 38       	mov    QWORD PTR [rsp+0x38],r14
    1368:	4c 8b 54 24 50       	mov    r10,QWORD PTR [rsp+0x50]
    136d:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    1372:	44 89 4c 24 34       	mov    DWORD PTR [rsp+0x34],r9d
    1377:	44 8b 44 24 58       	mov    r8d,DWORD PTR [rsp+0x58]
    137c:	44 89 44 24 48       	mov    DWORD PTR [rsp+0x48],r8d
    1381:	44 89 5c 24 4c       	mov    DWORD PTR [rsp+0x4c],r11d
    1386:	89 5c 24 50          	mov    DWORD PTR [rsp+0x50],ebx
    138a:	48 89 7c 24 60       	mov    QWORD PTR [rsp+0x60],rdi
    138f:	c5 fb 11 7c 24 68    	vmovsd QWORD PTR [rsp+0x68],xmm7
    1395:	c5 fb 11 7c 24 70    	vmovsd QWORD PTR [rsp+0x70],xmm7
    139b:	48 89 7c 24 78       	mov    QWORD PTR [rsp+0x78],rdi
    13a0:	c5 7a 11 4c 24 54    	vmovss DWORD PTR [rsp+0x54],xmm9
    13a6:	90                   	nop
    13a7:	e8 b4 86 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    13ac:	0f 1f 84 00 24 14 00 	nop    DWORD PTR [rax+rax*1+0x1e001424]
    13b3:	1e 
    13b4:	be 45 ff ff ff       	mov    esi,0xffffff45
    13b9:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    13be:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
    13c3:	44 8b 44 24 0c       	mov    r8d,DWORD PTR [rsp+0xc]
    13c8:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    13cd:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
    13d3:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    13d8:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    13dd:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
    13e3:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    13e8:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    13ed:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    13f2:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
    13f7:	44 8b 54 24 38       	mov    r10d,DWORD PTR [rsp+0x38]
    13fc:	44 89 54 24 30       	mov    DWORD PTR [rsp+0x30],r10d
    1401:	4c 89 5c 24 38       	mov    QWORD PTR [rsp+0x38],r11
    1406:	c5 7a 11 44 24 34    	vmovss DWORD PTR [rsp+0x34],xmm8
    140c:	48 89 44 24 40       	mov    QWORD PTR [rsp+0x40],rax
    1411:	89 5c 24 48          	mov    DWORD PTR [rsp+0x48],ebx
    1415:	66 90                	xchg   ax,ax
    1417:	e8 44 86 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    141c:	0f 1f 84 00 94 14 00 	nop    DWORD PTR [rax+rax*1+0x1f001494]
    1423:	1f 
    1424:	be cc ff ff ff       	mov    esi,0xffffffcc
    1429:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    142e:	89 14 24             	mov    DWORD PTR [rsp],edx
    1431:	48 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],rcx
    1436:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    143b:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1441:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1446:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
    144b:	4c 89 5c 24 30       	mov    QWORD PTR [rsp+0x30],r11
    1450:	66 66 90             	data16 xchg ax,ax
    1453:	e8 08 86 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1458:	0f 1f 84 00 d0 14 00 	nop    DWORD PTR [rax+rax*1+0x200014d0]
    145f:	20 
    1460:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1465:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    146a:	89 14 24             	mov    DWORD PTR [rsp],edx
    146d:	48 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],rcx
    1472:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1477:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    147d:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1482:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
    1487:	4c 89 5c 24 30       	mov    QWORD PTR [rsp+0x30],r11
    148c:	66 66 90             	data16 xchg ax,ax
    148f:	e8 cc 85 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1494:	0f 1f 84 00 0c 15 00 	nop    DWORD PTR [rax+rax*1+0x2100150c]
    149b:	21 
    149c:	be e4 ff ff ff       	mov    esi,0xffffffe4
    14a1:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
    14a6:	4c 89 4c 24 18       	mov    QWORD PTR [rsp+0x18],r9
    14ab:	4c 89 44 24 20       	mov    QWORD PTR [rsp+0x20],r8
    14b0:	4c 89 44 24 28       	mov    QWORD PTR [rsp+0x28],r8
    14b5:	48 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],rcx
    14ba:	4c 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],r9
    14bf:	e8 9c 85 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    14c4:	0f 1f 84 00 3c 15 00 	nop    DWORD PTR [rax+rax*1+0x2200153c]
    14cb:	22 
    14cc:	be cc ff ff ff       	mov    esi,0xffffffcc
    14d1:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
    14d6:	4c 89 4c 24 18       	mov    QWORD PTR [rsp+0x18],r9
    14db:	4c 89 44 24 20       	mov    QWORD PTR [rsp+0x20],r8
    14e0:	4c 89 44 24 28       	mov    QWORD PTR [rsp+0x28],r8
    14e5:	48 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],rcx
    14ea:	4c 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],r9
    14ef:	e8 6c 85 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    14f4:	0f 1f 84 00 6c 15 00 	nop    DWORD PTR [rax+rax*1+0x2300156c]
    14fb:	23 
    14fc:	45 33 c9             	xor    r9d,r9d
    14ff:	4d 3b d1             	cmp    r10,r9
    1502:	bd ff ff ff ff       	mov    ebp,0xffffffff
    1507:	7c 08                	jl     1511 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1491>
    1509:	40 0f 95 c5          	setne  bpl
    150d:	40 0f b6 ed          	movzx  ebp,bpl
    1511:	be 45 ff ff ff       	mov    esi,0xffffff45
    1516:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    151b:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    151f:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    1524:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    152a:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
    152f:	e8 2c 85 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1534:	0f 1f 84 00 ac 15 00 	nop    DWORD PTR [rax+rax*1+0x240015ac]
    153b:	24 
    153c:	45 33 d2             	xor    r10d,r10d
    153f:	49 3b ca             	cmp    rcx,r10
    1542:	bd ff ff ff ff       	mov    ebp,0xffffffff
    1547:	7c 08                	jl     1551 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x14d1>
    1549:	40 0f 95 c5          	setne  bpl
    154d:	40 0f b6 ed          	movzx  ebp,bpl
    1551:	be 45 ff ff ff       	mov    esi,0xffffff45
    1556:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
    155b:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
    1560:	4c 89 44 24 28       	mov    QWORD PTR [rsp+0x28],r8
    1565:	66 90                	xchg   ax,ax
    1567:	e8 f4 84 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    156c:	0f 1f 84 00 e4 15 00 	nop    DWORD PTR [rax+rax*1+0x250015e4]
    1573:	25 
    1574:	be 45 ff ff ff       	mov    esi,0xffffff45
    1579:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    157e:	89 14 24             	mov    DWORD PTR [rsp],edx
    1581:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1586:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    158c:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    1591:	48 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],rbx
    1596:	89 4c 24 1c          	mov    DWORD PTR [rsp+0x1c],ecx
    159a:	90                   	nop
    159b:	e8 c0 84 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    15a0:	0f 1f 84 00 18 16 00 	nop    DWORD PTR [rax+rax*1+0x26001618]
    15a7:	26 
    15a8:	be 45 ff ff ff       	mov    esi,0xffffff45
    15ad:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
    15b2:	4c 89 4c 24 18       	mov    QWORD PTR [rsp+0x18],r9
    15b7:	4c 89 44 24 20       	mov    QWORD PTR [rsp+0x20],r8
    15bc:	4c 89 4c 24 28       	mov    QWORD PTR [rsp+0x28],r9
    15c1:	4c 89 44 24 30       	mov    QWORD PTR [rsp+0x30],r8
    15c6:	44 89 54 24 38       	mov    DWORD PTR [rsp+0x38],r10d
    15cb:	e8 90 84 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    15d0:	0f 1f 84 00 48 16 00 	nop    DWORD PTR [rax+rax*1+0x27001648]
    15d7:	27 
    15d8:	be 45 ff ff ff       	mov    esi,0xffffff45
    15dd:	44 89 0c 24          	mov    DWORD PTR [rsp],r9d
    15e1:	48 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],rcx
    15e6:	48 89 44 24 10       	mov    QWORD PTR [rsp+0x10],rax
    15eb:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
    15f0:	66 66 90             	data16 xchg ax,ax
    15f3:	e8 68 84 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    15f8:	0f 1f 84 00 70 16 00 	nop    DWORD PTR [rax+rax*1+0x28001670]
    15ff:	28 
    1600:	be cc ff ff ff       	mov    esi,0xffffffcc
    1605:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    160a:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    160e:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    1613:	48 8f 44 24 10       	rex.W pop QWORD PTR [rsp+0x10]
    1618:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    161d:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1623:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    1628:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    162d:	4c 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],r9
    1632:	90                   	nop
    1633:	e8 28 84 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1638:	0f 1f 84 00 b0 16 00 	nop    DWORD PTR [rax+rax*1+0x290016b0]
    163f:	29 
    1640:	be e4 ff ff ff       	mov    esi,0xffffffe4
    1645:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    164a:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    164e:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    1653:	48 8f 44 24 10       	rex.W pop QWORD PTR [rsp+0x10]
    1658:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    165d:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1663:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    1668:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    166d:	4c 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],r9
    1672:	90                   	nop
    1673:	e8 e8 83 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1678:	0f 1f 84 00 f0 16 00 	nop    DWORD PTR [rax+rax*1+0x2a0016f0]
    167f:	2a 
    1680:	be de ff ff ff       	mov    esi,0xffffffde
    1685:	4c 89 0c 24          	mov    QWORD PTR [rsp],r9
    1689:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    168d:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    1692:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1698:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    169d:	66 90                	xchg   ax,ax
    169f:	e8 bc 83 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    16a4:	0f 1f 84 00 1c 17 00 	nop    DWORD PTR [rax+rax*1+0x2b00171c]
    16ab:	2b 
    16ac:	be cc ff ff ff       	mov    esi,0xffffffcc
    16b1:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    16b6:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    16ba:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    16bf:	48 8f 44 24 10       	rex.W pop QWORD PTR [rsp+0x10]
    16c4:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    16c9:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    16cf:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    16d4:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    16d9:	4c 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],r9
    16de:	90                   	nop
    16df:	e8 7c 83 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    16e4:	0f 1f 84 00 5c 17 00 	nop    DWORD PTR [rax+rax*1+0x2c00175c]
    16eb:	2c 
    16ec:	be e4 ff ff ff       	mov    esi,0xffffffe4
    16f1:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    16f6:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    16fa:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    16ff:	48 8f 44 24 10       	rex.W pop QWORD PTR [rsp+0x10]
    1704:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    1709:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    170f:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    1714:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    1719:	4c 89 4c 24 38       	mov    QWORD PTR [rsp+0x38],r9
    171e:	90                   	nop
    171f:	e8 3c 83 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1724:	0f 1f 84 00 9c 17 00 	nop    DWORD PTR [rax+rax*1+0x2d00179c]
    172b:	2d 
    172c:	45 33 db             	xor    r11d,r11d
    172f:	49 3b fb             	cmp    rdi,r11
    1732:	bd ff ff ff ff       	mov    ebp,0xffffffff
    1737:	7c 08                	jl     1741 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x16c1>
    1739:	40 0f 95 c5          	setne  bpl
    173d:	40 0f b6 ed          	movzx  ebp,bpl
    1741:	be 45 ff ff ff       	mov    esi,0xffffff45
    1746:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    174b:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    174f:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    1754:	48 8f 44 24 10       	rex.W pop QWORD PTR [rsp+0x10]
    1759:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    175e:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1764:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    1769:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    176e:	90                   	nop
    176f:	e8 ec 82 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1774:	0f 1f 84 00 ec 17 00 	nop    DWORD PTR [rax+rax*1+0x2e0017ec]
    177b:	2e 
    177c:	45 33 db             	xor    r11d,r11d
    177f:	49 3b fb             	cmp    rdi,r11
    1782:	bd ff ff ff ff       	mov    ebp,0xffffffff
    1787:	7c 08                	jl     1791 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1711>
    1789:	40 0f 95 c5          	setne  bpl
    178d:	40 0f b6 ed          	movzx  ebp,bpl
    1791:	be 45 ff ff ff       	mov    esi,0xffffff45
    1796:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    179b:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    179f:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    17a4:	48 8f 44 24 10       	rex.W pop QWORD PTR [rsp+0x10]
    17a9:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    17ae:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    17b4:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    17b9:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    17be:	90                   	nop
    17bf:	e8 9c 82 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    17c4:	0f 1f 84 00 3c 18 00 	nop    DWORD PTR [rax+rax*1+0x2f00183c]
    17cb:	2f 
    17cc:	48 81 c3 80 01 00 00 	add    rbx,0x180
    17d3:	be 45 ff ff ff       	mov    esi,0xffffff45
    17d8:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    17dd:	89 14 24             	mov    DWORD PTR [rsp],edx
    17e0:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    17e5:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    17eb:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    17f0:	44 89 4c 24 1c       	mov    DWORD PTR [rsp+0x1c],r9d
    17f5:	48 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],rbx
    17fa:	89 7c 24 28          	mov    DWORD PTR [rsp+0x28],edi
    17fe:	90                   	nop
    17ff:	e8 5c 82 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1804:	0f 1f 84 00 7c 18 00 	nop    DWORD PTR [rax+rax*1+0x3000187c]
    180b:	30 
    180c:	be 45 ff ff ff       	mov    esi,0xffffff45
    1811:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    1816:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    181a:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    181f:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1825:	66 90                	xchg   ax,ax
    1827:	e8 34 82 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    182c:	0f 1f 84 00 a4 18 00 	nop    DWORD PTR [rax+rax*1+0x310018a4]
    1833:	31 
    1834:	48 81 c3 00 01 00 00 	add    rbx,0x100
    183b:	be 45 ff ff ff       	mov    esi,0xffffff45
    1840:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1845:	89 14 24             	mov    DWORD PTR [rsp],edx
    1848:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    184d:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1853:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    1858:	44 89 4c 24 1c       	mov    DWORD PTR [rsp+0x1c],r9d
    185d:	48 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],rbx
    1862:	89 7c 24 28          	mov    DWORD PTR [rsp+0x28],edi
    1866:	90                   	nop
    1867:	e8 f4 81 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    186c:	0f 1f 84 00 e4 18 00 	nop    DWORD PTR [rax+rax*1+0x320018e4]
    1873:	32 
    1874:	49 81 c1 80 01 00 00 	add    r9,0x180
    187b:	be 45 ff ff ff       	mov    esi,0xffffff45
    1880:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1885:	89 14 24             	mov    DWORD PTR [rsp],edx
    1888:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    188d:	48 8f 44 24 08       	rex.W pop QWORD PTR [rsp+0x8]
    1892:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1897:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    189d:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    18a2:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    18a7:	89 7c 24 1c          	mov    DWORD PTR [rsp+0x1c],edi
    18ab:	4c 89 4c 24 28       	mov    QWORD PTR [rsp+0x28],r9
    18b0:	44 89 6c 24 30       	mov    DWORD PTR [rsp+0x30],r13d
    18b5:	66 90                	xchg   ax,ax
    18b7:	e8 a4 81 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    18bc:	0f 1f 84 00 34 19 00 	nop    DWORD PTR [rax+rax*1+0x33001934]
    18c3:	33 
    18c4:	49 81 c1 00 01 00 00 	add    r9,0x100
    18cb:	be 45 ff ff ff       	mov    esi,0xffffff45
    18d0:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    18d5:	89 14 24             	mov    DWORD PTR [rsp],edx
    18d8:	48 ff 74 24 30       	rex.W push QWORD PTR [rsp+0x30]
    18dd:	48 8f 44 24 08       	rex.W pop QWORD PTR [rsp+0x8]
    18e2:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    18e7:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    18ed:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    18f2:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    18f7:	89 7c 24 1c          	mov    DWORD PTR [rsp+0x1c],edi
    18fb:	4c 89 4c 24 28       	mov    QWORD PTR [rsp+0x28],r9
    1900:	44 89 6c 24 30       	mov    DWORD PTR [rsp+0x30],r13d
    1905:	66 90                	xchg   ax,ax
    1907:	e8 54 81 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    190c:	0f 1f 84 00 84 19 00 	nop    DWORD PTR [rax+rax*1+0x34001984]
    1913:	34 
    1914:	be 5e ff ff ff       	mov    esi,0xffffff5e
    1919:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    191e:	89 14 24             	mov    DWORD PTR [rsp],edx
    1921:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1926:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    192c:	44 89 5c 24 18       	mov    DWORD PTR [rsp+0x18],r11d
    1931:	66 90                	xchg   ax,ax
    1933:	e8 28 81 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1938:	0f 1f 84 00 b0 19 00 	nop    DWORD PTR [rax+rax*1+0x350019b0]
    193f:	35 
    1940:	be 5e ff ff ff       	mov    esi,0xffffff5e
    1945:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    194a:	89 14 24             	mov    DWORD PTR [rsp],edx
    194d:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1952:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1958:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    195d:	44 89 4c 24 1c       	mov    DWORD PTR [rsp+0x1c],r9d
    1962:	90                   	nop
    1963:	e8 f8 80 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1968:	0f 1f 84 00 e0 19 00 	nop    DWORD PTR [rax+rax*1+0x360019e0]
    196f:	36 
    1970:	be 5e ff ff ff       	mov    esi,0xffffff5e
    1975:	c5 fb 11 04 24       	vmovsd QWORD PTR [rsp],xmm0
    197a:	89 54 24 08          	mov    DWORD PTR [rsp+0x8],edx
    197e:	44 89 44 24 0c       	mov    DWORD PTR [rsp+0xc],r8d
    1983:	c5 fb 11 4c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm1
    1989:	44 89 54 24 20       	mov    DWORD PTR [rsp+0x20],r10d
    198e:	90                   	nop
    198f:	e8 cc 80 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1994:	0f 1f 84 00 0c 1a 00 	nop    DWORD PTR [rax+rax*1+0x37001a0c]
    199b:	37 
    199c:	be 5e ff ff ff       	mov    esi,0xffffff5e
    19a1:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
    19a6:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    19ab:	44 89 4c 24 18       	mov    DWORD PTR [rsp+0x18],r9d
    19b0:	66 66 90             	data16 xchg ax,ax
    19b3:	e8 a8 80 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    19b8:	0f 1f 84 00 30 1a 00 	nop    DWORD PTR [rax+rax*1+0x38001a30]
    19bf:	38 
    19c0:	be f6 ff ff ff       	mov    esi,0xfffffff6
    19c5:	49 8b eb             	mov    rbp,r11
    19c8:	66 66 90             	data16 xchg ax,ax
    19cb:	e8 90 80 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    19d0:	0f 1f 84 00 48 1a 00 	nop    DWORD PTR [rax+rax*1+0x39001a48]
    19d7:	39 
    19d8:	be 54 ff ff ff       	mov    esi,0xffffff54
    19dd:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    19e2:	c5 fa 11 14 24       	vmovss DWORD PTR [rsp],xmm2
    19e7:	44 8b 54 24 0c       	mov    r10d,DWORD PTR [rsp+0xc]
    19ec:	44 89 54 24 04       	mov    DWORD PTR [rsp+0x4],r10d
    19f1:	c5 fb 11 4c 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm1
    19f7:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    19fc:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1a01:	c5 fb 11 7c 24 18    	vmovsd QWORD PTR [rsp+0x18],xmm7
    1a07:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    1a0c:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    1a11:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    1a16:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
    1a1b:	44 8b 44 24 38       	mov    r8d,DWORD PTR [rsp+0x38]
    1a20:	44 89 44 24 30       	mov    DWORD PTR [rsp+0x30],r8d
    1a25:	4c 89 5c 24 38       	mov    QWORD PTR [rsp+0x38],r11
    1a2a:	48 89 44 24 40       	mov    QWORD PTR [rsp+0x40],rax
    1a2f:	e8 2c 80 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1a34:	0f 1f 84 00 ac 1a 00 	nop    DWORD PTR [rax+rax*1+0x3a001aac]
    1a3b:	3a 
    1a3c:	be f6 ff ff ff       	mov    esi,0xfffffff6
    1a41:	49 8b e9             	mov    rbp,r9
    1a44:	89 1c 24             	mov    DWORD PTR [rsp],ebx
    1a47:	44 89 5c 24 08       	mov    DWORD PTR [rsp+0x8],r11d
    1a4c:	66 66 90             	data16 xchg ax,ax
    1a4f:	e8 0c 80 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1a54:	0f 1f 84 00 cc 1a 00 	nop    DWORD PTR [rax+rax*1+0x3b001acc]
    1a5b:	3b 
    1a5c:	be 54 ff ff ff       	mov    esi,0xffffff54
    1a61:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1a66:	89 14 24             	mov    DWORD PTR [rsp],edx
    1a69:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1a6e:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1a74:	66 66 90             	data16 xchg ax,ax
    1a77:	e8 e4 7f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1a7c:	0f 1f 84 00 f4 1a 00 	nop    DWORD PTR [rax+rax*1+0x3c001af4]
    1a83:	3c 
    1a84:	be 54 ff ff ff       	mov    esi,0xffffff54
    1a89:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1a8e:	89 14 24             	mov    DWORD PTR [rsp],edx
    1a91:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1a96:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1a9c:	48 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],rbx
    1aa1:	66 90                	xchg   ax,ax
    1aa3:	e8 b8 7f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1aa8:	0f 1f 84 00 20 1b 00 	nop    DWORD PTR [rax+rax*1+0x3d001b20]
    1aaf:	3d 
    1ab0:	be 54 ff ff ff       	mov    esi,0xffffff54
    1ab5:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
    1aba:	4c 89 44 24 10       	mov    QWORD PTR [rsp+0x10],r8
    1abf:	e8 9c 7f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1ac4:	0f 1f 84 00 3c 1b 00 	nop    DWORD PTR [rax+rax*1+0x3e001b3c]
    1acb:	3e 
    1acc:	be 54 ff ff ff       	mov    esi,0xffffff54
    1ad1:	48 89 0c 24          	mov    QWORD PTR [rsp],rcx
    1ad5:	48 89 44 24 08       	mov    QWORD PTR [rsp+0x8],rax
    1ada:	90                   	nop
    1adb:	e8 80 7f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1ae0:	0f 1f 84 00 58 1b 00 	nop    DWORD PTR [rax+rax*1+0x3f001b58]
    1ae7:	3f 
    1ae8:	be 54 ff ff ff       	mov    esi,0xffffff54
    1aed:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1af2:	89 14 24             	mov    DWORD PTR [rsp],edx
    1af5:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1afa:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1b00:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    1b05:	66 90                	xchg   ax,ax
    1b07:	e8 54 7f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1b0c:	0f 1f 84 00 84 1b 00 	nop    DWORD PTR [rax+rax*1+0x40001b84]
    1b13:	40 
    1b14:	48 81 c3 80 01 00 00 	add    rbx,0x180
    1b1b:	be 54 ff ff ff       	mov    esi,0xffffff54
    1b20:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1b25:	89 14 24             	mov    DWORD PTR [rsp],edx
    1b28:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1b2d:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1b33:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    1b38:	48 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],rbx
    1b3d:	66 90                	xchg   ax,ax
    1b3f:	e8 1c 7f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1b44:	0f 1f 84 00 bc 1b 00 	nop    DWORD PTR [rax+rax*1+0x41001bbc]
    1b4b:	41 
    1b4c:	be f6 ff ff ff       	mov    esi,0xfffffff6
    1b51:	41 8b ea             	mov    ebp,r10d
    1b54:	66 66 90             	data16 xchg ax,ax
    1b57:	e8 04 7f 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1b5c:	0f 1f 84 00 d4 1b 00 	nop    DWORD PTR [rax+rax*1+0x42001bd4]
    1b63:	42 
    1b64:	be 54 ff ff ff       	mov    esi,0xffffff54
    1b69:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1b6e:	89 14 24             	mov    DWORD PTR [rsp],edx
    1b71:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1b76:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1b7c:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    1b81:	66 90                	xchg   ax,ax
    1b83:	e8 d8 7e 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1b88:	0f 1f 84 00 00 1c 00 	nop    DWORD PTR [rax+rax*1+0x43001c00]
    1b8f:	43 
    1b90:	48 81 c3 00 01 00 00 	add    rbx,0x100
    1b97:	be 54 ff ff ff       	mov    esi,0xffffff54
    1b9c:	c4 e1 f9 7e c5       	vmovq  rbp,xmm0
    1ba1:	89 14 24             	mov    DWORD PTR [rsp],edx
    1ba4:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
    1ba9:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
    1baf:	44 89 54 24 18       	mov    DWORD PTR [rsp+0x18],r10d
    1bb4:	48 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],rbx
    1bb9:	66 90                	xchg   ax,ax
    1bbb:	e8 a0 7e 91 ff       	call   ffffffffff919a60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff9199e0>
    1bc0:	0f 1f 84 00 38 1c 00 	nop    DWORD PTR [rax+rax*1+0x44001c38]
    1bc7:	44 
    1bc8:	49 ba 4f 11 03 a8 2a 	movabs r10,0x7c2aa803114f
    1bcf:	7c 00 00 
    1bd2:	4d 89 97 38 05 00 00 	mov    QWORD PTR [r15+0x538],r10
    1bd9:	e9 02 69 83 ff       	jmp    ffffffffff8384e0 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff838460>
    1bde:	e8 5d d3 81 ff       	call   ffffffffff81ef40 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff81eec0>
    1be3:	e9 c6 e4 ff ff       	jmp    ae <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x2e>
    1be8:	e9 73 81 91 ff       	jmp    ffffffffff919d60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff919ce0>
    1bed:	e8 00 00 00 00       	call   1bf2 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0x1b72>
    1bf2:	48 83 2c 24 05       	sub    QWORD PTR [rsp],0x5
    1bf7:	e9 64 50 83 ff       	jmp    ffffffffff836c60 <Lcom/hotpath/episode18/ring/V6MagicMirrorRing;drainFrames(IJILcom/hotpath/episode18/ring/TelemetrySinkState;)J+0xffffffffff836be0>
    1bfc:	f4                   	hlt
    1bfd:	f4                   	hlt
    1bfe:	f4                   	hlt
    1bff:	f4                   	hlt
