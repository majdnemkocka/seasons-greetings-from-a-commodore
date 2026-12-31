"""zlib2.py: kotta -> zene_adat.asm a zene2 lejatszohoz; szimulacio (py65) es gyors hangproba (reSIDfp)."""
import os, re, subprocess, math
NOTE = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
def n(s): return NOTE[s[:-1]] + 12 * int(s[-1])
def seq(t):
    """'G4:1 A4:.5' -> [(kezdet, hang, hossz)] negyedben"""
    o, p = [], 0.
    for w in t.split():
        a, l = w.split(':'); l = float(l)
        if a != '-': o.append((p, n(a), l))
        p += l
    return o
TART = 79
D = lambda k: 128 + k                                   # rogzitett hang a hullamtablaban (dob)
def bend_vib(kes, m, per=8):                            # kesleltetett vibrato: `kes` kocka utan, melyseg m
    w = [round(m * math.sin(2 * math.pi * i / per)) for i in range(per)]; return [0] * kes + w, kes
BEND = {'': ([0], 0), 'vib': bend_vib(10, 40), 'vibl': bend_vib(14, 26, 10), 'szuper': ([0, 45, 12, -40], 0), 'szuper2': ([0, 22, 6, -20], 0),
        'be': ([-120, -80, -50, -25, -10] + bend_vib(9, 34)[0], 14)}
def I(ad, sr, wt, l=None, pw=0x88, pws=0x10, b='', flt=0, duck=0, leg=0):
    return dict(ad=ad, sr=sr, wt=wt, l=len(wt) - 1 if l is None else l, pw=pw, pws=pws, b=b, flt=flt, duck=duck, leg=leg)
def tomorit(sz):
    """ismetlodo bajtsorok kiemelese mintakba (128, sorszam = hivas; egy szint mely)"""
    mi = []
    while len(mi) < 60:
        j = {}
        for L in range(5, 90):
            sorok = {}
            for v, o in enumerate(sz):
                for i in range(len(o) - L + 1):
                    w = tuple(o[i:i + L])
                    if 128 in w or (i and o[i - 1] == 128): continue
                    p = sorok.setdefault(w, [])
                    if not p or p[-1][0] != v or p[-1][1] + L <= i: p.append((v, i))
            for w, p in sorok.items():
                if len(p) > 1: g = len(p) * (L - 2) - L - 3; j[w] = max(g, j.get(w, 0))
        if not j: break
        w = max(j, key=j.get)
        if j[w] < 3: break
        for v, o in enumerate(sz):
            i, k = 0, []
            while i < len(o):
                if o[i] == 128: k += o[i:i + 2]; i += 2
                elif tuple(o[i:i + len(w)]) == w: k += [128, len(mi)]; i += len(w)
                else: k.append(o[i]); i += 1
            sz[v] = k
        mi.append(list(w))
    return sz, mi or [[0]]
