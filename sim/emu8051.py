#!/usr/bin/env python3
"""Small 8051 emulator (EZ-USB AN2131 flavour) for testing the US-428 firmware.

Models: 256 bytes IRAM, SFRs, dual DPTR (DPS), MPAGE for movx @Ri, the shared
code/data RAM at 0x0000-0x1B3F, two interrupt priority levels, and the EZ-USB
INT2 autovector. Peripheral behaviour lives in the `xread`/`xwrite` hooks of a
device model (see us428sim.py).
"""

PSW, ACC, B, SP, DPL, DPH, DPL1, DPH1, DPS, MPAGE = 0xD0, 0xE0, 0xF0, 0x81, 0x82, 0x83, 0x84, 0x85, 0x86, 0x92
IE, IP, EIE, EIP, EXIF, SCON0, SBUF0, SCON1, SBUF1 = 0xA8, 0xB8, 0xE8, 0xF8, 0x91, 0x98, 0x99, 0xC0, 0xC1

class CPU:
    def __init__(self, dev):
        self.dev = dev
        self.mem = bytearray(0x10000)        # code == xdata below 0x1B40
        self.iram = bytearray(256)
        self.sfr = bytearray(256)
        self.pc = 0
        self.sfr[SP] = 7
        self.cycles = 0
        self.in_isr = []                     # stack of active priority levels
        self.hooks = {}                      # pc -> fn(cpu) returning True if handled

    # ---------------------------------------------------------- memory
    def rd_direct(self, a):
        if a < 0x80: return self.iram[a]
        if a in (SBUF0, SBUF1) and hasattr(self.dev, 'sbuf_read'): return self.dev.sbuf_read(a)
        return self.sfr[a]
    def wr_direct(self, a, v):
        v &= 0xFF
        if a < 0x80: self.iram[a] = v; return
        self.sfr[a] = v
        if a in (SBUF0, SBUF1) and hasattr(self.dev, 'sbuf_write'): self.dev.sbuf_write(a, v)
    def rd_ind(self, a): return self.iram[a & 0xFF]
    def wr_ind(self, a, v): self.iram[a & 0xFF] = v & 0xFF

    def bit_addr(self, b):
        if b < 0x80: return 0x20 + (b >> 3), b & 7
        return b & 0xF8, b & 7
    def rd_bit(self, b):
        a, n = self.bit_addr(b)
        return (self.rd_direct(a) >> n) & 1
    def wr_bit(self, b, v):
        a, n = self.bit_addr(b)
        x = self.rd_direct(a)
        x = (x | (1 << n)) if v else (x & ~(1 << n))
        self.wr_direct(a, x)

    def xread(self, a):
        r = self.dev.xread(self, a)
        return self.mem[a] if r is None else r & 0xFF
    def xwrite(self, a, v):
        if not self.dev.xwrite(self, a, v & 0xFF): self.mem[a] = v & 0xFF
    def code(self, a):
        return self.dev.code_read(self, a & 0xFFFF)

    # ---------------------------------------------------------- regs
    @property
    def bank(self): return self.sfr[PSW] & 0x18
    def R(self, n): return self.iram[self.bank + n]
    def setR(self, n, v): self.iram[self.bank + n] = v & 0xFF
    @property
    def A(self): return self.sfr[ACC]
    @A.setter
    def A(self, v): self.sfr[ACC] = v & 0xFF
    @property
    def C(self): return self.sfr[PSW] >> 7
    @C.setter
    def C(self, v): self.sfr[PSW] = (self.sfr[PSW] & 0x7F) | (0x80 if v else 0)
    def dptr_regs(self):
        return (DPL1, DPH1) if self.sfr[DPS] & 1 else (DPL, DPH)
    @property
    def DPTR(self):
        l, h = self.dptr_regs(); return self.sfr[h] << 8 | self.sfr[l]
    @DPTR.setter
    def DPTR(self, v):
        l, h = self.dptr_regs(); self.sfr[l] = v & 0xFF; self.sfr[h] = (v >> 8) & 0xFF

    def push(self, v):
        self.sfr[SP] = (self.sfr[SP] + 1) & 0xFF
        self.iram[self.sfr[SP]] = v & 0xFF
    def pop(self):
        v = self.iram[self.sfr[SP]]
        self.sfr[SP] = (self.sfr[SP] - 1) & 0xFF
        return v

    def update_parity(self):
        p = bin(self.A).count('1') & 1
        self.sfr[PSW] = (self.sfr[PSW] & 0xFE) | p

    def add(self, v, carry=0):
        a = self.A
        r = a + v + carry
        ac = ((a & 0xF) + (v & 0xF) + carry) > 0xF
        ov = (((a ^ r) & (v ^ r)) & 0x80) != 0
        psw = self.sfr[PSW] & ~(0x80 | 0x40 | 0x04)
        if r > 0xFF: psw |= 0x80
        if ac: psw |= 0x40
        if ov: psw |= 0x04
        self.sfr[PSW] = psw
        self.A = r
    def subb(self, v):
        a = self.A; c = self.C
        r = a - v - c
        ac = ((a & 0xF) - (v & 0xF) - c) < 0
        ov = (((a ^ v) & (a ^ r)) & 0x80) != 0
        psw = self.sfr[PSW] & ~(0x80 | 0x40 | 0x04)
        if r < 0: psw |= 0x80
        if ac: psw |= 0x40
        if ov: psw |= 0x04
        self.sfr[PSW] = psw
        self.A = r

    # ---------------------------------------------------------- interrupts
    def irq(self, vector, level=0):
        """take an interrupt if enabled (caller checks enable bits)"""
        if self.in_isr and self.in_isr[-1] >= level: return False
        self.push(self.pc & 0xFF); self.push(self.pc >> 8)
        self.pc = vector
        self.in_isr.append(level)
        return True

    # ---------------------------------------------------------- execute
    def step(self):
        h = self.hooks.get(self.pc)
        if h and h(self): return
        pc = self.pc
        op = self.code(pc)
        b1 = self.code(pc + 1); b2 = self.code(pc + 2)
        rel = lambda x, nxt: (nxt + (x - 256 if x > 127 else x)) & 0xFFFF
        self.cycles += 1
        lo = op & 0x0F
        # ajmp / acall
        if lo == 1:
            tgt = ((pc + 2) & 0xF800) | ((op >> 5) << 8) | b1
            if op & 0x10:
                n = pc + 2; self.push(n & 0xFF); self.push(n >> 8)
            self.pc = tgt; return
        # register / indirect operand helpers
        def opnd(o):
            l = o & 0x0F
            if l == 4: return ('imm',)
            if l == 5: return ('dir',)
            if l in (6, 7): return ('ind', self.R(l & 1))
            return ('reg', l - 8)
        def getv(kind, nxt_imm):
            if kind[0] == 'imm': return nxt_imm
            if kind[0] == 'dir': return self.rd_direct(nxt_imm)
            if kind[0] == 'ind': return self.rd_ind(kind[1])
            return self.R(kind[1])
        def size_of(kind): return 2 if kind[0] in ('imm', 'dir') else 1

        hi = op >> 4
        if hi in (2, 3, 4, 5, 6, 9) and lo >= 4:
            k = opnd(op); v = getv(k, b1); n = pc + size_of(k)
            if hi == 2: self.add(v)
            elif hi == 3: self.add(v, self.C)
            elif hi == 4: self.A = self.A | v
            elif hi == 5: self.A = self.A & v
            elif hi == 6: self.A = self.A ^ v
            else: self.subb(v)
            self.pc = n; return
        # INC/DEC
        if hi in (0, 1) and lo >= 4:
            d = 1 if hi == 0 else -1
            if lo == 4: self.A = self.A + d; self.pc = pc + 1; return
            if lo == 5: self.wr_direct(b1, self.rd_direct(b1) + d); self.pc = pc + 2; return
            if lo in (6, 7): r = self.R(lo & 1); self.wr_ind(r, self.rd_ind(r) + d); self.pc = pc + 1; return
            self.setR(lo - 8, self.R(lo - 8) + d); self.pc = pc + 1; return
        # MOV A,<src>
        if hi == 0xE and lo >= 5:
            if lo == 5: self.A = self.rd_direct(b1); self.pc = pc + 2; return
            if lo in (6, 7): self.A = self.rd_ind(self.R(lo & 1)); self.pc = pc + 1; return
            self.A = self.R(lo - 8); self.pc = pc + 1; return
        # MOV <dst>,A
        if hi == 0xF and lo >= 5:
            if lo == 5: self.wr_direct(b1, self.A); self.pc = pc + 2; return
            if lo in (6, 7): self.wr_ind(self.R(lo & 1), self.A); self.pc = pc + 1; return
            self.setR(lo - 8, self.A); self.pc = pc + 1; return
        # MOV <dst>,#imm
        if hi == 7 and lo >= 6:
            if lo in (6, 7): self.wr_ind(self.R(lo & 1), b1)
            else: self.setR(lo - 8, b1)
            self.pc = pc + 2; return
        # MOV direct,<src>
        if hi == 8 and lo >= 6:
            if lo in (6, 7): self.wr_direct(b1, self.rd_ind(self.R(lo & 1)))
            else: self.wr_direct(b1, self.R(lo - 8))
            self.pc = pc + 2; return
        # MOV <dst>,direct
        if hi == 0xA and lo >= 6:
            v = self.rd_direct(b1)
            if lo in (6, 7): self.wr_ind(self.R(lo & 1), v)
            else: self.setR(lo - 8, v)
            self.pc = pc + 2; return
        # CJNE
        if hi == 0xB and lo >= 4:
            if lo == 4: x, y = self.A, b1
            elif lo == 5: x, y = self.A, self.rd_direct(b1)
            elif lo in (6, 7): x, y = self.rd_ind(self.R(lo & 1)), b1
            else: x, y = self.R(lo - 8), b1
            self.C = 1 if x < y else 0
            self.pc = rel(b2, pc + 3) if x != y else pc + 3; return
        # XCH
        if hi == 0xC and lo >= 5:
            if lo == 5:
                v = self.rd_direct(b1); self.wr_direct(b1, self.A); self.A = v; self.pc = pc + 2; return
            if lo in (6, 7):
                r = self.R(lo & 1); v = self.rd_ind(r); self.wr_ind(r, self.A); self.A = v; self.pc = pc + 1; return
            v = self.R(lo - 8); self.setR(lo - 8, self.A); self.A = v; self.pc = pc + 1; return
        # DJNZ Rn
        if hi == 0xD and lo >= 8:
            v = (self.R(lo - 8) - 1) & 0xFF; self.setR(lo - 8, v)
            self.pc = rel(b1, pc + 2) if v else pc + 2; return
        if op in (0xD6, 0xD7):
            r = self.R(op & 1); v = self.rd_ind(r)
            a = self.A
            self.A = (a & 0xF0) | (v & 0x0F); self.wr_ind(r, (v & 0xF0) | (a & 0x0F))
            self.pc = pc + 1; return
        if op in (0xE2, 0xE3):
            self.A = self.xread(self.sfr[MPAGE] << 8 | self.R(op & 1)); self.pc = pc + 1; return
        if op in (0xF2, 0xF3):
            self.xwrite(self.sfr[MPAGE] << 8 | self.R(op & 1), self.A); self.pc = pc + 1; return

        if op == 0x00: self.pc = pc + 1; return
        if op == 0x02: self.pc = b1 << 8 | b2; return
        if op == 0x03: a = self.A; self.A = (a >> 1) | ((a & 1) << 7); self.pc = pc + 1; return
        if op == 0x12:
            n = pc + 3; self.push(n & 0xFF); self.push(n >> 8); self.pc = b1 << 8 | b2; return
        if op == 0x13: a = self.A; c = self.C; self.C = a & 1; self.A = (a >> 1) | (c << 7); self.pc = pc + 1; return
        if op == 0x22: h = self.pop(); l = self.pop(); self.pc = h << 8 | l; return
        if op == 0x32:
            h = self.pop(); l = self.pop(); self.pc = h << 8 | l
            if self.in_isr: self.in_isr.pop()
            return
        if op == 0x23: a = self.A; self.A = ((a << 1) | (a >> 7)); self.pc = pc + 1; return
        if op == 0x33: a = self.A; c = self.C; self.C = a >> 7; self.A = (a << 1) | c; self.pc = pc + 1; return
        if op in (0x10, 0x20, 0x30):
            v = self.rd_bit(b1)
            take = (v == 1) if op != 0x30 else (v == 0)
            if op == 0x10 and v: self.wr_bit(b1, 0)
            self.pc = rel(b2, pc + 3) if take else pc + 3; return
        if op in (0x40, 0x50, 0x60, 0x70):
            cond = {0x40: self.C == 1, 0x50: self.C == 0, 0x60: self.A == 0, 0x70: self.A != 0}[op]
            self.pc = rel(b1, pc + 2) if cond else pc + 2; return
        if op == 0x80: self.pc = rel(b1, pc + 2); return
        if op in (0x42, 0x52, 0x62):
            v = self.rd_direct(b1)
            v = {0x42: v | self.A, 0x52: v & self.A, 0x62: v ^ self.A}[op]
            self.wr_direct(b1, v); self.pc = pc + 2; return
        if op in (0x43, 0x53, 0x63):
            v = self.rd_direct(b1)
            v = {0x43: v | b2, 0x53: v & b2, 0x63: v ^ b2}[op]
            self.wr_direct(b1, v); self.pc = pc + 3; return
        if op == 0x72: self.C = self.C | self.rd_bit(b1); self.pc = pc + 2; return
        if op == 0x82: self.C = self.C & self.rd_bit(b1); self.pc = pc + 2; return
        if op == 0xA0: self.C = self.C | (1 - self.rd_bit(b1)); self.pc = pc + 2; return
        if op == 0xB0: self.C = self.C & (1 - self.rd_bit(b1)); self.pc = pc + 2; return
        if op == 0x73: self.pc = (self.A + self.DPTR) & 0xFFFF; return
        if op == 0x74: self.A = b1; self.pc = pc + 2; return
        if op == 0x75: self.wr_direct(b1, b2); self.pc = pc + 3; return
        if op == 0x83: self.A = self.code((pc + 1 + self.A) & 0xFFFF); self.pc = pc + 1; return
        if op == 0x84:
            a, b = self.A, self.sfr[B]
            psw = self.sfr[PSW] & ~(0x80 | 0x04)
            if b == 0: psw |= 0x04
            else: self.A = a // b; self.sfr[B] = a % b
            self.sfr[PSW] = psw; self.pc = pc + 1; return
        if op == 0x85: self.wr_direct(b2, self.rd_direct(b1)); self.pc = pc + 3; return
        if op == 0x90: self.DPTR = b1 << 8 | b2; self.pc = pc + 3; return
        if op == 0x92: self.wr_bit(b1, self.C); self.pc = pc + 2; return
        if op == 0x93: self.A = self.code((self.A + self.DPTR) & 0xFFFF); self.pc = pc + 1; return
        if op == 0xA2: self.C = self.rd_bit(b1); self.pc = pc + 2; return
        if op == 0xA3: self.DPTR = (self.DPTR + 1) & 0xFFFF; self.pc = pc + 1; return
        if op == 0xA4:
            r = self.A * self.sfr[B]
            self.A = r; self.sfr[B] = r >> 8
            psw = self.sfr[PSW] & ~(0x80 | 0x04)
            if r > 0xFF: psw |= 0x04
            self.sfr[PSW] = psw; self.pc = pc + 1; return
        if op == 0xB2: self.wr_bit(b1, 1 - self.rd_bit(b1)); self.pc = pc + 2; return
        if op == 0xB3: self.C = 1 - self.C; self.pc = pc + 1; return
        if op == 0xC0: self.push(self.rd_direct(b1)); self.pc = pc + 2; return
        if op == 0xD0: self.wr_direct(b1, self.pop()); self.pc = pc + 2; return
        if op == 0xC2: self.wr_bit(b1, 0); self.pc = pc + 2; return
        if op == 0xC3: self.C = 0; self.pc = pc + 1; return
        if op == 0xC4: a = self.A; self.A = (a << 4) | (a >> 4); self.pc = pc + 1; return
        if op == 0xD2: self.wr_bit(b1, 1); self.pc = pc + 2; return
        if op == 0xD3: self.C = 1; self.pc = pc + 1; return
        if op == 0xD4:
            a = self.A; c = self.C
            if (a & 0xF) > 9 or (self.sfr[PSW] & 0x40): a += 6
            if (a >> 4) > 9 or c or a > 0xFF: a += 0x60
            if a > 0xFF: self.C = 1
            self.A = a; self.pc = pc + 1; return
        if op == 0xD5:
            v = (self.rd_direct(b1) - 1) & 0xFF; self.wr_direct(b1, v)
            self.pc = rel(b2, pc + 3) if v else pc + 3; return
        if op == 0xE0: self.A = self.xread(self.DPTR); self.pc = pc + 1; return
        if op == 0xE4: self.A = 0; self.pc = pc + 1; return
        if op == 0xF0: self.xwrite(self.DPTR, self.A); self.pc = pc + 1; return
        if op == 0xF4: self.A = ~self.A; self.pc = pc + 1; return
        raise RuntimeError('unimplemented opcode %02X at %04X' % (op, pc))
