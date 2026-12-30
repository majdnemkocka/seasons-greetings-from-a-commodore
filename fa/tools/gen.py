#!/usr/bin/env python3
"""Tablazatok a jelenethez: keszletek, szinezo sorciklusok, szinskalak, fuzer fazisonkent, sprite-ok, szoba, csavarvonal-kulcskockak."""
import numpy as np, math, sys, os, glob
sys.path.insert(0, 'tools')
from fa import pont, N, NF, DITH
from szin import cella
KZ = os.environ.get('KARACSONY', '../karacsony'); sys.path.insert(0, KZ + '/zoom')
z = np.load('build/rajz.npz'); van, n = z['van'], int(z['n'])
w = lambda f, b: open('build/' + f, 'wb').write(bytes(b))
o = open('build/adat.asm', 'w')
def by(q, v): v = [int(x) & 255 for x in v]; o.write(q + '\n' + ''.join('        !byte ' + ','.join(map(str, v[i:i + 24])) + '\n' for i in range(0, len(v), 24)))
def fuggveny(a, b): return [x & 255 for x in a], [x >> 8 for x in a]
# --- keszletek: a 254-255. karakter helyen a vektorok vannak
for f in range(NF): w(f'cs{f:02d}.bin', z['cs'][f, :254].tobytes() + bytes(16))
w('scr.bin', z['scr'].tobytes())
HELY = [0x4800, 0x6000, 0x6800, 0x7000, 0x7800, 0xa000, 0xa800, 0xb000, 0xb800, 0xc800, 0xe000, 0xe800, 0xf000, 0xf800, 0x5000, 0x5800]
by('d18', [(h & 0x3800) >> 10 for h in HELY]); by('bnk', [3 - (h >> 14) for h in HELY])
# --- allo cellak: hely, szin (ajandekok, padlo, torzs); a fenykorok kulon
kor = set(); [kor.update(q + j * 40 + i for j in range(3) for i in range(3)) for q in z['kl']]
allo = [(q, int(z['col'][q])) for q in range(1000) if z['scr'][q] and not van.ravel()[q] and q not in kor]
o2 = o; o = open('build/adat2.asm', 'w')                                          # $9e00: csak betoltes utan kell
o.write(f'NALLO = {len(allo)}\nNKOR = {len(z["kl"])}\n')
by('allo_l', [q & 255 for q, _ in allo]); by('allo_h', [0xd8 + (q >> 8) for q, _ in allo]); by('allo_c', [c for _, c in allo])
by('kor_l', [q & 255 for q in z['kl']]); by('kor_h', [0xd8 + (q >> 8) for q in z['kl']])
by('kor_c', [[0, 1, 0, 2, 0, 3, 1][i % 7] for i in range(len(z['kl']))])            # skala: barna, kek, voros, szurke
by('kor_f', [(i * 37) & 63 for i in range(len(z['kl']))])                           # legzes fazisa
o.close(); o = o2
# --- szinezo: cellasorrend = soronkent; alap[f] egy lap
base = np.zeros((NF, 256), np.uint8)
for f in range(NF): base[f, :n] = z['base'][f][van]
w('alap.bin', base.tobytes())
sorok = []; i = 0
for r in range(25):
    q = np.nonzero(van[r])[0]
    if len(q): sorok.append((r, q[0], len(q), i)); i += len(q)
o.write(f'SOR0 = {sorok[0][0]}\nNSOR = {len(sorok)}\n')
e = open('build/szinezo.asm', 'w'); e.write('; gepi: soronkent egy ciklus, ket felben (paros/paratlan sorok). A sorok fenyszintje rh+sor (0,64,128,192)\n')
for nev, d in (('szinezA', sorok[0::2]), ('szinezB', sorok[1::2])):
    e.write(f'{nev} lda alap_lap\n' + ''.join(f'        sta .p{r}+2\n' for r, *_ in d))
    for r, c, k, i in d:
        e.write(f'        lda rh+{r}\n        sta .o{r}+1\n        ldy #{k-1}\n.p{r}    lda alap+{i},y\n.o{r}    ora #0\n        tax\n        !byte $bd,0\n.l{r}    !byte 0\n        sta $d800+{r*40+c},y\n        dey\n        bpl .p{r}\n')
    e.write('        rts\n')
