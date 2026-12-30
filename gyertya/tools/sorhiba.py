"""sorhiba.py film [elso]: a fustcsikban egy-egy kilogo vagy hianyzo sor keresese"""
import sys, numpy as np
m = np.memmap(sys.argv[1] + '.raw', np.uint8, 'r').reshape(-1, 272, 384)[:, 36:235, 165:232]; e = int(sys.argv[2]); H = []
c = np.loadtxt(sys.argv[1] + '.csv', delimiter=',', dtype=int)[-len(m):]
for i in range(e, len(m)):
    a = m[i] == 12; n = a.sum(1); x = np.where(n > 0, (a * np.arange(67)).sum(1) / np.maximum(n, 1), np.nan); h = []
    for y in range(1, 198):
        if n[y - 1] and n[y + 1] and (not n[y] or abs(x[y] - (x[y - 1] + x[y + 1]) / 2) > 5): h.append(y)
    if h or n[:3].sum() == 0: H.append((i, h, int((n > 0).argmax()), c[i].tolist()))
print('hibas kocka', len(H), 'ebbol', len(m) - e); print(*H[:14], sep='\n')
