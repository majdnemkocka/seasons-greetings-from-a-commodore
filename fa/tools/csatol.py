#!/usr/bin/env python3
"""csatol.py karacsony-mappa : a rakozelites vegere (zoom/zaro.asm) bekoti a karacsonyfat az ideiglenes ujrainditas helyere."""
import sys, re
f = sys.argv[1] + '/zoom/zaro.asm'; s = open(f).read()
if 'karacsonyfa: F1' in s: sys.exit()
a = s.index('        ldx #110                ; a szoba.'); b = s.index('var     lda kt\n')
s = s[:a] + '''csatl   lda #0                  ; a megszakitas a pelyhek mutatoit irna a betoltott reszbe
        sta $d015
        jsr link_load_next_comp ; a szoba all, a karacsonyfa: F1 ($0810-), F1b ($4000-$4fff), F2 ($6000-$7fff), F3 ($9e00-$bfff) kozben betolt
        jsr link_load_next_comp
        jsr link_load_next_comp
        jsr link_load_next_comp
        lda #$40
        sta $d404
        sta $d40b
        sei
        lda #0
        sta $d01a
        ldx #$ff
        txs
        jmp $0810
''' + s[b:]
a = s.index('szor    sta .sz+1'); b = s.index('zi      !byte 0\n'); s = s[:a] + s[b:]
s = re.sub(r'(sorr|hokep) +!bin .*\n', '', s); open(f, 'w').write(s)
