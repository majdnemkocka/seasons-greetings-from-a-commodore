#!/usr/bin/env python3
"""A kirakat rajza (320x200, hires: cellankent ket szin). Kimenet: build/kep.bin (bitkep), build/szin.bin (cellaszinek), build/kep.png, konstansok a cellalistakhoz.
Kepernyo a monitoron: 7..32. oszlop, 3..16. sor. A fenygyuru (a kave belso pereme) es a tukrozodesek eloter-szinet a program allitja."""
import numpy as np, random
from PIL import Image
P = np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)], float)
W, H = 320, 200
B4 = np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]); BAY = (B4 + .5) / 16
yy, xx = np.mgrid[0:H, 0:W]; TH = np.tile(BAY, (50, 80)); rnd = random.Random(64)
c = np.zeros((H, W), np.uint8)
def ramp(v, r, m=None, dst=None):
    """v: 0..len(r)-1 kozti arnyalat, pontmintaval"""
    v = np.clip(v, 0, len(r) - 1.001); i = v.astype(int); q = np.array(list(r) + [r[-1]])[i + (v - i > TH)]
    d = c if dst is None else dst; m = np.ones((H, W), bool) if m is None else m; d[m] = q[m]
def box(x0, y0, x1, y1): return (xx >= x0) & (xx < x1) & (yy >= y0) & (yy < y1)
def poly(pts):
    m = np.zeros((H, W), bool); n = len(pts); x, y = xx + .5, yy + .5
    for i in range(n):
        (x0, y0), (x1, y1) = pts[i], pts[(i + 1) % n]
        if y0 != y1: m ^= ((y0 <= y) & (y < y1) | (y1 <= y) & (y < y0)) & (x < (x1 - x0) * (y - y0) / (y1 - y0) + x0)
    return m
