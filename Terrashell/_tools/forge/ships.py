from parts import *
LEN=dict(fighter=3.2,scout=5.,corvette=8.,frigate=14.,cruiser=24.,flagship=40.,freighter=12.,miner=8.)
# nose toward +z ; y up
def wedge(k,y,z0,z1,w0,w1,h0,h1,m='hull',ch=.28,u=0.):
    """faceted hull segment, octagonal section, from z0 to z1"""
    def sec(w,h,z,yo): c=min(w,h)*ch; return [(-w/2,-h/2+c+yo,z),(-w/2+c,-h/2+yo,z),(w/2-c,-h/2+yo,z),(w/2,-h/2+c+yo,z),(w/2,h/2-c+yo,z),(w/2-c*1.5,h/2+yo,z),(-w/2+c*1.5,h/2+yo,z),(-w/2,h/2-c+yo,z)]
    n=max(1,int(abs(z1-z0)/.7)) if k.lod==0 else 1
    R_=[sec(w0+(w1-w0)*i/n,h0+(h1-h0)*i/n,z0+(z1-z0)*i/n,y+u*i/n) for i in range(n+1)]
    for a,b in zip(R_[:-1],R_[1:]):
        for i in range(8):
            j=(i+1)%8; p=np.array([a[i],a[j],b[j],b[i]]); c=np.cross(p[1]-p[0],p[3]-p[0]); 
            if np.linalg.norm(c)<1e-6: c=np.cross(p[2]-p[1],p[3]-p[2])
            ctr=p.mean(0)-np.array([0,y,p.mean(0)[2]]); c=c if c@ctr>0 else -c
            # 3x3 grid for baking
            g=2 if k.lod==0 else 1; s,t=np.meshgrid(np.linspace(0,1,g+1),np.linspace(0,1,g+1),indexing='ij'); s=s.reshape(-1,1);t=t.reshape(-1,1); q=(p[0]*(1-s)+p[1]*s)*(1-t)+(p[3]*(1-s)+p[2]*s)*t
            k.add(q,np.tile(c,(len(q),1)),grid(g,g),m)
    for sct,sg in ((R_[0],-1),(R_[-1],1)): k.add(np.array(sct),np.tile([0,0,sg*np.sign(z1-z0)],(8,1)),[[0,i,i+1] for i in range(1,7)],m)
def engine(k,x,y,z,r,g='blueg',h='blueh',c='#58a8ff'):
    with k.at(x,y,z): k.lathe(0,0,0,[(0,r*1.2),(r*.95,r*1.1),(r*1.1,r*.8),(r*1.1,-r*.2),(r*1.2,-r*.3),(r*1.2,-r*.7),(r,-r*1.1),(r*.85,-r*1.1),(r*.7,-r*.1),(0,0)],'gun',20,rx=90); k.cyl(0,0,-r*.15,r*.72,.02+r*.05,g,18,b=0,rx=90); k.cyl(0,0,-r*.25,r*.42,.02+r*.05,h,14,b=0,rx=90); k.light(0,0,-r*1.8,c,2.2*r*r)
    k.paths.append(('engine',False,np.array([[x,y,z-r*1.1],[r,0,0]])))
def greeble(k,x0,x1,z0,z1,y,n,s=.3,ms=('hulld','gun','hull','bronze')):
    r=k.rng
    for _ in range(n):
        x,z=r.uniform(x0,x1),r.uniform(z0,z1); t=r.random(); a=s*r.uniform(.5,1.3)
        if t<.6: k.box(x,y,z,a,a*r.uniform(.25,.7),a*r.uniform(.7,2.),r.choice(ms),a*.08)
        elif t<.75: k.cyl(x,y,z,a*.3,a*.5,r.choice(ms),10)
        elif t<.9: k.tube([(x,y,z),(x,y+a*.3,z),(x,y+a*.3,z+a*2),(x,y,z+a*2)],a*.1,'copper',6,fillet=a*.2)
        else: [k.box(x,y,z+i*a*.3,a,a*.16,a*.12,'dark',0) for i in range(4)]
def ports(k,x,y,z0,z1,n,s=.1,m='win'):
    for sx in (-1,1):
        for i in range(n):
            if k.rng.random()<.8: k.box(sx*x,y,z0+(z1-z0)*i/max(1,n-1),s*.6,s,s*1.7,m,0)
def plates(k,w,y,z0,z1,n,h,m=('hull','hullg','hulld')):
    for sx in (-1,1):
        for i in range(n):
            L=(z1-z0)/n; k.box(sx*w,y-h/2,z0+L*(i+.5),.12*h+.04,h*k.rng.uniform(.6,1.),L*.9,k.rng.choice(m),.03*h+.01)
def gun(k,x,y,z,s=.5,n=2,ry=0,rz=0):
    with k.at(x,y,z,ry,rz=rz,sc=s):
        k.cyl(0,0,0,.55,.2,'dark',16); k.box(0,.2,-.05,.9,.42,1.05,'hullg',.1,taper=.78)
        for i in range(n): q=(i-(n-1)/2)*.34; k.cyl(q,.42,.4,.085,1.5,'gun',8,rx=90); k.cyl(q,.42,1.6,.12,.35,'dark',8,rx=90)
def eng(v): return dict(g='redg',h='hotw',c='#ff4a20') if v else {}
def sw(k,v):
    if v: k.swap.update(hull='nhull',hulld='nhulld',hullg='nred',bronze='nred',win='redg',winh='redg',brass='nred',cream='nhull',slate='nhulld',yellow='nred')
