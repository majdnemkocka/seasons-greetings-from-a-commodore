#!/usr/bin/env python3
"""A varos hazai: nemet kisvarosi haztetok hoval. 15 karaktersor magas sablonok, cellankent egy szin (hires).
Terkepbajt: felso 4 bit = anyag (a fenyszamitashoz), also 4 bit = alapszin. A felso 7 sor es az also 8 sor kulon karakterkeszlet."""
import numpy as np
SOR, FELSO = 15, 7
# anyagok: 1 ho (holdfenyben), 2 ho (arnyekban), 3 vakolat, 4 tegla, 5 ko, 6 sotet ablak, 7 vilagito ablak, 8 vilagos vakolat (ablak mellett), 9 fenyo, 10 lampa
SZIN = {0: 0, 1: 15, 2: 12, 3: 9, 4: 2, 5: 11, 6: 11, 7: 7, 8: 8, 9: 11, 10: 7, 11: 9}
P = np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)], np.uint8)
class Haz:
    def __init__(s, w): s.w = w; s.b = np.zeros((SOR * 8, w * 8), np.uint8); s.m = np.zeros((SOR, w), np.uint8)
    def cella(s, r, c, m, p):
        if 0 <= r < SOR and 0 <= c < s.w: s.b[r * 8:r * 8 + 8, c * 8:c * 8 + 8] = p; s.m[r, c] = m
def K(t): return np.array([[x != '.' for x in l] for l in t.split()], np.uint8)
TELE = np.ones((8, 8), np.uint8)
# --- ho
HO_TETO = [K('........ ........ ..###... ######## ######## ######## ######## ########'), K('........ ........ ........ ..#####. ######## ######## ######## ########'), K('........ .####... ######## ######## ######## ######## ######## ########')]
HO = [TELE, K('######## ######## ######## ######## ##..#### ######## ######## ########'), K('######## ######## #######. ######## ######## ######## ######## ###..###')]
CSEREP = [K('######## ######## ######## .##..### #..##..# ######## ######## ########'), K('######## ###..### ##.##.## ######## ######## ######## ######## ########')]
ERESZ = [K('######## ######## ######## ######## .##.###. .#...#.. .#...... ........'), K('######## ######## ######## ######## #.###.## ..#...#. ......#. ........')]
def lejto(m, jobb, felul, v=6):                          # 45 fokos hosav: felul=True: a felso-kulso haromszog ures
    a = np.zeros((8, 8), np.uint8)
    for y in range(8):
        for x in range(8):
            d = (y + x - 7) if not jobb else (y - x)     # tavolsag a tetovonaltol lefele
            a[y, x] = 0 <= d < v
    return a
def mered(k, jobb, v=9):                                  # 2:1 meredek hosav; k=0 felso, 1 also cella
    a = np.zeros((8, 8), np.uint8)
    for y in range(8):
        for x in range(8):
            X = x if jobb else 7 - x; d = (y + k * 8) - X * 2; a[y, x] = 0 <= d < v
    return a
# --- falak
VAK = TELE.copy()
GER_F = K('###..### ###..### ###..### ###..### ###..### ###..### ###..### ###..###')
GER_V = K('######## ######## ######## ........ ........ ######## ######## ########')
GER_K = K('###..### ###..### ###..### ........ ........ ###..### ###..### ###..###')
GER_1 = K('......## .......# #....... ##...... ###..... ####.... #####... ######..')
GER_2 = GER_1[:, ::-1]
TEG = K('#######. ######## ........ ###.#### ###.#### ........ #######. #######.')
TEG = K('######.# ######.# ........ ##.##### ##.##### ........ ######.# ######.#')
KO = K('#####.## ........ ##.##### ##.##### ........ ######.# ######.# ........')
ABL = K('........ .###.### .###.### ........ .###.### .###.### .###.### ........')
ABL2 = K('........ .######. .##..##. .######. .######. .##..##. .######. ........')
IVF, IVA = K('...##... ..#..#.. .##..##. .##..##. ........ .##..##. .##..##. .##..##.'), K('.##..##. .##..##. ........ .##..##. .##..##. .##..##. .##..##. ........')
PARK = K('######## ######## ######## ........ ........ ........ ........ ........')
KEM = K('........ .######. .######. .######. ........ .##.###. .##.###. ........')
KEMT = K('........ ........ ..#####. .####### .####### .######. ..#..#.. ........')
KEMF = K('.##.###. ........ .###.##. .###.##. ........ .##.###. .##.###. ........')
rng = np.random.default_rng(5)
def fal(h, r0, c0, c1, ab, ny=6, mt=3, minta='ger', el=0):
    """fal r0-tol az aljaig; ab: ablakoszlopok; ny: 6 sotet (kigyujthato) / 7 vilagito ablak"""
    for r in range(r0, SOR):
        k = (r - r0) % 3
        for c in range(c0, c1):
            if minta == 'ger':
                p = GER_V if k == 0 else VAK
                if c in (c0, c1 - 1): p = GER_K if k == 0 else GER_F
                elif k == 0 and (c - 1) in ab: p = GER_K
                h.cella(r, c, mt, p)
            elif minta == 'teg': h.cella(r, c, mt, TEG)
            elif minta == 'ko': h.cella(r, c, mt, KO)
            else: h.cella(r, c, mt, VAK)
        for c in ab:
            if k == 1: h.cella(r, c, ny if not isinstance(ny, dict) else ny.get((r, c), 6), ABL)
            if k == 2 and minta != 'ko': h.cella(r, c, 2, PARK)
        if minta == 'ger' and k == 1:                    # andraskereszt az ablaktalan mezoben
            for c in range(c0 + 1, c1 - 2):
                if c not in ab and c + 1 not in ab and (c - c0) % 4 == el: h.cella(r, c, mt, GER_1); h.cella(r + 1, c, mt, GER_2)
