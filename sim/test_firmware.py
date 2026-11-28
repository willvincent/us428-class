#!/usr/bin/env python3
"""End-to-end test of the class-compliant firmware on the emulated US-428:
boot, FPGA upload, switch to class mode, enumeration, rate change, ISO
streaming with feedback, master fader, MIDI, and the original firmware as a
reference for the parts we didn't change."""
import os, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', 'firmware'))
from us428sim import US428, USStall
import gen_desc

ROOT = os.path.join(HERE, '..')
FW = os.path.join(ROOT, 'out', 'us428fw-class.ihx')
ORIG = os.path.join(ROOT, 'firmware', 'us428fw.ihx')
fails = 0
def check(cond, what):
    global fails
    print(('  ok   ' if cond else '  FAIL ') + what)
    if not cond: fails += 1

def rbt_bytes(path):
    bits = 0; data = bytearray(); c = 0; v = 0; length = None
    for line in open(path):
        if line.startswith('Bits:'): length = int(line.split()[1]) // 8; continue
        if line[:1] not in '01': continue
        for ch in line.strip():
            if ch not in '01': break
            v |= (ord(ch) - 48) << c; c += 1
            if c == 8: data.append(v); v = c = 0
    return bytes(data[:length])

def boot(path):
    d = US428(path)
    # run until the firmware's start-up renumeration has happened
    for _ in range(200000):
        d.step()
        if d.cpu.pc == 0x13E6: break
    return d

def parse_config(blob):
    out = []; p = 0
    while p < len(blob):
        out.append(blob[p:p + blob[p]]); p += blob[p]
    return out

