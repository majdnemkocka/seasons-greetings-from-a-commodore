#!/usr/bin/env python3
"""video_teljes.py mappa hang.wav kezdet_mp ki.mp4 : a film_teljes.py tiz darabjabol (mappa/0..9) a teljes demo videoja, vegig 50 kep/mp, 2x-es meret.
A hang elobb menjen at a hang_teljes.py-on, akkor kezdet_mp = 0. A darabok hatara a .veg fajlokbol jon, igy a video ideje a gep valodi ideje, toltesekkel egyutt. A fejezethatarokat kiirja (mp)."""
import numpy as np, sys, subprocess
d, wav, t0, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]; F = 985248 / 19656
P = np.array([int(c, 16) for c in '000000 ffffff 813338 75cec8 8e3c97 56ac4d 2e2c9b edf171 8e5029 553800 c46c71 4a4a4a 7b7b7b a9ff9f 706deb b2b2b2'.split()]); P = np.stack([P >> 16, P >> 8 & 255, P & 255], 1).astype(np.uint8)
ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '384x272', '-r', '985248/19656', '-i', '-', '-ss', f'{t0:.3f}', '-i', wav, '-vf', 'scale=768:544:flags=neighbor',
  '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '16', '-pix_fmt', 'yuv420p', '-af', 'volume=3.2,apad', '-c:a', 'aac', '-b:a', '160k', '-shortest', '-movflags', '+faststart', out], stdin=subprocess.PIPE)
n = 0
for k in range(10):
    m = np.memmap(f'{d}/{k}.raw', np.uint8, 'r').reshape(-1, 272, 384); z = int(open(f'{d}/{k}.veg').read()) if k < 9 else len(m); print(k, 'kocka', n, 'mp', round(n / F, 2), flush=True)
    for i in range(z): ff.stdin.write(P[m[i]].tobytes())
    n += z
ff.stdin.close(); print('osszesen', n, round(n / F, 2)); sys.exit(ff.wait())
