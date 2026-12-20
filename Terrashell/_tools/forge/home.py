from parts import *
UP,MID,PL,BO=1.3,-.7,-2.1,-3.9
def home(k):
    r=k.rng; k.walk=('street',)
    hull_base(k,BO,floor='plated')
    D=disc(9.15)
    P=lambda *a:Polygon(a)
    up=D.intersection(P((-10,-10),(10,-10),(10,-2.3),(7.3,-2.3),(6.2,-3),(1.5,-3),(-1,-1.5),(-2.7,-.4),(-4,.6),(-10,.6)))
    ml=disc(9.05).intersection(sbox(-10,.6,-2.5,4.6)); pl=P((-2.5,.0),(-1,-1.5),(1.5,-3),(6.4,-3),(6.4,4.2),(-2.5,4.2)); mr=disc(8.95).intersection(sbox(6.4,-2.6,10,3.6))
    k.slab(up,UP-.28,UP,'plate','bronze'); k.slab(ml,MID-.24,MID,'plate','bronze'); k.slab(pl,PL-.22,PL,'plated','bronze'); k.slab(mr,MID-.24,MID,'plate','bronze')
    k.slab(up.buffer(-.02).difference(up.buffer(-.16)),UP,UP+.07,'bronze'); k.slab(ml.difference(ml.buffer(-.12)),MID,MID+.06,'bronze'); k.slab(mr.difference(mr.buffer(-.12)),MID,MID+.06,'bronze')
    # ---- pit walls
    def wall(a,b,y0,y1,fl,**q):
        a=np.array(a,float);b=np.array(b,float);d=b-a;L=np.hypot(*d);n=np.array([-d[1],d[0]])/L; ry=math.degrees(math.atan2(n[0],n[1])); c=(a+b)/2
        with k.at(c[0],y0,c[1],ry): k.box(0,0,-.12,L,y1-y0,.22,q.pop('m','walld'),.02); facade(k,L,y1-y0,fl,**q)
    wall((1.5,-3),(6.3,-3),PL,UP-.28,2,lit=.9,big=True,m='wall'); wall((-1,-1.5),(1.5,-3),PL,UP-.28,2,lit=.85,m='wall'); wall((-2.6,.0),(-1,-1.5),PL,UP-.28,2,lit=.8)
    wall((-2.5,4.1),(-2.5,0),PL,MID-.24,1,lit=.6); wall((6.4,-3),(6.4,3.6),PL,MID-.24,1,lit=.7)
    wall((-9,.62),(-2.6,.62),MID,UP-.28,1,lit=.6,m='wall',bays=6)
    wall((-2.5,4.2),(6.4,4.2),BO,PL-.22,1,lit=.8,bays=9,door=[1,4,7],m='wall'); wall((-7.6,3.0),(-2.5,3.0),BO,MID-.24,2,lit=.85,bays=5,m='wall')
    wall((6.4,3.6),(7.75,3.6),BO,MID-.24,2,lit=.8,m='wall')
    # outer perimeter walls below decks (seen from sides and behind)
    for y0,y1,rr_,a0,a1,fl in ((BO,UP-.28,8.35,-186,6,3),):
        n=26
        for i in range(n):
            a=math.radians(a0+(a1-a0)*(i+.5)/n); w=2*rr_*math.tan(math.radians((a1-a0)/n/2))
            if k.lod==0 or 1:
                with k.at(math.cos(a)*(rr_-.1),y0,math.sin(a)*(rr_-.1),90-math.degrees(a)):
                    top=y1 if (math.sin(a)*8.5<-2.4) or math.cos(a)<0 else MID-.24
                    k.box(0,0,-.1,w,top-y0,.2,'walld',.02); facade(k,w,top-y0,fl if top==y1 else 2,bays=2,lit=.55)
    # ---- roads
    b=lambda x,z: (PL if pl.contains(Point(x,z)) else (None if up.contains(Point(x,z)) else (MID if ml.contains(Point(x,z)) or mr.contains(Point(x,z)) else BO)))
    ring=[(-4.6,1.62,-.8),(-2.2,1.62,-2.2),(.9,1.62,-4.0),(4.4,1.62,-4.3),(7.0,1.62,-3.4),(8.1,1.3,-.8),(7.7,.75,2.0),(6.0,.45,4.3),(3.2,.42,4.9),(.7,.6,3.9),(-1.0,1.1,2.0),(-2.7,1.5,.4)]
    road(k,ring,True,base=b,name='ring'); [k.lathe(x,y,z,[(R_,-.1),(R_,0),(0,0)],'asphalt',28) for x,y,z,R_ in ((-4.55,1.622,-.86,.78),)]; road(k,[(-8.0,1.6,-1.5),(-6.8,1.6,-1.2),(-4.6,1.6,-.85)],base=b,name=None)
    tunnel(k,-7.95,1.6,-1.48,77,w=1.2); tunnel(k,-7.75,-.3,1.75,14,w=1.2); tunnel(k,-6.55,BO+.22,4.75,42,w=1.25); tunnel(k,6.5,BO+.22,4.85,-54,w=1.25)
    road(k,[(-7.8,-.3,1.7),(-7.6,-.3,3.3),(-6.0,-.3,5.1),(-3.4,-.3,5.1),(-1.5,-.1,4.5),(.2,.3,4.35),(1.9,.42,4.7)],base=b,name='left')
    road(k,[(-6.6,BO+.22,4.7),(-4.9,BO+.22,6.2),(-2,BO+.22,7.2),(1.2,BO+.22,7.3),(4.4,BO+.22,6.4),(6.6,BO+.22,4.8)],name='street',w=1.15)
    # ---- upper deck left: reactors + tanks
    reactor(k,-6.6,UP,-4.1,.82,3.0); reactor(k,-4.6,UP,-5.5,.82,3.0); tank(k,-2.9,UP,-7.4,.95,3.4,'copper'); tank(k,-5.0,UP,-7.4,.7,2.4,'rust'); tank(k,-1.2,UP,-7.9,.6,3.3,'brass',top='cap')
    tank(k,-7.9,UP,-3.0,.55,1.4,'rust'); gantry(k,-3.2,UP,-3.6,2.6,2.3,ry=60,hook=.35,depth=.9)
    k.tube([(-6.6,UP+.3,-3.1),(-6.6,UP+.3,-2.3),(-4.9,UP+.3,-2.3)],.13,'copper'); k.tube([(-7.6,UP+.2,-4.4),(-8.2,UP+.2,-3.7)],.1,'copper'); k.tube([(-3.6,UP+.35,-5.5),(-3,UP+.35,-5.5),(-2.9,UP+.35,-6.4)],.13,'copper')
    for i in range(3): k.tube([(-6.3+i*.28,UP+.18,-6.3),(-6.3+i*.28,UP+.8+i*.2,-6.3),(-3.8,UP+.8+i*.2,-6.3-.0),(-3.8,UP+.2,-6.6-i*.15)],.075,['copper','brass','rust'][i])
    # big crane line back
    gantry(k,1.2,UP,-6.6,4.2,3.3,ry=18,hook=.3,depth=1.2)
    mech(k,.6,UP,-5.6,20,0,1.15); mech(k,-5.2,UP,-2.35,75,1); mech(k,-7.9,UP,-.35,40,0,.85)
    conveyor(k,-6.2,UP,.05,3.2,90,load='ingot'); clutter(k,-3.3,UP,-4.9,1.5,.9,9); clutter(k,-7.7,UP,-5.2,1,1.2,8); clutter(k,.9,UP,-7.9,2.4,.8,12)
    # ---- factory back right
    with k.at(4.5,UP,-6.0,-14,sc=.88):
        k.box(0,0,0,4.6,.5,2.9,'slate',.06); k.box(0,.5,0,4.3,1.35,2.6,'slate',.08); k.box(0,1.85,0,4.3,1.0,2.6,'slate',.1,taper=.8,td=.62); k.box(0,2.83,0,3.5,.12,1.7,'dark',.04)
        for i in range(4):
            x=-1.7+i*1.0
            with k.at(x,2.33,1.06,rx=-26): window(k,.5,.46,'winh',2,2,'bronze'); k.light(0,0,.5,'#ffc060',.5)
            k.box(x+.5,.5,1.35,.16,1.5,.14,'bronze',.02)
        for i in range(9): k.box(-1.7+i*.31,.75,1.36,.17,.7,.12,'cream' if i%2 else 'bronze',.04)
        for i in range(2):
            with k.at(1.65,1.1,1.33): k.box(0,-.95,0,.95,1.15,.1,'dark',.03); k.box(0,-.9,.04,.75,1.,.04,'wind',0); k.lathe(0,.2,0,[(.47,-.05),(.47,.1),(.37,.1),(.37,-.05)],'bronze',18,rx=90)
        k.light(1.65,.5,1.9,'#ffa040',1.2)
        for x in (-1.5,-1.15,-.8,1.1,1.45): k.cyl(x,2.9,-.2,.14,.6,'gun',12); k.cyl(x,3.45,-.2,.19,.08,'bronze',12); k.vent(x,3.6,-.2,.3)
        k.box(.2,2.9,.1,.9,.4,.8,'gun',.06); k.cyl(-.2,2.95,.5,.22,.3,'dark',12)
        for sx in (-1,1):
            with k.at(sx*2.17,1.2,0,90*sx):
                for j in (-.7,.1,.8):
                    with k.at(j,.05,0): window(k,.42,.6); k.light(0,0,.4,'#ffb050',.3)
        with k.at(0,0,-1.3,180):
            for j in (-1.4,-.5,.4,1.3):
                with k.at(j,1.15,0): window(k,.5,.6); k.light(0,0,.4,'#ffb050',.3)
    stairs(k,3.0,UP,-4.95,.5,.6,160); tank(k,7.9,UP,-4.3,.42,1.7,'cream',top='cap'); tank(k,6.9,UP,-5.2,.4,1.9,'rust'); k.tube([(6.9,UP+1.4,-5.0),(7.6,UP+1.4,-5.0),(7.8,UP+1.2,-4.6)],.09,'copper')
    building(k,1.9,UP,-5.5,.9,.9,.8,-14,1,'gun');  mech(k,7.5,UP,-5.4,-35,2,.8); clutter(k,5.4,UP,-3.25,1.2,.3,5)
    for x,z in ((-7.2,-2.2),(-5.4,.1),(1.9,-4.9),(6.2,-4.5)): lamp(k,x,UP,z,1.1,r.uniform(0,360),.6)
    # ---- market plaza
    cx,cz=3.1,-.35; campfire(k,cx,PL,cz,1.25)
    for a,d,c in ((200,2.1,'clothr'),(243,2.3,'cloths'),(285,2.2,'clothr'),(325,2.3,'clothr'),(5,2.3,'cloths'),(42,2.2,'clothr'),(160,2.5,'clothr'),(118,2.5,'cloths')):
        q=math.radians(a); x,z=cx+math.cos(q)*d*1.15,cz+math.sin(q)*d; stall(k,x,PL,z,ry=math.degrees(math.atan2(cx-x,cz-z)),c=c,w=r.uniform(.95,1.25))
    for i in range(11): a=i*6.283/11+r.uniform(-.15,.15); d=r.uniform(1.35,1.65); person(k,cx+math.cos(a)*d,PL,cz+math.sin(a)*d,ry=math.degrees(math.atan2(-math.cos(a),-math.sin(a))),m=r.choice(['blue','tan','clothr','cloths']),pose='stand')
    beast(k,1.0,PL,2.7,-35,.9); mech(k,-.6,PL,.4,60,1,1.05); mech(k,-1.4,PL,1.7,100,0,.9); mech(k,5.4,PL,-1.5,-60,2,.8)
    clutter(k,-1.6,PL,3.2,1.4,1.2,9); clutter(k,5.7,PL,-2.1,1,1,9); clutter(k,5.8,PL,3,.8,1.4,8);  ladder(k,-.55,PL,-1.75,3.1,ry=32)
    for i in range(5): k.box(cx-2+i*1.0,PL+2.4+.1*abs(i-2),cz-1.9,.07,.09,.07,'lamp',0)
    k.beam((cx-2.8,PL+2.75,cz-1.9),(cx,PL+2.5,cz-1.9),.02,'black'); k.beam((cx,PL+2.5,cz-1.9),(cx+2.8,PL+2.75,cz-1.9),.02,'black'); k.light(cx,PL+2.3,cz-1.8,'#ffb060',1.2)
    # ---- left mid deck
    reactor(k,-7.3,MID,1.75,.5,2.1); gantry(k,-5.0,MID,2.7,2.7,1.9,ry=24,hook=.6,depth=1.3); mech(k,-3.2,MID,2.4,-60,0,.95); tank(k,-8.2,MID,.95,.36,1.2,'brass')
    with k.at(-5.0,MID,2.7,24): k.box(0,0,0,.95,.1,2.1,'plated',.02); [k.box(q*.44,.1,0,.05,.04,2.0,'yellow',0) for q in (-1,1)]; truck(k,0,.1,0,0,3,'teal'); k.cyl(.0,.7,-.4,.16,.5,'steel',12)
    clutter(k,-3.2,MID,3.7,1,.8,7); clutter(k,-6.6,MID,3.6,.9,.6,5); truck(k,-4.2,MID,1.25,90,1,'gun'); building(k,-3.35,MID,1.15,.8,.8,.7,0,1,'rust')
    # ---- right mid deck
    gantry(k,7.6,MID,.2,1.5,1.5,ry=80,hook=.5,depth=.9,m='brass'); tank(k,8.2,MID,-1.2,.4,1.8,'copper'); building(k,7.25,MID,2.8,1.1,1.,.8,20,1,'wall'); mech(k,7.1,MID,-1.4,-20,1,.7); clutter(k,7.4,MID,1.5,.9,.6,6)
    # ---- bottom front: workshops & street
    tank(k,-5.05,BO,4.95,.6,1.35,'copper',legs=True); tank(k,-3.7,BO,3.9,.4,1.5,'rust'); building(k,-6.6,BO,4.1,1.5,1.7,1.3,-30,1,'slate',lit=1)
    mech(k,-2.0,BO,5.5,20,0,1.25); 
    with k.at(1.0,BO,5.6): k.cyl(0,0,0,1.05,.16,'dark',28); k.cyl(0,.16,0,.92,.1,'brass',28); k.cyl(0,.26,0,.7,.05,'gun',24); [k.box(math.cos(a)*.81,.26,math.sin(a)*.81,.1,.04,.1,'winh',0) for a in np.arange(12)*math.pi/6]; k.light(0,.7,.9,'#ffc060',1.2)
    building(k,4.3,BO,5.0,1.2,1.15,.7,0,1,'teal'); tank(k,5.7,BO,4.8,.34,1.2,'cream',top='cap'); tank(k,6.5,BO,4.2,.4,1.6,'rust')
    for i,(x,z) in enumerate(((-6.2,5.9),(-3.1,6.2),(2.5,5.5),(3.2,5.6),(-.6,5.9),(5.3,5.6))): clutter(k,x,BO,z,.7,.5,4)
    for x in (-5.6,-3.2): k.light(x,BO+1.6,4.,'#ffa040',2.); 
    for x in (-1.3,2.6,5.2): k.light(x,BO+1.2,4.9,'#ffa848',1.6)
    for x in (-7.2,-5.9,-4.2,-2.7): k.box(x,BO,4.45 if abs(x)<7 else 4.2,.24,MID-.24-BO,.24,'rust',.03); k.beam((x,BO+2.2,4.45 if abs(x)<7 else 4.2),(x+.6,MID-.26,4.45 if abs(x)<7 else 4.2),.1,'bronze')
    with k.at(0,0,0):
        for x,z in ((-4.4,7.6),(-.8,6.1),(3.0,8.0),(5.9,6.6)): lamp(k,x,BO,z,1.,r.uniform(0,360),.7)
    # ---- density pass: pipework, machines, vents on every free edge
    for x,z,w,d,n,y in ((-6.0,-7.2,1.6,.8,6,UP),(-.2,-3.1,.7,.7,4,UP),(-1.9,-5.9,.5,1.6,5,UP),(2.9,-7.9,1,.6,5,UP),(-8.5,-1.0,.5,1,4,UP),(.3,3.3,1.6,.7,7,PL),(4.3,3.5,1.6,.7,8,PL),(-2.,.6,.5,.5,3,PL),(2.8,-2.5,1.6,.5,5,PL),(-8.0,4.2,.5,.5,2,MID),(-5.9,1.2,.8,.4,4,MID),(8.2,1.9,.5,.8,4,MID),(-4.4,5.2,.6,.5,4,BO),(-1.0,4.7,1.2,.5,6,BO),(2.8,4.8,1.2,.5,6,BO),(6.5,5.0,.6,.4,3,BO),(-5.8,6.9,.5,.3,3,BO),(1.8,8.0,1.2,.3,3,BO)): clutter(k,x,y,z,w,d,n)
    def machine(k,x,y,z,ry,s=1):
        with k.at(x,y,z,ry,sc=s):
            k.box(0,0,0,.9,.12,.6,'dark',.02); k.box(-.18,.12,0,.5,.5,.5,r.choice(['gun','teal','bronze','green']),.05); k.cyl(.24,.12,0,.17,.6,'copper',12); k.cyl(.24,.72,0,.1,.1,'dark',10); k.box(-.18,.36,.26,.26,.16,.03,'win',0); k.tube([(.24,.5,.17),(.24,.5,.3),(-.05,.5,.3)],.035,'brass'); k.cyl(-.18,.62,0,.14,.08,'steel',12); k.box(-.34,.14,.26,.08,.1,.04,'redg',0)
    import place; machine=place.wrap('machine',machine)
    for q in ((-7.2,UP,-2.45,20),(-4.0,UP,-3.9,-30),(-.1,UP,-7.9,10),(2.2,UP,-4.0+.75,170),(6.9,UP,-2.75,-40),(-6.3,UP,-.35,5),(-1.9,PL,2.9,90),(.2,PL,-1.2,30),(5.9,PL,1.2,-90),(5.2,PL,-2.4,0),(-5.9,MID,.95,0),(-2.9,MID,3.1,-90),(7.9,MID,-1.9,-60),(8.35,MID,2.0,-70),(-5.5,BO,4.9,10),(-.5,BO,4.65,0),(3.0,BO,4.7,0),(5.4,BO,4.6,-10),(-7.6,BO,4.3,-50)): machine(k,*q,r.uniform(.8,1.1))
    for i in range(5): k.tube([(-1.2+i*.12,UP-.5-i*.17,4.0-4.0),(-1.2+i*.12,UP-.5-i*.17,.2)],.05,'copper')
    for i in range(4): k.tube([(1.6,UP-.42-i*.15,-2.72),(6.1,UP-.42-i*.15,-2.72)],.05,['copper','brass','rust','steel'][i])
    for i in range(3): k.tube([(-2.4,PL-.4-i*.16,4.42),(6.3,PL-.4-i*.16,4.42)],.055,['brass','copper','steel'][i])
    for x in (-1.6,.6,2.8,5.0): k.tube([(x,PL-.2,4.45),(x,BO+.5,4.45),(x+.4,BO+.5,4.45),(x+.4,BO,4.45)],.06,'copper')
    k.tube([(-8.2,UP+.25,-5.0),(-7.0,UP+.25,-6.4),(-5.4,UP+.25,-7.4)],.1,'rust'); k.tube([(-2.9,UP+2.4,-6.4),(-2.9,UP+2.4,-5.9),(-1.2,UP+2.4,-5.9),(-1.2,UP+2.4,-7.6)],.09,'copper')
    # ---- people everywhere
    spots=[(x,UP,z) for x,z in ((-8,-1),(-7.4,.2),(-6.1,-2.6),(-4.0,-2.6),(-3.4,.0),(-.2,-5.0),(6.6,-2.6),(7.6,-4.9),(1.0,-5.2),(-5.8,-.2))]+[(x,MID,z) for x,z in ((-8.3,2.3),(-6.2,1.2),(-5.9,3.9),(-3.9,3.9),(-2.9,1.8),(-6.9,2.9),(8.1,1.2),(8.3,.2),(6.9,.9),(8.0,2.4))]+[(x,PL,z) for x,z in ((-.9,3.5),(.7,-.5),(.9,1.6),(5.1,2.9),(-1.9,.9),(3.7,-2.3),(5.6,.4),(1.8,3.5),(3.4,3.6))]+[(x,BO,z) for x,z in ((-6.9,5.2),(-5.7,5.2),(-3.9,5.2),(-3.4,7.6),(-2.9,7.9),(-2.5,7.7),(-1.2,5.5),(-.2,5.5),(2.1,6.1),(3.3,6.1),(3.5,7.6),(4.0,7.4),(5.,5.5),(6.2,5.5),(.2,8.4),(.7,8.3))]
    for q in spots: person(k,*q,r.uniform(0,360)) 
    pass
    for pts in ([(-1.2,UP,-1.6),(1.4,UP,-3.15),(6.2,UP,-3.15),(7.2,UP,-2.45)],[(-8.9,UP,.5),(-4.1,UP,.5)],[(-2.5,PL,4.1),(6.3,PL,4.1)]): railing(k,pts)
    ladder(k,-8.2,MID,.75,1.9); ladder(k,-6.7,MID,.75,1.9); ladder(k,5.8,PL,-2.85,3.2); stairs(k,-1.9,BO,5.0,1.6,.6,0)
    for i in range(4): k.tube([(-7.4+i*.1,MID-.45-i*.14,4.3),(-2.6,MID-.45-i*.14,4.3)],.055,['copper','brass','rust','steel'][i])
    for i in range(3): k.tube([(6.55,PL+.5+i*.25,-2.6),(6.55,PL+.5+i*.25,3.3)],.06,'copper')
