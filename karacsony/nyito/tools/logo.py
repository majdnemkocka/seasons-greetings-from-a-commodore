#!/usr/bin/env python3
"""3D-s, behavazott Commodore-embléma multicolor karakterkockai.

55 kocka, mind 20x19 karakter: 0-48 korbefordulas -90..90 fok kozott (3,75 fokonkent), 49-54 szembol,
egyre tobb hoval. A kor masik fele tukrozes: M*R(t) = R(180-t). A program a tukrozott keszletet maga gyartja.
"""
import numpy as np, math
from PIL import Image
CW, CH = 20, 19; PW, PH = CW * 4, CH * 8
G = 220; EXT = 1.6                                   # 2D anyagterkep: -EXT..EXT
yy, xx = np.mgrid[0:2 * G, 0:2 * G]; X = (xx - G + .5) / G * EXT; Y = (G - yy - .5) / G * EXT
def poly(pts):
    m = np.zeros(X.shape, bool); j = len(pts) - 1
    for i in range(len(pts)):
        (xi, yi), (xj, yj) = pts[i], pts[j]
        if yi != yj: m ^= ((yi > Y) != (yj > Y)) & (X < (xj - xi) * (Y - yi) / (yj - yi) + xi)
        j = i
    return m
XC = -.22                                            # a forgastengely az embléma kozepen
R = np.hypot(X - XC, Y)
C = (R < 1) & (R > .52) & (X - XC < .30)
top = poly([(XC + .38, .05), (XC + .92, .05), (XC + 1.28, .41), (XC + .38, .41)])
bot = poly([(XC + .38, -.05), (XC + .92, -.05), (XC + 1.28, -.41), (XC + .38, -.41)])
body = C | top | bot
rng = np.random.default_rng(7); n = rng.normal(size=X.shape)
for _ in range(60): n = (n + np.roll(n, 1, 0) + np.roll(n, -1, 0) + np.roll(n, 1, 1) + np.roll(n, -1, 1)) / 5
n /= n.std()
def material(k):
    """k: 0..1 a ho mennyisege."""
    m = np.where(C | bot, 1, 0); m[top] = 2
    h = k * .20; snow = np.zeros_like(body); px = G / EXT
    for d in range(1, int(h * px * 1.3) + 1):
        s = np.roll(body, -d, 0); s[-d:] = False; snow |= s & ~body & (d < (h * px) * (1 + .22 * n))
    m[snow] = 3
    # szel altal az elulso lapra tapasztott ho, foleg alul es a bal oldalon
    stick = body & (n + 1.1 * (-(Y) - .55) + .7 * (-(X - XC) - .3) > 2.0 - 1.6 * k); m[stick & (k > .2)] = 3
    return m
