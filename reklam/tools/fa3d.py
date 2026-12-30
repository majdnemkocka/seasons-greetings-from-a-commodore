#!/usr/bin/env python3
"""Forgo, arnyekolt fenyo: hatos forgasszimmetria, 60 fok = 16 fazis (3,75 fokonkent), 96x96 keppont.
Kimenet: build/fa_a.bin (0-6, $e000-ra), build/fa_b.bin (7-15, $a400-ra), build/fa_szin.bin (12x12 cella szine), build/fa.png"""
import numpy as np
from PIL import Image
S = 96; YS = np.arange(S); TH = np.tile((np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]) + .5) / 16, (24, 24))
L = np.array([-.55, .5, -.67]); L /= np.linalg.norm(L)
def kep(fi, nagy=1):
    z = np.full((S, S), 1e9); f = np.zeros((S, S)); el = np.zeros((S, S), bool); id_ = np.full((S, S), -1)
    tri = []
    def kup(y0, y1, r, n, tip, be=.70, fel=0.):
        for i in range(12):
            v = []
            for k in (i, i + 1):
                a = fi + k * np.pi / 6 + n * np.pi / 6; q = r * (1 if k % 2 == 0 else be); v.append((q * np.sin(a), y1 - (0 if k % 2 == 0 else 3.5) , q * np.cos(a)))
            tri.append(((0, y0, 0), v[0], v[1], tip)); tri.append(((0, y1 - 7, 0), v[1], v[0], 'also'))
    kup(-44, -14, 19, 0, 'lomb'); kup(-30, 10, 30, 1, 'lomb'); kup(-10, 35, 41, 0, 'lomb')
    for i in range(6):                                       # torzs es csucsdisz
        a, b = fi + i * np.pi / 3, fi + (i + 1) * np.pi / 3; p = lambda a, r, y: (r * np.sin(a), y, r * np.cos(a))
        tri += [(p(a, 6, 30), p(a, 6, 47), p(b, 6, 47), 'torzs'), (p(a, 6, 30), p(b, 6, 47), p(b, 6, 30), 'torzs'), ((0, -49, 0), p(a, 6, -42.5), p(b, 6, -42.5), 'csucs'), ((0, -36, 0), p(b, 6, -42.5), p(a, 6, -42.5), 'csucs')]
    t = np.radians(13)
    X, Y = np.meshgrid(np.arange(S) + .5, np.arange(S) + .5)
    for q, (a, b, c, fj) in enumerate(tri):
        w = []
        for x, y, zz in (a, b, c): yy = y * np.cos(t) - zz * np.sin(t) * 1.0; w.append((x + 48, -zz * np.sin(t) * 1.15 * -1 + y * np.cos(t) + 47.0, zz * np.cos(t) * -1 + y * np.sin(t) * -1))
        a, b, c = map(np.array, w); n = np.cross(b - a, c - a); n = n / (np.linalg.norm(n) + 1e-9); 
        if n[2] > 0: n = -n
        d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(d) < 1e-6: continue
        u = ((X - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y - a[1])) / d; v = ((b[0] - a[0]) * (Y - a[1]) - (X - a[0]) * (b[1] - a[1])) / d
        m = (u >= 0) & (v >= 0) & (u + v <= 1); Z = a[2] + u * (b[2] - a[2]) + v * (c[2] - a[2]); m &= Z < z
        s = np.dot(n, [L[0], -L[1], L[2]]); z[m] = Z[m]; id_[m] = q
        if fj == 'also': f[m] = .06
        elif fj == 'torzs': f[m] = np.clip(.2 + .7 * s, .05, 1)
        elif fj == 'csucs': f[m] = np.clip(.45 + .7 * s, .3, 1)
        else: f[m] = (np.clip(.06 + 1.0 * s, .06, .9) + .42 * np.clip((u + v) - .82, 0, .18) / .18 )[m]    # havas agvegek
    e = np.zeros((S, S), bool)
    ki = f > TH; k = id_ >= 0; ki[(k & ~(np.roll(k, 1, 1) & np.roll(k, -1, 1) & np.roll(k, 1, 0) & np.roll(k, -1, 0)))] = 1
    return ki & k, k
F = [kep(i * np.pi / 48)[0] for i in range(16)]
def bajt(b): return np.packbits(b.reshape(12, 8, 12, 8).transpose(0, 2, 1, 3), axis=3)[..., 0].tobytes()
if __name__ == '__main__':
    d = [bajt(f) for f in F]; open('build/fa_a.bin', 'wb').write(b''.join(d[:7])); open('build/fa_b.bin', 'wb').write(b''.join(d[7:]))
    osz = np.any(F, 0) | False; sz = np.zeros((12, 12), np.uint8)
    for r in range(12):
        for c in range(12):
            if osz[r * 8:r * 8 + 8, c * 8:c * 8 + 8].any(): sz[r, c] = 0x70 if r < 1 or (r == 1 and 0) else 0x80 if r == 11 and c in (5, 6) else 0xd0 if r in (3, 6, 10) else 0x50
    sz.tofile('build/fa_szin.bin')
    P = np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)], np.uint8)
    kk = [P[np.where(f, (sz >> 4).repeat(8, 0).repeat(8, 1), 0)] for f in F]; Image.fromarray(np.vstack([np.hstack(kk[:4]), np.hstack(kk[4:8])])).resize((1152, 576), 0).save('build/fa.png')
