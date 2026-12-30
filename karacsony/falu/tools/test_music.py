#!/usr/bin/env python3
"""A zenelejatszot 6502-modellben futtatja, es osszeveti a kottaval."""
import json, math, re
from py65.devices.mpu6502 import MPU
lab = {m[1]: int(m[2], 16) for m in re.finditer(r'^\s*(\w+)\s*= \$([0-9a-f]+)', open('build/labels.txt').read(), re.M)}
prg = open('build/village.prg', 'rb').read(); m = MPU()
base = prg[0] | prg[1] << 8
for i, b in enumerate(prg[2:]): m.memory[base + i] = b
def call(a):
    m.memory[0x1fe] = 0; m.sp = 0xfd; m.memory[0x1fe] = 0xfe; m.memory[0x1ff] = 0xff; m.pc = a; c = m.processorCycles
    while m.pc != 0xffff: m.step()
    return m.processorCycles - c
m.memory[lab['songlo']] = m.memory[lab['songhi']] = 0
J = json.load(open('build/music.json')); V = J['V']; call(lab['music_init'])
cyc = bad = n = 0; total = sum(e[2] for e in V[0])
want = [[(i, note, k, dur) for i, note, dur in v for k in range(dur)] for v in V]
for t in range(total * 2):
    cyc = max(cyc, call(lab['music_play']))
    for v in range(3):
        i, note, k, dur = want[v][t % total]
        if k != 6 or dur < 12 or i not in J['LEAD']: continue       # az akkordok es a dobok hangja szandekosan ugral
        f = m.memory[0xd400 + 7 * v] + 256 * m.memory[0xd401 + 7 * v]
        got = 57 + 12 * math.log2(f * 985248 / 16777216 / 440); n += 1; bad += not -.05 < got - note < .3    # 0-21 cent szalaglebeges
print(f'{n} hang ellenorizve ket korben, {bad} hibas; lejatszo legfeljebb {cyc} ciklus')
assert not bad
