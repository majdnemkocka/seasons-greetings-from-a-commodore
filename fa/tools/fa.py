#!/usr/bin/env python3
"""A forgo fa rajza: 16 fazis (22,5 fok utan onmagaba er), cellankent feny- es szinosztaly, fuzer, padlo, ajandekok, fenykorok.
Kimenet: build/rajz.npz (a tobbi eszkoz ebbol dolgozik)."""
import numpy as np, math
from multiprocessing import Pool
NF, AG, CX, TOP = 16, 16, 168, 29
B8 = np.array([[0,32,8,40,2,34,10,42],[48,16,56,24,50,18,58,26],[12,44,4,36,14,46,6,38],[60,28,52,20,62,30,54,22],[3,35,11,43,1,33,9,41],[51,19,59,27,49,17,57,25],[15,47,7,39,13,45,5,37],[63,31,55,23,61,29,53,21]]) / 64 + 1 / 128
D = np.tile(B8, (25, 40))
rng = np.random.default_rng(5)
SZ, RMAX = 9, 63                                         # emeletek, legnagyobb sugar
P, S = [], []
for l in range(SZ):
    y0 = 3 + l * 13.4; R = 11 + RMAX * ((l + .6) / SZ) ** 1.05; fel = (l % 2) * math.pi / AG
    n = 2600 + 420 * l; t = rng.random(n) ** .6          # a torzstol kifele
    w = rng.normal(0, 1, n); a = fel + w * (.05 + .16 * (1 - t)) * 2 * math.pi / AG * 1.5
    r = R * t; y = y0 + 21 * t ** 1.25 + 3.4 * np.abs(w) * (1 - .4 * t) + rng.normal(0, .6, n) - 18 * np.clip(t - .8, 0, 1)
    b = .10 + .92 * t ** 2.0 - .17 * np.abs(w) + rng.normal(0, .07, n)      # az agak vege vilagos, a tove arnyekos
    P.append(np.stack([a, r, y], 1)); S.append(b)
P = np.concatenate(P); S = np.concatenate(S)
def kocka(f):
    L = np.zeros((200, 320)); Zb = np.full((200, 320), -9e9)
    for k in range(AG):
        a = P[:, 0] + 2 * math.pi / AG * (k + f / NF); z = P[:, 1] * np.cos(a); x = CX + P[:, 1] * np.sin(a); y = TOP + P[:, 2] + z * .16
        m = z > -14; feny = S * (.66 + .34 * np.clip(np.cos(a + .6), -1, 1)) + .08 * np.cos(a)
        xi, yi = x[m].astype(int), y[m].astype(int); zz, ff = z[m], feny[m]
        o = np.argsort(zz)
        for dx in (0, 1):
            X, Y = xi[o] + dx, yi[o]; q = zz[o] >= Zb[Y, X]; Zb[Y[q], X[q]] = zz[o][q]; L[Y[q], X[q]] = ff[o][q]
    return np.clip(L, 0, .999)
def cellak(a): return np.packbits(a.reshape(25, 8, 40, 8).transpose(0, 2, 1, 3).reshape(1000, 8, 8), axis=2)[:, :, 0]
# --- fuzer: 80 feny, 5 fordulat -------------------------------------------------------------------
N = 80
def pont(k):
    u = k / N; a = k * 2 * math.pi / 16; R = 9 + (RMAX - 3) * u; z = math.cos(a)
    return CX + R * math.sin(a), TOP + 11 + u * 122 + z * R * .16 + 2, z, R
cy, cx = np.mgrid[0:25, 0:40]; cy = cy * 8 + 4; cx = cx * 8 + 4
def feny(f, van, AT):
    """osztaly (0-2: melyik fenyfajta uralja, 3: csak lomb) es fokozat 0-15"""
    E = np.zeros((3, 25, 40))
    for k in range(-3, N + 1):
        q = k + f / NF
        if not 0 <= q <= N: continue
        x, y, z, R = pont(q)
        if z < -.1: continue
        E[k % 3] += (.3 + .7 * max(z, 0)) * 60 / ((cx - x) ** 2 + ((cy - y) * 1.15) ** 2 + 34)
    dom, h, I = E.max(0), E.argmax(0), E.sum(0)
    c = np.where(dom > .62, h, 3)
    v = np.where(c < 3, (dom - .62) / .95 * 15, (I * .45 + AT * 1.5) * 11)
    return np.where(van, c * 16 + np.clip(np.round(v), 0, 15).astype(int), 0).astype(np.uint8)
