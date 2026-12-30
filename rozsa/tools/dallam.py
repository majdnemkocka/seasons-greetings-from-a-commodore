"""dallam.py hang.wav : a dallam (1. szolam) hangmagassagainak ellenorzese a felvetelen, es a hangero menete"""
import numpy as np, wave, sys, os; sys.path.insert(0, 'tools'); import zene
w = wave.open(sys.argv[1]); r = w.getframerate(); a = np.frombuffer(w.readframes(w.getnframes()), np.int16)[::w.getnchannels()].astype(float)
F = 985248 / 19656; f = lambda k: 440 * 2 ** ((k - 57) / 12); s0 = float(sys.argv[2]); p = jo = n = 0; ro = []
for q, k, l in zene.v1:
    if q in ('ORGONA', 'SZUPER', 'HARANG') and l >= 11:
        t = s0 + (p + 2) / F; m = int((l - 3) / F * r); x = a[int(t * r):int(t * r) + m] * np.hanning(m); S = np.abs(np.fft.rfft(x, 1 << 17)); e = lambda h: S[int(f(h) * (1 << 17) / r * .985):int(f(h) * (1 << 17) / r * 1.015) + 1].max()
        v = [e(k + 12 + d) + e(k + d) for d in (-2, -1, 0, 1, 2)]; ok = np.argmax(v) == 2; n += 1; jo += ok; ro += [] if ok else [(p // 88, k, int(np.argmax(v)) - 2)]
    p += l
print('dallamhang egyezik', jo, '/', n, ro)
