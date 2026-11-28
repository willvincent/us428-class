#!/usr/bin/env python3
"""Generate USB descriptors for the class-compliant US-428 firmware as as31 source.

Two sets:
  boot  - vendor class, one interface with EP2 OUT: used only to receive the
          FPGA bitstream from the loader. bcdDevice 0x0101.
  class - USB Audio Class 1.0 + USB MIDI 1.0. bcdDevice 0x0201.
          IF0 AudioControl
          IF1 AudioStreaming OUT  (EP 0x0A iso async, feedback EP 0x89)
          IF2 AudioStreaming IN   inputs A/B (EP 0x88)
          IF3 AudioStreaming IN   inputs C/D (EP 0x8A)
          IF4 MIDIStreaming       MIDI A/B (EP 0x06 / 0x86 bulk)
"""
import sys

VID, PID = 0x1604, 0x8001
RATES = (44100, 48000)
SUBFRAME, BITS, MAXPKT = 3, 24, 300      # 50 frames x 2 ch x 3 bytes
FB_REFRESH = 5                           # host polls feedback every 2^5 ms

def w(v): return [v & 0xFF, v >> 8]
def t(v): return [v & 0xFF, (v >> 8) & 0xFF, v >> 16]

def device(bcd):
    return [18, 1, *w(0x0110), 0, 0, 0, 64, *w(VID), *w(PID), *w(bcd), 1, 2, 0, 1]

def config(body, n_if):
    total = 9 + len(body)
    return [9, 2, *w(total), n_if, 1, 0, 0xC0, 0] + body

def iface(num, alt, neps, cls, sub, proto=0):
    return [9, 4, num, alt, neps, cls, sub, proto, 0]

def boot_config():
    return config(iface(0, 0, 1, 0xFF, 0) + [7, 5, 0x02, 0x02, *w(64), 0], 1)

def fmt_type1():
    return [8 + 3 * len(RATES), 0x24, 2, 1, 2, SUBFRAME, BITS, len(RATES)] + sum((t(r) for r in RATES), [])

