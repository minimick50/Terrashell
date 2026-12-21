import os
from kit import *
import random
R=10.
def _person_v1(k,x,y,z,ry=0,m=None,pose=None,hat=None,sc=1.):
    if k.lod: return
    r=k.rng; m=m or r.choice(['blue','blue','navy','tan','cloths','clothr','green']); pose=pose or r.choice(['stand','walk','work','stand']); hat=hat or r.choice(['yellow','orange','dark','navy','tan'])
    a={'stand':(4,-4,8,-8),'walk':(22,-22,-25,25),'work':(6,-10,-70,-55)}[pose]
    with k.at(x,y,z,ry,sc=sc*.92):
        for i,sx in enumerate((-.058,.058)):
            k.part=1+i
            with k.at(sx,.36,0,rx=a[i]): k.box(0,-.36,0,.09,.36,.1,'navy' if m!='navy' else 'tan',b=0); k.box(0,-.36,.025,.095,.07,.16,'black',b=0)
            k.part=3+i
            with k.at(sx*2.5,.64,0,rx=a[2+i],rz=8 if i else -8): k.box(0,-.27,0,.075,.28,.085,m,b=0); k.box(0,-.33,0,.065,.07,.07,'skin',b=0)
            k.part=0
        k.box(0,.34,0,.22,.33,.14,m,b=.02,taper=1.12); k.box(0,.36,0,.235,.05,.15,'dark',b=0)
        if r.random()<.5: k.box(0,.44,-.1,.15,.2,.08,'tan',b=.01)
        k.ball(0,.76,.005,.078,'skin',8); k.ball(0,.775,-.003,.092,hat,8,half=True); k.cyl(0,.77,.02,.105,.018,hat,8,b=0)
def person(k,x,y,z,ry=0,m=None,pose=None,hat=None,sc=1.):
    # the cities were laid out with the first figures drawing from the shared dice, so they still roll, unseen, and nothing else moves
    if k.lod: return
    L=(k.P,k.N,k.C,k.E,k.A,k.I); c=[len(q) for q in L]; n=k.n; seed=k.rng.random.__self__.getstate()[1][3]+int(x*97)+int(z*131); _person_v1(k,x,y,z,ry,m,pose,hat,sc)
    for q,e in zip(L,c): del q[e:]
    k.n=n; old=k.rng; k.rng=random.Random(seed)
    try: _person(k,k.rng,x,y,z,ry,m,pose,hat,sc)
    finally: k.rng=old
def _person(k,r_,x,y,z,ry=0,m=None,pose=None,hat=None,sc=1.):
    """rounded little figure. legs are parts 1 and 2, arms 3 and 4, so the game can swing them"""
    if k.lod: return
    r=r_; m=m or r.choice(['blue','navy','tan','cloths','clothr','green','rust','cream']); pose=pose or r.choice(['stand','walk','work','stand']); hat=hat or r.choice(['yellow','orange','dark','navy','tan','rust'])
    a={'stand':(4,-4,8,-8),'walk':(22,-22,-25,25),'work':(6,-10,-70,-55)}[pose]; kind=r.choice(['coat','overall','vest','coat','jumper']); skin=r.choice(['skin','skin','skin2','skin3']); hair=r.choice(['black','brownh','rust','cream','dark']); top=r.choice(['hard','hard','cap','hair','hood','hair','brim']); legs='navy' if m!='navy' else 'tan'
    if kind=='overall': legs=m
    hand=skin if r.random()<.7 else 'tan'
    with k.at(x,y,z,ry,sc=sc*.92):
        def flat(sx,sz): k.T=k.T@np.diag([sx,1.,sz,1.])
        for i,sx in enumerate((-.055,.055)):
            k.part=1+i
            with k.at(sx,.36,0,rx=a[i]):
                k.lathe(0,-.33,0,[(.036,0),(.040,.10),(.047,.18),(.056,.30),(.050,.36)],legs,8,smooth=True)
                k.lathe(0,-.36,0,[(.050,0),(.052,.05),(.047,.13),(.050,.14),(.0,.145)],'black',8,smooth=True); k.box(0,-.36,.055,.078,.055,.09,'black',b=.018)
            k.part=3+i
            with k.at(sx*2.5,.64,0,rx=a[2+i],rz=8 if i else -8):
                k.ball(0,0,0,.047,m if kind!='vest' else 'cream',10); k.lathe(0,-.27,0,[(.034,0),(.037,.04),(.040,.14),(.047,.24),(.046,.28)],m if kind!='vest' else 'cream',9,smooth=True); k.ball(0,-.295,.006,.034,hand,8)
            k.part=0
        with k.at(0,0,0): 
            flat(1.,.66); k.lathe(0,.34,0,[(.098,0),(.104,.06),(.098,.12),(.120,.23),(.118,.29),(.060,.335),(.036,.35)],m if kind!='vest' else 'cream',12,smooth=True)
            if kind=='coat': k.lathe(0,.19,0,[(.150,0),(.128,.10),(.109,.2)],m,12,smooth=True)
            if kind=='vest': k.lathe(0,.42,0,[(.106,0),(.124,.14),(.124,.20),(.085,.235)],m,12,smooth=True)
            k.lathe(0,.385,0,[(.109,0),(.112,.012),(.109,.04)],'dark',12)
        if kind=='overall':
            for q in (-.05,.05): k.box(q,.50,.066,.022,.16,.018,'dark',b=0)
            k.box(0,.47,.07,.10,.09,.014,m,b=0)
        k.box(.035,.385,.076,.03,.035,.012,'brass',b=0)
        t=r.random()
        if t<.28: k.box(0,.45,-.105,.15,.19,.075,'tan',b=.02); k.cyl(0,.645,-.105,.035,.15,'clothr',8,rz=90)
        elif t<.45: k.box(.12,.30,-.01,.05,.11,.10,'brownh',b=.012)
        elif t<.58: k.lathe(0,.655,0,[(.062,0),(.070,.02),(.056,.05)],r.choice(['clothr','yellow','cloths']),10,smooth=True); k.box(.04,.50,.085,.045,.17,.014,'clothr',b=0)
        k.cyl(0,.66,0,.030,.06,skin,8,b=0); k.ball(0,.765,.004,.073,skin,12,sy=1.12); k.ball(0,.755,.079,.013,skin,6)
        for q in (-.026,.026): k.ball(q,.775,.071,.0095,'black',6)
        if r.random()<.22: k.ball(0,.715,.034,.054,hair,8,sy=.8)
        if top=='hard': k.ball(0,.787,-.002,.089,hat,14,half=True); k.lathe(0,.784,.012,[(.088,0),(.112,.004),(.088,.012)],hat,14); k.box(0,.80,0,.022,.082,.15,hat,b=.008)
        elif top=='cap': k.ball(0,.79,-.004,.084,hat,12,half=True,sy=.8); k.box(0,.79,.094,.10,.012,.07,hat,b=.004)
        elif top=='brim': k.lathe(0,.80,0,[(.135,0),(.135,.008),(.078,.016),(.070,.085),(.0,.09)],hat,14,smooth=False)
        elif top=='hood': k.ball(0,.776,-.030,.093,m,12,sy=1.1)
        else: k.ball(0,.79,-.014,.083,hair,12,sy=1.); k.ball(0,.79,-.09,.036,hair,8) if r.random()<.45 else None
        if top in('hard','cap') and r.random()<.35: k.lathe(0,.80,0,[(.086,0),(.094,.012),(.086,.026)],'dark',12); [k.ball(q,.813,.084,.021,'cyang',8) for q in (-.028,.028)]
