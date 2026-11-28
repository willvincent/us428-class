# us428-class: TASCAM US-428 as a class-compliant USB audio/MIDI device

This turns the TASCAM US-428 into a **standard USB Audio + USB MIDI device**, so
macOS's built-in drivers handle it. No audio driver, kernel extension or Core Audio
plug-in is involved.

- **Audio:** 4 inputs (A/B and C/D as two stereo streams), 2 outputs, 24-bit,
  44.1 or 48 kHz
- **MIDI:** both MIDI IN/OUT ports
- **Control surface:** works as a **Mackie Control** surface on a third MIDI port.
  Faders, transport, bank, REC/SELECT/MUTE/SOLO, jog wheel, PAN and the LEDs all
  map automatically in Reaper (and other Mackie-compatible DAWs), with no driver.
- **MASTER fader** sets the output level, as it did with Tascam's driver

**Status: first version, tested in an emulator, not yet on hardware.** See
[Testing on hardware](#testing-on-hardware).

## How it works

The US-428 has no firmware storage. Every time it's powered on, the computer has
to load the 8051 microcontroller's program and the FPGA's configuration.
This project:

1. **Patches Tascam's own 8051 firmware** (GPL-distributable, from
   alsa-firmware). It replaces only its USB request handling and descriptors, and
   adds a few hooks. Tascam's FPGA design and audio data path are untouched. The
   firmware map is in `docs/FIRMWARE_MAP.md`.
2. Adds a **USB Audio feedback endpoint**. Every millisecond the firmware already
   reads how many frames the unit captured. Summed over 256 ms, that tells macOS
   the unit's real clock rate, so playback stays in sync without clicks.
3. Ships **`us428-boot`**, a small loader that runs when the unit is powered on
   (launchd starts it automatically). It uploads the firmware and the FPGA
   design, tells the unit to switch, and exits. The unit then reconnects as
   "US-428", a standard audio + MIDI device.

```
power on → 1604:8000 (bare chip) ──us428-boot uploads firmware──►
           1604:8001 v1.01 (boot mode) ──FPGA bitstream on EP2, then "switch"──►
           1604:8001 v2.01  USB Audio Class 1.0 + USB MIDI  ◄── macOS's own drivers
```

**It can't damage the unit.** Everything lives in the unit's RAM. Switching it off
and on always brings back the original state.

## Build

```sh
xcode-select --install          # if you haven't
brew install libusb pkg-config
make
```

`make test` runs the firmware in the included 8051 emulator (Python 3, no other
dependencies): USB/audio/MIDI checks, then the control-surface checks, including a
replay of the messages Reaper sends a Mackie surface. You don't need to rebuild the firmware: `out/us428fw-class.ihx` is
included. Rebuilding it (`make firmware`) needs the `as31` assembler.

## Testing on hardware

If you installed the earlier user-space driver (us428-mac), uninstall it first
(`sudo scripts/uninstall.sh` in that folder). `make install` below also removes it.

**1. Boot it by hand from the build folder.** Power the US-428 off and on, then:

```sh
sudo ./build/us428-boot -v -f build
```

Expected output:

```
US-428: unbooted (1604:8000)
uploading 8051 firmware (6971 bytes)
US-428: boot mode
boot-mode firmware v2, FPGA not loaded
sending prepad (72 bytes)
sending FPGA bitstream (22395 bytes)
FPGA loaded
US-428: class compliant
ready: macOS should now list "US-428" as an audio and MIDI device
```

**2. Check that macOS sees it:**

- **System Information → USB**: "US-428", version 2.01.
- **Audio MIDI Setup**: an audio device "US-428" with inputs and outputs. Set the
  format to 48 kHz or 44.1 kHz. Then open **Window → Show MIDI Studio**; there
  should be a "US-428" device with three ports (MIDI A, MIDI B, Control Surface).

**3. Try audio.** Push the **MASTER fader up**: it's the output level, and at the
bottom the output is silent. Play something to the US-428, then record inputs A–D
in any app (QuickTime, GarageBand, your DAW). Leave it playing for a few minutes and
listen for clicks or drift.

**4. Try MIDI** in and out on both ports.

