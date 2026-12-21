from ships import *
import ships
LEN.update(way1=22.,way2=30.,way3=42.,dart=7.,lancer=11.,destroyer=18.,tender=16.,monitor=22.,carrier=34.,barge=18.,surveyor=11.)
BL=dict(b_keeper=44.,b_reed=34.,b_bell=26.,b_voice=10.,b_riba=26.,b_ribs=15.,b_ribt=20.,b_manta=38.,b_cath=78.,b_throne=70.,b_lamp=8.,b_post=40.,b_fort=36.,b_pylon=10.)
def rod(k,P,t,m,n=None,t1=None):
    """a smooth tapering limb through points, slightly flattened, with a closed tip"""
    t1=t if t1 is None else t1
    if k.lod==2 and t<.35*k.cell/2: return
    if k.lod and t*4<k.cute*.8: return
    S=np.array(spline(P,step=max(.12,t*[.8,2.2,6][k.lod])) if len(P)>2 else np.linspace(P[0],P[1],3),float); N=len(S); seg=[10,6,4][k.lod] if t>.16 else [7,5,3][k.lod]
    T=np.gradient(S,axis=0); T/=np.maximum(np.linalg.norm(T,axis=1,keepdims=True),1e-9); u=np.cross(T[0],[0,1,0]); u=np.cross(T[0],[1,0,0]) if np.linalg.norm(u)<.1 else u
    a=np.linspace(0,2*np.pi,seg+1); ps=[];ns=[]
    for i in range(N):
        f=i/(N-1); r=(t+(t1-t)*f**.85)*.56; u=u-T[i]*u.dot(T[i]); u/=np.linalg.norm(u); v=np.cross(T[i],u); nn=np.outer(np.cos(a),u)+np.outer(np.sin(a),v); rr=r*(1+.10*math.sin(i*1.9)*(m in('bone','boned','nhull','nhulld') and t>.3)); ps.append(S[i]+np.outer(np.cos(a),u)*rr*1.12+np.outer(np.sin(a),v)*rr*.9); ns.append(nn)
    k.add(np.concatenate(ps),np.concatenate(ns),grid(N-1,seg),m)
    for i,sg in ((0,-1),(N-1,1)): k.add(np.vstack([ps[i],S[i]+T[i]*sg*(t if i==0 else t1)*.3]),np.tile(T[i]*sg,(seg+2,1)),[[j,j+1,seg+1] for j in range(seg)],m)
def blade(k,S,W,Hh,m):
    """a body with a lens section: widths and heights along a spine"""
    a=np.linspace(0,2*np.pi,[25,13,7][k.lod]); ps=[];ns=[]; S=np.array(S,float); N=len(S)
    for i in range(N): c,s_=np.cos(a),np.sin(a); ps.append(np.stack([S[i][0]+c*W[i],S[i][1]+np.sign(s_)*np.abs(s_)**1.4*Hh[i],np.full(len(a),S[i][2])],1)); ns.append(np.stack([c*Hh[i],s_*W[i],0*a],1)+1e-9)
    k.add(np.concatenate(ps),np.concatenate(ns),grid(N-1,len(a)-1),m)
def hard(k,kind,pts): k.paths.append((kind,False,np.array(pts,float)))
def nacelle(k,x,y,z,r,L,v=0,m='hull',rings=3):
    with k.at(x,y,z):
        k.lathe(0,0,-L/2,[(0,0),(r*.86,0),(r,L*.06),(r,L*.55),(r*.9,L*.78),(r*.55,L*.96),(0,L)],m,24,rx=90)
        for i in range(rings): k.lathe(0,0,-L*.34+i*L*.2,[(r*1.0,0),(r*1.10,L*.015),(r*1.10,L*.05),(r*1.0,L*.065)],'brass' if not v else 'nred',26,rx=90)
        k.lathe(0,0,L*.30,[(r*.95,0),(r*1.04,L*.03),(r*.80,L*.16)],'hulld',24,rx=90)
        for a in range(6): b=a*math.pi/3; k.box(math.cos(b)*r*.98,math.sin(b)*r*.98-.04*r,-L*.02,r*.16,r*.16,L*.34,'hulld',.02*r,rz=math.degrees(b))
        engine(k,0,0,-L/2,r*.82,**eng(v)); engine(k,0,0,-L/2-.02,r*.30,**eng(v))
def minicity(k,x,y,z,R,r):
    """a working bubble: streets, lit towers, trees. the glass is added by the game"""
    with k.at(x,y,z):
        k.lathe(0,0,0,[(0,-R*.34),(R*.80,-R*.30),(R*.95,-R*.12),(R*.97,0),(0,0)],'bronze',40); k.lathe(0,0,0,[(R*.97,-R*.05),(R*1.08,-R*.03),(R*1.08,R*.05),(R*.97,R*.06)],'brass',44)
        k.cyl(0,0,0,R*.93,R*.02,'plate',36); k.lathe(0,R*.02,0,[(R*.50,0),(R*.50,R*.012),(R*.60,R*.012),(R*.60,0)],'asphalt',40)
        for i in range(11):
            a=i*2*math.pi/11+.2; q=R*r.uniform(.70,.80); h=R*r.uniform(.18,.40); w=R*.15; X,Z=math.cos(a)*q,math.sin(a)*q
            k.box(X,R*.02,Z,w,h,w,r.choice(['wall','bronze','walld','hullg']),R*.01,ry=-math.degrees(a)); k.box(X,R*.02+h,Z,w*.7,h*.22,w*.7,'bronze',R*.008,ry=-math.degrees(a))
            with k.at(X,0,Z,ry=-math.degrees(a)):
                for j in range(3):
                    for s in (-1,1): k.box(s*w*.51,R*.06+j*h*.27,0,.01*R,h*.13,w*.62,'win' if r.random()<.8 else 'wind',0)
                    k.box(0,R*.06+j*h*.27,w*.51,w*.62,h*.13,.01*R,'winh' if r.random()<.6 else 'win',0)
        for i in range(6):
            a=i*2*math.pi/6; q=R*r.uniform(.10,.34); h=R*r.uniform(.34,.66); w=R*.16; X,Z=math.cos(a)*q,math.sin(a)*q; k.box(X,R*.02,Z,w,h,w,r.choice(['wall','hull','bronze']),R*.012); k.cyl(X,R*.02+h,Z,w*.34,h*.18,'copper',12)
            for j in range(5):
                for s in (-1,1): k.box(X+s*w*.51,R*.07+j*h*.17,Z,.01*R,h*.09,w*.7,'win' if r.random()<.8 else 'winh',0); k.box(X,R*.07+j*h*.17,Z+s*w*.51,w*.7,h*.09,.01*R,'win' if r.random()<.8 else 'wind',0)
        for i in range(16): a=r.uniform(0,6.28); q=R*r.uniform(.44,.48) if i%2 else R*r.uniform(.62,.66); k.ball(math.cos(a)*q,R*.075,math.sin(a)*q,R*.045,r.choice(['leaf','leafl','leafd']),8)
        for i in range(10): a=i*.628; k.box(math.cos(a)*R*.55,R*.03,math.sin(a)*R*.55,R*.02,R*.09,R*.02,'lamp',0)
        k.light(0,R*.5,0,'#ffb860',R*R*.9); k.paths.append(('dome',False,np.array([[x,y,z],[R,0,0]])))
        for i in range(4):
            a=i*math.pi/2+math.pi/4; P=[(math.cos(a)*R*1.04*math.cos(t),R*1.04*math.sin(t),math.sin(a)*R*1.04*math.cos(t)) for t in np.linspace(0,.62,7)]
            for j in range(6): k.beam(P[j],P[j+1],R*.05-.005*R*j,'brass')