def mech(k,x,y,z,ry=0,v=0,sc=1.,m='gun',m2='bronze',pose=0):
    if k.lod==2: return
    with k.at(x,y,z,ry,sc=sc):
        g=10 if pose else 4
        for i,sx in enumerate((-1,1)):
            k.part=1+i
            with k.at(sx*.24,.98,0,rx=-g*sx):
                k.cyl(0,0,0,.12,.16,m2,10,rz=90*-sx); k.box(0,-.42,.03,.2,.46,.24,m,.04); k.box(0,-.34,.16,.15,.3,.06,m2,.02)
                k.cyl(-.11,-.46,0,.1,.22,'dark',10,rz=-90)
                with k.at(0,-.44,0,rx=14): k.box(0,-.44,0,.25,.46,.28,m,.05,taper=.75); k.box(0,-.36,.15,.17,.3,.05,m2,.02); k.tube([(sx*.13,-.05,-.1),(sx*.15,-.36,-.12)],.025,'steel',6,flange=False)
                k.box(0,-.98,.05,.3,.12,.46,'dark',.03); k.box(-.08,-.98,.3,.1,.09,.14,m,.02); k.box(.08,-.98,.3,.1,.09,.14,m,.02)
            k.part=3+i
            with k.at(sx*.5,1.62,0,rx=(-18 if v!=1 else -60)+g*sx,rz=sx*7):
                k.ball(0,.02,0,.2,m,10); k.box(sx*.04,-.02,0,.3,.2,.36,m2,.05,taper=.75); k.box(0,-.4,0,.15,.4,.17,m,.03); k.cyl(-.09,-.42,0,.085,.18,'dark',8,rz=-90)
                with k.at(0,-.4,0,rx=-28):
                    k.box(0,-.42,0,.22,.42,.24,m,.04,taper=.8); k.box(sx*.1,-.36,0,.05,.3,.18,m2,.015)
                    if v==2 and i: k.cyl(0,-.95,0,.08,.6,'dark',10); k.cyl(0,-1.,0,.1,.12,m2,10)
                    else:
                        for a in (-.07,0,.07): k.box(a,-.58,.05,.05,.18,.06,'dark',.01)
                        k.box(0,-.54,-.07,.12,.14,.05,'dark',.01)
            k.part=0
        k.box(0,.92,0,.42,.2,.3,'dark',.04); k.cyl(0,1.08,0,.15,.12,'steel',10)
        k.box(0,1.16,0,.72,.54,.46,m,.08,taper=.9); k.box(0,1.28,.22,.46,.34,.12,m2,.05,taper=.8); k.box(0,1.36,.29,.2,.07,.03,'winh',0)
        k.box(-.22,1.34,.25,.1,.2,.05,'dark',.01); k.box(.22,1.34,.25,.1,.2,.05,'dark',.01)
        k.box(0,1.22,-.3,.5,.44,.2,'dark',.04); 
        for sx in (-.15,.15): k.cyl(sx,1.5,-.32,.06,.34,m2,8); 
        if v==0: k.box(0,1.7,.04,.24,.18,.26,m,.05,taper=.8); k.box(0,1.77,.16,.18,.05,.03,'win',0); k.beam((.1,1.86,0),(.12,2.1,-.03),.015,'steel')
        elif v==1: k.ball(0,1.68,.04,.18,m2,10,half=True); k.box(0,1.7,.2,.12,.07,.04,'cyang',0)
        else: k.box(0,1.68,0,.34,.1,.3,m2,.03); k.cyl(0,1.74,.1,.06,.3,'dark',8,rx=90); k.box(.12,1.78,.08,.08,.1,.1,'win',0)
def beast(k,x,y,z,ry=0,sc=1.):
    with k.at(x,y,z,ry,sc=sc):
        k.box(0,1.,-.1,1.,.7,1.9,'bronze',.12,taper=.8); k.box(0,1.3,-.1,.6,.5,1.4,'brass',.1,taper=.6); k.box(0,1.05,1.05,.6,.5,.5,'gun',.08,taper=.8)
        for sx in (-.16,.16): k.box(sx,1.25,1.31,.12,.08,.03,'hotw',0)
        for sx in (-1,1):
            for sz in (-.7,.7):
                k.ball(sx*.55,1.2,sz,.26,'gun',10); k.beam((sx*.6,1.15,sz),(sx*.85,.62,sz+.15),.22,'bronze'); k.beam((sx*.85,.62,sz+.15),(sx*.78,.1,sz),.18,'dark'); k.box(sx*.78,0,sz+.05,.34,.12,.42,'dark',.03)
        for i in range(4): k.cyl(-.25+i*.17,1.75,-.5,.05,.3,'copper',8)
