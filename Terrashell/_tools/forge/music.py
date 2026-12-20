import numpy as np, soundfile as sf, sys
from scipy.signal import fftconvolve, butter, sosfilt, sosfiltfilt
SR=44100; R=np.random.default_rng(5); OUT='/home/claude/game/audio/'
F=lambda m:440*2**((m-69)/12)
def lp(x,f,o=2): return sosfilt(butter(o,min(f,SR*.45),'low',fs=SR,output='sos'),x,axis=0)
def hp(x,f,o=2): return sosfilt(butter(o,f,'high',fs=SR,output='sos'),x,axis=0)
def bp(x,a,b,o=2): return sosfilt(butter(o,[a,b],'band',fs=SR,output='sos'),x,axis=0)
def env(n,a,d,s,r):
    n=int(n); A,D_,Rl=[max(1,int(q*SR)) for q in (a,d,r)]; e=np.full(n+Rl,s,float); k=min(A,n); e[:k]=np.linspace(0,1,A)[:k]; m=min(D_,max(0,n-A)); e[A:A+m]=1+(s-1)*np.linspace(0,1,D_)[:m]; last=e[n-1]; e[n:]=last*np.linspace(1,0,Rl)**2; return e
def wr(name,x,q):
    x=np.asarray(x,np.float32)
    with sf.SoundFile(OUT+name+'.ogg','w',SR,2 if x.ndim>1 else 1,format='OGG',subtype='VORBIS',compression_level=q) as f:
        for i in range(0,len(x),4096): f.write(x[i:i+4096])
class Song:
    def __init__(s,sec): s.n=int(sec*SR); s.d=np.zeros((s.n,2)); s.w=np.zeros((s.n,2))
    def put(s,x,t,g=1.,pan=0.,wet=.3):
        i=int(t*SR); st=np.stack([x*np.cos((pan+1)*np.pi/4),x*np.sin((pan+1)*np.pi/4)],1)*g; idx=(np.arange(len(x))+i)%s.n
        np.add.at(s.d,idx,st*(1-wet*.5)) if len(x)>s.n else s._add(s.d,st*(1-wet*.5),i); s._add(s.w,st*wet,i)
    def _add(s,b,st,i):
        i%=s.n; k=min(len(st),s.n-i); b[i:i+k]+=st[:k]
        if k<len(st): b[:len(st)-k]+=st[k:][:s.n]
    def done(s,name,rt=3.2,g=.8,q=.45):
        n=int(rt*SR); t=np.arange(n)/SR; ir=R.standard_normal((n,2))*np.exp(-t*6.2/rt)[:,None]; ir=lp(ir,5200); ir[:int(.018*SR)]*=np.linspace(0,1,int(.018*SR))[:,None]; ir/=np.sqrt((ir**2).sum(0))
        w3=np.concatenate([s.w[-n:],s.w]); wet=np.stack([fftconvolve(w3[:,c],ir[:,c])[n:n+s.n] for c in (0,1)],1); x=s.d+wet*.9; x=hp(x,28); x=np.tanh(x/np.percentile(np.abs(x),99.7)*.75); x*=g/np.abs(x).max(); wr(name,x,.5); print(name,round(len(x)/SR),'s',flush=True)
def osc(f,n,h,det=0.,vib=0.):
    t=np.arange(int(n))/SR; ph=2*np.pi*f*(1+det)*t+(vib*np.sin(2*np.pi*5.1*t)*np.clip(t-.3,0,1) if vib else 0); return sum(a*np.sin(k*ph+k*k*.7) for k,a in h if f*k<9000)
saw=[(k,1/k) for k in range(1,16)]; soft=[(1,1),(2,.35),(3,.16),(4,.06)]; org=[(1,1),(2,.5),(4,.25),(6,.1)]
def pad(m,d,cut=1100,a=1.6,r=2.5):
    n=(d+r)*SR; x=sum(osc(F(m),n,saw,det) for det in (-.0035,.0012,.0041)); x=lp(x,cut,3); e=env(d*SR,a,1,.85,r); return x[:len(e)]*e[:len(x)]*.16
def strings(m,d,a=.35,r=.7,cut=2600):
    n=(d+r)*SR; x=sum(osc(F(m),n,saw,det,vib=.10) for det in (-.002,.0025)); x=lp(x,cut,2); e=env(d*SR,a,.4,.8,r); k=min(len(x),len(e)); return x[:k]*e[:k]*.2
