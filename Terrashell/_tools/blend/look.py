# render a .glb from three sides so it can be studied: python3 look.py file.glb out.png
import bpy,sys,math,mathutils
src,out=sys.argv[1],sys.argv[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
obs=[o for o in bpy.context.scene.objects if o.type=='MESH']
mn=mathutils.Vector((1e9,)*3); mx=-mn
for o in obs:
    for c in o.bound_box:
        w=o.matrix_world@mathutils.Vector(c); mn=mathutils.Vector(map(min,mn,w)); mx=mathutils.Vector(map(max,mx,w))
ctr=(mn+mx)/2; R=(mx-mn).length*.62
print("objects",len(obs),"size",[round(v,2) for v in (mx-mn)])
mats=set()
for o in obs:
    for s in o.material_slots:
        if s.material: mats.add(s.material.name)
print("materials",sorted(mats)[:30])
s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.device='CPU'
s.render.resolution_x=1500; s.render.resolution_y=500; s.render.film_transparent=False
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.05,.05,.06,1); w.node_tree.nodes['Background'].inputs[1].default_value=1.0
for loc,e in [((1,-1,1.4),3.0),((-1,.6,.5),1.0)]:
    L=bpy.data.lights.new('l','SUN'); L.energy=e; lo=bpy.data.objects.new('l',L); s.collection.objects.link(lo); lo.rotation_euler=mathutils.Vector(loc).to_track_quat('Z','Y').to_euler()
import os
tiles=[]
for i,(az,el) in enumerate([(35,18),(125,25),(270,70)]):
    cam=bpy.data.cameras.new('c'); cam.lens=50; co=bpy.data.objects.new('c',cam); s.collection.objects.link(co)
    d=mathutils.Vector((math.cos(math.radians(az))*math.cos(math.radians(el)),math.sin(math.radians(az))*math.cos(math.radians(el)),math.sin(math.radians(el))))
    co.location=ctr+d*R*2.3; co.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.camera=co
    s.render.resolution_x=500; s.render.resolution_y=500; s.render.filepath=f'/tmp/_look{i}.png'; bpy.ops.render.render(write_still=True); tiles.append(f'/tmp/_look{i}.png')
import numpy as np
from PIL import Image
Image.fromarray(np.hstack([np.asarray(Image.open(t).convert('RGB')) for t in tiles])).save(out)
