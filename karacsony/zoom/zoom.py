#!/usr/bin/env python3
"""Rakozelites a macskas ablakra: minden kocka kulon karakterkeszlet + kepernyo (tobbszinu szoveges mod, 160x200, 4 szin).
Az ablakkeret es a mogotte allo szoba kulon tavolsagban van, ezert menet kozben elcsusznak egymason."""
import numpy as np, sys, os
os.makedirs('build', exist_ok=True)
N = int(os.environ.get('KOCKA', 52)); S1 = 58.; ELT = int(os.environ.get('ELT', 7)); MAXK = int(os.environ.get('MAXK', 176))
B4 = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
Y, X = np.mgrid[0:200, 0:160]; X = X * 2 + 1.; Y = Y + .5
D = B4[(np.arange(200) % 4)[:, None], np.arange(160) % 4]
CY, CX = np.mgrid[0:25, 0:40]; cel = lambda f: np.repeat(np.repeat(f, 8, 0), 4, 1)       # cellankent allando arnyalat: kevesebb karakter
VU, VV = [(1, 4), (5, 11), (12, 15)], [(0, 4), (5, 12), (13, 15)]
def szint(v): v = np.clip(v, 0, 3); a = np.floor(v); return np.minimum(3, a + (v - a > D)).astype(np.uint8)
q16 = lambda v: np.round(v * 4) / 4
def kocka(i):
    e = i / (N - 1); e = e * .55 + (3 * e * e - 2 * e ** 3) * .45; s = S1 ** e; L = np.log(s) / np.log(S1)
    ox, oy = 168, 96.5 + (100 - 96.5) * L                                         # a tukortengely karakterhatar: a jobb oldal a bal tukorkepe
    u, v = (X - ox) / s + 8, (Y - oy) / s + 8.5
    cu, cv = (CX * 8 + 4 - ox) / s + 8, (CY * 8 + 4 - oy) / s + 8.5
    be = np.clip((s - 1.5) / 5, 0, 1)                                             # a reszletek fokozatosan bukkannak elo
    # szoba: meleg feny, benne a fa
    t = 1 / (1 / s + 1 / 20.); tu, tv = (X - ox) / t, (Y - oy) / t; cr = np.hypot((CX * 8 + 4 - ox) / t, ((CY * 8 + 4 - oy) / t + 1) * 1.1)
    k = szint(cel(q16(3 - be * np.clip((cr - 5) * .22, 0, 1.7))))
    h = tv + 5.2                                                                  # a fa csucsa 0, alja 10
    fa = np.zeros_like(h, bool)
    for a, b, w in ((0, 3.6, 1.7), (2.4, 6.4, 2.7), (4.9, 9.4, 3.8)): fa |= (h >= a) & (h < b) & (np.abs(tu) < (h - a) / (b - a) * w)
    fa |= (h >= 9.4) & (h < 10.6) & (np.abs(tu) < .5)
    if be > 0:
        k = np.where(fa & (D < be * 1.01), 0, k)
        sz = np.where(fa & (((h * 1.0 - np.abs(tu) * .4) % 2.45) < .28 + .5 / t) & (h < 9.2) & (D < be), 2, k); k = sz                # fuzer
        for a, b in ((-.5, 2.5), (-1.3, 5.3), (0, 4.3), (-2.4, 8.4), (-.9, 7.4), (0, 8.9)):
            if t > 3: k = np.where((np.abs(tu - a) < max(.21, 1 / t)) & (np.abs(h - b) < max(.21, .8 / t)), 3, k)
        st = np.abs(tu) + np.abs(h + .1) * .9 < .75; k = np.where(st & (D < be), 3, k)
    # tejuveges, deres sarkok az uvegen
    # fal: teglak az ablak fenyeben
    d = np.maximum(np.maximum(-cu, cu - 16), np.maximum(-cv - 1, cv - 16.)); f = q16(np.clip(1.7 - d * .22, 0, 1.7) * np.clip((s - 1) / 1.2, 0, 1))
    row = np.floor(v / 4); g = min(1, .55 + 1 / s); fug = (v % 4 < g) | (np.abs((u - 8 + (row % 2) * 4 + 4) % 8 - 4) < g / 2)
    fal = np.where(fug, 0, szint(cel(f)))
    ab = (u >= 0) & (u < 16) & (v >= -1) & (v < 16); uv = np.zeros_like(ab)
    for a, b in VU:
        for c, e_ in VV: uv |= (u >= a) & (u < b) & (v >= c) & (v < e_)
    for q in (-3.5, 3.5): uv &= ~(np.abs(X - ox - q * s) < max(.5 * s, 1.))       # a lec legalabb egy (kettos) keppont
    # keret es osztolecek: a belso el fenyt kap
    el = np.zeros_like(ab); w = .16
    if s > 6:
        for a, b in VU:
            for c, e_ in VV: el |= (u >= a - w) & (u < b + w) & (v >= c - w) & (v < e_ + w)
    lec = np.where(el, 2, np.where(ab & (s > 3), 1, 0))
    ki = np.where(uv, k, np.where(ab | el, lec, fal)).astype(np.uint8)
    return ki
