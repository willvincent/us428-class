        ljmp L14F0                               ; 0000  02 14 f0
        ljmp L0EBF                               ; 0023  02 0e bf
        ljmp L0F3D                               ; 0033  02 0f 3d
        ljmp L157C                               ; 003B  02 15 7c
        ljmp L1700                               ; 0043  02 17 00

;---- function L0080  (called from 1441)
L0080:  mov R0,#0x5D                             ; 0080  78 5d
        mov R4,#0x00                             ; 0082  7c 00
        mov R5,#0x00                             ; 0084  7d 00
        mov R3,#0xFF                             ; 0086  7b ff
        mov R2,#0x19                             ; 0088  7a 19
        mov R1,#0xEF                             ; 008A  79 ef
        mov R6,#0x00                             ; 008C  7e 00
        mov R7,#0x09                             ; 008E  7f 09
        lcall L0E41                              ; 0090  12 0e 41
        mov dptr,#OUT2CS                         ; 0093  90 7f c8
        movx a,@dptr                             ; 0096  e0
        jb ACC.1,L00E1                           ; 0097  20 e1 47
        inc dptr                                 ; 009A  a3
        movx a,@dptr                             ; 009B  e0
        mov 0x67,a                               ; 009C  f5 67
        clr a                                    ; 009E  e4
        mov 0x66,a                               ; 009F  f5 66
L00A1:  mov a,0x66                               ; 00A1  e5 66
        clr c                                    ; 00A3  c3
        subb a,0x67                              ; 00A4  95 67
        jnc L00DC                                ; 00A6  50 34
        inc 0x39                                 ; 00A8  05 39
        mov a,0x39                               ; 00AA  e5 39
        mov R6,0x38                              ; 00AC  ae 38
        jnz L00B2                                ; 00AE  70 02
        inc 0x38                                 ; 00B0  05 38
L00B2:  dec a                                    ; 00B2  14
        clr c                                    ; 00B3  c3
        subb a,#0x48                             ; 00B4  94 48
        mov a,R6                                 ; 00B6  ee
        subb a,#0x00                             ; 00B7  94 00
        jc L00CB                                 ; 00B9  40 10
        mov a,#0xC0                              ; 00BB  74 c0
        add a,0x66                               ; 00BD  25 66
        mov DPL,a                                ; 00BF  f5 82
        clr a                                    ; 00C1  e4
        addc a,#0x7D                             ; 00C2  34 7d
        mov DPH,a                                ; 00C4  f5 83
        movx a,@dptr                             ; 00C6  e0
        mov R7,a                                 ; 00C7  ff
        lcall L1835                              ; 00C8  12 18 35
L00CB:  mov a,0x39                               ; 00CB  e5 39
        cjne a,#0xC3,L00D8                       ; 00CD  b4 c3 08
        mov a,0x38                               ; 00D0  e5 38
        cjne a,#0x57,L00D8                       ; 00D2  b4 57 03
        mov 0x3A,#0x01                           ; 00D5  75 3a 01
L00D8:  inc 0x66                                 ; 00D8  05 66
        sjmp L00A1                               ; 00DA  80 c5
L00DC:  clr a                                    ; 00DC  e4
        mov dptr,#OUT2BC                         ; 00DD  90 7f c9
        movx @dptr,a                             ; 00E0  f0
L00E1:  lcall L11EF                              ; 00E1  12 11 ef
        lcall L0F56                              ; 00E4  12 0f 56
        lcall L0F56                              ; 00E7  12 0f 56
        mov dptr,#OUT4CS                         ; 00EA  90 7f cc
        movx a,@dptr                             ; 00ED  e0
        jnb ACC.1,L00F4                          ; 00EE  30 e1 03
        ljmp L0273                               ; 00F1  02 02 73
L00F4:  inc dptr                                 ; 00F4  a3
        movx a,@dptr                             ; 00F5  e0
        mov 0x67,a                               ; 00F6  f5 67
        clr a                                    ; 00F8  e4
        mov R5,a                                 ; 00F9  fd
L00FA:  mov a,R5                                 ; 00FA  ed
        clr c                                    ; 00FB  c3
        subb a,0x67                              ; 00FC  95 67
        jc L0103                                 ; 00FE  40 03
        ljmp L026E                               ; 0100  02 02 6e
L0103:  mov a,#0xC0                              ; 0103  74 c0
        add a,R5                                 ; 0105  2d
        mov DPL,a                                ; 0106  f5 82
        clr a                                    ; 0108  e4
        addc a,#0x7C                             ; 0109  34 7c
        mov DPH,a                                ; 010B  f5 83
        movx a,@dptr                             ; 010D  e0
        mov 0x68,a                               ; 010E  f5 68
        clr c                                    ; 0110  c3
        subb a,#0x05                             ; 0111  94 05
        jc L0118                                 ; 0113  40 03
        ljmp L020E                               ; 0115  02 02 0e
L0118:  mov a,0x68                               ; 0118  e5 68
        add a,ACC                                ; 011A  25 e0
        mov 0x68,a                               ; 011C  f5 68
        clr a                                    ; 011E  e4
        mov 0x66,a                               ; 011F  f5 66
L0121:  mov a,0x66                               ; 0121  e5 66
        clr c                                    ; 0123  c3
        subb a,#0x02                             ; 0124  94 02
        jc L012B                                 ; 0126  40 03
        ljmp L020A                               ; 0128  02 02 0a
L012B:  mov a,0x68                               ; 012B  e5 68
        add a,ACC                                ; 012D  25 e0
        add a,#0x22                              ; 012F  24 22
        mov DPL,a                                ; 0131  f5 82
        clr a                                    ; 0133  e4
        addc a,#0x1A                             ; 0134  34 1a
        mov DPH,a                                ; 0136  f5 83
        movx a,@dptr                             ; 0138  e0
        mov R6,a                                 ; 0139  fe
        inc dptr                                 ; 013A  a3
        movx a,@dptr                             ; 013B  e0
        mov 0x57,R6                              ; 013C  8e 57
        mov 0x58,a                               ; 013E  f5 58
        inc R5                                   ; 0140  0d
        mov a,#0xC0                              ; 0141  74 c0
        add a,R5                                 ; 0143  2d
        mov DPL,a                                ; 0144  f5 82
        clr a                                    ; 0146  e4
        addc a,#0x7C                             ; 0147  34 7c
        mov DPH,a                                ; 0149  f5 83
        movx a,@dptr                             ; 014B  e0
        mov R6,a                                 ; 014C  fe
        inc R5                                   ; 014D  0d
        mov a,#0xC0                              ; 014E  74 c0
        add a,R5                                 ; 0150  2d
        mov DPL,a                                ; 0151  f5 82
        clr a                                    ; 0153  e4
        addc a,#0x7C                             ; 0154  34 7c
        mov DPH,a                                ; 0156  f5 83
        movx a,@dptr                             ; 0158  e0
        mov R3,a                                 ; 0159  fb
        mov a,R6                                 ; 015A  ee
        mov 0x59,a                               ; 015B  f5 59
        mov a,R3                                 ; 015D  eb
        mov 0x5A,a                               ; 015E  f5 5a
        xrl a,0x58                               ; 0160  65 58
        jnz L0168                                ; 0162  70 04
        mov a,0x57                               ; 0164  e5 57
        xrl a,0x59                               ; 0166  65 59
L0168:  jnz L016D                                ; 0168  70 03
        ljmp L0203                               ; 016A  02 02 03
L016D:  mov a,0x68                               ; 016D  e5 68
        add a,ACC                                ; 016F  25 e0
        add a,#0x36                              ; 0171  24 36
        mov DPL,a                                ; 0173  f5 82
        clr a                                    ; 0175  e4
        addc a,#0x1A                             ; 0176  34 1a
        mov DPH,a                                ; 0178  f5 83
        mov a,0x59                               ; 017A  e5 59
        movx @dptr,a                             ; 017C  f0
        inc dptr                                 ; 017D  a3
        mov a,0x5A                               ; 017E  e5 5a
        movx @dptr,a                             ; 0180  f0
        clr c                                    ; 0181  c3
        mov a,0x5A                               ; 0182  e5 5a
        subb a,0x58                              ; 0184  95 58
        mov R7,a                                 ; 0186  ff
        mov a,0x59                               ; 0187  e5 59
        subb a,0x57                              ; 0189  95 57
        mov R6,a                                 ; 018B  fe
        mov a,R7                                 ; 018C  ef
        mov R0,#0x03                             ; 018D  78 03
L018F:  xch a,R6                                 ; 018F  ce
        mov c,ACC.7                              ; 0190  a2 e7
        rrc a                                    ; 0192  13
        xch a,R6                                 ; 0193  ce
        rrc a                                    ; 0194  13
        djnz R0,L018F                            ; 0195  d8 f8
        mov 0x5C,a                               ; 0197  f5 5c
        mov 0x5B,R6                              ; 0199  8e 5b
        orl a,0x5B                               ; 019B  45 5b
        jnz L01A4                                ; 019D  70 05
        mov 0x5B,a                               ; 019F  f5 5b
        mov 0x5C,#0x01                           ; 01A1  75 5c 01
L01A4:  mov a,0x68                               ; 01A4  e5 68
        add a,ACC                                ; 01A6  25 e0
        add a,#0xAE                              ; 01A8  24 ae
        mov DPL,a                                ; 01AA  f5 82
        clr a                                    ; 01AC  e4
        addc a,#0x1A                             ; 01AD  34 1a
        mov DPH,a                                ; 01AF  f5 83
        mov a,0x5B                               ; 01B1  e5 5b
        movx @dptr,a                             ; 01B3  f0
        inc dptr                                 ; 01B4  a3
        mov a,0x5C                               ; 01B5  e5 5c
        movx @dptr,a                             ; 01B7  f0
        mov a,0x58                               ; 01B8  e5 58
        add a,0x5C                               ; 01BA  25 5c
        mov R7,a                                 ; 01BC  ff
        mov a,0x57                               ; 01BD  e5 57
        addc a,0x5B                              ; 01BF  35 5b
        mov R6,a                                 ; 01C1  fe
        mov a,0x68                               ; 01C2  e5 68
        add a,ACC                                ; 01C4  25 e0
        add a,#0x0E                              ; 01C6  24 0e
        mov DPL,a                                ; 01C8  f5 82
        clr a                                    ; 01CA  e4
        addc a,#0x1A                             ; 01CB  34 1a
        mov DPH,a                                ; 01CD  f5 83
        mov a,R6                                 ; 01CF  ee
        movx @dptr,a                             ; 01D0  f0
        inc dptr                                 ; 01D1  a3
        mov a,R7                                 ; 01D2  ef
        movx @dptr,a                             ; 01D3  f0
        mov a,0x5C                               ; 01D4  e5 5c
        mov R6,0x5B                              ; 01D6  ae 5b
        mov R0,#0x02                             ; 01D8  78 02
L01DA:  xch a,R6                                 ; 01DA  ce
        mov c,ACC.7                              ; 01DB  a2 e7
        rrc a                                    ; 01DD  13
        xch a,R6                                 ; 01DE  ce
        rrc a                                    ; 01DF  13
        djnz R0,L01DA                            ; 01E0  d8 f8
        mov 0x5C,a                               ; 01E2  f5 5c
        mov 0x5B,R6                              ; 01E4  8e 5b
        orl a,0x5B                               ; 01E6  45 5b
        jnz L01EF                                ; 01E8  70 05
        mov 0x5B,a                               ; 01EA  f5 5b
        mov 0x5C,#0x01                           ; 01EC  75 5c 01
L01EF:  mov a,0x68                               ; 01EF  e5 68
        add a,ACC                                ; 01F1  25 e0
        add a,#0x9A                              ; 01F3  24 9a
        mov DPL,a                                ; 01F5  f5 82
        clr a                                    ; 01F7  e4
        addc a,#0x1A                             ; 01F8  34 1a
        mov DPH,a                                ; 01FA  f5 83
        mov a,0x5B                               ; 01FC  e5 5b
        movx @dptr,a                             ; 01FE  f0
        inc dptr                                 ; 01FF  a3
        mov a,0x5C                               ; 0200  e5 5c
        movx @dptr,a                             ; 0202  f0
L0203:  inc 0x66                                 ; 0203  05 66
        inc 0x68                                 ; 0205  05 68
        ljmp L0121                               ; 0207  02 01 21
L020A:  inc R5                                   ; 020A  0d
        ljmp L00FA                               ; 020B  02 00 fa
L020E:  mov a,#0xC1                              ; 020E  74 c1
        add a,R5                                 ; 0210  2d
        mov DPL,a                                ; 0211  f5 82
        clr a                                    ; 0213  e4
        addc a,#0x7C                             ; 0214  34 7c
        mov DPH,a                                ; 0216  f5 83
        movx a,@dptr                             ; 0218  e0
        mov R7,a                                 ; 0219  ff
        mov a,0x68                               ; 021A  e5 68
        cjne a,#0x14,L022B                       ; 021C  b4 14 0c
        mov 0x47,R7                              ; 021F  8f 47
        mov a,0x47                               ; 0221  e5 47
        orl a,0x35                               ; 0223  45 35
        mov dptr,#FPGA_2014                      ; 0225  90 20 14
        movx @dptr,a                             ; 0228  f0
        sjmp L0269                               ; 0229  80 3e
L022B:  mov a,0x68                               ; 022B  e5 68
        cjne a,#0x15,L0237                       ; 022D  b4 15 07
        mov dptr,#FPGA_2015                      ; 0230  90 20 15
        mov a,R7                                 ; 0233  ef
        movx @dptr,a                             ; 0234  f0
        sjmp L0269                               ; 0235  80 32
L0237:  mov a,0x68                               ; 0237  e5 68
        cjne a,#0x18,L0243                       ; 0239  b4 18 07
        mov dptr,#FPGA_2018                      ; 023C  90 20 18
        mov a,R7                                 ; 023F  ef
        movx @dptr,a                             ; 0240  f0
        sjmp L0269                               ; 0241  80 26
L0243:  mov a,0x68                               ; 0243  e5 68
        clr c                                    ; 0245  c3
        subb a,#0x20                             ; 0246  94 20
        jnc L0269                                ; 0248  50 1f
        mov a,0x68                               ; 024A  e5 68
        cjne a,#0x1D,L025C                       ; 024C  b4 1d 0d
        mov a,R7                                 ; 024F  ef
        anl a,#0xF7                              ; 0250  54 f7
        mov 0x43,a                               ; 0252  f5 43
        orl a,0x3E                               ; 0254  45 3e
        mov dptr,#FPGA_201D                      ; 0256  90 20 1d
        movx @dptr,a                             ; 0259  f0
        sjmp L0269                               ; 025A  80 0d
L025C:  mov a,#0x00                              ; 025C  74 00
        add a,0x68                               ; 025E  25 68
        mov DPL,a                                ; 0260  f5 82
        clr a                                    ; 0262  e4
        addc a,#0x20                             ; 0263  34 20
        mov DPH,a                                ; 0265  f5 83
        mov a,R7                                 ; 0267  ef
        movx @dptr,a                             ; 0268  f0
L0269:  inc R5                                   ; 0269  0d
        inc R5                                   ; 026A  0d
        ljmp L00FA                               ; 026B  02 00 fa
L026E:  clr a                                    ; 026E  e4
        mov dptr,#OUT4BC                         ; 026F  90 7f cd
        movx @dptr,a                             ; 0272  f0
L0273:  mov a,0x3A                               ; 0273  e5 3a
        jnz L027A                                ; 0275  70 03
        ljmp L04CB                               ; 0277  02 04 cb
L027A:  mov dptr,#OUTA                           ; 027A  90 7f 96
        mov a,#0xFE                              ; 027D  74 fe
        movx @dptr,a                             ; 027F  f0
        mov dptr,#PINSB                          ; 0280  90 7f 9a
        movx a,@dptr                             ; 0283  e0
        mov R7,a                                 ; 0284  ff
        rrc a                                    ; 0285  13
        rrc a                                    ; 0286  13
        rrc a                                    ; 0287  13
        anl a,#0x1F                              ; 0288  54 1f
        anl a,#0x02                              ; 028A  54 02
        mov R6,a                                 ; 028C  fe
        mov a,R7                                 ; 028D  ef
        rlc a                                    ; 028E  33
        rlc a                                    ; 028F  33
        rlc a                                    ; 0290  33
        anl a,#0xF8                              ; 0291  54 f8
        anl a,#0x10                              ; 0293  54 10
        orl a,R6                                 ; 0295  4e
        mov R6,a                                 ; 0296  fe
        mov a,R7                                 ; 0297  ef
        anl a,#0xE1                              ; 0298  54 e1
        orl a,R6                                 ; 029A  4e
        mov R7,a                                 ; 029B  ff
        mov dptr,#PINSC                          ; 029C  90 7f 9b
        movx a,@dptr                             ; 029F  e0
        anl a,#0x0C                              ; 02A0  54 0c
        orl a,R7                                 ; 02A2  4f
        cpl a                                    ; 02A3  f4
        mov R7,a                                 ; 02A4  ff
        anl a,#0x55                              ; 02A5  54 55
        mov R6,a                                 ; 02A7  fe
        mov a,0x36                               ; 02A8  e5 36
        anl a,#0x55                              ; 02AA  54 55
        xrl a,R6                                 ; 02AC  6e
        jnz L02B2                                ; 02AD  70 03
        ljmp L032D                               ; 02AF  02 03 2d
L02B2:  clr a                                    ; 02B2  e4
        mov 0x66,a                               ; 02B3  f5 66
L02B5:  mov R6,0x66                              ; 02B5  ae 66
        mov a,R7                                 ; 02B7  ef
        mov R0,0x06                              ; 02B8  a8 06
        inc R0                                   ; 02BA  08
        sjmp L02BF                               ; 02BB  80 02
L02BD:  clr c                                    ; 02BD  c3
        rrc a                                    ; 02BE  13
L02BF:  djnz R0,L02BD                            ; 02BF  d8 fc
        mov R6,a                                 ; 02C1  fe
        jnb ACC.1,L0320                          ; 02C2  30 e1 5b
        mov a,0x36                               ; 02C5  e5 36
        cpl a                                    ; 02C7  f4
        mov R5,a                                 ; 02C8  fd
        mov R4,0x66                              ; 02C9  ac 66
        mov R0,0x04                              ; 02CB  a8 04
        inc R0                                   ; 02CD  08
        sjmp L02D2                               ; 02CE  80 02
L02D0:  clr c                                    ; 02D0  c3
        rrc a                                    ; 02D1  13
L02D2:  djnz R0,L02D0                            ; 02D2  d8 fc
        anl a,#0x01                              ; 02D4  54 01
        mov R5,a                                 ; 02D6  fd
        mov a,R6                                 ; 02D7  ee
        anl a,#0x01                              ; 02D8  54 01
        anl a,R5                                 ; 02DA  5d
        jz L02ED                                 ; 02DB  60 10
        mov a,0x66                               ; 02DD  e5 66
        clr c                                    ; 02DF  c3
        rrc a                                    ; 02E0  13
        add a,#0x00                              ; 02E1  24 00
        mov DPL,a                                ; 02E3  f5 82
        clr a                                    ; 02E5  e4
        addc a,#0x1A                             ; 02E6  34 1a
        mov DPH,a                                ; 02E8  f5 83
        movx a,@dptr                             ; 02EA  e0
        inc a                                    ; 02EB  04
        movx @dptr,a                             ; 02EC  f0
L02ED:  mov a,R7                                 ; 02ED  ef
        cpl a                                    ; 02EE  f4
        mov R6,a                                 ; 02EF  fe
        mov R5,0x66                              ; 02F0  ad 66
        mov R0,0x05                              ; 02F2  a8 05
        inc R0                                   ; 02F4  08
        sjmp L02F9                               ; 02F5  80 02
L02F7:  clr c                                    ; 02F7  c3
        rrc a                                    ; 02F8  13
L02F9:  djnz R0,L02F7                            ; 02F9  d8 fc
        anl a,#0x01                              ; 02FB  54 01
        mov R6,a                                 ; 02FD  fe
        mov R5,0x66                              ; 02FE  ad 66
        mov a,0x36                               ; 0300  e5 36
        mov R0,0x05                              ; 0302  a8 05
        inc R0                                   ; 0304  08
        sjmp L0309                               ; 0305  80 02
L0307:  clr c                                    ; 0307  c3
        rrc a                                    ; 0308  13
L0309:  djnz R0,L0307                            ; 0309  d8 fc
        anl a,#0x01                              ; 030B  54 01
        anl a,R6                                 ; 030D  5e
        jz L0320                                 ; 030E  60 10
        mov a,0x66                               ; 0310  e5 66
        clr c                                    ; 0312  c3
        rrc a                                    ; 0313  13
        add a,#0x00                              ; 0314  24 00
        mov DPL,a                                ; 0316  f5 82
        clr a                                    ; 0318  e4
        addc a,#0x1A                             ; 0319  34 1a
        mov DPH,a                                ; 031B  f5 83
        movx a,@dptr                             ; 031D  e0
        dec a                                    ; 031E  14
        movx @dptr,a                             ; 031F  f0
L0320:  inc 0x66                                 ; 0320  05 66
        inc 0x66                                 ; 0322  05 66
        mov a,0x66                               ; 0324  e5 66
        clr c                                    ; 0326  c3
        subb a,#0x08                             ; 0327  94 08
        jc L02B5                                 ; 0329  40 8a
        mov 0x36,R7                              ; 032B  8f 36
L032D:  mov dptr,#OUTA                           ; 032D  90 7f 96
        mov a,#0xF7                              ; 0330  74 f7
        movx @dptr,a                             ; 0332  f0
        mov dptr,#PINSB                          ; 0333  90 7f 9a
        movx a,@dptr                             ; 0336  e0
        mov R7,a                                 ; 0337  ff
        anl a,#0x40                              ; 0338  54 40
        mov R6,a                                 ; 033A  fe
        mov a,0x37                               ; 033B  e5 37
        anl a,#0x40                              ; 033D  54 40
        mov R5,a                                 ; 033F  fd
        xrl a,R6                                 ; 0340  6e
        jz L0364                                 ; 0341  60 21
        mov a,R7                                 ; 0343  ef
        jnb ACC.7,L0362                          ; 0344  30 e7 1b
        mov a,0x37                               ; 0347  e5 37
        cpl a                                    ; 0349  f4
        anl a,#0x40                              ; 034A  54 40
        anl a,R6                                 ; 034C  5e
        jz L0355                                 ; 034D  60 06
        mov dptr,#L1A04/0x1A04                   ; 034F  90 1a 04
        movx a,@dptr                             ; 0352  e0
        inc a                                    ; 0353  04
        movx @dptr,a                             ; 0354  f0
L0355:  mov a,R7                                 ; 0355  ef
        cpl a                                    ; 0356  f4
        anl a,#0x40                              ; 0357  54 40
        anl a,R5                                 ; 0359  5d
        jz L0362                                 ; 035A  60 06
        mov dptr,#L1A04/0x1A04                   ; 035C  90 1a 04
        movx a,@dptr                             ; 035F  e0
        dec a                                    ; 0360  14
        movx @dptr,a                             ; 0361  f0
L0362:  mov 0x37,R7                              ; 0362  8f 37
L0364:  mov a,0x40                               ; 0364  e5 40
        orl a,0x3F                               ; 0366  45 3f
        jz L0381                                 ; 0368  60 17
        mov a,0x40                               ; 036A  e5 40
        dec 0x40                                 ; 036C  15 40
        jnz L0372                                ; 036E  70 02
        dec 0x3F                                 ; 0370  15 3f
L0372:  dec a                                    ; 0372  14
        orl a,0x3F                               ; 0373  45 3f
        jnz L0381                                ; 0375  70 0a
        mov 0x3E,a                               ; 0377  f5 3e
        mov a,0x43                               ; 0379  e5 43
        orl a,0x3E                               ; 037B  45 3e
        mov dptr,#FPGA_201D                      ; 037D  90 20 1d
        movx @dptr,a                             ; 0380  f0