def way(k,st,v=0):
    """the Wayfarer. a ship with a home on its back"""
    r=k.rng; L=[22.,30.,42.][st]; u=L/22.; W=3.1*u; H=2.2*u
    with k.at(sc=1):
        # keel and long neck
        wedge(k,0,-.36*L,.06*L,W*.92,W,H*.86,H,'cream'); wedge(k,0,-.44*L,-.36*L,W*.62,W*.92,H*.6,H*.86,'hulld'); wedge(k,-.02*H,.06*L,.24*L,W,W*.52,H,H*.62,'hullg'); wedge(k,-.02*H,.24*L,.38*L,W*.52,W*.60,H*.62,H*.60,'cream',u=H*.04); wedge(k,.02*H,.38*L,.50*L,W*.60,W*.16,H*.60,H*.16,'hulld',u=-H*.10)
        plates(k,W*.49,H*.12,-.35*L,.05*L,9,H*.42,('cream','hullg','cream','hull')); plates(k,W*.47,-H*.28,-.35*L,.05*L,7,H*.30,('hulld','hull','hullg'))
        for q in (-1,1):
            rod(k,[(q*W*.52,H*.34,-.34*L),(q*W*.56,H*.36,-.1*L),(q*W*.44,H*.34,.12*L),(q*W*.28,H*.28,.26*L),(q*W*.30,H*.24,.37*L)],.10*u,'brass'); rod(k,[(q*W*.50,-H*.40,-.34*L),(q*W*.50,-H*.42,0),(q*W*.30,-H*.30,.22*L)],.08*u,'copper')
            ports(k,W*.505,H*.05,-.34*L,.04*L,int(26*u),.12*u); ports(k,W*.505,-H*.16,-.34*L,.04*L,int(20*u),.10*u); ports(k,W*.285,H*.02,.25*L,.37*L,8,.10*u)
        # bridge on the neck: a wide lit brow
        with k.at(0,H*.28,.335*L):
            k.box(0,0,0,W*.50,H*.24,.075*L,'hull',.06*u,taper=.82); k.box(0,H*.06,.038*L,W*.44,H*.13,.02*u,'winh',0); k.box(0,H*.24,-.008*L,W*.34,H*.14,.04*L,'hullg',.04*u,taper=.8); k.box(0,H*.28,.0125*L,W*.28,H*.07,.02*u,'win',0); [k.box(q*W*.245,H*.07,0,.02*u,H*.09,.055*L,'win',0) for q in (-1,1)]
            antenna(k,W*.1,H*.38,-.01*L,1.3*u); antenna(k,-W*.12,H*.38,-.015*L,.9*u); dish(k,0,H*.36,-.03*L,.34*u,200)
        k.ball(0,-H*.02,.498*L,H*.10,'lamp',10); k.cyl(0,-H*.02,.50*L,.05*u,.05*L,'brass',8,rx=90)
        # the bubble
        R=[2.35,3.15,4.3][st]; by=H*.5+R*.36; bz=-.085*L; minicity(k,0,by,bz,R,r)
        k.lathe(0,H*.42,bz,[(R*.5,0),(R*.62,H*.05),(R*.74,by-H*.42-R*.36),(R*.5,by-H*.42-R*.30)],'hulld',28)
        for i in range(8): a=i*math.pi/4+.39; k.beam((math.cos(a)*R*.78,H*.40,bz+math.sin(a)*R*.78),(math.cos(a)*R*.98,by-R*.06,bz+math.sin(a)*R*.98),.14*u,'brass')
        # tail: a fin with a lamp in it
        with k.at(0,H*.40,-.335*L): k.box(0,0,0,.20*u,H*1.35,.10*L,'cream',.05*u,td=.45); k.box(0,H*.15,-.004*L,.26*u,H*.5,.045*L,'brass',.04*u,td=.6); k.box(0,H*1.30,-.01*L,.30*u,H*.10,.05*L,'hulld',.03*u); k.ball(0,H*1.50,-.01*L,.17*u,'lamp',12); [k.box(q*.14*u,H*.82,.0*L,.02*u,H*.12,.03*L,'win',0) for q in (-1,1)]
        # engines on swept wings
        pairs=[[(1.30,-.10,-.30,.62,.26)],[(1.22,-.16,-.31,.60,.25),(1.04,.40,-.33,.36,.19)],[(1.30,-.22,-.31,.62,.25),(1.10,.46,-.33,.42,.20),(1.72,.10,-.25,.34,.20)]][st]
        for (x,y,z,rr,ll) in pairs:
            for q in (-1,1):
                nacelle(k,q*W*x,H*y,z*L,rr*u*.95,ll*L,v,'hullg' if rr>.5 else 'hull'); 
                wedge_p(k,(q*W*.42,H*y*.4,-.16*L),(q*W*(x-.18),H*y,(z+.02)*L),.20*L,.13*L,.22*u,'cream')
                rod(k,[(q*W*.44,H*y*.4+.14*u,-.07*L),(q*W*(x-.15),H*y+.14*u,(z+.085)*L)],.07*u,'brass')
        engine(k,0,-.02*H,-.445*L,H*.22,**eng(v)); [engine(k,q*W*.2,-.02*H,-.442*L,H*.15,**eng(v)) for q in (-1,1)]
        greeble(k,-W*.36,W*.36,-.34*L,-.26*L,H*.46,int(16*u),.34*u); greeble(k,-W*.30,W*.30,.06*L,.20*L,H*.42,int(14*u),.30*u); greeble(k,-W*.2,W*.2,.25*L,.30*L,H*.30,8,.22*u)
        if st>=1: # gun terraces
            for q in (-1,1): k.box(q*W*.60,-H*.04,.02*L,W*.22,H*.34,.14*L,'hull',.08*u,taper=.8); k.box(q*W*.715,H*.04,.02*L,.03*u,H*.08,.10*L,'win',0); greeble(k,q*W*.60-.2*u,q*W*.60+.2*u,-.03*L,.07*L,H*.28,5,.26*u)
            minicity(k,0,H*.5+1.0*u*.36,.145*L,1.0*u,r)
        if st>=2: # a halo, because by now everybody has heard of her
            RR=W*1.52; c=(0,H*.10,-.05*L)
            for i in range(40):
                a=i*2*math.pi/40; b=(i+1)*2*math.pi/40; k.beam((math.cos(a)*RR,c[1]+math.sin(a)*RR,c[2]),(math.cos(b)*RR,c[1]+math.sin(b)*RR,c[2]),.62*u,'cream' if i%5 else 'brass',.36*u)
                if i%2==0: k.box(math.cos(a)*RR*.965,c[1]+math.sin(a)*RR*.965-.06*u,c[2],.10*u,.12*u,.30*u,'win',0)
            for a in (.5,math.pi-.5,math.pi+.6,-.6): k.beam((math.cos(a)*W*.46,c[1]+math.sin(a)*H*.42,c[2]),(math.cos(a)*RR*.97,c[1]+math.sin(a)*RR*.97,c[2]),.22*u,'brass')
        for i in range(3): k.light(0,H*1.0,(-.3+.25*i)*L,'#ffc070',1.2*u*u)
    z0=[.155,.075,.20][0]; G=[(q*W*.34,H*.50,.10*L) for q in (-1,1)]+[(q*W*.60,H*.30 if st else H*.42,.02*L) for q in (-1,1)]+[(q*W*.16,-H*.46,.16*L) for q in (-1,1)]
    hard(k,'hg0',G[:2]); hard(k,'hg1',G[2:4]); hard(k,'hg2',G[4:6]); hard(k,'hs',[(q*W*.54,-H*.02,-.20*L) for q in (-1,1)]); hard(k,'hx0',[(0,H*.50,-.265*L)]); hard(k,'hx1',[(0,-H*.50,-.02*L)]); hard(k,'hx2',[(0,-H*.50,-.20*L)]); hard(k,'hp',[(W*.5,H*.06,z*L) for z in (-.28,-.12,.03)])
def wedge_p(k,a,b,da,db,t,m):
    """a flat swept pylon between two points, chords da and db"""
    a,b=np.array(a,float),np.array(b,float); n=6
    for i in range(n):
        f,g=i/n,(i+1)/n; p=a+(b-a)*f; q=a+(b-a)*g; c=(p+q)/2; d=da+(db-da)*(f+g)/2; w=np.linalg.norm((q-p)[:2])*1.06; ang=math.degrees(math.atan2((q-p)[1],(q-p)[0])) if abs((q-p)[0])>1e-6 else 90
        if (q-p)[0]<0: ang+=180
        k.box(c[0],c[1]-t/2,c[2],w,t*(1.15-.4*f),d,m if i%2 else 'hullg',t*.2,rz=ang)
def way1(k,v=0): way(k,0)
def way2(k,v=0): way(k,1)
def way3(k,v=0): way(k,2)
def mounts(k,L,W,H,g,sp=1):
    """where the parts you fit will sit"""
    Z=[.20,.02,-.12]; 
    for i in range(g): hard(k,'hg%d'%i,[(q*W*(.24 if i%2==0 else .30),H*.52-(.10*H if i==0 else 0),Z[i]*L) for q in (-1,1)])
    hard(k,'hs',[(q*W*.56,H*.02,-.02*L) for q in (-1,1)]); hard(k,'hp',[(W*.53,H*.10,z*L) for z in (-.22,-.04,.12)])
    for i in range(sp): hard(k,'hx%d'%i,[[(0,H*.52,-.36*L)],[(0,-H*.56,.05*L)],[(0,-H*.56,-.14*L)]][i])
def dart(k,v=0):
    """interceptor: mostly engine, with somebody strapped to the front"""
    sw(k,v); wedge(k,0,-2.4,.6,.9,.82,.72,.66,'hull'); wedge(k,-.02,.6,2.4,.82,.34,.66,.30,'hullg'); wedge(k,-.06,2.4,3.5,.34,.08,.30,.08,'hulld'); k.box(0,.24,.9,.42,.30,1.2,'black',.1,taper=.5); k.box(0,.36,1.42,.28,.12,.05,'winh',0); k.box(0,.30,-.6,.34,.34,1.6,'hulld',.06,taper=.6)
    for q in (-1,1):
        wedge_p(k,(q*.4,.02,-1.5),(q*2.1,-.16,.5),1.9,.7,.13,'hull'); k.box(q*2.15,-.24,.55,.12,.22,1.9,'red' if not v else 'nred',.03); k.cyl(q*2.15,-.12,1.4,.05,1.0,'gun',8,rx=90); nacelle(k,q*.62,.0,-1.75,.34,2.3,v,'hulld',2); k.box(q*.62,.34,-2.0,.08,.75,.9,'hullg',.03,rz=-q*16,td=.5); k.box(q*2.15,.02,-.2,.05,.06,.3,'win' if not v else 'redg',0)
        rod(k,[(q*.46,.2,.5),(q*.36,.16,1.6),(q*.14,.06,2.8)],.05,'brass')
    greeble(k,-.24,.24,-2.1,-.2,.5,9,.18); mounts(k,7.,1.5,.75,1); hard(k,'hg0',[(q*1.05,-.05,.55) for q in (-1,1)])
