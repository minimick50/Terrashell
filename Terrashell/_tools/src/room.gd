class_name Room
extends Node3D
# inside one of a city's buildings. it opens like a scene in a film: the camera drifts through, people get on with their work,
# and the building's name comes up. drag to look round yourself; Esc or the button leaves
const AT_=Vector3(0,-48000,0)
var g
var on=false
var city=null
var kind=""
var site=null         # a planet, when it's one of a planet's jobs and not one of a city's buildings
# which room each planet job is done in, and what it's like in there. n is the light: a colour over the room's own
const JOB={smelter=["refinery","The floor is warm through your boots. The far wall is a planet."],mirrors=["observatory","Somebody has to keep four thousand mirrors pointing the same way. This is where they argue about it."],
	deep_lab=["lab","Nine miles down, and the coffee machine is up."],farms=["greenhouse","They grow the seedlings in here first, out of the wind."],wild=["greenhouse","The only building on the planet. There's a book to sign."],
	harbour=["market","Everybody who lands comes through here, and nobody leaves with what they came for."],quarry=["workshop","They mend the diggers in shifts. The diggers break in shifts."],proving=["battery","You can feel the misses through the floor."],
	old_city=["chapel","They found it like this, swept, with the lamps filled."],skimmers=["reactor","What the skimmers breathe in, this breathes out."],moon_yards=["workshop","Eleven docks, one kettle."],
	storm_watch=["observatory","They write down what the weather says. It's on its second volume."],ring_mines=["refinery","It comes in as ice and dust and goes out as crystal."],promenade=["theatre","The second-best view in the system is of the stage."],
	archive=["archive","It's so dry up here that the ink never fades. Nor do the arguments in the margins."],ice_works=["bathhouse","Officially it's for testing the water."],vaults=["lab","Bring a coat."],
	listening=["observatory","Ten thousand dishes outside, and one man in here, making tea very quietly."],dock=["workshop","Whatever limps in, they send out straight."],guns=["battery","It hasn't fired in anger. It's thought about it."],trade=["market","It never closes. Somebody lost the key, on purpose."]}
var hall=null
var mat
var folk=[]
var extra=[]
var wet=[]          # every sheet of water in here
var cam_pts=[]      # [pos,look] pairs from the model
var walk=[]         # where people can stand
var t=0.0
var free=false      # the player has taken the camera
var yaw=0.0
var pitch=.25
var dist=14.0
var foc=Vector3.ZERO
var drag=false
var moved=0.0
var fade=0.0
var mesh_name=""
var faces=[]        # which of the people are in this room
var crowd=[]        # people who stay where they are: {n, mm, P} for each person there are copies of
func open(c,id):
	if c==null or not is_instance_valid(c): return
	if g.bay.on: g.bay.close()
	if g.pilot: g.leave_pilot()
	city=c; kind=id; site=null; g.stats_.room_seen=1
	enter_(Builds.T[id].room)
func open_job(s,id):
	# inside one of a planet's jobs
	if not JOB.has(id): return
	if g.bay.on: g.bay.close()
	if g.pilot: g.leave_pilot()
	city=null; kind=id; site=s
	enter_(JOB[id][0])
func enter_(rn):
	build(rn)
	Folk.close_up(faces)
	Folk.light(mood(mesh_name))
	on=true; visible=true; t=0.0; cut=0; free=false; fade=1.0; out_n=0
	g.hud.toasts=g.hud.toasts.filter(func(q): return not str(q.t).begins_with("Keep going"))
	g.cosmos.visible=false; g.glob.visible=false
	for i in g.wd.W: g.wd.W[i].net.visible=false
	# indoors the lamps are close: less bloom, or anyone near the camera turns into a lightbulb
	g.env.glow_hdr_threshold=1.7; g.env.glow_intensity=.3
	g.hud.show_panel(""); g.hud.refresh()
	g.play("build")
func close():
	if not on: return
	on=false; visible=false
	Folk.far_off()
	Folk.light()
	g.env.glow_hdr_threshold=1.0; g.env.glow_intensity=.5
	g.cosmos.visible=true; g.glob.visible=true; g.wd.nets()
	g.cam.fov=38.0
	g.hud.refresh()
func build(rn):
	var mn="room_%s_0"%rn
	if not City.has_mesh(mn): mn="hall_0"
	position=AT_
	if mn!=mesh_name:
		mesh_name=mn
		if hall!=null: hall.queue_free()
		for f in folk: f.n.queue_free()
		for e in extra: if is_instance_valid(e.n): e.n.queue_free()
		for q in crowd: q.n.queue_free()
		for n in wet: n.queue_free()
		folk=[]; extra=[]; crowd=[]
		hall=MeshInstance3D.new(); hall.mesh=City.mesh(mn)
		mat=City.city_mat(); mat.set_shader_parameter("tscale",.16); mat.set_shader_parameter("gain",1.25)
		hall.material_override=mat; add_child(hall)
		cam_pts=[]; walk=[]
		var info=hall.mesh.get_meta("info") if hall.mesh.has_meta("info") else {}
		for e in info.get("paths",[]):
			if e.name=="cam": for p in e.pts: cam_pts.append(Vector3(p[0],p[1],p[2]))
			if e.name=="walk": for p in e.pts: walk.append(Vector3(p[0],p[1],p[2]))
			if e.name=="glow": for p in e.pts: glow_at(Vector3(p[0],p[1],p[2]))
		wet=[]
		if walk.is_empty(): for i in 30: walk.append(Vector3(randf_range(-12,12),.02,randf_range(-30,30)))
		if cam_pts.size()<4: cam_pts=[Vector3(10,5,26),Vector3(0,2,0),Vector3(-8,3,8),Vector3(0,2,-10),Vector3(6,7,-20),Vector3(0,1,0)]
		var n_=clampi(walk.size()/2,5,11) if mn!="room_theatre_0" else 3
		var K_=WHO.get(mn,Folk.TOWN)
		for i in n_:
			var f=walker(K_[(i*5+3)%K_.size()] if K_.size()%5>0 else K_[(i*3+1)%K_.size()])
			f.i=(i*walk.size())/n_
			f.d=1 if i%2 else -1
			f.n.position=walk[f.i]
			f.b_=walk[(f.i+1)%walk.size()]
			folk.append(f)
		sit_down(mn)
		pour(info.get("paths",[]))
		var here={}
		for f in folk: here[f.k]=1
		for q in crowd: here[int(q.mm.mesh.get_meta("person"))]=1
		faces=here.keys()
	# the turrets share one room: the light changes with the gun
	var G=Builds.T[kind].get("gun","") if site==null else "battery"
	var c=Builds.GUN[G][4] if G!="" and G!="battery" else Color(1,.75,.4)
	mat.set_shader_parameter("emit_tint",Vector3(c.r,c.g,c.b)*1.3 if G!="" and G!="battery" else Vector3.ONE)
	for e in extra: e.m.set_shader_parameter("col",Vector3(c.r,c.g,c.b)*.4)
	foc=Vector3.ZERO
