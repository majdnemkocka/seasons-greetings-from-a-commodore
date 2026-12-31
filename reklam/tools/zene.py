#!/usr/bin/env python3
"""J. S. Bach: 13. invencio, a-moll (BWV 784), 1-13. utem, breakbeat feldolgozasban. A hangok az eredeti 1982-es demo adataibol kiolvasva (a ket szolam pontosan Bache).
Tizenhatod = 6 kocka, nyolcad = 1 "utes" (beat) = 12 kocka, utem = 96 kocka.
Szolamok: 1 felso szolam; 2 visszhang, majd akkordfutamok; 3 also szolam es dob egyutt (ezt mutatja a szkop)."""
import math, os
S = 6; UTEM = 12
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1]] + 12 * int(s[-1])
JOBB = '''. E4 A4 C5 B4 E4 B4 D5 C5 . E5 . G#4 . E5 . | A4 E4 A4 C5 B4 E4 B4 D5 C5 . A4 . . . . . | . E5 C5 E5 A4 C5 E4 G4 F4 . A4 . D5 . F5 . | . D5 B4 D5 G4 B4 D4 F4 E4 . G4 . C5 . E5 .
. C5 A4 C5 F4 . D5 . . B4 G4 B4 E4 . C5 . | . A4 F4 A4 D4 . B4 . C5 . . . . . . . | . G4 C5 E5 D5 G4 D5 F5 E5 . G5 . B4 . G5 . | C5 G4 C5 E5 D5 G4 D5 F5 E5 . C5 . G5 . E5 .
C6 A5 E5 A5 C5 E5 A4 C5 D5 . F#5 . A5 . C6 . | B5 G5 D5 G5 B4 D5 G4 B4 C5 . E5 . G5 . B5 . | A5 F#5 D#5 F#5 B4 D#5 F#4 A4 G4 . G5 . . E5 C5 E5 | A4 . F#5 . . D5 B4 D5 G4 . E5 . . C5 A4 C5
F#4 G5 F#5 E5 D#5 F#5 B4 D#5 E5 . . . . . . .'''
BAL = '''A2 . A3 . . . G#3 . A3 E3 A3 C4 B3 E3 B3 D4 | C4 . A3 . G#3 . E3 . A3 E3 A3 C4 B3 E3 B3 D4 | C4 . A3 . C4 . A3 . D4 A3 F3 A3 D3 F3 A2 C3 | B2 . D3 . G3 . B3 . . G3 E3 G3 C3 E3 G2 B2
A2 . C3 . D3 F3 B2 D3 G2 . B2 . C3 E3 A2 C3 | F2 . D2 . G2 G3 F3 G3 C3 G3 C4 E4 D4 G3 D4 F4 | E4 . C4 . B3 . G3 . C4 G3 C4 E4 D4 G3 D4 F4 | E4 . C4 . B3 . G3 . . G4 E4 G4 C4 E4 G3 B3
A3 . C4 . E4 . G4 . F#4 A4 D4 F#4 A3 D4 F#3 A3 | G3 . B3 . D4 . F#4 . E4 G4 C4 E4 G3 C4 E3 G3 | F#3 . A3 . B3 . D#4 . . E4 C4 E4 A3 C4 E4 G4 | F#4 D4 B3 D4 G3 B3 D4 F#4 E4 C4 A3 C4 F#3 A3 C4 .
. B3 C4 A3 B3 . B2 . E3 E4 B3 G3 E3 . . .'''
AKK = '''Am E Am E | Am E Am E | Am Am Dm Dm | G G C C | F Bd Em Am | Dm G C C | C G C G | C G C C | Am Am D D | G G C Em | B B Em Am | D G Am F#d | B B Em Em'''
oszt = lambda t: [u.split() for u in t.replace('\n', '|').split('|')]
J, B, A = oszt(JOBB), oszt(BAL), oszt(AKK); assert all(len(u) == 16 for u in J + B) and len(J) == len(B) == len(A) == 13
HANG = {'m': (0, 3, 7), '': (0, 4, 7), 'd': (0, 3, 6)}
def akkord(q):
    a = q[:2] if q[1:2] == '#' else q[:1]; h = q[len(a):]; r = NOTE[a]; return r + (48 if r < 8 else 36), h
