#!/usr/bin/env python3
"""toro.py lemez masodperc 'parancsok;...' ...: a megadott idonel megall, majd minden csoport parancsait kiadja; csoportonkent a kovetkezo toresig fut (x)."""
import sys, os, runpy, time, re
sys.argv, extra = [sys.argv[0], sys.argv[1], '/tmp/toro', sys.argv[2]], sys.argv[3:]
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'film.py')).read()
src = src.replace("finally: os.killpg", """    for g in extra:
        cs = g.split(';')
        print('=====', g); print(ask(cs[:-1] if cs[-1] == 'x' else cs, .25))
        if cs[-1] == 'x':
            S.settimeout(8); S.sendall(b'x\\n'); r = b''
            t0 = time.time()
            while time.time() - t0 < 10:
                try: r += S.recv(65536)
                except OSError: break
                if b'Stop on' in r: break
            print(r.decode('latin1')[-1500:])
finally: os.killpg""")
exec(compile(src, 'film', 'exec'))
