extends SceneTree
# slim.gd: squeezes the models and their textures for a build. Godot compresses a .res in 4 KB slices; whole files come out at about half the size.
# the .res files stay the originals. usage: godot --headless --path . -s _tools/slim.gd -- OUTDIR [plain] [part=0/4]      (pack.sh does this for you)
# scripts/packed.gd reads them back. "plain" packs them untouched, to compare. if a shader ever needs TANGENT, stop dropping it here
var strip=true
var tot=[0,0]
var part=0
var parts=1
const TEX="res://tex/std/"
var uses={}
func pixels(q):
	var g=load(q).get_image()
	tot[0]+=FileAccess.get_file_as_bytes(q).size()
	return [g.get_width(),g.get_height(),g.has_mipmaps(),g.get_format(),g.get_data()]
func _init():
	var a=Array(OS.get_cmdline_user_args())
	var out=str(a[0])
	strip=not a.has("plain")
	for q in a:
		if q.begins_with("part="):
			part=int(q.get_slice("=",1).get_slice("/",0))
			parts=int(q.get_slice("/",1))
	var only=a.filter(func(x): return x.ends_with(".res"))
	DirAccess.make_dir_recursive_absolute(out)
	var L=[]
	for d in ["meshes/","meshes/x_std/"]:
		for f in DirAccess.get_files_at("res://"+d):
			if f.ends_with(".res"): L.append(d+f)
	for p in L:
		for t in ResourceLoader.get_dependencies("res://"+p):
			var q=t.get_slice("::",2) if t.contains("::") else t
			if q.begins_with(TEX): uses[q]=uses.get(q,0)+1
	for i in L.size(): if i%parts==part and (only.is_empty() or only.has(L[i])): mesh(L[i],out)
	var both={}
	if part==0: for q in uses: if uses[q]>1: both[q.trim_prefix(TEX)]=pixels(q)
	if part==0: put(out.path_join("shared.mz"),both,0)
	print("SLIM models %.1f -> %.1f MB"%[tot[0]/1e6,tot[1]/1e6])
	quit()
func put(p,v,was):
	var raw=var_to_bytes(v)
	var z=raw.compress(FileAccess.COMPRESSION_ZSTD)
	var f=FileAccess.open(p,FileAccess.WRITE)
	f.store_64(raw.size())
	f.store_buffer(z)
	f.close()
	tot[0]+=was
	tot[1]+=z.size()+8
func plain_mat(q):
	if q is ShaderMaterial:
		var o={sh=q.shader.resource_path,p={}}
		for u in q.shader.get_shader_uniform_list():
			var v=q.get_shader_parameter(u.name)
			if v==null: continue
			o.p[u.name]={t=v.resource_path} if v is Resource else v
		return o
	var o={c=q.get_class(),p={}}
	for u in q.get_property_list():
		if not u.usage&PROPERTY_USAGE_STORAGE or u.name in ["script","resource_local_to_scene","resource_name"]: continue
		var v=q.get(u.name)
		if v==ClassDB.class_get_property_default_value(q.get_class(),u.name): continue
		if v is Resource: assert(v.resource_path.begins_with("res://tex/"))
		o.p[u.name]={t=v.resource_path} if v is Resource else v
	return o
func bare(m,s):
	# the same surface to the last digit, only without its tangents, which no shader here reads
	var S=m.get("_surfaces")[s].duplicate()
	var fm=int(S.format)
	var n=int(S.vertex_count)
	assert(fm&7==7 and not fm&Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	var b:PackedByteArray=S.vertex_data
	assert(b.size()==n*20)
	var o=b.slice(0,n*12)
	var nr=PackedByteArray()
	nr.resize(n*4)
	for i in n:
		var a=n*12+i*8
		nr.encode_u16(i*4,b.decode_u16(a))
		nr.encode_u16(i*4+2,b.decode_u16(a+2))
	o.append_array(nr)
	S.vertex_data=o
	S.format=fm&~Mesh.ARRAY_FORMAT_TANGENT
	return S
func mesh(p,out):
	var m=load("res://"+p)
	var o={s=[],m=[],k={},c=m.custom_aabb,t={}}
	var S=m.get("_surfaces")
	for s in S.size():
		var d=bare(m,s) if strip else S[s].duplicate()
		var q=m.surface_get_material(s)
		d.erase("material")
		o.s.append(d)
		o.m.append(plain_mat(q) if q!=null else null)
	for k in m.get_meta_list(): o.k[k]=m.get_meta(k)
	for t in ResourceLoader.get_dependencies("res://"+p):
		var q=t.get_slice("::",2) if t.contains("::") else t
		if q.begins_with(TEX) and uses[q]==1: o.t[q.trim_prefix(TEX)]=pixels(q)
	put(out.path_join(p.trim_prefix("meshes/").trim_suffix(".res").replace("/","_")+".mz"),o,FileAccess.get_file_as_bytes("res://"+p).size())
