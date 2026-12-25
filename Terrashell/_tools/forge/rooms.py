"""the rooms inside a city's buildings. people are 1.75 tall here; floor at y=0; the camera lives inside.
every room has: a 'walk' path (an aisle people stroll along, in order), 'cam' keyframes (position, look, position, look...)
and 'glow' points that flicker in the game."""
from ships2 import *
import parts, math, dress
mat('greenl','#2f7a4a',0,.3,.16,0); mat('glow','#ffc56e',0,.6,1.7,0); mat('board','#1c2824',0,.9,0,0); mat('oil','#120e0c',.0,.62,0,0); mat('plank','#8f683d',0,.8,0,3); mat('tin','#b9b2a2',.75,.32,0,3); mat('hotm','#ff5a18',0,.5,1.15,0); mat('ember','#c23a10',0,.7,.62,0); mat('emberd','#6e1d0c',0,.8,.30,0); mat('moon','#ffd890',0,.7,.62,0); mat('moond','#d9a65c',0,.8,.34,0); mat('brick','#6b3a28',0,.9,0,3); mat('brickd','#4a2a20',0,.9,0,3)
W=12.; Z0,Z1=-15.,15.; H=8.5
def frame(k,floor=('plated','asphalt'),wall=('wall','walld'),trim='bronze',win='win',roof='walld',lamp='#ffd9a0',lp=9.,ribs=True,windows=True,glassroof=False,hole=None,door=None,dark=()):
    """the shell: a long hall with ribs, high windows and lamps"""
    r=k.rng; k.cell=[1.2,3,8][k.lod]
    # something under the floor, or the cracks between the tiles let the stars in
    for x0,x1,z0,z1 in ([(-12,12,-15,15)] if hole is None else [(-12,12,-15,hole[2]),(-12,12,hole[3],15),(-12,hole[0],hole[2],hole[3]),(hole[1],12,hole[2],hole[3])]): k.box((x0+x1)/2,-.13,(z0+z1)/2,x1-x0,.05,z1-z0,'dark',0)
    for i in range(-5,5):
        for j in range(-6,6):
            x0,x1,z0,z1=i*2.4+.02,i*2.4+2.38,j*2.5+.02,j*2.5+2.48; m=floor[(i*3+j)%len(floor)]
            if hole is None or x1<=hole[0] or x0>=hole[1] or z1<=hole[2] or z0>=hole[3]: k.box((x0+x1)/2,-.4,(z0+z1)/2,x1-x0,.4,z1-z0,m,.03); continue
            # cut round whatever is sunk into the floor
            for a0,a1,b0,b1 in ((x0,min(x1,hole[0]),z0,z1),(max(x0,hole[1]),x1,z0,z1),(max(x0,hole[0]),min(x1,hole[1]),z0,min(z1,hole[2])),(max(x0,hole[0]),min(x1,hole[1]),max(z0,hole[3]),z1)):
                if a1-a0>.04 and b1-b0>.04: k.box((a0+a1)/2,-.4,(b0+b1)/2,a1-a0,.4,b1-b0,m,.02)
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
            if (q,i) not in dark: k.box(q*(W-.55),2.7,zc,.4,.22,.4,'lamp',.03); k.light(q*(W-1.6),3.0,zc,lamp,lp*.5)
    # the ends: a big doorway at the near end, a solid wall at the far end
    k.box(0,0,Z0,2*W+1,H+1.75,.8,wall[1],.1)
    for q in (-1,1): k.box(q*8.15,0,Z1,8.7,H+1,.8,wall[1],.1)
    k.box(0,4.6,Z1,7.5,H-3.6,.8,wall[0],.1); k.box(0,4.4,Z1-.3,7.8,.35,1.0,trim,.04)
    for q in (-1,1): k.box(q*3.9,0,Z1-.3,.6,4.6,1.0,trim,.05)
    doors(k,door or ('wood' if 'wood' in (roof,*wall) or trim in ('brass','copper') else 'hulld'),trim,lamp)
    # roof
    for i in range(9):
        z=Z0+1.5+i*3.5
        if glassroof:
            for q in (-1,1): k.box(q*W*.5,H+.3,z+1.75,W,.08,3.3,'glassp',0,rz=-q*12)
        else:
            for q in (-1,1): k.box(q*W*.52,H+.25,z+1.75,W*1.04,.3,3.2,roof,.04,rz=-q*8)
        if i<8: k.box(0,H+.05,z+1.75,.5,.12,1.0,'winh',.02); k.light(0,H-.6,z+1.75,lamp,lp)
def doors(k,m,trim,lamp):
    """a pair of tall doors, panelled, with a round light in each and long handles"""
    z=Z1-.20; f=z-.10; inn='tan' if m=='wood' else 'plated'
    for q in (-1,1):
        x=q*1.80; k.box(x,.03,z,3.54,4.36,.18,m,.03)
        for y,h in ((.30,1.25),(1.75,.42)): 
            for e in (-1,1): k.box(x+e*.82,y,f,1.40,h,.06,inn,.03); k.box(x+e*.82,y+.10,f-.035,1.16,h-.20,.05,m,.03)
        for e in (-1,1): k.box(x+e*1.36,2.40,f,.34,1.60,.06,inn,.03)
        k.box(x,.03,f-.02,3.5,.20,.05,trim,.01)
        with k.at(x,3.20,f-.02,0,rx=90): k.lathe(0,-.05,0,[(.66,0),(.86,0),(.86,.10),(.80,.14),(.70,.14),(.66,.10)],trim,40); k.lathe(0,-.03,0,[(0,0),(.68,0),(.68,.05),(0,.05)],'winh',36)
        for a in range(8): t=a*math.pi/4+.39; k.ball(x+math.cos(t)*.77,3.20+math.sin(t)*.77,f-.10,.035,'steel',6)
        for t in (0,math.pi/2): k.box(x+(0 if t else 0),3.20-(.66 if t else .02),f-.09,.04 if t else 1.32,1.32 if t else .04,.03,trim,0)
        k.box(q*.09,.03,f-.02,.10,4.30,.05,trim,.01); hx=q*.42; rod(k,[(hx,1.05,f-.02),(hx,1.12,f-.17),(hx,1.55,f-.20),(hx,1.98,f-.17),(hx,2.05,f-.02)],.035,trim)
        for y in (.55,2.15,3.95): k.box(q*3.42,y,f-.01,.24,.16,.07,trim,.02)
    k.box(0,4.86,Z1-.52,.9,.26,.22,'lamp',.04); k.light(0,4.1,Z1-1.9,lamp,3.2)
def walkpath(k,pts): hard(k,'walk',[(x,.02,z) for x,z in pts])
def cams(k,L): hard(k,'cam',[p for q in L for p in q])
def glows(k,L): hard(k,'glow',L)
def S(k,x,z,sc=2.5,ry=0): return k.at(x,0,z,ry,sc=sc)
# ---------------------------------------------------------------- workshop: benches, lathes, a mech in for repairs
def engine(k,x,y,z,r2):
    """a ship's engine with half its cowl off: intake, fan, casing in rings, burners round the middle, and the cone at the back. it points forward, at the door"""
    with k.at(x,y,z,0,rx=90):
        # lathes stand on end, so here +y is towards the door
        k.lathe(0,1.70,0,[(1.12,0),(1.30,.10),(1.44,.36),(1.42,.62),(1.30,.74),(1.20,.66),(1.14,.30)],'brass',72,smooth=True)
        k.lathe(0,.35,0,[(1.16,0),(1.26,.0),(1.26,.10),(1.20,.14),(1.20,1.30),(1.26,1.34),(1.26,1.44),(1.12,1.44)],'hull',72); rivets(k,0,.40,0,1.265,44,'steel',.028); rivets(k,0,1.74,0,1.265,44,'steel',.028)
        k.lathe(0,1.66,0,[(.34,0),(.335,.10),(.29,.30),(.20,.50),(.10,.64),(0,.70)],'tin',40,smooth=True); [k.lathe(0,1.66,0,[(R_,y_),(R_+.012,y_+.012),(R_-.006,y_+.05)],'brass',40) for R_,y_ in ((.325,.13),(.245,.40))]
        for i in range(22):
            a=i*2*math.pi/22; c,s_=math.cos(a),math.sin(a); P=[];
            for q,(R_,tw,w) in enumerate(((.30,.15,.12),(.62,.55,.17),(.92,.85,.20),(1.13,1.0,.20))):
                for e in (-1,1): t=np.array([-s_,0,c])*math.cos(tw)*w*e*.55+np.array([0,1,0])*math.sin(tw)*w*e*.8; P.append(np.array([c*R_,1.72,s_*R_])+t)
            P=np.array(P); F=[]
            for q in range(3): b=q*2; F+=[(b,b+2,b+3),(b,b+3,b+1)]
            n=np.cross(P[2]-P[0],P[1]-P[0]); n/=np.linalg.norm(n); n*=np.sign(n[1]) or 1; F2=[(a_,c_,b_) for a_,b_,c_ in F]; ok=np.dot(np.cross(P[F[0][1]]-P[F[0][0]],P[F[0][2]]-P[F[0][0]]),n)>0
            k.add(np.concatenate([P,P]),np.concatenate([np.tile(n,(8,1)),np.tile(-n,(8,1))]),np.array((F if ok else F2)+[(a_+8,b_+8,c_+8) for a_,b_,c_ in (F2 if ok else F)]),'tin')
        # the bare middle: a drum, eight burners, and pipes to each
        k.lathe(0,-1.55,0,[(0,0),(.66,0),(.72,.10),(.72,1.86),(.78,1.90),(1.16,1.92),(0,1.92)],'gun',56); [k.lathe(0,y,0,[(.72,0),(.80,.02),(.80,.10),(.72,.12)],'brass',56) for y in (-1.45,-.75,-.05)]
        for i in range(8):
            a=i*math.pi/4+.2; c,s_=math.cos(a)*.98,math.sin(a)*.98; k.lathe(c,-1.35,s_,[(0,0),(.10,.02),(.19,.16),(.20,.95),(.15,1.28),(.09,1.42),(.09,1.62),(0,1.62)],'copper',22,smooth=True); [k.lathe(c,y,s_,[(.20,0),(.225,.01),(.225,.05),(.20,.06)],'steel',22) for y in (-1.10,-.60)]
            k.tube([(c*1.18,-.35,s_*1.18),(c*1.34,-.35,s_*1.34),(c*1.34,.25,s_*1.34),(c*1.20,.40,s_*1.20)],.035,'brass',8,flange=False)
        for y,m in ((-.98,'copper'),(-.86,'brass'),(-.42,'copper')): tor(k,0,y,0,1.225,.032,m,72,8)
        k.lathe(0,-2.75,0,[(.50,0),(.56,-.02),(.98,.62),(1.10,1.15),(1.16,1.22),(1.16,1.32),(1.04,1.32),(.90,.66),(.46,.04)],'rust',64); k.lathe(0,-2.6,0,[(0,0),(.10,.1),(.34,.75),(.40,1.1),(0,1.1)],'steel',32,smooth=True); [k.lathe(0,-2.75+y,0,[(R_,0),(R_+.05,.01),(R_+.05,.06),(R_,.07)],'gun',64) for y,R_ in ((.28,.75),(.62,.985),(1.0,1.075))]
def pegs(k,x,y,z,w,h,q,r):
    """a board of tools on the wall, each on its own nail"""
    with k.at(x,y,z,-q*90):
        k.box(0,0,0,w,h,.06,'tan',.02); [k.box(0,yy,.02,w+.10,.07,.09,'wood',.01) for yy in (-.04,h-.02)]; n=int(w/.24)
        for row in range(2):
            for i in range(n):
                xx=-w/2+.18+i*.24; yy=h*(.93-.48*row)-r.uniform(0,.05); l=r.uniform(.30,.56)*min(1,h/1.6); t=r.randint(0,4); m=r.choice(['steel','tin','gun'])
                if t==0: k.box(xx,yy-l,.05,.034,l-.05,.018,m,.004); [k.box(xx+e*.030,yy-.09,.05,.030,.09,.020,m,.004) for e in (-1,1)]; tor(k,xx,yy-l-.02,.055,.030,.012,m,14,6,rx=90)
                elif t==1: k.beam((xx,yy-l,.06),(xx,yy-.05,.06),.032,'wood'); k.box(xx,yy-.09,.06,.15,.075,.065,'gun',.01)
                elif t==2: k.beam((xx,yy-l*.45,.055),(xx,yy-.02,.055),.040,'clothr'); k.beam((xx,yy-l,.055),(xx,yy-l*.45,.055),.014,'steel')
                elif t==3: [k.beam((xx+e*.035,yy-l,.055),(xx-e*.012,yy-.12,.055),.022,'clothr' if r.random()<.5 else 'gun') for e in (-1,1)]; k.box(xx,yy-.12,.055,.05,.10,.022,'steel',.01)
                else: k.box(xx,yy-l*.9,.05,.10,l*.9-.10,.008,'tin',0); k.box(xx,yy-.11,.055,.12,.11,.028,'wood',.02)
def workshop(k):
    frame(k,('plated','asphalt','plated','hulld'),lamp='#ffdcae',lp=11.)
    r=k.rng; r2=random.Random(41); EX,EZ=1.9,-1.2
    # benches: thick tops on legs, drawers under, a vice at the end, tools and work on top, and a board of tools behind
    for q in (-1,1):
        for i in range(4):
            x=q*6.9; z=-10+i*5.2
            if q>0 and i==1: continue
            k.box(x,.86,z,1.7,.13,3.7,'plank',.03); k.box(x,.80,z,1.5,.07,3.5,'wood',.01); [k.box(x+e*.68,0,z+t*1.62,.16,.80,.16,'wood',.02) for e in (-1,1) for t in (-1,1)]; k.box(x,.16,z,1.4,.05,3.3,'wood',.01)
            for j in range(2): zz=z-1.0+j*.72; k.box(x,.24,zz,1.35,.56,.68,'gun',.02); [(k.box(x-q*.69,.27+t*.18,zz,.025,.155,.62,'rust',.008),k.box(x-q*.715,.335+t*.18,zz,.02,.025,.20,'brass',0)) for t in range(3)]
            for j in range(4): k.lathe(x+q*r2.uniform(-.3,.4),.21,z+.55+j*.32,[(0,0),(.11,0),(.11,.20),(.09,.24),(.04,.26),(.04,.30),(0,.30)],r2.choice(['copper','clothr','leafd','tin']),14)
            with k.at(x,0,z,90): dress.tools(k,1.0,3.3,1.5,i*2+(q>0)+3)
            k.box(x-q*.72,.99,z+1.55,.26,.14,.20,'gun',.02); [k.box(x-q*.72+e*.075,1.10,z+1.55,.045,.12,.24,'steel',.008) for e in (-1,1)]; k.beam((x-q*1.02,1.09,z+1.55),(x-q*.70,1.09,z+1.55),.035,'steel'); k.beam((x-q*1.02,.98,z+1.55),(x-q*1.02,1.20,z+1.55),.018,'steel')
            pegs(k,q*(W-.42),1.35,z,3.3,1.55,q,r2)
            for o in (-1.0,1.0): pendant(k,x-q*.1,3.15,z+o,H-.4,3.8)
        for i in range(3):
            # shelves between, full of parts
            z=-12.6+i*5.2+5.2*(q>0)*0; x=q*(W-.95)
            [k.box(x+e*.40,0,z+t*.62,.06,3.1,.06,'gun',0) for e in (-1,1) for t in (-1,1)]
            for b in range(4):
                y=.22+b*.78; k.box(x,y,z,.88,.05,1.32,'plated',.01)
                for j in range(4):
                    zz=z-.48+j*.32; t=r2.random(); xx=x-q*r2.uniform(.0,.2)
                    if t<.35: k.box(xx,y+.05,zz,.44,r2.uniform(.18,.34),.26,r2.choice(['wood','rust','leafd','slate','tan']),.015)
                    elif t<.65: rr=r2.uniform(.09,.14); k.lathe(xx,y+.05,zz,[(0,0),(rr,0),(rr,.22),(rr*.85,.25),(0,.25)],r2.choice(['copper','tin','brass','clothr']),16)
                    else: rr=r2.uniform(.12,.16); [k.lathe(xx,y+.06+t_*.07,zz,[(rr*.35,0),(rr,0),(rr,.055),(rr*.35,.055)],r2.choice(['steel','bronze','gun']),20) for t_ in range(r2.randint(1,3))]
    # the engine in its cradle under a yellow gantry, its cowl swung off it on chains
    k.box(EX,0,EZ,5.0,.16,6.6,'gun',.03); 
    for z in np.linspace(EZ-3.1,EZ+3.1,16): [k.box(EX+e*2.36,.16,z,.20,.012,.24,'yellow' if int(round((z+20)/.413))%2 else 'black',0) for e in (-1,1)]
    for z in (EZ-1.0,EZ+1.05):
        for e in (-1,1): k.beam((EX+e*1.75,.16,z),(EX+e*.92,1.30,z),.20,'yellow'); k.box(EX+e*1.75,.16,z,.44,.12,.50,'gun',.02)
        k.box(EX,.50,z,2.7,.18,.22,'yellow',.02); A=np.linspace(math.pi*1.14,math.pi*1.86,9); [k.beam((EX+math.cos(a)*1.36,2.42+math.sin(a)*1.36,z),(EX+math.cos(b)*1.36,2.42+math.sin(b)*1.36,z),.15,'yellow') for a,b in zip(A,A[1:])]
    engine(k,EX,2.42,EZ,r2); k.light(EX-2.2,3.0,EZ+2.6,'#ffe2b8',5.); k.light(EX,3.2,EZ+4.2,'#ffe2b8',4.); k.light(EX+.6,3.0,EZ-5.0,'#ffdcae',5.); k.light(EX-2.4,2.2,EZ-3.6,'#ffdcae',3.)
    for e in (-1,1):
        for z in (EZ-3.0,EZ+3.0): k.box(EX+e*3.0,0,z,.28,5.3,.28,'yellow',.03); k.box(EX+e*3.0,0,z,.6,.10,.6,'gun',.02); k.beam((EX+e*3.0,4.3,z),(EX+e*2.1,5.3,z),.16,'yellow')
        k.box(EX+e*3.0,5.25,EZ,.30,.36,6.5,'yellow',.03)
    k.box(EX,5.55,EZ-.5,6.4,.42,.36,'yellow',.03); k.box(EX-.6,5.95,EZ-.5,.9,.36,.75,'rust',.04)
    for e in (-1,1):
        k.beam((EX-.6,5.5,EZ-.5),(EX-.6+e*.05,4.95,EZ-.5+e*1.0),.030,'steel'); 
    k.box(EX-.6,5.05,EZ-.5,.30,.32,.22,'yellow',.03)
    A=np.linspace(math.pi*.20,math.pi*.80,15)
    for a,b in zip(A,A[1:]): 
        p=[(EX-.05+math.cos(t)*1.42,3.02+math.sin(t)*1.42,zz) for t,zz in ((a,EZ-1.55),(b,EZ-1.55),(b,EZ+.35),(a,EZ+.35))]; n=np.array([math.cos((a+b)/2),math.sin((a+b)/2),0]); f=np.array([(0,1,2),(0,2,3)]); P=np.array(p); ok=np.dot(np.cross(P[1]-P[0],P[2]-P[0]),n)>0; g=f if ok else f[:,::-1]
        k.add(P,np.tile(n,(4,1)),g,'hull'); k.add(P*np.array([1,1,1])-n*.05,np.tile(-n,(4,1)),g[:,::-1],'rockd')
    for z in (EZ-1.55,EZ+.35): [k.beam((EX-.05+math.cos(a)*1.42,3.02+math.sin(a)*1.42,z),(EX-.05+math.cos(b)*1.42,3.02+math.sin(b)*1.42,z),.07,'brass') for a,b in zip(A,A[1:])]; k.beam((EX-.6,5.0,EZ-.5),(EX-.05+math.cos(A[4])*1.42,3.02+math.sin(A[4])*1.42,z),.018,'dark'); k.beam((EX-.6,5.0,EZ-.5),(EX-.05+math.cos(A[10])*1.42,3.02+math.sin(A[10])*1.42,z),.018,'dark')
    # a mech in for repairs, on a turntable with a scaffold round it and one arm on the floor
    MX_,MZ=-3.6,-11.2
    k.lathe(MX_,0,MZ,[(0,0),(2.0,0),(2.0,.16),(1.86,.24),(0,.24)],'gun',56); rivets(k,MX_,.21,MZ,1.92,28,'brass',.035); mech(k,MX_,.24,MZ,16,0,2.35)
    for e in (-1,1):
        for zz in (-1.2,1.2): k.box(MX_+e*2.35,0,MZ+zz,.09,4.6,.09,'yellow',.01)
        for y in (1.9,3.7): k.box(MX_+e*2.35,y,MZ,.80,.05,2.5,'tan',.01); k.box(MX_+e*2.72,y+.95,MZ,.04,.04,2.4,'yellow',0)
        [k.box(MX_+e*2.35,.35+t*.36,MZ+1.28,.55,.035,.035,'steel',0) for t in range(12)]
    k.light(MX_+.6,4.4,MZ+2.6,'#ffe2b8',5.5); k.light(MX_-1.4,2.0,MZ+2.8,'#ffd09a',3.5)
    # the press beside it, with something still hot on the bed
    PX,PZ=4.6,-12.6
    k.box(PX,0,PZ,3.6,.5,2.4,'gun',.06); [k.lathe(PX+e*1.3,.5,PZ+t*.75,[(0,0),(.17,0),(.17,4.4),(0,4.4)],'steel',20) for e in (-1,1) for t in (-1,1)]; k.box(PX,4.7,PZ,3.5,.85,2.2,'rust',.08); k.lathe(PX,2.55,PZ,[(0,0),(.95,0),(.95,.30),(.42,.36),(.42,2.2),(0,2.2)],'steel',40); k.lathe(PX,5.55,PZ,[(0,0),(.62,0),(.62,.9),(.50,1.05),(0,1.05)],'copper',36); k.box(PX,.5,PZ,1.8,.26,1.5,'steel',.03); k.lathe(PX,.76,PZ,[(0,0),(.55,0),(.52,.10),(.20,.12),(.20,.22),(0,.22)],'hotm',32); k.light(PX,1.6,PZ+1.4,'#ff8a40',3.6); k.tube([(PX+.6,6.2,PZ),(PX+.6,7.4,PZ),(W-.8,7.4,PZ)],.10,'copper')
    # a grinding wheel throwing sparks, and a pillar drill
    GX,GZ_=6.4,-4.6
    k.box(GX,0,GZ_,.62,.86,.50,'hulld',.04); k.box(GX,.86,GZ_,.34,.26,.34,'rust',.03)
    for e in (-1,1):
        with k.at(GX+e*.36,1.06,GZ_,0,rz=90): k.lathe(0,-.06,0,[(0,0),(.23,0),(.23,.12),(0,.12)],'rock' if e<0 else 'tin',36); k.lathe(0,-.10,0,[(0,0),(.05,0),(.05,.2),(0,.2)],'steel',12)
        k.box(GX+e*.36,1.12,GZ_-.06,.17,.22,.42,'gun',.03); k.box(GX+e*.36,.93,GZ_+.28,.18,.02,.12,'steel',0)
    DX,DZ=8.4,-4.8; k.box(DX,0,DZ,.95,.10,.85,'gun',.02); k.lathe(DX,.10,DZ-.2,[(0,0),(.09,0),(.09,2.3),(0,2.3)],'steel',20); k.box(DX,1.02,DZ+.06,.62,.06,.56,'steel',.01); k.box(DX,1.95,DZ+.02,.40,.42,.80,'leafd',.06); k.box(DX,2.37,DZ-.02,.44,.13,.90,'gun',.04); k.lathe(DX,1.62,DZ-.52,[(0,0),(.17,.02),(.17,.62),(.05,.68),(0,.68)],'rust',24); [k.box(DX+math.cos(a)*.17,1.72,DZ-.52+math.sin(a)*.17,.02,.46,.02,'gun',0) for a in np.linspace(0,2*math.pi,13)[:-1]]; dial(k,DX,2.17,DZ+.425,.09,r2); k.lathe(DX,1.40,DZ+.22,[(0,0),(.012,.10),(.012,.34),(.05,.36),(.06,.56),(0,.56)],'steel',14); [k.beam((DX+.21,2.12,DZ+.18),(DX+.21+math.cos(a)*.02,2.12+math.sin(a)*.32,DZ+.18+math.cos(a)*.32),.022,'steel') for a in (.5,2.6,4.7)]
    # what's lying about: drums, a trolley of tools, wheels against a post, oil on the floor, a cable
    for x,z,m in ((-4.4,8.6,'rust'),(-4.95,9.2,'leafd'),(-4.35,9.5,'clothr'),(5.2,9.6,'slate'),(5.0,8.9,'rust')): k.lathe(x,0,z,[(0,0),(.29,0),(.30,.02)]+[p for t in (.28,.58) for p in ((.29,t),(.315,t+.02),(.315,t+.05),(.29,t+.07))]+[(.30,.86),(.29,.89),(.27,.87),(0,.87)],m,32)
    for x,z,ry in ((-2.6,3.6,25),(5.6,2.4,-15),(-1.9,-6.6,70)):
        with k.at(x,0,z,ry):
            k.box(0,.14,0,.82,.66,.50,'clothr',.03); [k.box(0,.20+t*.145,.255,.74,.125,.02,'rust',.008) for t in range(4)]; [k.box(0,.265+t*.145,.275,.40,.018,.02,'steel',0) for t in range(4)]; k.box(0,.80,0,.88,.04,.56,'gun',.01); [k.lathe(e*.34,.07,f*.18,[(0,-.03),(.07,-.03),(.07,.03),(0,.03)],'dark',14,rz=90) for e in (-1,1) for f in (-1,1)]
            [k.beam((-.34+t*.12,.86,-.12+r2.uniform(-.05,.05)),(-.30+t*.12,.86,.14),.022,r2.choice(['steel','brass','clothr'])) for t in range(6)]; k.box(.24,.84,-.05,.16,.13,.20,'tan',.02)
    for x,z,R_ in ((-1.0,4.6,.75),(2.6,4.9,.5),(EX+.4,EZ+2.4,.62)):
        P=[(x,.017 if z>EZ+3.4 else .172,z)]+[(x+math.cos(a)*R_*r2.uniform(.6,1.1),.017 if z>EZ+3.4 else .172,z+math.sin(a)*R_*.7*r2.uniform(.6,1.1)) for a in np.linspace(0,2*math.pi,19)[:-1]]; k.add(np.array(P),np.tile([0,1.,0],(19,1)),np.array([(0,1+(i+1)%18,1+i) for i in range(18)]),'oil')
    rod(k,[(-6.2,.03,.6),(-4.6,.03,1.5),(-3.6,.03,.6),(-2.2,.03,1.2),(-.8,.03,.4),(EX-2.5,.03,EZ+1.6)],.026,'clothr')
    for i in range(4): k.lathe(-5.2+i*.22,.42,-7.6-i*.02,[(.20,-.09),(.42,-.09),(.42,.09),(.20,.09),(.20,-.09)],'dark',36,rz=78); k.lathe(-5.2+i*.22,.42,-7.6-i*.02,[(0,-.05),(.20,-.05),(.20,.05),(0,.05)],'steel',24,rz=78)
    # an overhead crane rail down the middle
    for q in (-1,1): k.box(q*2.6-1.5,H-1.0,0,.26,.40,28,'gun',.03)
    k.box(-1.5,H-1.25,4.5,5.6,.5,.7,'yellow',.05); k.box(-1.5,H-2.9,4.5,.05,1.7,.05,'dark',0); k.box(-1.5,H-3.2,4.5,.36,.34,.28,'yellow',.03); rod(k,[(-1.5,H-3.2,4.5),(-1.5,H-3.40,4.5),(-1.37,H-3.54,4.5),(-1.5,H-3.68,4.5),(-1.65,H-3.56,4.5)],.04,'steel')
    walkpath(k,[(-3.4,13),(-3.6,6.4),(-3.7,1.4),(-3.6,-3.4),(-3.4,-7.6),(-.9,-8.6),(1.6,-9.4),(4.4,-9.4),(5.6,-7.2),(5.4,-2.0),(5.4,3.4),(4.0,6.6),(2.6,12),(0,8.4),(-2.0,7.4)])
    cams(k,[[(-2.6,2.5,8.2),(1.9,2.0,-2.6)],[(-3.2,2.2,-3.2),(-3.6,2.4,-11.2)],[(3.0,2.5,5.2),(6.6,1.2,-4.6)],[(-3.4,1.9,6),(-7.2,1.2,.2)],[(-1.6,2.6,-6.0),(4.4,1.8,-12.2)]])
    glows(k,[(PX,1.2,PZ+.9)]); hard(k,'spark',[(GX-.36,1.0,GZ_+.24)])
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
    k.lathe(0,0,0,[(0,0),(3.12,0),(3.12,.10),(3.0,.16),(3.0,.46),(3.06,.50),(3.06,.585),(2.68,.585),(2.68,.08),(0,.08)],'stone',64); k.lathe(0,.58,0,[(2.70,0),(3.04,0),(3.04,.02),(2.70,.02)],'brass',64)
    ring_tiles(k,0,.095,0,2.62); r9=random.Random(12)
    for i in range(70): a=r9.uniform(0,6.28); q=2.45*math.sqrt(r9.random()); k.lathe(math.cos(a)*q,.115,math.sin(a)*q,[(0,0),(.035,0),(.035,.008),(0,.008)],r9.choice(['brass','copper','brass','steel']),10,rx=r9.uniform(-14,14))
    k.lathe(0,.08,0,[(.62,0),(.62,.16),(.44,.26),(.33,.42),(.27,.9),(.25,1.5),(.30,1.75),(.46,1.95),(.40,2.10),(.20,2.2)],'stone',32,smooth=True)
    for i in range(6): a=i*math.pi/3; rod(k,[(math.cos(a)*.30,1.62,math.sin(a)*.30),(math.cos(a)*.62,1.86,math.sin(a)*.62),(math.cos(a)*.92,2.26,math.sin(a)*.92)],.045,'copper',t1=.03)
    k.lathe(0,2.22,0,[(0,0),(.5,.02),(.95,.14),(1.24,.34),(1.30,.44),(1.22,.44),(1.14,.34),(.85,.18),(0,.12)],'brass',56,smooth=True)
    k.lathe(0,2.3,0,[(0,0),(.16,.05),(.10,.30),(.07,.62),(.13,.70),(.05,.78),(0,.80)],'copper',20,smooth=True)
    hard(k,'water',[(0,.46,0),(2.67,0,0),(0,2.60,0),(1.17,0,0)]); hard(k,'veil',[(0,2.665,0),(1.27,2.20,.42)])
    k.box(0,4.2,-14,6,1.6,.3,'clothr',.02); k.box(0,4.1,-14,6.4,.15,.4,'brass',.01)
    for q in (-1,1):
        for i in range(4): k.box(q*(W-.8),5.2,-10+i*6.5,.1,2.6,1.4,cl[i%len(cl)],0)
    walkpath(k,[(-3.4,13),(-3.6,6),(-3.6,-1),(-3.6,-8),(-2,-12.5),(2,-12.5),(3.6,-8),(3.6,-1),(3.6,6),(3.4,13),(0,8),(-3.2,3.5)])
    cams(k,[[(3.6,2.0,-9),(-2,2.5,-13)],[(3.6,1.7,5),(6.6,1.5,0)],[(0,2.6,13.5),(0,2.0,0)],[(-3.6,1.8,6),(0,1.6,-1)],[(-3.6,3.5,-8),(3,1.5,3)]])
    glows(k,[(0,6.0,-12),(0,6.0,-7.2),(0,6.0,-2.4),(0,6.0,2.4),(0,6.0,7.2)])
