class_name Saga
extends RefCounted
# the longer stories: what each of the crew is carrying, captains who come back with a grudge, weather, and deeds. the words are in stories.gd
var g
var crew={}          # who -> {s: chapter, w: "wait"|"card"|"task"|"end", b: count when the task began, nt: earliest next, gift: which ending}
var capt={}          # kind of enemy -> {m: times met, dead, nt: earliest next, loot: stolen credits}
var here=null        # the captain out now {th,s,a,left}
var deeds={}
var sky=null         # {k,a,t,T,warned}
var sky_t=700.0
var rocks=[]         # meteors {n,p,v,c,w}
var veils=[]
var fest=null         # {c,t,T,big,k,n,nx}
var fest_t=900.0
var lamps=[]
var acc=0.0
var fire_m=null
var spark_m=null
var back_t=0.0
func reset():
	clear_sky()
	crew={}
	capt={}
	here=null
	deeds={}
	sky=null
	sky_t=700.0
	back_t=0.0
	dark_down()
	fest=null
	fest_t=900.0
func dump(): return {crew=crew,capt=capt,deeds=deeds,sk=sky_t,ft=fest_t}
func undump(d):
	reset()
	if d.is_empty():
		# an older game: count what's already been done without paying for it all at once
		for q in Stories.DEEDS:
			if count(q[0])>=q[3]: deeds[q[0]]=1
		return
	crew=d.get("crew",{})
	capt=d.get("capt",{})
	deeds=d.get("deeds",{})
	sky_t=d.get("sk",700.0)
	fest_t=d.get("ft",900.0)
	for k in crew: crew[k].s=int(crew[k].s)
# ------------------------------------------------------------ the crew's own stories
func tally(k):
	match k:
		"kills": return g.stats_.kills
		"found": return g.stats_.found
		"wrecks": return g.stats_.get("wrecks",0)
		"deals": return g.eco.done_n
		"study": return g.tech.size()+g.gr.pick.size()
		"built": return g.stats_.built
		"gates": return g.stats_.get("gates",0)
		"flown": return int(g.jb.c.flown)
	return 0
func task_of(k):
	var q=crew.get(k); if q==null or q.w!="task": return null
	var t=Stories.CREW[k].ch[q.s].task
	return {d=t.d,n=mini(t.n,int(tally(t.k)-q.b)),of=t.n}
func line(k):
	# one line for the People panel
	var q=crew.get(k); if q==null: return ""
	var S=Stories.CREW[k]
	if q.w=="end": return "%s: told to the end. Kept for good: %s."%[S.n,g.gr.fx_text(S.ch[-1].o[int(q.gift)].gift)]
	var t=task_of(k)
	if t!=null: return "%s, part %d of %d. %s %d of %d."%[S.n,q.s+1,S.ch.size(),t.d,t.n,t.of]
	return "%s, part %d of %d. %s"%[S.n,q.s+1,S.ch.size(),"There's something they want to tell you, under Missions." if q.w=="card" else "They'll come to you when they're ready."]
func crew_tick():
	for k in g.crew:
		if not Stories.CREW.has(k): continue
		if not crew.has(k): crew[k]={s=0,w="wait",b=0,nt=g.T+240.0*g.pace,gift=-1}
		var q=crew[k]
		if q.w=="task":
			var t=task_of(k)
			if t.n>=t.of:
				q.s+=1
				q.w="wait"
				q.nt=g.T+90.0
				g.quiet("%s has news for you."%Data.CREW[k].name,"f2c46d")
		elif q.w=="card" and not g.bd.has("saga_"+k):
			q.w="wait"
			q.nt=g.T+300.0
		elif q.w=="wait" and g.T>float(q.nt) and g.crew[k]>mini(q.s,2)*int(q.s>0) and g.bd.items.size()<5 and not g.bd.items.any(func(x): return str(x.e.get("id","")).begins_with("saga_")):
			card(k)
func card(k):
	var q=crew[k]
	var C=Stories.CREW[k].ch[q.s]
	var o=[]
	for i in C.o.size():
		var x=C.o[i].duplicate(true)
		if not x.has("fx"): x.fx={}
		if x.has("gift"): x.l+="  (%s, for good)"%g.gr.fx_text(x.gift)
		x.erase("gift")
		x.saga=[k,q.s,i]
		o.append(x)
	var e=g.scaled({id="saga_"+k,face=k,h=C.h,t=C.t,o=o})
	q.w="card"
	g.bd.add("crew",e,g.seat(),1200.0)
	g.quiet("%s would like a word. See Missions."%Data.CREW[k].name,"f2c46d",true)
	g.hud.toast("%s would like a word."%Data.CREW[k].name,"f2c46d")
	g.play("event")
