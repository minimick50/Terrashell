from ships2 import *
from cities import ringroad
C=math.cos; S=math.sin
def isle(k,R=5.,y=0,m='rock',top='grass',n=26,flat=.5):
    """a rock with a flat top, floating"""
    r=k.rng; k.lathe(0,y,0,[(0,-R*1.5),(R*.35,-R*1.15),(R*.7,-R*.6),(R*1.02,-R*.18),(R*1.04,0),(0,0)],m,11,smooth=False); k.slab(disc(R*.98),y,y+.12,top)
    for i in range(n): a=r.uniform(0,TAU_); d=R*r.uniform(.55,1.05); h=r.uniform(-.8,-.05)*R; rockm(k,C(a)*d*(1+h/R*.5),y+h,S(a)*d*(1+h/R*.5),r.uniform(.12,.30)*R,r.choice([m,'rockd',m]))
TAU_=math.pi*2
def v_light(k):
    """a lighthouse, a long way from any sea"""
    isle(k,4.4,0,'rock','grass'); k.lathe(0,.1,0,[(0,0),(1.5,0),(1.45,.3),(.95,7.0),(1.35,7.1),(1.35,7.35),(0,7.35)],'cream',30)
    for i in range(3): k.lathe(0,1.4+i*2.0,0,[(1.33-i*.15,0),(1.28-i*.15,.95)],'red',30)
    for a in range(0,360,30): k.box(C(math.radians(a))*1.28,7.4,S(math.radians(a))*1.28,.05,.4,.05,'gun',.01)
    k.lathe(0,7.35,0,[(.75,0),(.75,1.2)],'winh',20); k.lathe(0,8.55,0,[(0,0),(1.05,0),(.5,.5),(.12,.9),(0,1.2)],'red',26); k.ball(0,9.85,0,.12,'brass',10); k.light(0,8,0,'#ffd080',26)
    for i in range(5): a=1.1+i*.9; 
    for y in (1.6,3.2,4.8): window_at(k,0,y,1.28-(y-1.6)*.07)
    building(k,2.1,.1,1.0,1.7,1.5,1.4,30,1,'wall',lit=1.); building(k,-2.3,.1,.4,1.3,1.2,1.2,-50,1,'slate',lit=1.); tree(k,-1.4,.1,2.6,1.1); tree(k,2.7,.1,-1.7,.9); stairs(k,0,-.1,3.6,.6,.8,0); person(k,.9,.1,2.5,10); k.tube([(1.6,.2,2.6),(3.6,.4,3.4),(4.9,-.9,4.2)],.05,'bronze'); k.box(5.1,-1.5,4.3,1.1,.35,2.0,'copper',.14,ry=40)
def window_at(k,a,y,r):
    with k.at(0,y,r): k.box(0,0,0,.34,.55,.12,'winh',.02)
def v_hand(k):
    """a stone hand, holding up a lamp"""
    r=k.rng; m='cream'
    k.lathe(0,-7,0,[(0,0),(1.7,0),(1.5,2.5),(1.75,4.6),(0,4.6)],m,20); k.box(0,-2.6,0,3.9,3.6,1.6,m,.6)
    for x,z1,h in ((-1.45,.9,3.0),(-.5,1.2,3.5),(.5,1.2,3.4),(1.4,.9,2.7)): rod(k,[(x,.7,0),(x*1.1,2.2,-.25),(x*1.0,h*.95,.1),(x*.7,h+1.2,1.0)],.52,m,14,.30); [k.ball(*p,.50,m,12) for p in ((x*1.1,2.2,-.25),(x*1.0,h*.95,.1))]
    rod(k,[(1.9,-1.6,.2),(3.0,-.4,.8),(2.7,1.1,1.6),(1.7,2.0,1.9)],.60,m,14,.36); k.ball(0,2.1,1.6,1.15,'lampg',22) if False else k.ball(0,2.1,1.6,1.1,'winh',22)
    for a in range(0,180,45): k.lathe(0,2.1,1.6,[(1.18,-.07),(1.26,0),(1.18,.07),(1.12,0)],'bronze',30,rx=90,ry=a)
    k.light(0,2.2,2.4,'#ffca70',34); k.lathe(0,-4.2,0,[(1.72,0),(2.0,.1),(2.0,.7),(1.72,.8)],'brass',26); [rockm(k,r.uniform(-2.2,2.2),-7+r.uniform(-.6,.9),r.uniform(-2,2),r.uniform(.4,1.1),'cream') for _ in range(16)]
    for i in range(5): k.tube([(-1.9+i*.9,-2.4,.85),(-1.7+i*.85,-.9,.86),(-1.8+i*.9,.4,.84)],.035,'dark')
    building(k,-.9,-.02+1.0,-.7,.9,.8,.7,0,1,'wall',lit=1.); [person(k,x,1.02,.45,r.uniform(0,360)) for x in (-.9,.2,1.0)]
