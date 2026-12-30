#!/bin/sh
# ket.sh LEP kocka... : ket lap a teljes jelenetrol (/tmp/a1.png, /tmp/a2.png)
l=$1; shift; ATL=0 W=4 HATAR=80 LEP=$l tools/nez.sh /tmp/a.png ${N:-3000} "$@"
python3 -c "
from PIL import Image
i=Image.open('/tmp/a.png'); i.crop((0,0,1552,828)).save('/tmp/a1.png'); i.crop((0,828,1552,1656)).save('/tmp/a2.png')"
