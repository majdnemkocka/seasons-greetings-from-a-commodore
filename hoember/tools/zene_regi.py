#!/usr/bin/env python3
"""Deck the Halls (Nos Galan, walesi hagyomanyos, kozkincs), F-dur, electro swing. Negyed = 20 kocka, a nyolcadpar 13 + 7. 32 utem = 2560 kocka.
0-3 regi gramofon; 4-7 hogolyozas (pizzicato, setalo basszus); 8-9 szunet: leeso kalap, ebredes; 10-25 tanc (AABA); 26-29 A G-durban; 30-31 zaras, hogolyo.
Szolamok: 1 dallam; 2 akkordok es pergo; 3 labdob es basszus."""
import os, math
N = 20; SW = 13
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1]] + 12 * int(s[-1])
def seq(t): return [(n(a), float(b)) for a, b in (w.split(':') for w in t.split())]
A12 = 'C5:1.5 A#4:.5 A4:1 G4:1 F4:1 G4:1 A4:1 F4:1 '
AS = A12 + 'G4:.5 A4:.5 A#4:.5 G4:.5 A4:1.5 G4:.5 F4:1 E4:1 F4:2 '
BS = 'G4:1.5 A4:.5 A#4:1 G4:1 A4:1.5 A#4:.5 C5:1 G4:1 A4:.5 B4:.5 C5:1 D5:.5 E5:.5 F5:1 E5:1 D5:1 C5:2 '
AV = A12 + 'D5:.5 D5:.5 D5:.5 D5:.5 C5:1.5 A#4:.5 A4:1 G4:1 F4:2 '
AK_A = 'F F F F C7 F C7 F'.split(); AK_B = 'C7 C7 F C F C G7 C'.split(); AK_V = 'F F F F A# F C7 F'.split()      # fel utemenkent
HANG = {'C': (0, 4, 7), 'C7': (0, 4, 10), 'F': (5, 9, 12), 'G7': (7, 11, 17), 'A#': (10, 14, 17)}
D = lambda k: 128 + k
def fut(*st): return [(0x41, s) for s in st for _ in range(2)] + [('L', 0)]
INST = {
  'GRAM':   dict(ad=0x09, sr=0x89, pw=0x300, pws=4, vib=8, det=0, wt=[(0x41, 0), ('L', 0)]),
  'PIZZ':   dict(ad=0x08, sr=0x26, pw=0x400, pws=16, vib=250, det=0, wt=[(0x41, 12), (0x41, 0), (0x11, 0), ('L', 2)]),
  'TROMB':  dict(ad=0x18, sr=0xD7, pw=0x500, pws=20, vib=9, det=0, wt=[(0x81, D(76)), (0x21, 12), (0x41, 0), ('L', 2)]),
  'KURT':   dict(ad=0x08, sr=0xF8, pw=0x800, pws=0, vib=251, det=0, wt=[(0x21, 12), (0x21, 0), ('L', 1)]),
  'ZONG':   dict(ad=0x07, sr=0x05, pw=0x700, pws=20, vib=250, det=0, wt=fut(0, 4, 7)),
  'ZONG7':  dict(ad=0x07, sr=0x05, pw=0x700, pws=20, vib=250, det=0, wt=fut(0, 4, 10)),
  'SZTAB':  dict(ad=0x07, sr=0xA7, pw=0x700, pws=30, vib=250, det=0, wt=[(0x21, 12)] + fut(0, 4, 7)[:-1] + [('L', 1)]),
  'SZTAB7': dict(ad=0x07, sr=0xA7, pw=0x700, pws=30, vib=250, det=0, wt=[(0x21, 12)] + fut(0, 4, 10)[:-1] + [('L', 1)]),
  'PERGO':  dict(ad=0x07, sr=0x07, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, D(70)), (0x41, D(42)), (0x81, D(66)), (0x80, D(76)), ('L', 3)]),
  'CIN':    dict(ad=0x02, sr=0x02, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, D(92)), (0x80, D(94)), ('L', 1)]),
  'PUFF':   dict(ad=0x06, sr=0x06, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, D(76)), (0x81, D(64)), (0x81, D(58)), (0x80, D(54)), ('L', 3)]),
  'LAB':    dict(ad=0x09, sr=0xB8, pw=0x700, pws=30, vib=250, det=0, wt=[(0x81, D(60)), (0x11, D(38)), (0x11, D(30)), (0x11, D(26)), (0x11, D(22)), (0x10, D(18)), ('L', 5)]),
  'BASSZ':  dict(ad=0x08, sr=0xB8, pw=0x600, pws=40, vib=250, det=0, wt=[(0x21, 12), (0x41, 0), ('L', 1)]),
  'SETAL':  dict(ad=0x08, sr=0x66, pw=0x800, pws=10, vib=250, det=0, wt=[(0x41, 0), (0x11, 0), ('L', 1)]),
  'KARC':   dict(ad=0x00, sr=0x02, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, D(95)), (0x80, D(88)), ('L', 1)]),
  'SIP':    dict(ad=0x46, sr=0xA9, pw=0x800, pws=0, vib=250, det=0, wt=[(0x11, k) for k in range(24, 0, -1) for _ in range(2)] + [(0x10, 0), ('L', 48)]),
  'HARANG': dict(ad=0x09, sr=0x0B, pw=0x800, pws=0, vib=250, det=0, wt=[(0x15, 24), (0x15, 24), (0x15, 12), ('L', 2)]),
  'CSEND':  dict(ad=0x00, sr=0x00, pw=0x800, pws=0, vib=250, det=0, wt=[(0x40, 0), ('L', 0)]),
}
IDX = {k: i for i, k in enumerate(INST)}
t_ = lambda b: int(b) * N + (SW if b % 1 else 0)                           # a swing: a masodik nyolcad kesik
def szol(t, inst, tr=0):
    o, p = [], 0.
    for a, l in seq(t): o.append((inst, a + tr, t_(p + l) - t_(p))); p += l
    return o
