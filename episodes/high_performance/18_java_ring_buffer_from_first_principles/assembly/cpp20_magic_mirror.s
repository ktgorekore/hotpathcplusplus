0000000000001cfb <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]>:
    1cfb:	48 8b bd 38 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc8]
    1d02:	48 85 ff             	test   rdi,rdi
    1d05:	0f 84 f0 00 00 00    	je     1dfb <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x100>
    1d0b:	48 8b 07             	mov    rax,QWORD PTR [rdi]
    1d0e:	c5 f8 77             	vzeroupper
    1d11:	ff 50 08             	call   QWORD PTR [rax+0x8]
    1d14:	48 8d bd 60 ff ff ff 	lea    rdi,[rbp-0xa0]
    1d1b:	e8 a0 26 00 00       	call   43c0 <std::vector<std::thread, std::allocator<std::thread> >::~vector()>
    1d20:	48 8b bd b0 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x150]
    1d27:	e8 64 26 00 00       	call   4390 <std::vector<hotpath::episode18::TelemetrySinkStats, std::allocator<hotpath::episode18::TelemetrySinkStats> >::~vector()>
    1d2c:	48 8b b5 80 fe ff ff 	mov    rsi,QWORD PTR [rbp-0x180]
    1d33:	48 8b bd d0 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x130]
    1d3a:	e8 a1 fc ff ff       	call   19e0 <_init+0x328>
    1d3f:	48 8b bd b8 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x148]
    1d46:	e8 d5 1a 00 00       	call   3820 <std::unique_ptr<hotpath::episode18::CppMagicMirrorRing, std::default_delete<hotpath::episode18::CppMagicMirrorRing> >::~unique_ptr()>
    1d4b:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    1d4f:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    1d56:	00 00 
    1d58:	75 4c                	jne    1da6 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0xab>
    1d5a:	48 89 df             	mov    rdi,rbx
    1d5d:	e8 0e fd ff ff       	call   1a70 <_init+0x3b8>
    1d62:	48 8b bd 38 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc8]
    1d69:	48 85 ff             	test   rdi,rdi
    1d6c:	75 7f                	jne    1ded <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0xf2>
    1d6e:	c5 f8 77             	vzeroupper
    1d71:	48 89 df             	mov    rdi,rbx
    1d74:	e8 27 fe ff ff       	call   1ba0 <_init+0x4e8>
    1d79:	48 83 bd 18 ff ff ff 	cmp    QWORD PTR [rbp-0xe8],0x0
    1d80:	00 
    1d81:	74 28                	je     1dab <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0xb0>
    1d83:	48 8b bd 18 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xe8]
    1d8a:	4c 89 f6             	mov    rsi,r14
    1d8d:	e8 4e fc ff ff       	call   19e0 <_init+0x328>
    1d92:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    1d96:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    1d9d:	00 00 
    1d9f:	75 05                	jne    1da6 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0xab>
    1da1:	e8 0a fe ff ff       	call   1bb0 <_init+0x4f8>
    1da6:	e8 15 fe ff ff       	call   1bc0 <_init+0x508>
    1dab:	48 8b 85 f0 fe ff ff 	mov    rax,QWORD PTR [rbp-0x110]
    1db2:	48 83 38 00          	cmp    QWORD PTR [rax],0x0
    1db6:	74 da                	je     1d92 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x97>
    1db8:	e9 fe 35 00 00       	jmp    53bb <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xf8b>
    1dbd:	f3 0f 1e fa          	endbr64
    1dc1:	48 89 c3             	mov    rbx,rax
    1dc4:	c5 f8 77             	vzeroupper
    1dc7:	e8 04 fe ff ff       	call   1bd0 <_init+0x518>
    1dcc:	48 8d 85 40 ff ff ff 	lea    rax,[rbp-0xc0]
    1dd3:	48 89 85 b0 fe ff ff 	mov    QWORD PTR [rbp-0x150],rax
    1dda:	48 8d 85 30 ff ff ff 	lea    rax,[rbp-0xd0]
    1de1:	48 89 85 b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],rax
    1de8:	e9 27 ff ff ff       	jmp    1d14 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x19>
    1ded:	48 8b 07             	mov    rax,QWORD PTR [rdi]
    1df0:	c5 f8 77             	vzeroupper
    1df3:	ff 50 08             	call   QWORD PTR [rax+0x8]
    1df6:	e9 76 ff ff ff       	jmp    1d71 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x76>
    1dfb:	c5 f8 77             	vzeroupper
    1dfe:	e9 11 ff ff ff       	jmp    1d14 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x19>

    2482:	e8 a9 1f 00 00       	call   4430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>
    2487:	b8 40 4b 4c 00       	mov    eax,0x4c4b40
    248c:	44 89 f2             	mov    edx,r14d
    248f:	be e0 01 00 00       	mov    esi,0x1e0
    2494:	48 39 c3             	cmp    rbx,rax
    2497:	48 0f 4e c3          	cmovle rax,rbx
    249b:	48 89 c7             	mov    rdi,rax
    249e:	e8 8d 1f 00 00       	call   4430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>
    24a3:	b8 d0 12 13 00       	mov    eax,0x1312d0
    24a8:	44 89 f2             	mov    edx,r14d
    24ab:	be e0 0f 00 00       	mov    esi,0xfe0
    24b0:	48 39 c3             	cmp    rbx,rax
    24b3:	48 0f 4f d8          	cmovg  rbx,rax
    24b7:	48 89 df             	mov    rdi,rbx
    24ba:	e8 71 1f 00 00       	call   4430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>
    24bf:	44 89 f2             	mov    edx,r14d
    24c2:	be e0 1f 00 00       	mov    esi,0x1fe0
    24c7:	48 89 df             	mov    rdi,rbx
    24ca:	e8 61 1f 00 00       	call   4430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>
    24cf:	e8 5c 3f 00 00       	call   6430 <hotpath::episode18::RunPacedLatency()>
    24d4:	4c 89 ff             	mov    rdi,r15
    24d7:	e8 14 4c 00 00       	call   70f0 <std::__cxx11::basic_string<char, std::char_traits<char>, std::allocator<char> >::_M_dispose()>
    24dc:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    24e0:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    24e7:	00 00 
    24e9:	0f 85 2b 05 00 00    	jne    2a1a <main+0x8aa>
    24ef:	48 81 c4 b8 00 00 00 	add    rsp,0xb8
    24f6:	31 c0                	xor    eax,eax
    24f8:	5b                   	pop    rbx
    24f9:	41 5c                	pop    r12
    24fb:	41 5d                	pop    r13
    24fd:	41 5e                	pop    r14
    24ff:	41 5f                	pop    r15
    2501:	5d                   	pop    rbp
    2502:	c3                   	ret
    2503:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    250a:	00 00 00 00 
    250e:	66 90                	xchg   ax,ax
    2510:	31 c0                	xor    eax,eax
    2512:	80 7b 08 3d          	cmp    BYTE PTR [rbx+0x8],0x3d
    2516:	0f 85 84 fd ff ff    	jne    22a0 <main+0x130>
    251c:	a8 01                	test   al,0x1
    251e:	0f 85 89 fd ff ff    	jne    22ad <main+0x13d>
    2524:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    252b:	00 00 00 00 
    252f:	90                   	nop
    2530:	4c 8d 75 b0          	lea    r14,[rbp-0x50]
    2534:	4c 8d 7f f7          	lea    r15,[rdi-0x9]
    2538:	4c 89 75 a0          	mov    QWORD PTR [rbp-0x60],r14
    253c:	49 83 ff 0f          	cmp    r15,0xf
    2540:	0f 87 91 02 00 00    	ja     27d7 <main+0x667>
    2546:	49 83 ff 01          	cmp    r15,0x1
    254a:	0f 84 7b 02 00 00    	je     27cb <main+0x65b>
    2550:	4d 85 ff             	test   r15,r15
    2553:	0f 85 ce 03 00 00    	jne    2927 <main+0x7b7>
    2559:	48 8b 45 a0          	mov    rax,QWORD PTR [rbp-0x60]
    255d:	4c 89 7d a8          	mov    QWORD PTR [rbp-0x58],r15
    2561:	42 c6 04 38 00       	mov    BYTE PTR [rax+r15*1],0x0
    2566:	e8 c5 f6 ff ff       	call   1c30 <_init+0x578>
    256b:	4c 8b 7d a0          	mov    r15,QWORD PTR [rbp-0x60]
    256f:	48 8d b5 58 ff ff ff 	lea    rsi,[rbp-0xa8]
    2576:	48 89 c3             	mov    rbx,rax
    2579:	8b 00                	mov    eax,DWORD PTR [rax]
    257b:	ba 0a 00 00 00       	mov    edx,0xa
    2580:	c7 03 00 00 00 00    	mov    DWORD PTR [rbx],0x0
    2586:	4c 89 ff             	mov    rdi,r15
    2589:	89 85 28 ff ff ff    	mov    DWORD PTR [rbp-0xd8],eax
    258f:	e8 ac f6 ff ff       	call   1c40 <_init+0x588>
    2594:	48 89 85 30 ff ff ff 	mov    QWORD PTR [rbp-0xd0],rax
    259b:	4c 3b bd 58 ff ff ff 	cmp    r15,QWORD PTR [rbp-0xa8]
    25a2:	0f 84 a6 03 00 00    	je     294e <main+0x7de>
    25a8:	8b 03                	mov    eax,DWORD PTR [rbx]
    25aa:	83 f8 22             	cmp    eax,0x22
    25ad:	0f 84 7c 03 00 00    	je     292f <main+0x7bf>
    25b3:	85 c0                	test   eax,eax
    25b5:	75 08                	jne    25bf <main+0x44f>
    25b7:	8b 85 28 ff ff ff    	mov    eax,DWORD PTR [rbp-0xd8]
    25bd:	89 03                	mov    DWORD PTR [rbx],eax
    25bf:	48 8b 7d a0          	mov    rdi,QWORD PTR [rbp-0x60]
    25c3:	4c 39 f7             	cmp    rdi,r14
    25c6:	74 0d                	je     25d5 <main+0x465>
    25c8:	48 8b 45 b0          	mov    rax,QWORD PTR [rbp-0x50]
    25cc:	48 8d 70 01          	lea    rsi,[rax+0x1]
    25d0:	e8 0b f4 ff ff       	call   19e0 <_init+0x328>
    25d5:	48 8b 5d 80          	mov    rbx,QWORD PTR [rbp-0x80]
    25d9:	48 8b 7d 88          	mov    rdi,QWORD PTR [rbp-0x78]
    25dd:	48 83 ff 07          	cmp    rdi,0x7
    25e1:	0f 87 c6 fc ff ff    	ja     22ad <main+0x13d>
    25e7:	48 83 ff 06          	cmp    rdi,0x6
    25eb:	0f 87 c5 fc ff ff    	ja     22b6 <main+0x146>
    25f1:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
    25f8:	48 39 c3             	cmp    rbx,rax
    25fb:	0f 85 8f fd ff ff    	jne    2390 <main+0x220>
    2601:	48 83 85 48 ff ff ff 	add    QWORD PTR [rbp-0xb8],0x8
    2608:	08 
    2609:	48 8b 95 38 ff ff ff 	mov    rdx,QWORD PTR [rbp-0xc8]
    2610:	48 8b 85 48 ff ff ff 	mov    rax,QWORD PTR [rbp-0xb8]
    2617:	48 39 d0             	cmp    rax,rdx
    261a:	0f 85 10 fc ff ff    	jne    2230 <main+0xc0>
    2620:	e9 9a fd ff ff       	jmp    23bf <main+0x24f>
    2625:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    262c:	00 00 00 00 
    2630:	31 c0                	xor    eax,eax
    2632:	81 7b 03 6e 6c 79 3d 	cmp    DWORD PTR [rbx+0x3],0x3d796c6e
    2639:	0f 85 83 fc ff ff    	jne    22c2 <main+0x152>
    263f:	e9 83 fc ff ff       	jmp    22c7 <main+0x157>
    2644:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    264b:	00 00 00 00 
    264f:	90                   	nop
    2650:	48 8d 78 01          	lea    rdi,[rax+0x1]
    2654:	4c 8d bd 60 ff ff ff 	lea    r15,[rbp-0xa0]
    265b:	e8 a0 f3 ff ff       	call   1a00 <_init+0x348>
    2660:	48 89 c7             	mov    rdi,rax
    2663:	48 89 45 80          	mov    QWORD PTR [rbp-0x80],rax
    2667:	48 89 5d 90          	mov    QWORD PTR [rbp-0x70],rbx
    266b:	48 89 da             	mov    rdx,rbx
    266e:	4c 89 f6             	mov    rsi,r14
    2671:	e8 7a f5 ff ff       	call   1bf0 <_init+0x538>
    2676:	48 8b 45 80          	mov    rax,QWORD PTR [rbp-0x80]
    267a:	e9 fe fb ff ff       	jmp    227d <main+0x10d>
    267f:	90                   	nop
    2680:	41 0f b6 06          	movzx  eax,BYTE PTR [r14]
    2684:	88 45 90             	mov    BYTE PTR [rbp-0x70],al
    2687:	e9 ea fb ff ff       	jmp    2276 <main+0x106>
    268c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
    2690:	4c 8d 75 b0          	lea    r14,[rbp-0x50]
    2694:	4c 8d 7f f8          	lea    r15,[rdi-0x8]
    2698:	4c 89 75 a0          	mov    QWORD PTR [rbp-0x60],r14
    269c:	49 83 ff 0f          	cmp    r15,0xf
    26a0:	0f 87 5f 01 00 00    	ja     2805 <main+0x695>
    26a6:	49 83 ff 01          	cmp    r15,0x1
    26aa:	0f 84 83 01 00 00    	je     2833 <main+0x6c3>
    26b0:	4d 85 ff             	test   r15,r15
    26b3:	0f 85 66 02 00 00    	jne    291f <main+0x7af>
    26b9:	48 8b 45 a0          	mov    rax,QWORD PTR [rbp-0x60]
    26bd:	4c 89 7d a8          	mov    QWORD PTR [rbp-0x58],r15
    26c1:	42 c6 04 38 00       	mov    BYTE PTR [rax+r15*1],0x0
    26c6:	e8 65 f5 ff ff       	call   1c30 <_init+0x578>
    26cb:	4c 8b 7d a0          	mov    r15,QWORD PTR [rbp-0x60]
    26cf:	48 8d b5 58 ff ff ff 	lea    rsi,[rbp-0xa8]
    26d6:	48 89 c3             	mov    rbx,rax
    26d9:	8b 00                	mov    eax,DWORD PTR [rax]
    26db:	ba 0a 00 00 00       	mov    edx,0xa
    26e0:	c7 03 00 00 00 00    	mov    DWORD PTR [rbx],0x0
    26e6:	4c 89 ff             	mov    rdi,r15
    26e9:	89 85 28 ff ff ff    	mov    DWORD PTR [rbp-0xd8],eax
    26ef:	e8 5c f5 ff ff       	call   1c50 <_init+0x598>
    26f4:	4c 3b bd 58 ff ff ff 	cmp    r15,QWORD PTR [rbp-0xa8]
    26fb:	0f 84 a6 02 00 00    	je     29a7 <main+0x837>
    2701:	8b 13                	mov    edx,DWORD PTR [rbx]
    2703:	83 fa 22             	cmp    edx,0x22
    2706:	0f 84 80 02 00 00    	je     298c <main+0x81c>
    270c:	b9 00 00 00 80       	mov    ecx,0x80000000
    2711:	be ff ff ff ff       	mov    esi,0xffffffff
    2716:	48 01 c1             	add    rcx,rax
    2719:	48 39 ce             	cmp    rsi,rcx
    271c:	0f 82 6a 02 00 00    	jb     298c <main+0x81c>
    2722:	89 85 2c ff ff ff    	mov    DWORD PTR [rbp-0xd4],eax
    2728:	85 d2                	test   edx,edx
    272a:	75 08                	jne    2734 <main+0x5c4>
    272c:	8b 85 28 ff ff ff    	mov    eax,DWORD PTR [rbp-0xd8]
    2732:	89 03                	mov    DWORD PTR [rbx],eax
    2734:	48 8b 7d a0          	mov    rdi,QWORD PTR [rbp-0x60]
    2738:	4c 39 f7             	cmp    rdi,r14
    273b:	74 0d                	je     274a <main+0x5da>
    273d:	48 8b 45 b0          	mov    rax,QWORD PTR [rbp-0x50]
    2741:	48 8d 70 01          	lea    rsi,[rax+0x1]
    2745:	e8 96 f2 ff ff       	call   19e0 <_init+0x328>
    274a:	48 8b 5d 80          	mov    rbx,QWORD PTR [rbp-0x80]
    274e:	48 8b 7d 88          	mov    rdi,QWORD PTR [rbp-0x78]
    2752:	e9 90 fe ff ff       	jmp    25e7 <main+0x477>
    2757:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
    275e:	00 00 
    2760:	4d 85 ff             	test   r15,r15
    2763:	0f 88 04 02 00 00    	js     296d <main+0x7fd>
    2769:	48 83 ef 06          	sub    rdi,0x6
    276d:	e8 8e f2 ff ff       	call   1a00 <_init+0x348>
    2772:	48 89 c7             	mov    rdi,rax
    2775:	48 89 45 a0          	mov    QWORD PTR [rbp-0x60],rax
    2779:	4c 89 7d b0          	mov    QWORD PTR [rbp-0x50],r15
    277d:	48 8d 73 07          	lea    rsi,[rbx+0x7]
    2781:	4c 89 fa             	mov    rdx,r15
    2784:	e8 67 f4 ff ff       	call   1bf0 <_init+0x538>
    2789:	48 8b 45 a0          	mov    rax,QWORD PTR [rbp-0x60]
    278d:	e9 69 fb ff ff       	jmp    22fb <main+0x18b>
    2792:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    2799:	00 00 00 00 
    279d:	0f 1f 00             	nop    DWORD PTR [rax]
    27a0:	0f b6 43 07          	movzx  eax,BYTE PTR [rbx+0x7]
    27a4:	88 45 b0             	mov    BYTE PTR [rbp-0x50],al
    27a7:	e9 4c fb ff ff       	jmp    22f8 <main+0x188>
    27ac:	c5 fa 7f 85 68 ff ff 	vmovdqu XMMWORD PTR [rbp-0x98],xmm0
    27b3:	ff 
    27b4:	48 89 95 60 ff ff ff 	mov    QWORD PTR [rbp-0xa0],rdx
    27bb:	4c 89 75 a0          	mov    QWORD PTR [rbp-0x60],r14
    27bf:	4c 8d 75 b0          	lea    r14,[rbp-0x50]
    27c3:	4c 89 f0             	mov    rax,r14
    27c6:	e9 8c fb ff ff       	jmp    2357 <main+0x1e7>
    27cb:	0f b6 43 09          	movzx  eax,BYTE PTR [rbx+0x9]
    27cf:	88 45 b0             	mov    BYTE PTR [rbp-0x50],al
    27d2:	e9 82 fd ff ff       	jmp    2559 <main+0x3e9>
    27d7:	4d 85 ff             	test   r15,r15
    27da:	0f 88 fd 01 00 00    	js     29dd <main+0x86d>
    27e0:	48 83 ef 08          	sub    rdi,0x8
    27e4:	e8 17 f2 ff ff       	call   1a00 <_init+0x348>
    27e9:	48 89 c7             	mov    rdi,rax
    27ec:	48 89 45 a0          	mov    QWORD PTR [rbp-0x60],rax
    27f0:	4c 89 7d b0          	mov    QWORD PTR [rbp-0x50],r15
    27f4:	48 8d 73 09          	lea    rsi,[rbx+0x9]
    27f8:	4c 89 fa             	mov    rdx,r15
    27fb:	e8 f0 f3 ff ff       	call   1bf0 <_init+0x538>
    2800:	e9 54 fd ff ff       	jmp    2559 <main+0x3e9>
    2805:	4d 85 ff             	test   r15,r15
    2808:	0f 88 b4 01 00 00    	js     29c2 <main+0x852>
    280e:	48 83 ef 07          	sub    rdi,0x7
    2812:	e8 e9 f1 ff ff       	call   1a00 <_init+0x348>
    2817:	48 89 c7             	mov    rdi,rax
    281a:	48 89 45 a0          	mov    QWORD PTR [rbp-0x60],rax
    281e:	4c 89 7d b0          	mov    QWORD PTR [rbp-0x50],r15
    2822:	48 8d 73 08          	lea    rsi,[rbx+0x8]
    2826:	4c 89 fa             	mov    rdx,r15
    2829:	e8 c2 f3 ff ff       	call   1bf0 <_init+0x538>
    282e:	e9 86 fe ff ff       	jmp    26b9 <main+0x549>
    2833:	0f b6 43 08          	movzx  eax,BYTE PTR [rbx+0x8]
    2837:	88 45 b0             	mov    BYTE PTR [rbp-0x50],al
    283a:	e9 7a fe ff ff       	jmp    26b9 <main+0x549>
    283f:	48 8b 4d a8          	mov    rcx,QWORD PTR [rbp-0x58]
    2843:	48 85 c9             	test   rcx,rcx
    2846:	74 1b                	je     2863 <main+0x6f3>
    2848:	48 83 f9 01          	cmp    rcx,0x1
    284c:	74 46                	je     2894 <main+0x724>
    284e:	4c 89 c7             	mov    rdi,r8
    2851:	89 c9                	mov    ecx,ecx
    2853:	4c 89 f6             	mov    rsi,r14
    2856:	f3 a4                	rep movs BYTE PTR es:[rdi],BYTE PTR ds:[rsi]
    2858:	4c 8b 85 60 ff ff ff 	mov    r8,QWORD PTR [rbp-0xa0]
    285f:	48 8b 4d a8          	mov    rcx,QWORD PTR [rbp-0x58]
    2863:	48 89 8d 68 ff ff ff 	mov    QWORD PTR [rbp-0x98],rcx
    286a:	41 c6 04 08 00       	mov    BYTE PTR [r8+rcx*1],0x0
    286f:	48 8b 45 a0          	mov    rax,QWORD PTR [rbp-0x60]
    2873:	e9 df fa ff ff       	jmp    2357 <main+0x1e7>
    2878:	8b 95 2c ff ff ff    	mov    edx,DWORD PTR [rbp-0xd4]
    287e:	48 8b bd 30 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xd0]
    2885:	be 20 00 00 00       	mov    esi,0x20
    288a:	e8 a1 1b 00 00       	call   4430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>
    288f:	e9 40 fc ff ff       	jmp    24d4 <main+0x364>
    2894:	0f b6 45 b0          	movzx  eax,BYTE PTR [rbp-0x50]
    2898:	41 88 00             	mov    BYTE PTR [r8],al
    289b:	4c 8b 85 60 ff ff ff 	mov    r8,QWORD PTR [rbp-0xa0]
    28a2:	48 8b 4d a8          	mov    rcx,QWORD PTR [rbp-0x58]
    28a6:	eb bb                	jmp    2863 <main+0x6f3>
    28a8:	48 8b bd 40 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc0]
    28af:	e9 b7 fd ff ff       	jmp    266b <main+0x4fb>
    28b4:	48 c7 85 30 ff ff ff 	mov    QWORD PTR [rbp-0xd0],0x989680
    28bb:	80 96 98 00 
    28bf:	c7 85 2c ff ff ff 40 	mov    DWORD PTR [rbp-0xd4],0x40
    28c6:	00 00 00 
    28c9:	e9 f1 fa ff ff       	jmp    23bf <main+0x24f>
    28ce:	48 8b bd 30 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xd0]
    28d5:	e8 c6 2b 00 00       	call   54a0 <hotpath::episode18::RunNaiveCppBaseline(long)>
    28da:	e9 f5 fb ff ff       	jmp    24d4 <main+0x364>
    28df:	8b 95 2c ff ff ff    	mov    edx,DWORD PTR [rbp-0xd4]
    28e5:	48 8b bd 30 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xd0]
    28ec:	be e0 01 00 00       	mov    esi,0x1e0
    28f1:	e8 3a 1b 00 00       	call   4430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>
    28f6:	e9 d9 fb ff ff       	jmp    24d4 <main+0x364>
    28fb:	4c 89 f7             	mov    rdi,r14
    28fe:	e9 7a fe ff ff       	jmp    277d <main+0x60d>
    2903:	8b 95 2c ff ff ff    	mov    edx,DWORD PTR [rbp-0xd4]
    2909:	48 8b bd 30 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xd0]
    2910:	be e0 0f 00 00       	mov    esi,0xfe0
    2915:	e8 16 1b 00 00       	call   4430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>
    291a:	e9 b5 fb ff ff       	jmp    24d4 <main+0x364>
    291f:	4c 89 f7             	mov    rdi,r14
    2922:	e9 fb fe ff ff       	jmp    2822 <main+0x6b2>
    2927:	4c 89 f7             	mov    rdi,r14
    292a:	e9 c5 fe ff ff       	jmp    27f4 <main+0x684>
    292f:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    2933:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    293a:	00 00 
    293c:	0f 85 d8 00 00 00    	jne    2a1a <main+0x8aa>
    2942:	48 8d 3d 6e 48 00 00 	lea    rdi,[rip+0x486e]        # 71b7 <_fini+0xa3>
    2949:	e8 12 f3 ff ff       	call   1c60 <_init+0x5a8>
    294e:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    2952:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    2959:	00 00 
    295b:	0f 85 b9 00 00 00    	jne    2a1a <main+0x8aa>
    2961:	48 8d 3d 4f 48 00 00 	lea    rdi,[rip+0x484f]        # 71b7 <_fini+0xa3>
    2968:	e8 03 f3 ff ff       	call   1c70 <_init+0x5b8>
    296d:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    2971:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    2978:	00 00 
    297a:	0f 85 9a 00 00 00    	jne    2a1a <main+0x8aa>
    2980:	48 8d 3d 18 48 00 00 	lea    rdi,[rip+0x4818]        # 719f <_fini+0x8b>
    2987:	e8 94 f0 ff ff       	call   1a20 <_init+0x368>
    298c:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    2990:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    2997:	00 00 
    2999:	75 7f                	jne    2a1a <main+0x8aa>
    299b:	48 8d 3d 1b 48 00 00 	lea    rdi,[rip+0x481b]        # 71bd <_fini+0xa9>
    29a2:	e8 b9 f2 ff ff       	call   1c60 <_init+0x5a8>
    29a7:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    29ab:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    29b2:	00 00 
    29b4:	75 64                	jne    2a1a <main+0x8aa>
    29b6:	48 8d 3d 00 48 00 00 	lea    rdi,[rip+0x4800]        # 71bd <_fini+0xa9>
    29bd:	e8 ae f2 ff ff       	call   1c70 <_init+0x5b8>
    29c2:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    29c6:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    29cd:	00 00 
    29cf:	75 49                	jne    2a1a <main+0x8aa>
    29d1:	48 8d 3d c7 47 00 00 	lea    rdi,[rip+0x47c7]        # 719f <_fini+0x8b>
    29d8:	e8 43 f0 ff ff       	call   1a20 <_init+0x368>
    29dd:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    29e1:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    29e8:	00 00 
    29ea:	75 2e                	jne    2a1a <main+0x8aa>
    29ec:	48 8d 3d ac 47 00 00 	lea    rdi,[rip+0x47ac]        # 719f <_fini+0x8b>
    29f3:	e8 28 f0 ff ff       	call   1a20 <_init+0x368>
    29f8:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    29fc:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    2a03:	00 00 
    2a05:	75 13                	jne    2a1a <main+0x8aa>
    2a07:	48 8d 3d 02 4a 00 00 	lea    rdi,[rip+0x4a02]        # 7410 <_fini+0x2fc>
    2a0e:	4c 8d bd 60 ff ff ff 	lea    r15,[rbp-0xa0]
    2a15:	e8 66 f2 ff ff       	call   1c80 <_init+0x5c8>
    2a1a:	e8 a1 f1 ff ff       	call   1bc0 <_init+0x508>
    2a1f:	f3 0f 1e fa          	endbr64
    2a23:	49 89 c4             	mov    r12,rax
    2a26:	e9 ce f6 ff ff       	jmp    20f9 <main.cold>
    2a2b:	f3 0f 1e fa          	endbr64
    2a2f:	49 89 c4             	mov    r12,rax
    2a32:	e9 05 f7 ff ff       	jmp    213c <main.cold+0x43>
    2a37:	f3 0f 1e fa          	endbr64
    2a3b:	48 89 c3             	mov    rbx,rax
    2a3e:	c5 f8 77             	vzeroupper
    2a41:	e9 d7 f6 ff ff       	jmp    211d <main.cold+0x24>
    2a46:	f3 0f 1e fa          	endbr64
    2a4a:	49 89 c4             	mov    r12,rax
    2a4d:	c5 f8 77             	vzeroupper
    2a50:	e9 b5 f6 ff ff       	jmp    210a <main.cold+0x11>
	...