def main():
    print('== boot mode')
    d = boot(FW)
    check(d.discon_events >= 1, 'firmware renumerated at start-up')
    dev = d.get_descriptor(1, length=18)
    check(dev == bytes(gen_desc.BLOBS['dev_boot']), 'device descriptor (boot) = %s' % dev.hex())
    cfg = d.get_descriptor(2, length=9)
    check(len(cfg) == 9 and cfg[2] == 25, 'config header, wTotalLength 25')
    cfg = d.get_descriptor(2, length=255)
    check(cfg == bytes(gen_desc.BLOBS['cfg_boot']), 'full boot config descriptor')
    st = d.setup(0xC0, 0xC0, 0, 0, 4)
    check(st == bytes([0, 0, 3, 0]), 'vendor status before FPGA: %s' % st.hex())
    try:
        d.setup(0x40, 0xC1); check(False, 'switch refused before FPGA load')
    except USStall:
        check(True, 'switch refused before FPGA load (stall)')
    d.setup(0x00, 9, 1)        # SET_CONFIGURATION 1
    check(d.setup(0x80, 8, 0, 0, 1) == b'\x01', 'GET_CONFIGURATION')
    gs = d.setup(0x80, 0, 0, 0, 2)
    o = boot(ORIG); o.get_descriptor(1, length=18)
    check(gs == o.setup(0x80, 0, 0, 0, 2), 'GET_STATUS device matches the original firmware (%s)' % gs.hex())

    print('== FPGA upload over EP2')
    prepad = open(os.path.join(ROOT, 'firmware', 'us428.prepad'), 'rb').read()
    fpga = rbt_bytes(os.path.join(ROOT, 'firmware', 'us428.rbt'))
    d.host_out(2, prepad + fpga)
    n = 0
    while d.cpu.iram[0x3A] == 0 and n < 3000000:
        d.step(); n += 1
        if n % 3000 == 0: d.sof()
    check(d.cpu.iram[0x3A] == 1, 'firmware reports FPGA loaded')
    check(bytes(d.bitstream) == fpga[1:] + b'' or bytes(d.bitstream) == fpga,
          'bitstream reached the FPGA pins intact (%d bytes)' % len(d.bitstream))
    st = d.setup(0xC0, 0xC0, 0, 0, 4)
    check(st[:3] == bytes([0, 1, 3]), 'vendor status after FPGA: %s' % st.hex())

    print('== switch to class mode')
    before = d.discon_events
    d.setup(0x40, 0xC1)
    d.run_ms(5)
    check(d.discon_events == before + 1, 'device renumerated')
    check(d.cpu.iram[0x20] & 0x40 != 0, 'class-mode flag set')
    w = [x for x in d.fpga_writes if x[0] == 0x2018]
    check(len(w) >= 32 and [v for _, v in w[-32:]][25] == 0x73, '48 kHz rate sequence sent to FPGA 0x2018')
    check((0x2014, 0x09) in d.fpga_writes, 'FPGA rate register = 48 kHz, 24-bit')

    print('== class-mode enumeration')
    dev = d.get_descriptor(1, length=64)
    check(dev == bytes(gen_desc.BLOBS['dev_class']), 'device descriptor (class)')
    cfg = d.get_descriptor(2, length=0xFFFF & 1000)
    check(cfg == bytes(gen_desc.BLOBS['cfg_class']), 'full class config descriptor (%d bytes)' % len(cfg))
    descs = parse_config(cfg)
    ifs = [x for x in descs if x[1] == 4]
    check(sorted(set((x[2], x[5], x[6]) for x in ifs)) == [(0, 1, 1), (1, 1, 2), (2, 1, 2), (3, 1, 2), (4, 1, 3)],
          'interfaces: AC, 3x AS, MIDI')
    eps = [x for x in descs if x[1] == 5]
    check(sorted(x[2] for x in eps) == sorted([0x0A, 0x89, 0x88, 0x8A, 0x06, 0x86]), 'endpoints')
    ms_ep = [x for x in descs if x[1] == 0x25 and x[2] == 1 and len(x) >= 4 and x[0] == 4 + x[3]]
    check([x[3] for x in ms_ep] == [4, 4], "MIDI endpoints carry 4 cables (A, B, surface, knobs)")
    check(d.get_descriptor(3, 5)[2:].decode('utf-16-le') == 'Control Surface', 'surface port name')
    check(d.get_descriptor(3, 6)[2:].decode('utf-16-le') == 'Knobs', 'knobs port name')
    s = d.get_descriptor(3, 2)
    check(s[2:].decode('utf-16-le') == 'US-428', 'product string "%s"' % s[2:].decode('utf-16-le'))
    check(d.get_descriptor(3, 0) == b'\x04\x03\x09\x04', 'language id string')
    check(d.get_descriptor(3, 1, length=4) == bytes(gen_desc.BLOBS['str1'][:4]), 'string truncated to wLength')
    try:
        d.get_descriptor(3, 7); check(False, 'unknown string stalls')
    except USStall:
        check(True, 'unknown string stalls')
    d.setup(0x00, 9, 1)
    for ifn in (1, 2, 3):
        d.setup(0x01, 11, 1, ifn)                       # SET_INTERFACE alt 1
    check(all(d.setup(0x81, 10, 0, i, 1) == b'\x01' for i in (1, 2, 3)), 'GET_INTERFACE reflects alt 1')
    check(d.setup(0x81, 10, 0, 4, 1) == b'\x00', 'MIDI interface alt 0')
    try:
        d.setup(0x01, 11, 1, 9); check(False, 'bad interface stalls')
    except USStall:
        check(True, 'bad interface stalls')
    check(d.setup(0x82, 0, 0, 0x02, 2) == b'\x00\x00', 'GET_STATUS endpoint 2')

    print('== sample rate')
    d.fpga_writes.clear()
    d.setup(0x22, 0x01, 0x0100, 0x88, 3, data=struct.pack('<I', 44100)[:3])
    w = [v for a, v in d.fpga_writes if a == 0x2018]
    check((0x2014, 0x08) in d.fpga_writes, 'SET_CUR 44100 -> FPGA rate code 0x08')
    check(len(w) == 32 and w[25] == 0x72 and w[:4] == [0x40, 0x42, 0x45, 0x46], 'rate sequence matches the Linux driver')
    check(d.setup(0xA2, 0x81, 0x0100, 0x0A, 3) == struct.pack('<I', 44100)[:3], 'GET_CUR = 44100')
    seq = lambda: sum(1 for a, _ in d.fpga_writes if a == 0x2018)
    n_before = seq()
    d.setup(0x22, 0x01, 0x0100, 0x0A, 3, data=struct.pack('<I', 44100)[:3])
    check(seq() == n_before, 'same rate again: no codec re-programming')
    d.setup(0x22, 0x01, 0x0100, 0x0A, 3, data=struct.pack('<I', 48000)[:3])
    check(d.setup(0xA2, 0x81, 0x0100, 0x88, 3) == struct.pack('<I', 48000)[:3], 'back to 48000')

    print('== ISO streaming + feedback')
    pattern = lambda ms: 47 if ms % 10 == 9 else 48          # clock a bit slow: 47.9 frames/ms
    d.frames_per_ms = pattern
    d.iso_out_avail = 48 * 6
    d.frames_log.clear()
    start = d.ms
    d.run_ms(600)
    log = [f for f in d.frames_log if f['ms'] > start + 1]
    ok_in = all(f['in8'] == pattern(f['ms']) * 6 and f['in10'] == pattern(f['ms']) * 6 for f in log)
    check(ok_in, 'IN8/IN10 carry frames*6 bytes each ms (24-bit stereo)')
    check(all(len(f['in9']) == 3 for f in log), 'feedback EP 0x89 gets 3 bytes every ms')
    check(all(f['in8cpu'] == 0 for f in log), 'audio bytes never go through the 8051')
    check(any(f['out_fast'] == 48 * 6 for f in log), 'playback bytes forwarded to the FPGA')
    fbs = [int.from_bytes(f['in9'], 'little') / 16384 for f in log]
    print('     feedback values seen: %s' % sorted(set(round(x, 4) for x in fbs)))
    check(abs(fbs[-1] - 47.9) < 0.01, 'feedback converges to 47.9 samples/ms (got %.4f)' % fbs[-1])
    check(abs(fbs[0] - 48.0) < 0.001, 'nominal feedback before the first window (48.0)')

    print('== master fader -> output level')
    idx = d.cpu.iram[0x5D + 8]
    d.fader_adc[0x2100 + idx] = 0x80
    d.run_ms(30)
    m = d.cpu.mem
    tgt = [m[0x1A36 + 16] << 8 | m[0x1A37 + 16], m[0x1A36 + 18] << 8 | m[0x1A37 + 18]]
    check(m[0x1A0D] == 0x80, 'fader value read (0x%02X)' % m[0x1A0D])
    check(tgt == [0x80 * 0x40] * 2, 'master volume target L/R = fader*64 (%s)' % [hex(x) for x in tgt])
    vol_writes = [x for x in d.fpga_writes if 0x2000 <= x[0] < 0x2014]
    check(len(vol_writes) > 0, 'volume ramp writes the FPGA mixer (%d writes, e.g. %s)' % (
        len(vol_writes), ['%04X=%02X' % x for x in vol_writes[:3]]))

    print('== MIDI still works in class mode')
    d.uart_tx[0].clear()
    d.host_out(6, bytes([0x09, 0x90, 0x3C, 0x64]))           # cable 0 note on
    d.run_ms(20)
    check(bytes(d.uart_tx[0]) == bytes([0x90, 0x3C, 0x64]), 'USB-MIDI cable 0 -> MIDI OUT A: %s' % d.uart_tx[0].hex())
    d.uart_tx[1].clear()
    d.host_out(6, bytes([0x19, 0x80, 0x40, 0x00]))
    d.run_ms(20)
    check(bytes(d.uart_tx[1]) == bytes([0x80, 0x40, 0x00]), 'cable 1 -> MIDI OUT B: %s' % d.uart_tx[1].hex())
    d.in_packets[6].clear()
    for b in (0xB0, 0x07, 0x64):
        d.uart_rx[0].append(b); d.cpu.sfr[0x98] |= 0x01      # RI0
        d.run_ms(2)
    d.run_ms(10)
    pk = b''.join(d.in_packets[6])
    check(bytes([0x0B, 0xB0, 0x07, 0x64]) in pk, 'MIDI IN A -> USB-MIDI cable 0: %s' % pk.hex())

    print('== reference: original firmware, same harness')
    o = boot(ORIG)
    dev = o.get_descriptor(1, length=18)
    check(dev[8:12] == bytes([0x04, 0x16, 0x01, 0x80]), 'original enumerates as 1604:8001')

    print()
    print('%d failure(s)' % fails if fails else 'all firmware checks passed')
    return fails

if __name__ == '__main__':
    sys.exit(1 if main() else 0)
