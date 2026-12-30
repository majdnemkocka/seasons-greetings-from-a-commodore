#!/bin/sh
# lemezproba.sh karacsony-masolat kimenet kockak : a teljes demo lemeze, felvetel a rakozelites vegetol
cd "$(dirname "$0")/.."; T=$1
cp ${KARACSONY:-$HOME/w/src/karacsony}/zoom/zaro.asm $T/zoom/; tools/teljes.sh $T | grep lemezf || exit 1
A=$(sed -n 's/.*csatl\s*= \$\([0-9a-f]*\).*/\1/p' $T/zoom/build/zaro.lab)
J=$(python3 -c "import sys;d=open('$T/zoom/build/zaro.prg','rb').read()[2:];i=0x$A-0x8000;print(d[i:i+12].hex())")
CIM=$A JEL=$J FIGY=${FIGY:-0700,0004,0058,0005,0076,00ad,0019} python3 tools/film.py build/teljes.d64 $2 $3