# --- allo reszek ------------------------------------------------------------------------------------
def minta(rajz):
    """rajz: (sor, oszlop) cellas 0/1 kep -> karakterek"""
    h, w = rajz.shape; return np.packbits(rajz.reshape(h // 8, 8, w // 8, 8).transpose(0, 2, 1, 3).reshape(-1, 8, 8).astype(np.uint8), axis=2)[:, :, 0].reshape(h // 8, w // 8, 8)
def doboz(w, h, masni):
    a = np.zeros((h, w), int); a[7:h, 1:w - 1] = 1; a[7 + 4, 1:w - 1] = 0; m = w // 2
    a[7:h, m - 3] = 0; a[7:h, m + 2] = 0                                             # szalag: ket sotet vonal kozott
    Y, X = np.mgrid[0:h, 0:w]; a[12:h, 1:m - 3] &= ((X + 2 * Y) % 5 > 0)[12:h, 1:m - 3]; a[12:h, m + 3:w - 1] &= ((X + Y) % 2 == 0)[12:h, m + 3:w - 1]
    for s in (-1, 1):                                                                # masni
        e = ((X + .5 - m - s * 4.5) / 4.6) ** 2 + ((Y - 3.5) / 3.) ** 2; a[(e < 1) & (e > .30)] = 1
    a[4:7, m - 1:m + 1] = 1
    return minta(a)
def korong():
    Y, X = np.mgrid[0:24, 0:24]; r = np.hypot(X - 11.5, Y - 11.5); d = np.tile(B8, (3, 3))
    return minta(((r < 11.4) & (d < np.where(r > 9.6, .62, .30))).astype(int))
DITH = [np.packbits((B8 < v).astype(np.uint8), axis=1)[:, 0] for v in (.09, .2, .34, .5, .7)]
KOROK = [(1, 1), (5, 6), (0, 9), (8, 1), (3, 13), (9, 11), (6, 17), (0, 18), (34, 2), (30, 5), (36, 8), (32, 11), (37, 14), (28, 1), (33, 17), (13, 3)]   # bal felso cella (oszlop, sor)
if __name__ == '__main__':
    with Pool(4) as p: L = np.array(p.map(kocka, range(NF)))
    bit = np.array([np.clip(l * 1.22, 0, 1) > D for l in L])
    torzs = np.zeros((200, 320), bool); torzs[168:184, 161:175] = True; torzs &= (np.arange(320) + np.arange(200)[:, None] // 3) % 3 > 0
    C = np.array([cellak(b) for b in bit]); van = C.any(2).any(0).reshape(25, 40)
    # soronkent folytonos legyen (a szinezo sorciklusai igy egyszeruek)
    for r in range(25):
        i = np.nonzero(van[r])[0]
        if len(i): van[r, i[0]:i[-1] + 1] = True
    n = int(van.sum()); scr = np.zeros(1000, np.uint8); idx = np.nonzero(van.ravel())[0]; scr[idx] = np.arange(1, n + 1)
    cs = np.zeros((NF, 256, 8), np.uint8)
    for f in range(NF): cs[f, 1:n + 1] = C[f][idx]
    col = np.zeros(1000, np.uint8); kov = n + 1; allo = van.ravel().copy()
    def uj(b):
        global kov
        cs[:, kov] = b; kov += 1; return kov - 1
    AT = np.array([l.reshape(25, 8, 40, 8).mean((1, 3)) for l in L]).mean(0)
    base = np.array([feny(f, van, AT) for f in range(NF)])
    # torzs
    tb = cellak(torzs)
    for i in np.nonzero(tb.any(1) & ~allo)[0]: scr[i] = uj(tb[i]); col[i] = 9; allo[i] = True
    # ajandekok: ket forma, tobb szinnel
    G1, G2 = doboz(32, 24, 1), doboz(24, 24, 1); g1 = [[uj(c) for c in s] for s in G1]; g2 = [[uj(c) for c in s] for s in G2]
    for g, x, y, sz in ((g2, 12, 22, 10), (g2, 8, 22, 8), (g2, 28, 22, 12), (g1, 31, 21, 8), (g2, 24, 22, 10), (g1, 15, 22, 7)):
        for j, s in enumerate(g):
            for i, c in enumerate(s):
                q = (y + j) * 40 + x + i
                if y + j < 25 and not allo[q]: scr[q] = c; col[q] = sz; allo[q] = True
    # padlo: elhalo fenytocsa
    d = [uj(b) for b in DITH]
    for r in range(21, 25):
        for c in range(40):
            q = r * 40 + c; e = 1.05 - ((c * 8 + 4 - CX) / 150) ** 2 - ((r * 8 + 4 - 188) / 26) ** 2
            if allo[q] or e < .1: continue
            scr[q] = d[min(4, int(e * 5))]; col[q] = 9; allo[q] = True
    ko = [[uj(c) for c in s] for s in korong()]; kl = []
    for x, y in KOROK:
        qs = [((y + j) * 40 + x + i, ko[j][i]) for j in range(3) for i in range(3)]
        if any(allo[q] for q, _ in qs): print('kimarad', x, y); continue
        for q, c in qs: scr[q] = c; allo[q] = True
        kl.append(y * 40 + x)
    print('fa', n, 'cella, ossz karakter', kov); assert kov <= 254
    np.savez('build/rajz.npz', cs=cs, scr=scr, col=col, base=base, van=van, kl=np.array(kl), n=n)
