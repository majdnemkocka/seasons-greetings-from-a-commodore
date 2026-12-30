#!/usr/bin/env python3
"""lap.py mappa kimenet.png [oszlop]: kontaktlap"""
from PIL import Image, ImageDraw
import glob, sys
f = sorted(glob.glob(sys.argv[1] + '/*.png')); n = int(sys.argv[3]) if len(sys.argv) > 3 else 6; w, h = 256, 181
o = Image.new('RGB', (w * n, h * ((len(f) + n - 1) // n)))
for i, p in enumerate(f):
    m = Image.open(p).convert('RGB').resize((w, h), Image.BOX); ImageDraw.Draw(m).text((2, 2), p.split('/')[-1][:7], fill=(255, 255, 0)); o.paste(m, (i % n * w, i // n * h))
o.save(sys.argv[2])
