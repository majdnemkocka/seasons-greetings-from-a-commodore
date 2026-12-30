#!/bin/sh
# nez.sh ki.png kockak kocka... : felvetel az onallo programrol a belepestol, es a meres. LEP=k: minden k-adik kocka
[ -s build/rozsaablak.prg ] || exit 1; o=$1; n=$2; shift 2; d=${F:-/tmp/f}
JEL=a2ff9ae8 HATAR=${HATAR:-100} FIGY=0710,0711,0010,0011,000f,0058,001f,0025 python3 tools/film.py build/rozsaablak.prg $d $n && python3 tools/lap.py $d $o "$@"
python3 - $d <<'P'
import numpy as np, sys
c = np.loadtxt(sys.argv[1] + '.csv', delimiter=',', dtype=int); t = c[:, 2] + 256 * c[:, 3]; print('kocka', len(c), 'ido', t[-1], 'kihagyott', c[:, 4].max(), 'utes', c[-1, 5], 'tabla', c[-1, 7]); m = c[:, 1]
k = np.argsort(-np.where((c[:, 5] > 2) & (c[:, 5] < 113), m, 0))[:12]; print('csucsok (utes, felsor):', sorted((int(c[i, 5]), int(m[i])) for i in k)); print('kihagyasok uteseben:', [int(c[i, 5]) for i in range(1, len(c)) if c[i, 4] != c[i - 1, 4]]); print('utesenkent:', [int(np.percentile(m[c[:, 5] == u], 90)) for u in range(4, 113, 4)] if c[-1, 5] > 112 else '')
m = m[(c[:, 5] > 2) & (c[:, 5] < 114)]
if len(m) and m.max(): print('munka felsor: median', np.median(m), '95%', np.percentile(m, 95), 'csucs', m.max())
P
