"""A gyertyas szoba: fenymezo (PC-n kovetett arnyekok), pontmintak, anyagok. Koordinata: keppont, z a nezo fele. A mezo logaritmikus: a lang ereje osszeadas."""
import numpy as np, math
PAL = np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)], np.uint8)
HOR = 20                                                 # az asztal elso sora
BG = [0, 9, 8, 10]; SEQ = [0, 9, 8, 10, 7]               # $d021-$d024; fenyskala
NUL = 24                                                 # tarolt ertek = feny + NUL (a sotetebb reszeket a felfenylo lang is elerheti)
HELYZET = [-14, -7, 0, 7, 14]; MAGAS = [0, 8, 16]        # a fenykozeppont oldalra, illetve lefele
G1 = (92, 108, 18); G2 = (244, 154, 18)                   # fuggo gomb, asztalon allo gomb: kozep, sugar
KX = 164                                                 # a gyertya tengelye
GY_BAL, GY_OSZ, GY_ALJ = 19, 3, 22                       # a gyertyatest cellai
GY_TETO = 84
Y, X = np.mgrid[0:25, 0:40]; X = X * 8 + 4.; Y = Y * 8 + 4.
FAL = Y < HOR * 8
ZAJ = np.random.default_rng(4).uniform(-1.4, 1.4, (25, 40))      # a cellahatarok megtoresere
def fed(P, F, C, r, lagy):                               # gomb arnyeka: 0 teljes, 1 semmi
    C = np.array(C, float); v = F - P; w = C - P; t = np.clip((w * v).sum(-1) / (v ** 2).sum(-1), 0, 1)
    d = np.sqrt(((P + v * t[..., None] - C) ** 2).sum(-1)); return np.clip((d - r * (1 - lagy)) / (r * 2 * lagy), 0, 1)
def sima(a): return a * a * (3 - 2 * a)
def mezo(dx, dh):
    F = np.array([KX + dx, 60. + dh, 62.])
    P = np.stack([X, np.where(FAL, Y, 172), np.where(FAL, 0, (Y - 160) * 2.2 + 6)], -1); v = F - P; r = np.sqrt((v ** 2).sum(-1))
    cs = np.where(FAL, v[..., 2], 172 - F[1]) / r
    E = 5.2e5 * cs ** .8 / (r * .92) ** 2.15
    a = .30 + .70 * sima(fed(P, F, (G1[0], G1[1], 11), G1[2], .5))
    b = .28 + .72 * sima(fed(P, F, (G2[0], 152, 30), G2[2], .5))
    ar = a * b
    R = np.hypot(X - KX - dx * .3, (P[..., 2] - 34) * 1.3); sug = 11 * (172 - F[1]) / (GY_TETO + dh - F[1] + 1.) * .8        # a gyertya sajat arnyeka az asztalon
    ar = np.where(FAL, ar, ar * (.2 + .8 * sima(np.clip((R - sug * .6) / (sug * .7), 0, 1))))
    L = 13.5 * np.log2(1 + E * ar) - 33; L = L + 7 * np.exp(-(r - 62) / 16)
    L = np.where(FAL, L, L + 3 + np.array([0, 1.5, -1.5, 1, -1])[(Y // 8 - HOR).astype(int).clip(0, 4)] - (Y - 160) * .10)
    tuk = np.exp(-((X - KX - dx * .5) / 9.) ** 2) * np.where(Y >= 180, 15, 0)                       # a lang tukorkepe a lakkozott lapon
    L = np.where(L > 0, L * 1.1 - 11, L - 11); L = np.interp(L, [-99, 34, 42, 70], [-99, 34, 47, 66])
    return L + tuk + ZAJ
def test(dh, dx):                                        # a gyertyatest fenye: felul attetszo, lefele elsotetul
    y = Y - (GY_TETO + dh); o = (X - KX) / 12; return 47 - 9.5 * np.log2(1 + np.clip(y, 0, 200) / 7) - 7 * np.abs(o - dx * .012) ** 1.5
B8 = np.array([[0,32,8,40,2,34,10,42],[48,16,56,24,50,18,58,26],[12,44,4,36,14,46,6,38],[60,28,52,20,62,30,54,22],[3,35,11,43,1,33,9,41],[51,19,59,27,49,17,57,25],[15,47,7,39,13,45,5,37],[63,31,55,23,61,29,53,21]])
def rang(q): o = np.argsort(q.ravel(), kind='stable'); r = np.empty(64, int); r[o] = np.arange(64); return r.reshape(8, 8)
def rajz(s): return np.array([[c == '#' for c in l] for l in s.split()])
DISZ = rajz('''...#....
...#....
..###...
.##.##..
##.#.##.
.##.##..
..###...
#..#..#.
##.#.##.
.#####..
..###...
#..#..#.
.#####..
...#....
..#.#...
........''')
CSIK = np.array([0, 1, 0, 1, 1, 0, 1, 0])[None] * 34
def tablak():
    sima_ = B8; fe = rang(B8 + 48 * DISZ[:8]); al = rang(B8 + 48 * DISZ[8:])
    er = rang(B8 * .45 + np.array([0, 22, 9, 34, 4, 26, 13, 40])[:, None] + np.array([0, 3, 7, 5, 1, 0, 4, 6])[None])
    return sima_, fe, al, rang(B8 + CSIK), er
def minta(t, d): return t < d * 4 + (d > 0) * 2          # d: 0-15
def mintaz(r, c):                                        # tapeta: 0 sima, 1-2 virag, 3 csik
    if c % 4 == 3: return 3
    q = (r + (c // 4 % 2) * 3) % 6
    return 1 + q if c % 4 == 1 and q < 2 else 0