def v_whale(k):
    """what's left of something very large"""
    r=k.rng; P=lambda t:(S(t*2.2)*1.4,C(t*1.6)*.9,-11+t*20)
    for i in range(26):
        t=i/26; p=P(t); s=.62*(1-.65*abs(t-.3)); k.ball(*p,s,'cream',12); k.box(p[0],p[1]+s*.6,p[2],.16,s*1.5,s*.9,'cream',.05)
        if 3<i<17:
            L=3.6*S((i-3)/14*math.pi)**.6
            for q in (-1,1): rod(k,[p,(p[0]+q*L*.75,p[1]-L*.10,p[2]+.2),(p[0]+q*L*.95,p[1]-L*.75,p[2]+.5),(p[0]+q*L*.45,p[1]-L*1.30,p[2]+.7)],.21,'cream',9,.07)
    p=P(0); rod(k,[(p[0],p[1]+.2,p[2]+.5),(p[0],p[1]+.6,p[2]-2),(p[0],p[1]-.4,p[2]-5)],1.5,'cream',16,.5)
    for q in (-1,1): rod(k,[(p[0]+q*1.3,p[1]-.6,p[2]+.2),(p[0]+q*1.7,p[1]-1.5,p[2]-2.2),(p[0]+q*.2,p[1]-1.4,p[2]-5.2)],.36,'cream',10,.2); k.ball(p[0]+q*1.05,p[1]+.55,p[2]-1.0,.55,'black',14); k.ball(p[0]+q*1.2,p[1]+.6,p[2]-1.05,.26,'cyang',10)
    e=P(1.); [rod(k,[e,(e[0]+q*2.2,e[1]+.2,e[2]+1.6),(e[0]+q*4.4,e[1]+.9,e[2]+2.0)],.30,'cream',9,.05) for q in (-1,1)]
    for i in (6,10,14): p=P(i/26); building(k,p[0],p[1]+.9,p[2],1.1,.9+.2*(i%3),1.1,r.uniform(-20,20),1,'wall',lit=1.); k.light(p[0],p[1]+1.6,p[2]+.8,'#ffc070',5)
    k.tube([(P(i/26)[0]+.5,P(i/26)[1]+1.2+.25*(i%2),P(i/26)[2]) for i in range(5,17)],.03,'bronze'); [k.ball(P(i/26)[0]+.5,P(i/26)[1]+1.1,P(i/26)[2],.08,'lamp',6) for i in range(5,17)]
def v_ring(k):
    """half a wheel that used to be a city"""
    r=k.rng; R=10.
    for i in range(48):
        if 9<i<24: continue
        a,b=i*math.pi/24,(i+1)*math.pi/24; j=r.uniform(-.1,.1); k.beam((C(a)*R,S(a)*R,j),(C(b)*R,S(b)*R,j),1.7,('hulld','rust','slate')[i%3],2.6)
        if i%3==0: k.box(C(a)*R*.88,S(a)*R*.88-.2,0,.4,.4,1.5,'win' if i%9==0 else 'black',0)
        if i%4==1: building(k,C(a)*(R-1.3),S(a)*(R-1.3)-.5,r.uniform(-.5,.5),1.,1.1,1.,0,1,'slate',lit=.2)
    for a in (9.5,24): q=a*math.pi/24; [k.tube([(C(q)*R+r.uniform(-.8,.8),S(q)*R+r.uniform(-.8,.8),r.uniform(-.9,.9)),(C(q+(.2 if a<12 else -.2))*R+r.uniform(-1,1),S(q+(.2 if a<12 else -.2))*R+r.uniform(-1,1),r.uniform(-1,1))],.07,'steel') for _ in range(12)]
    for a in (0.2,3.6,5.2): truss(k,(0,0,0),(C(a)*9,S(a)*9,0),.8,'rust',.13)
    k.ball(0,0,0,1.9,'hulld',18); k.lathe(0,0,-3,[(0,0),(1.2,0),(1.2,6),(0,6)],'rust',22,rx=90); k.light(0,0,2.6,'#ff5030',12); [k.ball(C(a)*1.5,S(a)*1.5,2.2,.14,'redg',8) for a in (0,2,4)]
    for _ in range(26): a=r.uniform(1.4,3.0); d=r.uniform(7,14); k.box(C(a)*d,S(a)*d,r.uniform(-3,3),r.uniform(.3,1.6),r.uniform(.1,.6),r.uniform(.3,1.5),r.choice(['rust','hulld','slate']),.04,ry=r.uniform(0,180),rx=r.uniform(0,90))