def lancer(k,v=0):
    """torpedo boat: two long tubes and a small nervous ship between them"""
    sw(k,v); wedge(k,.1,-4.6,1.6,1.25,1.15,1.05,.95,'hull'); wedge(k,.08,1.6,4.2,1.15,.5,.95,.45,'hullg'); k.box(0,.55,.2,.8,.45,1.6,'hulld',.08,taper=.8); k.box(0,.70,1.02,.62,.20,.05,'winh',0); k.box(0,1.0,-.1,.5,.3,.8,'hull',.05,taper=.8); antenna(k,.15,1.3,-.2,1.1)
    for q in (-1,1):
        with k.at(q*1.35,-.18,0):
            k.lathe(0,0,-4.3,[(0,0),(.50,0),(.58,.15),(.58,8.2),(.50,8.5),(.40,8.5),(.40,7.4),(0,7.4)],'hulld',22,rx=90); [k.lathe(0,0,-3.6+i*1.3,[(.58,0),(.66,.05),(.66,.30),(.58,.35)],'hullg' if i%2 else 'yellow',22,rx=90) for i in range(6)]
            k.lathe(0,0,3.2,[(.34,-.2),(.34,.35),(.20,.75),(0,.9)],'red',16,rx=90); k.box(0,.56,-1.2,.22,.18,4.4,'gun',.03); [k.box(q*.585,-.02,-2.8+i*.9,.03,.08,.22,'win',0) for i in range(6)]
        for z in (-2.6,.4,2.0): k.box(q*.78,-.16,z,.6,.28,.55,'bronze',.05)
        engine(k,q*.34,.1,-4.7,.36,**eng(v)); k.box(q*.95,.55,-3.6,.09,.95,1.1,'hullg',.03,rz=-q*24,td=.5)
    plates(k,.62,.2,-4.2,1.4,6,.5); ports(k,.62,.05,-4,1.2,9,.09); greeble(k,-.4,.4,-4.2,-1.2,.6,16,.26); mounts(k,11.,2.0,1.1,1)
def destroyer(k,v=0):
    """a long thin line of guns. it looks after the others"""
    sw(k,v); L=18.; capital(k,L,2.0,1.75,v,3,2,2)
    for i in range(6):
        z=-5.4+i*2.2; 
        for q in (-1,1): k.cyl(q*1.28,.34,z,.30,.22,'hulld',14); gun(k,q*1.28,.54,z,.34,3,ry=q*(40 if i%2 else 70)); k.beam((q*.9,.2,z),(q*1.28,.38,z),.16,'bronze')
    with k.at(0,2.2,-4.3): k.lathe(0,0,0,[(.9,0),(1.0,.08),(1.0,.22),(.9,.3)],'hullg',26); [k.box(math.cos(a)*1.0,.08,math.sin(a)*1.0,.12,.12,.12,'cyang' if not v else 'redg',0) for a in np.arange(8)*math.pi/4]; k.cyl(0,-.5,0,.16,1.4,'steel',10)
    k.box(0,-1.15,2.4,.5,.5,6.0,'hulld',.08,taper=1.2); k.box(0,-1.2,5.6,.3,.3,.9,'steel',.05); mounts(k,L,2.2,1.8,2)
def tender(k,v=0):
    """the repair ship: cranes, a drum of warm light, and no manners"""
    sw(k,v); r=k.rng; wedge(k,0,-6.4,-1.0,2.6,2.6,1.9,1.9,'wwhite'); wedge(k,.1,3.8,6.6,2.0,1.1,1.6,.9,'wwhite'); wedge(k,.1,2.6,3.8,1.4,2.0,1.1,1.6,'hulld'); k.box(0,.95,5.0,1.5,.6,1.5,'yellow',.1,taper=.82); k.box(0,1.12,5.78,1.15,.26,.05,'winh',0); [k.box(q*.77,1.1,5.0,.04,.22,1.1,'win',0) for q in (-1,1)]
    k.box(0,-.28,1.0,.7,.6,4.4,'gun',.08)
    k.lathe(0,.15,-.9,[(1.5,0),(1.62,.1),(1.62,.4),(1.5,.5)],'yellow',30,rx=90); k.lathe(0,.15,-.4,[(1.18,0),(1.18,2.6)],'jellyg' if not v else 'redg',28,rx=90); k.lathe(0,.15,2.2,[(1.5,0),(1.62,.1),(1.62,.4),(1.5,.5)],'yellow',30,rx=90)
    for i in range(8): a=i*math.pi/4; k.beam((math.cos(a)*1.45,.15+math.sin(a)*1.45,-.5),(math.cos(a)*1.45,.15+math.sin(a)*1.45,2.4),.16,'bronze')
    for q in (-1,1):
        for (z,fl) in ((-4.6,1),(3.3,-1)):
            k.cyl(q*1.5,.75,z,.36,.5,'dark',16); P=[(q*1.5,1.2,z),(q*2.9,2.3,z+fl*.6),(q*3.9,1.2,z+fl*2.2),(q*3.6,.3,z+fl*3.0)]
            for j in range(3): truss(k,P[j],P[j+1],.34-.06*j,'yellow',.06); k.ball(*P[j+1],.20,'dark',10)
            k.ball(q*3.6,.15,z+fl*3.0,.14,'cyang' if not v else 'redg',10)
        engine(k,q*.72,.1,-6.5,.55,**eng(v)); plates(k,1.32,.2,-6.0,-1.2,5,.8,('wwhite','yellow','wwhite','hulld')); ports(k,1.32,.45,-5.8,-1.4,10,.12)
        k.box(q*1.33,.18,-3.6,.04,.75,.22,'red',0); k.box(q*1.335,.44,-3.6,.04,.22,.75,'red',0)
    for i in range(5): k.box(r.uniform(-.8,.8),.95,-5.8+i*.95,r.uniform(.5,.9),r.uniform(.3,.6),.75,r.choice(['teal','rust','cream','yellow']),.04)
    greeble(k,-1.,1.,-6.2,-1.4,1.0,18,.3); antenna(k,.6,1.5,4.4,1.2); k.light(0,.2,.9,'#62e6d2',6); mounts(k,16.,2.8,1.9,1)
def monitor(k,v=0):
    """one gun, and just enough ship to point it"""
    sw(k,v); wedge(k,-.1,-9.0,-2.0,5.4,5.8,2.3,2.5,'hulld'); wedge(k,-.1,-2.0,3.6,5.8,4.2,2.5,1.8,'hull'); wedge(k,-.1,3.6,6.0,4.2,2.6,1.8,1.1,'hullg')
    plates(k,2.9,.2,-8.6,3.2,8,1.2); plates(k,2.8,-.8,-8.6,3.2,6,.8,('hulld','gun','hulld'))
    with k.at(0,1.0,-1.4):
        k.lathe(0,0,0,[(2.3,0),(2.45,.15),(2.45,.55),(2.2,.75),(0,.75)],'hullg',40); k.box(0,.7,-.3,3.1,1.5,4.0,'hull',.22,taper=.84); k.box(0,.95,-2.7,2.3,1.2,1.4,'hulld',.14); [k.box(q*1.62,1.0,-.2,.12,.7,2.6,'hulld',.05) for q in (-1,1)]
        k.lathe(0,1.45,1.6,[(0,0),(.95,0),(1.0,.2),(.80,1.4),(.72,1.5),(.66,8.0),(.82,8.2),(.82,9.3),(.60,9.4),(.50,9.4),(.50,8.6),(0,8.6)],'gun',28,rx=90); [k.lathe(0,1.45,3.6+i*1.5,[(.70,0),(.92,.08),(.92,.42),(.70,.5)],'brass' if not v else 'nred',26,rx=90) for i in range(4)]; k.cyl(0,1.45,10.25,.46,.05,'hot',18,rx=90,b=0)
        for q in (-1,1): k.cyl(q*.95,1.25,1.0,.22,5.6,'steel',12,rx=90); k.box(q*.95,1.1,1.0,.6,.6,1.1,'dark',.08)
    for q in (-1,1):
        nacelle(k,q*3.5,-.1,-6.2,.95,5.6,v,'hull'); wedge_p(k,(q*2.6,0,-5.6),(q*3.2,0,-5.6),2.8,2.4,.5,'hulld'); engine(k,q*1.3,-.1,-9.1,.75,**eng(v)); gun(k,q*2.2,.95,-6.4,.6,2); gun(k,q*1.9,.85,3.2,.5,2)
        k.box(q*1.3,-1.5,1.0,.5,.5,6.0,'steel',.08); ports(k,2.95,-.1,-8.4,3.0,16,.14)
    k.box(0,1.05,-6.6,2.2,.9,2.2,'hullg',.12,taper=.85); k.box(0,1.95,-6.5,1.5,.6,1.4,'hull',.08,taper=.85); k.box(0,2.08,-5.78,1.1,.2,.05,'winh',0); antenna(k,.4,2.5,-6.8,1.6); dish(k,-.4,2.5,-6.6,.4,40); greeble(k,-2.2,2.2,-8.6,-4.0,1.1,30,.4); mounts(k,22.,5.6,2.3,1,1)
