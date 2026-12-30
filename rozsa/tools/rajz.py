#!/usr/bin/env python3
"""A rozsaablak rajza: uvegtablak (sorszamozott mezok), olomkeret, ko, es minden tabla szine/helye.
P: 200x160 tabla-terkep (0 = fekete), mc keppontok. T: tablak adatai."""
import numpy as np, math
W, H = 160, 200; CX, CY, RR = 160, 82, 80                       # kepernyo-keppont
Y, X = np.mgrid[0:H, 0:W]; x = X * 2 + 1 - CX; y = Y + .5 - CY; R = np.hypot(x, y); A = np.arctan2(x, -y) % (2 * math.pi)   # 0 = fent, oramutato szerint
P = np.zeros((H, W), int); T = [dict(szin=0, r=0, a=0, fajta='')]   # 0. tabla: fekete
KEK, BIBOR, PIROS, ZOLD, ARANY, FEHER, TEST, KO, FAL, EGK, BARNA = range(11)
def uj(m, szin, r, a, fajta):
    if m.sum() < 5 and fajta != 'oldal': return
    T.append(dict(szin=szin, r=r, a=a % (2 * math.pi), fajta=fajta)); P[m] = len(T) - 1
def fold(n, el=0):                                               # a legkozelebbi n-ed fok tengelye: index, szogelteres
    b = 2 * math.pi / n; k = np.floor((A - el) / b + .5).astype(int); return k % n, (A - el) - k * b
