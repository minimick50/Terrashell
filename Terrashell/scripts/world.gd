class_name World
extends RefCounted
# one empire, all of it alive. every opened area keeps its own cities, ships and roads, and they all run at once.
# the rest of the game always works on "the current area": enter(i) says which one that is
const KEYS=["cities","ships","signals","links","portals","deps","junk","hulks","rings","tram_data","bolts","net","scen","sig_t","party","nest_t","local_rate","sv","gt","fa","rd2","rx","said"]
var g
var W={}
var acc={}
var trip={}
var sum_t=0.0
var turn=0
func reset():
	for i in W:
		if is_instance_valid(W[i].net):
			W[i].net.queue_free()
	W={}
	acc={}
	trip={}
	make(0)
	load_(0)
	g.view=0
func make(i):
	var n=Node3D.new()
	g.add_child(n)
	var w={cities=[],ships=[],signals=[],links=[],portals=[],deps=[],junk=[],hulks=[],rings=[],tram_data=[],bolts=[],net=n,scen=[],sig_t=200.0,party=240.0,nest_t=500.0,local_rate={},said=[]}
	w.sv=Salvage.new()
	w.gt=Gates.new()
	w.fa=Fauna.new()
	w.rd2=Roads.new()
	w.rx=Rocks.new()
	for k in ["sv","gt","fa","rd2","rx"]:
		w[k].g=g
	W[i]=w
	acc[i]=randf()*.2
func load_(i):
	var w=W[i]
	for k in KEYS:
		g.set(k,w[k])
	g.cur=i
func store():
	if not W.has(g.cur):
		return
	var w=W[g.cur]
	for k in KEYS:
		w[k]=g.get(k)
func enter(i):
	if i==g.cur or not W.has(i):
		return
	store()
	load_(i)
func live():
	return W.keys()
func has(i):
	return W.has(i)
func fleet():
	# every ship of yours, wherever it is
	store()
	var o=[]
	for i in W:
		for s in W[i].ships:
			if s.side==0:
				o.append(s)
	return o
func bubbles():
	store()
	var o=[]
	for i in W:
		for c in W[i].cities:
			if c.owner_id==0:
				o.append(c)
	return o
func capital()->Variant:
	store()
	for c in W[0].cities:
		if c.owner_id==0:
			return c
	for c in bubbles():
		return c
	return null
func city(id)->Variant:
	store()
	for i in W:
		for c in W[i].cities:
			if c.id==id:
				return c
	return null
func area_of(c):
	store()
	for i in W:
		if c is City and c in W[i].cities:
			return i
		if c is Ship and c in W[i].ships:
			return i
	return g.cur
func apply_all():
	var o=g.cur
	for i in W:
		enter(i)
		for s in g.ships:
			g.apply_ship(s)
	enter(o)
# ---- where things are
func off(i):
	return Data.OFF.get(i,Vector3.ZERO)
func near(a,b):
	return a==b or (Data.OFF.has(a) and Data.OFF.has(b))
func nets():
	for j in W:
		var nd=W[j].net
		nd.visible=near(j,g.view)
		nd.position=off(j)-off(g.view) if near(j,g.view) else Vector3.ZERO
func look(i):
	# put another area on the screen. nothing starts or stops because of it
	if not W.has(i):
		return
	if i!=g.cur or i!=g.view:
		enter(i)
		g.view=i
	nets()
	g.theme()
	g.sel_city=g.seat()
	g.hov=null
	g.hud.sel_sig=null
	g.hud.refresh()
func nearest(p):
	var b=g.view
	var bd=p.length()
	for j in W:
		if j==g.view or not near(j,g.view):
			continue
		var d=p.distance_to(off(j)-off(g.view))*1.15
		if d<bd:
			bd=d
			b=j
	return b
func drift_view():
	# pan far enough and you are simply somewhere else
	if g.cd>9000.0:
		return
	var j=nearest(g.ct_g)
	if j==g.view:
		return
	var d=off(j)-off(g.view)
	g.ct-=d
	g.ct_g-=d
	look(j)