def ell(x, y, a, b=None): b = b or a; return ((xx + .5 - x) / a) ** 2 + ((yy + .5 - y) / b) ** 2 <= 1
# --- hatso fal: sotet lambéria, ket oldalt meleg lampafeny
LL, LR = (20, 26), (299, 26)
feny = sum(1.0 / (1 + (((xx - x) / 34.) ** 2 + ((yy - y) / 46.) ** 2)) for x, y in (LL, LR))
desz = (xx // 8 * 7 % 5) * .06
v = feny * 2.55 - .15 + desz - .55 * (xx % 8 == 7)
ramp(v, [0, 9, 8], box(0, 8, W, 184))
# --- polc
ramp(1.75 - abs(xx - 160) / 190. - (yy - 176) / 22., [0, 9, 8], box(0, 160, W, 192))
c[box(0, 160, W, 161)] = 0
# --- targyak kulon retegen: a mogottuk levo fal cellankent egyszinu, igy marad hely a targy szinenek
fal = c.copy(); T0 = 255
def targy(hatter=None):
    """a fal cellai a targy alatt egyszinuek lesznek, majd raker a targy"""
    global c, o_, fal
    for r in range(25):
        for k in range(40):
            q = o_[r * 8:r * 8 + 8, k * 8:k * 8 + 8]
            if (q != T0).any():
                g = fal[r * 8:r * 8 + 8, k * 8:k * 8 + 8]; u, n = np.unique(g, return_counts=True); g[:] = u[n.argmax()] if hatter is None else hatter
    c = np.where(o_ != T0, o_, fal); fal = c.copy(); o_ = np.full((H, W), T0, np.uint8)
o_ = np.full((H, W), T0, np.uint8)
def szel(m): return m & ~(np.roll(m, 1, 0) & np.roll(m, -1, 0) & np.roll(m, 1, 1) & np.roll(m, -1, 1))
# lampak
for x, y in ((20, 24), (300, 24)):
    o_[box(x - 1, 8, x + 1, y - 8)] = 0
    m = poly([(x - 3, y - 8), (x + 3, y - 8), (x + 11, y), (x - 11, y)]); o_[m] = 2; o_[m & (xx < x - 1 - (yy - y + 8) * .5)] = 10
    o_[ell(x, y, 7, 5) & (yy >= y)] = 7; o_[ell(x, y, 4, 3) & (yy >= y)] = 1
targy()
# fenyo cserepben, sotet beugroban
def fenyo(cx, top, bot, w):
    for k in range(5):
        t = top + k * (bot - top) / 6.2; b = t + (bot - top) / 3.1; hw = w * (k + 1.8) / 5.8
        rel = (yy - t) / (b - t); hwx = np.maximum(0, rel) * hw * 1.1; cs = np.abs(((xx + k * 3) % 8) - 4) * .9
        m = (yy >= t) & (yy < b - cs) & (abs(xx + .5 - cx) < hwx)
        ramp(1.95 - np.maximum(0, rel - .25) * 1.7 - (xx - cx) / (w * 2.2), [0, 5, 13], m, o_)
o_[box(16, 144, 24, 152)] = 9
fenyo(20, 60, 146, 20)
for x, y, k in ((12, 84, 7), (28, 92, 10), (20, 100, 7), (12, 108, 10), (28, 116, 7), (4, 124, 7), (20, 124, 10), (36, 132, 10), (12, 132, 7), (28, 136, 7)):
    o_[ell(x, y, 3)] = k
o_[poly([(20 + r * np.sin(a), 59 - r * np.cos(a)) for i in range(10) for a, r in [(i * np.pi / 5, 7.5 if i % 2 == 0 else 3.2)]])] = 7
targy(9)
m = poly([(8, 152), (32, 152), (29, 171), (11, 171)]); ramp(1.7 - (xx - 10) / 14., [9, 2, 10], m, o_); o_[box(8, 152, 32, 155)] = 10
targy()
# diotoro: a szinhatarok cellahataron (36-37. oszlop a torzs, 35. es 38. a karok)
X = 304
o_[box(288, 56, 304, 72)] = 11; o_[box(288, 56, 290, 72)] = 12; o_[box(286, 70, 306, 72)] = 0; o_[box(294, 60, 298, 66)] = 12
o_[box(288, 72, 304, 88)] = 10; o_[box(291, 75, 294, 78)] = 0; o_[box(298, 75, 301, 78)] = 0
o_[box(289, 81, 303, 83)] = 0; o_[box(292, 84, 300, 87)] = 1; o_[box(294, 84, 295, 87)] = 0; o_[box(297, 84, 298, 87)] = 0
o_[box(288, 88, 304, 112)] = 2
for y in (90, 95, 100, 105): o_[box(291, y, 301, y + 2)] = 7
o_[box(288, 109, 304, 112)] = 7
for a in (281, 305): o_[box(a, 89, a + 7, 108)] = 2; o_[box(a, 89, a + 7, 92)] = 7; o_[box(a, 108, a + 7, 112)] = 10
o_[box(288, 112, 304, 136)] = 6; o_[box(288, 112, 291, 128)] = 14; o_[box(297, 112, 300, 128)] = 14; o_[box(295, 112, 297, 136)] = 0
o_[box(286, 128, 295, 136)] = 0; o_[box(297, 128, 306, 136)] = 0; o_[box(288, 129, 291, 131)] = 12; o_[box(299, 129, 302, 131)] = 12
targy()
def doboz(x0, y0, x1, y1, r, sz, fx):
    ramp(1.9 - (xx - x0) / (x1 - x0) * 1.3, r, box(x0, y0, x1, y1), o_)
    o_[box(fx, y0, fx + 8, y1)] = r[1]; o_[box(fx + 2, y0, fx + 6, y1)] = sz; o_[box(x0, y0, x1, y0 + 1)] = 0
    for q in (-1, 1): e = ell(fx + 4 + q * 4, y0 - 3, 4.5, 3.4); o_[e] = sz; o_[ell(fx + 4 + q * 4.5, y0 - 3, 2, 1.3)] = 0
doboz(280, 144, 304, 172, [9, 8, 10], 7, 288); targy()
doboz(304, 152, 320, 174, [6, 14, 14], 1, 304); targy()
# --- monitor: haz, sotet kava; ket szin cellankent
hz = box(40, 9, 280, 152) & ~(box(40, 9, 42, 11) | box(278, 9, 280, 11) | box(40, 9, 43, 10) | box(277, 9, 280, 10))
o_[hz] = 15; o_[hz & (xx >= 272)] = 12
ramp(1.8 - abs(xx - 140) / 130., [11, 12, 15], hz & (yy >= 144), o_); o_[box(46, 14, 274, 144)] = 0
o_[box(44, 151, 276, 152)] = 11
for x in (64, 72, 80): o_[box(x + 1, 146, x + 6, 149)] = 11
o_[box(248, 146, 256, 150)] = 0; o_[box(250, 147, 254, 149)] = 10
targy()
ramp(1.0 - (yy - 152) / 8., [0, 11], box(64, 152, 256, 157), o_); targy(0)
# --- a gep
body = poly([(58, 154), (262, 154), (276, 180), (44, 180)]); ramp(1.95 - (yy - 156) / 13. - abs(xx - 150) / 260., [9, 12, 15], body, o_); o_[body & (yy >= 160) & (yy < 176)] = 12
o_[poly([(44, 180), (276, 180), (274, 185), (46, 185)])] = 9; o_[box(46, 184, 274, 185)] = 0
targy()
o_[box(72, 160, 232, 176)] = 0
for r, (y, n) in enumerate(((160, 16), (164, 16), (168, 16), (172, 16))):
    for i in range(n):
        x = 72 + i * 10 + (0, 3, 5, 1)[r]; o_[box(x, y, min(x + 9, 232), y + 3)] = 9
    if r: o_[box(72, y, 72 + (0, 2, 4, 0)[r], y + 3)] = 9
o_[box(240, 160, 256, 176)] = 0
for y in (160, 164, 168, 172): o_[box(241, y, 255, y + 3)] = 8
o_[box(104, 176, 200, 180)] = 9; o_[box(104, 179, 200, 180)] = 0
for i, k in enumerate((2, 8, 7, 5, 6)): o_[box(72 + i * 8, 156, 80 + i * 8, 158)] = k
o_[box(248, 156, 252, 158)] = 2
targy()
c = fal
# --- polc eleje: piros terito csipkevel
ramp(1.7 - abs(xx - 160) / 150. - .5 * (np.sin(xx / 6.) > .55), [9, 2, 10], box(0, 187, W, 200)); c[box(0, 186, W, 187)] = 0
c[box(0, 187, W, 189)] = 15
# --- felso gerenda, fuzerrel
c[box(0, 0, W, 8)] = 9; c[box(0, 6, W, 8)] = 0
EGO = [3 * i + 2 for i in range(13)]
for i in range(W): c[int(2.4 + 2.2 * abs(np.sin((i - 20) * np.pi / 24))), i] = 0
for i, k in enumerate(EGO): c[box(k * 8, 0, k * 8 + 8, 8) & (c == 0) & (yy < 6)] = 9; c[ell(k * 8 + 4, 3.5, 3, 3.4)] = (7, 10, 13)[i % 3]
# --- ho a kirakat ablakaban
def sima(k, a, n=9):
    r = np.random.default_rng(k).uniform(-1, 1, 64); return np.interp(np.arange(W), np.linspace(0, W, n), r[:n]) * a
x = np.arange(W); d = abs(x - 159.5) / 159.5
hoh = 4 + 30 * np.clip((d - .60) / .4, 0, 1) ** 2.2 + sima(5, 1.6, 26) + sima(8, 1.5, 9)
hoh = np.clip(hoh, 2, 40); top = (200 - hoh).round().astype(int)
for i in range(W):
    dy = np.arange(top[i], 200); l = 2.6 - (dy - top[i]) / 7. + .4 * np.sin(i / 9.) 
    for y in dy: q = np.clip(l[y - top[i]], 0, 1.99); c[y, i] = [15, 1, 1][int(q) + (q - int(q) > TH[y, i])]
    c[top[i], i] = 1
# --- jeg/ho a felso sarkokban
m = (xx + yy * 1.2 < 26 + 4 * np.sin(yy / 2.)) | ((W - 1 - xx) + yy * 1.2 < 26 + 4 * np.sin(yy / 2. + 1)); ramp(1.0 - 0 * xx + (20 - (np.minimum(xx, W - 1 - xx) + yy)) / 24., [15, 1], m & (np.minimum(xx, W - 1 - xx) + yy < 22))
# --- cellara kerekites
bm = np.zeros((25, 40, 8), np.uint8); sz = np.zeros((25, 40), np.uint8); ki = np.zeros_like(c); hiba = 0
D = ((P[:, None] - P[None]) ** 2 * [.3, .59, .11]).sum(2)
for r in range(25):
    for o in range(40):
        q = c[r * 8:r * 8 + 8, o * 8:o * 8 + 8]; u, n = np.unique(q, return_counts=True); best = None
        for i, a in enumerate(u):
            for b in u[i:]:
                e = (np.minimum(D[u, a], D[u, b]) * n).sum()
                if best is None or e < best[0]: best = (e, a, b)
        e, a, b = best; hiba += e; f, g = (a, b) if P[a].sum() > P[b].sum() else (b, a)       # f: vilagosabb = 1-es bit
        s = D[q, f] < D[q, g] if f != g else np.zeros((8, 8), bool); bm[r, o] = np.packbits(s, axis=1)[:, 0]; sz[r, o] = f << 4 | g
        ki[r * 8:r * 8 + 8, o * 8:o * 8 + 8] = np.where(s, f, g)
# --- fenygyuru: a kava pereme a kepernyo korul, kifele ritkulo pontminta; eloterszinet a program allitja
FENY = []
def gyuru(r, o, tav):
    s = tav.reshape(8, 8); bm[r, o] = np.packbits(s > np.tile(BAY, (2, 2)), axis=1)[:, 0]; sz[r, o] = 0x00; FENY.append(r * 40 + o)
Yq, Xq = np.mgrid[0:8, 0:8] + .5
for o in range(6, 34):
    for r in (2, 17):
        dy = Yq if r == 17 else 8 - Yq; dx = 8 - Xq if o == 6 else Xq if o == 33 else 0 * Xq
        t = .62 * (1 - np.hypot(dx, dy) / 7.4); t[dy > 7] = 0; gyuru(r, o, np.clip(t, 0, 1))
for r in range(3, 17):
    for o in (6, 33): t = .62 * (1 - (8 - Xq if o == 6 else Xq) / 7.4); gyuru(r, o, np.clip(t, 0, 1))
sz[3:17, 7:33] = 0xe6; bm[3:17, 7:33] = 0
# a haz kerete a gyurucellak kulso szelen elveszne: a 40..46 es 274..280 sav a szomszed cellakban van
if __name__ == '__main__':
    import oldal; oldal.ment(bm, sz)
    bm.tofile('build/kep.bin'); sz.tofile('build/szin.bin')
    T = [int(top[o * 8:o * 8 + 8].min()) for o in range(40)]
    with open('build/kep2.inc', 'w') as f:
        by = lambda n, a: f.write(n + '\n' + ''.join('        !byte ' + ','.join(map(str, a[i:i + 20])) + '\n' for i in range(0, len(a), 20)))
        by('nyug', T)
    sz2 = sz.copy(); sz2.reshape(-1)[FENY] = 0xe0
    b = np.unpackbits(bm, axis=2).reshape(25, 40, 8, 8).transpose(0, 2, 1, 3).reshape(200, 320)
    q = np.where(b, sz2.repeat(8, 0).repeat(8, 1) >> 4, sz2.repeat(8, 0).repeat(8, 1) & 15)
    Image.fromarray(P[q].astype(np.uint8)).resize((1280, 800), 0).save('build/kep.png'); print('hiba', int(hiba / 64000))
