#!/usr/bin/env python3
"""A jelenet osszes adata: build/h2.bin ($4800-tol betoltendo tomb) es build/adat.asm (tablak a programhoz)."""
import sys; sys.path.insert(0, 'tools')
from rajz import *
NF = 34; FH = [72 - i * 1.9 for i in range(NF)]                           # fenyek es magassaguk
AMP = lambda h: 15 * (max(h, 0) / 110) ** 1.5
f = open('build/adat.asm', 'w'); fk = open('build/konst.asm', 'w')
def asm(q, d, t='byte'): d = [int(x) & (255 if t == 'byte' else 65535) for x in d]; f.write(q + '\n' + ''.join(f'        !{t} ' + ','.join(map(str, d[i:i + 32])) + '\n' for i in range(0, len(d), 32)))
def kon(**k): fk.write(''.join(f'{a} = {int(b)}\n' for a, b in k.items()))
# ---- test
tab, alap, hiba = test(); print('sortipus-hiba', [round(float(x), 3) for x in hiba])
HB = [int(tab[2 + p, 0, 0]) for p in range(2)]                             # a ho bajtja a savban (paritasonkent)
for p in range(2):
    k = np.floor(TALAJ * 3 + B4[p]).astype(int); HB[p] = int(k @ [64, 16, 4, 1])
alapt = []; kibont = np.zeros_like(tab)                                    # a C64-es kibontas masa, ellenorzeshez
for z in range(4):
    ne, kz = (16, 2) if z < 2 else (8, 1); nt = 256 // ne; hb = 0 if z < 2 else HB[z & 1]
    alapt.append(np.array([[tab[z, t * ne + kz * 4 + e] for e in range(4)] for t in range(nt)]))
    for t in range(nt):
        for e in range(ne):
            d = (e >> 2) - kz
            for c in range(10): kibont[z, t * ne + e, c] = alapt[-1][t, e & 3, c - d] if 0 <= c - d < 10 else hb
GER = [(min(y0 + 1.5, SOR)) for y0 in range(0, SOR, 4)]                    # 30 gerincpont, 4 soronkent
gh = [SOR - y for y in GER]; NG = len(GER)
mi, mp = [], []
for j in range(NG):
    for s in range(32):
        px = (s - 16) / 16 * AMP(gh[j]); mp.append(round(px)); mi.append(int(np.clip(round(px / 2) + (8 if j * 4 < FELSO else 4), 0, 15 if j * 4 < FELSO else 7)))
oszl, rossz = [], 0
for y in range(SOR):
    z = (y >= FELSO) * 2 + (y & 1); j = y // 4; ids = sorted({int(alap[a, y]) + mi[j * 32 + s] for a in range(16) for s in range(32)}); b = kibont[z][ids]; rossz += (b != tab[z][ids]).sum()
    v = [c for c in range(10) if len(set(b[:, c])) > 1]; oszl.append((v[0], v[-1] - v[0] + 1) if v else (0, 0))