func go_look(i,d=170.0):
	if not W.has(i):
		return
	g.follow=null
	if g.pilot:
		g.leave_pilot()
	if i==g.view:
		g.ct_g=Vector3.ZERO
		g.cd_g=d
		return
	if near(i,g.view):
		g.ct_g=off(i)-off(g.view)
		g.cd_g=d
		g.cinematic=2.5
		return
	var t=maxi(int(Data.AREAS[i].at[0]),int(Data.AREAS[g.view].at[0]))
	trip={to=i,ph=0,cd=Cosmos.VIEW[t+1]*.5,d=d}
	g.unlocked=maxi(g.unlocked,t+1)
	g.cinematic=9.0
func trip_tick(dt):
	if trip.is_empty():
		return
	if trip.ph==0:
		g.cd_g=trip.cd
		g.cd=exp(lerpf(log(g.cd),log(trip.cd),1.0-exp(-dt*2.6)))
		if g.cd>trip.cd*.6:
			var a=g.cosmos.home.duplicate()
			look(trip.to)
			g.cosmos.slide={a=a,b=g.cosmos.home.duplicate(),t=0.0}
			g.ct=Vector3.ZERO
			g.ct_g=Vector3.ZERO
			trip.ph=1
	elif trip.ph==1:
		if g.cosmos.slide.is_empty():
			trip.ph=2
	else:
		g.cd_g=trip.d
		g.cd=exp(lerpf(log(g.cd),log(trip.d),1.0-exp(-dt*1.9)))
		if g.cd<trip.d*1.6:
			trip={}
			g.cinematic=0.0
# ---- opening a new part of the map
func open_area(i):
	if W.has(i):
		return
	var o=g.cur
	make(i)
	enter(i)
	g.areas[i].seen=true
	g.gen_area()
	store()
	enter(o)
	nets()
	g.unlocked=maxi(g.unlocked,int(Data.AREAS[i].at[0])+1)
	for e in Gates.edges():
		if i in e:
			var b=e[1] if e[0]==i else e[0]
			if W.has(b) and g.gt.opened(e[0],e[1]):
				quiet_gate(b,e[0],e[1])
func quiet_gate(i,a,b):
	# a gate beaten from one side is beaten from both
	var o=g.cur
	enter(i)
	var s=g.gt.for_gate(b if i==a else a)
	if s!=null:
		for q in s.parts:
			if g.valid(q):
				g.gone(q)
				q.queue_free()
		g.gt.sleepers.erase(s)
		if g.gt.f==s:
			g.gt.f=null
	enter(o)
func portal(i,to)->Variant:
	var l=W[i].portals if i!=g.cur else g.portals
	for q in l:
		if q.to==to:
			return q
	return null
func route(a,b)->Variant:
	# over open gates only
	if a==b:
		return []
	var from={a:-1}
	var q=[a]
	while q.size()>0:
		var c=q.pop_front()
		for e in Gates.edges():
			if not c in e:
				continue
			var o=e[1] if e[0]==c else e[0]
			if from.has(o) or not W.has(o) or not g.gt.open(c,o):
				continue
			from[o]=c
			if o==b:
				var r=[b]
				while from[r[0]]!=a:
					r.push_front(from[r[0]])
				return r
			q.append(o)
	return null
func send(list,to,goal=null):
	var n=0
	for s in list:
		if not g.valid(s):
			continue
		var r=route(s.ar,to)
		if r==null:
			continue
		s.way=r
		s.fin=goal
		s.tgt=null
		s.guard=null
		s.sig=null
		s.wk=null
		s.order="move"
		var q=portal(s.ar,r[0]) if r.size() else null
		if q!=null:
			s.goal=q.pos
		elif goal!=null:
			s.goal=goal
			s.home=goal
		n+=1
	if n==0 and list.size()>0:
		g.hud.toast("There's no open way there yet.","ff9a7a")
	return n
