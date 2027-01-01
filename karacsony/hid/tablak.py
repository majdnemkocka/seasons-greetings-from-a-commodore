"""Az atvezeto tablai: a homotoré a nyitobol, es az emelkedes gorbeje. A havas terkep/talaj tablai nem kellenek."""
import math, re
t = open('../nyito/build/tables.asm').read()
blk = dict(re.findall(r'^(\w+)\n((?:[ \t]+!byte.*\n)+)', t, re.M))
kell = [f'{c}0{i}' for i in range(8) for c in 'xp'] + 'pimg vy0l vy0h vy1l vy1h vsl vsh vbase gust osl osh hb hc hch'.split()
o = ''.join(k + '\n' + blk[k] for k in kell)
s = open('../nyito/build/sway.bin', 'rb').read()
o += 'svl\n        !byte ' + ','.join(map(str, s[:64])) + '\nsvh\n        !byte ' + ','.join(map(str, s[64:128])) + '\n'
N = 250                                     # 247 -> 51. sor, lassan indul es lassan all meg
y = [round(247 - 196 * (.5 - .5 * math.cos(math.pi * i / N))) for i in range(N)] + [51]
o += 'emtab\n        !byte ' + ','.join(map(str, y)) + '\n'
open('build/hidtab.asm', 'w').write(o)
open('build/hidtab_const.asm', 'w').write(''.join(l + '\n' for l in t.split('\n') if re.match(r'(PITCH|ROWS|RING|YTOP|WRAP) =', l)))
def lab(f): return {m[1]: int(m[2], 16) for m in re.finditer(r'^\s*(\S+)\s*=\s*\$([0-9a-f]+)', open(f).read(), re.M)}
f, n = lab('../falu/build/labels.txt'), lab('../nyito/build/labels.txt')
c = ''.join(f'{k} = {f[k]}\n' for k in 'MAPS SCR_A SCR_B SNOW NFAR NMID NNEAR FGRP f_x f_y f_lim m_x m_y m_lim n_x n_y n_yh n_spd n_tol m_tol fg_end sway_far sway_mid sway_near skyline FALU_be0 FALU_be1 FALU_be2 FALU_be3'.split())
c += ''.join(f'NY_{k} = {n[k]}\n' for k in 'p00 p01 yirq ynew rate2 vlev vtodo vsy'.split())
import os
n1 = os.path.getsize('../build/e1.prg') - 2
c += f'CSOM1 = $e000\nCSOM2 = {0xe000 + n1}\n'
open('build/falu.inc', 'w').write(c)
