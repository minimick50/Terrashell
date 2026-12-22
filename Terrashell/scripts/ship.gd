class_name Ship extends Node3D
var cls="scout"
var side=0
var hp=1.0
var maxhp=1.0
var sh=1.0
var maxsh=1.0
var vel=Vector3.ZERO
var goal=null
var tgt=null
var order="idle"
var cd=0.0
var think=0.0
var wary=0.0
var ar=0
var way=[]
var fin=null
var duty={}
var rk_=null
var blen=0.0
var song=""
var stage=0
var kit=""
var guns=[]
var dressed=[]
var bellr=1.0
var sel=false
var group=0
var piloted=false
var thrust=0.0
var home=Vector3.ZERO
var sep=Vector3.ZERO
var guard=null
var title=""
var lod=-1
var plumes=[]
var mi:MeshInstance3D
var bank=0.0
var dmgk=1.0
var spdk=1.0
var hitT=0.0
var route=[]
var off=Vector3.ZERO
var load=0.0
var lk="ore"
var dep=null
var beam=null
var say_=false
var fire_=null
var nav=[]
var hush=false
var tr=-1
var sig=null
var ret=null
var docked=false
var fl=0.0
var parts=[]
var fx={}
var crew=0
var cacc=0.0
var officer=""
var boss=null
var role=""
var vis=1.0
var res=1.0
var cloak=false
var loot=null
var local=false
var wk=null
var hold={}
var hpart=[]
var strip=null
var dk=1.0
var rngk=1.0
var turnk=1.0
var drone=null
var bayt=0.0
var road=null
var shot=null
var nm=""
var xp=0.0
var rk=0
var kl=0
static var mats={}
static var pm:CylinderMesh
static var pmat={}
func D():
	return Data.SHIP[cls]
func length():
	return blen if blen>0.0 else Data.WAY[stage] if cls=="scout" else Data.LEN[cls]
func size():
	return length()*Data.SS*vis
func rng():
	return D().rng*rngk
const RED=["fighter","corvette","frigate","cruiser","flagship","dart","lancer","destroyer","monitor","carrier"]
var body=""
const HM=["core","corvette","cruiser","fighter","flagship","frigate","gun","node"]
func pre():
	return body if body!="" else "h_"+cls if hush and cls in HM else "s_"+Data.ALIAS[cls][0] if Data.ALIAS.has(cls) else "s_way%d"%(stage+1) if cls=="scout" else ("n_" if side!=0 and side!=3 and cls in RED else "s_")+cls
func setup(c,s,st=0):
	cls=c
	side=s
	stage=st
	var key="r" if s in [1,2] else "b" if s==0 else "c"
	if not mats.has(key):
		mats[key]=City.city_mat()
		mats[key].set_shader_parameter("tscale",.3)
		mats[key].set_shader_parameter("gain",1.05)
	if pm==null:
		pm=CylinderMesh.new()
		pm.top_radius=1.0
		pm.bottom_radius=.12
		pm.height=1.0
		pm.radial_segments=12
		pm.rings=6
		pm.cap_top=false
		pm.cap_bottom=false
	if not pmat.has(key):
		pmat[key]=ShaderMaterial.new()
		pmat[key].shader=load("res://shaders/plume.gdshader")
		pmat[key].set_shader_parameter("col",Vector3(1.0,.22,.08) if key=="r" else Vector3(.22,.5,1.0))
		pmat[key].render_priority=1
	mi=MeshInstance3D.new()
	mi.material_override=mats[key] if not has_meta("paint") else painted(mats[key],get_meta("paint"))
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.scale=Vector3.ONE*Data.SS*(Data.ALIAS[cls][1] if Data.ALIAS.has(cls) else 1.0)
	add_child(mi)
	set_lod(1)
	if pre()=="b_cath":
		mi.rotation.y=-2.214
	for e in City.mesh(pre()+"_0").get_meta("info").paths:
		if e.name=="dome":
			glass(e)
		if e.name!="engine":
			continue
		var q=e.pts[0]
		var r=e.pts[1][0]
		var n=MeshInstance3D.new()
		n.mesh=plume_mesh()
		n.material_override=pmat[key]
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.scale=Vector3(r*.8,r*.8,r*9.0)
		n.position=Vector3(q[0],q[1],q[2])
		mi.add_child(n)
		plumes.append(n)