D = .24; EL = math.radians(13); CAM = 5.2; S = 28.0
B4 = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
def render(theta, k, ss=2, kupac=True):
    mat = material(k); H, W = PH * ss, PW * ss
    py, px = np.mgrid[0:H, 0:W]; sx = ((px + .5) / ss - PW / 2) / S; sy = -((py + .5) / ss - PH / 2 + 4) / S / 2 * 1.0
    sy = -(((py + .5) / ss - PH / 2 + 2) / (S * 2)) ; sx = ((px + .5) / ss - PW / 2) / S
    # kamera a +Z iranyban, EL emelkedessel; sugar: o + t*d
    ce, se = math.cos(EL), math.sin(EL); o = np.array([0, CAM * se, CAM * ce])
    dx, dy, dz = sx / CAM, sy / CAM * ce - se, -sy / CAM * se - ce
    col = np.zeros((H, W), int); hit = np.zeros((H, W), bool); shade = np.zeros((H, W)); ct, st = math.cos(theta), math.sin(theta)
    prevz = None
    for t in np.linspace(CAM - 1.75, CAM + 1.75, 300):
        x, y, z = dx * t, o[1] + dy * t, o[2] + dz * t
        lx, lz = x * ct - z * st, x * st + z * ct
        i = np.clip(((lx / EXT) * G + G).astype(int), 0, 2 * G - 1); j = np.clip((G - (y / EXT) * G).astype(int), 0, 2 * G - 1)
        m = mat[j, i]; dep = np.where(m == 3, D * 1.08, D); inside = (np.abs(lz) < dep) & (m > 0)
        r2 = (lx / 1.36) ** 2 + (lz / 1.05) ** 2; mound = (y < -1.22 + .42 * k * np.clip(1 - r2, 0, 1) + .02) & (y > -1.6) & (r2 < 1) & (k > 0) & kupac
        new = (inside | mound) & ~hit
        if new.any():
            front = np.abs(lz) > dep - .035
            c = np.where(mound & ~inside, 3, m); base = np.where(c == 3, .92, np.where(front, .95, .42))
            base = np.where((c == 3) & ~front & (np.roll(mat, 4, 0)[j, i] == 3) & ~mound, .62, base)       # ho oldala arnyekosabb
            base = np.where(mound & ~inside, .95 - .42 * r2 + .06 * n[j, i], base)
            col[new] = np.where(front | (c == 3), c, 4)[new]; shade[new] = base[new]; hit |= new
    # multicolor: 0 fekete, 1 ho ($d022), 2 oldallap ($d023), 3 szinRAM
    out = np.zeros((PH, PW), int); red = np.zeros((PH, PW), bool)
    for y in range(PH):
        for x in range(PW):
            c = col[y * ss:(y + 1) * ss, x * ss:(x + 1) * ss].ravel(); s = shade[y * ss:(y + 1) * ss, x * ss:(x + 1) * ss].ravel()
            if (c > 0).sum() * 2 < len(c): continue
            v = np.bincount(c[c > 0]).argmax(); sh = s[c == v].mean(); b = B4[y & 3, x & 3]
            if v == 3: out[y, x] = 2 if sh > b * .75 + .2 else 1
            elif v == 4: out[y, x] = 1 if sh > b * .55 + .12 else 0
            else: out[y, x] = 3; red[y, x] = v == 2
    return out, red

NTILE = 48; NSET = 4; R0, NR = 5, 6; NC = 255 - NTILE   # hatteret ado karakterek; a piros sorai
split = lambda a: a.reshape(CH, 8, CW, 4).transpose(0, 2, 1, 3).reshape(CH * CW, 32)
def pack(c): b = c.reshape(-1, 8, 4); return (b[..., 0] << 6 | b[..., 1] << 4 | b[..., 2] << 2 | b[..., 3]).astype(np.uint8)
def quant(cells, k, it=12):
    """k darab 4x8-as jel: k-means, a kepponteket tobbsegi szavazas donti el."""
    u, inv, cnt = np.unique(cells, axis=0, return_inverse=True, return_counts=True); inv = inv.ravel()
    if len(u) <= k: return u, inv
    hot = np.eye(4)[u].reshape(len(u), -1); cb = hot[np.argsort(-cnt)[:1]]; d = ((hot - cb[0]) ** 2).sum(1)
    for _ in range(k - 1):
        i = (d * np.sqrt(cnt)).argmax(); cb = np.vstack([cb, hot[i]]); d = np.minimum(d, ((hot - hot[i]) ** 2).sum(1))
    near = lambda: ((hot ** 2).sum(1)[:, None] + (cb ** 2).sum(1) - 2 * hot @ cb.T).argmin(1)
    for _ in range(it):
        a = near()
        for j in range(k):
            m = a == j
            if m.any(): cb[j] = np.eye(4)[(hot[m] * cnt[m][:, None]).sum(0).reshape(32, 4).argmax(1)].ravel()
    return cb.reshape(k, 32, 4).argmax(2), near()[inv]
def tile(row, col):
    from tiles import ROWPAT
    p = ROWPAT[row]; return p * 8 + (col & 7) if p < 3 else 24 + (col & 15) if p == 3 else 40
