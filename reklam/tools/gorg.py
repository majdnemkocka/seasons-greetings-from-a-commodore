#!/usr/bin/env python3
"""A gordulo stablista szovege. (ketszeres, szin, szoveg) vagy ures sorok szama. A szin felso fel bajtja; 0: ket hasab (kek szerep, feher nev)."""
K, F, S, L = 0xe0, 0x10, 0x70, 0x30; HASAB = 10
ket = lambda a, b: (1, 0, f' {a:<{HASAB - 1}} {b}'.ljust(26))
T = [(0, K, 'GREETINGS TO THE'), 1, (1, S, '1982 ORIGINAL TEAM'), 2,
     ket('CODE', 'STEPHEN MURRI'), 1, ket('GRAPHICS', 'H. REX BOUCHER'), 1, ket('MUSIC', 'WAYNE EASTWOOD'), 2,
     (1, L, '44 YEARS. STILL SNOWING.'), 2,
     (1, S, '2026 TRIBUTE'), 1, (0, K, 'HUMAN SUPERVISION'), 1, (1, F, 'MAJDNEMKOCKA'), 1,
     (0, K, 'CODE, GFX, MUSIC,'), (0, K, 'EVERYTHING ELSE'), 1, (1, F, 'CLAUDE OPUS 5.6'), 1, (0, K, 'VILLAGE SKETCHES: GEMINI'), 4,
     'W', (1, S, 'I WISH YOU A MERRY XMAS'), 1, (1, S, 'AND A HAPPY NEW C=64 YEAR!')]
o, sor = '', 0
for e in T:
    if e == 'W': W = sor
    elif isinstance(e, int): o += f'        !byte $80+{e}\n'; sor += e
    else:
        d, c, s = e; x = (26 - len(s)) // 2; assert len(s) <= 26
        o += f'        !byte {d},{c},{x * 8},{(x + len(s)) * 8}\n        !scr "{s.lower()}"\n'; sor += 1 + d
open('build/gorg.inc', 'w').write(f'HASAB = {HASAB}\nSOROK = {W + 10}\nszoveg\n{o}        !byte $ff\n'); assert (W + 10) * 16 + 14 <= 828, 'a zaras elott meg kell allnia'; print('gorg sorok', W + 10, 'kocka', (W + 10) * 16)
