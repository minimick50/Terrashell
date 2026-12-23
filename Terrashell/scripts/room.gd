class_name Room
extends Node3D
# inside one of a city's buildings. it opens like a scene in a film: the camera drifts through, people get on with their work,
# and the building's name comes up. drag to look round yourself; Esc or the button leaves
const AT_=Vector3(0,-48000,0)
var g
var on=false
var city=null
var kind=""
var hall=null
var mat
var folk=[]
var extra=[]
var cam_pts=[]
var walk=[]
var t=0.0
var free=false
var yaw=0.0
var pitch=.25
var dist=14.0
var foc=Vector3.ZERO
var drag=false
var moved=0.0
var fade=0.0
var mesh_name=""
var crowd=[]
func open(c,id):
	if c==null or not is_instance_valid(c):
		return
	if g.bay.on:
		g.bay.close()
	if g.pilot:
		g.leave_pilot()
	city=c
	kind=id
	g.stats_.room_seen=1
	build(Builds.T[id].room)
	on=true
	visible=true
	t=0.0
	free=false
	fade=1.0
	g.cosmos.visible=false
	g.glob.visible=false
	for i in g.wd.W:
		g.wd.W[i].net.visible=false
	# indoors the lamps are close: less bloom, or anyone near the camera turns into a lightbulb
	g.env.glow_hdr_threshold=1.7
	g.env.glow_intensity=.3
	g.hud.show_panel("")
	g.hud.refresh()
	g.play("build")
func close():
	if not on:
		return
	on=false
	visible=false
	g.env.glow_hdr_threshold=1.0
	g.env.glow_intensity=.5
	g.cosmos.visible=true
	g.glob.visible=true
	g.wd.nets()
	g.cam.fov=38.0
	g.hud.refresh()
func build(rn):
	var mn="room_%s_0"%rn
	if not City.has_mesh(mn):
		mn="hall_0"
	position=AT_
	if mn!=mesh_name:
		mesh_name=mn
		if hall!=null:
			hall.queue_free()
		for f in folk:
			f.n.queue_free()
		for e in extra:
			if is_instance_valid(e.n):
				e.n.queue_free()
		for q in crowd:
			q.n.queue_free()
		folk=[]
		extra=[]
		crowd=[]
		hall=MeshInstance3D.new()
		hall.mesh=City.mesh(mn)
		mat=City.city_mat()
		mat.set_shader_parameter("tscale",.16)
		mat.set_shader_parameter("gain",1.25)
		hall.material_override=mat
		add_child(hall)
		cam_pts=[]
		walk=[]
		var info=hall.mesh.get_meta("info") if hall.mesh.has_meta("info") else {}
		for e in info.get("paths",[]):
			if e.name=="cam":
				for p in e.pts:
					cam_pts.append(Vector3(p[0],p[1],p[2]))
			if e.name=="walk":
				for p in e.pts:
					walk.append(Vector3(p[0],p[1],p[2]))
			if e.name=="glow":
				for p in e.pts:
					glow_at(Vector3(p[0],p[1],p[2]))
		if walk.is_empty():
			for i in 30:
				walk.append(Vector3(randf_range(-12,12),.02,randf_range(-30,30)))
		if cam_pts.size()<4:
			cam_pts=[Vector3(10,5,26),Vector3(0,2,0),Vector3(-8,3,8),Vector3(0,2,-10),Vector3(6,7,-20),Vector3(0,1,0)]
		var n_=clampi(walk.size()/2,6,16) if mn!="room_theatre_0" else 5
		for i in n_:
			var n=somebody((i*5+3)%11+1)
			var wi=(i*walk.size())/n_
			n.position=walk[wi]
			folk.append({n=n,i=wi,d=1 if i%2 else -1,b=walk[(wi+1)%walk.size()],w=randf()*5.0})
		sit_down(mn)
	# the turrets share one room: the light changes with the gun
	var G=Builds.T[kind].get("gun","")
	var c=Builds.GUN[G][4] if G!="" and G!="battery" else Color(1,.75,.4)
	mat.set_shader_parameter("emit_tint",Vector3(c.r,c.g,c.b)*1.3 if G!="" and G!="battery" else Vector3.ONE)
	for e in extra:
		e.m.set_shader_parameter("col",Vector3(c.r,c.g,c.b)*.4)
	foc=Vector3.ZERO
