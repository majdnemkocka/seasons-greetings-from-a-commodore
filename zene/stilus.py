"""stilus.py: a varos es a hoember valaszthato zeneje. Valasztas: zene/stilus.txt ("varos eredeti", "hoember K"...) vagy a STILUS_VAROS, STILUS_HOEMBER kornyezeti valtozo.
K: electro hangzas kozkincs dallammal (Up on the Housetop, Deck the Halls), S: suprem.py, eredeti: a jelenet sajat, regi zeneje (nem itt, hanem a jelenet zene_regi.py-jaban).
A szakasz() B, C es D hangszerelese (lo-fi, szimfonikus metal, prog-rock) megmaradt, de dallam nem tartozik hozzajuk."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zlib2 import *
# --- dallamok (kozkincs; egy lepes = negyed)
H1 = 'G4:1 G4:.5 A4:.5 G4:1 E4:1 C4:1 E4:1 G4:2 A4:1 A4:1 G4:1 E4:1 D4:1 G4:1 G4:2 G4:1 G4:.5 A4:.5 G4:1 E4:.5 D4:.5 C4:1 E4:1 G4:2 A4:1 A4:.5 A4:.5 G4:.5 G4:.5 E4:1 D4:1 G4:1 C4:2'
H2 = 'F4:1 F4:1 A4:2 G4:1 G4:.5 G4:.5 E4:2 D4:1 F4:1 F4:2 E4:1 G4:.5 G4:.5 C4:1 E4:1 G4:1 G4:.5 A4:.5 G4:1 E4:1 F4:1 G4:1 A4:2 G4:1 G4:.5 A4:.5 G4:1 E4:.5 E4:.5 D4:1 G4:1 C4:2'
A12 = 'C5:1.5 A#4:.5 A4:1 G4:1 F4:1 G4:1 A4:1 F4:1 '
AS = A12 + 'G4:.5 A4:.5 A#4:.5 G4:.5 A4:1.5 G4:.5 F4:1 E4:1 F4:2 '
BS = 'G4:1.5 A4:.5 A#4:1 G4:1 A4:1.5 A#4:.5 C5:1 G4:1 A4:.5 B4:.5 C5:1 D5:.5 E5:.5 F5:1 E5:1 D5:1 C5:2 '
AV = A12 + 'D5:.5 D5:.5 D5:.5 D5:.5 C5:1.5 A#4:.5 A4:1 G4:1 F4:2 '
# --- akkordok felutemenkent
CH_H = ['C C Am Am F C G G C C Am Am F C G C'.split(), 'F F C C G G Am Am C C F F C Am G C'.split()]
CH_D = ['F F Dm F C7 F C7 F F F Dm F C7 F C7 F'.split(), 'C7 C7 F C F C G7 C F F Dm F A# F C7 F'.split()]
KEP = {'': (0, 4, 7), 'm': (0, 3, 7), '7': (0, 4, 10), '^': (4, 7, 11), 'm7': (3, 7, 10)}        # ^ = nagy szeptim; a basszus adja az alaphangot
def akk(c):
    a = c[:2] if c[1:2] == '#' else c[:1]; q = c[len(a):]; return NOTE[a], q
def ala(pc, lo): return lo + (pc - lo) % 12                  # legkozelebbi ilyen hang lo folott
def arp(q, w=0x41, m=1): return [(w, s) for s in KEP[q] for _ in range(m)]
INST = {
  # dallam
  'PENG':  I(0x08, 0x6A, [(0x21, 12), (0x41, 0), (0x41, 0)], 2, 0x44, 0x18, 'vib'),
  'SZUP':  I(0x08, 0xCA, [(0x81, D(88)), (0x21, 12), (0x21, 0), (0x21, 12), (0x21, 0)], 3, 0x88, 0, 'szuper'),
  'SZUPL': I(0x08, 0xCA, [(0x21, -1), (0x21, 0), (0x21, 12), (0x21, 0)], 2, 0x88, 0, 'szuper', leg=1),
  'VISSZ': I(0x07, 0x37, [(0x41, 0)], 0, 0x33, 0x10, 'szuper2'),
  'VISS2': I(0x06, 0x15, [(0x41, 0)], 0, 0x22, 0x10, 'szuper2'),
  'KLAR':  I(0x28, 0xA8, [(0x41, 0)], 0, 0x07, 0x08, 'be'),
  'KLARL': I(0x28, 0xA8, [(0x41, -1), (0x41, 0)], 1, 0x07, 0x08, 'vib', leg=1),
  'TROMB': I(0x17, 0xB8, [(0x21, -2), (0x21, -1), (0x21, 0), (0x41, 0)], 2, 0x55, 0x18, 'vib'),
  'EPI':   I(0x09, 0x59, [(0x15, 24), (0x41, 0), (0x41, 0)], 2, 0x66, 0x10, 'vibl'),
  'VIBRA': I(0x0A, 0x0A, [(0x11, 24), (0x11, 12), (0x41, 0), (0x11, 0)], 3, 0x44, 0x08, 'vibl'),
  'CSENG': I(0x09, 0x0A, [(0x15, 24), (0x15, 24), (0x15, 12), (0x11, 12)], 2, b='vibl'),
  # basszus es dob (3. szolam)
  'BASSZ': I(0x08, 0xA6, [(0x21, 12), (0x21, 0), (0x41, 0)], 1, 0x44, 0x20),
  'BASZ8': I(0x07, 0x85, [(0x81, D(92)), (0x21, 12), (0x41, 12)], 1, 0x55, 0x20),       # a felso oktav cintanyerral indul
  'MELY':  I(0x09, 0xB8, [(0x41, 12), (0x41, 0), (0x21, 0)], 1, 0x55, 0x10),
  'SETAL': I(0x08, 0x76, [(0x41, 12), (0x21, 0), (0x41, 0), (0x11, 0)], 2, 0x55, 0x10),
  'LAB':   I(0x08, 0xE7, [(0x81, D(66)), (0x41, D(47)), (0x41, D(39)), (0x11, D(33)), (0x11, D(28)), (0x11, D(24)), (0x11, D(21)), (0x10, D(19))], 7, duck=48),
  'PERGO': I(0x08, 0xD8, [(0x81, D(78)), (0x41, D(50)), (0x41, D(45)), (0x81, D(74)), (0x81, D(80)), (0x80, D(76)), (0x80, D(82))], 5, duck=24),
  'PERGL': I(0x07, 0x99, [(0x81, D(72)), (0x11, D(48)), (0x81, D(66)), (0x80, D(70)), (0x80, D(64))], 3),
  'CIN':   I(0x03, 0x03, [(0x81, D(95)), (0x80, D(93))], 1),
  'NYITC': I(0x07, 0x07, [(0x81, D(95)), (0x81, D(92)), (0x80, D(95))], 1),
  'KATT':  I(0x01, 0x01, [(0x81, D(84)), (0x40, D(84))], 1),
  'SOPOR': I(0xA8, 0x88, [(0x81, D(k)) for k in range(62, 94)], 31),
}
for q in KEP:
    INST['ST' + q] = I(0x07, 0x86, [(0x21, 12)] + arp(q, 0x21) + [(0x41, KEP[q][0] + 12)], 1, 0x66, 0x20, 'szuper2', flt=110)
    INST['SH' + q] = I(0x07, 0x86, [(0x81, D(95))] + arp(q, 0x21) + [(0x41, KEP[q][0] + 12)], 1, 0x66, 0x20, 'szuper2', flt=140)
    INST['TW' + q] = I(0x06, 0x45, arp(q, 0x41), 0, 0x33, 0x20, flt=80)
    INST['EP' + q] = I(0x09, 0x69, [(0x11, 24)] + arp(q, 0x41, 2), 1, 0x66, 0x10, 'szuper2', flt=60)
    INST['PA' + q] = I(0x9A, 0x8A, arp(q, 0x41, 2), 0, 0x55, 0x08, 'szuper2')
def dallam(d, b0, t, inst, tr=0, vissz=None, legato=None):
    """dallam; a hosszu hangok vege helyett ket elhalkulo visszhang (3/16 kesleltetes)"""
    elo = None
    for p, k, l in seq(t):
        q = legato if legato and elo not in (None, k) else inst        # kotott hang: nincs ujraindulo burkolo, nincs res az uteseken
        d.tesz(0, b0 + p, q, k + tr); elo = k
        if vissz and l >= 2:
            r = l - 1.25 if l < 3 else 1.75
            for i, q in enumerate(vissz):
                x = p + r + .75 * i
                if x + .5 <= p + l: d.tesz(0, b0 + x, q, k + tr); elo = None
            if l >= 4 and vissz: d.tesz(0, b0 + p + 3.5, 'CSEND', 0)
    d.v[0].setdefault(d.f(b0 + sum(float(w.split(':')[1]) for w in t.split())), None)
# --- A stilus, egyenes: negy lab, egyuttes szuro-pumpa, szinkopas akkordok
def a_dob(d, b0, ak, nagy, tr=0):
    U = len(ak) // 2
    for u in range(U):
        for j in range(4):
            b = b0 + u * 4 + j; g = 24 + (akk(ak[u * 2 + j // 2])[0] + tr) % 12; g += 12 * (g < 28)
            toltes = u % 8 == 7 and nagy and j >= 2
            if toltes:
                for s in (0, .25, .5, .75) if j == 3 else (0, .5, .75): d.tesz(2, b + s, 'PERGO', 40)
                continue
            d.tesz(2, b, 'PERGO' if j % 2 else 'LAB', 40)
            d.tesz(2, b + .5, 'BASZ8' if nagy else 'BASSZ', g)
            if nagy or j == 3: d.tesz(2, b + .75, 'BASSZ', g + (12 if j == 3 else 0))
def a_akk(d, b0, ak, minta, tr=0):
    for u in range(len(ak) // 2):
        m = minta[u % len(minta)]
        for s, c in enumerate(m):
            if c == '.': continue
            r, q = akk(ak[min(len(ak) - 1, u * 2 + (s + (s % 8 == 7)) // 8)])          # a nyolcad vegi utes mar a kovetkezo akkord
            if c == '-': d.tesz(1, b0 + u * 4 + s / 4, 'CSEND', 0)
            else: d.tesz(1, b0 + u * 4 + s / 4, {'x': 'ST', 'h': 'SH', 't': 'TW'}[c] + q, ala(r + tr, 49 if c != 't' else 53))
# --- A stilus, swing: setalo basszus, utana electro; kontrakkordok a 2. es 4. utesen
def s_also(d, b0, ak, nagy):
    for u in range(len(ak) // 2):
        for j in range(4):
            b = b0 + u * 4 + j; r, q = akk(ak[u * 2 + j // 2]); g = 24 + r; g += 12 * (g < 28)
            kov = akk(ak[min(len(ak) - 1, u * 2 + j // 2 + 1)])[0]
            k = g if j % 2 == 0 else g + (KEP[q][1] if len(set(ak[u * 2:u * 2 + 2])) > 1 else KEP[q][2] if j == 1 else 9)
            if k > 45: k -= 12
            if nagy:
                if u % 8 == 7 and j >= 2:
                    for s in (0, .25, .5, .75) if j == 3 else (0, .5): d.tesz(2, b + s, 'PERGO', 40)
                    continue
                d.tesz(2, b, 'PERGO' if j % 2 else 'LAB', 40); d.tesz(2, b + .5, 'BASZ8' if j % 2 else 'BASSZ', k if j % 2 else g)
            else:
                d.tesz(2, b, 'SETAL', k)
                if j % 2: d.tesz(2, b + .5, 'CIN' if u % 4 != 3 else 'PERGL', 40)
                elif u % 2 and j == 2: d.tesz(2, b + .5, 'SETAL', g + 12 if g < 34 else g)
def s_akk(d, b0, ak, nagy):
    for u in range(len(ak) // 2):
        for j in range(4):
            b = b0 + u * 4 + j; r, q = akk(ak[u * 2 + j // 2]); k = ala(r, 49)
            if nagy:
                d.tesz(1, b, 'CSEND', 0); d.tesz(1, b + .5, 'SH' + q, k)
                if (u + j) % 4 == 1: d.tesz(1, b + .25, 'ST' + q, k)
            elif j % 2:
                d.tesz(1, b, 'SH' + q, k, .5)
                if u % 2 and j == 3: d.tesz(1, b + .5, 'ST' + q, k, .5)
# --- B stilus: lo-fi, feltempo dob, szeptimakkordok, szurt elektromos zongora
def b_dob(d, b0, ak, nagy):
    for u in range(len(ak) // 2):
        b = b0 + u * 4; g = [24 + akk(c)[0] + 12 * (akk(c)[0] < 4) for c in ak[u * 2:u * 2 + 2]]
        d.tesz(2, b, 'LAB', 40); d.tesz(2, b + .5, 'MELY', g[0]); d.tesz(2, b + 1.5, 'CIN', 40)
        if u % 2: d.tesz(2, b + 1.75, 'LAB', 40)
        else: d.tesz(2, b + 1.75, 'MELY', g[0])
        d.tesz(2, b + 2, 'PERGL', 40); d.tesz(2, b + 2.5, 'MELY', g[1]); d.tesz(2, b + 3.5, 'CIN', 40)
        if nagy:
            d.tesz(2, b + 1, 'CIN', 40); d.tesz(2, b + 1.25, 'MELY', g[0] + 12 if g[0] < 34 else g[0]); d.tesz(2, b + 3, 'LAB' if u % 2 == 0 else 'CIN', 40); d.tesz(2, b + 3.25, 'MELY', g[1])
            if u % 4 == 3:
                for s in (3.25, 3.5, 3.75): d.tesz(2, b + s, 'CIN' if s < 3.5 else 'PERGL', 40)
def b_akk(d, b0, ak, nagy):
    for u in range(len(ak) // 2):
        b = b0 + u * 4
        for h in (0, 1):
            r, q = akk(ak[u * 2 + h]); k = ala(r, 45)
            if h and ak[u * 2] == ak[u * 2 + 1]: d.tesz(1, b + 2.5, 'EP' + q, k, df=3)
            else: d.tesz(1, b + h * 2, 'EP' + q, k, df=4)
            if nagy: d.tesz(1, b + h * 2 + (1.5 if h else .75), 'EP' + q, k, df=2)
# --- C: szimfonikus metal, D: prog-rock. A dob es a basszus egy szolam: a dob par kockaja utan a basszus hangja szol tovabb
KEP['5'] = (0, 7, 12)
_b = lambda dob, hu=0x21: [(w, k) for w, k in dob] + [(hu, 0), (0x41, 0)]
_l = lambda dob: [(0x81, D(66)), (0x41, D(47)), (0x41, D(37)), (0x11, D(30))] if dob == 'K' else [(0x81, D(80)), (0x41, D(51)), (0x81, D(74)), (0x81, D(79)), (0x80, D(84))]
INST.update({
  'KB': I(0x08, 0xD6, _b(_l('K')), 4, 0x55, 0x20, duck=20), 'KBR': I(0x07, 0xB4, _l('K')[:3] + [(0x21, 0)], 3, 0x55, 0x20),
  'SB': I(0x08, 0xE7, _b(_l('S')), 5, 0x55, 0x20, duck=12), 'CB': I(0x0A, 0xB6, [(0x81, D(95)), (0x81, D(90)), (0x81, D(93)), (0x21, 0), (0x81, D(95)), (0x21, 0), (0x21, 0)], 5, 0x55, 0x20),
  'HB': I(0x07, 0x95, [(0x81, D(94)), (0x21, 0), (0x41, 0)], 1, 0x55, 0x20), 'BB': I(0x07, 0xA5, [(0x41, 12), (0x21, 0), (0x41, 0)], 1, 0x44, 0x20),
  'TOM': I(0x08, 0xB7, [(0x81, 24), (0x11, 14), (0x11, 9), (0x11, 5), (0x11, 2), (0x11, 0)], 5),
  'GN': I(0x09, 0xC8, [(0x81, D(70)), (0x21, 12), (0x41, 0), (0x41, 7), (0x21, 0), (0x41, 7)], 2, 0x22, 0x20, 'szuper2', flt=130),      # nyitott kvinthang
  'GT': I(0x06, 0x85, [(0x81, D(60)), (0x41, 0), (0x41, 7), (0x41, 0)], 1, 0x22, 0x20, flt=60),                                       # tompitott penget
  'VON': I(0x07, 0x95, [(0x21, 12), (0x21, 0)], 1, 0x44, 0x10, 'szuper2', flt=90),                                                    # vonosfutam
  'GITL': I(0x08, 0xD9, [(0x81, D(82)), (0x21, -1), (0x21, 0), (0x41, 0)], 2, 0x33, 0x18, 'gv'), 'GITK': I(0x08, 0xD9, [(0x41, -1), (0x21, 0), (0x41, 0)], 1, 0x33, 0x18, 'gv', leg=1),
  'IKER': I(0x08, 0xD9, [(0x81, D(82)), (0x21, 12), (0x41, 0), (0x21, 12), (0x21, 0)], 1, 0x33, 0x18, 'gv'), 'IKEK': I(0x08, 0xD9, [(0x21, 11), (0x21, 12), (0x41, 0), (0x21, 12), (0x21, 0)], 1, 0x33, 0x18, 'gv', leg=1),
  'MOOG': I(0x18, 0xC8, [(0x21, -2), (0x21, -1), (0x21, 0), (0x21, 0), (0x41, 0)], 2, 0x44, 0x08, 'gv'), 'MOOK': I(0x18, 0xC8, [(0x21, -1), (0x21, 0), (0x21, 0), (0x41, 0)], 1, 0x44, 0x08, 'gv', leg=1),
})
BEND['gv'] = bend_vib(8, 60, 7); BEND['leslie'] = ([0, 24, 36, 24, 0, -24, -36, -24], 0)
for q in KEP:
    INST['KO' + q] = I(0x3A, 0xBA, [(0x21, s + o) for o in (0, 12) for s in KEP[q]], 0, 0x66, 0x10, 'szuper2')                         # korus es vonosok
    INST['OR' + q] = I(0x07, 0xB5, [(0x81, D(93)), (0x41, KEP[q][0] + 12)] + arp(q, 0x41) + [(0x11, KEP[q][0] + 12), (0x11, KEP[q][2] + 12)], 2, 0x77, 0x10, 'leslie', flt=70)   # Hammond
def kd(d, b0, ak, mintak, toltes='', pedal=None):
    """dob + basszus; K lab, k gyors lab, S pergo, h cin, C beuto, b basszus, t/T tam"""
    for u in range(len(ak) // 2):
        m = toltes if toltes and u % 8 == 7 else mintak[u % len(mintak)]
        for s, c in enumerate(m):
            if c == '.': continue
            g = 24 + (akk(ak[u * 2 + s // 8])[0] if not pedal else pedal[u % len(pedal)]); g += 12 * (g < 28)
            q = {'K': 'KB', 'k': 'KBR', 'S': 'SB', 'h': 'HB', 'C': 'CB', 'b': 'BB', 'o': 'BB', 't': 'TOM', 'T': 'TOM'}[c]
            d.tesz(2, b0 + u * 4 + s / 4, q, {'t': 38, 'T': 33}.get(c, g + 12 * (c == 'o')))
def git(d, b0, ak, mintak):
    for u in range(len(ak) // 2):
        for s, c in enumerate(mintak[u % len(mintak)]):
            r, q = akk(ak[u * 2 + s // 8])
            if c == '-': d.tesz(1, b0 + u * 4 + s / 4, 'CSEND', 0)
            elif c in 'NT': d.tesz(1, b0 + u * 4 + s / 4, 'G' + c, ala(r, 31))
            elif c == 'O': d.tesz(1, b0 + u * 4 + s / 4, 'OR' + q, ala(r, 45))
            elif c == 'P': d.tesz(1, b0 + u * 4 + s / 4, 'KO' + q, ala(r, 45))
            elif c.isdigit(): t = KEP[q]; i = int(c); d.tesz(1, b0 + u * 4 + s / 4, 'VON', ala(r, 53) + t[i % 3] + 12 * (i // 3) - 12 * (ala(r, 53) + t[i % 3] + 12 * (i // 3) > 78))

def trch(ak, tr):
    """akkordnevek transzponalasa"""
    N = list(NOTE); return [N[(NOTE[c[:2] if c[1:2] == '#' else c[:1]] + tr) % 12] + (c[2:] if c[1:2] == '#' else c[1:]) for c in ak]
DECK = [AS + AS, BS + AV]
AKK = {('v', 'K'): CH_H, ('h', 'K'): CH_D}
RACS = {('v', 'K'): [0, 6, 11, 17], ('v', 'A'): [0, 6, 11, 17], ('v', 'B'): [0, 7, 12, 18], ('v', 'C'): [0, 6, 11, 17], ('v', 'D'): [0, 6, 11, 17], ('h', 'C'): [0, 7, 13, 17]}
VI = ['VISSZ', 'VISS2']
def hullam(a, m, p): return lambda b: a + m * math.sin(b * math.pi / p)
def szakasz(d, s, b0, mel, ch, nagy, tr=0):
    """egy versszak (vagy fel) az s = (jelenet, stilus) hangszerelesben; nagy: teljes zenekar"""
    ch = trch(ch, tr); h, st = s; hm = h == 'h'; H = len(ch) * 2; e = b0 + H
    if st == 'A' and not hm:
        dallam(d, b0, mel, 'SZUP' if nagy else 'PENG', tr, VI, 'SZUPL' if nagy else None)
        a_akk(d, b0, ch, ['-.hx-.h.-xh.-.hx', '-.hx-.h.-xh.x.hx'] if nagy else ['t.t..t.t..t..t.t', '..t..t.t..t.tt.t']); a_dob(d, b0, ch, nagy)
        if not nagy:
            for i in range(8): d.tesz(2, e - 2 + i / 4, 'PERGO', 40)
        d.szuro(b0, e, hullam(46, 14, 16) if nagy else lambda b: 34 + 10 * math.sin(b * math.pi / 8) + b * .5, 0xA2 if nagy else 0x82)
    elif st == 'A':
        dallam(d, b0, mel, 'SZUP' if nagy else 'KLAR', tr, VI, 'SZUPL' if nagy else 'KLARL'); s_akk(d, b0, ch, nagy); s_also(d, b0, ch, nagy)
        if not nagy:
            for i in (0, .5, 1, 1.25, 1.5, 1.75): d.tesz(2, e - 2 + i, 'PERGO', 40)
        d.szuro(b0, e, hullam(44, 16, 16) if nagy else 40, 0xA2 if nagy else 0x62)
    elif st == 'B':
        dallam(d, b0, mel, 'KLAR' if nagy else 'EPI', tr, VI, 'KLARL' if nagy else None); b_akk(d, b0, ch, nagy); b_dob(d, b0, ch, nagy); d.szuro(b0, e, hullam(42, 8, 8) if nagy else hullam(34, 6, 8), 0x62 if nagy else 0x52)
    elif st == 'C':
        dallam(d, b0, mel, 'IKER' if nagy else 'GITL', tr, None, 'IKEK' if nagy else 'GITK')
        g = (['N.T.012.345.N.T.', '543.210.N.T.NTT.'] if hm else ['N.TT01234543N.TT', '54323210N.TTNTTT']) if nagy else (['N.T.NTT.NTT.NTT.', 'NTT.NTT.N...NTT.'] if hm else ['N.TTN.TTN.TTNTTT', 'N.TTN.TTN...N.TT'])
        k = (['Ckk.Skk.Kkk.Skk.', 'Kkk.Skk.Kkk.Skk.'] if hm else ['CkkkSkkkKkkkSkkk', 'KkkkSkkkKkkkSkkk']) if nagy else (['Kkk.S.k.Kkk.S.k.', 'Kkk.S.k.K.k.Skk.'] if hm else ['K.kkS.kkK.kkS.kk', 'K.kkS.kkK.k.S.kk'])
        v = nagy and ch[-2:] == trch(['G#', 'A#'], tr); m = ch[:-2] if v else ch                       # hosies zaras: bVI, bVII
        git(d, b0, m, g); kd(d, b0, m, k, 'K.k.S.S.Stt.STT.' if hm else 'K.k.S.S.StttSTTT')
        if v: git(d, e - 4, ch[-2:], ['N...N...N...N...']); kd(d, e - 4, ch[-2:], ['C...S...C...StT.' if hm else 'C...S...C...StTT'])
        d.szuro(b0, e, hullam(92, 12, 8) if nagy else hullam(80, 8, 8), 0x92 if nagy else 0x82)
    else:
        ped = [(x + tr) % 12 for x in (0, 0, 0, 7, 7, 7, 7, 9)]
        dallam(d, b0, mel, 'IKER' if nagy else 'MOOG', tr, None if nagy else VI, 'IKEK' if nagy else 'MOOK')
        git(d, b0, ch, (['O.O.-.O.O.O.-.O.', 'O.O.-.O.-.O.O.O.'] if hm else ['O..O..O.O..O..O.', 'O..O..O.O.OO.OO.']) if nagy else ['..O...O-..O.O...', '..O-..O...O-..O.'])
        kd(d, b0, ch, (['C.b.S.K.K.b.S.o.', 'K.o.S.K.b.K.S.S.'] if hm else ['C.bKb.S.K.bKS.o.', 'K.bKb.S.K.KoS.S.']) if nagy else (['K.b.S.h.K.K.S.b.', 'K.h.S.b.K.o.S.K.'] if hm else ['K.h.S.b.KbK.S.h.', 'K.hoS.b.K.K.S.o.']),
           ('C.C.S.C.S.t.STT.' if nagy else 'K.K.S.t.StS.tTT.' if hm else 'K.K.S.ttSttSttTT'), pedal=None if nagy else ped)
        d.szuro(b0, e, hullam(72, 14, 8) if nagy else hullam(56, 10, 8), 0x72 if nagy else 0x62)
INST.update({
  'GRAM': I(0x09, 0x89, [(0x41, 0)], 0, 0x33, 0x08, 'vib'), 'GRAL': I(0x09, 0x89, [(0x41, 0)], 0, 0x33, 0x08, 'vib', leg=1), 'KARC': I(0x00, 0x02, [(0x81, D(95)), (0x80, D(88))], 1),
  'SIP': I(0x46, 0xA9, [(0x11, k) for k in range(24, 0, -1)] + [(0x10, 0)], 24), 'ESIK': I(0x08, 0xD8, [(0x81, D(60))] + [(0x11, D(k)) for k in (38, 34, 30, 27, 24, 22, 20)] + [(0x10, D(18))], 8, duck=40),
  'HARM': I(0x09, 0x0C, [(0x15, 24), (0x15, 24), (0x15, 12)], 2, b='vibl'), 'SZONY': I(0xAC, 0xAC, [(0x41, 0), (0x41, 0), (0x41, 7), (0x41, 7), (0x41, 12), (0x41, 12)], 0, 0x55, 0x08, 'szuper2'),
  'CSEN3': I(0x05, 0x05, [(0x81, D(94)), (0x15, 36), (0x15, 31)], 1),
})
def szav(t, a, b):
    """a dallam [a,b) negyede"""
    o, p = [], 0.
    for w in t.split():
        l = float(w.split(':')[1])
        if a <= p < b: o.append(w)
        p += l
    return ' '.join(o)
def varos(st):
    """32 utem, 22 kocka/negyed: 4 bevezeto, 8 + 8 versszak, 8 D-durban, 4 zaras a katedralisnal"""
    s = ('v', st); K = st == 'K'; M = [H1, H2]; st = 'A' if K else st; d = Dal(22, RACS[s], 128, INST); c0, c1 = AKK[s]; s = ('v', st)
    # a fust folott: szonyeg, a dallam elso sora csengokon
    d.tesz(1, 0, 'SZONY', 48); d.tesz(2, 0, 'SZONY', 36)
    dallam(d, 0, 'G4:1.5 A4:.5 G4:1 E4:1 C4:1 E4:1 G4:2' if K else 'G4:1.5 A4:1.5 G4:1 E4:2 C5:2 ', 'HARM')
    if st == 'A':
        a_akk(d, 8, c0[:4], ['x..x..x.x.x.x-..'])
        for b in range(4): d.tesz(2, 8 + b, 'LAB', 40); d.tesz(2, 8.5 + b, 'NYITC', 40)
        d.tesz(2, 12, 'LAB', 40); d.tesz(2, 12.5, 'SOPOR', 40)
    elif st == 'B':
        b_akk(d, 8, c0[:4], False)
        for x in (1, 2.5, 3.25, 5): d.tesz(2, 8 + x, 'KATT', 40)
    elif st == 'C': git(d, 8, ['Am', 'Am', 'F', 'G'], ['P.......P.......', 'P.......01234543']); kd(d, 8, ['Am', 'Am', 'F', 'G'], ['C.....t.T.t.C...', 'C.....t.TtttSSSS'], pedal=[9, 5])
    else: git(d, 8, ['C', 'A#', 'F', 'G'], ['O-.O-.O-.O-.O.O.']); kd(d, 8, ['C'] * 4, ['C.....b.b.h.h.h.', 'K.h.b.h.S.StttTT'], pedal=[0])
    if st in 'AB':
        for x in (0, .5, .75): d.tesz(2, 15 + x, 'PERGO' if st == 'A' else 'PERGL', 40)
    dallam(d, 8, 'A4:2 G4:1 E4:1 D4:1 G4:2 -:1' if K else 'A4:1.5 G4:1.5 A4:1 G4:3 -:1', 'HARM', 0, None)
    d.szuro(0, 16, lambda b: 14 + 4.4 * b, 0xB6 if st != 'C' else 0x86)
    szakasz(d, s, 16, M[0], c0, False); szakasz(d, s, 48, M[1], c1[:14] + ['C', 'Am7' if st == 'B' else 'Am'], True); szakasz(d, s, 80, M[1], c1, True, 2)
    dallam(d, 112, 'F#4:1 F#4:1 A4:2 A4:4 F#4:1 E4:1 D4:2 D4:4' if K else 'A4:.5 B4:1 A4:.5 F#4:1 D5:1 B4:1 A4:3 A4:1 F#4:1 D4:2 D4:4', 'HARM')
    d.tesz(1, 112, 'SZONY', n('D3')); d.tesz(1, 118, 'SZONY', n('B2')); d.tesz(1, 122, 'SZONY', n('D3'), 6)
    d.tesz(2, 112, 'LAB', 40); d.tesz(2, 112.5, 'MELY', n('D2'), 3)
    for x in range(116, 124): d.tesz(2, x, 'CSEN3', 48)
    d.tesz(2, 124, 'MELY', n('D2'), 4); d.szuro(112, 129, lambda b: 90 - 5 * b, 0xA6); return d
def hoember(st):
    """32 utem, 20 kocka/negyed (13 + 7): 0-3 gramofon, 4-7 hogolyo, 8-9 lees a kalap, 10-25 tanc, 26-29 D-durban, 30-31 zaras (tanc.py koveti)"""
    s = ('h', st); K = st == 'K'; M = DECK; st = 'A' if K else st; d = Dal(20, RACS.get(s, [0, 6, 13, 17]), 128, INST); c0, c1 = AKK[s]; s = ('h', st); m2, ch2 = (AS, CH_D[0][:8]); T = 5 if K else 0      # masodik fel; zaro hangnem
    dallam(d, 0, AS, 'GRAM', 0, None, 'GRAL')
    r = __import__('random').Random(4); t = 0
    for u, c in enumerate(CH_D[0][:8]): q = akk(c); d.tesz(1, u * 2 + .5, 'TW' + q[1], ala(q[0], 41), .25); d.tesz(1, u * 2 + 1.5, 'TW' + q[1], ala(q[0], 41), .25)
    while t < 16 * 20 - 16: d.v[2][t] = ('KARC', 40) if r.random() < .7 else None; t += r.choice((4, 5, 7, 9, 12, 16))
    d.szuro(0, 16, lambda b: 66 + 6 * (b & 1), 0xB7, 0x20)
    dallam(d, 16, m2, 'PENG', 0); d.v[2][320] = None
    s_akk(d, 16, ch2, False); s_also(d, 16, ch2, False); d.szuro(16, 32, lambda b: 50 + b, 0x62)
    d.v[0][640] = ('SIP', n('C5')); d.v[0][680] = None; d.v[1][640] = None; d.v[2][640] = None                                            # 8-9. utem: kalap, ebredes
    d.tesz(2, 34, 'ESIK', 40); d.tesz(2, 35, 'CSEND', 0)
    for i, k in enumerate(('C5', 'E5', 'G5')): d.v[0][720 + 5 * i] = ('HARM', n(k))
    for x in (38, 39): d.tesz(2, x, 'LAB', 40)
    for x in (0, 13, 20, 27, 33): d.v[1][760 + x] = ('PERGO', 40)
    d.v[1][755] = None; d.v[0][755] = None
    d.szuro(32, 40, 100, 0x42)
    szakasz(d, s, 40, M[0], c0, False); szakasz(d, s, 72, M[1], c1 if K else c1[:14] + (['C^', 'A7'] if st == 'B' else ['C', 'Am']), True); szakasz(d, s, 104, m2, ch2, True, 2)
    B = 120 * 20
    for i, (t, k) in enumerate(((0, 'D5'), (13, 'A4'), (20, 'F#4'), (33, 'A4'), (40, 'D5'))): d.v[0][B + t] = ('TROMB' if st != 'C' else 'GITL', n(k) + T)
    ak = {'A': 'ST', 'B': 'EP', 'C': 'KO', 'D': 'OR'}[st]
    d.v[1].update({B: (ak, n('D4') + T - 12 * (T > 0)), B + 13: (ak, n('D4') + T - 12 * (T > 0)), B + 20: ('PERGO', 40), B + 33: ('PERGO', 40), B + 40: (ak, n('D4') + T - 12 * (T > 0)), B + 80: None, B + 108: ('PERGO', 40)})
    d.v[2].update({B: ('LAB', 40), B + 13: ('BASSZ', n('D2') + T), B + 20: ('LAB', 40), B + 33: ('BASSZ', n('A1') + T), B + 40: ('LAB', 40), B + 53: ('BASSZ', n('D2') + T), B + 80: None, B + 108: ('ESIK', 40)})
    d.v[0].update({B + 80: ('SIP', n('D4') + T), B + 108: None}); d.szuro(120, 129, 110, 0x42); return d
def melyik(j):
    st = os.environ.get('STILUS_' + j.upper())
    for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'stilus.txt')):
        w = l.split('#')[0].split()
        if not st and len(w) == 2 and w[0] == j: st = w[1]
    assert st in ('eredeti', 'K', 'S'), (j, st); return st
def keszit(j):
    """a jelenet tools/zene.py-ja hivja: build/zene_adat.asm"""
    st = melyik(j); d = getattr(__import__('suprem'), j)() if st == 'S' else globals()[j](st); d.adat('build/zene_adat.asm'); print('zene:', j, 'stilus', st, d.utes * d.N, 'kocka,', d.hang, 'hang'); return d
