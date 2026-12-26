class_name City extends Node3D
# One bubble: baked city mesh with 3 detail levels, glass, smoke, traffic and walkers
var kind="home"; var level=1; var owner_id=0; var title=""; var parent_i=-1; var hp=500.0; var maxhp=500.0; var eff=1.0; var queue=[]; var dead=false; var light=1.0; var fire_cd=0.0; var id=0; var hit_t=0.0
var mi:MeshInstance3D; var g0:MeshInstance3D; var g1:MeshInstance3D; var lod=-1; var movers=[]; var smoke=[]; var props=[]; var pt=0.0; var mat:ShaderMaterial; var near=false; var grow=1.0; var gov={n="",t=""}; var mood=62.0; var extra=false; var form=0
static var cache={}; static var bias=1.0; static var plate:Texture2D; static var sph=[]; static var gmat=[]; static var bmat=[]; static var smoke_mat; static var smoke_mesh; static var mvmat={}; static var _nav=[]; static var _spk
# mesh, position, motion, speed or period, extra
const PROPS={
 home=[["clock",[0,4.3,0]],["mech2",[1.0,-3.59,5.6],"spin",.35],["p_blimp",[0,5.3,0],"orbit",.16,3.9],["spark",[-2.0,-2.4,5.3]],["spark",[-5.0,.5,2.7]],["drones",4]],
 farm=[["p_blades",[-6.4,.1,-.2],"spinz",1.1],["birds",6],["drones",2]],
 garden=[["birds",10],["lanterns",16],["p_blimp",[0,5.6,0],"orbit",.13,5.0],["mist",[0,-2.3,6.6]]],
 energy=[["p_bigring",[0,1.1,0],"ring",.8,1.5],["p_bigring",[0,1.1,0],"ring",-.6,-1.5],["spark",[5.1,-.1,0]],["spark",[-2.5,-.1,4.4]],["drones",3]],
 research=[["p_ring1",[0,-.7,3.7],"gyro",.9],["p_ring2",[0,-.7,3.7],"gyro",-1.5],["drones",5]],
 military=[["p_dish",[1.5,2.0,-2.8],"spin",.8],["drones",6]],
 mining=[["p_wheel",[5.42,-1.1,5.86],"wheel",1.2],["p_cart",[-1,-2.46,4.3],"slidez",9.0,2.0],["p_cart",[-1,-2.46,4.3],"slidez",9.0,-2.0],["drones",3]],
 shipyard=[["p_carriage",[0,4.6,-.7],"slidex",30.0,4.6],["spark",[-3.8,.3,.95]],["spark",[1.7,.3,.95]],["spark",[4.7,.3,.95]],["drones",5]],
 foundry=[["embers",[-1.2,0,1.0]],["spark",[4.2,-2.0,5.2]],["drones",3]],
 farm2=[["p_blades",[-.4,3.0,.25],"spinz",.9],["birds",9],["drones",2]],
 garden2=[["birds",12],["lanterns",20],["p_blimp",[0,5.6,0],"orbit",.12,5.2]],
 energy2=[["embers",[0,4.4,0]],["drones",5],["birds",3]],
 research2=[["p_ring2",[0,.9,0],"gyro",1.2],["spark",[0,.9,0]],["drones",6]],
 military2=[["p_dish",[-1.5,.9,-2.2],"spin",.7],["drones",8]],
 mining2=[["embers",[0,-2.2,0]],["p_cart",[4.6,-1.95,0],"slidez",10.0,1.4],["spark",[2.0,-2.0,2.4]],["drones",4]],
 shipyard2=[["spark",[1.6,-.2,1.0]],["spark",[-1.5,1.7,.8]],["spark",[4.4,-2.0,2.6]],["spark",[0,3.2,1.6]],["drones",7]],
 foundry2=[["embers",[-3.5,1.8,-2.6]],["embers",[0,1.8,-2.6]],["embers",[3.5,1.8,-2.6]],["spark",[0,-1.8,.8]],["drones",3]],
 ice2=[["snow",[0,4,0]],["mist",[1.2,-1.8,2.2]],["spark",[2.4,-1.4,2.0]],["drones",4]],
 ice=[["drones",5],["snow",[0,4,0]]],nemesis=[["drones",4]]}
func reform(f=-1):
	var w=1-form if f<0 else f; if w==form: return
	form=w; var nb=near; set_near(false); lod=-1; set_lod(1); if nb: set_near(true)
static func glass_on(n,bb):
	# a Terrashell round anything with life on it
	statics(); var c=bb.get_center(); var r=maxf(bb.size.x,bb.size.z)*.5*1.08
	for i in 2: var q=MeshInstance3D.new(); q.mesh=sph[1]; q.material_override=gmat[i]; q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.position=c; q.scale=Vector3.ONE*r/10.0; n.add_child(q)
