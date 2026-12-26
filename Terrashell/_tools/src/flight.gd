class_name Flight
extends RefCounted
# Flying a ship yourself. The mouse moves where you look, the ship swings round to follow, guns reach a little way off the nose.
var g
var ay=0.0             # where you're looking: turn, then tilt
var ap=0.0
var av=Vector2.ZERO    # how fast she is turning
var tank=100.0         # boost
var hot=false          # boost run dry, wait for it
var roll_t=9.0         # time since the last dodge
var roll_d=1.0
var tapk=0
var tapt=-9.0
var spec_t=0.0         # seconds until the special is ready
var burst=0.0          # interceptor: guns at double speed
var view=0
var goal=null          # autopilot: {p,n}
var pin=null           # target picked by hand
var mouse=Vector2.ZERO
var trail=[[],[]]
var ribbon:MeshInstance3D
var rmesh:ImmediateMesh
var run=null           # the ring course being flown: {a,i,t}
var best={}            # best time per area
var rings=[]           # ring nodes
var ring_a=-1
var ring_mat=[]
var scan=0.0
var fovk=0.0
const SPEED=1.55
const SPEC={
	scout=["Rocket rack",9.0],dart=["Overdrive",13.0],corvette=["Flak burst",9.0],lancer=["Full spread",11.0],frigate=["Broadside",10.0],destroyer=["Broadside",9.0],
	monitor=["Double charge",15.0],cruiser=["Full salvo",14.0],flagship=["Full salvo",12.0],carrier=["Scramble",18.0],tender=["Mend everyone",14.0],
	miner=["Scan",12.0],barge=["Scan",12.0],salvager=["Scan",12.0],surveyor=["Scan",8.0],freighter=["Scan",12.0]}
# how far off the nose the guns can reach (cosine), and how heavy she feels
const REACH={frigate=.64,destroyer=.5,cruiser=.4,flagship=.2,carrier=.2,monitor=.9}

func aim():
	return Vector3(sin(ay)*cos(ap),sin(ap),cos(ay)*cos(ap))

func heavy():
	return clampf((g.pilot.size()-3.0)/14.0,0.0,1.0)

func enter(s=null):
	s=g.wd.real(s)
	if s==null:
		s=g.sel[0] if g.sel.size()>0 and is_instance_valid(g.sel[0]) and g.sel[0].side==0 else null
	if s==null:
		for h in g.all_ships():
			if h.side==0 and h.cls=="scout":
				s=h
	s=g.wd.real(s)
	if s==null:
		return
	if s.ar!=g.view:
		g.wd.look(s.ar)
	s.way=[]
	s.piloted=true
	s.goal=null
	s.tgt=null
	s.order="idle"
	s.bank=0.0
	g.pilot=s
	g.throttle=.45
	g.lock=null
	pin=null
	goal=null
	run=null
	var z=s.global_transform.basis.orthonormalized().z
	ay=atan2(z.x,z.z)
	ap=asin(clampf(z.y,-.95,.95))
	av=Vector2.ZERO
	g.pcam=s.global_transform.basis.orthonormalized()
	trail=[[],[]]
	tank=100.0
	spec_t=0.0
	g.hud.refresh()
	g.hud.toast("Flying "+s.title+". Look where you want to go and she follows. F leaves, and Esc shows every key.","9fd8ff")
	rings_up()

func leave():
	Input.mouse_mode=Input.MOUSE_MODE_HIDDEN if g.pad.on else Input.MOUSE_MODE_VISIBLE
	var p=g.pilot
	if p and is_instance_valid(p):
		p.piloted=false
		p.home=p.position
		p.order="idle"
		p.mi.rotation=Vector3.ZERO
		g.pilot=null
		g.focus(p)
		g.follow=null
		g.cd=14.0
		g.cd_g=26.0
	g.pilot=null
	g.lock=null
	run=null
	rings_down()
	if ribbon!=null:
		ribbon.visible=false
	g.hud.refresh()

func held():
	return g.hud.menu_n!=null or g.ev!=null or not g.started

