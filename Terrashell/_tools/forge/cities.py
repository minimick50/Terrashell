from parts import *
A=lambda d:(math.cos(math.radians(d)),math.sin(math.radians(d)))
def crowd(k,n,rad,y,avoid=()):
    for _ in range(n):
        a=k.rng.uniform(0,360); d=k.rng.uniform(*rad); x,z=A(a)[0]*d,A(a)[1]*d
        if any((x-q[0])**2+(z-q[1])**2<q[2]**2 for q in avoid): continue
        person(k,x,y,z,k.rng.uniform(0,360))
def ringroad(k,y,r0,name='ring',base=None,wob=.35,w=1.1,dip=0):
    pts=[(A(a)[0]*(r0+wob*math.sin(math.radians(a*3))),y+dip*math.sin(math.radians(a*2)),A(a)[1]*(r0+wob*math.sin(math.radians(a*3)))) for a in range(0,360,24)]
    road(k,pts,True,name=name,w=w,base=base)
def outskirts(k,y,r0,m='wall',seg=None,skip=(),lit=.8,roof='flat',hmax=2.):
    """irregular rim of small buildings, tanks, sheds"""
    a=0
    while a<352:
        w=k.rng.uniform(1.0,1.8); da=math.degrees(w/r0)+5
        mid=a+da/2; a+=da
        if any(s0<=mid<=s1 for s0,s1 in skip): continue
        x,z=A(mid)[0]*r0,A(mid)[1]*r0; t=k.rng.random(); ry=90-mid
        front=math.sin(math.radians(mid))>.3; h=k.rng.uniform(.8,1.15) if front else k.rng.uniform(1.,hmax)
        if t<.6: building(k,x,y,z,w,h,k.rng.uniform(.9,1.2),ry,1 if h<1.4 else 2,k.rng.choice([m,m,'slate','walld']),lit=lit)
        elif t<.75: tank(k,x,y,z,.45,h,k.rng.choice(['copper','rust','cream']))
        elif t<.88: clutter(k,x,y,z,1.1,1.,7)
        else: mech(k,x,y,z,ry,k.rng.randrange(3),.85)
Y=-2.6
def base(k,y=Y,floor='plate',trim='bronze',win='win',m='walld'): return hull_base(k,y,m,trim,win,floor=floor)
def lamps(k,y,r0,n,p=.7,c=None):
    for i in range(n): a=360*i/n+9; lamp(k,A(a)[0]*r0,y,A(a)[1]*r0,1.,-a-90,p)
def foundry(k):
    r=k.rng; k.swap.update(wall='wred'); base(k); ringroad(k,Y+.25,7.0); lamps(k,Y,6.1,9)
    k.slab(disc(5.4),Y,Y+.7,'plated','rust'); k.slab(disc(4.1),Y+.7,Y+1.7,'plated','rust')
    for i in range(22):
        a=i*360/22
        with k.at(A(a)[0]*5.36,Y+.0,A(a)[1]*5.36,90-a): k.box(0,.02,0,.16,.72,.16,'bronze',.02); k.box(.7,.2,0,.5,.26,.08,'hot' if i%3 else 'win',0); k.light(.7,.35,.5,'#ff7a30',.5)
        with k.at(A(a)[0]*4.06,Y+.7,A(a)[1]*4.06,90-a): k.box(0,0,0,.16,1.,.16,'bronze',.02); (i%2==0) and k.box(.55,.3,0,.45,.4,.08,'win',0)
    # crucible
    with k.at(-1.2,Y+1.7,1.0):
        k.lathe(0,0,0,[(0,0),(1.9,0),(2.1,.3),(1.8,.9),(2.0,1.0),(2.0,1.2),(1.6,1.2),(1.5,.9),(0,.85)],'gun',32); k.cyl(0,.9,0,1.5,.12,'hot',28,b=0)
        for i in range(12): a=i*30; k.box(A(a)[0]*1.95,.1,A(a)[1]*1.95,.18,1.1,.3,'rust',.03,ry=-a)
        for i in range(9): a=i*40; k.lathe(A(a)[0]*.6,.95,A(a)[1]*.6,[(0,0),(.34,.2),(0,r.uniform(1.0,2.0))],'fire' if i%2 else 'hotw',7,smooth=True)
        k.light(0,2.6,0,'#ff7a2a',13); k.light(0,1.8,2.3,'#ff7a2a',6); k.vent(0,3.4,0,1.3)
    for x,z,h in ((-3.3,-1.2,6.2),(-1.4,-2.6,7.0),(.6,-2.9,6.0)): chimney(k,x,Y+1.7,z,.42,h-.9,'rust',glow=True)
    # casting hall blocks
    
    import place
    def stack(k,x,y,z,w,h,d,ry,fl,m,ch): building(k,x,y,z,w,h,d,ry,fl,m,lit=.8); chimney(k,x,y+h,z-.15,*ch)
    stack=place.wrap('building',stack); stack(k,2.6,Y+1.7,-1.9,2.0,3.4,1.8,0,3,'rust',(.26,1.6,'copper')); building(k,2.9,Y+.7,.6,1.6,2.2,1.5,-18,2,'wall'); stack(k,4.1,Y,-4.0,1.8,3.9,1.6,-30,3,'rust',(.3,1.9,'rust')); stack(k,-4.3,Y,-4.2,1.8,2.9,1.8,40,2,'rust',(.3,2.,'copper')); building(k,0,Y,-5.7,2.4,3.2,1.4,0,2,'wall')
    for p in ([(.6,Y+2.7,1.0),(1.6,Y+2.7,1.0),(1.6,Y+4.3,-1.0)],[(-1.4,Y+4.9,-2.3),(2.4,Y+4.9,-2.3)],[(3.4,Y+4.2,-2.4),(4.2,Y+4.2,-2.4),(4.2,Y+3.6,-3.5)],[(-3.3,Y+3.9,-1.5),(-3.3,Y+3.9,-3.4),(-4.2,Y+3.3,-4.2)],[(3.7,Y+2.3,-1.6),(4.6,Y+2.3,-1.6),(4.6,Y+.1,-1.6)]): k.tube(p,.2,'copper',10)
    for i in range(3): k.tube([(-2.6+i*.3,Y+2.1,2.9),(-2.6+i*.3,Y+1.95,3.95),(-2.6+i*.3,Y+.2,4.2),(-2.6+i*.3,Y+.2,5.4)],.1,['copper','brass','rust'][i])
    # molten channel
    for a,b in (((.3,Y+2.1,2.1),(1.6,Y+1.82,3.4)),((1.6,Y+1.75,3.4),(2.75,Y+.9,4.1)),((2.75,Y+.85,4.1),(3.6,Y+.25,4.6))): k.beam(a,b,.62,'dark',.24); k.beam((a[0],a[1]+.13,a[2]),(b[0],b[1]+.13,b[2]),.36,'hot',.06); k.light(b[0],b[1]+.7,b[2],'#ff6a24',2.5)
    k.box(3.78,Y,4.66,.8,.28,.8,'dark',.05,ry=-50); k.box(3.78,Y+.25,4.66,.62,.06,.62,'hot',0,ry=-50); k.light(3.8,Y+1.,4.7,'#ff6a24',4)
    conveyor(k,-.6,Y+.7,4.6,3.6,96,load='ingot'); conveyor(k,-4.6,Y,3.2,3.,40,load='ore'); gantry(k,3.6,Y,3.4,2.4,2.5,ry=-40,depth=1.); mech(k,1.2,Y+.7,4.7,10,1,.95); mech(k,-3.6,Y+.7,2.8,-30,2,1.); mech(k,-5.4,Y,.8,-70,0,1.)
    outskirts(k,Y,8.25,'rust',hmax=2.); crowd(k,34,(5.6,7.9),Y); crowd(k,14,(4.3,5.2),Y+.7); clutter(k,-3,Y,5.5,2.4,.6,10); clutter(k,5.6,Y,1.5,.5,2,8)
