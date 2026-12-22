"""Terrashell model forge: bevelled primitives, parts library. Units: bubble radius = 10."""
import numpy as np, math, random, contextlib
from shapely.geometry import Polygon, box as sbox, Point, LineString, MultiPolygon
from shapely.ops import unary_union
import mapbox_earcut as earcut
def lin(h):
    h=h.lstrip('#'); c=np.array([int(h[i:i+2],16)/255 for i in (0,2,4)])
    return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
# name: colour, metal, rough, emission, detail(0 none,1 plating,2 asphalt,3 grunge)
M={}
def mat(n,c,m=.0,r=.6,e=0.,d=3): M[n]=(lin(c),m,r,e,d)
mat('bronze','#8f7153',.85,.42,0,3); mat('copper','#a8765a',.9,.35,0,3); mat('rust','#6d4c39',.6,.6,0,3)
mat('brass','#a98c5c',.9,.32,0,3); mat('gun','#54565d',.8,.45,0,3); mat('steel','#8d8f95',.85,.38,0,3)
mat('dark','#322e2d',.6,.55,0,3); mat('black','#171617',.4,.6,0,3); mat('plate','#94806a',.6,.5,0,1)
mat('plated','#75644f',.6,.5,0,1); mat('wall','#735e4a',.5,.55,0,1); mat('walld','#4d3d33',.5,.55,0,1)
mat('hull','#7d7263',.7,.42,0,1); mat('hulld','#4b4743',.7,.45,0,1); mat('hullg','#8f7a5a',.75,.4,0,1)
mat('slate','#4b505c',.7,.45,0,1); mat('asphalt','#4a4a4e',.1,.7,0,2); mat('line','#e2d3a6',0,.8,0,0)
mat('cream','#c9b796',.3,.5,0,3); mat('wood','#7a5230',0,.8,0,3); mat('clothr','#a4553a',0,.9,0,0); mat('clothc','#cbb48c',0,.9,0,0)
mat('cloths','#6e7480',0,.9,0,0); mat('skin','#d19a76',0,.7,0,0); mat('blue','#42648f',0,.8,0,0); mat('navy','#2c3d57',0,.8,0,0)
mat('tan','#8c7350',0,.8,0,0); mat('orange','#c8703a',0,.7,0,0); mat('yellow','#d9a23c',.3,.5,0,3); mat('red','#8f2f22',.4,.5,0,3)
mat('green','#5f6b45',.3,.6,0,3); mat('teal','#3f6f70',.4,.5,0,3)
mat('win','#ff9a34',0,.3,1.5,0); mat('winh','#ffc47a',0,.3,2.0,0); mat('wind','#b8702c',0,.3,0.6,0)
mat('hot','#ff6a24',0,.4,2.6,0); mat('hotw','#ffb060',0,.4,3.0,0); mat('lamp','#ffd79a',0,.4,4.0,0); mat('fire','#ff9a34',0,.4,3.6,0)
mat('ice','#3f8dff',.1,.12,0.28,0); mat('icel','#a6d8ff',.1,.1,0.5,0); mat('blueg','#4aa8ff',0,.3,1.1,0); mat('blueh','#b8e4ff',0,.3,2.0,0)
mat('pool','#0f5a68',.2,.08,.34,0); mat('paper','#d98a3c',0,.8,.75,0); mat('paperr','#b8452a',0,.8,.6,0); mat('redg','#ff2a18',0,.3,3.0,0); mat('cyang','#58e8e0',0,.3,1.6,0); mat('violet','#a468ff',0,.3,1.6,0)
mat('glassp','#8fa6a0',.5,.12,.12,0); mat('leaf','#4f7a2c',0,.8,0,0); mat('leafl','#86a83c',0,.8,0,0); mat('leafd','#2f5524',0,.8,0,0)
mat('crop','#9cc243',0,.8,.05,0); mat('grass','#587a35',0,.9,0,3); mat('soil','#4a3322',0,.95,0,3); mat('water','#7cc6e8',.2,.08,0.12,0); mat('foam','#d8f2ff',0,.4,0.28,0)
mat('rock','#6a625a',.1,.85,0,3); mat('rockd','#3d3936',.1,.9,0,3); mat('snow','#b9cfe0',.05,.7,0,3); mat('stone','#b49e7e',.1,.7,0,3)
mat('skin2','#8a5a3c',0,.7,0,0); mat('skin3','#e2b594',0,.7,0,0); mat('brownh','#4a2f1e',0,.85,0,0); mat('bone','#c9c6b8',.0,.55,.02,2); mat('boned','#8d8a86',.0,.6,0,2); mat('hushg','#9a8cff',0,.3,2.2,0); mat('jelly','#3f6f86',.1,.2,.10,0); mat('jellyg','#62e6d2',0,.3,1.5,0)
mat('nhull','#3a3032',.75,.4,0,1); mat('nhulld','#221c1f',.75,.45,0,1); mat('nred','#6e1f1a',.6,.45,0,3)