# ---------------------------------------------------------------- laboratory: benches of instruments, tanks, a telescope
FONT={'0':[(0,0,1,0,1,2,0,2,0,0)],'1':[(.2,1.6,.6,2,.6,0)],'2':[(0,2,1,2,1,1,0,1,0,0,1,0)],'3':[(0,2,1,2,1,0,0,0),(0,1,1,1)],'4':[(0,2,0,1,1,1),(1,2,1,0)],'5':[(1,2,0,2,0,1,1,1,1,0,0,0)],'6':[(1,2,0,2,0,0,1,0,1,1,0,1)],'7':[(0,2,1,2,.4,0)],'8':[(0,0,1,0,1,2,0,2,0,0),(0,1,1,1)],'9':[(1,1,0,1,0,2,1,2,1,0)],
 '=':[(0,.7,1,.7),(0,1.3,1,1.3)],'+':[(0,1,1,1),(.5,.5,.5,1.5)],'-':[(0,1,1,1)],'?':[(0,1.6,.1,2,1,2,1,1.2,.5,.9,.5,.5),(.5,.1,.5,0)],'.':[(.4,0,.5,.1)],'/':[(0,0,1,2)],'!':[(.5,2,.5,.6),(.5,.1,.5,0)],
 'A':[(0,0,.5,2,1,0),(.25,.8,.75,.8)],'B':[(0,0,0,2,.8,1.8,.8,1.1,0,1,1,.8,1,.1,0,0)],'C':[(1,1.8,.6,2,0,1.5,0,.5,.6,0,1,.2)],'D':[(0,0,0,2,.7,1.8,1,1,.7,.2,0,0)],'E':[(1,2,0,2,0,0,1,0),(0,1,.7,1)],'F':[(1,2,0,2,0,0),(0,1,.7,1)],'G':[(1,1.7,.5,2,0,1.4,0,.5,.6,0,1,.4,1,.9,.6,.9)],'H':[(0,0,0,2),(1,0,1,2),(0,1,1,1)],'I':[(.5,0,.5,2)],'K':[(0,0,0,2),(1,2,0,1,1,0)],'L':[(0,2,0,0,1,0)],'M':[(0,0,0,2,.5,1,1,2,1,0)],'N':[(0,0,0,2,1,0,1,2)],'O':[(.5,0,0,.6,0,1.4,.5,2,1,1.4,1,.6,.5,0)],'P':[(0,0,0,2,1,1.8,1,1.1,0,1)],'R':[(0,0,0,2,1,1.8,1,1.1,0,1,1,0)],'S':[(1,1.8,.4,2,0,1.5,1,.6,.6,0,0,.2)],'T':[(0,2,1,2),(.5,2,.5,0)],'U':[(0,2,0,.4,.5,0,1,.4,1,2)],'V':[(0,2,.5,0,1,2)],'W':[(0,2,.25,0,.5,1.2,.75,0,1,2)],'X':[(0,0,1,2),(0,2,1,0)],'Y':[(0,2,.5,1,1,2),(.5,1,.5,0)]}
def chalk(k,text,x,y,z,h,r,m='cream'):
    """handwriting, a stroke at a time, on something facing forward"""
    w=h*.42
    for ch in text:
        for L in FONT.get(ch,[]):
            P=[(x+L[i]*w+r.uniform(-.006,.006),y+L[i+1]*h/2+r.uniform(-.006,.006)) for i in range(0,len(L),2)]
            for a,b in zip(P,P[1:]): k.beam((a[0],a[1],z),(b[0],b[1],z),.017,m)
        x+=w*(1.42 if ch!=' ' else 1.0)
def bones(k,x,y,z,L,r):
    """something that swam between the stars, once: skull, a long back, ribs, and a tail"""
    S=lambda t:(x+math.sin(t*3.1)*.35,y+math.sin(t*math.pi)*.55-.1*t,z+(t-.5)*L)
    rod(k,[S(t) for t in np.linspace(.12,1,14)],.09,'cream',t1=.03)
    for i in range(44):
        t=.13+i*.0195; p=S(t); w=.15*(1-.55*t); k.box(p[0],p[1]-.02,p[2],w,w*1.1,L*.0125,'cream',.02); k.beam(p,(p[0],p[1]+.42*math.sin(min(1,(t-.1)*4)*math.pi*.5)*(1-t*.7),p[2]+.10),.035,'cream')
        if t<.66:
            g=math.sin((t-.10)/.58*math.pi)**.6
            for q in (-1,1): rod(k,[(p[0]+q*.06,p[1]-.02,p[2]),(p[0]+q*.62*g,p[1]-.12*g,p[2]+.05),(p[0]+q*.78*g,p[1]-.62*g,p[2]+.14),(p[0]+q*.36*g,p[1]-1.12*g,p[2]+.24)],.034,'cream',t1=.014)
    h=S(.12); hz=h[2]
    k.lathe(h[0],h[1]-.02,hz+.05,[(0,-1.75),(.09,-1.70),(.17,-1.2),(.36,-.72),(.44,-.35),(.34,-.02),(.12,.10),(0,.10)],'cream',26,rx=90,smooth=True)
    for q in (-1,1):
        k.ball(h[0]+q*.33,h[1]+.10,hz-.42,.115,'dark',14); tor(k,h[0]+q*.35,h[1]+.10,hz-.42,.125,.03,'cream',20,6,rz=90)
        rod(k,[(h[0]+q*.30,h[1]-.30,hz-.05),(h[0]+q*.30,h[1]-.52,hz-.75),(h[0]+q*.05,h[1]-.40,hz-1.70)],.055,'cream',t1=.03); [k.lathe(h[0]+q*(.29-.14*j/8),h[1]-.49+.012*j,hz-.75-j*.105,[(.022,0),(0,.10)],'cream',6) for j in range(9)]
        f=S(.24); rod(k,[(f[0]+q*.5,f[1]-.75,f[2]),(f[0]+q*1.15,f[1]-1.0,f[2]+.35),(f[0]+q*1.75,f[1]-1.05,f[2]+1.0)],.06,'cream',t1=.02); [rod(k,[(f[0]+q*1.15,f[1]-1.0,f[2]+.35),(f[0]+q*(1.75-j*.12),f[1]-1.06,f[2]+(1.35+j*.12))],.026,'cream',t1=.01) for j in range(4)]
    e=S(1.)
    for q in (-1,1): [rod(k,[e,(e[0]+q*(.35+.14*j),e[1]+.04,e[2]+.45-.04*j),(e[0]+q*(.75+.16*j),e[1]+.02,e[2]+.95-.16*j)],.032,'cream',t1=.01) for j in range(4)]
    for t in (.10,.36,.62,.88): p=S(t); k.beam((p[0],p[1]+.1,p[2]),(p[0]+.0,H+.2,p[2]),.012,'dark')
def scope(k,x,y,z,ry,r,big,out):
    """an instrument in a wooden case with a round screen, and a row of knobs"""
    w=.62*big
    with k.at(x,y,z,ry):
        k.box(0,0,0,w,w*.92,.46*big,'wood',.03); k.box(0,.03,.235*big,w*.90,w*.84,.02,'gun',.015); k.lathe(0,w*.56,.245*big,[(w*.27,0),(w*.33,0),(w*.33,.035),(w*.27,.035)],'brass',32,rx=90)
        for i in range(4): k.lathe(-w*.30+i*w*.20,w*.13,.245*big,[(0,0),(.026*big,0),(.022*big,.035),(0,.035)],'cream',12,rx=90)
        k.box(0,w*.93,0,w*.34,.025,.05,'brass',.008); q=k.T@np.array([0,w*.56,.262*big,1]); d=k.T@np.array([0,0,1,0]); out+=[tuple(q[:3]),(w*.275,w*.275,len(out)/3),(d[0],0,d[2])]
def microscope(k,x,y,z,ry):
    with k.at(x,y,z,ry):
        k.box(0,0,0,.20,.03,.26,'gun',.01); rod(k,[(0,.03,-.09),(0,.20,-.13),(0,.36,-.08)],.022,'brass'); k.box(0,.15,.03,.16,.018,.15,'gun',.004); k.lathe(0,.19,.045,[(0,0),(.014,0),(.024,.05),(.024,.20),(.030,.21),(.030,.30),(.020,.31),(0,.31)],'brass',16,rx=-16); k.ball(.045,.24,-.10,.022,'brass',10); k.ball(-.045,.24,-.10,.022,'brass',10)