L0381:  mov dptr,#IN4CS                          ; 0381  90 7f bc
        movx a,@dptr                             ; 0384  e0
        jnb ACC.1,L038B                          ; 0385  30 e1 03
        ljmp L04CB                               ; 0388  02 04 cb
L038B:  mov 0x3E,#0x08                           ; 038B  75 3e 08
        mov 0x3F,#0x02                           ; 038E  75 3f 02
        mov 0x40,#0x00                           ; 0391  75 40 00
        mov a,0x43                               ; 0394  e5 43
        orl a,0x3E                               ; 0396  45 3e
        mov dptr,#FPGA_201D                      ; 0398  90 20 1d
        movx @dptr,a                             ; 039B  f0
        mov dptr,#FPGA_2015                      ; 039C  90 20 15
        mov a,#0x40                              ; 039F  74 40
        movx @dptr,a                             ; 03A1  f0
        clr a                                    ; 03A2  e4
        mov 0x66,a                               ; 03A3  f5 66
L03A5:  mov a,#0x5D                              ; 03A5  74 5d
        add a,0x66                               ; 03A7  25 66
        mov R0,a                                 ; 03A9  f8
        mov a,@R0                                ; 03AA  e6
        add a,#0x00                              ; 03AB  24 00
        mov DPL,a                                ; 03AD  f5 82
        clr a                                    ; 03AF  e4
        addc a,#0x21                             ; 03B0  34 21
        mov DPH,a                                ; 03B2  f5 83
        movx a,@dptr                             ; 03B4  e0
        mov R6,a                                 ; 03B5  fe
        mov a,#0x05                              ; 03B6  74 05
        add a,0x66                               ; 03B8  25 66
        mov DPL,a                                ; 03BA  f5 82
        clr a                                    ; 03BC  e4
        addc a,#0x1A                             ; 03BD  34 1a
        mov DPH,a                                ; 03BF  f5 83
        movx a,@dptr                             ; 03C1  e0
        mov R5,a                                 ; 03C2  fd
        clr c                                    ; 03C3  c3
        mov a,R6                                 ; 03C4  ee
        subb a,R5                                ; 03C5  9d
        mov R5,a                                 ; 03C6  fd
        setb c                                   ; 03C7  d3
        subb a,#0x01                             ; 03C8  94 01
        jc L03D4                                 ; 03CA  40 08
        mov a,R5                                 ; 03CC  ed
        clr c                                    ; 03CD  c3
        subb a,#0xFF                             ; 03CE  94 ff
        jnc L03D4                                ; 03D0  50 02
        mov a,R6                                 ; 03D2  ee
        movx @dptr,a                             ; 03D3  f0
L03D4:  mov a,#0x05                              ; 03D4  74 05
        add a,0x66                               ; 03D6  25 66
        mov DPL,a                                ; 03D8  f5 82
        clr a                                    ; 03DA  e4
        addc a,#0x1A                             ; 03DB  34 1a
        mov DPH,a                                ; 03DD  f5 83
        movx a,@dptr                             ; 03DF  e0
        mov R6,a                                 ; 03E0  fe
        mov a,#0x00                              ; 03E1  74 00
        add a,0x66                               ; 03E3  25 66
        mov DPL,a                                ; 03E5  f5 82
        clr a                                    ; 03E7  e4
        addc a,#0x7D                             ; 03E8  34 7d
        mov DPH,a                                ; 03EA  f5 83
        mov a,R6                                 ; 03EC  ee
        movx @dptr,a                             ; 03ED  f0
        inc 0x66                                 ; 03EE  05 66
        mov a,0x66                               ; 03F0  e5 66
        cjne a,#0x09,L03A5                       ; 03F2  b4 09 b0
        mov dptr,#FPGA_2015                      ; 03F5  90 20 15
        mov a,#0x80                              ; 03F8  74 80
        movx @dptr,a                             ; 03FA  f0
        mov R6,#0xFD                             ; 03FB  7e fd
        clr a                                    ; 03FD  e4
        mov 0x66,a                               ; 03FE  f5 66
L0400:  mov a,R6                                 ; 0400  ee
        orl a,#0x40                              ; 0401  44 40
        mov dptr,#OUTC                           ; 0403  90 7f 98
        movx @dptr,a                             ; 0406  f0
        mov dptr,#OUTA                           ; 0407  90 7f 96
        movx @dptr,a                             ; 040A  f0
        mov dptr,#PINSB                          ; 040B  90 7f 9a
        movx a,@dptr                             ; 040E  e0
        mov R7,a                                 ; 040F  ff
        rrc a                                    ; 0410  13
        rrc a                                    ; 0411  13
        rrc a                                    ; 0412  13
        anl a,#0x1F                              ; 0413  54 1f
        anl a,#0x02                              ; 0415  54 02
        mov R5,a                                 ; 0417  fd
        mov a,R7                                 ; 0418  ef
        rlc a                                    ; 0419  33
        rlc a                                    ; 041A  33
        rlc a                                    ; 041B  33
        anl a,#0xF8                              ; 041C  54 f8
        anl a,#0x10                              ; 041E  54 10
        orl a,R5                                 ; 0420  4d
        mov R5,a                                 ; 0421  fd
        mov a,R7                                 ; 0422  ef
        anl a,#0xE1                              ; 0423  54 e1
        orl a,R5                                 ; 0425  4d
        mov R7,a                                 ; 0426  ff
        mov dptr,#PINSC                          ; 0427  90 7f 9b
        movx a,@dptr                             ; 042A  e0
        anl a,#0x0C                              ; 042B  54 0c
        orl a,R7                                 ; 042D  4f
        cpl a                                    ; 042E  f4
        mov R7,a                                 ; 042F  ff
        mov a,#0x09                              ; 0430  74 09
        add a,0x66                               ; 0432  25 66
        mov DPL,a                                ; 0434  f5 82
        clr a                                    ; 0436  e4
        addc a,#0x7D                             ; 0437  34 7d
        mov DPH,a                                ; 0439  f5 83
        mov a,R7                                 ; 043B  ef
        movx @dptr,a                             ; 043C  f0
        mov a,R6                                 ; 043D  ee
        add a,ACC                                ; 043E  25 e0
        orl a,#0x01                              ; 0440  44 01
        mov R6,a                                 ; 0442  fe
        inc 0x66                                 ; 0443  05 66
        mov a,0x66                               ; 0445  e5 66
        cjne a,#0x07,L0400                       ; 0447  b4 07 b6
        mov dptr,#FPGA_2110                      ; 044A  90 21 10
        movx a,@dptr                             ; 044D  e0
        anl a,#0x07                              ; 044E  54 07
        jz L0458                                 ; 0450  60 06
        mov dptr,#FPGA_2015                      ; 0452  90 20 15
        mov a,#0x0C                              ; 0455  74 0c
        movx @dptr,a                             ; 0457  f0
L0458:  mov dptr,#IN4BUF+11                      ; 0458  90 7d 0b
        movx a,@dptr                             ; 045B  e0
        anl a,#0x3F                              ; 045C  54 3f
        movx @dptr,a                             ; 045E  f0
        mov dptr,#FPGA_2110                      ; 045F  90 21 10
        movx a,@dptr                             ; 0462  e0
        anl a,#0xC7                              ; 0463  54 c7
        mov dptr,#IN4BUF+14                      ; 0465  90 7d 0e
        movx @dptr,a                             ; 0468  f0
        mov dptr,#FPGA_2015                      ; 0469  90 20 15
        mov a,#0x20                              ; 046C  74 20
        movx @dptr,a                             ; 046E  f0
        mov dptr,#L1A00/0x1A00                   ; 046F  90 1a 00
        movx a,@dptr                             ; 0472  e0
        mov dptr,#IN4BUF+16                      ; 0473  90 7d 10
        movx @dptr,a                             ; 0476  f0
        mov dptr,#L1A01/0x1A01                   ; 0477  90 1a 01
        movx a,@dptr                             ; 047A  e0
        mov dptr,#IN4BUF+17                      ; 047B  90 7d 11
        movx @dptr,a                             ; 047E  f0
        mov dptr,#L1A02/0x1A02                   ; 047F  90 1a 02
        movx a,@dptr                             ; 0482  e0
        mov dptr,#IN4BUF+18                      ; 0483  90 7d 12
        movx @dptr,a                             ; 0486  f0
        mov dptr,#L1A03/0x1A03                   ; 0487  90 1a 03
        movx a,@dptr                             ; 048A  e0
        mov dptr,#IN4BUF+19                      ; 048B  90 7d 13
        movx @dptr,a                             ; 048E  f0
        mov dptr,#L1A04/0x1A04                   ; 048F  90 1a 04
        movx a,@dptr                             ; 0492  e0
        mov dptr,#IN4BUF+20                      ; 0493  90 7d 14
        movx @dptr,a                             ; 0496  f0
        mov dptr,#IN4BC                          ; 0497  90 7f bd
        mov a,#0x15                              ; 049A  74 15
        movx @dptr,a                             ; 049C  f0
        mov a,0x4C                               ; 049D  e5 4c
        jz L04A7                                 ; 049F  60 06
        djnz 0x4C,L04A7                          ; 04A1  d5 4c 03
        anl 0x42,#0xFE                           ; 04A4  53 42 fe
L04A7:  mov a,0x4D                               ; 04A7  e5 4d
        jz L04B1                                 ; 04A9  60 06
        djnz 0x4D,L04B1                          ; 04AB  d5 4d 03
        anl 0x42,#0xFD                           ; 04AE  53 42 fd
L04B1:  mov a,0x4E                               ; 04B1  e5 4e
        jz L04BB                                 ; 04B3  60 06
        djnz 0x4E,L04BB                          ; 04B5  d5 4e 03
        anl 0x42,#0xFB                           ; 04B8  53 42 fb
L04BB:  mov a,0x4F                               ; 04BB  e5 4f
        jz L04C5                                 ; 04BD  60 06
        djnz 0x4F,L04C5                          ; 04BF  d5 4f 03
        anl 0x42,#0xF7                           ; 04C2  53 42 f7
L04C5:  mov dptr,#FPGA_201F                      ; 04C5  90 20 1f
        mov a,0x42                               ; 04C8  e5 42
        movx @dptr,a                             ; 04CA  f0
L04CB:  mov dptr,#IN6CS                          ; 04CB  90 7f c0
        movx a,@dptr                             ; 04CE  e0
        jb ACC.1,L052F                           ; 04CF  20 e1 5d
L04D2:  mov a,0x50                               ; 04D2  e5 50
        xrl a,0x24                               ; 04D4  65 24
        jz L04F6                                 ; 04D6  60 1e
        mov a,0x50                               ; 04D8  e5 50
        inc a                                    ; 04DA  04
        anl a,#0x0F                              ; 04DB  54 0f
        mov 0x66,a                               ; 04DD  f5 66
        clr a                                    ; 04DF  e4
        mov R7,a                                 ; 04E0  ff
        mov a,#0x4A                              ; 04E1  74 4a
        add a,0x66                               ; 04E3  25 66
        mov DPL,a                                ; 04E5  f5 82
        clr a                                    ; 04E7  e4
        addc a,#0x1A                             ; 04E8  34 1a
        mov DPH,a                                ; 04EA  f5 83
        movx a,@dptr                             ; 04EC  e0
        mov R5,a                                 ; 04ED  fd
        lcall L07F5                              ; 04EE  12 07 f5
        mov 0x50,0x66                            ; 04F1  85 66 50
        sjmp L04D2                               ; 04F4  80 dc
L04F6:  mov a,0x21                               ; 04F6  e5 21
        xrl a,0x25                               ; 04F8  65 25
        jz L0518                                 ; 04FA  60 1c
        mov a,0x21                               ; 04FC  e5 21
        inc a                                    ; 04FE  04
        anl a,#0x0F                              ; 04FF  54 0f
        mov 0x66,a                               ; 0501  f5 66
        mov R7,#0x01                             ; 0503  7f 01
        add a,#0x5A                              ; 0505  24 5a
        mov DPL,a                                ; 0507  f5 82
        clr a                                    ; 0509  e4
        addc a,#0x1A                             ; 050A  34 1a
        mov DPH,a                                ; 050C  f5 83
        movx a,@dptr                             ; 050E  e0
        mov R5,a                                 ; 050F  fd
        lcall L07F5                              ; 0510  12 07 f5
        mov 0x21,0x66                            ; 0513  85 66 21
        sjmp L04F6                               ; 0516  80 de
L0518:  mov a,0x4B                               ; 0518  e5 4b
        setb c                                   ; 051A  d3
        subb a,#0x00                             ; 051B  94 00
        jc L052F                                 ; 051D  40 10
        mov a,0x4B                               ; 051F  e5 4b
        clr c                                    ; 0521  c3
        subb a,#0x40                             ; 0522  94 40
        jnc L052F                                ; 0524  50 09
        mov dptr,#IN6BC                          ; 0526  90 7f c1
        mov a,0x4B                               ; 0529  e5 4b
        movx @dptr,a                             ; 052B  f0
        clr a                                    ; 052C  e4
        mov 0x4B,a                               ; 052D  f5 4b
L052F:  ret                                      ; 052F  22

;---- function L0530  (called from 141F)
L0530:  mov dptr,#SETUPDAT+1                     ; 0530  90 7f e9
        movx a,@dptr                             ; 0533  e0
        jnz L0539                                ; 0534  70 03
        ljmp L06B7                               ; 0536  02 06 b7
L0539:  dec a                                    ; 0539  14
        jnz L053F                                ; 053A  70 03
        ljmp L072B                               ; 053C  02 07 2b
L053F:  add a,#0xFE                              ; 053F  24 fe
        jnz L0546                                ; 0541  70 03
        ljmp L0797                               ; 0543  02 07 97
L0546:  add a,#0xFB                              ; 0546  24 fb
        jnz L054D                                ; 0548  70 03
        ljmp L06B1                               ; 054A  02 06 b1
L054D:  dec a                                    ; 054D  14
        jnz L0553                                ; 054E  70 03
        ljmp L06AB                               ; 0550  02 06 ab
L0553:  dec a                                    ; 0553  14
        jnz L0559                                ; 0554  70 03
        ljmp L069F                               ; 0556  02 06 9f
L0559:  dec a                                    ; 0559  14
        jnz L055F                                ; 055A  70 03
        ljmp L06A5                               ; 055C  02 06 a5
L055F:  add a,#0x05                              ; 055F  24 05
        jz L0566                                 ; 0561  60 03
        ljmp L07E6                               ; 0563  02 07 e6
L0566:  mov dptr,#SETUPDAT+3                     ; 0566  90 7f eb
        movx a,@dptr                             ; 0569  e0
        add a,#0xFE                              ; 056A  24 fe
        jz L0587                                 ; 056C  60 19
        dec a                                    ; 056E  14
        jz L05B4                                 ; 056F  60 43
        add a,#0x02                              ; 0571  24 02
        jz L0578                                 ; 0573  60 03
        ljmp L0695                               ; 0575  02 06 95
L0578:  mov a,#0x12                              ; 0578  74 12
        mov dptr,#SUDPTRH                        ; 057A  90 7f d4
        movx @dptr,a                             ; 057D  f0
        mov a,#0xCD                              ; 057E  74 cd
        mov dptr,#SUDPTRL                        ; 0580  90 7f d5
        movx @dptr,a                             ; 0583  f0
        ljmp L07ED                               ; 0584  02 07 ed
L0587:  mov dptr,#SETUPDAT+2                     ; 0587  90 7f ea
        movx a,@dptr                             ; 058A  e0
        mov R7,a                                 ; 058B  ff
        lcall L1758                              ; 058C  12 17 58
        mov 0x57,R3                              ; 058F  8b 57
        mov 0x58,R2                              ; 0591  8a 58
        mov 0x59,R1                              ; 0593  89 59
        mov a,R2                                 ; 0595  ea
        orl a,R1                                 ; 0596  49
        jz L05AA                                 ; 0597  60 11
        mov R6,0x02                              ; 0599  ae 02
        mov a,R6                                 ; 059B  ee
        mov dptr,#SUDPTRH                        ; 059C  90 7f d4
        movx @dptr,a                             ; 059F  f0
        mov R7,0x01                              ; 05A0  af 01
        mov a,R7                                 ; 05A2  ef
        mov dptr,#SUDPTRL                        ; 05A3  90 7f d5
        movx @dptr,a                             ; 05A6  f0
        ljmp L07ED                               ; 05A7  02 07 ed
L05AA:  mov dptr,#EP0CS                          ; 05AA  90 7f b4
        movx a,@dptr                             ; 05AD  e0
        orl a,#0x01                              ; 05AE  44 01
        movx @dptr,a                             ; 05B0  f0
        ljmp L07ED                               ; 05B1  02 07 ed
L05B4:  mov dptr,#SETUPDAT+2                     ; 05B4  90 7f ea
        movx a,@dptr                             ; 05B7  e0
        mov R7,a                                 ; 05B8  ff
        lcall L17F4                              ; 05B9  12 17 f4
        mov 0x57,R3                              ; 05BC  8b 57
        mov 0x58,R2                              ; 05BE  8a 58
        mov 0x59,R1                              ; 05C0  89 59
        mov a,R2                                 ; 05C2  ea
        orl a,R1                                 ; 05C3  49
        jnz L05C9                                ; 05C4  70 03
        ljmp L068B                               ; 05C6  02 06 8b
L05C9:  mov 0x5E,R3                              ; 05C9  8b 5e
        mov 0x5F,R2                              ; 05CB  8a 5f
        mov 0x60,R1                              ; 05CD  89 60
        lcall L0C9E                              ; 05CF  12 0c 9e
        mov 0x61,a                               ; 05D2  f5 61
        mov dptr,#SETUPDAT+6                     ; 05D4  90 7f ee
        movx a,@dptr                             ; 05D7  e0
        mov R7,a                                 ; 05D8  ff
        mov a,0x61                               ; 05D9  e5 61
        setb c                                   ; 05DB  d3
        subb a,R7                                ; 05DC  9f
        jc L05E2                                 ; 05DD  40 03
        movx a,@dptr                             ; 05DF  e0
        mov 0x61,a                               ; 05E0  f5 61
L05E2:  mov a,0x61                               ; 05E2  e5 61
        jnz L05E9                                ; 05E4  70 03
        ljmp L067D                               ; 05E6  02 06 7d
L05E9:  mov 0x5D,#0x00                           ; 05E9  75 5d 00
        mov 0x5C,#0x00                           ; 05EC  75 5c 00
        mov 0x5B,#0x00                           ; 05EF  75 5b 00
        mov 0x5A,#0x00                           ; 05F2  75 5a 00
L05F5:  mov a,0x61                               ; 05F5  e5 61
        clr c                                    ; 05F7  c3
        subb a,#0x40                             ; 05F8  94 40
        jnc L0600                                ; 05FA  50 04
        mov R7,0x61                              ; 05FC  af 61
        sjmp L0602                               ; 05FE  80 02
L0600:  mov R7,#0x40                             ; 0600  7f 40
L0602:  clr a                                    ; 0602  e4
        mov R4,a                                 ; 0603  fc
        mov R5,a                                 ; 0604  fd
        mov R6,a                                 ; 0605  fe
        mov R3,0x5D                              ; 0606  ab 5d
        mov R2,0x5C                              ; 0608  aa 5c
        mov R1,0x5B                              ; 060A  a9 5b
        mov R0,0x5A                              ; 060C  a8 5a
        clr c                                    ; 060E  c3
        lcall L0D74                              ; 060F  12 0d 74
        jnc L064C                                ; 0612  50 38
        mov a,0x60                               ; 0614  e5 60
        add a,0x5D                               ; 0616  25 5d
        mov DPL,a                                ; 0618  f5 82
        mov a,0x5C                               ; 061A  e5 5c
        addc a,0x5F                              ; 061C  35 5f
        mov DPH,a                                ; 061E  f5 83
        movx a,@dptr                             ; 0620  e0
        mov R7,a                                 ; 0621  ff
        mov a,#0x00                              ; 0622  74 00
        add a,0x5D                               ; 0624  25 5d
        mov DPL,a                                ; 0626  f5 82
        clr a                                    ; 0628  e4
        addc a,#0x7F                             ; 0629  34 7f
        mov DPH,a                                ; 062B  f5 83
        mov a,R7                                 ; 062D  ef
        movx @dptr,a                             ; 062E  f0
        mov R2,#0x00                             ; 062F  7a 00
        mov R1,#0x00                             ; 0631  79 00
        mov R0,#0x00                             ; 0633  78 00
        mov a,0x5D                               ; 0635  e5 5d
        add a,#0x01                              ; 0637  24 01
        mov 0x5D,a                               ; 0639  f5 5d
        mov a,R2                                 ; 063B  ea
        addc a,0x5C                              ; 063C  35 5c
        mov 0x5C,a                               ; 063E  f5 5c
        mov a,R1                                 ; 0640  e9
        addc a,0x5B                              ; 0641  35 5b
        mov 0x5B,a                               ; 0643  f5 5b
        mov a,R0                                 ; 0645  e8
        addc a,0x5A                              ; 0646  35 5a
        mov 0x5A,a                               ; 0648  f5 5a
        sjmp L05F5                               ; 064A  80 a9
L064C:  mov a,0x61                               ; 064C  e5 61
        clr c                                    ; 064E  c3
        subb a,#0x40                             ; 064F  94 40
        jnc L0657                                ; 0651  50 04
        mov R7,0x61                              ; 0653  af 61
        sjmp L0659                               ; 0655  80 02
L0657:  mov R7,#0x40                             ; 0657  7f 40
L0659:  mov dptr,#IN0BC                          ; 0659  90 7f b5
        mov a,R7                                 ; 065C  ef
        movx @dptr,a                             ; 065D  f0
        mov a,0x61                               ; 065E  e5 61
        clr c                                    ; 0660  c3
        subb a,#0x40                             ; 0661  94 40
        jnc L0669                                ; 0663  50 04
        mov R7,0x61                              ; 0665  af 61
        sjmp L066B                               ; 0667  80 02
L0669:  mov R7,#0x40                             ; 0669  7f 40
L066B:  clr c                                    ; 066B  c3
        mov a,0x61                               ; 066C  e5 61
        subb a,R7                                ; 066E  9f
        mov 0x61,a                               ; 066F  f5 61
L0671:  mov dptr,#EP0CS                          ; 0671  90 7f b4
        movx a,@dptr                             ; 0674  e0
        jb ACC.2,L067B                           ; 0675  20 e2 03
        ljmp L05E2                               ; 0678  02 05 e2
L067B:  sjmp L0671                               ; 067B  80 f4
L067D:  clr a                                    ; 067D  e4
        mov dptr,#IN0BC                          ; 067E  90 7f b5
        movx @dptr,a                             ; 0681  f0
        mov dptr,#EP0CS                          ; 0682  90 7f b4
        mov a,#0x02                              ; 0685  74 02
        movx @dptr,a                             ; 0687  f0
        ljmp L07ED                               ; 0688  02 07 ed
L068B:  mov dptr,#EP0CS                          ; 068B  90 7f b4
        movx a,@dptr                             ; 068E  e0
        orl a,#0x01                              ; 068F  44 01
        movx @dptr,a                             ; 0691  f0
        ljmp L07ED                               ; 0692  02 07 ed
L0695:  mov dptr,#EP0CS                          ; 0695  90 7f b4
        movx a,@dptr                             ; 0698  e0
        orl a,#0x01                              ; 0699  44 01
        movx @dptr,a                             ; 069B  f0
        ljmp L07ED                               ; 069C  02 07 ed
L069F:  lcall L19E1                              ; 069F  12 19 e1
        ljmp L07ED                               ; 06A2  02 07 ed
L06A5:  lcall L1975                              ; 06A5  12 19 75
        ljmp L07ED                               ; 06A8  02 07 ed
L06AB:  lcall L19F8                              ; 06AB  12 19 f8
        ljmp L07ED                               ; 06AE  02 07 ed
L06B1:  lcall L19D3                              ; 06B1  12 19 d3
        ljmp L07ED                               ; 06B4  02 07 ed
