# make.py SRC X MV OUT [NAME...] : turns what take.py and moves.py pulled out into the game's people
#   OUT/pN.npz the model, OUT/hi/pN.webp the full picture for rooms, OUT/lo/pN.webp a small one for the street, OUT/moves_m.npz and moves_f.npz how everybody moves
# without names: everybody and the moves
import sys,os,glob,json
import numpy as np, cv2
from PIL import Image
import bpy
from mathutils.bvhtree import BVHTree
SRC,X,MV,OUT=sys.argv[1:5]; ONLY=sys.argv[5:]
F=.81/1.82                     # the game's people are this tall in their own units
KEEP=['Pelvis','Spine','Spine1','Spine2','Neck','Head','MJaw']+[s+b for s in ('L ','R ') for b in ('Clavicle','UpperArm','Forearm','Hand','F0','F1','F2','F3','F4','F1b','F2b','F3b','F4b','Thigh','Calf','Foot','Toe0')]
def bone(n):
    # the library's name for one of ours
    if n[2:] in ('F0','F1','F2','F3','F4'): return 'Bip01 %sFinger%s'%(n[:2],n[3])
    if n[2:]in('F1b','F2b','F3b','F4b'): return 'Bip01 %sFinger%s1'%(n[:2],n[3])
    return 'Bip01 '+n
# ---------------------------------------------------------------- who's who. (picture, which part, the colour it's dyed). parts: a range of hues, or top/legs/feet by where they are on the body
# the first part is the one each copy can wear in its own colour
C=dict(rust='#7d4a30',olive='#5d5a37',ochre='#96713a',navy='#2f3c4c',leather='#6a4327',tan='#a58a62',cream='#d8c8a4',bark='#4a3728',teal='#3f5049',brick='#7a3529',brass='#b98f45',char='#3a3632',plum='#55323a',moss='#4b5538',sand='#bda679',slate='#4c565a')
WHO=[
 ('Construction_Male_03',[('body',(190,235),'rust'),('helmet','all','brass')]),
 ('Construction_Male_02',[('body',(180,235),'olive'),('helmet','all','cream')]),
 ('Construction_Male_04',[('body',(190,235),'ochre'),('helmet','all','rust')]),
 ('Construction_Female_01',[('body',(40,64),'leather'),('body',(190,235),'slate'),('helmet','all','brass')]),
 ('Delivery_Male_01',[('body',(340,20),None),('body','jeans','bark')]),
 ('Gardener_Male_01',[('body','top',None),('body',(38,60),'char')]),
 ('Wood_Male_01',[('body','blueshirt','cream'),('body','jeans','bark')]),
 ('Police_Male_01',[('body',(190,235),'teal'),('head',(190,235),'teal')]),
 ('Pilot_Male_01',[('body','top',None)]),
 ('Business_Male_04',[('body','top',None)]),
 ('Business_Female_01',[('body','dark','plum')]),
 ('Business_Female_02',[('body','top',None)]),
 ('Chef_Female_01',[('body','light','cream')]),
 ('Female_Adult_04',[('body','top',None)]),
 ('Female_Adult_07',[('body','top',None),('body','jeans','tan')]),
 ('Female_Adult_09',[('body','top',None)]),
 ('Female_Adult_11',[('body','top',None)]),
 ('Female_Adult_15',[('body',(205,265,.09),'ochre')]),
 ('Male_Adult_03',[('body','top',None)]),
 ('Male_Adult_05',[('body','top',None)]),
 ('Male_Adult_12',[('body',(175,250,.07),'leather'),('body','lowjeans','slate'),('body','feet','bark')]),
 ('Male_Adult_14',[('body','top',None)]),
 ('Male_Adult_18',[('body','top',None)]),
 ('Female_Adult_14',[('body','top',None)]),
 ('Medical_Male_03',[('body','light','cream')]),
 ('Male_Adult_02',[('body','top',None)]),
 ('Sports_Male_01',[('body','shorts','brick')]),
 ('Sports_Female_02',[('body','grey','teal'),('body','swim','slate')]),
 ('Sports_Male_01',[('body','shorts','slate'),('skin',(.62,.50,.42),None)]),
 ('Sports_Female_02',[('body','grey','ochre'),('body','swim','bark'),('skin',(.66,.54,.46),None)])]
