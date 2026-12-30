#!/bin/sh
# lnez.sh ki.png kockak kocka... : felvetel a teljes lemezrol, a reklam belepesetol. KOR=2: a masodik korben
o=$1; n=$2; shift 2; d=${F:-/tmp/l}
z() { grep -E "^\s$1\s" build/re.lab | sed 's/.*\$0*\([0-9a-f]*\).*/\1/'; }
JEL=a2ff9ae88e15d0a900a2be HATAR=${HATAR:-500} FIGY=$(z munka),$(z beat),$(z kih),$(z jel),$(z fz),$(z kesz),$(z bh),d011 python3 tools/film.py ${L:-build/teljes.d64} $d $n && python3 tools/lap.py $d $o "$@"
