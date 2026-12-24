"""what makes a room look lived in: trees with real branches and leaves, tools on a bench, glass on a lab table, food on a stall.
life size, metres. each has its own dice, so adding one never moves anything else in the room."""
import numpy as np, math, random
from ships2 import rod
from kit import mat
import parts
mat('plum','#5a3048',0,.45,0,0); mat('lilac','#8d74b4',0,.7,.04,0); mat('berry','#a83a30',0,.5,0,0); mat('citrus','#d9842e',0,.5,0,0)
V=lambda *a: np.array(a,float)
def unit(v): return v/max(1e-6,np.linalg.norm(v))
def leaves(k,C,m,size,r):
    """C: where and which way (centre, out). every leaf is folded along the middle, seen from both sides, and lit as part of its whole clump"""
    P=[];N=[];T=[]
    for c,out,nn in C:
        d=unit(out+V(r.uniform(-.7,.7),r.uniform(-.55,.5),r.uniform(-.7,.7))); s=unit(np.cross(d,V(r.uniform(-1,1),r.uniform(-1,1),r.uniform(-1,1)))); u=np.cross(s,d)
        l=size*r.uniform(.7,1.25); w=l*.52
        q=[c,c-s*w*.5+d*l*.45+u*l*.10,c+d*l-u*l*.12,c+s*w*.5+d*l*.45+u*l*.10]
        n=unit(nn+V(0,.35,0)); b=len(P)
        P+=q+q; N+=[n]*4+[unit(n*.4-u*.3+V(0,-.2,0))]*4
        T+=[(b,b+1,b+2),(b,b+2,b+3),(b+4,b+6,b+5),(b+4,b+7,b+6)]
    if P: k.add(np.array(P),np.array(N),np.array(T),m)
def tree(k,x,y,z,h,R,seed,dens=1.,fruit=None,pale=False):
    r=random.Random(seed); o=V(x,y,z); top=h*.46
    lean=V(r.uniform(-.06,.06),1,r.uniform(-.06,.06))
    crown=o+lean*top; rt=h*.030
    for i in range(5):
        a=i*1.257+r.uniform(-.3,.3); rod(k,[tuple(o+V(math.cos(a)*rt*3.4,-.02,math.sin(a)*rt*3.4)),tuple(o+V(math.cos(a)*rt*1.2,h*.035,math.sin(a)*rt*1.2)),tuple(o+lean*h*.11)],rt*.62,'wood',t1=rt*.5)
    rod(k,[tuple(o),tuple(o+lean*top*.5+V(r.uniform(-.05,.05)*h*.4,0,0)),tuple(crown)],rt*1.05,'wood',t1=rt*.72)
    pods=[]
    n=7
    for i in range(n+1):
        a=i*2.4+r.uniform(-.35,.35); up=r.uniform(.30,.52) if i<n else 1.
        rr=R*r.uniform(.62,.9) if i<n else R*.15
        s=o+lean*top*(r.uniform(.72,1.0)); e=crown+V(math.cos(a)*rr,h*up*(.85 if i<n else .5),math.sin(a)*rr); mid=(s+e)*.5+V(math.cos(a)*rr*.12,-h*.02,math.sin(a)*rr*.12)
        rod(k,[tuple(s),tuple(mid),tuple(e)],rt*.52,'wood',t1=rt*.20)
        pods.append((e,R*r.uniform(.40,.52)))
        for j in range(3):
            b=a+(j-1)*1.0+r.uniform(-.3,.3); e2=mid.lerp(e,.5) if hasattr(mid,'lerp') else mid*.45+e*.55; f=e2+V(math.cos(b)*R*.36,h*r.uniform(.02,.13),math.sin(b)*R*.36)
            rod(k,[tuple(e2),tuple(f)],rt*.22,'wood',t1=rt*.10); pods.append((f,R*r.uniform(.26,.38)))
    mid_=sum((p for p,_ in pods),V(0,0,0))/len(pods); L={'leaf':[],'leafl':[],'leafd':[]}
    for c,rad in pods:
        for i in range(int(46*dens*(rad/.6)**1.4)+8):
            d=unit(V(r.gauss(0,1),r.gauss(0,.8),r.gauss(0,1))); q=c+d*rad*r.uniform(.45,1.05)*V(1,.78,1)
            hi=(q[1]-mid_[1])/h; nn=unit(unit(q-c)*.55+unit(q-mid_)*.75)
            m='leafd' if hi<-.10 or r.random()<.16 else 'leafl' if hi>.10 and r.random()<(.62 if not pale else .85) else 'leaf'
            L[m].append((q,d,nn))
        if fruit and r.random()<.75:
            for i in range(2): d=unit(V(r.gauss(0,1),-.6,r.gauss(0,1))); q=c+d*rad*.9; k.ball(q[0],q[1],q[2],.085,fruit,8)
    for m in L: leaves(k,L[m],m,.30 if R>1.2 else .22,r)
