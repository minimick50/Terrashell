"""the rooms inside a city's buildings. people are 1.75 tall here; floor at y=0; the camera lives inside.
every room has: a 'walk' path (an aisle people stroll along, in order), 'cam' keyframes (position, look, position, look...)
and 'glow' points that flicker in the game."""
from ships2 import *
import parts, math, dress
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
            with k.at(x,0,z,90): dress.tools(k,1.05,3.3,1.5,i*2+(q>0)+3)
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
            dress.stall(k,x,z,90 if q<0 else -90,cl[(i*2+(q>0))%len(cl)],i*2+(q>0)+11)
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
            with k.at(x+q*.42,0,z,90 if q<0 else -90): dress.glassware(k,1.03,4.6,1.0,i*2+(q>0)+5)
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
                dress.tree(k,x+q*.2,.72,z+.2,6.6 if i else 6.0,2.35,i*3+(q>0)+2,1.0,'citrus' if (i+(q>0))%4==0 else None)
                for j in range(7): dress.bush(k,x-1.35+(j%4)*.9,.72,z-1.7 if j<4 else z+1.75,.62+.2*(j%2),i*30+j+(q>0)*9,['berry','cream','lilac'][j%3] if j%2 else None)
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
    dress.tree(k,0,.3,-12.6,7.4,2.9,41,1.15); k.lathe(0,0,-12.6,[(0,0),(1.6,0),(1.6,.5),(1.4,.5),(0,.4)],'stone',24)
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
    # the carriage: riveted plate, brass where hands go, and stripes where they shouldn't
    k.box(0,.5,-4,5.0,2.3,4.4,'hulld',.14,taper=.88); k.box(0,.5,-4,5.3,.35,4.7,'steel',.06); k.box(0,2.72,-4,4.6,.14,4.05,'brass',.03)
    for q in (-1,1):
        for z in (-5.6,-4.0,-2.4):
            k.box(q*2.36,1.0,z,.08,1.35,1.25,'plated',.03)
            for a in (-.5,.5):
                for b in (.12,1.2): k.cyl(q*2.42,1.0+b,z+a,.055,.06,'brass',8,rz=90)
        k.box(q*1.55,.95,-1.74,1.2,1.45,.08,'plated',.03)
        for b in (.15,.75,1.3):
            for a in (-.48,.48): k.cyl(q*1.55+a,.95+b,-1.68,.05,.06,'brass',8,rx=90)
        for n in range(6): k.box(q*2.62,.55,-5.8+n*.72,.05,.24,.36,'yellow' if n%2 else 'black',0)
    # two great arms, and the trunnion the gun turns on
    for q in (-1,1):
        k.box(q*2.0,2.8,-4,.55,2.5,2.3,'steel',.1,taper=.62); k.box(q*2.3,3.0,-4,.12,1.7,1.5,'bronze',.05,taper=.6)
        k.cyl(q*2.36,4.75,-4,.78,.42,'steel',28,rz=90); k.cyl(q*2.6,4.75,-4,.56,.2,'brass',28,rz=90); k.cyl(q*2.72,4.75,-4,.2,.12,'bronze',16,rz=90)
        for a in range(8): t=a*math.pi/4; k.cyl(q*2.72,4.75+math.sin(t)*.42,-4+math.cos(t)*.42,.05,.08,'steel',8,rz=90)
    with k.at(0,4.75,-4,0,rx=-38):
        # the piece itself, breech downwards, with the bands shrunk on
        k.cyl(0,-3.3,0,1.38,3.9,'steel',36); k.cyl(0,.6,0,1.12,3.4,'hulld',32); k.cyl(0,4.0,0,.92,9.0,'steel',32)
        for y,r_,h_,c_ in ((-3.35,1.5,.5,'brass'),(-2.0,1.46,.22,'bronze'),(-.75,1.46,.22,'bronze'),(.45,1.44,.4,'brass'),(2.2,1.18,.18,'bronze'),(3.85,1.18,.4,'brass'),(6.2,.99,.2,'bronze'),(8.6,.99,.2,'bronze'),(11.0,.99,.3,'brass')): k.cyl(0,y,0,r_,h_,c_,36)
        # what takes the kick
        for q in (-1,1):
            k.cyl(q*.95,-1.6,1.15,.24,5.2,'brass',18); k.cyl(q*.95,3.6,1.15,.13,2.6,'steel',14)
            for y in (-1.5,1.2,3.3): k.box(q*.95,y,.95,.62,.22,.7,'bronze',.04)
        # the breech: a door as thick as a man, its wheel, and the light that says it's loaded
        k.cyl(0,-3.75,0,1.12,.42,'hulld',32); k.cyl(0,-3.95,0,.82,.24,'steel',32); k.cyl(0,-4.1,0,.34,.2,'brass',20)
        k.lathe(0,-4.42,0,[(1.02,0),(1.14,.05),(1.14,.15),(1.02,.2),(.95,.1)],'brass',36)
        for a in range(6): k.box(0,-4.36,0,2.05,.07,.1,'brass',.01,ry=a*30)
        k.cyl(0,-4.5,0,.2,.34,'bronze',16)
        for a in range(10): t=a*math.pi/5; k.cyl(math.cos(t)*1.28,-3.5,math.sin(t)*1.28,.09,.2,'steel',10)
        k.box(-1.35,-2.9,.6,.3,.5,.3,'dark',.04); k.box(-1.52,-2.75,.6,.03,.22,.2,'redg',0)
    # the arc it's raised by, tooth by tooth
    for q in (-1,1):
        for a in range(15):
            t=math.radians(196+a*7.2); y=4.75+math.sin(t)*2.55; z=-4+math.cos(t)*2.55
            k.box(q*1.62,y-.16,z,.24,.34,.36,'bronze',.02,rx=-math.degrees(t)-90)
            k.box(q*1.62,y-.05-math.sin(t)*-.24,z+math.cos(t)*.24,.2,.16,.16,'steel',.01,rx=-math.degrees(t)-90)
        k.cyl(q*1.95,2.95,-1.9,.42,.5,'steel',18,rz=90); k.lathe(q*2.95,1.2,-1.2,[(.0,0),(.18,0),(.18,.9),(.0,.9)],'gun',12)
        # the layers' seats and handwheels
        k.box(q*3.05,.5,-1.1,.12,1.5,.12,'gun',.02); k.cyl(q*3.05,1.95,-1.35,.42,.07,'brass',24,rx=90); k.cyl(q*3.05,1.95,-1.3,.08,.2,'bronze',10,rx=90)
        k.cyl(q*3.05,.9,-.35,.3,.12,'red',18); k.cyl(q*3.05,.5,-.35,.06,.4,'steel',8)
        # floodlights at its feet, turned up on it
        for x,z in ((4.1,.1),(4.3,-7.4)):
            k.box(q*x,.5,z,.5,.08,.4,'gun',.02); k.box(q*(x+.2),.55,z,.05,.45,.3,'steel',.01)
            k.box(q*(x-.02),.68,z,.3,.34,.44,'yellow',.04,rz=q*32); k.box(q*(x-.19),.76,z,.03,.28,.36,'lamp',.01,rz=q*32)
            k.light(q*(x-.55),1.25,z,'#ffcf98',7.5)
    k.box(0,.5,-1.0,1.7,1.15,.55,'steel',.05,taper=.9); k.box(0,1.45,-.95,1.35,.42,.3,'dark',.04); k.box(0,1.5,-.79,1.1,.3,.03,'redg',0)
    k.light(0,2.6,1.4,'#ffd8b0',7.0); k.light(0,9.5,-7.5,'#ffcf98',9.0)
    # the shell hoist and racks of shells
    with k.at(-4.5,0,3.5,90,sc=2.4): parts.conveyor(k,0,0,0,5.0,0,.5,'crate')
    for q in (-1,1):
        for i in range(5):
            z=-12+i*4.6; x=q*(W-1.5)
            for b in range(3):
                k.box(x,.4+b*1.4,z,1.2,.1,3.4,'gun',.01)
                for c in range(6): k.cyl(x,.5+b*1.4,z-1.4+c*.56,.2,1.0,'brass',18,rz=90); k.cyl(x-q*.55,.5+b*1.4,z-1.4+c*.56,.21,.2,'red',18,rz=90)
            [k.box(x+s*.55,0,z+t*1.65,.08,4.6,.08,'dark',0) for s in (-1,1) for t in (-1,1)]
        k.box(q*6.5,0,8,1.6,1.1,2.6,'gun',.05,taper=.8); k.box(q*6.5,1.1,8,1.2,.5,2.4,'dark',.04)
        for j in range(4): k.box(q*6.0,1.25,7.0+j*.6,.02,.3,.4,['redg','winh','cyang','redg'][j],0)
        for i in range(4): k.box(q*(W-.6),6.2,-12+i*7,.3,.3,.3,'redg',.02); k.light(q*(W-1.2),6.0,-12+i*7,'#ff3a20',1.5)
    k.light(0,6.5,-1.0,'#ffd0a0',8.)
    walkpath(k,[(-3.0,13),(-3.0,8),(-6.4,4.5),(-7.6,-1),(-7.6,-7),(-5.6,-11),(0,-11.8),(5.6,-11),(7.6,-7),(7.6,-1),(6.4,4.5),(3.0,8),(3.0,13)])
    cams(k,[[(6.6,2.6,5.2),(0,4.0,-4.2)],[(7.6,1.8,3),(10.5,1.5,-3)],[(0,2.2,9.5),(0,4.4,-4)],[(-3.6,2.2,2.2),(0,3.0,-3.4)],[(-7.6,2.0,-10.5),(0,5.6,-4.6)]])
    glows(k,[(0,1.5,-1.1),(-11.4,6.35,-12),(11.4,6.35,-12),(-11.4,6.35,-5),(11.4,6.35,-5),(-11.4,6.35,2),(11.4,6.35,2)])
