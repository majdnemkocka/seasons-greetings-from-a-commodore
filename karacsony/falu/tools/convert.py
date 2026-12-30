#!/usr/bin/env python3
"""A megrajzolt kepbol (build/art/allapot.npz) a program adatai: bitmap, szinterkepek,
feny-atmenetek, ablak- es fustanimaciok, hoesesi tetovonal."""
import math
import numpy as np
P=np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)],float)
INK=dict(K=(0,0),W=(1,1),R=(2,2),Y=(7,7),OR=(8,8),BR=(9,9),PK=(10,10),DG=(11,11),G=(12,12),LG=(15,15),RB=(2,9),RO=(2,8),RG=(2,11),BG=(9,11),BL=(12,14),GN=(5,12),PG=(10,12),LB=(14,14),GR=(5,5))
N=list(INK);V=list(INK.values());ID={k:i for i,k in enumerate(N)}
z=np.load('build/art/allapot.npz');bits,A,L=z['bits'],z['A'],z['L']
w=lambda n,b:open('build/'+n,'wb').write(bytes(b))
bm=bytearray(8192)
for cy in range(25):
    for cx in range(40):bm[(cy*40+cx)*8:(cy*40+cx)*8+8]=np.packbits(bits[cy*8:cy*8+8,cx*8:cx*8+8].astype(np.uint8)).tobytes()