static var pcache={}
static func painted(base,hx):
	# your colours. the paint goes over the hull; lights and glass stay as they are
	if not pcache.has(hx):
		var m=base.duplicate()
		var c=Color(hx)
		m.set_shader_parameter("tint",Color(c.r*1.6,c.g*1.6,c.b*1.6))
		pcache[hx]=m
	return pcache[hx]
func repaint(hx):
	if hx=="":
		remove_meta("paint")
	else:
		set_meta("paint",hx)
	var key="b" if side==0 else "r" if side in [1,2] else "c"
	City.skin(mi,mats[key] if hx=="" else painted(mats[key],hx))
	hull_paint()
func hull_paint():
	if not City.std(mi.mesh):
		return
	var p=get_meta("paint","")
	var t=get_meta("trim","")
	mi.set_instance_shader_parameter("tint",Vector3.ONE)
	mi.set_instance_shader_parameter("paint",Color(p) if p!="" else Color(1,1,1,0))
	if p!="":
		mi.set_instance_shader_parameter("paint",Color(Color(p),.85))
	mi.set_instance_shader_parameter("trim",Color(Color(t),.85) if t!="" else Color(1,1,1,0))
func retrim(hx):
	# the fittings (guns, engines, modules) take their own colour
	if hx=="":
		remove_meta("trim")
	else:
		set_meta("trim",hx)
	for n in dressed:
		if is_instance_valid(n) and n.has_meta("q"):
			part_look(n,n.get_meta("q"),hx)
	hull_paint()
func remodel():
	# same ship, new hull
	mi.queue_free()
	plumes=[]
	nav=[]
	dressed=[]
	guns=[]
	kit=""
	lod=-1
	setup(cls,side,stage)
	mi.scale*=vis
func glass(e):
	var q=e.pts[0]
	var R=e.pts[1][0]
	for k in 2:
		var n=MeshInstance3D.new()
		n.mesh=City.sph[1]
		n.material_override=City.gmat[k]
		n.position=Vector3(q[0],q[1],q[2])
		n.scale=Vector3.ONE*R*.1035
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(n)
static var qmat={}
static func part_look(n,q,hx=""):
	# a part from the design pack keeps its own colours: a light wash of its quality colour, and your fittings colour over its trim
	if not City.std(n.mesh):
		n.material_override=qm(q) if hx=="" else painted(qm(q),hx)
		return
	n.material_override=null
	var c=Color(Hangar.QCOL[q])
	n.set_instance_shader_parameter("tint",Vector3.ONE.lerp(Vector3(c.r,c.g,c.b)*1.2,.22) if q!=1 else Vector3.ONE)
	var t=Color(hx) if hx!="" else Color(1,1,1)
	var a=.8 if hx!="" else 0.0
	n.set_instance_shader_parameter("paint",Color(t,a))
	n.set_instance_shader_parameter("trim",Color(t,a))
static func qm(q):
	# fitted parts glow a little in the colour of their quality
	if not qmat.has(q):
		var m=City.city_mat()
		m.set_shader_parameter("tscale",.5)
		m.set_shader_parameter("gain",1.1)
		var c=Color(Hangar.QCOL[q])
		m.set_shader_parameter("emit_tint",Vector3(c.r,c.g,c.b)*1.25 if q!=1 else Vector3.ONE)
		qmat[q]=m
	return qmat[q]
