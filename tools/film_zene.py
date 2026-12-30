#!/usr/bin/env python3
"""film_teljes.py lemez kimenet darab [kor] : a teljes lemez egy darabjanak minden kockaja (VICE, PAL), a darab belepesetol a kovetkezo belepesig + 100 kocka.
A darabok a JELEK tablaban. kimenet.raw: 384x272 szinindex/kocka; kimenet.veg: a kovetkezo belepes kockaszama (ehhez illeszkedik a kovetkezo darab eleje).
Igy a teljes demo tobb szalon, parhuzamosan vehete fel, es hezag nelkul osszefuzheto (video_teljes.py)."""
import socket, struct, subprocess, sys, os, signal, time, threading
JELEK = [('keret', 0xc400, '851f78a2ff9aa9'), ('hid', 0xa400, '4c10a4a50148'), ('falu', 0x810, 'a90085078505'), ('zoom', 0x8000, '4c44814c0680'), ('fa', 0x810, '78a2ff9ad8a97f'),
         ('gyertya', 0xa000, '4c00b078a900a2'), ('varos', 0x810, 'a2ff9a5820e43c'), ('rozsa', 0x810, 'a2ff9ae88e20d08e21'), ('hoember', 0x810, 'a2ff9aa27da9009502'), ('reklam', 0x810, 'a2ff9aa58048a900'), ('keret', 0xc400, '851f78a2ff9aa9')]
src, out, dk = os.path.abspath(sys.argv[1]), sys.argv[2], int(sys.argv[3]); KOR = int(sys.argv[4]) if len(sys.argv) > 4 else 1; KEP = not os.environ.get('CSAKIDO')
port = 7000 + os.getpid() % 900; rid = 0
v = subprocess.Popen(['xvfb-run', '-a', 'x64sc', '-default', '-pal', '-warp', '-sounddev', 'wav', '-soundarg', '/dev/null', '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}', '-autostart', src], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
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
        try: s = socket.create_connection(('127.0.0.1', port), timeout=1500); break
        except OSError: time.sleep(.1)
    s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1); be = pont(JELEK[dk][1], JELEK[dk][1]); kor = KOR
    while True:
        if itt(fut(), dk): kor -= 1
        if not kor: break
    cmd(0x13, struct.pack('<I', be)); ki = pont(JELEK[dk + 1][1], JELEK[dk + 1][1])
    a, b = pont(0, 0xffff, b'RL == $137'), pont(0, 0xffff, b'RL == $064'); be_ = lambda k, x: cmd(0x15, struct.pack('<IB', k, x)); be_(b, 0); veg = None
    def var(i):                                             # fut a kovetkezo sorallasig; kozben eszreveszi a kovetkezo belepest
        global veg
        while True:
            pc = fut()
            if veg is None and itt(pc, dk + 1): veg = i; cmd(0x13, struct.pack('<I', ki)); continue
            if veg is None and pc == JELEK[dk + 1][1]: continue
            return
    f = open(out + '.raw', 'wb'); i = 0; zl = open(out + '.zl', 'wb')
    while veg is None or i < veg + 100:
        var(i); d = cmd(0x84, b'\1\0'); fl, w, h, ox, oy, iw, ih, bpp, bl = struct.unpack('<IHHHHHHBI', d[:21]); d = d[4 + fl:]; ox, oy = ox - 32, oy - 35
        f.write(b''.join(d[(oy + y) * w + ox:(oy + y) * w + ox + 384] for y in range(272)))
        be_(a, 0); be_(b, 1); var(i); zl.write(olvas(0x57, 0x59) + olvas(0x0e, 0x11) + olvas(0x2a, 0x2a) + olvas(0x63, 0x63)); zl.flush(); be_(b, 0); be_(a, 1); i += 1
    f.close(); open(out + '.veg', 'w').write(str(veg)); print(JELEK[dk][0], i, 'veg', veg, flush=True); le(0)
finally: os.killpg(v.pid, signal.SIGKILL)
