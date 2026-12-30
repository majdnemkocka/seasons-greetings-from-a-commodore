#!/bin/sh
# Karacsonyfa jelenet forditasa. Kell: acme, python3 + numpy + Pillow, a karacsony-2 forrasa (KARACSONY) es a Bitfire (BITFIRE).
# Eredmeny: build/karacsonyfa.prg (onallo), build/F1..F4.lz (lemezfajlok a nagy demohoz), build/fa-proba.d64
set -e
cd "$(dirname "$0")"; mkdir -p build
export KARACSONY=${KARACSONY:-$PWD/../karacsony} BITFIRE=${BITFIRE:-$HOME/w/bitfire}
[ build/rajz.npz -nt tools/fa.py ] || python3 tools/fa.py
python3 tools/gen.py; python3 tools/zene.py
cp $KARACSONY/hid/build/lakoB.inc build/
python3 tools/lemez.py
