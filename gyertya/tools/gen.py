#!/usr/bin/env python3
"""Minden kesz adat: fenymezok, anyagok, keszletek, sprite-ok, langtablak. Kimenet: build/*.bin es build/gen.inc"""
import sys, math; sys.path.insert(0, 'tools')
from ter import *
w = lambda f, b: open('build/' + f, 'wb').write(b.astype(np.uint8).tobytes() if isinstance(b, np.ndarray) else bytes(b))
inc = []
# --- fenymezok: 3 magassag x 5 oldalhelyzet; a mezok egymashoz kepesti kulonbsege tomorodik jol
M = np.array([[np.clip(np.round(mezo(d, h)) + NUL, 0, 110) for d in HELYZET] for h in MAGAS]).astype(int)
def gyertya(r, c, h): return GY_BAL <= c < GY_BAL + GY_OSZ and 11 + h <= r < GY_ALJ
for h in range(3):
    for v, d in enumerate(HELYZET):
        t = np.clip(np.round(test(MAGAS[h], d)) + NUL, 0, 71)
        for r in range(11 + h, GY_ALJ): M[h, v, r, GY_BAL:GY_BAL + 3] = t[r, GY_BAL:GY_BAL + 3]
# --- anyagok: 0 kihagyva, 1-4 tapeta/asztal mintai, 5 gyertya, 6.. fenyoag (6 + karakter)
AN = np.zeros((25, 40), int)
for r in range(25):
    for c in range(40):
        AN[r, c] = 1 + (mintaz(r, c) if r < 18 else 1 if r >= HOR else 0)
        if gyertya(r, c, 0): AN[r, c] = 5
        if (M[:, :, r, c] - NUL).max() < 1: AN[r, c] = 0
        for g in (G1, G2):                               # a gomb mogott nem kell szamolni
            q = [math.hypot(x - g[0], y - g[1]) for x in (c * 8, c * 8 + 7) for y in (r * 8, r * 8 + 7)]
            if max(q) < g[2] - 1: AN[r, c] = 0
KOZEL = (M[:, :, :, :] - NUL).max((0, 1)) > 26              # ezek minden 2., a tobbi minden 4. kockaban frissul
w('anyag.bin', (AN + 128 * (KOZEL & (AN > 0))).ravel())
out = []
for h in range(3):
    out.append((M[h, 2] - (M[h - 1, 2] if h else 0)) & 255)
for h in range(3):
    for v, e in ((1, 2), (0, 1), (3, 2), (4, 3)): out.append((M[h, v] - M[h, e]) & 255)
w('mezo.bin', np.array(out).ravel())
n = int((AN > 0).sum()); nk = int(((AN > 0) & KOZEL).sum()); print('kozel', nk, 'kod', n * 13 + 6, 'tabla', n * 15); inc += [f'NCELLA = {n}', f'NUL = {NUL}']
# --- keszletek
T = tablak(); kar = lambda t: b''.join(np.packbits(minta(t, d), axis=1)[:, 0].tobytes() for d in range(16))
w('cs1.bin', b''.join(kar(t) for t in T[:4])); w('cs2.bin', (kar(T[0]) + kar(T[4])).ljust(512, b'\0'))
# --- sprite-ok
def hires(a): return np.packbits(a.astype(np.uint8), axis=1).tobytes() + b'\0'
def mc(a):                                               # 12 x 21, ertekek 0-3
    b = np.zeros((21, 24), int); b[:, ::2] = a >> 1; b[:, 1::2] = a & 1; return hires(b)
B4 = np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]) / 16 + 1 / 32
def gomb(g, fx, fy, akaszto):                            # 48 x 42, 4 mc sprite: 0 atlatszo, 1 fekete ($d025), 2 sajat, 3 vilagos ($d026)
    x0, y0 = g[0] - 24, g[1] - 23; yy, xx = np.mgrid[0:42, 0:24]; px = xx * 2 + 1 + x0; py = yy + y0 + .5; r = g[2]
    nx, ny = (px - g[0]) / r, (py - g[1]) / r; q = nx ** 2 + ny ** 2; nz = np.sqrt(np.clip(1 - q, 0, 1))
    l = np.array([fx - g[0], fy - g[1], 46.]); l /= np.linalg.norm(l); s = np.clip(nx * l[0] + ny * l[1] + nz * l[2], 0, 1)
    R = 2 * s * np.stack([nx, ny, nz], -1)[..., 2] - l[2]; v = .16 + 1.55 * s ** 1.5 + .8 * np.clip(R, 0, 1) ** 6
    v += .5 * np.clip(q - .72, 0, 1) * (ny > .2) * 2     # peremfeny az asztalrol / falrol
    if akaszto == 2: v += .55 * np.exp(-((ny - .72) / .1) ** 2) * (np.abs(nx) < .55)
    v = .30 + v * .92 + .55 * np.clip((q - .80) / .2, 0, 1) * (ny > -.1); i = (np.floor(np.clip(v, 0, 2.2) + np.where((xx + yy) % 2, .29, .71))).astype(int).clip(0, 2) + 1
    a = np.where(q < 1, i, 0)
    k = (np.abs(px - g[0]) < 5) & (py < g[1] - r + 1.5) & (py > g[1] - r - 3.5); a = np.where(k, np.where(px < g[0] - 1, 2, 3) if g[0] > KX else np.where(px > g[0], 3, 2), a)
    return a
