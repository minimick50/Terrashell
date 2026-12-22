class_name Neigh
extends RefCounted
# the two neighbours. each has a story in three parts that opens as they come to trust you, and ends with something of theirs standing in your own sky
const NEED=[35.0,55.0,72.0]
const MODEL=["y_exchange","y_orchard"]
const TOP=[14.0,13.0]
var g
var q=[]
var nodes=[]
var ct=0.0
func reset():
	q=[]
	for i in 2:
		q.append({s=0,w="wait",b=0,nt=1000.0+i*260.0,gift=-1})
	clear()
	ct=0.0
func dump():
	return q
func undump(d):
	reset()
	if not d is Array:
		return
	for i in mini(2,d.size()):
		for k in d[i]:
			q[i][k]=d[i][k]
		for k in ["s","b","gift"]:
			q[i][k]=int(q[i][k])
		# a letter left unopened when the game was saved comes again
		if q[i].w=="card" and not g.bd.has("near_%d"%i):
			q[i].w="wait"
func ended(i):
	return q.size()>i and q[i].w=="end"
func told():
	return int(ended(0))+int(ended(1))
func gifts():
	var o={}
	for i in 2:
		if not ended(i):
			continue
		var x=Stories.NEAR[i].ch[-1].o[q[i].gift].gift
		for f in x:
			o[f]=o.get(f,0.0)+x[f]
	return o
func task(i):
	if q[i].w!="task":
		return null
	var t=Stories.NEAR[i].ch[q[i].s].task
	return {d=t.d,n=mini(t.n,int(g.sg.tally(t.k)-q[i].b)),of=t.n}
func line(i):
	var S=Stories.NEAR[i]
	if ended(i):
		return "%s stands in your sky. Kept for good: %s."%[S.built,g.gr.fx_text(S.ch[-1].o[q[i].gift].gift)]
	var t=task(i)
	if t!=null:
		return "%s, part %d of 3. %s %d of %d."%[S.n,q[i].s+1,t.d,t.n,t.of]
	if q[i].w=="card":
		return "%s, part %d of 3. They've sent somebody. See Missions."%[S.n,q[i].s+1]
	var nd=NEED[q[i].s]
	return "%s, part %d of 3. %s"%[S.n,q[i].s+1,"They'll be in touch." if g.factions[i].rel>=nd else "They'd have to like you a bit more first (%d)."%nd]
func seed_(i):
	return Stories.NEAR[i].after if ended(i) else g.factions[i].seed
func card(i):
	var Q=q[i]
	var C=Stories.NEAR[i].ch[Q.s]
	var o=[]
	for j in C.o.size():
		var x=C.o[j].duplicate(true)
		if not x.has("fx"):
			x.fx={}
		if x.has("gift"):
			x.l+="  (%s, for good)"%g.gr.fx_text(x.gift)
		x.erase("gift")
		x.near=[i,Q.s,j]
		o.append(x)
	var e=g.scaled({id="near_%d"%i,h=C.h,t=C.t,o=o,nm=Stories.NEAR[i].who})
	Q.w="card"
	g.bd.add("crew",e,g.seat(),1200.0)
	g.quiet("Somebody has come from the %s. See Missions."%g.factions[i].name,"f2c46d",true)
	g.hud.toast("Somebody has come from the %s."%g.factions[i].name,"f2c46d")
	g.play("event")
func choose(a):
	var i=int(a[0])
	var Q=q[i]
	if Q.s!=int(a[1]):
		return
	var C=Stories.NEAR[i].ch[Q.s]
	g.factions[i].rel=minf(100.0,g.factions[i].rel+8.0)
	if C.has("task"):
		Q.w="task"
		Q.b=g.sg.tally(C.task.k)
		g.quiet("%s: %s"%[g.factions[i].name,C.task.d],"9fd8ff",true)
	else:
		Q.w="end"
		Q.gift=int(a[2])
		g.gr.changed()
		clear()
		g.hud.big(Stories.NEAR[i].built)
		g.notify("%s opens over Emberhold. It's yours to keep."%Stories.NEAR[i].built,"f2c46d")
		g.play("victory")
func tick(dt):
	ct-=dt
	if ct>0.0:
		return
	ct=1.0
	put()
	for i in 2:
		var Q=q[i]
		if Q.w=="task":
			var t=task(i)
			if t.n>=t.of:
				Q.s+=1
				Q.w="wait"
				Q.nt=g.T+80.0
				g.factions[i].rel=minf(100.0,g.factions[i].rel+6.0)
				g.quiet("The %s have heard what you did."%g.factions[i].name,"f2c46d")
		elif Q.w=="card" and not g.bd.has("near_%d"%i):
			Q.w="wait"
			Q.nt=g.T+300.0
		elif Q.w=="wait" and g.T>float(Q.nt) and g.factions[i].rel>=NEED[Q.s] and g.bd.items.size()<5 and not g.bd.items.any(func(x): return str(x.e.get("id","")).begins_with("near_")):
			card(i)
			return
# ------------------------------------------------------------ what they built
func clear():
	for x in nodes:
		if is_instance_valid(x.n):
			x.n.queue_free()
	nodes=[]
func spot(i):
	# between home and theirs, up out of the way of the roads
	var h=g.wd.hub(0).position if g.wd.hub(0)!=null else Vector3.ZERO
	var f=g.factions[i].pos-h
	var b=atan2(f.z,f.x)
	for tr in 60:
		var a=b+(tr*.21)*(1 if tr%2==0 else -1)
		var p=h+Vector3(cos(a)*(92.0+tr*2.0),44.0+(tr%4)*9.0,sin(a)*(92.0+tr*2.0))
		if g.cities.any(func(c): return c.position.distance_to(p)<c.radius()+24.0):
			continue
		if g.portals.any(func(x): return x.pos.distance_to(p)<60.0):
			continue
		if g.st.nodes.any(func(x): return x.p.distance_to(p)<x.r+26.0):
			continue
		if nodes.any(func(x): return x.p.distance_to(p)<50.0):
			continue
		return p
	return h+Vector3(cos(b)*120.0,90.0,sin(b)*120.0)
func put():
	if g.view!=0 or g.cur!=0:
		if nodes.size()>0:
			clear()
		return
	for i in 2:
		if not ended(i) or nodes.any(func(x): return x.i==i and is_instance_valid(x.n)):
			continue
		nodes=nodes.filter(func(x): return x.i!=i)
		var n=MeshInstance3D.new()
		n.mesh=City.mesh(MODEL[i]+"_0")
		var m=City.city_mat()
		m.set_shader_parameter("gain",.95)
		City.skin(n,m)
		n.set_instance_shader_parameter("gain",.8)
		n.position=spot(i)
		g.net.add_child(n)
		nodes.append({n=n,i=i,p=n.position,r=15.0})
func turn(dt):
	for x in nodes:
		if is_instance_valid(x.n):
			x.n.rotation.y+=dt*.05
func pick(mp):
	for x in nodes:
		if is_instance_valid(x.n) and not g.cam.is_position_behind(x.p) and g.cam.unproject_position(x.p).distance_to(mp)<30.0:
			return x
	return null