func shape(): return kind+("2" if form==1 else "")
static func nav_mesh(i):
	if _nav.is_empty(): for k in 2: var q=QuadMesh.new(); q.size=Vector2(1,1); var m=ShaderMaterial.new(); m.shader=load("res://shaders/sprite.gdshader"); m.set_shader_parameter("col",Vector3(1,.12,.06) if k else Vector3(.1,1,.35)); m.set_shader_parameter("core",.2); q.material=m; _nav.append(q)
	return _nav[i]
static func parts(am,life,spread,v0,v1,grav,s0,s1,c0,c1,add_=true):
	var p=GPUParticles3D.new(); var m=ParticleProcessMaterial.new(); m.direction=Vector3.UP; m.spread=spread; m.initial_velocity_min=v0; m.initial_velocity_max=v1; m.gravity=grav; m.scale_min=s0; m.scale_max=s1; var g=GradientTexture1D.new(); var gr=Gradient.new(); gr.set_color(0,c0); gr.set_color(1,c1); g.gradient=gr; m.color_ramp=g; p.process_material=m; p.amount=am; p.lifetime=life; p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _spk==null: statics(); _spk=[]; for k in 2: var q=QuadMesh.new(); q.size=Vector2(1,1); var mt=smoke_mat.duplicate(); mt.proximity_fade_enabled=false; mt.billboard_keep_scale=true; if k==0: mt.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; mt.albedo_color=Color(1.5,1.5,1.5)
			;q.material=mt; _spk.append(q)
	p.draw_pass_1=_spk[0 if add_ else 1]; return p
static func burn(sz):
	var p=parts(34,1.1,35,.2*sz,.5*sz,Vector3(0,.1*sz,0),.04*sz,.13*sz,Color(.62,.2,.05,.42),Color(.12,.02,.01,0)); p.process_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.process_material.emission_box_extents=Vector3(.05,.05,.28)*sz; p.local_coords=false; return p
func add_prop(d,r):
	match d[0]:
		"clock": if level>=3 and owner_id==0: prop_node("v_clock",Vector3(d[1][0],d[1][1],d[1][2]),"spin",.06,1.0,0.0); props[-1].n.scale=Vector3.ONE*.085
		"drones": for i in busy(d[1]): prop_node("p_drone",Vector3(r.randf_range(-3,3),r.randf_range(1.6,4.6),r.randf_range(-3,3)),"fly",r.randf_range(.25,.6)*(1 if i%2 else -1),r.randf_range(2.2,4.6),r.randf()*TAU)
		"birds": for i in busy(d[1]): prop_node("p_bird",Vector3(r.randf_range(-1.5,1.5),r.randf_range(2.2,5),r.randf_range(-1.5,1.5)),"bird",r.randf_range(.5,.9),r.randf_range(2,5.5),r.randf()*TAU)
		"lanterns": for i in busy(d[1]): var a=r.randf()*TAU; var q=r.randf_range(2,6.8); prop_node("p_lantern",Vector3(cos(a)*q,r.randf_range(.5,4),sin(a)*q),"bob",r.randf_range(.3,.7),.35,r.randf()*TAU)
		"spark": var p=parts(16,.55,60,1.2,3.0,Vector3(0,-5,0),.05,.11,Color(1,.9,.65,1),Color(1,.3,.05,0)); p.explosiveness=.55; spawn_fx(p,d[1]); p.set_meta("flick",r.randf()*9.0)
		"embers": var p=parts(40,2.6,22,.8,2.2,Vector3(.1,.35,0),.04,.12,Color(1,.6,.2,1),Color(.8,.12,.02,0)); p.process_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.process_material.emission_sphere_radius=1.1; spawn_fx(p,d[1])
		"mist": var p=parts(20,2.4,55,.3,.8,Vector3(0,.05,.1),.5,1.2,Color(.75,.88,1,.16),Color(.8,.9,1,0),false); p.process_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.process_material.emission_box_extents=Vector3(.9,.1,.5); spawn_fx(p,d[1])
		"snow": var p=parts(90,9.0,180,.05,.2,Vector3(.03,-.16,0),.035,.08,Color(.8,.9,1,.8),Color(.8,.9,1,0)); p.process_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.process_material.emission_box_extents=Vector3(5,1,5); p.preprocess=8; spawn_fx(p,d[1])
		_: prop_node(d[0],Vector3(d[1][0],d[1][1],d[1][2]),d[2],d[3],d[4] if d.size()>4 else 1.0,0.0)
func spawn_fx(p,q): p.position=Vector3(q[0],q[1],q[2]); p.local_coords=true; add_child(p); smoke.append(p)
func prop_node(mn,p,mo,sp,ex,ph):
	var n=MeshInstance3D.new(); n.mesh=mesh(mn+"_0"); skin(n,mvm(0)); n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.position=p; add_child(n); props.append({n=n,p=p,m=mo,s=sp,e=ex,h=ph})
