extends Node3D
static var SAVE="user://test_save.json" if OS.has_environment("TS_TEST") else "user://terrashell_claude.json"
static var PREV="user://test_save_previous.json" if OS.has_environment("TS_TEST") else "user://terrashell_claude_previous.json"
func shelve():
	if started:
		save()
	keep_prev()
func keep_prev():
	# a new game never eats the old one: it is moved aside first
	if FileAccess.file_exists(SAVE):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE),ProjectSettings.globalize_path(PREV))
var res={}
var rate={}
var cities=[]
var ships=[]
var signals=[]
var links=[]
var tech={}
var crew={}
var journal=[]
var factions=[]
var price={}
var T=0.0
var speed=1.0
var started=false
var nid=1
var rp_target=""
var known_nem=false
var nem={power=0.0,next=240.0,raid=600.0,res=0.0}
var won=false
var stats_={kills=0,lost=0,built=0,found=0}
var cam:Camera3D
var ct=Vector3.ZERO
var cd=34.0
var cyaw=0.0
var cpitch=.44
var ct_g=Vector3.ZERO
var cd_g=34.0
var cy_g=0.0
var cp_g=.5
var pilot=null
var pv=Vector2.ZERO
var throttle=0.0
var pcam=Basis.IDENTITY
var shake=0.0
var follow=null
var sel_city=null
var sel=[]
var drag0=null
var orbit=false
var rmb0=Vector2.ZERO
var rmbm=0.0
var hud
var env:Environment
var skym
var pad=Pad.new()
var wk=Wake.new()
var sg=Saga.new()
var bj=Feats.new()
var nb=Neigh.new()
var ph=Photo.new()
var vy=Vey.new()
var tr=Trade.new()
var fn=Front.new()
var ind=Industry.new()
var wr=War.new()
var ad=Admiral.new()
var pe=Peoples.new()
var sd=Steward.new()
var hs=Recall.new()
var cw=Causeway.new()
var nt=Night.new()
var fr=Freight.new()
var plo=Plots.new()
var sld=Solid.new()
var asm=Assembly.new()
var hushed=false
var ax_t=0.0
var ng=0
var routes={}
var gd=Guide.new()
var hired=0
var cine={}
var bl=Builds.new()
var sel_gal=-1
var room
var risen_q=[]
var gal_said={}
var goods_h=1.0
var ws=7
var tram_mi
var bolts=[]
var bmm:MultiMesh
var trams:MultiMesh
var goods={}
var tram_data=[]
var snd={}
var link_mat
var rocks=[]
var sim_acc=0.0
var autosave=0.0
var planet
var gate
var quality=1
var net
var cosmos
var sites=[]
var bon={}
var flat=0.0
var founder={}
var ev=null
var ev_t=75.0
var ev_last=[]
var boosts=[]
var debt=0.0
var pace=1.0
var cinematic=0.0
var said=[]
var say_t=3.0
var sel_site=null
var unlocked=1
var areas=[]
var cur=0
var free=false
var portals=[]
var warp={}
var local_rate={}
var au
var eco=Econ.new()
var rv=Rival.new()
var yd=Yard.new()
var fa=Fauna.new()
var gr=Grow.new()
var bd=Board.new()
var gt=Gates.new()
var hg=Hangar.new()
var sv=Salvage.new()
var rd2=Roads.new()
var diff=1
var party=240.0
var nest_t=500.0
var jb=Jobs.new()
var rad=Radio.new()
var sig_t=200.0
var op=Opts.new()
var hulks=[]
var balls=[]
var rings=[]
var alert_p=null
var alert_t=-99.0
var hov=null
var hov_t=0.0
var deps=[]
var scen=[]
var junk=[]
var shpool=[]
var shi=0
var wd=World.new()
var view=0
var glob:Node3D
var alert_a=0
var bay=Bay.new()
var rx=Rocks.new()
var worked=[]
var rl=Realm.new()
var fl=Flight.new()
var st=Sights.new()
var dark=1.0
func _ready():
	get_tree().auto_accept_quit=false
	cam=Camera3D.new()
	cam.fov=38
	cam.near=.15
	cam.far=600000
	add_child(cam)
	env=Environment.new()
	var sky=Sky.new()
	skym=ShaderMaterial.new()
	skym.shader=load("res://shaders/sky.gdshader")
	sky.sky_material=skym
	sky.radiance_size=Sky.RADIANCE_SIZE_32
	sky.process_mode=Sky.PROCESS_MODE_QUALITY
	env.background_mode=Environment.BG_SKY
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=1.05
	env.glow_enabled=true
	env.glow_intensity=.5
	env.glow_bloom=.03
	env.glow_hdr_threshold=1.0
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	var we=WorldEnvironment.new()
	we.environment=env
	add_child(we)
	pad.g=self
	wk.g=self
	sg.g=self
	bj.g=self
	nb.g=self
	vy.g=self
	tr.g=self
	fn.g=self
	ind.g=self
	wr.g=self
	ad.g=self
	pe.g=self
	sd.g=self
	hs.g=self
	cw.g=self
	nt.g=self
	fr.g=self
	plo.g=self
	sld.g=self
	asm.g=self
	op.g=self
	op.load_()
	eco.g=self
	rv.g=self
	gt.g=self
	hg.g=self
	sv.g=self
	rd2.g=self
	yd.g=self
	fa.g=self
	jb.g=self
	gr.g=self
	bd.g=self
	rad.g=self
	au=Sound.new()
	au.g=self
	add_child(au)
	glob=Node3D.new()
	add_child(glob)
	net=glob
	wd.g=self
	rl.g=self
	fl.g=self
	st.g=self
	bl.g=self
	gd.g=self
	build_space()
	link_mat_ready()
	cosmos=Cosmos.new()
	cosmos.g=self
	add_child(cosmos)
	rl.make_sites()
	bay.g=self
	add_child(bay)
	bay.visible=false
	room=Room.new()
	room.g=self
	add_child(room)
	room.visible=false
	wd.reset()
	hud=load("res://scripts/hud.gd").new()
	hud.g=self
	var cl=CanvasLayer.new()
	add_child(cl)
	cl.add_child(hud)
	cl.add_child(pad)
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.setup()
	ph.g=self
	add_child(ph)
	City.statics()
	var home=add_city("home",Vector3.ZERO,0)
	home.title="Emberhold"
	ct_g=Vector3(0,-.4,0)
	if OS.has_environment("TS_TEST"):
		add_child(load("res://scripts/test.gd").new())
const NEARBY=["cannon","laser","hit","boom","bigboom","shield","salvage","hush","sonar"]
func play(n):
	if hushed:
		return
	if cur!=view and n in NEARBY:
		return
	au.play(n)
func here_(t):
	return t if cur==view else A_().name+": "+t
func say(t,c="e8d5b0"):
	journal.push_front({t=T,s=t,c=c})
	if journal.size()>80:
		journal.pop_back()
func quiet(t,c="e8d5b0",mark=false):
	if hushed:
		return
	t=here_(t)
	# goes in the journal, and lights the Missions tab if it needs an answer. never a pop-up
	journal.push_front({t=T,s=t,c=c})
	if journal.size()>120:
		journal.pop_back()
	if mark and hud:
		hud.ring_tab()
func notify(t,c="e8d5b0"):
	if hushed:
		return
	t=here_(t)
	say(t,c)
	hud.toast(t,c)
func build_space():
	var m=City.city_mat()
	m.set_shader_parameter("tscale",.09)
	m.set_shader_parameter("gain",.55)
	gate=MeshInstance3D.new()
	gate.mesh=City.plain("gate_0")
	gate.material_override=m
	gate.position=Vector3(-70,20,-330)
	gate.rotation=Vector3(.25,.5,.35)
	gate.scale=Vector3.ONE*1.7
	net.add_child(gate)
	bmm=MultiMesh.new()
	bmm.transform_format=MultiMesh.TRANSFORM_3D
	bmm.use_custom_data=true
	var q=QuadMesh.new()
	q.size=Vector2(1,1)
	bmm.mesh=q
	bmm.instance_count=500
	bmm.visible_instance_count=0
	var bi=MultiMeshInstance3D.new()
	bi.multimesh=bmm
	var bm=ShaderMaterial.new()
	bm.shader=load("res://shaders/bolt.gdshader")
	bi.material_override=bm
	bi.custom_aabb=AABB(Vector3.ONE*-5000,Vector3.ONE*10000)
	net.add_child(bi)
	trams=MultiMesh.new()
	trams.transform_format=MultiMesh.TRANSFORM_3D
	trams.mesh=City.plain("tram_0")
	trams.instance_count=700
	trams.visible_instance_count=0
	var ti=MultiMeshInstance3D.new()
	tram_mi=ti
	ti.multimesh=trams
	City.skin(ti,City.mvm(0))
	ti.custom_aabb=AABB(Vector3.ONE*-5000,Vector3.ONE*10000)
	net.add_child(ti)
	goods_h=(City.plain("goods_mining_0").get_aabb().end.y*.56+.02)*2.0
	goods={}
	for k_ in GOODS:
		var gm=MultiMesh.new()
		gm.transform_format=MultiMesh.TRANSFORM_3D
		gm.mesh=City.plain("goods_%s_0"%k_)
		gm.instance_count=120
		gm.visible_instance_count=0
		var gi=MultiMeshInstance3D.new()
		gi.multimesh=gm
		City.skin(gi,City.mvm(0))
		gi.custom_aabb=ti.custom_aabb
		net.add_child(gi)
		goods[k_]=gm
func link_mat_ready():
	link_mat=City.city_mat()
	link_mat.set_shader_parameter("tscale",.5)
# ------------------------------------------------------------ game setup
func wipe_area():
	for c in cities:
		c.queue_free()
	for s in ships:
		s.queue_free()
	for l in links:
		l.node.queue_free()
	for s in signals:
		if s.get("node"):
			s.node.queue_free()
	for q in portals:
		q.node.queue_free()
	for q in deps:
		q.node.queue_free()
	for q in junk:
		q.n.queue_free()
	for q in hulks+rings+balls:
		if is_instance_valid(q.n):
			q.n.queue_free()
	sv.clear()
	gt.clear()
	hulks=[]
	rings=[]
	balls=[]
	alert_p=null
	hov=null
	deps=[]
	junk=[]
	fa.clear()
	er=null
	todo=[]
	tram_near=[]
	tram_n=-1
	cities=[]
	ships=[]
	links=[]
	signals=[]
	portals=[]
	tram_data=[]
	bolts=[]
	sel=[]
	sel_city=null
	pilot=null
	follow=null
	said=[]
	ev=null
func clear():
	wipe_area()
	wd.reset()
	rocks_clear()
	free=false
	areas=[]
	for i in Data.AREAS.size():
		areas.append({seen=i==0,won=i==0,s=null,rate={},cap=0,used=0,n=0,pow=0.0})
	tech={}
	crew={}
	journal=[]
	won=false
	nid=1
	T=0
	rp_target=""
	known_nem=false
	nem={power=0.0,next=300.0,raid=1100.0,res=0.0}
	stats_={kills=0,lost=0,built=0,found=0}
	speed=1.0
	founder={}
	ev=null
	ev_t=75.0
	ev_last=[]
	boosts=[]
	debt=0.0
	sel_site=null
	unlocked=3
	bon={}
	flat=0.0
	said=[]
	risen_q=[]
	gal_said={}
	hired=0
	ng=0
	routes={}
	res_t=1500.0
	gd.reset()
	res={cr=320.0,food=90.0,water=90.0,energy=70.0,ore=70.0,metal=190.0,crystal=20.0,circuits=24.0,hull=20.0,ammo=40.0,rp=0.0,glass=150.0,parts=6.0}
	for k in Data.RES:
		if not res.has(k):
			res[k]=0.0
	for k in Data.PRICE:
		price[k]=Data.PRICE[k]
	eco.reset()
	rv.reset()
	gt.reset()
	hg.reset()
	sv.reset()
	yd.reset()
	jb.reset()
	gr.reset()
	bd.reset()
	rad.reset()
	rl.reset()
	sg.reset()
	bj.reset()
	nb.reset()
	vy.reset()
	tr.reset()
	fn.reset()
	ind.reset()
	wr.reset()
	ad.reset()
	pe.reset()
	sd.reset()
	hs.reset()
	cw.reset()
	nt.reset()
	fr.reset()
	plo.reset()
	asm.reset()
	hushed=false
	st.found={}
	st.clear()
	fl.best={}
	fl.run=null
	fl.rings_down()
	sig_t=200.0
	factions=[{name="Meridian Combine",rel=20.0,pact=false,ally=false,pos=Vector3(250,8,170),seed="Merchant houses. They buy anything and remember every debt.",col="e0b560",kinds=["home","mining","energy"]},{name="Halcyon Accord",rel=30.0,pact=false,ally=false,pos=Vector3(-260,-6,120),seed="Garden worlds that outlawed warships, then regretted it.",col="8fd07a",kinds=["garden","farm","research"]}]
func new_game(f={},seed_=-2):
	Data.make(randi()%1000000 if seed_==-2 else seed_,maxi(1,map_))
	cosmos.galaxies()
	clear()
	areas[0].sup=1e12
	var h=add_city("home",Vector3.ZERO,0)
	h.title="Emberhold"
	sel_city=h
	founder=f
	start_with(f)
	var s=add_ship("scout",0,Vector3(15,5,15))
	s.title="Wayfarer"
	gen_world()
	if f.get("ship","")!="":
		add_ship(f.ship,0,Vector3(-14,4,18))
	rl.deco()
	theme()
	started=true
	focus(h,34)
	cy_g=0
	cp_g=.5
	if Data.big:
		wd.store()
		fn.seen_from(0)
	cinematic=0.0
	say("Emberhold is one bubble in the dark. Build specialists beside it, or take the Wayfarer out and see what else survived.")
func A_():
	return Data.AREAS[cur]
func tier_():
	return A_().t
func gen_world():
	var r=RandomNumberGenerator.new()
	r.seed=randi()
	for f in factions:
		f.cities=[]
		for k in 3:
			var c=add_city(f.kinds[k],f.pos*Data.SP+Vector3(cos(k*2.1)*(0 if k==0 else 34*Data.BS),r.randf_range(-13,13)*Data.BS,sin(k*2.1)*(0 if k==0 else 34*Data.BS)),3,1 if k else 2)
			c.title=f.name if k==0 else f.name.split(" ")[0]+" "+Data.CITY[c.kind].name
			c.parent_i=0 if k==0 else f.cities[0]
			f.cities.append(c.id)
			if k:
				add_link(city(f.cities[0]),c)
	fill_area(r)
func fill_area(r):
	var a=A_()
	var t=a.t
	var ang=-.82 if cur==0 else r.randf()*TAU
	add_portals(ang)
	var kinds=["anomaly","world","derelict","cache","world","raiders","anomaly","derelict","world","cache","derelict","anomaly","world","raiders","cache","derelict","raiders"]
	if cur==0:
		kinds+=["world","anomaly","world","derelict"]
	for k in a.get("wreck",0):
		kinds.insert(r.randi()%kinds.size(),"derelict")
	for k in a.get("worlds",0):
		kinds.insert(r.randi()%kinds.size(),"world")
	if a.has("rich"):
		kinds+=["anomaly","cache","anomaly","cache","anomaly","cache"]
	if a.get("fr",false):
		kinds=["anomaly","world","derelict","cache","raiders","derelict","world","anomaly"]+(["derelict","derelict"] if a.has("wreck") else [])
	add_deposits(r)
	if a.get("fr",false) and not areas[cur].won:
		kinds.erase("raiders")
	var i=0
	for k in kinds:
		var d=(70.0+i*15.0)*Data.SP
		var q=Vector3.ZERO
		for tr in 40:
			var b=r.randf()*TAU
			q=Vector3(cos(b)*d,r.randf_range(-1,1)*min(62.0*Data.SP,d*.32),sin(b)*d)
			var ok=true
			for c in cities:
				if c.position.distance_to(q)<45*Data.SP:
					ok=false
			for s in signals:
				if s.pos.distance_to(q)<36*Data.SP:
					ok=false
			for s in portals:
				if s.pos.distance_to(q)<105*Data.SP:
					ok=false
			if ok:
				break
		add_signal({type=k,pos=q,seen=false,done=false,sub=["mining","ice","farm","garden","foundry","energy","research"][i%7],v=r.randi_range(0,2)})
		i+=1
	for w in 1+a.get("wreck",0)/3:
		var b=r.randf()*TAU
		var d=r.randf_range(150,250)*Data.SP
		sv.add(Vector3(cos(b)*d,r.randf_range(-40,40)*Data.SP,sin(b)*d),"cruiser" if t>2 else "frigate",Vector3.ZERO,1,[hg.roll(t,.1)])
	gt.place()
	if a.get("fr",false) and not areas[cur].won and pe.holds(cur)<0:
		fn.dig_in(cur,fn.force(cur))
func add_deposits(r):
	var a=A_()
	var K=["ore","ore","metal","crystal","water","energy","ore","metal"]
	for k in a.mul:
		if k in ["ore","metal","crystal","water","energy"]:
			K+=[k,k,k]
	for i in 9+tier_():
		var k=K[i%K.size()] if i<6 else K.pick_random()
		var q=Vector3.ZERO
		for tr in 40:
			var b=r.randf()*TAU
			var d=(48.0+i*17.0)*Data.SP
			q=Vector3(cos(b)*d,r.randf_range(-1,1)*min(50.0*Data.SP,d*.35),sin(b)*d)
			if not cities.any(func(c): return c.position.distance_to(q)<32*Data.BS) and not portals.any(func(c): return c.pos.distance_to(q)<80):
				break
		var v=float(int(r.randf_range(700,1700)*Data.PAY[tier_()]*(.55 if k in ["crystal"] else 1.0)))
		make_dep(k,q,v,v)
func make_dep(k,q,left,mx):
	var n=Node3D.new()
	net.add_child(n)
	n.position=q
	var mi=MeshInstance3D.new()
	mi.mesh=City.mesh("dep_"+k+"_0")
	var m=City.city_mat()
	m.set_shader_parameter("tscale",.4)
	m.set_shader_parameter("gain",.85)
	City.skin(mi,m)
	n.add_child(mi)
	var rk=MultiMesh.new()
	rk.transform_format=MultiMesh.TRANSFORM_3D
	rk.mesh=City.mesh("asteroid_1")
	rk.instance_count=14
	for i in 14:
		var a=randf()*TAU
		var d=randf_range(5.5,13)
		rk.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(randf()*6,randf()*6,0)).scaled(Vector3.ONE*randf_range(.15,.8)),Vector3(cos(a)*d,randf_range(-3,3),sin(a)*d)))
	var mm=MultiMeshInstance3D.new()
	mm.multimesh=rk
	mm.material_override=m
	n.add_child(mm)
	deps.append({k=k,pos=q,left=left,max=mx,node=n,mi=mi,mm=mm})
	dep_look(deps[-1])
func dep_look(d):
	d.mi.scale=Vector3.ONE*(.45+.65*d.left/max(1.0,d.max))
var dep_back=[]
func dep_tick():
	for q in dep_back.duplicate():
		if q.a!=cur or T<q.t:
			continue
		dep_back.erase(q)
		if not cities.any(func(c): return c.position.distance_to(q.p)<c.radius()+14.0):
			make_dep(q.k,q.p,q.m,q.m)
func take(d,v):
	if not d.has("wk"):
		worked.append(d)
	d.wk=T
	if d.has("id"):
		return rx.take(d,v)
	var x=min(v,d.left)
	d.left-=x
	dep_look(d)
	if d.left<=0:
		boom(d.pos,3.0)
		d.node.queue_free()
		deps.erase(d)
		quiet(Data.DEP[d.k]+" is mined out. Another will drift in tomorrow.","d0b48a")
		dep_back.append({k=d.k,p=d.pos,m=d.max,t=T+Rocks.DAY,a=cur})
	return x
func dep_pos(d):
	return d.p if d.has("id") else d.pos
func dhas(d):
	return d!=null and (d.left>0.0 if d.has("id") else d in deps)
func miner_ai(s,dt):
	if s.load>=s.full() and randf()<dt*.05:
		rad.call_("mine",s)
	s.beam=null
	s.think-=dt
	if s.load>=s.full() or (s.load>0 and not dhas(s.dep) and not dhas(s.rk_) and s.think<-6.0):
		var b=null
		var bd=1e9
		for c in mine():
			if not c.dead:
				var d=c.position.distance_to(s.position)-c.radius()
				if d<bd:
					bd=d
					b=c
		if b==null:
			return
		s.goal=b.position+(s.position-b.position).normalized()*(b.radius()+3.5+s.size()*.4)
		s.steer(dt)
		if bd<7.0+s.size()*.5:
			var S_=tr.store(cur)
			for k in s.hold:
				S_[k]=S_.get(k,0.0)+s.hold[k]
				if s.say_ or s.cls=="barge":
					hud.float_text(s.position,"+%d %s"%[s.hold[k],Data.RNAME[k].to_lower()],Color(Data.RCOL[k]))
			if s.hold.is_empty():
				wd.dug(cur,s.lk,s.load)
				S_[s.lk]=S_.get(s.lk,0.0)+s.load
			for k in s.hold:
				wd.dug(cur,k,s.hold[k])
			s.hold={}
			s.load=0.0
			s.goal=null
		return
	if not dhas(s.dep):
		s.dep=null
	if not dhas(s.rk_):
		s.rk_=null
	if s.dep==null and s.rk_==null:
		if s.think>0:
			s.steer(dt)
			return
		s.think=1.0
		var bd=1e9
		for d in deps:
			var w=d.pos.distance_to(s.position)+d.pos.length()*.6+90.0*ships.filter(func(o): return o.cls in Data.MINERS and o!=s and o.dep==d).size()-30.0
			if w<bd:
				bd=w
				s.dep=d
		var q=rx.best_for(s)
		if q!=null and (s.dep==null or s.cls=="barge" or q.p.distance_to(s.position)+q.p.length()*.5<bd):
			s.rk_=q
			s.dep=null
		if s.dep==null and s.rk_==null:
			s.goal=null
			s.steer(dt)
			return
	var d=s.rk_ if s.rk_!=null else s.dep
	var P=dep_pos(d)
	var L=P.distance_to(s.position)
	var R_=(rx.size(d) if d.has("id") else 4.0)+4.0+s.size()*.5
	if L>R_+2.0:
		s.goal=P+(s.position-P).normalized()*R_
	else:
		s.goal=null
		s.face(P-s.position,dt,1.6)
		s.beam=P
		s.lk=d.k
		var got=take(d,2.6*(4.2 if s.cls=="barge" else 2.0 if s.cls=="quarry" else 1.0)*Data.PAY[tier_()]*(1.0+gr.v("mining"))*dt)
		s.load+=got/Data.PAY[tier_()]
		s.hold[d.k]=s.hold.get(d.k,0.0)+got
		jb.c.mined+=got
		if cur==view and randf()<dt*3 and cam.global_position.distance_to(P)<120:
			boom(P+(s.position-P).normalized()*3.0,.35,true)
	s.steer(dt)
# ------------------------------------------------------------ scenery: landmarks, drifting clouds and stars, different in every area
func scenery():
	for n in scen:
		n.queue_free()
	scen=[]
	var a=A_()
	var r=RandomNumberGenerator.new()
	r.seed=900+cur
	var far_ok=func(p):
		return not portals.any(func(q): return q.pos.distance_to(p)<90*Data.SP) and not nem_cities().any(func(c): return c.position.distance_to(p)<80*Data.SP) and not mine().any(func(c): return c.position.distance_to(p)<80*Data.SP)
	for L in Data.LAND[Data.like(cur)]:
		for i in L[1]:
			var s=r.randf_range(L[2],L[3])
			var p=Vector3.ZERO
			for tr in 30:
				var b=r.randf()*TAU
				var d=r.randf_range(95,430)*Data.SP+s*22
				p=Vector3(cos(b)*d,r.randf_range(-1,1)*min(130.0*Data.SP,d*.5),sin(b)*d)
				if far_ok.call(p):
					break
			var n=MeshInstance3D.new()
			var big=L[0]=="scaffold"
			n.mesh=City.mesh(L[0]+("_1" if big or i>2 else "_0"))
			var m=City.city_mat()
			m.set_shader_parameter("gain",L[4])
			m.set_shader_parameter("glow",.8)
			m.set_shader_parameter("tscale",.1)
			City.skin(n,m)
			City.figures(n,n.mesh.get_meta("info",{}),i*13+cur,s)
			n.position=p
			n.scale=Vector3.ONE*s
			City.twin(n,L[0])
			if L[0]=="isle":
				City.glass_on(n,n.mesh.get_aabb())
				n.rotation=Vector3(r.randf_range(-.6,.6),r.randf()*TAU,r.randf_range(-.6,.6)) if not L[0] in ["isle","shard"] else Vector3(r.randf_range(-.15,.15),r.randf()*TAU,r.randf_range(-.15,.15))
				n.set_meta("spin",r.randf_range(-.012,.012))
				net.add_child(n)
				scen.append(n)
	for i in 20*a.get("clouds",1):
		var n=MeshInstance3D.new()
		var q=QuadMesh.new()
		q.size=Vector2(2,2)
		n.mesh=q
		var m=ShaderMaterial.new()
		m.shader=load("res://shaders/cloud.gdshader")
		var c=Vector3(a.neb[0],a.neb[1],a.neb[2])*r.randf_range(1.6,3.4) if r.randf()<.7 else Vector3(a.hot[0],a.hot[1],a.hot[2])*.22
		m.set_shader_parameter("col",c)
		m.set_shader_parameter("seed",r.randf()*90.0)
		m.render_priority=-4
		n.material_override=m
		var b=r.randf()*TAU
		var d=r.randf_range(170,620)
		var s=r.randf_range(80,230)
		n.position=Vector3(cos(b)*d,r.randf_range(-160,120),sin(b)*d)
		n.scale=Vector3.ONE*s
		n.custom_aabb=AABB(Vector3.ONE*-2,Vector3.ONE*4)
		net.add_child(n)
		scen.append(n)
	for i in a.get("stars",0):
		var n=MeshInstance3D.new()
		n.mesh=cosmos.quad(2)
		var m=cosmos.sm("sprite")
		m.set_shader_parameter("col",[Vector3(1,.75,.5),Vector3(.7,.8,1),Vector3(1,.55,.8)][i%3]*.8)
		m.set_shader_parameter("core",.10)
		n.material_override=m
		var b=r.randf()*TAU
		var d=r.randf_range(140,700)
		n.position=Vector3(cos(b)*d,r.randf_range(-220,220),sin(b)*d)
		n.scale=Vector3.ONE*r.randf_range(5,17)
		net.add_child(n)
		scen.append(n)
# ------------------------------------------------------------ hit and wreck effects
func plate(t,by):
	# somewhere along her side, the side that faces whoever fired
	var L=t.size()
	var ax=t.global_basis.orthonormalized().z
	var to=(by.position-t.position if by!=null and is_instance_valid(by) else Vector3(randfn(0,1),randfn(0,1),randfn(0,1)))
	to-=ax*to.dot(ax)
	to=to.normalized() if to.length()>.01 else t.global_basis.orthonormalized().x
	# out to her own skin, whatever shape she is
	var bb=t.mi.mesh.get_aabb()
	var B=t.global_basis.orthonormalized()
	var hx=maxf(.05,bb.size.x*.5*t.mi.scale.x)
	var hy=maxf(.05,bb.size.y*.5*t.mi.scale.y)
	var tx=to.dot(B.x)
	var ty=to.dot(B.y)
	var s=randf_range(-.40,.36)
	var out=1.0/sqrt(tx*tx/(hx*hx)+ty*ty/(hy*hy)+.0001)*lerpf(.92,.55,absf(s)*2.0)
	return t.position+ax*L*s+to*out+ax.cross(to)*out*randf_range(-.35,.35)
func shield_hit(t,from):
	if cur!=view:
		return
	if cam.position.distance_to(t.position)>150:
		return
	if shpool.is_empty():
		for i in 14:
			var n=MeshInstance3D.new()
			var sp=SphereMesh.new()
			sp.radius=1
			sp.height=2
			sp.radial_segments=28
			sp.rings=14
			n.mesh=sp
			var m=ShaderMaterial.new()
			m.shader=load("res://shaders/shield.gdshader")
			m.render_priority=3
			n.material_override=m
			n.visible=false
			glob.add_child(n)
			shpool.append({n=n,t=null,k=0.0,d=Vector3.ZERO})
	for q in shpool:
		if q.t==t and q.k>.55:
			return
	var q=shpool[shi%14]
	shi+=1
	q.t=t
	q.k=1.0
	q.d=(from-t.position).normalized()
	q.n.visible=true
	play("shield")
func hulk(t):
	# a big ship doesn't simply vanish: its lamps go, fire runs along a crack, it breaks across it, and what drifts away is the wreck you can go and strip
	var n=Node3D.new()
	net.add_child(n)
	n.global_transform=t.global_transform
	var z=t.size()
	var h={n=n,v=t.vel*.45,l=1.3+z*.055,z=z,b=0.0,w=Vector3(randfn(0,.10),randfn(0,.08),randf_range(.08,.2)*(1 if randf()<.5 else -1)),H=null,wk=null,at=T,snap=false,side=t.side}
	h.H=Salvage.tear(n,t.mi,t.pre())
	if h.H==null:
		var mi=MeshInstance3D.new()
		mi.mesh=t.mi.mesh
		mi.transform=t.mi.transform
		mi.material_override=t.mi.material_override
		n.add_child(mi)
		if City.std(mi.mesh):
			mi.set_instance_shader_parameter("gain",.5)
			mi.set_instance_shader_parameter("glow",0.2)
	h.full=h.l
	hulks.append(h)
	boom(t.position,z*.22)
func hulk_tick(h,dt):
	h.l-=dt
	h.b-=dt
	h.n.position+=h.v*dt
	h.n.rotate_object_local(Vector3.BACK,h.w.z*dt)
	h.n.rotate_object_local(Vector3.RIGHT,h.w.x*dt)
	h.n.rotate_object_local(Vector3.UP,h.w.y*dt)
	var B=h.n.global_basis.orthonormalized()
	if h.H==null:
		if h.b<=0:
			h.b=randf_range(.10,.26)
			boom(h.n.position+B*Vector3(randfn(0,.05),randfn(0,.05),randf_range(-.42,.42))*h.z,h.z*.10,h.z<12)
		if h.l<=0:
			boom(h.n.position,h.z*.7)
			ring(h.n.position,h.z*1.9)
			wreckage(h.n.position,h.z*1.4,h.v,h.side)
			h.n.queue_free()
		return
	var H=h.H
	var u=1.0-h.l/h.full
	if not h.snap:
		# the crack opens
		H.heat=minf(1.0,u*1.9)
		H.soot=u
		if h.b<=0:
			h.b=randf_range(.10,.22)
			var off=H.at+H.ax*randfn(0,.16)*h.z+Vector3(randfn(0,.04),randfn(0,.04),randfn(0,.04))*h.z
			boom(h.n.global_transform*off,h.z*randf_range(.05,.11),h.z<9)
		if u>.52:
			h.snap=true
			H.go=1.0
			H.heat=1.0
			var p=h.n.global_transform*H.at
			boom(p,h.z*.52)
			ring(p,h.z*1.5)
			wreckage(p,h.z*1.3,h.v,h.side)
			shake=minf(1.0,shake+h.z*.5/(cam.global_position.distance_to(p)+5.0))
	elif h.b<=0:
		h.b=randf_range(.22,.5)
		boom(h.n.global_transform*(H.at+H.ax*(H.gap+h.z*randf_range(.02,.3))*(1 if randf()<.5 else -1)),h.z*randf_range(.04,.09),h.z<9)
	Salvage.part(H,dt)
	if h.l>0.0:
		return
	if h.wk!=null and h.wk in sv.wrecks:
		# from here on it's salvage
		h.wk.node.queue_free()
		h.wk.node=h.n
		h.wk.pos=h.n.position
		h.wk.vel=h.v*.27
		h.wk.w=h.w*.3
		h.wk.H=H
	elif h.l<-4.5 or h.wk!=null:
		for s_ in [1,-1]:
			boom(h.n.global_transform*(H.at+H.ax*(H.gap+h.z*.2)*s_),h.z*.2)
			wreckage(h.n.global_transform*(H.at+H.ax*(H.gap+h.z*.2)*s_),h.z*.7,h.v,h.side)
		h.n.queue_free()
	else:
		return
	h.done=true
func ring(p,r):
	if cur!=view:
		return
	var m=MeshInstance3D.new()
	var q=PlaneMesh.new()
	q.size=Vector2(2.1,2.1)
	m.mesh=q
	var k=ShaderMaterial.new()
	k.shader=load("res://shaders/blast.gdshader")
	k.set_shader_parameter("seed",randf()*100.0)
	m.material_override=k
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position=p
	m.rotation=Vector3(randfn(0,.4),0,randfn(0,.4))
	net.add_child(m)
	var o=OmniLight3D.new()
	o.light_color=Color(1,.7,.4)
	o.omni_range=r*4.0
	o.light_energy=5.0
	m.add_child(o)
	rings.append({n=m,k=k,o=o,r=r,l=0.0})