def lab(k):
    frame(k,('cream','tsteel','cream','steel'),('cream','wwhite'),'steel','wind',roof='wwhite',lamp='#dfe9f4',lp=8.)
    r=k.rng; r2=random.Random(31); scr=[]; tk=[]; GZ=-1.6
    # a figure let into the floor, and the globe that stands in the middle of it
    for r0,r1,n,ms in ((1.75,2.05,48,('brass','brass')),(2.05,3.0,24,('slate','cream')),(3.0,3.16,48,('brass','brass')),(3.16,3.5,64,('teal','teal','cream','teal'))): [sector(k,0,.006,GZ,r0,r1-.012,i*2*math.pi/n,(i+1)*2*math.pi/n-.006,ms[i%len(ms)]) for i in range(n)]
    for i in range(16): a=i*math.pi/8; b=a+math.pi/16; l=2.95 if i%4==0 else 2.55 if i%2==0 else 2.2; k.add(np.array([(math.cos(a-.10)*1.78,.012,GZ+math.sin(a-.10)*1.78),(math.cos(a)*l,.012,GZ+math.sin(a)*l),(math.cos(a+.10)*1.78,.012,GZ+math.sin(a+.10)*1.78)]),np.tile([0,1.,0],(3,1)),np.array([(0,2,1)]),'copper' if i%2 else 'brass')
    k.lathe(0,0,GZ,[(0,0),(1.62,0),(1.62,.12),(1.48,.18),(1.48,.30),(1.05,.38),(.62,.62),(.46,.95),(.52,1.12),(.78,1.22),(.78,1.30),(0,1.30)],'wood',72); [k.lathe(0,y,GZ,[(R_,0),(R_+.035,.01),(R_+.035,.05),(R_,.06)],'brass',72) for y,R_ in ((.19,1.48),(1.21,.78))]
    for i in range(4): a=i*math.pi/2+.78; rod(k,[(math.cos(a)*.62,1.28,GZ+math.sin(a)*.62),(math.cos(a)*1.02,1.45,GZ+math.sin(a)*1.02),(math.cos(a)*1.20,2.05,GZ+math.sin(a)*1.20),(math.cos(a)*1.14,2.42,GZ+math.sin(a)*1.14)],.05,'brass',t1=.035); k.ball(math.cos(a)*1.14,2.45,GZ+math.sin(a)*1.14,.075,'copper',14)
    tor(k,0,2.42,GZ,1.13,.035,'brass',72,8); k.lathe(0,1.30,GZ,[(.0,0),(.30,0),(.20,.12),(.10,.20),(.10,1.0),(0,1.0)],'copper',24,smooth=True)
    for i in range(5): a=i*1.2566+.3; k.light(math.cos(a)*1.7,2.4,GZ+math.sin(a)*1.7,'#8f86ff',1.5)
    for i in range(3): a=2.2+i*.35; rod(k,[(math.cos(a)*1.5,.05,GZ+math.sin(a)*1.5),(math.cos(a)*3.4,.045,GZ+math.sin(a)*3.0+.3),(-5.0,.045,GZ+2.2+i*.12)],.038,['dark','clothr','copper'][i])
    for q in (-1,1):
        for i in range(3):
            x=q*5.8; z=-8+i*6.4; f=-q*90
            # a bench of drawers with a slate top, and the things on it
            k.box(x,0,z,1.62,.10,4.4,'dark',.01); k.box(x,.10,z,1.74,.80,4.6,'wood',.03); k.box(x,.90,z,1.96,.07,4.82,'slate',.02); k.box(x,.875,z,1.90,.03,4.76,'brass',.005)
            for j in range(6):
                for h,hh in ((.14,.40),(.58,.27)):
                    if j in (2,3) and h<.5: continue
                    k.box(x-q*.875,h,z-1.90+j*.76,.03,hh,.68,'tan',.012); k.ball(x-q*.91,h+hh*.55,z-1.90+j*.76,.028,'brass',10)
            for j,(o,b) in enumerate(((-1.75,1.0),(-.95,.82),(1.55,1.1))): scope(k,x+q*.30,.97,z+o,f+r2.uniform(-10,10),r2,b,scr)
            with k.at(x+q*.42,0,z,90 if q<0 else -90): dress.glassware(k,.97,4.6,1.0,i*2+(q>0)+5)
            microscope(k,x-q*.42,.97,z-1.25,f); microscope(k,x-q*.45,.97,z+1.05,f+20)
            for j in range(3): k.box(x-q*.50,.97+j*.045,z+.35,.26,.043,.34,['wred','slate','leafd'][(i+j)%3],.006,ry=r2.uniform(-25,25)); 
            k.box(x-q*.62,.975,z-.35,.30,.006,.42,'cream',0,ry=r2.uniform(-15,15)); k.box(x-q*.66,.98,z-.75,.22,.006,.30,'cream',0,ry=r2.uniform(-30,30))
            k.lathe(x+q*.1,.97,z+.72,[(0,0),(.10,0),(.09,.02),(.018,.04),(.018,.36),(0,.36)],'brass',20); k.lathe(x+q*.1,1.30,z+.72,[(.17,0),(.165,.03),(.10,.13),(.04,.16),(0,.16)],'leafd',24); k.lathe(x+q*.1,1.305,z+.72,[(0,0),(.12,0),(.12,.02),(0,.02)],'lamp',16); k.light(x-q*.1,1.25,z+.72,'#ffd9a0',.8)
            for o in (-1.5,1.4): k.lathe(x-q*1.62,0,z+o,[(0,0),(.21,0),(.19,.03),(.035,.06),(.035,.56),(.18,.59),(.18,.64),(0,.66)],'wood',22)
            for o in (-1.3,1.3): pendant(k,x,3.05,z+o,H-.4,3.4,'#e6eefc')
        # tall glasses with something alive in each
        for i in range(3):
            x=q*(W-2.0); z=-9+i*7.5
            k.lathe(x,0,z,[(0,0),(1.22,0),(1.22,.10),(1.10,.16),(1.10,.44),(1.18,.50),(1.18,.62),(0,.62)],'gun',48); rivets(k,x,.30,z,1.11,20,'brass',.035); k.lathe(x,.60,z,[(.94,0),(1.06,0),(1.06,.12),(.94,.12)],'brass',48); k.lathe(x,4.36,z,[(.94,0),(1.06,0),(1.06,.12),(1.18,.16),(1.18,.40),(.70,.66),(.34,.78),(0,.78)],'gun',48); k.lathe(x,4.36,z,[(1.06,0),(1.10,.02),(1.10,.08),(1.06,.10)],'brass',48)
            for a in np.linspace(0,2*math.pi,7)[:-1]: k.box(x+math.cos(a+.3)*1.02,.7,z+math.sin(a+.3)*1.02,.05,3.7,.05,'brass',.01)
            k.tube([(x,5.1,z),(x,6.5,z),(q*(W-.6),7.0,z)],.12,'copper'); k.light(x-q*1.5,2.6,z,'#62d8cc',2.8); tk+=[(x,2.52,z),(.93,3.68,(i+(q>0))%3),(0,0,0)]
        # jars, books and boxes on shelves between
        for z in (-5.2,2.3,9.6):
            x=q*(W-.75); k.box(x,.0,z,.62,.72,3.0,'wood',.02); [k.box(x-q*.32,.08,z-1.0+j*1.0,.03,.56,.92,'tan',.01) for j in range(3)]
            for b in range(3):
                y=1.05+b*.62; k.box(x+q*.08,y,z,.42,.04,3.0,'tan',.008)
                for j in range(13):
                    zz=z-1.36+j*.226; t=r2.random()
                    if t<.52: h=r2.uniform(.22,.38); rr=r2.uniform(.06,.085); k.lathe(x+q*.05,y+.04,zz,[(0,0),(rr,0),(rr,h*.78),(rr*.6,h*.88),(rr*.6,h*.94),(0,h*.94)],r2.choice(['teal','tan','leafd','wblue','copper','plum','cream']),12); k.lathe(x+q*.05,y+.04+h*.92,zz,[(0,0),(rr*.7,0),(rr*.7,.03),(0,.03)],'wood',10)
                    elif t<.88: k.box(x+q*.05,y+.04,zz,.24,r2.uniform(.28,.44),.055,r2.choice(['wred','slate','leafd','bronze','cream']),.006); k.box(x+q*.05,y+.04,zz+.075,.24,r2.uniform(.28,.44),.06,r2.choice(['wred','slate','leafd','bronze','cream']),.006)
    # the board, and a step to reach the top of it
    k.box(0,0,-13.4,8.4,.22,2.2,'wood',.03); k.box(0,1.15,-14.42,8.2,3.55,.10,'tan',.03); k.box(0,1.30,-14.36,7.8,3.25,.06,'board',.01); k.box(0,1.08,-14.22,7.8,.05,.22,'tan',.01); [k.box(-3+i*.9,1.13,-14.20,.12,.025,.03,'cream',.004) for i in range(6)]
    B_=-14.325; ch=lambda t,x,y,h: chalk(k,t,x,y,B_,h,r2)
    ch('GLASS = AIR + PATIENCE',-3.6,4.02,.30); ch('12 X 7 = 84',-3.6,3.42,.24); ch('84 - 9 = 75 ?',-3.6,3.02,.24); ch('ASK MARA',-3.6,2.58,.24); ch('DO NOT RUB OUT',1.35,1.46,.22); ch('WHO DID THIS?',-3.6,1.46,.22); ch('R',1.15,3.2,.20); ch('2R',2.35,2.35,.20)
    ring=lambda x,y,R_,n=40: [k.beam((x+math.cos(i*2*math.pi/n)*R_,y+math.sin(i*2*math.pi/n)*R_,B_),(x+math.cos((i+1)*2*math.pi/n)*R_,y+math.sin((i+1)*2*math.pi/n)*R_,B_),.016,'cream') for i in range(n)]
    ring(1.9,3.15,.82); ring(1.9,3.15,.74); ring(1.9,3.15,.05,8); k.beam((1.9,3.15,B_),(1.32,3.73,B_),.014,'cream'); k.beam((1.08,2.95,B_),(2.72,2.95,B_),.014,'cream'); [k.box(1.35+i*.17,2.95,B_,.10,r2.uniform(.10,.42),.01,'cream',0) for i in range(7)]
    k.beam((-.9,1.75,B_),(-.9,3.35,B_),.018,'cream'); k.beam((-.9,1.75,B_),(.75,1.75,B_),.018,'cream'); P=[(-.9+i*.075,1.80+1.35*(1-math.exp(-i*.16))*(1+.05*math.sin(i*1.3))) for i in range(22)]; [k.beam((a[0],a[1],B_),(b[0],b[1],B_),.020,'yellow') for a,b in zip(P,P[1:])]; [k.beam((3.0+i*.16,1.85,B_),(3.0+i*.16,2.12,B_),.018,'cream') for i in range(4)]; k.beam((2.94,1.90,B_),(3.56,2.08,B_),.018,'cream')
    k.light(0,4.4,-11.9,'#f2ecdc',7.); k.box(0,5.15,-13.7,6.4,.12,.30,'gun',.03); k.box(0,5.12,-13.7,6.0,.04,.16,'lamp',0)
    k.lathe(-3.1,.22,-12.9,[(0,0),(.30,0),(.27,.04),(.05,.08),(.05,.92),(.0,.92)],'brass',26); k.box(-3.1,1.14,-12.9,.62,.04,.46,'wood',.01,rx=16); k.box(-3.1,1.19,-12.9,.40,.03,.30,'cream',.004,rx=16)
    bones(k,.2,6.7,-3.4,10.5,r2)
    walkpath(k,[(-2.6,13),(-3.7,6),(-3.75,1.5),(-3.8,-4),(-2.8,-9.0),(0,-10.6),(2.8,-9.0),(3.8,-4),(3.75,1.5),(3.7,6),(2.6,13),(0,7.4),(-1.8,9)])
    cams(k,[[(3.0,2.3,8.6),(-1.4,2.6,-6)],[(3.0,1.9,4),(9.8,2.2,-1.5)],[(0,3.0,12.6),(0,3.2,-6)],[(-3.0,1.9,5),(-5.8,1.2,1.6)],[(-2.6,2.2,-6.4),(1.0,3.0,-14)]])
    glows(k,[(-10,2.4,-9),(10,2.4,-9),(-10,2.4,-1.5),(10,2.4,-1.5),(-10,2.4,6),(10,2.4,6)])
    hard(k,'scope',scr); hard(k,'tank',tk); hard(k,'plasma',[(0,2.42,GZ),(1.06,0,0),(1,0,0)])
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
    frame(k,('soil','stone','grass','stone'),('wwhite','glassp'),'steel','winh',lamp='#fff0c8',lp=11.,windows=False,glassroof=True,hole=(-3.36,3.36,-4.36,2.36))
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
    k.lathe(0,0,-1,[(3.0,-.72),(3.34,-.72),(3.34,.30),(3.40,.34),(3.40,.44),(2.96,.44),(2.96,-.72),(0,-.72)],'stone',64)
    r9=random.Random(21)
    # the corners between the round pond and the square it was cut from
    for i in range(96):
        a,b=i*math.pi/48,(i+1)*math.pi/48; e=lambda t:3.38/max(abs(math.cos(t)),abs(math.sin(t)))
        if i%24 in (11,12) or e((a+b)/2)>3.42: k.add(np.array([(math.cos(a)*3.32,-.004,-1+math.sin(a)*3.32),(math.cos(a)*e(a),-.004,-1+math.sin(a)*e(a)),(math.cos(b)*e(b),-.004,-1+math.sin(b)*e(b)),(math.cos(b)*3.32,-.004,-1+math.sin(b)*3.32)]),np.tile([0,1.,0],(4,1)),np.array([(0,2,1),(0,3,2)]),'stone')
    for i in range(330):
        a=r9.uniform(0,6.28); q=2.9*math.sqrt(r9.random()); w=r9.uniform(.05,.15); k.lathe(math.cos(a)*q,-.735,-1+math.sin(a)*q,[(w*math.cos(t),w*.62*(1+math.sin(t))) for t in (-1.57,-.8,-.2,.35,.9,1.57)],r9.choice(['rock','stone','cream','rockd','tan']),9,smooth=True)
    for i in range(5):
        x,z=-1.6+i*.8,-1+(-.6 if i%2 else .6); k.lathe(x,-.72,z,[(.22,0),(.27,.5),(.30,.98),(.36,1.02),(.37,1.10),(.33,1.14),(0,1.14)],'stone',22,smooth=False)
    for x,z,q in ((-2.1,.55,.30),(-1.72,.85,.22),(-2.45,.2,.20),(2.2,-2.1,.32),(1.75,-2.45,.24),(2.5,-1.6,.22),(.2,1.0,.24),(1.9,.75,.27),(-1.7,-2.5,.28),(-2.15,-2.2,.21),(-.4,-3.1,.24)): lily(k,x,.285,z,q,r9)
    hard(k,'water',[(0,.28,-1),(2.955,0,0)])
    dress.tree(k,0,.3,-12.6,7.4,2.9,41,1.15); k.lathe(0,0,-12.6,[(0,0),(1.6,0),(1.6,.5),(1.4,.5),(0,.4)],'stone',24)
    for i in range(6): k.box(0,H-.5,-12+i*5,.3,.3,.3,'lamp',.02)
    walkpath(k,[(-3.6,13),(-3.6,7),(-3.8,1),(-3.8,-5),(-3.4,-10),(-1.5,-10.5),(1.5,-10.5),(3.4,-10),(3.8,-5),(3.8,1),(3.6,7),(3.6,13),(0,5.5)])
    cams(k,[[(3.8,1.7,-8),(0,3,-12.6)],[(3.8,1.6,4),(6.4,2.5,-1)],[(0,2.4,13.5),(0,1.5,-1)],[(-3.8,1.6,5),(-6.4,2.8,0.7)],[(-3.8,2.0,-7),(0,.5,-1)]])
    glows(k,[(0,.4,-1)])
# ---------------------------------------------------------------- refinery: a crucible, moulds and a line of bright bar
def rivets(k,x,y,z,R,n,m='gun',s=.035,ph=0.):
    for i in range(n): a=2*math.pi*(i+ph)/n; k.ball(x+math.cos(a)*R,y,z+math.sin(a)*R,s,m,6)
def pendant(k,x,y,z,top,p=4.,c='#ffcf98'):
    """an enamel shade on a chain, with the lamp up inside it"""
    k.box(x,y+.30,z,.03,top-y-.30,.03,'dark',0); k.lathe(x,y,z,[(.42,0),(.45,.02),(.30,.20),(.10,.30),(.07,.40),(0,.42)],'gun',28,smooth=True); k.lathe(x,y+.015,z,[(0,.0),(.17,.0),(.17,.05),(0,.05)],'lamp',18); k.light(x,y-.25,z,c,p)
def refinery(k):
    frame(k,('plated','hulld','asphalt','hulld'),('walld','rust'),'rust','win',roof='hulld',lamp='#ffb070',lp=8.)
    r=k.rng; r2=random.Random(17); LX,LY,LZ=1.5,4.0,-9.7; T=24.
    # the ladle, hung in its frame and tipped forward to pour over its low side
    for q in (-1,1):
        x=LX+q*3.05; k.box(x,0,LZ,.9,.35,1.7,'gun',.05); k.box(x,.35,LZ,.55,LY-.1,.8,'gun',.05); [k.ball(x+e*.30,.8+i*.62,LZ+.41,.045,'steel',6) for i in range(5) for e in (-.62,.62)]
        for h in (1.2,2.4): k.beam((x,.3,LZ-.85),(x,h+1.0,LZ-.3),.13,'gun'); k.beam((x,.3,LZ+.85),(x,h+1.0,LZ+.3),.13,'gun')
        with k.at(x,LY,LZ,0,rz=90): k.lathe(0,-.36,0,[(0,0),(.50,0),(.50,.72),(0,.72)],'steel',30); k.lathe(0,-.41,0,[(0,0),(.32,0),(.32,.82),(0,.82)],'brass',24)
        # the big gear that tips it, and the pinion that turns the gear
        if q<0:
            with k.at(x-.55,LY,LZ,0,rz=90):
                k.lathe(0,0,0,[(0,-.10),(.32,-.10),(.32,.10),(0,.10)],'steel',24); k.lathe(0,0,0,[(.98,-.09),(1.22,-.09),(1.22,.09),(.98,.09),(.98,-.09)],'bronze',56)
                for i in range(6): a=i*math.pi/3; k.beam((math.cos(a)*.25,0,math.sin(a)*.25),(math.cos(a)*1.02,0,math.sin(a)*1.02),.12,'bronze')
                for i in range(40): a=i*math.pi/20; k.box(math.cos(a)*1.27,-.085,math.sin(a)*1.27,.11,.17,.10,'bronze',.01,ry=-math.degrees(a))
            with k.at(x-.55,LY-.62,LZ+1.50,0,rz=90): k.lathe(0,0,0,[(0,-.12),(.26,-.12),(.26,.12),(0,.12)],'steel',20); [k.box(math.cos(a)*.30,-.085,math.sin(a)*.30,.10,.17,.09,'steel',.01,ry=-math.degrees(a)) for a in (i*math.pi/5 for i in range(10))]
            k.box(x-.95,0,LZ+1.50,.5,LY-.30,.55,'hulld',.05)
    k.box(LX,LY+3.0,LZ,7.2,.6,1.0,'hulld',.06); [k.box(LX,LY+2.92,LZ+q*.42,7.2,.76,.14,'rust',.02) for q in (-1,1)]; [k.box(LX+q*3.05,LY+.3,LZ,.5,2.75,.8,'gun',.05) for q in (-1,1)]
    with k.at(LX,LY,LZ,0,rx=T):
        out=[(0,-1.95),(1.05,-1.93),(1.42,-1.82),(1.62,-1.60),(1.78,-1.0),(1.98,-.1),(2.16,.8),(2.28,1.42)]
        k.lathe(0,0,0,out,'rust',72,smooth=True); k.lathe(0,0,0,[(2.28,1.42),(2.42,1.42),(2.42,1.62),(2.06,1.62),(2.02,1.42),(1.88,.5),(1.70,-.4),(1.4,-1.4),(0,-1.5)],'rockd',72)
        for y0,rr in ((-1.32,1.74),(-.35,1.97),(.62,2.17)): k.lathe(0,0,0,[(rr-.06,y0-.13),(rr+.05,y0-.13),(rr+.08,y0+.13),(rr-.03,y0+.13)],'gun',72); rivets(k,0,y0-.05,0,rr+.065,36); rivets(k,0,y0+.07,0,rr+.085,36,ph=.5)
        for i in range(12): a=i*math.pi/6+.26; k.beam((math.cos(a)*1.80,-1.25,math.sin(a)*1.80),(math.cos(a)*2.32,1.42,math.sin(a)*2.32),.09,'rust')
        for q in (-1,1): k.box(q*2.18,-.42,0,.5,.95,1.1,'gun',.06)
        # the spout
        k.box(0,1.30,2.52,.78,.10,.95,'rockd',.02); [k.box(q*.40,1.36,2.52,.10,.26,.95,'gun',.02) for q in (-1,1)]
    k.light(LX,LY+2.4,LZ+.5,'#ff8a30',5.); k.light(LX,2.2,LZ+4.2,'#ff8a3c',5.5)
    # what it pours into: a brick-lined trough, a runner, and a bed of moulds with the bars cooling in rows
    X=LX; Z=LZ+3.12; k.box(X,.0,Z,1.8,.9,1.7,'gun',.05); [k.box(X+q*.80,.9,Z,.22,.34,1.7,'brick',.02) for q in (-1,1)]; k.box(X,.9,Z-.76,1.8,.34,.20,'brick',.02); k.box(X,.86,Z,1.4,.06,1.4,'rockd',0); [k.box(X+q*.62,.9,Z+.76,.56,.34,.20,'brick',.02) for q in (-1,1)]
    k.box(X,.0,Z+1.55,.95,.62,1.5,'gun',.04); [k.box(X+q*.36,.62,Z+1.55,.2,.20,1.5,'brick',.02) for q in (-1,1)]
    z0,z1=Z+2.3,6.6; k.box(X,0,(z0+z1)/2,5.0,.34,z1-z0,'soil',.03)
    for q in (-1,1): k.box(X+q*2.55,0,(z0+z1)/2,.16,.46,z1-z0+.3,'gun',.02); [k.ball(X+q*2.64,.34,z0+.3+i*.6,.035,'steel',6) for i in range(int((z1-z0)/.6))]
    for z in (z0-.07,z1+.07): k.box(X,0,z,5.2,.46,.16,'gun',.02)
    n=27
    for i in range(n):
        z=z0+.42+i*(z1-z0-.8)/(n-1); f=i/(n-1.)
        for q in (-1,1):
            x=X+q*1.34; k.box(x,.335,z,2.06,.035,.262,'rockd',.01); m='hotm' if f<.72 else 'gun'; k.box(x+r2.uniform(-.02,.02),.35,z,1.94,.055,.17,m,.025)
            if m=='hotm': g=(1-f/.78)**1.5; k.E[-1]=k.E[-1]*(.10+.95*g); k.C[-1]=np.clip(np.array([[.40,.045,.012]])*(1-g)+np.array([[1.,.30,.055]])*g,0,1)*np.ones((len(k.C[-1]),1))
            if f<.4: k.box(X+q*.29,.34,z,.24,.03,.09,'hotm',0)
    for q in (-1,1): k.box(X+q*.17,.34,(z0+z1)/2-.6,.07,.09,z1-z0-1.6,'brick',.01)
    for z,p in ((-3.2,2.0),(-1.0,1.3),(1.4,.7)): k.light(X,1.1,z,'#ff6a20',p)
    # the rolling mill: three stands, a table of rollers between, and a red bar going through
    MX=-6.6
    k.box(MX,0,-1.2,1.7,.45,14.6,'gun',.04)
    for i in range(36):
        z=-8.2+i*.40
        if min(abs(z-c) for c in (-5.2,-2.0,1.2))>.62: 
            with k.at(MX,.62,z,0,rz=90): k.lathe(0,-.62,0,[(0,0),(.11,0),(.11,1.24),(0,1.24)],'steel',14)
    for q in (-1,1): k.box(MX+q*.72,.45,-1.2,.10,.34,14.4,'hulld',.02)
    for j,c in enumerate((-5.2,-2.0,1.2)):
        for q in (-1,1): k.box(MX+q*.86,.0,c,.42,2.55,1.05,'rust',.06); k.box(MX+q*.86,.75,c,.46,1.35,.62,'dark',.02); k.lathe(MX+q*.86,2.55,c,[(0,0),(.20,0),(.20,.25),(.11,.30),(.11,.72),(.22,.72),(.22,.80),(0,.80)],'steel',18)
        k.box(MX,2.35,c,2.3,.42,.95,'rust',.06)
        for y,R in ((.44,.29),(1.08,.29),(1.72,.36)):
            with k.at(MX,y+.02,c,0,rz=90): k.lathe(0,-.66,0,[(0,0),(R*.6,0),(R*.6,.10),(R,.12),(R,1.20),(R*.6,1.22),(R*.6,1.32),(0,1.32)],'steel',30)
        k.box(MX,2.77,c,.7,.10,.5,'brass',.02); k.light(MX+.2,1.3,c+.9,'#ff6a28',1.5)
        # a flywheel behind each, and the shaft to it
        with k.at(MX-2.35,1.72,c,0,rz=90):
            k.lathe(0,0,0,[(1.28,-.13),(1.56,-.13),(1.56,.13),(1.28,.13)],'gun',56); k.lathe(0,0,0,[(0,-.3),(.24,-.3),(.24,.3),(0,.3)],'steel',20)
            for i in range(6): a=i*math.pi/3+j*.4; k.beam((math.cos(a)*.2,0,math.sin(a)*.2),(math.cos(a)*1.32,0,math.sin(a)*1.32),.12,'gun')
        with k.at(MX-1.0,1.72,c,0,rz=90): k.lathe(0,0,0,[(0,0),(.10,0),(.10,1.5),(0,1.5)],'steel',14)
        k.box(MX-2.35,0,c,.5,1.5,.6,'hulld',.05)
    for a,b,m,w,h in ((-8.3,-5.4,'hotm',.36,.16),(-5.0,-2.2,'hotm',.30,.12),(-1.8,1.0,'ember',.26,.10),(1.4,5.4,'ember',.22,.08)): k.box(MX,.735,(a+b)/2,w,h,b-a,m,.02)
    # furnaces along the end wall, doors up, a chimney each
    for x in (-9.3,-5.2,8.4):
        w=3.3; k.box(x,0,-13.6,w,4.6,2.2,'brick',.05); k.box(x,4.6,-13.6,w+.25,.28,2.4,'gun',.04); k.lathe(x,4.88,-13.7,[(0,0),(.62,0),(.52,.5),(.52,4.2),(0,4.2)],'rust',28); [k.lathe(x,5.4+i*1.1,-13.7,[(.5,0),(.60,0),(.60,.14),(.5,.14)],'gun',28) for i in range(3)]
        for q in (-1,1): k.box(x+q*w*.46,0,-12.48,.22,4.5,.12,'gun',.02); [k.ball(x+q*w*.46,.4+i*.62,-12.40,.045,'steel',6) for i in range(7)]
        arch(k,x,.75,-12.49,.92,1.35,'hotm'); archring(k,x,.75,-12.47,.92,1.35,.26,'brickd'); k.box(x,.55,-12.32,2.3,.16,.42,'gun',.03)
        k.box(x,3.10,-12.40,2.1,1.15,.14,'gun',.03); [k.box(x+q*.95,2.9,-12.38,.05,1.75,.05,'steel',0) for q in (-1,1)]; [k.box(x-.8+i*.53,3.20,-12.30,.08,.95,.05,'hulld',.01) for i in range(4)]; k.light(x,1.5,-11.4,'#ff7a28',3.2)
    # a steam hammer on the right, with a block on the anvil
    HX,HZ=8.4,-4.6
    k.box(HX,0,HZ,2.6,.3,2.2,'gun',.05); k.box(HX,.3,HZ,.9,.75,.9,'steel',.05); k.box(HX,1.05,HZ,.62,.26,.42,'ember',.04); k.light(HX,1.9,HZ+.7,'#ff6a28',1.8)
    for q in (-1,1): rod(k,[(HX+q*1.15,.3,HZ),(HX+q*1.05,1.8,HZ),(HX+q*.55,3.1,HZ),(HX+q*.42,3.7,HZ)],.24,'rust',t1=.20)
    k.box(HX,3.4,HZ,1.7,.5,1.1,'rust',.06); k.lathe(HX,3.9,HZ,[(0,0),(.52,0),(.52,.12),(.44,.18),(.44,1.35),(.52,1.41),(.52,1.53),(.2,1.6),(0,1.6)],'copper',36); k.lathe(HX,1.62,HZ,[(0,0),(.30,0),(.30,.62),(.12,.70),(.12,1.85),(0,1.85)],'steel',24); k.tube([(HX+.3,5.4,HZ),(HX+.3,6.6,HZ),(W-.8,6.6,HZ)],.12,'copper')
    # finished bars, stacked crosswise, and tins of something
    for x,z,m,h in ((8.4,1.6,'copper',5),(8.4,4.4,'steel',6),(8.5,7.2,'brass',4),(-9.4,7.6,'steel',5),(-6.9,8.6,'copper',4)):
        k.box(x,0,z,1.7,.14,1.7,'wood',.02)
        for i in range(h):
            for j in range(6): o=-.62+j*.248; (k.box(x+o,.14+i*.15,z,.20,.13,1.5,m,.025) if i%2 else k.box(x,.14+i*.15,z+o,1.5,.13,.20,m,.025))
        for q in (-.45,.45): k.box(x+q,.13,z,.045,.02+h*.15+.02,1.53,'dark',0)
    for i in range(3): parts.tank(k,W-1.7,0,8.4+i*2.1,.8,2.6,'rust' if i%2 else 'copper',True,'dome')
    # a desk of dials where the pour is watched
    k.box(-2.3,0,-5.4,1.5,.95,.7,'hulld',.04,ry=-35)
    with k.at(-2.3,.95,-5.4,-35):
        k.box(0,0,0,1.5,.06,.7,'brass',.01); k.box(0,.06,-.22,1.4,.62,.12,'gun',.03)
        for i in range(4): x=-.5+i*.34; k.lathe(x,.38,-.155,[(0,0),(.13,0),(.13,.03),(.11,.03),(.11,.015),(0,.015)],'brass',22,rx=90); k.lathe(x,.38,-.150,[(0,0),(.105,0),(.105,.012),(0,.012)],'cream',18,rx=90); k.box(x,.38,-.132,.014,.09,.006,'clothr',0,rz=r2.uniform(-70,70))
        for i in range(3): x=-.45+i*.42; k.beam((x,.05,.12),(x,.30,.12+r2.uniform(-.10,.10)),.03,'steel'); k.ball(x,.32,.12,.045,'clothr',10)
    # the bridge crane, with a hook and a bundle of bars swinging from it
    for q in (-1,1): k.box(q*(W-2.35),6.95,0,.34,.42,2*14.2,'gun',.03)
    for q in (-1,1): k.box(0,7.10,3.4+q*.62,2*(W-2.2),.62,.20,'yellow',.03); [k.box(-8.6+i*1.9,7.16,3.4+q*.735,.07,.5,.03,'rust',0) for i in range(10)]
    k.box(1.4,7.55,3.4,1.7,.5,1.5,'gun',.05); k.lathe(1.4,7.75,3.4,[(0,-.55),(.34,-.55),(.34,.55),(0,.55)],'steel',26,rz=90); [k.box(1.4+q*.13,5.55,3.4,.035,2.1,.035,'dark',0) for q in (-1,1)]; k.box(1.4,5.1,3.4,.42,.5,.28,'yellow',.05); rod(k,[(1.4,5.1,3.4),(1.4,4.85,3.4),(1.55,4.70,3.4),(1.4,4.56,3.4),(1.24,4.68,3.4)],.05,'steel')
    for q in (-1,1): k.beam((1.4,4.60,3.4),(1.4+q*.95,4.0,3.4),.025,'dark')
    for i in range(3):
        for j in range(4-i): 
            with k.at(1.4,3.72+i*.15,3.4+(j-(3-i)/2)*.19,0,rz=90): k.lathe(0,-1.4,0,[(0,0),(.075,0),(.075,2.8),(0,2.8)],'steel',10)
    for x,z in ((-3.0,2.6),(-3.0,-2.2),(5.7,2.8),(-3.0,7.6),(4.4,8.6),(5.9,-6.4)): pendant(k,x,4.5,z,H-.4,4.2)
    # shovels, tongs and buckets against the posts
    for x,z in ((-4.4,-6.4),(5.9,6.0)):
        k.lathe(x,0,z,[(0,.02),(.20,0),(.27,.40),(.25,.40),(.19,.04),(0,.04)],'steel',22)
        for i in range(3): k.beam((x+.35+i*.1,.02,z-.1),(x+.52+i*.1,1.55,z-.42),.03,'wood'); k.box(x+.34+i*.1,0,z-.08,.20,.30,.03,'gun',.01,rx=12)
    walkpath(k,[(-3.6,13),(-3.7,8),(-4.0,3.6),(-3.9,0),(-3.9,-4.0),(-3.9,0),(-2.4,3.6),(-2.2,7.6),(1.4,8.0),(5.2,7.6),(5.6,3.4),(5.7,-.4),(5.8,-3.6),(5.7,-.4),(5.4,9.6),(1.4,11.6),(-2.0,12.4)])
    cams(k,[[(-2.9,2.9,7.4),(1.3,2.3,-7.0)],[(5.0,2.2,-1.6),(.9,2.7,-8.8)],[(-3.0,2.0,4.2),(-6.8,1.15,-3.2)],[(1.5,3.0,10.2),(1.4,2.7,-8.6)],[(4.6,2.0,2.6),(8.4,1.7,-4.6)]])
    glows(k,[(X,1.25,Z),(MX,1.0,-3.4),(HX,1.4,HZ),(-9.3,1.5,-12.2),(-5.2,1.5,-12.2)])
    ca,sa=math.cos(math.radians(T)),math.sin(math.radians(T)); lz,ly=LZ+2.98*ca+1.40*sa,LY+1.40*ca-2.98*sa
    hard(k,'melt',[(LX,LY+.46,LZ+.34),(1.98,1,2.28),(0,0,.22), (LX,LY+.36,LZ+2.62),(.33,0,.42),(0,0,.5), (X,1.12,Z),(.67,0,.67),(0,0,.35), (X,.79,Z+1.55),(.26,0,.80),(0,0,.6), (X,.405,(z0+z1)/2-1.2),(.135,0,(z1-z0)/2-1.2),(0,0,.45)])
    hard(k,'pour',[(LX,ly,lz),(.17,ly-1.12,Z-lz),(X,.80,Z+2.28),(.10,.40,.02)])
    hard(k,'spark',[(X,1.2,Z),(MX,.9,-4.5),(MX,.9,-1.3)])