e.write('szinlap                         ; A = a kiolvasando szintabla lapja\n' + ''.join(f'        sta .l{r}\n' for r, *_ in sorok) + '        rts\n')
hull = [1] * 28 + [2, 2, 3, 3, 3, 3, 2, 2] + [1] * 60
by('htab', [4 * max(l, hull[i + 9] if i < 44 else 1) for l in (1, 2, 3) for i in range(63)])
# --- skalak: lomb 8 szint, fenyek 3 szin x 6 szint, 16 fokozat, ket paritas
LOMB = [None, (0, .55), (0, .85), (0, 1.15), (1, 1), (2, 1), (3, 1), (3, 1.4)]
FENY = [(0, .8), (1, .6), (1, .8), (1, 1), (2, 1), (3, 1)]
sk = np.zeros((2, 26, 16), np.uint8)
for p in range(2):
    for l, t in enumerate(LOMB):
        for v in range(16): sk[p, l, v] = 0 if t is None else cella(3, v * t[1], t[0])[p]
    for c in range(3):
        for l, t in enumerate(FENY):
            for v in range(16): sk[p, 8 + c * 6 + l, v] = cella(c, v * t[1], t[0])[p]
w('skala.bin', (sk[0] | sk[1] << 4).tobytes())                                # also negy bit: paros kocka, felso: paratlan
# --- fuzer: fazisonkent 40 feny, y szerint rendezve. Egy sprite ujra hasznalhato, ha az elozo feny 8 soros kepe veget ert
fx, fy, fa = [], [], []; rossz = 0; mn = 99
for f in range(NF):
    M = []
    for k in range(-1, N + 1):
        q = k + f / NF
        if 0 <= q <= N:
            x, y, zz, R = pont(q); M.append((zz, y, x, k % 3))
    M = sorted(M, reverse=True)[:40]; M = sorted((int(round(y)) + 47, int(round(x)) + 20, c, 0 if zz > .75 else 1 if zz > .4 else 2) for zz, y, x, c in M)
    ys = [m[0] for m in M]; mn = min(mn, min(ys[i + 8] - ys[i] for i in range(32)))
    fx += [m[1] for m in M]; fy += ys; fa += [m[3] * 4 + m[2] for m in M]
