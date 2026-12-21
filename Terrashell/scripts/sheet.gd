extends Node3D
# dev: many meshes on one sheet. args: cols az el mesh:dist ...
func _ready():
	var a=OS.get_cmdline_user_args(); var S=int(a[0]); var cols=int(a[1]); var az=deg_to_rad(float(a[2])); var el=deg_to_rad(float(a[3])); var out=a[4]; var L=a.slice(5); var rows=int(ceil(L.size()/float(cols)))
	get_window().size=Vector2i(S*cols,S*rows); get_window().content_scale_size=get_window().size; var g=GridContainer.new(); g.columns=cols; g.add_theme_constant_override("h_separation",0); g.add_theme_constant_override("v_separation",0); add_child(g)
	for q in L:
		var p=q.split(":"); var c=SubViewportContainer.new(); var v=SubViewport.new(); v.size=Vector2i(S,S); v.own_world_3d=true; v.msaa_3d=Viewport.MSAA_4X; c.add_child(v); g.add_child(c)
		var env=Environment.new(); env.background_mode=Environment.BG_COLOR; env.background_color=Color(.012,.014,.022); env.tonemap_mode=Environment.TONE_MAPPER_ACES; env.glow_enabled=true; env.glow_intensity=.5; env.glow_hdr_threshold=1.0; var w=WorldEnvironment.new(); w.environment=env; v.add_child(w)
		var m=MeshInstance3D.new(); m.mesh=load("res://meshes/"+p[0]+".res"); var s=ShaderMaterial.new(); s.shader=load("res://shaders/city.gdshader"); s.set_shader_parameter("plate",load("res://tex/plate.png")); s.set_shader_parameter("tscale",.3); if not m.mesh.has_meta("std"): m.material_override=s
		v.add_child(m)
		var cam=Camera3D.new(); v.add_child(cam); cam.fov=32; var bb=m.mesh.get_aabb(); var ce=Vector3.ZERO; var d=float(p[1]) if p.size()>1 else 0.0
		if d<=0.0: ce=bb.get_center(); d=bb.size.length()*1.25
		cam.position=ce+Vector3(sin(az)*cos(el),sin(el),cos(az)*cos(el))*d; cam.look_at(ce); cam.near=.05
	for i in 5: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out); get_tree().quit()
