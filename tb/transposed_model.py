import random
w=16; M=(1<<w)-1
def run(seq, resets):
    ref=dict(ar=0,br=0,cr=0,dr=0,s=0); tr=dict(ar=0,br=0,U=0,T=0,s=0); bad=0
    for a,rst in zip(seq,resets):
        if rst:
            ref={k:0 for k in ref}; tr={k:0 for k in tr}
        else:
            r=ref; ref=dict(ar=a,br=r['ar'],cr=r['br'],dr=r['cr'],s=(r['ar']+r['br']+r['cr']+r['dr'])&((1<<(w+2))-1))
            t=tr;  tr=dict(ar=a,br=t['ar'],U=(t['ar']+t['br'])&((1<<(w+1))-1),T=(t['ar']+t['U'])&((1<<(w+2))-1),s=(t['ar']+t['T'])&((1<<(w+2))-1))
        if ref['s']!=tr['s']: bad+=1
    return bad
n=300000
seq=[M]*10+[0]*10+[1<<i for i in range(w)]+[random.randrange(1<<w) for _ in range(n)]
rst=[1,1]+[0]*(len(seq)-2)
for i in range(1000,len(rst),37311): rst[i]=1   # mid-stream resets
print("cycles",len(seq),"mismatches",run(seq,rst))