mat('tblue','#6f8296',.8,.4,0,3); mat('tsteel','#84888e',.8,.42,0,3); mat('tolive','#6f7256',.6,.5,0,3); mat('wolive','#55583f',.5,.55,0,1); mat('wblue','#56667a',.5,.5,0,1); mat('wwhite','#a9a79f',.4,.45,0,1); mat('wred','#7a4634',.5,.55,0,1); mat('tgreen','#6d7a55',.5,.55,0,3)
class Kit:
    def __init__(s,lod=0,seed=1):
        s.lod=lod; s.P=[];s.N=[];s.C=[];s.E=[];s.A=[];s.I=[];s.n=0; s.lights=[]; s.T=np.eye(4); s.rng=random.Random(seed); s.part=0; s.swap={}
        s.cut=[0,.30,1.0][lod]; s.cute=[0,.17,.45][lod]; s.cell=[.42,1.0,3.0][lod]; s.vents=[]; s.paths=[]; s.flat=[]; s.known=[]; s.walk=True
    @contextlib.contextmanager
    def at(s,x=0,y=0,z=0,ry=0,rx=0,rz=0,sc=1):
        o=s.T; s.T=o@tr(x,y,z)@rot(ry,rx,rz)@np.diag([sc,sc,sc,1]) if not isinstance(sc,tuple) else o@tr(x,y,z)@rot(ry,rx,rz)@np.diag([*sc,1])
        try: yield s
        finally: s.T=o
    def scale(s): return np.cbrt(abs(np.linalg.det(s.T[:3,:3])))
    def skip(s,size,m):
        c=s.cute if M[m][3]>.5 else s.cut
        return size*s.scale()<c
    def add(s,p,n,tri,m,col=None):
        m=s.swap.get(m,m)
        p=np.asarray(p,float); n=np.asarray(n,float); R=s.T[:3,:3]
        s.P.append(p@R.T+s.T[:3,3]); nn=n@np.linalg.inv(R); s.N.append(nn/np.maximum(np.linalg.norm(nn,axis=1,keepdims=True),1e-9))
        c,me,ro,e,d=M[m]; k=len(p)
        j=1+(s.rng.random()-.5)*(.22 if e==0 else .0)
        s.C.append(np.tile(np.clip((c if col is None else col)*j,0,1),(k,1))); s.E.append(np.full(k,e)); s.A.append(np.tile([me,ro,d/4.,s.part/8.],(k,1)))
        s.I.append(np.asarray(tri,int).reshape(-1,3)+s.n); s.n+=k
    def light(s,x,y,z,c='#ffb060',p=1.):
        q=s.T@np.array([x,y,z,1]); s.lights.append([*q[:3],*((lin(c)*.72+.28*lin(c).mean()*1.3)*p*s.scale()**2)])
    def vent(s,x,y,z,k=1.):
        q=s.T@np.array([x,y,z,1]); s.vents.append([*q[:3],k*s.scale()])
    # ---- box, y is the bottom
    def box(s,x,y,z,w,h,d,m='bronze',b=.03,ry=0,rx=0,rz=0,taper=1.,td=None):
        if s.skip(max(w,h,d),m): return
        td=taper if td is None else td
        b=min(b,w*.3,h*.3,d*.3) if s.lod==0 else 0
        if ry or rx or rz:
            with s.at(x,y,z,ry,rx,rz): s.box(0,0,0,w,h,d,m,b,taper=taper,td=td)
            return
        hx,hy,hz=w/2,h/2,d/2; ps=[];ns=[];ts=[];k=0; sc=s.scale()
        plain=(max(w,h,d)*sc<.5) or s.lod==2
        for ax in range(3):
            u,v=(ax+1)%3,(ax+2)%3; H=[hx,hy,hz]
            for sg in (1,-1):
                if sg<0 and ax==1 and s.lod: pass
                nu=1 if plain else max(1,int(math.ceil(2*H[u]*sc/s.cell))); nv=1 if plain else max(1,int(math.ceil(2*H[v]*sc/s.cell)))
                gu=np.linspace(-(H[u]-b),H[u]-b,nu+1); gv=np.linspace(-(H[v]-b),H[v]-b,nv+1)
                U,V=np.meshgrid(gu,gv,indexing='ij'); q=np.zeros((U.size,3)); q[:,ax]=sg*H[ax]; q[:,u]=U.ravel(); q[:,v]=V.ravel()
                nn=np.zeros_like(q); nn[:,ax]=sg; ps.append(q); ns.append(nn); ts.append(grid(nu,nv)+k); k+=len(q)
        if b>0:
            # bevel strips + corners, using face normals for smooth highlight edges
            for a in range(3):
                u,v=(a+1)%3,(a+2)%3; H=[hx,hy,hz]
                for su in (1,-1):
                    for sv in (1,-1):
                        q=np.zeros((4,3)); n=np.zeros((4,3))
                        for i,sa in enumerate((-1,1)):
                            q[i*2,a]=q[i*2+1,a]=sa*(H[a]-b); q[i*2,u]=su*H[u]; q[i*2,v]=sv*(H[v]-b); q[i*2+1,u]=su*(H[u]-b); q[i*2+1,v]=sv*H[v]
                            n[i*2,u]=su; n[i*2+1,v]=sv
                        ps.append(q); ns.append(n); ts.append(np.array([[0,1,2],[1,3,2]])+k); k+=4
            for sx in (1,-1):
                for sy in (1,-1):
                    for sz in (1,-1):
                        q=np.array([[sx*hx,sy*(hy-b),sz*(hz-b)],[sx*(hx-b),sy*hy,sz*(hz-b)],[sx*(hx-b),sy*(hy-b),sz*hz]])
                        ps.append(q); ns.append(np.diag([sx,sy,sz]).astype(float)); ts.append(np.array([[0,1,2]])+k); k+=3
        p=np.concatenate(ps); n=np.concatenate(ns); p[:,1]+=hy
        if taper!=1 or td!=1:
            f=p[:,1]/h; n[:,1]+=np.abs(n[:,0])*(w*(1-taper)/2/h)+np.abs(n[:,2])*(d*(1-td)/2/h)
            p[:,0]*=1+(taper-1)*f; p[:,2]*=1+(td-1)*f
        p+=[x,y,z]; s.add(p,n,np.concatenate(ts),m)
    # ---- lathe profile [(r,y)...]
    def lathe(s,x,y,z,prof,m='bronze',seg=16,smooth=False,rx=0,rz=0,ry=0):
        size=max(2*max(r for r,_ in prof),abs(prof[-1][1]-prof[0][1]),max(q for _,q in prof)-min(q for _,q in prof))
        if s.skip(size,m): return
        if s.lod: seg=max(5,seg//(2 if s.lod==1 else 3))
        if rx or rz or ry:
            with s.at(x,y,z,ry,rx,rz): s.lathe(0,0,0,prof,m,seg*(1 if not s.lod else s.lod+1),smooth)
            return
        a=np.linspace(0,2*np.pi,seg+1); ca,sa=np.cos(a),np.sin(a); ps=[];ns=[];ts=[];k=0; sc=s.scale()
        pr=np.array(prof,float); dn=[]
        for i in range(len(pr)-1):
            dr,dy=pr[i+1]-pr[i]; l=math.hypot(dr,dy) or 1; dn.append((dy/l,-dr/l))
        for i in range(len(pr)-1):
            (r0,y0),(r1,y1)=pr[i],pr[i+1]; n0=n1=dn[i]
            if smooth:
                if i>0: n0=np.add(dn[i],dn[i-1])
                if i<len(dn)-1: n1=np.add(dn[i],dn[i+1])
            L=math.hypot(r1-r0,y1-y0)*sc; nv=max(1,int(L/s.cell)) if L>.6 else 1
            f=np.linspace(0,1,nv+1); r=r0+(r1-r0)*f; yy=y0+(y1-y0)*f
            q=np.stack([np.outer(ca,r),np.tile(yy,(seg+1,1)),np.outer(sa,r)],-1).reshape(-1,3)
            nr=n0[0]+(n1[0]-n0[0])*f; ny=n0[1]+(n1[1]-n0[1])*f
            n=np.stack([np.outer(ca,nr),np.tile(ny,(seg+1,1)),np.outer(sa,nr)],-1).reshape(-1,3)
            ps.append(q+[x,y,z]); ns.append(n); ts.append(grid(seg,nv)+k); k+=len(q)
        s.add(np.concatenate(ps),np.concatenate(ns),np.concatenate(ts),m)
    def cyl(s,x,y,z,r,h,m='bronze',seg=14,r2=None,b=None,**k):
        r2=r if r2 is None else r2; b=min(.04,r*.25,h*.25) if b is None else b
        if s.lod or b<=0: s.lathe(x,y,z,[(0,0),(r,0),(r2,h),(0,h)],m,seg,**k)
        else: s.lathe(x,y,z,[(0,0),(r-b,0),(r,b),(r2,h-b),(r2-b,h),(0,h)],m,seg,**k)
    def ball(s,x,y,z,r,m='bronze',seg=12,half=False,sy=1.):
        t=np.linspace(0 if half else -np.pi/2,np.pi/2,(seg//2 if not half else seg//3)+1)
        s.lathe(x,y,z,[(r*math.cos(a),r*math.sin(a)*sy) for a in t],m,seg,smooth=True)
    def beam(s,p,q,t=.08,m='bronze',t2=None):
        p,q=np.array(p,float),np.array(q,float); d=q-p; L=np.linalg.norm(d)
        if L<1e-6 or s.skip(max(L*.5,t),m): return
        ry=math.atan2(d[0],d[2]); rx=-math.asin(np.clip(d[1]/L,-1,1))
        with s.at(*p,ry=math.degrees(ry),rx=math.degrees(rx)): s.box(0,-(t2 or t)/2,L/2,t,t2 or t,L,m,b=min(.02,t*.2) if t>.07 else 0)
    def tube(s,pts,r=.1,m='copper',seg=8,fillet=.3,flange=True):
        if s.skip(r*6,m): return
        pts=[np.array(p,float) for p in pts]; path=[pts[0]]
        for i in range(1,len(pts)-1):
            a,b,c=pts[i-1],pts[i],pts[i+1]; d0=(a-b);d1=(c-b);l0,l1=np.linalg.norm(d0),np.linalg.norm(d1); f=min(fillet,l0*.45,l1*.45)
            A=b+d0/l0*f;B=b+d1/l1*f
            for t in np.linspace(0,1,5 if s.lod==0 else 2): path.append((1-t)**2*A+2*t*(1-t)*b+t*t*B)
        path.append(pts[-1]); s.ribbon_tube(np.array(path),r,m,seg if s.lod==0 else 5)
        if flange and s.lod==0:
            for a,b in ((pts[0],pts[1]),(pts[-1],pts[-2])):
                d=(b-a)/np.linalg.norm(b-a); s.ribbon_tube(np.array([a+d*.02,a+d*(.02+r*.6)]),r*1.35,m,seg,cap=True)
    def ribbon_tube(s,path,r,m,seg=8,cap=False):
        T=np.gradient(path,axis=0) if len(path)>2 else np.tile(path[-1]-path[0],(len(path),1)); T/=np.maximum(np.linalg.norm(T,axis=1,keepdims=True),1e-9)
        u=np.cross(T[0],[0,1,0]); 
        if np.linalg.norm(u)<.1: u=np.cross(T[0],[1,0,0])
        U=[];a=np.linspace(0,2*np.pi,seg+1); ps=[];ns=[]
        for i in range(len(path)):
            u=u-T[i]*u.dot(T[i]); u/=np.linalg.norm(u); v=np.cross(T[i],u); n=np.outer(np.cos(a),u)+np.outer(np.sin(a),v); ns.append(n); ps.append(path[i]+n*r)
        s.add(np.concatenate(ps),np.concatenate(ns),grid(len(path)-1,seg),m)
        if cap:
            for i,sg in ((0,-1),(len(path)-1,1)):
                s.add(np.vstack([ps[i],path[i]]),np.tile(T[i]*sg,(seg+2,1)),[[j,j+1,seg+1] for j in range(seg)],m)
    # ---- extruded shapely polygon
    def slab(s,poly,y0,y1,m='plate',side=None,bottom=True,cell=None):
        import place; f0=len(s.P)
        if np.allclose(s.T,np.eye(4)): place.slab_seen(poly,y1,m)
        s.slab_(poly,y0,y1,m,side,bottom,cell); s.flat.append((f0,len(s.P)))
    def slab_(s,poly,y0,y1,m='plate',side=None,bottom=True,cell=None):
        polys=[poly] if poly.geom_type=='Polygon' else [g for g in getattr(poly,'geoms',[]) if g.geom_type=='Polygon']
        cell=(cell or .5)*[1,2.2,6][s.lod]
        for pg in polys:
            if pg.area<.01: continue
            x0,z0,x1,z1=pg.bounds; P=[];T=[];k=0; nx=max(1,int((x1-x0)/cell)); nz=max(1,int((z1-z0)/cell))
            xs=np.linspace(x0,x1,nx+1); zs=np.linspace(z0,z1,nz+1)
            for i in range(nx):
                for j in range(nz):
                    c=sbox(xs[i],zs[j],xs[i+1],zs[j+1]); g=pg.intersection(c)
                    for q in ([g] if g.geom_type=='Polygon' else [h for h in getattr(g,'geoms',[]) if h.geom_type=='Polygon']):
                        if q.is_empty or q.area<1e-5: continue
                        rings=[np.array(q.exterior.coords)[:-1]]+[np.array(r.coords)[:-1] for r in q.interiors]
                        v=np.concatenate(rings); t=earcut.triangulate_float64(v,np.cumsum([len(r) for r in rings]).astype(np.uint32)).reshape(-1,3)
                        P.append(v);T.append(t+k);k+=len(v)
            P=np.concatenate(P);T=np.concatenate(T)
            for y,sg in ((y1,1),(y0,-1)):
                if sg<0 and not bottom: continue
                s.add(np.stack([P[:,0],np.full(len(P),y),P[:,1]],1),np.tile([0,sg,0],(len(P),1)),T,m if sg>0 else (side or m))
            for ring in [pg.exterior,*pg.interiors]:
                c=np.array(ring.coords); ccw=ring.is_ccw; ext=ring is pg.exterior or ring.equals(pg.exterior)
                for a,b in zip(c[:-1],c[1:]):
                    L=np.linalg.norm(b-a); 
                    if L<1e-5: continue
                    d=(b-a)/L; n=np.array([d[1],-d[0]])
                    if not pg.contains(Point((a+b)/2-n*1e-3)): n=-n
                    nu=max(1,int(L/cell)); nv=max(1,int((y1-y0)/cell)); f=np.linspace(0,1,nu+1); g=np.linspace(y0,y1,nv+1)
                    F,G=np.meshgrid(f,g,indexing='ij'); q=a+(b-a)*F.reshape(-1,1)
                    s.add(np.stack([q[:,0],G.ravel(),q[:,1]],1),np.tile([n[0],0,n[1]],(len(q),1)),grid(nu,nv),side or m)
    def sweep(s,path,prof,mats):
        """prof: list of (side,up) points; mats per segment; path Nx3."""
        path=np.asarray(path); T=np.gradient(path,axis=0); S=np.stack([-T[:,2],0*T[:,0],T[:,0]],1); S/=np.maximum(np.linalg.norm(S,axis=1,keepdims=True),1e-9); U=np.array([0,1.,0])
        for (a,b,m) in zip(prof[:-1],prof[1:],mats):
            if m is None: continue
            d=np.subtract(b,a); L=np.hypot(*d); nv=max(1,int(L/.35)) if s.lod==0 else 1; f=np.linspace(0,1,nv+1); n2=np.array([-d[1],d[0]])/L
            q=np.stack([path+S*(a[0]+d[0]*t)+U*(a[1]+d[1]*t) for t in f],1).reshape(-1,3); n=np.repeat(S*n2[0]+U*n2[1],nv+1,0)
            s.add(q,n,grid(len(path)-1,nv),m)
    def result(s):
        P=np.concatenate(s.P);N=np.concatenate(s.N);C=np.concatenate(s.C);E=np.concatenate(s.E);A=np.concatenate(s.A);I=np.concatenate(s.I)
        g=np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]]); ok=np.linalg.norm(g,axis=1)>1e-10; I=I[ok];g=g[ok]
        f=(g*(N[I[:,0]]+N[I[:,1]]+N[I[:,2]])).sum(1)>0; I[f]=I[f][:,[0,2,1]]  # Godot: clockwise front
        return P,N,C,E,A,I