func input(e):
	# returns true when the key was for us
	if g.pilot==null or held():
		return false
	if e is InputEventMouseMotion:
		mouse+=e.relative
		return true
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_A, KEY_D:
				if tapk==e.keycode and g.T-tapt<.28:
					dodge(1.0 if e.keycode==KEY_A else -1.0)
				tapk=e.keycode
				tapt=g.T
			KEY_Q:
				dodge(-1.0 if g.pad.down(KEY_D) else 1.0)
				return true
			KEY_E:
				special()
				return true
			KEY_T:
				next_target()
				return true
			KEY_V:
				view=(view+1)%3
				return true
			KEY_G:
				autopilot()
				return true
	return false

func dodge(d):
	if roll_t<2.4:
		return
	roll_t=0.0
	roll_d=d
	var p=g.pilot
	p.vel+=p.global_basis.orthonormalized().x*d*lerpf(30.0,11.0,heavy())
	g.play("warp")

func safe():
	# for a moment after a dodge most things miss
	return roll_t<.6

func foes(r):
	var p=g.pilot.position
	var l=[]
	for o in g.ships+g.cities:
		if g.hostile(0,o.side if o is Ship else o.owner_id) and o.hp>0 and not (o is Ship and o.cloak):
			if o.position.distance_to(p)<r+(o.radius() if o is City else 0.0):
				l.append(o)
	return l

func next_target():
	var l=foes(220.0)
	if l.is_empty():
		pin=null
		return g.hud.toast("Nothing to aim at.","9fd8ff")
	var a=aim()
	var p=g.pilot.position
	l.sort_custom(func(x,y): return (x.position-p).normalized().dot(a)>(y.position-p).normalized().dot(a))
	var i=l.find(pin)
	pin=l[(i+1)%l.size()]
	g.play("select")

func places():
	# everywhere worth pointing at
	var l=[]
	for q in g.portals:
		l.append({p=q.pos,n="Gate to "+Data.AREAS[q.to].name,c=Color(.55,.85,1),r=11.0})
	for s in g.signals:
		if s.seen and not s.done:
			l.append({p=s.pos,n=g.sig_name(s),c=Color(.78,.6,1),r=5.0})
	for c in g.cities:
		if c.owner_id==0:
			l.append({p=c.position,n=c.title,c=Color(.95,.78,.5),r=c.radius()})
	for w in g.sv.wrecks:
		if w.parts.size()>0 or w.big:
			l.append({p=w.pos,n=g.sv.name_of(w),c=Color(.85,.72,.55),r=5.0})
	for q in g.st.nodes:
		l.append({p=q.p,n=g.st.name_of(q),c=Color(1,.85,.62),r=q.r})
	for q in g.nb.nodes: l.append({p=q.p,n=Stories.NEAR[q.i].built,c=Color(1,.85,.62),r=q.r})
	if run==null:
		l.append({p=course(g.view)[0],n="The %s Run"%Data.AREAS[g.view].name,c=Color(.45,1,.8),r=6.0})
	return l

func pointed():
	var a=aim()
	var p=g.pilot.position
	var b=null
	var bd=.975
	for q in places():
		var to=q.p-p
		var d=to.normalized().dot(a)
		if d>bd and to.length()>q.r+6.0:
			bd=d
			b=q
	return b

func autopilot():
	if goal!=null:
		goal=null
		return g.hud.toast("You have the controls.","9fd8ff")
	goal=pointed()
	if goal==null:
		return g.hud.toast("Look at a place first, then press G and she'll take herself there.","9fd8ff")
	g.hud.toast("Flying herself to %s. Press G or touch the throttle to take over."%goal.n,"9fd8ff")
	g.play("order")