func choose(a):
	# called when an answer from one of these stories is given
	var k=str(a[0])
	var s=int(a[1])
	var i=int(a[2])
	var q=crew.get(k); if q==null or q.s!=s: return
	var C=Stories.CREW[k].ch[s]
	g.gr.gain(k,20)
	if C.has("task"):
		q.w="task"
		q.b=tally(C.task.k)
		g.quiet("%s: %s"%[Data.CREW[k].name,C.task.d],"9fd8ff",true)
	else:
		q.w="end"
		q.gift=i
		g.gr.changed()
		g.hud.big(Stories.CREW[k].n)
		g.play("victory")
func gifts():
	var o={}
	for k in crew:
		if crew[k].w!="end": continue
		var x=Stories.CREW[k].ch[-1].o[int(crew[k].gift)].gift
		for f in x: o[f]=o.get(f,0.0)+x[f]
	return o
func told():
	var n=0
	for k in crew: n+=int(crew[k].w=="end")
	return n
# ------------------------------------------------------------ captains with a grudge
func bounty(th): return int(snappedf(500.0*Data.PAY[g.tier_()]*(1.0+int(capt.get(th,{}).get("m",0))*.6)*pow(g.cost_k(),.6),10.0))
func join_raid(from,tg,road):
	var th=g.theme_here()
	if here!=null or not Stories.CAPT.has(th) or g.gt.f!=null: return
	if not capt.has(th): capt[th]={m=0,dead=false,nt=0.0,loot=0.0}
	var c=capt[th]
	if c.dead or g.T<float(c.nt) or g.T<1300.0*g.pace or randf()>.4: return
	arrive(th,from,tg,road)
func arrive(th,from,tg,road=null,again=false):
	var K=Stories.CAPT[th]
	if not capt.has(th): capt[th]={m=0,dead=false,nt=0.0,loot=0.0}
	var c=capt[th]
	if not again: c.m=int(c.m)+1
	var s=g.add_ship(K.c,2,from+Vector3(0,7,0),K.get("hush",false))
	s.title=K.n
	s.set_meta("capt",th)
	var up=1.0+.35*(int(c.m)-1)
	s.maxhp*=K.hp*up
	s.hp=s.maxhp*(.5 if again else 1.0)
	s.maxsh*=1.4*up
	s.sh=s.maxsh
	s.dmgk*=K.dmg*(1.0+.15*(int(c.m)-1))
	s.spdk*=K.sp
	s.vis=1.3
	s.mi.scale*=1.3
	if K.col!="": s.repaint(K.col)
	s.home=from
	s.order="raid"
	s.guard=tg
	s.road=road
	s.fl=g.T+110.0
	s.goal=tg.position if tg!=null else road.pts[road.pts.size()/2] if road!=null else Vector3.ZERO
	s.loot=g.hg.roll(clampi(g.tier_()+1,1,6),.5,true)
	s.set_meta("again",again)
	here={th=th,s=s,a=g.cur,left=false}
	g.alert_p=from
	g.alert_t=g.T
	g.alert_a=g.cur
	if again:
		g.notify("%s has got up again."%K.n,"9fe8b0")
		return
	if g.cur==g.view: g.hud.big(K.n)
	g.notify("%s is here, in %s. %s"%[K.n,Data.AREAS[g.cur].name,K.say[mini(int(c.m),3)-1]],"ffb08a")
	g.play("alert")
	g.hud.ring_tab()
