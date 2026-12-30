"""meres.py film : terheles (MERES=1 forditasnal) es kihagyott kockak utesenkent"""
import numpy as np, sys
c = np.loadtxt(sys.argv[1] + '.csv', delimiter=',', dtype=int); t = c[:, 2] + 256 * c[:, 3]; u = c[:, 5] - 1; m = c[:, 1]
print('kocka', len(c), 'ido', t[-1], 'kihagyott', c[:, 4].max(), 'utes', u[-1]); print('kihagyasok uteseben:', [int(u[i]) for i in range(1, len(c)) if c[i, 4] > c[i - 1, 4]][:60])
g = (u >= 13) & (u < 124)
if g.any() and m.max(): print('utesenkenti csucs:', [int(m[u == k].max()) for k in range(13, 124) if (u == k).any()]); print('munka felsor (156-bol): median', np.median(m[g]), '95%', np.percentile(m[g], 95), 'csucs', m[g].max())
