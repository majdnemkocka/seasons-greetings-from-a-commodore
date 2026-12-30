#!/usr/bin/env python3
"""A rajzbol C64-adat: bitterkep, cellak tablai, tablak adatai, szintablak. Kimenet: build/*.bin, build/adat.asm"""
import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from rajz import *
rng = np.random.default_rng(5)
# atszamozas: G1 (uveg, kaleidoszkop) ket fele, G2 (angyal, ko) ket fele, majd az oldalablak es a fal negy negyede
UV = ('gyuru', 'mag', 'csucs', 'hegy', 'szirom', 'kitolt', 'hatter')
g1 = [i for i in range(1, len(T)) if T[i]['fajta'] in UV]; g3 = [i for i in range(1, len(T)) if T[i]['fajta'] in ('fal', 'oldal')]; g2 = [i for i in range(1, len(T)) if i not in g1 and i not in g3]
UJ = [0] + g1[::2] + g2[::2] + g2[1::2] + g1[1::2]; H1 = len(g1[::2]); H2 = H1 + len(g2[::2]); H3 = H2 + len(g2[1::2]); H4 = len(UJ) - 1
NEGY = [H4]
for q in range(4): UJ += g3[q::4]; NEGY.append(len(UJ) - 1)
RE = np.zeros(len(T), int); RE[UJ] = np.arange(len(T)); T = [T[i] for i in UJ]; P = RE[P]; FT = RE[FT]
B = P.copy()
# fal: teglak ritkas pontmintaval, ahol nincs mas es van fal-tabla
for r in range(20):
    for c in range(40):
        if not FT[r, c]: continue
        for yy in range(8):
            for xx in range(4):
                Yp, Xp = r * 8 + yy, c * 4 + xx
                if B[Yp, Xp]: continue
                if (P[max(Yp - 2, 0):Yp + 3, max(Xp - 1, 0):Xp + 2] > 0).any(): continue
                so = Yp // 8; o = (Xp + 4 * (so % 2)) % 8; tegla = (Xp + 4 * (so % 2)) // 8 * 7 + so * 13
                if yy == 7 or o == 7: continue
                f = (tegla * 37 >> 2) % 5
                if yy == 0 and o < 6 or o == 0 or ((Xp + Yp) % 2 == 0 and f > 1) or ((Xp + 2 * Yp) % 4 == 0): B[Yp, Xp] = FT[r, c]
