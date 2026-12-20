"""A second design for every kind of bubble, so no two neighbourhoods have to match."""
from cities import *
from ships2 import rod,capital,minicity
C=math.cos; S=math.sin; T2=math.pi*2
raw=lambda f:getattr(f,'__wrapped__',f)
def B(*a,**q): raw(building)(*a,**q)      # these are put where they go by hand
def Di(*a,**q): raw(dish)(*a,**q)
def Tk(*a,**q): raw(tank)(*a,**q)
def Re(*a,**q): raw(reactor)(*a,**q)
def ringsl(R,r): return disc(R).difference(disc(r))
def farm2(k):
    """rice terraces, with a windmill keeping an eye on them"""
    r=k.rng; k.swap.update(bronze='tgreen'); base(k,floor='plated'); k.slab(disc(8.8),Y,Y+.1,'grass'); y=Y+.1; ringroad(k,y+.15,8.15,wob=.08); lamps(k,y,7.35,8)
    R=[5.7,4.7,3.7,2.7,1.8]
    for i,q in enumerate(R):
        c=(-.10*i,-.22*i); P=Point(*c).buffer(q,40); h=y+i*.75; k.slab(P,h-.0 if i else y,h+.75,'stone' if i%2 else 'cream','tgreen')
        if i<4:
            n=R[i+1]; rim=P.buffer(-.14).difference(Point(-.10*(i+1),-.22*(i+1)).buffer(n+.10,40)); cut=Polygon([(0,0),(C(1.35)*9,S(1.35)*9),(C(1.80)*9,S(1.80)*9)]); rim=rim.difference(cut)
            k.slab(rim,h+.75,h+.79,'water' if i%2==0 else 'soil')
            m=int(q*15); 
            for j in range(m):
                a=j*T2/m
                if 1.25<a<1.90: continue
                for d in (q-.32,q-.62): x,z=c[0]+C(a)*d,c[1]+S(a)*d; k.ball(x,h+.82,z,.09 if i%2==0 else .13,('crop','leafl','leaf','crop')[i],6)
    for i in range(4): stairs(k,S(0)*0+C(1.57)*0,y+i*.75,R[i]-.22*i+.45,.75,1.0,0,run=.7)
    h=y+5*.75; k.lathe(-.4,h,-.9,[(0,0),(1.0,0),(.72,2.2),(0,2.2)],'cream',20); k.lathe(-.4,h+2.2,-.9,[(0,0),(.9,0),(.45,.6),(0,.95)],'rust',20)
    with k.at(-.4,h+.6,-.9+.86): window(k,.34,.5); k.light(0,0,.7,'#ffb050',2)
    k.cyl(-.4,h+1.75,-.1,.12,.5,'gun',10,rx=90)
    building(k,.95,h,-.5,.8,.9,.9,-10,1,'wood',lit=1.)
    for a,d in ((20,6.6),(52,6.6),(128,6.6),(160,6.6),(205,6.6),(240,6.6),(268,6.6),(300,6.6),(335,6.6)): B(k,A(a)[0]*d,y,A(a)[1]*d,1.2,1.1+.5*(a%3),1.0,90-a,1,'wood' if a%4 else 'wall',roof='flat',lit=.9)
    for a in (75,100,185,265,310,350): tree(k,A(a)[0]*6.7,y,A(a)[1]*6.7,r.uniform(.9,1.3)); tree(k,A(a+9)[0]*6.9,y,A(a+9)[1]*6.9,r.uniform(.6,.9))
    tank(k,-6.0,y,-2.2,.6,2.1,'copper'); tank(k,-5.9,y,-.6,.5,1.6,'cream'); mech(k,6.1,y,1.5,-60,1,.95); mech(k,-5.3,y+0,3.2,40,2,.95); crowd(k,30,(5.9,7.5),y); clutter(k,3.6,y,5.2,1.6,.6,8)
