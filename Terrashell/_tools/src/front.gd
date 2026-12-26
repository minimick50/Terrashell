class_name Front
extends RefCounted
# the ground between the strongholds. every frontier place starts in the enemy's hands: a garrison to clear before anyone can settle.
# after that they want it back, so somewhere there is always a front, and it moves. and a place you keep grows in rank and takes on a role
const RANK=["Unsettled","Outpost","Settlement","Colony","Province","Crown Colony","Second Home"]
const RX=[0.0,0.0,900.0,3200.0,9500.0,26000.0,70000.0]
const NB=[0,1,3,4,6,8,11]      # and how many bubbles it takes to be called one
const ROLE={
	works={n="The Works",d="Everything it makes, it makes 25% faster. Places next to it work 8% faster too.",ic="tools"},
	granary={n="The Granary",d="Food and water +70% here. Everybody next door eats well: mood +7.",ic="food"},
	bastion={n="The Bastion",d="Bubbles here hold half as much again. The enemy thinks twice about anywhere next door, and you can build two more warships.",ic="shield"},
	market={n="The Exchange",d="Credits +50% here, and every hauler you own carries 6% more.",ic="market"},
	academy={n="The Academy",d="Research +60% here, and crews everywhere learn 4% faster.",ic="research"}}
var g
var quays={}
var camps={}         # what they have built in the places they hold
var on=null          # an attack: {i,v,t,here}
var next=1100.0
var ct=0.0
var beaten=0
var fell=0
func reset():
	on=null
	next=1100.0
	ct=0.0
	camps={}
	quays={}
	beaten=0
	fell=0
func dump(): return {nx=next if on==null else 200.0,b=beaten,f=fell}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	next=float(d.nx)
	beaten=int(d.b)
	fell=int(d.f)
# ---- the ground
func wild(i): return bool(Data.AREAS[i].get("fr",false))
func side(i): return 1 if Data.GAL[Data.gal_of(i)].theme=="dominion" else 2
const DEEP=[1.0,1.25,1.7,2.3,3.0]      # and the further in you go, the more there is behind them
const DEEPW=[1.0,1.55,2.3,2.3,2.0]      # on the larger maps how much you hold does more of it
const STIFF=[1.8,1.85]      # and on maps with the longer beginning the first two galaxies put up more of a fight, once you've found your feet
func stiff(k):
	if not Data.wide or k>1: return 1.0
	return lerpf(1.0,STIFF[0],clampf((ground()-2.0)/8.0,0.0,1.0)) if k==0 else STIFF[1]
func deep(k): return (DEEPW if Data.war else DEEP)[k]
func press(): return (1.0+.04*ground())*lerpf(1.0,deep(clampi(g.gals_reached()-1,0,4)),.7) if Data.big else 1.0      # guardians have been watching you take ground all this while
func force(i):
	# sized to the fleet you'd have by now: a little at first, then about a thousand more for every place you hold
	var n=float(ground())
	var a=Data.AREAS[i]
	return (600.0*a.t+1150.0*n*n/(n+4.0)*(1.0+(minf(n/80.0,1.12) if Data.war and n>10.0 else 0.0)))*deep(Data.gal_of(i))*stiff(Data.gal_of(i))*g.wr.mult(i)*(1.0+.12*(int(a.get("dep",1))-1))*[.75,1.0,1.2,1.4][g.diff]*lerpf(1.0,g.pace,.3)
func garrison(i):
	# how much of it is left. a place nobody has seen yet still has all of it
	if not wild(i) or g.areas[i].won or (g.pe.holds(i)>=0 and not g.pe.sieged(i)): return 0.0
	var a=g.areas[i]
	if g.wd.W.has(i):
		var n=0.0
		for s in (g.ships if i==g.cur else g.wd.W[i].ships): if is_instance_valid(s) and s.hp>0 and s.has_meta("gar"): n+=s.hp+s.sh
		a.gar=n
	return float(a.get("gar",force(i)))
