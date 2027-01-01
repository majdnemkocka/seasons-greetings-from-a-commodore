#!/bin/sh
# Teljes forditas: kep, zene, tablazatok, program. Kell: python3 + Pillow + numpy, acme.
set -e
cd "$(dirname "$0")"; mkdir -p build
[ -n "$SKIP_ART" ] || python3 tools/draw.py art/lekapcsolt.png art/felkapcsolt.png build/art
python3 tools/sotet.py; python3 tools/convert.py; python3 tools/music.py; python3 tools/score.py; python3 tools/tables.py
[ "$NTSC" = 1 ] && SLIDE1=${SLIDE1:-42}
acme -f cbm -l build/labels.txt -DSLIDE1=${SLIDE1:-40} -DWAIT1=${WAIT1:-11} -DPAD1=${PAD1:-2} \
  -DSLIDE=${SLIDE:-40} -DWAIT0=${WAIT0:-11} -DPADLOOP=3 -DPADNOP=2 -DPADBIT=1 ${HIST:+-DHIST=$HIST} -o build/falu.prg src/main.asm
ls -l build/falu.prg
