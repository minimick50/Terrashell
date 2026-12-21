class_name Fauna
extends RefCounted
# drifters: harmless herds that cross an area and lift everyone's spirits
var g
var pod=[]
var t=50.0
var dir=Vector3.ZERO
var met=false
var passed={}
func clear():
	for q in pod:
		q.n.queue_free()
	pod=[]
	met=false
	passed={}
	t=randf_range(260,480)
func centre():
	return pod.reduce(func(a,q): return a+q.n.position,Vector3.ZERO)/max(1,pod.size())
func busy():
	var q=g.jb.job()
	return q!=null and q[2].has("drift")
func spawn():
	# two or three, passing well to one side. they are scenery, not traffic
	var a=randf()*TAU
	var from=Vector3(cos(a),0,sin(a))*340.0*Data.SP
	from.y=randf_range(20,60)*Data.SP
	var side=Vector3(-sin(a),0,cos(a))*randf_range(85,130)*Data.SP*(1 if randf()<.5 else -1)
	dir=(side+Vector3(0,randf_range(30,55),0)-from)
	dir=dir.normalized()
	met=false
	passed={}
	var n=2+randi()%2
	for i in n:
		var m=MeshInstance3D.new()
		m.mesh=City.mesh("jelly_0")
		var mt=City.city_mat()
		mt.set_shader_parameter("tscale",.2)
		mt.set_shader_parameter("gain",.75)
		m.material_override=mt
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var s=randf_range(.22,.34) if i else .42
		m.scale=Vector3.ONE*s
		m.position=from+Vector3(randf_range(-16,16),randf_range(-6,6),randf_range(-16,16))*(1.0 if i else 0.0)
		g.net.add_child(m)
		pod.append({n=m,s=s,p=randf()*TAU,mt=mt,v=dir})
	g.quiet("Drifters, passing at a distance.","8fe0d4")
	if busy():
		g.notify("Drifters are passing. Fly out and keep them company.","8fe0d4")
func tick(dt):
	if pod.is_empty():
		t-=dt*(3.0 if busy() else 1.0)
		if t<=0:
			t=randf_range(520,900)
			spawn()
		return
	for q in pod:
		# steer round every bubble and wormhole long before reaching it
		var w=dir
		for c in g.cities:
			var o=q.n.position-c.position
			var m=c.radius()+30.0*Data.SP
			var L=o.length()
			if L<m and L>.1:
				w+=o/L*(1.0-L/m)*4.0
		for c in g.portals:
			var o=q.n.position-c.pos
			var L=o.length()
			if L<48.0*Data.SP and L>.1:
				w+=o/L*(1.0-L/(48.0*Data.SP))*4.0
		q.v=q.v.lerp(w.normalized(),min(1.0,dt*.9)).normalized()
		q.p+=dt*1.2
		var u=fmod(q.p,TAU)/TAU
		var k=exp(-u*4.0)
		q.n.position+=q.v*(1.4+5.0*k)*Data.SPV*dt
		q.n.scale=Vector3(1.0+.10*sin(u*TAU),1.0-.12*sin(u*TAU),1.0+.10*sin(u*TAU))*q.s
		q.mt.set_shader_parameter("glow",.35+.7*k)
		var up=(q.v*.8+Vector3.UP*.7).normalized()
		q.n.quaternion=q.n.quaternion.slerp(Quaternion(Vector3.UP,up),min(1.0,dt))
	var c=centre()
	for b in g.mine():
		if not passed.has(b.id) and b.position.distance_to(c)<90*Data.SP:
			passed[b.id]=1
			b.mood=min(100.0,b.mood+2)
	if c.length()>370*Data.SP and c.dot(dir)>0:
		clear()
		t=randf_range(520,900)
func near():
	return not met and pod.size()>0 and g.pilot!=null and is_instance_valid(g.pilot) and pod.any(func(q): return q.n.position.distance_to(g.pilot.position)<40)
func greet():
	met=true
	g.jb.c.drift+=1
	var rp=int(18*Data.PAY[g.tier_()]*(1.0+g.total_bubbles()/15.0))
	g.res.rp+=rp
	g.play("research")
	for b in g.mine():
		b.mood=min(100.0,b.mood+4)
	g.notify("You matched their pace for a while. Every window in the network was watching. +%d research."%rp,"8fe0d4")

