import ctypes,numpy as np,json,time,sys,os
from kit import *
lib=ctypes.CDLL('./bake.so'); fp=lambda a:a.ctypes.data_as(ctypes.c_void_p)
def dirs(n):
    i=np.arange(n)+.5; r=np.sqrt(i/n); a=i*2.399963; return np.stack([r*np.cos(a),r*np.sin(a),np.sqrt(1-r*r)],1).astype(np.float32)
STUDIO=[-.45,.72,.53, 1.25,1.18,1.15, .26,.26,.29, .06,.055,.055]
def export(k,name,samples=128,env=STUDIO,emk=.55,bounce=.9,lights=True,meta=None):
    P,N,C,E,A,I=[np.ascontiguousarray(a) for a in k.result()]; t=time.time()
    P=P.astype(np.float32);N=N.astype(np.float32);C=C.astype(np.float32);E=E.astype(np.float32);I=I.astype(np.int32)
    L=np.array(k.lights if lights and k.lights else [[0,99,0,0,0,0]],np.float32).reshape(-1,6).copy(order='C'); L[:,3:]*=.4; out=np.zeros((len(P),3),np.float32); D=dirs(samples); ek=np.array(env,np.float32)
    lib.bake(fp(P),fp(N),fp(C),fp(E),len(P),fp(I),len(I),fp(L),len(L),fp(ek),fp(D),samples,ctypes.c_float(emk),ctypes.c_float(bounce),fp(out))
    b=np.concatenate([np.minimum(out,12),E[:,None]],1).astype(np.float16); c=np.concatenate([np.sqrt(C),np.ones((len(C),1))],1)
    with open(f'out/{name}.bin','wb') as f:
        np.array([len(P),len(I)],np.int32).tofile(f); P.tofile(f);N.tofile(f);(c*255+.5).astype(np.uint8).tofile(f);b.tofile(f);(np.clip(A,0,1)*255+.5).astype(np.uint8).tofile(f);I.tofile(f)
    m=dict(vents=k.vents,paths=[dict(name=n,closed=c,pts=p.round(3).tolist()) for n,c,p in k.paths],lod=k.lod); m.update(meta or {})
    json.dump(m,open(f'out/{name}.json','w')); q=np.linalg.norm(P,axis=1); w=P[q>9.75]; print(name,'over',len(w),w[:1].round(1).tolist(),'v',len(P),'t',len(I),'L',len(L),'R %.1f'%np.linalg.norm(P,axis=1).max(),'%.1fs'%(time.time()-t),flush=True)
