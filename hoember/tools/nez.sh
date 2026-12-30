#!/bin/sh
# nez.sh ki.png kockak kocka... : felvetel az onallo programrol a belepestol, es a meres. LEP=k: minden k-adik kocka
[ -s build/hoember.prg ] || exit 1; o=$1; n=$2; shift 2; d=${F:-/tmp/f}
JEL=a2ff9aa2 HATAR=${HATAR:-100} FIGY=0710,0711,0010,0011,000f,0058,0025,0013 python3 tools/film.py build/hoember.prg $d $n && python3 tools/lap.py $d $o "$@"
python3 tools/meres.py $d
