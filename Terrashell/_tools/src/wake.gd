class_name Wake
extends RefCounted
# the light ships leave behind them, so you can see at a glance who's moving, which way, and in what strength.
# every stretch of it is one instance of one mesh, written once as the ship goes by and left to fade (wake.gdshader)
var g
const CAP=3600
const LIFE=1.8
const WRAP=4.0
var n:MultiMeshInstance3D
var mm:MultiMesh
var mt:ShaderMaterial
var clock=0.0
var at=0            # the next one to write
var old=0           # the oldest still alight
var born=PackedFloat64Array()
var was={}          # ship -> where her engines were when last looked at, which way she was going, and when
var turn=0
var place=-1
func make():
	var V=PackedVector3Array()
	var I=PackedInt32Array()
	for k in 5:
		for x in [-1.0,0.0,1.0]: V.append(Vector3(x,k/4.0,0))
		if k==4: break
		for q in 2:
			var i=k*3+q
			I.append_array([i,i+1,i+3,i+1,i+4,i+3])
	var A=[]
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX]=V
	A[Mesh.ARRAY_INDEX]=I
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A)
	mt=ShaderMaterial.new()
	mt.shader=load("res://shaders/wake.gdshader")
	mt.render_priority=1
	mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=m
	mm.instance_count=CAP
	mm.custom_aabb=AABB(Vector3.ONE*-3000.0,Vector3.ONE*6000.0)
	n=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=mt
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin=16000.0
	g.glob.add_child(n)
	born.resize(CAP)
	clear()
func clear():
	was={}
	at=0
	old=0
	for i in CAP: gone(i)
func gone(i):
	mm.set_instance_transform(i,Transform3D(Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO),Vector3.ZERO))
	mm.set_instance_color(i,Color(0,0,0,0))
func tick(dt):
	if n==null: make()
	clock+=dt
	mt.set_shader_parameter("now",fmod(clock,WRAP))
	if place!=g.view:
		place=g.view
		clear()
	n.visible=g.cd<700.0*Data.SP or g.pilot!=null
	while old!=at and born[old]+LIFE<clock:
		gone(old)
		old=(old+1)%CAP
	if not n.visible or g.cur!=g.view: return
	# a third of them each time: nobody goes far enough in three pictures to need more
	turn=(turn+1)%3
	var L=g.ships
	var eye=g.cam.global_position
	for i in range(turn,L.size(),3):
		var s=L[i]
		if not is_instance_valid(s): continue
		if s==g.pilot or s.plumes.is_empty() or not s.is_visible_in_tree() or s.hush or eye.distance_squared_to(s.position)>810000.0:
			was.erase(s.get_instance_id())
			continue
		follow(s)
	if turn==0 and was.size()>L.size()+40:
		var on={}
		for s in L: if is_instance_valid(s): on[s.get_instance_id()]=1
		for k in was.keys(): if not on.has(k): was.erase(k)
func engines(s):
	# where the trail starts: from the outermost pair of a ship with several engines, and from the one of a ship with one
	var first=s.plumes[0]
	if s.get_meta("wk_",0)==first.get_instance_id(): return s.get_meta("wk")
	var P=s.plumes.filter(func(p): return is_instance_valid(p))
	P.sort_custom(func(a,b): return a.position.x<b.position.x)
	var E=[P[0]] if P.size()<2 or P[-1].position.x-P[0].position.x<.05 else [P[0],P[-1]]
	var o={p=E.map(func(p): return p.position),w=E[0].scale.x*1.25*s.mi.scale.x*.9,c=first.material_override.get_shader_parameter("col") if first.material_override is ShaderMaterial else Vector3(.3,.6,1)}
	s.set_meta("wk",o)
	s.set_meta("wk_",first.get_instance_id())
	return o
func follow(s):
	var k=s.get_instance_id()
	var e=engines(s)
	var M=s.mi.global_transform
	var P=[]
	for p in e.p: P.append(M*p)
	var q=was.get(k)
	var v=s.vel
	var go=v.normalized() if v.length()>.05 else Vector3.ZERO
	if q==null or q.p.size()!=P.size():
		was[k]={p=P,d=go,t=clock,i=[]}
		return
	var far=P[0].distance_to(q.p[0])
	var L=s.size()
	if far>60.0+L*3.0 or clock-q.t>1.2:
		# through a gate, or she'd stopped
		was[k]={p=P,d=go,t=clock,i=[]}
		return
	if far<.05: return
	var on=clampf(far/maxf(.01,clock-q.t)/7.0,0.0,1.0)
	if on>.04:
		# the newest stretch is drawn out behind her as she goes, and left when it's long enough
		if q.i.is_empty(): for j in P.size(): q.i.append(take())
		for j in P.size():
			var D=P[j]-q.p[j]
			var chord=D.normalized()
			var a=(q.d if q.d!=Vector3.ZERO and q.d.dot(chord)>.3 else chord)*far
			var b=(go if go!=Vector3.ZERO and go.dot(chord)>.3 else chord)*far
			var i=int(q.i[j])
			mm.set_instance_transform(i,Transform3D(Basis(D,a,b),q.p[j]))
			mm.set_instance_color(i,Color(e.c.x,e.c.y,e.c.z,(.30+.45*on)*sqrt(on)))
			mm.set_instance_custom_data(i,Color(fmod(q.t,WRAP),fmod(clock,WRAP),e.w,LIFE))
			born[i]=clock
	if far>=maxf(.5,L*.16) or clock-q.t>=.16 and far>=.15: was[k]={p=P,d=go,t=clock,i=[]}
func take():
	var i=at
	born[i]=clock
	at=(at+1)%CAP
	if at==old: old=(old+1)%CAP
	return i
