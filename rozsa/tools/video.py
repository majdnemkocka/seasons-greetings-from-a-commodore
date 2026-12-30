#!/usr/bin/env python3
"""video.py film hang.wav hang_eltolas(mp) kimenet.mp4 : a film elso 2 kockaja nelkul, Colodore-szinekkel, hanggal. (hang_eltolas: a film 0. kockaja a wav-ban)"""
import numpy as np, sys, subprocess
b, wav, off, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]; F = 985248 / 19656; K = 2
m = np.memmap(b + '.raw', np.uint8, 'r').reshape(-1, 272, 384)
P = np.array([int(c, 16) for c in '000000 ffffff 813338 75cec8 8e3c97 56ac4d 2e2c9b edf171 8e5029 553800 c46c71 4a4a4a 7b7b7b a9ff9f 706deb b2b2b2'.split()])
P = np.stack([P >> 16, P >> 8 & 255, P & 255], 1).astype(np.uint8)
ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '384x272', '-r', '985248/19656', '-i', '-', '-ss', f'{off + K / F:.3f}', '-i', wav,
  '-vf', 'scale=1152:816:flags=neighbor', '-c:v', 'libx264', '-preset', 'ultrafast', '-crf', '10', '-pix_fmt', 'yuv420p', '-af', 'volume=3.2,apad', '-c:a', 'aac', '-b:a', '128k', '-shortest', out], stdin=subprocess.PIPE)
for i in range(K, len(m)): ff.stdin.write(P[m[i]].tobytes())
ff.stdin.close(); sys.exit(ff.wait())
