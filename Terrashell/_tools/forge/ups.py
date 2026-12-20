import math
from kit import *
def A(d): return math.cos(math.radians(d)),math.sin(math.radians(d))
def up(k,lv):
    """what a bubble grows on the outside as it levels: collar, ribs and keel, dock mast, outer ring, crown"""
    r=k.rng; k.cell=1.2
    if lv>=2:
        n=36
        for i in range(n):
            a=i*10; c,s=A(a); R=9.72
            k.box(c*R,-3.9,s*R,.62,.5,1.72,'bronze' if i%3 else 'hulld',.06,ry=-a)
            if i%3==1: k.box(c*(R+.36),-3.82,s*(R+.36),.08,.18,.9,'win',0,ry=-a)
            if i%6==0: k.box(c*(R+.2),-3.5,s*(R+.2),.5,.55,.5,'hull',.08,ry=-a); k.ball(c*(R+.3),-3.1,s*(R+.3),.13,'lamp',8)
    if lv>=3:
        for i in range(8):
            a=i*45+22; c,s=A(a); P=[]
            for t in range(8): th=math.radians(-23-t*8.6); P.append((c*10.25*math.cos(th),10.25*math.sin(th),s*10.25*math.cos(th)))
            for j in range(7): k.beam(P[j],P[j+1],.42-.03*j,'hull' if j%2 else 'bronze')
        k.lathe(0,-10.9,0,[(0,-.9),(1.5,-.7),(2.3,0),(2.1,.55),(1.2,.9),(0,1.)],'hulld',20)
        for i in range(12): c,s=A(i*30); k.box(c*2.2,-10.7,s*2.2,.1,.22,.6,'win',0,ry=-i*30)
    if lv>=4:
        k.cyl(0,-16.4,0,.42,5.2,'hull',12); 
        for j in range(3):
            y=-12.9-j*1.25; a0=j*40
            for i in range(3):
                c,s=A(a0+i*120); k.beam((0,y,0),(c*2.7,y,s*2.7),.2,'bronze'); k.box(c*2.9,y,s*2.9,1.1,.7,1.7,r.choice(['rust','teal','cream','hull']),.07,ry=-(a0+i*120)); k.box(c*3.5,y,s*3.5,.06,.16,.8,'win',0,ry=-(a0+i*120))
        k.ball(0,-16.7,0,.34,'redg',10)
    if lv>=5:
        for i in range(48):
            a=i*7.5; c,s=A(a); R=12.3; k.box(c*R,-6.6,s*R,1.05,.42,1.64,'hull' if i%4 else 'bronze',.05,ry=-a)
            if i%2: k.box(c*(R+.56),-6.55,s*(R+.56),.06,.16,.8,'win',0,ry=-a)
            if i%4==0: h=r.uniform(.5,1.3); k.box(c*R,-6.4+h/2,s*R,.75,h,.95,r.choice(['hulld','wall','walld','rust']),.05,ry=-a); k.box(c*(R+.4),-6.4+h*.55,s*(R+.4),.05,.2,.5,'win',0,ry=-a)
            if i%8==2: k.beam((c*R,-6.3,s*R),(c*R,-4.6,s*R),.07,'bronze'); k.ball(c*R,-4.5,s*R,.13,'lamp',8)
        for i in range(8): a=i*45+22; c,s=A(a); k.beam((c*8.2,-6.4,s*8.2),(c*12.,-6.6,s*12.),.26,'bronze')
    if lv>=6:
        for i in range(6):
            a=i*60; c,s=A(a); P=[]
            for t in range(6): th=math.radians(62+t*5.6); P.append((c*10.25*math.cos(th),10.25*math.sin(th),s*10.25*math.cos(th)))
            for j in range(5): k.beam(P[j],P[j+1],.24,'bronze')
        for i in range(18): a=i*20; c,s=A(a); k.box(c*4.8,9.1,s*4.8,.32,.34,1.7,'hull' if i%3 else 'bronze',.05,ry=-a); k.box(c*5.,9.1,s*5.,.06,.12,.7,'win',0,ry=-a)
        k.cyl(0,10.1,0,.5,.9,'hulld',12); k.cyl(0,11.,0,.1,2.6,'bronze',8); k.ball(0,13.7,0,.30,'lamp',12)
def jelly(k):
    """a drifter: a lit glass bell with trailing ribbons"""
    r=k.rng; k.cell=.6
    prof=[(0,2.6)]+[(3.4*math.sin(math.radians(a)),2.6*math.cos(math.radians(a))) for a in range(12,96,12)]+[(3.2,-.5),(2.7,-.35),(1.6,.3),(0,.7)]
    k.lathe(0,0,0,prof[::-1],'jelly',28,smooth=True)
    for i in range(14):
        c,s=A(i*360/14); P=[(3.42*math.sin(math.radians(a))*c,2.66*math.cos(math.radians(a)),3.42*math.sin(math.radians(a))*s) for a in range(6,100,15)]
        for j in range(len(P)-1): k.beam(P[j],P[j+1],.07,'jellyg')
        k.ball(c*3.3,-.45,s*3.3,.13,'jellyg',8)
    k.ball(0,.9,0,.95,'jellyg',14,sy=.8)
    for i in range(16):
        a=i*22.5; c,s=A(a); R=2.9 if i%2 else 1.1; L=r.uniform(6,10) if i%2 else r.uniform(9,14); p=(c*R,-.3,s*R); ph=r.uniform(0,6)
        for j in range(9): t=(j+1)/9; w=(c*R*(1-.35*t)+math.sin(ph+t*6)*.5*t,-.3-L*t,s*R*(1-.35*t)+math.cos(ph+t*5)*.5*t); k.beam(p,w,(.13 if i%2 else .2)*(1-.7*t),'jelly' if j%3 else 'jellyg'); p=w
