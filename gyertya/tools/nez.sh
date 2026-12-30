#!/bin/sh
# nez.sh ki.png utes kockak... : gyors felvetel egy utestol, kinagyitva
o=$1; u=$2; n=$3; shift 3; [ "$u" = 0 ] || export UTES=$u; CIM=b000 FIGY=0710,0711,0004,0058,0009,000c,000f,0016,0003 python3 tools/film.py build/gyertya.prg /tmp/f/n $n
python3 tools/lap.py /tmp/f/n $o "$@"
python3 - <<'P'
import numpy as np
c=np.loadtxt('/tmp/f/n.csv',delimiter=',',dtype=int); q=c[c[:,3]>0]; print('kihagyott',q[-1,2]-q[0,2],'munka felsor: median',np.median(q[:,1]),'95%',np.percentile(q[:,1],95),'csucs',q[:,1].max(),'(156 = teljes kocka)')
P