**5. Try the control surface in Reaper:** see [below](#control-surface-in-reaper).

**6. If all good, install** so it happens by itself at every power-on:

```sh
sudo make install
```

### What to send back if something goes wrong

- the full output of step 1 (add `-v` again for more detail)
- `system_profiler SPUSBDataType | grep -B2 -A14 -i "us-428\|tascam"`
- `log show --last 5m --predicate 'eventMessage CONTAINS[c] "usb" AND eventMessage CONTAINS[c] "audio"' | tail -50`
- what you heard (nothing / clicks / noise / works)

For the control surface, also say which controls do nothing or do the wrong thing.
In particular, a knob or wheel turning the wrong way is a one-line fix.

**The first hardware question is the feedback endpoint.** If playback works but
clicks every few seconds or minutes, that's the clock sync, and I'll tune it from
your logs.

## Control surface in Reaper

The US-428 shows up with three MIDI ports: **MIDI A**, **MIDI B** and **Control
Surface**. (macOS may label them "Port 1–3" instead; the third one is the surface.)
The firmware turns the surface into a standard Mackie Control unit by itself.

**Setup:**

1. Open **Reaper → Settings → Audio → MIDI Devices**. Leave the US-428 **Control
   Surface** port's input and output **disabled** there, because the control surface
   opens it itself. MIDI A and B can be enabled as normal.
2. Open **Settings → Control/OSC/web → Add**, choose **Mackie Control Universal**,
   set both MIDI input and output to the US-428 **Control Surface** port, and click
   OK.

**What does what:**

| US-428 | Reaper (via Mackie Control) |
|---|---|
| Faders 1–8 | volume of the 8 tracks in the current bank |
| MASTER fader | hardware output level (not sent to Reaper) |
| BANK ◀ / ▶ | previous / next 8 tracks |
| LOCATE ◀ / ▶ | shift the bank by one track |
| REW / FFWD | previous / next marker |
| STOP, PLAY, RECORD | transport (PLAY and RECORD LEDs follow Reaper) |
| SET | insert marker |
| SELECT 1–8 | select track (LEDs follow Reaper). The selected track gets the PAN knob |
| REC + SELECT 1–8 | arm track for recording (REC LEDs follow Reaper) |
| MUTE 1–8 | mute (LEDs follow Reaper) |
| SOLO | switches the MUTE row to solo, and its LEDs then show solo. Press again to go back |
| PAN knob | pan of the selected track |
| Jog wheel | scrub / move the play cursor |
| HIGH / HI-MID / LOW-MID / LOW | automation mode READ / WRITE / TOUCH / LATCH (LEDs show the mode) |
| NULL | SHIFT modifier |
| F1–F3, AUX 1–4, ASGN | Mackie F1–F8: assign any Reaper action to them |

**Faders without motors.** Reaper expects Mackie faders to move by themselves. The
US-428's can't, so after a bank change a fader is usually somewhere other than
its new track's level. To stop levels jumping, the firmware **ignores a fader until
you move it past the track's real level**, and then it takes over smoothly ("pick
up"). If a fader seems to do nothing, move it up and down through its range once.

Not used yet: the EQ GAIN/FREQ/Q knobs, INPUT MONITOR and the Mackie displays
(the US-428 has none, so display messages are ignored).

## Not done yet

- **Input monitoring** (zero-latency direct monitoring from the INPUT MONITOR
  button) isn't wired up yet.
- **24-bit only.** The FPGA can't mix 16- and 24-bit streams, and 24-bit is the
  better choice.
- **Still needs the loader at power-on.** Making it boot entirely by itself (no
  software on the Mac at all, and it would work on iPad, Linux and Windows too)
  means replacing the unit's small boot EEPROM chip ("path B").

## Files

| Path | What |
|---|---|
| `firmware/patch.asm` | the firmware changes (8051 assembly) |
| `firmware/gen_desc.py` | USB descriptors |
| `firmware/build.py` | assembles and merges into Tascam's image; refuses to touch anything not proven unused |
| `out/us428fw-class.ihx` | the built firmware |
| `loader/` | `us428-boot` |
| `sim/` | 8051 + EZ-USB + FPGA emulator, `test_firmware.py` (USB/audio/MIDI) and `test_surface.py` (control surface, Reaper replay) |
| `docs/FIRMWARE_MAP.md`, `docs/us428fw-original.asm` | the reverse-engineered map and annotated disassembly of Tascam's firmware |
| `tools/dis51.py` | the disassembler |

## Credits and license

GPL-2.0-or-later (see `COPYING`).

- Tascam's 8051 firmware and FPGA bitstream: "Copyright (c) 2003 Tascam / TEAC
  Corporation. Distributable under GPL." (alsa-firmware).
- Protocol knowledge: Karsten Wiese's Linux `snd-usb-usx2y` driver and `usx2yloader`,
  and Rui Nuno Capela's `us428control` (button and LED numbering).
- Mackie Control behaviour checked against Reaper's own `csurf_mcu.cpp`
  (reaper-sdk).
