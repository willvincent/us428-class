#!/usr/bin/env python3
"""Recursive-descent 8051 disassembler with EZ-USB (AN2131) names and xrefs.
usage: dis51.py image.hex [extra_entry_hex ...] > out.asm"""
import sys, re, collections

SFR = {0x80:'P0',0x81:'SP',0x82:'DPL',0x83:'DPH',0x84:'DPL1',0x85:'DPH1',0x86:'DPS',0x87:'PCON',
 0x88:'TCON',0x89:'TMOD',0x8A:'TL0',0x8B:'TL1',0x8C:'TH0',0x8D:'TH1',0x8E:'CKCON',0x8F:'SPC_FNC',
 0x90:'P1',0x91:'EXIF',0x92:'MPAGE',0x98:'SCON0',0x99:'SBUF0',0xA0:'P2',0xA8:'IE',0xB0:'P3',0xB8:'IP',
 0xC0:'SCON1',0xC1:'SBUF1',0xC8:'T2CON',0xCA:'RCAP2L',0xCB:'RCAP2H',0xCC:'TL2',0xCD:'TH2',
 0xD0:'PSW',0xD8:'EICON',0xE0:'ACC',0xE8:'EIE',0xF0:'B',0xF8:'EIP'}
BITS = {0xAF:'EA',0xAC:'ES0',0xA9:'ET0',0xAB:'ET1',0xAD:'ET2',0xA8:'EX0',0xAA:'EX1',0x8C:'TR0',0x8E:'TR1',
 0x8D:'TF0',0x8F:'TF1',0xCA:'TR2',0xCF:'TF2',0xD7:'CY',0xE8:'EUSB',0xE9:'EI2C',0x98:'RI0',0x99:'TI0',0xC0:'RI1',0xC1:'TI1'}
XREG = {
0x7F92:'CPUCS',0x7F93:'PORTACFG',0x7F94:'PORTBCFG',0x7F95:'PORTCCFG',0x7F96:'OUTA',0x7F97:'OUTB',0x7F98:'OUTC',
0x7F99:'PINSA',0x7F9A:'PINSB',0x7F9B:'PINSC',0x7F9C:'OEA',0x7F9D:'OEB',0x7F9E:'OEC',0x7FA0:'ISOERR',0x7FA1:'ISOCTL',
0x7FA2:'ZBCOUT',0x7FA5:'I2CS',0x7FA6:'I2DAT',0x7FA8:'IVEC',0x7FA9:'IN07IRQ',0x7FAA:'OUT07IRQ',0x7FAB:'USBIRQ',
0x7FAC:'IN07IEN',0x7FAD:'OUT07IEN',0x7FAE:'USBIEN',0x7FAF:'USBBAV',0x7FB2:'BPADDRH',0x7FB3:'BPADDRL',0x7FB4:'EP0CS',
0x7FB5:'IN0BC',0x7FC5:'OUT0BC',0x7FD4:'SUDPTRH',0x7FD5:'SUDPTRL',0x7FD6:'USBCS',0x7FD7:'TOGCTL',0x7FD8:'USBFRAMEL',
0x7FD9:'USBFRAMEH',0x7FDB:'FNADDR',0x7FDD:'USBPAIR',0x7FDE:'IN07VAL',0x7FDF:'OUT07VAL',0x7FE0:'INISOVAL',
0x7FE1:'OUTISOVAL',0x7FE2:'FASTXFR',0x7FE3:'AUTOPTRH',0x7FE4:'AUTOPTRL',0x7FE5:'AUTODATA'}
for i in range(8): XREG[0x7FE8+i]='SETUPDAT+%d'%i if i else 'SETUPDAT'
for n in range(1,8):
    XREG[0x7FB4+2*n]='IN%dCS'%n; XREG[0x7FB5+2*n]='IN%dBC'%n
    XREG[0x7FC4+2*n]='OUT%dCS'%n; XREG[0x7FC5+2*n]='OUT%dBC'%n