func death_tick(dt):
	for h in hulks:
		hulk_tick(h,dt)
	hulks=hulks.filter(func(h): return not h.get("done",false) and is_instance_valid(h.n) and not h.n.is_queued_for_deletion())
	for q in balls:
		q.l+=dt
		q.n.set_instance_shader_parameter("age",minf(1.0,q.l/q.t))
		q.n.scale=Vector3.ONE*q.r*(.42+.58*(1.0-pow(1.0-minf(1.0,q.l/q.t),3.0)))
		if q.f!=null:
			q.f.fade=maxf(0.0,1.0-q.l/.22)
			q.f.m.set_shader_parameter("fade",q.f.fade*q.f.k)
			q.f.n.visible=q.f.fade>0.0
		if q.l>=q.t:
			q.n.queue_free()
	balls=balls.filter(func(q): return q.l<q.t)
	for q in rings:
		q.l+=dt
		var u=q.l/1.1
		q.n.scale=Vector3.ONE*max(.1,q.r*(1.0-pow(1.0-min(1.0,u),3.0)))
		q.k.set_shader_parameter("fade",pow(maxf(0.0,1.0-u),1.4)*1.5)
		q.o.light_energy=5.0*max(0.0,1.0-u*2.5)
		if u>=1:
			q.n.queue_free()
	rings=rings.filter(func(q): return q.l<1.1)
func fx_tick(dt):
	death_tick(dt)
	hits_tick(dt)
	glass_tick(dt)
	wk.tick(dt)
	for q in shpool:
		if q.k<=0:
			continue
		q.k-=dt*2.2
		if q.k<=0 or q.t==null or not is_instance_valid(q.t):
			q.k=0.0
			q.n.visible=false
			q.t=null
			continue
		var L=q.t.size()
		var wd=L*.17+.5
		q.n.global_transform=Transform3D(q.t.global_transform.basis.orthonormalized()*Basis.from_scale(Vector3(wd,wd*.95,L*.56)),q.t.position)
		var ld=q.t.global_transform.basis.orthonormalized().inverse()*q.d
		q.n.set_instance_shader_parameter("hit",Vector4(ld.x,ld.y,ld.z,q.k))
	for q in junk:
		q.l-=dt
		if q.hot and q.t<2.5:
			q.t+=dt
			q.n.set_instance_shader_parameter("heat",maxf(0.0,1.0-q.t*.42))
		q.n.position+=q.v*dt
		q.n.rotate(q.a,dt*q.w)
		if q.l<1.0:
			q.n.scale=Vector3.ONE*max(.01,q.s*q.l)
	for q in junk:
		if q.l<=0:
			q.n.queue_free()
	junk=junk.filter(func(q): return q.l>0)
	for n in scen:
		if n.has_meta("spin"):
			n.rotate_y(n.get_meta("spin")*dt)
	if cd<700*Data.SP or pilot:
		for d in deps:
			d.node.rotate_y(dt*.05)
static var shards=[]
static var shard_mat
static func shard(i):
	# six shapes of torn plate, each bent its own way, with a rib or two still on the back
	if shards.is_empty():
		shard_mat=ShaderMaterial.new()
		shard_mat.shader=load("res://shaders/shard.gdshader")
		var r=RandomNumberGenerator.new()
		r.seed=77
		for k in 6:
			var st=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var n=r.randi_range(9,13)
			var lx=r.randf_range(.7,1.25)
			var lz=r.randf_range(.45,.85)
			var bend=r.randf_range(-.55,.55)
			var tw=r.randf_range(-.4,.4)
			var warp=func(x,z,y):
				return Vector3(x,y+bend*x*x+tw*x*z+.12*sin(z*5.0+k),z)
			var ring_=[]
			for q in n:
				var a=TAU*q/n
				# square-shouldered, then bitten into
				var u=Vector2(cos(a),sin(a))
				var sq=1.0/maxf(absf(u.x),absf(u.y))
				ring_.append(u*lerpf(1.0,sq,.75)*Vector2(lx,lz)*r.randf_range(.62,1.0))
			var put=func(p,col):
				st.set_color(col)
				st.add_vertex(p)
			for q in n:
				var A=ring_[q]
				var B=ring_[(q+1)%n]
				for side_ in [1.0,-1.0]:
					var y=.045*side_
					var g_=1.0 if side_>0 else 0.0
					var a0=warp.call(A.x,A.y,y)
					var b0=warp.call(B.x,B.y,y)
					var a1=warp.call(A.x*.55,A.y*.55,y)
					var b1=warp.call(B.x*.55,B.y*.55,y)
					var c=warp.call(0.0,0.0,y)
					var e=Color(1,g_,0)
					var m_=Color(.25,g_,0)
					var z=Color(0,g_,0)
					for t in [[a0,e,b0,e,a1,m_],[a1,m_,b0,e,b1,m_],[a1,m_,b1,m_,c,z]]:
						if side_>0:
							put.call(t[0],t[1])
							put.call(t[2],t[3])
							put.call(t[4],t[5])
						else:
							put.call(t[0],t[1])
							put.call(t[4],t[5])
							put.call(t[2],t[3])
				var o=Color(1,0,0)
				var a2=warp.call(A.x,A.y,.045)
				var b2=warp.call(B.x,B.y,.045)
				var a3=warp.call(A.x,A.y,-.045)
				var b3=warp.call(B.x,B.y,-.045)
				put.call(a2,o)
				put.call(a3,o)
				put.call(b2,o)
				put.call(b2,o)
				put.call(a3,o)
				put.call(b3,o)
			for w in r.randi_range(1,3):
				var x=r.randf_range(-.45,.45)*lx
				var h=r.randf_range(.10,.2)
				var t_=.035
				var l0=-lz*r.randf_range(.4,.95)
				var l1=lz*r.randf_range(.4,1.1)
				for s in 4:
					var z0=lerpf(l0,l1,s/4.0)
					var z1=lerpf(l0,l1,(s+1)/4.0)
					var k0=Color(1.0 if s==0 else .1,0,0)
					var k1=Color(1.0 if s==3 else .1,0,0)
					var P=[warp.call(x-t_,z0,-.04),warp.call(x+t_,z0,-.04),warp.call(x+t_,z0,-.04-h),warp.call(x-t_,z0,-.04-h),warp.call(x-t_,z1,-.04),warp.call(x+t_,z1,-.04),warp.call(x+t_,z1,-.04-h),warp.call(x-t_,z1,-.04-h)]
					for f in [[0,3,7,4],[1,5,6,2],[3,2,6,7]]:
						var K=[k0 if f[0]<4 else k1,k0 if f[1]<4 else k1,k0 if f[2]<4 else k1,k0 if f[3]<4 else k1]
						put.call(P[f[0]],K[0])
						put.call(P[f[1]],K[1])
						put.call(P[f[2]],K[2])
						put.call(P[f[0]],K[0])
						put.call(P[f[2]],K[2])
						put.call(P[f[3]],K[3])
			st.generate_normals()
			shards.append(st.commit())
	return shards[i%shards.size()]
const PLATE=[Vector3(.42,.36,.27),Vector3(.13,.125,.13),Vector3(.13,.125,.13),Vector3(.30,.29,.28),Vector3(.20,.18,.26)]
func wreckage(p,sz,v,side=3):
	if cur!=view:
		return
	for i in int(clampf(sz*1.6,3,16)):
		if junk.size()>=80:
			return
		var n=MeshInstance3D.new()
		n.mesh=shard(randi()) if side>=0 else City.mesh("rock%d_0"%(randi()%3))
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var s=clampf(sz*.075,.16,.95)*randf_range(.35,1.0)*(1.6 if i==0 else 1.0)
		n.scale=Vector3.ONE*s
		n.rotation=Vector3(randf()*TAU,randf()*TAU,randf()*TAU)
		var d=Vector3(randfn(0,1),randfn(0,1),randfn(0,1))
		n.position=p+d*sz*.12
		if side<0:
			# rock breaks into rock
			City.skin(n,City.mvm(0))
			s*=1.5/maxf(.1,n.mesh.get_aabb().size.length()*.5)
			n.scale=Vector3.ONE*s
		else:
			n.material_override=shard_mat
			var c=PLATE[clampi(side,0,4)]*randf_range(.7,1.15)
			if side in [1,2] and randf()<.35:
				c=Vector3(.42,.03,.03)
			n.set_instance_shader_parameter("tint",c)
			n.set_instance_shader_parameter("seed",randf()*30.0)
			n.set_instance_shader_parameter("heat",1.0)
		net.add_child(n)
		junk.append({n=n,v=v*.5+d*(1.2+sz*.24),a=Vector3(randfn(0,1),randfn(0,1),1).normalized(),w=randf_range(.6,3.4),l=randf_range(4.0,9.0),s=s,t=0.0,hot=side>=0})
func wreck_class(v):
	var t=tier_()
	return (["corvette","corvette","frigate"] if t<3 else ["corvette","frigate","frigate"] if t==3 else ["frigate","frigate","cruiser"])[v]
# ------------------------------------------------------------ wormholes
func parents_of(i):
	var o=[]
	for k in Data.AREAS.size():
		if i in Data.AREAS[k].to:
			o.append(k)
	return o
func add_portals(ang):
	# places in the same galaxy share one sky, so their gates point at each other. the way out of the galaxy stands on its own
	for k in A_().to+parents_of(cur):
		if not Data.same(cur,k):
			continue
		var d=(wd.off(k)-wd.off(cur)).normalized()
		# two gates that would stand in each other's way step aside
		for tr in 12:
			if portals.any(func(q): return Vector2(q.pos.x,q.pos.z).normalized().dot(Vector2(d.x,d.z).normalized())>.86):
				d=d.rotated(Vector3.UP,.22)
			else:
				break
		make_portal(k,Vector3(d.x,.05+d.y*.5,d.z).normalized()*228.0*Data.SP)
	var kids=A_().to.filter(func(x): return not Data.same(cur,x))
	var n=kids.size()
	for k in n:
		make_portal(kids[k],Vector3(cos(ang+(k-(n-1)/2.0)*.62),.06,sin(ang+(k-(n-1)/2.0)*.62))*(225.0+18.0*(k%2))*Data.SP+Vector3(0,(k-(n-1)/2.0)*34.0+(16 if k%2 else -12),0)*Data.SP)
	var back=parents_of(cur).filter(func(x): return not Data.same(cur,x))
	for k in back.size():
		make_portal(back[k],Vector3(cos(ang+PI+(k-(back.size()-1)/2.0)*.6),.04,sin(ang+PI+(k-(back.size()-1)/2.0)*.6))*215.0*Data.SP+Vector3(0,(k%2)*26.0-12.0,0)*Data.SP)
func make_portal(to,pos):
	var n=Node3D.new()
	net.add_child(n)
	n.position=pos
	n.look_at_from_position(pos,Vector3(0,pos.y,0),Vector3.UP)
	var m=City.city_mat()
	m.set_shader_parameter("tscale",.12)
	var mi=MeshInstance3D.new()
	mi.mesh=City.mesh("portal_0")
	mi.material_override=m
	n.add_child(mi)
	var d=MeshInstance3D.new()
	var q=QuadMesh.new()
	q.size=Vector2(20,20)
	d.mesh=q
	var w=ShaderMaterial.new()
	w.shader=load("res://shaders/wormhole.gdshader")
	var c=Color(Data.DCOL[Data.AREAS[to].t]) if not areas[to].get("won",false) else Color("6ab4ff")
	w.set_shader_parameter("col",Vector3(c.r*c.r,c.g*c.g,c.b*c.b))
	d.material_override=w
	n.add_child(d)
	portals.append({to=to,pos=pos,node=n,m=m,w=w,k=0.0})
func why_sealed(to):
	if free:
		return ""
	if wd.has(to) and wd.route(cur,to)!=null:
		return ""
	if not (to in A_().to or to in parents_of(cur)):
		return "There's no gate from here. Try from %s."%" or ".join((Data.AREAS[to].to+parents_of(to)).filter(func(q): return areas[q].won).map(func(q): return Data.AREAS[q].name)) if (Data.AREAS[to].to+parents_of(to)).any(func(q): return areas[q].won) else "You can't reach it yet."
	if Data.big and to==13 and not throne_ready() and not gt.opened(cur,to):
		return "The Throne's gate stays shut until everything this side of it in %s is yours: %d of %d so far."%[Data.GAL[4].name,this_side().filter(func(i): return safe(i)).size(),this_side().size()]
	if not exit_ready(cur,to) and not gt.opened(cur,to) and not Data.is_exit(cur,to):
		return wr.why_gate(cur,to)
	if not exit_ready(cur,to) and not gt.opened(cur,to):
		var k_=Data.gal_of(cur)
		return "The way out of %s opens when every place in it is yours: %d of %d so far."%[Data.GAL[k_].name,gal_held(k_),Data.GAL[k_].areas.size()]
	if ind.barred(cur,to):
		return "The expedition isn't ready. It's %d%% provisioned."%int(100.0*ind.ready(mini(Data.gal_of(cur),Data.gal_of(to))))
	if not gt.open(cur,to):
		return "%s holds this gate."%Gates.INFO[gt.holder(cur,to)][0]
	return ""
func can_go(to):
	return to!=cur and why_sealed(to)==""
var gate_look=0.0
func portal_tick(dt):
	gate_look-=dt
	var look_=gate_look<=0.0 or portals.any(func(q): return not q.has("o"))
	if look_:
		gate_look=.2
	for q in portals:
		if look_:
			q.o=1.0 if why_sealed(q.to)=="" else 0.0
		var o=q.get("o",0.0)
		if q.k!=o or not q.has("i"):
			q.k=move_toward(q.k,o,dt*.4)
			q.i=1
			q.w.set_shader_parameter("open",q.k)
			q.m.set_shader_parameter("gain",.4+.55*q.k)
			q.m.set_shader_parameter("glow",.05+q.k)
		if pilot and q.k>.9 and warp.is_empty() and pilot.position.distance_to(q.pos)<8.5:
			var L=ships.filter(func(s): return s.side==0 and not s.cls in Data.CIV and (s==pilot or (s.order=="guard" and s.guard is Ship) or (s.order=="idle" and s.position.distance_to(pilot.position)<70)))
			go(q.to,L)
func fleet_for(mode):
	return ships.filter(func(s): return s.side==0 and not s.cls in Data.CIV and s.drone==null and (s.title=="Wayfarer" or mode=="all" or (mode=="sel" and s in sel)))
func go(to,list):
	if not can_go(to) or not warp.is_empty():
		return
	if not wd.has(to) and Data.lane(cur,to):
		wd.open_area(to)
	if pilot==null:
		return wd.send(list,to,null)
	warp={t=0.0,to=to,list=list,pilot=pilot!=null,done=false}
	hud.show_panel("")
	play("warp")
func warp_tick(dt):
	if warp.is_empty():
		return
	warp.t+=dt/2.6
	if warp.t>=.5 and not warp.done:
		warp.done=true
		arrive(warp.to,warp.list,warp.pilot)
	if warp.t>=1.0:
		warp={}
func pack(s):
	return {hk=float(s.get_meta("hk",0.0)),jm=int(s.get_meta("hj",0)),pnt=s.get_meta("paint",""),trm=s.get_meta("trim",""),dm=s.get_meta("domes",[]),sg=s.stage,c=s.cls,s=s.side,p=v3(s.position),h=v3(s.home),hp=s.hp,sh=s.sh,g=s.group,t=s.title,r=v3(s.rotation),ld=s.load,lk=s.lk,hu=s.hush,nm=s.nm,xp=s.xp,kl=s.kl,rk=s.rk,tr=s.tr,rt=v3(s.ret) if s.ret!=null else null,od=s.order if s.order=="repair" else "",pt=s.parts,cw=s.crew,of=s.officer,lc=s.local,du=s.duty,wy=s.way,cgo=tr.note(s,"cg"),jbo=tr.note(s,"jb"),mde=s.get_meta("made",0.0),gar=int(s.has_meta("gar")),rdr=int(s.has_meta("rdr")),uid=int(s.get_meta("uid",0)),mm=[s.maxhp,s.maxsh,s.dmgk,s.spdk,s.rngk,s.dk,s.fx.get("run",5.0)],mx=[s.maxhp,s.maxsh,s.dmgk] if s.side!=0 else null}
func arrive(to,list,fly_):
	var lead=pilot if pilot and is_instance_valid(pilot) else null
	if lead:
		lead.piloted=false
	for q in list:
		if valid(q) and q.ar==cur:
			q.way=[]
			q.fin=null
			wd.cross(q,to)
	pilot=null
	wd.look(to)
	if fly_ and lead and valid(lead):
		enter_pilot(lead)
	else:
		focus(seat(),120)
	var d=A_()
	hud.big(d.name)
	notify("%s. %s"%[d.name,d.rule],"f2c46d")
	save()
func seat():
	var m=mine()
	if m.size()>0:
		return m[0]
	return wd.capital()
func all_ships():
	return wd.fleet()
func rocks_clear():
	pass
const HOMES=["Emberhold","Rimelight","Scrapfall","Greenhaven","Shardwell","Stillwater","Kilnhope","Candlewick","Undertow","Keelrest","Starlamp","Mirrorhold","Anvilgate","Last Light"]
func home_name(i):
	return HOMES[i] if i<HOMES.size() else Data.AREAS[i].hm
func gen_area():
	var r=RandomNumberGenerator.new()
	r.seed=randi()
	party=200.0
	fill_area(r)
	rx.build(cur)
	rv.settle()
func theme():
	var a=A_()
	gate.visible=cur==0
	skym.set_shader_parameter("neb",Vector3(a.neb[0],a.neb[1],a.neb[2]))
	skym.set_shader_parameter("hot",Vector3(a.hot[0],a.hot[1],a.hot[2]))
	var hd=Vector3(.6,.12,-.78).rotated(Vector3.UP,cur*1.3)
	skym.set_shader_parameter("red_dir",hd)
	cosmos.set_area(cur)
	if rx.R.is_empty():
		rx.build(cur)
	if scen.is_empty():
		scenery()
	eco.show_works()
	wd.show_work(cur)
func total_bubbles():
	var n=mine().size()
	for i in areas.size():
		if i!=cur:
			n+=int(areas[i].n)
	return n
func cost_k():
	return Data.COST[tier_()]*A_().get("cheap",1.0)
func add_signal(s):
	signals.append(s)
	s.node=null
	if s.done:
		return
	match s.type:
		"world","ruin":
			var c=City.new()
			net.add_child(c)
			c.setup(s.sub,1,9)
			c.position=s.pos
			c.dead=true
			c.light=.05
			s.node=c
		"derelict":
			var h=Ship.new()
			net.add_child(h)
			h.setup(wreck_class(s.v),3)
			h.position=s.pos
			h.rotation=Vector3(.4,s.v*2.0,.7)
			for p in h.plumes:
				p.queue_free()
			h.plumes=[]
			var m=City.city_mat()
			m.set_shader_parameter("gain",.35)
			m.set_shader_parameter("glow",.0)
			City.skin(h.mi,m)
			if City.std(h.mi.mesh):
				h.mi.set_instance_shader_parameter("gain",.35)
				h.mi.set_instance_shader_parameter("glow",0.0)
			s.node=h
		"anomaly":
			var n=MeshInstance3D.new()
			n.mesh=City.sph[1]
			var gm=ShaderMaterial.new()
			gm.shader=load("res://shaders/glass.gdshader")
			gm.set_shader_parameter("power",2.6)
			gm.set_shader_parameter("tint",Color(.6,.4,1))
			n.material_override=gm
			n.scale=Vector3.ONE*.45
			n.position=s.pos
			net.add_child(n)
			s.node=n
		"distress":
			var n=MeshInstance3D.new()
			n.mesh=City.plain("s_freighter_1")
			var m3=City.city_mat()
			m3.set_shader_parameter("gain",.7)
			m3.set_shader_parameter("glow",1.2)
			n.material_override=m3
			n.scale=Vector3.ONE*.55
			n.position=s.pos
			n.rotation=Vector3(.5,2,.3)
			net.add_child(n)
			s.node=n
			var fl=City.burn(4.0)
			n.add_child(fl)
		"cache":
			var n=MeshInstance3D.new()
			n.mesh=City.plain("s_freighter_1")
			var m2=City.city_mat()
			m2.set_shader_parameter("gain",.4)
			m2.set_shader_parameter("glow",.3)
			n.material_override=m2
			n.scale=Vector3.ONE*.5
			n.position=s.pos
			n.rotation=Vector3(.3,1,.5)
			net.add_child(n)
			s.node=n
		"raiders":
			if not s.has("spawned"):
				s.spawned=true
				for k in 2+s.v+tier_()/2+int(T>1200):
					var e=add_ship(band(k),2,s.pos+Vector3(randf_range(-14,14),randf_range(-4,4),randf_range(-14,14)))
					e.home=s.pos
func add_city(k,p,own,lv=1):
	var c=City.new()
	net.add_child(c)
	c.setup(k,lv,own)
	c.position=p
	c.id=nid
	nid+=1
	cities.append(c)
	apply_city(c)
	c.hp=c.maxhp
	c.title=Data.CITY[k].name
	if Data.FORMS.has(k) and own!=1 and cities.filter(func(q): return q!=c and q.kind==k and q.form==0).size()>cities.filter(func(q): return q!=c and q.kind==k and q.form==1).size():
		c.reform()
	var gr=RandomNumberGenerator.new()
	gr.seed=hash(k)+c.id*977+int(p.x*7)
	c.gov=People.new_gov(gr)
	return c
func apply_city(c):
	if c is Mem:
		return
	c.vary()
	c.stats()
	if c.owner_id==0:
		c.maxhp*=(1.0+gr.v("cityhp")+gr.cv(c,"cityhp")+gr.cv(c,"l_hp"))*(1.25 if c.gov.get("t","")=="stubborn" else 1.0)*fn.tough(cur)
	if c.owner_id==1:
		c.maxhp*=1.0+.22*(tier_()-1)
	c.hp=min(c.hp,c.maxhp)
func city(i):
	if kin!=null:
		return kin.who.get(i)
	for c in cities:
		if c.id==i:
			return c
	return null
func add_ship(cl,s,p,hu=false):
	var h=Ship.new()
	h.hush=hu
	net.add_child(h)
	h.setup(cl,s)
	h.ar=cur
	h.position=p
	h.home=p
	apply_ship(h)
	h.hp=h.maxhp
	h.sh=h.maxsh
	h.think=randf()
	yd.christen(h)
	ships.append(h)
	h.title=Data.SHIP[cl].name
	foe_paint(h)
	return h
func foe_mod(h):
	# each galaxy's enemy fights its own way
	if h.side!=2 or h.boss!=null:
		return
	match Data.GAL[Data.gal_of(cur)].theme:
		"machines":
			h.maxhp*=1.4
			h.spdk*=.8
			h.turnk*=.75
		"swarm":
			h.maxhp*=.5
			h.maxsh*=.5
			h.dmgk*=.5
		"shard":
			h.maxsh=h.maxsh*2.2+h.maxhp*.25
		"abyss":
			h.dmgk*=1.25
const SIG={
	undead={n="Lantern hulk",c="cruiser",body="hulk",bl=30.0,hp=2.4,dmg=.8,sp=.55,d="A dead warship with a lamp lit in it. Every few seconds, the dead round it get up again."},
	machines={n="Siege engine",c="monitor",body="",bl=0.0,hp=2.0,dmg=1.3,sp=.7,d="Stops out of reach of your guns and shells your bubbles from there. Go out and meet it."},
	swarm={n="Brood mother",c="cruiser",body="b_brood",bl=24.0,hp=2.2,dmg=.5,sp=.8,d="Lets loose a clutch of small ships every few seconds. Kill her and the rest scatter."},
	shard={n="Prism",c="frigate",body="b_prism",bl=10.0,hp=1.6,dmg=.6,sp=1.0,d="Feeds its shields to every ship round it. Bring it down first."},
	abyss={n="Lurker",c="cruiser",body="",bl=0.0,hp=1.5,dmg=2.2,sp=1.2,hush=true,d="Can't be seen until it's close, and its first shot is the worst."}}
# what each enemy flies most: the more often a class is written, the more often you see it
const BANDS={swarm=["fighter","fighter","dart","dart","fighter","corvette"],machines=["frigate","destroyer","frigate","corvette","destroyer","monitor"],shard=["lancer","frigate","corvette","lancer","dart"],undead=["corvette","frigate","corvette","cruiser","frigate"],abyss=["corvette","frigate","lancer","cruiser","dart"]}
func theme_here():
	return Data.GAL[Data.gal_of(cur)].theme
func spawn_sig(p,tg,road=null):
	var th=theme_here()
	var S=SIG.get(th)
	if S==null:
		return null
	var s=add_ship(S.c,2,p,S.get("hush",false))
	if S.body!="":
		s.body=S.body
		s.blen=S.bl
		s.remodel()
	if cur==view and T-float(get_meta("sting_t",-99.0))>20.0:
		set_meta("sting_t",T)
		play("s_"+th)
	s.title=S.n
	s.set_meta("sig",th)
	s.maxhp*=S.hp
	s.hp=s.maxhp
	s.dmgk*=S.dmg
	s.spdk*=S.sp
	s.loot=hg.roll(hg.drop_tier(),.3)
	foe_paint(s)
	s.home=p
	s.order="raid"
	s.guard=tg
	s.road=road
	s.fl=T+60.0
	s.goal=tg.position if tg!=null else (road.pts[road.pts.size()/2] if road!=null else Vector3.ZERO)
	raider(s)
	if th=="abyss":
		s.cloak=true
	if th=="undead":
		# the lamp somebody left burning in her
		var lp=MeshInstance3D.new()
		lp.mesh=City.mesh("b_lamp_0")
		lp.position=Vector3(0,6.6,7)
		lp.scale=Vector3.ONE*.75
		lp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.mi.add_child(lp)
		var gm=ShaderMaterial.new()
		gm.shader=load("res://shaders/sprite.gdshader")
		gm.set_shader_parameter("col",Vector3(.4,1.0,.55)*.8)
		gm.set_shader_parameter("core",.05)
		gm.set_shader_parameter("rays",.4)
		gm.set_shader_parameter("fade",.6)
		var gq=QuadMesh.new()
		gq.size=Vector2(2,2)
		var gn=MeshInstance3D.new()
		gn.mesh=gq
		gn.material_override=gm
		gn.scale=Vector3.ONE*13.0
		gn.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lp.add_child(gn)
	quiet("%s: %s"%[S.n,S.d],"ffb08a")
	if not gal_said.has("sig_"+th):
		gal_said["sig_"+th]=1
		notify("%s is with them. %s"%[Data.An(S.n.to_lower()),S.d],"ffb08a")
	return s
func sig_ai(s,dt):
	# the signature ships each do one thing nothing else does
	var th=str(s.get_meta("sig"))
	var st=float(s.get_meta("st",3.0))-dt
	s.set_meta("st",st)
	match th:
		"undead":
			if st<=0.0:
				s.set_meta("st",11.0)
				var n=ships.filter(func(x): return x.has_meta("risen") and x.hp>0).size()
				if n<10:
					for i in 2:
						var q=add_ship(["corvette","frigate"][i],2,s.position+Vector3(randf_range(-14,14),randf_range(-5,5),randf_range(-14,14)))
						q.set_meta("risen",1)
						q.maxhp*=.5
						q.hp=q.maxhp
						q.sh=0.0
						q.title="Risen "+q.title.to_lower()
						q.order="raid"
						q.guard=s.guard
						q.road=s.road
						q.home=s.home
						raider(q,s)
						q.repaint("7fe0a0")
						if cur==view:
							boom(q.position,1.6,true)
		"swarm":
			if st<=0.0:
				s.set_meta("st",14.0)
				var n=ships.filter(func(x): return x.side==2 and x.cls=="fighter").size()
				if n<24:
					for i in 3:
						var q=add_ship("fighter",2,s.position+Vector3(randf_range(-6,6),randf_range(-3,3),randf_range(-6,6)))
						q.order="raid"
						q.guard=s.guard
						q.road=s.road
						q.home=s.home
						q.title="Brood"
						raider(q,s)
		"shard":
			if st<=0.0:
				s.set_meta("st",1.0)
				for o in ships:
					if o.side==2 and o!=s and o.hp>0 and o.position.distance_to(s.position)<60.0:
						o.sh=minf(o.maxsh,o.sh+o.maxsh*.07)
		"machines":
			# it stops out of reach and shells: the only way to stop it is to go and get it
			var tg=s.guard if valid(s.guard) and s.guard is City else null
			if tg!=null and s.position.distance_to(tg.position)<tg.radius()+95.0:
				s.vel*=.9
				s.position+=s.vel*dt
				s.look_at(tg.position,Vector3.UP)
				s.cd-=dt
				if s.cd<=0.0:
					s.cd=4.5
					fire(s,tg,38.0*s.dmgk*(1.0+.15*(tier_()-1)),0)
				return true
		"abyss":
			var near_=ships.any(func(o): return o.side==0 and o.position.distance_to(s.position)<42.0) or cities.any(func(c): return c.owner_id==0 and c.position.distance_to(s.position)<c.radius()+30.0)
			if s.cloak and near_:
				s.cloak=false
				s.set_meta("amb",1)
				if cur==view:
					boom(s.position,2.2,true)
					quiet("A lurker has come out of the dark.","ff9a7a")
	return false
func foe_ai(s,dt):
	# the ordinary ships of each galaxy have habits too
	if s.side!=2 or s.boss!=null:
		return false
	if s.has_meta("sig") and sig_ai(s,dt):
		return true
	if s.has_meta("capt") and sg.here!=null and sg.here.s==s:
		sg.ai(s,dt)
	if theme_here()=="shard" and s.maxsh>0:
		# hit and run: when its shield is down it backs off to let it grow back
		if s.sh<=0.0 and s.order=="raid" and not s.has_meta("back"):
			s.set_meta("back",T+12.0)
			s.order="flee"
			s.fl=T+12.0
			s.goal=s.home
		elif s.has_meta("back") and T>float(s.get_meta("back")):
			s.remove_meta("back")
			if valid(s.guard):
				s.order="raid"
	return false
static var _plume={}
func foe_col():
	var c=Data.THEMES[theme_here()].glow
	return Color(c[0],c[1],c[2],1) if theme_here()!="raiders" else Color(1.0,.22,.08,1)
func foe_paint(h):
	if h.side==2 and theme_here()!="raiders" and h.boss==null:
		# their engines burn in their galaxy's colour
		var th=theme_here()
		if not _plume.has(th):
			var m=ShaderMaterial.new()
			m.shader=load("res://shaders/plume.gdshader")
			var c=Data.THEMES[th].glow
			m.set_shader_parameter("col",Vector3(c[0],c[1],c[2]))
			m.render_priority=1
			_plume[th]=m
		for n in h.plumes:
			if is_instance_valid(n):
				n.material_override=_plume[th]
	var T_=Data.THEMES[Data.GAL[Data.gal_of(cur)].theme]
	if h.side==2 and T_.paint!="" and h.boss==null:
		h.repaint(T_.paint)
func apply_ship(h):
	if h is Mem:
		return
	if h.boss!=null:
		return
	if h.side!=0:
		var nk=(1.0+(.13*(tier_()-1) if h.side==2 else 0.0))*(ng_k() if h.side==2 or h.side==4 else 1.0)
		h.stats(nk*[.85,1.0,1.1,1.25][diff],nk)
		h.dmgk=nk*[.8,1.0,1.1,1.25][diff]
		foe_mod(h)
		if h.has_meta("hk"):
			var hk=float(h.get_meta("hk"))
			h.maxhp*=hk
			h.maxsh*=hk
			h.dmgk*=sqrt(hk)
		h.hp=min(h.hp,h.maxhp)
		h.sh=min(h.sh,h.maxsh)
		return
	if h.parts.is_empty() and Hangar.SLOTS.has(h.cls):
		h.parts=hg.standard(h.cls if h.stage==0 else "scout%d"%(h.stage+1))
	var P=hg.stats(h)
	h.fx=P
	var gk=""
	for p_ in h.parts:
		if p_!=null and p_.s=="guns":
			gk=p_.k
			break
	h.set_meta("gun",gk)
	var v=1.0+[0,.03,.06,.10][h.rk]
	var tr=Grow.CAPX[h.tr][2] if h.tr>=0 else {}
	var O=h.officer
	var has=h.parts.size()>0
	var m=hg.manned(h)
	var wk=Data.WAYK[h.stage] if h.cls=="scout" else 1.0
	h.stats(wk*(1.0+gr.v("hull")+.01*eco.refs.hull+tr.get("hull",0.0))*P.hull*v,(1.0+gr.v("shield")+tr.get("shield",0.0)+(.08 if O=="orin" else 0.0))*P.cap*wk)
	h.dmgk=(Data.WAYKD[h.stage] if h.cls=="scout" else 1.0)*(1.0+gr.v("dmg")+cf("voss",.02)+.01*eco.refs.guns+tr.get("dmg",0.0)+(.06 if O=="voss" else 0.0)+(gr.v("d_small") if h.cls in ["fighter","corvette","dart","lancer"] else gr.v("d_big") if h.cls in ["cruiser","flagship","monitor","carrier"] else 0.0))*fm("dmg")*(P.dmg if has else 1.0)*v*(.55+.45*m)
	if h.cls=="scout":
		h.maxhp*=1.0+hg.wfx(h,"hull")
		h.maxsh*=1.0+hg.wfx(h,"cap")
		h.dmgk*=1.0+hg.wfx(h,"dmg")
	h.spdk=(1.0+gr.v("speed")+tr.get("speed",0.0)+(.06 if O=="iona" else 0.0)+hg.wfx(h,"speed"))*P.speed*(.7+.3*m)
	h.turnk=P.turn*(1.12 if O=="iona" else 1.0)*(1.0+hg.wfx(h,"turn"))
	h.rngk=P.rng*(1.0+.25*hg.wfx(h,"sense"))
	h.dk=1.0-P.dodge-(.06 if O=="nyra" else 0.0)
	h.sh=min(h.sh,h.maxsh)
	h.hp=min(h.hp,h.maxhp)
	if has:
		h.dress(Hangar.slots(h))