func way_in(i):
	# where the enemy would come from
	for q in (g.portals if i==g.cur else g.wd.W[i].portals if g.wd.W.has(i) else []): if not g.safe(q.to): return q.pos-q.pos.normalized()*26.0
	return Vector3(-150,6,90)
func dig_in(i,v):
	# the current place gets its defenders, spread round the middle
	var sd=side(i)
	var crew_=[]
	for cl in muster(v):
		var b=randf()*TAU
		var p=Vector3(cos(b),randf_range(-.2,.2),sin(b))*randf_range(26,70)
		var s=g.add_ship(cl,sd,p)
		s.home=p
		s.local=true
		s.set_meta("gar",1)
		if sd==1: s.title="Dominion "+Data.SHIP[cl].name.to_lower()
		crew_.append(s)
	harden(crew_,v)
	g.areas[i].gar=v
	if g.wr.reg(i)>=0:
		g.areas[i].gf=v
		g.areas[i].wm=g.wr.mult(i)
		g.areas[i].mt=g.T
		if g.wr.use(i)=="keep" and crew_.size()>0: crew_[0].title=g.wr.lord(g.wr.reg(i))
func no_nests():
	for s in g.signals.duplicate():
		if s.type!="raiders" or s.done: continue
		if s.node!=null and is_instance_valid(s.node): s.node.queue_free()
		g.signals.erase(s)
func sweep():
	# from before 10: raiders with a nest of their own in a place somebody else was holding. nobody was ever told they were there, and they fought beside the garrison
	if not camped(g.cur): return
	for s in g.signals.duplicate():
		if s.type!="raiders" or s.done: continue
		for h in g.ships.duplicate():
			if not is_instance_valid(h) or h.side!=2 or h.boss!=null or h.has_meta("gar") or h.has_meta("host") or h.has_meta("fr") or h.home.distance_to(s.pos)>40.0: continue
			g.gone(h)
			h.queue_free()
	no_nests()
func camped(i): return wild(i) and not g.areas[i].won and not g.areas[i].get("fallen",false) and garrison(i)>0.0
var pt=0.0
func pitch(dt):
	# a held place looks held: a dark city if it's the Dominion, forts and salvage if it's raiders. it goes up when the last of them does
	pt-=dt
	if pt>0.0: return
	pt=1.0
	g.wd.store()
	g.pe.pitch()
	for p in g.tr.open_ports():
		# somewhere for the haulers to tie up
		var a=g.tr.port_at(p)
		if not g.wd.W.has(a) or (quays.has(p) and is_instance_valid(quays[p])): continue
		var q=MeshInstance3D.new()
		q.mesh=City.mesh("y_exchange_0")
		var qm=City.city_mat()
		qm.set_shader_parameter("tscale",.12)
		City.skin(q,qm)
		q.scale=Vector3.ONE*26.0/maxf(1.0,q.mesh.get_aabb().size.length())
		var hb=g.wd.hub(a)
		q.position=(hb.position if hb!=null else Vector3.ZERO)+Vector3(-38,10,-34)
		q.rotation.y=.7
		g.wd.W[a].net.add_child(q)
		quays[p]=q
	for i in g.wd.W:
		var c=camps.get(i)
		var there=c!=null and is_instance_valid(c)
		if camped(i):
			rout(i)
			if not there: camps[i]=camp(i,g.wd.W[i].net)
		elif there:
			if i==g.view:
				for n in c.get_children(): if n is MeshInstance3D: g.boom(n.position,9.0*n.scale.x)
			c.queue_free()
			camps.erase(i)
func rout(i):
	# when there's hardly anybody left of a garrison, and your warships are there, the last of them run for it
	var L=g.wd.W[i].ships.filter(func(s): return is_instance_valid(s) and s.hp>0)
	var gar=L.filter(func(s): return s.has_meta("gar"))
	if gar.is_empty() or not L.any(func(s): return g.warship(s)): return
	var v=0.0
	for s in gar: v+=s.hp+s.sh
	if v>float(g.areas[i].get("gf",force(i)))*.07: return
	for s in gar:
		s.remove_meta("gar")
		s.local=false
		s.tgt=null
		s.order="flee"
		s.fl=g.T+30.0
	g.quiet(Say.one("empty")%Data.AREAS[i].name,"8fd07a")