def fighter(k,v=0):
    sw(k,v); wedge(k,0,-1.1,.5,.62,.6,.46,.44,'hull'); wedge(k,0,.5,1.6,.6,.16,.44,.14,'hullg',u=-.05); k.box(0,.16,.35,.3,.2,.7,'black',.07,taper=.6); k.box(0,.26,.66,.2,.08,.05,'win',0)
    for sx in (-1,1):
        k.box(sx*.62,-.06,-.4,.8,.1,.9,'hull',.03,rz=-sx*8); k.box(sx*1.02,-.2,-.35,.12,.24,1.5,'hullg',.03); k.cyl(sx*1.02,-.1,.4,.05,.8,'gun',8,rx=90); k.box(sx*.3,.2,-.8,.08,.42,.5,'hulld',.02,rz=-sx*18); engine(k,sx*.24,0,-1.15,.2,**eng(v)); k.box(sx*.42,.05,.2,.12,.22,.6,'hulld',.02)
    greeble(k,-.2,.2,-.9,0,.22,6,.14)
def scout(k,v=0):
    sw(k,v); wedge(k,0,-1.7,.6,1.15,1.05,.8,.72,'hull'); wedge(k,-.02,.6,1.7,1.05,.62,.72,.46,'hullg'); wedge(k,-.04,1.7,2.4,.62,.26,.46,.2,'hulld'); wedge(k,.5,-.7,.9,.62,.46,.42,.26,'hullg'); 
    with k.at(0,.5,.86,rx=-38): k.box(0,-.08,.0,.4,.17,.06,'win',0); k.box(0,-.12,.02,.04,.32,.07,'dark',0)
    for sx in (-1,1):
        k.box(sx*.28,.54,.4,.04,.07,.42,'win',0); k.box(sx*.85,-.02,-.6,.7,.16,1.5,'hull',.04,rz=-sx*6); wedge_s(k,sx*1.28,-.1,-1.9,.5,.46,'hullg'); engine(k,sx*1.28,-.1,-1.95,.27,**eng(v)); engine(k,sx*.3,.02,-1.78,.2,**eng(v)); k.box(sx*.6,.2,.3,.1,.3,1.2,'hulld',.03); k.box(sx*.5,-.4,-.2,.12,.14,1.9,'hulld',.02); gun(k,sx*.62,-.42,.7,.26,1,rz=0)
        k.box(sx*.5,.06,1.1,.06,.05,.14,'win',0); k.cyl(sx*.16,-.05,2.2,.03,.7,'steel',6,rx=90)
    plates(k,.6,.05,-1.5,.5,4,.42); ports(k,.67,.08,-1.3,.4,6,.07); greeble(k,-.42,.42,-1.6,-.8,.4,12,.22); greeble(k,-.2,.2,-.6,.4,.7,6,.14); dish(k,-.05,.72,-.95,.26,20); antenna(k,.22,.6,-1.2,.9); antenna(k,-.25,.6,-1.3,.6)
def wedge_s(k,x,y,z0,z1,w,m):
    with k.at(x,0,0): wedge(k,y,z0,z1*.4,w,w,w*.95,w*.95,m); wedge(k,y,z1*.4,z1,w,w*.4,w*.95,w*.4,'hulld')
def bow(k,W,H,L,b,c,z1):
    '''blunt split prow: dark core, armoured jaws, stacked deck plates'''
    e=z1-L*.045; s=H*.22
    wedge(k,-.06*H,c,e,W*.60,W*.40,H*.56,H*.34,'hulld',u=-H*.05)
    k.box(0,-H*.2,e,W*.3,H*.2,L*.03,'black',.02); ports(k,W*.06,-H*.1,e+L*.016,e+L*.017,1,s*.25)
    for sx in (-1,1):
        ang=-sx*math.degrees(math.atan2(W*.10,e-c))
        with k.at(sx*W*.27,-H*.08,(c+z1)/2,ry=ang): k.box(0,-H*.26,0,W*.12,H*.46,(z1-c)*1.02,'hull',H*.05,taper=.8); n=5; [k.box(sx*W*.055,-H*.2+H*.02*(i%2),-(z1-c)*.5+(z1-c)*(i+.5)/n,W*.06,H*.34,(z1-c)/n*.86,('hullg','hull','hulld')[i%3],H*.03) for i in range(n)]; [k.box(sx*W*.09,-H*.02,-(z1-c)*.42+i*(z1-c)*.1,.02+W*.01,s*.16,s*.3,'win',0) for i in range(8) if k.rng.random()<.6]
        ang=-sx*math.degrees(math.atan2(W*.13,c-b))
        with k.at(sx*W*.36,0,(b+c)/2,ry=ang): n=5; [k.box(sx*W*.04,-H*(.3-.02*i),-(c-b)*.5+(c-b)*(i+.5)/n,W*.09,H*.5,(c-b)/n*.88,('hull','hullg','hull','hulld','hullg')[i],H*.04) for i in range(n)]
    for i in range(4): z=c+(e-c)*(i+.4)/4; k.box(0,H*(.16-.045*i),z,W*(.5-.06*i),H*.12,(e-c)/4*.9,('hullg','hull','hulld','hull')[i],H*.03,taper=.86)
    greeble(k,-W*.16,W*.16,c,e,H*.2,int(6+L*.4),s*.35)