func road_tier():
	var lv=1
	for c in cities:
		if c.owner_id==0 and c.kind=="home":
			lv=maxi(lv,c.level)
	return 1+int(lv>=2)+int(lv>=4)+int(lv>=6)
func remake_roads():
	# only when the home cities have grown enough for a better road
	var rt=road_tier()
	for l in links:
		if is_instance_valid(l.node) and int(l.get("rt",0))!=rt:
			lay(l)
# roads are long and full of small parts, so their shapes are worked out on another core and put down when they're ready
var laying=[]
func lay(l):
	var h={a=null}
	var pts=l.pts
	var red=l.a.owner_id==1
	var lk=link_kind(l.a,l.b)
	var rt=road_tier() if not red else 1
	l.rt=road_tier()
	for q in laying:
		if q.node==l.node:
			q.node=null
	laying.append({node=l.node,h=h,id=WorkerThreadPool.add_task(func(): h.a=link_arrays(pts,red,lk,rt),false)})
func lay_tick(n=2):
	var i=0
	while i<laying.size() and n>0:
		var q=laying[i]
		if not WorkerThreadPool.is_task_completed(q.id):
			i+=1
			continue
		WorkerThreadPool.wait_for_task_completion(q.id)
		laying.remove_at(i)
		if q.node!=null and is_instance_valid(q.node) and q.h.a!=null:
			var m=ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,q.h.a,[],{},(Mesh.ARRAY_CUSTOM_RGBA_HALF<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)|(Mesh.ARRAY_CUSTOM_RGBA8_UNORM<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
			q.node.mesh=m
			n-=1
func laid():
	# wait for every road, for pictures and tests
	while laying.size()>0:
		if not WorkerThreadPool.is_task_completed(laying[0].id):
			OS.delay_msec(2)
		lay_tick(99)
func mine():
	return cities.filter(func(c): return c.owner_id==0)
func nem_cities():
	return cities.filter(func(c): return c.owner_id==1)
# ------------------------------------------------------------ links between bubbles
func link_pts(a,b):
	var A=a.position
	var B=b.position
	var d=B-A
	d.y=0
	d=d.normalized()
	var s=Vector3(-d.z,0,d.x)
	var ra=10.0*(a.base_scale() if a is City else a.bs)
	var rb=10.0*(b.base_scale() if b is City else b.bs)
	var ya=-.30*ra
	var yb=-.30*rb
	var p0=A+d*ra*.965+Vector3(0,ya,0)
	var p3=B-d*rb*.965+Vector3(0,yb,0)
	var L=p0.distance_to(p3)
	var w=L*.22*(1 if (a.id+b.id)%2 else -1)
	var p1=p0+d*L*.36+s*w
	var p2=p3-d*L*.36-s*w
	var n=int(max(8,L/.9))
	var pts=PackedVector3Array()
	for i in n+1:
		var t=float(i)/n
		pts.append(p0.bezier_interpolate(p1,p2,p3,t)-Vector3(0,sin(t*PI)*1.2,0))
	return pts
func add_link(a,b):
	var pts=link_pts(a,b)
	var n=pts.size()-1
	var red=a.owner_id==1
	var node=MeshInstance3D.new()
	node.material_override=link_mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	net.add_child(node)
	var l={a=a,b=b,pts=pts,node=node,rt=0}
	lay(l)
	links.append(l)
	# the line goes into each bubble through a brass arch with glass doors
	for e in [[0,1,a],[n,n-1,b]]:
		if not (e[2] is City):
			continue
		var dn=MeshInstance3D.new()
		dn.mesh=City.mesh("tdoor_0")
		City.fade(dn)
		dn.material_override=link_mat
		dn.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var p0:Vector3=pts[e[0]]
		var dir:Vector3=(pts[e[1]]-p0)
		dir.y=0
		dn.transform=Transform3D(Basis.looking_at(dir.normalized(),Vector3.UP).scaled(Vector3.ONE*.9),p0-Vector3(0,.12,0))
		node.add_child(dn)
	# the gantry near each end names the place you're heading for
	if n>19:
		for e in [[7,1,b],[n-7,-1,a]]:
			# the same direction link_mesh gives the board, so the words lie flat on it
			var p0:Vector3=pts[e[0]]
			var dir:Vector3=(pts[e[0]+1]-pts[e[0]-1])*e[1]
			dir.y=0
			dir=dir.normalized()
			var lb=Label3D.new()
			lb.text=str(e[2].title) if "title" in e[2] else ""
			lb.font_size=46
			lb.pixel_size=minf(.0042,1.1/(maxf(1.0,lb.text.length())*.55*46.0))
			lb.modulate=Color(1,.88,.6)
			lb.outline_size=0
			lb.no_depth_test=false
			lb.double_sided=false
			lb.transform=Transform3D(Basis.looking_at(dir,Vector3.UP),p0+Vector3.UP*2.12-dir*.02)
			node.add_child(lb)
	for i in max(1,int(n/13)):
		tram_data.append({l=l,t=randf()*n,v=(1 if i%2 else -1)*randf_range(2.6,3.8),gd=false})
	if GOODS.has(link_kind(a,b)):
		tram_data.append({l=l,t=randf()*n,v=randf_range(1.6,2.1)*(1 if randf()<.5 else -1),gd=true,k=link_kind(a,b)})
	return l
var TRAM_M=["tram","tram","tram2","tram2","tram3"].map(func(x): return City.mesh(x+"_0"))
const GOODS=["mining","foundry","farm","ice","energy","shipyard"]
func link_kind(a,b):
	for c in [a,b]:
		if c is City and c.kind!="home" and c.kind!="relay":
			return c.kind
	return ""
static func link_arrays(pts,red,lk,rt):
	var V=PackedVector3Array()
	var N=PackedVector3Array()
	var C=PackedColorArray()
	var B=PackedByteArray()
	var A=PackedByteArray()
	var I=PackedInt32Array()
	var bk=func(v,e):
		var b=PackedByteArray()
		b.resize(8)
		b.encode_half(0,v*1.15)
		b.encode_half(2,v*.95)
		b.encode_half(4,v*.72)
		b.encode_half(6,e)
		return b
	var quad=func(a,b,c,d,nn,col,lit,e,dt):
		var k=V.size()
		for q in [a,b,c,d]:
			V.append(q)
			N.append(nn)
			C.append(col)
		for q in 4:
			B.append_array(bk.call(lit,e))
			A.append_array(PackedByteArray([150,110,dt*64-(1 if dt>0 else 0),0]))
		if (b-a).cross(c-a).dot(nn)>0:
			I.append_array(PackedInt32Array([k,k+2,k+1,k,k+3,k+2]))
		else:
			I.append_array(PackedInt32Array([k,k+1,k+2,k,k+2,k+3]))
	var deck=Color(.36,.35,.36) if not red else Color(.2,.14,.15)
	var rail=Color(.62,.52,.4) if not red else Color(.42,.13,.11)
	var lampc=Color(1,.82,.5) if not red else Color(1,.2,.1)
	var box=func(c,x,y,z,hx,hy,hz,col,lit,e):
		for q in [[x,y,z,hx,hy,hz],[y,z,x,hy,hz,hx],[z,x,y,hz,hx,hy]]:
			for sg in [1,-1]:
				var o=c+q[0]*q[3]*sg
				quad.call(o+q[1]*q[4]+q[2]*q[5],o-q[1]*q[4]+q[2]*q[5],o-q[1]*q[4]-q[2]*q[5],o+q[1]*q[4]-q[2]*q[5],q[0]*sg,col,lit,e,0 if e>0 else 3)
	var up=Vector3.UP
	var P=[]
	for i in pts.size():
		var t=(pts[min(i+1,pts.size()-1)]-pts[max(i-1,0)]).normalized()
		P.append([pts[i],Vector3(-t.z,0,t.x).normalized(),t])
	for i in P.size()-1:
		var a=P[i]
		var b=P[i+1]
		var lit=.75 if i%4<2 else .42
		var pr=[[-.78,-.12],[-.78,.16],[-.66,.16],[-.66,0.0],[.66,0.0],[.66,.16],[.78,.16],[.78,-.12],[.45,-.34],[-.45,-.34],[-.78,-.12]]
		for j in 10:
			var u=pr[j]
			var v=pr[j+1]
			var e=Vector2(v[0]-u[0],v[1]-u[1]).normalized()
			var nn=a[1]*-e.y+up*e.x
			quad.call(a[0]+a[1]*u[0]+up*u[1],a[0]+a[1]*v[0]+up*v[1],b[0]+b[1]*v[0]+up*v[1],b[0]+b[1]*u[0]+up*u[1],nn,deck if j==3 else rail,lit if j<7 else .2,0.0,2 if j==3 else 3)
		if i%2==0:
			box.call((a[0]+b[0])/2+up*.012,a[1],up,a[2],.03,.006,.22,Color(.9,.83,.65),.8,0.0)
		if i%4==1 and i>1 and i<P.size()-2:
			for sd in [-1,1]:
				box.call(a[0]+a[1]*.74*sd+up*.45,a[1],up,a[2],.03,.32,.03,rail,.5,0.0)
				box.call(a[0]+a[1]*.66*sd+up*.78,a[1],up,a[2],.11,.04,.07,lampc,.7,.95)
		if i%3==0:
			box.call(a[0]-up*.5,a[1],up,a[2],.36,.2,.08,rail,.22,0.0)
			box.call(a[0]-up*.2,a[1],up,a[2],.82,.05,.05,lampc,.3,.35 if i%6==0 else 0.0)
		# each line takes something from the biome it serves
		if lk in ["farm","garden"] and i%3==1:
			for sd in [-1,1]:
				box.call(a[0]+a[1]*.9*sd+up*.05,a[1],up,a[2],.12,.08,.2,Color(.45,.3,.18),.5,0.0)
				box.call(a[0]+a[1]*.9*sd+up*.17,a[1],up,a[2],.1,.06,.18,Color(.3,.62,.25) if lk=="farm" else Color(.5,.75,.35),.7,0.0)
		elif lk=="ice" and i%2==0:
			box.call(a[0]-up*.38,a[1],up,a[2],.05,.16,.05,Color(.75,.9,1.0),.9,.25)
			box.call(a[0]+a[1]*.72+up*.2,a[1],up,a[2],.05,.05,.25,Color(.85,.95,1.0),.9,0.0)
		elif lk=="energy":
			box.call((a[0]+b[0])/2-up*.42+a[1]*.3,a[1],up,a[2],.04,.04,a[0].distance_to(b[0])*.5,Color(.25,.25,.28),.4,0.0)
			if i%4==0:
				box.call(a[0]-up*.42+a[1]*.3,a[1],up,a[2],.08,.08,.08,Color(.5,.85,1.0),.9,2.2)
		elif lk in ["mining","foundry"] and i%2==0:
			box.call(a[0]+a[1]*1.0+up*.05,a[1],up,a[2],.16,.06,.3,Color(.3,.28,.26),.4,0.0)
			box.call(a[0]+a[1]*1.0+up*.13,a[1],up,a[2],.1,.04,.2,Color(.55,.38,.22) if lk=="mining" else Color(1,.5,.15),.7,1.2 if lk=="foundry" else 0.0)
		elif lk=="research" and i%3==0:
			for sd in [-1,1]:
				box.call(a[0]+a[1]*.78*sd+up*.2,a[1],up,a[2],.02,.02,.2,Color(.75,.5,1.0),.9,2.0)
		elif lk=="military" and i%2==0:
			for sd in [-1,1]:
				box.call(a[0]+a[1]*.84*sd,a[1],up,a[2],.04,.2,.3,Color(.32,.3,.3),.5,0.0)
				box.call(a[0]+a[1]*.86*sd+up*.05,a[1],up,a[2],.02,.04,.3,Color(.7,.15,.12),.6,0.0)
		elif lk=="shipyard" and i%2==1:
			box.call(a[0]-up*.36,a[1],up,a[2],.7,.035,.05,Color(.95,.6,.15),.8,0.0)
		# lane edges, so the deck reads as a road and not a plank
		if i%2==0:
			for sd in [-1,1]:
				box.call((a[0]+b[0])/2+a[1]*.54*sd+up*.011,a[1],up,a[2],.012,.005,a[0].distance_to(b[0])*.42,Color(.92,.9,.82),.75,0.0)
		# a pylon now and then, hanging into the dark with a beacon at the bottom
		if i%11==5 and i>4 and i<P.size()-5:
			box.call(a[0]-up*1.15,a[1],up,a[2],.07,.8,.07,rail,.3,0.0)
			box.call(a[0]-up*.45,a[1],up,a[2],.42,.05,.06,rail,.3,0.0)
			box.call(a[0]-up*1.98,a[1],up,a[2],.09,.05,.09,lampc,.7,1.2)
		# sign gantries near each end, high enough for the trams to pass under
		if (i==7 or i==P.size()-8) and P.size()>20:
			for sd in [-1,1]:
				box.call(a[0]+a[1]*.86*sd+up*1.2,a[1],up,a[2],.035,1.2,.035,rail,.6,0.0)
			box.call(a[0]+up*2.36,a[1],up,a[2],.9,.05,.04,rail,.6,0.0)
			box.call(a[0]+up*2.12,a[1],up,a[2],.62,.16,.012,Color(.12,.26,.18),.5,0.0)
			for sd in [-1,1]:
				box.call(a[0]+a[1]*.86*sd+up*2.46,a[1],up,a[2],.05,.05,.05,lampc,.7,1.1)
		# banners on the lamp posts once the road is upgraded, in the colours of the place it serves
		if rt>=2 and i%4==1 and i>1 and i<P.size()-2:
			var bc={farm=Color(.35,.6,.25),garden=Color(.4,.7,.45),ice=Color(.6,.8,1.0),energy=Color(.3,.6,.95),mining=Color(.7,.45,.22),foundry=Color(.85,.35,.12),research=Color(.55,.4,.85),military=Color(.6,.15,.12),shipyard=Color(.9,.6,.15)}.get(lk,Color(.75,.55,.3))
			for sd in [-1,1]:
				box.call(a[0]+a[1]*.74*sd+up*.56,a[1],up,a[2],.012,.13,.09,bc,.7,0.0)
		# goods run on their own rail slung under the road, so they never meet the trams
		if rt>=2 and GOODS.has(lk):
			box.call((a[0]+b[0])/2-up*.66,a[1],up,a[2],.05,.04,a[0].distance_to(b[0])*.5,Color(.3,.28,.27),.35,0.0)
			if i%3==0:
				box.call(a[0]-up*.5,a[1],up,a[2],.025,.14,.025,rail,.3,0.0)
		# the roads grow with the home city: rails, then a truss underneath, then lit arches
		if rt>=2:
			for sd in [-1,1]:
				box.call((a[0]+b[0])/2+a[1]*.72*sd+up*.34,a[1],up,a[2],.018,.018,a[0].distance_to(b[0])*.5,rail,.6,0.0)
			if i%2==1:
				for sd in [-1,1]:
					box.call((a[0]+b[0])/2+a[1]*.33*sd+up*.012,a[1],up,a[2],.015,.006,.18,Color(.95,.8,.4),.8,0.0)
		if rt>=3 and i%2==0:
			var m_=(a[0]+b[0])/2
			box.call(m_-up*.62,a[1],up,a[2],.5,.03,.03,rail,.3,0.0)
			for sd in [-1,1]:
				box.call(m_+a[1]*.38*sd-up*.47,a[1],up,a[2],.03,.17,.03,rail,.3,0.0)
		if rt>=4 and i%5==2 and i>2 and i<P.size()-3:
			for k in 9:
				var an=PI*k/8.0
				var an2=PI*(k+1)/8.0
				var p1=a[0]+a[1]*cos(an)*.86+up*(.16+sin(an)*1.35)
				var p2=a[0]+a[1]*cos(an2)*.86+up*(.16+sin(an2)*1.35)
				if k<8:
					box.call((p1+p2)/2,a[1],up,a[2],.03,.03,.03,rail,.6,0.0)
					box.call(p1.lerp(p2,.5),(p2-p1).normalized(),a[2],(p2-p1).normalized().cross(a[2]),p1.distance_to(p2)*.5,.022,.04,rail,.55,0.0)
			box.call(a[0]+up*1.52,a[1],up,a[2],.08,.05,.08,lampc,.8,1.6)
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[0]=V
	arr[1]=N
	arr[3]=C
	arr[Mesh.ARRAY_CUSTOM0]=B
	arr[Mesh.ARRAY_CUSTOM1]=A
	arr[Mesh.ARRAY_INDEX]=I
	return arr
# ------------------------------------------------------------ building & economy
func can(cost):
	for k in cost:
		if res[k]<cost[k]:
			return false
	return true
func pay(cost):
	for k in cost:
		res[k]-=cost[k]
func spot(par,r=34.0):
	var best=null
	var bs=1e9
	var B=Data.BS
	r*=B
	for ring in [r,r+12*B,r+26*B,r+42*B,r+64*B,r+95*B]:
		for i in 18:
			var a=i*TAU/18+.35+par.id*.7
			var p=par.position+Vector3(cos(a)*ring,0,sin(a)*ring)
			p.y=clampf(sin(p.x*.047+cur*1.7)*cos(p.z*.041+cur)*30.0,par.position.y-(28.0 if r>60*B else 15.0)*B,par.position.y+(28.0 if r>60*B else 15.0)*B)
			var s=p.distance_to(Vector3(-30,0,20))*.06+ring*.5
			var ok=true
			for c in cities:
				var d=c.position.distance_to(p)
				if d<24.0*B:
					ok=false
					break
				s+=max(0.0,60.0*B-d)*.12
			if ok:
				for g in portals:
					if g.pos.distance_to(p)<75:
						ok=false
			if ok:
				for g in signals:
					if not g.done and g.pos.distance_to(p)<50:
						ok=false
			if ok:
				for l in links:
					if l.pts[l.pts.size()/2].distance_to(p)<20:
						ok=false
						break
			if ok and s<bs:
				bs=s
				best=p
		if best!=null:
			break
	return best
func home_of(c):
	if c==null:
		return null
	if c.kind=="home" and c.owner_id==0:
		return c
	var p=city(c.parent_i)
	return p if p and p.kind=="home" else null
func specialists(h):
	return cities.filter(func(c): return c.owner_id==0 and c.parent_i==h.id and c.kind!="home")
func slots(h):
	return specialists(h).filter(func(c): return not c.extra).size()
func slot_max(h):
	return 9+maxi(0,h.level-6) if cur==0 else 2+h.level+maxi(0,fn.rank(cur)-1)
func build_cost(k):
	var n=mine().filter(func(c): return c.kind==k).size()
	var tot=mine().size()
	var f=(1.0+.16*n)*(1.0+(.16 if Data.big else .26)*max(0,tot-2))*fm("build")*max(.5,1.0+gr.v("build"))*pace*cost_k()
	var o={}
	for q in Data.CITY[k].cost:
		o[q]=int(Data.CITY[k].cost[q]*f)
	return o
func build(k,par=null):
	if par==null:
		par=home_of(sel_city) if k!="home" else (sel_city if sel_city and sel_city.owner_id==0 else null)
	if par==null or par.owner_id!=0:
		par=mine().filter(func(c): return c.kind=="home")[0]
	if cur!=0 and k!="home" and not k in Data.place(cur).kinds:
		notify("%s is no place for %s."%[A_().name,Data.an(Data.CITY[k].name)],"ff9a7a")
		return null
	if cur!=0 and not wd.supplied(cur):
		notify("Nothing can be built here until supplies get through.","ff9a7a")
		return null
	if k!="home" and slots(par)>=slot_max(par):
		# another Home City may have room: the nearest that does takes it
		var others=mine().filter(func(c): return c.kind=="home" and not c.dead and c!=par and slots(c)<slot_max(c))
		others.sort_custom(func(a,b): return a.position.distance_to(par.position)<b.position.distance_to(par.position))
		if others.size()>0:
			quiet("%s is full, so it's going up beside %s."%[par.title,others[0].title],"9fd8ff")
			par=others[0]
	if k!="home" and slots(par)>=slot_max(par):
		notify("%s already anchors %d specialists."%[par.title,slot_max(par)]+(" Found another Home City." if cur==0 else " Raise its level for more room."),"ff9a7a")
		return null
	var cost=build_cost(k)
	if not can_here(cost):
		notify("Not enough resources for "+Data.CITY[k].name+".","ff9a7a")
		return null
	var p=spot(par,72.0 if k=="home" else 33.0)
	if p==null and k=="home":
		for q in mine():
			if p==null and q.kind=="home":
				par=q
				p=spot(q,72.0)
	if p==null:
		notify("No clear space beside "+par.title+".","ff9a7a")
		return null
	pay(cost if cur==0 else {cr=cost.get("cr",0)})
	gr.gain("mara",8)
	var c=add_city(k,p,0)
	if cur!=0:
		ind.order(c,cost,false)
	c.parent_i=par.id
	c.grow=1.0
	c.scale=Vector3.ONE*.05
	add_link(par,c)
	stats_.built+=1
	play("build")
	if k=="home":
		c.title=["Cinderwick","Ashgate","Lanternfall","Brasshaven","Kilnmoor","Coalreach","Amberlock","Gearholt","Tallowmere","Sootspire","Hearthdeep","Rivetrow","Glassmere","Copperlea"][(mine().filter(func(q): return q.kind=="home").size()-2)%14]
	if cur!=0 and not c.need.is_empty():
		notify("%s is laid out. It opens when everything has been delivered."%c.title,"f2c46d")
	else:
		c.all={}
		notify(c.title+" founded.","f2c46d")
	return c
func can_here(cost):
	return can(cost) if cur==0 else res.cr>=cost.get("cr",0)
func up_cost(c):
	var o={}
	for q in Data.CITY[c.kind].cost:
		o[q]=int(Data.CITY[c.kind].cost[q]*(.6*pow(1.42,c.level-1))*pace*cost_k()*fm("upgrade")*max(.5,1.0+gr.v("up")+gr.cv(c,"l_up"))*(.92 if c.gov.get("t","")=="thrifty" else 1.0))
	if o.is_empty():
		o={cr=400*c.level,metal=160*c.level}
	if c.level>=6:
		for q in o:
			o[q]=int(o[q]*(4.0 if q=="cr" else .7))
	var mt=o.get("metal",100)
	if c.level>=2:
		o.ore=int(o.get("ore",0)+mt*(.5+.25*c.level))
		if c.level>=3:
			o.energy=int(o.get("energy",0)+mt*.22*c.level)
			o.water=int(o.get("water",0)+mt*.18*c.level)
	# past the first few levels a city is made of finer things
	var fk=pow(1.42,c.level-1)*pace*cost_k()*fm("upgrade")*max(.5,1.0+gr.v("up")+gr.cv(c,"l_up"))
	if c.level>=2:
		o.parts=int(3.0*fk)
	if c.level>=3:
		o.glass=int(o.get("glass",0)+4.0*fk)
	if c.level>=5:
		o.instr=maxi(1,int(.5*fk))
	if c.level>=8:
		var nk=ind.foreign(c)
		if nk!="":
			o[nk]=int(1.1*fk)
	return o
func level_max():
	return 6+maxi(0,mini(4,gals_reached()-1))
func upgrade(c):
	if c.level>=level_max():
		return
	if gr.dist_open(c):
		return notify("Choose a district for "+c.title+" first.","ff9a7a")
	if not c.need.is_empty():
		return
	var no=ind.grow_why(c)
	if no!="":
		return notify(no,"ff9a7a")
	var k=up_cost(c)
	if not can_here(k):
		notify("Not enough resources to upgrade.","ff9a7a")
		return
	if cur==0:
		pay(k)
	else:
		pay({cr=k.get("cr",0)})
		ind.order(c,k,true)
		if not c.need.is_empty():
			return notify("%s will grow when everything has been delivered."%c.title,"f2c46d")
		c.all={}
		c.up=false
	grown(c)
func grown(c):
	var hf=c.hp/c.maxhp
	c.level+=1
	gr.gain("mara",5+2*c.level)
	apply_city(c)
	c.hp=c.maxhp*hf
	play("build")
	ind.risen(c)
	if c.kind=="home" and c.level==3:
		ind.clock(c)
		gr.changed()
		if c.near:
			c.set_near(false)
			c.set_near(true)
	if c.kind=="home" and c.owner_id==0:
		remake_roads()
func health(c):
	return (.35+.65*clampf(c.hp/max(1.0,c.maxhp)/.9,0.0,1.0))*(.25 if c.mute>T else 1.0)
var kin=null
func sort_kin():
	kin={who={},kinds={}}
	for c in cities:
		if not kin.who.has(c.id):
			kin.who[c.id]=c
		if c.owner_id==0 and c.kind!="home":
			if not kin.kinds.has(c.parent_i):
				kin.kinds[c.parent_i]={}
			kin.kinds[c.parent_i][c.kind]=1
	rd2.sort_out()
func kinds_of(h):
	if kin!=null:
		return kin.kinds.get(h.id,{})
	var ty={}
	for s in specialists(h):
		ty[s.kind]=1
	return ty
func mult(c):
	var m=1.0+.12*(c.level-1)+gr.v("out")+minf(.2,gr.v("out_"+c.kind))+gr.cv(c,"out")
	var h=home_of(c)
	if c.kind=="home":
		m+=.02*kinds_of(c).size()
	elif h:
		m+=.02*h.level+(.03 if kinds_of(h).has("garden") else 0.0)
	m+=.04*c.comf
	if c.kind=="research":
		m*=(1.0+cf("orin",.03))*fm("rp")
	if c.mechs>0 and c.kind in ["mining","farm","ice","research","foundry"]:
		m*=1.0+.10*c.mechs
	m*=fm("out")*(.85+.3*c.mood/100.0)*(1.0+bon.get("all",0.0))*{tireless=1.04,grumbler=1.06}.get(c.gov.get("t",""),1.0)
	for b in boosts:
		m*=b[0]
	return m*eco.out_k(c)*sg.out_k(c)*sg.fest_k(c)*health(c)*maxf(c.roadk if c is Mem else rd2.k(c),fm0("roadfloor"))*rv.tax(cur)*(1.0 if areas[cur].get("fed",true) else .5)
func economy(dt):
	econ_begin(dt)
	while not econ_some(9999):
		pass
# the same sums a few places at a time, so a big empire doesn't do them all between two pictures
var er=null
func econ_begin(dt):
	er={dt=dt,tot={},by={},L=wd.live()+wd.Z.keys(),k=0}
	jb.memo={}
	for k in Data.RES:
		er.tot[k]=0.0
func econ_some(n):
	var o_=cur
	var tot=er.tot
	while n>0 and er.k<er.L.size():
		var i=er.L[er.k]
		er.k+=1
		n-=1
		var x={}
		if wd.W.has(i):
			wd.enter(i)
			x=area_econ(er.dt)
		elif wd.Z.has(i):
			x=areas[i].get("rate",{})
		else:
			continue
		var gk=Data.gal_of(i)
		er.by[gk]=er.by.get(gk,0.0)+float(x.get("cr",0.0))
		if i!=0:
			# goods stay where they're made until a ship brings them home. money and ideas travel by themselves
			tr.bank(i,x,er.dt)
			for k in ["cr","rp"]:
				tot[k]+=float(x.get(k,0.0))
		else:
			for k in x:
				tot[k]+=x[k]
	if er.k<er.L.size():
		wd.enter(o_)
		return false
	var q=er
	er=null
	tr.tick(q.dt,todo if beating else null)
	wd.enter(o_)
	empire_econ(q.dt,q.tot,q.by)
	return true
var todo=[]
var beating=false
func beat(dt):
	# what happens twice a second, a piece at a time: as many pieces in each picture as fit in a few thousandths of a second. if that isn't enough to
	# finish in time the next round simply covers a little longer. only when it's hopelessly behind does the rest go all at once
	if sim_acc>.5 and todo.is_empty() and er==null:
		var d=sim_acc
		sim_acc=0.0
		econ_begin(d)
		todo=[func(): wd.rest(d,true),func(): wd.slow_awake(d),func(): wd.works_tick(d); outer(d); st.tick(d); gd.tick(d),func(): slow_beat(d),func(): ind.tick(d)]
	var all_=dt>=.099 or sim_acc>2.5
	var u0=Time.get_ticks_usec()
	beating=true
	while er!=null or todo.size()>0 or wd.dq.size()>0:
		if er!=null:
			econ_some(maxi(3,er.L.size()/8))
		elif wd.dq.size()>0:
			wd.dreams(3)
		else:
			todo.pop_front().call()
		if not all_ and Time.get_ticks_usec()-u0>2600:
			break
	beating=false
func slow_beat(d):
	if cur==view:
		wayfarer_tick(d)
	rv.tick(d)
	hg.tick(d)
	jb.tick(d)
	sg.tick(d)
	bj.tick(d)
	nb.tick(d)
	vy.tick(d)
	fn.tick(d)
	ad.tick(d)
	pe.tick(d)
	sd.tick(d)
	hs.tick(d)
	cw.tick(d)
	nt.tick(d)
	fr.tick(d)
	plo.tick(d)
	asm.tick(d)
	if won and eco.ending=="" and ev==null:
		ev={e=throne_choice(),c=seat(),done=""}
		hud.show_event()
	event_tick(d)
func area_econ(dt,asleep=false):
	var r={}
	for k in Data.RES:
		r[k]=0.0
	sort_kin()
	ind.wish={}
	for c in mine():
		if c.hp<=0:
			c.eff=0
			continue
		if not c.up and not c.need.is_empty():
			continue
		gr.keep(c)
		var out_=ind.outs(c,cur)
		var use_=ind.uses(c)
		c.fit=maxf(0.0,c.fit-dt)
		if c.fit>0.0 or ind.idle(c,cur):
			out_={}
			use_={}
		var m=mult(c)
		var e=1.0
		var S_=tr.store(cur)
		for k in use_:
			if S_.get(k,0.0)<use_[k]*m*minf(dt,2.0)*2:
				e=min(e,.35 if c.kind!="foundry" and c.line==0 else .1)
		c.eff=lerpf(c.eff,e,.3)
		for k in use_:
			var u=use_[k]*m*c.eff*max(.4,1.0+gr.v("use")+gr.cv(c,"use"))
			r[k]-=u
		var am=A_().mul
		for k in out_:
			r[k]+=out_[k]*m*c.eff*(1.0+bon.get(k,0.0)+gr.v("r_"+k)+gr.cv(c,"r_"+k))*Data.PAY[tier_()]*am.get(k,1.0)*am.get("all",1.0)*eco.res_k(k)
		ind.serve(c,r,S_,dt)
		for e2 in gr.city_fx(c):
			for k in e2:
				if k.begins_with("x_"):
					r[k.substr(2)]+=e2[k]*Data.PAY[tier_()]*c.eff*health(c)
		gr.gov_tick(c,dt)
		if c.gov.get("t","")=="tinkerer":
			r.rp+=.02*c.level
		var mt=60.0+3.0*c.comf+eco.mood()+fn.mood(cur)+gr.v("mood")+gr.cv(c,"mood")-(18.0 if c.hp<c.maxhp*.5 else 0.0)+A_().get("mood",0)+fm0("mood")+{farm=3.0,garden=6.0}.get(c.kind,0.0)*c.mechs+sg.mood()+({beloved=14,grumbler=-10}.get(c.gov.get("t",""),0))-(22 if c.eff<.8 else 0)
		c.mood=move_toward(c.mood,clampf(mt,5,95),dt*.06)
	gr.keep(null)
	areas[cur].wn=ind.wish
	kin=null
	rd2.by=null
	for k in r:
		if r[k]>0.0:
			r[k]*=fn.out(cur,k)
	local_rate=r
	areas[cur].rate=r.duplicate()
	if not asleep:
		area_work(dt)
	return r
func empire_econ(dt,r,by={}):
	fr.bk=[]
	var c0=[float(r.cr)]
	# what each thing did to the credits, for the Books
	var note_=func(nm):
		if absf(r.cr-c0[0])>.005:
			fr.bk.append([nm,r.cr-c0[0]])
		c0[0]=r.cr
	r.cr-=fr.settle(by)
	c0[0]=r.cr
	var tk=1.0+cf("rusk",.04)
	r.ore+=fm0("ore")
	for fk in rl.flat:
		r[fk]+=rl.flat[fk]
	note_.call("Planets")
	for k in routes:
		if float(routes[k].cut)<=0.0:
			var rr=route_pay(k)
			r[rr[0]]+=rr[1]
	note_.call("Trade routes")
	if debt>0:
		r.cr-=.35
		debt=max(0.0,debt-.35*dt)
		if debt<=0:
			notify("The last of the debt is paid. {0} owes nobody.".format([founder.get("name","The founder")]),"f2c46d")
	note_.call("Paying off the debt")
	r.cr-=eco.upkeep()*max(.4,1.0+gr.v("upkeep"))
	note_.call("Crews and ships")
	r.cr+=gt.toll()
	note_.call("Gate tolls")
	if stats_.get("vtrade",0) and rv.over!="fallen":
		r.cr+=(2.0+rv.rel*.03)*tk
	for f in factions:
		if f.pact:
			r.cr+=(1.5+f.rel*.03)*tk
	note_.call("Treaties")
	for k in r:
		res[k]=max(0.0,res[k]+r[k]*dt if k in ["cr","rp"] or r[k]<=0.0 else maxf(res[k],minf(res[k]+r[k]*dt,ind.room.get(k,1e9))))
		rate[k]=r[k]+tr.inn.get(k,0.0)
	eco.tick(dt)
	if rp_target!="":
		var need=tech_cost(rp_target)
		var mat=Data.TECH[rp_target].get("mat",{})
		if res.rp>=need and can(mat):
			res.rp-=need
			pay(mat)
			tech[rp_target]=true
			notify("Research complete: "+Data.TECH[rp_target].name+".","c79bff")
			play("research")
			gr.gain("orin",30)
			var dn=rp_target
			rp_target=""
			if Data.TECH[dn].has("bld"):
				hud.toast("New building: %s. Open a bubble to put one in."%Builds.T[Data.TECH[dn].bld].name,"c79bff")
		gr.changed()
func area_work(dt):
	dep_tick()
	for c in mine():
		if c.queue.size()>0 and c.hp>0:
			var q=c.queue[0]
			q.t-=dt*(1.0+.12*(c.level-1)+.15*c.mechs+gr.v("yard")+gr.cv(c,"l_yard"))
			if q.t<=0:
				c.queue.pop_front()
				var n=1
				play("salvage")
				for i in n:
					var s=add_ship(q.c,0,c.position+Vector3(0,0,0)+Vector3(randf_range(-1,1),.6,1.0).normalized()*(c.radius()+4+i*2))
					s.goal=c.position+Vector3(randf_range(-12,12),randf_range(2,8),c.radius()+14+randf()*8)
					s.order="move"
					s.group=int(q.get("fl",0))
					var cn=mini(hg.need(s),int(hg.hands))
					s.crew=cn
					hg.hands-=cn
					apply_ship(s)
					s.hp=s.maxhp
					s.sh=s.maxsh
				quiet(Data.SHIP[q.c].name+" launched from "+c.title+".","7fd0ff")
				play("build")
		mend_city(c,dt)
	mend_ships(dt)
func cap_used():
	var n=used_by(ships)
	for c in mine():
		for q in c.queue:
			n+=Data.SHIP[q.c].cap
	for i in areas.size():
		if i!=cur:
			n+=areas[i].used
	for q in hg.lost:
		if not q.has("need"):
			n+=Data.SHIP[q.c].cap
	return int(ceil(n))
func used_by(list):
	var n=0.0
	for s in list:
		if s.side==0 and s.drone==null:
			n+=Data.SHIP[s.cls].cap
	return n
# berths: a fleet you can name, not a swarm
func cap_max():
	var n=cap_here()
	for i in areas.size():
		if i!=cur:
			n+=float(areas[i].cap)
	return int(3+2.2*sqrt(n)+eco.cap()+(2 if tech.has("flagship") else 0)+int(cf("voss",.5))+int(gr.v("cap")))+hired+fn.ground()*2+wr.got("yard")*2
func look_inside():
	# the closest zoom of all: into a building of the city you have chosen
	var c=sel_city if sel_city!=null and is_instance_valid(sel_city) and sel_city.owner_id==0 else seat()
	if c==null:
		return
	if c.blds.is_empty():
		hud.show_panel("city")
		return hud.toast("%s has no buildings yet. Choose one under Buildings."%c.title,"ffb08a")
	var i=int(c.get_meta("room_i",0))%c.blds.size()
	c.set_meta("room_i",i+1)
	room.open(c,c.blds[i])
func hull_max():
	return HULLS+hired/2+fn.ground()+int(2*fn.count("bastion"))+wr.got("yard")*2
func throne_choice():
	# the last choice: three anyone can make, and one more for each way this game was played
	var e=People.THRONE.duplicate(true)
	if stats_.kills>=400 or gt.beaten()>=12:
		e.o.append({l="Take their fleet and keep it flying",fx={ending="rule"},r="Every hull the Dominion built turns round at once. Somewhere a raider looks at the new flags and decides to farm instead."})
	if hired>=4:
		e.o.append({l="Hand the chair to your crews",fx={ending="crew"},r="They argue about it for a week. Then they paint the chair, and get on with it."})
	if vy.spared>0:
		e.o.append({l="Ask Vey to put the lamps out herself",fx={ending="vey"},r="She does it one at a time, with her thumb. When it's dark she says she'd quite like some supper. Voss has already put the pan on."})
	var st_=0
	for k in 5:
		st_+=int(rl.gp.get(k,0))
	if st_>=8:
		e.o.append({l="Light every lamp in every galaxy",fx={ending="lamps"},r="Five galaxies, one evening, every window. You can see it from the edge of everything."})
	return e
func score():
	# the final count: what you built, what you finished, and how hard you made it. taking your time costs nothing
	var S=stats_
	var gp_=0
	for k in 5:
		gp_+=int(rl.gp.get(k,0))
	var goals_=gal_said.keys().filter(func(k): return str(k).begins_with("goal_")).size()
	var gals_=0
	for k in 5:
		gals_+=int(gal_done(k))
	var rows=[["Bubbles lit",total_bubbles(),total_bubbles()*120],["Galaxies finished",gals_,gals_*2500],["Galaxy goals met",goals_,goals_*350],["Great project stages",gp_,gp_*600],["Gates opened",gt.beaten(),gt.beaten()*400],["Ships destroyed",S.kills,S.kills*6],["Signals searched",S.found,S.found*40]]
	var lines_=0
	for k in 5:
		lines_+=fr.lines(k)+fr.house(k)
	rows.append(["Supply lines and counting houses",lines_,lines_*250])
	var base=0
	for r in rows:
		base+=int(r[2])
	var mult=[.75,1.0,1.3,1.6][diff]*(1.0+.25*ng)
	var tot=int(base*mult)
	var ranks=[[0,"Lamplighter"],[12000,"Glazier"],[25000,"Charter-holder"],[42000,"Keeper of the Ways"],[65000,"Lord of the Glass"],[95000,"A name the bubbles sing"]]
	var rk=ranks[0][1]
	for q in ranks:
		if tot>=q[0]:
			rk=q[1]
	return {rows=rows,base=base,mult=mult,total=tot,rank=rk}
func new_game_plus():
	# start again on a new map with the founder, the crews and the research, and every enemy tougher
	var keep={f=founder.duplicate(true),crew=crew.duplicate(true),tech=tech.duplicate(true),hired=hired,ng=ng+1,d=diff,pace=pace}
	shelve()
	diff=keep.d
	new_game(keep.f)
	pace=keep.pace
	crew=keep.crew
	tech=keep.tech
	hired=keep.hired
	ng=keep.ng
	gd.step=99
	notify("New game+, round %d. Everything you learned came with you. So did they, and they're %d%% tougher."%[ng,int(25*ng)],"f2c46d")
	save()
func ng_k():
	return 1.0+.25*ng
func hire_cost():
	return {cr=int(1500*pow(1.45,hired)*pace*pow(cost_k(),.5))}
func hire():
	# credits into crews: one more berth, dearer every time
	var c=hire_cost()
	if not can(c):
		return
	pay(c)
	hired+=1
	play("build")
	notify("Another crew has signed on. %d berths now."%cap_max(),"f2c46d")
	hud.refresh()
func cap_here():
	var n=0.0
	for c in mine():
		if not c.dead:
			n+=(1.0+.25*(c.level-1)) if c.kind=="military" else .4 if c.kind=="shipyard" else 0.0
	return n
const HULLS=8
func warship(s):
	return s.side==0 and s.drone==null and Hangar.SLOTS.has(s.cls) and s.cls!="scout"
func hulls():
	var n=ships.filter(func(s): return warship(s)).size()
	for c in mine():
		for q in c.queue:
			n+=int(Hangar.SLOTS.has(q.c))
	for i in areas.size():
		if i!=cur:
			n+=int(areas[i].get("hulls",0))
	return n+hg.lost.filter(func(q): return q.t!="Wayfarer").size()
func why_ship(k):
	# what still stands between you and this hull
	var d=Data.SHIP[k]
	if d.has("tech") and not tech.has(d.tech):
		return "Needs research: %s."%Data.TECH[d.tech].name
	if d.has("gates") and gt.beaten()<d.gates:
		return "Beat a gatekeeper first."
	if d.has("home"):
		var hl=0
		for c in wd.bubbles():
			if c.owner_id==0 and c.kind=="home":
				hl=maxi(hl,c.level)
		if hl<d.home:
			return "Home City has to reach level %d."%d.home
	var pl=wd.place_for(k)
	if pl>=0 and not wd.built(pl):
		return "Needs %s, in %s."%[Data.place(pl).nm,Data.AREAS[pl].name]
	return ""
func order_ship(k):
	var yards=mine().filter(func(c): return c.kind=="shipyard" and c.hp>0)
	if yards.is_empty():
		yards=wd.bubbles().filter(func(c): return c.kind=="shipyard" and c.hp>0)
	if yards.is_empty():
		notify("You need a Shipyard first.","ff9a7a")
		return
	var d=Data.SHIP[k]
	if why_ship(k)!="":
		notify(why_ship(k),"ff9a7a")
		return
	if k=="salvager" and ships.filter(func(s): return s.side==0 and s.cls=="salvager").size()>=5:
		notify("Five salvage ships is plenty for one area.","ff9a7a")
		return
	if k in Data.MINERS and ships.filter(func(s): return s.side==0 and s.cls in Data.MINERS).size()>=12:
		notify("Twelve mining ships is all this area can keep busy.","ff9a7a")
		return
	if d.cap>0 and hulls()>=hull_max():
		notify("%d warships is as many as you can crew. Hire more crews, or give one a bigger hull instead."%hull_max(),"ff9a7a")
		return
	if cap_used()+d.cap>cap_max():
		notify("No berths left. Build or upgrade a Citadel.","ff9a7a")
		return
	if not can(d.cost):
		notify("Not enough resources.","ff9a7a")
		return
	pay(d.cost)
	yards.sort_custom(func(a,b): return a.queue.size()<b.queue.size())
	var y=sel_city if sel_city in yards else yards[0]
	y.queue.append({c=k,t=float(d.time)})
	play("click")
func trade(k,n):
	var pr=eco.quote(k,n>0)
	if n>0:
		n=mini(n,int(tr.on_offer(k)))
		if n<=0:
			return notify("The neighbours have none to spare. Give them time to make more.","ff9a7a")
	if n>0 and res.cr<pr*n:
		notify("Not enough credits.","ff9a7a")
		return
	if n<0 and res[k]<-n:
		n=-int(res[k])
	res[k]+=n
	res.cr-=pr*n
	eco.push(k,n)
	play("click")
func gift_cost():
	return int(snappedf(120*(1.0+total_bubbles()/12.0),10))
func diplomacy(f,a):
	match a:
		"gift":
			if res.cr<gift_cost():
				return
			res.cr-=gift_cost()
			f.rel=min(100.0,f.rel+12)
			for o in factions:
				if o!=f:
					o.rel=max(0.0,o.rel-3)
			notify(f.name+" accepts your gift.")
		"aid":
			if f.rel<60:
				return notify("They would want relations of 60 before lending a hand.","ff9a7a")
			f.aid=T+420.0
			f.rel-=10
			var lo=Data.K.duplicate()
			lo.sort_custom(func(a,b): return eco.worth(a)<eco.worth(b))
			var n=int((120+total_bubbles()*22)*Data.PAY[tier_()]*6.0/Data.PRICE[lo[0]])
			res[lo[0]]+=n
			notify("%s send %d %s, and a note saying you owe them one."%[f.name,n,Data.RNAME[lo[0]].to_lower()],"8fd07a")
		"join":
			if f.rel<95 or not f.ally or eco.won_n()<4:
				return notify("They would join an ally they trust completely (95), holding at least four areas.","ff9a7a")
			f.join=true
			play("work")
			hud.big(f.name+" joins you")
			notify("%s: %s."%[f.name,"market prices turn 4% your way" if f==factions[0] else "every city's mood settles 4 higher"],"f2c46d")
		"pact":
			if f.rel<45:
				return notify("They want warmer relations first (45).","ff9a7a")
			f.pact=true
			notify("Trade pact signed with "+f.name+". Income flows every second.","f2c46d")
		"ally":
			if f.rel<80 or not f.pact:
				return notify("Alliance needs a trade pact and relations of 80.","ff9a7a")
			f.ally=true
			notify(f.name+" joins your defence and sends two frigates.","7fd0ff")
			for i in 2:
				add_ship("frigate",0,seat().position+Vector3(i*8-4,10,30))
# ------------------------------------------------------------ exploration
# ---- damage and repair. glass and hulls do not heal by themselves
func mend_rate():
	return (1.0+gr.v("repair")+cf("mara",.06))*(1.25 if eco.ending=="crew" else 1.0)
func patch_cost(c):
	return {metal=int(max(5.0,(1.0-c.hp/c.maxhp)*(90.0 if c.kind=="home" else 45.0)*(1.0+.25*(c.level-1))*cost_k()*pace))}
func patch(c):
	var q=patch_cost(c)
	if c.rep or c.hp>=c.maxhp:
		return
	if not can(q):
		return notify("Repairs need %d metal."%q.metal,"ff9a7a")
	pay(q)
	c.rep=true
	play("build")
	gr.gain("mara",3)
func gov_mend(c,dt):
	# whoever runs a city sees to its glass, when there's enough by. they give you a minute to do it yourself first
	if c.owner_id!=0 or op.v.gov_fix>=10.0 or c.fix>0.0 or c.rep:
		return
	if not c.dead and (c.hp>c.maxhp*.9 or T-c.hit_at<20.0):
		c.gw=0.0
		return
	c.gw+=dt
	if c.gw<op.v.gov_fix*60.0:
		return
	c.gw-=8.0
	if c.dead and ships.any(func(s): return s.side in [1,2] and s.hp>0 and s.position.distance_to(c.position)<170.0):
		return
	var k=relight_cost(c) if c.dead else patch_cost(c)
	for q in k:
		if res.get(q,0.0)<k[q]*(1.6 if c.dead else 2.5):
			return
	if c.dead:
		relight(c)
		quiet(Say.one("glaziers")%[c.gov.get("n","Somebody"),c.title],"f2c46d")
	else:
		patch(c)
	c.gw=0.0
func mend_city(c,dt):
	gov_mend(c,dt)
	if c.fix>0:
		c.fix-=dt*mend_rate()
		if c.fix<=0:
			c.fix=0.0
			c.dead=false
			apply_city(c)
			c.hp=c.maxhp*.7
			gr.changed()
			notify(Say.one("lit")%c.title,"f2c46d")
			play("build")
		return
	if c.hp<=0:
		return
	if c.mechs>0 and c.kind=="energy" and not c.rep and T-c.hit_at>8.0:
		c.hp=min(c.maxhp,c.hp+c.maxhp*.006*c.mechs*dt)
	if c.rep:
		if T-c.hit_at>8.0:
			c.hp=min(c.maxhp,c.hp+c.maxhp*.016*mend_rate()*dt)
		if c.hp>=c.maxhp:
			c.rep=false
			quiet(c.title+" is whole again.","8fd07a")
func mech_room(c):
	return (1 if c.level>=3 else 0)+(1 if c.level>=5 else 0)
func mech_cost(c):
	return {cr=int((400+500*c.mechs)*pace),metal=int((220+260*c.mechs)*pace),circuits=int((40+60*c.mechs)*pace)}
func add_mech(c):
	var q=mech_cost(c)
	if c.mechs>=mech_room(c) or not can(q):
		return
	pay(q)
	c.mechs+=1
	play("build")
	gr.changed()
	if c.near:
		c.set_near(false)
		c.set_near(true)
	notify("%s walks out of the workshop in %s."%[Data.An(Data.MECHS[c.kind][0]),c.title],"f2c46d")
func near_home(h):
	return mine().any(func(c): return not c.dead and c.position.distance_to(h.position)<c.radius()+55.0)
func docked_near(h):
	# close enough to a working yard, and nobody shooting at her
	if T-h.hitT<8.0:
		return false
	var l=cities if h.ar==cur else wd.W[h.ar].cities if wd.W.has(h.ar) else []
	return l.any(func(c): return c.owner_id==0 and c.hp>0 and c.kind in ["shipyard","home"] and c.position.distance_to(h.position)<c.radius()+130.0)
func yards():
	return mine().filter(func(c): return c.hp>0 and c.kind in ["shipyard","home"])
func yard_near(p):
	var y=yards()
	if y.is_empty():
		return null
	y.sort_custom(func(a,b): return a.position.distance_to(p)*(1.0 if a.kind=="shipyard" else 1.6)<b.position.distance_to(p)*(1.0 if b.kind=="shipyard" else 1.6))
	return y[0]
func send_repair(s,back=false):
	s=wd.real(s)
	if s==null:
		return
	var y=yard_near(s.position)
	if y==null:
		return notify("You need a Shipyard or a Home City to repair ships.","ff9a7a")
	if back:
		s.ret=s.home
	s.order="repair"
	s.guard=y
	s.tgt=null
	var a=float(s.get_instance_id()%97)/97.0*TAU
	s.goal=y.position+Vector3(cos(a),.25,sin(a))*(y.radius()+5.0+s.size()*.6)
func mend_ships(dt):
	var need=0
	for s in ships:
		if s.side!=0 or s.order!="repair" or s.goal==null:
			continue
		if not valid(s.guard):
			s.order="idle"
			s.goal=null
			continue
		s.docked=s.position.distance_to(s.goal)<4.0+s.size()*.5
		if not s.docked:
			continue
		var v=s.maxhp*(.022 if s.guard.kind=="shipyard" else .012)*(1.0+.12*(s.guard.level-1)+gr.cv(s.guard,"l_repair"))*mend_rate()*(1.3 if s.officer=="mara" else 1.0)*dt
		v=min(v,s.maxhp-s.hp)
		var m=v*.045*pow(cost_k(),.35)
		if res.metal<m:
			need+=1
			continue
		res.metal-=m
		s.hp+=v
		gr.gain("mara",v*.004)
		if s.hp>=s.maxhp*.995:
			s.hp=s.maxhp
			s.docked=false
			s.order="move" if s.ret!=null else "idle"
			s.goal=s.ret
			s.home=s.ret if s.ret!=null else s.position
			s.ret=null
			quiet(Say.one("mended")%("The "+s.nm if s.nm!="" else s.title),"8fd07a")
	if need>0 and T>said_lock:
		said_lock=T+40.0
		notify("Ships are waiting in dock. Repairs need metal.","ff9a7a")
func rebuild_cost():
	return {cr=int(260*cost_k()*pace),metal=int(150*cost_k()*pace),food=int(40*cost_k()*pace)}
func sensor():
	return 95.0*(1.0+gr.v("sensor"))*fm("sensor")
func explore():
	for s in signals:
		if s.done or s.seen:
			continue
		for c in cities:
			if c.owner_id==0 and c.position.distance_to(s.pos)<sensor():
				s.seen=true
		for h in ships:
			if h.side==0 and h.position.distance_to(s.pos)<sensor()*.8:
				s.seen=true
		if s.seen and T>2:
			quiet(Say.one("scope"),"9fd8ff")
func survey_time(s):
	return {"world":10.0,"derelict":14.0,"anomaly":18.0,"cache":9.0,"ruin":12.0}.get(s.type,8.0)/(1.0+gr.v("survey"))/fm("survey")
func survey(list,s):
	var ok=list.filter(func(h): return is_instance_valid(h) and h.side==0 and not h.cls in Data.MINERS)
	if ok.is_empty():
		return notify("Mining ships can't survey.","ff9a7a")
	if s.type=="raiders":
		for h in ok:
			h.order="move"
			h.goal=s.pos
			h.home=s.pos
			h.tgt=null
		return play("attack")
	var i=0
	ok.sort_custom(func(a,b): return a.position.distance_to(s.pos)<b.position.distance_to(s.pos))
	for h in ok:
		h.wk=null
		h.order="survey" if i==0 else "move"
		h.sig=s if i==0 else null
		h.tgt=null
		h.goal=s.pos+formation(i,ok.size(),h)*.7+Vector3(0,3,9.0+(6.0 if s.type in ["world","ruin"] else 0.0))
		h.home=h.goal
		i+=1
	hud.ping(s.pos,Color(.7,.9,1))
	play("order")
	rad.call_("move",ok[0])
func send_nearest(s):
	var l=ships.filter(func(h): return h.side==0 and h!=pilot and not h.cls in Data.CIV and h.order in ["idle","move","guard"] and h.cls!="flagship")
	if l.is_empty():
		return notify("No ship is free to go.","ff9a7a")
	l.sort_custom(func(a,b): return a.position.distance_to(s.pos)/Data.SHIP[a.cls].spd<b.position.distance_to(s.pos)/Data.SHIP[b.cls].spd)
	survey([l[0]],s)
	hud.toast("%s is on the way."%("The "+l[0].nm if l[0].nm!="" else l[0].title),"9fd8ff")
func hush_wake(p,by):
	# something old was asleep in there. not a keeper: a pair of its servants
	var n=2+int(tier_()>=4)
	for i in n:
		var h=add_ship("flagship" if i==0 and tier_()>=4 else "corvette",4,p+Vector3(randf_range(-8,8),randf_range(2,6),randf_range(-8,8)),true)
		h.tgt=by
		h.order="attack"
		h.title="Hush "+("warden" if h.cls=="flagship" else "sentry")
		h.loot=hg.roll(hg.drop_tier(),.25) if i==0 else null
	notify("Something in the wreck was only sleeping. Hush machines have woken.","b9a8ff")
	play("hush")
func survey_tick(s,dt):
	var q=s.sig
	if q==null or q.done or q.get("held",false):
		s.order="idle"
		s.sig=null
		s.goal=null
		s.home=s.position
		return
	if s.position.distance_to(q.pos)>20.0+s.size()*.5+(8.0 if q.type in ["world","ruin"] else 0.0):
		return
	q.prog=q.get("prog",0.0)+dt/survey_time(q)
	s.beam=q.pos
	if q.prog<1.0:
		return
	s.order="idle"
	s.sig=null
	s.goal=null
	s.home=s.position
	s.beam=null
	if q.type in ["world","distress"]:
		claim(q)
		if not q.done:
			q.prog=0.0
	else:
		stats_.found+=1
		gr.gain("iona",10)
		if q.type=="derelict":
			gr.gain("nyra",14)
			stats_.wrecks=stats_.get("wrecks",0)+1
		if q.type=="anomaly":
			gr.gain("orin",12)
		if q.type in ["derelict","ruin"] and gt.beaten()>0 and randf()<.28:
			hush_wake(q.pos,s)
		bd.report(q,s)
func sig_name(s):
	return {"world":"Abandoned "+Data.CITY[s.sub].name,"derelict":"Derelict","anomaly":"Anomaly","cache":"Drifting freighter","raiders":"Raider nest","distress":"Distress call","ruin":"Ruins of "+s.get("nm","a stronghold")}[s.type]
func pick_signal(mp):
	var best=null
	var b=28.0
	for s in signals:
		if s.seen and not s.done and not cam.is_position_behind(s.pos):
			var d=cam.unproject_position(s.pos).distance_to(mp)
			if d<b:
				b=d
				best=s
	return best
func near_signal():
	var best=null
	var bd=16.0
	for h in ships:
		if h.side!=0 or h.cls in Data.CIV:
			continue
		if pilot and h!=pilot:
			continue
		for s in signals:
			if not s.done and not s.get("held",false) and s.type!="raiders":
				var d=h.position.distance_to(s.pos)-(6 if s.type=="world" else 0)
				if d<bd:
					bd=d
					best=s
	return best
func claim(s,mode=""):
	if s.get("vault",false) and not s.done:
		hg.found(hg.relic(Data.THEMES[str(s.vault_t)].boss if Hangar.RELIC.has(Data.THEMES[str(s.vault_t)].boss) else "lock",clampi(tier_()+1,1,6)),"In the vault")
		res.cr+=int(900*Data.PAY[tier_()])
		res.rp+=int(200*Data.PAY[tier_()])
		notify("The vault opens: a relic, credits and notes nobody has read in a very long time.","f2c46d")
	if s.type=="ruin":
		return bd.report(s,pilot) if not s.get("held",false) else null
	if s.type=="world" and not can({cr=70,metal=30}):
		return notify("Restoring a world takes 70 credits and 30 metal.","ff9a7a")
	var k=(1.0+gr.v("salvage")+cf("nyra",.1))*Data.PAY[tier_()]
	gr.gain("iona",8)
	if s.type=="derelict":
		gr.gain("nyra",14)
		stats_.wrecks=stats_.get("wrecks",0)+1
	if s.type=="anomaly":
		gr.gain("orin",12)
	match s.type:
		"distress":
			gr.gain("iona",16)
			s.done=true
			s.node.queue_free()
			s.node=null
			rescue(k,str(s.get("nm","")))
		"world":
			var cost={cr=70,metal=30}
			if not can(cost):
				return notify("Restoring a world takes 70 credits and 30 metal.","ff9a7a")
			pay(cost)
			jb.c.world+=1
			s.done=true
			var c=add_city(s.sub,s.pos,0)
			c.light=.05
			c.level=2
			c.extra=true
			apply_city(c)
			c.hp=c.maxhp
			c.mat.set_meta("l",-1)
			if s.node:
				c.set_lod(s.node.lod)
				s.node.queue_free()
				s.node=null
			var hs=mine().filter(func(q): return q.kind=="home")
			hs.sort_custom(func(a,b): return a.position.distance_to(c.position)<b.position.distance_to(c.position))
			c.parent_i=hs[0].id
			add_link(hs[0],c)
			notify("The lights come back on. "+c.title+" joins your network at level 2.","f2c46d")
			play("build")
		"derelict":
			var cl=wreck_class(s.v)
			if mode=="recover":
				if not can({metal=60,circuits=10}):
					return notify("Recovery takes 60 metal and 10 circuits.","ff9a7a")
				pay({metal=60,circuits=10})
				var h=add_ship(cl,0,s.pos)
				h.hp=h.maxhp*.6
				h.rotation=s.node.rotation
				notify("Derelict "+Data.SHIP[cl].name.to_lower()+" recovered and under your command.","7fd0ff")
			else:
				res.hull+=int((40+40*s.v)*k)
				res.circuits+=int((12+8*s.v)*k)
				res.metal+=int(50*k)
				notify("Salvage stripped: hull plate, circuits and metal.")
			s.done=true
			s.node.queue_free()
			s.node=null
			play("build")
		"anomaly":
			res.rp+=30*k
			res.crystal+=int(25*k)
			s.done=true
			s.node.queue_free()
			s.node=null
			notify("The anomaly folds shut. +%d research, +%d crystal."%[30*k,25*k],"c79bff")
			play("build")
		"cache":
			var a=int((110+60*s.v)*k)
			res.cr+=a
			res.ammo+=30
			res.energy+=40
			s.done=true
			s.node.queue_free()
			s.node=null
			notify("Drifting freighter opened: +%d credits, ammunition and fuel."%a)
			play("build")
	stats_.found+=1
func visit(s):
	# you flew there yourself, so there is no survey to wait for
	if s.type in ["world","distress","raiders"]:
		return claim(s)
	stats_.found+=1
	gr.gain("iona",14)
	if s.type=="derelict":
		gr.gain("nyra",14)
		stats_.wrecks=stats_.get("wrecks",0)+1
	if s.type=="anomaly":
		gr.gain("orin",12)
	bd.report(s,pilot)
	play("salvage")
	hud.toast("You have a look around. What to do about it is under Missions.","9fd8ff")
func rescue(k,who="freighter"):
	# each call has endings of its own
	stats_.saved=stats_.get("saved",0)+1
	var e=Say.CALLS.get(who,Say.CALLS.freighter).e.pick_random()
	var big_=1.0+total_bubbles()/14.0
	var at_=seat().position+Vector3(0,6,seat().radius()+10)
	var t=str(e[-1])
	match str(e[0]):
		"cr":
			var n=int(160*k*big_)
			res.cr+=n
			t+=" +%d credits."%n
		"rel":
			for f in factions:
				f.rel=minf(100.0,f.rel+9)
			t+=" Relations +9."
		"ship":
			add_ship("freighter",0,at_).order="idle"
			t+=" +1 freighter."
		"gun":
			var h=add_ship("corvette" if tier_()<3 else "frigate",0,at_)
			h.xp=2.0
			h.rk=1
			apply_ship(h)
			h.hp=h.maxhp
			t+=" A seasoned %s joins you."%h.title.to_lower()
		"rp":
			var n=int(42*k*big_)
			res.rp+=n
			t+=" +%d research."%n
		"hands":
			hg.hands+=int(e[1])
		"mood":
			for c in mine():
				c.mood=minf(100.0,c.mood+7.0)
			t+=" Everybody's spirits are up."
		"map":
			var n=0
			for s in signals:
				if n<2 and not s.seen and not s.done:
					s.seen=true
					n+=1
			if n==0:
				res.rp+=int(42*k*big_)
				t+=" +%d research."%int(42*k*big_)
			else:
				t+=" %s on the scope."%("One new mark" if n==1 else "Two new marks")
		_:
			var n=int(int(e[1])*k)
			res[e[0]]=res.get(e[0],0.0)+n
			t+=" +%d %s."%[n,Data.RNAME[e[0]].to_lower()]
	notify(t,"8fd07a")
func new_signals(dt):
	# space keeps having something to say, long after the first sweep
	for s in signals:
		if s.type!="distress" or s.done:
			continue
		if ships.any(func(h): return h.side==0 and h.position.distance_to(s.pos)<20):
			claim(s)
			break
		s.t=s.get("t",150.0)-dt
		if s.t<=0:
			s.done=true
			if s.node:
				s.node.queue_free()
			s.node=null
			quiet(Say.one("gone"),"ff9a7a")
	sig_t-=dt
	if sig_t>0 or T<420:
		return
	sig_t=randf_range(150,260)*(1.0+.4*(eco.won_n()-1))
	var open=signals.filter(func(s): return not s.done).size()
	if signals.any(func(s): return s.type=="distress" and not s.done):
		return
	signals=signals.filter(func(s): return not s.done or s.type=="raiders")
	var ty="distress" if randf()<.45 else "" if open>=14 else ["derelict","cache","anomaly","derelict"].pick_random()
	var q=Vector3.ZERO
	if ty=="":
		return
	for tr in 40:
		var b=randf()*TAU
		var d=randf_range(90,260)*Data.SP
		q=Vector3(cos(b)*d,randf_range(-50,50)*Data.SP,sin(b)*d)
		if not cities.any(func(c): return c.position.distance_to(q)<45*Data.SP) and not portals.any(func(c): return c.pos.distance_to(q)<100*Data.SP):
			break
	add_signal({type=ty,pos=q,seen=ty=="distress",done=false,sub="home",v=mini(2,tier_()/2),nm=Say.caller() if ty=="distress" else ""})
	if ty=="distress":
		signals[-1].t=150.0
		alert_a=cur
		notify("Distress call: %s. Send a ship from Missions within two and a half minutes."%Say.CALLS[signals[-1].nm].c,"ffb08a")
		hud.ring_tab()
		play("event")
		hud.ping(q,Color("ffb08a"))
		alert_p=q
		alert_t=T
		alert_a=cur
# ------------------------------------------------------------ rival & combat
func tend(s,dt):
	# mend the worst hurt friend nearby. works in the middle of a fight
	s.beam=null
	var w=null
	var bd=.985
	for o in ships:
		if o!=s and o.side==0 and o.hp>0 and o.drone==null and o.hp/o.maxhp<bd and o.position.distance_to(s.position)<110.0:
			bd=o.hp/o.maxhp
			w=o
	if w==null:
		return false
	separate(s,dt)
	var d=s.position.distance_to(w.position)
	var r=w.size()*.5+s.size()*.5+5.0
	s.goal=w.position+(s.position-w.position).normalized()*r if d>r+3.0 else null
	if d<r+9.0:
		s.beam=w.position
		w.hp=min(w.maxhp,w.hp+(9.0+w.maxhp*.006)*s.fx.get("cap",1.0)*mend_rate()*dt)
		s.xp+=dt*.004
	s.steer(dt)
	return true
func look_about(s):
	if s.think>0.05:
		return
	var best=null
	var bd=1e9
	for q in signals:
		if not q.done and not q.get("held",false) and q.type!="raiders" and q.seen and not ships.any(func(o): return o.sig==q):
			var d=q.pos.distance_to(s.position)
			if d<bd:
				bd=d
				best=q
	if best!=null:
		survey([s],best)
		return
	if s.goal==null:
		var a=randf()*TAU
		var R=randf_range(110,290)*Data.SP
		s.order="move"
		s.goal=Vector3(cos(a)*R,randf_range(-40,40)*Data.SP,sin(a)*R)
		s.home=s.goal
func spread():
	return 1.0+.6*(eco.won_n()-1)*(1.0 if not Data.big else .55)
func raiders_ai(dt):
	# the everyday trouble: nests that send out parties, and new nests when the old ones are gone
	if fn.wild(cur) and not areas[cur].won:
		return
	var N=signals.filter(func(s): return s.type=="raiders" and not s.done)
	nest_t-=dt
	if nest_t<=0:
		nest_t=randf_range(620,900)*lerpf(1.0,pace,.5)*spread()
		if N.size()<2:
			var q=Vector3.ZERO
			for tr in 40:
				var b=randf()*TAU
				var d=randf_range(170,270)*Data.SP
				q=Vector3(cos(b)*d,randf_range(-40,40)*Data.SP,sin(b)*d)
				if not cities.any(func(c): return c.position.distance_to(q)<70*Data.SP) and not portals.any(func(c): return c.pos.distance_to(q)<110*Data.SP):
					break
			add_signal({type="raiders",pos=q,seen=false,done=false,sub="home",v=randi()%3})
			quiet(Say.one("nest")%A_().foe,"ffb08a")
	party-=dt
	if party>0 or mine().size()<3:
		return
	if plo.gu.p!=null and plo.gu.at(cur)!=null and plo.gu.at(cur)[1]=="eyes" and randf()<.5:
		party=randf_range(270,440)
		return
	if cur!=view and wd.many():
		if T<wd.raid_at:
			party=randf_range(140,300)
			return
		wd.raid_at=T+wd.raid_gap()
	party=randf_range(270,440)*fm("raid")*(1.0+gr.v("calm")+.1*gt.watches()+.25*mine().filter(func(c): return "depth" in c.blds).size())*lerpf(1.0,pace,.5)*[1.25,1.0,.9,.8][diff]*(2.0 if eco.ending=="rule" else 1.0)*spread()
	if gt.f!=null or rv.at==cur:
		return
	var from=N.pick_random().pos if N.size()>0 else Vector3(cos(T),.1,sin(T))*260.0*Data.SP
	var t=tier_()
	var n=clampi(t+randi()%2-int(T<900)+int(T>2400*pace),1,5)*(2 if Data.GAL[Data.gal_of(cur)].theme=="swarm" else 1)
	var boss_=T>1200 and randf()<.22
	var civ=ships.filter(func(s): return s.side==0 and s.cls in Data.CIV)
	var rd=rd2.nearest(from,400.0)
	var pick_=randf()
	var tg=null
	var road=null
	var th_=theme_here()
	if th_=="swarm":
		pick_*=.55
	if th_=="machines" and rd!=null and links.size()>4 and randf()<.5:
		road=rd
	elif pick_<.38 and civ.size()>0:
		tg=civ.pick_random()
	elif pick_<.66 and rd!=null and links.size()>4:
		road=rd
	else:
		var m=mine().filter(func(c): return c.hp>0 and c.kind!="home")
		tg=m.pick_random() if m.size()>0 else seat()
	if th_=="abyss" and (tg!=null or road!=null):
		var tp_=tg.position if tg!=null else road.pts[road.pts.size()/2]
		from=tp_+Vector3(randf_range(-1,1),randf_range(-.2,.2),randf_range(-1,1)).normalized()*70.0
	if SIG.has(th_) and Data.gal_of(cur)>0 and randf()<[.25,.45,.55,.7][diff]:
		spawn_sig(from+Vector3(0,6,0),tg,road)
	sg.join_raid(from,tg,road)
	if th_=="undead" and Data.gal_of(cur)>0 and diff>=1:
		for i in diff:
			risen_q.append({c="corvette",p=from+Vector3(randf_range(-20,20),0,randf_range(-20,20)),t=T+40.0+i*3.0,a=cur,h=from,o="raid",gd=tg})
	for i in n:
		var cl=band(i)
		var s=add_ship(cl,2,from+Vector3(randf_range(-9,9),randf_range(-3,3),randf_range(-9,9)),th_=="abyss" and cl in Ship.HM)
		s.home=from
		s.order="raid"
		s.guard=tg
		s.road=road
		s.fl=T+42.0+from.distance_to(tg.position if tg!=null else road.pts[0])/9.0
		s.goal=tg.position if tg!=null else road.pts[road.pts.size()/2]
		raider(s)
		if i==0 and not boss_ and tier_()>=2 and randf()<.22:
			# an elite: one of the Reeds that come loose from the old gates, fast and cruel to the weak
			s.body="b_reed"
			s.blen=Gates.BL.b_reed*.55
			s.remodel()
			s.title="A Reed"
			s.maxhp*=3.2
			s.hp=s.maxhp
			s.dmgk*=1.7
			s.spdk*=1.4
			s.loot=hg.roll(hg.drop_tier(),.3)
			notify("A Reed is with the raiders. It goes for whatever is weakest.","ffb08a")
		if i==0 and boss_:
			s.title=A_().foe.trim_prefix("The ").split(" ")[0]+" captain"
			s.maxhp*=1.9
			s.hp=s.maxhp
			s.dmgk*=1.35
			s.vis=1.25
			s.mi.scale*=1.25
			s.loot=hg.roll(hg.drop_tier(),.22)
	var what_="your %s"%tg.title.to_lower() if tg is Ship else tg.title if tg!=null else "the road to %s"%road.b.title
	if boss_:
		notify(Say.one("raid_captain")%[Data.An(A_().foe.trim_prefix("The ").split(" ")[0]+" captain"),what_],"ffb08a")
		play("alert")
	else:
		var say_=Say.one("raid_ship" if tg is Ship else "raid_city" if tg!=null else "raid_road")%[A_().foe,what_]
		quiet(say_,"ffb08a")
		hud.toast(say_,"ffb08a")
	if cur==view:
		play("s_"+(th_ if Data.THEMES.has(th_) else "raiders"))
func raider(s,by=null):
	# one of the everyday sort, who goes home when it's over. captains, garrisons and whoever belongs to a story see to themselves
	if by==null or by.has_meta("rdr"):
		s.set_meta("rdr",1)
		if s.fl<=0.0:
			s.fl=T+70.0
func nest_by(p):
	return signals.any(func(q): return q.type=="raiders" and not q.done and q.pos.distance_to(p)<40.0)
func go_home(s):
	# somebody whose way home is only a step off flies well clear first, and isn't seen to blink out
	if s.home.distance_to(s.position)<150.0 and not nest_by(s.home):
		away(s)
	s.order="flee"
	s.tgt=null
	s.road=null
	s.guard=null
	s.goal=s.home
	s.fl=T+40.0
	s.local=true
func send_off(s):
	# beaten, or finished here: whoever they were, they go, and they don't settle down beside a city on the way
	for k in ["host","fr","gar","feat"]:
		if s.has_meta(k):
			s.remove_meta(k)
	s.set_meta("rdr",1)
	away(s)
	go_home(s)
func away(s):
	var out=s.position
	out.y=0.0
	s.home=(out.normalized() if out.length()>1.0 else Vector3.RIGHT)*(out.length()+240.0)
func band(i):
	var B=Data.BAND[Data.like(cur)]
	if BANDS.has(theme_here()) and Data.gal_of(cur)>0:
		B=BANDS[theme_here()].slice(0,mini(BANDS[theme_here()].size(),3+tier_()/2))
	var c=B[randi()%B.size()] if i>0 else B[mini(B.size()-1,2)]
	return "corvette" if Data.SHIP[c].cap>=2 and T<600 else c
func hostile(a,b):
	return a!=b and not (a==3 or b==3)
# ---- who's where, worked out once a step for everybody, so that a ship need only look at its neighbours and at whoever it might shoot
const CELL=24.0
var crowd_=[]
var crowd_p=PackedVector3Array()
var crowd_z=PackedFloat32Array()
var crowd_g={}
var crowd_f={}
var crowd_at=-1
var crowd_t=-1.0
func crowd():
	crowd_=ships.filter(func(s): return is_instance_valid(s))
	crowd_at=cur
	crowd_t=T
	crowd_g={}
	crowd_f={}
	var n=crowd_.size()
	crowd_p.resize(n)
	crowd_z.resize(n)
	for i in n:
		var s=crowd_[i]
		var p=s.position
		crowd_p[i]=p
		crowd_z[i]=s.size()
		var k=Vector2i(floori(p.x/CELL),floori(p.z/CELL))
		if crowd_g.has(k):
			crowd_g[k].append(i)
		else:
			crowd_g[k]=[i]
func foes_of(side):
	if not crowd_f.has(side):
		var o=[]
		for i in crowd_.size():
			if hostile(side,crowd_[i].side) and crowd_[i].hp>0:
				o.append(i)
		crowd_f[side]=o
	return crowd_f[side]
func jostle(s,by):
	# which way to lean so as not to touch anybody. bigger ships have right of way
	var o=Vector3.ZERO
	var p=s.position
	var z=s.size()
	var c=Vector2i(floori(p.x/CELL),floori(p.z/CELL))
	var r=1 if z<30.0 else ceili(z/CELL)+1
	for x in range(c.x-r,c.x+r+1):
		for y in range(c.y-r,c.y+r+1):
			var G=crowd_g.get(Vector2i(x,y))
			if G==null:
				continue
			for j in G:
				var m=(z+crowd_z[j])*by+1.0
				var d=p-crowd_p[j]
				var L=d.length_squared()
				if L>=m*m or crowd_[j]==s:
					continue
				L=sqrt(L)
				o+=(d/L if L>.1 else Vector3(randf()-.5,randf()-.5,randf()-.5))*(1.0-L/m)*clampf(crowd_z[j]/z,.2,2.0)
	return o
func targets(s):
	var rng=s.rng()
	var see=rng*1.7
	var best=null
	var bd=1e9
	var thief=s.side==2
	if thief:
		see*=1.25
	if crowd_at!=cur or crowd_t!=T:
		crowd()
	var me=s.position
	var far2=see*see
	for j in foes_of(s.side):
		if me.distance_squared_to(crowd_p[j])>=far2:
			continue
		var o=crowd_[j]
		if not is_instance_valid(o) or o.hp<=0 or o.cloak or o.ar!=s.ar:
			continue
		if o.boss!=null and (s.side!=0 or not o.boss.on or o.res<=0.0):
			continue
		var d=me.distance_to(o.position)
		if d<see:
			var w=d*(1.0+abs(log(max(.2,o.size()/s.size())))*.25)*(.45 if thief and o.cls in Data.CIV else 1.0)*(.25 if o.boss!=null and o.role in ["copy","add","loose"] else 1.0)
			if w<bd:
				bd=w
				best=o
	if best==null:
		for c in cities:
			if c.owner_id!=3 and hostile(s.side,c.owner_id) and c.hp>0:
				if s.side==0 and s.order!="attack":
					continue
				var d=s.position.distance_to(c.position)-c.radius()
				if d<see and d<bd:
					bd=d
					best=c
	return best
func separate(s,dt):
	if Engine.get_process_frames()%12!=s.get_instance_id()%12:
		return
	s.sep=Vector3.ZERO
	for o in ships:
		if o!=s:
			var d=s.position-o.position
			var m=(s.size()+o.size())*.6+1.0
			if d.length_squared()<m*m:
				s.sep+=d.normalized()*.8
	for c in cities:
		var d=s.position-c.position
		var m=c.radius()+2.5
		if d.length()<m:
			s.sep+=d.normalized()*1.6
func valid(x):
	return x!=null and is_instance_valid(x) and not x.is_queued_for_deletion() and x.hp>0
var _wf=null
func wayfarer():
	if _wf!=null and is_instance_valid(_wf) and _wf.side==0 and _wf.cls=="scout":
		return _wf
	_wf=null
	for s in all_ships():
		if s.side==0 and s.cls=="scout" and s.drone==null:
			_wf=s
			break
	return _wf
func aura(s):
	# the Wayfarer leads: ships near her fight better
	var w=wayfarer()
	if w==null or not is_instance_valid(w) or w.ar!=s.ar or w.hp<=0:
		return 0.0
	var R=60.0+20.0*w.stage
	if w.position.distance_to(s.position)>R:
		return 0.0
	return .04*(w.stage+1)+hg.wfx(w,"aura")
func wayfarer_tick(dt):
	var w=wayfarer()
	if w==null or not is_instance_valid(w) or w.hp<=0:
		return
	w.xp+=dt*.0015*hg.wfx(w,"xp")
	var mend=hg.wfx(w,"mend")
	var dk=hg.wfx(w,"dock")
	var fight=T-w.hitT<6.0
	w.hp=minf(w.maxhp,w.hp+w.maxhp*(mend+(0.0 if fight else dk))*dt)
	if hg.wfx(w,"regen")>0 and T-w.hitT>3.0:
		w.sh=minf(w.maxsh,w.sh+w.maxsh*.04*hg.wfx(w,"regen")*dt)
	var hl=hg.wfx(w,"heal")
	if hl>0 and not fight:
		for s in ships:
			if s.side==0 and s!=w and s.hp>0 and s.position.distance_to(w.position)<60.0:
				s.hp=minf(s.maxhp,s.hp+s.maxhp*hl*dt)
func gone(t):
	# off every list, whichever area happens to be in hand
	ships.erase(t)
	for j in wd.W:
		wd.W[j].ships.erase(t)
func ship_ai(s,dt):
	if s.boss!=null:
		return
	if s.get_meta("frz",0.0)>T:
		s.vel*=.9
		s.position+=s.vel*dt
		return
	if s.side==2 and foe_ai(s,dt):
		return
	if s.tgt!=null and (not is_instance_valid(s.tgt) or s.tgt is Ship and s.tgt.ar!=s.ar):
		s.tgt=null
	if not s.duty.is_empty():
		s.duty.tk=float(s.duty.get("tk",0.0))-dt
		if s.duty.tk<=0.0:
			s.duty.tk=.5
			if wd.duty(s):
				return
	if s.way.size()>0 and s.order in ["move","idle"]:
		wd.travel(s)
		if s.ar!=cur or s.hp<=0:
			return
	if s.cls in Data.FREIGHT and s.side==0 and s.duty.is_empty() and s!=pilot and s.order in ["idle","move"]:
		tr.ai(s,dt)
	if s.cls=="tender" and s.side==0 and s.order in ["idle","guard"] and tend(s,dt):
		return
	if s.cls=="surveyor" and s.side==0 and s.order=="idle":
		look_about(s)
	if s.cls in Data.MINERS and s.side==0 and s.order!="move":
		separate(s,dt)
		return miner_ai(s,dt)
	if s.cls=="salvager" and s.side==0 and not s.order in ["move","repair"]:
		separate(s,dt)
		return sv.hauler(s,dt)
	if s.drone!=null and drone_ai(s,dt):
		return
	if s.order=="scout":
		if T>s.fl or s.hp<s.maxhp*.6:
			s.goal=s.position.normalized()*460.0
			if s.position.length()>430:
				gone(s)
				s.queue_free()
				s.hp=0.0
				return
		elif s.goal!=null and s.position.distance_to(s.goal)<12 and randf()<dt*.2:
			s.goal=mine().pick_random().position+Vector3(randf_range(-30,30),24,randf_range(-30,30))
	if s.strip!=null:
		if not s.strip in sv.wrecks:
			s.strip=null
			s.order="flee"
			s.fl=T+25.0
			s.goal=s.position.normalized()*300.0
		elif s.position.distance_to(s.strip.pos)<14:
			sv.work(s,dt,null)
	s.think-=dt
	if s.side==0 and gt.f!=null and gt.marks.size()>0 and (s.rk>0 or s.cls in ["dart","scout"] or s.officer!="" or s.order in ["idle","attack","guard"] and s.get_instance_id()%3==0):
		var ow=gt.out_of(s.position,s.size()*.3)
		if ow!=null:
			s.vel=s.vel.lerp(ow*Data.SHIP[s.cls].spd*Data.SPV*s.spdk*1.35,minf(1.0,dt*2.4))
			s.position+=s.vel*dt
			s.thrust=1.4
			s.cd-=dt
			return
	if s.tgt!=null and not valid(s.tgt):
		s.tgt=null
	if s.think<=0:
		s.think=.35+randf()*.2
		var D=Data.SHIP[s.cls]
		s.sep=Vector3.ZERO
		if crowd_at!=cur or crowd_t!=T:
			crowd()
		s.sep+=jostle(s,.62)
		if cur==view or s.size()>6.0:
			var pr=rx.push(s.position,s.size()*.5+2.5)
			if pr.length()>.01 and s.rk_==null:
				s.sep+=pr.normalized()*1.5
		for c in cities:
			var d=s.position-c.position
			var m=c.radius()+2.0+s.size()*.5
			if d.length()<m:
				s.sep+=d.normalized()*2.0*(1.2-d.length()/m+.3)
		if D.dmg>0 and not s.order in ["move","repair","survey","flee","scout"]:
			if not (s.order=="attack" and valid(s.tgt)):
				var t=targets(s)
				s.tgt=t
				if t==null and s.cls in ["fighter","dart"] and s.order=="idle":
					s.goal=s.home if s.position.distance_to(s.home)>10 else null
		if s.side==0 and s.drone==null and gt.f!=null and D.dmg>0 and (s.order=="idle" and not valid(s.tgt) or s.order=="attack" and s.has_meta("gt")) and s.position.distance_to(gt.f.s.position if valid(gt.f.s) else gt.f.c)<150.0:
			# nobody stands about while a gate's keeper is awake. a captain with no orders goes for whatever makes sense, and thinks again as it changes
			var bt=gt.sense(s)
			if bt!=null and bt!=s.tgt:
				s.tgt=bt
				s.order="attack"
				s.goal=null
				s.set_meta("gt",1)
		if s.tgt and s.order in ["idle"] and s.position.distance_to(s.home)>s.rng()*3.0+40:
			s.tgt=null
			s.goal=s.home
		if s.tgt==null:
			if s.order=="attack":
				s.order="idle"
				s.home=s.position
				s.goal=null
			if s.order=="raid":
				if s.road!=null:
					if s.road in links and rd2.info(s.road).hp>0:
						s.goal=s.road.pts[s.road.pts.size()/2]+Vector3(0,6,0)
					else:
						s.road=null
						s.order="flee"
						s.fl=T+26.0
						s.goal=s.home
				elif valid(s.guard) and (s.guard is Ship or s.guard.owner_id==0):
					s.goal=s.guard.position+Vector3(0,8,0)
				else:
					s.order="idle"
					s.goal=s.home
			if s.order=="guard":
				if valid(s.guard):
					s.goal=s.guard.position+(s.guard.global_transform.basis.orthonormalized()*s.off if s.guard is Ship else s.off)
				else:
					s.order="raid" if s.side==1 and mine().size()>0 else "idle"
					s.home=s.position
					s.guard=seat() if s.side==1 and mine().size()>0 else null
		if s.order=="move" and s.goal!=null and s.position.distance_to(s.goal)<2.0+s.size()*.5:
			s.order="idle"
			s.home=s.goal
			s.goal=null
		if s.cls=="freighter" and s.side==3 and s.goal==null:
			s.goal=s.route.pick_random() if s.route.size()>0 else null
	if s.order=="survey":
		if s.wk!=null:
			strip_tick(s,dt)
		else:
			survey_tick(s,dt)
	if s.side==0 and s.fx.get("bay",0)>0 and s.drone==null:
		bay_fill(s,dt)
		if s.tgt!=null:
			launch_bay(s,dt)
	if s.road!=null and s.cd<=0 and s.tgt==null and s.order=="raid":
		var mp_=s.road.pts[s.road.pts.size()/2]
		if s.position.distance_to(mp_)<26:
			s.cd=Data.SHIP[s.cls].cd*1.4
			rd2.hit(s.road,Data.SHIP[s.cls].dmg*s.dmgk*2.0,s)
			if cur==view:
				bolts.append({p=s.position,v=(mp_-s.position).normalized()*62,l=s.position.distance_to(mp_)/62.0,t=null,d=0,s=s,k=.5,c=Color(1.0,.3,.1,1)})
	if s.order=="survey":
		pass
	elif s.side==0 and s.cls!="miner" and s.beam!=null:
		s.beam=null
	if s.side==0 and gr.retreat and s.order in ["idle","attack","guard"] and s.hp<s.maxhp*(.3 if s.size()>3 else .55) and s.size()>2 and T-s.hitT<4.0 and yard_near(s.position)!=null:
		send_repair(s,true)
		if T-float(s.get_meta("back_t",-999.0))>120.0:
			quiet("%s is pulling back for repairs."%("The "+s.nm if s.nm!="" else s.title),"ffb08a")
		s.set_meta("back_t",T)
	if s.order in ["move","repair","survey","flee"] and s.cd<=0 and Data.SHIP[s.cls].dmg>0:
		# busy crews still shoot back at whatever comes into range
		var q=s.shot
		if q==null or not valid(q) or q.position.distance_to(s.position)>s.rng():
			q=null
			if s.think<.12 or s.shot!=null:
				q=targets(s)
				if q is City:
					q=null
			s.shot=q
		if q!=null and q.position.distance_to(s.position)<s.rng():
			s.cd=Data.SHIP[s.cls].cd*randf_range(.9,1.4)
			fire(s,q,Data.SHIP[s.cls].dmg*s.dmgk*gunk(s,q)*.85,0)
	if s.side==2 and s.order!="flee" and s.hp<s.maxhp*.35 and s.size()>3:
		s.order="flee"
		s.tgt=null
		s.goal=s.home+(s.home-s.position).normalized()*10.0
		s.fl=T+22.0
		if s.has_meta("rdr"):
			s.local=true
	if s.order=="idle" and s.has_meta("rdr") and (s.side==2 or rv.at!=cur) and not nest_by(s.home):
		go_home(s)
	if s.side==2 and s.order=="raid" and s.fl>0 and T>s.fl:
		s.order="flee"
		s.tgt=null
		s.road=null
		s.goal=s.home
		s.fl=T+40.0
		s.local=true
	if s.order=="flee" and s.local and (s.side==2 or s.has_meta("rdr")) and (T>s.fl or s.position.distance_to(s.home)<14) and not signals.any(func(q): return q.type=="raiders" and not q.done and q.pos.distance_to(s.home)<30):
		gone(s)
		s.hp=0
		s.queue_free()
		return
	if s.order=="flee" and (T>s.fl or (s.goal!=null and s.position.distance_to(s.goal)<8.0)):
		s.order="idle"
		s.goal=null
		s.home=s.position
	s.steer(dt)
	s.cd-=dt
	if s.cd<=0 and s.tgt!=null and valid(s.tgt) and Data.SHIP[s.cls].dmg>0:
		var d=s.position.distance_to(s.tgt.position)-(s.tgt.radius() if s.tgt is City else 0.0)
		if d<s.rng():
			s.cd=Data.SHIP[s.cls].cd*randf_range(.8,1.25)
			volley(s)
	if T-s.hitT>(6.0 if s.side!=0 else 5.0/s.fx.get("reg",1.0)):
		s.sh=min(s.maxsh,s.sh+s.maxsh*.05*(s.fx.get("reg",1.0) if s.side==0 else 1.0)*dt)
		if s.side!=0:
			s.hp=min(s.maxhp,s.hp+s.maxhp*.004*dt)
func gunk(s,t):
	var big=t is City or t.size()>6.5 or t.boss!=null
	var k=Data.SHIP[s.cls].get("big" if big else "small",1.0)
	if s.side==0 and s.cls!="scout":
		k*=1.0+aura(s)
	return k if s.side!=0 or s.fx.is_empty() else k*(s.fx.big if big else s.fx.small)
func volley(s):
	var D=Data.SHIP[s.cls]
	var n=Data.SHOTS.get(s.cls,1)
	if s.cls=="destroyer":
		# three things at once
		var l=[s.tgt]
		for o in ships:
			if l.size()<3 and o!=s.tgt and hostile(s.side,o.side) and o.hp>0 and not o.cloak and (o.boss==null or o.res>0.0) and o.position.distance_to(s.position)<s.rng():
				l.append(o)
		for i in 3:
			var t=l[i%l.size()]
			if valid(t):
				fire(s,t,D.dmg*s.dmgk*gunk(s,t)/3.0,i)
	else:
		var t=s.tgt
		for i in n:
			if valid(t):
				fire(s,t,D.dmg*s.dmgk*gunk(s,t)/n,i)
func stock(s):
	if not s.has_meta("stock"):
		s.set_meta("stock",int(s.fx.bay))
	return int(s.get_meta("stock"))
func deck(s):
	# the fighters at home, parked on her deck where you can see them
	if s.cls!="carrier" or cur!=view:
		return
	var n=stock(s)
	var have=s.get_meta("parked",[])
	if have.size()==n:
		return
	for q in have:
		if is_instance_valid(q):
			q.queue_free()
	have=[]
	var bb=s.mi.mesh.get_aabb()
	for i in n:
		var f=MeshInstance3D.new()
		f.mesh=City.mesh("s_fighter_1")
		f.material_override=s.mi.material_override
		f.scale=Vector3.ONE*bb.size.z*.08
		f.position=Vector3((i%2-.5)*bb.size.x*.28,bb.position.y+bb.size.y*.92,bb.position.z+bb.size.z*(.30+.12*(i/2)))
		s.mi.add_child(f)
		have.append(f)
	s.set_meta("parked",have)
func bay_fill(s,dt):
	var own=ships.filter(func(o): return o.drone==s).size()
	var st=stock(s)
	deck(s)
	if own+st<int(s.fx.bay):
		s.set_meta("build",s.get_meta("build",0.0)+dt)
		if s.get_meta("build")>25.0:
			s.set_meta("build",0.0)
			s.set_meta("stock",st+1)
			deck(s)
func launch_bay(s,dt):
	s.bayt-=dt
	var st=stock(s)
	if s.bayt>0:
		return
	if st<=0:
		s.bayt=2.0
		return
	s.set_meta("stock",st-1)
	deck(s)
	s.bayt=2.5
	var o=add_ship("fighter",0,s.position+s.basis.y*s.size()*.2+s.basis.z*s.size()*.2)
	o.drone=s
	o.title="Fighter"
	var k=Hangar.POW[s.fx.bayt]*1.5
	o.maxhp=45*k
	o.hp=o.maxhp
	o.maxsh=15*k
	o.sh=o.maxsh
	o.dmgk=k*1.2
	o.tgt=s.tgt
	o.order="attack"
func drone_ai(s,dt):
	var m=s.drone
	if m==null or not is_instance_valid(m) or m.hp<=0:
		s.hp=0
		gone(s)
		s.queue_free()
		boom(s.position,.6,true)
		return true
	if (s.tgt==null and m.tgt==null) or s.hp<s.maxhp*.35:
		s.goal=m.position
		s.order="guard"
		s.guard=m
		s.tgt=null if s.hp<s.maxhp*.35 else s.tgt
		s.steer(dt)
		if s.position.distance_to(m.position)<m.size()*.6+3.0:
			s.hp=0
			gone(s)
			s.queue_free()
			m.bayt=3.0
			m.set_meta("stock",stock(m)+1)
			deck(m)
		return true
	if m.tgt!=null and valid(m.tgt):
		s.tgt=m.tgt
		s.order="attack"
	return false
func strip_tick(s,dt):
	var w=s.wk
	if not w in sv.wrecks:
		s.order="idle"
		s.wk=null
		s.goal=null
		s.home=s.position
		s.beam=null
		return
	if s.position.distance_to(w.pos)>16.0+s.size()*.5:
		s.goal=w.pos+(s.position-w.pos).normalized()*(8.0+s.size()*.5)
		return
	s.goal=null
	s.beam=w.pos
	s.load+=dt
	s.face(w.pos-s.position,dt,1.2)
	if s.load>9.0/(1.0+gr.v("survey")):
		s.load=0.0
		s.beam=null
		sv.strip(s,w)
		s.order="idle"
		s.wk=null
		s.home=s.position
const GUNC={phaser=Color(1.0,.75,.45,1),siege=Color(1.0,.55,.3,1),laser=Color(.45,.85,1.0,1),plasma=Color(.85,.5,1.0,1),rocket=Color(1.0,.6,.3,1),rail=Color(.6,1.0,1.0,1),tesla=Color(.7,.9,1.0,1),breaker=Color(1.0,.35,.25,1),lance=Color(.5,.75,1.0,1)}
func fire(s,t,dmg,i=0):
	if s.has_meta("amb"):
		s.remove_meta("amb")
		dmg*=3.0
	if cur!=view:
		hurt(t,dmg*.85,s)
		return
	if bolts.size()>480:
		hurt(t,dmg,s)
		return
	var b=s.global_transform.basis.orthonormalized()
	var o=s.position+b.z*s.size()*.3*(1-i*.6)+b.x*s.size()*.07*(1 if i%2 else -1)+b.y*s.size()*.09
	var big=clampf(s.size()/7.0,.35,2.2)
	var aim=t.position+Vector3(randf()-.5,randf()-.5,randf()-.5)*(t.size()*.35 if t is Ship else t.radius()*1.1)
	if t is City:
		aim=t.position+(o-t.position).normalized()*t.radius()*.98+Vector3(randf()-.5,randf()-.5,randf()-.5)*3
	if s.cls in ["lancer","monitor"]:
		var sp_=26.0 if s.cls=="lancer" else 95.0
		bolts.append({p=o+b.x*(i-.5)*s.size()*.24,v=(b.z if s.cls=="lancer" else (aim-o).normalized())*sp_,l=o.distance_to(aim)/sp_*(1.25 if s.cls=="lancer" else 1.0)+.4,t=t,d=dmg,s=s,k=1.5 if s.cls=="lancer" else 3.2,h=sp_,c=Color(1.0,.45,.15,1) if s.side!=0 else Color(1.0,.85,.5,1)})
		if cam.global_position.distance_to(o)<130:
			play("cannon")
			boom(o+b.z,1.1 if s.cls=="monitor" else .5,true)
			if s.cls=="monitor":
				shake=min(1.0,shake+.12)
		return
	bolts.append({p=o,v=(aim-o).normalized()*(62.0+big*8),l=o.distance_to(aim)/(62.0+big*8),t=t,d=dmg,s=s,k=big,c=(foe_col() if s.side==2 else Color(1.0,.22,.08,1)) if s.side in [1,2] else Color(.66,.5,1.0,1) if s.side==4 else GUNC.get(s.get_meta("gun",""),Color(1.0,.72,.3,1) if s.cls in ["frigate","cruiser","flagship","scout","carrier"] else Color(.4,.7,1.0,1))})
	if cam.global_position.distance_to(o)<90:
		play("cannon" if big>.95 else "laser")
		if big>.95 and spark<6:
			spark+=1
			boom(o+b.z*.6,.28*big,true)
var watch_cd=0.0
func watch_fire(dt):
	watch_cd-=dt
	if watch_cd>0:
		return
	watch_cd=.8
	for q in portals:
		var k="%d-%d"%[mini(cur,q.to),maxi(cur,q.to)]
		if gt.st.get(k,{}).get("use","")!="watch":
			continue
		var best=null
		var bd=70.0
		for s in ships:
			if hostile(0,s.side) and s.boss==null:
				var d=s.position.distance_to(q.pos)
				if d<bd:
					bd=d
					best=s
		if best==null:
			continue
		var dm=30.0*(1.0+.5*int(gt.st[k].get("n",1)))
		if cur!=view:
			hurt(best,dm,null)
			continue
		bolts.append({p=q.pos,v=(best.position-q.pos).normalized()*80,l=q.pos.distance_to(best.position)/80.0,t=best,d=dm,s=null,k=1.2,c=Color(1,.85,.45,1)})
func rise_tick():
	for q in risen_q.duplicate():
		if q.a!=cur or T<q.t:
			continue
		risen_q.erase(q)
		var s=add_ship(q.c,2,q.p)
		s.set_meta("risen",1)
		s.maxhp*=.5
		s.hp=s.maxhp
		s.sh=0.0
		s.title="Risen "+s.title.to_lower()
		s.home=q.h
		s.order=q.o if q.o in ["raid","idle"] else "idle"
		s.guard=q.gd if is_instance_valid(q.gd) else null
		s.repaint("7fe0a0")
		raider(s)
		if cur==view:
			boom(q.p,2.0,true)
			if randf()<.4:
				quiet("A wreck has got up again.","9fe8b0")
func turret_fire(c,dt):
	# the turrets in a bubble's buildings: each galaxy teaches its own
	var G_=bl.guns(c)
	if G_.is_empty() or c.hp<=0 or c.dead or c.owner_id!=0:
		return
	var cdl=c.get_meta("tcd",{})
	var th=Data.GAL[Data.gal_of(cur)].theme
	for gk in G_:
		var G=Builds.GUN[Builds.T[gk].gun]
		cdl[gk]=float(cdl.get(gk,randf()*G[1]))-dt
		if cdl[gk]>0:
			continue
		cdl[gk]=G[1]
		var r=c.radius()+G[2]
		var L_=[]
		var heard=false
		for s in ships:
			if hostile(0,s.side) and s.hp>0 and not s.cloak:
				var d=s.position.distance_to(c.position)
				if d<r:
					L_.append([d,s])
		if L_.is_empty():
			continue
		L_.sort_custom(func(a,b): return a[0]<b[0])
		var dm=G[0]*(1.0+.3*(c.level-1))*(1.0+gr.v("cityguns"))*fm("guns")*(1.0+.22*(tier_()-1))
		for j in mini(G[3],L_.size()):
			var tg=L_[j][1]
			var dd=dm
			if gk=="lantern":
				tg.set_meta("burn",T)
				if th=="undead":
					dd*=2.0
			if gk=="arc" and tg.boss==null:
				tg.sh=maxf(0.0,tg.sh-dd*.8)
			if cur!=view:
				hurt(tg,dd,null)
				continue
			if not heard and cd<2000 and cam.global_position.distance_to(c.global_position)<c.radius()+260.0:
				heard=true
				play("t_"+Builds.T[gk].gun)
			var o=c.position+(tg.position-c.position).normalized()*c.radius()
			var sp_=110.0 if gk in ["prism","arc"] else 70.0
			bolts.append({p=o,v=(tg.position-o).normalized()*sp_,l=o.distance_to(tg.position)/sp_,t=tg,d=dd,s=null,k=1.5 if gk in ["depth","spire","prism"] else 1.0,c=G[4]})
	c.set_meta("tcd",cdl)
func city_fire(c,dt):
	turret_fire(c,dt)
	c.fire_cd-=dt
	if c.fire_cd>0 or c.hp<=0 or c.owner_id==3:
		return
	c.fire_cd=.55 if c.kind=="military" else 1.3
	var r=c.radius()+(46+14*c.mechs if c.kind=="military" else 26)
	var best=null
	var bd=r
	for s in ships:
		if hostile(c.owner_id,s.side):
			var d=s.position.distance_to(c.position)
			if d<bd:
				bd=d
				best=s
	if best and cur!=view:
		hurt(best,(24.0 if c.kind=="military" else 11.0)*(1.0+.35*(c.level-1))*(fm("guns")*(1.0+gr.v("cityguns")+.4*c.mechs*int(c.kind=="military")) if c.owner_id==0 else 1.0)*.85,null)
		return
	if best:
		var o=c.position+(best.position-c.position).normalized()*c.radius()
		var dm=(24.0 if c.kind=="military" else 11.0)*(1.0+.35*(c.level-1))*(fm("guns")*(1.0+gr.v("cityguns")+.4*c.mechs*int(c.kind=="military")) if c.owner_id==0 else 1.0)
		bolts.append({p=o,v=(best.position-o).normalized()*75,l=o.distance_to(best.position)/75.0,t=best,d=dm,s=null,k=1.1,c=Color(1,.25,.1,1) if c.owner_id==1 else Color(1,.8,.4,1)})
func alert_at(p):
	if T-alert_t>6 or alert_p==null:
		alert_p=p
		alert_t=T
		alert_a=cur
func hurt(t,d,by):
	if not valid(t):
		return
	if t is Ship and t.ar!=cur:
		return
	if t is City:
		if t.owner_id==3:
			return
		if t.owner_id==0:
			alert_at(t.position)
		if t.crk<.02 and by!=null and is_instance_valid(by) and by is Node3D and cur==view:
			t.struck_from(by.global_position)
		t.hp-=d
		t.hit_t=1.0
		t.hit_at=T
		if t.owner_id==0 and by!=null and is_instance_valid(by) and by is Ship and by.hush:
			t.mute=T+14.0
		if t.hp<=0:
			city_down(t,by)
		return
	if t.boss!=null:
		if t==t.boss.s:
			gt.reflect(t.boss,d,by)
		d=gt.soften(t,d,by)
		if d<=0.0:
			if spark<5 and by!=null and is_instance_valid(by):
				spark+=1.0
				shield_hit(t,by.position)
			return
	elif t.side==0:
		d*=t.dk
	if t.sh>0 and valid(by):
		shield_hit(t,by.position)
	if t.side==0 and t.size()>3:
		if t.hp<t.maxhp*.35:
			rad.call_("low",t)
		elif t.sh<=0:
			rad.call_("hurt",t)
	if t.sh<=0 and t.size()>2.5 and cam.global_position.distance_to(t.position)<120:
		boom(plate(t,by),.35 if by==null or not is_instance_valid(by) else clampf(by.size()*.05,.3,.85),true)
		if spark<9:
			spark+=1.5
			play("hit")
	t.hitT=T
	var sk=1.0
	var hk=1.0
	if by!=null and is_instance_valid(by) and by is Ship and by.side==0 and not by.fx.is_empty():
		sk=by.fx.get("shp",1.0)
		hk=by.fx.get("hlp",1.0)
	var a=min(t.sh,d*sk)
	t.sh-=a
	t.hp-=maxf(0.0,d-a/sk)*hk
	if t.side==0 and not t.tgt and t.order=="idle" and valid(by):
		t.tgt=by
	if t==pilot:
		shake=min(1.0,shake+.15)
	if by==pilot and pilot!=null:
		hitm=.18
	if t.hp<=0:
		if t.size()>7 and hulks.size()<7 and cur==view:
			hulk(t)
		else:
			boom(t.position,t.size()*.9)
			wreckage(t.position,t.size(),t.vel,t.side)
		if t.boss!=null:
			gone(t)
			sel.erase(t)
			gt.part_down(t)
			t.queue_free()
			return
		if t.side!=0 and (by==null or (is_instance_valid(by) and by.side==0)):
			stats_.kills+=1
			yd.credit(by,t)
			gr.gain("voss",.5+t.size()*.35)
			if by!=null and by==pilot:
				gr.gain("iona",3)
			rad.call_("kill",by,t)
			if t.side==1:
				rv.P=max(0.0,rv.P-.02*Data.SHIP[t.cls].cap)
				if t.title=="Dominion scout":
					rv.rel-=3
		sv.died(t,by)
		if t.has_meta("capt"):
			sg.fell(t)
		if str(t.get_meta("sig",""))=="swarm":
			var ran=0
			for o in ships:
				if o!=t and o.side==2 and o.boss==null and o.hp>0 and not o.has_meta("sig") and o.position.distance_to(t.position)<220.0:
					o.order="flee"
					o.tgt=null
					o.road=null
					o.local=true
					o.fl=T+26.0
					o.goal=o.position+(o.position-t.position).normalized()*160.0+Vector3(randf_range(-30,30),randf_range(-20,20),randf_range(-30,30))
					ran+=1
			if ran>0:
				notify("The brood mother is dead, and the rest of them scatter.","f2c46d")
		if t.side==2 and (t.has_meta("sig") or t.title.ends_with("captain") or t.title=="A Reed"):
			stats_["sig_g%d"%Data.gal_of(cur)]=int(stats_.get("sig_g%d"%Data.gal_of(cur),0))+1
		if t.side==2 and t.boss==null and not t.has_meta("risen") and Data.GAL[Data.gal_of(cur)].theme=="undead" and not plo.over("undead") and T-float(t.get_meta("burn",-99.0))>3.0 and randf()<.35:
			risen_q.append({c=t.cls,p=t.position,t=T+2.6,a=cur,h=t.home,o=t.order,gd=t.guard})
		if has_meta("dbg") and t.side==0 and t.drone==null:
			var kk="A%d %s %s by %s %s"%[cur,t.cls,t.order,by.side if is_instance_valid(by) and by!=null and by is Ship else "?",by.title if is_instance_valid(by) and by!=null and by is Ship else ""]
			var D_=get_meta("dbg")
			D_[kk]=D_.get(kk,0)+1
		if t.side==0 and not t.duty.is_empty():
			wd.convoy_lost(t)
		if t.side==0 and t.has_meta("cg"):
			tr.sunk(t)
		elif t.side==0 and t.drone==null:
			stats_.lost+=1
			if t==pilot:
				leave_pilot()
			hg.ship_lost(t,by)
		gone(t)
		sel.erase(t)
		t.queue_free()
		for s in signals:
			if s.type=="raiders" and not s.done and s.has("spawned"):
				nest_check(s)
func nest_check(s):
	if ships.any(func(e): return e.side==2 and e.home.distance_to(s.pos)<30 and e.position.distance_to(s.pos)<120):
		return
	s.done=true
	stats_.nests=stats_.get("nests",0)+1
	stats_["nests_g%d"%Data.gal_of(cur)]=int(stats_.get("nests_g%d"%Data.gal_of(cur),0))+1
	gr.gain("voss",25)
	var nb=int(130*Data.PAY[tier_()]*pow(cost_k(),.6))
	res.cr+=nb
	nest_t=randf_range(700,1000)
	if randf()<.55:
		hg.found(hg.roll(hg.drop_tier(),.12),"In the nest")
	notify("Raider nest cleared. +%d credits from the neighbours."%nb,"f2c46d")
var glass_=[]
func burst(c,by):
	if cur!=view:
		return
	if by!=null and is_instance_valid(by) and by is Node3D:
		c.struck_from(by.global_position)
	var m=MeshInstance3D.new()
	m.mesh=City.pieces()
	m.material_override=City.pcm
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	net.add_child(m)
	m.global_transform=c.global_transform.scaled_local(Vector3.ONE*10.0)
	m.set_instance_shader_parameter("hit",c.hit_d)
	m.set_instance_shader_parameter("age",0.0)
	glass_.append([m,0.0])
func glass_tick(dt):
	for q in glass_.duplicate():
		q[1]+=dt
		if not is_instance_valid(q[0]):
			glass_.erase(q)
		elif q[1]>12.0:
			q[0].queue_free()
			glass_.erase(q)
		else:
			q[0].set_instance_shader_parameter("age",q[1])
func city_down(c,by):
	boom(c.position,c.radius()*1.3)
	if c.owner_id!=0 or c.kind!="home":
		burst(c,by)
	if c.owner_id==0 and c.kind=="home" and cur!=0 and fn.on!=null and fn.on.here and int(fn.on.i)==cur:
		return fn.fall(cur)
	if c.owner_id==1 and (by==null or not is_instance_valid(by) or by.side==0):
		for s in ships:
			if s.tgt==c:
				s.tgt=null
				if s.side==0 and s.order=="attack":
					s.order="idle"
					s.goal=null
					s.home=s.position
		ring(c.position,c.radius()*2.2)
		wreckage(c.position,c.radius()*1.6,Vector3.ZERO,c.owner_id if c.owner_id in [0,1,2] else 3)
		for l in links.filter(func(l): return l.a==c or l.b==c):
			l.node.queue_free()
			links.erase(l)
		cities.erase(c)
		if rv.held.has(cur) and nem_cities().is_empty():
			rv.lost_ground.call_deferred()
		if sel_city==c:
			sel_city=seat()
		cities.erase(c)
		if sel_city==c:
			sel_city=seat()
		var nm=c.title
		var p=c.position
		c.queue_free()
		add_signal({type="ruin",pos=p,seen=true,done=false,sub="nemesis",v=tier_(),nm=nm})
		gr.gain("voss",30)
		notify("%s is broken. Send a ship to see what's left."%nm,"f2c46d")
		play("build")
	elif c.owner_id==0:
		c.rep=false
		c.hp=c.maxhp*.3 if c.kind=="home" else 0.0
		if c.kind=="home":
			# they take what's in her own warehouses, not everybody's, and there's nothing left to take from a place that's just been robbed
			var again=T-float(c.get_meta("robbed",-999.0))<300.0
			var hs_=0
			for q in wd.bubbles():
				hs_+=int(q.kind=="home" and wd.area_of(q)==0)
			if not again:
				var f=clampf(.5/maxf(1.0,hs_),.04,.25)
				for k in ["cr","metal","food","water"]:
					res[k]*=1.0-f
				c.set_meta("robbed",T)
			if again:
				quiet("%s was sacked again. There was nothing left to take."%c.title,"ff7a5c")
			else:
				notify("%s was sacked. Her stores are gone, but she stands."%c.title,"ff7a5c")
		else:
			c.dead=true
			c.queue=[]
			gr.recount()
			notify(Say.one("dark")%c.title,"ff7a5c")
			if c.owner_id==0:
				gd.fallen()
		play("alert")
		for s in ships:
			if s.tgt!=c:
				continue
			s.tgt=null
			if s.order!="raid":
				continue
			if s.has_meta("rdr"):
				go_home(s)
			else:
				s.order="idle"
				s.goal=s.home
func relight_cost(c):
	var o=build_cost(c.kind)
	for k in o:
		o[k]=int(o[k]*.5)
	return o
func relight(c):
	var k=relight_cost(c)
	if c.fix>0:
		return
	if not can(k):
		return notify("Rebuilding takes more than you have.","ff9a7a")
	pay(k)
	c.fix=40.0+14.0*c.level
	play("build")
	gr.gain("mara",8)
var _bq:QuadMesh
var _bm
var spark=0
static var _fq
static var _fm
func flat_quad():
	if _fq==null:
		_fq=QuadMesh.new()
		_fq.size=Vector2(2,2)
func fireball(p,r,t):
	# a ball of real fire. a dozen or so at a time is plenty, and past that the smallest goes without
	if balls.size()>=16:
		return
	if _fm==null:
		_fm=ShaderMaterial.new()
		_fm.shader=load("res://shaders/fireball.gdshader")
		_fm.render_priority=2
	flat_quad()
	var n=MeshInstance3D.new()
	n.mesh=_fq
	n.material_override=_fm
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position=p
	n.scale=Vector3.ONE*r*.42
	n.set_instance_shader_parameter("seed",randf()*20.0)
	n.set_instance_shader_parameter("age",0.0)
	net.add_child(n)
	var f=null
	if r>2.5:
		# and the flash that comes before it
		var m=ShaderMaterial.new()
		m.shader=load("res://shaders/sprite.gdshader")
		m.set_shader_parameter("col",Vector3(1.0,.72,.42))
		m.set_shader_parameter("core",.22)
		m.set_shader_parameter("rays",1.4)
		var s=MeshInstance3D.new()
		s.mesh=_fq
		s.material_override=m
		s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.scale=Vector3.ONE*3.2
		n.add_child(s)
		f={n=s,m=m,k=1.1,fade=1.0}
	balls.append({n=n,r=r,t=t,l=0.0,f=f})
var hits=[]
var hit_i=0
static var _hm
func struck(p,r):
	if hits.is_empty():
		flat_quad()
		_hm=ShaderMaterial.new()
		_hm.shader=load("res://shaders/hit.gdshader")
		_hm.render_priority=2
		for n in 64:
			var q=MeshInstance3D.new()
			q.mesh=_fq
			q.material_override=_hm
			q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			q.visible=false
			glob.add_child(q)
			hits.append({n=q,l=0.0,t=1.0})
	var h=hits[hit_i%hits.size()]
	hit_i+=1
	h.l=0.0
	h.t=randf_range(.34,.55)+r*.06
	h.n.position=p
	h.n.scale=Vector3.ONE*(r*3.4+.35)
	h.n.visible=true
	h.n.set_instance_shader_parameter("seed",randf()*50.0)
	h.n.set_instance_shader_parameter("age",0.0)
func hits_tick(dt):
	for h in hits:
		if not h.n.visible:
			continue
		h.l+=dt
		if h.l>=h.t:
			h.n.visible=false
		else:
			h.n.set_instance_shader_parameter("age",h.l/h.t)
static var _curve
static var _ramp
func boom(p,r,small=false):
	if cur!=view:
		return
	if small:
		return struck(p,r)
	fireball(p,r*1.5,.75+r*.13)
	if _bq==null:
		City.statics()
		_bq=QuadMesh.new()
		_bm=City.smoke_mat.duplicate()
		_bm.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		_bm.proximity_fade_enabled=false
		_bm.albedo_color=Color(.4,.38,.36)
		_bq.material=_bm
		_curve=CurveTexture.new()
		var cv=Curve.new()
		cv.add_point(Vector2(0,1))
		cv.add_point(Vector2(1,.15))
		_curve.curve=cv
		_ramp=GradientTexture1D.new()
		var gr=Gradient.new()
		gr.set_color(0,Color(1,.95,.8,1))
		gr.add_point(.18,Color(1,.6,.2,.9))
		gr.add_point(.5,Color(.7,.15,.04,.5))
		gr.set_color(gr.get_point_count()-1,Color(.1,.02,.01,0))
		_ramp.gradient=gr
	if r<2.0:
		struck(p,r)
	var e=GPUParticles3D.new()
	var m=ParticleProcessMaterial.new()
	m.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius=r*.25
	m.spread=180
	m.gravity=Vector3.ZERO
	m.initial_velocity_min=r*.3
	m.initial_velocity_max=r*1.9
	m.damping_min=r*.5
	m.damping_max=r*1.2
	m.scale_min=r*.1
	m.scale_max=r*.55
	m.scale_curve=_curve
	m.color_ramp=_ramp
	e.process_material=m
	e.draw_pass_1=_bq
	e.amount=int(clampf(14+r*3,14,46))
	e.lifetime=.9+r*.09
	e.one_shot=true
	e.explosiveness=.92
	e.position=p
	net.add_child(e)
	e.emitting=true
	get_tree().create_timer(e.lifetime+1.0).timeout.connect(e.queue_free)
	var d=cam.global_position.distance_to(p)
	if d<220:
		play("bigboom" if r>6 else "boom")
		shake=min(1.0,shake+r/(d+5.0))
func sim_bolts(dt):
	var i=0
	var n=0
	spark=max(0,spark-dt*14)
	while i<bolts.size():
		var b=bolts[i]
		b.l-=dt
		if b.has("h") and is_instance_valid(b.t):
			# torpedoes and shells find their own way
			var to=b.t.position-b.p
			b.v=b.v.normalized().lerp(to.normalized(),min(1.0,dt*3.2)).normalized()*b.h
			if to.length()<b.t.size()*.35+b.h*dt+1.0 if b.t is Ship else to.length()<b.t.radius()+1.0:
				b.l=0.0
		if b.has("fr") and fl.strike(b,dt):
			b.l=0.0
		b.p+=b.v*dt
		if b.l<=0:
			hurt(b.t,b.d,b.s) if is_instance_valid(b.t) and not (b.t==pilot and pilot!=null and (fl.safe() or b.p.distance_to(pilot.position)>pilot.size()*.45+1.2)) else null
			if b.k>1.0 and spark<6:
				spark+=1
				boom(b.p,.45*b.k,true)
			bolts[i]=bolts[-1]
			bolts.pop_back()
			continue
		var y=b.v.normalized()
		var toc=(cam.global_position-b.p).normalized()
		var x=y.cross(toc).normalized()
		bmm.set_instance_transform(n,Transform3D(Basis(x*.22*b.k,y*3.2*sqrt(b.k),x.cross(y)),b.p))
		bmm.set_instance_custom_data(n,b.c)
		n+=1
		i+=1
	for s in ships:
		if s.beam==null or n>=498:
			continue
		var o=s.position+s.global_basis.orthonormalized().z*s.size()*.32
		var y=s.beam-o
		var x=y.normalized().cross((cam.global_position-o).normalized()).normalized()
		bmm.set_instance_transform(n,Transform3D(Basis(x*(.5+.2*sin(T*40.0)),y,x.cross(y.normalized())),o+y*.5))
		bmm.set_instance_custom_data(n,Color(1,.62,.2,.75))
		n+=1
	if gt.f!=null and not gt.f.get("lines",[]).is_empty() and n<480:
		# light with an edge to it
		for L in gt.f.lines:
			var y=L[1]-L[0]
			var x=y.normalized().cross((cam.global_position-L[0]).normalized()).normalized()
			for w in [2.4,1.0]:
				bmm.set_instance_transform(n,Transform3D(Basis(x*L[2]*w*(1.0+.06*sin(T*31.0)),y,x.cross(y.normalized())),L[0]+y*.5))
				bmm.set_instance_custom_data(n,Color(L[3].r,L[3].g,L[3].b,.08 if w>1.5 else .2))
				n+=1
	bmm.visible_instance_count=n
	if env!=null:
		env.tonemap_exposure=lerpf(env.tonemap_exposure,1.05*(dark if gt.f!=null else 1.0),minf(1.0,dt*2.0))
# ------------------------------------------------------------ frame
func area_step(sd):
	# one tick of whatever area is current
	crowd()
	for s in crowd_:
		if is_instance_valid(s) and s.hp>0 and s!=pilot and s.ar==cur:
			ship_ai(s,sd)
	if pilot and valid(pilot) and cur==view:
		fly(sd)
	for c in cities:
		city_fire(c,sd)
	watch_fire(sd)
	rise_tick()
	gt.tick(sd)
	sv.tick(sd)
const TRAM_V=[1.0,1.0,1.35,1.8]
func lay_way(l):
	# a road doesn't move, so which way a tram faces on each stretch of it is worked out once
	var P=PackedVector3Array(l.pts)
	l.way=l.pts
	l.way_p=P
	for k in ["way_f","way_b","wide_f","wide_b","way_s"]:
		l[k]=[]
	for i in P.size()-1:
		var d=(P[i+1]-P[i]).normalized()
		var f=Basis.looking_at(-d,Vector3.UP)
		var b=Basis.looking_at(d,Vector3.UP)
		l.way_f.append(f*Basis.from_scale(Vector3(.56,.56,.56)))
		l.way_b.append(b*Basis.from_scale(Vector3(.56,.56,.56)))
		l.wide_f.append(f*Basis.from_scale(Vector3(.81,.81,.56)))
		l.wide_b.append(b*Basis.from_scale(Vector3(.81,.81,.56)))
		l.way_s.append(Vector3(-d.z,0,d.x)*.3)
var tram_near=[]
var tram_look=0.0
var tram_n=0
func _process(dt):
	dt=min(dt,.1)
	pad.tick(dt)
	if laying.size()>0:
		lay_tick()
	warp_tick(dt)
	wd.trip_tick(dt)
	portal_tick(dt)
	au.tick(dt)
	fx_tick(dt)
	var sd=dt*speed if started else 0.0
	T+=sd
	if started and sd>0:
		fa.tick(sd)
		eco.spin(sd)
		pe.spin(sd)
		rad.tick(sd)
		if pilot:
			jb.c.flown+=sd
	if started and sd>0:
		sim_acc+=sd
		beat(dt)
		area_step(sd)
		wd.others(sd)
		sg.step(sd)
		autosave+=dt
		if autosave>60:
			autosave=0
			save(true)
	sim_bolts(sd if started else dt)
	camera(dt)
	cosmos.slide_tick(dt)
	if pilot:
		cosmos.place(34.0,Vector3.ZERO)
	if pilot or (dust and dust.visible):
		dust_tick(dt)
		hitm=max(0.0,hitm-dt)
	var vcd=34.0 if pilot else cd
	cosmos.update(vcd,0)
	for j in wd.W:
		wd.W[j].net.visible=not bay.on and not room.on and vcd<17000 and wd.near(j,view) and (j==view or vcd>260)
	skym.set_shader_parameter("vis",1.0-cosmos.lf(2e5,2e6,vcd))
	chatter(dt)
	var cp=cam.global_position
	for c in cities:
		c.update_view(cp,dt,0)
	ax_t-=dt
	if ax_t<=0:
		ax_t=1.5
		var W_={}
		for l in links:
			if not is_instance_valid(l.a) or not is_instance_valid(l.b):
				continue
			# the road leaves the glass at an angle to the straight line, the way link_pts bends it
			var d_=l.b.position-l.a.position
			d_.y=0
			d_=d_.normalized()
			var sd_=Vector3(-d_.z,0,d_.x)
			var sg=1.0 if (l.a.id+l.b.id)%2 else -1.0
			for c in [l.a,l.b]:
				var dir=d_*.36+sd_*.22*sg if l.a==c else -d_*.36-sd_*.22*sg
				if not W_.has(c):
					W_[c]=[]
				W_[c].append(atan2(dir.z,dir.x))
		for c in cities:
			c.annex(W_.get(c,[]))
	for s in signals:
		if s.node==null:
			continue
		if s.node is City:
			s.node.update_view(cp,dt,0)
		elif s.node is Ship:
			s.node.view(cp)
			s.node.rotate_y(dt*.02)
		else:
			s.node.rotate_y(dt*.15)
	ph.tick(dt)
	for s in ships:
		s.view(cp)
	st.view(cp)
	nb.turn(dt)
	if cd>260 and cd<17000 and not pilot:
		for j in wd.W:
			if j==view or not wd.near(j,view):
				continue
			for c in wd.W[j].cities:
				c.update_view(cp,dt,0)
			for s in wd.W[j].ships:
				s.view(cp)
	for q in portals:
		q.node.get_child(0).mesh=City.mesh("portal_0" if cp.distance_to(q.pos)<170 else "portal_1")
	var n=0
	var gn={}
	var rtr=road_tier()
	var tm_=TRAM_M[rtr]
	if trams.mesh!=tm_:
		trams.mesh=tm_
		tram_mi.material_override=null if City.std(tm_) else City.mvm(0)
	# only trams on roads near the camera are worked out: the rest wouldn't be drawn. four times a second is often enough to look which those are
	tram_look-=dt
	if tram_look<=0.0 or tram_n!=tram_data.size():
		tram_look=.25
		tram_n=tram_data.size()
		tram_near=[]
		var ok={}
		for t in tram_data:
			var id=t.l.pts
			if not ok.has(t.l.node):
				var mid=id[id.size()/2]
				ok[t.l.node]=mid.distance_to(cp)<330.0+maxf(mid.distance_to(id[0]),mid.distance_to(id[-1]))
			if ok[t.l.node]:
				tram_near.append(t)
	var big_:bool=rtr>=2
	var up_:float=1.0+.15*rtr
	for t in tram_near:
		if n>=700:
			break
		var l:Dictionary=t.l
		if l.get("hp",1.0)<=0:
			continue
		var gd_:bool=t.gd
		if gd_ and not big_:
			continue
		if not is_same(l.get("way"),l.pts):
			lay_way(l)
		var P:PackedVector3Array=l.way_p
		var L:=P.size()-1
		var x:float=t.t+t.v*dt*TRAM_V[l.get("lv",1)]*up_
		if x<0 or x>L:
			t.v=-t.v
			x=clampf(x,0.0,L)
		t.t=x
		var i:=mini(int(x),L-1)
		var p:=P[i].lerp(P[i+1],x-i)
		if p.distance_squared_to(cp)>=90000.0:
			continue
		var fwd:bool=t.v>=0
		if gd_:
			p.y-=.7+goods_h*.5
			var j_:int=gn.get(t.k,0)
			if j_<120:
				goods[t.k].set_instance_transform(j_,Transform3D(l.way_f[i] if fwd else l.way_b[i],p))
			gn[t.k]=j_+1
		else:
			p+=l.way_s[i] if fwd else -l.way_s[i]
			trams.set_instance_transform(n,Transform3D((l.wide_f[i] if fwd else l.wide_b[i]) if big_ else (l.way_f[i] if fwd else l.way_b[i]),p))
			n+=1
	for k_ in goods:
		goods[k_].visible_instance_count=gn.get(k_,0)
	trams.visible_instance_count=n
	gate.rotate_object_local(Vector3(0,0,1),dt*.002)
func focus(c,d=0.0):
	c=wd.real(c)
	if c==null:
		return
	var ar_=c.ar if c is Ship else wd.area_of(c)
	if ar_!=view:
		wd.look(ar_)
		ct=c.position
	follow=c if c is Ship else null
	ct_g=c.position+(Vector3(0,-.04*c.radius(),0) if c is City else Vector3.ZERO)
	cd_g=d if d>0 else (c.radius()*3.4 if c is City else max(9.0,c.size()*3.2))
func cine_tick(dt):
	# a city you click on gets its moment: the camera swings low round it while its name comes up
	if cine.is_empty():
		return
	var c=cine.c
	if not is_instance_valid(c) or c.dead and false:
		cine={}
		return
	cine.t+=dt
	var u=cine.t/cine.T
	var e=u*u*(3.0-2.0*u)
	follow=null
	ct_g=c.position+Vector3(0,-.04*c.radius(),0)
	cd_g=c.radius()*lerpf(2.1,3.3,e)
	cy_g=cine.y0+lerpf(-.9,.25,e)
	cp_g=lerpf(.08,.42,e)
	cinematic=.6
	if cine.t>=cine.T:
		cine={}
func camera(dt):
	if bay.on:
		return bay.tick(dt)
	if room.on:
		return room.tick(dt)
	shake=max(0.0,shake-dt*1.6)
	if pilot and valid(pilot) and not ph.on:
		fl.camera(dt)
	else:
		cine_tick(dt)
		if follow:
			if valid(follow):
				if follow is Ship and follow.ar!=view and trip_free():
					wd.look(follow.ar)
					ct=follow.position
				ct_g=follow.position
			else:
				follow=null
		var k=1.0-exp(-dt*7.0)
		ct=ct.lerp(ct_g,k)
		cd=exp(lerpf(log(cd),log(cd_g),1.0-exp(-dt*(1.1 if cinematic>0 else 7.0))))
		cinematic=max(0.0,cinematic-dt)
		if cd>4.3e11:
			cd=34.0
			cd_g=34.0
			ct=seat().position+Vector3(0,-.4,0)
			ct_g=ct
			cinematic=0
			hud.toast("You are back where you started. It was always this big.","f2c46d")
		cyaw=lerp_angle(cyaw,cy_g,k)
		cpitch=lerpf(cpitch,cp_g,k)
		cam.fov=lerpf(cam.fov,ph.fov() if ph.on else 38.0,k)
		if not started:
			cy_g+=dt*.045
		var dir=Vector3(sin(cyaw)*cos(cpitch),sin(cpitch),cos(cyaw)*cos(cpitch))
		var pl=cosmos.place(cd,ct)
		cam.position=cosmos.F+dir*pl
		cam.look_at(cosmos.F)
		if started and cd<60.0:
			# close in, the walls are real: never stand inside one
			var cw_=city_here()
			# only for somewhere the wheel brought you to, out in the open. looking at the middle of a city, there are walls between you and it, and they're what you came to see
			if cw_!=null and sld.near(cw_) and cd<16.0 and street_p!=null and ct_g.distance_to(street_p)<.6:
				var room_=sld.clear_from(cw_,cosmos.F,dir,pl)
				push=lerpf(push,clampf(room_/pl,.12,1.0),1.0-exp(-dt*(14.0 if room_/pl<push else 3.0)))
				if push<.995:
					cam.position=cosmos.F+dir*pl*push
			else:
				push=1.0
		if not started and hud.founder_ui==null:
			cam.translate(Vector3(-5.2,0,0))
		if started and not hud.typing() and not pad.on:
			var m=Vector2(Input.get_axis("ui_left","ui_right"),Input.get_axis("ui_up","ui_down"))
			if Input.is_key_pressed(KEY_A):
				m.x-=1
			if Input.is_key_pressed(KEY_D):
				m.x+=1
			if Input.is_key_pressed(KEY_W):
				m.y-=1
			if Input.is_key_pressed(KEY_S):
				m.y+=1
			if m!=Vector2.ZERO and cd<9000:
				follow=null
				ct_g+=(Vector3(cos(cyaw),0,-sin(cyaw))*m.x+Vector3(sin(cyaw),0,cos(cyaw))*m.y)*cd*dt*.85
			if follow==null and trip_free():
				wd.drift_view()
			if Input.is_key_pressed(KEY_Q):
				cy_g-=dt*1.4
			if Input.is_key_pressed(KEY_E):
				cy_g+=dt*1.4
	if shake>0:
		cam.h_offset=randf_range(-1,1)*shake*.12*op.v.shake
		cam.v_offset=randf_range(-1,1)*shake*.12*op.v.shake
func trip_free():
	return wd.trip.is_empty()
func enter_pilot(s=null):
	fl.enter(s)
func leave_pilot():
	fl.leave()
func fly(dt):
	fl.tick(dt)
func _input(e):
	if pad.hear(e):
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion and not ph.on and e.device!=Pad.DEV:
		fl.input(e)
var bump=-9.0
var pdist=1.0
var lock=null
var lock_on=false
var pturn=Vector2.ZERO
var dust:MultiMeshInstance3D
var dpos=PackedVector3Array()
var hitm=0.0
var aimz=0.0
func dust_tick(dt):
	# motes that stream past, so you can feel how fast you are going and which way
	if dust==null:
		dust=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		var q=QuadMesh.new()
		q.size=Vector2(.05,1.0)
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color=Color(.75,.82,1,.30)
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		q.material=m
		mm.mesh=q
		mm.instance_count=170
		dust.multimesh=mm
		dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dust.custom_aabb=AABB(Vector3.ONE*-1e5,Vector3.ONE*2e5)
		add_child(dust)
		for i in 170:
			dpos.append(Vector3(randf_range(-34,34),randf_range(-34,34),randf_range(-34,34)))
	dust.visible=pilot!=null
	if pilot==null or not valid(pilot):
		return
	var v=pilot.vel
	var sp=v.length()
	var dir=v/sp if sp>.5 else Vector3.FORWARD
	var len_=clampf(sp*.045,.06,2.6)
	var cp=cam.global_position
	var P=pilot.position
	for i in 170:
		var p=dpos[i]-v*dt
		for a in 3:
			if p[a]>34.0:
				p[a]-=68.0
			elif p[a]<-34.0:
				p[a]+=68.0
		dpos[i]=p
		var w=P+p
		var x=dir.cross(cp-w).normalized()
		dust.multimesh.set_instance_transform(i,Transform3D(Basis(x*clampf(sp*.05,.25,1.0),dir*len_,x.cross(dir)),w))
func near_wreck():
	var b=null
	var bd=24.0
	for w in sv.wrecks:
		var d=w.pos.distance_to(pilot.position) if pilot else 1e9
		if d<bd+(12.0 if w.big else 0.0):
			bd=d
			b=w
	return b
# ------------------------------------------------------------ orders & picking
func ground(mp,y=0.0):
	var o=cam.project_ray_origin(mp)
	var d=cam.project_ray_normal(mp)
	if sel.size()>0:
		y=sel[0].position.y
	if absf(d.y)<.02:
		return null
	var t=(y-o.y)/d.y
	return o+d*t if t>0 and t<4000 else null
func pick(mp):
	var best=null
	var bd=1e9
	var o=cam.project_ray_origin(mp)
	var d=cam.project_ray_normal(mp)
	for s in ships:
		if cam.is_position_behind(s.position):
			continue
		var p=cam.unproject_position(s.position)
		var r=max(13.0,cam.unproject_position(s.position+cam.global_basis.x*s.size()*.45).distance_to(p))
		var q=p.distance_to(mp)
		if q<r and cam.position.distance_to(s.position)<bd:
			bd=cam.position.distance_to(s.position)-8
			best=s
	for c in cities+signals.filter(func(s): return s.node is City and not s.done and s.seen).map(func(s): return s.node):
		var oc=c.position-o
		var t=oc.dot(d)
		if t<0:
			continue
		var m=(oc-d*t).length()
		if m<max(c.radius(),t*.012) and t<bd:
			bd=t
			best=c
	return best
func pick_portal(mp):
	for q in portals:
		if not cam.is_position_behind(q.pos):
			var p=cam.unproject_position(q.pos)
			if p.distance_to(mp)<max(16.0,cam.unproject_position(q.pos+cam.global_basis.x*11).distance_to(p)):
				return q
	return null
func select(x,add=false):
	if x is Mem:
		x=wd.real(x)
		if x==null:
			return
	if x is City and x!=sel_city and started and x.owner_id in [0,3] and pilot==null and cd<1400.0:
		cine={c=x,t=0.0,T=5.5,y0=cyaw,cp=cpitch}
	if not add:
		for s in sel:
			s.sel=false
		sel=[]
	if x is City:
		sel_city=x if x in cities else sel_city
		hud.show_panel("city")
	elif x is Ship and x.side==0:
		if not x in sel:
			sel.append(x)
			x.sel=true
			rad.call_("select",x)
	hud.refresh()
func select_all():
	select(null)
	for s in ships:
		if s.side==0 and not s.cls in Data.CIV and s.drone==null:
			sel.append(s)
			s.sel=true
	hud.refresh()
func command(mp):
	sel=sel.filter(func(x): return is_instance_valid(x) and x.hp>0)
	if sel.is_empty():
		return
	var t=pick(mp)
	var i=0
	var list=sel.filter(func(x): return x.ar==view)
	var away=sel.filter(func(x): return x.ar!=view)
	for x in sel:
		x.way=[]
		x.fin=null
		if x.has_meta("gt"):
			x.remove_meta("gt")
	if away.size()>0:
		var gp=t.position if t!=null else ground(mp)
		if wd.send(away,view,gp)>0:
			hud.ping(gp if gp!=null else ct,Color(.5,.8,1))
			play("order")
	if list.is_empty():
		return
	list.sort_custom(func(a,b): return a.size()>b.size())
	var foe=t!=null and ((t is Ship and hostile(0,t.side)) or (t is City and t.owner_id in [1,2]))
	rad.call_("attack" if foe else "move",list[0],t if foe else null)
	if foe:
		for s in list:
			s.tgt=t
			s.order="attack"
			s.goal=null
		hud.ping(t.position,Color(1,.35,.2))
		return play("attack")
	if t!=null and (t is Ship and t.side==0 and not t in sel or t is City and t.owner_id in [0,3]):
		for s in list:
			s.order="guard"
			s.guard=t
			s.tgt=null
			s.off=formation(i,list.size(),s)+(Vector3(0,3,0) if t is Ship else Vector3(0,2,t.radius()+8))
			i+=1
		hud.ping(t.position,Color(.4,.9,.6))
		return play("order")
	var near=func(p,px):
		return not cam.is_position_behind(p) and cam.unproject_position(p).distance_to(mp)<px
	for d in deps:
		if near.call(d.pos,24):
			for s in list:
				if s.cls in Data.MINERS:
					s.dep=d
					s.rk_=null
					s.order="idle"
					s.say_=true
				else:
					s.goal=d.pos+formation(i,list.size(),s)+Vector3(0,7,0)
					s.order="move"
					s.tgt=null
					s.home=s.goal
					i+=1
			hud.ping(d.pos,Color(1,.75,.4))
			return play("order")
	var rk=rx.pick(mp) if t==null else null
	if rk!=null:
		var dig=list.filter(func(x): return x.cls in Data.MINERS)
		for s in dig:
			if s.cls=="miner" and rk.s>4.6:
				hud.toast("Too big for a Mining ship. That one needs a Rock breaker.","ffb08a")
				continue
			s.rk_=rk
			s.dep=null
			s.order="idle"
			s.say_=true
		for s in list:
			if not s in dig:
				s.goal=rk.p+formation(i,list.size(),s)+Vector3(0,rk.s*1.5+6,0)
				s.order="move"
				s.tgt=null
				s.home=s.goal
				i+=1
		hud.ping(rk.p,Color(1,.75,.4))
		return play("order")
	var wr=sv.pick(mp) if t==null else null
	if wr!=null:
		for s in list:
			if s.cls in Data.MINERS:
				continue
			s.wk=wr
			wr.told=s.get_instance_id()
			s.tgt=null
			s.load=0.0 if s.cls!="salvager" else s.load
			s.order="idle" if s.cls=="salvager" else "survey" if s==list[-1] or list.size()==1 else "move"
			s.sig=null
			s.goal=wr.pos+formation(i,list.size(),s)*.6+Vector3(0,4,10)
			if s.order=="move":
				s.wk=null
				s.home=s.goal
			i+=1
		hud.ping(wr.pos,Color(.85,.7,.5))
		return play("order")
	var sg=pick_signal(mp) if t==null else null
	if sg:
		return survey(list,sg)
	var g=null
	var sq=st.pick(mp) if t==null else null
	if sq!=null:
		g=sq.p+Vector3(0,sq.r*.5,sq.r+6)
	for q in portals:
		if near.call(q.pos,26) and why_sealed(q.to)=="":
			hud.ping(q.pos,Color(.6,.8,1))
			play("order")
			wd.send(list,q.to,null)
			hud.toast("On their way to %s."%Data.AREAS[q.to].name,"9fd8ff")
			return
		elif near.call(q.pos,26):
			g=q.pos-q.pos.normalized()*26.0
	if g==null:
		g=ground(mp)
	if g==null:
		return
	var dir=(g-list[0].position)
	dir.y=0
	var bs=Basis.looking_at(-dir.normalized(),Vector3.UP) if dir.length()>1 else Basis.IDENTITY
	for s in list:
		s.goal=g+bs*formation(i,list.size(),s)
		s.order="move"
		s.tgt=null
		s.home=s.goal
		i+=1
	hud.ping(g,Color(.5,.8,1))
	play("order")
var push=1.0
var street_p=null
const NEAREST=2.6
var in_n=0
var in_t=0.0
func city_here():
	# the city you're right on top of, if there is one
	var b=null
	var bd=1.35
	for c in cities:
		if c.owner_id!=0 or c.dead:
			continue
		var d=c.position.distance_to(ct)/c.radius()
		if d<bd:
			bd=d
			b=c
	return b
func beside(mp,px):
	# the bubble nearest to where you're pointing, if it's within so many pixels
	var b=null
	for c in cities:
		if cam.is_position_behind(c.position):
			continue
		var d=cam.unproject_position(c.position).distance_to(mp)
		if d<px:
			px=d
			b=c
	return b
func street_at(mp):
	# this close, the wheel goes to whoever or whatever you're pointing at: somebody on the pavement, a lorry, a front door
	var c=city_here()
	if c==null:
		c=beside(mp,9e9)
		if c!=null:
			ct_g=ct_g.lerp(c.position,.4)
		return
	var L=[]
	for q in c.movers:
		if is_instance_valid(q.node) and q.node.visible:
			L.append([q.node.global_position+Vector3.UP*c.scale.x*(.34 if q.who else .2),70.0])
	for n in c.statues:
		if is_instance_valid(n) and n.has_meta("who"):
			L.append([n.global_position+Vector3.UP*c.scale.x*.34,70.0])
	for n in c.ax:
		if is_instance_valid(n):
			L.append([n.global_transform*Vector3(6.0,-5.0,0),150.0])
	var b=null
	var bd=1.0
	for q in L:
		if cam.is_position_behind(q[0]):
			continue
		var d=cam.unproject_position(q[0]).distance_to(mp)/q[1]
		if d<bd:
			bd=d
			b=q[0]
	if sld.near(c):
		# whatever is really under the cursor, a little out from the wall. somebody's face is better still, if they're out in the open
		var o=cam.project_ray_origin(mp)
		var h=sld.hit(c,o,o+cam.project_ray_normal(mp)*90.0)
		if b!=null and sld.hit(c,o,o.lerp(b,.985))!=null:
			b=null
		if b==null and h!=null:
			b=h.position+h.normal*.22+Vector3.UP*.12
		if b==null:
			return
		ct_g=ct_g.lerp(b,.42 if cd_g>8.0 else .3)
		street_p=ct_g
		var v=sld.best(c,ct_g,cyaw,cpitch,cd_g)
		if sld.clear_from(c,ct_g,Vector3(sin(cyaw)*cos(cpitch),sin(cpitch),cos(cyaw)*cos(cpitch)),cd_g)<cd_g*.9:
			cy_g=v[0]
			cp_g=v[1]
	elif b!=null:
		ct_g=ct_g.lerp(b,.34)
func door(mp):
	# whichever of the city's buildings you're nearest to pointing at
	var c=city_here()
	if c==null or c.blds.is_empty():
		return []
	var b=c.blds[0]
	var bd=1e9
	for n in c.ax:
		if not is_instance_valid(n) or not n.get_meta("b","") in c.blds:
			continue
		var p=n.global_transform*Vector3(6.0,-5.0,0)
		var d=ct.distance_to(p)*30.0+(2000.0 if cam.is_position_behind(p) else cam.unproject_position(p).distance_to(mp))
		if d<bd:
			bd=d
			b=n.get_meta("b")
	return [c,b]
func step_in(mp):
	# as near as the street goes. twice more and you're through a door
	var D=door(mp)
	if D.is_empty() or pilot:
		return
	var now_=Time.get_ticks_msec()*.001
	in_n=in_n+1 if now_-in_t<2.5 else 1
	in_t=now_
	if in_n==1:
		return hud.toast("Keep going to step inside the %s."%Builds.T[D[1]].name.to_lower(),"f2c46d")
	in_n=0
	room.open(D[0],D[1])
func zoom_at(mp):
	# wheel towards whatever the cursor is over
	if cd_g<46 and follow==null:
		return street_at(mp)
	if cd_g<46 or cd_g>4000*Data.SP or follow!=null:
		return
	var x=pick(mp)
	# a near miss still counts, or you'd come down in the dark beside the city you were aiming for
	if x==null and cd_g<1500:
		x=beside(mp,150.0)
	var q=x.position if x else ground(mp,ct_g.y)
	if q!=null and q.distance_to(ct_g)<cd_g*1.6:
		ct_g=ct_g.lerp(q,.20 if x else .12)
func to_alert():
	if alert_p==null or T-alert_t>60:
		return hud.toast("All quiet.","9fd8ff")
	if alert_a!=view:
		if wd.near(alert_a,view):
			wd.look(alert_a)
		else:
			return wd.go_look(alert_a,120.0)
	follow=null
	ct_g=alert_p
	cd_g=clampf(cd_g,60,120)
func what(mp):
	# what is under the cursor, and what a right click would do with the ships in hand
	var x=pick(mp)
	var has=sel.any(func(s): return is_instance_valid(s))
	var mn=has and sel.any(func(s): return is_instance_valid(s) and s.cls in Data.MINERS)
	if x is Ship:
		return {p=x.position,r=x.size()*.5,n=("The "+x.nm.trim_prefix("The ") if x.nm!="" else x.title),s="%d%% hull"%(100*x.hp/x.maxhp),a="Right click to attack" if has and hostile(0,x.side) else "Right click to escort" if has and x.side==0 and not x in sel else "",c=Color(1,.45,.35) if hostile(0,x.side) else Color(.6,.88,1)}
	if x is City and x in cities:
		return {p=x.position,r=x.radius(),n=x.title,s="Level %d, %d%% intact"%[x.level,100*x.hp/x.maxhp] if x.owner_id!=3 else "Level %d, neutral"%x.level,a="Right click to attack" if has and x.owner_id in [1,2] else "Right click to guard" if has else "",c=Color(1,.45,.35) if x.owner_id in [1,2] else Color(.95,.78,.5)}
	var sg=pick_signal(mp)
	if sg:
		return {p=sg.pos,r=4.0,n=sig_name(sg),s="%d%% surveyed"%(sg.prog*100) if sg.get("prog",0.0)>0 else "",a=("Right click to attack" if sg.type=="raiders" else "Right click to send your ships") if has else "Click for options",c=Color(.8,.9,1)}
	var wk=sv.pick(mp)
	if wk!=null:
		return {p=wk.pos,r=5.0,n=sv.name_of(wk),s=("%d to salvage"%sv.left(wk))+(", and something worth having" if wk.parts.size()>0 else ""),a="Right click to strip it" if has else "",c=Color(.85,.72,.55)}
	var rk=rx.pick(mp)
	if rk!=null:
		return {p=rk.p,r=rx.size(rk)*1.1,n=rx.name_of(rk),s="%d %s%s"%[rk.left,Data.RNAME[rk.k].to_lower(),". There's something inside" if rk.find!="" else ""],a=("Right click to mine" if mn else ("Mining ships can work this" if rk.s<=4.6 else "Needs a Rock breaker")),c=Color(Data.RCOL[rk.k])}
	var ny=nb.pick(mp)
	if ny!=null:
		return {p=ny.p,r=ny.r,n=Stories.NEAR[ny.i].built,s="A present from the %s"%factions[ny.i].name,a="",c=Color(factions[ny.i].col)}
	var sq=st.pick(mp)
	if sq!=null:
		return {p=sq.p,r=sq.r*.7,n=st.name_of(sq),s=Sights.KIND[sq.k].set if st.known(sq) else "Nobody has been close enough to say",a="Right click to go and look" if has else "",c=Color(1,.85,.62)}
	for d in deps:
		if not cam.is_position_behind(d.pos) and cam.unproject_position(d.pos).distance_to(mp)<24:
			return {p=d.pos,r=4.0,n=Data.RNAME.get(d.k,"Deposit")+" deposit",s="",a="Right click to mine" if mn else "",c=Color(1,.78,.45)}
	for q in portals:
		if not cam.is_position_behind(q.pos) and cam.unproject_position(q.pos).distance_to(mp)<24:
			return {p=q.pos,r=11.0,n=Data.AREAS[q.to].name,s="Open" if why_sealed(q.to)=="" else why_sealed(q.to),a=("Right click to send your ships through" if has and why_sealed(q.to)=="" else "Click for what is known about it"),c=Color(.6,.88,1)}
	return null
func formation(i,n,s):
	if i==0:
		return Vector3.ZERO
	var r=(i+1)/2
	var side=1 if i%2 else -1
	var big=sel[0].size() if sel.size()>0 else 3.0
	for q in sel:
		big=max(big,q.size())
	return Vector3(side*r*max(2.6,big*.55),(i%3-1)*1.6,-absf(r)*2.4*(1 if s.size()>4 else -.8))
func _unhandled_input(e):
	if not cine.is_empty() and ((e is InputEventMouseButton and e.pressed and cine.t>.4) or (e is InputEventKey and e.pressed)):
		cine={}
	if not started:
		return
	if bay.on:
		return bay.input(e)
	if room.on:
		return room.input(e)
	if ph.on and ph.input(e):
		return
	if pilot and not ph.on and e is InputEventKey and fl.input(e):
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_F:
				if pilot:
					leave_pilot()
				else:
					enter_pilot()
			KEY_M:
				if cd_g<900 and not pilot:
					follow=null
					ct_g=Vector3.ZERO if wd.opened()<2 else -wd.off(view)*.5
					cd_g=1080.0 if wd.opened()<2 else 2700.0
					cp_g=1.2
				elif not pilot:
					focus(sel_city if sel_city else seat())
			KEY_H:
				if view==0:
					focus(seat(),34)
				else:
					wd.go_look(0,60.0)
			KEY_SPACE:
				if not pilot:
					to_alert()
			KEY_PAGEUP:
				jump(min(unlocked,cosmos.tier(cd_g)+1))
			KEY_PAGEDOWN:
				jump(max(0,cosmos.tier(cd_g)-1))
			KEY_R:
				var s=near_signal()
				if fa.near():
					fa.greet()
				elif s:
					visit(s)
				elif pilot and near_wreck()!=null:
					sv.strip(pilot,near_wreck())
			KEY_J,KEY_B,KEY_C,KEY_N,KEY_U,KEY_T,KEY_K,KEY_L,KEY_I,KEY_Y:
				if not pilot:
					hud.key_panel(OS.get_keycode_string(e.keycode))
			KEY_P:
				speed=0.0 if speed>0 else 1.0
				hud.refresh()
			KEY_F5:
				save()
				hud.toast("Saved.")
			KEY_F11:
				get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			KEY_G:
				select_all()
			KEY_O:
				ph.open()
			KEY_ESCAPE:
				if pilot:
					leave_pilot()
				elif hud.panel!="":
					hud.show_panel("")
				else:
					hud.menu(true)
		if e.keycode>=KEY_1 and e.keycode<=KEY_9 and not pilot:
			var n=e.keycode-KEY_0
			if e.ctrl_pressed:
				for s in sel:
					s.group=n
				hud.toast("Group %d set."%n if not ad.F.has(n) else "They're with %s now."%ad.F[n].nm)
			else:
				select(null)
				for s_ in wd.fleet():
					if s_.side==0 and s_.group==n:
						var s=wd.real(s_)
						if s!=null:
							sel.append(s)
							s.sel=true
				hud.refresh()
	if pilot:
		return
	if e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if not trip_free():
					return
				var dv=pick_place(e.position) if cd>9500 else -1
				if dv>=0 and not wd.near(dv,view):
					wd.go_look(dv)
					return
				cinematic=0
				if cd_g<=NEAREST*1.01:
					return step_in(e.position)
				zoom_at(e.position)
				cd_g=max(NEAREST,cd_g*(.85 if cd_g<1200 else .74))
			MOUSE_BUTTON_WHEEL_DOWN:
				zoom_out()
			MOUSE_BUTTON_LEFT:
				if cd>700 and e.pressed and e.double_click and pick_place(e.position)>=0:
					wd.go_look(pick_place(e.position))
					return
				if cd>9500:
					if e.pressed:
						pick_site(e.position)
				elif e.pressed and e.double_click:
					var x=pick(e.position)
					if x:
						focus(x)
				elif e.pressed:
					drag0=e.position
				elif drag0!=null:
					if drag0.distance_to(e.position)<8:
						var x=pick(e.position)
						var pq=pick_portal(e.position) if x==null else null
						if pq:
							hud.sel_area=pq.to
							hud.show_panel("paths")
						elif x:
							select(x,e.shift_pressed)
						elif pick_signal(e.position)!=null:
							hud.sel_sig=pick_signal(e.position)
							hud.show_panel("missions")
							play("click")
						elif not e.shift_pressed:
							select(null)
					else:
						var r=Rect2(drag0,e.position-drag0).abs()
						if not e.shift_pressed:
							select(null)
						for s in ships:
							if s.side==0 and not cam.is_position_behind(s.position) and r.has_point(cam.unproject_position(s.position)) and s.cls!="freighter" and not s in sel:
								sel.append(s)
								s.sel=true
						hud.refresh()
					drag0=null
			MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
				if e.pressed:
					orbit=true
					rmb0=e.position
					rmbm=0
				else:
					orbit=false
					if rmbm<7 and e.button_index==MOUSE_BUTTON_RIGHT and cd<9500:
						command(e.position)
	if e is InputEventMouseMotion and orbit:
		rmbm+=e.relative.length()
		if rmbm>=7:
			cy_g-=e.relative.x*.006
			cp_g=clampf(cp_g+e.relative.y*.005,-.5,1.5)
# ------------------------------------------------------------ late-game sandbox, save & load
func late_game():
	new_game({name="Elias Vale",look="elias",mods={}},4242)
	for k in ["iona","mara","voss"]:
		crew[k]=2
	gd.step=99
	for k in Data.RES:
		res[k]={cr=60000,metal=14000,hull=6200,circuits=2400,crystal=2600,ammo=2600,rp=1240,glass=2600,parts=900,cloth=700,brandy=400,instr=160,engine=60,oil=160,cogs=160,chitin=160,chime=160,pearl=160,black=60}.get(k,3800)
	for k in ["mark2","mark3","mark4","capital","flagship","market_halls","laboratories","greenhouses","turret_battery","refineries","orbital_docks"]:
		tech[k]=true
	for s in rl.nodes(0).slice(0,4):
		s.o=0
		rl.built(s).append({id=rl.options_native(s)[s.i%3],lv=2})
	rl.sun=2
	rl.belt=2
	rebonus()
	rl.deco()
	var homes=[cities[0]]
	for hi in 4:
		if hi>0:
			var c=raw("home",homes[0],72.0)
			if c:
				homes.append(c)
				c.title=["Emberhold","Cinderwick","Ashgate","Lanternfall"][hi]
		for k in ["foundry","garden","ice","shipyard","farm","energy","mining","research","military"] if hi<2 else ["mining","farm","energy","garden","foundry","military"]:
			raw(k,homes[-1],33.0)
	for c in mine():
		c.level=1+randi()%3
		apply_city(c)
		c.hp=c.maxhp
	cities[0].level=4
	known_nem=true
	hg.hands=400.0
	rv.P=86.0
	rv.stage=3
	var DG=Data.GAL[4].areas
	rv.held={DG[0]:34.0,DG[1]:0.0}
	rv.rel=-8.0
	var E0=Data.GAL[0].exit
	var G1=Data.GAL[1].areas
	for q in [[Data.gkey(DG[0],DG[1]),1],["0-1",0],["0-2",0],["0-3",0],[Data.gkey(E0[0],E0[1]),0]]:
		gt.st[q[0]]={dead=true,by=q[1]}
	var own=[1,2,3]+Data.GAL[0].areas.filter(func(x): return x>13)+[G1[0]]
	for i in own:
		areas[i].seen=true
		areas[i].won=true
	gal_said["0"]=1
	gt.clear()
	for s in ships.duplicate():
		if s.side==4:
			gone(s)
			s.queue_free()
	gt.place()
	var P=Vector3(52,4,62)
	var i=0
	for q in [["flagship",Vector3(0,3,0),4],["cruiser",Vector3(22,1,-20),4],["cruiser",Vector3(-24,2,-16),3],["frigate",Vector3(38,2,-34),3],["corvette",Vector3(-38,0,-30),3],["corvette",Vector3(46,0,-12),2]]:
		var s=add_ship(q[0],0,P+q[1])
		s.rotation.y=2.5
		s.parts=hg.standard(q[0],q[2])
		for k in s.parts.size():
			if s.parts[k]==null:
				s.parts[k]=hg.make("special",["computer","drones","jammer","bay","scanner"][(k+i)%5],q[2])
		s.crew=hg.need(s)
		s.kl=randi()%30
		s.xp=6.0
		s.rk=2
		apply_ship(s)
		s.hp=s.maxhp
		s.sh=s.maxsh
		i+=1
	for k in 3:
		add_ship("miner",0,Vector3(-26+k*7,6,22)).crew=4
	for k in 2:
		add_ship("salvager",0,Vector3(-30+k*9,9,34)).crew=6
	for k in 3:
		add_ship("freighter",0,Vector3(-40+k*9,4,10)).crew=4
	for k in 9:
		hg.stash.append(hg.roll(4,.1))
	hg.stash.append(hg.relic("lock",3))
	hg.restock()
	for k in 4:
		sv.add(Vector3(90+k*14,8,40-k*12),["corvette","frigate","cruiser","frigate"][k],Vector3.ZERO,0,[hg.roll(3)] if k%2 else [])
	for s in ships:
		apply_ship(s)
	for j in own:
		wd.open_area(j)
		if wd.hub(j)==null:
			wd.settle(j)
		if j<14:
			continue
		# the first galaxy's frontier, settled a while ago: some places further on than others
		var rk=1+j%4
		var o_=cur
		areas[j].rk=rk
		areas[j].rx=Front.RX[rk]
		wd.enter(j)
		mine()[0].level=rk
		apply_city(mine()[0])
		for k in Data.place(j).kinds.slice(0,rk):
			raw(k,mine()[0],33.0)
		for c in mine():
			c.hp=c.maxhp
		wd.sums(j)
		wd.store()
		wd.enter(o_)
		if rk>=3:
			areas[j].role=Front.ROLE.keys()[j%5]
	gr.changed()
	unlocked=3
	journal=[]
	say("Four home clusters, a small good fleet, and a rival two gates away.")
	focus(cities[0],150)
	cp_g=.5
	cy_g=.35
	ct_g=Vector3(22,0,20)
	hud.bigt.l=0.0
	hud.toasts=[]
func raw(k,par,r):
	var p=spot(par,r)
	if p==null:
		return null
	var c=add_city(k,p,0)
	c.parent_i=par.id
	add_link(par,c)
	return c
func v3(v):
	return [snappedf(v.x,.01),snappedf(v.y,.01),snappedf(v.z,.01)]
func snap(list):
	var d={known=known_nem,nem=nem.duplicate(true),cur=cur}
	d.c=cities.filter(func(c): return not (c.owner_id==1 and c.title=="Hidden yard")).map(func(c): return {k=c.kind,l=c.level,o=c.owner_id,p=v3(c.position),i=c.id,par=c.parent_i,t=c.title,hp=c.hp,dead=c.dead,q=c.queue,gov=c.gov,mood=c.mood,x=c.extra,ds=c.dist,fx=c.fix,rp=c.rep,fm=c.form,mk=c.mechs,ln=c.line,nd=c.need,na=c.all,nu=c.up,cm=c.comf,bl=c.blds,mxh=c.maxhp,rad=c.radius(),rok=rd2.k(c) if c.owner_id==0 else 1.0})
	d.links=links.map(func(l): return [l.a.id,l.b.id])
	d.s=list.filter(func(s): return s.boss==null and s.drone==null and s.side!=4 and s.order!="scout" and not s.duty.get("k","") in ["convoy","feat"] and not s.has_meta("feat") and not s.has_meta("host")).map(pack)
	d.wr=sv.snap()
	d.rs=rd2.snap()
	d.rk=rx.snap()
	d.po=portals.map(func(q): return [q.to,v3(q.pos)])
	d.dep=deps.map(func(q): return [q.k,v3(q.pos),q.left,q.max])
	d.sig=signals.map(func(s): return {type=s.type,pos=v3(s.pos),seen=s.seen,done=s.done,sub=s.sub,v=s.v,spawned=s.get("spawned",false),nm=s.get("nm",""),vt=s.get("vault_t","")})
	return d
func old_dist(q):
	# bubbles from older saves arrive with sensible districts already chosen
	if q.has("ds"):
		return q.ds.map(func(x): return int(x))
	var o=[]
	if Grow.DIST.has(q.k) and int(q.o)==0:
		for i in mini(3,int(q.l)/2):
			o.append(0)
	return o
func vet(s,q):
	if q.has("dm"):
		s.set_meta("domes",q.dm)
	if int(q.get("gar",0))>0:
		s.set_meta("gar",1)
	# older saves never said which were only passing. they're the raiders with nobody's name on them, and whoever an attack left behind
	elif s.side in [1,2] and int(q.get("rdr",int(s.title==Data.SHIP[s.cls].name or s.title=="Brood" or s.title.begins_with("Risen ") if s.side==2 else not q.get("lc",false))))>0:
		s.set_meta("rdr",1)
	if int(q.get("jm",0))>0:
		s.set_meta("hj",int(q.jm))
	if float(q.get("hk",0.0))>0.0:
		s.set_meta("hk",float(q.hk))
		apply_ship(s)
		s.hp=minf(s.maxhp,float(q.hp))
		s.sh=minf(s.maxsh,float(q.sh))
	if int(q.get("uid",0))>0:
		s.set_meta("uid",int(q.uid))
	if q.get("cgo",null)!=null:
		s.set_meta("cg",q.cgo)
	if q.get("jbo",null)!=null:
		s.set_meta("jb",q.jbo)
	if float(q.get("mde",0.0))!=0.0:
		s.set_meta("made",float(q.mde))
	if str(q.get("pnt",""))!="":
		s.repaint(q.pnt)
	if str(q.get("trm",""))!="":
		s.retrim(q.trm)
	s.local=q.get("lc",false)
	s.duty=q.get("du",{})
	if s.cls=="scout" and int(q.get("sg",0))>0:
		s.stage=int(q.sg)
		s.parts=[]
		s.remodel()
		s.mi.scale*=1.0
	s.crew=int(q.get("cw",hg.need(s)))
	s.officer=q.get("of","")
	if q.has("pt") and q.pt.size()>0:
		s.parts=q.pt.map(Hangar.fix)
	if s.side==0:
		apply_ship(s)
		s.hp=min(s.maxhp,q.hp)
		s.sh=min(s.maxsh,q.sh)
	elif q.get("mx")!=null:
		s.maxhp=q.mx[0]
		s.maxsh=q.mx[1]
		s.dmgk=q.mx[2]
		s.hp=q.hp
		s.sh=q.sh
	s.tr=int(q.get("tr",-1))
	if q.get("rt")!=null:
		s.ret=Vector3(q.rt[0],q.rt[1],q.rt[2])
	if q.get("nm","")!="":
		s.nm=q.nm
	s.xp=q.get("xp",0.0)
	s.kl=int(q.get("kl",0))
	s.rk=int(q.get("rk",0))
	if s.side==0:
		apply_ship(s)
		s.hp=min(s.maxhp,q.hp)
		s.sh=min(s.maxsh,q.sh)
func unsnap(d):
	var V=func(a):
		return Vector3(a[0],a[1],a[2])
	for q in d.c:
		var c=add_city(q.k,V.call(q.p),int(q.o),int(q.l))
		c.id=int(q.i)
		c.parent_i=int(q.par)
		c.title=q.t
		c.hp=q.hp
		c.dead=q.dead
		c.queue=q.q
		if q.has("gov"):
			c.gov=q.gov
			c.mood=q.mood
			c.extra=q.get("x",false)
			c.dist=old_dist(q)
			c.fix=q.get("fx",0.0)
			c.rep=q.get("rp",false)
			c.mechs=int(q.get("mk",0))
			c.line=int(q.get("ln",0))
			c.need=q.get("nd",{}).duplicate()
			c.all=q.get("na",{}).duplicate()
			c.up=q.get("nu",false)
			c.comf=float(q.get("cm",0.0))
			c.blds=Array(q.get("bl",[])).map(func(x): return str(x))
			c.reform(int(q.get("fm",0)))
		apply_city(c)
	for c in cities:
		nid=max(nid,c.id+1)
	for l in d.get("rs",d.links):
		var a=city(int(l[0]))
		var b=city(int(l[1]))
		if a and b:
			add_link(a,b)
			var L=links[-1]
			rd2.info(L)
			if l.size()>2:
				L.lv=int(l[2])
				L.hp=l[3]
				L.x=l[4]
				rd2.look(L)
	for q in d.s:
		var s=add_ship(q.c,int(q.s),V.call(q.p),q.get("hu",false))
		s.home=V.call(q.h)
		s.hp=q.hp
		s.sh=q.sh
		s.group=int(q.g)
		s.title=q.t
		s.rotation=V.call(q.r)
		s.load=q.get("ld",0.0)
		s.lk=q.get("lk","ore")
		vet(s,q)
		if q.get("od","")=="repair" and int(q.s)==0:
			send_repair(s)
	for q in d.sig:
		q=q.duplicate()
		q.pos=V.call(q.pos)
		q.v=int(q.v)
		if str(q.get("vt",""))!="":
			q.vault=true
			q.vault_t=q.vt
		if not q.spawned:
			q.erase("spawned")
		add_signal(q)
	for q in d.get("po",[]):
		make_portal(int(q[0]),V.call(q[1]))
	if portals.is_empty():
		add_portals(-.82)
	for q in d.get("dep",[]):
		make_dep(q[0],V.call(q[1]),q[2],q[3])
	sv.unsnap(d.get("wr",[]))
	rx.build(cur,d.get("rk",{}))
	gt.place()
	if not d.has("dep"):
		var r=RandomNumberGenerator.new()
		r.seed=5
		add_deposits(r)
var saving=-1
func saved():
	# wait for a save that's still being written
	if saving>=0:
		WorkerThreadPool.wait_for_task_completion(saving)
	saving=-1
func save(quietly=false):
	# quietly: the autosave. everything is copied here and now, and the slow part, turning it into words on the disk, is done to one side
	if not started:
		return
	saved()
	var o_=cur
	for i in wd.live():
		wd.enter(i)
		areas[i].s=snap(ships)
	for i in wd.Z:
		areas[i].s=wd.Z[i].s
	wd.enter(o_)
	var d={known=known_nem,nem=nem,cur=view}
	d.merge({v=9,zz=wd.dump(),went=wd.went,gs=Data.gseed,founder=founder,debt=debt,pace=pace,free=free,areas=areas,unlocked=unlocked,gsd=gal_said,hired=hired,ng=ng,routes=routes,gd=gd.dump(),sg=sg.dump(),bj=bj.dump(),nb=nb.dump(),vy=vy.dump(),trd=tr.dump(),fnt=fn.dump(),ind=ind.dump(),big=5 if Data.far else 4 if Data.wide else 3 if Data.war else 2 if Data.open_end else int(Data.big),war=wr.dump(),adm=ad.dump(),peo=pe.dump(),std=sd.dump(),rcl=hs.dump(),cwy=cw.dump(),ngt=nt.dump(),frt=fr.dump(),plo=plo.dump(),asm=asm.dump(),evt=ev_t,evl=ev_last,T=T,res=res,db=dep_back.map(func(q): return [q.k,v3(q.p),q.m,q.t,q.a]),tech=tech,crew=crew,nid=nid,rp=rp_target,won=won,st=stats_,price=price,eco=eco.dump(),rv=rv.dump(),rl=rl.dump(),fl=fl.dump(),sig_=st.found,sal_=st.allies,gt=gt.dump(),hg=hg.dump(),sv=sv.dump(),diff=diff,yd=yd.dump(),jb=jb.dump(),gr=gr.dump(),bd=bd.dump(),journal=journal.slice(0,40)})
	d.f=factions.map(func(f): return {rel=f.rel,pact=f.pact,ally=f.ally,cities=f.cities,join=f.get("join",false),aid=f.get("aid",0.0)})
	if quietly:
		var cp=d.duplicate(true)
		saving=WorkerThreadPool.add_task(func(): write_save(cp),false)
	else:
		write_save(d)
	for a in areas:
		a.s=null
func write_save(d):
	var f=FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
	if f==null:
		return
	f.store_string(JSON.stringify(d))
	f.close()
	if FileAccess.file_exists(SAVE):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE),ProjectSettings.globalize_path(SAVE+".bak"))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE+".tmp"),ProjectSettings.globalize_path(SAVE))