func camp(i,net):
	var c=Node3D.new()
	net.add_child(c)
	var r=RandomNumberGenerator.new()
	r.seed=7000+i
	var L=[["nemesis",Vector3.ZERO,1.5]]
	if side(i)!=1: L=[["b_fort",Vector3.ZERO,1.5]]
	# what it's for shows in what stands there
	match g.wr.use(i):
		"keep":
			L=[["nemesis" if side(i)==1 else "b_fort",Vector3.ZERO,2.6]]
			for n in 4: L.append(["b_fort",Vector3(cos(n*TAU/4+.4)*64.0,-9.0+7.0*(n%2),sin(n*TAU/4+.4)*64.0),.62])
		"yard":
			# slips round the fort, with ships on them
			for n in 3:
				var b=n*TAU/3+.5
				var p=Vector3(cos(b)*50,-4+n*4,sin(b)*50)
				L.append(["scaffold",p,1.25])
				L.append(["hulk",p+Vector3(0,1,0),.62])
		"works": for n in 3: L.append(["b_pylon",Vector3(cos(n*TAU/3+.4)*31,-2,sin(n*TAU/3+.4)*31),2.2])
		"store": for n in 5: L.append(["b_post",Vector3(cos(n*TAU/5)*38,-6+3*(n%2),sin(n*TAU/5)*38),.9])
		"watch":
			# tall masts and dishes, all turned outward
			for n in 4:
				var b=n*TAU/4+.4
				L.append(["b_pylon",Vector3(cos(b)*32,4,sin(b)*32),2.0])
				L.append(["p_dish",Vector3(cos(b)*32,12,sin(b)*32),7.0])
	for n in 2+int(Data.AREAS[i].t):
		var b=n*TAU/(2+int(Data.AREAS[i].t))+r.randf()*.5
		var p=Vector3(cos(b),r.randf_range(-.18,.18),sin(b))*(r.randf_range(50,76) if g.wr.use(i)!="keep" else r.randf_range(88,118))
		L.append([["b_post","scaffold","b_post"][n%3] if side(i)==1 else ["b_post","hulk","scaffold"][n%3],p,r.randf_range(.8,1.15)])
	var T=Data.THEMES[Data.GAL[Data.gal_of(i)].theme]
	for q in L:
		var m=MeshInstance3D.new()
		m.mesh=City.mesh(q[0]+("_0" if q[0].begins_with("p_") else "_1"))
		if m.mesh==null: continue
		var mt=City.city_mat()
		mt.set_shader_parameter("gain",.8)
		mt.set_shader_parameter("glow",1.6)
		mt.set_shader_parameter("tscale",.12)
		City.skin(m,mt)
		# each galaxy's enemy builds in its own colours
		if T.paint!="" and City.std(m.mesh): m.set_instance_shader_parameter("paint",Color(Color(T.paint),.86))
		m.position=q[1]
		m.scale=Vector3.ONE*q[2]*(.35 if q[0]=="scaffold" else .45 if q[0]=="hulk" else 1.0)
		m.rotation.y=r.randf()*TAU
		c.add_child(m)
	var l=OmniLight3D.new()
	l.light_color=Color(T.glow[0],T.glow[1],T.glow[2]).lerp(Color(1.0,.32,.18),.25)
	l.light_energy=3.0
	l.omni_range=90.0
	l.position=Vector3(0,26,0)
	c.add_child(l)
	return c
func harden(L,v):
	# a few dozen ships is as many as there's room for. past that they're simply better ones
	var have=0.0
	for s in L: have+=s.maxhp+s.maxsh
	if have<=0.0: return
	var k=clampf(v/have,.7,60.0)
	for s in L:
		s.set_meta("hk",k*float(s.get_meta("hk",1.0)))
		g.apply_ship(s)
		s.hp=s.maxhp
		s.sh=s.maxsh
