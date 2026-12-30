#!/usr/bin/env python3
"""meres.py film.csv : utesenkenti terheles. A munka a 236. sortol tart; 312 sor egy kocka. (MERES=1-gyel forditott programhoz)"""
import numpy as np, sys
c = np.loadtxt(sys.argv[1], delimiter=',', dtype=int)
s = 0 if c[0, 2] > 0 and c[0, 2] < 113 else np.argmax((c[:, 2] == 1) & (np.arange(len(c)) > 60)); c = c[s:]; c[:, 0] *= 2; print('elso kocka', s)
k = np.diff(c[:, 1]) % 256
for a in range(0, 113, 8):
    q = (c[1:, 2] > a) & (c[1:, 2] <= a + 8)
    if q.any(): print(f'utes {a:3d}: {q.sum()} kocka, kihagyott {k[q].sum()}, munka vege (sor) median {np.median(c[1:][q, 0]):.0f}, 95% {np.percentile(c[1:][q, 0], 95):.0f}, csucs {c[1:][q, 0].max()}')
