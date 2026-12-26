extends Node
var g
var n=0
# pictures go to TS_OUT, old saves come from TS_SAVES; _tools/tests.sh sets both
func out_():
	return OS.get_environment("TS_OUT") if OS.has_environment("TS_OUT") else OS.get_temp_dir()
func saves_():
	return OS.get_environment("TS_SAVES") if OS.has_environment("TS_SAVES") else "res://_tools/saves/"
func shot(nm,fr=3):
	if DisplayServer.get_name()=="headless":
		return
	g.laid()
	for i in fr:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_().path_join("t_"+nm+".png"))
	print("shot ",nm," cities ",g.cities.size()," ships ",g.ships.size()," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
func run(sec,step=.1):
	for i in int(sec/step):
		g._process(step)
func film(sec):
	# a frame drawn for every step taken. run it with FPS=20 so that sparks and smoke, which go by the frame, keep time with the ships
	for i in int(sec/.05):
		g._process(.05)
		await get_tree().process_frame
func fast(sec):
	# the player's own fast forward, for marches and long fights
	var was=g.speed
	g.speed=3.0
	run(sec/3.0)
	g.speed=was
const RORDER=["mark2","market_halls","turret_battery","laboratories","capital","greenhouses","salvage_rights","militia","refineries","mark3","orbital_docks","reactor_cores","flagship"]
func auto_research():
	if g.rp_target!="":
		return
	for k in RORDER+Data.TECH.keys():
		if not g.tech.has(k) and g.why_locked(k)=="":
			g.rp_target=k
			return
func throne_(kind_,no2):
	var G4=Data.GAL[4].areas
	for k in 4:
		for i in Data.GAL[k].areas:
			g.areas[i].won=true
			g.areas[i].seen=true
			g.gal_said[str(k)]=1
	var side_=g.this_side()
	var door=side_.filter(func(i): return 13 in Data.AREAS[i].to or i in Data.AREAS[13].to)
	print("THRONE map ",kind_," last galaxy ",G4.size()," places, this side ",side_.size()," beyond it ",G4.filter(func(i): return i!=13 and not i in side_)," gate from ",door)
	if door.is_empty():
		no2.call("nothing leads to it")
	var last=side_.filter(func(i): return not i in door and g.pe.holds(i)<0)
	var hold_=last[-1] if last.size()>0 else door[-1]
	for i in side_:
		g.areas[i].won=true
		g.wd.open_area(i)
		if g.wd.hub(i)==null:
			g.wd.settle(i)
	g.areas[hold_].won=false
	g.gal_said.erase("throne")
	for i in door:
		g.wd.enter(i)
		g.gt.place()
		print("THRONE from ",Data.AREAS[i].name," with ",Data.AREAS[hold_].name," still theirs: ready ",g.exit_ready(i,13)," guardian there ",g.gt.for_gate(13)!=null," says '",g.why_sealed(13),"'")
		if g.exit_ready(i,13) or g.gt.for_gate(13)!=null:
			no2.call("awake too soon")
	g.areas[hold_].won=true
	g.gal_check()
	var beaten_=false
	for i in door:
		g.wd.enter(i)
		var b=g.gt.for_gate(13)
		print("THRONE from ",Data.AREAS[i].name," with everything held: ready ",g.exit_ready(i,13)," guardian ",Gates.INFO[b.kind][0] if b!=null else "MISSING"," strength ",g.gt.rec(i,13)," says '",g.why_sealed(13),"'")
		if b==null:
			no2.call("it never woke")
			continue
		if beaten_:
			continue
		g.wd.look(i)
		g.save()
		g.load_game()
		run(1.0)
		g.wd.look(i)
		b=g.gt.for_gate(13)
		if b==null:
			no2.call("it was gone after a save")
			continue
		g.gt.won(b,b.c)
		beaten_=true
		print("THRONE gate beaten: open ",g.gt.open(i,13)," place known ",g.wd.has(13)," barred ",g.ind.barred(i,13))
		if not g.gt.open(i,13) or not g.wd.has(13):
			no2.call("the way in never opened")
	if g.wd.has(13):
		if g.wd.hub(13)==null:
			g.wd.settle(13)
		g.rv.fallen()
		run(2.0)
		print("THRONE fallen: won ",g.won," over ",g.rv.over)
		if not g.won:
			no2.call("beating it doesn't win the game")
func breathe():
	# lets a frame go by without drawing it: what has been let go of is given back, and it costs nothing
	RenderingServer.render_loop_enabled=false
	await get_tree().process_frame
	RenderingServer.render_loop_enabled=true
func win_all():
	# straight to the end of the war: everything there is, settled
	for i in g.areas.size():
		if g.areas[i].won or i==13:
			continue
		if not g.wd.has(i):
			g.wd.open_area(i)
		var o_=g.cur
		g.wd.enter(i)
		for x in g.ships.duplicate():
			if x.has_meta("gar"):
				g.gone(x)
				g.ships.erase(x)
				x.queue_free()
		g.wd.store()
		g.wd.enter(o_)
		g.wd.settle(i,3)
	g.rv.fallen()
	g.ev=null
	print("%5.1f min  everything won: %d places, %d bubbles, strength %d"%[g.T/60,g.areas.filter(func(a): return a.won).size(),g.total_bubbles(),int(g.hud.strength(g.wd.fleet()))])
func fac_scene(id,at):
	var F=Realm.FAC[id]
	var n=Node3D.new()
	g.net.add_child(n)
	n.position=at
	# turned to face away from home's own planet, or it would be behind every one of them
	n.rotation.y=PI
	var r=RandomNumberGenerator.new()
	r.seed=hash(id)
	var sky_=id in ["skimmers","moon_yards","storm_watch","ring_mines","promenade","archive","dock","trade","harbour"]
	# the ground: a real curve of the planet it belongs to
	var ty=F.ty if F.ty>=0 else {dock=1,guns=2,trade=1}[id]
	var P=g.cosmos.planets.filter(func(q): return not q.home and q.ty==ty)[0]
	var R=150.0 if not sky_ else 95.0
	var sp=SphereMesh.new()
	sp.radius=R
	sp.height=R*2
	sp.radial_segments=160
	sp.rings=80
	var gm=P.m.duplicate()
	gm.set_shader_parameter("fade",1.0)
	gm.set_shader_parameter("lights",0.0)
	gm.set_shader_parameter("sun",Vector3(-.55,1.0,-.75).normalized())
	var gr=MeshInstance3D.new()
	gr.mesh=sp
	gr.material_override=gm
	gr.position=Vector3(0,-R-2.0,0) if not sky_ else Vector3(-34,-R*.92,-96)
	gr.rotation=Vector3(r.randf()*3,r.randf()*6,0)
	n.add_child(gr)
	var put=func(m,p,s,ry=0.0,glow=1.6,rx=0.0):
		var me=City.mesh(m)
		if me==null:
			return null
		var k=MeshInstance3D.new()
		k.mesh=me
		var mt=City.city_mat()
		mt.set_shader_parameter("tscale",.12)
		mt.set_shader_parameter("glow",glow)
		mt.set_shader_parameter("gain",1.15)
		City.skin(k,mt)
		k.scale=Vector3.ONE*s/maxf(.5,me.get_aabb().size.length())
		# standing on the ground, wherever that is by then
		var y=p.y
		if not sky_:
			y+=sqrt(maxf(0.0,R*R-p.x*p.x-p.z*p.z))-R-2.0
		k.position=Vector3(p.x,y,p.z)
		k.rotation=Vector3(rx,ry,0)
		n.add_child(k)
		return k
	var glowball=func(p,s,c):
		var m=ShaderMaterial.new()
		m.shader=load("res://shaders/sprite.gdshader")
		m.set_shader_parameter("col",Vector3(c.r,c.g,c.b))
		m.set_shader_parameter("core",.16)
		var q=QuadMesh.new()
		q.size=Vector2(2,2)
		var k=MeshInstance3D.new()
		k.mesh=q
		k.material_override=m
		k.scale=Vector3.ONE*s
		k.position=p
		n.add_child(k)
	var ship=func(c,p,ry):
		var s=g.add_ship(c,0,at+Vector3(-p.x,p.y,-p.z))
		s.set_meta("pose",1)
		s.rotation.y=ry+PI
		s.order="hold"
		s.visible=true
		return s
	var town=func(kind,p,s,lv=4):
		# a bubble city, standing on the ground
		var c=g.add_city(kind,at,0,lv)
		c.set_meta("pose",1)
		var k=s/maxf(1.0,c.radius()*2.0)
		c.scale*=k
		var y=sqrt(maxf(0.0,R*R-p.x*p.x-p.z*p.z))-R-2.0
		c.position=at+Vector3(-p.x,y+s*.24+p.y,-p.z)
		c.rotation.y=r.randf()*6
		c.near=false
		return c
	match id:
		"smelter":
			for q in [[0,2,24],[-24,-12,19],[23,-17,20],[-4,-38,16]]:
				town.call("foundry",Vector3(q[0],0,q[1]),q[2])
		"mirrors":
			for i in 11:
				for j in 8:
					put.call("o_panel_1",Vector3((i-5)*7.4+(j%2)*3.4,2.4,(j-5)*8.4),5.8,.5,.35,-.8)
		"deep_lab":
			town.call("research",Vector3(3,0,2),25)
			put.call("monolith_0",Vector3(-21,4,-14),18,0,2.6)
		"farms":
			for i in 5:
				for j in 4:
					town.call("farm",Vector3((i-2)*20.0+(j%2)*10.0,0,-j*20.0+6),19,2+j)
		"wild":
			for i in 9:
				put.call("jelly_%d"%(i%2),Vector3(-26+i*7.0,13+sin(i*1.7)*6,-i%4*13.0+4),r.randf_range(7,15),r.randf()*6,1.2)
		"harbour":
			put.call("y_exchange_0",Vector3(2,2,-6),30,.4)
			for q in [["hauler",-17,9,8,1.1],["freighter",18,3,10,-1.0],["bulk",12,14,-24,.8],["freighter",-22,-3,-12,2.2]]:
				ship.call(q[0],Vector3(q[1],q[2],q[3]),q[4])
		"quarry":
			town.call("mining",Vector3(-7,0,-1),25)
			for i in 11:
				put.call("dep_ore_0",Vector3(r.randf_range(-40,40),0,r.randf_range(-44,-10)),r.randf_range(6,13),r.randf()*6)
				ship.call("quarry",Vector3(16,7,6),-.6)
		"proving":
			town.call("military",Vector3(-13,0,-4),23)
			for i in 7:
				put.call("hulk_1",Vector3(12+r.randf_range(-6,26),1,-4-i*7),r.randf_range(9,15),r.randf()*6)
				ship.call("frigate",Vector3(12,13,6),-2.2)
		"old_city":
			for i in 13:
				var a=i*TAU/13
				put.call("monolith_0" if i%3 else "ruin_0",Vector3(cos(a)*(11+i%4*7),2.5,sin(a)*(11+i%4*7)-9),r.randf_range(8,17),r.randf()*6,2.4)
		"skimmers":
			for q in [[0,2,0,17,.5],[-17,8,-20,12,.7],[18,-4,-14,12,.3],[7,14,-42,11,.6]]:
				put.call("o_skim_0",Vector3(q[0],q[1],q[2]),q[3],q[4],2.0)
		"moon_yards":
			put.call("o_yard_0",Vector3(-2,3,0),27,.6,2.0)
			put.call("o_yard_0",Vector3(24,11,-42),20,1.4,2.0)
			for i in 7:
				put.call("rock%d_0"%(i%3),Vector3(-36+i*12,16+sin(i*2.0)*9,-52-i*3),r.randf_range(4,9),i)
				ship.call("cruiser",Vector3(4,-5,13),1.2)
		"storm_watch":
			put.call("o_ring_0",Vector3(0,4,0),30,.4,2.2)
			for i in 3:
				put.call("p_dish_0",Vector3(-11+i*11,12,3-i*4),8,i*.9)
		"ring_mines":
			for i in 90:
				var a=-.5+i*.034
				put.call("rock%d_0"%(i%3) if i%3 else "dep_crystal_0",Vector3(-70+i*1.7+r.randf_range(-2,2),4+sin(a)*6+r.randf_range(-1.6,1.6),-6-absf(i-45)*.5+r.randf_range(-6,6)),r.randf_range(1.4,5),r.randf()*6)
			put.call("o_skim_0",Vector3(-7,8,9),13,.6,2.0)
			put.call("o_skim_0",Vector3(17,3,2),10,1.0,2.0)
		"promenade":
			put.call("o_ring_0",Vector3(0,1,-4),36,.3,2.4)
			put.call("y_orchard_0",Vector3(0,4,-4),17,.4)
			for i in 12:
				var a=i*TAU/12
				put.call("p_lantern_0",Vector3(cos(a)*23,2,sin(a)*23-4),3,a)
		"archive":
			put.call("o_ring_0",Vector3(-3,2,-3),29,.9,2.0)
			put.call("monolith_0",Vector3(-3,5,-3),21,.2,2.8)
			put.call("monolith_0",Vector3(21,8,-30),17,.9,2.8)
		"ice_works":
			town.call("ice",Vector3(-3,0,1),25)
			for i in 8:
				put.call("berg_0",Vector3(r.randf_range(-42,42),0,-14-i*6),r.randf_range(10,20),r.randf()*6)
		"vaults":
			for i in 7:
				put.call("room_refinery_0" if false else "o_ring_0",Vector3(-24+i%4*16.0,1.5,-i/4*22.0),16,.3,2.4,PI*.5)
				put.call("monolith_0",Vector3(0,3,-13),15,0,2.8)
		"listening":
			for i in 9:
				for j in 8:
					put.call("p_dish_0",Vector3((i-4)*7.4+(j%2)*3.6,2.4,-j*8.2+12),7.4,.7+r.randf()*.1)
		"dock":
			put.call("o_yard_0",Vector3(-2,3,-3),33,.8,2.0)
			ship.call("flagship",Vector3(4,2,12),1.15)
			ship.call("tender",Vector3(-21,11,4),2.0)
		"guns":
			for q in [[0,4,22],[-25,-10,18],[24,-13,18],[3,-34,17]]:
				town.call("military",Vector3(q[0],0,q[1]),q[2])
		"trade":
			put.call("y_exchange_0",Vector3(0,3,-2),35,.5)
			for q in [["hauler",-21,-4,8,.9],["hauler",21,9,-6,-2.0],["freighter",13,-7,12,2.6]]:
				ship.call(q[0],Vector3(q[1],q[2],q[3]),q[4])
	var c_=Color(F.c[0],F.c[1],F.c[2])
	for q in [[Vector3(26,30,34),Color(1.0,.93,.82),4.6,110.0],[Vector3(-34,14,-26),c_,3.4,90.0],[Vector3(0,9,4),c_.lerp(Color.WHITE,.4),1.6,46.0]]:
		var l=OmniLight3D.new()
		l.position=q[0]
		l.light_color=q[1]
		l.light_energy=q[2]
		l.omni_range=q[3]
		n.add_child(l)
	return n
func auto_lines():
	# the test player's idea of running an economy: see what's short, put a spare city to it, and take it off again when there's plenty
	var I=g.ind
	var want_={}
	for k in Data.K:
		want_[k]=I.aim(k)
	for k in ["glass","parts","cloth","brandy","instr","engine"]:
		if k=="glass" and g.res.glass<60.0 and g.res.cr>160.0:
			g.eco.auto[k]=["buy",90.0]
		elif g.res.cr>3000.0 and g.res[k]<want_[k]*.6 and k!="engine":
			g.eco.auto[k]=["buy",want_[k]*.6]
		else:
			g.eco.auto.erase(k)
	# nobody sits and starves: what's nearly gone is bought, and somebody is set to making it
	for k in ["food","water","energy","ore","crystal"]:
		var lo=g.res[k]<I.room.get(k,400.0)*(.08 if g.res.cr<8000.0 else .2)
		if lo and g.res.cr>450.0:
			g.eco.auto[k]=["buy",I.room.get(k,400.0)*(.1 if g.res.cr<8000.0 else .25)]
		elif lo:
			g.eco.auto.erase(k)
		elif g.res[k]>I.room.get(k,400.0)*.24 and g.eco.auto.get(k,["",0])[0]=="buy":
			g.eco.auto.erase(k)
	# and what there's plenty of is sold
	for k in ["food","water","energy","ore","metal","crystal","glass"]:
		if g.res[k]>I.room.get(k,400.0)*.7 and not I.cx.values().any(func(q): return q.need.has(k)):
			g.eco.auto[k]=["sell",I.room.get(k,400.0)*.55]
		elif g.eco.auto.get(k,["",0])[0]=="sell" and g.res[k]<I.room.get(k,400.0)*.5:
			g.eco.auto.erase(k)
	I.arrange()
func play_assembly():
	# backs whatever most of them want already, now and then the other thing, and buys off a strike when it can
	var A=g.asm
	var n=A.law.size()
	var had=A.strike.size()
	if A.now!="" and A.back<0:
		var v=A.tally(A.now)
		A.side(0 if (v[0]>=v[1])==(randf()<.8) else 1)
		if g.res.brandy>4000.0:
			for k in 5:
				if A.votes(k,A.now)[1-A.back]>A.votes(k,A.now)[A.back]:
					A.promise(k)
	for k in A.strike.keys():
		A.sorry(k)
	A.tick(1.0)
	if A.law.size()!=n:
		print("%5.1f min  LAW %d settled, seats %d, feeling %s"%[g.T/60,A.law.size(),A.total(),str(A.P.map(func(p): return int(p)))])
	if A.strike.size()>had:
		print("%5.1f min  STRIKE %s"%[g.T/60,str(A.strike)])
func play_plots():
	# the stories of the middle galaxies, played by sums: the fleet goes to whoever it can beat, one at a time
	var P=g.plo
	var was=str(P.Q.keys().map(func(k): return [k,P.Q[k].a,P.Q[k].n]))
	P.tick(1.0)
	for h in P.V.duplicate():
		if not P.V.has(h):
			continue
		var q=P.Q[h.pl]
		if h.kd=="walk" and q.kind:
			if h.took>0 and h.t<=1.0 and randf()<.7:
				P.at_walk(h,int(h.to),true)
			continue
		if g.T<float(g.get_meta("busy",0.0)) or h.t>40.0 and h.took==0:
			continue
		var sf=g.hud.strength(g.wd.fleet())
		if sf<h.v*1.05 or randf()>.02:
			continue
		g.set_meta("busy",g.T+120.0+120.0*h.v/maxf(1.0,sf))
		var fq=clampf(.62*exp(-(sf/maxf(1.0,h.v)-1.1)*1.1),0.0,.6)
		for x in g.wd.fleet():
			if not x is Mem and is_instance_valid(x) and g.warship(x) and randf()<fq:
				var o=g.cur
				g.wd.enter(x.ar)
				g.gone(x)
				g.sel.erase(x)
				x.queue_free()
				g.wd.store()
				g.wd.enter(o)
		print("%5.1f min  PLOT beat %s %d with %d"%[g.T/60,h.nm,int(h.v),int(sf)])
		P.beaten(h,int(h.to))
	for k in P.Q.keys():
		var q=P.Q[k]
		if q.th=="raiders":
			# pays when he's well off, buys the strongest captain's debt, and gives the man a job half the time
			if q.a==1 and randf()<.01:
				for h in P.mine_(k,"toll"):
					if g.res.cr>P.pay_cost(h).cr*2.0:
						P.pay_off(h)
						break
			if q.a==2 and not q.has("who") and randf()<.02 and P.captains(k).size()>0:
				if g.can(P.debt_cost(k)):
					P.buy_debt(k,P.captains(k)[-1])
				elif q.t<200.0:
					P.read_out(k)
			if q.a==4 and randf()<.02:
				P.done(k,"toll_kept" if randf()<.5 else "toll_broken")
		if q.th=="chair":
			if q.a==1 and randf()<.002:
				for h in P.mine_(k,"run"):
					P.let_by(h)
					break
			if q.a==2 and randf()<.004 and P.captains(k).size()>0 and g.can(P.crown_cost(k)):
				P.crown(k,P.captains(k)[-1])
		if q.th=="guests":
			if q.has("pick") and randf()<.02:
				P.gu.choose(k,q.pick[0],["hands","eyes","heads"][q.n%3])
				print("%5.1f min  PLOT home %d of 4 for %s in %s"%[g.T/60,q.n+1,Guests.G[q.of].who,Data.AREAS[int(q.home.i)].name if q.has("home") else "?"])
			if q.a==2 and randf()<.02:
				P.gu.finish(k,"a" if randf()<.5 else "b")
		if q.th=="abyss" and q.a==1:
			for j in g.gals_reached():
				P.post(k,j)
		if q.th=="abyss" and q.a==2 and P.mine_(k,"beast").is_empty() and P.held(k).size()>0:
			P.bait(k,P.held(k)[0])
	var now_=str(P.Q.keys().map(func(k): return [k,P.Q[k].a,P.Q[k].n]))
	if now_!=was:
		print("%5.1f min  PLOT %s  in your places %s"%[g.T/60,str(P.Q.keys().map(func(k): return [k+1,P.Q[k].th,P.Q[k].a,P.Q[k].n])),str(P.V.map(func(h): return h.kd))])
func auto_ways():
	if g.hg.refit_why()=="" and g.can(g.hg.refit_cost()) and g.hg.refit_cost().hull<g.res.hull*.6:
		if g.hg.refit_all():
			print("%5.1f min  REFIT %d"%[g.T/60,g.hg.refit])
	# better supply lines where most people stand about, and a counting house wherever it pays for itself in a couple of hours
	var F=g.fr
	F.keep_by()
	if F.due>=0:
		if g.can(F.line_cost(F.due)):
			F.build_line(F.due)
			print("%5.1f min  LINES %s"%[g.T/60,F.L])
	for k in 5:
		if F.house_why(k)=="" and g.can(F.house_cost(k)) and F.house_cost(k).cr<F.gross[k]*F.share(k)*.13*7200.0:
			F.build_house(k)
			print("%5.1f min  HOUSES %s"%[g.T/60,F.H])
func books_line():
	# how many cities have nowhere to put what they make, and what the ships bring home each second
	var n=0
	var idle_=0
	var full_=0.0
	var pl=0
	for i in g.wd.all():
		var L=g.cities if i==g.cur else g.wd.W[i].cities if g.wd.W.has(i) else g.wd.Z[i].c if g.wd.Z.has(i) else []
		for c in L:
			if c.owner_id!=0 or c.kind=="home":
				continue
			n+=1
			if g.ind.idle(c,i):
				idle_+=1
		if i!=0:
			pl+=1
			full_+=float(g.tr.store(i).get("metal",0.0))/maxf(1.0,g.tr.most(i))
	var o=[]
	for k in Data.K:
		if g.tr.inn.get(k,0.0)>.05:
			o.append("%s %.1f"%[k,g.tr.inn[k]])
	var h=[]
	for k in ["metal","glass","parts","cloth","instr","engine","hull","circuits","energy","food"]:
		h.append("%s %d%%"%[k,int(100.0*g.res[k]/maxf(1.0,g.ind.room.get(k,1.0)))])
	return "net %d of %d, running %d  idle %d of %d  metal sheds away %d%% full  | home %s | in %s"%[int(g.rate.get("cr",0.0)),int(g.fr.gross.reduce(func(a_,b_): return a_+b_,0.0)),int(g.fr.spent.reduce(func(a_,b_): return a_+b_,0.0)),idle_,n,int(100.0*full_/maxi(1,pl)),", ".join(h),", ".join(o)]
func auto_planets(did):
	if did:
		return true
	var R=g.rl
	for s in R.sites:
		if s.o!=0 and R.why(s)=="" and g.can(R.cost(s)):
			R.claim(s)
			return true
		if s.o==0 and R.built(s).size()<Realm.SLOTS:
			for id in R.options(s):
				if R.fac_why(s,id)=="" and g.can(R.fac_cost(s,id)):
					R.build(s,id)
					return true
	return false
func auto_blds(did):
	if did:
		return true
	for c in g.wd.bubbles():
		if g.bl.list(c).size()>=Builds.SLOTS:
			continue
		for id in ["workshop","market","lab","greenhouse","refinery","reactor","battery","archive","chapel","observatory","bathhouse","theatre","lantern","arc","flak","prism","depth","spire"]:
			if g.bl.why(c,id)=="" and g.can(g.bl.cost(c,id)):
				g.bl.build(c,id)
				return true
	return false
func study(B):
	for t in Grow.TREE:
		if not t[0].begins_with(B) or g.gr.pick.has(t[0]):
			continue
		if g.gr.locked(t)=="" and g.res.rp>=g.gr.tcost(t):
			g.gr.learn(t[0],randi()%2)
		return
func frontier():
	g.late_game()
	var to=int(OS.get_environment("LATE"))
	for i in 12:
		if g.cur==to:
			break
		var q=g.portals.filter(func(x): return Data.AREAS[x.to].t>g.tier_())
		if q.is_empty():
			break
		q.sort_custom(func(x,y): return absi(x.to-to)<absi(y.to-to))
		g.gt.st[g.gt.key(g.cur,q[0].to)]={dead=true,by=0}
		g.go(q[0].to,g.fleet_for("all"))
		run(6)
	print("frontier ",g.cur," ",g.A_().name)
func count_(l,_R):
	return l.size()
func choose_all():
	if g.rp_target=="":
		for B in ["ind","civic","fleet","science","trade"]:
			study(B)
	for k in g.crew:
		while g.gr.open_picks(k)>0:
			g.gr.take(k,randi()%2)
	for c in g.mine():
		while g.gr.dist_open(c):
			g.gr.grow(c,randi()%2)
		while g.gr.gov_open(c)>0:
			g.gr.gov_take(c,randi()%2)
func kit(n,rank):
	# roughly what a player has learned by the time they meet a tier n enemy
	for t in Grow.TREE:
		if t[1]<=n and t[0].begins_with("fleet"):
			g.gr.pick[t[0]]=randi()%2
	g.crew.voss=rank
	g.crew.mara=rank
	g.gr.perk={voss=range(rank-1).map(func(_x): return 0),mara=range(rank-1).map(func(_x): return 1)}
	g.gr.recount()
func settle():
	g.laid()
	for i in 60:
		g.camera(.1)
func _ready():
	g=get_parent()
	await get_tree().process_frame
	var want=OS.get_environment("TS_TEST").split(",")
	if "menu" in want:
		settle()
		await shot("menu")
	if "early" in want:
		g.hud.menu(false)
		g.new_game()
		g.hud.refresh()
		run(3)
		await shot("start")
		g.res.metal=900
		g.res.cr=2500
		g.res.crystal=200
		g.res.circuits=200
		g.res.hull=200
		g.res.energy=400
		g.res.ammo=200
		g.build("foundry")
		g.build("garden")
		g.build("ice")
		run(6)
		g.focus(g.cities[0],105)
		g.cp_g=.5
		g.hud.show_panel("build")
		settle()
		await shot("early")
		g.hud.show_panel("")
		g.enter_pilot()
		g.hud.test_mouse=Vector2.ZERO
		g.pilot.position=Vector3(34,4,44)
		g.pilot.rotation=Vector3(0,PI+.75,0)
		g.pcam=g.pilot.global_basis.orthonormalized()
		g.throttle=.8
		run(1.2)
		await shot("pilot")
		g.leave_pilot()
		g.focus(g.cities[0],13)
		g.ct_g=Vector3(2.6,-1.6,0.8)
		g.cp_g=.5
		settle()
		run(.5)
		await shot("close")
		g.ct_g=Vector3(-1.,-2.6,5.5)
		g.cd_g=9
		g.cp_g=.32
		settle()
		await shot("close2")
		g.save()
		var a=g.cities.size()
		g.load_game()
		print("save ok ",a==g.cities.size())
	if "eco" in want:
		g.hud.menu(false)
		g.new_game()
		print("start ",g.res)
		for k in ["mining","foundry","energy","ice","farm","shipyard","research","military","garden"]:
			var t0=g.T
			while g.build(k)==null and g.T-t0<900:
				run(5)
			print(k," at ",int(g.T)," ",g.mine().size()," cr ",int(g.res.cr)," metal ",int(g.res.metal)," food ",int(g.res.food)," en ",int(g.res.energy))
		for b in 8:
			g.order_ship("corvette")
			run(60)
			print(int(g.T)," ships ",g.ships.filter(func(s): return s.side==0).size()," nem ",g.nem_cities().size()," nships ",g.ships.filter(func(s): return s.side==1).size()," ",g.rate)
		for s in g.signals:
			if not s.done and s.type!="raiders":
				g.res.cr+=100
				g.res.metal+=100
				g.claim(s,"recover")
		run(5)
		print("after claims ",g.mine().size()," kills ",g.stats_)
	if "review" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		var w=g.wayfarer()
		for ty in ["derelict","anomaly","cache","ruin","distress","world"]:
			var p0=w.position+Vector3(30,0,10)
			g.add_signal({type=ty,pos=p0,seen=true,done=false,sub="mining",v=1,nm="Testhold"})
			var sg=g.signals[-1]
			for h in g.ships:
				if h.side==0 and h!=w and h.order=="idle":
					h.order="guard"
			g.survey([w],sg)
			var rep=null
			var t=0
			while t<90 and rep==null and not sg.done:
				run(1)
				t+=1
				for q in g.bd.items:
					if q.get("sig")==sg:
						rep=q
			var r0=g.res.duplicate()
			var txt=""
			if rep!=null:
				g.bd.open(rep.id)
				g.choose(0 if ty!="world" else 0)
				txt=g.ev.done if g.ev else "(no event)"
				g.close_event()
			var ch=[]
			for k in g.res:
				if absf(g.res[k]-r0.get(k,0.0))>.5:
					ch.append("%s %+d"%[k,g.res[k]-r0[k]])
			print("REVIEW ",ty," t=",t," report=",rep!=null," done=",sg.done," held=",sg.get("held",false)," text=",txt.left(70)," changes=",ch)
		# a sight
		g.st.tick(0)
		var q=g.st.nodes[0]
		w.position=q.p+Vector3(0,3,q.r+4)
		w.goal=w.position
		run(2)
		var rep2=null
		for x in g.bd.items:
			if x.e.get("sight","")==g.st.key(q):
				rep2=x
		print("REVIEW sight met=",rep2!=null," name=",g.st.name_of(q))
		if rep2:
			var r1=g.res.duplicate()
			g.bd.open(rep2.id)
			g.choose(1)
			print("REVIEW sight chose: ",g.ev.done.left(90)," found=",g.st.known(q))
			g.close_event()
		# a report that runs out frees its signal
		g.add_signal({type="derelict",pos=w.position+Vector3(-30,0,0),seen=true,done=false,sub="mining",v=1})
		var s2=g.signals[-1]
		g.survey([w],s2)
		for k in 60:
			run(1)
		for x in g.bd.items:
			if x.get("sig")==s2:
				x.t=-1
		run(1)
		print("REVIEW expired report frees signal: ",not s2.get("held",false))
	if "folk" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		for kd in ["home","mining","farm","research"]:
			var L=g.cities.filter(func(c): return c.kind==kd)
			if L.is_empty():
				continue
			var c=L[0]
			g.focus(c,13)
			g.cp_g=.42
			run(3)
			g.hud.toasts=[]
			print("folk ",kd," idlers ",c.idlers.size()," movers ",c.movers.size())
			await shot("folk_"+kd)
			run(.25)
			await shot("folk_"+kd+"_b")
		var c2=g.cities.filter(func(c): return c.kind=="mining")[0]
		g.focus(c2,13)
		run(2)
		var mv=c2.movers.filter(func(m): return m.ty==2)
		if mv.size()>0:
			var m0=mv[0]
			for k in 3:
				g.follow=null
				g.ct_g=m0.node.global_position+Vector3(0,.15,0)
				g.cd_g=1.6
				g.cp_g=.25
				g.cd=1.6
				run(.12)
				await shot("walk%d"%k)
	if "roads" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(3)
		var lk=null
		for l in g.links:
			if g.link_kind(l.a,l.b) in g.GOODS and l.pts.size()>30:
				lk=l
				break
		if lk==null:
			lk=g.links[0]
		for k in 4:
			var i_=[7,int(lk.pts.size()*.3),int(lk.pts.size()*.5),lk.pts.size()-8][k]
			var pp=lk.pts[i_]
			var d=(lk.pts[i_+1]-pp).normalized()
			g.follow=null
			g.ct_g=pp+Vector3(0,.6,0)
			g.cd_g=[6.0,5.0,9.0,6.0][k]
			g.cd=g.cd_g
			g.cp_g=[.2,.08,.3,.15][k]
			g.cy_g=atan2(-d.x,-d.z)+[0.4,1.5,2.4,3.6][k]
			run(3)
			g.hud.toasts=[]
			await shot("road%d"%k)
		print("road tier ",g.road_tier()," goods ",g.goods.keys().map(func(k_): return g.goods[k_].visible_instance_count))
		# the talk: count how often lines repeat over a long stretch
		var last={}
		var gap=999
		for q in 300:
			var t_=Talk.pick("home",60.0,false,false)
			if last.has(t_):
				gap=mini(gap,q-last[t_])
			last[t_]=q
		print("talk 300 picks, distinct ",last.size()," shortest gap before a line came back ",gap)
		var h=g.cities.filter(func(c): return c.kind=="home")[0]
		g.focus(h,16)
		g.cp_g=.4
		g.cy_g=1.4
		g.say_t=0.0
		for q in 12:
			run(1.5)
		g.say_t=0.0
		run(.6)
		g.hud.toasts=[]
		await shot("talk_home")
		print("speaking ",g.said.size())
	if "reskin" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		var h=g.cities.filter(func(c): return c.kind=="home")[0]
		for v in [[30,.45,0.6,"wide"],[16,.4,1.4,"a"],[16,.4,3.0,"b"],[16,.4,4.6,"c"],[10,.32,2.2,"d"],[10,.32,5.2,"e"]]:
			g.focus(h,v[0])
			g.cp_g=v[1]
			g.cy_g=v[2]
			run(3)
			g.hud.toasts=[]
			await shot("rs_home_"+v[3])
		print("home statues ",h.statues.size()," movers ",h.movers.size())
		for kd in ["mining","farm","ice","research","foundry","energy","shipyard","garden","military"]:
			var L=g.cities.filter(func(c): return c.kind==kd)
			if L.is_empty():
				continue
			g.focus(L[0],12)
			g.cp_g=.42
			g.cy_g=1.0
			run(3)
			g.hud.toasts=[]
			print("city ",kd," statues ",L[0].statues.size()," movers ",L[0].movers.size())
			await shot("rs_"+kd)
		# a tram on a line, close, from the side
		run(2)
		var tf_=g.trams.get_instance_transform(0) if g.trams.visible_instance_count>0 else Transform3D()
		print("trams visible ",g.trams.visible_instance_count," at ",tf_.origin)
		for k in 3:
			g.follow=null
			g.ct_g=g.tram_mi.global_transform*g.trams.get_instance_transform(0).origin
			g.cd_g=3.2
			g.cd=3.2
			g.cp_g=.12+.12*k
			g.cy_g=1.57+k*.6
			run(.05)
			g.hud.toasts=[]
			await shot("rs_tram%d"%k)
		# someone walking, seen from the side, three frames
		var c2=g.cities.filter(func(c): return c.kind=="research")[0]
		g.focus(c2,12)
		run(2)
		var mv=c2.movers.filter(func(m): return m.ty==2)
		if mv.size()>0:
			for k in 3:
				g.follow=null
				var nd=mv[0].node
				g.ct_g=nd.global_position+Vector3(0,.15,0)
				g.cd_g=1.3
				g.cd=1.3
				g.cp_g=.08
				var sx=nd.global_basis.x
				g.cy_g=atan2(sx.x,sx.z)
				run(.13)
				g.hud.toasts=[]
				await shot("rs_walk%d"%k)
		var c3=g.cities.filter(func(c): return c.kind=="research")[0]
		var mm=c3.movers.filter(func(m): return m.ty==1)
		print("mech movers ",mm.size())
	if "late" in want:
		g.hud.menu(false)
		g.late_game()
		run(3)
		settle()
		g.hud.show_panel("")
		g.hud.toasts=[]
		await shot("late")
		g.ct_g=Vector3(60,2,30)
		g.cd_g=58
		g.cy_g=.75
		g.cp_g=.28
		settle()
		await shot("fleet")
		g.cd_g=620
		g.cp_g=.9
		g.ct_g=Vector3(250,0,-250)
		settle()
		await shot("map")
		var f=g.ships.filter(func(s): return s.side==0 and s.cls!="freighter")
		for i in 16:
			g.rv.one(["cruiser","frigate","corvette","fighter"][i%4],Vector3.ZERO,i)
		var e=g.ships.filter(func(s): return s.side==1)
		for i in e.size():
			e[i].position=Vector3(60,10,-60)+Vector3(i%7*6,i/7*4,-i/7*8)
			e[i].order="raid"
			e[i].guard=g.cities[0]
		for s in f:
			s.position+=Vector3(0,4,-60)
		run(7)
		g.ct_g=Vector3(62,6,-28)
		g.cd_g=75
		g.cy_g=1.15
		g.cp_g=.3
		settle()
		run(.4)
		await shot("battle",2)
		var t=Time.get_ticks_usec()
		run(20)
		print("sim ms/frame ",(Time.get_ticks_usec()-t)/200000.0)
		print("alive p ",g.ships.filter(func(s): return s.side==0).size()," n ",g.ships.filter(func(s): return s.side==1).size()," ",g.stats_)
	if "econ" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		for i in 5:
			g.areas[i].won=true
		g.ships.filter(func(s): return s.cls=="miner")[0].hp+=0
		for i in 60:
			g.eco.tick(6.0)
		for i in 3:
			g.eco.offer()
		g.eco.news.append({k="circuits",m=1.9,s="A circuit works has burned down. Circuits are dear everywhere.",t=200.0})
		g.eco.cycle("ore")
		g.eco.cycle("water")
		g.eco.cycle("metal")
		g.eco.cycle("metal")
		g.eco.works={halo={st=4,left=0.0},muster={st=3,left=0.0},spire={st=1,left=40.0}}
		g.eco.show_works()
		run(2)
		for q in ["market","policy","works"]:
			g.hud.show_panel(q)
			run(.5)
			g.hud.toasts=[]
			await shot("p_"+q)
		g.hud.show_panel("market")
		await get_tree().process_frame
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=9999
		run(.1)
		await shot("p_market2")
		g.hud.show_panel("")
		g.ct_g=Vector3(30,10,-60)
		g.cd_g=330
		g.cp_g=.3
		g.cy_g=.3
		settle()
		run(1)
		g.hud.toasts=[]
		await shot("works")
		g.save()
		g.load_game()
		print("after load works ",g.eco.works," deals ",g.eco.deals.size()," auto ",g.eco.auto)
	if "evs" in want:
		g.hud.menu(false)
		g.late_game()
		g.gt.st["0-1"]={dead=true,by=0}
		var bad=0
		for e in People.EVENTS:
			for i in e.o.size():
				for k in 6:
					g.res.merge({cr=1e6,food=1e6,water=1e6,energy=1e6,ore=1e6,metal=1e6},true)
					g.ev={e=g.scaled(e),c=g.mine()[0],done=""}
					g.crew={iona=1,mara=1,rusk=1,voss=1,nyra=1,orin=1}
					g.choose(i)
					if g.ev.done=="" or "{" in g.ev.done:
						bad+=1
		print("events ",People.EVENTS.size()," bad ",bad)
		g.ev={e=g.scaled(People.EVENTS.filter(func(e): return e.id=="a9")[0]),c=g.mine()[0],done=""}
		g.hud.show_event()
		run(.2)
		g.hud.toasts=[]
		await shot("ev")
	if "jobs" in want:
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}})
		g.ev_t=9e9
		run(3)
		g.hud.refresh()
		print("tabs ",g.hud.tabs.values().filter(func(b): return b.visible).size())
		g.hud.toasts=[]
		await shot("job0")
		for k in g.res:
			g.res[k]=3000.0
		for k in ["mining","foundry"]:
			g.build(k)
		run(3)
		print("step ",g.jb.step()," ",g.jb.job()[0])
		g.enter_pilot(g.ships.filter(func(s): return s.title=="Wayfarer")[0])
		run(27)
		g.leave_pilot()
		run(1)
		print("step ",g.jb.step()," ",g.jb.job()[0])
		for s in g.signals.duplicate():
			if s.type in ["cache","anomaly"] and g.jb.step()<4:
				g.claim(s)
				run(1)
		for k in ["farm","ice","energy","shipyard"]:
			g.build(k)
		run(3)
		print("step ",g.jb.step()," ",g.jb.job()[0])
		for i in 4:
			g.add_ship("corvette",0,Vector3(20+i*5,0,20))
		run(2)
		g.jb.base["0"].kills=-10
		run(2)
		print("chain done ",g.jb.done(0)," perk ",g.jb.perk("cr"))
		g.T=500
		seed(4)
		for i in 30:
			g.sig_t=0
			run(1)
			if g.signals.any(func(s): return s.type=="distress" and not s.done):
				break
		var D=g.signals.filter(func(s): return s.type=="distress" and not s.done)
		print("distress ",D.size())
		g.sel=[g.ships.filter(func(s): return s.cls=="corvette" and s.side==0)[0]]
		g.sel[0].position=D[0].pos+Vector3(3,0,0)
		run(2)
		print("saved ",g.stats_.get("saved",0))
		g.rad.call_("attack",g.sel[0])
		g.save()
		g.load_game()
		print("after load done ",g.jb.done(0))
		g.wd.open_area(1)
		g.arrive(1,g.fleet_for("all"),false)
		run(1)
		g.hud.show_panel("jobs")
		g.rad.cd={}
		g.rad.call_("attack",g.ships[0])
		run(.3)
		g.hud.refresh()
		g.hud.toasts=[]
		await shot("job1")
		for a in 14:
			for q in Jobs.CHAIN[a].j:
				g.cur=a
				g.jb.at[str(a)]=Jobs.CHAIN[a].j.find(q)
				g.jb.progress()
		print("all 47 goals read ok")
	if "faces" in want:
		g.hud.menu(false)
		g.late_game()
		g.crew={iona=1,rusk=1,mara=1,voss=1,nyra=1,orin=1}
		run(1)
		g.hud.show_panel("crew")
		await get_tree().create_timer(.5).timeout
		await shot("faces")
		g.hud.side.get_child(0).get_node("S").scroll_vertical=700
		await get_tree().create_timer(.2).timeout
		await shot("faces2")

	if "end" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		for i in 13:
			g.areas[i].won=true
		g.arrive(13,g.fleet_for("all"),false)
		run(1)
		g.hud.toasts=[]
		print("throne here ",g.gt.sleepers.map(func(b): return b.kind)," red ",g.nem_cities().size())
		var TB=g.gt.sleepers.filter(func(b): return b.kind=="throne")[0]
		for q in TB.parts.duplicate():
			if g.valid(q) and q.role=="lamp":
				g.hurt(q,1e9,g.ships[0])
		g.gt.shut(TB)
		g.hurt(TB.s,1e9,g.ships[0])
		run(.2)
		g.hud.toasts=[]
		await shot("throne")
		var m0=g.eco.cap()
		g.choose(1)
		print("ending ",g.eco.ending," cap +",g.eco.cap()-m0)
		g.close_event()
		await get_tree().create_timer(.3).timeout
		await shot("epilogue")
		g.load_game()
		print("kept after load ",g.eco.ending," ",g.rv.over)
		g.new_game({})
		g.rv.met=true
		g.rv.rel=80
		for i in 5:
			g.areas[i].won=true
		g.rv.act("peace")
		await get_tree().create_timer(.3).timeout
		await shot("peace")
		print("peace ",g.eco.ending," ",g.rv.over)
	if "feel" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.hud.show_panel("")
		run(1)
		var V=Vector3(0,120,0)
		var a=g.add_ship("flagship",1,V)
		var b=g.add_ship("cruiser",0,V+Vector3(60,-6,12))
		g.focus(a,95)
		g.follow=null
		g.cp_g=.25
		settle()
		run(.3)
		g.hurt(a,1e9,b)
		run(1.6)
		g.hud.toasts=[]
		await shot("die1")
		run(2.2)
		await shot("die2")
		for i in 12:
			run(.5)
		print("hulks ",g.hulks.size()," rings ",g.rings.size())
		g.sel=[b]
		b.sel=true
		var c=g.mine()[3]
		g.ct_g=c.position
		g.cd_g=160
		settle()
		run(.3)
		g.hov=g.what(g.cam.unproject_position(c.position))
		print("hover ",g.hov)
		print("hover deposit ",g.deps.map(func(d): return g.what(g.cam.unproject_position(d.pos))).filter(func(x): return x!=null).size()," of ",g.deps.size())
		var ct0=g.ct_g
		g.zoom_at(Vector2(300,300))
		print("zoom moved ",ct0.distance_to(g.ct_g))
		g.alert_p=null
		g.hurt(g.mine()[5],1,null)
		print("alert ",g.alert_p==g.mine()[5].position)
		g.to_alert()
		print("jumped ",g.ct_g==g.mine()[5].position)
		g.hud.menu(true)
		await get_tree().create_timer(.3).timeout
		await shot("menu2")
		g.hud.settings()
		await get_tree().create_timer(.3).timeout
		await shot("settings")
		g.op.put("ui",1.2)
		g.op.put("music",.4)
		g.hud.menu(false)
		await get_tree().create_timer(.3).timeout
		g.hud.show_panel("market")
		run(.5)
		await get_tree().create_timer(.4).timeout
		await shot("big_text")
		var P=g.mine()[2]
		var sp=g.cam.unproject_position(P.position)
		print("pick at big text ",g.pick(sp)!=null)
		g.op.put("ui",1.4)
		await get_tree().create_timer(.4).timeout
		g.hud.show_panel("fleet")
		await get_tree().create_timer(.4).timeout
		await shot("huge")
		g.op.put("ui",1.0)
		g.op.put("music",.8)
		get_window().size=Vector2i(1280,720)
		await get_tree().create_timer(.4).timeout
		g.hud.show_panel("works")
		await get_tree().create_timer(.4).timeout
		await shot("small")
		g.hud.menu(true)
		await get_tree().create_timer(.3).timeout
		await shot("small_menu")
		g.hud.menu(false)
		get_window().size=Vector2i(1600,900)
		await get_tree().create_timer(.3).timeout
		g.save()
		var n0=g.mine().size()
		g.shelve()
		g.new_game({})
		g.save()
		print("new ",g.mine().size())
		g.load_game(g.PREV)
		print("previous back ",g.mine().size()==n0)
		for k in ["Music","Sfx"]:
			print(k," bus ",AudioServer.get_bus_index(k))
	if "life" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		g.hud.show_panel("")
		g.hud.toasts=[]
		var M=g.ships.filter(func(s): return s.cls=="miner")
		var r0=g.res.duplicate()
		for i in 40:
			run(1)
			if M.any(func(s): return g.valid(s) and s.beam!=null):
				break
		var m=M.filter(func(s): return g.valid(s) and s.beam!=null)
		print("mining ",m.size()," of ",M.size()," deps ",g.deps.size())
		g.follow=m[0]
		g.ct_g=m[0].position
		g.cd_g=24
		g.cy_g=.9
		g.cp_g=.3
		settle()
		run(.3)
		g.hud.toasts=[]
		await shot("mine")
		var d0=0.0
		for d in g.deps:
			d0+=d.left
		run(60)
		var d1=0.0
		for d in g.deps:
			d1+=d.left
		print("mined in 60s ",d0-d1," loads ",M.map(func(s): return int(s.load)))
		g.follow=null
		for k in ["shipyard","energy","mining","farm","garden","foundry"]:
			var c=g.mine().filter(func(c): return c.kind==k)[0]
			g.focus(c,c.radius()*3.1)
			g.cp_g=.42
			g.cy_g=.2
			settle()
			run(1.5)
			g.hud.toasts=[]
			await shot("c_"+k)
			print(k," props ",c.props.size()," fx ",c.smoke.size())
		g.focus(g.mine()[0],30)
		g.cy_g=0
		settle()
		run(4)
		g.hud.toasts=[]
		await shot("c_home")
		g.focus(g.mine()[0],300)
		g.cp_g=.36
		settle()
		run(.2)
		await shot("map3d")
	if "area" in want:
		g.hud.menu(false)
		g.late_game()
		run(2)
		g.hud.toasts=[]
		g.ev_t=9e9
		g.hud.sel_area=1
		g.hud.show_panel("paths")
		await shot("paths")
		g.hud.show_panel("")
		var q0=g.portals[0]
		g.focus(g.mine()[0])
		g.ct_g=q0.pos*.93
		g.cd_g=46
		g.cy_g=atan2(-q0.pos.x,-q0.pos.z)+.5
		g.cp_g=.22
		settle()
		run(3)
		g.hud.toasts=[]
		await shot("portal")
		var b0=g.mine().size()
		var s0=g.ships.filter(func(s): return s.side==0).size()
		print("start bubbles ",b0," fleet ",s0," total ",g.total_bubbles())
		for i in range(1,14):
			g.areas[g.cur].won=true
			var to=i
			g.areas[to].seen=g.areas[to].seen or not to in g.A_().to
			if not g.can_go(to):
				print("CANNOT ",to," ",g.why_sealed(to))
				continue
			g.go(to,g.fleet_for("all"))
			run(1.4)
			if i==1:
				await shot("tunnel",2)
			run(1.6)
			g.hud.toasts=[]
			g.hud.bigt.l=0
			g.ev=null
			g.focus(g.mine()[0])
			g.cd_g=150
			g.cp_g=.30
			g.cy_g=.6+i
			settle()
			run(.2)
			print(g.A_().name," cur ",g.cur," mine ",g.mine().size()," fleet ",g.ships.filter(func(s): return s.side==0).size()," foes ",g.ships.filter(func(s): return s.side==1).size()," holds ",g.nem_cities().size()," portals ",g.portals.map(func(p): return p.to)," total ",g.total_bubbles())
			await shot("a%d"%i,2)
			if i in [8,12]:
				g.cp_g=.62
				for z in [[8.6e6,"g"],[8.8e8,"u"],[1.05e10,"m"]]:
					g.cd=z[1-1]
					g.cd_g=z[0]
					g.cpitch=.62
					g._process(.01)
					await shot("a%d%s"%[i,z[1]],2)
		g.save()
		g.load_game()
		print("reload cur ",g.cur," total ",g.total_bubbles()," mine ",g.mine().size())
		g.go(0,g.fleet_for("all"))
		run(3)
		print("home again: mine ",g.mine().size()," expected ",b0," fleet ",g.ships.filter(func(s): return s.side==0).size()," of ",s0," cr rate ",g.rate.cr)
	if "pace" in want:
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={build=.85,out=1.0},contact="mara"})
		g.set_process(false)
		g.hud.set_process(false)
		g.pace=float(OS.get_environment("PACE")) if OS.has_environment("PACE") else 1.0
		var full=OS.has_environment("FULL")
		if not full:
			for s in g.ships.duplicate():
				if s.side!=0:
					g.ships.erase(s)
					s.queue_free()
		var mk={}
		var last=0.0
		var nsig=120.0
		var ord=["mining","foundry","energy","ice","farm","research","shipyard","garden","military"]
		var act=0
		var act5=0
		var gap=0.0
		var biggap=[0.0,0.0]
		var evs=0
		while g.T<(3600.0 if full else 36000.0) and not mk.has("all multiverse"):
			gap+=1.0
			if full:
				for i in 8:
					g._process(.125)
			else:
				g.T+=1.0
				g.economy(1.0)
				g.outer(1.0)
				g.event_tick(1.0)
				g.explore()
			if g.ev and g.ev.done=="":
				for i in g.ev.e.o.size():
					var o=g.ev.e.o[i]
					if g.ev.done=="" and not (o.has("crew") and not g.crew.has(o.crew)) and not (o.has("c") and not g.can(o.c)):
						g.choose(i)
				evs+=1
				g.close_event()
			if g.T>nsig:
				nsig=g.T+150.0
				for s in g.signals:
					if s.seen and not s.done and s.type!="raiders":
						g.claim(s)
						break
			act5+=1
			if act5%5!=0:
				continue
			var did=false
			var m=g.mine()
			auto_research()
			did=auto_planets(did)
			did=auto_blds(did)
			var saving=false
			if not did and not saving:
				var homes=m.filter(func(c): return c.kind=="home")
				for h in homes:
					var have=g.specialists(h).map(func(c): return c.kind)
					for k in ord:
						if not did and not k in have and g.can(g.build_cost(k)):
							g.build(k,h)
							did=true
						elif not k in have:
							break
				if not did and homes.size()<15 and homes.all(func(h): return g.slots(h)>=9) and g.can(g.build_cost("home")):
					g.build("home",homes[-1])
					did=true
				var low=m.filter(func(c): return c.level<6)
				low.sort_custom(func(a,b): return a.level<b.level)
				if not did and low.size() and m.size()>=7 and g.can(g.up_cost(low[0])):
					g.upgrade(low[0])
					did=true
			if did:
				act+=1
				if gap>biggap[0]:
					biggap=[gap,g.T]
				gap=0.0
			for q in [["3 bubbles",m.size()>=3],["7 bubbles",m.size()>=7],["a planet",g.rl.owned()>=1],["10 bubbles",m.size()>=10],["2nd galaxy",g.gals_reached()>=2],["20 bubbles",m.size()>=20],["3rd galaxy",g.gals_reached()>=3],["40 bubbles",m.size()>=40],["4th galaxy",g.gals_reached()>=4],["5th galaxy",g.gals_reached()>=5]]:
				if q[1] and not mk.has(q[0]):
					mk[q[0]]=g.T
					print("%-15s %5.1f min   bubbles %d  cr %d +%.1f  metal %d +%.1f  rp +%.2f  planets %d  longest wait %ds at %d min"%[q[0],g.T/60,m.size(),g.res.cr,g.rate.cr,g.res.metal,g.rate.metal,g.rate.rp,g.rl.owned(),biggap[0],biggap[1]/60])
					biggap=[0.0,0.0]
		for j in g.journal.slice(0,6):
			print("  J ",j.s)
		if full:
			print("dark ",g.mine().filter(func(c): return c.dead).size()," of ",g.mine().size()," stats ",g.stats_," nem bubbles ",g.nem_cities().size()," ships ",g.ships.filter(func(s): return s.side==1).size())
			for j in g.journal:
				if "Dominion" in j.s or "dark" in j.s or "sacked" in j.s:
					print("  R %d:%02d %s"%[int(j.t)/60,int(j.t)%60,j.s])
		print("events ",evs," actions ",act," at ",int(g.T/60)," res ",g.res)
	if "wakes" in want:
		# the light ships leave behind them: a fleet crossing, an enemy coming the other way, and what it costs with a great many
		var no_=func(q):
			printerr("SCRIPT ERROR: WAKES ",q)
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		g.ev_t=9e9
		g.fn.next=9e9
		g.party=9e9
		for s in g.ships.duplicate():
			if s.side!=0:
				g.gone(s)
				s.queue_free()
		var A_=[]
		for n in 9:
			var s=g.add_ship(["cruiser","frigate","corvette"][n%3],0,Vector3(-70+(n%3)*9,8+(n/3)*5,36-n*7))
			s.order="move"
			s.goal=Vector3(120,14+(n/3)*5,-30-n*7)
			A_.append(s)
		for n in 6:
			var s=g.add_ship(["cruiser","frigate","fighter"][n%3],1,Vector3(130,22,-50-n*9))
			s.order="move"
			s.goal=Vector3(-60,30,40-n*9)
			A_.append(s)
		var look_=func(c,d,p,y):
			g.follow=null
			g.ct_g=c
			g.ct=c
			g.cd_g=d
			g.cd=d
			g.cp_g=p
			g.cpitch=p
			g.cy_g=y
			g.cyaw=y
		look_.call(Vector3(-20,10,0),110.0,.35,.4)
		await film(4.0)
		look_.call(Vector3(-5,10,0),110.0,.35,.4)
		await film(.1)
		g.hud.toasts=[]
		await shot("wake_mid",1)
		look_.call(A_[4].position,26.0,.3,2.2)
		await film(.1)
		g.hud.toasts=[]
		await shot("wake_near",1)
		look_.call(Vector3(0,0,0),330.0,.6,.4)
		await film(1.0)
		g.hud.toasts=[]
		await shot("wake_far",1)
		var lit=(g.wk.at-g.wk.old+Wake.CAP)%Wake.CAP
		print("WAKES alight ",lit," ships followed ",g.wk.was.size())
		if lit<40:
			no_.call("nobody leaves a trail")
		for s in A_:
			if is_instance_valid(s):
				s.order="idle"
				s.goal=null
				s.vel=Vector3.ZERO
		for n in 200:
			var s=g.add_ship("corvette",0,Vector3(randf_range(-150,150),randf_range(-20,40),randf_range(-150,150)))
			s.order="move"
			s.goal=s.position+Vector3(200,0,0)
		run(1.0)
		var u=Time.get_ticks_usec()
		for n in 60:
			g.wk.tick(.016)
		print("WAKES with ",g.ships.size()," ships takes %.2f ms a picture"%((Time.get_ticks_usec()-u)/60000.0))
		g.wd.look(Data.GAL[0].areas[1]) if g.wd.has(Data.GAL[0].areas[1]) else null
		run(.2)
		if g.wk.was.size()>0 and g.view==0:
			no_.call("the trails followed you somewhere else")
		print("DONE")
		g.leave()
		return
	if "boomlook" in want:
		# each part of a big explosion by itself, close to
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		var c=g.mine().filter(func(q): return q.kind=="foundry" and q.all.is_empty())[0]
		var p=c.position
		var r=c.radius()*1.3
		for w in ["struck","fireball","burst","boom"]:
			for k in 3:
				g.follow=null
				g.ct_g=p
				g.ct=p
				g.cd_g=c.radius()*3.1
				g.cd=g.cd_g
				g.cp_g=.24
				g.cpitch=.24
				g.cy_g=.75
				g.cyaw=.75
				if k==0:
					match w:
						"struck":
							g.struck(p,r*1.1)
						"fireball":
							g.fireball(p,r*1.5,.75+r*.13)
						"burst":
							g.burst(c,null)
						"boom":
							g.boom(p,r)
				await film([.1,.25,.4][k])
				g.hud.toasts=[]
				await shot("bl_%s_%d"%[w,k],1)
			run(12.0)
		print("DONE")
		g.leave()
		return
	if "citydown" in want:
		# a city that's worn down, falls, and is put back: its glass cracks, goes, and comes back a piece at a time
		var bad=func(t):
			printerr("SCRIPT ERROR: CITYDOWN ",t)
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		for s in g.ships.duplicate():
			if s.side!=0:
				g.gone(s)
				s.queue_free()
		g.struck(Vector3(400,0,0),.5)
		g.op.v.gov_fix=10.0
		var c=g.mine().filter(func(q): return q.kind=="foundry" and q.all.is_empty())[0]
		var by=g.add_ship("frigate",1,c.position+Vector3(30,16,34))
		by.order="idle"
		g.follow=null
		var look=func(d):
			g.ct_g=c.position
			g.ct=c.position
			g.cd_g=c.radius()*d
			g.cd=g.cd_g
			g.cp_g=.24
			g.cpitch=.24
			g.cy_g=.75
			g.cyaw=.75
		look.call(3.1)
		run(1.0)
		look.call(3.1)
		await film(.3)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("glass_whole",1)
		if c.cracked:
			bad.call("whole glass shows cracks")
		c.hp=c.maxhp*.34
		c.struck_from(by.global_position)
		await film(1.2)
		look.call(3.1)
		c.hp=c.maxhp*.34
		g.hud.toasts=[]
		await shot("glass_cracks",1)
		if not c.cracked or c.broke>.01:
			bad.call("no cracks at a third of its strength")
		c.hp=1.0
		g.hurt(c,99999.0,by)
		if not c.dead:
			bad.call("it didn't fall")
		if g.balls.is_empty() or g.balls.any(func(q): return q.n.material_override==null):
			bad.call("no fire in it")
		var t0=0.0
		for q in [.35,.9,1.7,3.0,5.5]:
			await film(q-t0)
			t0=q
			look.call(3.1)
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("glass_t%02d"%int(q*10),1)
		run(9.0)
		look.call(3.1)
		await film(.2)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("glass_after",1)
		if c.broke<.99 or g.glass_.size()>0:
			bad.call("the glass is still going: %s, %d"%[c.broke,g.glass_.size()])
		look.call(1.9)
		await film(.2)
		await shot("glass_close",1)
		c.fix=(40.0+14.0*c.level)*.45
		await film(1.6)
		look.call(3.1)
		await shot("glass_mending",1)
		c.fix=.2
		run(8.0)
		look.call(3.1)
		await film(.2)
		g.hud.toasts=[]
		await shot("glass_mended",1)
		print("CITYDOWN after: dead ",c.dead," broke ",c.broke," cracks ",c.crk," hp ",int(100*c.hp/c.maxhp),"%")
		if c.dead or c.broke>.01:
			bad.call("it didn't come back whole")
		print("DONE")
		g.leave()
		return
	if "fitted" in want:
		# the yards keep every ship fitted, if they're asked to: what's furthest behind is made and put in, and it stops when there's nothing to spare
		var nof=func(q):
			printerr("SCRIPT ERROR: FITTED ",q)
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		g.ev_t=9e9
		g.party=9e9
		g.fn.next=9e9
		g.rv.next=9e9
		for s in g.ships.duplicate():
			if s.side!=0:
				g.gone(s)
				s.queue_free()
		for n in 4:
			var s=g.add_ship("frigate",0,g.seat().position+Vector3(20+n*6,4,20))
			s.crew=g.hg.need(s)
			g.apply_ship(s)
		for k in ["mark2","mark3"]:
			g.tech[k]=true
		for k in ["cr","metal","crystal","circuits","hull","ammo","parts","glass"]:
			g.ind.room[k]=1e9
			g.res[k]=9e6
		var b0=g.hg.behind().size()
		var st0=g.hud.strength(g.wd.fleet().filter(func(z): return g.warship(z)))
		run(4.0)
		if g.hg.behind().size()!=b0:
			nof.call("somebody's fitting parts without being asked")
		g.hud.ftab="ships"
		g.hud.show_panel("fleet")
		run(.2)
		await shot("fitted_ask")
		g.hud.show_panel("")
		g.hg.keep=true
		var j0=g.journal.size()
		var most_=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		print("FITTED nodes to begin with ",most_)
		var t0=g.T
		while g.T-t0<1500.0 and g.hg.behind().size()>0:
			for k in ["cr","metal","crystal","circuits"]:
				g.res[k]=9e6
			g.ev_t=9e9
			g.party=9e9
			run(3.0)
			if not OS.has_environment("NOFRAMES"):
				await get_tree().process_frame
			if int((g.T-t0)/150.0)!=int((g.T-t0-3.0)/150.0):
				print("FITTED %4d s: %d nodes, %d MB"%[int(g.T-t0),int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),int(OS.get_static_memory_usage()/1048576)])
			most_=maxi(most_,int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		var st1=g.hud.strength(g.wd.fleet().filter(func(z): return g.warship(z)))
		print("FITTED nodes at most ",most_," at the end ",int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		print("FITTED behind ",b0," -> ",g.hg.behind().size()," in ",int(g.T-t0)," s, strength ",int(st0)," -> ",int(st1)," spares ",g.hg.stash.size())
		if g.hg.behind().size()>0:
			nof.call("they're still behind: "+str(g.hg.behind().map(func(q): return [q[0].title,Hangar.slots(q[0])[q[1]],q[0].parts[q[1]]])))
		if st1<st0*1.1:
			nof.call("and it did no good")
		if g.journal.slice(0,60).filter(func(q): return "ready in the hangar" in q.s).size()>0:
			nof.call("it talks too much")
		# with little to spare it waits
		g.tech["mark5"]=true
		for n in 40:
			if g.hg.queue.any(func(q): return q.get("own",false)):
				break
			for k in ["cr","metal","crystal","circuits"]:
				g.res[k]=9e6
			run(.5)
		if g.hg.queue.is_empty():
			nof.call("a new mark, and nobody makes any")
		# short of what guns are made of, they get on with the plating
		g.hg.queue.clear()
		for n in 12:
			for k in ["cr","metal","hull"]:
				g.res[k]=9e6
			g.res.circuits=0.0
			run(1.0)
		print("FITTED without circuits they make ",g.hg.queue.map(func(q): return q.p.s))
		if not g.hg.queue.any(func(q): return q.p.s=="plate"):
			nof.call("being short of one thing stops everything")
		var paid_=g.hg.queue.map(func(q): return q.p.id)
		for k in ["cr","metal","crystal","circuits"]:
			g.res[k]=300.0
		run(8.0)
		print("FITTED being made before: ",paid_," after: ",g.hg.queue.map(func(q): return [q.p.id,q.p.t])," a mark four costs ",g.hg.cost("guns",4))
		if g.hg.behind().is_empty():
			nof.call("nobody wants the new mark")
		for n in 30:
			for k in ["cr","metal","crystal","circuits"]:
				g.res[k]=300.0
			run(2.0)
		if g.hg.queue.any(func(q): return q.get("own",false) and not q.p.id in paid_):
			nof.call("it spends what you haven't got")
		g.save()
		g.load_game()
		run(1.0)
		if not g.hg.keep:
			nof.call("it forgets")
		print("DONE")
		g.leave()
		return
	if "homeguard" in want:
		# a few ships stay and see to raiders, and a fleet sent at a guardian isn't called away from it by what it was told before
		var noh=func(q):
			printerr("SCRIPT ERROR: HOMEGUARD ",q)
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		g.ev_t=9e9
		g.party=9e9
		g.fn.next=9e9
		g.rv.next=9e9
		for s in g.ships.duplicate():
			if s.side!=0:
				g.gone(s)
				s.queue_free()
		for n in g.ad.F.keys():
			g.ad.part(n)
		for n in 9:
			var s=g.add_ship(["corvette","frigate","cruiser"][n%3],0,g.seat().position+Vector3(20+n*6,4,20))
			s.crew=g.hg.need(s)
			g.apply_ship(s)
			s.hp=s.maxhp
		var all_=g.hud.strength(g.wd.fleet().filter(func(z): return g.warship(z)))
		if not g.ad.can_guard():
			noh.call("it isn't offered")
		g.hud.ftab="fleets"
		g.hud.show_panel("fleet")
		run(.2)
		await shot("homeguard_ask")
		g.hud.show_panel("")
		var n_=g.ad.home_guard()
		var L=g.ad.ships(n_)
		print("HOMEGUARD ",L.size()," ships of ",g.wd.fleet().filter(func(z): return g.warship(z)).size(),", ",int(100*g.hud.strength(L)/all_),"% of the strength, ",g.ad.F[n_].o," ",g.ad.F[n_].k)
		if L.size()<3 or g.hud.strength(L)>all_*.4 or g.ad.can_guard():
			noh.call("a poor sort of guard")
		# raiders come, with everybody else gone
		for z in g.ad.loose():
			z.position=Vector3(900,0,900)
			z.home=z.position
		var R_=[]
		for k in 3:
			var e=g.add_ship("corvette",2,g.seat().position+Vector3(90,5,k*8))
			e.order="raid"
			e.guard=g.mine()[k]
			e.home=e.position
			R_.append(e)
		var t0=g.T
		while g.T-t0<150.0 and R_.any(func(z): return g.valid(z)):
			run(2.0)
		print("HOMEGUARD raiders left ",R_.filter(func(z): return g.valid(z)).size()," after ",int(g.T-t0)," s, ",g.ad.F[n_].st)
		if R_.any(func(z): return g.valid(z)):
			noh.call("nobody saw to them")
		# sent at a guardian, with other orders
		if g.gt.for_gate(3)==null:
			g.gt.st.erase(Gates.key(0,3))
			g.gt.place()
		var to_=-1
		for q in g.portals:
			if to_<0 and not g.gt.open(0,q.to) and g.gt.for_gate(q.to)!=null:
				to_=q.to
		if to_>=0:
			for z in g.ad.loose():
				z.position=g.seat().position+Vector3(randf_range(-30,30),6,randf_range(30,50))
			var m_=g.ad.form(g.ad.loose())
			g.ad.order(m_,"war",0)
			g.T+=20.0
			g.gt.challenge(to_)
			var b_=g.gt.for_gate(to_)
			var near_=0
			for k in 45:
				run(2.0)
				near_=maxi(near_,g.ad.ships(m_).filter(func(z): return z.ar==0 and z.position.distance_to(b_.c)<120.0).size())
				if near_>=g.ad.ships(m_).size()/2:
					break
			print("HOMEGUARD at the gate: ",near_," of ",g.ad.ships(m_).size(),", ",g.ad.F[m_].st)
			if near_<g.ad.ships(m_).size()/2:
				noh.call("they were called away from the guardian")
		else:
			print("HOMEGUARD no guardian here to send them at")
		print("DONE")
		g.leave()
		return
	if "guests" in want:
		# whoever a middle galaxy's monster left behind: four homes in as many galaxies as there are, people who are after them, and what they do for you, for all five sorts
		var nu=func(q):
			printerr("SCRIPT ERROR: GUESTS ",q)
		g.hud.menu(false)
		g.late_game()
		run(1.0)
		g.ev_t=9e9
		g.party=9e9
		g.fn.next=9e9
		g.rv.next=9e9
		g.nest_t=9e9
		for k in 3:
			for i in Data.GAL[k].areas.slice(0,9):
				if int(Data.AREAS[i].get("pw",-1))>=0:
					continue
				if not g.wd.has(i):
					g.wd.open_area(i)
				g.areas[i].won=true
				if g.wd.hub(i)==null:
					g.wd.settle(i,3)
			await get_tree().process_frame
		var P=g.plo
		P.tick(1.0)
		for V_ in Guests.G:
			var X=Guests.G[V_]
			for t_ in [X.start,X.pick,X.last]:
				if "%s" in t_:
					nu.call("a gap nobody fills: "+t_)
			for t_ in [X.hunted,X.robbed,X.safe]+X.home:
				if t_.count("%s")!=1:
					nu.call("wants one place: "+t_)
			if X.home.size()!=Guests.HOMES:
				nu.call("homes with nothing said")
			for e in ["a","b"]:
				if not Guests.END.has("guests_%s_%s"%[V_,e]) or g.gr.fx_text(Guests.END["guests_%s_%s"%[V_,e]][2])=="":
					nu.call("no ending "+V_+e)
		var sorts=Guests.G.keys()
		for n_ in sorts.size():
			var of=sorts[n_]
			# the monster's beaten. after a while somebody knocks
			P.Q={0:{th="-",a=9,n=0,t=0.0},1:{th=of,a=9,n=0,t=0.0},2:{th="-",a=9,n=0,t=0.0},3:{th="-",a=9,n=0,t=0.0}}
			P.fin={of:{swarm="swarm",undead="undead_kind",machines="machines",shard="shard",abyss="abyss"}[of]}
			P.V=[]
			P.tick(1.0)
			if P.Q[1].th!="guests":
				nu.call("nobody came after "+of)
				continue
			for m in 400:
				P.tick(1.0)
				if P.Q[1].has("pick"):
					break
			var q=P.Q[1]
			if not q.has("pick"):
				nu.call("nowhere to live")
				continue
			print("GUESTS ",of,": ",Guests.G[of].n,", three places ",q.pick.map(func(i): return Data.AREAS[i].name),", next card ",P.word()[0])
			if n_==0:
				g.hud.gsel=1
				g.hud.sel_area=int(q.pick[0])
				g.hud.show_panel("paths")
				run(.3)
				await get_tree().process_frame
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("guests_pick")
				g.hud.show_panel("")
			g.gr.changed()
			g.gr.recount()
			var base=g.gr.v("haul")
			var robbed_=0
			for h_ in 4:
				for m in 2400:
					for x in Guests.G[of].good:
						g.ind.room[x]=maxf(g.ind.room.get(x,0.0),1e5)
						g.res[x]=1e5
					if q.has("pick"):
						P.gu.choose(1,q.pick[0],["hands","eyes","heads","hands"][h_])
					P.tick(1.0)
					g.T+=1.0
					if q.n>h_:
						break
					# the first lot are met by nobody. the rest are driven off
					for v_ in P.mine_(1,"hunt"):
						if n_==0 and h_==0:
							robbed_+=int(v_.t<=1.0)
							continue
						if n_==1 and h_==0:
							# and one lot are fought, by ships that were waiting for them
							var o_=g.cur
							g.wd.enter(int(v_.to))
							for z in 8:
								var w_=g.add_ship("flagship",0,Vector3(-24+z*7,8,30))
								w_.crew=g.hg.need(w_)
								g.apply_ship(w_)
								w_.hp=w_.maxhp
							g.wd.store()
							g.wd.enter(o_)
							v_.t=2.0
							var v0_=v_.v
							var saw_=false
							for y in 150:
								run(3.0)
								g.ev_t=9e9
								g.party=9e9
								g.fn.next=9e9
								g.rv.next=9e9
								saw_=saw_ or v_.here
								if not P.V.has(v_):
									break
								await get_tree().process_frame
							print("GUESTS fought ",v_.nm,", ",int(v0_)," of them: landed ",saw_,", still there ",P.V.has(v_))
							if not saw_ or P.V.has(v_):
								nu.call("nobody could stop them")
							continue
						if v_.t<200.0:
							P.beaten(v_,int(v_.to))
					if m%200==0:
						await get_tree().process_frame
				if q.n<=h_:
					nu.call("%s: home %d was never finished, %s"%[of,h_+1,P.state(1)])
					break
				if n_==0 and h_==1:
					g.save()
					g.load_game()
					run(.5)
					P=g.plo
					P.tick(1.0)
					q=P.Q[1]
					if q.th!="guests" or q.n!=2 or q.homes.size()!=2:
						nu.call("the save lost them: "+str(q))
			if q.homes.size()<4:
				continue
			var gl={}
			for h in q.homes:
				gl[Data.gal_of(int(h.i))]=1
			g.gr.changed()
			g.gr.recount()
			print("GUESTS homes ",q.homes.map(func(h): return [Data.AREAS[int(h.i)].name,h.kd])," in ",gl.size()," galaxies, robbed ",robbed_,", supply lines +",int(100*(g.gr.v("haul")-base)),"%, the first makes x",P.out(int(q.homes[0].i)))
			if gl.size()<mini(3,g.gals_reached()):
				nu.call("all in the same galaxy")
			if P.out(int(q.homes[0].i))<1.1 and g.pe!=null:
				nu.call("they don't work")
			for m in 30:
				P.tick(1.0)
			if q.a!=2:
				nu.call("they never say thank you")
				continue
			var wd_=P.word()
			P.gu.finish(1,"a" if n_%2==0 else "b")
			if not P.fin.has("guests_"+of) or P.word()!=[]:
				nu.call("it isn't over: "+str(P.word()))
			g.gr.changed()
			g.gr.recount()
			print("GUESTS ended: ",wd_[0]," -> ",P.fin["guests_"+of],", ",g.gr.fx_text(Guests.END[P.fin["guests_"+of]][2]))
			if n_<5:
				var i_=int(q.homes[0].i)
				g.hud.show_panel("")
				g.wd.look(i_)
				run(1.0)
				for z in g.ships.duplicate():
					g.gone(z)
					z.queue_free()
				g.wd.hub(i_).hp=g.wd.hub(i_).maxhp
				run(1.0)
				P.see()
				g.follow=null
				g.ct_g=Vector3(0,1,0)
				g.cd_g=52.0
				g.cp_g=.24
				run(3.0)
				settle()
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("guests_"+of)
				g.wd.look(0)
				run(.5)
		print("DONE")
		g.leave()
		return
	if "replay" in want:
		# FROM=a save, TAKE=the name of a place: send every warship there as the card would have you do, and say how it goes every few seconds
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		g.ev_t=9e9
		run(2.0)
		var to=-1
		for i in g.areas.size():
			if Data.AREAS[i].name==OS.get_environment("TAKE"):
				to=i
		if OS.get_environment("TAKE").begins_with("x"):
			# whichever place is nearest to the odds asked for
			var me_=g.hud.strength(g.wd.fleet().filter(func(z): return g.warship(z) and z.title!="Wayfarer"))
			var want_=float(OS.get_environment("TAKE").substr(1))
			for i in g.wd.all():
				if not g.fn.camped(i) or g.wd.route(0,i)==null:
					continue
				if to<0 or absf(log(me_/g.ad.odds(i)/want_))<absf(log(me_/g.ad.odds(to)/want_)):
					to=i
		if to<0:
			for i in g.wd.all():
				if g.fn.camped(i):
					print("REPLAY could take ",Data.AREAS[i].name," held with ",int(g.fn.garrison(i)))
			print("DONE")
			g.leave()
			return
		var L=g.wd.fleet().filter(func(z): return g.warship(z) and z.title!="Wayfarer")
		for n in g.ad.F.keys():
			g.ad.F.erase(n)
		for z in L:
			z.group=0
		g.ad.form(L)
		var fn_=g.ad.F.keys()[0]
		g.ad.order(fn_,"take",to)
		var str_=func(A):
			return A.reduce(func(x,z): return x+z.hp+z.sh,0.0)
		print("REPLAY they hit for %.3f a point, we hit for %.3f: edge %.2f, matched at %d, we have %.2f of that. %s"%[g.ad.theirs(to),g.ad.punch(L),g.ad.edge(to,L),int(g.ad.odds(to,L)),g.hud.strength(L)/maxf(1.0,g.ad.odds(to,L)),g.ad.verdict(to,g.hud.strength(L))])
		print("REPLAY %s: %d ships %d strength (%d hull and shield) against %d. ours: %s"%[OS.get_environment("TAKE"),L.size(),int(g.hud.strength(L)),int(str_.call(L)),int(g.fn.garrison(to)),str(L.map(func(z): return z.cls))])
		var t0=g.T
		var foe0=-1
		var again_=false
		var fought_=false
		var m0=[1.0,1.0,1.0,1]
		while g.T-t0<900.0:
			run(4.0)
			var all_=g.wd.fleet().filter(func(z): return g.warship(z) and z.title!="Wayfarer")
			var in_=all_.filter(func(z): return z.ar==to)
			var foes=(g.ships if to==g.cur else g.wd.W[to].ships if g.wd.W.has(to) else []).filter(func(z): return is_instance_valid(z) and z.side in [1,2] and z.hp>0)
			if foe0<0 and foes.size()>0:
				foe0=foes.size()
				print("REPLAY not counted: ",foes.filter(func(z): return not z.has_meta("gar")).map(func(z): return [z.cls,z.side,z.order,z.title,z.get_meta_list(),int(z.hp+z.sh)]))
				print("REPLAY theirs: ",foes.map(func(z): return z.cls+(" x%.1f"%float(z.get_meta("hk",1.0))))," dmg k ",foes.map(func(z): return snappedf(z.dmgk,.01)).slice(0,6)," ours dmg k ",all_.map(func(z): return snappedf(z.dmgk,.01)).slice(0,6))
			print("REPLAY %4ds  there %d of %d (%d hp)  theirs %d ships %d hp, garrison %d  %s | mend %s | orders %s"%[int(g.T-t0),in_.size(),all_.size(),int(str_.call(in_)),foes.size(),int(str_.call(foes)),int(g.fn.garrison(to)),g.ad.F[fn_].st if g.ad.F.has(fn_) else "-",g.ad.F[fn_].mend if g.ad.F.has(fn_) else "-",str(in_.map(func(z): return z.order.left(4)))])
			if in_.size()>0 and not fought_:
				fought_=true
				print("REPLAY MEET x%.2f ours %d theirs %d"%[g.hud.strength(L)/maxf(1.0,g.ad.odds(to)),int(str_.call(all_)),int(g.fn.garrison(to))])
				m0=[str_.call(all_),g.fn.garrison(to),g.hud.strength(L)/maxf(1.0,g.ad.odds(to)),L.size()]
			if fought_ and (all_.is_empty() or g.fn.garrison(to)<=0.0 or in_.is_empty()):
				print("REPLAY END x%.2f %s: ours left %d%% (%d of %d ships), theirs left %d%%, after %d s"%[m0[2],"WON" if g.fn.garrison(to)<=0.0 else "LOST" if all_.size()<m0[3]*.35 else "PULLED BACK",int(100*str_.call(all_)/m0[0]),all_.size(),m0[3],int(100*g.fn.garrison(to)/m0[1]),int(g.T-t0)])
				if OS.has_environment("THEN") and not again_:
					# and straight on to the next one, as a player in a hurry would
					again_=true
					for i in g.areas.size():
						if Data.AREAS[i].name==OS.get_environment("THEN"):
							to=i
					fought_=false
					t0=g.T
					g.ad.order(fn_,"take",to)
					print("REPLAY THEN %s: %d ships, %d of %d strength, against %d. %s"%[Data.AREAS[to].name,all_.size(),int(str_.call(all_)),int(g.hud.strength(all_)),int(g.fn.garrison(to)),g.ad.verdict(to,g.hud.strength(all_))])
					L=all_
					continue
				break
			if all_.is_empty() or g.fn.garrison(to)<=0.0:
				break
		print("DONE")
		g.leave()
		return
	if "stuck" in want:
		# FROM=a save: what's left to do in it, and what stands in the way of each thing
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		g.set_process(false)
		g.hud.set_process(false)
		print("STUCK at %.0f min, strength %d, next: %s"%[g.T/60,int(g.hud.strength(g.wd.fleet())),str(g.gd.next())])
		for i in g.areas.size():
			if g.wd.has(i) and g.areas[i].won or Data.gal_of(i)>=g.gals_reached():
				continue
			print("  place %s (galaxy %d) known %s camped %s garrison %d use %s why '%s'"%[Data.AREAS[i].name,Data.gal_of(i),g.wd.has(i),g.fn.camped(i),int(g.fn.garrison(i)),g.wr.use(i),g.wd.found_why(i)])
		for i in g.areas.size():
			if g.areas[i].won or Data.gal_of(i)>=g.gals_reached():
				continue
			var nb_=[]
			for l in Gates.edges():
				if not i in [l[0],l[1]]:
					continue
				var o=l[1] if l[0]==i else l[0]
				nb_.append("%s(%s%s%s ready %s)"%[Data.AREAS[o].name,"mine" if g.areas[o].won else "theirs" if g.pe.holds(o)>0 else "wild",", awake" if g.wd.W.has(o) else "",", road open" if g.gt.open(i,o) else "",g.exit_ready(i,o)])
			print("  next to %s: %s"%[Data.AREAS[i].name,", ".join(nb_)])
		for a in g.wd.W.keys():
			g.wd.enter(a)
			for q in g.portals:
				if not g.gt.open(a,q.to):
					print("  gate %s -> %s (galaxy %d) ready %s barred %s guard %s needs %d"%[Data.AREAS[a].name,Data.AREAS[q.to].name,Data.gal_of(q.to),g.exit_ready(a,q.to),g.ind.barred(a,q.to),str(g.gt.for_gate(q.to).kind) if g.gt.for_gate(q.to)!=null else "none",int(g.gt.rec(a,q.to))])
		print("DONE")
		g.leave()
		return
	if "road" in want or "long" in want:
		if OS.has_environment("MAPK"):
			g.map_=int(OS.get_environment("MAPK"))
		# the whole campaign as an economy: build, research, claim planets, settle every place, beat each gate once the fleet is strong enough.
		# PACE and DIFF set the game up, SEED its luck, GSEED its map, MINS how long to play
		g.hud.menu(false)
		seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 3)
		g.diff=int(OS.get_environment("DIFF")) if OS.has_environment("DIFF") else 1
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},int(OS.get_environment("GSEED")) if OS.has_environment("GSEED") else 31)
		g.pace=float(OS.get_environment("PACE")) if OS.has_environment("PACE") else 1.0
		g.set_process(false)
		g.hud.set_process(false)
		for s in g.ships.duplicate():
			if s.side!=0 and s.boss==null:
				g.ships.erase(s)
				s.queue_free()
		if OS.has_environment("FROM"):
			# start from where another run reached a new galaxy, to try out what comes after it
			DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
			g.load_game()
			g.set_process(false)
			g.hud.set_process(false)
			g.pace=float(OS.get_environment("PACE")) if OS.has_environment("PACE") else 1.0
		if OS.has_environment("WON"):
			win_all()
		var ord=["mining","foundry","energy","ice","farm","research","shipyard","garden","military"]
		var mk={}
		var gd_={}
		var us={at=0}
		var nlog=0.0
		var tick=0
		var colon={}
		var gates_t=[]
		print("map ",Data.GAL.map(func(G): return "%s:%s"%[G.theme,G.areas]))
		var digits=RegEx.create_from_string("[0-9][0-9,.]*")
		var told_={}
		var said_={}
		var last_said=null
		var still_=[g.T,[]]
		while g.T<float(OS.get_environment("MINS") if OS.has_environment("MINS") else "420")*60.0*maxf(1.0,g.pace) and (not g.won or OS.has_environment("NIGHT") and not g.nt.done):
			var u0=Time.get_ticks_usec()
			var lap=func(k):
				var u1=Time.get_ticks_usec()
				us[k]=us.get(k,0)+u1-us.at
				us.at=u1
			us.at=u0
			# once the empire is large the sums are done in bigger steps, or this would take days
			var sp=1 if g.gals_reached()<2 else 5
			var due=tick%sp==0
			g.T+=1.0
			if due:
				g.economy(float(sp))
			lap.call("economy")
			g.ind.tick(1.0)
			lap.call("industry")
			if tick%45==0:
				auto_lines()
			lap.call("lines")
			g.wr.tick(1.0)
			g.pe.tick(1.0)
			g.fr.tick(1.0)
			if tick%60==0:
				auto_ways()
			if g.won:
				# after the Throne. NIGHT carries on through the last act
				if g.eco.ending=="":
					g.eco.ending="free"
					print("%5.1f min  WON"%(g.T/60))
					for h_ in g.hs.H.duplicate():
						g.hs.H.erase(h_)
				if g.nt.on:
					for k_ in g.nt.gals():
						g.nt.begin(k_)
				if g.nt.on and OS.has_environment("FINALE") and g.nt.lit_n()<5:
					for k_ in g.nt.gals():
						g.nt.L[str(k_)].n=4
				var nl_=g.nt.gals().map(func(k_): return int(g.nt.L[str(k_)].n) if g.nt.L.has(str(k_)) else 0)
				var nd_=g.nt.D.size()
				g.nt.tick(1.0)
				if g.nt.on and int(g.T)%900==0:
					print("%5.1f min  NIGHT waiting for %s"%[g.T/60,str(g.nt.gals().map(func(k_): return [int(100*g.nt.ready(k_)),g.nt.L[str(k_)].need.keys()] if g.nt.L.has(str(k_)) and not g.nt.lit(k_) else "lit"))])
				var nm_=g.nt.gals().map(func(k_): return int(g.nt.L[str(k_)].n) if g.nt.L.has(str(k_)) else 0)
				if nl_!=nm_ or nd_!=g.nt.D.size():
					print("%5.1f min  NIGHT lanterns %s dark %d strength %d%s"%[g.T/60,str(nm_),g.nt.D.size(),int(g.hud.strength(g.wd.fleet())),"" if g.nt.heart<0 else " middle %d"%int(g.fn.garrison(g.nt.heart))])
			for h in g.hs.H.duplicate():
				# a host is met if the fleet is free and strong enough, and otherwise it walks in
				if h.t>40.0 or g.T<float(g.get_meta("busy",0.0)):
					continue
				var sf_=g.hud.strength(g.wd.fleet())
				if sf_<h.v*1.05:
					continue
				g.set_meta("busy",g.T+200.0+120.0*h.v/maxf(1.0,sf_))
				var fq=clampf(.62*exp(-(sf_/maxf(1.0,h.v)-1.1)*1.1),0.0,.6)
				for x in g.wd.fleet():
					if not x is Mem and is_instance_valid(x) and g.warship(x) and randf()<fq:
						var oq_=g.cur
						g.wd.enter(x.ar)
						g.gone(x)
						g.sel.erase(x)
						x.queue_free()
						g.wd.store()
						g.wd.enter(oq_)
				print("%5.1f min  HOST broken %s %d with %d"%[g.T/60,h.nm,int(h.v),int(sf_)])
				g.hs.broken(h,int(h.to))
			play_plots()
			play_assembly()
			for k_ in 4:
				if g.cw.can(k_) and not g.cw.P.has(str(k_)):
					g.cw.begin(k_)
			var ln_=range(4).map(func(k_): return g.cw.piers(k_))
			g.cw.tick(1.0)
			for k_ in 4:
				if g.cw.piers(k_)!=ln_[k_]:
					print("%5.1f min  LAMPS road %d has %d rings"%[g.T/60,k_+1,g.cw.piers(k_)])
			var hw_=g.hs.H.reduce(func(x,h): return x+int(h.took),0)
			g.hs.tick(1.0)
			if g.hs.H.reduce(func(x,h): return x+int(h.took),0)>hw_:
				print("%5.1f min  HOST took a place, hosts left %s"%[g.T/60,str(g.hs.H.map(func(h): return [h.nm,int(h.v)]))])
			if tick%30==0:
				for k in g.pe.P:
					if not g.pe.P[k].want.is_empty() and g.pe.why_send(k)=="":
						g.pe.send(k)
			lap.call("war")
			if due:
				g.outer(float(sp))
			lap.call("outer")
			g.event_tick(1.0)
			g.hg.tick(1.0)
			tick+=1
			# nothing flies in this test, so the supply runs and any haulers it owns are done as sums
			if tick%60==0:
				# what the Next card would be telling somebody who was really playing, and for how much of the time
				g.gd.step=99
				g.gd.patience(60.0)
				var n_=g.gd.next()
				var nk=digits.sub(str(n_[0]),"#",true)
				for p_ in Data.AREAS:
					nk=nk.replace(p_.name,"@")
				for c_ in g.cities:
					nk=nk.replace(c_.title,"@")
				var gk_=g.gals_reached()-1
				if not told_.has(gk_):
					told_[gk_]={}
				told_[gk_][nk]=int(told_[gk_].get(nk,0))+1
				if OS.has_environment("NEXT"):
					print("%5.1f min  NEXT %s | %s"%[g.T/60,n_[0],str(n_[1]).left(150)])
				var got_=[g.areas.filter(func(a): return a.won).size(),g.gt.beaten(),g.gals_reached(),g.cw.P.keys().map(func(k): return g.cw.P[k].n),g.nt.L.size(),g.ind.cx.values().map(func(q): return int(q.need.values().reduce(func(x,y): return x+y,0)/500))]
				if str(got_)!=str(still_[1]):
					still_=[g.T,got_]
				elif int(g.T-still_[0])%1800==0:
					print("%5.1f min  STALLED nothing taken, opened or sent for %d minutes. next: %s"%[g.T/60,int((g.T-still_[0])/60),str(n_.slice(0,2))])
			for q in g.journal:
				# the messages that come most, by their shape
				if is_same(q,last_said):
					break
				var t_=digits.sub(q.s,"#",true)
				for p_ in Data.AREAS:
					t_=t_.replace(p_.name,"@")
				said_[t_]=int(said_.get(t_,0))+1
			if g.journal.size()>0:
				last_said=g.journal[0]
			lap.call("events")
			var outs=g.wd.W.keys().filter(func(i): return i!=0 and g.wd.hub(i)!=null)
			if outs.size()>0 and due:
				var fr=0.0
				for q in g.wd.fleet():
					if q.cls in Data.FREIGHT and q.duty.is_empty():
						fr+=Data.FREIGHT[q.cls]
				for i in outs:
					g.areas[i].sup=g.T+330.0
					g.areas[i].fed=true
				if (tick/sp)%4==0:
					g.tr.survey()
				for i in outs:
					var b=g.wd.up(i)
					if b>=0:
						g.tr.flow(i,b,sp*(1.0+.9*fr/outs.size()))
				if tick%40==0 and fr<outs.size()+1:
					var o_=g.cur
					g.wd.enter(0)
					if g.mine().any(func(c): return c.kind=="shipyard" and c.queue.is_empty()) and g.can(Data.SHIP.freighter.cost):
						g.order_ship("freighter")
					g.wd.enter(o_)
			lap.call("supply")
			if tick%600==0:
				await get_tree().process_frame
				if tick%1800==0:
					g.save(true)
					g.saved()
					DirAccess.copy_absolute(ProjectSettings.globalize_path(g.SAVE),out_().path_join("last.json"))
				us.at=Time.get_ticks_usec()
				if tick%(600 if OS.has_environment("PROF") else 3000)==0:
					print("%5.1f min  SPEED %.1f game seconds a second, places %d awake %d"%[g.T/60,3000.0*1000.0/maxf(1.0,Time.get_ticks_msec()-float(g.get_meta("ms",0))),g.wd.all().size(),g.wd.W.size()]," ms each second: ",us.keys().filter(func(q): return q!="at").map(func(q): return "%s %.1f"%[q,us[q]/3000.0/1000.0]))
					g.set_meta("ms",Time.get_ticks_msec())
					us={at=Time.get_ticks_usec()}
			if g.ev and g.ev.done=="":
				for i in g.ev.e.o.size():
					var o=g.ev.e.o[i]
					if g.ev.done=="" and not (o.has("crew") and not g.crew.has(o.crew)) and not (o.has("c") and not g.can(o.c)):
						g.choose(i)
				g.close_event()
			if tick%5:
				continue
			us.at=Time.get_ticks_usec()
			if tick%60==0:
				for B in ["ind","civic","fleet","science","trade"]:
					study(B)
			auto_research()
			if tick%10==0 and g.gr.studies_open():
				# whatever study is cheapest, once the projects on offer are paid for
				var sb=null
				for q in Grow.STUDY:
					if sb==null or g.gr.scost(q)<g.gr.scost(sb):
						sb=q
				if g.res.cr>400000.0:
					g.gr.endow()
				if g.res.rp>g.gr.scost(sb)*1.2+(g.tech_cost(g.rp_target) if g.rp_target!="" else 0):
					g.gr.work_on(sb[0])
			# a person saves up: for glass when there's none, and for a colony ship when there's somewhere to send one
			var hold_=g.total_bubbles()<160 and g.total_bubbles()>8 and (g.res.glass<30.0 or g.wd.W.keys().any(func(a): return g.wd.hub(a)==null and g.wd.found_why(a)=="" and not colon.has(a)))
			var did=hold_
			if not hold_:
				if g.res.cr>2500 and g.res.metal>400:
					did=auto_planets(false)
					if g.res.metal>1200.0*g.cost_k() or randf()<.25:
						did=auto_blds(did)
			if g.res.cr>4000:
				for q in [["metal",900.0],["circuits",160.0],["hull",300.0],["ammo",300.0]]:
					if g.res[q[0]]<q[1]*g.cost_k():
						g.eco.auto[q[0]]=["buy",minf(g.ind.room.get(q[0],1e6)*.5,q[1]*g.cost_k())]
			else:
				for q in ["metal","circuits","hull","ammo"]:
					if g.eco.auto.get(q,["",0])[0]=="buy":
						g.eco.auto.erase(q)
			var o_=g.cur
			# it can only do one thing at a time, so it takes the places in turn, and looks first at any galaxy whose own good is wanted
			var turn_=g.wd.W.keys()
			var at_=int(g.get_meta("turn_",0))%maxi(1,turn_.size())
			turn_=turn_.slice(at_)+turn_.slice(0,at_)
			if tick%15==0 and g.ind.cx.size()>0:
				var gx=int(g.ind.cx.keys()[0])
				turn_.sort_custom(func(x,y): return int(Data.gal_of(x)==gx)>int(Data.gal_of(y)==gx))
			lap.call("study and planets")
			var seen_n=0
			for a in turn_:
				if sp>1 and did:
					break
				seen_n+=1
				g.wd.enter(a)
				for c in g.mine():
					while g.gr.dist_open(c):
						g.gr.grow(c,(c.id+c.dist.size())%2)
				var m=g.mine()
				var homes=m.filter(func(c): return c.kind=="home")
				for h in homes:
					var have=g.specialists(h).map(func(c): return c.kind)
					var allow=ord if a==0 else ord.filter(func(k): return k in Data.place(a).kinds)
					var miss_=allow.filter(func(k): return not k in have)
					if g.slots(h)>=g.slot_max(h):
						miss_=[]
					var scarce=func(q):
						var pk=Data.CITY[q].out.keys()[0]
						if a!=0 and not pk in ["cr","rp"] and g.ind.full(a,pk):
							return .1
						return .45 if pk in ["cr","rp"] else 1.0-g.res.get(pk,0.0)/maxf(1.0,g.ind.room.get(pk,400.0))
					if a>0:
						miss_.sort_custom(func(x,y): return scarce.call(x)>scarce.call(y))
					# short of metal, with too few furnaces: nothing else gets built until there's another
					if g.total_bubbles()>14 and g.res.metal<g.ind.room.get("metal",400.0)*.05 and g.wd.bubbles().filter(func(c): return c.kind=="foundry").size()<g.total_bubbles()/7:
						if "foundry" in miss_:
							miss_=["foundry"]
						elif a>0 and not "foundry" in allow:
							continue
					if miss_.size()>0:
						if not did and g.can_here(g.build_cost(miss_[0])):
							g.build(miss_[0],h)
							did=true
						continue
					h.set_meta("full_kinds",1)
				if a==0 and not did and homes.size()<8 and homes.all(func(h): return g.slots(h)>=g.slot_max(h)) and g.can_here(g.build_cost("home")):
					g.build("home",homes[-1])
					did=true
				if not did:
					var short_=[]
					for rk in [["metal","foundry"],["ore","mining"],["energy","energy"],["food","farm"],["water","ice"],["rp","research"],["hull","shipyard"]]:
						if g.rate.get(rk[0],0.0)<[2.0,1.5,1.0,.6,.6,1.5,.5][short_.size()]*Data.PAY[g.tier_()]*(1.0+g.total_bubbles()/12.0):
							short_.append(rk[1])
					if g.res.metal<g.ind.room.get("metal",400.0)*.04:
						short_.erase("foundry")
						short_.push_front("foundry")
					if g.res.cr>15000 and g.res.metal<800.0*g.cost_k():
						# rich and short of metal: more mines and furnaces, wherever they fit
						for q in ["mining","foundry"]:
							if not q in short_:
								short_.push_front(q)
					for h in homes:
						if not did and h.has_meta("full_kinds") and g.slots(h)<g.slot_max(h):
							for k in short_:
								if not did and (a==0 or k in Data.place(a).kinds) and g.can_here(g.build_cost(k)):
									g.build(k,h)
									did=true
				if Data.big and a>0 and not did and homes.size()>0 and g.slots(homes[0])<g.slot_max(homes[0]):
					var ks=Data.place(a).kinds
					# whatever there's least of
					var kk=ks[0]
					var kv=-1.0
					for q in ks:
						var pk=Data.CITY[q].out.keys()[0]
						var v_=.55 if pk in ["cr","rp"] else 1.0-g.res.get(pk,0.0)/maxf(1.0,g.ind.room.get(pk,400.0))
						if a!=0 and not pk in ["cr","rp"] and g.ind.full(a,pk):
							v_-=.9
						v_-=.04*g.specialists(homes[0]).filter(func(c): return c.kind==q).size()+(.25 if q in ["military","shipyard"] else 0.0)
						if v_>kv:
							kv=v_
							kk=q
					var bc=g.build_cost(kk)
					if g.can_here(bc) and g.res.cr>bc.get("cr",0)*2.5:
						g.build(kk,homes[0])
						did=true
				if not did and homes.size()>0:
					for q in [["food","farm"],["water","ice"],["energy","energy"]]:
						if did or g.res[q[0]]>400.0 or g.rate.get(q[0],0.0)>.4*g.wd.W.size()**.5:
							continue
						for h in homes:
							var lacks=ord.filter(func(k): return a==0 and not k in g.specialists(h).map(func(c): return c.kind)).size()
							if not did and g.slots(h)+maxi(0,lacks-int(not q[1] in g.specialists(h).map(func(c): return c.kind)))<g.slot_max(h) and (a==0 or q[1] in Data.place(a).kinds) and g.can_here(g.build_cost(q[1])):
								g.build(q[1],h)
								did=true
				var low=m.filter(func(c): return c.level<g.level_max() and c.need.is_empty() and g.ind.grow_why(c)=="" and not g.gr.dist_open(c) and g.can_here(g.up_cost(c)))
				low.sort_custom(func(x,y): return x.level<y.level)
				if not did and low.size() and m.size()>=(6 if a==0 else 1) and g.can_here(g.up_cost(low[0])):
					g.upgrade(low[0])
					did=true
				if g.mine().any(func(c): return c.kind=="shipyard") and m.all(func(c): return c.queue.is_empty()):
					for k in ["flagship","cruiser","frigate","corvette"]:
						var d=Data.SHIP[k]
						if (d.has("tech") and not g.tech.has(d.tech)) or g.why_ship(k)!="" or g.cap_used()+d.cap>g.cap_max() or not g.can(d.cost) or g.res.cr<d.cost.cr*2.5:
							continue
						g.order_ship(k)
						break
			g.wd.enter(o_)
			if g.res.cr>g.hire_cost().cr*3 and g.can(g.hire_cost()):
				g.hire()
			if not (tick%15==0 and g.ind.cx.size()>0):
				g.set_meta("turn_",at_+seen_n)
			lap.call("building")
			# the late sinks: great works and each galaxy's great project, once there's plenty to spare
			if tick%60==0:
				for w in Econ.WORKS:
					var c_=g.eco.stage_cost(w)
					if g.res.cr>c_.get("cr",0)*2.0 and g.can(c_):
						g.eco.start(w)
				for k in 5:
					if g.route_why(k)=="" and g.res.cr>g.route_cost(k).cr*3 and g.can(g.route_cost(k)):
						g.route_open(k)
						print("%5.1f min  trade route %d"%[g.T/60,k])
				for k in 5:
					var gc=g.rl.gp_cost(k)
					if g.rl.gp_why(k)!="" or g.res.cr<gc.cr*2.0:
						continue
					for rk in ["metal","crystal","circuits"]:
						if g.res.get(rk,0.0)<gc[rk]:
							g.trade(rk,int(gc[rk]-g.res[rk])+1)
					if g.can(gc):
						g.rl.gp_build(k)
					if g.rl.gp_t.has(k):
						print("%5.1f min  great project %d stage %d"%[g.T/60,k,int(g.rl.gp.get(k,0))+1])
			var H=g.hg
			var FL=g.wd.fleet().filter(func(x): return Hangar.SLOTS.has(x.cls) and x.drone==null) if tick%60==0 else []
			if tick%10==0 and H.queue.is_empty() and g.res.metal>700 and g.res.cr>3000 and g.wd.bubbles().any(func(c): return c.kind=="shipyard"):
				var sl=Hangar.SNAME.keys().pick_random()
				var kk=Hangar.KIND[sl].keys().pick_random()
				if g.can(H.cost(sl,H.top_tier())):
					H.craft(sl,kk,H.top_tier())
			if tick%60==0:
				for x in FL:
					if Hangar.NEXT.has(x.cls) and H.grow_why(x,Hangar.NEXT[x.cls][0])=="" and g.can(H.grow_cost(x,Hangar.NEXT[x.cls][0])) and g.res.cr>H.grow_cost(x,Hangar.NEXT[x.cls][0]).get("cr",0)*2:
						H.grow(x,Hangar.NEXT[x.cls][0])
						break
			if tick%(60 if FL.size()<120 else 300)==0:
				for x in FL:
					for i in x.parts.size():
						var bp=H.best_for(x,i)
						if bp.size()>0 and not bp[0].get("dm",false) and (x.parts[i]==null or H.score(bp[0])>H.score(x.parts[i])+.02):
							H.fit(x,i,bp[0])
			# ground held by a garrison is cleared once the fleet is stronger, and the fight takes a few minutes and some hulls
			if Data.big and tick%60==0:
				var sf=g.hud.strength(g.wd.fleet())
				if g.T>float(g.get_meta("busy",0.0)):
					# the ones that others lean on first, if it's strong enough for them, and otherwise whichever is weakest
					var tg_=g.wd.all().filter(func(i): return g.fn.camped(i) or g.areas[i].get("fallen",false) and g.fn.garrison(i)>0.0)
					var val={keep=.45,yard=.6,works=.6,store=.75,watch=.8}
					tg_.sort_custom(func(x,y): return g.fn.garrison(x)*val.get(g.wr.use(x),1.0)<g.fn.garrison(y)*val.get(g.wr.use(y),1.0))
					for a in tg_:
						var gv=g.fn.garrison(a)
						if g.wr.reg(a)>=0 and not g.wr.broken(g.wr.reg(a)) and g.fn.near(a).any(func(q): return g.wr.use(q)=="watch" and g.wr.stands(q)):
							gv*=1.2
						var ask=maxf(.8,1.6-.02*maxf(0.0,(g.T-float(g.get_meta("busy",0.0)))/60.0-5.0))
						if gv<=0.0 or sf<gv*ask:
							continue
						var oo=g.cur
						g.wd.enter(a)
						for x in g.ships.duplicate():
							if x.has_meta("gar"):
								g.gone(x)
								x.queue_free()
						g.wd.store()
						g.wd.enter(oo)
						g.set_meta("busy",g.T+150.0+90.0*gv/maxf(1.0,sf))
						# what a real fight at those odds costs, as measured by the garfight test
						var fl_=clampf(.62*exp(-(sf/maxf(1.0,gv)-1.1)*1.1),0.0,.6)
						for x in g.wd.fleet():
							if not x is Mem and is_instance_valid(x) and g.warship(x) and randf()<fl_:
								var oq=g.cur
								g.wd.enter(x.ar)
								g.gone(x)
								g.sel.erase(x)
								x.queue_free()
								g.wd.store()
								g.wd.enter(oq)
						print("%5.1f min  cleared %s (galaxy %d) %s garrison %d with %d  berths %d/%d studies %s"%[g.T/60,Data.AREAS[a].name,Data.gal_of(a),g.wr.use(a),gv,sf,g.cap_used(),g.cap_max(),str(g.gr.study.values().reduce(func(x,y): return x+y,0))]," region ",g.wr.reg(a)," ",g.wr.line(g.wr.reg(a)) if g.wr.reg(a)>=0 else ""," broken ",g.wr.broken(g.wr.reg(a))," x%.2f of %d"%[g.wr.mult(a),int(g.fn.force(a))])
						break
				for a in g.wd.W.keys():
					var ob=g.cur
					g.wd.enter(a)
					g.wd.sums(a)
					g.wd.enter(ob)
				for a in g.wd.W.keys():
					# whoever gave up has gone home
					var run_=g.wd.W[a].ships.filter(func(x): return is_instance_valid(x) and x.side in [1,2] and x.order=="flee")
					if run_.is_empty():
						continue
					var oz=g.cur
					g.wd.enter(a)
					for x in run_:
						g.gone(x)
						x.queue_free()
					g.wd.store()
					g.wd.enter(oz)
				g.fn.grow(60.0)
				g.fn.retaken()
				for a in g.areas.size():
					if g.fn.open_role(a):
						g.fn.set_role(a,Front.ROLE.keys()[a%5])
			lap.call("fleet")
			# settle what's open: the colony ship is assumed to arrive a minute later
			for a in g.wd.W.keys():
				if g.wd.hub(a)==null and not colon.has(a) and g.wd.found_why(a)=="" and g.can(g.wd.found_cost(a)):
					g.pay(g.wd.found_cost(a))
					colon[a]=g.T+60.0
			for a in colon.keys():
				if g.T>=colon[a] and g.wd.hub(a)==null:
					g.wd.settle(a)
					colon.erase(a)
					print("%5.1f min  settled %s (galaxy %d)"%[g.T/60,Data.AREAS[a].name,Data.gal_of(a)])
			# a gate falls once the fleet is clearly stronger than what holds it
			if tick%30==0:
				var st=g.hud.strength(g.wd.fleet())
				for a in g.wd.W.keys():
					g.wd.enter(a)
					for q in g.portals:
						if g.gt.open(a,q.to) or not g.exit_ready(a,q.to) or g.ind.barred(a,q.to):
							continue
						var rec=g.gt.rec(a,q.to)
						var b=g.gt.for_gate(q.to)
						if st>=rec*1.1 and b!=null:
							print("%5.1f min  GATE %s -> %s (%s) strength %d rec %d  bubbles %d cr +%.1f rp +%.1f"%[g.T/60,Data.AREAS[a].name,Data.AREAS[q.to].name,b.kind,st,rec,g.total_bubbles(),g.rate.cr,g.rate.rp])
							g.gt.won(b,b.c)
							g.sv.clear()
							break
				g.wd.enter(o_)
				if g.wd.has(13) and g.wd.hub(13)!=null and not g.won and st>=Gates.REC[6]*g.fn.press()*1.05:
					print("%5.1f min  THRONE strength %d"%[g.T/60,st])
					g.rv.fallen()
			lap.call("gates")
			# a garrison that shrinks without being beaten is a fault somewhere
			for i in g.wd.W.keys():
				if not g.fn.camped(i):
					continue
				var L_=g.wr.gars(i)
				var now_=[int(g.fn.garrison(i)),L_.size(),snappedf(float(g.areas[i].get("wm",0.0)),.01),int(g.areas[i].get("gf",0)),snappedf(L_[0].get_meta("hk",0.0),.01) if L_.size()>0 else 0,g.tier_()]
				var was_=gd_.get(i)
				gd_[i]=now_
				if was_!=null and now_[0]<was_[0]*.8:
					print("%5.1f min  DROP %s %s -> %s (hp, ships, region, full, tough, tier)"%[g.T/60,Data.AREAS[i].name,was_,now_])
			for q in [["2nd galaxy",g.gals_reached()>=2],["3rd galaxy",g.gals_reached()>=3],["4th galaxy",g.gals_reached()>=4],["5th galaxy",g.gals_reached()>=5]]+[0,1,2,3].map(func(k): return ["galaxy %d held"%k,g.gal_done(k)]):
				if q[1] and not mk.has(q[0]) and q[0].ends_with("galaxy") and OS.has_environment("TS_OUT"):
					# a save to start again from
					g.save()
					DirAccess.copy_absolute(ProjectSettings.globalize_path(g.SAVE),OS.get_environment("TS_OUT")+"/at_%s.json"%q[0].left(1))
				if q[1] and not mk.has(q[0]):
					mk[q[0]]=g.T
					print("%5.1f min  ** %s  bubbles %d planets %d jobs %d research %d" %[g.T/60,q[0],g.total_bubbles(),g.rl.owned(),g.rl.sites.reduce(func(x,y): return x+g.rl.built(y).size(),0),g.tech.size()])
			if g.T>nlog:
				var fg=[]
				for k in Data.K:
					if not k in Data.BAR:
						fg.append("%s %d/%d %+.1f"%[k,g.res[k],g.ind.room.get(k,0.0),g.rate.get(k,0.0)])
				var ln={}
				for c in g.wd.bubbles():
					if c.line>0:
						ln[g.ind.lines(c)[c.line].n]=ln.get(g.ind.lines(c)[c.line].n,0)+1
				var wl=g.wd.bubbles().filter(func(c): return g.ind.wants(c).size()>0)
				print("%5.1f min  GOODS %s | lines %s | wanting %d content %d | sites %d | levels %s"%[g.T/60,", ".join(fg),ln,wl.size(),wl.filter(func(c): return g.ind.content(c)).size(),g.wd.bubbles().filter(func(c): return not c.need.is_empty()).size(),str(range(1,11).map(func(q): return g.wd.bubbles().filter(func(c): return c.level==q).size()))])
				var bg=[]
				for k in Data.BAR:
					bg.append("%s %d/%d %+.1f"%[k,g.res[k],minf(9e8,g.ind.room.get(k,9e8)),g.rate.get(k,0.0)])
				var fr=Data.SHIP.frigate.cost
				print("%5.1f min  BASICS %s | kinds %s | yards %d queued %d hulls %d/%d frigate lacks %s"%[g.T/60,", ".join(bg),str(Data.SPECIAL.map(func(q): return q.left(3)+str(g.wd.bubbles().filter(func(c): return c.kind==q).size()))),g.wd.bubbles().filter(func(c): return c.kind=="shipyard").size(),g.wd.bubbles().reduce(func(x,c): return x+c.queue.size(),0),g.hulls(),g.hull_max(),fr.keys().filter(func(q): return g.res[q]<fr[q])])
				var wq=g.cur
				var why_=[]
				for a in g.wd.W.keys():
					if a==0 or g.wd.hub(a)==null:
						continue
					g.wd.enter(a)
					var hb=g.wd.hub(a)
					why_.append("%s lv%d %d/%d supplied %s did %s up lacks %s wants '%s' dist %s build lacks %s"%[Data.AREAS[a].name,hb.level,g.slots(hb),g.slot_max(hb),g.wd.supplied(a),did,g.up_cost(hb).keys().filter(func(k): return g.res.get(k,0.0)<g.up_cost(hb)[k]),g.ind.grow_why(hb),g.gr.dist_open(hb),g.build_cost(Data.place(a).kinds[0]).keys().filter(func(k): return g.res.get(k,0.0)<g.build_cost(Data.place(a).kinds[0])[k])])
				g.wd.enter(wq)
				for w in why_.slice(0,4):
					print("%5.1f min  OUTPOST %s"%[g.T/60,w])
				for k in g.ind.cx:
					print("%5.1f min  CROSSING %s %d%% still needs %s"%[g.T/60,k,int(100*g.ind.ready(k)),g.ind.cx[k].need])
			if g.T>nlog and told_.size()>0:
				var top=func(D,n):
					var K=D.keys()
					K.sort_custom(func(x,y): return D[x]>D[y])
					return ", ".join(K.slice(0,n).map(func(k): return "%s %d"%[k,D[k]]))
				print("%5.1f min  CARD minutes each has been up in this galaxy: %s"%[g.T/60,top.call(told_[told_.keys()[-1]],9)])
				print("%5.1f min  SAID most: %s"%[g.T/60,top.call(said_,9)])
			if g.T>nlog:
				nlog=g.T+1200
				var st2=g.hud.strength(g.wd.fleet())
				print("%5.1f min  bubbles %d  str %d cap %d/%d  cr %d %+.1f  metal %d %+.1f  rp %d %+.1f  hull %+.2f  blds %d  tech %s  picks %d"%[g.T/60,g.total_bubbles(),st2,g.cap_used(),g.cap_max(),g.res.cr,g.rate.cr,g.res.metal,g.rate.metal,g.res.rp,g.rate.rp,g.rate.hull,g.wd.bubbles().reduce(func(x,c): return x+c.blds.size(),0),g.tech.size(),g.gr.pick.size()])
				print("%5.1f min  BOOKS %s"%[g.T/60,books_line()])
		print("end ",int(g.T/60)," min won ",g.won," ",mk)
		print("DONE")
	if "old" in want:
		# a save from every past version has to load. OLD=v3 tries just that one; OLD=mine leaves whatever is in the save slot
		g.hud.menu(false)
		for v in (OS.get_environment("OLD").split(",") if OS.has_environment("OLD") else ["v1","v2","v3","v4","v5","v7"]):
			if v=="mine":
				break
			var to=ProjectSettings.globalize_path(g.SAVE)
			DirAccess.make_dir_recursive_absolute(to.get_base_dir())
			var er=DirAccess.copy_absolute(ProjectSettings.globalize_path(saves_().path_join("oldsave_%s.json"%v)),to)
			g.load_game()
			g.hud.refresh()
			run(2)
			print("OLD ",v," copied ",er==OK," bubbles ",g.mine().size()," places ",g.eco.won_n()," ships ",g.ships.size()," founder ",g.founder.get("name","-"))
		g.load_game()
		g.hud.refresh()
		run(3)
		await shot("old")
		print("old save: bubbles ",g.mine().size()," areas ",g.eco.won_n()," cur ",g.cur," fleet ",g.ships.filter(func(s): return s.side==0).map(func(s): return s.cls.left(3)+str(s.parts.size()))," berths ",g.cap_used(),"/",g.cap_max()," red ",g.nem_cities().size()," gates open ",g.gt.st.size()," here ",g.gt.sleepers.map(func(b): return b.kind)," rival ",int(g.rv.P)," res ",g.RESLINE())
		run(90)
		g.save()
		g.load_game()
		run(2)
		print("old save again ",g.mine().size()," ",g.ships.size())
		for i in 14:
			if g.areas[i].won and i!=g.cur:
				g.arrive(i,g.fleet_for("all"),false)
				run(3)
				print("old save visit ",g.A_().name," bubbles ",g.mine().size()," ships ",g.ships.size()," red ",g.nem_cities().size()," gates ",g.gt.sleepers.size())
				break
	if "founder" in want:
		for i_ in 4:
			g.hud.pickf={look=i_,background=0,personality=0,asset=0,contact=0,speciality=0,complication=0,family=0}
			g.hud.founder_screen()
			await shot("f%d"%i_)
		g.hud.begin()
		run(2)
		print("founder ",g.founder)
		g.crew.rusk=1
		g.ev={e=People.EVENTS.filter(func(e): return e.id=="merchant")[0],c=g.mine()[0],done=""}
		g.hud.show_event()
		await shot("rusk")
		g.choose(2)
		await shot("rusk2")
		g.close_event()
		g.hud.show_panel("crew")
		await shot("people")
		g.hud.show_panel("build")
		g.ev_t=0
		g.event_tick(1)
		g.bd.open(g.bd.items[-1].id)
		await shot("event")
		for i in g.ev.e.o.size():
			if not g.ev.e.o[i].has("crew") and g.ev.done=="":
				g.choose(i)
		await shot("event2")
		g.close_event()
		var n=0
		for k in Data.CREW:
			g.crew[k]=1
		for e in People.EVENTS:
			for i in e.o.size():
				for k in Data.RES:
					g.res[k]=900.0
				g.ev={e=e,c=g.mine()[0],done=""}
				g.choose(i)
				n+=1
				if g.ev.done=="":
					print("EMPTY ",e.id)
		print("event choices run ",n)
		g.close_event()
		g.hud.show_panel("crew")
		g.focus(g.mine()[0],20)
		g.ct_g=Vector3(0,-2.4,4)
		settle()
		run(6)
		await shot("talk")
		g.save()
		g.load_game()
		print("gov ",g.mine()[0].gov," ",g.founder.name)
	if "zoom" in want:
		g.hud.menu(false)
		g.late_game()
		run(2)
		g.hud.toasts=[]
		g.ev_t=9e9
		g.hud.refresh()
		for q in [["z1",700],["z2",5000],["z3",22000],["z4",9e4],["z5",5e5],["z6",2.4e6],["z7",8.6e6],["z8",6e7],["z9",2.4e8],["z10",8.8e8],["z11",2.2e9],["z12",1.05e10],["z13",4e10],["z14",1.0e11],["z15",2e11],["z16",4.2e11]]:
			g.cd=q[1]
			g.cd_g=q[1]
			g.cp_g=.62
			g.cpitch=.62
			g._process(.01)
			await shot(q[0],2)
		g.jump(2)
		settle()
		run(.1)
		var s=g.rl.nodes(0)[0]
		var w=g.cam.unproject_position(g.cosmos.world(1,s.p))
		g.pick_site(w)
		print("picked ",g.sel_site.name if g.sel_site else null)
		g.cd_g=5e11
		g.cd=4.2e11
		run(1)
		print("loop cd ",g.cd)

	if "look" in want:
		g.hud.pickf={look=1,background=1,personality=2,asset=0,contact=3,speciality=1,complication=1,family=2}
		g.hud.pickd=2
		g.hud.founder_screen()
		await shot("L1")
		g.hud.begin()
		run(2)
		await get_tree().create_timer(.4).timeout
		await shot("L2")
		g.bd.add("event",Rival.LETTER,g.mine()[0],900.0)
		g.bd.open(g.bd.items[-1].id)
		await get_tree().create_timer(.3).timeout
		await shot("L3")
		g.choose(0)
		g.close_event()
		var d=g.signals.filter(func(s): return s.type=="derelict")[0]
		d.seen=true
		g.bd.report(d,g.ships[0])
		g.bd.open(g.bd.items[-1].id)
		await get_tree().create_timer(.3).timeout
		await shot("L4")
		g.choose(1)
		print("tow ",g.ships.filter(func(s): return s.side==0).map(func(s): return [s.title,s.order,int(s.hp)]))
		g.close_event()
		g.hud.show_panel("research")
		await get_tree().create_timer(.3).timeout
		await shot("L5")
		g.hud.show_panel("crew")
		await get_tree().create_timer(.3).timeout
		await shot("L6")
		for k in ["iona","mara","rusk"]:
			g.crew[k]=3
			g.gr.xp[k]=200.0
			g.gr.perk[k]=[]
		g.hud.refresh()
		await get_tree().create_timer(.3).timeout
		await shot("L7")
		g.hud.show_panel("")
		var b=g.gt.sleepers[0]
		g.follow=null
		g.ct_g=b.c
		g.cd_g=130
		g.cp_g=.3
		settle()
		run(1)
		await shot("L8")
	if "soak" in want:
		seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 1)
		g.hud.menu(false)
		g.diff=int(OS.get_environment("DIFF")) if OS.has_environment("DIFF") else 1
		g.new_game({name="Elias Vale",look="elias",mods={},contact="iona"})
		frontier() if OS.has_environment("LATE") else null
		g.pace=.55
		var ord=["mining","foundry","energy","ice","farm","shipyard","research","garden","military"]
		var H=g.hg
		g.set_meta("dbg",{})
		var mins=float(OS.get_environment("MIN")) if OS.has_environment("MIN") else 60.0
		var nl=g.T
		mins+=g.T/60.0
		if OS.has_environment("KEEP"):
			g.op.v.keep_n=0.0
			g.op.v.keep_t=.5
		while g.T<mins*60.0 and not g.won:
			if not OS.has_environment("NOFRAMES"):
				await get_tree().process_frame
			if int(g.T)%600<4:
				print("asleep ",g.wd.Z.keys()," awake ",g.wd.W.keys()," objects ",Performance.get_monitor(Performance.OBJECT_COUNT)," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," orphans ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," mem ",int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0))
			run(4)
			g.res.merge({cr=g.res.cr+14,metal=g.res.metal+9,circuits=g.res.circuits+2,hull=g.res.hull+5,crystal=g.res.crystal+3,energy=g.res.energy+4,rp=g.res.rp+3,ammo=g.res.ammo+3},true)
			if g.mine().is_empty():
				g.wd.look(0)
			choose_all()
			var m=g.mine()
			var hh=m[0]
			if g.bj.offer!=null and g.gt.f==null:
				print("%d big job: %s, %d against %d"%[g.T/60,g.bj.title(g.bj.offer),g.bj.budget(),g.hud.strength(g.wd.fleet().filter(func(x): return not x.cls in Data.CIV and x.drone==null))])
				g.bj.take()
			if g.bj.on!=null:
				var bw=g.bj.where()
				if bw!=null:
					var aw=g.all_ships().filter(func(s): return g.valid(s) and s.side==0 and g.warship(s) and s.order=="idle" and s.ar!=bw[0] and s.way.is_empty())
					if aw.size()>0:
						g.wd.send(aw,bw[0],bw[1])
				if bw!=null:
					for s in g.all_ships():
						if g.valid(s) and s.side==0 and g.warship(s) and s.order=="idle" and s.ar==bw[0] and s.position.distance_to(bw[1])>50.0:
							s.order="move"
							s.goal=bw[1]+Vector3(randf_range(-25,25),9,randf_range(-25,25))
			if g.bj.total()+g.bj.lost!=int(g.get_meta("bjn",0)):
				g.set_meta("bjn",g.bj.total()+g.bj.lost)
				print("%d big jobs so far: won %s lost %d"%[g.T/60,str(g.bj.done),g.bj.lost])
			if g.ev==null and g.bd.items.size()>0:
				g.bd.open(g.bd.items[0].id)
			if g.ev and g.ev.done=="":
				for i in g.ev.e.o.size():
					var o=g.ev.e.o[i]
					if g.ev.done=="" and not (o.has("crew") and not g.crew.has(o.crew)) and not (o.has("c") and not g.can(o.c)):
						g.choose(i)
			if g.ev:
				g.close_event()
			auto_research()
			var have=g.specialists(hh).map(func(c): return c.kind)
			var miss=ord.filter(func(k): return not k in have)
			if miss.size()>0 and g.can(g.build_cost(miss[0])):
				g.build(miss[0],hh)
			for c in m:
				if c.dead and c.fix<=0:
					g.relight(c)
				elif c.hp<c.maxhp*.9:
					g.patch(c)
				elif c.level<4 and have.size()>=8 and g.can(g.up_cost(c)):
					g.upgrade(c)
			if int(g.T)%40<5:
				auto_lines()
			for l in g.rd2.broken():
				g.rd2.fix(l)
			for k in ["miner","salvager"]:
				if have.has("shipyard") and g.ships.filter(func(x): return x.cls==k and x.side==0).size()<1 and m.all(func(c): return c.queue.is_empty()):
					g.order_ship(k)
			for k in ["cruiser","frigate","corvette"]:
				if have.has("shipyard") and g.cap_used()+Data.SHIP[k].cap<=g.cap_max() and g.can(Data.SHIP[k].cost) and (not Data.SHIP[k].has("tech") or g.tech.has(Data.SHIP[k].tech)):
					g.order_ship(k)
			for q in H.lost.duplicate():
				if q.has("need"):
					H.rebuild(q)
			if H.stash.size()>25:
				H.clear_spares()
			var W=g.all_ships().filter(func(x): return x.side==0 and Hangar.SLOTS.has(x.cls) and x.drone==null)
			for s in W:
				if s.hp<s.maxhp*.6 and s.order!="repair" and g.gt.f==null:
					g.send_repair(s)
				if g.docked_near(s):
					for i in s.parts.size():
						var b=H.best_for(s,i)
						if b.size()>0 and (s.parts[i]==null or H.score(b[0])>H.score(s.parts[i])+.02):
							H.fit(s,i,b[0])
				if g.docked_near(s) and Hangar.NEXT.has(s.cls) and H.grow_why(s,Hangar.NEXT[s.cls][0])=="" and g.can(H.grow_cost(s,Hangar.NEXT[s.cls][0])) and s.order=="idle":
					H.grow(s,Hangar.NEXT[s.cls][0])
					break
			if H.queue.is_empty() and have.has("shipyard"):
				var sl=Hangar.SNAME.keys().pick_random()
				H.craft(sl,Hangar.KIND[sl].keys().pick_random(),H.top_tier())
			var fl=g.fleet_for("all").filter(func(s): return s.order=="idle" and s.hp>s.maxhp*.6)
			var sg=g.signals.filter(func(q): return q.seen and not q.done and not q.get("held",false))
			if fl.size()>0 and sg.size()>0 and randf()<.4:
				var q=sg.pick_random()
				if q.type=="raiders":
					if fl.size()>1:
						g.survey(fl,q)
				else:
					g.survey([fl.pick_random()],q)
			if fl.size()>0 and g.sv.wrecks.size()>0 and randf()<.3:
				g.hud.strip_near(g.sv.wrecks.pick_random())
			var FA=g.all_ships().filter(func(x): return x.side==0 and Hangar.SLOTS.has(x.cls) and x.drone==null)
			var st=g.hud.strength(FA)
			var goals=[]
			for a in g.wd.W.keys():
				for q in (g.portals if a==g.cur else g.wd.W[a].portals):
					if not g.wd.has(q.to) and not Data.lane(a,q.to) and Data.AREAS[q.to].t>=Data.AREAS[a].t:
						goals.append([g.gt.rec(a,q.to),a,q.to])
					elif g.wd.has(q.to) and g.wd.found_why(q.to)=="" and g.can(g.wd.found_cost(q.to)):
						g.wd.found(q.to)
						print("%d colony to %d"%[g.T/60,q.to])
			goals.sort_custom(func(x,y): return x[0]<y[0])
			if Data.big and g.gt.f==null and g.T>float(g.get_meta("fsent",0.0)):
				# the front: go where it's being attacked, else to the weakest garrison it can beat
				var to_=-1
				if g.fn.on!=null:
					to_=int(g.fn.on.i)
				else:
					var bv=st/1.4
					for a in g.wd.all():
						var gv=g.fn.garrison(a)
						if gv>0.0 and gv<bv:
							bv=gv
							to_=a
				if to_>=0:
					g.set_meta("fsent",g.T+120.0)
					g.wd.send(FA.filter(func(x): return x.ar!=to_ and x.order!="repair"),to_,Vector3(0,6,40))
			var fk="%d held %d fell %d known %d"%[g.fn.ground(),g.fn.beaten,g.fn.fell,g.wd.all().size()]
			if fk!=str(g.get_meta("fk","")):
				g.set_meta("fk",fk)
				print("%d front: ground %s"%[g.T/60,fk])
			for a in g.areas.size():
				if g.fn.open_role(a):
					g.fn.set_role(a,Front.ROLE.keys()[a%5])
			if g.gt.f==null:
				if goals.size()>0 and st>goals[0][0]*1.15 and FA.filter(func(x): return x.hp>x.maxhp*.6).size()>=FA.size()*.7:
					var G=goals[0]
					if FA.filter(func(x): return x.ar==G[1]).size()>=FA.size()*.8:
						g.wd.look(G[1])
						print("%d challenge %s from %d to %d str %d rec %d"%[g.T/60,g.gt.holder(G[1],G[2]),G[1],G[2],st,G[0]])
						g.gt.challenge(G[2])
					elif g.T>g.get_meta("sent",0.0):
						g.set_meta("sent",g.T+90.0)
						g.wd.send(FA.filter(func(x): return x.ar!=G[1] and x.order!="repair"),G[1],null)
				if g.gt.f==null and int(g.T/30)%3==0:
					var hb=g.wd.W.keys().filter(func(a): return g.wd.hub(a)!=null)
					g.wd.look(hb.pick_random())
				elif g.gt.f==null:
					g.wd.look(0)
			if g.gt.f!=null:
				for s in W:
					if s.order in ["idle","attack"] and (s.tgt==null or not is_instance_valid(s.tgt)):
						var T=g.gt.f.parts.filter(func(x): return g.valid(x) and x.res>0 and not x.cloak)
						if T.size()>0:
							T.sort_custom(func(a,b): return a.position.distance_to(s.position)<b.position.distance_to(s.position))
							s.tgt=T[0]
							s.order="attack"
							s.goal=null
					elif g.gt.f.kind=="unheard":
						s.order="move"
						s.goal=g.gt.f.c+Vector3(randf_range(-70,70),0,randf_range(-70,70))
			if int(g.T/4)%4==0:
				var R=g.rl
				auto_planets(false)
				pass
				pass
				pass
				if R.sun<5 and R.sun_t<=0 and g.can(R.sun_cost()) and randf()<.2:
					R.build_sun()
				if R.belt<5 and g.can(R.belt_cost()) and randf()<.2:
					R.build_belt()
			if g.T>nl:
				nl=g.T+300
				var t0=Time.get_ticks_usec()
				run(1)
				print("   planets ",g.rl.owned()," jobs ",g.rl.sites.reduce(func(a,q): return a+g.rl.built(q).size(),0)," sun ",g.rl.sun," belt ",g.rl.belt," galaxies ",g.gals_reached())
				print("%3d min A%d bub %d ships %s str %d cap %d/%d kills %d lost %d wr %d stash %d hands %d jobs %d dead %d cut %d rival %d/%d %s ms %.2f"%[g.T/60,g.cur,m.size(),W.map(func(s): return s.cls.left(3)),st,g.cap_used(),g.cap_max(),g.stats_.kills,g.stats_.lost,g.sv.wrecks.size(),H.stash.size(),H.hands,g.jb.step(),m.filter(func(c): return c.dead).size(),g.rd2.broken().size(),g.rv.P,g.rv.held.size(),g.crew.keys(),(Time.get_ticks_usec()-t0)/10000.0])
		if OS.has_environment("ORPH"):
			print_orphan_nodes()
		var Q=g.get_meta("dbg")
		var QK=Q.keys()
		QK.sort_custom(func(a,b): return Q[a]>Q[b])
		for k in QK.slice(0,26):
			print("loss ",Q[k]," ",k)
		g.save()
		var a=[g.mine().size(),g.ships.filter(func(s): return s.side==0).size(),H.stash.size(),g.sv.wrecks.size(),g.links.size(),g.gt.st.size(),int(g.rv.P)]
		g.load_game()
		print("save ",a," load ",[g.mine().size(),g.ships.filter(func(s): return s.side==0).size(),H.stash.size(),g.sv.wrecks.size(),g.links.size(),g.gt.st.size(),int(g.rv.P)])
		for j in g.journal.slice(0,40):
			print("   %d:%02d %s"%[int(j.t)/60,int(j.t)%60,j.s])
	if "v6b" in want:
		g.hud.menu(false)
		g.late_game()
		run(1)
		var h=g.mine()[0]
		var L=g.rd2.of(h)
		for i in L.size():
			for k in i%3:
				L[i].lv=mini(3,L[i].lv+1)
			g.rd2.look(L[i])
		g.rd2.hit(L[1],99999,null)
		g.hud.toasts=[]
		g.focus(h,95)
		g.follow=null
		g.cp_g=.55
		settle()
		run(2)
		g.hud.toasts=[]
		g.hud.show_panel("missions")
		await get_tree().create_timer(.3).timeout
		await shot("c1")
		g.sel_city=g.rd2.other(L[2],h)
		g.hud.show_panel("city")
		await get_tree().create_timer(.3).timeout
		await shot("c2")
		g.hud.show_panel("fleet")
		await get_tree().create_timer(.3).timeout
		await shot("c3")
		g.hud.hship=g.ships.filter(func(s): return s.cls=="flagship")[0]
		g.hud.refresh()
		await get_tree().create_timer(.3).timeout
		await shot("c4")
		g.hud.hship=null
		g.hud.ftab="shop"
		g.hud.wtier=4
		g.hud.refresh()
		await get_tree().create_timer(.3).timeout
		g.hud.side.get_child(0).get_node("S").scroll_vertical=800
		await shot("c5")
		g.hud.show_panel("paths")
		await get_tree().create_timer(.3).timeout
		await shot("c6")
		g.rv.met=true
		g.rv.posts={}
		g.rv.posts[0]={left=200.0,n=3}
		g.rv.show_post()
		g.rv.target=0
		g.rv.strength_=9000
		g.rv.t=1.0
		run(3)
		g.hud.toasts=[]
		g.hud.show_panel("missions")
		g.focus(h,150)
		g.ct_g=g.rv.posts[0].b.c
		g.follow=null
		g.cd_g=100
		g.cp_g=.25
		settle()
		run(.4)
		await get_tree().create_timer(.3).timeout
		await shot("c7")
		print("wave ships ",g.rv.ships_().size()," here ",g.rv.here)
		run(90)
		print("after 90s ",g.rv.ships_().size()," wrecks ",g.sv.wrecks.size()," mine ",g.ships.filter(func(s): return s.side==0 and not s.cls in Data.CIV).size()," lost ",g.hg.lost.size()," posts ",g.rv.posts.size()," stash ",g.hg.stash.size())
		g.hud.toasts=[]
		await shot("c8")
		g.save()
		g.load_game()
		run(2)
		print("loaded ",g.mine().size()," ",g.ships.size()," gates ",g.gt.sleepers.size()," posts ",g.rv.posts)
	if "fly" in want:
		g.hud.menu(false)
		g.late_game()
		run(1)
		g.hud.toasts=[]
		g.hud.show_panel("")
		var F_=g.fl
		for k in (["corvette","scout","cruiser"] if not OS.has_environment("ONE") else [OS.get_environment("ONE")]):
			var w=g.ships.filter(func(s): return s.cls==k and s.side==0)[0]
			w.position=Vector3(30,6,70)
			w.rotation=Vector3(0,2.6,0)
			g.enter_pilot(w)
			g.throttle=1.0
			g.hud.test_mouse=Vector2(.5,-.1)
			var y0=F_.ay
			run(1.0,.033)
			var lag=wrapf(F_.ay-atan2(w.basis.z.x,w.basis.z.z),-PI,PI)
			g.hud.test_mouse=Vector2.ZERO
			var tt=0.0
			while absf(wrapf(F_.ay-atan2(w.basis.z.x,w.basis.z.z),-PI,PI))>.03 and tt<9:
				run(.033,.033)
				tt+=.033
			run(2,.033)
			print(k," looked ",snappedf(F_.ay-y0,.01)," lag ",snappedf(lag,.01)," caught up in ",snappedf(tt,.01)," speed ",snappedf(w.vel.length(),.1)," top ",snappedf(F_.top(),.1))
			g.hud.toasts=[]
			await shot("fly_"+k)
			# a fight, aiming the way a person would: at the lead mark, not perfectly
			var E_=[]
			for i in 4:
				var e=g.add_ship("corvette" if i%2 else "fighter",2,w.position+w.basis.z*(40+i*9)+w.basis.x*(i*6-9))
				e.tgt=w
				e.order="attack"
				E_.append(e)
			g.hud.test_fire=true
			var t1=0.0
			var h0=w.hp+w.sh
			while E_.any(func(e): return is_instance_valid(e) and e.hp>0) and t1<60.0 and g.pilot!=null:
				if g.lock!=null and is_instance_valid(g.lock):
					var to=(F_.lead(g.lock)-w.position).normalized()
					var ey=wrapf(atan2(to.x,to.z)-F_.ay,-PI,PI)
					var ep=asin(to.y)-F_.ap
					F_.ay+=ey*.12+randf_range(-.02,.02)
					F_.ap+=ep*.12+randf_range(-.02,.02)
				elif E_.any(func(e): return is_instance_valid(e) and e.hp>0):
					var e=E_.filter(func(x): return is_instance_valid(x) and x.hp>0)[0]
					var to=(e.position-w.position).normalized()
					F_.ay+=wrapf(atan2(to.x,to.z)-F_.ay,-PI,PI)*.08
					F_.ap+=(asin(to.y)-F_.ap)*.08
				g.throttle=.5
				run(.033,.033)
				t1+=.033
				if fmod(t1,9.0)<.033:
					F_.special()
				if t1>1.6 and t1<1.634:
					g.hud.toasts=[]
					await shot("fight_"+k)
			print("   four raiders in ",snappedf(t1,.1)," s, cost ",int(h0-w.hp-w.sh)," of ",int(h0))
			g.hud.test_fire=false
			for e in E_:
				if is_instance_valid(e):
					g.ships.erase(e)
					e.queue_free()
			if g.pilot!=null:
				g.leave_pilot()
		var w=g.ships.filter(func(s): return s.cls=="scout" and s.side==0)[0]
		w.hp=w.maxhp
		g.enter_pilot(w)
		F_.dodge(1.0)
		run(.2,.033)
		await shot("fly_roll")
		F_.goal={p=g.portals[0].pos,n="the gate",r=11.0}
		var t2=0.0
		while F_.goal!=null and t2<90:
			run(.05,.033)
			t2+=.05
		print("autopilot arrived after ",snappedf(t2,.1)," distance ",w.position.distance_to(g.portals[0].pos))
		w.position=F_.rings[0].position-F_.rings[0].basis.z*-20.0
		g.hud.test_mouse=Vector2.ZERO
		var t3=0.0
		while (F_.run!=null or F_.best.is_empty()) and t3<200:
			var n=F_.rings[0 if F_.run==null else F_.run.i%13]
			var to=(n.position-w.position).normalized()
			F_.ay+=wrapf(atan2(to.x,to.z)-F_.ay,-PI,PI)*.2
			F_.ap+=(asin(to.y)-F_.ap)*.2
			g.throttle=1.0 if w.global_basis.orthonormalized().z.dot(to)>.9 else .3
			run(.033,.033)
			t3+=.033
			if t3>12 and t3<12.034:
				g.hud.toasts=[]
				await shot("fly_run")
		print("run ",F_.best," medals ",F_.medals(0)," took ",t3)
		for k in F_.SPEC:
			var q=g.add_ship(k,0,Vector3(200,40,0))
			g.enter_pilot(q)
			g.lock=null
			F_.special()
			run(.3)
			g.leave_pilot()
			g.ships.erase(q)
			q.queue_free()
		g.enter_pilot(w)
		var t0=Time.get_ticks_usec()
		run(3,.033)
		print("ms ",(Time.get_ticks_usec()-t0)/90000.0)
	if "bwar" in want:
		g.hud.menu(false)
		g.set_process(false)
		g.hud.set_process(false)
		g.hud.set_physics_process(false)
		g.diff=int(OS.get_environment("DIFF")) if OS.has_environment("DIFF") else 1
		var FL={1:[["corvette",1],["corvette",1],["corvette",1]],2:[["frigate",2],["corvette",2],["corvette",2]],3:[["cruiser",3],["frigate",3],["frigate",2]],4:[["cruiser",4],["cruiser",3],["frigate",4],["frigate",3]],5:[["flagship",5],["cruiser",4],["cruiser",4]],6:[["flagship",5],["cruiser",5],["cruiser",5],["frigate",5]]}
		var only=OS.get_environment("STEP").split(",") if OS.has_environment("STEP") else ["1","2","3","4","5","6"]
		for n in only:
			for k in (Gates.ORDER if n!="6" else ["throne"]).filter(func(x): return not OS.has_environment("BOSS") or x==OS.get_environment("BOSS")):
				var out=[]
				for rep in int(OS.get_environment("REP")) if OS.has_environment("REP") else 1:
					g.new_game({})
					kit(int(n),[0,1,2,3,3,4,5][int(n)])
					g.ev_t=9e9
					g.party=9e9
					g.nest_t=9e9
					g.rv.P=0
					g.gr.retreat=false
					for s in g.signals:
						s.done=true
					g.gt.clear()
					for s in g.ships.duplicate():
						if s.side!=0:
							g.ships.erase(s)
							s.queue_free()
					var b=g.gt.wake_body(k,"0-1",int(n),Vector3(-230,10,-60),g.portals[0])
					var L=[g.ships[0]]
					for q in FL[int(n)]:
						var s=g.add_ship(q[0],0,b.c+Vector3(80+randf()*14,0,30+L.size()*12))
						s.parts=g.hg.standard(q[0],q[1])
						for x in s.parts.size():
							if s.parts[x]==null:
								s.parts[x]=g.hg.make("special",["computer","drones","jammer","quarters"].pick_random(),q[1])
						s.crew=g.hg.need(s)
						g.apply_ship(s)
						s.hp=s.maxhp
						s.sh=s.maxsh
						L.append(s)
					var st=0.0
					for s in L:
						st+=s.maxhp+s.maxsh
					var gi=0
					while g.hud.strength(L)<Gates.REC[int(n)]*1.02 and gi<9:
						var q=FL[int(n)][gi%FL[int(n)].size()]
						gi+=1
						var s=g.add_ship(q[0],0,b.c+Vector3(80+randf()*14,0,30+L.size()*12))
						s.parts=g.hg.standard(q[0],q[1])
						for x in s.parts.size():
							if s.parts[x]==null:
								s.parts[x]=g.hg.make("special",["computer","drones","jammer","quarters"].pick_random(),q[1])
						s.crew=g.hg.need(s)
						g.apply_ship(s)
						s.hp=s.maxhp
						s.sh=s.maxsh
						L.append(s)
					st=0.0
					var g_str=g.hud.strength(L)
					for s in L:
						st+=s.maxhp+s.maxsh
					var el=0.0
					while el<300 and b in g.gt.sleepers and L.any(func(s): return g.valid(s) and s.cls!="scout"):
						for s in L:
							if g.valid(s) and s.cls!="scout":
								var T=b.parts.filter(func(x): return g.valid(x) and not x.cloak and x.res>0.0 and not x.get_meta("out",false))
								var pr={lamp=0,heart=0,copy=0,add=0,loose=1,voice=1,rib=1,tail=1,port=1,star=1,rose=1,ghost=3,gun=1,engine=2,core=2}
								T.sort_custom(func(x,y): return pr[x.role]*60+x.position.distance_to(s.position)<pr[y.role]*60+y.position.distance_to(s.position))
								if T.is_empty():
									s.tgt=null
									s.order="move"
									s.goal=b.c+Vector3(cos(el*.12+s.size()),.0,sin(el*.12+s.size()))*55.0
								elif s.order!="attack" or not is_instance_valid(s.tgt) or s.tgt==null:
									s.tgt=T[0]
									s.order="attack"
									s.goal=null
						for i in 20:
							g._process(.1)
						el+=2.0
					var left=0.0
					for s in L:
						if g.valid(s):
							left+=s.maxhp*.0+s.hp+s.sh
					out.append("%s %ds %d%%"%["WIN" if not b in g.gt.sleepers else "lost(%d%%)"%(100*g.gt.left(b)),el,100*left/st])
					if rep==0:
						out.push_front("str %d rec %d ships %d"%[g_str,Gates.REC[int(n)],L.size()])
				print("S",n," %-10s "%k,out)
	if "dbg" in want:
		g.hud.menu(false)
		g.diff=1
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"})
		run(5)
		g.res.merge({cr=9000.0,metal=3000.0,crystal=900.0,circuits=700.0,hull=900.0,energy=900.0,ammo=400.0,food=400.0,water=400.0,rp=900.0,ore=300.0},true)
		for k in ["mining","foundry","farm","ice","energy","shipyard","research"]:
			g.build(k)
		run(12)
		for k in ["corvette","corvette","salvager","miner"]:
			g.order_ship(k)
			print(k," cap ",g.cap_used(),"/",g.cap_max()," q ",g.mine().map(func(c): return c.queue.size()))
		for i in 6:
			var t0=Time.get_ticks_usec()
			run(10)
			print(int(g.T)," ms/step %.2f"%((Time.get_ticks_usec()-t0)/100000.0)," ",g.ships.filter(func(s): return s.side==0).map(func(s): return s.title+":"+s.order+" "+str(int(s.hp))))
		for j in g.journal.slice(0,12):
			print("  ",j.s)
	if "v6" in want:
		g.hud.menu(false)
		g.diff=1
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"})
		g.hud.refresh()
		run(5)
		g.hud.show_panel("missions")
		await get_tree().create_timer(.4).timeout
		await shot("a1")
		g.res.merge({cr=9000.0,metal=3000.0,crystal=900.0,circuits=700.0,hull=900.0,energy=900.0,ammo=400.0,food=400.0,water=400.0,rp=900.0,ore=300.0},true)
		for k in ["mining","foundry","farm","ice","energy","shipyard","research"]:
			g.build(k)
		run(12)
		for k in ["corvette","corvette","salvager","miner"]:
			g.order_ship(k)
		run(60)
		print("ships ",g.ships.filter(func(s): return s.side==0).map(func(s): return [s.title,s.nm,s.crew,int(s.maxhp)]))
		var c=g.ships.filter(func(s): return s.cls=="corvette" and s.side==0)[0]
		g.hg.craft("guns","cannon",1)
		g.hg.craft("special","drones",1)
		run(60)
		print("stash ",g.hg.stash.map(func(p): return g.hg.full(p)))
		g.hud.hship=c
		g.hud.hslot=0
		g.hud.show_panel("fleet")
		await get_tree().create_timer(.4).timeout
		await shot("a2")
		if g.hg.best_for(c,0).size():
			g.hg.fit(c,0,g.hg.best_for(c,0)[0])
		print("docked ",g.docked_near(c)," fitted ",g.hg.full(c.parts[0]))
		g.hud.hship=null
		g.hud.ftab="shop"
		g.hud.refresh()
		await get_tree().create_timer(.3).timeout
		await shot("a3")
		g.hud.ftab="yard"
		g.hud.refresh()
		await get_tree().create_timer(.3).timeout
		await shot("a4")
		g.sel_city=g.mine()[2]
		g.hud.show_panel("city")
		await get_tree().create_timer(.3).timeout
		await shot("a5")
		g.hud.show_panel("paths")
		g.hud.sel_area=2
		g.hud.refresh()
		await get_tree().create_timer(.3).timeout
		await shot("a6")
		g.rv.P=20
		g.rv.stage=2
		g.hud.ctab="rival"
		g.hud.show_panel("council")
		await get_tree().create_timer(.3).timeout
		await shot("a7")
		g.save()
		g.load_game()
		print("reload ",g.mine().size()," parts ",g.ships.filter(func(s): return s.nm==c.nm if is_instance_valid(c) else s.cls=="corvette").size()," gates ",g.gt.sleepers.size()," roads ",g.links.size())
	if "spare" in want:
		g.hud.menu(false)
		g.late_game()
		run(2)
		for i in 14:
			g.hg.found(g.hg.roll(1+i%3))
		var b4=g.hg.stash.size()
		var oc=g.hg.outclassed()
		var low=oc.filter(func(p): return p.q>2 or p.s=="special").size()
		g.hud.toasts=[]
		g.hud.hship=null
		g.hud.ftab="shop"
		g.hud.show_panel("fleet")
		await get_tree().create_timer(.4).timeout
		g.hud.side.get_child(0).get_node("S").scroll_vertical=9999
		run(.1)
		g.hud.toasts=[]
		await shot("sp1")
		g.hud.side.get_child(0).get_node("S").scroll_vertical=560
		run(.1)
		g.hud.toasts=[]
		await shot("sp2")
		g.hud.ftab="yard"
		g.hud.refresh()
		await get_tree().create_timer(.3).timeout
		await shot("sp3")
		var m0=g.res.metal
		g.hg.clear_spares()
		print("spares ",b4," outclassed ",oc.size()," wrongly counted ",low," after ",g.hg.stash.size()," metal +",g.res.metal-m0)
	if "world" in want:
		g.hud.menu(false)
		g.diff=1
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"})
		g.ev_t=9e9
		run(3)
		for k in Data.RES:
			g.res[k]=60000.0
		for k in ["mining","foundry","ice","energy","farm","shipyard","research","military"]:
			g.build(k)
		run(40)
		for k in 4:
			g.order_ship("corvette")
		run(60)
		var b=g.gt.for_gate(1)
		print("gate body ",b!=null," kind ",b.kind)
		for q in b.parts.duplicate():
			g.gone(q)
			q.queue_free()
		g.gt.sleepers.erase(b)
		g.gt.won(b,b.c)
		run(2)
		print("live ",g.wd.live()," view ",g.view," cur ",g.cur," A1 sig ",g.wd.W[1].signals.size()," portals ",g.wd.W[1].portals.size())
		print("found ",g.wd.found_why(1)," cost ",g.wd.found_cost(1))
		g.wd.found(1)
		run(5)
		settle()
		g.hud.toasts=[]
		await shot("w1")
		var t0=g.T
		while g.wd.hub(1)==null and g.T-t0<200:
			run(5)
		print("hub after ",g.T-t0," ",g.wd.hub(1)!=null," view ",g.view)
		run(5)
		g.wd.go_look(1)
		for i in 90:
			g._process(.05)
		print("view ",g.view," mine ",g.mine().size()," cd ",g.cd)
		for k in ["ice","research","energy","mining","farm"]:
			var r=g.build(k)
			print(k," ",r!=null)
		run(20)
		g.hud.toasts=[]
		g.hud.show_panel("build")
		settle()
		await shot("w2")
		g.hud.show_panel("paths")
		g.cd_g=2600
		g.cp_g=1.1
		g.ct_g=-g.wd.off(g.view)*.5
		for i in 80:
			g._process(.05)
		print("view at mid ",g.view)
		await shot("w3")
		g.hud.show_panel("")
		g.cd_g=60000
		for i in 80:
			g._process(.05)
		await shot("w4")
		g.wd.go_look(0)
		for i in 90:
			g._process(.05)
		var F=g.fleet_for("all")
		print("fleet ",F.size()," at ",F.map(func(q): return q.ar))
		print("sent ",g.wd.send(F,1,null))
		t0=g.T
		run(60)
		print("after 60s ",F.filter(func(q): return is_instance_valid(q)).map(func(q): return q.ar))
		var tm=Time.get_ticks_usec()
		run(300)
		print("300s in ms/step ",(Time.get_ticks_usec()-tm)/3000.0/1000.0," fed ",g.areas[1].fed," sup ",g.areas[1].sup-g.T," rates ",g.areas[1].rate.rp," conv ",g.all_ships().filter(func(q): return not q.duty.is_empty()).map(func(q): return [q.title,q.ar,q.duty]))
		print("before ",g.all_ships().map(func(s): return [s.ar,s.cls,s.order,s.duty.get("k",""),s.hp>0]))
		g.save()
		var a0=[g.wd.live().size(),g.total_bubbles(),g.all_ships().size(),g.wd.W[1].cities.size()]
		g.load_game()
		run(3)
		print("save ",a0," load ",[g.wd.live().size(),g.total_bubbles(),g.all_ships().size(),g.wd.W[1].cities.size()]," view ",g.view)
		print("after ",g.all_ships().map(func(s): return [s.ar,s.cls,s.order,s.duty.get("k",""),s.hp>0]))
		var X=Data.GAL[0].exit
		var far_=Data.GAL[1].areas[1]
		for e in [[0,X[0]],[X[0],X[1]],[X[1],far_]]:
			g.gt.st[Gates.key(e[0],e[1])]={dead=true,by=0}
			g.wd.open_area(e[1])
			g.wd.settle(e[1])
			run(3)
		print("live ",g.wd.live()," route to ",far_," is ",g.wd.route(0,far_))
		g.wd.go_look(far_)
		for i in 220:
			g._process(.05)
		print("view ",g.view," cd ",g.cd," trip ",g.wd.trip)
		await shot("w5")
		g.cd_g=3e6
		for i in 90:
			g._process(.05)
		await shot("w6")
		g.cd_g=3e8
		for i in 90:
			g._process(.05)
		await shot("w7")
		tm=Time.get_ticks_usec()
		run(60)
		print("5 areas ms/step ",(Time.get_ticks_usec()-tm)/600.0/1000.0)
	if "bay" in want:
		g.hud.menu(false)
		g.late_game()
		run(2)
		for i in 14:
			g.hg.found(g.hg.roll(1+i%5,.3))
		g.hud.toasts=[]
		var W=g.all_ships().filter(func(q): return q.title=="Wayfarer")[0]
		W.parts=[g.hg.make("guns","cannon",3,2),g.hg.make("shield","quick",3,3),g.hg.make("plate","heavy",3,1),g.hg.make("engine","gyro",3,1),g.hg.relic("lock",3)]
		g.apply_ship(W)
		g.bay.open(W)
		for i in 60:
			g._process(.05)
		g.hud.toasts=[]
		await shot("bay1")
		g.bay.step(1)
		for i in 60:
			g._process(.05)
		g.hud.toasts=[]
		await shot("bay2")
		g.hg.restage(W,1)
		g.hud.hship=W
		for i in 40:
			g._process(.05)
		g.hud.hslot=0
		for i in 40:
			g._process(.05)
		g.hud.toasts=[]
		await shot("bay3")
		g.bay.close()
		g.hud.show_panel("")
		W.position=Vector3(0,10,60)
		W.vel=Vector3.ZERO
		g.focus(W,40)
		for i in 60:
			g._process(.03)
		g.hud.toasts=[]
		await shot("bay4")
		g.hg.restage(W,2)
		var x=-60
		for k in ["dart","lancer","destroyer","tender","monitor","carrier","barge","surveyor"]:
			var s=g.add_ship(k,0,Vector3(x,30,90))
			x+=16
			s.order="idle"
		g.follow=null
		g.ct_g=Vector3(0,30,90)
		g.cd_g=78
		g.cp_g=.35
		g.cy_g=.3
		for i in 60:
			g._process(.03)
		g.hud.toasts=[]
		await shot("bay5")
	if "rocks" in want:
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}})
		g.ev_t=9e9
		g.party=9e9
		run(2)
		var kk={}
		for q in g.rx.R:
			kk[q.k]=kk.get(q.k,0)+1
		print("rocks ",g.rx.R.size()," ",kk," finds ",g.rx.R.filter(func(q): return q.find!="").size())
		var M=g.add_ship("miner",0,Vector3(20,5,20))
		var B=g.add_ship("barge",0,Vector3(-20,5,20))
		g.deps.clear()
		var r0=g.res.duplicate()
		run(240)
		print("240s: ",g.res.ore-r0.ore," ",g.res.metal-r0.metal," ",g.res.crystal-r0.crystal," touched ",g.rx.snap().size()," gone ",g.rx.R.filter(func(q): return q.left<=0).size()," miner ",M.load," barge ",B.load)
		var big_=g.rx.R.filter(func(q): return q.find!="" and q.left>0)
		print("cracking ",big_.map(func(q): return q.find))
		for q in big_:
			g.rx.take(q,q.max*.6)
		for q in g.rx.R.slice(0,12):
			g.rx.take(q,9e9)
		var n0=g.rx.R.filter(func(q): return q.left<=0).size()
		g.save()
		g.load_game()
		print("after load gone ",g.rx.R.filter(func(q): return q.left<=0).size()," was ",n0)
		g.T+=Rocks.DAY+5
		run(8)
		print("a day later gone ",g.rx.R.filter(func(q): return q.left<=0).size())
		g.cd_g=190
		g.cp_g=.45
		g.ct_g=Vector3.ZERO
		settle()
		g.hud.toasts=[]
		await shot("rk1")
		var Q=g.rx.R.filter(func(q): return q.s>2.5 and q.left>0)
		Q.sort_custom(func(a,b): return a.s>b.s)
		g.ct_g=Q[0].p
		g.cd_g=34
		var B2=g.ships.filter(func(x): return x.cls=="barge")[0]
		B2.rk_=Q[0]
		B2.position=Q[0].p+Vector3(16,3,10)
		for i in 80:
			g._process(.05)
		g.hud.toasts=[]
		await shot("rk2")
		var tm=Time.get_ticks_usec()
		run(30)
		print("ms/step ",(Time.get_ticks_usec()-tm)/300000.0)
	if "domes" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(1)
		var w=g.wayfarer()
		for st_ in [0,1,2]:
			g.hg.restage(w,st_)
			var D_=g.hg.domes(w)
			var ks=["farm","energy","military","shipyard","garden"]
			for i in D_.size():
				D_[i]=ks[i]
			g.apply_ship(w)
			w.kit=""
			w.dress(Hangar.slots(w))
			print("stage ",st_," domes ",D_," hp ",int(w.maxhp)," sh ",int(w.maxsh)," dmg ",snappedf(w.dmgk,.01)," why ",g.hg.way_why(w))
			g.bay.open(w)
			run(2.0)
			g.hud.toasts=[]
			await shot("dome%d"%st_)
			g.bay.close()
		g.focus(w,30)
		g.hud.show_panel("")
		run(2)
		await shot("dome_out")
		print("aura ",g.aura(g.ships.filter(func(x): return x.side==0 and x.cls=="cruiser")[0]))
	if "mech" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		g.res.metal=99999
		g.res.cr=99999
		g.res.circuits=9999
		var n_=0
		for c in g.mine():
			if not Data.MECHS.has(c.kind) or c.dead:
				continue
			c.level=max(c.level,5)
			g.apply_city(c)
			var o_=g.mult(c)
			g.add_mech(c)
			g.add_mech(c)
			print(c.kind," mechs ",c.mechs," mult ",snappedf(o_,.01),"->",snappedf(g.mult(c),.01))
			if n_<3 and c.kind in ["mining","military","farm"]:
				n_+=1
				g.select(c)
				g.focus(c,c.radius()*1.5)
				g.cp_g=.35
				run(3.0)
				g.hud.toasts=[]
				await shot("mech_"+c.kind)
		g.save()
		g.load_game()
		print("after load mechs ",g.mine().map(func(c): return c.mechs))
	if "lines" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		g.remake_roads()
		var done_={}
		for l in g.links:
			var k_=g.link_kind(l.a,l.b)
			if done_.has(k_) or done_.size()>=4 or l.a.owner_id!=0:
				continue
			done_[k_]=1
			var m_=l.pts[l.pts.size()/2]
			g.ct_g=m_
			g.cd_g=9.0
			g.cp_g=.5
			g.hud.show_panel("")
			run(1.5)
			g.hud.toasts=[]
			await shot("line_"+k_)
		var l0=g.links.filter(func(l): return l.a.owner_id==0 and l.a is City)[3]
		g.ct_g=l0.pts[0]+Vector3(0,.6,0)
		g.cd_g=9.0
		g.cp_g=.22
		g.cy_g=atan2((l0.pts[4]-l0.pts[0]).x,(l0.pts[4]-l0.pts[0]).z)+.6
		run(1.0)
		g.hud.toasts=[]
		await shot("door")
		print("road tier ",g.road_tier()," goods ",g.tram_data.filter(func(t): return t.get("gd",false)).size())
	if "held" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		g.res.cr=9e6
		g.res.metal=9e6
		var H_=g.gt.held(0)
		print("held ",H_," all ",g.gt.st.keys())
		if H_.size()>0:
			g.gt.set_use(H_[0],"toll")
		if H_.size()>1:
			g.gt.set_use(H_[1],"watch")
		print("toll ",g.gt.toll()," watches ",g.gt.watches())
		var c0=g.res.cr
		run(10)
		print("cr in 10s ",g.res.cr-c0)
		g.res.crystal=99999
		g.res.energy=99999
		g.gt.og_offer()
		print("old gate open ",g.gt.og_open()," income ",g.gt.og_income()," stash ",g.hg.stash.size())
		g.hud.show_panel("missions")
		run(1)
		g.hud.toasts=[]
		await shot("held")
		g.save()
		g.load_game()
		print("after load toll ",g.gt.toll())
	if "paint" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(1)
		var w=g.ships.filter(func(x): return x.side==0 and x.cls=="cruiser")[0]
		w.repaint("2f4a6e")
		w.retrim("c08a3e")
		g.bay.open(w)
		run(2.0)
		g.hud.toasts=[]
		await shot("paint")
		g.bay.close()
		g.save()
		g.load_game()
		print("trim after load ",g.ships.filter(func(x): return x.get_meta("trim","")!="").size())
	if "tour" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		var seen={}
		for c in g.cities:
			if c.owner_id!=0 or seen.has(c.shape()):
				continue
			seen[c.shape()]=1
			g.focus(c,c.radius()*2.2)
			g.cp_g=.42
			g.cy_g=.6
			g.hud.show_panel("")
			run(2.5)
			g.hud.toasts=[]
			await shot("tour_"+c.shape())
	if "march" in want:
		g.hud.menu(false)
		g.late_game()
		frontier()
		g.ev_t=9e9
		run(2)
		var to=g.portals[0].to
		for q in g.portals:
			if not g.wd.has(q.to):
				to=q.to
		if OS.has_environment("TO"):
			to=int(OS.get_environment("TO"))
		var b=g.gt.for_gate(to)
		print("gate ",to," at ",b.c)
		g.gt.challenge(to)
		for i in 12:
			run(10)
			print(i*10," on ",b.on," f ",g.gt.f!=null," open ",g.wd.has(to)," hp ",int(b.s.hp) if is_instance_valid(b.s) else -1," ",g.fleet_for("all").map(func(s): return [s.cls,s.order,int(s.position.distance_to(b.c)),int(s.position.distance_to(s.goal)) if s.goal!=null else -1]))
	if "sights" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.rebonus()
		run(3)
		for k in Data.FORMS:
			print(k," forms ",g.cities.filter(func(c): return c.kind==k and c.owner_id==0).map(func(c): return c.form))
		var S_=g.st
		print("nodes ",S_.nodes.map(func(q): return [q.k,q.p]))
		for q in S_.nodes:
			g.hud.toasts=[]
			g.hud.show_panel("")
			g.ships[0].position=q.p+Vector3(14,6,22)
			g.focus(g.ships[0])
			g.ct=q.p
			g.ct_g=q.p
			g.cd_g=q.r*4.2
			g.cd=g.cd_g
			g.follow=null
			g.cp_g=.35
			run(1.2)
			await shot("st_"+q.k)
		print("items ",g.bd.items.map(func(q): return q.e.h))
		for q in g.bd.items.duplicate():
			if q.e.id=="sight":
				g.bd.open(q.id)
				g.choose(0)
				print(g.ev.done)
				g.close_event()
		for a in 14:
			for j in 2:
				S_.found["%d:%d"%[a,j]]=j
		g.gr.recount()
		print("all ",g.gr.fx_text(S_.sum)," sets ",Sights.KIND.keys().map(func(k): return [S_.count(k),Sights.KIND[k].n.size(),Sights.KIND[k].t.size()]))
		g.hud.show_panel("journal")
		g.focus(g.cities[0],90)
		run(2)
		await shot("st_j")
		g.hud.show_panel("")
		for k in ["garden","shipyard","mining"]:
			var L=g.cities.filter(func(c): return c.kind==k and c.owner_id==0 and c.form==1)
			g.focus(L[0],26)
			g.cp_g=.6
			run(3)
			g.hud.toasts=[]
			await shot("f_"+k)
		g.save()
		var f0=g.cities.map(func(c): return c.form)
		g.load_game()
		print("same ",f0==g.cities.map(func(c): return c.form)," found ",g.st.found.size())
	if "stars" in want or "gal" in want:
		# the galaxies: a new game makes five, each with its own enemy; planets, buildings, rooms and the road between them
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}},777)
		run(1)
		print("galaxies ",Data.GAL.map(func(G): return "%s %s %s exit %s"%[G.name,G.theme,G.areas,G.exit]))
		print("gates ",Data.GATE)
		var seen={}
		for sd in [1,2,3,4,5,6]:
			Data.make(sd)
			seen[str(Data.GAL.map(func(G): return G.theme))+str(Data.GAL.map(func(G): return G.areas))]=1
		print("different maps from six seeds: ",seen.size())
		g.new_game({name="Elias Vale",look="elias",mods={}},777)
		run(1)
		g.res.merge({cr=90000.0,metal=40000.0,crystal=6000.0,circuits=4000.0,energy=9000.0,food=5000.0,water=5000.0,ammo=3000.0,hull=3000.0,rp=20000.0},true)
		for k in ["foundry","garden","ice","farm","energy","mining"]:
			g.build(k)
		run(2)
		var h=g.cities[0]
		for k in ["market_halls","laboratories","turret_battery","greenhouses"]:
			g.tech[k]=true
		print("build why ",g.bl.why(h,"market")," cost ",g.bl.cost(h,"market"))
		g.bl.build(h,"market")
		g.bl.build(h,"lab")
		g.bl.build(h,"battery")
		print("blds ",h.blds," fx ",g.gr.city_fx(h))
		print("why full ",g.bl.why(h,"greenhouse"))
		g.select(h)
		g.sel_city=h
		g.hud.show_panel("city")
		settle()
		await shot("gal_city")
		g.room.open(h,"market")
		for i in 50:
			g._process(.1)
		await shot("room_market")
		for i in 60:
			g._process(.1)
		await shot("room_market2")
		g.room.close()
		g.room.open(h,"battery")
		for i in 30:
			g._process(.1)
		await shot("room_battery")
		g.room.close()
		g.room.open(h,"lab")
		for i in 30:
			g._process(.1)
		await shot("room_lab")
		g.room.close()
		# planets
		g.hud.show_panel("")
		g.follow=null
		g.cd_g=Cosmos.VIEW[2]*.9
		g.cp_g=.6
		run(3)
		settle()
		await shot("gal_system")
		var R=g.rl
		var s=R.nodes(0)[1]
		print("planet why ",R.why(s)," (needs a place) ")
		g.areas[0].won=true
		print("planet why now ",R.why(s))
		R.claim(s)
		for i in 120:
			g.T+=1.0
			R.tick(1.0)
		print("planet o ",s.o)
		R.build(s,R.options_native(s)[0])
		R.build(s,R.options_native(s)[1])
		R.upgrade(s,0)
		print("built ",R.built(s)," sum ",R.sum," flat ",R.flat)
		g.sel_site=s
		g.hud.show_panel("site")
		g.pick_site(g.cam.unproject_position(g.cosmos.world(1,s.p)))
		run(1)
		settle()
		await shot("gal_planet")
		# the galaxies
		g.hud.show_panel("")
		g.sel_site=null
		g.follow=null
		g.cd_g=Cosmos.VIEW[3]*1.6
		g.cp_g=.75
		run(5)
		settle()
		await shot("gal_all")
		g.pick_site(g.cam.unproject_position(g.cosmos.gal_centre(1)))
		run(1)
		print("picked galaxy ",g.sel_gal," ",g.hud.sel_x)
		settle()
		await shot("gal_one")
		g.hud.show_panel("research")
		settle()
		await shot("gal_research")
		# finishing a galaxy: every place, then the door
		var E=Data.GAL[0].exit
		print("exit ready before ",g.exit_ready(E[0],E[1])," why ",g.why_sealed(E[1]) if g.cur==E[0] else "")
		for a in Data.GAL[0].areas:
			if not g.wd.has(a):
				g.wd.open_area(a)
		for a in Data.GAL[0].areas:
			if g.wd.hub(a)==null:
				g.wd.settle(a)
		run(1)
		print("held ",g.gal_held(0)," done ",g.gal_done(0)," ready ",g.exit_ready(E[0],E[1])," state ",g.gal_state(0))
		g.wd.look(E[0])
		run(1)
		print("sleepers here ",g.gt.sleepers.map(func(b): return b.kind))
		var B_=g.gt.for_gate(E[1])
		print("exit boss ",B_.kind if B_ else null," step ",Gates.step(E[0],E[1]))
		if B_:
			g.gt.won(B_,B_.c)
			run(1)
		print("gal 1 known ",g.gal_known(1)," reached ",g.gals_reached()," state ",g.gal_state(0))
		var th=Data.GAL[1].theme
		print("theme research open ",Data.TECH.keys().filter(func(k): return Data.TECH[k].get("theme","")==th).map(func(k): return [k,g.why_locked(k),g.tech_cost(k)]))
		g.hud.show_panel("research")
		settle()
		await shot("gal_research2")
		g.wd.look(E[1])
		run(2)
		var foes=g.ships.filter(func(x): return x.side==2)
		print("foes in gal 1: ",foes.size()," paint ",foes.map(func(x): return x.get_meta("paint","")).slice(0,3))
		g.save()
		var hb=h.blds.duplicate()
		var nb=R.built(s).size()
		var gs=Data.gseed
		g.load_game()
		run(1)
		var h2=g.wd.capital()
		print("reload blds ",h2.blds==hb," planet jobs ",g.rl.built(g.rl.site(0,s.i)).size()==nb," seed ",Data.gseed==gs," map ",Data.GAL.map(func(G): return G.theme))
		for f in [saves_().path_join("oldsave_v7.json"),saves_().path_join("oldsave_v3.json")]:
			if FileAccess.file_exists(f):
				DirAccess.copy_absolute(f,ProjectSettings.globalize_path(g.SAVE))
				g.load_game()
				run(1)
				print("old save ",f," areas ",g.wd.W.keys()," gal ",Data.GAL.map(func(G): return G.areas)," planets ",g.rl.owned())
		print("DONE")
	if "street" in want:
		# as close as you can get to people in the bubbles
		g.hud.menu(false)
		g.late_game()
		run(3.0)
		g.hud.visible=false
		var n_=0
		for k in ["home","garden","farm","foundry","military"]:
			var c=g.mine().filter(func(x): return x.kind==k)
			if c.is_empty():
				continue
			c=c[0]
			g.follow=null
			g.focus(c,c.radius()*1.6)
			run(1.0)
			settle()
			var P_=c.movers.filter(func(q): return q.who).map(func(q): return q.node)+c.statues.filter(func(q): return q.has_meta("who"))
			print("STREET ",k," people ",P_.size())
			if P_.is_empty():
				continue
			P_.sort_custom(func(a_,b_): return a_.global_position.distance_to(g.cam.global_position)<b_.global_position.distance_to(g.cam.global_position))
			g.set_process(false)
			g.cam.global_position=P_[0].global_position+(g.cam.global_position-P_[0].global_position).normalized()*c.scale.x*2.6
			g.cam.look_at(P_[0].global_position+Vector3.UP*c.scale.x*.35)
			await shot("street_%s"%k)
			g.set_process(true)
		print("DONE")
	if "people" in want:
		# everybody in a row, on a plain stage, then close to a few of them
		g.hud.menu(false)
		var sv=SubViewport.new()
		sv.size=Vector2i(1800,1000)
		sv.own_world_3d=true
		sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		add_child(sv)
		var en=WorldEnvironment.new()
		en.environment=Environment.new()
		en.environment.background_mode=Environment.BG_COLOR
		en.environment.background_color=Color(.10,.085,.075)
		sv.add_child(en)
		var cm=Camera3D.new()
		cm.fov=30
		sv.add_child(cm)
		Folk.close_up(range(1,Folk.N+1))
		Folk.arrive(true)
		var r_=RandomNumberGenerator.new()
		r_.seed=4
		var L_=[]
		var do_=["stand","look","wait","talk","chat","listen","think","walk","laugh","clap","present","stand","sit","sitlook"]
		for i in Folk.N:
			var n=MeshInstance3D.new()
			n.mesh=City.mesh("person%d_0"%(i+1))
			sv.add_child(n)
			n.scale=Vector3.ONE*(1.75/.81)
			n.position=Vector3((i%14-6.5)*.95,0,-(i/14)*2.4)
			Folk.act(n,do_[i%14],r_)
			L_.append(n)
		cm.current=true
		var sn=func(nm):
			for i in 5:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			sv.get_texture().get_image().save_png(OS.get_environment("TS_OUT")+"/t_"+nm+".png")
		if OS.has_environment("ONLY"):
			# a few of them, close to, from the front, the side and behind
			var W_=OS.get_environment("ONLY").split(",")
			for n in L_:
				n.visible=false
			for i in W_.size():
				for j in 3:
					var n=L_[int(W_[i])-1] if j==0 else L_[int(W_[i])-1].duplicate()
					if j>0:
						sv.add_child(n)
						Folk.act(n,do_[(i+j*3)%14],r_)
					n.visible=true
					n.position=Vector3((i-(W_.size()-1)*.5)*2.4+(j-1)*.8,0,0)
					n.rotation.y=[0.0,1.6,3.1][j]
			cm.position=Vector3(0,1.5,W_.size()*2.9)
			cm.look_at(Vector3(0,.95,0))
			await sn.call("people_few")
			for i in W_.size():
				# and their heads
				cm.position=Vector3((i-(W_.size()-1)*.5)*2.4+.05,1.72,1.35)
				cm.look_at(Vector3((i-(W_.size()-1)*.5)*2.4-.02,1.62,0))
				await sn.call("head_%s"%W_[i])
		for q in [] if OS.has_environment("ONLY") else [["people_a",Vector3(-3.4,1.35,7.4),Vector3(-3.4,.9,0)],["people_b",Vector3(3.4,1.35,7.4),Vector3(3.4,.9,0)],["people_c",Vector3(-4.3,1.55,2.3),Vector3(-4.7,1.35,0)],["people_d",Vector3(.6,1.55,2.3),Vector3(.4,1.35,0)],["people_e",Vector3(3.4,3.1,3.2),Vector3(3.2,1.0,-2.4)],["people_f",Vector3(-3.4,3.1,3.2),Vector3(-3.4,1.0,-2.4)]]:
			cm.position=q[1]
			cm.look_at(q[2])
			await sn.call(q[0])
		print("DONE")
	if "sitting" in want:
		# the people who sit down, on their own, from the front and the side
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}},777)
		run(1)
		var t9=Time.get_ticks_msec()
		g.room.open(g.cities[0],"theatre")
		print("SITTING opened in ",Time.get_ticks_msec()-t9," ms")
		for i in 25:
			g._process(.1)
		print("SITTING kinds ",g.room.crowd.size()," people ",g.room.crowd.reduce(func(a_,q): return a_+q.P.size(),0))
		for q in g.room.crowd:
			if q.P.is_empty() or q.mm.mesh.get_surface_count()<1 or not q.mm.mesh.has_meta("person"):
				printerr("SCRIPT ERROR: SITTING an empty group")
		if g.room.crowd.size()<12:
			printerr("SCRIPT ERROR: SITTING the seats are empty")
		Folk.arrive(true)
		for k in g.room.faces:
			if not Folk.large.has(k):
				printerr("SCRIPT ERROR: SITTING ",k," has no close-up picture")
		g.room.free=true
		g.room.foc=Vector3(-4.5,1.2,1.0)
		g.room.dist=7.5
		g.room.yaw=PI+.35
		g.room.pitch=.24
		g._process(.1)
		await shot("sit_front")
		g.room.foc=Vector3(-5.0,1.2,4.0)
		g.room.dist=9.0
		g.room.yaw=.4
		g.room.pitch=.45
		g._process(.1)
		await shot("sit_back")
		g.room.close()
		print("DONE")
	if "rooms" in want:
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}},777)
		run(1)
		var h=g.cities[0]
		var only=OS.get_environment("ROOMS").split(",") if OS.has_environment("ROOMS") else ["workshop","market","lab","greenhouse","refinery","reactor","chapel","archive","battery","lantern","observatory","bathhouse","theatre"]
		for id in only:
			g.room.open(h,id)
			Folk.arrive(true)
			for i in 25:
				g._process(.1)
			await shot("rm_%s_a"%id)
			for i in 90:
				g._process(.1)
			await shot("rm_%s_b"%id)
			for i in 90:
				g._process(.1)
			await shot("rm_%s_c"%id)
			if OS.has_environment("ROOMS"):
				# every angle it's filmed from
				for n in range(3,Room.SHOTS.get("room_%s_0"%id,[]).size()):
					for i in 90:
						g._process(.1)
					await shot("rm_%s_%s"%[id,"abcdefgh"[n]])
			g.room.close()
		for id in Realm.FAC:
			if not Room.JOB.has(id):
				printerr("SCRIPT ERROR: ROOMS nothing behind the door of ",id)
				continue
		var st_=g.rl.sites[0]
		for id in ["farms","deep_lab","ring_mines"]:
			g.room.open_job(st_,id)
			g.set_process(false)
			for n in 12:
				g._process(.1)
			if not g.room.on or g.room.hall==null or g.room.folk.is_empty():
				printerr("SCRIPT ERROR: ROOMS nobody in ",id)
			g.hud.toasts=[]
			await shot("rm_job_"+id)
			g.set_process(true)
			g.room.close()
		print("DONE")
	if "cine" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		var c=g.cities.filter(func(x): return x.kind=="garden")[0]
		g.focus(g.cities[0],120)
		run(3)
		g.sel_city=null
		g.select(c)
		for i in 14:
			g._process(.1)
		await shot("cine_a")
		for i in 22:
			g._process(.1)
		await shot("cine_b")
		for i in 30:
			g._process(.1)
		await shot("cine_c")
		g.hud.show_panel("")
		g.follow=null
		g.cd_g=Cosmos.VIEW[2]*1.1
		g.cp_g=.75
		g.cy_g=.4
		run(4)
		settle()
		await shot("sys_places")
		g.wd.look(Data.GAL[1].areas[0])
		run(1)
		g.cd_g=Cosmos.VIEW[2]*1.1
		run(4)
		settle()
		await shot("sys_gal1")
		g.cd_g=Cosmos.VIEW[3]*1.4
		g.cp_g=.8
		run(5)
		settle()
		await shot("gal_from1")
		g.hud.show_panel("build")
		g.wd.look(0)
		g.focus(g.cities[0],90)
		run(2)
		settle()
		await shot("buildmenu")
		g.hud.show_panel("fleet")
		settle()
		await shot("fleetpanel")
		print("DONE")
	if "bfight" in want:
		# every boss fought for real by the late-game fleet, sized so the fleet is at its recommended strength
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(1)
		g.rv.next=9e9
		g.nest_t=9e9
		g.party=9e9
		var kinds=OS.get_environment("BOSSES").split(",") if OS.has_environment("BOSSES") else ["lock","mirror","reed","choir","cantor","rib","unheard","cathedral","throne","post"]
		var F0=g.fleet_for("all")
		var st0=g.hud.strength(F0)
		for k in kinds:
			g.gt.wipe()
			g.gt.clear()
			for s in g.ships.duplicate():
				if s.side!=0 and s.side!=3:
					g.ships.erase(s)
					s.queue_free()
			var F=g.fleet_for("all")
			for s in F:
				s.hp=s.maxhp
				s.sh=s.maxsh
				s.position=Vector3(80,10,60)+Vector3(randf_range(-20,20),randf_range(-5,5),randf_range(-20,20))
				s.order="idle"
				s.tgt=null
			var st=g.hud.strength(F)
			var n=1
			for q in range(1,7):
				if Gates.REC[q]<=st*1.05:
					n=q
			var b=g.gt.wake_body(k,"0-1",n,Vector3(-160,15,-80),g.portals[0] if k!="throne" else null)
			g.gt.wake(b)
			for s in F:
				s.order="attack"
				s.tgt=b.s
			var t=0.0
			var log_=[]
			var lastres=-1.0
			var stuck=0.0
			var ph=0
			while t<300.0:
				g._process(.1)
				t+=.1
				if not g.valid(b.s) or g.gt.f==null:
					break
				for s in g.fleet_for("all"):
					if s.order=="idle" and g.valid(b.s):
						s.order="attack"
						s.tgt=b.s
				if b.s.res<=0.0:
					stuck+=.1
				if int(b.get("ph",0))!=ph:
					ph=int(b.ph)
					log_.append("ph%d@%ds"%[ph,t])
				if g.fleet_for("all").is_empty():
					log_.append("FLEET LOST")
					break
			var alive_=g.fleet_for("all").size()
			var hpf=0.0
			for s in g.fleet_for("all"):
				hpf+=s.hp/s.maxhp
			print("BOSS %-10s step %d str %d rec %d  %s in %3ds  fleet %d/%d hp %d%%  untouchable %ds  %s  hint '%s'"%[k,n,st,Gates.REC[n],"KILLED" if not g.valid(b.s) or g.gt.f==null else "ALIVE %d%%"%(100*b.s.hp/b.s.maxhp),t,alive_,F.size(),100*hpf/maxf(1,alive_),stuck," ".join(log_),g.gt.hint(b) if g.valid(b.s) else ""])
			# put the fleet back for the next one
			for s in g.fleet_for("all"):
				s.hp=s.maxhp
			if g.fleet_for("all").size()<F0.size():
				for q in F0:
					if not g.valid(q):
						pass
		print("DONE")
	if "foes" in want:
		# each galaxy's enemy, raiding a small colony: their ships, their signature ship and their habits
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}},777)
		run(1)
		var A=Data.GAL[1].areas[0]
		g.wd.open_area(A)
		g.wd.settle(A)
		g.wd.look(A)
		run(1)
		var h=g.wd.hub(A)
		for k in ["mining","foundry","farm"]:
			g.raw(k,h,40.0)
		for f in g.fleet_for("all"):
			f.position=Vector3(400,0,400)
		for th in ["undead","machines","swarm","shard","abyss"]:
			Data.GAL[1].theme=th
			for x in g.ships.duplicate():
				if x.side==2:
					g.gone(x)
					g.ships.erase(x)
					x.queue_free()
			g.risen_q=[]
			g.party=0.0
			run(.5)
			var sg=g.spawn_sig(Vector3(120,10,60),g.mine()[1])
			for i in 40:
				g._process(.25)
			var S=g.ships.filter(func(x): return x.side==2)
			print("FOES %-9s ships %d  classes %s  sig %s  risen %d  fighters %d  cloaked %d  plume %s"%[th,S.size(),S.map(func(x): return x.cls.left(3)),sg.title if g.valid(sg) else "gone",S.filter(func(x): return x.has_meta("risen")).size(),S.filter(func(x): return x.cls=="fighter").size(),S.filter(func(x): return x.cloak).size(),g.foe_col()])
			g.follow=null
			if g.valid(sg):
				g.ct_g=sg.position
				g.cd_g=60.0
			else:
				g.ct_g=h.position
				g.cd_g=120.0
			g.cp_g=.35
			for i in 20:
				g.camera(.1)
			await shot("foe_"+th)
		print("DONE")
	if "newcomer" in want:
		# the first hour or so of the real game, played by somebody who does what the Next card says and nothing much else, one thing every twenty-five seconds.
		# prints every message as it's read, every new thing that's asked, what they did about it, and any stretch with nothing new in it. NEWMIN= how many minutes
		seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 5)
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},int(OS.get_environment("GSEED")) if OS.has_environment("GSEED") else 77)
		if OS.has_environment("FROM"):
			# carry on from a save, NEWMIN minutes from the beginning of the game
			DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
			g.load_game()
		var top_=null
		var card_=""
		var same_=0.0
		var last_=0.0
		var n_=0
		var gaps_=[]
		var tried={}
		var reached_=1
		var ms_=Time.get_ticks_msec()
		var until=float(OS.get_environment("NEWMIN") if OS.has_environment("NEWMIN") else "36")*60.0
		var note2=func(w):
			print("%5.1f min    %s"%[g.T/60.0,w])
		var grow_=func():
			# with nothing particular to do: whatever home hasn't got, then a level on whatever's cheapest
			var h=g.seat()
			for c in g.mine():
				if g.gr.dist_open(c):
					g.gr.grow(c,(c.id+c.dist.size())%2)
					return "chooses a district for "+c.title
			var have=g.specialists(h).map(func(c): return c.kind)
			for k in ["mining","foundry","farm","ice","energy","garden","research","shipyard","military"]:
				if g.cur!=0 and not k in Data.place(g.cur).kinds:
					continue
				if not k in have and not g.mine().any(func(c): return c.kind==k) and not g.gd.full() and g.can(g.build_cost(k)):
					g.build(k,h)
					return "builds a "+k
			for k in ["foundry","mining","energy","farm","garden"]:
				if g.cur!=0 and not k in Data.place(g.cur).kinds:
					continue
				if not g.gd.full() and g.can(g.build_cost(k)) and g.res.cr>g.build_cost(k).cr*1.5:
					g.build(k,h)
					return "builds another "+k
			var L=g.mine().filter(func(c): return c.level<g.level_max() and c.level<3+g.gals_reached() and g.can(g.up_cost(c)))
			if L.size()>0:
				L.sort_custom(func(x,y): return g.up_cost(x).get("cr",0)<g.up_cost(y).get("cr",0))
				g.upgrade(L[0])
				return "raises %s to level %d"%[L[0].title,L[0].level]
			return ""
		var again={}
		var fleet_=func(o,x,need=0.0):
			# one fleet does everything. it goes if it's strong enough for the job, and otherwise there's another ship to order
			var F_=g.ad.loose()
			if F_.size()>0:
				var mn_=g.ad.F.keys().filter(func(n): return g.ad.F[n].nm!="The Home Guard")
				if mn_.is_empty():
					g.ad.form(F_)
				else:
					for z in F_:
						g.ad.put(z,mn_[0])
			var me=g.hud.strength(g.wd.fleet().filter(func(z): return g.warship(z)))
			if g.ad.F.is_empty() or me<need*(1.15 if o!="take" else .9):
				var w_g=g.gd.stronger()
				return "%s, having %d and wanting %d"%[again.f.call([w_g[0],w_g[1],w_g[2],""]),me,need*1.15]
			for n in g.ad.F:
				if g.ad.F[n].nm=="The Home Guard" or g.T<float(g.ad.F[n].get("hold",0.0)):
					continue
				if g.ad.F[n].o==o and x in [g.ad.F[n].at,g.ad.F[n].h,g.ad.F[n].k]:
					return ""
				g.ad.order(n,o,x)
			return "sends the fleet (%s %d), %d against %d"%[o,x,me,need]
		var someone_=func(L):
			# whoever the card is talking about, by name
			for h_ in L:
				if h_.nm in str(card_):
					return h_
			return null
		var act_=func(q):
			var t=str(q[0])
			var h=g.seat()
			# what a person clicks through without being told: skills their people have earned
			for k in g.crew:
				for w_ in 3:
					if g.gr.open_picks(k)>0:
						g.gr.take(k,(w_+int(g.T))%2)
			for w in Econ.WORKS:
				if t=="Build "+w.name.replace("The ","the ") and g.can(g.eco.stage_cost(w)):
					g.eco.start(w)
					return "starts a stage of "+w.name
			for s in g.rl.sites:
				if t=="Claim "+s.name and g.can(g.rl.cost(s)):
					g.rl.claim(s)
					return "claims "+s.name
				if t=="Give %s a job"%s.name:
					for id in g.rl.options(s):
						if g.rl.fac_why(s,id)=="" and g.can(g.rl.fac_cost(s,id)):
							g.rl.build(s,id)
							return "gives %s a job: %s"%[s.name,id]
			if "the Wayfarer" in t:
				var W_=g.all_ships().filter(func(s): return s.cls=="scout" and s.side==0 and not s is Mem)
				if W_.size()>0:
					var h_=W_[0]
					if not g.docked_near(h_):
						h_.order="move"
						h_.goal=g.seat().position+Vector3(0,8,g.seat().radius()+8.0)
						h_.tgt=null
						return "brings the Wayfarer home"
					if t.begins_with("Grow a"):
						for k in Data.WDOME:
							if g.hg.dome_why(h_,k)=="" and g.can(g.hg.dome_cost(h_)):
								g.hg.plant(h_,g.hg.domes(h_).find(""),k)
								return "grows %s aboard"%k
					if t.begins_with("Rebuild") and g.hg.way_why(h_)=="" and g.can(g.hg.way_cost(h_)):
						g.hg.way_up(h_)
						return "rebuilds the Wayfarer"
			if t.begins_with("Give ") and t.ends_with(" a steward"):
				for k in 5:
					if g.sd.can(k) and not g.sd.S.has(k):
						g.sd.hire(k,2)
						return "gives %s a steward"%Data.GAL[k].name
			if t.begins_with("Decide what ") and t.ends_with(" is for"):
				for a_ in g.wd.all():
					if g.fn.open_role(a_):
						g.fn.set_role(a_,Front.ROLE.keys()[a_%5])
						return "decides"
			if t=="Decide what to do with the ledgers":
				for k in g.plo.Q:
					if g.plo.Q[k].th=="raiders" and g.plo.captains(k).size()>0:
						if g.can(g.plo.debt_cost(k)):
							g.plo.buy_debt(k,g.plo.captains(k)[-1])
							return "buys a captain's debt"
						if same_>300.0:
							g.plo.read_out(k)
							return "reads the ledgers out"
				return ""
			if t.begins_with("Decide what becomes of"):
				for k in g.plo.Q:
					if g.plo.Q[k].th=="raiders" and g.plo.Q[k].a==4:
						g.plo.done(k,"toll_kept")
						return "gives him a job"
			if t.begins_with("Find a home for "):
				for k in g.plo.Q:
					if g.plo.Q[k].th=="guests" and g.plo.Q[k].has("pick"):
						g.plo.gu.choose(k,g.plo.Q[k].pick[0],["hands","eyes","heads"][g.plo.Q[k].n%3])
						return "finds them a home"
			if t.begins_with("Decide what ") and t.ends_with(" do next"):
				for k in g.plo.Q:
					if g.plo.Q[k].th=="guests" and g.plo.Q[k].a==2:
						g.plo.gu.finish(k,"b")
						return "decides"
			if t.begins_with("Break up the Moot"):
				for h_ in g.plo.V:
					if h_.kd=="moot":
						return fleet_.call("hunt",h_.id,h_.v)
			if t.begins_with("Meet ") or t.begins_with("Stop "):
				var h_=someone_.call(g.hs.H+g.plo.V)
				if h_==null and t=="Meet the Procession":
					h_=g.plo.V.filter(func(z): return z.kd=="walk")[0]
				if h_!=null:
					var w_=fleet_.call("hunt",h_.id,h_.v)
					if w_=="" and h_.kd=="run" and same_>120.0:
						g.plo.let_by(h_)
						return "takes his money and lets him by"
					return w_
			for z in [["Shut the toll gate","toll"],["Burn the nest","nest"],["Drive out the engine","count"],["Break the reflection","mirror"]]:
				if not t.begins_with(z[0]):
					continue
				for h_ in g.plo.V:
					if h_.kd!=z[1] or not Data.AREAS[int(h_.to)].name in t:
						continue
					var me=g.hud.strength(g.wd.fleet().filter(func(y): return g.warship(y)))
					if me<h_.v*1.15:
						if z[1]=="toll" and not h_.here and g.can(g.plo.pay_cost(h_)):
							g.plo.pay_off(h_)
							return "pays him off"
						if z[1]=="nest" and g.can(g.plo.smoke_cost(h_)):
							g.plo.smoke(h_)
							return "smokes them out"
						if z[1]=="count" and g.can(g.plo.lie_cost(h_)):
							g.plo.lie(h_)
							return "gives it the wrong answers"
					return fleet_.call("hunt",h_.id,h_.v)
			if t=="Put out listening posts":
				for k in g.plo.Q:
					if g.plo.Q[k].th=="abyss":
						for z in g.gals_reached():
							if not g.plo.Q[k].posts.has(z) and g.can(g.plo.post_cost(k)):
								g.plo.post(k,z)
								return "puts out a listening post"
			if t.begins_with("Bait "):
				for k in g.plo.Q:
					if g.plo.Q[k].th=="abyss" and g.plo.held(k).size()>0 and g.can(g.plo.bait_cost(k)):
						g.plo.bait(k,g.plo.held(k)[0])
						return "baits it"
			if t.begins_with("Defend "):
				if g.fn.on!=null:
					return fleet_.call("guard",Data.gal_of(int(g.fn.on.i)),0.0)
			if t.begins_with("Beat ") and t!="Beat a gate guardian":
				for e in Gates.edges():
					var from_=int(e[0]) if g.areas[int(e[0])].won else int(e[1])
					var to=int(e[1]) if from_==int(e[0]) else int(e[0])
					if not g.areas[from_].won or g.gt.open(e[0],e[1]) or not g.exit_ready(e[0],e[1]) or g.ind.barred(e[0],e[1]) or t!="Beat "+Gates.INFO[Gates.kind(e[0],e[1])][0]:
						continue
					if g.gt.f!=null:
						return ""
					var F_=g.wd.fleet().filter(func(z): return g.warship(z))
					var me=g.hud.strength(F_)
					if me<g.gt.rec(e[0],e[1])*1.1:
						return fleet_.call("guard",Data.gal_of(from_),g.gt.rec(e[0],e[1]))
					if F_.filter(func(z): return z.ar==from_).size()<F_.size()*.7:
						for n in g.ad.F:
							if g.ad.F[n].nm!="The Home Guard":
								g.ad.order(n,"none")
						g.wd.send(F_,from_,Vector3(0,6,40))
						return "sends every warship to %s for the guardian"%Data.AREAS[from_].name
					for n in g.ad.F:
						if g.ad.F[n].nm!="The Home Guard":
							g.ad.order(n,"none")
					g.wd.look(from_)
					g.gt.challenge(to)
					return "goes for the guardian of %s, %d against %d"%[Data.AREAS[to].name,me,g.gt.rec(e[0],e[1])]
			if t=="The Assembly is sitting":
				g.asm.side(int(g.T)%2)
				return "takes a side"
			if t.ends_with(" is on strike"):
				for k in 5:
					if g.asm.strike.get(k,0.0)>g.T and g.can(g.asm.sorry_cost(k)):
						g.asm.sorry(k)
						return "makes it up to them"
			if t=="Build up the supply lines":
				var b_=g.fr.next_line(true)
				if b_>=0 and g.can(g.fr.line_cost(b_)):
					g.fr.build_line(b_)
					return "builds up the lines"
			if t.begins_with("Build a road to"):
				for k in 4:
					if g.cw.can(k) and not g.cw.P.has(str(k)):
						g.cw.begin(k)
						return "starts the road"
			if t.begins_with("Raise a lantern in"):
				for k in g.nt.gals():
					if not g.nt.L.has(str(k)) and g.nt.why(k)=="":
						g.nt.begin(k)
						return "starts a great lantern"
			if t.begins_with("Go to the middle of the night"):
				return fleet_.call("take",g.nt.heart,0.0)
			if t.begins_with("Open a trade route"):
				for k in 5:
					if g.route_why(k)=="" and g.can(g.route_cost(k)):
						g.route_open(k)
						return "opens it"
			for k in 5:
				if t=="Build "+Realm.GPROJ[Data.GAL[k].theme][0] and g.rl.gp_why(k)=="" and g.can(g.rl.gp_cost(k)):
					g.rl.gp_build(k)
					return "builds the next stage"
			if "outfitters" in str(q[1]):
				for k in g.ind.cx:
					if not g.ind.cx[k].get("buy",false):
						g.ind.cx[k].buy=true
						return "sends for the outfitters"
			if t.begins_with("People want ") or t=="Provision the expedition":
				for k in Data.RNAME:
					if not Data.RNAME[k].to_lower() in str(q[0])+" "+str(q[1]) or k in ["cr","rp"]:
						continue
					var n_w=mini(400,int(g.res.cr*.3/maxf(.1,g.eco.quote(k,true))))
					if n_w>=20 and g.res.get(k,0.0)<g.ind.room.get(k,400.0)*.5:
						g.trade(k,n_w)
						return "buys %d %s"%[n_w,Data.RNAME[k].to_lower()]
			if g.ev!=null:
				for i in g.ev.e.o.size():
					var o=g.ev.e.o[i]
					if g.ev!=null and g.ev.done=="" and not (o.has("crew") and not g.crew.has(o.crew)) and not (o.has("c") and not g.can(o.c)):
						g.choose(i)
				var e_=g.ev.e.get("t",g.ev.e.id) if g.ev!=null else ""
				g.close_event()
				return "answers a letter: "+str(e_)
			if t=="Build a Mining World":
				if g.can(g.build_cost("mining")):
					g.build("mining",h)
					return "builds it"
			if t=="Build a Foundry":
				if g.can(g.build_cost("foundry")):
					g.build("foundry",h)
					return "builds it"
			if t=="Feed your people":
				for k in ["farm","ice"]:
					if not g.mine().any(func(c): return c.kind==k) and g.can(g.build_cost(k)):
						g.build(k,h)
						return "builds a "+k
			if t.begins_with("Put a building"):
				for c in g.mine():
					for id in Builds.T:
						if c.blds.size()<Builds.SLOTS and g.bl.why(c,id)=="" and g.can(g.bl.cost(c,id)):
							g.bl.build(c,id)
							return "puts a %s in %s"%[id,c.title]
			if t=="Look inside it":
				g.stats_.room_seen=1
				return "looks inside"
			if t in ["Choose a research project","Pick a research project"]:
				for k in RORDER+Data.TECH.keys():
					if not g.tech.has(k) and g.why_locked(k)=="":
						g.rp_target=k
						return "chooses "+Data.TECH[k].name
			if t=="Look at your star system":
				g.stats_.saw_system=1
				return "looks"
			if t=="Explore a signal":
				var w=g.wayfarer()
				var L=g.signals.filter(func(x): return not x.done and not x.get("held",false) and x.type!="raiders")
				if w!=null and w.order!="survey" and L.size()>0:
					g.survey([w],L[0])
					return "sends the Wayfarer to a signal"
				return "waits for the Wayfarer"
			if t.begins_with("Build a Shipyard"):
				if not g.mine().any(func(c): return c.kind=="shipyard"):
					if g.can(g.build_cost("shipyard")):
						g.build("shipyard",h)
						return "builds a shipyard"
			if t=="Hire another crew" and g.can(g.hire_cost()):
				g.hire()
				return "hires another crew"
			if t=="Refit the whole fleet" and g.hg.refit_all():
				return "refits every ship"
			if t.ends_with(" a bigger hull"):
				for z in g.all_ships():
					if not Hangar.NEXT.has(z.cls) or t!="Give %s a bigger hull"%g.hud.sname(z):
						continue
					for n_h in Hangar.NEXT[z.cls]:
						if g.hg.grow_why(z,n_h)=="" and g.can(g.hg.grow_cost(z,n_h)):
							if not g.docked_near(z):
								g.send_repair(z)
								return "brings %s in"%z.nm
							g.hg.grow(z,n_h)
							return "gives %s a bigger hull, a %s"%[z.nm,n_h]
			if t=="Rebuild the ships you've lost":
				return "rebuilds %d ships"%g.hg.rebuild_all()
			if t=="Leave a guard at home" and g.ad.home_guard()>0:
				return "leaves a guard at home"
			if t=="Have your ships fitted properly":
				g.hg.keep=true
				return "has the yards see to it"
			if t.begins_with("Build a Shipyard") or t=="Build more warships":
				for k in ["cruiser","frigate","corvette"]:
					if g.why_ship(k)=="" and g.can(Data.SHIP[k].cost):
						g.order_ship(k)
						return "orders a "+k
			if t=="Beat a gate guardian":
				var to=[1,2,3].filter(func(x): return not g.gt.open(0,x) and g.exit_ready(0,x))
				if to.size()>0 and g.gt.f==null:
					var me=g.hud.strength(g.fleet_for("all"))
					if me>=g.gt.rec(0,to[0])*1.1:
						g.gt.challenge(to[0])
						return "goes for the guardian, %d against %d"%[me,g.gt.rec(0,to[0])]
					# not strong enough: whatever the lesson says would help
					var w_g=g.gd.stronger()
					return again.f.call([w_g[0],w_g[1],w_g[2],""])
			if t.begins_with("Settle the place") and "send the fleet" in str(q[1]):
				for i in [1,2,3]:
					if g.fn.garrison(i)>0.0 and g.gt.open(0,i) and not g.areas[i].won:
						var F_=g.wd.fleet().filter(func(x): return g.warship(x) and x.title!="Wayfarer")
						if g.hud.strength(g.fleet_for("all"))<g.fn.garrison(i)*1.2:
							var w_g=g.gd.stronger()
							return again.f.call([w_g[0],w_g[1],w_g[2],""])
						if g.ad.F.is_empty() and F_.size()>0:
							g.ad.form(F_)
						for n in g.ad.F:
							g.ad.order(n,"take",i)
							return "sends the fleet to "+Data.AREAS[i].name
			if t.begins_with("Settle"):
				for i in g.wd.all():
					if g.wd.found_why(i)=="" and g.can(g.wd.found_cost(i)):
						g.wd.found(i)
						return "sends a colony ship to "+Data.AREAS[i].name
			if t.begins_with("Take "):
				for i in g.wd.all():
					if t.begins_with("Take "+Data.AREAS[i].name):
						return fleet_.call("take",i,g.fn.garrison(i))
			if t.begins_with("You're nearly out of glass"):
				if g.res.cr>90.0:
					g.trade("glass",60)
					return "buys glass"
			if "The Market sells" in str(q[1]) and g.res.cr>300.0:
				# buys what the card says is missing
				var w_=str(q[1]).get_slice("Still needed: ",1).get_slice(".",0)
				for p_ in w_.split(", "):
					var k_=Data.RNAME.keys().filter(func(z): return Data.RNAME[z].to_lower()==p_.get_slice(" ",1))
					if k_.size()>0 and k_[0]!="cr" and g.eco.quote(k_[0],true)*int(p_)<g.res.cr:
						g.trade(k_[0],int(p_))
						return "buys "+p_
			if t.begins_with("Running short of ") or t.begins_with("Out of "):
				var k={food="farm",water="ice",energy="energy",ore="mining",metal="foundry"}.get(t.trim_prefix("Running short of ").trim_prefix("Out of "),"")
				if k!="" and not g.gd.full() and g.can(g.build_cost(k)):
					g.build(k,h)
					return "builds a "+k
				if "raise" in str(q[1]):
					for c in g.mine():
						if ("raise %s to"%c.title) in str(q[1]) and g.can(g.up_cost(c)):
							g.upgrade(c)
							return "raises %s to level %d"%[c.title,c.level]
				if "sells 100" in str(q[1]) and g.res.cr>600.0:
					var r_=t.trim_prefix("Running short of ").trim_prefix("Out of ")
					g.trade(r_,100)
					return "buys 100 "+r_
			if t in ["Build a second Home City","Build another Home City"]:
				if g.can(g.build_cost("home")):
					g.build("home")
					return "builds a Home City"
			if t=="Build a Citadel":
				if g.can(g.build_cost("military")):
					g.build("military",h)
					return "builds a Citadel"
			if t=="Make room for more warships":
				for c in g.mine():
					if c.kind=="military" and c.level<g.level_max() and g.can(g.up_cost(c)):
						g.upgrade(c)
						return "raises %s to level %d"%[c.title,c.level]
			if t.begins_with("Give your warships"):
				var F_=g.ad.loose()
				if F_.size()>0:
					var n=g.ad.form(F_)
					g.ad.order(n,"guard",0)
					return "forms a fleet"
			for c in g.mine():
				if c.dead and t.begins_with("Rebuild") and g.can(g.relight_cost(c)):
					g.relight(c)
					return "rebuilds "+c.title
			return ""
		again.f=act_
		while g.T<until:
			for i in 25:
				run(1.0)
				if i%8==0:
					# how every fight away from home is going
					for n in g.ad.F:
						var f_=g.ad.F[n]
						var at_=int(f_.at)
						if at_<0 or not g.wd.W.has(at_):
							continue
						var L_=g.ad.ships(n)
						var in_=L_.filter(func(z): return z.ar==at_)
						var Q_=(g.ships if at_==g.cur else g.wd.W[at_].ships).filter(func(z): return is_instance_valid(z) and z.side in [1,2] and z.hp>0)
						if in_.is_empty() or Q_.is_empty():
							continue
						print("%6.2f min  FIGHT %s in %s: %d of %d ships there, %d strength, whole %d, all of them %d; theirs %d ships %d, counted %d%s"%[g.T/60.0,f_.nm,Data.AREAS[at_].name,in_.size(),L_.size(),int(g.ad.might(in_)),int(g.ad.full(in_)),int(g.ad.full(L_)),Q_.size(),int(g.ad.might(Q_)),int(g.fn.garrison(at_))," mending" if f_.mend else ""])
				var fresh=[]
				for j_ in g.journal:
					if top_!=null and is_same(j_,top_):
						break
					fresh.push_front(j_)
				if g.journal.size()>0:
					top_=g.journal[0]
				for j_ in fresh:
					print("%5.1f min  \"%s\""%[j_.t/60.0,j_.s])
					if g.T-last_>240.0:
						gaps_.append([snappedf(last_/60.0,.1),snappedf(g.T/60.0,.1)])
					last_=g.T
			await get_tree().process_frame
			if g.gals_reached()>reached_:
				reached_=g.gals_reached()
				print("%5.1f min  ** NEWCOMER reaches galaxy %d with %d places, %d bubbles, strength %d"%[g.T/60.0,reached_,g.areas.filter(func(x): return x.won).size(),g.total_bubbles(),g.hud.strength(g.fleet_for("all"))])
				g.save(true)
				g.saved()
				DirAccess.copy_absolute(ProjectSettings.globalize_path(g.SAVE),out_().path_join("nc_%d.json"%reached_))
			if int(g.T/25.0)%48==0:
				# somewhere to start again from, every twenty minutes, and just before anything went wrong
				g.save(true)
				g.saved()
				DirAccess.copy_absolute(ProjectSettings.globalize_path(g.SAVE),out_().path_join("nc_at_%d.json"%int(g.T/60.0)))
			if g.won:
				print("%5.1f min  ** NEWCOMER has won"%(g.T/60.0))
				break
			if int(g.T/25.0)%48==0:
				print("%5.1f min  AT %d places, %d bubbles, strength %d, credits %d, awake %d, a second of play takes %.0f ms"%[g.T/60.0,g.areas.filter(func(x): return x.won).size(),g.total_bubbles(),g.hud.strength(g.wd.fleet().filter(func(z): return g.warship(z))),g.res.cr,g.wd.W.size(),(Time.get_ticks_msec()-ms_)/1200.0])
				ms_=Time.get_ticks_msec()
			var q=g.gd.next()
			if str(q[0])!=card_:
				if card_!="" and same_>240.0:
					print("%5.1f min  (that took %.1f minutes)"%[g.T/60.0,same_/60.0])
				card_=str(q[0])
				same_=0.0
				print("%5.1f min  NEXT  %s. %s   [credits %d %+.1f, metal %d %+.1f, glass %d, food %d, water %d, energy %d, bubbles %d, strength %d]"%[g.T/60.0,q[0],q[1],g.res.cr,g.rate.get("cr",0.0),g.res.metal,g.rate.get("metal",0.0),g.res.glass,g.res.food,g.res.water,g.res.energy,g.total_bubbles(),g.hud.strength(g.fleet_for("all"))])
				if not tried.has(card_) and n_<26:
					n_+=1
					tried[card_]=1
					settle()
					await shot("new_%02d"%n_)
			same_+=25.0
			var did_=act_.call(q)
			# somebody told they still need something saves up for it, a while at least
			if did_=="" and not ("Still needed" in str(q[1]) and same_<400.0):
				did_=grow_.call()
			if did_!="":
				note2.call(did_)
				last_=g.T
			elif g.T-last_>240.0:
				gaps_.append([snappedf(last_/60.0,.1),snappedf(g.T/60.0,.1)])
				note2.call("(nothing to do or read for four minutes. credits %d, wants %s)"%[g.res.cr,card_])
				last_=g.T
		print("NEWCOMER quiet stretches ",gaps_)
		if until>2100.0 and g.gd.step<Guide.STEPS.size()-1:
			printerr("SCRIPT ERROR: NEWCOMER is still on lesson ",g.gd.step+1)
		print("NEWCOMER at the end: bubbles %d, places %d, strength %d, credits %d %+.1f, technologies %d, step %d"%[g.total_bubbles(),g.areas.filter(func(x): return x.won).size(),g.hud.strength(g.fleet_for("all")),g.res.cr,g.rate.get("cr",0.0),g.tech.size(),g.gd.step])
		print("DONE")
	if "guide" in want:
		# the tutorial, step by step, then the Next card, goals, great projects, flare-ups and vaults
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}},4242)
		run(2)
		g.ev_t=9e9
		print("GUIDE start ",g.gd.step," ",g.gd.next()[0])
		await shot("guide_0")
		for k in ["cr","ore","metal","crystal","circuits","food","water","energy"]:
			g.res[k]=g.res.get(k,0.0)+60000.0
		for k in ["mining","foundry","farm","ice"]:
			g.build(k)
			run(1.5)
			print("GUIDE step ",g.gd.step," next ",g.gd.next()[0])
		var h=g.seat()
		var ids=Builds.T.keys().filter(func(id): return g.bl.why(h,id)=="")
		print("GUIDE can build ",ids)
		if ids.size()>0:
			g.bl.build(h,ids[0])
		run(1.5)
		print("GUIDE step ",g.gd.step," next ",g.gd.next()[0])
		await shot("guide_1")
		g.stats_.room_seen=1
		run(1)
		g.rp_target=Data.TECH.keys()[0]
		run(1)
		g.stats_.saw_system=1
		run(1)
		print("GUIDE step ",g.gd.step," ",g.gd.next()[0])
		g.stats_.found=1
		run(1)
		g.build("shipyard")
		run(1)
		g.add_ship("frigate",0,h.position+Vector3(30,0,0))
		run(1)
		print("GUIDE step ",g.gd.step," ",g.gd.next()[0])
		for w in g.gd.STEPS.size():
			print("GUIDE check ",w," ",g.gd.done(w))
		g.gd.off=true
		run(1)
		print("GUIDE after skip: ",g.gd.next())
		await shot("guide_2")
		# an idea nobody takes up steps aside, one sent away stays away, and what can't wait never goes
		var noG=func(q):
			printerr("SCRIPT ERROR: GUIDE ",q)
		var said_g=[g.gd.next()[0]]
		for n in 6:
			if not g.gd.can_wait():
				break
			if n==0:
				g.gd.not_now()
			else:
				for m in 100:
					g.T+=10.0
					g.gd.patience(10.0)
					if g.gd.rest.has(g.gd.up_) and float(g.gd.rest[g.gd.up_])>g.T:
						break
			said_g.append(g.gd.next()[0])
		print("GUIDE takes turns: ",said_g)
		if said_g.size()<3 or said_g[0]==said_g[1] or said_g[1]==said_g[2]:
			noG.call("the card says the same thing for ever")
		var dk=g.mine().filter(func(q): return q.kind=="ice")[0]
		g.op.v.gov_fix=10.0
		dk.dead=true
		var d0=g.gd.next()[0]
		for m in 200:
			g.gd.patience(10.0)
		if g.gd.next()[0]!=d0 or g.gd.can_wait() or not d0.begins_with("Rebuild"):
			noG.call("a dark city was put aside: "+str(g.gd.next()))
		dk.dead=false
		g.gd.rest={}
		g.op.v.gov_fix=1.0
		# save and load keeps the step
		g.save()
		var sf=FileAccess.get_file_as_string(g.SAVE)
		print("GUIDE save has gd ",sf.contains("\"gd\""))
		# late systems: goals, great projects, themed events, flare-ups and vaults
		g.late_game()
		run(2)
		g.ev_t=9e9
		for k in 5:
			print("GOALS g%d %s"%[k,str(g.gal_goals(k).map(func(q): return "%s %d/%d"%[q.id,q.n,q.of]))])
		for k in ["cr","metal","crystal","circuits"]:
			g.res[k]=9e6
		for k in 5:
			var w=g.rl.gp_why(k)
			print("GPROJ g%d why '%s' cost %s"%[k,w,g.rl.gp_cost(k)])
			if w=="":
				g.rl.gp_build(k)
		for i in 3000:
			g.outer(1.0)
		print("GPROJ stages ",g.rl.gp," calm ",g.gr.v("calm") if g.gr.has_method("v") else "?")
		var th={}
		for i in 60:
			g.rl.comet={}
			g.rl.happen()
			for it in g.bd.items:
				if str(it.e.get("id","")).begins_with("rl_"):
					th[it.e.h]=1
		g.rl.comet=null
		print("THEV sample ",th.keys().slice(0,8))
		var v0=0
		var vn=0
		for i in 12:
			g.res_t=0.5
			var b4=g.areas.map(func(a): return 0)
			g.old_tick(1.0)
			vn+=int(g.stats_.get("vaults",0))
			run(.2)
		g.routes={}
		g.res.hull=9e5
		g.route_open(0)
		var r0=g.rate.get(g.route_pay(0)[0],0.0)
		g.economy(1.0)
		print("ROUTE open ",g.routes.keys()," pays ",g.route_pay(0)," next card: ",g.gd.next()[0])
		g.res_t=0.5
		g.old_tick(1.0)
		print("ROUTE after flare cut ",g.routes[0].cut)
		for i in 400:
			g.routes_tick(1.0)
		print("ROUTE after 400s cut ",g.routes[0].cut)
		print("FLARE raiders ",g.ships.filter(func(x): return x.side==2).size()," vaults over 12 flare-ups ",g.stats_.get("vaults",0))
		# the big things money buys. each is said once there's plenty, not before, and Show me goes to it
		for k in g.res:
			g.res[k]=100.0
		for k in ["w_work","w_planet","w_job","w_way"]:
			if not g.gd.call(k).is_empty():
				printerr("SCRIPT ERROR: GUIDE %s with nothing in the bank: %s"%[k,g.gd.call(k)])
		for k in g.res:
			g.res[k]=9e6
		for k in ["w_work","w_planet","w_way"]:
			var w_=g.gd.call(k)
			print("GUIDE rich ",k," ",w_)
			if w_.is_empty():
				printerr("SCRIPT ERROR: GUIDE %s has nothing to say to somebody with nine million"%k)
				continue
			g.gd.go(w_[2])
			run(.3)
			if g.hud.panel=="":
				printerr("SCRIPT ERROR: GUIDE %s shows nothing"%k)
		var pl_=g.rl.sites.filter(func(s): return s.k==0 and s.o!=0)[0]
		pl_.o=0
		var jb_=g.gd.w_job()
		print("GUIDE rich w_job ",jb_)
		if jb_.is_empty():
			printerr("SCRIPT ERROR: GUIDE an empty planet gets no job")
		else:
			g.gd.go(jb_[2])
			run(.3)
			print("GUIDE shows ",g.sel_site.name if g.sel_site!=null else "nothing")
		g.res.metal=0.0
		print("GUIDE short of metal: ",g.gd.w_work())
		g.gd.go("galaxy_1")
		for i in 80:
			g.camera(.1)
		g.hud.refresh()
		run(1)
		g.hud.toasts=[]
		await shot("guide_gal")
		print("DONE")
	if "snd" in want:
		# the new sounds: each galaxy's air, the room sounds, turret fire and the enemy stings all load and get picked
		g.hud.menu(false)
		g.late_game()
		run(2)
		g.ev_t=9e9
		var miss=[]
		for n in g.au.SFX:
			if g.au.snd[n].stream==null:
				miss.append(n)
		print("SND sfx loaded ",g.au.SFX.size()-miss.size()," missing ",miss)
		for th in ["raiders","undead","machines","swarm","shard","abyss","dominion"]:
			print("SND loop g_%s %s"%[th,g.au.stream("g_"+th)!=null])
		g.cd_g=Cosmos.VIEW[2]
		for i in 60:
			g.camera(.1)
			g.au.tick(.2)
		print("SND far: galaxy air ",g.au.gal_k," vol ",snappedf(g.au.gal_p.volume_db,.1))
		var h=g.seat()
		g.focus(h,60)
		for i in 60:
			g.camera(.1)
			g.au.tick(.2)
		for id in ["workshop","market","chapel","battery"]:
			if not h.blds.has(id):
				h.blds.append(id)
			g.room.open(h,id)
			for i in 60:
				g.au.tick(.2)
				run(.05)
			print("SND room %s plays %s vol %.1f, city %.1f"%[id,g.au.room_k,g.au.room_p.volume_db,g.au.city_p.volume_db])
			g.room.close() if g.room.has_method("close") else null
			for i in 40:
				g.au.tick(.2)
				run(.05)
		h.blds=["battery","lantern","flak"]
		var p=h.position+Vector3(h.radius()+15,0,0)
		g.add_ship("corvette",2,p)
		g.focus(h,60)
		for i in 30:
			g.camera(.1)
		var c0=g.au.last.duplicate()
		run(4)
		print("SND turrets heard ",g.au.last.keys().filter(func(k): return k.begins_with("t_") and g.au.last[k]!=c0.get(k,-1)))
		Data.GAL[Data.gal_of(g.view)].theme="swarm"
		var c1=g.au.last.duplicate()
		g.spawn_sig(h.position+Vector3(80,0,0),h)
		print("SND sting ",g.au.last.keys().filter(func(k): return k.begins_with("s_") and g.au.last[k]!=c1.get(k,-1)))
		print("DONE")
	if "annex" in want:
		# buildings seen from outside: decks low on the glass, away from the roads
		g.hud.menu(false)
		g.late_game()
		run(2)
		g.ev_t=9e9
		g.hud.show_panel("")
		g.hud.toasts=[]
		var sets=[["workshop","market","lab"],["greenhouse","refinery","reactor"],["chapel","archive","battery"],["lantern","arc","flak"],["prism","depth","spire"]] if not OS.has_environment("NEWAX") else [["observatory","bathhouse","theatre"],["theatre"],["bathhouse"],["observatory"],["lab"]]
		var L=g.mine().filter(func(c): return c.kind!="home").slice(0,4)
		L.push_front(g.seat())
		for i in L.size():
			L[i].blds=sets[i]
		run(2)
		for i in L.size():
			var c=L[i]
			print("ANNEX %s blds %s decks %d roads %d"%[c.title,c.blds,c.ax.size(),g.links.filter(func(l): return l.a==c or l.b==c).size()])
			g.focus(c,c.radius()*3.4)
			g.follow=null
			g.ct_g=c.position
			g.cp_g=.1
			g.hud.bigt.l=0.0
			g.cy_g=.7+i*.9
			settle()
			run(.3)
			g.hud.toasts=[]
			await shot("annex_%d"%i)
		# a closer look at one deck
		var c=L[0]
		var dk=c.ax[0]
		g.ct_g=dk.global_transform*Vector3(10.3,-5.0,0)
		g.hud.bigt.l=0.0
		g.cd_g=c.radius()*.9
		g.cp_g=.2
		g.cy_g=-dk.rotation.y-c.rotation.y+PI/2
		settle()
		run(.3)
		await shot("annex_close")
		print("DONE")
	if "ending" in want:
		# the throne: extra choices for how you played, the score, and New game+
		g.hud.menu(false)
		g.diff=2
		g.late_game()
		run(2)
		g.ev_t=9e9
		g.stats_.kills=500
		g.hired=5
		g.rl.gp={0:3,1:3,2:2}
		var e=g.throne_choice()
		print("END options ",e.o.map(func(o): return o.fx.ending))
		g.won=true
		run(1)
		print("END event up ",g.ev!=null and g.ev.e.id=="throne")
		g.choose(3)
		print("END ending ",g.eco.ending," raid mult check ",Econ.ENDS[g.eco.ending][0])
		g.close_event()
		run(.5)
		var sc=g.score()
		print("END score ",sc.total," rank ",sc.rank," mult ",sc.mult)
		await shot("ending")
		var cr0=g.crew.duplicate()
		var te0=g.tech.size()
		var f0=g.founder.get("name","")
		var gs0=Data.gseed
		g.hud.menu(false)
		g.new_game_plus()
		run(3)
		print("NGP ng ",g.ng," founder kept ",g.founder.get("name","")==f0," crew kept ",g.crew==cr0," tech ",te0,"->",g.tech.size()," hired ",g.hired," new map ",Data.gseed!=gs0," diff ",g.diff," ending reset '",g.eco.ending,"'")
		var p=g.seat().position+Vector3(200,0,0)
		var q=g.add_ship("frigate",2,p)
		var q2=g.add_ship("frigate",0,p+Vector3(9,0,0))
		print("NGP enemy hp ",snappedf(q.maxhp,1)," vs own ",snappedf(q2.maxhp,1)," ng_k ",g.ng_k())
		g.save()
		var sf=FileAccess.get_file_as_string(g.SAVE)
		print("NGP saved ng ",sf.contains("\"ng\":1"))
		for dd in 4:
			g.diff=dd
			var m=g.gt.mark("ball",Vector3.ZERO,2.0,10.0,{})
			print("DIFF %d warning %.2fs"%[dd,m.T])
			g.gt.marks.erase(m)
			if m.n:
				m.n.queue_free()
		print("DONE")
	if "closing" in want:
		# the game is closed just as somebody comes down to a city, forty times over. it must never wait for ever, and it must have saved
		g.hud.menu(false)
		g.late_game()
		run(2)
		var L9=g.mine().filter(func(c): return c.lod==0 and c.mi.mesh!=null)
		if L9.is_empty():
			g.focus(g.mine()[0],30.0)
			settle()
			run(1.0)
			L9=g.mine().filter(func(c): return c.lod==0 and c.mi.mesh!=null)
		var n9=0
		for i in 40:
			g.sld.shut=false
			var c9=L9[i%L9.size()]
			g.sld.near(c9)
			n9+=int(g.sld.wait_.size()>0)
			if i%4==0:
				OS.delay_msec(i%7)
			var t9=Time.get_ticks_msec()
			g.sld.clear()
			if i%10==0:
				print("CLOSING %d waited %d ms, was at work %d times"%[i,Time.get_ticks_msec()-t9,n9])
			if i%5==0:
				await get_tree().process_frame
		if n9<30:
			printerr("SCRIPT ERROR: CLOSING nothing was being worked on")
		print("DONE")
	if "quit" in want:
		# closes the way a player does, WAIT seconds after a busy late game appears. OLDWAY=1 closes without the care g.leave() takes, to see the engine hang
		g.hud.menu(false)
		g.late_game()
		run(2)
		var w_=float(OS.get_environment("WAIT")) if OS.has_environment("WAIT") else 0.0
		var t_=Time.get_ticks_msec()
		while Time.get_ticks_msec()-t_<w_*1000.0:
			await get_tree().process_frame
		if OS.has_environment("OLDWAY"):
			print("DONE closing the old way")
			get_tree().quit()
			return
	if "saga" in want:
		# crew stories to the end, every captain met three times and beaten, the weather, and deeds
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.party=9e9
		g.nest_t=9e9
		g.rv.next=9e9
		run(2)
		g.hud.show_panel("")
		for k in Data.CREW:
			g.crew[k]=3
			g.gr.xp[k]=g.gr.xp.get(k,0.0)
		for k in Data.RES:
			g.res[k]=90000.0
		for k in Data.CREW:
			g.bd.items=[]
			var g0=g.gr.sum.duplicate()
			var steps=0
			while (not g.sg.crew.has(k) or g.sg.crew[k].w!="end") and steps<40:
				steps+=1
				for o in Data.CREW:
					if o!=k and g.sg.crew.has(o):
						g.sg.crew[o].nt=9e9
				if g.sg.crew.has(k):
					g.sg.crew[k].nt=0.0
					if g.sg.crew[k].w=="task":
						g.sg.crew[k].b=-9999
				g.sg.crew_tick()
				for q in g.bd.items.duplicate():
					if q.e.id=="saga_"+k:
						g.bd.open(q.id)
						if g.sg.crew[k].s==2 and k in ["iona","voss"]:
							await shot("saga_"+k)
					g.choose(g.ev.e.o.size()-1 if k!="voss" else 0)
					if k=="mara":
						await shot("saga_mara%d"%g.sg.crew[k].s)
					g.close_event()
			var d=[]
			for f in g.gr.sum:
				if absf(g.gr.sum[f]-g0.get(f,0.0))>.0001:
					d.append("%s %+.2f"%[f,g.gr.sum[f]-g0.get(f,0.0)])
			print("SAGA story ",k," steps ",steps," end ",g.sg.crew[k].w," kept ",d," | ",g.sg.line(k))
		g.hud.show_panel("crew")
		g.hud.toasts=[]
		run(.3)
		await shot("saga_people")
		g.hud.show_panel("")
		g.save()
		g.load_game()
		run(1)
		print("SAGA after load told ",g.sg.told()," gifts ",g.sg.gifts().size())
		g.hud.show_panel("")
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.party=9e9
		g.nest_t=9e9
		g.rv.next=9e9
		g.T=maxf(g.T,5000.0)
		for th in Stories.CAPT:
			Data.GAL[0].theme=th
			var out=[]
			for m in 3:
				for x in g.ships.duplicate():
					if x.side==2:
						g.gone(x)
						g.ships.erase(x)
						x.queue_free()
				g.sg.here=null
				for x in g.ships:
					if x.side==0:
						x.position=Vector3(-900,0,900)
						x.home=x.position
						x.tgt=null
						x.order="idle"
				g.sg.arrive(th,g.seat().position+Vector3(230,30,190),g.mine()[1])
				var cs=g.sg.here.s
				run(2.0)
				if m==0:
					g.follow=null
					g.ct_g=cs.position
					g.ct=g.ct_g
					g.cd_g=30.0
					g.cd=30.0
					g.cp_g=.3
					cs.cloak=false
					cs.view(g.cam.global_position)
					g.hud.bigt.l=0.0
					await shot("capt_"+th)
				var c0=g.res.cr
				if m<2:
					g.hurt(cs,cs.maxsh+cs.maxhp*.7,null)
					run(1.0)
					out.append(cs.order if is_instance_valid(cs) else "gone")
					g.gone(cs)
					g.ships.erase(cs)
					cs.queue_free()
					run(.6)
					run(.6)
				else:
					g.hurt(cs,1e9,null)
					run(.6)
					if g.sg.here!=null:
						for i in 70:
							run(.1)
						if g.sg.here!=null and g.sg.here.s!=null:
							out.append("rose again")
							g.hurt(g.sg.here.s,1e9,null)
							run(.6)
					out.append("dead %s, +%d credits"%[g.sg.capt[th].dead,g.res.cr-c0])
			print("SAGA captain ",Stories.CAPT[th].n," ",out)
		print("SAGA captains beaten ",g.stats_.get("capts",0))
		Data.GAL[0].theme="raiders"
		g.sg.capt.swarm.dead=false
		g.hud.show_panel("missions")
		run(.3)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("saga_wanted")
		g.hud.show_panel("journal")
		await shot("saga_deeds")
		g.hud.show_panel("")
		g.focus(g.seat(),150)
		g.cp_g=.3
		settle()
		g.follow=null
		for k in ["meteors","storm","lights"]:
			g.sg.start(k,0,1.0)
			run(13.0 if k!="meteors" else 9.5)
			g.ct_g=g.seat().position+(Vector3(40,30,-20) if k=="meteors" else Vector3(0,30,0))
			g.cd_g=150.0
			g.cp_g=.12 if k!="meteors" else .3
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("sky_"+k)
			var w=g.sg.words()
			for i in 100:
				if g.sg.sky!=null:
					run(1.0)
			print("SAGA sky ",k," said '",w,"' ended ",g.sg.sky==null," meteors down ",g.stats_.get("meteors",0)," left behind ",g.sg.rocks.size()+g.sg.veils.size())
		# a festival in every kind of city
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		for k in Stories.FEST:
			var L=g.mine().filter(func(c): return c.kind==k and not c.dead)
			if L.is_empty():
				print("SAGA no ",k)
				continue
			L[0].hp=L[0].maxhp
			g.bd.items=[]
			g.sg.invite(L[0])
			g.bd.open(g.bd.items[0].id)
			if k=="home":
				await shot("fest_card")
			var m0=g.mult(L[0])
			g.choose(0)
			g.close_event()
			g.cine={}
			g.hud.show_panel("")
			var ok_=g.sg.fest!=null
			print("SAGA festival ",k," on ",ok_," output x",snappedf(g.mult(L[0])/m0,.01))
			if k in ["home","garden","shipyard","ice"]:
				g.follow=null
				g.focus(L[0],L[0].radius()*4.2)
				g.cp_g=.22
				g.cy_g=.8
				settle()
				for i in 26:
					g._process(.1)
					await get_tree().process_frame
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("fest_"+k)
			g.sg.fest.t=9e9
			g.sg.fest_tick(.1)
			if g.sg.lamps.size()>0 or g.sg.fest!=null:
				print("SAGA festival left something behind")
		g.sg.acc=9.0
		for i in 60:
			g.sg.deed_tick()
		print("SAGA deeds ",g.sg.deeds.size()," of ",Stories.DEEDS.size())
		g.save()
		g.load_game()
		print("SAGA deeds after load ",g.sg.deeds.size()," captains ",g.sg.capt.size())
		print("DONE")
	if "feats" in want:
		# the big jobs: each one won and each one lost, with pictures, and a save in the middle
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		g.party=9e9
		g.nest_t=9e9
		g.rv.next=9e9
		g.res_t=9e9
		run(2)
		g.hud.show_panel("")
		var B=g.bj
		var calm=func():
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.party=9e9
			g.nest_t=9e9
			g.rv.next=9e9
			g.res_t=9e9
			g.bj.next=9e9
		for k in ["convoy","siege","yard"]:
			for win in [true,false]:
				calm.call()
				B.offer=null
				B.on=null
				B.make(k)
				if B.offer==null:
					print("FEATS no place for ",k)
					continue
				if k=="convoy" and not win:
					B.offer.to=0
					B.offer.c=int(g.factions[0].cities[0])
					B.offer.nm=g.factions[0].name
				if win and k!="convoy":
					B.offer.a=0
					g.wd.look(0)
					if k=="siege":
						var cc=g.mine().filter(func(c): return c.kind=="mining")[0]
						B.offer.c=cc.id
						B.offer.nm="the Mining World"
				if k=="convoy" and win:
					g.hud.show_panel("missions")
					g.hud.toasts=[]
					run(.2)
					await shot("feat_card")
					g.hud.show_panel("")
				var tx=[B.title(B.offer),int(B.budget())]
				var d0=B.done[k]
				var l0=B.lost
				B.take()
				if k=="yard" and not win:
					B.on.T=12.0
				g.hud.bigt.l=0.0
				var t=0.0
				var shotdone=false
				var most=0
				var spent={}
				while B.on!=null and t<950.0:
					run(1.0)
					t+=1.0
					var foes=[]
					for i in g.wd.live():
						g.wd.enter(i)
						for s in g.ships:
							if s.has_meta("feat") and s.hp>0:
								foes.append(s)
					g.wd.enter(g.view)
					most=maxi(most,foes.size())
					if win and not shotdone and ((k=="convoy" and t>22) or (k=="siege" and B.on!=null and B.on.wave>=1 and B.on.nx<46.0) or (k=="yard" and t>3)):
						shotdone=true
						B.show()
						if k=="siege":
							g.ct_g=g.wd.city(B.on.c).position
							g.cd_g=120.0
						g.cp_g=.35
						g.cd_g=110.0 if k!="yard" else 90.0
						settle()
						g.hud.toasts=[]
						g.hud.bigt.l=0.0
						await shot("feat_"+k)
						g.follow=null
					if win:
						if t>30.0 or k=="yard":
							for s in foes:
								var ar=s.ar
								g.wd.enter(ar)
								if is_instance_valid(s) and int(t)%14==0:
									g.hurt(s,1e9,null)
						g.wd.enter(g.view)
						if k=="yard" and t>20.0:
							for c in g.cities:
								if B.on!=null and c.id==B.on.c:
									g.hurt(c,1e9,null)
									break
					elif k=="convoy" and t>20.0 and B.on!=null:
						for s in B.alive():
							g.wd.enter(s.ar)
							g.hurt(s,1e9,null)
						g.wd.enter(g.view)
					elif k=="siege" and t>36.0 and B.on!=null:
						g.wd.enter(B.on.a)
						var c=g.wd.city(B.on.c)
						g.hurt(c,1e9,null)
						g.wd.enter(g.view)
				print("FEATS ",k," ",tx," ended after ",int(t),"s  won ",B.done[k]-d0," lost ",B.lost-l0," most enemies at once ",most," still marked ",g.ships.filter(func(s): return s.has_meta("feat")).size()," yards left ",g.nem_cities().size())
				for x in g.ships.duplicate():
					if x.side in [1,2]:
						g.gone(x)
						x.queue_free()
		print("FEATS kept for good ",B.gifts()," deeds count ",g.sg.count("j1"))
		calm.call()
		B.make("yard")
		B.take()
		run(3)
		g.save()
		g.load_game()
		run(1)
		print("FEATS after a save in the middle: on ",g.bj.on!=null," done ",g.bj.total()," yards ",g.nem_cities().size()," strays ",g.ships.filter(func(s): return s.side==1 and s.local).size()," next in ",int(g.bj.next))
		print("DONE")
	if "near" in want:
		# the neighbours: both stories end to end, what they build, and a save half way
		g.hud.menu(false)
		g.late_game()
		g.party=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		g.rv.next=9e9
		g.ev_t=9e9
		g.nest_t=9e9
		g.res_t=9e9
		run(1)
		var N=g.nb
		g.bd.items=[]
		for i in 2:
			g.factions[i].rel=20.0
		g.T+=3000.0
		for k in 3:
			g.ev_t=9e9
			run(2)
		print("NEAR nobody comes while they don't like you: ",N.q.map(func(x): return x.w))
		g.hud.show_panel("diplomacy")
		g.hud.toasts=[]
		run(.2)
		await shot("near_panel")
		g.hud.show_panel("")
		var g0=g.gr.sum.duplicate()
		for i in 2:
			g.factions[i].rel=90.0
			for s in 3:
				var t=0
				while N.q[i].w!="card" and t<400:
					g.crew={}
					g.bd.items=g.bd.items.filter(func(x): return str(x.e.get("id","")).begins_with("near_%d"%i))
					g.ev_t=9e9
					g.bj.next=9e9
					run(1.0)
					t+=1
					g.T+=5.0
				var it=g.bd.items.filter(func(x): return x.e.get("id","")=="near_%d"%i)
				if it.is_empty():
					print("NEAR no card ",i," ",s," ",N.q[i])
					break
				g.bd.open(it[0].id)
				run(.1)
				if s==0 or s==2:
					g.hud.toasts=[]
					await shot("near_card%d%d"%[i,s])
				var tx=g.ev.e.o.map(func(o): return o.l)
				g.choose(i)
				g.close_event()
				print("NEAR ",i," part ",s+1," after ",t,"s ",tx," -> ",N.q[i].w," ",N.line(i))
				if s==0 and i==0:
					g.save()
					g.load_game()
					run(1)
					print("NEAR after a save: ",N.q[0])
				if N.q[i].w=="task":
					var tk=Stories.NEAR[i].ch[s].task
					g.stats_[tk.k]=g.stats_.get(tk.k,0)+tk.n
					if tk.k=="deals":
						g.eco.done_n+=tk.n
		run(2)
		print("NEAR told ",N.told()," nodes ",N.nodes.map(func(x): return [x.i,x.p.round()])," gifts ",N.gifts()," deeds ",g.sg.count("h1"))
		var near_=N.nodes.map(func(x): var m=9e9; for c in g.cities: m=minf(m,c.position.distance_to(x.p)-c.radius()); return int(m))
		print("NEAR clear of the nearest bubble by ",near_)
		for x in N.nodes:
			g.follow=null
			g.ct_g=x.p
			g.cd_g=44.0
			g.cp_g=.3
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("near_built%d"%x.i)
		if N.nodes.size()>0:
			g.ct_g=N.nodes[0].p*.6
			g.cd_g=190.0
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("near_wide")
		g.save()
		g.load_game()
		run(3)
		print("NEAR reloaded: told ",g.nb.told()," standing ",g.nb.nodes.filter(func(x): return is_instance_valid(x.n)).size())
		print("DONE")
	if "photo" in want:
		g.hud.menu(false)
		g.late_game()
		g.party=9e9
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		run(2)
		var c=g.mine()[1]
		g.hud.show_panel("")
		g.focus(c,c.radius()*3.4)
		g.cp_g=.28
		settle()
		var P=g.ph
		var sp=g.speed
		var key=func(k):
			var e=InputEventKey.new()
			e.keycode=k
			e.pressed=true
			g._unhandled_input(e) if g.has_method("_unhandled_input") else g._input(e)
		key.call(KEY_O)
		print("PHOTO open ",P.on," time ",g.speed," interface ",g.hud.visible)
		P.idle=0.0
		P.tick(.01)
		settle()
		await shot("photo_bar")
		for L in Photo.LOOK.size():
			P.i=[L%4,0,L,L%4]
			P.soft=float(L%3)
			P.idle=9.0
			P.apply()
			for k in 30:
				P.tick(.03)
			settle()
			await shot("photo_%d"%L)
		var p1=await P.take()
		var p2=await P.take()
		print("PHOTO saved ",p1," and ",p2," note ",P.note.text.left(20))
		if p1!="":
			var im=Image.load_from_file(p1)
			print("PHOTO size ",im.get_size())
		key.call(KEY_ESCAPE)
		print("PHOTO closed ",not P.on," time back ",g.speed==sp," interface ",g.hud.visible," colours off ",not g.env.adjustment_enabled," blur off ",g.cam.attributes==null," menu shut ",g.hud.menu_n==null)
		g.enter_pilot()
		run(1)
		if g.pilot!=null:
			P.open()
			P.tick(.01)
			settle()
			print("PHOTO from the cockpit: following ",g.follow==g.pilot," time ",g.speed)
			await shot("photo_ship")
			P.close()
			run(1)
			print("PHOTO still flying ",g.pilot!=null," time ",g.speed)
		print("DONE")
	if "pics" in want:
		# the photographs on the interface's cards, taken in the game: _tools/pics.sh
		var only=OS.get_environment("PICS").split(",",false)
		var D="res://icons/pic/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(D))
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		g.party=9e9
		g.nest_t=9e9
		g.rv.next=9e9
		g.res_t=9e9
		g.hud.visible=false
		var snap=func(n):
			for i in 4:
				await RenderingServer.frame_post_draw
			var im=get_viewport().get_texture().get_image()
			im.resize(960,540,Image.INTERPOLATE_LANCZOS)
			im=im.get_region(Rect2i(48,0,864,540))
			im.resize(480,300,Image.INTERPOLATE_LANCZOS)
			im.save_jpg(ProjectSettings.globalize_path(D+n+".jpg"),.88)
			print("pic ",n)
		var far=Vector3(260,330,-200)
		for k in ["home","mining","foundry","ice","farm","energy","garden","research","shipyard","military"]:
			if only.size()>0 and not "c_"+k in only:
				continue
			var c=g.add_city(k,far,0,4)
			run(3)
			g.follow=null
			g.focus(c,c.radius()*3.15)
			g.cp_g=.36
			g.cy_g=.7
			g.ct_g=c.position+Vector3(0,-c.radius()*.06,0)
			settle()
			run(.4)
			await snap.call("c_"+k)
			g.cities.erase(c)
			c.queue_free()
		for k in Data.SHIP:
			if k in ["core","node","gun"] or (only.size()>0 and not "s_"+k in only):
				continue
			var s=g.add_ship(k,0,far)
			s.order="idle"
			run(.3)
			s.position=far
			g.speed=0.0
			g.follow=null
			g.ct_g=far
			g.cd_g=s.size()*(1.12 if k!="carrier" else .95)
			g.cp_g=.34
			g.cy_g=2.5
			for i in 4:
				s.position=far
				s.rotation=Vector3(0,1.7,0)
				settle()
				await get_tree().process_frame
			await snap.call("s_"+k)
			g.speed=1.0
			g.gone(s)
			g.ships.erase(s)
			s.queue_free()
		for k in ["lock","mirror","reed","choir","cantor","rib","unheard","cathedral","throne","fort","post"]:
			if only.size()>0 and not "g_"+k in only:
				continue
			g.gt.wipe()
			g.gt.clear()
			for s in g.ships.duplicate():
				if s.side==4 or s.boss!=null:
					g.ships.erase(s)
					s.queue_free()
			var b=g.gt.wake_body(k,"0-1",4,Vector3(-260,60,-120),g.portals[0])
			if k in ["rib","unheard"]:
				g.gt.wake(b)
				b.hid=false
				run(9.0 if k=="rib" else 3.0)
				b.s.cloak=false
			g.follow=null
			g.cinematic=0
			g.ct_g=b.s.position
			g.cd_g={rib=48,cathedral=74,throne=96,reed=27,choir=60,cantor=84,lock=64,mirror=25,unheard=50,fort=56,post=52}[k]
			g.cp_g=.24
			g.cy_g=.7
			g.ct=g.ct_g
			g.cd=g.cd_g
			g.cine={}
			settle()
			run(.2)
			g.ct_g=b.s.position
			settle()
			await snap.call("g_"+k)
		g.gt.wipe()
		g.gt.clear()
		for w in Econ.WORKS:
			# the great works, finished, out on their own
			if only.size()>0 and not "w_"+w.id in only and not "w_" in only:
				continue
			var n_=MeshInstance3D.new()
			n_.mesh=City.mesh(w.mesh)
			var wm=City.city_mat()
			wm.set_shader_parameter("gain",1.15)
			wm.set_shader_parameter("glow",1.5)
			City.skin(n_,wm)
			g.net.add_child(n_)
			var bb=n_.mesh.get_aabb()
			n_.position=far-bb.get_center()
			g.follow=null
			g.ct_g=far
			g.cd_g=bb.size.length()*1.28
			g.cp_g=.34
			g.cy_g=.7+PI
			for q in g.ships:
				q.visible=false
			settle()
			run(.2)
			await snap.call("w_"+w.id)
			n_.queue_free()
		for id in Realm.FAC:
			# planet jobs: each one a small scene on the ground, or in the sky over it
			if only.size()>0 and not "f_"+id in only and not "f_" in only:
				continue
			var st_=fac_scene(id,far)
			g.follow=null
			g.ct_g=far+Vector3(0,3.5,0)
			g.cd_g=52.0
			g.cp_g=.23
			g.cy_g=.6+PI
			for q in g.ships:
				q.visible=q.has_meta("pose")
			for q in g.cities:
				q.visible=q.has_meta("pose")
			for q in g.links:
				q.node.visible=false
			if g.planet!=null:
				g.planet.visible=false
			settle()
			run(.2)
			await snap.call("f_"+id)
			st_.queue_free()
			for q in g.ships.duplicate():
				if is_instance_valid(q) and q.has_meta("pose"):
					g.gone(q)
					q.queue_free()
			for q in g.cities.duplicate():
				if q.has_meta("pose"):
					g.cities.erase(q)
					q.queue_free()
		for id in Builds.T:
			if only.size()>0 and not "b_"+id in only:
				continue
			var c=g.mine().filter(func(x): return x.kind=="garden")[0]
			if Builds.T[id].has("gun"):
				# guns are photographed from outside, on their deck
				c.blds=[id]
				run(4)
				if c.ax.is_empty():
					continue
				var dk=c.ax[0]
				g.follow=null
				g.ct_g=dk.global_transform*Vector3(10.1,-4.1,0)
				g.cd_g=c.radius()*.42
				g.cp_g=.24
				g.cy_g=-dk.rotation.y-c.rotation.y+PI/2+.55
				settle()
				run(.3)
				await snap.call("b_"+id)
				c.blds=[]
				continue
			g.room.open(c,id)
			Folk.arrive(true)
			for i in int({theatre=112,bathhouse=115,battery=60}.get(id,25)):
				g._process(.1)
			await snap.call("b_"+id)
			g.room.close()
		print("DONE")
	if "haul" in want:
		# haulers that really carry things: between the neighbours, for home, for outposts awake and asleep, and lost with all aboard
		g.hud.menu(false)
		seed(7)
		g.late_game()
		var W=g.wd
		var R=g.tr
		g.op.v.keep_t=30.0
		var calm=func():
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.nest_t=9e9
			for i in W.W:
				W.W[i].party=9e9
				W.W[i].nest_t=9e9
		calm.call()
		run(3.0)
		print("HAUL prices ore C %.2f A %.2f  food C %.2f A %.2f"%[R.price(0,"ore"),R.price(1,"ore"),R.price(0,"food"),R.price(1,"food")])
		for s in g.ships.duplicate():
			if s.side==0 and s.cls in Data.FREIGHT and s.duty.is_empty():
				g.gone(s)
				s.queue_free()
		var h=g.seat()
		var F=[]
		for k in ["freighter","hauler","bulk"]:
			F.append(g.add_ship(k,0,h.position+Vector3(30,5,20)))
		var c0=R.earned
		var seen={}
		var t0=g.T
		for k in 130:
			run(2.0,.2)
			calm.call()
			for s in F:
				if is_instance_valid(s):
					seen[R.doing(s).left(60)]=1
		print("HAUL after %d s: earned %d, each made %s"%[g.T-t0,R.earned-c0,str(F.map(func(s): return [s.cls,int(s.get_meta("made",0.0))]))])
		print("HAUL what they did ",seen.keys().slice(0,14))
		g.eco.auto={}
		g.res.metal=500.0
		g.eco.auto.metal=["buy",3000.0]
		g.eco.auto.food=["sell",200.0]
		var m0=g.res.metal
		var f0=g.res.food
		for k in 70:
			run(2.0,.2)
			calm.call()
		print("HAUL standing orders: metal %d -> %d, food %d -> %d"%[m0,g.res.metal,f0,g.res.food])
		g.eco.auto={}
		var i=W.W.keys().filter(func(x): return x!=0 and W.hub(x)!=null)[0]
		for k in Data.K:
			R.store(i)[k]=20.0
		R.store(i).crystal=900.0
		g.areas[i].rate={crystal=.4,food=-.5,water=-.4}
		var j0=g.res.crystal
		print("HAUL outpost ",Data.AREAS[i].name," wants food ",int(R.want(i,"food"))," spare crystal ",int(R.spare(i,"crystal")))
		for k in 90:
			run(2.0,.2)
			calm.call()
		print("HAUL awake outpost: crystal there %d, food there %d, crystal home %+d"%[R.store(i).crystal,R.store(i).food,g.res.crystal-j0])
		g.op.v.keep_n=0.0
		g.op.v.keep_t=.5
		for k in 30:
			run(3.0,.2)
			calm.call()
		R.store(i).crystal=900.0
		R.store(i).food=5.0
		var w0=W.Z.keys()
		var far_=0
		j0=g.res.crystal
		for k in 110:
			run(2.0,.2)
			calm.call()
			far_=maxi(far_,R.far.size())
		print("HAUL asleep ",w0," still asleep ",W.Z.keys(),": crystal there %d, food there %d, crystal home %+d, most ships in between %d"%[R.store(i).crystal,R.store(i).food,g.res.crystal-j0,far_])
		var n0=R.mine_().size()
		g.save()
		g.load_game()
		calm.call()
		run(2.0)
		print("HAUL after a save: haulers ",n0,"->",R.mine_().size()," earned kept ",R.earned>0)
		var v=g.ships.filter(func(s): return s.side==0 and s.has_meta("cg"))
		var t=0
		while v.is_empty() and t<150:
			run(2.0)
			t+=2
			calm.call()
			v=g.ships.filter(func(s): return s.side==0 and s.has_meta("cg"))
		if v.size()>0:
			var l0=R.lost
			g.hurt(v[0],1e9,null)
			print("HAUL sunk with cargo: lost value ",int(R.lost-l0)," said ",g.journal[0].s)
		g.hud.show_panel("market")
		for q in ["prices","haulers","stock"]:
			g.hud.ktab=q
			g.hud.refresh()
			g.hud.toasts=[]
			run(.2)
			await shot("haul_"+q)
		g.hud.show_panel("")
		v=g.ships.filter(func(s): return s.side==0 and s.cls in Data.FREIGHT and s.duty.is_empty())
		if v.size()>0:
			g.focus(v[0],40.0)
			g.cp_g=.35
			settle()
			run(1.0)
			g.hud.toasts=[]
			await shot("haul_ship")
		g.op.v.keep_n=5.0
		g.op.v.keep_t=5.0
		print("DONE")
	if "front" in want:
		# the bigger map: is it sound, can ground be taken, held, lost and won back, and do ranks and roles do what they say
		var bad=[]
		var behind=[0,0,0]
		for sd in 120:
			Data.make((sd/3)*137+5,1+sd%3)
			var T_=g.this_side()
			var beyond=Data.GAL[4].areas.filter(func(x): return x!=13 and not x in T_)
			behind[sd%3]+=beyond.size()
			if not Gates.edges().any(func(e): return 13 in e and (e[0] in T_ or e[1] in T_)):
				bad.append("%d no way to the Throne"%sd)
			if sd%3>0 and beyond.size()>0:
				bad.append("%d still hides %d places behind the Throne"%[sd,beyond.size()])
			var N=Data.AREAS.size()
			var nm={}
			for a in Data.AREAS:
				nm[a.name]=nm.get(a.name,0)+1
			if nm.size()!=N:
				bad.append("%d names repeat"%sd)
			for k in 5:
				var G=Data.GAL[k].areas
				var st=[G[0]]
				var see={G[0]:1}
				while st.size()>0:
					var c=st.pop_back()
					for e in Gates.edges():
						if not c in e:
							continue
						var o=e[1] if e[0]==c else e[0]
						if o in G and not see.has(o):
							see[o]=1
							st.append(o)
				if see.size()!=G.size():
					bad.append("%d galaxy %d cut off"%[sd,k])
				# no lane may lead round a guardian
				var see2={G[0]:1}
				st=[G[0]]
				while st.size()>0:
					var c=st.pop_back()
					for o in Data.lanes(c):
						if not see2.has(o):
							see2[o]=1
							st.append(o)
				for i in see2:
					if i<14 and i!=G[0]:
						bad.append("%d galaxy %d guardian bypassed"%[sd,k])
			if Data.lanes(0).size()<2:
				bad.append("%d home has %d lanes"%[sd,Data.lanes(0).size()])
		print("FRONT maps checked 120, places ",Data.AREAS.size()," faults ",bad.slice(0,6)," hidden behind the Throne: 8.5 maps ",behind[0],", 8.6 maps ",behind[1],", new maps ",behind[2])
		if bad.size()>0:
			printerr("SCRIPT ERROR: FRONT ",bad.slice(0,6))
		var SD=4242
		while true:
			Data.make(SD,true)
			if Data.lanes(Data.lanes(0)[0]).any(func(x): return x!=0 and not x in Data.lanes(0)):
				break
			SD+=1
		g.hud.menu(false)
		var tt=Time.get_ticks_msec()
		g.new_game({name="Elias Vale",look="elias",mods={}},SD)
		print("FRONT new game in ",Time.get_ticks_msec()-tt," ms, places ",Data.AREAS.size()," known ",g.wd.all())
		var W=g.wd
		var F=g.fn
		var calm=func():
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.nest_t=9e9
			for i in W.W:
				W.W[i].party=9e9
				W.W[i].nest_t=9e9
		calm.call()
		run(2.0)
		var i=Data.lanes(0)[0]
		print("FRONT ",Data.AREAS[i].name," (",Data.AREAS[i].gd,") garrison ",int(F.garrison(i))," why not settle: ",W.found_why(i))
		# what a garrison is worth has to survive research, a sleep and a save
		var hd_=W.all().filter(func(x): return x!=i and F.garrison(x)>0.0)
		if hd_.size()>0:
			var gi=hd_[0]
			W.enter(gi)
			for s in g.ships.duplicate():
				if s.has_meta("gar"):
					g.gone(s)
					s.queue_free()
			F.dig_in(gi,30000.0)
			W.store()
			W.enter(0)
			var v0=F.garrison(gi)
			W.apply_all()
			var v1=F.garrison(gi)
			W.doze(gi)
			var asl=W.Z.has(gi)
			W.enter(gi)
			W.enter(0)
			var v2=F.garrison(gi)
			g.save()
			g.load_game()
			calm.call()
			W=g.wd
			F=g.fn
			W.enter(gi)
			W.enter(0)
			var v3=F.garrison(gi)
			print("FRONT a garrison of 30000: fresh ",int(v0)," after research ",int(v1)," after a sleep (",asl,") ",int(v2)," after a save ",int(v3))
			if minf(v1,minf(v2,v3))<v0*.97:
				printerr("SCRIPT ERROR: a garrison lost its strength")
		g.res.cr=9e5
		g.res.metal=9e5
		g.res.food=9e5
		g.res.hull=9e5
		for k in 6:
			var s=g.add_ship("frigate",0,Vector3(20+k*8,5,40))
			s.maxhp*=2.0
			s.hp=s.maxhp
		var L=g.fleet_for("all").filter(func(s): return s.cls=="frigate")
		W.send(L,i,Vector3(0,6,40))
		var t=0
		while F.garrison(i)>0.0 and t<400:
			run(2.0,.2)
			t+=2
			calm.call()
			W.store()
		print("FRONT cleared after ",t," s, garrison ",int(F.garrison(i))," ships left ",L.filter(func(s): return g.valid(s)).size()," why ",W.found_why(i))
		var past=Data.lanes(i).filter(func(x): return not W.has(x))
		if past.size()>0:
			# flying through a lane nobody has been down shows what's there
			W.look(i)
			var ps=W.fleet().filter(func(s): return not s is Mem and s.ar==i and s.cls=="frigate")
			if ps.size()>0:
				g.enter_pilot(ps[0])
				g.go(past[0],[ps[0]])
				run(4.0,.1)
				print("FRONT flew on to ",Data.AREAS[past[0]].name,": known ",W.has(past[0])," there ",g.cur==past[0]," pilot ",g.pilot!=null," ship in ",ps[0].ar==past[0])
				g.leave_pilot()
				W.send([ps[0]],i,Vector3(0,6,40))
			W.look(0)
		var k0=W.all().size()
		W.settle(i)
		print("FRONT settled, places known ",k0,"->",W.all().size()," rank ",F.rank(i)," ground ",F.ground()," warships allowed ",g.hull_max())
		var o=g.cur
		W.enter(i)
		for q in 3:
			g.build(Data.place(i).kinds[q],g.seat())
		W.store()
		W.enter(o)
		run(4.0)
		calm.call()
		F.next=0.0
		F.ct=0.0
		F.tick(.1)
		print("FRONT attack on ",Data.AREAS[int(F.on.i)].name if F.on!=null else "nobody"," ",F.line(i))
		t=0
		while F.on!=null and t<700:
			run(2.0,.2)
			t+=2
			calm.call()
			if F.on==null or not F.on.here or t<200:
				continue
			var o2=g.cur
			W.enter(i)
			for s in g.ships.duplicate():
				if is_instance_valid(s) and s.has_meta("fr"):
					g.hurt(s,1e9,null)
			W.enter(o2)
		print("FRONT hint after holding: ",g.gd.front_word())
		print("FRONT first took ",t," T ",g.T)
		print("FRONT held: beaten ",F.beaten," fell ",F.fell," still ours ",g.areas[i].won)
		for s in W.fleet():
			if not s is Mem and s.ar==i and s.dmgk>0:
				s.position+=Vector3(0,900,0)
		var gb=g.portals.filter(func(q): return g.gt.for_gate(q.to)!=null)
		if gb.size()>0:
			var b0=g.gt.for_gate(gb[0].to)
			print("FRONT guardian body ",int(b0.full)," press x",F.press()," rec ",g.gt.rec(g.cur,gb[0].to))
		F.next=0.0
		F.ct=0.0
		F.tick(.1)
		t=0
		g.gd.off=true
		print("FRONT hint under attack: ",g.gd.next())
		g.gd.go("place_%d"%i)
		run(.3)
		await shot("front_defend")
		g.hud.show_panel("")
		print("FRONT second attack ",F.on," speed ",g.speed)
		while F.on!=null and t<700:
			run(2.0,.2)
			t+=2
			calm.call()
			if F.on==null or not F.on.here:
				continue
			var o3=g.cur
			print("FRONT they are in, hub ",W.hub(i).hp if W.hub(i)!=null else -1)
			W.enter(i)
			var h=W.hub(i)
			if h!=null:
				g.hurt(h,1e9,null)
			W.enter(o3)
		print("FRONT the second attack ended after ",t," s ",F.on," beaten ",F.beaten," T ",g.T)
		print("FRONT lost: fell ",F.fell," ours ",g.areas[i].won," garrison ",int(F.garrison(i))," why ",W.found_why(i))
		g.save()
		g.load_game()
		calm.call()
		W=g.wd
		F=g.fn
		run(1.0)
		print("FRONT after a save: places ",Data.AREAS.size()," known ",W.all().size()," fallen ",g.areas[i].get("fallen",false)," garrison ",int(F.garrison(i)))
		var o4=g.cur
		W.enter(i)
		for s in g.ships.duplicate():
			if s.has_meta("gar"):
				g.hurt(s,1e9,null)
		W.store()
		W.enter(o4)
		F.ct=0.0
		F.next=9e9
		run(6.0)
		print("FRONT won back: ours ",g.areas[i].won," lamps ",W.hub(i).hp>0," fallen ",g.areas[i].has("fallen"))
		var r0=g.areas[i].rate.duplicate()
		g.areas[i].rx=4000.0
		for q in 4:
			F.ct=0.0
			run(1.0)
		print("FRONT rank ",F.rank(i)," can choose ",F.open_role(i))
		F.set_role(i,"works")
		run(3.0)
		print("FRONT role ",F.role(i)," rate before ",r0," after ",g.areas[i].rate," home gets x",F.out(0,"ore")," slots ",g.slot_max(W.hub(i)))
		g.hud.show_panel("paths")
		g.hud.sel_area=i
		g.hud.refresh()
		run(.2)
		await shot("front_map")
		g.areas[i].role=""
		g.hud.refresh()
		run(.2)
		await shot("front_role")
		var hd=W.all().filter(func(x): return F.garrison(x)>0.0)
		if hd.size()>0:
			g.hud.sel_area=hd[0]
			g.hud.refresh()
			run(.2)
			await shot("front_held")
			g.hud.show_panel("")
		if hd.size()>0:
			W.look(hd[0])
			g.follow=null
			g.ct_g=Vector3.ZERO
			g.cd_g=150.0
			g.cp_g=.4
			run(2.0)
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("front_there")
		W.look(0)
		g.follow=null
		g.ct_g=Vector3.ZERO
		g.cd_g=2700.0
		g.cp_g=1.1
		settle()
		await shot("front_sky")
		g.cd_g=g.view_d(2)
		settle()
		run(1.0)
		await shot("front_system")
		print("DONE")
	if "garfight" in want:
		# a real fight against a garrison at set odds, with the late fleet: who wins, how long it takes and what it costs
		for odds in [1.1,1.35,1.8]:
			for sd in [1,2]:
				g.hud.menu(false)
				g.late_game()
				run(1)
				g.ev_t=9e9
				g.rv.next=9e9
				g.nest_t=9e9
				g.party=9e9
				var j=-1
				for q in range(1,14):
					if j<0 and not g.wd.has(q):
						j=q
				g.wd.open_area(j)
				var L=g.ships.filter(func(s): return s.side==0 and g.warship(s))
				for s in L:
					g.wd.cross(s,j)
				g.wd.enter(j)
				g.wd.look(j)
				for s in g.ships.duplicate():
					if s.side!=0:
						g.gone(s)
						s.queue_free()
				g.gt.sleepers.clear()
				L=g.ships.filter(func(s): return s.side==0)
				var a0=g.hud.strength(L)
				var v=a0/odds
				g.fn.dig_in(j,v)
				var F=g.ships.filter(func(s): return s.has_meta("gar"))
				var n0=L.size()
				var f0=F.size()
				for x in L.size():
					L[x].position=Vector3(-14+x*7,4,130)
					L[x].order="move"
					L[x].goal=Vector3(0,6,40)
				var t=0
				while t<420:
					run(3.0,.1)
					t+=3
					g.party=9e9
					if L.filter(func(s): return g.valid(s)).is_empty() or F.filter(func(s): return g.valid(s)).is_empty():
						break
				var la=L.filter(func(s): return g.valid(s))
				var fa=F.filter(func(s): return g.valid(s))
				print("GARFIGHT odds %.2f side %d  %d ships %d against %d ships %d: %s in %ds, ours left %d (hull %d%%), theirs left %d"%[odds,g.fn.side(j),n0,int(a0),f0,int(v),"WON" if fa.is_empty() else "LOST" if la.is_empty() else "undecided",t,la.size(),int(100.0*la.map(func(s): return s.hp/s.maxhp).reduce(func(x,y): return x+y,0.0)/maxf(1.0,la.size())),fa.size()])
				await get_tree().process_frame
		print("DONE")
	if "lineup" in want:
		# every model on a plain stage, 20 to a picture, nothing moving: to compare one build with another. NAMES is a file with one name a line
		g.hud.menu(false)
		var nm=FileAccess.get_file_as_string(OS.get_environment("NAMES")).split("\n",false)
		var sv=SubViewport.new()
		sv.size=Vector2i(1500,1200)
		sv.own_world_3d=true
		sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		add_child(sv)
		var cm=Camera3D.new()
		cm.projection=Camera3D.PROJECTION_ORTHOGONAL
		cm.size=4.0*1.15
		cm.position=Vector3(0,0,30)
		sv.add_child(cm)
		cm.current=true
		var us=0
		var pg=0
		while pg*20<nm.size():
			var L=[]
			for q in nm.slice(pg*20,pg*20+20):
				var t0=Time.get_ticks_usec()
				var me=City.model(q)
				us+=Time.get_ticks_usec()-t0
				var n=MeshInstance3D.new()
				n.mesh=me
				var mt=City.city_mat()
				mt.set_shader_parameter("tscale",.1)
				City.skin(n,mt)
				var bb=me.get_aabb()
				var k=1.0/maxf(.001,bb.size.length())
				n.scale=Vector3.ONE*k
				n.rotation=Vector3(.45,.6,0)
				var c=L.size()
				n.position=Vector3((c%5-2)*1.14,(1.5-c/5)*1.14,0)-n.basis*bb.get_center()
				sv.add_child(n)
				L.append(n)
			for i in 6:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			sv.get_texture().get_image().save_png(OS.get_environment("TS_OUT")+"/t_line%02d.png"%pg)
			for n in L:
				n.queue_free()
			pg+=1
		print("LINEUP models ",nm.size()," loaded in ",us/1000," ms")
		print("DONE")
	if "perf" in want:
		# where the time goes: each system on its own, then whole frames, then what's drawn from each distance
		g.hud.menu(false)
		if OS.has_environment("FROM"):
			DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
			g.load_game()
			run(1.0)
			for i in g.wd.W.keys():
				if i!=0 and i!=g.view:
					g.wd.doze(i)
		else:
			g.late_game()
		run(4.0)
		g.ev_t=9e9
		g.op.v.keep_n=float(OS.get_environment("KEEPN") if OS.has_environment("KEEPN") else "5")
		run(2.0)
		if OS.has_environment("HUGE"):
			# an empire the size of a long campaign's: HUGE is how many bubbles to add to every place. KEEPN is how many places run at once
			if OS.has_environment("FULL"):
				# every place there is, settled, and most of them asleep
				for k in 5:
					for i in Data.GAL[k].areas:
						if i!=13:
							g.areas[i].won=true
				for i in Data.AREAS.size():
					if i==13 or g.wd.hub(i)!=null:
						continue
					g.wd.open_area(i)
					g.wd.enter(i)
					for s in g.ships.duplicate():
						if s.side!=0:
							g.gone(s)
							s.queue_free()
					g.areas[i].gar=0.0
					g.wd.store()
					g.wd.settle(i,3)
					g.wd.enter(i)
					var h_=g.mine().filter(func(c): return c.kind=="home")[0]
					h_.level=6
					g.apply_city(h_)
					for q in int(OS.get_environment("FULL")):
						var c=g.raw(Data.place(i).kinds[q%Data.place(i).kinds.size()],h_,40.0+5.0*(q/7))
						if c!=null:
							c.level=5
					g.wd.sums(i)
					g.wd.store()
					g.wd.enter(0)
					if i>4:
						g.wd.doze(i)
				g.hud.toasts=[]
				run(12.0,.25)
			for i in g.wd.W.keys():
				g.wd.enter(i)
				var hs=g.mine().filter(func(c): return c.kind=="home")
				if hs.is_empty():
					continue
				for q in int(OS.get_environment("HUGE")):
					var c=g.raw(Data.SPECIAL[q%Data.SPECIAL.size()],hs[q%hs.size()],33.0+4.0*(q/9))
					if c==null:
						continue
					c.level=5
					c.line=1 if q%2==1 and c.kind in ["foundry","farm","ice","research"] else 0
				g.wd.sums(i)
				g.wd.store()
			g.wd.enter(0)
			for i in g.wd.W.keys():
				if i>4:
					g.wd.doze(i)
			run(4.0)
		if OS.has_environment("BATTLE"):
			# a very large fight, and you're watching it
			var bi=g.wd.all().filter(func(i): return i>0)[0]
			g.wd.look(bi)
			run(2.0)
			for n in int(OS.get_environment("BATTLE")):
				var b=n*2.4
				var s=g.add_ship(["corvette","frigate","cruiser","flagship","frigate"][n%5],0,Vector3(cos(b),0,sin(b))*(20+n*.6)+Vector3(-90,8,0))
				s.crew=g.hg.need(s)
				g.apply_ship(s)
				s.hp=s.maxhp
				s.group=1
			g.fn.dig_in(bi,60000.0)
			g.ad.F[1]=g.ad.blank(1)
			g.areas[bi].won=false
			g.ad.press(bi,g.ships.filter(func(s): return s.group==1))
			g.areas[bi].won=true
			g.follow=null
			g.ct_g=Vector3(-30,0,0)
			g.cd_g=170.0
			g.cp_g=.5
			run(6.0,.05)
			print("PERF battle: ships here ",g.ships.size()," bolts ",g.bolts.size())
			if not DisplayServer.get_name()=="headless":
				settle()
				await shot("battle")
		print("PERF places ",g.wd.all().size()," awake ",g.wd.W.size()," bubbles ",g.wd.bubbles().size()," ships ",g.wd.fleet().size()," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		var C=[["economy",func(): g.economy(.5)],["idle cities",func(): g.ind.busy_up(3,0)],["the guilds",func(): g.ind.arrange()],["one galaxy counted",func(): g.fr.count(0)],["what home wants",func(): g.fr.look()],["the assembly counts",func(): g.asm.count()],["the stories",func(): g.plo.second()],["what everybody wants",func(): g.tr.survey()],["world slow",func(): g.wd.slow(.5)],["world works",func(): g.wd.works_tick(.5)],["outer",func(): g.outer(.5)],["sights",func(): g.st.tick(.5)],["rival",func(): g.rv.tick(.5)],["hangar",func(): g.hg.tick(.5)],["jobs",func(): g.jb.tick(.5)],["saga",func(): g.sg.tick(.5)],["feats",func(): g.bj.tick(.5)],["neigh",func(): g.nb.tick(.5)],["vey",func(): g.vy.tick(.5)],["front",func(): g.fn.tick(.5)],["guide",func(): g.gd.tick(.5)],["ind measure",func(): g.ind.measure()],["ind sites",func(): g.ind.sites()],["ind guilds",func(): g.ind.arrange()],["ind tick",func(): g.ind.ct=0.0; g.ind.tick(.5)],["survey",func(): g.tr.survey()],["war tick",func(): g.wr.t=0.0; g.wr.t60=0.0; g.wr.tick(2.0)],["front tick",func(): g.fn.tick(.5)],["dreams",func(): for i in g.wd.Z.keys().slice(0,14): g.wd.dream(i,10.0)],["rest",func(): g.wd.rest(.5)],["trade tick",func(): g.tr.pt=9.0; g.tr.tick(.5)],["home alone",func(): g.area_econ(.5,true)],["hauler plan",func(): for x in g.tr.mine_(): if not x is Mem: g.tr.plan(x)],["h mine",func(): g.tr.mine_()],["h spots",func(): g.tr.spot(["n",0]); g.tr.spot(["n",1]); g.wd.hub(0)],["h ports",func(): g.tr.open_ports()],["h lists",func(): print("lists ",g.tr.needs.size()," ",g.tr.overs.size()," haulers ",g.tr.mine_().size())],["h waits",func(): for q in g.tr.overs: g.ind.waiting(q[1])],["h deals",func(): for k in Data.K: for f in 2: for q in 10: g.tr.deal(f,k,50.0)],["events",func(): g.event_tick(.5)],
			["* area_step",func(): g.area_step(.016)],["* others",func(): g.wd.others(.016)],["* fx",func(): g.fx_tick(.016)],["* fauna",func(): g.fa.tick(.016)],["* city view",func(): for c in g.cities: c.update_view(g.cam.global_position,.016,0)],["* ship view",func(): for s in g.ships: s.view(g.cam.global_position)],["* chatter",func(): g.chatter(.016)],["* cosmos",func(): g.cosmos.update(g.cd,0)],["* annexes",func(): g.ax_t=0.0; g._process(.0001)],["* hud",func(): g.hud._process(.016)],["hud refresh",func(): g.hud.refresh()],["next card",func(): g.gd.next()],["badges",func(): g.hud.badges()],["trams",func(): var k=g.tram_data; g.tram_data=[]; var a=Time.get_ticks_usec(); g._process(.0001); a=Time.get_ticks_usec()-a; g.tram_data=k; g._process(.0001); g.set_meta("tr",a)],["save",func(): g.save()]]
		for q in C:
			var w=0.0
			var s=0.0
			for i in 12:
				var t0=Time.get_ticks_usec()
				q[1].call()
				var u=Time.get_ticks_usec()-t0
				s+=u
				w=maxf(w,u)
			print("PERF %-14s %7.2f ms  worst %7.2f"%[q[0],s/12000.0,w/1000.0])
		for q in [["guide_upd",func(): g.hud.guide_upd()],["next",func(): g.gd.next()],["hud tick",func(): g.hud.tick=0.0; g.hud._process(.016)],["short x11",func(): for k in g.hud.top: g.hud.short(g.res[k])],["labels",func(): for k in g.hud.top: g.hud.top[k].text=g.hud.short(g.res[k]+randf())],["tips",func(): for k in g.hud.top: g.hud.res_b[k].r.tooltip_text="a%d"%randi()],["colours",func(): for k in g.hud.top: g.hud.top[k].add_theme_color_override("font_color",Color("ff8a6a"))],["snap all",func(): for i in g.wd.live(): g.wd.enter(i); g.snap(g.ships)],["wd.dump",func(): g.wd.dump()]]:
			var t0=Time.get_ticks_usec()
			for i in 5:
				q[1].call()
			print("PERF part %-10s %.2f ms"%[q[0],(Time.get_ticks_usec()-t0)/5000.0])
		g.wd.enter(g.view)
		var oc=g.cur
		for pl in g.wd.W.keys().slice(0,6):
			g.wd.enter(pl)
			var o=[]
			for q in [["enter+back",func(): g.wd.enter(oc); g.wd.enter(pl)],["ships",func(): for s in g.ships.duplicate(): if s.hp>0: g.ship_ai(s,.0001)],["guns",func(): for c in g.cities: g.city_fire(c,.0001)],["watch",func(): g.watch_fire(.0001)],["rise",func(): g.rise_tick()],["gates",func(): g.gt.tick(.0001)],["salvage",func(): g.sv.tick(.0001)],["econ",func(): g.area_econ(.0001,true)],["explore",func(): g.explore()],["raid ai",func(): g.raiders_ai(.0001)],["roads",func(): g.rd2.tick(.0001)],["rocks",func(): g.rx.tick(.0001)]]:
				var t0=Time.get_ticks_usec()
				for i in 20:
					q[1].call()
				o.append("%s %.3f"%[q[0],(Time.get_ticks_usec()-t0)/20000.0])
			print("PERF place %d: %d bubbles %d ships | "%[pl,g.cities.size(),g.ships.size()]," ".join(o))
		g.wd.enter(oc)
		# the shortcuts have to give the very same answers as the long way round
		var odd=0
		for pl in g.wd.W.keys():
			g.wd.enter(pl)
			for c in g.mine():
				g.jb.memo={}
				var slow_=g.mult(c)
				g.sort_kin()
				g.gr.keep(c)
				if not is_equal_approx(slow_,g.mult(c)):
					odd+=1
				g.gr.keep(null)
				g.kin=null
				g.rd2.by=null
		g.wd.enter(g.view)
		for i in 3:
			g.saved()
			var t0=Time.get_ticks_usec()
			g.save(true)
			var t1=Time.get_ticks_usec()
			g.saved()
			var t2=Time.get_ticks_usec()
			g.save()
			print("PERF autosave holds the game up for %.1f ms, writes for %.1f to one side. saving at once: %.1f"%[(t1-t0)/1000.0,(t2-t1)/1000.0,(Time.get_ticks_usec()-t2)/1000.0])
		g.save(true)
		g.saved()
		var sa=FileAccess.get_file_as_string(g.SAVE)
		g.save()
		var sb=FileAccess.get_file_as_string(g.SAVE)
		print("PERF both kinds of save the same: ",sa==sb," size ",sa.length())
		print("PERF shortcuts that changed an answer: ",odd)
		# every place that's awake gets its turn, fast computer or slow
		for fps in [60.0,20.0,8.0]:
			var pos0={}
			for pl in g.wd.W:
				if pl==g.view:
					continue
				g.wd.enter(pl)
				var sh=g.add_ship("scout",0,Vector3(0,40,0))
				sh.maxhp=1e9
				sh.hp=sh.maxhp
				sh.order="move"
				sh.goal=Vector3(400,40,0)
				pos0[pl]=sh
			g.wd.enter(g.view)
			for i in int(fps*4.0):
				g.wd.others(1.0/fps)
			var stuck=pos0.keys().filter(func(pl): return pos0[pl].position.distance_to(Vector3(0,40,0))<5.0)
			print("PERF at %d pictures a second, places left standing still: %s of %d"%[int(fps),stuck,pos0.size()])
			if stuck.size()>0:
				printerr("SCRIPT ERROR: places never get their turn: ",stuck)
			for pl in pos0:
				g.wd.enter(pl)
				g.gone(pos0[pl])
				pos0[pl].queue_free()
			g.wd.enter(g.view)
		# the frame loop's own pieces, one by one
		var cp_=g.cam.global_position
		for q in [["portals",func(): g.portal_tick(.016)],["sound",func(): g.au.tick(.016)],["planets spin",func(): g.eco.spin(.016)],["radio",func(): g.rad.tick(.016)],["area_step",func(): g.area_step(.016)],["others",func(): g.wd.others(.016)],["saga step",func(): g.sg.step(.016)],["bolts",func(): g.sim_bolts(.016)],["camera",func(): g.camera(.016)],["slide",func(): g.cosmos.slide_tick(.016)],["cosmos",func(): g.cosmos.update(g.cd,0)],["chatter",func(): g.chatter(.016)],["bubbles",func(): for c in g.cities: c.update_view(cp_,.016,0)],["ships",func(): for s in g.ships: s.view(cp_)],["landmarks",func(): g.st.view(cp_)],["neighbours",func(): g.nb.turn(.016)],["photo",func(): g.ph.tick(.016)],["portal models",func(): for w in g.portals: w.node.get_child(0).mesh=City.mesh("portal_0")],["whole, nothing due",func(): g.sim_acc=0.0; g.todo=[]; g.er=null; g.ax_t=9.0; g.autosave=0.0; g._process(.016)]]:
			var U=[]
			for i in 60:
				var t0=Time.get_ticks_usec()
				q[1].call()
				U.append(Time.get_ticks_usec()-t0)
			U.sort()
			print("PERF piece %-18s usual %.3f ms  high %.3f"%[q[0],U[30]/1000.0,U[57]/1000.0])
		print("PERF trams ",g.tram_data.size()," near ",g.tram_near.size()," links ",g.links.size()," signals ",g.signals.size())
		var F=[]
		for i in 600:
			var t0=Time.get_ticks_usec()
			g._process(1.0/60.0)
			F.append(Time.get_ticks_usec()-t0)
			if i%60==0:
				await get_tree().process_frame
		print("PERF now in ",g.cur," view ",g.view," bubbles ",g.cities.size()," awake ",g.wd.W.keys())
		F.sort()
		print("PERF frame script time: usual %.2f ms, 1 in 20 over %.2f, 1 in 100 over %.2f, worst %.2f"%[F[300]/1000.0,F[570]/1000.0,F[594]/1000.0,F[599]/1000.0])
		if not OS.has_environment("HEADLESS"):
			for v in [["close",34.0],["home",90.0],["network",390.0],["wide",900.0],["empire",3000.0],["system",g.view_d(2)],["galaxies",g.view_d(3)]]:
				g.follow=null
				g.focus(g.cities[0],v[1])
				run(1.0)
				settle()
				for i in 4:
					await get_tree().process_frame
				g.hud.toasts=[]
				if OS.has_environment("SHOTS"):
					g.hud.hide()
					seed(5)
					await shot("pv_"+v[0])
					g.hud.show()
				if OS.has_environment("WHAT"):
					var cn={}
					var st=[get_tree().root]
					while st.size()>0:
						var x=st.pop_back()
						if x is Node3D and not x.visible:
							continue
						if x is Node3D and x.is_inside_tree() and x is VisualInstance3D and not g.cam.is_position_in_frustum(x.global_position):
							st.append_array(x.get_children())
							continue
						st.append_array(x.get_children())
						var me=x.mesh if x is MeshInstance3D else x.multimesh.mesh if x is MultiMeshInstance3D and x.multimesh else null
						if me==null:
							continue
						var k=(me.resource_path.get_file() if me.resource_path!="" else me.get_class())+" "+str(x.get_parent().get_script().resource_path.get_file() if x.get_parent().get_script() else x.get_parent().name.substr(0,12))
						if not cn.has(k):
							cn[k]=[0,0,0]
						cn[k][0]+=1
						cn[k][1]+=me.get_surface_count()
					var ks=cn.keys()
					ks.sort_custom(func(a,b): return cn[a][1]>cn[b][1])
					for k in ks.slice(0,14):
						print("WHAT %s %s x%d draws %d"%[v[0],k,cn[k][0],cn[k][1]])
				print("PERF view %-9s draws %5d  things %5d  triangles %8d"%[v[0],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
		print("DONE")
	if "convoy" in want:
		# one convoy, followed ship by ship
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		g.party=9e9
		g.nest_t=9e9
		g.rv.next=9e9
		g.res_t=9e9
		g.fn.next=9e9
		run(2)
		var B=g.bj
		seed(int(OS.get_environment("SEED") if OS.has_environment("SEED") else "2"))
		B.make("convoy")
		print("CONVOY offer ",B.offer)
		B.take()
		var took=g.T
		var last=""
		for i in 92:
			run(10.0)
			if B.on==null:
				break
			var d=g.wd.city(B.on.c)
			var now_=str(B.alive().map(func(s): return [s.ar,s.way,s.order]))
			if now_!=last or i%20==19:
				print("CONVOY t",(i+1)*10," home ",B.on.home," to ",B.on.to," dest ",d.position if d!=null else null," | ",B.alive().map(func(s): return [s.ar,s.order,s.position.round(),s.goal.round() if s.goal!=null else null,s.way,snappedf(s.vel.length(),.1)]))
			last=now_
		print("CONVOY done ",B.done," lost ",B.lost)
		if g.T-took>600.0:
			printerr("SCRIPT ERROR: the convoy got stuck")
		print("DONE")
	if "chain" in want:
		# the longer economy, piece by piece: lines, wants, room, deliveries, the crossing, haulers' orders, and all of it through a save
		var no_=func(w):
			printerr("SCRIPT ERROR: CHAIN ",w)
		var calm=func():
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.nest_t=9e9
			g.fn.next=9e9
		g.hud.menu(false)
		g.late_game()
		calm.call()
		run(4.0)
		var I=g.ind
		print("CHAIN goods ",Data.K.size()," natives ",I.natives()," room at home for metal ",int(I.room.metal)," engines ",int(I.room.engine))
		# lines
		for q in [["foundry",1,"glass"],["foundry",2,"parts"],["foundry",3,"engine"],["farm",1,"cloth"],["farm",2,"brandy"],["ice",1,"crystal"],["research",1,"circuits"],["research",2,"instr"]]:
			var c=g.mine().filter(func(x): return x.kind==q[0])[0]
			c.level=6
			for k in g.res:
				g.res[k]=minf(3000.0,I.room.get(k,9e9)*.5)
			g.res.cr=9e5
			I.set_line(c,q[1])
			c.fit=0.0
			c.eff=1.0
			g.economy(.5)
			var r1=g.local_rate.get(q[2],0.0)
			c.line=0
			g.economy(.5)
			var r0=g.local_rate.get(q[2],0.0)
			print("CHAIN line %s %s: %s %+.2f a second"%[q[0],I.lines(c)[q[1]].n,q[2],r1-r0])
			if r1-r0<=0.0:
				no_.call("line makes nothing "+q[2])
		# wants
		var h=g.seat()
		h.level=5
		h.dist=[0,0]
		h.comf=0.0
		for k in ["cloth","brandy","instr"]:
			g.res[k]=0.0
		for i in 60:
			g.economy(.5)
		print("CHAIN wants ",I.wants(h)," content ",I.content(h)," why not grow: ",I.grow_why(h))
		if I.grow_why(h)=="":
			no_.call("grew without what it wants")
		g.res.cloth=600.0
		g.res.brandy=300.0
		for i in 120:
			g.economy(.5)
		print("CHAIN with cloth and brandy: comfort ",snappedf(h.comf,.01)," why not grow: '",I.grow_why(h),"' used cloth ",int(600-g.res.cloth))
		if I.grow_why(h)!="":
			no_.call("still won't grow")
		# room
		I.measure()
		g.res.ore=I.room.ore*1.2
		var mn=g.mine().filter(func(x): return x.kind=="mining")[0]
		var o0=g.res.ore
		g.economy(.5)
		print("CHAIN full of ore: mine idle ",I.idle(mn,0)," stock moved ",snappedf(g.res.ore-o0,.1))
		if not I.idle(mn,0):
			no_.call("a mine with no room went on")
		g.res.ore=500.0
		# deliveries
		var pl=-1
		for i in g.wd.all():
			if i>0 and pl<0 and g.wd.hub(i)!=null and g.areas[i].won:
				pl=i
		g.wd.look(pl)
		var hub=g.wd.hub(pl)
		hub.level=8
		var S=g.tr.store(pl)
		for k in S:
			S[k]=minf(S[k],70.0)
		S.metal=0.0
		S.glass=0.0
		for k in g.res:
			g.res[k]=I.room.get(k,9e9)*.6
		g.res.cr=9e5
		var kd=Data.place(pl).kinds[0]
		var nb_=g.mine().size()
		var c2=g.build(kd,hub)
		print("CHAIN site in ",Data.AREAS[pl].name,": needs ",c2.need if c2!=null else "nothing built"," credits only")
		if c2==null or c2.need.is_empty():
			no_.call("built from thin air")
		g.hud.show_panel("city")
		g.select(c2)
		g.focus(c2,c2.radius()*4.0)
		run(.3)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("chain_site")
		var id=c2.id
		g.wd.look(0)
		var t=0
		while t<900:
			run(5.0,.25)
			t+=5
			calm.call()
			var x=g.wd.city(id)
			if x==null or x.need.is_empty():
				break
		var x2=g.wd.city(id)
		print("CHAIN delivered after ",t," s, needs now ",x2.need if x2!=null else "gone"," awake ",g.wd.W.has(pl))
		if x2==null or not x2.need.is_empty():
			no_.call("never delivered")
		# people away from home get what they want as well
		g.wd.look(pl)
		var hb2=g.wd.hub(pl)
		hb2.level=6
		hb2.comf=0.0
		g.tr.store(pl).cloth=0.0
		g.tr.store(pl).brandy=0.0
		g.res.cloth=900.0
		g.res.brandy=900.0
		g.economy(.5)
		print("CHAIN away from home they want ",I.wants(hb2)," and the place asks for cloth ",snappedf(g.tr.want(pl,"cloth"),.1)," brandy ",snappedf(g.tr.want(pl,"brandy"),.1))
		var hid=hb2.id
		g.wd.look(0)
		t=0
		while t<900:
			run(5.0,.25)
			t+=5
			calm.call()
			if g.tr.store(pl).get("cloth",0.0)>1.0 and g.tr.store(pl).get("brandy",0.0)>1.0:
				break
		run(60.0,.25)
		var hc=g.wd.city(hid)
		print("CHAIN cloth and brandy reached them after ",t," s, comfort ",snappedf(hc.comf,.1))
		if t>=900:
			no_.call("nobody brought what people want")
		# the crossing
		var e=Data.GAL[1].exit
		I.begin(1,e[0],e[1])
		run(2.0)
		print("CHAIN crossing ",I.cx["1"].all," barred ",I.barred(e[0],e[1])," gate open ",g.gt.open(e[0],e[1]))
		if g.gt.open(e[0],e[1]):
			no_.call("open before it's provisioned")
		g.hud.gsel=1
		g.hud.sel_area=e[0]
		g.hud.show_panel("paths")
		run(.3)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("chain_cross")
		var mid=I.ready(1)
		g.save()
		g.load_game()
		calm.call()
		I=g.ind
		run(1.0)
		print("CHAIN after a save: ready ",snappedf(mid,.01)," -> ",snappedf(I.ready(1),.01)," goods ",Data.K.size()," lines kept")
		if absf(I.ready(1)-mid)>.05:
			no_.call("the crossing was lost in the save")
		t=0
		while I.cx.has("1") and t<3000:
			for k in g.res:
				g.res[k]=maxf(g.res[k],I.room.get(k,9e9)*.6)
			run(10.0,.25)
			t+=10
			calm.call()
		print("CHAIN crossing done after ",t," s, next galaxy known ",g.gal_known(2)," place open ",g.wd.has(e[1]))
		if not g.wd.has(e[1]):
			no_.call("the crossing never opened the way")
		# the whole empire's work from one page, and the guilds
		for c in g.mine():
			c.line=0
			c.fit=0.0
			c.level=maxi(c.level,4)
		g.res.cr=9e5
		var m0=I.made_by("glass")
		var asl=g.wd.Z.size()
		I.one_more("glass")
		I.one_more("glass")
		var m1=I.made_by("glass")
		I.one_fewer("glass")
		print("CHAIN one more, one more, one fewer: ",m0," -> ",m1," -> ",I.made_by("glass"))
		if m1!=m0+2 or I.made_by("glass")!=m0+1:
			no_.call("the plus and minus don't add up")
		for k in Data.FINE:
			g.res[k]=0.0
		I.guilds=true
		run(200.0,.25)
		calm.call()
		var w_={}
		for k in Data.FINE:
			w_[k]=I.made_by(k)
		# a sleeping city changes over in its sleep, and makes the new thing
		var zz=g.wd.Z.keys().filter(func(q): return g.wd.Z[q].c.any(func(c): return c.kind in ["foundry","farm","ice"] and c.line==0 and c.level>0))
		if zz.size()>0:
			var zi=zz[0]
			var zc=g.wd.Z[zi].c.filter(func(c): return c.kind in ["foundry","farm","ice"] and c.line==0)[0]
			zc.level=6
			zc.q.l=6
			g.res.cr=9e5
			var kz=I.LINE[zc.kind][1].out.keys()[0]
			var ok_=I.put_on(zi,zc.id,1)
			run(6.0,.25)
			print("CHAIN asleep in ",Data.AREAS[zi].name,", a ",zc.kind," goes over to ",kz,": ",ok_,", still asleep ",g.wd.Z.has(zi),", makes ",snappedf(g.areas[zi].rate.get(kz,0.0),.01))
			if not ok_ or g.areas[zi].rate.get(kz,0.0)==0.0:
				no_.call("a sleeping city didn't change over")
			g.wd.enter(zi)
			var wl=g.cities.filter(func(c): return c.id==zc.id)[0].line
			g.wd.enter(0)
			if wl!=1:
				no_.call("it forgot when it woke")
		print("CHAIN the guilds put to work: ",w_," still plain ",I.plain())
		if w_.values().reduce(func(x,y): return x+y,0)<3:
			no_.call("the guilds sat on their hands")
		# the market's pages, and a city's
		I.keep=6
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		for q in ["goods","prices","haulers","stock"]:
			g.hud.ktab=q
			g.hud.show_panel("market")
			run(.3)
			g.hud.toasts=[]
			await shot("chain_"+q)
		var fc=g.mine().filter(func(x): return x.kind=="foundry")[0]
		fc.level=5
		g.select(fc)
		g.focus(fc,fc.radius()*4.0)
		g.hud.btab="grow"
		g.hud.show_panel("city")
		run(.3)
		settle()
		g.hud.toasts=[]
		await shot("chain_city")
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=420
		run(.1)
		await shot("chain_city2")
		print("CHAIN next card ",g.ind.word())
		print("DONE")
	if "native" in want:
		# can the guilds find the one good a galaxy has?
		g.hud.menu(false)
		g.late_game()
		run(2)
		var I=g.ind
		var G1=Data.GAL[1].areas
		for i in G1.slice(0,3):
			g.areas[i].won=true
			if not g.wd.has(i):
				g.wd.open_area(i)
			if g.wd.hub(i)==null:
				g.wd.settle(i)
			g.wd.enter(i)
			g.mine()[0].level=4
			g.res.cr=9e6
			for k in Data.place(i).kinds:
				g.raw(k,g.mine()[0],33.0)
			for c in g.mine():
				c.level=4
				c.hp=c.maxhp
			print("NATIVE place ",Data.AREAS[i].name," kinds ",Data.place(i).kinds," native ",I.native(i)," makers ",g.mine().filter(func(c): return I.maker(c,I.native(i),i)>0).size())
			g.wd.store()
			g.wd.enter(0)
		var k=I.native(G1[0])
		g.ind.begin(1,Data.GAL[1].exit[0],Data.GAL[1].exit[1])
		print("NATIVE aim ",I.aim(k)," one more ",I.one_more(k)," made by ",I.made_by(k)," at home ",g.res[k])
		I.arrange()
		print("NATIVE after the guilds ",I.made_by(k))
		run(300.0,.25)
		g.tr.survey()
		print("NATIVE the road carries ",g.tr.behind)
		var far_=-1
		var hops=0
		for i in g.wd.all():
			var r=g.wd.route(i,0)
			if i>0 and r!=null and g.wd.hub(i)!=null and r.size()>hops:
				hops=r.size()
				far_=i
		g.wd.enter(far_)
		var hb=g.wd.hub(far_)
		hb.level=6
		for w in g.wd.all():
			if w>0 and w!=far_:
				for q in ["glass","parts","metal"]:
					g.tr.store(w)[q]=0.0
		for q in ["glass","parts","metal"]:
			g.tr.store(far_)[q]=0.0
		var c3=g.mine()[-1]
		g.ind.order(c3,{glass=60,parts=40,metal=200},true)
		var cid=c3.id
		g.wd.enter(0)
		for q in ["glass","parts","metal"]:
			g.res[q]=4000.0
		var t3=0
		while t3<1800 and not g.wd.city(cid).need.is_empty():
			run(10.0,.25)
			t3+=10
			g.party=9e9
			g.fn.next=9e9
			g.rv.next=9e9
		print("NATIVE a site ",hops," jumps out, at ",Data.AREAS[far_].name,", had everything after ",t3," s")
		if t3>=1800:
			printerr("SCRIPT ERROR: a far site never got its materials: ",g.wd.city(cid).need)
		# a free port, and a hauler told only to trade
		var P=g.tr.open_ports()
		print("NATIVE ports ",P.map(func(p): return [Trade.PNAME[p],Data.AREAS[g.tr.port_at(p)].name,g.tr.port_makes(p)]))
		if P.is_empty():
			printerr("SCRIPT ERROR: no port")
		var pk=P[0]
		var nv_=g.ind.natives().filter(func(q): return not q in g.tr.port_makes(pk))[0]
		print("NATIVE it pays ",snappedf(g.tr.port_price(pk,nv_),.1)," for ",nv_,", usually ",Data.PRICE[nv_],", and sells its own at ",snappedf(g.tr.port_price(pk,I.native(g.tr.port_at(pk))),.1))
		for q in Data.K:
			g.res[q]=200.0
		g.res[nv_]=I.room.get(nv_,400.0)
		g.eco.auto={}
		g.eco.auto[nv_]=["sell",50.0]
		var H=g.tr.mine_().filter(func(x): return not x is Mem)
		for x in H:
			x.set_meta("hj",2)
			for w in ["jb","cg"]:
				if x.has_meta(w):
					x.remove_meta(w)
		var went=false
		var e0=g.tr.earned
		for q in 200:
			# the neighbours have plenty of everything, so it pays to go further: with a better price next door they'd rightly go there
			for f in 2:
				for k_ in Data.K:
					g.tr.st[f][k_]=g.tr.level(k_)*3.0
			run(10.0,.25)
			g.party=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			for x in g.tr.mine_():
				if x is Mem:
					continue
				var jj=g.tr.note(x,"jb")
				if jj!=null and (jj.b[0]=="p" or jj.a[0]=="p"):
					went=true
			for x in g.tr.far:
				if x.q.get("jbo",null)!=null and (x.q.jbo.b[0]=="p" or x.q.jbo.a[0]=="p"):
					went=true
			if went and g.tr.earned-e0>500.0 and q>40:
				break
		print("NATIVE a hauler went to the port: ",went," earned ",int(g.tr.earned-e0))
		if not went or g.tr.earned<=e0:
			printerr("SCRIPT ERROR: nobody trades with the port")
		g.wd.look(g.tr.port_at(pk))
		g.follow=null
		g.ct_g=g.seat().position+Vector3(-18,4,-16)
		g.cd_g=75.0
		g.cp_g=.35
		run(2.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		print("NATIVE looking at ",g.view," wanted ",g.tr.port_at(pk)," cur ",g.cur," quay in ",g.fn.quays.keys().map(func(q): return [q,g.fn.quays[q].get_parent()==g.wd.W[g.tr.port_at(q)].net if is_instance_valid(g.fn.quays[q]) else "gone"])," warp ",g.warp," trip ",g.wd.trip)
		await shot("port")
		g.wd.look(0)
		g.hud.ktab="prices"
		g.hud.show_panel("market")
		run(.3)
		await get_tree().process_frame
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=99999
		run(.1)
		g.hud.toasts=[]
		await shot("port_market")
		g.hud.show_panel("")
		print("NATIVE five minutes on: home ",g.res[k]," there ",G1.slice(0,3).map(func(i): return g.tr.store(i).get(k,0.0))," rate ",G1.slice(0,3).map(func(i): return g.areas[i].rate.get(k,0.0))," need ",I.cx["1"].need.get(k,0.0) if I.cx.has("1") else "done")
		print("DONE")
	if "warstate" in want:
		# what every region of a saved campaign looks like: FROM
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		run(1.0)
		for r in Data.REG.size():
			var R=Data.REG[r]
			print("STATE %d galaxy %d stronghold %s broken %s: "%[r,R.k,Data.AREAS[R.m].name,g.wr.broken(r)],R.areas.map(func(i): return "%s%s %d of %d d%d%s"%[Data.AREAS[i].name.left(9),"/"+g.wr.use(i) if g.wr.use(i)!="" else "",int(g.fn.garrison(i)) if g.wd.has(i) else -1,int(g.fn.force(i)),int(Data.AREAS[i].dep)," yours" if g.areas[i].won else ""]))
		print("DONE")
	if "fleets" in want:
		# a fleet given one order fights a region's war for itself: real ships, real battles
		var no4=func(w):
			printerr("SCRIPT ERROR: FLEETS ",w)
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		for i in Data.GAL[0].areas:
			g.areas[i].won=true
		for i in Data.GAL[0].areas:
			if not g.wd.has(i):
				g.wd.open_area(i)
		for i in Data.GAL[0].areas:
			if g.wd.hub(i)==null:
				g.wd.enter(i)
				for s in g.ships.duplicate():
					if s.side!=0:
						g.gone(s)
						s.queue_free()
				g.wd.store()
				g.wd.settle(i)
			g.areas[i].gar=0.0
		g.wd.enter(0)
		g.free=false
		for k in Data.K:
			g.res[k]=3000.0
		g.res.cr=3e6
		for e in Gates.edges():
			if Data.gal_of(e[0])==0 or Data.gal_of(e[1])==0:
				g.gt.st[Gates.key(e[0],e[1])]={dead=true,by=0,n=1}
		var m1=int(Data.GAL[1].areas[0])
		if not g.wd.has(m1):
			g.wd.open_area(m1)
		if g.wd.hub(m1)==null:
			g.wd.settle(m1,4)
		g.wd.enter(m1)
		var yd=g.raw("shipyard",g.mine()[0],34.0)
		if yd!=null:
			yd.level=5
			g.apply_city(yd)
			yd.hp=yd.maxhp
		# a dozen ships that have been through the yards often enough to be a match for what holds the second galaxy
		g.hg.refit=85
		g.gr.changed()
		for n in 12:
			var s=g.add_ship(["flagship","cruiser"][n%2],0,Vector3(-30+n*6,9,46))
			s.crew=g.hg.need(s)
			g.apply_ship(s)
			s.hp=s.maxhp
		g.wd.store()
		g.wd.enter(0)
		var quiet_=func():
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			for i in g.areas.size():
				if g.wd.W.has(i):
					g.wd.W[i].party=9e9
			g.party=9e9
		var A=g.ad
		var n1=A.form(g.wd.fleet().filter(func(s): return g.warship(s) and s.ar==m1))
		var r=g.wr.reg(Data.lanes(m1)[0])
		print("FLEETS ",A.F[n1].nm," formed with ",A.ships(n1).size()," strength ",int(A.might(A.ships(n1)))," in ",Data.AREAS[A.where(n1)].name,"; region of ",g.wr.lord(r),": ",Data.REG[r].areas.map(func(i): return "%s %s %d"%[Data.AREAS[i].name,g.wr.use(i),int(g.fn.garrison(i)) if g.wd.has(i) else -1]))
		A.order(n1,"region",r)
		A.F[n1].want=14
		var was=""
		var t0=g.T
		var shot_=false
		var won0=Data.REG[r].areas.filter(func(i): return g.areas[i].won).size()
		while g.T-t0<float(OS.get_environment("SECS") if OS.has_environment("SECS") else "1500"):
			quiet_.call()
			fast(5.0)
			await breathe()
			g.res.metal=maxf(g.res.metal,3000.0)
			for k in ["food","water","glass","parts","hull"]:
				g.res[k]=maxf(g.res[k],1500.0)
			if not A.F.has(n1):
				break
			var w=A.F[n1].st.split(".")[0]
			if w!=was:
				print("FLEETS %5d s  %s  | ships %d strength %d taken %d"%[int(g.T-t0),A.F[n1].st,A.ships(n1).size(),int(A.might(A.ships(n1))),A.F[n1].won])
				was=w
			if not shot_ and w.begins_with("Fighting") and A.F[n1].at>=0:
				shot_=true
				g.wd.look(A.F[n1].at)
				g.follow=null
				g.ct_g=Vector3(0,6,30)
				g.cd_g=120.0
				g.cp_g=.42
				run(1.5)
				settle()
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("fleet_fight")
				g.wd.look(0)
			if Data.REG[r].areas.filter(func(i): return g.areas[i].won).size()>=won0+3:
				break
		var now_=Data.REG[r].areas.filter(func(i): return g.areas[i].won).size()
		print("FLEETS why no more ships: '",A.stuck(n1),"'")
		g.hired+=60
		for i in g.wd.W:
			for c in g.wd.W[i].cities:
				if c.kind=="shipyard":
					c.queue=[]
		var had=A.coming(n1)
		for n in 4:
			A.bt=0.0
			A.tick(.5)
		print("FLEETS with room for them, on order: ",A.coming(n1)," '",A.stuck(n1),"' ",g.cap_used()," of ",g.cap_max()," hulls ",g.hulls()," of ",g.hull_max()," lacks ",["flagship","cruiser","frigate","corvette"].map(func(k): return [k,g.why_ship(k),Data.SHIP[k].cost.keys().filter(func(q): return g.res[q]<Data.SHIP[k].cost[q])]))
		if A.coming(n1)<=had:
			no4.call("the yards built nothing")
		print("FLEETS places settled ",won0," -> ",now_," ships ",A.ships(n1).size()," of ",A.F[n1].want)
		if now_<won0+2:
			no4.call("it took fewer than two places")
		g.hud.ftab="fleets"
		g.hud.fsel=0
		g.hud.show_panel("fleet")
		run(.3)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("fleet_list")
		g.hud.fsel=n1
		g.hud.refresh()
		run(.3)
		g.hud.toasts=[]
		await shot("fleet_one")
		g.hud.gsel=1
		g.hud.sel_area=m1
		g.hud.show_panel("paths")
		run(.3)
		g.hud.toasts=[]
		await shot("fleet_map")
		g.hud.show_panel("")
		# guard, and going home to mend
		A.order(n1,"guard",1)
		run(6.0,.25)
		print("FLEETS guard: ",A.F[n1].st)
		for s in A.ships(n1):
			if not s is Mem:
				s.hp*=.5
		A.order(n1,"home")
		var hp0=A.ships(n1).reduce(func(x,s): return x+s.hp,0.0)
		var t1=g.T
		while g.T-t1<240.0 and A.F[n1].o=="home":
			quiet_.call()
			run(5.0,.25)
		var hp1=A.ships(n1).reduce(func(x,s): return x+s.hp,0.0)
		print("FLEETS mending: ",int(hp0)," -> ",int(hp1)," ",A.F[n1].st)
		if hp1<=hp0*1.1:
			no4.call("nobody was mended")
		var a0=str(A.F[n1].nm)+str(A.ships(n1).size())+str(A.F[n1].want)
		A.order(n1,"region",r)
		g.save()
		g.load_game()
		run(1.0)
		print("FLEETS after a save: ",g.ad.F.keys()," ",g.ad.F[n1].nm," order ",g.ad.F[n1].o," ",g.ad.F[n1].r," ships ",g.ad.ships(n1).size())
		if str(g.ad.F[n1].nm)+str(g.ad.ships(n1).size())+str(g.ad.F[n1].want)!=a0 or g.ad.F[n1].o!="region":
			no4.call("the save lost it")
		print("DONE")
	if "peoples" in want:
		# the others who live out there: met, helped, attacked, defended, lost, given back, and fighting beside you
		var no5=func(w):
			printerr("SCRIPT ERROR: PEOPLES ",w)
		var sz=[]
		for sd in 60:
			Data.make(sd*97+11,3)
			for k in range(1,5):
				var L=Data.GAL[k].areas.filter(func(i): return int(Data.AREAS[i].get("pw",-1))==k)
				sz.append(L.size())
				if L.size()<2:
					no5.call("map %d galaxy %d has nobody"%[sd,k])
		print("PEOPLES 240 galaxies, places each from ",sz.min()," to ",sz.max())
		g.hud.menu(false)
		g.late_game()
		run(1.0)
		for k in 2:
			for i in Data.GAL[k].areas:
				g.areas[i].won=true if int(Data.AREAS[i].get("pw",-1))<0 and k==0 else g.areas[i].won
		var m1=int(Data.GAL[1].areas[0])
		if not g.wd.has(m1):
			g.wd.open_area(m1)
		if g.wd.hub(m1)==null:
			g.wd.settle(m1,4)
		var E=g.pe
		var home_=E.places(1)
		for i in home_:
			if not g.wd.has(i):
				g.wd.open_area(i)
		run(5.0)
		var i0=home_[0]
		print("PEOPLES met ",Peoples.WHO[1].n," at ",home_.map(func(i): return Data.AREAS[i].name)," rel ",E.rel(1)," garrison there ",g.fn.garrison(i0)," settle? '",g.wd.found_why(i0),"' held count ",g.gal_held(1))
		if not E.met(1) or g.fn.garrison(i0)>0.0 or g.wd.found_why(i0)=="":
			no5.call("they weren't at home")
		g.wd.look(i0)
		g.follow=null
		g.ct_g=Vector3(0,2,0)
		g.cd_g=150.0
		g.cp_g=.34
		run(3.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("people_town")
		g.cd_g=74.0
		g.cp_g=.22
		run(2.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("people_close")
		g.wd.look(0)
		# what they ask for
		E.ask(1)
		var w=E.P[1].want.duplicate()
		g.res[w.k]=0.0
		if E.send(1):
			no5.call("sent what you haven't got")
		g.ind.room[w.k]=1e6
		g.res[w.k]=float(w.n)+5.0
		var c0=g.res.cr
		var r0=E.rel(1)
		E.send(1)
		print("PEOPLES sent ",w," credits +",int(g.res.cr-c0)," rel ",r0," -> ",E.rel(1)," left ",g.res[w.k])
		if E.rel(1)<=r0 or g.res.cr<=c0:
			no5.call("no thanks for it")
		E.warm(1,8.0)
		run(5.0)
		# a friend shows you what lies past their own towns, and lets your supplies through
		var dark_=home_.filter(func(i): return Data.lanes(i).any(func(j): return not g.wd.has(j)))
		if dark_.size()>0:
			no5.call("nobody showed the way past "+Data.AREAS[dark_[0]].name)
		print("PEOPLES now ",E.step(1)[1]," they share ",E.gifts()," trade bonus ",snappedf(g.gr.v("trade"),.001)," fleets can mend there ",g.ad.yard_at(i0))
		if not g.ad.yard_at(i0):
			no5.call("a friend shut the door")
		g.hud.ctab="diplomacy"
		g.hud.show_panel("council")
		run(.3)
		await get_tree().process_frame
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=99999
		run(.1)
		g.hud.toasts=[]
		await shot("people_panel")
		g.hud.show_panel("")
		# attacked, with nobody there: they stand or fall by themselves
		E.P[1].str=0.0
		E.P[1].sg={i=i0,v=9e9,t=1.0,here=false,r=0}
		run(5.0)
		print("PEOPLES attacked alone and beaten: holds ",E.holds(i0)," garrison ",int(g.fn.garrison(i0)))
		if E.holds(i0)>0 or g.fn.garrison(i0)<=0.0:
			no5.call("they weren't driven out")
		g.wd.enter(i0)
		for s in g.ships.duplicate():
			if s.has_meta("gar"):
				g.gone(s)
				s.queue_free()
		g.wd.sums(i0)
		g.wd.store()
		g.wd.enter(0)
		var r1=E.rel(1)
		print("PEOPLES cleared: can be given back ",E.can_give(i0)," or settled '",g.wd.found_why(i0),"'")
		# where they live past a guardian it's too far to settle yet, but never anything else
		if not E.can_give(i0) or g.wd.found_why(i0)!="" and g.wd.route(0,i0)!=null:
			no5.call("no choice about it")
		E.give(i0)
		print("PEOPLES given back: holds ",E.holds(i0)," rel ",r1," -> ",E.rel(1))
		if E.holds(i0)!=1 or E.rel(1)<=r1:
			no5.call("not given back")
		# attacked, with your ships there: a real fight
		g.wd.enter(i0)
		var mine_=[]
		for n in 8:
			var s=g.add_ship("flagship",0,Vector3(-24+n*7,6,30))
			s.crew=g.hg.need(s)
			g.apply_ship(s)
			s.hp=s.maxhp
			s.group=3
			mine_.append(s)
		g.wd.store()
		g.wd.enter(0)
		g.ad.F[3]=g.ad.blank(3)
		g.ad.order(3,"guard",1)
		var r2=E.rel(1)
		E.P[1].sg={i=i0,v=9000.0,t=1.0,here=false,r=0}
		var t1=g.T
		var peak=0.0
		while E.P[1].sg!=null and g.T-t1<420.0:
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.party=9e9
			run(4.0,.25)
			peak=maxf(peak,g.fn.garrison(i0))
		print("PEOPLES defended with a fleet: attackers ",int(peak),", over after ",int(g.T-t1)," s, holds ",E.holds(i0)," rel ",r2," -> ",E.rel(1)," fleet: ",g.ad.F[3].st)
		if peak<1000.0 or E.holds(i0)!=1 or E.rel(1)<=r2:
			no5.call("the defence counted for nothing")
		# allies take ground
		E.warm(1,40.0)
		E.P[1].str=9e9
		var n0=E.places(1).size()
		E.advance(1)
		run(3.0,.25)
		print("PEOPLES allied: places ",n0," -> ",E.places(1).size()," sworn ",E.sworn(1)," the galaxy counts ",g.gal_held(1))
		if E.places(1).size()<=n0:
			no5.call("they stayed at home")
		g.hud.gsel=1
		g.hud.sel_area=i0
		g.hud.show_panel("paths")
		run(.3)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("people_map")
		g.hud.show_panel("")
		for e in Gates.edges():
			if Data.gal_of(e[0])<2 and Data.gal_of(e[1])<2:
				g.gt.st[Gates.key(e[0],e[1])]={dead=true,by=0}
		g.ind.cx={}
		g.wd.rt_t=-9.0
		# somewhere that can only be reached through a friend's town. on this map there may be none, and then one of yours next to it becomes theirs
		var walk=func(shut):
			var from_={0:-1}
			var q_=[0]
			while q_.size()>0:
				var c_=q_.pop_front()
				for o in Gates.beside(c_):
					if not from_.has(o) and not o in shut and Data.gal_of(o)<2:
						from_[o]=c_
						q_.append(o)
			return from_
		var past_=[-1,-1]
		for i in Data.GAL[1].areas:
			for j in Data.lanes(i):
				if past_[1]<0 and i!=m1 and j!=m1 and walk.call([j]).has(i) and not walk.call([i]).has(j) and g.wd.hub(i)==null:
					past_=[i,j]
		if past_[1]<0:
			no5.call("no such place on this map")
		else:
			var i=past_[0]
			var j=past_[1]
			g.areas[i].pw=1
			g.areas[j].pw=-1
			for q in [i,j]:
				if not g.wd.has(q):
					g.wd.open_area(q)
			var from_=walk.call([j])
			var c_=int(from_[i])
			while c_>=0:
				if g.wd.hub(c_)==null:
					if not g.wd.has(c_):
						g.wd.open_area(c_)
					g.wd.settle(c_,2)
				c_=int(from_[c_])
			g.areas[j].gar=0.0
			g.wd.settle(j,2)
			g.wd.hw_t=-9.0
			g.wd.rt_t=-9.0
			var b_=g.wd.up(j)
			print("PEOPLES past ",Data.AREAS[i].name,", which is theirs: settled ",Data.AREAS[j].name,", supplied from ",Data.AREAS[b_].name if b_>=0 else "nowhere")
			if b_!=int(from_[i]):
				no5.call("supplies don't pass through a friend's town")
			g.tr.survey()
			g.areas[j].wn={food=2.0}
			g.tr.store(b_).food=5000.0
			var f0=g.tr.store(j).get("food",0.0)
			g.tr.survey()
			g.tr.flow(j,b_,60.0)
			print("PEOPLES food there ",int(f0)," -> ",int(g.tr.store(j).get("food",0.0)))
			if g.tr.store(j).get("food",0.0)<=f0:
				no5.call("nothing was sent on")
		# their story, to the end
		for n in 3:
			E.P[1].rel=[40.0,62.0,82.0][n]-1.0
			if E.tale(1)!=null:
				no5.call("they told a stranger")
			E.P[1].rel+=1.0
			var tc=E.tale_cost(1)
			for x in tc:
				g.res[x]=0.0
			if E.tell(1):
				no5.call("told for nothing")
			for x in tc:
				g.ind.room[x]=1e7
				g.res[x]=float(tc[x])
			print("PEOPLES part ",n+1," '",E.tale(1)[1],"' takes ",tc," told ",E.tell(1))
		run(3.0,.25)
		print("PEOPLES story over: ",E.part_(1)," gift stands ",E.gifts_.has(1)," shares ",E.gifts())
		if E.part_(1)!=3 or not E.gifts_.has(1) or not E.gifts().has("room"):
			no5.call("nothing came of it")
		E.P[2]={rel=70.0,str=0.0,want={},wt=9e9,till=0.0,sg=null,st=9e9,ex=9e9,took=0,lost=0,kept=0,tale=3}
		E.P[3]=E.P[2].duplicate()
		E.P[4]=E.P[2].duplicate()
		run(3.0,.25)
		g.wd.look(0)
		g.follow=null
		for k in [1,2,3,4]:
			var pk=Vector3(Peoples.KEEP[k].at[0],Peoples.KEEP[k].at[1],Peoples.KEEP[k].at[2])
			g.ct_g=pk
			g.cd_g=95.0
			g.cp_g=.3
			run(2.0)
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("people_gift%d"%k)
		for k in [2,3,4]:
			E.P.erase(k)
		var was=[E.rel(1),E.places(1),E.P[1].took,E.P[1].kept]
		g.save()
		g.load_game()
		run(1.0)
		var now_=[g.pe.rel(1),g.pe.places(1),int(g.pe.P[1].took),int(g.pe.P[1].kept)]
		print("PEOPLES saved ",was," loaded ",now_)
		if str(was)!=str(now_):
			no5.call("the save lost something")
		print("DONE")
	if "camps" in want:
		# what stands in each kind of place the enemy holds, for raiders' galaxies and the Dominion's
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={}},77)
		run(1.0)
		g.gd.step=99
		for k in [1,4]:
			for u in ["keep","yard","works","store","watch"]:
				var L=Data.GAL[k].areas.filter(func(i): return g.wr.use(i)==u)
				if L.is_empty():
					continue
				g.wd.open_area(L[0])
				g.wd.look(L[0])
				g.follow=null
				g.ct_g=Vector3(0,2,0)
				g.cd_g=150.0 if u=="keep" else 118.0
				g.cp_g=.36
				run(2.5)
				settle()
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("camp_%d_%s"%[k,u])
		print("DONE")
	if "stewards" in want:
		# a galaxy handed to a steward: it grows by itself, within the purse it was given, and without a word
		var no6=func(w):
			printerr("SCRIPT ERROR: STEWARDS ",w)
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		for i in Data.GAL[0].areas.slice(0,9):
			if not g.wd.has(i):
				g.wd.open_area(i)
			if g.wd.hub(i)==null:
				g.wd.enter(i)
				for s in g.ships.duplicate():
					if s.side!=0:
						g.gone(s)
						s.queue_free()
				g.areas[i].gar=0.0
				g.wd.store()
				g.wd.enter(0)
				g.wd.settle(i,2)
		g.wd.enter(0)
		for i in g.wd.W.keys():
			if i>0:
				g.wd.doze(i)
		var D=g.sd
		var count=func():
			return [g.wd.bubbles().size(),g.wd.bubbles().reduce(func(x,c): return x+c.level,0)]
		var calm_=func():
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			for i in g.areas.size():
				g.areas[i].sup=g.T+500.0
		print("STEWARDS places ",D.held(0).size()," can hire ",D.can(0)," to start with ",count.call())
		if not D.can(0):
			no6.call("nobody to hire")
		var c0=count.call()
		g.res.cr=60000.0
		for k in ["metal","glass","ore","food","water","energy","crystal","circuits","parts","hull"]:
			g.res[k]=g.ind.room.get(k,4000.0)*.9
		D.charter(0,"forge")
		var rooms_=func(home_):
			return g.wd.bubbles().filter(func(c): return (c.kind=="home")==home_).reduce(func(x,c): return x+c.blds.size(),0)
		var r0_=[rooms_.call(true),rooms_.call(false)]
		D.hire(0,2)
		var said0=g.journal.size()
		var t0=g.T
		var worst=0.0
		while g.T-t0<600.0:
			calm_.call()
			for k in ["metal","glass","ore","food","water","energy","crystal","circuits","parts","hull"]:
				g.res[k]=maxf(g.res[k],g.ind.room.get(k,4000.0)*.5)
			run(5.0,.25)
		var c1=count.call()
		var kinds={}
		for c in g.wd.bubbles():
			kinds[c.kind]=int(kinds.get(c.kind,0))+1
		print("STEWARDS ten minutes on: ",c0," -> ",c1," '",D.line(0),"' credits left ",int(g.res.cr)," kinds ",kinds," roles ",g.areas.filter(func(a): return a.has("role")).size())
		if c1[0]<c0[0]+6 or c1[1]<c0[1]+8:
			no6.call("hardly anything was built")
		if g.res.cr<0.0:
			no6.call("it spent what you haven't got")
		var in_={}
		for c in g.wd.bubbles():
			for id in c.blds:
				in_[id]=int(in_.get(id,0))+1
		var could_=g.wd.bubbles().filter(D.bare)
		print("STEWARDS with room for more: ",could_.size()," of ",g.wd.bubbles().filter(func(c): return c.kind!="home" and c.level>=2).size()," past level 1, one costs ",g.bl.cost(could_[0],"workshop") if could_.size()>0 else "")
		print("STEWARDS buildings in Home Cities ",r0_[0]," -> ",rooms_.call(true),", in the rest ",r0_[1]," -> ",rooms_.call(false),": ",in_)
		if rooms_.call(true)!=r0_[0]:
			no6.call("it chose what goes in a Home City")
		if rooms_.call(false)<r0_[1]+5:
			no6.call("it leaves the cities bare")
		if g.wd.bubbles().any(func(c): return c.blds.size()>3):
			no6.call("four buildings in three places")
		var far_=g.wd.Z.keys().filter(func(i): return g.wd.Z[i].c.any(func(c): return not c.blds.is_empty()))
		if far_.is_empty():
			no6.call("nothing went up anywhere asleep")
		else:
			var had_=g.wd.Z[far_[0]].c.map(func(c): return c.blds.size())
			g.wd.enter(far_[0])
			var has_=g.cities.map(func(c): return c.blds.size())
			g.wd.enter(0)
			if had_!=has_:
				no6.call("they're gone when it wakes: %s and then %s"%[had_,has_])
		var loud=g.journal.slice(0,maxi(0,g.journal.size()-said0)).filter(func(q): return q.s.contains("laid out") or q.s.contains("Everything has arrived"))
		if loud.size()>0:
			no6.call("it talks too much: "+str(loud.slice(0,2)))
		# somewhere cleared and left empty: the steward sends the settlers
		var em=Data.GAL[0].areas.filter(func(i): return not g.areas[i].won)
		if em.size()==0:
			em=[Data.GAL[0].areas[-1]]
			g.wd.enter(em[0])
			for l in g.links:
				l.node.queue_free()
			g.links=[]
			g.tram_data=[]
			for c in g.mine():
				g.cities.erase(c)
				c.queue_free()
			g.wd.store()
			g.wd.enter(0)
			g.areas[em[0]].won=false
		if not g.wd.has(em[0]):
			g.wd.open_area(em[0])
		g.wd.enter(em[0])
		for s in g.ships.duplicate():
			if s.side!=0:
				g.gone(s)
				s.queue_free()
		g.wd.store()
		g.wd.enter(0)
		g.areas[em[0]].gar=0.0
		for k in g.wd.found_cost(em[0]):
			g.res[k]=maxf(g.res.get(k,0.0),g.wd.found_cost(em[0])[k]*4.0)
		print("STEWARDS an empty place, '",g.wd.found_why(em[0]),"': sends settlers ",D.colonise(0,D.S[0])," now '",g.wd.found_why(em[0]),"'")
		if g.wd.found_why(em[0])=="":
			no6.call("nobody was sent")
		# how long one visit holds the game up
		var ts=[]
		g.set_meta("prof",1)
		for n in 24:
			var u0=Time.get_ticks_usec()
			D.act(0)
			ts.append((Time.get_ticks_usec()-u0)/1000.0)
			run(1.0,.25)
		ts.sort()
		print("STEWARDS one visit takes ",snappedf(ts[12],.1)," ms, worst ",snappedf(ts[-1],.1))
		# a careful one leaves the purse alone
		D.hire(0,1)
		g.res.cr=900.0
		var b1=[D.S[0].nb,D.S[0].ng]
		for n in 12:
			calm_.call()
			g.res.cr=900.0
			D.S[0].tt=0.0
			run(2.0,.25)
		print("STEWARDS careful with 900 credits: ",b1," -> ",[D.S[0].nb,D.S[0].ng])
		if D.S[0].nb>b1[0]:
			no6.call("a careful steward spent the last of it")
		D.hire(0,0)
		g.hud.gsel=0
		g.hud.sel_area=0
		D.hire(0,2)
		g.hud.show_panel("paths")
		run(.3)
		await get_tree().process_frame
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=380
		run(.1)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("steward")
		g.hud.show_panel("")
		var was=str(D.S)
		g.save()
		g.load_game()
		run(.5)
		print("STEWARDS after a save: ",g.sd.S)
		if g.sd.S[0].p!=2 or g.sd.S[0].ch!="forge":
			no6.call("the save lost it")
		print("DONE")
	if "calm" in want:
		# the screen as it is for somebody who knows their way about
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		g.gd.step=99
		g.hud.help_t=0.0
		g.focus(g.cities[0],150)
		g.cp_g=.4
		run(1.0)
		settle()
		g.hud.rail_fit()
		g.hud.bar_fit()
		g.hud.guide_upd()
		g.hud.toasts=[]
		run(.6)
		await shot("calm")
		if not g.hud.quiet_:
			printerr("SCRIPT ERROR: CALM the top bar isn't quiet")
		g.res.food=20.0
		g.rate.food=-3.0
		g.hud.bar_fit()
		print("CALM shown ",g.hud.low_.keys())
		if not g.hud.low_.has("food"):
			printerr("SCRIPT ERROR: CALM running out of food and it doesn't say")
		g.hud.tick=0.0
		g.hud._process(.016)
		g.hud.toasts=[]
		await shot("calm_low")
		g.hud.show_panel("market")
		run(.4)
		g.hud.rail_fit()
		g.hud.bar_fit()
		if g.hud.quiet_:
			printerr("SCRIPT ERROR: CALM the market is open and the numbers are hidden")
		await shot("calm_panel")
		g.hud.show_panel("")
		print("DONE")
	if "bigplay" in want:
		# a real late game played for real: FROM a saved campaign, with fleets under orders and a steward in every galaxy
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.op.v.keep_n=5.0
		g.op.v.keep_t=5.0
		g.load_game()
		run(2.0)
		# as a player would have it: the last galaxy reached has its first place settled, and most of the empire is asleep
		for k in 5:
			var m=int(Data.GAL[k].areas[0])
			if g.wd.has(m) and g.wd.hub(m)==null:
				g.wd.settle(m,3)
		for i in g.wd.W.keys():
			if i!=0 and i!=g.view and not g.wd.W[i].ships.any(func(s): return is_instance_valid(s) and g.warship(s)):
				g.wd.doze(i)
		for k in 5:
			if g.sd.can(k):
				g.sd.hire(k,2 if k>0 else 1)
				g.sd.charter(k,Steward.CH.keys()[(k+1)%6])
		var lo=g.ad.loose()
		lo.sort_custom(func(a,b): return a.maxhp>b.maxhp)
		var n1=g.ad.form(lo.filter(func(s): return lo.find(s)%3!=2))
		var n2=g.ad.form(lo.filter(func(s): return lo.find(s)%3==2))
		var kk=range(5).filter(func(k): return g.gal_known(k) and Data.GAL[k].areas.any(func(i): return g.wd.has(i) and g.fn.camped(i)))
		if n1>0 and kk.size()>0:
			g.ad.order(n1,"war",kk[-1])
			g.ad.F[n1].want=g.ad.ships(n1).size()
		if n2>0:
			g.ad.order(n2,"war" if OS.has_environment("BOTH") else "guard",kk[-1] if kk.size()>0 else 0)
		if OS.has_environment("NIGHT"):
			# the last act, with the fleet in three parts and a lantern going up in every galaxy
			win_all()
			g.eco.ending="free"
			for n in g.ad.F.keys():
				for s_ in g.ad.ships(n):
					s_.group=0
				g.ad.F.erase(n)
			var W3=g.ad.loose()
			W3.sort_custom(func(a,b): return a.maxhp>b.maxhp)
			for q in 3:
				var n_=g.ad.form(W3.filter(func(s_): return W3.find(s_)%3==q))
				g.ad.order(n_,"guard",4-q)
			g.nt.start()
			for k_ in 5:
				g.nt.begin(k_)
			for i in g.wd.W.keys():
				if i!=0 and i!=g.view and not g.wd.W[i].ships.any(func(s_): return is_instance_valid(s_)):
					g.wd.doze(i)
		print("BIG places ",g.wd.all().size()," bubbles ",g.total_bubbles()," warships ",lo.size()," fleets ",g.ad.F.keys())
		var t0=g.T
		var nl=g.T
		var ms0=Time.get_ticks_msec()
		var worst=[0.0,0.0]
		var hist=[]
		var aw=[]
		while g.T-t0<float(OS.get_environment("MIN") if OS.has_environment("MIN") else "40")*60.0:
			var u0=Time.get_ticks_usec()
			g._process(.033)
			g.hud._process(.033)
			var u=(Time.get_ticks_usec()-u0)/1000.0
			hist.append(u)
			if u>90.0 and aw.size()<12:
				aw.append("%d ms at %d s"%[int(u),int(g.T-t0)])
			worst[0]=maxf(worst[0],u)
			if g.ev and g.ev.done=="":
				for i in g.ev.e.o.size():
					if g.ev.done=="" and not g.ev.e.o[i].has("crew") and not (g.ev.e.o[i].has("c") and not g.can(g.ev.e.o[i].c)):
						g.choose(i)
				g.close_event()
			for k in g.pe.P:
				if not g.pe.P[k].want.is_empty() and g.pe.why_send(k)=="":
					g.pe.send(k)
			if g.T>nl:
				nl=g.T+240.0
				await get_tree().process_frame
				var f=g.ad.F.get(n1,{st="gone",won=0})
				hist.sort()
				print("BIG BOOKS ",books_line(),"  lines ",g.fr.L," houses ",g.fr.H," sold ",int(g.eco.sold))
				print("BIG %3d min  awake %d of %d  bubbles %d  won %d  picture %.1f ms, 1 in 20 %.0f, worst %.0f  speed x%.1f  | %s (%d ships, taken %d) | %s | %s"%[int((g.T-t0)/60),g.wd.W.size(),g.wd.all().size(),g.total_bubbles(),g.areas.filter(func(a): return a.won).size(),hist[hist.size()/2],hist[hist.size()*19/20],worst[0],(g.T-t0)*1000.0/maxf(1.0,Time.get_ticks_msec()-ms0),f.st,g.ad.ships(n1).size(),f.won,g.ad.F.get(n2,{st="gone"}).st,str(range(5).map(func(k): return [g.sd.S[k].nb,g.sd.S[k].ng] if g.sd.S.has(k) else 0))])
				if g.nt.on or g.nt.done:
					print("BIG           NIGHT ",g.nt.line()," on the road ",g.hs.H.map(func(h): return [h.nm,int(h.v),Data.AREAS[int(h.to)].name,h.here])," lanterns ",g.nt.L.keys().map(func(k_): return snappedf(g.nt.L[k_].n+(g.nt.ready(int(k_)) if int(g.nt.L[k_].n)<4 else 0.0),.01)))
				worst[0]=0.0
				hist=[0.0]
		var re={}
		for i in g.wd.W:
			var W_=g.wd.W[i]
			var k_="seen %d min ago"%int((g.T-float(g.wd.seen[i]))/60.0)
			if i==g.view:
				k_="view"
			elif W_.ships.any(func(s): return is_instance_valid(s) and s.duty.get("k","")!=""):
				k_="duty "+str(W_.ships.filter(func(s): return is_instance_valid(s) and s.duty.get("k","")!="")[0].duty.k)
			elif g.wd.busy(i):
				k_="busy"
			if W_.ships.any(func(s): return is_instance_valid(s) and g.warship(s)):
				k_+=" +warships"
			re[k_]=int(re.get(k_,0))+1
		print("BIG awake because ",re,"\nBIG long pictures ",aw)
		print("DONE")
	if "mkwar" in want:
		# makes the start of the long-war sandbox out of a campaign's save: FROM. run it again whenever saves change shape
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		run(1.0)
		var m=int(Data.GAL[2].areas[0])
		if g.wd.hub(m)==null:
			g.wd.settle(m,5)
		g.wd.enter(m)
		var kinds_=Data.place(m).kinds
		for n in 5:
			var c=g.raw(kinds_[n%kinds_.size()],g.mine()[0],34.0)
			if c!=null:
				c.level=4
		if not g.mine().any(func(c): return c.kind=="shipyard"):
			var c=g.raw("shipyard",g.mine()[0],36.0)
			if c!=null:
				c.level=5
		for c in g.mine():
			g.apply_city(c)
		g.wd.sums(m)
		g.wd.enter(0)
		g.gd.step=99
		g.gd.off=true
		g.known_nem=true
		for q in ["plate","fields","guns"]:
			g.gr.study[q]=maxi(9,int(g.gr.study.get(q,0)))
		g.gr.changed()
		var lo=g.ad.loose()
		lo.sort_custom(func(a,b): return a.maxhp>b.maxhp)
		for i in lo.size():
			var s=g.wd.real(lo[i])
			if s==null:
				continue
			s.group=1 if i%3<2 else 2
		g.ad.F[1]=g.ad.blank(1)
		g.ad.F[2]=g.ad.blank(2)
		for n in [1,2]:
			var L=g.ad.ships(n)
			for x in L:
				var s=g.wd.real(x)
				if s==null:
					continue
				if s.ar!=m:
					var a0=s.ar
					g.wd.enter(a0)
					g.gone(s)
					g.wd.store()
					s.reparent(g.wd.W[m].net,false)
					s.ar=m
					g.wd.W[m].ships.append(s)
					g.wd.enter(0)
				s.position=Vector3(-60+(L.find(x)%8)*15,10+n*6,70+(L.find(x)/8)*14)
				s.home=s.position
				s.goal=null
				s.way=[]
				s.order="idle"
				s.hp=s.maxhp
				s.sh=s.maxsh
				s.crew=g.hg.need(s)
			g.ad.F[n].post=m
			g.ad.F[n].want=L.size()
		g.ad.order(2,"guard",1)
		g.ad.F[1].how="bold"
		var least=g.wd.all().filter(func(i): return g.fn.camped(i)).map(func(i): return int(g.ad.odds(i)))
		least.sort()
		print("MKWAR the weakest places need ",least.slice(0,4))
		for k in 3:
			if g.sd.can(k):
				g.sd.hire(k,1)
				g.sd.charter(k,["any","forge","harvest"][k])
		for k in g.pe.P:
			g.pe.P[k].rel=maxf(g.pe.P[k].rel,58.0)
			g.pe.P[k].sg=null
		for k in Data.K:
			g.res[k]=g.ind.room.get(k,4000.0)*.55
		g.res.cr=180000.0
		g.res.rp=40000.0
		for i in g.wd.W:
			for c in g.wd.W[i].cities:
				c.hp=c.maxhp
		for i in g.wd.Z:
			for c in g.wd.Z[i].c:
				c.q.hp=c.maxhp
		g.journal=[]
		g.party=300.0
		g.fn.next=500.0
		g.sel=[]
		g.sel_city=null
		for i in g.wd.W.keys():
			if i!=0 and i!=m:
				g.wd.doze(i)
		g.wd.look(m)
		run(2.0)
		g.save()
		var raw_=FileAccess.get_file_as_string(g.SAVE).to_utf8_buffer()
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://saves"))
		var fo=FileAccess.open("res://saves/war.dat",FileAccess.WRITE)
		fo.store_buffer(raw_.compress(FileAccess.COMPRESSION_GZIP))
		fo.close()
		print("MKWAR ",raw_.size()," -> ",FileAccess.get_file_as_bytes("res://saves/war.dat").size()," places ",g.wd.all().size()," awake ",g.wd.W.size()," cities ",g.total_bubbles()," fleets ",[1,2].map(func(n): return [g.ad.ships(n).size(),int(g.ad.might(g.ad.ships(n)))]))
		print("DONE")
	if "warstart" in want:
		# the long-war sandbox, as the menu starts it
		g.start_war()
		g.hud.menu(false)
		run(4.0)
		print("WARSTART places ",g.wd.all().size()," awake ",g.wd.W.size()," cities ",g.total_bubbles()," fleets ",g.ad.F.keys()," looking at ",Data.AREAS[g.view].name," next: ",g.gd.next())
		if g.wd.all().size()<30 or g.ad.F.size()<2:
			printerr("SCRIPT ERROR: WARSTART it's not the empire it should be")
		if FileAccess.get_file_as_string("res://saves/war.dat").contains("@"):
			printerr("SCRIPT ERROR: WARSTART an address in it")
		g.focus(g.seat(),190.0)
		g.cp_g=.42
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("warstart")
		g.hud.gsel=2
		g.hud.sel_area=g.view
		g.hud.show_panel("paths")
		run(.4)
		g.hud.toasts=[]
		await shot("warstart_map")
		g.hud.show_panel("")
		print("DONE")
	if "hulls" in want:
		# the working ships side by side, as they are in the game
		g.hud.menu(false)
		g.late_game()
		run(1.0)
		g.gd.step=99
		for s in g.ships.duplicate():
			g.gone(s)
			s.queue_free()
		var x=-52.0
		for k in ["freighter","hauler","bulk","miner","quarry","barge","salvager","surveyor","tender"]:
			var s=g.add_ship(k,0,Vector3(x,120,0))
			s.rotation.y=PI*.5
			s.order="hold"
			x+=9.0+Data.LEN[k]*.55
			print("HULLS ",k," length ",Data.LEN[k]," is ",snappedf((s.mi.mesh.get_aabb().size*s.mi.scale).x,.1)," by ",snappedf((s.mi.mesh.get_aabb().size*s.mi.scale).z,.1))
		g.follow=null
		g.ct_g=Vector3(8,118,0)
		g.cd_g=120.0
		g.cp_g=.5
		g.cy_g=.5
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("hulls")
		g.ct_g=Vector3(-24,119,0)
		g.cd_g=52.0
		settle()
		g.hud.toasts=[]
		await shot("hulls_close")
		print("DONE")
	if "recall" in want:
		# the three hosts: one met by a fleet, one that nobody meets, and one that's saved halfway through
		var no7=func(w):
			printerr("SCRIPT ERROR: RECALL ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		var R_=g.hs
		var A=g.ad
		var calm_=func():
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			for k in g.pe.P:
				g.pe.P[k].st=9e9
		R_.ring()
		print("RECALL hosts ",R_.H.map(func(h): return [h.nm,int(h.v),"galaxy %d"%h.k,Data.AREAS[int(h.to)].name,int(h.t)]))
		if R_.H.size()!=3:
			no7.call("there aren't three")
		var h0=R_.H[0]
		h0.v=52000.0
		h0.t=260.0
		R_.H[1].t=9e9
		R_.H[2].t=9e9
		A.order(1,"hunt",h0.id)
		run(2.5,.25)
		print("RECALL ",A.F[1].st)
		g.hud.gsel=int(h0.k)
		g.hud.sel_area=int(h0.to)
		g.hud.show_panel("paths")
		run(.4)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("recall_map")
		g.hud.show_panel("")
		print("RECALL next: ",g.gd.next())
		var t0=g.T
		var shot_=false
		var said_=""
		while R_.host(h0.id)!=null and g.T-t0<1100.0:
			calm_.call()
			run(6.0,.5)
			await breathe()
			var w=A.F[1].st.split(".")[0].split(",")[0]
			if w!=said_:
				print("RECALL %4d s  %s"%[int(g.T-t0),A.F[1].st])
				said_=w
			if h0.here and not shot_:
				shot_=true
				run(14.0,.25)
				g.wd.look(int(h0.to))
				g.follow=null
				g.ct_g=Vector3(-20,6,20)
				g.cd_g=170.0
				g.cp_g=.42
				run(1.0)
				settle()
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("recall_fight")
				g.wd.look(0)
		print("RECALL met: broken ",R_.host(h0.id)==null," beaten ",R_.beat," place still ours ",g.areas[int(h0.to)].won)
		if R_.beat!=1 or not g.areas[int(h0.to)].won:
			no7.call("the fleet didn't stop it")
		# nobody there
		var h1=R_.H[0]
		for k_ in [1,2,3]:
			# somewhere with none of ours in it
			var free7=R_.targets(k_).filter(func(i): return i!=0 and not (g.wd.W.has(i) and g.wr.there(i)))
			if free7.size()>0:
				h1.to=int(free7[0])
				h1.k=k_
				break
		var i1=int(h1.to)
		h1.t=1.0
		var won0=g.areas.filter(func(a): return a.won).size()
		run(6.0,.25)
		print("RECALL nobody met ",h1.nm,": ",Data.AREAS[i1].name," ours ",g.areas[i1].won," garrison ",int(g.fn.garrison(i1))," left ",int(h1.v)," next ",Data.AREAS[int(h1.to)].name if h1.to>=0 else "nowhere")
		if g.areas[i1].won or g.fn.garrison(i1)<=0.0 or h1.to<0 or g.areas.filter(func(a): return a.won).size()!=won0-1:
			no7.call("it walked through and changed nothing")
		# taken back
		A.order(1,"war",Data.gal_of(i1))
		A.F[1].how="bold"
		t0=g.T
		while not g.areas[i1].won and g.T-t0<900.0:
			calm_.call()
			h1.t=9e9
			fast(6.0)
			await breathe()
		print("RECALL taken back: ",g.areas[i1].won," after ",int(g.T-t0)," s, ",A.F[1].st)
		if not g.areas[i1].won:
			no7.call("nobody took it back")
		# saved while one is being fought
		A.order(2,"hunt",h1.id)
		h1.v=30000.0
		h1.t=400.0
		t0=g.T
		while not h1.here and g.T-t0<700.0:
			calm_.call()
			fast(6.0)
			await breathe()
		print("RECALL second fight on: ",h1.here)
		g.save()
		g.load_game()
		run(1.0)
		print("RECALL after a save: ",g.hs.H.map(func(h): return [h.nm,int(h.v),h.here,int(h.t)])," left over ",g.wd.W.keys().map(func(i): return (g.ships if i==g.cur else g.wd.W[i].ships).filter(func(s): return is_instance_valid(s) and s.side==1 and not s.has_meta("gar") and s.order=="raid").size()).reduce(func(a,b): return a+b,0)," order ",g.ad.F[2].o," ",g.ad.F[2].h)
		if g.hs.H.size()!=2 or g.ad.F[2].o!="hunt":
			no7.call("the save lost it")
		# turned back
		for h in g.hs.H.duplicate():
			g.hs.broken(h,int(h.to))
		print("RECALL turned back ",g.hs.turned," gifts ",g.hs.gifts())
		if g.hs.turned!=1 or g.gr.v("cap")<=0.0:
			no7.call("no thanks for it")
		print("MEMORY %d MB, objects %d"%[Performance.get_monitor(Performance.MEMORY_STATIC)/1048576,Performance.get_monitor(Performance.OBJECT_COUNT)])
		print("DONE")
	if "bigjobs" in want or "bigjobsearly" in want:
		# the big jobs, taken on by somebody who only does what a player can: escort the convoy, stand round the city, go for the yard. bigjobsearly is the same, with the fleet you have in the first hour
		var noK=func(w):
			printerr("SCRIPT ERROR: JOBS ",w)
		g.hud.menu(false)
		if "bigjobsearly" in want:
			g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},4242)
			g.gd.step=99
			run(1.0)
			for k in g.res:
				g.res[k]=maxf(g.res[k],20000.0)
			for k in ["mining","foundry","farm","ice","shipyard","energy"]:
				g.build(k,g.seat())
				run(1.0)
		else:
			g.late_game()
			run(2.0)
		g.hud.show_panel("")
		var B=g.bj
		var calmK=func():
			g.ev=null
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.party=9e9
			g.nest_t=9e9
			g.rv.next=9e9
			g.res_t=9e9
			g.fn.next=9e9
			g.bj.next=9e9
			g.fn.on=null
		var score={convoy=[],siege=[],yard=[]}
		for k in (["convoy","siege","yard"] if not OS.has_environment("ONLY") else OS.get_environment("ONLY").split(",")):
			for z in 4:
				calmK.call()
				for x in g.wd.fleet():
					if g.warship(x) and not x is Mem and is_instance_valid(x) and x!=g.pilot:
						var o=g.cur
						g.wd.enter(x.ar)
						g.gone(x)
						g.sel.erase(x)
						x.queue_free()
						g.wd.store()
						g.wd.enter(o)
				g.wd.enter(0)
				g.wd.look(0)
				for x in g.ships.duplicate():
					if x.side in [1,2]:
						g.gone(x)
						x.queue_free()
				for c in (["frigate","corvette","corvette"] if "bigjobsearly" in want else ["cruiser","cruiser","frigate","frigate","frigate","corvette","corvette","corvette"]):
					var s=g.add_ship(c,0,g.seat().position+Vector3(randf_range(-30,30),8,50))
					s.home=s.position
				run(1.0)
				B.offer=null
				B.on=null
				B.make(k)
				if B.offer==null:
					noK.call("no place for "+k)
					continue
				if k!="convoy" and int(B.offer.a)!=0:
					B.offer.a=0
					if k=="siege":
						var cc=g.mine().filter(func(c): return c.kind=="mining")[0]
						B.offer.c=cc.id
				var F_=g.ships.filter(func(s): return g.warship(s) and s.title!="Wayfarer" and s.side==0)
				var me=g.hud.strength(F_)
				var far_=int(B.offer.to)
				B.take()
				var v=int(B.on.v)
				var W0=g.ships.filter(func(s): return s.has_meta("feat"))
				if W0.size()>0:
					print("JOBS   against ",W0.map(func(s): return Data.SHIP[s.cls].name)," strength ",int(g.hud.strength(W0))," guns ",snappedf(W0.reduce(func(x,s): return x+Data.SHIP[s.cls].dmg*s.dmgk/Data.SHIP[s.cls].cd,0.0),1),"   ours guns ",snappedf(F_.reduce(func(x,s): return x+Data.SHIP[s.cls].dmg*s.dmgk/Data.SHIP[s.cls].cd,0.0),1))
				var d0=B.done[k]
				var t0=g.T
				var home_=0
				while B.on!=null and g.T-t0<1000.0:
					var J=B.on
					if k=="convoy":
						home_=J.home
					var A_=g.wd.fleet().filter(func(s): return is_instance_valid(s) and not s is Mem and g.warship(s) and s.title!="Wayfarer" and s.hp>0)
					for n in A_.size():
						var s=A_[n]
						if s.order in ["repair","flee"]:
							continue
						if k=="convoy":
							var C_=B.alive()
							if C_.size()>0 and (s.order!="guard" or not g.valid(s.guard)):
								s.order="guard"
								s.guard=C_[0]
								s.tgt=null
								s.off=g.formation(n,A_.size(),s)+Vector3(0,3,0)
							if C_.size()>0 and s.ar!=C_[0].ar and s.way.is_empty():
								g.wd.send([s],C_[0].ar,C_[0].position)
						if k=="siege":
							var c=g.wd.city(J.c)
							if s.order!="guard" and s.tgt==null:
								s.order="guard"
								s.guard=c
								s.off=g.formation(n,A_.size(),s)+Vector3(0,2,c.radius()+8)
						if k=="yard" and (s.order!="attack" or not g.valid(s.tgt)):
							# whoever is guarding it first, and then the yard
							var W_=g.ships.filter(func(x): return x.has_meta("feat") and x.hp>0)
							W_.sort_custom(func(x,y): return x.position.distance_to(s.position)<y.position.distance_to(s.position))
							for x in g.cities:
								if x.id==J.c:
									s.tgt=W_[0] if W_.size()>0 and not OS.has_environment("RASH") else x
									s.order="attack"
									s.goal=null
					if k=="siege" and g.T-t0>400.0 and int(g.T)%40<5:
						print("JOBS   still about: ",g.ships.filter(func(s): return s.has_meta("feat") and s.hp>0).map(func(s): return [Data.SHIP[s.cls].name,s.order,int(s.hp),int(s.position.distance_to(g.wd.city(J.c).position)),s.tgt!=null,s.side]))
					calmK.call()
					fast(4.0)
					await breathe()
				var left_=g.hud.strength(g.wd.fleet().filter(func(s): return g.warship(s) and s.title!="Wayfarer"))
				var ok=B.done[k]>d0
				score[k].append(ok)
				print("JOBS %-7s %s after %4d s  sent against %d with %d, %d left%s"%[k,"won " if ok else "LOST",int(g.T-t0),v,int(me),int(left_),"  %d home, to %s"%[home_,"another galaxy place" if far_>0 else "a neighbour"] if k=="convoy" else ""])
		for k in score:
			var w=score[k].count(true)
			print("JOBS %s: %d of %d"%[k,w,score[k].size()])
			if w*2<score[k].size():
				noK.call("%s can hardly be won: %d of %d"%[k,w,score[k].size()])
		print("DONE")
	if "guardians" in want:
		# is the number on the card honest? every guardian, with a fleet a tenth stronger than it says you need, sent to the gate and given no other orders.
		# level 1 only: past that a real player's ships have years of research in them, which these don't. takes and gatesreal ask it of real campaigns
		var noG=func(w):
			printerr("SCRIPT ERROR: GUARDIANS ",w)
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		g.hud.show_panel("")
		var calmG=func():
			g.ev=null
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.party=9e9
			g.nest_t=9e9
			g.rv.next=9e9
			g.res_t=9e9
			g.fn.next=9e9
			g.bj.next=9e9
			g.fn.on=null
		for x in g.ships.duplicate():
			if g.warship(x) or x.side!=0:
				g.gone(x)
				g.sel.erase(x)
				x.queue_free()
		var MIX={1:["frigate","corvette","corvette"],3:["cruiser","frigate","frigate","corvette"],5:["flagship","cruiser","cruiser","frigate"]}
		var tiers=[1] if not OS.has_environment("TIER") else [int(OS.get_environment("TIER"))]
		for ti in tiers:
			var out_=[]
			for k in (OS.get_environment("BOSSES").split(",") if OS.has_environment("BOSSES") else ["lock","mirror","choir","reed","unheard","cantor","rib","cathedral"]):
				var won=0
				var left_=0.0
				var tm=0.0
				var why_=[]
				var N_=int(OS.get_environment("TIMES")) if OS.has_environment("TIMES") else 3
				for z in N_:
					calmG.call()
					g.gt.wipe()
					g.gt.clear()
					for x in g.ships.duplicate():
						if g.warship(x) or x.side!=0 or x.boss!=null:
							g.gone(x)
							g.sel.erase(x)
							x.queue_free()
					var b=g.gt.wake_body(k,"0-1",ti,Vector3(-260,20,-120),g.portals[0])
					var need=float(Gates.REC[ti])*1.1
					var F=[]
					var have=0.0
					while have<need:
						var s=g.add_ship(MIX[ti][F.size()%MIX[ti].size()],0,b.c+Vector3(randf_range(-20,20),randf_range(-6,6),110+randf_range(-8,8)))
						s.home=s.position
						F.append(s)
						have+=s.maxhp+s.maxsh
					g.gt.wake(b)
					for i in F.size():
						F[i].order="move"
						F[i].tgt=null
						F[i].goal=b.c-b.c.normalized()*36.0+g.formation(i,F.size(),F[i])
						F[i].home=F[i].goal
					var t0=g.T
					while g.gt.f!=null and g.T-t0<900.0 and F.any(func(s): return is_instance_valid(s) and s.hp>0):
						calmG.call()
						fast(4.0)
						await breathe()
						if OS.has_environment("WATCH") and g.gt.f!=null:
							var A_=F.filter(func(s): return is_instance_valid(s) and s.hp>0)
							print("WATCH %4d s  core %3d%% res %.2f open %4.1f hid %s lit %d | %d ships, strength %d, guns %d | %s"%[int(g.T-t0),int(100.0*b.s.hp/maxf(1.0,b.full if b.has("full") else b.s.maxhp)),b.s.res,b.get("open",0.0),b.get("hid",false),b.parts.filter(func(x): return is_instance_valid(x) and x.role=="lamp" and not x.get_meta("out",false)).size(),A_.size(),int(A_.reduce(func(x,s): return x+s.hp+s.sh,0.0)),int(A_.reduce(func(x,s): return x+Data.SHIP[s.cls].dmg*s.dmgk/Data.SHIP[s.cls].cd,0.0)),A_.map(func(s): return "%s:%s:%s:%d"%[Data.SHIP[s.cls].name.left(3),s.order,(s.tgt.role if s.tgt is Ship and s.tgt.boss!=null else "x") if g.valid(s.tgt) else "-",int(s.position.distance_to(b.s.position))])])
					var alive_=F.filter(func(s): return is_instance_valid(s) and s.hp>0)
					var me=alive_.reduce(func(x,s): return x+s.hp+s.sh,0.0)
					if g.gt.f==null and alive_.size()>0:
						won+=1
						left_+=me/have
					else:
						why_.append("all lost" if alive_.is_empty() else "still going after %d s, %d%% of it left"%[int(g.T-t0),int(100.0*b.s.hp/maxf(1.0,b.full)) if g.valid(b.s) else 0])
					tm+=g.T-t0
				print("GUARDIANS level %d %-9s won %d of %d, %3d s each, %2d%% of the fleet left  %s"%[ti,k,won,N_,int(tm/N_),int(100.0*left_/maxf(1,won)),why_])
				if won==0:
					out_.append(k)
			if out_.size()>0:
				noG.call("level %d can't be beaten at the strength it says: %s"%[ti,out_])
		print("DONE")
	if "takes" in want:
		# how much it really takes to beat each guardian, as a multiple of what the card says, for a player as far on as the save in FROM=. LV= the level
		g.hud.menu(false)
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.load_game()
		run(1.0)
		g.hud.show_panel("")
		var calmN=func():
			g.ev=null
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.party=9e9
			g.nest_t=9e9
			g.rv.next=9e9
			g.res_t=9e9
			g.fn.next=9e9
			g.bj.next=9e9
			g.hs.next=9e9
			g.fn.on=null
		calmN.call()
		var by={}
		for s in g.wd.fleet():
			if g.warship(s) and s.title!="Wayfarer":
				by[s.cls]=by.get(s.cls,0)+1
		var all_=[]
		for c in by:
			for n in by[c]:
				all_.append(c)
		seed(4)
		all_.shuffle()
		var lv_=int(OS.get_environment("LV"))
		g.wd.look(0)
		run(.5)
		var p_=g.portals[0]
		for kd_ in (OS.get_environment("BOSSES").split(",") if OS.has_environment("BOSSES") else ["lock","mirror","choir","reed","unheard","cantor","rib","cathedral"]):
			var line_=[]
			for ratio in [.7,1.0,1.4,1.9,2.6]:
				var wins=0
				var left_=0.0
				for z in 2:
					calmN.call()
					g.gt.wipe()
					g.gt.clear()
					for x in g.ships.duplicate():
						if g.warship(x) or x.side!=0 or x.boss!=null:
							g.gone(x)
							g.sel.erase(x)
							x.queue_free()
					var b=g.gt.wake_body(kd_,"" if kd_=="throne" else "99-98",lv_,Vector3(-260,20,-120),null if kd_=="throne" else p_)
					b.pk=g.fn.press()
					b.H*=b.pk
					b.dps*=sqrt(b.pk)
					if b.has("full"):
						b.full*=b.pk
					for q in b.parts:
						if is_instance_valid(q):
							q.maxhp*=b.pk
							q.hp*=b.pk
							q.maxsh*=b.pk
							q.sh*=b.pk
					var rec=float(Gates.REC[lv_])*b.pk
					var F=[]
					var have=0.0
					while have<rec*ratio and F.size()<110:
						var s=g.add_ship(all_[F.size()%all_.size()],0,b.c-b.c.normalized()*110.0+Vector3(randf_range(-24,24),randf_range(-8,8),randf_range(-24,24)))
						s.home=s.position
						F.append(s)
						have+=s.maxhp+s.maxsh
					g.gt.wake(b)
					for i in F.size():
						F[i].order="move"
						F[i].tgt=null
						F[i].goal=b.c-b.c.normalized()*36.0+g.formation(i,F.size(),F[i])
						F[i].home=F[i].goal
					var t0=g.T
					while g.gt.f!=null and g.T-t0<800.0 and F.any(func(s): return is_instance_valid(s) and s.hp>0):
						calmN.call()
						fast(4.0)
						await breathe()
						if OS.has_environment("WATCH") and g.gt.f!=null and int(g.T-t0)%(4 if OS.get_environment("WATCH")=="2" else 12)<4:
							var X_=F.filter(func(s): return is_instance_valid(s) and s.hp>0)
							var roles={}
							for q in b.parts:
								if g.valid(q):
									roles[q.role]=roles.get(q.role,0)+1
							var on={}
							for s in X_:
								var k_="%s/%s"%[s.order,(s.tgt.role if s.tgt is Ship and s.tgt.boss!=null else "x") if g.valid(s.tgt) else "-"]
								on[k_]=on.get(k_,0)+1
							print("WATCH x%.1f %4d s core %3d%% res %.2f parts %s adds %d | ours %d ships %d | %s"%[ratio,int(g.T-t0),int(100.0*b.s.hp/maxf(1.0,b.s.maxhp)),b.s.res,roles,g.ships.filter(func(s): return s.side==4 and s.boss==null).size(),X_.size(),int(X_.reduce(func(x,s): return x+s.hp+s.sh,0.0)),on])
					var A_=F.filter(func(s): return is_instance_valid(s) and s.hp>0)
					if g.gt.f==null and A_.size()>0:
						wins+=1
						left_+=A_.reduce(func(x,s): return x+s.hp+s.sh,0.0)/have
				line_.append("x%.1f won %d%s"%[ratio,wins," (%d%% left)"%int(50.0*left_*2.0/maxf(1,wins)) if wins>0 else ""])
				if wins==2:
					break
			print("TAKES level %d %-9s %s"%[lv_,kd_,"  ".join(line_)])
		print("DONE")
	if "gatesreal" in want:
		# the same question asked of a real campaign: FROM= a save, and every gate that's still shut near the front, at the strength the card says, with ships built the way that player's yards build them
		var noH=func(w):
			printerr("SCRIPT ERROR: GATESREAL ",w)
		g.hud.menu(false)
		DirAccess.copy_absolute(OS.get_environment("FROM") if OS.has_environment("FROM") else OS.get_environment("TS_SAVES")+"front.json",ProjectSettings.globalize_path(g.SAVE))
		g.load_game()
		run(1.0)
		g.hud.show_panel("")
		var calmH=func():
			g.ev=null
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.party=9e9
			g.nest_t=9e9
			g.rv.next=9e9
			g.res_t=9e9
			g.fn.next=9e9
			g.bj.next=9e9
			g.hs.next=9e9
			g.fn.on=null
		calmH.call()
		var by={}
		for s in g.wd.fleet():
			if g.warship(s) and s.title!="Wayfarer":
				by[s.cls]=by.get(s.cls,0)+1
		var all_=[]
		for c in by:
			for n in by[c]:
				all_.append(c)
		all_.shuffle()
		print("GATESREAL galaxies %d, fleet %s, strength %d, press x%.2f"%[g.gals_reached(),by,int(g.hud.strength(g.wd.fleet().filter(func(s): return g.warship(s)))),g.fn.press()])
		var seen_={}
		for a in range(0,14):
			if Data.gal_of(a)>=g.gals_reached():
				continue
			for to in Gates.beside(a):
				var kd_=Gates.kind(a,to)
				if kd_=="lane" or g.gt.open(a,to) or seen_.has(Gates.key(a,to)) or a==13 or to==13:
					continue
				if mini(Data.gal_of(a),Data.gal_of(to))>=g.gals_reached():
					continue
				seen_[Gates.key(a,to)]=1
				if not g.areas[a].won:
					g.areas[a].won=true
				if not g.wd.has(a):
					g.wd.open_area(a)
				if g.wd.hub(a)==null:
					g.wd.settle(a,3)
				g.wd.look(a)
				run(.5)
				for x in g.ships.duplicate():
					if x.side in [1,2]:
						g.gone(x)
						x.queue_free()
				g.gt.wipe()
				g.gt.clear()
				var p_=null
				for q in g.portals:
					if q.to==to:
						p_=q
				if p_==null:
					continue
				var rec=float(g.gt.rec(a,to))
				var wins=0
				var res_=[]
				for z in 2:
					calmH.call()
					g.gt.wipe()
					g.gt.clear()
					for x in g.ships.duplicate():
						if g.warship(x) or x.side!=0 or x.boss!=null:
							g.gone(x)
							g.sel.erase(x)
							x.queue_free()
					g.gt.wake_body(kd_,Gates.key(a,to),Gates.step(a,to),p_.pos-p_.pos.normalized()*30.0,p_)
					var b=g.gt.sleepers[-1] if g.gt.sleepers.size()>0 else null
					if b==null:
						noH.call("no guardian at "+Data.AREAS[to].name)
						break
					var F=[]
					var have=0.0
					while have<rec*1.1 and F.size()<70:
						var s=g.add_ship(all_[F.size()%all_.size()],0,b.c-b.c.normalized()*110.0+Vector3(randf_range(-24,24),randf_range(-8,8),randf_range(-24,24)))
						s.home=s.position
						F.append(s)
						have+=s.maxhp+s.maxsh
					var gun_=F.reduce(func(x,s): return x+Data.SHIP[s.cls].dmg*s.dmgk/maxf(.05,Data.SHIP[s.cls].cd),0.0)
					g.gt.wake(b)
					for i in F.size():
						F[i].order="move"
						F[i].tgt=null
						F[i].goal=b.c-b.c.normalized()*36.0+g.formation(i,F.size(),F[i])
						F[i].home=F[i].goal
					var t0=g.T
					while g.gt.f!=null and g.T-t0<900.0 and F.any(func(s): return is_instance_valid(s) and s.hp>0):
						calmH.call()
						fast(4.0)
						await breathe()
					var A_=F.filter(func(s): return is_instance_valid(s) and s.hp>0)
					var me=A_.reduce(func(x,s): return x+s.hp+s.sh,0.0)
					if g.gt.f==null and A_.size()>0:
						wins+=1
					res_.append("%s in %d s, %d%% left"%["won" if g.gt.f==null and A_.size()>0 else "LOST" if A_.is_empty() else "NO END",int(g.T-t0),int(100.0*me/have)])
					if z==0:
						res_.append("(%d ships, guns %d, body %d)"%[F.size(),int(gun_),int(b.H)])
				print("GATESREAL level %d %-9s to %-18s says %6d: %s"%[Gates.step(a,to),kd_,Data.AREAS[to].name,int(rec),"  ".join(res_)])
				if wins==0:
					noH.call("the %s at level %d can't be beaten with what the card says"%[kd_,Gates.step(a,to)])
		print("DONE")
	if "errands" in want:
		# what turns up on the scope in the first hour, answered with the button on the card: does the ship get there in time, and does anything come of it?
		var noL=func(w):
			printerr("SCRIPT ERROR: ERRANDS ",w)
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},4242)
		g.gd.step=99
		run(2.0)
		g.hud.show_panel("")
		var calmL=func():
			g.ev=null
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.party=9e9
			g.nest_t=9e9
			g.rv.next=9e9
			g.fn.next=9e9
			g.bj.next=9e9
			g.fn.on=null
		var W_=g.wayfarer()
		for ty in ["distress","derelict","cache","anomaly"]:
			for wait in ([0.0,45.0] if ty=="distress" else [0.0]):
				var ok=0
				var tm=[]
				var far_=[]
				for z in 8:
					calmL.call()
					for q in g.signals:
						q.done=true
						if q.node!=null:
							q.node.queue_free()
							q.node=null
					g.signals=[]
					for x in g.ships.duplicate():
						if x.side!=0:
							g.gone(x)
							x.queue_free()
					W_.position=g.seat().position+Vector3(0,6,g.seat().radius()+20.0)
					W_.order="idle"
					W_.goal=null
					W_.home=W_.position
					W_.hp=W_.maxhp
					W_.sig=null
					seed(z*13+5)
					var got=false
					for n in 400:
						g.sig_t=0.0
						run(.2)
						if n%10==9:
							await get_tree().process_frame
						if g.signals.any(func(q): return q.type==ty and not q.done):
							got=true
							break
						for q in g.signals:
							q.done=true
							if q.node!=null:
								q.node.queue_free()
								q.node=null
						g.signals=[]
					if not got:
						continue
					g.sig_t=9e9
					var sg_=g.signals.filter(func(q): return q.type==ty and not q.done)[0]
					far_.append(int(sg_.pos.distance_to(W_.position)))
					sg_.seen=true
					if wait>0.0:
						run(wait,.25)
					var t0=g.T
					g.send_nearest(sg_)
					while not sg_.done and not sg_.get("held",false) and g.T-t0<200.0 and sg_ in g.signals:
						calmL.call()
						run(1.0,.1)
					if sg_.done or sg_.get("held",false):
						ok+=1
						tm.append(int(g.T-t0))
				print("ERRANDS %-9s answered after %2d s: %d of %d done, %s s each, %s away"%[ty,int(wait),ok,far_.size(),[tm.min(),tm.max()] if tm.size()>0 else "-",[far_.min(),far_.max()] if far_.size()>0 else "-"])
				if far_.size()==0:
					noL.call("no %s ever turns up"%ty)
				elif wait<=0.0 and ok<far_.size()*.85:
					noL.call("%s: only %d of %d can be reached"%[ty,ok,far_.size()])
		print("DONE")
	if "gunfight" in want:
		# a battle from close to, to be looked at: the guns, the hits, and a big ship going down a moment at a time
		g.hud.menu(false)
		g.late_game()
		run(1.0)
		g.hud.show_panel("")
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		g.party=9e9
		g.nest_t=9e9
		g.rv.next=9e9
		g.fn.next=9e9
		g.bj.next=9e9
		for x in g.ships.duplicate():
			if g.warship(x) or x.side!=0:
				g.gone(x)
				g.sel.erase(x)
				x.queue_free()
		var C_=Vector3(330,60,260)
		seed(3)
		var A_=[]
		var B_=[]
		for c in ["flagship","cruiser","cruiser","frigate","frigate","frigate","destroyer","corvette","corvette"]:
			var s=g.add_ship(c,0,C_+Vector3(-34+randf_range(-10,10),randf_range(-9,9),randf_range(-34,34)))
			s.home=s.position
			s.look_at(C_,Vector3.UP)
			A_.append(s)
		for c in ["cruiser","cruiser","flagship","frigate","frigate","frigate","corvette","corvette","corvette"]:
			var s=g.add_ship(c,1,C_+Vector3(34+randf_range(-10,10),randf_range(-9,9),randf_range(-34,34)))
			s.home=s.position
			s.look_at(C_,Vector3.UP)
			s.local=true
			B_.append(s)
		for s in A_:
			s.tgt=B_.pick_random()
			s.order="attack"
		for s in B_:
			s.tgt=A_.pick_random()
			s.order="attack"
		g.follow=null
		g.hud.visible=false
		var cam_=func(p,d,y,x):
			g.ct_g=p
			g.cd_g=d
			g.cy_g=y
			g.cp_g=x
			g.ct=p
			g.cd=d
			settle()
		if OS.has_environment("HITS"):
			# the same few ships, close enough to see what a hit looks like on bare hull
			for s in A_+B_:
				if is_instance_valid(s):
					s.sh=0.0
					s.maxsh=0.0
					s.maxhp*=8.0
					s.hp=s.maxhp
			for n in 4:
				await film(.6)
				var T_=B_.filter(func(s): return is_instance_valid(s) and s.hp>0 and s.size()>7.0)
				if T_.is_empty():
					break
				var q=T_[n%T_.size()]
				cam_.call(q.position,q.size()*1.5,.6+n*.8,.25)
				var from_=g.add_ship("cruiser",0,g.cam.global_position+Vector3(0,3,0))
				from_.visible=false
				for z in 9:
					q.sh=0.0
					g.hurt(q,1.0,from_)
					await film(.05)
				await shot("hit_%d"%n,1)
				g.gone(from_)
				from_.queue_free()
			print("DONE")
			g.leave()
			return
		for n in 5:
			await film(2.0)
			cam_.call(C_,[95.0,70.0,60.0,48.0,80.0][n],.7+n*.5,.22)
			await film(.6)
			await shot("gun_%d"%n,1)
		# the biggest of theirs, going down
		var big_=null
		for s in B_:
			if is_instance_valid(s) and s.hp>0 and (big_==null or s.size()>big_.size()):
				big_=s
		if big_!=null:
			cam_.call(big_.position,big_.size()*3.4,1.0,.24)
			g.hurt(big_,1e9,A_[0])
			for n in 8:
				await shot("sink_%d"%n,1)
				await film([.1,.15,.25,.4,.6,.9,1.4,1.0][n])
		print("DONE")
	if "breakup" in want:
		# one big ship going down, filmed close up. run it with FPS=20. CLS= which ship, SIDE=0 for one of yours
		var noB=func(w):
			printerr("SCRIPT ERROR: BREAKUP ",w)
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},4242)
		g.gd.step=99
		run(2.0)
		g.hud.show_panel("")
		g.ev_t=9e9
		g.sig_t=9e9
		g.hud.visible=false
		g.follow=null
		var side_=int(OS.get_environment("SIDE")) if OS.has_environment("SIDE") else 1
		var boss_=OS.get_environment("BOSS")
		if boss_!="":
			g.gt.wake_body(boss_,"99-98",3,Vector3(180,40,120),g.portals[0])
			side_=0
		var s=g.gt.sleepers[-1].s if boss_!="" else g.add_ship(OS.get_environment("CLS") if OS.has_environment("CLS") else "flagship",side_,Vector3(180,40,120))
		s.rotation.y=.4
		s.order="idle"
		var z=s.size()
		g.ct_g=s.position
		g.cd_g=z*2.1
		g.cy_g=1.9
		g.cp_g=.28
		settle()
		g.ct=g.ct_g
		g.cd=g.cd_g
		settle()
		await shot("bk_0",1)
		var at_=s.position
		var n0=g.sv.wrecks.size()
		seed(6)
		if boss_!="":
			for w in 3:
				g.add_ship("corvette",0,at_+Vector3(w*8.0,-14.0,z*.8))
			var b=g.gt.sleepers[-1]
			g.gt.wake(b)
			await film(1.0)
			for q in b.parts.duplicate():
				if g.valid(q) and q!=b.s:
					q.hp=0.0
					g.gone(q)
					g.gt.part_down(q)
					q.queue_free()
			b.ph=9
			b.open=9.0
			b.s.res=1.0
			s.hp=1.0
			for x in g.sv.wrecks.duplicate():
				g.sv.gone(x)
			n0=0
			g.ct_g=s.position
			g.cd_g=z*2.1
			g.ct=g.ct_g
			g.cd=g.cd_g
			settle()
			at_=s.position
		g.hurt(s,1e9,g.wayfarer() if side_!=0 else null)
		if boss_=="" and g.sv.wrecks.size()!=n0+(1 if side_!=0 else 0):
			noB.call("wrecks left: %d"%(g.sv.wrecks.size()-n0))
		var shown=func():
			# how many hulls are standing where the ship was
			var c=0
			for h in g.hulks:
				if is_instance_valid(h.n) and h.n.visible:
					c+=1
			for w in g.sv.wrecks:
				if w.node.position.distance_to(at_)<z and w.node.get_child_count()>0 and not g.hulks.any(func(h): return h.n==w.node):
					c+=1
			return c
		var steps_=[.35,.45,.35,.15,.2,.3,.5,1.0,2.0,6.0] if not OS.has_environment("QUICK") else [.35,.45,.35,.15,.2,.4]
		for n in steps_.size():
			await film(steps_[n])
			var c=shown.call()
			print("BREAKUP after step %d: hulls %d, on fire %d, fireballs %d, wrecks %d"%[n+1,c,g.hulks.size(),g.balls.size(),g.sv.wrecks.size()])
			if c>1 and boss_=="":
				noB.call("the ship is there twice")
			await shot("bk_%d"%(n+1),1)
		if side_!=0:
			# saved in pieces, and still in pieces when it's loaded
			g.save()
			g.load_game()
			run(.5)
			var w_=g.sv.wrecks.filter(func(w): return w.pos.distance_to(at_)<z*2.0)
			print("BREAKUP after loading: ",w_.size()," wreck, in two ",w_.size()>0 and w_[0].H!=null)
			if w_.is_empty() or w_[0].H==null and z>7.0:
				noB.call("the wreck didn't come back")
		print("DONE")
	if "armada" in want:
		# two late fleets in one place: how much has to be drawn, from close to and from far off
		g.hud.menu(false)
		g.late_game()
		run(1.0)
		g.hud.show_panel("")
		g.ev_t=9e9
		for x in g.ships.duplicate():
			if g.warship(x) or x.side!=0:
				g.gone(x)
				g.sel.erase(x)
				x.queue_free()
		var C_=Vector3(330,60,260)
		seed(3)
		for n in 160:
			var s=g.add_ship(["cruiser","cruiser","cruiser","flagship","monitor"][n%5],n%2,C_+Vector3((-1 if n%2==0 else 1)*randf_range(16,90),randf_range(-26,26),randf_range(-90,90)))
			s.home=s.position
			s.local=true
			s.order="idle"
		g.follow=null
		for d in ([60.0,200.0,600.0] if not OS.has_environment("FAR") else [600.0]):
			g.ct_g=C_
			g.cd_g=d
			g.cy_g=.7
			g.cp_g=.3
			g.ct=C_
			g.cd=d
			settle()
			run(.3)
			await shot("armada_%d"%int(d))
			var cost=func():
				for i in 3:
					await RenderingServer.frame_post_draw
				return [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))]
			g.set_process(false)
			for i in 2:
				await get_tree().process_frame
			var all_=await cost.call()
			var parts_={}
			# what each kind of thing adds: hide it, look again
			for q in [["your ships",g.ships.filter(func(s): return s.side==0)],["their ships",g.ships.filter(func(s): return s.side!=0)],["cities",g.cities],["roads",g.links.map(func(l): return l.node)],["scenery",g.scen],["signals",g.signals.map(func(s): return s.node)],["everything else",g.net.get_children().filter(func(n): return not n in g.ships and not n in g.cities and not n in g.scen)]]:
				var L=q[1].filter(func(n): return n!=null and is_instance_valid(n) and n is Node3D and n.visible)
				for n in L:
					n.visible=false
				var c=await cost.call()
				for n in L:
					if is_instance_valid(n):
						n.visible=true
				parts_[q[0]]="%dk (%d)"%[(all_[1]-c[1])/1000,all_[0]-c[0]]
			print("ARMADA from %d: draws %d, triangles %dk. "%[int(d),all_[0],all_[1]/1000],parts_)
			g.set_process(true)
		print("DONE")
	if "midlook" in want:
		# each ship at the biggest size its middle version is ever used, and the full model beside it: top row full, bottom row middle
		g.hud.menu(false)
		g.new_game()
		run(1.0)
		g.hud.show_panel("")
		g.hud.visible=false
		g.follow=null
		g.set_process(false)
		g.cam.global_position=Vector3(700,420,700)
		g.cam.look_at(Vector3(1400,470,1400),Vector3.UP)
		for page in [["n_cruiser","s_cruiser","n_flagship","s_flagship"],["n_monitor","s_carrier","n_frigate","s_corvette"],["s_hauler","s_freighter","s_bulk","s_way3"],["h_flagship","h_cruiser","n_destroyer","s_tender"]]:
			var C_=g.cam.global_position-g.cam.global_basis.z*200.0
			var made=[]
			for k in page.size():
				var len_=City.mesh(page[k]+"_0").get_aabb().size.z*Data.SS
				for m in 2:
					var n=MeshInstance3D.new()
					n.mesh=City.mesh(page[k]+"_0") if m==0 else City.mid_mesh(page[k])
					if City.mesh(page[k]+"_0").get_meta("info",{}).get("paths",[]).any(func(e): return e.name=="dome"):
						print(page[k]," has a dome")
					n.scale=Vector3.ONE*Data.SS*(200.0*(float(OS.get_environment("BIG")) if OS.has_environment("BIG") else .026)/len_)
					g.net.add_child(n)
					n.global_position=C_+g.cam.global_basis.x*(k-1.5)*6.4*(float(OS.get_environment("BIG"))/.027 if OS.has_environment("BIG") else 1.0)+g.cam.global_basis.y*(1.9-3.8*m)*(float(OS.get_environment("BIG"))/.027 if OS.has_environment("BIG") else 1.0)
					n.look_at(n.global_position+g.cam.global_basis.x*1.0+g.cam.global_basis.z*.55,g.cam.global_basis.y+g.cam.global_basis.z*.35)
					made.append(n)
			await shot("mid_"+page[0])
			for n in made:
				n.queue_free()
			await get_tree().process_frame
		print("DONE")
	if "radio" in want:
		# what ships say: the right sort of line for who's speaking and what they're facing, and nothing twice until the rest of its kind has been heard
		var noR=func(w):
			printerr("SCRIPT ERROR: RADIO ",w)
		g.hud.menu(false)
		g.late_game()
		run(1.0)
		var Q=g.rad
		for k in Radio.L:
			if not Radio.WAIT.has(k) and not k.contains("_"):
				noR.call("no wait for "+k)
			if k.contains("_") and not Radio.WAIT.has(k.get_slice("_",0)):
				noR.call("nothing leads to "+k)
			var seen_={}
			for n in Radio.L[k].size():
				seen_[Q.draw(k)]=1
			if seen_.size()!=Radio.L[k].size():
				noR.call("%s repeats itself: %d of %d"%[k,seen_.size(),Radio.L[k].size()])
			for w in Radio.L[k]:
				if w.length()>54:
					noR.call("too long: "+w)
		var heard={}
		var mk=func(c,sd):
			var s=g.add_ship(c,sd,Vector3(300,20,300))
			s.tgt=null
			return s
		for c in ["corvette","flagship","miner","freighter","frigate"]:
			var s=mk.call(c,0)
			for n in 40:
				heard[Q.fits("select",s,null)]=1
			s.hp=s.maxhp*.2
			if Q.fits("select",s,null)!="select_hurt":
				noR.call("a hurt ship isn't saying so")
		for n in 60:
			heard[Q.fits("select",g.wayfarer(),null)]=1
		for q in [["corvette",1],["flagship",1],["frigate",2]]:
			var s=mk.call(q[0],q[1])
			for n in 40:
				heard[Q.fits("attack",null,s)]=1
				heard[Q.fits("kill",null,s)]=1
		heard[Q.fits("attack",null,g.cities[0])]=1
		print("RADIO sorts heard ",heard.keys())
		for w in ["select_big","select_small","select_civil","select_miner","select_way","attack_dominion","attack_big","kill_big","attack_city"]:
			if not heard.has(w):
				noR.call("never heard "+w)
		for x in g.ships.duplicate():
			if x.side in [1,2]:
				g.gone(x)
				x.queue_free()
		# a quiet hour
		g.ev_t=9e9
		g.party=9e9
		g.nest_t=9e9
		g.rv.next=9e9
		g.fn.next=9e9
		g.bj.next=9e9
		g.sg.sky_t=9e9
		var said={}
		var was=""
		for n in 7200:
			Q.tick(.5)
			if not Q.now.is_empty() and Q.now.t!=was:
				was=Q.now.t
				said[was]=said.get(was,0)+1
		print("RADIO an hour with nothing happening: ",said.size()," remarks, most often ",said.values().max() if said.size()>0 else 0)
		if said.size()<6 or said.size()>16 or said.values().max()>1:
			noR.call("small talk is off")
		print("DONE")
	if "finds" in want:
		# every report a survey ship can send: nothing twice until all of its kind have been, every choice taken both ways, and the longest of them on the card to be looked at
		var noF=func(w):
			printerr("SCRIPT ERROR: FINDS ",w)
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.sig_t=9e9
		g.party=9e9
		run(1.0)
		g.hud.show_panel("")
		for k in g.crew:
			g.crew[k]=maxi(1,int(g.crew[k]))
		for q in g.bd.items.duplicate():
			g.bd.items.erase(q)
		var worth={}
		var long_=["",0,0]
		for ty in Finds.ALL:
			g.stats_.erase("finds")
			var L=Finds.ALL[ty]
			var seen_={}
			for n in L.size():
				seen_[Finds.pick(g,ty,1,1.0).t]=1
			if seen_.size()!=L.size():
				noF.call("%s: %d of %d before one came twice"%[ty,seen_.size(),L.size()])
			# and through a save
			var F_=JSON.parse_string(JSON.stringify(g.stats_.finds))
			g.stats_.finds=F_
			Finds.pick(g,ty,1,1.0)
			worth[ty]=[]
			for n in L.size():
				if L[n].t.length()+L[n].h.length()>long_[1]:
					long_=[ty,L[n].t.length()+L[n].h.length(),n]
				if L[n].o.size()!=3:
					noF.call(L[n].h+" hasn't three choices")
				for i in 3:
					var o=L[n].o[i]
					if o.has("p")!=o.has("bad") or o.has("p")!=o.has("rb"):
						noF.call(L[n].h+": half a gamble")
					if o.has("crew") and not Data.CREW.has(o.crew):
						noF.call("nobody called "+o.crew)
					for w in [o.get("fx",{}),o.get("bad",{}),o.get("c",{})]:
						for x in w:
							if not x in Finds.RAW+["strip","sale"] and not Data.RNAME.has(x) and x!="rp" and x!="cr":
								noF.call("%s: what's %s?"%[L[n].h,x])
					for way in ([0.0,1.0] if o.has("p") else [1.0]):
						g.stats_.finds={ty:range(L.size()).filter(func(z): return z!=n)}
						g.add_signal({type=ty,pos=Vector3(260,10,200),seen=true,done=false,sub="mining",v=1})
						var sg=g.signals[-1]
						g.bd.report(sg,g.wayfarer())
						var it=null
						for q in g.bd.items:
							if is_same(q.get("sig"),sg):
								it=q
						if it==null:
							noF.call(L[n].h+" never arrived")
							continue
						if it.e.t!=L[n].t.replace("{cl}",Data.SHIP[g.wreck_class(1)].name.to_lower()):
							noF.call("got %s, not %s"%[it.e.t.left(30),L[n].t.left(30)])
						if o.has("p"):
							it.e.o[i].p=way*2.0-.5
						for k in Data.RNAME:
							g.res[k]=maxf(g.res.get(k,0.0),4000.0)
						var before=0.0
						for k in g.res:
							before+=g.res[k]*Data.PRICE.get(k,1.0)
						g.bd.open(it.id)
						g.choose(i)
						var said=g.ev.done if g.ev!=null else ""
						if not (o.get("rb","") if way==0.0 else o.r).left(16) in said:
							noF.call("%s, choice %d: said '%s'"%[L[n].h,i,said.left(60)])
						var after=0.0
						for k in g.res:
							after+=g.res[k]*Data.PRICE.get(k,1.0)
						if i==0 or not o.has("crew"):
							worth[ty].append(int(after-before))
						g.close_event()
						for q in g.bd.items.duplicate():
							g.bd.items.erase(q)
						g.boosts=[]
			print("FINDS %-9s %d of them, a choice is worth from %d to %d, %d on average"%[ty,L.size(),worth[ty].min(),worth[ty].max(),worth[ty].reduce(func(a,b): return a+b,0)/worth[ty].size()])
		for sh in [[long_[0],long_[2]],["derelict",11],["anomaly",4]]:
			g.stats_.finds={sh[0]:range(Finds.ALL[sh[0]].size()).filter(func(z): return z!=sh[1])}
			g.add_signal({type=sh[0],pos=Vector3(260,10,200),seen=true,done=false,sub="mining",v=1})
			g.bd.report(g.signals[-1],g.wayfarer())
			g.hud.toasts=[]
			g.bd.open(g.bd.items[-1].id)
			run(.3)
			await shot("find_%s_%d"%sh)
			g.close_event()
		print("DONE")
	if "said" in want:
		# the lines a long game keeps coming back to: each fits where it's used, none comes twice before its set is through, every rescue is taken to every ending
		var noS=func(w):
			printerr("SCRIPT ERROR: SAID ",w)
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.sig_t=9e9
		g.party=9e9
		run(1.0)
		g.hud.show_panel("")
		var fill_={glaziers=["Hamish Brandt","Foundry"],pickers=[],crewup=[],comet=[],dark=["Foundry"],lit=["Foundry"],raid_ship=["The Brood","your frigate"],raid_road=["The Brood","the road to Foundry"],raid_city=["The Brood","Foundry"],raid_captain=["An Ashjaw captain","Foundry"],nest=["The Brood"],back=["The Brood","Heron Landing",1250],there=["Heron Landing"],held=["Heron Landing",300],empty=["Heron Landing"],relit=["Heron Landing"],shut=["Heron Landing"],seen_watch=["Heron Landing"],seen_word=["Heron Landing"],help=["Heron Landing",900],mended=["The Patient Hour"],scope=[],gone=[]}
		for k in Say.L:
			var seen_={}
			for n in Say.L[k].size():
				seen_[Say.one(k)]=1
			if seen_.size()!=Say.L[k].size():
				noS.call(k+" repeats itself")
			for w in Say.L[k]:
				var need=w.count("%s")+w.count("%d")
				if k.begins_with("for_"):
					if need!=0 or w[0]!=w[0].to_lower() or w.ends_with("."):
						noS.call("won't follow 'for': "+w)
				elif not fill_.has(k):
					noS.call("nobody uses "+k)
				elif need!=fill_[k].size():
					noS.call("%s wants %d things and is given %d: %s"%[k,need,fill_[k].size(),w])
				else:
					var full_=w%fill_[k] if need>0 else w
					if full_.length()>135 or not full_[-1] in [".","?","!"]:
						noS.call("too long or unfinished: "+full_)
		# the market: news for everything it trades in, up and down
		for k in g.price:
			var N_=Say.NEWS.filter(func(x): return x[0]==k)
			if N_.size()>0 and (N_.all(func(x): return x[1]>1.0) or N_.all(func(x): return x[1]<1.0)):
				noS.call("prices of %s only ever go one way"%k)
			if N_.is_empty():
				print("SAID no news of ",k)
		var news_={}
		for k in g.price:
			g.res[k]=maxf(g.res.get(k,0.0),900.0)
		for n in 60:
			g.eco.news_t=0.0
			g.eco.news=[]
			g.eco.tick(.1)
			if g.eco.news.size()>0:
				news_[g.eco.news[0].s]=news_.get(g.eco.news[0].s,0)+1
		print("SAID 60 pieces of news, ",news_.size()," different")
		if news_.size()<40:
			noS.call("the news repeats itself")
		var why_={}
		for n in 60:
			g.eco.deals=[]
			g.eco.offer()
			if g.eco.deals.size()>0:
				why_[g.eco.deals[0].why]=1
		print("SAID 60 contracts, ",why_.size()," reasons")
		# every rescue
		var ends=0
		for who in Say.CALLS:
			var C=Say.CALLS[who]
			if C.c.length()+C.d.length()<20 or not C.d.ends_with("."):
				noS.call("half a call: "+who)
			var got={}
			for z in 40:
				if got.size()==C.e.size():
					break
				var was=g.journal.size()
				var t0=str(g.journal[0].s) if was>0 else ""
				g.rescue(1.0,who)
				var s_=str(g.journal[0].s)
				for e in C.e:
					if s_.contains(str(e[-1]).left(24)):
						got[e[0]]=s_
			if got.size()!=C.e.size():
				noS.call("%s: only %d of %d endings came up"%[who,got.size(),C.e.size()])
			ends+=got.size()
			for k in got:
				if got[k].length()>170:
					noS.call("long: "+got[k])
		print("SAID ",Say.CALLS.size()," calls, ",ends," endings")
		# one on the card, one lost, and one that's saved and loaded halfway
		g.hud.toasts=[]
		for n in 60:
			g.sig_t=0.0
			g.T=maxf(g.T,500.0)
			run(.2)
			if g.signals.any(func(q): return q.type=="distress" and not q.done):
				break
		var ds_=g.signals.filter(func(q): return q.type=="distress" and not q.done)
		if ds_.is_empty():
			noS.call("nobody called")
		else:
			g.hud.show_panel("missions")
			run(.3)
			await shot("said_missions")
			g.hud.show_panel("")
			var nm_=ds_[0].nm
			g.save()
			g.load_game()
			run(.3)
			if not g.signals.any(func(q): return q.type=="distress" and q.nm==nm_):
				noS.call("the call was forgotten in the save")
		print("DONE")
	if "governors" in want:
		# governors learn, say so together and not one at a time, and make up their own minds if nobody chooses for them
		var noG=func(w):
			printerr("SCRIPT ERROR: GOVERNORS ",w)
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.sig_t=9e9
		g.party=9e9
		g.rv.next=9e9
		g.fn.next=9e9
		g.nest_t=9e9
		run(1.0)
		g.hud.show_panel("")
		var M=g.mine().filter(func(c): return c.kind!="home")
		for c in M:
			c.gov.pk=[]
			c.gov.xp=10.0
			c.gov.rk=1
			c.gov.wait=0.0
		g.gr.changed()
		var j0=g.journal.size()
		var top=g.journal[0] if j0>0 else null
		for c in M:
			c.gov.xp=250.0
		fast(30.0)
		var open_=M.filter(func(c): return g.gr.gov_open(c)>0).size()
		print("GOVERNORS %d cities, %d waiting to be told"%[M.size(),open_])
		if open_!=M.size():
			noG.call("only %d of them learned anything"%open_)
		g.gr.gov_take(M[0],1)
		if g.gr.gov_open(M[0])>0 or int(M[0].gov.pk[0])!=1:
			noG.call("wouldn't take the choice")
		var out0=g.gr.cv(M[1],"out")
		fast(380.0)
		var still=M.filter(func(c): return c.gov.pk.is_empty()).size()
		if still>0:
			noG.call("%d of them are still waiting after six minutes"%still)
		if int(M[0].gov.pk[0])!=1:
			noG.call("one changed your choice")
		fast(60.0)
		var L=[]
		for q in g.journal:
			if top!=null and is_same(q,top):
				break
			if "governor" in q.s:
				L.append(q.s)
		print("GOVERNORS said ",L)
		if L.size()<1 or L.size()>3:
			noG.call("%d messages about it"%L.size())
		print("GOVERNORS chose ",M.map(func(c): return c.gov.pk).reduce(func(a,b): a[str(b)]=a.get(str(b),0)+1; return a,{}),"  output of the second ",out0," -> ",g.gr.cv(M[1],"out"))
		# for ever means for ever
		# and they rebuild their own cities, a minute after they fall, if there's enough by
		var gf=g.mine().filter(func(q): return q.kind=="foundry")[0]
		for k in ["cr","metal","glass","ore","food","water","energy","circuits","hull","parts"]:
			g.res[k]=0.0
		gf.hp=0.0
		gf.dead=true
		for n in 40:
			g.res.cr=0.0
			run(2.0)
			await get_tree().process_frame
		if gf.fix>0.0 or not gf.dead:
			printerr("SCRIPT ERROR: GOVERNORS rebuilt with nothing to build with")
		for k in ["cr","metal","glass","ore","food","water","energy","circuits","hull","parts"]:
			g.ind.room[k]=1e9
			g.res[k]=9e5
		var pest_=g.add_ship("corvette",2,gf.position+Vector3(90,0,0))
		pest_.home=pest_.position
		for n in 6:
			run(2.0)
			if not is_instance_valid(pest_) or pest_.hp<=0.0:
				break
			pest_.position=gf.position+Vector3(90,0,0)
			pest_.hp=pest_.maxhp
		if gf.fix>0.0:
			printerr("SCRIPT ERROR: GOVERNORS sent the glaziers out under fire")
		if is_instance_valid(pest_):
			g.gone(pest_)
			pest_.queue_free()
		run(12.0)
		print("GOVERNORS rebuild: under way ",gf.fix>0.0," by ",gf.gov.n)
		if gf.fix<=0.0:
			printerr("SCRIPT ERROR: GOVERNORS left a city in the dark")
		for n in 30:
			run(5.0)
			await get_tree().process_frame
		if gf.dead:
			printerr("SCRIPT ERROR: GOVERNORS never finished it")
		gf.hp=gf.maxhp*.5
		gf.hit_at=-99.0
		for n in 15:
			run(5.0)
			await get_tree().process_frame
		print("GOVERNORS mend: ",gf.rep or gf.hp>gf.maxhp*.55)
		if not gf.rep and gf.hp<gf.maxhp*.55:
			printerr("SCRIPT ERROR: GOVERNORS live with cracked glass")
		g.op.v.gov_t=30.0
		for c in M:
			c.gov.xp=750.0
			c.gov.pk=[0]
			c.gov.wait=0.0
		fast(420.0)
		if M.any(func(c): return g.gr.gov_open(c)==0):
			noG.call("somebody didn't wait when told to")
		g.op.v.gov_t=6.0
		print("DONE")
	if "portrait" in want:
		# one model by itself in open space, from the front, from above and close to. MODEL= its names, with commas between them. LEN= how long to make it
		g.hud.menu(false)
		g.new_game()
		run(1.0)
		g.hud.show_panel("")
		g.hud.visible=false
		g.follow=null
		g.set_process(false)
		for nm_ in OS.get_environment("MODEL").split(","):
			var n=MeshInstance3D.new()
			n.mesh=City.mesh(nm_+"_0")
			n.position=Vector3(1500,600,1500)
			var m_=City.city_mat()
			m_.set_shader_parameter("tscale",.1)
			City.skin(n,m_)
			var bb=n.mesh.get_aabb()
			var big_=bb.size.length()
			n.position-=bb.get_center()
			g.net.add_child(n)
			var i_=0
			for v in [[.75,.28,1.25],[2.4,.75,1.2],[-.5,.12,.62]]:
				g.cam.global_position=Vector3(1500,600,1500)+Vector3(cos(v[0])*cos(v[1]),sin(v[1]),sin(v[0])*cos(v[1]))*big_*v[2]
				g.cam.look_at(Vector3(1500,600,1500),Vector3.UP)
				i_+=1
				await shot("po_%s_%d"%[nm_,i_])
			var tr_=0
			for i in n.mesh.get_surface_count():
				tr_+=n.mesh.surface_get_array_index_len(i)/3
			print("PORTRAIT %s %d triangles in %d pieces, %s"%[nm_,tr_,n.mesh.get_surface_count(),bb.size])
			n.queue_free()
		print("DONE")
	if "chase" in want:
		# the button a player presses: a fleet at home, "Go after" or "Guard the galaxy", and everybody the stories send moving at their own pace. does it ever catch them?
		# (not the Thing Below: it comes up five minutes after it's baited, where you chose, and you're told to have your ships there first)
		var noJ=func(w):
			printerr("SCRIPT ERROR: CHASE ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		var P=g.plo
		var calmJ=func():
			g.ev=null
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.hs.next=9e9
			g.fn.on=null
		calmJ.call()
		for i in Data.GAL[1].areas:
			if g.fn.wild(i) and not g.areas[i].won and g.pe.theirs(i)<=0 and P.held(1).size()<6:
				g.areas[i].won=true
				if not g.wd.has(i):
					g.wd.open_area(i)
		for i in P.held(1):
			if g.wd.hub(i)==null:
				g.wd.settle(i,2)
		var far_=int(P.rim(1))
		for i in P.held(1):
			if g.wd.route(0,i).size()>g.wd.route(0,far_).size():
				far_=i
		print("CHASE from home to ",Data.AREAS[far_].name," is ",g.wd.route(0,far_).size()," jumps")
		var kinds=[["raiders","king",3,"a",420.0],["chair","run",5,"b",240.0],["swarm","mother",2,"a",420.0],["undead","walk",1,"b",240.0],["machines","audit",2,"a",420.0],["raiders","toll",1,"b",600.0],["chair","moot",2,"a",600.0]]
		if OS.has_environment("ONLY"):
			kinds=kinds.filter(func(x): return x[1] in OS.get_environment("ONLY").split(","))
		for how in ["hunt","guard"]:
			for q in kinds:
				# guarding is the slow half, and one who wanders and one who's quick stand for the rest. ALL=1 does them all
				if how=="guard" and not q[1] in ["king","run"] and not OS.has_environment("ALL"):
					continue
				P.reset()
				for s in g.wd.fleet():
					if g.warship(s) and not s is Mem and is_instance_valid(s):
						var o=g.cur
						g.wd.enter(s.ar)
						g.gone(s)
						g.sel.erase(s)
						s.queue_free()
						g.wd.store()
						g.wd.enter(o)
				g.wd.enter(0)
				for n in g.ad.F.keys():
					g.ad.F.erase(n)
				for c in 8:
					var s=g.add_ship(["cruiser","flagship"][c%2],0,Vector3(randf_range(-30,30),8,60))
					s.home=s.position
				var L_=g.wd.fleet().filter(func(s): return g.warship(s) and s.title!="Wayfarer")
				var n_=g.ad.form(L_)
				P.Q[1]={th=q[0],a=q[2],n=1,t=9e9,f=0,b=0,sent=1,asked=9,low={},up={},kind=false,posts={},at=far_}
				var h=P.add(1,q[1],"somebody",far_,g.hud.strength(L_)*.3,q[4])
				h.r=0
				h.dst=int(P.held(1)[0]) if int(P.held(1)[0])!=far_ else int(P.held(1)[-1])
				h.left=3
				if q[1]=="toll":
					P.sit(h)
				g.ad.order(n_,how,h.id if how=="hunt" else 1)
				var was=int(P.Q[1][q[3]])
				var t0=g.T
				var met=-1
				var went=[Data.AREAS[far_].name]
				while P.V.has(h) and g.T-t0<1800.0:
					calmJ.call()
					fast(4.0)
					if h.here and met<0:
						met=int(g.T-t0)
					if Data.AREAS[int(h.to)].name!=went[-1]:
						went.append(Data.AREAS[int(h.to)].name)
					if went.size()>9 and met<0:
						break
					await breathe()
				var ok=met>=0 and int(P.Q[1][q[3]])!=was
				print("CHASE %-5s %-6s %s  met after %d s, over after %d s, by way of %s  fleet says '%s'"%[how,q[1],"caught" if ok else "NEVER",met,int(g.T-t0),went,g.ad.F[n_].st if g.ad.F.has(n_) else "gone"])
				if not ok:
					noJ.call("a fleet told to %s never stops a %s"%[how,q[1]])
		print("DONE")
	if "meet" in want:
		# everybody the stories send down the road, met by a fleet that got there first. each has to stop, fight, be beaten, and have it count
		var noE=func(w):
			printerr("SCRIPT ERROR: MEET ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		var P=g.plo
		var calmE=func():
			g.ev=null
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.hs.next=9e9
			g.fn.on=null
		calmE.call()
		for i in Data.GAL[1].areas:
			if g.fn.wild(i) and not g.areas[i].won and g.pe.theirs(i)<=0 and P.held(1).size()<4:
				g.areas[i].won=true
				if not g.wd.has(i):
					g.wd.open_area(i)
		for i in P.held(1):
			if g.wd.hub(i)==null:
				g.wd.settle(i,2)
		var at_=int(P.held(1)[0])
		g.wd.look(at_)
		g.follow=null
		run(1.0)
		for q in [["raiders","king",3,"a"],["chair","run",5,"b"],["chair","moot",2,"a"],["swarm","mother",2,"a"],["undead","walk",1,"b"],["machines","audit",2,"a"],["abyss","beast",2,"a"]]:
			P.reset()
			for c in 6:
				var s=g.add_ship(["cruiser","flagship"][c%2],0,Vector3(0,0,0))
				s.home=s.position
			var hb=g.wd.hub(at_)
			var F_=g.wd.fleet().filter(func(s): return g.warship(s))
			for s in F_:
				if s.ar!=at_:
					s.way=[]
					g.wd.cross(s,at_)
				s.hp=s.maxhp
				s.position=hb.position+Vector3(randf_range(-30,30),6,hb.radius()+34.0)
				s.goal=null
				s.order="idle"
			P.Q[1]={th=q[0],a=q[2],n=1,t=9e9,f=0,b=0,sent=1,asked=9,low={},up={},kind=false,posts={},at=at_}
			var h=P.add(1,q[1],"somebody",at_,g.hud.strength(F_)*.3,4.0)
			h.r=0
			h.dst=int(P.held(1)[-1])
			h.left=3
			var was=int(P.Q[1][q[3]])
			var t0=g.T
			var met=false
			while P.V.has(h) and g.T-t0<700.0:
				calmE.call()
				fast(3.0)
				met=met or h.here
				if int(h.to)!=at_:
					break
				await breathe()
			print("MEET %-9s %-7s met %s, gone after %d s, %s %d -> %d"%[q[0],q[1],met,int(g.T-t0),q[3],was,int(P.Q[1][q[3]])])
			if not met:
				noE.call("nobody can stop %s"%q[1])
			elif P.V.has(h) or int(P.Q[1][q[3]])==was:
				noE.call("beating %s counts for nothing"%q[1])
		print("DONE")
	if "chair" in want:
		# what comes after the Toll King: convoys let by, stopped and missed, a favour done, and the Moot ended each of the three ways
		var noC=func(w):
			printerr("SCRIPT ERROR: CHAIR ",w)
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},4242)
		g.gd.step=99
		run(1.0)
		var P=g.plo
		var calmC=func():
			g.ev=null
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.hs.next=9e9
			g.fn.on=null
			for k in g.res:
				g.res[k]=maxf(g.res[k],60000.0)
		calmC.call()
		var L_=Data.GAL[0].areas.filter(func(i): return g.fn.wild(i))
		L_.sort_custom(func(a,b): return int(Data.AREAS[a].dep)<int(Data.AREAS[b].dep))
		for i in L_.slice(0,7):
			g.areas[i].won=true
			if not g.wd.has(i):
				g.wd.open_area(i)
		for i in L_.slice(0,7):
			if g.wd.hub(i)==null:
				g.wd.settle(i,3)
		for c in ["cruiser","cruiser","cruiser","frigate","frigate","frigate","flagship","flagship"]:
			var s=g.add_ship(c,0,Vector3(randf_range(-40,40),8,randf_range(40,80)))
			s.home=s.position
		run(2.0)
		var fresh_=func():
			P.reset()
			P.Q[0]={th="raiders",a=9,n=5,t=0.0,f=0,b=5}
			P.fin.raiders="toll_broken"
			P.second()
		fresh_.call()
		if P.Q[0].th!="chair":
			noC.call("nobody wants the job")
		P.Q[0].t=0.0
		P.second()
		print("CHAIR captains ",P.captains(0).map(func(r): return g.wr.lord(r))," | ",P.state(0))
		var next_=func():
			P.Q[0].t=0.0
			P.second()
			return P.mine_(0,"run")[-1] if P.mine_(0,"run").size()>0 else null
		var h=next_.call()
		if h==null:
			noC.call("no convoy")
		print("CHAIR first: ",P.line(h)," next ",P.word())
		var c0=g.res.cr
		var kp=int(Data.REG[h.r].keep)
		var m0=g.wr.mult(kp)
		g.hud.gsel=0
		g.hud.show_panel("paths")
		run(.3)
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=420
		run(.1)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("chair_page")
		g.hud.show_panel("")
		P.let_by(h)
		print("CHAIR let by: +%d credits, his keep %.2f -> %.2f"%[g.res.cr-c0,m0,g.wr.mult(kp)])
		if g.res.cr<=c0 or g.wr.mult(kp)<=m0 or P.Q[0].n!=1:
			noC.call("taking his money does nothing")
		if not P.Q[0].has("job"):
			P.offer(0,P.Q[0],P.captains(0))
		if not P.Q[0].has("job"):
			noC.call("nobody asks a favour")
		else:
			var jb=P.Q[0].job
			var kr=int(Data.REG[jb.r].keep)
			var m1=g.wr.mult(kr)
			print("CHAIR a favour: ",P.state(0)," next ",P.word())
			g.areas[jb.i].won=true
			P.second()
			print("CHAIR done: his keep %.2f -> %.2f"%[m1,g.wr.mult(kr)])
			if P.Q[0].has("job") or g.wr.mult(kr)>=m1:
				noC.call("the favour was for nothing")
			g.areas[jb.i].won=false
		# the second is really fought for
		h=next_.call()
		var at_=int(h.to)
		var F_=g.wd.fleet().filter(func(s): return g.warship(s))
		h.v=minf(h.v,g.hud.strength(F_)*.35)
		var hb=g.wd.hub(at_)
		if hb==null:
			g.wd.enter(at_)
			hb=g.wd.hub(at_)
		g.wd.look(at_)
		g.follow=null
		run(1.0)
		hb=g.wd.hub(at_)
		for s in F_:
			if s.ar!=at_:
				s.way=[]
				g.wd.cross(s,at_)
			s.position=hb.position+Vector3(randf_range(-30,30),6,hb.radius()+34.0)
			s.goal=null
			s.order="idle"
		h.t=2.0
		var t0=g.T
		var glass_=g.res.glass
		while P.V.has(h) and g.T-t0<900.0:
			calmC.call()
			fast(5.0)
			await breathe()
		print("CHAIR stopped one after ",int(g.T-t0)," s: glass %+d, low "%int(g.res.glass-glass_),P.Q[0].low)
		if P.Q[0].b!=1 or P.Q[0].low.is_empty():
			noC.call("the fleet never stopped it. here %s v %d"%[h.here,int(h.v)])
		# the third nobody meets
		h=next_.call()
		var n9=0
		while P.V.has(h) and n9<9:
			P.at_run(h,int(h.to),false)
			n9+=1
		print("CHAIR missed one: through in ",n9," stops, up ",P.Q[0].up)
		if n9>=9 or P.Q[0].n!=3:
			noC.call("it never gets there")
		h=next_.call()
		P.beaten(h,int(h.to))
		P.Q[0].erase("job")
		P.second()
		var M_=P.mine_(0,"moot")
		if P.Q[0].a!=2 or M_.size()!=1:
			noC.call("they never meet")
		print("CHAIR ",P.state(0)," | ",P.line(M_[0])," against a place's ",int(P.weigh(int(M_[0].to)))," next ",P.word())
		g.save()
		g.load_game()
		run(1.0)
		calmC.call()
		M_=P.mine_(0,"moot")
		if P.Q[0].a!=2 or M_.size()!=1 or not P.Q[0].low.keys().all(func(x): return x is int):
			noC.call("the save lost it")
		P.at_moot(M_[0],int(M_[0].to),false)
		var i=int(M_[0].to)
		g.wd.look(i)
		g.follow=null
		run(1.0)
		P.was_=""
		P.see()
		hb=g.wd.hub(i)
		g.ct_g=hb.position+Vector3(hb.radius()*.9,0,0)
		g.cd_g=hb.radius()*6.5
		g.cp_g=.3
		g.cy_g=.5
		g.hud.show_panel("")
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("chair_moot")
		g.hud.gsel=0
		g.hud.sel_area=i
		g.hud.show_panel("paths")
		run(.3)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("chair_map")
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=420
		run(.1)
		await shot("chair_choice")
		g.hud.show_panel("")
		if P.mine_(0,"moot").size()!=1:
			noC.call("they've gone home")
		# broken up
		var r1=int(P.captains(0)[-1])
		var k1=int(Data.REG[r1].keep)
		var m2=g.wr.mult(k1)
		P.beaten(P.mine_(0,"moot")[0],i)
		print("CHAIR broken up: %.2f -> %.2f, "%[m2,g.wr.mult(k1)],g.gr.fx_text(P.gifts()))
		if P.fin.get("chair","")!="chair_empty" or g.wr.mult(k1)>m2*.85:
			noC.call("breaking it up does nothing")
		# one of them backed
		fresh_.call()
		P.Q[0].t=0.0
		P.second()
		P.Q[0].n=4
		P.second()
		P.crown(0,r1)
		print("CHAIR backed: %.2f, sends anybody out %s, "%[g.wr.mult(k1),g.wr.sends(k1)],g.gr.fx_text(P.gifts()))
		if P.fin.get("chair","")!="chair_yours" or g.wr.sends(k1):
			noC.call("he owes you nothing")
		# left to it
		fresh_.call()
		P.Q[0].t=0.0
		P.second()
		P.Q[0].n=4
		P.second()
		var q9=P.mine_(0,"moot")[0]
		P.at_moot(q9,int(q9.to),false)
		P.at_moot(q9,int(q9.to),false)
		print("CHAIR left to it: %.2f %s"%[g.wr.mult(k1),P.fin])
		if P.fin.get("chair","")!="chair_theirs":
			noC.call("they never settle it")
		P.second()
		if P.Q[0].a!=9:
			noC.call("it starts again")
		# with only one captain left standing, the ones you've beaten want it as well
		for r in Data.REG.size():
			if Data.REG[r].k==0 and r!=r1:
				g.wr.downs[r]=1
		fresh_.call()
		if P.Q[0].th!="chair":
			noC.call("one captain isn't enough")
		P.Q[0].t=0.0
		P.second()
		var who_=[]
		for z in 4:
			h=next_.call()
			if h==null:
				noC.call("no convoy from anybody beaten")
				break
			who_.append(g.wr.lord(int(h.r)))
			P.beaten(h,int(h.to))
		P.Q[0].erase("job")
		P.second()
		print("CHAIR one left standing: ",P.captains(0).size()," captains, convoys from ",who_,", then act ",P.Q[0].a)
		if P.Q[0].a!=2 or P.claimants(0).size()<3:
			noC.call("nobody argues")
		for r in P.claimants(0):
			if g.wr.broken(r):
				P.crown(0,r)
				break
		if P.fin.get("chair","")!="chair_yours":
			noC.call("nobody beaten can be backed")
		print("DONE")
	if "toll" in want:
		# the Toll King, from the first barrier to what becomes of him, each way it can go. a gate is really fought for, and it's saved and loaded half way
		var noT=func(w):
			printerr("SCRIPT ERROR: TOLL ",w)
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},4242)
		g.gd.step=99
		run(1.0)
		if not Data.wide:
			noT.call("a new game isn't on the new kind of map")
		var P=g.plo
		var calmT=func():
			g.ev=null
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.hs.next=9e9
			g.fn.on=null
			for k in g.res:
				g.res[k]=maxf(g.res[k],60000.0)
		calmT.call()
		var L_=Data.GAL[0].areas.filter(func(i): return g.fn.wild(i))
		L_.sort_custom(func(a,b): return int(Data.AREAS[a].dep)<int(Data.AREAS[b].dep))
		# five near home, and one that lies next to one of them
		var six_=L_.slice(0,5)
		for i in L_:
			if six_.size()<6 and not i in six_ and Data.lanes(i).any(func(o): return o in six_):
				six_.append(i)
		for i in six_:
			g.areas[i].won=true
			if not g.wd.has(i):
				g.wd.open_area(i)
		for i in six_:
			if g.wd.hub(i)==null:
				g.wd.settle(i,3)
		for c in ["cruiser","cruiser","cruiser","frigate","frigate","frigate","flagship","flagship"]:
			var s=g.add_ship(c,0,Vector3(randf_range(-40,40),8,randf_range(40,80)))
			s.home=s.position
		run(2.0)
		# the card says who to take, until a fleet is on its way there. then it doesn't send them anywhere else
		var wk_=g.gd.weakest()
		if wk_.is_empty():
			noT.call("there's nobody to take a place from")
		else:
			var before_=g.gd.w_take()
			g.ad.order(g.ad.form(g.ad.loose()),"take",int(wk_[0]))
			print("TOLL card: ",before_.slice(0,1),", then on the way to ",g.gd.off_to()," and says ",g.gd.w_take())
			if before_.is_empty():
				noT.call("a fleet of %d isn't told to take a place held by %d"%[g.gd.warships(),int(wk_[1])])
			if g.gd.off_to()!=int(wk_[0]) or not g.gd.w_take().is_empty() or not g.gd.gate_word(true).is_empty():
				noT.call("the card turns a fleet round that's on its way")
			for n in g.ad.F.keys():
				g.ad.part(n)
		P.reset()
		P.second()
		if not P.Q.has(0):
			noT.call("nothing begins in the first galaxy")
		P.Q[0].t=0.0
		P.second()
		print("TOLL begins: ",P.state(0)," | ",P.V.map(func(x): return P.line(x))," | next ",P.word())
		if P.V.size()!=1:
			noT.call("there's no gate")
		var h=P.V[0]
		var at_=int(h.to)
		print("TOLL work there ",snappedf(g.fn.out(at_,"metal"),.01))
		if g.fn.out(at_,"metal")>.8:
			noT.call("it takes nothing")
		g.wd.look(at_)
		g.follow=null
		run(2.0)
		P.was_=""
		P.see()
		var hb=g.wd.hub(at_)
		g.ct_g=hb.position
		g.cd_g=hb.radius()*6.5
		g.cp_g=.3
		g.cy_g=.5
		g.hud.show_panel("")
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("toll_gate")
		g.hud.gsel=0
		g.hud.sel_area=at_
		g.hud.show_panel("paths")
		run(.3)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("toll_map")
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=420
		run(.1)
		await shot("toll_page")
		g.hud.show_panel("")
		# it spreads, to anywhere next door that's yours
		var nx_=-1
		for i in P.held(0):
			if nx_<0 and P.free_(Data.lanes(i).filter(func(o): return o!=0 and g.areas[o].won and g.fn.wild(o))).size()>0:
				nx_=i
		if nx_<0:
			noT.call("nowhere has a neighbour to spread to")
		else:
			var h2=P.add(0,"toll","a toll gate",nx_,900.0,600.0)
			P.at_toll(h2,nx_,false)
			print("TOLL gates after a while: ",P.V.size())
			if P.V.size()<3:
				noT.call("it doesn't spread")
			for x in P.V.duplicate():
				if x!=h:
					P.V.erase(x)
			P.sums()
		# fought for
		var F_=g.wd.fleet().filter(func(s): return g.warship(s))
		h.v=minf(h.v,g.hud.strength(F_)*.35)
		for s in F_:
			if s.ar!=at_:
				s.way=[]
				g.wd.cross(s,at_)
			s.position=hb.position+Vector3(randf_range(-30,30),6,hb.radius()+34.0)
			s.goal=null
			s.order="idle"
		var t0=g.T
		while P.V.has(h) and g.T-t0<900.0:
			calmT.call()
			fast(5.0)
			await breathe()
		print("TOLL fought for: ledgers ",P.Q[0].n," after ",int(g.T-t0)," s")
		if P.Q[0].n!=1:
			noT.call("the fleet never shut it. here %s v %d"%[h.here,int(h.v)])
		# paid off, and dearer every time
		var c_=[]
		while P.Q[0].n<5:
			if P.V.is_empty():
				P.Q[0].t=0.0
				P.second()
			if P.V.is_empty():
				noT.call("no more gates")
				break
			var x=P.V[0]
			if x.to==at_ and g.wr.there(at_):
				noT.call("he opened a gate under the guns of a fleet")
			calmT.call()
			c_.append(P.pay_cost(x).cr)
			P.pay_off(x)
			if c_.size()>9:
				noT.call("paying does nothing")
				break
		print("TOLL paid ",c_," ledgers ",P.Q[0].n)
		P.second()
		print("TOLL then: ",P.state(0)," captains ",P.captains(0).map(func(r): return g.wr.lord(r))," next ",P.word())
		if P.Q[0].a!=2 or P.captains(0).size()<2:
			noT.call("the ledgers lead nowhere")
		g.hud.gsel=0
		g.hud.show_panel("paths")
		run(.3)
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=420
		run(.1)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("toll_ledgers")
		g.hud.show_panel("")
		g.save()
		g.load_game()
		run(1.0)
		calmT.call()
		if P.Q[0].a!=2 or P.Q[0].n!=5:
			noT.call("the save lost it")
		var r1=int(P.captains(0)[-1])
		var kp=int(Data.REG[r1].keep)
		var m0=g.wr.mult(kp)
		P.buy_debt(0,r1)
		print("TOLL a captain bought: his keep %.2f -> %.2f, sends anybody out %s"%[m0,g.wr.mult(kp),g.wr.sends(kp)])
		if g.wr.mult(kp)>m0*.8 or g.wr.sends(kp):
			noT.call("his debt bought nothing")
		P.Q[0].t=0.0
		P.second()
		var K_=P.mine_(0,"king")
		if K_.size()!=1:
			noT.call("he never came")
		print("TOLL ",P.state(0)," | ",P.line(K_[0])," against a place's ",int(P.weigh(int(K_[0].to))))
		# nobody meets him: he walks all the way home
		var n9=0
		while int(K_[0].at)!=0 and n9<12:
			P.at_king(K_[0],int(K_[0].to),false)
			n9+=1
		print("TOLL left alone he gets home in %d stops"%n9)
		if n9>=12:
			noT.call("he never gets home")
		P.beaten(K_[0],int(K_[0].to))
		print("TOLL ",P.state(0)," next ",P.word())
		if P.Q[0].a!=4:
			noT.call("beating him changes nothing")
		g.hud.show_panel("paths")
		run(.3)
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=420
		run(.1)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("toll_choice")
		g.hud.show_panel("")
		P.done(0,"toll_kept")
		print("TOLL kept: ",g.gr.fx_text(P.gifts())," supply lines x",snappedf(1.0+g.gr.v("haul"),.01))
		if g.gr.v("haul")<.14:
			noT.call("the roads are no better")
		# and the other way through it: read out, and burned
		P.reset()
		P.Q[0]={th="raiders",a=2,n=5,t=900.0,f=0,b=5}
		P.read_out(0)
		print("TOLL read out: garrisons x%.2f, "%P.grip(0),P.V.map(func(x): return P.line(x)))
		if P.grip(0)>.9 or P.mine_(0,"king").size()!=1:
			noT.call("reading them out does nothing")
		P.beaten(P.V[0],int(P.V[0].to))
		P.done(0,"toll_broken")
		print("TOLL burned: ",g.gr.fx_text(P.gifts()))
		g.save()
		g.load_game()
		run(1.0)
		if not P.over("raiders") or P.on(0):
			noT.call("the ending wasn't saved")
		print("DONE")
	if "plots" in want:
		# what the enemy in each middle galaxy gets up to: all five stories from beginning to end, with a real fight in each, saved half way
		var noP=func(w):
			printerr("SCRIPT ERROR: PLOTS ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		var P=g.plo
		var calmP=func():
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.hs.next=9e9
			g.fn.on=null
		calmP.call()
		for i in Data.GAL[1].areas:
			if g.fn.wild(i) and not g.areas[i].won and g.pe.theirs(i)<=0 and P.held(1).size()<6:
				g.areas[i].won=true
				if not g.wd.has(i):
					g.wd.open_area(i)
		for i in P.held(1):
			if g.wd.hub(i)==null:
				g.wd.settle(i,2)
		print("PLOTS held in the second galaxy ",P.held(1).map(func(i): return Data.AREAS[i].name))
		P.reset()
		P.second()
		if not P.Q.has(1):
			noP.call("nothing begins in the second galaxy")
		print("PLOTS begins by itself: ",P.Q)
		var big_=g.wd.fleet().filter(func(s): return g.warship(s))
		for th in ["swarm","undead","machines","shard","abyss"]:
			P.reset()
			if OS.has_environment("ONLY") and not th in OS.get_environment("ONLY").split(","):
				continue
			for k in g.res:
				g.res[k]=maxf(g.res[k],90000.0)
			g.res.rp=500000.0
			P.Q[1]={th=th,a=0,n=0,t=0.0}
			P.begin(1)
			var h=P.V[0] if P.V.size()>0 else null
			print("PLOTS ",th," : ",P.state(1)," | ",P.V.map(func(x): return P.line(x))," | next ",P.word())
			calmP.call()
			run(1.0)
			if h!=null and P.sat(h):
				var rt=g.fn.out(int(h.to),"metal")
				print("PLOTS   work there ",snappedf(rt,.01)," garrisons ",snappedf(P.grip(1),.01))
			if th=="abyss" and P.lanes(1)>.4:
				noP.call("the lines still run")
			# look at it, in the place itself
			var at_=int(h.to) if h!=null else P.held(1)[0]
			if th=="undead":
				h.t=0.0
				P.second()
				at_=int(h.to)
			g.wd.look(at_)
			g.follow=null
			run(2.0)
			P.was_=""
			P.see()
			var hb=g.wd.hub(at_)
			g.ct_g=hb.position
			g.cd_g=hb.radius()*6.5
			g.cp_g=.3
			g.cy_g=.5
			g.hud.show_panel("")
			g.hud.visible=not OS.has_environment("LOOK")
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("plot_"+th)
			g.hud.gsel=1
			g.hud.sel_area=at_
			g.hud.show_panel("paths")
			run(.3)
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await get_tree().process_frame
			g.hud.side.get_child(0).get_node("S").scroll_vertical=360
			run(.1)
			await shot("plot_%s_page"%th)
			g.hud.show_panel("")
			if OS.has_environment("LOOK"):
				continue
			if th in ["swarm","machines","shard"]:
				# a real fight, with a fleet that's strong enough
				for s in big_:
					if is_instance_valid(s):
						s.maxhp*=1.0
				h.v=minf(h.v,g.hud.strength(big_.filter(func(s): return is_instance_valid(s)))*.4)
				for s in big_:
					if not is_instance_valid(s):
						continue
					if s.ar!=at_:
						s.way=[]
						g.wd.cross(s,at_)
					s.position=hb.position+Vector3(randf_range(-30,30),6,hb.radius()+34.0)
					s.goal=null
					s.order="idle"
				var t0=g.T
				var n0=int(P.Q[1].n)
				while P.Q[1].n==n0 and g.T-t0<900.0:
					calmP.call()
					run(5.0,.1)
					await breathe()
				print("PLOTS   met it after ",int(g.T-t0)," s, count ",P.Q[1].n)
				if P.Q[1].n==n0:
					noP.call(th+": the fleet never beat it. here %s v %d"%[h.here,int(h.v)])
			if th=="swarm":
				if P.V.is_empty():
					P.Q[1].t=0.0
					P.second()
				var sm=P.mine_(1,"nest")
				if sm.size()>0:
					P.smoke(sm[0])
				P.Q[1].n=6
				P.second()
			if th=="undead":
				var g0=0
				while P.Q[1].a==1 and g0<40:
					g0+=1
					if P.V.is_empty():
						P.Q[1].t=0.0
						P.second()
						continue
					var w=P.V[0]
					if w.took==0:
						P.at_walk(w,int(w.to),false)
					P.at_walk(w,int(w.to),true)
				print("PLOTS   walked with them, then ",P.state(1)," wants ",P.Q[1].get("all",{}))
				if P.Q[1].a!=2:
					noP.call("the walk never led anywhere")
				P.was_=""
				P.see()
				g.wd.look(int(P.Q[1].at))
				run(1.0)
				P.was_=""
				P.see()
				hb=g.wd.hub(int(P.Q[1].at))
				g.ct_g=hb.position
				g.cd_g=hb.radius()*6.5
				settle()
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("plot_grave")
				for z in 3:
					if P.Q[1].has("need"):
						P.Q[1].need={}
						P.load_up(1,P.Q[1])
			if th=="machines":
				P.Q[1].t=0.0
				P.second()
				var ce=P.mine_(1,"count")
				if ce.size()>0:
					P.lie(ce[0])
				P.Q[1].n=6
				P.second()
			if th=="shard":
				P.Q[1].n=4
				P.second()
				P.Q[1].need={}
				P.load_up(1,P.Q[1])
				print("PLOTS   the original is in ",P.state(1))
				if P.Q[1].a==3:
					g.areas[P.Q[1].at].won=true
					P.second()
					g.areas[P.Q[1].at].won=P.Q[1].at in P.held(1)
			if th=="abyss":
				for j in g.gals_reached():
					P.post(1,j)
				for j in P.Q[1].posts:
					P.Q[1].posts[j]=0.0
				for z in 4:
					P.Q[1].t=0.0
					P.second()
				print("PLOTS   heard it: ",P.state(1))
				P.bait(1,P.held(1)[0])
			# saved and loaded half way through the last act
			if P.Q[1].a==2:
				var bf=str([P.Q[1].a,P.Q[1].n,P.V.map(func(x): return [x.kd,x.to])])
				var dd=JSON.parse_string(JSON.stringify(P.dump()))
				P.undump(dd)
				if str([P.Q[1].a,P.Q[1].n,P.V.map(func(x): return [x.kd,x.to])])!=bf:
					noP.call(th+": a save changes it: "+bf)
				for x in P.V.duplicate():
					if x.kd in ["mother","audit","beast"]:
						print("PLOTS   ",P.line(x))
						P.beaten(x,int(x.to))
			print("PLOTS   ended: ",P.fin," gives ",P.gifts())
			if P.Q[1].a!=9 or not P.fin.has(th):
				noP.call(th+" has no end")
		print("DONE")
	if "assembly" in want:
		# seats, votes, backing a side, promises, laws that do something, a strike and a save
		var noA=func(w):
			printerr("SCRIPT ERROR: ASSEMBLY ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		var A=g.asm
		A.reset()
		A.t=0.0
		A.tick(.5)
		print("ASSEMBLY sits: ",A.on," seats ",A.total()," yours ",A.yours()," ",A.seats().map(func(s): return s.by if s!=null else {}))
		if not A.on or A.total()<8 or A.now=="":
			noA.call("it never sat")
		var one=0
		for q in Assembly.M:
			A.back=-1
			A.paid={}
			var v=A.tally(q[0])
			var w0=A.votes(0,q[0])
			one+=int(v[0]>v[1])
			for s_ in [q[3],q[4]]:
				for x in s_[2]:
					if not Grow.WORD.has(x) and not x.begins_with("r_") and not x in ["mood","cap"]:
						noA.call("nobody knows what %s is"%x)
				if s_[3].size()!=2:
					noA.call("sides of "+q[0])
			print("ASSEMBLY   %-28s %3d to %3d   %s | %s"%[q[1],v[0],v[1],g.gr.fx_text(q[3][2]),g.gr.fx_text(q[4][2])])
		print("ASSEMBLY of %d motions the first side leads in %d"%[Assembly.M.size(),one])
		if one<4 or one>Assembly.M.size()-4:
			noA.call("they're all for the same side")
		# backing somebody counts, and a promise turns heads
		A.now="mines"
		A.back=-1
		var t0=A.tally("mines")
		A.side(1)
		var t1=A.tally("mines")
		for k in g.res:
			g.res[k]=maxf(g.res[k],40000.0)
		var br=g.res.brandy
		A.promise(0)
		var t2=A.tally("mines")
		print("ASSEMBLY deeper mines: alone ",t0," backing the second ",t1," after a promise ",t2," cost ",br-g.res.brandy," brandy")
		if t1[1]<=t0[1] or t2[1]<t1[1]:
			noA.call("backing counts for nothing")
		g.hud.ctab="assembly"
		g.hud.show_panel("council")
		run(.4)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("assembly")
		await get_tree().process_frame
		g.hud.side.get_child(0).get_node("S").scroll_vertical=640
		run(.2)
		await shot("assembly2")
		g.hud.show_panel("")
		var fx0=g.gr.v("room")
		A.settle()
		run(.3)
		print("ASSEMBLY settled ",A.law," feelings ",A.P," next in ",int(A.t))
		if A.law.size()!=1 or A.now!="":
			noA.call("nothing was settled")
		if A.law.mines==1 and g.gr.v("room")<=fx0:
			noA.call("the law does nothing")
		A.P[0]=-75.0
		A.now="bread"
		A.back=-1
		A.P[0]=-90.0
		A.settle()
		if A.P[0]<=-70.0:
			print("ASSEMBLY strike ",A.strike," work ",A.spirit(0)," next ",A.word())
			if A.spirit(0)>.75:
				noA.call("a strike stops nobody")
			A.sorry(0)
			if A.spirit(0)<.9:
				noA.call("they won't come back")
		var bf=JSON.stringify(A.dump())
		A.undump(JSON.parse_string(bf))
		if JSON.stringify(A.dump())!=bf:
			noA.call("a save changes it")
		for q in Assembly.M:
			if not A.law.has(q[0]):
				A.now=q[0]
				A.settle()
		g.gr.changed()
		A.t=0.0
		A.tick(.5)
		print("ASSEMBLY everything settled: ",g.gr.fx_text(A.gifts())," and they sit again on ",A.now)
		print("DONE")
	if "books" in want:
		# supply lines, running costs, idle cities given other work, late research that needs goods as well, and the page that shows it all
		var noB=func(w):
			printerr("SCRIPT ERROR: BOOKS ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		var F=g.fr
		var calmB=func():
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.hs.next=9e9
		calmB.call()
		print("BOOKS share of what's earned that goes on running it, home and the far galaxy: ",[40,60,165,400,800,1300,1650].map(func(n): return [n,int(100*F.share(0,n)),int(100*F.share(4,n))]))
		if F.share(0,60)>0.0 or F.share(4,1650)>.75:
			noB.call("running costs out of bounds")
		var up_=g.wd.all().filter(func(i): return i!=0 and g.wd.hub(i)!=null)
		print("BOOKS places ",up_.size()," bubbles ",g.total_bubbles())
		var i0=up_.filter(func(i): return Data.gal_of(i)==0)[0]
		for k in g.res:
			g.res[k]=maxf(g.res[k],50000.0)
		var h0=g.tr.convoy_hold(i0)
		var k0=Data.gal_of(i0)
		var c0=F.line_cost(k0)
		var r0=g.res.metal
		if F.line_why(k0)!="":
			noB.call("can't better the lines: "+F.line_why(k0))
		if not F.build_line(k0):
			noB.call("the lines weren't built")
		print("BOOKS a convoy carries ",int(h0)," then ",int(g.tr.convoy_hold(i0))," for ",c0)
		if g.tr.convoy_hold(i0)<h0*1.5 or absf(r0-g.res.metal-c0.metal)>1.0:
			noB.call("the lines cost or carry the wrong amount")
		# a full home takes nothing, a bare one takes that first
		for k in Data.K:
			g.res[k]=g.ind.room.get(k,400.0)*.99
		g.res.metal=0.0
		F.look()
		var S0=g.tr.store(i0)
		for k in Data.K:
			S0[k]=g.tr.most(i0)*g.ind.size_of(k)*.9
		var cg=g.tr.clear_out(i0,300.0)
		print("BOOKS with home short of metal alone a ship loads ",cg)
		if cg.keys().is_empty() or cg.keys()[0]!="metal":
			noB.call("it didn't bring what home is short of")
		# somebody idle is given other work
		var o_=g.cur
		var who=[]
		for i in up_:
			for c in g.sd.cities(i):
				if c.kind in ["foundry","ice","farm","mining"] and c.line==0 and c.need.is_empty() and who.size()<3:
					c.level=maxi(c.level,4)
					c.fit=0.0
					who.append([i,c.id])
		for q in who:
			var S1=g.tr.store(q[0])
			for k in ["metal","ore","food","water","crystal"]:
				S1[k]=g.tr.most(q[0])*g.ind.size_of(k)
			for k in ["glass","parts","cloth","brandy"]:
				S1[k]=0.0
		for k in ["glass","parts","cloth","brandy"]:
			g.res[k]=0.0
		for k in 5:
			F.count(k)
		var id0=F.idling()
		var did=g.ind.busy_up(-1,20)
		for k in 5:
			F.count(k)
		print("BOOKS idle before and after they were given other work ",id0,F.idling()," of those set up ",who.size())
		if who.size()>0 and (not did or F.idling()[1]>=id0[1]):
			noB.call("nobody changed over")
		# research that needs goods waits for them
		for k in Data.TECH:
			if not Data.TECH[k].has("late"):
				g.tech[k]=true
		print("BOOKS late research: ",Data.TECH.keys().filter(func(k): return Data.TECH[k].has("late")).map(func(k): return [k,g.why_locked(k),g.gr.fx_text(Data.TECH[k].fx)]))
		var got0=F.carry(0)
		g.tech.erase("gauge")
		g.rp_target="gauge"
		g.res.rp=g.tech_cost("gauge")+10.0
		g.res.parts=0.0
		g.economy(.1)
		if g.tech.has("gauge"):
			noB.call("it was finished without its parts")
		g.hud.show_panel("research")
		run(.3)
		await shot("p_late_research")
		g.hud.show_panel("")
		g.res.parts=9000.0
		g.res.metal=20000.0
		g.res.rp=g.tech_cost("gauge")+10.0
		g.economy(.1)
		run(.3)
		if not g.tech.has("gauge") or F.carry(0)<=got0:
			noB.call("standard gauge does nothing")
		# the accounts add up to what the top bar says
		run(4.0)
		g.economy(.5)
		var sum_=0.0
		for k in 5:
			sum_+=F.gross[k]-F.spent[k]
		for q in F.bk:
			sum_+=q[1]
		print("BOOKS accounts ",snappedf(sum_,.1)," top bar ",snappedf(g.rate.cr,.1)," lines ",F.bk)
		if absf(sum_-g.rate.cr)>1.0:
			noB.call("the accounts don't add up")
		# the whole fleet refitted: paid for, stronger, and still so after a save
		var ws_=g.wd.fleet().filter(func(q): return g.warship(q) and not q is Mem)[0]
		var hp0=ws_.maxhp
		for k in g.hg.refit_cost():
			g.res[k]=maxf(g.res[k],g.hg.refit_cost()[k]+10.0)
		if not g.hg.refit_all():
			noB.call("no refit: "+g.hg.refit_why())
		print("BOOKS a refit: hull ",int(hp0)," to ",int(ws_.maxhp),", the next costs ",g.hg.refit_cost())
		if ws_.maxhp<=hp0:
			noB.call("a refit changes nothing")
		# one home city overrun costs its own share of the stores, once
		var hc=g.mine().filter(func(c): return c.kind=="home")[0]
		var nh=g.wd.bubbles().filter(func(c): return c.kind=="home" and g.wd.area_of(c)==0).size()
		g.res.metal=10000.0
		g.city_down(hc,null)
		var m1=g.res.metal
		g.city_down(hc,null)
		print("BOOKS a sacked home city, one of ",nh,", loses ",int(10000.0-m1)," of 10000 metal, and sacked again at once ",int(m1-g.res.metal))
		if m1>=10000.0 or m1<7400.0 or g.res.metal<m1-1.0:
			noB.call("sacking takes the wrong amount")
		hc.hp=hc.maxhp
		F.build_house(0)
		g.res.cr=900000.0
		g.res.glass=9000.0
		g.res.cloth=9000.0
		g.res.instr=900.0
		var sh0=F.share(0,900.0)
		F.build_house(0)
		if F.share(0,900.0)>=sh0:
			noB.call("a counting house saves nothing")
		var keepL=F.L.duplicate()
		var keepH=F.H.duplicate()
		g.save()
		F.reset()
		g.load_game()
		g.hud.menu(false)
		if g.fr.L!=keepL or g.fr.H!=keepH:
			noB.call("lines or houses lost in a save: %s %s"%[g.fr.L,g.fr.H])
		calmB.call()
		run(5.0)
		for k in 5:
			F.count(k)
		g.hud.ktab="books"
		g.hud.show_panel("market")
		run(.4)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("p_books")
		g.hud.side.get_child(0).get_node("S").scroll_vertical=520
		run(.2)
		await shot("p_books2")
		g.hud.show_panel("")
		g.tech.erase("theatres")
		print("BOOKS next card ",g.gd.next()," lines word ",F.word())
		print("DONE")
	if "zoom" in want:
		# one pull back, from a face in a crowd to every galaxy there is, with nothing on the screen. FROM is a late save
		if OS.has_environment("FROM"):
			DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
			g.hud.menu(false)
			g.load_game()
		else:
			g.hud.menu(false)
			g.late_game()
		g.ev=null
		g.hud.show_event()
		run(3.0)
		g.hud.visible=false
		var hz=g.mine().filter(func(x): return x.kind=="home")
		hz.sort_custom(func(a_,b_): return a_.position.length()<b_.position.length())
		var h_=hz[0]
		var only=OS.get_environment("ZOOM") if OS.has_environment("ZOOM") else ""
		if only=="" or "r" in only:
			for id in ["theatre","market"]:
				g.room.open(h_,id)
				g.room.free=true
				for q in [[1.6,.10],[3.0,.12],[6.0,.18],[11.0,.28],[18.0,.40]]:
					g.room.dist=q[0]
					g.room.pitch=q[1]
					for i in 12:
						g._process(.05)
					await shot("zr_%s_%d"%[id,int(q[0]*10)])
				g.room.close()
			run(1.0)
		if "f" in only:
			# faces: whoever sits nearest the middle of the market hall, from in front
			g.room.open(h_,"market")
			g.room.free=true
			for i in 12:
				g._process(.05)
			var W_=[]
			for m_ in g.room.crowd:
				for i in m_.mm.instance_count:
					W_.append(m_.mm.get_instance_transform(i))
			W_.sort_custom(func(a_,b_): return Vector2(a_.origin.x,a_.origin.z).length()<Vector2(b_.origin.x,b_.origin.z).length())
			print("ZOOM people ",W_.size()," nearest ",W_.slice(0,4).map(func(x_): return x_.origin))
			for j in mini(8,W_.size()):
				var fw=W_[j].basis.z.normalized()
				g.room.foc=W_[j].origin+Vector3(0,1.18,0)
				g.room.yaw=atan2(fw.x,fw.z)+.35
				g.room.dist=1.7
				g.room.pitch=.03
				for i in 3:
					g._process(.02)
				await shot("zf_%d"%j)
				if j in [1,3,7]:
					for q in [[.62,1.36,.02,.30],[3.4,1.0,.08,.40],[8.5,.9,.20,.45],[15.0,1.0,.30,.5]]:
						g.room.dist=q[0]
						g.room.foc=W_[j].origin.lerp(Vector3(0,W_[j].origin.y,0),clampf((q[0]-2.0)/8.0,0.0,1.0))+Vector3(0,q[1],0)
						g.room.pitch=q[2]
						g.room.yaw=atan2(fw.x,fw.z)+q[3]
						for i in 2:
							g._process(.01)
						await shot("zf_%d_%03d"%[j,int(q[0]*10)])
			g.room.close()
		if only=="" or "s" in only:
			g.follow=null
			g.focus(h_,h_.radius()*1.6)
			run(1.0)
			settle()
			var P_=h_.movers.filter(func(q): return q.who).map(func(q): return q.node)+h_.statues.filter(func(q): return q.has_meta("who"))
			P_.sort_custom(func(a_,b_): return a_.global_position.distance_to(g.cam.global_position)<b_.global_position.distance_to(g.cam.global_position))
			g.set_process(false)
			for j in mini(3,P_.size()):
				for q in [1.6,3.2]:
					var at_=P_[j].global_position+Vector3.UP*h_.scale.x*.3
					g.cam.global_position=at_+(g.cam.global_position-at_).normalized()*h_.scale.x*q
					g.cam.look_at(at_)
					await shot("zs_%d_%d"%[j,int(q*10)])
			g.set_process(true)
		var from_=float(OS.get_environment("NEAR")) if OS.has_environment("NEAR") else 0.0
		var upto_=float(OS.get_environment("FAR")) if OS.has_environment("FAR") else 1e9
		if "e" in only:
			# twenty even steps between as close as the wheel goes and as far: one spot, one angle, and each step the same number of times further back
			for n in range(int(from_),mini(20,int(upto_)+1)):
				var de=7.0*pow(2.2e7/7.0,n/19.0)
				g.follow=null
				g.ct_g=h_.position+Vector3(0,-1.6,0)
				g.cd_g=de
				g.cd=de
				g.cp_g=.42
				g.cy_g=.7
				run(1.0)
				g.follow=null
				g.ct_g=h_.position+Vector3(0,-1.6,0)
				g.cd_g=de
				g.cp_g=.42
				g.cy_g=.7
				settle()
				print("ZOOM step ",n+1," wanted ",de," is ",g.cd," tilt ",g.cp_g)
				await shot("ze_%02d"%(n+1))
		if only=="" or "w" in only:
			g.follow=null
			g.ct_g=h_.position
			for cd_ in [7,10,14,20,30,42,60,90,140,220,390,700,1200,2200,4500,9000,16000,3.0e4,6.0e4,1.0e5,1.8e5,3.5e5,6.0e5,8.5e5,1.3e6,2.2e6,3.6e6,6.0e6,9.5e6,1.4e7,2.2e7]:
				if cd_<from_ or cd_>upto_:
					continue
				g.follow=null
				if cd_<40:
					g.ct_g=h_.position+Vector3(0,-1.6 if cd_<25 else -.6,0)
				g.cd_g=float(cd_)
				g.cd=float(cd_)
				g.cp_g=.36 if cd_<100 else .46 if cd_<9000 else .62
				g.cy_g=.7
				run(1.5)
				g.cd_g=float(cd_)
				settle()
				await shot("zw_%09d"%int(cd_))
		print("DONE")
	if "onguard" in want:
		# a galaxy with nests in it and one fleet told to guard it: is it seen to without anybody asking? played for real. TH picks another story
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		for i in Data.GAL[1].areas:
			if g.fn.wild(i) and not g.areas[i].won and g.pe.theirs(i)<=0 and g.plo.held(1).size()<7:
				g.areas[i].won=true
				if not g.wd.has(i):
					g.wd.open_area(i)
		for i in g.plo.held(1):
			if g.wd.hub(i)==null:
				g.wd.settle(i,3)
		var W_=g.wd.fleet().filter(func(s): return g.warship(s))
		var n_=g.ad.form(W_)
		g.ad.order(n_,"guard",1)
		var P=g.plo
		P.reset()
		P.Q[1]={th=OS.get_environment("TH") if OS.has_environment("TH") else "swarm",a=0,n=0,t=0.0}
		P.begin(1)
		var t0=g.T
		var said_=""
		while g.T-t0<float(OS.get_environment("MIN") if OS.has_environment("MIN") else "20")*60.0 and P.Q[1].a!=9:
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.ev_t=9e9
			run(5.0,.2)
			await breathe()
			var w_="%s a %d n %d  | %s | fleet: %s"%[P.Q[1].th,P.Q[1].a,P.Q[1].n,str(P.V.map(func(h): return [h.kd,Data.AREAS[int(h.to)].name,int(h.v),h.here])),g.ad.F[n_].st if g.ad.F.has(n_) else "gone"]
			if w_.split("|")[0]+str(P.V.size())!=said_:
				said_=w_.split("|")[0]+str(P.V.size())
				print("GUARD %4d s  %s"%[int(g.T-t0),w_.left(330)])
		print("GUARD after %d minutes: %d dealt with, %d still about, ended %s"%[int((g.T-t0)/60),P.Q[1].n,P.V.size(),str(P.fin)])
		print("DONE")
	if "closeup" in want:
		# looking straight at the middle of each kind of city, as when it's double clicked: the camera must stand back from it, never inside a wall. and a blast ring
		g.hud.menu(false)
		g.late_game()
		run(2.0)
		g.ev_t=9e9
		g.fn.next=9e9
		g.bj.next=9e9
		g.party=9e9
		for k in ["military","foundry","home","shipyard","research"]:
			var c=g.mine().filter(func(x): return x.kind==k)
			if c.is_empty():
				continue
			g.focus(c[0],12.0)
			g.cp_g=.42
			run(1.0)
			for i in 60:
				await get_tree().process_frame
				if g.sld.have.has(c[0].mi.mesh):
					break
			run(1.0)
			settle()
			var away_=g.cam.global_position.distance_to(g.cosmos.F)
			print("CLOSEUP ",k," asked for 12, stands at %.1f"%away_)
			if away_<11.0:
				printerr("SCRIPT ERROR: CLOSEUP the camera is pushed into ",k)
			g.hud.toasts=[]
			await shot("closeup_"+k)
		g.ct_g=Vector3(-60,30,60)
		g.cd_g=90.0
		g.follow=null
		settle()
		g.boom(g.ct_g,6.0)
		g.ring(g.ct_g,26.0)
		for i in 3:
			g._process(.09)
		g.hud.toasts=[]
		await shot("closeup_ring")
		print("DONE")
	if "wheel" in want:
		# one mouse wheel, all the way: every galaxy, down to a face in a crowd, and back out again
		var noW=func(w):
			printerr("SCRIPT ERROR: WHEEL ",w)
		g.hud.menu(false)
		g.late_game()
		run(3.0)
		g.unlocked=4
		g.ev_t=9e9
		g.fn.next=9e9
		g.bj.next=9e9
		g.party=9e9
		g.rv.next=9e9
		var hw_=g.mine().filter(func(x): return x.kind=="home")[0]
		if not "market" in hw_.blds:
			hw_.blds=["market"]+hw_.blds.slice(0,2)
		g.follow=null
		g.ct_g=hw_.position
		g.cd_g=1.05e7
		g.cd=g.cd_g
		run(1.0)
		var vs_=get_viewport().get_visible_rect().size
		var turn=func(up,at_):
			var e=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
			e.pressed=true
			e.position=at_
			e.global_position=at_
			g._unhandled_input(e)
		var n1=0
		var met=[]
		var mark=[9e5,1e5,9000,700,34,8,2.7]
		while n1<130 and not (g.room.on and g.room.dist<=Room.FACE*1.02):
			n1+=1
			var at_=vs_*.5
			if g.room.on:
				# at whoever is nearest the middle
				var H_=g.room.heads().map(func(h): return h+Room.AT_).filter(func(h): return not g.cam.is_position_behind(h))
				if H_.size()>0:
					H_.sort_custom(func(a_,b_): return g.cam.unproject_position(a_).distance_to(vs_*.5)<g.cam.unproject_position(b_).distance_to(vs_*.5))
					at_=g.cam.unproject_position(H_[0])
			elif g.cd<3000.0 and g.cd>14.0 and not g.cam.is_position_behind(hw_.position):
				at_=g.cam.unproject_position(hw_.position+Vector3(0,-1.5,2.0)).clamp(Vector2.ZERO,vs_)
			if g.in_n>0:
				g.in_t=Time.get_ticks_msec()*.001
			turn.call(true,at_)
			for i in 8:
				g._process(.04)
			if not g.room.on and g.cd<60.0:
				await get_tree().process_frame
			if not g.room.on and mark.size()>0 and g.cd<=mark[0]:
				met.append([n1,int(g.cd)])
				mark.pop_front()
				if g.cd<9.0:
					g.hud.toasts=[]
					g.hud.bigt.l=0.0
					await shot("wheel_street%d"%mark.size())
			if g.room.on and met[-1][1]>=0:
				met.append([n1,-1])
				print("WHEEL indoors at turn ",n1,": ",g.room.kind)
				await shot("wheel_door")
		print("WHEEL from every galaxy to a face in ",n1," turns, by way of ",met)
		await shot("wheel_face")
		if not g.room.on or g.room.dist>Room.FACE*1.02:
			noW.call("never got to a face: room %s cd %.1f"%[g.room.on,g.cd])
		var n2=0
		while n2<130 and (g.room.on or g.cd_g<1.04e7):
			n2+=1
			var was_on=g.room.on
			turn.call(false,vs_*.5)
			for i in 6:
				g._process(.04)
			if g.room.on and n2==9:
				await shot("wheel_back")
			if was_on and not g.room.on:
				print("WHEEL out of the door at turn ",n2," at distance ",snappedf(g.cd,.1))
				run(.6)
				await shot("wheel_out")
		print("WHEEL and all the way out again in ",n2)
		if g.room.on or g.cd_g<1.04e7:
			noW.call("never got out again")
		print("DONE")
	if "ways" in want:
		# do the stewards see to the supply lines by themselves? FROM is a late save
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		g.ev=null
		run(1.0)
		for k in 5:
			if g.sd.can(k):
				g.sd.hire(k,2 if k>0 else 1)
		for n in int(OS.get_environment("N") if OS.has_environment("N") else "12"):
			for n2 in 40:
				var m0=g.res.metal
				var sd0=str(g.sd.S.keys().map(func(k): return [k,g.sd.S[k].nb,g.sd.S[k].ng]))
				var L0=str(g.fr.L)
				run(.25,.25)
				if g.res.metal<m0-250.0:
					print("WAYS drop %d of metal at %d s: stewards %s then %s lines %s then %s  convoys carrying %s  in dock %s"%[int(m0-g.res.metal),n*10,sd0,g.sd.S.keys().map(func(k): return [k,g.sd.S[k].nb,g.sd.S[k].ng]),L0,g.fr.L,g.wd.fleet().filter(func(q): return q.duty.get("k","")=="convoy" and q.duty.get("cg",{}).has("metal")).map(func(q): return [q.ar,int(q.duty.a),q.duty.out,int(q.duty.cg.metal)]).slice(0,5),g.all_ships().filter(func(q): return q.side==0 and q.order=="repair").size()])
			if n%6==5:
				print("WAYS metal wanted: lamp road ",g.cw.P.keys().map(func(k): return [k,g.cw.P[k].n,int(g.cw.P[k].need.get("metal",0)),int(g.cw.P[k].all.get("metal",0))])," peoples ",g.pe.P.keys().map(func(k): return g.pe.P[k].want)," expedition ",g.ind.cx.keys().map(func(k): return int(g.ind.cx[k].need.get("metal",0)))," in dock ",g.all_ships().filter(func(q): return q.side==0 and q.order=="repair").size()," orders ",g.eco.auto)
			print("WAYS metal rate %+.1f in %.1f room %d reserve %d"%[g.rate.metal,g.tr.inn.get("metal",0.0),int(g.ind.room.metal),int(g.fr.reserve("metal"))])
			print("WAYS %3d s  due %d saving %s  metal %d parts %d cr %d  idle %s  lines %s  stewards %s"%[n*10,g.fr.due,g.fr.saving,int(g.res.metal),int(g.res.parts),int(g.res.cr),g.fr.idle,g.fr.L,g.sd.S.keys().map(func(k): return [k,g.sd.S[k].p,snappedf(g.sd.S[k].tt,.1),snappedf(float(g.sd.S[k].get("wy",0.0))-g.T,.1)])])
		g.hud.ktab="books"
		g.hud.show_panel("market")
		run(.4)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("ways_books")
		g.hud.show_panel("")
		print("DONE")
	if "forts" in want:
		# what stands in the enemy's places, close to and from further off, in two galaxies' colours
		g.start_war()
		g.hud.menu(false)
		run(1.0)
		g.ev_t=9e9
		g.fn.next=9e9
		g.party=9e9
		var n_=0
		for u_ in ["keep","watch","store","yard"]:
			for k_ in [2,1]:
				var A_=Data.GAL[k_].areas.filter(func(i): return g.wr.use(i)==u_ and not g.safe(i))
				if A_.is_empty():
					continue
				if not g.wd.has(A_[0]):
					g.wd.open_area(A_[0])
				g.wd.look(A_[0])
				run(1.0)
				g.follow=null
				g.ct_g=Vector3(0,2,0)
				g.cd_g=150.0 if u_=="keep" else 95.0
				g.cp_g=.34
				g.cy_g=.8
				settle()
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("fort_"+u_)
				if u_=="keep":
					g.cd_g=60.0
					g.cp_g=.2
					settle()
					await shot("fort_close")
				break
		print("DONE")
	if "darklook" in want:
		# the Long Night from far away: as it begins, well under way, and gathered in the middle
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		g.won=true
		g.eco.ending="free"
		g.rv.over="fallen"
		g.nt.on=true
		g.nt.tide=9e9
		g.unlocked=4
		for q in [["a",1,[]],["b",6,["1"]],["c",13,["0","1","3"]]]:
			g.nt.D={}
			for k in 5:
				if str(k) in q[2]:
					continue
				var A_=Data.GAL[k].areas.duplicate()
				A_.reverse()
				for j in mini(q[1],A_.size()):
					if A_[j]!=0:
						g.nt.D[str(A_[j])]=1
			for k in q[2]:
				g.nt.L[k]={n=4,at=Data.GAL[int(k)].areas[0],all={},need={},on=true}
			g.nt.heart=int(Data.GAL[4].areas[-1]) if q[0]=="c" else -1
			g.cosmos.darks()
			g.cosmos.lamps()
			g.hud.show_panel("")
			g.wd.look(0)
			g.cd_g=Cosmos.VIEW[3]
			g.cp_g=.8
			g.follow=null
			for i in 30:
				g.camera(.1)
			g.cd=g.cd_g
			settle()
			g.cosmos.update(g.cd,0)
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("dark_"+q[0])
		print("DONE")
	if "raids" in want:
		# who knocks cities out, and whether the same ones fall again and again. FROM= a saved game, MIN= how many minutes, SEED=
		seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4)
		g.hud.menu(false)
		if OS.has_environment("FROM"):
			DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
			g.load_game()
		else:
			# raiders who've finished go home, whatever it was that finished them, and so does whoever an attack leaves behind
			var bad_=func(q):
				printerr("SCRIPT ERROR: RAIDS ",q)
			g.late_game()
			g.ev_t=9e9
			g.fn.next=9e9
			g.party=9e9
			run(2.0)
			for z in g.ships.duplicate():
				if z.side!=0 or g.warship(z):
					g.gone(z)
					z.queue_free()
			g.signals=g.signals.filter(func(q): return q.type!="raiders")
			var c0=g.mine().filter(func(c): return c.kind=="mining")[0]
			var party_=func(n,by):
				var L=[]
				for k in n:
					var z=g.add_ship("corvette",2,c0.position+Vector3(60+k*4,6,0))
					z.home=c0.position+Vector3(90,0,40)
					z.order="raid"
					z.guard=c0
					z.goal=c0.position
					z.fl=g.T+by
					g.raider(z)
					L.append(z)
				return L
			var left_=func():
				return g.ships.filter(func(z): return is_instance_valid(z) and z.hp>0 and z.side in [1,2] and z.boss==null and not z.has_meta("gar"))
			var four_=party_.call(4,300.0)
			for z in four_:
				z.tgt=c0
			c0.hp=0.0
			g.city_down(c0,four_[0])
			run(1.0)
			print("RAIDS a city falls to four: dark ",c0.dead,", and they ",left_.call().map(func(z): return z.order))
			for n in 50:
				run(1.0)
			if left_.call().size()>0:
				bad_.call("they stayed after the city fell: %s"%[left_.call().map(func(z): return z.order)])
			c0.dead=false
			c0.hp=c0.maxhp
			var hurt_=party_.call(3,300.0)
			for z in hurt_:
				z.hp=z.maxhp*.2
				z.sh=0.0
			for n in 60:
				run(1.0)
			if left_.call().size()>0:
				bad_.call("the hurt ones settled down here")
			c0.hp=c0.maxhp
			party_.call(3,300.0)
			run(1.0)
			g.save()
			g.load_game()
			run(.5)
			print("RAIDS after a save ",left_.call().size()," of three, ",left_.call().map(func(z): return z.order))
			for n in 60:
				run(1.0)
			if left_.call().size()>0:
				bad_.call("a saved raid never went home")
			for k in 3:
				var z=g.add_ship("cruiser",1,g.seat().position+Vector3(50+k*12,8,0))
				z.order="raid"
				z.set_meta("host",7)
				g.send_off(z)
			for n in 60:
				run(1.0)
			if left_.call().size()>0:
				bad_.call("a beaten host stayed: %s"%[left_.call().map(func(z): return z.order)])
			# a nest keeps its own
			g.add_signal({type="raiders",pos=Vector3(0,0,420),seen=true,done=false,sub="home",v=1})
			run(2.0)
			var nest_=left_.call().size()
			for n in 20:
				run(1.0)
			print("RAIDS a nest has ",nest_," and a minute later ",left_.call().size())
			if nest_==0 or left_.call().size()<nest_:
				bad_.call("a nest lost its guards")
			print("DONE")
			g.leave()
			return
		var end_=g.T+float(OS.get_environment("MIN"))*60.0
		var fell_={}
		var was_={}
		var from_=g.T
		while g.T<end_:
			run(1.0)
			await get_tree().process_frame
			for c in g.wd.bubbles():
				var i=g.wd.area_of(c)
				var k_="%s %d in %s"%[c.title,c.id,Data.AREAS[i].name]
				if c.dead and not was_.get(k_,false):
					fell_[k_]=fell_.get(k_,0)+1
					var by=g.ships.filter(func(z): return z.side!=0 and z.position.distance_to(c.position)<120.0) if i==g.cur else (g.wd.W[i].ships.filter(func(z): return is_instance_valid(z) and z.side!=0 and z.position.distance_to(c.position)<120.0) if g.wd.W.has(i) else [])
					print("%5.1f min  RAIDS %s falls, level %d, guns %s, shell %d, to %s"%[g.T/60.0,k_,c.level,g.bl.guns(c),int(c.maxhp),by.slice(0,6).map(func(z): return "%s %s side %d fl %d meta %s guard %s home %d"%[z.title,z.order,z.side,int(z.fl-g.T),z.get_meta_list(),z.guard.title if is_instance_valid(z.guard) and z.guard!=null else "-",int(z.home.distance_to(z.position))])])
				was_[k_]=c.dead
		var worst=0
		for k in fell_:
			worst=maxi(worst,fell_[k])
		print("RAIDS in %d minutes %d fell, the worst of them %d times: %s"%[int((g.T-from_)/60.0),fell_.values().reduce(func(x,y): return x+y,0),worst,fell_])
		print("DONE")
		g.leave()
		return
	if "mash" in want:
		# a small child with a controller: anything pressed at any moment, for the best part of two thousand presses. nothing may break, and there's always a way back out. SEED=
		var rng_=RandomNumberGenerator.new()
		rng_.seed=int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 9
		var P=g.pad
		g.hud.menu(false)
		g.late_game()
		run(1.0)
		var been_={}
		var B_=[P.A,P.A,P.A,P.B,P.X,P.Y,P.L1,P.R1,P.L3,P.R3,P.VIEW,P.MENU,P.UP,P.DOWN,P.DOWN,P.LEFT,P.RIGHT,P.RIGHT]
		for n in 1800:
			if rng_.randf()<.35:
				var e=InputEventJoypadMotion.new()
				e.axis=rng_.randi()%6
				e.axis_value=[0.0,0.0,1.0,-1.0,.6][rng_.randi()%5] if e.axis<4 else [0.0,0.0,1.0][rng_.randi()%3]
				Input.parse_input_event(e)
			else:
				var b=B_[rng_.randi()%B_.size()]
				if P.alive(P.at) and P.words_on(P.at)=="Quit" and b==P.A:
					b=P.UP
				for yes in [true,false]:
					var e=InputEventJoypadButton.new()
					e.button_index=b
					e.pressed=yes
					Input.parse_input_event(e)
					if yes:
						Input.flush_buffered_events()
						run([.05,.05,.1,.5][rng_.randi()%4],.05)
			Input.flush_buffered_events()
			run(.05,.05)
			await get_tree().process_frame
			been_[P.there]=been_.get(P.there,0)+1
			if not g.started:
				# it found its way to a new game's first page, or gave the old one up
				g.hud.menu(false)
				g.late_game()
				run(.5)
		for a in 6:
			var e=InputEventJoypadMotion.new()
			e.axis=a
			e.axis_value=0.0
			Input.parse_input_event(e)
		Input.flush_buffered_events()
		for n in 14:
			if P.there=="world" and not P.ui and g.hud.panel=="":
				break
			for yes in [true,false]:
				var e=InputEventJoypadButton.new()
				e.button_index=P.VIEW if P.there=="pilot" else P.B
				e.pressed=yes
				Input.parse_input_event(e)
				Input.flush_buffered_events()
				run(.1,.05)
			for w in 3:
				await get_tree().process_frame
				run(.05,.05)
		print("MASH where it's been: ",been_)
		print("MASH and it ends up in ",P.there,", on a button ",P.ui,", page '",g.hud.panel,"'")
		if not P.there in ["world","far"]:
			printerr("SCRIPT ERROR: MASH there's no way back out of "+P.there)
		if been_.size()<6:
			printerr("SCRIPT ERROR: MASH hardly went anywhere")
		print("DONE")
		g.leave()
		return
	if "outfit" in want:
		# an expedition that's short of everything, and somebody with money: outfitters bring the rest, leave you your last credits, and it sails
		var noO=func(q):
			printerr("SCRIPT ERROR: OUTFIT ",q)
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.party=9e9
		g.fn.next=9e9
		g.rv.next=9e9
		g.bj.next=9e9
		run(2.0)
		var e_=Data.GAL[0].exit
		if g.ind.cx.is_empty():
			g.ind.begin(0,e_[0],e_[1])
		var k_=str(g.ind.cx.keys()[0])
		var q_=g.ind.cx[k_]
		var left_=func():
			var n=0.0
			for x in q_.need:
				n+=q_.need[x]*Data.PRICE[x]
			return n
		for x in q_.all:
			g.res[x]=0.0
		g.res.cr=g.ind.purse()*8.0
		print("OUTFIT card with money: ",g.ind.word())
		if not "outfitters" in str(g.ind.word()):
			noO.call("nobody says it can be bought")
		g.wd.look(0)
		g.hud.show_panel("paths")
		run(.3)
		g.hud.toasts=[]
		await shot("outfit_ask")
		var n0=left_.call()
		run(60.0)
		if left_.call()<n0*.8:
			noO.call("it came aboard by itself")
		q_.buy=true
		var c1=g.res.cr
		var n1=left_.call()
		run(60.0)
		print("OUTFIT in a minute: worth %d of %d came aboard, for %d credits, %d a second"%[int(n1-left_.call()),int(n1),int(c1-g.res.cr),int(q_.bill)])
		g.hud.refresh()
		run(.1)
		g.hud.toasts=[]
		await shot("outfit_buys")
		if left_.call()>=n1 or g.res.cr>=c1:
			noO.call("nothing was bought")
		g.res.cr=g.ind.purse()*1.5
		for n in 12:
			run(5.0)
			await get_tree().process_frame
		print("OUTFIT they leave ",int(g.res.cr)," of a purse of ",int(g.ind.purse())," with ",q_.need.size()," goods still wanted")
		if g.res.cr<g.ind.purse()*.8:
			noO.call("they emptied the purse")
		var got_=q_.paid
		g.save()
		g.load_game()
		q_=g.ind.cx[k_]
		if not q_.get("buy",false) or absf(float(q_.paid)-got_)>got_*.05+50.0:
			noO.call("a save forgets them")
		var t0=g.T
		for x in q_.need:
			q_.need[x]*=.04
		while g.ind.cx.has(k_) and g.T<t0+600.0:
			g.res.cr=maxf(g.res.cr,4e5)
			run(5.0)
			await get_tree().process_frame
		print("OUTFIT with money to burn the last of it takes %d seconds"%int(g.T-t0))
		if g.ind.cx.has(k_):
			noO.call("it never sailed")
		if g.gals_reached()<2:
			noO.call("and the galaxy isn't open")
		print("DONE")
		g.leave()
		return
	if "pad" in want:
		# the whole game with nothing but a controller in hand, on a screen the size of a Steam Deck's. every button on every page has to be within reach
		var bad_=func(q):
			printerr("SCRIPT ERROR: PAD ",q)
		var P=g.pad
		get_window().size=Vector2i(1280,800)
		g.op.v.ui=1.2
		g.op.apply()
		for n in 4:
			await get_tree().process_frame
		var send=func(e):
			Input.parse_input_event(e)
			Input.flush_buffered_events()
		var hold_=func(b,yes):
			var e=InputEventJoypadButton.new()
			e.button_index=b
			e.pressed=yes
			send.call(e)
		var push_=func(b,sec=.1):
			hold_.call(b,true)
			run(sec,.05)
			hold_.call(b,false)
			run(.05,.05)
			await get_tree().process_frame
			await get_tree().process_frame
			run(.05,.05)
		var stick_=func(a,v):
			var e=InputEventJoypadMotion.new()
			e.axis=a
			e.axis_value=v
			send.call(e)
		var on_=func():
			return P.words_on(P.at) if P.alive(P.at) else "nothing"
		# the menu
		await push_.call(P.A)
		if not P.on or P.there!="menu":
			bad_.call("it doesn't wake up")
		print("PAD menu starts on ",on_.call())
		await shot("pad_menu")
		var seen_=[on_.call()]
		for n in 9:
			await push_.call(P.DOWN)
			if not on_.call() in seen_:
				seen_.append(on_.call())
		print("PAD down the menu: ",seen_)
		if not "New game" in seen_ or not "Settings" in seen_ or not "Quit" in seen_:
			bad_.call("part of the menu is out of reach")
		for n in 12:
			if on_.call()!="New game":
				await push_.call(P.UP)
		await push_.call(P.A)
		run(.4,.05)
		for n in 3:
			await get_tree().process_frame
			run(.05,.05)
		await shot("pad_founder")
		for n in 3:
			await get_tree().process_frame
			run(.05,.05)
		print("PAD founder on ",on_.call()," of ",P.things().size())
		# a page that's made again at every press, and the pointer stays where it was
		for n in 3:
			await push_.call(P.DOWN)
		for n in 3:
			if on_.call()!=">":
				await push_.call(P.RIGHT)
		var pf_=[P.at.r.position,g.hud.pickf.duplicate()]
		await push_.call(P.A)
		run(.3,.05)
		await push_.call(P.A)
		run(.3,.05)
		if on_.call()!=">" or P.at.r.position.distance_to(pf_[0])>12.0 or g.hud.pickf==pf_[1]:
			bad_.call("it loses its place on the founder's page: on '%s'"%on_.call())
		await push_.call(P.B)
		run(.3,.05)
		for n in 12:
			if on_.call()!="Settings":
				await push_.call(P.DOWN)
		await push_.call(P.A)
		run(.4,.05)
		for n in 3:
			await push_.call(P.R1)
		run(.4,.05)
		print("PAD settings page ",g.hud.stab," on ",on_.call())
		if g.hud.stab!="pad":
			bad_.call("R1 doesn't go through the settings")
		await shot("pad_chart")
		for n in 9:
			if not (P.alive(P.at) and P.at.n is Slider):
				await push_.call(P.DOWN)
		if P.alive(P.at) and P.at.n is Slider:
			var v0=g.op.v.stick
			await push_.call(P.RIGHT)
			await push_.call(P.RIGHT)
			if g.op.v.stick<=v0:
				bad_.call("a slider can't be moved")
			g.op.put("stick",1.0)
		else:
			bad_.call("a slider can't be reached")
		await push_.call(P.B)
		run(.3,.05)
		# out in the world
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		g.fn.next=9e9
		g.party=9e9
		g.rv.next=9e9
		g.bj.next=9e9
		for z in g.ships.duplicate():
			if z.side!=0:
				g.gone(z)
				z.queue_free()
		run(1.0,.05)
		var c0=g.seat()
		g.focus(c0,60.0)
		run(2.0,.05)
		if P.there!="world" or P.ui:
			bad_.call("it isn't out in the world: %s %s"%[P.there,P.ui])
		await push_.call(P.A)
		print("PAD picks ",g.sel_city.title if g.sel_city!=null else "nothing")
		if g.sel_city!=c0:
			bad_.call("the city under the ring can't be picked")
		run(.5,.05)
		await shot("pad_world")
		await push_.call(P.B)
		await push_.call(P.B)
		if not g.sel.is_empty() or g.hud.panel!="":
			bad_.call("B doesn't let go of it")
		var was=[g.ct_g,g.cy_g,g.cd_g]
		stick_.call(JOY_AXIS_LEFT_X,1.0)
		run(.6,.05)
		stick_.call(JOY_AXIS_LEFT_X,0.0)
		stick_.call(JOY_AXIS_RIGHT_X,1.0)
		run(.6,.05)
		stick_.call(JOY_AXIS_RIGHT_X,0.0)
		stick_.call(JOY_AXIS_TRIGGER_LEFT,1.0)
		run(.8,.05)
		stick_.call(JOY_AXIS_TRIGGER_LEFT,0.0)
		print("PAD moved ",snappedf(g.ct_g.distance_to(was[0]),.1),", turned ",snappedf(g.cy_g-was[1],.01),", out ",int(was[2])," -> ",int(g.cd_g))
		if g.ct_g.distance_to(was[0])<5.0 or absf(g.cy_g-was[1])<.3 or g.cd_g<was[2]*1.3:
			bad_.call("the sticks don't move the view")
		var d0=g.cd_g
		stick_.call(JOY_AXIS_TRIGGER_RIGHT,1.0)
		run(.6,.05)
		stick_.call(JOY_AXIS_TRIGGER_RIGHT,0.0)
		if g.cd_g>=d0:
			bad_.call("the right trigger doesn't go in")
		await push_.call(P.X)
		# a ship, an order, and several at once
		var F_=g.fleet_for("all").filter(func(z): return z.title!="Wayfarer").slice(0,4)
		g.select(null)
		for i in F_.size():
			F_[i].position=Vector3(300+i*8,60,300)
			F_[i].order="idle"
			F_[i].home=F_[i].position
			F_[i].goal=null
		g.follow=null
		g.ct_g=F_[0].position
		g.ct=g.ct_g
		g.cd_g=46.0
		g.cd=46.0
		g.cp_g=.5
		run(.4,.05)
		await push_.call(P.A)
		if not F_[0] in g.sel:
			bad_.call("a ship under the ring can't be picked: %s"%[g.sel.map(func(z): return z.title)])
		g.ct_g+=Vector3(0,0,90)
		run(1.5,.05)
		await push_.call(P.X)
		print("PAD order: ",F_[0].order," goal ",F_[0].goal)
		if F_[0].goal==null:
			bad_.call("X gives no order")
		g.select(null)
		for i in F_.size():
			F_[i].position=Vector3(300+i*8,60,300)
			F_[i].order="idle"
			F_[i].goal=null
		g.ct_g=Vector3(312,60,300)
		g.cd_g=90.0
		run(1.5,.05)
		hold_.call(P.A,true)
		run(1.0,.05)
		await shot("pad_circle")
		hold_.call(P.A,false)
		run(.1,.05)
		print("PAD the circle took ",g.sel.size())
		if g.sel.size()<3:
			bad_.call("holding A doesn't pick several")
		await push_.call(P.B)
		# every page, and everything on it
		var page_=[]
		for n in 14:
			await push_.call(P.R1)
			run(.3,.05)
			await get_tree().process_frame
			if g.hud.panel in page_:
				break
			page_.append(g.hud.panel)
			if not P.ui:
				bad_.call("%s opens with the pointer nowhere"%g.hud.panel)
				continue
			for w in 6:
				if not P.alive(P.at):
					await get_tree().process_frame
			var T_=P.things().filter(func(t): return g.hud.side.is_ancestor_of(t.n))
			var got_=[]
			var todo_=[T_.filter(func(t): return t.n==P.at.n and t.i==P.at.i)[0]] if T_.any(func(t): return t.n==P.at.n and t.i==P.at.i) else []
			while todo_.size()>0:
				var t=todo_.pop_back()
				got_.append(t)
				for d in P.WAY.values():
					var o=Pad.beyond(t,d,T_)
					if o!=null and not o in got_ and not o in todo_:
						todo_.append(o)
			var lost_=T_.filter(func(t): return not t in got_)
			print("PAD page %-10s %d of %d within reach, starts on '%s'"%[g.hud.panel,got_.size(),T_.size(),on_.call()])
			if lost_.size()>0:
				bad_.call("on %s these can't be reached: %s"%[g.hud.panel,lost_.slice(0,4).map(func(t): return [P.words_on(t),t.i,t.r])])
			if g.hud.panel in ["build","paths","fleet"]:
				await shot("pad_"+g.hud.panel)
			if g.hud.panel=="research":
				var tb_=func():
					return P.rows_()[0].filter(func(b): return b.has_meta("tab_on")).map(func(b): return b.text)
				var t0_=tb_.call()
				stick_.call(JOY_AXIS_TRIGGER_RIGHT,1.0)
				run(.1,.05)
				stick_.call(JOY_AXIS_TRIGGER_RIGHT,0.0)
				run(.1,.05)
				await get_tree().process_frame
				print("PAD R2 goes from ",t0_," to ",tb_.call())
				if t0_==tb_.call():
					bad_.call("the triggers don't change tabs")
		print("PAD pages ",page_)
		if page_.size()<8:
			bad_.call("R1 doesn't go through the pages")
		# and it still knows where it was after the page is made again
		g.hud.show_panel("build")
		run(.2,.05)
		await get_tree().process_frame
		P.first()
		for n in 6:
			await push_.call(P.DOWN)
		var w0=on_.call()
		var y0=P.was_[0]
		g.hud.refresh()
		await get_tree().process_frame
		run(.1,.05)
		await get_tree().process_frame
		run(.1,.05)
		if on_.call()!=w0 or P.was_[0].distance_to(y0)>30.0 or not P.shown(P.at):
			bad_.call("it loses its place: %s at %s, then %s at %s"%[w0,y0,on_.call(),P.was_[0]])
		await push_.call(P.B)
		if g.hud.panel!="":
			bad_.call("B leaves the page open")
		# off to the sides
		for q in [[P.UP,"up"],[P.RIGHT,"right"],[P.LEFT,"left"]]:
			await push_.call(q[0])
			await get_tree().create_timer(.6).timeout
			print("PAD from the middle, ",q[1],": ",on_.call()," ",P.at.n.tooltip_text if P.alive(P.at) else "")
			if not P.ui:
				bad_.call("there's nothing "+q[1])
			if q[1]=="right":
				await shot("pad_next")
			if q[1]=="right" and P.at.n!=g.hud.gshow:
				bad_.call("the Next card can't be reached")
			await push_.call(P.B)
		# paused, and the menu
		await push_.call(P.VIEW)
		if g.speed!=0.0:
			bad_.call("it doesn't pause")
		await push_.call(P.VIEW)
		await push_.call(P.MENU)
		run(.4,.05)
		if g.hud.menu_n==null or on_.call()!="Resume":
			bad_.call("the menu starts on "+on_.call())
		await push_.call(P.B)
		if g.hud.menu_n!=null:
			bad_.call("B doesn't leave the menu")
		run(.3,.05)
		# somebody wants an answer
		g.speed=1.0
		g.ev=null
		g.ev={e=g.scaled(People.EVENTS.filter(func(e): return e.id=="a9")[0]),c=g.mine()[0],done=""}
		g.hud.show_event()
		var asked_=Time.get_ticks_msec()
		await get_tree().process_frame
		run(.3,.05)
		if g.ev!=null and g.hud.card_ev.visible:
			for n in 3:
				await get_tree().process_frame
				run(.05,.05)
			print("PAD asked: on ",on_.call())
			await shot("pad_choice")
			await push_.call(P.A)
			if (g.ev==null or g.ev.done!="") and Time.get_ticks_msec()<asked_+600:
				bad_.call("it answered before you could read it")
			await get_tree().create_timer(.8).timeout
			if g.ev!=null and g.ev.done=="":
				await push_.call(P.A)
			run(.2,.05)
			if g.ev!=null and g.ev.done=="":
				bad_.call("it can't be answered")
			g.ev=null
			g.hud.show_event()
			run(.2,.05)
		else:
			print("PAD nobody asked anything")
		# a long way out
		g.select(null)
		g.hud.show_panel("")
		g.jump(2)
		run(6.0,.05)
		if P.there!="far":
			bad_.call("it doesn't know it's far out: "+P.there)
		await push_.call(P.RIGHT)
		await push_.call(P.A)
		print("PAD far out: ",g.sel_site.name if g.sel_site!=null else g.hud.sel_x if g.hud.sel_x!="" else Data.AREAS[g.hud.sel_area].name,", page ",g.hud.panel)
		if g.hud.panel=="":
			bad_.call("nothing out there can be picked")
		await shot("pad_far")
		g.hud.show_panel("")
		g.sel_site=null
		g.jump(1)
		run(5.0,.05)
		# in the pilot's seat
		await push_.call(P.B)
		var w_=g.fleet_for("all").filter(func(z): return z.title=="Wayfarer")[0]
		w_.position=c0.position+Vector3(70,20,70)
		g.select(w_)
		await push_.call(P.Y)
		if g.pilot==null:
			bad_.call("Y doesn't fly her")
		else:
			var t0=g.throttle
			var a0=g.fl.ay
			stick_.call(JOY_AXIS_LEFT_Y,-1.0)
			run(.5,.05)
			stick_.call(JOY_AXIS_LEFT_Y,0.0)
			stick_.call(JOY_AXIS_RIGHT_X,1.0)
			run(.5,.05)
			stick_.call(JOY_AXIS_RIGHT_X,0.0)
			stick_.call(JOY_AXIS_TRIGGER_RIGHT,1.0)
			run(.6,.05)
			var shots_=g.bolts.size()
			await shot("pad_fly")
			stick_.call(JOY_AXIS_TRIGGER_RIGHT,0.0)
			var tank0=g.fl.tank
			hold_.call(P.A,true)
			run(.6,.05)
			hold_.call(P.A,false)
			print("PAD flying: throttle ",snappedf(t0,.01)," -> ",snappedf(g.throttle,.01),", turned ",snappedf(g.fl.ay-a0,.01),", bolts ",shots_,", boost ",int(tank0)," -> ",int(g.fl.tank))
			if g.throttle<=t0 or absf(g.fl.ay-a0)<.2 or shots_==0 or g.fl.tank>=tank0:
				bad_.call("she doesn't fly properly")
			await push_.call(P.B)
			if g.fl.roll_t>1.0:
				bad_.call("B doesn't dodge")
			await push_.call(P.VIEW)
			if g.pilot!=null:
				bad_.call("there's no getting out")
		run(1.0,.05)
		# rooms, the hangar and the camera
		c0.blds=["market","lab","theatre"]
		g.room.open(c0,"market")
		run(1.0,.05)
		var y1=g.room.yaw
		stick_.call(JOY_AXIS_RIGHT_X,1.0)
		run(.5,.05)
		stick_.call(JOY_AXIS_RIGHT_X,0.0)
		await shot("pad_room")
		await push_.call(P.R1)
		print("PAD room turned ",snappedf(g.room.yaw-y1,.01),", next door is ",g.room.kind)
		if g.room.kind=="market":
			bad_.call("R1 doesn't go to the next room")
		await push_.call(P.B)
		if g.room.on:
			bad_.call("B doesn't leave the room")
		run(.5,.05)
		g.bay.open(w_)
		run(1.0,.05)
		await shot("pad_bay")
		var s0=g.bay.ship
		await push_.call(P.R1)
		run(.3,.05)
		if g.bay.ship==s0:
			bad_.call("R1 doesn't go to the next ship")
		await push_.call(P.DOWN)
		if not P.ui:
			bad_.call("the D-pad doesn't reach the parts")
		await push_.call(P.B)
		await push_.call(P.B)
		if g.bay.on:
			bad_.call("B doesn't leave the hangar")
		run(.5,.05)
		g.ph.open()
		run(.5,.05)
		await shot("pad_photo")
		await push_.call(P.B)
		if g.ph.on:
			bad_.call("B doesn't put the camera away")
		# nothing it says is about a key or a mouse while there's a controller in hand
		var said_=Guide.STEPS.map(func(q): return q[1])+["Right click to attack","Right click to go and look","Click for options","Click for more","Click to fit it","R  Go aboard","E  Rocket rack","G  Fly there","Space  Go to the trouble","Fly this ship  F"]
		for C_ in Jobs.CHAIN:
			for j in C_.j:
				said_.append(j[1])
		var key_=RegEx.create_from_string("(?i)\\bclick|\\bmouse\\b|\\bscroll|\\bwheel\\b|[Pp]ress [FGERTQZ]\\b|^[A-Z]  |Space  |  F$")
		for t in said_:
			var w=P.words(t)
			if key_.search(w)!=null and not w.begins_with(P.nm(P.A)+"  ") and not w.begins_with(P.nm(P.X)+"  ") and not w.begins_with(P.nm(P.Y)+"  "):
				bad_.call("it still talks about keys: "+w)
		print("PAD says: ",P.words(Guide.STEPS[3][1])," | ",P.words("Right click to attack")," | ",P.words("E  Rocket rack"))
		# picking up the mouse
		for n in 4:
			var e=InputEventMouseMotion.new()
			e.relative=Vector2(8,3)
			e.position=Vector2(300+n*8,300)
			send.call(e)
		run(.1,.05)
		if P.on:
			bad_.call("the mouse isn't listened to")
		var took_=Time.get_ticks_usec()
		await push_.call(P.B)
		took_=Time.get_ticks_usec()
		for n in 60:
			P.reach(1.0)
		print("PAD finding what's under the ring takes %.2f ms"%((Time.get_ticks_usec()-took_)/60000.0))
		print("DONE")
		g.leave()
		return
	if "maps" in want:
		# maps are made again from their seed when a save is loaded, so the old kinds must never change. HASHES are what they were
		for kind_ in [0,1,2,3,4]:
			var o_=""
			for sd_ in [-1,7,77,4242,900001]:
				Data.make(sd_,kind_)
				o_+=str(hash(str(Data.AREAS)+str(Data.GAL)+str(Data.GATE)+str(Data.REG)))+" "
			print("MAPS kind %d  %s"%[kind_,o_])
		var low=1000000
		for n in 40:
			Data.make(n*7919+13,4+n%2)
			var W_=[]
			for k in 5:
				W_.append(Data.GAL[k].areas.size())
			var R0=Data.REG.filter(func(q): return q.k==0)
			var R1=Data.REG.filter(func(q): return q.k==1)
			var nm_={}
			for a_ in Data.AREAS:
				nm_[a_.name]=nm_.get(a_.name,0)+1
			# every place can be got to from home by lanes and gates
			var seen_={0:1}
			var q_=[0]
			while q_.size()>0:
				var c_=q_.pop_front()
				for i in Data.AREAS.size():
					if not seen_.has(i) and (i in Data.AREAS[c_].to or c_ in Data.AREAS[i].to):
						seen_[i]=1
						q_.append(i)
			var near_=1e9
			for k in 5 if Data.far else 2:
				var L_=Data.GAL[k].areas
				for i in L_:
					for j in L_:
						if i>=j:
							continue
						var d_=Data.off_of(i).distance_to(Data.off_of(j))
						near_=minf(near_,d_)
						if d_<900.0:
							printerr("SCRIPT ERROR: MAPS %s (%d) and %s (%d) are %d apart in galaxy %d of map %d"%[Data.AREAS[i].name,i,Data.AREAS[j].name,j,d_,k,n])
			low=mini(low,int(near_))
			if n<8:
				print("MAPS wide ",W_," captains ",R0.map(func(q): return q.areas.size())," lords ",R1.map(func(q): return q.areas.size())," nearest ",int(near_))
			if W_!=([24,36,42,48,53] if Data.far else [24,36,30,33,37]):
				printerr("SCRIPT ERROR: MAPS sizes ",W_)
			if R0.size()!=4 or R0.any(func(q): return q.areas.size()<3):
				printerr("SCRIPT ERROR: MAPS captains ",R0.map(func(q): return q.areas.size()))
			if R1.size()<3:
				printerr("SCRIPT ERROR: MAPS only %d lords in the second galaxy"%R1.size())
			if seen_.size()!=Data.AREAS.size():
				printerr("SCRIPT ERROR: MAPS somewhere can't be got to: %d of %d"%[seen_.size(),Data.AREAS.size()])
			if nm_.values().max()>1:
				printerr("SCRIPT ERROR: MAPS two places with one name")
		print("MAPS nearest two places in forty maps: ",low)
		# and what the first two look like on the page, and in the sky
		g.hud.menu(false)
		g.new_game({name="Elias Vale",look="elias",mods={},contact="mara"},4242)
		g.gd.step=99
		run(1.0)
		g.ev_t=9e9
		g.party=9e9
		for k in 2:
			var n_=0
			for i in Data.GAL[k].areas:
				g.areas[i].seen=true
				n_+=1
				if n_<Data.GAL[k].areas.size()*(.85 if k==0 else .6):
					g.areas[i].won=true
					if not g.wd.has(i):
						g.wd.open_area(i)
						if g.wd.hub(i)==null:
							g.wd.settle(i,2)
		for k in 2:
			g.hud.gsel=k
			g.hud.sel_area=Data.GAL[k].areas[3]
			g.hud.show_panel("paths")
			run(.4)
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("maps_page_%d"%k)
			g.hud.show_panel("")
			g.wd.look(Data.GAL[k].areas[0])
			g.follow=null
			g.ct_g=Vector3.ZERO
			g.cp_g=.75
			for q in [["near",2600.0],["system",Cosmos.VIEW[2]],["gal",Cosmos.VIEW[3]*.55]]:
				g.cd_g=q[1]
				run(2.0)
				g.cd=g.cd_g
				settle()
				run(.3)
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("maps_%s_%d"%[q[0],k])
		print("DONE")
	if "sums" in want:
		# what a big empire's sums cost, piece by piece: FROM a saved campaign
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		run(1.0)
		var tot_={}
		var cl=func(k,f):
			var u3=Time.get_ticks_usec()
			f.call()
			tot_[k]=tot_.get(k,0.0)+(Time.get_ticks_usec()-u3)/1000.0
		var u4=Time.get_ticks_usec()
		for i in 5:
			g.economy(5.0)
		print("SUMS the whole economy, once: %.1f ms"%((Time.get_ticks_usec()-u4)/5000.0))
		var n_=0
		for a_ in g.wd.W.keys():
			g.wd.enter(a_)
			cl.call("one place, all of it",func(): g.area_econ(.001))
			cl.call("one place's other work",func(): g.area_work(.001))
			g.sort_kin()
			for c in g.mine():
				n_+=1
				cl.call("keep",func(): g.gr.keep(c))
				cl.call("outs",func(): g.ind.outs(c,g.cur))
				cl.call("uses",func(): g.ind.uses(c))
				cl.call("idle",func(): g.ind.idle(c,g.cur))
				cl.call("mult",func(): g.mult(c))
				cl.call("serve",func(): g.ind.serve(c,{},g.tr.store(g.cur),.001))
				cl.call("city_fx",func(): g.gr.city_fx(c))
				cl.call("governor",func(): g.gr.gov_tick(c,.001))
				cl.call("mood",func(): g.eco.mood()+g.fn.mood(g.cur)+g.gr.v("mood")+g.gr.cv(c,"mood"))
				cl.call("one v",func(): g.gr.v("use"))
				cl.call("one cv",func(): g.gr.cv(c,"use"))
				cl.call("nothing",func(): pass)
			g.gr.keep(null)
			g.kin=null
		for q in [["empire",func(): g.empire_econ(.001,{"cr":0.0}.merged(g.rate))],["trade",func(): g.tr.tick(.001,null)],["books",func(): g.fr.settle({})]]:
			cl.call(q[0],q[1])
		for k in tot_:
			print("SUMS %-24s %.1f ms"%[k,tot_[k]])
		print("SUMS cities %d places %d"%[n_,g.wd.W.size()])
		print("DONE")
	if "brawl" in want:
		# the same battle every time, to see what a battle costs: SHIPS a side, for a minute. compare it between versions
		seed(7)
		g.start_war()
		g.hud.menu(false)
		seed(7)
		run(2.0)
		g.ev_t=9e9
		g.fn.next=9e9
		g.rv.next=9e9
		g.bj.next=9e9
		g.party=9e9
		var n_=int(OS.get_environment("SHIPS")) if OS.has_environment("SHIPS") else 60
		var cl_=["corvette","frigate","cruiser","frigate","corvette","flagship"]
		for i in n_:
			for sd_ in 2:
				var s_=g.add_ship(cl_[i%6],sd_,Vector3((i%12)*7.0-40.0,(i/12)*6.0-10.0,60.0 if sd_==0 else 125.0))
				s_.home=s_.position
				s_.maxhp*=8.0
				s_.hp=s_.maxhp
				if sd_==1:
					s_.order="raid"
					s_.guard=g.wd.hub(0)
					s_.goal=g.wd.hub(0).position
					s_.fl=g.T+900.0
		var acc={}
		for w_ in 4:
			var u=Time.get_ticks_usec()
			for i in 150:
				g._process(.1)
			var ms=(Time.get_ticks_usec()-u)/1000.0/150.0
			print("BRAWL %2d s  %.2f ms a step  ships %d"%[(w_+1)*15,ms,g.ships.filter(func(q): return is_instance_valid(q) and q.hp>0).size()])
			if w_==0:
				# what each part of it costs, for everybody at once
				var L=g.ships.filter(func(q): return is_instance_valid(q) and q.hp>0)
				var tm=func(nm,f):
					var u1=Time.get_ticks_usec()
					f.call()
					print("BRAWL   %-26s %.2f ms for %d"%[nm,(Time.get_ticks_usec()-u1)/1000.0,L.size()])
				tm.call("choosing a target",func(): for q in L: g.targets(q))
				tm.call("keeping apart",func():
					for q in L:
						var sp_=Vector3.ZERO
						for o in L:
							if o!=q:
								var d=q.position-o.position
								var m=(q.size()+o.size())*.62+1.0
								if d.length_squared()<m*m:
									sp_+=d)
				tm.call("steering",func(): for q in L: q.steer(.0001))
				tm.call("the look of them",func(): for q in L: q.view(g.cam.global_position))
				tm.call("shots and sparks",func(): g.fx_tick(.0001))
				tm.call("all of it, once",func(): g.area_step(.0001))
				tm.call("cities",func(): for c in g.cities: g.city_fire(c,.0001))
				tm.call("the screen",func(): g.hud._process(.0001))
				tm.call("the screen again",func(): g.hud._process(.0001))
				var P_={}
				var q_=func(k,f):
					var u2=Time.get_ticks_usec()
					f.call()
					P_[k]=P_.get(k,0.0)+(Time.get_ticks_usec()-u2)/1000.0
				for i in 60:
					g.T+=.1
					q_.call("who's where",func(): g.crowd())
					q_.call("everybody's turn",func(): g.area_step(.1))
					q_.call("shots",func(): g.sim_bolts(.1))
					q_.call("sparks",func(): g.fx_tick(.1))
					q_.call("twice a second",func(): g.beat(.1))
					q_.call("elsewhere",func(): g.wd.others(.1))
					q_.call("the sky",func(): g.cosmos.update(34.0,0))
					q_.call("cities",func(): for c in g.cities: c.update_view(g.cam.global_position,.1,0))
					q_.call("ships' looks",func(): for q in g.ships: q.view(g.cam.global_position))
				for k in P_:
					print("BRAWL   of each step, %-18s %.2f ms"%[k,P_[k]/60.0])
				print("BRAWL   shots in the air %d"%g.bolts.size())
			await get_tree().process_frame
		print("DONE")
	if "ledger" in want:
		# an empire's books at one moment: what's made and used, at home and away, what stands idle, and where the money comes from. FROM is the save
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		g.ev=null
		for i in 60:
			g.T+=2.0
			g.economy(2.0)
			g.ind.tick(2.0)
		var K_=["cr","rp","metal","ore","energy","food","water","crystal","circuits","glass","parts","cloth","brandy","instr","engine","hull","ammo"]
		var made_={}
		var used_={}
		var idle_={}
		var kinds_={}
		var src_={}
		var need_={}
		for k in K_:
			made_[k]=[0.0,0.0]
			used_[k]=[0.0,0.0]
			need_[k]=0.0
		for i in g.wd.live()+g.wd.Z.keys():
			g.wd.enter(i)
			g.sort_kin()
			for c in g.mine():
				kinds_[c.kind]=int(kinds_.get(c.kind,0))+1
				var away_=0 if i==0 else 1
				for k in c.need:
					if need_.has(k):
						need_[k]+=c.need[k]
				if c.hp<=0:
					continue
				if g.ind.idle(c,i):
					idle_[c.kind]=int(idle_.get(c.kind,0))+1
					continue
				var m=g.mult(c)
				var am=g.A_().mul
				var o_=g.ind.outs(c,i)
				for k in o_:
					var v=o_[k]*m*c.eff*(1.0+g.bon.get(k,0.0)+g.gr.v("r_"+k)+g.gr.cv(c,"r_"+k))*Data.PAY[g.tier_()]*am.get(k,1.0)*am.get("all",1.0)*g.eco.res_k(k)
					if made_.has(k):
						made_[k][away_]+=v
					if k=="cr":
						src_[c.kind]=src_.get(c.kind,0.0)+v
				var u_=g.ind.uses(c)
				for k in u_:
					if used_.has(k):
						used_[k][away_]+=u_[k]*m*c.eff*max(.4,1.0+g.gr.v("use"))
			g.kin=null
		g.wd.enter(0)
		print("LEDGER hour %.1f  places %d  bubbles %d  galaxies %d  %s"%[g.T/3600.0,g.wd.all().size(),g.total_bubbles(),g.gals_reached(),kinds_])
		print("LEDGER idle for want of room: ",idle_)
		for k in K_:
			var st_=0.0
			var mx_=0.0
			for i in g.wd.live()+g.wd.Z.keys():
				if i!=0:
					st_+=float(g.tr.store(i).get(k,0.0))
					mx_+=g.tr.most(i)*g.ind.size_of(k)
			print("LEDGER %-9s made home %8.1f away %8.1f | used home %8.1f away %8.1f | brought home %7.1f | home rate %+8.1f stock %9.0f of %9.0f | away stock %3.0f%% of what fits | wanted by building sites %.0f"%[k,made_[k][0],made_[k][1],used_[k][0],used_[k][1],g.tr.inn.get(k,0.0),g.rate.get(k,0.0),g.res.get(k,0.0),g.ind.room.get(k,0.0),100.0*st_/maxf(1.0,mx_),need_[k]])
		print("LEDGER credits from bubbles ",src_," planets ",g.rl.flat.get("cr",0.0)," upkeep ",g.eco.upkeep()," tolls ",g.gt.toll()," routes ",g.routes.keys().map(func(k): return g.route_pay(k)))
		var hm=g.mine().filter(func(c): return c.kind=="home")
		hm.sort_custom(func(a_,b_): return a_.level>b_.level)
		print("LEDGER prices: a level for the best home (%d) %s | flagship %s | study %s | bubble %s"%[hm[0].level,g.up_cost(hm[0]),Data.SHIP.flagship.cost,g.gr.scost(Grow.STUDY[0]),g.build_cost("mining")])
		print("DONE")
	if "shelves" in want:
		# how full the shelves at home are in a saved campaign, and what the Lamp Road makes of them. FROM is the save
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		run(3.0,.5)
		for k in 4:
			g.cw.begin(k)
		g.ind.measure()
		for k in 4:
			if not g.cw.P.has(str(k)):
				print("SHELVES road ",k+1," can't start: ",g.cw.why(k))
				continue
			for x in g.cw.P[str(k)].all:
				print("SHELVES road ",k+1," ",x," wants ",g.cw.P[str(k)].all[x]," have ",int(g.res.get(x,0.0))," of ",int(g.ind.room.get(x,0.0))," (",int(100*g.res.get(x,0.0)/maxf(1.0,g.ind.room.get(x,1.0))),"%) making ",snappedf(g.ind.made.get(x,0.0) if g.ind.get("made") is Dictionary else g.rate.get(x,0.0),.1)," a second")
		print("DONE")
	if "depths" in want:
		# how many stops it is from where you arrive in each galaxy to everywhere else in it
		for sd in [3,31,77,1234,9001]:
			Data.make(sd,3)
			for k in 5:
				var h=int(Data.GAL[k].areas[0])
				var D={h:0}
				var q=[h]
				while q.size()>0:
					var c=q.pop_front()
					for o in Gates.beside(c):
						if D.has(o) or Data.gal_of(o)!=k:
							continue
						D[o]=D[c]+1
						q.append(o)
				var ks=D.keys()
				ks.sort_custom(func(x,y): return D[x]>D[y])
				var ex=Data.GAL[k].exit
				print("DEPTHS seed ",sd," galaxy ",k+1," places ",D.size()," of ",Data.GAL[k].areas.size()," deepest ",D[ks[0]]," ",Data.AREAS[ks[0]].name," mean ",snappedf(D.values().reduce(func(a_,b_): return a_+b_,0)/float(D.size()),.1)," way out at ",D.get(int(ex[0]),-1) if ex!=null else "none")
		print("DONE")
	if "lamproad" in want:
		# the road between the galaxies: paid for out of what's to spare, crossed, broken, mended and saved
		var no8=func(w):
			printerr("SCRIPT ERROR: LAMPS ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		var W_=g.cw
		var calm8=func():
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.hs.next=9e9
			for k in g.pe.P:
				g.pe.P[k].st=9e9
		calm8.call()
		print("LAMPS places crossed between ends ",range(2).map(func(k): var r_=g.wd.route(W_.head(k),W_.head(k+1)); return r_.size() if r_!=null else -1))
		print("LAMPS can start ",range(4).map(func(k): return W_.why(k))," next card ",W_.word())
		print("LAMPS route home to ",Data.AREAS[W_.head(1)].name," before: ",g.wd.route(0,W_.head(1)).size()," places")
		W_.begin(0)
		print("LAMPS comes out at ",Data.AREAS[W_.head(1)].name,", ",g.wd.route(0,W_.head(1)).size()," stops from home by the gates")
		if g.wd.route(0,W_.head(1)).size()<4:
			no8.call("it comes out next door")
		print("LAMPS first ring: ",W_.P["0"].all)
		var had=g.res.duplicate()
		var t8=g.T
		while W_.piers(0)<1 and g.T-t8<1500.0:
			for k in g.res:
				g.res[k]=maxf(g.res[k],g.ind.room.get(k,400.0)*.9)
			calm8.call()
			fast(6.0)
			await breathe()
		print("LAMPS first ring took ",int(g.T-t8)," s with full shelves")
		if W_.piers(0)!=1:
			no8.call("the first ring never went up")
		var x8=W_.P["0"].need.keys()[0]
		g.res[x8]=W_.least(x8)*.9
		var b8=float(W_.P["0"].need[x8])
		W_.load_up(0,60.0)
		if g.res[x8]<W_.least(x8)*.4:
			no8.call("it stripped the shelf bare")
		g.hud.gsel=0
		g.hud.sel_area=0
		g.hud.show_panel("paths")
		run(.4)
		run(.2)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("lamps_panel")
		g.hud.show_panel("")
		while W_.piers(0)<6:
			W_.P["0"].need={}
			W_.load_up(0,1.0)
		W_.begin(1)
		while W_.piers(1)<3:
			W_.P["1"].need={}
			W_.load_up(1,1.0)
		run(1.5)
		var o8=g.gr.v("out")
		print("LAMPS gifts ",W_.gifts()," route now ",g.wd.route(0,W_.head(1)))
		if g.wd.route(0,W_.head(1))!=[W_.head(1)]:
			no8.call("the road isn't used")
		g.wd.look(0)
		g.follow=null
		var s8=W_.spot(0)
		g.ct_g=s8*.72
		g.cd_g=290.0
		g.cy_g=atan2(-s8.x,-s8.z)+.55
		g.cp_g=.16
		run(1.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("lamps_home")
		g.ct_g=s8+Vector3(s8.x,0,s8.z).normalized()*70.0
		g.cd_g=150.0
		g.cp_g=.08
		settle()
		g.hud.toasts=[]
		await shot("lamps_close")
		# a warship across it
		var a8=g.add_ship("frigate",0,Vector3(60,20,0))
		g.wd.send([a8],W_.head(1),Vector3(30,10,30))
		t8=g.T
		while a8.ar==0 and g.T-t8<300.0:
			calm8.call()
			run(2.0,.1)
			await breathe()
		run(1.0)
		print("LAMPS across in ",int(g.T-t8)," s, now in ",Data.AREAS[a8.ar].name," order ",a8.order)
		if a8.ar!=W_.head(1):
			no8.call("the ship never got across")
		g.hud.show_panel("")
		g.cd_g=Cosmos.VIEW[3]
		g.follow=null
		g.unlocked=4
		run(4.0)
		g.cd=g.cd_g
		run(.5)
		settle()
		g.hud.toasts=[]
		await shot("lamps_galaxies")
		# brought out somewhere else
		var m8=int(Data.GAL[1].areas[4])
		if m8==W_.head(1):
			m8=int(Data.GAL[1].areas[5])
		var o1=W_.head(1)
		W_.move(m8)
		print("LAMPS moved to ",Data.AREAS[W_.head(1)].name,": piers ",W_.piers(0)," ",W_.piers(1))
		if W_.head(1)!=m8 or W_.piers(0)!=5 or W_.piers(1)!=2:
			no8.call("moving it")
		W_.move(o1)
		while W_.piers(0)<6:
			W_.P["0"].need={}
			W_.load_up(0,1.0)
		while W_.piers(1)<3:
			W_.P["1"].need={}
			W_.load_up(1,1.0)
		g.hud.gsel=1
		g.hud.sel_area=m8
		g.hud.show_panel("paths")
		run(.4)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("lamps_map")
		g.hud.show_panel("")
		# one end lost
		var e8=W_.head(1)
		g.fn.fall(e8)
		run(1.5)
		print("LAMPS after losing an end: piers ",W_.piers(0)," ",W_.piers(1)," open ",W_.open_(0)," route ",g.wd.route(0,e8).size())
		if W_.piers(0)!=5 or W_.piers(1)!=2 or W_.open_(0):
			no8.call("losing an end changed nothing")
		g.save()
		g.load_game()
		run(1.5)
		print("LAMPS after a save ",W_.piers(0)," ",W_.piers(1)," need ",g.cw.P["1"].need.size()," goods")
		if g.cw.piers(0)!=5 or g.cw.piers(1)!=2:
			no8.call("the save lost it")
		print("MEMORY %d MB, objects %d"%[Performance.get_monitor(Performance.MEMORY_STATIC)/1048576,Performance.get_monitor(Performance.OBJECT_COUNT)])
		print("DONE")
	if "night" in want:
		# the Long Night from end to end: it starts, a tide is met, a tide isn't, lanterns go up, and the middle of it is beaten
		var no9=func(w):
			printerr("SCRIPT ERROR: NIGHT ",w)
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		g.won=true
		g.eco.ending="free"
		g.rv.over="fallen"
		var N=g.nt
		var A9=g.ad
		var calm9=func():
			g.ev=null
			g.ev_t=9e9
			g.fn.next=9e9
			g.bj.next=9e9
			g.party=9e9
			for k in g.pe.P:
				g.pe.P[k].st=9e9
		run(3.0)
		if N.on:
			no9.call("it began with three galaxies known")
		N.start()
		run(1.5)
		print("NIGHT dark ",N.D.keys().map(func(i): return [Data.AREAS[int(i)].name,int(g.fn.garrison(int(i)))]),"  ",N.line())
		if N.D.size()!=3:
			no9.call("three places should have gone dark")
		var d9=int(N.D.keys()[0])
		var k9=Data.gal_of(d9)
		var pn_=(g.ships if d9==g.cur else g.wd.W[d9].ships).filter(func(s): return is_instance_valid(s) and s.has_meta("gar") and s.get_meta("paint","")==Night.PAINT).size()
		print("NIGHT in their colours: ",pn_)
		if pn_==0:
			no9.call("they look like everybody else")
		# a tide
		calm9.call()
		N.come()
		print("NIGHT tide ",g.hs.H.map(func(h): return [h.nm,int(h.v),Data.AREAS[int(h.to)].name,int(h.t)]))
		if g.hs.H.is_empty():
			no9.call("no tide came")
		g.hud.gsel=k9
		g.hud.sel_area=d9
		g.hud.show_panel("paths")
		run(.4)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("night_map")
		g.hud.show_panel("")
		var h9=g.hs.H[0]
		for h in g.hs.H.slice(1):
			g.hs.H.erase(h)
		h9.v=24000.0
		h9.t=520.0
		# somewhere the fleet can get to without fighting through the dark first
		var way9=func(i):
			var r=g.wd.route(g.ad.where(1),i)
			return r!=null and not r.any(func(j): return N.holds(j))
		if not way9.call(int(h9.to)):
			for k_ in N.gals():
				for i in g.hs.targets(k_):
					if way9.call(i) and not way9.call(int(h9.to)):
						h9.to=i
						h9.k=k_
		print("NIGHT they'll meet it at ",Data.AREAS[int(h9.to)].name)
		A9.order(1,"hunt",h9.id)
		var t9=g.T
		N.tide=9e9
		var sh9=false
		while g.hs.H.size()>0 and g.T-t9<900.0:
			var u9=Time.get_ticks_usec()
			calm9.call()
			fast(6.0)
			await breathe()
			if int(g.T-t9)%60<6:
				print("NIGHT %4d s  %.0f ms a step  there %s  host %s  ships there %d  everywhere %d  todo %d"%[g.T-t9,(Time.get_ticks_usec()-u9)/12000.0,h9.here,int(h9.v),(g.ships if int(h9.to)==g.cur else g.wd.W[int(h9.to)].ships if g.wd.W.has(int(h9.to)) else []).size(),g.all_ships().size(),g.todo.size()])
			if h9.here and not sh9:
				sh9=true
				run(10.0,.25)
				g.wd.look(int(h9.to))
				g.follow=null
				g.ct_g=Vector3(-20,6,20)
				g.cd_g=150.0
				g.cp_g=.42
				run(1.0)
				settle()
				g.hud.toasts=[]
				g.hud.bigt.l=0.0
				await shot("night_fight")
				g.wd.look(0)
		print("NIGHT tide met: ours still ",g.areas[int(h9.to)].won," after ",int(g.T-t9)," s")
		if not g.areas[int(h9.to)].won:
			no9.call("the fleet didn't hold it")
		A9.order(1,"home",0)
		N.come()
		var h8=g.hs.H[0]
		for h in g.hs.H.slice(1):
			g.hs.H.erase(h)
		h8.t=1.0
		h8.v*=4.0
		for k_ in N.gals():
			# somewhere with none of ours in it
			var free8=g.hs.targets(k_).filter(func(i): return i!=0 and not (g.wd.W.has(i) and g.wr.there(i)))
			if free8.size()>0:
				h8.to=int(free8[0])
				h8.k=k_
		var n9=N.D.size()
		run(6.0,.5)
		print("NIGHT nobody met it: ",Data.AREAS[int(h8.to)].name," dark ",N.holds(int(h8.to))," places dark ",n9,"->",N.D.size()," cities out of ",Data.AREAS[int(h8.to)].name)
		if N.D.size()!=n9+1:
			no9.call("a tide nobody met changed nothing")
		# lanterns
		N.tide=9e9
		print("NIGHT next card ",N.word())
		for k in [0,k9]+N.gals():
			N.begin(k)
		if N.L.size()!=Night.CREWS:
			no9.call("there should be two lanterns going up, and there are %d"%N.L.size())
		print("NIGHT first stage: ",N.L["0"].all)
		var m9=float(N.L["0"].need.metal)
		g.res.metal=50000.0
		run(8.0,.1)
		if float(N.L["0"].need.get("metal",0.0))>=m9:
			no9.call("the lantern isn't being built: %.1f of %.1f, metal %.0f, on %s, stands at %d won %s, speed %.1f, event %s, crews %d, t %.2f"%[N.L["0"].need.metal,m9,g.res.metal,N.on,N.L["0"].at,g.areas[int(N.L["0"].at)].won,g.speed,g.ev!=null,g.cw.crews(),N.t])
		var g9=N.dark(k9).reduce(func(a_,i): return a_+g.fn.garrison(i),0.0)
		for j in 2:
			N.L[str(k9)].need={}
			N.load_up(k9)
		run(4.0)
		g.wd.look(int(N.L[str(k9)].at))
		g.follow=null
		g.ct_g=Vector3(0,90,0)
		g.cd_g=250.0
		g.cp_g=.2
		run(1.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("night_building")
		for j in 2:
			N.L[str(k9)].need={}
			N.load_up(k9)
		N.L["0"].n=1
		run(4.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("night_lantern")
		var g8=N.dark(k9).reduce(func(a_,i): return a_+g.fn.garrison(i),0.0)
		print("NIGHT lantern lit in ",Data.GAL[k9].name,": ",N.lit(k9)," what holds its dark places ",int(g9),"->",int(g8))
		if not N.lit(k9) or g8>g9*.75:
			no9.call("the light does nothing")
		var an9=g.hs.H.filter(func(h): return h.nm=="The Answer")
		print("NIGHT the answer: ",an9.map(func(h): return [int(h.v),Data.AREAS[int(h.to)].name,int(h.t)])," against ",int(g.hud.strength(g.wd.fleet())))
		if an9.size()!=1 or int(an9[0].to)!=int(N.L["0"].at):
			no9.call("nothing went for the next lantern")
		g.hs.H=[]
		for j in 12:
			N.come()
			if g.hs.H.any(func(h): return h.k==k9):
				no9.call("a tide came into a galaxy with a lantern")
				break
			if g.hs.H.any(func(h): return N.L.values().any(func(q): return int(q.at)==int(h.to))):
				no9.call("a tide went straight for a lantern")
				break
			g.hs.H=[]
		N.tide=9e9
		g.hud.show_panel("")
		g.wd.look(0)
		g.cd_g=Cosmos.VIEW[3]
		g.cp_g=.8
		g.follow=null
		g.unlocked=4
		run(4.0)
		g.cd=g.cd_g
		run(.5)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("night_galaxies")
		g.cd_g=170.0
		run(2.0)
		g.cd=g.cd_g
		g.save()
		g.load_game()
		run(1.5)
		print("NIGHT after a save: on ",N.on," dark ",N.D.size()," lanterns ",N.L.keys().map(func(k): return int(N.L[k].n))," tides ",N.tides)
		if not N.on or not N.lit(k9) or N.D.is_empty():
			no9.call("the save lost it")
		# the middle
		for k in N.gals():
			N.begin(k)
			while not N.lit(k):
				N.L[str(k)].need={}
				N.load_up(k)
			g.hs.H=[]
		N.hw=1.0
		run(3.0)
		print("NIGHT the middle: ",N.heart," ",Data.AREAS[maxi(0,N.heart)].name," strength ",int(g.fn.garrison(maxi(0,N.heart)))," next ",g.gd.next()[0])
		if N.heart<0:
			no9.call("it has no middle")
		var H9=N.heart
		g.wd.enter(H9)
		for s in g.ships:
			if is_instance_valid(s) and s.has_meta("gar"):
				s.hp=minf(s.hp,60.0)
				s.sh=0.0
		g.wd.store()
		g.wd.enter(g.view)
		A9.order(1,"take",H9)
		t9=g.T
		while not N.done and g.T-t9<1200.0:
			calm9.call()
			fast(6.0)
			await breathe()
		print("NIGHT morning ",N.done," after ",int(g.T-t9)," s, dark left ",N.D.size()," gifts ",N.gifts()," places still out ",range(g.areas.size()).filter(func(i): return g.areas[i].get("fallen",false)).size())
		if not N.done or g.gr.v("cap")<20.0:
			no9.call("morning never came")
		await shot("night_morning")
		print("MEMORY %d MB, objects %d"%[Performance.get_monitor(Performance.MEMORY_STATIC)/1048576,Performance.get_monitor(Performance.OBJECT_COUNT)])
		print("DONE")
	if "leaks" in want:
		# twenty minutes of one battle after another, with pictures let through, counting what's left behind
		g.start_war()
		g.hud.menu(false)
		run(2.0)
		g.ad.order(1,"guard",0)
		var pf=func(m):
			return Performance.get_monitor(m)
		for k in 12:
			g.ev=null
			g.ev_t=9e9
			g.fn.next=9e9
			g.rv.next=9e9
			g.bj.next=9e9
			g.party=9e9
			g.wd.enter(0)
			var L_=[]
			for cl in g.fn.muster(26000.0):
				var s_=g.add_ship(cl,1,Vector3(randf_range(-60,60),randf_range(-10,30),randf_range(60,120)))
				s_.order="raid"
				s_.guard=g.wd.hub(0)
				s_.goal=Vector3.ZERO
				s_.fl=g.T+80.0
				L_.append(s_)
			for j in 25:
				run(4.0,.2)
				await breathe()
			for s_ in L_:
				if is_instance_valid(s_):
					g.gone(s_)
					s_.queue_free()
			run(1.0)
			for j in 3:
				await breathe()
			print("LEAKS battle %2d  memory %d MB  objects %d  nodes %d  orphans %d  resources %d  ships %d  wrecks %d"%[k+1,pf.call(Performance.MEMORY_STATIC)/1048576,pf.call(Performance.OBJECT_COUNT),pf.call(Performance.OBJECT_NODE_COUNT),pf.call(Performance.OBJECT_ORPHAN_NODE_COUNT),pf.call(Performance.OBJECT_RESOURCE_COUNT),g.ships.size(),g.wrecks.size() if "wrecks" in g else -1])
		print("DONE")
	if "warlook" in want:
		# what a late galaxy looks like on the screens: FROM a saved campaign
		DirAccess.copy_absolute(OS.get_environment("FROM"),ProjectSettings.globalize_path(g.SAVE))
		g.hud.menu(false)
		g.load_game()
		run(3.0)
		for k in [2,1]:
			g.hud.gsel=k
			g.hud.sel_area=Data.GAL[k].areas[0]
			g.hud.show_panel("paths")
			run(.3)
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("wl_panel_%d"%k)
		g.gd.step=99
		for i in g.wd.W:
			for c in g.wd.W[i].cities:
				c.hp=c.maxhp
		print("LOOK places ",g.wd.all().size()," awake ",g.wd.W.size()," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," video MB ",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1e6))
		g.hud.show_panel("")
		for q in [["home_city",0,150.0,.35],["home_net",0,520.0,.5],["home_wide",0,1300.0,.7],["home_far",0,3400.0,.8],["sys",0,g.view_d(2),.6],["gals",0,g.view_d(3),.7],["out_net",int(Data.GAL[1].areas[0]),420.0,.5]]:
			g.wd.look(q[1])
			g.follow=null
			g.ct_g=g.seat().position if g.seat()!=null else Vector3.ZERO
			g.cd_g=q[2]
			g.cp_g=q[3]
			run(3.0)
			settle()
			g.hud.toasts=[]
			g.hud.bigt.l=0.0
			await shot("wl_"+q[0])
		print("DONE")
	if "war" in want:
		# the enemy as a working power: maps first, then what taking each kind of place does
		var bad_=[]
		var no3=func(w):
			printerr("SCRIPT ERROR: WAR ",w)
		var sz=[]
		for sd in 60:
			Data.make(sd*131+7,3)
			var seen_={}
			for r in Data.REG.size():
				var R=Data.REG[r]
				sz.append(R.areas.size())
				if Data.AREAS[R.keep].use!="keep" or R.areas.filter(func(i): return Data.AREAS[i].use=="keep" if Data.AREAS[i].has("use") else false).size()!=1:
					bad_.append("%d region %d has no one keep"%[sd,r])
				if not R.areas.any(func(i): return Data.AREAS[i].get("use","")=="yard") and R.areas.size()>3 and R.k>0:
					bad_.append("%d region %d has no yard"%[sd,r])
				# every place in it can be reached from its stronghold without passing a guardian
				var q=[R.m]
				var n=0
				while n<q.size():
					for o in Data.lanes(q[n]):
						if not o in q:
							q.append(o)
					n+=1
				for i in R.areas:
					if not i in q:
						bad_.append("%d %d can't be reached"%[sd,i])
					if seen_.has(i):
						bad_.append("%d %d is in two regions"%[sd,i])
					seen_[i]=1
			if Data.REG[0].k!=0:
				bad_.append("%d nothing to learn on"%sd)
			for k in range(1,5):
				for i in Data.GAL[k].areas:
					if i>=14 and not seen_.has(i) and not Data.AREAS[i].has("pw"):
						bad_.append("%d %d has no region"%[sd,i])
			var nm={}
			for i in Data.AREAS.size():
				nm[Data.AREAS[i].name]=int(nm.get(Data.AREAS[i].name,0))+1
			for q in nm:
				if nm[q]>1:
					bad_.append("%d two places called %s"%[sd,q])
			var cl=0
			for k in 5:
				for i in Data.GAL[k].areas:
					for j in Data.GAL[k].areas:
						if i<j and Vector2(Data.off_of(i).x-Data.off_of(j).x,Data.off_of(i).z-Data.off_of(j).z).length()<900.0:
							cl+=1
			if cl>2:
				bad_.append("%d %d pairs too close"%[sd,cl])
		print("WAR 60 maps, places ",Data.AREAS.size()," regions ",Data.REG.size()," sizes from ",sz.min()," to ",sz.max()," usual ",(func(): sz.sort(); return sz[sz.size()/2]).call()," faults ",bad_.size()," ",bad_.slice(0,8))
		if bad_.size()>0:
			no3.call("maps")
		g.hud.menu(false)
		# a map whose first region past home has one of everything
		var sd_=77
		while true:
			Data.make(sd_,3)
			var ok_=Data.REG.filter(func(R): return R.m==int(Data.GAL[1].areas[0]))
			if ok_.size()>0 and ["yard","works","store","watch"].all(func(u): return ok_[0].areas.any(func(i): return Data.AREAS[i].get("use","")==u and i!=ok_[0].keep)) and ok_[0].areas.size()>=7:
				break
			sd_+=1
		g.new_game({name="Elias Vale",look="elias",mods={}},sd_)
		run(1.0)
		for i in Data.GAL[0].areas:
			g.areas[i].won=true
		for i in Data.GAL[0].areas:
			if not g.wd.has(i):
				g.wd.open_area(i)
		var W_=g.wr
		W_.way_="hoard"
		var m1=int(Data.GAL[1].areas[0])
		var r=range(Data.REG.size()).filter(func(q): return Data.REG[q].m==m1)[0]
		var R=Data.REG[r]
		g.wd.open_area(m1)
		g.wd.settle(m1)
		for i in R.areas:
			if not g.wd.has(i):
				g.wd.open_area(i)
		run(3.0,.25)
		var K=int(R.keep)
		print("WAR region of ",W_.lord(r)," at ",Data.AREAS[m1].name,": ",R.areas.map(func(i): return "%s %s %d"%[Data.AREAS[i].name,W_.use(i),g.fn.garrison(i)]))
		var gt_=func(u):
			return R.areas.filter(func(i): return W_.use(i)==u and W_.stands(i))
		var clear_=func(i):
			var o=g.cur
			g.wd.enter(i)
			for s in g.ships.duplicate():
				if s.has_meta("gar"):
					g.gone(s)
					s.queue_free()
			g.wd.sums(i)
			g.wd.store()
			g.wd.enter(o)
			g.areas[i].won=true
			g.wd.settle(i)
			run(6.0,.25)
		var kid=Data.AREAS[m1].to.filter(func(q): return not g.fn.wild(q) and Data.gal_of(q)==1)
		if kid.size()>0:
			print("WAR the inner gate before: ready ",g.exit_ready(m1,kid[0])," '",W_.why_gate(m1,kid[0]),"'")
			if g.exit_ready(m1,kid[0]):
				no3.call("the guardian didn't wait")
		# every lord's way of going about it
		var pl_=R.areas.filter(func(i): return i!=K and W_.use(i)!="watch")[0]
		var wm={}
		for q in War.WAY:
			W_.way_=q
			wm[q]=[snappedf(W_.mult(pl_),.01),snappedf(W_.mult(K),.01),W_.sends(m1) if W_.reg(m1)>=0 else W_.sends(pl_),snappedf(W_.push(pl_),.01),W_.listens(pl_)]
		print("WAR ways (a garrison, the keep, attacks, how hard, hears): ",wm)
		if wm.wall[2] or wm.bold[3]<=wm.wall[3] or wm.proud[1]<=wm.hoard[1] or not wm.web[4] or wm.hoard[4]:
			no3.call("the lords are all alike")
		W_.way_="hoard"
		# a works: everybody else is weaker, asleep or awake
		var plain_=R.areas.filter(func(i): return W_.use(i)=="" or W_.use(i)=="watch")[0]
		for i in g.wd.W.keys():
			if i!=g.cur and i!=0:
				g.wd.doze(i)
		var b0=g.fn.garrison(plain_)
		var k0=g.fn.garrison(K)
		var asleep=g.wd.Z.has(plain_)
		clear_.call(gt_.call("works")[0])
		print("WAR a works taken: ",Data.AREAS[plain_].name," asleep ",asleep," ",int(b0)," -> ",int(g.fn.garrison(plain_)),", the keep ",int(k0)," -> ",int(g.fn.garrison(K)))
		if g.fn.garrison(plain_)>=b0*.98 or g.fn.garrison(K)>=k0*.95:
			no3.call("taking the works changed nothing")
		g.wd.enter(plain_)
		g.wd.sums(plain_)
		var aw=g.fn.garrison(plain_)
		g.wd.enter(0)
		print("WAR the same place once awake: ",int(aw))
		# strengthened and weakened again from somewhere else entirely, it ends where it began
		g.wd.enter(plain_)
		var q0=g.wr.gars(plain_).reduce(func(x,s): return x+s.hp+s.sh,0.0)
		g.wd.enter(0)
		for n in 3:
			W_.stiffen(plain_,1.25)
			W_.stiffen(plain_,.8)
		g.wd.enter(plain_)
		var q1=g.wr.gars(plain_).reduce(func(x,s): return x+s.hp+s.sh,0.0)
		g.wd.enter(0)
		if absf(q1/q0-1.0)>.02:
			no3.call("a garrison went from %d to %d by itself"%[q0,q1])
		if aw>b0*.98:
			no3.call("a sleeping garrison forgot it")
		# hurt, it mends, and lost ships are replaced
		g.wd.enter(plain_)
		var L=g.wr.gars(plain_)
		for n in L.size():
			if n%2==0:
				g.gone(L[n])
				L[n].queue_free()
		g.wd.store()
		g.wd.enter(0)
		run(1.0,.25)
		var h0=g.fn.garrison(plain_)
		var tw=g.T+420.0
		while g.T<tw:
			run(20.0,.25)
		g.wd.enter(plain_)
		g.wd.enter(0)
		run(5.0,.25)
		var h1=g.fn.garrison(plain_)
		print("WAR hurt to ",int(h0),", four minutes on ",int(h1)," of ",int(g.areas[plain_].gf))
		if h1<=h0*1.02:
			no3.call("nobody mended")
		# yards: attacks only while there's one
		for i in gt_.call("yard"):
			clear_.call(i)
		var won_=R.areas.filter(func(i): return g.areas[i].won)[0]
		print("WAR yards gone: can anybody still attack ",Data.AREAS[won_].name,"? ",W_.sends(won_)," berths from yards ",W_.got("yard")*2)
		if W_.sends(won_):
			no3.call("attacks without a yard")
		var s0=g.fn.garrison(K)
		for i in gt_.call("store"):
			clear_.call(i)
		print("WAR stores gone: the keep ",int(s0)," -> ",int(g.fn.garrison(K))," room at home x",1.0+.05*W_.got("store"))
		# the watch post calls for help
		var wp=gt_.call("watch")
		if wp.size()>0:
			var tg=g.fn.near(wp[0]).filter(func(i): return W_.stands(i) and g.fn.camped(i) and i!=K)
			if tg.size()>0:
				g.wd.enter(tg[0])
				var me=g.add_ship("frigate",0,Vector3(0,4,190))
				var v0=g.fn.garrison(tg[0])
				for s in g.wr.gars(tg[0]):
					s.hp*=.9
				g.wd.store()
				g.wd.enter(0)
				W_.t=0.0
				W_.tick(2.0)
				print("WAR the watch at ",Data.AREAS[wp[0]].name," sees an attack on ",Data.AREAS[tg[0]].name,": ",int(v0*.9)," -> ",int(g.fn.garrison(tg[0])))
				if not W_.called.has(wp[0]):
					no3.call("no help came")
				g.wd.enter(tg[0])
				g.gone(me)
				me.queue_free()
				g.wd.store()
				g.wd.enter(0)
		# pictures before the keep goes
		g.hud.gsel=1
		g.hud.sel_area=K
		g.hud.show_panel("paths")
		run(.3)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("war_map")
		g.hud.side.get_child(0).get_node("S").scroll_vertical=520
		run(.1)
		g.hud.toasts=[]
		await shot("war_who")
		g.hud.show_panel("")
		g.wd.look(K)
		g.follow=null
		g.ct_g=Vector3(0,4,0)
		g.cd_g=130.0
		g.cp_g=.35
		run(2.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("war_keep")
		g.wd.look(0)
		var rest_=R.areas.filter(func(i): return W_.stands(i) and i!=K)
		# one who runs, tried on a region nobody has touched, and then put back
		var r2=range(Data.REG.size()).filter(func(q): return q!=r and Data.REG[q].k==1)
		if r2.size()>0:
			var R2=Data.REG[r2[0]]
			var J2=R2.areas.filter(func(i): return W_.use(i)!="" and i!=int(R2.keep))
			var keep_=J2.map(func(i): return g.areas[i].duplicate())
			W_.way_="craven"
			W_.bolt()
			var early=W_.broken(r2[0])
			for i in J2:
				g.areas[i].gar=0.0
			W_.bolt()
			print("WAR the one who runs: before ",early," after ",W_.broken(r2[0]))
			if early or not W_.broken(r2[0]):
				no3.call("the coward stayed")
			for n in J2.size():
				g.areas[J2[n]]=keep_[n]
			W_.way_="hoard"
		var c0=g.res.cr
		clear_.call(K)
		print("WAR the keep falls: broken ",W_.broken(r)," credits +",int(g.res.cr-c0)," still holding out ",rest_.map(func(i): return [Data.AREAS[i].name,int(g.fn.garrison(i))]))
		if not W_.broken(r):
			no3.call("the lord didn't fall")
		if kid.size()>0:
			g.wd.enter(m1)
			var others=W_.keeps(m1,kid[0])
			for q in others:
				W_.fell(q)
			g.wd.enter(m1)
			print("WAR the inner gate after: ready ",g.exit_ready(m1,kid[0])," guardian ",g.gt.for_gate(kid[0])!=null)
			if not g.exit_ready(m1,kid[0]) or g.gt.for_gate(kid[0])==null:
				no3.call("the guardian never woke")
			g.wd.enter(0)
		# the last ones give up to a big enough fleet
		for n in 14:
			g.add_ship("flagship",0,Vector3(20+n*6,8,40))
		var g0=rest_.filter(func(i): return W_.stands(i)).size()
		for n in 6:
			g.T+=250.0
			W_.t60=0.0
			W_.t=0.0
			W_.tick(2.0)
			run(.5,.25)
		var g1=rest_.filter(func(i): return W_.stands(i)).size()
		print("WAR holding out ",g0," -> ",g1)
		if g0>0 and g1>=g0:
			no3.call("nobody gave up")
		# studies
		g.res.rp=1e6
		var hp0=g.ships.filter(func(s): return s.cls=="flagship" and s.side==0)[0].maxhp
		for n in 4:
			g.gr.work_on("plate")
		var hp1=g.ships.filter(func(s): return s.cls=="flagship" and s.side==0)[0].maxhp
		print("WAR plate studied 4 times: hull ",int(hp0)," -> ",int(hp1)," next costs ",g.gr.scost(Grow.STUDY[0]))
		if hp1<=hp0:
			no3.call("study did nothing")
		g.res.cr=400000.0
		var rp0=g.res.rp
		g.gr.endow()
		print("WAR endowed: credits 400000 -> ",int(g.res.cr)," research +",int(g.res.rp-rp0))
		if g.res.cr!=300000.0 or g.res.rp<=rp0:
			no3.call("the endowment went astray")
		g.hud.rtab_="studies"
		g.hud.show_panel("research")
		run(.3)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("war_studies")
		g.hud.show_panel("")
		g.cd_g=g.view_d(1) if g.has_method("view_d") else 9000.0
		g.wd.look(m1)
		run(3.0)
		settle()
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("war_far")
		# and it all comes back from a save
		var was=[W_.downs.keys(),W_.took.size(),W_.cnt.duplicate(),g.gr.study.duplicate(),Data.AREAS.size(),R.areas.map(func(i): return int(g.fn.garrison(i)))]
		g.save()
		g.load_game()
		run(1.0)
		var now_=[g.wr.downs.keys(),g.wr.took.size(),g.wr.cnt.duplicate(),g.gr.study.duplicate(),Data.AREAS.size(),R.areas.map(func(i): return int(g.fn.garrison(i)))]
		print("WAR saved ",was,"\nWAR loaded ",now_)
		if str(was.slice(0,5))!=str(now_.slice(0,5)):
			no3.call("the save lost something")
		# games on older maps know nothing of any of it
		Data.make(77,2)
		print("WAR older maps: places ",Data.AREAS.size()," regions ",Data.REG.size()," war ",Data.war)
		if Data.AREAS.size()!=68 or Data.war:
			no3.call("older maps changed")
		Data.make(sd_,3)
		print("DONE")
	if "throne" in want:
		# the Throne sleeps until the rest of the last galaxy is yours, then wakes, can be beaten, and the game can be won
		var no2=func(w):
			printerr("SCRIPT ERROR: THRONE ",w)
		g.hud.menu(false)
		for kind_ in [3,2,1]:
			g.new_game({name="Elias Vale",look="elias",mods={}},4242)
			if kind_<3:
				# the same game on a map from 8.5, which has places behind the Throne
				Data.make(4242,kind_)
				g.cosmos.galaxies()
				g.save()
				var js=JSON.parse_string(FileAccess.get_file_as_string(g.SAVE))
				js.big=true if kind_==1 else 2
				var fw=FileAccess.open(g.SAVE,FileAccess.WRITE)
				fw.store_string(JSON.stringify(js))
				fw.close()
				g.load_game()
			run(1.0)
			await throne_(kind_,no2)
		print("DONE")
	if "levels" in want:
		# city levels past six, and the last step of research
		g.hud.menu(false)
		g.late_game()
		run(1)
		var c=g.mine().filter(func(x): return x.kind=="garden")[0]
		print("LEVELS top now ",g.level_max()," galaxies reached ",g.gals_reached())
		for k in 5:
			g.areas[Data.GAL[k].areas[0]].seen=true
			g.areas[Data.GAL[k].areas[0]].won=true
		print("LEVELS top at five galaxies ",g.level_max())
		for k in g.res:
			g.res[k]=9e6
		c.dist=[0,0,0]
		c.level=5
		g.level_max()
		for k in 5:
			if g.gr.dist_open(c):
				if c.level==8:
					print("LEVELS masteries ",Grow.DIST[c.kind][3].map(func(x): return x[0]+": "+g.gr.fx_text(x[2])))
					g.hud.show_panel("city")
					g.select(c)
					g.hud.refresh()
					await shot("levels_mastery")
				var b4=g.gr.v("mood")
				g.gr.grow(c,0)
				if c.level==8:
					print("LEVELS mastery felt everywhere: mood ",b4," -> ",g.gr.v("mood"))
			if c.level>=6:
				print("LEVELS cost of level ",c.level+1," ",g.up_cost(c))
			g.upgrade(c)
			for q in g.res:
				g.res[q]=9e6
		g.gr.changed()
		print("LEVELS finest of its kind: gardens ",g.gr.v("out_garden"))
		print("LEVELS reached ",c.level," output x",snappedf(g.mult(c),.01)," shell ",int(c.maxhp))
		for B in Grow.BRANCH:
			for t in Grow.TREE:
				if t[0].begins_with(B[0]):
					g.gr.learn(t[0],0)
		print("LEVELS research picked ",g.gr.pick.size()," of ",Grow.TREE.size())
		run(1)
		g.hud.show_panel("")
		g.focus(c,c.radius()*3.6)
		g.cp_g=.3
		settle()
		run(.5)
		g.hud.toasts=[]
		g.hud.bigt.l=0.0
		await shot("levels")
		print("DONE")
	if "sleep" in want:
		# places that sleep: what they earn, what they remember, what wakes them, and what it saves
		g.hud.menu(false)
		g.late_game()
		var W=g.wd
		g.ev_t=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		g.rv.next=9e9
		g.bj.next=9e9
		g.op.v.keep_t=30.0
		var ms=func():
			var t0=Time.get_ticks_usec()
			run(20.0)
			return (Time.get_ticks_usec()-t0)/200000.0
		var tally=func():
			return {bubbles=W.bubbles().size(),levels=W.bubbles().map(func(c): return c.level).reduce(func(a,x): return a+x,0),ships=W.fleet().filter(func(x): return x.duty.is_empty() and x.drone==null).size(),names=W.fleet().filter(func(x): return x.nm!="").map(func(x): return x.nm)}
		var calm=func():
			for i in W.W:
				W.W[i].party=9e9
				W.W[i].nest_t=9e9
			g.party=9e9
			g.nest_t=9e9
		run(5.0)
		calm.call()
		var far=W.W.keys().filter(func(i): return i!=0 and W.hub(i)!=null)
		print("SLEEP places ",W.W.keys()," with cities ",far)
		if far.size()>0:
			W.look(far[0])
			for k in 3:
				var fs=g.add_ship("corvette",0,Vector3(20+k*6,4,30))
				fs.nm="Sleeper %d"%k
				fs.xp=50.0+k
		run(5.0)
		W.look(0)
		run(20.0)
		calm.call()
		await get_tree().process_frame
		var n0=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		var m0=ms.call()
		var t0=tally.call()
		var r0=g.rate.duplicate()
		for k in g.tr.inn:
			r0[k]=r0.get(k,0.0)-g.tr.inn[k]
		print("SLEEP awake ",W.W.size()," nodes ",n0," ms ",snappedf(m0,.01)," ",t0)
		g.op.v.keep_n=0.0
		g.op.v.keep_t=.5
		for k in 40:
			run(3.0)
			calm.call()
		await get_tree().process_frame
		var n1=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		var m1=ms.call()
		var t1=tally.call()
		print("SLEEP asleep ",W.Z.keys()," awake ",W.W.keys()," nodes ",n1," ms ",snappedf(m1,.01)," same tally ",t1.bubbles==t0.bubbles and t1.levels==t0.levels," ships ",t0.ships,"->",t1.ships)
		var dr=[]
		for k in ["cr","food","metal","ore","energy"]:
			dr.append("%s %.2f->%.2f (+%.2f carried home)"%[k,r0[k],g.rate[k]-g.tr.inn.get(k,0.0),g.tr.inn.get(k,0.0)])
		print("SLEEP income ",dr)
		g.save()
		var tt=Time.get_ticks_msec()
		g.load_game()
		print("SLEEP reloaded in ",Time.get_ticks_msec()-tt," ms, asleep ",W.Z.keys()," tally same ",tally.call().bubbles==t1.bubbles and tally.call().ships==t1.ships)
		g.ev_t=9e9
		g.rv.next=9e9
		g.bj.next=9e9
		g.sg.sky_t=9e9
		g.sg.fest_t=9e9
		if W.Z.size()>0:
			var i=W.Z.keys().filter(func(x): return W.hub(x)!=null)[0]
			var S=W.fleet().filter(func(x): return x is Mem and x.nm.begins_with("Sleeper"))
			print("SLEEP remembered ships ",S.map(func(x): return [x.nm,x.xp,int(x.maxhp)]))
			g.hud.show_panel("fleet")
			g.hud.show_panel("crew")
			g.hud.show_panel("paths")
			g.hud.sel_area=i
			g.hud.refresh()
			run(.3)
			await shot("sleep_empire")
			g.hud.show_panel("")
			if S.size()>0:
				var n=W.send([S[0]],0,Vector3(0,5,40))
				print("SLEEP ordered one home: sent ",n," woke ",W.W.has(S[0].ar)," awake now ",W.W.keys())
			var j=W.Z.keys().filter(func(x): return int(g.areas[x].n)>=3)
			if j.size()>0:
				W.Z[j[0]].party=1.0
				run(3.0)
				print("SLEEP raid on ",j[0]," woke it ",W.W.has(j[0])," raiders ",W.W[j[0]].ships.filter(func(s): return s.side==2 and s.order=="raid").size() if W.W.has(j[0]) else -1)
			tt=Time.get_ticks_msec()
			for x in W.Z.keys():
				W.wake(x)
			print("SLEEP woke the rest in ",Time.get_ticks_msec()-tt," ms, awake ",W.W.size()," tally ",tally.call())
		g.op.v.keep_n=5.0
		g.op.v.keep_t=5.0
		g.hud.menu(true)
		g.hud.stab="view"
		g.hud.settings()
		await shot("sleep_settings")
		print("DONE")
	if "tales" in want:
		# events that need a building, and ones that come back for a second part
		g.hud.menu(false)
		g.late_game()
		run(1)
		var c=g.mine().filter(func(x): return x.kind=="garden")[0]
		g.bd.items=[]
		for id in ["theatre","observatory","bathhouse","archive","market","greenhouse","reactor"]:
			c.blds=[id]
			var seen={}
			for i in 260:
				g.ev_last=[]
				g.bd.items=[]
				g.ev_t=0.0
				g.event_tick(.1)
				for q in g.bd.items:
					if q.e.id.begins_with("b_"):
						seen[q.e.id]=q.c==c.id
			print("TALES ",id," brings ",seen)
		c.blds=[]
		var none=0
		for i in 200:
			g.ev_last=[]
			g.bd.items=[]
			g.ev_t=0.0
			g.event_tick(.1)
			for q in g.bd.items:
				if q.e.id.begins_with("b_") or q.e.has("wait"):
					none+=1
		print("TALES without buildings, or before their time: ",none)
		for e in People.EVENTS:
			for i in e.o.size():
				if not e.o[i].has("then"):
					continue
				g.bd.items=[]
				g.stats_.later=[]
				for k in g.res:
					g.res[k]=9000.0
				g.ev={e=g.scaled(e),c=c,done=""}
				g.choose(i)
				g.close_event()
				g.save()
				g.load_game()
				c=g.mine().filter(func(x): return x.kind=="garden")[0]
				g.T+=900.0
				g.ev_t=0.0
				g.bd.items=[]
				g.event_tick(.1)
				print("TALES ",e.id," choice ",i," then ",g.bd.items.map(func(q): return [q.e.id,q.c==c.id])," left ",g.stats_.later.size())
		var bad=0
		for e in People.EVENTS:
			for o in e.o:
				if o.has("then") and People.EVENTS.filter(func(x): return x.id==o.then and x.has("wait")).size()!=1:
					bad+=1
		c.blds=["theatre"]
		g.bd.items=[]
		g.bd.add("event",g.scaled(People.EVENTS.filter(func(e): return e.id=="b_understudy")[0]),c,900.0)
		g.bd.open(g.bd.items[-1].id)
		run(.2)
		g.hud.toasts=[]
		await shot("tale")
		g.close_event()
		print("TALES loose ends ",bad," events in all ",People.EVENTS.size())
		print("DONE")
	if "vey" in want:
		# her letters, the duel at the Throne won and lost to a stray shot, and the ending it opens
		g.hud.menu(false)
		g.late_game()
		g.crew={voss=3}
		run(1)
		var V=g.vy
		g.rv.stage=3
		g.rv.P=60.0
		g.known_nem=true
		g.bd.items=[]
		var calm=func():
			g.ev_t=9e9
			g.sg.sky_t=9e9
			g.sg.fest_t=9e9
			g.party=9e9
			g.nest_t=9e9
			g.rv.next=9e9
			g.res_t=9e9
			g.bj.next=9e9
		calm.call()
		g.sg.crew={voss={s=0,w="wait",b=0,nt=9e9,gift=-1}}
		run(6)
		print("VEY none before Voss has spoken: ",V.w)
		for i in 3:
			g.sg.crew.voss={s=mini(i+1,2),w="end" if i==2 else "wait",b=0,nt=9e9,gift=0}
			g.T+=400.0
			calm.call()
			var t=0
			while V.w!="card" and t<30:
				run(1.0)
				t+=1
			var it=g.bd.items.filter(func(x): return x.e.get("id","")=="veyl")
			if it.is_empty():
				print("VEY no letter ",i)
				break
			g.bd.open(it[0].id)
			run(.1)
			if i==1:
				g.hud.toasts=[]
				await shot("vey_letter")
			g.choose(0)
			g.close_event()
			print("VEY letter ",i+1," answered, s ",V.s," warm ",V.warm)
			if i==1:
				g.save()
				g.load_game()
				run(1)
				g.rv.stage=3
				print("VEY after a save s ",g.vy.s," warm ",g.vy.warm," log ",g.vy.log_.size())
		g.hud.ctab="rival"
		g.hud.show_panel("council")
		await shot("vey_log")
		g.hud.show_panel("")
		for how in ["fair","burst"]:
			calm.call()
			V.spared=0
			g.gt.wipe()
			g.gt.clear()
			for s in g.ships.duplicate():
				if s.side in [1,2,4] or s.boss!=null:
					g.ships.erase(s)
					s.queue_free()
			var b=g.gt.wake_body("throne","",4,Vector3(-260,20,-120),null)
			var F=g.fleet_for("all")
			for i in F.size():
				F[i].position=b.c+Vector3(-20+i*9,0,96)
				F[i].hp=F[i].maxhp
			g.gt.wake(b)
			print("VEY duel ",b.get("duel",false)," parts ",b.parts.map(func(s): return s.title)," hint ",g.gt.hint(b).left(40))
			var t=0.0
			var seen={}
			var shotd=0
			while g.gt.f!=null and b.ph<1 and t<140.0:
				run(.2)
				t+=.2
				for q in F:
					if g.valid(q):
						q.hp=maxf(q.hp,q.maxhp*.5)
				seen[b.get("dk","circle")]=1
				var D=g.gt.alive(b,"duel")
				if D.size()>0 and how=="fair" and b.get("dk","")=="line" and shotd<1 and t>4.0:
					shotd=1
					g.follow=null
					g.ct_g=D[0].position
					g.cd_g=95.0
					g.cp_g=.5
					g.ct=g.ct_g
					g.cd=95.0
					settle()
					g.hud.toasts=[]
					g.hud.bigt.l=0.0
					await shot("vey_duel")
				if D.size()>0 and t>16.0:
					g.hurt(D[0],D[0].maxhp*(.04 if how=="fair" else 3.0)/maxf(.1,D[0].res),F[0])
			print("VEY ",how," took ",int(t),"s states ",seen.keys()," spared ",V.spared," phase ",b.ph," core open ",b.s.res>0.0," left standing ",g.ships.filter(func(s): return s.nm=="Red Argument").map(func(s): return [s.side,s.boss==null]))
			if how=="fair":
				settle()
				await shot("vey_aside")
			run(3.0)
			for s in g.ships.duplicate():
				if s.nm=="Red Argument":
					g.ships.erase(s)
					s.queue_free()
		V.spared=1
		print("VEY endings ",g.throne_choice().o.map(func(o): return o.fx.ending))
		g.won=true
		var c0=g.eco.cap()
		g.eco.ending="vey"
		g.gr.changed()
		print("VEY ending cap +",g.eco.cap()-c0," mood ",g.eco.mood()," deed ",g.sg.count("v1"))
		print("DONE")
	if "saw" in want:
		g.hud.menu(false)
		g.late_game()
		g.ev_t=9e9
		run(2)
		var L=g.cities.filter(func(c): return c.kind=="ice")
		var c=L[0]
		if c.form!=1:
			c.reform(1)
		g.focus(c,24)
		g.cp_g=.55
		run(3)
		g.hud.toasts=[]
		print("saw ",c.saw!=null," vis ",c.saw.visible if c.saw else false)
		await shot("saw_a")
		run(.15)
		var a0=c.saw_a
		run(.3)
		print("turned ",absf(c.saw_a-a0)>.1)
		await shot("saw_b")
	if "bosses" in want:
		g.hud.menu(false)
		g.late_game()
		run(1)
		g.hud.toasts=[]
		g.hud.show_panel("")
		for k in (OS.get_environment("BOSSES").split(",") if OS.has_environment("BOSSES") else ["lock","reed","choir","rib","unheard","cathedral","throne","post"]):
			g.gt.wipe()
			g.gt.clear()
			for s in g.ships.duplicate():
				if s.side==4 or s.boss!=null:
					g.ships.erase(s)
					s.queue_free()
			var b=g.gt.wake_body(k,"0-1",4,Vector3(-260,20,-120),g.portals[0])
			g.focus(g.cities[0],90)
			g.follow=null
			g.ct_g=b.c
			g.cd_g=118
			g.cp_g=.26
			g.cy_g=.6
			var F=g.fleet_for("all")
			for i in F.size():
				F[i].position=b.c+Vector3(46+i*4,-3+i*2,30-i*9)
				F[i].hp=F[i].maxhp
				F[i].order="idle"
			g.gt.wake(b)
			for q in F:
				q.order="idle"
			var sp_=0.0
			while sp_<26.0:
				run(.5)
				sp_+=.5
				for q in F:
					if g.valid(q):
						q.hp=q.maxhp
				if k=="unheard" and sp_>5 and b.hid:
					F[0].position=b.s.position+Vector3(9,2,9)
				if sp_>6.0 and (g.gt.marks.any(func(m): return m.t<m.T*.6) or (k=="lock" and sp_>9) or (k=="unheard" and not b.hid)):
					break
			g.follow=null
			g.cinematic=0
			g.ct_g=b.s.position
			g.cd_g={rib=130,cathedral=125,throne=150,reed=100}.get(k,110)
			g.ct=g.ct_g
			g.cd=g.cd_g
			for i in 50:
				g.camera(.1)
			g.hud.toasts=[]
			await shot("b_"+k)
	print("DONE")
	g.leave()