def garden2(k):
    """a town round a lake, and an island nobody owns"""
    r=k.rng; k.swap.update(bronze='tgreen'); base(k,floor='plated'); k.slab(disc(8.8),Y,Y+.1,'grass'); y=Y+.1; ringroad(k,y+.15,8.15,wob=.08)
    k.slab(ringsl(6.3,5.6),y,y+.55,'stone','cream'); k.lathe(0,y,0,[(0,0),(5.6,0),(5.6,.22),(0,.22)],'water',48)
    k.lathe(0,y,0,[(0,0),(2.3,0),(2.0,.7),(1.3,1.0),(0,1.1)],'rock',13,smooth=False); k.slab(disc(1.7),y+.9,y+1.1,'grass')
    k.lathe(0,y+1.1,0,[(0,0),(1.25,0),(1.25,.2),(1.1,.2),(1.1,.0)],'cream',28)
    for i in range(8): a=i*45; k.cyl(A(a)[0]*1.05,y+1.2,A(a)[1]*1.05,.09,1.5,'cream',12)
    k.lathe(0,y+2.7,0,[(0,0),(1.35,0),(1.35,.14),(1.1,.3),(.8,.85),(.35,1.2),(.1,1.6),(0,1.6)],'tgreen',30); k.ball(0,y+4.4,0,.16,'brass',10); k.ball(0,y+1.75,0,.34,'winh',14); k.light(0,y+1.9,0,'#ffd080',12)
    for a in (35,215): # humped bridges
        c,s=A(a); P=[(c*q,y+.45+1.1*S((q-1.4)/4.5*math.pi),s*q) for q in np.linspace(1.4,5.9,14)]
        for i in range(13): k.beam(P[i],P[i+1],.95,'wood',.12)
        for q in (-1,1): railing(k,[(p[0]-s*.45*q,p[1]+.05,p[2]+c*.45*q) for p in P])
    for i in range(22):
        a=i*360/22+4
        if min(abs((a-b+180)%360-180) for b in (35,215))<14: continue
        c,s=A(a); d=5.15; fl=1+(i%3==0)+(i%5==0); hh=1.0*fl+.15; 
        for q in (-.32,.32): k.cyl(c*4.75-s*q,y+.1,s*4.75+c*q,.06,.6,'wood',8)
        B(k,c*d,y+.6,s*d,1.05,hh,1.0,90-a+180,fl,r.choice(['cream','wall','wred','wblue','wwhite']),lit=.95); k.light(c*4.2,y+1.1,s*4.2,'#ffb060',1.3)
    for a,d in ((80,3.3),(120,3.9),(150,2.9),(260,3.5),(300,3.0),(335,3.9),(5,3.4)):
        with k.at(A(a)[0]*d,y+.2,A(a)[1]*d,a*2.1): k.box(0,0,0,.42,.16,1.2,r.choice(['red','cream','copper','teal']),.06,taper=.8); k.cyl(0,.16,.1,.03,1.2,'wood',6); (a%2==0) and k.box(.0,.4,-.2,.02,.8,.6,'clothc',0); k.ball(0,.34,-.5,.09,'lamp',6); k.light(0,.5,-.5,'#ffc070',.6)
    for i in range(16): a=r.uniform(0,360); d=r.uniform(2.5,4.1); k.lathe(A(a)[0]*d,y+.22,A(a)[1]*d,[(0,0),(.2,0),(.2,.03),(0,.03)],'leafl',9); (i%3==0) and k.ball(A(a)[0]*d,y+.30,A(a)[1]*d,.07,'redg',6)
    for i in range(20): a=i*18+3; tree(k,A(a)[0]*7.0,y,A(a)[1]*7.0,r.uniform(.7,1.2))
    for i in range(5): tree(k,A(i*72+10)[0]*1.55,y+1.05,A(i*72+10)[1]*1.55,.5)
    lamps(k,y,7.35,9); mech(k,A(95)[0]*6.95,y,A(95)[1]*6.95,0,2,.9); crowd(k,30,(6.6,7.5),y); crowd(k,16,(5.75,6.2),y+.55)
    for a in (60,100,170,250,300): stall(k,A(a)[0]*6.95,y,A(a)[1]*6.95,90-a+180,r.choice(['clothr','clothc','clothb'] if False else ['clothr','clothc']))