# ---------------------------------------------------------------- observatory: a brass telescope on a gear, an orrery over it, charts on every table
def observatory(k):
    frame(k,('plated','wood','plated','slate'),('wblue','slate'),'brass','wblue',roof='wblue',lamp='#c8d8ff',lp=4.5,windows=False)
    r=k.rng
    # star maps in the walls where the windows would be
    for q in (-1,1):
        for i in range(8):
            zc=Z0+3.25+i*3.5; k.box(q*(W-.36),3.6,zc,.08,3.6,2.7,'navy',.01)
            for e in (-1.4,1.4): k.box(q*(W-.42),3.5,zc+e,.14,3.8,.12,'brass',.01)
            for e in (3.5,7.25): k.box(q*(W-.42),e,zc,.14,.12,2.9,'brass',.01)
            for j in range(16):
                sz=r.choice([.05,.05,.08,.12]); k.box(q*(W-.43),3.8+r.uniform(0,3.2),zc+r.uniform(-1.2,1.2),.03,sz,sz,r.choice(['winh','blueh','winh','lamp']),0)
            for j in range(4): k.box(q*(W-.42),4.1+r.uniform(0,2.4),zc+r.uniform(-.7,.7),.02,.025,r.uniform(.5,1.1),'brass',0,rx=r.uniform(-60,60))
    # the round floor it turns on, with a toothed ring and degrees marked on it
    k.lathe(0,0,-5.5,[(0,.0),(5.6,.0),(5.6,.35),(5.2,.5),(0,.5)],'hulld',56); k.lathe(0,.5,-5.5,[(4.5,0),(5.0,0),(5.0,.08),(4.5,.08)],'brass',56)
    for i in range(72):
        a=i*math.pi/36; k.box(math.cos(a)*5.65,.05,-5.5+math.sin(a)*5.65,.16,.26,.2,'bronze',.01,ry=-math.degrees(a)); 
        if i%3==0: k.box(math.cos(a)*4.75,.58,-5.5+math.sin(a)*4.75,.34 if i%9==0 else .2,.02,.04,'dark',0,ry=-math.degrees(a))
    k.lathe(0,.5,-5.5,[(0,0),(2.0,0),(1.7,.5),(1.1,1.2),(1.0,1.5),(0,1.5)],'gun',32)
    # the mount, and the telescope on it
    for q in (-1,1): k.box(q*1.25,1.9,-5.5,.35,2.9,1.1,'bronze',.06,taper=.7); k.cyl(q*1.55,4.3,-5.5,.42,.3,'brass',24,rz=90)
    with k.at(0,4.3,-5.5,0,rx=-52):
        k.cyl(0,-3.6,0,.78,6.6,'brass',28); k.cyl(0,3.0,0,.95,1.5,'bronze',28); k.lathe(0,4.5,0,[(.95,0),(1.08,.1),(1.08,.4),(.9,.4),(.86,.1)],'brass',28); k.cyl(0,4.35,0,.86,.06,'blueh',28)
        for y in (-3.5,-2.0,-.6,.9,2.4,3.6): k.lathe(0,y,0,[(.78,0),(.9,.04),(.9,.2),(.78,.24)],'bronze',28)
        k.cyl(0,-4.7,0,.4,1.2,'bronze',20); k.cyl(0,-5.2,0,.24,.6,'dark',16); k.cyl(1.05,-2.6,0,.18,4.0,'gun',12); k.cyl(1.05,1.4,0,.24,.3,'brass',12)
        for q in (-1,1): k.box(q*.95,-1.2,0,.3,1.6,.5,'gun',.04)
        k.lathe(-1.2,-1.8,0,[(.5,-.05),(.62,-.05),(.62,.05),(.5,.05)],'brass',24,rz=90)
        for i in range(6): k.box(-1.2,-1.8,0,.05,1.1,.05,'brass',0,rx=i*30)
    # steps and a chair at the eyepiece
    for i in range(5): k.box(0,.5+i*.28,1.0-i*.42,1.6,.1,.5,'wood',.02)
    for q in (-1,1): rod(k,[(q*.8,.5,1.1),(q*.8,2.6,-.9)],.05,'brass')
    k.box(0,1.95,-.9,1.7,.12,1.3,'wood',.02); k.box(0,2.07,-.7,.7,.4,.6,'clothr',.05); k.box(0,2.4,-.35,.7,.8,.14,'clothr',.05)
    # the orrery, hung over the near end: a lamp for the sun and every world on its own arm
    c=(0,6.1,7.5); k.cyl(0,6.1,7.5,.07,H-6.0,'brass',10); k.lathe(*c,[(0,-.5),(.35,-.36),(.5,0),(.35,.36),(0,.5)],'lamp',24,smooth=True); k.light(0,5.4,7.5,'#ffd090',9.)
    for i,(R,s_,m) in enumerate([(1.1,.13,'tan'),(1.7,.19,'orange'),(2.4,.22,'blueg'),(3.1,.17,'red'),(4.1,.46,'tan'),(5.1,.38,'cream')]):
        a=i*2.2+.6; y=6.1-.12*i
        k.lathe(0,y,7.5,[(R-.025,-.02),(R+.025,-.02),(R+.025,.02),(R-.025,.02)],'brass',64)
        x,z=math.cos(a)*R,7.5+math.sin(a)*R; k.lathe(x,y+.1,z,[(s_*math.sin(t*math.pi/8),-s_*math.cos(t*math.pi/8)) for t in range(9)],m,20,smooth=True); rod(k,[(0,y,7.5),(x,y,z)],.03,'brass')
        if i==5: k.lathe(x,y+.1,z,[(.5,0),(.82,0),(.82,.02),(.5,.02)],'cream',32,rx=22)
        if i in (2,4): k.lathe(x+s_*1.7,y+.25,z,[(.06*math.sin(t*math.pi/5),-.06*math.cos(t*math.pi/5)) for t in range(6)],'stone',10,smooth=True)
    # chart tables down both sides, with rolled maps, lamps and a globe apiece
    for q in (-1,1):
        for i in range(4):
            x=q*8.0; z=-9+i*5.8
            k.box(x,.0,z,.9,.9,2.6,'wood',.04); k.box(x,.9,z,1.9,.1,3.4,'wood',.03); k.box(x,1.0,z+.1,1.4,.02,2.2,'cream',0,ry=r.uniform(-8,8))
            for j in range(5): k.box(x+r.uniform(-.5,.5),1.025,z+r.uniform(-.9,.9),r.uniform(.3,.8),.01,.02,'navy',0,ry=r.uniform(0,180))
            for j in range(3): k.cyl(x-q*.55,1.0+.13*(j%2),z-1.4+j*.12,.06,.9,'clothc',8,rx=90)
            k.cyl(x+q*.6,1.0,z+1.35,.05,.5,'brass',8); k.lathe(x+q*.6,1.5,z+1.35,[(.05,.16),(.22,0),(.2,0),(.04,.13)],'green',14); k.box(x+q*.6,1.48,z+1.35,.08,.06,.08,'lamp',0); k.light(x+q*.4,1.75,z+1.2,'#ffc880',2.2)
            if i%2==0: k.lathe(x+q*.4,1.4,z-1.3,[(.3*math.sin(t*math.pi/8),-.3*math.cos(t*math.pi/8)) for t in range(9)],'tblue',18,smooth=True); k.lathe(x+q*.4,1.4,z-1.3,[(.33,-.02),(.37,-.02),(.37,.02),(.33,.02)],'brass',24,rx=70); k.cyl(x+q*.4,1.0,z-1.3,.12,.12,'wood',12)
            k.box(x-q*1.5,0,z+.3,.5,.55,.5,'wood',.03)
        for i in range(3):
            x=q*(W-1.1); z=-6.2+i*5.8
            for b in range(5): k.box(x,.2+b*.62,z,.9,.06,1.9,'wood',.01); [k.cyl(x-.4,.34+b*.62,z-.8+c*.2,.08,.8,r.choice(['clothc','cream','tan']),8,rz=-90) for c in range(9) if r.random()<.8]
            for e in (-.97,.97): k.box(x,0,z+e,.95,3.3,.07,'wood',.01)
    # the slit in the end wall it looks through
    k.box(0,1.0,Z0+.5,3.4,7.4,.12,'navy',.01)
    for q in (-1,1): k.box(q*1.85,.6,Z0+.55,.35,8.1,.5,'brass',.04)
    for j in range(60): s_=r.choice([.03,.04,.05,.09]); k.box(r.uniform(-1.5,1.5),1.2+r.uniform(0,7.0),Z0+.58,s_,s_,.02,r.choice(['winh','blueh','lamp']),0)
    k.light(0,5,Z0+2.5,'#90b0ff',7.)
    walkpath(k,[(-5.9,13),(-5.9,8),(-5.9,3),(-6.3,-3),(-6.3,-9),(-4.6,-12.2),(0,-12.8),(4.6,-12.2),(6.3,-9),(6.3,-3),(5.9,3),(5.9,8),(5.9,13),(2.5,11.5),(-2.5,11.5)])
    cams(k,[[(5.6,2.0,6.5),(-.4,3.6,-5.5)],[(5.6,2.4,1.5),(0,4.6,-6.5)],[(0,2.2,13.6),(0,4.4,2)],[(-5.8,1.8,9),(0,5.8,7)],[(-5.8,2.6,0),(0,4.5,-6)]])
    glows(k,[(0,6.1,7.5)])
