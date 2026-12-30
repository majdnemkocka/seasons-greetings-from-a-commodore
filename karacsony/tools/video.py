#!/usr/bin/env python3
"""video.py felvetel hang.wav kimenet.mp4 falu_kocka [elso_kocka utolso_kocka]: kep es hang illesztese a falu zenejenek kezdetehez (a felvetel gyorsitva, a hang valos idoben keszul)."""
import numpy as np, sys, wave, subprocess
b, wav, out, s0 = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
m = np.memmap(b + '.raw', np.uint8, 'r').reshape(-1, 272, 384); FPS = 985248 / 19656
a, z = (int(sys.argv[5]), int(sys.argv[6])) if len(sys.argv) > 6 else (0, len(m))
P = np.array([int(c, 16) for c in '000000 ffffff 813338 75cec8 8e3c97 56ac4d 2e2c9b edf171 8e5029 553800 c46c71 4a4a4a 7b7b7b a9ff9f 706deb b2b2b2'.split()])
P = np.stack([P >> 16, P >> 8 & 255, P & 255], 1).astype(np.uint8)
w = wave.open(wav); r = w.getframerate(); x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float)
h = r // 50; e = np.sqrt((x[:len(x) // h * h].reshape(-1, h) ** 2).mean(1))
# a falu kezdete: a halk szakasz (szel vege) utani elso emelkedes a leghosszabb hangos resz elott
t = float(sys.argv[7]) if len(sys.argv) > 7 else None
off = (s0 - a) / FPS - t; print('eltolas', off)
ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '384x272', '-r', f'{985248}/{19656}', '-i', '-'] + (['-itsoffset', f'{off:.3f}', '-i', wav] if off >= 0 else ['-ss', f'{-off:.3f}', '-i', wav]) +
  ['-vf', 'scale=1152:816:flags=neighbor', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', '-pix_fmt', 'yuv420p', '-af', 'volume=6', '-c:a', 'aac', '-b:a', '160k', '-shortest', '-movflags', '+faststart', out], stdin=subprocess.PIPE)
for i in range(a, z): ff.stdin.write(P[m[i]].tobytes())
ff.stdin.close(); sys.exit(ff.wait())
