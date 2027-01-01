#!/bin/sh
# A betolto masodik peldanya ($3c00), a harom program, es a lemez.
set -e
cd "$(dirname "$0")"
B=${BITFIRE:-$HOME/w/bitfire}; DALI=$B/packer/dali/dali; b=$PWD/build
( cd $B/loader; acme -I .. -f cbm -l $b/lakoB.lab -DCONFIG_LOADED=1 -DCONFIG_RESIDENT_ADDR=0x3c00 -DCONFIG_ZP_ADDR=0xc0 -DCONFIG_LAX_ADDR=0 \
  -DCONFIG_INSTALLER_ADDR=0x1000 -DCONFIG_LOADER_ONLY=0 -DCONFIG_NEXT_DOUBLE=0 -DCONFIG_MOTOR_ALWAYS_ON=0 -DCONFIG_CRT=0 -DCONFIG_DEBUG=0 \
  -DCONFIG_DEPACK_ONLY=0 -DCONFIG_GAPS=0 -o $b/lakoB.prg resident.asm )
python3 tools/lako_ntsc.py build/lakoB.prg build/lakoB.lab
mkdir -p hid/build
sed -nE 's/^[[:space:]]*(link_load_next_comp|link_decomp|link_load_next_raw|lz_src)[[:space:]]*= (\$[0-9a-f]*).*/\1 = \2/p' build/lakoB.lab > hid/build/lakoB.inc
[ -n "$SKIP_NYITO" ] || ./nyito/build.sh
if [ -d falu/build/art ]; then SKIP_ART=1 ./falu/build.sh; else ./falu/build.sh; fi
./zoom/build.sh
$DALI --relocate-packed 0xe000 --from 0x4000 --to 0x6000 -o build/e1.prg falu/build/falu.prg
$DALI --relocate-packed $((0xe000 + $(wc -c < build/e1.prg) - 2)) --from 0x8000 -o build/e2.prg falu/build/falu.prg
./hid/build.sh
# --- csomagolas es lemez; a fajlok sorrendje maga a forgatokonyv
cd build
$DALI --from 0x0801 --to 0xbfd4 -o n1.lz ../nyito/build/nyito.prg
$DALI --from 0xc800 --to 0xd000 -o n2.lz ../nyito/build/nyito.prg
$DALI -o h.lz ../hid/build/hid.prg
$DALI --from 0x0801 --to 0x3c00 -o f3.lz ../falu/build/falu.prg
$DALI --from 0xc400 --to 0xc800 -o k1.lz keret.prg
( printf '\100\377'; tail -c +1027 keret.prg | head -c 186 ) > keret3.prg; $DALI -o k4.lz keret3.prg
( printf '\340\005'; tail -c +1213 keret.prg | head -c 544 ) > keret2.prg
$DALI -o k2.lz keret2.prg
( printf '\000\002'; cat $B/loader/resident ) > lakoA.prg; python3 ../tools/lako_ntsc.py lakoA.prg lakoA.inc; $DALI -o k3.lz lakoA.prg
( printf '\000\220'; cat ../nyito/build/veg.bin ) > veg.prg
cd ..
tools/lemez.sh build/karacsony.d64 build/n1.lz build/n2.lz build/veg.prg build/e1.prg build/e2.prg build/lakoB.prg build/h.lz build/f3.lz $(ls zoom/build/Z?.prg) build/k1.lz build/k2.lz build/k4.lz build/k3.lz
ls -l build/*.lz build/karacsony.d64
