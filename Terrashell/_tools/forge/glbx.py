# design-pack .glb -> baked game mesh: positions, normals, uvs, vertex colour, baked light; surfaces by material; textures as png
import sys,json,struct,os,io,hashlib,numpy as np,ctypes
from PIL import Image
lib=ctypes.CDLL('./bake_cb.so'); fp=lambda a:a.ctypes.data_as(ctypes.c_void_p)
from forge import dirs,STUDIO
CT={5126:np.float32,5123:np.uint16,5125:np.uint32,5121:np.uint8}
NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def load(path):
    b=open(path,'rb').read(); L=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+L]); bin_=b[20+L+8:]
    def acc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); n=NC[a['type']]
        arr=np.frombuffer(bin_,CT[a['componentType']],a['count']*n,o).reshape(a['count'],n)
        if a.get('normalized') and a['componentType']!=5126: arr=arr/np.iinfo(CT[a['componentType']]).max
        return arr.astype(np.float32) if CT[a['componentType']]==np.float32 or a.get('normalized') else arr
    def img(i):
        im=j['images'][i]; v=j['bufferViews'][im['bufferView']]; o=v.get('byteOffset',0); return bin_[o:o+v['byteLength']]
    return j,acc,img
SHIP=[-.5,.7,.5, 1.6,1.5,1.45, .34,.35,.40, .10,.10,.13]
def main(src,name,outdir,samples=64,env=STUDIO,light_k=1.0,split_len=1.6,tf={}):
    j,acc,img=load(src); P=[];N=[];U=[];C=[];E=[];S=[];V=[]; mats=[]; texout={}
    for mi,m in enumerate(j['materials']):
        pb=m.get('pbrMetallicRoughness',{}); col=pb.get('baseColorFactor',[1,1,1,1]); em=m.get('emissiveFactor',[0,0,0]); emk=m.get('extensions',{}).get('KHR_materials_emissive_strength',{}).get('emissiveStrength',1.0)
        def grab(ti,alpha=False):
            ii=j['textures'][ti]['source']; data=img(ii); h=hashlib.md5(data).hexdigest()[:16]+('a' if alpha else '')
            im=Image.open(io.BytesIO(data)).convert('RGBA' if alpha else 'RGB')
            if max(im.size)>512: im=im.resize((min(im.size[0],512),min(im.size[1],512)),Image.LANCZOS)
            fn=f'{outdir}/tex/{h}.png'
            if not os.path.exists(fn): im.save(fn)
            return h,im
        tex=None; etex=None; tavg=np.ones(3,np.float32)
        if 'baseColorTexture' in pb:
            tex,im=grab(pb['baseColorTexture']['index'],m.get('alphaMode')=='MASK'); tavg=(np.asarray(im.convert('RGB').resize((8,8)),np.float32)/255).reshape(-1,3).mean(0)**2.2
        if 'emissiveTexture' in m: etex,_=grab(m['emissiveTexture']['index'])
        mats.append(dict(name=m.get('name',''),etex=etex,col=col,rough=pb.get('roughnessFactor',1.0),metal=pb.get('metallicFactor',1.0),em=em,emk=emk,tex=tex,
            blend=m.get('alphaMode','OPAQUE'),two=m.get('doubleSided',False)))
        mats[-1]['_avg']=tavg
    nv=0; surf=[]
    th0=np.radians(tf.get('rot',0)); R0=np.array([[np.cos(th0),0,np.sin(th0)],[0,1,0],[-np.sin(th0),0,np.cos(th0)]],np.float32)
    allp=np.concatenate([acc(p['attributes']['POSITION']) for me in j['meshes'] for p in me['primitives']])@R0.T
    lo0,hi0=allp.min(0),allp.max(0)
    kpre=tf['part']/max(hi0-lo0) if 'part' in tf else tf['len']/(hi0[2]-lo0[2]) if 'len' in tf else tf['radius']/max(np.abs(allp[:,0]).max(),np.abs(allp[:,2]).max()) if 'radius' in tf else tf['size']/max(hi0-lo0) if 'size' in tf else tf.get('scale',1.0)
    for me in j['meshes']:
        for p in me['primitives']:
            a=p['attributes']; pos=acc(a['POSITION']); n=len(pos)
            nor=acc(a['NORMAL']) if 'NORMAL' in a else np.tile([0,1,0],(n,1)).astype(np.float32)
            uv=acc(a['TEXCOORD_0']) if 'TEXCOORD_0' in a else np.zeros((n,2),np.float32)
            vc=acc(a['COLOR_0'])[:,:3] if 'COLOR_0' in a else np.ones((n,3),np.float32)
            idx=acc(p['indices']).reshape(-1).astype(np.int64) if 'indices' in p else np.arange(n)
            # big triangles get split so the baked light can vary across them (a disc top is one fan of huge triangles)
            T=idx.reshape(-1,3); A=[pos,nor,uv,vc]
            for it in range(12):
                p0,p1,p2=A[0][T[:,0]],A[0][T[:,1]],A[0][T[:,2]]
                el=np.stack([np.linalg.norm(p1-p0,axis=1),np.linalg.norm(p2-p1,axis=1),np.linalg.norm(p0-p2,axis=1)],1)
                big=el.max(1)>split_len*(1.0/max(1e-6,kpre))
                if not big.any(): break
                k=el[big].argmax(1); Tb=T[big]; a_=Tb[np.arange(len(Tb)),k]; b_=Tb[np.arange(len(Tb)),(k+1)%3]; c_=Tb[np.arange(len(Tb)),(k+2)%3]
                base=len(A[0]); A=[np.concatenate([X,(X[a_]+X[b_])*.5]) for X in A]; A[1][base:]/=np.maximum(np.linalg.norm(A[1][base:],axis=1,keepdims=True),1e-6)
                m_=np.arange(base,base+len(Tb))
                T=np.concatenate([T[~big],np.stack([a_,m_,c_],1),np.stack([m_,b_,c_],1)])
            pos,nor,uv,vc=A; n=len(pos); idx=T.reshape(-1)
            m=mats[p.get('material',0)]; lin=np.array(m['col'][:3],np.float32)
            P.append(pos);N.append(nor);U.append(uv);C.append(vc*lin*m['_avg']);V.append(vc);
            emv=np.full(n,float(np.max(m['em'])*m['emk']) if m['blend']!='BLEND' else 0.0,np.float32); E.append(emv)
            surf.append([p.get('material',0),idx+nv]); nv+=n
    P=np.concatenate(P).astype(np.float32);N=np.concatenate(N).astype(np.float32)
    # place it the way the game expects: ships nose +z and the right length, cities the right radius with the ground at y=-1.4
    th=np.radians(tf.get('rot',0)); Ry=np.array([[np.cos(th),0,np.sin(th)],[0,1,0],[-np.sin(th),0,np.cos(th)]],np.float32)
    P=P@Ry.T; N=N@Ry.T
    lo,hi=P.min(0),P.max(0)
    if 'len' in tf: k=tf['len']/(hi[2]-lo[2]); off=-(lo+hi)/2
    elif 'radius' in tf: k=tf['radius']/max(np.abs(P[:,0]).max(),np.abs(P[:,2]).max()); off=np.array([0,-1.4/k,0],np.float32)
    elif 'size' in tf: k=tf['size']/max(hi-lo); off=-(lo+hi)/2
    elif 'part' in tf: k=tf['part']/max(hi-lo); off=np.array([-(lo[0]+hi[0])/2,-lo[1],-(lo[2]+hi[2])/2],np.float32)
    if tf.get('part_up'): off[1]=-lo[1]
    if tf.get('aim'):
        # turn the part so guns point +z, engines blow toward -z, plates face +x
        c=(P.min(0)+P.max(0))/2
        if tf['aim']=='tip': d=P[np.argmax(np.hypot(P[:,0]-c[0],P[:,2]-c[2]))]-c; want=np.arctan2(0,1)
        elif tf['aim']=='glow':
            G=[np.array(q['p'],np.float32)@Ry.T for q in (json.load(open(src[:-4]+'.json')) if os.path.exists(src[:-4]+'.json') else []) if q['k'] in ('glow','add')]
            d=(np.mean(G,0)-c) if G else np.array([0,0,-1],np.float32); want=np.arctan2(0,-1)
        else: ext=P.max(0)-P.min(0); d=np.array([1,0,0],np.float32) if ext[0]<ext[2] else np.array([0,0,1],np.float32); d=d if True else d; want=np.arctan2(1,0)
        cur=np.arctan2(d[0],d[2]); a2=want-cur+np.radians(tf.get('post',0))
        R2=np.array([[np.cos(a2),0,np.sin(a2)],[0,1,0],[-np.sin(a2),0,np.cos(a2)]],np.float32)
        P=(P-c)@R2.T+c; N=N@R2.T; Ry=R2@Ry
        lo,hi=P.min(0),P.max(0); k=tf['part']/max(hi-lo); off=np.array([-(lo[0]+hi[0])/2,-lo[1],-(lo[2]+hi[2])/2],np.float32)
    elif 'like' in tf: _l=json.load(open(f"{outdir}/{tf['like']}.json")); k=_l['k']; off=np.array(_l['off'],np.float32)
    elif not any(x in tf for x in ('len','radius','size','part')): k=tf.get('scale',1.0); off=np.zeros(3,np.float32)
    P=(P+off)*k; xf=lambda q:((np.array(q,np.float32)@Ry.T)+off)*k;U=np.concatenate(U).astype(np.float32);C=np.concatenate(C).astype(np.float32);E=np.concatenate(E).astype(np.float32);V=np.concatenate(V).astype(np.float32)
    if tf.get('align')=='pca':
        # turn it so its long side runs along z, nose (head lamps) towards +z, whatever angle the designer showed it at
        xz=P[:,[0,2]]-P[:,[0,2]].mean(0); w_,v_=np.linalg.eigh(xz.T@xz); d=v_[:,1]; a2=np.arctan2(d[0],d[1])
        R2=np.array([[np.cos(-a2),0,np.sin(-a2)],[0,1,0],[-np.sin(-a2),0,np.cos(-a2)]],np.float32); c=P.mean(0)
        G=[(np.array(xf(q['p']))-c)@R2.T+c for q in (json.load(open(src[:-4]+'.json')) if os.path.exists(src[:-4]+'.json') else []) if q['k'] in ('glow','add')]
        P=(P-c)@R2.T+c; N=N@R2.T; Ry=R2@Ry
        front=(np.mean([g[2] for g in G])-c[2]) if G else (P[P[:,2]>c[2],1].max()-P[P[:,2]<c[2],1].max())
        if front<0: R3=np.diag([-1,1,-1]).astype(np.float32); P=(P-c)@R3.T+c; N=N@R3.T; Ry=R3@Ry
        print(name,'align',round(float(np.degrees(a2)),1),'glows',len(G),'flip',front<0)
    if 'match' in tf:
        # reskin: same size and ground height as the model it replaces, centred the same way
        mt=tf['match']; lo,hi=P.min(0),P.max(0); ax={'x':0,'y':1,'z':2}[mt.get('axis','y')]
        s_=mt['size']/max(1e-6,hi[ax]-lo[ax]); P=(P-np.array([(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2],np.float32))*s_+np.array([0,mt.get('base',0.0),0],np.float32); k*=s_
    # weld identical vertices so the bake sees one surface
    key=np.round(np.concatenate([P*500,N*50,U*2000,C*200,V*200],1)).astype(np.int64)
    _,first,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1)
    P,N,U,C,E,V=P[first],N[first],U[first],C[first],E[first],V[first]
    for s in surf: s[1]=inv[s[1]]
    # glass and glow sheets do not block light
    I=np.concatenate([s[1] for s in surf if mats[s[0]]['blend']=='OPAQUE' and not mats[s[0]]['name'].lower().startswith(('glow','glass'))]).astype(np.int32)
    out=np.zeros((len(P),3),np.float32)
    part=None; piv=None
    if tf.get('rig'):
        # which pieces are legs and arms, so the game's own walk animation can swing them, as it does the current models
        T_=np.concatenate([s_[1] for s_ in surf]).reshape(-1,3); par=np.arange(len(P))
        def fnd(x):
            while par[x]!=x: par[x]=par[par[x]]; x=par[x]
            return x
        for a_,b_,c_ in T_:
            ra,rb,rc=fnd(a_),fnd(b_),fnd(c_); par[rb]=ra; par[fnd(rc)]=ra
        root=np.array([fnd(i) for i in range(len(P))]); H=P[:,1].max()-P[:,1].min(); y0=P[:,1].min()
        part=np.zeros(len(P),np.uint8); R_=tf['rig']; legs=[];arms=[]
        for r in np.unique(root):
            sel=root==r; q=P[sel]; c=q.mean(0); ymax=(q[:,1].max()-y0)/H; cy=(c[1]-y0)/H; cx=c[0]/H
            if ymax<=R_['leg'] and R_['lx'][0]<abs(cx)<R_['lx'][1]: part[sel]=1 if cx<0 else 2; legs.append(ymax)
            elif abs(cx)>=R_['ax'] and R_['ay'][0]<cy<R_['ay'][1] and ymax<R_['atop']: part[sel]=3 if cx<0 else 4; arms.append(ymax)
        piv=[float(max(legs)*H+y0) if legs else 0.0,float(max(arms)*H+y0) if arms else 0.0]
        print(name,'rig legs',(part==1).sum()+(part==2).sum(),'arms',(part==3).sum()+(part==4).sum(),'pivot',piv)
        part.tofile(f'{outdir}/{name}.part')
    pts0=json.load(open(src[:-4]+'.json')) if os.path.exists(src[:-4]+'.json') else []
    LL=[]
    for q in pts0:
        if q['k']=='light':
            c=np.array([int(q['c'][i:i+2],16)/255 for i in (0,2,4)])**2.2; LL.append([*q['p'],*(c*min(q['i'],20)*.05*light_k)])
    Lt=np.array(LL if LL else [[0,99,0,0,0,0]],np.float32).reshape(-1,6).copy(order='C'); D=dirs(samples); ek=np.array(env,np.float32)
    lib.bake(fp(np.ascontiguousarray(P)),fp(np.ascontiguousarray(N)),fp(np.ascontiguousarray(C)),fp(np.ascontiguousarray(E)),len(P),fp(I),len(I)//3,fp(Lt),len(Lt),fp(ek),fp(D),samples,ctypes.c_float(.55),ctypes.c_float(.9),fp(out))
    out=np.minimum(out,12)
    with open(f'{outdir}/{name}.bin','wb') as f:
        np.array([len(P)],np.int32).tofile(f); P.tofile(f); N.tofile(f); U.tofile(f); np.sqrt(np.clip(np.concatenate([V,np.ones((len(V),1))],1),0,1)).astype(np.float32).tofile(f)
        np.concatenate([out,E[:,None]],1).astype(np.float32).tofile(f)
        np.array([len(surf)],np.int32).tofile(f)
        for mid,ix in surf: np.array([mid,len(ix)],np.int32).tofile(f); ix.reshape(-1,3)[:,[0,2,1]].astype(np.int32).tofile(f)   # glTF winds the other way round from Godot
    for m in mats: m.pop('_avg')
    pts=json.load(open(src[:-4]+'.json')) if os.path.exists(src[:-4]+'.json') else []
    for q in pts: q['p']=[float(v) for v in xf(q['p'])]; q['s']=float(q.get('s',0)*k)
    for q in pts:
        if 'w' in q: q['w']=float(q['w']*k)
        if 'bb' in q: q['bb']=[float(v*k) for v in q['bb']]
    for q in pts:
        if 'ax' in q: q['ax']=[float(v) for v in np.array(q['ax'],np.float32)@Ry.T]
    paths=[]
    if tf.get('env')=='ship':
        G=[q for q in pts if q['k']=='glow' and q['p'][2]<(lo[2]+off[2])*k*0.2]
        used=[False]*len(G)
        for i,q in enumerate(G):
            if used[i]: continue
            grp=[j for j,o in enumerate(G) if not used[j] and abs(o['p'][0]-q['p'][0])<.35*max(.3,q['s']) and abs(o['p'][1]-q['p'][1])<.35*max(.3,q['s'])]
            for j in grp: used[j]=True
            best=max((G[j] for j in grp),key=lambda o:o['p'][2]); paths.append(dict(name='engine',closed=False,pts=[best['p'],[float(max(.08,best['s']*.45))]]))
    json.dump(dict(pivot=piv,mats=mats,pts=pts,paths=paths,k=float(k),off=[float(v) for v in off]),open(f'{outdir}/{name}.json','w'))
    print(name,'v',len(P),'t',sum(len(s[1]) for s in surf)//3,flush=True)
if __name__=='__main__':
    od=sys.argv[2]; os.makedirs(od+'/tex',exist_ok=True)
    TT={}
    names=[]
    for n in sys.argv[3:]:
        if n.endswith('.json'): TT.update(json.load(open(n)))
        else: names.append(n)
    if names==['all']: names=list(TT)
    for nm in names:
        tf=TT.get(nm,{}); e=SHIP if tf.get('env')=='ship' else STUDIO
        sl=(tf['len']/14 if 'like' in tf and False else tf['len']/14 if 'len' in tf else tf['radius']/14 if 'radius' in tf else tf['part']/8 if 'part' in tf else 1.6)
        main(f'{sys.argv[1]}/{nm}.glb',nm,od,env=e,tf=tf,split_len=sl)
