"""nagyit.py film ki.png kocka... : 2,5x nagyitas, ket kocka atlaga"""
import sys, numpy as np; from PIL import Image; sys.path.insert(0, 'tools'); from haz import P
m = np.memmap(sys.argv[1] + '.raw', np.uint8, 'r').reshape(-1, 272, 384); P = P.astype(np.uint16)
a = np.hstack([((P[m[int(k)]] + P[m[int(k) + 1]]) // 2).astype(np.uint8)[34:238, 38:352] for k in sys.argv[3:]]); Image.fromarray(a).resize((a.shape[1] * 3, a.shape[0] * 3), 0).save(sys.argv[2])