def v_market(k):
    """forty boats tied together, and somebody selling soup"""
    r=k.rng; k.slab(disc(5.4),-.5,0,'plated','rust'); ringroad(k,.15,3.9)
    for i in range(16):
        a=i*TAU_/16; 
        if i%4!=0: stall(k,C(a)*2.5,0,S(a)*2.5,math.degrees(-a)+90,r.choice(['clothr','clothc','yellow','clothr']))
    for i in range(11):
        a=i*TAU_/11+.2; d=r.uniform(7.4,9.2)
        with k.at(C(a)*d,r.uniform(-1.2,.7),S(a)*d,math.degrees(-a)+r.uniform(-25,25)):
            k.box(0,-.7,0,1.7,.75,4.6,r.choice(['copper','rust','hull','tblue','cream']),.2,taper=.9); building(k,0,.05,-.7,1.2,.9,1.5,0,1,r.choice(['wall','slate','walld']),lit=1.); k.cyl(0,.05,1.2,.06,1.9,'bronze',8); k.ball(0,2.0,1.2,.13,'lamp',8); (i%2) and crate(k,.4,.05,1.7,.4); k.light(0,1.5,1.2,'#ffc070',2)
            with k.at(0,-.35,-2.5): k.lathe(0,0,0,[(0,-.4),(.28,-.4),(.4,0),(.2,.1)],'gun',12,rx=90)
        k.tube([(C(a)*5.3,-.2,S(a)*5.3),(C(a)*(d+5.3)/2,-.9,S(a)*(d+5.3)/2),(C(a)*(d-.8),-.1,S(a)*(d-.8))],.06,'bronze')
    k.cyl(0,0,0,.22,5.2,'bronze',12); k.ball(0,5.5,0,.5,'winh',16); k.light(0,5,0,'#ffb060',22)
    for i in range(8): a=i*TAU_/8; k.tube([(0,5.0,0),(C(a)*2.6,3.4,S(a)*2.6),(C(a)*5.0,2.6,S(a)*5.0)],.02,'dark'); k.cyl(C(a)*5.0,0,S(a)*5.0,.06,2.6,'bronze',8); [k.ball(C(a)*q,h,S(a)*q,.10,('lamp','redg','cyang')[j%3],6) for j,(q,h) in enumerate(((1.4,4.1),(2.6,3.35),(3.8,2.95)))]
    [person(k,C(a)*d,0,S(a)*d,r.uniform(0,360)) for a,d in ((r.uniform(0,TAU_),r.uniform(.8,5.0)) for _ in range(46))]; campfire(k,0,0,1.2)
