#!/bin/sh
# Teljes forditas. Kell: acme, python3 + numpy + Pillow, valamint a Bitfire dali es d64write eszkoze (BITFIRE valtozo).
set -e
cd "$(dirname "$0")"; mkdir -p build
echo "NTSC = ${NTSC:-0}                ; 0: PAL (312 lines of 63 cycles, 50 Hz), 1: NTSC (263 x 65, 60 Hz); written by build.sh" > build/gep.asm
B=${BITFIRE:-$HOME/w/bitfire}; DALI=$B/packer/dali/dali; D64=$B/d64write/d64write
python3 keret/dune.py; python3 keret/reteg.py; cp $B/loader/installer build/installer; cp $B/loader/loader_acme.inc build/lakoA.inc
acme -f cbm -l build/keret.lab -o build/keret.prg keret/keret.asm
sed -nE 's/^[[:space:]]*(torol|cimez2)[[:space:]]*= (\$[0-9a-f]*).*/\1 = \2/p' build/keret.lab > build/keret.inc
acme -f cbm -o build/boot0.prg boot/boot.asm
$DALI --sfx 0x0810 -o build/boot.prg build/boot0.prg >/dev/null
[ -n "$CSAK_KERET" ] || ./build2.sh