const WHO={room_theatre_0=[9,8,24,5],room_chapel_0=Folk.TOWN,room_bathhouse_0=[13,26,24,16],room_market_0=Folk.TOWN,room_lab_0=Folk.LEARNED,room_archive_0=Folk.LEARNED,room_observatory_0=Folk.LEARNED,room_greenhouse_0=[6,20,16,24,14,7,18],room_workshop_0=Folk.WORK,room_refinery_0=Folk.WORK,room_reactor_0=Folk.WORK,room_battery_0=[8,9,1,2,5,14,21]}
# how each room's own light falls on people. places are in the room's own measure
const MOOD={
	room_theatre_0={key_dir=Vector3(0,.30,-1),key_col=Vector3(.62,.42,.25),sky=Vector3(.20,.135,.115),ground=Vector3(.14,.065,.05),lamp1=Vector4(0,3.4,-8.6,7.5),lamp1c=Vector3(1.0,.68,.42),lamp2=Vector4(0,5.6,4.2,4.0),lamp2c=Vector3(.62,.44,.27)},
	room_chapel_0={key_dir=Vector3(-.85,.5,.15),key_col=Vector3(.78,.55,.34),sky=Vector3(.22,.175,.15),ground=Vector3(.13,.09,.07),lamp1=Vector4(0,2.6,-11.6,5.0),lamp1c=Vector3(1.6,.9,.42),lamp2=Vector4(8.5,5.5,2,6.0),lamp2c=Vector3(.7,.48,.3)},
	room_bathhouse_0={key_dir=Vector3(.5,.8,.35),key_col=Vector3(.52,.40,.29),sky=Vector3(.34,.28,.24),ground=Vector3(.12,.21,.22),lamp1=Vector4(0,3.9,-3,6.0),lamp1c=Vector3(1.15,.78,.46),lamp2=Vector4(0,2.4,10,4.0),lamp2c=Vector3(1.0,.55,.28)},
	room_market_0={key_dir=Vector3(-.8,.55,.2),key_col=Vector3(.66,.47,.30),sky=Vector3(.28,.22,.18),ground=Vector3(.17,.105,.08),lamp1=Vector4(0,5.0,-4,7.0),lamp1c=Vector3(1.05,.72,.42),lamp2=Vector4(0,5.0,6,7.0),lamp2c=Vector3(1.05,.72,.42)},
	room_lab_0={key_dir=Vector3(.2,1,.3),key_col=Vector3(.66,.70,.74),sky=Vector3(.36,.39,.43),ground=Vector3(.20,.20,.21)}}
const HOME_={key_dir=Vector3(-.4,.8,.4),key_col=Vector3(.76,.58,.40),sky=Vector3(.30,.25,.21),ground=Vector3(.17,.125,.095)}
func mood(mn):
	var m=MOOD.get(mn,HOME_).duplicate()
	for k in ["lamp1","lamp2"]: if m.has(k): m[k]=Vector4(m[k].x+AT_.x,m[k].y+AT_.y,m[k].z+AT_.z,m[k].w)
	return m
func walker(k,W_=null):
	var n=Folk.body(k)
	add_child(n)
	n.add_child(Folk.shadow())
	var f=Folk.one(n,"stand")
	f.merge({k=k,v=Folk.STRIDE[int(n.mesh.get_meta("man"))],i=0,d=1,b_=Vector3.ZERO,w=randf()*5.0,idle=["stand","look","wait","think"]})
	if W_!=null: f.wk=W_
	return f
# ---- people who stay where they are. each is [place, which way they face, what they might be doing], and copies of one person share a drawing
func in_shot(p):
	# would somebody here have their head in the camera as it goes by?
	var T_=[]
	if SHOTS.has(mesh_name): for q in SHOTS[mesh_name]: T_.append([q[0],q[2]])
	else: for i in range(0,cam_pts.size()-3,2): T_.append([cam_pts[i],cam_pts[i+2]])
	for q in T_:
		var c=Geometry3D.get_closest_point_to_segment(Vector3(p.x,q[0].y,p.z),q[0],q[1])
		if Vector2(c.x-p.x,c.z-p.z).length()<1.35 and absf(p.y+1.5-c.y)<1.0: return true
	return false
func gather(L,kinds,k_=1.0):
	L=L.filter(func(q): return not in_shot(q[0]))
	if L.is_empty(): return
	var by={}
	for i in L.size():
		var k=kinds[(i+(i/kinds.size())*2)%kinds.size()]      # nobody stands next to themselves
		if not by.has(k): by[k]=[]
		by[k].append(L[i])
	var r=RandomNumberGenerator.new()
	r.seed=L.size()*31+kinds[0]
	for k in by:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.use_custom_data=true
		mm.mesh=City.mesh("person%d_0"%k)
		mm.instance_count=by[k].size()
		var n=MultiMeshInstance3D.new()
		n.multimesh=mm
		n.lod_bias=5.0      # the engine doesn't know that each copy is drawn larger than the model, and would take their hair off across the room
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		var P=[]
		for i in by[k].size():
			var a=by[k][i]
			var sc=Folk.SIZE*k_*r.randf_range(.965,1.035)
			mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,a[1]+r.randf_range(-.09,.09)).scaled(Vector3.ONE*sc),a[0]))
			# the first wears what they came in. the copies have their own coats
			mm.set_instance_color(i,Folk.cloth(r) if i>0 or r.randf()<.35 else Color(1,1,1,0))
			var w=Folk.at(a[2][r.randi()%a[2].size()])
			P.append({a=w,b=w,z=1.0,o=r.randf()*30.0,t=r.randf_range(2.0,14.0),doing=a[2],m=0.0})
			show_(mm,i,P[-1])
		crowd.append({n=n,mm=mm,P=P})
