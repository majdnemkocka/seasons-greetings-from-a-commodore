"""fekete.py film : egykockas kihagyasok (villanas) keresese: a szomszedaihoz kepest kiugro kockak"""
import sys, numpy as np
m = np.memmap(sys.argv[1] + '.raw', np.uint8, 'r').reshape(-1, 272, 384)[:, 36:236, 32:352]; n = np.array([(k > 0).sum() for k in m]); d = [(i, int(n[i - 1]), int(n[i]), int(n[i + 1])) for i in range(1, len(n) - 1) if min(n[i - 1], n[i + 1]) > 60 and (n[i] < .6 * min(n[i - 1], n[i + 1]) or n[i] > 1.6 * max(n[i - 1], n[i + 1]))]
print('kiugro kockak:', len(d), d[:12])
