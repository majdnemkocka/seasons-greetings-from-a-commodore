#!/usr/bin/env python3
"""Up on the Housetop (B. R. Hanby, 1864, kozkincs), C-dur, synthwave. Negyed = 22 kocka, 32 utem = 2816 kocka.
4 utem bevezeto, 8 versszak, 8 refren, 8 refren D-durban, 4 zaras. Szolamok: 1 dallam; 2 kiserohang / kemeny szinkronu szolo a dallam alatt; 3 oktavozo basszus es dobok."""
import math
N = 22
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1]] + 12 * int(s[-1])
def seq(t): return [(n(a), float(b)) for a, b in (w.split(':') for w in t.split())]
V1 = 'G4:1 G4:.5 A4:.5 G4:1 E4:1 C4:1 E4:1 G4:2 '                          # "reindeer pause": itt nincs atfuto D
V3 = 'G4:1 G4:.5 A4:.5 G4:1 E4:.5 D4:.5 C4:1 E4:1 G4:2 '                    # "chimney with lots of toys": itt van
V2 = 'A4:1 A4:1 G4:1 E4:1 D4:1 G4:1 G4:2 '
V4 = 'A4:1 A4:.5 A4:.5 G4:.5 G4:.5 E4:1 D4:1 G4:1 C4:2 '
R1 = 'F4:1 F4:1 A4:2 G4:1 G4:.5 G4:.5 E4:2 '
R2 = 'D4:1 F4:1 F4:2 E4:1 G4:.5 G4:.5 C4:1 E4:1 '
R3 = 'G4:1 G4:.5 A4:.5 G4:1 E4:1 F4:1 G4:1 A4:2 '
R4 = 'G4:1 G4:.5 A4:.5 G4:1 E4:.5 E4:.5 D4:1 G4:1 C4:2 '
VERS, REF = V1 + V2 + V3 + V4, R1 + R2 + R3 + R4
AK_V = 'C C C C F C G G C C C C F C G C'.split(); AK_R = 'F F C C G G C C C C F F C C G C'.split()        # fel utemenkent
HANG = {'C': (0, 4, 7), 'F': (5, 9, 12), 'G': (7, 11, 14), 'Am': (9, 12, 16)}
A = lambda k: 128 + k
def arp(*st): return [(0x41, s) for s in st for _ in range(2)] + [('L', 0)]
INST = {
  'SZOLO':  dict(ad=0x09, sr=0xA9, pw=0x400, pws=26, vib=14, det=0, wt=[(0x41, 12), (0x41, 12), (0x21, 0), (0x41, 0), ('L', 3)]),
  'HARANG': dict(ad=0x09, sr=0x0A, pw=0x800, pws=0, vib=250, det=0, wt=[(0x15, 24), (0x15, 24), (0x15, 12), ('L', 2)]),
  'SZINK':  dict(ad=0x08, sr=0x88, pw=0x800, pws=0, vib=250, det=0, wt=[(0x23, 31), (0x23, 29), (0x23, 27), (0x23, 25), (0x23, 24), (0x23, 22), (0x23, 20), (0x23, 19), (0x23, 17), (0x23, 16), (0x23, 14), (0x23, 13), (0x23, 12), ('L', 12)]),
  'ADUR':   dict(ad=0x08, sr=0x67, pw=0x300, pws=40, vib=250, det=0, wt=arp(0, 4, 7)),
  'BASSZ':  dict(ad=0x08, sr=0x48, pw=0x700, pws=30, vib=250, det=0, wt=[(0x21, 0), (0x41, 0), ('L', 1)]),
  'DOBB':   dict(ad=0x08, sr=0x48, pw=0x700, pws=30, vib=250, det=0, wt=[(0x81, A(60)), (0x11, A(38)), (0x11, A(30)), (0x41, 0), ('L', 3)]),
  'PERGO':  dict(ad=0x07, sr=0x07, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, A(70)), (0x41, A(40)), (0x81, A(66)), (0x80, A(74)), ('L', 3)]),
  'CIN':    dict(ad=0x03, sr=0x03, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, A(94)), (0x80, A(93)), ('L', 1)]),
  'CSENGO': dict(ad=0x05, sr=0x05, pw=0x800, pws=0, vib=250, det=0, wt=[(0x81, A(94)), (0x15, 36), (0x15, 31), ('L', 1)]),
  'SZONYEG': dict(ad=0x9C, sr=0xAC, pw=0x500, pws=9, vib=250, det=0, wt=[(0x41, 0), (0x41, 0), (0x41, 0), (0x41, 7), (0x41, 7), (0x41, 7), (0x41, 12), (0x41, 12), ('L', 0)]),
  'CSEND':  dict(ad=0x00, sr=0x00, pw=0x800, pws=0, vib=250, det=0, wt=[(0x40, 0), ('L', 0)]),
}
IDX = {k: i for i, k in enumerate(INST)}
def lead(t, inst, tr=0): return [(inst, a + tr, int(l * N)) for a, l in seq(t)]
H = N // 2
def basszus(ak, tr, dob=True):
    o = []
    for i, c in enumerate(ak):
        b = 24 + HANG[c][0] + tr - (12 if HANG[c][0] > 5 else 0)
        for j in range(4):
            if dob: o.append(('DOBB', b, H) if j == 0 else ('PERGO', b, H) if j == 2 else ('BASSZ', b + 12, H - (5 if j == 3 else 0)))
            else: o.append(('BASSZ', b + 12 * (j & 1), H))
            if dob and j == 3: o.append(('CIN', 60, 5))
    return o
