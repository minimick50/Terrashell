# moves.py SRC OUT CLIP... : reads motion capture and keeps where every bone is in each frame, in metres with y up. 30 frames a second
import bpy,sys,glob
import numpy as np
SRC,OUT=sys.argv[1:3]
FIX=np.eye(4); FIX[:3,:3]=[[1,0,0],[0,0,1],[0,-1,0]]
for c in sys.argv[3:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    f=sorted(glob.glob(f'{SRC}/Assets/Animations/*/{c}.max.fbx'))[0]
    bpy.ops.wm.fbx_import(filepath=f)
    A=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; s=bpy.context.scene
    a,b=[int(v) for v in bpy.data.actions[0].frame_range]; b=min(b,a+900)
    N=[p.name for p in A.pose.bones if not p.name.endswith('Nub') and 'Finger' not in p.name or p.name[-1] in '01234' and 'Finger' in p.name]
    F=[]
    for t in range(a,b+1):
        s.frame_set(t); W=A.matrix_world
        F.append([np.array(W@A.pose.bones[n].matrix) for n in N])
    F=FIX@np.array(F); R=FIX@np.array([np.array(A.matrix_world@A.data.bones[n].matrix_local) for n in N])
    np.savez_compressed(f'{OUT}/{c}.npz',F=F.astype(np.float32),R=R.astype(np.float32),N=np.array(N)); i=N.index('Bip01 Pelvis')
    print('MOVE',c,len(F),'pelvis y %.2f..%.2f'%(F[:,i,1,3].min(),F[:,i,1,3].max()),'xz drift %.2f'%np.abs(F[-1,i,[0,2],3]-F[0,i,[0,2],3]).max(),'at',F[0,i,[0,2],3].round(2))