def arch(k,x,y,z,w,h,m):
    """a flat round-topped opening facing forward"""
    A=np.linspace(0,math.pi,17); P=[(x-w,y,z),(x+w,y,z)]+[(x+math.cos(a)*w,y+h+math.sin(a)*w*.55,z) for a in A]; k.add(np.array(P),np.tile([0,0,1.],(len(P),1)),np.array([(0,i,i+1) for i in range(1,len(P)-1)]+[(0,1,2)]),m)
def archring(k,x,y,z,w,h,t,m):
    """the bricks round it"""
    for q in (-1,1):
        for i in range(6): k.box(x+q*(w+t/2),y+i*h/6,z+.03,t,h/6-.02,.14,m,.015)
    for i in range(13): a=math.pi*(i+.5)/13; k.box(x+math.cos(a)*(w+t/2),y+h+math.sin(a)*(w*.55+t/2)-.09,z+.03,.19,.24,.14,m,.015,rz=math.degrees(a)-90)
# ---------------------------------------------------------------- reactor core: a caged sun, a ring walk round it
def tor(k,x,y,z,R,rr,m,seg=64,n=10,**kw):
    """a ring with a round section"""
    k.lathe(x,y,z,[(R+math.cos(a)*rr,math.sin(a)*rr) for a in np.linspace(-math.pi,math.pi,n+1)],m,seg,smooth=True,**kw)
def dial(k,x,y,z,R,r,m='brass'):
    """a round gauge facing forward: rim, white face, marks and a needle"""
    k.lathe(x,y,z,[(0,0),(R,0),(R,.05),(R*.88,.05),(R*.84,.025),(0,.025)],m,28,rx=90); k.lathe(x,y,z+.026,[(0,.004)]+([(R*q,.004) for q in (.2,.4,.6)] if R>.3 else [])+[(R*.84,.004),(R*.84,0),(0,0)][::1],'cream',24 if R<=.3 else 40,rx=90)
    for i in range(9): a=math.radians(220-i*32.5); k.box(x+math.cos(a)*R*.70,y+math.sin(a)*R*.70-.006,z+.032,.010,.012+R*.10,.004,'dark',0,rz=math.degrees(a)-90)
    a=math.radians(r.uniform(-20,200)); k.beam((x-math.cos(a)*R*.12,y-math.sin(a)*R*.12,z+.040),(x+math.cos(a)*R*.62,y+math.sin(a)*R*.62,z+.040),.012,'clothr')
def sector(k,x,y,z,r0,r1,a0,a1,m,skew=0.):
    """a painted piece of a ring on the floor"""
    k.add(np.array([(x+math.cos(a)*q,y,z+math.sin(a)*q) for q,a in ((r0,a0),(r1,a0+skew),(r1,a1+skew),(r0,a1))]),np.tile([0,1.,0],(4,1)),np.array([(0,2,1),(0,3,2)]),m)
def turbine(k,x,z,q):
    """a big machine lying along the wall: ribbed casing, end bells, a shaft, pipes in and out, on a bed of its own"""
    k.box(x,0,z,2.7,.42,6.6,'gun',.06); [k.box(x+e*1.0,.42,z+f,.5,.75,.55,'hulld',.05) for e in (-1,1) for f in (-2.0,0,2.0)]
    with k.at(x,1.95,z-2.75,0,rx=90):
        pr=[(0,0),(.55,0),(.62,.10),(.62,.35),(1.02,.62)]
        for i in range(5): y=.75+i*.80; pr+=[(1.10,y),(1.24,y+.06),(1.24,y+.20),(1.10,y+.26)]
        k.lathe(0,0,0,pr+[(1.02,4.95),(.62,5.20),(.62,5.46),(.55,5.55),(0,5.55)],'copper' if q>0 else 'rust',56); tor(k,0,.36,0,.64,.07,'brass',40); tor(k,0,5.20,0,.64,.07,'brass',40)
        for y in (.86,1.66,2.46,3.26,4.06): rivets(k,0,y+.02,0,1.25,28,'steel',.032)
        k.lathe(0,-.75,0,[(0,0),(.17,0),(.17,.8),(0,.8)],'steel',20); k.lathe(0,5.5,0,[(0,0),(.17,0),(.17,.9),(0,.9)],'steel',20)
    k.box(x,.42,z+3.05,1.0,1.75,.55,'hulld',.06); k.box(x-q*1.32,1.7,z,.10,.62,1.9,'brass',.02)
    with k.at(x-q*1.38,2.0,z,-90*q): [dial(k,-.62+i*.62,0,0,.22,k.rng) for i in range(3)]
    for f in (-1.6,1.6): k.tube([(x+q*.3,2.95,z+f),(x+q*.3,4.6,z+f),(x+q*1.9,4.6,z+f)],.24,'copper' if q<0 else 'steel',12); k.lathe(x+q*.3,3.65,z+f,[(.24,0),(.36,0),(.36,.09),(.24,.09)],'gun',22)
    with k.at(x+q*.3-q*.42,3.95,z+1.6,0,rz=90): tor(k,0,0,0,.26,.035,'clothr',28); [k.beam((0,0,0),(math.cos(a)*.25,0,math.sin(a)*.25),.03,'clothr') for a in (0,2.09,4.19)]
def console(k,x,z,ry,r,n=3):
    """a desk to stand at: sloping top full of dials, levers and lamps"""
    with k.at(x,0,z,ry):
        k.box(0,0,0,1.9,.86,.72,'hulld',.05); k.box(0,.10,.37,1.7,.62,.03,'gun',.02); k.box(0,.86,0,2.0,.06,.80,'brass',.02)
        with k.at(0,.92,-.12,0,rx=-24):
            k.box(0,0,0,1.86,.62,.10,'gun',.03); [dial(k,-.66+i*.44,.36,.05,.17,r) for i in range(4)]; [k.box(-.80+i*.16,.10,.055,.06,.045,.03,r.choice(['redg','cyang','winh','winh']),.006) for i in range(11)]
        for i in range(n): a=-.6+i*1.2/max(1,n-1); k.box(a,.92,.24,.16,.03,.10,'brass',.005); e=r.uniform(-.10,.10); k.beam((a,.93,.24),(a,1.20,.24+e),.026,'steel'); k.ball(a,1.22,.24+e,.042,'clothr',10)
def reactor(k):
    frame(k,('hulld','plated','hulld','asphalt'),('walld','hulld'),'gun','wind',roof='hulld',lamp='#cfe2f4',lp=10.)
    r=k.rng; r2=random.Random(23); CZ=-4.2; cs=lambda a,R:(math.cos(a)*R,CZ+math.sin(a)*R)
    # the well it stands in: a stepped base, bolts all round, a grating and a painted line you don't cross
    k.lathe(0,0,CZ,[(0,0),(3.7,0),(3.7,.10),(3.55,.16),(3.3,.16),(3.3,.42),(2.75,.50),(2.75,.80),(2.35,.92),(2.35,1.10),(0,1.10)],'gun',96); rivets(k,0,.17,CZ,3.45,40,'steel',.05); rivets(k,0,.52,CZ,2.95,32,'brass',.045); k.lathe(0,1.09,CZ,[(1.62,0),(2.30,0),(2.30,.05),(1.62,.05)],'brass',80)
    for i in range(72):
        a=i*math.pi/36; sector(k,0,.008,CZ,3.98,4.26,a,a+math.pi/36,'yellow' if i%2 else 'black',.05)
    # the bottle, with coils round it on posts, and a collar at the top
    for i in range(8): a=i*math.pi/4+.39; x,z=cs(a,2.14); k.box(x,1.1,z,.20,5.9,.20,'hulld',.03,ry=-math.degrees(a)); [k.box(*(cs(a,1.98)[0],1.55+j*1.30,cs(a,1.98)[1]),.34,.30,.24,'brass',.03,ry=-math.degrees(a)) for j in range(4)]
    for j in range(4):
        y=1.70+j*1.30
        for t in range(4): tor(k,0,y-.12+t*.08,CZ,1.78+.05*(t%2),.052,'copper',72,8)
        k.lathe(0,y-.23,CZ,[(1.68,0),(1.92,0),(1.92,.05),(1.68,.05)],'gun',64); k.lathe(0,y+.18,CZ,[(1.68,0),(1.92,0),(1.92,.05),(1.68,.05)],'gun',64)
    k.lathe(0,6.35,CZ,[(1.50,0),(2.35,0),(2.45,.12),(2.45,.55),(2.1,.75),(1.55,1.25),(1.1,1.7),(1.1,2.6),(0,2.6)],'gun',80); rivets(k,0,6.62,CZ,2.47,36,'brass',.05); k.lathe(0,6.98,CZ,[(2.02,0),(2.20,0),(2.20,.09),(2.02,.09)],'copper',72); k.lathe(0,1.10,CZ,[(1.45,0),(1.62,0),(1.62,.22),(1.52,.30),(1.45,.30)],'brass',72)
    for i in range(6):
        a=i*math.pi/3+.52; x0,z0=cs(a,2.1); x1,z1=cs(a,4.2); k.tube([(x0,6.75,z0),(x1,6.75,z1),(x1,H+.2,z1)],.26,'copper' if i%2 else 'steel',12); k.lathe(x1,7.35,z1,[(.26,0),(.38,0),(.38,.10),(.26,.10)],'gun',22)
    for y,p in ((2.0,5.),(4.2,5.),(6.0,3.)): 
        for i in range(5): a=i*1.2566+.3; x,z=cs(a,2.75); k.light(x,y,z,'#ff8038',p*.55)
    # a walk round the back of it, half way up, with stairs down both sides
    n=30; A=[math.pi*(1.0+ (i+.5)/n) for i in range(n)]; RY=3.5
    for a in A:
        x,z=cs(a,4.75); k.box(x,RY,z,1.25,.05,.50,'plated',.008,ry=-math.degrees(a)); 
        for e in (-.5,.5): xx,zz=cs(a,4.75+e*1.25); k.box(xx,RY-.12,zz,.08,.20,.53,'gun',.01,ry=-math.degrees(a))
    for R_ in (4.16,5.34):
        for h in (.52,1.02): rod(k,[(cs(a,R_)[0],RY+h,cs(a,R_)[1]) for a in np.linspace(math.pi,2*math.pi,25)],.026,'brass' if h>1 else 'steel')
        for a in np.linspace(math.pi,2*math.pi,17): k.box(cs(a,R_)[0],RY+.05,cs(a,R_)[1],.04,.98,.04,'steel',0)
    for a in np.linspace(math.pi+.25,2*math.pi-.25,5): k.box(cs(a,4.75)[0],0,cs(a,4.75)[1],.22,RY-.1,.22,'gun',.02,ry=-math.degrees(a)); k.lathe(cs(a,4.75)[0],0,cs(a,4.75)[1],[(0,0),(.26,0),(.26,.07),(0,.07)],'gun',18)
    for q in (-1,1):
        for i in range(12): k.box(q*4.75,RY-.02-(i+1)*RY/12.5,CZ+.35+i*.34,1.15,.05,.30,'plated',.006)
        for e in (-.60,.60):
            k.beam((q*4.75+e,RY-.10,CZ+.2),(q*4.75+e,.02,CZ+4.55),.10,'gun'); rod(k,[(q*4.75+e,RY+1.02,CZ),(q*4.75+e,RY+.98,CZ+.3),(q*4.75+e,1.0,CZ+4.55)],.026,'brass'); [k.box(q*4.75+e,RY-.1-i*.85,CZ+.3+i*1.06,.035,1.05,.035,'steel',0) for i in range(5)]
    # turbines along both walls, fat cables across the floor to them, and stacks of white insulators
    for q in (-1,1):
        turbine(k,q*8.4,-6.6,q); turbine(k,q*8.4,2.2,q)
        for j in range(4):
            rod(k,[(q*2.9,.10,CZ+.6+j*.16),(q*4.0,.09,CZ+1.7+j*.18),(q*5.8,.09,CZ+2.0+j*.20),(q*6.9,.10,CZ+2.2+j*.2),(q*7.4,.45,CZ+2.2+j*.2)],.062,['dark','clothr','dark','copper'][j])
        for i in range(3):
            z=8.2+i*1.7; x=q*9.3; k.box(x,0,z,1.3,1.05,1.25,'hulld',.05); [k.box(x-q*.66,.15+j*.2,z,.03,.10,1.0,'gun',0) for j in range(4)]
            for e in (-.3,.3): k.lathe(x,1.05,z+e,[(.05,0)]+[p for t in range(6) for p in ((.17,.05+t*.13),(.17,.09+t*.13),(.07,.13+t*.13))]+[(.05,.90),(0,.90)],'cream',20); k.ball(x,2.02,z+e,.09,'copper',12)
            if i<2: rod(k,[(x,2.02,z+.3),(x,1.88,z+.85),(x,2.02,z+1.4)],.02,'copper')
    # the desks, in a curve, where the watch is kept, with stools and a lamp over each
    for i,a in enumerate((52,72,108,128)):
        t=math.radians(a); x,z=math.cos(t)*7.6,CZ+math.sin(t)*7.6; console(k,x,z,90-a,r2); hx,hz=math.cos(t)*7.4,CZ+math.sin(t)*7.4; pendant(k,hx,3.6,hz,H-.4,5.0,'#ffd9a0')
    for q in (-1,1): k.lathe(q*4.9,0,6.4,[(0,0),(.22,0),(.20,.03),(.04,.06),(.04,.60),(.19,.63),(.19,.68),(0,.70)],'wood',22)
    k.box(0,5.6,CZ-9.9,5.2,1.7,.16,'gun',.03); 
    for i in range(3): dial(k,-1.65+i*1.65,6.45,CZ-9.82,.66,r2)
    walkpath(k,[(-2.6,13),(-2.4,9),(-1.0,6.6),(1.0,6.6),(2.4,9),(6.3,8.4),(6.4,5.0),(6.3,1.0),(6.4,-5),(5.8,-10.6),(0,-11.4),(-5.8,-10.6),(-6.4,-5),(-6.3,1.0),(-6.4,5.0),(-6.3,8.4),(-2.6,11)])
    cams(k,[[(2.4,2.4,11.6),(-.3,3.5,-4.2)],[(-5.9,2.1,5.6),(.8,3.2,-4.4)],[(6.2,2.3,7.4),(8.6,1.7,-1.6)],[(.4,5.4,6.8),(0,3.3,-4.2)],[(5.9,1.9,2.2),(-1.2,3.7,-4.6)]])
    glows(k,[(0,2,CZ+1.9),(0,6.0,CZ+1.9)])
    hard(k,'plasma',[(0,3.88,CZ),(1.42,5.3,0),(0,0,0)])
# ---------------------------------------------------------------- chapel: pews, candles, tall coloured windows
def candle(k,x,y,z,h,s=1.):
    k.lathe(x,y,z,[(0,0),(.048*s,0),(.046*s,h*.96),(.034*s,h),(0,h-.012)],'cream',12); k.box(x,y+h-.01,z,.008,.03,.008,'dark',0); k.lathe(x,y+h+.012,z,[(0,0),(.017*s,.016*s),(.019*s,.034*s),(.010*s,.075*s),(0,.105*s)],'fire',8,smooth=True)
