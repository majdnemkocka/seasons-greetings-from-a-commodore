#!/usr/bin/env python3
"""Jingle Bells (J. Pierpont, 1857, kozkincs) szintipop feldolgozasban. T = a kotta negyede = 11 kocka, egy utes = 2T, egy utem = 4T.
Szolamok: 1 dallam es gyurumodulalt csengo, 2 akkordfutam es a dallam visszhangja, 3 basszus es dobok. Kimenet: build/zene_adat.asm"""
T = 11; UT = 2 * T
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1].replace('Bb', 'A#')] + 12 * int(s[-1])
def seq(t): return [(n(a), float(b)) for a, b in (w.split(':') for w in t.split())]
VERS = 'C4:1 A4:1 G4:1 F4:1 C4:3 C4:.5 C4:.5 C4:1 A4:1 G4:1 F4:1 D4:4 D4:1 Bb4:1 A4:1 G4:1 E4:4 C5:1 C5:1 Bb4:1 G4:1 A4:4 '
R1 = 'A4:1 A4:1 A4:2 A4:1 A4:1 A4:2 A4:1 C5:1 F4:1.5 G4:.5 A4:4 Bb4:1 Bb4:1 Bb4:1.5 Bb4:.5 Bb4:1 A4:1 A4:1 A4:.5 A4:.5 '
R2 = R1 + 'A4:1 G4:1 G4:1 A4:1 G4:2 C5:2 '; R3 = R1 + 'C5:1 C5:1 Bb4:1 G4:1 F4:4 '
REF = R2 + R3
BE = 'F5:2 A5:2 C6:3 A5:1 F5:2 A5:2 C6:4 Bb5:1 Bb5:1 Bb5:1 Bb5:1 Bb5:1 A5:1 A5:2 C6:1 C6:1 Bb5:1 G5:1 F5:3 '      # felvezetes csengon
KI = 'C5:2 C5:2 Bb4:2 G4:2 F4:8 F5:2 C5:2 A4:2 C5:2 F4:8 '
A_BE = 'F F F F Bb F C F'.split(); A_V = 'F F F Bb Bb C C F'.split(); A_R = 'F F F F Bb F G C F F F F Bb F C F'.split(); A_KI = 'F C F F F Bb F F'.split()
QUAL = {'F': 'maj', 'Bb': 'maj', 'C': 'dom', 'G': 'dom'}
root = lambda c: NOTE[c.replace('Bb', 'A#')]
near = lambda pc, lo: lo + (pc - lo) % 12
A = lambda k: 128 + k
def arp(*st): return [(0x41, s) for s in st] + [('L', 0)]
def pad(*st): return [(0x41, s) for s in st for _ in range(4)] + [('L', 0)]
INST = {
  'LEAD':  dict(ad=0x08, sr=0xA9, pw=0x400, pws=14, vib=12, wt=[(0x21, 12), (0x41, 0), ('L', 1)]),
  'LEAD2': dict(ad=0x07, sr=0xB8, pw=0x300, pws=22, vib=14, wt=[(0x21, 12), (0x21, 12), (0x41, 0), (0x41, 0), (0x21, 0), (0x21, 0), ('L', 2)]),
  'BELL':  dict(ad=0x0A, sr=0x0A, pw=0x800, pws=0, vib=20, wt=[(0x15, 24), (0x15, 12), (0x11, 12), (0x15, 0), (0x11, 0), ('L', 4)]),
  'ECHO':  dict(ad=0x00, sr=0x36, pw=0x500, pws=12, vib=250, wt=[(0x41, 0), ('L', 0)]),
  'maj':   dict(ad=0x07, sr=0x48, pw=0x280, pws=16, vib=250, wt=arp(0, 4, 7, 12)),
  'dom':   dict(ad=0x07, sr=0x48, pw=0x280, pws=16, vib=250, wt=arp(0, 4, 7, 10)),
  'Pmaj':  dict(ad=0x9C, sr=0x8C, pw=0x500, pws=6, vib=250, wt=pad(0, 4, 7)),
  'Pdom':  dict(ad=0x9C, sr=0x8C, pw=0x500, pws=6, vib=250, wt=pad(0, 4, 10)),
  'BASS':  dict(ad=0x08, sr=0x86, pw=0x800, pws=10, vib=250, wt=[(0x41, 0), ('L', 0)]),
  'SAWB':  dict(ad=0x07, sr=0x75, pw=0x800, pws=10, vib=250, wt=[(0x21, 0), (0x41, 0), ('L', 1)]),
  'KICK':  dict(ad=0x08, sr=0x86, pw=0x800, pws=6, vib=250, wt=[(0x81, A(72)), (0x41, A(33)), (0x41, A(26)), (0x41, A(20)), (0x41, A(15)), (0x41, 0), ('L', 5)]),
  'SNARE': dict(ad=0x08, sr=0x07, pw=0x800, pws=0, vib=250, wt=[(0x81, A(68)), (0x41, A(40)), (0x41, A(35)), (0x81, A(62)), (0x80, A(66)), ('L', 4)]),
  'CSORGO': dict(ad=0x04, sr=0x04, pw=0x800, pws=0, vib=250, wt=[(0x81, A(94)), (0x81, A(90)), (0x80, A(95)), ('L', 2)]),
  'CSEND': dict(ad=0x00, sr=0x00, pw=0x800, pws=0, vib=250, wt=[(0x40, 0), ('L', 0)]),
}
IDX = {k: i for i, k in enumerate(INST)}
hossz = lambda l, pos: round((pos + l) * T + 1e-6) - round(pos * T + 1e-6)
def lead(t, inst, tr=0):
    o, p = [], 0.
    for a, l in seq(t): o.append((IDX[inst], a + tr, hossz(l, p))); p += l
    return o
