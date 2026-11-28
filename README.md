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
  The EQ GAIN/FREQ/Q knobs are on a fourth port ("Knobs") for MIDI learn.
- **MASTER fader** sets the output level, as it did with Tascam's driver
- **INPUT MONITOR**: zero-latency monitoring of inputs A–D, with levels set on
  faders 1–4, as with Tascam's driver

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

### Before the first session

Build (`make`) on the Mac first, and **don't run `make install` yet**. Have Reaper
ready, plus something to plug into input A (a mic or a guitar) and headphones or
speakers on the outputs. The session goes in this order, and each step only
needs the one before it:

| Step | Command | Proves |
|---|---|---|
| 0. Is the hardware OK? | `sudo ./build/us428-boot -T -f build` | the unit, its FPGA and every control work, using **Tascam's own, unmodified firmware** |
| 1. Boot by hand | `sudo ./build/us428-boot -d -v -f build` | my firmware loads and switches to class mode |
| 2–6. macOS, audio, MIDI, Reaper | see below | the actual result |
| If anything's off | `sudo scripts/collect-diagnostics.sh --boot` | one text file to send me |

**Step 0, hardware test (`-T`).** Run it, then switch the US-428 off and on when
asked. It loads Tascam's original firmware, not mine, so if something fails here,
it's the unit (or the new power supply), not this project. It:

- loads the FPGA, then lights each LED in turn (watch they all come on);
- records 3 s from inputs A–D and prints the measured sample clock (it should
  read close to 48000 Hz) and the peak level per input. Make some noise into A;
- then shows every control live: press each button, move each fader and turn each
  knob, and check that the name on screen matches the control. The MASTER fader
  also sets the output level. Press Ctrl-C to finish.

Switch the unit off and on again before step 1.

**`-d` (diagnostics)** prints the USB descriptors and the firmware's status at
every stage, so if step 1 fails, its output usually says exactly where.

**`scripts/collect-diagnostics.sh`** writes a single
`us428-diagnostics-<date>.txt` file to the Desktop, containing the system
version, the boot log, the USB tree, what Core Audio and Core MIDI see, and
recent USB audio kernel messages. Add `--boot` (and power-cycle the unit when
asked) to also record a boot with `-d`. Send me that file.

### Steps

If you installed the earlier user-space driver (us428-mac), uninstall it first
(`sudo scripts/uninstall.sh` in that folder). `make install` below also removes it.

**1. Boot it by hand from the build folder.** Power the US-428 off and on, then:

```sh
sudo ./build/us428-boot -v -f build        # add -d for the full diagnostics
```

Expected output:

