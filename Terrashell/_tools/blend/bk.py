# Blender kit for Terrashell models: borrow the design pack's materials, build with bevelled parts, export for glbx.py
# Blender is Z up; models face -Y (so they come out nose +Z in the game's glTF space)
import bpy, bmesh, math, json, os, mathutils
from mathutils import Vector, Matrix, Euler
HERE = os.path.dirname(os.path.abspath(__file__))
GLB = os.path.join(HERE, '../designs/glb/')
OUT = os.path.join(HERE, 'out/')
PICS = os.environ.get('TS_OUT', os.path.join(HERE, 'out'))     # check pictures from look() go here
os.makedirs(OUT, exist_ok=True)
M = {}          # materials by short name
GLOWS = []      # engine / glow points for the sidecar json

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    M.clear(); GLOWS.clear()

def borrow(src, names, prefix=''):
    """take materials from a design-pack model: names maps our name -> their material name"""
    before = set(bpy.data.materials.keys())
    bpy.ops.import_scene.gltf(filepath=GLB + src + '.glb')
    for o in list(bpy.context.scene.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for ours, theirs in names.items():
        m = bpy.data.materials.get(theirs)
        if m is None:
            # second import of a name gets a suffix
            cand = [k for k in bpy.data.materials.keys() if k.startswith(theirs) and k not in before]
            m = bpy.data.materials[cand[0]]
        m = m.copy(); m.name = prefix + ours; M[ours] = m
        for nd in m.node_tree.nodes:
            if nd.type == 'UVMAP': nd.uv_map = ''          # use our own UVs, whatever the source called its map
        nt = m.node_tree
        for nd in list(nt.nodes):
            if nd.type in ('VERTEX_COLOR', 'ATTRIBUTE'):        # the pack's vertex colours aren't on our meshes: count them as white
                for l in list(nd.outputs[0].links):
                    inp = l.to_socket; nt.links.remove(l)
                    try: inp.default_value = (1, 1, 1, 1)
                    except Exception:
                        try: inp.default_value = 1.0
                        except Exception: pass
    return M

def mat(name, col, rough=.5, metal=.3, em=None, ems=0.0, alpha=1.0):
    """a plain material; the name's first word sets its role in the game (hull, trim, lamp, glass...)"""
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    if em is not None:
        b.inputs['Emission Color'].default_value = (*em, 1); b.inputs['Emission Strength'].default_value = ems
    if alpha < 1:
        b.inputs['Alpha'].default_value = alpha; m.blend_method = 'BLEND'
    M[name.split('_')[0] if name not in M else name] = m; M[name] = m
    return m

def _fin(o, m, bevel, uv=1.0, smooth=False):
    o.data.materials.clear(); o.data.materials.append(M[m] if isinstance(m, str) else m)
    if bevel > 0:
        md = o.modifiers.new('b', 'BEVEL'); md.width = bevel; md.segments = 2; md.limit_method = 'ANGLE'
    if smooth:
        for p in o.data.polygons: p.use_smooth = True
    # box-projected UVs so textured materials tile at a steady size
    bpy.context.view_layer.objects.active = o
    for s in bpy.context.selected_objects: s.select_set(False)
    o.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.cube_project(cube_size=uv, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    return o

def box(loc, size, m, bevel=.03, rot=(0, 0, 0), uv=1.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.object; o.scale = size; bpy.ops.object.transform_apply(scale=True)
    return _fin(o, m, bevel, uv)

def cyl(loc, r, h, m, axis='Z', verts=24, bevel=.02, r2=None, rot=None, uv=1.0, cap=True):
    """cylinder (or cone if r2) of height h centred at loc along an axis"""
    R = {'Z': (0, 0, 0), 'X': (0, math.pi / 2, 0), 'Y': (math.pi / 2, 0, 0)}[axis] if rot is None else rot
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=h, location=loc, rotation=R, end_fill_type='NGON' if cap else 'NOTHING')
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r, radius2=r2, depth=h, location=loc, rotation=R, end_fill_type='NGON' if cap else 'NOTHING')
    o = bpy.context.object
    for p in o.data.polygons: p.use_smooth = len(p.vertices) == 4
    return _fin(o, m, bevel, uv)

def ball(loc, r, m, scale=(1, 1, 1), seg=24, uv=1.0):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=max(8, seg // 2), radius=r, location=loc)
    o = bpy.context.object; o.scale = scale; bpy.ops.object.transform_apply(scale=True)
    for p in o.data.polygons: p.use_smooth = True
    return _fin(o, m, 0, uv)

def ring(loc, R, r, m, axis='Z', seg=48, rot=None):
    Rr = {'Z': (0, 0, 0), 'X': (0, math.pi / 2, 0), 'Y': (math.pi / 2, 0, 0)}[axis] if rot is None else rot
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=seg, minor_segments=10, location=loc, rotation=Rr)
    o = bpy.context.object
    for p in o.data.polygons: p.use_smooth = True
    return _fin(o, m, 0)

def tube(pts, r, m, r_end=None, seg=10):
    """a bent tube through points (limbs, pipes, ribs); tapers to r_end"""
    cu = bpy.data.curves.new('t', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = r; cu.bevel_resolution = 3; cu.use_fill_caps = True
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        sp.points[i].co = (*p, 1)
        if r_end is not None: sp.points[i].radius = 1 + (r_end / r - 1) * i / max(1, len(pts) - 1)
    o = bpy.data.objects.new('t', cu); bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    for s in bpy.context.selected_objects: s.select_set(False)
    o.select_set(True); bpy.ops.object.convert(target='MESH')
    o = bpy.context.object
    for p in o.data.polygons: p.use_smooth = True
    return _fin(o, m, 0, .5)

def wedge(pts2d, depth, m, loc=(0, 0, 0), rot=(0, 0, 0), bevel=.02, uv=1.0):
    """an extruded flat shape (fins, blades, plates): pts2d in the XY plane, thickness along Z"""
    me = bpy.data.meshes.new('w'); bm = bmesh.new()
    vs = [bm.verts.new((x, y, -depth / 2)) for x, y in pts2d]; f = bm.faces.new(vs)
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    for v in [e for e in r['geom'] if isinstance(e, bmesh.types.BMVert)]: v.co.z = depth / 2
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('w', me); bpy.context.collection.objects.link(o); o.location = loc; o.rotation_euler = rot
    return _fin(o, m, bevel, uv)

def array_around(fn, n, start=0.0):
    return [fn(i, start + i * 2 * math.pi / n) for i in range(n)]

def glow(p, s, c='9fd8ff', k='glow'):
    """an engine or light point; p in Blender space (converted to glTF on export)"""
    GLOWS.append(dict(k=k, p=[p[0], p[2], -p[1]], c=c, s=s))

def export(name):
    # one object, everything applied: glbx reads raw mesh positions and ignores node transforms
    obs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    for o in bpy.context.selected_objects: o.select_set(False)
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.join()
    for o in bpy.context.scene.objects: o.select_set(o.type == 'MESH')
    bpy.ops.export_scene.gltf(filepath=OUT + name + '.glb', export_format='GLB', use_selection=True, export_apply=True, export_yup=True)
    json.dump(GLOWS, open(OUT + name + '.json', 'w'))
    n = sum(len(o.data.polygons) for o in bpy.context.scene.objects if o.type == 'MESH')
    print('EXPORTED', name, 'faces', n)

def look(path, size=(500, 500), views=((35, 18), (125, 25), (270, 70)), dist=2.3, bg=(.05, .05, .06)):
    """a quick three-view render to check the model"""
    s = bpy.context.scene
    obs = [o for o in s.objects if o.type == 'MESH']
    mn = Vector((1e9,) * 3); mx = -mn
    for o in obs:
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c); mn = Vector(map(min, mn, w)); mx = Vector(map(max, mx, w))
    ctr = (mn + mx) / 2; R = (mx - mn).length * .62
    s.render.engine = 'CYCLES'; s.cycles.samples = 20; s.cycles.device = 'CPU'
    w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (*bg, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 1.0
    for d_, e in [((1, -1, 1.4), 3.0), ((-1, .6, .5), 1.0)]:
        L = bpy.data.lights.new('l', 'SUN'); L.energy = e; lo = bpy.data.objects.new('l', L); s.collection.objects.link(lo)
        lo.rotation_euler = Vector(d_).to_track_quat('Z', 'Y').to_euler()
    tiles = []
    for i, (az, el) in enumerate(views):
        cam = bpy.data.cameras.new('c'); cam.lens = 50; co = bpy.data.objects.new('c', cam); s.collection.objects.link(co)
        d = Vector((math.cos(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
        co.location = ctr + d * R * dist; co.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler(); s.camera = co
        s.render.resolution_x, s.render.resolution_y = size; s.render.filepath = os.path.join(PICS, f'_lk{i}.png')
        bpy.ops.render.render(write_still=True); tiles.append(os.path.join(PICS, f'_lk{i}.png'))
    import numpy as np
    from PIL import Image
    Image.fromarray(np.hstack([np.asarray(Image.open(t).convert('RGB')) for t in tiles])).save(os.path.join(PICS, path))
    for o in list(s.objects):
        if o.type in ('CAMERA', 'LIGHT'): bpy.data.objects.remove(o, do_unlink=True)
