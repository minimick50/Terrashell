extends SceneTree
# godot --headless --path . --script _tools/people/build.gd -- OUT : the last step. makes meshes/x_std/personN.res and tex/people/moves_*.res from what make.py wrote
func head(f): return JSON.parse_string(f.get_line())
func _init():
	var D=OS.get_cmdline_user_args()[0]
	for g in ["m","f"]:
		var f=FileAccess.open(D+"/moves_%s.bin"%g,FileAccess.READ)
		var h=head(f)
		var t=ImageTexture.create_from_image(Image.create_from_data(int(h.w),int(h.h),false,Image.FORMAT_RGBAH,f.get_buffer(f.get_length()-f.get_position())))
		var c=[]
		for q in h.info: c.append(Vector4(q[0],q[1],q[2],0))
		t.set_meta("clips",c)
		t.set_meta("names",h.names)
		ResourceSaver.save(t,"res://tex/people/moves_%s.res"%g,ResourceSaver.FLAG_COMPRESS)
		print("moves ",g," ",h.w," x ",h.h)
	var n=1
	while FileAccess.file_exists(D+"/p%d.bin"%n):
		var f=FileAccess.open(D+"/p%d.bin"%n,FileAccess.READ)
		var h=head(f)
		var at=f.get_position()
		var get_=func(k): f.seek(at+int(h.a[k][0])); return f.get_buffer(int(h.a[k][1]))
		var im=ImporterMesh.new()
		for s in ["a","b"]:
			if not h.a.has(s+"v"): continue
			var A=[]
			A.resize(Mesh.ARRAY_MAX)
			A[Mesh.ARRAY_VERTEX]=v3(get_.call(s+"v"))
			A[Mesh.ARRAY_NORMAL]=v3(get_.call(s+"n"))
			var u=get_.call(s+"t").to_float32_array()
			var U=PackedVector2Array()
			for i in range(0,u.size(),2): U.append(Vector2(u[i],u[i+1]))
			A[Mesh.ARRAY_TEX_UV]=U
			A[Mesh.ARRAY_CUSTOM0]=get_.call(s+"b")
			A[Mesh.ARRAY_CUSTOM1]=get_.call(s+"w")
			var I=get_.call(s+"i").to_int32_array()
			# Godot wants them the other way round
			for i in range(0,I.size(),3): var q=I[i+1]; I[i+1]=I[i+2]; I[i+2]=q
			A[Mesh.ARRAY_INDEX]=I
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES,A,[],{},null,s,(Mesh.ARRAY_CUSTOM_RGBA8_UNORM<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)|(Mesh.ARRAY_CUSTOM_RGBA8_UNORM<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		im.generate_lods(25.0,60.0,[])
		var m=im.get_mesh()
		for i in m.get_surface_count():
			var q=ShaderMaterial.new()
			q.shader=load("res://shaders/person.gdshader" if i==0 else "res://shaders/person_hair.gdshader")
			q.set_shader_parameter("cloth",float(h.ref))
			m.surface_set_material(i,q)
		# everybody is measured the same, so tall people stay tall
		m.custom_aabb=AABB(Vector3(-.24,0,-.30),Vector3(.48,.81,.60))
		m.set_meta("std",true)
		m.set_meta("person",n)
		m.set_meta("man",int(h.man)==1)
		m.set_meta("pivot",Vector2(.36,.6))
		m.set_meta("info",{"paths":[],"spots":[]})
		ResourceSaver.save(m,"res://meshes/x_std/person%d.res"%n,ResourceSaver.FLAG_COMPRESS)
		n+=1
	print("people ",n-1)
	quit()
func v3(b): 
	var f=b.to_float32_array()
	var o=PackedVector3Array()
	for i in range(0,f.size(),3): o.append(Vector3(f[i],f[i+1],f[i+2]))
	return o