func somebody(k):
	var n=MeshInstance3D.new()
	n.mesh=City.mesh("person%d_0"%k if City.has_mesh("person%d_0"%k) else "person1_0")
	City.skin(n,City.mvm(2))
	n.scale=Vector3.ONE*(1.75/maxf(.01,n.mesh.get_aabb().size.y))
	add_child(n)
	if City.std(n.mesh):
		n.set_instance_shader_parameter("gain",.5)
		n.set_instance_shader_parameter("glow",.12)
	return n
# ---- people sitting down
const HIP=.355
const KNEE=.185
static var sat={}
static func seated(k):
	# the standing model, bent at the hip and again at the knee. y=0 is the seat, and they face +z like everybody else
	if sat.has(k):
		return sat[k]
	var m=City.mesh("person%d_0"%k)
	# the leg as a curve: a turn forward at the hip, along the seat, and a turn down at the knee
	var steps=60
	var P=[]
	var A=[]
	var c=Vector2(0,0)
	for i in steps+1:
		var s=HIP*i/steps
		var a=(smoothstep(0.0,.07,s)-smoothstep(HIP-KNEE-.045,HIP-KNEE+.045,s))*PI*.5
		P.append(c)
		A.append(a)
		c+=Vector2(sin(a),-cos(a))*HIP/steps
	var o=ArrayMesh.new()
	for q in m.get_surface_count():
		var arr=m.surface_get_arrays(q)
		var V:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
		var N=arr[Mesh.ARRAY_NORMAL]
		for i in V.size():
			var v=V[i]
			if v.y>=HIP or absf(v.x)>.145 and v.y>KNEE*.8:
				continue
			var u=clampi(int((HIP-v.y)/HIP*steps),0,steps)
			var a=A[u]
			V[i]=Vector3(v.x,HIP+P[u].y+v.z*sin(a),P[u].x+v.z*cos(a))
			if N!=null:
				var w=N[i]
				N[i]=Vector3(w.x,w.y*cos(a)+w.z*sin(a),-w.y*sin(a)+w.z*cos(a))
		for i in V.size():
			V[i].y-=HIP-.05
		arr[Mesh.ARRAY_VERTEX]=V
		if N!=null:
			arr[Mesh.ARRAY_NORMAL]=N
		# the extra numbers each point carries have to be handed on in the form they came in
		o.add_surface_from_arrays(m.surface_get_primitive_type(q),arr,[],{},m.surface_get_format(q)&(0xFFF<<Mesh.ARRAY_FORMAT_CUSTOM_BASE))
		o.surface_set_material(q,m.surface_get_material(q))
	sat[k]=o
	return o
func gather(L,kinds,sit=true):
	# L is where each of them is: [place, which way they face]
	var by={}
	for i in L.size():
		var k=kinds[(i+(i/kinds.size())*2)%kinds.size()]
		if not by.has(k):
			by[k]=[]
		by[k].append(L[i])
	for k in by:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=seated(k) if sit else City.mesh("person%d_0"%k)
		mm.instance_count=by[k].size()
		var n=MultiMeshInstance3D.new()
		n.multimesh=mm
		n.set_instance_shader_parameter("gain",.5)
		n.set_instance_shader_parameter("glow",.12)
		add_child(n)
		var q={n=n,mm=mm,at=by[k],sit=sit,z=1.75/maxf(.01,City.mesh("person%d_0"%k).get_aabb().size.y)}
		crowd.append(q)
		sway(q)
func sway(q):
	for i in q.at.size():
		var a=q.at[i]
		var ph=a[0].x*3.1+a[0].z*1.7
		var b=Basis(Vector3.UP,a[1]+sin(t*.23+ph)*(.16 if q.sit else .5))*Basis(Vector3.BACK,sin(t*.7+ph*2.0)*.03)*Basis(Vector3.RIGHT,sin(t*.31+ph)*.03)
		q.mm.set_instance_transform(i,Transform3D(b.scaled(Vector3.ONE*q.z),a[0]+Vector3(0,0.0 if q.sit else sin(t*.9+ph)*.05,0)))