func add_part(nm,q,pos,rot,sc):
	var n=MeshInstance3D.new()
	n.mesh=City.mesh(nm+"_0")
	n.set_meta("m",nm)
	n.set_meta("q",q)
	part_look(n,q,get_meta("trim",""))
	n.position=pos
	n.rotation=rot
	n.scale=Vector3.ONE*sc
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_child(n)
	dressed.append(n)
	return n
func dome_spots():
	# where her Terrashells sit: the ones built into the hull first, then along her back
	var o=[]
	for e in City.mesh(pre()+"_0").get_meta("info").paths:
		if e.name=="dome":
			o.append([Vector3(e.pts[0][0],e.pts[0][1],e.pts[0][2]),e.pts[1][0],true])
	var c0=o[0][0] if o.size()>0 else Vector3(0,1,0)
	var r0=o[0][1] if o.size()>0 else 2.0
	var r=r0*.52
	for q in [[-1.45,-.38,.95],[1.45,-.38,.95],[-1.45,-.38,-1.0],[1.45,-.38,-1.0],[0,-.30,2.05]]:
		o.append([c0+Vector3(q[0]*r0,q[1]*r0,q[2]*r0),r,false])
	return o
# flat places on the newer hulls where a fitted part can sit, as parts of the hull's length: across, up, along, half width.
# first the deck, widest and highest first (a pair when it's off the middle), then the side for plating: up, out, along, half width
const MOUNT={
	corvette=[[[0,-0.007,0.091,0.036],[0.036,0.056,-0.127,0.027],[0,0.042,0.236,0.027],[0.082,-0.008,-0.309,0.027],[0.082,-0.011,-0.2,0.027],[0,-0.013,-0.364,0.027],[0.045,-0.014,0.182,0.027],[0.191,-0.069,-0.355,0.027]],[[-0.118,0.242,-0.191,0.027]]],
	dart=[[[0.155,-0.062,-0.164,0.045],[0.227,-0.062,-0.255,0.045],[0.227,-0.062,-0.355,0.045],[0.1,-0.062,-0.082,0.036],[0,-0.004,0.082,0.027],[0.3,-0.062,-0.309,0.027],[0.1,-0.065,-0.236,0.027],[0,0.02,-0.227,0.018]],[[-0.045,0.345,-0.364,0.027]]],
	lancer=[[[0,-0.045,-0.055,0.036],[0.173,-0.053,-0.282,0.036],[0.036,-0.044,-0.145,0.027],[0,-0.045,0.145,0.027],[0.045,0.037,0.045,0.018],[0.055,0.037,0.245,0.018],[0,0.035,0.227,0.018],[0,0.035,0.045,0.018]],[[-0.045,0.216,0.027,0.018]]],
	destroyer=[[[0,-0.028,-0.1,0.036],[0,0.001,-0.373,0.018],[0,-0.002,0.236,0.018],[0,-0.024,-0.009,0.018],[0,-0.024,0.082,0.018],[0,-0.025,0.318,0.018],[0,-0.027,0.155,0.018],[0,-0.028,-0.318,0.018]],[[-0.082,0.108,-0.182,0.018]]],
	frigate=[[[0,-0.054,0.009,0.045],[0,-0.054,0.118,0.045],[0.027,0.052,-0.282,0.018],[0,0.052,-0.218,0.018],[0,0.014,-0.373,0.018],[0,-0.006,0.264,0.018],[0.082,-0.013,0.382,0.018],[0.055,-0.017,0.345,0.018]],[[-0.073,0.098,-0.355,0.036]]],
	tender=[[[0.045,0.042,-0.255,0.027],[0,0.092,-0.345,0.018],[0,0.066,0.018,0.018],[0,0.062,-0.027,0.018],[0,0.042,0.236,0.018],[0,0.042,0.4,0.018],[0,0.041,0.309,0.018],[0.055,0.039,-0.045,0.018]],[[-0.027,0.094,-0.273,0.045]]],
	monitor=[[[0,0.061,0.045,0.045],[0,-0.032,-0.127,0.036],[0.073,-0.033,0.173,0.036],[0,0.088,0.473,0.027],[0.073,-0.033,-0.118,0.027],[0,0.082,0.409,0.018],[0,0.081,0.345,0.018],[0,0.077,0.3,0.018]],[[0.027,0.073,-0.036,0.027]]],
	cruiser=[[[0.064,-0.054,-0.373,0.027],[0,0.036,0.173,0.018],[0,-0.002,-0.273,0.018],[0,-0.007,-0.055,0.018],[0,-0.007,0.1,0.018],[0.064,-0.007,0.091,0.018],[0.027,-0.008,-0.318,0.018],[0.064,-0.042,0.236,0.018]],[[-0.1,0.126,-0.282,0.027]]],
	carrier=[[[0,-0.006,0.2,0.045],[0,-0.008,-0.055,0.045],[0,-0.008,-0.155,0.045],[0.045,-0.008,0.055,0.036],[0.064,-0.006,-0.218,0.027],[0.064,-0.008,0.145,0.027],[0.027,0.003,-0.336,0.018],[0,0,-0.255,0.018]],[[-0.082,0.056,-0.255,0.018]]],
	flagship=[[[0,0.039,0.145,0.027],[0.045,-0.014,-0.091,0.027],[0,0.045,0.255,0.018],[0,0.041,0.209,0.018],[0.055,-0.008,-0.291,0.018],[0,-0.008,-0.364,0.018],[0,-0.011,-0.291,0.018],[0,-0.012,-0.464,0.018]],[[-0.082,0.109,0.082,0.027]]],
	way1=[[[0,0.016,0.045,0.045],[0.145,-0.078,-0.227,0.036],[0.036,0.013,-0.245,0.027],[0.045,-0.019,-0.4,0.027],[0,0.055,0.145,0.018],[0.036,0.018,-0.336,0.018],[0,0.013,0.245,0.018],[0.064,0.013,-0.3,0.018]],[[0.064,0.011,-0.355,0.045]]],
	way2=[[[0,0.009,0.018,0.045],[0.045,0.009,-0.273,0.036],[0.045,0.009,0.091,0.027],[0.045,0.009,-0.355,0.027],[0,0.047,0.136,0.018],[0,0.035,0.245,0.018],[0,0.034,0.2,0.018],[0.164,0.033,-0.136,0.018]],[[0.064,0.008,-0.382,0.045]]],
	way3=[[[0.055,-0.027,-0.018,0.027],[0,0.029,0.045,0.018],[0,0.007,0.136,0.018],[0,-0.003,0.209,0.018],[0.164,-0.005,-0.145,0.018],[0.036,-0.019,-0.382,0.018],[0,-0.019,0.255,0.018],[0,-0.024,0.3,0.018]],[[0.027,0.007,-0.4,0.036]]]}