func show_(mm,i,p): mm.set_instance_custom_data(i,Color(p.a,p.b,p.z*p.z*(3.0-2.0*p.z),p.o+1.0))
func change(p,w):
	if int(p.b)==int(w): return
	if p.z>=.5: p.a=p.b
	p.b=w
	p.z=0.0
var laugh_t=9.0
func mill(dt):
	# they shift about, each in their own time. now and then something on the stage goes down well and it runs through the house
	if mesh_name=="room_theatre_0":
		laugh_t-=dt
		if laugh_t<=0.0:
			laugh_t=randf_range(13.0,24.0)
			var w=["sitlaugh","sitclap","sitlaugh"].pick_random()
			for q in crowd: for p in q.P: if randf()<.78: p.m=randf_range(.05,1.3); p.w=w
	for q in crowd:
		for i in q.P.size():
			var p=q.P[i]
			if p.m>0.0:
				p.m-=dt
				if p.m<=0.0:
					change(p,Folk.at(p.w))
					p.t=randf_range(4.0,7.5)
			p.t-=dt
			if p.t<=0.0:
				p.t=randf_range(6.0,18.0)
				change(p,Folk.at(p.doing.pick_random()))
			if p.z<1.0:
				p.z=minf(1.0,p.z+dt*2.4)
				show_(q.mm,i,p)
const SIT=["sit","sit","sitlook","sitease","sitface"]
func seat(x,y,z,face): return [Vector3(x,y-.475,z),face,SIT]      # y is the top of the seat
func sit_down(mn):
	var r=RandomNumberGenerator.new()
	r.seed=hash(mn)
	var L=[]
	match mn:
		"room_theatre_0":
			# most of the house is in tonight, with a few in the boxes, and there's a play on
			for i in 7:
				for s in [-1,1]:
					for j in 7: if r.randf()<.78: L.append(seat(s*(1.75+j*1.02),maxf(0.0,(i-1)*.16)+.58,-4.22+i*2.05,PI))
			for i in 3: for s in [-1,1]: for e in [-.6,.7]: if r.randf()<.75: L.append(seat(s*10.85,4.25,-2.4+i*4.9+e,PI+s*.35))
			gather(L,[5,16,19,12,21,10,17,22,15,3,11,23,18,9,20,24,7,26,14,25,2],1.06)
			for i in 5:
				var W_=[]
				for j in 6: W_.append(Vector3(r.randf_range(-6.0,6.0),1.36,r.randf_range(-11.0,-9.0)))
				var f=walker([19,17,9,18,1][i],W_)
				f.n.position=W_[0]
				f.b_=W_[1]
				f.idle=[["present","chat"],["dance","chat"],["present","laugh"],["dance","present"],["chat","laugh"]][i]
				folk.append(f)
			# the band, each behind a lit stand
			L=[]
			for i in 6: L.append(seat(-3.75+i*1.5+(.35 if i==0 else -.35 if i==5 else 0.0),.46,-6.72,0.0))
			gather(L,[19,16,26,12,22,11])
		"room_chapel_0":
			for i in 7: for s in [-1,1]: for j in 5: if r.randf()<.46: L.append([Vector3(s*4.4-2.0+j*1.0,.45-.475,-5.02+i*2.6),PI,["sitbow","sitbow","sit","sitface"]])
			gather(L,[19,16,24,2,17,22,11,5,12,18,20,26])
		"room_bathhouse_0":
			# in up to the chest, a few on the benches, and one to a tub
			for i in 60:
				var p=Vector3(r.randf_range(-2.7,2.7),-.93,r.randf_range(-7.6,4.6))
				if L.size()<10 and not L.any(func(q): return q[0].distance_to(p)<1.6): L.append([p,r.randf()*TAU,["stand","look","talk","listen","chat"]])
			for i in [0,1,3]: L.append([Vector3(8.5,-.46,-9.5+i*5.4),-PI*.5,["stand","look"]])
			gather(L,Folk.SWIM)
			L=[]
			for i in 4: for e in [-1.0,.1,1.1]: if r.randf()<.55: L.append(seat(-8.95,.55,-9.5+i*5.4+e,PI*.5))
			gather(L,[27,16,29,22,13])
		"room_archive_0":
			# at the ends of the reading tables, with something open in front of them
			for i in 4: for s in [-1,1]: for e in [-.85,.85]: if r.randf()<.72: L.append(seat(s*1.52,.50,-9.0+i*5.4+e,-s*PI*.5))
			gather(L,[19,16,26,12,22,11,10])
			L=[]
			for q in [[-3.1,-3.4,-1.5],[3.15,2.0,1.4],[-3.15,9.4,-1.7],[-1.7,-11.0,2.9],[3.1,-6.0,1.7]]: L.append([Vector3(q[0],0,q[1]),q[2],["look","think","note"]])
			gather(L,[24,25,16,11])
		"room_reactor_0":
			for a in [52,72,108,128]: L.append([Vector3(cos(deg_to_rad(a))*8.45,0,-4.2+sin(deg_to_rad(a))*8.45),PI*.5-deg_to_rad(a)+PI+r.randf_range(-.2,.2),["think","look","talk","listen","wait"]])
			for q in [[-6.6,-4.6,-PI*.5],[6.6,3.2,PI*.5],[-4.75,-9.4,.4],[1.6,-9.0,.1]]: L.append([Vector3(q[0],3.55 if absf(q[1]+9.2)<.5 else 0.0,q[1]),q[2],["look","think","talk"]])
			gather(L,[1,8,3,2,4,21,5,16])
		"room_lab_0":
			for i in 3: for s in [-1,1]: for e in [-1.5,0.0,1.5]: if r.randf()<.58: L.append([Vector3(s*4.42,0,-8.0+i*6.4+e),s*PI*.5+r.randf_range(-.3,.3),["think","look","talk","listen","wait"]])
			gather(L,[25,12,16,11,26,24,10])
		"room_workshop_0":
			L.append([Vector3(6.05,0,-3.95),PI-.1,["note","look"]])
			for q in [[-.1,1.9,2.2],[.2,-2.4,1.3],[4.6,-.4,-1.6],[-1.6,-9.6,-2.2]]: L.append([Vector3(q[0],0,q[1]),q[2],["look","think","talk","listen"]])
			for i in [1,3]: for s in [-1,1]: for e in [-1.0,.5]: if s<0 or i==3: L.append([Vector3(s*5.72,0,-10.0+i*5.2+e),s*PI*.5+r.randf_range(-.4,.4),["think","look","talk","listen","chat"]])
			gather(L,[1,14,3,2,4,21,5])
		"room_battery_0":
			# cards by the stove, two at the desks, one at the plotting table with somebody telling her where to put it, and one just looking at the gun
			for q in [[-8.45,10.6,PI*.5],[-6.35,10.65,-PI*.5],[-7.4,11.6,PI]]: L.append(seat(q[0],.50,q[1],q[2]))
			L.append(seat(9.35,.50,-4.2,PI*.5))
			gather(L,[14,2,8,21])
			L=[]
			for q in [[9.45,-6.6,PI*.5],[9.45,-1.8,PI*.5+.2]]: L.append([Vector3(q[0],0,q[1]),q[2],["look","think","note"]])
			for q in [[5.75,7.0,PI*.5+.1],[7.9,9.3,PI+.1],[6.2,-1.9,-PI*.5-.6]]: L.append([Vector3(q[0],0,q[1]),q[2],["talk","listen","look","think"]])
			gather(L,[5,9,1,8,14])
		"room_greenhouse_0":
			for i in 4: for s in [-1,1]: if r.randf()<.8: L.append([Vector3(s*4.22,0,-10.5+i*5.6+r.randf_range(-1.2,1.2)),s*PI*.5+r.randf_range(-.4,.4),["think","look","talk","wait"]])
			gather(L,[6,20,14,7,18,24])
		"room_market_0":
			# round the rim of the fountain, and two deep at the better stalls
			for i in 11:
				var a_=i*TAU/11.0+.2
				if r.randf()<.8: L.append(seat(sin(a_)*2.80,.6,cos(a_)*2.80,a_))
			gather(L,[17,5,24,1,16,22,11,20])
			L=[]
			for i in 5: for s in [-1,1]: for j in 3: if r.randf()<.7: L.append([Vector3(s*(4.72-.75*(j%2)),0,-11.9+i*5.0+j*.95),s*PI*.5+r.randf_range(-.5,.5),["look","think","wait","talk","listen","chat"]])
			gather(L,[12,3,18,10,14,21,15,19,26,7,23,2,9])
			L=[]
			for i in 5: for s in [-1,1]: L.append([Vector3(s*8.35,0,-11.0+i*5.0),-s*PI*.5,["talk","chat","present","look"]])
			gather(L,[13,6,20,24,22])