sp = []
def tesz(b): sp.append(b); return len(sp) - 1
def negy(a): return [tesz(mc(a[y:y+21, x:x+12])) for y in (0, 21) for x in (0, 12)]
g1 = negy(gomb(G1, KX, 62, 1)); g2 = negy(gomb(G2, KX, 62, 2))
yy, xx = np.mgrid[0:21, 0:24]
FONAL = tesz(hires(xx == 23)); PONT = tesz(hires((np.hypot(xx - 11, yy - 9.5 + .5) < 3.7)))
CSILL = [tesz(hires(((np.abs(xx - 11.5 - .10 * (yy - 10)) / (2.2 + k * .4)) ** 2 + (np.abs(yy - 10) / (4.5 + k)) ** 2 < 1))) for k in range(2)]
# a gyertya teteje: 24 keppont szeles viaszperem, megfolyt cseppek; 4 sorral a perem folott kezdodik a kanoc
t = np.zeros((21, 12), int)
perem = [2, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 2]; csepp = [9, 14, 19, 13, 9, 8, 9, 15, 11, 8, 13, 10]
for x in range(12):
    for y in range(21):
        yo = y - 4 - perem[x]
        if yo >= 0 and y - 4 < csepp[x]:
            vil = 1.0 + .95 * math.exp(-yo / 5.) + (.5 if (yo > 2 and y - 4 > csepp[x] - 4 and csepp[x] > 10) else 0) - .25 * abs(x - 5.5) / 5.5
            t[y, x] = 1 + int(np.clip(vil + B4[y % 4, x % 4], 1, 2.99))
t[0:5, 6] = 1; t[1:3, 5] = 1                              # kanoc
TETO = tesz(mc(t))
t2 = np.zeros((21, 24), int); t2[5, 5:19] = 1; t2[4, 7:17] = 1; t2[6, 3:9] = 1; t2[6, 15:21] = 1; t2[7, 10:14] = 1
TETO2 = tesz(hires(t2))
def ag(s, mag):                                          # fenyoag ket sprite-ban (48 x 21); s: melyik oldal
    a = np.zeros((21, 48), int); rng = np.random.default_rng(3 + mag)
    def put(x, y):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < 48 and 0 <= y < 21: a[y, x] = 1
    for (x0, y0, x1, y1, l) in ((0, 15, 43, 9, 7.5), (0, 17, 31, 18, 5.5), (0, 12, 20, 3, 6)):
        n = 46
        for i in range(n + 1):
            u = i / n; x = x0 + (x1 - x0) * u; y = y0 + (y1 - y0) * u + 2.5 * math.sin(u * 3.1); put(x, y)
            if i % 3 == 0:
                for q in (-1, 1):
                    L = l * (1 - .6 * u ** 2) * rng.uniform(.8, 1.1); b = math.atan2(y1 - y0, x1 - x0) + q * rng.uniform(.65, .9)
                    for w_ in range(int(L * 1.5)): put(x + w_ / 1.5 * math.cos(b), y + w_ / 1.5 * math.sin(b))
    return a if s > 0 else a[:, ::-1]
AGB = ag(-1, 0); AGJ = ag(1, 2); AG = [tesz(hires(q[:, i:i + 24])) for q in (AGB, AGJ) for i in (0, 24)]
t = np.zeros((21, 12), int)                              # bogyok a gyertya tovenel
for bx, by, br in ((1.6, 11, 3.6), (9.6, 12.5, 3.8), (5.4, 15.5, 4.2)):
    for y in range(21):
        for x in range(12):
            d = math.hypot((x - bx) * 2, y - by)
            if d < br: t[y, x] = 3 if math.hypot((x - bx) * 2 + 1, y - by + 1.6) < 1.5 else 2
            elif d < br + 1.1 and t[y, x] == 0: t[y, x] = 1
