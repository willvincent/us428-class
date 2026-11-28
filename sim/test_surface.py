#!/usr/bin/env python3
"""Control surface (Mackie Control on USB-MIDI cable 2) and MIDI IN packer
tests on the emulated US-428."""
import os, random, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', 'firmware'))
from test_firmware import boot, FW, ORIG

fails = 0
def check(cond, what):
    global fails
    print(('  ok   ' if cond else '  FAIL ') + what)
    if not cond: fails += 1

def class_mode():
    d = boot(FW)
    d.get_descriptor(1, length=18)
    d.cpu.iram[0x3A] = 1                 # pretend the FPGA bitstream is in
    d.setup(0x40, 0xC1)
    d.run_ms(40)
    d.midi_in_packets()
    return d

def surface(d):
    """surface packets (cable 2) seen since the last call"""
    return [bytes(p) for p in d.midi_in_packets() if p[0] >> 4 == 2]

def poll(d, ms=6):
    d.run_ms(ms)
    return surface(d)

def poll_all(d, ms=6):
    """surface and knobs packets (cables 2 and 3)"""
    d.run_ms(ms)
    return [bytes(p) for p in d.midi_in_packets() if p[0] >> 4 in (2, 3)]

def feed_uart(d, uart, data):
    for b in data:
        d.uart_rx[uart].append(b)
        reg = 0x98 if uart == 0 else 0xC0
        d.cpu.sfr[reg] |= 0x01
        d.run(700)
    d.run_ms(4)

def host_send(d, *packets):
    d.host_out(6, b''.join(bytes(p) for p in packets))
    d.run_ms(4)

# ------------------------------------------------------------------ MIDI IN
def random_stream(rng, n):
    out = []
    status = None
    for _ in range(n):
        r = rng.random()
        if r < 0.08:
            out.append(rng.choice([0xF8, 0xFA, 0xFC, 0xFE]))          # real-time, anywhere
        elif r < 0.12:
            sx = [0xF0] + [rng.randrange(128) for _ in range(rng.randrange(0, 9))] + [0xF7]
            out += sx; status = None
        elif r < 0.16:
            out += rng.choice([[0xF1, rng.randrange(128)], [0xF2, 1, 2], [0xF3, 5], [0xF6]]); status = None
        else:
            if status is None or rng.random() < 0.4:
                status = rng.choice([0x80, 0x90, 0xA0, 0xB0, 0xC0, 0xD0, 0xE0]) | rng.randrange(16)
                out.append(status)
            n_data = 1 if status & 0xE0 == 0xC0 else 2
            out += [rng.randrange(128) for _ in range(n_data)]
    return out

def reference_packets(stream, cable):
    """USB-MIDI 1.0 packetisation of a byte stream (independent model)"""
    pk = []; rs = 0; buf = []; need = 0; sysex = False
    def emit(cin, b):
        b = list(b) + [0] * (3 - len(b))
        pk.append(bytes([cable << 4 | cin] + b))
    for x in stream:
        if x >= 0xF8: emit(0xF, [x]); continue
        if x == 0xF0: sysex = True; buf = [x]; continue
        if sysex:
            if x == 0xF7:
                buf.append(x); emit(4 + len(buf), buf); buf = []; sysex = False; continue
            if x & 0x80: sysex = False; buf = []
            else:
                buf.append(x)
                if len(buf) == 3: emit(4, buf); buf = []
                continue
        if x & 0x80:
            need = 2 if x & 0xE0 == 0xC0 else 3
            if x >= 0xF0: need = {0xF1: 2, 0xF3: 2, 0xF2: 3}.get(x, 1)
            rs = x if x < 0xF0 else 0
            buf = [x]
            if need == 1: emit(5, buf); buf = []
            continue
        if not buf:
            if not rs: continue
            buf = [rs]; need = 2 if rs & 0xE0 == 0xC0 else 3
        buf.append(x)
        if len(buf) == need:
            emit(buf[0] >> 4 if buf[0] < 0xF0 else need, buf); buf = []
    return pk

