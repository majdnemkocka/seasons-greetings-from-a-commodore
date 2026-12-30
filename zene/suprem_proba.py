import sys, os, statistics as st; from multiprocessing import Pool
import suprem, zlib2
def egy(q):
    d=getattr(suprem,q)(); K=os.environ.get('KI','/tmp/suprem'); os.makedirs(K,exist_ok=True); d.adat(f'{K}/{q}_adat.asm'); zlib2.fordit(q,K); cy,reg,L=zlib2.futtat(q,d.utes*d.N,K); zlib2.hang(reg,f'{K}/{q}.wav')
    return f'{q} {d.utes*d.N} kocka lejatszo {L["kod_veg"]-L["zene_kezd"]} adat {L["zene_veg"]-L["kod_veg"]} ciklus max {max(cy)} atlag {st.mean(cy):.0f}'
if __name__=='__main__':
    with Pool(3) as p: print('\n'.join(p.map(egy,sys.argv[1:] or ['varos','gyertya','fa'])))
