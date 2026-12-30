"""A zarokep szembe repulo pelyhei (8 sprite, 32 lepeses palya) es a kiserohang frekvenciai."""
import math
L = 32; x = []; y = []; h = []
for i in range(8):
    a = i * 2.4 + .5; r0 = 5 + i % 3
    for k in range(L):
        r = r0 * 1.13 ** k; X = 184 + r * math.cos(a) * 1.15 - 3; Y = 150 + r * math.sin(a) - 1
        ki = k == L - 1 or not (2 <= X < 343 and 32 <= Y < 250); X, Y = (0, 0) if ki else (int(X), int(Y))
        x.append(X & 255); y.append(Y); h.append((X >> 8) << i)
o = f'PL = {L}\n'
for n, d in (('px', x), ('py', y), ('ph', h)): o += n + '\n' + ''.join('        !byte ' + ','.join(map(str, d[i:i + 20])) + '\n' for i in range(0, len(d), 20))
o += 'pkez !byte ' + ','.join(str(i * L) for i in range(8)) + '\n'
open('build/tablak.asm', 'w').write(o)
