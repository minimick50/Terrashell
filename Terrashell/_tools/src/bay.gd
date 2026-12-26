class_name Bay
extends Node3D
# the hangar you can walk into. your real ship, your real spares, and the people who look after them
const AT_=Vector3(0,-24000,0)
var g
var on=false
var ship=null        # the one in the fleet
var dis=null         # the one on the cradle
var sig=""
var yaw=.9
var pitch=.20
var dist=26.0
var yaw_g=.9
var pitch_g=.20
var dist_g=26.0
var foc=Vector3.ZERO
var foc_g=Vector3.ZERO
var hall
var room            # the hall and everything in it. it grows for the biggest ships
var rk=1.0
var folk=[]
var carts=[]
var racks=[]         # {p,n,at}
var pl=[]
var spots=[]         # {i,pos} slots on the hull, in hall space
var hov=-1           # slot under the cursor
var hovr=null        # spare under the cursor
var drag=false
var moved=0.0
var spark_t=0.0
var rsig=""
var idle_t=0.0
func build():
	if hall!=null: return
	position=AT_
	room=Node3D.new()
	add_child(room)
	hall=MeshInstance3D.new()
	hall.mesh=City.mesh("hall_0")
	var m=City.city_mat()
	m.set_shader_parameter("tscale",.16)
	m.set_shader_parameter("gain",1.25)
	hall.material_override=m
	room.add_child(hall)
	for e in City.mesh("hall_0").get_meta("info").paths:
		if e.name=="plinth": pl=e.pts
	for i in 14:
		var n=MeshInstance3D.new()
		n.queue_free()
		n=Folk.body(Folk.WORK[i%Folk.WORK.size()] if i%5!=4 else Folk.WARDEN[i%2])
		n.add_child(Folk.shadow())
		room.add_child(n)
		var up=false
		var a=spot_(up)
		n.position=a
		var f=Folk.one(n,"stand")
		f.merge({b_=spot_(up),w=randf()*4.0,up=up,v=Folk.STRIDE[int(n.mesh.get_meta("man"))]})
		folk.append(f)
	for i in 3:
		var n=MeshInstance3D.new()
		n.mesh=City.mesh("truck%d_0"%i if City.has_mesh("truck%d_0"%i) else "truck1_0")
		City.skin(n,City.mvm(0))
		n.scale=Vector3.ONE*(4.6/max(.01,n.mesh.get_aabb().size.z))
		room.add_child(n)
		carts.append({n=n,t=randf(),s=1 if i%2 else -1,v=randf_range(.016,.03)})
func spot_(up,q=0):
	if up: return Vector3((1 if randf()<.5 else -1)*20.3,9.25,randf_range(-36,38))
	if q==0: q=1 if randf()<.5 else -1
	return Vector3(q*randf_range(5.8,14.0),0.02,randf_range(-36,38))
func open(h):
	h=g.wd.real(h)
	if h==null: return
	build()
	on=true
	visible=true
	g.cosmos.visible=false
	for i in g.wd.W: g.wd.W[i].net.visible=false
	g.glob.visible=false
	if g.pilot: g.leave_pilot()
	show_ship(h)
	g.hud.hship=h
	g.hud.hslot=-1
	g.hud.show_panel("fleet")
	g.play("build")
func close():
	if not on: return
	on=false
	visible=false
	g.cosmos.visible=true
	g.glob.visible=true
	g.wd.nets()
	g.cam.fov=38.0
	g.hud.refresh()
func show_ship(h):
	ship=h
	sig=""
	yaw_g=.75
	pitch_g=.16
	refresh()
	foc=foc_g
	dist=dist_g*1.5
	dist_g=home_d()
