"""A toltokep sprite-hava: 5 suru es 3 ritka kep, 2 keppont szeles pontokkal (a sprite-ok ketszeres szelesek).
A 0. es 18-20. sor ures: ott valt a mutato. A ritkak a nyito havanak surusegehez vezetnek at."""
import numpy as np
r = np.random.default_rng(11); out = bytearray()
for i in range(8):
    g = np.zeros((21, 24), np.uint8); n = 3 if i < 5 else 1; sav = r.permutation(n)
    for k in range(n):                                  # latin negyzet: mindket iranyban egyenletes, de nem racsos
        x = int((k + r.random()) * 23 / n); y = 1 + int((sav[k] + r.random()) * 16 / n); m = [0, 0, 1, 2][(k + i) % 4]
        g[y, x] = 1
        if m: g[y + 1, x] = 1
        if m == 2: g[y:y + 2, x + 1] = 1
    out += np.packbits(g, axis=1).tobytes() + b'\0'
open('build/reteg.bin', 'wb').write(out)
