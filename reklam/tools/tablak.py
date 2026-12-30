#!/usr/bin/env python3
"""Kis tablazatok: rugos leereszkedes, a kepcso osszeesese."""
import math
b = lambda d: '        !byte ' + ','.join(str(int(x) & 255) for x in d) + '\n'
open('build/rugo.inc', 'w').write(b(max(0, min(255, round(166 - 146 * math.exp(-i / 7) * math.cos(i * .24)))) for i in range(40)))
zm = [58, 57, 54, 48, 40, 32, 24, 17, 12, 8, 5, 3, 2, 1, 1, 1]
open('build/zaro.inc', 'w').write(f'ZN = {len(zm) - 1}\n.zm\n' + b(zm))