for i in range(8):
    XREG[0x7F60+i]='OUT%dDATA'%(8+i); XREG[0x7F68+i]='IN%dDATA'%(8+i)
    XREG[0x7F70+2*i]='OUT%dBCH'%(8+i); XREG[0x7F71+2*i]='OUT%dBCL'%(8+i)
    XREG[0x7FF0+i]='OUT%dADDR'%(8+i); XREG[0x7FF8+i]='IN%dADDR'%(8+i)
for n,a in [(7,0x7B40),(6,0x7BC0),(5,0x7C40),(4,0x7CC0),(3,0x7D40),(2,0x7DC0),(1,0x7E40),(0,0x7EC0)]:
    XREG[a]='OUT%dBUF'%n; XREG[a+0x40]='IN%dBUF'%n

def xname(a):
    if a in XREG: return XREG[a]
    for base,nm in ((0x7B40,'OUT7BUF'),(0x7B80,'IN7BUF'),(0x7BC0,'OUT6BUF'),(0x7C00,'IN6BUF'),(0x7C40,'OUT5BUF'),
                    (0x7C80,'IN5BUF'),(0x7CC0,'OUT4BUF'),(0x7D00,'IN4BUF'),(0x7D40,'OUT3BUF'),(0x7D80,'IN3BUF'),
                    (0x7DC0,'OUT2BUF'),(0x7E00,'IN2BUF'),(0x7E40,'OUT1BUF'),(0x7E80,'IN1BUF'),(0x7EC0,'OUT0BUF'),(0x7F00,'IN0BUF')):
        if base <= a < base+64: return '%s+%d'%(nm,a-base)
    if 0x2000 <= a < 0x3000: return 'FPGA_%04X'%a
    return '0x%04X'%a

def dname(d):
    if d in SFR: return SFR[d]
    return '0x%02X'%d
