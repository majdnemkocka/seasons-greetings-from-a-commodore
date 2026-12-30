"""dallam.py hang.wav : a dallam hangmagassagainak ellenorzese a felvetelen"""
import numpy as np, wave, sys, runpy
w = wave.open(sys.argv[1]); r = w.getframerate(); a = np.frombuffer(w.readframes(w.getnframes()), np.int16)[::w.getnchannels()].astype(float)
g = runpy.run_path('tools/zene.py'); F = 985248 / 19656; f = lambda k: 440 * 2 ** ((k - 57) / 12)
e = np.sqrt(np.convolve(a ** 2, np.ones(480) / 480, 'same')); s0 = 4 + np.argmax(e[4 * r:] > 60) / r; print('zene kezdete', round(s0, 3)); p = jo = n = 0; ro = []
for q, k, l in g['v1']:
    if q in ('FUVOLA', 'DUR') and l >= 16:
        t = s0 + (p + l * .3) / F; m = int(max(.25, l * .6 / F) * r); x = a[int(t * r):int(t * r) + m] * np.hanning(m); S = np.abs(np.fft.rfft(x, 1 << 17)); b = lambda h: S[int(f(h) * (1 << 17) / r * .985):int(f(h) * (1 << 17) / r * 1.015) + 1].max()
        v = [b(k + d) for d in (-2, -1, 0, 1, 2)]; n += 1; ok = np.argmax(v) == 2; jo += ok; ro += [] if ok else [(p // 32, k, int(np.argmax(v)) - 2)]
    p += l
print('dallamhang egyezik', jo, '/', n, ro)