L06B7:  mov dptr,#SETUPDAT                       ; 06B7  90 7f e8
        movx a,@dptr                             ; 06BA  e0
        add a,#0x7F                              ; 06BB  24 7f
        jz L06E3                                 ; 06BD  60 24
        dec a                                    ; 06BF  14
        jz L06F3                                 ; 06C0  60 31
        add a,#0x02                              ; 06C2  24 02
        jnz L0721                                ; 06C4  70 5b
        mov c,0x20.0                             ; 06C6  a2 00
        clr a                                    ; 06C8  e4
        rlc a                                    ; 06C9  33
        mov R7,a                                 ; 06CA  ff
        add a,ACC                                ; 06CB  25 e0
        mov R7,a                                 ; 06CD  ff
        mov c,0x20.2                             ; 06CE  a2 02
        clr a                                    ; 06D0  e4
        rlc a                                    ; 06D1  33
        orl a,R7                                 ; 06D2  4f
        mov dptr,#IN0BUF                         ; 06D3  90 7f 00
        movx @dptr,a                             ; 06D6  f0
        clr a                                    ; 06D7  e4
        inc dptr                                 ; 06D8  a3
        movx @dptr,a                             ; 06D9  f0
        mov dptr,#IN0BC                          ; 06DA  90 7f b5
        mov a,#0x02                              ; 06DD  74 02
        movx @dptr,a                             ; 06DF  f0
        ljmp L07ED                               ; 06E0  02 07 ed
L06E3:  clr a                                    ; 06E3  e4
        mov dptr,#IN0BUF                         ; 06E4  90 7f 00
        movx @dptr,a                             ; 06E7  f0
        inc dptr                                 ; 06E8  a3
        movx @dptr,a                             ; 06E9  f0
        mov dptr,#IN0BC                          ; 06EA  90 7f b5
        mov a,#0x02                              ; 06ED  74 02
        movx @dptr,a                             ; 06EF  f0
        ljmp L07ED                               ; 06F0  02 07 ed
L06F3:  mov dptr,#SETUPDAT+4                     ; 06F3  90 7f ec
        movx a,@dptr                             ; 06F6  e0
        cpl a                                    ; 06F7  f4
        anl a,#0x80                              ; 06F8  54 80
        mov R7,a                                 ; 06FA  ff
        swap a                                   ; 06FB  c4
        anl a,#0x0F                              ; 06FC  54 0f
        mov R7,a                                 ; 06FE  ff
        movx a,@dptr                             ; 06FF  e0
        anl a,#0x07                              ; 0700  54 07
        add a,R7                                 ; 0702  2f
        add a,ACC                                ; 0703  25 e0
        add a,#0xB4                              ; 0705  24 b4
        mov DPL,a                                ; 0707  f5 82
        clr a                                    ; 0709  e4
        addc a,#0x7F                             ; 070A  34 7f
        mov DPH,a                                ; 070C  f5 83
        movx a,@dptr                             ; 070E  e0
        anl a,#0xFD                              ; 070F  54 fd
        mov dptr,#IN0BUF                         ; 0711  90 7f 00
        movx @dptr,a                             ; 0714  f0
        clr a                                    ; 0715  e4
        inc dptr                                 ; 0716  a3
        movx @dptr,a                             ; 0717  f0
        mov dptr,#IN0BC                          ; 0718  90 7f b5
        mov a,#0x02                              ; 071B  74 02
        movx @dptr,a                             ; 071D  f0
        ljmp L07ED                               ; 071E  02 07 ed
L0721:  mov dptr,#EP0CS                          ; 0721  90 7f b4
        movx a,@dptr                             ; 0724  e0
        orl a,#0x01                              ; 0725  44 01
        movx @dptr,a                             ; 0727  f0
        ljmp L07ED                               ; 0728  02 07 ed
L072B:  mov dptr,#SETUPDAT                       ; 072B  90 7f e8
        movx a,@dptr                             ; 072E  e0
        add a,#0xFE                              ; 072F  24 fe
        jz L0750                                 ; 0731  60 1d
        add a,#0x02                              ; 0733  24 02
        jz L073A                                 ; 0735  60 03
        ljmp L07ED                               ; 0737  02 07 ed
L073A:  mov dptr,#SETUPDAT+2                     ; 073A  90 7f ea
        movx a,@dptr                             ; 073D  e0
        cjne a,#0x01,L0746                       ; 073E  b4 01 05
        clr 0x20.0                               ; 0741  c2 00
        ljmp L07ED                               ; 0743  02 07 ed
L0746:  mov dptr,#EP0CS                          ; 0746  90 7f b4
        movx a,@dptr                             ; 0749  e0
        orl a,#0x01                              ; 074A  44 01
        movx @dptr,a                             ; 074C  f0
        ljmp L07ED                               ; 074D  02 07 ed
L0750:  mov dptr,#SETUPDAT+2                     ; 0750  90 7f ea
        movx a,@dptr                             ; 0753  e0
        jnz L078E                                ; 0754  70 38
        mov dptr,#SETUPDAT+4                     ; 0756  90 7f ec
        movx a,@dptr                             ; 0759  e0
        cpl a                                    ; 075A  f4
        anl a,#0x80                              ; 075B  54 80
        mov R7,a                                 ; 075D  ff
        swap a                                   ; 075E  c4
        anl a,#0x0F                              ; 075F  54 0f
        mov R7,a                                 ; 0761  ff
        movx a,@dptr                             ; 0762  e0
        anl a,#0x07                              ; 0763  54 07
        add a,R7                                 ; 0765  2f
        add a,ACC                                ; 0766  25 e0
        add a,#0xB4                              ; 0768  24 b4
        mov DPL,a                                ; 076A  f5 82
        clr a                                    ; 076C  e4
        addc a,#0x7F                             ; 076D  34 7f
        mov DPH,a                                ; 076F  f5 83
        clr a                                    ; 0771  e4
        movx @dptr,a                             ; 0772  f0
        mov dptr,#SETUPDAT+4                     ; 0773  90 7f ec
        movx a,@dptr                             ; 0776  e0
        anl a,#0x80                              ; 0777  54 80
        mov R7,a                                 ; 0779  ff
        rrc a                                    ; 077A  13
        rrc a                                    ; 077B  13
        rrc a                                    ; 077C  13
        anl a,#0x1F                              ; 077D  54 1f
        mov R7,a                                 ; 077F  ff
        movx a,@dptr                             ; 0780  e0
        anl a,#0x07                              ; 0781  54 07
        add a,R7                                 ; 0783  2f
        mov dptr,#TOGCTL                         ; 0784  90 7f d7
        movx @dptr,a                             ; 0787  f0
        movx a,@dptr                             ; 0788  e0
        orl a,#0x20                              ; 0789  44 20
        movx @dptr,a                             ; 078B  f0
        sjmp L07ED                               ; 078C  80 5f
L078E:  mov dptr,#EP0CS                          ; 078E  90 7f b4
        movx a,@dptr                             ; 0791  e0
        orl a,#0x01                              ; 0792  44 01
        movx @dptr,a                             ; 0794  f0
        sjmp L07ED                               ; 0795  80 56
L0797:  mov dptr,#SETUPDAT                       ; 0797  90 7f e8
        movx a,@dptr                             ; 079A  e0
        add a,#0xFE                              ; 079B  24 fe
        jz L07B7                                 ; 079D  60 18
        add a,#0x02                              ; 079F  24 02
        jnz L07ED                                ; 07A1  70 4a
        mov dptr,#SETUPDAT+2                     ; 07A3  90 7f ea
        movx a,@dptr                             ; 07A6  e0
        cjne a,#0x01,L07AE                       ; 07A7  b4 01 04
        setb 0x20.0                              ; 07AA  d2 00
        sjmp L07ED                               ; 07AC  80 3f
L07AE:  mov dptr,#EP0CS                          ; 07AE  90 7f b4
        movx a,@dptr                             ; 07B1  e0
        orl a,#0x01                              ; 07B2  44 01
        movx @dptr,a                             ; 07B4  f0
        sjmp L07ED                               ; 07B5  80 36
L07B7:  mov dptr,#SETUPDAT+2                     ; 07B7  90 7f ea
        movx a,@dptr                             ; 07BA  e0
        jnz L07DD                                ; 07BB  70 20
        mov dptr,#SETUPDAT+4                     ; 07BD  90 7f ec
        movx a,@dptr                             ; 07C0  e0
        cpl a                                    ; 07C1  f4
        anl a,#0x80                              ; 07C2  54 80
        mov R7,a                                 ; 07C4  ff
        swap a                                   ; 07C5  c4
        anl a,#0x0F                              ; 07C6  54 0f
        mov R7,a                                 ; 07C8  ff
        movx a,@dptr                             ; 07C9  e0
        anl a,#0x07                              ; 07CA  54 07
        add a,R7                                 ; 07CC  2f
        add a,ACC                                ; 07CD  25 e0
        add a,#0xB4                              ; 07CF  24 b4
        mov DPL,a                                ; 07D1  f5 82
        clr a                                    ; 07D3  e4
        addc a,#0x7F                             ; 07D4  34 7f
        mov DPH,a                                ; 07D6  f5 83
        mov a,#0x01                              ; 07D8  74 01
        movx @dptr,a                             ; 07DA  f0
        sjmp L07ED                               ; 07DB  80 10
L07DD:  mov dptr,#EP0CS                          ; 07DD  90 7f b4
        movx a,@dptr                             ; 07E0  e0
        orl a,#0x01                              ; 07E1  44 01
        movx @dptr,a                             ; 07E3  f0
        sjmp L07ED                               ; 07E4  80 07
L07E6:  mov dptr,#EP0CS                          ; 07E6  90 7f b4
        movx a,@dptr                             ; 07E9  e0
        orl a,#0x01                              ; 07EA  44 01
        movx @dptr,a                             ; 07EC  f0
L07ED:  mov dptr,#EP0CS                          ; 07ED  90 7f b4
        movx a,@dptr                             ; 07F0  e0
        orl a,#0x02                              ; 07F1  44 02
        movx @dptr,a                             ; 07F3  f0
        ret                                      ; 07F4  22

;---- function L07F5  (called from 04EE 0510)
L07F5:  mov 0x69,R7                              ; 07F5  8f 69
        mov 0x6A,R5                              ; 07F7  8d 6a
        mov a,0x6A                               ; 07F9  e5 6a
        clr c                                    ; 07FB  c3
        subb a,#0xF8                             ; 07FC  94 f8
        jc L080D                                 ; 07FE  40 0d
        mov R5,#0x0F                             ; 0800  7d 0f
        mov R3,0x6A                              ; 0802  ab 6a
        clr a                                    ; 0804  e4
        mov 0x78,a                               ; 0805  f5 78
        mov 0x79,a                               ; 0807  f5 79
        lcall L17A7                              ; 0809  12 17 a7
        ret                                      ; 080C  22
L080D:  mov a,0x69                               ; 080D  e5 69
        mov B,#0x06                              ; 080F  75 f0 06
        mul ab                                   ; 0812  a4
        add a,#0x29                              ; 0813  24 29
        mov R1,a                                 ; 0815  f9
        clr a                                    ; 0816  e4
        mov R2,a                                 ; 0817  fa
        mov R3,a                                 ; 0818  fb
        mov 0x6F,a                               ; 0819  f5 6f
        mov 0x70,a                               ; 081B  f5 70
        mov 0x71,R1                              ; 081D  89 71
        mov dptr,#L0001/0x0001                   ; 081F  90 00 01
        lcall L0CB7                              ; 0822  12 0c b7
        dec a                                    ; 0825  14
        jz L086F                                 ; 0826  60 47
        dec a                                    ; 0828  14
        jnz L082E                                ; 0829  70 03
        ljmp L08D4                               ; 082B  02 08 d4
L082E:  dec a                                    ; 082E  14
        jnz L0834                                ; 082F  70 03
        ljmp L090B                               ; 0831  02 09 0b
L0834:  dec a                                    ; 0834  14
        jnz L083A                                ; 0835  70 03
        ljmp L097B                               ; 0837  02 09 7b
L083A:  add a,#0x04                              ; 083A  24 04
        jz L0841                                 ; 083C  60 03
        ljmp L0A4B                               ; 083E  02 0a 4b
L0841:  mov a,0x6A                               ; 0841  e5 6a
        clr c                                    ; 0843  c3
        subb a,#0x80                             ; 0844  94 80
        jc L0861                                 ; 0846  40 19
        mov R3,0x6F                              ; 0848  ab 6f
        mov R2,0x70                              ; 084A  aa 70
        mov R1,0x71                              ; 084C  a9 71
        mov R5,0x6A                              ; 084E  ad 6a
        lcall L1447                              ; 0850  12 14 47
        mov R3,0x6F                              ; 0853  ab 6f
        mov R2,0x70                              ; 0855  aa 70
        mov R1,0x71                              ; 0857  a9 71
        mov dptr,#L0001/0x0001                   ; 0859  90 00 01
        mov a,R7                                 ; 085C  ef
        lcall L0CE4                              ; 085D  12 0c e4
        ret                                      ; 0860  22
L0861:  mov R3,0x6F                              ; 0861  ab 6f
        mov R2,0x70                              ; 0863  aa 70
        mov R1,0x71                              ; 0865  a9 71
        mov dptr,#L0001/0x0001                   ; 0867  90 00 01
        clr a                                    ; 086A  e4
        lcall L0CE4                              ; 086B  12 0c e4
        ret                                      ; 086E  22
L086F:  mov a,0x6A                               ; 086F  e5 6a
        clr c                                    ; 0871  c3
        subb a,#0x80                             ; 0872  94 80
        jnc L08BB                                ; 0874  50 45
        mov R3,0x6F                              ; 0876  ab 6f
        mov R2,0x70                              ; 0878  aa 70
        mov R1,0x71                              ; 087A  a9 71
        mov dptr,#L0002/0x0002                   ; 087C  90 00 02
        lcall L0CB7                              ; 087F  12 0c b7
        mov 0x6B,a                               ; 0882  f5 6b
        clr c                                    ; 0884  c3
        subb a,#0xF0                             ; 0885  94 f0
        jnc L0892                                ; 0887  50 09
        mov a,0x6B                               ; 0889  e5 6b
        swap a                                   ; 088B  c4
        anl a,#0x0F                              ; 088C  54 0f
        mov 0x6C,a                               ; 088E  f5 6c
        sjmp L0895                               ; 0890  80 03
L0892:  mov 0x6C,#0x02                           ; 0892  75 6c 02
L0895:  mov R7,0x69                              ; 0895  af 69
        mov R5,0x6C                              ; 0897  ad 6c
        mov R3,0x6B                              ; 0899  ab 6b
        mov 0x78,0x6A                            ; 089B  85 6a 78
        clr a                                    ; 089E  e4
        mov 0x79,a                               ; 089F  f5 79
        lcall L17A7                              ; 08A1  12 17 a7
        mov R3,0x6F                              ; 08A4  ab 6f
        mov R2,0x70                              ; 08A6  aa 70
        mov R1,0x71                              ; 08A8  a9 71
        lcall L1909                              ; 08AA  12 19 09
        mov R3,0x6F                              ; 08AD  ab 6f
        mov R2,0x70                              ; 08AF  aa 70
        mov R1,0x71                              ; 08B1  a9 71
        mov dptr,#L0001/0x0001                   ; 08B3  90 00 01
        mov a,R7                                 ; 08B6  ef
        lcall L0CE4                              ; 08B7  12 0c e4
        ret                                      ; 08BA  22
L08BB:  mov R3,0x6F                              ; 08BB  ab 6f
        mov R2,0x70                              ; 08BD  aa 70
        mov R1,0x71                              ; 08BF  a9 71
        mov R5,0x6A                              ; 08C1  ad 6a
        lcall L1447                              ; 08C3  12 14 47
        mov R3,0x6F                              ; 08C6  ab 6f
        mov R2,0x70                              ; 08C8  aa 70
        mov R1,0x71                              ; 08CA  a9 71
        mov dptr,#L0001/0x0001                   ; 08CC  90 00 01
        mov a,R7                                 ; 08CF  ef
        lcall L0CE4                              ; 08D0  12 0c e4
        ret                                      ; 08D3  22
L08D4:  mov a,0x6A                               ; 08D4  e5 6a
        clr c                                    ; 08D6  c3
        subb a,#0x80                             ; 08D7  94 80
        jnc L08F2                                ; 08D9  50 17
        mov R3,0x6F                              ; 08DB  ab 6f
        mov R2,0x70                              ; 08DD  aa 70
        mov R1,0x71                              ; 08DF  a9 71
        mov dptr,#L0003/0x0003                   ; 08E1  90 00 03
        mov a,0x6A                               ; 08E4  e5 6a
        lcall L0CE4                              ; 08E6  12 0c e4
        mov dptr,#L0001/0x0001                   ; 08E9  90 00 01
        mov a,#0x03                              ; 08EC  74 03
        lcall L0CE4                              ; 08EE  12 0c e4
        ret                                      ; 08F1  22
L08F2:  mov R3,0x6F                              ; 08F2  ab 6f
        mov R2,0x70                              ; 08F4  aa 70
        mov R1,0x71                              ; 08F6  a9 71
        mov R5,0x6A                              ; 08F8  ad 6a
        lcall L1447                              ; 08FA  12 14 47
        mov R3,0x6F                              ; 08FD  ab 6f
        mov R2,0x70                              ; 08FF  aa 70
        mov R1,0x71                              ; 0901  a9 71
        mov dptr,#L0001/0x0001                   ; 0903  90 00 01
        mov a,R7                                 ; 0906  ef
        lcall L0CE4                              ; 0907  12 0c e4
        ret                                      ; 090A  22
L090B:  mov a,0x6A                               ; 090B  e5 6a
        clr c                                    ; 090D  c3
        subb a,#0x80                             ; 090E  94 80
        jnc L0962                                ; 0910  50 50
        mov R3,0x6F                              ; 0912  ab 6f
        mov R2,0x70                              ; 0914  aa 70
        mov R1,0x71                              ; 0916  a9 71
        mov dptr,#L0002/0x0002                   ; 0918  90 00 02
        lcall L0CB7                              ; 091B  12 0c b7
        mov 0x6B,a                               ; 091E  f5 6b
        clr c                                    ; 0920  c3
        subb a,#0xF0                             ; 0921  94 f0
        jnc L092E                                ; 0923  50 09
        mov a,0x6B                               ; 0925  e5 6b
        swap a                                   ; 0927  c4
        anl a,#0x0F                              ; 0928  54 0f
        mov 0x6C,a                               ; 092A  f5 6c
        sjmp L0931                               ; 092C  80 03
L092E:  mov 0x6C,#0x03                           ; 092E  75 6c 03
L0931:  mov R7,0x69                              ; 0931  af 69
        mov R5,0x6C                              ; 0933  ad 6c
        mov R3,0x6F                              ; 0935  ab 6f
        mov R2,0x70                              ; 0937  aa 70
        mov R1,0x71                              ; 0939  a9 71
        mov dptr,#L0003/0x0003                   ; 093B  90 00 03
        lcall L0CB7                              ; 093E  12 0c b7
        mov 0x78,a                               ; 0941  f5 78
        mov 0x79,0x6A                            ; 0943  85 6a 79
        mov R3,0x6B                              ; 0946  ab 6b
        lcall L17A7                              ; 0948  12 17 a7
        mov R3,0x6F                              ; 094B  ab 6f
        mov R2,0x70                              ; 094D  aa 70
        mov R1,0x71                              ; 094F  a9 71
        lcall L1909                              ; 0951  12 19 09
        mov R3,0x6F                              ; 0954  ab 6f
        mov R2,0x70                              ; 0956  aa 70
        mov R1,0x71                              ; 0958  a9 71
        mov dptr,#L0001/0x0001                   ; 095A  90 00 01
        mov a,R7                                 ; 095D  ef
        lcall L0CE4                              ; 095E  12 0c e4
        ret                                      ; 0961  22
L0962:  mov R3,0x6F                              ; 0962  ab 6f
        mov R2,0x70                              ; 0964  aa 70
        mov R1,0x71                              ; 0966  a9 71
        mov R5,0x6A                              ; 0968  ad 6a
        lcall L1447                              ; 096A  12 14 47
        mov R3,0x6F                              ; 096D  ab 6f
        mov R2,0x70                              ; 096F  aa 70
        mov R1,0x71                              ; 0971  a9 71
        mov dptr,#L0001/0x0001                   ; 0973  90 00 01
        mov a,R7                                 ; 0976  ef
        lcall L0CE4                              ; 0977  12 0c e4
        ret                                      ; 097A  22
L097B:  mov R3,0x6F                              ; 097B  ab 6f
        mov R2,0x70                              ; 097D  aa 70
        mov R1,0x71                              ; 097F  a9 71
        mov dptr,#L0005/0x0005                   ; 0981  90 00 05
        lcall L0CB7                              ; 0984  12 0c b7
        inc a                                    ; 0987  04
        mov R4,a                                 ; 0988  fc
        mov a,0x6A                               ; 0989  e5 6a
        clr c                                    ; 098B  c3
        subb a,#0x80                             ; 098C  94 80
        jnc L09E8                                ; 098E  50 58
        cjne R4,#0x01,L099D                      ; 0990  bc 01 0a
        mov dptr,#L0002/0x0002                   ; 0993  90 00 02
        mov a,0x6A                               ; 0996  e5 6a
        lcall L0CE4                              ; 0998  12 0c e4
        sjmp L09D2                               ; 099B  80 35
L099D:  cjne R4,#0x02,L09AA                      ; 099D  bc 02 0a
        mov dptr,#L0003/0x0003                   ; 09A0  90 00 03
        mov a,0x6A                               ; 09A3  e5 6a
        lcall L0CE4                              ; 09A5  12 0c e4
        sjmp L09D2                               ; 09A8  80 28
L09AA:  cjne R4,#0x03,L09D2                      ; 09AA  bc 03 25
        mov R7,0x69                              ; 09AD  af 69
        mov R5,#0x04                             ; 09AF  7d 04
        mov dptr,#L0002/0x0002                   ; 09B1  90 00 02
        lcall L0CB7                              ; 09B4  12 0c b7
        mov R3,a                                 ; 09B7  fb
        push 0x03                                ; 09B8  c0 03
        mov R3,0x6F                              ; 09BA  ab 6f
        mov R2,0x70                              ; 09BC  aa 70
        mov R1,0x71                              ; 09BE  a9 71
        mov dptr,#L0003/0x0003                   ; 09C0  90 00 03
        lcall L0CB7                              ; 09C3  12 0c b7
        mov 0x78,a                               ; 09C6  f5 78
        mov 0x79,0x6A                            ; 09C8  85 6a 79
        pop 0x03                                 ; 09CB  d0 03
        lcall L17A7                              ; 09CD  12 17 a7
        clr a                                    ; 09D0  e4
        mov R4,a                                 ; 09D1  fc
L09D2:  mov R3,0x6F                              ; 09D2  ab 6f
        mov R2,0x70                              ; 09D4  aa 70
        mov R1,0x71                              ; 09D6  a9 71
        mov dptr,#L0005/0x0005                   ; 09D8  90 00 05
        mov a,R4                                 ; 09DB  ec
        lcall L0CE4                              ; 09DC  12 0c e4
        mov dptr,#L0001/0x0001                   ; 09DF  90 00 01
        mov a,#0x04                              ; 09E2  74 04
        lcall L0CE4                              ; 09E4  12 0c e4
        ret                                      ; 09E7  22
L09E8:  clr a                                    ; 09E8  e4
        mov 0x6E,a                               ; 09E9  f5 6e
        mov R6,a                                 ; 09EB  fe
        cjne R4,#0x01,L09F7                      ; 09EC  bc 01 08
        mov 0x6C,#0x05                           ; 09EF  75 6c 05
        mov 0x6D,0x6A                            ; 09F2  85 6a 6d
        sjmp L0A05                               ; 09F5  80 0e
L09F7:  mov R3,0x6F                              ; 09F7  ab 6f
        mov R2,0x70                              ; 09F9  aa 70
        mov R1,0x71                              ; 09FB  a9 71
        mov dptr,#L0002/0x0002                   ; 09FD  90 00 02
        lcall L0CB7                              ; 0A00  12 0c b7
        mov 0x6D,a                               ; 0A03  f5 6d