ROW0, COL0 = 6, 10                                    # az ablak bal felso cellaja a kepernyon
def alap():
    # a hotakaro az ablak kepenek legalso soraiban: a posztamens ebbe all bele
    from tiles import kupac
    a = np.zeros((PH, PW), int); k = kupac(); r = 22 - ROW0
    a[r * 8:r * 8 + 8] = k[:, [(COL0 * 4 + x) % 64 for x in range(PW)]]; a[r * 8 + 8:] = 2
    return a
def ratesz(a):
    # ahol a kep egy cellaja fedi a hotakarot, ott a cella atlatszo pontjaiba is ho kerul
    k = alap(); m = np.cumsum(k == 2, 0)                    # melyseg a hotakaro felszine alatt
    B = np.tile(B4, (PH // 4, PW // 4)); a = np.where((a == 1) & (m > 0) & ((m - 2) / 9 > B), 2, a)      # a posztamens alja beleolvad a kupacba
    H = split(k); c = split(a); t = c.any(1); c[t] = np.where(c[t] == 0, H[t], c[t]); return c
def front(ex):
    """A szembol lathato embléma sajat karakterei: A = tiszta, F = behavazott allapot, es hogy mikor kezd havasodni."""
    K = 25; fr = list(ex.map(render, [0.] * K, [i / (K - 1) for i in range(K)])); A, F, Z = ratesz(fr[0][0]), ratesz(fr[-1][0]), split(render(0., 1., kupac=False)[0]); H = split(alap()); m_ = F.any(1) & ~A.any(1); A[m_] = H[m_]
    seq = np.array([(ratesz(f[0]) == F).sum(1) for f in fr]); need = (seq[0] + 32) / 2          # felig kesz
    birth = np.array([next(k for k in range(K) if seq[k, c] >= need[c]) for c in range(CH * CW)], float)
    birth += rng.random(len(birth)) * 1.2 - np.arange(CH * CW) // CW * .15
    row = np.arange(CH * CW) // CW; birth[row >= 14] += 3.2 * (18 - row[row >= 14]) - 4      # a kupac alulrol no
    cells = [c for c in range(CH * CW) if A[c].any() or F[c].any()]; g = {}
    for c in cells: g.setdefault((A[c].tobytes(), F[c].tobytes(), Z[c].tobytes()), []).append(c)
    g = list(g.values())
    while len(g) < NC:                                  # a maradek karakterekkel a kozos cellakat bontjuk szet
        def span(x): b = [birth[c] for c in x]; return (max(b) - min(b)) * (not (A[x[0]] == F[x[0]]).all())
        x = max(g, key=span)
        if span(x) == 0: break
        g.remove(x); x.sort(key=lambda c: birth[c]); g += [x[:len(x) // 2], x[len(x) // 2:]]
    hav = lambda c: A[c].any() and (A[c] == H[c]).all()     # kezdetben csak a hotakaro latszik benne
    # sorrend: a tiszta embléma, a kezdetben csak hotakarot mutato cellak, a tobbi; a posztamenssel erintettek egymas mellett
    pz = lambda c: (F[c] != Z[c]).any()
    g.sort(key=lambda x: 2 if hav(x[0]) else int(pz(x[0])) if A[x[0]].any() else 4 - pz(x[0])); na = sum(A[x[0]].any() for x in g); n = len(g); hc = [x[0] for x in g if hav(x[0])]; fel = [x[0] for x in g if A[x[0]].any() and pz(x[0]) and not hav(x[0])]
    code = np.full(CH * CW, -1)
    for i, x in enumerate(g): code[x] = NTILE + i
    bt = [np.mean([birth[c] for c in x]) for x in g]
    bury = [i for i in np.argsort(bt) if (A[g[i][0]] != F[g[i][0]]).any()]
    late = sorted((bury.index(i), c) for i, x in enumerate(g) if i >= na for c in x)
    return code, np.array([A[x[0]] for x in g[:na]]), np.array([F[x[0]] for x in g]), [NTILE + i for i in bury], late, fr[-1][1], np.array([Z[x[0]] for x in g]), ([tile(ROW0 + c // CW, COL0 + c % CW) if c // CW + ROW0 >= 22 else 255 for c in fel + hc], len(hc))
if __name__ == '__main__':
    import sys; sys.path.insert(0, 'tools')
    from concurrent.futures import ProcessPoolExecutor
    from tiles import ground
    with ProcessPoolExecutor(4) as ex:
        fr = list(ex.map(render, [math.radians(3.75 * i) for i in range(-24, 25)], [1.] * 49)); fc, A, F, bury, late, fred, Z, (ht, nh) = front(ex)
    N = len(fr); cells = np.array([ratesz(f[0]) for f in fr]); redc = np.array([split(f[1]).any(1) for f in fr] + [split(fred).any(1)]).reshape(N + 1, CH, CW)
    codes = np.zeros((N + 1, CH * CW), int); sets = np.zeros((NSET, 2048), np.uint8); err = 0; codes[N] = fc
    for g in range(NSET):
        idx = [i for i in range(N) if i * 4 // 49 == g]; c = cells[idx].reshape(-1, 32); full = c.any(1)
        cb, a = quant(c[full], NC); code = np.full(len(c), -1); code[full] = a + NTILE; err += (cb[a] != c[full]).sum()
        codes[idx] = code.reshape(len(idx), -1); b = pack(cb).ravel(); sets[g, NTILE * 8:NTILE * 8 + len(b)] = b; sets[g, 320:384] = 0xAA
    for i, q in np.argwhere(codes < 0): codes[i, q] = tile(ROW0 + q // CW, COL0 + q % CW)
    rows = np.where(redc.any((0, 2)))[0]; assert rows.min() >= R0 and rows.max() < R0 + NR
    sp = []
    for i in range(N + 1):
        for r in range(R0, R0 + NR):
            w = np.where(redc[i, r])[0]; sp += [w[0], w[-1] + 1] if len(w) else [0, 0]
    codes[:N].astype(np.uint8).tofile('build/frames.bin'); codes[N].astype(np.uint8).tofile('build/front.bin'); sets.tofile('build/sets.bin'); np.array(sp, np.uint8).tofile('build/red.bin')
    # az atalakulas adatai: a talaj 24 karaktere is az elso resze a listanak
    np.concatenate([ground(0), pack(A[:len(A) - nh]).ravel()]).tofile('build/clean.bin'); pack(F).ravel().tofile('build/snowy.bin')
    L = []
    def tab(n, v): L.append(n); L.extend('        !byte ' + ','.join(str(int(x)) for x in v[i:i + 20]) for i in range(0, len(v), 20))
    open('build/m_bury.bin', 'wb').write(bytes(bury)); tab('l_trig', [t for t, c in late] + [255])
    pos = [ROW0 * 40 + COL0 + c // CW * 40 + c % CW for t, c in late]; tab('l_lo', [x & 255 for x in pos]); tab('l_hi', [x >> 8 for x in pos])
    dz = np.where((F != Z).any(1))[0]; z0, z1 = dz.min(), dz.max() + 1; pack(Z[z0:z1]).ravel().tofile('build/veg.bin')   # a posztamens nelkuli kep: csak ezek a karakterek masok
    print('hotakaros', nh, 'posztamens', z0, z1, 'valodi', len(dz))
    open('build/havt.bin', 'wb').write(bytes(ht)); assert z0 + len(ht) == len(A), (z0, len(ht), len(A)); L += [f'NHAV = {len(ht)}', f'HAV0 = {NTILE + z0}', f'VEG0 = {NTILE + z0}', f'NVEG = {z1 - z0}']
    L += [f'NAPP = {24 + len(A) - nh}', f'NALL = {24 + len(F)}', f'NBURY = {len(bury)}', f'LATE = {NTILE + len(A)}']
    open('build/morph.asm', 'w').write('\n'.join(L) + '\n'); print('jelek', len(A), len(F), 'behavazodik', len(bury), 'kesoi cella', len(late), 'elteres %.2f%%' % (100 * err / (cells > 0).sum()))