def chapel(k):
    frame(k,('stone','stone','plated'),('stone','wall'),'brass','wred',roof='walld',lamp='#ffc888',lp=6.,windows=False)
    r=k.rng; r2=random.Random(9); win=[]
    # tall windows of coloured glass, each in a stone surround
    for q in (-1,1):
        for i in range(8):
            zc=Z0+3.25+i*3.5; w,hh,yc=.86,2.12,5.30; x=q*(W-.40); win+=[(q*(W-.33),yc,zc),(w,hh,0),(-q,i+(q>0)*3,0)]
            for e in (-1,1): k.box(x,yc-hh-.05,zc+e*(w+.09),.34,2*hh-w*1.25+.10,.18,'cream',.03)
            k.box(x-q*.05,yc-hh-.26,zc,.55,.20,2*w+.55,'cream',.03)
            for e in (-1,1):
                A=np.linspace(0,math.acos(.42/1.42),8); P=[(x,yc+hh-w*1.25+math.sin(a)*1.47*w/.98,zc+e*(math.cos(a)*1.47*w-.42*w)) for a in A]
                for a,b in zip(P,P[1:]): k.beam((a[0],a[1],a[2]+e*.02),(b[0],b[1],b[2]+e*.02),.17,'cream')
            k.lathe(x-q*.03,yc+hh+.16,zc,[(0,0),(.13,.04),(.10,.16),(.05,.22),(.08,.30),(0,.40)],'brass',14,smooth=True)
            k.light(q*(W-1.5),4.4,zc,['#ff9a68','#8fb0ff','#ffc478','#9fd0b0'][(i+(q>0))%4],3.6)
        # pews with shaped ends, a rail for the books, and cushions
        for i in range(7):
            z=-5+i*2.6; x=q*4.4
            k.box(x,.39,z,5.0,.06,.56,'wood',.02); k.box(x,.0,z+.05,5.0,.39,.07,'wood',.01); k.box(x,.45,z+.27,5.0,.62,.06,'wood',.02,rx=5); k.box(x,1.06,z+.31,5.06,.07,.13,'tan',.02); k.box(x,.72,z+.40,4.9,.035,.16,'tan',.01)
            for j in range(6): k.box(x-2.05+j*.82,.50,z+.325,.66,.46,.02,'tan',.008,rx=5)
            for s_ in (-1,1):
                for h,d,zz in ((0,.74,.05),(.30,.66,.06),(.62,.40,.17)): k.box(x+s_*2.54,h,z+zz,.10,.34,d,'wood',.03)
                k.lathe(x+s_*2.54,.95,z+.22,[(0,0),(.09,0),(.06,.05),(.05,.08)],'tan',18,smooth=True); k.ball(x+s_*2.54,1.11,z+.22,.098,'tan',18)
            for j in range(5):
                if r2.random()<.5: k.box(x-2.0+j*1.0,.45,z-.02,.46,.05,.42,r2.choice(['clothr','cloths','clothc']),.02)
                if r2.random()<.45: k.box(x-1.8+j*.95,.755,z+.40,.17,.045,.13,r2.choice(['wred','slate','leafd','bronze']),.006,ry=r2.uniform(-20,20))
        # candles in wheels of brass over the pews
        for z in (-3.4,3.2,9.4):
            x=q*4.4; y=4.9
            k.lathe(x,y,z,[(.98,0),(1.06,0),(1.06,.10),(.98,.10),(.98,0)],'brass',48); k.lathe(x,y-.05,z,[(0,0),(.16,.03),(.10,.12),(.14,.22),(.05,.34),(0,.36)],'brass',18,smooth=True)
            for a in range(6): t=a*math.pi/3; k.beam((x,y+.05,z),(x+math.cos(t)*1.0,y+.05,z+math.sin(t)*1.0),.035,'brass'); k.beam((x+math.cos(t)*1.0,y+.08,z+math.sin(t)*1.0),(x,y+1.25,z),.016,'dark')
            k.box(x,y+1.2,z,.03,H-y-1.4,.03,'dark',0)
            for a in range(12): t=a*math.pi/6+.26; k.lathe(x+math.cos(t)*1.02,y+.10,z+math.sin(t)*1.02,[(0,0),(.075,.0),(.085,.025),(0,.02)],'brass',12); candle(k,x+math.cos(t)*1.02,y+.12,z+math.sin(t)*1.02,r2.uniform(.12,.19),.85)
            k.light(x,y-.2,z,'#ffbe78',5.5)
    # a long red runner up the middle, edged in gold
    k.box(0,.0,1.0,2.1,.022,22.6,'clothr',.004); [k.box(q*.93,.018,1.0,.07,.010,22.6,'brass',0) for q in (-1,1)]
    # steps, the table with its cloth, and one lamp that's never let go out
    k.box(0,0,-12.0,10.4,.20,5.2,'stone',.04); k.box(0,.20,-12.3,9.2,.20,4.6,'cream',.04); k.box(0,.40,-12.6,8.0,.20,4.0,'stone',.04)
    k.box(0,.6,-12.7,3.5,.98,1.25,'cream',.04); [k.box(-1.35+i*.9,.72,-12.05,.68,.72,.04,'stone',.02) for i in range(4)]; k.box(0,1.58,-12.7,3.9,.10,1.5,'stone',.03); k.box(0,1.685,-12.7,1.5,.015,1.54,'clothr',0); k.box(0,1.10,-11.925,1.5,.59,.015,'clothr',0); k.box(0,1.10,-11.915,1.5,.05,.012,'brass',0)
    k.lathe(0,1.70,-12.7,[(0,0),(.30,0),(.22,.06),(.08,.14),(.07,.42),(.16,.50),(.20,.56),(0,.56)],'brass',32,smooth=True); k.lathe(0,2.26,-12.7,[(.0,.0),(.10,.02),(.17,.16),(.16,.30),(.09,.40),(0,.42)],'paper',24,smooth=True); k.lathe(0,2.68,-12.7,[(.11,0),(.13,.02),(.06,.12),(0,.20)],'brass',20,smooth=True)
    for q in (-1,1):
        for i in range(6): candle(k,q*(.62+i*.21),1.68,-12.7+r2.uniform(-.40,.40),r2.uniform(.16,.44),1.1)
        # stands of candles people have lit, in three rows
        with k.at(q*3.55,.6,-11.7,-q*14):
            for t in range(3):
                k.box(0,.55+t*.22,-t*.24,1.9,.04,.22,'brass',.01); k.box(0,.0,-t*.24,.06,.56+t*.22,.06,'brass',.01)
                for i in range(9):
                    if r2.random()<.86: candle(k,-.84+i*.21,.59+t*.22,-t*.24+r2.uniform(-.03,.03),r2.uniform(.06,.24),.9)
        for z in (-10.4,): k.lathe(q*4.9,.0,z,[(0,0),(.26,0),(.20,.06),(.06,.16),(.05,.8),(.08,.86),(.05,.92),(.045,1.42),(.15,1.50),(.17,1.55),(0,1.53)],'brass',26,smooth=True); candle(k,q*4.9,1.54,z,.42,1.7)
    k.light(0,2.9,-11.2,'#ffb060',7.); k.light(-3.6,2.2,-10.8,'#ffb060',3.5); k.light(3.6,2.2,-10.8,'#ffb060',3.5)
    # the round window, with a carved ring round it
    k.lathe(0,5.75,-14.52,[(2.44,0),(2.52,.22),(2.70,.30),(2.92,.22),(3.02,.10),(3.02,0)],'cream',80,rx=90,smooth=True)
    for i in range(24): a=i*math.pi/12; k.ball(math.cos(a)*2.74,5.75+math.sin(a)*2.74,-14.23,.07,'brass',10)
    win+=[(0,5.75,-14.42),(2.46,2.46,1),(0,5,1)]
    # panelling either side of it, and hangings
    for q in (-1,1):
        for i in range(3):
            x=q*(1.0+i*1.25); k.box(x,.6,-14.45,1.12,2.0,.12,'wood',.02); k.box(x,.8,-14.37,.80,1.35,.05,'tan',.02); k.lathe(x,2.12,-14.40,[(0,0),(.40,0),(.40,.05),(0,.05)],'tan',22,rx=90)
        k.box(q*4.55,1.3,-14.42,1.15,5.6,.05,'clothr',.01); k.box(q*4.55,1.3,-14.385,.95,.10,.02,'brass',0); k.box(q*4.55,6.88,-14.38,1.4,.07,.10,'brass',.01); k.lathe(q*4.55,4.6,-14.38,[(0,0),(.34,0),(.34,.02),(.27,.02),(.27,.01),(0,.01)],'brass',30,rx=90)
    # the organ on the right
    OX,OZ=8.3,-13.3
    k.box(OX,0,OZ,5.2,1.5,1.7,'wood',.05); k.box(OX,1.5,OZ,5.4,.12,1.85,'tan',.03); [k.box(OX-2.1+i*1.05,.25,OZ+.87,.85,1.0,.04,'tan',.02) for i in range(5)]
    for i in range(23):
        u=(i-11)/11.; h=1.5+3.6*(.30+.70*abs(math.cos(u*math.pi*1.5))**.8)*(1-.12*abs(u)); rr=.095+.028*(h-1.5)/3.6; x=OX+u*2.42; z=OZ+.42-.25*abs(u)
        k.lathe(x,1.62,z,[(0,0),(.03,.0),(rr,.42),(rr,h),(rr*.82,h),(rr*.82,h-.1),(0,h-.1)],'brass' if i%2 else 'tin',18); k.box(x,2.10,z+rr*.93,rr*1.0,.13,.03,'dark',.01)
    for y in (3.0,): k.box(OX,y,OZ+.56,5.0,.12,.07,'wood',.01)
    k.box(OX,0,OZ+1.55,1.7,.86,.62,'wood',.04); k.box(OX,.86,OZ+1.62,1.5,.05,.40,'cream',.005); [k.box(OX-.70+i*.052,.905,OZ+1.55,.030,.022,.20,'dark',0) for i in range(28) if i%7 not in (2,6)]; k.box(OX,1.06,OZ+1.42,1.5,.05,.34,'cream',.005); k.box(OX,1.25,OZ+1.25,1.1,.42,.05,'tan',.01,rx=-14); k.box(OX,1.33,OZ+1.29,.52,.30,.012,'cream',0,rx=-14); k.box(OX,0,OZ+2.35,1.2,.50,.36,'wood',.03); k.light(OX,2.6,OZ+2.4,'#ffc080',4.)
    # the bell on the left, in a frame of its own, with a wheel and a rope
    BX,BZ=-8.6,-11.9
    for q in (-1,1):
        k.beam((BX+q*1.35,0,BZ+.75),(BX+q*1.05,4.3,BZ),.24,'wood'); k.beam((BX+q*1.35,0,BZ-.75),(BX+q*1.05,4.3,BZ),.24,'wood'); k.box(BX+q*1.20,1.4,BZ,.18,.18,1.1,'wood',.02)
    k.box(BX,4.2,BZ,2.9,.30,.34,'wood',.04); k.lathe(BX,2.05,BZ,[(0,.12),(.86,.12),(.98,0),(1.02,.05),(.92,.24),(.74,.60),(.62,1.10),(.52,1.45),(.30,1.66),(0,1.70)],'brass',56,smooth=True); [k.lathe(BX,2.05+y,BZ,[(rr,0),(rr+.03,.02),(rr+.03,.05),(rr,.07)],'bronze',56) for y,rr in ((.30,.885),(.95,.645),(1.05,.63))]
    k.lathe(BX,1.80,BZ,[(0,0),(.11,.05),(.13,.16),(.05,.30),(.03,1.2),(0,1.2)],'gun',18,smooth=True); k.box(BX,3.72,BZ,.34,.50,.20,'gun',.03)
    with k.at(BX+1.32,4.35,BZ,0,rz=90):
        k.lathe(0,0,0,[(.86,-.05),(.95,-.05),(.95,.05),(.86,.05),(.86,-.05)],'wood',48); [k.beam((0,0,0),(math.cos(a)*.88,0,math.sin(a)*.88),.06,'wood') for a in (i*math.pi/4 for i in range(8))]
    rod(k,[(BX+1.32,4.35,BZ+.95),(BX+1.34,2.6,BZ+1.02),(BX+1.36,1.0,BZ+1.0)],.022,'tan'); k.box(BX+1.36,.98,BZ+1.0,.07,.42,.07,'clothr',.02); k.light(BX+.6,3.0,BZ+2.0,'#ffc080',4.)
    # a font of water by the door, and flowers
    for q in (-1,1):
        k.lathe(q*2.6,0,11.6,[(0,0),(.42,0),(.36,.10),(.16,.22),(.13,.62),(.30,.78),(.50,.90),(.52,1.0),(.44,1.0),(.36,.88),(0,.84)],'cream',40,smooth=True)
        for z in (-9.6,): k.lathe(q*6.1,.0,z,[(0,0),(.20,0),(.30,.22),(.24,.52),(.17,.60),(.21,.68),(0,.62)],'copper',28,smooth=True); dress.bush(k,q*6.1,.52,z,1.05,61+q,'berry' if q>0 else 'lilac'); dress.bush(k,q*6.1,.80,z,.7,71+q,'cream')
    walkpath(k,[(0,13),(0,8),(0,3),(0,-2),(0,-7),(-1.8,-8.6),(-5.6,-8.2),(-8.6,-5),(-8.6,0),(-8.6,5),(-8.6,10),(-4,12.6),(4,12.6),(8.6,10),(8.6,4),(8.6,-3),(6.4,-8.2),(1.8,-8.6)])
    cams(k,[[(-.9,2.5,12.4),(.2,3.6,-12)],[(-8.4,2.3,3.6),(2.4,2.5,-13.4)],[(2.6,2.5,-7.4),(9.4,2.9,-13.2)],[(1.3,2.1,-6.8),(-8.8,2.6,-12.2)],[(1.2,2.7,-9.4),(-3.0,2.6,9)]])
    glows(k,[(0,2.45,-12.6),(-3.55,1.5,-11.7),(3.55,1.5,-11.7),(-1.2,2.1,-12.6),(1.2,2.1,-12.6)])
    hard(k,'window',win); hard(k,'water',[(q*2.6 if a==0 else .43,.955 if a==0 else 0,11.6 if a==0 else 0) for q in (-1,1) for a in (0,1)])
# ---------------------------------------------------------------- archive: stacks of books, ladders, a globe
def openbook(k,x,y,z,ry,s=1.,m='wred'):
    """a book left open: covers, and pages that rise to the spine"""
    with k.at(x,y,z,ry,sc=s):
        k.box(0,0,0,.50,.012,.36,m,.004)
        for q in (-1,1):
            P=[];n=7
            for i in range(n):
                u=i/(n-1.); xx=q*u*.235; yy=.016+.040*math.sin(min(1,u*2.2)*math.pi*.5)*(1-u*.55)
                for zz in (-.165,.165): P.append((xx,yy,zz))
            f=[]
            for i in range(n-1): b=i*2; f+=[(b,b+1,b+3),(b,b+3,b+2)] if q<0 else [(b,b+3,b+1),(b,b+2,b+3)]
            P=np.array(P); f=np.array(f); nn=np.tile([q*.08,1.,0],(len(P),1)); 
            if np.cross(P[f[0][1]]-P[f[0][0]],P[f[0][2]]-P[f[0][0]])[1]<0: f=f[:,::-1]
            k.add(P,nn,f,'cream'); [k.box(q*.125,.046-.0012*t,-.13+t*.030,.17*(1 if t%4 else .6),.002,.006,'slate',0) for t in range(9)]
def book(k,x,y,z,f,d,w,h,m,gilt):
    """a book on a shelf, seen from the front: a rounded spine, its top, and as much of its sides as can show past a shorter neighbour"""
    X=x+f*d; c=.012+w*.10; P=[];N=[];I=[]; A=(-1.,-.5,0,.5,1.)
    for a in A:
        px=X-f*c*a*a; pz=z+w/2+a*w/2; n=np.array([f*1.,0,a*1.1]); n/=np.linalg.norm(n)
        for yy in (y,y+h): P.append((px,yy,pz)); N.append(n)
    I+=[(q*2,q*2+1,q*2+3) for q in range(4)]+[(q*2,q*2+3,q*2+2) for q in range(4)]
    b=len(P); P+=[(X-f*c,y+h,z),(X,y+h,z+w/2),(X-f*c,y+h,z+w),(X-f*.20,y+h,z+w),(X-f*.20,y+h,z)]; N+=[(0,1.,0)]*5; I+=[(b,b+1,b+2),(b,b+2,b+3),(b,b+3,b+4)]
    for zz,s_ in ((z,-1.),(z+w,1.)): b=len(P); P+=[(X-f*c,y,zz),(X-f*c,y+h,zz),(X-f*.20,y+h,zz),(X-f*.20,y,zz)]; N+=[(0,0,s_)]*4; I+=[(b,b+1,b+2),(b,b+2,b+3)]
    P=np.array(P); N=np.array(N,float); I=np.array(I); g=np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]]); bad=(g*N[I[:,0]]).sum(1)<0; I[bad]=I[bad][:,::-1]; k.add(P,N,I,m)
    if gilt:
        for yy,hh in ((.72,.045),(.18,.016),(.90,.010)):
            q=[(X-f*(c*a*a-.0015),y+h*yy+e,z+w/2+a*w*.5) for a in (-.8,0,.8) for e in (0,hh)]; q=np.array(q); t=np.array([(0,1,3),(0,3,2),(2,3,5),(2,5,4)]); g=np.cross(q[t[:,1]]-q[t[:,0]],q[t[:,2]]-q[t[:,0]]); t=np.where((g[:,0]*f<0)[:,None],t[:,::-1],t); k.add(q,np.tile([f*1.,0,0],(6,1)),t,'brass' if m not in('tan','cream') else 'wred')
def chair(k,x,z,ry,seatc='clothr'):
    """a wooden chair with a slatted back and a cushion. whoever sits in it faces +z before it's turned"""
    with k.at(x,0,z,ry):
        k.box(0,.42,0,.50,.05,.48,'wood',.015); k.box(0,.465,.01,.44,.035,.42,seatc,.015)
        for q in (-1,1): k.box(q*.21,0,.20,.05,.42,.05,'wood',.008); rod(k,[(q*.21,0,-.23),(q*.21,.45,-.20),(q*.20,1.05,-.29)],.026,'wood'); k.box(q*.21,.17,0,.03,.03,.40,'wood',0)
        for y in (.66,.98): k.box(0,y,-.235-(y-.45)*.12,.42,.07,.03,'wood',.008,rx=-8)
        [k.box(e*.10,.70,-.26,.035,.30,.018,'wood',0,rx=-8) for e in (-1,0,1)]
def reading(k,x,y,z):
    """a brass lamp with a green glass shade"""
    k.lathe(x,y,z,[(0,0),(.11,0),(.10,.02),(.03,.035),(.016,.06),(.016,.34),(.03,.36),(0,.37)],'brass',26,smooth=True)
    with k.at(x,y+.37,z,0,rz=90): k.lathe(0,-.21,0,[(0,0),(.075,.0),(.085,.02),(.085,.40),(.075,.42),(0,.42)],'greenl',24)
    k.box(x,y+.285,z,.34,.012,.11,'lamp',0); k.light(x,y+.18,z,'#ffd590',1.7); k.beam((x+.06,y+.33,z+.05),(x+.06,y+.24,z+.05),.006,'brass')