func muster(v):
	var o=[]
	var k=1.0+.13*(g.tier_()-1)
	for q in [["flagship",.25 if v>16000.0 else 0.0],["cruiser",.5],["frigate",.6],["corvette",.8]]:
		var part=v*q[1]
		while part>=Rival.VAL[q[0]]*k and o.size()<34:
			part-=Rival.VAL[q[0]]*k
			v-=Rival.VAL[q[0]]*k
			var alt={flagship=["flagship","carrier"],cruiser=["cruiser","monitor"],frigate=["frigate","destroyer"],corvette=["corvette","dart","lancer"]}[q[0]]
			o.append(alt[0] if randf()<.6 else alt.pick_random())
	while v>60.0 and o.size()<36:
		o.append("fighter")
		v-=90.0
	return o
func seen_from(i):
	# settling a place shows you what lies past it
	var n=0
	for k in Data.lanes(i):
		if g.wd.has(k): continue
		g.wd.open_area(k)
		n+=1
	if n>0 and i!=0: g.quiet("From %s your ships can see %s further on."%[Data.AREAS[i].name,"another place" if n==1 else "%d places"%n],"f2c46d")
func near(i): return Data.lanes(i)
func exposed(i): return near(i).any(func(k): return not g.safe(k))
# ---- the enemy comes back for it
func tick(dt):
	if not Data.big: return
	ct-=dt
	pitch(dt)
	g.wr.tick(dt)
	if on!=null: return fight(dt)
	if ct<=0.0:
		ct=4.0
		retaken()
		grow(4.0)
	next-=dt
	if next>0.0: return
	next=randf_range(420,680)*lerpf(1.0,g.pace,.5)*[1.3,1.0,.85,.7][g.diff]
	if g.rv.over=="peace" or g.gt.f!=null: return
	var L=[]
	for i in g.areas.size():
		if i==0 or not wild(i) or not g.areas[i].won or g.areas[i].get("fallen",false): continue
		var k=Data.gal_of(i)
		if not exposed(i) and (Data.war or gal_quiet(k)): continue
		if not g.wr.sends(i): continue
		if near(i).any(func(q): return role(q)=="bastion") and randf()<.45: continue
		for n in (3 if exposed(i) else 1)*(2 if g.wr.reg(i)>=0 and g.wr.way(g.wr.reg(i))=="bold" else 1): L.append(i)
	if L.is_empty(): return
	var i=L.pick_random()
	var v=force(i)*randf_range(.55,.95)*(1.0+minf(.8,g.T/36000.0))
	if near(i).any(func(q): return role(q)=="bastion"): v*=.75
	v*=g.wr.push(i)
	if g.pe.sworn(Data.gal_of(i)): v*=.8
	on={i=i,v=v,t=150.0,here=false}
	var w=who(i)
	if g.wr.reg(i)>=0:
		if g.wr.mine(g.wr.reg(i),"watch")>0: on.t+=90.0
		var y_=g.wr.from_yard(i)
		if y_>=0:
			g.notify("%s has sent ships out of the yard at %s to take %s back. Strength about %d. You have %s. Take that yard and they'll stop."%[g.wr.lord(g.wr.reg(i)),Data.AREAS[y_].name,Data.AREAS[i].name,int(snappedf(v,50)),g.hud.mmss(on.t)],"ff9a7a")
			g.play("alert")
			return
	g.notify(Say.one("back")%[w,Data.AREAS[i].name,int(snappedf(v,50))],"ff9a7a")
	g.play("alert")
