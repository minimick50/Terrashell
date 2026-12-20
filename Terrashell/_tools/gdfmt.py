import sys,re,glob,os
def split(s):
    """yield (kind,text): header or stmt, in order"""
    out=[];d=0;q=None;i=0;b=0;n=len(s)
    while i<n:
        c=s[i]
        if q:
            if c=='\\': i+=1
            elif c==q: q=None
        elif c in '"\'': q=c
        elif c=='#': s=s[:i].rstrip(); n=len(s); break
        elif c in '([{': d+=1
        elif c in ')]}': d-=1
        elif d==0 and c==';': 
            t=s[b:i].strip(); 
            if t: out.append(('s',t))
            b=i+1
        elif d==0 and c==':' and s[i+1:i+2]!='=':
            t=s[b:i].strip()
            typed=re.match(r'(static )?var\s+\w+$',t)
            if not typed: out.append(('h',t+':')); b=i+1
        i+=1
    t=s[b:].strip()
    if t: out.append(('s',t))
    return out
def fmt(src):
    res=[];shift=[]
    for ln in src.split('\n'):
        if not ln.strip() or ln.strip().startswith('#'): res.append(ln); continue
        ind=len(ln)-len(ln.lstrip('\t')); body=ln.strip().lstrip(';')
        while shift and shift[-1][0]>=ind: shift.pop()
        cur=ind+sum(x[1] for x in shift); p=split(body); h=0
        for k,t in p:
            res.append('\t'*(cur+h)+t)
            if k=='h': h+=1
        if p and p[-1][0]=='h' and h>1: shift.append((ind,h-1))
    return '\n'.join(res)+'\n'
for f in glob.glob('/home/claude/src/*.gd'): open('/home/claude/game/scripts/'+os.path.basename(f),'w').write(fmt(open(f).read()))
