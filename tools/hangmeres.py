"""meres.py hang.wav hang.idok [ki.json]: a teljes hangsav merese reszenkent. LUFS (ITU-R BS.1770), hangerosseg-tartomany, csucs, savok, csendek, atmenetek."""
import sys, json, numpy as np, soundfile as sf, pyloudnorm as pl
from scipy.signal import welch, resample_poly
W,I=sys.argv[1:3]; a,sr=sf.read(W); a=a if a.ndim==1 else a.mean(1)
R=[(l.split()[1],float(l.split()[2])) for l in open(I)]; 
if R[-1][1]<len(a)/sr-1: R.append(('vege',len(a)/sr))
M=pl.Meter(sr); M4=pl.Meter(sr,block_size=.4)
def K(x):
    for f in M._filters.values(): x=f.apply_filter(x)
    return x
k=K(a); hop=sr//10
p=np.add.reduceat(k**2,np.arange(0,len(k)-hop,hop))/hop
def rov(n): return -.691+10*np.log10(np.convolve(p,np.ones(n)/n,'same')+1e-12)
m4,s3=rov(4),rov(30); ki=[]
print(f'{"resz":9}{"kezd":>7}{"hossz":>6} {"LUFS":>6} {"LRA":>5} {"max-mom":>7} {"PLR":>5}  savok % 30-120|-300|-1k|-2.5k|-6k|-16k  centroid  csend%')
for (n,t),(_,u) in zip(R,R[1:]):
    x=a[int(t*sr):int(u*sr)]; i,j=int(t*10),int(u*10)
    if len(x)<sr: continue
    L=M.integrated_loudness(x-x.mean()); s=s3[i:j]; s=s[s>L-20]; lra=np.percentile(s,95)-np.percentile(s,10) if len(s) else 0
    f,P=welch(x-x.mean(),sr,nperseg=8192); E=[P[(f>=lo)&(f<hi)].sum() for lo,hi in((30,120),(120,300),(300,1000),(1000,2500),(2500,6000),(6000,16000))]; E=100*np.array(E)/sum(E); q=(f>100)&(f<12000); c=(f[q]*P[q]).sum()/P[q].sum()
    pk=20*np.log10(abs(x-x.mean()).max()); cs=(m4[i:j]<-55).mean()*100
    print(f'{n:9}{t:7.1f}{u-t:6.1f} {L:6.1f} {lra:5.1f} {m4[i:j].max():7.1f} {pk-L:5.1f}  '+' '.join(f'{e:4.0f}' for e in E)+f'  {c:6.0f}  {cs:5.1f}'); ki.append(dict(resz=n,kezd=t,hossz=u-t,lufs=L,lra=lra,savok=list(E),centroid=c))
print('teljes LUFS',round(M.integrated_loudness(a[int(R[0][1]*sr):int(R[-1][1]*sr)]),1))
print('2 mp-es gorbe reszenkent (LUFS):')
for (n,t),(_,u) in zip(R,R[1:]): print(' ',n,' '.join(f'{10*np.log10(p[z:z+20].mean()+1e-12)-.691:.0f}' for z in range(int(t*10),max(int(t*10)+1,int(u*10)-10),20)))
if len(sys.argv)>3: json.dump(ki,open(sys.argv[3],'w'))
