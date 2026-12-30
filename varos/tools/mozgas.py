"""mozgas.py film [elso utolso] : kockankent a varos elcsuszasa (2 keppont a jo), es a hibas (se nem eltolt, se nem sprite) keppontok aranya soronkent"""
import sys, numpy as np
m = np.memmap(sys.argv[1] + '.raw', np.uint8, 'r').reshape(-1, 272, 384); a, b = (int(x) for x in sys.argv[2:4]) if len(sys.argv) > 3 else (260, 2280)
c = np.loadtxt(sys.argv[1] + '.csv', delimiter=',', dtype=int); H = {}; rossz = []
for i in range(a, b):
    f, g = m[i][:, 40:340], m[i + 1][:, 40:340]; best = None
    for dy in (-1, 0, 1):                                 # a kamera fuggolegesen is mozog
        for dx in (0, 1, 2, 3, 4, 8, 6):
            e = (f[150:190, 10:290] != g[150 + dy:190 + dy, 10 - dx:290 - dx] if dx <= 10 else None)
            e = e.mean(); best = min(best or (9, 0, 0), (e, dx, dy))
    H[best[1]] = H.get(best[1], 0) + 1
    if best[1] != 2 or best[0] > .12: rossz.append((i, best))
print('elcsuszas (keppont: kockaszam):', H, 'gyanus:', len(rossz), rossz[:12])
