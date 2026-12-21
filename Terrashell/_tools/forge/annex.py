import math
"""a bubble's buildings, seen from outside: a small deck bolted to the glass low on one side, and on it a
little version of whatever is inside. built pointing along +x; the game turns each one to its own place"""
GX=10.25
def deck(k,lv):
    # the deck: a plate on two short struts and a hatch through the glass. (the game lifts all of this 5.1 up and
    # 1.6 out, so it sits at the bubble's waist; the numbers here are before that move)
    k.box(9.95,-5.62,0,2.7,.32,2.7,'hulld',.06)
    for z in (-1.0,1.0):
        k.beam((10.9,-5.8,z),(8.45,-7.2,z*.7),.13,'bronze')
        k.box(11.28,-5.55,z,.1,.28,.5,'win',0)
    k.box(8.55,-5.0,0,.7,1.05,.95,'hull',.05); k.box(8.88,-5.05,0,.06,.7,.5,'winh',0); k.box(8.55,-4.42,0,.8,.12,1.05,'bronze',.02)
    k.box(9.95,-5.42,1.33,2.5,.1,.06,'bronze',0); k.box(9.95,-5.42,-1.33,2.5,.1,.06,'bronze',0)
    k.ball(11.25,-5.35,1.25,.09,'lamp',6); k.ball(11.25,-5.35,-1.25,.09,'lamp',6)
Y=-5.46   # top of the deck
def x_workshop(k):
    k.box(10.25,Y+.5,0,1.5,1.0,1.9,'rust',.05); k.box(10.25,Y+1.08,0,1.6,.16,2.0,'hulld',.04,rz=0)
    for z in (-.55,0,.55): k.box(11.01,Y+.55,z,.05,.34,.3,'win',0)
    k.cyl(10.7,Y+1.5,.6,.16,.9,'dark',8); k.ball(10.7,Y+2.0,.6,.12,'hot',6)
    k.box(10.6,Y+.16,-1.15,.5,.32,.3,'wood',.02); k.box(10.95,Y+.12,1.15,.3,.24,.3,'steel',.02)
def x_market(k):
    k.box(10.25,Y+.42,0,1.5,.84,2.0,'cream',.04)
    for i,z in enumerate((-.75,-.25,.25,.75)): k.box(11.15,Y+.95,z,.5,.08,.5,'clothr' if i%2 else 'cream',0,rz=-14)
    for z in (-.6,0,.6): k.box(11.02,Y+.45,z,.05,.3,.34,'winh',0)
    k.cyl(10.25,Y+1.15,0,.45,.5,'teal',10); k.ball(10.25,Y+1.45,0,.45,'teal',10,half=True); k.ball(10.25,Y+1.95,0,.1,'lamp',6)
def x_lab(k):
    k.cyl(10.3,Y+.35,0,.85,.7,'hull',14); k.ball(10.3,Y+.72,0,.82,'glassp',14,half=True); k.ball(10.3,Y+.9,0,.35,'cyang',8)
    k.beam((10.7,Y+.7,.75),(10.95,Y+1.9,.9),.05,'steel'); k.ball(10.95,Y+1.95,.9,.1,'redg',6)
    k.cyl(10.8,Y+.25,-.95,.2,.5,'steel',8); k.box(11.0,Y+.5,0,.05,.22,.5,'win',0)
def x_greenhouse(k):
    k.box(10.3,Y+.12,0,1.7,.24,2.1,'soil',.02)
    k.ball(10.3,Y+.24,0,.95,'glassp',14,half=True,sy=.9)
    for x,z,s in ((10.1,-.35,.35),(10.5,.3,.4),(10.2,.45,.28),(10.6,-.4,.3)): k.ball(x,Y+.45,z,s,'leaf',8)
    k.beam((10.3,Y+.24,-1.02),(10.3,Y+1.1,0),.04,'bronze'); k.beam((10.3,Y+.24,1.02),(10.3,Y+1.1,0),.04,'bronze')
def x_refinery(k):
    for z in (-.55,.55): k.cyl(10.15,Y+.65,z,.45,1.3,'copper',12); k.ball(10.15,Y+1.3,z,.45,'copper',12,half=True)
    k.cyl(10.85,Y+.9,0,.2,1.8,'dark',8); k.ball(10.85,Y+1.85,0,.13,'fire',6)
    k.beam((10.15,Y+1.0,.55),(10.85,Y+1.0,0),.08,'brass'); k.beam((10.15,Y+.4,-.55),(10.85,Y+.4,0),.08,'brass')
    k.box(10.95,Y+.25,.95,.4,.5,.4,'rust',.03); k.box(11.16,Y+.3,.95,.04,.18,.22,'hot',0)