def test_midi_in():
    print('== MIDI IN packer (rewritten) vs reference and vs Tascam original')
    rng = random.Random(428)
    for uart in (0, 1):
        stream = random_stream(rng, 120)
        new = boot(FW); new.get_descriptor(1, length=18); new.midi_in_packets()
        old = boot(ORIG); old.get_descriptor(1, length=18); old.midi_in_packets()
        feed_uart(new, uart, stream)
        feed_uart(old, uart, stream)
        pn = [bytes(p) for p in new.midi_in_packets()]
        po = [bytes(p) for p in old.midi_in_packets()]
        ref = reference_packets(stream, uart)
        check(pn == ref, 'UART%d: %d bytes -> %d packets, matches USB-MIDI 1.0 model' % (uart, len(stream), len(pn)))
        if pn != ref:
            for i, (a, b) in enumerate(zip(pn, ref)):
                if a != b: print('     first diff at %d: got %s want %s' % (i, a.hex(), b.hex())); break
        # Tascam's packer differs only in corner cases; report how close we are
        same = sum(1 for a, b in zip(pn, po) if a == b)
        print('     original firmware: %d packets, %d identical in order' % (len(po), same))
    # plain messages must match the original exactly
    msgs = [0x90, 60, 100, 0x80, 60, 0, 0xB3, 7, 127, 0xC5, 12, 0xE0, 0, 64, 0x91, 62, 90, 64, 91]
    new = boot(FW); new.get_descriptor(1, length=18); new.midi_in_packets()
    old = boot(ORIG); old.get_descriptor(1, length=18); old.midi_in_packets()
    feed_uart(new, 0, msgs); feed_uart(old, 0, msgs)
    pn = [bytes(p) for p in new.midi_in_packets()]; po = [bytes(p) for p in old.midi_in_packets()]
    check(pn == po and len(pn) == 7, 'notes/CC/program/bend/running status identical to Tascam firmware')