func move_props(dt):
	pt+=dt
	for q in props:
		var t=pt*q.s+q.h; var n=q.n
		match q.m:
			"spin": n.rotation.y=t
			"spinz": n.rotation.z=t
			"wheel": n.basis=Basis(Vector3.UP,deg_to_rad(-50))*Basis(Vector3.RIGHT,t)
			"gyro": n.basis=Basis(Vector3(sin(t*.31),1,cos(t*.23)).normalized(),t)*Basis(Vector3.RIGHT,t*.6)
			"ring": n.position.y=q.p.y+sin(pt*.55)*q.e; n.rotation.y=t
			"bob": n.position.y=q.p.y+sin(t)*q.e; n.rotation.y=t*.4
			"slidex": n.position.x=q.p.x+q.e*sin(pt*TAU/q.s)
			"slidez": n.position.z=q.p.z+q.e*sin(pt*TAU/q.s)
			"orbit": n.position=q.p+Vector3(cos(t)*q.e,sin(t*2.3)*.22,sin(t)*q.e); n.rotation.y=-t+(0.0 if q.s>0 else PI)
			"fly","bird":
				var f=func(u): return q.p+Vector3(sin(u)*q.e,sin(u*1.7+q.h)*.8,cos(u*(.73 if q.m=="fly" else 1.0)+q.h)*q.e).limit_length(7.6-absf(q.p.y)*.5)
				var a=f.call(t); var v=f.call(t+.05*signf(q.s))-a; n.position=a; if v.length()>.001: n.basis=Basis.looking_at(-Vector3(v.x,v.y*.3,v.z+.0001).normalized(),Vector3.UP)
				if q.m=="bird": n.scale=Vector3(1,1+.9*sin(pt*13+q.h),1)
	for p in smoke: if p.has_meta("flick"): p.emitting=sin(pt*1.3+p.get_meta("flick"))>-.1
# old models with no design of their own wear the nearest new one, so old and new never stand side by side
const TRUCK_K=1.45   # trucks came out of the redesign smaller than the people beside them
static func truck_k(m): return Vector3(minf(TRUCK_K,.53/m.get_aabb().size.x),TRUCK_K,TRUCK_K)   # that tall and long, but no wider than their half of the road
const RESKIN={tram3="tram2",mech0="w_mining",mech1="w_foundry",mech2="w_farm",w_energy="w_foundry",w_garden="w_farm",w_research="w_ice",w_military="w_mining",w_shipyard="w_foundry"}
static func mesh(n):
	if not cache.has(n):
		# a design from the redesign pack stands in for every distance of the old model
		var b=base_of(n)
		b=RESKIN.get(b,b)
		cache[n]=model("x_std/"+b) if there("x_std/"+b) else plain(n)
	return cache[n]
static func far_mesh(k):
	# tiny on screen: the whole bubble in one piece
	return model("far_"+k) if there("x_std/"+k) and there("far_"+k) else mesh(k+"_2")
static func mid_mesh(k):
	# a ship an inch or two long on the screen: one piece, but with every detail you could still make out
	return model("mid_"+k) if there("mid_"+k) else mesh(k+"_1")
static func base_of(n): return n.substr(0,n.length()-2) if n.length()>2 and n[n.length()-2]=="_" else n
static func plain(n):
	# the model by that very name. a missing distance falls back to the nearest one that exists
	if not there(n): for l in ["_1","_0"]: if there(base_of(n)+l): return model(base_of(n)+l)
	return model(n)
static func there(p): return Packed.has(p) or ResourceLoader.exists("res://meshes/"+p+".res")
static func has_mesh(n):
	var b=base_of(n)
	return there("x_std/"+RESKIN.get(b,b)) or there(n)
static func model(p):
	if not models.has(p):
		models[p]=Packed.mesh(p) if Packed.has(p) else load("res://meshes/"+p+".res")
		if models[p]!=null and models[p].has_meta("person"): Folk.dress(models[p])
	return models[p]
static var models={}
static func std(m): return m!=null and m.has_meta("std")
# std meshes carry their own materials: hand the override's look over as per-instance values instead
static func skin(mi:GeometryInstance3D,m:Material):
	if mi is MeshInstance3D and std(mi.mesh):
		mi.material_override=null; mi.set_meta("om",m)
		var t=m.get_shader_parameter("tint") if m is ShaderMaterial and m.get_shader_parameter("tint")!=null else Color(1,1,1)
		mi.set_instance_shader_parameter("tint",Vector3(t.r,t.g,t.b) if t is Color else t)
		# people and mechs keep the walk the old models had: same stride and pace, hinges at the new model's hips and shoulders
		var st_=m.get_shader_parameter("stride") if m is ShaderMaterial else null
		if st_!=null and float(st_)>0.0 and mi.mesh.has_meta("pivot"):
			var pv:Vector2=mi.mesh.get_meta("pivot"); mi.set_instance_shader_parameter("limb",Vector4(pv.x,pv.y,float(st_),float(m.get_shader_parameter("rate"))))
			mi.set_instance_shader_parameter("phase",randf())
	else: mi.material_override=m
