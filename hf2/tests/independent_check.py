# Independent recomputation of A and B, written from the text of docs/PROTOCOL_HF2.md. Written with AI (Claude).
# Needs Python with numpy and scipy. Checks numbers only, not part of the solution.
# Use: python hf2/tests/independent_check.py hf/data/hf_traces.mat   Compare with hf2/results/ride.csv
import sys, numpy as np
from scipy.io import loadmat
X=loadmat(sys.argv[1],squeeze_me=True,struct_as_record=False)['X']
Ts=.1; acc={}
def runs(on,gap):                                   # joined groups of true samples, pauses <= gap samples
    i=np.flatnonzero(on); 
    if i.size==0: return []
    cut=np.flatnonzero(np.diff(i)-1>gap); a=np.r_[i[0],i[cut+1]]; b=np.r_[i[cut],i[-1]]; return list(zip(a,b))
for r in X:
    if r.kind!='none' or r.ctrl>2 or r.block=='B': continue
    a=np.asarray(r.a,float); j=np.diff(a)/Ts; j=np.r_[j,j[-1]]; s=np.abs(j); s0=s.copy(); s0[:40]=0
    core=runs(s0>2,10); ev=[]; last=39
    for n,(u,v) in enumerate(core):
        pk=u+int(np.argmax(s0[u:v+1])); p=s0[pk]; hi=core[n+1][0]-1 if n+1<len(core) else len(s)-1
        w=[(x+last+1,y+last+1) for x,y in runs(s0[last+1:hi+1]>=p/2,10) if x+last+1<=pk<=y+last+1][0]
        d=(s0[w[0]:w[1]+1]>=p/2).sum()*Ts; b0=min(u,w[0]); b1=max(v,w[1]); T=(b0-last-1)*Ts
        k=int(round(min(T,10)/Ts)); m=s[b0-k:b0].mean() if k else 0
        ev.append(dict(p=p,d=d,T=T,m=m,sg=np.sign(j[pk]),a=b0,b=b1)); last=b1
    M=C=B=Ss=0
    for k,e in enumerate(ev):
        size=e['p']/2*np.sqrt(e['d']); S=(1-20**(-e['T']/10))*max(0,1-e['m']/2); M+=size; C+=size*S; Ss+=S
        U=lambda q: 1 if q==0 else 1-20**(-ev[q]['T']/10)
        B+=U(k)*sum(U(i)*(ev[i]['sg']==e['sg'])*min(ev[i]['p'],e['p'])/max(ev[i]['p'],e['p'])*np.exp(-(e['a']-ev[i]['b']-1)*Ts/60) for i in range(k))
    key=('US-101' if r.block[0]=='C' else 'I-80',int(r.ctrl)); acc[key]=acc.get(key,np.zeros(6))+[M,C,Ss,len(ev),B,(len(s)-40)*Ts/60]
for k,v in sorted(acc.items()): print(k,'jolts %d  M/min %.3f  M*S/min %.3f  S %.3f  B/min %.3f'%(v[3],v[0]/v[5],v[1]/v[5],v[2]/v[3],v[4]/v[5]))
