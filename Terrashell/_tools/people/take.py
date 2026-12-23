# take.py SRC OUT NAME... : pulls one person each out of the library's files: points, faces, seams, weights and skeleton, in metres with y up and facing +z
import bpy,sys,glob,os
import numpy as np
SRC,OUT=sys.argv[1:3]
def keep(n):
    # the bones that matter at this size. faces and fingertips follow the nearest one kept
    n=n.replace('Bip01 ','')
    for s in 'LR':
        if n.startswith(s+' Finger'):
            d=n[len(s)+7:]
            return '%s F%s%s'%(s,d[0],'b' if len(d)>1 and d[0]!='0' or len(d)>1 else '')
        if n.startswith(s+' Toe'): return s+' Toe0'
    B=['Pelvis','Spine','Spine1','Spine2','Neck','Head','MJaw']
    if n in B: return n
    if n in ('MBottomLip','MTongue','LMouthBottom','RMouthBottom'): return 'MJaw'
    if n in ('REyeBlinkTop','LEyeBlinkTop'): return 'Lids'
    if n[:2] in ('L ','R '): return n
    return 'Head'
FIX=np.array([[1,0,0],[0,0,1],[0,-1,0]],float)      # blender's z up to y up
for name in sys.argv[3:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    f=glob.glob(f'{SRC}/Assets/Avatars/*/{name}/Export/{name}.fbx')[0]
    bpy.ops.wm.fbx_import(filepath=f)
    A=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; M=[o for o in bpy.data.objects if o.type=='MESH']
    M=max(M,key=lambda o:len(o.data.vertices)); me=M.data; me.calc_loop_triangles()
    W=np.array(M.matrix_world); P=np.array([v.co for v in me.vertices])@W[:3,:3].T+W[:3,3]
    N3=np.linalg.inv(W[:3,:3]).T
    LN=np.array([l.normal for l in me.corner_normals] if False else [c.vector for c in me.corner_normals]); LN=LN@N3.T; LN/=np.linalg.norm(LN,axis=1)[:,None]
    uv=np.array([u.uv for u in me.uv_layers[0].data]); tri=np.array([t.loops for t in me.loop_triangles]); lv=np.array([l.vertex_index for l in me.loops]); mat=np.array([t.material_index for t in me.loop_triangles])
    bones=[b.name for b in A.data.bones]; R={b.name:np.array(A.matrix_world@b.matrix_local) for b in A.data.bones}; par={b.name:(b.parent.name if b.parent else '') for b in A.data.bones}
    gn=[g.name for g in M.vertex_groups]; w=[[(gn[g.group],g.weight) for g in v.groups] for v in me.vertices]
    np.savez_compressed(f'{OUT}/{name}.npz',P=P@FIX.T,LN=LN@FIX.T,uv=uv,tri=tri,lv=lv,mat=mat,mats=np.array([m.name for m in me.materials]),bones=np.array(bones),R=np.array([np.block([[FIX@R[b][:3,:3],(FIX@R[b][:3,3])[:,None]],[np.zeros((1,3)),np.ones((1,1))]]) for b in bones]),par=np.array([par[b] for b in bones]),w=np.array(w,dtype=object),keep=np.array([keep(b) for b in bones]))
    print('TOOK',name,len(P),len(tri),[m.name for m in me.materials])