def archive(k):
    frame(k,('plank','wood','plank','plank'),('wood','wall'),'brass','winh',roof='wood',lamp='#ffd8a0',lp=10.)
    r=k.rng; r2=random.Random(57); bc=['clothr','clothc','green','tblue','wred','tan','orange','wolive','navy','plum','cream']
    k.box(0,.0,-.5,3.9,.018,23.5,'clothr',.004); [k.box(q*1.78,.016,-.5,.10,.008,23.5,'brass',0) for q in (-1,1)]; [k.box(q*1.58,.016,-.5,.04,.008,23.5,'brass',0) for q in (-1,1)]
    for q in (-1,1):
        rod(k,[(q*3.72,5.15,-13.6),(q*3.72,5.15,12.4)],.030,'brass')
        for i in range(5):
            z=-11.5+i*5.4
            for s_ in (-1,1):
                xx=q*(4.4+(s_+1)*2.0); k.box(xx,0,z,.86,.16,4.05,'wood',.02); k.box(xx,.1,z,.10,5.5,4.0,'wood',.01); k.box(xx,5.55,z,1.10,.10,4.22,'wood',.02); k.box(xx,5.65,z,1.02,.12,4.14,'tan',.03); k.box(xx,5.77,z,1.14,.06,4.26,'wood',.02)
                for e in (-1,1): k.box(xx,.1,z+e*1.98,.98,5.5,.13,'wood',.02); k.box(xx-q*.50,1.45,z+e*1.98,.02,.12,.09,'brass',.004); [k.box(xx+f*.38,.2,z+e*2.055,.05,5.2,.02,'tan',.005) for f in (-1,1)]; k.box(xx,2.3,z+e*2.06,.34,.44,.02,'brass',.006); k.box(xx,2.34,z+e*2.072,.27,.35,.01,'cream',0)
                for f in (-1,1):
                    for b in range(6):
                        y=.20+b*.88; k.box(xx+f*.24,y-.05,z,.42,.05,3.9,'plank',.004); zz=z-1.88
                        while zz<z+1.78:
                            w=r2.uniform(.045,.115); hh=r2.uniform(.42,.70); lean=0
                            if r2.random()<.045: zz+=r2.uniform(.12,.3); continue
                            c=r2.choice(bc); dd=r2.uniform(.24,.31); book(k,xx+f*.10,y,zz,f,dd,w,hh,c,r2.random()<.42)
                            zz+=w+.006
                # a little lamp to see the backs by
                if s_<0:
                    for e in (-1,1): rod(k,[(xx-q*.48,5.70,z+e*1.0),(xx-q*.78,5.86,z+e*1.0),(xx-q*.98,5.74,z+e*1.0)],.018,'brass'); k.lathe(xx-q*1.0,5.60,z+e*1.0,[(.15,0),(.13,.05),(.06,.12),(0,.14)],'brass',22); k.lathe(xx-q*1.0,5.60,z+e*1.0,[(0,0),(.09,0),(.09,.02),(0,.02)],'lamp',14); k.light(xx-q*1.15,5.15,z+e*1.0,'#ffd79a',1.7)
        # ladders that run on the rail
        for z,l in ((-8.8,0),(-.2,1),(7.4,0)):
            for e in (-.24,.24): rod(k,[(q*3.02,.10,z+e),(q*3.74,5.22,z+e)],.032,'tan')
            for t in range(14): u=(t+.7)/14.6; k.box(q*(3.02+.72*u),.10+5.1*u,z,.055,.028,.50,'tan',.004)
            for e in (-.24,.24): k.lathe(q*3.02,.07,z+e,[(0,-.02),(.07,-.02),(.07,.02),(0,.02)],'brass',18,rx=90); k.box(q*3.75,5.12,z+e,.07,.13,.05,'brass',.01)
    # long tables with leather tops, chairs down both sides, lamps, and whatever people have got out
    for i in range(4):
        z=-9+i*5.4
        k.box(0,.76,z,2.2,.07,3.2,'wood',.02); k.box(0,.828,z,1.86,.006,2.86,'leafd',0); k.box(0,.66,z,1.9,.11,2.9,'wood',.01)
        for a in (-1,1):
            for b in (-1,1): k.lathe(a*.88,0,z+b*1.38,[(0,0),(.07,0),(.085,.05),(.05,.12),(.075,.30),(.05,.52),(.08,.60),(.08,.68),(0,.68)],'wood',18,smooth=True)
        for e in (-1,1): reading(k,0,.83,z+e*.82)
        for a in (-1,1):
            for b in (-.85,.85): chair(k,a*1.52,z+b,-90*a)
        for t in range(3): openbook(k,r2.choice((-1,1))*r2.uniform(.48,.72),.835,z+(-1.1,.05,1.15)[t]+r2.uniform(-.12,.12),90+r2.uniform(-24,24),1.,r2.choice(['wred','navy','leafd','bronze']))
        for t in range(3):
            x=r2.uniform(-.55,.55); zz=z+(-.4,.35,1.38)[t]; y=.834
            for u in range(r2.randint(2,5)): h=r2.uniform(.035,.075); k.box(x+r2.uniform(-.02,.02),y,zz,.26,h,.36,r2.choice(bc),.006,ry=r2.uniform(-14,14)); y+=h
        k.lathe(.22,.83,z-.1,[(0,0),(.045,0),(.05,.05),(.022,.07),(.022,.09),(0,.09)],'gun',16); k.beam((.22,.90,z-.1),(.30,1.10,z-.16),.010,'cream')
    # brass lamps down the middle
    for z in (-6.3,-.9,4.5,9.9):
        k.box(0,6.0,z,.035,H-6.1,.035,'brass',0); k.lathe(0,5.62,z,[(0,0),(.10,.04),(.06,.14),(.12,.24),(.04,.40),(0,.42)],'brass',24,smooth=True)
        for a in range(5): t=a*1.2566+z; rod(k,[(0,5.80,z),(math.cos(t)*.45,5.62,z+math.sin(t)*.45),(math.cos(t)*.80,5.74,z+math.sin(t)*.80)],.024,'brass'); k.lathe(math.cos(t)*.80,5.76,z+math.sin(t)*.80,[(0,0),(.08,.02),(.155,.12),(.165,.22),(.12,.32),(.07,.36),(0,.36)],'glow',20,smooth=True)
        k.light(0,5.2,z,'#ffcf90',6.5)
    # the globe at the end of the room, land and sea, in a brass ring you can turn
    gy,gz,R_=2.55,-12.6,1.28; k.lathe(0,0,gz,[(0,0),(1.25,0),(1.25,.10),(1.10,.16),(1.10,.24),(0,.24)],'wood',56)
    for i in range(4): a=i*math.pi/2+.785; c,s_=math.cos(a),math.sin(a); rod(k,[(c*.98,.24,gz+s_*.98),(c*.62,.75,gz+s_*.62),(c*.95,1.55,gz+s_*.95),(c*1.52,2.45,gz+s_*1.52)],.065,'wood',t1=.05)
    k.lathe(0,gy-.06,gz,[(1.42,0),(1.66,0),(1.66,.07),(1.42,.07),(1.42,0)],'wood',72); k.lathe(0,gy+.012,gz,[(1.44,0),(1.62,0),(1.62,.006),(1.44,.006)],'brass',72); tor(k,0,0,0,.001,.0005,'dark',6,4)
    t=np.linspace(0,math.pi,49); a=np.linspace(0,2*math.pi,97); T_,A_=np.meshgrid(t,a,indexing='ij'); d=np.stack([np.sin(T_)*np.cos(A_),np.cos(T_),np.sin(T_)*np.sin(A_)],-1).reshape(-1,3); rg=np.random.default_rng(5); h=np.zeros(len(d))
    for f in (1.6,3.1,6.,11.): b=rg.standard_normal((7,3)); h+=1./f*sum(np.sin(d@q*f+i*1.7) for i,q in enumerate(b))/2.2
    I=[]
    for i in range(48):
        for j in range(96): b=i*97+j; I+=[(b,b+1,b+98),(b,b+98,b+97)]
    with k.at(0,gy,gz,20,rz=23): k.add(d*R_,d,np.array(I),'cream')
    land=np.clip((h-.10)*9,0,1)[:,None]; col=np.array(M['tblue'][0])*(.55+.30*np.clip(-h,0,1))[:,None]*(1-land)+(np.array(M['tan'][0])*(.75+.5*np.clip(h,0,1))[:,None]*(1-np.clip(h-.5,0,1)[:,None])+np.array(M['leafd'][0])*np.clip(.5-np.abs(h-.35),0,1)[:,None]*.9)*land
    grid_=np.minimum(np.abs((T_.ravel()/math.pi*12+.5)%1-.5)/12*math.pi,np.abs((A_.ravel()/2/math.pi*24+.5)%1-.5)/24*2*math.pi*np.sin(T_.ravel())); k.C[-1]=np.clip(col*np.where(grid_<.004,.55,1.)[:,None],0,1)
    with k.at(0,gy,gz,20,rz=23): tor(k,0,0,0,R_+.075,.030,'brass',72,8,rx=90); k.lathe(0,R_+.02,0,[(0,0),(.05,0),(.05,.10),(.02,.14),(0,.14)],'brass',14)
    k.light(-1.8,3.9,-10.6,'#ffdcaa',4.); k.light(1.9,2.2,-10.4,'#ffdcaa',3.)
    # the five galaxies on the end wall, painted by somebody who took their time
    k.box(0,3.9,-14.50,8.6,4.2,.08,'wood',.03); k.box(0,4.05,-14.44,8.3,3.9,.04,'navy',0)
    for gi,(gx,gy_,gs,m) in enumerate(((-2.75,6.7,.95,'winh'),(.1,7.0,.74,'tblue'),(2.75,6.4,.86,'tan'),(-1.5,5.0,.80,'orange'),(1.75,4.9,.92,'red'))):
        k.lathe(gx,gy_,-14.40,[(0,0),(gs*.10,0),(gs*.10,.012),(0,.012)],'brass',18,rx=90)
        for arm in range(2):
            for i in range(46): u=i/45.; a_=arm*math.pi+u*7.0+gi; q=gs*(.10+.86*u); sz=r2.uniform(.018,.05)*(1.15-u*.6); k.box(gx+math.cos(a_)*q+r2.uniform(-.03,.03),gy_+math.sin(a_)*q*.62+r2.uniform(-.03,.03),-14.405,sz,sz,.008,m if i%3 else 'cream',0,rz=45)
    for i in range(5): a_,b_=((-2.75,6.7),(.1,7.0),(2.75,6.4),(1.75,4.9),(-1.5,5.0))[i:i+2] if i<4 else ((-1.5,5.0),(-2.75,6.7)); [k.box(a_[0]+(b_[0]-a_[0])*t_,a_[1]+(b_[1]-a_[1])*t_,-14.405,.05,.012,.006,'brass',0,rz=math.degrees(math.atan2(b_[1]-a_[1],b_[0]-a_[0]))) for t_ in np.linspace(.30,.70,7)]
    walkpath(k,[(-2.55,12.8),(-2.55,8.6),(-2.55,5.5),(-2.55,.5),(-2.55,-4.5),(-2.3,-10.6),(0,-11.0),(2.3,-10.6),(2.55,-4.5),(2.55,.5),(2.55,5.5),(2.55,10),(0,11.6)])
    cams(k,[[(2.6,1.8,-9),(0,2.6,-13)],[(2.6,1.7,4),(4.4,2.5,0)],[(0,2.4,13),(0,2,-8)],[(-2.6,1.6,5),(-4.4,2.4,1)],[(-6.4,2.0,-3),(-6.4,2.5,-11)]])
    glows(k,[(0,1.15,-9+i*5.4+e*.82) for i in range(4) for e in (-1,1)])
# ---------------------------------------------------------------- the gun battery: one enormous breech, shells and a crew
def shell(k,x,y,z,d,tip='red',s=1.):
    """a shell lying on its side with its nose towards d: brass case with a rim, copper band, dark nose and a painted ring that says what sort it is"""
    with k.at(x,y,z,0,rz=-90*d):
        k.lathe(0,0,0,[(0,0),(.200*s,0),(.200*s,.025*s),(.165*s,.035*s),(.168*s,.06*s),(.176*s,.09*s),(.172*s,.52*s),(.150*s,.58*s),(.150*s,.62*s)],'brass',26); k.lathe(0,0,0,[(.150*s,.62*s),(.166*s,.63*s),(.166*s,.675*s),(.150*s,.685*s)],'copper',26); k.lathe(0,0,0,[(.150*s,.685*s),(.152*s,.72*s),(.152*s,.77*s)],tip,26)
        k.lathe(0,0,0,[(.152*s,.77*s),(.148*s,.86*s),(.128*s,.97*s),(.092*s,1.08*s),(.045*s,1.16*s),(0,1.19*s)],'gun',26,smooth=True); k.cyl(0,-.012*s,0,.045*s,.02*s,'copper',12)
def rivets_(k,x,y,z,w,n,m='steel'):
    for i in range(n): k.ball(x-w/2+w*i/(n-1),y,z,.035,m,6)
def battery(k):
    frame(k,('hulld','plated','hulld','asphalt'),('walld','gun'),'gun','wind',roof='hulld',lamp='#ffd0a0',lp=7.,dark=((-1,0),(-1,1),(-1,2),(-1,4),(1,0)))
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
    # her name, on a plate where the crew can pat it
    with k.at(0,4.75,-4,0,rx=-38):
        k.box(0,1.55,1.10,1.36,.60,.08,'brass',.03); k.box(0,1.62,1.145,1.24,.46,.03,'dark',.01); chalk(k,'MAUD',-.40,1.70,1.17,.30,r,'brass'); [k.cyl(e*.60,1.61+f*.38,1.14,.03,.03,'steel',8,rx=90) for e in (-1,1) for f in (.12,.98)]
    TIP=['red','red','yellow','teal']
    # shells, in racks to the ceiling down the left, and more at the far end of the right
    for q,zs in ((-1,(-12.2,-8.6,-5.0,3.0)),(1,(-12.2,))):
        for z in zs:
            x=q*(W-1.45); t_=TIP[int(abs(z*7))%4]; k.light(q*(W-3.4),3.9,z,'#ffd2a0',3.4); k.light(q*(W-3.2),1.5,z+.6,'#ffd2a0',2.2)
            for b in range(4):
                y=.34+b*1.02; k.box(x,y,z,1.28,.07,3.2,'gun',.01); k.box(x-q*.62,y+.07,z,.05,.12,3.2,'steel',.01)
                for c in range(7):
                    zz=z-1.38+c*.46
                    for e in (-.42,.18): k.box(x+q*e,y+.07,zz,.10,.06,.40,'wood',.01)
                    if (b+c)%9!=5: shell(k,x+q*.60,y+.29,zz,-q,t_)
            for e in (-1,1):
                for t in (-1,1): k.box(x+e*.60,0,z+t*1.62,.10,4.5,.10,'dark',.01)
                k.beam((x+e*.60,.1,z-1.62),(x+e*.60,4.4,z+1.62),.03,'dark') if e==q else 0
            k.box(x-q*.66,4.44,z,.06,.34,1.1,'cream',.01); 
            with k.at(x-q*.70,4.50,z,-90*q): chalk(k,('AP','HE','HOT','DUD','ODD')[int(abs(z))%5],-.30,.03,.0,.22,r,'dark')
    # the trolley that brings them, on rails from the racks to the breech
    for z in (.78,1.62): k.box(-5.9,.0,z,8.0,.07,.09,'steel',.01)
    for i in range(14): k.box(-9.6+i*.58,.0,1.2,.16,.035,1.2,'wood',.01)
    TX=-5.0; k.box(TX,.32,1.2,1.9,.16,1.0,'yellow',.03); [k.cyl(TX+e*.62,.21,1.2+f*.42,.20,.09,'gun',24,rx=90) for e in (-1,1) for f in (-1,1)]; [k.box(TX+e*.55,.48,1.2,.14,.24,.86,'gun',.02) for e in (-1,1)]
    shell(k,TX-.80,.92,1.2,1,'red',1.45); rod(k,[(TX-1.0,.4,1.6),(TX-1.35,1.15,1.6),(TX-1.35,1.15,.8),(TX-1.0,.4,.8)],.03,'steel')
    # the crane over it, with the next one already on the hook
    for q in (-1,1): k.box(-5.0+q*2.2,H-1.35,-.2,.24,.34,15.5,'gun',.03)
    k.box(-5.0,H-1.05,1.8,5.2,.36,.7,'yellow',.05); k.box(-5.0,H-.75,1.8,1.0,.42,.9,'rust',.05); [k.box(-5.0+e*2.45,H-1.02,1.8,.10,.30,.74,'black',0) for e in (-1,1)]
    k.box(-5.0,4.6,1.8,.05,H-5.6,.05,'dark',0); k.box(-5.0,4.34,1.8,.30,.30,.24,'yellow',.03)
    for e in (-.55,.55): k.beam((-5.0,4.38,1.8),(-5.0+e,3.66,1.8),.028,'dark'); tor(k,-5.0+e,3.40,1.8,.25,.035,'clothr',28,8,rz=90)
    shell(k,-5.85,3.40,1.8,1,'yellow',1.45)
    # the hatch they come up by from the magazine, chain and trays, behind a rail
    HX,HZ=7.6,-12.0
    k.box(HX,0,HZ,2.9,.10,2.5,'gun',.02); k.box(HX,.10,HZ,1.9,.02,1.6,'black',0); [k.box(HX+e*1.18,.10,HZ-1.0+i*.29,.20,.012,.15,'yellow' if i%2 else 'black',0) for e in (-1,1) for i in range(8)]
    for e in (-1,1):
        k.box(HX+e*.86,.1,HZ-.5,.16,5.9,.16,'yellow',.02); [k.box(HX+e*.72,.3+t*.30,HZ-.5,.05,.18,.05,'steel',.01) for t in range(19)]
        k.box(HX+e*.86,.1,HZ+.75,.07,1.05,.07,'yellow',.01)
    k.box(HX,5.95,HZ-.5,2.2,.5,.6,'rust',.05); k.lathe(HX,6.2,HZ-.18,[(0,0),(.42,0),(.42,.08),(.16,.10),(.16,.18),(0,.18)],'steel',32,rx=90); k.box(HX,1.10,HZ+.75,1.8,.05,.05,'yellow',0); k.box(HX,.62,HZ+.75,1.8,.04,.04,'yellow',0)
    for t in range(3):
        y=.55+t*1.75; k.box(HX,y,HZ-.32,1.4,.07,.5,'gun',.02); k.box(HX,y+.07,HZ-.10,1.4,.10,.05,'steel',.01); shell(k,HX-.56,y+.27,HZ-.32,1,TIP[t])
    k.light(HX-1.2,2.6,HZ+1.8,'#ffd0a0',4.5); k.light(HX,.7,HZ+.4,'#ffb070',2.5)
    # the port she looks out of, in the far wall, with its shutters run back
    PW,PH,PY=3.1,1.75,6.15
    for y in (PY-PH-.22,PY+PH-.10): k.box(0,y,Z0+.62,2*PW+1.5,.36,.66,'steel',.04)
    for q in (-1,1):
        k.box(q*(PW+.30),PY-PH,Z0+.62,.46,2*PH,.66,'steel',.04); k.box(q*(PW+1.75),PY-PH-.05,Z0+.55,2.3,2*PH+.05,.34,'hulld',.05)
        for y in (.35,1.6,2.85): k.box(q*(PW+1.75),PY-PH+y,Z0+.76,2.2,.22,.10,'plated',.02); rivets_(k,q*(PW+1.75),PY-PH+y+.11,Z0+.83,2.0,9)
        for i in range(7): k.box(q*(PW+.75+i*.34),PY-PH-.42,Z0+.90,.18,.16,.05,'yellow' if i%2 else 'black',0)
        k.lathe(q*(PW+1.75),PY-PH-1.05,Z0+.56,[(0,0),(.40,0),(.40,.10),(.30,.10),(.30,.05),(0,.05)],'brass',32,rx=90); [k.box(q*(PW+1.75),PY-PH-1.07,Z0+.62,.70,.05,.05,'brass',0,rz=a*60) for a in range(3)]; rod(k,[(q*(PW+1.75),PY-PH-.70,Z0+.66),(q*(PW+1.75),PY-PH-.30,Z0+.66)],.05,'steel')
    for i in range(5): k.box(-PW+.62+i*1.24,PY-PH+.08,Z0+.88,.05,2*PH-.10,.05,'gun',0) if i in (0,4) else 0
    hard(k,'chart',[(0,PY,Z0+.60),(PW,PH,1),(0,5,1)]); k.light(0,5.6,Z0+3.0,'#8fb0ff',4.5)
    # what she has done, chalked up under it: a stroke for each, crossed off in fives
    k.box(0,1.15,Z0+.46,5.4,2.25,.10,'wood',.03); k.box(0,1.27,Z0+.53,5.16,2.0,.05,'board',.01); chalk(k,'SHE HIT',-2.35,2.62,Z0+.60,.42,r); chalk(k,'SHE DIDNT',.10,2.62,Z0+.60,.42,r); k.beam((-.12,1.36,Z0+.60),(-.12,3.12,Z0+.60),.016,'cream')
    for row in range(3):
        for five in range(4 if row<2 else 2):
            x=-2.35+five*.56; y=2.16-row*.36
            for n in range(4): k.beam((x+n*.09+r.uniform(-.01,.01),y,Z0+.60),(x+n*.09+r.uniform(-.015,.015),y+.26,Z0+.60),.016,'cream')
            k.beam((x-.06,y+.05,Z0+.60),(x+.34,y+.21,Z0+.60),.016,'cream')
    for n in range(3): k.beam((.20+n*.10,2.16,Z0+.60),(.20+n*.10,2.42,Z0+.60),.016,'cream')
    chalk(k,'TEA AT 4',.10,1.50,Z0+.60,.34,r); k.box(1.9,1.20,Z0+.60,.5,.05,.12,'wood',.01); k.box(1.8,1.25,Z0+.60,.12,.05,.05,'cream',.01); k.light(0,3.7,Z0+2.0,'#ffdcae',4.0)
    # fire control: desks along the right wall, the range clock over them, tubes to shout down
    for i,z in enumerate((-6.6,-4.2,-1.8)): console(k,10.35,z,-90,r,3+i%2); chair(k,9.35,z,90,'clothr') if i==1 else 0
    with k.at(W-.44,4.06,-4.2,-90):
        k.box(0,-.55,0,6.6,1.75,.10,'hulld',.04); k.box(0,-.62,.02,6.8,.10,.14,'brass',.02); k.box(0,1.18,.02,6.8,.10,.14,'brass',.02)
        dial(k,0,.32,.08,.74,r); dial(k,-1.55,.32,.08,.50,r); dial(k,1.55,.32,.08,.50,r); [dial(k,e*2.62,.62-.62*f,.08,.26,r) for e in (-1,1) for f in (0,1)]
        chalk(k,'RANGE',-.36,-.40,.09,.20,r); [k.box(-3.05+t*.16,-.28,.07,.08,.08,.04,('redg','winh','cyang')[t%3],.01) for t in range(3)]
    for z in (-5.4,-3.0): rod(k,[(W-.5,1.0,z),(W-.62,1.75,z),(W-1.05,1.90,z)],.055,'brass'); k.lathe(W-1.05,1.90,z,[(.05,0),(.16,.20),(.18,.22),(.17,.23),(.05,.06)],'brass',24,rz=68)
    # the plotting table, with the approaches inked on it and little ships to push about
    PX,PZ=7.6,7.4
    k.lathe(PX,0,PZ,[(0,0),(.75,0),(.80,.10),(.30,.22),(.26,.80),(1.45,.86),(1.52,.92),(1.52,1.02),(1.40,1.02),(1.40,.98),(0,.98)],'wood',56); k.lathe(PX,.985,PZ,[(0,0),(1.40,0),(1.40,.012),(0,.012)],'navy',56); [tor(k,PX,1.0,PZ,R_,.008,'brass',56,4) for R_ in (.38,.74,1.10)]; [k.box(PX,.998,PZ,2.7,.008,.010,'brass',0,ry=a*30) for a in range(6)]; k.lathe(PX,1.0,PZ,[(0,0),(.09,0),(.09,.05),(.03,.16),(0,.17)],'lamp',16)
    for a,R_,m,ry in ((.4,.9,'red',30),(.7,1.12,'red',50),(1.0,.95,'red',60),(3.4,.55,'cream',200),(3.9,.62,'cream',220),(5.2,1.05,'yellow',10)): 
        with k.at(PX+math.cos(a)*R_,1.0,PZ+math.sin(a)*R_,ry): k.box(0,0,0,.07,.045,.20,m,.012); k.box(0,.045,-.02,.045,.04,.07,m,.008)
    rod(k,[(PX+.4,1.03,PZ+1.1),(PX+1.7,1.25,PZ+1.6)],.014,'wood'); k.box(PX+.38,1.01,PZ+1.08,.22,.03,.05,'wood',.005,ry=-20); pendant(k,PX,2.75,PZ,H-.4,5.5); k.box(PX-1.05,1.02,PZ-.55,.12,.10,.12,'cream',.02)
    # where they live between times: a stove with the kettle on, cards on a crate, hammocks, tin hats on the wall
    SX,SZ=-10.6,11.8
    k.lathe(SX,0,SZ,[(0,.16),(.44,.16),(.48,.22),(.50,.95),(.46,1.02),(.40,1.05),(0,1.05)],'gun',32); [k.box(SX+math.cos(a)*.36,0,SZ+math.sin(a)*.36,.08,.18,.08,'gun',.01) for a in (.8,2.4,3.9,5.5)]; k.box(SX+.47,.42,SZ,.05,.30,.34,'dark',.02); k.box(SX+.50,.46,SZ,.02,.18,.24,'hot',0); k.tube([(SX-.15,1.0,SZ),(SX-.15,4.6,SZ),(SX-1.1,5.2,SZ)],.12,'gun',14); k.light(SX+1.0,.8,SZ-.2,'#ff8a3c',3.6)
    k.lathe(SX+.10,1.05,SZ+.05,[(0,0),(.17,0),(.19,.03),(.17,.17),(.08,.23),(.03,.24),(.03,.27),(0,.28)],'copper',28,smooth=True); rod(k,[(SX-.03,1.25,SZ+.05),(SX+.02,1.40,SZ+.05),(SX+.18,1.40,SZ+.05),(SX+.23,1.25,SZ+.05)],.014,'dark'); k.beam((SX+.24,1.14,SZ+.05),(SX+.38,1.26,SZ+.05),.035,'copper')
    CX,CZ=-7.4,10.6
    k.box(CX,0,CZ,1.05,.74,.85,'wood',.02); [k.box(CX+e*.51,.05,CZ,.04,.62,.80,'tan',.01) for e in (-1,1)]; k.box(CX,.74,CZ,1.15,.05,.95,'plank',.01)
    for x_,z_,a in ((-.3,.2,10),(-.22,.24,30),(-.14,.22,50),(.25,-.2,-20),(.33,-.22,5),(.05,0,70),(.08,.02,85)): k.box(CX+x_,.792,CZ+z_,.09,.006,.13,'cream',0,ry=a)
    for x_,z_,m in ((.40,.28,'tin'),(-.42,-.28,'tblue'),(.1,-.36,'tin')): k.lathe(CX+x_,.79,CZ+z_,[(0,0),(.05,0),(.055,.11),(.045,.11),(.04,.02),(0,.02)],m,18)
    for x_,z_,a in ((-1.05,0,90),(1.05,.05,-90),(.0,1.0,180)): chair(k,CX+x_,CZ+z_,a,'clothc')
    pendant(k,CX,2.55,CZ,H-.4,4.2,'#ffc98a')
    for n,(z0,z1,c) in enumerate(((6.0,8.9,'clothc'),(9.6,12.6,'cloths'))):
        for z in (z0,z1): k.box(-10.9+n*.0,0,z,.16,3.2,.16,'wood',.02)
        def cloth(v0,v1,u0,u1,lift,m,nv,nu):
            # hung from two ends: narrow and high there, wide and low in the middle, and cupped across
            def at(u,v): w=.05+.52*math.sin(math.pi*v)**.7; return np.array([-10.9+u*w,2.30-1.10*math.sin(math.pi*v)**.9+.30*u*u*math.sin(math.pi*v)+lift,z0+(z1-z0)*v])
            V=np.array([at(u0+(u1-u0)*a/nu,v0+(v1-v0)*b/nv) for b in range(nv+1) for a in range(nu+1)]); F=np.array([q for b in range(nv) for a in range(nu) for e in [b*(nu+1)+a] for q in ((e,e+nu+1,e+1),(e+1,e+nu+1,e+nu+2))]); N=np.zeros_like(V)
            for f in F: n=np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]]); N[f]+=n
            N/=np.linalg.norm(N,axis=1)[:,None]+1e-9
            if N[:,1].mean()<0: N=-N; F=F[:,::-1]
            k.add(V,N,F,m); k.add(V-N*.012,-N,F[:,::-1],m)
        cloth(.02,.98,-1,1,0,c,26,8); cloth(.42,.90,-.94,.94,.035,'clothr' if n else 'navy',14,8); cloth(.86,.90,-.94,.94,.05,'cream',2,8)
        with k.at(-10.9,1.50,z0+.70,0,rx=16): k.lathe(0,0,0,[(0,-.24),(.09,-.22),(.13,-.10),(.13,.10),(.09,.22),(0,.24)],'cream',16,rz=90,smooth=True)
        for e in (0,1):
            for u in (-.8,0,.8): k.beam((-10.9,2.42,z0 if e==0 else z1),(-10.9+u*.10,2.24,z0+(z1-z0)*(.03 if e==0 else .97)),.012,'tan')
    for i in range(6): 
        k.lathe(-W+.44,3.42,-1.9+i*.62,[(.24,0),(.25,.02),(.19,.06),(.17,.13),(.10,.19),(0,.21)],'tolive',24,rz=-90,smooth=True); k.box(-W+.40,3.18,-1.9+i*.62,.10,.05,.05,'brass',0)
    # the wall behind the cards: coats, tonight's watch, and a board somebody throws things at
    BZ=Z1-.42
    k.box(-8.6,1.98,BZ,3.0,.16,.08,'wood',.02)
    for i in range(6): x=-9.85+i*.50; k.beam((x,2.06,BZ-.04),(x,2.10,BZ-.16),.022,'brass'); (k.lathe(x,.98,BZ-.17,[(0,0),(.19,0),(.17,.45),(.14,.85),(.17,.98),(.06,1.12),(0,1.12)],('navy','tan','clothr','green','brownh')[i%5],14,smooth=True),k.box(x+.15,1.08,BZ-.20,.07,.72,.09,('navy','tan','clothr','green','brownh')[i%5],.03,rz=5),k.box(x-.15,1.08,BZ-.20,.07,.72,.09,('navy','tan','clothr','green','brownh')[i%5],.03,rz=-5)) if i!=3 else 0
    with k.at(-5.7,2.05,BZ-.04,180):
        k.box(0,-.62,0,1.5,1.24,.06,'wood',.02); k.box(0,-.56,.035,1.38,1.12,.02,'board',.005); chalk(k,'WATCH',-.56,.30,.055,.19,r); [(chalk(k,n_,-.56,.06-t*.20,.055,.12,r),chalk(k,h_,.16,.06-t*.20,.055,.12,r)) for t,(n_,h_) in enumerate((('IDA','8 - 12'),('BRAM','12 - 4'),('OSWIN','4 - 8')))]
    with k.at(-7.05,2.95,BZ-.05,180):
        k.lathe(0,0,0,[(0,0),(.36,0),(.36,.05),(0,.05)],'black',36,rx=90); [k.lathe(0,0,.052+t*.002,[(0,.003),(R_,.003),(R_,0),(0,0)],m,32,rx=90) for t,(R_,m) in enumerate(((.31,'cream'),(.24,'red'),(.17,'cream'),(.10,'green'),(.04,'red')))]
        for x_,y_,m in ((.05,.06,'yellow'),(-.16,.02,'teal'),(.12,-.19,'yellow')): k.beam((x_,y_,.06),(x_+.01,y_+.03,.20),.012,'steel'); k.beam((x_+.01,y_+.03,.18),(x_+.016,y_+.045,.25),.034,m)
    k.light(-7.4,3.4,12.9,'#ffd0a0',3.4)
    # lockers, fire buckets, and the bell nobody wants to hear
    for i in range(5): z=9.6+i*.86-3.2*0; k.box(W-.80,0,z+.8,.72,2.35,.80,'tolive' if i%2 else 'wolive',.03); k.box(W-1.17,.10,z+.8,.03,2.15,.70,'green',.01); [k.box(W-1.19,1.80+t*.07,z+.8,.02,.025,.34,'dark',0) for t in range(4)]; k.box(W-1.20,1.15,z+1.06,.03,.14,.05,'brass',.005)
    k.box(W-.42,2.05,2.6,.10,.16,3.4,'wood',.02)
    for i in range(5): z=1.25+i*.68; k.lathe(W-.72,1.42,z,[(0,0),(.13,0),(.19,.34),(.205,.35),(.195,.37),(.12,.02),(0,.02)],'red',24); rod(k,[(W-.72,1.78,z-.19),(W-.72,2.03,z),(W-.72,1.78,z+.19)],.012,'steel')
    k.lathe(W-.45,5.0+.55,1.2,[(.34,0),(.36,.02),(.33,.10),(.24,.20),(.10,.26),(0,.27)],'brass',32,rz=90,smooth=True); k.box(W-.52,5.42,1.2,.2,.10,.10,'dark',.01)
    for q in (-1,1):
        for i in range(4): k.box(q*(W-.6),6.2,-12+i*7,.3,.3,.3,'redg',.02); k.light(q*(W-1.2),6.0,-12+i*7,'#ff3a20',1.3)
        k.tube([(q*(W-.55),7.75,-14.2),(q*(W-.55),7.75,14.2)],.16,'copper' if q<0 else 'tsteel',14); k.tube([(q*(W-.95),7.95,-14.2),(q*(W-.95),7.95,14.2)],.10,'gun',12)
        [k.lathe(q*(W-.55),7.75,-11.5+j*3.5,[(.16,-.05),(.22,-.05),(.22,.05),(.16,.05)],'brass',20,rx=90) for j in range(8)]
    k.light(0,6.5,-1.0,'#ffd0a0',8.); k.light(5.4,3.4,3.4,'#ffd8b0',5.5); k.light(8.2,3.0,-4.2,'#ffd8b0',4.5); k.light(-6.4,3.2,5.6,'#ffd0a0',4.5); k.light(-6.2,3.0,-9.6,'#ffd0a0',4.5)
    walkpath(k,[(-3.0,13),(-3.0,8),(-5.8,4.6),(-7.8,-.6),(-7.8,-7),(-5.6,-11),(0,-11.8),(4.6,-10.8),(7.6,-7),(7.6,-1),(5.8,4.0),(4.4,8),(3.0,13)])
    cams(k,[[(6.6,2.6,5.2),(0,4.0,-4.2)],[(-2.4,2.3,6.2),(-8.6,1.6,-3.0)],[(0,2.2,10.2),(0,4.4,-4)],[(3.6,2.3,2.6),(10.4,2.2,-4.0)],[(-7.6,2.0,-10.5),(0,5.6,-4.6)],[(-3.4,2.2,6.6),(-9.6,1.1,11.2)],[(4.2,2.5,-7.4),(-1.2,3.6,-14.5)]])
    glows(k,[(0,1.5,-1.1),(SX+.6,.55,SZ),(-11.4,6.35,-12),(11.4,6.35,-12),(-11.4,6.35,-5),(11.4,6.35,-5),(-11.4,6.35,2),(11.4,6.35,2)])