def ice(k):
    r=k.rng; k.swap.update(bronze='tblue',wall='wblue',plated='slate'); base(k,floor='snow',trim='steel',m='slate'); ringroad(k,Y+.25,6.9,base=None); lamps(k,Y,6.0,8)
    k.slab(Polygon([(.2,-5.6),(4.8,-4.2),(5.6,-.6),(4.2,2.4),(1.2,2.6),(-.4,0)]).buffer(.4),Y,Y+.8,'snow','rock'); k.slab(Polygon([(.8,-4.6),(4.0,-3.6),(4.6,-.8),(3.2,1.4),(1.4,1.2),(.6,-1)]).buffer(.3),Y+.8,Y+1.6,'snow','rock')
    for x,z,R_,h,rx,rz in ((2.5,-1.6,.95,6.6,0,-3),(1.4,-2.9,.7,4.6,-6,9),(3.8,-2.4,.75,4.9,-4,-13),(3.5,-.1,.66,3.7,9,-15),(1.2,-.4,.6,3.2,10,12),(4.7,-1.0,.45,2.7,4,-26),(2.5,.9,.45,2.2,20,0),(.4,-2.0,.42,2.4,0,24),(2.6,-4.2,.55,3.2,-20,0),(4.2,1.3,.34,1.6,14,-16),(1.1,1.5,.3,1.3,18,14)): crystal(k,x,Y+1.0,z,R_,h,rx,rz)
    for i in range(34): a=r.uniform(0,360);d=r.uniform(1.8,4.2); crystal(k,2.4+A(a)[0]*d,Y+(.8 if d<2.6 else 0),-1.2+A(a)[1]*d,r.uniform(.1,.2),r.uniform(.4,1.0),r.uniform(-18,18),r.uniform(-18,18))
    for i in range(26): a=r.uniform(0,360); d=r.uniform(2.8,4.6); rockm(k,2.4+A(a)[0]*d,Y,-1.2+A(a)[1]*d,r.uniform(.25,.6),r.choice(['rock','snow','rockd']))
    # drill tower
    with k.at(-2.6,Y,-1.4):
        for sx in (-1,1):
            for sz in (-1,1): truss(k,(sx*1.0,0,sz*1.0),(sx*.6,4.6,sz*.6),.3)
        for h in (1.6,3.1,4.6): k.box(0,h,0,2.4-h*.22,.14,2.4-h*.22,'plated',.02); railing(k,[(-1.1+h*.1,h+.14,1.1-h*.1),(1.1-h*.1,h+.14,1.1-h*.1)])
        k.cyl(0,0,0,.3,5.2,'steel',14); k.box(0,4.74,0,1.,.8,.9,'gun',.06)
        with k.at(0,5.1,.46): window(k,.6,.3); k.light(0,0,.4,'#ffb050',.6)
    crane(k,-.6,Y,-3.6,4.4,4.2,ry=62); crane(k,-5.0,Y,2.2,3.0,2.8,ry=120)
    building(k,-4.9,Y,-1.2,1.9,2.6,1.7,28,2,'slate'); building(k,-4.0,Y,-4.2,2.2,3.4,1.6,38,3,'wall'); building(k,-1.6,Y,3.6,2.2,1.5,1.3,8,1,'slate'); building(k,1.6,Y,4.4,1.7,1.3,1.2,-10,1,'wall')
    for x,z in ((-.3,4.9),(.2,3.7)): reactor(k,x,Y,z,.42,1.7,'blueg','#58a8ff','blueh')
    for i in range(3): k.box(-3.7+i*.85,Y,5.0,.62,.6,.62,'ice',.05); k.light(-3.7+i*.85,Y+1.,5.2,'#4f9dff',.4)
    k.tube([(-2.6,Y+.5,-.2),(-2.6,Y+.5,1.8),(-1.8,Y+.5,2.8)],.16,'copper',10); k.tube([(-1.8,Y+.4,.2),(.6,Y+.4,.6)],.16,'steel',10); conveyor(k,1.6,Y,3.0+.4,2.6,78,load='crate'); conveyor(k,-3.4,Y,1.2,2.6,20,load='ore')
    mech(k,-.6,Y,1.6,30,1,1.1); mech(k,4.9,Y,3.6,-50,0,1.); mech(k,-4.4,Y,4.2,10,2,.9); mech(k,.4,Y+.8,-.1,80,1,.8)
    outskirts(k,Y,8.2,'slate',skip=((300,352),)); crowd(k,34,(3.8,7.8),Y); clutter(k,-.5,Y,5.4,3,.7,9)