func gal_quiet(k): return g.gal_state(k)==2 and Data.GAL[k].areas.all(func(i): return g.areas[i].won)
func who(i): return "The night" if g.nt.holds(i) else "The Dominion" if side(i)==1 else Data.AREAS[i].foe
func fight(dt):
	var i=int(on.i)
	if not on.here:
		on.t-=dt
		if on.t>0.0: return
		var o=g.cur
		g.wd.enter(i)
		var h=g.wd.hub(i)
		if h==null:
			g.wd.enter(o)
			on=null
			return
		var from=null
		for q in g.portals: if not g.areas[q.to].won: from=q.pos
		if from==null: from=h.position+Vector3(randf_range(-1,1),.05,randf_range(-1,1)).normalized()*330.0
		else: from=from-from.normalized()*24.0
		var crew_=[]
		for cl in muster(on.v):
			var s=g.add_ship(cl,side(i),from+Vector3(randf_range(-22,22),randf_range(-8,8),randf_range(-22,22)))
			s.home=from
			s.order="raid"
			s.guard=h
			s.goal=h.position
			s.fl=g.T+400.0
			s.set_meta("fr",1)
			if side(i)==1: s.title="Dominion "+Data.SHIP[cl].name.to_lower()
			crew_.append(s)
		harden(crew_,on.v)
		on.here=true
		on.t=0.0
		g.alert_p=h.position
		g.alert_t=g.T
		g.alert_a=i
		g.notify(Say.one("there")%Data.AREAS[i].name,"ff7a5c")
		g.play("alert")
		g.wd.enter(o)
		return
	on.t+=dt
	var h=g.wd.hub(i)
	if h==null or h.dead or h.hp<=0: return fall(i)
	if not g.wd.W.has(i):
		on=null
		return
	var L=(g.ships if i==g.cur else g.wd.W[i].ships).filter(func(s): return is_instance_valid(s) and s.hp>0 and s.has_meta("fr"))
	for s in L:
		if s.order in ["idle","flee"] and on.t<420.0:
			s.order="raid"
			s.guard=h
			s.goal=h.position
	if L.is_empty() or on.t>540.0:
		for s in L: s.order="flee"; s.fl=g.T+30.0; s.local=false
		on=null
		beaten+=1
		var pay=int(snappedf(180.0*Data.PAY[Data.AREAS[i].t]*pow(Data.COST[Data.AREAS[i].t],.7)*(1.0+.02*beaten),10))
		g.res.cr+=pay
		g.areas[i].rx=float(g.areas[i].get("rx",0.0))+260.0
		g.notify(Say.one("held")%[Data.AREAS[i].name,pay],"8fd07a")
		g.play("good")
		g.gr.gain("voss",14)
func fall(i):
	# every lamp goes out. the bubbles are still there, dark, if you can come back for them
	if on!=null and int(on.i)==i: on=null
	fell+=1
	var o=g.cur
	g.wd.enter(i)
	for c in g.mine():
		c.dead=true
		c.hp=0.0
		c.queue=[]
	# whoever was raiding the place is part of what holds it now, or nobody would know they were there
	for s in g.ships:
		if s.has_meta("fr") or s.side in [1,2] and s.boss==null and not s.has_meta("host") and not s.has_meta("gar"):
			if s.has_meta("fr"): s.remove_meta("fr")
			s.set_meta("gar",1)
			s.local=true
			s.order="idle"
			s.tgt=null
			s.home=s.position
	no_nests()
	g.areas[i].won=false
	g.areas[i].fallen=true
	g.cw.broke(i)
	g.nt.broke(i)
	g.areas[i].rk=maxi(1,int(g.areas[i].get("rk",1))-1)
	g.areas[i].rx=RX[g.areas[i].rk]
	g.wd.sums(i)
	g.wd.store()
	g.wd.enter(o)
	g.hud.big("%s has fallen"%Data.AREAS[i].name)
	g.notify("%s %s %s now. Beat them there and its lamps can be lit again."%[who(i),"has" if g.nt.holds(i) else "hold",Data.AREAS[i].name],"b79dff" if g.nt.holds(i) else "ff7a5c")
	g.play("alert")
	g.gr.changed()
func retaken():
	for i in g.areas.size():
		var a=g.areas[i]
		if not a.get("fallen",false) or not g.wd.W.has(i) or garrison(i)>0.0: continue
		var o=g.cur
		g.wd.enter(i)
		a.erase("fallen")
		a.won=true
		a.sup=g.T+300.0
		for c in g.mine():
			c.dead=false
			g.apply_city(c)
			c.hp=c.maxhp*.45
		g.wd.sums(i)
		g.wd.store()
		g.wd.enter(o)
		g.hud.big("%s is yours again"%Data.AREAS[i].name)
		g.notify(Say.one("relit")%Data.AREAS[i].name,"f2c46d")
		g.play("victory")
		g.gr.changed()
