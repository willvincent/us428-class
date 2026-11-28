#!/usr/bin/env python3
"""Build a boot EEPROM image for a standalone US-428 (path B, see docs/PATH_B.md).

    tools/mkeeprom.py out/us428fw-class.ihx firmware/us428.rbt out/us428-eeprom.bin

Layout (for a 24LC256 / 24xx256, 32 KB, strapped A2..A0 = 001):

  0x0000  AN2131 "B2" load: 0xB2, VID, PID, DID, then records
          [len H, len L, addr H, addr L, data...] (at most 1023 bytes each),
          ending with the CPUCS record 0x80 0x01 0x7F 0x92 0x00 that starts
          the 8051 (EZ-USB TRM v1.9, section 5.8).
  0x2000  FPGA section, read by the firmware itself after it starts:
          'U428' magic, length (2 bytes, little-endian), sum-of-bytes (2 bytes,
          little-endian), then the bitstream bytes exactly as us428-boot sends
          them after the prepad (the firmware ignores the prepad anyway).

Experimental: nothing reads the FPGA section yet (that's the standalone
firmware build described in docs/PATH_B.md).
"""
import sys

EEPROM_SIZE = 32768
FPGA_OFFSET = 0x2000
VID, PID, DID = 0x1604, 0x8000, 0x0001
MAX_REC = 1023


def read_ihx(path):
    mem = {}
    for line in open(path):
        line = line.strip()
        if not line.startswith(':'):
            continue
        b = bytes.fromhex(line[1:])
        n, addr, typ = b[0], b[1] << 8 | b[2], b[3]
        if (sum(b) & 0xFF) != 0:
            sys.exit('%s: bad checksum in %s' % (path, line))
        if typ == 0:
            for i in range(n):
                mem[addr + i] = b[4 + i]
        elif typ == 1:
            break
    return mem


def read_rbt(path):
    """same packing as loader/usb_boot.c rbt_parse(): LSB first"""
    length, out, data, c = None, bytearray(), 0, 0
    for line in open(path, errors='replace'):
        if line.startswith('Bits:'):
            length = int(line[5:]) // 8
        elif line[:1] in ('0', '1'):
            for ch in line.strip():
                if ch not in '01':
                    break
                data |= (ch == '1') << c
                c += 1
                if c == 8:
                    if len(out) < length:
                        out.append(data)
                    data = c = 0
    if length is None or len(out) != length:
        sys.exit('%s: bitstream length mismatch' % path)
    return bytes(out)


def b2_records(mem):
    if any(a >= 0x1B40 for a in mem):
        sys.exit('firmware has bytes above 0x1B3F: B2 can only load 0x0000-0x1B3F')
    addrs = sorted(mem)
    runs, start, prev = [], addrs[0], addrs[0]
    for a in addrs[1:]:
        if a != prev + 1:
            runs.append((start, prev)); start = a
        prev = a
    runs.append((start, prev))
    out = bytearray()
    for s, e in runs:
        a = s
        while a <= e:
            n = min(MAX_REC, e - a + 1)
            out += bytes([n >> 8, n & 0xFF, a >> 8, a & 0xFF]) + bytes(mem[a + i] for i in range(n))
            a += n
    out += bytes([0x80, 0x01, 0x7F, 0x92, 0x00])          # last record: release the 8051
    return out, len(runs)


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    mem = read_ihx(sys.argv[1])
    fpga = read_rbt(sys.argv[2])
    recs, nruns = b2_records(mem)
    head = bytes([0xB2, VID & 0xFF, VID >> 8, PID & 0xFF, PID >> 8, DID & 0xFF, DID >> 8])
    boot = head + recs
    if len(boot) > FPGA_OFFSET:
        sys.exit('firmware part is %d bytes, more than the 0x%X reserved' % (len(boot), FPGA_OFFSET))
    sec = b'U428' + len(fpga).to_bytes(2, 'little') + (sum(fpga) & 0xFFFF).to_bytes(2, 'little') + fpga
    if FPGA_OFFSET + len(sec) > EEPROM_SIZE:
        sys.exit('image does not fit a 32 KB EEPROM')
    img = bytearray(b'\xFF' * EEPROM_SIZE)
    img[:len(boot)] = boot
    img[FPGA_OFFSET:FPGA_OFFSET + len(sec)] = sec
    end = FPGA_OFFSET + len(sec)
    open(sys.argv[3], 'wb').write(img)
    print('firmware : %5d bytes in %d run(s) -> B2 part %d bytes (0x0000-0x%04X)'
          % (len(mem), nruns, len(boot), len(boot) - 1))
    print('FPGA     : %5d bytes -> 0x%04X-0x%04X' % (len(fpga), FPGA_OFFSET, end - 1))
    print('used     : %5d of %d bytes, %d spare' % (len(boot) + len(sec), EEPROM_SIZE, EEPROM_SIZE - end))
    bits = (len(boot) + len(sec)) * 9
    print('I2C time : about %.1f s at the AN2131\'s 90.9 kHz (%.1f s firmware, %.1f s FPGA)'
          % (bits / 90900, len(boot) * 9 / 90900, len(sec) * 9 / 90900))


if __name__ == '__main__':
    main()
