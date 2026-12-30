#!/bin/sh
# ket.sh kockak... : a teljes jelenet felvetele ket parhuzamos felben (0-1500, 1490-3250), lap: /tmp/a.png, /tmp/b.png, terheles
A=${A:-110 122 126 300 440 700 1060 1200 1350}; B=${B:-20 200 400 560 700 900 1200 1400 1500}
(HATAR=90 F=/tmp/f1 ./nez.sh /tmp/a.png 1500 $A) & (KIHAGY=1490 HATAR=90 F=/tmp/f2 ./nez.sh /tmp/b.png ${N:-1760} $B) & wait
cat /tmp/f2.csv > /tmp/f.csv; python3 tools/meres.py /tmp/f
