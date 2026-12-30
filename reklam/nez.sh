#!/bin/sh
# nez.sh ki.png kockak kocka... : felvetel az onallo programrol a belepestol
[ -s build/reklam.prg ] || exit 1; o=$1; n=$2; shift 2; d=${F:-/tmp/f}
z() { grep -E "^\s$1\s" build/re.lab | sed 's/.*\$0*\([0-9a-f]*\).*/\1/'; }
JEL=${JEL:-a2ff9ae8} HATAR=${HATAR:-55} FIGY=$(z munka),$(z beat),$(z kih),$(z jel),$(z fz),$(z kesz),$(z bh) python3 tools/film.py build/reklam.prg $d $n && python3 tools/lap.py $d $o "$@"
