#!/usr/bin/env python3
"""A jelenet zeneje a zene/stilus.txt szerint: "eredeti" = a jelenet sajat zeneje (zene_regi.py, regi lejatszo), K es S = a kozos zene/ mappa valtozatai. v1: a dallamszolam a merohoz (dallam.py)."""
import os, sys, runpy
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'zene')); sys.path.insert(1, os.path.dirname(os.path.abspath(__file__))); import stilus
J = 'gyertya'; st = stilus.melyik(J); regi = st == 'eredeti'
if regi: from zene_regi import v1
elif st == 'S': import suprem; v1 = suprem.gyertya().esem(0)
else: v1 = getattr(stilus, J)(st).esem(0)
if __name__ == '__main__':
    os.makedirs('build', exist_ok=True); a = lambda n, t: open('build/' + n, 'w').write('        !src "' + t + '"\n')
    a('zene_lejatszo.asm', 'src/zene_regi.asm' if regi else '../zene/zene2.asm'); a('zene_lejatszo_nl.asm', 'src/zene_nl_regi.asm' if regi else '../zene/zene2_nl.asm')
    if regi: runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'zene_regi.py'), run_name='__main__')
    else: stilus.keszit(J)