static func city_mat()->ShaderMaterial:
	if plate==null: plate=load("res://tex/plate.png")
	var m=ShaderMaterial.new(); m.shader=load("res://shaders/city.gdshader"); m.set_shader_parameter("plate",plate); return m
static func statics():
	if sph.size()>0: return
	for s in [96,40,20]:
		var sp=SphereMesh.new(); sp.radius=10; sp.height=20; sp.radial_segments=s; sp.rings=s/2; sph.append(sp)
	for i in 2:
		var gm=ShaderMaterial.new(); gm.shader=load("res://shaders/glass.gdshader") if i else load("res://shaders/glass_in.gdshader"); gm.set_shader_parameter("inner",1.0-i); gm.render_priority=2 if i else -2; gmat.append(gm)
		var bm=ShaderMaterial.new(); bm.shader=load("res://shaders/glass_broken%s.gdshader"%("" if i else "_in")); bm.set_shader_parameter("inner",1.0-i); bm.render_priority=gm.render_priority; bmat.append(bm)
	smoke_mesh=QuadMesh.new(); smoke_mesh.size=Vector2(1,1); smoke_mat=StandardMaterial3D.new(); smoke_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; smoke_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; smoke_mat.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; smoke_mat.vertex_color_use_as_albedo=true; smoke_mat.proximity_fade_enabled=true; smoke_mat.proximity_fade_distance=.6
	var gt=GradientTexture2D.new(); gt.fill=GradientTexture2D.FILL_RADIAL; gt.fill_from=Vector2(.5,.5); gt.fill_to=Vector2(1,.5); gt.width=64; gt.height=64; var g=Gradient.new(); g.set_color(0,Color(1,1,1,.8)); g.set_color(1,Color(1,1,1,0)); gt.gradient=g; smoke_mat.albedo_texture=gt; smoke_mesh.material=smoke_mat
func g_left():
	var a=0.0
	var b=0.0
	for k in all:
		a+=need.get(k,0.0)
		b+=all[k]
	return a/maxf(1.0,b)
func base_scale(): return Data.CITY[kind].scale*(1.0+.05*(level-1))
func radius(): return 10.0*scale.x
func setup(k,lv=1,own=0):
	statics(); kind=k; level=lv; owner_id=own; mat=city_mat(); mi=MeshInstance3D.new(); mi.material_override=mat; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); g0=MeshInstance3D.new(); g1=MeshInstance3D.new(); g0.material_override=gmat[0]; g1.material_override=gmat[1]; add_child(g0); add_child(g1)
	scale=Vector3.ONE*base_scale(); stats(); hp=maxhp; set_lod(2)
func stats(): maxhp=(1400.0 if kind=="home" else 620.0)*(1.0+.35*(level-1))*(1.8 if kind=="military" else 1.0)*(1.6 if owner_id==1 else 1.0)
func set_lod(l):
	if l==lod: return
	lod=l; grow_look(); mi.mesh=far_mesh(shape()) if l==2 else mesh(shape()+"_"+str(l)); skin(mi,mat); g0.mesh=sph[l]; g1.mesh=sph[l]; mat.set_shader_parameter("detail",1.0 if l==0 else .5 if l==1 else 0.0)
	# Ice World 2: the ice saw's blade is its own piece so it can turn
	var want=shape()=="ice2" and std(mi.mesh) and l<=1
	if want and saw==null:
		var sm=mesh("ice2_saw_0")
		if std(sm): var pv=sm.get_meta("pts")[0]; saw=MeshInstance3D.new(); saw.mesh=sm; saw.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; skin(saw,mat); saw.set_meta("p",Vector3(pv.p[0],pv.p[1],pv.p[2])); saw.set_meta("ax",Vector3(pv.ax[0],pv.ax[1],pv.ax[2]).normalized()); add_child(saw)
	if saw!=null: saw.visible=want
var gu=null
var ax=[]; var ax_sig=""
func annex(ways):
	# the buildings, seen from outside: each on its own deck low on the glass, away from where the roads come in
	var want_=blds if owner_id==0 and kind!="nemesis" and not dead else []
	var lv=0 if lod<=0 else 1
	var sig_="%s|%d|%s"%[",".join(want_),lv,str(ways.map(func(w): return snappedf(w,.1)))]
	if sig_==ax_sig: return
	ax_sig=sig_
	for q in ax: q.queue_free()
	ax=[]
	if want_.is_empty(): return
	# eight places round the bubble, between its ribs; take the three furthest from any road
	var free=[]
	for i in 8:
		var a=i*PI/4.0-rotation.y; var far_=PI
		for w in ways: far_=minf(far_,absf(wrapf(a-w,-PI,PI)))
		free.append([far_,i])
	free.sort_custom(func(x,y): return x[0]>y[0] if absf(x[0]-y[0])>.01 else x[1]<y[1])
	var pick=free.slice(0,3).map(func(x): return x[1]); pick.sort()
	for j in want_.size():
		if j>=pick.size(): break
		var id=str(want_[j]); var nm=str(Builds.T[id].get("gun",id)) if Builds.T.has(id) else id
		var m=mesh("ax_%s_%d"%[nm,lv]); if m==null: continue
		var n=MeshInstance3D.new(); n.mesh=m; skin(n,mat); n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var be=pick[j]*PI/4.0; n.rotation.y=-be; n.position=Vector3(cos(be)*1.6,5.1,sin(be)*1.6); n.set_meta("b",id); add_child(n); ax.append(n)