def piano(m,d=3.,v=1.):
    n=int(min(5,d+2)*SR); t=np.arange(n)/SR; f=F(m); x=sum(a*np.sin(2*np.pi*f*k*np.sqrt(1+.0004*k*k)*t)*np.exp(-t*(1.0+k*.75)*(1+(m-50)*.018)) for k,a in ((1,1),(2,.55*v),(3,.28*v),(4,.16*v),(5,.09*v),(6,.05*v))); x+=lp(R.standard_normal(n),900)*np.exp(-t*70)*.25; x*=np.minimum(1,t/.004); x[-2000:]*=np.linspace(1,0,2000); return x*.42*v
def bell(m,d=4): n=int(d*SR); t=np.arange(n)/SR; f=F(m); return (np.sin(2*np.pi*f*t+1.6*np.exp(-t*3)*np.sin(2*np.pi*f*3.51*t))*np.exp(-t*1.5)+.3*np.sin(2*np.pi*f*2.76*t)*np.exp(-t*3))*np.minimum(1,t/.003)*.25
def pluck(m,d=.8,cut=2600): n=int(d*SR); t=np.arange(n)/SR; x=osc(F(m),n,saw); a=lp(x,cut); b=lp(x,500); k=np.exp(-t*9); return (a*k+b*(1-k))*np.exp(-t*4.5)*np.minimum(1,t/.003)*.3
def bass(m,d): n=int((d+.2)*SR); e=env(d*SR,.02,.3,.7,.2); x=osc(F(m),n,soft)+.25*lp(osc(F(m),n,saw),420); return x[:len(e)]*e[:n]*.42
def choir(m,d,r=3.):
    n=int((d+r)*SR); t=np.arange(n)/SR; x=sum(osc(F(m),n,saw,det,vib=.16) for det in (-.005,.0,.006)); x=bp(x,420,760)*1.2+bp(x,950,1250)*.6+bp(x,2500,2900)*.16+lp(x,300)*.3; e=env(d*SR,2.2,1,.9,r); return x[:len(e)]*e[:n]*.3
def brass(m,d): n=int((d+.35)*SR); t=np.arange(n)/SR; x=osc(F(m),n,saw,0,.05)+osc(F(m),n,saw,.004); k=np.clip(t/.13,0,1)*np.exp(-t*.7); y=lp(x,700)*(1-k)+lp(x,2800)*k; e=env(d*SR,.05,.3,.75,.35); return y[:len(e)]*e[:n]*.26
def kick(): t=np.arange(int(.5*SR))/SR; return np.sin(2*np.pi*(44*t+9*(1-np.exp(-t*28))/2.2))*np.exp(-t*7.5)*1.1
def tom(f=70): t=np.arange(int(.9*SR))/SR; return (np.sin(2*np.pi*(f*t+8*(1-np.exp(-t*22))/3))*np.exp(-t*4.6)+lp(R.standard_normal(len(t)),700)*np.exp(-t*24)*.5)*.9
def snare(): t=np.arange(int(.28*SR))/SR; return (hp(R.standard_normal(len(t)),1400)*np.exp(-t*17)*.4+np.sin(2*np.pi*185*t)*np.exp(-t*22)*.45)
def hat(o=0): t=np.arange(int((.22 if o else .05)*SR))/SR; return hp(R.standard_normal(len(t)),7500)*np.exp(-t*(14 if o else 75))*.2
def clang(f=520): t=np.arange(int(1.6*SR))/SR; return sum(np.sin(2*np.pi*f*q*t)*np.exp(-t*(3+i*1.4)) for i,q in enumerate((1,1.51,2.23,2.94,4.1)))*.12*np.minimum(1,t/.001)
def chordline(s,ch,bar,fn,g,wet,pans=(-.5,.1,.5,-.15),t0=0):
    for i,c in enumerate(ch):
        for j,m in enumerate(c): s.put(fn(m,bar),t0+i*bar,g,pans[j%4],wet)