# how each room is filmed: from where, looking at what, and where both have drifted to nine seconds later. then a cut to the next
const SHOTS={
	room_theatre_0=[[Vector3(5.4,3.0,8.6),Vector3(-1,3.0,-9),Vector3(4.7,3.0,8.0),Vector3(-.5,3.2,-9)],[Vector3(6.4,2.5,-6.5),Vector3(-1.0,1.25,1.0),Vector3(3.6,2.4,-6.5),Vector3(-3.2,1.25,.6)],[Vector3(-4.8,2.5,-4.9),Vector3(1.0,2.4,-11.0),Vector3(-3.4,2.4,-5.0),Vector3(1.6,2.4,-11.0)]],
	room_chapel_0=[[Vector3(8.6,2.2,7.0),Vector3(0,1.2,1.0),Vector3(8.2,2.2,4.6),Vector3(0,1.2,-1.2)],[Vector3(0,2.3,12.8),Vector3(0,3.4,-13),Vector3(0,2.1,10.6),Vector3(0,3.4,-13)],[Vector3(-1.4,1.9,-8.6),Vector3(-4.6,1.0,-1.5),Vector3(1.2,1.9,-8.6),Vector3(4.0,1.0,-1.5)]],
	room_market_0=[[Vector3(3.5,2.3,-9.2),Vector3(-1.0,1.3,0),Vector3(2.4,2.3,-8.8),Vector3(.4,1.3,1.0)],[Vector3(1.2,1.9,9.6),Vector3(6.2,1.2,2.0),Vector3(1.8,1.9,8.0),Vector3(6.4,1.2,.4)],[Vector3(-3.4,1.8,7.2),Vector3(.2,1.0,-1.0),Vector3(-3.9,1.8,5.2),Vector3(.2,1.0,-1.0)]],
	room_bathhouse_0=[[Vector3(1.6,3.0,11.6),Vector3(-.6,1.7,-6),Vector3(.4,2.8,11.0),Vector3(-.3,1.7,-6)],[Vector3(3.3,1.5,6.4),Vector3(-1.0,.6,-2.5),Vector3(3.1,1.5,4.6),Vector3(-1.2,.6,-4.0)]],
	room_lab_0=[[Vector3(2.9,2.3,9.4),Vector3(-1.2,2.5,-5.0),Vector3(1.7,2.4,7.6),Vector3(-1.0,2.5,-6.0)],[Vector3(-3.2,2.0,-5.6),Vector3(-9.8,2.2,.6),Vector3(-3.0,2.0,-4.6),Vector3(-9.8,2.2,2.0)],[Vector3(2.6,2.5,-6.6),Vector3(-.6,2.7,-14.0),Vector3(1.6,2.6,-7.4),Vector3(.4,2.8,-14.0)]],
	room_workshop_0=[[Vector3(-2.8,2.5,8.0),Vector3(1.9,2.0,-2.6),Vector3(-3.0,2.4,6.4),Vector3(1.7,2.0,-3.0)],[Vector3(-1.4,2.3,-4.9),Vector3(-3.8,2.3,-11.2),Vector3(-2.2,2.3,-4.6),Vector3(-3.4,2.4,-11.2)],[Vector3(4.2,2.4,-9.6),Vector3(3.9,1.7,-2.4),Vector3(5.2,2.3,-9.0),Vector3(4.2,1.7,-2.4)]],
	room_battery_0=[[Vector3(6.4,2.5,5.0),Vector3(-.6,3.9,-4.6),Vector3(5.2,2.5,5.6),Vector3(-.4,3.9,-4.6)],[Vector3(-2.2,2.4,6.4),Vector3(-9.6,1.7,-3.4),Vector3(-2.8,2.3,4.8),Vector3(-9.6,1.7,-4.6)],[Vector3(3.4,2.4,3.6),Vector3(10.6,2.1,-4.6),Vector3(4.2,2.3,3.2),Vector3(10.6,2.1,-4.2)],[Vector3(-3.2,2.2,6.0),Vector3(-9.6,1.2,11.4),Vector3(-3.6,2.1,7.2),Vector3(-9.6,1.2,11.0)],[Vector3(6.2,2.6,-7.0),Vector3(-1.6,3.8,-14.6),Vector3(5.2,2.6,-7.8),Vector3(-1.2,3.8,-14.6)]],
	room_archive_0=[[Vector3(-2.3,2.3,12.0),Vector3(.4,1.2,.5),Vector3(-2.1,2.2,10.2),Vector3(.4,1.2,-1.5)],[Vector3(2.4,2.1,-11.4),Vector3(-.2,1.2,-2.0),Vector3(2.3,2.0,-9.6),Vector3(-.2,1.2,0)]],
	room_greenhouse_0=[[Vector3(1.4,2.3,12.0),Vector3(-3.6,1.4,1.0),Vector3(.4,2.2,10.6),Vector3(-3.8,1.4,-.5)],[Vector3(-1.6,2.1,-11.0),Vector3(4.0,1.4,-2.0),Vector3(-.8,2.0,-9.8),Vector3(4.2,1.4,0)]]}
