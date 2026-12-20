extends Node3D
# dev preview: args mesh az el dist out
var SZ=int(OS.get_environment("SZ")) if OS.has_environment("SZ") else 1200
func _ready():
	var a=OS.get_cmdline_user_args(); get_window().size=Vector2i(SZ,SZ); get_window().content_scale_size=Vector2i(SZ,SZ)
	var env=Environment.new(); env.background_mode=Environment.BG_COLOR; env.background_color=Color(.004,.004,.006); env.tonemap_mode=Environment.TONE_MAPPER_ACES; env.tonemap_exposure=float(a[5]) if a.size()>5 else 1.0; env.glow_enabled=true; env.glow_intensity=.55; env.glow_bloom=.04; env.glow_hdr_threshold=1.0; env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	var w=WorldEnvironment.new(); w.environment=env; add_child(w)
	var m=MeshInstance3D.new(); m.mesh=load("res://meshes/"+a[0]+".res"); var s=ShaderMaterial.new(); s.shader=load("res://shaders/city.gdshader"); s.set_shader_parameter("plate",load("res://tex/plate.png")); m.material_override=s; add_child(m)
	if a[0].split("_")[0] not in ["s","n","b","x","hall","mech1","person1","gate","asteroid","tram","hall"]:
		for i in 2:
			var g=MeshInstance3D.new(); var sp=SphereMesh.new(); sp.radius=10; sp.height=20; sp.radial_segments=96; sp.rings=48; g.mesh=sp; var gm=ShaderMaterial.new(); gm.shader=load("res://shaders/glass.gdshader") if i else load("res://shaders/glass_in.gdshader"); gm.set_shader_parameter("inner",1.0-i); gm.render_priority=i; g.material_override=gm; add_child(g)
	var c=Camera3D.new(); add_child(c); c.fov=35; var az=deg_to_rad(float(a[1])); var el=deg_to_rad(float(a[2])); var d=float(a[3]); var tg=Vector3.ZERO
	if a.size()>6: tg=Vector3(float(a[6]),float(a[7]),float(a[8]))
	c.position=tg+Vector3(sin(az)*cos(el),sin(el),cos(az)*cos(el))*d; c.look_at(tg); c.near=.05
	for i in 4: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[4]); get_tree().quit()