def grid(a,b):
    i,j=np.meshgrid(np.arange(a),np.arange(b),indexing='ij'); q=(i*(b+1)+j).ravel()
    return np.stack([np.stack([q,q+1,q+b+1],1),np.stack([q+1,q+b+2,q+b+1],1)],1).reshape(-1,3)
def tr(x,y,z): m=np.eye(4); m[:3,3]=[x,y,z]; return m
def rot(ry=0,rx=0,rz=0):
    a,b,c=map(math.radians,(ry,rx,rz)); m=np.eye(4)
    Y=np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]]); X=np.array([[1,0,0],[0,math.cos(b),-math.sin(b)],[0,math.sin(b),math.cos(b)]]); Z=np.array([[math.cos(c),-math.sin(c),0],[math.sin(c),math.cos(c),0],[0,0,1]])
    m[:3,:3]=Y@X@Z; return m
def spline(pts,closed=False,step=.28):
    p=[np.array(q,float) for q in pts]; n=len(p); out=[]
    for i in range(n if closed else n-1):
        g=lambda k:p[k%n] if closed else p[max(0,min(n-1,k))]
        a,b,c,d=g(i-1),g(i),g(i+1),g(i+2); k=max(2,int(np.linalg.norm(c-b)/step))
        for t in np.arange(k)/k: out.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    out.append(p[0] if closed else p[-1]); return np.array(out)
