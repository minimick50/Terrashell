"""the rooms inside a city's buildings. people are 1.75 tall here; floor at y=0; the camera lives inside.
every room has: a 'walk' path (an aisle people stroll along, in order), 'cam' keyframes (position, look, position, look...)
and 'glow' points that flicker in the game."""
from ships2 import *
import parts, math
W=12.; Z0,Z1=-15.,15.; H=8.5
def frame(k,floor=('plated','asphalt'),wall=('wall','walld'),trim='bronze',win='win',roof='walld',lamp='#ffd9a0',lp=9.,ribs=True,windows=True,glassroof=False):
    """the shell: a long hall with ribs, high windows and lamps"""
    r=k.rng; k.cell=[1.2,3,8][k.lod]
    for i in range(-5,5):
        for j in range(-6,6): k.box(i*2.4+1.2,-.4,j*2.5+1.25,2.36,.4,2.46,floor[(i*3+j)%len(floor)],.03)
    for q in (-1,1):
        for i in range(9):
            z=Z0+1.5+i*3.5
            if ribs: rod(k,[(q*(W-.3),0,z),(q*(W-.45),H*.62,z),(q*(W-2.4),H*.93,z),(q*(W-6.5),H*1.0,z),(0,H*1.02,z)],.42,trim,t1=.3); k.box(q*(W-.7),0,z,.9,1.4,1.0,'hulld',.1,taper=.8)
        for i in range(8):
            zc=Z0+3.25+i*3.5
            k.box(q*W,0,zc,.6,3.3,3.4,wall[i%2],.06); k.box(q*W,3.3,zc,.6,H-3.3+.6,3.4,wall[(i+1)%2],.06)
            k.box(q*(W-.45),3.2,zc,.25,.16,3.3,trim,.02)
            if windows:
                k.box(q*(W-.34),4.6,zc,.12,2.6,2.2,win if i%3 else 'winh',.02)
                for b in range(3): k.box(q*(W-.4),4.6+b*1.3,zc,.18,.08,2.4,trim,.01)
            k.box(q*(W-.55),2.7,zc,.4,.22,.4,'lamp',.03); k.light(q*(W-1.6),3.0,zc,lamp,lp*.5)
    # the ends: a big doorway at the near end, a solid wall at the far end
    k.box(0,0,Z0,2*W+1,H+1,.8,wall[1],.1)
    for q in (-1,1): k.box(q*(W*.55+2.5),0,Z1,W*.9-4,H+1,.8,wall[1],.1)
    k.box(0,4.6,Z1,7.5,H-3.6,.8,wall[0],.1); k.box(0,4.4,Z1-.3,7.8,.35,1.0,trim,.04)
    for q in (-1,1): k.box(q*3.9,0,Z1-.3,.6,4.6,1.0,trim,.05)
    # roof
    for i in range(9):
        z=Z0+1.5+i*3.5
        if glassroof:
            for q in (-1,1): k.box(q*W*.5,H+.3,z+1.75,W,.08,3.3,'glassp',0,rz=-q*12)
        else:
            for q in (-1,1): k.box(q*W*.52,H+.25,z+1.75,W*1.04,.3,3.2,roof,.04,rz=-q*8)
        if i<8: k.box(0,H+.05,z+1.75,.5,.12,1.0,'winh',.02); k.light(0,H-.6,z+1.75,lamp,lp)
