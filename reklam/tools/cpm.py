#!/usr/bin/env python3
"""A CP/M-jelenet: a Commodore eredeti CP/M 2.2 lemezenek kepernyoje, betuhiven (BIOS es BDOS szovege a lemezkepbol), 40 oszlop 5x8 keppontos betukkel.
build/cpm.bin: sorkepek (a $d700-as RAM-ba, az R5 fajlban); build/cpm.inc: esemenyek es a kurzor helye."""
B = {k: v.split() for k, v in {
 'A': '.##. #..# #..# #### #..# #..# #..#', 'B': '###. #..# #..# ###. #..# #..# ###.', 'C': '.### #... #... #... #... #... .###', 'D': '###. #..# #..# #..# #..# #..# ###.',
 'E': '#### #... #... ###. #... #... ####', 'I': '.### ..#. ..#. ..#. ..#. ..#. .###', 'M': '#..# #### #### #..# #..# #..# #..#', 'O': '.##. #..# #..# #..# #..# #..# .##.',
 'P': '###. #..# #..# ###. #... #... #...', 'R': '###. #..# #..# ###. #.#. #..# #..#', 'S': '.### #... #... .##. ...# ...# ###.',
 'a': '.... .... .##. ...# .### #..# .###', 'c': '.... .... .### #... #... #... .###', 'd': '...# ...# .### #..# #..# #..# .###', 'e': '.... .... .##. #..# #### #... .###',
 'g': '.... .... .### #..# #..# .### ...# .##.', 'h': '#... #... ###. #..# #..# #..# #..#', 'i': '..#. .... .##. ..#. ..#. ..#. .###', 'k': '#... #... #..# #.#. ##.. #.#. #..#',
 'l': '.##. ..#. ..#. ..#. ..#. ..#. .###', 'm': '.... .... #.#. #### #..# #..# #..#', 'n': '.... .... ###. #..# #..# #..# #..#', 'o': '.... .... .##. #..# #..# #..# .##.',
 'p': '.... .... ###. #..# #..# ###. #... #...', 'r': '.... .... #.## ##.. #... #... #...', 's': '.... .... .### #... .##. ...# ###.', 't': '.#.. .#.. ###. .#.. .#.. .#.. ..##',
 'v': '.... .... #..# #..# #..# #.#. .#..', 'y': '.... .... #..# #..# #..# .### ...# .##.',
 '1': '..#. .##. ..#. ..#. ..#. ..#. .###', '2': '.##. #..# ...# ..#. .#.. #... ####', '4': '#..# #..# #..# #### ...# ...# ...#', '6': '.##. #... #... ###. #..# #..# .##.',
 '7': '#### ...# ..#. ..#. .#.. .#.. .#..', '8': '.##. #..# #..# .##. #..# #..# .##.', '9': '.##. #..# #..# .### ...# ...# .##.',
 '/': '...# ...# ..#. ..#. .#.. .#.. #...', '(': '..#. .#.. .#.. .#.. .#.. .#.. ..#.', ')': '.#.. ..#. ..#. ..#. ..#. ..#. .#..', '.': '.... .... .... .... .... .##. .##.',
 ',': '.... .... .... .... .... .##. .##. .#..', ':': '.... .##. .##. .... .##. .##. ....', '>': '#... .#.. ..#. ...# ..#. .#.. #...', ' ': '....'}.items()}
BAL = 4                                                      # 40 x 5 = 200 keppont, 4-4 margoval
def kep(s, k=0, n=0):
    """a sor k. bajtjatol n bajt, cellankent 8 sor"""
    a = [0] * 8
    for i, c in enumerate(s):
        for y, l in enumerate(B[c]): a[y] |= int(l.replace('#', '1').replace('.', '0'), 2) << (208 - BAL - 5 * i - 4)
    return bytes(a[y] >> (200 - 8 * x) & 255 for x in range(k, k + n) for y in range(8))
S0, S1, S2, S3 = '    COMMODORE 64   44k CP/M vers 2.2', '  Copyright (C) 1979, Digital Research', '     Copyright (C) 1982, Commodore', 'Bdos Err On A: Bad Sector'
hat = lambda s: ((BAL + 5 * (len(s) - len(s.lstrip()))) // 8, -(-(BAL + 5 * len(s)) // 8))
EV = [(2, 0, S0), (3, 2, S1), (4, 3, S2), (8, 5, 'A>'), (42, 5, 'A>D'), (51, 5, 'A>DI'), (60, 5, 'A>DIR'), (82, 5, 'A>DIR'), (83, 6, S3)]      # kocka, sor, szoveg
KUR = [None] * 3 + [None, (5, 2), (5, 3), (5, 4), (5, 5), None, (6, 25)]      # a kurzor (sor, oszlop), amig a kovetkezo esemenyre var
if __name__ == '__main__':
    d = b''; T = {q: [] for q in ('cp_t', 'cp_y', 'cp_x', 'cp_n', 'cp_l', 'cp_h')}
    for t, y, s in EV:
        a, z = (0, 5) if y == 5 else hat(s); k = kep(s, a, z - a); o = d.find(k) if y == 5 and d.find(k) >= 0 else len(d); d += k if o == len(d) else b''; o += 0xd700
        for q, v in zip(T, (t, y, a, 8 * (z - a), o & 255, o >> 8)): T[q].append(v)
    T['cp_t'].append(255); K = [[], [], [], []]
    for k in KUR:
        y, o = k or (0, 0); x = BAL + 5 * o; m = (0xf800 >> (x & 7)) if k else 0
        for q, v in zip(K, (y, x >> 3, m >> 8, m & 255)): q.append(v)
    T.update(zip(('ku_y', 'ku_x', 'ku_a', 'ku_b'), K)); assert len(d) <= 0x400
    open('build/cpm.bin', 'wb').write(d.ljust(0x400, b'\0')); open('build/cpm.inc', 'w').write(''.join(f'{q}\n        !byte ' + ','.join(map(str, v)) + '\n' for q, v in T.items())); print('cpm', len(d))