def emberhold():
    b=60/72; bar=4*b; P=[(57,60,64,67),(53,57,60,64),(48,55,60,64),(55,59,62,67),(57,60,64,69),(53,57,60,65),(50,57,60,65),(52,56,59,64)]; s=Song(bar*32)
    chordline(s,P*4,bar,lambda m,d:pad(m,d,900),.8,.55)
    mel=[(0,76,1.5),(1.5,74,.5),(2,72,2),(4,69,3),(7,72,1),(8,67,1.5),(9.5,72,.5),(10,76,2),(12,74,3.5),(16,76,1.5),(17.5,77,.5),(18,76,1),(19,72,1),(20,69,2),(22,72,2),(24,77,1.5),(25.5,76,.5),(26,74,2),(28,71,3.5)]
    for rep in (0,1,2,3):
        for q,m,d in mel:
            if rep==0 and q<8: continue
            if rep==2: s.put(strings(m-12,d*b),rep*8*bar+q*b,.5,.25,.6)
            else: s.put(piano(m,d*b,.8),rep*8*bar+q*b+R.normal(0,.008),.85,.12,.45)
        for i in range(8):
            c=P[i]
            for k,j in enumerate((0,2,1,3,2,1,3,2)): s.put(piano(c[j],1,.42),(rep*8+i)*bar+k*b/2+R.normal(0,.007),.6,-.3,.45)
            if rep: s.put(bass(c[0]-12 if c[0]>50 else c[0],bar*.9),(rep*8+i)*bar,.55,0,.1)
            if rep==3:
                for k in range(4): s.put(hat(),((rep*8+i)*4+k+.5)*b,.3,.4,.2)
                s.put(kick(),(rep*8+i)*bar,.35,0,.1)
    s.done('m_home',3.4)
def drift():
    b=60/94; bar=4*b; P=[(50,57,62,65),(48,55,60,64),(53,57,60,65),(55,59,62,67),(50,57,62,69),(46,53,58,65),(48,55,60,67),(45,52,57,64)]; s=Song(bar*32)
    chordline(s,P*4,bar,lambda m,d:pad(m,d,700,1.),.75,.5)
    for i in range(32):
        c=[q+12 for q in P[i%8]]; pat=(0,1,2,3,2,1,3,2,0,2,1,3,2,3,1,2)
        for k in range(16):
            if i>=2: s.put(pluck(c[pat[k]]+(12 if k%5==0 else 0),.7,1100+1700*np.sin(np.pi*i/32)),i*bar+k*b/4,.42 if k%4 else .6,np.sin(i*.7+k)*.65,.42)
        if i>=8:
            s.put(bass(P[i%8][0]-12,b*1.4),i*bar,.7,0,.08); s.put(bass(P[i%8][0]-12,b*.7),i*bar+2.5*b,.6,0,.08)
        if 8<=i<30:
            for k in range(4): s.put(kick(),i*bar+k*b,.42 if k%2==0 else .24,0,.06); s.put(hat(k==3),i*bar+(k+.5)*b,.5,.3,.2)
    for rep in (1,3):
        for q,m,d in ((0,74,3),(3,72,1),(4,76,4),(8,77,2),(10,76,2),(12,74,4),(16,81,3),(19,79,1),(20,77,4),(24,76,3),(27,72,1),(28,69,4)): s.put(strings(m,d*b,.25,.9),(rep*8)*bar+q*b,.42,-.15,.6)
    for q in range(0,32,3): s.put(bell(P[q%8][2]+24),q*bar+b*1.5,.35,R.uniform(-.8,.8),.75)
    s.done('m_drift',3.0)
def vast():
    bar=7.5; P=[(36,55,60,67,74),(41,57,60,65,72),(44,56,63,68,72),(43,55,62,67,71),(36,55,63,67,75),(46,58,62,65,74),(39,55,58,67,70),(43,55,60,62,67)]; s=Song(bar*16)
    for i in range(16):
        c=P[i%8]; s.put(bass(c[0],bar),i*bar,.5,0,.3); s.put(pad(c[0]+12,bar,500,3,4),i*bar,.8,0,.6)
        for j,m in enumerate(c[1:]): s.put(choir(m,bar),i*bar,.62 if i>=4 else .4,(-.6,.5,-.2,.3)[j],.8); s.put(pad(m,bar,1500,3,4),i*bar,.35,(.5,-.5,.2,-.2)[j],.7)
        for k in range(3): s.put(bell(int(R.choice(c[2:]))+12,6),i*bar+R.uniform(0,bar),.4,R.uniform(-.9,.9),.9)
        if i>=8 and i%2==0: s.put(strings(c[4],bar*1.6,2.,3.),i*bar,.5,.2,.8)
    s.done('m_vast',6.5)
