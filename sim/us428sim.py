#!/usr/bin/env python3
"""Simulated US-428 (EZ-USB AN2131 + FPGA) and a scripted USB host, for testing
the firmware without hardware. Used by test_firmware.py."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from emu8051 import CPU, IE, IP, EIE, EIP, EXIF, SCON0, SBUF0, SCON1, SBUF1

# EZ-USB registers
SETUPDAT, SUDPTRH, SUDPTRL = 0x7FE8, 0x7FD4, 0x7FD5
EP0CS, IN0BUF, IN0BC, OUT0BUF, OUT0BC = 0x7FB4, 0x7F00, 0x7FB5, 0x7EC0, 0x7FC5
USBIRQ, USBIEN, USBBAV, USBCS, FASTXFR = 0x7FAB, 0x7FAE, 0x7FAF, 0x7FD6, 0x7FE2
OUTBUF = {2: 0x7DC0, 4: 0x7CC0, 6: 0x7BC0}
INBUF = {4: 0x7D00, 6: 0x7C00}
IRQ_SUDAV, IRQ_SOF, IRQ_SUTOK, IRQ_SUSP, IRQ_URES = 0, 1, 2, 3, 4

def load_ihx(path):
    img = bytearray(0x10000)
    for l in open(path):
        l = l.strip()
        if not l.startswith(':'): continue
        n = int(l[1:3], 16); a = int(l[3:7], 16); t = int(l[7:9], 16)
        if t == 0:
            for i in range(n): img[a + i] = int(l[9 + 2 * i:11 + 2 * i], 16)
    return img

class USStall(Exception): pass

class US428:
    def __init__(self, fw_path):
        self.cpu = CPU(self)
        self.cpu.mem[:] = load_ihx(fw_path)
        self.usb_pending = 0            # bitmask of IRQ sources
        self.ivec = 0
        self.ep0_in = bytearray()
        self.ep0_done = None            # 'ack' | 'stall'
        self.ep0_out_data = b''
        self.ep0_out_armed = False
        self.out0bsy = 0
        self.stall = 0
        self.usbcs = 0
        self.discon_events = 0
        self.connected = False
        # bulk/interrupt OUT queues and busy flags
        self.outq = {2: [], 4: [], 6: []}
        self.out_busy = {2: 0, 4: 0, 6: 0}
        self.out_len = {2: 0, 4: 0, 6: 0}
        self.in_busy = {4: 0, 6: 0}
        self.in_polled = {4: True, 6: True}
        self.in_packets = {4: [], 6: []}
        # ISO
        self.fastxfr = 0
        self.iso_fast = {0x68: 0, 0x69: 0, 0x6A: 0}   # IN8/9/10 fast strobes this frame
        self.iso_cpu = {0x68: bytearray(), 0x69: bytearray(), 0x6A: bytearray()}
        self.iso_out_avail = 0          # host bytes in OUT10 this frame
        self.iso_out_fast = 0
        self.iso_out_cpu = 0
        self.frames_log = []            # per SOF: dict of what went where
        # FPGA
        self.fpga_writes = []
        self.frames_per_ms = lambda ms: 48
        self.ms = 0
        self.fader_adc = {}             # FPGA 0x21xx address -> value
        self.fpga_status = 0x08         # 0x2110: bit 3 = playback ready
        self.bitstream = bytearray()
        self.buttons = [0] * 7          # pressed bits for report bytes 9..15
        # UARTs
        self.uart_tx = {0: bytearray(), 1: bytearray()}
        self.uart_rx = {0: [], 1: []}
        self.uart_tx_pending = {0: 0, 1: 0}
        self.delays = []
        cpu = self.cpu
        cpu.hooks[0x19AA] = self._hook_delay
        cpu.hooks[0x1835] = self._hook_fpga_byte

    # ---- hooks for slow routines
    def _hook_delay(self, cpu):
        self.delays.append(cpu.R(6) << 8 | cpu.R(7))
        h = cpu.pop(); l = cpu.pop(); cpu.pc = h << 8 | l
        return True
    def _hook_fpga_byte(self, cpu):
        self.bitstream.append(cpu.R(7))
        h = cpu.pop(); l = cpu.pop(); cpu.pc = h << 8 | l
        return True

    # ---- memory hooks
    def code_read(self, cpu, a):
        if a == 0x0045 and cpu.mem[USBBAV] & 1: return self.ivec
        return cpu.mem[a]

    def xread(self, cpu, a):
        if a == EP0CS:
            return (cpu.mem[EP0CS] & 0x01) | (self.out0bsy << 3)
        if a in (0x7FC8, 0x7FCC, 0x7FD0):       # OUT2/4/6CS
            ep = {0x7FC8: 2, 0x7FCC: 4, 0x7FD0: 6}[a]
            return self.out_busy[ep] << 1
        if a in (0x7FC9, 0x7FCD, 0x7FD1):
            ep = {0x7FC9: 2, 0x7FCD: 4, 0x7FD1: 6}[a]
            return self.out_len[ep]
        if a in (0x7FBC, 0x7FC0):              # IN4/6CS
            ep = 4 if a == 0x7FBC else 6
            return self.in_busy[ep] << 1
        if a == USBCS: return self.usbcs
        if a == 0x7F62:                        # OUT10DATA
            if self.fastxfr & 0x80: self.iso_out_fast += 1
            else: self.iso_out_cpu += 1
            return 0
        if a == 0x7F74: return self.iso_out_avail >> 8
        if a == 0x7F75: return self.iso_out_avail & 0xFF
        if a in (0x7F99, 0x7F9A, 0x7F9B):      # PINSA/B/C
            if 0x0400 <= cpu.pc <= 0x0447 and a != 0x7F99:
                # button matrix scan; row = loop index IRAM 0x66, report byte 9+row
                f = ~self.buttons[cpu.iram[0x66] % 7] & 0xFF   # 0 = pressed
                if a == 0x7F9A:
                    return (f & 0xE1) | ((f >> 1) & 1) << 4 | ((f >> 4) & 1) << 1 | 0x0C
                return 0xF3 | (f & 0x0C)
            return 0xFF
        if 0x2000 <= a < 0x2200:
            if a == 0x2118: return self.frames_per_ms(self.ms)
            if a == 0x2110: return self.fpga_status
            return self.fader_adc.get(a, 0)
        return None

    def xwrite(self, cpu, a, v):
        m = cpu.mem
        if a == EP0CS:
            if v & 0x01: m[EP0CS] |= 1; self.ep0_done = 'stall'
            if v & 0x02:
                if self.ep0_done != 'stall': self.ep0_done = 'ack'
            return True
        if a == IN0BC:
            self.ep0_in += bytes(m[IN0BUF:IN0BUF + v]); return True
        if a == OUT0BC:
            # host delivers the data stage right away
            data = self.ep0_out_data
            m[OUT0BUF:OUT0BUF + len(data)] = data
            self.out0bsy = 0
            self.ep0_out_armed = True
            return True
        if a == SUDPTRL:
            p = m[SUDPTRH] << 8 | v
            length = (m[p + 2] | m[p + 3] << 8) if m[p + 1] == 2 else m[p]
            self.ep0_in += bytes(m[p:p + length])
            m[a] = v
            return True
        if a == USBIRQ:
            self.usb_pending &= ~v; return True
        if a == USBCS:
            if (self.usbcs & 0x08) and not (v & 0x08):
                self.discon_events += 1; self.connected = True
            self.usbcs = v; return True
        if a in (0x7FC9, 0x7FCD, 0x7FD1):       # arm OUT2/4/6
            ep = {0x7FC9: 2, 0x7FCD: 4, 0x7FD1: 6}[a]
            self._arm_out(ep); return True
        if a in (0x7FBD, 0x7FC1):              # IN4/6BC
            ep = 4 if a == 0x7FBD else 6
            if self.in_polled[ep]:
                self.in_packets[ep].append(bytes(m[INBUF[ep]:INBUF[ep] + v]))
            else:
                self.in_busy[ep] = 1
            return True
        if a == FASTXFR:
            self.fastxfr = v; m[a] = v; return True
        if a in (0x7F68, 0x7F69, 0x7F6A):
            if self.fastxfr & 0x80: self.iso_fast[a & 0xFF] += 1
            else: self.iso_cpu[a & 0xFF].append(v)
            return True
        if 0x2000 <= a < 0x2200:
            self.fpga_writes.append((a, v)); return True
        return False

    def _arm_out(self, ep):
        if self.outq[ep]:
            pkt = self.outq[ep].pop(0)
            self.cpu.mem[OUTBUF[ep]:OUTBUF[ep] + len(pkt)] = pkt
            self.out_len[ep] = len(pkt)
            self.out_busy[ep] = 0
        else:
            self.out_busy[ep] = 1

    def host_out(self, ep, data):
        for i in range(0, len(data), 64):
            self.outq[ep].append(bytes(data[i:i + 64]))
        if self.out_busy[ep]: self._arm_out(ep)

    def sbuf_write(self, a, v):
        u = 0 if a == SBUF0 else 1
        self.uart_tx[u].append(v)
        self.uart_tx_pending[u] = 3
    def sbuf_read(self, a):
        u = 0 if a == SBUF0 else 1
        return self.uart_rx[u].pop(0) if self.uart_rx[u] else 0

    # ---- interrupts
    def check_irqs(self):
        cpu = self.cpu
        if not cpu.sfr[IE] & 0x80: return
        # UART: complete pending transmissions
        for u in (0, 1):
            if self.uart_tx_pending[u]:
                self.uart_tx_pending[u] -= 1
                if not self.uart_tx_pending[u]:
                    reg = SCON0 if u == 0 else SCON1
                    cpu.sfr[reg] |= 0x02
        s0 = cpu.sfr[SCON0] & 0x03 and cpu.sfr[IE] & 0x10
        s1 = cpu.sfr[SCON1] & 0x03 and cpu.sfr[IE] & 0x40
        if s0 and cpu.irq(0x23, 1 if cpu.sfr[IP] & 0x10 else 0): return
        if s1 and cpu.irq(0x3B, 1 if cpu.sfr[IP] & 0x40 else 0): return
        if cpu.sfr[EIE] & 0x01:
            en = cpu.mem[USBIEN]
            for src in range(5):
                if self.usb_pending & (1 << src) and en & (1 << src):
                    self.ivec = src * 4
                    cpu.sfr[EXIF] |= 0x10
                    if cpu.irq(0x43, 1 if cpu.sfr[EIP] & 0x01 else 0): return
                    break

    def step(self):
        self.check_irqs()
        self.cpu.step()

    def run(self, n):
        for _ in range(n): self.step()

    def sof(self):
        """end the current 1 ms frame and start the next"""
        f = {'ms': self.ms, 'in8': self.iso_fast[0x68], 'in10': self.iso_fast[0x6A],
             'in9': bytes(self.iso_cpu[0x69]), 'in8cpu': len(self.iso_cpu[0x68]),
             'out_fast': self.iso_out_fast, 'out_cpu': self.iso_out_cpu}
        self.frames_log.append(f)
        for k in self.iso_fast: self.iso_fast[k] = 0
        for k in self.iso_cpu: self.iso_cpu[k] = bytearray()
        self.iso_out_fast = self.iso_out_cpu = 0
        self.ms += 1
        self.usb_pending |= 1 << IRQ_SOF

    def run_ms(self, ms, instr_per_ms=3000):
        for _ in range(ms):
            self.sof()
            self.run(instr_per_ms)

    # ---- control transfers
    def setup(self, bmrt, breq, wvalue=0, windex=0, wlength=0, data=b'', max_instr=400000):
        m = self.cpu.mem
        m[SETUPDAT:SETUPDAT + 8] = bytes([bmrt, breq, wvalue & 0xFF, wvalue >> 8,
                                          windex & 0xFF, windex >> 8, wlength & 0xFF, wlength >> 8])
        m[EP0CS] &= ~1
        self.ep0_in = bytearray(); self.ep0_done = None
        self.ep0_out_data = bytes(data); self.ep0_out_armed = False
        self.out0bsy = 1 if data else 0
        self.usb_pending |= 1 << IRQ_SUDAV
        n = 0
        while self.ep0_done is None:
            self.step(); n += 1
            if n % 3000 == 0: self.sof()
            if n > max_instr: raise RuntimeError('control transfer timed out')
        self.run(400)       # host turnaround (status stage, next transaction)
        if self.ep0_done == 'stall': raise USStall('%02x %02x stalled' % (bmrt, breq))
        if data and not self.ep0_out_armed: raise RuntimeError('firmware never accepted the data stage')
        return bytes(self.ep0_in[:wlength])

    def press(self, btn_id, down=True):
        byte, bit = divmod(btn_id, 8)
        if down: self.buttons[byte - 9] |= 1 << bit
        else: self.buttons[byte - 9] &= ~(1 << bit)

    def midi_in_packets(self):
        """drain EP6 IN: list of 4-byte USB-MIDI packets"""
        out = []
        for pk in self.in_packets[6]:
            out += [pk[i:i + 4] for i in range(0, len(pk), 4)]
        self.in_packets[6].clear()
        return out

    def led_state(self):
        """current LED latch bytes as last written to FPGA 0x2019..0x201E"""
        st = {}
        for a, v in self.fpga_writes:
            if 0x2019 <= a <= 0x201E: st[a - 0x2019] = v
        return st

    def get_descriptor(self, typ, idx=0, length=0xFF):
        return self.setup(0x80, 6, typ << 8 | idx, 0, length)