var cut=0
func shot(S):
	var i=int(t/9.0)%S.size()
	if i!=cut:
		cut=i
		fade=maxf(fade,.55)
	var u=fmod(t,9.0)/9.0
	return [S[i][0].lerp(S[i][2],u)+Vector3(0,sin(t*.5)*.015,0),S[i][1].lerp(S[i][3],u)]
func on_track(u):
	# the camera stays where the scene opens and sways a little, looking from one thing to the next. walking it through put it inside the furniture
	var n=cam_pts.size()/2
	var i=mini(int(u),n-2)
	var f=u-i
	return [cam_pts[0]+Vector3(sin(t*.11)*.9,sin(t*.07)*.35,cos(t*.09)*.5-.5),cam_pts[i*2+1].lerp(cam_pts[i*2+3],f)]
func pour(L):
	# the model says where its water goes. "water": the middle of it, then how far it reaches each way, or a radius with nothing across. "fall": the lip, then how wide, how far down and how far out.
	# "shine": the lamps it mirrors
	var V=func(p): return Vector3(p[0],p[1],p[2])
	var shine=[]
	var falls=[]
	for e in L:
		if e.name=="shine": for p in e.pts: shine.append(Vector4(p[0],p[1],p[2],.26))
		if e.name in ["fall","veil"]: for i in range(0,e.pts.size()-1,2): falls.append([V.call(e.pts[i]),V.call(e.pts[i+1]),e.name=="veil"])
	for e in L:
		if e.name!="water": continue
		for i in range(0,e.pts.size()-1,2):
			var c=V.call(e.pts[i])
			var h=V.call(e.pts[i+1])
			var rd=h.x if h.z<=0.0 else 0.0
			var m=ShaderMaterial.new()
			m.shader=load("res://shaders/water.gdshader")
			m.render_priority=-1
			m.set_shader_parameter("at",c)
			m.set_shader_parameter("disc",rd)
			m.set_shader_parameter("wind",clampf(h.x*.3,.35,1.0))
			var S_=shine.duplicate()
			S_.sort_custom(func(a,b): return Vector2(a.x-c.x,a.z-c.z).length()<Vector2(b.x-c.x,b.z-c.z).length())
			S_=S_.slice(0,12)
			m.set_shader_parameter("lamps",S_.size())
			while S_.size()<12: S_.append(Vector4(0,-99,0,.01))
			m.set_shader_parameter("lamp",PackedVector4Array(S_))
			var in_=[]
			for q in crowd: for j in q.mm.instance_count:
				var p=q.mm.get_instance_transform(j).origin
				if in_.size()<16 and p.y<c.y-.3 and absf(p.x-c.x)<h.x and absf(p.z-c.z)<(h.z if rd<=0.0 else rd): in_.append(Vector4(p.x,p.z,.24,in_.size()*1.7))
			m.set_shader_parameter("whos",in_.size())
			while in_.size()<16: in_.append(Vector4.ZERO)
			m.set_shader_parameter("who",PackedVector4Array(in_))
			for f in falls:
				if absf(f[0].x-c.x)>h.x or absf(f[0].y-f[1].y-c.y)>.3: continue
				m.set_shader_parameter("fall",Vector4(f[0].x,f[0].z,f[1].x+f[1].z,-1.0) if f[2] else Vector4(f[0].x,f[0].z+f[1].z,f[1].x*.5,1.0))
			var pm=PlaneMesh.new()
			pm.size=Vector2(h.x*2.0,(h.z if rd<=0.0 else rd)*2.0)
			wet_(pm,m,c)
	# "window": coloured glass with the light behind it. the middle, how far each way (and whether it's the round one), and which way it faces with a number of its own
	for e in L:
		if e.name!="window": continue
		for i in range(0,e.pts.size()-2,3):
			var c=V.call(e.pts[i])
			var h=V.call(e.pts[i+1])
			var d=V.call(e.pts[i+2])
			var m=ShaderMaterial.new()
			m.shader=load("res://shaders/stained.gdshader")
			m.set_shader_parameter("half_",Vector2(h.x,h.y))
			m.set_shader_parameter("rose",h.z>.5)
			m.set_shader_parameter("seed",d.y)
			var qm=QuadMesh.new()
			qm.size=Vector2(h.x,h.y)*2.0
			var n=wet_(qm,m,c)
			n.rotation.y=atan2(d.x,d.z)
			if h.z>.5: continue
			# the light it lets in: a beam slanting down across the aisle, and the colours where it lands
			for k in 2:
				var b=ShaderMaterial.new()
				b.shader=load("res://shaders/shaft.gdshader")
				b.set_shader_parameter("pool",k==1)
				b.set_shader_parameter("seed",d.y+c.z)
				b.set_shader_parameter("col",[Color(.075,.045,.028),Color(.036,.045,.075),Color(.075,.054,.026),Color(.036,.062,.045)][int(d.y)%4])
				var bm=QuadMesh.new()
				if k==0:
					bm.size=Vector2(h.x*2.1,6.6)
					var x=wet_(bm,b,c+Vector3(d.x*2.05,-2.1,0))
					x.basis=Basis(Vector3(0,0,1),Vector3(-d.x*.62,.78,0).normalized(),Vector3(-d.x*.78,-.62,0).normalized())
				else:
					bm.size=Vector2(h.x*2.3,3.6)
					var x=wet_(bm,b,Vector3(c.x+d.x*3.3,.035,c.z))
					x.basis=Basis(Vector3(0,0,1),Vector3(-d.x,0,0),Vector3(0,1,0))
	# "melt": metal that has been poured. where, how far each way (and whether it's round), and which way it runs. "pour": the stream itself. "spark": what flies off
	for e in L:
		if e.name=="melt":
			for i in range(0,e.pts.size()-2,3):
				var h=V.call(e.pts[i+1])
				var d=V.call(e.pts[i+2])
				var m=melt_(V.call(e.pts[i]))
				m.set_shader_parameter("reach",Vector2(h.x,h.z))
				m.set_shader_parameter("disc",h.y>.5)
				m.set_shader_parameter("dir",Vector2(d.x,d.z))
				var pm=PlaneMesh.new()
				pm.size=Vector2(h.x,h.z)*2.0
				wet_(pm,m,V.call(e.pts[i]))
		if e.name=="pour":
			for i in range(0,e.pts.size()-1,2):
				var h=V.call(e.pts[i+1])
				var m=melt_(V.call(e.pts[i]))
				m.set_shader_parameter("pour",h)
				var pm=PlaneMesh.new()
				pm.size=Vector2(1,1)
				pm.subdivide_width=18
				pm.subdivide_depth=24
				wet_(pm,m,V.call(e.pts[i])).custom_aabb=AABB(Vector3(-1,-h.y,-1),Vector3(2,h.y+.5,2))
		if e.name in ["tank","scope"]:
			# "tank": the middle, how wide, how tall and what's in it. "scope": the middle, how big (and a number of its own), and which way it faces
			for i in range(0,e.pts.size()-2,3):
				var c=V.call(e.pts[i])
				var h=V.call(e.pts[i+1])
				var m=ShaderMaterial.new()
				m.shader=load("res://shaders/tank.gdshader")
				m.set_shader_parameter("size",h)
				m.set_shader_parameter("scope",e.name=="scope")
				m.set_shader_parameter("seed",float(i/3)+c.z*.1 if e.name=="tank" else float(i/3))
				if e.name=="scope":
					var qm=QuadMesh.new()
					qm.size=Vector2(h.x,h.y)*2.0
					wet_(qm,m,c).rotation.y=atan2(e.pts[i+2][0],e.pts[i+2][2])
				else:
					var cm=CylinderMesh.new()
					cm.top_radius=h.x
					cm.bottom_radius=h.x
					cm.height=h.y
					wet_(cm,m,c)
		if e.name=="chart":
			for i in range(0,e.pts.size()-2,3):
				var h=V.call(e.pts[i+1])
				var m=ShaderMaterial.new()
				m.shader=load("res://shaders/chart.gdshader")
				m.set_shader_parameter("half_",Vector2(h.x,h.y))
				m.set_shader_parameter("sky",h.z>.5)
				m.set_shader_parameter("seed",float(e.pts[i+2][1]))
				var qm=QuadMesh.new()
				qm.size=Vector2(h.x,h.y)*2.0
				wet_(qm,m,V.call(e.pts[i])).rotation.y=atan2(e.pts[i+2][0],e.pts[i+2][2])
		if e.name=="plasma":
			# the middle, how wide and how tall (nothing for tall means a globe), and which colours
			for i in range(0,e.pts.size()-2,3):
				var h=V.call(e.pts[i+1])
				var m=ShaderMaterial.new()
				m.shader=load("res://shaders/plasma.gdshader")
				m.set_shader_parameter("size",h)
				m.set_shader_parameter("ball",h.y<=0.0)
				if e.pts[i+2][0]>.5:
					m.set_shader_parameter("cool",Vector3(.030,.018,.085))
					m.set_shader_parameter("warm",Vector3(.30,.16,.95))
					m.set_shader_parameter("hot",Vector3(.95,.80,1.45))
				var me
				if h.y<=0.0:
					me=SphereMesh.new()
					me.radius=h.x
					me.height=h.x*2.0
				else:
					me=CylinderMesh.new()
					me.top_radius=h.x
					me.bottom_radius=h.x
					me.height=h.y
				wet_(me,m,V.call(e.pts[i]))
		if e.name=="spark":
			for q in e.pts: wet.append(sparks_(V.call(q)))
	for f in falls:
		for k in 2 if f[2] else 3:
			var m=ShaderMaterial.new()
			m.shader=load("res://shaders/fall.gdshader")
			m.render_priority=0 if k<2 else 1
			m.set_shader_parameter("seed",k*2.7+1.0)
			m.set_shader_parameter("mist",k==2)
			if k<2:
				m.set_shader_parameter("size",Vector3(f[1].x*(TAU if f[2] else 1.0),f[1].y,f[1].z*(.72+k*.28)))
				m.set_shader_parameter("ring",f[1].x if f[2] else 0.0)
				var pm=PlaneMesh.new()
				pm.size=Vector2(1,1)
				pm.subdivide_width=72 if f[2] else 40
				pm.subdivide_depth=26
				var n=wet_(pm,m,f[0])
				n.custom_aabb=AABB(Vector3(-2,-f[1].y,-2),Vector3(4,f[1].y+.2,4)) if f[2] else AABB(Vector3(-f[1].x*.6,-f[1].y,-.3),Vector3(f[1].x*1.2,f[1].y+.2,f[1].z+.8))
			else:
				var qm=QuadMesh.new()
				qm.size=Vector2(f[1].x*1.7,1.7)
				wet_(qm,m,f[0]+Vector3(0,.62-f[1].y,f[1].z+.35))
