#!/usr/bin/env python3
"""A varosi jelenet adatai: karakterek, eg es hold, haz-sablonok, utcasor (a zenehez igazitott kemenyekkel), sprite-ok, fenytablak."""
import numpy as np, math, random, os
import haz, szan
from haz import SOR, HAZ, SZIN
B = lambda a: np.packbits(a.astype(np.uint8), axis=1)
def asm(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
OUT = []
def tab(q, d): OUT.append(asm(q, d))
# ================= katedralis a vegere: fekete tomeg havas parkanyokkal, vilagito csucsives ablakokkal
def katedralis(w):
    h = haz.Haz(w); LED = haz.K('######## ##.##### .#...##. ........ ........ ........ ........ ........')
    lep = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    for r, a, z in ((9, 0, 5), (4, 5, 11), (0, 11, w)):
        for c in range(a, min(z, w)): h.cella(r, c, 1 if c < z - 1 else 2, haz.HO_TETO[c % 3] & LED if 0 else LED)
    for c0 in range(7, w - 3, 6):
        t = 5 if c0 > 11 else 6
        for r in range(t, 13):
            for c in (c0, c0 + 1):
                p = haz.K('.......# .....### ....#### ...##.## ..###.## ..###.## .####.## .####.##') if r == t else haz.K('.####.## .####.## .####.## ........ .####.## .####.## .####.## .####.##')
                h.cella(r, c, 7, p if c == c0 else p[:, ::-1])
        for r in range(t, 14):                              # az ablak fenye a fal kovein
            for c, k in ((c0 - 1, 1), (c0 + 2, 0)): p = haz.KO.copy(); m = np.tile(np.array([[1, 0], [0, 1]]), (4, 4)); q = np.arange(8)[None, :]; q = 7 - q if k else q; h.cella(r, c, 11, p & np.where(q < 3, 1, np.where(q < 6, m, 0)).astype(np.uint8))
        for c in range(c0 - 1, c0 + 3): h.cella(13, c, 2, haz.PARK)
    return h
k = katedralis(23)
for q, a, z in (('K', 0, 17), ('k', 17, 23)): HAZ[q] = haz.Haz(z - a); HAZ[q].b = k.b[:, a * 8:z * 8]; HAZ[q].m = k.m[:, a:z]
KEM = {'A': (6, 3), 'B': (9, 3), 'D': (6, 5), 'G': (8, 2), 'I': (2, 4), 'J': (1, 4)}                 # kemeny helye: oszlop, sor
UTEM = 22; BAR = 88; XH = 13                                              # XH: a kemeny kepernyooszlopa a talalatkor
TAL = [b * 4 for b in range(6, 12)] + [b * 2 for b in range(24, 52)]      # talalatok negyedekben
TAL = [q if i < 6 else q for i, q in enumerate(TAL)]
KAT0 = (27 * BAR * 2 + 320) // 8                                          # a katedralis elso oszlopa: a 27. utem elejen er a kep jobb szelehez
random.seed(int(os.environ.get('MAG', 11)))
def utcasor():
    cel = [q * UTEM * 2 // 8 + XH for q in TAL]; cel = [c for c in cel]
    tolt = {'F': 4, 'E': 6, 'H': 14, 'T': 13, 'C': 8, '1': 1}
    def kitolt(n, utca_eddig):                                                 # legkevesebb ures oszlop, valtozatosan
        if n == 0: return ''
        best = None
        for _ in range(60):
            s = ''; m = n; p = utca_eddig[-1:]
            while m > 0:
                v = [k for k, w in tolt.items() if w <= m and k not in ((utca_eddig + s).replace('1', '')[-2:]) and (k != '1' or p != '1' or m < 4)] or ['1']; k = random.choices(v, [(.4 if k == '1' else 1 if k != 'F' else .6) for k in v])[0]; s += k; m -= tolt[k]; p = k
            u = s.count('1') + 2 * sum(s.count(k) > 1 for k in 'EHTC') ; best = min(best or (99, ''), (u, s))
        return best[1]
    nyal = [(0., 0, ())]                                                  # nyalabkereses a kemenyes hazak sorrendjere: keves res, keves ismetles
    for c in cel:
        uj = []
        for k0, p0, v0 in nyal:
            for k, (o, r) in KEM.items():
                st = c - o
                if st >= p0: uj.append((k0 + ((st - p0) * 1.0 if st - p0 < 4 else .5) + 3 * (k in v0[-1:]) + 1.6 * (k in v0[-2:-1]) + .8 * (k in v0[-3:-2]) + .22 * v0.count(k) + random.random() * .6, st + HAZ[k].w, v0 + (k,)))
        nyal = sorted(uj)[:600]
    s = ''; pos = 0; T = []
    for i, (c, k) in enumerate(zip(cel, nyal[0][2])): o, r = KEM[k]; st = c - o; s += kitolt(st - pos, s) + k; T.append((TAL[i], c, r, st, HAZ[k].w)); pos = st + HAZ[k].w
    s += kitolt(KAT0 - pos, s) + 'Kkkkkkkk'; return s, T
S, T = utcasor(); print(S, len(S), 'haz;', sum(HAZ[k].w for k in S), 'oszlop; ures', S.count('1'))
# --- karakterkeszlet es sablonok
ch = {bytes(8): 0}
def kod(b):
    k = B(b).tobytes(); return ch.setdefault(k, len(ch))
hasz = [k for k in HAZ if k in S]; sab = bytearray(); hk = []
for k in hasz:
    h = HAZ[k]; hk.append((len(sab), h.w))
    c = np.array([[kod(h.b[r * 8:r * 8 + 8, x * 8:x * 8 + 8]) for r in range(SOR)] for x in range(h.w)]); m = np.array([[(0x79 if h.m[r, x] == 11 else (h.m[r, x] << 4) | SZIN[h.m[r, x]]) if c[x, r] else 0 for r in range(SOR)] for x in range(h.w)])
    for x in range(h.w): sab += bytes(c[x].astype(np.uint8)) + bytes(m[x].astype(np.uint8))
assert len(ch) <= 256; print('varos karakterei', len(ch), 'sablon', len(sab))
open('build/varos.ch', 'wb').write(b''.join(ch)); open('build/sablon.bin', 'wb').write(sab)
tab('haz_l', [a & 255 for a, w in hk]); tab('haz_h', [a >> 8 for a, w in hk]); tab('haz_w', [w for a, w in hk]); tab('utca', [hasz.index(k) for k in S] + [hasz.index('k')] * 3)
# talalat: a dobas TES kockaval elobb indul
TES = 30; tk = [q * UTEM for q, *_ in T]
tab('gt_l', [(t - TES) & 255 for t in tk] + [255]); tab('gt_h', [(t - TES) >> 8 for t in tk] + [255]); tab('gt_y', [r * 8 for _, c, r, s, w in T]); tab('gt_c', [c & 255 for _, c, r, s, w in T]); tab('gt_s', [s & 255 for _, c, r, s, w in T]); tab('gt_w', [w for _, c, r, s, w in T])
tab('es_q', [min(255, round(256 * (.18 * (i / TES) + .82 * (i / TES) ** 2))) for i in range(TES + 1)])
# ================= eg: hold es udvara (40 x 10 cella)
rng = np.random.default_rng(4); H, W = 80, 320; Y, X = np.mgrid[0:H, 0:W] + .5; cx, cy, R = 18.5 * 8, 40, 29.5; d = np.hypot(X - cx, Y - cy)
def zaj(l, s):                                            # sima zaj
    r = np.random.default_rng(s); g = r.random((H // l + 3, W // l + 3)); yy, xx = Y / l, X / l; y0, x0 = yy.astype(int), xx.astype(int); fy, fx = yy - y0, xx - x0; fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    return (g[y0, x0] * (1 - fx) + g[y0, x0 + 1] * fx) * (1 - fy) + (g[y0 + 1, x0] * (1 - fx) + g[y0 + 1, x0 + 1] * fx) * fy
BAY = np.array([[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26], [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22], [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25], [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]]) / 64 + 1 / 128
D = np.tile(BAY, (10, 40)); 
f = zaj(18, 3) * .55 + zaj(9, 5) * .3 + zaj(5, 6) * .15   # tengerek
hold = 1.10 - .85 * np.clip((f - .50) * 3.2, 0, .62) - .25 * np.clip((d / R) ** 4, 0, 1) * 1; hold -= .30 * np.clip((cx - X - 6) / R + (Y - cy) / R * .6, 0, 1)
abl = np.clip(np.minimum(Y, H - Y) / 11, 0, 1); abl = abl * abl * (3 - 2 * abl)                # az eg savjan (10 sor) belul fogy el, felul es alul is
udv = np.clip(1 - (d - R) / 46, 0, 1) ** 1.9 * .46 * abl
be = d <= R; bit = np.where(be, hold > D, (udv * (.85 + .3 * zaj(6, 9)) > D) & (d > R + 1.2))
ec = {bytes(8): 0}; EK = np.zeros((10, 40), np.uint8); ES = np.zeros((10, 40), np.uint8); lista = [bytes(8)]
for r in range(10):
    for c in range(40):
        p = bit[r * 8:r * 8 + 8, c * 8:c * 8 + 8]
        if not p.any(): continue
        n = be[r * 8:r * 8 + 8, c * 8:c * 8 + 8].mean(); v = hold[r * 8:r * 8 + 8, c * 8:c * 8 + 8].mean()
        p = p & (be[r * 8:r * 8 + 8, c * 8:c * 8 + 8] | ((udv * .5 > D) & (d > R + 1.5))[r * 8:r * 8 + 8, c * 8:c * 8 + 8]) if n > .3 else p
        ES[r, c] = 7 if n > .3 else (8 if d[r * 8 + 4, c * 8 + 4] < R + 11 else 9)
        EK[r, c] = len(lista); lista.append(B(p).tobytes())              # minden cella sajat karakter: a katedralis kepontonkent harapja ki
print('eg karakterei', len(lista)); assert len(lista) < 200; ECSIL = len(lista); assert math.gcd(37, ECSIL - 1) == 1; OUT.append(f'ECSIL = {ECSIL}\n')
open('build/eg.ch', 'wb').write(b''.join(lista).ljust(2048, b'\0')); open('build/eg.map', 'wb').write(EK.tobytes())
# a hold gyulladasa: cellankent kuszob (belulrol kifele, zajosan)
kz = np.clip((np.hypot(np.arange(40) + .5 - cx / 8, (np.arange(10)[:, None] + .5 - 5.5)) / 10 * 34 + rng.random((10, 40)) * 14), 0, 47).astype(int)
open('build/eg.szin', 'wb').write((ES | 0).astype(np.uint8).tobytes())
tab('szur', [int(np.packbits(BAY[y] < (k + 1) / 17)[0]) for k in range(17) for y in range(8)])
# a katedralis korvonala az egen: soronkent hany keppontot kesik az el
pr = np.zeros(80, int)
for y in range(80):
    t = 80 - y                                            # magassag a haztetok felett
    pr[y] = 88 + (0 if t < 26 else (t - 26) * .9 if t < 60 else 31 + (t - 60) * .35) + (3 if t % 9 < 3 and 26 <= t < 60 else 0)
    if 26 <= t < 34: pr[y] = 88 + max(0, 6 - (t - 26)) * 0 + (t - 26) * .9
tab('kat_p', [int(p) & 254 for p in pr])
# ================= sprite-ok
SP = {}; adat = []
def sp(nev, l): SP[nev] = len(adat); adat.extend(l)
def vag(a):                                               # 35 x 24n kep -> felso es also sor; az also 18-20. sora a felso masolata (turomezo a valtashoz), 14-17. ures
    f, l = [], []
    for i in range(a.shape[1] // 24):
        b = a[:, i * 24:i * 24 + 24]; u = b[:21]; o = np.zeros((21, 24), np.uint8); o[:14] = b[21:35]; o[18:21] = u[18:21]; f.append(B(u).tobytes() + b'\0'); l.append(B(o).tobytes() + b'\0')
    return f, l
def sprite(a): a = np.asarray(a, np.uint8); q = np.zeros((21, 24), np.uint8); q[:a.shape[0], :a.shape[1]] = a; return B(q).tobytes() + b'\0'
OR = []
for f in range(szan.FAZ): a, b = vag(szan.par(f / szan.FAZ)); sp(f'par{f}', a + b)
for f in range(szan.FAZ):
    r, o = szan.rudolf(f / szan.FAZ); a, b = vag(r); sp(f'rud{f}', a + b); OR.append(o)
mk = szan.miksprite(); mb = np.zeros((35, 48), np.uint8); mb[:, 0::2] = mk >> 1; mb[:, 1::2] = mk & 1; a, b = vag(mb); sp('mik', a + b)
yy, xx = np.mgrid[0:21, 0:24]; dd = np.hypot(xx - 11.5, yy - 10)
for i, (g, k) in enumerate(((5.0, .30), (6.5, .42), (8.2, .5), (10, .55))):  # orrfeny: tomor mag, pontozott udvar
    sp(f'orr{i}', [sprite((dd < 2.4) | ((dd < g) & (np.clip((1 - dd / g) * 1.5 * k + .10, 0, 1) > np.tile(BAY, (3, 3))[:21, :24]) & (dd > 3.2)))])
def doboz(sz):                                            # porgo ajandek: szalagos kocka
    a = np.zeros((21, 24), np.uint8); c, s = math.cos(sz), math.sin(sz); u = (xx - 6) * c + (yy - 6) * s; v = -(xx - 6) * s + (yy - 6) * c
    a[(abs(u) < 5) & (abs(v) < 4.3)] = 1; a[(abs(u) < .75) & (abs(v) < 4.3)] = 0; a[(abs(v + 1.6) < .6) & (abs(u) < 5)] = 0; a[(abs(abs(u) - 2) < 1) & (abs(v + 5.6) < 1)] = 1; return a
for i in range(4): sp(f'aj{i}', [sprite(doboz(i * math.pi / 8 + .1))])
r2 = np.random.default_rng(3)
for i in range(4):                                        # szikraeso a kemeny folott
    a = np.zeros((21, 24), np.uint8)
    for j in range(16): w = math.pi * (j + .5) / 16; q = (3 + 2.6 * i) * (.7 + .5 * r2.random()); x, y = 11.5 + q * math.cos(w) * 1.1, 17 - q * math.sin(w) + i * i * .5; a[int(np.clip(y, 0, 20)), int(np.clip(x, 0, 23))] = 1 if i < 3 or j % 2 else 0
    sp(f'szi{i}', [sprite(a)])
# tavoli sziluett: dombok, templomtornyok (2x2-es keppontok), alul elenyeszo pontminta
tv = np.zeros((21, 168), np.uint8); xs = np.arange(168); dom = 12 - 2.5 * np.sin(xs / 168 * 2 * np.pi * 2 + 1) - 1.5 * np.sin(xs / 168 * 2 * np.pi * 5) + 6 * np.clip(1 - np.minimum(xs, 167 - xs) / 14, 0, 1)
for x in range(168): tv[int(round(dom[x])):, x] = 1
for x0, w, top, hegy in ((14, 6, 9, 3), (22, 10, 10, 5), (40, 4, 8, 8), (44, 10, 10, 0), (60, 9, 10, 5), (72, 11, 9, 5), (88, 5, 8, 8), (93, 9, 11, 0), (108, 10, 10, 5), (124, 4, 8, 7), (134, 11, 10, 5), (148, 7, 12, 4)):
    tv[top:, x0:x0 + w] = 1
    for i in range(hegy): q = (i + 1) * w / 2 / (hegy); tv[max(0, top - hegy + i), int(x0 + w / 2 - q):int(math.ceil(x0 + w / 2 + q))] = 1
tele = tv.copy(); al = np.clip((21 - yy[:, :1]) / 9, 0, 1) * .8
szel = tele & ~(np.roll(tele, 1, 0) & np.roll(tele, 2, 0) & np.roll(tele, 1, 1) & np.roll(tele, -1, 1)); szel[17:] = 0; tv = szel | tv &  (al > np.tile(BAY[:4, :4] * 0 + np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32, (6, 42))[:21]).astype(np.uint8); tv = tv.astype(np.uint8)
sp('tav', [sprite(tv[:, i * 24:i * 24 + 24]) for i in range(7)])
# kozeli fekete sziluettek: ormok, kemenyek, szelkakas, fenyocsucs; onalloan allo 48 keppontos darabok
def kozel(i):
    a = np.zeros((21, 24), np.uint8)
    def teto(x, top, m): 
        for y in range(top, 21): q = (y - top) * m; a[y, max(0, int(round(x - q))):int(round(x + q)) + 1] = 1
    def tegla(x, w, top): a[top:, x:x + w] = 1; a[top, x - 1:x + w + 1] = 1
    if i == 0: teto(11, 6, .85); tegla(15, 3, 3)
    if i == 1: teto(11, 9, 1.0); a[1:10, 11] = 1; a[3, 8:15] = 1; a[1, 12:15] = 1; a[0:3, 13] = 1
    if i == 2:
        for y in range(0, 21): q = 1 + y % 5 * .9 + y * .30; a[y, max(0, int(12 - q)):int(12 + q)] = 1
    if i == 3: a[11:, 1:23] = 1; tegla(5, 3, 6); tegla(17, 4, 4); a[10, 3:21] = 1
    if i == 4: teto(9, 2, .5); teto(18, 9, .55)
    return a
sp('koz', [sprite(kozel(i)) for i in range(5)])
sp('ures', [bytes(64)])
HELY = [0x4c00 + 64 * i for i in range(16)] + [0x6000 + 64 * i for i in range(128)] + [0x49c0 + 64 * i for i in range(8)]
UR = HELY.index(0x7fc0); assert len(adat) - 1 <= UR; ptr = [(HELY[i] - 0x4000) // 64 for i in range(len(adat) - 1)] + [255]
vs = bytearray(0x2000); v0 = bytearray(0x400)
for i, d in enumerate(adat[:-1]):
    h = HELY[i]
    if h >= 0x6000: vs[h - 0x6000:h - 0x6000 + 64] = d
    else: v0[h - 0x4c00:h - 0x4c00 + 64] = d
open('build/sp0.bin', 'wb').write(v0); open('build/sp1.bin', 'wb').write(vs); print('sprite', len(adat))
g = lambda q, k: [ptr[SP[q] + i] for i in range(k)]
for nev, k in (('par', 3), ('rud', 2)):
    for s, o in (('f', 0), ('a', k)):
        for j in range(k): tab(f'{nev}{s}{j}', [ptr[SP[f'{nev}{f}'] + o + j] for f in range(szan.FAZ)])
for j, x in enumerate(g('mik', 4)): OUT.append(f'MIK{j} = {x}\n')
tab('orrp', [g(f'orr{i}', 1)[0] for i in range(4)]); tab('ajp', [g(f'aj{i}', 1)[0] for i in range(4)]); tab('szip', [g(f'szi{i}', 1)[0] for i in range(4)]); tab('tavp', g('tav', 7)); tab('kozp', g('koz', 5) + [ptr[SP['koz']], 255, ptr[SP['koz'] + 3]])
OUT.append('URES = 255\n'); tab('orr_dx', [int(round(o[0])) - 11 for o in OR]); tab('orr_dy', [int(round(o[1])) - 10 for o in OR])
# ================= orrfeny a tetokon: az orrtol (5 sorral a racs folott) tavolodva gyengul, szintek 0..15, es a szinskalak anyagonkent (paros/paratlan kocka)
FW, FH = 17, 9; ly, lx = np.mgrid[0:FH, 0:FW]; e = np.hypot(lx - 8, ly + 5); L = np.clip(17 - (e - 5.5) * 1.35 + (rng.random((FH, FW)) - .5) * 1.2, 0, 15).astype(int); tab('feny0', L.flatten())
SK = {0: [0] * 6, 1: [15, 15, 10, 10, 10, 7], 2: [12, 12, 12, 10, 10, 10], 3: [9, 9, 9, 2, 8, 10], 4: [2, 2, 2, 2, 10, 10], 5: [11, 11, 11, 2, 2, 10], 6: [11, 11, 2, 2, 10, 10], 7: [7] * 6, 8: [8, 8, 8, 8, 10, 10], 9: [11, 11, 9, 2, 2, 8], 10: [7] * 6}
def skala(o): return [[SK.get(m, [0] * 6)[min(5, int(l / 15 * 5 + (.0 if o else .5)))] for l in range(16)] for m in range(16)]
open('build/skala.bin', 'wb').write(bytes(np.array([skala(0), skala(1)], np.uint8).tobytes()))
# meghajolt fenyzsuztatok es mozgastablak
tab('szin', [round(127 * math.sin(2 * math.pi * i / 256)) for i in range(256)])
OUT.append(f'HOLDX = {int(cx)}\nTES = {TES}\nXH = {XH}\nFAZ = {szan.FAZ}\nFW = {FW}\nFH = {FH}\nKATP = {KAT0 * 8}\n')
ks = lambda x: '\n' not in x[:-1] and ' = ' in x or x.startswith('HOLDX = ')
open('build/allandok.inc', 'w').write(''.join(x for x in OUT if ks(x))); open('build/adat.asm', 'w').write(''.join(x for x in OUT if not ks(x)))
if __name__ == '__main__':
    from PIL import Image
    P = haz.P; im = np.zeros((80, 320, 3), np.uint8)
    for r in range(10):
        for c in range(40): im[r * 8:r * 8 + 8, c * 8:c * 8 + 8] = P[ES[r, c]] * np.unpackbits(np.frombuffer(lista[EK[r, c]], np.uint8)).reshape(8, 8, 1)
    b, m = haz.utca(S); k = haz.kep(b, m); s = [np.vstack([im, k[:, x:x + 320]]) for x in (0, 1000, 2600, 4100)]; a = np.vstack([np.hstack(s[:2]), np.hstack(s[2:])]); Image.fromarray(a).resize((1280, 800), 0).save('/tmp/varos.png')
    q = np.zeros((8 * 22, 16 * 25), np.uint8)
    for i, d in enumerate(adat[-26:]): q[i // 16 * 22:i // 16 * 22 + 21, i % 16 * 25:i % 16 * 25 + 24] = np.unpackbits(np.frombuffer(d[:63], np.uint8)).reshape(21, 24) * 255
    Image.fromarray(q[:44]).resize((1600, 176), 0).save('/tmp/spr.png')
