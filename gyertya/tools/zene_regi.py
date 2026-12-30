#!/usr/bin/env python3
"""Csendes ej (F. X. Gruber, 1818, kozkincs), B-dur, 3/4. 1 utes = negyed = 32 kocka. 2 utem bevezeto, 24 utem dallam, 3 utem zaras.
Szolamok: 1 dallam; 2 gitarszeru felbontas, a masodik reszben a dallam elhangolt visszhangjaval; 3 basszus es a lang sercegese, a vegen tavoli csengo."""
import math
N = 32
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1].replace('Bb', 'A#').replace('Eb', 'D#').replace('Ab', 'G#')] + 12 * int(s[-1])
def seq(t): return [(n(a), float(b)) for a, b in (w.split(':') for w in t.split())]
A1 = 'F4:1.5 G4:.5 F4:1 D4:3 F4:1.5 G4:.5 F4:1 D4:3 C5:2 C5:1 A4:3 Bb4:2 Bb4:1 F4:3 '
A2 = 'G4:2 G4:1 Bb4:1.5 A4:.5 G4:1 F4:1.5 G4:.5 F4:1 D4:3 '
A3 = 'C5:2 C5:1 Eb5:1.5 C5:.5 A4:1 Bb4:3 D5:3 Bb4:1 F4:1 D4:1 F4:1.5 Eb4:.5 C4:1 Bb3:6 '
CH = 'Bb Bb Bb Bb F7 F7 Bb Bb Eb Eb Bb Bb Eb Eb Bb Bb F7 F7 Bb Gm Bb F7 Bb Bb'.split()
FELB = {'Bb': 'Bb2 F3 Bb3 D4 Bb3 F3', 'F7': 'C3 F3 A3 Eb4 A3 F3', 'Eb': 'Bb2 G3 Bb3 Eb4 Bb3 G3', 'Gm': 'D3 G3 Bb3 D4 Bb3 G3',
        'Bb+': 'Bb2 F3 A3 D4 A3 F3', 'Eb+': 'Bb2 G3 C4 Eb4 C4 G3', 'Gm+': 'D3 F3 Bb3 D4 Bb3 F3'}               # lagyabb szeptim- es szextakkordok, ahol a dallam engedi
BAS = {'Bb': 'Bb1', 'F7': 'F1', 'Eb': 'Eb2', 'Gm': 'G1'}
A = lambda k: 128 + k
def pad(*st): return [(0x41, s) for s in st for _ in range(3)] + [('L', 0)]
INST = {
  'FUVOLA': dict(ad=0x5A, sr=0xA9, pw=0x300, pws=18, vib=22, det=0, wt=[(0x41, 0), ('L', 0)]),          # lagyan induló, lebego impulzus
  'DUR':    dict(ad=0x3A, sr=0xB9, pw=0x600, pws=30, vib=20, det=0, wt=[(0x21, 0), (0x41, 0), (0x41, 0), ('L', 1)]),
  'HARANG': dict(ad=0x0B, sr=0x0B, pw=0x800, pws=0, vib=24, det=0, wt=[(0x15, 24), (0x15, 12), (0x11, 12), (0x11, 12), ('L', 2)]),
  'GITAR':  dict(ad=0x0A, sr=0x0A, pw=0x480, pws=20, vib=250, det=0, wt=[(0x41, 12), (0x41, 0), (0x11, 0), (0x41, 0), ('L', 1)]),
  'TARS':   dict(ad=0x7A, sr=0x7B, pw=0x500, pws=26, vib=250, det=14, wt=[(0x41, 0), ('L', 0)]),
  'BASSZ':  dict(ad=0x2B, sr=0x4A, pw=0x800, pws=8, vib=250, det=0, wt=[(0x41, 0), (0x11, 0), ('L', 1)]),
  'SERC':   dict(ad=0x00, sr=0x20, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, A(92)), (0x80, A(80)), (0x80, A(94)), ('L', 2)]),
  'CSENGO': dict(ad=0x05, sr=0x05, pw=0x800, pws=0, vib=250, det=0, wt=[(0x15, 36), (0x81, A(94)), (0x15, 31), (0x15, 36), ('L', 2)]),
  'Pdur':   dict(ad=0xBC, sr=0xAC, pw=0x500, pws=8, vib=250, det=0, wt=pad(0, 4, 7)),
  'CSEND':  dict(ad=0x00, sr=0x00, pw=0x800, pws=0, vib=250, det=0, wt=[(0x40, 0), ('L', 0)]),
}
IDX = {k: i for i, k in enumerate(INST)}
def lead(t, inst, tr=0): return [(inst, a + tr, int(l * N)) for a, l in seq(t)]
v1 = [('HARANG', n('Bb4'), 3 * N), ('HARANG', n('F4'), 3 * N)] + lead(A1, 'FUVOLA') + lead(A2, 'FUVOLA') + lead(A2, 'DUR') + lead(A3, 'DUR') + [('HARANG', n('Bb4'), 3 * N), ('HARANG', n('D5'), 3 * N), ('CSEND', 60, 3 * N)]
v2 = [('Pdur', n('Bb2'), 6 * N)]
mel = lead(A1 + A2 + A2 + A3, 'x')
def szol(t):                                             # a dallam hangja a t-edik kockaban
    p = 0
    for _, a, l in mel:
        if t < p + l: return a
        p += l
