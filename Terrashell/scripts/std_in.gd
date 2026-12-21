extends SceneTree
# builds game meshes from forge/xout (made by glbx.py): baked light in CUSTOM0, our std shader, shared textures, automatic LODs
# usage: godot --headless --path . --script scripts/std_in.gd -- name1 name2 ...
const SRC = "/home/claude/forge/xout/"
var tc = {}
func _init():
	var a = OS.get_cmdline_user_args()
	var L = Array(a)
	if L == ["all"]:
		L = []
		for f in DirAccess.get_files_at(SRC): if f.ends_with(".bin"): L.append(f.get_basename())
	a = L
	for nm in a: one(nm)
	quit()
func tex(h):
	if tc.has(h): return tc[h]
	var path = "res://tex/std/%s.res" % h
	if not ResourceLoader.exists(path):
		var img = Image.load_from_file(SRC + "tex/" + h + ".png"); img.generate_mipmaps(); img.compress(Image.COMPRESS_S3TC, Image.COMPRESS_SOURCE_SRGB)  # RGBA images become DXT5, keeping the leaf cut-outs
		ResourceSaver.save(ImageTexture.create_from_image(img), path, ResourceSaver.FLAG_COMPRESS)
	tc[h] = load(path); return tc[h]
func mat(m):
	var nm = String(m.name); var base = nm.rsplit("_", true, 1)[0]
	var col = Color(m.col[0], m.col[1], m.col[2], m.col[3])
	if m.blend != "OPAQUE" and m.blend != "MASK" or base.to_lower().begins_with("glass"):
		var g = StandardMaterial3D.new(); g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.albedo_color = Color(col.r, col.g, col.b, clampf(col.a, .05, .45)) if not nm.begins_with("GLASS") else Color(col.r * .5, col.g * .55, col.b * .6, .07)
		g.cull_mode = BaseMaterial3D.CULL_BACK if nm.begins_with("GLASS") else BaseMaterial3D.CULL_DISABLED; g.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		g.render_priority = 1
		if m.tex: g.albedo_texture = tex(m.tex)
		if Vector3(m.em[0], m.em[1], m.em[2]).length() > .01: g.albedo_color = Color(m.em[0], m.em[1], m.em[2], clampf(col.a, .1, .8)); g.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		return g
	var q = ShaderMaterial.new(); q.shader = load("res://shaders/std_cut.gdshader" if m.blend == "MASK" else "res://shaders/std.gdshader")
	if m.tex: q.set_shader_parameter("albedo_tex", tex(m.tex)); q.set_shader_parameter("has_tex", true)
	q.set_shader_parameter("albedo", col); q.set_shader_parameter("rough", m.rough); q.set_shader_parameter("metal", m.metal)
	var em = Color(m.em[0], m.em[1], m.em[2])
	if em.get_luminance() > .001: q.set_shader_parameter("emis", em); q.set_shader_parameter("emis_e", m.emk)
	if m.get("etex"): q.set_shader_parameter("emis_tex", tex(m.etex)); q.set_shader_parameter("has_etex", true)
	var role = {hull = 1, hull2 = 1, deck = 1, trim = 2, accent = 2, gun = 2, win = 3, light = 3, lamp = 3}.get(base, 0)
	if role == 0 and (em.get_luminance() > .15 or m.get("etex")): role = 3
	q.set_shader_parameter("role", role); q.set_shader_parameter("bump", .9 if m.tex and role != 3 else 0.0)
	return q
func one(nm):
	var f = FileAccess.open(SRC + nm + ".bin", FileAccess.READ); var info = JSON.parse_string(FileAccess.get_file_as_string(SRC + nm + ".json"))
	var nv = f.get_32()
	var P = f.get_buffer(nv * 12).to_float32_array(); var N = f.get_buffer(nv * 12).to_float32_array(); var U = f.get_buffer(nv * 8).to_float32_array()
	var C = f.get_buffer(nv * 16).to_float32_array(); var B = f.get_buffer(nv * 16).to_float32_array()
	var aabb = AABB(Vector3(P[0], P[1], P[2]), Vector3.ZERO)
	var ns = f.get_32(); var im = ImporterMesh.new(); var tris = 0
	for s in ns:
		var mid = f.get_32(); var cnt = f.get_32(); var ix = f.get_buffer(cnt * 4).to_int32_array()
		var remap = {}; var sv = PackedVector3Array(); var sn = PackedVector3Array(); var su = PackedVector2Array(); var sc = PackedColorArray(); var sb = PackedByteArray(); var si = PackedInt32Array(); si.resize(cnt)
		for k in cnt:
			var o = ix[k]
			if not remap.has(o):
				remap[o] = sv.size(); var v = Vector3(P[o*3], P[o*3+1], P[o*3+2]); sv.append(v); aabb = aabb.expand(v)
				sn.append(Vector3(N[o*3], N[o*3+1], N[o*3+2])); su.append(Vector2(U[o*2], U[o*2+1])); sc.append(Color(C[o*4], C[o*4+1], C[o*4+2], 1.0))
				var bo = sb.size(); sb.resize(bo + 8); sb.encode_half(bo, B[o*4]); sb.encode_half(bo + 2, B[o*4+1]); sb.encode_half(bo + 4, B[o*4+2]); sb.encode_half(bo + 6, B[o*4+3])
			si[k] = remap[o]
		var arr = []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = sv; arr[Mesh.ARRAY_NORMAL] = sn; arr[Mesh.ARRAY_TEX_UV] = su; arr[Mesh.ARRAY_COLOR] = sc; arr[Mesh.ARRAY_CUSTOM0] = sb; arr[Mesh.ARRAY_INDEX] = si
		var fmt = Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, mat(info.mats[mid]), String(info.mats[mid].name), fmt); tris += cnt / 3
	if not OS.has_environment("NOLOD"): im.generate_lods(25.0, 60.0, [])
	var mesh = im.get_mesh(); mesh.set_meta("std", true); mesh.set_meta("pts", info.pts); mesh.set_meta("aabb", aabb)
	mesh.set_meta("info", {paths = info.get("paths", []), vents = [], lod = 0})
	ResourceSaver.save(mesh, "res://meshes/x_std/%s.res" % nm, ResourceSaver.FLAG_COMPRESS)
	print("ok ", nm, " tris ", tris, " surfaces ", ns, " size ", aabb.size)