def class_config():
    # --- AudioControl
    terms = []
    terms += [12, 0x24, 2, 1, *w(0x0101), 0, 2, *w(0x0003), 0, 0]   # IT1  USB streaming (playback)
    terms += [9, 0x24, 3, 2, *w(0x0301), 0, 1, 0]                   # OT2  speaker/line out
    terms += [12, 0x24, 2, 3, *w(0x0603), 0, 2, *w(0x0003), 0, 0]   # IT3  line in A/B
    terms += [9, 0x24, 3, 4, *w(0x0101), 0, 3, 0]                   # OT4  USB streaming
    terms += [12, 0x24, 2, 5, *w(0x0603), 0, 2, *w(0x0003), 0, 0]   # IT5  line in C/D
    terms += [9, 0x24, 3, 6, *w(0x0101), 0, 5, 0]                   # OT6  USB streaming
    coll = [1, 2, 3, 4]
    hdr_len = 8 + len(coll)
    ac = [hdr_len, 0x24, 1, *w(0x0100), *w(hdr_len + len(terms)), len(coll)] + coll + terms
    body = iface(0, 0, 0, 1, 1) + ac

    # --- AS OUT (IF1), async with explicit feedback
    body += iface(1, 0, 0, 1, 2)
    body += iface(1, 1, 2, 1, 2)
    body += [7, 0x24, 1, 1, 1, *w(0x0001)]                          # AS general: link IT1, PCM
    body += fmt_type1()
    body += [9, 5, 0x0A, 0x05, *w(MAXPKT), 1, 0, 0x89]              # iso async OUT, sync EP 0x89
    body += [7, 0x25, 1, 0x01, 0, *w(0)]                            # sampling-freq control
    body += [9, 5, 0x89, 0x01, *w(3), 1, FB_REFRESH, 0]             # feedback (10.14 format)

    # --- AS IN (IF2: A/B, IF3: C/D)
    for ifn, link, ep in ((2, 4, 0x88), (3, 6, 0x8A)):
        body += iface(ifn, 0, 0, 1, 2)
        body += iface(ifn, 1, 1, 1, 2)
        body += [7, 0x24, 1, link, 1, *w(0x0001)]
        body += fmt_type1()
        body += [9, 5, ep, 0x05, *w(MAXPKT), 1, 0, 0]
        body += [7, 0x25, 1, 0x01, 0, *w(0)]

    # --- MIDIStreaming (IF4): cables 0 = MIDI A, 1 = MIDI B, 2 = control surface
    jacks = []
    emb_in, emb_out = [], []
    jid = 1
    for cable in range(2):
        ei, xi, eo, xo = jid, jid + 1, jid + 2, jid + 3
        name = STR_MIDI_A + cable
        jacks += [6, 0x24, 2, 1, ei, name]              # embedded IN  (from host)
        jacks += [6, 0x24, 2, 2, xi, 0]                 # external IN  (MIDI IN socket)
        jacks += [9, 0x24, 3, 1, eo, 1, xi, 1, name]    # embedded OUT (to host) <- ext IN
        jacks += [9, 0x24, 3, 2, xo, 1, ei, 1, 0]       # external OUT (MIDI OUT socket) <- emb IN
        emb_in.append(ei); emb_out.append(eo)
        jid += 4
    # the surface (Mackie Control) and the knobs (plain CCs for MIDI learn)
    # have no MIDI sockets: just embedded jacks, handled by the firmware itself
    for name in (STR_SURFACE, STR_KNOBS):
        ei, eo = jid, jid + 1
        jacks += [6, 0x24, 2, 1, ei, name]
        jacks += [9, 0x24, 3, 1, eo, 1, ei, 1, name]
        emb_in.append(ei); emb_out.append(eo)
        jid += 2
    eps = [9, 5, 0x06, 0x02, *w(64), 0, 0, 0, 4 + len(emb_in), 0x25, 1, len(emb_in)] + emb_in
    eps += [9, 5, 0x86, 0x02, *w(64), 0, 0, 0, 4 + len(emb_out), 0x25, 1, len(emb_out)] + emb_out
    ms_total = 7 + len(jacks) + len(eps)
    body += iface(4, 0, 2, 1, 3)
    body += [7, 0x24, 1, *w(0x0100), *w(ms_total)] + jacks + eps
    return config(body, 5)

STR_MIDI_A, STR_MIDI_B, STR_SURFACE, STR_KNOBS = 3, 4, 5, 6
STRINGS = ['TASCAM', 'US-428', 'MIDI A', 'MIDI B', 'Control Surface', 'Knobs']   # indices 1..6

def string(s):
    b = s.encode('utf-16-le')
    return [2 + len(b), 3] + list(b)

def check(blob, name):
    """walk the descriptor chain and make sure every bLength adds up"""
    p = 0
    while p < len(blob):
        if blob[p] < 2: raise SystemExit('%s: bad bLength at %d' % (name, p))
        p += blob[p]
    if p != len(blob): raise SystemExit('%s: chain overruns' % name)
    if blob[1] == 2 and (blob[2] | blob[3] << 8) != len(blob):
        raise SystemExit('%s: wTotalLength mismatch' % name)

def asm(label, blob):
    out = ['%s:' % label]
    for i in range(0, len(blob), 12):
        out.append('\t.db ' + ','.join('0x%02X' % b for b in blob[i:i + 12]))
    return '\n'.join(out)

BLOBS = {
    'dev_boot': device(0x0101),
    'cfg_boot': boot_config(),
    'dev_class': device(0x0201),
    'cfg_class': class_config(),
    'str0': [4, 3, 0x09, 0x04],
}
for _i, _s in enumerate(STRINGS, 1):
    BLOBS['str%d' % _i] = string(_s)

def string_table():
    """pointer table for GET_DESCRIPTOR(string): index -> address (as31 .dw is big-endian)"""
    return 'strtab:\n' + '\n'.join('\t.dw str%d' % i for i in range(len(STRINGS) + 1))

if __name__ == '__main__':
    for k, v in BLOBS.items():
        check(v, k)
    which = sys.argv[1:] or list(BLOBS)
    for k in which:
        print(asm(k, BLOBS[k]))
    for k, v in BLOBS.items():
        print('; %-10s %4d bytes' % (k, len(v)), file=sys.stderr)
