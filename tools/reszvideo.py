#!/usr/bin/env python3
"""reszvideo.py mappa hang.wav hang.idok ki.mp4 4,5,7,9 : a film_teljes.py darabjaibol (mappa/<elotag><n>.raw, ELOTAG) a felsorolt reszek telefonra: 25 kep/mp (minden masodik kocka), 576x408.
A hang a hangido.py felvetele: minden reszt kulon illeszt a kezdeteihez, es a kep hosszara igazit (ezred resznyi nyujtas)."""
import numpy as np, sys, os, subprocess
from PIL import Image
d, wav, idok, out = sys.argv[1:5]; R = [int(x) for x in sys.argv[5].split(',')]; F = 985248 / 19656; EL = os.environ.get('ELOTAG', '')
P = np.array([int(c, 16) for c in '000000 ffffff 813338 75cec8 8e3c97 56ac4d 2e2c9b edf171 8e5029 553800 c46c71 4a4a4a 7b7b7b a9ff9f 706deb b2b2b2'.split()]); P = np.stack([P >> 16, P >> 8 & 255, P & 255], 1).astype(np.uint8)
T = [float(l.split()[2]) for l in open(idok)]; w = np.memmap(wav, np.int16, 'r', offset=44); S = 48000; z = {k: int(open(f'{d}/{EL}{k}.veg').read()) for k in R}; h = []
for k in R:
    a = w[int(T[k] * S):int(T[k + 1] * S)].astype(np.float32); m = int(round(z[k] / F * S)); h.append(np.interp(np.linspace(0, len(a) - 1, m), np.arange(len(a)), a)); print(k, 'hossz', round(z[k] / F, 2), 'hangban', round(len(a) / S, 2))
h = np.concatenate(h); h = h / 32768 * 3.4; h = np.where(abs(h) > .7, np.sign(h) * (.7 + .28 * np.tanh((abs(h) - .7) / .28)), h); (h * 32767).astype(np.int16).tofile(out + '.pcm')
ff = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '384x272', '-r', str(F / 2), '-i', '-', '-f', 's16le', '-ar', '48000', '-ac', '1', '-i', out + '.pcm', '-vf', 'scale=576:408:flags=bilinear',
  '-c:v', 'libx264', '-preset', 'medium', '-crf', os.environ.get('CRF', '29'), '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '112k', '-shortest', '-movflags', '+faststart', out], stdin=subprocess.PIPE)
t = 0
for k in R:
    m = np.memmap(f'{d}/{EL}{k}.raw', np.uint8, 'r').reshape(-1, 272, 384); print(k, 'kezdet', round(t / F, 1))
    for i in range(t % 2, z[k], 2): ff.stdin.write(P[m[i]].tobytes())
    t += z[k]
ff.stdin.close(); ff.wait(); os.remove(out + '.pcm')