DROP=('pistol',)
def hexc(h): return np.array([int(h[i:i+2],16) for i in (1,3,5)],np.float32)/255
def lum(a): return a[...,0]*.3+a[...,1]*.59+a[...,2]*.11
def pic(name,part,al):
    f=[q for q in glob.glob(f'{SRC}/Assets/Avatars/*/{name}/Textures/*.tga') if q.lower().endswith(('_%s_color.tga'%part,'_%s_color_a.tga'%part)) and not(part=='opacity' and 'glasses' in q)]
    return np.array(Image.open(f[0]).convert('RGBA' if al else 'RGB')).astype(np.float32)/255
def raster(uv,val,s):
    # which triangle covers each texel
    m=np.full((s,s),-1,np.int32); p=np.stack([uv[...,0]*s,(1-uv[...,1])*s],-1)
    for i,t in enumerate(p): cv2.fillConvexPoly(m,np.round(t).astype(np.int32),int(val[i]))
    return m
def heights(uv,y3,tm,s):
    # how high up the body each texel is: every triangle's height is a flat slope across the picture
    p=np.stack([uv[...,0]*s,(1-uv[...,1])*s],-1); a=p[:,1]-p[:,0]; b=p[:,2]-p[:,0]; det=a[:,0]*b[:,1]-a[:,1]*b[:,0]; det=np.where(np.abs(det)<1e-6,1e-6,det); da=y3[:,1]-y3[:,0]; db=y3[:,2]-y3[:,0]
    gx=(da*b[:,1]-db*a[:,1])/det; gy=(db*a[:,0]-da*b[:,0])/det; Y,X_=np.mgrid[0:s,0:s]; t=np.maximum(tm,0); h=y3[t,0]+gx[t]*(X_-p[t,0,0])+gy[t]*(Y-p[t,0,1]); return np.clip(h,y3[t].min(-1),y3[t].max(-1))
def fill(a,cov):
    # carry the edges outwards, so nothing black creeps in along the seams from far away
    from scipy.ndimage import distance_transform_edt
    i=distance_transform_edt(~cov,return_distances=False,return_indices=True); return a[i[0],i[1]]
KNEE=.60      # shorts end here, for whoever is dressed to swim
def bare(P):
    # trousers become legs: below the hem everything is drawn in towards the middle of its own leg
    Q=P.copy(); R=lambda y: np.interp(y,[0,.10,.16,.34,.47,.60,.70],[.060,.050,.041,.058,.060,.072,.2])
    for q in (-1,1):
        L=(P[:,1]<.70)&(P[:,0]*q>0); ys=np.linspace(.02,.70,24); ax=np.array([P[L&(np.abs(P[:,1]-y)<.04)][:,[0,2]].mean(0) if (L&(np.abs(P[:,1]-y)<.04)).any() else [q*.1,0] for y in ys])
        i=np.nonzero(L&(P[:,1]>.085))[0]; c=np.stack([np.interp(P[i,1],ys,ax[:,k]) for k in (0,1)],1); d=P[i][:,[0,2]]-c; l=np.maximum(np.linalg.norm(d,axis=1),1e-6); t=R(P[i,1]); n=np.where(l>t,t+(l-t)*.12,l); Q[i,0]=c[:,0]+d[:,0]*n/l; Q[i,2]=c[:,1]+d[:,1]*n/l
    return Q
