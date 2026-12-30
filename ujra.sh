#!/bin/sh
# ujra.sh resz... : csak a megadott reszek ujraforditasa (karacsony fa gyertya varos rozsa hoember reklam), utana a lemez. A karacsony utan a reklam is kell (reteg.bin).
set -e
cd "$(dirname "$0")"; export BITFIRE=${BITFIRE:-$HOME/w/bitfire} KARACSONY=$PWD/karacsony GYERTYA=$PWD/gyertya KOV=1
python3 tools/felirat.py > ki/felirat.log
for r in "$@"; do ./$r/build.sh > ki/$r.log 2>&1 || { tail ki/$r.log; exit 1; }; done
CSAK_LEMEZ=1 ./build.sh
