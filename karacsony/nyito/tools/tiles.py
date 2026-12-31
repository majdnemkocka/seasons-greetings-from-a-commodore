#!/usr/bin/env python3
"""Hatter-karakterek, ho-sprite-ok, palyatablak, idovonal."""
import numpy as np, math, os
NTSC = os.environ.get('NTSC', '0') != '0'
# minden kepernyosor egy minta: 0-2 az egbolt 64x24 keppontos csempeje, 3-5 talaj
# 3: a hotakaro teteje (16 karakter, 24-39), 4: tomor ho (a 40. karakter)
ROWPAT = [0, 1, 2] * 7 + [0, 3, 4, 4]
WRAP = 184                                          # a ho 368 keppont szelesen er korbe: a kep es ket oldalt egy-egy sprite
PITCH, ROWS, TOP = 27, 10, 17                        # ROWS: rows in the tables (RING in the program)
LATHATO = ROWS                                      # rows on the screen
if NTSC: LATHATO, TOP = 9, 24                       # 263 lines: 10 x 27 would not fit in a frame
def bytes_(a): b = a.reshape(a.shape[0], -1, 4); return (b[..., 0] << 6 | b[..., 1] << 4 | b[..., 2] << 2 | b[..., 3]).T.astype(np.uint8)   # [oszlop][sor]
def sky(ph, blur=0):
    a = np.zeros((24, 32), int)                         # tavoli pelyhek, egyenletesen szorva
    for y, x in [(1, 3), (3, 22), (5, 12), (8, 29), (10, 6), (12, 17), (14, 25), (16, 1), (17, 11), (20, 20), (22, 30), (23, 8),
                 (0, 15), (2, 28), (4, 0), (7, 18), (9, 23), (11, 11), (13, 31), (15, 14), (18, 5), (19, 27), (21, 13)]: a[y, x] = 1
    for y, x in [(5, 12), (14, 25), (20, 20), (9, 23), (18, 5), (2, 28)]: a[y, x] = 2
    if blur: a = np.maximum(np.maximum(a > 0, np.roll(a, 1, 1) > 0), np.roll(a, 2, 1) > 0).astype(int)   # 3 keppontnyi elmosas
    b = bytes_(np.roll(a, ph, 1)); return np.concatenate([b, b], 1).ravel()
