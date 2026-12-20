from kit import *
def rock(k,v):
    """a rock worth looking at: ledges, pits, and a seam of something showing through"""
    r=np.random.default_rng(90+v*7); seg=[72,30,12][k.lod]; t=np.linspace(0,math.pi,seg//2+1); a=np.linspace(0,2*math.pi,seg+1); T_,A_=np.meshgrid(t,a,indexing='ij'); d=np.stack([np.sin(T_)*np.cos(A_),np.cos(T_),np.sin(T_)*np.sin(A_)],-1).reshape(-1,3); h=np.ones(len(d))
    for o in range(18): c=r.standard_normal(3); c/=np.linalg.norm(c); q=d@c; cut=r.uniform(.55,.86); h=np.where(q*h>cut,cut/np.maximum(q,1e-3)*(1+.0*q),h)   # flat broken faces
    for o in range(50): c=r.standard_normal(3); c/=np.linalg.norm(c); w=r.uniform(.006,.05); h-=r.uniform(.02,.07)*np.exp(-((1-d@c)/w)); h+=r.uniform(.01,.03)*np.exp(-((1-d@c-w*1.8)/(w*.6))**2)
    for f in (3.,7.,15.): b=r.standard_normal((6,3)); h+=.09/f*sum(np.sin(d@q*f+i) for i,q in enumerate(b))
    P=d*h[:,None]*np.array([[1.15,.88,1.],[1.35,.75,.92],[1.0,1.12,.9]][v%3]); idx=grid(seg//2,seg); g_=np.cross(P[idx[:,1]]-P[idx[:,0]],P[idx[:,2]]-P[idx[:,0]]); s=np.sign((g_*P[idx[:,0]]).sum(1)); g_*=s[:,None]
    ctr=d[idx].mean(1); n=r.standard_normal(3); n/=np.linalg.norm(n); n2=r.standard_normal(3); n2/=np.linalg.norm(n2); band=np.abs(ctr@n+.10*np.sin(ctr@n2*9))<.055; band|=np.abs(ctr@n2-.45+.07*np.sin(ctr@n*11))<.035
    for m,sel in (('rock',~band),('cream',band)):
        q=P[idx[sel]].reshape(-1,3); k.add(q,np.repeat(g_[sel]+1e-9,3,0),np.arange(len(q)).reshape(-1,3),m)
