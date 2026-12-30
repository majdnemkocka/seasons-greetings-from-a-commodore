#!/usr/bin/env python3
"""Angels We Have Heard on High (Gloria, francia hagyomanyos, kozkincs), F-dur. Negyed = 22 kocka, 30 utem = 2640 kocka.
2 utem orgonapont, 8 versszak (orgona), 12 refren (trance, nyilo szuro), 6 refren G-durban, 2 zaras. Szolamok: 1 dallam; 2 akkordok; 3 pedal, labdob es basszus."""
import math
N = 22
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1]] + 12 * int(s[-1])
def seq(t): return [(n(a), float(b)) for a, b in (w.split(':') for w in t.split())]
V = 'A4:1 A4:1 A4:1 C5:1 C5:1.5 A#4:.5 A4:2 A4:1 G4:1 A4:1 C5:1 A4:1.5 G4:.5 F4:2 '
G = 'C5:2 D5:.5 C5:.5 A#4:.5 A4:.5 A#4:2 C5:.5 A#4:.5 A4:.5 G4:.5 A4:2 A#4:.5 A4:.5 G4:.5 F4:.5 G4:1.5 C4:.5 C4:2 F4:1 G4:1 A4:1 A#4:1 '
G1, G2 = G + 'A4:2 G4:2 ', G + 'A4:1.5 G4:.5 F4:2 '
AK_V = 'F F C F F F C F'.split() * 2; AK_G = 'F Dm Gm C F A# C C F A# F C'.split(); AK_G2 = AK_G[:10] + ['C', 'F']      # fel utemenkent
HANG = {'C': (0, 4, 7), 'F': (5, 9, 12), 'Dm': (2, 5, 9), 'Gm': (7, 10, 14), 'A#': (10, 14, 17)}
A = lambda k: 128 + k
def arp(*st): return [(0x41, s) for s in st for _ in range(2)] + [('L', 0)]
INST = {
  'ORGONA': dict(ad=0x29, sr=0x68, pw=0x600, pws=6, vib=250, det=0, wt=[(0x41, 12), (0x41, 0), (0x41, 12), (0x41, 0), ('L', 0)]),
  'MIXT':   dict(ad=0x5A, sr=0x69, pw=0x500, pws=9, vib=250, det=0, wt=[(0x41, 0), (0x41, 4), (0x41, 7), ('L', 0)]),
  'MIXTM':  dict(ad=0x5A, sr=0x69, pw=0x500, pws=9, vib=250, det=0, wt=[(0x41, 0), (0x41, 3), (0x41, 7), ('L', 0)]),
  'PEDAL':  dict(ad=0x5B, sr=0x8B, pw=0x800, pws=11, vib=250, det=0, wt=[(0x41, 0), (0x41, 0), (0x11, 12), ('L', 0)]),
  'SZUPER': dict(ad=0x08, sr=0xF9, pw=0x800, pws=0, vib=251, det=0, wt=[(0x21, 12), (0x21, 0), ('L', 1)]),
  'KAPU':   dict(ad=0x08, sr=0xA6, pw=0x800, pws=0, vib=250, det=0, wt=[(0x21, 0), (0x21, 4), (0x21, 7), (0x21, 12), ('L', 0)]),
  'KAPUM':  dict(ad=0x08, sr=0xA6, pw=0x800, pws=0, vib=250, det=0, wt=[(0x21, 0), (0x21, 3), (0x21, 7), (0x21, 12), ('L', 0)]),
  'LAB':    dict(ad=0x09, sr=0x98, pw=0x700, pws=30, vib=250, det=0, wt=[(0x81, A(60)), (0x11, A(38)), (0x11, A(30)), (0x11, A(26)), (0x11, A(22)), (0x10, A(18)), ('L', 5)]),
  'BASSZ':  dict(ad=0x09, sr=0x98, pw=0x700, pws=30, vib=250, det=0, wt=[(0x81, A(94)), (0x21, 0), (0x41, 0), ('L', 2)]),
  'PERGO':  dict(ad=0x07, sr=0x07, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, A(70)), (0x41, A(40)), (0x81, A(66)), (0x80, A(74)), ('L', 3)]),
  'HARANG': dict(ad=0x09, sr=0x0B, pw=0x800, pws=0, vib=250, det=0, wt=[(0x15, 24), (0x15, 24), (0x15, 12), ('L', 2)]),
  'CSEND':  dict(ad=0x00, sr=0x00, pw=0x800, pws=0, vib=250, det=0, wt=[(0x40, 0), ('L', 0)]),
}
IDX = {k: i for i, k in enumerate(INST)}
def lead(t, inst, tr=0): return [(inst, a + tr, int(l * N)) for a, l in seq(t)]
H = N // 2
def moll(c): return c.endswith('m')
def mixt(ak, tr=0, okt=36): return [('MIXTM' if moll(c) else 'MIXT', okt + HANG[c][0] + tr, 2 * N) for c in ak]
def pedal(ak): return [('PEDAL', 24 + (HANG[c][0] if HANG[c][0] < 6 else HANG[c][0] - 12), 2 * N) for c in ak]
def kapu(ak, tr=0):                                       # szaggatott akkordok: a labdob mellett a nyolcadok hatso fele
    o = []
    for c in ak:
        q = 'KAPUM' if moll(c) else 'KAPU'; h = 48 + HANG[c][0] + tr - (12 if HANG[c][0] > 6 else 0)
        o += [('CSEND', 60, 5), (q, h, 6), (q, h, H), ('CSEND', 60, 5), (q, h, 6), (q, h, 5), (q, h, 6)]
    return o
