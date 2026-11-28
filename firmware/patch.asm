; SPDX-License-Identifier: GPL-2.0-or-later
;
; us428-class: patch for TASCAM's US-428 8051 firmware that makes the unit a
; USB Audio Class 1.0 + USB MIDI device. Assembled with as31 by build.py, which
; also generates the descriptors (gen_desc.py) and checks that every byte lands
; in space the original firmware doesn't use (see docs/FIRMWARE_MAP.md).
;
; Boot flow:
;   1. loader uploads this firmware to the bare chip (1604:8000)
;   2. it enumerates as 1604:8001 bcdDevice 1.01 (vendor class, EP2 OUT)
;   3. loader sends prepad + FPGA bitstream on EP2 (unchanged Tascam code)
;   4. loader sends vendor request 0xC1; firmware switches to the class
;      descriptors, sets 48 kHz/24-bit, and renumerates (bcdDevice 2.01)
;   5. macOS's built-in USB audio + MIDI drivers take over
;
; Changes to the original code (all checked against the original bytes):
;   0x0530  SetupCommand replaced
;   0x00EA  EP4 host-command parser bypassed (nothing sends EP4 commands
;           any more); its space holds the class configuration descriptor
;   0x0381  "IN4 busy?" test -> in4_gate   (faders keep updating in class mode)
;   0x0497  IN4BC write      -> in4_commit (no EP4 report in class mode)
;   0x0A70  SOF frame-count read -> sof_hook (+ feedback endpoint)
;   0x1441  main loop's TD_Poll call -> my_poll

.equ FW_VERSION, 0x03

; EZ-USB registers
.equ SETUPDAT, 0x7FE8
.equ SUDPTRH,  0x7FD4
.equ EP0CS,    0x7FB4
.equ IN0BUF,   0x7F00
.equ IN0BC,    0x7FB5
.equ OUT0BUF,  0x7EC0
.equ OUT0BC,   0x7FC5
.equ TOGCTL,   0x7FD7
.equ IN4CS,    0x7FBC
.equ IN4BC,    0x7FBD
.equ FASTXFR,  0x7FE2
.equ IN9DATA,  0x7F69
.equ IN9ADDR,  0x7FF9
.equ INISOVAL, 0x7FE0
.equ MPAGE,    0x92

; FPGA registers
.equ F_RATE,   0x2014
.equ F_CMD,    0x2015
.equ F_FRAMES, 0x2118

; original firmware variables (IRAM)
.equ V_ALT,    0x28      ; 1 = 16-bit mode, else 24-bit
.equ V_FMT,    0x35      ; format bits OR'd into F_RATE
.equ V_FPGA,   0x3A      ; 1 once the FPGA bitstream is in
.equ V_CFG,    0x45      ; current configuration
.equ V_RATE,   0x47      ; rate code OR'd into F_RATE
.equ B_RWU,    0x00      ; bit 20.0 remote wakeup enabled
.equ B_SELF,   0x02      ; bit 20.2 self powered
.equ B_RENUMF, 0x05      ; bit 20.5 EZUSB_Discon also sets RENUM
; new bits (20.6, 20.7 are unused by the original)
.equ B_CLASS,  0x06      ; class-compliant mode active
.equ B_RENUM,  0x07      ; switch to class mode requested

; original firmware routines
.equ TD_POLL,  0x0080
.equ DISCON,   0x16DB
.equ X_FADERM, 0x1A0D    ; MASTER fader value (after hysteresis)

; Tascam routine: append one USB-MIDI packet to IN6BUF at offset IRAM 0x4B
; (R7 = cable, R5 = CIN, R3/0x78/0x79 = the 3 MIDI bytes)
.equ EMIT,     0x17A7
.equ IN4BUF,   0x7D00

; control-surface state lives in RAM that only the Keil start-up code uses
; (its init table at 0x15FA..0x1675): free once main() runs. class_init clears it.
.equ S_BASE,   0x1600
.equ S_PREV,   0x1600    ; 21: last surface report
.equ S_RING,   0x1615    ; 48: 16 queued MIDI messages (3 bytes each) for cable 2
.equ S_RHEAD,  0x1645
.equ S_RTAIL,  0x1646
.equ S_DAW,    0x1647    ; 8: fader positions the DAW last sent (8-bit)
.equ S_TMOV,   0x164F    ; 8: S_TICK when each fader was last moved by hand
.equ S_LED,    0x1657    ; 7: LED latches (FPGA 0x2019..0x201F)
.equ S_MUTE,   0x165E    ; DAW mute state, bit per channel
.equ S_SOLO,   0x165F    ; DAW solo state
.equ S_FLAGS,  0x1660    ; bit0: MUTE row shows solo; bit1: INPUT MONITOR mode; bit7: S_PREV valid
.equ S_SEL,    0x1661    ; last SELECT pressed (0-7): PAN knob target
.equ S_PICK,   0x1662    ; bit per fader: fader has "picked up" the DAW value
.equ S_TICK,   0x1663    ; +1 every 16 ms (sof_hook)
.equ S_MLEV,   0x1664    ; 4: INPUT MONITOR level for inputs A-D (fader value)
.equ S_MMUTE,  0x1668    ; INPUT MONITOR mutes, bit per input
.equ S_END,    0x1669

; new XDATA variables in the free 0x1AC2..0x1AD3 area
.equ X_ALT,    0x1AC2    ; 6 bytes: alt setting per interface
.equ X_FB,     0x1AC8    ; 3 bytes: feedback value 10.14 (written by sof_hook)
.equ X_RATE,   0x1ACB    ; 3 bytes: current sample rate, LE
.equ X_FBSUM,  0x1ACE    ; 2 bytes: frames counted this window, LE
.equ X_FBCNT,  0x1AD0    ; 1 byte : ms in this window (256 ms)
.equ X_LASTM,  0x1AD1    ; 1 byte : last MASTER fader value applied

;@BLOCK setup_core
setup:	mov dptr,#SETUPDAT
	movx a,@dptr
	mov r6,a                ; bmRequestType
	inc dptr
	movx a,@dptr
	mov r5,a                ; bRequest
	mov a,r6
	anl a,#0x60
	jz std
	cjne a,#0x20,su_v
	ljmp cls
su_v:	cjne a,#0x40,stall
	ljmp vnd
stall:	mov dptr,#EP0CS
	movx a,@dptr
	orl a,#0x01
	movx @dptr,a
hsnak:	mov dptr,#EP0CS
	movx a,@dptr
	orl a,#0x02
	movx @dptr,a
	ret

std:	mov a,r5
	jnz std1
	ljmp gstat
std1:	cjne a,#1,std3
	ljmp clrf
std3:	cjne a,#3,std6
	ljmp setf
std6:	cjne a,#6,std8
	ljmp gdesc
std8:	cjne a,#8,std9
	mov a,V_CFG
	sjmp send1
