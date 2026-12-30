import numpy as np
c=np.loadtxt('/tmp/f.csv',delimiter=',',dtype=int); t=c[:,2]+256*c[:,3]; k=c[:,6]
print('kihagyott kockak ideje:',[int(t[i]) for i in range(1,len(k)) if k[i]>k[i-1]]); w=c[:,1]
for a in range(0,len(c),200): q=w[a:a+200]; print(a, 'median', np.median(q), '90%', np.percentile(q,90), 'csucs', q.max())