for i, c in enumerate(CH):
    el = {szol(i * 96 + 32 * j + 8) % 12 for j in range(3)}
    f = [n(x) for x in FELB[c + '+' if c == 'Gm' or c == 'Bb' and not el & {n('Bb4') % 12} or c == 'Eb' and not el & {n('B4') % 12} else c].split()]
    for j in range(6):
        if i >= 12 and j in (3, 4):                      # masodik resz: a dallam elhangolt visszhangja
            if j == 3: v2.append(('TARS', szol(i * 96 + 24), N))
        else: v2.append(('GITAR', f[j], N // 2))
v2 += [('Pdur', n('Bb2'), 6 * N), ('Pdur', n('Bb2'), 3 * N)]
v3 = [('SERC', 60, 20), ('CSEND', 60, 76), ('BASSZ', n('Bb1'), 96)]
for i, c in enumerate(CH):
    b = n(BAS[c]); k = (i * 5 + 2) % 7
    if i >= 18: v3 += [('BASSZ', b, 64), ('CSENGO', 48, 16), ('CSENGO', 48, 16)]
    elif k in (0, 3): v3 += [('BASSZ', b, 72), ('SERC', 60, 9), ('SERC', 60, 15)]
    elif k == 5: v3 += [('BASSZ', b, 80), ('SERC', 60, 16)]
    else: v3 += [('BASSZ', b, 64), ('BASSZ', b + 12, 32)]
v3 += [('BASSZ', n('Bb1'), 64)] + [('CSENGO', 48, 16)] * 14
V = [v1, v2, v3]; H = [sum(e[2] for e in v) for v in V]; UT = 29 * 3
assert set(H) == {UT * N}, (H, UT * N)
cut, mask = [], []
for b in range(UT + 1):
    if b < 6:    cut.append(18 + 5 * b); mask.append(0xa7)
    elif b < 42: cut.append(52 + round(10 * math.sin(b * math.pi / 6))); mask.append(0x97)
    elif b < 72: cut.append(66 + round(16 * math.sin((b - 42) * math.pi / 12))); mask.append(0xb3)
    else:        cut.append(max(20, 70 - 4 * (b - 72))); mask.append(0xa3)
def asm(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
with open('build/zene_adat.asm', 'w') as f:
    fr = [min(65535, round(440 * 2 ** ((i - 57) / 12) * 16777216 / 985248)) for i in range(96)]
    f.write(asm('freq_lo', [x & 255 for x in fr]) + asm('freq_hi', [x >> 8 for x in fr]))
    wv, wn, st = [], [], []
    for i in INST.values():
        b = len(wv); st.append(b)
        for w, k in i['wt']: wv.append(255 if w == 'L' else w); wn.append(b + k if w == 'L' else k)
    f.write(asm('wt_wave', wv) + asm('wt_note', wn) + asm('i_wt', st))
    for lab, fn in (('i_ad', lambda i: i['ad']), ('i_sr', lambda i: i['sr']), ('i_pwl', lambda i: i['pw'] & 255), ('i_pwh', lambda i: i['pw'] >> 8), ('i_pws', lambda i: i['pws']), ('i_vib', lambda i: i['vib']), ('i_det', lambda i: i['det'])):
        f.write(asm(lab, [fn(i) for i in INST.values()]))
    f.write(f"KICK = 255\nUTEM = {N}\nUTESEK = {UT}\n" + asm('flt_cut', cut) + asm('flt_res', mask))
    for v in range(3): f.write(asm(f'track{v}', [x for a, k, d in V[v] for x in (IDX[a], k, d)]) + '        !byte 255\n')
    f.write(asm('csend', [IDX['CSEND'], 60, 200, 255]))
print('zene:', H[0], 'kocka,', sum(map(len, V)), 'hang')
