"""suprem.py: S stilus, "Supremacy" hangulat sajat hangszerelessel (a jatek zenejebol egyetlen hang sincs benne).
Terv: ritkas, maganyos zenedoboz moll akkordokon -> vagtato basszus, szeles arpeggiok, hosies zaras. Dallamok: Up on the Housetop, Deck the Halls, Csendes ej (kozkincs)."""
from stilus import *
I2 = {
  'DOBOZ': I(0x09, 0x4A, [(0x11, 36), (0x11, 24), (0x41, 12)], 2, 0x33, 0x08, 'vibl'),                                  # zenedoboz
  'DOBV':  I(0x08, 0x09, [(0x41, 12)], 0, 0x22, 0x08, b='vibl'),                                                          # a visszhangja
  'HOS':   I(0x18, 0xCA, [(0x41, 12), (0x41, 0), (0x41, 0)], 2, 0x33, 0x18, 'vib'),                          # hosies, lebego impulzus
  'HOSL':  I(0x18, 0xCA, [(0x41, 0)], 0, 0x33, 0x18, 'vib', leg=1),
  'HOSV':  I(0x07, 0x47, [(0x41, 0)], 0, 0x22, 0x10, 'szuper2'),
  'GORD':  I(0x05, 0x46, [(0x41, 12), (0x41, 0)], 1, 0x55, 0x20, 'szuper2', flt=40),                          # gordulo tort akkord
  'GORF':  I(0x05, 0x65, [(0x21, 12), (0x21, 0), (0x41, 0)], 2, 0x44, 0x20, 'szuper2', flt=90),
  'UR':    I(0x5A, 0x7B, [(0x21, 0), (0x41, 0)], 1, 0x44, 0x08, 'szuper2'),                                    # mely, lassu szonyeg
  'URO':   I(0x5A, 0xBB, [(0x21, 0), (0x41, 12)], 1, 0x44, 0x08, 'szuper2'),
}
for q in KEP: I2['LEB' + q] = I(0x6A, 0x9B, arp(q, 0x41, 2), 0, 0x66, 0x08, 'szuper2', flt=20)
I2['CSUR'] = I(0x08, 0xAB, [(0x81, D(94)), (0x11, 43), (0x11, 43), (0x11, 48), (0x11, 48), (0x11, 48), (0x11, 36), (0x21, 0), (0x41, 0)], 8, 0x44, 0x08, 'szuper2', flt=150)   # csengo csillanas, alatta a basszus tovabb szol
INST.update(I2)
DAL_H = ('DOBOZ', 'HOS', 'HOSL')
ER = [0, 2, 1, 2, 3, 2, 1, 2]
def tort(d, b0, ak, inst, lep=.25, sor=ER, lo=48, sk=lambda i: False):
    """tort akkord: egy hang/lepes, 2 negyedenkent uj akkord; 3 = az alaphang egy oktavval feljebb"""
    m = round(2 / lep)
    for i in range(len(ak) * m):
        r, q = akk(ak[i // m]); t = KEP[q] + (KEP[q][0] + 12,)
        if not sk(i): d.tesz(1, b0 + i * lep, inst, ala(r, lo) + t[sor[i % len(sor)]])
def mely(d, b0, ak, l=2):
    """hosszu mely hangok, az azonosak osszevonva"""
    e = None
    for i, c in enumerate(ak):
        g = 24 + akk(c)[0]; g += 12 * (g < 28)
        if g != e: d.tesz(2, b0 + i * l, 'UR', g)
        e = g
def vagta(d, b0, ak, hm):
    kd(d, b0, ak, ['Kob.Sob.KobKSob.', 'Kob.SobKKob.Soh.'] if hm else ['K.boS.boK.boS.bo', 'K.boS.boKKboS.ho'], 'K.b.S.S.Stt.SSS.' if hm else 'K.boS.boS.SStttT')
# hm: a hoember lengo ritmusa (13 + 7 kocka)
def ketresz(N, racs, m1, m2, c1, c2, zaro, tr, eloszo, cim, hm):
    """2 utem bevezeto, 8 utem ritkas, 8 utem teljes, 2 utem zaras"""
    d = Dal(N, racs, 80, INST); V = ['DOBV', 'DOBV']
    dallam(d, 0, eloszo, 'DOBOZ'); mely(d, 0, c1[:2], 4); d.v[1].setdefault(0, None)
    tort(d, 4, [c1[1]] * 2, 'GORD', .5, lo=41)
    dallam(d, 8, m1, 'DOBOZ', 0, V); mely(d, 8, c1)
    tort(d, 8, c1[:8], 'GORD', .5, lo=41); tort(d, 24, c1[8:], 'GORD', .25, lo=41)
    for x in ((0, .5, 1, 1.5) if hm else (0, .5, 1, 1.25, 1.5, 1.75)): d.tesz(2, 38 + x, 'PERGO' if x >= 1 else 'TOM', 40 if x >= 1 else 36)
    dallam(d, 40, m2, 'HOS', 0, ['HOSV', 'HOSV'], 'HOSL')
    tort(d, 40, c2, 'GORF', .25, [0, 1, 2, 3, 2, 1, 2, 1]); vagta(d, 40, c2, hm)
    a, q = zaro; dallam(d, 72, a, 'HOS', 0, None, 'HOSL')
    for i, c in enumerate(q): r, z = akk(c); d.tesz(1, 72 + i * 2, 'KO' + z, ala(r, 45)); g = 24 + r; d.tesz(2, 72 + i * 2, 'KB', g + 12 * (g < 28))
    d.szuro(0, 8, lambda b: 20 + 3 * b, 0xC6); d.szuro(8, 40, lambda b: 50 + 26 * math.sin((b - 6) * math.pi / 16) + b * .4, 0xA6)
    d.szuro(40, 72, hullam(66, 26, 8), 0x96); d.szuro(72, 81, lambda b: 100 - 7 * b, 0x86); return d
HS1 = 'Am C F C F C G G Am Am F C Dm Em G Am'.split(); HS2 = 'Dm F C Am Dm A# C Am Em Am F Dm C Am G G#'.split()
DS1 = 'Dm Am A# F Gm F C Dm Dm Am A# F Gm Dm C A#'.split(); DS2 = 'Gm C F C Am Dm Am F F C A# F A# F C C#'.split()
def varosS(): return ketresz(22, [0, 6, 11, 17], H1, H2, HS1, HS2, ('D5:2 C5:6', ['A#', 'C', 'C', 'C']), 0, 'E5:1.5 D5:.5 C5:2 -:4', '', False)
def hoemberS(): return ketresz(20, [0, 7, 13, 17], AS + AS, BS + AV, DS1, DS2, ('G4:2 A4:2 F4:4', ['D#', 'F', 'F', 'F']), 0, 'C5:1.5 A#4:.5 A4:2 -:4', '', True)
def gyertyaS():
    b2 = lambda t: t.replace('Bb', 'A#').replace('Eb', 'D#')
    A1 = b2('F4:1.5 G4:.5 F4:1 D4:3 F4:1.5 G4:.5 F4:1 D4:3 C5:2 C5:1 A4:3 Bb4:2 Bb4:1 F4:3'); A3 = b2('C5:2 C5:1 Eb5:1.5 C5:.5 A4:1 Bb4:3 D5:3 Bb4:1 F4:1 D4:1 F4:1.5 Eb4:.5 C4:1 Bb3:6')
    C1 = 'A#^ Gm7 D#^ Gm F F7 Gm7 A#^'.split(); C3 = 'F F7 Gm D#^ A# F7 D#^ A#'.split(); d = Dal(32, [0, 8, 16, 24], 60, INST); V = ['DOBV', 'DOBV']
    def kis(b0, ak, lep, inst, sor):
        for u, c in enumerate(ak):
            r, q = akk(c); t = KEP[q] + (KEP[q][0] + 12,); g = 24 + r; d.tesz(2, b0 + u * 3, 'UR', g + 12 * (g < 28))
            for i in range(round(3 / lep)): d.tesz(1, b0 + u * 3 + i * lep, inst, ala(r, 43) + t[sor[i % len(sor)]])
    dallam(d, 0, 'A#4:1.5 A4:.5 F4:4', 'DOBOZ'); kis(0, ['Gm', 'A#^'], .5, 'GORD', [0, 1, 2, 3, 2, 1])
    dallam(d, 6, A1, 'DOBOZ', 0, V); kis(6, C1, .5, 'GORD', [0, 1, 2, 3, 2, 1])
    dallam(d, 30, A3, 'HOS', 0, ['HOSV', 'HOSV'], 'HOSL'); kis(30, C3, .25, 'GORD', [0, 1, 2, 3, 2, 1, 0, 2, 1, 3, 2, 1])
    dallam(d, 54, 'D5:1 F5:1 A#5:4', 'DOBOZ'); d.tesz(1, 54, 'LEB', n('A#2')); d.tesz(2, 54, 'UR', n('A#2'))
    d.szuro(0, 30, lambda b: 30 + 22 * math.sin(b * math.pi / 12) ** 2 + b * .3, 0xC6); d.szuro(30, 54, hullam(56, 26, 12), 0xB6); d.szuro(54, 61, lambda b: 60 - 7 * b, 0xB6); return d

# ===================== teljes jelenetek =====================
def konnyu(d, b0, ak):
    """konnyebb vagta: feltempos labdob es pergo, tort oktavbasszus"""
    kd(d, b0, ak, ['K.b.b.b.S.b.b.o.', 'K.b.b.K.S.b.b.o.'], 'K.b.b.b.S.S.SttT')
def varos():
    """32 utem, 22 kocka/negyed: 4 bevezeto a fust folott, 8 ritkas, 8 konnyu vagta, 8 teljes D-durban, 4 zaras a katedralisnal"""
    d = Dal(22, [0, 6, 11, 17], 128, INST); V = ['DOBV', 'DOBV']; c = ['Am', 'F', 'C', 'G']
    dallam(d, 0, 'E5:1.5 D5:.5 C5:2 A4:4 G4:1 A4:1 C5:2 D5:4', 'DOBOZ', 0, V); mely(d, 0, c, 4); d.v[1].setdefault(0, None)
    tort(d, 4, ['F', 'F', 'C', 'C', 'G', 'G'], 'GORD', .5, lo=41)
    dallam(d, 16, H1, 'DOBOZ', 0, V); mely(d, 16, HS1); tort(d, 16, HS1[:8], 'GORD', .5, lo=41); tort(d, 32, HS1[8:], 'GORD', .25, lo=41)
    for b in range(24, 46, 4): g = 24 + akk(HS1[(b - 16) // 2])[0]; d.tesz(2, b, 'CSUR', g + 12 * (g < 28))      # kemenybe eso ajandekok (varos/tools/gen.py, TAL)
    for x in (0, .5, 1, 1.25, 1.5, 1.75): d.tesz(2, 46 + x, 'PERGO' if x >= 1 else 'TOM', 40 if x >= 1 else 36)
    c2 = HS2[:14] + ['C', 'Am']; dallam(d, 48, H2, 'HOS', 0, ['HOSV', 'HOSV'], 'HOSL'); tort(d, 48, c2, 'GORD', .25, [0, 1, 2, 3, 2, 1, 2, 1], 45); konnyu(d, 48, c2)
    c3 = trch(HS2, 2); dallam(d, 80, H2, 'HOS', 2, ['HOSV', 'HOSV'], 'HOSL'); tort(d, 80, c3, 'GORF', .25, [0, 1, 2, 3, 2, 1, 2, 1]); vagta(d, 80, c3, False)
    dallam(d, 112, 'F#4:1 F#4:1 A4:2 A4:4 F#4:1 E4:1 D4:2 D4:4', 'DOBOZ', 0, None)
    d.tesz(1, 112, 'LEB', n('D3')); d.tesz(1, 116, 'LEBm', n('B2')); d.tesz(1, 120, 'LEB', n('D3'), 8); d.tesz(2, 112, 'UR', n('D2')); d.tesz(2, 116, 'UR', n('B1')); d.tesz(2, 120, 'UR', n('D2'), 7)
    d.szuro(0, 16, lambda b: 14 + 2.6 * b, 0xC6); d.szuro(16, 48, lambda b: 48 + 24 * math.sin((b - 6) * math.pi / 16) + b * .5, 0xA6); d.szuro(48, 80, hullam(56, 20, 8), 0xA6)
    d.szuro(80, 112, hullam(68, 28, 8), 0x96); d.szuro(112, 129, lambda b: 84 - 4 * b, 0xA6); return d
def gyertya():
    """Csendes ej, 3/4, 87 negyed x 32 kocka: 6 bevezeto, 24 + 12 + 12 + 24 dallam, 9 zaras. Dob nincs."""
    b2 = lambda t: t.replace('Bb', 'A#').replace('Eb', 'D#')
    A1 = b2('F4:1.5 G4:.5 F4:1 D4:3 F4:1.5 G4:.5 F4:1 D4:3 C5:2 C5:1 A4:3 Bb4:2 Bb4:1 F4:3'); A2 = b2('G4:2 G4:1 Bb4:1.5 A4:.5 G4:1 F4:1.5 G4:.5 F4:1 D4:3'); A3 = b2('C5:2 C5:1 Eb5:1.5 C5:.5 A4:1 Bb4:3 D5:3 Bb4:1 F4:1 D4:1 F4:1.5 Eb4:.5 C4:1 Bb3:6')
    C1 = 'A#^ Gm7 D#^ Gm F F7 Gm7 A#^'.split(); C2 = 'D#^ Gm A#^ Gm7'.split(); C2b = 'D#^ Cm7 Dm7 Gm7'.split(); C3 = 'F F7 Gm D#^ A# F7 D#^ A#'.split(); d = Dal(32, [0, 8, 16, 24], 87, INST); V = ['DOBV', 'DOBV']; S6 = [0, 1, 2, 3, 2, 1]
    def kis(b0, ak, lep=.5, sor=S6):
        for u, c in enumerate(ak):
            r, q = akk(c); t = KEP[q] + (KEP[q][0] + 12,); g = 24 + r; d.tesz(2, b0 + u * 3, 'UR', g + 12 * (g < 28))
            for i in range(round(3 / lep)): d.tesz(1, b0 + u * 3 + i * lep, 'GORD', ala(r, 43) + t[sor[i % len(sor)]])
    dallam(d, 0, 'A#4:1.5 A4:.5 F4:4', 'DOBOZ'); kis(0, ['Gm', 'A#^']); dallam(d, 6, A1, 'DOBOZ', 0, V); kis(6, C1); dallam(d, 30, A2, 'DOBOZ', 0, V); kis(30, C2)
    dallam(d, 42, A2, 'HOS', 0, ['HOSV', 'HOSV'], 'HOSL'); kis(42, C2b, .25, [0, 1, 2, 3, 2, 1, 0, 2, 1, 3, 2, 1]); dallam(d, 54, A3, 'HOS', 0, ['HOSV', 'HOSV'], 'HOSL'); kis(54, C3, .25, [0, 1, 2, 3, 2, 1, 0, 2, 1, 3, 2, 1])
    dallam(d, 78, 'F5:1.5 D5:.5 A#4:4', 'DOBOZ'); d.tesz(0, 84, 'DOBV', n('A#4')); d.tesz(1, 78, 'LEB', n('A#2'), 8); d.tesz(2, 78, 'UR', n('A#1'), 8)
    d.szuro(0, 42, lambda b: 28 + 22 * math.sin(b * math.pi / 12) ** 2 + b * .3, 0xC6); d.szuro(42, 78, hullam(54, 24, 12), 0xB6); d.szuro(78, 88, lambda b: 56 - 5 * b, 0xB6); return d
# --- Jingle Bells (J. Pierpont, 1857, kozkincs). 1 negyed = 22 kocka, 112 negyed; a kotta negyede itt fel negyed
JV = 'C4:.5 A4:.5 G4:.5 F4:.5 C4:1.5 C4:.25 C4:.25 C4:.5 A4:.5 G4:.5 F4:.5 D4:2 D4:.5 A#4:.5 A4:.5 G4:.5 E4:2 C5:.5 C5:.5 A#4:.5 G4:.5 A4:2 '
J1 = 'A4:.5 A4:.5 A4:1 A4:.5 A4:.5 A4:1 A4:.5 C5:.5 F4:.75 G4:.25 A4:2 A#4:.5 A#4:.5 A#4:.75 A#4:.25 A#4:.5 A4:.5 A4:.5 A4:.25 A4:.25 '
JR = J1 + 'A4:.5 G4:.5 G4:.5 A4:.5 G4:1 C5:1 ' + J1 + 'C5:.5 C5:.5 A#4:.5 G4:.5 F4:2 '
CV = 'Dm F Dm A# Gm Am C F'.split(); CR1 = 'F Dm A#^ F Gm F Gm C F Dm A#^ Dm Gm F C Dm'.split(); CR2 = 'Dm F A#^ Am Gm Dm G C Dm F A#^ F Gm Dm C C#'.split()
def fa():
    """karacsonyfa: 16 bevezeto (a szoba elsotetul, gyulnak a fenyek), 16 versszak, 32 refren konnyu vagtaval, 32 refren teljes (a fenyek lerepulnek), 16 zaras"""
    d = Dal(22, [0, 6, 11, 17], 140, INST); V = ['DOBV', 'DOBV']
    dallam(d, 0, 'F4:1 A4:1 C5:1.5 A4:.5 F4:1 A4:1 C5:2 A#4:1 A4:1 G4:1.5 F4:.5 E4:1 G4:1 C5:2', 'DOBOZ', 0, V); mely(d, 0, ['F', 'Dm', 'Gm', 'C'], 4); d.v[1].setdefault(0, None)
    tort(d, 4, 'Dm Dm Gm Gm C C'.split(), 'GORD', .5, lo=41)
    dallam(d, 16, JV, 'DOBOZ', 0, V); mely(d, 16, CV); tort(d, 16, CV, 'GORD', .25, lo=41)
    for x in (0, .5, 1, 1.25, 1.5, 1.75): d.tesz(2, 30 + x, 'PERGO' if x >= 1 else 'TOM', 40 if x >= 1 else 36)
    dallam(d, 32, JR, 'HOS', 0, ['HOSV', 'HOSV'], 'HOSL'); tort(d, 32, CR1, 'GORD', .25, [0, 1, 2, 3, 2, 1, 2, 1], 45); konnyu(d, 32, CR1)
    dallam(d, 64, JR, 'HOS', 0, ['HOSV', 'HOSV'], 'HOSL'); tort(d, 64, CR2[:8], 'GORF', .25, [0, 1, 2, 3, 2, 1, 2, 1]); tort(d, 80, CR2[8:], 'GORF', .25, [0, 1, 2, 3, 2, 1, 2, 1], 55); vagta(d, 64, CR2, False)
    dallam(d, 96, 'C5:1 C5:1 A#4:1 G4:1 F4:4 F5:1 C5:1 A4:1 C5:1 F4:4', 'DOBOZ')
    for b, c in ((96, 'Dm'), (98, 'C'), (100, 'F'), (104, 'A#'), (108, 'F')): r, q = akk(c); d.tesz(1, b, 'LEB' + q, ala(r, 41)); g = 24 + r; d.tesz(2, b, 'UR', g + 12 * (g < 28))
    # 112-tol: a forgo fenygyuru alatt, amig a kovetkezo jelenet tolt; egyre ritkabb csengok, a vegen kitartott F-C
    dallam(d, 112, '-:2 F4:2 C5:2 A4:2 D5:3 C5:3 A4:4 F4:4', 'DOBOZ', 0, V)
    for b, c in ((112, 'Dm'), (118, 'A#'), (124, 'F')): r, q = akk(c); d.tesz(1, b, 'LEB' + q, ala(r, 41)); g = 24 + r; d.tesz(2, b, 'UR', g + 12 * (g < 28))
    d.szuro(0, 16, lambda b: 14 + 2.6 * b, 0xC6); d.szuro(16, 32, lambda b: 44 + 2 * b, 0xA6); d.szuro(32, 64, hullam(56, 20, 8), 0xA6); d.szuro(64, 96, hullam(68, 28, 8), 0x96); d.szuro(96, 141, lambda b: 84 - 4 * b if b < 12 else 36 + 8 * math.sin(b * math.pi / 8), 0xA6); return d