def kemeny(h, r, c, mag=1):
    h.cella(r, c, 1, KEMT)
    for i in range(1, mag + 1): h.cella(r + i, c, 4, KEM if i == 1 else KEMF)
def oromzat(w, r0, ab, ny=6, mt=3, kem=None, pad=0, minta='ger'):
    """oromzatos haz: w paros, 45 fokos teto, csucsa r0 sorban"""
    h = Haz(w); f = w // 2; e = r0 + f
    fal(h, e, 1 if pad else 0, w - 1 if pad else w, ab, ny, mt, minta)
    for i in range(f):
        r = r0 + i
        for c in range(f - i, f + i): h.cella(r, c, mt, (GER_V if (e - r) % 3 == 0 else VAK) if minta != 'teg' else TEG)
        q = lejto(0, 0, 1, 99); q[7, :] = 0; q[:, 7] = 0; q[7, 0] = 1; z = lejto(0, 1, 1, 99); z[7, :] = 0; z[:, 0] = 0; z[0, 0] = z[7, 7] = 1
        h.cella(r, f - 1 - i, 2, q); h.cella(r, f + i, 1, z)
    for c in range(f - 1, f + 1): h.cella(r0 + 2, c, ny if not isinstance(ny, dict) else 7, ABL)
    if f > 3:
        for c in (f - 1, f): h.cella(r0 + 2 + 1, c, 2, PARK)
    if kem: kemeny(h, kem[0], kem[1], kem[2])
    return h
