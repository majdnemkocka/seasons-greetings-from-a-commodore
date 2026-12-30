#!/bin/sh
# nez.sh ki.png kockak elso... : felvetel az atvetel utan, kinagyitva; a meres is (kocka, felsor)
o=$1; n=$2; shift 2; c=$(sed -n 's/^\s*be_fo\s*= \$\([0-9a-f]*\).*/\1/p' build/va.lab)
CIM=$c JEL=20 FIGY=0710,0711,000e,000f,0010,0011,000d,001d,002e,006b HATAR=${HATAR:-80} python3 tools/film.py build/varos.prg /tmp/f $n && python3 tools/lap.py /tmp/f $o "$@"
[ -s /tmp/f.csv ] && python3 - <<'P'
import numpy as np
c=np.loadtxt('/tmp/f.csv',delimiter=',',dtype=int); t=c[:,2]+256*c[:,3]; print('kocka',len(c),'ido',t[-1],'kihagyott',c[-1,6]); m=c[5:-1,1]
if m.max(): print('munka felsor: median',np.median(m),'95%',np.percentile(m,95),'csucs',m.max(),'ahol',t[5+np.argmax(m)])
P
