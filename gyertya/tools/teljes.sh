#!/bin/sh
# teljes.sh karacsony-masolat fa-mappa : a teljes demo lemeze a gyertyaval es az ideiglenes ujrainditassal (build/teljes.d64).
# A masolat zoom/zaro.asm-je modosul (fa/tools/csatol.py)! Elotte: fa: KOV=1 ./build.sh, itt: ./build.sh
# SZEMET=1 (a build.sh-nak is!): toltesproba, a fust alatt meg ket nagy, alig tomoritheto fajl jon.
set -e
cd "$(dirname "$0")/.."; T=$(realpath "$1"); A=$(realpath "$2")/build; export BITFIRE=${BITFIRE:-$HOME/w/src/bitfire}
grep -q 'karacsonyfa: F1' $T/zoom/zaro.asm || { python3 $A/../tools/csatol.py $T; $T/zoom/build.sh; }
f=$PWD/build; X=
if [ -n "$SZEMET" ]; then python3 -c "import numpy as n; a = n.random.default_rng(1).integers(0, 256, (24, 1024), n.uint8); a[:, 768:] = a[:, :256]; a.tofile('build/szemet.bin')"
  (printf '\000\100'; cat build/szemet.bin) > build/szemet.prg; $BITFIRE/packer/dali/dali -o build/szemet.lz build/szemet.prg >/dev/null; X=$f/szemet.lz; fi
cp $T/build/reteg.bin build/; acme -f cbm ${SZEMET:+-DSZEMET=1} -o build/ujra.prg src/ujra.asm; $BITFIRE/packer/dali/dali -o build/ujra.lz build/ujra.prg >/dev/null
cd $T
tools/lemez.sh $f/teljes.d64 build/n1.lz build/n2.lz build/veg.prg build/e1.prg build/e2.prg build/lakoB.prg build/h.lz build/f3.lz $(ls zoom/build/Z?.prg) \
  $A/F1.lz $A/F1b.lz $A/F2.lz $A/F3.lz $A/F4.lz $A/F5.lz $A/F6.lz $A/F7.lz $f/GY.lz $X $f/ujra.lz build/k1.lz build/k2.lz build/k4.lz build/k3.lz
c1541 -attach $f/teljes.d64 -list 2>/dev/null | tail -1