L0A05:  cjne R4,#0x02,L0A0F                      ; 0A05  bc 02 07
        mov 0x6C,#0x06                           ; 0A08  75 6c 06
        mov R6,0x6A                              ; 0A0B  ae 6a
        sjmp L0A1C                               ; 0A0D  80 0d
L0A0F:  mov R3,0x6F                              ; 0A0F  ab 6f
        mov R2,0x70                              ; 0A11  aa 70
        mov R1,0x71                              ; 0A13  a9 71
        mov dptr,#L0003/0x0003                   ; 0A15  90 00 03
        lcall L0CB7                              ; 0A18  12 0c b7
        mov R6,a                                 ; 0A1B  fe
L0A1C:  cjne R4,#0x03,L0A25                      ; 0A1C  bc 03 06
        mov 0x6C,#0x07                           ; 0A1F  75 6c 07
        mov 0x6E,0x6A                            ; 0A22  85 6a 6e
L0A25:  mov R7,0x69                              ; 0A25  af 69
        mov R5,0x6C                              ; 0A27  ad 6c
        mov R3,0x6D                              ; 0A29  ab 6d
        mov 0x78,R6                              ; 0A2B  8e 78
        mov 0x79,0x6E                            ; 0A2D  85 6e 79
        lcall L17A7                              ; 0A30  12 17 a7
        mov R3,0x6F                              ; 0A33  ab 6f
        mov R2,0x70                              ; 0A35  aa 70
        mov R1,0x71                              ; 0A37  a9 71
        mov R5,0x6A                              ; 0A39  ad 6a
        lcall L1447                              ; 0A3B  12 14 47
        mov R3,0x6F                              ; 0A3E  ab 6f
        mov R2,0x70                              ; 0A40  aa 70
        mov R1,0x71                              ; 0A42  a9 71
        mov dptr,#L0001/0x0001                   ; 0A44  90 00 01
        mov a,R7                                 ; 0A47  ef
        lcall L0CE4                              ; 0A48  12 0c e4
L0A4B:  ret                                      ; 0A4B  22
L0A4C:  push ACC                                 ; 0A4C  c0 e0
        push B                                   ; 0A4E  c0 f0
        push DPH                                 ; 0A50  c0 83
        push DPL                                 ; 0A52  c0 82
        push DPH1                                ; 0A54  c0 85
        push DPL1                                ; 0A56  c0 84
        push DPS                                 ; 0A58  c0 86
        mov DPS,#0x00                            ; 0A5A  75 86 00
        push PSW                                 ; 0A5D  c0 d0
        mov PSW,#0x00                            ; 0A5F  75 d0 00
        push 0x00                                ; 0A62  c0 00
        push 0x02                                ; 0A64  c0 02
        push 0x03                                ; 0A66  c0 03
        push 0x04                                ; 0A68  c0 04
        push 0x05                                ; 0A6A  c0 05
        push 0x06                                ; 0A6C  c0 06
        push 0x07                                ; 0A6E  c0 07
        mov dptr,#FPGA_2015                      ; 0A70  90 20 15
        mov a,#0x01                              ; 0A73  74 01
        movx @dptr,a                             ; 0A75  f0
        mov dptr,#FPGA_2118                      ; 0A76  90 21 18
        movx a,@dptr                             ; 0A79  e0
        mov R7,a                                 ; 0A7A  ff
        setb IP.4                                ; 0A7B  d2 bc
        setb IP.6                                ; 0A7D  d2 be
        setb c                                   ; 0A7F  d3
        subb a,#0x32                             ; 0A80  94 32
        jc L0A87                                 ; 0A82  40 03
        ljmp L0C6B                               ; 0A84  02 0c 6b
L0A87:  mov a,0x47                               ; 0A87  e5 47
        orl a,0x35                               ; 0A89  45 35
        mov dptr,#FPGA_2014                      ; 0A8B  90 20 14
        movx @dptr,a                             ; 0A8E  f0
        inc dptr                                 ; 0A8F  a3
        mov a,#0x02                              ; 0A90  74 02
        movx @dptr,a                             ; 0A92  f0
        mov a,0x28                               ; 0A93  e5 28
        xrl a,#0x01                              ; 0A95  64 01
        jnz L0AC9                                ; 0A97  70 30
        mov dptr,#IN8DATA                        ; 0A99  90 7f 68
        mov a,R7                                 ; 0A9C  ef
        rrc a                                    ; 0A9D  13
        rrc a                                    ; 0A9E  13
        anl a,#0x3F                              ; 0A9F  54 3f
        mov R3,a                                 ; 0AA1  fb
L0AA2:  mov a,R3                                 ; 0AA2  eb
        jz L0AB8                                 ; 0AA3  60 13
        movx @dptr,a                             ; 0AA5  f0
        movx @dptr,a                             ; 0AA6  f0
        movx @dptr,a                             ; 0AA7  f0
        movx @dptr,a                             ; 0AA8  f0
        movx @dptr,a                             ; 0AA9  f0
        movx @dptr,a                             ; 0AAA  f0
        movx @dptr,a                             ; 0AAB  f0
        movx @dptr,a                             ; 0AAC  f0
        movx @dptr,a                             ; 0AAD  f0
        movx @dptr,a                             ; 0AAE  f0
        movx @dptr,a                             ; 0AAF  f0
        movx @dptr,a                             ; 0AB0  f0
        movx @dptr,a                             ; 0AB1  f0
        movx @dptr,a                             ; 0AB2  f0
        movx @dptr,a                             ; 0AB3  f0
        movx @dptr,a                             ; 0AB4  f0
        dec R3                                   ; 0AB5  1b
        sjmp L0AA2                               ; 0AB6  80 ea
L0AB8:  mov a,R7                                 ; 0AB8  ef
        anl a,#0x03                              ; 0AB9  54 03
        mov R3,a                                 ; 0ABB  fb
L0ABC:  mov a,R3                                 ; 0ABC  eb
        jnz L0AC2                                ; 0ABD  70 03
        ljmp L0B00                               ; 0ABF  02 0b 00
L0AC2:  movx @dptr,a                             ; 0AC2  f0
        movx @dptr,a                             ; 0AC3  f0
        movx @dptr,a                             ; 0AC4  f0
        movx @dptr,a                             ; 0AC5  f0
        dec R3                                   ; 0AC6  1b
        sjmp L0ABC                               ; 0AC7  80 f3
L0AC9:  mov dptr,#IN8DATA                        ; 0AC9  90 7f 68
        mov a,R7                                 ; 0ACC  ef
        rrc a                                    ; 0ACD  13
        rrc a                                    ; 0ACE  13
        anl a,#0x3F                              ; 0ACF  54 3f
        mov R3,a                                 ; 0AD1  fb
L0AD2:  mov a,R3                                 ; 0AD2  eb
        jz L0AF0                                 ; 0AD3  60 1b
        movx @dptr,a                             ; 0AD5  f0
        movx @dptr,a                             ; 0AD6  f0
        movx @dptr,a                             ; 0AD7  f0
        movx @dptr,a                             ; 0AD8  f0
        movx @dptr,a                             ; 0AD9  f0
        movx @dptr,a                             ; 0ADA  f0
        movx @dptr,a                             ; 0ADB  f0
        movx @dptr,a                             ; 0ADC  f0
        movx @dptr,a                             ; 0ADD  f0
        movx @dptr,a                             ; 0ADE  f0
        movx @dptr,a                             ; 0ADF  f0
        movx @dptr,a                             ; 0AE0  f0
        movx @dptr,a                             ; 0AE1  f0
        movx @dptr,a                             ; 0AE2  f0
        movx @dptr,a                             ; 0AE3  f0
        movx @dptr,a                             ; 0AE4  f0
        movx @dptr,a                             ; 0AE5  f0
        movx @dptr,a                             ; 0AE6  f0
        movx @dptr,a                             ; 0AE7  f0
        movx @dptr,a                             ; 0AE8  f0
        movx @dptr,a                             ; 0AE9  f0
        movx @dptr,a                             ; 0AEA  f0
        movx @dptr,a                             ; 0AEB  f0
        movx @dptr,a                             ; 0AEC  f0
        dec R3                                   ; 0AED  1b
        sjmp L0AD2                               ; 0AEE  80 e2
L0AF0:  mov a,R7                                 ; 0AF0  ef
        anl a,#0x03                              ; 0AF1  54 03
        mov R3,a                                 ; 0AF3  fb
L0AF4:  mov a,R3                                 ; 0AF4  eb
        jz L0B00                                 ; 0AF5  60 09
        movx @dptr,a                             ; 0AF7  f0
        movx @dptr,a                             ; 0AF8  f0
        movx @dptr,a                             ; 0AF9  f0
        movx @dptr,a                             ; 0AFA  f0
        movx @dptr,a                             ; 0AFB  f0
        movx @dptr,a                             ; 0AFC  f0
        dec R3                                   ; 0AFD  1b
        sjmp L0AF4                               ; 0AFE  80 f4
L0B00:  mov a,0x47                               ; 0B00  e5 47
        orl a,0x35                               ; 0B02  45 35
        orl a,#0x80                              ; 0B04  44 80
        mov dptr,#FPGA_2014                      ; 0B06  90 20 14
        movx @dptr,a                             ; 0B09  f0
        inc dptr                                 ; 0B0A  a3
        mov a,#0x02                              ; 0B0B  74 02
        movx @dptr,a                             ; 0B0D  f0
        mov a,0x28                               ; 0B0E  e5 28
        xrl a,#0x01                              ; 0B10  64 01
        jnz L0B44                                ; 0B12  70 30
        mov dptr,#IN10DATA                       ; 0B14  90 7f 6a
        mov a,R7                                 ; 0B17  ef
        rrc a                                    ; 0B18  13
        rrc a                                    ; 0B19  13
        anl a,#0x3F                              ; 0B1A  54 3f
        mov R3,a                                 ; 0B1C  fb
L0B1D:  mov a,R3                                 ; 0B1D  eb
        jz L0B33                                 ; 0B1E  60 13
        movx @dptr,a                             ; 0B20  f0
        movx @dptr,a                             ; 0B21  f0
        movx @dptr,a                             ; 0B22  f0
        movx @dptr,a                             ; 0B23  f0
        movx @dptr,a                             ; 0B24  f0
        movx @dptr,a                             ; 0B25  f0
        movx @dptr,a                             ; 0B26  f0
        movx @dptr,a                             ; 0B27  f0
        movx @dptr,a                             ; 0B28  f0
        movx @dptr,a                             ; 0B29  f0
        movx @dptr,a                             ; 0B2A  f0
        movx @dptr,a                             ; 0B2B  f0
        movx @dptr,a                             ; 0B2C  f0
        movx @dptr,a                             ; 0B2D  f0
        movx @dptr,a                             ; 0B2E  f0
        movx @dptr,a                             ; 0B2F  f0
        dec R3                                   ; 0B30  1b
        sjmp L0B1D                               ; 0B31  80 ea
L0B33:  mov a,R7                                 ; 0B33  ef
        anl a,#0x03                              ; 0B34  54 03
        mov R3,a                                 ; 0B36  fb
L0B37:  mov a,R3                                 ; 0B37  eb
        jnz L0B3D                                ; 0B38  70 03
        ljmp L0B7B                               ; 0B3A  02 0b 7b
L0B3D:  movx @dptr,a                             ; 0B3D  f0
        movx @dptr,a                             ; 0B3E  f0
        movx @dptr,a                             ; 0B3F  f0
        movx @dptr,a                             ; 0B40  f0
        dec R3                                   ; 0B41  1b
        sjmp L0B37                               ; 0B42  80 f3
L0B44:  mov dptr,#IN10DATA                       ; 0B44  90 7f 6a
        mov a,R7                                 ; 0B47  ef
        rrc a                                    ; 0B48  13
        rrc a                                    ; 0B49  13
        anl a,#0x3F                              ; 0B4A  54 3f
        mov R3,a                                 ; 0B4C  fb
L0B4D:  mov a,R3                                 ; 0B4D  eb
        jz L0B6B                                 ; 0B4E  60 1b
        movx @dptr,a                             ; 0B50  f0
        movx @dptr,a                             ; 0B51  f0
        movx @dptr,a                             ; 0B52  f0
        movx @dptr,a                             ; 0B53  f0
        movx @dptr,a                             ; 0B54  f0
        movx @dptr,a                             ; 0B55  f0
        movx @dptr,a                             ; 0B56  f0
        movx @dptr,a                             ; 0B57  f0
        movx @dptr,a                             ; 0B58  f0
        movx @dptr,a                             ; 0B59  f0
        movx @dptr,a                             ; 0B5A  f0
        movx @dptr,a                             ; 0B5B  f0
        movx @dptr,a                             ; 0B5C  f0
        movx @dptr,a                             ; 0B5D  f0
        movx @dptr,a                             ; 0B5E  f0
        movx @dptr,a                             ; 0B5F  f0
        movx @dptr,a                             ; 0B60  f0
        movx @dptr,a                             ; 0B61  f0
        movx @dptr,a                             ; 0B62  f0
        movx @dptr,a                             ; 0B63  f0
        movx @dptr,a                             ; 0B64  f0
        movx @dptr,a                             ; 0B65  f0
        movx @dptr,a                             ; 0B66  f0
        movx @dptr,a                             ; 0B67  f0
        dec R3                                   ; 0B68  1b
        sjmp L0B4D                               ; 0B69  80 e2
L0B6B:  mov a,R7                                 ; 0B6B  ef
        anl a,#0x03                              ; 0B6C  54 03
        mov R3,a                                 ; 0B6E  fb
L0B6F:  mov a,R3                                 ; 0B6F  eb
        jz L0B7B                                 ; 0B70  60 09
        movx @dptr,a                             ; 0B72  f0
        movx @dptr,a                             ; 0B73  f0
        movx @dptr,a                             ; 0B74  f0
        movx @dptr,a                             ; 0B75  f0
        movx @dptr,a                             ; 0B76  f0
        movx @dptr,a                             ; 0B77  f0
        dec R3                                   ; 0B78  1b
        sjmp L0B6F                               ; 0B79  80 f4
L0B7B:  mov a,0x48                               ; 0B7B  e5 48
        jnz L0B93                                ; 0B7D  70 14
        mov dptr,#FPGA_2110                      ; 0B7F  90 21 10
        movx a,@dptr                             ; 0B82  e0
        jnb ACC.3,L0BA7                          ; 0B83  30 e3 21
        mov 0x48,#0x01                           ; 0B86  75 48 01
        clr 0x20.4                               ; 0B89  c2 04
        mov dptr,#FPGA_2015                      ; 0B8B  90 20 15
        mov a,#0x10                              ; 0B8E  74 10
        movx @dptr,a                             ; 0B90  f0
        sjmp L0BA7                               ; 0B91  80 14
L0B93:  mov a,0x48                               ; 0B93  e5 48
        cjne a,#0x01,L0BA7                       ; 0B95  b4 01 0f
        mov dptr,#FPGA_2110                      ; 0B98  90 21 10
        movx a,@dptr                             ; 0B9B  e0
        jnb ACC.3,L0BA7                          ; 0B9C  30 e3 08
        mov 0x48,#0x02                           ; 0B9F  75 48 02
        mov 0x49,#0x00                           ; 0BA2  75 49 00
        setb 0x20.4                              ; 0BA5  d2 04
L0BA7:  mov dptr,#OUT10BCH                       ; 0BA7  90 7f 74
        movx a,@dptr                             ; 0BAA  e0
        mov R6,a                                 ; 0BAB  fe
        mov dptr,#OUT10BCL                       ; 0BAC  90 7f 75
        movx a,@dptr                             ; 0BAF  e0
        mov R5,a                                 ; 0BB0  fd
        mov a,R6                                 ; 0BB1  ee
        mov 0x51,a                               ; 0BB2  f5 51
        mov a,R5                                 ; 0BB4  ed
        mov 0x52,a                               ; 0BB5  f5 52
        mov a,0x28                               ; 0BB7  e5 28
        cjne a,#0x01,L0BD7                       ; 0BB9  b4 01 1b
        mov R7,0x52                              ; 0BBC  af 52
        mov R4,#0x00                             ; 0BBE  7c 00
        mov R5,#0x04                             ; 0BC0  7d 04
        lcall L0D06                              ; 0BC2  12 0d 06
        mov R2,0x05                              ; 0BC5  aa 05
        mov a,R2                                 ; 0BC7  ea
        mov R7,a                                 ; 0BC8  ff
        clr c                                    ; 0BC9  c3
        mov a,0x52                               ; 0BCA  e5 52
        subb a,R7                                ; 0BCC  9f
        mov 0x52,a                               ; 0BCD  f5 52
        mov a,0x51                               ; 0BCF  e5 51
        subb a,#0x00                             ; 0BD1  94 00
        mov 0x51,a                               ; 0BD3  f5 51
        sjmp L0BF2                               ; 0BD5  80 1b
L0BD7:  mov R6,0x51                              ; 0BD7  ae 51
        mov R7,0x52                              ; 0BD9  af 52
        mov R4,#0x00                             ; 0BDB  7c 00
        mov R5,#0x06                             ; 0BDD  7d 06
        lcall L0D06                              ; 0BDF  12 0d 06
        mov R2,0x05                              ; 0BE2  aa 05
        mov a,R2                                 ; 0BE4  ea
        mov R7,a                                 ; 0BE5  ff
        clr c                                    ; 0BE6  c3
        mov a,0x52                               ; 0BE7  e5 52
        subb a,R7                                ; 0BE9  9f
        mov 0x52,a                               ; 0BEA  f5 52
        mov a,0x51                               ; 0BEC  e5 51
        subb a,#0x00                             ; 0BEE  94 00
        mov 0x51,a                               ; 0BF0  f5 51
L0BF2:  mov a,0x52                               ; 0BF2  e5 52
        mov R6,0x51                              ; 0BF4  ae 51
        mov R0,#0x04                             ; 0BF6  78 04
L0BF8:  xch a,R6                                 ; 0BF8  ce
        mov c,ACC.7                              ; 0BF9  a2 e7
        rrc a                                    ; 0BFB  13
        xch a,R6                                 ; 0BFC  ce
        rrc a                                    ; 0BFD  13
        djnz R0,L0BF8                            ; 0BFE  d8 f8
        mov R3,a                                 ; 0C00  fb
        jb 0x20.4,L0C07                          ; 0C01  20 04 03
        ljmp L0C6B                               ; 0C04  02 0c 6b
L0C07:  clr c                                    ; 0C07  c3
        subb a,#0x0A                             ; 0C08  94 0a
        jnc L0C0F                                ; 0C0A  50 03
        ljmp L0C6B                               ; 0C0C  02 0c 6b
L0C0F:  mov dptr,#OUT10DATA                      ; 0C0F  90 7f 62
L0C12:  mov a,R3                                 ; 0C12  eb
        setb c                                   ; 0C13  d3
        subb a,#0x00                             ; 0C14  94 00
        jc L0C2B                                 ; 0C16  40 13
        movx a,@dptr                             ; 0C18  e0
        movx a,@dptr                             ; 0C19  e0
        movx a,@dptr                             ; 0C1A  e0
        movx a,@dptr                             ; 0C1B  e0
        movx a,@dptr                             ; 0C1C  e0
        movx a,@dptr                             ; 0C1D  e0
        movx a,@dptr                             ; 0C1E  e0
        movx a,@dptr                             ; 0C1F  e0
        movx a,@dptr                             ; 0C20  e0
        movx a,@dptr                             ; 0C21  e0
        movx a,@dptr                             ; 0C22  e0
        movx a,@dptr                             ; 0C23  e0
        movx a,@dptr                             ; 0C24  e0
        movx a,@dptr                             ; 0C25  e0
        movx a,@dptr                             ; 0C26  e0
        movx a,@dptr                             ; 0C27  e0
        dec R3                                   ; 0C28  1b
        sjmp L0C12                               ; 0C29  80 e7
L0C2B:  mov a,0x52                               ; 0C2B  e5 52
        anl a,#0x0F                              ; 0C2D  54 0f
        mov R3,a                                 ; 0C2F  fb
        mov dptr,#OUT10DATA                      ; 0C30  90 7f 62
L0C33:  mov a,R3                                 ; 0C33  eb
        setb c                                   ; 0C34  d3
        subb a,#0x00                             ; 0C35  94 00
        jc L0C3D                                 ; 0C37  40 04
        movx a,@dptr                             ; 0C39  e0
        dec R3                                   ; 0C3A  1b
        sjmp L0C33                               ; 0C3B  80 f6
L0C3D:  mov dptr,#FASTXFR                        ; 0C3D  90 7f e2
        mov a,#0x52                              ; 0C40  74 52
        movx @dptr,a                             ; 0C42  f0
        mov dptr,#OUT10DATA                      ; 0C43  90 7f 62
L0C46:  mov a,R2                                 ; 0C46  ea
        setb c                                   ; 0C47  d3
        subb a,#0x00                             ; 0C48  94 00
        jc L0C50                                 ; 0C4A  40 04
        movx a,@dptr                             ; 0C4C  e0
        dec R2                                   ; 0C4D  1a
        sjmp L0C46                               ; 0C4E  80 f6
L0C50:  mov dptr,#FASTXFR                        ; 0C50  90 7f e2
        mov a,#0xD2                              ; 0C53  74 d2
        movx @dptr,a                             ; 0C55  f0
        mov a,0x48                               ; 0C56  e5 48
        cjne a,#0x02,L0C6B                       ; 0C58  b4 02 10
        inc 0x49                                 ; 0C5B  05 49
        mov a,0x49                               ; 0C5D  e5 49
        cjne a,#0x01,L0C6B                       ; 0C5F  b4 01 09
        mov 0x48,#0x00                           ; 0C62  75 48 00
        mov dptr,#FPGA_2015                      ; 0C65  90 20 15
        mov a,#0x10                              ; 0C68  74 10
        movx @dptr,a                             ; 0C6A  f0
L0C6B:  clr IP.4                                 ; 0C6B  c2 bc
        clr IP.6                                 ; 0C6D  c2 be
        mov a,0x46                               ; 0C6F  e5 46
        jnz L0C76                                ; 0C71  70 03
        mov 0x46,#0x0A                           ; 0C73  75 46 0a
L0C76:  anl EXIF,#0xEF                           ; 0C76  53 91 ef
        mov dptr,#USBIRQ                         ; 0C79  90 7f ab
        mov a,#0x02                              ; 0C7C  74 02
        movx @dptr,a                             ; 0C7E  f0
        pop 0x07                                 ; 0C7F  d0 07
        pop 0x06                                 ; 0C81  d0 06
        pop 0x05                                 ; 0C83  d0 05
        pop 0x04                                 ; 0C85  d0 04
        pop 0x03                                 ; 0C87  d0 03
        pop 0x02                                 ; 0C89  d0 02
        pop 0x00                                 ; 0C8B  d0 00
        pop PSW                                  ; 0C8D  d0 d0
        pop DPS                                  ; 0C8F  d0 86
        pop DPL1                                 ; 0C91  d0 84
        pop DPH1                                 ; 0C93  d0 85
        pop DPL                                  ; 0C95  d0 82
        pop DPH                                  ; 0C97  d0 83
        pop B                                    ; 0C99  d0 f0
        pop ACC                                  ; 0C9B  d0 e0
        reti                                     ; 0C9D  32

;---- function L0C9E  (called from 05CF 14BB 181A)
L0C9E:  cjne R3,#0x01,L0CA7                      ; 0C9E  bb 01 06
        mov DPL,R1                               ; 0CA1  89 82
        mov DPH,R2                               ; 0CA3  8a 83
        movx a,@dptr                             ; 0CA5  e0
        ret                                      ; 0CA6  22
L0CA7:  jnc L0CAB                                ; 0CA7  50 02
        mov a,@R1                                ; 0CA9  e7
        ret                                      ; 0CAA  22
L0CAB:  cjne R3,#0xFE,L0CB0                      ; 0CAB  bb fe 02
        movx a,@R1                               ; 0CAE  e3
        ret                                      ; 0CAF  22
L0CB0:  mov DPL,R1                               ; 0CB0  89 82
        mov DPH,R2                               ; 0CB2  8a 83
        clr a                                    ; 0CB4  e4
        movc a,@a+dptr                           ; 0CB5  93
        ret                                      ; 0CB6  22