BOGYO = tesz(mc(t))
TUK = [tesz(hires((np.abs(xx - 11.5 - 1.6 * np.sin(yy * .9 + k * 1.57)) < 5.5 - np.abs(yy - 7) * .33) & (yy % 2 == 0))) for k in range(4)]
SPAR = tesz(hires((xx >= 11) & (xx <= 12) & (yy >= 10) & (yy <= 11)))
w('sprite.bin', b''.join(sp)); inc += [f'AT{i} = {2 * mintaz(11 + i // 3, GY_BAL + i % 3)}' for i in range(6)]
inc += [f'NSPR = {len(sp)}'] + [f'S_{k} = {v}' for k, v in dict(G1=g1[0], G2=g2[0], FONAL=FONAL, PONT=PONT, CSILL=CSILL[0], TETO=TETO, TETO2=TETO2, AG=AG[0], BOGYO=BOGYO, TUK=TUK[0], SPAR=SPAR).items()]
# --- lang: 16 magassag; reteg = kulso, kozep, mag. Szelesseg soronkent (alulrol), soronkent egymas utan a 16 magassag
SOROK = [42, 36, 28]
TT = [0, 3, 6, 10, 15, 20, 25, 29, 31, 33, 35, 37, 38, 39, 40, 41]
def prof(u): return 0 if u <= 0 or u >= 1 else (math.sin(math.pi * u ** .58)) ** .85 * (1 - .15 * u)
sz = []
for (mag, W, tol), S in zip(((1, 13.6, 0), (.80, 9.6, 1), (.56, 5.6, 3)), SOROK):
    for i in range(S):
        for q in TT:
            m = q * mag; ww = W * min(1, .42 + .58 * q / 34); v = prof((i + .5 - tol) / m) * ww if m > 0 else 0; sz.append(int(np.clip(round(v), 0, 15)))
w('szel.bin', sz); inc += [f'SOR{k} = {s}' for k, s in enumerate(SOROK)]
# hullam: 64 lepes, 10 kilenges, fel mérettel ismetelve; 4.4 fixpont
hu = []
for k in range(10):
    amp = (k / 9.) ** 1.5 * 2.3
    hu += [int(round(16 * amp * (math.sin(2 * math.pi * p / 64) + .35 * math.sin(2 * math.pi * p * 2 / 64 + 1)))) & 255 for p in range(128)]
w('hullam.bin', hu)
osz = [min(9, int((i / 42) * 10)) for i in range(42)]
w('sor_hul.bin', osz); w('sor_dol.bin', [int(round(4.9 * 16 * (i / 41) ** 1.6)) for i in range(42)])
rng = np.random.default_rng(5)                           # lobogas: lagy, nem ismetlodonek hato zaj
def zaj(per, a):
    p = np.arange(256) * 2 * math.pi / 256; return sum(ai * np.sin(p * k + rng.uniform(0, 7)) for k, ai in zip(per, a))
f1 = zaj((3, 7, 11, 19), (1, .8, .6, .4)); f2 = zaj((2, 5, 9, 17), (1, .9, .5, .3))
w('lob.bin', [int(round(x * 22)) & 255 for x in f1] + [int(round(x * 22)) & 255 for x in f2])
open('build/gen.inc', 'w').write('\n'.join(inc) + '\n')
print('cella', n, 'sprite', len(sp), 'mezo delta max', max(abs(((x + 128) & 255) - 128).max() for x in out[3:]))
if __name__ == '__main__' and len(sys.argv) > 1:
    from PIL import Image
    im = np.zeros((90, 300), int); 
    def rk(b, x, y, c):
        b = np.unpackbits(np.frombuffer(b[:63], np.uint8)).reshape(21, 24)
        if len(c) == 1: im[y:y+21, x:x+24][b > 0] = c[0]
        else: v = b[:, ::2] * 2 + b[:, 1::2]; v = np.repeat(v, 2, 1); im[y:y+21, x:x+24] = np.where(v, np.array([0] + c)[v], im[y:y+21, x:x+24])
    im[:] = 9
    for j, i in enumerate(g1): rk(sp[i], 4 + j % 2 * 24, 2 + j // 2 * 21, [0, 2, 10])
    for j, i in enumerate(g2): rk(sp[i], 60 + j % 2 * 24, 2 + j // 2 * 21, [0, 8, 10])
    rk(sp[TETO], 120, 5, [0, 2, 10]); rk(sp[TETO2], 120, 5, [7])
    for j, i in enumerate(CSILL + TUK): rk(sp[i], 150 + j * 25, 2, [7])
    [rk(sp[AG[j]], 120 + 24 * j + 24 * (j > 1), 50, [5]) for j in range(4)]; rk(sp[BOGYO], 168, 50, [0, 2, 10])
    for j, qi in enumerate((3, 6, 9, 12, 15)):
        for l, (S, c) in enumerate(zip(SOROK, (8, 7, 1))):
            o = sum(SOROK[:l])
            for i in range(S):
                ww = sz[(o + i) * 16 + qi]; x = 10 + 20 * j - ww // 2; im[88 - i, x:x + ww] = c
    Image.fromarray(PAL[im]).resize((1200, 360), 0).save('build/sp.png')