func sit_down(mn):
	var r=RandomNumberGenerator.new()
	r.seed=hash(mn)
	var L=[]
	match mn:
		"room_theatre_0":
			# most of the house is in tonight, with a few in the boxes, and there's a play on
			for i in 7:
				for s in [-1,1]:
					for j in 7:
						if r.randf()<.74:
							L.append([Vector3(s*(1.75+j*1.02),maxf(0.0,(i-1)*.16)+.58,-4.12+i*2.05),PI])
			for i in 3:
				for s in [-1,1]:
					for e in [-.6,.7]:
						if r.randf()<.7:
							L.append([Vector3(s*10.85,4.25,-2.4+i*4.9+e),PI+s*.35])
			gather(L,[1,3,5,7,9,11,4,2,8,10,6])
			for i in 5:
				var n=somebody([2,10,6,4,9][i])
				var W_=[]
				for j in 6:
					W_.append(Vector3(r.randf_range(-6.4,6.4),1.36,r.randf_range(-11.2,-8.9)))
				n.position=W_[0]
				folk.append({n=n,i=0,d=1,b=W_[1],w=randf()*3.0,wk=W_})
		"room_market_0":
			# round the rim of the fountain, and three deep at the better stalls
			for i in 11:
				var a_=i*TAU/11.0+.2
				if r.randf()<.8:
					L.append([Vector3(sin(a_)*2.82,.6,cos(a_)*2.82),a_])
			gather(L,[7,1,11,3,9,5])
			L=[]
			for i in 5:
				for s in [-1,1]:
					for j in 3:
						if r.randf()<.62:
							L.append([Vector3(s*(4.75-.55*(j%2)),.02,-11.9+i*5.0+j*.85),s*PI*.5+r.randf_range(-.4,.4)])
			gather(L,[8,2,6,4,10,5,3],false)
		"room_chapel_0":
			for i in 7:
				for s in [-1,1]:
					for j in 5:
						if r.randf()<.42:
							L.append([Vector3(s*4.4-2.0+j*1.0,.45,-5.0+i*2.6),PI])
			gather(L,[1,3,7,9,11,4])
		"room_bathhouse_0":
			# in up to the chest, on the benches, and one to a tub
			for i in 40:
				var p=Vector3(r.randf_range(-2.8,2.8),-.62,r.randf_range(-9.0,5.4))
				if L.size()<11 and not L.any(func(q): return q[0].distance_to(p)<1.5):
					L.append([p,r.randf()*TAU])
			for i in 4:
				if i!=2:
					L.append([Vector3(8.5,-.36,-9.5+i*5.4),-PI*.5])
			gather(L,[3,9,11,1,4],false)
			L=[]
			for i in 4:
				for e in [-1.0,.1,1.1]:
					if r.randf()<.6:
						L.append([Vector3(-8.85,.55,-9.5+i*5.4+e),PI*.5])
			gather(L,[1,7,3,9])
func on_track(u):
	# the camera stays where the scene opens and sways a little, looking from one thing to the next. walking it through put it inside the furniture
	var n=cam_pts.size()/2
	var i=mini(int(u),n-2)
	var f=u-i
	return [cam_pts[0]+Vector3(sin(t*.11)*.9,sin(t*.07)*.35,cos(t*.09)*.5-.5),cam_pts[i*2+1].lerp(cam_pts[i*2+3],f)]
