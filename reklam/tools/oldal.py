#!/usr/bin/env python3
"""Az oldalso mozgasok adatai a kesz kepbol (rajz.py hivja): a diotoro masodik fazisa (XOR), a kis fa egoinek ket felvaltva vilagito csoportja. Kimenet: build/oldal.inc"""
import numpy as np
KEP, BM = 0x4400, 0x6000
DISZ = (12, 84), (28, 92), (20, 100), (12, 108), (28, 116), (4, 124), (20, 124), (36, 132), (12, 132), (28, 136)
def ment(bm, sz):
    """bm: 25x40x8 bajt, sz: 25x40 (f<<4|g). A paratlan egok halvanyan indulnak: sz helyben valtozik."""
    # --- diotoro: 36-37. oszlop, a kalap jelvenye, szem, bajusz 1 keppontot bolint, az all leesik
    r0, o0 = 7, 36; A = np.unpackbits(bm[r0:11, o0:o0 + 2], axis=2).reshape(4, 2, 8, 8).transpose(0, 2, 1, 3).reshape(32, 16); B = A.copy()
    fej = 72 - 56; B[fej + 1:fej + 12] = A[fej:fej + 11]; B[4:8] = A[3:7]
    B[fej + 12:fej + 16] = 1; B[fej + 12:fej + 16, 4:12] = 0; B[fej + 12, 5:11:2] = 1   # nyitott szaj, felul fogak
    b = np.packbits(B.reshape(4, 8, 2, 8).transpose(0, 2, 1, 3), axis=3)[..., 0]; dio = []
    for r in range(4):
        for o in range(2):
            x = b[r, o] ^ bm[r0 + r, o0 + o]
            if x.any(): dio.append((BM + (r0 + r) * 320 + (o0 + o) * 8, x))
    # --- egok
    ego = []
    for r in range(9, 18):
        for o in range(5):
            s = int(sz[r, o]); x = 0
            for h in (4, 0): x |= {7: 15, 10: 8}.get(s >> h & 15, 0) << h
            if x:
                k = min(range(10), key=lambda i: (DISZ[i][0] - o * 8 - 4) ** 2 + (DISZ[i][1] - r * 8 - 4) ** 2)
                ego.append((KEP + r * 40 + o, x)); sz[r, o] ^= x * (k & 1)
    by = lambda n, d: n + ' !byte ' + ','.join(str(int(v)) for v in d) + '\n'
    open('build/oldal.inc', 'w').write(f'NDIO = {len(dio)}\nNEGO = {len(ego)}\n!macro oldal_adat {{\n' + by('dio_l', [a & 255 for a, _ in dio]) + by('dio_h', [a >> 8 for a, _ in dio])
        + by('dio_x', [v for _, x in dio for v in x]) + by('ego_l', [a & 255 for a, _ in ego]) + by('ego_h', [a >> 8 for a, _ in ego]) + by('ego_x', [x for _, x in ego]) + '}\n')