# ---------------------------------------------------------------- bathhouse: a long warm pool under lanterns, tubs, a waterfall, towels
def bathhouse(k):
    frame(k,('stone','teal','stone','stone'),('stone','tblue'),'copper','winh',roof='wood',lamp='#ffcf98',lp=6.5)
    r=k.rng
    # the pool: steps down into it, tiled edge, and the water
    k.box(0,.0,-1.5,8.6,.42,17.6,'stone',.08); k.box(0,.42,-1.5,8.2,.06,17.2,'teal',.02); k.box(0,.36,-1.5,7.2,.14,16.2,'pool',.01)
    for i in range(46): k.lathe(r.uniform(-3.3,3.3),.505,-9.2+r.uniform(0,15.4),[(.16+.2*(i%3),0),(.18+.2*(i%3),0),(.18+.2*(i%3),.004),(.16+.2*(i%3),.004)],'water' if i%4==0 else 'teal',18)
    for i in range(7): k.lathe(r.uniform(-2.8,2.8),.5,-8+i*2.1,[(0,0),(.3,.0),(.34,.05),(0,.05)],['leafl','leaf','orange'][i%3],10)
    for q in (-1,1):
        for i in range(32): k.box(q*3.85,.48,-9.6+i*.52,.34,.03,.44,['teal','cream','tblue'][i%3],0)
        for i in range(7):
            z=-8.8+i*2.45; x=q*4.9
            k.lathe(x,0,z,[(0,0),(.55,0),(.55,.3),(.4,.42),(.34,.6),(.30,3.6),(.36,3.8),(.52,4.0),(.55,4.3),(0,4.3)],'cream',20); k.lathe(x,.55,z,[(.36,0),(.42,.03),(.42,.12),(.36,.15)],'copper',20); k.lathe(x,3.55,z,[(.33,0),(.4,.03),(.4,.12),(.33,.15)],'copper',20)
            if i<6: k.box(x,4.3,z+1.22,.6,.5,2.5,'stone',.05); k.box(x,4.75,z+1.22,.75,.12,2.5,'copper',.02)
    # lanterns on lines over the water
    for i in range(9):
        z=-9+i*2.0
        rod(k,[(-4.9,5.0,z),(-2.4,4.35,z),(0,4.1,z),(2.4,4.35,z),(4.9,5.0,z)],.02,'dark')
        for x,y in ((-2.4,4.35),(0,4.1),(2.4,4.35)):
            m=r.choice(['clothr','clothc','orange']); k.lathe(x,y-.55,z,[(0,0),(.16,.02),(.24,.2),(.24,.32),(.14,.5),(0,.5)],r.choice(['paper','paper','paperr']),14,smooth=True); k.box(x,y-.07,z,.2,.05,.2,'dark',0)
        if i%2==0: k.light(0,3.5,z,'#ffb868',3.2)
    # the fall at the far end: a copper trough, water down a rock face, into the pool
    for i in range(26): parts.rockm(k,r.uniform(-5.2,5.2),r.uniform(-.2,4.6),-13.2+r.uniform(-.8,.6),r.uniform(.6,1.25),r.choice(['rock','rockd','rock']))
    k.box(0,5.1,-12.6,4.6,.5,1.2,'copper',.06); k.box(0,5.3,-12.5,4.2,.34,1.1,'water',.02)
    k.box(0,.5,-11.8,4.0,4.9,.05,'pool',0)
    for i in range(34): x=-1.92+i*.116; k.box(x,.5,-11.75+r.uniform(-.06,.06),r.uniform(.05,.12),4.9,.05,r.choice(['water','pool','tblue','foam']),0)
    for i in range(26): k.lathe(r.uniform(-2.4,2.4),.5,-11.2+r.uniform(-.5,.7),[(0,0),(.22,.02),(.16,.14),(0,.2)],'foam',9,smooth=True)
    # tubs down one side, with somebody's things beside each
    for i in range(4):
        x=8.5; z=-9.5+i*5.4
        k.lathe(x,0,z,[(0,0),(1.25,0),(1.4,1.05),(1.28,1.05),(1.15,.75),(0,.75)],'wood',26); k.lathe(x,.72,z,[(0,0),(1.17,0),(1.17,.05),(0,.05)],'water',26)
        for y in (.18,.78): k.lathe(x,y,z,[(1.27+y*.12,0),(1.33+y*.12,0),(1.33+y*.12,.09),(1.27+y*.12,.09)],'copper',26)
        k.box(x-1.9,0,z,.7,.45,.9,'wood',.03); [k.box(x-1.9,.45+j*.09,z+r.uniform(-.05,.05),.5,.08,.6,r.choice(['cream','clothr','cloths','clothc']),.03) for j in range(4)]
        rod(k,[(W-.5,2.6,z),(x+.9,2.6,z),(x+.9,1.25,z)],.09,'copper'); k.cyl(x+.9,2.5,z+.0,.18,.2,'copper',12)
    # benches, towels on hooks, and shelves of soap down the other
    for i in range(4):
        x=-8.9; z=-9.5+i*5.4
        k.box(x,.45,z,1.0,.1,3.4,'wood',.03); [k.box(x,0,z+e,.8,.45,.12,'wood',.02) for e in (-1.4,1.4)]
        k.box(-W+.7,2.2,z,.12,.14,3.4,'copper',.02)
        for j in range(6): k.box(-W+.85,1.05+r.uniform(0,.2),z-1.5+j*.6,.08,1.15,.4,['cream','clothr','clothc','cloths','teal','cream'][j],.03)
        k.box(-W+.8,3.1,z,.5,.06,2.6,'wood',.01); [k.box(-W+.8,3.16,z-1.1+j*.28,.2,r.uniform(.1,.26),.18,r.choice(['cream','leafl','clothr','tan']),.02) for j in range(9)]
        parts.tree(k,-6.6,0,z+2.7,1.9)
        k.lathe(-6.6,0,z+2.7,[(0,0),(.42,0),(.55,.6),(.46,.6),(.4,.45),(0,.45)],'teal',18)
    # the way in: a stone screen, a rack of slippers, a brazier each side
    for q in (-1,1): k.lathe(q*3.4,0,10.2,[(0,0),(.35,0),(.16,.2),(.13,.9),(.5,1.2),(.42,1.2),(0,1.05)],'copper',18); k.lathe(q*3.4,1.05,10.2,[(0,0),(.36,.02),(.2,.28),(.08,.5),(0,.62)],'fire',9); k.light(q*3.4,2.0,10.2,'#ff9a50',3.0)
    walkpath(k,[(-1.5,13),(-6.4,11.4),(-7.2,7.4),(-7.2,2),(-7.2,-3.4),(-7.2,-9),(-7.2,-3.4),(-5.9,9.2),(0,8.6),(5.9,9.2),(6.0,4.6),(6.0,-1),(6.0,-6.5),(6.0,-9.6),(6.0,-1),(5.9,9.2),(1.5,13)])
    cams(k,[[(1.6,3.0,11.6),(-.6,1.7,-6)],[(6.2,2.3,3.5),(5.4,1.4,-4)],[(0,2.6,12.6),(-1,2.6,-10)],[(-6.2,2.0,5.0),(-5.6,1.4,-2)],[(-6.0,2.8,-2),(0,2.8,-12)]])
    glows(k,[(-3.4,1.6,10.2),(3.4,1.6,10.2)]+[(0,3.75,-9+i*4.0) for i in range(5)])
