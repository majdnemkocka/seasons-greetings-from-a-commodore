"""nagy.py film ki.png kocka : egy kocka 4x nagyitasban"""
import sys, numpy as np; from PIL import Image; sys.path.insert(0, 'tools'); from ter import PAL
m = np.memmap(sys.argv[1] + '.raw', np.uint8, 'r').reshape(-1, 272, 384); i = Image.fromarray(PAL[m[int(sys.argv[3])]][34:238, 30:354]); i.resize((1296, 816), 0).save(sys.argv[2])
