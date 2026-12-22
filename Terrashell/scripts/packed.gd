class_name Packed
extends RefCounted
# reads the squeezed models a build carries (made by _tools/slim.gd). running from source there are none, and the .res files are used instead
const DIR="res://packed/"
const TEX="res://tex/std/"
static var texs={}
static var shared=null
static func file(n): return DIR+n.replace("/","_")+".mz"
static func has(n): return FileAccess.file_exists(file(n))
static func open(n):
	var f=FileAccess.open(file(n),FileAccess.READ)
	var size=f.get_64()
	return bytes_to_var(f.get_buffer(f.get_length()-8).decompress(size,FileAccess.COMPRESSION_ZSTD))
static func picture(t): return ImageTexture.create_from_image(Image.create_from_data(t[0],t[1],t[2],t[3],t[4]))
static func mesh(n):
	var d=open(n)
	for t in d.t: texs[t]=picture(d.t[t])
	for i in d.s.size():
		if d.m[i]!=null: d.s[i].material=mat(d.m[i])
	var m=ArrayMesh.new()
	m.set("_surfaces",d.s)
	m.custom_aabb=d.c
	for k in d.k: m.set_meta(k,d.k[k])
	return m
static func mat(o):
	var q
	if o.has("sh"):
		q=ShaderMaterial.new()
		q.shader=load(o.sh)
		for k in o.p: q.set_shader_parameter(k,val(o.p[k]))
		return q
	q=ClassDB.instantiate(o.c)
	for k in o.p: q.set(k,val(o.p[k]))
	return q
static func val(v):
	if not (v is Dictionary and v.has("t")): return v
	if not v.t.begins_with(TEX): return load(v.t)
	var n=v.t.trim_prefix(TEX)
	if not texs.has(n):
		if shared==null: shared=open("shared")
		texs[n]=picture(shared[n])
		shared.erase(n)
	return texs[n]