def energy2(k):
    """a thousand mirrors and one very bright tower"""
    r=k.rng; k.swap.update(bronze='tsteel'); base(k,floor='plate'); ringroad(k,Y+.25,8.15,wob=.08); lamps(k,Y,7.35,9); k.slab(disc(6.0),Y,Y+.25,'slate','steel'); y=Y+.25
    k.lathe(0,y,0,[(0,0),(1.5,0),(1.3,.5),(.75,.9),(.55,5.2),(.95,5.6),(.95,5.9),(0,5.9)],'cream',28); k.ball(0,y+6.6,0,.95,'hotw',24); k.light(0,y+6.6,0,'#ffd27a',30); k.light(0,y+3,2.2,'#ffc46a',6)
    for a in range(0,360,45): rod(k,[(A(a)[0]*.9,y+5.8,A(a)[1]*.9),(A(a)[0]*1.35,y+6.6,A(a)[1]*1.35),(A(a)[0]*.7,y+7.6,A(a)[1]*.7)],.07,'brass',8)
    k.lathe(0,y+7.5,0,[(.7,0),(.85,.06),(.85,.2),(.7,.24)],'brass',26)
    for j,(d,n) in enumerate(((2.35,11),(3.35,16),(4.4,21),(5.5,27))):
        for i in range(n):
            a=(i+.5*(j%2))*360/n; c,s=A(a)
            if abs((a-90+180)%360-180)<11: continue
            t=math.degrees(math.atan2(6.4,d))
            k.cyl(c*d,y,s*d,.05,.5,'steel',6)
            with k.at(c*d,y+.6,s*d,-90-a): k.box(0,-.0,0,.82,.07,.72,'hulld',.01,rx=90-t*.5-18); k.box(0,.07,-.01,.74,.03,.64,'icel' if (i+j)%4 else 'winh',0,rx=90-t*.5-18)
    for q in (-1,1): k.tube([(q*.5,y+.3,1.3),(q*.5,y+.25,4),(q*.5,y+.2,6.2)],.14,'copper',10)
    for a in (18,55,125,160,210,250,290,330):
        c,s=A(a); d=6.95; (Re(k,c*6.9,Y,s*6.9,.42,1.9) if a in (55,125,250) else B(k,c*d,Y,s*d,1.3,1.6+.9*(a%3),1.1,90-a,1+(a%3),r.choice(['wblue','slate','wall']),lit=.9))
    for a in (90,190,270,350): Tk(k,A(a)[0]*6.95,Y,A(a)[1]*6.95,.45,1.5,'brass')
    crowd(k,30,(6.1,7.5),Y); mech(k,1.6,Y,6.8,0,1,.9); mech(k,-6.3,Y,-5.2,50,0,.9); clutter(k,-1.8,Y,8.3,1.5,.5,7)
def research2(k):
    """a ring for throwing small things at other small things"""
    r=k.rng; k.swap.update(bronze='tblue',wall='wwhite'); base(k,floor='plate'); ringroad(k,Y+.25,8.15,wob=.08); lamps(k,Y,7.35,9); k.slab(disc(6.6),Y,Y+.3,'wblue','steel'); y=Y+.3
    k.lathe(0,y,0,[(4.7,.35),(5.5,.2),(5.9,.6),(5.9,1.2),(5.5,1.6),(4.9,1.6),(4.5,1.2),(4.5,.7)],'hullg',60)
    for i in range(24):
        a=i*15; c,s=A(a); k.box(c*5.2,y,s*5.2,1.75 if i%3==0 else .5,1.95 if i%3==0 else 1.72,.62 if i%3==0 else .24,'blueg' if i%6==0 else ('brass' if i%3 else 'hulld'),.06,ry=-a)
        if i%3==0: k.box(c*6.12,y+.7,s*6.12,.06,.4,.3,'winh',0,ry=-a); k.light(c*6.6,y+1.,s*6.6,'#7fc0ff',1.2)
    k.slab(disc(3.2),y,y+.6,'cream','steel'); y2=y+.6
    for i in range(3): k.lathe(0,y2+2.6,0,[(1.9-.1*i,-.08),(2.08-.1*i,0),(1.9-.1*i,.08),(1.8-.1*i,0)],('brass','steel','copper')[i],44,rx=(0,68,50)[i],rz=(0,0,74)[i])
    k.ball(0,y2+2.6,0,.85,'violet',22); k.light(0,y2+2.6,0,'#b080ff',16); k.lathe(0,y2,0,[(0,0),(1.1,0),(.8,.35),(.28,.6),(.2,1.3),(0,1.3)],'gun',22)
    for a in range(30,390,60): c,s=A(a); rod(k,[(c*2.6,y2,s*2.6),(c*2.75,y2+1.6,s*2.75),(c*2.1,y2+2.6,s*2.1)],.10,'steel',8); k.ball(c*2.1,y2+2.6,s*2.1,.15,'cyang',8)
    for a in (0,72,144,216,288): B(k,A(a+20)[0]*7.05,Y,A(a+20)[1]*7.05,1.3,2.2+(a%5)*.4,1.0,70-a,2,'wwhite',lit=.9)
    for a,h in ((48,3.6),(118,2.8),(196,4.2),(262,3.2),(322,3.0)): c,s=A(a); B(k,c*7.05,Y,s*7.05,1.4,h,1.1,90-a,3,'slate',lit=.9); Di(k,c*7.05,Y+h+.3,s*7.05,.55,90-a,-45)
    for a in (90,): stairs(k,0,Y,6.9,.3,1.2,0,run=.6)
    crowd(k,20,(6.1,6.5),Y); crowd(k,14,(1.5,3.0),y2); crowd(k,16,(6.75,7.5),Y); mech(k,2.2,y2,1.6,40,2,.8); clutter(k,-2.0,y2,1.6,1.,.6,5)