func tick(dt):
	var p=g.pilot
	if p.get_meta("frz",0.0)>g.T: p.vel*=.92; p.position+=p.vel*dt; mouse=Vector2.ZERO; return
	var d=Data.SHIP[p.cls]
	var hv=heavy()
	roll_t+=dt
	spec_t=maxf(0.0,spec_t-dt)
	burst=maxf(0.0,burst-dt)
	scan=maxf(0.0,scan-dt)
	# ---- looking
	g.aimz=lerpf(g.aimz,1.0 if (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or g.pad.aims()) and not held() else 0.0,1.0-exp(-dt*9.0))
	var sens=.0022*g.op.v.mouse*(1.0-.55*g.aimz)
	if g.hud.test_mouse!=null:
		mouse+=g.hud.test_mouse*dt*700.0
	ay-=mouse.x*sens
	ap-=mouse.y*sens*(-1.0 if g.op.v.flip else 1.0)
	mouse=Vector2.ZERO
	# ---- throttle
	var typed=false
	if g.pad.down(KEY_W):
		g.throttle=minf(1.0,g.throttle+dt*1.5)
		typed=true
	if g.pad.down(KEY_S):
		g.throttle=maxf(-.4,g.throttle-dt*1.8)
		typed=true
	if g.pad.down(KEY_X):
		g.throttle=0.0
		typed=true
	var js=g.pad.ls() if g.pad.flying() and not held() else Vector2.ZERO
	if absf(js.y)>.05:
		g.throttle=clampf(g.throttle-js.y*dt*1.7,-.4,1.0)
		typed=typed or absf(js.y)>.3
	if typed:
		goal=null
	var cruise=1.0
	if goal!=null:
		var to=goal.p-p.position
		var dist=to.length()-goal.r-p.size()
		if dist<5.0:
			g.throttle=0.0
			g.hud.toast("Here we are: %s."%goal.n,"9fd8ff")
			goal=null
		else:
			to=to.normalized()
			# round anything that's in the way
			for c in g.cities:
				var oc=c.position-p.position
				var al=oc.dot(to)
				if al>0.0 and al<dist and (p.position+to*al).distance_to(c.position)<c.radius()+p.size()+4.0:
					to=(to+(p.position+to*al-c.position).normalized()*.9+Vector3(0,.12,0)).normalized()
			var k=1.0-exp(-dt*2.2)
			ay=lerp_angle(ay,atan2(to.x,to.z),k)
			ap=lerpf(ap,asin(clampf(to.y,-1.0,1.0)),k)
			g.throttle=clampf(dist/30.0,.25,1.0)
			if dist>50.0 and foes(130.0).is_empty():
				cruise=2.6
	ap=clampf(ap,-1.35,1.35)
	# ---- turning: she chases where you look, and has weight
	var b=p.global_transform.basis.orthonormalized()
	var a=aim()
	var yaw=atan2(b.z.x,b.z.z)
	var pit=asin(clampf(b.z.y,-1.0,1.0))
	var ey=wrapf(ay-yaw,-PI,PI)
	var ep=ap-pit
	var boost=g.pad.down(KEY_SHIFT) and tank>0.0 and not hot and not held()
	var rate=d.turn*1.45*p.turnk*lerpf(1.0,.72,clampf(absf(g.throttle),0.0,1.0))*(.75 if boost else 1.0)
	var want=Vector2(clampf(ey*3.4,-rate,rate),clampf(ep*3.4,-rate*.8,rate*.8))
	av=av.lerp(want,1.0-exp(-dt*lerpf(9.0,2.6,hv)))
	yaw+=av.x*dt
	pit=clampf(pit+av.y*dt,-1.37,1.37)
	var z=Vector3(sin(yaw)*cos(pit),sin(pit),cos(yaw)*cos(pit))
	var x=Vector3.UP.cross(z).normalized()
	b=Basis(x,z.cross(x),z)
	p.global_transform.basis=b
	# ---- moving
	if boost:
		tank=maxf(0.0,tank-dt*26.0)
		if tank<=0.0:
			hot=true
	else:
		tank=minf(100.0,tank+dt*(15.0+12.0*g.gr.v("fly")))
		if tank>30.0:
			hot=false
	var st=Vector3.ZERO
	if not held():
		if g.pad.down(KEY_A):
			st+=b.x
		if g.pad.down(KEY_D):
			st-=b.x
		if g.pad.down(KEY_SPACE):
			st+=Vector3.UP
		if g.pad.down(KEY_C):
			st-=Vector3.UP
	st-=b.x*js.x
	var sp=top()
	var go=z*sp*g.throttle*(2.3 if boost else cruise)+st*sp*.6
	if boost and g.throttle<.5:
		go=z*sp*2.0+st*sp*.6
	var grip=lerpf(2.8,1.1,hv)
	if g.pad.down(KEY_Z):
		grip=.12            # let her slide
	if roll_t<.35:
		grip*=.35
	p.vel=p.vel.lerp(go,1.0-exp(-dt*grip))
	p.position+=p.vel*dt
	p.thrust=lerpf(p.thrust,clampf(absf(g.throttle)+(.8 if boost else .5*(cruise-1.0)),.08,2.0),1.0-exp(-dt*6.0))
	fovk=lerpf(fovk,1.0 if boost else .6*(cruise-1.0)/1.6,1.0-exp(-dt*3.5))
	# ---- leaning into it
	p.bank=lerpf(p.bank,clampf(-av.x/maxf(.3,rate)*lerpf(.95,.28,hv)+(b.x.dot(st))*-.18,-1.1,1.1),1.0-exp(-dt*lerpf(7.0,2.5,hv)))
	var spin=0.0
	if roll_t<.55:
		var k=roll_t/.55
		spin=-roll_d*TAU*(k*k*(3.0-2.0*k))*(1.0 if hv<.7 else .08*sin(k*PI))
	p.mi.rotation=Vector3(lerpf(p.mi.rotation.x,-av.y*.10,1.0-exp(-dt*5.0)),0.0,p.bank+spin)
	touch(p)
	g.pturn=Vector2(av.x,-av.y)/maxf(.3,rate)
	target(a,d)
	shoot(dt,p,d,a,b)
	if not p.position.is_finite():
		p.position=g.seat().position+Vector3(0,20,0)
		p.vel=Vector3.ZERO
	course_tick(dt,p)