def zong(ak, tr=0, hu='ZONG', pergo=False, kesz=False):
    o = []
    for i, c in enumerate(ak):
        q = hu + ('7' if c.endswith('7') else ''); h = 48 + HANG[c][0] + tr - (12 if HANG[c][0] > 6 else 0)
        for b in (0, 1): o += [(('PERGO', 40) if pergo and b else ('CIN', 60) if pergo else ('CSEND', 60)) + (SW,), (q, h, N - SW)]
        if kesz and i == len(ak) - 1: o[-4:] = [('PERGO', 40, SW), ('PERGO', 40, 7), ('PERGO', 40, 7), ('PERGO', 40, 6), ('PERGO', 40, 7)]
    return o
def bassz(ak, tr=0, dob=True):
    o = []
    for i, c in enumerate(ak):
        a = 24 + (HANG[c][0] if HANG[c][0] < 8 else HANG[c][0] - 12) + tr; k = [a, a + 7 if a < 28 else a - 5]
        for b in (0, 1): o += [('LAB', 30, SW), ('BASSZ', k[b] if b else a + 12, N - SW)] if dob else [('SETAL', k[b] + 12, N)]
    return o
def karc(nb, r=__import__('random').Random(4)):
    o, m = [], nb * N
    while m: k = min(m, r.choice((4, 5, 7, 9, 12, 16))); k = m if m - k < 4 else k; o.append(('KARC' if r.random() < .7 else 'CSEND', 60, k)); m -= k
    return o