def truck(k,x,y,z,ry=0,v=0,m='bronze'):
    with k.at(x,y,z,ry):
        w=.36
        for sx in (-1,1):
            for sz in (-.34,0,.34)[:: (1 if v!=1 else 2)]: k.cyl(sx*w*.46-.04,.1,sz,.1,.08,'black',10,rz=-90)
        k.box(0,.1,0,w,.1,1.0 if v!=1 else .85,'dark',.02)
        if v==0: k.box(0,.19,.34,w,.28,.3,m,.04,taper=.85); k.box(0,.3,.485,w*.7,.1,.02,'wind',0); k.box(0,.2,-.16,w*1.05,.22,.62,'plated',.03); [k.box((i-1)*.1,.4,-.16+.14*(i%2),.14,.12,.2,'wood',.01) for i in range(3)]
        elif v==1: k.box(0,.17,0,w*1.05,.15,.8,m,.05); k.box(0,.3,-.05,w*.86,.15,.42,'black',.05,taper=.75); k.box(0,.33,.15,w*.6,.07,.02,'wind',0)
        elif v==2: k.box(0,.19,.36,w,.26,.26,m,.04); k.box(0,.3,.485,w*.7,.1,.02,'wind',0); k.cyl(0,.36,.18,.17,.7,'steel',12,rx=-90)
        else: k.box(0,.16,0,w*1.15,.22,.95,m,.05,taper=.85); k.box(0,.36,-.06,w*.7,.16,.4,'gun',.04,taper=.8); k.cyl(0,.44,.12,.035,.6,'dark',8,rx=90)
        for sx in (-.12,.12): k.box(sx,.2,.5,.06,.05,.02,'lamp',0); k.box(sx,.2,-.5 if v!=1 else -.42,.05,.04,.02,'redg',0)
def window(k,w,h,m='win',nx=2,ny=2,fr='dark'):
    """centred at origin facing +z"""
    k.box(0,-h/2,.0,w,h,.05,m,0)
    if k.lod: return
    t=.05
    for sx in (-1,1): k.box(sx*(w/2+t/2),-h/2-t,.03,t,h+2*t,.1,fr,.01)
    for sy in (-h/2-t,h/2): k.box(0,sy,.03,w,t,.1,fr,.01)
    for i in range(1,nx): k.box(-w/2+w*i/nx,-h/2,.03,.025,h,.04,fr,0)
    for i in range(1,ny): k.box(0,-h/2+h*i/ny-.012,.03,w,.025,.04,fr,0)
def railing(k,pts,y=None,h=.34,m='bronze'):
    if k.lod: return
    for a,b in zip(pts[:-1],pts[1:]):
        a=np.array(a,float);b=np.array(b,float)
        L=np.linalg.norm(b-a); n=max(1,int(L/.45))
        for i in range(n+1): q=a+(b-a)*i/n; k.box(q[0],q[1],q[2],.028,h,.028,m,0)
        for f in (.55,1.): k.beam(a+[0,h*f,0],b+[0,h*f,0],.03,m)
def ladder(k,x,y,z,h,ry=0,m='bronze'):
    if k.lod: return
    with k.at(x,y,z,ry):
        for sx in (-.13,.13): k.box(sx,0,0,.035,h,.05,m,0)
        for i in range(int(h/.16)): k.box(0,.08+i*.16,0,.26,.025,.03,m,0)
def stairs(k,x,y,z,h,w=.6,ry=0,m='plated',run=1.):
    n=max(2,int(h/.17))
    with k.at(x,y,z,ry):
        for i in range(n): k.box(0,h*(i+1)/n-.05,-run*h*(i/n),w,.05,run*h/n*1.15,m,0)
        for sx in (-w/2,w/2):
            k.beam((sx,0,.05),(sx,h,-run*h),.07,'dark',.16)
            if not k.lod:
                k.beam((sx,.36,.05),(sx,h+.36,-run*h),.03,'bronze')
                for i in range(0,n+1,3): k.box(sx,h*i/n,-run*h*i/n,.025,.36,.025,'bronze',0)
def truss(k,p,q,w=.35,m='bronze',t=.07):
    p,q=np.array(p,float),np.array(q,float);d=q-p;L=np.linalg.norm(d);f=d/L;up=np.array([0,1.,0]) if abs(f[1])<.9 else np.array([0,0,1.]);s=np.cross(f,up);s/=np.linalg.norm(s);u=np.cross(s,f)
    c=[p+s*a*w/2+u*b*w/2 for a,b in((-1,-1),(1,-1),(1,1),(-1,1))]
    for x in c: k.beam(x,x+d,t,m)
    if k.lod==2: k.beam(p,q,w*.7,m); return
    n=max(1,round(L/w))
    for i in range(n):
        a,b=f*L*i/n,f*L*(i+1)/n
        # struts stop at the face of the main beams: buried ends bake black
        for j in range(4):
            for u_,v_ in ((c[j]+(a if i%2 else b),c[(j+1)%4]+(b if i%2 else a)),(c[j]+b,c[(j+1)%4]+b)):
                e=v_-u_; l_=np.linalg.norm(e); e=e/l_*min(t*.95,l_*.2); k.beam(u_+e,v_-e,t*.6,m)
def lamp(k,x,y,z,h=.9,ry=0,p=.5):
    k.cyl(x,y,z,.05,.08,'dark',8); k.box(x,y,z,.04,h,.04,'dark',0)
    with k.at(x,y+h,z,ry): k.box(0,-.02,.1,.05,.04,.26,'dark',0); k.box(0,-.08,.2,.1,.06,.14,'lamp',0); k.light(0,-.2,.2,'#ffb868',p)
