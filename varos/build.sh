#!/bin/sh
# A varosi jelenet forditasa. Kell: acme, python3 + numpy + Pillow, leforditott Bitfire (BITFIRE), leforditott karacsony-2 (KARACSONY) es gyertya (GYERTYA).
set -e
cd "$(dirname "$0")"; mkdir -p build
export BITFIRE=${BITFIRE:-$HOME/w/bitfire} KARACSONY=${KARACSONY:-$PWD/../karacsony} GYERTYA=${GYERTYA:-$PWD/../gyertya}
cp $KARACSONY/hid/build/lakoB.inc build/
python3 tools/veginc.py $GYERTYA; python3 tools/gen.py; python3 tools/zene.py; python3 tools/lemez.py