nb = [n for _, n in oszl]; kod = sum(6 + 6 * n for n in nb) + 3
print('irt bajt felul', sum(nb[:FELSO]), 'alul', sum(nb[FELSO:100]), sum(nb[100:]), 'kod', kod, 'elteres a kibontasban', rossz); assert kod < 0x1e00 and not rossz
asm('o_be', [a for a, _ in oszl]); asm('o_n', nb)
kon(NG=NG, NF=NF, FELSO=FELSO, HB0=HB[0], HB1=HB[1])
kesl = [round(h * .085) for h in gh]; asm('mi', mi); asm('mp', mp)
fk.write('!macro gerinc_m {\n' + ''.join(f'        ldy HS+256-{kesl[j]},x\n        lda mi+{j * 32},y\n        sta eli+{j}\n        lda mp+{j * 32},y\n        sta elp+{j}\n' for j in range(NG)) + '}\n')
gj = lambda h: int(np.clip(round((SOR - h - 1.5) / 4), 0, NG - 1))
# ---- fenyfuzer
R0 = lambda h: max(math.sqrt(max(R * R - (h - c) ** 2, 0)) for c, R in GOMB)
xt = [round(24 + 160 - 12 + R0(FH[i]) * math.sin((k + i * 6.4) * math.pi / 32)) if math.cos((k + i * 6.4) * math.pi / 32) > .02 else 0 for i in range(NF) for k in range(64)]
TEK = lambda h: round((103 - h) * .16)                                     # a talp kesobb fordul, mint a fej
fk.write('!macro feny_m {\n' + ''.join(f'        !zone {{\n        ldy HR+256-{TEK(FH[i])},x\n        lda XT+{i * 64},y\n        beq .n\n        clc\n        adc elp+{gj(FH[i])}\n        pha\n        lda #{i}\n        pha\n.n      }}\n' for i in range(NF)) + '}\n')
yr = lambda h, a: 50 + 40 + SOR - h * ALAK[a][0] - ALAK[a][1]
lyp = [round(yr(FH[i], a) - 3) if i < NF else 255 for a in range(16) for i in range(64)]
for q, h, o in (('y_kal', 99, -20), ('y_arc', 98, 0), ('y_orr', 90, -6), ('y_sal', 82, 0), ('y_kar', 66, -17)): asm(q, [round(yr(h, a) + o) for a in range(16)])
kon(J_KAL=gj(103), J_ARC=gj(90), J_SAL=gj(74), J_KAR=gj(66), T_ARC=TEK(90), T_KAR=TEK(66), T_SAL=TEK(74))
asm('arcxt', [arcx(k) for k in range(-8, 9)]); asm('orrxt', [orrx(k) for k in range(-8, 9)])
sp, K = spriteok(); kon(**{'S_' + a: b for a, b in K.items()}); print('sprite', len(sp) // 64)
kx, kk, sk, ak = [], [], [], []
for i in range(64):
    a = i * math.pi / 32; c = math.cos(a); z = -math.sin(a); ho = 0 if abs(c) > .8 else 1 if abs(c) > .45 else 2; u = round(22 * c)
    kx.append(24 + 160 + (u if c >= 0 else u - 24)); kk.append(K['URES'] if z < -.55 and ho == 2 else (K['KARJ'] if c >= 0 else K['KARB']) + ho)
    s = (i + 32) % 64 - 32; ak.append((s + 16) // 2 if abs(s) <= 16 else 255); sk.append(K['SAL'] + (int(np.clip(2 + round(s / 5), 0, 4)) if abs(s) < 20 else 5))
asm('karxt', kx); asm('karkt', kk); asm('salkt', sk); asm('arckt', ak)
# ---- hatter: cellakra
P = hatter(); by, ks = gyerekek()
for y in range(SOR):                                                       # allo test
    z = (y >= FELSO) * 2 + (y & 1); t = tab[z, alap[5, y] + (8 if y < FELSO else 4)]; P[40 + y, 60:100] = np.array([0, 12, 15, 1])[np.array([[b >> 6, b >> 4 & 3, b >> 2 & 3, b & 3] for b in t]).ravel()]
bm, scr, col = np.zeros((1000, 8), np.uint8), np.zeros(1000, int), np.zeros(1000, int); teli = 0
T = PAL.astype(int); T2 = lambda a, b: np.abs(T[a] - T[b]).sum()
ures = np.zeros((25, 40), bool)
for r in range(25):
    for c in range(40):
        k = P[r * 8:r * 8 + 8, c * 4:c * 4 + 4]; n = np.bincount(k.ravel(), minlength=16); n[0] = 0
        g = next((i for i, (r0, c0) in enumerate(GYC) if r0 <= r < r0 + 5 and c0 <= c < c0 + 4), None)
        if g is not None:
            q = (r - GYC[g][0]) * 4 + c - GYC[g][1]; a, b = ks[g][q]; bm[r * 40 + c] = by[g][0][q]; scr[r * 40 + c] = a << 4 | 15; col[r * 40 + c] = b; continue
        if 15 <= c < 25 and 5 <= r < 20: v = [12, 15, 1]
        else:
            v = [int(x) for x in np.argsort(-n)[:3] if n[x]]; teli += (n > 0).sum() > 3
            if not v: ures[r, c] = True; v = [0, 0, 1 if (c * 7 + 3) % 5 < 2 else 15]
            v = sorted(v, key=lambda x: int(T[x].sum())); v = [v[0]] * (3 - len(v)) + v
        ki = np.zeros((8, 4), int)
        for w in np.unique(k):
            if w or 0: ki[k == w] = 1 + min(range(3), key=lambda i: T2(v[i], int(w)))
        bm[r * 40 + c] = ki @ [64, 16, 4, 1]; scr[r * 40 + c] = v[0] << 4 | v[1]; col[r * 40 + c] = v[2]
print('tobb szin, mint 3:', teli, 'cella')
# ---- hoeses: oszloponkent egy pehely, a fekete eg aljaig
osz = [(c, int(np.argmin(ures[:, c])) * 8) for c in range(40) if not 15 <= c < 25]; osz = [(c, h) for c, h in osz if h >= 24]; r = np.random.default_rng(2); r.shuffle(osz); osz = osz[:len(osz) // 2 * 2]
NH = len(osz); kon(NH=NH); asm('ho_lo', [c * 8 for c, h in osz]); asm('ho_hi', [(0x6000 + c * 8) >> 8 for c, h in osz]); asm('ho_al', [h - 1 for c, h in osz]); asm('ho_y', [int(r.integers(0, h - 2)) for c, h in osz]); asm('ho_v', [1 + (i % 4 == 0) for i in range(NH)]); asm('ho_f', [int(r.integers(0, 32)) for _ in osz]); print('pehely', NH)
asm('sorlo', [(y >> 3) * 320 + (y & 7) & 255 for y in range(200)]); asm('sorhi', [(y >> 3) * 320 + (y & 7) >> 8 for y in range(200)])
# ---- gyerekek: soronkent egy lap: 8 mozdulat x 32 bajt
gy = b''.join(by[g][m][r * 4:r * 4 + 4].astype(np.uint8).tobytes() for g in range(2) for r in range(5) for m in range(8))
for g in range(2): kon(**{f'GYC{g}': 0x6000 + GYC[g][0] * 320 + GYC[g][1] * 8})
# ---- a 2. fajl
H = {}; o = bytearray()
def be(n, d, veg=None):
    H[n] = 0x4800 + len(o); o.extend(bytes(d))
    if veg: assert 0x4800 + len(o) <= veg, (n, hex(0x4800 + len(o))); o.extend(bytes(veg - 0x4800 - len(o)))
be('SPR', sp, 0x5e00)
be('LOGT', [0] + [min(255, round(32 * math.log2(i))) for i in range(1, 256)]); be('EXPT', [min(255, round(2 ** (i / 32))) for i in range(256)], 0x6000)
r = np.random.default_rng(8); z = np.interp(np.arange(250), np.arange(0, 256, 6), r.uniform(0, 11, 43)) + np.where(r.random(250) < .12, r.uniform(0, 7, 250), 0)
be('BMF', bm.tobytes(), 0x8000); be('GYF', gy); be('XT', xt); be('ZAJ', z.astype(int).tolist()); be('maszk', [int(np.packbits(np.repeat(B4[y & 3, :] > (s + 1) / 8, 2))[0]) for s in range(8) for y in range(8)], 0x9400)
be('ALAP', alap.T.astype(np.uint8).tobytes(), 0x9c00); be('LYP', lyp)                 # alap: sor*16 + alak
be('TBF', b''.join(a.transpose(2, 0, 1).tobytes() for a in alapt)); be('SZK', scr.astype(np.uint8).tobytes()); be('SZD', col.astype(np.uint8).tobytes())
H['H2VEG'] = 0x4800 + len(o); kon(**H); open('build/h2.bin', 'wb').write(o); print({a: hex(b) for a, b in H.items()})
f.close(); fk.close(); np.savez('build/kep.npz', P=P, bm=bm, scr=scr, col=col)
