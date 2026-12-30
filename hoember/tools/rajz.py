#!/usr/bin/env python3
"""A hoember-jelenet rajza: hatter (multicolor bitkep), a test sorkeszlete, gyerekek, sprite-ok. gen.py es a vazlat (proba.py) hasznalja.
mc keppontok: 160x200. A test savja a 15-24. cella: ott 00 = $d021 (fekete), 01/10/11 = szurkek."""
import numpy as np, math
from PIL import Image, ImageDraw
PAL = np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)], np.uint8)
B4 = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
W, H = 160, 200; Y, X = np.mgrid[0:H, 0:W]; D = B4[Y & 3, X & 3]
rng = np.random.default_rng(5)
HOR = 120                                                                  # lathatar (keppontsor)
D2 = B4[Y & 1, X & 3]; TALAJ = .47
def ramp(q, sk, D=D):
    """q: 0..1 fenyero, sk: szinskala"""
    v = np.clip(q, 0, .9999) * (len(sk) - 1); i = np.floor(v + D).astype(int); return np.array(sk)[np.clip(i, 0, len(sk) - 1)]
S = 4
def maszk(f):
    """f(d): rajz PIL-lel, 4x tulmintavetelezve, 0..160 x 0..200 mc keppontban"""
    im = Image.new('L', (W * S, H * S)); f(ImageDraw.Draw(im)); return np.asarray(im.resize((W, H), Image.BOX)) > 127