def walkpath(k,pts): hard(k,'walk',[(x,.02,z) for x,z in pts])
def cams(k,L): hard(k,'cam',[p for q in L for p in q])
def glows(k,L): hard(k,'glow',L)
def S(k,x,z,sc=2.5,ry=0): return k.at(x,0,z,ry,sc=sc)
# ---------------------------------------------------------------- workshop: benches, lathes, a mech in for repairs
def workshop(k):
    frame(k,('plated','asphalt','plated','hulld'))
    r=k.rng
    for q in (-1,1):
        for i in range(4):
            x=q*6.2; z=-10+i*5.2
            k.box(x,0,z,1.6,.95,3.4,'wood',.04); k.box(x,.95,z,1.8,.1,3.6,'bronze',.02)
            for j in range(5): k.box(x+r.uniform(-.5,.5),1.05,z-1.3+j*.65,r.uniform(.15,.4),r.uniform(.08,.35),r.uniform(.15,.4),r.choice(['steel','brass','red','teal','dark']),.02)
            if i%2==0:
                # a lathe: bed, head, chuck and the part turning in it
                k.box(x-q*1.6,0,z,.8,.9,2.8,'gun',.06); k.box(x-q*1.6,.9,z-1.0,.7,.6,.6,'hulld',.05); k.cyl(x-q*1.6,1.2,z-.4,.18,1.6,'steel',12,rx=90); k.box(x-q*1.6,.9,z+1.1,.5,.4,.4,'hulld',.04)
            k.box(x,2.9,z,.25,.12,1.6,'dark',0); k.box(x,2.75,z,.6,.14,1.2,'lamp',.02); k.light(x,2.5,z,'#ffcf90',3.)
            k.box(x,2.95,z,.04,H-2.9,.04,'dark',0)
        # shelves of parts along the wall
        for i in range(6):
            z=-12.5+i*5.0; x=q*(W-1.3)
            for b in range(4): k.box(x,.3+b*1.0,z,1.0,.08,2.8,'bronze',.01); [parts.crate(k,x,.38+b*1.0,z-1.0+c*.7,.45) for c in range(3) if r.random()<.75]
            [k.box(x+s*.45,0,z+t*1.35,.07,4.2,.07,'dark',0) for s in (-1,1) for t in (-1,1)]
    # the big press at the back, and a mech on the stand being mended
    k.box(0,0,-12.8,5,.5,3,'hulld',.06)
    for q in (-1,1): k.box(q*2.0,.5,-12.8,.7,5.2,.9,'gun',.05)
    k.box(0,5.7,-12.8,4.8,1.0,1.4,'hulld',.08); k.cyl(0,3.0,-12.8,.55,2.7,'steel',16); k.box(0,2.6,-12.8,1.8,.4,1.4,'gun',.04); k.box(0,.5,-12.8,2.0,.5,1.5,'hot',.02)
    k.light(0,1.5,-11.5,'#ff8a40',5.)
    # a ship's engine in on the cradle, half stripped
    for q in (-1,1): k.box(q*1.3,0,1.0+q*0,.5,1.4,.6,'hulld',.04); k.box(q*1.3,0,-1.4,.5,1.4,.6,'hulld',.04)
    nacelle(k,0,2.2,0.0,1.15,5.2,0,'hull',3); k.cyl(0,2.2,-2.8,.7,.4,'hot',16,rx=90); k.light(0,2.2,-3.4,'#ff8040',2.5)
    for q in (-1,1): k.box(q*2.6,0,1.0,.3,4.2,.3,'yellow',.02); k.box(0,4.2,1.0,5.6,.3,.4,'yellow',.02)
    k.box(0,0,1.0,4.4,.15,3.6,'black',.01)
    for i in range(7): k.box(-2.0+i*.66,.01,2.82,.3,.02,.06,'yellow',0)
    # an overhead crane rail down the middle
    for q in (-1,1): k.box(q*1.5,H-1.0,0,.3,.4,28,'yellow',.03)
    k.box(0,H-1.3,-4,3.6,.6,.8,'hulld',.05); k.box(0,H-2.6,-4,.06,1.3,.06,'dark',0); k.box(0,H-2.9,-4,.4,.3,.3,'yellow',.02)
    walkpath(k,[(-3.6,13),(-3.6,6),(-3.4,-2),(-3.5,-9),(-2.6,-10.6),(0,-10.6),(2.6,-10.6),(3.5,-9),(3.4,-2),(3.6,6),(3.6,13),(0,6),(0,4)])
    cams(k,[[(3.4,2.0,-8),(0,2.5,-12.5)],[(3.4,1.8,5),(6.2,1.2,-1)],[(0,3.2,12.5),(0,2.0,0)],[(-3.4,1.6,6),(0,2.2,1)],[(-3.4,2.4,-7),(-6.2,1.2,-10)]])
    glows(k,[(0,.9,-12.0),(6.2-1.6,1.4,-9.6),(-6.2+1.6,1.4,.8)])