def hosszu(w, r0, m, ab, ny=6, mt=3, kem=(), gaub=(), minta='ger', torn=0):
    """a gerincevel parhuzamosan allo haz: m sor magas havas tetosik, padlasablakok (gaub)"""
    h = Haz(w)
    for r in range(m):
        for c in range(w):
            p = HO_TETO[(c * 2 + c // 3) % 3] if r == 0 else ERESZ[c & 1] if r == m - 1 else CSEREP[(c // 3 + r) & 1] if (c * 3 + r * 5) % 7 == 0 else HO[(c * 5 + r * 3) % 7 % 3]
            if c == 0: p = p & (lejto(0, 0, 1, 99) if r == 0 else TELE)
            if c == w - 1: p = p & (lejto(0, 1, 1, 99) if r == 0 else TELE)
            h.cella(r0 + r, c, 1 if (r < m - 1) else 2, p)
    fal(h, r0 + m, 0, w, ab, ny, mt, minta)
    for c in gaub:                                        # manzardablak: 3 cella szeles
        r = r0 + 1
        h.cella(r, c, 1, lejto(0, 0, 1, 4)); h.cella(r, c + 1, 1, K('######## ######## ######## ######## ######## ........ ........ ........')); h.cella(r, c + 2, 1, lejto(0, 1, 1, 4))
        n = ny if not isinstance(ny, dict) else 7
        h.cella(r + 1, c, 3, K('.####### .####### .####### .####### .####### .####### .####### ........')); h.cella(r + 1, c + 1, n, ABL); h.cella(r + 1, c + 2, 3, K('#######. #######. #######. #######. #######. #######. #######. ........'))
    for r, c, g in kem: kemeny(h, r, c, g)
    return h
def lepcsos(w, r0, ab, ny=6, mt=4):
    """lepcsos oromzat"""
    h = Haz(w); f = w // 2
    for i in range(f):
        r = r0 + 1 + i
        for c in range(f - 1 - i, f + 1 + i): h.cella(r, c, mt, TEG)
        h.cella(r - 1, f - 1 - i, 2, K('........ ........ ........ ........ .####### ######## ######## #######.')); h.cella(r - 1, f + i, 1, K('........ ........ ........ ........ #######. ######## ######## .#######'))
    fal(h, r0 + f + 1, 0, w, ab, ny, mt, 'teg')
    for c in (f - 1, f): h.cella(r0 + 3, c, ny if not isinstance(ny, dict) else 7, ABL2)
    if f > 3:
        for c in (f - 2, f + 1): h.cella(r0 + 5, c, ny if not isinstance(ny, dict) else 7, ABL2)
    return h
def templom():
    h = Haz(13)
    # torony: 4 cella szeles, 2:1 sisak
    for k in range(4):
        i = k // 2; h.cella(k + 1, 1 - i, 2, mered(k & 1, 0)) if 0 else None
    for r in range(4):
        i = r // 2
        for c in range(2 - i, 2 + i): h.cella(r + 1, c, 1 if c >= 2 else 2, HO[(r + c) % 3])
        h.cella(r + 1, 1 - i, 2, mered(r & 1, 0, 99)); h.cella(r + 1, 2 + i, 1, mered(r & 1, 1, 99))
    h.cella(0, 1, 5, K('........ ........ .......# ......## .......# .......# .......# .......#')); h.cella(0, 2, 5, K('........ ........ #....... ##...... #....... #....... #....... #.......'))
    for r in range(5, SOR):
        for c in range(4): h.cella(r, c, 5, KO)
    for c in range(4): h.cella(5, c, 2, ERESZ[c & 1])
    h.cella(6, 1, 7, K('.....### ...##### ..####.# ..####.# ..###..# ..###### ...##### .....###')); h.cella(6, 2, 7, K('###..... #####... ######.. ######.. ######.. ######.. #####... ###.....'))
    for c in (1, 2): h.cella(8, c, 6, IVF); h.cella(9, c, 6, IVA); h.cella(12, c, 6, IVF); h.cella(13, c, 6, IVA)
    # hajo
    for r in range(4):
        for c in range(4, 13):
            p = HO_TETO[(c * 2) % 3] if r == 0 else ERESZ[c & 1] if r == 3 else CSEREP[r & 1] if (c * 3 + r * 5) % 7 == 0 else HO[(c * 5 + r * 3) % 7 % 3]
            if c == 12 and r == 0: p = p & lejto(0, 1, 1, 99)
            h.cella(6 + r, c, 1 if r < 3 else 2, p)
    for r in range(10, SOR):
        for c in range(4, 13): h.cella(r, c, 5, KO)
    for c in (5, 7, 9, 11): h.cella(11, c, 7, IVF); h.cella(12, c, 7, IVA)
    return h
def fenyo(n, r0):
    """havas fenyo: 45 fokos emeletek"""
    h = Haz(4)
    E1 = K('.......# ......## .....### ....#### ...###.# .####### ..##.### .#..##.#'); E2 = E1[:, ::-1]
    F = K('##.####. ###.##.# .####### ##.##.## ####.### .##.#### ##.###.# #.#.##.#')
    r = r0; h.cella(r, 1, 1, E1); h.cella(r, 2, 1, E2); r += 1; j = 0
    while r < SOR:
        if j % 2 == 0:
            h.cella(r, 0, 2, E1) if j else None; h.cella(r, 3, 1, E2) if j else None; h.cella(r, 1, 9, F if j else E1); h.cella(r, 2, 9, F if j else E2)
        else: h.cella(r, 0, 9, E1); h.cella(r, 3, 9, E2); h.cella(r, 1, 9, F); h.cella(r, 2, 9, F)
        r += 1; j += 1
    return h
def hagyma():
    """varoshaza hagymakupolas toronnyal"""
    h = Haz(14); y, x = np.mgrid[0:120, 0:112]; cx = 55.5
    # a kupola korvonala: magassag -> felszelesseg
    kv = np.interp(np.arange(120), [0, 3, 5, 7, 12, 17, 22, 27, 31, 32, 34, 39], [.6, .6, 2.6, 1, 2, 6, 12, 15, 13, 9, 9, 9]); t = np.abs(x - cx) <= kv[y]
    for r in range(5):
        for c in range(5, 9):
            p = t[r * 8:r * 8 + 8, c * 8:c * 8 + 8]
            if r < 4 and p.any(): h.cella(r, c, 1 if c >= 7 else 2, p)
    for c in (6, 7): h.cella(4, c, 5, KO)
    for r in range(5, SOR):
        for c in range(5, 9): h.cella(r, c, 5, KO)
    for c in range(5, 9): h.cella(5, c, 2, ERESZ[c & 1])
    h.cella(7, 6, 7, K('.....### ...##### ..####.# ..####.# ..###..# ..###### ...##### .....###')); h.cella(7, 7, 7, K('###..... #####... ######.. ######.. ######.. ######.. #####... ###.....'))
    for c in (6, 7): h.cella(9, c, 6, IVF); h.cella(10, c, 6, IVA)
    for a, z in ((0, 5), (9, 14)):
        for r in range(3):
            for c in range(a, z):
                p = HO_TETO[(c * 2) % 3] if r == 0 else ERESZ[c & 1] if r == 2 else HO[(c * 5 + r * 3) % 7 % 3]
                if r == 0 and c == 0: p = p & lejto(0, 0, 1, 99)
                if r == 0 and c == 13: p = p & lejto(0, 1, 1, 99)
                h.cella(7 + r, c, 1 if r < 2 else 2, p)
    k = Haz(14); fal(k, 10, 0, 14, (1, 3, 10, 12), 7, 3, el=9)
    for r in range(10, SOR):
        for c in list(range(5)) + list(range(9, 14)): h.cella(r, c, k.m[r, c], k.b[r * 8:r * 8 + 8, c * 8:c * 8 + 8])
    return h
def res(w): return Haz(w)
L = {(r, c): 7 for r in range(15) for c in range(20) if (r * 7 + c * 5) % 11 < 5}
HAZ = {
 'A': oromzat(8, 3, (2, 5), 6, kem=(3, 6, 2)),
 'B': hosszu(12, 5, 4, (2, 4, 7, 9), 6, kem=((3, 9, 1),), gaub=(3,)),
 'C': lepcsos(8, 2, (1, 3, 6), 6),
 'D': hosszu(9, 7, 3, (1, 4, 7), L, kem=((5, 6, 1),), minta='sima', mt=3),
 'E': oromzat(6, 6, (1, 4), L, mt=3),
 'G': oromzat(10, 2, (2, 4, 7), 6, kem=(4, 8, 2)),
 'I': hosszu(10, 6, 3, (2, 5, 8), 6, kem=((4, 2, 1),), minta='teg', mt=4),
 'J': oromzat(8, 4, (1, 3, 6), 6, mt=5, kem=(4, 1, 3), minta='teg'),
 'F': fenyo(4, 5), 'T': templom(), 'H': hagyma(),
 '1': res(1), '2': res(2),
}
def utca(s): return np.hstack([HAZ[c].b for c in s]), np.hstack([HAZ[c].m for c in s])
def kep(b, m):
    s = np.zeros((*b.shape, 3), np.uint8)
    for r in range(SOR):
        for c in range(m.shape[1]): s[r * 8:r * 8 + 8, c * 8:c * 8 + 8] = P[SZIN[m[r, c]]] * b[r * 8:r * 8 + 8, c * 8:c * 8 + 8, None]
    return s
if __name__ == '__main__':
    from PIL import Image
    a = kep(*utca('A1BFC1DEH1TFAGIJ')); 
    for f in (0, 1): print('karakterek', len({b[r * 8:r * 8 + 8, c * 8:c * 8 + 8].tobytes() for h in HAZ.values() for b in (h.b,) for r in (range(0, 7) if f == 0 else range(7, 15)) for c in range(h.w)}))
    print('oszlop', sum(h.w for h in HAZ.values())); n = 40 * 8; a = np.vstack([a[:, :n], a[:, n:2 * n] if a.shape[1] >= 2 * n else np.pad(a[:, n:], ((0, 0), (0, 2 * n - a.shape[1]), (0, 0)))])
    Image.fromarray(a).resize((a.shape[1] * 3, a.shape[0] * 3), 0).save('/tmp/haz.png')
