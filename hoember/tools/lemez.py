#!/usr/bin/env python3
"""Osszerakas: onallo .prg es a lemezfajlok (H1: $0810-, H2: $4800-). A tiltott savokat itt ellenorizzuk."""
import subprocess, os, re
DALI = os.environ.get('BITFIRE', os.path.expanduser('~/w/bitfire')) + '/packer/dali/dali'; e = os.environ.get
def csomag(ki, a, b, *o):
    open('build/tmp.prg', 'wb').write(bytes([a & 255, a >> 8]) + b); subprocess.run([DALI, *o, '-o', 'build/' + ki, 'build/tmp.prg'], check=True, stdout=subprocess.DEVNULL); return os.path.getsize('build/' + ki)
def cimke(q, f='ho'): return int(re.search(rf'^\s*{q}\s*= \$([0-9a-f]+)', open(f'build/{f}.lab').read(), re.M)[1], 16)
def fordit(lemez, kov, ki):
    open('build/kapcsolok.inc', 'w').write(f'LEMEZ = {lemez}\nKOV = {kov}\nMERES = {int(e("MERES", 0))}\nLASSU = {int(e("LASSU", 0))}\nNTSC = {int(e("NTSC", 0))}\n' + re.search(r'S_CSOMO = \d+\n', open('build/konst.asm').read())[0].replace('S_CSOMO', 'S_CSOMOZ'))
    subprocess.run(['acme', '-f', 'plain', '-l', 'build/za.lab', '-o', 'build/zona.bin', 'src/zaro.asm'], check=True)
    subprocess.run(['acme', '-f', 'cbm', f'-DZVEG={cimke("ZVEG", "za")}', '-l', 'build/ho.lab', '-o', 'build/' + ki, 'src/hoember.asm'], check=True); d = open('build/' + ki, 'rb').read(); assert d[:2] == b'\x10\x08'; return d[2:]
for f in ('hoember.prg', 'H1.lz'): os.path.exists('build/' + f) and os.remove('build/' + f)
b = fordit(0, 0, 'ho0.prg'); subprocess.run(['acme', '-f', 'cbm', '-o', 'build/csonk.prg', 'src/csonk.asm'], check=True)
m = b.ljust(0xc800 - 0x810, b'\0') + open('build/csonk.prg', 'rb').read()[2:]; print('hoember.prg', csomag('hoember.prg', 0x810, m, '--sfx', '0xc800'))
b = fordit(1, int(e('KOV', 1)), 'ho1.prg'); v = cimke('H1VEG'); z = 0x810 + len(b); assert v <= 0x3c00 and z <= 0xc000, (hex(v), hex(z))
f1, f2 = csomag('H1.lz', 0x810, b[:v - 0x810]), csomag('H2.lz', 0x4800, b[0x4800 - 0x810:]); print('lemezfajlok: H1', f1, 'H2', f2, 'egyutt', f1 + f2, 'bajt; H1 vege', hex(v), 'H2 vege', hex(z), 'vegzona vege', hex(cimke('ZVEG', 'za')))