func top():
	var p=g.pilot
	return Data.SHIP[p.cls].spd*SPEED*Data.SPV*p.spdk*(1.0+g.cf("iona",.04)+g.gr.v("fly"))*g.fm("fly")

func touch(p):
	# glass and rock don't give way
	for c in g.cities:
		bump(p,c)
	for s in g.signals:
		if s.node is City and not s.done:
			bump(p,s.node)
	var ph=g.rx.push(p.position,p.size()*.30)
	if ph.length()>.001:
		var s0=p.vel.length()
		p.position+=ph
		p.vel=p.vel.slide(ph.normalized())*.8
		if s0>9.0 and g.T-g.bump>.6:
			g.bump=g.T
			g.shake=minf(1.0,g.shake+s0*.02)
			g.play("hit")
			g.hurt(p,p.maxhp*.003*s0,null)

func bump(p,c):
	var o=p.position-c.position
	var r=c.radius()+p.size()*.35
	if o.length()<r:
		p.position=c.position+o.normalized()*r
		p.vel=p.vel.slide(o.normalized())

func lead(t):
	# where to shoot so that it meets them
	var p=g.pilot.position
	var v=t.vel if t is Ship else Vector3.ZERO
	var tm=t.position.distance_to(p)/120.0
	tm=(t.position+v*tm).distance_to(p)/120.0
	return t.position+v*tm

func target(a,d):
	var p=g.pilot.position
	var rng=maxf(30.0,d.rng)
	if pin!=null and (not is_instance_valid(pin) or pin.hp<=0 or pin.position.distance_to(p)>260.0):
		pin=null
	var bst=pin
	if bst==null:
		var bd=.86
		for o in foes(rng*3.2):
			var to=o.position-p
			var c=to.normalized().dot(a)+(.03 if is_instance_valid(g.lock) and o==g.lock else 0.0)-(.06 if o is City else 0.0)
			if c>bd:
				bd=c
				bst=o
	g.lock=bst
	g.lock_on=false
	if bst!=null:
		var r=bst.radius() if bst is City else bst.size()*.5
		g.lock_on=bst.position.distance_to(p)<rng*1.9+r and (lead(bst)-p).normalized().dot(a)>cos(.055+atan(r/maxf(1.0,bst.position.distance_to(p))))

