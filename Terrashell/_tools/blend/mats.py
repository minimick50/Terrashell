import bpy,sys
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[1])
for o in bpy.context.scene.objects:
    if o.type!='MESH': continue
    print("OBJ",o.name,len(o.data.polygons),[s.material.name for s in o.material_slots], [round(v,2) for v in o.dimensions])
for m in bpy.data.materials:
    b=m.node_tree.nodes.get('Principled BSDF') if m.use_nodes else None
    if not b: continue
    tex=[n.image.name for n in m.node_tree.nodes if n.type=='TEX_IMAGE' and n.image]
    print("MAT",m.name,[round(x,2) for x in b.inputs['Base Color'].default_value][:3],'em',[round(x,2) for x in b.inputs['Emission Color'].default_value][:3],round(b.inputs['Emission Strength'].default_value,2),'rough',round(b.inputs['Roughness'].default_value,2),'metal',round(b.inputs['Metallic'].default_value,2),tex)
