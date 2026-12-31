#!/usr/bin/env python3
"""Osszerakas: onallo .prg es a lemezfajl. A tiltott savokat (elozo jelenet vegzonaja, betolto, I/O) itt ellenorizzuk."""
import subprocess, os
DALI = os.environ['BITFIRE'] + '/packer/dali/dali'; e = os.environ.get
def fordit(lemez, kov, ki):
    open('build/kapcsolok.inc', 'w').write(f'LEMEZ = {lemez}\nKOV = {kov}\nMERES = {int(e("MERES", 0))}\nLASSU = {int(e("LASSU", 0))}\nSZEMET = {int(e("SZEMET", 0))}\nNTSC = {int(e("NTSC", 0))}\n')
    subprocess.run(['acme', '-f', 'cbm', '-l', 'build/gy.lab', '-o', 'build/' + ki, 'src/gyertya.asm'], check=True); d = open('build/' + ki, 'rb').read(); return d[0] | d[1] << 8, d[2:]
def csomag(ki, a, b, *o):
    open('build/tmp.prg', 'wb').write(bytes([a & 255, a >> 8]) + b); subprocess.run([DALI, *o, '-o', 'build/' + ki, 'build/tmp.prg'], check=True, stdout=subprocess.DEVNULL); return os.path.getsize('build/' + ki)
a, b = fordit(0, 0, 'gy0.prg'); subprocess.run(['acme', '-f', 'cbm', '-o', 'build/csonk.prg', 'src/csonk.asm'], check=True)
c = open('build/csonk.prg', 'rb').read()[2:]; m = b.ljust(0xc800 - a, b'\0') + c; print('gyertya.prg', csomag('gyertya.prg', a, m, '--sfx', '0xc800'))
a, b = fordit(1, int(e('KOV', 1)), 'gy1.prg'); z = a + len(b)
assert a >= 0x4000 and z <= 0xc000, (hex(a), hex(z)); print('lemezfajl GY.lz', csomag('GY.lz', a, b), 'bajt,', hex(a), hex(z))