D = lambda k: 128 + k
def fut(st, w=0x41, m=2): return [(w, s) for s in st for _ in range(m)] + [('L', 0)]
fog = lambda *w: list(w)
INST = {
  'CSEMB':  dict(ad=0x09, sr=0x48, pw=0x180, pws=6, vib=250, wt=[(0x41, 12), (0x41, 0), ('L', 1)]),
  'VISSZ':  dict(ad=0x07, sr=0x05, pw=0x300, pws=10, vib=250, wt=[(0x41, 0), ('L', 0)]),
  'LEAD':   dict(ad=0x08, sr=0xD8, pw=0x700, pws=22, vib=14, wt=[(0x21, 12), (0x41, 0), ('L', 1)]),
  'LEADH':  dict(ad=0x08, sr=0x88, pw=0x700, pws=22, vib=14, wt=[(0x21, 12), (0x41, 0), ('L', 1)]),
  'SZUPER': dict(ad=0x08, sr=0xE8, pw=0x800, pws=0, vib=251, wt=[(0x81, D(80)), (0x21, 12), (0x21, 0), ('L', 2)]),
  'Fm':     dict(ad=0x07, sr=0x66, pw=0x600, pws=26, vib=250, wt=fut(HANG['m'])),
  'F':      dict(ad=0x07, sr=0x66, pw=0x600, pws=26, vib=250, wt=fut(HANG[''])),
  'Fd':     dict(ad=0x07, sr=0x66, pw=0x600, pws=26, vib=250, wt=fut(HANG['d'])),
  'Sm':     dict(ad=0x06, sr=0x98, pw=0x600, pws=60, vib=250, wt=[(0x21, 24)] + [(0x21, k) for k in (0, 3, 7, 12)] + [('L', 1)]),
  'S':      dict(ad=0x06, sr=0x98, pw=0x600, pws=60, vib=250, wt=[(0x21, 24)] + [(0x21, k) for k in (0, 4, 7, 12)] + [('L', 1)]),
  'Sd':     dict(ad=0x06, sr=0x98, pw=0x600, pws=60, vib=250, wt=[(0x21, 24)] + [(0x21, k) for k in (0, 3, 6, 12)] + [('L', 1)]),
  'BAL':    dict(ad=0x08, sr=0xA6, pw=0x500, pws=16, vib=250, wt=[(0x41, 12), (0x41, 0), ('L', 1)]),
  'BASSZ':  dict(ad=0x08, sr=0xE7, pw=0x500, pws=24, vib=250, wt=[(0x41, 12), (0x21, 0), (0x41, 0), ('L', 1)]),
  'LAB':    dict(ad=0x08, sr=0xD8, pw=0x600, pws=24, vib=250, wt=[(0x81, D(66)), (0x41, D(47)), (0x41, D(37)), (0x11, D(30)), (0x21, 0), (0x41, 0), ('L', 4)]),
  'PERGO':  dict(ad=0x08, sr=0xD8, pw=0x800, pws=0, vib=250, wt=[(0x81, D(78)), (0x41, D(50)), (0x81, D(74)), (0x81, D(80)), (0x21, 0), ('L', 4)]),
  'CIN':    dict(ad=0x08, sr=0xA8, pw=0x800, pws=0, vib=250, wt=[(0x81, D(93)), (0x21, 0), ('L', 1)]),
  'HARANG': dict(ad=0x0A, sr=0x0B, pw=0x800, pws=0, vib=250, wt=[(0x15, 24), (0x15, 24), (0x15, 12), ('L', 2)]),
  'SZEL':   dict(ad=0xCA, sr=0x8C, pw=0x800, pws=0, vib=250, wt=[(0x81, D(k)) for k in (58, 60, 62, 64, 66, 67, 66, 64, 62, 60) for _ in range(5)] + [('L', 0)]),
  'KATT':   dict(ad=0x00, sr=0x31, pw=0x800, pws=0, vib=250, wt=[(0x81, D(84)), (0x41, D(60)), (0x80, D(84)), ('L', 2)]),
  'HIBA':   dict(ad=0x00, sr=0xA4, pw=0x800, pws=90, vib=250, wt=[(0x41, 0), (0x41, 1), (0x41, 6), ('L', 0)]),
  'SOPOR':  dict(ad=0xA9, sr=0x8A, pw=0x800, pws=0, vib=250, wt=[(0x81, D(k)) for k in range(50, 95)] + [('L', 44)]),
  'CSEND':  dict(ad=0x00, sr=0x00, pw=0x800, pws=0, vib=250, wt=[(0x40, 0), ('L', 0)]),
}
for i in INST.values(): i['det'] = 0
IDX = {k: i for i, k in enumerate(INST)}
def szol(ut, inst, tr=0, zar=None):
    """utemek -> hangok; '.' tartja az elozot"""
    o = []
    for t in (x for u in ut for x in u):
        if t != '.': o.append([inst, n(t) + tr, S])
        elif o: o[-1][2] += S
        else: o.append(['CSEND', 60, S])
    return [tuple(e) for e in o]