func guns_on():
	return g.pilot.global_basis.orthonormalized().z.dot(aim())>REACH.get(g.pilot.cls,.80)

func shoot(dt,p,d,a,b):
	p.cd-=dt
	if g.T-p.hitT>5.0:
		p.sh=minf(p.maxsh,p.sh+p.maxsh*.05*dt)
	if held() or p.cd>0.0 or not (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or g.pad.fire() or g.hud.test_fire):
		return
	if mine(p,a,d):
		return
	if d.dmg<=0 or not guns_on():
		return
	p.cd=d.cd*(.5 if burst>0.0 else 1.0)
	var n=Data.SHOTS.get(p.cls,1)
	var dm=d.dmg*p.dmgk*1.15*(1.0+g.gr.v("d_pilot"))*g.fm("fly")/n
	if p.cls=="lancer" or p.cls=="monitor":
		if g.lock!=null and g.lock.position.distance_to(p.position)<d.rng*2.0:
			for i in n:
				g.fire(p,g.lock,dm*1.1*g.gunk(p,g.lock),i)
		else:
			p.cd=.3
		return
	for i in n:
		bolt(p,b,a,dm,i,n)
	g.shake=minf(1.0,g.shake+.02+.05*heavy())
	g.play("cannon" if p.size()>6.5 else "laser")

func bolt(p,b,a,dm,i,n):
	var sz=p.size()
	var off=(i-(n-1)*.5)*sz*.16
	var o=p.position+b.z*sz*.42+b.x*off
	# everything meets at whatever you're pointing at
	var far=80.0
	var to=p.position+a*far
	if g.lock_on and is_instance_valid(g.lock):
		to=lead(g.lock)
	g.bolts.append({p=o,v=(to-o).normalized()*120.0+p.vel*.25,l=maxf(.5,Data.SHIP[p.cls].rng*1.9/120.0),t=null,fr=true,d=dm,s=p,k=clampf(sz/8.0,.45,2.0),c=g.GUNC.get(p.get_meta("gun",""),Color(1.0,.72,.3,1) if sz>6.0 else Color(.4,.75,1.0,1))})

func strike(b,dt):
	# a free bolt: does it meet anything on the way?
	if not is_instance_valid(b.s):
		return false
	var v=b.v*dt
	var L=v.length()
	var u=v/maxf(L,.0001)
	for o in g.ships+g.cities:
		if o.hp<=0 or not g.hostile(0,o.side if o is Ship else o.owner_id):
			continue
		if o is Ship and o.cloak:
			continue
		var r=o.radius() if o is City else o.size()*.36+.7
		var q=o.position-b.p
		if q.length()>r+L+1.0:
			continue
		var near=b.p+u*clampf(q.dot(u),0.0,L)
		if near.distance_to(o.position)<r:
			b.p=near
			g.hurt(o,b.d*(g.gunk(b.s,o) if o is Ship or o is City else 1.0),b.s)
			return true
	return false

func mine(p,a,d):
	# point at a rock and hold the trigger
	if g.lock_on:
		return false
	var R=46.0+p.size()
	var bst=null
	var bd=.955
	for q in g.deps:
		var to=q.pos-p.position
		if to.length()<R and to.normalized().dot(a)>bd:
			bd=to.normalized().dot(a)
			bst=q
	for q in g.rx.near(p.position+a*24.0,32.0):
		var to=q.p-p.position
		if to.normalized().dot(a)>bd:
			bd=to.normalized().dot(a)
			bst=q
	if bst==null:
		return false
	p.cd=.45 if not p.cls in Data.MINERS else .25
	var v=g.take(bst,2.4*Data.PAY[g.tier_()]*(2.0 if p.cls in Data.MINERS else 1.0)*(1.0+g.hg.wfx(p,"mine")))
	g.res[bst.k]+=v
	var at=g.dep_pos(bst)
	g.hud.float_text(at,"+%.1f %s"%[v,Data.RNAME[bst.k].to_lower()],Color(Data.RCOL[bst.k]))
	var b=p.global_basis.orthonormalized()
	for i in 2:
		var o=p.position+b.z*p.size()*.42+b.x*(i-.5)*p.size()*.2
		g.bolts.append({p=o,v=(at-o).normalized()*120.0,l=o.distance_to(at)/120.0,t=null,d=0,s=p,k=.45,c=Color(1,.8,.35,1)})
	g.play("laser")
	return true