# ------------------------------------------------------------------ surface
def test_surface():
    print('== control surface -> Mackie Control (cable 2)')
    d = class_mode()
    check(poll(d) == [], 'nothing sent while idle')

    d.press(73); p = poll(d)
    check(p == [bytes([0x29, 0x90, 0x5E, 0x7F])], 'PLAY pressed -> note 0x5E on: %s' % [x.hex() for x in p])
    d.press(73, False); p = poll(d)
    check(p == [bytes([0x29, 0x90, 0x5E, 0x00])], 'PLAY released -> velocity 0')

    for bid, note, name in ((72, 0x5F, 'RECORD'), (74, 0x5D, 'STOP'), (76, 0x5B, 'REW'), (75, 0x5C, 'FFWD'),
                            (81, 0x2E, 'BANK<'), (82, 0x2F, 'BANK>'), (127, 0x56, 'F3->CYCLE'), (120, 0x59, 'AUX1->CLICK'), (90, 0x4A, 'HIGH->READ')):
        d.press(bid); p = poll(d); d.press(bid, False); poll(d)
        check(p == [bytes([0x29, 0x90, note, 0x7F])], '%s -> note 0x%02X' % (name, note))

    d.press(99); p = poll(d); d.press(99, False); poll(d)
    check(p == [bytes([0x29, 0x90, 0x1B, 0x7F])], 'SELECT 4 -> Mackie SELECT 4 (0x1B)')
    d.press(78); poll(d)
    check(poll(d) == [], 'REC alone sends nothing (modifier)')
    d.press(97); p = poll(d); d.press(97, False); d.press(78, False); poll(d)
    check(p == [bytes([0x29, 0x90, 0x01, 0x7F])], 'REC + SELECT 2 -> REC ARM 2 (0x01)')

    d.press(104); p = poll(d); d.press(104, False); poll(d)
    check(p == [bytes([0x29, 0x90, 0x10, 0x7F])], 'MUTE 1 -> Mackie MUTE 1 (0x10)')
    d.fpga_writes.clear()
    d.press(77); p = poll(d); d.press(77, False); poll(d)
    check(p == [], 'SOLO toggles locally, sends nothing')
    check(d.led_state().get(3, 0) & 0x01, 'SOLO LED on')
    d.press(105); p = poll(d); d.press(105, False); poll(d)
    check(p == [bytes([0x29, 0x90, 0x09, 0x7F])], 'in solo mode MUTE 2 -> Mackie SOLO 2 (0x09)')
    d.press(77); poll(d); d.press(77, False); poll(d)
    check(not d.led_state().get(3, 0) & 0x01, 'SOLO again: back to mute mode, LED off')

    print('== faders')
    idx = [d.cpu.iram[0x5D + i] for i in range(9)]
    d.fader_adc[0x2100 + idx[2]] = 0x80; p = poll(d, 10)
    check(p == [bytes([0x2E, 0xE2, 0x20, 0x40])], 'fader 3 to 0x80 -> pitch bend ch 3 = %s' % [x.hex() for x in p])
    d.fader_adc[0x2100 + idx[2]] = 0xFF; p = poll(d, 10)
    check(p[-1:] == [bytes([0x2E, 0xE2, 0x7F, 0x7F])], 'fader 3 at top -> full scale 0x3FFF')
    for v in range(0xF0, -1, -0x10):                       # real faders travel, they don't jump
        d.fader_adc[0x2100 + idx[2]] = v; p = poll(d, 3)
    check(p[-1:] == [bytes([0x2E, 0xE2, 0x00, 0x00])], 'fader 3 at bottom -> 0')
    d.fader_adc[0x2100 + idx[8]] = 0x90; p = poll(d, 10)
    check(p == [], 'MASTER fader is not sent (it is the hardware output level)')

    print('== fader pick-up after a bank change')
    d.fader_adc[0x2100 + idx[0]] = 0x40; poll(d, 10)
    d.run_ms(300)                                          # fader 1 not touched for a while
    host_send(d, [0x2E, 0xE0, 0x00, 0x60])                 # DAW: track at 0xC0
    surface(d)
    d.fader_adc[0x2100 + idx[0]] = 0x60; p = poll(d, 10)
    check(p == [], 'fader below the DAW value: nothing sent (no jump)')
    d.fader_adc[0x2100 + idx[0]] = 0xA0; p = poll(d, 10)
    check(p == [], 'still below: nothing sent')
    d.fader_adc[0x2100 + idx[0]] = 0xC8; p = poll(d, 10)
    check(p == [bytes([0x2E, 0xE0, 0x32, 0x64])], 'crosses the DAW value -> picks up and sends')
    d.fader_adc[0x2100 + idx[0]] = 0xB0; p = poll(d, 10)
    check(p == [bytes([0x2E, 0xE0, 0x2C, 0x58])], 'then follows freely')
    host_send(d, [0x2E, 0xE0, 0x00, 0x10])                 # echo/automation while being moved
    d.fader_adc[0x2100 + idx[0]] = 0xA0; p = poll(d, 10)
    check(p == [bytes([0x2E, 0xE0, 0x28, 0x50])], 'DAW updates ignored while the fader is being moved')
    d.run_ms(300)
    host_send(d, [0x2E, 0xE0, 0x00, 0x51])                 # DAW confirms ~same value
    d.fader_adc[0x2100 + idx[0]] = 0x98; p = poll(d, 10)
    check(p == [bytes([0x2E, 0xE0, 0x26, 0x4C])], 'DAW value close to the fader: stays live')

    print('== wheels')
    m = d.cpu.mem
    m[0x1A04] = (m[0x1A04] + 3) & 0xFF; p = poll(d)
    check(p == [bytes([0x2B, 0xB0, 0x3C, 0x03])], 'jog +3 -> CC 0x3C = 0x03')
    m[0x1A04] = (m[0x1A04] - 2) & 0xFF; p = poll(d)
    check(p == [bytes([0x2B, 0xB0, 0x3C, 0x42])], 'jog -2 -> CC 0x3C = 0x42')
    d.press(101); poll(d); d.press(101, False); poll(d)    # select track 6
    m[0x1A03] = (m[0x1A03] + 1) & 0xFF; p = poll(d)
    check(p == [bytes([0x2B, 0xB0, 0x15, 0x01])], 'PAN knob -> V-pot of selected track 6 (CC 0x15)')

    print('== EQ knobs -> "Knobs" port (cable 3), CC 16-18 on channel 16')
    m[0x1A00] = (m[0x1A00] + 2) & 0xFF; p = poll_all(d)
    check(p == [bytes([0x3B, 0xBF, 0x10, 0x02])], 'EQ GAIN +2 -> knobs CC 16 = 0x02: %s' % [x.hex() for x in p])
    m[0x1A01] = (m[0x1A01] + 5) & 0xFF; p = poll_all(d)
    check(p == [bytes([0x3B, 0xBF, 0x11, 0x05])], 'EQ FREQ +5 -> knobs CC 17 = 0x05')
    m[0x1A02] = (m[0x1A02] - 1) & 0xFF; p = poll_all(d)
    check(p == [bytes([0x3B, 0xBF, 0x12, 0x41])], 'EQ Q -1 -> knobs CC 18 = 0x41')
    m[0x1A00] = (m[0x1A00] + 1) & 0xFF; m[0x1A04] = (m[0x1A04] + 1) & 0xFF; p = poll_all(d)
    check(sorted(p) == sorted([bytes([0x3B, 0xBF, 0x10, 0x01]), bytes([0x2B, 0xB0, 0x3C, 0x01])]),
          'knob and jog together: each on its own port')

    print('== INPUT MONITOR (local zero-latency monitoring of inputs A-D)')
    def tgt(slot): return m[0x1A36 + 2 * slot] << 8 | m[0x1A37 + 2 * slot]
    d.press(80); p = poll(d); d.press(80, False); poll(d)
    check(p == [], 'INPUT MONITOR toggles locally, sends nothing')
    check(d.led_state().get(3, 0) & 0x02, 'INPUT MONITOR LED on (LED 25)')
    d.fader_adc[0x2100 + idx[0]] = 0x40; p = poll(d, 10)
    check(p == [], 'fader 1 in monitor mode: not sent to the DAW')
    check([tgt(0), tgt(1)] == [0x1000, 0x1000], 'fader 1 -> input A monitor level L/R = fader*64 (%s)' % [hex(tgt(0)), hex(tgt(1))])
    d.fader_adc[0x2100 + idx[1]] = 0x80; p = poll(d, 10)
    check(p == [] and [tgt(2), tgt(3)] == [0x2000, 0x2000], 'fader 2 -> input B monitor level')
    for v in range(0x10, 0x100, 0x10): d.fader_adc[0x2100 + idx[3]] = v; poll(d, 3)
    d.fader_adc[0x2100 + idx[3]] = 0xFF; poll(d, 10)
    check([tgt(6), tgt(7)] == [0x3FC0, 0x3FC0], 'fader 4 at top -> input D full (%s, fader %02x)' % ([hex(tgt(6)), hex(tgt(7))], m[0x1600 + 3]))
    d.fader_adc[0x2100 + idx[4]] = 0x10; p = poll(d, 10)
    check(len(p) == 1 and p[0][:2] == bytes([0x2E, 0xE4]), 'fader 5 still goes to the DAW (pitch bend ch 5)')
    d.press(105); p = poll(d); d.press(105, False); poll(d)
    check(p == [] and [tgt(2), tgt(3)] == [0, 0], 'MUTE 2 in monitor mode mutes input B, sends nothing')
    check(d.led_state().get(2, 0) & 0x0F == 0x02, 'MUTE row LEDs 1-4 show monitor mutes (%s)' % d.led_state().get(2))
    d.press(105); poll(d); d.press(105, False); poll(d)
    check([tgt(2), tgt(3)] == [0x2000, 0x2000] and not d.led_state().get(2, 0) & 0x02, 'MUTE 2 again: level restored')
    d.press(108); p = poll(d); d.press(108, False); poll(d)
    check(p == [bytes([0x29, 0x90, 0x14, 0x7F])], 'MUTE 5 in monitor mode is still Mackie MUTE 5')
    d.press(80); p = poll(d); d.press(80, False); poll(d)
    check(p == [] and not d.led_state().get(3, 0) & 0x02, 'INPUT MONITOR again: back to DAW mode, LED off')
    d.fader_adc[0x2100 + idx[0]] = 0x30; p = poll(d, 10)
    check(p == [], 'fader 1 back in DAW mode waits for pick-up (no volume jump)')
    check([tgt(0), tgt(1)] == [0x1000, 0x1000], 'monitor level kept after leaving monitor mode')

    print('== Mackie Control from the DAW -> LEDs')
    d.fpga_writes.clear()
    host_send(d, [0x29, 0x90, 0x5E, 0x7F]); st = d.led_state()
    check(st.get(3, 0) & 0x40, 'PLAY LED on (LED 30)')
    host_send(d, [0x29, 0x90, 0x5E, 0x00]); st = d.led_state()
    check(not st.get(3, 0) & 0x40, 'PLAY LED off (note on, velocity 0)')
    host_send(d, [0x29, 0x90, 0x05, 0x7F]); st = d.led_state()
    check(st.get(1, 0) & 0x20, 'REC ARM 6 -> REC LED 6')
    host_send(d, [0x29, 0x90, 0x1A, 0x7F]); st = d.led_state()
    check(st.get(0, 0) & 0x04, 'SELECT 3 -> SELECT LED 3')
    host_send(d, [0x29, 0x90, 0x10, 0x7F], [0x29, 0x90, 0x0A, 0x7F]); st = d.led_state()
    check(st.get(2, 0) == 0x01, 'MUTE 1 lit, solo 3 not shown in mute mode (%s)' % st.get(2))
    d.press(77); poll(d); d.press(77, False); poll(d); st = d.led_state()
    check(st.get(2, 0) == 0x04, 'solo mode: MUTE row shows solo 3 (%s)' % st.get(2))
    d.press(77); poll(d); d.press(77, False); poll(d)
    host_send(d, [0x28, 0x80, 0x10, 0x00]); st = d.led_state()
    check(st.get(2, 0) == 0x00, 'note off clears MUTE 1')
    host_send(d, [0x29, 0x90, 0x4B, 0x7F]); st = d.led_state()
    check(st.get(4, 0) & 0x40, 'WRITE automation -> HI-MID LED')
    w1d = [v for a, v in d.fpga_writes if a == 0x201D]
    check(w1d and d.cpu.iram[0x43] == (w1d[-1] & 0xF7) and w1d[-1] & 0x40, "0x201D: LED set, firmware's own bit 3 kept separate")

    print('== DAW traffic the surface must ignore')
    d.uart_tx[0].clear(); d.uart_tx[1].clear()
    lcd = [0xF0, 0x00, 0x00, 0x66, 0x14, 0x12, 0x00] + [0x41] * 20 + [0xF7]
    pk = []
    for i in range(0, len(lcd), 3):
        chunk = lcd[i:i + 3]
        cin = 4 if len(chunk) == 3 and chunk[-1] != 0xF7 else 4 + len(chunk)
        pk.append([0x20 | cin] + chunk + [0] * (3 - len(chunk)))
    before = dict(d.led_state())
    host_send(d, *pk, [0x2B, 0xB0, 0x30, 0x05], [0x2D, 0xD0, 0x23, 0x00], [0x2E, 0xE8, 0x00, 0x40])
    check(d.led_state() == before, 'display sysex, V-pot rings, meters, master fader: no effect')
    check(not d.uart_tx[0] and not d.uart_tx[1], 'nothing leaks to the MIDI OUT sockets')
    d.host_out(6, bytes([0x09, 0x90, 0x3C, 0x64])); d.run_ms(10)
    check(bytes(d.uart_tx[0]) == bytes([0x90, 0x3C, 0x64]), 'MIDI OUT A still works alongside')

    print('== burst: all faders move at once')
    for i in range(8): d.fader_adc[0x2100 + idx[i]] = 0x20 + 8 * i
    d.run_ms(300)
    for i in range(8):
        host_send(d, [0x2E, 0xE0 + i, 0x00, (0x20 + 8 * i) >> 1])
    p = []
    for step in (0x10, 0x20, 0x30, 0x40):
        for i in range(8): d.fader_adc[0x2100 + idx[i]] = 0x20 + 8 * i + step
        p += poll(d, 3)
    chans = sorted(set(x[1] & 0x0F for x in p if x[1] & 0xF0 == 0xE0))
    check(chans == list(range(8)), 'all 8 faders reported (%d packets)' % len(p))

