#!/bin/sh
# A teljes demo forditasa: minden resz, a reszek onallo .prg-i es a lemez. Hasznalat: BITFIRE=/leforditott/bitfire ./build.sh
# Eredmeny: ki/karacsony-teljes.d64, ki/*.prg. Kapcsolo: CSAK_LEMEZ=1 csak a lemezt rakja ujra ossze a mar leforditott reszekbol.
set -e
cd "$(dirname "$0")"; D=$PWD
export BITFIRE=${BITFIRE:-$HOME/w/bitfire} KARACSONY=$D/karacsony GYERTYA=$D/gyertya
mkdir -p ki; LEMEZ=karacsony-teljes; [ "${NTSC:-0}" = 0 ] || LEMEZ=$LEMEZ-ntsc     # NTSC=1 ./build.sh: the disk for 60 Hz machines
export NTSC=${NTSC:-0}
if [ -z "$CSAK_LEMEZ" ]; then
  python3 tools/felirat.py > ki/felirat.log
  ./karacsony/build.sh > ki/karacsony.log 2>&1 || { tail ki/karacsony.log; exit 1; }
  p=""
  ( KOV=1 ./fa/build.sh > ki/fa.log 2>&1 ) & p="$p $!"
  ( ./gyertya/build.sh > ki/gyertya.log 2>&1 && ./varos/build.sh > ki/varos.log 2>&1 ) & p="$p $!"
  ( ./rozsa/build.sh > ki/rozsa.log 2>&1 && ./hoember/build.sh > ki/hoember.log 2>&1 ) & p="$p $!"
  ( ./reklam/build.sh > ki/reklam.log 2>&1 ) & p="$p $!"
  for i in $p; do wait $i || { echo "HIBA: lasd ki/*.log"; exit 1; }; done
fi
# --- a lemez; a fajlok sorrendje maga a forgatokonyv
cd karacsony; z=../
tools/lemez.sh $D/ki/$LEMEZ.d64 build/n1.lz build/n2.lz build/veg.prg build/e1.prg build/e2.prg build/lakoB.prg build/h.lz build/f3.lz zoom/build/Z?.prg \
  $z/fa/build/F1.lz $z/fa/build/F1b.lz $z/fa/build/F2.lz $z/fa/build/F3.lz $z/fa/build/F4.lz $z/fa/build/F5.lz $z/fa/build/F6.lz $z/fa/build/F7.lz \
  $z/gyertya/build/GY.lz $z/varos/build/V1.lz $z/varos/build/V2.lz $z/rozsa/build/R1.lz $z/rozsa/build/R2.lz $z/hoember/build/H1.lz $z/hoember/build/H2.lz \
  $z/reklam/build/R1.lz $z/reklam/build/R5.lz $z/reklam/build/R2.lz $z/reklam/build/R3.lz $z/reklam/build/R4.lz build/k1.lz build/k2.lz build/k4.lz build/k3.lz
cd $D
for r in fa/build/karacsonyfa gyertya/build/gyertya varos/build/varos rozsa/build/rozsaablak hoember/build/hoember reklam/build/reklam; do [ ! -f $r.prg ] || cp $r.prg ki/; done
sha1sum ki/$LEMEZ.d64; c1541 -attach ki/$LEMEZ.d64 -list 2>/dev/null | tail -1
