#!/bin/sh
# teljes.sh karacsony-masolat : a teljes demo lemeze a karacsonyfaval es az ideiglenes kovetkezo resszel (build/teljes.d64). Az eredeti mappat ne add meg, a zaro.asm modosul!
# A masolatban elotte a ./build.sh-nak mar le kellett futnia. A vegen all: build/teljes.d64
set -e
cd "$(dirname "$0")/.."; T=$(realpath "$1"); export BITFIRE=${BITFIRE:-$HOME/w/bitfire}
python3 tools/csatol.py $T; $T/zoom/build.sh
KOV=1 ./build.sh
cp $T/build/reteg.bin build/; acme -f cbm $UJRA -o build/ujra.prg src/ujra.asm; $BITFIRE/packer/dali/dali -o build/ujra.lz build/ujra.prg
f=$PWD/build; cd $T
tools/lemez.sh $f/teljes.d64 build/n1.lz build/n2.lz build/veg.prg build/e1.prg build/e2.prg build/lakoB.prg build/h.lz build/f3.lz $(ls zoom/build/Z?.prg) \
  $f/F1.lz $f/F1b.lz $f/F2.lz $f/F3.lz $f/F4.lz $f/F5.lz $f/F6.lz $f/F7.lz $f/ujra.lz build/k1.lz build/k2.lz build/k4.lz build/k3.lz
c1541 -attach $f/teljes.d64 -list 2>/dev/null | tail -3