var dist=[]
var blds=[]
var mechs=0
var line=0           # what it works on: Industry.LINE
var need={}          # what has still to be delivered before it opens, or grows
var all={}
var up=false
var comf=0.0         # how many of the things its people want they are getting
var scaf=null
var fit=0.0          # changing over to other work
var fix=0.0
var gw=0.0            # how long the governor has been looking at the damage
var rep=false
var hit_at=-99.0
var mute=-1.0
var tone=Color.WHITE
var statues=[]; var saw=null; var saw_a=0.0
func vary():
	# neighbours of the same kind face different ways and take the light a little differently
	if kind=="home" or kind=="nemesis": return
	rotation.y=[0.0,.75,-.8,1.5,-1.55,2.4,-2.3][id%7]; tone=[Color(1,1,1),Color(1.07,1.0,.92),Color(.93,.99,1.08),Color(1.05,.95,.95),Color(.95,1.05,.97)][id%5]; mat.set_meta("l",-1)
var gul=0
func fill(): return 1.0 if owner_id!=0 else clampf((level-1)/5.0,0.0,1.0)   # a new bubble is quiet; a full one is busy
func busy(n): return maxi(1,int(round(n*(.3+.8*fill()))))
var crowns=[]
static var brass
func crown(n):
	# past level six a bubble wears brass: one more collar for every level, over the crown and under the foot of the glass, clear of the view in
	while crowns.size()>maxi(0,n): crowns.pop_back().queue_free()
	if n<=0: return
	if brass==null:
		brass=StandardMaterial3D.new()
		brass.albedo_color=Color(.86,.62,.30)
		brass.metallic=.25
		brass.roughness=.34
		brass.emission_enabled=true
		brass.emission=Color(.55,.34,.13)
		brass.emission_energy_multiplier=.45
	while crowns.size()<n:
		var k=crowns.size()
		var h=Node3D.new()
		var la=[.92,-.80,1.12,-1.02][k%4]
		var rr=10.4*cos(la)
		var t=TorusMesh.new()
		t.inner_radius=rr-.16
		t.outer_radius=rr+.16
		t.rings=72
		t.ring_segments=8
		var m=MeshInstance3D.new()
		m.mesh=t
		m.material_override=brass
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		h.add_child(m)
		var b=SphereMesh.new()
		b.radius=.17
		b.height=.34
		b.radial_segments=8
		b.rings=4
		var lm=StandardMaterial3D.new()
		lm.albedo_color=Color(1.0,.78,.45)
		lm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		for i in 10:
			var q=MeshInstance3D.new()
			q.mesh=b
			q.material_override=lm
			var a=i*TAU/10.0
			q.position=Vector3(cos(a),0,sin(a))*(rr+.16)
			h.add_child(q)
		h.position.y=10.4*sin(la)
		h.rotation.y=k*.3
		add_child(h)
		crowns.append(h)
func grow_look():
	# what the bubble has grown on the outside, one set of parts per level
	var lv=clampi(level,1,6) if owner_id!=1 and kind!="nemesis" else 1; gul=level
	crown(level-6 if owner_id==0 else 0)
	if lv<2:
		if gu: gu.hide()
		return
	if gu==null: gu=MeshInstance3D.new(); gu.material_override=mat; gu.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(gu)
	gu.show(); gu.mesh=mesh("up%d_%d"%[lv,max(0,lod)])