def vag(ev, a, b):
    """a hangsor [a,b) kockaja"""
    o, p = [], 0
    for q, k, l in ev:
        s, e = max(p, a), min(p + l, b)
        if e > s: o.append((q if s == p else 'CSEND', k, e - s))
        p += l
    return o
def visszh(ev, kes, inst): return [('CSEND', 60, kes)] + [(q if q == 'CSEND' else inst, k, l) for q, k, l in ev]
def dobos(ut, minta, tr=0, alap='BASSZ'):
    """also szolam dobokkal: K lab, S pergo, h cin, '.' semmi"""
    o, h = [], None
    for u, ute in enumerate(ut):
        for i, t in enumerate(ute):
            d = minta[u % len(minta)][i]
            if t != '.': h = n(t) + tr
            if t != '.' or d != '.' or not o: o.append([{'K': 'LAB', 'S': 'PERGO', 'h': 'CIN', '.': alap}[d], h, S])
            else: o[-1][2] += S
    return [tuple(e) for e in o]
def zong(ut, tr=0, elo='F', minta='x.x.', utem=None):
    o = []
    for u in ut:
        for q in u:
            r, h = akkord(q); r += tr; r -= 12 * (r > 57); m = minta
            for c in m:
                if c == 'x': o.append([elo + h, r, S])
                elif c == '-' or not o: o.append(['CSEND', 60, S])
                else: o[-1][2] += S
    return [tuple(e) for e in o]