# ---------------------------------------------------------------- market hall: stalls, lanterns, a fountain
def market(k):
    frame(k,('stone','plated','stone','wood'),('wall','wred'),'bronze','winh',lamp='#ffc070',lp=7.)
    r=k.rng; cl=['clothr','clothc','orange','green','wred','tblue']
    for q in (-1,1):
        for i in range(5):
            z=-11+i*5.0; x=q*6.6
            with k.at(x,0,z,90 if q<0 else -90,sc=2.6): parts.stall(k,0,0,0,0,cl[(i*2+(q>0))%len(cl)],1.2,.9)
            for j in range(3):
                if r.random()<.6:
                    with k.at(x+q*2.3,0,z-1.4+j*.9,sc=2.6): parts.barrel(k,0,0,0)
    # strings of lanterns across the hall
    for i in range(6):
        z=-12+i*4.8; n=14
        for j in range(n+1):
            x=-W+1+j*(2*W-2)/n; y=6.6-1.3*math.sin(math.pi*j/n)
            k.box(x,y,z,.22,.3,.22,'lamp' if j%2 else 'win',.03)
        k.beam((-W+1,6.8,z),(0,5.4,z),.02,'dark'); k.beam((0,5.4,z),(W-1,6.8,z),.02,'dark')
        k.light(0,5.0,z,'#ffb060',3.5)
    # the fountain where everybody meets
    k.lathe(0,0,0,[(0,0),(3.0,0),(3.0,.6),(2.7,.6),(2.7,.3),(0,.3)],'stone',36)
    k.cyl(0,.3,0,2.7,.22,'water',36,b=0); k.cyl(0,.3,0,.4,2.2,'stone',14); k.lathe(0,2.4,0,[(0,0),(1.2,0),(1.3,.3),(1.1,.35),(0,.25)],'brass',24); k.cyl(0,2.5,0,1.05,.08,'water',20,b=0)
    k.box(0,4.2,-14,6,1.6,.3,'clothr',.02); k.box(0,4.1,-14,6.4,.15,.4,'brass',.01)
    for q in (-1,1):
        for i in range(4): k.box(q*(W-.8),5.2,-10+i*6.5,.1,2.6,1.4,cl[i%len(cl)],0)
    walkpath(k,[(-3.4,13),(-3.6,6),(-3.6,-1),(-3.6,-8),(-2,-12.5),(2,-12.5),(3.6,-8),(3.6,-1),(3.6,6),(3.4,13),(0,8),(-3.2,3.5)])
    cams(k,[[(3.6,2.0,-9),(-2,2.5,-13)],[(3.6,1.7,5),(6.6,1.5,0)],[(0,2.6,13.5),(0,2.0,0)],[(-3.6,1.8,6),(0,1.6,-1)],[(-3.6,3.5,-8),(3,1.5,3)]])
    glows(k,[(0,6.0,-12),(0,6.0,-7.2),(0,6.0,-2.4),(0,6.0,2.4),(0,6.0,7.2)])
# ---------------------------------------------------------------- laboratory: benches of instruments, tanks, a telescope
def lab(k):
    frame(k,('cream','tsteel','cream','steel'),('cream','wwhite'),'steel','wind',roof='wwhite',lamp='#cfe6ff',lp=10.)
    r=k.rng
    for q in (-1,1):
        for i in range(3):
            x=q*5.8; z=-8+i*6.4
            k.box(x,0,z,1.8,.95,4.6,'wwhite',.04); k.box(x,.95,z,2.0,.08,4.8,'black',.01)
            for j in range(3):
                zz=z-1.5+j*1.5; k.box(x,1.03,zz,.8,.55,.6,'dark',.04); k.box(x-q*.41,1.1,zz,.02,.4,.5,r.choice(['cyang','blueh','tblue']),0)
            for j in range(4): k.cyl(x+r.uniform(-.6,.6),1.03,z+r.uniform(-2,2),.09,r.uniform(.25,.5),'icel',10)
            k.box(x,3.0,z,.6,.12,3.6,'lamp',.02); k.light(x,2.6,z,'#d8ecff',3.)
        # tall glass tanks with something glowing in each
        for i in range(3):
            x=q*(W-2.2); z=-9+i*7.5
            k.cyl(x,0,z,1.0,.5,'gun',20); k.cyl(x,.5,z,.92,3.8,'glassp',24,b=0); k.cyl(x,1.0,z,.22,2.4,'cyang',12,b=0); [k.box(x+math.cos(a_)*.86,.5,z+math.sin(a_)*.86,.08,3.8,.08,'steel',0) for a_ in np.linspace(0,6.28,7)[:-1]]; k.cyl(x,4.3,z,1.0,.4,'gun',20)
            k.tube([(x,4.7,z),(x,6.5,z),(q*(W-.6),7.0,z)],.12,'copper')
            k.light(x,2.4,z+q*0,'#58e8e0',4.)
    # the telescope at the far end, pointing up through a slot in the roof
    k.box(0,0,-12.5,5.0,.6,4.0,'gun',.08); k.cyl(0,.6,-12.5,1.6,.8,'steel',28)
    with k.at(0,2.0,-12.5,0,rx=-50): k.cyl(0,0,0,.9,6.5,'cream',24); k.cyl(0,6.5,0,1.05,.4,'brass',24); k.cyl(0,-.6,0,.6,.6,'dark',16)
    for q in (-1,1): k.box(q*1.8,.6,-12.5,.4,2.4,.8,'steel',.04)
    # a blackboard full of sums
    k.box(0,1.6,-14.4,7,3.0,.1,'dark',.01)
    for i in range(18): k.box(-3+r.uniform(0,6),1.8+r.uniform(0,2.5),-14.33,r.uniform(.3,1.4),.05,.02,'cream',0)
    for i in range(6): k.tube([(-W+1,7.4,-12+i*5),(0,7.8,-12+i*5+1),(W-1,7.4,-12+i*5)],.06,'copper',6,flange=False)
    walkpath(k,[(-2.6,13),(-2.8,5),(-2.8,-3),(-2.8,-9.5),(0,-9.6),(2.8,-9.5),(2.8,-3),(2.8,5),(2.6,13),(0,2),(-3.4,-1)])
    cams(k,[[(3.0,2.0,-8),(0,3.5,-12.5)],[(3.0,1.7,4),(9.8,2.2,-1.5)],[(0,3.0,13),(0,2,-5)],[(-3.0,1.6,5),(-5.8,1.2,1.6)],[(-3.0,2.2,-7),(-9.8,2.5,-9)]])
    glows(k,[(-9.8,2.4,-9),(9.8,2.4,-9),(-9.8,2.4,-1.5),(9.8,2.4,-1.5),(-9.8,2.4,6),(9.8,2.4,6)])
