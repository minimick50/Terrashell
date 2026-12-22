class_name Salvage
extends RefCounted
# what's left after a fight. nobody is paid for a kill: somebody has to go and fetch it
const LIFE=540.0
var g
var wrecks=[]
var crews=[]
var crew_t=240.0
var strip_t=90.0
static var rel=10.0
func clear():
	for w in wrecks:
		if is_instance_valid(w.node):
			w.node.queue_free()
	wrecks=[]
	crews=[]
func reset():
	clear()
	crew_t=240.0
	strip_t=90.0
	rel=10.0
func dump():
	return {r=rel,c=crew_t}
func undump(d):
	if d.is_empty():
		return
	rel=d.r
	crew_t=d.c
func snap():
	return wrecks.map(func(w): return {p=g.v3(w.pos),res=w.res,parts=w.parts,life=w.life,cls=w.cls,nm=w.nm,big=w.big})
func unsnap(l):
	for q in l:
		var w=add(Vector3(q.p[0],q.p[1],q.p[2]),q.cls,Vector3.ZERO,q.big,q.parts.map(Hangar.fix),q.nm)
		w.res=q.res
		w.life=q.life
func add(p,cls,vel=Vector3.ZERO,big=0,parts=[],nm="",foe=true):
	var n=Node3D.new()
	g.net.add_child(n)
	n.position=p
	var mi=MeshInstance3D.new()
	var pre="s_"
	if foe and nm=="" and cls in Ship.RED:
		pre="n_"
	mi.mesh=City.mesh("hulk_1" if big else pre+cls+"_1")
	var m=City.city_mat()
	m.set_shader_parameter("tscale",.1 if big else .3)
	m.set_shader_parameter("gain",.34)
	m.set_shader_parameter("glow",0.0)
	mi.scale=Vector3.ONE*(Data.SS if not big else .8)
	n.add_child(mi)
	City.skin(mi,m)
	if City.std(mi.mesh):
		mi.set_instance_shader_parameter("gain",.42)
		mi.set_instance_shader_parameter("glow",0.0)
		mi.set_instance_shader_parameter("tint",Vector3(.86,.8,.76))
	n.rotation=Vector3(randf_range(-.7,.7),randf()*TAU,randf_range(-.7,.7))
	var c=Data.SHIP[cls].cost
	var k=randf_range(.28,.40)*(3.5 if big else 1.0)
	var r={metal=int((c.get("hull",20)*.7+c.get("metal",0))*k),hull=int(c.get("hull",20)*k*.8),circuits=int(c.get("circuits",0)*k*.8)}
	if c.get("crystal",0)>0:
		r.crystal=int(c.crystal*k*.5)
	var w={pos=p,vel=vel*.12,node=n,res=r,parts=parts,life=LIFE*(1.0 if not big else 99.0),cls=cls,nm=nm,big=big,w=Vector3(randfn(0,.04),randfn(0,.05),randfn(0,.04)),prog=0.0}
	wrecks.append(w)
	if wrecks.size()>26:
		var o=wrecks.filter(func(q): return not q.big and q.nm=="")
		if o.size()>0:
			gone(o[0])
	return w
func gone(w):
	if is_instance_valid(w.node):
		w.node.queue_free()
	wrecks.erase(w)
func left(w):
	var v=0.0
	for k in w.res:
		v+=w.res[k]
	return v
func died(t,by):
	# called for every ship that blows up
	if t.cls=="fighter" or t.cls=="scout":
		return
	var parts=[]
	var ch={corvette=.10,dart=.08,lancer=.13,destroyer=.22,monitor=.34,carrier=.5,frigate=.20,cruiser=.34,flagship=.6}.get(t.cls,0.0)*(1.0+g.gr.v("salvage"))
	if t.side!=0 and randf()<ch:
		parts.append(g.hg.roll(g.hg.drop_tier()))
	if t.loot!=null:
		parts.append(t.loot)
	if t.side==0:
		return
	add(t.position,t.cls,t.vel,0,parts,t.nm if t.loot!=null else "",t.side!=3)
func name_of(w):
	return "Old battleship" if w.big==2 else "Great wreck" if w.big else (w.nm+"'s wreck" if w.nm!="" else Data.SHIP[w.cls].name+" wreck")
func pick(mp):
	var best=null
	var bd=26.0
	for w in wrecks:
		if not g.cam.is_position_behind(w.pos):
			var d=g.cam.unproject_position(w.pos).distance_to(mp)
			if d<bd:
				bd=d
				best=w
	return best