def carrier(k,v=0):
    """a flat deck with somewhere warm underneath"""
    sw(k,v); r=k.rng; L=34.; wedge(k,-.6,-16.,-8.,6.0,6.6,3.2,3.4,'hulld'); wedge(k,-.6,-8.,9.,6.6,6.2,3.4,3.0,'hull'); wedge(k,-.6,9.,16.5,6.2,3.0,3.0,1.5,'hullg')
    k.box(0,1.1,-.5,8.2,.42,27.,'plated',.08); k.box(0,1.52,-.5,7.6,.03,26.4,'asphalt',0); [k.box(0,1.555,-12+i*2.0,.16,.02,1.1,'line',0) for i in range(13)]; [k.box(q*3.5,1.56,-.5,.08,.03,25.5,'lamp' if not v else 'redg',0) for q in (-1,1)]; [k.box(q*1.2,1.555,9.6-abs(q)*0,.9,.02,.25,'line',0,ry=q*30) for q in (-1,1)]
    for q in (-1,1):
        for i in range(5):
            z=-9.5+i*4.2; k.box(q*3.35,-.95,z,.5,1.7,3.2,'black',.04); k.box(q*3.62,.72,z,.2,.18,3.4,'yellow',.02); k.box(q*3.2,.45,z,.1,.12,2.8,'winh',0); k.box(q*3.2,-.85,z,.2,.08,2.8,'win',0); k.box(q*3.62,-1.05,z,.35,.12,3.4,'hullg',.03); [k.box(q*3.62,-.95,z+s*1.7,.3,1.7,.16,'hulld',.03) for s in (-1,1)]
            if not k.lod: 
                with k.at(q*3.45,-.35,z,ry=90*q,sc=.62): fighter(k,v)
        nacelle(k,q*4.2,-1.0,-12.5,1.15,7.0,v,'hull'); wedge_p(k,(q*3.0,-.8,-11.5),(q*3.9,-.9,-12.),3.6,3.0,.6,'hulld'); ports(k,3.32,1.0,-14,8.5,40,.12); k.box(q*3.2,-2.4,-.5,.4,.5,22.,'gun',.06); [gun(k,q*4.05,1.45,-11+i*7.2,.5,2,ry=q*60) for i in range(4)]
    sw(k,v)
    with k.at(3.0,1.5,-4.5): k.box(0,0,0,1.6,1.5,5.0,'hullg',.12,taper=.9); k.box(0,1.5,.2,1.3,1.1,3.4,'hull',.1,taper=.86); k.box(0,2.6,.4,1.0,.8,2.0,'hullg',.08,taper=.85); [k.box(0,y,z,w,.2,.05,'winh',0) for y,z,w in ((1.95,1.92,1.0),(2.95,1.36,.75),(.8,2.52,1.3))]; ports(k,.82,.7,-2.2,2.2,14,.14); ports(k,.66,2.0,-1.2,1.6,9,.12); antenna(k,.2,3.4,0,2.4); antenna(k,-.3,3.4,.5,1.5); dish(k,0,3.3,-.6,.6,60)
    for i in range(5): z=-11.5+i*1.0
    for z in (-12.,-9.6,3.2,5.6):
        with k.at(-1.6 if z<0 else 1.7,1.95,z,ry=180 if z>0 else 8,sc=.7): fighter(k,v)
    sw(k,v); engine(k,0,-.6,-16.1,1.0,**eng(v)); [engine(k,q*1.8,-.6,-16.1,.8,**eng(v)) for q in (-1,1)]; greeble(k,-2.6,2.6,9.2,14.,.9,26,.5); greeble(k,-2.5,2.5,-15.5,-13.8,1.2,18,.5)
    for q in (-1,0,1): k.light(q*3,-.2,q*7,'#ffc070',8)
    hard(k,'hg0',[(q*2.2,.75,11.2) for q in (-1,1)]); hard(k,'hg1',[(q*3.7,1.55,8.2) for q in (-1,1)]); hard(k,'hs',[(q*3.45,-1.6,10.2) for q in (-1,1)]); hard(k,'hp',[(3.35,-1.9,z) for z in (-9,-1,7)]); hard(k,'hx0',[(3.0,3.0,-8.4)]); hard(k,'hx1',[(0,-2.3,2)]); hard(k,'hx2',[(0,-2.3,-6)])
def barge(k,v=0):
    """rock breaker: a mouth, and somewhere to put it"""
    sw(k,v); r=k.rng; wedge(k,0,-8.,-3.8,3.4,3.6,2.6,2.8,'yellow'); k.box(0,-1.5,.4,1.0,.7,8.6,'gun',.1)
    for i in range(3):
        z=-2.2+i*2.7; k.box(0,-1.0,z,4.2,2.2,2.4,'rust' if i%2 else 'wred',.12); k.box(0,1.15,z,3.7,.25,2.0,'dark',.04); [k.ball(r.uniform(-1.6,1.6),1.25,z+r.uniform(-.8,.8),r.uniform(.22,.5),r.choice(['rock','rockd','brass','rock']),7) for _ in range(16)]; [k.box(q*2.14,-.7,z,.1,1.5,.18,'bronze',.02) for q in (-1,1)]; [k.box(q*2.16,.3,z+.5,.05,.18,.6,'lamp',0) for q in (-1,1)]
    for q in (-1,1):
        for y,s in ((.5,1),(-1.0,-1)):
            P=[(q*1.7,y,5.2),(q*2.7,y+s*.5,6.8),(q*2.2,y+s*.5,8.6),(q*1.0,y+s*.2,9.6)]
            for j in range(3): k.beam(P[j],P[j+1],.62-.1*j,'yellow' if j<2 else 'steel')
            for j in range(5): t=j/4; p=np.array(P[1])*(1-t)+np.array(P[3])*t; k.lathe(p[0]-q*.3,p[1],p[2],[(.22,0),(.0,.7)],'steel',8,rz=q*90)
        k.lathe(q*1.1,-.25,5.2,[(0,0),(.8,0),(.8,.9),(.62,1.0),(.3,2.2),(0,2.4)],'steel',16,rx=90); [k.lathe(q*1.1,-.25,5.35+i*.35,[(.8-.0*i,0),(.95,.08),(.8,.16)],'dark',16,rx=90) for i in range(3)]
        nacelle(k,q*2.4,.1,-6.4,.8,4.2,v,'hulld',2); engine(k,q*.8,0,-8.1,.7,**eng(v)); ports(k,1.8,.5,-7.8,-4,7,.16)
    k.box(0,1.3,-5.4,2.2,1.2,2.2,'hulld',.12,taper=.85); k.box(0,1.75,-4.28,1.7,.4,.06,'winh',0); k.box(0,2.5,-5.6,1.4,.4,1.2,'yellow',.06); [k.ball(q*.6,3.0,-5.6,.13,'fire',8) for q in (-1,1)]; antenna(k,.6,2.9,-5.9,1.4); greeble(k,-1.3,1.3,-7.8,-6.4,1.35,16,.4); k.light(0,0,7,'#ffb050',8)
def surveyor(k,v=0):
    """all ears"""
    sw(k,v); wedge(k,0,-4.2,1.6,1.3,1.2,1.1,1.0,'wblue'); wedge(k,0,1.6,4.0,1.2,.5,1.0,.4,'cream'); k.box(0,.5,1.5,.8,.4,1.0,'hulld',.07,taper=.8); k.box(0,.62,2.03,.62,.18,.05,'winh',0); dish(k,0,.55,-1.4,1.5,0,-30,'cream')
    for q in (-1,1):
        truss(k,(q*.6,0,-.6),(q*4.4,.5,.2),.26,'bronze',.05); dish(k,q*4.4,.5,.2,.62,q*30,-40); k.box(q*2.5,.2,-.25,1.5,.05,1.4,'slate',.01); [k.box(q*2.5,.26,-.8+i*.36,1.45,.02,.03,'steel',0) for i in range(4)]; engine(k,q*.36,0,-4.3,.34,**eng(v)); ports(k,.65,.1,-3.8,1.2,8,.1)
    k.cyl(0,0,4.0,.05,2.4,'steel',8,rx=90); k.ball(0,0,6.4,.16,'cyang',10); greeble(k,-.4,.4,-4,-2.4,.55,12,.24); antenna(k,.4,.5,-3.2,1.8); mounts(k,11.,1.3,1.1,1)
# ---------------------------------------------------------------- parts you can see on the hull. about one unit across, sitting on y=0, facing +z
def base_(k,r=.46): k.lathe(0,0,0,[(r,0),(r*1.05,.05),(r*1.05,.13),(r*.9,.18),(0,.18)],'hulld',24); [k.box(math.cos(a)*r*.92,.17,math.sin(a)*r*.92,.06,.04,.06,'brass',0) for a in np.arange(6)*math.pi/3]
def x_pulse(k): base_(k); k.box(0,.17,-.05,.56,.36,.66,'hullg',.06,taper=.8); [k.cyl(q*.15,.36,.2,.06,.85,'gun',12,rx=90) for q in (-1,1)]; [k.cyl(q*.15,.36,.95,.085,.16,'dark',12,rx=90) for q in (-1,1)]; [k.cyl(q*.15,.36,1.10,.045,.02,'blueg',10,rx=90,b=0) for q in (-1,1)]; k.box(0,.53,-.1,.2,.08,.3,'brass',.02)
def x_cannon(k): base_(k,.5); k.box(0,.17,-.12,.78,.50,.86,'hull',.09,taper=.82); k.box(0,.3,-.6,.5,.34,.3,'hulld',.05); k.lathe(0,.42,.25,[(0,0),(.19,0),(.20,.1),(.14,.4),(.12,1.0),(.18,1.04),(.18,1.28),(.11,1.3),(.09,1.3),(.09,1.1),(0,1.1)],'gun',18,rx=90); k.lathe(0,.42,.5,[(.14,0),(.19,.03),(.19,.12),(.14,.15)],'brass',18,rx=90); k.cyl(0,.42,1.40,.085,.02,'hot',12,rx=90,b=0)
def x_repeater(k):
    base_(k); k.box(0,.17,-.1,.50,.42,.6,'hulld',.06,taper=.85)
    for q in (-1,1):
        for i in range(6): a=i*math.pi/3; k.cyl(q*.22+math.cos(a)*.085,.38+math.sin(a)*.085,.12,.026,.75,'steel',7,rx=90)
        k.lathe(q*.22,.38,.72,[(.12,0),(.135,.02),(.135,.1),(.12,.12)],'dark',14,rx=90); k.lathe(q*.22,.38,.10,[(.12,0),(.14,.02),(.14,.12),(.12,.14)],'brass',14,rx=90); k.cyl(q*.38,.20,-.1,.14,.36,'bronze',12)