def leaf_(k,x,y,z,ry,tilt,l,w,m):
    """one leaf: a narrow blade in two halves, so it bends over at the tip"""
    with k.at(x,y,z,ry):
        with k.at(0,0,0,0,rx=tilt):
            k.box(0,0,0,w,l*.6,.025,m,0)
            with k.at(0,l*.58,0,0,rx=32): k.box(0,0,0,w*.72,l*.45,.02,m,0)
def plant(k,x,y,z,kind):
    r=k.rng; a0=r.uniform(0,360)
    if kind==0:
        for i in range(8): leaf_(k,x,y,z,a0+i*45+r.uniform(-14,14),r.uniform(12,38),r.uniform(.6,.95),.11,r.choice(['crop','leafl']))
    elif kind==1:
        for n_,t,l,m in ((8,66,.40,'leafd'),(7,42,.36,'leaf'),(5,18,.28,'leafl')):
            for i in range(n_): leaf_(k,x,y,z,a0+i*360/n_+r.uniform(-9,9),t,l,.17,m)
    else:
        k.cyl(x,y,z,.018,1.15,'wood',5)
        for i in range(11):
            h=.12+i*.095; leaf_(k,x,y+h,z,a0+i*137,r.uniform(58,84),r.uniform(.2,.3),.12,r.choice(['leaf','leafl']))
            if i%3==1:
                c=math.radians(a0+i*137+60); k.lathe(x+math.cos(c)*.12,y+h-.05,z+math.sin(c)*.12,[(0,-.055),(.05,-.02),(.05,.03),(0,.055)],r.choice(['red','orange','yellow']),6,smooth=True)
def vine(k,x,z,top,l,q):
    """a trailing stem down the glass with leaves all the way"""
    r=k.rng; n=int(l/.17); ph=r.uniform(0,6)
    for i in range(n):
        y=top-i*.17; zz=z+math.sin(i*.35+ph)*.22
        if i%3==0: k.box(x,y-.5,zz,.03,.52,.03,'leafd',0)
        for j in range(2): leaf_(k,x-q*.05,y,zz,(-90 if q>0 else 90)+r.uniform(-75,75),r.uniform(95,150),r.uniform(.2,.36),.15,r.choice(['leaf','leafd','leafl']))