0000000000002bc0 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::~_State_impl()>:
    2bc0:	f3 0f 1e fa          	endbr64
    2bc4:	48 8d 05 bd 6f 00 00 	lea    rax,[rip+0x6fbd]        # 9b88 <vtable for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >+0x10>
    2bcb:	48 89 07             	mov    QWORD PTR [rdi],rax
    2bce:	e9 fd ed ff ff       	jmp    19d0 <_init+0x318>
    2bd3:	66 66 66 66 2e 0f 1f 	data16 data16 data16 cs nop WORD PTR [rax+rax*1+0x0]
    2bda:	84 00 00 00 00 00 

0000000000002be0 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::~_State_impl()>:
    2be0:	f3 0f 1e fa          	endbr64
    2be4:	55                   	push   rbp
    2be5:	48 8d 05 9c 6f 00 00 	lea    rax,[rip+0x6f9c]        # 9b88 <vtable for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >+0x10>
    2bec:	48 89 e5             	mov    rbp,rsp
    2bef:	53                   	push   rbx
    2bf0:	48 89 fb             	mov    rbx,rdi
    2bf3:	48 83 ec 08          	sub    rsp,0x8
    2bf7:	48 89 07             	mov    QWORD PTR [rdi],rax
    2bfa:	e8 d1 ed ff ff       	call   19d0 <_init+0x318>
    2bff:	48 89 df             	mov    rdi,rbx
    2c02:	48 8b 5d f8          	mov    rbx,QWORD PTR [rbp-0x8]
    2c06:	be 30 00 00 00       	mov    esi,0x30
    2c0b:	c9                   	leave
    2c0c:	e9 cf ed ff ff       	jmp    19e0 <_init+0x328>
    2c11:	66 66 66 66 66 66 2e 	data16 data16 data16 data16 data16 cs nop WORD PTR [rax+rax*1+0x0]
    2c18:	0f 1f 84 00 00 00 00 
    2c1f:	00 

