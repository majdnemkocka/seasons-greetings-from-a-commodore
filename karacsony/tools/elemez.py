"""allo kockak es lapok: elemez.py felvetel [lap.png kocka,kocka,...]"""
import numpy as np, sys
from PIL import Image, ImageDraw
b = sys.argv[1]; m = np.memmap(b + '.raw', np.uint8, 'r').reshape(-1, 272, 384)
if len(sys.argv) > 2:
    pal = np.fromfile(b + '.pal', np.uint8).reshape(16, 3); k = [int(x) for x in sys.argv[3].split(',')]; c = 4
    o = Image.new('RGB', (384 * c, 272 * ((len(k) + c - 1) // c)))
    for i, f in enumerate(k):
        q = Image.fromarray(pal[m[f]]); ImageDraw.Draw(q).text((2, 2), str(f), fill=(255, 255, 0)); o.paste(q, (i % c * 384, i // c * 272))
    o.save(sys.argv[2])
else:
    same = [i for i in range(1, len(m)) if not np.count_nonzero(m[i] != m[i - 1])]
    r = []
    for i in same:
        if r and r[-1][1] == i - 1: r[-1][1] = i
        else: r.append([i, i])
    print('allo kockak:', [(a, z - a + 1) for a, z in r])
    print('atlagos fenyesseg 50 kockankent:', [int(np.count_nonzero(m[i]) / 1000) for i in range(0, len(m), 50)])
