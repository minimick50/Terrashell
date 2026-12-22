class_name Roads
extends RefCounted
# the roads between bubbles. they carry the goods, so a bubble with no road home works slowly
const KIND=[["",""],["Road","One lane each way."],["Tram line","Faster, smoother, and it runs at night."],["Express","With a lit waystation halfway. People get married there."]]
var g
func key(a,b):
	return "%d-%d"%[mini(a.id,b.id),maxi(a.id,b.id)]
func info(l):
	if not l.has("lv"):
		l.lv=1
		l.hp=1.0
		l.cut=0.0
		l.x=false
	return l
var by=null
func sort_out():
	by={}
	for l in g.links:
		for c in [l.a,l.b]:
			if not by.has(c):
				by[c]=[]
			by[c].append(l)
func of(c):
	return by.get(c,[]) if by!=null else g.links.filter(func(l): return l.a==c or l.b==c)
func other(l,c):
	return l.b if l.a==c else l.a
var net={}
var t=0.0
func tick(dt):
	t-=dt
	for l in g.links:
		info(l)
		if l.hp<=0 and l.cut>0:
			l.cut-=dt
			if l.cut<=0:
				mended(l)
	if t>0:
		return
	t=1.0
	net={}
	sort_out()
	for h in g.mine():
		if h.kind=="home" and not h.dead:
			walk(h)
	by=null
func walk(h):
	var q=[h]
	net[h.id]=1.0
	while q.size()>0:
		var c=q.pop_front()
		for l in of(c):
			if info(l).hp<=0:
				continue
			var o=other(l,c)
			if o.owner_id!=0 or net.has(o.id):
				continue
			net[o.id]=1.0
			if not o.dead:
				q.append(o)
func joined(c):
	return net.has(c.id) or c.kind=="home" or net.is_empty()
# what the roads do for one bubble
func k(c):
	if not joined(c):
		return .62
	var v=1.0
	var seen={}
	for l in of(c):
		if info(l).hp<=0:
			continue
		var o=other(l,c)
		if o.owner_id!=0:
			continue
		v+=[0,0,.02,.04][l.lv]
		if o.kind!=c.kind and not seen.has(o.kind) and o.kind!="home":
			seen[o.kind]=1
			v+=.02
	return min(1.22,v)
func cost(l):
	var L=l.pts.size()*.5/Data.BS
	var n=info(l).lv
	return {cr=int((30+L*3.0)*[0,1,2.6][n]*g.cost_k()*g.pace),metal=int((16+L*1.6)*[0,1,2.6][n]*g.cost_k()*g.pace)} if n<3 else {}
func upgrade(l):
	var c=cost(l)
	if info(l).lv>=3 or l.hp<=0:
		return
	if not g.can(c):
		return g.notify("Not enough materials for that road.","ff9a7a")
	g.pay(c)
	l.lv+=1
	look(l)
	g.play("build")
	g.gr.gain("mara",3)
func lay_cost(a,b):
	var d=a.position.distance_to(b.position)-a.radius()-b.radius()
	d/=Data.BS
	return {cr=int((40+d*2.2)*g.cost_k()*g.pace),metal=int((24+d*1.4)*g.cost_k()*g.pace)}
func why(a,b):
	if a==b or a.owner_id!=0 or b.owner_id!=0:
		return "no"
	if g.links.any(func(l): return (l.a==a and l.b==b) or (l.a==b and l.b==a)):
		return "They're already joined."
	if a.position.distance_to(b.position)>95.0*Data.BS:
		return "Too far apart for a road."
	if of(a).size()>=(12 if a.kind=="home" else 4) or of(b).size()>=(12 if b.kind=="home" else 4):
		return "There's no room on the glass for another road."
	return ""
func near(c):
	var o=g.mine().filter(func(q): return why(c,q)=="")
	o.sort_custom(func(a,b): return a.position.distance_to(c.position)<b.position.distance_to(c.position))
	return o.slice(0,5)
func lay(a,b):
	var c=lay_cost(a,b)
	if why(a,b)!="" or not g.can(c):
		return
	g.pay(c)
	g.add_link(a,b)
	var l=g.links[-1]
	info(l)
	l.x=true
	t=0.0
	g.play("build")
	g.gr.gain("mara",4)
	g.stats_.roads=g.stats_.get("roads",0)+1
func hit(l,d,by):
	info(l)
	if l.hp<=0:
		return
	l.hp-=d/(420.0+260.0*l.lv)
	if l.hp<=0:
		l.hp=0.0
		l.cut=0.0
		look(l)
		g.boom(l.pts[l.pts.size()/2],3.5)
		g.alert_at(l.pts[l.pts.size()/2])
		g.notify("The road between %s and %s is cut."%[l.a.title,l.b.title],"ff9a7a")
		g.play("alert")
		t=0.0
func fix_cost(l):
	var c=lay_cost(l.a,l.b)
	for q in c:
		c[q]=int(c[q]*.5)
	return c
func fix(l):
	var c=fix_cost(l)
	if l.hp>0 or l.cut>0:
		return
	if not g.can(c):
		return g.notify("Not enough materials to mend the road.","ff9a7a")
	g.pay(c)
	l.cut=14.0/g.mend_rate()
	g.play("build")
	g.gr.gain("mara",4)
func mended(l):
	l.hp=1.0
	l.cut=0.0
	look(l)
	t=0.0
	g.quiet("The road between %s and %s is open again."%[l.a.title,l.b.title],"8fd07a")
func broken():
	return g.links.filter(func(l): return info(l).hp<=0 and l.a.owner_id==0)
func look(l):
	# brighter rails with every level, dark when cut, and a waystation on the express
	if not is_instance_valid(l.node):
		return
	for c in l.node.get_children():
		if c.has_meta("st"):
			c.queue_free()
	var m=l.get("m")
	if m==null:
		m=City.city_mat()
		m.set_shader_parameter("tscale",.5)
		l.m=m
		for c in [l.node]+l.node.get_children():
			if c is MeshInstance3D and not c.has_meta("st"):
				c.material_override=m
	m.set_shader_parameter("glow",0.0 if l.hp<=0 else [0,.8,1.5,2.1][l.lv])
	m.set_shader_parameter("gain",.28 if l.hp<=0 else [0,.9,1.0,1.1][l.lv])
	if l.lv>=3:
		var s=MeshInstance3D.new()
		s.mesh=City.mesh("p_bigring_0")
		City.skin(s,City.mvm(0))
		s.set_meta("st",1)
		l.node.add_child(s)
		var i=l.pts.size()/2
		s.position=l.pts[i]
		var d=(l.pts[mini(i+1,l.pts.size()-1)]-l.pts[i-1]).normalized()
		s.basis=Basis(Quaternion(Vector3.UP,d)).scaled(Vector3.ONE*.5)
func snap():
	return g.links.map(func(l): info(l); return [l.a.id,l.b.id,l.lv,l.hp,l.x])
func nearest(p,r):
	var best=null
	for l in g.links:
		if l.a.owner_id==0 and info(l).hp>0:
			var d=l.pts[l.pts.size()/2].distance_to(p)
			if d<r:
				r=d
				best=l
	return best