class Dal:
    def __init__(s, N, racs, utes, inst):
        s.N, s.racs, s.utes = N, racs, utes; s.v = [{}, {}, {}]; s.inst = {'CSEND': I(0, 0, [(0x00, 0)], pws=0)}; s.inst.update(inst)
        s.cut = [60] * (utes + 1); s.res = [0] * (utes + 1); s.mod = [0x10] * (utes + 1)
    def f(s, b):                                        # negyed (tort) -> kocka, a groove-val
        q = round(b * 4); return q // 4 * s.N + s.racs[q % 4]
    def tesz(s, v, b, inst, k, l=None, df=0, felul=True):
        t = s.f(b) + df
        if not felul and any(t <= u < s.f(b + (l or .25)) for u in s.v[v]): return
        assert inst in s.inst, inst; s.v[v][t] = (inst, k)
        if l is not None: s.v[v].setdefault(s.f(b + l) + df, None)          # vege: csend, ha nem jon mas
    def masol(s, a, b, hova, tr):
        """[a,b) negyedek masolasa, a dallamhangok transzponalasaval"""
        for v in range(3):
            for u, e in list(s.v[v].items()):
                if a * s.N <= u < b * s.N: s.v[v][u + (hova - a) * s.N] = e and (e[0], e[1] + tr if e[1] != 40 else 40)
        for u in range(a, b): s.cut[u + hova - a], s.res[u + hova - a], s.mod[u + hova - a] = s.cut[u], s.res[u], s.mod[u]
    def teljes(s, utem=32):
        """meretbecsles a teljes jelenethosszra: harmadik versszak egy hanggal feljebb, hosszabb bevezeto es zaras"""
        x = Dal(s.N, s.racs, utem * 4, {}); x.inst = s.inst
        for k in ('cut', 'res', 'mod'): getattr(x, k)[:77] = getattr(s, k)[:77]
        x.v = [dict(v) for v in s.v]; x.masol(40, 72, 72, 2); x.masol(8, 24, 104, 2); x.masol(68, 76, 120, 2); return x
    def szuro(s, a, b, cut, res, mod=0x10):
        for u in range(a, min(b, s.utes + 1)): s.cut[u] = int(max(2, min(250, cut(u - a) if callable(cut) else cut))); s.res[u] = res; s.mod[u] = mod
    def esem(s, v):
        E = s.utes * s.N; t = sorted(u for u in s.v[v] if u < E); o = []
        if not t or t[0] > 0: t = [0] + t; s.v[v].setdefault(0, None)
        for i, u in enumerate(t):
            e = t[i + 1] if i + 1 < len(t) else E; q, k = s.v[v][u] or ('CSEND', 0); d = e - u
            if o and q == 'CSEND' and o[-1][0] == 'CSEND': o[-1][2] += d; continue
            o.append([q, k, d])
        ki = []
        for q, k, d in o:
            assert d >= 3, (v, q, k, d); elso = True
            while d:
                x = d if d <= 120 else (120 if d - 120 >= 3 else 100); ki.append((q, k if elso else TART, x)); d -= x; elso = False
        return ki
    def adat(s, ut):
        hasznalt = ['CSEND'] + sorted({e[0] for v in range(3) for e in s.esem(v)} - {'CSEND'}); IDX = {q: i for i, q in enumerate(hasznalt)}; assert len(hasznalt) <= 48
        ins = [s.inst[q] for q in hasznalt]; wv, wn, wx, st = [], [], [], []
        for i in ins:
            b = len(wv); st.append(b)
            for j, (w, k) in enumerate(i['wt']): wv.append(w); wn.append(k); wx.append(b + j + 1 if j + 1 < len(i['wt']) else b + i['l'])
        assert len(wv) < 256
        bl, bx, bs = [], [], {}
        for q in sorted({i['b'] for i in ins}):
            a, l = BEND[q]; b = len(bl); bs[q] = b; bl += a; bx += [b + j + 1 for j in range(len(a) - 1)] + [b + l]
        def sor(q, d): d = [int(x) & 255 for x in d]; return q + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 24])) + '\n' for i in range(0, len(d), 24))
        fr = [min(65535, round(440 * 2 ** ((i - 57) / 12) * 16777216 / (1022727 if os.environ.get('NTSC') == '1' else 985248))) for i in range(96)]
        t = f'UTEM = {s.N}\nUTESEK = {s.utes}\nTART = {TART}\n' + sor('freq_lo', [x & 255 for x in fr]) + sor('freq_hi', [x >> 8 for x in fr])
        t += sor('wt_wave', wv) + sor('wt_note', wn) + sor('wt_nx', wx) + sor('b_lo', bl) + sor('b_hi', [255 if x < 0 else 0 for x in bl]) + sor('b_nx', bx)
        t += sor('i_wt', st) + sor('i_bi', [bs[i['b']] for i in ins])
        for q in 'ad sr pw pws flt duck leg'.split(): t += sor('i_' + q, [i[q] for i in ins])
        t += sor('flt_cut', s.cut) + sor('flt_res', [r & 0xf7 | (8 if m == 0x20 else 0) for r, m in zip(s.res, s.mod)]); s.hang = 0
        sz = []
        for v in range(3):
            o, q0, d0 = [], None, None
            for q, k, d in s.esem(v):
                if k != TART and q != q0: o.append(80 + IDX[q]); q0 = q
                if d != d0: o.append(128 + d); d0 = d
                assert 0 <= k < 80 and (k != TART or q0 == q), (q, k); o.append(k); s.hang += 1
            sz.append(o)
        sz, mi = tomorit(sz)
        for v in range(3): t += sor(f'track{v}', sz[v] + [255])
        for i, x in enumerate(mi): t += sor(f'zm{i}', x + [255])
        t += 'm_lo\n' + ''.join(f'        !byte <zm{i}\n' for i in range(len(mi))) + 'm_hi\n' + ''.join(f'        !byte >zm{i}\n' for i in range(len(mi)))
        open(ut, 'w').write(t)
