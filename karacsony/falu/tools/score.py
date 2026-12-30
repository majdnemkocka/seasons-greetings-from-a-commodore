#!/usr/bin/env python3
"""Fenyforgatokonyv: a zene hangjaibol es a jelenet tortenetebol esemenysor.

Egy esemeny 4 bajt: varakozas az elozo ota (kocka), feny, celszint, tempo.
Tempo: ennyi kockaparonkent lep egy szintet; +128: elobb azonnal teljes fenyre ugrik.
feny $80: setalo arnyek (celszint = irany), $81: a gyerek felbukkan,
$82: meghuzza a zsinort (celszint 1: az egesz falut lekapcsolja), $83: ures varakozas.
Kimenet: build/score.bin
"""
import json
V = json.load(open('build/music.json'))['V']
MAX = 19; M = 36                                # teljes feny; egy utem kockaban
CANDLE = {0: 13, 11: 13, 10: 13, 17: 17, 18: 17, 19: 17}    # gyertyas ablakok es lampak: eppen a teljes sargaig, hogy a lobogas latsszon
LAMPS = [17, 18, 19]; WIN = list(range(17))
# ablakok balrol jobbra; hazankent
LR = [0, 1, 2, 3, 4, 6, 5, 8, 7, 9, 10, 11, 13, 12, 14, 16, 15]
KEY = {50: [1, 2], 52: [0, 3], 53: [4, 3], 55: [6, 5], 57: [7, 8], 58: [9, 10], 60: [11, 13, 14], 62: [12, 15, 16]}   # D4..D5: "ablakzongora"
ev = []
def go(t, l, lvl, per, flash=False): ev.append((int(t), l, min(lvl, CANDLE.get(l, MAX)) if l < 128 else lvl, per | (128 if flash else 0)))
def on(t, l, per=2): go(t, l, MAX, per)
def off(t, l, per=2): go(t, l, 0, per)
def notes(v, a, b):
    t = 0
    for inst, k, d in V[v]:
        if a <= t < b: yield t, inst, k, d
        t += d
B = lambda b: b * M                             # utem -> kocka
# 0-8. utem: sotet falu, valaki meggyujtja a lampakat, aztan egy padlasgyertyat
on(12, 17, 3); on(B(2) + 20, 18, 3); on(B(4) + 24, 19, 3); on(B(6), 0, 5); on(B(7), 11, 5)
# 8-16.: hazaernek az emberek, hazrol hazra lassan vilagosodik
for i, l in enumerate([2, 10, 8, 16, 1, 9, 5, 13]): on(B(8 + i), l, 4)
go(B(13), 128, 0, 0)
# 16-24.: a gyerek szobaja; a teglahazban valaki a feny utan felmegy az emeletre
on(B(16), 4, 3); go(B(16) + 30, 129, 0, 0); go(B(23), 130, 0, 0)
go(B(17), 128, 1, 0); off(B(20) + 20, 8, 2); on(B(21), 6, 2); on(B(22) + 18, 7, 2); off(B(23), 6, 2)
# 24-32.: lassu hullam a hazakon at, oda es vissza
for i, l in enumerate(LR):
    t = B(24) + i * 8
    if l not in(4,): (off if l in (2, 10, 16, 1, 9, 5, 13, 7, 0, 11) else on)(t, l, 4)
for i, l in enumerate(LR[::-1]):
    if l not in(4,): on(B(28) + i * 8, l, 4)
# 32-40.: elalszik a falu; minden masodik ablak lassan kialszik
for i, l in enumerate([0, 13, 5, 9, 14, 6, 3, 15, 11, 1]): off(B(32) + i * 26, l, 6)
# 40-48.: a gyerek megint felkapcsol, integet, es meghuzza a zsinort: az egesz falu elsotetul
on(B(40), 4, 2); go(B(40) + 40, 129, 0, 0); go(B(47) + 6, 130, 1, 0)
# 48-56.: sotetbol dobok es dallam: minden hang egy ablakpar, minden labdob a lampak
KICK = json.load(open('build/music.json'))['LEAD'][5]
for t, i, k, d in notes(2, B(48), B(88)):
    if i == KICK:
        for l in LAMPS: go(t, l, 8 if t < B(56) else 13, 1, True)
for t, i, k, d in notes(0, B(48), B(72)):
    base = 0 if t < B(56) else 5                # a masodik resztol parazslik a hatter
    for l in KEY[k]: go(t, l, base, 1 if d <= 24 else 2, True)
# 72-84.: refren: a falu ket fele ket utemenkent, lagyan atuszik egymasba
left, right = LR[:9], LR[9:]
for b in range(72, 84, 2):
    A, Z = (left, right) if b // 2 % 2 == 0 else (right, left)
    for i, l in enumerate(A): on(B(b) + i * 3, l, 2)
    for i, l in enumerate(Z): go(B(b) + 12 + i * 3, l, 5, 2)
# 84-88.: egy szeles fenyhullam vegigfut a hazakon, vissza pedig mindent felgyujt; egyetlen ablak sem ugrik
for i, l in enumerate(LR): on(B(84) + i * 4, l, 1); go(B(84) + i * 4 + 30, l, 5, 1)
for i, l in enumerate(LR[::-1]): on(B(86) + 6 + i * 3, l, 1)
for l in LAMPS: on(B(87) + 20, l, 1)
# 88-96.: jo ejszakat: egyenkent alszik ki minden, utoljara a gyerek kapcsol
for i, l in enumerate([15, 3, 12, 1, 9, 6, 14, 13, 5, 7, 16, 8, 10, 2, 11, 0]): off(B(88) + i * 11, l, 2)
go(B(88) + 40, 129, 0, 0); go(B(94) + 24, 130, 0, 0)
for i, l in enumerate([19, 18, 17]): off(B(93) + i * 14, l, 1)
# az ablakalakok: fel masodperccel (32 kocka) a lampa elott bukkannak elo, es az utolso lekapcsolas utan tunnek el. (munka sorszama, ablak): hintaszek, macska, fa, tancolok
for j, l in ((4, 2), (5, 7), (6, 16), (8, 1)):
    be = min(t for t, w, a, p in ev if w == l and a); ki = max(t for t, w, a, p in ev if w == l and not a)
    ev += [(be - 36, 132, 8, j), (ki + 80, 132, 0, j)]
ev.append((3390, 132, 8, 5))                    # a macska a zarokepre visszater a sotetben, mielott az ablaka felgyullad
ev.sort(key=lambda e: (e[0], -e[1]))  # egy hangon belul a legkisebb sorszamu feny az utolso: innen indul a szinezes kore
out = bytearray(); last = 0
for t, l, a, p in ev:
    assert t < 3440
    while t - last > 255: out += bytes([255, 131, 0, 0]); last += 255      # ures esemeny
    out += bytes([t - last, l, a, p]); last = t
out += bytes([0, 255, 0, 0]); open('build/score.bin', 'wb').write(out)
print('esemeny', len(ev), 'bajt', len(out))