def farm(k):
    r=k.rng; k.swap.update(bronze='tgreen'); base(k,floor='plated'); k.slab(disc(8.8),Y,Y+.1,'grass'); lamps(k,Y+.1,6.3,7); y=Y+.1
    road(k,[(-8.4,y+.15,1.0),(-5,y+.15,.6),(-1.5,y+.15,1.4),(2,y+.15,.6),(5.4,y+.15,1.4),(8.2,y+.15,.4)],name='ring'); road(k,[(-.6,y+.15,1.2),(-.9,y+.15,4),(-.2,y+.15,6.4),(.4,y+.15,8.4)])
    tunnel(k,-8.0,y+.15,.95,96,w=1.2); tunnel(k,7.85,y+.15,.5,-69,w=1.2)
    # vaulted greenhouse
    with k.at(1.6,y,-3.2,-6):
        W,Lh,H=3.2,6.6,3.0; k.box(0,0,0,Lh+.3,.4,W+.3,'bronze',.05); k.box(0,.4,0,Lh,.06,W,'soil',0)
        arc=[(math.cos(t)*W/2,math.sin(t)*H*.86+.4) for t in np.linspace(0,math.pi,13)]
        for i in range(9):
            x=-Lh/2+Lh*i/8
            for a,b in zip(arc[:-1],arc[1:]): k.beam((x,a[1],a[0]),(x,b[1],b[0]),.1,'cream')
        for a in arc[1:-1]: k.beam((-Lh/2,a[1],a[0]),(Lh/2,a[1],a[0]),.06,'cream')
        for row in range(5):
            for i in range(15): blob(k,-Lh/2+.4+i*.42,.6,-W/2+.45+row*.56,r.uniform(.17,.3),r.choice(['crop','leafl','leaf']))
        for i in range(4): k.box(-2.4+i*1.6,2.5,0,.7,.06,.14,'lamp',0); k.light(-2.4+i*1.6,2.3,0,'#ffe0a0',2.6)
        for sx in (-1,1): k.box(sx*Lh/2,.4,0,.1,1.5,.9,'dark',.02); k.box(sx*(Lh/2+.03),.5,0,.08,1.2,.6,'win',0)
    # crop fields
    def field(x,z,w,d,ry,c):
        with k.at(x,y,z,ry):
            k.box(0,0,0,w,.1,d,'soil',.03); k.box(0,0,d/2,w+.1,.16,.08,'wood',0); k.box(0,0,-d/2,w+.1,.16,.08,'wood',0); n=int(d/.42)
            for j in range(n):
                q=-d/2+.28+j*.42; k.box(0,.1,q,w*.94,.07,.2,'soil',.02)
                for i in range(int(w/.26)): 
                    x2=-w/2+.2+i*.26; t=c if r.random()<.85 else 'leafl'
                    k.lathe(x2,.12,q,[(0,0),(.12,.1),(.07,.24),(0,r.uniform(.26,.36))],t,5 if k.lod==0 else 4,smooth=True)
    field(-4.6,3.4,4.0,2.6,-8,'crop'); field(3.2,3.6,4.4,2.9,6,'leafl'); field(-3.2,6.4,3.2,1.6,-14,'clothc'); field(3.2,6.7,3.4,1.5,12,'crop'); field(5.8,-1.2,2.2,2.4,-20,'leaf')
    for i in range(3): tank(k,-4.6+i*1.35,y,-4.9-i*.5,.6,[2.8,3.4,2.6][i],['cream','copper','cream'][i])
    building(k,-5.4,y,-2.0,2.0,1.7,1.6,24,1,'wall',roof='gable'); building(k,-2.9,y,-1.6,1.4,1.4,1.3,0,1,'wood',roof='gable')
    with k.at(-6.4,y,-.6): k.cyl(0,0,0,.3,2.8,'wood',10,r2=.18); None
    k.slab(Polygon([(6.2,2.6),(7.6,2.0),(7.8,3.6),(6.4,4.0)]).buffer(.3),y,y+.04,'water','stone')
    for i in range(46):
        a=r.uniform(0,360); d=r.uniform(7.4,8.5); tree(k,A(a)[0]*d,y,A(a)[1]*d,r.uniform(.8,1.3) if A(a)[1]<.3 else r.uniform(.5,.8))
    mech(k,-.2,y,3.0,20,0,1.); mech(k,-6.6,y,4.0,50,1,.95); mech(k,5.9,y,5.0,-40,0,.85); truck(k,-2.0,y+.14,1.35,95,0,'green'); truck(k,3.4,y+.14,.75,85,2,'teal'); truck(k,-.75,y+.14,4.4,5,0,'rust')
    for i in range(16): a=r.uniform(0,360); d=r.uniform(3,7.6); clutter(k,A(a)[0]*d,y,A(a)[1]*d,.4,.4,1)
    crowd(k,34,(1.8,7.4),y,((1.6,-3.2,3.4),))