func melt_(c):
	var m=ShaderMaterial.new()
	m.shader=load("res://shaders/melt.gdshader")
	m.set_shader_parameter("at",c)
	return m
func sparks_(p):
	var n=CPUParticles3D.new()
	var q=QuadMesh.new()
	q.size=Vector2(.015,.015)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo=true
	q.material=m
	n.mesh=q
	n.amount=34
	n.lifetime=1.1
	n.preprocess=2.0
	n.randomness=.6
	n.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	n.emission_sphere_radius=.10
	n.direction=Vector3.UP
	n.spread=62.0
	n.initial_velocity_min=1.0
	n.initial_velocity_max=3.4
	n.gravity=Vector3(0,-6.5,0)
	n.scale_amount_min=.5
	n.scale_amount_max=1.5
	var g_=Gradient.new()
	g_.set_color(0,Color(1.0,.86,.45))
	g_.set_color(1,Color(.45,.07,.02,0.0))
	g_.add_point(.55,Color(1.0,.42,.10))
	n.color_ramp=g_
	n.position=p
	add_child(n)
	return n
func wet_(me,m,p):
	var n=MeshInstance3D.new()
	n.mesh=me
	n.material_override=m
	n.position=p
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	wet.append(n)
	return n
func glow_at(p):
	var m=ShaderMaterial.new(); m.shader=load("res://shaders/sprite.gdshader"); m.set_shader_parameter("col",Vector3(1.0,.75,.4)*.4); m.set_shader_parameter("core",.03)
	var q=QuadMesh.new(); q.size=Vector2(2,2); var n=MeshInstance3D.new(); n.mesh=q; n.material_override=m; n.position=p; n.scale=Vector3.ONE*.4; n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
	extra.append({n=n,m=m,p=p,ph=randf()*6.0})