func ai(s,dt):
	# called from foe_ai for a captain's ship. true means the usual habits don't apply this moment
	var th=str(s.get_meta("capt"))
	var c=capt[th]
	var t=float(s.get_meta("ct",6.0))-dt
	if s.order!="flee" and s.hp<s.maxhp*.38 and int(c.m)<3:
		s.order="flee"
		s.tgt=null
		s.road=null
		s.local=true
		s.fl=g.T+20.0
		s.goal=s.home+(s.home-g.seat().position).normalized()*80.0
		s.spdk*=1.5
		here.left=true
		g.notify("%s is running for it. %s"%[Stories.CAPT[th].n,Stories.CAPT[th].run[mini(int(c.m),2)-1]],"ffb08a")
	match th:
		"raiders":
			if t<=0.0:
				t=5.0
				for b in g.mine():
					if b.dead or b.position.distance_to(s.position)>b.radius()+34.0: continue
					var x=minf(g.res.cr*.03,90.0*Data.PAY[g.tier_()])
					if x>=1.0:
						g.res.cr-=x
						c.loot=float(c.loot)+x
						if g.cur==g.view: g.hud.float_text(b.position,"-%d credits"%x,Color("ff9a7a"))
					break
		"machines":
			if t<=0.0:
				t=9.0
				s.sh=s.maxsh
				if g.cur==g.view: g.ring(s.position,s.size())
		"swarm":
			if t<=0.0:
				t=11.0
				if g.ships.filter(func(x): return x.side==2 and x.cls=="fighter").size()<16:
					for i in 2:
						var q=g.add_ship("fighter",2,s.position+Vector3(randf_range(-6,6),randf_range(-3,3),randf_range(-6,6)))
						q.order="raid"
						q.guard=s.guard
						q.road=s.road
						q.home=s.home
						q.title="Brood"
		"shard":
			if t<=0.0 and s.order!="flee":
				t=8.0
				var at=s.tgt.position if s.tgt!=null and is_instance_valid(s.tgt) else s.position
				if g.cur==g.view: g.ring(s.position,9.0)
				s.position=at+Vector3(randf_range(-1,1),randf_range(-.3,.3),randf_range(-1,1)).normalized()*34.0
				if g.cur==g.view: g.ring(s.position,9.0)
		"abyss":
			if t<=0.0:
				s.cloak=not s.cloak and s.order!="flee"
				t=4.5 if s.cloak else 10.0
				if not s.cloak: s.set_meta("amb",1)
				if g.cur==g.view: g.boom(s.position,1.6,true)
		"dominion":
			if t<=0.0:
				t=6.0
				if g.cur==g.view: g.ring(s.position,30.0)
				for o in g.ships:
					if o.side==2 and o!=s and o.hp>0 and o.position.distance_to(s.position)<70.0: o.hp=minf(o.maxhp,o.hp+o.maxhp*.10)
	s.set_meta("ct",t)
	return false
func fell(s):
	# a captain's ship has been destroyed
	var th=str(s.get_meta("capt"))
	var K=Stories.CAPT[th]
	var c=capt[th]
	if th=="undead" and not s.get_meta("again",false):
		here=null
		var p=s.position
		var a=g.cur
		back_t=g.T+5.0
		here={th=th,s=null,a=a,left=false,p=p,tg=s.guard,rise=true}
		g.quiet("The wreck is still lit. Watch it.","9fe8b0")
		return
	c.dead=true
	here=null
	var pay=bounty(th)+int(float(c.loot))
	g.res.cr+=pay
	g.res.rp+=int(120*Data.PAY[g.tier_()])
	g.stats_.capts=int(g.stats_.get("capts",0))+1
	g.gr.gain("voss",30)
	g.hud.big("%s is finished"%K.n)
	g.notify("%s +%d credits%s, and what's left of the ship."%[K.end,pay,", with everything that was taken" if float(c.loot)>1.0 else ""],"f2c46d")
	g.play("victory")
func capt_tick():
	if here==null: return
	if here.get("rise",false):
		if g.T<back_t: return
		var h=here
		here=null
		if not g.wd.has(h.a): return
		var o=g.cur
		g.wd.enter(h.a)
		arrive(h.th,h.p,h.tg if h.tg!=null and is_instance_valid(h.tg) else g.seat(),null,true)
		g.wd.enter(o)
		return
	if is_instance_valid(here.s) and here.s.hp>0: return
	# gone, and not by your hand
	var c=capt[here.th]
	if not c.dead:
		c.nt=g.T+randf_range(800,1300)*lerpf(1.0,g.pace,.5)
		if not here.left: g.quiet("%s has gone home, and will be back."%Stories.CAPT[here.th].n,"ffb08a")
	here=null
