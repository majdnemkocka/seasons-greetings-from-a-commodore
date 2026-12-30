#!/bin/sh
# veg_teszt.sh kockak : a fustos zaras felvetele es villanaskeresese
CIM=b000 UTES=81 FIGY=0080,0082,0097,0098,0086,0087 timeout 60 python3 tools/film.py build/gyertya.prg /tmp/f/v ${1:-500}; python3 tools/fekete.py /tmp/f/v
