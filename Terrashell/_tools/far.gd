extends SceneTree
# far.gd: makes meshes/far_<name>.res, each redesigned bubble and ship as one piece for when it's tiny on screen. run it again if one of their models changes
# usage: godot --headless --path . -s _tools/far.gd
const K=["energy","energy2","farm","farm2","foundry","foundry2","garden","garden2","home","ice","ice2","military","military2","mining","mining2","nemesis","research","research2","shipyard","shipyard2"]
const BIG=["berg","hulk","isle","shard","halo","scaffold","monolith","b_fort","b_post"]
var avg={}
func mean(t):
	if t==null: return Color(1,1,1)
	if not avg.has(t):
		var g=t.get_image()
		g.decompress()
		g.clear_mipmaps()
		g.convert(Image.FORMAT_RGBA8)
		var c=Vector3.ZERO
		var n=0
		for y in range(0,g.get_height(),maxi(1,g.get_height()/32)):
			for x in range(0,g.get_width(),maxi(1,g.get_width()/32)):
				var q=g.get_pixel(x,y).srgb_to_linear()
				c+=Vector3(q.r,q.g,q.b)
				n+=1
		c/=n
		avg[t]=Color(c.x,c.y,c.z)
	return avg[t]
func _init():
	for k in K:
		if ResourceLoader.exists("res://meshes/x_std/"+k+".res"): one(k,200.0)
	for f in DirAccess.get_files_at("res://meshes/x_std/"):
		if f.ends_with(".res") and f.substr(0,2) in ["s_","n_","h_"]: one(f.trim_suffix(".res"),60.0)
		elif f.trim_suffix(".res") in BIG or f.begins_with("v_") or f.begins_with("y_"): one(f.trim_suffix(".res"),130.0)
	quit()
func one(k,steps):
	var m=load("res://meshes/x_std/"+k+".res")
	var V=PackedVector3Array()
	var N=PackedVector3Array()
	var C=PackedColorArray()
	var B=PackedByteArray()
	var E=PackedByteArray()
	var I=PackedInt32Array()
	var S=m.get("_surfaces")
	var full=0
	# details smaller than this are smaller than a pixel wherever this model is used, so they run together
	var cell=m.get_aabb().size.length()/steps
	var seen={}
	var tri={}
	for s in S.size():
		var q=m.surface_get_material(s)
		var a=m.surface_get_arrays(s)
		full+=a[Mesh.ARRAY_INDEX].size()/3
		if not q is ShaderMaterial: continue
		var al=q.get_shader_parameter("albedo")
		al=(al if al!=null else Color(1,1,1)).srgb_to_linear()
		var tx=mean(q.get_shader_parameter("albedo_tex")) if q.get_shader_parameter("has_tex") else Color(1,1,1)
		var em=q.get_shader_parameter("emis")
		var ek=q.get_shader_parameter("emis_e")
		var ev=Vector3.ZERO
		if em!=null and ek!=null:
			var et=mean(q.get_shader_parameter("emis_tex")) if q.get_shader_parameter("has_etex") else tx
			var ec=Vector3(em.r,em.g,em.b) if em is Color else em
			ev=ec*Vector3(et.r,et.g,et.b)*float(ek)*.55
		var ro=q.get_shader_parameter("rough")
		var me=q.get_shader_parameter("metal")
		ro=.6 if ro==null else ro
		var role=q.get_shader_parameter("role")
		role=0 if role==null else role
		me=.3 if me==null else me
		# the coarsest version the model already has
		var ix=a[Mesh.ARRAY_INDEX]
		var l=S[s].get("lods",[])
		if l.size()>1:
			var b:PackedByteArray=l[l.size()-1]
			ix=PackedInt32Array()
			if int(S[s].vertex_count)<=65535:
				for i in b.size()/2: ix.append(b.decode_u16(i*2))
			else: ix=b.to_int32_array()
		var c0:PackedByteArray=a[Mesh.ARRAY_CUSTOM0]
		for t in range(0,ix.size(),3):
			var ks=[]
			var cells={}
			for h in 3:
				var p=a[Mesh.ARRAY_VERTEX][ix[t+h]]
				var c=Vector3i((p/cell).round())
				cells[c]=1
				ks.append([c,ix[t+h]])
			if cells.size()<3: continue
			var out=[]
			for w in ks:
				var i=w[1]
				var nr=a[Mesh.ARRAY_NORMAL][i]
				var key=[w[0],Vector3i((nr*1.6).round()),s]
				if not seen.has(key):
					seen[key]=V.size()
					V.append(a[Mesh.ARRAY_VERTEX][i])
					N.append(nr)
					var vc=a[Mesh.ARRAY_COLOR][i] if a[Mesh.ARRAY_COLOR]!=null else Color(1,1,1)
					C.append(Color(sqrt(minf(1.0,vc.r*vc.r*al.r*tx.r)),sqrt(minf(1.0,vc.g*vc.g*al.g*tx.g)),sqrt(minf(1.0,vc.b*vc.b*al.b*tx.b)),ro))
					B.append_array(c0.slice(i*8,i*8+8))
					for h in 3: E.append(int(255.0*sqrt(clampf(ev[h]/8.0,0.0,1.0))))
					E.append(int(role)*64+int(63.0*me))
				out.append(seen[key])
			var srt=out.duplicate()
			srt.sort()
			if tri.has(srt): continue
			tri[srt]=1
			for o in out: I.append(o)
	if I.size()/3>20000:
		# leaves and railings: run together a little more
		return one(k,steps*.8)
	var ar=[]
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX]=V
	ar[Mesh.ARRAY_NORMAL]=N
	ar[Mesh.ARRAY_COLOR]=C
	ar[Mesh.ARRAY_CUSTOM0]=B
	ar[Mesh.ARRAY_CUSTOM1]=E
	ar[Mesh.ARRAY_INDEX]=I
	var n=ArrayMesh.new()
	n.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar,[],{},Mesh.ARRAY_CUSTOM_RGBA_HALF<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT|Mesh.ARRAY_CUSTOM_RGBA8_UNORM<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	var mt=ShaderMaterial.new()
	mt.shader=load("res://shaders/far.gdshader")
	n.surface_set_material(0,mt)
	n.set_meta("std",true)
	n.set_meta("info",{})
	ResourceSaver.save(n,"res://meshes/far_"+k+".res",ResourceSaver.FLAG_COMPRESS)
	print("FAR ",k," pieces ",S.size()," -> 1, triangles ",full," -> ",I.size()/3," corners ",V.size())