def pol(*p): return maszk(lambda d: d.polygon([(x * S, y * S) for x, y in p], fill=255))
def ell(cx, cy, rx, ry): return ((X + .5 - cx) / rx) ** 2 + ((Y + .5 - cy) / ry) ** 2 < 1
def zaj(n, lep, a):
    p = rng.uniform(-a, a, n // lep + 3); return np.interp(np.arange(n), np.arange(len(p)) * lep, p)

def hatter():
    P = np.zeros((H, W), int)
    # tavoli falu es dombok a lathataron
    dm = 111 + 5 * np.sin(np.arange(W) / 17 + 1) + zaj(W, 6, 1.5)
    P[(Y > dm[None]) & (Y < HOR + 6)] = 11
    for x in (52, 57, 101): P[114:116, x] = 8
    # ho: a lathatarnal sotetebb, az ablaknal meleg, elol vilagos
    g = .32 + (Y - HOR) / 72 * .62 + zaj(W, 14, .05)[None] + .05 * np.sin(X / 9 + Y / 5)
    t = np.clip((np.abs(X + .5 - 80) - 20) / 14, 0, 1); g = np.where(Y < 160, t * g + (1 - t) * TALAJ, g)
    for kx in (48, 120): t = np.clip(np.hypot((X + .5 - kx) / 13, (Y - 166) / 24) - .6, 0, 1); g = np.minimum(1, t) * g + (1 - np.minimum(1, t)) * .667
    ho = Y >= HOR + np.round(1.5 * np.sin(X / 13 + 2)) * ((X < 50) | (X > 110)); P[ho] = ramp(g, [11, 12, 15, 1], np.where(Y < 160, D2, D))[ho]
    # fenyok jobbra
    def fenyo(cx, al, m, sz, k=5):
        t = (Y - (al - m)) / m; f = (t * k) % 1; e = np.floor(t * k)
        w = sz * (e * .8 + .15 + f * 1.45) / (k * .8 + .8) + ((X * 7 + Y * 3) % 5 - 2) * .3; m1 = (t > 0) & (t < 1) & (np.abs(X + .5 - cx) < w)
        lit = .80 - (X + .5 - cx) / sz * .55 - f * .35; P[m1] = ramp(lit, [0, 11, 5])[m1]
        hm = m1 & (f < .34 + .14 * np.sin(X * 1.3 + cx)); P[hm] = np.where(X + .5 < cx + 1, np.where(lit > .5, 1, 15), 12)[hm]
        P[m1 & (f > .9)] = 0
        P[(np.abs(X + .5 - cx) < 1.6) & (Y >= al) & (Y < al + 4)] = 9
    fenyo(119, 134, 46, 8, 4); fenyo(133, 138, 72, 12); fenyo(150, 143, 104, 17, 6)
    # haz balra
    fal = (X < 45) & (Y > 84) & (Y < 141); tg = (Y % 4 == 3) | ((X + (Y // 4 % 2) * 3) % 6 == 5)
    fe = .75 - np.abs(X - 26) / 60 - np.abs(Y - 112) / 90 + ((X // 6 * 7 + Y // 4 * 5) % 7) * .03
    P[fal] = np.where(tg, 9, ramp(fe, [9, 8, 8]))[fal]
    for x0, x1, y0, y1 in ((0, 45, 84, 88), (42, 45, 84, 141), (0, 45, 113, 115)): P[(X >= x0) & (X < x1) & (Y >= y0) & (Y < y1)] = 0
    # teto, vastag hoval
    te = pol((-30, 86), (4, 46), (30, 46), (52, 86)); P[te] = ramp(.95 - (X - 5) / 90 + zaj(W, 5, .05)[None] - (Y - 46) / 160, [12, 15, 1])[te]
    P[(Y >= 86) & (Y < 88 + np.round(1.6 + 1.6 * np.sin(np.arange(W) * .9))[None]) & (X < 50)] = 15
    P[(Y >= 85) & (Y < 87) & (X < 51)] = 12
    # kemeny
    P[(X >= 8) & (X < 17) & (Y >= 32) & (Y < 52)] = np.where((Y % 4 == 3) | ((X + (Y // 4 % 2) * 2) % 4 == 3), 9, 2)[(X >= 8) & (X < 17) & (Y >= 32) & (Y < 52)]
    P[(X >= 7) & (X < 18) & (Y >= 28) & (Y < 32)] = 1; P[(X >= 7) & (X < 18) & (Y == 32)] = 15
    # ablak: keret, meleg feny, osztolec, parkany hoval
    def ablak(x0, y0, w, h):
        P[(X >= x0 - 1) & (X < x0 + w + 1) & (Y >= y0 - 2) & (Y < y0 + h + 1)] = 0
        i = (X >= x0) & (X < x0 + w) & (Y >= y0) & (Y < y0 + h); P[i] = ramp(1 - np.hypot(X - x0 - w / 2 + .5, (Y - y0 - h * .6) / 2) / w * .9, [8, 7, 7, 7])[i]
        P[i & ((X == x0 + w // 2) | (Y - y0 == h // 2 - 1))] = 9
        P[(X >= x0 - 2) & (X < x0 + w + 2) & (Y >= y0 + h) & (Y < y0 + h + 3)] = 1
    ablak(20, 92, 12, 18)
    ablak(4, 92, 8, 18)
    # ajto
    aj = (X >= 6) & (X < 17) & (Y >= 117) & (Y < 141); P[aj] = np.where((X - 6) % 4 == 3, 9, 2)[aj]; P[(X >= 5) & (X < 18) & (Y >= 116) & (Y < 141) & ~aj] = 0; P[(X == 15) & (Y >= 128) & (Y < 131)] = 7
    ablak(27, 120, 10, 14)
    # meleg fenyfolt a havon
    px = 34 + (Y - 141) * .5; m = (Y >= 141) & (np.abs(X - px) < 13 + (Y - 141) * .30) & (Y < 172); u = 1 - (Y - 141) / 34 - np.abs(X - px) / 60
    P[m & (D < u * .95)] = 7
    hk = (Y >= 139) & (Y < 144) & (X < 26); P[hk] = 15
    # utcai lampa a fenyok elott: oszlop, burak, udvar
    lx, ly = 107, 86
    r = np.hypot((X + .5 - lx) * 2, Y - ly) ; m = (r < 30) & (P == 0) & (X >= 100) ; P[m & (D < (1 - r / 30) * .8)] = 9
    m = (r < 17) & (X >= 100) & ((P == 0) | (P == 9)); P[m & (D < (1 - r / 17) * .9)] = 8
    P[(X >= lx - 1) & (X < lx + 1) & (Y > ly + 6) & (Y < 146)] = 11
    P[(X >= lx - 3) & (X < lx + 3) & (np.abs(Y - ly) < 6)] = 7; P[(X >= lx - 1) & (X < lx + 1) & (np.abs(Y - ly) < 5)] = 1
    P[(X >= lx - 4) & (X < lx + 4) & (Y >= ly - 9) & (Y < ly - 6)] = 1; P[(X >= lx - 3) & (X < lx + 3) & (Y >= ly - 7) & (Y < ly - 5)] = 11
    P[(X >= lx - 4) & (X < lx + 4) & (Y >= ly + 6) & (Y < ly + 8)] = 11
    m = (Y >= 143) & (Y < 150) & (np.hypot(X - lx, (Y - 146) * 2) < 6); P[m] = 1
    return P

# ---------------- a test: harom gomb, soronkent. h: magassag a talptol
GOMB = ((27, 34), (62, 25), (90, 17.2))
FENY = np.array([-.50, .48, .72]); FENY = FENY / np.linalg.norm(FENY)
def fenysor(h, xs):
    """a test egy sora: fenyero 0..1 (nan = ures) az xs helyeken, a legkozelebbi (elulso) gomb szerint"""
    o = np.full(len(xs), np.nan); mz = np.full(len(xs), -1.)
    if h < 0: return o
    for i, (c, r) in enumerate(GOMB):
        z2 = r * r - (h - c) ** 2 - xs ** 2; m = z2 > 0; z = np.sqrt(np.where(m, z2, 0)); k = m & (z > mz)
        q = (xs * FENY[0] + (h - c) * FENY[1] + z * FENY[2]) / r
        if i < 2:                                                          # arnyek a felette ulo gomb alatt
            c2, r2 = GOMB[i + 1]; q = q - .55 * np.clip(1 - (np.hypot(xs * .8 - r2 * .15, (c2 - r2 * .80 - h) * 1.8)) / r2, 0, 1)
        o[k] = np.clip(.10 + q * 1.0, 0.02, 1)[k]; mz[k] = z[k]
    return o
# rugalmas alak: 16 allapot, (nyujtas, emeles): 0 = legjobban osszenyomva, 5 = nyugalom, 15 = ugras teteje
ALAK = [(.86, 0), (.88, 0), (.91, 0), (.94, 0), (.97, 0), (1, 0), (1.03, 0), (1.05, 1), (1.06, 2), (1.06, 3), (1.06, 5), (1.05, 6), (1.04, 8), (1.03, 9), (1.02, 11), (1.0, 12)]
SOR = 120                                                                  # a test savja: 40-159. keppontsor
FELSO = 80                                                                 # ennyi sor 50 kep/mp-cel, 16 eltolassal
ALSOH = HOR - 40                                                           # ettol a sortol a hatter ho

# ---------------- a test soralakzatai. A sor fenyeroi 40 mc keppontra; tipusok: a leggyakoribb/legjobb medoidok
def szint(q): return np.interp(q, [0, .22, .60, 1], [.45, 1, 2, 3.4])
XS = np.arange(-60, 100) * 2 + 1 - 40.                                       # eltolas nelkul, 40-tol a lathato 40
def sorok():
    """L[alak][sor] = fenysor kulcs; vissza: egyedi sorok (hi-res fenyero a -40..40 tartomanyban) es index"""
    u = {}; ix = np.zeros((16, SOR), int); xs = np.arange(-39.5, 40)
    for a, (ny, em) in enumerate(ALAK):
        sz = ny ** -.25                                                    # osszenyomva kicsit szelesebb
        for y in range(SOR):
            h = (SOR - 1 - y + .5 - em) / ny; q = fenysor(h, xs / sz); q = np.where(np.isnan(q), -1, szint(q)); k = tuple(np.round(q, 2)); ix[a, y] = u.setdefault(k, len(u))
    return np.array(list(u)), ix
def tipusok(kulcs, suly, n):
    """k-medoid: n sortipus a sulyozott sorokhoz"""
    A = kulcs; dd = np.abs(A[:, None] - A[None]).clip(0, 2).mean(2); v = [int(np.argmax((A >= 0).sum(1) == 0)) if ((A >= 0).sum(1) == 0).any() else int(np.argmax(suly))]
    fix = v[0]
    while len(v) < n: v.append(int(np.argmin([(np.minimum(dd[v].min(0), dd[j]) * suly).sum() for j in range(len(A))])))
    for _ in range(6):
        cs = np.argmin(dd[v], 0)
        for j in range(n):
            m = np.where(cs == j)[0]
            if len(m) and v[j] != fix: v[j] = int(m[np.argmin((dd[np.ix_(m, m)] * suly[m][None]).sum(1))])
    return v, np.argmin(dd[v], 0), (dd[v].min(0) * suly).sum() / suly.sum()
def test():
    """felso keszlet: 16 tipus x 16 eltolas, also: 32 tipus x 8 eltolas; 2 paritas. Vissza: tab[4][256][10], alap[16][SOR] (tipus a felso bitekben)"""
    K, ix = sorok(); w = np.full(16, 1.); w[5] = 8; tab = np.zeros((4, 256, 10), np.uint8); alap = np.zeros((16, SOR), int); hiba = []
    for z, (s0, s1, nt, ne) in enumerate(((0, FELSO, 16, 16), (FELSO, SOR, 32, 8))):
        be = ix[:, s0:s1]; uq, inv = np.unique(be, return_inverse=True); su = np.zeros(len(uq)); np.add.at(su, inv.ravel(), np.broadcast_to(w[:, None], be.shape).ravel())
        v, cs, h = tipusok(K[uq], su, nt); hiba.append(h); alap[:, s0:s1] = cs[inv].reshape(be.shape) * (ne)
        for t in range(nt):
            q = K[uq[v[t]]]
            for e in range(ne):
                xs = np.arange(40) * 2 + 1 - 40. - (e - ne // 2) * 2; L = np.interp(xs, np.arange(-39.5, 40), q); benn = L > 0; L = np.where(benn, L, 0)
                for p in range(2):
                    d = B4[p, np.arange(40) & 3]; ho = np.floor(TALAJ * 3 + d).astype(int)
                    hat = np.zeros(40, int) if z == 0 else ho; k = np.where(benn, np.clip(np.floor(L + d), 0, 3), hat).astype(int)
                    if z == 1 and t == 0 and (q < 0).all(): k = ho
                    tab[z * 2 + p, t * ne + e] = (k.reshape(10, 4) @ [64, 16, 4, 1])
    # a lathatar es a FELSO hatara nem esik egybe: a HOR feletti also sorok hattere fekete, ezt a program sorfuggoen nem tudja -> FELSO sorai fedjek
    return tab, alap, hiba

# ---------------- gyerekek: 8 mozdulat, 4x5 cella. Szinek cellankent: 10 = 15 (ho), 01 = A, 11 = B, 00 = fekete
#          karok (bal, jobb) szoge fuggolegestol (0 = le, 90 = oldalra, 180 = fel), guggolas, dolas, labterpesz
MOZD = [((25, 25), 0, 0, 2), ((60, 60), 3, 0, 3), ((165, 120), 0, -1, 3), ((120, 165), 0, 1, 3), ((95, 200), 1, -2, 4), ((70, 100), 1, 3, 4), ((20, 10), 8, 3, 3), ((175, 175), -2, 0, 4)]
KSZ = [dict(kabat=6, sapka=2, bor=10, nadr=9), dict(kabat=2, sapka=5, bor=10, nadr=9)]
KH, KSZIN, KBOR, KKAB, KNAD, KFEK = 15, 'sapka', 'bor', 'kabat', 'nadr', 0
def gyerek(i, m):
    """32x40 keppont 4x-es tulmintaval -> 40x16 cimketabla (szinindex)"""
    (kb, kj), gu, do, te = MOZD[m]; c = KSZ[i]; s = 8; im = Image.new('P', (32 * s, 40 * s), 15); d = ImageDraw.Draw(im); tu = i == 1
    v = lambda a, b, w, f: d.line([(a[0] * s, a[1] * s), (b[0] * s, b[1] * s)], fill=f, width=int(w * s))
    o = lambda x, y, r, f, ry=None: d.ellipse([(x - r) * s, (y - (ry or r)) * s, (x + r) * s, (y + (ry or r)) * s], fill=f)
    cs = 27 + gu * .55; ny = 17 + gu; cx = 16; nx = cx + do                # csipo, nyak
    for q in (-1, 1):
        v((cx + q * 2, cs), (cx + q * (te + 1.2), 37), 4.4, c['nadr']); d.rectangle([(cx + q * (te + 1.2) - 2.6 + (q > 0) * .8) * s, 36 * s, (cx + q * (te + 1.2) + 2.2 + (q > 0) * .8) * s, 39.6 * s], fill=0)
    sz = 7.5 if tu else 5.5; d.polygon([(x * s, y * s) for x, y in ((nx - 4.6, ny), (nx + 4.6, ny), (cx + sz, cs + 3), (cx - sz, cs + 3))], fill=c['kabat'])
    for q, a in ((-1, kb), (1, kj)):
        a = math.radians(a); e = (nx + q * (4 + 8 * math.sin(a)), ny + 2.5 + 8.5 * math.cos(a)); v((nx + q * 3.4, ny + 2.6), e, 4.2, c['kabat']); o(e[0], e[1], 2.5, c['sapka'])
    hy = ny - 6; o(nx, hy, 5.6, c['bor']); d.rectangle([(nx - 4.8) * s, (ny - 1.6) * s, (nx + 4.8) * s, (ny + 1.2) * s], fill=c['sapka'])
    d.pieslice([(nx - 6) * s, (hy - 7) * s, (nx + 6) * s, (hy + 5.5) * s], 180, 360, fill=c['sapka']); o(nx, hy - 7, 1.9, c['sapka'])
    lo = 1 if i == 0 else -1; o(nx + lo * 1.2 - 2, hy + 1.2, .95, 0, 1.3); o(nx + lo * 1.2 + 2.2, hy + 1.2, .95, 0, 1.3)
    a = np.asarray(im).reshape(40, s, 16, s * 2); out = np.zeros((40, 16), int)
    for y in range(40):
        for x in range(16): b = np.bincount(a[y, :, x].ravel(), minlength=16).astype(float); b[0] *= 1.3; out[y, x] = b.argmax()
    return out
GYC = ((18, 10), (18, 28))                                                 # sor, oszlop
def gyerekek():
    """vissza: bajt[gyerek][mozdulat][20 cella][8], szin[gyerek][20] = (01, 11)"""
    by, sz = [], []
    for i in range(2):
        A = np.array([gyerek(i, m) for m in range(8)]); bs, ss = [], []
        for r in range(5):
            for c in range(4):
                k = A[:, r * 8:r * 8 + 8, c * 4:c * 4 + 4]; n = np.bincount(k.ravel(), minlength=16); n[[0, 15]] = 0; f = [int(q) for q in np.argsort(-n)[:2]]
                if n[f[1]] == 0: f[1] = f[0]
                f.sort(key=lambda q: -int(PAL[q].sum())); b, a = f; ki = np.zeros_like(k)
                for w in np.unique(k): ki[k == w] = {0: 0, 15: 2, a: 1, b: 3}.get(int(w), min(((1, a), (3, b)), key=lambda t: np.abs(PAL[t[1]].astype(int) - PAL[w]).sum())[0])
                bs.append(ki @ [64, 16, 4, 1]); ss.append((a, b))
        by.append(np.array(bs).transpose(1, 0, 2)); sz.append(ss)
    return np.array(by), sz

# ---------------- sprite-ok. K: nev -> elso kepszam ($4800-tol)
def hires(f, w=24, h=21, s=8, kusz=.5):
    im = Image.new('L', (w * s, h * s)); f(ImageDraw.Draw(im), s); a = np.asarray(im.resize((w, h), Image.BOX)) >= 255 * kusz; return a
def cs_h(a): return np.packbits(a.astype(np.uint8), axis=1).tobytes() + b'\0'
def cs_m(a): return np.packbits(np.stack([a >> 1, a & 1], 2).reshape(21, 24).astype(np.uint8), axis=1).tobytes() + b'\0'
def mc(f, szinek, s=8):
    """f(d, s): rajz 'P' kepre cimkekkel 0-3; 12x21 mc keppont"""
    im = Image.new('P', (24 * s, 21 * s), 0); f(ImageDraw.Draw(im), s); a = np.asarray(im).reshape(21, s, 12, 2 * s); o = np.zeros((21, 12), int)
    for y in range(21):
        for x in range(12): o[y, x] = np.bincount(a[y, :, x].ravel(), minlength=4).argmax()
    return o
FEJR = 17.2
def arcfaz(k, csuk=False):
    """az arc k = -8..8 (11.25 fokonkent) elfordulasnal; a sprite kozepe (12) a test tengelyetol arcx(k)-ra van"""
    a = k * math.pi / 16; o = arcx(k)
    def f(d, s):
        def pont(az, h, rx, ry):
            c = math.cos(a + az)
            if c < .12: return
            x = FEJR * .97 * math.sin(a + az) - o + 12; rx = max(rx * c, .75); d.ellipse([(x - rx) * s, (h - ry) * s, (x + rx) * s, (h + ry) * s], fill=255)
        for q in (-.40, .40):
            pont(q, 3.5 if not csuk else 4.5, 2.6, 3.1 if not csuk else .8)
        for q in range(-3, 4): pont(q * .20, 17 - q * q * .42, 1.35, 1.25)
    m = hires(f)
    if not csuk:
        for q in (-.40, .40):                                              # csillanas a szemben
            x = FEJR * .97 * math.sin(a + q) - o + 12
            if math.cos(a + q) > .5: m[4, int(x + .6)] = False
    return m
def arcx(k): return round(9 * math.sin(k * math.pi / 16))
def orrx(k): return round(17 * math.sin(k * math.pi / 16) + 5 * math.sin(k * math.pi / 16))
def orrfaz(k):
    a = k * math.pi / 16; o = orrx(k); b = 16 * math.sin(a) - o + 12; c = 28 * math.sin(a) - o + 12
    def f(d, s):
        n = 24
        for i in range(n + 1): t = i / n; x = b + (c - b) * t; y = 6 + 1.5 * t; r = 3.1 * (1 - t) + .8 * t; d.ellipse([(x - r) * s, (y - r) * s, (x + r) * s, (y + r) * s], fill=255)
    return hires(f)
def kar(poz, ho):
    """jobb kar: a sprite bal szelen, az aljatol 4 sorral feljebb (17) indul"""
    A = math.radians((8, 38, 66)[poz]); L = (21, 14, 7)[ho]; vz = L * math.cos(A); fg = 21 * math.sin(A) * .78
    def f(d, s):
        v = lambda x0, y0, x1, y1, w: d.line([(x0 * s, y0 * s), (x1 * s, y1 * s)], fill=255, width=int(w * s))
        ex, ey = vz, 17 - fg; v(0, 17, ex, ey, 2.0); mx, my = ex * .68, 17 - fg * .68; sx = max(ho == 0 and 1 or .5, .4)
        v(mx, my, mx + 5 * sx, my - 5, 1.3); v(mx + (ex - mx) * .3, my + (ey - my) * .3, mx + 6 * sx, my + 1.8, 1.2)
    return hires(f, kusz=.42)
def kalap(t):
    """48x21 mc: 1 = barna (d025), 2 = sajat szin (vilagosabb), 3 = szalag (d026); t = dolesszog -1..1"""
    s = 8; im = Image.new('P', (48 * s, 21 * s), 0); d = ImageDraw.Draw(im); a = t * .20; ca, sa = math.cos(a), math.sin(a); P = lambda *p: [((24 + x * ca - (y - 18) * sa) * s, (18 + x * sa + (y - 18) * ca) * s) for x, y in p]
    d.polygon(P((-9.5, 17), (-11.5, 2.5), (-6, 1.2), (0, 2.2), (6, 1.2), (11.5, 2.5), (9.5, 17)), fill=1); d.polygon(P((-8, 16), (-10, 3), (-4, 2.5), (-3.5, 16)), fill=2)
    d.polygon(P((-10, 12.2), (10, 12.2), (9.6, 16.2), (-9.6, 16.2)), fill=3)
    d.polygon(P((-19, 15.6), (-17, 16.5), (17, 16.5), (19, 15.6), (17, 19.4), (8, 20.6), (-8, 20.6), (-17, 19.4)), fill=1); d.polygon(P((-17, 16.6), (4, 16.8), (4, 18), (-16, 18)), fill=2)
    b = np.asarray(im).reshape(21, s, 24, 2 * s); o = np.zeros((21, 24), int)
    for y in range(21):
        for x in range(24): o[y, x] = np.bincount(b[y, :, x].ravel(), minlength=4).argmax()
    return o
def sal(k):
    """k = 0..4: a csomo helye balrol jobbra; 1 = sotet (d025), 2 = sajat (piros), 3 = d026"""
    x = (3.5, 7, 12, 17, 20.5, 0)[k]
    def f(d, s):
        d.polygon([(q[0] * s, q[1] * s) for q in ((0, 1.5), (6, 3), (12, 3.6), (18, 3), (24, 1.5), (24, 6), (18, 8), (12, 8.6), (6, 8), (0, 6))], fill=2)
        d.polygon([(q[0] * s, q[1] * s) for q in ((0, 5), (12, 7.4), (24, 5), (24, 6.2), (18, 8), (12, 8.8), (6, 8), (0, 6.2))], fill=1)
        if k == 5: return
        d.polygon([(q[0] * s, q[1] * s) for q in ((x - 2, 5), (x + 3, 5), (x + 3.5, 14), (x - 1, 14.6))], fill=2); d.rectangle([(x - 3) * s, 3 * s, (x + 3) * s, 8 * s], fill=2)
        for y in (10, 12.6): d.rectangle([(x - 2) * s, y * s, (x + 4.5) * s, (y + 1) * s], fill=1)
    return mc(f, 0)
def golyo(r, f0=0):
    def f(d, s): d.ellipse([(12 - r) * s, (10.5 - r) * s, (12 + r) * s, (10.5 + r) * s], fill=255)
    return hires(f)
def pukk(k):
    r = np.random.default_rng(k + 3); m = np.zeros((21, 24), bool)
    for _ in range(26 - 6 * k): a, q = r.uniform(0, 6.28), r.uniform(.3, 1) * (6 + 3 * k); x, y = int(12 + q * math.cos(a)), int(10 + q * math.sin(a)); m[max(y, 0):y + 2 - k // 2, max(x, 0):x + 2 - k // 2] = True
    return m
def csomo(k):
    r = np.random.default_rng(k + 11); q = 3 + k; ph = r.uniform(0, 6.28)
    def f(d, s):
        for i in range(7): x, y, z = 12 + r.uniform(-6, 6), 9 + r.uniform(-4, 4) + k, r.uniform(2, 3.6); d.ellipse([(x - z) * s, (y - z) * s, (x + z) * s, (y + z * .8) * s], fill=255)
    m = hires(f); b = np.zeros_like(m); b[1:] = m[:-1]; e = m & ~b                # csak az also, arnyekos perem latszik a feheren
    al = m.copy(); al[:-2] &= ~m[2:]; return al | (m & ((np.add.outer(np.arange(21), np.arange(24)) % 4 == 0) & (np.arange(21) > 9)[:, None]))
def spriteok():
    L, K = [], {}
    def be(n, l): K[n] = 0x20 + len(L); L.extend(l)
    e = np.zeros((21, 24), bool); g1, g2 = e.copy(), e.copy(); g1[1:6, 9:14] = True; g1[0, 10:13] = g1[6, 10:13] = True; g1[2, 10] = False
    g2[0:7, 9:14] = True; g2[1:6, 8:15] = True; g2[0, 9] = g2[0, 13] = g2[6, 9] = g2[6, 13] = False
    p1, p2, p3 = e.copy(), e.copy(), e.copy(); p1[0:2, 11:13] = True; p2[0:3, 11:14] = True; p2[0, 11] = p2[2, 13] = False; p3[0, 11:13] = True
    be('URES', [cs_h(e)]); be('EGO', [cs_h(g1), cs_h(g2)]); be('PEHELY', [cs_h(p1), cs_h(p2), cs_h(p3)])
    be('ARC', [cs_h(arcfaz(k)) for k in range(-8, 9)]); be('CSUK', [cs_h(arcfaz(0, True))]); be('ORR', [cs_h(orrfaz(k)) for k in range(-8, 9)])
    j = [kar(p, h) for p in range(3) for h in range(3)]; be('KARJ', [cs_h(a) for a in j]); be('KARB', [cs_h(a[:, ::-1]) for a in j])
    h = [kalap(t) for t in (-1, -.5, 0, .5, 1)]; be('KALAP', [cs_m(a[:, q:q + 12]) for a in h for q in (0, 12)]); be('SAL', [cs_m(sal(k)) for k in range(6)])
    be('GOLYO', [cs_h(golyo(r)) for r in (2.2, 3.2, 4.6, 6.4, 8.4, 10.4)]); be('PUKK', [cs_h(pukk(k)) for k in range(3)]); be('CSOMO', [cs_h(csomo(k)) for k in range(4)])
    return b''.join(L), K
