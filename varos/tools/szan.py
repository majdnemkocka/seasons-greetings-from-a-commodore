#!/usr/bin/env python3
"""A szan sprite-jai: vagtazo renszarvasok (izuletes vaz, 6 fazis), Mikulas a szanon, orrfeny, ajandek, szikra. Lasd gen.py."""
import numpy as np, math
from PIL import Image, ImageDraw
Q, FAZ, MAG = 8, 8, 35
def szarvas(f, cx, cy, w, orr=True, gy=0.0):
    """egy renszarvas a w x MAG vasznon; f: fazis 0..1, (cx, cy) a torzs kozepe"""
    im = Image.new('L', (w * Q, MAG * Q)); d = ImageDraw.Draw(im); T = 2 * math.pi
    def vonal(p, v): d.line([(x * Q, y * Q) for x, y in p], fill=255, width=int(v * Q), joint='curve'); [d.ellipse([(x - v / 2) * Q, (y - v / 2) * Q, (x + v / 2) * Q, (y + v / 2) * Q], fill=255) for x, y in p]
    b = 1.1 * math.sin(T * f + .6); do = .10 * math.sin(T * f)                # torzs ringasa es bolintasa
    R = lambda x, y: (cx + x * math.cos(do) - y * math.sin(do), cy + b + x * math.sin(do) + y * math.cos(do))
    vonal([R(-7.5, .3), R(-2, -.3), R(4.5, -.2), R(7.5, -.6)], 7); vonal([R(-7, .6), R(-4, .4)], 7.8)
    n = R(8.5, -1.5); fej = (n[0] + 5.2, n[1] - 8.2 + .5 * math.sin(T * f + 1)); vonal([n, (n[0] + 2.6, n[1] - 4.5), fej], 4.2)
    vonal([fej, (fej[0] + 5.2, fej[1] + 2.4)], 3.1); vonal([(fej[0] - 1, fej[1] - .6), (fej[0] - 3.4, fej[1] - .8)], 1.4)        # pofa, ful
    a = (fej[0] - .3, fej[1] - 1.6)                                          # agancs: hatrahajlo szar, agak
    for dx in (0, 2.6):
        vonal([(a[0] + dx, a[1]), (a[0] + dx - 2.6, a[1] - 3.4), (a[0] + dx - 2.4, a[1] - 7.6), (a[0] + dx - .8, a[1] - 9.6)], 1.15)
        vonal([(a[0] + dx - 2.4, a[1] - 3.2), (a[0] + dx + .4, a[1] - 5.2)], 1.05)
    vonal([(a[0] - 2.4, a[1] - 6.6), (a[0] - 5.0, a[1] - 8.8)], 1.05)
    vonal([R(-10.5, -2), R(-13, -3.4)], 2)
    for (hx, hy), e, elso in (((-7.5, 2.5), .0, 0), ((-7.0, 2.5), .13, 0), ((6.2, 2.4), .52, 1), ((6.6, 2.2), .64, 1)):
        p = T * (f - e); lend = math.sin(p); hajl = max(0, math.cos(p))
        t1 = lend * .95 + (.12 if elso else -.12)                             # comb: + elore
        t2 = t1 - (.25 + 1.25 * hajl) if elso else t1 - (.15 + .9 * hajl) + (.0)
        h = R(hx, hy); k = (h[0] + 6.0 * math.sin(t1), h[1] + 6.0 * math.cos(t1)); l = (k[0] + 6.4 * math.sin(t2), k[1] + 6.4 * math.cos(t2))
        vonal([h, k], 2.7); vonal([k, l], 1.7)
    return (np.asarray(im.resize((w, MAG), Image.BOX)) > 112).astype(np.uint8), (fej[0] + 6.4, fej[1] + 2.4)
