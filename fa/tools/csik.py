#!/usr/bin/env python3
"""csik.py film elso utolso : az allo ajandeksavban (kepsor 210-234) keres egykockas zavart; ilyen a rossz pillanatban irt $d018/$dd00."""
import numpy as np, sys
a = np.memmap(sys.argv[1] + '.raw', np.uint8, 'r').reshape(-1, 272, 384); e, z = int(sys.argv[2]), int(sys.argv[3]); n = 0
for y in range(216, 235):
    s = a[e:z, y, 36:356]; v = np.array([np.bincount(s[:, x]).argmax() for x in range(320)]); d = (s != v).any(1); n += d.sum()
    if d.any(): print('sor', y, d.sum(), 'kocka, pl.', [int(i) + e for i in np.flatnonzero(d)[:5]])
print('hibas:', n)