func mounts(slots):
	# where each slot's part sits on a newer hull: a list per slot of [place, size of the flat spot]
	var M=MOUNT.get(pre().trim_prefix("s_"))
	var o=[]
	if M==null:
		return null
	var L=length()
	var n=0
	var en=[]
	for e in City.mesh(pre()+"_0").get_meta("info").paths:
		if e.name=="engine" and e.pts[1][0]>L*.011:
			en.append([Vector3(e.pts[0][0],e.pts[0][1],e.pts[0][2]),e.pts[1][0]])
	for sl in ["guns","special","shield"]:
		for i in slots.size():
			if slots[i]!=sl or n>=M[0].size():
				continue
			var q=M[0][n]
			n+=1
			var l=[[Vector3(q[0],q[1],q[2])*L,q[3]*L]]
			if q[0]>.001:
				l.append([Vector3(-q[0],q[1],q[2])*L,q[3]*L])
			o.append([i,l])
	for i in slots.size():
		if slots[i]=="plate":
			var q=M[1][0]
			o.append([i,[[Vector3(q[1],q[0],q[2])*L,q[3]*L],[Vector3(-q[1],q[0],q[2])*L,q[3]*L]]])
		elif slots[i]=="engine":
			o.append([i,en])
	return o
func dress_std(slots):
	# the newer hulls come with guns and engines of their own; what you fit goes on top, where you can see it
	for n in dressed:
		if is_instance_valid(n):
			n.queue_free()
	dressed=[]
	guns=[]
	var M=mounts(slots)
	if M==null:
		return
	var L=length()
	for m in M:
		var i=m[0]
		var p=parts[i] if i<parts.size() else null
		if p==null:
			continue
		var nm_="x_"+p.k if p.q<4 or slots[i]!="special" else "x_relic"
		for q in m[1]:
			var at:Vector3=q[0]
			var r:float=q[1]
			var tk=.92+.06*p.t
			match slots[i]:
				"guns":
					guns.append(add_part(nm_,p.q,at,Vector3.ZERO,clampf(r*1.9,L*.044,L*.066)*tk))
				"special","shield":
					add_part(nm_,p.q,at,Vector3.ZERO,clampf(r*1.7,L*.036,L*.056)*tk)
				"plate":
					var s_=clampf(r*2.0,L*.046,L*.08)*tk
					add_part(nm_,p.q,at-Vector3(0,s_*.45,0),Vector3(0,0.0 if at.x>0 else PI,0),s_)
				"engine":
					var s_=r*1.12*tk
					add_part(nm_,p.q,at-Vector3(0,s_*.575,-r*.35),Vector3.ZERO,s_)
