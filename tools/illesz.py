"""illesz.py: a kepvaltozas es a zene uteseinek viszonya. z_N.raw + z_N.zl (kockankent beatc, beat)"""
import numpy as np, sys
from multiprocessing import Pool
LUM=np.array([0,255,96,176,108,132,64,204,108,78,140,88,120,208,108,168],float)/255   # Colodore kozelito fenyesseg
NEV={2:'falu',4:'fa',6:'varos',7:'rozsa',8:'hoember',9:'reklam'}
def egy(a):
    p,pre=a; A=np.memmap(f'{pre}_{p}.raw',np.uint8,'r').reshape(-1,272,384); v=int(open(f'{pre}_{p}.veg').read()); Z=np.fromfile(f'{pre}_{p}.zl',np.uint8).reshape(-1,9); n=min(v,len(A),len(Z))
    L=LUM.astype(np.float32); prev=None; pp=None; d=np.zeros(n); m=np.zeros(n)
    for i in range(n):
        x=L[A[i][:,::2]&15]; m[i]=x.mean()
        if pp is not None: d[i]=min(abs(x-pp).mean(), abs(x-prev).mean())      # a kockankenti szinvaltogatast (2 kockas periodus) kiszuri
        pp=prev; prev=x
    bc,b=Z[:n,0].astype(int),Z[:n,1].astype(int)
    kez=[i for i in range(1,n) if b[i]==b[i-1]+1 and bc[i]>=bc[i-1]]           # utes kezdete
    N=int(np.median(np.diff(kez))); ki=[f'== {NEV[p]}: {len(kez)} utes, {N} kocka/utes, elso {kez[0]}, utolso {kez[-1]}']
    dd=d-np.array([np.median(d[max(0,i-N):i+N]) for i in range(n)])
    X=np.array([dd[k-4:k+N-4] for k in kez if k-4>=0 and k+N<=n]); f=X.mean(0); f0=np.sqrt((X.std(0)**2/len(X)))
    ki.append('  atlagos valtozas az uteshez kepest (kocka -4..): '+' '.join(f'{1e4*z:.0f}' for z in f)+f'   |hiba {1e4*f0.mean():.1f}')
    g=2*np.pi*np.arange(n)/N; w=np.clip(dd,0,None); sel=slice(kez[0],kez[-1]); ph=np.zeros(n)
    for k,q in zip(kez,kez[1:]): ph[k:q]=np.arange(q-k)/(q-k)
    ki.append(f'  utemkotottseg (0-1): {abs((w[sel]*np.exp(2j*np.pi*ph[sel])).sum())/w[sel].sum():.2f}')
    # a legnagyobb egyedi esemenyek es tavolsaguk a legkozelebbi fel utestol
    c=[i for i in range(3,n-3) if dd[i]==dd[max(0,i-6):i+7].max() and kez[0]<=i<=kez[-1]]; c=sorted(c,key=lambda i:-dd[i])[:24]; o=[]
    for i in sorted(c):
        k=max(q for q in kez if q<=i); o.append((b[k]-1,i-k,round(1e4*dd[i])))
    ki.append('  legnagyobb kepesemenyek (utes, +kocka, ero): '+' '.join(f'{x}+{y}({z})' for x,y,z in o)); np.save(f'{pre}_{p}_d.npy',np.stack([d,m])); return '\n'.join(ki)
if __name__=='__main__':
    with Pool(4) as q: print('\n'.join(q.map(egy,[(int(x),sys.argv[1]) for x in sys.argv[2:]])))