func wanted():
	# for the missions panel: everyone met and not yet caught
	var o=[]
	for th in capt:
		if int(capt[th].m)<1 or capt[th].dead: continue
		var K=Stories.CAPT[th]
		o.append({n=K.n,d=K.d,th=th,here=here!=null and here.th==th and not here.get("rise",false),s="Met %d time%s. Bounty: %d credits%s."%[capt[th].m,"" if int(capt[th].m)==1 else "s",bounty(th),", and the %d they took"%capt[th].loot if float(capt[th].loot)>1.0 else ""]})
	return o
# ------------------------------------------------------------ weather
func sky_tick(dt):
	if sky==null:
		sky_t-=dt
		if sky_t>0.0: return
		sky_t=randf_range(560,900)*lerpf(1.0,g.pace,.4)
		var L=g.wd.live().filter(func(i): return g.wd.hub(i)!=null)
		if L.is_empty() or g.gt.f!=null: return
		start(["meteors","storm","lights"].pick_random(),g.view if g.view in L and randf()<.7 else L.pick_random())
		return
	if sky.warn>0.0:
		sky.warn-=dt
		if sky.warn<=0.0 and sky.a==g.view: g.hud.big(Stories.SKY[sky.k].n)
		return
	sky.t+=dt
	if sky.t>=sky.T:
		if sky.k=="meteors" and rocks.any(func(q): return q.live): return
		finish()
func start(k,a,warn=25.0):
	clear_sky()
	sky={k=k,a=a,t=0.0,T={meteors=36.0,storm=70.0,lights=90.0}[k],warn=warn,nx=0.0,n=0,hit=0,shot=0}
	g.notify(Stories.SKY[k].warn%Data.AREAS[a].name,"8fe0d4" if k=="lights" else "ffb08a")
	g.play("good" if k=="lights" else "sonar")
func on(k,a): return sky!=null and sky.k==k and sky.a==a and sky.warn<=0.0
func finish():
	var k=sky.k
	var a=sky.a
	var say=Stories.SKY[k].over
	if k=="meteors":
		var o=g.cur
		g.wd.enter(a)
		if sky.shot>0: say+=" %d shot down."%sky.shot
		if sky.hit>0: say+=" %d got through."%sky.hit
		# one of them stays: something to mine
		var h=g.seat()
		for tr in 30:
			var b=randf()*TAU
			var p=h.position+Vector3(cos(b),randf_range(-.2,.2),sin(b))*randf_range(120,200)
			if g.cities.any(func(c): return c.position.distance_to(p)<c.radius()+26.0) or g.portals.any(func(c): return c.pos.distance_to(p)<80.0): continue
			var v=float(int(900*Data.PAY[g.tier_()]))
			g.make_dep(["ore","metal","crystal"].pick_random(),p,v,v)
			say+=" One of them has settled near %s, and it's worth mining."%h.title
			break
		g.wd.enter(o)
	sky=null
	clear_sky()
	g.notify(say,"9fd8ff")
	g.gr.changed()
func clear_sky():
	for q in rocks:
		if is_instance_valid(q.n): q.n.queue_free()
	rocks=[]
	for q in veils:
		if is_instance_valid(q): q.queue_free()
	veils=[]
func step(dt):
	# every frame, for whatever is falling or glowing. runs with the weather's own area in hand
	fest_step(dt)
	if sky==null or sky.warn>0.0 or not g.wd.has(sky.a): return
	var o=g.cur
	g.wd.enter(sky.a)
	match sky.k:
		"meteors": fall(dt)
		"storm":
			for s in g.ships:
				if s.maxsh>0 and s.boss==null and s.sh>s.maxsh*.45: s.sh=maxf(s.maxsh*.45,s.sh-s.maxsh*.12*dt)
		"lights": glow()
	g.wd.enter(o)
