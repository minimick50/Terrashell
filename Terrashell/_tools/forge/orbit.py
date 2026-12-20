from ships2 import *
def o_ring(k):
    """an orbital town: a wheel with a spine through it"""
    r=k.rng; R=9.
    for i in range(48):
        a,b=i*math.pi/24,(i+1)*math.pi/24; k.beam((math.cos(a)*R,math.sin(a)*R,0),(math.cos(b)*R,math.sin(b)*R,0),1.5,('hull','cream','hullg')[i%3],2.2)
        if i%2==0: k.box(math.cos(a)*R*.9,math.sin(a)*R*.9-.2,0,.4,.4,1.5,'win',0)
        if i%6==0: k.box(math.cos(a)*(R+1.1),math.sin(a)*(R+1.1)-.5,0,1.3,1.3,1.6,'hulld',.1,rz=math.degrees(a))
    for a in np.arange(4)*math.pi/2+.4: truss(k,(math.cos(a)*1.4,math.sin(a)*1.4,0),(math.cos(a)*8.4,math.sin(a)*8.4,0),.8,'bronze',.14)
    k.lathe(0,0,-7,[(0,0),(1.1,0),(1.6,1),(1.6,12),(1.0,14),(0,14)],'hullg',26,rx=90); [k.lathe(0,0,-5+i*3,[(1.6,0),(1.85,.1),(1.85,.6),(1.6,.7)],'brass',26,rx=90) for i in range(4)]
    for s in (-1,1): k.box(s*6,-.06,-9.5,9,.12,3.4,'slate',.02); [k.box(s*(2.4+i*1.5),.07,-9.5,.08,.04,3.3,'steel',0) for i in range(6)]; k.beam((0,0,-7),(0,0,-10),.5,'steel')
    ports(k,1.6,.0,-4,6,16,.22); k.ball(0,0,7.6,.5,'lamp',12); k.light(0,0,0,'#ffc070',40)
def o_yard(k):
    """a dock in orbit, with something half built in it"""
    for x in (-4.5,4.5):
        for z in (-9,-3,3,9): k.beam((x,-4.5,z),(x,4.5,z),.5,'yellow'); k.beam((x,4.5,z),(0,6.2,z),.4,'bronze')
        for y in (-4.5,0,4.5): truss(k,(x,y,-9),(x,y,9),.7,'bronze',.12)
        [k.box(x*1.06,-3.2,z,.2,5.5,4.6,'hulld',.05) for z in (-6,0,6)]; [k.box(x*1.09,-1+i*1.4,z,.08,.5,3.4,'win',0) for z in (-6,6) for i in range(2)]
    with k.at(0,-.4,0,sc=.95): capital(k,14.,2.5,1.9,0,2,0,2)
    k.box(-8,-2,0,4.5,4,9,'hull',.2); ports(k,10.3,0,-3.5,3.5,9,.3); antenna(k,-8,2,2,3.); [k.ball(x,5.2,z,.22,'fire',8) for x in (-4.5,4.5) for z in (-9,9)]; k.light(0,3,0,'#ffc070',30)
def o_skim(k):
    """a ship that drinks weather"""
    wedge(k,0,-6,3,3,2.4,2.4,2.,'hullg'); wedge(k,0,3,6,2.4,1.2,2.,1.,'hulld'); k.lathe(0,-2.6,3,[(0,-.6),(1.0,-.6),(3.2,-5.2),(3.4,-5),(1.4,0),(0,0)],'hull',26); [k.lathe(0,-4.0-i*1.1,3,[(2.0+i*.5,0),(2.25+i*.5,.1),(2.0+i*.5,.2)],'brass',26) for i in range(3)]
    for s in (-1,1): nacelle(k,s*3.0,.4,-3,.9,5,0,'cream'); k.ball(s*2.2,-1.2,0,1.2,'copper',16)
    ports(k,1.45,.3,-5,2,9,.22); k.box(0,1.2,2,1.4,.7,1.6,'hulld',.08); k.box(0,1.4,2.83,1.1,.3,.05,'winh',0)
def o_panel(k):
    """one leaf of the lantern"""
    for x in (-3.1,0,3.1):
        for y in (-3.1,0,3.1): k.box(x,y-1.45,0,2.9,2.9,.16,'copper',.04); k.box(x,y-1.3,.10,2.6,2.6,.04,'winh' if (x+y)==0 else 'win',0)
    k.beam((0,-5,-.5),(0,5,-.5),.35,'bronze'); k.beam((-5,0,-.5),(5,0,-.5),.35,'bronze'); k.ball(0,0,-1.0,.8,'hulld',14); k.box(0,-.2,-2,.5,.4,1.6,'gun',.05)
def o_dome(k):
    """somewhere to live, on somebody's moon"""
    minicity(k,0,1.5,0,5.,k.rng); k.lathe(0,0,0,[(0,0),(6.6,0),(6.2,1.0),(5.4,1.4),(0,1.4)],'hulld',40); [k.box(*arc_(a,7.4,0),2.4,1.6,3.0,'hull',.15,ry=-math.degrees(a)) for a in np.arange(5)*math.pi*.4]
def arc_(a,r,y): return (math.cos(a)*r,y,math.sin(a)*r)