func update_view(cam:Vector3,dt:float,px:float):
	var d=max(1.0,cam.distance_to(global_position)-radius()*.8); var s=radius()/d*bias
	if gul!=level: grow_look(); if near: set_near(false); set_near(true)
	var want=0 if s>.16 else 1 if s>.045 else 2
	if want>lod and lod>=0 and s>(.13 if lod==0 else .038): want=lod
	set_lod(want); set_near(s>.2 and not dead); glaze(dt)
	var tl=.05 if dead else .12 if not up and not all.is_empty() else 1.0
	if not is_equal_approx(light,tl) or hit_t>0 or mat.get_meta("l",-1)!=tl:
		light=move_toward(light,tl,dt*.5); hit_t=max(0.0,hit_t-dt*3.0); mat.set_shader_parameter("gain",.16+.84*light); mat.set_shader_parameter("glow",light*(.45+.55*fill())); mat.set_shader_parameter("tint",Color(1,1,1).lerp(Color(.6,.68,.8),1.0-light)*tone); mat.set_meta("l",tl if is_equal_approx(light,tl) and hit_t<=0 else -1)
		;if std(mi.mesh): var tt=Color(1,1,1).lerp(Color(.6,.68,.8),1.0-light)*tone; mi.set_instance_shader_parameter("gain",.16+.84*light); mi.set_instance_shader_parameter("glow",light*(.45+.55*fill())); mi.set_instance_shader_parameter("tint",Vector3(tt.r,tt.g,tt.b))
	var site=not up and not all.is_empty() and owner_id==0
	if site and scaf==null:
		# still going up: poles and planks round it until everything has come
		scaf=MeshInstance3D.new()
		scaf.mesh=mesh("scaffold_1")
		scaf.material_override=mvm(0)
		scaf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ab=scaf.mesh.get_aabb()
		scaf.scale=Vector3.ONE*23.0/maxf(1.0,maxf(ab.size.x,ab.size.z))
		scaf.position=-ab.get_center()*scaf.scale.x
		add_child(scaf)
	elif not site and scaf!=null:
		scaf.queue_free()
		scaf=null
	var bs=base_scale()*grow*(1.0 if up or all.is_empty() else .45+.45*(1.0-g_left()))
	if absf(scale.x-bs)>.001: scale=Vector3.ONE*lerpf(scale.x,bs,min(1.0,dt*2.5))
	if near: animate(dt)
# ---- the glass. it cracks as a city is worn down, and when the city falls it goes, from where it was hit
var broke=-1.0
var crk=0.0
var hit_d=Vector3.ZERO
var cracked=false
func glaze(dt):
	var tb=0.0 if not dead else 1.0 if fix<=0.0 else clampf(fix/(40.0+14.0*level),0.0,1.0)      # and goes back in a piece at a time
	var tc=1.0 if dead else clampf((.68-hp/maxf(1.0,maxhp))/.56,0.0,.85)
	if hit_d==Vector3.ZERO:
		var r=RandomNumberGenerator.new()
		r.seed=id*77+5
		hit_d=Vector3(r.randfn(),absf(r.randfn())*.8+.2,r.randfn()).normalized()
	if broke<0.0:
		# as it was before you came
		broke=tb
		crk=tc
	broke=move_toward(broke,tb,dt*(.75 if tb>broke else .5))
	crk=move_toward(crk,tc,dt*(1.6 if tc>crk else .2))
	var on=broke>.001 or crk>.001
	if on!=cracked:
		cracked=on
		g0.material_override=(bmat if on else gmat)[0]
		g1.material_override=(bmat if on else gmat)[1]
	if not on: return
	for q in [g0,g1]:
		q.set_instance_shader_parameter("broke",broke)
		q.set_instance_shader_parameter("crk",crk)
		q.set_instance_shader_parameter("hit",hit_d)
static var pcs:ArrayMesh
static var pcm:ShaderMaterial
static func pieces():
	# two hundred and sixty scraps of glass, each where it sat. they're moved by the shader
	if pcs!=null: return pcs
	var r=RandomNumberGenerator.new()
	r.seed=11
	var V=PackedVector3Array()
	var N=PackedVector3Array()
	var U=PackedVector2Array()
	var W=PackedVector2Array()
	for n in 260:
		var y=1.0-2.0*(n+.5)/260.0
		var a=n*2.399963
		var c=Vector3(cos(a)*sqrt(1.0-y*y),y,sin(a)*sqrt(1.0-y*y))
		var x=c.cross(Vector3.UP if absf(c.y)<.9 else Vector3.RIGHT).normalized()
		var z=c.cross(x)
		var m=3+r.randi()%3
		var sz=r.randf_range(.05,.17)
		var P=[]
		for k in m:
			var b=(k+r.randf_range(-.28,.28))*TAU/m
			P.append((x*cos(b)*r.randf_range(.7,1.25)+z*sin(b)*r.randf_range(.45,1.0))*sz)
		var rn=r.randf()
		for k in range(1,m-1):
			for q in [P[0],P[k],P[k+1]]:
				V.append(q)
				N.append(c)
				U.append(Vector2(c.x,c.y))
				W.append(Vector2(c.z,rn))
	var A=[]
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX]=V
	A[Mesh.ARRAY_NORMAL]=N
	A[Mesh.ARRAY_TEX_UV]=U
	A[Mesh.ARRAY_TEX_UV2]=W
	pcs=ArrayMesh.new()
	pcs.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A)
	pcs.custom_aabb=AABB(Vector3.ONE*-4.0,Vector3.ONE*8.0)
	pcm=ShaderMaterial.new()
	pcm.shader=load("res://shaders/pieces.gdshader")
	pcm.render_priority=3
	return pcs