def military2(k):
    """a star fort, and a gun that has only been fired once"""
    r=k.rng; k.swap.update(bronze='tolive',wall='wolive'); base(k,floor='slate',m='slate'); ringroad(k,Y+.25,8.15,wob=.08); lamps(k,Y,7.35,8); n=6
    P=lambda R,q: Polygon([(A(90+i*180/n)[0]*(R if i%2==0 else q),A(90+i*180/n)[1]*(R if i%2==0 else q)) for i in range(2*n)])
    k.slab(P(6.9,4.6),Y,Y+1.1,'wolive','tolive'); k.slab(P(6.9,4.6).difference(P(6.3,4.15)),Y+1.1,Y+1.5,'stone','tolive'); k.slab(P(4.0,3.1),Y+1.1,Y+2.2,'wolive','tolive'); y=Y+2.2
    for i in range(n):
        a=90+i*60; c,s=A(a)
        with k.at(c*5.5,Y+1.1,s*5.5,90-a): k.lathe(0,0,0,[(0,0),(.62,0),(.62,.3),(0,.3)],'gun',20); k.box(0,.3,-.1,.8,.5,.9,'tolive',.1,taper=.8); [k.cyl(q*.18,.55,.2,.08,1.3,'gun',12,rx=90) for q in (-1,1)]; k.box(0,.8,-.1,.3,.14,.3,'redg',.02)
        for q in (-1,1):
            with k.at(A(a+q*17)[0]*4.95,Y+.4,A(a+q*17)[1]*4.95,90-a-q*38): k.box(0,0,0,.8,.28,.1,'winh',0); k.light(0,.1,.5,'#ffb050',.8)
    k.lathe(0,y,0,[(0,0),(1.9,0),(1.9,.5),(1.5,.6),(0,.6)],'gun',30); k.box(0,y+.6,-.2,2.0,1.4,2.4,'tolive',.2,taper=.85); k.box(0,y+1.1,1.02,.9,.16,.08,'winh',0)
    d=np.array([0,.50,.866]); p0=np.array([0,y+1.7,.2])
    rod(k,[tuple(p0-d*1.2),tuple(p0+d*1.5),tuple(p0+d*5.2)],.52,'gun',20,.36); [k.beam(tuple(p0+d*q),tuple(p0+d*(q+.25)),1.0-.07*q,'brass') for q in (1.1,2.3,3.5)]; k.beam(tuple(p0+d*5.0),tuple(p0+d*5.6),.95,'hulld'); k.light(0,y+2.6,2.4,'#ffa040',5)
    for a in (30,150,270): B(k,A(a)[0]*2.75,y if False else Y+2.2,A(a)[1]*2.75,1.0,1.1,.9,90-a,1,'wolive',lit=1.)
    for i,a in enumerate((16,44,136,164,196,224,256,284,316,344)): B(k,A(a)[0]*6.95,Y,A(a)[1]*6.95,1.4,1.1+.5*(i%3),1.0,90-a,1+(i%3==2),('wolive','slate','walld')[i%3],lit=.8)
    for x in np.linspace(-2.6,2.6,6): person(k,x,Y,6.9 if abs(x)>1 else 7.0,0,'navy')
    for a in (60,120): mech(k,A(a)[0]*6.0,Y,A(a)[1]*6.0,90-a,1,1.05)
    for a in (0,180,240,300): mech(k,A(a)[0]*5.9,Y,A(a)[1]*5.9,90-a,0,1.)
    antenna(k,-1.6,y,-1.8,3.); crowd(k,24,(6.75,7.5),Y); truck(k,-5.4,Y,4.6,40,1); clutter(k,5.2,Y,4.4,1.2,.8,7)