var leaving=false
var map_=5
func _notification(w):
	if w==NOTIFICATION_WM_CLOSE_REQUEST:
		leave()
func leave():
	# every way out comes through here: the menu, the window's own cross, the end of a test.
	# Godot 4.4 can hang for ever if it shuts down with shaders still queued to build. So: save, stop drawing, let that queue run dry, then go
	if leaving:
		return
	leaving=true
	save()
	for q in laying:
		WorkerThreadPool.wait_for_task_completion(q.id)
	laying=[]
	sld.clear()
	speed=0.0
	AudioServer.set_bus_mute(0,true)
	hud.closing()
	get_viewport().disable_3d=true
	var t0=Time.get_ticks_msec()
	for i in 2:
		var id=WorkerThreadPool.add_task(func(): pass,false)
		while not WorkerThreadPool.is_task_completed(id):
			if Time.get_ticks_msec()-t0>20000:
				OS.kill(OS.get_process_id())
			await get_tree().process_frame
		WorkerThreadPool.wait_for_task_completion(id)
	get_tree().quit()
func old_save(d):
	# games from before version 6 had strongholds and crowds of ships. keep the cities, the land and the best of the fleet
	var berths=[8]
	for a in areas:
		a.won=a.won or a.seen
		a.cap=float(a.cap)*.1
		a.used=0
		a.pow=float(a.pow)*.3
		a.lost=0.0
		if a.s!=null:
			thin(a.s,berths)
	thin(d,berths)
	rv.reset()
	gt.reset()
	var n=0
	for e in Gates.edges():
		if areas[e[0]].won and areas[e[1]].won:
			gt.st[Gates.key(e[0],e[1])]={dead=true,by=0}
			n+=1
	rv.P=clampf(float(d.T)/60.0*.55,0.0,150.0)
	rv.stage=3 if rv.P>30 else 1 if rv.P>7 else 0
	if areas[13].won:
		rv.held={}
		rv.over="fallen"
	elif d.won:
		d.won=false
	tech.erase("logistics")
	var m=2
	for k in ["array2","array3","array4"]:
		if tech.has(k):
			tech["mark%d"%m]=true
			m+=1