func struck_from(p):
	# which side it came from, the way the bubble itself is turned
	var d=global_basis.orthonormalized().inverse()*(p-global_position)
	if d.length()>.01: hit_d=d.normalized()
func set_near(b):
	if b==near: return
	near=b
	if not b:
		for m in movers: m.node.queue_free()
		for s in smoke: s.queue_free()
		for q in props: q.n.queue_free()
		for q in statues: if is_instance_valid(q): q.queue_free()
		props.clear(); movers.clear(); smoke.clear(); statues.clear(); return
	var info=mesh(shape()+"_0").get_meta("info"); var r=RandomNumberGenerator.new(); r.seed=hash(kind)+id; for d in PROPS.get(shape(),[]): add_prop(d,r)
	for v in info.vents:
		if smoke.size()>=10: break
		var p=GPUParticles3D.new(); var pm=ParticleProcessMaterial.new(); pm.direction=Vector3(.25,1,0); pm.spread=9; pm.initial_velocity_min=.35; pm.initial_velocity_max=.6; pm.gravity=Vector3(.05,.04,0); pm.scale_min=.5*v[3]; pm.scale_max=.9*v[3]; var sc=CurveTexture.new(); var cv=Curve.new(); cv.max_value=3.0; cv.add_point(Vector2(0,.6)); cv.add_point(Vector2(1,2.4)); sc.curve=cv; pm.scale_curve=sc; var gt=GradientTexture1D.new(); var gr=Gradient.new(); gr.set_color(0,Color(.3,.2,.15,0)); gr.add_point(.12,Color(.20,.17,.155,.26)); gr.set_color(gr.get_point_count()-1,Color(.1,.1,.11,0)); gt.gradient=gr; pm.color_ramp=gt
		p.process_material=pm; p.draw_pass_1=smoke_mesh; p.amount=14; p.lifetime=3.6; p.preprocess=3.5; p.local_coords=true; p.position=Vector3(v[0],v[1],v[2]); p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p); smoke.append(p)
	for path in info.paths:
		if path.pts.size()<4: continue   # a marker for a ship's engine, not a road
		var pts=PackedVector3Array(); for q in path.pts: pts.append(Vector3(q[0],q[1],q[2]))
		var L=pts.size()-1; var loop=path.closed; var ground=kind!="home"
		# one speed and even spacing in each lane, so nothing drives or walks through anything else. the joining road stays quiet
		if path.name!="left":
			var lane_=.01+.5*(.625 if shape()=="shipyard" or (kind=="home" and path.name=="ring") else .575 if kind=="home" else .55)
			for dir in [1,-1]: var n=maxi(1,int(L/24.0*(.35+.9*fill()))); if dir<0 and fill()<.3: continue
				; var v=r.randf_range(2.0,2.6)*dir; var o=r.randf()*L; if not loop and dir<0: continue
				;for i in n: add_mover("truck%d"%([0,1,2,4,5,3][r.randi_range(0,5 if kind=="military" else 4)]),pts,loop,fposmod(o+i*float(L)/n,float(L)),v,lane_,0.0,0); movers[-1].sc=truck_k(movers[-1].node.mesh)
		if ground or path.name=="street":
			for lane in [[1,.80],[-1,.98],[1,-.98],[-1,-.80]].slice(0,mini(2 if mechs>0 else 4,1+int(round(fill()*3.0)))): var v=r.randf_range(.85,1.2)*lane[0]; var o=r.randf()*L
				;for i in 1+int(fill()>.55): add_mover("person%d"%Folk.pick(r),pts,loop,clampf(fposmod(o+i*L*.5,float(L)),L*.14,L*.86) if not loop else fposmod(o+i*L*.5,float(L)),v,lane[1],-.22,2)
	add_mechs(); add_statues(info); if info.paths.is_empty(): stand_mechs(info)
func add_statues(info):
	# the people, mechs and trucks that were part of the city's own model stand exactly where they stood, wearing the current models
	statues=City.figures(self,info,hash(kind)+id*7)
static func twin(n,k):
	# scenery and landmarks: beyond the distance where it's a few dozen pixels, the one-piece model stands in. the engine does the swapping
	if not there("x_std/"+k) or not there("far_"+k): return
	var f=MeshInstance3D.new()
	f.mesh=model("far_"+k)
	f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for u in ["glow","gain","tint","paint","trim"]:
		var v=n.get_instance_shader_parameter(u)
		if v!=null: f.set_instance_shader_parameter(u,v)
	var d=n.mesh.get_aabb().size.length()*n.scale.x*25.0
	n.visibility_range_end=d
	f.visibility_range_begin=d
	n.add_child(f)
static func fade(n,k=1.0):
	# not drawn once it would be about a pixel tall, even on a 4K screen
	n.visibility_range_end=maxf(40.0,n.mesh.get_aabb().size.length()*n.basis.get_scale().x*k*1200.0)