func special():
	var p=g.pilot
	if spec_t>0.0 or held():
		return
	var d=Data.SHIP[p.cls]
	var dm=d.dmg*p.dmgk*(1.0+g.gr.v("d_pilot"))*g.fm("fly")
	var L=foes(maxf(40.0,d.rng*1.7))
	var t=g.lock if g.lock!=null and is_instance_valid(g.lock) else null
	match p.cls:
		"scout", "lancer":
			if t==null:
				return g.hud.toast("Point at something first.","ff9a7a")
			var n=4+2*p.stage if p.cls=="scout" else 6
			for i in n:
				var b=p.global_basis.orthonormalized()
				var o=p.position+b.x*(i-(n-1)*.5)*p.size()*.12+b.y*p.size()*.12
				g.bolts.append({p=o,v=(b.z*.6+b.x*(i-(n-1)*.5)*.22+b.y*.5).normalized()*38.0,l=o.distance_to(t.position)/38.0*1.5+.5,t=t,d=dm*(1.7 if p.cls=="scout" else .6),s=p,k=1.5,h=38.0,c=Color(1.0,.85,.5,1)})
			g.play("cannon")
		"dart":
			burst=4.0
			tank=100.0
			hot=false
			g.play("good")
		"corvette":
			g.ring(p.position,30.0)
			g.play("bigboom")
			for o in L:
				if o is Ship and o.position.distance_to(p.position)<32.0+o.size()*.5:
					g.hurt(o,dm*(5.0 if o.size()<6.5 else 2.2),p)
		"frigate", "destroyer":
			if L.is_empty():
				return g.hud.toast("Nothing in range.","ff9a7a")
			for i in 14:
				g.fire(p,L[i%L.size()],dm*.55,i%3)
		"monitor":
			if t==null:
				return g.hud.toast("Point at something first.","ff9a7a")
			for i in 2:
				g.fire(p,t,dm*1.2,i)
		"cruiser", "flagship":
			if t==null:
				return g.hud.toast("Point at something first.","ff9a7a")
			for i in 18:
				g.fire(p,t,dm*.38,i%4)
		"carrier":
			p.tgt=t
			p.bayt=0.0
			for i in 4:
				p.bayt=0.0
				g.launch_bay(p,1.0)
			p.tgt=null
		"tender":
			g.ring(p.position,60.0)
			g.play("good")
			for s in g.ships:
				if s.side==0 and s.position.distance_to(p.position)<64.0:
					s.hp=minf(s.maxhp,s.hp+s.maxhp*.18)
		_:
			scan=6.0
			g.ring(p.position,90.0)
			g.play("sonar")
			var n=0
			for s in g.signals:
				if not s.seen and s.pos.distance_to(p.position)<340.0:
					s.seen=true
					n+=1
			g.hud.toast("Something out there: %d new."%n if n>0 else "Nothing new nearby. Rocks with something inside are marked.","9fd8ff")
	spec_t=SPEC[p.cls][1]*(1.0-g.hg.wfx(p,"spec"))
	g.shake=minf(1.0,g.shake+.15)