;---- function L0CB7  (called from 0822 087F 091B 093E 0984 09B4 09C3 0A00 0A18 1459 176C 180B 190C)
L0CB7:  cjne R3,#0x01,L0CC6                      ; 0CB7  bb 01 0c
        mov a,DPL                                ; 0CBA  e5 82
        add a,R1                                 ; 0CBC  29
        mov DPL,a                                ; 0CBD  f5 82
        mov a,DPH                                ; 0CBF  e5 83
        addc a,R2                                ; 0CC1  3a
        mov DPH,a                                ; 0CC2  f5 83
        movx a,@dptr                             ; 0CC4  e0
        ret                                      ; 0CC5  22
L0CC6:  jnc L0CCE                                ; 0CC6  50 06
        mov a,R1                                 ; 0CC8  e9
        add a,DPL                                ; 0CC9  25 82
        mov R0,a                                 ; 0CCB  f8
        mov a,@R0                                ; 0CCC  e6
        ret                                      ; 0CCD  22
L0CCE:  cjne R3,#0xFE,L0CD7                      ; 0CCE  bb fe 06
        mov a,R1                                 ; 0CD1  e9
        add a,DPL                                ; 0CD2  25 82
        mov R0,a                                 ; 0CD4  f8
        movx a,@R0                               ; 0CD5  e2
        ret                                      ; 0CD6  22
L0CD7:  mov a,DPL                                ; 0CD7  e5 82
        add a,R1                                 ; 0CD9  29
        mov DPL,a                                ; 0CDA  f5 82
        mov a,DPH                                ; 0CDC  e5 83
        addc a,R2                                ; 0CDE  3a
        mov DPH,a                                ; 0CDF  f5 83
        clr a                                    ; 0CE1  e4
        movc a,@a+dptr                           ; 0CE2  93
        ret                                      ; 0CE3  22

;---- function L0CE4  (called from 085D 086B 08B7 08D0 08E6 08EE 0907 095E 0977 0998 09A5 09DC 09E4 0A48 1453 147C 148E 14A0 14DE)
L0CE4:  mov R0,a                                 ; 0CE4  f8
        cjne R3,#0x01,L0CF5                      ; 0CE5  bb 01 0d
        mov a,DPL                                ; 0CE8  e5 82
        add a,R1                                 ; 0CEA  29
        mov DPL,a                                ; 0CEB  f5 82
        mov a,DPH                                ; 0CED  e5 83
        addc a,R2                                ; 0CEF  3a
        mov DPH,a                                ; 0CF0  f5 83
        mov a,R0                                 ; 0CF2  e8
        movx @dptr,a                             ; 0CF3  f0
        ret                                      ; 0CF4  22
L0CF5:  jnc L0CFD                                ; 0CF5  50 06
        mov a,R1                                 ; 0CF7  e9
        add a,DPL                                ; 0CF8  25 82
        xch a,R0                                 ; 0CFA  c8
        mov @R0,a                                ; 0CFB  f6
        ret                                      ; 0CFC  22
L0CFD:  cjne R3,#0xFE,L0D05                      ; 0CFD  bb fe 05
        mov a,R1                                 ; 0D00  e9
        add a,DPL                                ; 0D01  25 82
        xch a,R0                                 ; 0D03  c8
        movx @R0,a                               ; 0D04  f2
L0D05:  ret                                      ; 0D05  22

;---- function L0D06  (called from 0BC2 0BDF)
L0D06:  clr PSW.5                                ; 0D06  c2 d5
        mov a,R4                                 ; 0D08  ec
        jnb ACC.7,L0D15                          ; 0D09  30 e7 09
        cpl PSW.5                                ; 0D0C  b2 d5
        clr a                                    ; 0D0E  e4
        clr c                                    ; 0D0F  c3
        subb a,R5                                ; 0D10  9d
        mov R5,a                                 ; 0D11  fd
        clr a                                    ; 0D12  e4
        subb a,R4                                ; 0D13  9c
        mov R4,a                                 ; 0D14  fc
L0D15:  mov a,R6                                 ; 0D15  ee
        jnb ACC.7,L0D2E                          ; 0D16  30 e7 15
        cpl PSW.5                                ; 0D19  b2 d5
        clr a                                    ; 0D1B  e4
        clr c                                    ; 0D1C  c3
        subb a,R7                                ; 0D1D  9f
        mov R7,a                                 ; 0D1E  ff
        clr a                                    ; 0D1F  e4
        subb a,R6                                ; 0D20  9e
        mov R6,a                                 ; 0D21  fe
        lcall L0E6A                              ; 0D22  12 0e 6a
        clr c                                    ; 0D25  c3
        clr a                                    ; 0D26  e4
        subb a,R5                                ; 0D27  9d
        mov R5,a                                 ; 0D28  fd
        clr a                                    ; 0D29  e4
        subb a,R4                                ; 0D2A  9c
        mov R4,a                                 ; 0D2B  fc
        sjmp L0D31                               ; 0D2C  80 03
L0D2E:  lcall L0E6A                              ; 0D2E  12 0e 6a
L0D31:  jnb PSW.5,L0D3B                          ; 0D31  30 d5 07
        clr c                                    ; 0D34  c3
        clr a                                    ; 0D35  e4
        subb a,R7                                ; 0D36  9f
        mov R7,a                                 ; 0D37  ff
        clr a                                    ; 0D38  e4
        subb a,R6                                ; 0D39  9e
        mov R6,a                                 ; 0D3A  fe
L0D3B:  ret                                      ; 0D3B  22

;---- function L0D3C  (called from 177E)
L0D3C:  cjne R3,#0x01,L0D4F                      ; 0D3C  bb 01 10
        mov a,DPL                                ; 0D3F  e5 82
        add a,R1                                 ; 0D41  29
        mov DPL,a                                ; 0D42  f5 82
        mov a,DPH                                ; 0D44  e5 83
        addc a,R2                                ; 0D46  3a
        mov DPH,a                                ; 0D47  f5 83
        movx a,@dptr                             ; 0D49  e0
        mov B,a                                  ; 0D4A  f5 f0
        inc dptr                                 ; 0D4C  a3
        movx a,@dptr                             ; 0D4D  e0
        ret                                      ; 0D4E  22
L0D4F:  jnc L0D5A                                ; 0D4F  50 09
        mov a,R1                                 ; 0D51  e9
        add a,DPL                                ; 0D52  25 82
        mov R0,a                                 ; 0D54  f8
        mov B,@R0                                ; 0D55  86 f0
        inc R0                                   ; 0D57  08
        mov a,@R0                                ; 0D58  e6
        ret                                      ; 0D59  22
L0D5A:  cjne R3,#0xFE,L0D67                      ; 0D5A  bb fe 0a
        mov a,R1                                 ; 0D5D  e9
        add a,DPL                                ; 0D5E  25 82
        mov R0,a                                 ; 0D60  f8
        movx a,@R0                               ; 0D61  e2
        mov B,a                                  ; 0D62  f5 f0
        inc R0                                   ; 0D64  08
        movx a,@R0                               ; 0D65  e2
        ret                                      ; 0D66  22
L0D67:  mov a,DPH                                ; 0D67  e5 83
        add a,R2                                 ; 0D69  2a
        mov DPH,a                                ; 0D6A  f5 83
        mov a,R1                                 ; 0D6C  e9
        movc a,@a+dptr                           ; 0D6D  93
        mov B,a                                  ; 0D6E  f5 f0
        inc dptr                                 ; 0D70  a3
        mov a,R1                                 ; 0D71  e9
        movc a,@a+dptr                           ; 0D72  93
        ret                                      ; 0D73  22

;---- function L0D74  (called from 060F 13F7)
L0D74:  mov a,R3                                 ; 0D74  eb
        subb a,R7                                ; 0D75  9f
        mov B,a                                  ; 0D76  f5 f0
        mov a,R2                                 ; 0D78  ea
        subb a,R6                                ; 0D79  9e
        orl B,a                                  ; 0D7A  42 f0
        mov a,R1                                 ; 0D7C  e9
        subb a,R5                                ; 0D7D  9d
        orl B,a                                  ; 0D7E  42 f0
        mov a,R0                                 ; 0D80  e8
        subb a,R4                                ; 0D81  9c
        orl a,B                                  ; 0D82  45 f0
        ret                                      ; 0D84  22
; ---- data 0D85-0E16 (146 bytes)
        db e7 09 f6 08 df fa 80 46 e7 09 f2 08 df fa 80 3e  ; 0D85 .......F.......>
        db 88 82 8c 83 e7 09 f0 a3 df fa 80 32 e3 09 f6 08  ; 0D95 ...........2....
        db df fa 80 6e e3 09 f2 08 df fa 80 66 88 82 8c 83  ; 0DA5 ...n.......f....
        db e3 09 f0 a3 df fa 80 5a 89 82 8a 83 e0 a3 f6 08  ; 0DB5 .......Z........
        db df fa 80 4e 89 82 8a 83 e0 a3 f2 08 df fa 80 42  ; 0DC5 ...N...........B
        db 80 d2 80 fa 80 c6 80 d4 80 55 80 f2 80 29 80 10  ; 0DD5 .........U...)..
        db 80 a6 80 ea 80 9a 80 a8 80 da 80 e2 80 ca 80 29  ; 0DE5 ...............)
        db 88 84 8c 85 89 82 8a 83 e4 93 a3 05 86 f0 a3 05  ; 0DF5 ................
        db 86 df f5 de f3 80 0b 89 82 8a 83 e4 93 a3 f6 08  ; 0E05 ................
        db df f9                                            ; 0E15 ..
L0E17:  mov a,R4                                 ; 0E17  ec
        mov R2,a                                 ; 0E18  fa
        mov R1,B                                 ; 0E19  a9 f0
        mov a,R5                                 ; 0E1B  ed
        mov R3,a                                 ; 0E1C  fb
        ret                                      ; 0E1D  22
; ---- data 0E1E-0E40 (35 bytes)
        db 88 84 8c 85 89 82 8a 83 e0 a3 05 86 f0 a3 05 86  ; 0E1E ................
        db df f6 de f4 80 e3 89 82 8a 83 e4 93 a3 f2 08 df  ; 0E2E ................
        db f9 80 d6                                         ; 0E3E ...

;---- function L0E41  (called from 0090)
L0E41:  mov B,R0                                 ; 0E41  88 f0
        mov a,R5                                 ; 0E43  ed
        add a,#0x02                              ; 0E44  24 02
        cjne a,#0x04,L0E49                       ; 0E46  b4 04 00
L0E49:  jnc L0E17                                ; 0E49  50 cc
        mov DPL,a                                ; 0E4B  f5 82
        mov a,R3                                 ; 0E4D  eb
        add a,#0x02                              ; 0E4E  24 02
        cjne a,#0x04,L0E53                       ; 0E50  b4 04 00
L0E53:  jnc L0E17                                ; 0E53  50 c2
        rl a                                     ; 0E55  23
        rl a                                     ; 0E56  23
        orl a,DPL                                ; 0E57  45 82
        mov DPL,a                                ; 0E59  f5 82
        mov a,R7                                 ; 0E5B  ef
        orl a,R6                                 ; 0E5C  4e
        jz L0E17                                 ; 0E5D  60 b8
        mov a,R7                                 ; 0E5F  ef
        jz L0E63                                 ; 0E60  60 01
        inc R6                                   ; 0E62  0e
L0E63:  mov a,DPL                                ; 0E63  e5 82
        rl a                                     ; 0E65  23
        mov dptr,#L0DD5/0x0DD5                   ; 0E66  90 0d d5
        jmp @a+dptr                              ; 0E69  73

;---- function L0E6A  (called from 0D22 0D2E)
L0E6A:  cjne R4,#0x00,L0E78                      ; 0E6A  bc 00 0b
        cjne R6,#0x00,L0E99                      ; 0E6D  be 00 29
        mov a,R7                                 ; 0E70  ef
        mov B,R5                                 ; 0E71  8d f0
        div ab                                   ; 0E73  84
        mov R7,a                                 ; 0E74  ff
        mov R5,B                                 ; 0E75  ad f0
        ret                                      ; 0E77  22
L0E78:  clr a                                    ; 0E78  e4
        xch a,R4                                 ; 0E79  cc
        mov R0,a                                 ; 0E7A  f8
        mov B,#0x08                              ; 0E7B  75 f0 08
L0E7E:  mov a,R7                                 ; 0E7E  ef
        add a,R7                                 ; 0E7F  2f
        mov R7,a                                 ; 0E80  ff
        mov a,R6                                 ; 0E81  ee
        rlc a                                    ; 0E82  33
        mov R6,a                                 ; 0E83  fe
        mov a,R4                                 ; 0E84  ec
        rlc a                                    ; 0E85  33
        mov R4,a                                 ; 0E86  fc
        mov a,R6                                 ; 0E87  ee
        subb a,R5                                ; 0E88  9d
        mov a,R4                                 ; 0E89  ec
        subb a,R0                                ; 0E8A  98
        jc L0E92                                 ; 0E8B  40 05
        mov R4,a                                 ; 0E8D  fc
        mov a,R6                                 ; 0E8E  ee
        subb a,R5                                ; 0E8F  9d
        mov R6,a                                 ; 0E90  fe
        inc R7                                   ; 0E91  0f
L0E92:  djnz B,L0E7E                             ; 0E92  d5 f0 e9
        clr a                                    ; 0E95  e4
        xch a,R6                                 ; 0E96  ce
        mov R5,a                                 ; 0E97  fd
        ret                                      ; 0E98  22
L0E99:  mov a,R5                                 ; 0E99  ed
        mov R0,a                                 ; 0E9A  f8
        mov B,a                                  ; 0E9B  f5 f0
        mov a,R6                                 ; 0E9D  ee
        div ab                                   ; 0E9E  84
        jb PSW.2,L0EBE                           ; 0E9F  20 d2 1c
        mov R6,a                                 ; 0EA2  fe
        mov R5,B                                 ; 0EA3  ad f0
        mov B,#0x08                              ; 0EA5  75 f0 08
L0EA8:  mov a,R7                                 ; 0EA8  ef
        add a,R7                                 ; 0EA9  2f
        mov R7,a                                 ; 0EAA  ff
        mov a,R5                                 ; 0EAB  ed
        rlc a                                    ; 0EAC  33
        mov R5,a                                 ; 0EAD  fd
        jc L0EB7                                 ; 0EAE  40 07
        subb a,R0                                ; 0EB0  98
        jnc L0EB9                                ; 0EB1  50 06
        djnz B,L0EA8                             ; 0EB3  d5 f0 f2
        ret                                      ; 0EB6  22
L0EB7:  clr c                                    ; 0EB7  c3
        subb a,R0                                ; 0EB8  98
L0EB9:  mov R5,a                                 ; 0EB9  fd
        inc R7                                   ; 0EBA  0f
        djnz B,L0EA8                             ; 0EBB  d5 f0 ea
L0EBE:  ret                                      ; 0EBE  22
L0EBF:  push ACC                                 ; 0EBF  c0 e0
        push DPH                                 ; 0EC1  c0 83
        push DPL                                 ; 0EC3  c0 82
        push DPH1                                ; 0EC5  c0 85
        push DPL1                                ; 0EC7  c0 84
        push DPS                                 ; 0EC9  c0 86
        mov DPS,#0x00                            ; 0ECB  75 86 00
        push PSW                                 ; 0ECE  c0 d0
        mov PSW,#0x00                            ; 0ED0  75 d0 00
        push 0x07                                ; 0ED3  c0 07
        jnb RI0,L0F0E                            ; 0ED5  30 98 36
        clr RI0                                  ; 0ED8  c2 98
        mov a,0x24                               ; 0EDA  e5 24
        inc a                                    ; 0EDC  04
        anl a,#0x0F                              ; 0EDD  54 0f
        mov R7,a                                 ; 0EDF  ff
        xrl a,0x50                               ; 0EE0  65 50
        jz L0EF3                                 ; 0EE2  60 0f
        mov a,#0x4A                              ; 0EE4  74 4a
        add a,R7                                 ; 0EE6  2f
        mov DPL,a                                ; 0EE7  f5 82
        clr a                                    ; 0EE9  e4
        addc a,#0x1A                             ; 0EEA  34 1a
        mov DPH,a                                ; 0EEC  f5 83
        mov a,SBUF0                              ; 0EEE  e5 99
        movx @dptr,a                             ; 0EF0  f0
        mov 0x24,R7                              ; 0EF1  8f 24
L0EF3:  mov a,#0x4A                              ; 0EF3  74 4a
        add a,R7                                 ; 0EF5  2f
        mov DPL,a                                ; 0EF6  f5 82
        clr a                                    ; 0EF8  e4
        addc a,#0x1A                             ; 0EF9  34 1a
        mov DPH,a                                ; 0EFB  f5 83
        movx a,@dptr                             ; 0EFD  e0
        xrl a,#0xFE                              ; 0EFE  64 fe
        jz L0F0E                                 ; 0F00  60 0c
        mov 0x4C,#0x19                           ; 0F02  75 4c 19
        orl 0x42,#0x01                           ; 0F05  43 42 01
        mov dptr,#FPGA_201F                      ; 0F08  90 20 1f
        mov a,0x42                               ; 0F0B  e5 42
        movx @dptr,a                             ; 0F0D  f0
L0F0E:  jnb TI0,L0F2C                            ; 0F0E  30 99 1b
        clr TI0                                  ; 0F11  c2 99
        mov a,0x22                               ; 0F13  e5 22
        inc a                                    ; 0F15  04
        anl a,#0x0F                              ; 0F16  54 0f
        mov R7,a                                 ; 0F18  ff
        xrl a,0x26                               ; 0F19  65 26
        jz L0F2A                                 ; 0F1B  60 0d
        mov a,#0x6A                              ; 0F1D  74 6a
        add a,R7                                 ; 0F1F  2f
        mov DPL,a                                ; 0F20  f5 82
        clr a                                    ; 0F22  e4
        addc a,#0x1A                             ; 0F23  34 1a
        mov DPH,a                                ; 0F25  f5 83
        movx a,@dptr                             ; 0F27  e0
        mov SBUF0,a                              ; 0F28  f5 99
L0F2A:  mov 0x22,R7                              ; 0F2A  8f 22
L0F2C:  pop 0x07                                 ; 0F2C  d0 07
        pop PSW                                  ; 0F2E  d0 d0
        pop DPS                                  ; 0F30  d0 86
        pop DPL1                                 ; 0F32  d0 84
        pop DPH1                                 ; 0F34  d0 85
        pop DPL                                  ; 0F36  d0 82
        pop DPH                                  ; 0F38  d0 83
        pop ACC                                  ; 0F3A  d0 e0
        reti                                     ; 0F3C  32
L0F3D:  anl EICON,#0xEF                          ; 0F3D  53 d8 ef
        reti                                     ; 0F40  32
; ---- data 0F41-0F45 (5 bytes)
        db 00 00 00 00 00                                   ; 0F41 .....

;---- function L0F46  (called from 143E)
L0F46:  orl 0x43,#0x08                           ; 0F46  43 43 08
        mov dptr,#FPGA_201D                      ; 0F49  90 20 1d
        mov a,0x43                               ; 0F4C  e5 43
        movx @dptr,a                             ; 0F4E  f0
        setb c                                   ; 0F4F  d3
        ret                                      ; 0F50  22
; ---- data 0F51-0F55 (5 bytes)
        db 00 00 00 00 00                                   ; 0F51 .....

;---- function L0F56  (called from 00E4 00E7)
L0F56:  mov a,0x41                               ; 0F56  e5 41
        add a,ACC                                ; 0F58  25 e0
        add a,#0x36                              ; 0F5A  24 36
        mov DPL,a                                ; 0F5C  f5 82
        clr a                                    ; 0F5E  e4
        addc a,#0x1A                             ; 0F5F  34 1a
        mov DPH,a                                ; 0F61  f5 83
        movx a,@dptr                             ; 0F63  e0
        mov R6,a                                 ; 0F64  fe
        inc dptr                                 ; 0F65  a3
        movx a,@dptr                             ; 0F66  e0
        mov R7,a                                 ; 0F67  ff
        mov a,0x41                               ; 0F68  e5 41
        add a,ACC                                ; 0F6A  25 e0
        add a,#0x22                              ; 0F6C  24 22
        mov DPL,a                                ; 0F6E  f5 82
        clr a                                    ; 0F70  e4
        addc a,#0x1A                             ; 0F71  34 1a
        mov DPH,a                                ; 0F73  f5 83
        movx a,@dptr                             ; 0F75  e0
        mov R4,a                                 ; 0F76  fc
        inc dptr                                 ; 0F77  a3
        movx a,@dptr                             ; 0F78  e0
        mov 0x69,R4                              ; 0F79  8c 69
        mov 0x6A,a                               ; 0F7B  f5 6a
        mov a,0x41                               ; 0F7D  e5 41
        add a,ACC                                ; 0F7F  25 e0
        add a,#0x0E                              ; 0F81  24 0e
        mov DPL,a                                ; 0F83  f5 82
        clr a                                    ; 0F85  e4
        addc a,#0x1A                             ; 0F86  34 1a
        mov DPH,a                                ; 0F88  f5 83
        movx a,@dptr                             ; 0F8A  e0
        mov R4,a                                 ; 0F8B  fc
        inc dptr                                 ; 0F8C  a3
        movx a,@dptr                             ; 0F8D  e0
        mov R5,a                                 ; 0F8E  fd
        mov a,0x46                               ; 0F8F  e5 46
        jnz L0F96                                ; 0F91  70 03
        ljmp L1017                               ; 0F93  02 10 17
L0F96:  dec 0x46                                 ; 0F96  15 46
        mov a,R5                                 ; 0F98  ed
        xrl a,R7                                 ; 0F99  6f
        jnz L0F9E                                ; 0F9A  70 02
        mov a,R4                                 ; 0F9C  ec
        xrl a,R6                                 ; 0F9D  6e
L0F9E:  jz L1017                                 ; 0F9E  60 77
        clr c                                    ; 0FA0  c3
        mov a,R5                                 ; 0FA1  ed
        subb a,R7                                ; 0FA2  9f
        mov a,R6                                 ; 0FA3  ee
        xrl a,#0x80                              ; 0FA4  64 80
        mov R0,a                                 ; 0FA6  f8
        mov a,R4                                 ; 0FA7  ec
        xrl a,#0x80                              ; 0FA8  64 80
        subb a,R0                                ; 0FAA  98
        jnc L0FDE                                ; 0FAB  50 31
        mov a,0x41                               ; 0FAD  e5 41
        add a,ACC                                ; 0FAF  25 e0
        add a,#0xAE                              ; 0FB1  24 ae
        mov DPL,a                                ; 0FB3  f5 82
        clr a                                    ; 0FB5  e4
        addc a,#0x1A                             ; 0FB6  34 1a
        mov DPH,a                                ; 0FB8  f5 83
        movx a,@dptr                             ; 0FBA  e0
        mov R2,a                                 ; 0FBB  fa
        inc dptr                                 ; 0FBC  a3
        movx a,@dptr                             ; 0FBD  e0
        add a,R5                                 ; 0FBE  2d
        mov R5,a                                 ; 0FBF  fd
        mov a,R2                                 ; 0FC0  ea
        addc a,R4                                ; 0FC1  3c
        mov R4,a                                 ; 0FC2  fc
        setb c                                   ; 0FC3  d3
        mov a,R5                                 ; 0FC4  ed
        subb a,R7                                ; 0FC5  9f
        mov a,R6                                 ; 0FC6  ee
        xrl a,#0x80                              ; 0FC7  64 80
        mov R0,a                                 ; 0FC9  f8
        mov a,R4                                 ; 0FCA  ec
        xrl a,#0x80                              ; 0FCB  64 80
        subb a,R0                                ; 0FCD  98
        jnc L0FD8                                ; 0FCE  50 08
        clr c                                    ; 0FD0  c3
        mov a,R4                                 ; 0FD1  ec
        xrl a,#0x80                              ; 0FD2  64 80
        subb a,#0x80                             ; 0FD4  94 80
        jnc L1005                                ; 0FD6  50 2d