func fall(dt):
	sky.nx-=dt
	var M=g.mine().filter(func(c): return not c.dead)
	if sky.nx<=0.0 and sky.t<sky.T and M.size()>0:
		sky.nx=randf_range(1.6,3.2)/(1.0+.06*minf(M.size(),12.0))
		var c=M.pick_random()
		var from=(Vector3(.8,.75,-.5)+Vector3(randf_range(-.25,.25),randf_range(-.2,.2),randf_range(-.25,.25))).normalized()
		var n=null
		var sz=randf_range(1.2,2.6)
		if g.cur==g.view:
			n=Node3D.new()
			g.net.add_child(n)
			var m=MeshInstance3D.new()
			m.mesh=City.mesh("rock%d_0"%(randi()%3))
			var mt=City.city_mat()
			mt.set_shader_parameter("tscale",.3)
			mt.set_shader_parameter("gain",.8)
			m.material_override=mt
			m.scale=Vector3.ONE*sz*2.2/maxf(.1,m.mesh.get_aabb().size.length()*.5)
			n.add_child(m)
			# a tail of fire, so you see it coming
			for k in 2:
				var f=MeshInstance3D.new()
				f.mesh=Ship.plume_mesh()
				if fire_m==null:
					fire_m=ShaderMaterial.new()
					fire_m.shader=load("res://shaders/plume.gdshader")
					fire_m.set_shader_parameter("col",Vector3(1.0,.38,.08))
					fire_m.render_priority=1
				f.material_override=fire_m
				f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				f.scale=Vector3.ONE*sz*Vector3(1.0,1.0,11.0) if k==0 else Vector3.ONE*sz*Vector3(.55,.55,6.0)
				f.set_instance_shader_parameter("thrust",1.0)
				n.add_child(f)
			n.position=c.position+from*230.0
			n.basis=Basis.looking_at(from,Vector3.UP)
		rocks.append({n=n,p=c.position+from*230.0,v=-from*randf_range(26,36),c=c,w=Vector3(randf(),randf(),randf()),live=true,sz=sz})
	for q in rocks:
		if not q.live: continue
		q.p+=q.v*dt
		if q.n!=null and is_instance_valid(q.n):
			q.n.position=q.p
			q.n.get_child(0).rotation+=q.w*dt*2.0
		# anything armed within reach gets a shot at it
		var gun=null
		if randf()<dt*1.5:
			for s in g.ships:
				if s.side==0 and s.hp>0 and Data.SHIP[s.cls].dmg>0 and s.position.distance_to(q.p)<s.rng()+14.0:
					gun=s.position
					break
			if gun==null:
				for c in g.cities:
					if c.owner_id!=0 or c.dead: continue
					var r=c.radius()+(52.0 if c.kind=="military" else 40.0 if g.bl.guns(c).size()>0 else 0.0)
					if r>c.radius() and c.position.distance_to(q.p)<r:
						gun=c.position
						break
		if gun!=null:
			q.live=false
			sky.shot+=1
			g.stats_.meteors=int(g.stats_.get("meteors",0))+1
			var ore=int(12*Data.PAY[g.tier_()]*q.sz)
			g.res.ore+=ore
			if g.cur==g.view:
				g.bolts.append({p=gun,v=(q.p-gun).normalized()*110.0,l=gun.distance_to(q.p)/110.0,t=null,d=0.0,s=null,k=1.2,c=Color(1.0,.8,.4,1)})
				g.boom(q.p,q.sz*2.2)
				g.wreckage(q.p,q.sz*4.0,q.v*.3,-1)
				g.hud.float_text(q.p,"+%d ore"%ore,Color(Data.RCOL.ore))
		elif not is_instance_valid(q.c) or q.p.distance_to(q.c.position)<q.c.radius()+.5:
			q.live=false
			if is_instance_valid(q.c):
				sky.hit+=1
				g.hurt(q.c,q.c.maxhp*.035*q.sz,null)
				if g.cur==g.view: g.boom(q.p,q.sz*2.6)
		if not q.live and q.n!=null and is_instance_valid(q.n): q.n.queue_free()
func glow():
	if g.cur!=g.view:
		for q in veils:
			if is_instance_valid(q): q.visible=false
		return
	if veils.is_empty():
		var c=g.seat().position
		for i in 16:
			var n=MeshInstance3D.new()
			var q=QuadMesh.new()
			q.size=Vector2(2,2)
			n.mesh=q
			var m=ShaderMaterial.new()
			m.shader=load("res://shaders/veil.gdshader")
			m.set_shader_parameter("col",[Vector3(.12,.85,.5),Vector3(.2,.55,1.0),Vector3(.6,.25,.95)][i%3])
			m.set_shader_parameter("seed",randf()*60.0)
			m.render_priority=-3
			n.material_override=m
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var b=i*TAU/16.0+randf_range(-.15,.15)
			var d=randf_range(330,470)
			g.net.add_child(n)
			n.position=c+Vector3(cos(b)*d,randf_range(60,130),sin(b)*d)
			n.look_at_from_position(n.position,Vector3(c.x,n.position.y,c.z),Vector3.UP)
			n.scale=Vector3(randf_range(120,190),randf_range(70,120),1.0)
			veils.append(n)
	var k=clampf(minf(sky.t,sky.T-sky.t)/8.0,0.0,1.0)
	for q in veils:
		if is_instance_valid(q):
			q.visible=true
			q.material_override.set_shader_parameter("k",k)
