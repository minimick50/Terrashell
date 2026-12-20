"""Nothing may stand in a road, a wall or anything else.
A city is built twice. The first pass records every road, deck and wall. In the second, each object is measured as it is
made and slid to the nearest clear, supported spot, or left out when there is none. The plan is kept per city so the
far-away versions of the model move in exactly the same way."""
import numpy as np, math, functools, json, os
import parts
C=.1; CY=.15; N=200; NY=134; O=10.0
BIG={'tank','reactor','building','gantry','beast','mech','crane','chimney','stall','campfire','machine','turret','dish','antenna','conveyor','gatehouse'}
SMALL={'person','clutter','lamp','truck','tree','barrel','crate','rockm','crystal'}
FREE={'rockm','crystal','tree','chimney','antenna','dish','blob'}      # allowed to touch their own kind and what they grow out of
def samples(P,I,dens=260,rng=np.random.default_rng(3)):
    a,b,c=P[I[:,0]],P[I[:,1]],P[I[:,2]]; ar=np.linalg.norm(np.cross(b-a,c-a),axis=1)/2; n=np.maximum(1,(ar*dens).astype(int)); n=np.minimum(n,4000)
    i=np.repeat(np.arange(len(I)),n); u=rng.random(len(i)); v=rng.random(len(i)); f=u+v>1; u[f]=1-u[f]; v[f]=1-v[f]
    return np.concatenate([a[i]+(b[i]-a[i])*u[:,None]+(c[i]-a[i])*v[:,None],P])
def cells(p):
    q=np.stack([np.floor((p[:,0]+O)/C),np.floor((p[:,1]+O)/CY),np.floor((p[:,2]+O)/C)],1).astype(int); q=np.clip(q,0,[N-1,NY-1,N-1]); return np.unique(q,axis=0)
class Plan:
    def __init__(s): s.mode='off'; s.depth=0; s.roads=[]; s.decks=[]; s.static=np.zeros((N,NY,N),bool); s.move={}; s.i=0; s.log=[]; s.mark=0; s.wets=[]
    def start2(s):
        s.road=np.zeros((N,NY,N),bool); s.obj=np.zeros((N,NY,N),bool); s.i=0
        g=(np.arange(N)+.5)*C-O; X,Z=np.meshgrid(g,g,indexing='ij')
        for pts,hw in s.roads:
            for p in pts:
                a=int((p[0]-hw+O)/C); b=int((p[0]+hw+O)/C)+1; c=int((p[2]-hw+O)/C); d=int((p[2]+hw+O)/C)+1; a,c=max(a,0),max(c,0); m=(X[a:b,c:d]-p[0])**2+(Z[a:b,c:d]-p[2])**2<hw*hw
                y0=int((p[1]-.2+O)/CY); y1=int((p[1]+1.0+O)/CY)
                s.road[a:b,y0:y1+1,c:d]|=m[:,None,:]
        from shapely import contains_xy
        for poly,y in s.wets: m=contains_xy(poly.buffer(.15),X,Z); a=int((y-.1+O)/CY); s.road[:,a:a+8,:]|=m[:,None,:]
        s.deck=[(y,poly) for y,poly in s.decks]
PL=Plan()
def slab_seen(poly,y1,m):
    if m=='water': wet(poly,y1)
    if PL.mode=='dry' and PL.depth==0 and poly.area>1.2: PL.decks.append((y1,poly))
def wet(poly,y):
    if PL.mode=='dry': PL.wets.append((poly,y))
def road_seen(p,w,walk): PL.roads.append((np.asarray(p),w/2+(.62 if walk else .12)))
from shapely.geometry import Point,MultiPoint
from shapely.prepared import prep
def supported(foot,y):
    best=[q for h,q in PL.deck if abs(h-y)<.16]
    if not best: return None
    if not hasattr(PL,'un'): PL.un={}
    k=round(y,1)
    if k not in PL.un:
        from shapely.ops import unary_union
        PL.un[k]=prep(unary_union([q.buffer(.02) for q in best]))
    return PL.un[k].contains(foot)
def wrap(name,fn):
    @functools.wraps(fn)
    def w(k,*a,**q):
        if PL.mode=='off' or PL.depth: return fn(k,*a,**q)
        PL.depth+=1; i=PL.i; PL.i+=1; n0=len(k.P); l0=len(k.lights); v0=len(k.vents); base=k.n
        try: r=fn(k,*a,**q)
        finally: PL.depth-=1
        if PL.mode=='dry': PL.objs.append((n0,len(k.P))); return r
        if PL.mode=='apply': mv=PL.move.get(str(i))
        else: mv=solve(k,name,n0,base,i)
        if mv is None or mv==[0,0]: return r
        if mv=='drop':
            for L in (k.P,k.N,k.C,k.E,k.A,k.I): del L[n0:]
            k.n=base; del k.lights[l0:]; del k.vents[v0:]; return r
        d=np.array([mv[0],0,mv[1]])
        for j in range(n0,len(k.P)): k.P[j]=k.P[j]+d
        for L,z in ((k.lights,l0),(k.vents,v0)):
            for j in range(z,len(L)): L[j][0]+=mv[0]; L[j][2]+=mv[1]
        return r
    return w
