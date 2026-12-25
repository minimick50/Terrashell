extends SceneTree
# far.gd: one-piece models for a distance. run it again if one of their models changes
#   meshes/far_<name>.res   a bubble or a piece of scenery, for when it's tiny on screen
#   meshes/mid_<ship>.res   a ship from about an inch long on the screen down to a speck. it carries its own coarser steps, each marked with how far it strays from the
#                           real shape, and the engine only uses one while that's less than a pixel. dome glass stays glass
# usage: godot --headless --path . -s _tools/far.gd            everything
#        godot --headless --path . -s _tools/far.gd -- ships   only the ships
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
	for f in DirAccess.get_files_at("res://meshes/x_std/"):
		if f.ends_with(".res") and f.substr(0,2) in ["s_","n_","h_"]: ship(f.trim_suffix(".res"))
	if "ships" in OS.get_cmdline_user_args():
		quit()
		return
	for k in K:
		if ResourceLoader.exists("res://meshes/x_std/"+k+".res"): one(k,200.0)
	for f in DirAccess.get_files_at("res://meshes/x_std/"):
		if f.trim_suffix(".res") in BIG or f.begins_with("v_") or f.begins_with("y_"): one(f.trim_suffix(".res"),130.0)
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
const FMT=Mesh.ARRAY_CUSTOM_RGBA_HALF<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT|Mesh.ARRAY_CUSTOM_RGBA8_UNORM<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
func lin(q,k,none):
	var c=q.get_shader_parameter(k)
	if c==null: return none
	return (c if c is Color else Color(c.x,c.y,c.z)).srgb_to_linear()
func val(q,k,none):
	var c=q.get_shader_parameter(k)
	return none if c==null else c
func ship(k):
	var m=load("res://meshes/x_std/"+k+".res")
	var A=blank()
	var weld={}
	var glass=[]
	var full=0
	for s in m.get_surface_count():
		var q=m.surface_get_material(s)
		var a=m.surface_get_arrays(s)
		full+=a[Mesh.ARRAY_INDEX].size()/3
		if not q is ShaderMaterial:
			glass.append([a,q])
			continue
		var al=lin(q,"albedo",Color(1,1,1))
		var tx=mean(q.get_shader_parameter("albedo_tex")) if val(q,"has_tex",false) else Color(1,1,1)
		var ec=lin(q,"emis",Color(0,0,0))
		var et=mean(q.get_shader_parameter("emis_tex")) if val(q,"has_etex",false) else tx
		var ev=Vector3(ec.r*et.r,ec.g*et.g,ec.b*et.b)*float(val(q,"emis_e",0.0))*.55
		var ro=float(val(q,"rough",.6))
		# up close a dark texture is a dull one as well
		if val(q,"has_tex",false) and float(val(q,"bump",0.0))>0.0: ro=clampf(ro+(.45-(tx.r+tx.g+tx.b)/3.0)*.5,.1,1.0)
		var code=int(val(q,"role",0))*64+int(63.0*float(val(q,"metal",.3)))
		var P=a[Mesh.ARRAY_VERTEX]
		var to=PackedInt32Array()
		to.resize(P.size())
		for i in P.size():
			var nr=a[Mesh.ARRAY_NORMAL][i]
			# corners that only differ in where they sit on a texture are one corner here
			var key=[Vector3i((P[i]*2000.0).round()),Vector3i((nr*20.0).round()),s]
			if not weld.has(key):
				weld[key]=A.V.size()
				A.V.append(P[i])
				A.N.append(nr)
				var vc=a[Mesh.ARRAY_COLOR][i] if a[Mesh.ARRAY_COLOR]!=null else Color(1,1,1)
				A.C.append(Color(sqrt(minf(1.0,vc.r*vc.r*al.r*tx.r)),sqrt(minf(1.0,vc.g*vc.g*al.g*tx.g)),sqrt(minf(1.0,vc.b*vc.b*al.b*tx.b)),ro))
				A.B.append_array(a[Mesh.ARRAY_CUSTOM0].slice(i*8,i*8+8))
				for h in 3: A.E.append(int(255.0*sqrt(clampf(ev[h]/8.0,0.0,1.0))))
				A.E.append(code)
			to[i]=weld[key]
		for i in a[Mesh.ARRAY_INDEX]: A.I.append(to[i])
	var n=ArrayMesh.new()
	var mt=ShaderMaterial.new()
	mt.shader=load("res://shaders/far.gdshader")
	var fine=m.get_aabb().size.length()/110.0
	var said=steps(n,A,mt,fine)
	for q in glass:
		var G=blank()
		G.V=q[0][Mesh.ARRAY_VERTEX]
		G.N=q[0][Mesh.ARRAY_NORMAL]
		G.I=q[0][Mesh.ARRAY_INDEX]
		said+="  glass"+steps(n,G,q[1],fine)
	n.set_meta("std",true)
	n.set_meta("info",{})
	ResourceSaver.save(n,"res://meshes/mid_"+k+".res",ResourceSaver.FLAG_COMPRESS)
	print("SHIP ",k," pieces ",m.get_surface_count()," -> ",n.get_surface_count(),", triangles ",full," ->",said)
