"""fenyek.py film : a felvetel minden kockajan megvan-e a fuzer osszes elol levo fenye (BLOKK=0150,51 es FIGY=..,0013 mellett)"""
import sys, numpy as np; sys.path.insert(0, 'tools'); from rajz import ALAK
f = sys.argv[1]; m = np.memmap(f + '.raw', np.uint8, 'r').reshape(-1, 272, 384); c = np.loadtxt(f + '.csv', delimiter=',', dtype=int); b = np.fromfile(f + '.blk', np.uint8).reshape(len(c), -1)[:, :81]
k0 = len(c) - len(m); C = (10, 7, 13, 14); NF = 34; FH = [72 - i * 1.9 for i in range(NF)]; ossz = hi = 0; rossz = {}
for q in range(1, len(m)):
    if not 33 <= c[k0 + q, 5] - 1 < 124: continue
    best = None
    for o, oa in ((0, 0), (1, 1), (0, 1), (1, 0), (-1, 0), (-1, -1)):
        if k0 + q + max(o, oa) >= len(c): continue
        l = b[k0 + q + o][::-1]; ny, em = ALAK[c[k0 + q + oa, 7]]; ut = c[k0 + q + o, 5] - 1; hib = []; n = 0
        for j in range(0, 60, 2):
            x, i = int(l[j]), int(l[j + 1])
            if i >= NF: break
            y = round(210 - FH[i] * ny - em - 3); X, Y = x - 24 + 32 + 11, y - 14 + 3; n += 1       # a kep 35 sorral lejjebb kezdodik, a sprite 1 sorral kesobb
            if (m[q][Y - 5:Y + 7, X - 5:X + 8] == C[(ut + NF - 1 - i) & 3]).sum() < 14: hib.append((j // 2, i))
        if best is None or len(hib) < len(best[0]): best = (hib, n)
    ossz += best[1]; hi += len(best[0])
    if best[0]: rossz[q] = best[0]
print('fenyek:', ossz, 'hianyzik:', hi, 'kocka hibaval:', len(rossz), list(rossz.items())[:8])