def x_lance(k): base_(k,.42); k.box(0,.17,-.2,.40,.34,.9,'wblue',.06,taper=.8); [k.box(q*.10,.34,.85,.055,.13,1.75,'steel',.015) for q in (-1,1)]; k.box(0,.375,.85,.07,.05,1.68,'blueg',0); [k.box(0,.31,.2+i*.36,.36,.20,.07,'hulld',.02) for i in range(4)]; k.ball(0,.40,1.74,.05,'blueh',10)
def x_bubble(k): base_(k,.42); k.ball(0,.40,0,.27,'blueg',18); [rod(k,[(math.cos(a)*.40,.14,math.sin(a)*.40),(math.cos(a)*.40,.45,math.sin(a)*.40),(math.cos(a)*.14,.74,math.sin(a)*.14)],.06,'steel') for a in np.arange(4)*math.pi/2+.4]
def x_deep(k): base_(k,.5); [k.lathe(0,.18+i*.17,0,[(.40-.05*i,0),(.46-.05*i,.03),(.46-.05*i,.10),(.40-.05*i,.13)],'hulld' if i%2 else 'brass',26) for i in range(4)]; k.cyl(0,.18,0,.25,.72,'blueg',20); k.lathe(0,.88,0,[(.28,0),(.3,.04),(.2,.12),(0,.14)],'hullg',20)
def x_quick(k): base_(k,.40); [k.lathe(0,.44,0,[(.30,-.025),(.35,0),(.30,.025),(.27,0)],'blueh',28,rx=a,rz=b) for a,b in ((0,0),(90,0),(0,90))]; k.ball(0,.44,0,.12,'blueh',14); [k.beam((q*.34,.14,0),(q*.36,.40,0),.06,'steel') for q in (-1,1)]
def x_layered(k): [k.box(.04,-.28,-.34+i*.34,.10,.56,.32,('hull','hullg','hull')[i],.03) for i in range(3)]; [k.box(.10,y,-.34+i*.34,.03,.04,.04,'brass',0) for i in range(3) for y in (-.2,.2)]
def x_heavy(k): [k.box(.10,-.36,-.36+i*.37,.24,.72,.36,'hulld' if i%2 else 'gun',.05,taper=.75) for i in range(3)]; k.box(.22,-.06,0,.08,.12,1.10,'yellow',.02); [k.ball(.23,y,-.36+i*.37,.035,'steel',8) for i in range(3) for y in (-.24,.24)]
def x_light(k): [k.box(.05,-.22+i*.16,-.06*i,.05,.10,1.0-.1*i,'cream' if i%2 else 'steel',.02) for i in range(3)]
def cowl(k,m,n): k.lathe(0,0,0,[(1.12,-.9),(1.24,-.8),(1.24,.1),(1.10,.5),(1.04,.5),(1.04,-.9)],m,26,rx=90); [k.box(math.cos(a)*1.24,math.sin(a)*1.24-.07,-.3,.14,.14,1.0,n,.03,rz=math.degrees(a)) for a in np.arange(8)*math.pi/4]
def x_ion(k): cowl(k,'hull','brass')
def x_burner(k): cowl(k,'red','dark'); k.lathe(0,0,-1.7,[(1.45,0),(1.50,.06),(1.14,.9),(1.06,.9),(1.38,0)],'steel',26,rx=90); [k.cyl(math.cos(a)*1.4,math.sin(a)*1.4,-.5,.16,1.1,'copper',10,rx=90) for a in np.arange(4)*math.pi/2+.78]
def x_gyro(k): cowl(k,'wblue','steel'); [k.lathe(0,0,0,[(1.55,-.05),(1.66,0),(1.55,.05),(1.48,0)],'brass',34,rx=a,rz=b) for a,b in ((90,0),(62,0),(90,28))]
def x_computer(k): k.box(0,0,0,.8,.26,.8,'hulld',.06); k.box(0,.26,0,.56,.34,.56,'black',.05,taper=.8); [k.box(s*.26*(1 if not a else 0),.32,s*.26*(1 if a else 0),.02 if not a else .34,.16,.34 if not a else .02,'cyang',0) for s in (-1,1) for a in (0,1)]; antenna(k,.2,.6,.1,.7); antenna(k,-.2,.6,-.1,.5)
def x_drones(k): k.box(0,0,0,.95,.20,1.1,'yellow',.05); [(k.box(x,.20,z,.30,.14,.34,'wwhite',.04),k.box(x,.28,z+.18,.14,.05,.02,'cyang',0),[k.beam((x,.27,z),(x+q*.22,.36,z),.03,'dark') for q in (-1,1)]) for x in (-.26,.26) for z in (-.28,.28)]
def x_scanner(k): k.cyl(0,0,0,.3,.3,'hulld',18); dish(k,0,.26,0,.62,20,-45); k.box(.4,0,-.3,.2,.5,.2,'bronze',.03); k.ball(.4,.58,-.3,.08,'cyang',8)
def x_jammer(k): k.box(0,0,0,.6,.26,.6,'black',.05); [rod(k,[(math.cos(a)*.2,.24,math.sin(a)*.2),(math.cos(a)*.38,.6,math.sin(a)*.38),(math.cos(a)*.22,1.0,math.sin(a)*.22)],.05,'dark') for a in np.arange(5)*math.pi*.4]; k.ball(0,.62,0,.14,'violet',14)
def x_quarters(k): k.box(0,0,0,1.0,.42,1.2,'cream',.08,taper=.9); [k.box(q*.49,.14,-.4+i*.27,.03,.14,.16,'winh',0) for q in (-1,1) for i in range(4)]; k.box(0,.42,-.1,.6,.22,.6,'hullg',.06); k.ball(.25,.5,.4,.10,'leaf',8); k.ball(-.2,.5,.42,.08,'leafl',8); k.cyl(.3,.6,-.25,.05,.25,'copper',8)
def x_bay(k): k.box(0,0,0,1.5,.60,1.7,'hulld',.08,taper=.94); k.box(0,.08,.80,1.16,.40,.16,'black',.02); k.box(0,.44,.885,1.1,.05,.02,'winh',0); k.box(0,.60,0,1.3,.04,1.4,'asphalt',0); [k.box(0,.645,-.5+i*.34,.06,.01,.2,'line',0) for i in range(4)]; 
def x_relic(k): k.ball(0,.55,0,.22,'hushg',18); [rod(k,[(math.cos(a)*.42,0,math.sin(a)*.42),(math.cos(a+.5)*.48,.5,math.sin(a+.5)*.48),(math.cos(a+1.1)*.12,1.0,math.sin(a+1.1)*.12)],.08,'bone',t1=.03) for a in np.arange(5)*math.pi*.4]
# ---------------------------------------------------------------- what holds the gates. each one is its own animal
def arc(a,r,y,n=1): return (math.cos(a)*r,y,math.sin(a)*r)
def b_keeper(k):
    """a lighthouse nobody has come home to. the lantern turns"""
    r=k.rng; 
    for q in (1,-1):
        for i in range(9): y=q*(3.2+i*2.0); R=4.4-.36*i; k.lathe(0,min(y,y+q*1.7),0,[(0,0),(R*1.0,0),(R*.93,1.7),(0,1.7)],'bone' if i%2 else 'boned',30); k.lathe(0,y,0,[(R*1.0,-.12),(R*1.12,0),(R*1.0,.12),(R*.92,0)],'brass',34); [k.box(*[math.cos(a)*R*.96,y+q*.55,math.sin(a)*R*.96],.16,.75,.28,'lamp' if (i+j)%3 else 'dark',0,ry=-math.degrees(a)) for j,a in enumerate(np.arange(6)*math.pi/3+i*.4)]
        k.lathe(0,q*21.2,0,[(0,0),(1.2,0),(.15,q*2.8),(0,q*2.8)],'boned',16)
    k.lathe(0,-3.0,0,[(0,0),(5.2,0),(5.6,.4),(5.2,.9),(0,.9)],'boned',40); k.lathe(0,2.1,0,[(0,0),(5.2,0),(5.6,.5),(5.2,.9),(0,.9)],'boned',40); k.cyl(0,-2.1,0,2.1,4.2,'lamp',26); [k.beam(arc(a,4.9,-2.2),arc(a,4.9,2.2),.34,'bone') for a in np.arange(10)*math.pi/5]
    for R,tl,m in ((13.5,18,'bone'),(16.5,-24,'boned')):
        with k.at(rx=tl):
            for i in range(60):
                if m=='boned' and 40<i<52: continue
                a,b=i*math.pi/30,(i+1)*math.pi/30; k.beam(arc(a,R,0),arc(b,R,0),1.2,m,.8); 
                if i%5==0: k.box(*arc(a,R+.5,-.5),1.6,1.0,2.4,'boned' if m=='bone' else 'bone',.15,ry=-math.degrees(a)); k.box(*arc(a,R+1.35,-.25),.12,.5,1.2,'lamp',0,ry=-math.degrees(a))
                if i%10==3: k.beam(arc(a,R,0),arc(a+.25,R-4.5,r.uniform(-1,1)),.22,'boned')
    k.light(0,0,0,'#ffcf80',60)