func out_k(c):
	# what the weather does to a bubble's work
	if on("storm",g.cur) and c.kind=="energy": return 1.6
	if on("lights",g.cur) and c.kind=="research": return 1.35
	return 1.0
func mood(): return 14.0 if on("lights",g.cur) else 0.0
func words():
	# a short line at the top of the screen while there's weather where you're looking
	if g.bj.on!=null: return g.bj.words()
	if sky==null or sky.a!=g.view: return ""
	var S=Stories.SKY[sky.k]
	if sky.warn>0.0: return "%s in %d"%[S.n,ceili(sky.warn)]
	if sky.k=="meteors": return "%s: %d shot down, %d got through"%[S.n,sky.shot,sky.hit]
	return "%s: %s left"%[S.n,g.hud.mmss(maxf(0.0,sky.T-sky.t))]
# ------------------------------------------------------------ festivals
func fest_tick(dt):
	if fest!=null:
		fest.t+=dt
		if fest.t<fest.T: return
		var c=g.wd.city(fest.c)
		if c!=null: g.quiet("%s is over in %s. People are sweeping up, slowly."%[Stories.FEST[fest.k].n,c.title],"ffd9a0")
		fest=null
		dark_down()
		return
	fest_t-=dt
	if fest_t>0.0: return
	fest_t=randf_range(1100,1700)*lerpf(1.0,g.pace,.4)
	if g.bd.items.size()>=5 or g.bd.has("fest"): return
	var L=g.wd.bubbles().filter(func(c): return not c.dead and Stories.FEST.has(c.kind) and c.hp>c.maxhp*.5)
	if L.size()<3: return
	invite(L.pick_random())
func invite(c):
	var F=Stories.FEST[c.kind]
	var e=g.scaled({id="fest",who="gov",h=F.n,t=F.t,o=[{l="Do it properly",c={cr=140,food=40},fx={mood=10,rel=3},r=F.big},{l="Keep it small",fx={mood=5},r=F.small},{l="Not this year",fx={mood=-3},r="They say they understand. They take the bunting down very carefully, for next time."}]})
	for i in 2: e.o[i].fest=[c.id,1-i]
	g.bd.add("event",e,c,700.0)
	g.quiet("%s, in %s. See Missions."%[F.n,c.title],"ffd9a0",true)
func hold(a):
	var c=g.wd.real(g.wd.city(int(a[0])))
	if c==null: return
	dark_down()
	fest={c=c.id,t=0.0,T=150.0 if int(a[1])==1 else 90.0,big=int(a[1])==1,k=c.kind,n=0,nx=1.0}
	if fest.big: g.boosts.append([1.08,150.0])
	if g.wd.area_of(c)==g.view:
		g.select(c)
		g.hud.big(Stories.FEST[c.kind].n)
	g.play("victory" if fest.big else "good")
func fest_k(c):
	# the city holding it, and every city of the same kind while a proper one lasts
	if fest==null: return 1.0
	return 1.25 if c.id==fest.c else 1.1 if fest.big and c.kind==fest.k else 1.0
func dark_down():
	for q in lamps:
		if is_instance_valid(q.n): q.n.queue_free()
	lamps=[]
