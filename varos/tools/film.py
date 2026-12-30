#!/usr/bin/env python3
"""film.py program.prg|lemez.d64 kimenet kockak [cimke=ertek...] : minden kocka felvetele a $0810 elso eleresetol (VICE, PAL).
kimenet.raw: 384x272 szinindex/kocka; kimenet.csv: kockankent a figyelt memoria. CIM/JEL: mas kezdopont es az ott vart bajtok. KIHAGY=n: elobb n kocka eldobva (gyorsan), LEP=k: minden k-adik kocka."""
import socket, struct, subprocess, sys, os, signal, time
src, out, n = os.path.abspath(sys.argv[1]), sys.argv[2], int(sys.argv[3])
FIGY = [int(x, 16) for x in os.environ.get('FIGY', '0700,0004,0058,0005').split(',')]
BL = [int(x, 16) for x in os.environ['BLOKK'].split(',')] if 'BLOKK' in os.environ else None      # cim,hossz: kockankent a .blk-ba
CIM = int(os.environ.get('CIM', '0810'), 16); KIHAGY = int(os.environ.get('KIHAGY', 0)); LEP = int(os.environ.get('LEP', 1))
port = 7000 + os.getpid() % 900
v = subprocess.Popen(['xvfb-run', '-a', 'x64sc', '-default', '-pal', '-warp', '-sounddev', 'wav', '-soundarg', '/dev/null', '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}', '-autostartprgmode', '1'] + os.environ.get('VICE', '').split() + ['-autostart', src], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
signal.signal(signal.SIGTERM, lambda *a: sys.exit(1)); rid = 0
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
def olvas(a, z): return cmd(0x01, struct.pack('<BHHBH', 0, a, z, 0, 0))[2:]
import threading; threading.Timer(float(os.environ.get("HATAR", 60)), lambda: (os.killpg(v.pid, signal.SIGKILL), os._exit(3))).start()
try:
    for _ in range(100):
        try: s = socket.create_connection(('127.0.0.1', port), timeout=300); break
        except OSError: time.sleep(.1)
    s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
    JEL = bytes.fromhex(os.environ.get('JEL', ''))                          # a cimen vart bajtok: a demoban mas program is jarhat ott
    c0 = struct.unpack('<I', cmd(0x12, struct.pack('<HHBBBB', CIM, CIM, 1, 1, 4, 0))[:4])[0]; vissza()
    kor = int(os.environ.get('KOR', 1))                                     # hanyadik odaeres
    while True:
        if not JEL or olvas(CIM, CIM + len(JEL) - 1) == JEL: kor -= 1
        if not kor: break
        vissza()
    cmd(0x13, struct.pack('<I', c0))
    if 'UTES' in os.environ:                                              # gyors elorepites: csak utesenkent all meg
        import re; c0 = int(re.search(r'\tutes\s*= \$([0-9a-f]+)', open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../build/gy.lab')).read()).group(1), 16)
        u = struct.unpack('<I', cmd(0x12, struct.pack('<HHBBBB', c0, c0, 1, 1, 4, 0))[:4])[0]
        while True:
            vissza()
            if olvas(0x58, 0x58)[0] > int(os.environ['UTES']): break
        cmd(0x13, struct.pack('<I', u))
    def pont(line):
        b = cmd(0x12, struct.pack('<HHBBBB', 0, 0xffff, 1, 1, 4, 0)); k = struct.unpack('<I', b[:4])[0]
        c = b'RL == $%03x' % line; cmd(0x22, struct.pack('<IB', k, len(c)) + c); return k
    a, b = pont(311), pont(100); cmd(0x15, struct.pack('<IB', b, 0))
    f = open(out + '.raw', 'wb'); g = open(out + '.csv', 'w')
    bk = open(out + '.blk', 'wb')
    for i in range(KIHAGY + n):
        vissza()
        if BL: bk.write(olvas(BL[0], BL[0] + BL[1] - 1))
        g.write(','.join(str(olvas(x, x)[0]) for x in FIGY) + '\n')
        if i >= KIHAGY and (i - KIHAGY) % LEP == 0:
            d = cmd(0x84, b'\1\0'); fl, w, h, ox, oy, iw, ih, bpp, bl = struct.unpack('<IHHHHHHBI', d[:21]); d = d[4 + fl:]
            ox, oy = ox - 32, oy - 35; f.write(b''.join(d[(oy + y) * w + ox:(oy + y) * w + ox + 384] for y in range(272)))
        cmd(0x15, struct.pack('<IB', a, 0)); cmd(0x15, struct.pack('<IB', b, 1)); vissza()
        cmd(0x15, struct.pack('<IB', b, 0)); cmd(0x15, struct.pack('<IB', a, 1))
    f.close(); g.close(); bk.close(); os.killpg(v.pid, signal.SIGKILL); os._exit(0)
finally: os.killpg(v.pid, signal.SIGKILL)
