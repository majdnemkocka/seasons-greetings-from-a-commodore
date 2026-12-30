#!/usr/bin/env python3
"""hang_teljes.py be.wav ki.wav mappa eltolas0,...,eltolas9 : a valos ideju hang reszenkenti illesztese a film_teljes.py darabjaihoz.
eltolas_k: a k. darab 0. kockaja a wav-ban = (a darab ideje a videoban) + eltolas_k mp. A toltesek ideje futasonkent par tizeddel mas, ezert nem eleg egyetlen szam. A hatarokon 40 ms atusztatas."""
import wave, sys, numpy as np
w = wave.open(sys.argv[1]); R = w.getframerate(); a = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32); E = [float(x) for x in sys.argv[4].split(',')]; F = 985248 / 19656
v = [int(open(f'{sys.argv[3]}/{k}.veg').read()) for k in range(9)] + [int(open(f'{sys.argv[3]}/9.veg').read()) + 100]; t = np.concatenate([[0], np.cumsum(v)]) / F; o = np.zeros(int(t[-1] * R) + 1, np.float32); n = int(.04 * R)
for k in range(10):
    i0, i1 = int(t[k] * R), min(len(o), int(t[k + 1] * R) + n); j = i0 + round(E[k] * R); s = np.zeros(i1 - i0, np.float32); q = a[j:j + i1 - i0]; s[:len(q)] = q
    if k: s[:n] *= np.linspace(0, 1, n)
    if k < 9: s[-n:] *= np.linspace(1, 0, n)
    o[i0:i1] += s
x = wave.open(sys.argv[2], 'wb'); x.setparams((1, 2, R, 0, 'NONE', '')); x.writeframes(np.clip(o, -32768, 32767).astype(np.int16).tobytes()); print('mp', len(o) / R, 'csucs', int(abs(o).max()))