def bush(k,x,y,z,s,seed,flower=None):
    r=random.Random(seed); L={'leaf':[],'leafl':[],'leafd':[]}; c=V(x,y+s*.45,z)
    for i in range(int(110*s)): d=unit(V(r.gauss(0,1),abs(r.gauss(0,.9)),r.gauss(0,1))); q=c+d*s*r.uniform(.35,.62); L[r.choice(['leaf','leafl','leafd','leaf'])].append((q,d,d))
    for m in L: leaves(k,L[m],m,.17,r)
    if flower:
        for i in range(int(11*s)):
            d=unit(V(r.gauss(0,1),abs(r.gauss(0,1))+.3,r.gauss(0,1))); q=c+d*s*.62; k.ball(q[0],q[1],q[2],.045,flower,6)
# ---- on a table. x runs along it, z across, y is its top
def box_of(k,x,y,z,w,h,d,m): # an open crate of slats
    for q in (-1,1): k.box(x+q*(w/2-.012),y,z,.024,h,d,m,.004); k.box(x,y,z+q*(d/2-.012),w,h,.024,m,.004)
    k.box(x,y,z,w,.02,d,m,0)
def tools(k,y,L,W,seed):
    r=random.Random(seed); t=-L/2+.3
    while t<L/2-.25:
        c=r.choice(['vice','box','gears','spanners','hammer','coil','can','plan','lamp','motor']); z=r.uniform(-W*.22,W*.22); a=r.uniform(-25,25)
        with k.at(t,y,z,a):
            if c=='vice': k.box(0,0,0,.20,.09,.16,'gun',.01); k.box(-.07,.09,0,.08,.11,.20,'gun',.012); k.box(.08,.09,0,.07,.11,.20,'gun',.012); k.cyl(.02,.13,0,.016,.34,'steel',8,rz=90); k.cyl(.26,.02,0,.010,.22,'steel',6); t+=.52
            elif c=='box':
                box_of(k,0,0,0,.46,.17,.24,'red'); k.beam((-.2,.17,0),(-.2,.32,0),.018,'dark'); k.beam((.2,.17,0),(.2,.32,0),.018,'dark'); k.cyl(-.2,.32,0,.015,.40,'wood',8,rz=-90)
                for i in range(6): k.cyl(-.17+i*.066,.04,r.uniform(-.06,.06),.011,r.uniform(.18,.27),r.choice(['steel','brass','wood']),6,rx=r.uniform(-16,16)); 
                t+=.62
            elif c=='gears':
                for i in range(3):
                    R=r.uniform(.05,.11); k.cyl((i-1)*.15,.012*i,r.uniform(-.06,.06),R,.03,r.choice(['brass','steel','copper']),18); 
                    for j in range(12): b=j*.5236; k.box((i-1)*.15+math.cos(b)*R,.012*i,math.sin(b)*R,.026,.03,.026,'steel',0,ry=-math.degrees(b))
                t+=.5
            elif c=='spanners':
                for i in range(4): k.box(0,0,-.12+i*.075,.24-.03*i,.014,.022,'steel',.003,ry=r.uniform(-6,6)); k.cyl(.13-.015*i,0,-.12+i*.075,.026,.016,'steel',8)
                t+=.42
            elif c=='hammer': k.cyl(-.16,.028,0,.014,.32,'wood',8,rz=-90); k.box(.17,0,0,.06,.055,.15,'gun',.008); t+=.46
            elif c=='coil': [k.cyl(0,.014+i*.03,0,.115-.004*i,.024,'copper',16) for i in range(4)]; k.cyl(0,0,0,.03,.15,'dark',10); t+=.38
            elif c=='can': k.cyl(0,0,0,.055,.15,r.choice(['green','red','tblue']),14); k.cyl(0,.15,0,.02,.05,'steel',8); k.cyl(.14,0,.05,.045,.10,'brass',12); k.cyl(.14,.10,.05,.006,.12,'steel',5,rz=-28); t+=.36
            elif c=='plan': k.box(0,0,0,.56,.006,.38,'paper' if r.random()<.3 else 'cream',0); [k.box(r.uniform(-.2,.2),.006,-.14+i*.06,r.uniform(.1,.36),.002,.006,'navy',0) for i in range(5)]; k.cyl(-.27,.02,0,.02,.38,'cream',8,rx=90); t+=.70
            elif c=='lamp': k.cyl(0,0,0,.075,.02,'dark',16); k.beam((0,.02,0),(-.06,.26,0),.014,'brass'); k.beam((-.06,.26,0),(.10,.42,0),.014,'brass'); k.lathe(.12,.36,0,[(0,.09),(.03,.09),(.085,0)],'green',14,smooth=True); k.cyl(.12,.355,0,.06,.01,'lamp',12); t+=.40
            else:
                k.cyl(-.12,.10,0,.095,.24,'gun',18,rz=-90); k.cyl(.12,.10,0,.06,.06,'copper',14,rz=-90); k.cyl(.18,.10,0,.014,.12,'steel',8,rz=-90); k.box(0,0,0,.22,.03,.20,'dark',.005)
                [k.box(-.10+i*.045,.10,0,.012,.20,.205,'hulld',0) for i in range(5)]; t+=.55