def solve(k,name,n0,base,i):
    if len(k.P)==n0: return None
    P=np.concatenate(k.P[n0:]); I=np.concatenate(k.I[n0:])-base; y=P[:,1].min(); c=cells(samples(P,I)); low=c[:,1]<=int((y+.12+O)/CY); body=c[~low] if (~low).sum()>3 else c
    ft=MultiPoint(P[P[:,1]<y+.3][:,[0,2]]).convex_hull.buffer(-.06 if name!='person' else -.02); ft=ft if not ft.is_empty else Point(P[:,0].mean(),P[:,2].mean())
    from shapely.affinity import translate
    key=body[:,0]*N+body[:,2]; o_=np.argsort(key); kk,ix=np.unique(key[o_],return_index=True); lo=np.minimum.reduceat(body[o_,1],ix); hi=np.maximum.reduceat(body[o_,1],ix)
    fl=np.concatenate([np.stack([np.full(b-a+1,u//N),np.arange(a,b+1),np.full(b-a+1,u%N)],1) for u,a,b in zip(kk,lo,hi)]) if name not in('gantry','crane','conveyor') else body
    sup0=supported(ft.centroid,y); on_deck=sup0 is not None and y<9
    tol_o=.03 if name in BIG else .05; tol_s=.10 if name in BIG else .06
    rad=np.hypot(P[:,0],P[:,2]); 
    def bad(dx,dz):
        e=np.array([int(round(dx/C)),0,int(round(dz/C))]); q=body+e
        if (q[:,0].min()<0) or (q[:,2].min()<0) or q[:,0].max()>=N or q[:,2].max()>=N: return 9
        if dx or dz:
            if np.sqrt((P[:,0]+dx)**2+P[:,1]**2+(P[:,2]+dz)**2).max()>9.62: return 8
            if on_deck and not supported(translate(ft,dx,dz),y): return 7
        r=PL.road[q[:,0],q[:,1],q[:,2]].mean()
        if r>.004: return 3+r
        if name not in FREE:
            o=PL.obj[q[:,0],q[:,1],q[:,2]].mean()
            if o>tol_o: return 1+o
            t=PL.static[q[:,0],q[:,1],q[:,2]].mean()
            if t>tol_s: return .5+t
            q=fl+e; h=PL.static[q[:,0],q[:,1],q[:,2]].sum()
            if h>max(10,(.025 if name=='tank' else .05)*len(fl)): return .4
        return 0
    b0=bad(0,0); mv=None
    if b0>0:
        lim=2.6 if name in BIG else 2.2; found=None
        for rr in np.arange(.1,lim,.1 if name in SMALL else .15):
            for j in range(max(8,int(rr*14))):
                t=2*math.pi*j/max(8,int(rr*14)); dx,dz=round(rr*math.cos(t),1),round(rr*math.sin(t),1)
                if bad(dx,dz)==0: found=[dx,dz]; break
            if found: break
        mv=found or 'drop'; PL.move[str(i)]=mv; PL.log.append((name,'road' if b0>=3 else 'thing' if b0>=1 else 'wall',[round(float(P[:,0].mean()),1),round(float(y),1),round(float(P[:,2].mean()),1)],mv))
    if mv!='drop':
        q=c+(np.array([int(round(mv[0]/C)),0,int(round(mv[1]/C))]) if mv else 0)
        # fill each column, so nobody ends up inside a tank
        if name in('gantry','crane','conveyor'): PL.obj[q[:,0],q[:,1],q[:,2]]=True
        else:
            key=q[:,0]*N+q[:,2]; o=np.argsort(key); kk,ix=np.unique(key[o],return_index=True); lo=np.minimum.reduceat(q[o,1],ix); hi=np.maximum.reduceat(q[o,1],ix)
            for u,a,b in zip(kk,lo,hi): PL.obj[u//N,a:b+1,u%N]=True
    return mv
NAMES=BIG|SMALL
def install(*mods):
    for n in NAMES:
        f=getattr(parts,n,None)
        if f is None or hasattr(f,'_pl'): continue
        g=wrap(n,f); g._pl=1
        for m in (parts,*mods):
            if getattr(m,n,None) is f: setattr(m,n,g)
def build(make,fn,name,lod):
    """make() gives a fresh kit, fn(k) draws the city"""
    global PL
    f=f'plan/{name}.json'; os.makedirs('plan',exist_ok=True)
    PL.__init__(); PL.objs=[]; PL.mode='dry'; PL.roads=[]; k=make(0); fn(k)
    if lod==0:
        # whatever was drawn outside an object and is not floor or road counts as wall
        own=np.zeros(len(k.P),bool)
        for a,b in PL.objs: own[a:b]=True
        for a,b in k.flat: own[a:b]=True
        for j in np.nonzero(~own)[0]:
            p=k.P[j]; t=k.I[j]-sum_(k,j)
            c=cells(samples(p,t)); PL.static[c[:,0],c[:,1],c[:,2]]=True
        rd=PL.roads; dk=PL.decks; st=PL.static; PL.move={}; PL.log=[]; PL.roads=[]; PL.known=rd
        PL.roads=rd; PL.start2(); PL.mode='solve'; k=make(0); k.known=rd; PL.roads=[]; fn(k); json.dump(PL.move,open(f,'w'))
        for q in PL.log: print('  ',name,*q)
        print(name,'objects',PL.i,'moved',sum(v!='drop' for v in PL.move.values()),'dropped',sum(v=='drop' for v in PL.move.values()))
    else:
        rd=PL.roads; PL.move=json.load(open(f)); PL.mode='apply'; PL.i=0; PL.roads=[]; k=make(lod); k.known=rd; fn(k)
    PL.mode='off'; return k
def sum_(k,j):
    if not hasattr(k,'off') or len(k.off)!=len(k.P): k.off=np.concatenate([[0],np.cumsum([len(p) for p in k.P])])[:-1]
    return int(k.off[j])
