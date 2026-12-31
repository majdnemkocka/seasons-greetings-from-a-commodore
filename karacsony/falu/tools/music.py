#!/usr/bin/env python3
"""Good Christian Men, Rejoice (In dulci jubilo) - lo-fi SID-atdolgozas.

A dallam kozkincs (14. szazadi). Az egyseg a nyolcad, harom nyolcad egy lutem.
Uj benne: szeptimakkordok, dob es basszus egy szolamon, a dallam visszhangja az
akkordok kozti resben, uteshez kotott szuro, szalagszeru hangmagassag-lebeges.
Kimenet: build/music_data.asm
"""
import json, math, os
CLOCK = 1022727 if os.environ.get("NTSC") == "1" else 985248
EIGHTH = 12
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1].replace('Bb', 'A#')] + 12 * int(s[-1])
def seq(t): return [(n(a), int(b)) for a, b in (w.split(':') for w in t.split())]
P1 = 'F4:2 F4:1 A4:2 Bb4:1 C5:2 D5:1 C5:3 '
P2 = 'C5:2 D5:1 C5:2 Bb4:1 A4:2 G4:1 F4:3 G4:2 G4:1 A4:2 G4:1 F4:2 G4:1 A4:3 '
P3 = 'D4:2 D4:1 E4:2 E4:1 F4:3 C5:3 A4:2 A4:1 G4:2 G4:1 F4:6 '
MEL = P1 + P1 + P2 + P2 + P3 + P3
H3 = 'Bb C Dm Am  F C F F '
CH = ('F Dm Am F  F Dm Am F  F C Dm Bb  C F Bb F  F Gm Dm Bb  Gm Dm Bb F ' + H3 + 'Gm C Bb F  Dm C F F ').split()
QUAL = {'F': 'maj', 'Bb': 'maj', 'C': 'dom', 'Dm': 'min', 'Am': 'min', 'Gm': 'min'}
root = lambda c: NOTE[c.replace('m', '').replace('Bb', 'A#')]
near = lambda pc, lo: lo + (pc - lo) % 12

# --- hangszerek: burkolo, impulzusszelesseg, vibrato, hullamtabla ----------
# hullamtabla: (hullam, hang) kepenkent; hang < 128: relativ, >= 128: abszolut; ('L', n): ugras
A = lambda k: 128 + k
def arp(*st): return [(0x41, s) for s in st for _ in (0, 1)] + [('L', 0)]
INST = {
  'LEAD':  dict(ad=0x19, sr=0xA9, pw=0x500, pws=12, vib=16, wt=[(0x41, 0), ('L', 0)]),
  'LEAD2': dict(ad=0x09, sr=0xA9, pw=0x300, pws=18, vib=16, wt=[(0x21, 12), (0x41, 12), (0x41, 0), ('L', 2)]),
  'BELL':  dict(ad=0x0B, sr=0x0B, pw=0x800, pws=0, vib=20, wt=[(0x15, 12), (0x15, 12), (0x11, 0), ('L', 2)]),
  'ECHO':  dict(ad=0x00, sr=0x37, pw=0x500, pws=12, vib=250, wt=[(0x41, 0), ('L', 0)]),
  'maj':   dict(ad=0x0A, sr=0x4A, pw=0x280, pws=8, vib=250, wt=arp(0, 4, 7, 11)),
  'min':   dict(ad=0x0A, sr=0x4A, pw=0x280, pws=8, vib=250, wt=arp(0, 3, 7, 10)),
  'dom':   dict(ad=0x0A, sr=0x4A, pw=0x280, pws=8, vib=250, wt=arp(0, 4, 7, 10)),
  'BASS':  dict(ad=0x09, sr=0x88, pw=0x800, pws=6, vib=250, wt=[(0x41, 0), ('L', 0)]),
  'HBASS': dict(ad=0x09, sr=0x78, pw=0x800, pws=6, vib=250, wt=[(0x81, A(92)), (0x41, 0), ('L', 1)]),
  'KICK':  dict(ad=0x09, sr=0x98, pw=0x800, pws=6, vib=250, wt=[(0x81, A(70)), (0x41, A(31)), (0x41, A(25)), (0x41, A(20)), (0x41, 0), ('L', 4)]),
  'WIND':  dict(ad=0x00, sr=0x5C, pw=0x800, pws=0, vib=250, wt=[(0x80, A(40)), ('L', 0)]),     # kapu nelkul: az atvezeto szele cseng le
  'SNARE': dict(ad=0x08, sr=0x06, pw=0x800, pws=0, vib=250, wt=[(0x81, A(66)), (0x41, A(38)), (0x41, A(34)), (0x81, A(60)), (0x80, A(64)), ('L', 4)]),
}
IDX = {k: i for i, k in enumerate(INST)}
def lead(t, inst, tr=0): return [(IDX[inst], a + tr, l * EIGHTH) for a, l in seq(t)]
def start_notes(mel):
    out, pos = {}, 0
    for a, l in seq(mel):
        out[pos] = a; pos += l
    return out, pos