func home_d(): return clampf(dis.length()*1.45,11.0,46.0*rk) if dis!=null else 26.0
func rest_y(L): return 5.0+L*.075
func refresh():
	# rebuild her if the hull changed, re-dress her if a part did
	var s="%s%d"%[ship.cls,ship.stage]
	if s!=sig:
		sig=s
		if dis!=null: dis.queue_free()
		dis=Ship.new()
		add_child(dis)
		dis.setup(ship.cls,0,ship.stage)
		dis.mi.scale=Vector3.ONE
		dis.set_lod(0)
		for p in dis.plumes: p.visible=false
		if ship.has_meta("paint"): dis.repaint(ship.get_meta("paint"))
		if ship.has_meta("trim"): dis.set_meta("trim",ship.get_meta("trim"))
		rk=maxf(1.0,dis.length()*1.3/70.0)
		room.scale=Vector3.ONE*rk
		dis.position=Vector3(0,rest_y(dis.length())*rk if rk>1.0 else rest_y(dis.length()),0)
		foc_g=dis.position
		dist_g=home_d()
	dis.parts=ship.parts
	var k0=dis.kit
	if Hangar.SLOTS.has(ship.cls): dis.dress(Hangar.slots(ship))
	if k0!="" and dis.kit!=k0: sparks(12)
	for n in dis.dressed: n.visible=true
	spots=[]
	var H={}
	for e in City.mesh(dis.pre()+"_0").get_meta("info").paths: H[e.name]=e.pts
	var gi=0
	var xi=0
	var L=dis.length()
	var sl=Hangar.slots(ship)
	var MT=dis.mounts(sl)
	if MT==null: MT=[]
	for i in sl.size():
		var q=null
		match sl[i]:
			"guns":
				q=H.get("hg%d"%gi)
				gi+=1
			"special":
				q=H.get("hx%d"%xi)
				xi+=1
			"shield": q=H.get("hs")
			"plate": q=[H.hp[1]] if H.has("hp") else null
			"engine": q=H.get("engine")
		var p=Vector3(0,L*.03,L*(.3-.1*i))
		for m in MT: if m[0]==i and m[1].size()>0: p=m[1][0][0]; q=null
		if q!=null:
			var v=q[0]
			p=Vector3(v[0],v[1],v[2])
		spots.append({i=i,pos=dis.position+p,k=sl[i]})
	restock()
func restock():
	# the best of your spares, standing where you can see them
	var l=g.hg.stash.duplicate()
	var want={}
	for s in Hangar.slots(ship): want[s]=1
	l=l.filter(func(p): return want.has(p.s) and not p.get("dm",false))
	l.sort_custom(func(a,b): return g.hg.score(a)*(1.0+.2*a.q)>g.hg.score(b)*(1.0+.2*b.q))
	l=l.slice(0,pl.size())
	var s=str(l.map(func(p): return p.id))
	if s==rsig: return
	rsig=s
	for r in racks: r.n.queue_free()
	racks=[]
	for i in l.size():
		var p=l[i]
		# nearest plinths to the ship first
		var o=[6,7,8,9,4,5,10,11,2,3,12,13,0,1,14,15]
		var j=int(o[i])
		var idx=(j/2)+(8 if j%2 else 0)
		var v=pl[idx]
		var n=MeshInstance3D.new()
		n.mesh=City.mesh(("x_"+p.k if p.q<4 else "x_relic")+"_0")
		Ship.part_look(n,p.q)
		var sz=n.mesh.get_aabb().size
		n.scale=Vector3.ONE*(1.7/maxf(sz.x,maxf(sz.y,sz.z*.8)))
		n.position=Vector3(v[0],v[1]+(0.0 if p.s in ["guns","shield","special"] else .95),v[2])
		room.add_child(n)
		racks.append({p=p,n=n,at=Vector3(v[0],v[1]+.8,v[2])})
func sparks(n):
	for i in n:
		var L=dis.length()
		burst(dis.position+Vector3(randf_range(-.08,.08)*L,randf_range(0,.07)*L,randf_range(-.3,.3)*L))
func burst(p):
	var e=GPUParticles3D.new()
	var m=ParticleProcessMaterial.new()
	m.direction=Vector3(0,1,0)
	m.spread=70.0
	m.initial_velocity_min=2.0
	m.initial_velocity_max=7.0
	m.gravity=Vector3(0,-9,0)
	m.scale_min=.03
	m.scale_max=.09
	m.color=Color(1,.78,.4)
	var q=QuadMesh.new()
	var k=StandardMaterial3D.new()
	k.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	k.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	k.billboard_keep_scale=true
	k.albedo_color=Color(2.2,1.5,.7)
	q.material=k
	e.process_material=m
	e.draw_pass_1=q
	e.amount=16
	e.lifetime=.8
	e.one_shot=true
	e.explosiveness=.9
	e.position=p
	add_child(e)
	e.emitting=true
	get_tree().create_timer(2.0).timeout.connect(e.queue_free)
