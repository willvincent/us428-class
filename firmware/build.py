#!/usr/bin/env python3
"""Build the class-compliant US-428 firmware.

  python3 build.py [-o out.ihx]

Assembles patch.asm (with descriptors from gen_desc.py) using as31, then merges
it into Tascam's us428fw.ihx. Refuses to build if any new byte would land
outside the known-free regions, if a patch site doesn't contain the expected
original instructions, or if the Keil startup's init table would write over
new code.
"""
import os, re, subprocess, sys, tempfile
import gen_desc

HERE = os.path.dirname(os.path.abspath(__file__))
ORIG = os.path.join(HERE, 'us428fw.ihx')

# regions the original firmware never executes or uses (docs/FIRMWARE_MAP.md)
FREE = [(0x0D85, 0x0E69), (0x0A99, 0x0AC8), (0x0B14, 0x0B43), (0x0BBC, 0x0BD6), (0x07F5, 0x0A4B), (0x1447, 0x14EF), (0x1909, 0x192E), (0x0C9E, 0x0D05), (0x0D3C, 0x0D73),
        (0x00ED, 0x0272), (0x0530, 0x07F4), (0x12CD, 0x139B), (0x1758, 0x17A6), (0x17F4, 0x1834),
        (0x1AD4, 0x1B3F), (0x0046, 0x007F), (0x0003, 0x0022), (0x0026, 0x0032),
        (0x1975, 0x198F), (0x19D3, 0x19FF)]
NEW_XDATA = (0x1AC2, 0x1AD3)

# patch sites: address -> original bytes that must be there
SITES = {
    0x00EA: bytes.fromhex('907fcc'),
    0x0381: bytes.fromhex('907fbce030e10302 04cb'.replace(' ', '')),
    0x0497: bytes.fromhex('907fbd7415f0'),
    0x0A70: bytes.fromhex('90201574 01f0902118e0ff'.replace(' ', '')),
    0x1441: bytes.fromhex('120080'),
    0x141F: bytes.fromhex('120530'),
    0x04EE: bytes.fromhex('1207f5'),
    0x0510: bytes.fromhex('1207f5'),
    0x1268: bytes.fromhex('ebd394015034'),
    0x0518: bytes.fromhex('e54bd3'),
    0x0080: bytes.fromhex('785d7c007d007bff7a1979ef7e007f09120e41'),
    0x0A97: bytes.fromhex('7030'),
    0x0B12: bytes.fromhex('7030'),
    0x0BB9: bytes.fromhex('b4011b'),
}

def load_ihx(path):
    img = bytearray(0x10000); valid = bytearray(0x10000)
    for line in open(path):
        line = line.strip()
        if not line.startswith(':'): continue
        n = int(line[1:3], 16); a = int(line[3:7], 16); t = int(line[7:9], 16)
        if t == 0:
            for i in range(n):
                img[a + i] = int(line[9 + 2 * i:11 + 2 * i], 16); valid[a + i] = 1
    return img, valid

def write_ihx(path, img, valid, top=0x1B40):
    out = []
    a = 0
    while a < top:
        if not valid[a]: a += 1; continue
        s = a
        while a < top and valid[a] and a - s < 16: a += 1
        rec = [a - s, s >> 8, s & 0xFF, 0] + list(img[s:a])
        out.append(':' + ''.join('%02X' % b for b in rec) + '%02X' % ((-sum(rec)) & 0xFF))
    out.append(':00000001FF')
    open(path, 'w').write('\n'.join(out) + '\n')

def keil_init_writes(img, start=0x15FA):
    """Decode the C51 ?C_INITSEG table the startup code runs; return written ranges."""
    p = start; ranges = []
    while True:
        b = img[p]
        if b == 0: break
        p += 1
        n = b & 0x3F
        if b & 0x20:
            n = ((b & 0x1F) << 8) | img[p]; p += 1
        kind = b & 0xC0
        if kind == 0x00:           # IDATA: addr8, data
            a = img[p]; p += 1; ranges.append(('idata', a, a + n - 1)); p += n
        elif kind == 0x40:         # XDATA: addr16, data
            a = img[p] << 8 | img[p + 1]; p += 2; ranges.append(('xdata', a, a + n - 1)); p += n
        elif kind == 0x80:         # PDATA: addr8, data
            a = img[p]; p += 1; ranges.append(('pdata', a, a + n - 1)); p += n
        else:                      # BIT: n bit addresses
            p += n
    return ranges

