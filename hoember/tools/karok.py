"""karok.py film : hany kockan veszi el egy feny a sal / kar sprite-jat, mielott annak kepe veget er (BLOKK=0150,51)"""
import sys, numpy as np; sys.path.insert(0, 'tools'); from rajz import ALAK
import re; F0, L = (float(x) for x in re.search(r'FH = \[(\d+) - i \* ([\d.]+)', open('tools/gen.py').read()).groups()); NF = int(re.search(r'^NF = (\d+)', open('tools/gen.py').read(), re.M)[1])
c = np.loadtxt(sys.argv[1] + '.csv', delimiter=',', dtype=int); b = np.fromfile(sys.argv[1] + '.blk', np.uint8).reshape(len(c), -1)[:, :81]; r = {5: [], 6: [], 7: []}
for q in range(len(c)):
    if not 33 <= c[q, 5] - 1 < 124: continue
    l = b[q][::-1]; ny, em = ALAK[c[q, 7]]
    for n, h, v in ((5, 82, 15), (6, 66, 1), (7, 66, 1)):
        i = int(l[2 * n + 1])
        if i < NF and round(210 - (F0 - i * L) * ny - em) - 3 - 6 + 3 * (n == 7) < round(210 - h * ny - em) + v: r[n].append((q, i))
print({n: (len(v), v[:6]) for n, v in r.items()})
