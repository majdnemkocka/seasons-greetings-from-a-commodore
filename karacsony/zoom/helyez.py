"""A csomagolt kockak elhelyezese a felszabadulo memoriaban, es a lemezfajlok."""
import glob, os, re, subprocess
for f in glob.glob("build/Z?.prg"): os.remove(f)                                 # egy korabbi Z4 elrontana a lemez sorrendjet
F = sorted(glob.glob('build/z*.cs')); D = [open(f, 'rb').read() for f in F]; n = len(F)
score = int(re.search(r'SCORE = \$(\w+)', open('build/falu.inc').read()).group(1), 16)
def fordit(cim, elso, z4):
    open('build/meret.inc', 'w').write(f'NZ = {n}\nELSO = {elso}\nVANZ4 = {z4}\n')
    t = lambda q, s: q + ''.join('\n        !byte ' + ','.join(str(c >> s & 255) for c in cim[i:i + 16]) for i in range(0, n, 16)) + '\n'
    open('build/zcim.asm', 'w').write(t('ztl', 0) + t('zth', 8))
    subprocess.run(['acme', '-f', 'cbm', '-l', 'build/zaro.lab', '-o', 'build/zaro.prg', 'zaro.asm'], check=True)
    return bytearray(open('build/zaro.prg', 'rb').read()[2:])
v = 0x8000 + len(fordit([0] * n, 0, 1))
# Z1: a program mogott, az ablakarnyek helyen; Z2: a forgatokonyv helyetol; Z3: a falu programja helyen; Z4: a masik bank eleje
R = [[v, 0x9220], [score, 0xbff0], [0x0810, 0x3bf0], [0xc000, 0xcff0]]; ki = [bytearray() for _ in R]; cim = [0] * n
for i in sorted(range(n), key=lambda i: -len(D[i])):
    for r, k in zip(R, ki):
        if r[0] + len(k) + len(D[i]) <= r[1]: cim[i] = r[0] + len(k); k += D[i]; break
    else: raise SystemExit('nem fer el: %d' % i)
prg = fordit(cim, v, int(bool(ki[3]))); assert len(prg) == v - 0x8000
for j, (r, k) in enumerate(zip(R, ki)):
    a = r[0]
    if j == 0: a, k = 0x8000, prg + k
    if k: open(f'build/Z{j + 1}.prg', 'wb').write(bytes([a & 255, a >> 8]) + k)
print('zarokep: program', len(prg), 'kockak', sum(map(len, D)), 'fajlok', [len(k) for k in ki])