func tick(dt):
	if not on: return
	if ship==null or not is_instance_valid(ship) or ship.hp<=0: return close()
	if g.hud.hship!=null and g.hud.hship!=ship and is_instance_valid(g.hud.hship): show_ship(g.hud.hship)
	refresh()
	idle_t+=dt
	if idle_t>7.0 and not drag and g.hud.hslot<0: yaw_g+=dt*.10
	if g.hud.hslot>=0 and g.hud.hslot<spots.size():
		foc_g=dis.position.lerp(spots[g.hud.hslot].pos,.72)
	else: foc_g=dis.position
	var k=1.0-exp(-dt*5.0)
	yaw=lerp_angle(yaw,yaw_g,k)
	pitch=lerpf(pitch,pitch_g,k)
	dist=lerpf(dist,dist_g,k)
	foc=foc.lerp(foc_g,k)
	var d=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
	var c=foc+d*dist
	c=Vector3(clampf(c.x,-18.2*rk,18.2*rk),clampf(c.y,.9,18.0*rk),clampf(c.z,-37.0*rk,62.0*rk))
	g.cam.h_offset=0.0
	g.cam.v_offset=0.0
	g.cam.fov=44.0
	g.cam.position=AT_+c
	g.cam.look_at(AT_+foc)
	for f in folk:
		Folk.shift(f,dt)
		f.w-=dt
		if f.w>0: continue
		var to=f.b_-f.n.position
		if to.length()<.3:
			f.w=randf_range(1.5,8.0)
			Folk.now(f,["look","think","talk","wait","stand","listen"].pick_random())
			f.b_=spot_(false,signf(f.n.position.x) if f.n.position.x!=0.0 else 1)
			continue
		Folk.now(f,"walk")
		f.n.position+=to.normalized()*dt*f.v*f.z
		f.n.rotation.y=lerp_angle(f.n.rotation.y,atan2(to.x,to.z),min(1.0,dt*5.0))
	for q in carts:
		q.t=fmod(q.t+dt*q.v,1.0)
		var z=-40.0+80.0*q.t
		q.n.position=Vector3(q.s*17.2 if int(q.s)==1 else -17.2,0.05,z*q.s)
		q.n.rotation.y=0.0 if q.s>0 else PI
	for r in racks: r.n.rotate_y(dt*.5)
	spark_t-=dt
	if spark_t<=0.0:
		spark_t=randf_range(.5,2.6) if g.hg.queue.size()>0 or ship.hp<ship.maxhp*.98 else randf_range(5.0,11.0)
		burst(dis.position+Vector3(randf_range(-.07,.07)*dis.length(),.05*dis.length(),randf_range(-.35,.35)*dis.length()))
	pick()
func pick():
	var mp=g.pad.pointer()
	hov=-1
	hovr=null
	if g.hud.over_ui(): return
	var bd=30.0
	for s in spots:
		var w=AT_+s.pos
		if g.cam.is_position_behind(w): continue
		var d=g.cam.unproject_position(w).distance_to(mp)
		if d<bd:
			bd=d
			hov=s.i
	bd=46.0
	if hov<0:
		for r in racks:
			var w=AT_+r.at*rk
			if g.cam.is_position_behind(w): continue
			var d=g.cam.unproject_position(w).distance_to(mp)
			if d<bd:
				bd=d
				hovr=r
func slot_for(p):
	# where this would do the most good
	var sl=Hangar.slots(ship)
	var b=-1
	var bs=1e9
	for i in sl.size():
		if sl[i]!=p.s: continue
		var c=ship.parts[i] if i<ship.parts.size() else null
		var v=g.hg.score(c) if c!=null else -1.0
		if v<bs:
			bs=v
			b=i
	return b
