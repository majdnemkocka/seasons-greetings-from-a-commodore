#!/usr/bin/env python3
"""Minden kepkocka felvetele a VICE binaris monitoraval.  felvetel.py lemez|pillanatkep kimenet kockaszam [hang.wav]
kimenet.raw: 384x272 szinindex kockankent; kimenet.pal: 16x3 bajt.  Kockankent a 311. soron all meg egyszer."""
import socket, struct, subprocess, sys, os, signal, time
src, out, n = sys.argv[1], sys.argv[2], int(sys.argv[3]); wav = sys.argv[4] if len(sys.argv) > 4 else '/dev/null'
port = 7000 + os.getpid() % 900
v = subprocess.Popen(['xvfb-run', '-a', 'x64sc', '-default', '-pal', '-warp', '-sounddev', 'wav', '-soundarg', wav, '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}', '-VICIIextpal', '-VICIIpalette', 'colodore'] + (['-8', os.path.join(os.path.dirname(os.path.abspath(__file__)), '../build/karacsony.d64')] if src.endswith('.vsf') else ['-autostart', src]), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
signal.signal(signal.SIGTERM, lambda *a: sys.exit(1))
rid = 0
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
def vissza():
    cmd(0xaa)
    while msg()[0] != 0x62: pass
try:
    for _ in range(100):
        try: s = socket.create_connection(('127.0.0.1', port), timeout=8); break
        except OSError: time.sleep(.1)
    s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
    if src.endswith('.vsf'): cmd(0x42, bytes([len(src)]) + src.encode())
    def pont(line):
        b = cmd(0x12, struct.pack('<HHBBBB', 0, 0xffff, 1, 1, 4, 0)); k = struct.unpack('<I', b[:4])[0]
        c = b'RL == $%03x' % line; cmd(0x22, struct.pack('<IB', k, len(c)) + c); return k
    a, b = pont(311), pont(100); cmd(0x15, struct.pack('<IB', b, 0))
    p = cmd(0x91, b'\1'); q = p[2:]; open(out + '.pal', 'wb').write(b''.join(q[i * 4 + 1:i * 4 + 4] for i in range(16)))
    with open(out + '.raw', 'wb') as f:
        for i in range(n):
            vissza(); d = cmd(0x84, b'\1\0'); fl, w, h, ox, oy, iw, ih, bpp, bl = struct.unpack('<IHHHHHHBI', d[:21]); d = d[4 + fl:]
            if not i: print(w, h, ox, oy, iw, ih)
            ox, oy, iw, ih = ox - 32, oy - 35, 384, 272
            f.write(b''.join(d[(oy + y) * w + ox:(oy + y) * w + ox + iw] for y in range(ih)))
            cmd(0x15, struct.pack('<IB', a, 0)); cmd(0x15, struct.pack('<IB', b, 1)); vissza()
            cmd(0x15, struct.pack('<IB', b, 0)); cmd(0x15, struct.pack('<IB', a, 1))
finally: os.killpg(v.pid, signal.SIGKILL)
