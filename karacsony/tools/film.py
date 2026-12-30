#!/usr/bin/env python3
"""VICE-felvetel tavoli monitorral.  film.py lemez kimenet_mappa masodperc,masodperc,...  (gepi ido az inditastol)"""
import socket, sys, subprocess, time, re, os
d64, out, times = sys.argv[1], sys.argv[2], [float(x) for x in sys.argv[3].split(',')]
os.makedirs(out, exist_ok=True); port = 6600 + os.getpid() % 300; HZ = 985248
v = subprocess.Popen(['xvfb-run', '-a', 'x64sc', '-default', '-pal', '-warp', '-sounddev', 'wav', '-soundarg', '/dev/null', '-remotemonitor', '-remotemonitoraddress', f'ip4://127.0.0.1:{port}', '-VICIIextpal', '-VICIIpalette', 'colodore', '-autostart', d64], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
import signal; signal.signal(signal.SIGTERM, lambda *a: sys.exit(1))
def conn():
    for _ in range(80):
        try: return socket.create_connection(('127.0.0.1', port), timeout=3)
        except OSError: time.sleep(.1)
S = None
def ask(cmds, wait=.1):
    global S
    if S is None: S = conn(); assert S, 'nincs kapcsolat a VICE-szal'
    S.settimeout(wait); r = b''
    for c in cmds:
        S.sendall(c.encode() + b'\n')
        try:
            while True:
                d = S.recv(65536)
                if not d: S = None; return r.decode('latin1')
                r += d
        except OSError: pass
    return r.decode('latin1')
if os.environ.get("KEP"):
    print(ask(["undump \"%s\"" % os.environ["KEP"]], .5)[-200:])
try:
    for t in times:
        while True:
            r = ask(['r']); m = re.findall(r'\s(\d{6,})\s*$', r, re.M)
            c = int(m[-1]) if m else 0
            if os.environ.get('DBG'): print(repr(r), c, flush=True)
            if c >= t * HZ: break
            ask(['x'], .05); time.sleep(min(.5, max(.02, (t * HZ - c) / 1.2e7)))
        p = f'{out}/{t:07.2f}.png'; R = ask([f'screenshot "{os.path.abspath(p)}" 2'] + sys.argv[4:]); print(R if len(sys.argv) > 4 else "", t, round(c / HZ, 2), r.strip().split('\n')[-2][:60] if r else '', flush=True); ask(['x'], .05)
finally: os.killpg(v.pid, signal.SIGKILL)