# ---------------------------------------------------------------- theatre: a stage with the lamps up, red seats, boxes, and a moon on a string
def theatre(k):
    frame(k,('wood','clothr','clothr','wood'),('wred','wood'),'brass','wred',roof='wood',lamp='#ffbe80',lp=4.,windows=False)
    r=k.rng
    # the stage
    k.box(0,0,-11.2,19,1.3,7.6,'wood',.05); [k.box(-9.2+i*.8,1.3,-11.2,.76,.05,7.5,['wood','tan'][i%2],0) for i in range(24)]
    k.box(0,.15,-7.35,18.6,1.0,.12,'brass',.02); [k.box(-8.6+i*1.72,.3,-7.27,1.3,.7,.06,'wred',.02) for i in range(11)]
    for i in range(17):
        x=-8+i; k.lathe(x,1.32,-7.55,[(0,0),(.17,0),(.2,.12),(.13,.24),(0,.24)],'brass',10); k.box(x,1.42,-7.7,.16,.12,.06,'lamp',0)
        if i%4==0: k.light(x,1.9,-8.3,'#ffcf90',5.)
    # the arch round it, and the curtains tied back
    for q in (-1,1):
        k.box(q*9.6,0,-7.9,1.5,H-.6,1.1,'brass',.1); k.box(q*9.6,.2,-7.3,1.0,H-1.6,.2,'wred',.03); [k.box(q*9.6,1.0+j*1.4,-7.18,.5,.5,.1,'brass',.05,rz=45) for j in range(5)]
        for j in range(11):
            x=q*(8.7-j*.34); t=j/10; k.lathe(x,1.35,-8.6+.1*(j%2),[(.0,0),(.21,0),(.17,2.0-.6*t),(.2,3.0),(.24,6.3),(0,6.3)],'clothr',9)
        rod(k,[(q*8.9,3.2,-8.25),(q*7.0,2.9,-8.2),(q*5.4,3.5,-8.3)],.09,'brass')
    k.box(0,H-1.5,-7.9,20.6,1.5,1.1,'brass',.1); k.box(0,H-1.3,-7.3,18,1.1,.16,'wred',.03)
    for i in range(15): k.lathe(-8.4+i*1.2,H-1.6,-7.6,[(0,-.75),(.32,-.5),(.58,0),(0,0)],'clothr',10)
    k.lathe(0,H-.85,-7.15,[(0,0),(.85,0),(.85,.14),(.6,.2),(0,.2)],'brass',28,rx=90); [k.box(math.cos(i*math.pi/6)*.62,H-.85+math.sin(i*math.pi/6)*.62,-6.95,.08,.5,.06,'lamp',0,rz=math.degrees(i*math.pi/6)-90) for i in range(12)]
    # tonight's play: painted hills, a moon on a string, a cardboard ship going past
    k.box(0,1.35,-14.4,16,6.6,.1,'navy',0)
    for j in range(50): s_=r.choice([.05,.07,.1]); k.box(r.uniform(-7.6,7.6),3.4+r.uniform(0,4.3),-14.3,s_,s_,.03,r.choice(['winh','cream','lamp']),0)
    k.lathe(3.4,5.7,-13.9,[(0,0),(1.05,0),(1.05,.08),(0,.08)],'winh',32,rx=90); k.box(3.4,6.7,-13.9,.02,H-6.7,.02,'dark',0); k.light(3.0,5.6,-12.9,'#ffe0b0',4.)
    for i,(z,m) in enumerate([(-13.6,'tblue'),(-13.0,'teal'),(-12.4,'green')]):
        for j in range(8): k.lathe(-7+j*2+i*.7,1.35,z,[(0,1.5-i*.3+r.uniform(-.3,.4)),(.7,1.1-i*.25),(1.3,.4),(1.5,0),(0,0)][::-1],m,14)
    with k.at(-2.6,4.2,-12.0,0,rz=6): k.box(0,0,0,3.0,.5,.08,'cream',.02); k.box(.2,.5,0,1.1,.5,.08,'orange',.02); k.box(-1.7,.1,0,.5,.3,.08,'red',.02); k.box(1.55,.1,0,.3,.5,.08,'yellow',.02,rz=30); k.box(.3,1.0,0,.02,3.2,.02,'dark',0); [k.box(-1.0+j*.45,.2,.06,.2,.2,.02,'winh',0) for j in range(5)]
    # rows of seats, stepped, with an aisle down the middle
    for i in range(7):
        z=-4.2+i*2.05; y=max(0,(i-1)*.16)
        if y>0: k.box(0,0,z+.3,19 if i<6 else 19,y,2.05,'wood',.02)
        for q in (-1,1):
            for j in range(7):
                x=q*(1.75+j*1.02); k.box(x,y+.42,z,.82,.16,.75,'clothr',.05); k.box(x,y+.5,z+.38,.84,.95,.16,'clothr',.06,rx=8); k.box(x,y+1.42,z+.5,.86,.1,.12,'wood',.03); k.box(x+.46,y,z+.1,.08,.8,.7,'wood',.02); k.box(x+.46,y+.8,z+.05,.12,.06,.6,'brass',.02); k.box(x,y,z+.1,.5,.42,.5,'dark',.02)
            k.box(q*1.2,y+.05,z+.6,.06,.12,.12,'lamp',0)
    # boxes on both walls, each with its own lamp and a curtain
    for q in (-1,1):
        for i in range(3):
            z=-2.4+i*4.9; x=q*(W-1.3)
            k.box(x,3.5,z,2.4,.25,3.8,'wood',.04); k.box(x-q*1.15,3.75,z,.16,.9,3.8,'wred',.03); k.box(x-q*1.18,4.6,z,.3,.12,3.9,'brass',.03)
            for e in (-1.25,0,1.25): k.lathe(x-q*1.3,4.15,z+e,[(0,0),(.26,0),(.2,.08),(0,.1)],'brass',14,rz=q*90)
            for e in (-1.85,1.85): k.box(x,3.75,z+e,2.4,3.0,.12,'wood',.02); k.lathe(x-q*1.0,3.8,z+e*.92,[(0,0),(.16,0),(.1,1.5),(.2,2.9),(0,2.9)],'clothr',8)
            k.box(x+q*.2,3.75,z-.6,.7,.5,.7,'clothr',.05); k.box(x+q*.2,3.75,z+.7,.7,.5,.7,'clothr',.05)
            k.cyl(x-q*1.35,4.72,z+1.5,.03,.3,'brass',6); k.box(x-q*1.35,5.0,z+1.5,.12,.16,.12,'lamp',.02); k.light(x-q*1.7,4.9,z,'#ffb870',3.)
            k.box(x-q*.2,3.2,z,1.6,.3,.3,'brass',.05)
    # the chandelier
    for R,y,n in ((1.7,6.3,16),(1.1,6.9,12),(.55,7.4,8)):
        k.lathe(0,y,4.2,[(R-.06,0),(R+.06,0),(R+.06,.1),(R-.06,.1)],'brass',40)
        for i in range(n): a=i*2*math.pi/n; x,z=math.cos(a)*R,4.2+math.sin(a)*R; k.cyl(x,y+.1,z,.03,.2,'cream',6); k.box(x,y+.3,z,.05,.09,.05,'lamp',0); k.box(x,y-.26,z,.04,.24,.04,'icel',0)
    k.cyl(0,6.2,4.2,.07,H-6.1,'brass',10); k.light(0,5.6,4.2,'#ffcf90',9.)
    walkpath(k,[(0,13.2),(0,9),(0,5),(0,1),(0,-3),(0,-5.7),(-4,-5.9),(-8.7,-5.9),(-9.2,0),(-9.2,6),(-9.2,11.5),(-4,12.8),(4,12.8),(9.2,11.5),(9.2,6),(9.2,0),(8.7,-5.9),(4,-5.9)])
    cams(k,[[(5.4,3.0,8.6),(-1.0,3.0,-9)],[(5.6,2.6,2.0),(0,3.2,-12)],[(0,2.6,12.8),(0,3.8,-10)],[(-5.4,2.8,6),(9,4.4,1)],[(-5.0,2.4,-4),(1.5,3.8,-13)]])
    glows(k,[(x,1.6,-7.8) for x in (-8,-4,0,4,8)])
ALL=['workshop','market','lab','greenhouse','refinery','reactor','chapel','archive','battery','observatory','bathhouse','theatre']
