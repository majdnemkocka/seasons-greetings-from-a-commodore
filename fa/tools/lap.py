#!/usr/bin/env python3
"""lap.py felvetel kimenet.png kocka... : kockak egy lapon, Colodore-szinekkel. Ket egymast koveto kocka atlaga, ahogy a szem latja (ATL=0: anelkul)."""
import sys, os, numpy as np
from PIL import Image
P = np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)], np.uint16)
m = np.memmap(sys.argv[1] + '.raw', np.uint8, 'r').reshape(-1, 272, 384); w = int(os.environ.get('W', 3)); atl = int(os.environ.get('ATL', 1)); k = []
for q in map(int, sys.argv[3:]):
    a = P[m[q]]; a = (a + P[m[min(q + 1, len(m) - 1)]]) // 2 if atl else a; k.append(np.pad(a, ((0, 4), (0, 4), (0, 0)), constant_values=40).astype(np.uint8))
while len(k) % w: k.append(k[-1] * 0)
Image.fromarray(np.vstack([np.hstack(k[i:i + w]) for i in range(0, len(k), w)])).save(sys.argv[2])