w('bitmap.bin',bm)
def scr(T,ph):
    o=bytearray(1024)
    # a ket bank szinterkepe indulaskor azonos; csak mozgo fenynel, az uvegen ter el
    for i,(a,b) in enumerate(T.reshape(-1,2)):q=ph^(i//40+i%40&1);o[i]=V[b][q]<<4|V[a][q]
    return o
# a kemenyek folotti egcellak fustszinei: folfele halvanyul
SMK=[(1,14),(0,27),(0,35)]                      # a 2x3 cellas fust bal felso cellaja: teglahaz, favazas haz, kohaz (a negyedik, bal szelso sprite)
for r0,c0 in SMK:
    for T in(A,L):
        for q in(0,1):assert not bits[r0*8:r0*8+16,c0*8:c0*8+16].any();T[r0,c0+q]=(ID['K'],ID['DG']);T[r0+1,c0+q]=(ID['K'],ID['G'])
# ------------------------------------------------------------- fenyforrasok
WIN=[(16,48,24,64),(8,72,24,88),(8,112,24,136),(56,72,72,88),(80,72,96,88),(144,64,160,80),(128,88,144,104),(160,88,176,104),(152,120,176,144),
     (208,80,224,104),(216,120,240,144),(240,72,248,88),(280,56,288,72),(264,80,272,104),(280,80,288,104),(296,80,304,104),(288,120,304,144)]
LAMP=[(52,92),(108,100),(316,100)];NW=len(WIN);STEPS=12;DMAX=8
# az ablakok es lampak korul a fal is felmelegszik: ujabb valtozo cellak
# az utca ejszakai sotetje: a ho egy arnyalattal sotetebb, igy a fenyfoltok kiemelkednek
NIGHT=dict(W='LG',LG='G',G='DG');A0=A.copy()
for cy in range(13,25):
    for cx in range(40):
        ks={N[q] for q in A[cy,cx]}
        if ks<={'W','LG','G','DG','LB'} and (cy>=19 or 5<=cx<=14) and ks!={'DG'} and ks!={'DG','G'}:
            same=(A[cy,cx]==L[cy,cx]).all();n_=[ID[NIGHT.get(N[q],N[q])] for q in A[cy,cx]]
            A[cy,cx]=n_
            # megvilagitva is a sotetebb ho marad a sarga pottyok kozott, kulonben kockas a folt szele
            L[cy,cx]=n_ if same else [ID[NIGHT.get(N[q],N[q])] for q in L[cy,cx]]
            if cy<17 and 5<=cx<=15 and min(math.hypot(cx*8+4-a,cy*8+4-b) for a,b in LAMP[:2])<62 and same:
                A[cy,cx]=L[cy,cx]=A0[cy,cx]                 # a kapu alatti ut allando fenyu: a lampaval egyutt lobogva villodzna
WARM=dict(R='OR',BR='OR');WARMT=dict(R='OR',BR='R');glow=set()     # WARMT: a teglahaz
inwin=lambda x,y:any(a<=x<c and b<=y<d for a,b,c,d in WIN)
for cy in range(8,19):
    for cx in range(40):
        x,y=cx*8+4,cy*8+4
        if (A[cy,cx]!=L[cy,cx]).any() or inwin(x,y):continue
        ring=any((a-8<=x<c+8 and b<=y<d) or (a<=x<c and b-8<=y<d+8) for a,b,c,d in WIN);far=min(math.hypot(x-a,y-b) for a,b in LAMP)<30
        if not(ring or far):continue
        a,b=[ID[(WARMT if 120<=x<184 else WARM).get(N[q],N[q])] for q in A[cy,cx]]
        ks={N[q] for q in A[cy,cx]}
        if ks=={'BR','OR'}:continue
        if ks=={'DG','G'}:continue
        if a!=b and (a,b)!=tuple(A[cy,cx]):L[cy,cx]=(a,b);glow.add((cy,cx))
r=np.random.default_rng(4);cells=[]
for cy,cx in np.argwhere((A!=L).any(-1)):
    x,y=cx*8+4,cy*8+4;g=None
    for i,(a,b,c,d) in enumerate(WIN):
        if a<=x<c and b<=y<d:g=i;dl=int(max(abs(x-(a+c)/2)/8,abs(y-(b+d)/2)/8)*2)      # kozeprol kifele, szimmetrikusan: egy ablak ne legyen foltos
    if g is None and y>=152:
        cand=[(abs(x-16),2),(abs(x-164),8),(abs(x-228),10),(abs(x-296),16),(abs(x-116),NW+1),(abs(x-320),NW+2)];g=min(cand)[1];dl=0
    if g is None:
        d=[math.hypot(x-a,y-b) for a,b in LAMP];k=int(np.argmin(d));dw=[max(a-x,x-c,b-y,y-d_,0) for a,b,c,d_ in WIN];j=int(np.argmin(dw))
        if (cy,cx) in glow and dw[j]<=8 and d[k]>24:g=j;dl=5
        else:g=NW+k;dl=6 if d[k]<5 else min(6,3+int(d[k]/7+r.integers(0,2)))
    cells.append((g,int(cy)*40+int(cx),tuple(A[cy,cx]),tuple(L[cy,cx]),min(dl,DMAX)))
# hofoltok: a kesleltetes a folt kozepetol mert tavolsag, igy egyben nonek es fogynak; 5-os alapfenynel mar egy cella sem eg
for g in {c[0] for c in cells}:
    f=[(i,c[1]%40,c[1]//40) for i,c in enumerate(cells) if c[0]==g and c[1]//40>=19]
    if not f:continue
    mx=np.mean([q[1] for q in f]);my=np.mean([q[2] for q in f]);sx=max(1,max(abs(q[1]-mx) for q in f));sy=max(1,max(abs(q[2]-my) for q in f))
    e=[math.hypot((q[1]-mx)/sx,(q[2]-my)/sy) for q in f];top=max(e)
    for (i,_,_),v in zip(f,e):c=cells[i];cells[i]=c[:4]+((6 if g>=NW else 3 if g==10 else 3+round(4*v/top) if top else 3),)
cells.sort(key=lambda c:(c[0],c[4]));print('cella',len(cells));assert len(cells)<256
# Izzasbol sargaba 12 lepesben. Az uvegen a paros lepesek ket szomszedos szin kockankenti valtasai (a ket bank kulonbozik,
# a szomszed cella ellentetes fazisban), de csak amig a feny mozog: allo fenynel a NYUG tabla a legkozelebbi allando szinre lep.
# A fal es a ho sosem valtakozik, ott csak allando kozbenso szin van.
GL=[(11,11),(11,11),(11,2),(2,2),(2,8),(8,8),(8,10),(10,10),(10,15),(10,7),(15,7),(7,7)]
NYUG=[0,1,3,3,3,5,5,7,7,11,11,11]
assert all(GL[k][0]==GL[k][1] for k in NYUG)
KOZTES={('BR','OR'):2,('G','Y'):15}
def ramp(a,b):
    if N[a]=='DG' and N[b]=='Y':return GL
    k=KOZTES.get((N[a],N[b]));va,vb=V[a][0],V[b][0]
    return [(v,v) for v in ([va]*5+[vb]*7 if k is None else [va]*4+[k]*4+[vb]*4)]
par=lambda c:c[1]//40+c[1]%40&1
cls=sorted({(c[2],c[3],par(c)) for c in cells});assert len(cls)<=21,len(cls)
ra=[];rb=[]
for (a0,a1),(l0,l1),q in cls:
    lo,hi=ramp(a0,l0),ramp(a1,l1);ra+=[h[q]<<4|l[q] for h,l in zip(hi,lo)];rb+=[h[1-q]<<4|l[1-q] for h,l in zip(hi,lo)]
first=[sum(c[0]<g for c in cells) for g in range(NW+4)]
def asm(n,d):return n+':\n'+''.join('    !byte '+','.join(str(int(v)&255) for v in d[i:i+24])+'\n' for i in range(0,len(d),24))
o=f'NLIGHT = {NW+3}\nLMAX = {STEPS-1+DMAX}\nSTEPS = {STEPS}\n'
o+=asm('l_first',first)+''.join(asm(k,[v]*(NW+3)) for k,v in (('l_t',0),('l_tgt',0),('l_lvl',0),('l_per',1),('l_cnt',1),('l_dirty',0)))+asm('c_st',[0]*len(cells))
k_=[cls.index((c[2],c[3],par(c))) for c in cells]
o+=asm('c_lo',[c[1]&255 for c in cells])+asm('c_hi',[c[1]>>8 for c in cells])+asm('c_dly',[c[4] for c in cells])+asm('c_ofs',[k*STEPS for k in k_])
o+=asm('ramp_a',ra)+asm('ramp_b',rb)+asm('nyug',NYUG)
img=P[np.array(V)[np.where(bits,np.repeat(np.repeat(A[...,1],8,0),8,1),np.repeat(np.repeat(A[...,0],8,0),8,1))][...,0]]
assert all(V[k][0]==V[k][1] for k in set(A.flat)|set(L.flat));w('maps.bin',scr(A,0)+scr(A,1));lum=img.sum(2);sky=[int(np.argmax(np.append(lum[:,min(319,x*2)]>30,True))) for x in range(160)]
o+=asm('skyline',[35+min(v,140) for v in sky]);open('build/art_tables.asm','w').write(o)
# ---------------------------------------- arnyek a foldszinti ablakban: 24x24 pont, 36 helyzet
fr=bytearray();base=bits[120:144,152:176].astype(bool);yy,xx=np.mgrid[0:24,0:24]
for f in range(36):
    cx=f-6;bob=int(round(abs(math.sin(f*math.pi/6))));y=yy+bob
    s=((xx-cx)**2+((y-9)*.9)**2<=8.5)|((abs(xx-cx)<=1)&(y>=11)&(y<14))|((abs(xx-cx)<=np.clip(1+(y-13),0,4))&(y>=13))|((xx-cx==3)&(y==9))|((abs(xx-cx+3)<=1)&(abs(y-8)<=1))
    if f in(0,35):s=np.zeros_like(s)
    m=base&~s
    for c in range(3):
        for k in range(3):fr+=np.packbits(m[c*8:c*8+8,k*8:k*8+8].astype(np.uint8)).tobytes()
w('shadow.bin',fr)
# ------------------------------ kis animaciok: 2 cella szeles kockak, mutatos sorrenddel
data=bytearray();jobs=[]
def pack(m):return b''.join(np.packbits(m[y:y+8,x:x+8].astype(np.uint8)).tobytes() for y in range(0,m.shape[0],8) for x in(0,8))
def job(x,y,h,frames,seq,per):                  # seq: (kocka, hany lepesig)
    base=len(data)
    for m in frames:data.extend(pack(m))
    jobs.append((y//8*320+x,h//8,[base+f*h*2 for f,n in seq for _ in range(n)],per))
def win(x,y,h):return bits[y:y+h,x:x+16].astype(bool)
def disc(cx,cy,r,h):
    Y,X=np.mgrid[0:h,0:16];return (X-cx)**2+(Y-cy)**2<=r*r
def poly(p,h):
    from PIL import Image,ImageDraw
    i=Image.new('1',(16,h));ImageDraw.Draw(i).polygon([tuple(q) for q in p],fill=1);return np.array(i)
def line(p,h,wd=1):
    from PIL import Image,ImageDraw
    i=Image.new('1',(16,h));ImageDraw.Draw(i).line([tuple(q) for q in p],fill=1,width=wd);return np.array(i)
# fust: puha gomolyok szallnak, 16 kockas kor; alul a kemeny hosapkaja allando
puff=[]
rq=np.random.default_rng(8);gr=rq.random((24,16))
for f in range(16):
    m=np.zeros((24,16));Y,X=np.mgrid[0:24,0:16]
    for k in range(4):
        t=((f/16+k)/4)%1;cy=20-21*t;cx=5.5+7*t**1.3+1.3*math.sin(t*9+k);rad=1.7+3.2*t
        m=np.maximum(m,(1-.5*t)*np.clip(1.5-np.hypot(X-cx,(Y-cy)*.9)/rad,0,1))
    B4=(np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])+.5)/16
    m=m>B4[Y%4,X%4]*.8+.1;m[20:]=True;m[23-0:]=True
    puff.append(m)
base=len(data)
for k,(r0,c0) in enumerate(SMK):
    if k==0:
        for m in puff:data.extend(pack(m))
    o_=[0,5,11][k];jobs.append((r0*320+c0*8,3,[base+((f+o_)%16)*48 for f in range(16)],8))
jobs.append((0,3,[base+((f+8)%16)*48 for f in range(16)],8))     # a bal szelso kemeny: ugyanez a rajz sprite-ban
# hintaszek a bal haz foldszinti ablakaban
W=win(8,112,24);fr_=[]
for i in range(7):
    an=math.radians(-13+26*i/6);R=lambda p:[(8+(x-8)*math.cos(an)-(y-22)*math.sin(an),22+(x-8)*math.sin(an)+(y-22)*math.cos(an)) for x,y in p]
    hx,hy=R([(6.5,6.5)])[0]
    s=disc(hx,hy,2.5,24)|disc(hx-1.8,hy-1.8,1.4,24)|poly(R([(4,9),(8,9),(9.5,14),(13,15),(13,20),(4,20)]),24)|line(R([(2.6,5),(2.6,20)]),24)
    s|=(np.abs(np.mgrid[0:24,0:16][0]-(22.4-((np.mgrid[0:24,0:16][1]-8-an*10)/7)**2*1.8))<.6);fr_.append(W&~s)
job(8,112,24,fr_,[(3,1),(4,1),(5,1),(6,2),(5,1),(4,1),(3,1),(2,1),(1,1),(0,2),(1,1),(2,1)],6)
# macska a teglahaz jobb felso ablakaban
W=win(160,88,16);CAT=["................","................","................","................","................","..#..#..........","..####..........",".######.........",".######.........","..#####.........","..######........","..#######.......",".########.......",".########.......",".########.......","................"]
cat=np.array([[q=='#' for q in r] for r in CAT]);tails=[[(9,14),(12,14),(13,12)],[(9,14),(12,13),(13,10)],[(9,14),(12,12),(12,8)],[(9,14),(12,12),(14,9)]]
turn=cat.copy();turn[5:10]=np.roll(cat[5:10],1,1)
fr_=[W&~(b|line(t,16,2)) for b in(cat,turn) for t in tails]
job(160,88,16,fr_,[(0,9),(1,1),(2,2),(3,2),(2,1),(1,1),(0,14),(4,6),(5,1),(6,1),(7,2),(6,1),(5,1),(4,10)],7)
MACSKA=len(jobs)-1
# a zarokep: a macska lekuporodik, elrugaszkodik es kiugrik jobbra a kepbol (tools nelkul, a zaro.asm rajzolja)
def macska(sorok,dx,dy):
    s=np.zeros((16,16),bool)
    for y_,r_ in enumerate(sorok):
        for x_,q_ in enumerate(r_):
            if q_=='#' and 0<=x_+dx<16 and 0<=y_+dy<16:s[y_+dy,x_+dx]=True
    return s
KUP=["..#..#....","..####....",".######...",".#######..","..#######.",".########."]
UGR=["........#..#","........####",".##########.","###########.","##.#####.#..","#...#...##.."]
ESO=["#..##...",".####...",".######.","..######","...#####","....#.##"]
ug=[turn|line(tails[0],16,2),macska(KUP,2,9),macska(KUP,3,9),macska(UGR,2,5),macska(UGR,6,4),macska(ESO,10,6),macska(ESO,13,10),np.zeros((16,16),bool)]
w('ugras.bin',b''.join(pack(W&~q) for q in ug))
# fa a kohaz ablakaban: vandorlo fenyek
W=win(288,120,24);Y,X=np.mgrid[0:24,0:16];tr=np.zeros((24,16),bool)
for t0,b0,hw in((4,9,4),(8,14,5.5),(12,20,7)):tr|=(Y>=t0)&(Y<=b0)&(np.abs(X-7.5)<=.6+(Y-t0)/(b0-t0)*hw)
tr|=(Y>=20)&(np.abs(X-7.5)<=1);star=(np.abs(X-7.5)<=.6)&(Y>=1)&(Y<=4)|(np.abs(X-7.5)<=1.6)&(Y==2)
LT=[(6,7),(9,8),(5,11),(8,12),(11,13),(4,16),(7,17),(10,16),(12,18),(5,19),(8,20)]
fr_=[]
for i in range(4):
    s=(tr|star)&~((X==7)&(Y==2)&(i%2==0))
    for j,(x,y) in enumerate(LT):
        if (j+i)%4<2:s[y-1,x-1]=False
    fr_.append((W|tr&(X>0)&(X<15)&(Y>0)&(Y<23))&~s)
job(288,120,24,fr_,[(0,1),(1,1),(2,1),(3,1)],15)
# gyerek a jobb padlasablakban: felbukkan, korulnez, integet, aztan meghuzza a lampa zsinorjat
W0=win(80,72,16)
def room(pull=0):
    m=W0.copy();m[1:8+pull,12]=False;m[7+pull,11:14]=False;return m
def kid(y,look=0,arm=None,pull=0):
    s=disc(5.5+look,y,2.7,16)|poly([(2,y+4),(9,y+4),(10,16),(1,16)],16)
    if arm:s|=line([(9,y+5),(11,y+4),arm],16,2)
    return room(pull)&~s
fr_=[room(),kid(15),kid(12),kid(9),kid(8),kid(8,1),kid(8,-1),kid(8,0,(11,5)),kid(8,0,(14,6)),kid(8,1,(12,8)),kid(8,1,(12,10),2)]
head=[(0,1),(1,1),(2,1),(3,1),(4,3),(5,3),(4,1),(6,3),(4,2)]+[(7,1),(8,1)]*4+[(4,3),(9,3),(10,2)]
KID=len(jobs);KTRIG=sum(n for f,n in head)-2
job(80,72,16,fr_,head+[(9,2),(4,5),(3,1),(2,1),(1,1),(0,1)],5)
# tancolo par a bal haz emeleten: egy koruk epp egy utem (36 kocka)
# (ebben az ablakban nincs osztolec, hogy a kis alakok olvashatok legyenek)
W=np.zeros((16,16),bool);W[1:15,1:15]=True;Y,X=np.mgrid[0:16,0:16];fr_=[]
for i in range(6):
    d_=[-4,-2.4,2.4,4,2.4,-2.4][i];e_=[0,1,1,0,1,1][i];fx,nx=round(7.4+d_),round(7.4-d_)
    f_=disc(fx,4-e_,1.5,16)|(X==fx)&(Y==6-e_)|(abs(X-fx)<=1)&(Y>=7-e_)&(Y<=10)|((X==fx-1)|(X==fx+1))&(Y>9)&(Y<15)
    n_=disc(nx,5-e_,1.5,16)|(abs(X-nx)<=np.clip((Y-6)*.55,.6,3))&(Y>=6-e_)&(Y<14)
    fr_.append(W&~(f_|n_|(Y==8-e_)&(X>=min(fx,nx))&(X<=max(fx,nx))))
job(8,72,16,fr_,[(i,1) for i in range(6)],6)
kb=bytearray(open('build/bitmap.bin','rb').read())
# az alakok a sotet ablakban meg nem latszanak: pontmintaval usznak be a lampa elott, es ki az utolso lekapcsolas utan (tricks.asm, alak)
URESEK={}
for i_,(b_,h_,q_,p_) in enumerate(jobs):
    if i_>=4 and i_!=KID:
        x_,y_=b_%320,b_//320*8;ur=bits[y_:y_+h_*8,x_:x_+16].astype(bool);URESEK[i_]=pack(ur)
        for r_ in range(h_):kb[b_+r_*320:b_+r_*320+16]=URESEK[i_][r_*16:r_*16+16]
open('build/bitmap.bin','wb').write(kb)
ures_p=[]
for i_ in range(len(jobs)):ures_p.append(len(data) if i_ in URESEK else 0);data.extend(URESEK.get(i_,b''))
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])
MASZK=[int(np.packbits(np.tile(B4[y_]<k_*2,2))[0]) for k_ in range(9) for y_ in range(4)]          # 9 fokozat x 4 sor: az alakbol latszo pontok
w('anim.bin',data);seqs=[p for j in jobs for p in j[2]];assert len(seqs)<256,len(seqs)
fi=np.cumsum([0]+[len(j[2]) for j in jobs]).tolist()
o=open('build/art_tables.asm').read()+f'NJOB = {len(jobs)}\nJ_KID = {KID}\nKID_PULL = {fi[KID]+KTRIG}\nJ_CAT = {MACSKA}\n'
o+=asm('j_dlo',[j[0]&255 for j in jobs])+asm('j_dhi',[j[0]>>8 for j in jobs])+asm('j_rows',[j[1] for j in jobs])+asm('j_per',[j[3] for j in jobs])
o+=asm('j_first',fi)+asm('j_cur',fi[:-1])+asm('j_tm',[255 if i==KID else 1+i for i in range(len(jobs))])+asm('j_shown',[255]*len(jobs))+asm('j_showh',[0]*len(jobs))
o+='s_lo:\n'+''.join(f'    !byte <(ANIM+{p})\n' for p in seqs)+'s_hi:\n'+''.join(f'    !byte >(ANIM+{p})\n' for p in seqs)
open('build/art_tables.asm','w').write(o)
# az alakok tablai az ANIM mogott, mert a program alatt nincs hely
o='al_lvl:\n'+'        !byte '+','.join('0' if i in URESEK else '8' for i in range(len(jobs)))+'\nal_cel:\n        !byte '+','.join('0' if i in URESEK else '8' for i in range(len(jobs)))+'\nal_ul:\n'+''.join(f'        !byte <(ANIM+{q})\n' for q in ures_p)+'al_uh:\n'+''.join(f'        !byte >(ANIM+{q})\n' for q in ures_p)+asm('al_maszk',MASZK)
open('build/alak.asm','w').write(o)
print('fenyek',NW+3,'cellak',len(cells),'osztaly',len(cls),'legtobb cella',max(np.diff(first)),'animaciok',len(jobs),'lepes',len(seqs),'adat',len(data))
# elonezet
from PIL import Image
pv=Image.new('L',(16*18*4,26*4*(len(jobs)-2)))
for r_,j in enumerate(jobs[2:]):
    u=sorted(set(j[2]))
    for q_,p_ in enumerate(u[:18]):
        H=j[1]*8;m=np.zeros((H,16),np.uint8)
        for k in range(j[1]*2):m[k//2*8:k//2*8+8,k%2*8:k%2*8+8]=np.unpackbits(np.frombuffer(bytes(data[p_+k*8:p_+k*8+8]),np.uint8)).reshape(8,8)
        pv.paste(Image.fromarray(m*255).resize((64,H*4),0),(q_*72,r_*104))
pv.save('build/anim.png')
