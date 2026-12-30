#!/bin/sh
# A hoember forditasa. Kell: acme, python3 + numpy + Pillow, leforditott Bitfire (BITFIRE), leforditott karacsony-2 (KARACSONY).
set -e
cd "$(dirname "$0")"; mkdir -p build
export BITFIRE=${BITFIRE:-$HOME/w/bitfire} KARACSONY=${KARACSONY:-$PWD/../karacsony}
cp $KARACSONY/hid/build/lakoB.inc build/
python3 tools/gen.py; python3 tools/kapcs.py; python3 tools/tanc.py; python3 tools/zene.py; python3 tools/lemez.py