# ---------------------------------------------------------------- greenhouse: trees, beds, a pond, a glass roof
def greenhouse(k):
    frame(k,('soil','stone','grass','stone'),('wwhite','glassp'),'steel','winh',lamp='#fff0c8',lp=11.,windows=False,glassroof=True)
    r=k.rng
    for q in (-1,1):
        for i in range(4):
            x=q*6.4; z=-10.5+i*5.6
            k.box(x,0,z,3.6,.7,4.4,'stone',.06); k.box(x,.7,z,3.3,.05,4.1,'soil',0)
            if i%2==0:
                for j in range(2): parts.tree(k,x+r.uniform(-.8,.8),.75,z-1+j*2,4.2)
            else:
                # rows of something different in every bed: tall leaves, low rosettes, or staked vines with fruit on
                kind=(i+(q>0)*2)%3
                for a in range(5):
                    for b in range(4): plant(k,x-1.3+a*.65,.72,z-1.6+b*1.05,(kind+(b>1))%3)
        # vines down the glass walls
        for i in range(10):
            z=-13.5+i*3.0
            vine(k,q*(W-.45),z+r.uniform(-.5,.5),7.4,r.uniform(3.2,5.4),q)
        for i in range(3): parts.tank(k,q*(W-1.8),0,-13+i*1.2+12*(i==2),.8,3.4,'copper',False)
    # the pond in the middle, with stepping stones
    k.lathe(0,0,-1,[(0,0),(3.3,0),(3.3,.35),(3.0,.35),(3.0,.15),(0,.15)],'stone',36); k.cyl(0,.15,-1,3.0,.1,'water',36,b=0)
    for i in range(5): k.cyl(-1.6+i*.8,.25,-1+(-.6 if i%2 else .6),.32,.12,'stone',10)
    parts.tree(k,0,.0,-12.6,5.0); k.lathe(0,0,-12.6,[(0,0),(1.6,0),(1.6,.5),(1.4,.5),(0,.4)],'stone',24)
    for i in range(6): k.box(0,H-.5,-12+i*5,.3,.3,.3,'lamp',.02)
    walkpath(k,[(-3.6,13),(-3.6,7),(-3.8,1),(-3.8,-5),(-3.4,-10),(-1.5,-10.5),(1.5,-10.5),(3.4,-10),(3.8,-5),(3.8,1),(3.6,7),(3.6,13),(0,5.5)])
    cams(k,[[(3.8,1.7,-8),(0,3,-12.6)],[(3.8,1.6,4),(6.4,2.5,-1)],[(0,2.4,13.5),(0,1.5,-1)],[(-3.8,1.6,5),(-6.4,2.8,0.7)],[(-3.8,2.0,-7),(0,.5,-1)]])
    glows(k,[(0,.4,-1)])
# ---------------------------------------------------------------- refinery: a crucible, moulds and a line of bright bar
def refinery(k):
    frame(k,('plated','hulld','asphalt','hulld'),('walld','rust'),'rust','win',roof='hulld',lamp='#ffb070',lp=8.)
    r=k.rng
    # the crucible, hung in its frame and tipped to pour
    for q in (-1,1): k.box(q*3.6,0,-9.5,.9,6.4,1.2,'gun',.06)
    k.box(0,6.0,-9.5,8.2,.9,1.4,'hulld',.08)
    with k.at(0,3.6,-9.5,0,rx=0,rz=18):
        k.lathe(0,0,0,[(0,-1.6),(1.6,-1.6),(2.2,-.4),(2.4,1.2),(2.2,1.3),(1.9,-.2),(1.4,-1.3),(0,-1.3)],'rust',28)
        k.cyl(0,-1.3,0,1.85,2.45,'hot',24,b=0)
    for q in (-1,1): k.cyl(q*3.0,3.6,-9.5,.35,.8,'steel',12,rz=90)
    # the stream of metal, the channel and the moulds
    k.box(2.6,.5,-9.5,.35,3.1,.35,'hot',0); k.box(2.6,0,-9.5,1.2,.5,1.2,'gun',.04)
    k.box(2.6,.35,-3.5,.8,.25,12,'gun',.03); k.box(2.6,.55,-3.5,.4,.06,12,'hot',0)
    k.light(1,2,-8,'#ff7020',10.); k.light(2.6,1.2,-3,'#ff7020',5.)
    for q in (-1,1):
        with k.at(q*6.4,0,0,0,sc=2.4): parts.conveyor(k,0,0,0,8.0,0,.5,'ingot')
        for i in range(3): parts.tank(k,q*(W-2.0),0,-11+i*7,1.1,5.0,'rust' if i%2 else 'copper',True,'flat')
        k.tube([(q*(W-2.0),5.6,-11),(q*(W-2.0),7.2,-11),(q*4,7.2,-11),(q*1.5,7.0,-9.5)],.3,'copper')
    # the hood over it all, venting up
    k.box(0,7.0,-9.5,7,.6,4,'rust',.08,taper=.6)
    for i in range(10): parts.crate(k,-5+r.uniform(-1,1),0,9+r.uniform(-3,3),.9,m=r.choice(['rust','steel','plated']))
    walkpath(k,[(-3.4,13),(-3.4,6),(-3.6,0),(-3.4,-6),(-1.0,-6.4),(0.6,-5.5),(0.6,0),(0.6,6),(0,10),(3.6,12),(4.4,6.5)])
    cams(k,[[(4.4,2.0,-5),(0,3.5,-9.5)],[(4.4,1.7,6),(2.6,.6,-2)],[(0,2.4,12.5),(0,2.5,-8)],[(-3.4,1.7,5),(-6.4,1.2,0)],[(-3.4,2.6,-5),(0,3.6,-9.5)]])
    glows(k,[(0,4.8,-9.5),(2.6,1.6,-9.5),(2.6,.7,-6),(2.6,.7,0),(2.6,.7,2)])