def nogun(*a): pass
def capital(k,L,W,H,v=0,tiers=3,guns=4,eng_n=2,station=False):
    """long brutalist warship from the late-game art"""
    z0,z1=-L/2,L/2; a=z0+L*.16; b=z0+L*.62; c=z0+L*.82
    wedge(k,0,z0,a,W*.86,W,H*.8,H,'hulld'); wedge(k,0,a,b,W,W*.88,H,H*.88,'hull'); wedge(k,-.02*H,b,c,W*.88,W*.62,H*.88,H*.6,'hullg',u=-H*.04); bow(k,W,H,L,b,c,z1)
    s=H*.22
    # armour bands and stepped superstructure
    n=max(4,int(L/2.2)); plates(k,W*.5,H*.12,a,b,n,H*.4); plates(k,W*.49,-H*.24,a,b,max(3,n-2),H*.3,('hulld','hull','gun'))
    for i in range(n):
        z=a+(b-a)*(i+.5)/n; k.box(0,H*.42,z,W*k.rng.uniform(.66,.82),H*.14,(b-a)/n*.86,k.rng.choice(['hull','hullg','hulld']),H*.03)
        if i%2: k.box(0,-H*.58,z,W*.5,H*.16,(b-a)/n*.7,'hulld',H*.03)
    for i in range(3):
        for sx in (-1,1):
            z=b+(c-b)*(i+.5)/3; w=W*(.88-.26*(i+.5)/3); k.box(sx*w*.36,H*(.36-.05*i),z,w*.24,H*.12,(c-b)/3*.85,'hullg' if i%2 else 'hull',H*.025,rz=-sx*18)
    bz=z0+L*.27; y=H*.5
    for i in range(tiers): w=W*(.6-.13*i); d=L*(.24-.05*i); h=H*(.26 if i else .3); k.box(0,y,bz-i*L*.015,w,h,d,('hullg','hull','hullg','hull')[i],H*.04,taper=.88); ports_(k,w*.47,y+h*.45,bz-i*L*.015-d*.38,bz-i*L*.015+d*.38,int(d/(s*.55)),s*.22); k.box(0,y+h*.35,bz-i*L*.015+d*.5-.01,w*.6,h*.3,.04,'winh' if i==tiers-1 else 'win',0); greeble(k,-w*.4,w*.4,bz-d*.5,bz-d*.1,y+h,4,s*.5); y+=h
    dish(k,W*.1,y,bz-L*.05,s*.8,30); antenna(k,-W*.1,y,bz-L*.04,H*.9); antenna(k,0,y,bz+L*.02,H*.55); antenna(k,W*.05,y,bz-L*.02,H*.7); k.box(-W*.08,y,bz+L*.03,s*.7,s*.5,s*.7,'hulld',s*.06)
    for yy in (-H*.1,H*.02,H*.3): ports(k,W*.505,yy,a,b,int(L/(s*1.1)),s*.16)
    ports(k,W*.36,0,b+L*.03,c,int(L/(s*4)),s*.15)
    for i in range(guns):
        z=z0+L*(.45+.36*i/max(1,guns-1)); w=s*(1.5-.4*i/guns); (gun if v else nogun)(k,0,H*(.49-.10*max(0,(i/max(1,guns-1)-.45))*2),z,w,2 if i%2 else 3)
        for sx in (-1,1): gun(k,sx*W*.47,H*.16 ,z0+L*(.24+.36*i/max(1,guns-1)),w*.55,2,ry=sx*35,rz=-sx*60)
    greeble(k,-W*.36,W*.36,a-L*.1,a+L*.06,H*.46,int(8+L*.5),s*.7); greeble(k,-W*.32,W*.32,a,b,H*.54,int(L*1.2),s*.4)
    for sx in (-1,1):
        with k.at(sx*W*.5,0,0,rz=-sx*90): greeble(k,-H*.2,H*.2,a,b,0.02,int(L*.9),s*.45)
        k.tube([(sx*W*.53,-H*.02,a-L*.08),(sx*W*.53,-H*.02,b)],s*.14,'copper',6); k.box(sx*W*.62,-H*.06,z0+L*.17,W*.26,H*.5,L*.2,'hull',H*.05); plates(k,W*.75,-H*.02+H*.1,z0+L*.09,z0+L*.25,3,H*.3)
        engine(k,sx*W*.62,H*.16-.06*H,z0+L*.055,H*.2,**eng(v))
    if eng_n==2: [engine(k,sx*W*.22,0,z0-.0,H*.25,**eng(v)) for sx in (-1,1)]
    else: [engine(k,sx*W*.24,yy,z0,H*.19,**eng(v)) for sx in (-1,1) for yy in (-H*.2,H*.2)]; engine(k,0,0,z0-.1,H*.13,**eng(v))
    k.cyl(W*.1,-H*.02,z1-L*.07,s*.06,L*.12,'steel',6,rx=90); k.cyl(-W*.06,-H*.02,z1-L*.07,s*.04,L*.09,'steel',6,rx=90); k.box(0,H*.02,c+L*.02,W*.3,H*.1,L*.1,'hulld',H*.02)
    for i in range(3): k.light(0,H*.95,z0+L*(.2+.2*i),'#ffb860',.25*H*H)
def ports_(k,x,y,z0,z1,n,s): ports(k,x,y,z0,z1,max(2,n),s)
def corvette(k,v=0): sw(k,v); capital(k,8.,1.7,1.2,v,2,2,2)
def frigate(k,v=0,station=False): sw(k,v); capital(k,14.,2.5,1.9,v,3,3,2)
def cruiser(k,v=0):
    sw(k,v); capital(k,24.,3.9,3.0,v,3,4,2)
    for sx in (-1,1):
        k.box(sx*2.5,-.5,2.5,1.1,1.5,7.,'hulld',.14); k.box(sx*3.06,-.2,2.5,.08,.8,5.4,'black',0); k.box(sx*3.1,.75,2.5,.05,.06,5.,'win',0); [k.cyl(sx*2.5+q,-.1,5.9,.2,.35,'dark',12,rx=90) for q in (-.25,.25)]; gun(k,sx*2.5,1.0,1.,.6,2); gun(k,sx*2.5,1.0,3.6,.6,2)
def flagship(k,v=0):
    sw(k,v); capital(k,40.,6.6,5.0,v,4,5,4)
    for sx in (-1,1): k.box(sx*3.6,-.3,-2,1.4,2.2,12,'hulld',.2); k.box(sx*4.32,-.1,-2,.1,1.2,9.6,'black',0); [k.box(sx*4.36,-.0,-6+i*1.6,.08,.9,.12,'hullg',0) for i in range(6)]; k.box(sx*4.38,1.0,-2,.06,.08,9.,'win',0); k.light(sx*5.4,0,-2,'#ffb050',5)