func blank(): return {V=PackedVector3Array(),N=PackedVector3Array(),C=PackedColorArray(),B=PackedByteArray(),E=PackedByteArray(),I=PackedInt32Array()}
func steps(n,A,mt,fine):
	# the engine's own simplifier, which knows how far each step strays. what's nearer the truth than fine is more than anyone could see, so that's left out
	var ar=[]
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX]=A.V
	ar[Mesh.ARRAY_NORMAL]=A.N
	ar[Mesh.ARRAY_INDEX]=A.I
	var L=[[0.0,A.I]]
	# twice: once keeping every edge crisp, which can only go so far, and once letting them soften, for when it's too small to tell
	for soft in [89.0,170.0]:
		var im=ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES,ar)
		im.generate_lods(soft,soft,[])
		for w in im.get_surface_lod_count(0):
			var e=im.get_surface_lod_size(0,w)
			if soft<100.0 and e>fine*2.5 or soft>100.0 and e<fine*2.5: continue
			L.append([e,im.get_surface_lod_indices(0,w)])
	L.sort_custom(func(a,b): return a[0]<b[0])
	while L.size()>1 and L[1][0]<=fine: L.pop_front()
	# only the corners that are still used
	var to={}
	var use=PackedInt32Array()
	var out=[]
	for q in L:
		if out.size()>0 and (q[1].size()<36 or q[1].size()>out[-1][1].size()*.85): continue
		var J=PackedInt32Array()
		for i in q[1]:
			if not to.has(i):
				to[i]=use.size()
				use.append(i)
			J.append(to[i])
		out.append([q[0],J])
	var D=blank()
	for i in use:
		D.V.append(A.V[i])
		D.N.append(A.N[i])
		if A.C.size()>0:
			D.C.append(A.C[i])
			D.B.append_array(A.B.slice(i*8,i*8+8))
			D.E.append_array(A.E.slice(i*4,i*4+4))
	var o=[]
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX]=D.V
	o[Mesh.ARRAY_NORMAL]=D.N
	o[Mesh.ARRAY_INDEX]=out[0][1]
	if A.C.size()>0:
		o[Mesh.ARRAY_COLOR]=D.C
		o[Mesh.ARRAY_CUSTOM0]=D.B
		o[Mesh.ARRAY_CUSTOM1]=D.E
	var lods={}
	for q in out.slice(1): lods[q[0]*1.25]=q[1]
	n.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,o,[],lods,FMT if A.C.size()>0 else 0)
	n.surface_set_material(n.get_surface_count()-1,mt)
	var said=""
	for q in out: said+=" %d"%(q[1].size()/3)
	return said