func thin(d,berths):
	var gone_={}
	for c in d.c:
		if int(c.o)==1:
			gone_[int(c.i)]=1
	d.c=d.c.filter(func(c): return int(c.o)!=1)
	d.links=d.links.filter(func(l): return not gone_.has(int(l[0])) and not gone_.has(int(l[1])))
	var keep=[]
	d.s.sort_custom(func(a,b): return Data.LEN.get(a.c,0)+float(a.get("xp",0.0))>Data.LEN.get(b.c,0)+float(b.get("xp",0.0)))
	for q in d.s:
		if int(q.s)==1 or q.get("hu",false) or q.c=="fighter":
			continue
		if int(q.s)==0 and not q.c in Data.CIV and q.c!="scout":
			var cp=Data.SHIP[q.c].cap
			if berths[0]<cp:
				for k in Data.SHIP[q.c].cost:
					res[k]=res.get(k,0.0)+Data.SHIP[q.c].cost[k]*.5
				continue
			berths[0]-=cp
		keep.append(q)
	d.s=keep
const WAR_START="res://saves/war.dat"
func start_war():
	# straight into the third galaxy, with an empire somebody has already built. made by the test "mkwar" from a played campaign
	var z=FileAccess.get_file_as_bytes(WAR_START)
	if z.is_empty():
		return
	var f=FileAccess.open("user://war_start.json",FileAccess.WRITE)
	var raw_=z.decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP)
	f.store_buffer(raw_)
	f.close()
	if raw_.is_empty():
		return notify("That start could not be read.","ff9a7a")
	keep_prev()
	load_game("user://war_start.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://war_start.json"))
	focus(seat(),205.0)
	cd=cd_g
	cp_g=.42
	hud.big(Data.GAL[2].name)
	notify("Thirty places, and a lord over every region. Your fleets are waiting: open Fleet and give them their orders.","f2c46d")