def garden(k):
    r=k.rng; k.swap.update(rust='brass'); base(k,floor='stone',trim='brass'); k.slab(disc(8.9),Y,Y+.1,'grass'); y=Y+.1
    tiers=[(6.2,.9),(4.6,1.9),(3.0,2.8)]
    ch=Polygon([(-.75,0),(.75,0),(1.0,9),(-1.0,9)])
    h0=y
    for R_,h in tiers:
        k.slab(disc(R_).difference(ch) if R_>3.1 else disc(R_),h0,y+h,'stone','stone'); k.slab(disc(R_).difference(disc(R_-.15)).difference(ch),y+h,y+h+.22,'cream'); n=int(R_*4.4)
        for i in range(n):
            a=i*360/n
            if abs(a-90)<10*4/R_: continue
            with k.at(A(a)[0]*(R_+.02),h0,A(a)[1]*(R_+.02),90-a):
                H=y+h-h0; k.box(0,0,0,.18,H,.14,'cream',.02)
                if i%2: k.box(.36,H*.2,-.02,.3,H*.5,.06,'win',0); k.light(.36,H*.5,.4,'#ffc060',.35)
        h0=y+h
    # water: summit pool, falls, basin
    for (R_,h),(R2,h2) in zip([tiers[2],tiers[1],tiers[0]],[tiers[1],tiers[0],(8,0)]):
        hh=h-h2; n=9
        for i in range(n): k.box(-.62+i*.155,y+h2,R_-.12+.1*math.sin(i*2.1),.15,hh+.06,.1,'water' if i%2 else 'foam',.02)
        k.box(0,y+h-.03,R_-.9,1.3,.08,1.7,'water',0); k.light(0,y+h2+.5,R_+.6,'#a8dcff',1.0)
        for i in range(8): blob(k,r.uniform(-.7,.7),y+h2,R_+r.uniform(0,.25),r.uniform(.1,.2),'foam')
    k.slab(Polygon([(-1.5,6.1),(1.5,6.1),(1.6,6.72),(0,6.92),(-1.6,6.72)]),y,y+.07,'water','stone')
    import place; [place.wet(disc(q+1.7).difference(disc(q-.3)).intersection(ch.buffer(.1)),y+h) for q,h in tiers]
    # domed hall
    with k.at(0,y+2.8,-.4):
        k.cyl(0,0,0,2.1,.25,'stone',32); k.cyl(0,.25,0,1.55,1.5,'cream',32)
        for i in range(16): a=i*22.5; k.cyl(A(a)[0]*1.85,.25,A(a)[1]*1.85,.1,1.45,'stone',10); (i%2==0) and k.box(A(a+11)[0]*1.56,.45,A(a+11)[1]*1.56,.34,.95,.1,'win',0,ry=90-a-11)
        k.cyl(0,1.7,0,2.1,.24,'stone',32); k.cyl(0,1.94,0,1.6,.5,'cream',32); [k.box(A(i*30)[0]*1.6,2.0,A(i*30)[1]*1.6,.22,.32,.06,'winh',0,ry=90-i*30) for i in range(12)]
        t=np.linspace(0,math.pi/2,9); k.lathe(0,2.44,0,[(1.6*math.cos(a),1.5*math.sin(a)) for a in t],'brass',32,smooth=True)
        for i in range(12):
            a=i*30; q=[(A(a)[0]*1.62*math.cos(b),2.44+1.53*math.sin(b),A(a)[1]*1.62*math.cos(b)) for b in np.linspace(0,1.5,7)]; [k.beam(u,v,.07,'hullg') for u,v in zip(q[:-1],q[1:])]
        k.cyl(0,3.9,0,.36,.6,'cream',12); k.box(0,4.0,.0,.5,.3,.5,'win',0); k.ball(0,4.5,0,.4,'brass',12,half=True); k.cyl(0,4.85,0,.04,.7,'brass',6)
        for a in range(8): k.light(A(a*45)[0]*2.6,1.1,A(a*45)[1]*2.6,'#ffc878',1.1)
    for (R_,h),cnt in zip(tiers[:2],(9,6)):
        for i in range(cnt):
            a=i*360/cnt+20
            if abs(a-90)<26: continue
            d=R_-.75; building(k,A(a)[0]*d,y+h,A(a)[1]*d,1.05,r.uniform(.9,1.5),.8,90-a,1,'cream',lit=.9); k.lathe(A(a)[0]*d,y+h+1.0,A(a)[1]*d,[(.0,0),(.4,0),(.36,.2),(.2,.36),(0,.42)],'brass',14,smooth=True) if i%2 else None
    for i in range(130):
        a=r.uniform(0,360); t=r.randrange(4); d,h=[(r.uniform(6.6,8.6),0),(r.uniform(5.0,6.0),.9),(r.uniform(3.3,4.4),1.9),(r.uniform(2.4,2.85),2.8)][t]
        if abs(a-90)<16: continue
        tree(k,A(a)[0]*d,y+h,A(a)[1]*d,r.uniform(.55,1.35) if t==0 else r.uniform(.4,.8))
    for i in range(90): a=r.uniform(0,360); t=r.randrange(3); d,h=[(6.35,0),(4.7,.9),(3.08,1.9)][t]; (abs(a-90)>14) and blob(k,A(a)[0]*d,y+h,A(a)[1]*d,r.uniform(.14,.28),r.choice(['leaf','leafl','leafd','clothr']))
    ringroad(k,y+.16,7.55,wob=0); lamps(k,y,6.8,10,.9,'#ffd08a'); crowd(k,26,(6.5,8.4),y); crowd(k,12,(5.,5.9),y+.9); mech(k,-3.2,y,6.1,-20,1,.9); mech(k,4.4,y,5.2,30,0,.85); stairs(k,-1.9,y,6.9-.0,.9,.8,0,'stone'); stairs(k,1.9,y+.9,5.3,1.,.7,0,'stone')
