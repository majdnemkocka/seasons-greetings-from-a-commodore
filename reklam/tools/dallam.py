"""dallam.py hang.wav : a felso szolam hangmagassagai a felvetelen a kottahoz merve; a kezdopontot maga keresi. Kiirja a film 0. kockajanak helyet is (video.py-hoz: ebbol a toltes alatti kockak levonandok)."""
import numpy as np, wave, sys; sys.path.insert(0, 'tools'); import zene
w = wave.open(sys.argv[1]); r = w.getframerate(); a = np.frombuffer(w.readframes(w.getnframes()), np.int16)[::w.getnchannels()].astype(float); F = 985248 / 19656
f = lambda k: 440 * 2 ** ((k - 57) / 12); H = []; p = 0
for q, k, l in zene.v1:
    if q in ('CSEMB', 'LEAD', 'SZUPER'): H.append((p, k, l, q))
    p += l
def mer(s0, H):
    jo, ro = 0, []
    for p, k, l, q in H:
        t = s0 + (p + 1) / F; m = int((l - 1) / F * r); x = a[int(t * r):int(t * r) + m]
        if len(x) < m: continue
        S = np.abs(np.fft.rfft(x * np.hanning(m), 1 << 16)); e = lambda h: S[int(f(h) * 65536 / r * .985):int(f(h) * 65536 / r * 1.015) + 2].max(); v = [e(k + 12 + d) + e(k + d) for d in (-2, -1, 0, 1, 2)]
        if np.argmax(v) == 2: jo += 1
        else: ro.append((p // 96, q, k, int(np.argmax(v)) - 2))
    return jo, ro
S = np.arange(0, 12, .04); j = [mer(s, H[::12])[0] for s in S]; b = S[int(np.median(np.where(np.array(j) == max(j))[0]))]; e, ro = mer(b, H); print('kezdet %.2f mp; dallamhang egyezik %d / %d' % (b, e, len(H)), ro[:12])
print('4 mp-enkenti hangero:', [int(np.sqrt((a[int((b + i) * r):int((b + i + 4) * r)] ** 2).mean())) for i in range(0, 64, 4)])