def person(idx,name,ops):
    d=np.load(f'{X}/{name}.npz',allow_pickle=True); P=d['P'].astype(np.float64); tri=d['tri']; lv=d['lv']; mats=[str(m) for m in d['mats']]; mat=d['mat']; uv=d['uv']; LN=np.nan_to_num(d['LN'],nan=.577); W=d['w']; kp={str(b):str(k) for b,k in zip(d['bones'],d['keep'])}
    part=[m.split('_',1)[1].replace('A_','').lower() for m in mats]; swim=any(q[1]=='swim' for q in ops); P0=P
    ok=np.array([part[m] not in DROP for m in mat]); tri=tri[ok]; mat=mat[ok]
    if swim: P=bare(P)
    # weights: the three bones that matter most
    kid={k:i for i,k in enumerate(KEEP)}; kid['Lids']=kid['Head']; kid['L F0b']=kid['L F0']; kid['R F0b']=kid['R F0']
    BW=np.zeros((len(P),len(KEEP)),np.float32)
    for i,g in enumerate(W):
        for n,w in g: BW[i,kid.get(kp[str(n)],kid['Head'])]+=w
    top3=np.argsort(-BW,1)[:,:3]; w3=np.take_along_axis(BW,top3,1); w3/=np.maximum(w3.sum(1,keepdims=True),1e-6); dom=top3[:,0]
    # shade in the folds: how much of the sky each point can see
    T_=lv[tri]; bv=BVHTree.FromPolygons(P.tolist(),T_.tolist()); VN=np.zeros_like(P); np.add.at(VN,lv,LN); VN=np.nan_to_num(VN); VN/=np.maximum(np.linalg.norm(VN,axis=1),1e-9)[:,None]
    r=np.random.default_rng(3); D=r.normal(size=(40,3)); D/=np.linalg.norm(D,axis=1)[:,None]; D[:,1]=np.abs(D[:,1])*.75+D[:,1]*.25; ao=np.zeros(len(P))
    for i in range(len(P)):
        n=VN[i]; o=P[i]+n*.004; h=0.;q=0.
        for v in D:
            c=float(v@n)
            if c<=.05: continue
            q+=c
            if bv.ray_cast(o.tolist(),v.tolist(),.5)[0] is None: h+=c
        ao[i]=h/max(q,1e-6)
    # ---- the picture: body and head side by side, small things in a strip underneath
    S=1024; hy=any(p_ in('opacity','glasses') for p_ in part); Q=512 if hy else 256; AT=np.zeros((S+Q,S*2,4),np.float32); nx=0; ref=.3; nuv=uv.copy(); my=P[T_].mean(1); db=dom[T_]
    db=np.array([np.bincount(t).argmax() for t in db]); nm=np.array(KEEP)[db]
    for pi in sorted(set(mat),key=lambda q:0 if part[q]=='body' else 1 if part[q]=='head' else 2):
        pt=part[pi]; sel=mat==pi; al=pt in('opacity','glasses'); a=pic(name,{'glasses':'glasses_opacity'}.get(pt,pt),al)
        big=pt in('body','head'); w,h=(S,S) if big else (S,Q) if pt=='opacity' else (512,Q); x,y=(0 if pt=='body' else S,0) if big else (nx,S); nx+=0 if big else w
        u=uv[tri[sel]]; u=u-np.floor(u.mean(1,keepdims=True))
        a=cv2.resize(a,(w,h),interpolation=cv2.INTER_AREA); rgb=a[...,:3]; A=a[...,3] if a.shape[2]==4 else np.ones((h,w),np.float32)
        tm=raster(u,np.nonzero(sel)[0],max(w,h)); tm=cv2.resize(tm,(w,h),interpolation=cv2.INTER_NEAREST); cov=tm>=0
        mask=np.zeros((h,w),np.float32)
        if not al:
            tt=np.maximum(tm,0); lo_=np.full(len(tri),0); lo_[np.nonzero(sel)[0]]=np.arange(sel.sum()); py=heights(u,P[T_[sel]][...,1],np.where(cov,lo_[tt],-1),S) if big else my[tt][...,1]; bn=nm[tt]; hsv=cv2.cvtColor(rgb,cv2.COLOR_RGB2HSV); Lu=lum(rgb)
            hand=np.isin(bn,[s+b for s in('L ','R ') for b in('Hand','F0','F1','F2','F3','F4','F1b','F2b','F3b','F4b')]); leg=np.isin(bn,[s+b for s in('L ','R ') for b in('Thigh','Calf')]); foot=np.isin(bn,[s+b for s in('L ','R ') for b in('Foot','Toe0')])|(py<.11)
            skin=(hsv[...,0]>4)&(hsv[...,0]<32)&(hsv[...,1]>.25)&(hsv[...,1]<.62)&(hsv[...,2]>.45)
            if name=='Police_Male_01' and pt=='body':
                # nobody's flag, nobody's badge
                blue=(hsv[...,0]>195)&(hsv[...,0]<222)&(hsv[...,1]>.2)&(hsv[...,1]<.62); bad=cov&~blue&~hand&~foot&(py>1.0)&(py<1.6)&np.isin(bn,['L UpperArm','R UpperArm','L Clavicle','R Clavicle','Spine2','Spine1'])&(hsv[...,1]>.05)
                rgb=cv2.inpaint((rgb*255).astype(np.uint8),cv2.dilate(bad.astype(np.uint8),np.ones((9,9))),5,cv2.INPAINT_TELEA).astype(np.float32)/255; hsv=cv2.cvtColor(rgb,cv2.COLOR_RGB2HSV); Lu=lum(rgb)
            first=True
            for q in ops:
                if q[0]!=pt: first=first and q[0]!='body'; continue
                k=q[1]
                if isinstance(k,tuple): lo,hi=k[:2]; H=hsv[...,0]; m=((H>=lo)&(H<=hi) if lo<hi else (H>=lo)|(H<=hi))&(hsv[...,1]>(k[2] if len(k)>2 else .28 if lo>100 and lo<300 else .42))&(hsv[...,2]>.06)&(~hand if pt=='body' else True)
                elif k=='all': m=np.ones((h,w),bool)
                elif k=='dark': m=(Lu<.24)&(py<1.52)&~hand&(py>.085)
                elif k=='light': m=(Lu>.45)&(hsv[...,1]<.2)&(py<1.52)&~hand
                elif k=='grey': m=(hsv[...,1]<.16)&(py>.85)&(py<1.5)&~hand
                elif k=='shorts': m=(py>.55)&(py<1.02)&~skin
                elif k=='top': m=~hand&~leg&~foot&(py>.88)&(py<1.53)&~(skin&(py>1.36))
                elif k=='legs': m=leg&~foot
                elif k in('jeans','lowjeans'): top_=1.09 if k=='jeans' else .97; m=(hsv[...,0]>175)&(hsv[...,0]<250)&(hsv[...,1]>.05)&(py<top_)&(py>.04)&~hand; m=m|((Lu>.3)&(hsv[...,1]<.2)&(py<min(top_,1.0))&(py>.1)&~hand&~foot)
                elif k=='blueshirt': m=((hsv[...,0]>165)&(hsv[...,0]<250)&(py>=.99))|((hsv[...,1]<.12)&(py>=.99)&~skin&(py<1.5))
                elif k=='feet': m=foot&(py<.085)
                elif k=='swim':
                    # the skin of their own arms, from the hem down
                    m=(py<1.06)&~hand&(leg|foot|np.isin(bn,['Pelvis','Spine'])); arm=cov&skin&np.isin(bn,['L Forearm','R Forearm','L UpperArm','R UpperArm']); tone=np.median(rgb[arm],0); low=(m&(py<KNEE)&cov).astype(np.float32); low=cv2.GaussianBlur(low,(0,0),1.0)[...,None]; soft=cv2.GaussianBlur(Lu,(0,0),5); md=np.median(Lu[m&cov]); own=tone*np.clip(1+.16*(soft/max(md,.02)-1),.86,1.12)[...,None]
                m=m&cov
                if k=='shorts': m=cv2.morphologyEx(m.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((25,25)))>0
                if not m.any(): print('   nothing for',name,q); continue
                sm=cv2.GaussianBlur(m.astype(np.float32),(0,0),1.1); med=np.median(Lu[m])
                if q[2]:
                    base=Lu if k!='shorts' else cv2.GaussianBlur(Lu*0+med,(0,0),1); t=hexc(C[q[2]]); rat=np.clip(base/max(med,.02),.12,2.3)**.85; new=np.clip(t*rat[...,None],0,1); rgb=rgb*(1-sm[...,None])+new*sm[...,None]
                if k=='swim': rgb=rgb*(1-low)+own*low
                if first and pt=='body': mask=sm.copy(); ref=float(np.median(lum(rgb)[m])); first=False; mask=mask*(py>1.0) if q[1]==(175,250,.07) else mask
            for q in ops:
                # the same build, another person: darker skin and hair
                if q[0]=='skin': H=cv2.cvtColor(rgb,cv2.COLOR_RGB2HSV); on=((H[...,0]<50)|(H[...,0]>335))&((H[...,1]>.16)|(H[...,2]<.4))&~((py<1.4)&(pt=='body')&(mask>.3)); f=cv2.GaussianBlur(on.astype(np.float32),(0,0),2)[...,None]; rgb=rgb*(1-f)+rgb*np.array(q[1],np.float32)*f
            # a little warmth over everything, and nothing brighter than old linen
            rgb=rgb*np.array([1.02,.985,.93]); g=lum(rgb)[...,None]; rgb=g+(rgb-g)*.96; rgb=np.where(rgb>.72,.72+(rgb-.72)*.55,rgb)
            rgb=fill(rgb,cov); mask=np.where(cov,mask,0); mask=fill(mask,cov)
            AT[y:y+h,x:x+w,:3]=rgb; AT[y:y+h,x:x+w,3]=mask
        else:
            rgb=rgb*np.array([1.02,.985,.93]); c2=cov&(A>.8)
            if c2.any(): e=cv2.GaussianBlur(np.clip((A-.55)/.3,0,1),(0,0),.8)[...,None]; rgb=rgb*e+cv2.GaussianBlur(fill(rgb,c2),(0,0),1.2)*(1-e)      # the dark that sits round every strand in the library's picture goes
            AT[y:y+h,x:x+w,:3]=rgb; AT[y:y+h,x:x+w,3]=np.clip((A-.3)/.5,0,1) if pt=='opacity' else A
        L_=tri[sel]; nuv[L_]=np.stack([(x+np.clip(u[...,0],.001,.999)*w)/(S*2),(y+np.clip(1-u[...,1],.001,.999)*h)/(S+Q)],-1)
    # ---- corners that agree share a point
    cl=np.array([part[m] in('opacity','glasses') for m in mat]); K=np.concatenate([lv[:,None].astype(np.float64),np.round(nuv*4096),np.round(LN*24)],1)
    out={}
    for key,sl in (('a',~cl),('b',cl)):
        if not sl.any(): continue
        L_=tri[sl].ravel(); _,fi,inv=np.unique(K[L_],axis=0,return_index=True,return_inverse=True); c=L_[fi]; v=lv[c]
        out.update({key+'v':(P[v]*F).astype(np.float32),key+'n':LN[c].astype(np.float32),key+'t':nuv[c].astype(np.float32),key+'b':np.concatenate([top3[v],np.round(ao[v]*255)[:,None].astype(int)],1).astype(np.uint8),key+'w':np.concatenate([np.round(w3[v]*255),np.full((len(v),1),255)],1).astype(np.uint8),key+'i':inv.ravel().reshape(-1,3).astype(np.int32)})
    os.makedirs(OUT+'/hi',exist_ok=True); os.makedirs(OUT+'/lo',exist_ok=True); I=(np.clip(AT,0,1)*255+.5).astype(np.uint8)
    # exact: colour has to survive where alpha is nothing, because alpha here is the cloth and not how solid it is
    Image.fromarray(I).save(f'{OUT}/hi/p{idx}.webp',quality=86,alpha_quality=80,exact=True,method=5); Image.fromarray(cv2.resize(I,(512,(S+Q)//4),interpolation=cv2.INTER_AREA)).save(f'{OUT}/lo/p{idx}.webp',quality=86,alpha_quality=80,exact=True,method=5)
    # for build.gd: a line of json saying what follows, then the numbers
    h={}; blob=b''
    for k,v in out.items(): h[k]=[len(blob),v.nbytes]; blob+=v.tobytes()
    open(f'{OUT}/p{idx}.bin','wb').write((json.dumps(dict(ref=ref,man=int(name.split('_')[1]=='Male'),tall=float(P[:,1].max()*F),a=h))+'\n').encode()+blob); print('MADE',idx,name,'points',len(out['av'])+len(out.get('bv',[])),'triangles',len(tri),'picture %d kB'%(os.path.getsize(f'{OUT}/hi/p{idx}.webp')//1024),'cloth %.2f'%ref)
# ---------------------------------------------------------------- how they move. (name, capture for everything, capture for the top half or None, seconds)
CLIPS=[('walk','walk_neutral_01',None,0),('stroll','walk_stroll_01',None,0),('stand','idle_neutral_01',None,7),('look','idle_look_around_01',None,5),('wait','idle_waiting_01',None,9),('talk','gestic_talk_neutral_01',None,9),('chat','gestic_talk_excited_01',None,9),('listen','gestic_listen_neutral_01',None,9),
 ('sit','sit_chair_idle_neutral_01',None,9),('sitlook','sit_chair_idle_look_around',None,7),('sitease','sit_chair_idle_relaxed_01',None,9),('sitface','sit_chair_gestic_thoughtful',None,9),('sitclap','sit_chair_idle_neutral_01','claphands_01',6),('sitlaugh','sit_chair_idle_neutral_01','gestic_laugh_loud',8),
 ('present','gestic_presentation_right_01',None,9),('dance','dancing_neutral',None,12),('think','gestic_thoughtful_01',None,8),('note','documents_note',None,8),('clap','claphands_02',None,6),('laugh','gestic_laugh_low',None,8),('sitbow','sit_chair_idle_neutral_01',None,9)]
# heads up: how far above level each of these looks, on average. the captures were made by somebody looking at the floor
GAZE=dict(sit=6,sitlook=3,sitease=6,sitface=-6,sitclap=6,sitlaugh=4,stand=0,wait=0,think=-8,listen=0,talk=0,chat=0,laugh=0,clap=2)
UP=[i for i,k in enumerate(KEEP) if not k[2:] in('Thigh','Calf','Foot','Toe0') and k!='Pelvis']
def moves(g):
    ref=[n for n,_ in WHO if n.split('_')[1]==('Male' if g=='m' else 'Female')][0]; d=np.load(f'{X}/{ref}.npz',allow_pickle=True); bn=[str(b) for b in d['bones']]; B=np.array([d['R'][bn.index(bone(k))] for k in KEEP]); iB=np.linalg.inv(B)
    def load(c):
        q=np.load(f'{MV}/{g}_{c}.npz',allow_pickle=True); n=[str(v) for v in q['N']]; return q['F'][:,[n.index(bone(k)) for k in KEEP]].astype(np.float64)
    rows=[]; info=[]
    for name,c,u,sec in CLIPS:
        A=load(c); pel=A[:,0,:3,3].copy()
        if name in('walk','stroll'):
            # one stride, on the spot: take out how far it went
            n=len(A)-1; v=(pel[-1]-pel[0])/n; v[1]=0; print('  ',g,name,'%.2f m/s'%(np.linalg.norm(v)*30),'heading',v.round(3)); A[:,:,:3,3]-=(np.arange(len(A))[:,None]*v)[:,None,:]; A[:,:,[0,2],3]-=pel[0][[0,2]]; T=np.linspace(0,n,25)[:-1]
            S=A[np.floor(T).astype(int)]*(1-(T%1))[:,None,None,None]+A[np.minimum(np.floor(T).astype(int)+1,n)]*(T%1)[:,None,None,None]; secs=n/30
        else:
            A[:,:,[0,2],3]-=pel[:,[0,2]].mean(0)
            if u:
                U=load(u); m=min(len(U),sec*30) if u!='claphands_01' else min(len(U)-20,sec*30); s0=10 if u=='claphands_01' else 0; U=U[s0:s0+m]; A=A[np.arange(len(U))%len(A)]; D_=A[:,0,:3,3]-U[:,0,:3,3]; up_=U[:,UP].copy(); up_[:,:,:3,3]+=D_[:,None]; A[:,UP]=up_      # upright, as they stood, on the seat they're sitting on
            n=len(A); m=min(n-1,sec*30)
            # the stretch whose end is most like its beginning
            J=A[:,:,:3,3]; best=(9e9,0,m)
            for a in range(0,max(1,n-m),6):
                for l in range(int(m*.75),m+1,5):
                    if a+l>=n: break
                    e=np.abs(J[a]-J[a+l]).mean()+4*np.abs((J[a+1]-J[a])-(J[a+l]-J[a+l-1])).mean()
                    if e<best[0]: best=(e,a,l)
            _,a,l=best; k=max(8,int(round(l/3))); T=a+np.arange(k)*l/k; S=A[np.minimum(np.round(T).astype(int),n-1)].copy(); f=min(8,k//3)
            pre=A[np.clip(np.round(a-(f-np.arange(f))*l/k).astype(int),0,n-1)] if a>=f*l/k else np.repeat(A[a:a+1],f,0)
            w=np.linspace(0,1,f+1)[1:]; w=w*w*(3-2*w); S[-f:]=S[-f:]*(1-w)[:,None,None,None]+pre*w[:,None,None,None]; secs=l/30
        if name in GAZE:
            # half of it from the neck and half from the head
            H=KEEP.index('Head'); N_=KEEP.index('Neck'); fw=((S[:,H]@iB[H])[:,:3,:3]/np.linalg.norm((S[:,H]@iB[H])[:,:3,0],axis=1)[:,None,None])[:,:,2]; pit=np.degrees(np.arctan2(fw[:,1],np.hypot(fw[:,0],fw[:,2]))).mean(); up=np.radians(np.clip(GAZE[name]-pit,-32,32))/2
            for j,kids in ((N_,[N_,H,KEEP.index('MJaw')]),(H,[H,KEEP.index('MJaw')])):
                for t in range(len(S)):
                    f_=S[t,H,:3,:3]@iB[H][:3,:3]; f_=f_[:,2]*[1,0,1]; ax=np.cross([0,1,0],f_); ax/=max(np.linalg.norm(ax),1e-9); c,s_=np.cos(-up),np.sin(-up); K_=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]); Q=np.eye(3)+s_*K_+(1-c)*K_@K_; p=S[t,j,:3,3].copy()
                    for k_ in kids: S[t,k_,:3,3]=Q@(S[t,k_,:3,3]-p)+p; S[t,k_,:3,:3]=Q@S[t,k_,:3,:3]
            print('  ',g,name,'looked %.0f, now %.0f'%(pit,pit+np.degrees(up)*2))
        M=S@iB[None]; M[:,:,:3,3]*=F
        # joints blended between two frames shrink a little: put them back to size
        U_,_,Vt=np.linalg.svd(M[:,:,:3,:3]); M[:,:,:3,:3]=U_@Vt
        info.append((len(rows),len(M),secs)); rows+=list(M)
    R=np.array(rows)[:,:,:3,:].astype(np.float32).reshape(len(rows),-1,4); open(f'{OUT}/moves_{g}.bin','wb').write((json.dumps(dict(w=R.shape[1],h=R.shape[0],info=info,names=[c[0] for c in CLIPS]))+'\n').encode()+R.astype(np.float16).tobytes()); print('MOVES',g,R.shape)
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    for i,(n,o) in enumerate(WHO):
        if not ONLY or n in ONLY or 'p%d'%(i+1) in ONLY: person(i+1,n,o)
    if not ONLY or 'moves' in ONLY: moves('m'); moves('f')
