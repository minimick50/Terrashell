from ships2 import *
import parts
def hall(k):
    """the hangar: somewhere big, warm and slightly untidy. floor at y=0, open end at +z"""
    r=k.rng; k.cell=[1.6,4,9][k.lod]; W=24.; Z0,Z1=-42.,44.; H=25.
    # floor
    for i in range(-4,5):
        for j in range(-8,9): k.box(i*5.4,-.5,j*5.2+1,5.3,.5,5.1,('plated','asphalt','plated','hulld')[(i*3+j)%4] if abs(i)>2 else 'asphalt',.05)
    for q in (-1,1):
        k.box(q*9.6,.0,1,.28,.03,78,'yellow',0); k.box(q*10.1,.0,1,.10,.03,78,'line',0); [k.box(q*9.6,.005,-36+i*4,.9,.03,.35,'black',0,ry=q*35) for i in range(19)]; [k.box(q*9.9,.0,-34+i*8.5,.35,.10,.35,'lamp',0) for i in range(9)]
        k.box(q*1.1,.0,1,.12,.025,78,'line',0)
    for i in range(9): k.box(0,.0,-34+i*8.5,.5,.03,3.0,'line',0)
    # cradle
    for z in (-7,7):
        for q in (-1,1):
            k.box(q*4.6,0,z,2.2,.9,2.6,'hulld',.15,taper=.8); k.cyl(q*4.6,.9,z,.55,1.6,'steel',18); rod(k,[(q*4.6,2.3,z),(q*4.2,3.6,z),(q*2.8,4.2,z)],.62,'yellow',t1=.45); k.box(q*2.5,4.0,z,1.1,.36,1.8,'black',.08); k.box(q*4.6,.5,z+1.32,.8,.22,.05,'lamp',0)
    # walls: ribs, bays and lit offices
    for q in (-1,1):
        for i in range(11):
            z=Z0+4+i*8.2
            rod(k,[(q*(W-.6),0,z),(q*(W-.9),H*.55,z),(q*(W-5.5),H*.86,z),(q*(W-13),H*1.0,z),(0,H*1.04,z)],1.5,'bronze',t1=1.2); k.box(q*(W-1.2),0,z,1.8,3.2,2.0,'hulld',.15,taper=.8); k.box(q*(W-2.0),9.5,z,.5,.6,.6,'lamp',.05); k.light(q*(W-4),9.8,z,'#ffbe78',26)
            if i<10:
                zc=z+4.1; k.box(q*W,0,zc,.8,9,7.4,('walld','wall','hulld')[i%3],.1); k.box(q*W,9,zc,.8,9.5,7.4,('wall','bronze','walld')[(i+1)%3],.1); k.box(q*(W-.5),8.6,zc,1.2,.5,7.6,'hulld',.08)
                for b in range(3):
                    for c in range(2): k.box(q*(W-.45),11.4+b*2.1,zc-1.7+c*3.4,.12,1.35,2.4,r.choice(['win','win','winh','wind','dark']),.02)
                if i%3==0: # roller door with a truck bay behind
                    k.box(q*(W-.5),0,zc,.3,6.2,5.4,'black',.05); [k.box(q*(W-.35),5.9-b*.5,zc,.14,.40,5.3,'teal' if b%2 else 'hulld',.02) for b in range(5)]; k.box(q*(W-.6),6.5,zc,.4,.4,5.8,'yellow',.05)
                else: # shelves
                    for b in range(4):
                        k.box(q*(W-1.7),.4+b*1.9,zc,2.2,.14,6.2,'bronze',.02)
                        for c in range(5):
                            if r.random()<.82: a=r.uniform(.6,1.3); y=.54+b*1.9; m=r.choice(['rust','teal','cream','yellow','hull','red','copper','wblue']); (k.box(q*(W-1.7),y,zc-2.5+c*1.22,1.3,a,1.0,m,.06) if r.random()<.6 else k.cyl(q*(W-1.7),y,zc-2.5+c*1.22,.45,a,m,14))
                    [k.box(q*(W-1.7+s*1.0),0,zc+t*3.1,.16,8,.16,'steel',.02) for s in (-1,1) for t in (-1,1)]
        # catwalk
        k.box(q*(W-3.6),9.0,1,2.6,.22,84,'plated',.03); parts.railing(k,[(q*(W-4.8),9.22,Z0+2),(q*(W-4.8),9.22,Z1-2)],h=1.1,m='yellow'); [k.beam((q*(W-4.6),9.0,z),(q*(W-1.0),5.6,z),.28,'bronze') for z in np.arange(Z0+6,Z1,8.2)]
        for i in range(8): z=-34+i*10; k.box(q*(W-3.0),9.22,z,1.2,r.uniform(.8,1.6),1.6,r.choice(['hull','teal','rust']),.08)
        k.tube([(q*(W-2.2),19.2,Z0+1),(q*(W-2.2),19.2,Z1-3)],.42,'copper',10); k.tube([(q*(W-3.4),20.6,Z0+1),(q*(W-3.4),20.6,Z1-3)],.26,'brass',8)
    # roof
    for i in range(10): z=Z0+8.1+i*8.2; [k.box(q*9.4,H*.955,z,12.5,.4,7.3,'walld',.05,rz=-q*9) for q in (-1,1)]; k.box(0,H*1.0,z,6.0,.3,5.6,'black',.05); k.box(0,H*.985,z,4.6,.12,3.8,'winh',0); k.light(0,H*.9,z,'#ffd9a0',70)
    # two travelling cranes
    for z,x in ((-19,-5),(20,6)):
        k.box(0,20.6,z,40,1.1,1.5,'yellow',.12); k.box(0,20.4,z,40,.25,2.1,'hulld',.04); [k.box(-18+i*3.6,20.8,z+.78,1.6,.5,.05,'black',0,rz=35) for i in range(11)]; k.box(x,18.9,z,3.0,1.7,2.6,'hulld',.15); k.box(x,19.4,z+1.32,1.8,.6,.05,'winh',0); [k.beam((x+s*.7,18.9,z),(x+s*.3,13.4,z),.09,'black') for s in (-1,1)]; k.box(x,12.4,z,1.5,1.0,.8,'yellow',.1); k.lathe(x,11.5,z,[(.5,-.1),(.66,0),(.5,.1),(.4,0)],'steel',18,rx=90)
    # far wall with the control room
    k.box(0,0,Z0,48,H*1.02,1.6,'walld',.2); k.box(0,11,Z0+2.4,22,5.6,4.2,'hull',.3); k.box(0,12.2,Z0+4.55,20,3.0,.12,'win',.02); [k.box(-9+i*3.0,12.1,Z0+4.65,.22,3.2,.16,'bronze',.02) for i in range(7)]; k.box(0,17.2,Z0+1.4,14,2.4,.5,'black',.08); [k.box(-5.4+i*1.2,17.7,Z0+1.7,.8,1.4,.08,r.choice(['lamp','fire','lamp','dark']),0) for i in range(10)]
    for q in (-1,1): k.box(q*15,0,Z0+1.4,6.5,9,.6,'hulld',.12); [k.box(q*15,1+b*1.5,Z0+1.75,5.8,.2,.12,'yellow',.02) for b in range(5)]; k.light(q*13,8,Z0+7,'#ffb060',60)
    # the open end: a heavy frame and a threshold of light
    for q in (-1,1): k.box(q*22.5,0,Z1-1,5,H*1.02,3.0,'hulld',.3); k.box(q*19.9,0,Z1-.6,.25,H*.86,1.2,'cyang',.02); [k.box(q*20.2,1.2+i*3.2,Z1-2.6,.5,1.0,.14,'fire',0) for i in range(7)]
    k.box(0,H*.90,Z1-1,46,4,3.0,'hulld',.3); k.box(0,H*.885,Z1-.6,39.5,.25,1.2,'cyang',.02); k.box(0,-.2,Z1-.6,40,.24,1.2,'cyang',0)
    # clutter with a purpose
    for i in range(15):
        q=-1 if i%2 else 1; x,z=q*r.uniform(11.5,16.5),-35+i*5.0; t=i%5
        if t==0: k.box(x,0,z,2.6,1.1,1.5,'hulld',.08); k.box(x,1.1,z,2.7,.12,1.6,'steel',.02); [k.box(x-1+j*.5,1.22,z+r.uniform(-.4,.4),.3,r.uniform(.15,.4),.3,r.choice(['red','brass','teal','steel']),.03) for j in range(5)]; k.box(x,2.0,z-.7,2.2,.9,.08,'cyang',.02)
        elif t==1: [k.cyl(x+math.cos(j*1.26)*.9,0,z+math.sin(j*1.26)*.9,.5,1.5,r.choice(['red','yellow','teal','rust']),16) for j in range(5)]
        elif t==2: [k.box(x+(j%2)*1.3-.6,(j//2)*1.05,z+r.uniform(-.1,.1),1.2,1.0,1.3,r.choice(['rust','cream','hull','teal']),.06) for j in range(5)]
        elif t==3: nacelle(k,x,1.5,z,.95,3.6,0,'hullg',2); [k.box(x,0,z+s*1.1,1.8,.7,.4,'yellow',.06) for s in (-1,1)]
        else: k.box(x,0,z,1.7,.25,1.7,'yellow',.04); [k.beam((x+s*.75,.2,z+s2*.75),(x+s*.6,4.6,z+s2*.6),.13,'steel') for s in (-1,1) for s2 in (-1,1)]; k.box(x,4.6,z,1.6,.14,1.6,'plated',.02); parts.railing(k,[(x-.8,4.74,z-.8),(x+.8,4.74,z-.8),(x+.8,4.74,z+.8)],h=.9,m='yellow')
    # plinths for spare parts: the game stands your real spares on these
    P=[]
    for q in (-1,1):
        for i in range(8): z=-25+i*6.6; k.cyl(q*7.6,0,z,1.15,.5,'hulld',26); k.lathe(q*7.6,.5,z,[(1.0,0),(1.12,.02),(1.12,.10),(1.0,.12)],'brass',28); k.cyl(q*7.6,.5,z,.95,.05,'dark',24,b=0); k.lathe(q*7.6,.55,z,[(.74,0),(.80,.01),(.80,.02),(.74,.03)],'cyang',30); P.append((q*7.6,.62,z))
    hard(k,'plinth',P); [k.light(0,10,z,'#ffe2b8',230) for z in (-24,-8,8,24)]; k.light(0,10,38,'#bfe0ff',200)