def barrel(k,x,y,z,m=None): m=m or k.rng.choice(['rust','bronze','gun','copper']); k.lathe(x,y,z,[(0,0),(.12,0),(.13,.12),(.12,.13),(.13,.25),(.12,.26),(.12,.36),(.1,.37),(.1,.35),(0,.35)],m,10)
def crate(k,x,y,z,s=.28,ry=None,m=None):
    m=m or k.rng.choice(['wood','tan','plated','green','rust']); ry=k.rng.uniform(0,90) if ry is None else ry
    with k.at(x,y,z,ry):
        k.box(0,0,0,s,s*.8,s,m,.015)
        if not k.lod:
            for sx in (-1,1): k.box(sx*s*.4,-.0,0,s*.1,s*.84,s*1.04,'dark',0)
def clutter(k,x,y,z,w,d,n):
    for _ in range(n):
        a,b=x+k.rng.uniform(-w/2,w/2),z+k.rng.uniform(-d/2,d/2); t=k.rng.random()
        if t<.35: barrel(k,a,y,b)
        elif t<.8: crate(k,a,y,b,k.rng.uniform(.18,.34))
        elif t<.9: k.cyl(a,y+.09,b,.09,k.rng.uniform(.4,.8),'copper',8,rx=90,ry=k.rng.uniform(0,180))
        else: k.box(a,y,b,.35,.25,.25,'gun',.03,ry=k.rng.uniform(0,90)); k.box(a,y+.25,b,.1,.08,.1,'brass',.01)
def tank(k,x,y,z,r,h,m='copper',legs=False,top='dome'):
    if legs:
        for i in range(4): a=math.pi/4+i*math.pi/2; k.box(x+math.cos(a)*r*.75,y,z+math.sin(a)*r*.75,.1,h*.22,.1,'dark',.01)
        y+=h*.2
    p=[(0,0),(r*.9,0),(r,.08)]; nb=max(2,int(h/.7))
    for i in range(1,nb): q=h*.82*i/nb; p+=[(r,q-.05),(r*1.06,q-.04),(r*1.06,q+.04),(r,q+.05)]
    p+=[(r,h*.8),(r*1.07,h*.805),(r*1.07,h*.85),(r*.98,h*.86)]
    k.lathe(x,y,z,p+[(r*.97,h*.86),(0,h*.86)],m,24)
    if top=='dome':
        t=np.linspace(0,math.pi/2,7); k.lathe(x,y+h*.86,z,[(r*.97*math.cos(a),r*.7*math.sin(a)) for a in t],m,24,smooth=True)
        k.cyl(x,y+h*.86+r*.62,z,r*.22,r*.28,'dark',12); k.cyl(x,y+h*.86+r*.88,z,r*.3,.06,'bronze',12)
    else: k.cyl(x,y+h*.86,z,r*.8,h*.1,'dark',20); k.cyl(x,y+h*.95,z,r*.35,h*.14,'bronze',14); k.cyl(x,y+h*1.06,z,r*.45,.07,'dark',14)
    if not k.lod:
        for i in range(12): a=i*math.pi/6; k.box(x+math.cos(a)*r*1.03,y+h*.8,z+math.sin(a)*r*1.03,.05,.08,.05,'brass',0)
        ladder(k,x,y,z+r+.05,h*.85)
def reactor(k,x,y,z,r=.75,h=2.6,g='hot',c='#ff5a20',gw='hotw',m='gun'):
    k.cyl(x,y,z,r*1.25,.2,'dark',24); k.cyl(x,y+.2,z,r*1.08,.28,m,24); k.cyl(x,y+.46,z,r*1.2,.12,'bronze',24)
    y0,y1=y+.58,y+h*.74
    k.cyl(x,y0,z,r*.5,y1-y0,g,16,b=0); 
    for i in range(5): k.cyl(x,y0+(y1-y0)*(i+.5)/5-.04,z,r*.6,.08,gw,16,b=0)
    n=10
    for i in range(n): a=2*math.pi*i/n; k.box(x+math.cos(a)*r*.92,y0,z+math.sin(a)*r*.92,.08,y1-y0,.08,m if i%2 else 'bronze',.01,ry=-math.degrees(a))
    for f in (.33,.66): k.lathe(x,y0+(y1-y0)*f,z,[(r*.88,0),(r*1.02,0),(r*1.02,.07),(r*.88,.07),(r*.88,0)],m,24)
    k.cyl(x,y1,z,r*1.2,.14,'bronze',24); k.cyl(x,y1+.14,z,r*1.05,.26,m,24); k.cyl(x,y1+.4,z,r*.8,.16,'dark',20); k.cyl(x,y1+.55,z,r*.32,.2,'bronze',12); k.cyl(x,y1+.75,z,r*.42,.06,'dark',12)
    if not k.lod:
        for i in range(8): a=2*math.pi*(i+.5)/8; k.cyl(x+math.cos(a)*r*.9,y1+.4,z+math.sin(a)*r*.9,.07,.14,'steel',8)
        for i in range(4): a=2*math.pi*i/4+.5; k.tube([(x+math.cos(a)*r*1.0,y1+.3,z+math.sin(a)*r*1.0),(x+math.cos(a)*r*1.45,y1+.3,z+math.sin(a)*r*1.45),(x+math.cos(a)*r*1.45,y,z+math.sin(a)*r*1.45)],.07,'copper')
    for i in range(4): a=math.pi/2*i+.4; k.light(x+math.cos(a)*r*1.35,(y0+y1)/2,z+math.sin(a)*r*1.35,c,1.5*r)
