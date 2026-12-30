#!/usr/bin/env python3
"""Havas falu: kezzel, 8x8-as racsra igazitva ujrarajzolt 320x200-as grafika.

Egyetlen bitmap; a lekapcsolt es a felkapcsolt allapot csak a cellak szineiben ter el.
Minden cella 2 'tintat' hasznal; egy tinta ket kozeli fenyessegu C64-szin valtasa is lehet.
Futtatas: python3 draw.py lekapcsolt.png felkapcsolt.png kimeneti_mappa
"""
import sys, os
import numpy as np
from PIL import Image, ImageDraw
P=np.array([(0,0,0),(255,255,255),(129,51,56),(117,206,200),(142,60,151),(86,172,77),(46,44,155),(237,241,113),(142,80,41),(85,56,0),(196,108,113),(74,74,74),(123,123,123),(169,255,159),(112,109,235),(178,178,178)],float)
INK=dict(K=(0,0),W=(1,1),R=(2,2),Y=(7,7),OR=(8,8),BR=(9,9),PK=(10,10),DG=(11,11),G=(12,12),LG=(15,15),
         RB=(2,9),RO=(2,8),RG=(2,11),BG=(9,11),BL=(12,14),GN=(5,12),PG=(10,12),LB=(14,14),GR=(5,5))
N=list(INK);ID={k:i for i,k in enumerate(N)}
lin=lambda v:(v/255)**2.2
MIX=np.array([((lin(P[a])+lin(P[b]))/2)**(1/2.2)*255 for a,b in INK.values()])
M=np.array([[.299,.587,.114],[.55,-.45,-.10],[.17,.33,-.5]])*np.array([[1.35],[1.1],[1.0]])
DIST=((MIX[:,None]@M.T-MIX[None]@M.T)**2).sum(-1)
off=Image.open(sys.argv[1]).convert('RGB');on=Image.open(sys.argv[2]).convert('RGB');OUT=sys.argv[3]
src=np.array(off.resize((320,200),Image.LANCZOS),float)
YY,XX=np.mgrid[0:200,0:320]
C=np.zeros((200,320),int)
rng=np.random.default_rng(5)

def poly(pts,ink=None):
    im=Image.new('1',(320,200));ImageDraw.Draw(im).polygon([tuple(p) for p in pts],fill=1);m=np.array(im)
    if ink:C[m]=ID[ink]
    return m
def rect(x0,y0,x1,y1,ink=None):                 # x1,y1 mar nem resze
    m=(XX>=x0)&(XX<x1)&(YY>=y0)&(YY<y1)
    if ink:C[m]=ID[ink]
    return m
def line(pts,ink,w=1):
    im=Image.new('1',(320,200));ImageDraw.Draw(im).line([tuple(p) for p in pts],fill=1,width=w);C[np.array(im)]=ID[ink]
def art(x,y,rows,**k):
    for j,r in enumerate(rows):
        for i,c in enumerate(r):
            if c in k:C[y+j,x+i]=ID[k[c]]
def brick(m,b,mortar='K',w=8,h=4,ox=0):
    row=YY//h;j=(YY%h==h-1)|((XX+ox+(row%2)*(w//2))%w==w-1)
    C[m&~j]=ID[b];C[m&j]=ID[mortar]
BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
SOFT=np.full((200,320),9.)                      # fal: a szorassal rajzolt arnyek erossege
def wall(m,ink,shade,w=7,h=4,seed=1,persp=None):
    """Teglafal egy tintaval es feketevel. shade(x,y): 0 vilagos .. 1 sotet, 4x4-es racsszorassal.
    persp=(x_kozel,x_tavol,enyeszpont_y,arany): a sorok osszetartanak, a teglak rovidulnek."""
    X,Y=XX.astype(float),YY.astype(float)
    if persp:
        xn,xf,yv,k=persp;t=np.clip((xn-XX)/(xn-xf),0,1);sc=1-(1-k)*t
        Y=yv+(YY-yv)/sc+400;X=(xn-XX)*(1+.45*t)+800
    row=np.floor(Y/h).astype(int);fy=np.floor(Y-row*h).astype(int)
    r=np.random.default_rng(seed);off=r.integers(0,w,2000);J=(row%2)*(w//2)+off[row%2000]%2
    col=np.floor((X+J)/w).astype(int);fx=np.floor((X+J)-col*w).astype(int)
    tone=r.random((701,97))[row%701,col%97];gap=r.random((701,97))[row%701,col%97]
    base=shade(XX,YY)*.8;SOFT[m]=np.broadcast_to(base,m.shape)[m]
    sh=base+np.where(tone<.12,.3,0)
    b=BAY[YY%4,XX%4]
    hor=(fy==h-1)&~((gap<.18)&(fx>1));ver=(fx==0)&(gap>.1)
    # a tegla also-jobb ele sotetebb: domborubb
    edge=((fy==h-2)&(fx==w-1))
    k=hor|ver|edge&(tone<.35)|(b<sh)
    C[m]=ID[ink];C[m&k]=ID['K']
def stone(m):                                   # szabalytalan kovek, helyenkent vilagos fuga
    C[m]=ID['DG'];r=np.random.default_rng(9)
    for y in range(48,152,4):
        x=int(r.integers(0,8))+248
        while x<312:
            w=int(r.integers(6,12))
            if r.random()<.62:
                l=int(w*r.uniform(.5,1));C[m&(YY==y+3)&(XX>=x)&(XX<x+l)]=ID['G']
            if r.random()<.5:C[m&(XX==x)&(YY>=y+1)&(YY<y+4)]=ID['G']
            x+=w
def plaster(m):                                 # barna vakolat: arnyek felul, lefele vilagosodik
    C[m]=ID['BR'];C[m&((XX+YY)%2==0)]=ID['OR']

GLASS=np.zeros((200,320),bool)
def window(x,y,w,h,vx,hy,glass='DG'):
    """Teljes cellakat kitolto ablak: fekete keret, uveg; vx/hy az osztok helye."""
    rect(x,y,x+w,y+h,'K');g=rect(x+1,y+1,x+w-1,y+h-1)
    for v in vx:g&=XX!=x+v
    for v in hy:g&=YY!=y+v
    C[g]=ID[glass];GLASS[:]|=rect(x,y,x+w,y+h)
def lattice(x,y,w,h,p=8):
    rect(x,y,x+w,y+h,'K');a=(XX-x+YY-y)%p;b=(XX-x-YY+y)%p
    g=rect(x+1,y+1,x+w-1,y+h-1)&(a!=0)&(b!=0);C[g]=ID['DG'];GLASS[:]|=rect(x,y,x+w,y+h)
def sill(x,y,w,under):                          # havas parkany a kovetkezo cellasorban
    rect(x,y,x+w,y+1,'LG');rect(x+1,y+1,x+w,y+2,'LG' if 0 else under)

SNOWI=[ID[k] for k in('W','LG','G','BL','DG')]
def snow(m,shift=0,inks=None):
    """Ho a forrasbol: cellankent ket arnyalat, zajmentesitve."""
    s=np.clip(src-4-shift,0,255);s=s*.55+s.mean(-1,keepdims=True)*.45     # tompabb kek
    d=np.stack([((s@M.T-MIX[i]@M.T)**2*[1,.6,.9]).sum(-1) for i in SNOWI],-1)
    if inks:
        for t,k in enumerate(SNOWI):
            if N[k] not in inks:d[...,t]=1e7
    d[...,3]+=1e7*(YY<172);d[...,0]+=1e7*(YY<165)     # kekes arnyek csak a buckakban
    q=np.full((200,320),-1)
    import itertools
    for cy in range(0,200,8):
        for cx in range(0,320,8):
            mm=m[cy:cy+8,cx:cx+8]
            if not mm.any():continue
            dd=d[cy:cy+8,cx:cx+8][mm]
            best=min(((dd[:,[a,b]].min(1).sum(),a,b) for a,b in itertools.combinations(range(5),2)))
            t=d[cy:cy+8,cx:cx+8][:,:,[best[1],best[2]]].argmin(-1)
            q[cy:cy+8,cx:cx+8]=np.array(SNOWI)[np.array([best[1],best[2]])[t]]
    for _ in range(2):                          # magukban allo keppontok eltuntetese
        p=q.copy()
        for y in range(1,199):
            for x in range(1,319):
                if m[y,x]:
                    nb=[p[y-1,x],p[y+1,x],p[y,x-1],p[y,x+1]]
                    if p[y,x] not in nb:q[y,x]=max(set(nb),key=nb.count) if max(nb)>=0 else p[y,x]
    ok=m&(q>=0);C[ok]=q[ok]

# ---------------------------------------------------------------- talaj
snow(rect(0,152,320,200))
snow(poly([(40,152),(40,128),(47,128),(47,109),(54,107),(79,107),(80,118),(88,128),(98,136),(108,141),(120,152)]))
# --------------------------------------------------------- hatso kemenyek
def chimney(x,y0,y1,light=8,dark=8,li='OR',di='RG'):
    brick(rect(x,y0,x+light,y1),li,'BR' if li=='OR' and light==8 else 'K',8,4);brick(rect(x+light,y0,x+light+dark,y1),di,'K',8,4,4)
def cap(x0,x1,y,h=3):
    rect(x0,y+1,x1,y+h,'LG');rect(x0+1,y,x1-1,y+1,'LG')
chimney(24,25,56,0,16)                          # bal nagy kemeny ket fustcsovel
C[rect(24,16,40,25)]=0
brick(rect(24,16,28,24),'RO','K',4);brick(rect(32,16,36,24),'RO','K',4)
rect(28,16,32,24,'K');rect(24,24,40,26,'RG')
cap(23,30,13);cap(31,38,12,4)
for x,y0,cy in((48,44,35),(72,53,45)):          # kis kemenyek kereszttel
    brick(rect(x,y0,x+8,64),'RO','K',4,4)
    rect(x+3,cy,x+5,y0,'RO');rect(x+1,cy+3,x+7,cy+4,'RO')
chimney(88,44,64,8,0,'RO','RO');cap(87,97,41)
chimney(168,37,54,8,8,'RO','RG');rect(167,35,184,37,'RO')
chimney(216,24,54,8,8,'OR','RG');cap(215,233,20,4)
chimney(280,24,48,8,8,'OR','RG');brick(rect(288,24,296,56),'RG','K',8,4,4);cap(279,297,20,4)
# ------------------------------------------------- havas tetok (forras + arnyek)
def roof(pts):
    m=poly(pts);snow(m,34,('LG','G'))
    for y in range(200):                         # hold felol csillano gerincvonal
        for x in range(320):
            if m[y,x] and not m[y-1,x] and C[y-1,x]==0 and C[y-3,x]==0:C[y,x]=ID['W']
brick(rect(48,104,58,128),'RB','K',8,4)
roof([(47,62),(97,62),(112,45),(128,43),(143,42),(151,42),(151,46),(119,84),(97,82),(47,79)])
roof([(156,52),(182,52),(189,42),(205,41),(213,40),(213,45),(184,78)])
roof([(222,52),(240,52),(240,72)])
roof([(246,56),(256,44),(280,44),(280,72),(258,72)])
def band(outer,inner,edge='G'):                 # hosav: vilagos test, arnyekos also el
    poly(outer+inner[::-1],'LG');line(inner,edge)
# --------------------------------------------------------------- bal haz
plaster(poly([(0,61),(22,38),(47,66),(47,107),(0,107)]))
plaster(rect(0,108,24,144));rect(24,108,27,144,'BR')
C[rect(27,108,32,152)|rect(0,144,32,152)]=0
C[rect(0,104,32,109)|rect(40,104,48,109)]=ID['K']
C[rect(0,104,32,105)]=ID['BR']
line([(0,64),(22,40),(47,69)],'K',4)
wall(poly([(32,50),(40,59),(40,148),(32,148)]),'RG',lambda x,y:np.clip((72-y)/20,0,.5)+np.clip((x-35)/5,0,1)*.22,6,4,11)
wall(rect(40,108,48,128),'RG',lambda x,y:.3+0*x,6,4,12)
# hosav az oromzaton: vilagos felso el, kekes also el
band([(0,51),(22,25),(24,25),(49,62)],[(0,60),(22,36),(48,67)])
window(16,48,8,16,(3,4),(1,8));window(8,72,16,16,(4,11),(4,12));window(8,112,16,24,(4,11),(4,15,20))
def wsill(x,y,w,wall):                          # parkany: ho + a fal sotet szine
    rect(x,y,x+w,y+2,'OR');rect(x+1,y+2,x+w,y+4,'BR')
wsill(8,88,16,'BR');wsill(8,136,16,'BR')
for cy in range(4,13):                          # a tetovel erintkezo falcellak egyszinuek
    for cx in range(6):
        S=np.s_[cy*8:cy*8+8,cx*8:cx*8+8]
        if len(np.unique(C[S]))>2:C[S]=np.where(C[S]==ID['OR'],ID['BR'],C[S])
# ------------------------------------------------------------------ hid
wall(rect(48,82,97,136)&~poly([(40,152),(40,128),(47,128),(47,109),(54,107),(79,107),(80,118),(88,128),(98,136)]),'RB',lambda x,y:0*x)
def ell(cx,cy,rx,ry):return ((XX-cx)/rx)**2+((YY-cy)/ry)**2<=1
rect(48,96,97,152,None)
bank=poly([(80,118),(88,127),(98,136),(98,152),(60,152),(60,118)])
brs=lambda x,y:np.clip((86-y)/8,0,.4)+np.clip((np.hypot(x-54,(y-94)*.9)-24)/60,0,.45)
wall(rect(48,80,97,136)&~((ell(72,124,26,28)&(YY<124)))&~bank&~((XX<60)&(YY>=127)),'RB',brs,7,4,7)
rr=np.hypot((XX-72)/26,(YY-124)/28);th=np.degrees(np.arctan2(124-YY,XX-72));ring=(rr>1)&(rr<1.23)&(YY<126)&(XX>=48)
C[ring]=ID['RB'];C[ring&((np.floor(th/11)!=np.floor((th+2.6)/11))|(rr>1.18))]=ID['K']       # sugariranyu boltivteglak
arch=(ell(72,124,26,28)&(YY<124))|rect(48,124,98,138)
hole=(ell(72,124,23,25)&(YY<124))|rect(49,124,95,138)
path=poly([(48,152),(48,104),(79,104),(80,118),(88,127),(98,136),(98,152)])
C[arch&~path]=ID['K'];C[arch&(YY<124)&(XX<80)]=ID['K']
wall(hole&(XX>=80)&~path,'RG',lambda x,y:np.clip((x-79)/16,0,1)*.6+np.clip((112-y)/20,0,.4),5,4,9,(96,78,118,.8))         # az alagut fala
rect(92,112,98,136,None);C[hole&(XX>=91)&~path]=ID['K']
for x,k in((56,'RG'),(64,'BG'),(72,'RG')):       # tavoli hazsor az iv alatt
    C[hole&rect(x,98,x+8,104)]=ID[k];rect(x+2,101,x+3,103,'K');rect(x+5,101,x+6,103,'K');rect(x,98,x+1,104,'K')
C[hole&path&(YY>=104)&(YY<130)]=ID['LG'];keep=C.copy()
for pts in([(59,104),(54,111),(54,119),(60,128)],[(66,104),(61,111),(62,119),(70,128)],[(73,104),(69,111),(72,119),(82,128)],[(78,106),(75,111),(79,119),(83,128)]):line(pts,'G')
line([(62,106),(57,112),(58,119)],'G');line([(76,104),(72,112),(76,120)],'G')
C[~path&(YY<129)]=keep[~path&(YY<129)]            # nyomok csak a havon
poly([(49,129),(89,129),(98,138),(57,138)],'G')  # a hid arnyeka az uton
for pts in([(60,129),(65,135)],[(70,129),(76,135)],[(82,129),(88,135)]):line(pts,'DG',2)
# manzardok
for x in(56,80):
    poly([(x-2,74),(x+7,63),(x+8,63),(x+17,74)],'K');line([(x-3,73),(x+7,62)],'LG',2);line([(x+18,73),(x+8,62)],'LG',2)
    poly([(x+5,71),(x+8,68),(x+10,71)],'BR') if 0 else None
    window(x,72,16,16,(7,8),(8,));
# ------------------------------------------------ oldalfal jegcsapokkal
side=poly([(97,82),(119,82),(119,152),(108,142),(97,135)])
wall(side,'RB',lambda x,y:np.clip(np.hypot((x-108),(y-104)*.8)/46-.38,0,.6)+np.where(y<87,(87-y)*.07,0),7,4,5,(119,97,122,.74))
rect(96,83,98,134,'K')
for x,l in((99,3),(102,6),(105,2),(107,5),(110,3),(113,7),(116,4)):rect(x,81,x+1,82+l,'LG');rect(x-1,81,x+2,83,'LG')
chimney(112,32,70,8,8);cap(111,129,28,4)
rect(118,84,120,150,'K')
# ----------------------------------------------------------- teglahaz
front=poly([(120,84),(151,47),(183,83),(183,151),(120,151)])
def fs(x,y):
    s=np.clip(.6-(y-(50+np.abs(x-151)*1.12))/17,0,.6)      # eresz arnyeka
    s=np.maximum(s,np.clip((x-174)/9,0,1)*.4)               # jobb szel elfordul a fenytol
    for a,b,c,d in((144,64,160,80),(128,88,144,104),(160,88,176,104),(152,120,176,144),(128,120,144,152)):
        s=np.maximum(s,np.where((x>=b*0+a)&(x<c+3)&(y>=d)&(y<d+5),.6-(y-d)*.1,0))   # parkany alatti arnyek
        s=np.maximum(s,np.where((x>=c)&(x<c+3)&(y>=b)&(y<d+2),.55,0))
    return s
wall(front,'RG',fs,7,4,3)
line([(119,87),(151,49),(183,85)],'K',3)
poly([(97,80),(119,80),(119,86),(97,84)],None)
band([(117,84),(150,42),(152,42),(185,77)],[(120,86),(151,47),(184,83)])
window(144,64,16,16,(4,11),(4,12));window(128,88,16,16,(4,11),(4,12));window(160,88,16,16,(4,11),(4,12));window(152,120,24,24,(5,12,18),(5,12,19))
for x,y,w in((144,80,16),(128,104,16),(160,104,16),(152,144,24)):
    rect(x-1,y,x+w+1,y+2,'RG');rect(x-1,y+2,x+w+1,y+3,'K')
    for q in range(x-1,x+w+1,5):C[y,q]=ID['K']
rect(128,120,144,152,'K');d=rect(130,122,142,152)&((XX-130)%3!=2);C[d]=ID['BR']
art(130,123,["...gggggg...","..gggggggg..",".ggg....ggg.",".gg......gg.","gg........gg",".g........g.","gg........gg",".gg......gg.",".ggg....ggg.","..gggggggg..","...gggggg..."],g='GN')
C[rect(139,140,141,142)]=ID['LG']
# ----------------------------------------------------------- favazas haz
wall=poly([(184,77),(213,45),(240,73),(240,118),(184,118)],'LG')
B='BR'
line([(184,80),(213,47),(240,75)],B,4)
rect(212,50,215,72,B)
for a in([(213,60),(202,71)],[(214,60),(224,71)],[(207,56),(213,66)],[(220,56),(214,66)],[(197,66),(201,72)],[(230,66),(226,72)]):line(a,B,2)
rect(184,72,240,75,B)
for x,w in((184,4),(195,3),(204,4),(224,4),(236,4)):rect(x,75,x+w,112,B)
line([(188,94),(195,104)],B,2);line([(236,94),(228,104)],B,2)
rect(204,77,228,80,B);rect(184,104,240,107,B);rect(204,104,228,106,B)
for x in(194,212,226):poly([(x-5,107),(x+5,107),(x,111)],B)
rect(184,111,240,116,B);rect(184,116,240,120,'K')
lattice(208,80,16,24,8)
rect(184,120,192,152,'LG');rect(184,120,188,152,B)
rect(192,120,208,152,'K');rect(193,121,207,152,'DG');rect(195,123,205,150,'K');rect(197,125,203,148,'DG');rect(199,126,201,147,'K');rect(204,136,206,138,'DG')
rect(208,120,216,152,'LG');rect(208,120,211,152,B);rect(214,120,216,152,B)
lattice(216,120,24,24,8);rect(216,144,240,152,'K');rect(216,146,240,152,'LG');m=rect(216,149,240,152);C[m&((XX//3+YY)%3==0)]=ID['G'];rect(216,144,240,146,'G')
# havas orom
band([(183,76),(212,40),(214,40),(241,70)],[(184,80),(213,46),(240,75)])
# ------------------------------------------------------ kis favazas haz
poly([(240,54),(256,72),(256,118),(240,118)],'LG')
line([(241,56),(256,74)],B,3);rect(240,58,243,72,B);rect(240,69,256,72,B)
lattice(240,72,8,16,8)
rect(248,72,250,112,B);rect(254,72,256,112,B);rect(240,88,250,90,B);rect(240,96,256,98,B);rect(240,109,256,116,B);rect(240,116,256,120,'K')
band([(240,51),(242,51),(258,71)],[(240,54),(256,73)])
rect(240,120,248,152,'LG');rect(240,120,243,152,B);rect(246,120,248,152,B)
# --------------------------------------------------------------- kohaz
st=rect(256,72,312,152)|rect(264,64,304,72)|rect(272,56,296,64)|rect(280,48,288,56)|rect(248,120,256,152)
stone(st)
for x0,x1,y in((256,264,70),(264,272,62),(272,280,54),(279,289,45),(288,297,54),(296,305,62),(304,313,70)):rect(x0,y,x1,y+2+(y==45),'W')
window(280,56,8,16,(),(7,8))
for x in(264,280,296):window(x,80,8,24,(),(7,8,15,16));C[rect(x,104,x+8,105)]=ID['G']
C[rect(280,72,288,73)]=ID['G']
rect(256,120,272,152,'K');rect(257,121,271,152,'RO')
for y in(124,138):
    rect(259,y,269,y+10,'K');rect(260,y+1,268,y+9,'RO');rect(262,y+3,266,y+7,'K')
C[rect(268,135,270,137)]=ID['K']
window(288,120,16,24,(7,8),(8,15,16))
for x in(280,304):
    rect(x,120,x+8,144,'BR');rect(x+1,121,x+7,143,'OR');C[rect(x+2,122,x+6,142)&(YY%3==0)]=ID['BR'];rect(x+1,131,x+7,133,'BR')
rect(280,144,312,146,'LG') if 0 else rect(288,144,304,146,'G')
# ------------------------------------------------- jobb szel: alkony + lampa
rect(312,72,320,152,'K')
for y in range(72,108):
    lv=(y-72)/36;bay=np.array([[0,2],[3,1]])[y%2][XX[0,312:]%2]/4+.12
    C[y,312:]=np.where(lv>bay,ID['RG'],ID['K'])
snow(rect(312,108,320,152))
# --------------------------------------------------------------- lampak
LAMP=["...kk...","...kk...","..kkkk..",".kkkkkk.",
      "kkkkkkkk","kggkkggk","kggkkggk","kggkkggk","kggkkggk","kkgkkgkk","kkgkkgkk","kkkkkkkk","..kkkk..","...kk...","...kk..."]
def lamp(x,y,side):                              # az uveg pontosan egy cella: y+4 oszthato 8-cal
    art(x,y,LAMP,k='K',g='DG')
    if side<0:rect(x-6,y+14,x+4,y+16,'K');rect(x-6,y+11,x-4,y+20,'K')
    if side>0:rect(x+4,y+14,x+13,y+16,'K');rect(x+12,y+11,x+14,y+20,'K')
lamp(48,84,-1);lamp(104,92,1);lamp(312,92,0);rect(315,106,317,110,'K')
# egyenetlen hoszegely a hazak labanal
for x0,x1 in((0,32),(208,216),(240,256),(272,312)):
    for x in range(x0,x1):
        h=int(1.6+1.5*np.sin(x*.35)+1.1*np.sin(x*.13+1));C[152-max(0,h):152,x]=ID['LG']

C[144:152,248:312][C[144:152,248:312]==ID['G']]=ID['DG']
# ============================================== ket tinta cellankent
def nearest2(c):
    ks,n=np.unique(c,return_counts=True)
    if len(ks)<=2:return c,0
    import itertools
    best=min(itertools.combinations(ks,2),key=lambda p:sum(k*min(DIST[a,p[0]],DIST[a,p[1]]) for a,k in zip(ks,n)))
    t=np.where(DIST[c,best[0]]<=DIST[c,best[1]],best[0],best[1]);return t,int((t!=c).sum())
bits=np.zeros((200,320),int);A=np.zeros((25,40,2),int);bad=np.zeros((25,40),int)
for cy in range(25):
    for cx in range(40):
        S=np.s_[cy*8:cy*8+8,cx*8:cx*8+8];c,bad[cy,cx]=nearest2(C[S]);k=np.unique(c)
        A[cy,cx]=(k[0],k[-1]);bits[S]=(c==k[-1])&(k[0]!=k[-1])
SOFT[arch]=9
for lx,ly in((48,80),(104,88)):SOFT[ly:ly+24,lx-(8 if lx<50 else 0):lx+(8 if lx<50 else 16)]=9
# ahol a falat eri a feny, a fuga nem fekete, hanem barna: lagyabb, domborubb felulet
for cy in range(25):
    for cx in range(40):
        v=SOFT[cy*8:cy*8+8,cx*8:cx*8+8];k=set(A[cy,cx])
        if (v<5).mean()>.9 and v[v<5].mean()<.1 and ID['K'] in k and k&{ID['RG'],ID['RB']}:
            A[cy,cx]=[ID['BR'] if q==ID['K'] else ID['RO'] if q==ID['RB'] else q for q in A[cy,cx]]
# ------------------------------------------- felkapcsolt szinek
L=A.copy();r=lambda a,b:np.where(a==ID[b[0]],ID[b[1]],a)
for cy in range(25):
    for cx in range(40):
        x,y=cx*8+4,cy*8+4
        if GLASS[cy*8+4,cx*8+4]:L[cy,cx]=r(L[cy,cx],('DG','Y'));continue
        for lx,ly in((52,92),(108,100),(316,100)):
            d=np.hypot(x-lx,(y-ly)*.9)
            if d<5:L[cy,cx]=r(r(r(r(r(L[cy,cx],('DG','Y')),('RB','Y')),('LG','Y')),('RG','Y')),('OR','Y'))
            elif d<24:
                near=d<15;old=A[cy,cx];lamp_here=abs(x-lx)<8 and abs(y-ly)<14
                wl=ID['BR'] in old and set(old)&{ID['RO'],ID['RG']}
                T={'RB':'OR' if near else 'RO','RG':'OR' if near else 'RO','OR':'PK' if near else 'OR','BR':'OR' if near and not wl else 'BR'}
                T['RO']='OR'
                if not set(old)&{ID['LG'],ID['BL'],ID['G'],ID['BG']}:L[cy,cx]=[ID[T[N[v]]] if N[v] in T else v for v in old]
# fenyfoltok a havon: a minta a bitmapben van, sotetben mindket szin azonos
dif=np.array(on.transform((701,438),Image.AFFINE,(1,0,3,0,1,-1)).resize((320,200),Image.LANCZOS),float)-src
warm=dif[...,0]-dif[...,2]
warm[(YY<152)|(YY>=184)]=0;hid=0
for cy in range(19,23):
    for cx in range(40):
        S=np.s_[cy*8:cy*8+8,cx*8:cx*8+8];w=warm[S]>38
        if w.sum()>=9:
            pat=w&((XX[S]+YY[S])%2==0)|(warm[S]>75);dominant=ID['LG']
            bits[S]=pat;A[cy,cx]=(dominant,dominant);L[cy,cx]=(dominant,ID['Y']);hid+=1
# ------------------------------------------- allando szinek: egyetlen cella szine sem valtakozik kockankent
# (a valtakozo szinparok emulatorban, 60 Hz-es kijelzon vibraltak). A tegla tarkasagat most a cellankent
# eltero voros/barna adja, amely az arnyek fele barnul; a melyseget tovabbra is a fuga es a szort arnyek.
r2=np.random.default_rng(21);A2=A.copy();L2=L.copy()
BAYC=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
for cy in range(25):
    for cx in range(40):
        v=SOFT[cy*8:cy*8+8,cx*8:cx*8+8];s_=float(v[v<5].mean()) if (v<5).sum()>12 else .15
        old=[N[q] for q in A[cy,cx]];lit=[N[q] for q in L[cy,cx]]
        zaj=BAYC[cy%4,cx%4]*.5+r2.random()*.5;x,y=cx*8+4,cy*8+4
        if x>=256 and y>=120:T=dict(RO='R')                           # a kohaz ajtaja
        elif y<48 or (y<64 and not 120<x<184):T=dict(RG='BR',RO='R',RB='BR')   # kemenyek: a sotet oldal barna
        elif 120<=x<184:T=dict(RG='R' if zaj>.5+s_*.8 else 'BR',RO='R',RB='BR')          # teglahaz: vorosesbarna
        else:T=dict(RG='BR',RB='OR' if zaj>.38+s_*1.3 else 'BR',RO='OR')   # hid es oldalfalak: narancsbarna
        T.update(BG='DG',GN='GR',PG='G',BL='LB' if 'W' not in old else 'G')
        def st(p,T):
            q=[T.get(k,k) for k in p]
            if q[0]==q[1] and p[0]!=p[1]:                          # ket tinta ne olvadjon ossze
                i=0 if p[0] in T else 1;q[i]={'BR':'R' if 120<=x<184 else 'OR','R':'OR' if p[1-i]!='OR' else 'BR','OR':'R'}.get(q[i],q[i])
            return q
        A2[cy,cx]=[ID[k] for k in st(old,T)];TL=dict(T,RO='OR')
        L2[cy,cx]=A2[cy,cx] if old==lit else [ID[k] for k in st(lit,TL)]
        # a kek hobucka: kek es szurke keppontok szorasa az allando parban
        if 'LB' in [N[q] for q in A2[cy,cx]]:
            S=np.s_[cy*8:cy*8+8,cx*8:cx*8+8];w=[N[q] for q in A2[cy,cx]]
            # a convert.py ejszakai sotetitese a vilagosszurkebol kozepszurket csinal, amely ugyanolyan fenyes, mint a kek
            k_=bits[S]==w.index('LB') if len(set(w))>1 else np.ones((8,8),bool)
            A2[cy,cx]=L2[cy,cx]=(ID['LG'],ID['LB']);bits[S]=k_&((XX[S]+YY[S])%2==1)
A,L=A2,L2
def img(T,ph=None):
    idx=np.where(bits,np.repeat(np.repeat(T[...,1],8,0),8,1),np.repeat(np.repeat(T[...,0],8,0),8,1))
    if ph is None:return MIX[idx].round().astype('uint8')
    return P[np.array(list(INK.values()))[idx][...,ph]].astype('uint8')
os.makedirs(OUT,exist_ok=True)
a,b=img(A),img(L)
for n,v in(('lekapcsolt',a),('felkapcsolt',b)):Image.fromarray(v).save(f'{OUT}/{n}-320x200.png');Image.fromarray(v).resize((1280,800),0).save(f'{OUT}/{n}-4x.png')
chg=(A!=L).any(-1);Y=P@[.299,.587,.114]
print('3+ tintas cella (vagott):',(bad>0).sum(),'erintett keppont',bad.sum(),'| valtozo cella',chg.sum(),'rejtett minta',hid)
print('szinvaltas max fenyessegkulonbseg',max(abs(Y[INK[N[q]][0]]-Y[INK[N[q]][1]]) for q in set(A.flat)|set(L.flat)))
np.savez(f'{OUT}/allapot.npz',bits=bits,A=A,L=L)
