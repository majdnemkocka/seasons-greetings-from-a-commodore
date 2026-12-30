"""Szinterkep-bajtok egy arnyalattal sotetebbre (legfeljebb 5 lepesben fekete; a szurke szurke marad, a barna barna),
es a 250 cellas negyed bejarasi sorrendje: szetszort, hogy ne latsszon benne minta."""
import random
le = {0: 0, 1: 15, 15: 12, 12: 11, 11: 0, 9: 0, 6: 0, 2: 9, 8: 9, 10: 8, 4: 11, 14: 11, 5: 11, 3: 12, 13: 15, 7: 15}
open('build/sotetebb.bin', 'wb').write(bytes(le[b >> 4] * 16 + le[b & 15] for b in range(256)))
s = list(range(250)); random.Random(5).shuffle(s)
open('build/sorrend.bin', 'wb').write(bytes(s))
