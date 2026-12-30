#!/usr/bin/env python3
"""egok.py film : kockankent minden kiirando feny ott van-e a kepen, ahova szamoltuk. (film.py, BLOKK=0,0600 felvetele, build/fa.lab)"""
import numpy as np, sys, re

lab = {a: int(b, 16) for a, b in re.findall(r'(\w+)\s*= \$([0-9a-f]+)', open('build/fa.lab').read())}
f = sys.argv[1]; b = np.fromfile(f + '.blk', np.uint8).reshape(-1, 0x600).astype(int); m = np.memmap(f + '.raw', np.uint8, 'r').reshape(-1, 272, 384); m0 = len(b) - len(m)
src = open('build/adat.asm').read()
def tab(q): return np.array([int(x) for x in re.search(q + r'\n((?:        !byte .*\n)+)', src).group(1).replace('!byte', ',').replace('\n', '').split(',') if x.strip()])
fx, fy, fm = tab('fuzx'), tab('fuzy'), tab('fuzm'); ossz = hi = 0; rossz = []
for i in range(1, len(m)):
    q = b[m0 + i - 1]; L = lambda n, k: int(q[lab[n] + k]); e = q[0x0c]; u = q[0x8e]
    if u == 0: P = [(fx[q[0x8b] * 40 + k], fy[q[0x8b] * 40 + k], fm[q[0x8b] * 40 + k], 0) for k in range(40)]
    elif u == 1: P = [(L('LX', e + k), L('LY', e + k), L('LP', e + k), L('LM', e + k) >> (k & 7) & 1) for k in range(q[0x8f])]
    else: continue
    for k, (x, y, p, h) in enumerate(P):
        x = int(x) + 256 * h; X, Y = x + 12 + 3, int(y) - 15 + 3               # a 24. sprite-keppont a kep 36. oszlopa
        if x == 0 or X > 370: continue
        if u == 1 and (q[0xab] >> (k & 7)) & 1: continue                      # a fa mogott: takarhatja
        ossz += 1; v = m[i][Y + (p == 0x12), X]
        if v not in (1, 10, 7, 14, 15, 3): hi += 1; rossz.append((i, k, x, int(y), int(v)))
print('fenyek:', ossz, 'hianyzik:', hi, rossz[:12])
