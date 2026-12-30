#!/bin/sh
# Gyors ellenorzes parhuzamosan: terheles es hianyzo fenyek harom szakaszon (MERES=1 ./build.sh utan)
cd "$(dirname "$0")/.."; t=${T:-/tmp/fa-teszt}; mkdir -p $t
( BLOKK=0,600 UTES=36 python3 tools/film.py build/karacsonyfa.prg $t/e1 60; python3 tools/egok.py $t/e1 ) &
( BLOKK=0,600 UTES=63 python3 tools/film.py build/karacsonyfa.prg $t/e2 400; python3 tools/egok.py $t/e2; python3 tools/meres.py $t/e2.csv ) &
( BLOKK=0,600 UTES=95 python3 tools/film.py build/karacsonyfa.prg $t/e3 420; python3 tools/egok.py $t/e3; python3 tools/meres.py $t/e3.csv ) &
wait