func travel(s):
	var q=portal(g.cur,s.way[0])
	if q==null or not g.gt.open(g.cur,s.way[0]):
		s.way=[]
		s.order="idle"
		s.goal=null
		s.home=s.position
		return
	s.goal=q.pos
	s.order="move"
	if s.position.distance_to(q.pos)<13.0+s.size()*.5:
		cross(s,s.way.pop_front())
func cross(s,to):
	var a=g.cur
	var w=W[to]
	var q=portal(to,a)
	var p=q.pos if q!=null else Vector3(-120,4,90)
	if a==g.view:
		g.ring(s.position,s.size()*1.4+3.0)
	g.gone(s)
	s.reparent(w.net,false)
	var inw=-p.normalized()
	var sd=Vector3(-inw.z,0,inw.x)
	s.position=p+inw*(15.0+s.size()*.6)+sd*randf_range(-9,9)+Vector3(0,randf_range(-4,4),0)
	s.vel=inw*6.0
	if absf(inw.y)<.95:
		s.quaternion=Basis.looking_at(-inw,Vector3.UP).get_rotation_quaternion()
	s.ar=to
	s.tgt=null
	s.guard=null
	s.shot=null
	if not s in w.ships:
		w.ships.append(s)
	if s.way.size()==0:
		s.goal=s.fin if s.fin!=null else p+inw*52.0+sd*randf_range(-16,16)
		s.home=s.goal
		s.order="move"
	else:
		var q2=portal(to,s.way[0])
		if q2!=null:
			s.goal=q2.pos
	if to==g.view:
		g.ring(s.position,s.size()*1.4+3.0)
# ---- the part of every area's clock that always runs
func others(dt):
	var o=g.cur
	for i in W:
		if i==g.view:
			continue
		acc[i]+=dt
	var done=0
	var ks=W.keys()
	for j in ks.size():
		turn=(turn+1)%ks.size()
		var i=ks[turn]
		if i==g.view or acc[i]<.2 or done>=3:
			continue
		done+=1
		var left=minf(acc[i],1.2)
		acc[i]=0.0
		enter(i)
		while left>0.0:
			g.area_step(minf(left,.25))
			left-=.25
	enter(o)
func slow(dt):
	var o=g.cur
	for i in W.keys():
		enter(i)
		if g.ships.any(func(s): return not is_instance_valid(s)):
			g.ships=g.ships.filter(func(s): return is_instance_valid(s))
			if g.has_meta("dbg"):
				print("PURGED a lost ship in area ",i)
		g.explore()
		g.raiders_ai(dt)
		g.new_signals(dt)
		g.rd2.tick(dt)
		g.rx.tick(dt)
		g.hg.local(dt)
		lanes(i,dt)
		sums(i)
	enter(o)
func sums(i):
	var a=g.areas[i]
	var M=g.mine()
	a.n=M.size()
	a.cap=g.cap_here()
	a.used=g.used_by(g.ships)
	a.hulls=g.ships.filter(func(s): return g.warship(s)).size()
	for c in M:
		for q in c.queue:
			a.used+=Data.SHIP[q.c].cap
			a.hulls+=int(Hangar.SLOTS.has(q.c))
	a.pow=0.0
	a.foe=0
	for s in g.ships:
		if s.side==0 and not s.cls in Data.CIV:
			a.pow+=s.maxhp+s.maxsh
		elif s.side in [1,2] and s.order=="raid":
			a.foe+=1
	a.hub=M.any(func(c): return c.kind=="home" and not c.dead)
# ---- outposts and the lanes that feed them
func hub(i)->Variant:
	var l=W[i].cities if i!=g.cur else g.cities
	for c in l:
		if c.owner_id==0 and c.kind=="home":
			return c
	return null
func up(i):
	# the next area on the way home
	var r=route(i,0)
	return r[0] if r!=null and r.size()>0 else -1