func tick(dt):
	for w in wrecks.duplicate():
		w.pos+=w.vel*dt
		w.node.position=w.pos
		w.node.rotation+=w.w*dt
		w.life-=dt
		if w.life<=0 or (left(w)<1.0 and w.parts.is_empty()):
			g.boom(w.pos,1.2,true)
			gone(w)
	crew_t-=dt
	strip_t-=dt
	if crew_t<=0:
		crew_t=randf_range(300,520)
		visit()
	if strip_t<=0:
		strip_t=randf_range(210,340)
		vultures()
	crews=crews.filter(func(c): return g.valid(c.s))
	for c in crews:
		c.t-=dt
		if c.t<=0 or wrecks.is_empty():
			c.s.goal=c.s.position.normalized()*460.0
			c.s.order="move"
			if c.s.position.length()>440:
				g.gone(c.s)
				c.s.queue_free()
				c.s.hp=0
			continue
		work(c.s,dt,null)
# one boat, one wreck at a time. owner null means it keeps what it finds
# anything armed and unfriendly close enough to shoot a salvage ship
func hot(p,r=75.0):
	for o in g.ships:
		if o.side!=0 and o.side!=3 and o.hp>0.0 and not o.cls in Data.CIV and not o.cloak and o.position.distance_to(p)<r:
			return true
	return false
func told(s):
	return s.wk!=null and s.wk.get("told",0)==s.get_instance_id()
func work(s,dt,home_):
	if s.wk==null or not s.wk in wrecks or (s.side==0 and s.wk.get("own",0)>0):
		s.wk=null
		s.beam=null
		var bd=1e9
		for w in wrecks:
			if home_!=null and w.get("no",false):
				continue
			if s.side==0 and s.cls=="salvager" and w.get("hot",0.0)>g.T:
				continue
			var d=w.pos.distance_to(s.position)+120.0*g.ships.filter(func(o): return o!=s and o.wk==w).size()-(120.0 if w.parts.size()>0 and s.side==0 else 0.0)
			if d<bd:
				bd=d
				s.wk=w
		if s.wk==null:
			return false
	var w=s.wk
	var r=13.0 if w.big else 7.0
	if s.position.distance_to(w.pos)>r+3.0:
		s.goal=w.pos+(s.position-w.pos).normalized()*r
		s.beam=null
		return true
	s.goal=null
	s.beam=w.pos
	s.face(w.pos-s.position,dt,1.5)
	var v=dt*(2.6 if s.side==0 else 2.0)*(1.0+.12*g.tier_())
	if s.side==0:
		v*=1.0+g.gr.v("salvage")*.5
	var t=v
	for k in w.res:
		if t>0 and w.res[k]>0:
			var x=min(w.res[k],t)
			w.res[k]-=x
			t-=x
			if s.side==0:
				s.hold[k]=s.hold.get(k,0.0)+x*bonus(s)
				s.load+=x
	w.prog+=dt
	if w.parts.size()>0 and w.prog>9.0:
		w.prog=0.0
		var p=w.parts.pop_back()
		if s.side==0:
			s.hpart.append(p)
			g.hud.float_text(s.position,g.hg.full(p),Color(Hangar.QCOL[p.q]))
	return true
func bonus(s):
	return 1.0+g.gr.v("salvage")+g.cf("nyra",.04)+s.fx.get("salv",0.0)+(.25 if s.officer=="rusk" else 0.0)
func hauler(s,dt):
	# your own salvage ship: work until full, then take it home
	s.think-=dt
	if s.think<=0.0:
		s.think=1.0
		for w in wrecks:
			if hot(w.pos):
				w.hot=g.T+12.0
		if s.wk!=null and not told(s) and s.wk.get("hot",0.0)>g.T:
			s.wk=null
			s.beam=null
			s.wary=g.T+6.0
	if s.wary>g.T:
		var b=g.yard_near(s.position)
		if b!=null:
			s.goal=b.position+(s.position-b.position).normalized()*(b.radius()+6.0)
		return s.steer(dt)
	if s.load>=70.0 or (s.load>0 and (s.wk==null and wrecks.is_empty())) or s.hpart.size()>1:
		s.beam=null
		var y=g.yard_near(s.position)
		if y==null:
			return s.steer(dt)
		s.goal=y.position+(s.position-y.position).normalized()*(y.radius()+3.5)
		s.steer(dt)
		if s.position.distance_to(y.position)-y.radius()<7.0:
			unload(s)
		return
	if not work(s,dt,y_home(s)):
		if s.load>0:
			s.load=70.0
		elif hot(s.position,60.0):
			s.wary=g.T+6.0
		elif s.position.distance_to(s.home)>14 and not hot(s.home):
			s.goal=s.home
		else:
			s.goal=null
	s.steer(dt)
