#!/usr/bin/env python3
"""veginc.py gyertya-mappa : a gyertya vegzonajanak cimei (build/veg.inc) es a zona kepe az onallo futashoz (build/zona.bin)"""
import re, sys
g = sys.argv[1] + '/build/'; L = {m[1]: int(m[2], 16) for m in re.finditer(r'^\s*(\w+)\s*= \$([0-9a-f]+)', open(g + 'gy.lab').read(), re.M)}
d = open(g + 'gy1.prg', 'rb').read(); a = d[0] | d[1] << 8; z = d[2 + 0xa000 - a:2 + 0xb000 - a]; i = z.index(bytes([0xe6, L['vseb']]))
with open('build/veg.inc', 'w') as f:
    for q in 'vseb vg vroll vkt vfej fu_p0 cs_x0 cs_k0 cs_d cs_sz veg_be hang_be hz'.split(): f.write(f'gy_{q} = {L[q]}\n')
    f.write(f'gy_gyors = {0xa000 + i}\n')
assert L['cs_x4'] - L['cs_x0'] == 48 and L['cs_k4'] - L['cs_k0'] == 48 and L['fu_p2'] - L['fu_p0'] == 336, L
open('build/zona.bin', 'wb').write(z); print('gyertya vegzonaja:', len(z), 'bajt, gyorsitas', hex(0xa000 + i))