func load_game(path=SAVE):
	saved()
	var d=JSON.parse_string(FileAccess.get_file_as_string(path))
	if d==null:
		d=JSON.parse_string(FileAccess.get_file_as_string(SAVE+".bak"))
	if d==null:
		return notify("That save could not be read.","ff9a7a")
	Data.make(int(d.get("gs",-1)),d.get("big",false))
	cosmos.galaxies()
	clear()
	known_nem=d.known
	nem=d.nem
	T=d.T
	tech=d.tech
	crew=d.crew
	for k in crew:
		crew[k]=1 if crew[k] is bool else int(crew[k])
	founder=d.get("founder",{})
	debt=d.get("debt",0.0)
	pace=d.get("pace",1.0)
	unlocked=3
	ev_t=d.get("evt",60.0)
	ev_last=d.get("evl",[])
	gal_said=d.get("gsd",{})
	hired=int(d.get("hired",0))
	ng=int(d.get("ng",0))
	gd.undump(d.get("gd",{}))
	routes={}
	for k_ in d.get("routes",{}):
		routes[int(k_)]=d.routes[k_]
	rp_target=d.rp
	won=d.won
	stats_=d.st
	price=d.price
	journal=d.journal
	for k in d.res:
		res[k]=d.res[k]
	dep_back=d.get("db",[]).map(func(q): return {k=q[0],p=Vector3(q[1][0],q[1][1],q[1][2]),m=q[2],t=q[3],a=int(q[4])})
	free=d.get("free",false)
	var v_=int(d.get("cur",0))
	var as_=d.get("areas",[])
	for i in min(as_.size(),areas.size()):
		areas[i]=as_[i]
		for k in ["used","n"]:
			areas[i][k]=int(areas[i][k])
	if d.get("v",3)<7:
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path("user://terrashell_before_v7.json"))
		if d.get("v",3)<6:
			old_save(d)
	if d.get("v",3)<7:
		one_world(d,v_)
	eco.undump(d.get("eco",{}))
	diff=int(d.get("diff",1))
	gt.undump(d.get("gt",{}))
	rv.undump(d.get("rv",{}))
	hg.undump(d.get("hg",{}))
	sv.undump(d.get("sv",{}))
	yd.undump(d.get("yd",{}))
	jb.undump(d.get("jb",{}))
	gr.undump(d.get("gr",{}))
	rl.undump(d.get("rl",{}))
	fl.undump(d.get("fl",{}))
	st.found=d.get("sig_",{})
	st.allies=d.get("sal_",{})
	st.clear()
	bd.undump(d.get("bd",{}))
	wake_all(d.get("zz",{}),v_)
	for k_ in d.get("went",{}):
		wd.went[int(k_)]=float(d.went[k_])
	gr.recount()
	wd.apply_all()
	nid=max(nid,int(d.nid))
	for i in 2:
		factions[i].merge(d.f[i],true)
		factions[i].cities=factions[i].cities.map(func(x): return int(x))
	bj.undump(d.get("bj",{}))
	nb.undump(d.get("nb",[]))
	vy.undump(d.get("vy",{}))
	tr.undump(d.get("trd",{}))
	fn.undump(d.get("fnt",{}))
	ind.undump(d.get("ind",{}))
	wr.undump(d.get("war",{}))
	ad.undump(d.get("adm",{}))
	pe.undump(d.get("peo",{}))
	sd.undump(d.get("std",{}))
	hs.undump(d.get("rcl",{}))
	cw.undump(d.get("cwy",{}))
	nt.undump(d.get("ngt",{}))
	fr.undump(d.get("frt",{}))
	plo.undump(d.get("plo",{}))
	asm.undump(d.get("asm",{}))
	sg.undump(d.get("sg",{}))
	gr.recount()
	wd.apply_all()
	rebonus()
	rl.deco()
	started=true
	wd.look(v_ if wd.has(v_) else 0)
	wd.slow(.01)
	sel_city=seat()
	focus(sel_city,60)
