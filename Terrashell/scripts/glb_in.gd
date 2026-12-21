extends SceneTree
# turns design-pack .glb files into game meshes: one mesh, surfaces by material, our std shader, shared textures, LODs
# usage: godot --headless --path . --script scripts/glb_in.gd -- src_dir name1 name2 ...
var texcache = {}
func _init():
	var a = OS.get_cmdline_user_args(); var dir = a[0]
	for nm in a.slice(1): one(dir, nm)
	quit()
func tex_of(img: Image) -> Texture2D:
	if img == null: return null
	var maxs = 512
	if img.get_width() > maxs or img.get_height() > maxs: img.resize(mini(img.get_width(), maxs), mini(img.get_height(), maxs), Image.INTERPOLATE_LANCZOS)
	var key = str(img.get_width()) + "x" + str(img.get_height()) + ":" + str(hash(img.get_data()))
	if texcache.has(key): return texcache[key]
	var path = "res://tex/std/%s.res" % str(abs(hash(key)))
	if ResourceLoader.exists(path): texcache[key] = load(path); return texcache[key]
	img.convert(Image.FORMAT_RGBA8); img.generate_mipmaps()
	var t = PortableCompressedTexture2D.new(); t.create_from_image(img, PortableCompressedTexture2D.COMPRESSION_MODE_LOSSY, false, 0.85)
	ResourceSaver.save(t, path); t = load(path); texcache[key] = t; return t
func conv(m: Material, nm: String) -> Material:
	var s = m as StandardMaterial3D
	if s == null: return m
	if s.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or s.albedo_color.a < 0.99 or nm.begins_with("glass") or nm.begins_with("GLASS"):
		var g = StandardMaterial3D.new(); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; g.albedo_color = s.albedo_color; g.albedo_color.a = clampf(s.albedo_color.a, .06, .4)
		g.roughness = .05; g.metallic = .3; g.cull_mode = BaseMaterial3D.CULL_DISABLED; g.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		if s.emission_enabled: g.emission_enabled = true; g.emission = s.emission; g.emission_energy_multiplier = s.emission_energy_multiplier
		if s.albedo_texture: g.albedo_texture = tex_of(s.albedo_texture.get_image())
		g.vertex_color_use_as_albedo = true; return g
	var q = ShaderMaterial.new(); q.shader = load("res://shaders/std.gdshader")
	var t = tex_of(s.albedo_texture.get_image()) if s.albedo_texture else null
	if t: q.set_shader_parameter("albedo_tex", t); q.set_shader_parameter("has_tex", true)
	q.set_shader_parameter("albedo", s.albedo_color); q.set_shader_parameter("rough", s.roughness); q.set_shader_parameter("metal", s.metallic)
	if s.emission_enabled: q.set_shader_parameter("emis", s.emission); q.set_shader_parameter("emis_e", s.emission_energy_multiplier)
	var base = nm.rsplit("_", true, 1)[0]
	var role = {hull=1, hull2=1, deck=1, trim=2, accent=2, gun=2, win=3, light=3, lamp=3}.get(base, 0)
	if role == 0 and s.emission_enabled and s.emission.get_luminance() > .2: role = 3
	q.set_shader_parameter("role", role)
	q.set_shader_parameter("bump", 1.0 if t and role != 3 else 0.0)
	if s.cull_mode == BaseMaterial3D.CULL_DISABLED: q.set_shader_parameter("two_side", true)
	return q
func one(dir, nm):
	var doc = GLTFDocument.new(); var st = GLTFState.new()
	if doc.append_from_file(dir + "/" + nm + ".glb", st) != OK: print("FAIL ", nm); return
	var root = doc.generate_scene(st)
	var im = ImporterMesh.new(); var aabb = AABB(); var first = true; var tris = 0
	var stack = [root]
	while stack.size():
		var n = stack.pop_back(); stack.append_array(n.get_children())
		if n is ImporterMeshInstance3D: push_error("importer mesh?")
		if n is MeshInstance3D and n.mesh:
			var xf = n.global_transform if n.is_inside_tree() else n.transform
			for si in n.mesh.get_surface_count():
				var arr = n.mesh.surface_get_arrays(si); var mat = n.mesh.surface_get_material(si); var mn = mat.resource_name if mat else ""
				var stl = SurfaceTool.new(); stl.create_from_arrays(arr); stl.index()
				var ar2 = stl.commit_to_arrays(); tris += ar2[Mesh.ARRAY_INDEX].size() / 3
				for v in ar2[Mesh.ARRAY_VERTEX]:
					if first: aabb = AABB(v, Vector3.ZERO); first = false
					else: aabb = aabb.expand(v)
				im.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar2, [], {}, conv(mat, mn), mn)
	im.generate_lods(25.0, 60.0, [])
	var mesh = im.get_mesh()
	var pts = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + nm + ".json")) if FileAccess.file_exists(dir + "/" + nm + ".json") else []
	mesh.set_meta("std", true); mesh.set_meta("pts", pts); mesh.set_meta("aabb", aabb)
	ResourceSaver.save(mesh, "res://meshes/x_std/%s.res" % nm, ResourceSaver.FLAG_COMPRESS)
	print("ok ", nm, " tris ", tris, " surfaces ", mesh.get_surface_count(), " size ", aabb.size)
	root.free()