def kiser(ak, tr, i0=0):                                  # pergo akkordbontas nyolcadokban
    o = []
    for i, c in enumerate(ak):
        h = [48 + x + tr for x in HANG[c]]
        for j, k in enumerate((0, 2, 1, 2)): o.append(('ADUR' if j == 0 else 'HARANG' if (i + j) % 8 == 7 else 'BASSZ', h[0] if j == 0 else h[k], H))
    return o
def masod(t, tr): return [('SZINK', a + tr, int(l * N)) for a, l in seq(t)]
# bevezeto: a szonyeg alol emelkedik, ahogy a varos
v1 = [('SZONYEG', n('C3'), 8 * N)] + [('HARANG', n(x), N) for x in 'G4 E4 C4 E4 G4 A4 G4 E4'.split()]
v2 = [('SZONYEG', n('G3'), 4 * N), ('SZONYEG', n('A3'), 4 * N)] + kiser(['F', 'F', 'G', 'G'], 0)
v3 = [('CSEND', 60, 2 * N)] + [('CSENGO', 48, H)] * 12 + basszus(['F', 'F'], 0, 0) + basszus(['G'], 0) + [('PERGO', 40, H)] * 2 + [('PERGO', 40, 5), ('PERGO', 40, 6)] * 2
v1 += lead(VERS, 'SZOLO'); v2 += kiser(AK_V, 0); v3 += basszus(AK_V, 0)
v1 += lead(REF, 'SZOLO'); v2 += masod(R1, -12) + kiser(AK_R[4:8], 0) + masod(R3, -12) + kiser(AK_R[12:], 0); v3 += basszus(AK_R, 0)
v1 += lead(REF, 'SZOLO', 2); v2 += masod(REF, -10); v3 += basszus(AK_R, 2)
# zaras: a harangtorony arnyekaban: ures kvintek, harangutesek, elhalo csengok
v1 += lead('F#4:1 F#4:1 A4:2 A4:4 F#4:1 E4:1 D4:2 D4:4', 'HARANG')
v2 += [('SZONYEG', n('D3'), 6 * N), ('SZONYEG', n('B2'), 4 * N), ('SZONYEG', n('D3'), 6 * N)]
v3 += basszus(['C', 'C'], 2, 0) + [('BASSZ', n('D2'), 2 * N)] + [('CSENGO', 48, N)] * 6 + [('BASSZ', n('D1'), 4 * N)]
V = [v1, v2, v3]; HS = [sum(e[2] for e in v) for v in V]; UT = 128
assert set(HS) == {UT * N}, (HS, UT * N)
cut, mask = [], []
for b in range(UT + 1):
    if b < 16:    cut.append(14 + round(4.4 * b)); mask.append(0xb6)
    elif b < 48:  cut.append(58 + round(22 * math.sin((b - 16) * math.pi / 16))); mask.append(0xa6)
    elif b < 80:  cut.append(74 + round(24 * math.sin((b - 48) * math.pi / 8))); mask.append(0xb6)
    elif b < 112: cut.append(90 + round(28 * math.sin((b - 80) * math.pi / 8))); mask.append(0xc6)
    else:         cut.append(max(14, 90 - 5 * (b - 112))); mask.append(0xa6)
def asm(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
if __name__ == '__main__':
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
    f.write(f"KICK = {IDX['DOBB']}\nUTEM = {N}\nUTESEK = {UT}\n" + asm('flt_cut', cut) + asm('flt_res', mask))
    for v in range(3): f.write(asm(f'track{v}', [x for a, k, d in V[v] for x in (IDX[a], k, d)]) + '        !byte 255\n')
    f.write(asm('csend', [IDX['CSEND'], 60, 200, 255]))
  print('zene:', HS[0], 'kocka,', sum(map(len, V)), 'hang')
