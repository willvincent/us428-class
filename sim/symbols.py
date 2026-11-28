"""symbol addresses from the as31 listing (labels may sit on their own line)"""
import os, re
def load(path=os.path.join(os.path.dirname(__file__), '..', 'out', 'us428fw-class.lst')):
    syms = {}; pending = []
    for line in open(path):
        m = re.match(r'^([0-9A-F]{4}):\s', line)
        lab = re.findall(r'\s([A-Za-z_][A-Za-z_0-9]*):', ' ' + line.split(';')[0])
        if m:
            a = int(m.group(1), 16)
            for p in pending + lab: syms.setdefault(p, a)
            pending = []
        else:
            pending += lab
    return syms