func dress_domes():
	for n in dressed:
		if is_instance_valid(n) and n.has_meta("dome"):
			n.queue_free()
	if cls!="scout" or side!=0 or City.std(mi.mesh):
		return
	var D=get_meta("domes",[])
	var S=dome_spots()
	for i in mini(D.size(),S.size()):
		var sp=S[i]
		var at=sp[0]
		var R=sp[1]
		if not sp[2]:
			var cy=CylinderMesh.new()
			cy.top_radius=R*.9
			cy.bottom_radius=R*.55
			cy.height=R*.9
			cy.radial_segments=18
			var base=MeshInstance3D.new()
			base.mesh=cy
			base.material_override=mats["b"]
			base.position=at-Vector3(0,R*.78,0)
			base.set_meta("dome",1)
			mi.add_child(base)
			dressed.append(base)
			for k in 2:
				var n=MeshInstance3D.new()
				n.mesh=City.sph[1]
				n.material_override=City.gmat[k]
				n.position=at
				n.scale=Vector3.ONE*R*.1035
				n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				n.set_meta("dome",1)
				mi.add_child(n)
				dressed.append(n)
		if D[i]=="":
			continue
		var c=MeshInstance3D.new()
		c.mesh=City.mesh(D[i]+"_2")
		City.skin(c,City.mvm(0))
		c.position=at-Vector3(0,R*.25,0)
		c.scale=Vector3.ONE*R*.088
		c.set_meta("dome",1)
		c.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(c)
		dressed.append(c)