FEJ = '''!cpu 6510
* = $0801
        !byte $0b,$08,1,0,$9e,$32,$30,$36,$31,0,0,0
* = $080d
        sei
        lda #$35
        sta $01
        lda #$7f
        sta $dc0d
        sta $dd0d
        lda #15
        sta $59
        lda #0
        sta $d011
        sta $d020
        jsr music_init
fo      bit $d011
        bpl fo
-       bit $d011
        bmi -
        jsr music_play
        jmp fo
'''
def fordit(nev, d='build'):
    os.makedirs(d, exist_ok=True)
    Z = os.path.dirname(os.path.abspath(__file__))
    open(f'{d}/{nev}.asm', 'w').write(FEJ.replace('* = $0801', f'!src "{Z}/zene2_nl.asm"\n* = $0801') + f'zene_kezd\n!src "{Z}/zene2.asm"\nkod_veg\n!src "{d}/{nev}_adat.asm"\nzene_veg\n')
    p = subprocess.run(['acme', '-f', 'cbm', '-o', f'{d}/{nev}.prg', '-l', f'{d}/{nev}.l', f'{d}/{nev}.asm'], capture_output=True, text=True); assert p.returncode == 0, p.stderr
def cimkek(nev, d='build'): return {m[1]: int(m[2], 16) for m in re.finditer(r'^\s*(\w+)\s*= \$([0-9a-f]+)', open(f'{d}/{nev}.l').read(), re.M)}
def futtat(nev, kockak, d='build'):
    """-> (ciklusok, kockankenti SID-allapot), a valodi 6502-kod modellben"""
    from py65.devices.mpu6502 import MPU
    L = cimkek(nev, d); b = open(f'{d}/{nev}.prg', 'rb').read(); m = MPU(); a = b[0] | b[1] << 8
    m.memory[a:a + len(b) - 2] = list(b[2:]); m.memory[0x59] = 15
    def hiv(c):
        m.memory[0x1fe] = m.memory[0x1ff] = 0xff; m.memory[0x1fe] = 0xfe; m.sp = 0xfd; m.pc = c; t = m.processorCycles
        while m.pc != 0xffff: m.step()
        return m.processorCycles - t
    hiv(L['music_init']); cy, reg = [], []
    for _ in range(kockak): cy.append(hiv(L['music_play'])); reg.append(bytes(m.memory[0xd400:0xd419]))
    return cy, reg, L
def hang(reg, ut, modell='6581', szolam=None):
    import numpy as np, soundfile as sf
    from datetime import timedelta
    from pyresidfp import SoundInterfaceDevice as S
    from pyresidfp.sound_interface_device import ChipModel
    from pyresidfp.registers import WritableRegister
    W = {w.value: w for w in WritableRegister}
    s = S(model=ChipModel.MOS6581 if modell == '6581' else ChipModel.MOS8580, clock_frequency=985248., sampling_frequency=44100.); o = []
    for r in reg:
        for a, x in enumerate(r):
            if szolam is not None and a in (4, 11, 18) and a != 4 + 7 * szolam: x &= 0x0f & 0xfe
            s.write_register(W[a], x)
        o += s.clock(timedelta(seconds=19656 / 985248))
    a = np.array(o, dtype=np.float64) / 32768; sf.write(ut, a, 44100, subtype='PCM_16'); return a
def atvesz(V, inst, N, utes, cut, res, felul):
    """regi lejatszora irt szolamok (hangszer, hang, hossz) atvetele. felul: {regi nev: uj hangszer vagy (elso, kotott)}: a kotott alak az eltero magassagu kovetkezo hangokra jar"""
    d = Dal(N, [0] * 4, utes, {})
    for q, i in inst.items():
        w = [x for x in i['wt'] if x[0] != 'L']; l = [k for a, k in i['wt'] if a == 'L'][0]; s = i['pws'] // 16 * 16 or (8 if i['pws'] else 0)
        d.inst[q] = I(i['ad'], i['sr'], w, l, (i['pw'] >> 8) & 15 | (i['pw'] >> 4 & 15) << 4, min(s, 0x70), '' if i['vib'] == 250 else 'szuper' if i['vib'] == 251 else 'vib')
    for v in range(3):
        t, elo = 0, None
        for q, k, l in V[v]:
            u = felul.get(q, q)
            if isinstance(u, tuple): u, kot = u; ki = kot if elo not in (None, k) else u; elo = k
            else: ki = u; elo = None
            d.v[v][t] = (ki, k); t += l
    d.cut[:utes + 1] = cut[:utes + 1]; d.res[:utes + 1] = res[:utes + 1]; return d
