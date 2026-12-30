#!/usr/bin/env python3
"""Forgatokonyv utesenkent (128 utes, 20 kocka): build/tanc.asm. sw: dolescel (-15..15), ro: fordulas (64 = teljes kor), fl: 1 ugras, 2 huppanas, 4 nagy ugras, 8/16 kar (0-2), gy/gz: a ket gyerek mozdulata az utesre es a kesleltetett nyolcadra."""
U = 128; sw, ro, fl = [0] * U, [0] * U, [0] * U; gy = [(0, 0)] * U; gz = [(0, 0)] * U; kar = [0] * U
for b in range(11, 40): gy[b] = (b & 1, 1 - (b & 1)) if b < 34 else (0, 0)
def dob(b, ki):                                                             # hogolyo: elotte lendit, dob; a masik nez, majd guggol
    for q, m in ((b - 1, (4, 4)), (b, (5, 5)), (b + 1, (0, 7)), (b + 2, (7, 2))):
        k = [0, 0]; v = [0, 0]; k[ki], v[ki] = m if q != b + 1 else (0, 0); k[1 - ki] = v[1 - ki] = {b - 1: 0, b: 0, b + 1: 7, b + 2: 6}[q]; gy[q], gz[q] = tuple(k), tuple(v)
for b in range(24, 32): gy[b] = (7, 3) if b & 1 else (2, 7); gz[b] = (0, 1)
dob(21, 0); dob(24, 1); dob(27, 0)                                          # a kep kb. a 19. utestol el (addig bont a gep)
for b in (32, 33): gy[b] = gz[b] = (7, 7)
gy[34] = gz[34] = (6, 6); fl[34] = 2; gy[35] = gz[35] = (0, 0)
sw[36], sw[37] = 4, -4; ro[38], ro[39], ro[40] = -12, 24, -12; fl[39] = 2; gy[37] = (7, 7)
rt = [None] * U                                                             # fordulasi cel (abszolut)
rt[38], rt[39], rt[40] = -11, 11, 0
for b in range(40, 120):
    k = b - 40; p = 1 if b & 1 else -1
    if b < 56:                                                              # A: ringas, aztan csavaras
        sw[b] = 8 * p; kar[b] = 1
        if b >= 48: rt[b] = 9 * p
    elif b < 72:                                                            # A: ugrasok, ket porges
        sw[b] = 6 * p; fl[b] = 0 if b & 1 else 1; kar[b] = 0 if b & 1 else 2; rt[b] = {56: 0, 64: 64, 68: 0}.get(b)
    elif b < 88:                                                            # B: twist, a vegen kettos porges
        sw[b] = 5 * p; kar[b] = b & 1; rt[b] = 14 * p if b < 84 else {84: 64, 86: 128}.get(b)
    elif b < 104:                                                           # A': nagy, lassu hajlasok
        sw[b] = 11 if (b >> 1) & 1 else -11; kar[b] = 2 if b & 2 else 0; fl[b] = 1 if b % 4 == 3 else 0; rt[b] = {90: 122, 92: 192, 94: 198, 96: 128, 98: 134, 100: 192}.get(b)
    else:                                                                   # G-dur: minden egyszerre
        sw[b] = 9 * p; fl[b] = 0 if b & 1 else 1; kar[b] = 2 if b & 1 else 1; rt[b] = 192 + 10 * p if b % 8 < 2 else {106: 256, 107: 256, 110: 192, 114: 256, 118: 192}.get(b)
    gy[b] = (2, 3) if b & 1 else (3, 2); gz[b] = (0, 0) if b < 72 else (1, 1)
    if b % 8 == 7: gy[b] = (7, 7)
    if b >= 104: gy[b], gz[b] = ((6, 7), (0, 3)) if b & 1 else ((7, 6), (2, 0))  # a ket gyerek felvaltva ugrik es guggol
rt[120] = 192; m = 0
for b in range(U):
    if rt[b] is not None: ro[b] = rt[b] - m; m = rt[b]
sw[120] = 0; fl[120] = 4; fl[122] = 2
for b in range(120, U): kar[b] = 2 if b < 124 else 1; sw[b] = [0, 5, -4, 0, 0, 0, 0, 0][b - 120]
gy[120] = gz[120] = (7, 7); gy[121] = (2, 3); gy[122], gz[122] = (6, 7), (6, 0); gy[123] = gz[123] = (4, 7); gy[124] = gz[124] = (5, 7); gy[125] = (0, 7)
print('forgas osszege', sum(ro) % 64)
def asm(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 32])) + '\n' for i in range(0, U, 32))
open('build/tanc.asm', 'w').write(asm('e_sw', sw) + asm('e_ro', ro) + asm('e_fl', [f | k << 3 for f, k in zip(fl, kar)]) + asm('e_gy', [a << 4 | b for a, b in gy]) + asm('e_gz', [a << 4 | b for a, b in gz]))
