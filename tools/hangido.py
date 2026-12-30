#!/usr/bin/env python3
"""film_teljes.py lemez kimenet darab [kor] : a teljes lemez egy darabjanak minden kockaja (VICE, PAL), a darab belepesetol a kovetkezo belepesig + 100 kocka.
A darabok a JELEK tablaban. kimenet.raw: 384x272 szinindex/kocka; kimenet.veg: a kovetkezo belepes kockaszama (ehhez illeszkedik a kovetkezo darab eleje).
Igy a teljes demo tobb szalon, parhuzamosan vehete fel, es hezag nelkul osszefuzheto (video_teljes.py)."""
import socket, struct, subprocess, sys, os, signal, time, threading
JELEK = [('keret', 0xc400, '851f78a2ff9aa9'), ('hid', 0xa400, '4c10a4a50148'), ('falu', 0x810, 'a90085078505'), ('zoom', 0x8000, '4c44814c0680'), ('fa', 0x810, '78a2ff9ad8a97f'),
         ('gyertya', 0xa000, '4c00b078a900a2'), ('varos', 0x810, 'a2ff9a5820e43c'), ('rozsa', 0x810, 'a2ff9ae88e20d08e21'), ('hoember', 0x810, 'a2ff9aa27da9009502'), ('reklam', 0x810, 'a2ff9aa58048a900'), ('keret', 0xc400, '851f78a2ff9aa9')]
src, out, dk = os.path.abspath(sys.argv[1]), sys.argv[2], 0; KOR = int(sys.argv[4]) if len(sys.argv) > 4 else 1; KEP = not os.environ.get('CSAKIDO')
port = 7000 + os.getpid() % 900; rid = 0
v = subprocess.Popen(['xvfb-run', '-a', 'x64sc', '-default', '-pal', '+autostart-warp', '-sounddev', 'wav', '-soundarg', out + '.wav', '-soundrate', '48000', '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}', '-autostart', src], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
signal.signal(signal.SIGTERM, lambda *a: sys.exit(1))
def le(k): os.killpg(v.pid, signal.SIGKILL); os._exit(k)
threading.Timer(float(os.environ.get('HATAR', 280)), lambda: le(3)).start()
def rd(k):
    b = bytearray()
    while len(b) < k:
        d = s.recv(k - len(b)); assert d; b += d
    return bytes(b)
def msg():
    h = rd(12); L, t, e, r = struct.unpack('<IBBI', h[2:]); return t, e, r, rd(L)
def cmd(c, body=b''):
    global rid; rid += 1; s.sendall(struct.pack('<BBIIB', 2, 2, len(body), rid, c) + body)
    while True:
        t, e, r, b = msg()
        if r == rid: assert not e, (hex(c), e); return b
def fut():
    cmd(0xaa)
    while True:
        t, e, r, b = msg()
        if t == 0x62: return struct.unpack('<H', b[:2])[0]
def olvas(a, z): return cmd(0x01, struct.pack('<BHHBH', 0, a, z, 0, 0))[2:]
def pont(a, z, felt=b''):
    k = struct.unpack('<I', cmd(0x12, struct.pack('<HHBBBB', a, z, 1, 1, 4, 0))[:4])[0]
    if felt: cmd(0x22, struct.pack('<IB', k, len(felt)) + felt)
    return k
def itt(pc, j): n, c, m = JELEK[j]; m = bytes.fromhex(m); return pc == c and olvas(c, c + len(m) - 1) == m
try:
    for _ in range(100):
        try: s = socket.create_connection(('127.0.0.1', port), timeout=300); break
        except OSError: time.sleep(.1)
    s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1); log = open(out + '.idok', 'w')
    for j in list(range(10)) + [10, 1, 2]:
        be = pont(JELEK[j][1], JELEK[j][1])
        while not itt(fut(), j): pass
        cmd(0x13, struct.pack('<I', be)); print(j, JELEK[j][0], (os.path.getsize(out + '.wav') - 44) / 96000, file=log, flush=True)
    le(0)
finally: os.killpg(v.pid, signal.SIGKILL)