L0FD8:  mov R4,0x06                              ; 0FD8  ac 06
        mov R5,0x07                              ; 0FDA  ad 07
        sjmp L1005                               ; 0FDC  80 27
L0FDE:  mov a,0x41                               ; 0FDE  e5 41
        add a,ACC                                ; 0FE0  25 e0
        add a,#0xAE                              ; 0FE2  24 ae
        mov DPL,a                                ; 0FE4  f5 82
        clr a                                    ; 0FE6  e4
        addc a,#0x1A                             ; 0FE7  34 1a
        mov DPH,a                                ; 0FE9  f5 83
        movx a,@dptr                             ; 0FEB  e0
        mov R2,a                                 ; 0FEC  fa
        inc dptr                                 ; 0FED  a3
        movx a,@dptr                             ; 0FEE  e0
        add a,R5                                 ; 0FEF  2d
        mov R5,a                                 ; 0FF0  fd
        mov a,R2                                 ; 0FF1  ea
        addc a,R4                                ; 0FF2  3c
        mov R4,a                                 ; 0FF3  fc
        clr c                                    ; 0FF4  c3
        mov a,R5                                 ; 0FF5  ed
        subb a,R7                                ; 0FF6  9f
        mov a,R6                                 ; 0FF7  ee
        xrl a,#0x80                              ; 0FF8  64 80
        mov R0,a                                 ; 0FFA  f8
        mov a,R4                                 ; 0FFB  ec
        xrl a,#0x80                              ; 0FFC  64 80
        subb a,R0                                ; 0FFE  98
        jnc L1005                                ; 0FFF  50 04
        mov R4,0x06                              ; 1001  ac 06
        mov R5,0x07                              ; 1003  ad 07
L1005:  mov a,0x41                               ; 1005  e5 41
        add a,ACC                                ; 1007  25 e0
        add a,#0x0E                              ; 1009  24 0e
        mov DPL,a                                ; 100B  f5 82
        clr a                                    ; 100D  e4
        addc a,#0x1A                             ; 100E  34 1a
        mov DPH,a                                ; 1010  f5 83
        mov a,R4                                 ; 1012  ec
        movx @dptr,a                             ; 1013  f0
        inc dptr                                 ; 1014  a3
        mov a,R5                                 ; 1015  ed
        movx @dptr,a                             ; 1016  f0
L1017:  mov a,0x6A                               ; 1017  e5 6a
        xrl a,R5                                 ; 1019  6d
        jnz L101F                                ; 101A  70 03
        mov a,0x69                               ; 101C  e5 69
        xrl a,R4                                 ; 101E  6c
L101F:  jnz L1024                                ; 101F  70 03
        ljmp L10C4                               ; 1021  02 10 c4
L1024:  mov a,0x41                               ; 1024  e5 41
        add a,ACC                                ; 1026  25 e0
        add a,#0x9A                              ; 1028  24 9a
        mov DPL,a                                ; 102A  f5 82
        clr a                                    ; 102C  e4
        addc a,#0x1A                             ; 102D  34 1a
        mov DPH,a                                ; 102F  f5 83
        movx a,@dptr                             ; 1031  e0
        mov R6,a                                 ; 1032  fe
        inc dptr                                 ; 1033  a3
        movx a,@dptr                             ; 1034  e0
        mov R7,a                                 ; 1035  ff
        clr c                                    ; 1036  c3
        mov a,0x6A                               ; 1037  e5 6a
        subb a,R5                                ; 1039  9d
        mov a,R4                                 ; 103A  ec
        xrl a,#0x80                              ; 103B  64 80
        mov R0,a                                 ; 103D  f8
        mov a,0x69                               ; 103E  e5 69
        xrl a,#0x80                              ; 1040  64 80
        subb a,R0                                ; 1042  98
        jnc L106D                                ; 1043  50 28
        mov a,R7                                 ; 1045  ef
        add a,0x6A                               ; 1046  25 6a
        mov 0x6A,a                               ; 1048  f5 6a
        mov a,R6                                 ; 104A  ee
        addc a,0x69                              ; 104B  35 69
        mov 0x69,a                               ; 104D  f5 69
        setb c                                   ; 104F  d3
        mov a,0x6A                               ; 1050  e5 6a
        subb a,R5                                ; 1052  9d
        mov a,R4                                 ; 1053  ec
        xrl a,#0x80                              ; 1054  64 80
        mov R0,a                                 ; 1056  f8
        mov a,0x69                               ; 1057  e5 69
        xrl a,#0x80                              ; 1059  64 80
        subb a,R0                                ; 105B  98
        jnc L1067                                ; 105C  50 09
        clr c                                    ; 105E  c3
        mov a,0x69                               ; 105F  e5 69
        xrl a,#0x80                              ; 1061  64 80
        subb a,#0x80                             ; 1063  94 80
        jnc L108A                                ; 1065  50 23
L1067:  mov 0x69,R4                              ; 1067  8c 69
        mov 0x6A,R5                              ; 1069  8d 6a
        sjmp L108A                               ; 106B  80 1d
L106D:  mov a,R7                                 ; 106D  ef
        add a,0x6A                               ; 106E  25 6a
        mov 0x6A,a                               ; 1070  f5 6a
        mov a,R6                                 ; 1072  ee
        addc a,0x69                              ; 1073  35 69
        mov 0x69,a                               ; 1075  f5 69
        clr c                                    ; 1077  c3
        mov a,0x6A                               ; 1078  e5 6a
        subb a,R5                                ; 107A  9d
        mov a,R4                                 ; 107B  ec
        xrl a,#0x80                              ; 107C  64 80
        mov R0,a                                 ; 107E  f8
        mov a,0x69                               ; 107F  e5 69
        xrl a,#0x80                              ; 1081  64 80
        subb a,R0                                ; 1083  98
        jnc L108A                                ; 1084  50 04
        mov 0x69,R4                              ; 1086  8c 69
        mov 0x6A,R5                              ; 1088  8d 6a
L108A:  mov a,0x41                               ; 108A  e5 41
        add a,ACC                                ; 108C  25 e0
        add a,#0x22                              ; 108E  24 22
        mov DPL,a                                ; 1090  f5 82
        clr a                                    ; 1092  e4
        addc a,#0x1A                             ; 1093  34 1a
        mov DPH,a                                ; 1095  f5 83
        mov a,0x69                               ; 1097  e5 69
        movx @dptr,a                             ; 1099  f0
        inc dptr                                 ; 109A  a3
        mov a,0x6A                               ; 109B  e5 6a
        movx @dptr,a                             ; 109D  f0
        mov a,0x41                               ; 109E  e5 41
        add a,ACC                                ; 10A0  25 e0
        mov R7,a                                 ; 10A2  ff
L10A3:  mov dptr,#FPGA_2110                      ; 10A3  90 21 10
        movx a,@dptr                             ; 10A6  e0
        jb ACC.5,L10A3                           ; 10A7  20 e5 f9
        mov a,#0x00                              ; 10AA  74 00
        add a,R7                                 ; 10AC  2f
        mov DPL,a                                ; 10AD  f5 82
        clr a                                    ; 10AF  e4
        addc a,#0x20                             ; 10B0  34 20
        mov DPH,a                                ; 10B2  f5 83
        mov a,0x69                               ; 10B4  e5 69
        movx @dptr,a                             ; 10B6  f0
        mov a,#0x01                              ; 10B7  74 01
        add a,R7                                 ; 10B9  2f
        mov DPL,a                                ; 10BA  f5 82
        clr a                                    ; 10BC  e4
        addc a,#0x20                             ; 10BD  34 20
        mov DPH,a                                ; 10BF  f5 83
        mov a,0x6A                               ; 10C1  e5 6a
        movx @dptr,a                             ; 10C3  f0
L10C4:  inc 0x41                                 ; 10C4  05 41
        mov a,0x41                               ; 10C6  e5 41
        cjne a,#0x0A,L10CE                       ; 10C8  b4 0a 03
        clr a                                    ; 10CB  e4
        mov 0x41,a                               ; 10CC  f5 41
L10CE:  ret                                      ; 10CE  22

;---- function L10CF  (called from 13B0)
L10CF:  clr a                                    ; 10CF  e4
        mov 0x3A,a                               ; 10D0  f5 3a
        mov 0x41,a                               ; 10D2  f5 41
        mov 0x46,a                               ; 10D4  f5 46
        mov R7,a                                 ; 10D6  ff
L10D7:  mov a,R7                                 ; 10D7  ef
        add a,ACC                                ; 10D8  25 e0
        add a,#0x36                              ; 10DA  24 36
        mov DPL,a                                ; 10DC  f5 82
        clr a                                    ; 10DE  e4
        addc a,#0x1A                             ; 10DF  34 1a
        mov DPH,a                                ; 10E1  f5 83
        clr a                                    ; 10E3  e4
        movx @dptr,a                             ; 10E4  f0
        inc dptr                                 ; 10E5  a3
        movx @dptr,a                             ; 10E6  f0
        mov a,R7                                 ; 10E7  ef
        add a,ACC                                ; 10E8  25 e0
        add a,#0x0E                              ; 10EA  24 0e
        mov DPL,a                                ; 10EC  f5 82
        clr a                                    ; 10EE  e4
        addc a,#0x1A                             ; 10EF  34 1a
        mov DPH,a                                ; 10F1  f5 83
        clr a                                    ; 10F3  e4
        movx @dptr,a                             ; 10F4  f0
        inc dptr                                 ; 10F5  a3
        movx @dptr,a                             ; 10F6  f0
        mov a,R7                                 ; 10F7  ef
        add a,ACC                                ; 10F8  25 e0
        add a,#0x22                              ; 10FA  24 22
        mov DPL,a                                ; 10FC  f5 82
        clr a                                    ; 10FE  e4
        addc a,#0x1A                             ; 10FF  34 1a
        mov DPH,a                                ; 1101  f5 83
        clr a                                    ; 1103  e4
        movx @dptr,a                             ; 1104  f0
        inc dptr                                 ; 1105  a3
        movx @dptr,a                             ; 1106  f0
        inc R7                                   ; 1107  0f
        cjne R7,#0x0A,L10D7                      ; 1108  bf 0a cc
        clr a                                    ; 110B  e4
        mov 0x28,a                               ; 110C  f5 28
        mov 0x35,a                               ; 110E  f5 35
        mov 0x4B,a                               ; 1110  f5 4b
        mov 0x26,a                               ; 1112  f5 26
        mov 0x22,a                               ; 1114  f5 22
        mov 0x24,a                               ; 1116  f5 24
        mov 0x50,a                               ; 1118  f5 50
        mov 0x27,a                               ; 111A  f5 27
        mov 0x23,a                               ; 111C  f5 23
        mov 0x25,a                               ; 111E  f5 25
        mov 0x21,a                               ; 1120  f5 21
        mov 0x44,a                               ; 1122  f5 44
        mov 0x3D,a                               ; 1124  f5 3d
        mov R7,a                                 ; 1126  ff
        mov R7,#0x05                             ; 1127  7f 05
        mov dptr,#L1A00/0x1A00                   ; 1129  90 1a 00
        clr a                                    ; 112C  e4
L112D:  movx @dptr,a                             ; 112D  f0
        inc dptr                                 ; 112E  a3
        djnz R7,L112D                            ; 112F  df fc
        mov dptr,#OUT07VAL                       ; 1131  90 7f df
        mov a,#0x54                              ; 1134  74 54
        movx @dptr,a                             ; 1136  f0
        mov dptr,#IN07VAL                        ; 1137  90 7f de
        mov a,#0x50                              ; 113A  74 50
        movx @dptr,a                             ; 113C  f0
        mov dptr,#USBPAIR                        ; 113D  90 7f dd
        mov a,#0x18                              ; 1140  74 18
        movx @dptr,a                             ; 1142  f0
        clr a                                    ; 1143  e4
        mov dptr,#OUT2BC                         ; 1144  90 7f c9
        movx @dptr,a                             ; 1147  f0
        mov dptr,#OUT4BC                         ; 1148  90 7f cd
        movx @dptr,a                             ; 114B  f0
        mov dptr,#OUT6BC                         ; 114C  90 7f d1
        movx @dptr,a                             ; 114F  f0
        mov dptr,#OUTISOVAL                      ; 1150  90 7f e1
        mov a,#0x04                              ; 1153  74 04
        movx @dptr,a                             ; 1155  f0
        mov dptr,#INISOVAL                       ; 1156  90 7f e0
        inc a                                    ; 1159  04
        movx @dptr,a                             ; 115A  f0
        clr a                                    ; 115B  e4
        mov dptr,#OUT10ADDR                      ; 115C  90 7f f2
        movx @dptr,a                             ; 115F  f0
        mov dptr,#IN8ADDR                        ; 1160  90 7f f8
        mov a,#0x4C                              ; 1163  74 4c
        movx @dptr,a                             ; 1165  f0
        mov dptr,#IN10ADDR                       ; 1166  90 7f fa
        mov a,#0x98                              ; 1169  74 98
        movx @dptr,a                             ; 116B  f0
        mov RCAP2H,#0xFF                         ; 116C  75 cb ff
        mov RCAP2L,#0xE8                         ; 116F  75 ca e8
        mov T2CON,#0x34                          ; 1172  75 c8 34
        mov TMOD,#0x20                           ; 1175  75 89 20
        mov TH1,#0xFA                            ; 1178  75 8d fa
        mov CKCON,#0x10                          ; 117B  75 8e 10
        setb TR1                                 ; 117E  d2 8e
        mov SCON0,#0x50                          ; 1180  75 98 50
        mov SCON1,#0x50                          ; 1183  75 c0 50
        setb ES0                                 ; 1186  d2 ac
        setb IE.6                                ; 1188  d2 ae
        mov dptr,#USBIEN                         ; 118A  90 7f ae
        mov a,#0x1F                              ; 118D  74 1f
        movx @dptr,a                             ; 118F  f0
        setb 0x20.0                              ; 1190  d2 00
        mov dptr,#BPADDRH                        ; 1192  90 7f b2
        mov a,#0x00                              ; 1195  74 00
        movx @dptr,a                             ; 1197  f0
        inc dptr                                 ; 1198  a3
        mov a,#0x80                              ; 1199  74 80
        movx @dptr,a                             ; 119B  f0
        mov dptr,#USBBAV                         ; 119C  90 7f af
        movx a,@dptr                             ; 119F  e0
        orl a,#0x02                              ; 11A0  44 02
        movx @dptr,a                             ; 11A2  f0
        movx a,@dptr                             ; 11A3  e0
        anl a,#0xFB                              ; 11A4  54 fb
        movx @dptr,a                             ; 11A6  f0
        mov dptr,#FASTXFR                        ; 11A7  90 7f e2
        mov a,#0xD2                              ; 11AA  74 d2
        movx @dptr,a                             ; 11AC  f0
        mov dptr,#PORTACFG                       ; 11AD  90 7f 93
        mov a,#0x30                              ; 11B0  74 30
        movx @dptr,a                             ; 11B2  f0
        mov dptr,#OUTA                           ; 11B3  90 7f 96
        mov a,#0xFF                              ; 11B6  74 ff
        movx @dptr,a                             ; 11B8  f0
        mov dptr,#OEA                            ; 11B9  90 7f 9c
        movx @dptr,a                             ; 11BC  f0
        mov dptr,#PORTBCFG                       ; 11BD  90 7f 94
        mov a,#0x0C                              ; 11C0  74 0c
        movx @dptr,a                             ; 11C2  f0
        clr a                                    ; 11C3  e4
        mov dptr,#OUTB                           ; 11C4  90 7f 97
        movx @dptr,a                             ; 11C7  f0
        mov dptr,#OEB                            ; 11C8  90 7f 9d
        movx @dptr,a                             ; 11CB  f0
        mov dptr,#PORTCCFG                       ; 11CC  90 7f 95
        mov a,#0xC3                              ; 11CF  74 c3
        movx @dptr,a                             ; 11D1  f0
        mov dptr,#OUTC                           ; 11D2  90 7f 98
        mov a,#0xFF                              ; 11D5  74 ff
        movx @dptr,a                             ; 11D7  f0
        mov dptr,#OEC                            ; 11D8  90 7f 9e
        mov a,#0x30                              ; 11DB  74 30
        movx @dptr,a                             ; 11DD  f0
        mov dptr,#OUTA                           ; 11DE  90 7f 96
        mov a,#0xBF                              ; 11E1  74 bf
        movx @dptr,a                             ; 11E3  f0
        mov a,#0xFF                              ; 11E4  74 ff
        movx @dptr,a                             ; 11E6  f0
        mov R7,#0x05                             ; 11E7  7f 05
        mov R6,#0x00                             ; 11E9  7e 00
        lcall L19AA                              ; 11EB  12 19 aa
        ret                                      ; 11EE  22

;---- function L11EF  (called from 00E1)
L11EF:  mov a,0x44                               ; 11EF  e5 44
        jnz L1201                                ; 11F1  70 0e
        mov dptr,#OUT6CS                         ; 11F3  90 7f d0
        movx a,@dptr                             ; 11F6  e0
        jb ACC.1,L1201                           ; 11F7  20 e1 07
        inc dptr                                 ; 11FA  a3
        movx a,@dptr                             ; 11FB  e0
        mov 0x44,a                               ; 11FC  f5 44
        clr a                                    ; 11FE  e4
        mov 0x3D,a                               ; 11FF  f5 3d
L1201:  mov a,0x44                               ; 1201  e5 44
        setb c                                   ; 1203  d3
        subb a,#0x00                             ; 1204  94 00
        jnc L120B                                ; 1206  50 03
        ljmp L12CC                               ; 1208  02 12 cc
L120B:  mov a,#0xC0                              ; 120B  74 c0
        add a,0x3D                               ; 120D  25 3d
        mov DPL,a                                ; 120F  f5 82
        clr a                                    ; 1211  e4
        addc a,#0x7B                             ; 1212  34 7b
        mov DPH,a                                ; 1214  f5 83
        movx a,@dptr                             ; 1216  e0
        mov R4,a                                 ; 1217  fc
        swap a                                   ; 1218  c4
        anl a,#0x0F                              ; 1219  54 0f
        mov R3,a                                 ; 121B  fb
L121C:  mov a,0x44                               ; 121C  e5 44
        clr c                                    ; 121E  c3
        subb a,#0x04                             ; 121F  94 04
        jnc L1226                                ; 1221  50 03
        ljmp L12BE                               ; 1223  02 12 be
L1226:  mov R7,0x03                              ; 1226  af 03
        lcall L18E3                              ; 1228  12 18 e3
        mov a,R7                                 ; 122B  ef
        clr c                                    ; 122C  c3
        subb a,#0x03                             ; 122D  94 03
        jnc L123A                                ; 122F  50 09
        mov a,R3                                 ; 1231  eb
        setb c                                   ; 1232  d3
        subb a,#0x01                             ; 1233  94 01
        jnc L123A                                ; 1235  50 03
        ljmp L12BE                               ; 1237  02 12 be
L123A:  inc 0x3D                                 ; 123A  05 3d
        mov a,#0xC0                              ; 123C  74 c0
        add a,0x3D                               ; 123E  25 3d
        mov DPL,a                                ; 1240  f5 82
        clr a                                    ; 1242  e4
        addc a,#0x7B                             ; 1243  34 7b
        mov DPH,a                                ; 1245  f5 83
        movx a,@dptr                             ; 1247  e0
        mov R6,a                                 ; 1248  fe
        inc 0x3D                                 ; 1249  05 3d
        mov a,#0xC0                              ; 124B  74 c0
        add a,0x3D                               ; 124D  25 3d
        mov DPL,a                                ; 124F  f5 82
        clr a                                    ; 1251  e4
        addc a,#0x7B                             ; 1252  34 7b
        mov DPH,a                                ; 1254  f5 83
        movx a,@dptr                             ; 1256  e0
        mov 0x69,a                               ; 1257  f5 69
        inc 0x3D                                 ; 1259  05 3d
        mov a,#0xC0                              ; 125B  74 c0
        add a,0x3D                               ; 125D  25 3d
        mov DPL,a                                ; 125F  f5 82
        clr a                                    ; 1261  e4
        addc a,#0x7B                             ; 1262  34 7b
        mov DPH,a                                ; 1264  f5 83
        movx a,@dptr                             ; 1266  e0
        mov R2,a                                 ; 1267  fa
        mov a,R3                                 ; 1268  eb
        setb c                                   ; 1269  d3
        subb a,#0x01                             ; 126A  94 01
        jnc L12A2                                ; 126C  50 34
        mov a,R4                                 ; 126E  ec
        anl a,#0x0F                              ; 126F  54 0f
        add a,#0x8A                              ; 1271  24 8a
        mov DPL,a                                ; 1273  f5 82
        clr a                                    ; 1275  e4
        addc a,#0x1A                             ; 1276  34 1a
        mov DPH,a                                ; 1278  f5 83
        movx a,@dptr                             ; 127A  e0
        mov R1,a                                 ; 127B  f9
        setb c                                   ; 127C  d3
        subb a,#0x00                             ; 127D  94 00
        jc L1288                                 ; 127F  40 07
        mov R7,0x03                              ; 1281  af 03
        mov R5,0x06                              ; 1283  ad 06
        lcall L1676                              ; 1285  12 16 76
L1288:  mov a,R1                                 ; 1288  e9
        setb c                                   ; 1289  d3
        subb a,#0x01                             ; 128A  94 01
        jc L1295                                 ; 128C  40 07
        mov R7,0x03                              ; 128E  af 03
        mov R5,0x69                              ; 1290  ad 69
        lcall L1676                              ; 1292  12 16 76
L1295:  mov a,R1                                 ; 1295  e9
        setb c                                   ; 1296  d3
        subb a,#0x02                             ; 1297  94 02
        jc L12A2                                 ; 1299  40 07
        mov R7,0x03                              ; 129B  af 03
        mov R5,0x02                              ; 129D  ad 02
        lcall L1676                              ; 129F  12 16 76
L12A2:  inc 0x3D                                 ; 12A2  05 3d
        mov a,#0xC0                              ; 12A4  74 c0
        add a,0x3D                               ; 12A6  25 3d
        mov DPL,a                                ; 12A8  f5 82
        clr a                                    ; 12AA  e4
        addc a,#0x7B                             ; 12AB  34 7b
        mov DPH,a                                ; 12AD  f5 83
        movx a,@dptr                             ; 12AF  e0
        mov R4,a                                 ; 12B0  fc
        swap a                                   ; 12B1  c4
        anl a,#0x0F                              ; 12B2  54 0f
        mov R3,a                                 ; 12B4  fb
        mov a,#0xFC                              ; 12B5  74 fc
        add a,0x44                               ; 12B7  25 44
        mov 0x44,a                               ; 12B9  f5 44
        ljmp L121C                               ; 12BB  02 12 1c
L12BE:  mov a,0x44                               ; 12BE  e5 44
        clr c                                    ; 12C0  c3
        subb a,#0x04                             ; 12C1  94 04
        jnc L12CC                                ; 12C3  50 07
        clr a                                    ; 12C5  e4
        mov 0x44,a                               ; 12C6  f5 44
        mov dptr,#OUT6BC                         ; 12C8  90 7f d1
        movx @dptr,a                             ; 12CB  f0
L12CC:  ret                                      ; 12CC  22
; ---- data 12CD-139B (207 bytes)
        db 12 01 00 01 00 00 00 40 04 16 01 80 01 00 00 00  ; 12CD .......@........
        db 00 01 09 02 b7 00 01 01 00 40 00 09 04 00 00 05  ; 12DD .........@......
        db ff 00 00 00 07 05 04 02 40 00 00 07 05 84 03 15  ; 12ED ........@.......
        db 00 0a 07 05 06 02 40 00 00 07 05 86 02 40 00 00  ; 12FD ......@......@..
        db 07 05 02 02 40 00 00 09 04 00 01 08 ff 00 00 00  ; 130D ....@...........
        db 07 05 04 02 40 00 00 07 05 84 03 15 00 0a 07 05  ; 131D ....@...........
        db 06 02 40 00 00 07 05 86 02 40 00 00 07 05 02 02  ; 132D ..@......@......
        db 40 00 00 07 05 88 01 c8 00 01 07 05 8a 01 c8 00  ; 133D @...............
        db 01 07 05 0a 01 c8 00 01 09 04 00 02 08 ff 00 00  ; 134D ................
        db 00 07 05 04 02 40 00 00 07 05 84 03 15 00 0a 07  ; 135D .....@..........
        db 05 06 02 40 00 00 07 05 86 02 40 00 00 07 05 02  ; 136D ...@......@.....
        db 02 40 00 00 07 05 88 01 2c 01 01 07 05 8a 01 2c  ; 137D .@......,......,
        db 01 01 07 05 0a 01 2c 01 01 04 03 09 04 00 00     ; 138D ......,........