def b_lamp(k):
    k.ball(0,0,0,1.5,'lamp',22); [rod(k,[arc(a,.6,-3.2),arc(a+.2,2.5,-1.4),arc(a+.4,2.6,1.2),arc(a+.6,.5,3.4)],.34,'bone',t1=.2) for a in np.arange(6)*math.pi/3]; k.lathe(0,-3.6,0,[(0,0),(.9,.1),(.6,.7),(0,.7)],'brass',14); k.lathe(0,3.3,0,[(0,0),(.7,0),(.1,1.6),(0,1.6)],'brass',14)
def b_reed(k):
    """a blade that learned to want things"""
    Z=np.linspace(-17,15,40); f=(Z+17)/32; w=.25+1.75*np.sin(np.minimum(1,f*1.1)*2.75)**1.3; blade(k,[(0,.7*math.sin((z+17)*.12),z) for z in Z],w*.75,w*1.15,'bone')
    for i in range(12): z=-13+i*2.2; rod(k,[(0,1.5+.5*math.sin(i),z),(0,3.0+1.2*math.sin(i*.4+.3),z-1.4),(0,3.4+1.4*math.sin(i*.4+.3),z-3.2)],.5,'boned',t1=.06)
    for q in (-1,1):
        rod(k,[(q*.6,.6,4),(q*5.5,1.6,1.0),(q*9.5,1.2,6.5),(q*10.6,.2,14.5),(q*8.4,-.4,21.0)],.85,'bone',t1=.10); rod(k,[(q*9.4,1.2,6.5),(q*10.2,.2,13.),(q*8.4,-.4,20.5)],.22,'cyang',t1=.06)
        rod(k,[(q*.5,.4,-3),(q*4.2,-1.2,-5.5),(q*6.4,-2.0,-1.0),(q*6.0,-2.2,5.0)],.55,'boned',t1=.08); rod(k,[(q*.4,.8,-8),(q*3.0,2.4,-12),(q*3.6,2.0,-19)],.40,'bone',t1=.06)
        for i in range(7): z=-11+i*2.5; rod(k,[(q*.5,.6,z),(q*1.7,.2,z-.6),(q*1.9,-1.0,z+.3)],.20,'boned',t1=.06)
        k.ball(q*.75,1.15,11.6,.34,'cyang',12)
    for i in range(8): k.ball(0,-.2+.15*math.sin(i),-10+i*2.6,.30+.16*math.sin(i*.45),'cyang',12)
    rod(k,[(0,.9,12.5),(0,1.1,16.5),(0,.2,22.0)],.9,'bone',t1=.05)
def b_bell(k):
    """the one who leads the singing"""
    P=[(0,11.0),(1.2,10.8),(2.0,9.8),(2.6,7.5),(3.6,4.0),(5.4,0.6),(8.2,-2.4),(9.2,-3.0),(9.0,-3.7),(7.6,-3.2),(4.8,0),(3.2,3.6),(2.2,7.4),(0,9.4)]
    k.lathe(0,0,0,P[::-1],'bone',44,smooth=True); [k.lathe(0,y,0,[(R,-.2),(R+.4,0),(R,.2),(R-.2,0)],'brass',46) for y,R in ((7.4,2.65),(3.9,3.7),(.5,5.5),(-2.5,8.35))]; k.ball(0,-1.5,0,2.0,'hushg',24); k.cyl(0,0,0,.35,8.,'boned',12)
    for i in range(12): a=i*math.pi/6; rod(k,[arc(a,8.8,-3.2),arc(a+.15,9.6,-7),arc(a+.4,8.2+1.2*(i%2),-12),arc(a+.8,9.4,-17-2.5*(i%3))],.46,'boned',t1=.06); k.ball(*arc(a+.8,9.4,-17-2.5*(i%3)),.22,'hushg',8)
    for i in range(6): a=i*math.pi/3+.26; k.box(*arc(a,4.45,.7),.5,2.6,.9,'hushg',.05,ry=-math.degrees(a)); rod(k,[arc(a,5.2,1.0),arc(a,8.5,5.5),arc(a+.1,7.2,11.5),arc(a+.2,3.0,14.5)],.5,'bone',t1=.1)
    k.ball(0,12.0,0,.9,'hushg',16)
def b_voice(k):
    k.lathe(0,0,0,[(0,3.6),(.7,3.4),(1.0,2.2),(1.6,.4),(2.6,-.9),(2.5,-1.3),(1.5,-.3),(.6,2.0),(0,2.4)][::-1],'bone',30,smooth=True); k.ball(0,-.5,0,.75,'hushg',16); k.lathe(0,.4,0,[(1.6,-.1),(1.8,0),(1.6,.1),(1.5,0)],'brass',30); k.box(0,.7,1.25,1.5,.30,.5,'hushg',.05)
    for i in range(5): a=i*math.pi*.4; rod(k,[arc(a,2.3,-1.1),arc(a+.3,2.6,-2.6),arc(a+.8,1.8,-4.4)],.2,'boned',t1=.04)
def b_riba(k):
    """the head of it"""
    for q in (-1,1):
        rod(k,[(q*2.0,0,-10),(q*4.6,1.2,-4),(q*4.2,.8,4),(q*1.6,-.6,13)],1.9,'bone',t1=.5); rod(k,[(q*1.4,2.6,-10),(q*2.8,4.2,-4),(q*2.2,3.2,4),(q*.6,1.0,12)],1.5,'boned',t1=.4); rod(k,[(q*1.6,-2.4,-9),(q*3.6,-3.4,-2),(q*3.0,-3.0,6),(q*1.0,-2.0,12.5)],1.2,'bone',t1=.3); k.ball(q*3.6,2.2,2.6,.95,'fire',18); k.lathe(q*3.6,2.2,2.6,[(1.05,-.15),(1.35,0),(1.05,.15),(.95,0)],'boned',20,rz=90)
        for i in range(6): z=1.5+i*2.0; rod(k,[(q*(3.6-.42*i),-.6,z),(q*(3.2-.42*i),-1.6,z+.2),(q*(2.4-.36*i),-2.4,z+.9)],.42,'steel',t1=.06)
        rod(k,[(q*3.2,3.4,-5),(q*6.5,6.4,-9),(q*7.4,7.0,-15)],.9,'bone',t1=.08)
    k.lathe(0,0,-10.5,[(0,0),(4.0,0),(4.6,1.2),(4.0,2.6),(0,2.6)],'boned',26,rx=90); k.ball(0,0,-5,2.3,'hot',20); rod(k,[(0,4.2,-10),(0,5.2,-4),(0,3.6,4),(0,1.0,13)],1.6,'bone',t1=.4); k.light(0,0,0,'#ff8030',40)
def b_ribs(k):
    """one length of it. there are always more"""
    k.lathe(0,0,-4.5,[(0,0),(1.9,0),(2.3,1.4),(2.3,7.2),(1.7,9.0),(0,9.0)],'boned',22,rx=90); k.ball(0,-.2,0,1.5,'hot',16)
    for i in range(3):
        z=-3.0+i*3.0
        for q in (-1,1): rod(k,[(0,2.6,z),(q*3.6,2.4,z+.2),(q*5.0,-.8,z+.8),(q*3.2,-4.4,z+1.8),(q*.9,-5.6,z+2.6)],1.0-.08*abs(i-1),'bone',t1=.22)
        k.box(0,2.2,z,1.5,2.2,2.3,'bone',.3,taper=.5,td=.5)
    for q in (-1,1): k.box(q*4.2,.2,.5,.9,1.6,4.6,'boned',.2); k.box(q*4.7,.6,.5,.12,.5,2.6,'fire',0)
def b_ribt(k):
    for i in range(7): z=6-i*2.6; s=1.0-.12*i; k.lathe(0,0,z-2.2,[(0,0),(1.7*s,0),(2.1*s,.8),(1.8*s,2.3),(0,2.3)],'boned',18,rx=90); [rod(k,[(0,2.0*s,z),(q*3.4*s,1.6*s,z),(q*4.2*s,-1.0*s,z-.8),(q*2.2*s,-3.4*s,z-1.6)],.7*s,'bone',t1=.1) for q in (-1,1)]
    for q in (-1,0,1): rod(k,[(0,0,-11),(q*1.6,.8-abs(q),-15),(q*3.6,1.6-2*abs(q),-21)],.9,'bone',t1=.06)
