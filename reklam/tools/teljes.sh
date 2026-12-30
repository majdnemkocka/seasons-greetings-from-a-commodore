#!/bin/sh
# teljes.sh karacsony-masolat fa gyertya varos rozsa hoember : a teljes demo lemeze a zaro reklammal (build/teljes.d64). A reklam vege maga inditja ujra a demot.
# A masolat zoom/zaro.asm-je modosul (fa/tools/csatol.py)! Elotte: fa: KOV=1 ./build.sh, a tobbi es itt: ./build.sh
set -e
cd "$(dirname "$0")/.."; T=$(realpath "$1"); A=$(realpath "$2")/build; G=$(realpath "$3")/build; V=$(realpath "$4")/build; R=$(realpath "$5")/build; H=$(realpath "$6")/build; export BITFIRE=${BITFIRE:-$HOME/w/bitfire}
grep -q 'karacsonyfa: F1' $T/zoom/zaro.asm || { python3 $A/../tools/csatol.py $T; $T/zoom/build.sh; }
f=$PWD/build; o=$f/${KI:-teljes.d64}; cd $T
tools/lemez.sh $o build/n1.lz build/n2.lz build/veg.prg build/e1.prg build/e2.prg build/lakoB.prg build/h.lz build/f3.lz $(ls zoom/build/Z?.prg) \
  $A/F1.lz $A/F1b.lz $A/F2.lz $A/F3.lz $A/F4.lz $A/F5.lz $A/F6.lz $A/F7.lz $G/GY.lz $V/V1.lz $V/V2.lz $R/R1.lz $R/R2.lz $H/H1.lz $H/H2.lz $f/R1.lz $f/R2.lz $f/R3.lz $f/R4.lz build/k1.lz build/k2.lz build/k4.lz build/k3.lz
c1541 -attach $o -list 2>/dev/null | tail -1