func fest_step(dt):
	if fest==null: return
	var c=null
	for x in g.cities:
		if x.id==fest.c: c=x
	if c==null or g.cur!=g.view or g.cam.global_position.distance_to(c.global_position)>900.0:
		if lamps.size()>0: dark_down()
		return
	# lanterns drift up inside the glass
	if lamps.is_empty():
		for i in 46 if fest.big else 18:
			var n=MeshInstance3D.new()
			n.mesh=City.mesh("p_lantern_0")
			City.skin(n,City.mvm(0))
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c.add_child(n)
			var a=randf()*TAU
			lamps.append({n=n,a=a,r=sqrt(randf())*6.4,y=randf(),v=randf_range(.018,.04),s=randf_range(.8,1.5)})
	for q in lamps:
		if not is_instance_valid(q.n): continue
		q.y=fposmod(q.y+q.v*dt,1.0)
		q.a+=dt*.05
		var y=lerpf(-1.0,7.6,q.y)
		var r=minf(q.r,sqrt(maxf(.5,78.0-y*y)))
		q.n.position=Vector3(cos(q.a)*r,y,sin(q.a)*r)
		q.n.scale=Vector3.ONE*q.s*clampf(minf(q.y,1.0-q.y)*8.0,.01,1.0)
	# and fireworks outside it
	fest.nx-=dt
	if fest.nx>0.0 or fest.t>fest.T-6.0: return
	fest.nx=randf_range(.5,1.3) if fest.big else randf_range(1.8,3.4)
	var b=randf()*TAU
	var R=c.radius()
	firework(c.position+Vector3(cos(b)*R*randf_range(.5,1.3),R*randf_range(1.25,1.9),sin(b)*R*randf_range(.5,1.3)),R*randf_range(.45,.8),Color(Stories.FEST[fest.k].col.pick_random()))
	if g.cam.global_position.distance_to(c.position)<260.0 and randf()<.4: g.play("boom")
func firework(p,r,col):
	var e=GPUParticles3D.new()
	var m=ParticleProcessMaterial.new()
	m.spread=180.0
	m.direction=Vector3.UP
	m.gravity=Vector3(0,-r*.22,0)
	m.initial_velocity_min=r*.75
	m.initial_velocity_max=r*1.05
	m.damping_min=r*.35
	m.damping_max=r*.5
	m.scale_min=r*.06
	m.scale_max=r*.13
	var t=GradientTexture1D.new()
	var k=Gradient.new()
	col=Color(col.r*col.r,col.g*col.g,col.b*col.b)
	k.set_color(0,Color(col.r,col.g,col.b,1.0))
	k.add_point(.55,Color(col.r*.8,col.g*.8,col.b*.8,.8))
	k.set_color(k.get_point_count()-1,Color(col.r*.3,col.g*.2,col.b*.2,0.0))
	t.gradient=k
	m.color_ramp=t
	e.process_material=m
	if spark_m==null:
		City.statics()
		spark_m=QuadMesh.new()
		var q=City.smoke_mat.duplicate()
		q.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		q.proximity_fade_enabled=false
		q.billboard_keep_scale=true
		q.albedo_color=Color(1.25,1.25,1.25)
		spark_m.material=q
	e.draw_pass_1=spark_m
	e.amount=70
	e.lifetime=1.9
	e.one_shot=true
	e.explosiveness=1.0
	e.position=p
	g.net.add_child(e)
	e.emitting=true
	g.get_tree().create_timer(3.0).timeout.connect(e.queue_free)
# ------------------------------------------------------------ deeds
func count(id):
	var S=g.stats_
	match str(id).left(1):
		"b": return g.total_bubbles()
		"k": return S.kills
		"f": return S.found
		"w": return S.get("wrecks",0)
		"r": return S.get("saved",0)
		"n": return S.get("nests",0)
		"g": return S.get("gates",0)
		"c": return g.eco.done_n
		"l":
			var lv=0
			for c in g.wd.bubbles():
				if c.kind=="home": lv=maxi(lv,c.level)
			return lv
		"p": return g.rl.owned()
		"s": return g.st.found.size()
		"y": return int(g.jb.c.flown)
		"m": return S.get("meteors",0)
		"x": return S.get("capts",0)
		"t": return told()
		"j": return g.bj.total()
		"v": return g.vy.spared
		"h": return g.nb.told()
	return 0
func deed_tick():
	for q in Stories.DEEDS:
		if deeds.has(q[0]) or count(q[0])<q[3]: continue
		deeds[q[0]]=1
		var tier=0
		for k in 5:
			if g.gal_known(k): tier=k
		var pay=int(q[4]*(1.0+.25*tier))
		g.res.cr+=pay
		g.notify("Deed: %s. %s +%d credits."%[q[1],q[2],pay],"f2c46d")
		g.play("good")
		return
# ------------------------------------------------------------ the clock
func tick(dt):
	sky_tick(dt)
	fest_tick(dt)
	capt_tick()
	acc+=dt
	if acc<2.0: return
	acc=0.0
	crew_tick()
	deed_tick()
