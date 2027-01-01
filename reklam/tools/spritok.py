#!/usr/bin/env python3
"""Sprite-ok $4800-tol: 12 hopehely (3 meret x 4 fordulat), pont, csomo, arcedula 8 fazisa (egyenkent 3x2 tobbszinu sprite), zsinor.  Kimenet: build/sprite.bin, build/sprite.inc, build/sprite.png"""
import os
import numpy as np
from PIL import Image
K, NEV = [], {}
def uj(n, b): NEV.setdefault(n, len(K) + 32); K.append(np.packbits(b.astype(bool), axis=1).tobytes() + b'\0')
Y, X = np.mgrid[0:21, 0:24] + .5
def pehely(R, fi, v):                                        # hatagu pehely, kozepe (7.5, 7.5)
    m = np.zeros((21, 24), bool); q = 4; yy, xx = np.mgrid[0:84, 0:96] / q + .5 / q; dx, dy = xx - 7.5, yy - 7.5; t = np.zeros((84, 96), bool)
    for i in range(6):
        a = fi + i * np.pi / 3; u = dx * np.cos(a) + dy * np.sin(a); w = -dx * np.sin(a) + dy * np.cos(a); t |= (abs(w) < v) & (u >= 0) & (u <= R)
        if R > 4.5:
            for s in (-1, 1): b = a + s * np.pi / 3.2; ux, wx = dx - .56 * R * np.cos(a), dy - .56 * R * np.sin(a); p = ux * np.cos(b) + wx * np.sin(b); z = -ux * np.sin(b) + wx * np.cos(b); t |= (abs(z) < v * .9) & (p >= 0) & (p <= R * .36)
    return t.reshape(21, 4, 24, 4).mean((1, 3)) > .42
for R, v in ((3.1, .75), (5.2, .62), (7.4, .72)):
    for i in range(4): uj('S_PEHELY', pehely(R, i * np.pi / 12, v))
uj('S_PONT', (X - 7.5) ** 2 + (Y - 7.5) ** 2 < 10.5)
uj('S_CSOMO', ((X - 12) / 11.5) ** 2 + ((Y - 10) / 9.) ** 2 + .16 * np.sin(X * 1.3) + .13 * np.sin(Y * 1.7 + X * .6) < 1)
# --- arcedula: 36x42 dupla keppont; 0 ures, 1 kontur/szoveg ($d025), 2 alap (a sprite szine), 3 csillanas ($d026)
B = np.unpackbits(np.fromfile(os.environ.get('CHARGEN', '/usr/share/vice/C64/chargen-901225-01.bin'), np.uint8)[:2048].reshape(256, 8), axis=1).reshape(256, 8, 8)
kod = lambda ch: ord(ch) - 64 if ch.isalpha() else ord(ch)
def ir(k, s, y, mag=1, szel=8, szin=1):
    x = (36 - len(s) * szel) // 2 + (szel == 7)
    for i, ch in enumerate(s):
        g = B[kod(ch)].repeat(mag, 0); a = k[y:y + len(g), x + i * szel:x + i * szel + 8]; a[g[:, :a.shape[1]] > 0] = szin
def lap(sorok):
    k = np.full((42, 36), 2); y, x = np.mgrid[0:42, 0:36]
    ki = (y + 2 * np.minimum(x, 35 - x) < 13) & (y < 10); k[ki] = 0
    sz = np.zeros_like(k, bool); q = np.pad(k, 1) ; sz = (k > 0) & ((q[:-2, 1:-1] == 0) | (q[2:, 1:-1] == 0) | (q[1:-1, :-2] == 0) | (q[1:-1, 2:] == 0)); k[sz] = 1
    k[(x == 1) & (y > 13) & (y < 40)] = 3; k[3:6, 17:19] = 1
    for a in sorok: ir(k, *a)
    return k
E, H = lap([('ONLY', 8), ('$595', 17, 2), ('1982', 33)]), lap([('MERRY', 13, 1, 7), ('XMAS', 23, 2)])
def fordul(k, s):                                            # vizszintes osszenyomas
    o = np.zeros_like(k); w = max(1.0, 18 * s)
    for x in range(36):
        u = (x + .5 - 18) / w * 18 + 18
        if 0 <= u < 36: o[:, x] = k[:, int(u)]
    return o
for k, s in ((E, 1), (E, .8), (E, .5), (E, .18), (H, .18), (H, .5), (H, .8), (H, 1)):
    o = fordul(k, s)
    for r in (0, 21):
        for c in (0, 12, 24): q = o[r:r + 21, c:c + 12]; uj('S_CEDULA', np.stack([q >> 1, q & 1], 2).reshape(21, 24))
z = np.zeros((21, 24), bool); z[:, 11:13] = 1; uj('S_ZSINOR', z); uj('S_URES', z & False)
open('build/sprite.bin', 'wb').write(b''.join(K)); open('build/sprite.inc', 'w').write(''.join(f'{a} = {b}\n' for a, b in NEV.items())); print(len(K), 'sprite', NEV)
g = np.vstack([np.hstack([np.unpackbits(np.frombuffer(K[i * 12 + j] if i * 12 + j < len(K) else b'\0' * 64, np.uint8)[:63].reshape(21, 3), axis=1) for j in range(12)]) for i in range(6)])
pal = np.array([(20, 20, 30), (85, 56, 0), (237, 241, 113), (255, 255, 255)], np.uint8)
ce = np.hstack([pal[fordul(k, s)].repeat(2, 1) for k, s in ((E, 1), (E, .8), (E, .5), (E, .18), (H, .18), (H, .5), (H, .8), (H, 1))])
a = Image.fromarray((g * 255).astype(np.uint8)).convert('RGB').resize((288 * 4, 126 * 4), 0); b = Image.fromarray(ce).resize((ce.shape[1] * 2, 84), 0); o = Image.new('RGB', (1152, 600)); o.paste(a, (0, 0)); o.paste(b, (0, 510)); o.save('build/sprite.png')