NEGY = ['h...h...h...h.h.']; TORT = ['K.h.S..hK.K.S.h.', 'K.h.S..KhKK.S.hS']; NAGY = ['K.h.S.hKh.K.S.h.', 'K.hKS.hSh.K.S.KS', 'K.h.S.hKhKK.S.h.', 'K.hKS.hSK.KSS.SS']
U = 16 * S
# --- bevezeto: 24 utes. Jegcsengok, szel; gepeles: R, U, N, RETURN
v1 = []
for t in 'E6 - A6 - C7 B6 - E6 - G#6 - A6 E6 - C6 -'.split(): v1.append(('CSEND', 60, 12) if t == '-' else ('HARANG', n(t) - 24, 12))
v1 += [('CSEND', 60, 96)]
v2 = [('CSEND', 60, 16 * 12 + 30)] + [('KATT', 60, 12), ('KATT', 62, 14), ('KATT', 59, 22), ('KATT', 50, 18)]
v3 = [('SZEL', 60, 15 * 12), ('CSEND', 60, 36), ('CSEND', 60, 72)]
ho = lambda v: sum(e[2] for e in v)
v1.pop(); v1 += [('CSEND', 60, 24 * 12 - ho(v1))]; v2 += [('CSEND', 60, 24 * 12 - ho(v2))]
# --- 13 utem: egyre tobb hangszer (jelenetvaltas 20 utesenkent = 2,5 utem)
f1 = szol(J, 'CSEMB'); f1l = szol(J, 'LEAD'); f1s = szol(J, 'SZUPER'); h = 20 * 12
v1 += vag(f1, 0, h) + vag(f1l, h, 3 * h) + vag(f1s, 3 * h, 4 * h) + vag(f1l, 4 * h, 13 * U)
v2 += vag(visszh(f1, 3 * S, 'VISSZ'), 0, h) + vag(zong(A, 0, 'F', '-x.x'), h, 3 * h) + vag(zong(A, 0, 'S', '-xx.'), 3 * h, 13 * U)
al = szol(B, 'BAL'); v3 += vag(al, 0, h) + vag(dobos(B, NEGY), h, 2 * h) + vag(dobos(B, TORT), 2 * h, 3 * h) + vag(dobos(B, NAGY), 3 * h, 13 * U)
# --- CP/M: megall minden (12 utes + KINOS, hogy a hiba olvashato legyen; a szamlalo utana ennyivel visszaall)
KINOS = 10
v1 += [('HIBA', n('A2'), 30), ('CSEND', 60, (12 + KINOS) * 12 - 30)]
v2 += [('CSEND', 60, 42)] + [('KATT', 60, 9), ('KATT', 62, 9), ('KATT', 59, 9), ('KATT', 52, 15)] + [('CSEND', 60, 60 + KINOS * 12)]
v3 += [('CSEND', 60, 96 + KINOS * 12), ('SOPOR', 60, 24), ('PERGO', 40, 6), ('PERGO', 40, 6), ('LAB', 33, 6), ('PERGO', 40, 6)]
# --- finale: 1-6. utem, majd a 9-13. egy kvinttel lejjebb: vegigjarja a kvintkort es a-mollba er haza
TR = -7; J1, B1, A1 = J[:6], B[:5] + ['F2 . D2 . G2 G3 F3 G3 C3 . E3 . C3 E3 A2 C3'.split()], A[:6]
v1 += szol(J1, 'SZUPER') + vag(szol(J[8:], 'SZUPER', TR), 0, 4 * U + 8 * S)
v2 += zong(A1, 0, 'S', 'x-xx') + vag(zong(A[8:], TR + 12, 'S', 'x-xx'), 0, 4 * U + 8 * S)
v3 += dobos(B1, NAGY) + vag(dobos(B[8:], NAGY, TR), 0, 4 * U + 8 * S)
# --- vege-focim: az invencio igazi befejezese, a 20-25. utem; a demoban eddig nem hangzott el (a 224. utesnel kulon hangsor kezdodik, src/vegfo.asm)
# A hangok kottabol (Bach-Gesellschaft, humdrum kern); ugyanannak az 1-13. uteme hangra egyezik a fentivel.
ELSO = (224 + KINOS) * UTEM; assert {sum(e[2] for e in v) for v in (v1, v2, v3)} == {ELSO}
JV = oszt('''G#4 B4 D5 B4 G#4 B4 D4 F4 G#4 F4 D4 F4 B3 F4 E4 D4 | C4 E4 A4 E4 C4 E4 A3 C4 D#4 C4 A3 C4 F#3 C4 B3 A3 | G#3 . B4 . G#4 . E4 . . E4 A4 C5 B4 E4 B4 D5
C5 A4 C5 E5 D5 B4 D5 F5 E5 C5 E5 G5 F5 E5 D5 C5 | B4 C5 D5 E5 F5 D5 G#5 D5 B5 D5 C5 A5 F5 D5 B4 D5 | G#4 B4 C5 A4 E4 A4 B4 G#4 A4 E4 C4 E4 A3 . . .''')
BV = oszt('''E3 . G#3 . B3 . G#3 . E3 . B2 . G#2 . E2 . | A2 . C3 . E3 . C3 . A2 . C3 . D#2 . . . | . B3 G#3 E3 D3 B3 G#3 D3 C3 . E3 . G#2 . E3 .
A2 . F#3 . B2 . G#3 . C3 . A3 . D3 . A#3 . | G#3 . F3 . D3 . B2 . G#2 . A2 . D2 . E2 . | F2 . D#2 . E2 . E3 . A2 . . . . . . .''')
AV = oszt('E E E E | Am Am D#d D#d | E E Am E | F#d G#d C Dm | G#d Bd Am Bd | Am E Am Am')
v1 += szol(JV[:2], 'CSEMB') + szol(JV[2:], 'LEADH')
v2 += zong(AV[:3], 0, 'F', '-x.x') + zong(AV[3:], 0, 'F', 'x-xx')
v3 += dobos(BV[:3], NEGY) + dobos(BV[3:], TORT)
# --- zarohang: A-dur, csengokkel (22 utes)
v1 += [('SZUPER', n('A4'), 48)] + [('HARANG', n(t) - 24, l) for t, l in (('E6', 12), ('A6', 12), ('C#7', 12), ('E7', 24), ('C#7', 12), ('A6', 12), ('E6', 12), ('C#6', 24), ('A5', 96))]
v2 += [('S', n('A3'), 72), ('VISSZ', n('E4'), 36), ('VISSZ', n('C#4'), 36), ('VISSZ', n('A3'), 120)]
v3 += [('LAB', n('A1'), 96), ('SZEL', 60, 168)]
v1, v2, v3 = ([e for e in v if e[2]] for v in (v1, v2, v3))
V = [v1, v2, v3]; HS = [ho(v) for v in V]; UT = 24 + 104 + 12 + 88 - 4 + 22 + 48
assert set(HS) == {(UT + KINOS) * UTEM}, HS
cut, mask, mod = [], [], []
for b in range(UT - 48 + 1):                                 # a jatekos szamlaloja a betoldasnal 48-cal visszaugrik
    if b < 24:    c, m, o = 60 + 2 * b, 0xA4, 0x10
    elif b < 44:  c, m, o = 90 + (b & 1) * 10, 0x32, 0x10
    elif b < 84:  c, m, o = 50 + (b - 44) * 2 + (b % 4 == 0) * 24, 0x82, 0x10
    elif b < 128: c, m, o = 90 + int(40 * math.sin((b - 84) / 44 * math.pi)) + (b % 4 == 2) * 20, 0x92, 0x10
    elif b < 140: c, m, o = 60 + (b - 128) * 10, 0x44, 0x20
    elif b < 224: c, m, o = 80 + (b - 140) // 2 + (b % 4 == 0) * 30, 0xA2, 0x10
    else:         c, m, o = max(20, 140 - (b - 224) * 5), 0x53, 0x10
    cut.append(min(c, 200)); mask.append(m); mod.append(o)
