#!/usr/bin/env python3
"""Osszerakas: onallo .prg es a lemezfajlok (R1: $0810-, R2: $6000-$7f3f). A tiltott savokat itt ellenorizzuk."""
import subprocess, os
DALI = os.environ.get('BITFIRE', os.path.expanduser('~/w/bitfire')) + '/packer/dali/dali'; e = os.environ.get
def csomag(ki, a, b, *o):
    open('build/tmp.prg', 'wb').write(bytes([a & 255, a >> 8]) + b); subprocess.run([DALI, *o, '-o', 'build/' + ki, 'build/tmp.prg'], check=True, stdout=subprocess.DEVNULL); return os.path.getsize('build/' + ki)
def cimke(q, f='ro'):
    for l in open(f'build/{f}.lab'):
        w = l.split()
        if w[0] == q: return int(w[2][1:], 16)
def fordit(lemez, kov, ki):
    open('build/kapcsolok.inc', 'w').write(f'LEMEZ = {lemez}\nKOV = {kov}\nMERES = {int(e("MERES", 0))}\nLASSU = {int(e("LASSU", 0))}\nNTSC = {int(e("NTSC", 0))}\n')
    subprocess.run(['acme', '-f', 'plain', '-l', 'build/za.lab', '-o', 'build/zona.bin', 'src/zaro.asm'], check=True)
    subprocess.run(['acme', '-f', 'cbm', f'-DZVEG={cimke("ZVEG", "za")}', '-l', 'build/ro.lab', '-o', 'build/' + ki, 'src/rozsa.asm'], check=True); d = open('build/' + ki, 'rb').read(); assert d[:2] == b'\x10\x08'; return d[2:]
for f in ('rozsaablak.prg', 'R1.lz'): os.path.exists('build/' + f) and os.remove('build/' + f)
b = fordit(0, 0, 'ro0.prg'); subprocess.run(['acme', '-f', 'cbm', '-o', 'build/csonk.prg', 'src/csonk.asm'], check=True)
m = b.ljust(0xc800 - 0x810, b'\0') + open('build/csonk.prg', 'rb').read()[2:]; print('rozsaablak.prg', csomag('rozsaablak.prg', 0x810, m, '--sfx', '0xc800'))
b = fordit(1, int(e('KOV', 1)), 'ro1.prg'); v = cimke('F1VEG'); z = 0x810 + len(b); assert v <= 0x3c00 and z <= 0x8000, (hex(v), hex(z))
f1, f2 = csomag('R1.lz', 0x810, b[:v - 0x810]), csomag('R2.lz', 0x6000, b[0x6000 - 0x810:]); print('lemezfajlok: R1', f1, 'R2', f2, 'egyutt', f1 + f2, 'bajt; R1 vege', hex(v), 'R2 vege', hex(z), 'vegzona vege', hex(cimke('ZVEG', 'za')))