def miksprite(test=3):
    """a Mikulas es a szan ugyanazzal a gorbe vonalu rajzolassal, mint a szarvasok; 48 keppont szeles rajz, 24 dupla szeles keppontra szavaztatva"""
    im = Image.new('L', (48 * Q, MAG * Q)); d = ImageDraw.Draw(im); F, R, B = 1, 2, 3
    P = lambda p: [(x * Q, y * Q) for x, y in p]
    def gorbe(p, n=14):                                                      # Catmull-Rom a pontokon at
        p = [p[0]] + list(p) + [p[-1]]; o = []
        for a, b, c, e in zip(p, p[1:], p[2:], p[3:]):
            for t in np.linspace(0, 1, n, endpoint=False): o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - e[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + e[k]) * t ** 3) for k in (0, 1)))
        return o + [p[-1]]
    def vonal(p, v, c): d.line(P(p), fill=c, width=int(v * Q), joint='curve'); [d.ellipse([(x - v / 2) * Q, (y - v / 2) * Q, (x + v / 2) * Q, (y + v / 2) * Q], fill=c) for x, y in (p[0], p[-1])]
    def folt(p, c): d.polygon(P(gorbe(p)), fill=c)
    def kor(x, y, a, b, c): d.ellipse([(x - a) * Q, (y - b) * Q, (x + a) * Q, (y + b) * Q], fill=c)
    folt([(2, 20), (1.5, 14), (5, 9), (11, 7.5), (17, 11), (19, 16), (18, 22), (3, 22)], B)                             # puttony
    vonal(gorbe([(6, 9.5), (9, 12), (13, 10)]), 1.2, 0); vonal(gorbe([(4, 12), (4, 15), (5, 18)]), 1, F)                      # szaja, feny rajta
    folt([(17, 21), (18, 13.5), (22, 10.5), (27, 12), (30, 16), (31, 21)], R)                                              # kabat
    vonal(gorbe([(24, 14.5), (28, 17), (34, 17.2)]), 3, R); vonal([(34, 17.2), (36, 17)], 2.6, F)                               # kar, kesztyu
    kor(24.6, 8, 3.6, 3.4, B); folt([(22.6, 9), (28.6, 8.6), (29.5, 12), (26.5, 15), (23, 13)], F)                             # arc, szakall
    folt([(20.6, 6.6), (21.5, 2.6), (24.5, 1), (28, 3.4), (29, 6.4)], R); vonal(gorbe([(23, 2), (19, 2.2), (17, 5)]), 2, R)      # sapka hatrahajlo vege
    kor(16.8, 6, 1.6, 1.5, F); vonal([(20.8, 6.6), (28.8, 6.2)], 1.6, F)
    folt([(3, 15.5), (5, 19), (11, 20.4), (28, 20.4), (35, 19), (38.5, 14.5), (42, 13.5), (43, 16), (40.5, 17), (39.5, 22), (34, 26.4), (12, 26.4), (5, 23.5), (1.5, 17)], test)      # szanteste
    vonal(gorbe([(5, 19.4), (11, 20.8), (28, 20.8), (35, 19.4), (38, 15.6)]), 1.1, F)                                       # havas perem
    vonal(gorbe([(3, 29), (8, 30.6), (34, 30.6), (42, 28.6), (45.5, 24.4), (43.6, 22.6)]), 1.5, B)                             # talp
    for x in (12, 31): vonal([(x, 26), (x - 1.5, 30)], 1.5, B)
    vonal([(36, 17.4), (48, 17.4)], .9, B)                                                                             # gyeplo
    k = np.asarray(im).reshape(MAG, Q, 24, 2 * Q).transpose(0, 2, 1, 3).reshape(MAG, 24, -1); n = np.stack([(k == c).sum(2) for c in range(4)], 2) / (2 * Q * Q)
    n[..., 0] *= .85; return n.argmax(2).astype(np.uint8)                   # 01 = $d025 feher, 10 = sajat piros, 11 = $d026 barna
def rudolf(f):
    a, o = szarvas((f + .8) % 1, 16, 19, 48); a[17, :14] = 1; return a, o
def par(f):                                              # ket szarvas 72 kepponton, a gyeplo alattuk fut
    a, o = szarvas(f, 14, 19, 72); b, o2 = szarvas((f + .45) % 1, 50, 19, 72); c = a | b; c[17, :50] = 1; c[17, 66:] = 1
    return c
if __name__ == '__main__':
    P = np.array([(0,0,0),(255,255,255),(129,51,56),(142,80,41)], np.uint8); k = []
    for i in range(FAZ):
        p = par(i / FAZ); r, o = rudolf(i / FAZ); s = np.hstack([np.repeat(miksprite(), 2, 1), p * 3, r * 3]); k.append(P[s])
    a = np.vstack(k); Image.fromarray(a).resize((a.shape[1] * 5, a.shape[0] * 5), 0).save('/tmp/szan.png'); print(o)