def mining2(k):
    """a pit that has got down to something warm"""
    r=k.rng; base(k,floor='rock',m='slate'); k.slab(disc(8.8),Y,Y+.08,'rockd'); ringroad(k,Y+.28,8.15,wob=.08); lamps(k,Y,7.35,8)
    L=[(6.8,5.6,.8),(5.7,4.5,1.7),(4.6,3.3,2.6)]
    k.slab(ringsl(6.9,1.6),Y,Y+.5,'rock','rockd')
    for i in range(3): R=6.9-i*.0; k.slab(ringsl(6.9-.75*i,5.6-.0*i+.0),Y+.5+i*.55,Y+1.05+i*.55,'rock' if i%2 else 'rockd','rockd') if 6.9-.75*i>5.65 else None
    k.cyl(0,Y+.02,0,1.6,.2,'hot',26); k.light(0,Y+1.4,0,'#ff6a24',22); k.light(0,Y+3.2,1.4,'#ff8a40',8)
    for i in range(16): a=i*22.5+r.uniform(-5,5); rockm(k,A(a)[0]*1.75,Y+.45,A(a)[1]*1.75,r.uniform(.28,.5),'rockd')
    for s in (-1,1): truss(k,(s*2.3,Y+.5,-1.6),(s*.5,Y+6.4,0),.4,'yellow'); truss(k,(s*2.3,Y+.5,1.8),(s*.5,Y+6.4,0),.4,'yellow')
    k.box(0,Y+6.2,0,1.7,.4,1.5,'hulld',.06); [k.lathe(s*.45,Y+7.15,0,[(.62,-.06),(.74,0),(.62,.06),(.5,0)],'gun',26,rz=90) for s in (-1,1)]; [k.cyl(s*.45,Y+.6,.0,.03,5.8,'steel',6) for s in (-1,1)]; k.box(0,Y+1.6,0,.9,.7,.9,'copper',.06); k.ball(0,Y+7.9,0,.12,'redg',8)
    for i in range(30):
        a=r.uniform(0,360); d=r.uniform(5.7,6.8); m=r.choice(['rock','rockd','ice','brass','rock']); 
        if m=='ice': crystal(k,A(a)[0]*d,Y+1.0,A(a)[1]*d,.16,r.uniform(.5,1.1),r.uniform(-15,15),r.uniform(-15,15))
        else: rockm(k,A(a)[0]*d,Y+1.1,A(a)[1]*d,r.uniform(.2,.5),m)
    for a in (40,160,280): # excavators round the rim
        with k.at(A(a)[0]*3.9,Y+.5,A(a)[1]*3.9,-90-a):
            [k.box(q*.45,0,0,.26,.28,1.3,'black',.06) for q in (-1,1)]; k.box(0,.28,-.1,1.05,.65,1.1,'yellow',.08); k.box(.2,.5,.46,.5,.36,.04,'winh',0); k.beam((-.2,.8,.3),(-.2,1.9,1.3),.22,'yellow'); k.beam((-.2,1.9,1.3),(-.2,.6,2.1),.18,'yellow'); k.box(-.2,.25,2.1,.6,.4,.4,'gun',.05); k.light(0,1.1,.9,'#ffc070',2)
    conveyor(k,3.2,Y+.5,2.2,3.2,50,load='ore'); conveyor(k,-3.0,Y+.5,-2.6,3.0,48,load='ore')
    for a in (95,215,335): mech(k,A(a)[0]*3.6,Y+.5,A(a)[1]*3.6,-90-a,2,1.)
    for i,a in enumerate((12,44,76,108,140,172,204,236,268,300,332)): (Tk(k,A(a)[0]*6.2,Y+1.05,A(a)[1]*6.2,.45,1.6,'rust') if i%4==1 else B(k,A(a)[0]*6.2,Y+1.05,A(a)[1]*6.2,1.4,1.2+.7*(i%3),1.0,90-a,1+(i%3==2),('wall','rust','walld')[i%3],lit=.85))
    crane(k,-5.0,Y+.5,1.0,4.2,3.4,ry=20); crowd(k,24,(2.4,5.2),Y+.5); crowd(k,18,(6.75,7.5),Y); clutter(k,1.2,Y+.5,4.6,2.0,.7,9)