def b_manta(k):
    """most of it is the part you can't see"""
    nz=[56,28,10][k.lod]; nx=[30,14,5][k.lod]
    for q in (-1,1):
        for up in (1,-1):
            P=[];Nn=[]
            for i in range(nz+1):
                t=i/nz; w=.9+17.5*math.sin(min(math.pi,t*2.75+.18))**1.35*(1-.22*t)
                for j in range(nx+1): g=j/nx; x=q*w*g; th=(1.5*(1-g)**.8)*math.sin(min(math.pi,t*2.9+.1))**.6+.04; P.append((x,.9*math.sin(g*2.4)-2.6*g**3+up*th*(1 if up>0 else .6)+.12*math.sin(i*1.35)*(1-g)*up,-10+20*t-6.5*g**1.7)); Nn.append((q*.25*g,up,0))
            P=np.array(P);Nn=np.array(Nn,float); k.add(P,Nn,grid(nz,nx),'nhulld' if up>0 else 'black')
        for i in range(9):
            t=(i+1)/10; w=.9+17.5*math.sin(min(math.pi,t*2.75+.18))**1.35*(1-.22*t); R=[(q*w*g,.9*math.sin(g*2.4)-2.6*g**3+(1.5*(1-g)**.8)*math.sin(min(math.pi,t*2.9+.1))**.6+.14,-10+20*t-6.5*g**1.7) for g in np.linspace(.05,.97,9)]; rod(k,R,.42,'boned' if i%2 else 'nhull',t1=.06); [k.ball(R[j][0],R[j][1]+.1,R[j][2],.17,'blueh',8) for j in (2,4,6) if (i+j)%3]
    for q in (-1,1): rod(k,[(q*1.2,.2,8.5),(q*2.8,.4,12),(q*1.8,-.2,15.5)],.8,'nhulld',t1=.1); k.ball(q*1.5,.55,9.2,.40,'blueh',12); rod(k,[(q*.6,0,-9),(q*1.6,1.4,-15),(q*.6,.2,-23)],.5,'black',t1=.05)
    rod(k,[(0,1.4,-8),(0,1.7,0),(0,1.0,9)],1.6,'nhulld',t1=.6); [k.ball(0,-.8,-6+i*2.6,.55-.06*abs(i-2),'blueg',12) for i in range(6)]
def spire(k,x,y,z,h,R,g='win'):
    with k.at(x,y,z):
        k.lathe(0,0,0,[(0,0),(R,0),(R*.94,h*.42),(R*1.08,h*.43),(R*1.08,h*.46),(R*.80,h*.47),(R*.74,h*.62),(R*.86,h*.63),(R*.60,h*.66),(.06,h),(0,h)],'bone',12)
        for a in np.arange(6)*math.pi/3+.26:
            k.box(*arc(a,R*.93,h*.08),.12,h*.28,R*.40,g,.02,ry=-math.degrees(a)); k.box(*arc(a,R*.73,h*.49),.10,h*.10,R*.26,g,.02,ry=-math.degrees(a)); k.lathe(*arc(a,R*1.0,h*.45),[(0,0),(R*.16,0),(.03,h*.17),(0,h*.17)],'boned',8)
def b_cath(k):
    """a church with engines. every window is lit and there is nobody inside"""
    wedge(k,-2,-34,-22,11,14,9,11,'boned'); wedge(k,-2,-22,18,14,12,11,10,'bone'); wedge(k,-2,18,36,12,4,10,4,'boned',u=-1)
    k.box(0,3.2,-3,9.5,9.,34,'bone',.4); 
    n=k; [k.beam((q*4.75,12.2,z),(0,17.5,z),.9,'boned') for q in (-1,1) for z in np.arange(-19,15,2.2)]; [k.box(q*2.4,14.6,-3,5.6,.35,33.5,'slate',.05,rz=-q*48) for q in (-1,1)]
    for q in (-1,1):
        for i in range(9):
            z=-17+i*3.7; k.box(q*4.85,5.0,z,.2,5.4,1.7,'win' if i%3 else 'redg',.02); k.lathe(q*4.85,10.4,z,[(0,-.1),(.85,-.1),(.85,.1),(0,.1)],'win' if i%3 else 'redg',14,rz=90); rod(k,[(q*4.9,11.0,z+1.8),(q*8.0,9.6,z+1.8),(q*9.2,4.5,z+1.8)],.6,'bone',t1=.5); k.box(q*9.2,1.5,z+1.8,.9,3.2,1.1,'boned',.1); k.lathe(q*9.2,4.8,z+1.8,[(0,0),(.5,0),(.05,2.6),(0,2.6)],'bone',8)
        for i in range(6): z=-18+i*6; k.box(q*6.9,-3.4,z,1.2,3.0,4.2,'hulld',.2); [k.cyl(q*7.4,-2.0,z-1.2+j*1.2,.30,1.5,'gun',12,rz=-q*90) for j in range(3)]
        spire(k,q*4.2,2.0,17,26,2.7); spire(k,q*5.4,2.0,-21,17,1.9,'redg')
    spire(k,0,10,-4,27,3.0,'redg')
    with k.at(0,8.6,20.2): k.lathe(0,0,0,[(0,0),(3.5,0),(4.2,.2),(4.2,.9),(3.5,1.0),(3.4,.4),(0,.4)],'bone',44,rx=90); [k.box(math.cos(a)*1.9-.0,math.sin(a)*1.9-.65,.45,1.3,1.3,.1,('redg','win','blueg','violet')[i%4],.02,rz=math.degrees(a)) for i,a in enumerate(np.arange(12)*math.pi/6)]; k.cyl(0,0,.4,.9,.2,'winh',20,rx=90); [k.beam((0,0,.7),(math.cos(a)*3.6,math.sin(a)*3.6,.7),.16,'boned') for a in np.arange(12)*math.pi/6+.26]
    k.box(0,-.5,24,4.4,6.2,1.2,'bone',.2); k.box(0,0,24.65,2.6,4.6,.1,'winh',0)
    for i in range(9): k.box(0,-7.2-i*.5,-20+i*5,6-.5*i,.9,4.0,'boned',.2)
    for x,y in ((-4,-2),(4,-2),(0,-4.6),(0,1.2)): k.lathe(x,y,-34.2,[(0,0),(2.1,0),(2.4,-1.8),(1.9,-1.8),(1.6,-.3),(0,-.3)],'gun',24,rx=90); k.cyl(x,y,-34.6,1.6,.1,'redg',20,rx=90,b=0)
    [k.light(0,7,z,'#ffa040',60) for z in (-14,0,14)]
def b_throne(k):
    """it sat down a long time ago, and the red light started"""
    k.swap.update(bone='nhull',boned='nhulld')
    k.lathe(0,-6,0,[(0,0),(15,0),(17,1.2),(17,2.4),(13.5,3.2),(13,5),(9.5,5.6),(9,7.4),(0,7.4)],'nhull',48); [k.box(*arc(a,15.6,-4.2),1.6,1.0,2.6,'nred',.15,ry=-math.degrees(a)) for a in np.arange(20)*math.pi/10]; [k.box(*arc(a,13.2,-1.8),.15,1.5,1.4,'redg',0,ry=-math.degrees(a)) for a in np.arange(26)*math.pi/13]
    k.box(0,1.2,-3.5,11,15,3.0,'nhull',.4,taper=.8); k.box(0,15,-3.6,8.6,9,2.4,'nhulld',.3,taper=.62); k.box(0,1.2,1.5,10,4.5,7.5,'nred',.4); [k.box(q*6.2,1.2,1.6,2.2,8.0,8.4,'nhull',.35,taper=.85) for q in (-1,1)]; [k.box(q*6.2,9.2,2.0,2.6,1.0,9.0,'nred',.2) for q in (-1,1)]
    k.ball(0,11.2,-.6,3.4,'redg',30); [k.lathe(0,11.2,-.6,[(3.9+.5*i,-.22),(4.3+.5*i,0),(3.9+.5*i,.22),(3.7+.5*i,0)],'brass',44,rx=a,rz=b) for i,(a,b) in enumerate(((90,0),(60,30),(120,40)))]
    for i in range(13):
        a=(i-6)*.235; h=15-.28*(i-6)**2*.9+(3 if i%2==0 else 0); p=(math.sin(a)*6.6,21+math.cos(a)*2.0,-3.8); q=(math.sin(a)*(6.6+h),21+math.cos(a)*(2.0+h),-5.5); rod(k,[p,((p[0]+q[0])/2,(p[1]+q[1])/2,-2.6),q],1.15,'nhull' if i%2 else 'nred',t1=.08); k.ball(*q,.40,'redg',10)
    for q in (-1,1):
        rod(k,[(q*9,-3,-2),(q*19,1,-6),(q*27,-2,4),(q*29,-5,17),(q*24,-6,28)],3.0,'nhull',t1=.3); rod(k,[(q*19,2.4,-6),(q*27,-.4,4),(q*29,-3.8,17)],.5,'redg',t1=.15); rod(k,[(q*9,-4,-6),(q*16,-8,-16),(q*15,-12,-27)],2.2,'nhulld',t1=.2)
        for i in range(6): t=i/5; k.box(q*(17+10*t),-1-2*t,-5+16*t,1.3,3.5-1.4*t,2.2,'nred',.2,rz=-q*20)
    k.lathe(0,-6,0,[(0,0),(8,0),(6,-3),(6.4,-4),(3.2,-8),(.3,-19),(0,-19)],'nhulld',30); k.ball(0,-13.5,0,1.6,'redg',16); k.light(0,11,3,'#ff3020',160); k.light(0,-2,12,'#ff3020',60)