v1 = szol(AS, 'GRAM'); v2 = zong(AK_A); v3 = karc(16)
v1 += szol(AS, 'PIZZ', 12); z = zong(AK_A)
for b in (23, 26, 29): z[(b - 16) * 2] = ('PUFF', 40, SW)                    # a hogolyo becsapodasa
v2 += z; v3 += bassz(AK_A, 0, False)
v1 += [('SIP', n('C5'), 2 * N), ('CSEND', 60, 2 * N), ('HARANG', n('C5'), 5), ('HARANG', n('F5'), 5), ('HARANG', n('A5'), 10), ('CSEND', 60, 2 * N), ('KURT', n('C4'), N)]
v2 += [('CSEND', 60, 4 * N)] + [('CSEND', 60, 2 * N)] + [('PERGO', 40, k) for k in (SW, 7, 7, 6, 7)]
v3 += [('CSEND', 60, 2 * N), ('LAB', 26, N), ('CSEND', 60, 3 * N), ('LAB', 30, N), ('LAB', 30, N)]
v1 += szol(AS, 'TROMB') + szol(AS, 'KURT') + szol(BS, 'TROMB') + szol(AV, 'KURT')
v2 += zong(AK_A, 0, 'SZTAB', True) + zong(AK_A, 0, 'SZTAB', True, True) + zong(AK_B, 0, 'SZTAB', True, True) + zong(AK_V, 0, 'SZTAB', True, True)
v3 += bassz(AK_A) * 2 + bassz(AK_B) + bassz(AK_V)
v1 += szol(AS, 'KURT', 2); v2 += zong(AK_A, 2, 'SZTAB', True, True); v3 += bassz(AK_A, 2)
v1 += [('TROMB', n('G5'), SW), ('TROMB', n('D5'), 7), ('TROMB', n('B4'), SW), ('TROMB', n('D5'), 7), ('KURT', n('G5'), 2 * N), ('SIP', n('G4'), 28), ('CSEND', 60, 4 * N - 28)]
v2 += [('SZTAB', n('G4'), SW), ('SZTAB', n('G4'), 7), ('PERGO', 40, SW), ('PERGO', 40, 7), ('SZTAB', n('G4'), 2 * N), ('CSEND', 60, 28), ('PERGO', 40, 4 * N - 28)]
v3 += [('LAB', 30, SW), ('BASSZ', n('G2'), 7), ('LAB', 30, SW), ('BASSZ', n('D2'), 7), ('LAB', 30, SW), ('BASSZ', n('G1'), 2 * N - SW), ('CSEND', 60, 28), ('LAB', 26, 4 * N - 28)]
V = [v1, v2, v3]; HS = [sum(e[2] for e in v) for v in V]; UT = 128
assert set(HS) == {UT * N}, (HS, UT * N)
cut, mask, mod = [], [], []                                                 # szuro: savatereszto gramofon, majd nyilo aluatereszto
for b in range(UT + 1):
    if b < 16:    cut.append(78 + 5 * (b & 1)); mask.append(0xB3); mod.append(0x20)
    elif b < 32:  cut.append(50 + b); mask.append(0x63); mod.append(0x10)
    elif b < 40:  cut.append(110); mask.append(0x42); mod.append(0x10)
    elif b < 120: cut.append(70 + (b - 40) + (40 if b & 1 else 0)); mask.append(0x72 if b < 56 else 0x92); mod.append(0x10)
    else:         cut.append(120); mask.append(0x42); mod.append(0x10)
def asm(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
if __name__ == '__main__':
  with open('build/zene_adat.asm', 'w') as f:
    fr = [min(65535, round(440 * 2 ** ((i - 57) / 12) * 16777216 / (1022727 if os.environ.get("NTSC") == "1" else 985248))) for i in range(96)]
    f.write(asm('freq_lo', [x & 255 for x in fr]) + asm('freq_hi', [x >> 8 for x in fr]))
    wv, wn, st = [], [], []
    for i in INST.values():
        b = len(wv); st.append(b)
        for w, k in i['wt']: wv.append(255 if w == 'L' else w); wn.append(b + k if w == 'L' else k)
    assert len(wv) < 256
    f.write(asm('wt_wave', wv) + asm('wt_note', wn) + asm('i_wt', st))
    for lab, fn in (('i_ad', lambda i: i['ad']), ('i_sr', lambda i: i['sr']), ('i_pwl', lambda i: i['pw'] & 255), ('i_pwh', lambda i: i['pw'] >> 8), ('i_pws', lambda i: i['pws']), ('i_vib', lambda i: i['vib']), ('i_det', lambda i: i['det'])):
        f.write(asm(lab, [fn(i) for i in INST.values()]))
    f.write(f"I_CSEND = {IDX['CSEND']}\n")
    f.write(f"KICK = {IDX['LAB']}\nUTEM = {N}\nUTESEK = {UT}\n" + asm('flt_cut', cut) + asm('flt_res', [m & 0xf0 | m & 7 for m in mask]) + asm('flt_mod', mod))
    # szolamok: ismetlodo 4 utemes blokkok miatt a dali jol tomoriti
    for v in range(3): f.write(asm(f'track{v}', [x for a, k, d in V[v] for x in (IDX[a], k, d)]) + '        !byte 255\n')
    f.write(asm('csend', [IDX['CSEND'], 60, 200, 255]))
  print('zene:', HS[0], 'kocka,', sum(map(len, V)), 'hang')
