# Path B: a US-428 that boots by itself

**Goal:** power on the US-428 and it appears as a class-compliant "US-428"
audio + MIDI device, with no loader on the computer. That would make it work on
any Mac, iPad, Linux or Windows machine (Windows still has the feedback caveat).

**Verdict: feasible.** It needs one 8-pin EEPROM chip swapped for a 32 KB one
(about 1 USD, a 24LC256 or equivalent), possibly one pin re-strapped, and a
modest firmware addition. Nothing about the AN2131, the board's wiring or the
image sizes rules it out. Boot to "US-428" takes about 3 s.

What I can't know without the board open: which EEPROM package is fitted,
and how its address pins are wired. See [What to look at on the
board](#what-to-look-at-on-the-board).

## How the AN2131 boots (EZ-USB TRM v1.9, sections 4.10 and 5.5–5.8)

At power-on, before the 8051 runs, the USB core probes its I2C bus for an EEPROM:

1. It tries device address **000** with a "read current address" command
   (control byte 1010 000 1). An ACK means a small EEPROM with **1-byte
   addresses**: 24LC00 (16 B), 24LC01 (128 B), 24LC02 (256 B).
2. Otherwise it tries address **001** (1010 001 1). An ACK means an EEPROM with
   **2-byte addresses**: 24LC32/64 and up, such as 24LC128 and 24AA256.
3. It reads the first byte:
   - **0xB0**: load only VID/PID/DID from the EEPROM, then enumerate with them.
     The firmware still has to be downloaded by the host. **This is what the
     US-428 has today:** it appears as 1604:8000, Tascam's IDs, not Cypress's
     default 0547:2131.
   - **0xB2**: load the firmware from the EEPROM into RAM, then start the 8051 with
     RENUM = 1, so our firmware handles USB from the first request.
   - Anything else, or no EEPROM: enumerate with Cypress's default IDs.

**B2 format:** `0xB2, VID L/H, PID L/H, DID L/H`, then records of
`[length H, length L, address H, address L, data…]`. A record holds at most 1,023
bytes (length H ≤ 0x03). It can load **only 0x0000–0x1B3F** (code/data RAM) and
CPUCS. The last record has bit 7 of length H set, and is always
`80 01 7F 92 00`: write 0 to CPUCS, which starts the 8051.

**I2C speed:** 90.9 kHz, about 11 µs per bit. The same controller (I2CS at
0x7FA5, I2DAT at 0x7FA6) is available to the 8051 afterwards. Tascam's firmware
never touches it, so the boot EEPROM is the only thing on the bus.

**Important:** a 24LC00 answers at *all eight* sub-addresses, so you can't just
add a second chip next to it. The original has to come out.

## Size budget

`tools/mkeeprom.py` builds the image from the current firmware. Its output for
firmware v3:

```
firmware :  6768 bytes in 5 run(s) -> B2 part 6824 bytes (0x0000-0x1AA7)
FPGA     : 22395 bytes -> 0x2000-0x7782
used     : 29227 of 32768 bytes, 2173 spare
I2C time : about 2.9 s at the AN2131's 90.9 kHz (0.7 s firmware, 2.2 s FPGA)
```

| EEPROM | Size | Fits? |
|---|---|---|
| 24LC64 | 8 KB | firmware only. The FPGA would still need the loader |
| 24LC128 | 16 KB | no |
| **24LC256** (24AA256, 24FC256, AT24C256, M24256) | **32 KB** | **yes, about 2 KB spare** |
| 24LC512 | 64 KB | yes, plenty of room |

I checked that the B2 records decode back to exactly the firmware image, and
that the FPGA section is byte-for-byte what `us428-boot` sends today (compared
against the loader's own C parser).

The FPGA section sits at the fixed offset 0x2000, so the firmware can find it
without parsing the B2 records: `'U428'`, length, a 16-bit checksum, then the
22,395 bitstream bytes. The 72-byte prepad isn't stored, because the firmware
ignores it anyway.

## Loading the FPGA from the EEPROM

This turned out simple. Tascam's EP2 handler (0x0093–0x00E0) does no
PROGRAM/INIT/DONE handshake. It skips the first 72 bytes it receives, passes
every later byte to `L1835` (which bit-bangs it into the FPGA on port B, in
`OUTB`/`OEB` bits 0x13), and sets var 0x3A ("FPGA loaded") at byte count 0x57C3
(72 + 22,395). The FPGA must configure itself from that serial stream at
power-on.

A standalone build therefore needs, at start-up, before connecting to USB:

1. I2C random read of 0x2000: START, 0xA2, 0x20, 0x00, repeated START, 0xA3.
   Check the magic and length.
2. A sequential read of the 22,395 bytes (the 24LC256 auto-increments), calling
   `L1835` for each one and summing as it goes. LASTRD goes on the final byte,
   then STOP.
3. If the checksum matches, set 0x3A = 1 and run `class_init` (48 kHz, alt
   settings, etc.), then connect with the class descriptors (1604:8001,
   bcdDevice 2.01). The Mac loader sees "class compliant" and does nothing.
4. If there's no FPGA section, or the checksum fails: connect in today's boot
   mode, so the loader can still finish the job (a firmware-only 24LC64 also
   works this way).

Estimated size: 70–90 bytes for the I2C reader. There's room: the current
build has 77 bytes free, and a standalone build doesn't need the host-side
FPGA upload path or the boot-mode descriptors, which frees roughly 100 bytes
more. The emulator can test all of it: I'd add an I2C EEPROM model to
`sim/us428sim.py` and boot the image produced by `mkeeprom.py`, exactly as the
core would.

## Programming the chip

Two ways, either fine:

- **External programmer (simplest):** a CH341A USB programmer with an
  SOIC-8 clip or a DIP socket (about 10 USD) writes `out/us428-eeprom.bin`
  before you fit the chip.
- **In circuit, from the Mac:** a blank chip reads 0xFF, so the unit enumerates
  as Cypress's default 0547:2131. A `us428-boot --program-eeprom` mode would
  recognise that ID (only when asked, since other Cypress dev boards use it
  too), upload a tiny EEPROM-writer firmware, and write and verify the image in
  64-byte pages (about 3 s). This needs WP tied low on the board.

## Recovery

A bad image can't damage anything, but the core loads it at every power-on
before any software gets a say. To recover, the EEPROM has to be kept from
answering: pull the chip from its socket, or hold SDA low with a jumper while
powering on. Then the unit appears as 0547:2131 and can be reprogrammed in
circuit. **I recommend fitting a DIP-8 socket or a removable adapter.** Keep the
original chip: putting it back restores the unit to factory state exactly.

A softer escape is possible too: the firmware could skip the FPGA load and come
up in boot mode when a button is held at power-on. Whether the button matrix
can be read before the FPGA is configured needs checking on hardware.

## What to look at on the board

When the unit is open for the power supply anyway, a photo of the area around
the AN2131 (the 44-pin square Cypress chip) would settle this. In particular:

1. **The EEPROM's marking and package**: 8-pin DIP, SOIC-8, TSSOP-8, MSOP or
   SOT-23-5, and whether it's socketed. It's an 8-pin (or 5-pin) chip whose
   pins 5 and 6 go to the AN2131's SDA and SCL.
2. **Pins 1, 2, 3 and 7** (A0, A1, A2, WP on 24xx parts). The 24LC256 must
   see **A0 = 1, A1 = 0, A2 = 0**. If pin 1 is tied to ground (normal for a
   24LC01/02 footprint), it has to be lifted and tied to VCC (pin 8). A 24LC00
   footprint often leaves pins 1–3 unconnected, which reads as 0, so pin 1 still
   needs a wire to VCC. **WP (pin 7)** should go to ground for in-circuit
   programming.
3. The pull-up resistors on SDA/SCL (2.2–4.7 kΩ per the TRM). They're surely
   there already, since the chip boots today.

Standard 24xx pinout: 1 A0, 2 A1, 3 A2, 4 VSS, 5 SDA, 6 SCL, 7 WP, 8 VCC.

## Work remaining

| Piece | Effort | Status |
|---|---|---|
| EEPROM image builder (`tools/mkeeprom.py`) | small | **done**, verified |
| Emulator: I2C controller + 24LC256 model, B2 boot | small | to do |
| Firmware: standalone start-up (FPGA from EEPROM, straight to class mode) | medium | to do |
| Loader: `--program-eeprom` + writer firmware (optional with a CH341A) | medium | to do |
| Hardware: identify the chip and re-strap A0 | your side | after you look |

**Order to do it in:** get path A working on the hardware first. Path B reuses
all of it (same firmware, same descriptors, same FPGA path). The only new risk
is the start-up code, which the emulator can test fully before any chip is
touched.

## Sources

- Cypress EZ-USB Technical Reference Manual (AN2131 family), v1.9/v1.10:
  section 4.10 and Tables 4-2/4-3 (EEPROM addressing and straps), sections 5.5–5.8
  and Table 5-8 (B0/B2 boot and record format), Figure 4-7 (I2CS/I2DAT).
  https://www.infineon.com/assets/row/public/documents/24/44/infineon-an2131-trm-usermanual-en.pdf
- Tascam firmware disassembly: `docs/us428fw-original.asm` (EP2 handler at
  0x0093, `L1835`).
