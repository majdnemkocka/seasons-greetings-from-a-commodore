import sys; sys.path.insert(0,'tools')
from rajz import *
from PIL import Image
PAL=np.array([int(c,16) for c in '000000 ffffff 813338 75cec8 8e3c97 56ac4d 2e2c9b edf171 8e5029 553800 c46c71 4a4a4a 7b7b7b a9ff9f 706deb b2b2b2'.split()]);PAL=np.stack([PAL>>16,PAL>>8&255,PAL&255],1).astype(np.uint8)
C={KEK:6,BIBOR:4,PIROS:2,ZOLD:5,ARANY:7,FEHER:1,TEST:10,KO:11,FAL:11,EGK:14}
print('tabla',len(T), {f:sum(t['fajta']==f for t in T) for f in set(t['fajta'] for t in T)})
c=np.array([C[t['szin']] if i else 0 for i,t in enumerate(T)])
Image.fromarray(PAL[c[P]].repeat(2,1)).resize((960,600),0).save('/tmp/e.png')
