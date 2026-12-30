#!/usr/bin/env python3
"""A fustos zaras tablai (a vegzonaba): fustcsik keppontjai, hullamai, csillagok; es a fenypont utja. Kimenet: build/veg_adat.asm, build/csillag.bin"""
import math, numpy as np
def asm(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
# mintak: 0 ures, 1 ket keppont, 2 harom, 3-4 laza ketsoros, 5-6 ritka
MI = [[], [0, 1], [-1, 0, 1], [-2, 0, 1], [-1, 1, 2], [-3, 0, 2], [-2, 1, 3]]
P = np.zeros((3, len(MI) * 24), int)
for m, l in enumerate(MI):
    for x in range(24):
        for o in l:
            q = x + o
            if 0 <= q < 24: P[q // 8, m * 24 + x] |= 128 >> (q & 7)
s = ''.join(asm(f'fu_p{i}', P[i]) for i in range(3))
AM = [0, .6, 1.3, 2.2, 3.2, 4.4, 5.8, 7.2]; MP = [(1, 1), (1, 1), (1, 1), (2, 2), (2, 2), (3, 4), (3, 4), (5, 6)]; t = []
for a, m in zip(AM, MP): t += [m[p & 1] * 24 + 11 + int(round(a * math.sin(2 * math.pi * p / 63))) for p in range(84)]
s += asm('fu_h1', t) + asm('fu_h2', [int(round(1.6 * math.sin(2 * math.pi * p * 3 / 63) + .9 * math.sin(2 * math.pi * p * 5 / 63 + 2))) & 255 for p in range(148)])
s += asm('fu_ol', [(0 + i * 84) & 255 for i in range(8)]) + asm('fu_oh', [(i * 84) >> 8 for i in range(8)])
s += asm('fu_tav', [0, 1, 1, 2, 2, 3, 3, 3, 4, 4, 5, 5, 5, 6, 6, 6, 6] + [7] * 15)
rng = np.random.default_rng(9)
XT = np.zeros((12, 5), int); d10 = []
for w in range(12):
    q = 0
    for c, (a, b) in enumerate(((24, 78), (80, 128), (205, 250), (256, 300), (290, 320))):
        XT[w, c] = rng.integers(a, b); q |= (XT[w, c] > 255) << (c + 2)
    d10.append(q)
for c in range(5): s += asm(f'cs_x{c}', XT[:, c])
s += 'fu_ur\n'                                          # 84 bajt 2 es 21 kozott: az ures minta tablaja egyben a csillagok kepe
for c in range(5): s += asm(f'cs_k{c}', [8 + rng.integers(0, 4) for _ in range(12)])
s += asm('fu_ur2', [8] * 24)
s += asm('cs_d', d10)
K = [(181 + 4 * u, 123 + 6 * u - 15 * math.sin(math.pi * u) ** 1.2) for u in ((3 * v * v - 2 * v ** 3) for v in (i / 47 for i in range(48)))]
open('build/veg_adat.asm', 'w').write(s); open('build/ut.asm', 'w').write(asm('ut_x', [round(a) for a, b in K]) + asm('ut_y', [round(b) for a, b in K]))
o = b''
for k in range(4):                                       # csillagok: a sprite elso es utolso 3 sora ures
    a = np.zeros((21, 24), np.uint8); x, y = int(rng.integers(3, 20)), int(rng.integers(5, 15)); a[y, x] = 1
    if k == 0: a[y - 1:y + 2, x] = 1; a[y, x - 1:x + 2] = 1
    if k == 1: a[y, x + 1] = 1
    if k == 3: a[(y + 6) % 12 + 4, (x + 11) % 22] = 1
    o += np.packbits(a, axis=1).tobytes() + b'\0'
a = np.zeros((21, 24), np.uint8); a[0:5, 11:13] = 1; a[0, 10] = 0; o += np.packbits(a, axis=1).tobytes() + b'\0'      # izzo kanoc
l = [(i, x) for i, x in enumerate(o) if x]; L = [q for q in l if q[0] < 256]; H = [q for q in l if q[0] > 255]      # csak a nem nulla bajtok
open('build/veg_adat.asm', 'a').write(f'NCS1 = {len(L)}\nNCS2 = {len(H)}\n' + asm('csh', [i for i, x in L + H]) + asm('csb', [x for i, x in L + H]))