print('fuzer: legkisebb y-tavolsag 8 feny utan', mn, 'legelso y', min(fy), 'utolso', max(fy), 'x', min(fx), max(fx))
by('fuzx', fx); by('fuzy', fy); by('fuzr', [(y - 48) // 8 * 4 + (a & 3) for a, y in zip(fa, fy)]); by('fuzm', [0x10 + (a >> 2) for a in fa])
by('fuz_l', [f * 40 & 255 for f in range(NF)]); by('fuz_h', [f * 40 >> 8 for f in range(NF)])
# --- sprite-ok ($x400-$x7ff): 0-2 ego 3 meretben, 3-5 kialudt, 6-10 csillag, 11-12 fenyudvar, 13-14 nagy fenyudvar, 15 fenypont
S = np.zeros((16, 21, 24), np.uint8)
def mc(rows): return np.array([[int(b) for ch in r for b in {'.': '00', 'w': '01', 'c': '10', 'o': '11'}[ch]] for r in rows], np.uint8)
def tesz(i, a, y=0): S[i, y:y + a.shape[0], :a.shape[1]] = a
tesz(0, mc(['.cc.', 'cwwc', 'cwwc', 'cwwc', 'cwwc', 'cccc', '.cc.'])); tesz(1, mc(['....', '.cc.', 'cwwc', 'cwwc', 'cwwc', '.cc.'])); tesz(2, mc(['....', '....', '.cc.', '.wc.', '.wc.', '.cc.']))
tesz(3, mc(['....', '.cc.', 'cccc', 'cccc', 'cccc', '.cc.'])); tesz(4, mc(['....', '....', '.cc.', '.cc.', '.cc.'])); tesz(5, mc(['....', '....', '.cc.', '.cc.']))
for j, cs in enumerate((1., .86, .62, .36, .2)):
    a = np.zeros((21, 24), np.uint8); Y, X = np.mgrid[0:21, 0:12]; x = (X * 2 + 1 - 12) / cs / 10.6; y = (Y + .5 - 11.2) / 11.; r = np.hypot(x, y); t = (np.arctan2(x, -y) / (2 * math.pi) * 5) % 1
    d = np.abs(t - .5) * 2; hat = .40 / (.40 + (1 - .40) * d) * 1.0; hat = .42 + (1 - .42) * np.clip(d, 0, 1) ** 1.7
    be = r < hat; c = np.where(r < .30, 1, np.where(t < .5, 2, 1)); c = np.where((r > .25) & (t >= .5), 3, c)      # lapokra csiszolt: vilagos es arnyekos oldal
    c = np.where(be, c, 0); a[:, 0::2] = c >> 1; a[:, 1::2] = c & 1; S[6 + j] = a
from fa import B8
Y, X = np.mgrid[0:21, 0:48]; dt = np.tile(B8, (3, 6))[:21]; X = X * 2 - 47; Y = Y - 10.
for j, (r0, s) in enumerate(((13, .5), (19, .8))):                                      # vizszintesen nyujtott: szeles, lagy fenycsik
    r = np.hypot(X, Y * 1.9); f = np.exp(-(r / r0) ** 2) * .75 * s * 1.3 + np.exp(-np.abs(Y) / 1.0) * np.exp(-np.abs(X) / (16 + 22 * j)) * .9
    b = (f > dt).astype(np.uint8); S[11 + j * 2], S[12 + j * 2] = b[:, :24], b[:, 24:]
Y, X = np.mgrid[0:7, 0:7]; S[15, :7, :7] = np.hypot(X - 3, Y - 3) < 3.3
sp = b''.join(np.packbits(s, axis=1).tobytes() + b'\0' for s in S); w('sprite.bin', sp)
# --- szinusz (-127..127) a csavarvonalhoz
by('sint', [round(127 * math.sin(i * math.pi / 128)) for i in range(320)])
# --- az atadott szoba: a rakozelites utolso kockaja ($5000-$5be7), csak a csonkhoz
import zoom
q, u, d = zoom.kodol(zoom.kocka(51)); b = np.zeros(0xc00, np.uint8); b[(128 - q) * 8:1024] = d[:q * 8]
tuk = np.array([((v & 3) << 6) | ((v & 12) << 2) | ((v & 48) >> 2) | (v >> 6) for v in range(256)], np.uint8); b[1024:2048] = tuk[b[:1024]]
s = d[q * 8:].reshape(25, 40).copy()
for r in range(25):
    for x in range(20, 1, -1): s[r, 41 - x] = s[r, x] ^ 0x80
s[s < 0] = 0; b[2048:3048] = s.ravel().astype(np.uint8); w('szoba.bin', b.tobytes())
# --- csavarvonal: kulcskockak (ido, r0, r-lepes, y0, y-lepes, doles, kozep, forgas)
def ut(nev, K):
    q = lambda v: int(round(v * 256)) & 0xffff
    by(nev, [b for v in K[0][1:] for b in (q(v) & 255, q(v) >> 8)])
    jel = [int(round(v * 256)) for v in K[0][1:]]; ki = []
    for a, b in zip(K, K[1:]):
        d = b[0] - a[0]; lep = [round((int(round(v * 256)) - j) / d) for v, j in zip(b[1:], jel)]; jel = [j + l * d for j, l in zip(jel, lep)]
        assert d < 256; ki += [d] + [x for l in lep for x in (l & 255, l >> 8 & 255)]
    by(nev + '_s', ki + [0])
G = (12, 2.4, 97, 5.0, 7, 188)
ut('repul', [(0, *G, 1.5), (40, 34, 2.3, 103, 4.6, 13, 188, 2.5), (100, 78, .35, 106, 4.3, 15, 188, 2), (165, 100, -2.5, 106, 4.3, 14, 188, 3), (230, 60, 1.3, 104, 4.6, 13, 188, 2.2), (300, 84, -.7, 105, 4.4, 14, 188, 3), (350, *G, 1.5)])
ut('vege', [(0, *G, 1.5), (30, 44, 2.0, 104, 4.6, 13, 188, 3), (66, 86, .2, 112, 4.0, 13, 188, 4), (140, 94, -1.0, 142, 3.2, 10, 188, 4.5)])
ut('ossze', [(0, 94, -1.0, 142, 3.2, 10, 188, 4.5), (45, 74, -.7, 112, 2.9, 9, 185, 6), (82, 40, 0, 110, 2.8, 6, 181, 7.5), (120, .1, .1, 122, .1, .1, 180, 9)])   # nem 0: a kerekites az utolso kockakon negativba vitte a dolest (szetszorodo fenyek)
o.close()