def main():
    out = sys.argv[sys.argv.index('-o') + 1] if '-o' in sys.argv else os.path.join(HERE, '..', 'out', 'us428fw-class.ihx')
    src = open(os.path.join(HERE, 'patch.asm')).read()
    for k, v in gen_desc.BLOBS.items(): gen_desc.check(v, k)
    def desc(m):
        return '\n'.join(gen_desc.asm(k, gen_desc.BLOBS[k]) for k in m.group(1).split())
    src = re.sub(r'^;@DESC (.*)$', desc, src, flags=re.M)
    src = src.replace(';@STRTAB', gen_desc.string_table())
    src = src.replace('N_STRINGS', str(len(gen_desc.STRINGS) + 1))

    header, rest = src.split(';@BLOCK', 1)
    rest, fixed = rest.split(';@FIXED', 1)
    blocks = []
    for chunk in (';@BLOCK' + rest).split(';@BLOCK')[1:]:
        name, body = chunk.split('\n', 1)
        blocks.append((name.strip(), body))

    def assemble(origins):
        text = header + ''.join('\n\t.org 0x%04X\n; block %s\n%s' % (origins[n], n, body)
                                for n, body in blocks) + fixed
        tmp = tempfile.mkdtemp()
        asm = os.path.join(tmp, 'us428class.asm')
        open(asm, 'w').write(text)
        r = subprocess.run(['as31', '-l', asm], cwd=tmp, capture_output=True, text=True)
        if r.returncode or 'rror' in r.stdout + r.stderr:
            print(r.stdout, r.stderr); sys.exit('assembly failed')
        h, v = load_ihx(os.path.join(tmp, 'us428class.hex'))
        return h, v, open(os.path.join(tmp, 'us428class.lst')).read()

    # pass 1: measure each block at a scratch address
    scratch = dict((n, 0x6000 + i * 0x200) for i, (n, _) in enumerate(blocks))
    _, v1, _ = assemble(scratch)
    sizes = {}
    for n, _ in blocks:
        a0 = scratch[n]
        sizes[n] = max((a - a0 + 1 for a in range(a0, a0 + 0x200) if v1[a]), default=0)
    # space taken by fixed code inside free regions (e.g. cfg_class at 0x00ED)
    taken = bytearray(0x10000)
    for a in range(0x0000, 0x6000):
        if v1[a]: taken[a] = 1
    # pack, largest first, first fit
    merged = []
    for s, e in sorted(FREE):
        if merged and s == merged[-1][1] + 1: merged[-1][1] = e
        else: merged.append([s, e])
    base_holes = []
    for s, e in merged:
        a = s
        while a <= e:
            if taken[a]: a += 1; continue
            h0 = a
            while a <= e and not taken[a]: a += 1
            base_holes.append((h0, a - 1))

    def pack(order):
        holes = [list(h) for h in base_holes]
        origins = {}
        for n in order:
            fit = [h for h in holes if h[1] - h[0] + 1 >= sizes[n]]
            if not fit: return None, holes, n
            h = min(fit, key=lambda h: h[1] - h[0])     # best fit
            origins[n] = h[0]; h[0] += sizes[n]
        return origins, holes, None

    # largest first, then deterministic randomised orders until everything fits
    import random
    rng = random.Random(428)
    order = sorted(sizes, key=lambda k: (-sizes[k], k))
    best = None
    for attempt in range(3000):
        o, h, failed = pack(order)
        if o:
            big = max(e - s + 1 for s, e in h)
            if best is None or big > best[0]: best = (big, o, h)
        order = sorted(sizes, key=lambda k: (-sizes[k] * rng.uniform(0.6, 1.4), k))
    if best is None:
        print('free total:', sum(max(0, h[1] - h[0] + 1) for h in base_holes), 'needed:', sum(sizes.values()))
        sys.exit('blocks do not fit (last failure: %s, %d bytes)' % (failed, sizes[failed]))
    _, origins, holes = best
    attempt = 0
    if attempt: print('  (packing found on attempt %d)' % (attempt + 1))
    for n in sorted(origins, key=origins.get):
        print('  %-14s %3d bytes at %04X' % (n, sizes[n], origins[n]))
    print('  free left:', sum(max(0, h[1] - h[0] + 1) for h in holes), 'bytes')
    print('  holes:', ', '.join('%04X+%d' % (h[0], h[1] - h[0] + 1) for h in holes if h[1] >= h[0]))
    new, nvalid, lst = assemble(origins)
    os.makedirs(os.path.join(HERE, '..', 'out'), exist_ok=True)
    open(os.path.join(HERE, '..', 'out', 'us428fw-class.lst'), 'w').write(lst)

    img, valid = load_ihx(ORIG)
    errors = []
    in_free = lambda a: any(s <= a <= e for s, e in FREE)
    site_of = lambda a: next((s for s, b in SITES.items() if s <= a < s + len(b)), None)
    used = {}
    for a in range(0x10000):
        if not nvalid[a]: continue
        s = site_of(a)
        if s is not None:
            if img[a] != SITES[s][a - s]:
                errors.append('patch site %04X: original byte at %04X is %02X, expected %02X'
                              % (s, a, img[a], SITES[s][a - s]))
        elif not in_free(a):
            errors.append('byte at %04X is outside the free regions' % a)
        img[a] = new[a]; valid[a] = 1
    for s, b in SITES.items():
        if not all(nvalid[s + i] for i in range(len(b))):
            errors.append('patch site %04X not fully replaced' % s)

    for kind, a, e in keil_init_writes(img):
        if kind == 'xdata' and any(nvalid[x] for x in range(a, e + 1)):
            errors.append('Keil init table writes xdata %04X-%04X over new code' % (a, e))
        if kind == 'xdata' and not (e < NEW_XDATA[0] or a > NEW_XDATA[1]):
            errors.append('Keil init table writes the new variables at %04X-%04X' % (a, e))

    syms = dict((m.group(2), int(m.group(1), 16)) for m in
                re.finditer(r'^([0-9A-F]{4}):[^\n]*?\s([a-z_0-9]+):', lst, re.M))
    if errors:
        print('\n'.join(errors)); sys.exit('build refused')
    write_ihx(out, img, valid)
    print('wrote', os.path.relpath(out), '(%d bytes of code/data)' % sum(valid[:0x1B40]))
    return syms

if __name__ == '__main__':
    main()