func y_home(s):
	return s
func unload(s):
	var o=[]
	for k in s.hold:
		if s.hold[k]>=1:
			g.res[k]+=int(s.hold[k])
			o.append("+%d %s"%[s.hold[k],Data.RNAME[k].to_lower()])
	if o.size():
		g.stats_.strips=g.stats_.get("strips",0)+1
		g.hud.float_text(s.position,", ".join(o),Color("d0b48a"))
		g.stats_.salv=g.stats_.get("salv",0)+int(s.load)
		g.gr.gain("nyra",2+s.load*.05)
	for p in s.hpart:
		g.hg.found(p,"Salvage")
	s.hold={}
	s.hpart=[]
	s.load=0.0
	s.goal=null
	s.home=s.position
# any other ship can go and take what it can carry
func strip(s,w):
	var f=.45
	var o=[]
	for k in w.res:
		var x=int(w.res[k]*f*bonus(s))
		w.res[k]*=1.0-f
		if x>0:
			g.res[k]+=x
			o.append("+%d %s"%[x,Data.RNAME[k].to_lower()])
	if o.size():
		g.hud.float_text(s.position,", ".join(o),Color("d0b48a"))
	for p in w.parts:
		g.hg.found(p,name_of(w))
	w.parts=[]
	if not w.big:
		gone(w)
	elif randf()<.5:
		w.parts.append(g.hg.roll(g.hg.drop_tier(),.12))
	g.stats_.strips=g.stats_.get("strips",0)+1
	g.gr.gain("nyra",6)
	g.play("salvage")
# ---- other people's salvagers
func visit():
	if wrecks.size()<2 or crews.size()>1:
		return
	var a=randf()*TAU
	var s=g.add_ship("salvager",3,Vector3(cos(a),.05,sin(a))*380.0*Data.SP)
	s.title="Independent salvager"
	crews.append({s=s,t=200.0})
	g.bd.add("event",CALL,g.seat(),190.0)
	g.quiet("A salvage crew has turned up to work the wrecks. See Missions.","d0b48a",true)
const CALL={id="salvagers",who="stranger",h="Finders, keepers",t="A salvage boat has started on the wrecks outside {city}. They've waved. It was a friendly sort of wave.",o=[{l="Let them work",fx={srel=8},r="They leave a crate on your dock on the way out. It's mostly biscuits."},{l="Hire them for a cut",c={cr=140},fx={shire=1},r="They work fast, they swear constantly, and they bring you two thirds."},{l="Tell them to leave",fx={srel=-14,sgo=1},r="They go. They write down the name of the place first."}]}
func hire():
	var got={}
	if not crews.any(func(c): return g.valid(c.s)):
		return got
	for w in wrecks.duplicate():
		if w.big or w.nm!="":
			continue
		for k in w.res:
			got[k]=got.get(k,0)+int(w.res[k]*.66)
			g.res[k]+=int(w.res[k]*.66)
		for p in w.parts:
			g.hg.found(p,"The salvagers hand over")
		gone(w)
	return got
func shoo():
	for c in crews:
		c.t=0.0
func vultures():
	# leave a battlefield alone and raiders come to strip it
	var o=wrecks.filter(func(w): return not w.big and w.life<LIFE-170.0)
	if o.size()<2 or g.rv.here or g.gt.f!=null or g.ships.any(func(s): return s.side==2 and s.order=="raid"):
		return
	var w=o.pick_random()
	var a=randf()*TAU
	var n=1+mini(2,g.tier_()/2)
	for i in n:
		var s=g.add_ship("fighter" if i else "corvette",2,w.pos+Vector3(cos(a),.1,sin(a))*150.0*Data.SP*.6+Vector3(i*4,0,0))
		s.goal=w.pos
		s.home=w.pos
		s.order="idle"
		s.strip=w if i==0 else null
	g.quiet("Raiders have come to pick over the wrecks.","ffb08a")