0000000000003110 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()>:
    3110:	f3 0f 1e fa          	endbr64
    3114:	48 8b 47 10          	mov    rax,QWORD PTR [rdi+0x10]
    3118:	4c 63 57 08          	movsxd r10,DWORD PTR [rdi+0x8]
    311c:	48 8b 00             	mov    rax,QWORD PTR [rax]
    311f:	4b 8d 14 92          	lea    rdx,[r10+r10*4]
    3123:	4c 8d 1c d0          	lea    r11,[rax+rdx*8]
    3127:	48 8b 47 18          	mov    rax,QWORD PTR [rdi+0x18]
    312b:	48 8b 00             	mov    rax,QWORD PTR [rax]
    312e:	49 39 03             	cmp    QWORD PTR [r11],rax
    3131:	0f 83 0e 02 00 00    	jae    3345 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x235>
    3137:	55                   	push   rbp
    3138:	4c 89 d0             	mov    rax,r10
    313b:	48 89 f9             	mov    rcx,rdi
    313e:	4d 89 da             	mov    r10,r11
    3141:	48 89 e5             	mov    rbp,rsp
    3144:	41 57                	push   r15
    3146:	41 56                	push   r14
    3148:	41 55                	push   r13
    314a:	41 54                	push   r12
    314c:	53                   	push   rbx
    314d:	48 bb 15 7c 4a 7f b9 	movabs rbx,0x9e3779b97f4a7c15
    3154:	79 37 9e 
    3157:	45 31 c0             	xor    r8d,r8d
    315a:	c4 e1 f9 6e f3       	vmovq  xmm6,rbx
    315f:	49 89 c3             	mov    r11,rax
    3162:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    3169:	00 00 00 00 
    316d:	0f 1f 00             	nop    DWORD PTR [rax]
    3170:	48 8b 41 20          	mov    rax,QWORD PTR [rcx+0x20]
    3174:	4c 8b 08             	mov    r9,QWORD PTR [rax]
    3177:	48 8b 41 28          	mov    rax,QWORD PTR [rcx+0x28]
    317b:	8b 00                	mov    eax,DWORD PTR [rax]
    317d:	89 45 cc             	mov    DWORD PTR [rbp-0x34],eax
    3180:	eb 21                	jmp    31a3 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x93>
    3182:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    3189:	00 00 00 00 
    318d:	0f 1f 00             	nop    DWORD PTR [rax]
    3190:	49 8b 01             	mov    rax,QWORD PTR [r9]
    3193:	8b 80 80 01 00 00    	mov    eax,DWORD PTR [rax+0x180]
    3199:	85 c0                	test   eax,eax
    319b:	0f 85 8f 01 00 00    	jne    3330 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x220>
    31a1:	f3 90                	pause
    31a3:	49 8b 01             	mov    rax,QWORD PTR [r9]
    31a6:	48 8b b8 00 01 00 00 	mov    rdi,QWORD PTR [rax+0x100]
    31ad:	4c 39 c7             	cmp    rdi,r8
    31b0:	7e de                	jle    3190 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x80>
    31b2:	8b 45 cc             	mov    eax,DWORD PTR [rbp-0x34]
    31b5:	85 c0                	test   eax,eax
    31b7:	0f 8e 30 01 00 00    	jle    32ed <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x1dd>
    31bd:	4c 39 c7             	cmp    rdi,r8
    31c0:	0f 8e 27 01 00 00    	jle    32ed <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x1dd>
    31c6:	c4 c1 7a 7e 02       	vmovq  xmm0,QWORD PTR [r10]
    31cb:	49 8b 41 20          	mov    rax,QWORD PTR [r9+0x20]
    31cf:	49 8b 59 10          	mov    rbx,QWORD PTR [r9+0x10]
    31d3:	48 89 4d b0          	mov    QWORD PTR [rbp-0x50],rcx
    31d7:	4c 89 5d a8          	mov    QWORD PTR [rbp-0x58],r11
    31db:	c4 c1 7a 6f 5a 18    	vmovdqu xmm3,XMMWORD PTR [r10+0x18]
    31e1:	49 8b 52 08          	mov    rdx,QWORD PTR [r10+0x8]
    31e5:	c4 c1 f9 6e e1       	vmovq  xmm4,r9
    31ea:	4c 89 d1             	mov    rcx,r10
    31ed:	48 89 7d b8          	mov    QWORD PTR [rbp-0x48],rdi
    31f1:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
    31f5:	49 89 de             	mov    r14,rbx
    31f8:	c4 e1 f9 7e c0       	vmovq  rax,xmm0
    31fd:	c4 c1 f9 7e c7       	vmovq  r15,xmm0
    3202:	48 8d 70 01          	lea    rsi,[rax+0x1]
    3206:	49 89 f3             	mov    r11,rsi
    3209:	e9 aa 00 00 00       	jmp    32b8 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x1a8>
    320e:	66 90                	xchg   ax,ax
    3210:	49 8d 74 36 20       	lea    rsi,[r14+rsi*1+0x20]
    3215:	4c 63 d0             	movsxd r10,eax
    3218:	c4 e3 fb f0 1e 35    	rorx   rbx,QWORD PTR [rsi],0x35
    321e:	c4 23 fb f0 64 16 f8 	rorx   r12,QWORD PTR [rsi+r10*1-0x8],0x13
    3225:	13 
    3226:	8b 77 10             	mov    esi,DWORD PTR [rdi+0x10]
    3229:	44 8b 57 1c          	mov    r10d,DWORD PTR [rdi+0x1c]
    322d:	44 8b 6f 14          	mov    r13d,DWORD PTR [rdi+0x14]
    3231:	49 89 c1             	mov    r9,rax
    3234:	c5 fa 7e 4f 14       	vmovq  xmm1,QWORD PTR [rdi+0x14]
    3239:	49 31 dc             	xor    r12,rbx
    323c:	c4 c1 f9 6e d3       	vmovq  xmm2,r11
    3241:	49 c1 e1 20          	shl    r9,0x20
    3245:	49 31 d4             	xor    r12,rdx
    3248:	48 c1 e6 20          	shl    rsi,0x20
    324c:	4c 09 ee             	or     rsi,r13
    324f:	45 89 d5             	mov    r13d,r10d
    3252:	c4 e2 79 25 c9       	vpmovsxdq xmm1,xmm1
    3257:	4d 09 cd             	or     r13,r9
    325a:	c5 e1 d4 d9          	vpaddq xmm3,xmm3,xmm1
    325e:	4c 31 ee             	xor    rsi,r13
    3261:	c4 c1 f9 7e f5       	vmovq  r13,xmm6
    3266:	4c 0f af 2f          	imul   r13,QWORD PTR [rdi]
    326a:	4c 33 6f 08          	xor    r13,QWORD PTR [rdi+0x8]
    326e:	49 31 f5             	xor    r13,rsi
    3271:	4c 89 ea             	mov    rdx,r13
    3274:	4c 31 e2             	xor    rdx,r12
    3277:	41 83 e2 03          	and    r10d,0x3
    327b:	c4 e3 e9 22 ca 01    	vpinsrq xmm1,xmm2,rdx,0x1
    3281:	c5 fa 7f 09          	vmovdqu XMMWORD PTR [rcx],xmm1
    3285:	74 04                	je     328b <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x17b>
    3287:	48 ff 41 10          	inc    QWORD PTR [rcx+0x10]
    328b:	83 c0 07             	add    eax,0x7
    328e:	c5 fa 7f 59 18       	vmovdqu XMMWORD PTR [rcx+0x18],xmm3
    3293:	83 e0 f8             	and    eax,0xfffffff8
    3296:	83 c0 20             	add    eax,0x20
    3299:	49 01 c0             	add    r8,rax
    329c:	44 89 d8             	mov    eax,r11d
    329f:	44 29 f8             	sub    eax,r15d
    32a2:	39 45 cc             	cmp    DWORD PTR [rbp-0x34],eax
    32a5:	40 0f 9f c6          	setg   sil
    32a9:	4c 39 45 b8          	cmp    QWORD PTR [rbp-0x48],r8
    32ad:	0f 9f c0             	setg   al
    32b0:	49 ff c3             	inc    r11
    32b3:	40 84 c6             	test   sil,al
    32b6:	74 28                	je     32e0 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x1d0>
    32b8:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
    32bc:	4c 21 c6             	and    rsi,r8
    32bf:	49 8d 3c 36          	lea    rdi,[r14+rsi*1]
    32c3:	8b 47 18             	mov    eax,DWORD PTR [rdi+0x18]
    32c6:	83 f8 07             	cmp    eax,0x7
    32c9:	0f 8f 41 ff ff ff    	jg     3210 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x100>
    32cf:	45 31 e4             	xor    r12d,r12d
    32d2:	31 db                	xor    ebx,ebx
    32d4:	e9 4d ff ff ff       	jmp    3226 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x116>
    32d9:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
    32e0:	48 8b 4d b0          	mov    rcx,QWORD PTR [rbp-0x50]
    32e4:	4c 8b 5d a8          	mov    r11,QWORD PTR [rbp-0x58]
    32e8:	c4 c1 f9 7e e1       	vmovq  r9,xmm4
    32ed:	4d 8b 11             	mov    r10,QWORD PTR [r9]
    32f0:	49 c1 e3 07          	shl    r11,0x7
    32f4:	4d 01 da             	add    r10,r11
    32f7:	4d 89 82 08 02 00 00 	mov    QWORD PTR [r10+0x208],r8
    32fe:	48 8b 41 10          	mov    rax,QWORD PTR [rcx+0x10]
    3302:	4c 63 59 08          	movsxd r11,DWORD PTR [rcx+0x8]
    3306:	48 8b 00             	mov    rax,QWORD PTR [rax]
    3309:	4b 8d 14 9b          	lea    rdx,[r11+r11*4]
    330d:	4c 8d 14 d0          	lea    r10,[rax+rdx*8]
    3311:	48 8b 41 18          	mov    rax,QWORD PTR [rcx+0x18]
    3315:	48 8b 00             	mov    rax,QWORD PTR [rax]
    3318:	49 39 02             	cmp    QWORD PTR [r10],rax
    331b:	0f 82 4f fe ff ff    	jb     3170 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x60>
    3321:	5b                   	pop    rbx
    3322:	41 5c                	pop    r12
    3324:	41 5d                	pop    r13
    3326:	41 5e                	pop    r14
    3328:	41 5f                	pop    r15
    332a:	5d                   	pop    rbp
    332b:	c3                   	ret
    332c:	0f 1f 40 00          	nop    DWORD PTR [rax+0x0]
    3330:	49 8b 01             	mov    rax,QWORD PTR [r9]
    3333:	48 8b b8 00 01 00 00 	mov    rdi,QWORD PTR [rax+0x100]
    333a:	4c 39 c7             	cmp    rdi,r8
    333d:	0f 8f 6f fe ff ff    	jg     31b2 <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0xa2>
    3343:	eb b9                	jmp    32fe <std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >::_M_run()+0x1ee>
    3345:	c3                   	ret
    3346:	66 2e 0f 1f 84 00 00 	cs nop WORD PTR [rax+rax*1+0x0]
    334d:	00 00 00 