def x_reactor(k):
    k.cyl(10.3,Y+.55,0,.8,1.1,'hulld',16); k.cyl(10.3,Y+.62,0,.84,.18,'hot',16); k.cyl(10.3,Y+.95,0,.84,.1,'bronze',16)
    k.cyl(10.3,Y+1.25,0,.45,.5,'steel',12); k.ball(10.3,Y+1.55,0,.3,'hotw',8)
    for i in range(4): a=math.radians(45+90*i); k.beam((10.3+math.cos(a)*.84,Y+.1,math.sin(a)*.84),(10.3+math.cos(a)*.5,Y+1.3,math.sin(a)*.5),.06,'bronze')
def x_chapel(k):
    k.box(10.2,Y+.45,0,1.3,.9,1.0,'stone',.04); k.box(10.2,Y+1.0,0,1.3,.2,1.1,'slate',.03,rz=0)
    k.box(10.2,Y+1.25,0,1.0,.3,.9,'slate',.03,taper=.2)
    k.box(10.8,Y+.85,0,.55,1.7,.55,'stone',.04); k.box(10.8,Y+1.95,0,.6,.5,.6,'slate',.03,taper=.1)
    k.ball(10.8,Y+1.4,0,.16,'brass',8); k.box(11.08,Y+.55,0,.04,.4,.2,'winh',0); k.box(10.86,Y+.5,.51,.5,.36,.04,'winh',0)
def x_archive(k):
    k.box(10.25,Y+.4,0,1.5,.8,1.9,'walld',.04); k.box(10.3,Y+1.05,0,1.2,.5,1.5,'wall',.04); k.box(10.35,Y+1.45,0,.8,.3,1.0,'slate',.03)
    for z in (-.6,-.2,.2,.6): k.box(11.01,Y+.42,z,.05,.34,.2,'winh',0)
    k.box(10.91,Y+1.05,0,.05,.22,.6,'win',0); k.beam((10.35,Y+1.6,0),(10.35,Y+2.1,0),.04,'bronze'); k.ball(10.35,Y+2.15,0,.12,'lamp',6)
def turret(k,top):
    k.cyl(10.3,Y+.3,0,.85,.6,'hulld',14); k.cyl(10.3,Y+.62,0,.95,.12,'bronze',14); k.cyl(10.3,Y+.8,0,.62,.3,'steel',12)
    for i in range(6): a=math.radians(30+60*i); k.box(10.3+math.cos(a)*.86,Y+.3,math.sin(a)*.86,.05,.2,.25,'win',0,ry=-math.degrees(a))
    top(k,10.3,Y+.95)
def g_battery(k,x,y):
    k.box(x,y+.25,0,.9,.5,.9,'gun',.06)
    for z in (-.18,.18): k.cyl(x+.35,y+.3,z,.09,1.3,'dark',8,rz=-90)
def g_lantern(k,x,y):
    k.box(x,y+.2,0,.7,.4,.7,'gun',.05); k.cyl(x+.3,y+.3,0,.1,1.0,'brass',8,rz=-90)
    for z in (-.42,.42): k.beam((x,y+.3,z),(x,y+1.0,z),.04,'bronze'); k.ball(x,y+1.08,z,.16,'leafl',8); k.ball(x,y+1.08,z,.1,'lamp',6)
def g_arc(k,x,y):
    k.cyl(x,y+.55,0,.18,1.1,'copper',10)
    for j in range(4): k.cyl(x,y+.25+j*.25,0,.38-.05*j,.08,'brass',12)
    k.ball(x,y+1.25,0,.26,'cyang',10)
def g_flak(k,x,y):
    k.box(x,y+.3,0,.8,.6,1.0,'gun',.06)
    for z in (-.3,-.1,.1,.3):
        for yy in (.18,.42): k.cyl(x+.35,y+yy,z,.06,.8,'dark',6,rz=-90)
def g_prism(k,x,y):
    k.cyl(x,y+.25,0,.3,.5,'steel',10)
    k.box(x,y+1.0,0,.4,1.1,.4,'violet',.02,taper=.15,rz=-20); k.ball(x+.25,y+1.5,0,.12,'violet',6)
def g_depth(k,x,y):
    k.ball(x,y+.35,0,.55,'gun',12); k.cyl(x+.2,y+.45,0,.3,1.0,'dark',12,rz=-55); k.cyl(x+1.0,y+1.02,0,.34,.15,'bronze',12,rz=-55)
def g_spire(k,x,y):
    k.box(x,y+.35,0,.8,.7,.8,'nhull',.05); k.cyl(x+.35,y+.45,0,.1,1.6,'nhulld',8,rz=-90); k.box(x-.1,y+1.0,0,.3,.9,.3,'nhulld',.03,taper=.1); k.ball(x-.1,y+1.5,0,.1,'nred',6)
ALL=['workshop','market','lab','greenhouse','refinery','reactor','chapel','archive','battery','lantern','arc','flak','prism','depth','spire']
def build(k,n):
    k.cell=.9; deck(k,0)
    if 'x_'+n in globals(): globals()['x_'+n](k)
    else: turret(k,globals()['g_'+n])