def energy(k):
    r=k.rng; k.swap.update(bronze='tsteel',wall='wblue',copper='brass'); base(k,trim='steel',m='slate'); ringroad(k,Y+.25,6.9); lamps(k,Y,6.,8); k.slab(disc(4.6),Y,Y+.6,'slate','steel')
    with k.at(0,Y+.6,0):
        k.cyl(0,0,0,2.5,.5,'gun',36); k.cyl(0,.5,0,2.2,.3,'steel',36); k.cyl(0,.8,0,1.25,4.2,'blueg',24,b=0); [k.cyl(0,1.1+i*.68,0,1.42,.12,'blueh',24,b=0) for i in range(6)]
        for i in range(8): a=i*45+22; k.box(A(a)[0]*1.8,.7,A(a)[1]*1.8,.3,4.4,.36,'gun',.05,ry=-a); k.box(A(a)[0]*2.0,1.2,A(a)[1]*2.,.08,3.2,.12,'blueg',0,ry=-a)
        for h in (2.2,3.8): k.lathe(0,h,0,[(1.6,0),(2.1,0),(2.1,.2),(1.6,.2),(1.6,0)],'steel',32)
        k.cyl(0,5.0,0,2.2,.4,'gun',32); k.cyl(0,5.4,0,1.5,.5,'dark',28); k.cyl(0,5.9,0,.6,.5,'steel',16); antenna(k,0,6.3,0,1.2,light='blueh')
        for i in range(8): a=i*45; k.light(A(a)[0]*2.7,2.6,A(a)[1]*2.7,'#4aa0ff',3.4)
    for i in range(6):
        a=i*60+30; x,z=A(a)[0]*4.9,A(a)[1]*4.9; f=A(a)[1]>.3
        if f: reactor(k,x,Y,z,.55,2.0,'blueg','#4aa0ff','blueh')
        else: building(k,x,Y,z,1.7,r.uniform(3.6,5.),1.5,90-a,4,'slate',lit=.75); antenna(k,x,Y+4.6,z,1.2)
        k.tube([(A(a)[0]*4.3,Y+.9,A(a)[1]*4.3),(A(a)[0]*2.4,Y+.9,A(a)[1]*2.4)],.2,'copper',10); k.tube([(A(a+10)[0]*4.6,Y+.4,A(a+10)[1]*4.6),(A(a+10)[0]*4.6,Y+2.6,A(a+10)[1]*4.6),(A(a+10)[0]*2.1,Y+2.6,A(a+10)[1]*2.1)],.12,'steel')
    for i in range(6):
        a=i*60; x,z=A(a)[0]*5.1,A(a)[1]*5.1
        k.cyl(x,Y,z,.3,.4,'dark',12); [k.cyl(x,Y+.4+j*.26,z,.26 if j%2 else .16,.26,'steel' if j%2 else 'copper',12) for j in range(6)]; k.ball(x,Y+2.2,z,.3,'blueh',12); k.light(x,Y+2.9,z,'#6ab4ff',1.)
    outskirts(k,Y,8.2,'slate',hmax=2.2); crowd(k,36,(5.4,7.8),Y); mech(k,1.6,Y,5.6,10,1,1.1); mech(k,-4.2,Y,4.0,-30,0,1.); mech(k,4.4,Y,4.2,40,2,.9); clutter(k,-1.4,Y,5.6,2,.6,8)
def shipyard(k):
    r=k.rng; base(k); lamps(k,Y,7.0,10,.8); road(k,[(-8.2,Y+.2,2.6),(-5,Y+.2,4.6),(-1,Y+.2,5.6),(3,Y+.2,5.3),(6.4,Y+.2,3.8),(8.3,Y+.2,1.6)],name='ring')
    k.box(0,Y,-.8,12.6,.35,4.2,'plated',.05); [k.box(-5+i*1.25,Y+.35,-.8,.34,.75,2.2,'rust',.04) for i in range(9)]
    with k.at(-.2,Y+2.35,-.8,0,sc=1.0): ships_frigate(k,11.2)
    for x in (-5.6,0,5.6):
        for z in (-4.0,2.5):
            truss(k,(x,Y,z),(x,Y+6.6,z),.62,'rust',.1); k.box(x,Y,z,1.1,.3,1.1,'dark',.05); k.box(x+.0,Y+3.2,z,.8,.3,.8,'yellow',.04); lamp(k,x,Y+6.6,z,.5,0,1.2)
        truss(k,(x,Y+6.6,-4.4),(x,Y+6.6,2.9),.6,'rust',.1)
    for z in (-4.0,2.5): truss(k,(-6.4,Y+6.9,z),(6.4,Y+6.9,z),.6,'rust',.1)
    None
    for sx in (-3.9,1.6,4.6):
        for zz in (1.4,): truss(k,(sx,Y+.3,zz),(sx,Y+3.0,zz),.4,'bronze'); [k.box(sx,Y+h,zz,1.6,.08,.7,'plated',.01) for h in (1.3,2.2,3.0)]; railing(k,[(sx-.8,Y+3.08,zz+.35),(sx+.8,Y+3.08,zz+.35)]); person(k,sx-.4,Y+3.08,zz,180,pose='work'); person(k,sx+.4,Y+2.28,zz,160,pose='work'); k.box(sx+.1,Y+2.9,zz-.45,.1,.1,.1,'blueh',0); k.light(sx+.1,Y+2.9,zz-.3,'#9fd0ff',1.2)
    for x in (-4,-1,2,5): k.light(x,Y+5.6,1.5,'#ffd8a0',2.4); k.light(x,Y+1.4,2.4,'#ffb060',1.5)
    building(k,-3.6,Y,-6.0,3.2,2.6,1.4,10,2,'wall'); building(k,1.2,Y,-6.3,3.4,3.2,1.4,0,3,'slate'); building(k,5.2,Y,-5.2,2.0,2.2,1.4,-30,2,'wall'); building(k,7.0,Y,-.8,1.3,1.8,2.2,0,2,'rust')
    building(k,-5.2,Y,6.1,1.6,1.1,1.1,20,1,'slate'); building(k,4.6,Y,6.2,1.8,1.2,1.1,-18,1,'wall'); gantry(k,0.2,Y,7.0,2.4,1.5,ry=0,depth=.8); mech(k,-2.2,Y,3.9,-20,2,1.15); mech(k,3.2,Y,3.7,30,1,1.1); mech(k,-6.8,Y,.8,60,0,1.05); tank(k,-7.4,Y,-1.6,.6,2.2,'copper'); tank(k,-6.9,Y,-3.2,.6,2.8,'cream')
    for i in range(4): k.box(-.6+i*.5,Y+.02,7.0,.4,.2,.9,'hullg',.03)
    for q in ((-3.6,6.6,2,.8,9),(2.6,6.8,1.6,.8,8),(6.6,2.,1.,1,6),(-7.4,1.8,.8,.8,5),(0,3.3,6,.4,12)): clutter(k,q[0],Y,q[1],q[2],q[3],q[4])
    crowd(k,40,(5.4,8.2),Y); truck(k,-2.4,Y+.2,5.3,75,0); truck(k,4.6,Y+.2,4.7,115,2,'teal')