func dress(slots):
	# put the parts she really carries on the outside, where you can see them
	var sig=str(parts.map(func(p): return [p.s,p.k,p.t,p.q] if p!=null else 0))+str(stage)+str(get_meta("domes",[]))
	if sig==kit:
		return
	if City.std(mi.mesh):
		kit=sig
		dress_std(slots)
		return
	kit=sig
	for n in dressed:
		if is_instance_valid(n):
			n.queue_free()
	dressed=[]
	guns=[]
	var info=City.mesh(pre()+"_0").get_meta("info").paths
	var H={}
	var E=[]
	for e in info:
		if e.name=="engine":
			E.append(e)
		else:
			H[e.name]=e.pts
	var L=length()
	var u=L*.064*Data.DRESS.get(cls,1.0)*(.72 if L>20 else 1.0)
	var gi=0
	var xi=0
	for i in slots.size():
		var p=parts[i] if i<parts.size() else null
		if slots[i]=="guns":
			if p!=null and H.has("hg%d"%gi):
				for q in H["hg%d"%gi]:
					var under=q[1]<0
					guns.append(add_part("x_"+p.k,p.q,Vector3(q[0],q[1],q[2]),Vector3(0,0,PI if under else 0.0),u*(.92+.10*p.t)))
			gi+=1
		elif slots[i]=="special":
			if p!=null and H.has("hx%d"%xi):
				for q in H["hx%d"%xi]:
					add_part("x_"+p.k if p.q<4 else "x_relic",p.q,Vector3(q[0],q[1],q[2]),Vector3(0,0,PI if q[1]<0 else 0.0),u*(1.0+.07*p.t))
			xi+=1
		elif p==null:
			continue
		elif slots[i]=="shield" and H.has("hs"):
			for q in H.hs:
				add_part("x_"+p.k,p.q,Vector3(q[0],q[1],q[2]),Vector3(0,0,-PI/2 if q[0]>0 else PI/2),u*(.85+.08*p.t))
		elif slots[i]=="plate" and H.has("hp"):
			for q in H.hp:
				for sd in [1,-1]:
					add_part("x_"+p.k,p.q,Vector3(q[0]*sd,q[1],q[2]),Vector3(0,0.0 if sd>0 else PI,0),u*(1.25+.10*p.t))
		elif slots[i]=="engine":
			for e in E:
				var q=e.pts[0]
				var r=e.pts[1][0]
				if r>L*.011:
					add_part("x_"+p.k,p.q,Vector3(q[0],q[1],q[2]+r*.55),Vector3.ZERO,r*(.98+.03*p.t))
	dress_domes()
func aim_guns(dt):
	# turrets follow whatever she is shooting at
	var to=null
	if tgt!=null and is_instance_valid(tgt):
		to=tgt.position
	elif shot!=null and is_instance_valid(shot):
		to=shot.position
	var inv=mi.global_transform.affine_inverse() if to!=null else null
	for n in guns:
		if not is_instance_valid(n):
			continue
		var a=0.0
		if to!=null:
			var l=inv*(to+get_parent().position)-n.position
			a=atan2(l.x,l.z)
			if absf(n.rotation.z)>1.0:
				a=-a
		n.rotation.y=lerp_angle(n.rotation.y,a,min(1.0,dt*3.5))
static var _pl:ArrayMesh
static func plume_mesh():
	if _pl:
		return _pl
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N=12
	var K=6
	for j in K:
		for i in N:
			var q=[]
			for c in [[j,i],[j+1,i],[j+1,i+1],[j,i+1]]:
				var t=float(c[0])/K
				var a=TAU*c[1]/N
				q.append([Vector3(cos(a)*(1.0-t*.85),sin(a)*(1.0-t*.85),-t),Vector3(cos(a),sin(a),0)])
			for k in [0,1,2,0,2,3]:
				st.set_normal(q[k][1])
				st.add_vertex(q[k][0])
	_pl=st.commit()
	return _pl
func set_lod(l):
	if l==lod:
		return
	lod=l
	mi.mesh=City.far_mesh(pre()) if l==2 else City.mesh(pre()+"_"+str(l))
	City.skin(mi,mi.get_meta("om") if mi.has_meta("om") and mi.material_override==null else mi.material_override)
	hull_paint()
	for n in dressed:
		if is_instance_valid(n):
			n.visible=l<2 or n.has_meta("dome")
			if l<2 and not n.has_meta("dome"):
				n.mesh=City.mesh(n.get_meta("m")+"_"+str(l))
func full():
	return 104.0 if cls=="barge" else 52.0 if cls=="quarry" else 26.0
func stats(hk=1.0,sk=1.0):
	maxhp=D().hp*hk
	maxsh=D().sh*sk
