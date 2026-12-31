"""lako_ntsc.py PRG LABELS: makes a copy of the resident part of Bitfire ready for NTSC.
The installer patches the four accesses to $dd00 on an NTSC machine (one cycle more each, because the CPU is 3.8 % faster
and the drive is not), but only in its own copy. The copies loaded later need the same. Does nothing without NTSC=1."""
import os, re, sys
if os.environ.get('NTSC', '0') != '0':
    p, l = sys.argv[1:]; d = bytearray(open(p, 'rb').read()); a0 = d[0] | d[1] << 8
    c = {m[1]: int(m[2], 16) - a0 + 2 for m in re.finditer(r'(bitfire_ntsc\w+)\s*=\s*\$([0-9a-f]+)', open(l).read())}
    for n, old, new in [('ntsc0', b'\x0d\x00\xdd', b'\x1d\xc9\xdc'), ('ntsc1', b'\x0d\x00\xdd', b'\x1d\xc1\xdc'),
                        ('ntsc2', b'\x2d\x00\xdd', b'\x3d\xc1\xdc'), ('ntsc3', b'\x6d\x00\xdd', b'\x7d\xc9\xdc'), ('ntsc3_op', b'\xa2\x6d', b'\xa2\x7d')]:
        i = c['bitfire_' + n]; assert d[i:i + len(old)] == old, n; d[i:i + len(new)] = new
    open(p, 'wb').write(d)