static func figures(parent,info,seed_,k_=1.0)->Array:
	var r=RandomNumberGenerator.new(); r.seed=seed_; var out=[]
	for q in info.get("spots",[]):
		var k=str(q[0]); var nm="person%d"%Folk.pick(r) if k=="person" else "truck%d"%(int(q[6])%6) if k=="truck" else "mech%d"%clampi(int(q[6])%3,0,2)
		var n=MeshInstance3D.new(); n.mesh=mesh(nm+"_0"); n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; skin(n,mvm(0)); parent.add_child(n)
		n.transform=Transform3D(Basis(Vector3.UP,deg_to_rad(float(q[4])))*Basis.from_scale((truck_k(n.mesh) if k=="truck" else Vector3.ONE)*float(q[5])),Vector3(q[1],q[2],q[3])); fade(n,k_); out.append(n)
		if k=="person":
			n.set_meta("who",true)
			n.set_instance_shader_parameter("act",Vector4(0,2.0+out.size()%6,1.0,out.size()*3.7))
	return out
func stand_mechs(info):
	# no road to walk in this design: they work where there's most room, in place of whoever was standing there
	if mechs<=0 or not Data.MECHS.has(kind): return
	var S=info.get("spots",[]); var L=[]
	for i in mini(S.size(),statues.size()):
		if str(S[i][0])!="person": continue
		var near_=9.0; var p=Vector3(S[i][1],S[i][2],S[i][3])
		for j in S.size(): if j!=i: near_=minf(near_,p.distance_to(Vector3(S[j][1],S[j][2],S[j][3])))
		L.append([near_,i])
	L.sort_custom(func(a,b): return a[0]>b[0])
	for k in mini(mechs,L.size()):
		var n=statues[L[k][1]]; n.mesh=mesh("w_"+kind+"_0"); skin(n,mvm(0)); n.scale=Vector3.ONE*.5; if n.has_meta("who"): n.remove_meta("who")
func add_mechs():
	if mechs<=0 or not Data.MECHS.has(kind): return
	var info=mesh(shape()+"_0").get_meta("info"); if info.paths.is_empty(): return
	var path=info.paths[0]; var pts=PackedVector3Array(); for q in path.pts: pts.append(Vector3(q[0],q[1],q[2]))
	var L=pts.size()-1; if L<2: return
	# they walk beside the road, on the side the people leave free, so trucks don't drive through them
	for i in mechs: add_mover("w_"+kind,pts,path.closed,fposmod(L*(.25+.5*i),float(L)),.45,-.84,-.22,1); movers[-1].sc=.5
static func mvm(t):
	if not mvmat.has(t):
		var m=city_mat(); m.set_shader_parameter("gain",.85); m.set_shader_parameter("detail",0.0)
		if t==1: m.set_shader_parameter("pivot",Vector2(.98,1.62)); m.set_shader_parameter("stride",.42); m.set_shader_parameter("rate",3.4)
		if t==2: m.set_shader_parameter("pivot",Vector2(.33,.59)); m.set_shader_parameter("stride",.55); m.set_shader_parameter("rate",7.0)
		mvmat[t]=m
	return mvmat[t]
func add_mover(mn,pts,loop,t,spd,off,dy,ty):
	var n=MeshInstance3D.new(); n.mesh=mesh(mn+"_0"); skin(n,mvm(ty)); n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); movers.append({node=n,ty=ty,who=ty==2,gov=ty==2 and not movers.any(func(q): return q.who),pts=pts,loop=loop,t=t,v=spd,off=off,dy=dy})
func animate(dt):
	move_props(dt)
	if saw!=null and saw.visible:
		saw_a=fposmod(saw_a-dt*7.0,TAU); var pv:Vector3=saw.get_meta("p"); var b=Basis(saw.get_meta("ax"),saw_a); saw.transform=Transform3D(b,pv-b*pv)
	for m in movers:
		var L=m.pts.size()-1; m.t+=m.v*dt/.4
		if m.loop: m.t=fposmod(m.t,float(L))
		elif m.ty==2: if m.t<L*.14 or m.t>L*.86: m.v=-m.v; m.t=clampf(m.t,L*.14,L*.86)
			;m.t=clampf(m.t,0,L-.001)
		elif m.t<0 or m.t>=L: m.v=-m.v; m.t=clampf(m.t,0,L-.001)
		var i=int(m.t); var f=m.t-i; var a:Vector3=m.pts[i]; var b:Vector3=m.pts[min(i+1,L)]; var d=(b-a).normalized()*(1 if m.v>0 else -1); var s=Vector3(-d.z,0,d.x)
		m.node.transform=Transform3D(Basis.looking_at(-d,Vector3.UP)*Basis.from_scale(Vector3.ONE*m.get("sc",1.0)),a.lerp(b,f)+s*(abs(m.off) if m.dy==0.0 else m.off*(1 if m.v>0 else -1))+Vector3(0,m.dy,0))
