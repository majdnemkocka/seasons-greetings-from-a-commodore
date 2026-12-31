#!/usr/bin/env python3
"""Osszerakas: onallo .prg es a lemezfajlok (R1: $0810-, R2: $4800-, R3: $8000-, R4: $e000-, R5: vege-focim, $e000-, onnan a $d000 ala). A tiltott savokat itt ellenorizzuk."""
import subprocess, os, re
DALI = os.environ.get('BITFIRE', os.path.expanduser('~/w/bitfire')) + '/packer/dali/dali'; e = os.environ.get
def csomag(ki, a, b, *o):
    open('build/tmp.prg', 'wb').write(bytes([a & 255, a >> 8]) + b); subprocess.run([DALI, *o, '-o', 'build/' + ki, 'build/tmp.prg'], check=True, stdout=subprocess.DEVNULL); return os.path.getsize('build/' + ki)
be = lambda f: open('build/' + f, 'rb').read()
def cimke(q): return int(re.search(rf'^\s*{q}\s*= \$([0-9a-f]+)', open('build/re.lab').read(), re.M)[1], 16)
def fordit(lemez, ki):
    open('build/kapcsolok.inc', 'w').write(f'LEMEZ = {lemez}\nMERES = {int(e("MERES", 0))}\nLASSU = {int(e("LASSU", 0))}\nNTSC = {int(e("NTSC", 0))}\n')
    subprocess.run(['acme', '-f', 'cbm', '-l', 'build/re.lab', '-o', 'build/' + ki, 'src/reklam.asm'], check=True); d = be(ki); assert d[:2] == b'\x10\x08'
    open('build/re_cim.inc', 'w').write(''.join(f'{q} = {cimke(q)}\n' for q in 'hely kl kh sprm cey fz ut beat p1 p2 t1 fi jel ido VFH'.split()) + f"NTSC = {int(e('NTSC', 0))}\nCSUSZ = {cimke('csusz')}\nLAPSZ = 17\n")
    subprocess.run(['acme', '-f', 'cbm', '-o', 'build/vegfo.prg', 'src/vegfo.asm'], check=True); subprocess.run(['acme', '-f', 'cbm', '-o', 'build/gorg.prg', 'src/gorg.asm'], check=True)
    global r5; vf = be('vegfo.prg')[2:]; go = be('gorg.prg')[2:]; assert len(vf) <= cimke('VFH') and len(vf) <= 0x300 and len(go) <= 0x500; r5 = (vf.ljust(0x300, b'\0') + be('foly.bin')).ljust(0x700, b'\0') + be('cpm.bin') + go.ljust(0x500, b'\0'); print('vegfo', len(vf), 'gorg', len(go))
    return d[2:]
for f in ('reklam.prg', 'R1.lz'): os.path.exists('build/' + f) and os.remove('build/' + f)
sp, kp, sz, fa, fb = map(be, ('sprite.bin', 'kep.bin', 'szin.bin', 'fa_a.bin', 'fa_b.bin'))
r3 = kp.ljust(0x1f40, b'\0') + sz; r3 = (r3.ljust(0x2400, b'\0') + fb).ljust(0x4c80, b'\0') + be('track0.bin'); sp = (sp.ljust(0x1000, b'\0') + be('track1.bin')).ljust(0x1400, b'\0') + be('track2.bin'); assert len(sp) <= 0x1800 and len(r3) <= 0x5000 and len(fa) <= 0x1fc0
b = fordit(0, 're0.prg'); subprocess.run(['acme', '-f', 'cbm', '-o', 'build/csonk.prg', 'src/csonk.asm'], check=True)
m = bytearray(0xfff0 - 0x0810); 
def be_(a, d): m[a - 0x810:a - 0x810 + len(d)] = d
be_(0x810, b); [be_(0x4300 + 64 * i, be('sprite.bin')[13 * 64:13 * 64 + 63]) for i in range(4)]; be_(0x4800, sp); be_(0x8000, r3); be_(0xe000, fa); be_(0xd000, r5)
# az onallo valtozatban a csonk a $3e00-on indul, es a $0200-ra masolja a kepkeszitot
cs = be('csonk.prg')[2:]; ind = bytes([0x78, 0xa2, 0, 0xbd, 0x10, 0x3e, 0x9d, 0, 2, 0xe8, 0xd0, 0xf7, 0x4c, 0, 2, 0]); assert len(ind) == 16 and len(cs) < 256; be_(0x3e00, ind + cs)
print('reklam.prg', csomag('reklam.prg', 0x810, bytes(m[:0xff80 - 0x810]), '--sfx', '0x3e00'))
b = fordit(1, 're1.prg'); v = cimke('VVEG'); assert v <= 0x3c00
n = [csomag('R5.lz', 0xe000, r5), csomag('R1.lz', 0x810, b), csomag('R2.lz', 0x4800, sp), csomag('R3.lz', 0x8000, r3), csomag('R4.lz', 0xe000, fa)]
print('lemezfajlok:', n, 'egyutt', sum(n), 'bajt; R1 vege', hex(0x810 + len(b)), 'valtozok vege', hex(v))
