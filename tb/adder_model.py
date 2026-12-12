import random
w=16; N=w+2; L=(N-1).bit_length()
def bit(v,i): return (v>>i)&1
def add4(ar,br,cr,dr,ks):
    s1=[0]*w; c1=[0]*(w+1)
    for i in range(w):
        t=bit(ar,i)+bit(br,i)+bit(cr,i); s1[i]=t&1; c1[i+1]=t>>1
    s2=[0]*(w+1); c2=[0]*(w+2)
    for i in range(w):
        t=s1[i]+c1[i]+bit(dr,i); s2[i]=t&1; c2[i+1]=t>>1
    s2[w]=c1[w]
    x=s2+[0]; y=c2
    p=[x[i]^y[i] for i in range(N)]; g=[x[i]&y[i] for i in range(N)]
    G,P=g[:],p[:]
    for l in range(L):
        nG,nP=G[:],P[:]
        for i in range(N):
            if ks: comb=i>=(1<<l); j=i-(1<<l)
            else:  comb=(i>>l)&1==1; j=((i>>l)<<l)-1
            if comb: nG[i]=G[i]|(P[i]&G[j]); nP[i]=P[i]&P[j]
        G,P=nG,nP
    cy=[0]+[G[i-1] for i in range(1,N)]
    return sum((p[i]^cy[i])<<i for i in range(N))
M=(1<<w)-1
vecs=[(M,M,M,M),(0,0,0,0),(M,0,M,1),(1,M,0,0)]+[tuple(random.randrange(1<<w) for _ in range(4)) for _ in range(200000)]
bad=0
for v in vecs:
    for ks in (0,1):
        if add4(*v,ks)!=sum(v): bad+=1
print("vectors",len(vecs),"mismatches",bad)