def v_clock(k):
    """it has been keeping time for something"""
    for R,t,m,a in ((9,.55,'brass',0),(7,.45,'bronze',34),(5.1,.40,'copper',71)): k.lathe(0,0,0,[(R-t,-.3),(R,-.3),(R,.3),(R-t,.3),(R-t,-.3)],m,64,rx=90+a,ry=a*1.7); 
    for i in range(12):
        a=i*TAU_/12
        with k.at(C(a)*8.2,S(a)*8.2,0): k.box(0,-.3,0,.35,.35,.5,'winh',.03)
    for i in range(60): a=i*TAU_/60; k.box(C(a)*9.2,S(a)*9.2-.18,0,.4,.36,.5,'brass',.03,rz=math.degrees(a))
    k.ball(0,0,0,1.5,'hotw',24); k.light(0,0,0,'#ffb850',40); k.ball(0,0,0,1.72,'bronze',5) if False else None
    k.beam((0,0,.5),(0,7.2,.5),.36,'cream'); k.beam((0,0,.7),(4.1,-3.0,.7),.46,'cream'); k.ball(0,7.2,.5,.4,'redg',12)
    for R,a,s,m in ((7,1.2,.55,'blueg'),(5.1,4.0,.42,'leafl'),(5.1,2.1,.3,'cyang'),(9,5.2,.8,'cream')): k.ball(C(a)*R,S(a)*R*.5,S(a)*R*.7,s,m,16)
    k.box(0,-11.5,0,3.6,1.1,3.6,'hulld',.2); truss(k,(0,-10.4,0),(0,-9.1,0),1.0,'bronze'); building(k,0,-10.4,1.0,1.4,1.0,1.0,0,1,'wall',lit=1.); k.light(0,-9.4,2.2,'#ffb050',6)
def v_chapel(k):
    """frozen mid-service"""
    r=k.rng; isle(k,5.,0,'ice','snow',22); w='wblue'
    k.box(0,.1,-.8,3.0,3.2,5.6,w,.06); k.slab(Polygon([(-1.8,-3.8),(1.8,-3.8),(1.8,2.2),(-1.8,2.2)]),3.2,3.35,'snow')
    for s in (-1,1): 
        for i in range(8): k.box(s*(1.6-i*.2),3.3+i*.24,-.8,.44,.26,5.8,'slate' if i%2 else 'snow',.02)
        for z in (-2.8,-1.4,0,1.2): k.box(s*1.52,.9,z,.06,1.6,.55,'winh',.02); k.box(s*1.75,.1,z+.65,.4,2.6,.25,w,.04); k.light(s*2.3,1.6,z,'#ffb060',1.6)
    k.box(0,.1,2.6,1.5,5.6,1.4,w,.06); k.lathe(0,5.7,2.6,[(0,0),(1.0,0),(.5,1.6),(.06,3.6),(0,3.6)],'slate',8); k.ball(0,9.5,2.6,.18,'brass',10); k.box(0,.12,3.32,.8,1.5,.06,'winh',.02); k.lathe(0,3.6,3.32,[(0,0),(.5,0),(.5,.06),(0,.06)],'winh',22,rx=90); k.light(0,1.4,4.2,'#ffc070',7)
    for i in range(30): a=r.uniform(0,TAU_); d=r.uniform(2.9,4.9); crystal(k,C(a)*d,.05,S(a)*d,r.uniform(.12,.35),r.uniform(.6,2.6),r.uniform(-14,14),r.uniform(-14,14))
    for i in range(9): k.box(r.uniform(-2.2,2.2)*1.5,.1,r.uniform(3.4,4.5) if i%2 else r.uniform(-4.4,-3.8),.3,.5,.1,'cream',.04,ry=r.uniform(-15,15))
    [person(k,x,.12,4.2+.2*(i%2),180) for i,x in enumerate((-1.2,-.6,.6,1.1))]; tree(k,-3.4,.1,1.4,1.2,'snow')