func view(cam:Vector3):
	var s=size()/max(1.0,cam.distance_to(global_position))
	set_lod(0 if s>.05 else 1 if s>.014 else 2)
	if s>.03 and guns.size()>0:
		aim_guns(get_process_delta_time())
		visible=s>.0012 and not cloak
	mi.position.y=sin(Time.get_ticks_msec()*.0009+get_instance_id()%100)*.018*size()
	if nav.is_empty() and s>.03 and size()>1.5:
		for i in 2:
			var n=MeshInstance3D.new()
			n.mesh=City.nav_mesh(i)
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.position=Vector3((1 if i else -1)*length()*.11,length()*.03,-length()*.22)
			n.scale=Vector3.ONE*(.5+length()*.02)
			mi.add_child(n)
			nav.append(n)
	for i in nav.size():
		nav[i].visible=s>.02 and fmod(Time.get_ticks_msec()*.001+get_instance_id()%7*.2+i*.5,1.3)<.16
	var hurt_=hp<maxhp*.45 and s>.02 and hp>0
	if hurt_ and fire_==null:
		fire_=City.burn(size())
		add_child(fire_)
	if fire_:
		fire_.emitting=hurt_
	for p in plumes:
		p.set_instance_shader_parameter("thrust",thrust)
		p.visible=s>.004
func face(dir:Vector3,dt:float,rate:float):
	if dir.length_squared()<.0001:
		return
	dir=dir.normalized()
	var up=Vector3.UP if absf(dir.y)<.97 else Vector3.RIGHT
	var q=Basis.looking_at(-dir,up).get_rotation_quaternion()
	var cur=quaternion
	var a=cur.angle_to(q)
	if a>.0005:
		quaternion=cur.slerp(q,min(1.0,rate*dt/a*(min(1.0,a*2.0)+.1)))
	var yaw=signf((-basis.z).cross(-dir).y)*min(a,1.0)
	bank=lerpf(bank,clampf(-yaw*.7,-.6,.6) if size()<8 else 0.0,min(1,dt*3))
	mi.rotation.z=bank
func steer(dt):
	var d=D()
	var sp=d.spd*Data.SPV*spdk
	var want=Vector3.ZERO
	var aim=null
	# a hauler opens up once she's clear of traffic
	if cls in Data.FREIGHT and tgt==null and goal!=null:
		sp*=1.0+1.2*clampf((position.distance_to(goal)-30.0)/60.0,0.0,1.0)
	if tgt!=null and is_instance_valid(tgt) and d.dmg>0:
		var tp=tgt.position
		var to=tp-position
		var dist=to.length()
		var tr=tgt.radius() if tgt is City else tgt.size()*.4
		if cls in ["fighter","dart"]:
			if goal==null or position.distance_to(goal)<5.0:
				var a=randf()*TAU
				goal=tp+Vector3(cos(a),randf_range(-.4,.5),sin(a))*(tr+randf_range(9,20))
			want=goal-position
		else:
			var ring=d.rng*rngk*.7+tr
			if dist>ring:
				want=to
			else:
				aim=to.cross(Vector3.UP).normalized()+to.normalized()*.35
				want=aim*2.0
	elif goal!=null:
		want=goal-position
		if want.length()<1.2+size()*.3:
			want=Vector3.ZERO
	var dl=want.length()
	var v=want.normalized()*sp*clampf(dl/(size()*2.2+3.0),0.0,1.0) if dl>.01 else Vector3.ZERO
	v+=sep*sp*.5
	var fwd=basis.z
	face(aim if aim!=null else (v if v.length()>.4 else Vector3(fwd.x,0,fwd.z)),dt,d.turn*turnk)
	var al=clampf(fwd.dot(v.normalized())*.5+.5,.0,1.0) if v.length()>.1 else 1.0
	vel=vel.lerp(v*(.25+.75*al*al),min(1.0,dt*(1.6 if size()<6 else .7)))
	position+=vel*dt
	thrust=lerpf(thrust,clampf(vel.length()/sp*1.1,.08,1.0),min(1,dt*3))

