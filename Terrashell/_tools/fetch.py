# fetch.py URL FOLDER member=name ...    take a few files out of a big zip on the web without downloading the rest
import sys,zipfile,urllib.request as R,io,os,shutil
class Web(io.RawIOBase):
    def __init__(s,u): r=R.urlopen(R.Request(u,method='HEAD')); s.u=r.url; s.n=int(r.headers['Content-Length']); s.p=0
    def seekable(s): return True
    def readable(s): return True
    def tell(s): return s.p
    def seek(s,o,w=0): s.p=[0,s.p,s.n][w]+o; return s.p
    def readinto(s,b):
        n=min(len(b),s.n-s.p)
        if n<=0: return 0
        d=R.urlopen(R.Request(s.u,headers={'Range':f'bytes={s.p}-{s.p+n-1}'})).read(); b[:len(d)]=d; s.p+=len(d); return len(d)
z=zipfile.ZipFile(io.BufferedReader(Web(sys.argv[1]),8<<20)); os.makedirs(sys.argv[2],exist_ok=True)
for q in sys.argv[3:]:
    m,n=q.split('='); t=os.path.join(sys.argv[2],n)
    with z.open(m) as a,open(t+'.part','wb') as b: shutil.copyfileobj(a,b,1<<20)
    os.replace(t+'.part',t); print('fetched',n)