def sysex_packets(msg, cable=2):
    pk = []
    for i in range(0, len(msg), 3):
        chunk = msg[i:i + 3]
        last = i + 3 >= len(msg)
        cin = (4 + len(chunk)) if last else 4
        pk.append([cable << 4 | cin] + chunk + [0] * (3 - len(chunk)))
    return pk

def test_reaper_session():
    print('== replay of a Reaper Mackie Control session (csurf_mcu.cpp behaviour)')
    d = class_mode()
    idx = [d.cpu.iram[0x5D + i] for i in range(9)]
    for i in range(8): d.fader_adc[0x2100 + idx[i]] = 0x40
    d.run_ms(400); surface(d)
    W = lambda st, a, b: [0x20 | st >> 4, st, a, b]
    burst = sysex_packets([0xF0, 0x00, 0x00, 0x66, 0x14, 0x08, 0x00, 0xF7])            # reset
    burst += sysex_packets([0xF0, 0x00, 0x00, 0x66, 0x14, 0x12, 0x00] + [0x20] * 56 + [0xF7])  # LCD
    state = {'mute': {1, 4}, 'solo': {6}, 'sel': {2}, 'arm': {0, 7}}
    for x in range(8):
        vol = 0x1000 if x != 3 else 0x2000                     # track 4 well above its fader
        burst += [W(0xE0 + x, vol & 0x7F, vol >> 7), W(0xB0, 0x30 + x, 6),
                  W(0x90, 0x10 + x, 0x7F if x in state['mute'] else 0),
                  W(0x90, 0x18 + x, 0x7F if x in state['sel'] else 0),
                  W(0x90, 0x08 + x, 0x01 if x in state['solo'] else 0),
                  W(0x90, 0x00 + x, 0x7F if x in state['arm'] else 0)]
    burst += [W(0x90, 0x5F, 0), W(0x90, 0x5E, 0x7F), W(0x90, 0x5D, 0), W(0x90, 0x4A, 0x7F),
              W(0x90, 0x4B, 0), W(0x90, 0x4C, 0), W(0x90, 0x4D, 0), W(0x90, 0x4E, 0), W(0x90, 0x73, 0x01)]
    for i in range(0, len(burst), 16):
        host_send(d, *burst[i:i + 16])
    st = d.led_state()
    check(st.get(2, 0) == 0x12, 'MUTE LEDs = tracks 2 and 5 (%s)' % bin(st.get(2, 0)))
    check(st.get(0, 0) == 0x04, 'SELECT LED = track 3')
    check(st.get(1, 0) == 0x81, 'REC LEDs = tracks 1 and 8')
    check(st.get(3, 0) & 0x40 and not st.get(3, 0) & 0x80, 'PLAY LED on, RECORD off')
    check(st.get(4, 0) & 0x80, 'READ automation LED (HIGH)')
    # playback: meters + timecode stream while the user works the surface
    sent = []
    for frame in range(40):
        pk = [W(0xD0, (x << 4) | (frame % 12), 0) for x in range(8)]
        pk += [W(0xB0, 0x40 + (frame % 10), 0x30 + frame % 10)]
        host_send(d, *pk[:16])
        if frame == 5: d.press(105)                            # MUTE 2
        if frame == 7: d.press(105, False)
        if frame >= 10 and frame < 30:                         # drag fader 4 up from 0x40
            d.fader_adc[0x2100 + idx[3]] = 0x40 + (frame - 10) * 4
        sent += surface(d)
    mutes = [p for p in sent if p[1] == 0x90 and p[2] == 0x11]
    check([p[3] for p in mutes] == [0x7F, 0x00], 'MUTE 2 press/release reached Reaper during playback')
    pb = [p for p in sent if p[1] == 0xE3]
    first = (pb[0][3] << 1 | pb[0][2] >> 6) if pb else None
    check(pb and first >= 0x80,
          'fader 4 dragged up from 0x40: silent until it reached the DAW level 0x80 (first sent at 0x%02X)' % (first or 0))
    check(all((p[3] << 1 | p[2] >> 6) >= 0x80 for p in pb), 'no jump: never sent below the DAW level')
    st2 = d.led_state()
    check(st2.get(2) == st.get(2) and st2.get(0) == st.get(0) and st2.get(1) == st.get(1), 'LED state unchanged by meters/timecode')

def main():
    test_midi_in()
    test_surface()
    test_reaper_session()
    print()
    print('%d failure(s)' % fails if fails else 'all surface checks passed')
    return fails

if __name__ == '__main__':
    sys.exit(1 if main() else 0)