def ships_frigate(k,L):
    """half-built warship on the slip, along x"""
    import ships
    with k.at(0,0,0,90,sc=L/ships.LEN['frigate']): k.nolight=True; ships.frigate(k,station=True)
def mining(k):
    r=k.rng; base(k,floor='rock'); ringroad(k,Y+.3,7.1,base=None); lamps(k,Y,6.2,7)
    hole=disc(3.6)
    for i,(R_,h) in enumerate(((5.0,1.5),(4.3,2.6),(3.4,3.7),(2.5,4.8),(1.5,5.7))):
        q=Polygon([(-1.4+A(a)[0]*R_*r.uniform(.86,1.1),-2.2+A(a)[1]*R_*.82*r.uniform(.86,1.1)) for a in range(0,360,24)]); k.slab(q,Y+(0 if i==0 else h-1.2),Y+h,'rock','rockd')
    for i in range(70): a=r.uniform(0,360); t=r.randrange(5); R_,h=((5.0,0),(4.5,1.5),(3.6,2.6),(2.7,3.7),(1.7,4.8))[t]; rockm(k,-1.4+A(a)[0]*R_,Y+h,-2.2+A(a)[1]*R_*.82,r.uniform(.25,.65),r.choice(['rock','rockd']))
    for i in range(26): a=r.uniform(0,360); t=r.randrange(4); R_,h=((4.9,.4),(4.2,1.9),(3.4,3.0),(2.5,4.))[t]; crystal(k,-1.4+A(a)[0]*R_,Y+h,-2.2+A(a)[1]*R_*.82,.12,r.uniform(.4,.8),r.uniform(-30,30),r.uniform(-30,30)) if i%3==0 else k.ball(-1.4+A(a)[0]*R_,Y+h,-2.2+A(a)[1]*R_*.82,r.uniform(.12,.22),'brass',6)
    with k.at(-1.0,Y,1.75): k.box(0,0,0,2.3,2.1,.5,'rust',.06); k.box(0,0,.12,1.6,1.7,.4,'black',0); k.box(0,1.75,.4,.7,.14,.1,'lamp',0); k.light(0,1.4,.9,'#ffb860',3.); [k.box(sx*.95,0,.35,.2,2.2,.2,'wood',.02) for sx in (-1,1)]; k.box(0,2.05,.35,2.4,.24,.24,'wood',.02)
    for sx in (-.22,.22): k.box(-1+sx,Y+.02,4.2,.06,.07,4.6,'steel',0)
    for i in range(12): k.box(-1,Y,2.2+i*.4,.7,.04,.12,'wood',0)
    for i in range(3): k.box(-1,Y+.14,2.9+i*.95,.5,.4,.75,'rust',.04); [k.ball(-1+r.uniform(-.14,.14),Y+.56,2.9+i*.95+r.uniform(-.2,.2),.13,'brass' if j%2 else 'rockd',6) for j in range(4)]
    crane(k,3.2,Y,-3.9,4.8,4.4,ry=-60); 
    with k.at(4.1,Y,.4,-25):
        k.box(0,0,0,2.4,2.2,1.9,'rust',.06); k.box(0,2.2,0,1.8,1.1,1.5,'wall',.06); facade_(k,2.4,2.2,1.9); k.lathe(0,3.3,0,[(0,0),(.4,0),(1.0,.8),(1.05,.85),(1.05,1.0),(.9,1.0),(.9,.85),(0,.5)],'gun',18); k.vent(.8,3.6,-.5,.6)
    conveyor(k,1.5,Y+1.8,-.2,4.6,72,load='ore'); truss(k,(.2,Y,.2),(.2,Y+1.8,.2),.3); truss(k,(2.2,Y,-.5),(2.2,Y+1.8,-.5),.3)
    # bucket wheel excavator
    with k.at(3.2,Y,4.0,-50):
        for sx in (-.6,.6): k.box(sx,0,0,.4,.4,1.9,'black',.12); k.box(sx,.1,0,.46,.2,1.5,'gun',.04)
        k.box(0,.4,0,1.4,.3,1.3,'gun',.05); k.box(0,.7,-.2,1.1,.8,1.1,'yellow',.08); k.box(0,1.1,.37,.6,.3,.04,'win',0); truss(k,(0,1.2,.3),(0,1.5,2.7),.36,'yellow')
    building(k,-4.8,Y,3.8,1.8,1.4,1.3,40,1,'wall'); building(k,5.6,Y,-2.6,1.4,2.2,1.3,-60,2,'rust'); tank(k,5.2,Y,2.6,.5,1.8,'rust'); mech(k,.7,Y,3.4,10,1,1.15); mech(k,-3.0,Y,3.6,-20,1,1.05); mech(k,-5.8,Y,1.6,-60,0,.95); mech(k,-2.6,Y+2.6,.5,0,1,.8)
    outskirts(k,Y,8.3,'rust',hmax=1.8); crowd(k,34,(4.6,7.9),Y,((-1.4,-2.2,4.8),)); clutter(k,-2.8,Y,5.4,2,.8,9); clutter(k,1.8,Y,5.6,1.6,.8,7)