PR = np.array([2, 1])
def kodol(k):
    """Bal oldali 21 oszlop: karakterek (n*8 bajt), utana a kepernyo 40-es sorokban, a jobb fele tetszoleges (-1)."""
    c = (k.reshape(25, 8, 40, 4)[:, :, :21] * np.array([64, 16, 4, 1], np.uint8)).sum(3).astype(np.uint8).transpose(0, 2, 1).reshape(525, 8)
    u, inv, n = np.unique(c, axis=0, return_inverse=True, return_counts=True); inv = inv.reshape(-1); m = len(u)
    px = (np.unpackbits(u, axis=1).reshape(m, 32, 2) @ PR).astype(np.int8); jo = []; uj = np.zeros(m, int)
    for r in np.argsort(-n, kind='stable'):                                      # az alig eltero cellakat osszevonjuk
        if jo:
            t = np.abs(px[jo] - px[r]).sum(1); b = int(np.argmin(t))
            if t[b] <= ELT or len(jo) >= MAXK: uj[r] = b; continue
        uj[r] = len(jo); jo.append(r)
    inv = uj[inv]; u = u[jo]; first = {}; sor = []
    for q in inv:
        if q not in first: first[q] = len(sor); sor.append(q)
    n_ = len(sor); scr = np.full((25, 40), -1); scr[:, :21] = np.array([128 - n_ + first[q] for q in inv]).reshape(25, 21)
    return n_, u[sor], np.concatenate([u[sor].reshape(-1).astype(int), scr.reshape(-1)])
LIT, RLE, MAT = 95, 85, 105                                           # egy-egy kod ciklusban; masolas 16, kitoltes 11 bajtonkent
def csomag(d, lam=float(os.environ.get('LAM', 60))):
    """Bajtos LZ: 1-63 szo szerint, 64-127 kitoltes (2-65), 128-255 masolas (2-129), eltolas 1-255; optimalis felbontas. A -1 bajt barmi lehet."""
    n = len(d); w = d < 0; jo = [None] * n; hossz = np.zeros((256, n + 1), int)
    for o in range(1, 256):
        e = np.zeros(n, bool); e[o:] = w[o:] | ((d[o:] == d[:-o]) & ~w[:-o])
        z = np.where(e, 0, np.arange(n) + 1)                                      # futashossz visszafele
        kov = np.minimum.accumulate(np.where(e, n, np.arange(n))[::-1])[::-1]; hossz[o, :n] = np.where(e, kov - np.arange(n), 0)
    best = [0] * (n + 1); ut = [None] * n; cs = [0] * (n + 1); by = [0] * (n + 1)
    # azonos bajtok futasa (a barmi illeszkedik)
    for i in range(n - 1, -1, -1):
        b = 1e18
        for k in range(1, min(63, n - i) + 1):
            c = best[i + k] + LIT + 16 * k + lam * (1 + k)
            if c < b: b = c; ut[i] = ('L', k)
        v = -1; k = 0
        while i + k < n and k < 65 and (d[i + k] < 0 or v < 0 or d[i + k] == v):
            if d[i + k] >= 0: v = d[i + k]
            k += 1
            if k > 1:
                c = best[i + k] + RLE + 11 * k + lam * 2
                if c < b: b = c; ut[i] = ('R', k, max(v, 0))
        h = np.minimum(np.minimum(hossz[:, i], 129), np.maximum(np.arange(256), 0))  # nem lapolodhat at
        top = int(h.max())
        if top >= 2:
            o = int(np.argmax(h))
            for k in range(2, top + 1):
                c = best[i + k] + MAT + 16 * k + lam * 2
                if c < b: b = c; ut[i] = ('M', k, o)
        best[i] = b
    i = 0; o = bytearray(); cy = 0
    while i < n:
        t = ut[i]; k = t[1]
        if t[0] == 'L': o += bytes([k]) + bytes(max(int(q), 0) for q in d[i:i + k]); cy += LIT + 16 * k
        elif t[0] == 'R': o += bytes([64 + k - 2, t[2]]); cy += RLE + 11 * k
        else: o += bytes([128 + k - 2, t[2]]); cy += MAT + 16 * k
        i += k
    return bytes(o) + b'\0', cy
if __name__ == '__main__':
    fr = []; ki = []; cy = []; ns = []
    from multiprocessing import Pool
    with Pool(4) as p: o = p.map(kodol, p.map(kocka, range(N))); za = p.map(csomag, [q[2][:q[0] * 8] for q in o]); zb = p.map(csomag, [q[2][q[0] * 8:] for q in o]); z = [(a[0] + b[0], a[1] + b[1]) for a, b in zip(za, zb)]
    for i, (n, u, d) in enumerate(o):
        s_ = d[n * 8:].reshape(25, 40)[:, :21] - 128 + n; q = (np.unpackbits(u[s_], axis=2).reshape(25, 21, 8, 4, 2) @ PR).astype(np.uint8).transpose(0, 2, 1, 3).reshape(200, 84)
        fr.append(np.concatenate([q, q[:, 8:][:, ::-1]], 1)); open(f'build/z{i:02d}.cs', 'wb').write(bytes([n]) + z[i][0])
        cy.append(z[i][1] + n * 8 * 16 + 5500)
    print('karakter', [q[0] for q in o]); print('bajt', sum(len(q[0]) for q in z), [len(q[0]) for q in z]); print('ezer ciklus', [round(c / 1000) for c in cy], 'atlag', np.mean(cy))
    from PIL import Image
    P = np.array([(0, 0, 0), (85, 56, 0), (142, 80, 41), (237, 241, 113)], np.uint8); w = [int(q * (N - 1) / 11) for q in range(12)]
    im = Image.new('RGB', (1280, 612))
    for j, i in enumerate(w): im.paste(Image.fromarray(P[np.repeat(fr[min(i, N - 1)], 2, 1)]), (j % 4 * 322, j // 4 * 204))
    im.save('/tmp/zz.png')