func supplied(i):
	return i==0 or g.T<float(g.areas[i].get("sup",0.0))
func found_cost(i):
	var k=Data.COST[Data.AREAS[i].t]*g.pace
	return {cr=int(420*k),metal=int(260*k),food=int(60*k),hull=int(40*k)}
func found_why(i):
	if not W.has(i):
		return "Its gate is still held."
	if hub(i)!=null:
		return "You're already there."
	if route(0,i)==null:
		return "There's no open way there."
	for s in fleet():
		if s.duty.get("k","")=="colony" and int(s.duty.to)==i:
			return "A colony ship is on its way."
	return ""
func found(i):
	var c=found_cost(i)
	if found_why(i)!="" or not g.can(c):
		return
	g.pay(c)
	var r=route(0,i)
	var from=0
	for a in r:
		if hub(a)!=null:
			from=a
	var o=g.cur
	enter(from)
	var h=hub(from)
	var s=g.add_ship("freighter",0,h.position+Vector3(0,4,h.radius()+10))
	s.title="Colony ship"
	s.duty={k="colony",to=i}
	s.maxhp*=4.0
	s.hp=s.maxhp
	s.vis=1.5
	s.mi.scale*=1.5
	store()
	enter(o)
	send([s],i,Vector3.ZERO)
	g.notify("A colony ship has left for %s. Keep her safe."%Data.AREAS[i].name,"f2c46d")
	g.play("build")
func settle(i,lv=1):
	# inflate the first bubble in a new place
	var o=g.cur
	enter(i)
	var h=g.add_city("home",Vector3.ZERO,0,lv)
	h.title=g.HOMES[i]
	h.extra=false
	g.areas[i].won=true
	g.areas[i].sup=g.T+420.0
	g.stats_.areas=g.stats_.get("areas",0)+1
	for s in g.sites:
		if s.get("area",-1)==i:
			s.o=0
	g.rebonus()
	for s in g.ships:
		if s.side==2:
			s.home=s.position
	store()
	enter(o)
	g.hud.big(Data.AREAS[i].name)
	g.notify("%s stands. %s is part of your empire."%[g.HOMES[i],Data.AREAS[i].name],"f2c46d")
	g.play("work")
	g.gr.changed()
func duty(s):
	match s.duty.k:
		"colony":
			var i=int(s.duty.to)
			if g.cur==i and s.position.length()<16.0:
				g.gone(s)
				s.hp=0.0
				s.queue_free()
				if hub(i)==null:
					settle(i)
				return true
			if s.way.is_empty() and s.order!="move":
				send([s],i,Vector3.ZERO)
		"convoy":
			var i=int(s.duty.a)
			var b=int(s.duty.b)
			var there=i if s.duty.out else b
			if g.cur==there:
				var h=hub(there)
				if h==null:
					return false
				var d=s.position.distance_to(h.position)-h.radius()
				if d<9.0:
					s.duty.wait=s.duty.get("wait",0.0)+.5
					s.goal=null
					if s.duty.wait<5.0:
						return false
					s.duty.wait=0.0
					if s.duty.out:
						if not supplied(i):
							g.quiet("Supplies have reached %s."%h.title,"8fd07a")
						g.areas[i].sup=g.T+330.0
					s.duty.out=not s.duty.out
				elif s.way.is_empty():
					s.order="move"
					s.goal=h.position+(s.position-h.position).normalized()*(h.radius()+5.0)
			if s.way.is_empty() and g.cur!=(i if s.duty.out else b):
				if send([s],i if s.duty.out else b,Vector3(0,3,0))==0:
					s.order="idle"
	return false
