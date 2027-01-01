#!/usr/bin/env python3
"""Osszerakas: onallo .prg es a lemezfajlok (V1: $0810-, V2: $4c00-$9fff). A tiltott savokat itt ellenorizzuk."""
import subprocess, os
DALI = os.environ.get('BITFIRE', os.path.expanduser('~/w/bitfire')) + '/packer/dali/dali'; e = os.environ.get
def fordit(lemez, kov, ki):
    open('build/kapcsolok.inc', 'w').write(f'LEMEZ = {lemez}\nKOV = {kov}\nMERES = {int(e("MERES", 0))}\nLASSU = {int(e("LASSU", 0))}\nNTSC = {int(e("NTSC", 0))}\n')
    subprocess.run(['acme', '-f', 'cbm', '-l', 'build/va.lab', '-o', 'build/' + ki, 'src/varos.asm'], check=True); d = open('build/' + ki, 'rb').read(); assert d[:2] == b'\x10\x08'; return d[2:]
def csomag(ki, a, b, *o):
    open('build/tmp.prg', 'wb').write(bytes([a & 255, a >> 8]) + b); subprocess.run([DALI, *o, '-o', 'build/' + ki, 'build/tmp.prg'], check=True, stdout=subprocess.DEVNULL); return os.path.getsize('build/' + ki)
def cimke(q):
    for l in open('build/va.lab'):
        w = l.split()
        if w[0] == q: return int(w[2][1:], 16)
for f in ('varos.prg', 'V1.lz'): os.path.exists('build/' + f) and os.remove('build/' + f)
b = fordit(0, 0, 'va0.prg'); subprocess.run(['acme', '-f', 'cbm', '-DFUSTIDO=' + e('FUSTIDO', '40'), '-o', 'build/csonk.prg', 'src/csonk.asm'], check=True)
m = b.ljust(0xa000 - 0x810, b'\0') + open('build/zona.bin', 'rb').read(); m = m.ljust(0xc800 - 0x810, b'\0') + open('build/csonk.prg', 'rb').read()[2:]; print('varos.prg', csomag('varos.prg', 0x810, m, '--sfx', '0xc800'))
b = fordit(1, int(e('KOV', 1)), 'va1.prg'); v = cimke('F1VEG'); z = 0x810 + len(b); assert v <= 0x3c00 and z <= 0xa000, (hex(v), hex(z))
f1, f2 = csomag('V1.lz', 0x810, b[:v - 0x810]), csomag('V2.lz', 0x4c00, b[0x4c00 - 0x810:]); print('lemezfajlok: V1', f1, 'V2', f2, 'egyutt', f1 + f2, 'bajt; F1 vege', hex(v), 'F2 vege', hex(z), 'vegzona vege', hex(cimke('ZARVEG') or 0))
