#!/bin/sh
# gyors proba: rovid fust, meressel; hibanal megall
FUSTIDO=2 MERES=1 python3 tools/lemez.py 2>&1 | grep -v "^  "; [ -f build/V1.lz ] || exit 1
tools/nez.sh "$@" && python3 tools/teher.py