func tick(dt):
	if not on: return
	if site==null and (city==null or not is_instance_valid(city)): return close()
	t+=dt; fade=maxf(0.0,fade-dt*.6)
	var cpos; var look
	if not free:
		# a slow drift from one keyframe to the next, eased, looping
		# along the chain of keyframes and back again, eased at each one
		var n=cam_pts.size()/2; var T_=11.0; var m=maxi(1,2*(n-1)); var u=fmod(t/T_,float(m)); var i=int(u); var f=u-i; f=f*f*(3.0-2.0*f)
		var i0=i if i<n-1 else m-i; var i1=i+1 if i<n-1 else m-i-1
		var tk_=shot(SHOTS[mesh_name]) if SHOTS.has(mesh_name) else on_track(lerpf(i0,i1,f)); cpos=tk_[0]; look=tk_[1]
		var d=cpos-look; dist=d.length(); yaw=atan2(d.x,d.z); pitch=asin(clampf(d.y/maxf(.01,dist),-1,1)); foc=look
	else:
		var d=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch)); cpos=foc+d*dist; look=foc
		if hall!=null and hall.mesh!=null:
			# never through a wall, or up into the roof
			var bx=hall.mesh.get_aabb()
			var m_=Vector3(.7,.5,.7)
			cpos=cpos.clamp(bx.position*hall.scale+m_,bx.end*hall.scale-m_)
			if cpos.distance_to(look)<.4: cpos=look+d*.4
	g.cam.h_offset=0.0; g.cam.v_offset=0.0; g.cam.fov=46.0
	g.cam.position=AT_+cpos; g.cam.look_at(AT_+look)
	Folk.arrive()
	for f in folk:
		Folk.shift(f,dt)
		f.w-=dt
		# nobody walks into the camera: they see it coming and go the other way
		var off_=f.n.position-cpos
		off_.y=0.0
		if not free and off_.length()<2.0 and t-f.get("tn",-9.0)>3.0:
			f.w=0.0
			if (f.b_-f.n.position).dot(off_)<0.0:
				var wk_=f.get("wk",walk)
				f.d=-f.d
				f.i=posmod(f.i+f.d,wk_.size())
				f.b_=wk_[f.i]
			f.tn=t
		if f.w>0: continue
		var to=f.b_-f.n.position; to.y=0.0
		if to.length()<.12:
			# on to the next point along the aisle, or a while where they are
			if randf()<(.85 if f.has("wk") else .4):
				f.w=randf_range(3.0,9.0)
				Folk.now(f,f.idle.pick_random())
			if randf()<.15: f.d=-f.d
			var w_=f.get("wk",walk)
			f.i=posmod(f.i+f.d,w_.size())
			f.b_=w_[f.i]
			continue
		Folk.now(f,"walk")
		var turn=angle_difference(f.n.rotation.y,atan2(to.x,to.z))
		f.n.rotation.y+=turn*minf(1.0,dt*4.0)
		# round a corner they lean into it, not slide sideways
		f.n.position+=to.normalized()*dt*f.v*(.35+.65*maxf(0.0,cos(turn)))*f.z
	mill(dt)
	for e in extra: e.m.set_shader_parameter("fade",.35+.2*sin(t*2.2+e.ph)+.1*sin(t*7.1+e.ph*2.0))