# padlo: tavlati marvanylapok, bennuk a rozsa es az oldalablakok nyugodt tukorkepe (4:1 osszenyomva). A vilagos lapok tisztan, a sotetek pontmintaval tukroznek
FUGA = [0, 4, 10, 18, 28, 41]
for k in range(40):
    y0 = 162 - 4 * k - 2; s_ = max(i for i in range(5) if FUGA[i] <= k)
    for xx in range(W):
        u = (xx - 79.5) / (k + 26) * 26 / 13 + 100.5; lap = (int(u) + s_) % 2      # lapszelesseg a tavolabbi szelen 13 (mc) keppont
        fuga = k == FUGA[s_] and k or (u % 1) * 13 * (k + 26) / 26 < 1
        if fuga: continue
        q = P[max(y0, 0):y0 + 4, max(xx - 1, 0):xx + 2]; q = q[q > 0]
        if len(q) > 3 and (lap or (k + xx) % 2 == 0): B[160 + k, xx] = np.bincount(q).argmax()
        elif lap and len(q) <= 3 and (k + 2 * (xx % 2)) % 4 == 0:
            f = FT[19 - k // 8, xx // 4]
            if f: B[160 + k, xx] = f
# cellankent legfeljebb 3 tabla: a ritkabbak feketek (vagy a legnagyobbhoz csatolva, ha ko)
bm = bytearray(); CT = np.zeros((1000, 3), int); elv = 0
for r in range(25):
    for c in range(40):
        q = B[r * 8:r * 8 + 8, c * 4:c * 4 + 4]; n = np.bincount(q.ravel(), minlength=len(T)); n[0] = 0; o = [i for i in np.argsort(-n, kind='stable')[:3] if n[i] > (1 if r < 20 else 2)]
        elv += n.sum() - n[o].sum()
        if r >= 20 and o: q = np.where((q > 0) & ~np.isin(q, o), o[0], q)      # a marvanyon ne legyenek fekete lyukak
        if len(o) == 1 and FAL == T[o[0]]['szin']: s = [0, 0, o[0]]      # fal: csak a szinmemoria
        else: s = (o + [0, 0, 0])[:3]
        CT[r * 40 + c] = s
        for yy in range(8):
            b = 0
            for xx in range(4): t = q[yy, xx]; b = b << 2 | (s.index(t) + 1 if t and t in s else 0)
            bm.append(b)
open('build/kep.bin', 'wb').write(bm)
NT = len(T); print('tabla', NT, 'elveszett keppont', elv, 'cellak: rozsa+oldal', sum(1 for i in range(800) if CT[i, 0]), 'fal', sum(1 for i in range(800) if CT[i, 2] and not CT[i, 0]), 'padlo', sum(1 for i in range(800, 1000) if CT[i].any())); assert NT <= 256
# szinskalak: 16 szint
SK = {KEK: '066666666EE33111', BIBOR: '066666444AAFF711', PIROS: '09999222288AA771', ZOLD: '0BBBBB555DDD7711', ARANY: '0999988777771111', FEHER: '0BBBBCCFF1111111', TEST: '09922AAAAAAAAF71',
      KO: '0BBBBBBBCCCFFF11', FAL: '000999BB88CCAFF1', EGK: '066666EEE3333111', BARNA: '0999998888888871'}   # 1-4. szint: kialudt, de meg latszo uveg
PAL = np.array([int(ch, 16) for i in range(11) for ch in SK[i]]).reshape(11, 16)
SOT = [0, 15, 9, 14, 6, 11, 6, 8, 9, 9, 2, 11, 11, 5, 6, 12]      # tukorkep: egy fokkal sotetebb

def sor(q, d): return q + '\n' + ''.join('        !byte ' + ','.join(str(int(x) & 255) for x in d[i:i + 24]) + '\n' for i in range(0, len(d), 24))
f = open('build/adat.asm', 'w')
f.write(f'NT = {NT}\nG_A = {H1}\nG_B = {H2}\nG_C = {H3}\nG_D = {H4}\n' + sor('negy', NEGY))
ANG = [round(t['a'] / (2 * math.pi) * 256) & 255 for t in T]; RAD = [min(255, round(t['r'] * 1.6)) for t in T]
f.write(sor('ang', ANG) + sor('rad', RAD) + sor('hue0', [t['szin'] for t in T]))
ET = [0] + [70 - max(0, t['r'] - 92) // 8 if t['fajta'] == 'fal' else 74 if t['fajta'] == 'ko' else 98 if t['fajta'] in ('angyal', 'szarny', 'dics') else 87 for t in T[1:]]; f.write(sor('etc', ET))
# kigyulladas sorrendje: oldalablakok alulrol; rozsa kivulrol befele, szortan, a fal a kozeli uveggel; vegul az angyal
o1 = sorted((i for i in range(1, NT) if T[i]['fajta'] == 'oldal'), key=lambda i: -T[i]['r'] if T[i]['szin'] != KO else -200)
o3 = sorted((i for i in range(1, NT) if T[i]['fajta'] in ('angyal', 'szarny', 'dics')), key=lambda i: (T[i]['fajta'] != 'dics', T[i]['fajta'] == 'szarny', T[i]['r'])); kz = lambda i: (170 - T[i]['r'] + 40 if T[i]['fajta'] == 'fal' else 90 - T[i]['r'] + 0) + rng.uniform(0, 45)
o2 = sorted((i for i in range(1, NT) if i not in o1 and i not in o3), key=kz)
f.write(sor('gyujt_a', o1 + o2 + o3 + [0])); assert T[o1[0]]['szin'] == KO; f.write(f'KO_T = {o1[0]}\nN_O1 = {len(o1)}\nN_O2 = {len(o1) + len(o2)}\n'); print('gyujtas', len(o1), len(o2), len(o3))
for q, fj in (('ro_gy', 'gyuru'), ('ro_ma', 'mag'), ('ro_cs', 'csucs'), ('ro_he', 'hegy')): f.write(sor(q, sorted((i for i in range(1, NT) if T[i]['fajta'] == fj), key=lambda i: ANG[i])))
szl = [i for i in range(1, NT) if T[i]['fajta'] in ('szarny', 'dics')]; f.write(sor('szl', szl) + f'N_SZL = {len(szl)}\n')
# hullamformak (0..48, kozep 24), szint-, szin- es sotetito tablak
c = np.cos(np.arange(256) * 2 * math.pi / 256)
f.write(sor('hu_lagy', np.round(24 + 9 * c)) + sor('hu_szin', np.round(24 + 18 * c)) + sor('hu_sug', np.round(17 + 31 * np.maximum(0, c) ** 5)))
f.write('        !align 255, 0\n' + sor('lev', [int(np.clip((i - 96) / 5.5, 0, 15)) << 4 for i in range(256)]))
p = np.zeros(256, int)
for h in range(11): p[np.arange(16) * 16 + h] = PAL[h]
f.write(sor('palh', p * 16) + sor('pall', p)); f.write(sor('sdl', SOT) + sor('sdh', [x * 16 for x in SOT]))
KG = [KEK, KEK, EGK, BIBOR, PIROS, PIROS, ARANY, FEHER, ARANY, ZOLD, EGK, EGK, KEK, BIBOR, PIROS, BIBOR]; f.write(sor('kgy', KG))
f.write('        !align 255, 0\n' + sor('cta', CT[:, 0]) + sor('ctb', CT[:, 1]) + sor('ctc', CT[:, 2])); f.close()
n = sum((6 if c else 0) + (0 if not a else 9 if b else 6) for a, b, c in CT[:800]) + sum((9 if c else 0) + (0 if not a else 15 if b else 9) for a, b, c in CT[800:]); print('kiterített kod', n)
def teszt(szint): return np.array([0] + [PAL[T[i]['szin'], int(np.clip(szint(T[i]), 0, 15))] for i in range(1, NT)])
def kepre(c):
    """c: tablak szine -> 200x160 szinindex, ahogy a C64 mutatja"""
    o = np.zeros((200, 160), np.uint8); b = np.frombuffer(bytes(bm), np.uint8).reshape(25, 40, 8)
    for r in range(25):
        for q in range(40):
            s = [0] + [int(c[t]) for t in CT[r * 40 + q]]
            if r >= 20: s = [0] + [SOT[k] for k in s[1:]]
            for yy in range(8):
                for xx in range(4): o[r * 8 + yy, q * 4 + xx] = s[b[r, q, yy] >> (6 - 2 * xx) & 3]
    return o
if __name__ == '__main__' and 'ELO' in os.environ:
    from PIL import Image
    RGB = np.array([int(c, 16) for c in '000000 ffffff 813338 75cec8 8e3c97 56ac4d 2e2c9b edf171 8e5029 553800 c46c71 4a4a4a 7b7b7b a9ff9f 706deb b2b2b2'.split()]); RGB = np.stack([RGB >> 16, RGB >> 8 & 255, RGB & 255], 1).astype(np.uint8)
    def sug(t, f): return 7 + 4 * math.cos(3 * (t['a'] - f)) - (max(0, t['r'] - 80) * .05 if t['fajta'] == 'fal' else 0)
    L = [RGB[kepre(teszt(q))].repeat(2, 1) for q in (lambda t: 7 if t['fajta'] != 'fal' else 4, lambda t: sug(t, .3))]
    Image.fromarray(np.vstack(L)).resize((960, 1200), 0).save('/tmp/e.png')