std9:	cjne a,#9,std10
	mov dptr,#SETUPDAT+2
	movx a,@dptr
	mov V_CFG,a
	sjmp hsnak
std10:	cjne a,#10,std11
	lcall altptr
	jc stall
	movx a,@dptr
	sjmp send1
std11:	cjne a,#11,stall
	lcall altptr
	jc stall
	push dpl
	push dph
	mov dptr,#SETUPDAT+2
	movx a,@dptr
	pop dph
	pop dpl
	movx @dptr,a
	sjmp hsnak

send1:	mov dptr,#IN0BUF
	movx @dptr,a
	mov a,#1
sendn:	mov dptr,#IN0BC         ; a = byte count already in IN0BUF
	movx @dptr,a
	sjmp hsnak

; dptr = &X_ALT[wIndexL]; C=1 if the interface number is out of range
altptr:	mov dptr,#SETUPDAT+4
	movx a,@dptr
	mov r7,a
	add a,#0xFA             ; carry if >= 6
	jc ap_r
	mov a,r7
	add a,#(X_ALT & 0xFF)
	mov dpl,a
	mov dph,#(X_ALT >> 8)
	clr c
ap_r:	ret

; dptr = EPxCS for endpoint wIndexL, r7 = endpoint address; C=1 for ISO eps
epcs:	mov dptr,#SETUPDAT+4
	movx a,@dptr
	mov r7,a
	jb acc.3,ep_bad
	anl a,#0x07
	rl a
	xch a,r7                ; a = ep, r7 = 2n
	jb acc.7,ep_in
	xch a,r7
	add a,#0x10             ; OUT endpoints: OUTnCS = 0x7FC4 + 2n
	sjmp ep_ad
ep_in:	xch a,r7                ; IN endpoints:  INnCS  = 0x7FB4 + 2n
ep_ad:	add a,#0xB4
	mov dpl,a
	mov dph,#0x7F
	clr c
	ret
ep_bad:	setb c
	ret

;@BLOCK setup_status
gstat:	mov a,r6
	anl a,#0x1F
	jz gs_dev
	cjne a,#2,gs_z
	lcall epcs
	jc gs_z
	movx a,@dptr
	anl a,#0x01
	sjmp gs_s
gs_z:	clr a
	sjmp gs_s
gs_dev:	clr a
	jnb B_SELF,gs_d1
	orl a,#1
gs_d1:	jnb B_RWU,gs_s
	orl a,#2
gs_s:	mov dptr,#IN0BUF
	movx @dptr,a
	inc dptr
	clr a
	movx @dptr,a
	mov a,#2
	ljmp sendn

clrf:	mov a,r6
	anl a,#0x1F
	jz cf_dev
	cjne a,#2,cf_end
	lcall epcs
	jc cf_end
	clr a
	movx @dptr,a            ; clear STALL
	mov a,r7                ; reset the data toggle: TOGCTL = io<<4 | n, then R
	anl a,#0x80
	rr a
	rr a
	rr a
	mov r4,a
	mov a,r7
	anl a,#0x07
	orl a,r4
	mov dptr,#TOGCTL
	movx @dptr,a
	movx a,@dptr
	orl a,#0x20
	movx @dptr,a
cf_end:	ljmp hsnak
cf_dev:	mov dptr,#SETUPDAT+2
	movx a,@dptr
	cjne a,#1,cf_st
	clr B_RWU
	ljmp hsnak
cf_st:	ljmp stall

setf:	mov a,r6
	anl a,#0x1F
	jz sf_dev
	cjne a,#2,cf_end
	lcall epcs
	jc cf_end
	mov a,#1
	movx @dptr,a            ; set STALL
	sjmp cf_end
sf_dev:	mov dptr,#SETUPDAT+2
	movx a,@dptr
	cjne a,#1,cf_st
	setb B_RWU
	sjmp cf_end

;@BLOCK setup_desc
gdesc:	mov dptr,#SETUPDAT+3
	movx a,@dptr
	cjne a,#1,gd2
	mov dptr,#dev_boot
	jnb B_CLASS,gd_p
	mov dptr,#dev_class
gd_p:	mov r4,dpl              ; the EZ-USB core sends it (honours wLength)
	mov a,dph
	mov dptr,#SUDPTRH
	movx @dptr,a
	inc dptr
	mov a,r4
	movx @dptr,a
	ljmp hsnak
gd2:	cjne a,#2,gd3
	mov dptr,#SETUPDAT+2
	movx a,@dptr
	jnz gd_st
	mov dptr,#cfg_boot
	jnb B_CLASS,gd_p
	mov dptr,#cfg_class
	sjmp gd_p
