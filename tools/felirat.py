#!/usr/bin/env python3
"""felirat.py : a ket lecserelt dal felirata. varos/build/felirat.inc: az egen, 8x8-as betuk, forgatokonyv (hely, jel);
hoember/build/felirat.inc: a hoba irva, 3x7 szeles keppontos betuk (maszk: 00 = fekete)."""
import os, random
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
VAROS = [(['RUDOLPH', 'IS HERE.'], 704, 1056), (['HIS SONG IS', 'STILL UNDER', 'COPYRIGHT.'], 1056, 1848)]     # sorok, kezdet, vege (kocka; egy utem 88)
HO = "FROSTY'S SONG MELTED IN LEGAL REVIEW."; HOSZUNET = 13
N8 = {k: v.split() for k, v in {
 'R': '#####.. ##..##. ##..##. #####.. ##.##.. ##..##. ##..##.', 'U': '##..##. ##..##. ##..##. ##..##. ##..##. ##..##. .####..',
 'D': '####... ##.##.. ##..##. ##..##. ##..##. ##.##.. ####...', 'O': '.####.. ##..##. ##..##. ##..##. ##..##. ##..##. .####..',
 'L': '##..... ##..... ##..... ##..... ##..... ##..... ######.', 'P': '#####.. ##..##. ##..##. #####.. ##..... ##..... ##.....',
 'H': '##..##. ##..##. ##..##. ######. ##..##. ##..##. ##..##.', 'I': '.####.. ..##... ..##... ..##... ..##... ..##... .####..',
 'S': '.####.. ##..##. ##..... .####.. ....##. ##..##. .####..', 'E': '######. ##..... ##..... #####.. ##..... ##..... ######.',
 'N': '##..##. ###.##. ######. ######. ##.###. ##..##. ##..##.', 'G': '.####.. ##..##. ##..... ##.###. ##..##. ##..##. .####..',
 'T': '######. ..##... ..##... ..##... ..##... ..##... ..##...', 'C': '.####.. ##..##. ##..... ##..... ##..... ##..##. .####..',
 'Y': '##..##. ##..##. .####.. ..##... ..##... ..##... ..##...', '.': '....... ....... ....... ....... ....... ..##... ..##...'}.items()}
N3 = {k: v.split() for k, v in {
 'F': '### #.. #.. ##. #.. #.. #..', 'R': '##. #.# #.# ##. #.# #.# #.#', 'O': '### #.# #.# #.# #.# #.# ###', 'S': '### #.. #.. ### ..# ..# ###',
 'T': '### .#. .#. .#. .#. .#. .#.', 'Y': '#.# #.# #.# ### .#. .#. .#.', "'": '.#. .#. ... ... ... ... ...', 'N': '##. #.# #.# #.# #.# #.# #.#',
 'G': '### #.. #.. #.# #.# #.# ###', 'M': '#.# ### ### #.# #.# #.# #.#', 'E': '### #.. #.. ##. #.. #.. ###', 'L': '#.. #.. #.. #.. #.. #.. ###',
 'D': '##. #.# #.# #.# #.# #.# ##.', 'I': '### .#. .#. .#. .#. .#. ###', 'A': '### #.# #.# ### #.# #.# #.#', 'V': '#.# #.# #.# #.# #.# .#. .#.',
 'W': '#.# #.# #.# #.# ### ### #.#', '.': '... ... ... ... ... ... .#.'}.items()}
b = lambda v: '        !byte ' + ','.join(map(str, v)) + '\n'
def varos():
    J = sorted({c for s, _, _ in VAROS for c in ''.join(s) if c != ' '}); assert len(J) <= 16; k = []; t = VAROS[0][1]
    rnd = random.Random(3)
    for s, a, z in VAROS:
        h = [(r * 40 + (11 - max(map(len, s))) // 2 + i, 1 if c == ' ' else 240 + J.index(c)) for r, x in enumerate(s) for i, c in enumerate(x)]
        assert a >= t; 
        if a > t: k += [254, (a - t) // 4]
        k += [q for p in h for q in p]; v = (z - a) // 4 - 2 * len(h); 
        while v > 0: k += [254, min(v, 255)]; v -= 255
        rnd.shuffle(h); k += [q for p, _ in h for q in (p, 0)]; t = z
    k += [255]; assert len(k) < 256, len(k)
    open('varos/build/felirat.inc', 'w').write(f'FELKEZD = {VAROS[0][1]}\nfel_b\n' + ''.join(b([int(x.replace('#', '1').replace('.', '0').ljust(8, '0'), 2) for x in N8[c]] + [0]) for c in J) + 'fel_f\n' + b(k)); print('varos felirat', len(k) + 8 * len(J))
def ho():
    J = sorted(set(HO) - {' '})
    open('hoember/build/felirat.inc', 'w').write(f'HOSZUNET = {HOSZUNET}\nhf_b\n' + ''.join(b([255 - sum(3 << (6 - 2 * i) for i, q in enumerate(x) if q == '#') for x in N3[c]]) for c in J) + 'hf_f\n' + b([255 if c == ' ' else 7 * J.index(c) for c in HO] + [254])); print('ho felirat', 7 * len(J) + len(HO), len(HO))
if __name__ == '__main__': [os.makedirs(d + '/build', exist_ok=True) for d in ('varos', 'hoember')]; varos(); ho()