def bname(b):
    if b in BITS: return BITS[b]
    if b < 0x80: return '0x%02X.%d'%(0x20+b//8, b%8)
    base = b & 0xF8
    return '%s.%d'%(SFR.get(base,'0x%02X'%base), b&7)

def load(path):
    img = bytearray(0x10000); valid = bytearray(0x10000)
    for l in open(path):
        l=l.strip()
        if not l.startswith(':'): continue
        n=int(l[1:3],16); a=int(l[3:7],16); t=int(l[7:9],16)
        if t==0:
            for i in range(n): img[a+i]=int(l[9+2*i:11+2*i],16); valid[a+i]=1
    return img, valid

def decode(img, pc):
    """returns (size, text, targets, flow) flow in {'next','stop','call','cond'}"""
    o = img[pc]; b1 = img[pc+1]; b2 = img[pc+2]
    rel = lambda x, size: (pc + size + (x - 256 if x > 127 else x)) & 0xFFFF
    Rn = 'R%d'%(o&7); Ri='@R%d'%(o&1)
    lo = o & 0x0F; hi = o >> 4
    if lo == 1:
        tgt = ((pc+2) & 0xF800) | (hi>>1)<<8 | b1
        if hi & 1: return 2, 'acall L%04X'%tgt, [tgt], 'call'
        return 2, 'ajmp L%04X'%tgt, [tgt], 'stop'
    alu = {0x2:'add a,',0x3:'addc a,',0x4:'orl a,',0x5:'anl a,',0x6:'xrl a,',0x9:'subb a,'}
    if hi in alu and lo >= 4:
        if lo==4: return 2, alu[hi]+'#0x%02X'%b1, [], 'next'
        if lo==5: return 2, alu[hi]+dname(b1), [], 'next'
        if lo in (6,7): return 1, alu[hi]+Ri, [], 'next'
        return 1, alu[hi]+Rn, [], 'next'
    T = {
     0x00:(1,'nop'),0x03:(1,'rr a'),0x04:(1,'inc a'),0x13:(1,'rrc a'),0x14:(1,'dec a'),0x23:(1,'rl a'),
     0x33:(1,'rlc a'),0x73:(1,'jmp @a+dptr'),0x83:(1,'movc a,@a+pc'),0x84:(1,'div ab'),0x93:(1,'movc a,@a+dptr'),
     0xA3:(1,'inc dptr'),0xA4:(1,'mul ab'),0xB3:(1,'cpl c'),0xC3:(1,'clr c'),0xC4:(1,'swap a'),0xD3:(1,'setb c'),
     0xD4:(1,'da a'),0xE0:(1,'movx a,@dptr'),0xE4:(1,'clr a'),0xF0:(1,'movx @dptr,a'),0xF4:(1,'cpl a'),
     0x22:(1,'ret'),0x32:(1,'reti')}
    if o in T:
        s,t = T[o]
        if o in (0x22,0x32,0x73): return s,t,[],'stop'
        return s,t,[],'next'
    if o==0x02: t=b1<<8|b2; return 3,'ljmp L%04X'%t,[t],'stop'
    if o==0x12: t=b1<<8|b2; return 3,'lcall L%04X'%t,[t],'call'
    if o==0x80: t=rel(b1,2); return 2,'sjmp L%04X'%t,[t],'stop'
    if o in (0x40,0x50,0x60,0x70):
        t=rel(b1,2); return 2,{0x40:'jc',0x50:'jnc',0x60:'jz',0x70:'jnz'}[o]+' L%04X'%t,[t],'cond'
    if o in (0x10,0x20,0x30):
        t=rel(b2,3); return 3,{0x10:'jbc',0x20:'jb',0x30:'jnb'}[o]+' %s,L%04X'%(bname(b1),t),[t],'cond'
    if o==0x05: return 2,'inc '+dname(b1),[],'next'
    if o==0x15: return 2,'dec '+dname(b1),[],'next'
    if o in (0x06,0x07): return 1,'inc '+Ri,[],'next'
    if o in (0x16,0x17): return 1,'dec '+Ri,[],'next'
    if 0x08<=o<=0x0F: return 1,'inc '+Rn,[],'next'
    if 0x18<=o<=0x1F: return 1,'dec '+Rn,[],'next'
    for base,m in ((0x40,'orl'),(0x50,'anl'),(0x60,'xrl')):
        if o==base+2: return 2,'%s %s,a'%(m,dname(b1)),[],'next'
        if o==base+3: return 3,'%s %s,#0x%02X'%(m,dname(b1),b2),[],'next'
    if o==0x72: return 2,'orl c,'+bname(b1),[],'next'
    if o==0x82: return 2,'anl c,'+bname(b1),[],'next'
    if o==0xA0: return 2,'orl c,/'+bname(b1),[],'next'
    if o==0xB0: return 2,'anl c,/'+bname(b1),[],'next'
    if o==0x74: return 2,'mov a,#0x%02X'%b1,[],'next'
    if o==0x75: return 3,'mov %s,#0x%02X'%(dname(b1),b2),[],'next'
    if o in (0x76,0x77): return 2,'mov %s,#0x%02X'%(Ri,b1),[],'next'
    if 0x78<=o<=0x7F: return 2,'mov %s,#0x%02X'%(Rn,b1),[],'next'
    if o==0x85: return 3,'mov %s,%s'%(dname(b2),dname(b1)),[],'next'
    if o in (0x86,0x87): return 2,'mov %s,%s'%(dname(b1),Ri),[],'next'
    if 0x88<=o<=0x8F: return 2,'mov %s,%s'%(dname(b1),Rn),[],'next'
    if o==0x90: v=b1<<8|b2; return 3,'mov dptr,#%s'%(xname(v) if v>=0x2000 else 'L%04X/0x%04X'%(v,v)),[],'next'
    if o==0x92: return 2,'mov %s,c'%bname(b1),[],'next'
    if o==0xA2: return 2,'mov c,%s'%bname(b1),[],'next'
    if o in (0xA6,0xA7): return 2,'mov %s,%s'%(Ri,dname(b1)),[],'next'
    if 0xA8<=o<=0xAF: return 2,'mov %s,%s'%(Rn,dname(b1)),[],'next'
    if o==0xB2: return 2,'cpl '+bname(b1),[],'next'
    if o==0xC2: return 2,'clr '+bname(b1),[],'next'
    if o==0xD2: return 2,'setb '+bname(b1),[],'next'
    if o==0xB4: t=rel(b2,3); return 3,'cjne a,#0x%02X,L%04X'%(b1,t),[t],'cond'
    if o==0xB5: t=rel(b2,3); return 3,'cjne a,%s,L%04X'%(dname(b1),t),[t],'cond'
    if o in (0xB6,0xB7): t=rel(b2,3); return 3,'cjne %s,#0x%02X,L%04X'%(Ri,b1,t),[t],'cond'
    if 0xB8<=o<=0xBF: t=rel(b2,3); return 3,'cjne %s,#0x%02X,L%04X'%(Rn,b1,t),[t],'cond'
    if o==0xC0: return 2,'push '+dname(b1),[],'next'
    if o==0xD0: return 2,'pop '+dname(b1),[],'next'
    if o==0xC5: return 2,'xch a,'+dname(b1),[],'next'
    if o in (0xC6,0xC7): return 1,'xch a,'+Ri,[],'next'
    if 0xC8<=o<=0xCF: return 1,'xch a,'+Rn,[],'next'
    if o==0xD5: t=rel(b2,3); return 3,'djnz %s,L%04X'%(dname(b1),t),[t],'cond'
    if o in (0xD6,0xD7): return 1,'xchd a,'+Ri,[],'next'
    if 0xD8<=o<=0xDF: t=rel(b1,2); return 2,'djnz %s,L%04X'%(Rn,t),[t],'cond'
    if o in (0xE2,0xE3): return 1,'movx a,'+Ri,[],'next'
    if o==0xE5: return 2,'mov a,'+dname(b1),[],'next'
    if o in (0xE6,0xE7): return 1,'mov a,'+Ri,[],'next'
    if 0xE8<=o<=0xEF: return 1,'mov a,'+Rn,[],'next'
    if o in (0xF2,0xF3): return 1,'movx %s,a'%Ri,[],'next'
    if o==0xF5: return 2,'mov %s,a'%dname(b1),[],'next'
    if o in (0xF6,0xF7): return 1,'mov %s,a'%Ri,[],'next'
    if 0xF8<=o<=0xFF: return 1,'mov %s,a'%Rn,[],'next'
    return 1,'db 0x%02X ; ???'%o,[],'stop'

def run(path, extra):
    img, valid = load(path)
    code = {}; labels = collections.defaultdict(set); callers = collections.defaultdict(set)
    entries = [0x0000,0x0003,0x000B,0x0013,0x001B,0x0023,0x002B,0x0033,0x003B,0x0043,0x004B,0x0053] + extra
    work = [e for e in entries if valid[e]]
    funcs = set()
    switch_tables = {}
    # Keil ?C?CCASE / ?C?ICASE helpers are detected heuristically later
    while work:
        pc = work.pop()
        while valid[pc] and pc not in code:
            size, text, tg, flow = decode(img, pc)
            code[pc] = (size, text)
            for t in tg:
                labels[t].add(pc)
                if flow == 'call': funcs.add(t); callers[t].add(pc)
                if valid[t] and t not in code: work.append(t)
            if flow == 'stop': break
            # Keil case helper: lcall X followed by inline table
            if flow == 'call' and tg[0] in switch_tables:
                kind = switch_tables[tg[0]]
                p = pc + size
                tbl = []
                while True:
                    a = img[p]<<8|img[p+1]
                    if kind == 'C':
                        if a == 0:
                            d = img[p+2]<<8|img[p+3]; tbl.append(('default',d)); p += 4; break
                        v = img[p+2]; tbl.append((v,a)); p += 3
                    else:
                        if a == 0:
                            d = img[p+2]<<8|img[p+3]; tbl.append(('default',d)); p += 4; break
                        v = img[p+2]<<8|img[p+3]; tbl.append((v,a)); p += 4
                for v,a in tbl:
                    labels[a].add(pc); work.append(a)
                code[pc] = (size, text + '   ; switch ' + ', '.join(
                    ('%s->L%04X'%(v if isinstance(v,str) else '0x%X'%v, a)) for v,a in tbl))
                for q in range(pc+size, p): code.setdefault(q, None)
                break
            pc += size
    return img, valid, code, labels, funcs, callers

if __name__ == '__main__':
    path = sys.argv[1]
    extra = [int(x,16) for x in sys.argv[2:] if not x.startswith('C=') and not x.startswith('I=')]
    img, valid = load(path)
    # find Keil case helpers by signature: they start with "pop dph; pop dpl" (D0 83 D0 82)
    sw = {}
    for a in range(0, 0x1B40):
        if img[a:a+4] == bytes([0xD0,0x83,0xD0,0x82]):
            # CCASE compares a byte (r? with A); distinguish by looking ahead for 'movx'/'clr a; movc'
            sw[a] = 'C'
    for x in sys.argv[2:]:
        if x.startswith('C='): sw[int(x[2:],16)]='C'
        if x.startswith('I='): sw[int(x[2:],16)]='I'
    globals()['switch_tables_cfg'] = sw
    # monkey: run with switch tables
    def run2(path, extra):
        img, valid = load(path)
        code = {}; labels = collections.defaultdict(set); funcs=set(); callers=collections.defaultdict(set)
        entries = [0x0000,0x0003,0x000B,0x0013,0x001B,0x0023,0x002B,0x0033,0x003B,0x0043] + extra
        work = [e for e in entries if valid[e]]
        while work:
            pc = work.pop()
            while valid[pc] and pc not in code:
                size, text, tg, flow = decode(img, pc)
                code[pc] = (size, text)
                for t in tg:
                    labels[t].add(pc)
                    if flow == 'call': funcs.add(t); callers[t].add(pc)
                    if valid[t] and t not in code and t not in sw: work.append(t)
                if flow == 'stop': break
                if flow == 'call' and tg[0] in sw:
                    p = pc + size; tbl=[]
                    for _ in range(64):
                        a = img[p]<<8|img[p+1]
                        if a == 0:
                            d = img[p+2]<<8|img[p+3]; tbl.append(('default',d)); p+=4; break
                        if sw[tg[0]]=='C': v=img[p+2]; p+=3
                        else: v=img[p+2]<<8|img[p+3]; p+=4
                        tbl.append((v,a))
                    for v,a in tbl: labels[a].add(pc); work.append(a)
                    code[pc]=(size, text+'   ; switch '+', '.join('%s->L%04X'%(v if isinstance(v,str) else '0x%X'%v,a) for v,a in tbl))
                    for q in range(pc+size,p): code[q]=None
                    break
                pc += size
        return img, valid, code, labels, funcs, callers
    img, valid, code, labels, funcs, callers = run2(path, extra)
    out = []
    pc = 0
    in_data = False
    while pc < 0x1B40:
        if not valid[pc]: pc += 1; continue
        if pc in code and code[pc] is not None:
            size, text = code[pc]
            if pc in funcs:
                out.append('\n;---- function L%04X  (called from %s)'%(pc, ' '.join('%04X'%c for c in sorted(callers[pc]))))
            lab = ('L%04X:'%pc) if pc in labels else ''
            raw = ' '.join('%02x'%img[pc+i] for i in range(size))
            out.append('%-7s %-40s ; %04X  %s'%(lab, text, pc, raw))
            pc += size
        elif pc in code:
            pc += 1
        else:
            s = pc
            while pc < 0x1B40 and valid[pc] and pc not in code: pc += 1
            data = img[s:pc]
            out.append('; ---- data %04X-%04X (%d bytes)'%(s, pc-1, pc-s))
            for i in range(0, len(data), 16):
                chunk = data[i:i+16]
                asc = ''.join(chr(c) if 32<=c<127 else '.' for c in chunk)
                out.append('        db %-48s ; %04X %s'%(' '.join('%02x'%c for c in chunk), s+i, asc))
    print('\n'.join(out))
    covered = sum(code[p][0] for p in code if code[p])
    print('; code bytes traced: %d, switch helpers: %s'%(covered, ' '.join('%04X'%a for a in sw)), file=sys.stderr)