func lanes(i,dt):
	if i==0 or hub(i)==null:
		return
	var a=g.areas[i]
	if not a.has("sup"):
		a.sup=g.T+420.0
	var was=a.get("fed",true)
	a.fed=supplied(i)
	if was and not a.fed:
		g.notify("Supplies have stopped reaching %s. Everything there runs at half pace."%hub(i).title,"ff7a5c")
	a.ct=float(a.get("ct",20.0))-dt
	if a.ct>0:
		return
	a.ct=10.0
	for s in fleet():
		if s.duty.get("k","")=="convoy" and int(s.duty.a)==i:
			return
	var b=up(i)
	if b<0 or hub(b)==null:
		return
	if a.get("cv",0)>0 and g.T<float(a.cv):
		return
	var o=g.cur
	enter(b)
	var h=hub(b)
	var s=g.add_ship("freighter",0,h.position+Vector3(randf_range(-6,6),4,h.radius()+8))
	s.title="Supply convoy"
	s.duty={k="convoy",a=i,b=b,out=true}
	s.maxhp*=1.0+.5*Data.AREAS[i].t
	s.hp=s.maxhp
	store()
	enter(o)
func convoy_lost(s):
	if s.duty.k=="colony" and g.has_meta("dbg"):
		print("COLONY LOST in area ",g.cur," at ",s.position," foes ",g.ships.filter(func(q): return q.side!=0 and q.position.distance_to(s.position)<120.0).map(func(q): return q.title))
	if s.duty.k=="colony":
		return g.notify("The colony ship is lost, and everyone who wanted to live in %s."%Data.AREAS[int(s.duty.to)].name,"ff7a5c")
	var i=int(s.duty.a)
	g.areas[i].cv=g.T+90.0
	g.notify("The convoy to %s has been destroyed. Another will try in a minute and a half."%Data.AREAS[i].name,"ff9a7a")
# ---- one great work in every place, felt everywhere
func work_why(i):
	var h=hub(i)
	var p=Data.PLACE.get(i,{})
	if p.get("nm","")=="":
		return "no"
	if float(g.areas[i].get("uq",0.0))>0:
		return "done"
	if h==null:
		return "Needs an outpost here first."
	if h.level<3:
		return "Needs %s at level 3."%h.title
	if not supplied(i):
		return "Needs supplies to be getting through."
	return ""
func work_cost(i):
	var k=Data.COST[Data.AREAS[i].t]*g.pace
	var o={}
	for q in Data.PLACE[i].cost:
		o[q]=int(Data.PLACE[i].cost[q]*k)
	return o
func work(i):
	var c=work_cost(i)
	if work_why(i)!="" or not g.can(c):
		return
	g.pay(c)
	g.areas[i].uq=.001
	g.play("build")
func works_tick(dt):
	for i in W:
		var u=float(g.areas[i].get("uq",0.0))
		if u<=0.0 or u>=1.0:
			continue
		u=minf(1.0,u+dt/150.0)
		g.areas[i].uq=u
		if u>=1.0:
			g.hud.big(Data.PLACE[i].nm)
			g.notify("%s is finished. %s"%[Data.PLACE[i].nm,Data.PLACE[i].d],"f2c46d")
			g.play("work")
			g.gr.changed()
			var o=g.cur
			enter(i)
			show_work(i)
			enter(o)
func built(i):
	return float(g.areas[i].get("uq",0.0))>=1.0
func show_work(i):
	if not built(i) or g.net.has_node("uq"):
		return
	var p=Data.PLACE[i]
	var n=MeshInstance3D.new()
	n.name="uq"
	n.mesh=City.mesh(p.get("mesh","p_bigring_0"))
	var m=City.city_mat()
	m.set_shader_parameter("tscale",.2)
	m.set_shader_parameter("glow",1.3)
	n.material_override=m
	n.position=Vector3(0,34,0)
	n.scale=Vector3.ONE*float(p.get("sc",2.0))
	n.set_meta("spin",.04)
	g.net.add_child(n)
	g.scen.append(n)
func place_for(cls):
	# the place whose great work lets you build this hull, if it needs one
	for i in Data.PLACE:
		if cls in Data.PLACE[i].get("hulls",[]):
			return i
	return -1