O = 1.5                                                          # olomvonal felszelessege
# kulso kogyuru: 32 ko, kozottuk hezag
k, d = fold(32)
ko = (R > 74.5) & (R < 80.5) & (np.abs(d) * R > .9)
for i in range(16): uj(ko & (k // 2 == i), KO, 77, (i * 2 + .5) * math.pi / 16, 'ko')
# kulso kor: 16 rozetta + csucsok kozte
k, d = fold(16); u, v = R * np.sin(d), R * np.cos(d)
def ro(r0, rad): return np.hypot(u, v - r0) < rad
for i in range(16):
    a = i * math.pi / 8; s = k == i
    uj(s & ro(64.5, 9.2) & ~ro(64.5, 4.6 + 0), (PIROS, KEK)[i % 2], 64.5, a, 'gyuru')
    uj(s & ro(64.5, 3.4), ARANY, 64.5, a, 'mag')
k2, d2 = fold(16, math.pi / 16)
for i in range(16):
    s = (k2 == i) & (R > 57) & (R < 73.2) & ~ro(64.5, 10.9)
    uj(s & (R > 66), (BIBOR, ZOLD)[i % 2], 71, i * math.pi / 8 + math.pi / 16, 'csucs')
# szirmok: 16 hosszu, csucsives szirom, hosszaban ketteosztva, belul mag
b = math.pi / 16
for i in range(16):
    a = i * math.pi / 8; s = k == i; el = np.abs(u) < np.minimum(np.abs(v) * math.tan(b) - O, 40)
    ive = v < 53.6 - np.abs(u) ** 1.6 * .16
    sz = s & el & ive & (v > 36.4)
    uj(sz & (v > 46.2), (KEK, PIROS)[i % 2], 50, a, 'hegy')
    uj(sz & (v < 44.6) & (u < -.6), (EGK, BIBOR)[i % 2], 39, a - .07, 'szirom')
    uj(sz & (v < 44.6) & (u > .6), (EGK, BIBOR)[i % 2], 39, a + .07, 'szirom')
# kitoltes: ami a rozsan belul uresen maradt, az is uveg
def tagit(m, n):
    for _ in range(n): q = m.copy(); q[:, 1:] |= m[:, :-1]; q[:, :-1] |= m[:, 1:]; q[1:] |= m[:-1]; q[:-1] |= m[1:]; m = q
    return m
sz0 = tagit(P > 0, 1)
for i in range(16):
    s = k2 == i; a = i * math.pi / 8 + math.pi / 16
    uj(s & ~sz0 & (R > 50) & (R < 66), EGK if i % 2 else ARANY, 57, a, 'kitolt')
gyu = (R > 32.6) & (R < 35.2)
for i in range(8): uj(gyu & ~sz0 & (np.floor(A / (math.pi / 4)) == i), ARANY, 34, i * math.pi / 4 + .39, 'gyongy')
# belso ko
# angyal: 32 sugaru kor. A hatter a kor sugaras tablai
import os
def ell(cx, cy, rx, ry, f=0):
    c, s = math.cos(f), math.sin(f); xx, yy = x - cx, y - cy; return ((xx * c + yy * s) / rx) ** 2 + ((-xx * s + yy * c) / ry) ** 2 < 1
M = R < 31.8; sz = np.zeros((H, W), bool)                        # sz: mar foglalt
def ang(m, szin, r, a, fajta='angyal', vast=1.3):
    """uj uvegtabla az angyalban: korulotte olomvonal"""
    global sz
    n = m & M & ~sz; uj(n, szin, r, a, fajta); q = m.copy()
    q[:, 1:] |= m[:, :-1]; q[:, :-1] |= m[:, 1:]; q[1:] |= m[:-1]; q[:-1] |= m[1:]; sz |= q
ang(ell(0, -12.5, 4.4, 5) & (y > -15.5), TEST, 5, 0)                                    # arc
ang(ell(0, -14, 7, 6.8) & (y < -10), BARNA, 6, 0)                    # haj
ang(ell(0, -15, 12, 11.5), ARANY, 9, 0, 'dics')                                      # dicsfeny
ang(ell(-1.9, 5.5, 3.2, 1.9) | ell(1.9, 5.5, 3.2, 1.9), TEST, 3, 0)                              # osszetett kez
for o in (-1, 1):
    ang((np.abs(x * o - (5 + (y + 3) * .28)) < 3.2) & (y > -4) & (y < 8.5), EGK, 6, o)     # ruhaujj
ang((np.abs(x) < 3.4 + (y + 4) * .10) & (y > -4) & (y < 32), FEHER, 2, 0)                # palast kozepe
for o in (-1, 1): ang((x * o > 0) & (np.abs(x) < 6 + (y + 5) * .32) & (y > 8) & (y < 32), KEK, 8, 3.1 - o * .3)
for o in (-1, 1):                                               # szarnyak: harom tollsor
    for j, (rx, ry, cx, cy) in enumerate(((7, 14, 13, 1), (6, 17, 19, 3), (5.5, 18, 25, 4))):
        ang(ell(o * cx, cy, rx, ry, -o * .22) , (FEHER, EGK, FEHER)[j], 12 + 6 * j, o * (1.2 + .2 * j), 'szarny')
k8, d8 = fold(12)
for i in range(12): uj(M & ~sz & (k8 == i) & (np.abs(d8) * R > .8), (PIROS, BIBOR)[i % 2], 28, i * math.pi / 6, 'hatter')
# oldalablakok: 5 cella szeles csucsives, atlos racs
for o in (0, 1):
    cx = (40, 280)[o]; xx = X * 2 + 1 - cx; t0, t1 = 46, 158
    benn = (np.abs(xx) < 17) & (Y > t0) & (Y < t1) & ((Y > t0 + 26) | (np.hypot(np.abs(xx) + 12, Y - (t0 + 26)) < 28.5))
    ker = (np.abs(xx) < 22) & (Y > t0 - 7) & (Y < t1 + 5) & ((Y > t0 + 26) | (np.hypot(np.abs(xx) + 12, Y - (t0 + 26)) < 34.5)) & ~((np.abs(xx) < 18.5) & (Y < t1 + 1) & ((Y > t0 + 26) | (np.hypot(np.abs(xx) + 12, Y - (t0 + 26)) < 30)))
    if o == 0: L0 = len(T)
    n = 0
    def lp(m, szin, r, a):
        """a jobb ablak a bal tablait hasznalja"""
        global n
        if o == 0: uj(m, szin, r, math.atan2(-120, -(t0 + (r - 60) * 2 + 8 - CY)) if r < 130 and szin != KO else a, 'oldal')
        else: P[m] = L0 + n
        n += 1
    for j in range(7):
        yy = Y - (t0 + 9 + 16 * j); dm = np.abs(xx) / 17 + np.abs(yy - 8) / 8
        lp(benn & (yy >= 0) & (yy < 16) & (dm < .82) & ~(dm < .34), (EGK, KEK)[j % 2], 60 + j * 8, 4.2)
        lp(benn & (yy >= 0) & (yy < 16) & (dm < .22), PIROS, 60 + j * 8, 4.2)
        lp(benn & (yy >= 0) & (yy < 16) & (dm > 1.08), (BIBOR, KEK)[j % 2], 64 + j * 8, 4.2)
    lp(benn & (Y < t0 + 8), ARANY, 50, 4.5)
    lp(ker, KO, 70, 4.2)

# fal: cellankent egy szin; a tabla a szog (32 szelet) es a tavolsag (3 sav) szerint
F0 = len(T); cyy, cxx = np.mgrid[0:25, 0:40]; fx, fy = cxx * 8 + 4 - CX, cyy * 8 + 4 - CY; FR = np.hypot(fx, fy); FA = np.arctan2(fx, -fy) % (2 * math.pi)
FT = np.zeros((25, 40), int); fs = {}
for r in range(20):
    for c in range(40):
        q = P[r * 8:r * 8 + 8, c * 4:c * 4 + 4]
        j = 0 if FR[r, c] < 104 else 1 if FR[r, c] < 134 else 2; g = int(FA[r, c] / (2 * math.pi) * 32) % 32
        if FR[r, c] < 76: continue
        if (g, j) not in fs: fs[g, j] = len(T); T.append(dict(szin=FAL, r=(92, 118, 150)[j], a=(g + .5) * math.pi / 16, fajta='fal'))
        FT[r, c] = fs[g, j]