# ---------------------------------------------------------------- reactor core: a caged sun, a ring walk round it
def reactor(k):
    frame(k,('hulld','plated','hulld','asphalt'),('walld','hulld'),'gun','wind',roof='hulld',lamp='#bfe0ff',lp=6.)
    # warning stripes in a ring
    for i in range(40): a=i*2*math.pi/40; k.box(math.cos(a)*5.2,.0,-3+math.sin(a)*5.2,.5,.02,.3,'yellow' if i%2 else 'black',0,ry=-math.degrees(a))
    parts.reactor(k,0,0,-3,2.6,9.0,'hot','#ff7a30','hotw','gun')
    # the ring walk at half height, with stairs up
    n=48
    for i in range(n):
        a=i*2*math.pi/n; k.box(math.cos(a)*4.6,3.6,-3+math.sin(a)*4.6,1.4,.12,.66,'plated',.01,ry=-math.degrees(a))
    parts.railing(k,[(math.cos(a)*5.25,3.72,-3+math.sin(a)*5.25) for a in np.linspace(0,2*math.pi,37)],h=1.0,m='yellow')
    for i in range(6): a=i*math.pi/3+.3; k.box(math.cos(a)*5.1,0,-3+math.sin(a)*5.1,.25,3.6,.25,'gun',.02)
    with k.at(6.2,0,4.0,0): parts.stairs(k,0,0,0,3.6,1.0,90)
    # coolant pipes to the walls, and the control desks
    for q in (-1,1):
        for i in range(3):
            z=-10+i*5; k.tube([(q*2.4,6.5,z*.3-3),(q*6,7.4,z),(q*(W-.8),7.4,z)],.45,'copper' if i%2 else 'steel',10)
        for i in range(3):
            x=q*8.5; z=3+i*3.4; k.box(x,0,z,1.4,1.0,2.4,'gun',.04,taper=.8); k.box(x-q*.3,1.0,z,.9,.5,2.2,'dark',.04,rz=q*25)
            for j in range(4): k.box(x-q*.6,1.25,z-.8+j*.55,.02,.25,.4,['cyang','winh','redg','cyang'][j],0)
    k.light(0,1.0,-3,'#ff8030',14.); k.light(0,7,-3,'#ff9040',10.)
    walkpath(k,[(-3.0,13),(-4.0,7.5),(-6.4,2.0),(-6.8,-3),(-6.4,-8.5),(-3.0,-10.6),(0,-11.2),(3.0,-10.6),(6.4,-8.5),(6.8,-3),(6.6,1.0),(4.5,6.5),(3.0,13)])
    cams(k,[[(6.8,2.2,-9),(0,4,-3)],[(6.8,1.8,0),(0,3,-3)],[(0,2.0,12.5),(0,4.5,-3)],[(-6.8,1.8,0),(0,3,-3)],[(-6.8,2.6,-9),(0,5,-3)]])
    glows(k,[(0,2,-3),(0,4.5,-3),(0,6.5,-3)])
