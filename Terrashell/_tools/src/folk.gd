class_name Folk
extends RefCounted
# the people. 30 of them, made by _tools/people from Microsoft's Rocketbox library (MIT, see tex/people/LICENSE.txt), with their clothes dyed for this world.
# one shader moves everybody from two tables of motion capture. what somebody is doing is a number from MOVES
const N=30
const MOVES=["walk","stroll","stand","look","wait","talk","chat","listen","sit","sitlook","sitease","sitface","sitclap","sitlaugh","present","dance","think","note","clap","laugh","sitbow"]
# who suits what
const WORK=[1,2,3,4,5,6,7,14,15,21,23]
const TOWN=[5,7,9,10,11,12,14,15,16,17,18,19,20,21,22,23,24,26]
const LEARNED=[10,11,12,16,19,22,24,25,26]
const COOK=[13]
const WARDEN=[8,9]
const SWIM=[27,28,29,30]
const SIZE=1.75/.81          # from the size of a figure on the street to a life-sized one
const STRIDE=[1.16,.97]      # how fast they walk, so that feet stay where they're put: women, men
# what cloth comes in, for the copies
const CLOTH=["8b4a27","5d5a37","a87732","2f3c4c","6a4327","a58a62","d0bf98","4a3728","3f5049","7a3529","4c565a","55323a","4b5538","8a6b52","6e2f2a","3f5a5e","b08a55","39424a"]
const DIR="res://tex/people/"
static var tables={}
static var mats={}          # number -> its materials
static var small={}
static var large={}
static var waiting={}       # large pictures being read on other cores
static func is_one(n): return n.begins_with("person")
static func at(what): return float(MOVES.find(what))
static func sits(i): return i>=0 and i<MOVES.size() and MOVES[i].begins_with("sit")
static func table(g):
	if not tables.has(g): tables[g]=load(DIR+"moves_%s.res"%g)
	return tables[g]
static func read(path):
	# straight from the file: smaller than anything the engine would make of it
	var im=Image.new()
	im.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))
	im.generate_mipmaps()
	return im
static func dress(m):
	# a model fresh from its file gets its picture and its movements
	var k=int(m.get_meta("person"))
	if mats.has(k): return m
	var t=table("m" if m.get_meta("man") else "f")
	small[k]=ImageTexture.create_from_image(read(DIR+"lo/p%d.webp"%k))
	mats[k]=[]
	for i in m.get_surface_count():
		var q=m.surface_get_material(i)
		q.set_shader_parameter("moves",t)
		q.set_shader_parameter("clips",t.get_meta("clips"))
		q.set_shader_parameter("pic",small[k])
		mats[k].append(q)
	return m
static func close_up(L):
	# somebody is going to be looked at: the large pictures, read on other cores. they're swapped in as they arrive
	for k in L:
		City.mesh("person%d_0"%k)
		if large.has(k) or waiting.has(k): continue
		var box=[null]
		waiting[k]=[WorkerThreadPool.add_task(func(): box[0]=read(DIR+"hi/p%d.webp"%k)),box]
static func arrive(all_=false):
	for k in waiting.keys():
		var q=waiting[k]
		if not all_ and not WorkerThreadPool.is_task_completed(q[0]): continue
		WorkerThreadPool.wait_for_task_completion(q[0])
		waiting.erase(k)
		large[k]=ImageTexture.create_from_image(q[1][0])
		for m in mats[k]: m.set_shader_parameter("pic",large[k])
static func far_off():
	# nobody is close any more: give the large pictures back
	arrive(true)
	for k in large: for m in mats[k]: m.set_shader_parameter("pic",small[k])
	large={}
const DAY={key_dir=Vector3(-.45,.72,.53),key_col=Vector3(1.02,.88,.70),sky=Vector3(.44,.43,.44),ground=Vector3(.21,.175,.145),lamp1=Vector4.ZERO,lamp1c=Vector3.ZERO,lamp2=Vector4.ZERO,lamp2c=Vector3.ZERO}
static func light(mood={}):
	# everybody shares one place at a time, so they share its light
	for k in mats: for m in mats[k]: for p in DAY: m.set_shader_parameter(p,mood.get(p,DAY[p]))
static func cloth(r): var c=Color(CLOTH[r.randi()%CLOTH.size()]); c.a=.92; return c
static func pick(r): return (TOWN+WORK)[r.randi()%(TOWN.size()+WORK.size())]
static func body(k):
	# one of them, life-sized, for a room
	var n=MeshInstance3D.new()
	n.mesh=City.mesh("person%d_0"%k)
	n.scale=Vector3.ONE*SIZE
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
static var blob=null
static func shadow():
	# the dark under somebody's feet
	if blob==null:
		var g=GradientTexture2D.new()
		g.fill=GradientTexture2D.FILL_RADIAL
		g.fill_from=Vector2(.5,.5)
		g.fill_to=Vector2(1,.5)
		g.width=64
		g.height=64
		var q=Gradient.new()
		q.set_color(0,Color(0,0,0,.62))
		q.set_color(1,Color(0,0,0,0))
		q.add_point(.45,Color(0,0,0,.34))
		g.gradient=q
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture=g
		blob=PlaneMesh.new()
		blob.size=Vector2(.44,.36)
		blob.material=m
	var n=MeshInstance3D.new()
	n.mesh=blob
	n.position.y=.006
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
static func now(f,what):
	# f is somebody: {n, a doing, b about to, z how far between, o out of step with everybody else by}
	if int(f.b)==int(at(what)): return
	if f.z>=.5: f.a=f.b
	f.b=at(what)
	f.z=0.0
static func shift(f,dt):
	if f.z>=1.0: return
	f.z=minf(1.0,f.z+dt*2.8)
	f.n.set_instance_shader_parameter("act",Vector4(f.a,f.b,f.z*f.z*(3.0-2.0*f.z),f.o))
static func one(n,what):
	var f={n=n,a=at(what),b=at(what),z=.99,o=randf()*40.0}
	shift(f,1.0)
	return f
static func act(n,what,r):
	# one person on their own, doing something
	n.set_instance_shader_parameter("act",Vector4(at(what),at(what),0.0,r.randf()*40.0))