def gantry(k,x,y,z,span,h,ry=0,hook=.4,m='bronze',depth=1.):
    with k.at(x,y,z,ry):
        for sx in (-1,1):
            for sz in ((-1,1) if depth>.5 else (0,)): truss(k,(sx*span/2,0,sz*depth/2),(sx*span/2,h,sz*depth/2),.26,m,.06); k.box(sx*span/2,0,sz*depth/2,.5,.14,.5,'dark',.03)
            k.box(sx*span/2,h-.08,0,.42,.2,depth+.4,m,.04)
        for sz in ((-1,1) if depth>.5 else (0,)): truss(k,(-span/2-.5,h+.25,sz*depth/2),(span/2+.5,h+.25,sz*depth/2),.34,m,.075)
        tx=(hook-.5)*span; k.box(tx,h+.42,0,.46,.2,depth+.24,'rust',.04); k.box(tx,h+.62,0,.34,.2,.36,'gun',.04); [k.cyl(tx+q*.16,h+.46,s*(depth/2),.07,.05,'steel',10,rx=90) for q in (-1,1) for s in (-1,1)]; k.box(tx-.2,h+.5,depth/2+.17,.12,.1,.03,'winh',0)
        k.cyl(tx,h*.5,0,.03,h*.5+.3,'black',6,b=0); k.box(tx,h*.5-.2,0,.22,.24,.16,'yellow',.03)
def stall(k,x,y,z,ry=0,c='clothr',w=1.,d=.8):
    with k.at(x,y,z,ry):
        for a in (-1,1):
            for b in (-1,1): k.box(a*w/2,0,b*d/2,.05,.86 if b<0 else .74,.05,'wood',0)
        n=7
        for i in range(n): k.box(-w*.58+w*1.16*(i+.5)/n,.8,0,w*1.16/n,.03,d*1.3,c if i%2==0 else 'clothc',0,rx=9)
        k.box(0,0,d*.25,w*.95,.34,.3,'wood',.02); k.box(0,.34,d*.25,w,.04,.36,'tan',.01); 
        for i in range(6): k.box(-w*.4+i*w*.16,.38,d*.25,.1,k.rng.uniform(.05,.13),.14,k.rng.choice(['orange','green','red','brass','cream']),.01)
        crate(k,-w*.3,0,-.2); k.box(0,.66,0,.08,.08,.08,'lamp',0); k.light(0,.6,.1,'#ffab55',.35)
def campfire(k,x,y,z,s=1.):
    for i in range(9): a=i*.698; k.box(x+math.cos(a)*.32*s,y,z+math.sin(a)*.32*s,.15,.12,.12,'rock',.03,ry=-math.degrees(a))
    for i in range(5): a=i*1.256; k.beam((x+math.cos(a)*.24*s,y+.04,z+math.sin(a)*.24*s),(x,y+.3*s,z),.06,'wood')
    for i in range(6): a=i*1.05; k.lathe(x+math.cos(a)*.1*s,y+.05,z+math.sin(a)*.1*s,[(0,0),(.09*s,.08*s),(0,k.rng.uniform(.34,.6)*s)],'fire' if i%2 else 'hotw',6,smooth=True)
    k.light(x,y+.6*s,z,'#ff8c34',13.*s)
def facade(k,w,h,floors=1,bays=None,lit=.75,m='wall',door=None,base=True,big=False):
    """wall face in local xy plane facing +z, origin bottom centre"""
    bays=bays or max(1,round(w/1.15)); fh=h/floors; bw=w/bays
    for i in range(bays+1): k.box(-w/2+bw*i,0,.06,.14,h,.16,'dark' if i%2 else 'bronze',.02)
    for f in range(floors+1): k.box(0,min(h-.12,f*fh),.07,w,.12,.18,'bronze',.02)
    for f in range(floors):
        for i in range(bays):
            x=-w/2+bw*(i+.5); r=k.rng.random()
            with k.at(x,f*fh+fh*.54,.03):
                if f==0 and door is not None and i in door:
                    k.box(0,-fh*.5,0,bw*.62,fh*.8,.06,'dark',.02); k.box(0,-fh*.42,.02,bw*.5,fh*.62,.06,'rust',.01)
                    for j in range(4): k.box(0,-fh*.36+j*fh*.15,.06,bw*.5,.03,.03,'black',0)
                    k.box(0,fh*.36,.08,.16,.07,.12,'lamp',0); k.light(0,fh*.25,.35,'#ffb060',.45)
                elif r<lit: window(k,bw*(.62 if not big else .72),fh*(.44 if not big else .6),k.rng.choice(['win','win','winh','wind']),3 if bw>.9 else 2,2); k.light(0,0,.4,'#ffa848',.32*bw*fh)
                elif r<lit+.13: k.box(0,-fh*.25,0,bw*.6,fh*.5,.12,'gun',.03); [k.box(0,-fh*.2+j*fh*.1,.07,bw*.5,.03,.03,'black',0) for j in range(4)]
                else: k.tube([(-bw*.2,-fh*.5,.1),(-bw*.2,fh*.1,.1),(bw*.2,fh*.1,.1),(bw*.2,fh*.5,.1)],.05,'copper'); k.box(-bw*.0,-fh*.35,.02,.2,.28,.1,'gun',.02)
def building(k,x,y,z,w,h,d,ry=0,floors=2,m='wall',roof='flat',lit=.75,door=True,sides=True):
    with k.at(x,y,z,ry):
        k.box(0,0,0,w,h,d,m,.04); k.box(0,0,0,w+.14,.14,d+.14,'dark',.03); k.box(0,h-.06,0,w+.18,.14,d+.18,'bronze',.04)
        with k.at(0,0,d/2): facade(k,w,h,floors,lit=lit,door=[0] if door else None)
        if sides:
            with k.at(w/2,0,0,90): facade(k,d,h,floors,lit=lit)
            with k.at(-w/2,0,0,-90): facade(k,d,h,floors,lit=lit)
            with k.at(0,0,-d/2,180): facade(k,w,h,floors,lit=lit)
        if roof=='flat':
            r=k.rng
            for _ in range(int(2+w*d*.8)):
                a,b=r.uniform(-w*.36,w*.36),r.uniform(-d*.36,d*.36); t=r.random()
                if t<.3: k.box(a,h+.06,b,r.uniform(.3,.6),r.uniform(.15,.35),r.uniform(.3,.5),r.choice(['gun','dark','bronze']),.03)
                elif t<.55: k.cyl(a,h+.06,b,r.uniform(.08,.16),r.uniform(.3,.8),r.choice(['copper','bronze','gun']),10)
                elif t<.75: k.cyl(a,h+.06,b,.2,.14,'dark',12); k.cyl(a,h+.2,b,.16,.03,'steel',12)
                else: k.tube([(a,h,b),(a,h+.3,b),(a+.5*(1 if a<0 else -1),h+.3,b),(a+.5*(1 if a<0 else -1),h,b)],.05,'copper')
            railing(k,[(-w/2,h+.08,d/2),(w/2,h+.08,d/2),(w/2,h+.08,-d/2),(-w/2,h+.08,-d/2),(-w/2,h+.08,d/2)],h=.26)
        elif roof=='gable':
            for sx in (-1,1): k.box(sx*w*.25,h+w*.12,0,w*.62,.1,d+.3,'rust',.02,rz=-sx*27)