0000000000004430 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)>:
    4430:	f3 0f 1e fa          	endbr64
    4434:	4c 8d 54 24 08       	lea    r10,[rsp+0x8]
    4439:	48 83 e4 e0          	and    rsp,0xffffffffffffffe0
    443d:	41 ff 72 f8          	push   QWORD PTR [r10-0x8]
    4441:	55                   	push   rbp
    4442:	48 89 e5             	mov    rbp,rsp
    4445:	41 57                	push   r15
    4447:	41 56                	push   r14
    4449:	41 55                	push   r13
    444b:	41 54                	push   r12
    444d:	41 52                	push   r10
    444f:	53                   	push   rbx
    4450:	48 81 ec 60 01 00 00 	sub    rsp,0x160
    4457:	48 89 bd 28 ff ff ff 	mov    QWORD PTR [rbp-0xd8],rdi
    445e:	bf 1e 00 00 00       	mov    edi,0x1e
    4463:	89 95 24 ff ff ff    	mov    DWORD PTR [rbp-0xdc],edx
    4469:	89 b5 a8 fe ff ff    	mov    DWORD PTR [rbp-0x158],esi
    446f:	64 48 8b 04 25 28 00 	mov    rax,QWORD PTR fs:0x28
    4476:	00 00 
    4478:	48 89 45 c8          	mov    QWORD PTR [rbp-0x38],rax
    447c:	31 c0                	xor    eax,eax
    447e:	e8 0d d6 ff ff       	call   1a90 <_init+0x3d8>
    4483:	31 d2                	xor    edx,edx
    4485:	48 89 c1             	mov    rcx,rax
    4488:	b8 00 00 40 00       	mov    eax,0x400000
    448d:	48 f7 f1             	div    rcx
    4490:	48 85 d2             	test   rdx,rdx
    4493:	0f 84 99 0c 00 00    	je     5132 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xd02>
    4499:	48 c7 85 30 ff ff ff 	mov    QWORD PTR [rbp-0xd0],0x0
    44a0:	00 00 00 00 
    44a4:	48 63 8d a8 fe ff ff 	movsxd rcx,DWORD PTR [rbp-0x158]
    44ab:	b8 08 00 00 00       	mov    eax,0x8
    44b0:	39 c1                	cmp    ecx,eax
    44b2:	48 0f 4d c1          	cmovge rax,rcx
    44b6:	48 89 c7             	mov    rdi,rax
    44b9:	48 89 c3             	mov    rbx,rax
    44bc:	48 89 85 80 fe ff ff 	mov    QWORD PTR [rbp-0x180],rax
    44c3:	e8 38 d5 ff ff       	call   1a00 <_init+0x348>
    44c8:	48 89 c7             	mov    rdi,rax
    44cb:	48 89 da             	mov    rdx,rbx
    44ce:	be 5a 00 00 00       	mov    esi,0x5a
    44d3:	48 89 85 d0 fe ff ff 	mov    QWORD PTR [rbp-0x130],rax
    44da:	e8 51 d6 ff ff       	call   1b30 <_init+0x478>
    44df:	bf 78 00 00 00       	mov    edi,0x78
    44e4:	48 c7 85 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],0x0
    44eb:	00 00 00 00 
    44ef:	48 c7 85 48 ff ff ff 	mov    QWORD PTR [rbp-0xb8],0x0
    44f6:	00 00 00 00 
    44fa:	48 c7 85 50 ff ff ff 	mov    QWORD PTR [rbp-0xb0],0x0
    4501:	00 00 00 00 
    4505:	e8 f6 d4 ff ff       	call   1a00 <_init+0x348>
    450a:	48 8d 50 78          	lea    rdx,[rax+0x78]
    450e:	4c 8d ad 30 ff ff ff 	lea    r13,[rbp-0xd0]
    4515:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
    4519:	31 db                	xor    ebx,ebx
    451b:	c4 c1 f9 6e f5       	vmovq  xmm6,r13
    4520:	48 89 95 50 ff ff ff 	mov    QWORD PTR [rbp-0xb0],rdx
    4527:	48 89 95 48 ff ff ff 	mov    QWORD PTR [rbp-0xb8],rdx
    452e:	48 8d 95 24 ff ff ff 	lea    rdx,[rbp-0xdc]
    4535:	c4 e3 c9 22 f2 01    	vpinsrq xmm6,xmm6,rdx,0x1
    453b:	c5 fa 7f 00          	vmovdqu XMMWORD PTR [rax],xmm0
    453f:	45 31 e4             	xor    r12d,r12d
    4542:	48 89 85 40 ff ff ff 	mov    QWORD PTR [rbp-0xc0],rax
    4549:	c5 fa 7f 40 10       	vmovdqu XMMWORD PTR [rax+0x10],xmm0
    454e:	48 c7 40 70 00 00 00 	mov    QWORD PTR [rax+0x70],0x0
    4555:	00 
    4556:	48 c7 85 70 ff ff ff 	mov    QWORD PTR [rbp-0x90],0x0
    455d:	00 00 00 00 
    4561:	c5 fa 7f 40 20       	vmovdqu XMMWORD PTR [rax+0x20],xmm0
    4566:	c5 fa 7f 40 30       	vmovdqu XMMWORD PTR [rax+0x30],xmm0
    456b:	c5 fa 7f 40 40       	vmovdqu XMMWORD PTR [rax+0x40],xmm0
    4570:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
    4574:	c5 f9 7f b5 00 ff ff 	vmovdqa XMMWORD PTR [rbp-0x100],xmm6
    457b:	ff 
    457c:	c5 fe 7f 40 50       	vmovdqu YMMWORD PTR [rax+0x50],ymm0
    4581:	31 c0                	xor    eax,eax
    4583:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
    4587:	c5 f9 7f 85 60 ff ff 	vmovdqa XMMWORD PTR [rbp-0xa0],xmm0
    458e:	ff 
    458f:	c5 f8 77             	vzeroupper
    4592:	48 39 c3             	cmp    rbx,rax
    4595:	0f 84 cb 00 00 00    	je     4666 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x236>
    459b:	48 8d 85 40 ff ff ff 	lea    rax,[rbp-0xc0]
    45a2:	bf 30 00 00 00       	mov    edi,0x30
    45a7:	48 c7 03 00 00 00 00 	mov    QWORD PTR [rbx],0x0
    45ae:	4c 89 ad b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],r13
    45b5:	48 89 85 b0 fe ff ff 	mov    QWORD PTR [rbp-0x150],rax
    45bc:	e8 3f d4 ff ff       	call   1a00 <_init+0x348>
    45c1:	48 8d 0d c0 55 00 00 	lea    rcx,[rip+0x55c0]        # 9b88 <vtable for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >+0x10>
    45c8:	48 8d 95 28 ff ff ff 	lea    rdx,[rbp-0xd8]
    45cf:	48 8d b5 38 ff ff ff 	lea    rsi,[rbp-0xc8]
    45d6:	48 89 df             	mov    rdi,rbx
    45d9:	48 89 08             	mov    QWORD PTR [rax],rcx
    45dc:	48 8d 8d 40 ff ff ff 	lea    rcx,[rbp-0xc0]
    45e3:	44 89 60 08          	mov    DWORD PTR [rax+0x8],r12d
    45e7:	4c 89 ad b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],r13
    45ee:	c4 e1 f9 6e f1       	vmovq  xmm6,rcx
    45f3:	48 89 8d b0 fe ff ff 	mov    QWORD PTR [rbp-0x150],rcx
    45fa:	48 89 85 38 ff ff ff 	mov    QWORD PTR [rbp-0xc8],rax
    4601:	c4 e3 c9 22 c2 01    	vpinsrq xmm0,xmm6,rdx,0x1
    4607:	c4 e3 7d 38 85 00 ff 	vinserti128 ymm0,ymm0,XMMWORD PTR [rbp-0x100],0x1
    460e:	ff ff 01 
    4611:	48 8d 15 38 e5 ff ff 	lea    rdx,[rip+0xffffffffffffe538]        # 2b50 <std::thread::_M_thread_deps_never_run()>
    4618:	c5 fe 7f 40 10       	vmovdqu YMMWORD PTR [rax+0x10],ymm0
    461d:	c5 f8 77             	vzeroupper
    4620:	e8 7b d4 ff ff       	call   1aa0 <_init+0x3e8>
    4625:	48 8b bd 38 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc8]
    462c:	48 85 ff             	test   rdi,rdi
    462f:	74 06                	je     4637 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x207>
    4631:	48 8b 07             	mov    rax,QWORD PTR [rdi]
    4634:	ff 50 08             	call   QWORD PTR [rax+0x8]
    4637:	48 8b 85 68 ff ff ff 	mov    rax,QWORD PTR [rbp-0x98]
    463e:	41 ff c4             	inc    r12d
    4641:	48 8d 58 08          	lea    rbx,[rax+0x8]
    4645:	48 89 9d 68 ff ff ff 	mov    QWORD PTR [rbp-0x98],rbx
    464c:	41 83 fc 03          	cmp    r12d,0x3
    4650:	0f 84 be 01 00 00    	je     4814 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x3e4>
    4656:	48 8b 85 70 ff ff ff 	mov    rax,QWORD PTR [rbp-0x90]
    465d:	48 39 c3             	cmp    rbx,rax
    4660:	0f 85 35 ff ff ff    	jne    459b <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x16b>
    4666:	4c 8b bd 60 ff ff ff 	mov    r15,QWORD PTR [rbp-0xa0]
    466d:	48 89 d8             	mov    rax,rbx
    4670:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
    4677:	ff ff 0f 
    467a:	4c 29 f8             	sub    rax,r15
    467d:	48 89 85 f0 fe ff ff 	mov    QWORD PTR [rbp-0x110],rax
    4684:	48 c1 f8 03          	sar    rax,0x3
    4688:	48 39 d0             	cmp    rax,rdx
    468b:	0f 84 4d 0d 00 00    	je     53de <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xfae>
    4691:	49 39 df             	cmp    r15,rbx
    4694:	0f 84 26 0a 00 00    	je     50c0 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xc90>
    469a:	4c 8d 34 00          	lea    r14,[rax+rax*1]
    469e:	49 39 c6             	cmp    r14,rax
    46a1:	0f 82 7f 0a 00 00    	jb     5126 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xcf6>
    46a7:	48 c7 85 18 ff ff ff 	mov    QWORD PTR [rbp-0xe8],0x0
    46ae:	00 00 00 00 
    46b2:	4d 85 f6             	test   r14,r14
    46b5:	0f 85 05 0d 00 00    	jne    53c0 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xf90>
    46bb:	48 8b 85 f0 fe ff ff 	mov    rax,QWORD PTR [rbp-0x110]
    46c2:	48 8b 8d 18 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xe8]
    46c9:	bf 30 00 00 00       	mov    edi,0x30
    46ce:	48 01 c8             	add    rax,rcx
    46d1:	48 89 85 f0 fe ff ff 	mov    QWORD PTR [rbp-0x110],rax
    46d8:	48 c7 00 00 00 00 00 	mov    QWORD PTR [rax],0x0
    46df:	e8 1c d3 ff ff       	call   1a00 <_init+0x348>
    46e4:	48 8d 0d 9d 54 00 00 	lea    rcx,[rip+0x549d]        # 9b88 <vtable for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunMagicMirrorPayload(long, int, int)::{lambda()#1}> > >+0x10>
    46eb:	48 8d b5 40 ff ff ff 	lea    rsi,[rbp-0xc0]
    46f2:	48 8b bd f0 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x110]
    46f9:	48 8d 95 28 ff ff ff 	lea    rdx,[rbp-0xd8]
    4700:	48 89 08             	mov    QWORD PTR [rax],rcx
    4703:	48 8d 8d 30 ff ff ff 	lea    rcx,[rbp-0xd0]
    470a:	48 89 b5 b0 fe ff ff 	mov    QWORD PTR [rbp-0x150],rsi
    4711:	44 89 60 08          	mov    DWORD PTR [rax+0x8],r12d
    4715:	49 89 cb             	mov    r11,rcx
    4718:	48 89 8d b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],rcx
    471f:	48 8d 8d 24 ff ff ff 	lea    rcx,[rbp-0xdc]
    4726:	48 89 85 38 ff ff ff 	mov    QWORD PTR [rbp-0xc8],rax
    472d:	c4 c1 f9 6e db       	vmovq  xmm3,r11
    4732:	c4 e3 e1 22 c9 01    	vpinsrq xmm1,xmm3,rcx,0x1
    4738:	c4 e1 f9 6e de       	vmovq  xmm3,rsi
    473d:	48 8d b5 38 ff ff ff 	lea    rsi,[rbp-0xc8]
    4744:	c4 e3 e1 22 c2 01    	vpinsrq xmm0,xmm3,rdx,0x1
    474a:	48 8d 15 ff e3 ff ff 	lea    rdx,[rip+0xffffffffffffe3ff]        # 2b50 <std::thread::_M_thread_deps_never_run()>
    4751:	c4 e3 7d 38 c1 01    	vinserti128 ymm0,ymm0,xmm1,0x1
    4757:	c5 fe 7f 40 10       	vmovdqu YMMWORD PTR [rax+0x10],ymm0
    475c:	c5 f8 77             	vzeroupper
    475f:	e8 3c d3 ff ff       	call   1aa0 <_init+0x3e8>
    4764:	48 8b bd 38 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc8]
    476b:	48 85 ff             	test   rdi,rdi
    476e:	74 06                	je     4776 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x346>
    4770:	48 8b 07             	mov    rax,QWORD PTR [rdi]
    4773:	ff 50 08             	call   QWORD PTR [rax+0x8]
    4776:	48 8b 85 18 ff ff ff 	mov    rax,QWORD PTR [rbp-0xe8]
    477d:	4c 89 fa             	mov    rdx,r15
    4780:	49 39 df             	cmp    r15,rbx
    4783:	0f 84 d8 0a 00 00    	je     5261 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xe31>
    4789:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
    4790:	48 c7 00 00 00 00 00 	mov    QWORD PTR [rax],0x0
    4797:	48 8b 0a             	mov    rcx,QWORD PTR [rdx]
    479a:	48 83 c2 08          	add    rdx,0x8
    479e:	48 83 c0 08          	add    rax,0x8
    47a2:	48 89 48 f8          	mov    QWORD PTR [rax-0x8],rcx
    47a6:	48 39 d3             	cmp    rbx,rdx
    47a9:	75 e5                	jne    4790 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x360>
    47ab:	48 8b 85 18 ff ff ff 	mov    rax,QWORD PTR [rbp-0xe8]
    47b2:	4c 29 fb             	sub    rbx,r15
    47b5:	48 01 c3             	add    rbx,rax
    47b8:	c4 e1 f9 6e f0       	vmovq  xmm6,rax
    47bd:	48 83 c3 08          	add    rbx,0x8
    47c1:	c4 e3 c9 22 c3 01    	vpinsrq xmm0,xmm6,rbx,0x1
    47c7:	4d 85 ff             	test   r15,r15
    47ca:	74 22                	je     47ee <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x3be>
    47cc:	48 8b b5 70 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x90]
    47d3:	4c 89 ff             	mov    rdi,r15
    47d6:	c5 f9 7f 85 f0 fe ff 	vmovdqa XMMWORD PTR [rbp-0x110],xmm0
    47dd:	ff 
    47de:	4c 29 fe             	sub    rsi,r15
    47e1:	e8 fa d1 ff ff       	call   19e0 <_init+0x328>
    47e6:	c5 f9 6f 85 f0 fe ff 	vmovdqa xmm0,XMMWORD PTR [rbp-0x110]
    47ed:	ff 
    47ee:	48 8b 85 18 ff ff ff 	mov    rax,QWORD PTR [rbp-0xe8]
    47f5:	41 ff c4             	inc    r12d
    47f8:	c5 f9 7f 85 60 ff ff 	vmovdqa XMMWORD PTR [rbp-0xa0],xmm0
    47ff:	ff 
    4800:	4c 01 f0             	add    rax,r14
    4803:	48 89 85 70 ff ff ff 	mov    QWORD PTR [rbp-0x90],rax
    480a:	41 83 fc 03          	cmp    r12d,0x3
    480e:	0f 85 42 fe ff ff    	jne    4656 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x226>
    4814:	e8 d7 d1 ff ff       	call   19f0 <_init+0x338>
    4819:	48 8b b5 28 ff ff ff 	mov    rsi,QWORD PTR [rbp-0xd8]
    4820:	49 89 c6             	mov    r14,rax
    4823:	48 85 f6             	test   rsi,rsi
    4826:	0f 8e 0d 0a 00 00    	jle    5239 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xe09>
    482c:	48 8b 85 a8 fe ff ff 	mov    rax,QWORD PTR [rbp-0x158]
    4833:	8b 8d a8 fe ff ff    	mov    ecx,DWORD PTR [rbp-0x158]
    4839:	45 31 ed             	xor    r13d,r13d
    483c:	4d 89 f3             	mov    r11,r14
    483f:	48 c7 85 c0 fe ff ff 	mov    QWORD PTR [rbp-0x140],0x0
    4846:	00 00 00 00 
    484a:	48 c1 e0 20          	shl    rax,0x20
    484e:	c5 f9 6e d1          	vmovd  xmm2,ecx
    4852:	48 89 85 d8 fe ff ff 	mov    QWORD PTR [rbp-0x128],rax
    4859:	8d 41 07             	lea    eax,[rcx+0x7]
    485c:	83 e0 f8             	and    eax,0xfffffff8
    485f:	44 8d 78 20          	lea    r15d,[rax+0x20]
    4863:	4c 89 bd e8 fe ff ff 	mov    QWORD PTR [rbp-0x118],r15
    486a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
    4870:	48 63 85 24 ff ff ff 	movsxd rax,DWORD PTR [rbp-0xdc]
    4877:	48 8b 9d 30 ff ff ff 	mov    rbx,QWORD PTR [rbp-0xd0]
    487e:	4c 8b 85 e8 fe ff ff 	mov    r8,QWORD PTR [rbp-0x118]
    4885:	4c 29 ee             	sub    rsi,r13
    4888:	48 39 c6             	cmp    rsi,rax
    488b:	48 8b 7b 30          	mov    rdi,QWORD PTR [rbx+0x30]
    488f:	48 0f 4e c6          	cmovle rax,rsi
    4893:	4c 0f af c0          	imul   r8,rax
    4897:	48 89 c1             	mov    rcx,rax
    489a:	49 01 f8             	add    r8,rdi
    489d:	4c 89 c0             	mov    rax,r8
    48a0:	48 2b 43 38          	sub    rax,QWORD PTR [rbx+0x38]
    48a4:	48 3b 43 18          	cmp    rax,QWORD PTR [rbx+0x18]
    48a8:	0f 8f 67 01 00 00    	jg     4a15 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x5e5>
    48ae:	48 85 c9             	test   rcx,rcx
    48b1:	0f 8e 01 02 00 00    	jle    4ab8 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x688>
    48b7:	c5 f9 7e d0          	vmovd  eax,xmm2
    48bb:	85 c0                	test   eax,eax
    48bd:	0f 8f 7a 04 00 00    	jg     4d3d <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x90d>
    48c3:	4c 8b 63 10          	mov    r12,QWORD PTR [rbx+0x10]
    48c7:	8d 71 ff             	lea    esi,[rcx-0x1]
    48ca:	48 89 da             	mov    rdx,rbx
    48cd:	49 ba 15 7c 4a 7f b9 	movabs r10,0x9e3779b97f4a7c15
    48d4:	79 37 9e 
    48d7:	4d 0f af d5          	imul   r10,r13
    48db:	49 8d 44 35 01       	lea    rax,[r13+rsi*1+0x1]
    48e0:	4d 89 ee             	mov    r14,r13
    48e3:	4c 89 ad 00 ff ff ff 	mov    QWORD PTR [rbp-0x100],r13
    48ea:	48 89 85 18 ff ff ff 	mov    QWORD PTR [rbp-0xe8],rax
    48f1:	31 c0                	xor    eax,eax
    48f3:	48 89 8d f0 fe ff ff 	mov    QWORD PTR [rbp-0x110],rcx
    48fa:	48 89 bd 10 ff ff ff 	mov    QWORD PTR [rbp-0xf0],rdi
    4901:	48 89 c1             	mov    rcx,rax
    4904:	4c 8b ad d8 fe ff ff 	mov    r13,QWORD PTR [rbp-0x128]
    490b:	48 89 f8             	mov    rax,rdi
    490e:	c4 e1 f9 6e fe       	vmovq  xmm7,rsi
    4913:	48 8b bd e8 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x118]
    491a:	4c 89 e3             	mov    rbx,r12
    491d:	49 89 d4             	mov    r12,rdx
    4920:	e9 7f 00 00 00       	jmp    49a4 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x574>
    4925:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    492c:	00 00 00 00 
    4930:	45 31 ff             	xor    r15d,r15d
    4933:	81 fa ac 0d 00 00    	cmp    edx,0xdac
    4939:	41 0f 9f c7          	setg   r15b
    493d:	45 01 ff             	add    r15d,r15d
    4940:	4d 63 c7             	movsxd r8,r15d
    4943:	49 01 d9             	add    r9,rbx
    4946:	c5 f9 6e ee          	vmovd  xmm5,esi
    494a:	4d 09 e8             	or     r8,r13
    494d:	48 01 f8             	add    rax,rdi
    4950:	c4 c1 7a 7f 01       	vmovdqu XMMWORD PTR [r9],xmm0
    4955:	c4 e3 51 22 ca 01    	vpinsrd xmm1,xmm5,edx,0x1
    495b:	c4 c3 69 22 c7 01    	vpinsrd xmm0,xmm2,r15d,0x1
    4961:	48 63 d2             	movsxd rdx,edx
    4964:	c5 f1 6c c8          	vpunpcklqdq xmm1,xmm1,xmm0
    4968:	49 ff c6             	inc    r14
    496b:	c4 c1 7a 7f 49 10    	vmovdqu XMMWORD PTR [r9+0x10],xmm1
    4971:	49 89 f1             	mov    r9,rsi
    4974:	49 c1 e1 20          	shl    r9,0x20
    4978:	4c 09 ca             	or     rdx,r9
    497b:	4c 31 c2             	xor    rdx,r8
    497e:	4d 89 d0             	mov    r8,r10
    4981:	4d 31 d8             	xor    r8,r11
    4984:	49 31 d0             	xor    r8,rdx
    4987:	48 ba 15 7c 4a 7f b9 	movabs rdx,0x9e3779b97f4a7c15
    498e:	79 37 9e 
    4991:	4c 31 c1             	xor    rcx,r8
    4994:	49 01 d2             	add    r10,rdx
    4997:	4c 39 b5 18 ff ff ff 	cmp    QWORD PTR [rbp-0xe8],r14
    499e:	0f 84 dc 00 00 00    	je     4a80 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x650>
    49a4:	4d 8b 4c 24 20       	mov    r9,QWORD PTR [r12+0x20]
    49a9:	43 8d 14 f6          	lea    edx,[r14+r14*8]
    49ad:	c4 c1 f9 6e e6       	vmovq  xmm4,r14
    49b2:	44 89 f6             	mov    esi,r14d
    49b5:	41 8d 14 96          	lea    edx,[r14+rdx*4]
    49b9:	c4 c3 d9 22 c3 01    	vpinsrq xmm0,xmm4,r11,0x1
    49bf:	83 e6 3f             	and    esi,0x3f
    49c2:	81 e2 ff 0f 00 00    	and    edx,0xfff
    49c8:	83 c2 78             	add    edx,0x78
    49cb:	49 21 c1             	and    r9,rax
    49ce:	41 f6 c6 7f          	test   r14b,0x7f
    49d2:	0f 85 58 ff ff ff    	jne    4930 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x500>
    49d8:	41 b8 01 00 00 00    	mov    r8d,0x1
    49de:	41 bf 01 00 00 00    	mov    r15d,0x1
    49e4:	e9 5a ff ff ff       	jmp    4943 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x513>
    49e9:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
    49f0:	48 b8 ff ff ff ff ff 	movabs rax,0x7fffffffffffffff
    49f7:	ff ff 7f 
    49fa:	48 39 c7             	cmp    rdi,rax
    49fd:	75 04                	jne    4a03 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x5d3>
    49ff:	48 8b 7b 30          	mov    rdi,QWORD PTR [rbx+0x30]
    4a03:	4c 89 c0             	mov    rax,r8
    4a06:	48 29 f8             	sub    rax,rdi
    4a09:	48 3b 43 18          	cmp    rax,QWORD PTR [rbx+0x18]
    4a0d:	0f 8e 1d 03 00 00    	jle    4d30 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x900>
    4a13:	f3 90                	pause
    4a15:	c5 f9 6e 43 28       	vmovd  xmm0,DWORD PTR [rbx+0x28]
    4a1a:	c5 f9 6f 0d be 2c 00 	vmovdqa xmm1,XMMWORD PTR [rip+0x2cbe]        # 76e0 <typeinfo name for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunPacedLatency()::{lambda()#1}> > >+0x80>
    4a21:	00 
    4a22:	b8 00 02 00 00       	mov    eax,0x200
    4a27:	48 bf ff ff ff ff ff 	movabs rdi,0x7fffffffffffffff
    4a2e:	ff ff 7f 
    4a31:	c4 e2 79 3f c1       	vpmaxud xmm0,xmm0,xmm1
    4a36:	c5 f9 7e c2          	vmovd  edx,xmm0
    4a3a:	48 83 c2 04          	add    rdx,0x4
    4a3e:	48 c1 e2 07          	shl    rdx,0x7
    4a42:	eb 15                	jmp    4a59 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x629>
    4a44:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    4a4b:	00 00 00 00 
    4a4f:	90                   	nop
    4a50:	48 83 e8 80          	sub    rax,0xffffffffffffff80
    4a54:	48 39 c2             	cmp    rdx,rax
    4a57:	74 97                	je     49f0 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x5c0>
    4a59:	48 8b 33             	mov    rsi,QWORD PTR [rbx]
    4a5c:	8b 34 06             	mov    esi,DWORD PTR [rsi+rax*1]
    4a5f:	85 f6                	test   esi,esi
    4a61:	74 ed                	je     4a50 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x620>
    4a63:	48 8b 33             	mov    rsi,QWORD PTR [rbx]
    4a66:	48 8b 74 06 08       	mov    rsi,QWORD PTR [rsi+rax*1+0x8]
    4a6b:	48 39 f7             	cmp    rdi,rsi
    4a6e:	48 0f 4f fe          	cmovg  rdi,rsi
    4a72:	eb dc                	jmp    4a50 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x620>
    4a74:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    4a7b:	00 00 00 00 
    4a7f:	90                   	nop
    4a80:	48 8b 95 e8 fe ff ff 	mov    rdx,QWORD PTR [rbp-0x118]
    4a87:	48 8b bd 10 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xf0]
    4a8e:	48 89 c8             	mov    rax,rcx
    4a91:	c4 e1 f9 7e fe       	vmovq  rsi,xmm7
    4a96:	4c 8b ad 00 ff ff ff 	mov    r13,QWORD PTR [rbp-0x100]
    4a9d:	48 8b 8d f0 fe ff ff 	mov    rcx,QWORD PTR [rbp-0x110]
    4aa4:	4c 89 e3             	mov    rbx,r12
    4aa7:	48 0f af f2          	imul   rsi,rdx
    4aab:	48 01 d7             	add    rdi,rdx
    4aae:	48 01 f7             	add    rdi,rsi
    4ab1:	48 31 85 c0 fe ff ff 	xor    QWORD PTR [rbp-0x140],rax
    4ab8:	48 8b 03             	mov    rax,QWORD PTR [rbx]
    4abb:	48 89 7b 30          	mov    QWORD PTR [rbx+0x30],rdi
    4abf:	49 01 cd             	add    r13,rcx
    4ac2:	48 89 b8 80 00 00 00 	mov    QWORD PTR [rax+0x80],rdi
    4ac9:	48 8b 03             	mov    rax,QWORD PTR [rbx]
    4acc:	48 89 b8 00 01 00 00 	mov    QWORD PTR [rax+0x100],rdi
    4ad3:	48 8b b5 28 ff ff ff 	mov    rsi,QWORD PTR [rbp-0xd8]
    4ada:	4c 39 ee             	cmp    rsi,r13
    4add:	0f 8f 8d fd ff ff    	jg     4870 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x440>
    4ae3:	4d 89 de             	mov    r14,r11
    4ae6:	4c 8b a5 68 ff ff ff 	mov    r12,QWORD PTR [rbp-0x98]
    4aed:	48 8b 9d 60 ff ff ff 	mov    rbx,QWORD PTR [rbp-0xa0]
    4af4:	4c 39 e3             	cmp    rbx,r12
    4af7:	74 18                	je     4b11 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x6e1>
    4af9:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [rax+0x0]
    4b00:	48 89 df             	mov    rdi,rbx
    4b03:	e8 a8 cf ff ff       	call   1ab0 <_init+0x3f8>
    4b08:	48 83 c3 08          	add    rbx,0x8
    4b0c:	49 39 dc             	cmp    r12,rbx
    4b0f:	75 ef                	jne    4b00 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x6d0>
    4b11:	e8 da ce ff ff       	call   19f0 <_init+0x338>
    4b16:	48 8b 8d 48 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xb8]
    4b1d:	48 89 c6             	mov    rsi,rax
    4b20:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
    4b27:	48 39 c1             	cmp    rcx,rax
    4b2a:	0f 84 f8 06 00 00    	je     5228 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xdf8>
    4b30:	48 8b 95 28 ff ff ff 	mov    rdx,QWORD PTR [rbp-0xd8]
    4b37:	4c 8b 85 c0 fe ff ff 	mov    r8,QWORD PTR [rbp-0x140]
    4b3e:	bb 01 00 00 00       	mov    ebx,0x1
    4b43:	31 ff                	xor    edi,edi
    4b45:	eb 14                	jmp    4b5b <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x72b>
    4b47:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
    4b4e:	00 00 
    4b50:	48 83 c0 28          	add    rax,0x28
    4b54:	31 db                	xor    ebx,ebx
    4b56:	48 39 c1             	cmp    rcx,rax
    4b59:	74 15                	je     4b70 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x740>
    4b5b:	48 3b 10             	cmp    rdx,QWORD PTR [rax]
    4b5e:	75 f0                	jne    4b50 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x720>
    4b60:	4c 39 40 08          	cmp    QWORD PTR [rax+0x8],r8
    4b64:	0f 45 df             	cmovne ebx,edi
    4b67:	48 83 c0 28          	add    rax,0x28
    4b6b:	48 39 c1             	cmp    rcx,rax
    4b6e:	75 eb                	jne    4b5b <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x72b>
    4b70:	44 8b 85 a8 fe ff ff 	mov    r8d,DWORD PTR [rbp-0x158]
    4b77:	48 89 f0             	mov    rax,rsi
    4b7a:	4c 8d 65 80          	lea    r12,[rbp-0x80]
    4b7e:	c5 f8 57 c0          	vxorps xmm0,xmm0,xmm0
    4b82:	4c 29 f0             	sub    rax,r14
    4b85:	c4 e1 fb 2a d2       	vcvtsi2sd xmm2,xmm0,rdx
    4b8a:	be 40 00 00 00       	mov    esi,0x40
    4b8f:	48 8d 15 ca 26 00 00 	lea    rdx,[rip+0x26ca]        # 7260 <_fini+0x14c>
    4b96:	c4 e1 fb 2a d8       	vcvtsi2sd xmm3,xmm0,rax
    4b9b:	4c 89 e7             	mov    rdi,r12
    4b9e:	31 c0                	xor    eax,eax
    4ba0:	c5 e3 5e 1d 48 2b 00 	vdivsd xmm3,xmm3,QWORD PTR [rip+0x2b48]        # 76f0 <typeinfo name for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunPacedLatency()::{lambda()#1}> > >+0x90>
    4ba7:	00 
    4ba8:	c5 eb 5e 0d 58 2b 00 	vdivsd xmm1,xmm2,QWORD PTR [rip+0x2b58]        # 7708 <typeinfo name for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunPacedLatency()::{lambda()#1}> > >+0xa8>
    4baf:	00 
    4bb0:	c5 fb 11 9d 00 ff ff 	vmovsd QWORD PTR [rbp-0x100],xmm3
    4bb7:	ff 
    4bb8:	c5 f3 5e cb          	vdivsd xmm1,xmm1,xmm3
    4bbc:	c5 fb 11 8d f0 fe ff 	vmovsd QWORD PTR [rbp-0x110],xmm1
    4bc3:	ff 
    4bc4:	41 8d 48 07          	lea    ecx,[r8+0x7]
    4bc8:	83 e1 f8             	and    ecx,0xfffffff8
    4bcb:	83 c1 20             	add    ecx,0x20
    4bce:	62 f1 7f 08 7b c1    	vcvtusi2sd xmm0,xmm0,ecx
    4bd4:	c5 fb 59 d2          	vmulsd xmm2,xmm0,xmm2
    4bd8:	c5 eb 59 15 30 2b 00 	vmulsd xmm2,xmm2,QWORD PTR [rip+0x2b30]        # 7710 <typeinfo name for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunPacedLatency()::{lambda()#1}> > >+0xb0>
    4bdf:	00 
    4be0:	c5 eb 5e d3          	vdivsd xmm2,xmm2,xmm3
    4be4:	c5 fb 11 95 18 ff ff 	vmovsd QWORD PTR [rbp-0xe8],xmm2
    4beb:	ff 
    4bec:	e8 ef cf ff ff       	call   1be0 <_init+0x528>
    4bf1:	48 8b 85 40 ff ff ff 	mov    rax,QWORD PTR [rbp-0xc0]
    4bf8:	84 db                	test   bl,bl
    4bfa:	48 8d 15 6f 25 00 00 	lea    rdx,[rip+0x256f]        # 7170 <_fini+0x5c>
    4c01:	4c 89 e6             	mov    rsi,r12
    4c04:	48 8d 3d 7d 26 00 00 	lea    rdi,[rip+0x267d]        # 7288 <_fini+0x174>
    4c0b:	c5 fb 10 9d 00 ff ff 	vmovsd xmm3,QWORD PTR [rbp-0x100]
    4c12:	ff 
    4c13:	c5 fb 10 95 18 ff ff 	vmovsd xmm2,QWORD PTR [rbp-0xe8]
    4c1a:	ff 
    4c1b:	c5 e3 59 05 dd 2a 00 	vmulsd xmm0,xmm3,QWORD PTR [rip+0x2add]        # 7700 <typeinfo name for std::thread::_State_impl<std::thread::_Invoker<std::tuple<hotpath::episode18::RunPacedLatency()::{lambda()#1}> > >+0xa0>
    4c22:	00 
    4c23:	c5 fb 10 8d f0 fe ff 	vmovsd xmm1,QWORD PTR [rbp-0x110]
    4c2a:	ff 
    4c2b:	48 8b 48 08          	mov    rcx,QWORD PTR [rax+0x8]
    4c2f:	48 8d 05 3f 25 00 00 	lea    rax,[rip+0x253f]        # 7175 <_fini+0x61>
    4c36:	48 0f 44 d0          	cmove  rdx,rax
    4c3a:	b8 03 00 00 00       	mov    eax,0x3
    4c3f:	e8 7c ce ff ff       	call   1ac0 <_init+0x408>
    4c44:	48 8b bd 60 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xa0]
    4c4b:	48 8b 95 68 ff ff ff 	mov    rdx,QWORD PTR [rbp-0x98]
    4c52:	48 89 f8             	mov    rax,rdi
    4c55:	48 39 fa             	cmp    rdx,rdi
    4c58:	74 19                	je     4c73 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x843>
    4c5a:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
    4c60:	48 83 38 00          	cmp    QWORD PTR [rax],0x0
    4c64:	0f 85 51 07 00 00    	jne    53bb <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xf8b>
    4c6a:	48 83 c0 08          	add    rax,0x8
    4c6e:	48 39 c2             	cmp    rdx,rax
    4c71:	75 ed                	jne    4c60 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x830>
    4c73:	48 85 ff             	test   rdi,rdi
    4c76:	74 0f                	je     4c87 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x857>
    4c78:	48 8b b5 70 ff ff ff 	mov    rsi,QWORD PTR [rbp-0x90]
    4c7f:	48 29 fe             	sub    rsi,rdi
    4c82:	e8 59 cd ff ff       	call   19e0 <_init+0x328>
    4c87:	48 8b bd 40 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xc0]
    4c8e:	48 85 ff             	test   rdi,rdi
    4c91:	74 0f                	je     4ca2 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x872>
    4c93:	48 8b b5 50 ff ff ff 	mov    rsi,QWORD PTR [rbp-0xb0]
    4c9a:	48 29 fe             	sub    rsi,rdi
    4c9d:	e8 3e cd ff ff       	call   19e0 <_init+0x328>
    4ca2:	48 8b b5 80 fe ff ff 	mov    rsi,QWORD PTR [rbp-0x180]
    4ca9:	48 8b bd d0 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x130]
    4cb0:	e8 2b cd ff ff       	call   19e0 <_init+0x328>
    4cb5:	48 8b 9d 30 ff ff ff 	mov    rbx,QWORD PTR [rbp-0xd0]
    4cbc:	48 85 db             	test   rbx,rbx
    4cbf:	74 3f                	je     4d00 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x8d0>
    4cc1:	48 8b 7b 10          	mov    rdi,QWORD PTR [rbx+0x10]
    4cc5:	48 85 ff             	test   rdi,rdi
    4cc8:	74 0d                	je     4cd7 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x8a7>
    4cca:	48 8b 43 18          	mov    rax,QWORD PTR [rbx+0x18]
    4cce:	48 8d 34 00          	lea    rsi,[rax+rax*1]
    4cd2:	e8 79 cd ff ff       	call   1a50 <_init+0x398>
    4cd7:	48 8b 3b             	mov    rdi,QWORD PTR [rbx]
    4cda:	48 85 ff             	test   rdi,rdi
    4cdd:	74 14                	je     4cf3 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x8c3>
    4cdf:	80 7b 08 00          	cmp    BYTE PTR [rbx+0x8],0x0
    4ce3:	0f 84 26 04 00 00    	je     510f <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xcdf>
    4ce9:	be 00 10 00 00       	mov    esi,0x1000
    4cee:	e8 5d cd ff ff       	call   1a50 <_init+0x398>
    4cf3:	be 40 00 00 00       	mov    esi,0x40
    4cf8:	48 89 df             	mov    rdi,rbx
    4cfb:	e8 e0 cc ff ff       	call   19e0 <_init+0x328>
    4d00:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    4d04:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    4d0b:	00 00 
    4d0d:	0f 85 5b 05 00 00    	jne    526e <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xe3e>
    4d13:	48 81 c4 60 01 00 00 	add    rsp,0x160
    4d1a:	5b                   	pop    rbx
    4d1b:	41 5a                	pop    r10
    4d1d:	41 5c                	pop    r12
    4d1f:	41 5d                	pop    r13
    4d21:	41 5e                	pop    r14
    4d23:	41 5f                	pop    r15
    4d25:	5d                   	pop    rbp
    4d26:	49 8d 62 f8          	lea    rsp,[r10-0x8]
    4d2a:	c3                   	ret
    4d2b:	0f 1f 44 00 00       	nop    DWORD PTR [rax+rax*1+0x0]
    4d30:	48 89 7b 38          	mov    QWORD PTR [rbx+0x38],rdi
    4d34:	48 8b 7b 30          	mov    rdi,QWORD PTR [rbx+0x30]
    4d38:	e9 71 fb ff ff       	jmp    48ae <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x47e>
    4d3d:	83 f8 07             	cmp    eax,0x7
    4d40:	0f 8e 10 02 00 00    	jle    4f56 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xb26>
    4d46:	44 8d 61 ff          	lea    r12d,[rcx-0x1]
    4d4a:	c5 f9 7e d2          	vmovd  edx,xmm2
    4d4e:	48 89 9d 00 ff ff ff 	mov    QWORD PTR [rbp-0x100],rbx
    4d55:	49 89 fe             	mov    r14,rdi
    4d58:	4b 8d 44 25 01       	lea    rax,[r13+r12*1+0x1]
    4d5d:	48 63 d2             	movsxd rdx,edx
    4d60:	4c 89 eb             	mov    rbx,r13
    4d63:	c5 f9 7e 95 20 ff ff 	vmovd  DWORD PTR [rbp-0xe0],xmm2
    4d6a:	ff 
    4d6b:	48 89 85 c8 fe ff ff 	mov    QWORD PTR [rbp-0x138],rax
    4d72:	31 c0                	xor    eax,eax
    4d74:	48 89 95 10 ff ff ff 	mov    QWORD PTR [rbp-0xf0],rdx
    4d7b:	4c 89 9d 18 ff ff ff 	mov    QWORD PTR [rbp-0xe8],r11
    4d82:	4c 89 ad a0 fe ff ff 	mov    QWORD PTR [rbp-0x160],r13
    4d89:	48 89 85 f0 fe ff ff 	mov    QWORD PTR [rbp-0x110],rax
    4d90:	48 89 8d 98 fe ff ff 	mov    QWORD PTR [rbp-0x168],rcx
    4d97:	48 89 bd 90 fe ff ff 	mov    QWORD PTR [rbp-0x170],rdi
    4d9e:	4c 89 a5 88 fe ff ff 	mov    QWORD PTR [rbp-0x178],r12
    4da5:	e9 12 01 00 00       	jmp    4ebc <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xa8c>
    4daa:	66 0f 1f 44 00 00    	nop    WORD PTR [rax+rax*1+0x0]
    4db0:	31 c0                	xor    eax,eax
    4db2:	41 81 ff ac 0d 00 00 	cmp    r15d,0xdac
    4db9:	0f 9f c0             	setg   al
    4dbc:	01 c0                	add    eax,eax
    4dbe:	4c 63 e8             	movsxd r13,eax
    4dc1:	48 8b 8d 00 ff ff ff 	mov    rcx,QWORD PTR [rbp-0x100]
    4dc8:	c5 f9 6e 9d 20 ff ff 	vmovd  xmm3,DWORD PTR [rbp-0xe0]
    4dcf:	ff 
    4dd0:	c4 c1 79 6e f4       	vmovd  xmm6,r12d
    4dd5:	49 b9 15 7c 4a 7f b9 	movabs r9,0x9e3779b97f4a7c15
    4ddc:	79 37 9e 
    4ddf:	c4 c3 49 22 cf 01    	vpinsrd xmm1,xmm6,r15d,0x1
    4de5:	4c 0f af cb          	imul   r9,rbx
    4de9:	49 c1 e4 20          	shl    r12,0x20
    4ded:	4c 89 8d e0 fe ff ff 	mov    QWORD PTR [rbp-0x120],r9
    4df4:	48 8b 71 10          	mov    rsi,QWORD PTR [rcx+0x10]
    4df8:	48 8d 3c 16          	lea    rdi,[rsi+rdx*1]
    4dfc:	c5 fa 7f 07          	vmovdqu XMMWORD PTR [rdi],xmm0
    4e00:	c4 e3 61 22 c0 01    	vpinsrd xmm0,xmm3,eax,0x1
    4e06:	c5 f1 6c c8          	vpunpcklqdq xmm1,xmm1,xmm0
    4e0a:	c5 fa 7f 4f 10       	vmovdqu XMMWORD PTR [rdi+0x10],xmm1
    4e0f:	48 8d 7c 16 20       	lea    rdi,[rsi+rdx*1+0x20]
    4e14:	48 8b 95 10 ff ff ff 	mov    rdx,QWORD PTR [rbp-0xf0]
    4e1b:	48 8b b5 d0 fe ff ff 	mov    rsi,QWORD PTR [rbp-0x130]
    4e22:	e8 c9 cd ff ff       	call   1bf0 <_init+0x538>
    4e27:	4c 8b 8d e0 fe ff ff 	mov    r9,QWORD PTR [rbp-0x120]
    4e2e:	48 b9 00 00 00 00 00 	movabs rcx,0xb0b0000000000000
    4e35:	00 b0 b0 
    4e38:	c4 e3 fb f0 d3 29    	rorx   rdx,rbx,0x29
    4e3e:	48 31 ca             	xor    rdx,rcx
    4e41:	48 8b 8d 10 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xf0]
    4e48:	48 89 c7             	mov    rdi,rax
    4e4b:	48 b8 00 00 00 00 00 	movabs rax,0xa11ce00000000000
    4e52:	e0 1c a1 
    4e55:	4d 63 d7             	movsxd r10,r15d
    4e58:	48 ff c3             	inc    rbx
    4e5b:	4d 09 d4             	or     r12,r10
    4e5e:	4c 31 c8             	xor    rax,r9
    4e61:	48 89 07             	mov    QWORD PTR [rdi],rax
    4e64:	48 89 54 0f f8       	mov    QWORD PTR [rdi+rcx*1-0x8],rdx
    4e69:	48 8b 8d d8 fe ff ff 	mov    rcx,QWORD PTR [rbp-0x128]
    4e70:	c4 e3 fb f0 c0 35    	rorx   rax,rax,0x35
    4e76:	c4 e3 fb f0 d2 13    	rorx   rdx,rdx,0x13
    4e7c:	48 31 d0             	xor    rax,rdx
    4e7f:	49 09 cd             	or     r13,rcx
    4e82:	48 8b 8d f0 fe ff ff 	mov    rcx,QWORD PTR [rbp-0x110]
    4e89:	4d 31 ec             	xor    r12,r13
    4e8c:	49 31 cc             	xor    r12,rcx
    4e8f:	48 8b 8d 18 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xe8]
    4e96:	49 31 c9             	xor    r9,rcx
    4e99:	4c 31 c8             	xor    rax,r9
    4e9c:	4c 31 e0             	xor    rax,r12
    4e9f:	48 89 85 f0 fe ff ff 	mov    QWORD PTR [rbp-0x110],rax
    4ea6:	48 8b 85 e8 fe ff ff 	mov    rax,QWORD PTR [rbp-0x118]
    4ead:	49 01 c6             	add    r14,rax
    4eb0:	48 8b 85 c8 fe ff ff 	mov    rax,QWORD PTR [rbp-0x138]
    4eb7:	48 39 c3             	cmp    rbx,rax
    4eba:	74 4f                	je     4f0b <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xadb>
    4ebc:	48 8b 85 00 ff ff ff 	mov    rax,QWORD PTR [rbp-0x100]
    4ec3:	41 89 dc             	mov    r12d,ebx
    4ec6:	c4 e1 f9 6e fb       	vmovq  xmm7,rbx
    4ecb:	c4 e3 c1 22 85 18 ff 	vpinsrq xmm0,xmm7,QWORD PTR [rbp-0xe8],0x1
    4ed2:	ff ff 01 
    4ed5:	41 83 e4 3f          	and    r12d,0x3f
    4ed9:	48 8b 50 20          	mov    rdx,QWORD PTR [rax+0x20]
    4edd:	8d 04 db             	lea    eax,[rbx+rbx*8]
    4ee0:	44 8d 14 83          	lea    r10d,[rbx+rax*4]
    4ee4:	41 81 e2 ff 0f 00 00 	and    r10d,0xfff
    4eeb:	45 8d 7a 78          	lea    r15d,[r10+0x78]
    4eef:	4c 21 f2             	and    rdx,r14
    4ef2:	f6 c3 7f             	test   bl,0x7f
    4ef5:	0f 85 b5 fe ff ff    	jne    4db0 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x980>
    4efb:	41 bd 01 00 00 00    	mov    r13d,0x1
    4f01:	b8 01 00 00 00       	mov    eax,0x1
    4f06:	e9 b6 fe ff ff       	jmp    4dc1 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x991>
    4f0b:	48 8b 95 e8 fe ff ff 	mov    rdx,QWORD PTR [rbp-0x118]
    4f12:	4c 8b a5 88 fe ff ff 	mov    r12,QWORD PTR [rbp-0x178]
    4f19:	48 8b bd 90 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x170]
    4f20:	49 89 cb             	mov    r11,rcx
    4f23:	c5 f9 6e 95 20 ff ff 	vmovd  xmm2,DWORD PTR [rbp-0xe0]
    4f2a:	ff 
    4f2b:	48 8b 9d 00 ff ff ff 	mov    rbx,QWORD PTR [rbp-0x100]
    4f32:	4c 8b ad a0 fe ff ff 	mov    r13,QWORD PTR [rbp-0x160]
    4f39:	48 8b 85 f0 fe ff ff 	mov    rax,QWORD PTR [rbp-0x110]
    4f40:	48 8b 8d 98 fe ff ff 	mov    rcx,QWORD PTR [rbp-0x168]
    4f47:	4c 0f af e2          	imul   r12,rdx
    4f4b:	48 01 d7             	add    rdi,rdx
    4f4e:	4c 01 e7             	add    rdi,r12
    4f51:	e9 5b fb ff ff       	jmp    4ab1 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x681>
    4f56:	4c 8b bd d0 fe ff ff 	mov    r15,QWORD PTR [rbp-0x130]
    4f5d:	8d 51 ff             	lea    edx,[rcx-0x1]
    4f60:	49 89 f9             	mov    r9,rdi
    4f63:	48 89 bd f0 fe ff ff 	mov    QWORD PTR [rbp-0x110],rdi
    4f6a:	49 8d 44 15 01       	lea    rax,[r13+rdx*1+0x1]
    4f6f:	c4 e1 f9 6e f2       	vmovq  xmm6,rdx
    4f74:	4d 89 ec             	mov    r12,r13
    4f77:	c5 f9 7e d2          	vmovd  edx,xmm2
    4f7b:	c4 e1 f9 6e d8       	vmovq  xmm3,rax
    4f80:	48 89 df             	mov    rdi,rbx
    4f83:	31 c0                	xor    eax,eax
    4f85:	4c 89 ad 18 ff ff ff 	mov    QWORD PTR [rbp-0xe8],r13
    4f8c:	c5 f9 6f d3          	vmovdqa xmm2,xmm3
    4f90:	48 89 8d 00 ff ff ff 	mov    QWORD PTR [rbp-0x100],rcx
    4f97:	66 0f 1f 84 00 00 00 	nop    WORD PTR [rax+rax*1+0x0]
    4f9e:	00 00 
    4fa0:	4c 8b 57 20          	mov    r10,QWORD PTR [rdi+0x20]
    4fa4:	43 8d 34 e4          	lea    esi,[r12+r12*8]
    4fa8:	c4 c1 f9 6e fc       	vmovq  xmm7,r12
    4fad:	44 89 e1             	mov    ecx,r12d
    4fb0:	45 8d 04 b4          	lea    r8d,[r12+rsi*4]
    4fb4:	c4 c3 c1 22 c3 01    	vpinsrq xmm0,xmm7,r11,0x1
    4fba:	83 e1 3f             	and    ecx,0x3f
    4fbd:	41 81 e0 ff 0f 00 00 	and    r8d,0xfff
    4fc4:	41 83 c0 78          	add    r8d,0x78
    4fc8:	4d 21 ca             	and    r10,r9
    4fcb:	41 f6 c4 7f          	test   r12b,0x7f
    4fcf:	0f 84 db 00 00 00    	je     50b0 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xc80>
    4fd5:	31 f6                	xor    esi,esi
    4fd7:	41 81 f8 ac 0d 00 00 	cmp    r8d,0xdac
    4fde:	40 0f 9f c6          	setg   sil
    4fe2:	01 f6                	add    esi,esi
    4fe4:	4c 63 f6             	movsxd r14,esi
    4fe7:	48 8b 5f 10          	mov    rbx,QWORD PTR [rdi+0x10]
    4feb:	c5 f9 6e da          	vmovd  xmm3,edx
    4fef:	c5 f9 6e f9          	vmovd  xmm7,ecx
    4ff3:	c4 c3 41 22 c8 01    	vpinsrd xmm1,xmm7,r8d,0x1
    4ff9:	4e 8d 2c 13          	lea    r13,[rbx+r10*1]
    4ffd:	4a 8d 5c 13 20       	lea    rbx,[rbx+r10*1+0x20]
    5002:	c4 c1 7a 7f 45 00    	vmovdqu XMMWORD PTR [r13+0x0],xmm0
    5008:	c4 e3 61 22 c6 01    	vpinsrd xmm0,xmm3,esi,0x1
    500e:	c5 f1 6c c8          	vpunpcklqdq xmm1,xmm1,xmm0
    5012:	c4 c1 7a 7f 4d 10    	vmovdqu XMMWORD PTR [r13+0x10],xmm1
    5018:	85 d2                	test   edx,edx
    501a:	74 14                	je     5030 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xc00>
    501c:	31 f6                	xor    esi,esi
    501e:	41 89 f2             	mov    r10d,esi
    5021:	ff c6                	inc    esi
    5023:	47 0f b6 2c 17       	movzx  r13d,BYTE PTR [r15+r10*1]
    5028:	46 88 2c 13          	mov    BYTE PTR [rbx+r10*1],r13b
    502c:	39 d6                	cmp    esi,edx
    502e:	72 ee                	jb     501e <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xbee>
    5030:	48 89 ce             	mov    rsi,rcx
    5033:	48 8b 8d d8 fe ff ff 	mov    rcx,QWORD PTR [rbp-0x128]
    503a:	4d 63 c0             	movsxd r8,r8d
    503d:	49 83 c1 28          	add    r9,0x28
    5041:	48 c1 e6 20          	shl    rsi,0x20
    5045:	49 09 f0             	or     r8,rsi
    5048:	48 be 15 7c 4a 7f b9 	movabs rsi,0x9e3779b97f4a7c15
    504f:	79 37 9e 
    5052:	49 0f af f4          	imul   rsi,r12
    5056:	49 09 ce             	or     r14,rcx
    5059:	49 ff c4             	inc    r12
    505c:	c4 e1 f9 7e d1       	vmovq  rcx,xmm2
    5061:	4d 31 c6             	xor    r14,r8
    5064:	4c 31 de             	xor    rsi,r11
    5067:	49 31 f6             	xor    r14,rsi
    506a:	4c 31 f0             	xor    rax,r14
    506d:	49 39 cc             	cmp    r12,rcx
    5070:	0f 85 2a ff ff ff    	jne    4fa0 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xb70>
    5076:	48 89 fb             	mov    rbx,rdi
    5079:	48 8b bd f0 fe ff ff 	mov    rdi,QWORD PTR [rbp-0x110]
    5080:	c5 f9 6e d2          	vmovd  xmm2,edx
    5084:	c4 e1 f9 7e f2       	vmovq  rdx,xmm6
    5089:	48 8d 14 92          	lea    rdx,[rdx+rdx*4]
    508d:	4c 8b ad 18 ff ff ff 	mov    r13,QWORD PTR [rbp-0xe8]
    5094:	48 8b 8d 00 ff ff ff 	mov    rcx,QWORD PTR [rbp-0x100]
    509b:	48 8d 7c d7 28       	lea    rdi,[rdi+rdx*8+0x28]
    50a0:	e9 0c fa ff ff       	jmp    4ab1 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x681>
    50a5:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    50ac:	00 00 00 00 
    50b0:	41 be 01 00 00 00    	mov    r14d,0x1
    50b6:	be 01 00 00 00       	mov    esi,0x1
    50bb:	e9 27 ff ff ff       	jmp    4fe7 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xbb7>
    50c0:	48 83 c0 01          	add    rax,0x1
    50c4:	72 60                	jb     5126 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xcf6>
    50c6:	48 ba ff ff ff ff ff 	movabs rdx,0xfffffffffffffff
    50cd:	ff ff 0f 
    50d0:	48 39 d0             	cmp    rax,rdx
    50d3:	48 0f 47 c2          	cmova  rax,rdx
    50d7:	4c 8d 34 c5 00 00 00 	lea    r14,[rax*8+0x0]
    50de:	00 
    50df:	48 8d 85 40 ff ff ff 	lea    rax,[rbp-0xc0]
    50e6:	4c 89 f7             	mov    rdi,r14
    50e9:	48 89 85 b0 fe ff ff 	mov    QWORD PTR [rbp-0x150],rax
    50f0:	48 8d 85 30 ff ff ff 	lea    rax,[rbp-0xd0]
    50f7:	48 89 85 b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],rax
    50fe:	e8 fd c8 ff ff       	call   1a00 <_init+0x348>
    5103:	48 89 85 18 ff ff ff 	mov    QWORD PTR [rbp-0xe8],rax
    510a:	e9 ac f5 ff ff       	jmp    46bb <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x28b>
    510f:	e8 4c c9 ff ff       	call   1a60 <_init+0x3a8>
    5114:	be 40 00 00 00       	mov    esi,0x40
    5119:	48 89 df             	mov    rdi,rbx
    511c:	e8 bf c8 ff ff       	call   19e0 <_init+0x328>
    5121:	e9 da fb ff ff       	jmp    4d00 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x8d0>
    5126:	49 be f8 ff ff ff ff 	movabs r14,0x7ffffffffffffff8
    512d:	ff ff 7f 
    5130:	eb ad                	jmp    50df <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xcaf>
    5132:	be 01 00 00 00       	mov    esi,0x1
    5137:	48 8d 3d 1c 20 00 00 	lea    rdi,[rip+0x201c]        # 715a <_fini+0x46>
    513e:	48 89 d3             	mov    rbx,rdx
    5141:	e8 8a c9 ff ff       	call   1ad0 <_init+0x418>
    5146:	41 89 c4             	mov    r12d,eax
    5149:	85 c0                	test   eax,eax
    514b:	0f 88 48 f3 ff ff    	js     4499 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x69>
    5151:	be 00 00 40 00       	mov    esi,0x400000
    5156:	89 c7                	mov    edi,eax
    5158:	e8 83 c9 ff ff       	call   1ae0 <_init+0x428>
    515d:	85 c0                	test   eax,eax
    515f:	0f 85 e4 00 00 00    	jne    5249 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xe19>
    5165:	45 31 c9             	xor    r9d,r9d
    5168:	41 b8 ff ff ff ff    	mov    r8d,0xffffffff
    516e:	b9 22 00 00 00       	mov    ecx,0x22
    5173:	31 d2                	xor    edx,edx
    5175:	be 00 00 80 00       	mov    esi,0x800000
    517a:	31 ff                	xor    edi,edi
    517c:	e8 6f c9 ff ff       	call   1af0 <_init+0x438>
    5181:	49 89 c5             	mov    r13,rax
    5184:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
    5188:	0f 84 20 02 00 00    	je     53ae <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xf7e>
    518e:	45 31 c9             	xor    r9d,r9d
    5191:	45 89 e0             	mov    r8d,r12d
    5194:	b9 11 00 00 00       	mov    ecx,0x11
    5199:	ba 03 00 00 00       	mov    edx,0x3
    519e:	be 00 00 40 00       	mov    esi,0x400000
    51a3:	48 89 c7             	mov    rdi,rax
    51a6:	e8 45 c9 ff ff       	call   1af0 <_init+0x438>
    51ab:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
    51af:	0f 84 df 01 00 00    	je     5394 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xf64>
    51b5:	45 31 c9             	xor    r9d,r9d
    51b8:	49 8d bd 00 00 40 00 	lea    rdi,[r13+0x400000]
    51bf:	45 89 e0             	mov    r8d,r12d
    51c2:	b9 11 00 00 00       	mov    ecx,0x11
    51c7:	ba 03 00 00 00       	mov    edx,0x3
    51cc:	be 00 00 40 00       	mov    esi,0x400000
    51d1:	e8 1a c9 ff ff       	call   1af0 <_init+0x438>
    51d6:	48 83 f8 ff          	cmp    rax,0xffffffffffffffff
    51da:	0f 84 b4 01 00 00    	je     5394 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xf64>
    51e0:	44 89 e7             	mov    edi,r12d
    51e3:	e8 18 c9 ff ff       	call   1b00 <_init+0x448>
    51e8:	4d 85 ed             	test   r13,r13
    51eb:	0f 84 a8 f2 ff ff    	je     4499 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x69>
    51f1:	48 8d bd 60 ff ff ff 	lea    rdi,[rbp-0xa0]
    51f8:	ba 00 10 00 00       	mov    edx,0x1000
    51fd:	be 00 10 00 00       	mov    esi,0x1000
    5202:	48 c7 85 60 ff ff ff 	mov    QWORD PTR [rbp-0xa0],0x0
    5209:	00 00 00 00 
    520d:	e8 fe c8 ff ff       	call   1b10 <_init+0x458>
    5212:	85 c0                	test   eax,eax
    5214:	74 6a                	je     5280 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xe50>
    5216:	be 00 00 80 00       	mov    esi,0x800000
    521b:	4c 89 ef             	mov    rdi,r13
    521e:	e8 2d c8 ff ff       	call   1a50 <_init+0x398>
    5223:	e9 71 f2 ff ff       	jmp    4499 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x69>
    5228:	48 8b 95 28 ff ff ff 	mov    rdx,QWORD PTR [rbp-0xd8]
    522f:	bb 01 00 00 00       	mov    ebx,0x1
    5234:	e9 37 f9 ff ff       	jmp    4b70 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x740>
    5239:	48 c7 85 c0 fe ff ff 	mov    QWORD PTR [rbp-0x140],0x0
    5240:	00 00 00 00 
    5244:	e9 9d f8 ff ff       	jmp    4ae6 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x6b6>
    5249:	44 89 e7             	mov    edi,r12d
    524c:	e8 af c8 ff ff       	call   1b00 <_init+0x448>
    5251:	48 c7 85 30 ff ff ff 	mov    QWORD PTR [rbp-0xd0],0x0
    5258:	00 00 00 00 
    525c:	e9 43 f2 ff ff       	jmp    44a4 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x74>
    5261:	48 89 c3             	mov    rbx,rax
    5264:	c4 e1 f9 6e f0       	vmovq  xmm6,rax
    5269:	e9 4f f5 ff ff       	jmp    47bd <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x38d>
    526e:	e8 4d c9 ff ff       	call   1bc0 <_init+0x508>
    5273:	66 66 2e 0f 1f 84 00 	data16 cs nop WORD PTR [rax+rax*1+0x0]
    527a:	00 00 00 00 
    527e:	66 90                	xchg   ax,ax
    5280:	48 8b bd 60 ff ff ff 	mov    rdi,QWORD PTR [rbp-0xa0]
    5287:	31 f6                	xor    esi,esi
    5289:	ba 00 10 00 00       	mov    edx,0x1000
    528e:	e8 9d c8 ff ff       	call   1b30 <_init+0x478>
    5293:	31 f6                	xor    esi,esi
    5295:	ba 00 00 40 00       	mov    edx,0x400000
    529a:	4c 89 ef             	mov    rdi,r13
    529d:	e8 8e c8 ff ff       	call   1b30 <_init+0x478>
    52a2:	bf 40 00 00 00       	mov    edi,0x40
    52a7:	e8 54 c7 ff ff       	call   1a00 <_init+0x348>
    52ac:	48 8b 8d 60 ff ff ff 	mov    rcx,QWORD PTR [rbp-0xa0]
    52b3:	c5 f9 ef c0          	vpxor  xmm0,xmm0,xmm0
    52b7:	31 f6                	xor    esi,esi
    52b9:	62 f1 7f 48 7f 00    	vmovdqu8 ZMMWORD PTR [rax],zmm0
    52bf:	ba 00 10 00 00       	mov    edx,0x1000
    52c4:	49 89 c4             	mov    r12,rax
    52c7:	48 89 cf             	mov    rdi,rcx
    52ca:	c5 f8 77             	vzeroupper
    52cd:	e8 5e c8 ff ff       	call   1b30 <_init+0x478>
    52d2:	41 c6 44 24 08 00    	mov    BYTE PTR [r12+0x8],0x0
    52d8:	4d 89 6c 24 10       	mov    QWORD PTR [r12+0x10],r13
    52dd:	49 89 04 24          	mov    QWORD PTR [r12],rax
    52e1:	49 c7 44 24 18 00 00 	mov    QWORD PTR [r12+0x18],0x400000
    52e8:	40 00 
    52ea:	49 c7 44 24 20 ff ff 	mov    QWORD PTR [r12+0x20],0x3fffff
    52f1:	3f 00 
    52f3:	41 c7 44 24 28 03 00 	mov    DWORD PTR [r12+0x28],0x3
    52fa:	00 00 
    52fc:	c7 40 08 01 00 00 00 	mov    DWORD PTR [rax+0x8],0x1
    5303:	48 c7 40 10 00 00 40 	mov    QWORD PTR [rax+0x10],0x400000
    530a:	00 
    530b:	c7 40 18 10 00 00 00 	mov    DWORD PTR [rax+0x18],0x10
    5312:	48 c7 80 80 00 00 00 	mov    QWORD PTR [rax+0x80],0x0
    5319:	00 00 00 00 
    531d:	49 8b 04 24          	mov    rax,QWORD PTR [r12]
    5321:	48 c7 80 00 01 00 00 	mov    QWORD PTR [rax+0x100],0x0
    5328:	00 00 00 00 
    532c:	49 8b 04 24          	mov    rax,QWORD PTR [r12]
    5330:	c7 80 80 01 00 00 00 	mov    DWORD PTR [rax+0x180],0x0
    5337:	00 00 00 
    533a:	49 8b 14 24          	mov    rdx,QWORD PTR [r12]
    533e:	48 63 c3             	movsxd rax,ebx
    5341:	48 c1 e0 07          	shl    rax,0x7
    5345:	89 9c 02 04 02 00 00 	mov    DWORD PTR [rdx+rax*1+0x204],ebx
    534c:	48 89 d8             	mov    rax,rbx
    534f:	48 ff c3             	inc    rbx
    5352:	48 c1 e0 07          	shl    rax,0x7
    5356:	48 c7 84 02 08 02 00 	mov    QWORD PTR [rdx+rax*1+0x208],0x0
    535d:	00 00 00 00 00 
    5362:	49 8b 14 24          	mov    rdx,QWORD PTR [r12]
    5366:	c7 84 02 00 02 00 00 	mov    DWORD PTR [rdx+rax*1+0x200],0x1
    536d:	01 00 00 00 
    5371:	48 83 fb 03          	cmp    rbx,0x3
    5375:	75 c3                	jne    533a <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xf0a>
    5377:	49 8b 04 24          	mov    rax,QWORD PTR [r12]
    537b:	48 ba 31 47 4e 49 52 	movabs rdx,0x48505452494e4731
    5382:	54 50 48 
    5385:	48 89 10             	mov    QWORD PTR [rax],rdx
    5388:	4c 89 a5 30 ff ff ff 	mov    QWORD PTR [rbp-0xd0],r12
    538f:	e9 10 f1 ff ff       	jmp    44a4 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x74>
    5394:	4c 89 ef             	mov    rdi,r13
    5397:	be 00 00 80 00       	mov    esi,0x800000
    539c:	e8 af c6 ff ff       	call   1a50 <_init+0x398>
    53a1:	44 89 e7             	mov    edi,r12d
    53a4:	e8 57 c7 ff ff       	call   1b00 <_init+0x448>
    53a9:	e9 eb f0 ff ff       	jmp    4499 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x69>
    53ae:	44 89 e7             	mov    edi,r12d
    53b1:	e8 4a c7 ff ff       	call   1b00 <_init+0x448>
    53b6:	e9 de f0 ff ff       	jmp    4499 <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0x69>
    53bb:	e8 60 c7 ff ff       	call   1b20 <_init+0x468>
    53c0:	48 b8 ff ff ff ff ff 	movabs rax,0xfffffffffffffff
    53c7:	ff ff 0f 
    53ca:	49 39 c6             	cmp    r14,rax
    53cd:	49 0f 46 c6          	cmovbe rax,r14
    53d1:	4c 8d 34 c5 00 00 00 	lea    r14,[rax*8+0x0]
    53d8:	00 
    53d9:	e9 01 fd ff ff       	jmp    50df <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xcaf>
    53de:	48 8b 45 c8          	mov    rax,QWORD PTR [rbp-0x38]
    53e2:	64 48 2b 04 25 28 00 	sub    rax,QWORD PTR fs:0x28
    53e9:	00 00 
    53eb:	0f 85 7d fe ff ff    	jne    526e <hotpath::episode18::RunMagicMirrorPayload(long, int, int)+0xe3e>
    53f1:	48 8d 85 40 ff ff ff 	lea    rax,[rbp-0xc0]
    53f8:	48 8d 3d 41 1d 00 00 	lea    rdi,[rip+0x1d41]        # 7140 <_fini+0x2c>
    53ff:	48 89 85 b0 fe ff ff 	mov    QWORD PTR [rbp-0x150],rax
    5406:	48 8d 85 30 ff ff ff 	lea    rax,[rbp-0xd0]
    540d:	48 89 85 b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],rax
    5414:	e8 07 c6 ff ff       	call   1a20 <_init+0x368>
    5419:	f3 0f 1e fa          	endbr64
    541d:	48 89 c3             	mov    rbx,rax
    5420:	48 8d 85 30 ff ff ff 	lea    rax,[rbp-0xd0]
    5427:	48 89 85 b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],rax
    542e:	c5 f8 77             	vzeroupper
    5431:	e9 09 c9 ff ff       	jmp    1d3f <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x44>
    5436:	f3 0f 1e fa          	endbr64
    543a:	48 89 c7             	mov    rdi,rax
    543d:	c5 f8 77             	vzeroupper
    5440:	e9 2f c9 ff ff       	jmp    1d74 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x79>
    5445:	f3 0f 1e fa          	endbr64
    5449:	48 89 c3             	mov    rbx,rax
    544c:	48 8d 85 30 ff ff ff 	lea    rax,[rbp-0xd0]
    5453:	48 89 85 b8 fe ff ff 	mov    QWORD PTR [rbp-0x148],rax
    545a:	c5 f8 77             	vzeroupper
    545d:	e9 ca c8 ff ff       	jmp    1d2c <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x31>
    5462:	f3 0f 1e fa          	endbr64
    5466:	48 89 c3             	mov    rbx,rax
    5469:	e9 f4 c8 ff ff       	jmp    1d62 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x67>
    546e:	f3 0f 1e fa          	endbr64
    5472:	48 89 c3             	mov    rbx,rax
    5475:	c5 f8 77             	vzeroupper
    5478:	e9 97 c8 ff ff       	jmp    1d14 <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]+0x19>
    547d:	f3 0f 1e fa          	endbr64
    5481:	48 89 c3             	mov    rbx,rax
    5484:	e9 72 c8 ff ff       	jmp    1cfb <hotpath::episode18::RunMagicMirrorPayload(long, int, int) [clone .cold]>
    5489:	66 66 66 2e 0f 1f 84 	data16 data16 cs nop WORD PTR [rax+rax*1+0x0]
    5490:	00 00 00 00 00 
	...