def v_train(k):
    """the 6.15. it never arrived, and it never stopped"""
    r=k.rng; P=lambda t:(S(t*1.3)*2.6,C(t*1.9)*.9,-13+t*26)
    for i in range(64):
        t=i/64; p=np.array(P(t)); q=np.array(P(t+1/64))
        if i in (17,18,45): continue
        k.beam(tuple(p+[0,-.95,0]),tuple(q+[0,-.95,0]),1.9,'rust',.10) if i%2 else None
        for s in (-1,1): k.beam(tuple(p+[s*.62,-.82,0]),tuple(q+[s*.62,-.82,0]),.12,'steel',.16)
    for i in range(5):
        t=.16+i*.15; a=np.array(P(t-.06)); b=np.array(P(t+.06)); d=b-a; c=(a+b)/2; ry=math.degrees(math.atan2(d[0],d[2]))
        with k.at(c[0],c[1]-.05,c[2],ry):
            if i==4:
                k.lathe(0,.55,-1.4,[(0,0),(.78,0),(.78,2.5),(.6,2.8),(0,2.8)],'gun',26,rx=90); k.box(0,-.6,-.1,1.5,.5,3.4,'red',.06); k.box(0,-.1,-1.2,1.6,2.0,1.1,'red',.08); k.box(0,1.9,-1.2,1.8,.14,1.3,'black',.03); k.lathe(0,1.2,.9,[(.2,0),(.2,.5),(.34,.8),(0,.8)],'brass',16); k.ball(0,.6,1.55,.28,'winh',14); k.light(0,.7,3.2,'#ffe0a0',16); [k.box(q*.82,.9,-1.2,.04,.6,.6,'winh',0) for q in (-1,1)]; k.box(0,-.75,1.6,1.3,.5,.4,'bronze',.05,taper=.6)
            else:
                m=('tgreen','red','tblue','cream')[i]; k.box(0,-.55,0,1.5,1.75,3.1,m,.10); k.box(0,1.2,0,1.6,.18,3.2,'slate',.06); [k.box(q*.76,.25,z,.04,.55,.5,'winh' if (i+j)%4 else 'black',0) for q in (-1,1) for j,z in enumerate((-1.1,-.37,.37,1.1))]; k.box(0,-.62,0,1.55,.10,3.15,'brass',.02); k.light(1.4,.4,0,'#ffc070',3); k.light(-1.4,.4,0,'#ffc070',3)
            for z in (-1.0,1.0): [k.cyl(q*.62,-.62,z,.30,.12,'gun',14,rz=90) for q in (-1,1)]
    building(k,3.6,-.4,1.5,1.8,1.4,1.3,-60,1,'wall',lit=1.); k.slab(disc(1.9),-.6,-.4,'plated','rust',) if False else k.box(3.4,-.75,1.5,3.6,.35,4.2,'plated',.1); lamp(k,2.4,-.4,3.0,1.,0,.8); lamp(k,2.4,-.4,0.0,1.,0,.8); [person(k,2.3,-.4,z,-90) for z in (.6,1.1,2.4)]
def v_tree(k):
    """nobody planted it"""
    r=k.rng; isle(k,4.6,0,'rock','grass',28)
    for i in range(9): a=i*TAU_/9+r.uniform(-.2,.2); rod(k,[(0,1.8,0),(C(a)*1.5,.7,S(a)*1.5),(C(a)*3.6,-.2,S(a)*3.6),(C(a)*4.9,-2.6,S(a)*4.9)],.50,'wood',9,.10)
    rod(k,[(0,0,0),(.3,3,.1),(-.2,6,.2),(.1,8.4,0)],1.35,'wood',18,.7)
    tips=[]
    for i in range(13):
        a=i*2.4; h=5.0+i*.36; L=4.6-i*.17; p=(C(a)*L*.55,h+1.0,S(a)*L*.55); q=(C(a)*L,h+1.7+r.uniform(-.3,.6),S(a)*L); rod(k,[(0,h,0),p,q],.36,'wood',8,.10); tips.append(q)
    for q in tips+[(0,10.6,0),(1.2,10.2,.6),(-1.1,10.1,-.5)]:
        for j in range(4): blob(k,q[0]+r.uniform(-.9,.9),q[1]+r.uniform(-.2,.9),q[2]+r.uniform(-.9,.9),r.uniform(.8,1.5),r.choice(['leaf','leafl','leaf']))
        k.tube([(q[0],q[1]-.2,q[2]),(q[0],q[1]-1.3,q[2])],.02,'dark'); k.ball(q[0],q[1]-1.4,q[2],.16,'lamp',8)
    for a,y in ((.6,3.4),(2.9,4.6),(4.6,2.6)): 
        x,z=C(a)*1.9,S(a)*1.9; k.box(x,y-.15,z,1.9,.14,1.9,'wood',.03,ry=-math.degrees(a)); building(k,x,y,z,1.1,1.0,1.1,90-math.degrees(a),1,'wall',lit=1.); k.light(x*1.6,y+.7,z*1.6,'#ffc070',5)
    [person(k,C(a)*3,.12,S(a)*3,r.uniform(0,360)) for a in np.arange(7)*.9]; k.light(0,4,3.5,'#ffcf80',12)
ALL=['v_light','v_hand','v_whale','v_ring','v_market','v_clock','v_chapel','v_train','v_tree']
