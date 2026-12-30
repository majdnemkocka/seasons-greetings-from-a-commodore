#!/usr/bin/env python3
"""proba.py ki_mappa [varos-A ...]: egy jelenet zeneje onallo .prg-kent, a jelenet nelkul: ciklus, meret, gyors hangproba (kell: py65, pyresidfp, soundfile). NOHANG=1: csak meres."""
import sys, os, statistics as st; from multiprocessing import Pool
import stilus, zlib2
def egy(a):
    ki, q = a; j, s = q.split('-'); d = getattr(stilus, j)(s) if s else getattr(stilus, j)(); d.adat(f'{ki}/{q}_adat.asm'); zlib2.fordit(q, ki); K = d.utes * d.N; cy, reg, L = zlib2.futtat(q, K, ki)
    if 'NOHANG' not in os.environ: zlib2.hang(reg, f'{ki}/{q}.wav')
    return f'{q:10} {K} kocka, {L["zene_veg"] - L["zene_kezd"]} bajt, {d.hang} hang, ciklus max {max(cy)} atlag {st.mean(cy):.0f}'
if __name__ == '__main__':
    os.makedirs(sys.argv[1], exist_ok=True)
    with Pool(4) as p: print('\n'.join(p.map(egy, [(sys.argv[1], q) for q in sys.argv[2:] or [f'{j}-{s}' for j in ('varos', 'hoember') for s in 'ABCD']])))