# ---- ranks and roles
func rank(i): return clampi(int(g.areas[i].get("rk",1)),1,6) if g.areas[i].won else 0
func role(i): return str(g.areas[i].get("role","")) if i>=0 and g.areas[i].won else ""
func grow(dt):
	for i in g.areas.size():
		var a=g.areas[i]
		if i==0 or not a.won or int(a.n)<=0: continue
		a.rx=float(a.get("rx",0.0))+dt*.5*minf(12.0,a.n)*(1.0 if g.wd.supplied(i) else .25)
		var k=int(a.get("rk",1))
		if k<6 and a.rx>=RX[k+1]*lerpf(1.0,g.pace,.7) and int(a.n)>=NB[k+1]:
			a.rk=k+1
			# the first few of each are explained. after that it's said across the screen only where you're looking, or when there's something to decide
			var had=int(g.stats_.get("rank%d"%(k+1),0))
			g.stats_["rank%d"%(k+1)]=had+1
			var t="%s is a %s now."%[Data.AREAS[i].name,RANK[k+1]]
			if had<3: t+=" It has room for another bubble, and everything there works 5% faster."
			if k+1==3: t+=" Decide what it's for, under Empire."
			elif k+1==5 and role(i)!="": t+=" What it does, it does twice as well."
			if had<3 or k+1==3 or i==g.view:
				g.notify(t,"f2c46d")
				g.play("work")
			else: g.quiet(t,"f2c46d")
			g.gr.changed()
func open_role(i): return i!=0 and rank(i)>=3 and role(i)==""
func waiting(): 
	var n=0
	for i in g.areas.size(): if open_role(i): n+=1
	return n
func set_role(i,k):
	if not open_role(i): return
	g.areas[i].role=k
	g.notify("%s is %s now."%[Data.AREAS[i].name,ROLE[k].n],"f2c46d")
	g.play("victory")
	g.gr.changed()
func deg(i): return 2.0 if rank(i)>=5 else 1.0
func out(i,k):
	# what a place's rank and role do to what it makes, and what its neighbours' roles do
	var hit_=g.plo.out(i)*g.asm.spirit(Data.gal_of(i))
	if i==0:
		var m0=1.0
		for q in near(0): if role(q)=="works": m0+=.08*deg(q)
		return (m0+(g.sd.bonus(0,k) if not g.sd.S.is_empty() else 0.0))*maxf(.35,hit_)
	var m=1.0+.05*(rank(i)-1)
	var r=role(i)
	if r=="works" and k!="cr" and k!="rp": m+=.25*deg(i)
	elif r=="granary" and k in ["food","water"]: m+=.70*deg(i)
	elif r=="market" and k=="cr": m+=.50*deg(i)
	elif r=="academy" and k=="rp": m+=.60*deg(i)
	for q in near(i): if role(q)=="works": m+=.08*deg(q)
	return (m+(g.wr.works(i,k) if Data.war else 0.0)+(g.sd.bonus(i,k) if not g.sd.S.is_empty() else 0.0))*hit_
func mood(i):
	var m=0.0
	for q in near(i): if role(q)=="granary": m+=7.0*deg(q)
	return minf(14.0,m)
func tough(i): return 1.0+.06*maxf(0.0,rank(i)-1)+(.5*deg(i) if role(i)=="bastion" else 0.0) if i!=0 else 1.0
func count(k):
	var n=0.0
	for i in g.areas.size(): if role(i)==k: n+=deg(i)
	return n
func ground():
	# how much frontier you hold. it's what a fleet is raised from
	var n=0
	for i in g.areas.size(): if wild(i) and g.areas[i].won: n+=1
	return n
func gifts(): return {xp=.04*count("academy")}
func line(i):
	if on!=null and int(on.i)==i: return "Attack in %s, strength about %d"%[g.hud.mmss(on.t),int(on.v)] if not on.here else "Under attack now"
	return ""