def kupac():
    """a hotakaro legfelso karaktersora: 64 (multicolor) keppont szeles, korbeer; ugyanaz a vonal, mint a toltokepen"""
    import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../keret')); from dune import DUNE, MAG
    a = np.zeros((8, 64), int)
    for x in range(64): a[8 - (MAG + DUNE[x // 2] - 16):, x] = 2
    return a
def ground(ph): return np.concatenate([bytes_(np.roll(kupac(), ph, 1)).ravel(), np.full(8, 0xAA, np.uint8), np.full(56, 0xAA, np.uint8)])
def sprite(blur, size, yo):
    """blur 0: allo pehely; 1, 2: vizszintes elmosas, az ut kozepen a legsurubb."""
    g = np.zeros((21, 24), int); sh = [["11"], ["11", "11"], ["1111", "1111"]][size]     # ugyanaz a harom alak, mint a falu havaban
    if not blur:
        for j, l in enumerate(sh):
            for i, c in enumerate(l): g[2 * yo + j, 12 - len(l) // 2 + i] = int(c)
    else:
        ln = [[4, 6], [6, 9], [11, 17]][size][blur - 1]; h = [1, 2, 2][size]; w = [[1], [1, .8], [1, .8]][size]
        B = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
        for j in range(h):
            for i in range(ln):
                t = abs((i + .5) / ln * 2 - 1); d = min(1, 1.9 * (1 - t) ** 1.2) * w[j] ** (.4 + 1.1 * t)
                g[2 * yo + j, 12 - ln // 2 + i] = d > B[j & 3, i & 3]
    return np.packbits(g.astype(np.uint8), axis=1).ravel().tolist() + [0]
if __name__ == '__main__':
    rng = np.random.default_rng(12)
    np.concatenate([sky(p) for p in range(4)]).tofile('build/sky.bin'); np.concatenate([sky(p, 1) for p in range(4)]).tofile('build/skyb.bin')
    np.concatenate([bytes_(np.roll(kupac(), ph, 1)).ravel() for ph in range(4)]).tofile('build/ground.bin')
    np.array(sum([sprite(s, z, y) for s in range(3) for z in range(3) for y in range(7)], []) + [0] * 64, np.uint8).tofile('build/sprites.bin')
    L = []
    def tab(n, v, w=16):
        v = [int(x) for x in v]; L.append(n)
        for i in range(0, len(v), w): L.append('        !byte ' + ','.join('$%02x' % (x & 255) for x in v[i:i + w]))
    # pelyhek: 8 sprite x 10 sor; 0-3 az embléma elott, 4-7 mogotte. Oszloponkent mas melyseg: meret, sebesseg, szin.
    # A tablak 10-esevel ismetlodnek. Minden oszlop tiz pelyhe egyenletesen teriti be a teljes szelesseget.
    per = lambda v: (list(v) * 3); SIZE = [2, 2, 1, 1, 1, 0, 0, 0]
    PP = []; XX = []
    for q in range(8):
        x = (rng.permutation(ROWS) + rng.random(ROWS) * .9) / ROWS * WRAP; yo = rng.permutation([0, 1, 2, 3, 4, 5, 6, 1, 3, 5])
        tab(f'x0{q}', per(x)); k = [64 + SIZE[q] * 7 + int(y) for y in yo]; tab(f'p0{q}', per(k)); PP += k; XX.append(x)     # mar az elso kockan teljes a ho
    tab('pimg', PP)
    # idovonal, 4 kepkockankent
    def lerp(t, pts):
        for (a, x), (b, y) in zip(pts, pts[1:]):
            if a <= t < b: u = (t - a) / (b - a); return x + (y - x) * (u * u * (3 - 2 * u))
        return pts[-1][1]
    T = 39.0; n = int(T * 50 / 4); at = lambda t: round(t * 50 / 4)
    fall = [round(lerp(i * .08, [(0, 15), (16.0, 15), (17.4, 0), (26.0, 0), (27.4, 15), (39, 15)])) for i in range(n)]
    orb = [round(lerp(i * .08, [(0, 0), (18.4, 0), (19.8, 15), (23.6, 15), (25.2, 0), (39, 0)])) for i in range(n)]
    tab('tl', [w | o << 4 for w, o in zip(fall, orb)]); fz = next(i for i in range(n) if fall[i] == 0); tot = 4 * sum(fall[:fz])
    st = lambda v: [round(v * 256 * s / 15) for s in range(16)]
    def rate(nm, v): r = st(v); tab(nm + 'l', [x & 255 for x in r]); tab(nm + 'h', [x >> 8 for x in r]); return 4 * sum(r[f] for f in fall[:fz])
    # a fagyas pillanataban a ket sprite-csoport egy vonalban all (egyetlen megszakitas-lanc eleg), a sodrodas pedig nulla
    PF = 23 if NTSC else 12                             # NTSC: line 249 has to fall between two rows here too
    y0 = []
    for g, v in enumerate([1.45, .85]): d = rate(f'vy{g}', v); y0.append((PF * 256 - d) % (PITCH * 256))
    rate('vs', .55)
    tab('y0', sum([[y & 255, y >> 8] for y in y0], []))
    # vizszintes sebessegek, 2 keppontos egyseg/kocka 8.8: enyhe szel, illetve a keringo kamera (elol balra, hatul jobbra)
    OV = [-6.6, -4.9, -3.5, -2.3, 1.1, 1.6, 2.1, 2.6]; DV = [.95, .78, .62, .5, .4, .33, .27, .22]
    tab('vbase', [round(v / 2 * 256 / 15) for v in [2 * v for v in DV] + OV])   # egy fokozat; a program szoroz. A szel csak minden 2. kockaban lep
    sv = [round(.3 / 2 * 256 * math.cos(2 * math.pi * i / 64)) & 65535 for i in range(64)]; np.array([x & 255 for x in sv] + [x >> 8 for x in sv], np.uint8).tofile('build/sway.bin')
    tab('gust', [round(9.5 + 5.5 * math.sin(2 * math.pi * i / 32) * math.cos(2 * math.pi * i / 32 * 2 + 1)) for i in range(32)])
    q = 4 * sum(orb); o = [min(65535, round(65536 * s / q)) for s in range(16)]; tab('osl', [x & 255 for x in o]); tab('osh', [x >> 8 for x in o])
    b = [round(.95 * 256 * s / 15) for s in range(16)]; tab('hb', b)
    k = max(1, round(1.1 * q / 15 / 64)); h = [k * 64 * 256 * s / q for s in range(16)]; tab('hc', [round(v) & 255 for v in h]); tab('hch', [round(v) >> 8 for v in h])   # a kor vegere a hotakaro pontosan a helyere er
    fr = []
    for t in range(128):
        k = round(-(t * 96 / 128)) % 96; k = k - 96 if k >= 48 else k
        fr.append(k + 24 if abs(k) <= 24 else (72 - k if k > 0 else -24 - k) | 128)
    tab('orbfr', fr); tab('rowpat', ROWPAT); tab('fgrp', [i * 4 // 49 for i in range(49)] + [4])
    # esemenyek: (idovonal-index, muvelet)
    ev = [(2.4, 'ev_cells'), (3.0, 'ev_app'), (8.7, 'ev_bury'), (25.4, 'ev_load'), (26.6, 'ev_stop'), (27.4, 'ev_van')]
    tab('ev_l', [at(t) & 255 for t, _ in ev] + [255]); tab('ev_h', [at(t) >> 8 for t, _ in ev] + [255])
    L += ['evj'] + [f'        !word {e}' for _, e in ev]
    L += [f'TLEN = {n}', f'PITCH = {PITCH}', f'ROWS = {LATHATO}', f'RING = {ROWS}', f'YTOP = {TOP}', f'WRAP = {WRAP}']
    assert all(TOP + PITCH * (LATHATO - 1) + (y >> 8) >= 250 for y in y0), y0     # at_ures: the last row starts in the border
    f = lambda i: f'frames+{380 * i}' if i < 43 else f'frames2+{380 * (i - 43)}' if i < 49 else 'front'
    L += ['frlo'] + [f'        !byte <({f(i)})' for i in range(50)] + ['frhi'] + [f'        !byte >({f(i)})' for i in range(50)]
    c = [(p * 384 + j * 48) for p in range(4) for j in range(8)]
    L += ['sklo'] + [f'        !byte <(sky+{x})' for x in c] + ['skhi'] + [f'        !byte >(sky+{x})' for x in c]
    open('build/tables.asm', 'w').write('\n'.join(L) + '\n'); print(n, fz, y0)
    # atkotes a toltokeptol (src/atkot.asm): visszaszamolva, hogy az AT_N. kockan epp a nyito kezdoallapota jojjon ki
    AT_N, V = 455, [round(1.45 * 256), round(.85 * 256)]; T2 = 180
    if NTSC: AT_N, T2, V = 546, 216, [round(1.45 * 256 * 5 / 6), round(.85 * 256 * 5 / 6)]      # this part moves in all 60 frames
    A = [f'AT_N = {AT_N}', f'AT_T2 = {T2}']
    for g in 0, 1:
        z = (y0[g] - (AT_N - 1) * V[g]) % (PITCH * 256); A += [f'AT_PH{g} = {z}', f'AT_V{g} = {V[g]}', f'AT_RO{g} = {(z + (AT_N - 1) * V[g]) // (PITCH * 256) % ROWS}']
    b = lambda v: '        !byte ' + ','.join(map(str, v))
    A += ['!macro at_tablak {', 'atmsb', b([sum(1 << (2 * s + g) for s in range(4) if int(XX[s + 4 * g][r]) >= 128) for g in (0, 1) for r in range(ROWS)]), 'otab']
    A += [b([0x78 + [0, 2, 4, 1, 3][(i + s) % 5] for i in range(5)] + [0x78 + [0, 2, 4, 1, 3][(i + 4 - s) % 5] for i in range(5)]) for s in range(4)] + ['}']
    BAY = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
    A += ['!macro at_minta {', b([sum((3 if 0 else 1) << (7 - x) for x in range(8) if BAY[y * 4 + x % 4] >= 2 * (i + 1)) for i in range(8) for y in range(4)]), '}']
    import re; lab = dict(re.findall(r'\s(\w+)\s*= (\$\w+)', open('../build/keret.lab').read()))
    A += [f'K_{n} = {lab[l]}' for n, l in [('PH', 'r_ph'), ('ID', 'r_id'), ('T', 'r_t'), ('KOCKA', 'kocka')]] + ['K_MODE = $18', 'plain_ = $1f']
    open('build/atkot.inc', 'w').write('\n'.join(A) + '\n')