# ---------------------------------------------------------------- chapel: pews, candles, tall coloured windows
def chapel(k):
    frame(k,('stone','stone','plated'),('stone','wall'),'brass','wred',roof='walld',lamp='#ffc888',lp=6.,windows=False)
    r=k.rng; cw=['wred','wblue','winh','wolive']
    for q in (-1,1):
        for i in range(8):
            zc=Z0+3.25+i*3.5
            k.box(q*(W-.34),3.4,zc,.12,4.0,1.8,cw[(i+(q>0))%4],.01); k.lathe(q*(W-.36),7.4,zc,[(0,0),(.9,0),(0,.8)],cw[(i+(q>0)+1)%4],12,rz=q*90)
            for b in range(4): k.box(q*(W-.4),3.4+b*1.33,zc,.16,.07,1.9,'brass',.01)
        for i in range(7):
            z=-5+i*2.6; x=q*4.4
            k.box(x,0,z,5.2,.45,.6,'wood',.04); k.box(x,.45,z+.25,5.2,.7,.12,'wood',.02); [k.box(x+s*2.5,0,z,.15,.95,.7,'wood',.02) for s in (-1,1)]
    # the altar, its candles, and the bell above
    k.box(0,0,-12.2,8,.6,4,'stone',.05); k.box(0,.6,-12.8,3.6,1.1,1.4,'stone',.05); k.box(0,1.7,-12.8,3.9,.12,1.6,'clothr',.01)
    for i in range(9):
        x=-1.6+i*.4; h=r.uniform(.2,.5); k.cyl(x,1.82,-12.8+r.uniform(-.3,.3),.05,h,'cream',8); k.box(x,1.82+h,-12.8,.05,.07,.05,'lamp',0)
    for q in (-1,1):
        for i in range(5): k.cyl(q*(2.6+i*.3),0,-11+i*.2,.08,1.0+i*.2,'brass',8); k.box(q*(2.6+i*.3),1.0+i*.2,-11+i*.2,.08,.12,.08,'lamp',0)
    k.light(0,2.4,-12,'#ffb060',8.)
    k.lathe(0,7.2,-12.0,[(0,0),(.3,0),(.6,-.6),(1.1,-1.8),(1.2,-2.0),(0,-2.0)],'brass',24); k.box(0,7.2,-12.0,.1,1.3,.1,'dark',0)
    # the rose window
    k.lathe(0,5.5,-14.55,[(0,0),(2.6,0),(2.6,.12),(0,.12)],'wred',28,rx=90)
    for i in range(12): a=i*math.pi/6; k.box(math.cos(a)*1.3,5.5+math.sin(a)*1.3,-14.4,.12,2.4,.12,'brass',0,rz=math.degrees(a)+90)
    k.lathe(0,5.5,-14.45,[(2.5,0),(2.8,0),(2.8,.2),(2.5,.2)],'stone',32,rx=90)
    walkpath(k,[(0,13),(0,8),(0,3),(0,-2),(0,-7),(-1.5,-9.5),(-5.0,-8),(-8.6,-3),(-8.6,4),(-8.6,10),(-4,12.5),(4,12.5),(8.6,10),(8.6,4),(8.6,-3),(5,-8),(1.5,-9.5)])
    cams(k,[[(8.6,2.0,-6),(0,3,-13)],[(8.6,1.8,8),(0,1.5,0)],[(0,2.0,13.5),(0,3.5,-13)],[(-8.6,1.8,8),(0,1.5,0)],[(-8.6,2.4,-6),(0,5.5,-14)]])
    glows(k,[(-1.6+i*.4,2.15,-12.8) for i in range(0,9,2)]+[(-2.8,1.5,-10.6),(2.8,1.5,-10.6)])
# ---------------------------------------------------------------- archive: stacks of books, ladders, a globe
def archive(k):
    frame(k,('wood','plated','wood'),('wood','wall'),'brass','winh',roof='wood',lamp='#ffd090',lp=7.)
    r=k.rng; bc=['clothr','clothc','green','tblue','wred','tan','orange','wolive','navy']
    for q in (-1,1):
        for i in range(5):
            x=q*(3.2+i*1.85) if False else q*7.6; z=-11.5+i*5.4
            for s in (-1,1):
                xx=q*(4.4+ (s+1)*2.0)
                k.box(xx,0,z,.9,5.6,4.0,'wood',.03)
                for b in range(6):
                    y=.25+b*.9; zz=z-1.85
                    while zz<z+1.8:
                        w=r.uniform(.07,.16); hh=r.uniform(.45,.75)
                        k.box(xx+.3*(1 if xx<0 else -1)*0+(.46 if xx<0 else -.46),y,zz+w/2,.08,hh,w,r.choice(bc),0); zz+=w+.01
                    k.box(xx,y-.06,z,.95,.06,4.0,'brass',0)
            parts.ladder(k,q*5.3,0,z+1.0,5.2,90 if q>0 else -90,'brass')
    # reading tables with green lamps
    for i in range(4):
        z=-9+i*5.4
        k.box(0,0,z,2.2,.85,3.2,'wood',.05); k.box(0,.85,z,2.4,.08,3.4,'wolive',.01)
        for s in (-1,1): k.box(s*.6,.93,z+s*.6,.02,.35,.02,'brass',0); k.box(s*.6,1.25,z+s*.6,.35,.15,.2,'green',.02); k.box(s*.6,1.22,z+s*.6,.25,.04,.14,'lamp',0); k.light(s*.6,1.1,z+s*.6,'#ffd590',1.2)
        for s in (-1,1): k.box(s*1.6,0,z,.6,1.0,.6,'wood',.04)
        for j in range(3): k.box(r.uniform(-.8,.8),.93,z+r.uniform(-1.2,1.2),r.uniform(.3,.5),r.uniform(.06,.15),r.uniform(.4,.6),r.choice(bc),.01)
    # the globe at the end of the room
    k.cyl(0,0,-13,.9,.3,'brass',20); k.cyl(0,.3,-13,.12,1.4,'brass',8); k.ball(0,2.6,-13,1.2,'wblue',20); k.lathe(0,2.6,-13,[(1.25,-.06),(1.35,-.06),(1.35,.06),(1.25,.06)],'brass',28,rx=60)
    walkpath(k,[(0,13),(-1.6,10),(-2.0,5.5),(-2.0,.5),(-2.0,-4.5),(-1.6,-10.5),(0,-11.4),(1.6,-10.5),(2.0,-4.5),(2.0,.5),(2.0,5.5),(1.6,10)])
    cams(k,[[(2.6,1.8,-9),(0,2.6,-13)],[(2.6,1.7,4),(4.4,2.5,0)],[(0,2.4,13),(0,2,-8)],[(-2.6,1.6,5),(-4.4,2.4,1)],[(-6.4,2.0,-3),(-6.4,2.5,-11)]])
    glows(k,[(-.6,1.15,-9.6),(.6,1.15,-8.4),(-.6,1.15,-4.2),(.6,1.15,-3.0),(-.6,1.15,1.2),(.6,1.15,2.4)])