def chimney(k,x,y,z,r,h,m='rust',smoke=True,glow=False):
    k.box(x,y,z,r*2.8,.3,r*2.8,'dark',.04); p=[(0,0),(r*1.2,0),(r*1.15,h*.25),(r*1.25,h*.26),(r*1.25,h*.3),(r,h*.31),(r*.85,h*.7),(r*.97,h*.71),(r*.97,h*.75),(r*.82,h*.76),(r*.78,h*.94),(r*1.0,h*.95),(r*1.0,h),(r*.7,h),(r*.7,h*.95)]
    k.lathe(x,y+.28,z,p,m,18); k.cyl(x,y+.28+h*.93,z,r*.68,.05,'hot' if glow else 'black',12,b=0)
    if glow: k.light(x,y+h+.7,z,'#ff6a24',1.)
    if smoke: k.vent(x,y+h+.35,z,r/.4)
def conveyor(k,x,y,z,L,ry=0,w=.5,load='crate'):
    with k.at(x,y,z,ry):
        k.box(0,.3,0,w,.08,L,'black',.01)
        for sx in (-1,1): k.box(sx*w*.55,.26,0,.06,.16,L,'bronze',.01); [k.box(sx*w*.5,0,-L/2+.15+i*(L-.3)/max(1,int(L/.8)),.06,.3,.06,'dark',0) for i in range(int(L/.8)+1)]
        for i in range(int(L/.5)):
            q=-L/2+.3+i*.5
            if load=='crate' : crate(k,0,.38,q,.22)
            elif load=='ingot': k.box(0,.38,q,.28,.09,.14,'hot',.01)
            elif load=='ore': k.ball(0,.42,q,.14,'rockd',6)
ROAD_W=1.25
def inside(q,others,dy=.4):
    for o,hw in others:
        d=(o[:,0]-q[0])**2+(o[:,2]-q[2])**2; a=d.argmin()
        if d[a]<hw*hw and abs(o[a][1]-q[1])<dy: return True
    return False
def road(k,pts,closed=False,w=ROAD_W,base=None,every=2.6,step=.28,name=None,curb='bronze',tr=True):
    """base(x,z)->floor y for supports. kerbs and lines stop where another road joins"""
    import place
    p=spline(pts,closed,step if k.lod==0 else step*(2 if k.lod==1 else 5)); h=w/2; fine=spline(pts,closed,.1); f0=len(k.P)
    place.road_seen(fine,w,bool(name) and k.walk is not False and (k.walk is True or name in k.walk))
    ot=[(o,hw) for o,hw in k.known if not (len(o)==len(fine) and np.allclose(o,fine))]; cut=[(o,h+.02) for o,hw in ot]
    k.sweep(p,[(-h,.0),(h,.0)],['asphalt']); k.sweep(p,[(h,-.12),(h*.6,-.26),(-h*.6,-.26),(-h,-.12)],['dark']*3)
    T=np.gradient(p,axis=0); S=np.stack([-T[:,2],0*T[:,0],T[:,0]],1); S/=np.maximum(np.linalg.norm(S,axis=1,keepdims=True),1e-9)
    for sg in (-1,1):
        ok=[]; cl=len(fine)
        for n_,q in enumerate(p+S*sg*(h+.03)):
            c=int(n_/max(1,len(p)-1)*(cl-1)); g=np.abs(np.arange(cl)-c); g=np.minimum(g,cl-g) if closed else g
            ok.append(not inside(q,cut) and not inside(q,[(fine[g>22],h)] if (g>22).any() else []))
        # drop stubs, so no kerb starts and stops in the middle of a junction
        a=0
        while a<len(p):
            if not ok[a]: a+=1; continue
            b=a
            while b+1<len(p) and ok[b+1]: b+=1
            if b>a:
                pr=[(-h-.07,-.12),(-h-.07,.09),(-h,.09),(-h,.0)]; pr=pr if sg<0 else [(-x,y) for x,y in pr][::-1]; k.sweep(p[a:b+1],pr,['brass',curb,curb] if sg<0 else [curb,curb,'brass'])
            a=b+1
    if k.lod==0:
        for i in range(1,len(p)-1,2):
            if inside(p[i],[(o,hw) for o,hw in ot],.4): continue
            d=p[i+1]-p[i-1]; k.box(p[i][0],p[i][1]+.004,p[i][2],.045,.012,.26,'line',0,ry=math.degrees(math.atan2(d[0],d[2])),rx=-math.degrees(math.atan2(d[1],math.hypot(d[0],d[2]))))
    if name: k.paths.append((name,closed,spline(pts,closed,.4)))
    k.flat.append((f0,len(k.P))); acc=0
    for i in range(1,len(p)-1):
        acc+=np.linalg.norm(p[i]-p[i-1])
        if acc>every and base is not None:
            y=base(p[i][0],p[i][2])
            if y is None or p[i][1]-y<.9: continue
            # never plant a trestle in a road that runs underneath
            if any((((o[:,0]-p[i][0])**2+(o[:,2]-p[i][2])**2)<(hw+.35)**2).any() and o[((o[:,0]-p[i][0])**2+(o[:,2]-p[i][2])**2).argmin()][1]<p[i][1]-.5 for o,hw in ot): continue
            acc=0; d=p[i+1]-p[i]; a=math.degrees(math.atan2(d[0],d[2]))
            with k.at(p[i][0],y,p[i][2],a):
                H=p[i][1]-y-.28
                for sx in (-.42,.42): k.box(sx*w/1.25,0,0,.15,H,.15,'rust',.02); k.box(sx*w/1.25,0,0,.28,.12,.28,'dark',.02)
                n=max(1,int(H/.9))
                for j in range(n): k.beam((-.42,H*j/n,0),(.42,H*(j+1)/n,0),.06,'bronze'); k.beam((.42,H*j/n,0),(-.42,H*(j+1)/n,0),.06,'bronze')
                k.box(0,H-.1,0,w,.14,.24,'bronze',.02); k.box(0,H-.2,0,.12,.08,.12,'lamp',0); k.light(0,H-.4,0,'#ffa850',.6)
    return p
