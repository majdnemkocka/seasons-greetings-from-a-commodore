#!/usr/bin/env python3
"""Szamitott tablazatok a hohoz, a sorvaltasokhoz, a kameramozgashoz es az also kepszelhez."""
import math, os, re
NTSC = os.environ.get("NTSC") == "1"
def asm(name, data):
    data = [int(v) & 255 for v in data]
    return name + ':\n' + ''.join('    !byte ' + ','.join(map(str, data[i:i + 24])) + '\n' for i in range(0, len(data), 24))
def lohi(name, data): return asm(name + '_lo', [v & 255 for v in data]) + asm(name + '_hi', [v >> 8 for v in data])
SNOW, PTR0, ROW0 = 0x6800, (0x6800 - 0x4000) // 64, 15
NFAR, NMID, NNEAR = 28, 11, 7        # NFAR 4-gyel oszthato
open('build/tables_const.asm', 'w').write(f'NFAR = {NFAR}\nNMID = {NMID}\nNNEAR = {NNEAR}\nFGRP = NFAR/4\nFSIZE = FGRP*12+4\nMSIZE = NMID*6\nNSIZE = NNEAR*6\n')
o = ''
o += lohi('ytab', [SNOW + (y // 21) * 448 + y % 21 * 3 for y in range(273)])
xs = [min(x, 167) for x in range(184)]
o += lohi('xtab', [x // 24 * 64 + x % 24 // 8 for x in xs])
o += asm('mask1', [0x80 >> x % 8 for x in xs]) + asm('mask2', [(0xC0 >> x % 8) & 255 for x in xs])
def sway(amp, f1, f2): return [round(amp / 2 * (1 + .65 * math.sin(2 * math.pi * f1 * i / 256) + .35 * math.sin(2 * math.pi * f2 * i / 256 + 1))) for i in range(256)]
o += asm('sway_far', sway(3, 2, 5)) + asm('sway_mid', sway(8, 2, 5)) + asm('sway_near', sway(14, 1, 3))
o += asm('row_d018', [0x80 if k % 2 == 0 else 0x90 for k in range(11)])
o += asm('row_ptr', [PTR0 + 7 * (k + 1) for k in range(12)])
o += asm('row_smoke', [k + 1 >= 3 for k in range(12)])
o += asm('row_nexty', [ROW0 + 21 * (k + 1) for k in range(12)])
# also szegely: szinek savjai (sor - 256, A szin, B szin); a 267. sornal valt a sprite-sor is
BAR = [(1, 12, 12), (5, 12, 12), (11, 12, 12), (17, 11, 11), (26, 0, 0), (33, 0, 0)]
if NTSC: BAR = [(1, 11, 11), (5, 0, 0)]      # lines of the next frame: the last snow row ends on line 4
o += asm('bar_line', [b[0] for b in BAR] + [0]) + asm('bar_col', [b[1] for b in BAR] + [b[2] for b in BAR])
o += asm('bar_d018', [0x90 if b[0] < (5 if NTSC else 11) else 0x80 for b in BAR]) + f'NBAR = {len(BAR)}\n'
o += asm('second', [3 if y % 21 < 20 else 0 for y in range(273)])
for n, c in (('f_', 'FSIZE'), ('m_', 'MSIZE'), ('n_', 'NSIZE')):
    for v in ('x', 'y', 'lim') if n != 'n_' else ('x', 'y', 'yh', 'spd'): o += f'{n}{v}: !fill {c}, 0\n'
o += 'dummy: !byte 0,0,0,0\n'
open('build/tables.asm', 'w').write(o)
