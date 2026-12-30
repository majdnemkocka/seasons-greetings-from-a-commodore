#!/usr/bin/env python3
"""A hangnemvaltas fenyei: build/kapcs.asm. A haz ablakai (a havon a fenyfolttal) es a lampa (az udvaraval) felvaltva alszik ki; cellankent egy lda/eor/sta."""
import numpy as np
d = np.load('build/kep.npz'); scr, col = d['scr'], d['col']
def cs(r,c,x):  # uj szin vagy None
    if 11<=r<=16 and c<=9:
        return {7:9,8:9}.get(x) if any(v==7 for v in V) and not(r>=14 and c<6) else None
    if r>=17 and c<=16 and 7 in V: return {7:15}.get(x)
    if 7<=r<=15 and 23<=c<=31:
        if 26<=c<=27 and 10<=r<=11 and 7 in V: return {7:11,1:12,8:9}.get(x)
        return {8:0,9:0}.get(x) if (8 in V or 9 in V) else None
A,B=[],[]
s2,c2=scr.copy(),col.copy()
for q in range(1000):
    r,c=divmod(q,40); 
    if 15<=c<25 and 5<=r<20: continue
    V=(scr[q]>>4,scr[q]&15,col[q]); n=[cs(r,c,v) for v in V]; n=[v if m is None else m for v,m in zip(V,n)]
    s=n[0]<<4|n[1]; L=A if c<=16 else B
    if s!=scr[q]: L.append((0x4400+q,s^scr[q])); s2[q]=s
    if n[2]!=col[q]: L.append((0xd800+q,n[2]^col[q])); c2[q]=n[2]
print('kapcsolt cellak', len(A), len(B))
f = open('build/kapcs.asm', 'w')
for n, L in (('kap_a', A), ('kap_b', B)): f.write(n + '\n' + ''.join(f'        lda ${a:04x}\n        eor #{x}\n        sta ${a:04x}\n' for a, x in L) + '        rts\n')