def glassware(k,y,L,W,seed,side=1):
    r=random.Random(seed); t=-L/2+.3
    while t<L/2-.25:
        c=r.choice(['flask','flask','rack','scope','book','beaker','burner','still','dish']); z=r.uniform(-W*.18,W*.25); a=r.uniform(-18,18); g=r.choice(['cyang','blueg','violet','orange','leafl','paperr'])
        with k.at(t,y,z,a):
            if c=='flask':
                for i in range(r.randint(1,3)):
                    s=r.uniform(.7,1.15); xx=i*.17; zz=r.uniform(-.06,.06)
                    k.lathe(xx,0,zz,[(0,.004),(.055*s,.004),(.060*s,.02),(.020*s,.115*s),(.018*s,.17*s),(.024*s,.175*s)],'glassp',16,smooth=True); k.lathe(xx,.006,zz,[(0,0),(.050*s,0),(.052*s,.015),(.034*s,.055*s),(0,.055*s)],g,12,smooth=True)
                t+=.52
            elif c=='rack':
                k.box(0,.02,0,.34,.012,.08,'wood',0); k.box(0,.11,0,.34,.012,.08,'wood',0); [k.box(q*.165,0,0,.014,.13,.08,'wood',0) for q in (-1,1)]
                for i in range(6): xx=-.13+i*.052; k.cyl(xx,.03,0,.013,.15,'glassp',10); k.cyl(xx,.032,0,.010,r.uniform(.04,.1),r.choice(['cyang','violet','orange','red','leafl']),8)
                t+=.48
            elif c=='scope':
                k.box(0,0,0,.15,.03,.20,'black',.008); k.box(0,.03,-.07,.04,.24,.04,'brass',.008); k.box(0,.12,.01,.12,.012,.12,'black',.003); k.cyl(0,.17,.02,.022,.19,'brass',12,rx=-24); k.cyl(0,.345,-.055,.028,.04,'black',12,rx=-24); [k.cyl(q*.045,.09,-.07,.022,.02,'steel',12,rz=90*q) for q in (-1,1)]; t+=.40
            elif c=='book':
                for i in range(r.randint(1,4)): k.box(r.uniform(-.02,.02),i*.036,r.uniform(-.02,.02),.19,.034,.26,r.choice(['clothr','navy','green','tan','brownh']),.004,ry=r.uniform(-12,12))
                k.box(.26,0,.02,.21,.008,.28,'cream',0,ry=8); k.cyl(.26,.012,.02,.005,.15,'wood',5,rx=90,ry=30); t+=.60
            elif c=='beaker': [k.cyl(i*.14,0,0,.045,.115,'glassp',16) or k.cyl(i*.14,.004,0,.040,r.uniform(.03,.09),r.choice(['cyang','blueg','orange']),14) for i in range(2)]; k.cyl(-.13,0,.03,.035,.06,'cream',12); t+=.44
            elif c=='burner': k.cyl(0,0,0,.05,.012,'dark',14); k.cyl(0,.012,0,.012,.12,'brass',10); k.lathe(0,.132,0,[(0,0),(.012,.02),(.007,.06),(0,.10)],'blueh',8,smooth=True); [k.beam((math.cos(b)*.07,0,math.sin(b)*.07),(math.cos(b)*.05,.25,math.sin(b)*.05),.007,'dark') for b in (0,2.1,4.2)]; k.cyl(0,.25,0,.065,.006,'dark',14); k.lathe(0,.256,0,[(0,0),(.05,0),(.055,.03),(.02,.10),(.018,.15)],'glassp',14,smooth=True); t+=.36
            elif c=='still':
                k.cyl(-.12,0,0,.05,.01,'dark',12); k.cyl(-.12,.01,0,.007,.42,'steel',6); k.ball(-.02,.22,0,.062,'glassp',14); k.ball(-.02,.21,0,.048,'orange',10); k.beam((-.12,.22,0),(-.05,.22,0),.008,'steel')
                k.tube([(-.02,.28,0),(-.02,.36,0),(.16,.30,0),(.22,.12,0)],.009,'glassp',6,flange=False); k.lathe(.22,0,0,[(0,.004),(.045,.004),(.05,.02),(.018,.09),(.016,.12)],'glassp',14,smooth=True); t+=.58
            else: [k.cyl((i%3)*.11,0,(i//3)*.11-.05,.045,.014,'glassp',14) or k.cyl((i%3)*.11,.004,(i//3)*.11-.05,.036,.006,r.choice(['leafl','violet','orange','red']),12) for i in range(6)]; t+=.46
FOOD=[('apples','berry'),('apples','leafl'),('oranges','citrus'),('plums','plum'),('bread','tan'),('jars','orange'),('jars','red'),('cloth',''),('greens','leaf'),('cheese','yellow'),('pots','copper'),('fish','steel')]
def goods(k,y,L,W,seed):
    """crates tipped towards whoever's buying"""
    r=random.Random(seed); n=int(L/.46); pick=r.sample(FOOD,min(n,len(FOOD)))
    for i,(c,m) in enumerate(pick):
        x=-L/2+.23+i*(L/n)
        with k.at(x,y,0,r.uniform(-4,4),rx=14):
            if c in('apples','oranges','plums','greens','bread','fish'): box_of(k,0,0,0,.40,.13,W*.72,'wood')
            if c in('apples','oranges','plums'):
                s=.040 if c!='plums' else .028; nx=int(.36/(s*2)); nz=int(W*.66/(s*2))
                for a in range(nx):
                    for b in range(nz):
                        if r.random()<.93: k.ball(-.18+s+a*s*2,.10+r.uniform(0,.035),-W*.33+s+b*s*2,s,m if r.random()<.85 else ('yellow' if c=='apples' else 'orange'),7)
            elif c=='greens':
                for a in range(3):
                    for b in range(3): bush(k,-.12+a*.12,.03,-W*.22+b*W*.22,.16,seed*50+i*9+a*3+b)
            elif c=='bread':
                for a in range(3):
                    for b in range(2): k.lathe(-.12+a*.12,.13,-W*.17+b*W*.34,[(0,-.11),(.036,-.09),(.048,0),(.036,.09),(0,.11)],'tan' if (a+b)%2 else 'wood',10,smooth=True,rx=90)
            elif c=='fish': [k.lathe(-.13+a*.065,.13,r.uniform(-.03,.03),[(0,-.16),(.018,-.13),(.030,-.02),(.022,.08),(.006,.13),(.026,.17)],'steel' if a%2 else 'tblue',8,smooth=True,rx=90) for a in range(5)]
            elif c=='jars':
                for a in range(3):
                    for b in range(3): k.cyl(-.13+a*.13,0,-W*.2+b*W*.2,.046,.13,m,14); k.cyl(-.13+a*.13,.13,-W*.2+b*W*.2,.048,.022,'brass',14)
            elif c=='cloth': [k.cyl(-.16+a*.08,.04,-W*.3,.036,W*.6,r.choice(['clothr','navy','green','orange','clothc','plum']),10,rx=90) or k.cyl(-.12+a*.08,.105,-W*.3,.034,W*.6,r.choice(['clothr','teal','clothc','orange']),10,rx=90) for a in range(5) if a<5]
            elif c=='cheese': k.cyl(-.08,0,-.06,.11,.085,'yellow',20); k.cyl(-.08,.085,-.06,.10,.07,'cream',20); k.cyl(.12,0,.10,.075,.06,'orange',16); k.box(.10,.0,-.14,.16,.012,.10,'steel',.003)
            else: [k.lathe(-.12+a*.13,0,-W*.16+b*W*.3,[(0,0),(.05,0),(.062,.05),(.05,.11),(.034,.13),(.042,.15)],r.choice(['copper','brass','teal','clothr']),14,smooth=True) for a in range(3) for b in range(2)]
def stall(k,x,z,face,cloth,seed,L=3.0):
    """a proper stall: posts, a striped awning with a scalloped edge, a counter with goods, sacks and a lantern. face: which way the keeper looks"""
    r=random.Random(seed)
    with k.at(x,0,z,face):
        for a in (-1,1):
            k.box(a*(L/2),0,-.95,.10,2.75,.10,'wood',.01); k.box(a*(L/2),0,.75,.10,2.35,.10,'wood',.01); k.beam((a*L/2,2.72,-.95),(a*L/2,2.32,.95),.07,'wood'); k.box(a*L/2,1.4,-.1,.05,.06,1.7,'wood',0)
        n=11
        for i in range(n):
            xx=-L/2-.12+(L+.24)*(i+.5)/n; w=(L+.24)/n; m=cloth if i%2==0 else 'clothc'
            k.box(xx,2.50,.05,w+.004,.022,2.35,m,0,rx=11.5); k.box(xx,2.10,1.19,w+.004,.20,.018,m,0); k.cyl(xx,2.10,1.18,w*.5,.02,m,10,rx=90)
        k.box(0,0,.35,L-.1,.80,.62,'wood',.02); [k.box(-L/2+.2+i*(L-.4)/5,.06,.665,.10,.68,.02,'tan',.004) for i in range(6)]; k.box(0,.80,.38,L+.05,.05,.86,'wood',.012)
        with k.at(0,.86,.38): goods(k,0,L-.1,.78,seed+7)
        for i in range(3):
            q=-1 if i%2 else 1; xx=q*(L/2+.35)+r.uniform(-.1,.1); zz=.3+r.uniform(-.7,.4)
            k.lathe(xx,0,zz,[(0,0),(.20,0),(.25,.14),(.23,.36),(.12,.47),(.15,.54),(0,.52)],r.choice(['clothc','tan','cream']),14,smooth=True)
        for i in range(3): box_of(k,-.9+i*.75,.02,-.7,.55,.30,.42,'wood'); k.box(-.9+i*.75,.20,-.7,.48,.08,.36,r.choice(['orange','leafl','tan','clothr']),.03)
        k.box(0,2.05,.2,.02,.25,.02,'dark',0); k.cyl(0,1.88,.2,.07,.16,'lamp',12); k.cyl(0,2.04,.2,.085,.03,'brass',12); k.light(0,1.8,.35,'#ffab55',2.2)
        for i in range(5): k.cyl(-L/2+.5+i*.5,2.0-r.uniform(0,.12),-.6,.035,.26,r.choice(['red','tan','leafd','orange']),8); 