# ---------------------------------------------------------------- observatory: a brass telescope on a gear, an orrery over it, charts on every table
def observatory(k):
    frame(k,('plated','wood','plated','slate'),('wblue','slate'),'brass','wblue',roof='wblue',lamp='#d6deee',lp=8.5,windows=False,door='wblue')
    r=k.rng; ch_=[(0,4.7,Z0+.58),(1.68,3.68,1),(0,2,1)]
    # star maps in the walls where the windows would be
    for q in (-1,1):
        for i in range(8):
            zc=Z0+3.25+i*3.5; ch_+=[(q*(W-.36),5.4,zc),(1.32,1.80,0),(-q,i*1.7+(q>0)*4.3+1,0)]
            for e in (-1.4,1.4): k.box(q*(W-.42),3.5,zc+e,.14,3.8,.12,'brass',.02)
            for e in (3.5,7.25): k.box(q*(W-.42),e,zc,.14,.12,2.9,'brass',.02)
            rod(k,[(q*(W-.45),7.42,zc),(q*(W-.85),7.62,zc),(q*(W-1.25),7.46,zc)],.022,'brass'); k.lathe(q*(W-1.27),7.30,zc,[(.17,0),(.15,.05),(.06,.13),(0,.15)],'brass',22); k.lathe(q*(W-1.27),7.30,zc,[(0,0),(.10,0),(.10,.02),(0,.02)],'lamp',14); k.light(q*(W-1.6),6.7,zc,'#ffd9a0',2.0)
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
    for q in (-1,1): k.box(q*1.85,.6,Z0+.55,.35,8.1,.5,'brass',.04)
    for y in (2.6,4.6,6.6): k.box(0,y,Z0+.66,3.5,.07,.08,'brass',.01)
    k.box(0,.75,Z0+.62,4.4,.22,.5,'brass',.03)
    k.light(0,5,Z0+2.5,'#90b0ff',7.); [k.light(q*3.2,2.6,-5.5+e*3.0,'#ffd8a0',3.2) for q in (-1,1) for e in (-1,1)]; [pendant(k,q*8.0,3.4,-9+i*5.8,H-.4,3.6,'#ffd9a6') for q in (-1,1) for i in range(4)]; hard(k,'chart',ch_)
    walkpath(k,[(-5.9,13),(-5.9,8),(-5.9,3),(-6.3,-3),(-6.3,-9),(-4.6,-12.2),(0,-12.8),(4.6,-12.2),(6.3,-9),(6.3,-3),(5.9,3),(5.9,8),(5.9,13),(2.5,11.5),(-2.5,11.5)])
    cams(k,[[(5.6,2.0,6.5),(-.4,3.6,-5.5)],[(5.6,2.4,1.5),(0,4.6,-6.5)],[(0,2.2,13.6),(0,4.4,2)],[(-5.8,1.8,9),(0,5.8,7)],[(-5.8,2.6,0),(0,4.5,-6)]])
    glows(k,[(0,6.1,7.5)])
# ---------------------------------------------------------------- water, and what goes with it
def lantern(k,x,y,z,m='paper',s=1.):
    """a paper lantern on its hoops: round, brightest low down where the flame is, with a tassel"""
    n=17; T=np.linspace(0,1,n); pr=[(.27*s*math.sin(math.pi*(.13+.74*t))**.62*(1+(.028 if q%2 else -.012)),(-.26+.52*t)*s) for q,t in enumerate(T)]
    a=np.linspace(0,2*math.pi,25); P=[];N=[];U=[]
    for q,(rr,yy) in enumerate(pr):
        d=np.array(pr[min(q+1,n-1)])-np.array(pr[max(q-1,0)]); ny=-d[0]/np.hypot(*d); nr=d[1]/np.hypot(*d)
        for w in a: P.append((math.cos(w)*rr,yy,math.sin(w)*rr)); N.append((math.cos(w)*nr,ny,math.sin(w)*nr)); U.append(T[q])
    I=[]
    for q in range(n-1):
        for w in range(24): b=q*25+w; I+=[(b,b+25,b+26),(b,b+26,b+1)]
    with k.at(x,y,z): k.add(np.array(P),np.array(N),np.array(I),m)
    U=np.array(U); hot=np.exp(-((U-.40)/.30)**2); rib=np.where((np.round(U*(n-1))%2)==1,1.08,.80)
    k.E[-1]=k.E[-1]*(.34+1.25*hot)*rib; k.C[-1]=np.clip(k.C[-1]*(.72+.42*hot[:,None])*np.array([1.,1.,1.])+hot[:,None]*np.array([.10,.12,.05]),0,1)
    for yy,rr in ((-.275,.125),(.245,.125)): k.lathe(x,y+yy*s,z,[(0,0),(rr*s,0),(rr*s,.035*s),(0,.035*s)],'wood',16)
    k.box(x,y-.44*s,z,.022,.17*s,.022,'clothr',0); k.ball(x,y-.30*s,z,.032*s,'brass',8)
def cliff(k,x0,x1,y1,z,seed,wet=0.):
    """a rock face in ledges, leaning back, darker and greener where it's wet"""
    r=np.random.default_rng(seed); nx=int((x1-x0)*13); ny=int(y1*13); X,Y=np.meshgrid(np.linspace(x0,x1,nx+1),np.linspace(-.1,y1,ny+1),indexing='ij')
    def wav(p,f,n=5):
        o=0
        for i in range(n): b=r.standard_normal(2); o=o+np.sin(p[0]*b[0]*f+p[1]*b[1]*f+r.uniform(0,6))
        return o/n
    warp=wav((X,Y),.8)*.7; lay=Y*1.25+warp+X*.10; f=lay-np.floor(lay); ledge=np.clip((f-.72)/.28,0,1)**2*(3-2*np.clip((f-.72)/.28,0,1))
    Z=-Y*.17-ledge*.16+.34*wav((X,Y),1.1)+.15*wav((X,Y),2.9)+.07*wav((X*.7,Y),7.)+.035*np.abs(wav((X,Y*.6),15.))
    crack=np.abs(wav((X,Y*.35),2.3)); Z-=.26*np.exp(-(crack/.045)**2); side=np.minimum(X-x0,x1-X); Z-=np.clip(.9-side,0,1)**2*.9
    P=np.stack([X,Y,z+Z],-1); du=np.gradient(P,axis=0); dv=np.gradient(P,axis=1); N=np.cross(du,dv); N/=np.maximum(np.linalg.norm(N,axis=-1,keepdims=True),1e-9); N*=np.sign(N[...,2:3].mean())
    I=[]
    for i in range(nx):
        for j in range(ny): b=i*(ny+1)+j; I+=[(b,b+ny+1,b+ny+2),(b,b+ny+2,b+1)]
    k.add(P.reshape(-1,3),N.reshape(-1,3),np.array(I),'rock')
    tone=(.80+.26*wav((X,Y),5.)+.22*np.clip(N[...,1],0,1)-.42*np.exp(-(crack/.06)**2)).reshape(-1,1); up=np.clip(N[...,1]*1.7-.55+.5*wav((X,Y),2.2),0,1).reshape(-1,1); damp=np.exp(-((X/wet)**4)).reshape(-1,1) if wet else 0
    base=k.C[-1]*tone; moss=np.array(M['leafd'][0])*(.8+.4*tone); c=base*(1-up*.72)+moss*up*.72; k.C[-1]=np.clip(c*(1-damp*.45)+np.array([0,.012,.012])*damp,0,1); k.A[-1][:,1]=np.clip(k.A[-1][:,1]-damp.reshape(-1)*.55 if wet else k.A[-1][:,1],.12,1)
    return lambda x,y: float(P[int(np.clip((x-x0)/(x1-x0)*nx,0,nx)),int(np.clip((y+.1)/(y1+.1)*ny,0,ny)),2])