def asm(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
if __name__ == '__main__':
  with open('build/zene_adat.asm', 'w') as f:
    fr = [min(65535, round(440 * 2 ** ((i - 57) / 12) * 16777216 / (1022727 if os.environ.get("NTSC", "0") != "0" else 985248))) for i in range(96)]
    f.write(asm('freq_lo', [x & 255 for x in fr]) + asm('freq_hi', [x >> 8 for x in fr])); wv, wn, st = [], [], []
    for i in INST.values():
        b = len(wv); st.append(b)
        for w, k in i['wt']: wv.append(255 if w == 'L' else w); wn.append(b + k if w == 'L' else k)
    assert len(wv) < 256, len(wv)
    f.write(asm('wt_wave', wv) + asm('wt_note', wn) + asm('i_wt', st))
    for lab, fn in (('i_ad', lambda i: i['ad']), ('i_sr', lambda i: i['sr']), ('i_pwl', lambda i: i['pw'] & 255), ('i_pwh', lambda i: i['pw'] >> 8), ('i_pws', lambda i: i['pws']), ('i_vib', lambda i: i['vib']), ('i_det', lambda i: i['det'])):
        f.write(asm(lab, [fn(i) for i in INST.values()]))
    f.write(f"KICK = {IDX['LAB']}\nUTEM = {UTEM}\nUTESEK = {UT - 48}\nKINOS = {KINOS}\n" + asm('flt_cut', cut) + asm('flt_res', [m & 0xf0 | m & 7 for m in mask]) + asm('flt_mod', mod))
    foly = b''; fc = []
    for v in range(3):
        for a, k, d in V[v]: assert 0 < d < 256 and 0 <= k < 96, (v, a, k, d)
        kod = lambda ev: bytes(x for a, k, d in ev for x in (IDX[a], k, d)) + b'\xff'; p = 0; i = 0
        while p < ELSO: p += V[v][i][2]; i += 1
        assert p == ELSO, (v, p); t = kod(V[v][:i]); fc.append(0xa000 + len(foly)); foly += kod(V[v][i:] + [('CSEND', 60, 250)] * 3); cim = (0xcc80, 0x5800, 0x5c00)[v]; assert len(t) <= (0x380, 0x400, 0x400)[v], (v, len(t))
        open(f'build/track{v}.bin', 'wb').write(t); f.write(f'track{v} = {cim}\n')          # a hangsorok a 2. es 3. lemezfajlban
    assert len(foly) <= 0x400, len(foly); open('build/foly.bin', 'wb').write(foly.ljust(0x400, b'\0')); print('foly', len(foly))
    f.write(asm('foly_lo', [c & 255 for c in fc]) + asm('foly_hi', [c >> 8 for c in fc]))
  print('zene:', HS[0], 'kocka', HS[0] / 50.12, 'mp', [len(v) for v in V], 'hang')