# ---- the deeper guns. each is a turret with barrels you can tell apart from a distance
def turret_(k,w=.62,h=.40,m='hull'):
    base_(k,.48); k.lathe(0,.12,0,[(0,0),(.40,0),(.42,.05),(.38,.16),(0,.18)],'gun',22); k.box(0,.24,-.06,w,h,.72,m,.07,taper=.8); k.box(0,.24+h*.5,-.08,w*.7,.05,.56,'hulld',.02)
    [k.box(q*w*.5,.26,-.1,.04,.16,.3,'brass',.01) for q in (-1,1)]
def x_laser(k):
    turret_(k,.5,.34,'wblue'); k.cyl(0,.40,.22,.07,1.15,'steel',14,rx=90); [k.lathe(0,.40,.30+i*.28,[(.10,0),(.115,.02),(.115,.08),(.10,.1)],'blueg' if i%2 else 'brass',14,rx=90) for i in range(3)]
    k.lathe(0,.40,1.36,[(.06,0),(.12,.04),(.12,.14),(.05,.18)],'dark',14,rx=90); k.ball(0,.40,1.48,.05,'blueh',10); k.box(0,.52,-.2,.18,.12,.3,'blueg',.02)
def x_rocket(k):
    turret_(k,.72,.46,'hullg')
    for q in (-1,1):
        k.box(q*.30,.44,.25,.30,.38,.70,'hulld',.05)
        for i in range(3):
            for j in range(2): k.cyl(q*.30+(i-1)*.085,.36+j*.15,.62,.035,.04,'redg',8,rx=90); k.lathe(q*.30+(i-1)*.085,.36+j*.15,.58,[(.045,0),(.05,.03),(.05,.05)],'dark',8,rx=90)
    k.box(0,.62,-.2,.12,.18,.12,'yellow',.02)
def x_plasma(k):
    turret_(k,.6,.40,'hull'); k.cyl(0,.42,.18,.11,.70,'gun',16,rx=90)
    for i in range(4): k.lathe(0,.42,.30+i*.16,[(.14,0),(.18,.02),(.18,.08),(.14,.1)],'brass',16,rx=90)
    k.ball(0,.42,.98,.15,'violet',14); [k.beam((q*.14,.42,.85),(q*.16,.42,1.12),.03,'steel') for q in (-1,1)]; k.ball(0,.62,-.15,.09,'violet',10)
def x_rail(k):
    turret_(k,.56,.36,'hulld'); [k.box(q*.08,.42,.75,.05,.10,1.9,'steel',.01) for q in (-1,1)]; k.box(0,.42,.75,.06,.04,1.86,'cyang',0)
    [k.box(0,.42,.0+i*.4,.30,.22,.07,'brass',.02) for i in range(5)]; k.box(0,.42,1.72,.26,.16,.1,'dark',.02)
def x_tesla(k):
    turret_(k,.5,.32,'cream'); k.cyl(0,.38,0,.06,.6,'steel',10)
    for i in range(4): k.lathe(0,.42+i*.12,0,[(.10+.04*(i%2),-.03),(.16+.04*(i%2),0),(.10+.04*(i%2),.03)],'copper',18)
    k.ball(0,1.0,0,.13,'blueg',14); [k.beam((0,1.0,0),(math.cos(a)*.22,1.14,math.sin(a)*.22),.02,'cyang') for a in np.arange(5)*math.pi*.4]
def x_breaker(k):
    turret_(k,.80,.52,'gun'); k.lathe(0,.46,.25,[(0,0),(.24,0),(.26,.1),(.18,.4),(.16,1.2),(.24,1.26),(.24,1.5),(.14,1.52),(0,1.52)],'gun',18,rx=90)
    [k.lathe(0,.46,.6+i*.3,[(.19,0),(.21,.03),(.21,.1),(.19,.12)],'redg' if i==1 else 'brass',18,rx=90) for i in range(3)]; k.box(0,.82,-.2,.4,.14,.5,'hulld',.04); k.ball(0,.46,1.80,.08,'redg',10)

def b_mirror(k,v=0):
    """the Mirror: a ring of glass blades round a cold eye"""
    r=k.rng
    k.ball(0,0,0,2.6,'blueg',26); k.ball(0,0,2.1,1.0,'ice',18); k.lathe(0,0,0,[(2.8,-.4),(3.3,-.2),(3.3,.2),(2.8,.4),(2.6,0)],'gun',40,rx=90)
    for i in range(14):
        a=i*math.pi*2/14; c,s=math.cos(a),math.sin(a); L=r.uniform(3.6,6.2)
        k.box(c*(3.4+L*.5),s*(3.4+L*.5),r.uniform(-.4,.4),L,.18+r.uniform(0,.15),.9,'icel' if i%3 else 'ice',.02,rz=math.degrees(a)); k.box(c*3.5,s*3.5,0,.6,.5,1.2,'steel',.06,rz=math.degrees(a))
    for R,m in ((9.6,'brass'),(10.4,'gun')): k.lathe(0,0,0,[(R,-.3),(R+.5,-.2),(R+.5,.2),(R,.3)],m,64,rx=90)
    for i in range(6):
        a=i*math.pi/3+.26; c,s=math.cos(a),math.sin(a); k.box(c*10.2,s*10.2,0,1.4,1.4,1.4,'icel',.05,rz=math.degrees(a)+45); k.ball(c*10.2,s*10.2,.9,.32,'cyang',10)
    k.ball(0,0,2.4,.9,'white' if False else 'winh',16); k.ball(0,0,3.1,.42,'black',12)
    k.cyl(0,0,-1.6,.7,3.2,'hulld',16,rx=90); hard(k,'engine',[(0,0,-3.3),(.6,0,0)])
def b_post(k):
    """a Dominion outpost: a walled hub bolted to a rock, half of it still scaffolding"""
    k.ball(0,-6,0,9,'rockd',16); k.ball(4,-8,3,6,'rock',12)
    k.cyl(0,0,0,11,2.2,'nhulld',24); k.cyl(0,1.6,0,9.5,1.2,'nhull',24)
    for i in range(8):
        a=i*math.pi/4; x,z=math.cos(a)*10.4,math.sin(a)*10.4
        k.cyl(x,2.2,z,1.2,4.5,'nhull',10); k.cyl(x,4.8,z,1.4,.6,'nred',10); k.box(x,4.0,z,.3,.5,.3,'lamp',0)
    k.box(0,4,0,6,5,6,'nhulld',.4,taper=.8); k.box(0,7.2,0,4,2,4,'nhull',.3,taper=.7); k.cyl(0,9.5,0,.3,3,'steel',8); k.ball(0,11.2,0,.6,'nred',8)
    for sx in (-1,1):
        k.box(sx*3.05,5,0,.05,.6,3.5,'win',0); k.box(0,5,sx*3.05,3.5,.6,.05,'win',0)
    for q in (0,1,2):  # docking arms
        a=q*2*math.pi/3+.4; d=(math.cos(a),math.sin(a))
        k.box(d[0]*15,1,d[1]*15,2,1.2,2,'nhull',.2); k.beam((d[0]*11,1,d[1]*11),(d[0]*18,1,d[1]*18),.5,'nhulld'); k.box(d[0]*18.5,1,d[1]*18.5,1.2,2.4,1.2,'nred',.2)
    for i in range(6):  # unfinished side: scaffold
        x=-14+i*1.6; k.beam((x,-2,-6),(x,6,-6),.12,'steel'); k.beam((x,-2,-9),(x,6,-9),.12,'steel'); k.beam((x,6,-6),(x,6,-9),.1,'steel')
    k.beam((-14,2,-6),(-6,2,-6),.1,'steel'); k.beam((-14,6,-9),(-6,6,-9),.1,'steel'); k.box(-10,0,-7.5,3,.3,2,'orange',.05)
def b_fort(k):
    """the gatehouse: a ring wall with towers, built round the mouth of a gate"""
    for i in range(16):
        a=i*math.pi/8; x,z=math.cos(a)*16,math.sin(a)*16
        k.box(x,0,z,3.4,3.2,1.6,'nhulld',.2); 
        if i%4==0: k.cyl(x,2.5,z,1.6,6,'nhull',12); k.lathe(x,5.6,z,[(0,0),(1.9,0),(1.4,1.2),(0,2.4)],'nred',12); k.box(x,4,z,.4,.4,.4,'lamp',0)
        else: k.box(x,1.9,z,3.4,.6,1.8,'nhull',.1); k.box(x,2.4,z,.5,.5,.5,'nred',.05)
    k.cyl(0,-1,0,14,.8,'nhulld',32); k.cyl(0,-.4,0,6,1.2,'nhull',20); k.ball(0,2,0,3,'nred',14); k.box(0,2,0,.5,6,.5,'dark',.05)
    for i in range(4): a=i*math.pi/2+math.pi/4; k.beam((0,1,0),(math.cos(a)*15,1,math.sin(a)*15),.45,'nhull')
def b_pylon(k):
    """a Dominion shield generator: a crimson pylon with a hot heart"""
    k.cyl(0,-3,0,2.2,1,'nhulld',12); k.lathe(0,-2.5,0,[(0,0),(1.6,0),(.8,3.5),(1.2,5.5),(0,6.5)],'nhull',12)
    k.ball(0,1.2,0,1.0,'fire',14)
    for i in range(3): a=i*2*math.pi/3; k.beam((math.cos(a)*2,-3,math.sin(a)*2),(math.cos(a)*.8,3,math.sin(a)*.8),.22,'nred')
    k.beam((0,3.6,0),(0,5.6,0),.15,'steel'); k.ball(0,5.7,0,.35,'lamp',8)
