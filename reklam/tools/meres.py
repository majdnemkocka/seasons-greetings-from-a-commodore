#!/usr/bin/env python3
"""meres.py film : reszenkent a foprogram egy korenek terhelese (MERES=1 forditasnal, felsorban) es a kihagyott kockak szama"""
import numpy as np, sys
c=np.loadtxt(sys.argv[1]+'.csv',delimiter=',',dtype=int); m,b,k,j,fz=(c[:,i] for i in range(5)); N='ho ho2 gep fuggony mem fuggony szin fuggony fa fa+pehely fuggony szkop fuggony cpm fuggony finale cedula zarohang vege'.split()
for q in range(19):
    g=np.where(fz==q)[0]
    if len(g)>2: print(f'{q:2} {N[q]:10} kocka {g[0]:4}-{g[-1]:4}  kepkocka {len(g):4}  kimaradt {k[g[-1]-1]:3}  rajz/mp {50*(1-k[g[-1]-1]/len(g)):.0f}')