# ---------------------------------------------------------------- the gun battery: one enormous breech, shells and a crew
def battery(k):
    frame(k,('hulld','plated','hulld','asphalt'),('walld','gun'),'gun','wind',roof='hulld',lamp='#ffd0a0',lp=7.)
    r=k.rng
    # the turntable and the breech, barrel going up through the roof
    k.lathe(0,0,-4,[(0,0),(5.0,0),(5.0,.4),(4.6,.5),(0,.5)],'gun',40)
    for i in range(24): a=i*math.pi/12; k.box(math.cos(a)*4.8,.4,-4+math.sin(a)*4.8,.4,.14,.3,'yellow' if i%2 else 'black',0,ry=-math.degrees(a))
    k.box(0,.5,-4,5.2,2.6,4.4,'gun',.15,taper=.85); k.box(0,3.1,-4,4.2,1.6,3.6,'hulld',.12,taper=.8)
    with k.at(0,3.6,-4,0,rx=-38):
        k.cyl(0,0,0,1.5,3.0,'gun',28); k.cyl(0,3.0,0,1.15,9.0,'steel',24); k.cyl(0,3.0,0,1.3,.5,'gun',24); k.cyl(0,6.5,0,1.25,.4,'gun',24)
    for q in (-1,1): k.box(q*2.7,.5,-4,.7,3.6,1.6,'hulld',.08); k.cyl(q*2.9,2.6,-4,.6,.8,'steel',16,rz=90)
    k.box(0,.5,-1.6,2.0,1.4,.8,'dark',.05); k.box(0,1.2,-1.15,1.4,.6,.05,'redg',0)
    # the shell hoist and racks of shells
    with k.at(-4.5,0,3.5,90,sc=2.4): parts.conveyor(k,0,0,0,5.0,0,.5,'crate')
    for q in (-1,1):
        for i in range(5):
            z=-12+i*4.6; x=q*(W-1.5)
            for b in range(3):
                k.box(x,.4+b*1.4,z,1.2,.1,3.4,'gun',.01)
                for c in range(6): k.cyl(x,.5+b*1.4,z-1.4+c*.56,.2,1.0,'brass',10,rz=90); k.cyl(x-q*.55,.5+b*1.4,z-1.4+c*.56,.21,.2,'red',10,rz=90)
            [k.box(x+s*.55,0,z+t*1.65,.08,4.6,.08,'dark',0) for s in (-1,1) for t in (-1,1)]
        k.box(q*6.5,0,8,1.6,1.1,2.6,'gun',.05,taper=.8); k.box(q*6.5,1.1,8,1.2,.5,2.4,'dark',.04)
        for j in range(4): k.box(q*6.0,1.25,7.0+j*.6,.02,.3,.4,['redg','winh','cyang','redg'][j],0)
        for i in range(4): k.box(q*(W-.6),6.2,-12+i*7,.3,.3,.3,'redg',.02); k.light(q*(W-1.2),6.0,-12+i*7,'#ff3a20',1.5)
    k.light(0,6.5,-1.0,'#ffd0a0',8.)
    walkpath(k,[(-3.0,13),(-3.0,8),(-6.4,4.5),(-7.6,-1),(-7.6,-7),(-5.6,-11),(0,-11.8),(5.6,-11),(7.6,-7),(7.6,-1),(6.4,4.5),(3.0,8),(3.0,13)])
    cams(k,[[(7.6,2.0,-9),(0,3.5,-4)],[(7.6,1.8,3),(10.5,1.5,-3)],[(0,2.4,12.5),(0,4,-4)],[(-7.6,1.8,3),(0,2.5,-4)],[(-7.6,2.6,-9),(0,6,-6)]])
    glows(k,[(0,1.5,-1.1),(-11.4,6.35,-12),(11.4,6.35,-12),(-11.4,6.35,-5),(11.4,6.35,-5),(-11.4,6.35,2),(11.4,6.35,2)])
ALL=['workshop','market','lab','greenhouse','refinery','reactor','chapel','archive','battery']