# ------------------------------------------------------------ camera, trails
func camera(dt):
	var p=g.pilot
	var z=maxf(5.2,p.size()*1.75)
	var a=aim()
	var x=Vector3.UP.cross(a).normalized()
	var b=Basis(x,a.cross(x),a)
	g.pcam=g.pcam.slerp(b,1.0-exp(-dt*14.0)).orthonormalized()
	g.pdist=lerpf(g.pdist,1.0+.10*p.thrust+.16*fovk-.22*g.aimz,1.0-exp(-dt*3.0))
	var C=g.pcam
	var at
	if view==2:
		at=p.position+p.global_basis.orthonormalized().z*p.size()*.50+p.global_basis.orthonormalized().y*p.size()*.14
	else:
		# sit behind where you look, pulled a little towards her tail so you see her swing
		var tail=(C.z*.72+p.global_basis.orthonormalized().z*.28).normalized()
		var k=z*g.pdist*(1.0 if view==0 else .68)
		at=p.position-tail*k+C.y*z*(.21 if view==0 else .15)
	p.mi.visible=view!=2
	for c in g.cities:
		# never end up inside someone's city
		var o=at-c.position
		var r=c.radius()+.6
		if o.length()<r:
			at=c.position+o.normalized()*r
	g.cam.global_transform=Transform3D(C.rotated(C.y,PI),at)
	g.cam.fov=lerpf(g.cam.fov,54.0+14.0*fovk-g.aimz*24.0,1.0-exp(-dt*5.0))
	if fovk>.5:
		g.shake=maxf(g.shake,.05)
	g.ct=p.position
	g.ct_g=g.ct
	var cap=not held() and DisplayServer.get_name()!="headless" and g.get_window().has_focus()
	var m=Input.MOUSE_MODE_HIDDEN if g.pad.on else Input.MOUSE_MODE_CAPTURED if cap else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode!=m:
		Input.mouse_mode=m
	trails()

func trails():
	if ribbon==null:
		rmesh=ImmediateMesh.new()
		ribbon=MeshInstance3D.new()
		ribbon.mesh=rmesh
		ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ribbon.custom_aabb=AABB(Vector3.ONE*-1e5,Vector3.ONE*2e5)
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		m.vertex_color_use_as_albedo=true
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		ribbon.material_override=m
		g.add_child(ribbon)
	ribbon.visible=view!=2
	var p=g.pilot
	var B=p.mi.global_transform.basis.orthonormalized()
	var s=p.size()
	var w=s*.008*(1.0+.9*fovk)
	rmesh.clear_surfaces()
	for k in 2:
		var t=trail[k]
		var q=p.position+B.x*(k*2-1)*s*.19-B.z*s*.46
		if t.is_empty() or t[0].distance_to(q)>.35:
			t.push_front(q)
		if t.size()>54:
			t.pop_back()
		if t.size()<3:
			continue
		rmesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in t.size():
			var c=q if i==0 else t[i]
			var dr=(t[maxi(0,i-1)]-t[mini(t.size()-1,i+1)]).normalized()
			var sd=dr.cross((g.cam.global_position-c).normalized()).normalized()*w*(1.0-.7*i/t.size())
			var al=pow(1.0-float(i)/t.size(),1.6)*clampf((g.cam.global_position.distance_to(c)-s*.7)/s,0.0,1.0)*clampf(p.vel.length()/30.0,0.0,1.0)*(.22+.30*fovk)
			rmesh.surface_set_color(Color(.45,.7,1.0,al))
			rmesh.surface_add_vertex(c+sd)
			rmesh.surface_set_color(Color(.45,.7,1.0,al))
			rmesh.surface_add_vertex(c-sd)
		rmesh.surface_end()

# ------------------------------------------------------------ ring courses
var cc={}
func course(a):
	if cc.has(a):
		return cc[a]
	var r=RandomNumberGenerator.new()
	r.seed=a*771+19
	var l=[]
	var R=92.0*Data.SP*.8
	var ph=r.randf()*TAU
	var n=13
	for i in n:
		var t=ph+TAU*i/n
		var rr=R*(1.0+.42*sin(t*3.0+ph)+r.randf_range(-.10,.10))
		l.append(Vector3(cos(t)*rr,sin(t*2.0+ph)*26.0*Data.SP*.8+r.randf_range(-7,7),sin(t)*rr))
	cc[a]=l
	return l