def also(ak, tr=0, perg=False):
    o = []
    for i, c in enumerate(ak):
        b = 24 + (HANG[c][0] if HANG[c][0] < 6 else HANG[c][0] - 12) + tr
        for j in range(2):
            o += [('LAB', 30, H), ('BASSZ', b + 12 * j, H)]
        if perg and i == len(ak) - 1: o[-4:] = [('PERGO', 40, H)] * 2 + [('PERGO', 40, 5), ('PERGO', 40, 6)] * 2
    return o
v1 = [('CSEND', 60, 4 * N), ('ORGONA', n('F4'), 2 * N), ('ORGONA', n('C5'), 2 * N)]
v2 = [('CSEND', 60, 2 * N), ('MIXT', n('F2'), 6 * N)]; v3 = [('PEDAL', n('F1'), 8 * N)]
v1 += lead(V + V, 'ORGONA'); v2 += mixt(AK_V); v3 += pedal(AK_V[:12]) + also(AK_V[12:], 0, True)
v1 += lead(G1 + G2, 'SZUPER'); v2 += kapu(AK_G + AK_G2); v3 += also(AK_G) + also(AK_G2, 0, True)
v1 += lead(G2, 'SZUPER', 2); v2 += kapu(AK_G2, 2); v3 += also(AK_G2, 2)
v1 += [('HARANG', n(x), N) for x in 'G4 B4 D5 G5 D5 B4'.split()] + [('ORGONA', n('G4'), 2 * N)]
v2 += [('MIXT', n('G3'), 8 * N)]; v3 += [('PEDAL', n('G1'), 8 * N)]
V = [v1, v2, v3]; HS = [sum(e[2] for e in v) for v in V]; UT = 120
assert set(HS) == {UT * N}, (HS, UT * N)
cut, mask = [], []
for b in range(UT + 1):
    if b < 8:     cut.append(10 + 3 * b); mask.append(0x47)
    elif b < 40:  cut.append(34 + b); mask.append(0x43)
    elif b < 104: cut.append(60 + round(2 * (b - 40)) + round(12 * math.sin((b - 40) * math.pi / 4))); mask.append(0x93 if b < 64 else 0x82)
    elif b < 112: cut.append(190); mask.append(0x82)
    else:         cut.append(max(20, 190 - 20 * (b - 112))); mask.append(0x47)
# --- a kozos, ujabb lejatszon (zene/zene2.asm): a refrenben kotott dallam es akkordonkent nyilo szuro, az orgona valtozatlan
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'zene')); import zlib2; from zlib2 import I, D
d = zlib2.atvesz(V, INST, N, UT, cut, mask, {'SZUPER': ('SZUPER', 'SZUPK')})
d.inst.update({
  'SZUPER': I(0x08, 0xE9, [(0x81, D(88)), (0x21, 12), (0x21, 0), (0x21, 12), (0x21, 0)], 3, 0x88, 0, 'szuper'), 'SZUPK': I(0x08, 0xE9, [(0x21, -1), (0x21, 0), (0x21, 12), (0x21, 0)], 2, 0x88, 0, 'szuper', leg=1),
  'KAPU': I(0x07, 0xB6, [(0x21, 12), (0x21, 0), (0x21, 4), (0x21, 7), (0x41, 12)], 1, 0x66, 0x20, 'szuper2', flt=110), 'KAPUM': I(0x07, 0xB6, [(0x21, 12), (0x21, 0), (0x21, 3), (0x21, 7), (0x41, 12)], 1, 0x66, 0x20, 'szuper2', flt=110),
  'LAB': I(0x08, 0xE7, [(0x81, D(66)), (0x41, D(47)), (0x41, D(39)), (0x11, D(33)), (0x11, D(28)), (0x11, D(24)), (0x10, D(20))], 6, duck=48),
  'PERGO': I(0x08, 0xD8, [(0x81, D(78)), (0x41, D(50)), (0x41, D(45)), (0x81, D(74)), (0x81, D(80)), (0x80, D(76)), (0x80, D(82))], 5, duck=20),
  'BASSZ': I(0x07, 0xC6, [(0x81, D(93)), (0x21, 12), (0x21, 0), (0x41, 0)], 2, 0x55, 0x20),
})
for b in range(40, 112): d.cut[b] = d.cut[b] * 3 // 5
if __name__ == '__main__':
    d.adat('build/zene_adat.asm'); print('zene:', HS[0], 'kocka,', d.hang, 'hang')