def facade_(k,w,h,d,lit=.8):
    with k.at(0,0,d/2): facade(k,w,h,2,lit=lit)
    with k.at(w/2,0,0,90): facade(k,d,h,2,lit=lit)
    with k.at(-w/2,0,0,-90): facade(k,d,h,2,lit=lit)
def research(k):
    r=k.rng; k.swap.update(bronze='tsteel',wall='wwhite',walld='wblue'); base(k,trim='steel',m='slate',floor='plate'); ringroad(k,Y+.25,6.9); lamps(k,Y,6.0,8); k.slab(disc(4.4),Y,Y+.5,'slate','steel'); k.slab(disc(3.0),Y+.5,Y+1.0,'slate','steel')
    with k.at(0,Y+1.0,-.6):  # observatory
        k.cyl(0,0,0,2.2,1.7,'cream',36); [k.box(A(i*30)[0]*2.2,.4,A(i*30)[1]*2.2,.5,.8,.1,'win' if i%3 else 'cyang',0,ry=90-i*30) for i in range(12)]; k.cyl(0,1.7,0,2.4,.25,'steel',36); railing(k,[(A(a)[0]*2.3,1.95,A(a)[1]*2.3) for a in range(0,361,20)])
        t=np.linspace(0,math.pi/2,10); k.lathe(0,1.95,0,[(2.05*math.cos(a),2.05*math.sin(a)) for a in t],'slate',36,smooth=True)
        for i in range(12): q=[(A(i*30)[0]*2.07*math.cos(b),1.95+2.07*math.sin(b),A(i*30)[1]*2.07*math.cos(b)) for b in np.linspace(0,1.45,7)]; [k.beam(u,v,.08,'brass') for u,v in zip(q[:-1],q[1:])]
        with k.at(0,2.5,.3,rx=52,ry=24): k.cyl(0,0,0,.55,2.9,'gun',20); k.cyl(0,2.9,0,.68,.4,'brass',20); k.cyl(0,3.26,0,.52,.05,'cyang',20,b=0); k.cyl(0,1.2,0,.64,.2,'brass',20)
        for a in range(8): k.light(A(a*45)[0]*3.,1.,A(a*45)[1]*3.,'#ffc880' if a%2 else '#60e0e0',1.6)
    for i,(a,h) in enumerate(((200,4.6),(240,5.6),(300,5.2),(340,4.0))):
        x,z=A(a)[0]*4.9,A(a)[1]*4.9; building(k,x,Y,z,1.5,h*.8,1.4,90-a,4,'slate',lit=.85); k.box(x,Y+h*.8,z,.9,.5,.9,'steel',.05,ry=-a); (dish(k,x,Y+h*.8+.5,z,.8,a) if i%2 else antenna(k,x,Y+h*.8+.5,z,1.6,light='cyang'))
    for a in (20,55,125,160): reactor(k,A(a)[0]*4.9,Y,A(a)[1]*4.9,.45,1.7,'cyang' if a in(55,125) else 'violet','#60e8e0' if a in(55,125) else '#a868ff','blueh')
    with k.at(0,Y+.5,3.7): k.cyl(0,0,0,.8,.2,'dark',24); k.ball(0,1.4,0,.36,'violet',14); k.light(0,2.,.9,'#b080ff',2.4); k.box(0,.2,0,.16,.35,.16,'brass',0)
    outskirts(k,Y,8.2,'slate',hmax=2.1); crowd(k,38,(5.2,7.8),Y); mech(k,2.6,Y,5.3,20,0,1.); mech(k,-3.,Y,5.,-20,1,1.); dish(k,5.9,Y,2.8,.8,40); clutter(k,0,Y,5.7,2,.4,6)