def hang(t, p):                                          # melyik hang szol a p-edik T-ben
    q = 0.
    for a, l in seq(t):
        if p < q + l: return a
        q += l
def akkord(ch, mel, tr, tomor):
    ev = []
    for i, c in enumerate(ch):
        k = near(root(c), n('F3')); q = IDX[QUAL[c]]
        for b in range(2):
            p = i * 4 + b * 2
            e = (IDX['ECHO'], hang(mel, max(0, p - 1.5)) + tr, T)
            ev += [(q, k, T // 2 + 1), (IDX['ECHO'], e[1], T // 2), (q, k + (12 if b else 0), T)] if tomor else [e, (q, k, T)]
    return ev
def ritmus(ch, tomor):
    ev = []
    for i, c in enumerate(ch):
        r = near(root(c), n('F1')); f = r + 7; B = 'SAWB' if tomor else 'BASS'
        ev += [('KICK', r, T), (B, r + 12, T), ('SNARE', r, T)]
        ev += [(B, r + 12, 6), (B, f, 5)] if i % 4 != 3 else [('SNARE', r, 6), ('SNARE', r, 5)]
    return [(IDX[a], k, d) for a, k, d in ev]
def pads(ch): return [(IDX['P' + QUAL[c]], near(root(c), n('F3')), 4 * T) for c in ch]
cs = [('CSORGO', 60, T), ('CSORGO', 60, 6), ('CSORGO', 60, 5)]
be3 = [(IDX[a], k, d) for i in range(8) for a, k, d in ((cs + cs) if i < 4 else [('BASS', near(root(A_BE[i]), n('F1')), T)] + cs[1:] + [('BASS', near(root(A_BE[i]), n('F1')) + 12, T)] + ([('SNARE', 40, 6), ('SNARE', 40, 5)] if i == 7 else cs[1:]))]
ki3 = [(IDX['BASS'], near(root(c), n('F1')), 4 * T) for c in A_KI]
V = [[(IDX['CSEND'], 60, T)] + lead(BE, 'BELL', -12) + lead(VERS, 'LEAD') + lead(REF, 'LEAD') + lead(REF, 'LEAD2', 12) + lead(KI, 'BELL', 12),
     pads(A_BE) + akkord(A_V, VERS, 0, False) + akkord(A_R, REF, 12, False) + akkord(A_R, REF, 0, True) + pads(A_KI),
     be3 + ritmus(A_V, False) + ritmus(A_R, False) + ritmus(A_R, True) + ki3]
H = [sum(e[2] for e in v) for v in V]; assert set(H) == {112 * UT}, (H, 112 * UT)
import math
cut, mask = [], []
for b in range(113):
    if b < 16:    cut.append(20 + 5 * b); mask.append(0xb6)                       # nyilo szuro
    elif b < 32:  cut.append(70 + round(12 * math.sin(b * .8))); mask.append(0x96)
    elif b < 64:  cut.append(85 + round(30 * math.sin((b - 32) * math.pi / 16 - 1))); mask.append(0x92)
    elif b < 96:  cut.append(60 + 25 * (b % 4) + (b - 64)); mask.append(0xd2)     # utemenkent felfuto szuro
    else:         cut.append(max(14, 90 - 6 * (b - 96))); mask.append(0xa7)
# --- A hangszerek es a szolamok a kozos, ujabb lejatszon (zene/zene2.asm): kotott dallam, hangonkent nyilo szuro a refren akkordjain
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'zene')); import zlib2; from zlib2 import I, D
NEV = list(INST); Vn = [[(NEV[a], k, d) for a, k, d in v] for v in V]
d = zlib2.atvesz(Vn, INST, UT, 112, cut, mask, {'LEAD': ('LEAD', 'LEADK'), 'LEAD2': ('SZUP', 'SZUPL')})
d.inst.update({
  'LEAD': I(0x08, 0xA9, [(0x21, 12), (0x41, 0), (0x41, 0)], 1, 0x44, 0x18, 'vib'), 'LEADK': I(0x08, 0xA9, [(0x41, -1), (0x41, 0)], 1, 0x44, 0x18, 'vib', leg=1),
  'SZUP': I(0x08, 0xCA, [(0x81, D(88)), (0x21, 0), (0x21, -12), (0x21, 0), (0x21, -12)], 3, 0x88, 0, 'szuper'), 'SZUPL': I(0x08, 0xCA, [(0x21, -1), (0x21, 0), (0x21, -12), (0x21, 0)], 2, 0x88, 0, 'szuper', leg=1),
  'maj': I(0x07, 0x68, [(0x21, 12), (0x21, 0), (0x21, 4), (0x21, 7), (0x41, 12)], 1, 0x66, 0x20, 'szuper2', flt=110), 'dom': I(0x07, 0x68, [(0x21, 12), (0x21, 0), (0x21, 4), (0x21, 10), (0x41, 12)], 1, 0x66, 0x20, 'szuper2', flt=110),
  'KICK': I(0x08, 0xD7, [(0x81, D(66)), (0x41, D(45)), (0x41, D(37)), (0x11, D(30)), (0x11, D(25)), (0x41, 0)], 5, 0x55, 0x10, duck=40),
  'SNARE': I(0x08, 0xD8, [(0x81, D(78)), (0x41, D(50)), (0x41, D(45)), (0x81, D(74)), (0x81, D(80)), (0x80, D(76)), (0x80, D(82))], 5, duck=20),
  'SAWB': I(0x07, 0x95, [(0x81, D(92)), (0x21, 0), (0x41, 0)], 1, 0x55, 0x20),
})
import stilus
if __name__ == '__main__' and stilus.melyik('fa') == 'S': stilus.keszit('fa')                 # zene/suprem.py; az itteni a korabbi, 3-4. kiadas
elif __name__ == '__main__':
    d.cut[32:97] = [min(200, x * 3 // 4) for x in d.cut[32:97]]                       # az akkordok burkoloja nyit, az alapszint lejjebb
    d.adat('build/zene_adat.asm'); print('zene:', H[0], 'kocka,', d.hang, 'hang')
