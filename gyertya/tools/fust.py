import numpy as np, sys; sys.path.insert(0,'tools'); from ter import PAL; from PIL import Image
m=np.memmap('/tmp/f/v.raw',np.uint8,'r').reshape(-1,272,384); f=[PAL[m[int(i)]][34:238,150:260] for i in sys.argv[2:]]; Image.fromarray(np.hstack(f)).resize((220*len(f),408),0).save(sys.argv[1])