def freighter(k,v=0):
    sw(k,v); r=k.rng; k.box(0,-.25,0,.7,.5,9,'gun',.06); wedge(k,.1,3.6,5.6,1.7,1.2,1.5,.9,'hullg'); k.box(0,.8,4.0,1.1,.5,1.1,'hull',.08,taper=.85); k.box(0,.95,4.57,.8,.2,.04,'winh',0); ports(k,.8,.2,3.8,5,5,.1)
    for i in range(4):
        for sx in (-1,1):
            for yy in (-.75,.1): k.box(sx*.85,yy,2.5-i*1.6,.95,.8,1.45,r.choice(['rust','teal','yellow','hull','green','red']),.04); [k.box(sx*1.34,yy+.05,2.5-i*1.6-.6+j*.24,.05,.7,.06,'dark',0) for j in range(6)]
    wedge(k,0,-5.6,-3.8,1.9,2.0,1.5,1.6,'hulld'); [engine(k,sx*.5,0,-5.65,.4) for sx in (-1,1)]; greeble(k,-.7,.7,-5.4,-4,.75,12,.3); antenna(k,.3,1.3,3.7,1.)
def gate(k):
    """ruined ring"""
    k.swap.update(hull='nhull'); r=k.rng; R_=60; k.cell=[3,5,9][k.lod]
    for i in range(46):
        a=math.radians(8+i*3.9); p=np.array([math.cos(a)*R_,math.sin(a)*R_,0])
        with k.at(*p,rz=math.degrees(a)):
            k.box(0,-2.1,0,7,4.2,9,'hulld',.3); k.box(3.8,-1.7,0,1.2,3.4,7,'gun',.2); k.box(-3.8,-1.7,0,1.2,3.4,10,'nhulld',.2); [k.box(r.uniform(-3,3),-2,sz*4.7,r.uniform(1,3),r.uniform(1,4),r.uniform(.6,1.6),r.choice(['gun','hulld','nhulld']),.1) for sz in (-1,1) for _ in range(3)]; 
            if i%5==0: k.box(-4.5,-.3,3,.2,.5,1.2,'wind',0)
        if r.random()<.3: k.box(p[0]+r.uniform(-9,9),p[1]+r.uniform(-9,9),r.uniform(-8,8),r.uniform(1,4),r.uniform(1,3),r.uniform(1,4),'hulld',.2,ry=r.uniform(0,90),rz=r.uniform(0,90))
