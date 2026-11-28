# TASCAM US-428 8051 firmware: map

These notes cover `us428fw.ihx` from alsa-firmware ("Copyright (c) 2003 Tascam /
TEAC Corporation, distributable under GPL"). It runs on the Cypress AN2131 (EZ-USB)
and is loaded into RAM on every power-up. The full annotated disassembly is in
`us428fw-original.asm` (made with `tools/dis51.py`).

It's Keil C51 code built on Cypress's **EZ-USB Frameworks** (`fw.c`, `periph.c`,
`dscr.a51`). The image covers 0x0000–0x1A10 of the chip's 0x0000–0x1B3F code/data RAM.

## Entry points

| Addr | What |
|---|---|
| 0x0000 → 0x14F0 | reset: clear IRAM, SP=0x79, Keil init table at 0x15FA, then `main` 0x139C |
| 0x0023 → 0x0EBF | UART0 ISR: **MIDI A** (rx ring xdata 0x1A4A, tx ring 0x1A6A) |
| 0x003B → 0x157C | UART1 ISR: **MIDI B** (rx 0x1A5A, tx 0x1A7A) |
| 0x0043 → 0x1700 | USB autovector table: SUDAV 0x1895 (sets GotSUD = bit 20.0+1), **SOF 0x0A4C**, SUTOK 0x186B, SUSP 0x18BC, URES 0x192F; endpoint IRQs unused (`reti` stubs) |

## main (0x139C), Frameworks style

`TD_Init` (0x10CF), then enable USB IRQs and renumerate (`EZUSB_Discon` 0x16DB,
which uses USBCS DISCON/RENUM). The loop: `if GotSUD → SetupCommand (0x0530)`,
suspend handling, then **`TD_Poll` (0x0080)**.

## TD_Init (0x10CF)

- Endpoint valid flags: IN07VAL=0x50 (EP4, EP6 IN), OUT07VAL=0x54 (EP2, EP4, EP6 OUT),
  USBPAIR=0x18 (OUT2/OUT4 double-buffered).
- ISO: OUTISOVAL=0x04 (EP10 OUT), INISOVAL=0x05 (EP8, EP10 IN).
  FIFO starts (units of 4 bytes): OUT10=0x00, IN8=0x4C, IN10=0x98. That's 304 bytes
  each, 912 of 1024 used.
- **FASTXFR=0xD2**: fast ISO transfers. Each `movx` to/from INnDATA/OUTnDATA strobes
  FRD#/FWR# (PORTACFG=0x30), and the FPGA sources or sinks the sample bytes directly.
- UART0 baud from Timer2 (RCAP2=0xFFE8), UART1 from Timer1 (TH1=0xFA): 31,250 baud MIDI.
- Ports: PORTCCFG=0xC3 (RxD0/TxD0, RD#/WR# strobes for the FPGA register bus),
  PORTBCFG=0x0C (RxD1/TxD1). PA6 is pulsed low/high at the end (FPGA reset/PROGRAM?).

## FPGA register bus (8051 xdata 0x2000–0x21FF)

| Reg | Use |
|---|---|
| 0x2014 W | `rate | format | pair`: rate code in var 0x47 (0x08 = 44.1k, 0x09 = 48k); var 0x35 = 0x64 in 16-bit mode, 0 in 24-bit; bit 7 picks input pair C/D for the next ISO read |
| 0x2015 W | command strobe: 0x01 latch frame count, 0x02 start pair readout, 0x10 playback sync, 0x20/0x40/0x80/0x0C surface/ADC sequencing |
| 0x2018 W | serial word port. The host's 32-entry "rate sequence" is written here, one byte at a time (probably codec programming) |
| 0x2019–0x201F W | LED latches (host commands `0x19..0x1F`). 0x201D bit 3 and 0x201F bits 0–3 are driven by the firmware (USB / MIDI activity LEDs) |
| 0x2100+ R | fader ADC values (index map at code 0x19EF → IRAM 0x5D) |
| 0x2110 R | status: bit 3 playback ready, bits 0–2/6–7 button bits |
| 0x2118 R | **frames captured since the last latch**, read every SOF |

## SOF ISR (0x0A4C), runs every 1 ms

1. FPGA[0x2015]=1, `R7 = FPGA[0x2118]` = frames this ms (skip everything if >50).
2. Write rate/format to 0x2014, strobe 0x2015=2. Then `R7*stride` fast-transfer writes to
   **IN8DATA** (inputs A/B). Same again with bit 7 set for **IN10DATA** (C/D).
   Stride is 4 (16-bit, alt 1) or 6 (24-bit).
3. Playback: read OUT10BCH/L. Once the FPGA reports ready (0x2110 bit 3, state in vars
   0x48 and bit 20.4), fast-transfer **every whole frame the host sent** from OUT10DATA
   to the FPGA (needs ≥10×16 bytes). The partial-frame remainder is drained with FISO off.
   **The device doesn't care how many frames per packet the host sends.**
4. Re-arm 0x46=10 (volume-ramp tick) and clear SOF IRQ.

So capture packet size = the unit's own clock, measured each ms. That's exactly what a
USB Audio Class 1.0 **feedback endpoint** needs.

## TD_Poll (0x0080)

- **EP2 OUT** (0x0093): FPGA bitstream. Bytes after the first 72 (the prepad) are
  bit-banged by 0x1835 (PB0 = CCLK, PB1 = DIN, MSB first). After 0x57C3 bytes
  (72 + 22,395) var 0x3A=1 ("FPGA loaded"), which enables surface scanning.
- Calls `0x11EF` (**EP6 OUT** USB-MIDI → UART tx rings, cables 0/1) and the volume ramp
  `0x0F56` (twice).
- **EP4 OUT** host commands (0x00EA): byte pairs `[reg, val]`.
  - reg < 5: a 5-byte volume message `[ch, LH, LL, RH, RL]`. It sets the target
    (xdata 0x1A36), step (0x1AAE), fine step (0x1A9A) and next value (0x1A0E), indexed
    ch*2+side, from the current value (0x1A22). The ramp then writes the FPGA mixer.
    Channels 0–3 are input monitor, 4 is master.
  - 0x14 → var 0x47 + FPGA 0x2014; 0x15 → 0x2015; 0x18 → 0x2018; 0x1D → 0x201D
    (keeps the firmware's bit 3); other <0x20 → FPGA 0x2000+reg.
- Surface (only when var 0x3A): encoder matrix on OUTA/PINSB/PINSC → wheel counters
  xdata 0x1A00–0x1A04. **Only if IN4 isn't busy:** faders from FPGA 0x21xx (hysteresis
  >1) → xdata 0x1A05–0x1A0D, then buttons → IN4BUF. The 21-byte report goes on
  **EP4 IN (0x84)**.
- **EP6 IN**: UART rx rings → USB-MIDI packets (packer 0x07F5, state IRAM 0x29–0x34),
  IN6BC.

## SetupCommand (0x0530–0x07F4), Frameworks

Standard requests only: GET_STATUS, CLEAR/SET_FEATURE, GET_DESCRIPTOR (device 0x12CD
and config via SUDPTR; strings 0x1396 copied by hand: rev-D errata #8),
GET/SET_CONFIGURATION (var 0x45), GET/SET_INTERFACE (var 0x28 = alt; alt 1 sets
16-bit mode via 0x2014). No vendor or class requests.

## Memory use

- IRAM: bits 20.0–20.5 used, **20.6 and 20.7 free**. Bytes 0x21–0x79 used (0x29–0x34
  is the MIDI packer state), stack from 0x7A.
- XDATA vars 0x1A00–0x1AC1. **0x1AC2–0x1B3F free** (126 bytes).
- Free or reclaimable code: 0x0003–0x0022, 0x0026–0x0032, 0x0046–0x007F (unused
  vectors), the whole old SetupCommand 0x0530–0x07F4, descriptors 0x12CD–0x139B, and
  helpers 0x1758–0x17A6, 0x17F4–0x1834, 0x1975–0x198F, 0x19D3–0x19EE, 0x19F8–0x19FF
  (only reachable from SetupCommand).

## What us428-class changes (firmware v3)

Patch sites (build.py checks the original bytes before patching):

| Addr | Was | Now |
|---|---|---|
| 0x0080 | TD_Poll: fader table copy via Keil's generic memcpy | inline 9-byte copy from `fadertab` (the table moved out of 0x19EF) |
| 0x00EA | EP4 host-command parser | `ljmp 0x0273`: bypassed, its 390 bytes reused |
| 0x0381 | "IN4 busy?" | `in4_gate`: in class mode always scan the surface |
| 0x0497 | `IN4BC = 21` | `in4_commit`: class mode → `surf_scan` (Mackie Control) |
| 0x04EE, 0x0510 | `lcall 0x07F5` MIDI IN packer | `lcall midi_in`: compact rewrite, same IRAM state bytes |
| 0x0518 | start of the IN6BC commit | `surf_drain`: queued surface messages → EP6 IN (cable 2 Mackie, cable 3 knobs) |
| 0x0A70 | SOF frame-count read | `sof_hook`: same, plus feedback EP 0x89 and a 16 ms tick |
| 0x0A97, 0x0B12, 0x0BB9 | 16-bit tests | unconditional jumps; the 16-bit paths' space is reused |
| 0x1268 | cable ≥ 2 test in the EP6 OUT loop | `cab2_hook`: cable 2 → `surf_host` (LEDs, fader positions) |
| 0x141F | `lcall 0x0530` SetupCommand | `lcall setup` (new) |
| 0x1441 | `lcall TD_Poll` | `my_poll`: TD_Poll + class switch + MASTER volume |

Removed, with their space reused: old SetupCommand, descriptors, FindConfig/FindString,
the Keil MIDI packer (0x07F5–0x0A4B, 0x1447–0x14EF, 0x1909–0x192E), the Keil generic
pointer helpers only it used (0x0C9E–0x0D05, 0x0D3C–0x0D73), Keil's generic memcpy
(0x0D85–0x0E69, only called from 0x0090), the fader index table (0x19EF, now
`fadertab`), and the 16-bit ISO paths.
After start-up, the Keil init table's RAM (0x15FA–0x1675) holds the surface state
(0x1600–0x1668, including the INPUT MONITOR levels and mutes at 0x1664–0x1668).

The new code is in relocatable blocks (`;@BLOCK` in patch.asm). build.py tries
many block orders and keeps the one that leaves the largest single free hole, so
nothing needs splitting by hand. Build v3: 77 bytes free, 48 of them in one piece.

Mixer: slot = channel×2 + side, level = fader×0x40 (as us428control does).
Channels 0–3 are inputs A–D (INPUT MONITOR), channel 4 is the output (MASTER).