func glow_at(p):
	var m=ShaderMaterial.new()
	m.shader=load("res://shaders/sprite.gdshader")
	m.set_shader_parameter("col",Vector3(1.0,.75,.4)*.4)
	m.set_shader_parameter("core",.03)
	var q=QuadMesh.new()
	q.size=Vector2(2,2)
	var n=MeshInstance3D.new()
	n.mesh=q
	n.material_override=m
	n.position=p
	n.scale=Vector3.ONE*.4
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	extra.append({n=n,m=m,p=p,ph=randf()*6.0})
func tick(dt):
	if not on:
		return
	if city==null or not is_instance_valid(city):
		return close()
	t+=dt
	fade=maxf(0.0,fade-dt*.6)
	var cpos
	var look
	if not free:
		# a slow drift from one keyframe to the next, eased, looping
		# along the chain of keyframes and back again, eased at each one
		var n=cam_pts.size()/2
		var T_=11.0
		var m=maxi(1,2*(n-1))
		var u=fmod(t/T_,float(m))
		var i=int(u)
		var f=u-i
		f=f*f*(3.0-2.0*f)
		var i0=i if i<n-1 else m-i
		var i1=i+1 if i<n-1 else m-i-1
		var tk_=on_track(lerpf(i0,i1,f))
		cpos=tk_[0]
		look=tk_[1]
		var d=cpos-look
		dist=d.length()
		yaw=atan2(d.x,d.z)
		pitch=asin(clampf(d.y/maxf(.01,dist),-1,1))
		foc=look
	else:
		var d=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
		cpos=foc+d*dist
		look=foc
	g.cam.h_offset=0.0
	g.cam.v_offset=0.0
	g.cam.fov=46.0
	g.cam.position=AT_+cpos
	g.cam.look_at(AT_+look)
	for f in folk:
		f.w-=dt
		if f.w>0:
			continue
		var to=f.b-f.n.position
		to.y=0.0
		if to.length()<.3:
			# on to the next point along the aisle; now and then turn round
			f.w=randf_range(.5,6.0) if randf()<.5 else 0.0
			if randf()<.15:
				f.d=-f.d
			var w_=f.get("wk",walk)
			f.i=posmod(f.i+f.d,w_.size())
			f.b=w_[f.i]
			continue
		f.n.position+=to.normalized()*dt*1.3
		f.n.rotation.y=lerp_angle(f.n.rotation.y,atan2(to.x,to.z),minf(1.0,dt*5.0))
	for q in crowd:
		sway(q)
	for e in extra:
		e.m.set_shader_parameter("fade",.35+.2*sin(t*2.2+e.ph)+.1*sin(t*7.1+e.ph*2.0))
func input(e):
	if e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if e.pressed:
					free=true
					dist=maxf(3.0,dist*.88)
			MOUSE_BUTTON_WHEEL_DOWN:
				if e.pressed:
					free=true
					dist=minf(30.0,dist*1.13)
			MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE:
				drag=e.pressed
				if e.pressed:
					moved=0.0
	if e is InputEventMouseMotion and drag:
		moved+=e.relative.length()
		if moved>=7.0:
			free=true
			yaw-=e.relative.x*.006
			pitch=clampf(pitch+e.relative.y*.005,-.3,1.2)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:
				close()
			KEY_SPACE:
				free=false
				t=0.0
			KEY_D,KEY_RIGHT,KEY_TAB:
				step(1)
			KEY_A,KEY_LEFT:
				step(-1)
func step(d):
	# the next building in the same city
	var L=city.blds
	if L.size()<2:
		return
	open(city,L[posmod(L.find(kind)+d,L.size())])
func draw(c,F,FB):
	# letterbox bars and a title card, like the start of a scene
	var vs=c.size
	var bar=vs.y*.085
	c.draw_rect(Rect2(0,0,vs.x,bar),Color(0,0,0,.92))
	c.draw_rect(Rect2(0,vs.y-bar,vs.x,bar),Color(0,0,0,.92))
	if fade>0.0:
		c.draw_rect(Rect2(Vector2.ZERO,vs),Color(0,0,0,fade))
	var B=Builds.T[kind]
	var a=clampf(t*.8,0.0,1.0)*(1.0 if t<9.0 else clampf(1.0-(t-9.0)*.5,.35,1.0))
	c.txt(Vector2(70,bar+70),B.name,Color(Color("d9a25c"),a),44,false,FB)
	c.txt(Vector2(72,bar+104),"%s, %s"%[city.title,Data.AREAS[g.wd.area_of(city)].name],Color(Color("ece3d4"),a*.9),20,false)
	c.txt(Vector2(72,bar+134),B.d,Color(Color("9a9288"),a*.9),17,false)
	c.txt(Vector2(72,bar+160),g.bl.text(kind),Color(Color("8fc8e8"),a*.9),16,false)
	c.txt(Vector2(vs.x/2,vs.y-bar*.42),"Drag to look round    wheel closer    Space lets the camera drift again    A and D the other buildings here    Esc leave",Color("9a9288"),16)

