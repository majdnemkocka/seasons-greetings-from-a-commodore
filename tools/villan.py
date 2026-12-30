"""villan.py felvetel... : egykockas villanasok: kockak, amelyek mindket szomszedjuktol sokban ternek el, mikozben a ket szomszed hasonlo. Csak a kep belseje."""
import sys, numpy as np
for b in sys.argv[1:]:
    m = np.memmap(b + '.raw', np.uint8, 'r').reshape(-1, 272, 384); d1 = np.zeros(len(m)); d2 = np.zeros(len(m)); a = b_ = None
    for i in range(len(m)):
        k = m[i, 36:236:2, 32:352:2]
        if a is not None: d1[i] = np.count_nonzero(k != a)
        if b_ is not None: d2[i] = np.count_nonzero(k != b_)
        b_, a = a, k
    r = [(i, int(d1[i]), int(d1[i + 1]), int(d2[i + 1])) for i in range(1, len(m) - 1) if min(d1[i], d1[i + 1]) > 60 + 2.2 * d2[i + 1] and min(d1[i], d1[i + 1]) > 1.6 * np.median(d1[max(0, i - 25):i + 25])]
    print(b, 'kocka', len(m), 'gyanus', len(r), r[:12], flush=True)