def held(st, p):
    while p not in st: p -= 1
    return st[p]
def chords(ch, mel=None, tr=0, lo=n('C3')):
    """Akkord ket nyolcadig, majd a dallam harom nyolcaddal kesobbi visszhangja."""
    ev = []; st = start_notes(mel)[0] if mel else None
    for i, c in enumerate(ch):
        k = near(root(c), lo)
        if st and i: ev += [(IDX[QUAL[c]], k, 24), (IDX['ECHO'], held(st, i * 3 - 1) + tr, 12)]
        else: ev.append((IDX[QUAL[c]], k, 36))
    return ev
def rhythm(ch, full):
    ev = []
    for i, c in enumerate(ch):
        r = near(root(c), n('F1')); q = r + 7 if r + 7 <= n('A2') else r - 5; b = i % 4
        if not full: pat = [('BASS', r, 24), ('HBASS', r + 12, 12)]
        elif b == 0: pat = [('KICK', r, 24), ('HBASS', r + 12, 12)]
        elif b == 2: pat = [('KICK', r, 12), ('HBASS', r, 12), ('KICK', r, 12)]
        elif b == 1: pat = [('SNARE', r, 12), ('BASS', r, 12), ('HBASS', q, 12)]
        else:        pat = [('SNARE', r, 12), ('HBASS', q, 12), ('SNARE' if i % 8 == 7 else 'HBASS', r + 12, 12)]
        ev += [(IDX[a], k, d) for a, k, d in pat]
    return ev
TW = 'F5:1 A5:1 C6:1 D6:1 C6:1 A5:1 G5:1 A5:1 C6:1 A5:3 C6:1 A5:1 F5:1 G5:1 E5:1 C5:1 F5:6 '
h = H3.split()
soft = lambda ch: [(IDX['BASS'], near(root(c), n('F1')), 36) for c in ch]
V = [lead(TW, 'BELL', -12) + lead(MEL, 'LEAD') + lead(MEL, 'LEAD2') + lead(P3, 'BELL', 12),
     [(IDX['WIND'], 40, 108)] + chords(h)[3:] + chords(CH, MEL) + chords(CH, MEL, 12) + chords(h, P3, 12),
     soft(h) + rhythm(CH, False) + rhythm(CH, True) + soft(h)]
total = [sum(e[2] for e in v) for v in V]; assert len(set(total)) == 1, total
# --- szuro: utesenkent celertek es hangolt szolamok ---------------------------
cut, mask = [], []
for b in range(total[0] // 36):
    if b < 8:    cut.append(18 + 5 * b); mask.append(7)          # tompa, "regi radio" kezdes
    elif b < 48: cut.append(62 + round(14 * math.sin(b * .4))); mask.append(6)
    elif b < 88: cut.append(96 + round(40 * math.sin((b - 48) * math.pi / 20 - 1))); mask.append(2)
    else:        cut.append(max(16, 90 - 10 * (b - 88))); mask.append(7)
def asm(name, d): return name + ':\n' + ''.join('    !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
with open('build/music_data.asm', 'w') as f:
    fr = [min(65535, round(440 * 2 ** ((i - 57) / 12) * 16777216 / CLOCK)) for i in range(96)]
    f.write(asm('freq_lo', [x & 255 for x in fr]) + asm('freq_hi', [x >> 8 for x in fr]))
    wv, wn, st = [], [], []
    for i in INST.values():
        base = len(wv); st.append(base)
        for w, k in i['wt']: wv.append(255 if w == 'L' else w); wn.append(base + k if w == 'L' else k)
    f.write(asm('wt_wave', wv) + asm('wt_note', wn) + asm('i_wt', st))
    for lab, fn in (('i_ad', lambda i: i['ad']), ('i_sr', lambda i: i['sr']), ('i_pwl', lambda i: i['pw'] & 255), ('i_pwh', lambda i: i['pw'] >> 8), ('i_pws', lambda i: i['pws']), ('i_vib', lambda i: i['vib'])):
        f.write(asm(lab, [fn(i) for i in INST.values()]))
    f.write(f"KICK = {IDX['KICK']}\n" + asm('flt_cut', cut) + asm('flt_res', [0x90 | m for m in mask]))
    f.write(asm('wow', [round(1.5 + 1.5 * math.sin(2 * math.pi * i / 64)) for i in range(64)]))
    for v in range(3): f.write(asm(f'track{v}', [x for e in V[v] for x in e] + [255]))
json.dump(dict(V=V, LEAD=[IDX['LEAD'], IDX['LEAD2'], IDX['BELL'], IDX['BASS'], IDX['HBASS'], IDX['KICK']]), open('build/music.json', 'w'))
print('ismetlodes', total[0], 'kocka;', sum(map(len, V)), 'hang')