gd3:	cjne a,#3,gd_st
	mov dptr,#SETUPDAT+2
	movx a,@dptr
	mov r7,a
	add a,#(256-N_STRINGS)  ; carry if index >= N_STRINGS
	jc gd_st
	mov a,r7
	rl a
	mov r7,a
	mov dptr,#strtab
	movc a,@a+dptr
	mov r6,a
	mov a,r7
	inc a
	movc a,@a+dptr
	mov dpl,a
	mov dph,r6
	; strings are copied by hand (AN2131 rev D errata #8, as Frameworks does)
gd_s:	movx a,@dptr            ; bLength
	mov r7,a
	push dpl
	push dph
	mov dptr,#SETUPDAT+7
	movx a,@dptr
	jnz gd_l                ; wLength >= 256
	mov dptr,#SETUPDAT+6
	movx a,@dptr
	clr c
	subb a,r7
	jnc gd_l                ; wLength >= bLength
	movx a,@dptr
	mov r7,a                ; send only wLength
gd_l:	pop dph
	pop dpl
	mov a,r7
	mov r6,a
	jz gd_z
	push MPAGE
	mov MPAGE,#0x7F
	mov r0,#0x00            ; @r0 -> IN0BUF
gd_c:	movx a,@dptr
	inc dptr
	movx @r0,a
	inc r0
	djnz r7,gd_c
	pop MPAGE
gd_z:	mov a,r6
	ljmp sendn
gd_st:	ljmp stall

;@BLOCK setup_class
; class requests: only the sampling-frequency control on the AS endpoints
cls:	mov dptr,#SETUPDAT+3
	movx a,@dptr
	cjne a,#0x01,c_st       ; SAMPLING_FREQ_CONTROL
	mov a,r6
	anl a,#0x1F
	cjne a,#0x02,c_st       ; recipient: endpoint
	mov a,r5
	cjne a,#0x01,c_get
	mov dptr,#OUT0BC        ; SET_CUR: arm EP0 OUT for the 3 data bytes
	movx @dptr,a
c_w:	mov dptr,#EP0CS
	movx a,@dptr
	jb acc.3,c_w            ; OUTBSY
	mov dptr,#OUT0BUF+1
	movx a,@dptr
	mov r3,a                ; middle byte tells 44100 (0xAC) from 48000 (0xBB)
	lcall set_rate
	ljmp hsnak
c_get:	cjne a,#0x81,c_st       ; GET_CUR
	mov dptr,#X_RATE
	mov r0,#0x00
	mov r7,#3
	push MPAGE
	mov MPAGE,#0x7F
c_g:	movx a,@dptr
	inc dptr
	movx @r0,a
	inc r0
	djnz r7,c_g
	pop MPAGE
	mov a,#3
	ljmp sendn
c_st:	ljmp stall

;@BLOCK setup_vendor
; vendor requests (boot mode loader)
;   0xC0 IN : 4 bytes [class mode, FPGA loaded, firmware version, rate code]
;   0xC1 OUT: switch to class-compliant mode (needs the FPGA loaded)
vnd:	mov a,r5
	cjne a,#0xC0,v1
	mov dptr,#IN0BUF
	clr a
	mov c,B_CLASS
	rlc a
	movx @dptr,a
	inc dptr
	mov a,V_FPGA
	movx @dptr,a
	inc dptr
	mov a,#FW_VERSION
	movx @dptr,a
	inc dptr
	mov a,V_RATE
	movx @dptr,a
	mov a,#4
	ljmp sendn
v1:	cjne a,#0xC1,v_st
	mov a,V_FPGA
	jz v_st
	setb B_RENUM            ; my_poll does the switch after this request completes
	ljmp hsnak
v_st:	ljmp stall

;@BLOCK descriptors
;@DESC dev_boot cfg_boot dev_class str0 str1 str2 str3 str4 str5 str6
;@STRTAB

;@BLOCK cfg_class
;@DESC cfg_class

;@BLOCK rate

; per-rate data: FPGA rate code, the one rate-dependent word of the serial
; sequence, nominal feedback (10.14, LE), rate (LE), 3 zero bytes that reset
; X_FBSUM/X_FBCNT. The last 9 bytes are copied to X_FB..X_FBCNT as they are.
rinfo44: .db 0x08,0x72, 0x66,0x06,0x0B, 0x44,0xAC,0x00, 0x00,0x00,0x00
rinfo48: .db 0x09,0x73, 0x00,0x00,0x0C, 0x80,0xBB,0x00, 0x00,0x00,0x00
; serial words written to FPGA 0x2018 for a rate change (usbusx2yaudio.c);
; entry 25 comes from rinfo
rseq:	.db 0x40,0x42,0x45,0x46,0x48,0x4A,0x4C,0x4E,0x50,0x52,0x54,0x56,0x58,0x5A,0x5C,0x5E
	.db 0x60,0x62,0x64,0x66,0x68,0x6A,0x6C,0x6E,0x70,0x72,0x74,0x76,0x78,0x7A,0x7C,0x7E

; set the sample rate. r3 = middle byte of the rate (0xAC = 44.1k, 0xBB = 48k)
set_rate:
	mov dptr,#rinfo44
	cjne r3,#0xAC,sr1
	sjmp sr_go
sr1:	mov dptr,#rinfo48
	cjne r3,#0xBB,sr_ret
sr_go:	movx a,@dptr
	cjne a,V_RATE,sr_new
sr_ret:	ret
sr_new:	mov V_RATE,a
	orl a,V_FMT
	mov r2,dpl
	mov r4,dph
	mov dptr,#F_RATE
	movx @dptr,a
	mov dpl,r2
	mov dph,r4
	inc dptr
	movx a,@dptr
	mov r5,a                ; rate-dependent word
	inc dptr
	mov r2,dpl
	mov r4,dph              ; r4:r2 -> 9 bytes for X_FB..
	push MPAGE
	mov MPAGE,#0x20
	mov r0,#(F_RATE & 0xFF) + 4   ; FPGA 0x2018
	mov dptr,#rseq
	mov r6,#0
sr_l:	movx a,@dptr
	cjne r6,#25,sr_w
	mov a,r5
sr_w:	movx @r0,a
	inc dptr
	inc r6
	cjne r6,#32,sr_l
	mov MPAGE,#(X_FB >> 8)
	mov r0,#(X_FB & 0xFF)
	mov dpl,r2
	mov dph,r4
	mov r6,#9
	clr EA                  ; sof_hook reads these
sr_c:	movx a,@dptr
	inc dptr
	movx @r0,a
	inc r0
	djnz r6,sr_c
	setb EA
	pop MPAGE
	ret

;@BLOCK sof_hook
; Called from the SOF ISR in place of "FPGA[0x2015]=1; R7=A=FPGA[0x2118]".
; Must return A = R7 = frames captured this ms. May use A, DPTR, R2-R7.
sof_hook:
	mov dptr,#F_CMD
	mov a,#0x01
	movx @dptr,a
	mov dptr,#F_FRAMES
	movx a,@dptr
	mov r7,a
	jnb B_CLASS,sh_ret
	; feedback = frames counted over 256 ms, as samples/ms in 10.14 = sum << 6
	mov dptr,#X_FBSUM
	movx a,@dptr
	add a,r7
	movx @dptr,a
	inc dptr
	movx a,@dptr
	addc a,#0
	movx @dptr,a
	inc dptr                ; X_FBCNT
	movx a,@dptr
	inc a
	movx @dptr,a
	mov r2,a
	anl a,#0x0F             ; every 16 ms: S_TICK++ (surface timing)
	jnz sh_t
	mov dptr,#S_TICK
	movx a,@dptr
	inc a
	movx @dptr,a
sh_t:	mov a,r2
	jnz sh_w
	mov dptr,#X_FBSUM
	movx a,@dptr
	mov r2,a                ; sum lo
	clr a
	movx @dptr,a
	inc dptr
	movx a,@dptr
	mov r3,a                ; sum hi
	clr a
	movx @dptr,a
	mov dptr,#X_FB
	mov a,r2                ; fb0 = (lo & 3) << 6
	rr a
	rr a
	mov r4,a
	anl a,#0xC0
	movx @dptr,a
	inc dptr
	mov a,r3                ; fb1 = (hi << 6 | lo >> 2) & 0xFF
	rr a
	rr a
	mov r5,a
	anl a,#0xC0
	xch a,r4
	anl a,#0x3F
	orl a,r4
	movx @dptr,a
	inc dptr
	mov a,r5                ; fb2 = hi >> 2
	anl a,#0x3F
	movx @dptr,a
sh_w:	mov dptr,#FASTXFR       ; feedback goes out on EP 0x89 every frame
	mov a,#0x52             ; FISO off so the 8051 writes the FIFO itself
	movx @dptr,a
	mov dptr,#X_FB
	movx a,@dptr
	mov r2,a
	inc dptr
	movx a,@dptr
	mov r3,a
	inc dptr
	movx a,@dptr
	mov r4,a
	mov dptr,#IN9DATA
	mov a,r2
	movx @dptr,a
	mov a,r3
	movx @dptr,a
	mov a,r4
	movx @dptr,a
	mov dptr,#FASTXFR
	mov a,#0xD2
	movx @dptr,a
sh_ret:	mov a,r7
	ret

;@BLOCK my_poll
my_poll:
	lcall TD_POLL
	jnb B_RENUM,mp1
	clr B_RENUM
	lcall class_init
	setb B_RENUMF
	ljmp DISCON             ; disconnect, reappear with the class descriptors
mp1:	jnb B_CLASS,mp_r
	mov dptr,#X_FADERM      ; MASTER fader -> output level, like us428control:
	movx a,@dptr            ; level = fader * 0x40 on volume channel 4
	mov r7,a
	mov dptr,#X_LASTM
	movx a,@dptr
	xrl a,r7
	jz mp_r
	mov a,r7
	movx @dptr,a
	rr a
	rr a
	mov r6,a
	anl a,#0x3F
	mov r2,a
	mov a,r6
	anl a,#0xC0
	mov r3,a
	mov r1,#8
	lcall vol_set
	mov r1,#9
	ljmp vol_set
mp_r:	ret

;@BLOCK in4
; C=1: skip the surface report (IN4 still owned by the host)
in4_gate:
	jb B_CLASS,ig_go
	mov dptr,#IN4CS
	movx a,@dptr
	mov c,acc.1
	ret
ig_go:	clr c
	ret

in4_commit:                     ; the 21-byte surface report is complete in IN4BUF
	jb B_CLASS,ic_c
	mov dptr,#IN4BC
	mov a,#0x15
	movx @dptr,a
	ret
ic_c:	ljmp surf_scan          ; class mode: turn it into Mackie Control MIDI

;@BLOCK class_init
class_init:
	setb B_CLASS
	mov V_ALT,#2            ; 24-bit
	mov V_FMT,#0
	mov dptr,#X_ALT
	clr a
	mov r7,#6
ci_a:	movx @dptr,a
	inc dptr
	djnz r7,ci_a
	mov dptr,#IN9ADDR       ; feedback FIFO after IN10's (byte 912)
	mov a,#0xE4
	movx @dptr,a
	mov dptr,#INISOVAL      ; IN8, IN9, IN10
	mov a,#0x07
	movx @dptr,a
	mov V_RATE,#0xFF        ; force the rate sequence
	mov r3,#0xBB
	lcall set_rate          ; 48 kHz
	mov dptr,#X_FADERM      ; force a master-volume update
	movx a,@dptr
	cpl a
	mov dptr,#X_LASTM
	movx @dptr,a
	mov dptr,#S_BASE        ; clear the surface state (was Keil init data)
	mov r7,#(S_END - S_BASE)
	clr a
ci_s:	movx @dptr,a
	inc dptr
	djnz r7,ci_s
	mov dptr,#S_PICK        ; until the DAW tells us otherwise, faders are live
	mov a,#0xFF
	movx @dptr,a
	ret

;@BLOCK vol_set
; set volume target for slot r1 (channel*2 + side) to r2:r3, exactly as the
; original EP4 command handler (0x012B..0x0202) does
vol_set:
	mov a,r1
	rl a
	mov r1,a
	add a,#0x22             ; current value at 0x1A22
	mov dpl,a
	mov dph,#0x1A
	movx a,@dptr
	mov r4,a
	inc dptr
	movx a,@dptr
	mov r5,a
	xrl a,r3
	jnz vs_ch
	mov a,r4
	xrl a,r2
	jz vs_r
vs_ch:	mov a,r1
	add a,#0x36             ; target
	mov dpl,a
	mov a,r2
	movx @dptr,a
	inc dptr
	mov a,r3
	movx @dptr,a
	clr c                   ; r6:r7 = (new - old) >> 3, at least 1
	mov a,r3
	subb a,r5
	mov r7,a
	mov a,r2
	subb a,r4
	mov r6,a
	mov r0,#3
	lcall asr16
	mov a,r1
	add a,#0xAE             ; step
	mov dpl,a
	mov a,r6
	movx @dptr,a
	inc dptr
	mov a,r7
	movx @dptr,a
	mov a,r1
	add a,#0x0E             ; next = old + step
	mov dpl,a
	mov a,r5
	add a,r7
	mov b,a
	mov a,r4
	addc a,r6
	movx @dptr,a
	inc dptr
	mov a,b
	movx @dptr,a
	mov r0,#2               ; fine step = step >> 2, at least 1
	lcall asr16
	mov a,r1
	add a,#0x9A
	mov dpl,a
	mov a,r6
	movx @dptr,a
	inc dptr
	mov a,r7
	movx @dptr,a
vs_r:	ret

asr16:	mov a,r6
	mov c,acc.7
	rrc a
	mov r6,a
	mov a,r7
	rrc a
	mov r7,a
	djnz r0,asr16
	mov a,r6
	orl a,r7
	jnz as_r
	mov r7,#1
as_r:	ret


;@BLOCK midi_in
; ===================================================================
; UART byte -> USB-MIDI packet (replaces Tascam's 600-byte Keil version).
; R7 = cable (0/1), R5 = byte. Must preserve IRAM 0x66 (caller's index).
; State per cable at IRAM 0x29 + 6*cable (same bytes the original used):
;   +0 running status (valid only if bit 7 set; 0xF0 = inside sysex)
;   +1 bytes collected  +2 bytes needed  +3..+5 message
; ===================================================================
midi_in:
	mov a,r7
	mov b,#6
	mul ab
	add a,#0x29
	mov r1,a
	mov a,r5
	mov r2,a
	cjne a,#0xF8,mi_a
mi_a:	jc mi_b
	mov r3,a                ; real-time: one packet, CIN F, even mid-message
	mov r5,#0x0F
	clr a
	mov 0x78,a
	mov 0x79,a
	ljmp EMIT
mi_b:	cjne a,#0xF0,mi_c
	mov @r1,a               ; sysex start
	inc r1
	mov @r1,#0
	dec r1
	ljmp mi_append
mi_c:	jnb acc.7,mi_data
	mov a,@r1               ; a status byte
	cjne a,#0xF0,mi_st
	mov @r1,#0              ; it ends (F7) or aborts the sysex
	mov a,r2
	cjne a,#0xF7,mi_st
	lcall mi_append
	add a,#4                ; CIN 5/6/7 = sysex ends with 1/2/3 bytes
	mov r5,a
	ljmp mi_emit
mi_st:	mov a,r2
	lcall mi_len
	mov r4,a                ; bytes needed
	mov a,r2
	cjne a,#0xF0,mi_s1
mi_s1:	jnc mi_s2
	mov @r1,a               ; channel message: new running status
	sjmp mi_s3
mi_s2:	mov @r1,#0              ; system common cancels running status
mi_s3:	lcall mi_start          ; n = 0, need = r4, then append r2
	cjne r4,#1,mi_ret
	mov r5,#0x05            ; one-byte system common (tune request)
	ljmp mi_emit
mi_data:
	mov a,@r1
	cjne a,#0xF0,mi_d1
	lcall mi_append         ; sysex data
	cjne a,#3,mi_ret
	mov r5,#0x04
	ljmp mi_emit
mi_d1:	inc r1
	mov a,@r1
	dec r1
	jnz mi_d2
	mov a,@r1               ; no message open: use running status
	jnb acc.7,mi_ret
	push 0x02
	mov r2,a
	lcall mi_len
	mov r4,a
	lcall mi_start
	pop 0x02
mi_d2:	lcall mi_append
	mov r4,a
	inc r1
	inc r1
	mov a,@r1
	dec r1
	dec r1
	xrl a,r4
	jnz mi_ret              ; not complete yet
	inc r1
	inc r1
	inc r1
	mov a,@r1               ; status
	dec r1
	dec r1
	dec r1
	cjne a,#0xF0,mi_d3
mi_d3:	jnc mi_d4
	swap a                  ; channel message: CIN = status >> 4
	anl a,#0x0F
	mov r5,a
	ljmp mi_emit
mi_d4:	mov a,r4                ; system common: CIN 2 or 3 = its length
	mov r5,a
	ljmp mi_emit
mi_ret:	ret

;@BLOCK midi_help
; n = 0, need = r4, then append r2 as the first byte
mi_start:
	inc r1
	mov @r1,#0
	inc r1
	mov a,r4
	mov @r1,a
	dec r1
	dec r1
	; fall through
; buf[n++] = r2; returns A = new n. r1 = state base (kept).
mi_append:
	inc r1
	mov a,@r1
	inc a
	cjne a,#4,ma_1          ; never more than 3 (garbage guard)
	mov a,#3
ma_1:	mov @r1,a
	add a,#1
	add a,r1
	mov r0,a
	mov a,r2
	mov @r0,a
	mov a,@r1
	dec r1
	ret

;@BLOCK midi_len
; message length for status A: 1, 2 or 3
mi_len:	cjne a,#0xF0,ml_1
ml_1:	jnc ml_sys
	anl a,#0xE0
	cjne a,#0xC0,ml_3
	mov a,#2
	ret
ml_3:	mov a,#3
	ret
ml_sys:	cjne a,#0xF2,ml_4
	mov a,#3
	ret
ml_4:	cjne a,#0xF1,ml_5
	sjmp ml_2
ml_5:	cjne a,#0xF3,ml_6
ml_2:	mov a,#2
	ret
ml_6:	mov a,#1
	ret

;@BLOCK midi_emit
; send the collected message with CIN r5 (unused bytes zero), n = 0
mi_emit:
	inc r1
	mov a,@r1
	mov r4,a
	mov @r1,#0
	inc r1
	inc r1
	mov a,@r1
	mov r3,a
	inc r1
	mov a,@r1
	cjne r4,#1,me_1
	clr a
me_1:	mov 0x78,a
	inc r1
	mov a,@r1
	cjne r4,#3,me_2
	sjmp me_3
me_2:	clr a
me_3:	mov 0x79,a
	ljmp EMIT

;@BLOCK cab2
; ===================================================================
; EP6 OUT: called by Tascam's USB-MIDI OUT loop for every packet (patch at
; 0x1268). R3 = cable, R4 = header, R6/0x69/R2 = MIDI bytes. Returns C=1
; for cables 0/1 (normal path), C=0 to skip the packet.
; ===================================================================
cab2_hook:
	cjne r3,#2,ch_r         ; C=1 if cable < 2
	lcall surf_host
	clr c
ch_r:	ret

;@BLOCK surf_scan
; ===================================================================
; Surface report (IN4BUF, 21 bytes) -> Mackie Control on cable 2.
;   faders 1-8  pitch bend ch 1-8, with pick-up (see fader_moved)
;   buttons     note on/off ch 1 (btntab; SELECT/MUTE rows computed)
;   jog wheel   CC 0x3C relative, PAN knob: V-pot of the selected track
; ===================================================================
surf_scan:
	mov dptr,#S_FLAGS
	movx a,@dptr
	jb acc.7,ss_go
	orl a,#0x80
	movx @dptr,a
	ljmp ss_copy            ; first report: just remember the positions
ss_go:	mov r7,#0
ss_f:	lcall getno
	jz ss_fn
	push 0x07
	lcall fader_moved
	pop 0x07
ss_fn:	inc r7
	cjne r7,#8,ss_f
	mov r7,#9               ; buttons: bytes 9..15, id = 8*byte + bit
ss_b:	lcall getno
	mov r5,a                ; changed bits
	jz ss_bn
	mov r4,#0
ss_bb:	mov a,r5
	jnb acc.0,ss_bs
	mov a,r7
	swap a
	rr a
	add a,r4
	mov r3,a
	mov a,r6
	mov c,acc.0             ; C = pressed
	mov a,r3
	push 0x04
	push 0x05
	push 0x06
	push 0x07
	lcall button
	pop 0x07
	pop 0x06
	pop 0x05
	pop 0x04
ss_bs:	mov a,r5
	clr c
	rrc a
	mov r5,a
	mov a,r6
	clr c
	rrc a
	mov r6,a
	inc r4
	cjne r4,#8,ss_bb
ss_bn:	inc r7
	cjne r7,#16,ss_b
	mov r3,#0xB0
	mov r4,#0x3C            ; jog wheel
	mov r7,#20
	lcall wheel
	mov dptr,#S_SEL         ; PAN knob -> V-pot of the selected track
	movx a,@dptr
	add a,#0x10
	mov r4,a
	mov r7,#19
	lcall wheel
	mov r3,#0xBF            ; EQ GAIN/FREQ/Q -> CC 16/17/18 ch 16 on the Knobs port
	mov r4,#16
	mov r7,#16
	lcall wheel
	mov r4,#17
	mov r7,#17
	lcall wheel
	mov r4,#18
	mov r7,#18
	lcall wheel
ss_copy:
	push MPAGE
	mov MPAGE,#(IN4BUF >> 8)
	mov r0,#0
	mov dptr,#S_PREV
	mov r7,#21
sc_1:	movx a,@r0
	movx @dptr,a
	inc r0
	inc dptr
	djnz r7,sc_1
	pop MPAGE
	ret

;@BLOCK wheel
; relative encoder: byte r7 of the report, status r3 (kept), CC number r4.
; Mackie encoding: 0x01..0x3F clockwise, 0x41..0x7F anticlockwise
wheel:	lcall getno
	mov a,r6
	clr c
	subb a,r5
	jz wh_r
	jb acc.7,wh_n
	cjne a,#64,wh_1
wh_1:	jc wh_ok
	mov a,#63
	sjmp wh_ok
wh_n:	cpl a
	inc a
	cjne a,#64,wh_2
wh_2:	jc wh_3
	mov a,#63
wh_3:	orl a,#0x40
wh_ok:	mov r5,a
	ljmp queue
wh_r:	ret

;@BLOCK getno
; report byte r7: r6 = new value, r5 = previous, A = r5 ^ r6
getno:	mov dpl,r7
	mov dph,#(IN4BUF >> 8)
	movx a,@dptr
	mov r6,a
	mov a,r7
	add a,#(S_PREV & 0xFF)
	mov dpl,a
	mov dph,#(S_PREV >> 8)
	movx a,@dptr
	mov r5,a
	xrl a,r6
	ret

;@BLOCK fader
; fader r7 moved from r5 to r6 (8-bit). Sends pitch bend, unless the fader
; hasn't yet reached the DAW's current value (after a bank change, say):
; then it stays silent until it crosses that value, so levels never jump.
fader_moved:
	mov dptr,#S_FLAGS       ; INPUT MONITOR mode: faders 1-4 are monitor levels
	movx a,@dptr
	jnb acc.1,fm_daw
	mov a,r7
	add a,#(256 - 4)
	jc fm_daw
	mov a,r7
	add a,#(S_MLEV & 0xFF)
	mov dpl,a
	mov dph,#(S_MLEV >> 8)
	mov a,r6
	movx @dptr,a
	ljmp mon_apply
fm_daw:	mov dptr,#S_TICK
	movx a,@dptr
	mov r4,a
	mov a,r7
	add a,#(S_TMOV & 0xFF)
	mov dpl,a
	mov dph,#(S_TMOV >> 8)
	mov a,r4
	movx @dptr,a
	mov a,r7
	lcall bitmask
	mov r2,a
	mov dptr,#S_PICK
	movx a,@dptr
	mov r3,a
	anl a,r2
	jnz fm_send
	mov a,r7
	add a,#(S_DAW & 0xFF)
	mov dpl,a
	mov dph,#(S_DAW >> 8)
	movx a,@dptr
	mov r4,a                ; DAW value
	xrl a,r6
	jz fm_pick              ; landed on it
	clr c
	mov a,r5
	subb a,r4               ; C = old < daw
	clr a
	rlc a
	mov r1,a
	clr c
	mov a,r6
	subb a,r4               ; C = new < daw
	clr a
	rlc a
	xrl a,r1
	jnz fm_pick             ; crossed it
	ret
fm_pick:
	mov a,r3
	orl a,r2
	mov dptr,#S_PICK
	movx @dptr,a
fm_send:
	mov a,r7
	orl a,#0xE0
	mov r3,a
	mov a,r6
	rr a
	rr a
	anl a,#0x7F
	mov r4,a                ; LSB = (v & 1) << 6 | v >> 2: 14-bit = v<<6|v>>2, full scale
	mov a,r6
	clr c
	rrc a
	mov r5,a                ; MSB
	ljmp queue

;@BLOCK daw_fader
; DAW sent pitch bend for fader r7: r4 = LSB, r5 = MSB
daw_fader:
	mov a,r4
	rl a
	rl a
	anl a,#0x01
	mov r3,a
	mov a,r5
	rl a
	anl a,#0xFE
	orl a,r3
	mov r6,a                ; 8-bit position
	mov dptr,#S_TICK        ; ignore echoes while the fader is being moved
	movx a,@dptr
	mov r3,a
	mov a,r7
	add a,#(S_TMOV & 0xFF)
	mov dpl,a
	mov dph,#(S_TMOV >> 8)
	movx a,@dptr
	xch a,r3
	clr c
	subb a,r3               ; ticks since last touched
	clr c
	subb a,#16              ; 256 ms
	jc df_r
	mov a,r7
	add a,#(S_DAW & 0xFF)
	mov dpl,a
	mov dph,#(S_DAW >> 8)
	mov a,r6
	movx @dptr,a
	mov a,r7
	add a,#(S_PREV & 0xFF)
	mov dpl,a
	mov dph,#(S_PREV >> 8)
	movx a,@dptr            ; physical position
	clr c
	subb a,r6
	jnc df_p
	cpl a
	inc a
df_p:	mov r3,a                ; |physical - DAW|
	mov a,r7
	lcall bitmask
	mov r2,a
	mov dptr,#S_PICK
	movx a,@dptr
	orl a,r2
	cjne r3,#4,df_c
df_c:	jc df_w                 ; close enough: stays live
	xrl a,r2                ; far: wait for the fader to reach it
df_w:	movx @dptr,a
df_r:	ret

;@BLOCK button
; button id A (72..127), C = pressed
button:	mov r6,a
	clr a
	rlc a
	mov r5,a                ; 1 = pressed
	mov a,r6
	cjne a,#77,bt_1         ; SOLO: MUTE row switches to solo
	mov a,r5
	jz bt_r
	mov dptr,#S_FLAGS
	movx a,@dptr
	xrl a,#0x01
	movx @dptr,a
	ljmp mute_row
bt_1:	cjne a,#80,bt_1b        ; INPUT MONITOR: local mode
	mov a,r5
	jz bt_r
	ljmp mon_toggle
bt_1b:	cjne a,#78,bt_2         ; REC: modifier for SELECT, not sent
bt_r:	ret
bt_2:	add a,#(256 - 96)       ; SELECT 96..103, MUTE 104..111
	jnc bt_tab
	cjne a,#16,bt_3
bt_3:	jnc bt_tab
	mov r4,a
	anl a,#0x07
	xch a,r4                ; r4 = track 0..7
	jb acc.3,bt_mute
	mov a,r5
	jz bt_s1
	mov a,r4
	mov dptr,#S_SEL
	movx @dptr,a
bt_s1:	mov dptr,#(IN4BUF + 9)  ; REC held? (id 78 = byte 9 bit 6)
	movx a,@dptr
	jb acc.6,bt_arm
	mov a,r4
	add a,#0x18             ; SELECT
	sjmp bt_note
bt_arm:	mov a,r4                ; REC ARM
	sjmp bt_note
bt_mute:
	mov dptr,#S_FLAGS
	movx a,@dptr
	jnb acc.1,bt_m2         ; INPUT MONITOR mode: MUTE 1-4 mute the monitor inputs
	cjne r4,#4,bt_m1
bt_m1:	jnc bt_m2
	mov a,r5
	jz bt_r
	ljmp mon_mute
bt_m2:	jb acc.0,bt_solo
	mov a,r4
	add a,#0x10             ; MUTE
	sjmp bt_note
bt_solo:
	mov a,r4
	add a,#0x08             ; SOLO
	sjmp bt_note
bt_tab:	mov a,r6
	add a,#(256 - 72)
	mov dptr,#btntab
	movc a,@a+dptr
	cjne a,#0xFF,bt_note
	ret
bt_note:
	mov r4,a
	mov r3,#0x90
	mov a,r5
	jz bt_off
	mov a,#0x7F
bt_off:	mov r5,a
	ljmp queue

;@BLOCK btntab
; Mackie note for each button id 72..127 (0xFF: not sent)
btntab:	.db 0x5F,0x5E,0x5D,0x5C,0x5B,0xFF,0xFF,0x46   ; 72 RECORD PLAY STOP FFWD REW SOLO REC NULL->SHIFT
	.db 0xFF,0x2E,0x2F,0x30,0x31,0x54,0xFF,0xFF   ; 80 INPUTMON BANK< BANK> LOCATE< LOCATE> SET->MARKER
	.db 0xFF,0xFF,0x4A,0x4B,0x4D,0x4E,0xFF,0xFF   ; 88 .. HIGH->READ HIMID->WRITE LOWMID->TOUCH LOW->LATCH
	.db 0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF   ; 96 SELECT 1-8 (computed)
	.db 0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF   ; 104 MUTE 1-8 (computed)
	.db 0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF   ; 112 (FPGA status bits)
	.db 0x59,0x65,0x64,0x36,0x37,0x50,0x51,0x56   ; 120 AUX1 CLICK, AUX2 SCRUB, AUX3 ZOOM, AUX4/ASGN F1/F2, F1 SAVE, F2 UNDO, F3 CYCLE

;@BLOCK host
; ===================================================================
; Mackie Control from the DAW (cable 2): LEDs and fader positions.
; Called with R4 = USB-MIDI header, R6 = status, 0x69 = data 1, R2 = data 2.
; Sysex (display/timecode), CCs (V-pot rings) and meters are ignored.
; ===================================================================
surf_host:
	jnb B_CLASS,sh_r
	mov a,r4
	anl a,#0x0F
	mov r7,a                ; CIN
	mov a,r6
	mov r3,a                ; status
	mov r4,0x69
	mov a,r2
	mov r5,a
	cjne r7,#0x0E,sh_n
	mov a,r3                ; pitch bend: fader position for motor faders
	anl a,#0x0F
	mov r7,a
	add a,#(256 - 8)
	jc sh_r                 ; ch 9 = master: hardware level here, ignore
	ljmp daw_fader
sh_n:	cjne r7,#0x09,sh_off
	mov a,r5
	jnz sh_on
	clr c
	sjmp sh_note
sh_off:	cjne r7,#0x08,sh_r
	clr c
	sjmp sh_note
sh_on:	setb c
sh_note:
	mov a,r3
	anl a,#0x0F
	jnz sh_r                ; Mackie LEDs are on channel 1
	mov a,r4
	ljmp mcu_led
sh_r:	ret

;@BLOCK mcu_led
; LED for Mackie note A, C = on
mcu_led:
	mov r6,a
	clr a
	rlc a
	mov r5,a
	mov a,r6
	add a,#(256 - 0x20)
	jc ml_tab
	mov a,r6
	anl a,#0x07
	mov r4,a
	lcall bitmask
	mov r2,a
	mov a,r6
	anl a,#0x18
	jz ml_rec               ; 0x00-0x07 REC ARM -> REC LEDs 8-15
	cjne a,#0x08,ml_m
	mov dptr,#S_SOLO        ; 0x08-0x0F SOLO
	sjmp ml_bits
ml_m:	cjne a,#0x10,ml_sel
	mov dptr,#S_MUTE        ; 0x10-0x17 MUTE
ml_bits:
	movx a,@dptr
	orl a,r2
	cjne r5,#0,ml_b1
	xrl a,r2
ml_b1:	movx @dptr,a
	ljmp mute_row
ml_rec:	mov a,r4
	add a,#8
	sjmp ml_set
ml_sel:	mov a,r4                ; 0x18-0x1F SELECT -> SELECT LEDs 0-7
ml_set:	mov r6,a
	mov a,r5
	rrc a
	mov a,r6
	ljmp set_led
ml_tab:	mov dptr,#ledtab
ml_t1:	clr a
	movc a,@a+dptr
	cjne a,#0xFF,ml_t2
	ret
ml_t2:	inc dptr
	xrl a,r6
	jz ml_t3
	inc dptr
	sjmp ml_t1
ml_t3:	clr a
	movc a,@a+dptr
	sjmp ml_set

; (Mackie note, US-428 LED) pairs
ledtab:	.db 0x5B,28, 0x5C,29, 0x5E,30, 0x5F,31     ; REW FFWD PLAY RECORD
	.db 0x4A,39, 0x4B,38, 0x4D,37, 0x4E,36     ; READ WRITE TOUCH LATCH -> EQ band LEDs
	.db 0x46,34                                ; SHIFT -> NULL
	.db 0xFF

;@BLOCK leds
; MUTE row (LEDs 16-23) shows the DAW's mute or solo state; SOLO LED 24 = mode
mute_row:
	mov dptr,#S_FLAGS
	movx a,@dptr
	mov r7,a
	mov dptr,#S_MUTE
	jnb acc.0,mr_1
	mov dptr,#S_SOLO
mr_1:	movx a,@dptr
	mov r6,a
	mov a,r7
	jnb acc.1,mr_2          ; INPUT MONITOR: LEDs 1-4 show the monitor mutes
	mov dptr,#S_MMUTE
	movx a,@dptr
	anl a,#0x0F
	xch a,r6
	anl a,#0xF0
	orl a,r6
	mov r6,a
mr_2:	mov a,r6
	mov dptr,#(S_LED + 2)
	movx @dptr,a
	mov a,#2
	lcall led_out
	mov dptr,#(S_LED + 3)   ; LED 24 SOLO = bit 0, LED 25 INPUT MONITOR = bit 1
	movx a,@dptr
	anl a,#0xFC
	mov r6,a
	mov a,r7
	anl a,#0x03
	orl a,r6
	movx @dptr,a
	mov a,#3
	ljmp led_out

;@BLOCK set_led
; LED number A on/off (C)
set_led:
	mov r6,a
	clr a
	rlc a
	mov r5,a
	mov a,r6
	anl a,#0x07
	lcall bitmask
	mov r4,a
	mov a,r6
	rr a
	rr a
	rr a
	anl a,#0x1F
	mov r7,a
	add a,#(S_LED & 0xFF)
	mov dpl,a
	mov dph,#(S_LED >> 8)
	movx a,@dptr
	orl a,r4
	cjne r5,#0,sl_1
	xrl a,r4
sl_1:	movx @dptr,a
	mov a,r7
	; fall through
; write LED latch byte A (0..6) to FPGA 0x2019+A, keeping the firmware's
; own bit in 0x201D (var 0x43/0x3E, as the original EP4 handler does)
led_out:
	mov r0,a
	add a,#(S_LED & 0xFF)
	mov dpl,a
	mov dph,#(S_LED >> 8)
	movx a,@dptr
	cjne r0,#4,lo_1
	anl a,#0xF7
	mov 0x43,a
	orl a,0x3E
lo_1:	xch a,r0
	add a,#0x19
	xch a,r0
	push MPAGE
	mov MPAGE,#0x20
	movx @r0,a
	pop MPAGE
	ret

;@BLOCK bitmask
; A = 0..7 -> 1 << A (clobbers DPTR)
bitmask:
	mov dptr,#bm_t
	movc a,@a+dptr
	ret
bm_t:	.db 0x01,0x02,0x04,0x08,0x10,0x20,0x40,0x80

;@BLOCK monitor
; ===================================================================
; INPUT MONITOR (local, like Tascam's driver): faders 1-4 set the
; zero-latency monitor level of inputs A-D (FPGA mixer channels 0-3, both
; sides), MUTE 1-4 mute them. Levels and mutes are kept when you leave.
; ===================================================================
mon_toggle:
	mov dptr,#S_FLAGS
	movx a,@dptr
	xrl a,#0x02
	movx @dptr,a
	jb acc.1,mt_r           ; leaving: faders 1-4 must pick up the DAW again
	mov dptr,#S_PICK
	movx a,@dptr
	anl a,#0xF0
	movx @dptr,a
mt_r:	ljmp mute_row

; MUTE r4 (0-3) pressed in monitor mode
mon_mute:
	mov a,r4
	mov r7,a
	lcall bitmask
	mov r2,a
	mov dptr,#S_MMUTE
	movx a,@dptr
	xrl a,r2
	movx @dptr,a
	lcall mon_apply
	ljmp mute_row

; set the monitor level of input r7 (0-3) from S_MLEV / S_MMUTE
mon_apply:
	mov a,r7
	lcall bitmask
	mov r2,a
	mov dptr,#S_MMUTE
	movx a,@dptr
	anl a,r2
	mov r6,a                ; non-zero: muted
	mov a,r7
	add a,#(S_MLEV & 0xFF)
	mov dpl,a
	mov dph,#(S_MLEV >> 8)
	movx a,@dptr
	cjne r6,#0,ma_m
	sjmp ma_v
ma_m:	clr a
ma_v:	rr a                    ; level = fader * 0x40
	rr a
	mov r6,a
	anl a,#0x3F
	mov r2,a
	mov a,r6
	anl a,#0xC0
	mov r3,a
	mov a,r7
	rl a
	mov r1,a                ; slot = input*2 (L), +1 (R)
	push 0x01
	push 0x02
	push 0x03
	lcall vol_set
	pop 0x03
	pop 0x02
	pop 0x01
	inc r1
	ljmp vol_set

;@BLOCK fadertab
; FPGA ADC index of faders 1-8 and MASTER (Tascam's table, moved from 0x19EF
; so the free space around it is one piece)
fadertab:
	.db 0x03,0x00,0x01,0x02,0x05,0x07,0x04,0x06,0x08

;@BLOCK queue
; queue a 3-byte MIDI message (r3 r4 r5) for cable 2; dropped if full
queue:	mov dptr,#S_RTAIL
	movx a,@dptr
	mov b,a
	mov dptr,#S_RHEAD
	movx a,@dptr
	mov r1,a
	inc a
	anl a,#0x0F
	cjne a,b,q_1
	ret
q_1:	movx @dptr,a
	mov a,r1
	mov b,#3
	mul ab
	add a,#(S_RING & 0xFF)
	mov dpl,a
	mov dph,#(S_RING >> 8)
	mov a,r3
	movx @dptr,a
	inc dptr
	mov a,r4
	movx @dptr,a
	inc dptr
	mov a,r5
	movx @dptr,a
	ret

;@BLOCK drain
; patch at 0x0518, inside Tascam's EP6 IN code with IN6BUF free: move queued
; messages into the packet being built (IRAM 0x4B = bytes so far)
surf_drain:
	jnb B_CLASS,sd_r
sd_l:	mov a,0x4B
	add a,#(256 - 61)       ; carry if > 60 bytes already
	jc sd_r
	mov dptr,#S_RTAIL
	movx a,@dptr
	mov r1,a
	mov dptr,#S_RHEAD
	movx a,@dptr
	xrl a,r1
	jz sd_r
	mov a,r1
	inc a
	anl a,#0x0F
	mov dptr,#S_RTAIL
	movx @dptr,a
	mov a,r1
	mov b,#3
	mul ab
	add a,#(S_RING & 0xFF)
	mov dpl,a
	mov dph,#(S_RING >> 8)
	movx a,@dptr
	mov r3,a
	swap a
	anl a,#0x0F
	mov r5,a                ; CIN = status >> 4
	inc dptr
	movx a,@dptr
	mov 0x78,a
	inc dptr
	movx a,@dptr
	mov 0x79,a
	mov r7,#2               ; Mackie on cable 2; channel-16 CCs are the knobs: cable 3
	cjne r3,#0xBF,sd_e
	mov r7,#3
sd_e:	lcall EMIT
	sjmp sd_l
sd_r:	mov a,0x4B              ; what the replaced instructions did
	setb c
	ret

;@FIXED
; ===================================================================
; patches into the original code
; ===================================================================
	.org 0x00EA
	ljmp 0x0273             ; skip the EP4 host-command parser (space reused)
	.org 0x0381
	lcall in4_gate
	jnc 0x038B
	ljmp 0x04CB
	nop
	nop
	.org 0x0497
	lcall in4_commit
	nop
	nop
	nop
	.org 0x0A70
	lcall sof_hook
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	.org 0x0080
	; TD_Poll's first act: copy the 9-byte fader index table (was code 0x19EF) to
	; IRAM 0x5D with Keil's generic memcpy. Do it inline; the library (0x0D85..
	; 0x0E69) is then unused and its space reused.
	mov r0,#0x5D
	mov dptr,#fadertab
	mov r7,#9
fcpy:	clr a
	movc a,@a+dptr
	mov @r0,a
	inc r0
	inc dptr
	djnz r7,fcpy
	nop
	nop
	nop
	nop
	nop
	.org 0x141F
	lcall setup             ; main loop's SetupCommand call
	.org 0x1441
	lcall my_poll
	.org 0x04EE
	lcall midi_in           ; Tascam's MIDI IN packer -> ours (space reused)
	.org 0x0510
	lcall midi_in
	.org 0x1268
	lcall cab2_hook         ; USB-MIDI OUT cable 2 -> surface
	jnc 0x12A2
	nop
	.org 0x0518
	lcall surf_drain        ; surface MIDI -> EP6 IN
	.org 0x0A97
	sjmp 0x0AC9             ; 16-bit capture paths are dead (24-bit only):
	.org 0x0B12             ; make that explicit, their space is reused
	sjmp 0x0B44
	.org 0x0BB9
	sjmp 0x0BD7
	nop
