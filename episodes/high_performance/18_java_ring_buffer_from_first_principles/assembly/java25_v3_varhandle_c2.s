
/home/kelvingorekore/.debug/jit/java-jit-20261128.XXEdtJW9/jitted-3786914-914.so:     file format elf64-x86-64


Disassembly of section .text:

0000000000000080 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;>:
      80:	e8 3b 5f 83 16       	call   16835fc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x16835f40>
      85:	66 66 66 0f 1f 84 00 	data16 data16 nop WORD PTR [rax+rax*1+0x0]
      8c:	00 00 00 00 
      90:	89 84 24 00 c0 fe ff 	mov    DWORD PTR [rsp-0x14000],eax
      97:	55                   	push   rbp
      98:	48 81 ec 80 00 00 00 	sub    rsp,0x80
      9f:	90                   	nop
      a0:	41 81 7f 20 01 00 00 	cmp    DWORD PTR [r15+0x20],0x1
      a7:	00 
      a8:	0f 85 c8 13 00 00    	jne    1476 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13f6>
      ae:	48 8b 5e 48          	mov    rbx,QWORD PTR [rsi+0x48]
      b2:	48 8b 6e 40          	mov    rbp,QWORD PTR [rsi+0x40]
      b6:	4c 8b 6e 10          	mov    r13,QWORD PTR [rsi+0x10]
      ba:	4c 8b 76 38          	mov    r14,QWORD PTR [rsi+0x38]
      be:	4c 8b 56 30          	mov    r10,QWORD PTR [rsi+0x30]
      c2:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
      c6:	4c 8b 56 58          	mov    r10,QWORD PTR [rsi+0x58]
      ca:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
      cf:	4c 8b 56 50          	mov    r10,QWORD PTR [rsi+0x50]
      d3:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
      d8:	4c 8b 56 20          	mov    r10,QWORD PTR [rsi+0x20]
      dc:	4c 89 54 24 28       	mov    QWORD PTR [rsp+0x28],r10
      e1:	48 8b fe             	mov    rdi,rsi
      e4:	49 ba 10 f5 8f 62 89 	movabs r10,0x7189628ff510
      eb:	71 00 00 
      ee:	41 ff d2             	call   r10
      f1:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
      f8:	00 
      f9:	48 85 db             	test   rbx,rbx
      fc:	0f 84 e5 0d 00 00    	je     ee7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe67>
     102:	4c 8b cb             	mov    r9,rbx
     105:	44 8b 53 08          	mov    r10d,DWORD PTR [rbx+0x8]
     109:	41 81 fa 50 1c 04 01 	cmp    r10d,0x1041c50
     110:	0f 85 3a 0f 00 00    	jne    1050 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xfd0>
     116:	48 8b cb             	mov    rcx,rbx
     119:	4c 8b c5             	mov    r8,rbp
     11c:	48 85 ed             	test   rbp,rbp
     11f:	0f 84 cc 0d 00 00    	je     ef1 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe71>
     125:	44 8b 5d 08          	mov    r11d,DWORD PTR [rbp+0x8]
     129:	41 81 fb 60 36 04 01 	cmp    r11d,0x1043660
     130:	0f 85 23 0f 00 00    	jne    1059 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xfd9>
     136:	48 8b fd             	mov    rdi,rbp
     139:	4d 85 f6             	test   r14,r14
     13c:	0f 84 b6 0d 00 00    	je     ef8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe78>
     142:	45 8b 56 08          	mov    r10d,DWORD PTR [r14+0x8]
     146:	48 bb 18 4a 00 6d 00 	movabs rbx,0x6d004a18
     14d:	00 00 00 
     150:	41 bb 00 00 00 6c    	mov    r11d,0x6c000000
     156:	4d 03 da             	add    r11,r10
     159:	4d 8b 53 40          	mov    r10,QWORD PTR [r11+0x40]
     15d:	4c 3b d3             	cmp    r10,rbx
     160:	0f 85 f9 0e 00 00    	jne    105f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xfdf>
     166:	4d 8b d6             	mov    r10,r14
     169:	48 8b 1c 24          	mov    rbx,QWORD PTR [rsp]
     16d:	48 85 db             	test   rbx,rbx
     170:	0f 84 8a 0d 00 00    	je     f00 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe80>
     176:	44 8b 5b 08          	mov    r11d,DWORD PTR [rbx+0x8]
     17a:	41 81 fb 90 3a 04 01 	cmp    r11d,0x1043a90
     181:	0f 85 dc 0e 00 00    	jne    1063 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xfe3>
     187:	48 85 c9             	test   rcx,rcx
     18a:	0f 84 84 0e 00 00    	je     1014 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xf94>
     190:	41 b8 01 00 00 00    	mov    r8d,0x1
     196:	e9 f5 00 00 00       	jmp    290 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x210>
     19b:	45 33 c0             	xor    r8d,r8d
     19e:	45 89 53 3c          	mov    DWORD PTR [r11+0x3c],r10d
     1a2:	45 89 43 40          	mov    DWORD PTR [r11+0x40],r8d
     1a6:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
     1ab:	4d 89 53 18          	mov    QWORD PTR [r11+0x18],r10
     1af:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     1b4:	4d 89 53 10          	mov    QWORD PTR [r11+0x10],r10
     1b8:	41 c7 43 44 40 00 00 	mov    DWORD PTR [r11+0x44],0x40
     1bf:	00 
     1c0:	49 b8 00 00 00 00 00 	movabs r8,0x1000000000000000
     1c7:	00 00 10 
     1ca:	4d 03 d0             	add    r10,r8
     1cd:	4d 89 53 20          	mov    QWORD PTR [r11+0x20],r10
     1d1:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     1d6:	49 b8 b9 e5 e4 1c 6d 	movabs r8,0xbf58476d1ce4e5b9
     1dd:	47 58 bf 
     1e0:	4d 0f af d0          	imul   r10,r8
     1e4:	49 b8 00 00 00 00 00 	movabs r8,0x2000000000000000
     1eb:	00 00 20 
     1ee:	4d 33 d0             	xor    r10,r8
     1f1:	4d 89 53 28          	mov    QWORD PTR [r11+0x28],r10
     1f5:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
     1fa:	45 8b 4a 24          	mov    r9d,DWORD PTR [r10+0x24]
     1fe:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     203:	49 81 f2 5a 5a 5a 5a 	xor    r10,0x5a5a5a5a
     20a:	45 8b c2             	mov    r8d,r10d
     20d:	45 89 43 48          	mov    DWORD PTR [r11+0x48],r8d
     211:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     216:	49 83 e2 3f          	and    r10,0x3f
     21a:	45 8b c2             	mov    r8d,r10d
     21d:	45 89 43 0c          	mov    DWORD PTR [r11+0xc],r8d
     221:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     226:	49 c1 ea 06          	shr    r10,0x6
     22a:	45 0f b6 d2          	movzx  r10d,r10b
     22e:	45 8b c2             	mov    r8d,r10d
     231:	45 89 43 38          	mov    DWORD PTR [r11+0x38],r8d
     235:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     23a:	49 c1 e2 04          	shl    r10,0x4
     23e:	4c 03 54 24 30       	add    r10,QWORD PTR [rsp+0x30]
     243:	49 b8 00 00 00 00 00 	movabs r8,0x3000000000000000
     24a:	00 00 30 
     24d:	4d 03 d0             	add    r10,r8
     250:	4d 89 53 30          	mov    QWORD PTR [r11+0x30],r10
     254:	45 85 c9             	test   r9d,r9d
     257:	0f 84 f3 0a 00 00    	je     d50 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xcd0>
     25d:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     262:	4d 89 91 88 00 00 00 	mov    QWORD PTR [r9+0x88],r10
     269:	4d 8b 57 30          	mov    r10,QWORD PTR [r15+0x30]
     26d:	4c 8b 6c 24 30       	mov    r13,QWORD PTR [rsp+0x30]
     272:	49 ff c5             	inc    r13
     275:	41 85 02             	test   DWORD PTR [r10],eax
     278:	48 8b 5c 24 38       	mov    rbx,QWORD PTR [rsp+0x38]
     27d:	48 8b 4c 24 40       	mov    rcx,QWORD PTR [rsp+0x40]
     282:	48 8b 7c 24 10       	mov    rdi,QWORD PTR [rsp+0x10]
     287:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     28c:	44 8b 04 24          	mov    r8d,DWORD PTR [rsp]
     290:	4c 3b 6c 24 08       	cmp    r13,QWORD PTR [rsp+0x8]
     295:	0f 8d 1c 01 00 00    	jge    3b7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x337>
     29b:	44 89 04 24          	mov    DWORD PTR [rsp],r8d
     29f:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
     2a4:	48 89 7c 24 10       	mov    QWORD PTR [rsp+0x10],rdi
     2a9:	48 89 4c 24 40       	mov    QWORD PTR [rsp+0x40],rcx
     2ae:	48 89 5c 24 38       	mov    QWORD PTR [rsp+0x38],rbx
     2b3:	4c 89 6c 24 30       	mov    QWORD PTR [rsp+0x30],r13
     2b8:	4c 63 51 0c          	movsxd r10,DWORD PTR [rcx+0xc]
     2bc:	49 8b ed             	mov    rbp,r13
     2bf:	49 2b ea             	sub    rbp,r10
     2c2:	48 3b 69 10          	cmp    rbp,QWORD PTR [rcx+0x10]
     2c6:	7f 72                	jg     33a <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2ba>
     2c8:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
     2cd:	45 8b 42 1c          	mov    r8d,DWORD PTR [r10+0x1c]
     2d1:	4d 63 52 18          	movsxd r10,DWORD PTR [r10+0x18]
     2d5:	4c 23 54 24 30       	and    r10,QWORD PTR [rsp+0x30]
     2da:	45 8b d2             	mov    r10d,r10d
     2dd:	45 8b 48 0c          	mov    r9d,DWORD PTR [r8+0xc]
     2e1:	45 3b d1             	cmp    r10d,r9d
     2e4:	0f 83 10 0a 00 00    	jae    cfa <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc7a>
     2ea:	47 8b 5c 90 10       	mov    r11d,DWORD PTR [r8+r10*4+0x10]
     2ef:	45 85 db             	test   r11d,r11d
     2f2:	0f 84 40 0a 00 00    	je     d38 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xcb8>
     2f8:	4c 6b 54 24 30 25    	imul   r10,QWORD PTR [rsp+0x30],0x25
     2fe:	49 81 e2 ff 0f 00 00 	and    r10,0xfff
     305:	45 8b d2             	mov    r10d,r10d
     308:	41 83 c2 78          	add    r10d,0x78
     30c:	4c 8b 44 24 30       	mov    r8,QWORD PTR [rsp+0x30]
     311:	41 f6 c0 7f          	test   r8b,0x7f
     315:	74 18                	je     32f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2af>
     317:	41 81 fa ac 0d 00 00 	cmp    r10d,0xdac
     31e:	0f 8e 77 fe ff ff    	jle    19b <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x11b>
     324:	41 b8 02 00 00 00    	mov    r8d,0x2
     32a:	e9 6f fe ff ff       	jmp    19e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x11e>
     32f:	41 b8 01 00 00 00    	mov    r8d,0x1
     335:	e9 64 fe ff ff       	jmp    19e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x11e>
     33a:	48 8b f1             	mov    rsi,rcx
     33d:	66 90                	xchg   ax,ax
     33f:	e8 7c 2f 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     344:	0f 1f 84 00 dc 03 00 	nop    DWORD PTR [rax+rax*1+0x10003dc]
     34b:	01 
     34c:	48 3b e8             	cmp    rbp,rax
     34f:	7e 04                	jle    355 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2d5>
     351:	33 d2                	xor    edx,edx
     353:	eb 1f                	jmp    374 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2f4>
     355:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
     35a:	49 89 42 10          	mov    QWORD PTR [r10+0x10],rax
     35e:	e9 65 ff ff ff       	jmp    2c8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x248>
     363:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
     36a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
     370:	8b 54 24 04          	mov    edx,DWORD PTR [rsp+0x4]
     374:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
     379:	45 8b 5a 20          	mov    r11d,DWORD PTR [r10+0x20]
     37d:	49 8b f3             	mov    rsi,r11
     380:	90                   	nop
     381:	48 b8 70 a4 1d 08 89 	movabs rax,0x7189081da470
     388:	71 00 00 
     38b:	e8 30 34 86 ff       	call   ffffffffff8637c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863740>
     390:	0f 1f 84 00 28 04 00 	nop    DWORD PTR [rax+rax*1+0x2000428]
     397:	02 
     398:	89 44 24 04          	mov    DWORD PTR [rsp+0x4],eax
     39c:	48 8b 74 24 40       	mov    rsi,QWORD PTR [rsp+0x40]
     3a1:	66 90                	xchg   ax,ax
     3a3:	e8 18 2f 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     3a8:	0f 1f 84 00 40 04 00 	nop    DWORD PTR [rax+rax*1+0x3000440]
     3af:	03 
     3b0:	48 3b e8             	cmp    rbp,rax
     3b3:	7f bb                	jg     370 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2f0>
     3b5:	eb 9e                	jmp    355 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2d5>
     3b7:	45 8b 5a 0c          	mov    r11d,DWORD PTR [r10+0xc]
     3bb:	44 89 5c 24 38       	mov    DWORD PTR [rsp+0x38],r11d
     3c0:	44 89 04 24          	mov    DWORD PTR [rsp],r8d
     3c4:	4c 89 54 24 30       	mov    QWORD PTR [rsp+0x30],r10
     3c9:	48 89 7c 24 10       	mov    QWORD PTR [rsp+0x10],rdi
     3ce:	48 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],rbx
     3d3:	45 85 db             	test   r11d,r11d
     3d6:	76 48                	jbe    420 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x3a0>
     3d8:	41 ff cb             	dec    r11d
     3db:	44 3b 5c 24 38       	cmp    r11d,DWORD PTR [rsp+0x38]
     3e0:	0f 83 32 0d 00 00    	jae    1118 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1098>
     3e6:	33 ed                	xor    ebp,ebp
     3e8:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
     3ef:	00 
     3f0:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     3f5:	45 8b 54 aa 10       	mov    r10d,DWORD PTR [r10+rbp*4+0x10]
     3fa:	45 85 d2             	test   r10d,r10d
     3fd:	0f 84 fd 0b 00 00    	je     1000 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xf80>
     403:	49 8b f2             	mov    rsi,r10
     406:	33 d2                	xor    edx,edx
     408:	66 66 90             	data16 xchg ax,ax
     40b:	e8 b0 2e 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     410:	0f 1f 84 00 a8 04 00 	nop    DWORD PTR [rax+rax*1+0x40004a8]
     417:	04 
     418:	ff c5                	inc    ebp
     41a:	3b 6c 24 38          	cmp    ebp,DWORD PTR [rsp+0x38]
     41e:	7c d0                	jl     3f0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x370>
     420:	49 ba 50 9f 83 62 89 	movabs r10,0x718962839f50
     427:	71 00 00 
     42a:	41 ff d2             	call   r10
     42d:	0f 1f 84 00 00 00 00 	nop    DWORD PTR [rax+rax*1+0x0]
     434:	00 
     435:	48 89 44 24 30       	mov    QWORD PTR [rsp+0x30],rax
     43a:	48 be b8 96 68 ff 00 	movabs rsi,0xff6896b8
     441:	00 00 00 
     444:	66 66 90             	data16 xchg ax,ax
     447:	e8 74 38 86 ff       	call   ffffffffff863cc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863c40>
     44c:	0f 1f 84 00 e4 04 00 	nop    DWORD PTR [rax+rax*1+0x50004e4]
     453:	05 
     454:	48 8b f0             	mov    rsi,rax
     457:	66 90                	xchg   ax,ax
     459:	48 b8 98 a4 1d 08 89 	movabs rax,0x7189081da498
     460:	71 00 00 
     463:	e8 58 33 86 ff       	call   ffffffffff8637c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863740>
     468:	0f 1f 84 00 00 05 00 	nop    DWORD PTR [rax+rax*1+0x6000500]
     46f:	06 
     470:	48 89 44 24 38       	mov    QWORD PTR [rsp+0x38],rax
     475:	48 8b f0             	mov    rsi,rax
     478:	90                   	nop
     479:	48 b8 c0 a4 1d 08 89 	movabs rax,0x7189081da4c0
     480:	71 00 00 
     483:	e8 38 33 86 ff       	call   ffffffffff8637c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863740>
     488:	0f 1f 84 00 20 05 00 	nop    DWORD PTR [rax+rax*1+0x7000520]
     48f:	07 
     490:	85 c0                	test   eax,eax
     492:	0f 84 80 01 00 00    	je     618 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x598>
     498:	45 33 d2             	xor    r10d,r10d
     49b:	45 33 db             	xor    r11d,r11d
     49e:	e9 c3 00 00 00       	jmp    566 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x4e6>
     4a3:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
     4aa:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
     4b0:	4d 8b d0             	mov    r10,r8
     4b3:	45 8b 40 08          	mov    r8d,DWORD PTR [r8+0x8]
     4b7:	41 bb 00 00 00 6c    	mov    r11d,0x6c000000
     4bd:	4d 03 d8             	add    r11,r8
     4c0:	4d 8b 5b 48          	mov    r11,QWORD PTR [r11+0x48]
     4c4:	49 b8 d8 e0 00 6d 00 	movabs r8,0x6d00e0d8
     4cb:	00 00 00 
     4ce:	4d 3b d8             	cmp    r11,r8
     4d1:	0f 85 c6 0a 00 00    	jne    f9d <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xf1d>
     4d7:	49 8b ea             	mov    rbp,r10
     4da:	49 8b f2             	mov    rsi,r10
     4dd:	66 90                	xchg   ax,ax
     4df:	e8 dc 2d 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     4e4:	0f 1f 84 00 7c 05 00 	nop    DWORD PTR [rax+rax*1+0x800057c]
     4eb:	08 
     4ec:	48 89 44 24 50       	mov    QWORD PTR [rsp+0x50],rax
     4f1:	48 8b f5             	mov    rsi,rbp
     4f4:	66 66 90             	data16 xchg ax,ax
     4f7:	e8 c4 2d 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     4fc:	0f 1f 84 00 94 05 00 	nop    DWORD PTR [rax+rax*1+0x9000594]
     503:	09 
     504:	4c 8b 54 24 48       	mov    r10,QWORD PTR [rsp+0x48]
     509:	4c 03 d0             	add    r10,rax
     50c:	48 85 c0             	test   rax,rax
     50f:	4c 0f 4e 54 24 48    	cmovle r10,QWORD PTR [rsp+0x48]
     515:	4c 89 54 24 48       	mov    QWORD PTR [rsp+0x48],r10
     51a:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
     51f:	4c 03 54 24 50       	add    r10,QWORD PTR [rsp+0x50]
     524:	4c 8b 5c 24 50       	mov    r11,QWORD PTR [rsp+0x50]
     529:	4d 85 db             	test   r11,r11
     52c:	4c 0f 4e 54 24 40    	cmovle r10,QWORD PTR [rsp+0x40]
     532:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     537:	48 8b 74 24 38       	mov    rsi,QWORD PTR [rsp+0x38]
     53c:	90                   	nop
     53d:	48 b8 e8 a4 1d 08 89 	movabs rax,0x7189081da4e8
     544:	71 00 00 
     547:	e8 74 32 86 ff       	call   ffffffffff8637c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863740>
     54c:	0f 1f 84 00 e4 05 00 	nop    DWORD PTR [rax+rax*1+0xa0005e4]
     553:	0a 
     554:	85 c0                	test   eax,eax
     556:	0f 84 cc 00 00 00    	je     628 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x5a8>
     55c:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
     561:	4c 8b 5c 24 48       	mov    r11,QWORD PTR [rsp+0x48]
     566:	4c 89 5c 24 48       	mov    QWORD PTR [rsp+0x48],r11
     56b:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
     570:	48 8b 74 24 38       	mov    rsi,QWORD PTR [rsp+0x38]
     575:	48 b8 10 a5 1d 08 89 	movabs rax,0x7189081da510
     57c:	71 00 00 
     57f:	e8 3c 32 86 ff       	call   ffffffffff8637c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863740>
     584:	0f 1f 84 00 1c 06 00 	nop    DWORD PTR [rax+rax*1+0xb00061c]
     58b:	0b 
     58c:	4c 8b c0             	mov    r8,rax
     58f:	44 8b 50 08          	mov    r10d,DWORD PTR [rax+0x8]
     593:	be 00 00 00 6c       	mov    esi,0x6c000000
     598:	49 03 f2             	add    rsi,r10
     59b:	4c 8b 56 20          	mov    r10,QWORD PTR [rsi+0x20]
     59f:	49 bb f8 5d 00 6d 00 	movabs r11,0x6d005df8
     5a6:	00 00 00 
     5a9:	4d 3b d3             	cmp    r10,r11
     5ac:	0f 84 fe fe ff ff    	je     4b0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x430>
     5b2:	48 b8 f8 5d 00 6d 00 	movabs rax,0x6d005df8
     5b9:	00 00 00 
     5bc:	48 33 ff             	xor    rdi,rdi
     5bf:	4c 8b 9e a8 00 00 00 	mov    r11,QWORD PTR [rsi+0xa8]
     5c6:	49 8b d3             	mov    rdx,r11
     5c9:	48 c1 e2 35          	shl    rdx,0x35
     5cd:	0f 89 21 00 00 00    	jns    5f4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x574>
     5d3:	f3 48 0f b8 d2       	popcnt rdx,rdx
     5d8:	48 8b 5e 28          	mov    rbx,QWORD PTR [rsi+0x28]
     5dc:	48 3b 04 d3          	cmp    rax,QWORD PTR [rbx+rdx*8]
     5e0:	74 15                	je     5f7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x577>
     5e2:	49 0f ba e3 0b       	bt     r11,0xb
     5e7:	73 0b                	jae    5f4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x574>
     5e9:	49 c1 cb 0a          	ror    r11,0xa
     5ed:	e8 5b c9 84 ff       	call   ffffffffff84cf4d <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff84cecd>
     5f2:	eb 03                	jmp    5f7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x577>
     5f4:	48 ff c7             	inc    rdi
     5f7:	48 85 ff             	test   rdi,rdi
     5fa:	0f 84 b0 fe ff ff    	je     4b0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x430>
     600:	be de ff ff ff       	mov    esi,0xffffffde
     605:	49 8b e8             	mov    rbp,r8
     608:	66 66 90             	data16 xchg ax,ax
     60b:	e8 b0 72 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
     610:	0f 1f 84 00 a8 06 00 	nop    DWORD PTR [rax+rax*1+0xc0006a8]
     617:	0c 
     618:	45 33 d2             	xor    r10d,r10d
     61b:	45 33 db             	xor    r11d,r11d
     61e:	4c 89 54 24 48       	mov    QWORD PTR [rsp+0x48],r10
     623:	4c 89 5c 24 40       	mov    QWORD PTR [rsp+0x40],r11
     628:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
     62d:	45 8b 5a 08          	mov    r11d,DWORD PTR [r10+0x8]
     631:	41 81 fb 18 04 04 01 	cmp    r11d,0x1040418
     638:	0f 85 42 0c 00 00    	jne    1280 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1200>
     63e:	48 be 50 43 48 ff 00 	movabs rsi,0xff484350
     645:	00 00 00 
     648:	66 66 90             	data16 xchg ax,ax
     64b:	e8 70 36 86 ff       	call   ffffffffff863cc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863c40>
     650:	0f 1f 84 00 e8 06 00 	nop    DWORD PTR [rax+rax*1+0xd0006e8]
     657:	0d 
     658:	48 8b e8             	mov    rbp,rax
     65b:	48 be a0 02 c0 ff 00 	movabs rsi,0xffc002a0
     662:	00 00 00 
     665:	66 90                	xchg   ax,ax
     667:	e8 54 36 86 ff       	call   ffffffffff863cc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863c40>
     66c:	0f 1f 84 00 04 07 00 	nop    DWORD PTR [rax+rax*1+0xe000704]
     673:	0e 
     674:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
     679:	48 85 ed             	test   rbp,rbp
     67c:	0f 84 26 0a 00 00    	je     10a8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1028>
     682:	48 89 6c 24 38       	mov    QWORD PTR [rsp+0x38],rbp
     687:	48 8b f5             	mov    rsi,rbp
     68a:	90                   	nop
     68b:	e8 30 2c 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     690:	0f 1f 84 00 28 07 00 	nop    DWORD PTR [rax+rax*1+0xf000728]
     697:	0f 
     698:	85 c0                	test   eax,eax
     69a:	0f 84 b5 05 00 00    	je     c55 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xbd5>
     6a0:	49 8b 87 c8 01 00 00 	mov    rax,QWORD PTR [r15+0x1c8]
     6a7:	4c 8b d0             	mov    r10,rax
     6aa:	49 83 c2 18          	add    r10,0x18
     6ae:	4d 3b 97 d8 01 00 00 	cmp    r10,QWORD PTR [r15+0x1d8]
     6b5:	0f 83 9a 08 00 00    	jae    f55 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xed5>
     6bb:	4d 89 97 c8 01 00 00 	mov    QWORD PTR [r15+0x1c8],r10
     6c2:	41 0f 18 82 00 01 00 	prefetchnta BYTE PTR [r10+0x100]
     6c9:	00 
     6ca:	48 c7 00 01 00 00 00 	mov    QWORD PTR [rax],0x1
     6d1:	c7 40 08 80 62 17 00 	mov    DWORD PTR [rax+0x8],0x176280
     6d8:	44 89 60 0c          	mov    DWORD PTR [rax+0xc],r12d
     6dc:	4c 8b d0             	mov    r10,rax
     6df:	49 83 c2 10          	add    r10,0x10
     6e3:	c5 fd ef c0          	vpxor  ymm0,ymm0,ymm0
     6e7:	c4 c1 79 d6 02       	vmovq  QWORD PTR [r10],xmm0
     6ec:	48 8b e8             	mov    rbp,rax
     6ef:	48 8b f5             	mov    rsi,rbp
     6f2:	48 8b 54 24 20       	mov    rdx,QWORD PTR [rsp+0x20]
     6f7:	e8 c4 2b 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     6fc:	0f 1f 84 00 94 07 00 	nop    DWORD PTR [rax+rax*1+0x10000794]
     703:	10 
     704:	48 89 6c 24 20       	mov    QWORD PTR [rsp+0x20],rbp
     709:	48 8b 7c 24 08       	mov    rdi,QWORD PTR [rsp+0x8]
     70e:	48 85 ff             	test   rdi,rdi
     711:	0f 8e 62 08 00 00    	jle    f79 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xef9>
     717:	33 f6                	xor    esi,esi
     719:	33 c9                	xor    ecx,ecx
     71b:	33 db                	xor    ebx,ebx
     71d:	45 33 c0             	xor    r8d,r8d
     720:	45 33 c9             	xor    r9d,r9d
     723:	45 33 ed             	xor    r13d,r13d
     726:	e9 8f 01 00 00       	jmp    8ba <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x83a>
     72b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
     730:	45 33 c0             	xor    r8d,r8d
     733:	49 63 d8             	movsxd rbx,r8d
     736:	49 63 fa             	movsxd rdi,r10d
     739:	48 c1 e2 20          	shl    rdx,0x20
     73d:	49 b8 00 00 00 00 78 	movabs r8,0x7800000000
     744:	00 00 00 
     747:	49 03 d0             	add    rdx,r8
     74a:	48 0b da             	or     rbx,rdx
     74d:	48 8b f7             	mov    rsi,rdi
     750:	48 03 74 24 58       	add    rsi,QWORD PTR [rsp+0x58]
     755:	4c 8b c7             	mov    r8,rdi
     758:	49 c1 e0 0d          	shl    r8,0xd
     75c:	4c 03 44 24 50       	add    r8,QWORD PTR [rsp+0x50]
     761:	48 c1 e7 04          	shl    rdi,0x4
     765:	48 03 7c 24 38       	add    rdi,QWORD PTR [rsp+0x38]
     76a:	48 03 fe             	add    rdi,rsi
     76d:	49 b9 00 00 00 00 00 	movabs r9,0x3000000000000000
     774:	00 00 30 
     777:	49 03 f9             	add    rdi,r9
     77a:	4c 8b ce             	mov    r9,rsi
     77d:	49 81 f1 5a 5a 5a 5a 	xor    r9,0x5a5a5a5a
     784:	45 8b c9             	mov    r9d,r9d
     787:	48 ba 00 00 00 00 40 	movabs rdx,0x4000000000
     78e:	00 00 00 
     791:	4c 0b ca             	or     r9,rdx
     794:	48 8b d6             	mov    rdx,rsi
     797:	48 c1 ea 06          	shr    rdx,0x6
     79b:	0f b6 ea             	movzx  ebp,dl
     79e:	48 8b c6             	mov    rax,rsi
     7a1:	48 ba b9 e5 e4 1c 6d 	movabs rdx,0xbf58476d1ce4e5b9
     7a8:	47 58 bf 
     7ab:	48 0f af c2          	imul   rax,rdx
     7af:	48 ba 00 00 00 00 00 	movabs rdx,0x2000000000000000
     7b6:	00 00 20 
     7b9:	48 33 c2             	xor    rax,rdx
     7bc:	c4 e3 fb f0 d0 07    	rorx   rdx,rax,0x7
     7c2:	48 8b c6             	mov    rax,rsi
     7c5:	49 bd 00 00 00 00 00 	movabs r13,0x1000000000000000
     7cc:	00 00 10 
     7cf:	49 03 c5             	add    rax,r13
     7d2:	48 c1 e8 33          	shr    rax,0x33
     7d6:	49 0b c0             	or     rax,r8
     7d9:	4c 8b c6             	mov    r8,rsi
     7dc:	49 bd 15 7c 4a 7f b9 	movabs r13,0x9e3779b97f4a7c15
     7e3:	79 37 9e 
     7e6:	4d 0f af c5          	imul   r8,r13
     7ea:	4c 33 44 24 28       	xor    r8,QWORD PTR [rsp+0x28]
     7ef:	4c 33 c0             	xor    r8,rax
     7f2:	4c 33 c2             	xor    r8,rdx
     7f5:	49 33 f8             	xor    rdi,r8
     7f8:	48 6b d6 25          	imul   rdx,rsi,0x25
     7fc:	48 83 c2 25          	add    rdx,0x25
     800:	48 81 e2 ff 0f 00 00 	and    rdx,0xfff
     807:	48 8d 46 01          	lea    rax,[rsi+0x1]
     80b:	48 83 e6 3f          	and    rsi,0x3f
     80f:	48 c1 e6 20          	shl    rsi,0x20
     813:	48 0b ee             	or     rbp,rsi
     816:	48 33 fd             	xor    rdi,rbp
     819:	48 33 fb             	xor    rdi,rbx
     81c:	49 33 f9             	xor    rdi,r9
     81f:	48 33 cf             	xor    rcx,rdi
     822:	48 8b f0             	mov    rsi,rax
     825:	48 83 e6 7f          	and    rsi,0x7f
     829:	41 ff c2             	inc    r10d
     82c:	45 3b d3             	cmp    r10d,r11d
     82f:	7d 2f                	jge    860 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x7e0>
     831:	48 85 f6             	test   rsi,rsi
     834:	74 1f                	je     855 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x7d5>
     836:	44 8b ca             	mov    r9d,edx
     839:	41 83 c1 78          	add    r9d,0x78
     83d:	41 81 f9 ac 0d 00 00 	cmp    r9d,0xdac
     844:	0f 8e e6 fe ff ff    	jle    730 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6b0>
     84a:	41 b8 02 00 00 00    	mov    r8d,0x2
     850:	e9 de fe ff ff       	jmp    733 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6b3>
     855:	41 b8 01 00 00 00    	mov    r8d,0x1
     85b:	e9 d3 fe ff ff       	jmp    733 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x6b3>
     860:	4d 8b 5f 30          	mov    r11,QWORD PTR [r15+0x30]
     864:	41 85 03             	test   DWORD PTR [r11],eax
     867:	44 3b 54 24 04       	cmp    r10d,DWORD PTR [rsp+0x4]
     86c:	7d 2d                	jge    89b <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x81b>
     86e:	44 8b 5c 24 04       	mov    r11d,DWORD PTR [rsp+0x4]
     873:	45 2b da             	sub    r11d,r10d
     876:	44 8b 44 24 04       	mov    r8d,DWORD PTR [rsp+0x4]
     87b:	45 33 c9             	xor    r9d,r9d
     87e:	45 3b c2             	cmp    r8d,r10d
     881:	45 0f 4c d9          	cmovl  r11d,r9d
     885:	41 81 fb e8 03 00 00 	cmp    r11d,0x3e8
     88c:	41 b8 e8 03 00 00    	mov    r8d,0x3e8
     892:	45 0f 47 d8          	cmova  r11d,r8d
     896:	45 03 da             	add    r11d,r10d
     899:	eb 96                	jmp    831 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x7b1>
     89b:	48 3b 44 24 08       	cmp    rax,QWORD PTR [rsp+0x8]
     8a0:	0f 8d 94 01 00 00    	jge    a3a <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9ba>
     8a6:	4c 8b c8             	mov    r9,rax
     8a9:	49 c1 e1 0d          	shl    r9,0xd
     8ad:	4c 8b c0             	mov    r8,rax
     8b0:	49 c1 e0 04          	shl    r8,0x4
     8b4:	48 8b da             	mov    rbx,rdx
     8b7:	4c 8b e8             	mov    r13,rax
     8ba:	48 85 f6             	test   rsi,rsi
     8bd:	0f 84 6c 01 00 00    	je     a2f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9af>
     8c3:	44 8b d3             	mov    r10d,ebx
     8c6:	41 83 c2 78          	add    r10d,0x78
     8ca:	41 81 fa ac 0d 00 00 	cmp    r10d,0xdac
     8d1:	0f 8f 4d 01 00 00    	jg     a24 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9a4>
     8d7:	45 33 db             	xor    r11d,r11d
     8da:	4c 89 4c 24 50       	mov    QWORD PTR [rsp+0x50],r9
     8df:	4c 89 44 24 38       	mov    QWORD PTR [rsp+0x38],r8
     8e4:	49 8b 7f 30          	mov    rdi,QWORD PTR [r15+0x30]
     8e8:	49 6b d5 25          	imul   rdx,r13,0x25
     8ec:	48 83 c2 25          	add    rdx,0x25
     8f0:	48 81 e2 ff 0f 00 00 	and    rdx,0xfff
     8f7:	4d 63 d3             	movsxd r10,r11d
     8fa:	4c 8b 5c 24 08       	mov    r11,QWORD PTR [rsp+0x8]
     8ff:	4d 2b dd             	sub    r11,r13
     902:	4c 8b 4c 24 08       	mov    r9,QWORD PTR [rsp+0x8]
     907:	45 33 c0             	xor    r8d,r8d
     90a:	4d 3b cd             	cmp    r9,r13
     90d:	4d 0f 4c d8          	cmovl  r11,r8
     911:	49 81 fb fd ff ff 7f 	cmp    r11,0x7ffffffd
     918:	41 b8 fd ff ff 7f    	mov    r8d,0x7ffffffd
     91e:	4d 0f 47 d8          	cmova  r11,r8
     922:	45 8b db             	mov    r11d,r11d
     925:	44 89 5c 24 04       	mov    DWORD PTR [rsp+0x4],r11d
     92a:	49 8b ed             	mov    rbp,r13
     92d:	48 83 e5 3f          	and    rbp,0x3f
     931:	48 c1 e5 20          	shl    rbp,0x20
     935:	4d 8b dd             	mov    r11,r13
     938:	49 81 f3 5a 5a 5a 5a 	xor    r11,0x5a5a5a5a
     93f:	45 8b db             	mov    r11d,r11d
     942:	45 8b c3             	mov    r8d,r11d
     945:	49 bb 00 00 00 00 40 	movabs r11,0x4000000000
     94c:	00 00 00 
     94f:	4d 0b c3             	or     r8,r11
     952:	4d 8b dd             	mov    r11,r13
     955:	49 c1 eb 06          	shr    r11,0x6
     959:	45 0f b6 db          	movzx  r11d,r11b
     95d:	49 0b eb             	or     rbp,r11
     960:	4d 8b dd             	mov    r11,r13
     963:	49 c1 e3 0d          	shl    r11,0xd
     967:	4d 8b cd             	mov    r9,r13
     96a:	49 c1 e1 04          	shl    r9,0x4
     96e:	4d 03 cd             	add    r9,r13
     971:	48 be 00 00 00 00 00 	movabs rsi,0x3000000000000000
     978:	00 00 30 
     97b:	4c 03 ce             	add    r9,rsi
     97e:	49 8d 45 01          	lea    rax,[r13+0x1]
     982:	48 c1 e3 20          	shl    rbx,0x20
     986:	48 be 00 00 00 00 78 	movabs rsi,0x7800000000
     98d:	00 00 00 
     990:	48 03 de             	add    rbx,rsi
     993:	49 0b da             	or     rbx,r10
     996:	48 8b f0             	mov    rsi,rax
     999:	48 83 e6 7f          	and    rsi,0x7f
     99d:	4d 8b f5             	mov    r14,r13
     9a0:	49 ba 00 00 00 00 00 	movabs r10,0x1000000000000000
     9a7:	00 00 10 
     9aa:	4d 03 f2             	add    r14,r10
     9ad:	49 c1 ee 33          	shr    r14,0x33
     9b1:	4d 0b f3             	or     r14,r11
     9b4:	4d 8b dd             	mov    r11,r13
     9b7:	49 ba b9 e5 e4 1c 6d 	movabs r10,0xbf58476d1ce4e5b9
     9be:	47 58 bf 
     9c1:	4d 0f af da          	imul   r11,r10
     9c5:	49 ba 00 00 00 00 00 	movabs r10,0x2000000000000000
     9cc:	00 00 20 
     9cf:	4d 33 da             	xor    r11,r10
     9d2:	c4 43 fb f0 db 07    	rorx   r11,r11,0x7
     9d8:	4d 8b d5             	mov    r10,r13
     9db:	4c 89 6c 24 58       	mov    QWORD PTR [rsp+0x58],r13
     9e0:	49 bd 15 7c 4a 7f b9 	movabs r13,0x9e3779b97f4a7c15
     9e7:	79 37 9e 
     9ea:	4d 0f af d5          	imul   r10,r13
     9ee:	4c 33 54 24 28       	xor    r10,QWORD PTR [rsp+0x28]
     9f3:	4d 33 f2             	xor    r14,r10
     9f6:	4d 33 de             	xor    r11,r14
     9f9:	4d 33 d9             	xor    r11,r9
     9fc:	49 33 eb             	xor    rbp,r11
     9ff:	48 33 eb             	xor    rbp,rbx
     a02:	4c 33 c5             	xor    r8,rbp
     a05:	49 33 c8             	xor    rcx,r8
     a08:	85 07                	test   DWORD PTR [rdi],eax
     a0a:	44 8b 54 24 04       	mov    r10d,DWORD PTR [rsp+0x4]
     a0f:	41 83 fa 01          	cmp    r10d,0x1
     a13:	0f 8e 82 fe ff ff    	jle    89b <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x81b>
     a19:	41 ba 01 00 00 00    	mov    r10d,0x1
     a1f:	e9 4a fe ff ff       	jmp    86e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x7ee>
     a24:	41 bb 02 00 00 00    	mov    r11d,0x2
     a2a:	e9 ab fe ff ff       	jmp    8da <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x85a>
     a2f:	41 bb 01 00 00 00    	mov    r11d,0x1
     a35:	e9 a0 fe ff ff       	jmp    8da <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x85a>
     a3a:	48 8b 7c 24 08       	mov    rdi,QWORD PTR [rsp+0x8]
     a3f:	4c 8b 4c 24 10       	mov    r9,QWORD PTR [rsp+0x10]
     a44:	45 8b 59 0c          	mov    r11d,DWORD PTR [r9+0xc]
     a48:	45 85 db             	test   r11d,r11d
     a4b:	0f 86 d9 00 00 00    	jbe    b2a <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xaaa>
     a51:	41 8d 5b ff          	lea    ebx,[r11-0x1]
     a55:	41 3b db             	cmp    ebx,r11d
     a58:	0f 83 fa 06 00 00    	jae    1158 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x10d8>
     a5e:	45 8b 41 10          	mov    r8d,DWORD PTR [r9+0x10]
     a62:	49 8b 50 10          	mov    rdx,QWORD PTR [r8+0x10]
     a66:	48 3b d7             	cmp    rdx,rdi
     a69:	0f 84 f9 02 00 00    	je     d68 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xce8>
     a6f:	45 33 c0             	xor    r8d,r8d
     a72:	83 fb 01             	cmp    ebx,0x1
     a75:	0f 8e 88 00 00 00    	jle    b03 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa83>
     a7b:	ba d0 07 00 00       	mov    edx,0x7d0
     a80:	4d 8b d1             	mov    r10,r9
     a83:	41 8b c0             	mov    eax,r8d
     a86:	41 8b f3             	mov    esi,r11d
     a89:	2b 34 24             	sub    esi,DWORD PTR [rsp]
     a8c:	ff ce                	dec    esi
     a8e:	45 33 c9             	xor    r9d,r9d
     a91:	3b 1c 24             	cmp    ebx,DWORD PTR [rsp]
     a94:	41 0f 4c f1          	cmovl  esi,r9d
     a98:	81 fe d0 07 00 00    	cmp    esi,0x7d0
     a9e:	0f 47 f2             	cmova  esi,edx
     aa1:	03 34 24             	add    esi,DWORD PTR [rsp]
     aa4:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
     aaa:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
     ab0:	44 8b 0c 24          	mov    r9d,DWORD PTR [rsp]
     ab4:	47 8b 44 8a 10       	mov    r8d,DWORD PTR [r10+r9*4+0x10]
     ab9:	4d 8b 48 10          	mov    r9,QWORD PTR [r8+0x10]
     abd:	4c 3b cf             	cmp    r9,rdi
     ac0:	0f 84 59 01 00 00    	je     c1f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb9f>
     ac6:	33 c0                	xor    eax,eax
     ac8:	44 8b 04 24          	mov    r8d,DWORD PTR [rsp]
     acc:	47 8b 44 82 14       	mov    r8d,DWORD PTR [r10+r8*4+0x14]
     ad1:	4d 8b 48 10          	mov    r9,QWORD PTR [r8+0x10]
     ad5:	4c 3b cf             	cmp    r9,rdi
     ad8:	0f 84 53 01 00 00    	je     c31 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xbb1>
     ade:	33 c0                	xor    eax,eax
     ae0:	44 8b 0c 24          	mov    r9d,DWORD PTR [rsp]
     ae4:	41 83 c1 02          	add    r9d,0x2
     ae8:	44 89 0c 24          	mov    DWORD PTR [rsp],r9d
     aec:	44 3b ce             	cmp    r9d,esi
     aef:	7c bf                	jl     ab0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa30>
     af1:	4d 8b 47 30          	mov    r8,QWORD PTR [r15+0x30]
     af5:	41 85 00             	test   DWORD PTR [r8],eax
     af8:	44 3b cb             	cmp    r9d,ebx
     afb:	7c 89                	jl     a86 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa06>
     afd:	4d 8b ca             	mov    r9,r10
     b00:	44 8b c0             	mov    r8d,eax
     b03:	8b 14 24             	mov    edx,DWORD PTR [rsp]
     b06:	41 3b d3             	cmp    edx,r11d
     b09:	7d 25                	jge    b30 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xab0>
     b0b:	90                   	nop
     b0c:	45 8b 54 91 10       	mov    r10d,DWORD PTR [r9+rdx*4+0x10]
     b11:	49 8b 5a 10          	mov    rbx,QWORD PTR [r10+0x10]
     b15:	48 3b df             	cmp    rbx,rdi
     b18:	0f 84 25 01 00 00    	je     c43 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xbc3>
     b1e:	45 33 c0             	xor    r8d,r8d
     b21:	ff c2                	inc    edx
     b23:	41 3b d3             	cmp    edx,r11d
     b26:	7c e4                	jl     b0c <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa8c>
     b28:	eb 06                	jmp    b30 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xab0>
     b2a:	41 b8 01 00 00 00    	mov    r8d,0x1
     b30:	49 8b 87 c8 01 00 00 	mov    rax,QWORD PTR [r15+0x1c8]
     b37:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
     b3c:	4c 2b 54 24 28       	sub    r10,QWORD PTR [rsp+0x28]
     b41:	48 8b c8             	mov    rcx,rax
     b44:	48 83 c1 40          	add    rcx,0x40
     b48:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
     b4c:	c4 e1 fb 2a c7       	vcvtsi2sd xmm0,xmm0,rdi
     b51:	c5 f1 ef c9          	vpxor  xmm1,xmm1,xmm1
     b55:	c4 c1 f3 2a ca       	vcvtsi2sd xmm1,xmm1,r10
     b5a:	c5 f3 5e 15 fe f4 ff 	vdivsd xmm2,xmm1,QWORD PTR [rip+0xfffffffffffff4fe]        # 60 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;-0x20>
     b61:	ff 
     b62:	c5 f3 5e 0d fe f4 ff 	vdivsd xmm1,xmm1,QWORD PTR [rip+0xfffffffffffff4fe]        # 68 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;-0x18>
     b69:	ff 
     b6a:	c5 fb 5e 05 ee f4 ff 	vdivsd xmm0,xmm0,QWORD PTR [rip+0xfffffffffffff4ee]        # 60 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;-0x20>
     b71:	ff 
     b72:	c5 fb 5e c9          	vdivsd xmm1,xmm0,xmm1
     b76:	49 3b 8f d8 01 00 00 	cmp    rcx,QWORD PTR [r15+0x1d8]
     b7d:	0f 83 84 03 00 00    	jae    f07 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe87>
     b83:	49 89 8f c8 01 00 00 	mov    QWORD PTR [r15+0x1c8],rcx
     b8a:	4c 8b d0             	mov    r10,rax
     b8d:	49 83 c2 10          	add    r10,0x10
     b91:	48 c7 00 01 00 00 00 	mov    QWORD PTR [rax],0x1
     b98:	0f 18 81 00 01 00 00 	prefetchnta BYTE PTR [rcx+0x100]
     b9f:	c7 40 08 00 60 04 01 	mov    DWORD PTR [rax+0x8],0x1046000
     ba6:	44 89 60 0c          	mov    DWORD PTR [rax+0xc],r12d
     baa:	c5 fd ef c0          	vpxor  ymm0,ymm0,ymm0
     bae:	62 d1 fe 28 7f 02    	vmovdqu64 YMMWORD PTR [r10],ymm0
     bb4:	62 d1 fe 08 7f 42 02 	vmovdqu64 XMMWORD PTR [r10+0x20],xmm0
     bbb:	48 8b 5c 24 40       	mov    rbx,QWORD PTR [rsp+0x40]
     bc0:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
     bc5:	49 2b 5a 10          	sub    rbx,QWORD PTR [r10+0x10]
     bc9:	48 8b 4c 24 48       	mov    rcx,QWORD PTR [rsp+0x48]
     bce:	49 2b 4a 18          	sub    rcx,QWORD PTR [r10+0x18]
     bd2:	45 85 db             	test   r11d,r11d
     bd5:	0f 86 01 05 00 00    	jbe    10dc <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x105c>
     bdb:	45 8b 59 10          	mov    r11d,DWORD PTR [r9+0x10]
     bdf:	4d 8b 53 18          	mov    r10,QWORD PTR [r11+0x18]
     be3:	4c 89 50 30          	mov    QWORD PTR [rax+0x30],r10
     be7:	44 88 40 0c          	mov    BYTE PTR [rax+0xc],r8b
     beb:	48 89 48 28          	mov    QWORD PTR [rax+0x28],rcx
     bef:	48 89 58 20          	mov    QWORD PTR [rax+0x20],rbx
     bf3:	c5 fb 11 50 10       	vmovsd QWORD PTR [rax+0x10],xmm2
     bf8:	c5 fb 11 48 18       	vmovsd QWORD PTR [rax+0x18],xmm1
     bfd:	4c 8b 4c 24 20       	mov    r9,QWORD PTR [rsp+0x20]
     c02:	4c 8d 40 38          	lea    r8,[rax+0x38]
     c06:	4d 8b d1             	mov    r10,r9
     c09:	45 89 10             	mov    DWORD PTR [r8],r10d
     c0c:	48 81 c4 80 00 00 00 	add    rsp,0x80
     c13:	5d                   	pop    rbp
     c14:	49 3b 67 28          	cmp    rsp,QWORD PTR [r15+0x28]
     c18:	0f 87 42 08 00 00    	ja     1460 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13e0>
     c1e:	c3                   	ret
     c1f:	4d 8b 40 18          	mov    r8,QWORD PTR [r8+0x18]
     c23:	4c 3b c1             	cmp    r8,rcx
     c26:	0f 85 9a fe ff ff    	jne    ac6 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa46>
     c2c:	e9 97 fe ff ff       	jmp    ac8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa48>
     c31:	4d 8b 40 18          	mov    r8,QWORD PTR [r8+0x18]
     c35:	4c 3b c1             	cmp    r8,rcx
     c38:	0f 85 a0 fe ff ff    	jne    ade <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa5e>
     c3e:	e9 9d fe ff ff       	jmp    ae0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa60>
     c43:	4d 8b 52 18          	mov    r10,QWORD PTR [r10+0x18]
     c47:	4c 3b d1             	cmp    r10,rcx
     c4a:	0f 85 ce fe ff ff    	jne    b1e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xa9e>
     c50:	e9 cc fe ff ff       	jmp    b21 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xaa1>
     c55:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
     c5a:	4d 85 d2             	test   r10,r10
     c5d:	0f 84 49 05 00 00    	je     11ac <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x112c>
     c63:	4c 89 54 24 50       	mov    QWORD PTR [rsp+0x50],r10
     c68:	49 8b f2             	mov    rsi,r10
     c6b:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
     c70:	66 66 90             	data16 xchg ax,ax
     c73:	e8 48 26 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     c78:	0f 1f 84 00 10 0d 00 	nop    DWORD PTR [rax+rax*1+0x14000d10]
     c7f:	14 
     c80:	85 c0                	test   eax,eax
     c82:	0f 84 f8 00 00 00    	je     d80 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xd00>
     c88:	49 8b 87 c8 01 00 00 	mov    rax,QWORD PTR [r15+0x1c8]
     c8f:	4c 8b d0             	mov    r10,rax
     c92:	49 83 c2 18          	add    r10,0x18
     c96:	4d 3b 97 d8 01 00 00 	cmp    r10,QWORD PTR [r15+0x1d8]
     c9d:	0f 83 dd 02 00 00    	jae    f80 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xf00>
     ca3:	4d 89 97 c8 01 00 00 	mov    QWORD PTR [r15+0x1c8],r10
     caa:	41 0f 18 82 00 01 00 	prefetchnta BYTE PTR [r10+0x100]
     cb1:	00 
     cb2:	48 c7 00 01 00 00 00 	mov    QWORD PTR [rax],0x1
     cb9:	c7 40 08 80 62 17 00 	mov    DWORD PTR [rax+0x8],0x176280
     cc0:	44 89 60 0c          	mov    DWORD PTR [rax+0xc],r12d
     cc4:	4c 8b d0             	mov    r10,rax
     cc7:	49 83 c2 10          	add    r10,0x10
     ccb:	c5 fd ef c0          	vpxor  ymm0,ymm0,ymm0
     ccf:	c4 c1 79 d6 02       	vmovq  QWORD PTR [r10],xmm0
     cd4:	4c 8b d0             	mov    r10,rax
     cd7:	49 8b ea             	mov    rbp,r10
     cda:	49 8b f2             	mov    rsi,r10
     cdd:	48 8b 54 24 38       	mov    rdx,QWORD PTR [rsp+0x38]
     ce2:	90                   	nop
     ce3:	e8 d8 25 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     ce8:	0f 1f 84 00 80 0d 00 	nop    DWORD PTR [rax+rax*1+0x15000d80]
     cef:	15 
     cf0:	48 89 6c 24 20       	mov    QWORD PTR [rsp+0x20],rbp
     cf5:	e9 0f fa ff ff       	jmp    709 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x689>
     cfa:	be e4 ff ff ff       	mov    esi,0xffffffe4
     cff:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
     d04:	4c 8b 5c 24 20       	mov    r11,QWORD PTR [rsp+0x20]
     d09:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
     d0d:	4c 8b 5c 24 40       	mov    r11,QWORD PTR [rsp+0x40]
     d12:	4c 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],r11
     d17:	4c 8b 5c 24 38       	mov    r11,QWORD PTR [rsp+0x38]
     d1c:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
     d21:	44 89 44 24 50       	mov    DWORD PTR [rsp+0x50],r8d
     d26:	44 89 54 24 54       	mov    DWORD PTR [rsp+0x54],r10d
     d2b:	e8 90 6b 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
     d30:	0f 1f 84 00 c8 0d 00 	nop    DWORD PTR [rax+rax*1+0x16000dc8]
     d37:	16 
     d38:	be f6 ff ff ff       	mov    esi,0xfffffff6
     d3d:	48 8b 6c 24 30       	mov    rbp,QWORD PTR [rsp+0x30]
     d42:	90                   	nop
     d43:	e8 78 6b 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
     d48:	0f 1f 84 00 e0 0d 00 	nop    DWORD PTR [rax+rax*1+0x17000de0]
     d4f:	17 
     d50:	be f6 ff ff ff       	mov    esi,0xfffffff6
     d55:	48 8b 6c 24 30       	mov    rbp,QWORD PTR [rsp+0x30]
     d5a:	90                   	nop
     d5b:	e8 60 6b 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
     d60:	0f 1f 84 00 f8 0d 00 	nop    DWORD PTR [rax+rax*1+0x18000df8]
     d67:	18 
     d68:	4d 8b 50 18          	mov    r10,QWORD PTR [r8+0x18]
     d6c:	4c 3b d1             	cmp    r10,rcx
     d6f:	0f 85 fa fc ff ff    	jne    a6f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9ef>
     d75:	41 b8 01 00 00 00    	mov    r8d,0x1
     d7b:	e9 f2 fc ff ff       	jmp    a72 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9f2>
     d80:	48 8b 74 24 38       	mov    rsi,QWORD PTR [rsp+0x38]
     d85:	66 90                	xchg   ax,ax
     d87:	e8 34 25 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     d8c:	0f 1f 84 00 24 0e 00 	nop    DWORD PTR [rax+rax*1+0x19000e24]
     d93:	19 
     d94:	8b e8                	mov    ebp,eax
     d96:	48 8b 74 24 50       	mov    rsi,QWORD PTR [rsp+0x50]
     d9b:	e8 20 25 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     da0:	0f 1f 84 00 38 0e 00 	nop    DWORD PTR [rax+rax*1+0x1a000e38]
     da7:	1a 
     da8:	44 8b d0             	mov    r10d,eax
     dab:	44 0b d5             	or     r10d,ebp
     dae:	41 8b ea             	mov    ebp,r10d
     db1:	45 0f be da          	movsx  r11d,r10b
     db5:	44 89 5c 24 58       	mov    DWORD PTR [rsp+0x58],r11d
     dba:	48 8b 74 24 38       	mov    rsi,QWORD PTR [rsp+0x38]
     dbf:	e8 fc 24 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     dc4:	0f 1f 84 00 5c 0e 00 	nop    DWORD PTR [rax+rax*1+0x1b000e5c]
     dcb:	1b 
     dcc:	89 44 24 04          	mov    DWORD PTR [rsp+0x4],eax
     dd0:	48 8b 74 24 50       	mov    rsi,QWORD PTR [rsp+0x50]
     dd5:	66 90                	xchg   ax,ax
     dd7:	e8 e4 24 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     ddc:	0f 1f 84 00 74 0e 00 	nop    DWORD PTR [rax+rax*1+0x1c000e74]
     de3:	1c 
     de4:	03 44 24 04          	add    eax,DWORD PTR [rsp+0x4]
     de8:	85 c0                	test   eax,eax
     dea:	0f 8c d0 03 00 00    	jl     11c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1140>
     df0:	44 8b 54 24 58       	mov    r10d,DWORD PTR [rsp+0x58]
     df5:	c4 e2 29 f7 c8       	shlx   ecx,eax,r10d
     dfa:	85 c9                	test   ecx,ecx
     dfc:	0f 8c 12 04 00 00    	jl     1214 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1194>
     e02:	48 be c0 3b d0 ff 00 	movabs rsi,0xffd03bc0
     e09:	00 00 00 
     e0c:	48 ba 40 1e eb ff 00 	movabs rdx,0xffeb1e40
     e13:	00 00 00 
     e16:	90                   	nop
     e17:	e8 a4 24 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     e1c:	0f 1f 84 00 b4 0e 00 	nop    DWORD PTR [rax+rax*1+0x1d000eb4]
     e23:	1d 
     e24:	4c 8b d0             	mov    r10,rax
     e27:	44 8b 40 08          	mov    r8d,DWORD PTR [rax+0x8]
     e2b:	41 81 f8 b0 32 17 00 	cmp    r8d,0x1732b0
     e32:	0f 85 30 04 00 00    	jne    1268 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x11e8>
     e38:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     e3d:	48 8b 74 24 38       	mov    rsi,QWORD PTR [rsp+0x38]
     e42:	49 8b d2             	mov    rdx,r10
     e45:	33 c9                	xor    ecx,ecx
     e47:	44 8b 44 24 58       	mov    r8d,DWORD PTR [rsp+0x58]
     e4c:	66 66 90             	data16 xchg ax,ax
     e4f:	e8 6c 24 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     e54:	0f 1f 84 00 ec 0e 00 	nop    DWORD PTR [rax+rax*1+0x1e000eec]
     e5b:	1e 
     e5c:	48 8b 74 24 38       	mov    rsi,QWORD PTR [rsp+0x38]
     e61:	66 90                	xchg   ax,ax
     e63:	e8 58 24 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     e68:	0f 1f 84 00 00 0f 00 	nop    DWORD PTR [rax+rax*1+0x1f000f00]
     e6f:	1f 
     e70:	48 8b 74 24 50       	mov    rsi,QWORD PTR [rsp+0x50]
     e75:	48 8b 54 24 20       	mov    rdx,QWORD PTR [rsp+0x20]
     e7a:	8b c8                	mov    ecx,eax
     e7c:	44 8b 44 24 58       	mov    r8d,DWORD PTR [rsp+0x58]
     e81:	66 90                	xchg   ax,ax
     e83:	e8 38 24 86 ff       	call   ffffffffff8632c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff863240>
     e88:	0f 1f 84 00 20 0f 00 	nop    DWORD PTR [rax+rax*1+0x20000f20]
     e8f:	20 
     e90:	4d 8b 97 c8 01 00 00 	mov    r10,QWORD PTR [r15+0x1c8]
     e97:	4d 8b da             	mov    r11,r10
     e9a:	49 83 c3 18          	add    r11,0x18
     e9e:	4d 3b 9f d8 01 00 00 	cmp    r11,QWORD PTR [r15+0x1d8]
     ea5:	0f 83 11 02 00 00    	jae    10bc <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x103c>
     eab:	4d 89 9f c8 01 00 00 	mov    QWORD PTR [r15+0x1c8],r11
     eb2:	41 0f 18 83 00 01 00 	prefetchnta BYTE PTR [r11+0x100]
     eb9:	00 
     eba:	49 c7 02 01 00 00 00 	mov    QWORD PTR [r10],0x1
     ec1:	41 c7 42 08 80 62 17 	mov    DWORD PTR [r10+0x8],0x176280
     ec8:	00 
     ec9:	4d 89 62 0c          	mov    QWORD PTR [r10+0xc],r12
     ecd:	41 88 6a 10          	mov    BYTE PTR [r10+0x10],bpl
     ed1:	4c 8b 5c 24 20       	mov    r11,QWORD PTR [rsp+0x20]
     ed6:	4d 8b c3             	mov    r8,r11
     ed9:	45 89 42 14          	mov    DWORD PTR [r10+0x14],r8d
     edd:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
     ee2:	e9 22 f8 ff ff       	jmp    709 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x689>
     ee7:	33 c9                	xor    ecx,ecx
     ee9:	4c 8b cb             	mov    r9,rbx
     eec:	e9 28 f2 ff ff       	jmp    119 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x99>
     ef1:	33 ff                	xor    edi,edi
     ef3:	e9 41 f2 ff ff       	jmp    139 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb9>
     ef8:	45 33 d2             	xor    r10d,r10d
     efb:	e9 69 f2 ff ff       	jmp    169 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe9>
     f00:	33 db                	xor    ebx,ebx
     f02:	e9 80 f2 ff ff       	jmp    187 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x107>
     f07:	c5 fb 11 4c 24 10    	vmovsd QWORD PTR [rsp+0x10],xmm1
     f0d:	c5 fb 11 54 24 08    	vmovsd QWORD PTR [rsp+0x8],xmm2
     f13:	44 89 44 24 04       	mov    DWORD PTR [rsp+0x4],r8d
     f18:	44 89 1c 24          	mov    DWORD PTR [rsp],r11d
     f1c:	49 8b e9             	mov    rbp,r9
     f1f:	48 be 00 60 04 6d 00 	movabs rsi,0x6d046000
     f26:	00 00 00 
     f29:	66 90                	xchg   ax,ax
     f2b:	e8 90 60 94 ff       	call   ffffffffff946fc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff946f40>
     f30:	0f 1f 84 00 c8 0f 00 	nop    DWORD PTR [rax+rax*1+0x21000fc8]
     f37:	21 
     f38:	4c 8b cd             	mov    r9,rbp
     f3b:	44 8b 1c 24          	mov    r11d,DWORD PTR [rsp]
     f3f:	44 8b 44 24 04       	mov    r8d,DWORD PTR [rsp+0x4]
     f44:	c5 fb 10 54 24 08    	vmovsd xmm2,QWORD PTR [rsp+0x8]
     f4a:	c5 fb 10 4c 24 10    	vmovsd xmm1,QWORD PTR [rsp+0x10]
     f50:	e9 66 fc ff ff       	jmp    bbb <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xb3b>
     f55:	48 be 80 62 17 6c 00 	movabs rsi,0x6c176280
     f5c:	00 00 00 
     f5f:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
     f64:	66 66 90             	data16 xchg ax,ax
     f67:	e8 54 60 94 ff       	call   ffffffffff946fc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff946f40>
     f6c:	0f 1f 84 00 04 10 00 	nop    DWORD PTR [rax+rax*1+0x22001004]
     f73:	22 
     f74:	e9 73 f7 ff ff       	jmp    6ec <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x66c>
     f79:	33 c9                	xor    ecx,ecx
     f7b:	e9 bf fa ff ff       	jmp    a3f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x9bf>
     f80:	48 be 80 62 17 6c 00 	movabs rsi,0x6c176280
     f87:	00 00 00 
     f8a:	90                   	nop
     f8b:	e8 30 60 94 ff       	call   ffffffffff946fc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff946f40>
     f90:	0f 1f 84 00 28 10 00 	nop    DWORD PTR [rax+rax*1+0x23001028]
     f97:	23 
     f98:	e9 37 fd ff ff       	jmp    cd4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xc54>
     f9d:	be df ff ff ff       	mov    esi,0xffffffdf
     fa2:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
     fa7:	4c 8b 5c 24 20       	mov    r11,QWORD PTR [rsp+0x20]
     fac:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
     fb0:	4c 8b 5c 24 10       	mov    r11,QWORD PTR [rsp+0x10]
     fb5:	4c 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],r11
     fba:	4c 8b 5c 24 18       	mov    r11,QWORD PTR [rsp+0x18]
     fbf:	4c 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],r11
     fc4:	4c 8b 5c 24 28       	mov    r11,QWORD PTR [rsp+0x28]
     fc9:	4c 89 5c 24 18       	mov    QWORD PTR [rsp+0x18],r11
     fce:	4c 8b 5c 24 30       	mov    r11,QWORD PTR [rsp+0x30]
     fd3:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
     fd8:	4c 8b 5c 24 40       	mov    r11,QWORD PTR [rsp+0x40]
     fdd:	4c 89 5c 24 28       	mov    QWORD PTR [rsp+0x28],r11
     fe2:	4c 8b 5c 24 48       	mov    r11,QWORD PTR [rsp+0x48]
     fe7:	4c 89 5c 24 30       	mov    QWORD PTR [rsp+0x30],r11
     fec:	4c 89 54 24 48       	mov    QWORD PTR [rsp+0x48],r10
     ff1:	66 90                	xchg   ax,ax
     ff3:	e8 c8 68 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
     ff8:	0f 1f 84 00 90 10 00 	nop    DWORD PTR [rax+rax*1+0x24001090]
     fff:	24 
    1000:	be f6 ff ff ff       	mov    esi,0xfffffff6
    1005:	66 90                	xchg   ax,ax
    1007:	e8 b4 68 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    100c:	0f 1f 84 00 a4 10 00 	nop    DWORD PTR [rax+rax*1+0x250010a4]
    1013:	25 
    1014:	be be ff ff ff       	mov    esi,0xffffffbe
    1019:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    101e:	4c 8b 5c 24 20       	mov    r11,QWORD PTR [rsp+0x20]
    1023:	4c 89 1c 24          	mov    QWORD PTR [rsp],r11
    1027:	48 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],rcx
    102c:	48 89 7c 24 10       	mov    QWORD PTR [rsp+0x10],rdi
    1031:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    1036:	48 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],rbx
    103b:	4c 89 6c 24 30       	mov    QWORD PTR [rsp+0x30],r13
    1040:	66 66 90             	data16 xchg ax,ax
    1043:	e8 78 68 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1048:	0f 1f 84 00 e0 10 00 	nop    DWORD PTR [rax+rax*1+0x260010e0]
    104f:	26 
    1050:	4c 8b c5             	mov    r8,rbp
    1053:	48 8b 1c 24          	mov    rbx,QWORD PTR [rsp]
    1057:	eb 0a                	jmp    1063 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xfe3>
    1059:	48 8b 1c 24          	mov    rbx,QWORD PTR [rsp]
    105d:	eb 04                	jmp    1063 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xfe3>
    105f:	48 8b 1c 24          	mov    rbx,QWORD PTR [rsp]
    1063:	be 85 ff ff ff       	mov    esi,0xffffff85
    1068:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    106d:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
    1072:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    1076:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
    107b:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    1080:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1085:	4c 89 6c 24 18       	mov    QWORD PTR [rsp+0x18],r13
    108a:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
    108f:	4c 89 44 24 28       	mov    QWORD PTR [rsp+0x28],r8
    1094:	4c 89 74 24 30       	mov    QWORD PTR [rsp+0x30],r14
    1099:	66 90                	xchg   ax,ax
    109b:	e8 20 68 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    10a0:	0f 1f 84 00 38 11 00 	nop    DWORD PTR [rax+rax*1+0x27001138]
    10a7:	27 
    10a8:	be f6 ff ff ff       	mov    esi,0xfffffff6
    10ad:	66 90                	xchg   ax,ax
    10af:	e8 0c 68 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    10b4:	0f 1f 84 00 4c 11 00 	nop    DWORD PTR [rax+rax*1+0x2800114c]
    10bb:	28 
    10bc:	48 be 80 62 17 6c 00 	movabs rsi,0x6c176280
    10c3:	00 00 00 
    10c6:	90                   	nop
    10c7:	e8 f4 5e 94 ff       	call   ffffffffff946fc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff946f40>
    10cc:	0f 1f 84 00 64 11 00 	nop    DWORD PTR [rax+rax*1+0x29001164]
    10d3:	29 
    10d4:	4c 8b d0             	mov    r10,rax
    10d7:	e9 f1 fd ff ff       	jmp    ecd <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xe4d>
    10dc:	be e4 ff ff ff       	mov    esi,0xffffffe4
    10e1:	48 8b 6c 24 20       	mov    rbp,QWORD PTR [rsp+0x20]
    10e6:	48 89 1c 24          	mov    QWORD PTR [rsp],rbx
    10ea:	48 89 4c 24 08       	mov    QWORD PTR [rsp+0x8],rcx
    10ef:	4c 89 4c 24 10       	mov    QWORD PTR [rsp+0x10],r9
    10f4:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
    10f9:	c5 fb 11 54 24 28    	vmovsd QWORD PTR [rsp+0x28],xmm2
    10ff:	c5 fb 11 4c 24 30    	vmovsd QWORD PTR [rsp+0x30],xmm1
    1105:	44 89 44 24 38       	mov    DWORD PTR [rsp+0x38],r8d
    110a:	90                   	nop
    110b:	e8 b0 67 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1110:	0f 1f 84 00 a8 11 00 	nop    DWORD PTR [rax+rax*1+0x2a0011a8]
    1117:	2a 
    1118:	be 6e ff ff ff       	mov    esi,0xffffff6e
    111d:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    1122:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
    1127:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    112b:	48 89 7c 24 08       	mov    QWORD PTR [rsp+0x8],rdi
    1130:	48 89 5c 24 10       	mov    QWORD PTR [rsp+0x10],rbx
    1135:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    113a:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    113f:	44 8b 5c 24 38       	mov    r11d,DWORD PTR [rsp+0x38]
    1144:	44 89 5c 24 2c       	mov    DWORD PTR [rsp+0x2c],r11d
    1149:	66 90                	xchg   ax,ax
    114b:	e8 70 67 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1150:	0f 1f 84 00 e8 11 00 	nop    DWORD PTR [rax+rax*1+0x2b0011e8]
    1157:	2b 
    1158:	be 6e ff ff ff       	mov    esi,0xffffff6e
    115d:	48 8b 6c 24 20       	mov    rbp,QWORD PTR [rsp+0x20]
    1162:	48 89 3c 24          	mov    QWORD PTR [rsp],rdi
    1166:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    116b:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1170:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    1175:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    117a:	48 89 4c 24 28       	mov    QWORD PTR [rsp+0x28],rcx
    117f:	4c 89 4c 24 30       	mov    QWORD PTR [rsp+0x30],r9
    1184:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
    1189:	4c 89 54 24 38       	mov    QWORD PTR [rsp+0x38],r10
    118e:	4c 8b 54 24 48       	mov    r10,QWORD PTR [rsp+0x48]
    1193:	4c 89 54 24 40       	mov    QWORD PTR [rsp+0x40],r10
    1198:	44 89 5c 24 4c       	mov    DWORD PTR [rsp+0x4c],r11d
    119d:	66 90                	xchg   ax,ax
    119f:	e8 1c 67 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    11a4:	0f 1f 84 00 3c 12 00 	nop    DWORD PTR [rax+rax*1+0x2c00123c]
    11ab:	2c 
    11ac:	be f6 ff ff ff       	mov    esi,0xfffffff6
    11b1:	66 90                	xchg   ax,ax
    11b3:	e8 08 67 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    11b8:	0f 1f 84 00 50 12 00 	nop    DWORD PTR [rax+rax*1+0x2d001250]
    11bf:	2d 
    11c0:	be 13 00 00 00       	mov    esi,0x13
    11c5:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    11ca:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    11cf:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    11d3:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    11d8:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    11dd:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    11e2:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    11e7:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    11ec:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    11f1:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
    11f6:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    11fb:	4c 8b 54 24 38       	mov    r10,QWORD PTR [rsp+0x38]
    1200:	4c 89 54 24 30       	mov    QWORD PTR [rsp+0x30],r10
    1205:	66 90                	xchg   ax,ax
    1207:	e8 b4 66 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    120c:	0f 1f 84 00 a4 12 00 	nop    DWORD PTR [rax+rax*1+0x2e0012a4]
    1213:	2e 
    1214:	be 13 00 00 00       	mov    esi,0x13
    1219:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    121e:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1223:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    1227:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    122c:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1231:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    1236:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    123b:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    1240:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    1245:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
    124a:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    124f:	4c 8b 54 24 38       	mov    r10,QWORD PTR [rsp+0x38]
    1254:	4c 89 54 24 30       	mov    QWORD PTR [rsp+0x30],r10
    1259:	66 90                	xchg   ax,ax
    125b:	e8 60 66 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1260:	0f 1f 84 00 f8 12 00 	nop    DWORD PTR [rax+rax*1+0x2f0012f8]
    1267:	2f 
    1268:	be de ff ff ff       	mov    esi,0xffffffde
    126d:	48 8b e8             	mov    rbp,rax
    1270:	66 66 90             	data16 xchg ax,ax
    1273:	e8 48 66 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1278:	0f 1f 84 00 10 13 00 	nop    DWORD PTR [rax+rax*1+0x30001310]
    127f:	30 
    1280:	be de ff ff ff       	mov    esi,0xffffffde
    1285:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    128a:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    128f:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    1293:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    1298:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    129d:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    12a2:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    12a7:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    12ac:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    12b1:	66 90                	xchg   ax,ax
    12b3:	e8 08 66 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    12b8:	0f 1f 84 00 50 13 00 	nop    DWORD PTR [rax+rax*1+0x31001350]
    12bf:	31 
    12c0:	be f6 ff ff ff       	mov    esi,0xfffffff6
    12c5:	41 8b ea             	mov    ebp,r10d
    12c8:	66 66 90             	data16 xchg ax,ax
    12cb:	e8 f0 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    12d0:	0f 1f 84 00 68 13 00 	nop    DWORD PTR [rax+rax*1+0x32001368]
    12d7:	32 
    12d8:	be f6 ff ff ff       	mov    esi,0xfffffff6
    12dd:	66 90                	xchg   ax,ax
    12df:	e8 dc 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    12e4:	0f 1f 84 00 7c 13 00 	nop    DWORD PTR [rax+rax*1+0x3300137c]
    12eb:	33 
    12ec:	be f4 ff ff ff       	mov    esi,0xfffffff4
    12f1:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    12f6:	4c 8b 54 24 20       	mov    r10,QWORD PTR [rsp+0x20]
    12fb:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    12ff:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1304:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1309:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    130e:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    1313:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    1318:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    131d:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    1322:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    1327:	e8 94 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    132c:	0f 1f 84 00 c4 13 00 	nop    DWORD PTR [rax+rax*1+0x340013c4]
    1333:	34 
    1334:	be f6 ff ff ff       	mov    esi,0xfffffff6
    1339:	66 90                	xchg   ax,ax
    133b:	e8 80 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1340:	0f 1f 84 00 d8 13 00 	nop    DWORD PTR [rax+rax*1+0x350013d8]
    1347:	35 
    1348:	be f4 ff ff ff       	mov    esi,0xfffffff4
    134d:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    1352:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    1357:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    135b:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    1360:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    1365:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    136a:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    136f:	e8 4c 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1374:	0f 1f 84 00 0c 14 00 	nop    DWORD PTR [rax+rax*1+0x3600140c]
    137b:	36 
    137c:	be f6 ff ff ff       	mov    esi,0xfffffff6
    1381:	66 90                	xchg   ax,ax
    1383:	e8 38 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1388:	0f 1f 84 00 20 14 00 	nop    DWORD PTR [rax+rax*1+0x37001420]
    138f:	37 
    1390:	be f6 ff ff ff       	mov    esi,0xfffffff6
    1395:	66 90                	xchg   ax,ax
    1397:	e8 24 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    139c:	0f 1f 84 00 34 14 00 	nop    DWORD PTR [rax+rax*1+0x38001434]
    13a3:	38 
    13a4:	be f6 ff ff ff       	mov    esi,0xfffffff6
    13a9:	66 90                	xchg   ax,ax
    13ab:	e8 10 65 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    13b0:	0f 1f 84 00 48 14 00 	nop    DWORD PTR [rax+rax*1+0x39001448]
    13b7:	39 
    13b8:	be f4 ff ff ff       	mov    esi,0xfffffff4
    13bd:	48 8b 6c 24 08       	mov    rbp,QWORD PTR [rsp+0x8]
    13c2:	4c 8b 54 24 10       	mov    r10,QWORD PTR [rsp+0x10]
    13c7:	4c 89 14 24          	mov    QWORD PTR [rsp],r10
    13cb:	4c 8b 54 24 18       	mov    r10,QWORD PTR [rsp+0x18]
    13d0:	4c 89 54 24 08       	mov    QWORD PTR [rsp+0x8],r10
    13d5:	4c 8b 54 24 28       	mov    r10,QWORD PTR [rsp+0x28]
    13da:	4c 89 54 24 10       	mov    QWORD PTR [rsp+0x10],r10
    13df:	4c 8b 54 24 30       	mov    r10,QWORD PTR [rsp+0x30]
    13e4:	4c 89 54 24 18       	mov    QWORD PTR [rsp+0x18],r10
    13e9:	4c 8b 54 24 40       	mov    r10,QWORD PTR [rsp+0x40]
    13ee:	4c 89 54 24 20       	mov    QWORD PTR [rsp+0x20],r10
    13f3:	4c 8b 54 24 38       	mov    r10,QWORD PTR [rsp+0x38]
    13f8:	4c 89 54 24 30       	mov    QWORD PTR [rsp+0x30],r10
    13fd:	66 90                	xchg   ax,ax
    13ff:	e8 bc 64 94 ff       	call   ffffffffff9478c0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947840>
    1404:	0f 1f 84 00 9c 14 00 	nop    DWORD PTR [rax+rax*1+0x3a00149c]
    140b:	3a 
    140c:	eb 2b                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    140e:	eb 29                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1410:	eb 27                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1412:	48 8b f0             	mov    rsi,rax
    1415:	eb 3c                	jmp    1453 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d3>
    1417:	eb 20                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1419:	eb 1e                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    141b:	eb 1c                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    141d:	eb 1a                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    141f:	eb 18                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1421:	eb 16                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1423:	eb 14                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1425:	eb 12                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1427:	eb 10                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1429:	eb 0e                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    142b:	eb 23                	jmp    1450 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d0>
    142d:	eb 21                	jmp    1450 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d0>
    142f:	eb 1f                	jmp    1450 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d0>
    1431:	eb 12                	jmp    1445 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13c5>
    1433:	eb 04                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1435:	eb 02                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1437:	eb 00                	jmp    1439 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13b9>
    1439:	48 8b f0             	mov    rsi,rax
    143c:	eb 15                	jmp    1453 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d3>
    143e:	48 8b f0             	mov    rsi,rax
    1441:	eb 10                	jmp    1453 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d3>
    1443:	eb 00                	jmp    1445 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13c5>
    1445:	48 8b f0             	mov    rsi,rax
    1448:	eb 09                	jmp    1453 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d3>
    144a:	eb 04                	jmp    1450 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d0>
    144c:	eb 02                	jmp    1450 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d0>
    144e:	eb 00                	jmp    1450 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x13d0>
    1450:	48 8b f0             	mov    rsi,rax
    1453:	48 81 c4 80 00 00 00 	add    rsp,0x80
    145a:	5d                   	pop    rbp
    145b:	e9 60 e8 94 ff       	jmp    ffffffffff94fcc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff94fc40>
    1460:	49 ba 34 34 00 4c 89 	movabs r10,0x71894c003434
    1467:	71 00 00 
    146a:	4d 89 97 38 05 00 00 	mov    QWORD PTR [r15+0x538],r10
    1471:	e9 ca 4e 86 ff       	jmp    ffffffffff866340 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff8662c0>
    1476:	e8 25 b9 84 ff       	call   ffffffffff84cda0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff84cd20>
    147b:	e9 2e ec ff ff       	jmp    ae <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x2e>
    1480:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    1487:	00 00 00 
    148a:	e9 fb ff ff ff       	jmp    148a <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x140a>
    148f:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    1496:	00 00 00 
    1499:	e9 fb ff ff ff       	jmp    1499 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1419>
    149e:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    14a5:	00 00 00 
    14a8:	e9 fb ff ff ff       	jmp    14a8 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1428>
    14ad:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    14b4:	00 00 00 
    14b7:	e9 fb ff ff ff       	jmp    14b7 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1437>
    14bc:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    14c3:	00 00 00 
    14c6:	e9 fb ff ff ff       	jmp    14c6 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1446>
    14cb:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    14d2:	00 00 00 
    14d5:	e9 fb ff ff ff       	jmp    14d5 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1455>
    14da:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    14e1:	00 00 00 
    14e4:	e9 fb ff ff ff       	jmp    14e4 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1464>
    14e9:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    14f0:	00 00 00 
    14f3:	e9 fb ff ff ff       	jmp    14f3 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1473>
    14f8:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    14ff:	00 00 00 
    1502:	e9 fb ff ff ff       	jmp    1502 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1482>
    1507:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    150e:	00 00 00 
    1511:	e9 fb ff ff ff       	jmp    1511 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x1491>
    1516:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    151d:	00 00 00 
    1520:	e9 fb ff ff ff       	jmp    1520 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x14a0>
    1525:	48 bb 00 00 00 00 00 	movabs rbx,0x0
    152c:	00 00 00 
    152f:	e9 fb ff ff ff       	jmp    152f <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x14af>
    1534:	e9 87 66 94 ff       	jmp    ffffffffff947bc0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff947b40>
    1539:	e8 00 00 00 00       	call   153e <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0x14be>
    153e:	48 83 2c 24 05       	sub    QWORD PTR [rsp],0x5
    1543:	e9 78 35 86 ff       	jmp    ffffffffff864ac0 <Lcom/hotpath/episode18/bench/JavaRingForensics;runStageV3(JLcom/hotpath/episode18/wait/WaitStrategy;)Lcom/hotpath/episode18/bench/JavaRingForensics$StageMetric;+0xffffffffff864a40>