func wake_all(zz={},v_=0):
	# the places that were awake come back at once. the ones asleep stay asleep, whatever size the empire is
	for i in areas.size():
		var a=areas[i]
		if a.get("s")==null:
			continue
		if zz.has(str(i)) and i!=0 and i!=v_:
			var z=zz[str(i)]
			wd.lay(i,{s=a.s,t=float(z.t),party=float(z.party),nest=float(z.nest),sig=float(z.sig),dug=z.dug})
			a.s=null
			continue
		if not wd.has(i):
			wd.make(i)
		wd.enter(i)
		unsnap(a.s)
		a.s=null
		a.seen=true
		nid=max(nid,1)
	wd.enter(0)
	wd.store()
	for i in rv.posts:
		if wd.W.has(i):
			rv.post_in(i)
func one_world(d,v):
	# before version 7 one area was open and the rest were put away. now they all open together
	for a in areas:
		a.lost=0.0
		a.fed=true
		a.sup=d.T+600.0
	areas[0].sup=1e12
	areas[v].s={known=d.known,nem=d.nem,cur=v,c=d.c,links=d.links,s=d.s,sig=d.sig,wr=d.get("wr",[]),po=d.get("po",[]),rs=d.get("rs",d.links)}
	if d.has("dep"):
		areas[v].s.dep=d.dep
	var big_=[]
	for i in areas.size():
		if areas[i].s!=null:
			for q in areas[i].s.s:
				if int(q.s)==0 and q.t=="Wayfarer":
					big_.append([i,q])
	for k in range(1,big_.size()):
		areas[big_[k][0]].s.s.erase(big_[k][1])