def asteroid(k):
    n=3; r=np.random.default_rng(k.rng.randrange(999)); seg=[64,28,12][k.lod]; t=np.linspace(0,math.pi,seg//2+1); a=np.linspace(0,2*math.pi,seg+1); T_,A_=np.meshgrid(t,a,indexing='ij'); d=np.stack([np.sin(T_)*np.cos(A_),np.cos(T_),np.sin(T_)*np.sin(A_)],-1).reshape(-1,3); h=np.ones(len(d))
    for o in range(26): c=r.standard_normal(3); c/=np.linalg.norm(c); q=d@c; w=r.uniform(.3,.9); h+= (r.uniform(-.16,.12))*np.clip((q-(1-w))/w,0,1)**(1 if o%2 else .6)
    for o in range(60): c=r.standard_normal(3); c/=np.linalg.norm(c); h-=.06*np.exp(-((1-d@c)/.02))
    P=d*h[:,None]*np.array([1.2,.85,1.]); idx=grid(seg//2,seg); g=np.cross(P[idx[:,1]]-P[idx[:,0]],P[idx[:,2]]-P[idx[:,0]]); s=np.sign((g*P[idx[:,0]]).sum(1)); g*=s[:,None]; q=P[idx].reshape(-1,3); k.add(q,np.repeat(g+1e-9,3,0),np.arange(len(q)).reshape(-1,3),'rock')
def miner(k,v=0):
    sw(k,v); wedge(k,0,-2.6,.4,1.7,1.6,1.3,1.2,'hull'); wedge(k,.05,.4,1.7,1.6,1.1,1.2,.8,'yellow'); k.box(0,.62,.75,.9,.5,.9,'hulld',.08,taper=.8); k.box(0,.74,1.2,.66,.22,.06,'winh',0)
    for sx in (-1,1):
        for i in range(3): k.box(sx*1.25,-.35,-.4-i*.85,.85,.95,.74,('rust','yellow','rust')[i],.07); k.box(sx*1.69,-.2,-.4-i*.85,.05,.5,.5,'dark',0); k.ball(sx*1.2,.6,-.4-i*.85,.26,'rock' if i%2 else 'brass',7)
        truss(k,(sx*.8,-.2,1.2),(sx*1.0,-.25,3.1),.26,'bronze',.05); k.cyl(sx*1.0,-.25,3.1,.3,.3,'dark',14,rx=90); k.lathe(sx*1.0,-.25,3.4,[(0,0),(.26,0),(.16,.3),(.05,.6),(0,.62)],'steel',10,rx=90); k.box(sx*1.0,.02,3.0,.12,.08,.2,'lamp',0); engine(k,sx*.5,-.1,-2.7,.34)
    k.cyl(0,-.62,1.6,.14,1.,'gun',10,rx=90); k.cyl(0,-.62,2.55,.1,.06,'hotw',10,rx=90); k.box(0,.66,-1.2,1.1,.2,2.2,'hulld',.05); greeble(k,-.5,.5,-2.3,-.2,.84,14,.26); antenna(k,.3,1.1,.6,.9); plates(k,.86,.15,-2.4,.3,4,.4); [k.box(sx*.4,1.14,.8,.1,.08,.1,'fire',0) for sx in (-1,1)]
def hulk(k):
    '''broken half of a dead battleship'''
    k.swap.update(win='dark',winh='dark',wind='dark',blueg='black',blueh='black',redg='dark',hullg='rust',lamp='dark'); capital(k,40.,6.6,5.0,0,4,5,4); r=k.rng
    for i in range(70): a=r.uniform(0,6.28); k.box(math.cos(a)*3.4,math.sin(a)*2.6,r.uniform(-19,19),r.uniform(.3,2.2),r.uniform(.2,1.4),r.uniform(.4,3),r.choice(['rust','dark','hulld','gun']),.05,ry=r.uniform(0,90),rz=r.uniform(0,90))
    for i in range(26): q=(r.uniform(-9,9),r.uniform(-6,8),r.uniform(-24,24)); k.box(*q,r.uniform(.3,2),r.uniform(.2,1),r.uniform(.4,2.4),'hulld',.05,ry=r.uniform(0,90),rz=r.uniform(0,90))
def berg(k):
    r=k.rng
    for i in range(22): a=r.uniform(0,6.28); d=r.uniform(0,6); h=r.uniform(5,17)*(1-d/10); crystal(k,math.cos(a)*d,-3,math.sin(a)*d,h*.13,h,math.degrees(math.sin(a)*d*.06),-math.degrees(math.cos(a)*d*.06)); crystal(k,math.cos(a)*d*.8,-2,math.sin(a)*d*.8,h*.1,h*.6,180+r.uniform(-25,25),r.uniform(-25,25))
    for i in range(40): a=r.uniform(0,6.28); d=r.uniform(1,8); rockm(k,math.cos(a)*d,r.uniform(-4,-1),math.sin(a)*d,r.uniform(.8,2.6),r.choice(['rock','snow','rockd']))
def monolith(k):
    r=k.rng; k.cell=3
    k.box(0,-40,0,14,80,5,'black',.3)
    for i in range(90): y=r.uniform(-38,38); x=r.uniform(-6,6); s=r.choice((-1,1)); k.box(x,y,s*2.5,r.uniform(.5,4),r.uniform(.3,3),.5,r.choice(['nhulld','dark','black']),.08)
    for i in range(15): k.box(0,-36+i*5,2.62,r.uniform(1,9),.14,.1,'cyang',0)
def scaffold(k):
    '''unfinished megastructure'''
    r=k.rng; k.cell=3
    for i in range(4):
        for j in range(3): truss(k,(-30+i*20,-20+j*20,0),(-30+i*20,-20+j*20,44),3.,'rust',.5)
    for z in (0,22,44):
        for j in range(3): truss(k,(-32,-20+j*20,z),(34,-20+j*20,z),2.6,'bronze',.5)
        for i in range(4): truss(k,(-30+i*20,-22,z),(-30+i*20,22,z),2.6,'bronze',.5)
    for i in range(30): k.box(r.uniform(-30,30),r.choice((-20,0,20))+1.4,r.uniform(0,44),r.uniform(3,9),r.uniform(1,5),r.uniform(3,9),r.choice(['hulld','hull','plated','rust']),.2); 
    for i in range(50): k.box(r.uniform(-30,30),r.choice((-20,0,20))+1.6,r.uniform(0,44),.5,.5,.5,'lamp',0)
    for i in range(3): crane(k,-20+i*20,20,22,14,12,ry=i*100)
def halo(k):
    n=60; k.cell=3
    for i in range(n):
        a=360*i/n
        with k.at(math.cos(math.radians(a))*50,math.sin(math.radians(a))*50,0,rz=a): k.box(0,-2.7,0,2.4,5.4,5,'cream' if i%2 else 'brass',.3); k.box(-1.4,-1.5,0,.2,3,1.4,'win',0); (i%5==0) and k.lathe(1,0,0,[(0,0),(1.6,0),(.2,9),(0,10)],'brass',8,rz=-90)
def shard(k):
    '''a burst bubble: curved glass plates and a dead floor'''
    r=k.rng; k.slab(disc(9),-3.2,-2.6,'plated','rust'); clutter(k,0,-2.6,0,12,12,40)
    for i in range(9): a=r.uniform(0,360); building(k,math.cos(math.radians(a))*5,-2.6,math.sin(math.radians(a))*5,1.6,r.uniform(1,4),1.5,r.uniform(0,90),2,'walld',lit=0,door=False)
    t=np.linspace(0,1,5)
    for i in range(26):
        a=r.uniform(0,6.28); b=r.uniform(-.4,1.3); w=r.uniform(.2,.5); q=[]
        for u in t:
            for v in t: A_=a+(u-.5)*w; B_=b+(v-.5)*w*r.uniform(.9,1.1); R_=10+(r.uniform(0,3) if i%3==0 else 0); q.append((math.cos(A_)*math.cos(B_)*10,math.sin(B_)*10,math.sin(A_)*math.cos(B_)*10))
        q=np.array(q); n_=q/np.linalg.norm(q,axis=1,keepdims=True); off=n_.mean(0)*r.uniform(0,4); k.add(q+off,n_,grid(4,4),'glassp'); k.add(q+off-n_*.08,-n_,grid(4,4),'glassp')
def deposit(k,kind):
    r=k.rng; c=dict(ore=('rock','brass'),metal=('rockd','steel'),crystal=('rockd','ice'),water=('snow','icel'),energy=('rockd','cyang'))[kind]
    for i in range(16): a=r.uniform(0,6.28); d=r.uniform(0,2.2); rockm(k,math.cos(a)*d,r.uniform(-1.6,1.2),math.sin(a)*d,r.uniform(1.1,2.4),c[0])
    for i in range(64):
        v=np.array([r.gauss(0,1) for _ in range(3)]); v/=np.linalg.norm(v); p=v*r.uniform(2.6,3.9)
        if kind in('crystal','water'): crystal(k,*p,.22,r.uniform(.9,2.2),math.degrees(math.asin(np.clip(v[2],-1,1))),-math.degrees(math.atan2(v[0],v[1])),c[1])
        elif kind=='energy': k.ball(*p,r.uniform(.15,.5),c[1],8); k.light(*(p*1.3),'#58e8e0',1.)
        else: k.ball(*p,r.uniform(.16,.44),c[1],9)
def prop(k,n):
    if n=='blades': [k.beam((0,0,0),(math.cos(a)*1.4,math.sin(a)*1.4,0),.17,'clothc',.03) for a in (0,1.57,3.14,4.71)]; [k.box(math.cos(a)*.85,math.sin(a)*.85-.35,0,.28,.8,.03,'clothr',0,rz=math.degrees(a)-90) for a in (0,1.57,3.14,4.71)]; k.cyl(0,0,-.1,.14,.26,'dark',10,rx=90)
    if n=='dish': dish(k,0,0,0,.7,0)
    if n=='ring1': k.lathe(0,0,0,[(.9,-.08),(1.,0),(.9,.08),(.8,0),(.9,-.08)],'brass',32,rx=70)
    if n=='ring2': k.lathe(0,0,0,[(.66,-.07),(.74,0),(.66,.07),(.58,0),(.66,-.07)],'steel',32,rx=70)
    if n=='bigring':
        k.lathe(0,0,0,[(2.7,-.12),(2.95,-.12),(2.95,.12),(2.7,.12),(2.7,-.12)],'steel',40); [k.box(math.cos(a)*2.95,-.2,math.sin(a)*2.95,.36,.4,.36,'gun',.05,ry=-math.degrees(a)) for a in np.arange(8)*math.pi/4]; [k.box(math.cos(a)*3.15,-.06,math.sin(a)*3.15,.06,.12,.2,'blueh',0,ry=-math.degrees(a)) for a in np.arange(8)*math.pi/4]
    if n=='wheel':
        k.cyl(-.15,0,0,.65,.3,'dark',20,rz=-90); [k.box(0,math.sin(a)*.75-.11,math.cos(a)*.75,.36,.22,.24,'steel',.03) for a in np.arange(8)*math.pi/4]
    if n=='carriage': k.box(0,0,0,1.1,.4,7.1,'dark',.08); k.box(0,-.3,.3,.9,.5,1.1,'yellow',.06); k.box(0,-.2,.9,.5,.2,.04,'winh',0); k.cyl(0,-2.6,.3,.04,2.4,'black',6,b=0); k.box(0,-2.8,.3,1.1,.2,.7,'hullg',.04)
    if n=='drone': k.box(0,-.08,0,.34,.16,.46,'hull',.05); k.box(0,-.02,.23,.16,.07,.03,'winh',0); [k.cyl(sx*.3,.02,sz*.26,.16,.04,'dark',12) for sx in (-1,1) for sz in (-1,1)]; [k.beam((0,0,0),(sx*.3,.03,sz*.26),.05,'gun') for sx in (-1,1) for sz in (-1,1)]; k.box(0,.09,-.16,.06,.05,.06,'redg',0); k.box(0,-.3,0,.24,.2,.24,'wood',.02)
    if n=='blimp':
        t=np.linspace(-1.57,1.57,13); k.lathe(0,0,0,[(.62*math.cos(a),1.7*math.sin(a)) for a in t],'clothr',18,smooth=True,rx=90); [k.lathe(0,0,z,[(.62*math.cos(math.asin(z/1.7))+.015,-.05),(.62*math.cos(math.asin(z/1.7))+.015,.05)],'brass',18,rx=90) for z in (-.9,-.3,.3,.9)]; k.box(0,-.95,.1,.36,.3,1.,'wood',.05); [k.box(sx*.185,-.84,-.2+i*.24,.02,.1,.14,'win',0) for sx in (-1,1) for i in range(3)]
        k.box(0,.3,-1.45,.05,.7,.5,'brass',.02); [k.box(sx*.4,-.02,-1.45,.6,.05,.45,'brass',.02) for sx in (-1,1)]; [k.cyl(sx*.34,-.8,-.5,.09,.3,'copper',8,rx=90) for sx in (-1,1)]; k.box(0,-.98,.5,.1,.06,.1,'lamp',0)
    if n=='bird': k.box(0,0,0,.07,.06,.26,'cream',.02); [k.box(sx*.18,.02,0,.3,.02,.13,'cream',0,rz=sx*16) for sx in (-1,1)]
    if n=='lantern': k.lathe(0,0,0,[(.1,0),(.17,.1),(.17,.26),(.08,.36)],'fire',8); k.box(0,-.05,0,.14,.05,.14,'wood',0)
    if n=='cart': k.box(0,.1,0,.5,.36,.75,'rust',.04); [k.ball(q,.5,z,.13,'brass',6) for q in (-.1,.1) for z in (-.18,.12)]; [k.cyl(sx*.26-.03,.08,sz*.25,.09,.06,'black',8,rz=-90) for sx in (-1,1) for sz in (-1,1)]
    if n=='debris': [k.box(k.rng.uniform(-.4,.4),k.rng.uniform(-.3,.3),k.rng.uniform(-.4,.4),k.rng.uniform(.3,1.1),k.rng.uniform(.1,.4),k.rng.uniform(.3,1.2),k.rng.choice(['hull','hulld','rust','gun']),.04,ry=k.rng.uniform(0,90),rz=k.rng.uniform(0,60)) for _ in range(4)]
def isle(k):
    r=k.rng
    for i in range(26): a=r.uniform(0,6.28); d=r.uniform(0,6.5); rockm(k,math.cos(a)*d,-1.5-r.uniform(0,6)*(1-d/8),math.sin(a)*d,r.uniform(1.2,3.2)*(1-d/12),r.choice(['rock','rockd']))
    k.slab(Polygon([(math.cos(a)*r.uniform(5.5,8),math.sin(a)*r.uniform(5.5,8)) for a in np.linspace(0,6.1,17)]),-.7,0,'grass','soil')
    for i in range(34): a=r.uniform(0,6.28); d=r.uniform(0,6); tree(k,math.cos(a)*d,0,math.sin(a)*d,r.uniform(1.2,3.4))
    building(k,1,0,1,2,2.2,2,20,2,'cream',lit=.9); k.box(-1.5,-.1,5.8,1.1,.15,2.4,'water',0); k.box(-1.5,-7,7.0,1.,7,.2,'foam',0)
PROPS='blades dish ring1 ring2 bigring wheel carriage drone blimp bird lantern cart debris'.split()
ALL=['fighter','scout','corvette','frigate','cruiser','flagship','freighter']
NEM=['fighter','corvette','frigate','cruiser','flagship']
def portal(k):
    """wormhole gate: armoured ring in the xy plane, radius 10"""
    k.cell=[.8,2,5][k.lod]; n=28; r=k.rng
    for i in range(n):
        a=360*i/n
        with k.at(math.cos(math.radians(a))*11.2,math.sin(math.radians(a))*11.2,0,rz=a):
            k.box(0,-1.22,0,1.9,2.44,2.6,('hull','hullg','hulld')[i%3],.16); k.box(-1.0,-.95,0,.5,1.9,1.5,'dark',.06); k.box(-1.27,-.7,0,.08,1.4,.5,'blueg',0); k.box(1.05,-.8,0,.5,1.6,1.9,'hulld',.1)
            for sz in (-1,1): k.box(.1,-.5,sz*1.34,.9,1.,.16,'gun',.04); k.box(.1,-.1,sz*1.44,.5,.14,.04,'win',0); k.tube([(.7,-1.1,sz*1.32),(.7,-1.1,sz*1.55),(.7,1.1,sz*1.55),(.7,1.1,sz*1.32)],.09,'copper',6)
            k.light(-1.9,0,0,'#6ab4ff',1.5)
            if i%7==0:
                k.box(2.4,-1.5,0,2.6,3.,3.3,'hulld',.25,td=.8); k.box(4.1,-.9,0,1.4,1.8,2.1,'hull',.16); k.box(3.2,-.5,1.68,.9,1.,.06,'win',0); antenna(k,4.4,.9,0,1.6); gun(k,3.0,1.5,0,.6,2); greeble(k,1.6,3.4,-1.2,1.2,1.5,8,.4)

def hush(k,cls):
    """the Hush: something like a ribcage round a cold light. No windows, no engines, no bolts"""
    r=k.rng; L={'fighter':3.2,'corvette':8.,'frigate':14.,'cruiser':24.,'flagship':40.}[cls]; n={'fighter':4,'corvette':7,'frigate':10,'cruiser':14,'flagship':19}[cls]; s=L/14.
    zz=np.linspace(-.5,.5,21)*L; sp=[(0,(.10*math.cos(z/L*3.0)+.02)*L,z) for z in zz]
    for i in range(20): k.beam(sp[i],sp[i+1],(.030+.018*math.cos(zz[i]/L*3))*L,'bone')
    for i in range(n*2): t=(i+.5)/(n*2); z=(t-.5)*L*.94; y=(.10*math.cos(z/L*3)+.02)*L; k.box(0,y+.03*L,z,.016*L,.05*L*(.5+math.sin(t*3.1)),.02*L,'bone',.2,rx=-28)
    for i in range(n):
        t=(i+.5)/n; z=(t-.5)*L*.78; w=.17*L*(math.sin(t*2.9+.15)**.7); y0=(.10*math.cos(z/L*3)+.02)*L
        for q in (-1,1):
            P=[]; 
            for a in np.linspace(0,1,15): th=a*2.55; P.append((q*w*math.sin(th),y0-w*.62*(1-math.cos(th)),z+L*.07*a*a-L*.02))
            for j in range(14): k.beam(P[j],P[j+1],(.020-.00085*j)*L,'bone' if (i+j//2)%9 else 'boned')
    for i in range(max(3,n//2)): t=(i+.5)/max(3,n//2); k.ball(0,(-.045+.02*math.sin(i*2.))*L,(t-.5)*L*.62,(.026+.030*math.sin(t*3.1))*L,'hushg',12)
    for q in (-1,1):
        P=[(q*.02*L,.08*L,.38*L),(q*.13*L,.10*L,.50*L),(q*.17*L,.02*L,.63*L),(q*.09*L,-.05*L,.74*L)]
        for j in range(3): k.beam(P[j],P[j+1],(.030-.008*j)*L,'bone')
    k.ball(0,.06*L,.47*L,.045*L,'boned',12,sy=.7); k.ball(0,.05*L,.505*L,.022*L,'hushg',10)
    for i in range(3 if cls=='fighter' else 7):
        a=i*2.4; x,y=math.cos(a)*.05*L,math.sin(a)*.04*L; p=(x,y,-.45*L)
        for j in range(6): w=(x*(1+j*.7)+math.sin(a*3+j*1.1)*.03*L,y*(1+j*.6)+math.cos(a+j*1.4)*.03*L,-.45*L-(j+1)*.075*L); k.beam(p,w,(.011-.0015*j)*L,'boned'); p=w
        k.ball(*p,.008*L,'hushg',8)
LEN.update(salvager=10.,core=30.,node=7.,gun=6.)
def salvager(k,v=0):
    """a tug with two claws out front and an open cage full of somebody else's ship"""
    sw(k,v); r=k.rng
    wedge(k,.25,1.4,3.4,1.5,1.1,1.25,.8,'yellow'); k.box(0,.75,2.3,.95,.55,1.0,'hulld',.08,taper=.82); k.box(0,.9,2.83,.72,.24,.05,'winh',0); [k.box(q*.49,.9,2.3,.04,.2,.7,'win',0) for q in (-1,1)]
    k.box(0,-.15,-.9,.5,.5,5.0,'gun',.06); wedge(k,.1,-4.6,-3.0,1.9,1.9,1.4,1.4,'hull')
    for z in (-2.9,-1.6,-.3,1.0):
        for q in (-1,1): k.beam((q*1.25,-.55,z),(q*1.25,1.15,z),.11,'bronze'); k.beam((q*1.25,1.15,z),(q*.3,1.4,z),.09,'bronze')
        k.beam((-1.25,-.55,z),(1.25,-.55,z),.11,'bronze')
    for q in (-1,1):
        for y in (-.55,.3,1.15): k.beam((q*1.25,y,-2.9),(q*1.25,y,1.0),.08,'bronze')
    for i in range(26): a=r.uniform(-.95,.95); k.box(a,r.uniform(-.3,.8),r.uniform(-2.7,.8),r.uniform(.2,.8),r.uniform(.15,.5),r.uniform(.2,.9),r.choice(['rust','hulld','teal','dark','hull','red']),.04,ry=r.uniform(0,90),rz=r.uniform(-40,40))
    for q in (-1,1):
        P=[(q*.7,0,3.0),(q*1.35,.1,3.9),(q*1.2,0,4.8),(q*.55,-.05,5.5)]
        for j in range(3): k.beam(P[j],P[j+1],.26-.05*j,'yellow' if j<2 else 'steel'); k.ball(*P[j+1],.17-.02*j,'dark',10)
        k.beam((q*1.2,0,4.8),(q*.75,.35,5.4),.09,'steel'); k.beam((q*1.2,0,4.8),(q*.75,-.4,5.4),.09,'steel'); k.box(q*.72,.42,3.2,.16,.14,.14,'lamp',0); engine(k,q*.55,.1,-4.65,.42)
    k.cyl(0,1.3,-3.6,.24,.35,'dark',14)
    with k.at(0,1.65,-3.6,rx=-14): truss(k,(0,0,0),(0,.5,3.3),.3,'yellow',.05); k.beam((0,.5,3.3),(0,-.35,3.4),.03,'black'); k.ball(0,-.45,3.4,.16,'steel',10)
    greeble(k,-.8,.8,-4.4,-3.1,.82,16,.28); antenna(k,.5,1.0,2.0,.9)
def core(k,v=0):
    """a lock: ribs of bone closed round a cold lamp"""
    r=k.rng; k.ball(0,0,0,3.1,'hushg',30); k.lathe(0,0,0,[(3.6,-.35),(4.1,0),(3.6,.35),(3.3,0)],'bone',48)
    for n,R_,w,tl in ((12,6.2,.62,0.),(9,9.0,.5,.35)):
        for i in range(n):
            a=i*2*math.pi/n+tl; P=[]
            for t in np.linspace(-1.25,1.25,17): rr=R_*math.cos(t*.86)+.8; P.append((math.cos(a+t*.32)*rr,R_*1.12*math.sin(t),math.sin(a+t*.32)*rr))
            for j in range(16): k.beam(P[j],P[j+1],w*(1-.5*abs(j-7.5)/8),'bone' if (i+j)%7 else 'boned')
    for q in (-1,1):
        for i in range(9): y=q*(7.2+i*.95); k.cyl(0,y-.4,0,1.5-.13*i,.7,'bone' if i%2 else 'boned',18); [k.box(math.cos(b)*(1.7-.13*i),y-.2,math.sin(b)*(1.7-.13*i),.18,.5,.6,'bone',.05,ry=-math.degrees(b)) for b in np.arange(6)*math.pi/3+i*.5]
        k.ball(0,q*16.2,0,.55,'hushg',12)
    for i in range(5):
        a=i*2*math.pi/5; P=[(math.cos(a+j*.12)*(9.4+j*1.05),math.sin(j*.7+i)*.7,math.sin(a+j*.12)*(9.4+j*1.05)) for j in range(6)]
        for j in range(5): k.beam(P[j],P[j+1],.55-.08*j,'bone')
        k.ball(*P[-1],.42,'hushg',10)
    k.paths.append(('engine',False,np.array([[0,-60,0],[.01,0,0]]))) if False else None
def node(k,v=0):
    """what feeds the lock"""
    k.ball(0,0,0,1.15,'hushg',22)
    for i in range(7):
        a=i*2*math.pi/7; P=[(math.cos(a+t*.5)*(1.9*math.cos(t)+.35),2.9*math.sin(t),math.sin(a+t*.5)*(1.9*math.cos(t)+.35)) for t in np.linspace(-1.35,1.35,13)]
        for j in range(12): k.beam(P[j],P[j+1],.24-.014*abs(j-6),'bone' if (i+j)%5 else 'boned')
    for q in (-1,1): k.lathe(0,q*2.9,0,[(0,0),(.5,q*.1),(.16,q*1.0),(0,q*1.1)],'boned',10); k.lathe(0,q*.9,0,[(2.1,-.1),(2.35,0),(2.1,.1),(1.95,0)],'bone',30)
def battery(k,v=0):
    """three fingers and a light between them"""
    k.ball(0,0,-.6,1.05,'bone',18,sy=.8); k.ball(0,0,1.3,.42,'hushg',14)
    for i in range(3):
        a=i*2*math.pi/3+.5; P=[(math.cos(a)*q[0],math.sin(a)*q[0],q[1]) for q in ((.6,-.4),(1.3,.5),(1.2,1.6),(.5,2.7))]
        for j in range(3): k.beam(P[j],P[j+1],.34-.08*j,'bone')
    for i in range(5): k.beam((0,0,-1.2-i*.35),(math.sin(i*1.3)*.2,math.cos(i*1.7)*.2,-1.55-i*.35),.3-.045*i,'boned')