def military(k):
    r=k.rng; k.swap.update(bronze='tolive',wall='wolive',walld='wolive',slate='wolive',plated='gun'); base(k,trim='steel',m='walld',floor='plated'); ringroad(k,Y+.25,6.9); lamps(k,Y,6.,8)
    k.slab(disc(5.2).intersection(sbox(-9,-9,9,1.2)),Y,Y+.9,'plated','slate'); hexa=lambda R_:Polygon([(A(a)[0]*R_,A(a)[1]*R_-1.8) for a in range(0,360,60)])
    k.slab(hexa(3.2),Y+.9,Y+2.5,'slate','slate'); k.slab(hexa(2.5),Y+2.5,Y+4.0,'slate','slate'); k.slab(hexa(2.65),Y+3.9,Y+4.1,'bronze'); k.slab(hexa(3.35),Y+2.4,Y+2.6,'bronze')
    for R_,y0 in ((2.78,Y+1.5),(2.17,Y+3.0)):
        for i in range(6):
            a=i*60+30
            with k.at(A(a)[0]*R_,y0,A(a)[1]*R_-1.8,90-a): [k.box(x,0,0,.4,.3,.08,'win',0) for x in (-.8,-.27,.27,.8)]; k.light(0,0,.5,'#ffb050',.9)
    def turret(x,y,z,ry,s=1.):
        with k.at(x,y,z,ry,sc=s):
            k.cyl(0,0,0,.8,.3,'dark',20); k.cyl(0,.3,0,.65,.2,'steel',20); k.box(0,.45,0,1.1,.55,1.2,'hull',.1,taper=.8)
            for sx in (-.25,.25):
                with k.at(sx,.75,.5,rx=-14): k.cyl(0,0,0,.1,2.,'gun',10,rx=90); k.cyl(0,0,1.75,.14,.35,'dark',10,rx=90)
            k.box(.3,1.,-.1,.2,.14,.2,'redg',0)
    turret(0,Y+4.1,-1.8,15,1.25); turret(-4.4,Y+.9,-.8,-35,1.); turret(4.4,Y+.9,-.8,35,1.); turret(-5.9,Y,3.,-40,.9); turret(5.9,Y,3.,40,.9)
    antenna(k,-1.4,Y+4.1,-2.6,2.2); k.cyl(1.5,Y+4.1,-2.8,.16,.5,'dark',10)
    # missile silos and parade of mechs
    for i in range(4):
        x=-2.1+i*1.4; k.cyl(x,Y,2.5,.5,.22,'dark',18); k.cyl(x,Y+.22,2.5,.38,.04,'redg',16,b=0); k.lathe(x,Y+.25,2.5,[(0,0),(.24,0),(.24,1.3),(.18,1.6),(0,2.)],'cream',14); k.cyl(x,Y+1.2,2.5,.25,.12,'red',14); [k.box(x+A(b)[0]*.26,Y+.25,2.5+A(b)[1]*.26,.06,.35,.2,'red',0,ry=90-b) for b in (0,90,180,270)]; k.light(x,Y+.6,3.1,'#ff5030',.8)
    for i in range(5): mech(k,-2.8+i*1.4,Y,4.3,0,2,1.05,'hulld','hull')
    for i in range(9): person(k,-2.4+i*.6,Y,5.5,0,'green',pose='stand',hat='dark')
    for i in range(9): person(k,-2.4+i*.6,Y,5.95,0,'green',pose='stand',hat='dark')
    for a in (205,235,305,335): building(k,A(a)[0]*6.0-.0,Y,A(a)[1]*6.0,2.0,r.uniform(2.2,3.6),1.5,90-a,3,'walld',lit=.7)
    for i in range(3): truck(k,-5.0+i*.2,Y,.8+i*1.2-.4,80,3,'hull'); truck(k,5.0-i*.2,Y,.8+i*1.2-.4,-80,3,'hull')
    outskirts(k,Y,8.3,'walld',hmax=2.,lit=.7); crowd(k,26,(5.2,7.8),Y); clutter(k,-4.4,Y,5.6,1.5,.7,7); clutter(k,4.4,Y,5.6,1.5,.7,7)
def nemesis(k):
    r=k.rng; k.swap.update(bronze='nhulld',rust='nred',wall='nhull',walld='nhulld',win='redg',winh='redg',wind='redg',plate='nhull',plated='nhulld',copper='nred',brass='nred',lamp='redg',slate='nhull',steel='nhull')
    base(k); k.slab(disc(5.6),Y,Y+.8,'nhull','nhulld'); k.slab(disc(3.8),Y+.8,Y+1.9,'nhull','nhulld')
    def spire(x,z,y,w,h):
        for i in range(4):
            f=1-i*.2; hh=h*(.4,.28,.2,.12)[i]; y0=y+h*sum((.4,.28,.2,.12)[:i]); k.box(x,y0,z,w*f,hh,w*f,'nhull',.06,taper=.84,ry=i*0)
            for a in range(4):
                with k.at(x,y0,z,a*90): 
                    k.box(0,hh*.1,w*f*.47,w*.12,hh*.78,.1,'redg',0); [k.box(sx*w*f*.34,hh*(.15+.2*j),w*f*.46,.1,.07,.08,'redg',0) for sx in (-1,1) for j in range(4)]; k.box(w*f*.46,0,w*f*.46,.14,hh*1.05,.14,'nhulld',.02)
                    if i==0: k.light(0,hh*.5,w*.9,'#ff3018',2.2)
        k.lathe(x,y+h,z,[(0,0),(w*.2,0),(.02,h*.28),(0,h*.28)],'nhulld',6); k.box(x,y+h*1.27,z,.09,.12,.09,'redg',0)
    spire(0,-1.2,Y+1.9,2.2,5.6)
    for a,h in ((20,3.8),(70,2.6),(110,2.4),(160,3.6),(205,4.4),(250,4.6),(290,4.8),(335,4.2)): spire(A(a)[0]*3.6,-.6+A(a)[1]*3.2,Y+1.0,1.15,h)
    for i in range(16): a=i*22.5+5; spire(A(a)[0]*6.5,A(a)[1]*6.5,Y,.95,r.uniform(1.5,2.2) if A(a)[1]>.2 else r.uniform(2.,3.6))
    k.cyl(0,Y+1.9,2.2,.9,.2,'nhulld',20); k.cyl(0,Y+2.1,2.2,.6,.06,'redg',20,b=0); k.lathe(0,Y+2.1,2.2,[(0,0),(.5,.2),(0,2.2)],'redg',8); k.light(0,Y+3.4,3.,'#ff2a14',9)
    for i in range(6): a=200-i*44; mech(k,A(a)[0]*5.0,Y+.8,A(a)[1]*5.0,90-a,2,.95,'nhulld','nred')
    ringroad(k,Y+.25,7.65,wob=0); crowd(k,16,(6.9,8.4),Y)
ALL=['foundry','ice','farm','garden','energy','shipyard','mining','research','military','nemesis']
