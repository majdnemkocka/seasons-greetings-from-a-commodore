import sys; sys.path.insert(0, 'tools')
from rajz import *
tab, alap, hiba = test(); print('tipushiba', hiba)
by, ks = gyerekek()
def kirak(P, alak, elt, moz):
    P = P.copy()
    for y in range(SOR):
        z = y >= FELSO; t = tab[z * 2 + (y & 1), alap[alak, y] + elt(y)]; k = np.array([[b >> 6, b >> 4 & 3, b >> 2 & 3, b & 3] for b in t]).ravel(); P[40 + y, 60:100] = np.array([0, 12, 15, 1])[k]
    for i in range(2):
        r0, c0 = GYC[i]
        for n in range(20):
            a, b = ks[i][n]; q = by[i][moz[i]][n]; k = np.array([[v >> 6, v >> 4 & 3, v >> 2 & 3, v & 3] for v in q]); r, c = r0 + n // 4, c0 + n % 4; P[r * 8:r * 8 + 8, c * 4:c * 4 + 4] = np.array([0, a, 15, b])[k]
    return P
P = hatter()
import itertools
z = sum(len(set(P[r*8:r*8+8, c*4:c*4+4].ravel()) - {0}) > 3 for r in range(25) for c in range(40)); print('tulterhelt cella', z)

sp, K = spriteok(); print('sprite', len(sp) // 64)
def sprite(I, k, x, y, c, m=None):
    b = np.frombuffer(sp[(k - 32) * 64:(k - 32) * 64 + 63], np.uint8).reshape(21, 3); u = np.unpackbits(b, axis=1)
    for r in range(21):
        for q in range(24):
            yy, xx = y + r, x + q
            if not (0 <= yy < 200 and 0 <= xx < 320): continue
            if m is None: v = c if u[r, q] else None
            else: z = u[r, q & ~1] * 2 + u[r, q | 1]; v = [None, m[0], c, m[1]][z]
            if v is not None: I[yy, xx] = v
def teljes(P, alak, sw, rot, moz, karp=1, tw=0, fel=1):
    amp = lambda h: 15 * (max(h, 0) / 110) ** 1.5
    e = lambda y: int(np.clip(8 + round(sw * amp(SOR - y) / 2), 0, 15)) if y < FELSO else int(np.clip(4 + round(sw * amp(SOR - y) / 2), 0, 7))
    I = kirak(P, alak, e, moz).repeat(2, 1); ny, em = ALAK[alak]; yh = lambda h: int(round(40 + SOR - h * ny - em)); dx = lambda h: 160 + int(round(sw * amp(h)))
    a = math.radians(rot)
    for q, side in ((1, 'KARJ'), (-1, 'KARB')):
        c = math.cos(a) * q; ho = 0 if abs(c) > .8 else 1 if abs(c) > .45 else 2; n = ('KARJ' if c >= 0 else 'KARB'); x = dx(66) + int(round(22 * c)); sprite(I, K[n] + karp * 3 + ho, x if c >= 0 else x - 24, yh(66) - 17, 8)
    k = int(round(rot / 11.25)); sprite(I, K['SAL'] + int(np.clip(2 + round(k / 3), 0, 4)), dx(74) - 12, yh(79), 2, (9, 9))
    ang = lambda i: a + i * 2 * math.pi / 10 - tw * i / 37
    sprite(I, K['KALAP'] + 4, dx(103) - 24, yh(99) - 20, 8, (9, 2)); sprite(I, K['KALAP'] + 5, dx(103), yh(99) - 20, 8, (9, 2))
    if abs(k) <= 8: sprite(I, K['ARC'] + 8 + k, dx(90) - 12 + arcx(k), yh(98), 0); sprite(I, K['ORR'] + 8 + k, dx(90) - 12 + orrx(k), yh(90) - 6, 8)
    for i in range(37):
        h = 72 - i * 1.75; A = ang(i)
        r = max(math.sqrt(max(R * R - (h - c) ** 2, 0)) for c, R in GOMB)
        if math.cos(A) > 0: sprite(I, K['EGO'], dx(h) - 11 + int(round(r * math.sin(A))), yh(h) - 3, (10, 7, 13, 14)[i & 3])
    return I
if __name__ == '__main__':
    im = [PAL[teljes(P, *q)] for q in ((5, 0, 0, (0, 1), 1), (0, .7, 25, (2, 3), 0), (15, -1, -60, (4, 5), 2, 1.5), (8, .8, 160, (6, 7), 1, 2))]
    Image.fromarray(np.vstack([np.hstack(im[:2]), np.hstack(im[2:])]).repeat(2, 0).repeat(2, 1)).save('/tmp/p.png')
    Image.fromarray(np.vstack([np.hstack([np.unpackbits(np.frombuffer(sp[(r * 16 + c) * 64:(r * 16 + c) * 64 + 63].ljust(63, b'\0'), np.uint8).reshape(21, 3), axis=1) * 200 + 30 for c in range(16)]) for r in range(6)]).astype(np.uint8)).resize((1536, 504), 0).save('/tmp/s.png')