func length(a):
	var l=course(a)
	var s=0.0
	for i in l.size():
		s+=l[i].distance_to(l[(i+1)%l.size()])
	return s

func medals(a):
	# gold is a quick ship flown well
	var L=length(a)
	return [L/36.0,L/28.0,L/20.0]

func rings_up():
	rings_down()
	if ring_mat.is_empty():
		for c in [Color(1.0,.75,.35),Color(.35,1.0,.75),Color(.45,.6,.9)]:
			var m=StandardMaterial3D.new()
			m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color=Color(c.r*1.6,c.g*1.6,c.b*1.6,.85)
			ring_mat.append(m)
		ring_mat[2].albedo_color.a=.22
	ring_a=g.view
	var l=course(ring_a)
	for i in l.size():
		var n=Node3D.new()
		var t=TorusMesh.new()
		t.inner_radius=7.6
		t.outer_radius=8.0
		t.rings=48
		t.ring_segments=6
		var q=MeshInstance3D.new()
		q.mesh=t
		q.rotation.x=PI/2
		q.material_override=ring_mat[2]
		q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(q)
		g.net.add_child(n)
		n.position=l[i]
		# clear of any glass that has been built here since
		for c in g.cities:
			var o=n.position-c.position
			if o.length()<c.radius()+11.0:
				n.position=c.position+(o.normalized() if o.length()>.1 else Vector3.UP)*(c.radius()+11.0)
		rings.append(n)
	for i in rings.size():
		var f=rings[(i+1)%rings.size()].position-rings[posmod(i-1,rings.size())].position
		rings[i].basis=Basis.looking_at(f.normalized(),Vector3.UP)
	paint()

func rings_down():
	for n in rings:
		if is_instance_valid(n):
			n.queue_free()
	rings=[]

func paint():
	for i in rings.size():
		var on=i==0 if run==null else i==run.i%rings.size()
		rings[i].visible=run!=null or i==0
		rings[i].get_child(0).material_override=ring_mat[1 if on and run==null else 0 if on else 2]

func course_tick(dt,p):
	if ring_a!=g.view or rings.is_empty():
		run=null
		rings_up()
		return
	if run!=null:
		run.t+=dt
		if run.t>240.0:
			run=null
			paint()
			g.hud.toast("The Run closes without you. Fly through the green ring to start again.","9fd8ff")
			return
	var i=0 if run==null else run.i%rings.size()
	var n=rings[i]
	var o=p.position-n.position
	if o.length()>11.0 or absf(o.dot(n.basis.z))>maxf(1.5,p.vel.length()*dt*1.5):
		return
	if o.length()>9.0:
		return
	g.play("good" if run==null or run.i%4==0 else "select")
	g.ring(n.position,12.0)
	if run==null:
		run={i=1,t=0.0}
		g.hud.toast("Go! Round the rings and back to where you started.","9fffd8")
	elif run.i==rings.size():
		finish(run.t)
		run=null
	else:
		run.i+=1
		tank=minf(100.0,tank+9.0)
	paint()

func finish(t):
	var a=ring_a
	var md=medals(a)
	var had=best.get(str(a),9e9)
	var old=3
	var got=3
	for i in 3:
		if had<=md[i] and old==3:
			old=i
		if t<=md[i] and got==3:
			got=i
	if t<had:
		best[str(a)]=snappedf(t,.1)
	var say="%.1f seconds round the %s Run."%[t,Data.AREAS[a].name]
	if got<3:
		say+=" "+["Gold.","Silver.","Bronze."][got]
	if got<old:
		var pay=int([900,500,260][got]*Data.PAY[g.tier_()])
		g.res.cr+=pay
		say+=" +%d credits from everyone who bet on you."%pay
		if got==0:
			g.hg.found(g.hg.roll(g.hg.drop_tier(),.35),"First prize")
	elif t<had:
		say+=" Your best yet."
	g.gr.gain("iona",10 if got<3 else 4)
	g.notify(say,"9fffd8")
	g.play("victory" if got<old else "good")

func dump():
	return best

func undump(d):
	best=d if d is Dictionary else {}
	run=null