const FACE=.62          # as close as you can get to anybody
const OUT=17.0          # any further back than this and you're out of the door
var out_n=0
func heads():
	# where everybody's face is
	var L=[]
	for f in folk: L.append(f.n.position+Vector3(0,1.52,0))
	for q in crowd:
		for i in q.mm.instance_count:
			var x=q.mm.get_instance_transform(i)
			L.append(x.origin+Vector3(0,1.36 if Folk.sits(int(q.P[i].b)) else 1.52,0)*x.basis.get_scale().y/Folk.SIZE)
	return L
func nearer(mp):
	free=true
	out_n=0
	dist=maxf(FACE,dist*.86)
	# towards whoever you're pointing at
	var b=null
	var bd=170.0
	for h in heads():
		var w=AT_+h
		if g.cam.is_position_behind(w): continue
		var d=g.cam.unproject_position(w).distance_to(mp)
		if d<bd:
			bd=d
			b=h
	if b!=null: foc=foc.lerp(b,.30 if dist<9.0 else .15); pitch=lerpf(pitch,.04,.12)
func further():
	free=true
	dist*=1.16
	foc=foc.lerp(Vector3(0,1.2,0),.10)
	pitch=lerpf(pitch,.30,.08)
	if dist<OUT:
		out_n=0
		return
	dist=OUT
	out_n+=1
	if out_n<3: return
	# and out into the street again, by the same door
	out_n=0
	if site!=null: return close()
	var c=city
	var at_=null
	for n in c.ax: if is_instance_valid(n) and n.get_meta("b","")==kind: at_=n.global_transform*Vector3(6.0,-5.0,0)
	close()
	g.follow=null
	g.cinematic=0
	g.ct_g=at_ if at_!=null else c.position+Vector3(0,-1.6,0)
	g.ct=g.ct_g
	g.cd=2.8
	g.cd_g=5.0
func input(e):
	if e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP: if e.pressed: nearer(e.position)
			MOUSE_BUTTON_WHEEL_DOWN: if e.pressed: further()
			MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE:
				drag=e.pressed
				if e.pressed: moved=0.0
	if e is InputEventMouseMotion and drag:
		moved+=e.relative.length()
		if moved>=7.0:
			free=true; yaw-=e.relative.x*.006; pitch=clampf(pitch+e.relative.y*.005,-.3,1.2)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: close()
			KEY_SPACE: free=false; t=0.0
			KEY_D,KEY_RIGHT,KEY_TAB: step(1)
			KEY_A,KEY_LEFT: step(-1)
func step(d):
	# the next building in the same city
	if site!=null:
		var J=g.rl.built(site).map(func(b): return b.id)
		if J.size()>1: open_job(site,J[posmod(J.find(kind)+d,J.size())])
		return
	var L=city.blds
	if L.size()<2: return
	open(city,L[posmod(L.find(kind)+d,L.size())])
func draw(c,F,FB):
	# letterbox bars and a title card, like the start of a scene
	var vs=c.size; var bar=vs.y*.085
	c.draw_rect(Rect2(0,0,vs.x,bar),Color(0,0,0,.92)); c.draw_rect(Rect2(0,vs.y-bar,vs.x,bar),Color(0,0,0,.92))
	if fade>0.0: c.draw_rect(Rect2(Vector2.ZERO,vs),Color(0,0,0,fade))
	var a=clampf(t*.8,0.0,1.0)*(1.0 if t<9.0 else clampf(1.0-(t-9.0)*.5,.35,1.0))
	var L=[]
	if site!=null:
		var F_=Realm.FAC[kind]
		L=[F_.name,"%s, %s"%[site.name,Data.GAL[g.cosmos.gal_k].name],JOB[kind][1],g.rl.fac_text(kind)]
	else:
		var B=Builds.T[kind]
		L=[B.name,"%s, %s"%[city.title,Data.AREAS[g.wd.area_of(city)].name],B.d,g.bl.text(kind)]
	# something dark behind the words that fades out to the right, so that they can be read over a bright wall
	var wide_=440.0
	for q in [[L[0],44],[L[1],20],[L[2],17],[L[3],16]]: wide_=maxf(wide_,F.get_string_size(str(q[0]),0,-1,q[1]).x)
	var ink_=Color(.02,.015,.012,.72*a)
	var out_=Color(ink_,0.0)
	var x1=70.0+wide_
	var x2=x1+260.0
	var y1=bar
	var y2=bar+178.0
	var y3=y2+70.0
	c.draw_polygon(PackedVector2Array([Vector2(0,y1),Vector2(x1,y1),Vector2(x1,y2),Vector2(0,y2)]),PackedColorArray([ink_,ink_,ink_,ink_]))
	c.draw_polygon(PackedVector2Array([Vector2(x1,y1),Vector2(x2,y1),Vector2(x2,y2),Vector2(x1,y2)]),PackedColorArray([ink_,out_,out_,ink_]))
	c.draw_polygon(PackedVector2Array([Vector2(0,y2),Vector2(x1,y2),Vector2(x1,y3),Vector2(0,y3)]),PackedColorArray([ink_,ink_,out_,out_]))
	c.draw_polygon(PackedVector2Array([Vector2(x1,y2),Vector2(x2,y2),Vector2(x1,y3)]),PackedColorArray([ink_,out_,out_]))
	c.txt(Vector2(70,bar+70),L[0],Color(Color("d9a25c"),a),44,false,FB)
	c.txt(Vector2(72,bar+104),L[1],Color(Color("ece3d4"),a*.9),20,false)
	c.txt(Vector2(72,bar+134),L[2],Color(Color("cfc5b6"),a*.95),17,false)
	c.txt(Vector2(72,bar+160),L[3],Color(Color("a6d8f2"),a*.95),16,false)
	c.txt(Vector2(vs.x/2,vs.y-bar*.42),"" if g.pad.on else "Drag to look round    wheel closer    Space lets the camera drift again    A and D the others here    Esc leave",Color("9a9288"),16)