L139C:  mov 0x56,#0x00                           ; 139C  75 56 00
        mov 0x55,#0x00                           ; 139F  75 55 00
        mov 0x54,#0x00                           ; 13A2  75 54 00
        mov 0x53,#0x00                           ; 13A5  75 53 00
        clr 0x20.3                               ; 13A8  c2 03
        clr 0x20.0                               ; 13AA  c2 00
        clr 0x20.2                               ; 13AC  c2 02
        clr 0x20.1                               ; 13AE  c2 01
        lcall L10CF                              ; 13B0  12 10 cf
        setb EUSB                                ; 13B3  d2 e8
        orl EICON,#0x20                          ; 13B5  43 d8 20
        mov dptr,#PORTCCFG                       ; 13B8  90 7f 95
        movx a,@dptr                             ; 13BB  e0
        orl a,#0xC0                              ; 13BC  44 c0
        movx @dptr,a                             ; 13BE  f0
        mov dptr,#USBBAV                         ; 13BF  90 7f af
        movx a,@dptr                             ; 13C2  e0
        orl a,#0x01                              ; 13C3  44 01
        movx @dptr,a                             ; 13C5  f0
        mov dptr,#USBIEN                         ; 13C6  90 7f ae
        movx a,@dptr                             ; 13C9  e0
        orl a,#0x1D                              ; 13CA  44 1d
        movx @dptr,a                             ; 13CC  f0
        setb EA                                  ; 13CD  d2 af
L13CF:  jb 0x20.1,L141C                          ; 13CF  20 01 4a
        jb 0x20.1,L13DA                          ; 13D2  20 01 05
        setb 0x20.5                              ; 13D5  d2 05
        lcall L16DB                              ; 13D7  12 16 db
L13DA:  mov 0x56,#0x00                           ; 13DA  75 56 00
        mov 0x55,#0x00                           ; 13DD  75 55 00
        mov 0x54,#0x00                           ; 13E0  75 54 00
        mov 0x53,#0x00                           ; 13E3  75 53 00
L13E6:  mov R7,#0x2A                             ; 13E6  7f 2a
        mov R6,#0x0C                             ; 13E8  7e 0c
        mov R5,#0x03                             ; 13EA  7d 03
        mov R4,#0x00                             ; 13EC  7c 00
        mov R3,0x56                              ; 13EE  ab 56
        mov R2,0x55                              ; 13F0  aa 55
        mov R1,0x54                              ; 13F2  a9 54
        mov R0,0x53                              ; 13F4  a8 53
        clr c                                    ; 13F6  c3
        lcall L0D74                              ; 13F7  12 0d 74
        jnc L13CF                                ; 13FA  50 d3
        jb 0x20.1,L13CF                          ; 13FC  20 01 d0
        mov R2,#0x00                             ; 13FF  7a 00
        mov R1,#0x00                             ; 1401  79 00
        mov R0,#0x00                             ; 1403  78 00
        mov a,0x56                               ; 1405  e5 56
        add a,#0x01                              ; 1407  24 01
        mov 0x56,a                               ; 1409  f5 56
        mov a,R2                                 ; 140B  ea
        addc a,0x55                              ; 140C  35 55
        mov 0x55,a                               ; 140E  f5 55
        mov a,R1                                 ; 1410  e9
        addc a,0x54                              ; 1411  35 54
        mov 0x54,a                               ; 1413  f5 54
        mov a,R0                                 ; 1415  e8
        addc a,0x53                              ; 1416  35 53
        mov 0x53,a                               ; 1418  f5 53
        sjmp L13E6                               ; 141A  80 ca
L141C:  jnb 0x20.1,L1424                         ; 141C  30 01 05
        lcall L0530                              ; 141F  12 05 30
        clr 0x20.1                               ; 1422  c2 01
L1424:  jnb 0x20.3,L1441                         ; 1424  30 03 1a
        lcall L19C1                              ; 1427  12 19 c1
        jnc L1441                                ; 142A  50 15
        clr 0x20.3                               ; 142C  c2 03
L142E:  lcall L1954                              ; 142E  12 19 54
        jb 0x20.0,L143B                          ; 1431  20 00 07
        mov dptr,#USBCS                          ; 1434  90 7f d6
        movx a,@dptr                             ; 1437  e0
        jb ACC.7,L142E                           ; 1438  20 e7 f3
L143B:  lcall L1990                              ; 143B  12 19 90
        lcall L0F46                              ; 143E  12 0f 46
L1441:  lcall L0080                              ; 1441  12 00 80
        sjmp L141C                               ; 1444  80 d6
; ---- data 1446-1446 (1 bytes)
        db 22                                               ; 1446 "

;---- function L1447  (called from 0850 08C3 08FA 096A 0A3B)
L1447:  mov 0x72,R3                              ; 1447  8b 72
        mov 0x73,R2                              ; 1449  8a 73
        mov 0x74,R1                              ; 144B  89 74
        mov R4,0x05                              ; 144D  ac 05
        mov dptr,#L0002/0x0002                   ; 144F  90 00 02
        mov a,R4                                 ; 1452  ec
        lcall L0CE4                              ; 1453  12 0c e4
        mov dptr,#L0002/0x0002                   ; 1456  90 00 02
        lcall L0CB7                              ; 1459  12 0c b7
        mov R7,a                                 ; 145C  ff
        swap a                                   ; 145D  c4
        anl a,#0x0F                              ; 145E  54 0f
        add a,#0xF8                              ; 1460  24 f8
        add a,#0xFC                              ; 1462  24 fc
        jnc L1472                                ; 1464  50 0c
        jz L1484                                 ; 1466  60 1c
        dec a                                    ; 1468  14
        jz L1484                                 ; 1469  60 19
        add a,#0xFE                              ; 146B  24 fe
        jz L1496                                 ; 146D  60 27
        inc a                                    ; 146F  04
        jnz L14EB                                ; 1470  70 79
L1472:  mov R3,0x72                              ; 1472  ab 72
        mov R2,0x73                              ; 1474  aa 73
        mov R1,0x74                              ; 1476  a9 74
        mov dptr,#L0004/0x0004                   ; 1478  90 00 04
        mov a,R4                                 ; 147B  ec
        lcall L0CE4                              ; 147C  12 0c e4
        mov R5,#0x02                             ; 147F  7d 02
        mov R7,0x05                              ; 1481  af 05
        ret                                      ; 1483  22
L1484:  mov R3,0x72                              ; 1484  ab 72
        mov R2,0x73                              ; 1486  aa 73
        mov R1,0x74                              ; 1488  a9 74
        mov dptr,#L0004/0x0004                   ; 148A  90 00 04
        mov a,R4                                 ; 148D  ec
        lcall L0CE4                              ; 148E  12 0c e4
        mov R5,#0x01                             ; 1491  7d 01
        mov R7,0x05                              ; 1493  af 05
        ret                                      ; 1495  22
L1496:  mov R3,0x72                              ; 1496  ab 72
        mov R2,0x73                              ; 1498  aa 73
        mov R1,0x74                              ; 149A  a9 74
        mov dptr,#L0004/0x0004                   ; 149C  90 00 04
        clr a                                    ; 149F  e4
        lcall L0CE4                              ; 14A0  12 0c e4
        mov a,R4                                 ; 14A3  ec
        xrl a,#0xF1                              ; 14A4  64 f1
        jz L14AB                                 ; 14A6  60 03
        cjne R4,#0xF3,L14B0                      ; 14A8  bc f3 05
L14AB:  mov R5,#0x01                             ; 14AB  7d 01
        mov R7,0x05                              ; 14AD  af 05
        ret                                      ; 14AF  22
L14B0:  cjne R4,#0xF2,L14B8                      ; 14B0  bc f2 05
        mov R5,#0x02                             ; 14B3  7d 02
        mov R7,0x05                              ; 14B5  af 05
        ret                                      ; 14B7  22
L14B8:  cjne R4,#0xF6,L14D0                      ; 14B8  bc f6 15
        lcall L0C9E                              ; 14BB  12 0c 9e
        mov R7,a                                 ; 14BE  ff
        mov R5,#0x05                             ; 14BF  7d 05
        mov R3,0x04                              ; 14C1  ab 04
        clr a                                    ; 14C3  e4
        mov 0x78,a                               ; 14C4  f5 78
        mov 0x79,a                               ; 14C6  f5 79
        lcall L17A7                              ; 14C8  12 17 a7
        mov R5,#0x00                             ; 14CB  7d 00
        mov R7,0x05                              ; 14CD  af 05
        ret                                      ; 14CF  22
L14D0:  cjne R4,#0xF0,L14E6                      ; 14D0  bc f0 13
        mov R3,0x72                              ; 14D3  ab 72
        mov R2,0x73                              ; 14D5  aa 73
        mov R1,0x74                              ; 14D7  a9 74
        mov dptr,#L0005/0x0005                   ; 14D9  90 00 05
        mov a,#0x01                              ; 14DC  74 01
        lcall L0CE4                              ; 14DE  12 0c e4
        mov R5,#0x04                             ; 14E1  7d 04
        mov R7,0x05                              ; 14E3  af 05
        ret                                      ; 14E5  22
L14E6:  mov R5,#0x00                             ; 14E6  7d 00
        mov R7,0x05                              ; 14E8  af 05
        ret                                      ; 14EA  22
L14EB:  mov R5,#0x00                             ; 14EB  7d 00
        mov R7,0x05                              ; 14ED  af 05
        ret                                      ; 14EF  22
L14F0:  mov R0,#0x7F                             ; 14F0  78 7f
        clr a                                    ; 14F2  e4
L14F3:  mov @R0,a                                ; 14F3  f6
        djnz R0,L14F3                            ; 14F4  d8 fd
        mov SP,#0x79                             ; 14F6  75 81 79
        ljmp L1537                               ; 14F9  02 15 37
L14FC:  ljmp L139C                               ; 14FC  02 13 9c
L14FF:  clr a                                    ; 14FF  e4
        movc a,@a+dptr                           ; 1500  93
        inc dptr                                 ; 1501  a3
        mov R0,a                                 ; 1502  f8
L1503:  clr a                                    ; 1503  e4
        movc a,@a+dptr                           ; 1504  93
        inc dptr                                 ; 1505  a3
        jc L150B                                 ; 1506  40 03
        mov @R0,a                                ; 1508  f6
        sjmp L150C                               ; 1509  80 01
L150B:  movx @R0,a                               ; 150B  f2
L150C:  inc R0                                   ; 150C  08
        djnz R7,L1503                            ; 150D  df f4
        sjmp L153A                               ; 150F  80 29
L1511:  clr a                                    ; 1511  e4
        movc a,@a+dptr                           ; 1512  93
        inc dptr                                 ; 1513  a3
        mov R0,a                                 ; 1514  f8
        anl a,#0x07                              ; 1515  54 07
        add a,#0x0C                              ; 1517  24 0c
        xch a,R0                                 ; 1519  c8
        clr c                                    ; 151A  c3
        rlc a                                    ; 151B  33
        swap a                                   ; 151C  c4
        anl a,#0x0F                              ; 151D  54 0f
        orl a,#0x20                              ; 151F  44 20
        xch a,R0                                 ; 1521  c8
        movc a,@a+pc                             ; 1522  83
        jc L1529                                 ; 1523  40 04
        cpl a                                    ; 1525  f4
        anl a,@R0                                ; 1526  56
        sjmp L152A                               ; 1527  80 01
L1529:  orl a,@R0                                ; 1529  46
L152A:  mov @R0,a                                ; 152A  f6
        djnz R7,L1511                            ; 152B  df e4
        sjmp L153A                               ; 152D  80 0b
; ---- data 152F-1536 (8 bytes)
        db 01 02 04 08 10 20 40 80                          ; 152F ..... @.
L1537:  mov dptr,#L15FA/0x15FA                   ; 1537  90 15 fa
L153A:  clr a                                    ; 153A  e4
        mov R6,#0x01                             ; 153B  7e 01
        movc a,@a+dptr                           ; 153D  93
        jz L14FC                                 ; 153E  60 bc
        inc dptr                                 ; 1540  a3
        mov R7,a                                 ; 1541  ff
        anl a,#0x3F                              ; 1542  54 3f
        jnb ACC.5,L1550                          ; 1544  30 e5 09
        anl a,#0x1F                              ; 1547  54 1f
        mov R6,a                                 ; 1549  fe
        clr a                                    ; 154A  e4
        movc a,@a+dptr                           ; 154B  93
        inc dptr                                 ; 154C  a3
        jz L1550                                 ; 154D  60 01
        inc R6                                   ; 154F  0e
L1550:  xch a,R7                                 ; 1550  cf
        anl a,#0xC0                              ; 1551  54 c0
        add a,ACC                                ; 1553  25 e0
        jz L14FF                                 ; 1555  60 a8
        jc L1511                                 ; 1557  40 b8
        clr a                                    ; 1559  e4
        movc a,@a+dptr                           ; 155A  93
        inc dptr                                 ; 155B  a3
        mov R2,a                                 ; 155C  fa
        clr a                                    ; 155D  e4
        movc a,@a+dptr                           ; 155E  93
        inc dptr                                 ; 155F  a3
        mov R0,a                                 ; 1560  f8
L1561:  clr a                                    ; 1561  e4
        movc a,@a+dptr                           ; 1562  93
        inc dptr                                 ; 1563  a3
        xch a,R0                                 ; 1564  c8
        xch a,DPL                                ; 1565  c5 82
        xch a,R0                                 ; 1567  c8
        xch a,R2                                 ; 1568  ca
        xch a,DPH                                ; 1569  c5 83
        xch a,R2                                 ; 156B  ca
        movx @dptr,a                             ; 156C  f0
        inc dptr                                 ; 156D  a3
        xch a,R0                                 ; 156E  c8
        xch a,DPL                                ; 156F  c5 82
        xch a,R0                                 ; 1571  c8
        xch a,R2                                 ; 1572  ca
        xch a,DPH                                ; 1573  c5 83
        xch a,R2                                 ; 1575  ca
        djnz R7,L1561                            ; 1576  df e9
        djnz R6,L1561                            ; 1578  de e7
        sjmp L153A                               ; 157A  80 be
L157C:  push ACC                                 ; 157C  c0 e0
        push DPH                                 ; 157E  c0 83
        push DPL                                 ; 1580  c0 82
        push DPH1                                ; 1582  c0 85
        push DPL1                                ; 1584  c0 84
        push DPS                                 ; 1586  c0 86
        mov DPS,#0x00                            ; 1588  75 86 00
        push PSW                                 ; 158B  c0 d0
        mov PSW,#0x00                            ; 158D  75 d0 00
        push 0x07                                ; 1590  c0 07
        jnb RI1,L15CB                            ; 1592  30 c0 36
        clr RI1                                  ; 1595  c2 c0
        mov a,0x25                               ; 1597  e5 25
        inc a                                    ; 1599  04
        anl a,#0x0F                              ; 159A  54 0f
        mov R7,a                                 ; 159C  ff
        xrl a,0x21                               ; 159D  65 21
        jz L15B0                                 ; 159F  60 0f
        mov a,#0x5A                              ; 15A1  74 5a
        add a,R7                                 ; 15A3  2f
        mov DPL,a                                ; 15A4  f5 82
        clr a                                    ; 15A6  e4
        addc a,#0x1A                             ; 15A7  34 1a
        mov DPH,a                                ; 15A9  f5 83
        mov a,SBUF1                              ; 15AB  e5 c1
        movx @dptr,a                             ; 15AD  f0
        mov 0x25,R7                              ; 15AE  8f 25
L15B0:  mov a,#0x5A                              ; 15B0  74 5a
        add a,R7                                 ; 15B2  2f
        mov DPL,a                                ; 15B3  f5 82
        clr a                                    ; 15B5  e4
        addc a,#0x1A                             ; 15B6  34 1a
        mov DPH,a                                ; 15B8  f5 83
        movx a,@dptr                             ; 15BA  e0
        xrl a,#0xFE                              ; 15BB  64 fe
        jz L15CB                                 ; 15BD  60 0c
        mov 0x4D,#0x19                           ; 15BF  75 4d 19
        orl 0x42,#0x02                           ; 15C2  43 42 02
        mov dptr,#FPGA_201F                      ; 15C5  90 20 1f
        mov a,0x42                               ; 15C8  e5 42
        movx @dptr,a                             ; 15CA  f0
L15CB:  jnb TI1,L15E9                            ; 15CB  30 c1 1b
        clr TI1                                  ; 15CE  c2 c1
        mov a,0x23                               ; 15D0  e5 23
        inc a                                    ; 15D2  04
        anl a,#0x0F                              ; 15D3  54 0f
        mov R7,a                                 ; 15D5  ff
        xrl a,0x27                               ; 15D6  65 27
        jz L15E7                                 ; 15D8  60 0d
        mov a,#0x7A                              ; 15DA  74 7a
        add a,R7                                 ; 15DC  2f
        mov DPL,a                                ; 15DD  f5 82
        clr a                                    ; 15DF  e4
        addc a,#0x1A                             ; 15E0  34 1a
        mov DPH,a                                ; 15E2  f5 83
        movx a,@dptr                             ; 15E4  e0
        mov SBUF1,a                              ; 15E5  f5 c1
L15E7:  mov 0x23,R7                              ; 15E7  8f 23
L15E9:  pop 0x07                                 ; 15E9  d0 07
        pop PSW                                  ; 15EB  d0 d0
        pop DPS                                  ; 15ED  d0 86
        pop DPL1                                 ; 15EF  d0 84
        pop DPH1                                 ; 15F1  d0 85
        pop DPL                                  ; 15F3  d0 82
        pop DPH                                  ; 15F5  d0 83
        pop ACC                                  ; 15F7  d0 e0
        reti                                     ; 15F9  32
; ---- data 15FA-1675 (124 bytes)
        db 01 26 00 01 22 00 01 24 00 01 50 00 01 27 00 01  ; 15FA .&.."..$..P..'..
        db 23 00 01 25 00 01 21 00 01 43 00 01 3e 00 01 47  ; 160A #..%..!..C..>..G
        db 00 01 3b 00 01 42 00 01 4c 00 01 4d 00 01 4e 00  ; 161A ..;..B..L..M..N.
        db 01 4f 00 50 1a 8a 00 00 02 03 03 01 02 03 03 03  ; 162A .O.P............
        db 03 03 02 02 03 01 0c 29 00 00 00 00 00 00 01 00  ; 163A .......)........
        db 00 00 00 00 01 4b 00 01 4a 00 01 3c 00 01 36 00  ; 164A .....K..J..<..6.
        db 01 37 00 02 38 00 00 49 1a 05 00 00 00 00 00 00  ; 165A .7..8..I........
        db 00 00 00 01 48 00 c1 04 01 49 01 00              ; 166A ....H....I..

;---- function L1676  (called from 1285 1292 129F)
L1676:  mov a,R7                                 ; 1676  ef
        jnz L16AA                                ; 1677  70 31
        mov a,0x26                               ; 1679  e5 26
        inc a                                    ; 167B  04
        anl a,#0x0F                              ; 167C  54 0f
        mov R6,a                                 ; 167E  fe
        xrl a,0x22                               ; 167F  65 22
        jz L16DA                                 ; 1681  60 57
        mov a,#0x6A                              ; 1683  74 6a
        add a,0x26                               ; 1685  25 26
        mov DPL,a                                ; 1687  f5 82
        clr a                                    ; 1689  e4
        addc a,#0x1A                             ; 168A  34 1a
        mov DPH,a                                ; 168C  f5 83
        mov a,R5                                 ; 168E  ed
        movx @dptr,a                             ; 168F  f0
        clr ES0                                  ; 1690  c2 ac
        mov a,0x22                               ; 1692  e5 22
        cjne a,0x26,L1699                        ; 1694  b5 26 02
        mov SBUF0,R5                             ; 1697  8d 99
L1699:  mov 0x26,R6                              ; 1699  8e 26
        setb ES0                                 ; 169B  d2 ac
        mov 0x4E,#0x19                           ; 169D  75 4e 19
        orl 0x42,#0x04                           ; 16A0  43 42 04
        mov dptr,#FPGA_201F                      ; 16A3  90 20 1f
        mov a,0x42                               ; 16A6  e5 42
        movx @dptr,a                             ; 16A8  f0
        ret                                      ; 16A9  22
L16AA:  mov a,0x27                               ; 16AA  e5 27
        inc a                                    ; 16AC  04
        anl a,#0x0F                              ; 16AD  54 0f
        mov R6,a                                 ; 16AF  fe
        xrl a,0x23                               ; 16B0  65 23
        jz L16DA                                 ; 16B2  60 26
        mov a,#0x7A                              ; 16B4  74 7a
        add a,0x27                               ; 16B6  25 27
        mov DPL,a                                ; 16B8  f5 82
        clr a                                    ; 16BA  e4
        addc a,#0x1A                             ; 16BB  34 1a
        mov DPH,a                                ; 16BD  f5 83
        mov a,R5                                 ; 16BF  ed
        movx @dptr,a                             ; 16C0  f0
        clr IE.6                                 ; 16C1  c2 ae
        mov a,0x23                               ; 16C3  e5 23
        cjne a,0x27,L16CA                        ; 16C5  b5 27 02
        mov SBUF1,R5                             ; 16C8  8d c1
L16CA:  mov 0x27,R6                              ; 16CA  8e 27
        setb IE.6                                ; 16CC  d2 ae
        mov 0x4F,#0x19                           ; 16CE  75 4f 19
        orl 0x42,#0x08                           ; 16D1  43 42 08
        mov dptr,#FPGA_201F                      ; 16D4  90 20 1f
        mov a,0x42                               ; 16D7  e5 42
        movx @dptr,a                             ; 16D9  f0
L16DA:  ret                                      ; 16DA  22

;---- function L16DB  (called from 13D7)
L16DB:  mov dptr,#USBCS                          ; 16DB  90 7f d6
        movx a,@dptr                             ; 16DE  e0
        anl a,#0xFB                              ; 16DF  54 fb
        movx @dptr,a                             ; 16E1  f0
        movx a,@dptr                             ; 16E2  e0
        orl a,#0x08                              ; 16E3  44 08
        movx @dptr,a                             ; 16E5  f0
        jnb 0x20.5,L16ED                         ; 16E6  30 05 04
        movx a,@dptr                             ; 16E9  e0
        orl a,#0x02                              ; 16EA  44 02
        movx @dptr,a                             ; 16EC  f0
L16ED:  mov R7,#0xDC                             ; 16ED  7f dc
        mov R6,#0x05                             ; 16EF  7e 05
        lcall L19AA                              ; 16F1  12 19 aa
        mov dptr,#USBCS                          ; 16F4  90 7f d6
        movx a,@dptr                             ; 16F7  e0
        anl a,#0xF7                              ; 16F8  54 f7
        movx @dptr,a                             ; 16FA  f0
        movx a,@dptr                             ; 16FB  e0
        orl a,#0x04                              ; 16FC  44 04
        movx @dptr,a                             ; 16FE  f0
        ret                                      ; 16FF  22
L1700:  ljmp L1895                               ; 1700  02 18 95
; ---- data 1703-1703 (1 bytes)
        db 00                                               ; 1703 .
        ljmp L0A4C                               ; 1704  02 0a 4c
; ---- data 1707-1707 (1 bytes)
        db 00                                               ; 1707 .
        ljmp L186B                               ; 1708  02 18 6b
