#!/bin/sh
# proba-lemez es futtatas: lemez.sh kimenet fajl...
o=$1; shift; a=""; for f in "$@"; do a="$a -b $f"; done
${BITFIRE:-$HOME/w/bitfire}/d64write/d64write -c $o -h "karacsony" -i 26 --side 1 --boot build/boot.prg $a >/dev/null
