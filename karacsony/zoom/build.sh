#!/bin/sh
# A zarokep: program + a rakozelites csomagolt kockai negy lemezfajlban (build/Z1..Z4.prg)
set -e
cd "$(dirname "$0")"; mkdir -p build
if [ ! -f build/kesz ] || [ zoom.py -nt build/kesz ]; then rm -f build/z[0-9]*; python3 zoom.py; touch build/kesz; fi
python3 tablak.py
sed -nE 's/^[[:space:]]*(sotetebb|fokozat|vegs|vegz|frame|irqjmp|l_lvl|l_tgt|l_per|l_cnt|j_tm|J_CAT|SCORE)[[:space:]]*= (\$[0-9a-f]*).*/\1 = \2/p' ../falu/build/labels.txt > build/falu.inc
sed -nE 's/^[[:space:]]*(hero|lfo)[[:space:]]*= (\$[0-9a-f]*).*/F_\1 = \2/p' ../falu/build/labels.txt >> build/falu.inc
python3 helyez.py
