#!/bin/sh
# A zaro reklam forditasa. Kell: acme, python3 + numpy + Pillow, a VICE karakter-ROM-ja, leforditott Bitfire (BITFIRE), leforditott karacsony-2 (KARACSONY).
set -e
cd "$(dirname "$0")"; mkdir -p build
export BITFIRE=${BITFIRE:-$HOME/w/bitfire} KARACSONY=${KARACSONY:-$PWD/../karacsony}
cp $KARACSONY/hid/build/lakoB.inc $KARACSONY/build/reteg.bin build/
[ -n "$GYORS" ] || { python3 tools/rajz.py; python3 tools/fa3d.py; python3 tools/spritok.py; }
python3 tools/tablak.py; python3 tools/cpm.py; python3 tools/gorg.py; python3 tools/zene.py; python3 tools/lemez.py
