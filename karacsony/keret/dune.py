"""A hotakaro teteje: 32 oszlop (egyenkent 4 keppont), korbeer. A nyito ugyanebbol keszit karaktereket, ezert a kupac helyben marad."""
import math
_v = [2.2 * math.sin(i * 2 * math.pi / 32 + .6) + 1.5 * math.sin(i * 2 * math.pi / 32 * 3 + 2) + .7 * math.sin(i * 2 * math.pi / 32 * 5 + 1) for i in range(32)]
DUNE = [round((x - min(_v)) / (max(_v) - min(_v)) * 7) for x in _v]    # 0..7
MAG = 17                                                                  # ennyivel magasabb mindenutt: 17-24 keppont, azaz 2-3 karaktersor
if __name__ == '__main__': open('build/dune.asm', 'w').write(f'MAG = {MAG}\ndune    !byte ' + ','.join(map(str, DUNE)) + '\n')