def tunnel(k,x,y,z,ry,w=1.25,h=1.05,L=1.0,m='walld'):
    """where a road leaves the bubble: a lit tunnel mouth, so no road just stops"""
    with k.at(x,y,z,ry):
        for s in (-1,1): k.box(s*(w/2+.16),-.3,0,.3,h+.5,L,m,.03); k.box(s*(w/2+.16),h+.2,L/2+.02,.36,.12,.1,'bronze',.02); k.box(s*(w/2+.16),.45,L/2+.03,.12,.3,.05,'lamp',0)
        k.box(0,h,0,w+.62,.34,L,m,.04); k.box(0,h+.34,0,w+.74,.08,L+.1,'bronze',.02); k.box(0,-.02,-L/2+.08,w,h,.06,'black',0); k.box(0,h+.1,L/2+.02,w*.7,.12,.05,'win',0); k.light(0,h-.2,L/2,'#ffb050',.9)
def disc(r): return Point(0,0).buffer(r,48)
def hull_base(k,y=-3.9,m='walld',trim='bronze',win='win',c='#ffa040',floor='plate',depth=1.3):
    """round underside with lit service windows, as in the late-game art"""
    rr=lambda yy: math.sqrt(max(0,9.55**2-yy*yy))
    r=rr(y); k.slab(disc(r),y-.16,y,floor,trim)
    g=lambda yy:rr(yy)-.12
    prof=[(r-.05,y-.16),(r-.02,y-.34),(g(y-.5)-.28,y-.4),(g(y-1.15)-.28,y-1.15),(g(y-1.2),y-1.2),(g(y-1.4),y-1.4),(g(y-1.5)-.35,y-1.5),(g(y-2.5)-.4,y-2.5),(g(y-2.6)-.1,y-2.6),(g(y-2.8)-.1,y-2.8),(g(y-3.)-.6,y-3.),(g(y-4.)-1.2,y-4.),(1.5,y-4.6),(0,y-4.7)]
    prof=[(max(0,q),max(-9.2,w)) for q,w in prof][::-1]
    k.lathe(0,0,0,prof,m,64 if k.lod==0 else 48)
    n=64 if k.lod==0 else 32
    for i in range(n):
        for dy,h,sk in ((-.95,.34,5),(-2.15,.4,4)):
            yy=y+dy; a=360*i/n+(3 if sk==4 else 0); tl=math.degrees(math.asin(max(-1,yy/9.5)))
            with k.at(0,yy,0,ry=a):
                with k.at(0,0,g(yy)-(.28 if sk==5 else .38),rx=-tl):
                    k.box(-.42,-.3,0,.1,h+.3,.22,trim,.02)
                    if k.rng.random()<.78: k.box(0,-.08,0,.46 if k.lod==0 else .7,h*.6,.07,win if k.rng.random()<.7 else 'wind',0); k.light(0,0,.35,c,.16) if k.lod==0 and i%2==0 else None
    return r
def tree(k,x,y,z,s=1.,m=None):
    r=k.rng; k.cyl(x,y,z,.07*s,.6*s,'wood',6,r2=.05*s)
    for i in range(6 if k.lod==0 else 2): a=r.uniform(0,6.28); d=r.uniform(0,.26)*s; blob(k,x+math.cos(a)*d,y+(.6+r.uniform(0,.4))*s,z+math.sin(a)*d,r.uniform(.2,.34)*s*(1 if k.lod==0 else 1.5),m or r.choice(['leaf','leafl','leafd']))
def blob(k,x,y,z,r,m):
    if k.skip(r*2,m): return
    n=7 if k.lod==0 else 5; t=np.linspace(-1.4,1.57,n-1); 
    k.lathe(x,y,z,[(r*math.cos(a)*k.rng.uniform(.8,1.15),r*math.sin(a)) for a in t],m,n,smooth=True,ry=k.rng.uniform(0,90),rx=k.rng.uniform(-20,20))
def rockm(k,x,y,z,r,m='rock'):
    if k.skip(r*2,m): return
    t=np.linspace(-.6,1.57,5); k.lathe(x,y,z,[(r*math.cos(a)*k.rng.uniform(.75,1.2),r*math.sin(a)*k.rng.uniform(.8,1.1)) for a in t],m,7,ry=k.rng.uniform(0,90),rx=k.rng.uniform(-15,15))
def crystal(k,x,y,z,r,h,rx=0,rz=0,m='ice'):
    k.lathe(x,y,z,[(0,0),(r*.8,0),(r,h*.12),(r*.82,h*.72),(0,h)],m,6,rx=rx,rz=rz); 
    k.lathe(x,y,z,[(0,0),(r*.3,0),(r*.3,h*.5),(0,h*.6)],'icel',6,rx=rx,rz=rz)
    k.light(x,y+h*.5,z+r*1.6,'#3f95ff',.8*h*r)