; ---- data 170B-170B (1 bytes)
        db 00                                               ; 170B .
        ljmp L18BC                               ; 170C  02 18 bc
; ---- data 170F-170F (1 bytes)
        db 00                                               ; 170F .
        ljmp L192F                               ; 1710  02 19 2f
; ---- data 1713-1713 (1 bytes)
        db 00                                               ; 1713 .
        ljmp L1A00                               ; 1714  02 1a 00
; ---- data 1717-1717 (1 bytes)
        db 00                                               ; 1717 .
        ljmp L1A01                               ; 1718  02 1a 01
; ---- data 171B-171B (1 bytes)
        db 00                                               ; 171B .
        ljmp L1A02                               ; 171C  02 1a 02
; ---- data 171F-171F (1 bytes)
        db 00                                               ; 171F .
        ljmp L1A03                               ; 1720  02 1a 03
; ---- data 1723-1723 (1 bytes)
        db 00                                               ; 1723 .
        ljmp L1A04                               ; 1724  02 1a 04
; ---- data 1727-1727 (1 bytes)
        db 00                                               ; 1727 .
        ljmp L1A05                               ; 1728  02 1a 05
; ---- data 172B-172B (1 bytes)
        db 00                                               ; 172B .
        ljmp L1A06                               ; 172C  02 1a 06
; ---- data 172F-172F (1 bytes)
        db 00                                               ; 172F .
        ljmp L1A07                               ; 1730  02 1a 07
; ---- data 1733-1733 (1 bytes)
        db 00                                               ; 1733 .
        ljmp L1A08                               ; 1734  02 1a 08
; ---- data 1737-1737 (1 bytes)
        db 00                                               ; 1737 .
        ljmp L1A09                               ; 1738  02 1a 09
; ---- data 173B-173B (1 bytes)
        db 00                                               ; 173B .
        ljmp L1A0A                               ; 173C  02 1a 0a
; ---- data 173F-173F (1 bytes)
        db 00                                               ; 173F .
        ljmp L1A0B                               ; 1740  02 1a 0b
; ---- data 1743-1743 (1 bytes)
        db 00                                               ; 1743 .
        ljmp L1A0C                               ; 1744  02 1a 0c
; ---- data 1747-1747 (1 bytes)
        db 00                                               ; 1747 .
        ljmp L1A0D                               ; 1748  02 1a 0d
; ---- data 174B-174B (1 bytes)
        db 00                                               ; 174B .
        ljmp L1A0E                               ; 174C  02 1a 0e
; ---- data 174F-174F (1 bytes)
        db 00                                               ; 174F .
        ljmp L1A0F                               ; 1750  02 1a 0f
; ---- data 1753-1753 (1 bytes)
        db 00                                               ; 1753 .
        ljmp L1A10                               ; 1754  02 1a 10
; ---- data 1757-1757 (1 bytes)
        db 00                                               ; 1757 .

;---- function L1758  (called from 058C)
L1758:  clr a                                    ; 1758  e4
        mov R6,a                                 ; 1759  fe
        mov 0x64,#0xFF                           ; 175A  75 64 ff
        mov 0x65,#0x12                           ; 175D  75 65 12
        mov 0x66,#0xDF                           ; 1760  75 66 df
L1763:  mov R3,0x64                              ; 1763  ab 64
        mov R2,0x65                              ; 1765  aa 65
        mov R1,0x66                              ; 1767  a9 66
        mov dptr,#L0001/0x0001                   ; 1769  90 00 01
        lcall L0CB7                              ; 176C  12 0c b7
        xrl a,#0x02                              ; 176F  64 02
        jnz L17A0                                ; 1771  70 2d
        mov R5,0x06                              ; 1773  ad 06
        inc R6                                   ; 1775  0e
        mov a,R5                                 ; 1776  ed
        cjne a,0x07,L177B                        ; 1777  b5 07 01
        ret                                      ; 177A  22
L177B:  mov dptr,#L0002/0x0002                   ; 177B  90 00 02
        lcall L0D3C                              ; 177E  12 0d 3c
        mov 0x62,B                               ; 1781  85 f0 62
        mov 0x63,a                               ; 1784  f5 63
        xrl 0x62,a                               ; 1786  62 62
        mov a,0x62                               ; 1788  e5 62
        xrl 0x63,a                               ; 178A  62 63
        mov a,0x63                               ; 178C  e5 63
        xrl 0x62,a                               ; 178E  62 62
        add a,R1                                 ; 1790  29
        mov R5,a                                 ; 1791  fd
        mov a,0x62                               ; 1792  e5 62
        addc a,R2                                ; 1794  3a
        mov R1,0x05                              ; 1795  a9 05
        mov 0x64,#0xFF                           ; 1797  75 64 ff
        mov 0x65,a                               ; 179A  f5 65
        mov 0x66,R1                              ; 179C  89 66
        sjmp L1763                               ; 179E  80 c3
L17A0:  mov R3,#0x00                             ; 17A0  7b 00
        mov R2,#0x00                             ; 17A2  7a 00
        mov R1,#0x00                             ; 17A4  79 00
        ret                                      ; 17A6  22

;---- function L17A7  (called from 0809 08A1 0948 09CD 0A30 14C8)
L17A7:  mov a,R7                                 ; 17A7  ef
        swap a                                   ; 17A8  c4
        anl a,#0xF0                              ; 17A9  54 f0
        mov R7,a                                 ; 17AB  ff
        mov a,R5                                 ; 17AC  ed
        anl a,#0x0F                              ; 17AD  54 0f
        orl a,R7                                 ; 17AF  4f
        mov R7,a                                 ; 17B0  ff
        mov R6,0x4B                              ; 17B1  ae 4b
        inc 0x4B                                 ; 17B3  05 4b
        mov a,#0x00                              ; 17B5  74 00
        add a,R6                                 ; 17B7  2e
        mov DPL,a                                ; 17B8  f5 82
        clr a                                    ; 17BA  e4
        addc a,#0x7C                             ; 17BB  34 7c
        mov DPH,a                                ; 17BD  f5 83
        mov a,R7                                 ; 17BF  ef
        movx @dptr,a                             ; 17C0  f0
        mov R7,0x4B                              ; 17C1  af 4b
        inc 0x4B                                 ; 17C3  05 4b
        mov a,#0x00                              ; 17C5  74 00
        add a,R7                                 ; 17C7  2f
        mov DPL,a                                ; 17C8  f5 82
        clr a                                    ; 17CA  e4
        addc a,#0x7C                             ; 17CB  34 7c
        mov DPH,a                                ; 17CD  f5 83
        mov a,R3                                 ; 17CF  eb
        movx @dptr,a                             ; 17D0  f0
        mov R7,0x4B                              ; 17D1  af 4b
        inc 0x4B                                 ; 17D3  05 4b
        mov a,#0x00                              ; 17D5  74 00
        add a,R7                                 ; 17D7  2f
        mov DPL,a                                ; 17D8  f5 82
        clr a                                    ; 17DA  e4
        addc a,#0x7C                             ; 17DB  34 7c
        mov DPH,a                                ; 17DD  f5 83
        mov a,0x78                               ; 17DF  e5 78
        movx @dptr,a                             ; 17E1  f0
        mov R7,0x4B                              ; 17E2  af 4b
        inc 0x4B                                 ; 17E4  05 4b
        mov a,#0x00                              ; 17E6  74 00
        add a,R7                                 ; 17E8  2f
        mov DPL,a                                ; 17E9  f5 82
        clr a                                    ; 17EB  e4
        addc a,#0x7C                             ; 17EC  34 7c
        mov DPH,a                                ; 17EE  f5 83
        mov a,0x79                               ; 17F0  e5 79
        movx @dptr,a                             ; 17F2  f0
        ret                                      ; 17F3  22

;---- function L17F4  (called from 05B9)
L17F4:  mov 0x62,R7                              ; 17F4  8f 62
        clr a                                    ; 17F6  e4
        mov 0x63,a                               ; 17F7  f5 63
        mov 0x64,#0xFF                           ; 17F9  75 64 ff
        mov 0x65,#0x13                           ; 17FC  75 65 13
        mov 0x66,#0x96                           ; 17FF  75 66 96
L1802:  mov R3,0x64                              ; 1802  ab 64
        mov R2,0x65                              ; 1804  aa 65
        mov R1,0x66                              ; 1806  a9 66
        mov dptr,#L0001/0x0001                   ; 1808  90 00 01
        lcall L0CB7                              ; 180B  12 0c b7
        cjne a,#0x03,L182E                       ; 180E  b4 03 1d
        mov R7,0x63                              ; 1811  af 63
        inc 0x63                                 ; 1813  05 63
        mov a,R7                                 ; 1815  ef
        cjne a,0x62,L181A                        ; 1816  b5 62 01
        ret                                      ; 1819  22
L181A:  lcall L0C9E                              ; 181A  12 0c 9e
        mov R6,#0x00                             ; 181D  7e 00
        add a,R1                                 ; 181F  29
        mov R7,a                                 ; 1820  ff
        mov a,R6                                 ; 1821  ee
        addc a,R2                                ; 1822  3a
        mov R1,0x07                              ; 1823  a9 07
        mov 0x64,#0xFF                           ; 1825  75 64 ff
        mov 0x65,a                               ; 1828  f5 65
        mov 0x66,R1                              ; 182A  89 66
        sjmp L1802                               ; 182C  80 d4
L182E:  mov R3,#0x00                             ; 182E  7b 00
        mov R2,#0x00                             ; 1830  7a 00
        mov R1,#0x00                             ; 1832  79 00
        ret                                      ; 1834  22

;---- function L1835  (called from 00C8)
L1835:  mov dptr,#OUTB                           ; 1835  90 7f 97
        mov a,#0x13                              ; 1838  74 13
        movx @dptr,a                             ; 183A  f0
        mov R6,#0x80                             ; 183B  7e 80
L183D:  mov a,R6                                 ; 183D  ee
        jz L186A                                 ; 183E  60 2a
        anl a,R7                                 ; 1840  5f
        jz L1857                                 ; 1841  60 14
        mov dptr,#OEB                            ; 1843  90 7f 9d
        mov a,#0x13                              ; 1846  74 13
        movx @dptr,a                             ; 1848  f0
        mov dptr,#OUTB                           ; 1849  90 7f 97
        dec a                                    ; 184C  14
        movx @dptr,a                             ; 184D  f0
        inc a                                    ; 184E  04
        movx @dptr,a                             ; 184F  f0
        clr a                                    ; 1850  e4
        mov dptr,#OEB                            ; 1851  90 7f 9d
        movx @dptr,a                             ; 1854  f0
        sjmp L1864                               ; 1855  80 0d
L1857:  mov dptr,#OEB                            ; 1857  90 7f 9d
        mov a,#0x13                              ; 185A  74 13
        movx @dptr,a                             ; 185C  f0
        clr a                                    ; 185D  e4
        mov dptr,#OUTB                           ; 185E  90 7f 97
        movx @dptr,a                             ; 1861  f0
        inc a                                    ; 1862  04
        movx @dptr,a                             ; 1863  f0
L1864:  mov a,R6                                 ; 1864  ee
        clr c                                    ; 1865  c3
        rrc a                                    ; 1866  13
        mov R6,a                                 ; 1867  fe
        sjmp L183D                               ; 1868  80 d3
L186A:  ret                                      ; 186A  22
L186B:  push ACC                                 ; 186B  c0 e0
        push DPH                                 ; 186D  c0 83
        push DPL                                 ; 186F  c0 82
        push DPH1                                ; 1871  c0 85
        push DPL1                                ; 1873  c0 84
        push DPS                                 ; 1875  c0 86
        mov DPS,#0x00                            ; 1877  75 86 00
        mov dptr,#0x7FC4                         ; 187A  90 7f c4
        clr a                                    ; 187D  e4
        movx @dptr,a                             ; 187E  f0
        anl EXIF,#0xEF                           ; 187F  53 91 ef
        mov dptr,#USBIRQ                         ; 1882  90 7f ab
        mov a,#0x04                              ; 1885  74 04
        movx @dptr,a                             ; 1887  f0
        pop DPS                                  ; 1888  d0 86
        pop DPL1                                 ; 188A  d0 84
        pop DPH1                                 ; 188C  d0 85
        pop DPL                                  ; 188E  d0 82
        pop DPH                                  ; 1890  d0 83
        pop ACC                                  ; 1892  d0 e0
        reti                                     ; 1894  32
L1895:  push ACC                                 ; 1895  c0 e0
        push DPH                                 ; 1897  c0 83
        push DPL                                 ; 1899  c0 82
        push DPH1                                ; 189B  c0 85
        push DPL1                                ; 189D  c0 84
        push DPS                                 ; 189F  c0 86
        mov DPS,#0x00                            ; 18A1  75 86 00
        setb 0x20.1                              ; 18A4  d2 01
        anl EXIF,#0xEF                           ; 18A6  53 91 ef
        mov dptr,#USBIRQ                         ; 18A9  90 7f ab
        mov a,#0x01                              ; 18AC  74 01
        movx @dptr,a                             ; 18AE  f0
        pop DPS                                  ; 18AF  d0 86
        pop DPL1                                 ; 18B1  d0 84
        pop DPH1                                 ; 18B3  d0 85
        pop DPL                                  ; 18B5  d0 82
        pop DPH                                  ; 18B7  d0 83
        pop ACC                                  ; 18B9  d0 e0
        reti                                     ; 18BB  32
L18BC:  push ACC                                 ; 18BC  c0 e0
        push DPH                                 ; 18BE  c0 83
        push DPL                                 ; 18C0  c0 82
        push DPH1                                ; 18C2  c0 85
        push DPL1                                ; 18C4  c0 84
        push DPS                                 ; 18C6  c0 86
        mov DPS,#0x00                            ; 18C8  75 86 00
        setb 0x20.3                              ; 18CB  d2 03
        anl EXIF,#0xEF                           ; 18CD  53 91 ef
        mov dptr,#USBIRQ                         ; 18D0  90 7f ab
        mov a,#0x08                              ; 18D3  74 08
        movx @dptr,a                             ; 18D5  f0
        pop DPS                                  ; 18D6  d0 86
        pop DPL1                                 ; 18D8  d0 84
        pop DPH1                                 ; 18DA  d0 85
        pop DPL                                  ; 18DC  d0 82
        pop DPH                                  ; 18DE  d0 83
        pop ACC                                  ; 18E0  d0 e0
        reti                                     ; 18E2  32

;---- function L18E3  (called from 1228)
L18E3:  mov R5,0x07                              ; 18E3  ad 07
        mov a,R5                                 ; 18E5  ed
        clr c                                    ; 18E6  c3
        subb a,#0x02                             ; 18E7  94 02
        jc L18EE                                 ; 18E9  40 03
        mov R7,#0x00                             ; 18EB  7f 00
        ret                                      ; 18ED  22
L18EE:  mov a,R5                                 ; 18EE  ed
        jnz L18F9                                ; 18EF  70 08
        clr c                                    ; 18F1  c3
        mov a,0x26                               ; 18F2  e5 26
        subb a,0x22                              ; 18F4  95 22
        mov R6,a                                 ; 18F6  fe
        sjmp L18FF                               ; 18F7  80 06
L18F9:  clr c                                    ; 18F9  c3
        mov a,0x27                               ; 18FA  e5 27
        subb a,0x23                              ; 18FC  95 23
        mov R6,a                                 ; 18FE  fe
L18FF:  mov a,R6                                 ; 18FF  ee
        anl a,#0x0F                              ; 1900  54 0f
        mov R7,a                                 ; 1902  ff
        clr c                                    ; 1903  c3
        mov a,#0x0F                              ; 1904  74 0f
        subb a,R7                                ; 1906  9f
        mov R7,a                                 ; 1907  ff
        ret                                      ; 1908  22

;---- function L1909  (called from 08AA 0951)
L1909:  mov dptr,#L0004/0x0004                   ; 1909  90 00 04
        lcall L0CB7                              ; 190C  12 0c b7
        mov R6,a                                 ; 190F  fe
        jnz L1914                                ; 1910  70 02
        mov R7,a                                 ; 1912  ff
        ret                                      ; 1913  22
L1914:  mov a,R6                                 ; 1914  ee
        swap a                                   ; 1915  c4
        anl a,#0x0F                              ; 1916  54 0f
        add a,#0xF8                              ; 1918  24 f8
        add a,#0xFC                              ; 191A  24 fc
        jnc L1926                                ; 191C  50 08
        jz L1929                                 ; 191E  60 09
        dec a                                    ; 1920  14
        jz L1929                                 ; 1921  60 06
        dec a                                    ; 1923  14
        jnz L192C                                ; 1924  70 06
L1926:  mov R7,#0x02                             ; 1926  7f 02
        ret                                      ; 1928  22
L1929:  mov R7,#0x01                             ; 1929  7f 01
        ret                                      ; 192B  22
L192C:  mov R7,#0x00                             ; 192C  7f 00
        ret                                      ; 192E  22
L192F:  push ACC                                 ; 192F  c0 e0
        push DPH                                 ; 1931  c0 83
        push DPL                                 ; 1933  c0 82
        push DPH1                                ; 1935  c0 85
        push DPL1                                ; 1937  c0 84
        push DPS                                 ; 1939  c0 86
        mov DPS,#0x00                            ; 193B  75 86 00
        anl EXIF,#0xEF                           ; 193E  53 91 ef
        mov dptr,#USBIRQ                         ; 1941  90 7f ab
        mov a,#0x10                              ; 1944  74 10
        movx @dptr,a                             ; 1946  f0
        pop DPS                                  ; 1947  d0 86
        pop DPL1                                 ; 1949  d0 84
        pop DPH1                                 ; 194B  d0 85
        pop DPL                                  ; 194D  d0 82
        pop DPH                                  ; 194F  d0 83
        pop ACC                                  ; 1951  d0 e0
        reti                                     ; 1953  32

;---- function L1954  (called from 142E)
L1954:  mov dptr,#USBCS                          ; 1954  90 7f d6
        movx a,@dptr                             ; 1957  e0
        orl a,#0x80                              ; 1958  44 80
        movx @dptr,a                             ; 195A  f0
        orl PCON,#0x01                           ; 195B  43 87 01
        nop                                      ; 195E  00
        nop                                      ; 195F  00
        nop                                      ; 1960  00
        nop                                      ; 1961  00
        nop                                      ; 1962  00
        ret                                      ; 1963  22

;---- function L1964  (called from 19BB)
L1964:  mov a,#0x00                              ; 1964  74 00
        mov DPS,a                                ; 1966  f5 86
        mov dptr,#0xFDA5                         ; 1968  90 fd a5
        mov R4,#0x05                             ; 196B  7c 05
L196D:  inc dptr                                 ; 196D  a3
        mov a,DPL                                ; 196E  e5 82
        orl a,DPH                                ; 1970  45 83
        jnz L196D                                ; 1972  70 f9
        ret                                      ; 1974  22

;---- function L1975  (called from 06A5)
L1975:  mov dptr,#SETUPDAT+2                     ; 1975  90 7f ea
        movx a,@dptr                             ; 1978  e0
        mov 0x28,a                               ; 1979  f5 28
        cjne a,#0x01,L1983                       ; 197B  b4 01 05
        mov 0x35,#0x64                           ; 197E  75 35 64
        sjmp L1986                               ; 1981  80 03
L1983:  clr a                                    ; 1983  e4
        mov 0x35,a                               ; 1984  f5 35
L1986:  mov a,0x47                               ; 1986  e5 47
        orl a,0x35                               ; 1988  45 35
        mov dptr,#FPGA_2014                      ; 198A  90 20 14
        movx @dptr,a                             ; 198D  f0
        setb c                                   ; 198E  d3
        ret                                      ; 198F  22

;---- function L1990  (called from 143B)
L1990:  mov dptr,#USBCS                          ; 1990  90 7f d6
        movx a,@dptr                             ; 1993  e0
        jnb ACC.7,L19A9                          ; 1994  30 e7 12
        movx a,@dptr                             ; 1997  e0
        orl a,#0x01                              ; 1998  44 01
        movx @dptr,a                             ; 199A  f0
        mov R7,#0x14                             ; 199B  7f 14
        mov R6,#0x00                             ; 199D  7e 00
        lcall L19AA                              ; 199F  12 19 aa
        mov dptr,#USBCS                          ; 19A2  90 7f d6
        movx a,@dptr                             ; 19A5  e0
        anl a,#0xFE                              ; 19A6  54 fe
        movx @dptr,a                             ; 19A8  f0
L19A9:  ret                                      ; 19A9  22

;---- function L19AA  (called from 11EB 16F1 199F)
L19AA:  mov 0x57,R6                              ; 19AA  8e 57
        mov 0x58,R7                              ; 19AC  8f 58
L19AE:  mov a,0x58                               ; 19AE  e5 58
        dec 0x58                                 ; 19B0  15 58
        mov R6,0x57                              ; 19B2  ae 57
        jnz L19B8                                ; 19B4  70 02
        dec 0x57                                 ; 19B6  15 57
L19B8:  orl a,R6                                 ; 19B8  4e
        jz L19C0                                 ; 19B9  60 05
        lcall L1964                              ; 19BB  12 19 64
        sjmp L19AE                               ; 19BE  80 ee
L19C0:  ret                                      ; 19C0  22

;---- function L19C1  (called from 1427)
L19C1:  mov dptr,#USBBAV                         ; 19C1  90 7f af
        movx a,@dptr                             ; 19C4  e0
        orl a,#0x08                              ; 19C5  44 08
        movx @dptr,a                             ; 19C7  f0
        anl 0x43,#0xF7                           ; 19C8  53 43 f7
        mov dptr,#FPGA_201D                      ; 19CB  90 20 1d
        mov a,0x43                               ; 19CE  e5 43
        movx @dptr,a                             ; 19D0  f0
        setb c                                   ; 19D1  d3
        ret                                      ; 19D2  22

;---- function L19D3  (called from 06B1)
L19D3:  mov dptr,#IN0BUF                         ; 19D3  90 7f 00
        mov a,0x45                               ; 19D6  e5 45
        movx @dptr,a                             ; 19D8  f0
        mov dptr,#IN0BC                          ; 19D9  90 7f b5
        mov a,#0x01                              ; 19DC  74 01
        movx @dptr,a                             ; 19DE  f0
        setb c                                   ; 19DF  d3
        ret                                      ; 19E0  22

;---- function L19E1  (called from 069F)
L19E1:  mov dptr,#IN0BUF                         ; 19E1  90 7f 00
        mov a,0x28                               ; 19E4  e5 28
        movx @dptr,a                             ; 19E6  f0
        mov dptr,#IN0BC                          ; 19E7  90 7f b5
        mov a,#0x01                              ; 19EA  74 01
        movx @dptr,a                             ; 19EC  f0
        setb c                                   ; 19ED  d3
        ret                                      ; 19EE  22
; ---- data 19EF-19F7 (9 bytes)
        db 03 00 01 02 05 07 04 06 08                       ; 19EF .........

;---- function L19F8  (called from 06AB)
L19F8:  mov dptr,#SETUPDAT+2                     ; 19F8  90 7f ea
        movx a,@dptr                             ; 19FB  e0
        mov 0x45,a                               ; 19FC  f5 45
        setb c                                   ; 19FE  d3
        ret                                      ; 19FF  22
L1A00:  reti                                     ; 1A00  32
L1A01:  reti                                     ; 1A01  32
L1A02:  reti                                     ; 1A02  32
L1A03:  reti                                     ; 1A03  32
L1A04:  reti                                     ; 1A04  32
L1A05:  reti                                     ; 1A05  32
L1A06:  reti                                     ; 1A06  32
L1A07:  reti                                     ; 1A07  32
L1A08:  reti                                     ; 1A08  32
L1A09:  reti                                     ; 1A09  32
L1A0A:  reti                                     ; 1A0A  32
L1A0B:  reti                                     ; 1A0B  32
L1A0C:  reti                                     ; 1A0C  32
L1A0D:  reti                                     ; 1A0D  32
L1A0E:  reti                                     ; 1A0E  32
L1A0F:  reti                                     ; 1A0F  32
L1A10:  reti                                     ; 1A10  32