def shipyard2(k):
    """built standing up, because it was going to have to leave that way"""
    r=k.rng; base(k,floor='plate'); ringroad(k,Y+.25,8.15,wob=.08); lamps(k,Y,7.35,9); k.slab(disc(3.4),Y,Y+.5,'gun','yellow'); y=Y+.5
    k.lathe(0,y+.9,0,[(0,0),(1.0,0),(1.35,.5),(1.5,1.6),(1.45,3.4),(1.15,5.0),(.6,6.4),(.12,7.2),(0,7.2)],'hull',30)
    for i,h in enumerate((1.6,2.9,4.2,5.4)): k.lathe(0,y+.9+h,0,[(1.36-.0*i if i<2 else 1.36-.14*(i-1),0),(1.60-.13*max(0,i-1),.05),(1.60-.13*max(0,i-1),.2),(1.3-.14*max(0,i-1),.26)],('brass','hulld','red','brass')[i],30)
    for a in (0,120,240): c,s=A(a+30); k.box(c*1.75,y+.4,s*1.75,1.3,2.6,.22,'red',.05,ry=-a-30,taper=.6); k.lathe(c*.62,y+.15,s*.62,[(.5,0),(.34,.8),(0,.8)],'gun',16); k.light(c*.9,y+.3,s*.9,'#58a8ff',2)
    for a in range(0,360,40):
        for h in (2.0,3.5): k.box(A(a)[0]*1.5,y+.9+h,A(a)[1]*1.5,.1,.3,.22,'winh',.0,ry=-a)
    for i in range(6):
        a=i*60; c,s=A(a); truss(k,(c*3.0,y,s*3.0),(c*3.0,y+6.6,s*3.0),.42,'bronze')
        for h in (1.8,3.6,5.4):
            c2,s2=A(a+60)
            if i!=1: k.beam((c*3.0,y+h,s*3.0),(c2*3.0,y+h,s2*3.0),.75,'plated',.10); railing(k,[(c*3.3,y+h+.06,s*3.3),(c2*3.3,y+h+.06,s2*3.3)])
            (i%2==0) and k.beam((c*2.7,y+h,s*2.7),(c*1.65,y+h,s*1.65),.4,'yellow',.10); k.light(c*2.3,y+h+.6,s*2.3,'#ffb860',1.6)
    crane(k,-5.3,Y,-.5,6.6,4.6,ry=8); crane(k,4.9,Y,-3.0,5.4,3.6,ry=215)
    with k.at(4.6,Y+.2,2.6,50,sc=.42): capital(k,8.,1.6,1.2,0,1,0,1)
    with k.at(-4.2,Y+.2,4.2,-40,sc=.34): capital(k,7.,1.5,1.1,0,1,0,1)
    gantry(k,4.6,Y,2.6,3.2,2.6,ry=50,depth=1.3); gantry(k,-4.2,Y,4.2,2.8,2.2,ry=-40,depth=1.1)
    for i,a in enumerate((2,78,102,178,206,232,256,280,306,334)): B(k,A(a)[0]*7.0,Y,A(a)[1]*7.0,1.5,1.4+.8*(i%3),1.0,90-a,1+(i%3),('wall','rust','slate')[i%3],lit=.9)
    mech(k,1.4,Y,5.0,10,1,1.15); mech(k,-1.6,Y,5.4,-20,2,1.05); mech(k,-2.6,Y,-5.2,160,0,1.); crowd(k,28,(3.7,6.7),Y); crowd(k,14,(6.6,7.5),Y); clutter(k,.2,Y,6.1,2.4,.6,9); conveyor(k,-5.2,Y,-3.6,2.4,60,load='ingot')