# ------------------------------------------------------------ founder and crew
func fm(k):
	return founder.get("mods",{}).get(k,1.0)
func fm0(k):
	return founder.get("mods",{}).get(k,0.0)
func cf(k,base):
	return base*crew[k] if crew.has(k) else 0.0
func start_with(f):
	for k in f.get("gift",{}):
		var v=f.gift[k]
		if k=="rel":
			for q in factions:
				q.rel+=v
		elif k=="debt":
			debt=v
		elif k=="wanted":
			party=150.0
		elif res.has(k):
			res[k]+=v
	if f.has("contact"):
		crew[f.contact]=1
# ------------------------------------------------------------ the outer levels: expeditions
func rebonus():
	bon={}
	flat=0.0
	rl.recount()
func power(side):
	var t=0.0
	for s in ships:
		if s.side==side and not s.cls in Data.CIV:
			t+=s.maxhp+s.maxsh
	if side==0:
		for i in areas.size():
			if i!=cur:
				t+=float(areas[i].pow)
	return t
func outer(dt):
	rl.tick(dt)
	goals_tick()
	old_tick(dt)
	routes_tick(dt)
func tech_cost(k):
	var t=Data.TECH[k]
	var f=1.0
	if t.has("theme") and t.theme!="raiders" and t.theme!="dominion":
		for G in Data.GAL:
			if G.theme==t.theme:
				f=[1.0,1.8,3.0,4.5,1.0][G.i]
	if t.has("theme"):
		for G in Data.GAL:
			if G.theme==t.theme and goal_done(G.i,"sig"):
				f*=.75
	return int(t.cost*pace*f)
func why_locked(k):
	var t=Data.TECH[k]
	if t.has("need") and not tech.has(t.need):
		return "Needs "+Data.TECH[t.need].name
	if t.has("theme") and not theme_known(t.theme):
		return "Something to learn from %s, once you reach them."%Data.THEMES[t.theme].who.to_lower()
	if t.has("won") and not won:
		return "Opens once the Throne is yours"
	if t.has("lords"):
		# learned from the captains and lords you've beaten. on maps with none, from how far you've got
		if not Data.war:
			if gals_reached()<2+int(t.lords)/4:
				return "Opens later"
		elif wr.downs.size()<int(t.lords):
			return "Opens when %s"%("a captain falls" if int(t.lords)==1 else "%d captains and lords have fallen, and %d %s"%[t.lords,wr.downs.size(),"has" if wr.downs.size()==1 else "have"])
	if t.has("reach") and gals_reached()<=int(t.reach):
		return "Opens when you reach the %s galaxy"%["","second","third","fourth","fifth"][int(t.reach)]
	if t.has("when"):
		var have=total_bubbles()
		if have<t.when[1]:
			return "Needs %d bubbles, you have %d"%[t.when[1],have]
	return ""
# ------------------------------------------------------------ galaxies
func gal_known(k):
	return k==0 or Data.GAL[k].areas.any(func(a): return a<areas.size() and (areas[a].seen or areas[a].won or wd.has(a)))
func gals_reached():
	var n=0
	for k in 5:
		if gal_known(k):
			n+=1
	return n
func theme_known(th):
	for k in 5:
		if Data.GAL[k].theme==th and gal_known(k):
			return true
	return false
func safe(i):
	return areas[i].won or pe.holds(i)>0
func gal_held(k):
	return Data.GAL[k].areas.filter(func(a): return a<areas.size() and safe(a)).size()
func gal_done(k):
	return gal_held(k)>=Data.GAL[k].areas.size()
func gal_state(k):
	# the road out of galaxy k: 0 shut, 1 its guardian is awake, 2 open
	var e=Data.GAL[k].exit
	if e==null:
		return 0
	if gt.opened(e[0],e[1]):
		return 2
	return 1 if gal_done(k) else 0
func exit_ready(a,b):
	if Data.big and (a==13 or b==13):
		return throne_ready()
	return gal_done(mini(Data.gal_of(a),Data.gal_of(b))) if Data.is_exit(a,b) else wr.gate_ready(a,b)
func throne_ready():
	# it won't trouble to look up until everything this side of it is yours. what can only be reached through it doesn't count, or it would never wake
	return this_side().all(func(i): return safe(i))
func this_side():
	var G=Data.GAL[Data.gal_of(13)].areas
	var o=[G[0]]
	var n=0
	while n<o.size():
		var c=o[n]
		n+=1
		for e in Gates.edges():
			if not c in e:
				continue
			var x=e[1] if e[0]==c else e[0]
			if x!=13 and x in G and not x in o:
				o.append(x)
	return o
func gal_check():
	if Data.big and not gal_said.has("throne") and throne_ready() and gal_known(4) and not areas[13].won:
		gal_said["throne"]=1
		hud.big("Only the Throne is left")
		play("victory")
		notify("Everything in %s is yours but the Throne itself, and it knows. What keeps its gate is awake."%Data.GAL[4].name,"f2c46d")
		var ot=cur
		for i in wd.all():
			if i==13 or not (13 in Data.AREAS[i].to or i in Data.AREAS[13].to):
				continue
			wd.enter(i)
			gt.place()
		wd.enter(ot)
	# a galaxy whose places are all yours wakes the thing at its door
	for k in 5:
		if gal_said.has(str(k)) or not gal_done(k) or Data.GAL[k].exit==null:
			continue
		gal_said[str(k)]=1
		var e=Data.GAL[k].exit
		var G=Data.GAL[k]
		var nx=Data.GAL[k+1]
		hud.big("%s is yours"%G.name)
		play("victory")
		notify("Every place in %s is yours. %s wakes at the gate to %s. Beat it, and %s is open to you."%[G.name,Gates.INFO[Gates.kind(e[0],e[1])][0],Data.AREAS[e[1]].name,nx.name],"f2c46d")
		if wd.has(e[0]):
			var o=cur
			wd.enter(e[0])
			gt.place()
			wd.enter(o)
# ---- what each galaxy asks of you, and pays for
func gal_goals(k):
	var G=Data.GAL[k]
	var S=SIG.get(G.theme)
	var P=Data.PAY[G.t]
	var gun=goal_done(k,"gun")
	if not gun:
		wd.store()
		for i in G.areas:
			if not gun and i<areas.size() and areas[i].won:
				gun=(wd.W[i].cities if wd.W.has(i) else wd.Z[i].c if wd.Z.has(i) else []).any(func(c): return c.owner_id==0 and bl.guns(c).size()>0)
	return [
		{id="hold",t="Settle every place in %s"%G.name,n=gal_held(k),of=G.areas.size(),r="wakes the guardian at the way out"},
		{id="planets",t="Claim two of its planets",n=rl.owned_in(k),of=2,r="+%d credits"%int(1500*P),fx={cr=int(1500*P)}},
		{id="nests",t="Clear two raider nests here",n=int(stats_.get("nests_g%d"%k,0)),of=2,r="+%d research"%int(260*P),fx={rp=int(260*P)}},
		{id="sig",t="Destroy three %ss"%(S.n.to_lower() if S else "raider captain"),n=int(stats_.get("sig_g%d"%k,0)),of=3,r="their research costs a quarter less"},
		{id="gun",t="Put a turret in one of its cities",n=int(gun),of=1,r="a crew signs on for nothing: one more berth"}]
var goal_k=0
func goals_tick():
	# one galaxy at a time, in turn
	goal_k=(goal_k+1)%5
	for k in [goal_k]:
		if not gal_known(k):
			continue
		for q in gal_goals(k):
			var key_="goal_%d_%s"%[k,q.id]
			if q.id=="hold" or gal_said.has(key_) or q.n<q.of:
				continue
			gal_said[key_]=1
			for r in q.get("fx",{}):
				res[r]=res.get(r,0.0)+q.fx[r]
			if q.id=="gun":
				hired+=1
			notify("%s: %s. Done: %s."%[Data.GAL[k].name,q.t,q.r],"f2c46d")
			play("good")
func goal_done(k,id):
	return gal_said.has("goal_%d_%s"%[k,id])
# ---- the galaxies behind you don't sit still
var res_t=1500.0
# trade routes: a finished galaxy can send home what it's good at, until raiders cut the route
const ROUTE={raiders=["metal",3.0],undead=["hull",.6],machines=["circuits",.5],swarm=["food",3.0],shard=["crystal",1.0],abyss=["energy",3.0],dominion=["cr",12.0]}
func route_pay(k):
	var q=ROUTE.get(Data.GAL[k].theme,["cr",8.0])
	return [q[0],q[1]*Data.PAY[Data.GAL[k].t]]
func route_cost(k):
	return {cr=int(6000*Data.COST[Data.GAL[k].t]*pace),hull=int(60*Data.COST[Data.GAL[k].t]*pace)}
func route_why(k):
	if routes.has(k):
		return "The route is already open."
	if not gal_done(k):
		return "Hold every place in %s first."%Data.GAL[k].name
	return ""
func route_open(k):
	if route_why(k)!="" or not can(route_cost(k)):
		return
	pay(route_cost(k))
	routes[k]={cut=0.0}
	var rr=route_pay(k)
	play("trade")
	notify("A trade route opens from %s: %s %.1f a second, as long as nobody cuts it."%[Data.GAL[k].name,Data.RNAME[rr[0]].to_lower(),rr[1]],"f2c46d")
func routes_tick(dt):
	for k in routes:
		if float(routes[k].cut)<=0.0:
			continue
		routes[k].cut=float(routes[k].cut)-dt
		# clear the raid yourself and it opens straight away
		if Data.gal_of(cur)==k and cur==view and not ships.any(func(s): return s.side==2 and s.hp>0):
			routes[k].cut=0.0
		if float(routes[k].cut)<=0.0:
			routes[k].cut=0.0
			quiet("The trade route from %s is running again."%Data.GAL[k].name,"8fd07a",true)
func old_tick(dt):
	var far=0
	for k in 5:
		if gal_known(k):
			far=k
	res_t-=dt
	if res_t>0.0 or far<1:
		return
	res_t=randf_range(900,1500)*lerpf(1.0,pace,.5)
	var old=[]
	for k in far:
		if gal_done(k):
			for a in Data.GAL[k].areas:
				if wd.has(a) and wd.hub(a)!=null and a!=view:
					old.append(a)
	if old.is_empty():
		return
	var a=old.pick_random()
	var o=cur
	wd.enter(a)
	var m=mine().filter(func(c): return c.hp>0)
	if m.is_empty():
		wd.enter(o)
		return
	var tg=m.pick_random()
	var from=tg.position+Vector3(randf_range(-1,1),.1,randf_range(-1,1)).normalized()*200.0
	for i in 3+tier_():
		var cl=band(i)
		var q=add_ship(cl,2,from+Vector3(randf_range(-9,9),randf_range(-3,3),randf_range(-9,9)))
		q.home=from
		q.order="raid"
		q.guard=tg
		q.fl=T+90.0
		q.goal=tg.position
		raider(q)
	spawn_sig(from,tg)
	var gk_=Data.gal_of(a)
	if routes.has(gk_):
		routes[gk_].cut=360.0
		notify("Raiders have cut the trade route from %s. Clear them out, or it reopens in six minutes."%Data.GAL[gk_].name,"ffb08a")
	if randf()<.5:
		# and sometimes something worth going back for turns up
		var p=Vector3(randf_range(-1,1),randf_range(-.2,.2),randf_range(-1,1)).normalized()*randf_range(140,220)*Data.SP
		add_signal({type="cache",pos=p,seen=true,done=false,sub="research",v=2,nm="The %s vault"%Data.THEMES[theme_here()].who.trim_prefix("The ").to_lower(),vault=true,vault_t=theme_here()})
		stats_.vaults=stats_.get("vaults",0)+1
		quiet("A vault has been found in %s. Send a ship to open it."%Data.AREAS[a].name,"9fd8ff",true)
	wd.enter(o)
	notify("%s are back in %s, going for %s. Send help, or it will go dark."%[Data.THEMES[Data.GAL[Data.gal_of(a)].theme].who,Data.AREAS[a].name,tg.title],"ff7a5c")
	play("alert")
	alert_at(tg.position)
func gal_won(k):
	# through the door: the next galaxy, its enemy and everything it can teach
	if k+1>=5:
		return
	var nx=Data.GAL[k+1]
	var T_=Data.THEMES[nx.theme]
	hud.big(nx.name)
	play("victory")
	notify("The way into %s is open. %s %s Their turrets, upgrades and research are waiting under Research."%[nx.name,T_.who+" live there.",T_.quirk],"c9b8ff")
	gr.changed()
func reveal(t):
	unlocked=max(unlocked,t)
	if pilot:
		leave_pilot()
	hud.show_panel("")
	follow=null
	cd_g=view_d(t)
	cinematic=9.0
	cp_g=.62
	hud.big(Cosmos.NAMES[t])
func view_d(t):
	return Cosmos.VIEW[t]*(1.1 if t==3 else 1.0)
func jump(t):
	if t>unlocked:
		return
	cinematic=4.0
	if t==0:
		focus(sel_city if sel_city and is_instance_valid(sel_city) and sel_city.owner_id==0 else seat())
	else:
		follow=null
		cd_g=view_d(t)
func zoom_out():
	if not trip_free():
		wd.trip={}
	cinematic=0
	var lim=1.05e7
	var n=cd_g*(1.18 if cd_g<1200 else 1.36)
	cd_g=min(lim,n)
var said_lock=0.0
func pick_place(mp):
	# an area of yours under the cursor, at any zoom
	var t=cosmos.tier(cd)
	var best=-1
	var bd=34.0
	for i in (range(Data.AREAS.size()) if cd>9500 else wd.all()):
		if i==view:
			continue
		var w=cosmos.spot_of(i,t) if cd>9500 else (wd.off(i)-wd.off(view) if cd>700 and wd.near(i,view) else null)
		if w==null or cam.is_position_behind(w):
			continue
		var d=cam.unproject_position(w).distance_to(mp)
		if d<bd:
			bd=d
			best=i
	return best
func pick_site(mp):
	var t=cosmos.tier(cd)
	var best=null
	var bd=34.0
	var pl=pick_place(mp)
	if pl>=0:
		sel_site=null
		hud.sel_area=pl
		hud.show_panel("paths")
		play("click")
		return
	hud.sel_x=""
	sel_gal=-1
	if t==2:
		for s in rl.nodes(Data.gal_of(view)):
			var w=cosmos.world(1,s.p)
			if cam.is_position_behind(w):
				continue
			var d=cam.unproject_position(w).distance_to(mp)-cam.unproject_position(w+cam.global_basis.x*s.r*40.0*cosmos.P/cd).distance_to(cam.unproject_position(w))
			if d<bd:
				bd=d
				best=s
		if best==null:
			var sw=cosmos.world(1,Vector3.ZERO)
			if not cam.is_position_behind(sw) and cam.unproject_position(sw).distance_to(mp)<90:
				hud.sel_x="sun"
			if rl.comet!=null:
				var cw=cosmos.world(1,rl.comet_p())
				if not cam.is_position_behind(cw) and cam.unproject_position(cw).distance_to(mp)<46:
					hud.sel_x="comet"
	if t==3:
		var bdd=90.0
		for k in 5:
			var w=cosmos.gal_centre(k)
			if not cam.is_position_behind(w):
				var dd=cam.unproject_position(w).distance_to(mp)
				if dd<bdd:
					bdd=dd
					sel_gal=k
		if sel_gal>=0:
			hud.sel_x="gal"
	sel_site=best
	hud.show_panel("site")
	play("click")
# ------------------------------------------------------------ events and street life
func scaled(e):
	var o=e.duplicate(true)
	var k=(1.0+.03*max(0,total_bubbles()-6))*pow(cost_k(),.7)
	for q in o.o:
		for part in ["c","fx","bad"]:
			if q.has(part):
				for r in q[part]:
					if res.has(r):
						q[part][r]=int(q[part][r]*k) if absf(q[part][r]*k)<100 else int(snappedf(q[part][r]*k,10.0))
	return o
func event_tick(dt):
	boosts=boosts.filter(func(b): b[1]-=dt; return b[1]>0)
	bd.tick(dt)
	ev_t-=dt
	if ev_t>0:
		return
	ev_t=randf_range(170,280)
	if bd.items.filter(func(q): return q.k=="event").size()>=3:
		return
	# the second half of something you started comes first
	var lt=stats_.get("later",[])
	for q in lt:
		if T<float(q[1]) or bd.has(q[0]):
			continue
		var e2=People.EVENTS.filter(func(e): return e.id==q[0])
		var c2=wd.city(int(q[2]))
		lt.erase(q)
		if e2.is_empty():
			return
		if c2==null or c2.dead:
			c2=seat()
		bd.add("event",scaled(e2[0]),c2,700.0)
		quiet("%s, at %s."%[fill(e2[0].h,c2),c2.title],"f2c46d",true)
		return
	var opts=[]
	for e in People.EVENTS:
		if e.has("wait") or e.id in ev_last or bd.has(e.id) or e.get("tier",0)>unlocked or (e.has("area") and not cur in e.area) or (e.has("hush") and gt.beaten()==0):
			continue
		var cs=mine().filter(func(c): return not c.dead and (e.at.is_empty() or c.kind in e.at) and (not e.has("bld") or e.bld in c.blds))
		if cs.is_empty():
			continue
		for w in (4 if e.has("area") else 3 if e.has("bld") else 2 if e.has("hush") else 1):
			opts.append([e,cs.pick_random()])
	if opts.is_empty():
		ev_last=[]
		return
	var q=opts.pick_random()
	ev_last.append(q[0].id)
	if ev_last.size()>14:
		ev_last.pop_front()
	bd.add("event",scaled(q[0]),q[1],540.0)
	quiet("%s, at %s."%[fill(q[0].h,q[1]),q[1].title],"f2c46d",true)
func fill(t,c):
	return t.replace("{city}",c.title if c.title!=Data.CITY[c.kind].name else "the "+c.title).replace("{gov}",c.gov.n).replace("{founder}",founder.get("name","Elias Vale").split(" ")[0])
func choose(i):
	var o=ev.e.o[i]
	var c=ev.c
	if o.has("c") and not can(o.c):
		return notify("Not enough resources.","ff9a7a")
	if o.has("c"):
		pay(o.c)
	var good=not o.has("p") or randf()<o.p
	var fx=o.fx if good else o.bad
	var txt=fill(o.r if good else o.rb,c)
	var gains=[]
	for k in fx:
		var v=fx[k]
		match k:
			"ending":
				eco.ending=v
				gains.append(Econ.ENDS[v][1])
				for s in ships:
					apply_ship(s)
			"vrel":
				rv.rel=clampf(rv.rel+v,-100,100)
				gains.append("the Dominion like you %s"%("more" if v>0 else "less"))
			"srel":
				sv.rel+=v
			"sgo":
				sv.shoo()
			"shire":
				var got=sv.hire()
				if got:
					for q in got:
						if got[q]>0:
							gains.append("%s +%d"%[Data.RNAME[q].to_lower(),got[q]])
			"part":
				for q in int(v):
					hg.found(hg.roll(mini(6,hg.progress()+1),.4),"A gift")
			"hands":
				hg.hands+=v
				gains.append("%d people want to fly"%v)
			"join":
				crew[v]=1
				gr.xp[v]=0.0
				gr.perk[v]=[]
				gains.append(Data.CREW[v].name+" joins your crew")
				for s in ships:
					apply_ship(s)
			"tow":
				var sg=null
				for q in bd.items:
					if q.id==ev.get("id",-2):
						sg=q.get("sig")
				if sg:
					var h=add_ship(wreck_class(sg.v),0,sg.pos)
					h.hp=h.maxhp*.3
					h.sh=0.0
					send_repair(h)
					gains.append("a damaged %s, on its way to dock"%h.title.to_lower())
			"rebuild":
				var sg=null
				for q in bd.items:
					if q.id==ev.get("id",-2):
						sg=q.get("sig")
				if sg:
					var h=add_city("nemesis",sg.pos,0)
					h.extra=true
					h.dead=true
					h.hp=0.0
					h.light=.05
					h.title=sg.get("nm","Spire")
					h.fix=120.0
					var hh=mine().filter(func(q): return q.kind=="home" and q!=h)
					h.parent_i=hh[0].id
					add_link(hh[0],h)
					gains.append("ready in about two minutes")
			"mood":
				c.mood=clampf(c.mood+v,0,100)
				for q in mine():
					if q!=c:
						q.mood=clampf(q.mood+v*.25,0,100)
				gains.append("mood %+d"%v)
			"all":
				boosts.append([v[0],float(v[1])])
				gains.append("output %+d%% for %ds"%[round((v[0]-1)*100),v[1]])
			"rel":
				for f in factions:
					f.rel=clampf(f.rel+v,0,100)
				gains.append("relations %+d"%v)
			"raid":
				party+=v
				gains.append("next raid delayed" if v>0 else "next raid sooner")
			"reveal":
				var n=v
				for s in signals:
					if n>0 and not s.seen and not s.done:
						s.seen=true
						n-=1
				gains.append("%d new signals"%v)
			_:
				var w=v
				res[k]=max(0.0,res[k]+w)
				gains.append("%s %+d"%[Data.RNAME[k].to_lower(),w])
	if o.has("crew"):
		ev.crew=o.crew
		gr.gain(o.crew,22)
	if ev.has("id"):
		for q in bd.items:
			if q.id==ev.id and q.get("sig")!=null:
				var sg=q.sig
				sg.done=true
				if sg.node:
					sg.node.queue_free()
					sg.node=null
		bd.done(ev.id)
	if o.has("sight"):
		txt=st.choose(ev.e.sight,o.sight)
	if o.has("shop"):
		txt="They spread out a blanket."
	if o.has("then"):
		stats_.later=stats_.get("later",[])+[[o.then,T+randf_range(420,800),c.id]]
	if o.has("saga"):
		sg.choose(o.saga)
	if o.has("near"):
		nb.choose(o.near)
	if o.has("vey"):
		vy.choose(o.vey)
	if o.has("fest"):
		sg.hold(o.fest)
	ev.done=txt
	ev.g=", ".join(gains)
	say(fill(ev.e.h,c)+". "+txt)
	play("good" if good else "click")
	hud.show_event()
func close_event():
	var fin=ev!=null and ev.e.id=="throne"
	ev=null
	bd.open_id=-1
	hud.show_event()
	if fin:
		save()
		hud.epilogue()
func chatter(dt):
	for q in said:
		if q.get("d",0.0)>0.0:
			q.d-=dt
		else:
			q.l-=dt
	said=said.filter(func(q): return q.l>0 and is_instance_valid(q.n))
	say_t-=dt
	if say_t>0 or cd>64 or not started or pilot:
		return
	say_t=randf_range(1.6,3.4)
	var vs=get_viewport().get_visible_rect()
	var danger=alert_p!=null and T-alert_t<25 and alert_a==cur
	var night=fmod(T,1440.0)>1000.0
	var vis=func(n):
		return is_instance_valid(n) and not cam.is_position_behind(n.global_position) and vs.grow(-90).has_point(cam.unproject_position(n.global_position)) and not said.any(func(q): return q.n==n)
	for c in mine():
		if not c.near or c.dead:
			continue
		# anyone in view can speak: people walking about, and the crowds standing in the squares
		var ok=c.movers.filter(func(m): return m.who).map(func(m): return m.node)+c.statues.filter(func(n): return is_instance_valid(n) and n.has_meta("who"))
		ok=ok.filter(func(n): return vis.call(n))
		if ok.is_empty():
			continue
		var n0=ok.pick_random()
		# now and then two people standing together talk to each other
		if not danger and randf()<.35:
			var near_=ok.filter(func(n): return n!=n0 and n.global_position.distance_to(n0.global_position)<2.2*c.scale.x)
			if near_.size()>0:
				var pr=Talk.pair()
				said.append({n=n0,t=fill(pr[0],c),l=4.2})
				said.append({n=near_.pick_random(),t=fill(pr[1],c),l=4.2,d=1.9})
				say_t+=2.5
				return
		said.append({n=n0,t=fill(Talk.pick(c.kind,c.mood,danger,night),c),l=4.2})
		return

func RESLINE():
	var o=""
	for k in Data.RES:
		o+="%s %d(%+.1f) "%[k,res[k],rate.get(k,0.0)]
	return o