```
US-428: unbooted (1604:8000)
uploading 8051 firmware (… bytes)
US-428: boot mode
boot-mode firmware v3, FPGA not loaded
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
  should be a "US-428" device with four ports (MIDI A, MIDI B, Control Surface,
  Knobs).

**3. Try audio.** Push the **MASTER fader up**: it's the output level, and at the
bottom the output is silent. Play something to the US-428, then record inputs A–D
in any app (QuickTime, GarageBand, your DAW). Leave it playing for a few minutes and
listen for clicks or drift.

**4. Try MIDI** in and out on both ports, then **INPUT MONITOR**: press it, raise
fader 1 and you should hear input A directly, with no latency.

**5. Try the EQ knobs**: a MIDI monitor app (such as snoize MIDI Monitor)
should show CCs 16–18 on channel 16 from the Knobs port.

**6. Try the control surface in Reaper:** see [below](#control-surface-in-reaper).

**7. If all good, install** so it happens by itself at every power-on:

```sh
sudo make install
```

### What to send back if something goes wrong

- the file from `sudo scripts/collect-diagnostics.sh --boot`
- the output of step 0 (`-T`) if anything there looked wrong
- what you heard (nothing / clicks / noise / works)

For the control surface, also say which controls do nothing or do the wrong thing.
In particular, a knob or wheel turning the wrong way is a one-line fix.

**The first hardware question is the feedback endpoint.** If playback works but
clicks every few seconds or minutes, that's the clock sync, and I'll tune it from
your logs.

## Control surface in Reaper

The US-428 shows up with four MIDI ports: **MIDI A**, **MIDI B**, **Control
Surface** and **Knobs**. (macOS may label them "Port 1–4" instead; the third is
the surface.)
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
| Jog wheel | move the play cursor (scrub with AUX 2) |
| HIGH / HI-MID / LOW-MID / LOW | automation mode READ / WRITE / TOUCH / LATCH (LEDs show the mode) |
| NULL | SHIFT modifier |
| F1 / F2 / F3 | save project / undo / loop (cycle) on or off |
| AUX 1 / AUX 2 / AUX 3 | metronome on/off / jog wheel scrubs / zoom (Mackie CLICK, SCRUB, ZOOM) |
| AUX 4, ASGN | Mackie F1, F2: assign any Reaper action to them (see below) |
| EQ GAIN / FREQ / Q | on the **Knobs** port: assign them to anything with MIDI learn |
| INPUT MONITOR | local monitor mode, see below. Not sent to Reaper |

**AUX 4 and ASGN** send Mackie F1/F2. Reaper treats those as "go to marker 1/2"
only if you tick that option in the Mackie setup. Otherwise you can bind them in
**Actions → Show action list**.

**EQ knobs.** Reaper's Mackie mode gives an encoder nothing except pan, so the
three EQ knobs appear on their own port as relative CCs 16, 17 and 18 on MIDI
channel 16 (1 = one step clockwise, 65 = one step anticlockwise). To use them,
enable the **Knobs** input in Settings → Audio → MIDI Devices. Then, in any FX,
click a parameter, choose **Param → Learn**, turn the knob, and set the mode to
**Relative 2**. This works for a ReaEQ band, for example. In the Actions list,
"Learn" works the same way for actions like zoom or nudge.

**INPUT MONITOR** is the same zero-latency monitoring Tascam's mixer panel
offered: the inputs go straight to the outputs inside the unit, with no trip
through the Mac. Press INPUT MONITOR (its LED lights). Faders 1–4 then set
how loud inputs A–D are in the outputs, and MUTE 1–4 mute them (the MUTE LEDs
show it). Faders 5–8 and everything else still control Reaper. Press INPUT
MONITOR again to go back: faders 1–4 control Reaper again, after the usual
pick-up, and the monitor levels stay as you left them. The monitor levels
start at zero at power-on. (If you hear the inputs in the outputs before touching
INPUT MONITOR, please tell me: that would be the FPGA's own default, which I can
only see on hardware.) If you monitor this way, turn off record monitoring for those tracks
in Reaper, or you'll hear each input twice.

**Faders without motors.** Reaper expects Mackie faders to move by themselves. The
US-428's can't, so after a bank change a fader is usually somewhere other than
its new track's level. To stop levels jumping, the firmware **ignores a fader until
you move it past the track's real level**, and then it takes over smoothly ("pick
up"). If a fader seems to do nothing, move it up and down through its range once.

The Mackie display messages are ignored, because the US-428 has no display.

## Not done yet

- **24-bit only.** The FPGA can't mix 16- and 24-bit streams, and 24-bit is the
  better choice.
- **Still needs the loader at power-on.** Making it boot entirely by itself (no
  software on the Mac at all, and it would work on iPad, Linux and Windows too)
  means replacing the unit's small boot EEPROM chip ("path B"). See
  [docs/PATH_B.md](docs/PATH_B.md).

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
| `tools/mkeeprom.py`, `docs/PATH_B.md` | path B: boot EEPROM image (`make eeprom`) and the write-up |

## Credits and license

GPL-2.0-or-later (see `COPYING`).

- Tascam's 8051 firmware and FPGA bitstream: "Copyright (c) 2003 Tascam / TEAC
  Corporation. Distributable under GPL." (alsa-firmware).
- Protocol knowledge: Karsten Wiese's Linux `snd-usb-usx2y` driver and `usx2yloader`,
  and Rui Nuno Capela's `us428control` (button and LED numbering).
- Mackie Control behaviour checked against Reaper's own `csurf_mcu.cpp`
  (reaper-sdk).
