extends SceneTree
# Build step: forge .bin -> compressed ArrayMesh .res
func _init():
	var dir=ProjectSettings.globalize_path("res://").path_join("_tools/forge/out/"); var only=OS.get_cmdline_user_args()
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".bin"): continue
		var n=f.get_basename()
		if only.size()>0 and not (n in only): continue
		var h=FileAccess.open(dir+f,FileAccess.READ); var nv=h.get_32(); var nt=h.get_32()
		var P=h.get_buffer(nv*12).to_float32_array(); var N=h.get_buffer(nv*12).to_float32_array(); var C=h.get_buffer(nv*4); var B=h.get_buffer(nv*8); var A=h.get_buffer(nv*4); var I=h.get_buffer(nt*12).to_int32_array()
		var pv=PackedVector3Array(); pv.resize(nv); var nn=PackedVector3Array(); nn.resize(nv); var cc=PackedColorArray(); cc.resize(nv)
		for i in nv:
			pv[i]=Vector3(P[i*3],P[i*3+1],P[i*3+2]); nn[i]=Vector3(N[i*3],N[i*3+1],N[i*3+2]); cc[i]=Color8(C[i*4],C[i*4+1],C[i*4+2],C[i*4+3])
		var a=[]; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=pv; a[Mesh.ARRAY_NORMAL]=nn; a[Mesh.ARRAY_COLOR]=cc; a[Mesh.ARRAY_CUSTOM0]=B; a[Mesh.ARRAY_CUSTOM1]=A; a[Mesh.ARRAY_INDEX]=I
		var m=ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},(Mesh.ARRAY_CUSTOM_RGBA_HALF<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)|(Mesh.ARRAY_CUSTOM_RGBA8_UNORM<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		var js=JSON.parse_string(FileAccess.get_file_as_string(dir+n+".json")); m.set_meta("info",js)
		ResourceSaver.save(m,"res://meshes/"+n+".res",ResourceSaver.FLAG_COMPRESS); print(n," ",nv," ",nt)
	quit()