def crane(k,x,y,z,h,jib,ry=0,m='bronze'):
    truss(k,(x,y,z),(x,y+h,z),.42,m); k.box(x,y,z,.9,.25,.9,'dark',.04)
    with k.at(x,y+h,z,ry):
        k.box(0,0,0,.7,.4,.6,'yellow',.05); k.box(0,.1,.31,.4,.2,.02,'win',0); truss(k,(0,.55,.2),(0,.9,jib),.3,m,.05); truss(k,(0,.55,-.2),(0,.55,-jib*.35),.3,m,.05); k.box(0,.2,-jib*.35,.5,.5,.4,'dark',.04)
        k.beam((0,1.5,0),(0,.95,jib*.8),.03,'dark'); k.beam((0,.5,0),(0,1.5,0),.08,m); k.cyl(0,-h*.35,jib*.92,.02,h*.35+.85,'black',5,b=0); k.box(0,-h*.35-.2,jib*.92,.2,.22,.2,'yellow',.03)
def antenna(k,x,y,z,h,m='steel',light='redg'):
    k.cyl(x,y,z,.05,h*.5,m,6,b=0); k.cyl(x,y+h*.5,z,.025,h*.5,m,6,b=0); k.box(x,y+h,z,.07,.07,.07,light,0); k.box(x,y+h*.55,z,.4,.03,.03,m,0)
def dish(k,x,y,z,r,ry=0,tilt=-50,m='cream'):
    k.cyl(x,y,z,r*.18,r*.9,'dark',8)
    with k.at(x,y+r,z,ry,rx=-tilt):
        t=np.linspace(0,1,6); k.lathe(0,0,0,[(r*a,r*.35*a*a-.05) for a in t]+[(r*1.03,r*.33)]+[(r*a,r*.35*a*a) for a in t[::-1]],m,20,smooth=True); k.cyl(0,0,0,.03,r*.7,'steel',6,b=0); k.box(0,r*.7,0,.1,.1,.1,'brass',0)
# per-biome working mechs: body colours plus the tool each one carries
BM={'mining':('rust','dark',0),'farm':('green','tan',1),'garden':('leaf','cream',1),'ice':('icel','steel',1),'energy':('yellow','dark',0),
    'research':('cream','violet',1),'military':('nred','gun',2),'shipyard':('hull','orange',0),'foundry':('copper','dark',2)}
def biomech(k,kind):
    m,m2,v=BM[kind]; mech(k,0,0,0,0,v,1.,m,m2)
    if k.lod==2: k.box(0,1.,0,.7,1.6,.5,m,.1); return
    if kind=='mining':
        k.box(.5,1.86,0,.16,.12,.2,'dark',.02); k.cyl(.5,1.95,.2,.1,.45,'steel',10,rx=90)
        for i in range(4): k.cyl(.5,1.95,.45+i*.05,.09-.02*i,.05,'dark',8,rx=90)
    elif kind in('farm','garden'):
        k.box(0,1.25,-.55,.55,.45,.35,'tan',.05); k.box(0,1.5,-.55,.5,.1,.3,'crop' if kind=='farm' else 'leaf',.02);
    elif kind=='ice':
        k.box(0,1.3,-.55,.5,.5,.35,'icel',.06); k.cyl(.18,1.7,-.55,.05,.5,'steel',8); k.cyl(.18,1.98,-.55,.09,.06,'ice',8)
    elif kind=='energy':
        k.cyl(0,2.15,-.1,.02,.6,'steel',6)
        for i in range(3): k.cyl(0,2.0+i*.15,-.1,.12-.03*i,.03,'lamp',10)
    elif kind=='research':
        k.ball(.0,2.05,-.05,.16,'glassp',10); k.beam((.42,1.75,-.1),(.5,2.2,-.15),.02,'violet'); k.ball(.5,2.24,-.15,.07,'cyang',8)
    elif kind=='military':
        for sx in (-.22,.22): k.cyl(sx,1.6,-.25,.07,.5,'gun',8,rx=90)
        k.box(0,1.55,-.45,.6,.3,.3,'gun',.05)
    elif kind=='shipyard':
        k.box(0,1.5,-.45,.5,.25,.3,'orange',.04); k.beam((.3,1.65,-.5),(.3,2.2,.2),.04,'yellow'); k.box(.3,2.1,.25,.14,.12,.14,'dark',.01)
    elif kind=='foundry':
        k.cyl(0,1.4,-.5,.2,.5,'copper',10); k.ball(0,1.68,-.5,.12,'hot',8)


# reskin: with NOFOLK set, baked people, mechs and trucks are drawn as usual (the layout solver moves or drops them as usual),
# but every vertex is tagged so the export can take them out and leave a spot the game fills with the current model
def _spotted(kind,fn):
    def w(k,x,y,z,ry=0,*a,**kw):
        if not os.environ.get('NOFOLK') or k.lod>0 and kind=='person': return fn(k,x,y,z,ry,*a,**kw)
        import numpy as _np
        c0=len(k.A); r=fn(k,x,y,z,ry,*a,**kw)
        if len(k.A)==c0: return r
        if not hasattr(k,'spots'): k.spots=[]
        fid=len(k.spots)+1
        for j in range(c0,len(k.A)):
            if k.A[j][:,3].max()<9.9: k.A[j]=k.A[j].copy(); k.A[j][:,3]+=10.0*fid
        sc=kw.get('sc',a[1] if kind=='mech' and len(a)>1 else 1.0)
        p=k.T@_np.array([x,y,z,1.0]); ax=k.T[:3,0]; yaw=ry+_np.degrees(_np.arctan2(-ax[2],ax[0]))
        m0=_np.concatenate(k.P[c0:]).mean(0)
        v=(a[0] if len(a)>0 else kw.get('v',0)) if kind!='person' else 0
        pose=kw.get('pose') or (a[1] if kind=='person' and len(a)>1 and isinstance(a[1],str) else '')
        k.spots.append(dict(k=kind,p=p[:3].tolist(),m0=m0.tolist(),yaw=float(yaw),sc=float(sc*k.scale()),v=int(v) if isinstance(v,(int,float)) else 0,pose=pose))
        return r
    return w
person=_spotted('person',person)
mech=_spotted('mech',mech)
truck=_spotted('truck',truck)