def battle():
    b=60/132; bar=4*b; s=Song(bar*40); root=[38,38,41,36,38,38,43,45]; tri=[(50,53,57),(50,53,57),(53,57,60),(48,52,55),(50,53,58),(50,53,57),(55,58,62),(57,61,64)]
    for i in range(40):
        r=root[(i//2)%8] if i>=8 else 38; c=tri[(i//2)%8] if i>=8 else tri[0]; loud=i>=8
        for k in range(8):
            m=r+12+(0,0,12,0,3 if c[1]-c[0]==3 else 4,0,7,0)[k]; s.put(strings(m,b*.36,.015,.1,1900),i*bar+k*b/2,.95 if k%4==0 else .7,-.25,.22)
            s.put(strings(m+12,b*.3,.015,.1,2400),i*bar+k*b/2,.28,.35,.25) if loud else None
        s.put(bass(r,bar*.95),i*bar,.34,0,.06)
        for q,f,g in ((0,62,1),(1.5,62,.7),(2,88,.8),(3,62,.75),(3.5,74,.7),(3.75,88,.5)): s.put(tom(f),i*bar+q*b,g*(.42 if loud else .34),(f-74)/40,.35)
        if loud:
            for k in range(4): s.put(kick(),i*bar+k*b,.36 if k%2==0 else .2,0,.05); s.put(hat(),i*bar+(k+.5)*b,1.1,.4,.15)
            s.put(snare(),i*bar+b,.5,.08,.3); s.put(snare(),i*bar+3*b,.55,.08,.3)
        if 16<=i<38 and i%2==0:
            for m in c: s.put(brass(m,b*1.5),i*bar,.62,(m-54)/14,.4); s.put(brass(m,b*.45),i*bar+b*2.5,.5,(m-54)/14,.4); s.put(brass(m+(2 if m==c[2] else 0),b*2.6),i*bar+b*4,.6,(m-54)/14,.4)
    for rep in (3,4):
        for q,m,d in ((0,74,3),(3,77,1),(4,76,2),(6,74,2),(8,77,3),(11,79,1),(12,81,4),(16,82,3),(19,81,1),(20,77,2),(22,74,2),(24,76,4),(28,73,4)): s.put(strings(m,d*b,.06,.4,3400)+0,rep*8*bar+q*b,.75,.1,.45); s.put(brass(m-12,d*b),rep*8*bar+q*b,.4,-.2,.4)
    s.done('m_battle',2.0,.85)
def theme():
    b=60/66; bar=4*b; P=[(45,57,60,64),(41,53,60,65),(48,55,60,64),(43,55,59,62),(45,57,60,64),(41,57,60,65),(38,53,57,62),(40,56,59,64)]; s=Song(bar*24)
    chordline(s,P*3,bar,lambda m,d:pad(m,d,1000,1.4),.75,.6)
    mel=[(0,69,2),(2,76,2),(4,77,3),(7,76,1),(8,72,2),(10,79,2),(12,74,4),(16,76,2),(18,81,2),(20,79,1),(21,77,1),(22,76,2),(24,74,2),(26,77,2),(28,76,2),(30,71,2)]
    for rep in range(3):
        for q,m,d in mel:
            t=rep*8*bar+q*b
            if rep==0: s.put(piano(m,d*b,.9),t,.9,0,.55)
            else: s.put(strings(m,d*b,.3,.8),t,.62,-.1,.55); s.put(strings(m-12,d*b,.3,.8),t,.4,.25,.5); s.put(brass(m-12,d*b),t,.28 if rep==2 else 0,.2,.5)
        for i in range(8):
            c=P[i]; s.put(bass(c[0]-12 if c[0]>40 else c[0],bar*.95),(rep*8+i)*bar,.55 if rep else .3,0,.12)
            for k in range(8): s.put(piano(c[1+(0,1,2,1,2,1,0,1)[k]],1,.38),(rep*8+i)*bar+k*b/2,.5,-.35,.5)
            if rep==2: s.put(tom(58),(rep*8+i)*bar,.6,0,.5); s.put(tom(72),(rep*8+i)*bar+3*b,.35,.2,.5)
            for m in c[1:]:
                if rep: s.put(choir(m,bar*.9,1.5),(rep*8+i)*bar,.3*rep,(m-60)/12,.7)
    s.done('m_theme',4.2)
def deep():
    b=60/80; bar=4*b; P=[(37,56,61,64),(37,57,61,64),(42,57,61,66),(40,56,59,64),(37,56,61,68),(45,57,61,64),(42,54,61,69),(44,56,60,63)]; s=Song(bar*24)
    for i in range(24):
        c=P[i%8]; 
        for j,m in enumerate(c[1:]): s.put(pad(m,bar,520+260*np.sin(i*.5),1.8,2.5),i*bar,.8,(-.5,.0,.5)[j],.55)
        s.put(bass(c[0],bar*.95),i*bar,.8,0,.15); s.put(tom(48),i*bar,.7,0,.5); s.put(tom(48),i*bar+2.5*b,.35,0,.5) if i%2 else None
        for k in range(8):
            if i>=4 and (k*5+i)%8<5: s.put(pluck(c[1+(k+i)%3],.9,900),i*bar+k*b/2,.5,(-1)**k*.5,.55)
        if i>=8 and i%4==0:
            for q,m,d in ((0,68,3),(3,66,1),(4,64,4),(8,69,2),(10,68,2),(12,63,4)): s.put(strings(m,d*b,.5,1.2,1800),i*bar+q*b,.6,.1,.65)
        s.put(clang(R.choice([210,262,330])),i*bar+R.integers(0,8)*b/2,.28,R.uniform(-.8,.8),.8)
    s.done('m_deep',4.5)
def hush():
    b=60/66; bar=4*b; P=[(33,57,60,64),(33,56,60,63),(32,56,59,63),(32,55,59,62),(31,55,58,62),(33,57,58,64)]; s=Song(bar*26)
    for i in range(26):
        c=P[i%6]
        for j,m in enumerate(c[1:]): s.put(choir(m,bar*.95),i*bar+j*.35*b,.55,(-.6,.6,0)[j],.8)
        s.put(bass(c[0],bar*.95),i*bar,.75,0,.3)
        if i>=2:
            for q in (0,.7): s.put(tom(41),i*bar+q*b,.75 if q==0 else .45,0,.6)
        if i>=6 and i%2==0:
            for q,m in ((0,76),(1.5,75),(3,81),(5.5,80)): s.put(bell(m,4.5),i*bar+q*b,.42,(-1)**i*.6,.95)
        if i>=10:
            for k in range(8): s.put(strings(c[0]+24+(0,0,1,0,0,3,1,0)[k],b*.4,.02,.2,1300),i*bar+k*b/2,.42,.25,.35)
        if i>=14 and i%4==2: s.put(brass(c[0]+12,bar*1.4),i*bar,.6,-.2,.6); s.put(clang(98),i*bar,.5,.4,.9)
    s.done('m_hush',5.)
# ---------------- city soundscapes, mono, seamless
def loop(n,x,g=.6): k=int(1.2*SR); x=x.copy(); f=np.linspace(0,1,k); y=x[k:].copy(); y[-k:]=y[-k:]*(1-f)+x[:k]*f; y=np.tanh(y/np.percentile(np.abs(y),99.6)*.7); wr(n,y/np.abs(y).max()*g,.6)
def amb():
    D_=17.2; n=int(D_*SR); t=np.arange(n)/SR; N=lambda:R.standard_normal(n); slow=lambda f,d=.5:1-d+d*np.interp(t,np.arange(0,D_+1/f,1/f),R.random(len(np.arange(0,D_+1/f,1/f))))
    def hits(fn,k,g=1.,lo=.3):
        x=np.zeros(n)
        for q in R.uniform(0,D_-2,k): h=fn(); i=int(q*SR); m=min(len(h),n-i); x[i:i+m]+=h[:m]*R.uniform(lo,1)*g
        return x
    rv=lambda x,r=1.2:fftconvolve(x,R.standard_normal(int(r*SR))*np.exp(-np.arange(int(r*SR))/SR*6/r),)[:n]*.03+x
    murm=sum(bp(N(),f,f*1.5)*slow(R.uniform(3,6),.95)*a for f,a in ((220,1),(400,.8),(650,.5),(900,.35),(1500,.15)) for _ in range(2))
    hum=lambda f:sum(np.sin(2*np.pi*f*k*t+k)*a for k,a in ((1,1),(2,.6),(3,.3),(5,.12)))*slow(1,.2)
    def talk(): d=R.uniform(.5,1.2); m=int(d*SR); q=np.arange(m)/SR; f=R.uniform(110,230)*(1+.12*np.sin(q*R.uniform(8,16))); x=np.sign(np.sin(2*np.pi*np.cumsum(f)/SR)); v=R.uniform(350,800); return (bp(x,v,v*1.5)+.5*bp(x,v*2.6,v*3.4))*np.abs(np.sin(q*R.uniform(9,15)))*np.sin(np.pi*q/d)*.5
    def steam(): m=int(R.uniform(.5,1.4)*SR); return hp(R.standard_normal(m),2500)*np.sin(np.pi*np.linspace(0,1,m))**2*.3
    def chirp(): k=R.integers(2,6); f=R.uniform(2400,4300); return np.concatenate([np.sin(2*np.pi*(f*q+R.uniform(-9000,9000)*q*q))*np.sin(np.pi*q/.09)*.3 for q in [np.arange(int(.09*SR))/SR]*k])
    def weld(): m=int(R.uniform(.3,1.1)*SR); x=hp(R.standard_normal(m),3200)*(R.random(m)>.6)*np.repeat(R.random(m//900+1)>.35,900)[:m]; return x*.35
    def drop(): q=np.arange(int(.12*SR))/SR; return np.sin(2*np.pi*(700*q+5200*q*q))*np.exp(-q*32)*.5
    def beep(): q=np.arange(int(.1*SR))/SR; return np.sin(2*np.pi*R.choice([880,1175,1320,1760])*q)*np.sin(np.pi*q/.1)*.25
    loop('a_home',rv(murm*.9+hits(talk,26,.8)+hits(lambda:clang(R.uniform(500,1100)),9,.6)+hits(steam,4,.6)+lp(N(),180)*.5+hum(55)*.06))
    loop('a_foundry',rv(lp(N(),240)*1.6*slow(2,.5)+bp(N(),300,900)*.35*slow(4,.7)+hits(lambda:clang(R.uniform(180,420)),13,1.6)+hits(steam,7,1.2)+hits(lambda:tom(52),7,.9)+hum(48)*.1))
    loop('a_ice',rv(bp(N(),260,700)*1.1*slow(.6,.9)+bp(N(),900,1500)*.3*slow(.5,.95)+hits(drop,14,.6)+hits(lambda:bell(R.choice([84,88,91,96]),3),7,.5)+hits(lambda:clang(240),3,.5),2.5))
    loop('a_farm',rv(sum(np.sin(2*np.pi*f*t)*(np.sin(2*np.pi*r*t)>.2)*.035 for f,r in ((4100,17),(4600,21),(3800,14)))*slow(1,.5)+hits(chirp,16,.6)+bp(N(),300,800)*.3*slow(.5,.8)+hits(talk,5,.5)+lp(N(),200)*.2))
    loop('a_garden',rv(bp(N(),500,5200)*.55*slow(5,.12)+lp(N(),500)*.8+hits(chirp,18,.7)+hits(lambda:bell(R.choice([72,76,79,84]),3),4,.35)+hits(talk,6,.4),2.))
    loop('a_energy',rv(hum(60)*.5+hum(120.7)*.22+np.sin(2*np.pi*480*t)*.05*slow(4,.8)+hits(weld,8,.7)+lp(N(),200)*.5))
    loop('a_research',rv(hits(beep,30,.8)+hum(98)*.13+murm*.22+hits(talk,7,.45)+bp(N(),300,1100)*.18+hits(drop,4,.4)))
    loop('a_shipyard',rv(hits(weld,14,1.)+hits(lambda:clang(R.uniform(150,320)),11,1.5)+lp(N(),260)*.9*slow(1,.4)+hum(52)*.12+hits(talk,9,.6),2.4))
    loop('a_mining',rv(lp(N(),170)*1.7*slow(1,.5)+bp(N(),200,620)*.5*(np.sin(2*np.pi*7*t)>0)*slow(.4,.95)+hits(lambda:clang(R.uniform(420,800)),12,.8)+hits(lambda:tom(44),5,1.1)+hits(talk,5,.5)))
    loop('a_military',rv(hits(lambda:np.concatenate([tom(90)[:int(.2*SR)]*.6]*4),7,.7,.6)+murm*.3+hits(talk,12,.8)+hum(62)*.12+lp(N(),220)*.6+hits(beep,6,.5)))
    loop('a_nemesis',rv(hum(41)*.4+hum(43.5)*.35+lp(N(),140)*1.2*slow(.6,.7)+hits(lambda:clang(96),5,2.2)+hits(steam,4,.6),3.2))
    loop('a_space',rv(lp(N(),95,3)*3*slow(.3,.6)+hum(36)*.18+bp(N(),900,1300)*.05*slow(.2,.98),3))
    e=hum(64)*.5+lp(N(),420)*1.3+bp(N(),700,1600)*.2*slow(6,.4); loop('l_engine',e); loop('l_mine',hum(150)*.4+bp(N(),1500,4200)*.6*(np.sin(2*np.pi*31*t)*.4+.6)+hum(301)*.15); loop('l_gate',sum(np.sin(2*np.pi*f*t+3*np.sin(2*np.pi*.2*t*k))*.4 for k,f in enumerate((82,123.5,165,247)))*slow(1,.4)+bp(N(),300,900)*.4*slow(.5,.8))
def one(n,x,g=.8): x=x/np.abs(x).max()*g; x[-400:]*=np.linspace(1,0,400); wr(n,x,.5)
def sfx():
    v=lambda x,r=1.4,g=.05:np.pad(x,(0,int(r*SR)))+g*np.pad(fftconvolve(x,R.standard_normal(int(r*SR))*np.exp(-np.arange(int(r*SR))/SR*6/r)),(0,1))[:len(x)+int(r*SR)]
    q=np.arange(int(2.6*SR))/SR; w=sum(np.sin(2*np.pi*np.cumsum(f*(1+2.2*(q/2.6)**2))/SR) for f in (70,104,141))*np.sin(np.pi*q/2.6)**1.3+bp(R.standard_normal(len(q)),200,3000)*np.sin(np.pi*q/2.6)**3*1.5; one('warp',v(w,2.))
    q=np.arange(int(.35*SR))/SR; one('shield',v((np.sin(2*np.pi*(1300*q-900*q*q))*.6+hp(R.standard_normal(len(q)),3000)*.4)*np.exp(-q*13),.5),.7)
    q=np.arange(int(.9*SR))/SR; one('cannon',v((lp(R.standard_normal(len(q)),900)*np.exp(-q*9)*2.4+np.sin(2*np.pi*(52*q+6*(1-np.exp(-q*18))))*np.exp(-q*5))),.85)
    q=np.arange(int(3.2*SR))/SR; one('bigboom',v((lp(R.standard_normal(len(q)),320)*np.exp(-q*1.7)*3+np.sin(2*np.pi*(33*q+7*(1-np.exp(-q*9))))*np.exp(-q*2)*1.4+bp(R.standard_normal(len(q)),800,3500)*np.exp(-q*8)*.8),2.),.95)
    def seq(ns,fn,st,r=1.5): x=np.zeros(int((len(ns)*st+3.)*SR)); [x.__setitem__(slice(int(i*st*SR),int(i*st*SR)+len(h)),x[int(i*st*SR):int(i*st*SR)+len(h)]+h) for i,h in ((i,fn(m)) for i,m in enumerate(ns))]; return v(x,r)
    one('build',seq((60,67,72,76),lambda m:piano(m,1,.9)+np.pad(bell(m+12,1.5),(0,max(0,len(piano(m,1,.9))-int(1.5*SR))))[:len(piano(m,1,.9))]*.6,.11)); one('event',seq((76,83),lambda m:bell(m,2.2),.16),.6); one('good',seq((67,71,74,79),lambda m:bell(m,2.),.09),.6); one('research',seq((69,74,78,81,86),lambda m:bell(m,2.4),.1),.65)
    h=np.zeros(int(3.6*SR)); 
    for i,m in enumerate((45,45)): b_=sum(brass(m+k,1.1) for k in (0,7,12)); j=int(i*1.4*SR); h[j:j+len(b_)]+=b_
    one('alert',v(h,2.2),.85); tr=np.zeros(int(6.5*SR))
    for t0,ms,d in ((0,(60,64,67),.3),(.35,(60,64,67),.2),(.6,(65,69,72),.5),(1.2,(67,71,74),.5),(1.8,(72,76,79,84),2.6)):
        for m in ms: b_=brass(m,d)+strings(m,d,.05,.5)[:len(brass(m,d))] if len(strings(m,d,.05,.5))>=len(brass(m,d)) else brass(m,d); j=int(t0*SR); tr[j:j+len(b_)]+=b_
    one('victory',v(tr,3.),.9); one('salvage',v(sum(np.pad(clang(f),(int(o*SR),int((1-o)*SR))) for f,o in ((310,0),(470,.18),(230,.4))),1.2),.7)
    q=np.arange(int(.09*SR))/SR; one('select',np.sin(2*np.pi*(620*q+1800*q*q))*np.sin(np.pi*q/.09),.35); one('order',np.concatenate([np.sin(2*np.pi*f*q)*np.sin(np.pi*q/.09) for f in (660,880)]),.35)
def sfx2():
    v=lambda x,r=1.4,g=.05:np.pad(x,(0,int(r*SR)))+g*np.pad(fftconvolve(x,R.standard_normal(int(r*SR))*np.exp(-np.arange(int(r*SR))/SR*6/r)),(0,1))[:len(x)+int(r*SR)]
    q=np.arange(int(4.2*SR))/SR; x=sum(np.sin(2*np.pi*np.cumsum(f*(1-.28*(q/4.2)**1.5+.006*np.sin(2*np.pi*(3.1+i)*q)))/SR)*(.9**i) for i,f in enumerate((196,207.6,293.7,392,415)))*np.sin(np.pi*np.clip(q/4.2,0,1))**.8
    x+=bp(R.standard_normal(len(q)),300,1400)*np.sin(np.pi*q/4.2)**4*1.2; one('hush',v(x,3.,.07),.8)
    t=np.zeros(int(1.1*SR))
    for i,(o,m) in enumerate(((0,88),(.07,93),(.13,91),(.22,100))): h=bell(m,.8); j=int(o*SR); t[j:j+len(h)]+=h[:len(t)-j]
    one('trade',v(t,.8),.5)
    w=np.zeros(int(5.5*SR))
    for o,ms in ((0,(48,55,60)),(1.1,(53,60,65)),(2.2,(55,62,67,71)),(3.3,(60,67,72,76))):
        for m in ms: h=choir(m,1.5,1.)+0; j=int(o*SR); n=min(len(h),len(w)-j); w[j:j+n]+=h[:n]; h=bell(m+24,2.); n=min(len(h),len(w)-j); w[j:j+n]+=h[:n]*.5
    one('work',v(w,2.5),.8)
def radio():
    q=np.arange(int(.34*SR))/SR; x=bp(R.standard_normal(len(q)),900,3200)*np.exp(-q*16)*.8+np.sin(2*np.pi*1180*q)*np.exp(-((q-.07)/.028)**2)*.5+np.sin(2*np.pi*880*q)*np.exp(-((q-.15)/.028)**2)*.4+bp(R.standard_normal(len(q)),1200,2600)*np.exp(-((q-.27)/.02)**2)*.35; one('radio',x,.5)
def feel():
    q=np.arange(int(.05*SR))/SR; one('hover',np.sin(2*np.pi*1500*q)*np.exp(-q*110)+.25*np.sin(2*np.pi*2900*q)*np.exp(-q*150),.4)
    q=np.arange(int(.3*SR))/SR; one('hit',bp(R.standard_normal(len(q)),500,3400)*np.exp(-q*34)+np.sin(2*np.pi*210*q*np.exp(-q*3))*np.exp(-q*20)*.8+.3*np.sin(2*np.pi*1370*q)*np.exp(-q*26),.6)
    q=np.arange(int(.42*SR))/SR; e=lambda o,f:(q>=o)*np.sin(2*np.pi*f*(q-o))*np.exp(-np.clip(q-o,0,9)*22); one('attack',e(0,330)+e(0,495)*.6+e(.11,440)+e(.11,660)*.6,.6)
for f in (sys.argv[1].split(',') if len(sys.argv)>1 else 'emberhold drift vast battle theme deep amb sfx'.split()): globals()[f]()