def foundry2(k):
    """three furnaces, saw-tooth roofs, and the long red river"""
    r=k.rng; k.swap.update(wall='wred'); base(k); ringroad(k,Y+.25,8.15,wob=.08); lamps(k,Y,7.35,9); k.slab(Polygon([(-5.6,-4.2),(5.6,-4.2),(6.2,1.0),(4.4,4.6),(-4.4,4.6),(-6.2,1.0)]),Y,Y+.4,'plated','rust'); y=Y+.4
    for i,x in enumerate((-3.5,0,3.5)):
        k.lathe(x,y,-2.6,[(0,0),(1.25,0),(1.35,.6),(1.05,2.2),(.75,3.8),(.8,4.0),(.55,4.0),(.5,3.8),(0,3.7)],'rust',24); [k.lathe(x,y+h,-2.6,[(q,0),(q+.14,.05),(q+.14,.2),(q,.25)],'gun',24) for h,q in ((.7,1.28),(1.9,1.08),(3.0,.88))]; k.cyl(x,y+3.85,-2.6,.5,.12,'hot',18); k.light(x,y+4.7,-2.6,'#ff7a30',7); k.vent(x,y+4.4,-2.6,1.)
        k.box(x,y,-1.35,.7,.8,.3,'dark',.05); k.box(x,y+.05,-1.18,.44,.5,.06,'hotw',0); k.light(x,y+.5,-.5,'#ff6a24',4)
        k.beam((x,y+.14,-1.1),(x,y+.10,.7),.5,'dark',.2); k.beam((x,y+.22,-1.1),(x,y+.18,.7),.3,'hot',.06)
        if i<2: k.tube([(x+.8,y+3.2,-2.6),(x+1.75,y+3.7,-2.6),(x+2.7,y+3.2,-2.6)],.2,'copper',12)
    k.beam((-4.5,y+.10,.8),(4.5,y+.10,.8),.6,'dark',.2); k.beam((-4.4,y+.2,.8),(4.4,y+.2,.8),.38,'hot',.06); [k.light(x,y+1.,1.2,'#ff6a24',3) for x in (-3,-1,1,3)]
    for i in range(5): # saw-tooth hall
        x=-3.6+i*1.8; k.box(x,y,3.1,1.74,1.5,1.9,'wred',.04); k.slab(Polygon([(x-.87,2.15),(x+.87,2.15),(x+.87,4.05),(x-.87,4.05)]),y+1.5,y+1.6,'slate'); k.box(x-.35,y+1.6,3.1,.95,.36,1.86,'slate',.02); k.box(x-.80,y+1.6,3.1,.10,.75,1.86,'winh' if i%2==0 else 'win',0); 
        with k.at(x,y+.35,4.06): window(k,1.1,.8); k.light(0,.3,.6,'#ffa040',1.4)
    for i in range(4): k.cyl(-5.0+i*.0,y,-1.4+i*.75 if False else -1.0+i*.6,.22,.9,'copper',12)
    for i,a in enumerate((8,40,72,104,136,168,200,232,264,296,328)): c,s=A(a); B(k,c*7.05,Y,s*7.05,1.4,1.3+.8*(i%3),1.0,90-a,1+(i%3),('rust','wred','slate')[i%3],lit=.85)
    chimney(k,-5.0,y,-2.4,.36,6.4,'rust',glow=True); chimney(k,5.2,y,-2.2,.36,5.6,'rust',glow=True); chimney(k,1.75,y,-3.6,.3,5.8,'rust',glow=True)
    mech(k,-2.0,y,1.9,20,1,.95); mech(k,5.0,y,1.2,-60,2,.95); mech(k,0,Y,5.7,0,0,1.05); conveyor(k,-1.0,Y,6.0,3.0,90,load='ingot'); crowd(k,20,(5.4,7.0),Y); crowd(k,16,(6.75,7.5),Y); crowd(k,10,(1.4,4.2),y,((0,.8,1.0),)); clutter(k,3.2,Y,5.6,1.6,.7,9)