func input(e):
	if e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP: if e.pressed: dist_g=maxf(5.0,dist_g*.88)
			MOUSE_BUTTON_WHEEL_DOWN: if e.pressed: dist_g=minf(52.0,dist_g*1.13)
			MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE:
				drag=e.pressed
				if e.pressed: moved=0.0
				elif moved<7.0 and e.button_index==MOUSE_BUTTON_LEFT: click()
		idle_t=0.0
	if e is InputEventMouseMotion and drag:
		moved+=e.relative.length()
		idle_t=0.0
		if moved>=7.0:
			yaw_g-=e.relative.x*.006
			pitch_g=clampf(pitch_g+e.relative.y*.005,-.12,1.15)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: close()
			KEY_A,KEY_LEFT: step(-1)
			KEY_D,KEY_RIGHT: step(1)
			KEY_F:
				var s=ship
				close()
				g.enter_pilot(s)
func step(d):
	var L=g.all_ships().filter(func(s): return Hangar.SLOTS.has(s.cls) and s.drone==null)
	L.sort_custom(func(a,b): return a.size()>b.size())
	if L.is_empty(): return
	var i=L.find(ship)
	g.hud.hslot=-1
	g.hud.hship=L[posmod(i+d,L.size())]
	g.hud.refresh()
func click():
	if hov>=0:
		g.hud.hslot=-1 if g.hud.hslot==hov else hov
		g.play("click")
		g.hud.refresh()
	elif hovr!=null:
		var i=slot_for(hovr.p)
		if i>=0:
			g.hg.fit(ship,i,hovr.p)
			g.hud.hslot=i
			g.hud.refresh()
	else:
		g.hud.hslot=-1
		g.hud.refresh()
func draw(c,F,FB):
	# rings and names over the mounts, and what a spare would change
	var cam=g.cam
	var vs=c.size
	var Hg=g.hg
	for s in spots:
		var w=AT_+s.pos
		if cam.is_position_behind(w): continue
		var p=cam.unproject_position(w)
		var part=ship.parts[s.i] if s.i<ship.parts.size() else null
		var sel=g.hud.hslot==s.i
		var col=Color(Hangar.QCOL[part.q]) if part!=null else Color("8a8278")
		if sel: col=Color("f2c46d")
		var r=11.0+(3.0 if s.i==hov or sel else 0.0)
		c.draw_circle(p,r,Color(.02,.02,.025,.45))
		c.draw_arc(p,r,0,TAU,30,col,2.0,true)
		c.draw_circle(p,2.6,col)
		if s.i==hov or sel or dist<20.0:
			var t=Hangar.SNAME[s.k]+": "+(Hg.full(part) if part!=null else "empty")
			c.txt(p+Vector2(0,-r-9),t,col,16)
	for r in racks:
		var w=AT_+r.at*rk
		if cam.is_position_behind(w): continue
		var p=cam.unproject_position(w)
		if r==hovr:
			var i=slot_for(r.p)
			var cur=ship.parts[i] if i>=0 and i<ship.parts.size() else null
			var ln=[[Hg.full(r.p),Color(Hangar.QCOL[r.p.q])],[Hg.lines(r.p),Color("ece3d4")]]
			if cur!=null: ln.append(["Fitted now: %s, %s"%[Hg.full(cur),Hg.lines(cur)],Color("9a9288")])
			ln.append([g.pad.words("Click to fit it"),Color("d9a25c")])
			var wd_=0.0
			for q in ln: wd_=maxf(wd_,F.get_string_size(q[0],0,-1,16).x)
			var o=Vector2(clampf(p.x+26,10,vs.x-wd_-30),clampf(p.y-40,60,vs.y-130))
			c.draw_rect(Rect2(o,Vector2(wd_+20,22.0*ln.size()+10)),Color(.03,.028,.032,.92))
			for q in ln.size(): c.txt(o+Vector2(10,22+22*q),ln[q][0],ln[q][1],16,false)
		else: c.draw_arc(p,4,0,TAU,14,Color(Color(Hangar.QCOL[r.p.q]),.8),1.6,true)
	c.txt(Vector2(vs.x/2+120,78),c.sname(ship),Color("d9a25c"),34,true,FB)
	c.txt(Vector2(vs.x/2+120,102),Data.SHIP[ship.cls].name if ship.cls!="scout" else Data.WAYN[ship.stage],Color("9a9288"),18)
	if not g.pad.on: c.txt(Vector2(vs.x/2+120,vs.y-26),"Drag to walk round her    wheel closer    click a mount or a spare    A and D next ship    F fly her    Esc leave",Color("9a9288"),16)
