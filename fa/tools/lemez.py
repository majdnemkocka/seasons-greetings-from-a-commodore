#!/usr/bin/env python3
"""Osszerakas: onallo .prg, a nagy demoba valo lemezfajlok, probalemezek. A tiltott savokat (elozo jelenet vegzonaja, betolto) itt ellenorizzuk."""
import subprocess, os, re
B = os.environ['BITFIRE']; K = os.environ['KARACSONY']; DALI = B + '/packer/dali/dali'
rd = lambda f: open('build/' + f, 'rb').read()
HELY = [0x4800, 0x6000, 0x6800, 0x7000, 0x7800, 0xa000, 0xa800, 0xb000, 0xb800, 0xc800, 0xe000, 0xe800, 0xf000, 0xf800, 0x5000, 0x5800]
def fordit(lemez, kov, ki):
    open('build/kapcsolok.inc', 'w').write(f'LEMEZ = {lemez}\nKOV = {kov}\nMERES = {int(os.environ.get("MERES", 0))}\nLASSU = {int(os.environ.get("LASSU", 0))}\nZENE = $2b30\nNTSC = {int(os.environ.get("NTSC", 0))}\n')
    subprocess.run(['acme', '-f', 'cbm', '-l', 'build/fa.lab', '-o', 'build/' + ki, 'src/fa.asm'], check=True)
    d = rd(ki); assert d[:2] == b'\x10\x08'; return d[2:]
def mem(kod):
    m = {}
    def tesz(a, b): 
        for i, x in enumerate(b): assert a + i not in m, hex(a + i); m[a + i] = x
    tesz(0x810, kod[:0x3700 - 0x810].rstrip(b'\0') + b'\0'); tesz(0x9e00, kod[0x9e00 - 0x810:]); tesz(0x4000, rd('scr.bin')); tesz(0x4400, rd('sprite.bin'))
    for f, h in enumerate(HELY): tesz(h, rd(f'cs{f:02d}.bin')[:2032 if h == 0xf800 else 2048])
    tesz(0x8800, rd('alap.bin')); return m
def csomag(ki, m, a, z, *opc):
    b = bytes(m.get(i, 0) for i in range(a, z)); open('build/tmp.prg', 'wb').write(bytes([a & 255, a >> 8]) + b)
    subprocess.run([DALI, *opc, '-o', 'build/' + ki, 'build/tmp.prg'], check=True, stdout=subprocess.DEVNULL); return os.path.getsize('build/' + ki)
# --- onallo valtozat: minden a memoriaban; a ket kesobbi keszlet az I/O alatt, a szoba a helyen, a csonk $5c00-n
def onallo():
    m = mem(fordit(0, 0, 'fa0.prg'))
    for i in range(0x1000): m[0xd000 + i] = m.pop(0x5000 + i)
    for i, x in enumerate(rd('szoba.bin')): m[0x5000 + i] = x
    subprocess.run(['acme', '-f', 'cbm', '-o', 'build/csonk.prg', 'src/csonk.asm'], check=True)
    for i, x in enumerate(rd('csonk.prg')[2:]): m[0x5c00 + i] = x
    n = csomag('karacsonyfa.prg', m, 0x810, 0xfff0, '--sfx', '0x5c00'); print('karacsonyfa.prg', n)
# --- lemezfajlok: F1, F1b, F2, F3 az elozo jelenet alatt toltodik, F4-F6 a szoba halvanyulasa kozben, F7 a szoba helyere, ha mar minden fekete
F = [('F1', 0x810, None), ('F1b', 0x4000, 0x5000), ('F2', 0x6000, 0x8000), ('F3', 0x9e00, 0xc000), ('F4', 0x8800, 0x9800), ('F5', 0xc800, 0xd000), ('F6', 0xe000, 0xfff0), ('F7', 0x5000, 0x6000)]
def lemez(kov):
    m = mem(fordit(1, kov, 'fa1.prg')); vege = max(i for i in m if i < 0x3c00) + 1; fl = [(q, a, z or vege) for q, a, z in F]
    kozos = [(0x3c00, 0x4000), (0xd000, 0xe000)]; elozo = [(0x5000, 0x5c00), (0x8000, 0x9220)]        # betolto, I/O; az elozo jelenet vegzonaja
    futas = [(0x0200, 0x0800), (0x0810, 0x3c00), (0x4000, 0x4800), (0x5000, 0x5c00), (0x8000, 0x8800), (0x9800, 0x9e00), (0xc000, 0xc800)]   # belepes utan hasznalatban
    for q, a, z in fl:
        tilt = kozos + (elozo if q in ('F1', 'F1b', 'F2', 'F3') else futas if q != 'F7' else [t for t in futas if t[0] != 0x5000])
        assert all(z <= x or a >= y for x, y in tilt), (q, hex(a), hex(z))
    assert all(any(a <= i < z for q, a, z in fl) for i in m), 'kimaradt bajt'
    me = {q: csomag(q + '.lz', m, a, z) for q, a, z in fl}; print('lemezfajlok:', me, 'osszesen', sum(me.values()), 'bajt')
if __name__ == '__main__': onallo(); lemez(int(os.environ.get('KOV', 0)))