def ice2(k):
    """they've been sawing it up for a hundred years and it keeps growing back"""
    r=k.rng; k.swap.update(bronze='tblue',wall='wblue',plated='slate'); base(k,floor='snow',trim='steel',m='slate'); ringroad(k,Y+.25,8.15,wob=.08); lamps(k,Y,7.35,9)
    k.slab(disc(6.5),Y,Y+.4,'snow','rock'); y=Y+.4; lake=disc(4.9); holes=[Polygon([(x,z),(x+1.1,z),(x+1.1,z+.9),(x,z+.9)]) for x,z in ((-.4,1.6),(.9,1.6),(2.2,1.4),(-.4,2.7),(.9,2.7))]
    L=lake
    for h in holes: L=L.difference(h)
    k.slab(L,y,y+.30,'ice'); k.slab(disc(4.8),y,y+.06,'water')
    for x in np.linspace(-4,4,9): k.box(x,y+.30,-.3,.04,.02,5.4*math.sqrt(max(.1,1-(x/5)**2)),'icel',0)
    for i in range(5): # stacked blocks
        for j in range(5-i): k.box(-3.1+j*.72+i*.36,y+.3+i*.56,.6,.68,.54,.9,'ice' if (i+j)%3 else 'icel',.03)
    k.light(-2.0,y+1.6,1.7,'#6fb0ff',4)
    for x,z,R_ in ((-2.6,-2.4,1.25),(0.1,-3.0,1.5),(2.8,-2.2,1.15)): # domes
        k.lathe(x,y+.3,z,[(0,0),(R_,0),(R_*.97,R_*.35),(R_*.8,R_*.68),(R_*.45,R_*.92),(0,R_)],'snow',22); [k.lathe(x,y+.3+h*R_,z,[(q*R_,0),(q*R_+.03,.02),(q*R_,.04)],'ice',22) for h,q in ((.3,.97),(.62,.84))]; k.box(x,y+.3,z+R_*.95,.7,.75,.6,'snow',.12); k.box(x,y+.32,z+R_*.95+.29,.4,.55,.04,'winh',0); k.light(x,y+.8,z+R_+.9,'#ffb050',2.5); k.cyl(x+R_*.4,y+.3+R_*.7,z,.1,.7,'gun',10)
    with k.at(3.2,y+.3,.6,-30): # the saw
        k.box(0,0,0,1.5,.5,2.0,'red',.08); k.box(0,.5,-.5,1.1,.8,.8,'cream',.08); k.box(0,.75,-.08,.9,.4,.05,'winh',0); k.lathe(0,.5,1.7,[(0,-.04),(.95,-.04),(.95,.04),(0,.04)],'steel',28,rz=90); k.beam((0,.6,.6),(0,.6,1.7),.3,'yellow'); [k.box(q*.8,-.05,0,.24,.4,2.2,'black',.08) for q in (-1,1)]; k.light(0,1.2,1.2,'#ffd080',3)
    gantry(k,.8,y+.3,2.4,4.2,2.6,ry=0,hook=.7,depth=1.2); crane(k,-4.9,Y+.4,-1.0,4.4,3.6,ry=40)
    for i,a in enumerate((8,40,72,104,136,168,200,232,264,296,328)): c,s=A(a); (Tk(k,c*7.05,Y,s*7.05,.5,2.0,'cream') if i%4==2 else B(k,c*7.05,Y,s*7.05,1.4,1.2+.8*(i%3),1.0,90-a,1+(i%3),('wblue','slate','wall')[i%3],lit=.95))
    for i in range(22): a=r.uniform(0,360); crystal(k,A(a)[0]*r.uniform(5.2,6.3),y,A(a)[1]*r.uniform(5.2,6.3),r.uniform(.10,.22),r.uniform(.4,1.4),r.uniform(-16,16),r.uniform(-16,16))
    for a in (120,200,300,20): tree(k,A(a)[0]*5.8,y,A(a)[1]*5.8,1.1,'snow')
    mech(k,-.9,y+.3,3.4 if False else -.6,20,1,1.); mech(k,4.0,y+.3,-.4,-60,2,.95); mech(k,-5.5,y,2.2,50,0,.9); conveyor(k,-1.2,y,5.6,2.8,80,load='crate'); crowd(k,22,(5.1,6.2),y); crowd(k,16,(6.75,7.5),Y)
ALL=['farm2','garden2','energy2','research2','military2','mining2','shipyard2','foundry2','ice2']