def crag(k,x,y,z,s,seed):
    """a boulder with broken faces, small enough to use a dozen of"""
    r=np.random.default_rng(seed); seg=34; t=np.linspace(0,math.pi,seg//2+1); a=np.linspace(0,2*math.pi,seg+1); T_,A_=np.meshgrid(t,a,indexing='ij'); d=np.stack([np.sin(T_)*np.cos(A_),np.cos(T_),np.sin(T_)*np.sin(A_)],-1); h=np.ones(d.shape[:2])
    for o in range(13): c=r.standard_normal(3); c/=np.linalg.norm(c); q=d@c; cut=r.uniform(.60,.88); h=np.where(q*h>cut,cut/np.maximum(q,1e-3),h)
    for f in (4.,9.):
        for o in range(5): b=r.standard_normal(3); h=h+.045/f*4*np.sin(d@b*f+o)
    P=d*h[...,None]*np.array([r.uniform(.95,1.3),r.uniform(.6,.95),r.uniform(.85,1.1)])*s; N=np.cross(np.gradient(P,axis=0),np.gradient(P,axis=1)); L=np.linalg.norm(N,axis=-1,keepdims=True); N=np.where(L>1e-9,N/np.maximum(L,1e-9),d); N*=np.sign((N*d).sum(-1,keepdims=True)+1e-9)
    I=[]
    for i in range(seg//2):
        for j in range(seg): b=i*(seg+1)+j; I+=[(b,b+1,b+seg+2),(b,b+seg+2,b+seg+1)]
    with k.at(x,y+s*.35,z): k.add(P.reshape(-1,3),N.reshape(-1,3),np.array(I),'rock')
    n=N.reshape(-1,3); up=np.clip(n[:,1:2]*1.5-.6,0,1); k.C[-1]=np.clip(k.C[-1]*(.72+.30*np.clip(n[:,1:2],0,1))*(1-up*.6)+np.array(M['leafd'][0])*up*.6,0,1)
def vine_(k,x,top,at_,l,r):
    n=int(l/.15); ph=r.uniform(0,6)
    for i in range(n):
        y=top-i*.15; xx=x+math.sin(i*.4+ph)*.16; z=at_(xx,y)+.10
        for j in range(2): leaf_(k,xx+r.uniform(-.1,.1),y,z,r.uniform(-70,70),r.uniform(95,150),r.uniform(.16,.27),.12,r.choice(['leaf','leafd','leafl']))
def basin(k,x0,x1,z0,z1,top,deep,cols=('teal','tblue','teal','cream')):
    """a pool sunk in the floor, tiled all the way down, with a darker line round it at the water and a figure on the bottom"""
    r=k.rng; s=.3; nx=round((x1-x0)/s); nz=round((z1-z0)/s); sx=(x1-x0)/nx; sz=(z1-z0)/nz; cx,cz=(x0+x1)/2,(z0+z1)/2
    k.box(cx,deep-.1,cz,x1-x0+.4,.1,z1-z0+.4,'dark',0)
    for z,q in ((z0,1),(z1,-1)): k.box(cx,deep,z-q*.02,x1-x0,top-deep,.04,'dark',0)
    for x,q in ((x0,1),(x1,-1)): k.box(x-q*.02,deep,cz,.04,top-deep,z1-z0,'dark',0)
    def tile(x,y,z,ax,ay,bx,bz,n,m):
        # only the side that shows
        a=np.array([ax,0,0]) if ax else np.array([0,ay,0]); b=np.array([0,0,bz]) if bz else np.array([0,ay,0]); c=np.array([x,y,z]); p=[c-a-b,c+a-b,c+a+b,c-a+b]
        f=[(0,1,2),(0,2,3)] if np.dot(np.cross(p[1]-p[0],p[2]-p[0]),n)>0 else [(0,2,1),(0,3,2)]; k.add(np.array(p),np.tile(np.array(n,float),(4,1)),np.array(f),m)
    for i in range(nx):
        for j in range(nz):
            x=x0+(i+.5)*sx; z=z0+(j+.5)*sz; e=min(i,nx-1-i,j,nz-1-j); d=math.hypot(x-cx,(z-cz)); star=1.15+.55*math.cos(8*math.atan2(z-cz,x-cx))
            m='cream' if e==2 else 'tblue' if e in (1,3) else 'cream' if abs(d-2.45)<.17 else 'copper' if abs(d-2.05)<.15 else 'cream' if d<star else 'tblue' if d<1.9 else ('teal' if (i+j)%2 else 'tblue') if r.random()<.93 else 'cream'
            tile(x,deep+.008+r.uniform(-.003,.003),z,sx/2-.011,0,0,sz/2-.011,(0,1,0),m)
    ny=max(2,round((top-deep)/s)); sy=(top-deep)/ny
    for j in range(ny):
        for i in range(nx):
            m='cream' if j==ny-1 else 'copper' if j==ny-2 and i%2 else 'tblue' if j==ny-2 else cols[(i+j*2)%2]
            for z,q in ((z0,1),(z1,-1)): tile(x0+(i+.5)*sx,deep+(j+.5)*sy,z+q*.006,sx/2-.011,sy/2-.011,0,0,(0,0,q),m)
        for i in range(nz):
            m='cream' if j==ny-1 else 'copper' if j==ny-2 and i%2 else 'tblue' if j==ny-2 else cols[(i+j*2)%2]
            for x,q in ((x0,1),(x1,-1)): tile(x+q*.006,deep+(j+.5)*sy,z0+(i+.5)*sz,0,sy/2-.011,0,sz/2-.011,(q,0,0),m)
def ring_tiles(k,x,y,z,R):
    """little tiles laid in rings"""
    r=random.Random(3); n=int(R/.16)
    for i in range(n):
        q0=R*i/n; q1=R*(i+1)/n-.012; c=max(6,int(2*math.pi*(q0+q1)/2/.19)); m=['teal','tblue','cream','copper'][0 if i%5 in (0,2) else 1 if i%5 in (1,3) else 2]
        for j in range(c):
            a0=2*math.pi*j/c; a1=2*math.pi*(j+1)/c-.012/max(q1,.05); p=[(x+math.cos(a)*q,y,z+math.sin(a)*q) for q,a in ((q0,a0),(q1,a0),(q1,a1),(q0,a1))]
            k.add(np.array(p),np.tile([0,1.,0],(4,1)),np.array([(0,2,1),(0,3,2)]),m if r.random()<.92 else 'cream')
def lily(k,x,y,z,R,r):
    """a lily pad with its notch, turned up a little at the edge, and now and then a flower"""
    n=26; a0=r.uniform(0,6.28); A=np.linspace(.16,2*math.pi-.16,n); P=[(x,y+.004,z)]; N=[(0,1,0)]
    for q,h in ((.55,.004),(.93,.006),(1.,.03)):
        for a in A: w=1+.03*math.sin(a*7+a0); P.append((x+math.cos(a+a0)*R*q*w,y+h,z+math.sin(a+a0)*R*q*w)); N.append((-math.cos(a+a0)*.3*(q==1),1,-math.sin(a+a0)*.3*(q==1)))
    I=[(0,i+2,i+1) for i in range(n-1)]
    for b in (1,1+n):
        for i in range(n-1): I+=[(b+i,b+i+1,b+n+i+1),(b+i,b+n+i+1,b+n+i)]
    N=np.array(N,float); N/=np.linalg.norm(N,axis=1)[:,None]; k.add(np.array(P),N,np.array(I),r.choice(['leaf','leafl','leaf'])); k.C[-1]=k.C[-1]*np.concatenate([[1.25],np.full(n,1.1),np.full(n,.95),np.full(n,.75)])[:,None]
    if R>.26:
        for ring,(m,l,up) in enumerate((('cream',.15,.35),('lilac',.13,.9),('cream',.10,1.6))):
            for i in range(8):
                a=i*.785+ring*.39; d=np.array([math.cos(a),0,math.sin(a)]); s=np.array([-d[2],0,d[0]]); c=np.array([x,y+.02,z]); t=c+d*l*math.cos(up*.8)+np.array([0,l*math.sin(up*.8),0]); mid=(c+t)/2+np.array([0,.012,0])
                p=np.array([c,mid-s*l*.26,t,mid+s*l*.26]); nn=np.cross(p[3]-p[1],p[2]-p[0]); nn=nn/max(np.linalg.norm(nn),1e-9); nn=nn if nn[1]>0 else -nn; k.add(np.concatenate([p,p]),np.concatenate([np.tile(nn,(4,1)),np.tile(nn*.6+[0,.4,0],(4,1))]),np.array([(0,1,2),(0,2,3),(4,6,5),(4,7,6)]),m)
        k.ball(x,y+.055,z,.028,'yellow',8)
def tray(k,x,y,z,ry,v):
    """a wooden tray left floating: tea, or a candle, or somebody's flowers"""
    with k.at(x,y,z,ry):
        k.lathe(0,-.03,0,[(0,0),(.30,0),(.33,.07),(.305,.07),(.285,.025),(0,.025)],'wood',28)
        if v%3==0:
            k.lathe(-.08,0,.02,[(0,0),(.07,0),(.085,.05),(.06,.11),(.03,.12),(0,.125)],'copper',16); k.lathe(.13,0,.07,[(0,0),(.035,0),(.045,.06),(.038,.06),(0,.02)],'cream',12); k.lathe(.10,0,-.12,[(0,0),(.035,0),(.045,.06),(.038,.06),(0,.02)],'cream',12)
        elif v%3==1:
            for a,h in ((0,.13),(2.2,.09),(4.1,.11)): k.cyl(math.cos(a)*.1,0,math.sin(a)*.1,.035,h,'cream',10); k.lathe(math.cos(a)*.1,h,math.sin(a)*.1,[(0,0),(.012,.012),(.006,.045),(0,.055)],'fire',7)
            k.light(0,.3,0,'#ffb060',.5)
        else: dress.bush(k,0,.0,0,.42,v+5,'lilac')
# ---------------------------------------------------------------- bathhouse: a long warm pool under lanterns, tubs, a waterfall, towels
def bathhouse(k):
    X_,Za,Zb,TOP,DEEP=3.6,-9.6,6.6,.42,-.93; WL=.36
    frame(k,('stone','teal','stone','stone'),('stone','tblue'),'copper','winh',roof='wood',lamp='#ffcf98',lp=6.5,hole=(-X_-.3,X_+.3,Za-.3,Zb+.3))
    r=k.rng; r2=random.Random(4)
    # the pool: a raised edge with a step outside, tiled right down, and steps in at the near end
    for x0,x1,z0,z1 in ((-X_-.7,-X_,Za-.7,Zb+.7),(X_,X_+.7,Za-.7,Zb+.7),(-X_,X_,Za-.7,Za),(-X_,X_,Zb,Zb+.7)): k.box((x0+x1)/2,-1.2,(z0+z1)/2,x1-x0,1.2+TOP,z1-z0,'stone',.05)
    basin(k,-X_,X_,Za,Zb,TOP,DEEP)
    for i in range(4): h=(WL-.16-DEEP)*(1-i/4.); k.box(0,DEEP,Zb-.21-i*.42,3.4,h,.42,'stone',.03); k.box(0,DEEP+h-.03,Zb-.40-i*.42,3.4,.035,.05,'copper',.01)
    for q in (-1,1):
        rod(k,[(q*1.78,TOP+.05,Zb+.28),(q*1.78,TOP+.95,Zb+.2),(q*1.78,TOP+.92,Zb-.3),(q*1.78,WL+.25,Zb-1.6),(q*1.78,-.55,Zb-1.9)],.045,'copper')
        # coping in long and short stones, a dark line between them
        for i in range(27): k.box(q*(X_+.33),TOP,Za+.3+i*.6,.78,.07,.565,['cream','stone','teal'][(i*2)%3] if i%4 else 'tblue',.02)
        for i in range(12): k.box(-X_+.3+i*.6,TOP,(Za-.33 if q<0 else Zb+.33),.565,.07,.78,['cream','stone','teal'][(i*2)%3] if i%4 else 'tblue',.02)
        # lamps under the water
        for i in range(5):
            z=-8.0+i*3.2; k.cyl(q*(X_-.02),-.42,z,.17,.05,'copper',18,rz=90*q); k.cyl(q*(X_-.05),-.42,z,.125,.05,'lamp',18,rz=90*q); k.light(q*(X_-.7),-.30,z,'#a8dccd',.50)
        for i in range(7):
            z=-8.8+i*2.45; x=q*4.9
            k.lathe(x,0,z,[(0,0),(.55,0),(.55,.3),(.4,.42),(.34,.6),(.30,3.6),(.36,3.8),(.52,4.0),(.55,4.3),(0,4.3)],'cream',28); k.lathe(x,.55,z,[(.36,0),(.42,.03),(.42,.12),(.36,.15)],'copper',28); k.lathe(x,3.55,z,[(.33,0),(.4,.03),(.4,.12),(.33,.15)],'copper',28)
            for j in range(12): a=j*math.pi/6; k.beam((x+math.cos(a)*.345,.74,z+math.sin(a)*.345),(x+math.cos(a)*.312,3.52,z+math.sin(a)*.312),.035,'stone')
            if i<6: k.box(x,4.3,z+1.22,.6,.5,2.5,'stone',.05); k.box(x,4.75,z+1.22,.75,.12,2.5,'copper',.02)
    # lanterns on lines over the water, no two hung quite the same
    shine=[]
    for i in range(9):
        z=-9+i*2.0; dy=r2.uniform(-.12,.12)
        rod(k,[(-4.9,5.0,z),(-2.4,4.35+dy,z),(0,4.1+dy,z),(2.4,4.35+dy,z),(4.9,5.0,z)],.014,'dark')
        for x,y in ((-2.4,4.35),(0,4.1),(2.4,4.35)):
            x+=r2.uniform(-.25,.25); s=r2.uniform(.86,1.22); y=y+dy-.10-.27*s; k.box(x,y+.26*s,z,.02,.12,.02,'dark',0); lantern(k,x,y,z,r2.choice(['paper','paper','paperr']),s); shine.append((x,y,z))
        if i%2==0: k.light(0,3.4,z,'#ffb868',3.2)
    # the far end: a rock face with a copper trough along the top of it, and the water coming over
    at_=cliff(k,-6.4,6.4,6.6,-12.1,11,2.3)
    k.box(0,5.36,-12.55,4.7,.09,1.7,'copper',.02); k.box(0,5.4,-13.3,4.7,.5,.12,'copper',.03); [k.box(q*2.32,5.4,-12.55,.1,.42,1.7,'copper',.03) for q in (-1,1)]; [k.box(-1.8+i*1.2,5.22,-12.5,.14,.16,1.5,'bronze',.02) for i in range(4)]
    k.box(0,5.45,-12.7,4.5,.22,1.3,'dark',0)
    for i in range(15):
        x=r2.uniform(-5.6,5.6); w=r2.uniform(.30,.85)*(1 if abs(x)>2.4 else .55); z=-10.9+r2.uniform(-.5,.25)*(1 if abs(x)<4 else 1.6); crag(k,x,(.42 if abs(x)<4.2 else 0)-.12*w,z,w,70+i)
    for i in range(22):
        x=r2.uniform(2.5,6.0)*(1 if i%2 else -1); y=r2.uniform(.6,5.6); dress.bush(k,x,y-.12,at_(x,y)+.12,r2.uniform(.38,.75),200+i,'lilac' if i%5==0 else None)
    for x in (-3.3,3.3,-4.7,4.8): vine_(k,x,5.9,at_,r2.uniform(1.8,3.6),r2)
    for i,(x,z) in enumerate(((-1.2,4.9),(2.3,3.2),(-2.7,1.0),(.9,-1.9),(-1.9,-4.6),(2.6,-6.4))): tray(k,x,WL+.012,z,i*70,i)
    hard(k,'water',[(0,WL,(Za+Zb)/2),(X_,0,(Zb-Za)/2)]+[p for i in range(4) for p in ((8.5,.80,-9.5+i*5.4),(1.20,0,0))])
    hard(k,'fall',[(0,5.47,-11.72),(4.3,5.47-WL,.75)])
    hard(k,'shine',shine)
    # tubs down one side, with somebody's things beside each
    for i in range(4):
        x=8.5; z=-9.5+i*5.4
        k.lathe(x,0,z,[(0,0),(1.25,0),(1.4,1.05),(1.28,1.05),(1.13,.22),(0,.22)],'wood',40)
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
        dress.tree(k,-6.6,.45,z+2.7,2.5,.85,30+i,.9,'citrus' if i%2 else None)
        k.lathe(-6.6,0,z+2.7,[(0,0),(.42,0),(.55,.6),(.46,.6),(.4,.45),(0,.45)],'teal',30)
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
        x=-8+i; k.lathe(x,1.33,-7.55,[(0,0),(.12,0),(.19,.05),(.215,.12),(.19,.20),(.11,.26),(.03,.285),(0,.29)],'brass',26,smooth=True); k.lathe(x,1.33,-7.55,[(.205,.05),(.225,.055),(.225,.075),(.205,.08)],'bronze',26); k.box(x,1.42,-7.73,.20,.12,.05,'lamp',.01)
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
    # tonight's play. a night sky on a cloth, hills cut from board one behind another, a village with its lamps lit, a moon and some clouds on wires, and the airship coming in
    r3=random.Random(12); B=-14.45
    for i in range(14): y=1.35+i*.50; k.box(0,y,B,17,.50,.06,('navy','navy','navy','tblue')[min(3,max(0,3-i//2))] if i<6 else 'navy',0)
    def star(x,y,R,m):
        P=[(x,y,B+.07)]+[(x+math.cos(a*math.pi/5+math.pi/2)*(R if a%2==0 else R*.42),y+math.sin(a*math.pi/5+math.pi/2)*(R if a%2==0 else R*.42),B+.07) for a in range(10)]; k.add(np.array(P),np.tile([0,0,1.],(11,1)),np.array([(0,1+a,1+(a+1)%10) for a in range(10)]),m)
    for n in range(74):
        x=r3.uniform(-7.9,7.9); y=3.7+r3.uniform(0,4.2)
        if math.hypot(x-3.5,y-5.75)>1.7: star(x,y,r3.choice([.045,.055,.07,.11]),r3.choice(['winh','cream','cream']))
    def flat(pts,z,m,base=1.33,back='wood',edge=None):
        """a piece of scenery: a shape cut from board, painted on the front, with its edge showing"""
        n=len(pts); P=np.array([(x,y,z) for x,y in pts]+[(x,base,z) for x,_ in pts],float); F=[]
        for a in range(n-1): F+=[(a,n+a,n+a+1),(a,n+a+1,a+1)]
        F=np.array(F); ok=np.cross(P[F[0][1]]-P[F[0][0]],P[F[0][2]]-P[F[0][0]])[2]>0; F=F if ok else F[:,::-1]
        k.add(P,np.tile([0,0,1.],(2*n,1)),F,m); k.add(P-np.array([0,0,.05]),np.tile([0,0,-1.],(2*n,1)),F[:,::-1],back)
        for a in range(n-1): k.beam((pts[a][0],pts[a][1],z-.025),(pts[a+1][0],pts[a+1][1],z-.025),.05,edge or back)
    X=np.linspace(-8.3,8.3,60)
    peak=lambda x,c: max(0,1-abs(x-c[0])/c[1])*c[2]
    M=[(-6.6,2.9,2.5),(-3.6,2.2,1.9),(-.9,2.6,2.25),(2.2,1.9,1.4),(5.0,2.6,2.0),(7.8,2.2,2.3)]
    top=lambda x: 2.35+max(peak(x,c) for c in M)+.10*math.sin(x*7.3)+.06*math.sin(x*17)
    flat([(x,top(x)) for x in X],-14.0,'tblue',edge='slate')
    for c in M:
        # snow, painted on by somebody who enjoyed it
        q=np.linspace(-1,1,9); T=[(c[0]+t*c[1]*.26,top(c[0]+t*c[1]*.26)-.03) for t in q]; L=[(c[0]+t*c[1]*.24,2.35+c[2]*(.72+(.09 if a%2 else -.07))) for a,t in enumerate(q)]
        P=np.array([(x,y,-13.985) for x,y in T+L]); F=[]
        for a in range(8): F+=[(a,9+a,10+a),(a,10+a,a+1)]
        k.add(P,np.tile([0,0,1.],(18,1)),np.array(F),'cream')
    for z,m,a0,a1,h,ph,e in ((-13.35,'teal',.62,.23,2.55,.4,'slate'),(-12.75,'leafd',.50,.31,2.12,2.1,'leafd'),(-11.95,'green',.34,.42,1.78,4.4,'leafd')):
        f=lambda x: h+a0*math.sin(x*a1+ph)+.12*math.sin(x*1.35+ph*2); flat([(x,f(x)) for x in X],z,m,edge=e)
        for n in range(15 if z<-12.5 else 9):
            x=r3.uniform(-8,8); y=f(x)-.06
            if z>-12.5 and abs(x)<5.6: continue
            t=r3.uniform(.32,.55)*(1.25 if z>-12.9 else 1)
            for q in range(3): w=t*(.42-.10*q); yy=y+t*(.18+q*.30); k.add(np.array([(x-w,yy,z+.03+q*.004),(x+w,yy,z+.03+q*.004),(x,yy+t*.52,z+.03+q*.004)]),np.tile([0,0,1.],(3,1)),np.array([(0,1,2)]),('leafd','leaf','leafd')[q])
            k.box(x,y-.02,z+.02,.05*t/.4,t*.24,.012,'brownh',0)
    # the village
    for x,y,w,h_,m,c in ((-1.9,2.30,.62,.52,'cream','rust'),(-1.15,2.42,.50,.66,'tan','clothr'),(-.55,2.36,.58,.46,'cream','rust'),(.15,2.44,.52,.60,'clothc','brownh'),(.85,2.30,.66,.50,'cream','clothr'),(1.55,2.20,.50,.44,'tan','rust')):
        z=-12.68+abs(x)*.01; k.box(x,y,z,w,h_,.05,m,.004); k.add(np.array([(x-w*.62,y+h_,z+.035),(x+w*.62,y+h_,z+.035),(x,y+h_+w*.62,z+.035)]),np.tile([0,0,1.],(3,1)),np.array([(0,1,2)]),c); [k.box(x+e*w*.22,y+h_*.42,z+.03,w*.17,h_*.26,.01,'lamp',0) for e in (-1,1)]; k.box(x,y,z+.03,w*.16,h_*.34,.01,'brownh',0); k.box(x+w*.30,y+h_+w*.18,z-.005,w*.12,w*.42,.03,'brickd',0)
    k.box(-.35,2.30,-12.80,.36,1.35,.05,'cream',.004); k.add(np.array([(-.60,3.65,-12.76),(-.10,3.65,-12.76),(-.35,4.35,-12.76)]),np.tile([0,0,1.],(3,1)),np.array([(0,1,2)]),'slate'); k.lathe(-.35,3.28,-12.76,[(0,0),(.12,0),(.12,.012),(0,.012)],'winh',20,rx=90); k.light(0,3.0,-11.9,'#ffc070',1.6)
    # the moon, with a face, and clouds with their wires showing
    MX,MY=3.5,5.75
    k.lathe(MX,MY,-13.75,[(0,-.03),(1.02,-.03),(1.02,0),(.95,.035),(.70,.075),(.35,.095),(0,.10)],'moon',48,rx=90,smooth=True); [k.lathe(MX+a,MY+b,-13.66,[(0,0),(q,0),(q,.03),(0,.03)],'moond',22,rx=90) for a,b,q in ((-.30,.25,.09),(.28,.27,.09),(.55,-.10,.13),(-.55,-.35,.10),(.10,.62,.12))]; rod(k,[(MX-.32,MY-.28,-13.64),(MX-.12,MY-.40,-13.63),(MX+.14,MY-.40,-13.63),(MX+.34,MY-.26,-13.64)],.03,'moond'); [k.box(MX+e*.5,MY+.7,-13.78,.018,H-MY,.018,'dark',0) for e in (-1,1)]; k.light(MX-.4,MY-.1,-12.6,'#ffe6bc',4.4)
    def cloud(x,y,z,q,m):
        for a,b,R_ in ((-.95,-.02,.34),(-.45,.18,.48),(.12,.26,.56),(.66,.10,.44),(1.08,-.06,.28)): k.lathe(x+a*q,y+b*q,z,[(0,-.02),(R_*q,-.02),(R_*q,.035),(0,.035)],m,30,rx=90)
        k.box(x+.05*q,y-.30*q,z,2.05*q,.34*q,.055,m,.02); [k.box(x+e*.6*q,y+.3*q,z-.01,.014,H-y,.014,'dark',0) for e in (-1,1)]
    cloud(5.4,5.05,-13.1,.95,'cream'); cloud(-5.9,6.35,-13.3,.85,'clothc'); cloud(.6,6.75,-13.2,.62,'clothc'); cloud(-6.6,4.55,-12.5,.7,'cream')
    # the airship: a proper hull of ribbed cloth, a gondola with lamps in it, and a man paid to turn the propeller
    with k.at(-2.7,5.15,-11.35,0,rz=5):
        k.lathe(0,0,0,[(0,-1.72),(.16,-1.62),(.36,-1.25),(.50,-.70),(.55,-.05),(.52,.55),(.41,1.10),(.24,1.52),(.08,1.72),(0,1.76)],'clothc',28,rz=90,smooth=True); [k.lathe(0,0,0,[(R_,y-.022),(R_+.022,y-.022),(R_+.022,y+.022),(R_,y+.022)],'brass',28,rz=90) for y,R_ in ((-1.25,.355),(-.62,.508),(0,.548),(.62,.507),(1.10,.405))]
        for a in range(4):
            t=a*math.pi/2+math.pi/4; k.beam((1.34,math.cos(t)*.24,math.sin(t)*.24),(1.86,math.cos(t)*.62,math.sin(t)*.62),.05,'clothr'); k.box(1.62,math.cos(t)*.44-.19,math.sin(t)*.44,.44,.38,.035,'clothr',.01,rx=0)
        k.box(-.15,-.98,0,1.25,.30,.34,'wood',.04); k.box(-.15,-.70,0,1.36,.05,.40,'brass',.01); [k.box(-.62+t*.235,-.90,.175,.13,.13,.012,'lamp',0) for t in range(5)]; [k.beam((-.15+e*.56,-.68,f*.15),(-.15+e*.72,-.40,f*.22),.022,'dark') for e in (-1,1) for f in (-1,1)]
        k.lathe(.62,-.84,0,[(0,0),(.05,0),(.05,.10),(0,.12)],'brass',14,rz=-90); [k.box(.73,-.84-.24,0,.02,.48,.07,'tan',.005,rx=a) for a in (25,115)]
        [k.box(e*.95,.50,0,.014,3.4,.014,'dark',0) for e in (-1,1)]; k.box(-.2,.02,.555,.9,.20,.012,'clothr',0)
    k.light(-2.9,4.2,-10.6,'#ffcf98',1.8)
    # and what the players have to work with: a lamp post, a bench, a signpost, a rowing boat that isn't in this scene
    k.lathe(4.9,1.35,-10.6,[(0,0),(.20,0),(.20,.06),(.08,.16),(.055,.30),(.045,2.3),(.09,2.36),(0,2.4)],'gun',18); k.box(4.9,3.72,-10.6,.26,.36,.26,'lamp',.02); k.lathe(4.9,4.06,-10.6,[(.24,0),(.20,.06),(.05,.20),(0,.24)],'gun',18); k.light(4.5,3.5,-10.0,'#ffd090',2.6)
    k.box(-4.9,1.75,-10.4,1.7,.07,.46,'wood',.01); k.box(-4.9,2.05,-10.64,1.7,.30,.05,'wood',.01,rx=-8); [k.box(-4.9+e*.7,1.35,-10.4,.08,.42,.42,'gun',.01) for e in (-1,1)]
    k.box(-7.1,1.35,-10.9,.09,2.0,.09,'wood',.01); [(k.box(-7.1+e*.26,y,-10.85,.95,.24,.05,'tan',.01,rz=e*4),chalk(k,t,-7.1+e*.26-.34,y+.05,-10.81,.13,r3,'brownh')) for y,e,t in ((2.95,1,'HOME'),(2.62,-1,'THE SEA'))]
    # the pit: a rail, and the band down in it by the light of their own music
    k.box(0,0,-5.72,9.4,.86,.10,'wood',.02); k.box(0,.86,-5.72,9.5,.08,.20,'brass',.02); [k.box(q*4.7,0,-6.42,.10,.86,1.4,'wood',.02) for q in (-1,1)]
    for i in range(6):
        x=-3.75+i*1.5; k.box(x,0,-6.02,.03,.98,.03,'gun',0)
        with k.at(x,1.02,-6.02,0,rx=24): k.box(0,0,0,.46,.32,.02,'gun',.005); k.box(0,.02,-.014,.40,.27,.006,'cream',0); [k.box(0,.06+t*.05,-.019,.34,.006,.004,'dark',0) for t in range(4)]
        chair(k,x+(.35 if i==0 else -.35 if i==5 else 0),-6.72,0,'clothr'); k.box(x,1.34,-6.10,.22,.03,.05,'brass',.005); k.box(x,1.32,-6.13,.16,.015,.03,'lamp',0); 
        if i%2==0: k.light(x,1.25,-6.40,'#ffcf90',1.7)
    k.lathe(-4.1,.02,-6.62,[(0,0),(.02,0),(.02,.22),(.23,.28),(.27,.44),(.19,.68),(.23,.86),(.17,1.04),(.05,1.09),(.04,1.60),(0,1.63)],'rust',22,smooth=True)
    k.lathe(4.05,.10,-6.62,[(0,0),(.40,0),(.42,.03),(.42,.42),(.40,.45),(0,.45)],'copper',28); k.lathe(4.05,.555,-6.62,[(0,0),(.40,0),(.40,.012),(0,.012)],'cream',28)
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
    walkpath(k,[(0,13.2),(0,9),(0,5),(0,1),(0,-3),(0,-5.05),(-4,-5.15),(-8.7,-5.3),(-9.2,0),(-9.2,6),(-9.2,11.5),(-4,12.8),(4,12.8),(9.2,11.5),(9.2,6),(9.2,0),(8.7,-5.3),(4,-5.15)])
    cams(k,[[(5.4,3.0,8.6),(-1.0,3.0,-9)],[(5.6,2.6,2.0),(0,3.2,-12)],[(0,2.6,12.8),(0,3.8,-10)],[(-5.4,2.8,6),(9,4.4,1)],[(-5.0,2.4,-4),(1.5,3.8,-13)]])
    glows(k,[(x,1.6,-7.8) for x in (-8,-4,0,4,8)])
ALL=['workshop','market','lab','greenhouse','refinery','reactor','chapel','archive','battery','observatory','bathhouse','theatre']
