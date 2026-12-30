"""atmvideo.py mappa hang.wav hang.idok ki.mp4 : az atmenetek egymas utan, felirattal, hanggal. A 10. darab a masodik kor eleje."""
import sys,subprocess,wave,numpy as np
from PIL import Image,ImageDraw,ImageFont
d,wav,idok,out=sys.argv[1:5]; FPS=985248/19656
P=np.array([int(c,16) for c in '000000 ffffff 813338 75cec8 8e3c97 56ac4d 2e2c9b edf171 8e5029 553800 c46c71 4a4a4a 7b7b7b a9ff9f 706deb b2b2b2'.split()]);P=np.stack([P>>16,P>>8&255,P&255],1).astype(np.uint8)
M=[np.memmap(f'{d}/{k}.raw',np.uint8,'r').reshape(-1,272,384) for k in range(11)]; V=[int(open(f'{d}/{k}.veg').read()) for k in range(11)]
T={int(l.split()[0])if i<11 else 10+i:float(l.split()[2]) for i,l in enumerate(open(idok))}
w=wave.open(wav); a=np.frombuffer(open(wav,'rb').read()[44:],np.int16).astype(np.float32); R=48000
SZ=[('Töltőkép: érkezik a hó',[(0,0,300)]),('Töltőkép → embléma',[(0,620,1330)]),('Behavazott logó → falu',[(1,-300,None),(2,0,170)]),('Falu → ablak → szoba',[(3,60,None),(4,0,120)]),
('Karácsonyfa → gyertya',[(4,-200,None),(5,0,290)]),('Gyertya → város',[(5,-150,None),(6,0,250)]),('Város → rózsaablak',[(6,-330,None),(7,0,330)]),
('Rózsaablak → hóember',[(7,-300,None),(8,0,330)]),('Hóember → reklám',[(8,-280,None),(9,0,350)]),('Reklám vége → elölről',[(9,-250,None),(10,0,330)])]
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',17)
ff=len(sys.argv)<6
H=[];n=0
def hang(k,f0,nk):
    s=int((T[k]+f0/FPS+KES)*R); q=np.zeros(int(round(nk/FPS*R)),np.float32); x=a[s:s+len(q)]; q[:len(x)]=x; return q
KES=0.0
for i,(nev,L) in enumerate(SZ):
    Q=[]; H1=[]
    for k,x,y in L:
        x=V[k]+x if x<0 else x; y=V[k] if y is None else y; Q+=[(k,f) for f in range(x,y)]; H1.append(hang(k,x,y-x))
    h=np.concatenate(H1); r=int(.12*R); h[:r]*=np.linspace(0,1,r); h[-r:]*=np.linspace(1,0,r); e=len(Q)//2*2; h=h[:int(e/FPS*R)]; H.append(h); print(i+1,nev,round(n/FPS,1),flush=True); n+=e
    if not ff: continue
    SZ[i]=(nev,Q[:e])
s=np.concatenate(H).clip(-32768,32767).astype(np.int16); x=wave.open('/tmp/atm.wav','wb'); x.setparams((1,2,R,0,'NONE','')); x.writeframes(s.tobytes())
if ff:
  ff=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','576x440','-r','25.0624','-i','-','-i','/tmp/atm.wav','-c:v','libx264','-preset','medium','-crf','27','-pix_fmt','yuv420p','-af','volume=3','-c:a','aac','-b:a','72k','-shortest','-movflags','+faststart',out],stdin=subprocess.PIPE)
  for i,(nev,Q) in enumerate(SZ):
    c=Image.new('RGB',(576,32),(24,24,34)); ImageDraw.Draw(c).text((10,5),f'{i+1}/{len(SZ)}  {nev}',font=F,fill=(240,240,240)); c=np.asarray(c)
    for j in range(0,len(Q),2):
        p=[P[M[k][f]].astype(np.uint16) for k,f in Q[j:j+2]]; b=((p[0]+p[1])//2).astype(np.uint8)
        ff.stdin.write(np.concatenate([c,np.asarray(Image.fromarray(b).resize((576,408),Image.BILINEAR))]).tobytes())
  ff.stdin.close(); print(ff.wait())
