class_name Cosmos extends Node3D
# Everything beyond the bubble network. Each layer has its own unit size; all are drawn relative to the camera distance, so one scroll runs from a street to the multiverse.
const U=[1.0,40.0,4000.0,4.0e5,4.0e7,1.3e10]
const VIEW=[34.0,390.0,1.0e5,8.6e6,8.8e8,1.05e10,4.42e11]
const NAMES=["City","Network","Star system","Galaxy","Universe","Multiverse"]
const PMAX=30000.0
var g
var L=[null]
var home=[Vector3.ZERO,Vector3(-400,38,-275),Vector3.ZERO,Vector3(212,-44,166),Vector3.ZERO,Vector3(-6.6,3.0,-4.1)]
var h0=[]
var webs=[]
var sun_m
var cor_m
var sunk=1.0
var gal_mm
var mats=[[],[],[],[],[],[]]
var planets=[]
var glow
var spark
var giant
var sunpos=Vector3.ZERO
var flash
var gal_pts=[]
var uni_nodes=[]
var mul_nodes=[]
var orbit_mesh
var P=34.0
var F=Vector3.ZERO
var cdr=34.0
var web_mesh
var slide={}
func quad(s):
	var q=QuadMesh.new()
	q.size=Vector2(s,s)
	return q
func sm(p):
	var m=ShaderMaterial.new()
	m.shader=load("res://shaders/"+p+".gdshader")
	return m
func put(l,mesh,mat,pos=Vector3.ZERO,sc=1.0):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=mat
	n.position=pos
	n.scale=Vector3.ONE*sc
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb=AABB(Vector3.ONE*-1e5,Vector3.ONE*2e5) if mesh is QuadMesh else AABB()
	L[l].add_child(n)
	return n
func points(P_,C):
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=P_
	a[Mesh.ARRAY_COLOR]=C
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS,a)
	return m
func _ready():
	City.statics()
	for i in range(1,6):
		var n=Node3D.new()
		add_child(n)
		L.append(n)
	system()
	galaxy()
	universe()
	multiverse()
	loop_city()
	h0=home.duplicate()
	flash=put(5,quad(2.0),sm("sprite"),home[5],.6)
	flash.material_override.set_shader_parameter("col",Vector3(1.0,.5,.2))
	flash.material_override.render_priority=20
# ---- the real galaxy: 2,000 seeded stars, each with a system you can look at
var mul_all=[]
var uheld_n=[]
var rift_n=[]
var mlane_n
var mlane_m
var mul_roads=[]
var uni_all=[]
var held_n=[]
var ark_n=[]
var lane_n
var lane_m
var stars
var star_pts
var star_pm
var star_mark
var ship_mark
var ring_n
var ring_r=-1.0
var terr_n
var terr_m
var route_n
var route_m
var alarm_n
var bld_n=[]
func draw_stars(ws):
	stars=Stars.new()
	stars.build(ws,h0[2] if h0.size()>2 else home[2])
	stars.reset()
	if star_pm==null:
		star_pm=sm("pts")
		star_pm.set_shader_parameter("size",3.0)
		mats[2].append(star_pm)
	if star_mark==null:
		star_mark=put(2,quad(2),sm("sprite"),Vector3.ZERO,7.0)
		star_mark.material_override.set_shader_parameter("col",Vector3(1,.85,.5))
		star_mark.material_override.set_shader_parameter("core",.05)
		mats[2].append(star_mark.material_override)
	if ship_mark==null:
		ship_mark=put(2,quad(2),sm("sprite"),Vector3.ZERO,11.0)
		ship_mark.material_override.set_shader_parameter("col",Vector3(.4,1.0,.75))
		ship_mark.material_override.set_shader_parameter("core",.09)
		ship_mark.material_override.set_shader_parameter("rays",1.0)
		mats[2].append(ship_mark.material_override)
	if ring_n==null:
		ring_n=MeshInstance3D.new()
		var rm=StandardMaterial3D.new()
		rm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		rm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		rm.albedo_color=Color(.45,1.0,.75,.35)
		rm.no_depth_test=true
		ring_n.material_override=rm
		ring_n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		L[2].add_child(ring_n)
	star_mark.visible=false
	ring_r=-1.0
	recolor()
func recolor():
	# stars nobody has seen are drawn faint and grey
	if star_pts!=null:
		star_pts.queue_free()
		star_pts=null
	var PP=PackedVector3Array()
	var CC=PackedColorArray()
	var L_=stars.linked()
	for i in stars.P.size():
		var k=Stars.KINDS[stars.K[i]]
		var c:Color=k[2]*(.55+.45*k[3])
		if stars.seen[i]==0:
			c=Color(.2,.21,.25)
		var cl=stars.claimed(i)
		if cl==2:
			c=Color(1.0,.62,.2) if L_.has(i) else Color(1.0,.25,.2)
		elif cl==1:
			c=c.lerp(Color(.55,1.0,.7),.55)
		c.a=1.0
		PP.append(stars.P[i])
		CC.append(c)
	star_pts=put(2,points(PP,CC),star_pm)
	territory()
	draw_routes()
const TER=256
const TEXT=1050.0
func territory():
	# your space drawn as one coloured region with a border; cut-off stars show in red
	var img=Image.create(TER,TER,false,Image.FORMAT_RG8)
	var L_=stars.linked()
	var px=2.0*TEXT/TER
	var R=Stars.CLAIM
	var F=PackedFloat32Array()
	F.resize(TER*TER*2)
	for i in stars.own:
		var p=stars.P[i]
		var cx=(p.x+TEXT)/px
		var cz=(p.z+TEXT)/px
		var rr=int(2.0*R/px)+1
		var ch=0 if L_.has(i) else 1
		for y in range(maxi(0,int(cz)-rr),mini(TER,int(cz)+rr+1)):
			for x in range(maxi(0,int(cx)-rr),mini(TER,int(cx)+rr+1)):
				var d=Vector2(x+.5-cx,y+.5-cz).length()*px
				var v=clampf(1.0-.53*d/R,0.0,1.0)
				var k=(y*TER+x)*2+ch
				if v>F[k]:
					F[k]=v
	for y in TER:
		for x in TER:
			img.set_pixel(x,y,Color(F[(y*TER+x)*2],F[(y*TER+x)*2+1],0))
	if terr_n==null:
		terr_m=sm("territory")
		terr_n=put(2,PlaneMesh.new(),terr_m)
		terr_n.mesh.size=Vector2(2.0*TEXT,2.0*TEXT)
		mats[2].append(terr_m)
	terr_m.set_shader_parameter("field",ImageTexture.create_from_image(img))
	terr_n.position=Vector3(0,stars.P[stars.home].y-2.0,0)
func draw_routes():
	# supply lines from every linked star towards home, with goods running along them
	var V=PackedVector3Array()
	var UV=PackedVector2Array()
	var I=PackedInt32Array()
	var w=1.6
	for e in stars.routes():
		var a=stars.P[e[0]]
		var b=stars.P[e[1]]
		var d=b-a
		var L_=d.length()
		var s_=Vector3(-d.z,0,d.x).normalized()*w
		var k=V.size()
		V.append_array([a-s_,a+s_,b+s_,b-s_])
		UV.append_array([Vector2(0,0),Vector2(0,1),Vector2(L_,1),Vector2(L_,0)])
		I.append_array([k,k+1,k+2,k,k+2,k+3])
	if route_n==null:
		route_m=sm("route")
		route_n=put(2,ArrayMesh.new(),route_m)
		mats[2].append(route_m)
	var m=ArrayMesh.new()
	if V.size()>0:
		var arr=[]
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX]=V
		arr[Mesh.ARRAY_TEX_UV]=UV
		arr[Mesh.ARRAY_INDEX]=I
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	route_n.mesh=m
func ring_mesh(r):
	var m=ArrayMesh.new()
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	var v=PackedVector3Array()
	for i in 97:
		var t=TAU*i/96.0
		v.append(Vector3(cos(t)*r,0,sin(t)*r))
	a[Mesh.ARRAY_VERTEX]=v
	m.add_surface_from_arrays(Mesh.PRIMITIVE_LINE_STRIP,a)
	return m
func stars_tick():
	if stars==null or ship_mark==null:
		return
	ship_mark.position=stars.ship_pos()
	var gal=L[2].visible
	ring_n.visible=gal and stars.trip==null
	if absf(ring_r-stars.range_)>.5:
		ring_r=stars.range_
		ring_n.mesh=ring_mesh(ring_r)
	ring_n.position=stars.P[stars.at]
	# outposts the governors are raising show as small rings, trouble at home as a red pulse
	while bld_n.size()<stars.building.size():
		var q=put(2,quad(2),sm("sprite"),Vector3.ZERO,6.0)
		q.material_override.set_shader_parameter("col",Vector3(.9,.8,.4))
		q.material_override.set_shader_parameter("core",.04)
		mats[2].append(q.material_override)
		bld_n.append(q)
	for i in bld_n.size():
		bld_n[i].visible=gal and i<stars.building.size()
		if bld_n[i].visible:
			bld_n[i].position=stars.P[stars.building[i].i]
	if alarm_n==null:
		alarm_n=put(2,quad(2),sm("sprite"),Vector3.ZERO,14.0)
		alarm_n.material_override.set_shader_parameter("col",Vector3(1,.25,.15))
		alarm_n.material_override.set_shader_parameter("rays",1.0)
		mats[2].append(alarm_n.material_override)
	var al=g.alert_p!=null and g.T-g.alert_t<40.0
	alarm_n.visible=gal and al
	if al:
		alarm_n.position=stars.P[stars.home]
		alarm_n.scale=Vector3.ONE*(12.0+5.0*sin(g.T*6.0))
func mark_star(i):
	if star_mark==null:
		return
	star_mark.visible=i>=0
	if i>=0:
		star_mark.position=stars.P[i]
# ---- star system. units of 40
func system():
	var r=RandomNumberGenerator.new()
	r.seed=5
	var sp=SphereMesh.new()
	sp.radius=1
	sp.height=2
	sp.radial_segments=96
	sp.rings=48
	sun_m=sm("sun")
	put(1,sp,sun_m,Vector3.ZERO,78)
	var co=put(1,quad(2),sm("sprite"),Vector3.ZERO,520)
	co.material_override.set_shader_parameter("col",Vector3(1.0,.5,.2))
	co.material_override.set_shader_parameter("core",.10)
	co.material_override.set_shader_parameter("rays",1.0)
	mats[1].append(co.material_override)
	cor_m=co.material_override
	var D=[["Cinder",170,13,0.4,[.10,.035,.02],[.22,.09,.04],[.4,.2,.1],0.0,.1,[.9,.3,.1]],["Verdance",262,24,2.2,[.02,.07,.07],[.05,.10,.03],[.12,.14,.05],0.0,.6,[.3,.8,.5]],["Home",0,35,0,[],[],[],0,0,[]],["Rustmoor",620,19,5.1,[.16,.06,.03],[.25,.11,.05],[.34,.18,.09],0.0,.18,[.9,.5,.25]],["Colossus",770,62,3.5,[.28,.17,.09],[.42,.30,.18],[.20,.10,.06],1.0,.3,[.8,.6,.4]],["Halo",905,47,2.75,[.30,.26,.17],[.42,.38,.26],[.24,.19,.11],1.0,.2,[.8,.7,.5]],["Lull",1030,31,4.4,[.04,.12,.22],[.07,.19,.30],[.12,.28,.38],1.0,.25,[.2,.6,1.0]]]
	for d in D:
		var o=d[1]
		var p=Vector3(cos(d[3])*o,sin(d[3]*2.0)*o*.03,sin(d[3])*o)
		var m=sm("planet")
		if d[0]=="Home":
			p=home[1]+Vector3(-3100,700,-3600)/40.0
			o=Vector2(p.x,p.z).length()
		else:
			for q in [["sea",4],["land",5],["land2",6],["air",9]]:
				var v=d[q[1]]
				m.set_shader_parameter(q[0],Vector3(v[0],v[1],v[2]))
			m.set_shader_parameter("band",d[7])
			m.set_shader_parameter("clouds",d[8])
			m.set_shader_parameter("seed",d[3]*7.0)
		m.set_shader_parameter("sun",-p.normalized())
		var n=put(1,sp,m,p,d[2])
		planets.append({n=n,m=m,s=d[3]*7.0,name="Azure" if d[0]=="Home" else d[0],p=p,r=d[2],home=d[0]=="Home"})
		orbit(o,p.y)
		if d[0]=="Halo":
			var rg=put(1,quad(2),sm("ring"),p,118)
			rg.rotation=Vector3(-1.25,.3,0)
			mats[1].append(rg.material_override)
	var am=City.mesh("asteroid_2")
	var rm=City.city_mat()
	rm.set_shader_parameter("gain",.7)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=am
	mm.instance_count=900
	for i in 900:
		var a=r.randf()*TAU
		var d=690+r.randfn()*13
		mm.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(r.randf()*6,r.randf()*6,0)).scaled(Vector3.ONE*(.5+pow(r.randf(),4)*4)),Vector3(cos(a)*d,r.randfn()*5,sin(a)*d)))
	var mi=MultiMeshInstance3D.new()
	mi.multimesh=mm
	mi.material_override=rm
	L[1].add_child(mi)
	var PP=PackedVector3Array()
	var CC=PackedColorArray()
	for i in 5000:
		var a=r.randf()*TAU
		var d=690+r.randfn()*17
		PP.append(Vector3(cos(a)*d,r.randfn()*6,sin(a)*d))
		CC.append(Color(.8,.62,.45,r.randf()*.45))
	var pm=sm("pts")
	pm.set_shader_parameter("size",1.5)
	put(1,points(PP,CC),pm)
	mats[1].append(pm)
	glow=put(1,quad(2),sm("sprite"),home[1],17)
	glow.material_override.set_shader_parameter("col",Vector3(1.0,.62,.25))
func orbit(rad,y):
	var PP=PackedVector3Array()
	var n=360
	for i in n:
		var a=TAU*i/n
		PP.append(Vector3(cos(a)*rad,y*.0,sin(a)*rad))
	PP.append(PP[0])
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[0]=PP
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_LINE_STRIP,a)
	var sh=StandardMaterial3D.new()
	sh.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	sh.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	sh.albedo_color=Color(.75,.6,.42,.22)
	var n2=put(1,m,sh)
	n2.name="orb%d"%int(rad)
	n2.add_to_group("orbits")
# ---- galaxy. units of 4,000
func arm(r_,k,sp,rg):
	var w=-log(r_/1000.0+.02)*3.1+PI*k+rg.randfn()*sp
	return Vector3(cos(w)*r_,0,sin(w)*r_)
func galaxy():
	var r=RandomNumberGenerator.new()
	r.seed=21
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	var q=quad(2)
	mm.mesh=q
	mm.instance_count=1
	mm.set_instance_transform(0,Transform3D(Basis(Vector3(1000,0,0),Vector3(0,0,1000),Vector3(0,1000,0)),Vector3.ZERO))
	mm.set_instance_custom_data(0,Color(.31,.5,.12,1))
	gal_mm=mm
	var mi=MultiMeshInstance3D.new()
	mi.multimesh=mm
	mi.material_override=sm("galaxy")
	mi.custom_aabb=AABB(Vector3.ONE*-2000,Vector3.ONE*4000)
	L[2].add_child(mi)
	mats[2].append(mi.material_override)
	var PP=PackedVector3Array()
	var CC=PackedColorArray()
	for i in 46000:
		var d=1000.0*pow(r.randf(),.75)
		var p
		if i%5==0:
			var a=r.randf()*TAU
			d*=.9
			p=Vector3(cos(a)*d,0,sin(a)*d)
		else:
			p=arm(max(30.0,d),i%2,.16+.10*r.randf(),r)
		if i%9==0:
			var v=Vector3(r.randfn(),r.randfn()*.7,r.randfn())*75
			p=v
			d=v.length()
		else:
			p.y=r.randfn()*(26*exp(-d/350.0)+6)
		var t=r.randf()
		var c=Color(1,.8,.58) if d<230 or t<.3 else Color(.62,.76,1.0) if t<.9 else Color(1,.5,.5)
		c.a=(.10+.75*pow(r.randf(),4))*clampf(1.25-d/1000.0,.15,1)
		PP.append(p)
		CC.append(c)
	var pm=sm("pts")
	pm.set_shader_parameter("size",1.7)
	put(2,points(PP,CC),pm)
	mats[2].append(pm)
	var c=put(2,quad(2),sm("sprite"),Vector3.ZERO,150)
	c.material_override.set_shader_parameter("col",Vector3(1,.72,.45))
	c.material_override.set_shader_parameter("core",.14)
	mats[2].append(c.material_override)
	home[2]=arm(565,0,0,r)+Vector3(0,3,0)
	var tries=0
	while gal_pts.size()<30 and tries<4000:
		tries+=1
		var p=arm(r.randf_range(170,900),r.randi()%2,.12,r)+Vector3(0,r.randfn()*5,0)
		if p.distance_to(home[2])<52:
			continue
		if gal_pts.any(func(o): return o.distance_to(p)<74):
			continue
		gal_pts.append(p)
	gal_pts.sort_custom(func(a,b): return a.distance_to(home[2])<b.distance_to(home[2]))
# ---- universe. units of 400,000
func universe():
	var r=RandomNumberGenerator.new()
	r.seed=8
	var N=[home[3]]
	while N.size()<76:
		var v=Vector3(r.randf_range(-1,1),r.randf_range(-1,1),r.randf_range(-1,1))
		if v.length()<1 and not N.any(func(o): return o.distance_to(v*940)<125):
			N.append(v*940)
	var E=[]
	for i in N.size():
		var o=range(N.size())
		o.sort_custom(func(a,b): return N[a].distance_to(N[i])<N[b].distance_to(N[i]))
		for k in range(1,4):
			if not E.has([o[k],i]):
				E.append([i,o[k]])
	var PP=PackedVector3Array()
	var CC=PackedColorArray()
	var gs=[]
	for e in E:
		var a=N[e[0]]
		var b=N[e[1]]
		var l=a.distance_to(b)
		var bend=Vector3(r.randfn(),r.randfn(),r.randfn())*l*.09
		for i in int(l*.75):
			var t=r.randf()
			var tk=10+26*pow(absf(t-.5)*2,3)
			PP.append(a.lerp(b,t)+bend*sin(t*PI)+Vector3(r.randfn(),r.randfn(),r.randfn())*tk)
			var c=Color(.45,.36,.95).lerp(Color(1,.6,.35),pow(absf(t-.5)*2,2))
			c.a=.08+.4*pow(r.randf(),3)
			CC.append(c)
		for i in int(l/24):
			var t=pow(r.randf(),1.6)*.5
			if r.randf()<.5:
				t=1-t
			gs.append(a.lerp(b,t)+bend*sin(t*PI)+Vector3(r.randfn(),r.randfn(),r.randfn())*13)
	web_mesh=points(PP,CC)
	var pm=sm("pts")
	pm.set_shader_parameter("size",2.6)
	put(3,web_mesh,pm)
	mats[3].append(pm)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=quad(2)
	gs=gs.filter(func(p): return p.distance_to(home[3])>34)
	mm.instance_count=gs.size()+N.size()
	for i in mm.instance_count:
		var big=i>=gs.size()
		var p=N[i-gs.size()] if big else gs[i]
		var s=10.0 if i==gs.size() else (r.randf_range(13,24) if big else 3+pow(r.randf(),2)*9)
		var bs=Basis.from_euler(Vector3(r.randf()*6,r.randf()*6,r.randf()*6)) if i!=gs.size() else Basis(Vector3(1,0,0),Vector3(0,0,1),Vector3(0,1,0))
		mm.set_instance_transform(i,Transform3D(bs.scaled(Vector3.ONE*s),p))
		mm.set_instance_custom_data(i,Color(r.randf(),r.randf(),r.randf(),1.5 if big else .9) if i!=gs.size() else Color(.31,.5,.12,1.6))
	var mi=MultiMeshInstance3D.new()
	mi.multimesh=mm
	mi.material_override=sm("galaxy")
	mi.custom_aabb=AABB(Vector3.ONE*-2000,Vector3.ONE*4000)
	L[3].add_child(mi)
	mats[3].append(mi.material_override)
	var o=range(1,N.size())
	o.sort_custom(func(a,b): return N[a].distance_to(home[3])<N[b].distance_to(home[3]))
	for i in 14:
		uni_nodes.append(N[o[i]])
	uni_all=N
# ---- multiverse. universes are bubbles, exactly the shape the player began with
func multiverse():
	var r=RandomNumberGenerator.new()
	r.seed=4
	var B=[[Vector3.ZERO,1.0]]
	var par=[-1]
	var tries=0
	while B.size()<30 and tries<9000:
		tries+=1
		var i=r.randi()%B.size()
		var a=r.randf()*TAU
		var d=r.randf_range(34,46)
		var p=B[i][0]+Vector3(cos(a)*d,r.randf_range(-9,9),sin(a)*d)
		if p.length()>155 or B.any(func(b): return b[0].distance_to(p)<31):
			continue
		B.append([p,1.0 if B.size()<4 else r.randf_range(.5,1.05)])
		par.append(i)
	var mid=Vector3.ZERO
	for b in B:
		mid+=b[0]/B.size()
	for b in B:
		b[0]-=mid
	home[4]=-mid
	mul_all=B.map(func(b): return b[0])
	var tints=[Vector3(1,1,1),Vector3(.4,1.2,.8),Vector3(1.4,.5,.4),Vector3(.5,.8,1.6),Vector3(1.5,1.0,.4),Vector3(1.3,.5,1.4)]
	for i in B.size():
		var p=B[i][0]
		var s=B[i][1]*1.1
		for k in 2:
			var n=put(4,City.sph[1 if i else 0],City.gmat[k],p,s)
			n.add_to_group("mulglass")
		if i==0:
			var m0=sm("pts")
			m0.set_shader_parameter("size",1.25)
			var w0=put(4,web_mesh,m0,p,s*.0098)
			w0.visible=false
			mats[4].append(m0)
			webs.append([w0])
		if i:
			var m=sm("pts")
			m.set_shader_parameter("size",1.25)
			m.set_shader_parameter("tint",tints[r.randi()%6]*.8)
			var w=put(4,web_mesh,m,p,s*.0098)
			w.rotation=Vector3(r.randf()*6,r.randf()*6,0)
			mats[4].append(m)
			var sg=put(4,quad(2),sm("sprite"),p,s*8)
			sg.material_override.set_shader_parameter("col",Vector3(.5,.35,.9)*.22 if i%3 else Vector3(1,.5,.25)*.2)
			sg.material_override.set_shader_parameter("core",.5)
			mats[4].append(sg.material_override)
			webs.append([w,sg])
			if mul_nodes.size()<10:
				mul_nodes.append(p)
			var A={position=B[par[i]][0],id=par[i],owner_id=0,bs=B[par[i]][1]*1.1}
			var Z={position=p,id=i,owner_id=0,bs=s}
			var l=g.link_pts(A,Z)
			mul_roads.append(put(4,g.link_mesh(l,false),g.link_mat))
func loop_city():
	var m=City.city_mat()
	giant=m
	put(5,City.mesh("home_0"),m)
	for k in 2:
		var n=put(5,City.sph[0],City.gmat[k])
		n.add_to_group("loopglass")
# ---- every frame: place each layer for the current distance
func ss(a,b,x):
	var t=clampf((x-a)/(b-a),0.0,1.0)
	return t*t*(3-2*t)
func lf(a,b,c):
	return ss(log(a),log(b),log(c))
func set_area(i):
	var a=Data.AREAS[i]
	var p=planets[a.planet]
	home=h0.duplicate()
	home[1]=h0[1]+Data.OFF[i]/40.0 if Data.OFF.has(i) else p.p+Vector3(77.5,-17.5,90)*(p.r/35.0)*1.08
	var l=int(a.at[0])
	var k=int(a.at[1])
	if l==2:
		home[2]=gal_pts[k]
	if l==3:
		home[3]=uni_nodes[k]
	if l==4:
		home[4]=mul_nodes[k]
	for j in webs.size():
		for w in webs[j]:
			w.visible=j!=(k+1 if l==4 else 0)
	sunk=clampf(pow(home[1].length()/520.0,2.0),.06,1.0)
	glow.position=home[1]
	var s=a.sun
	sun_m.set_shader_parameter("a0",Vector3(s[0],s[1],s[2]))
	sun_m.set_shader_parameter("a1",Vector3(s[3],s[4],s[5]))
	cor_m.set_shader_parameter("col",Vector3(s[0],s[1],s[2])*.6+Vector3(s[3],s[4],s[5])*.35)
	for q in planets:
		q.m.set_shader_parameter("seed",q.s+i*3.7)
	var t=[Color(.31,.5,.12,1),Color(.62,.85,.8,1),Color(.17,.4,.45,1),Color(.83,.9,.05,1),Color(.45,.6,.95,1)][0 if l<3 else 1+(k+(l-3)*2)%4]
	gal_mm.set_instance_custom_data(0,t)
	mats[3][0].set_shader_parameter("tint",Vector3(1,1,1) if l<4 else [Vector3(.5,1.2,1.15),Vector3(1.35,.85,.45),Vector3(1.5,.35,.3)][k])
func place(cd,ct):
	cdr=cd
	P=min(cd,PMAX)
	var f=P/cd
	var parts=[]
	for j in range(1,6):
		var c=-home[j]
		var w=0.0
		var o=c.length()*U[j]
		if o>0:
			w=lf(max(1.15*o,VIEW[j]),max(VIEW[j+1]*.8,1.3*o),cd)
		parts.append([c,w,U[j]])
	var net=1.0-lf(6000,18000,cd)
	var base=ct*net
	for i in range(1,6):
		var s=U[i]*f
		var o=Vector3.ZERO
		for q in parts:
			if q[1]>0:
				o+=q[0]*(q[1]*(q[2]*f))
		L[i].transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*s),base-base*f-o-home[i]*s)
	F=base
	return P
func world(l,p):
	return L[l].transform*p
var dimk=1.0
var dn=[]
var dm={1:[],2:[],3:[],4:[]}
var spinners=[]
func dput(l,mesh,mat,pos,sc):
	var n=put(l,mesh,mat,pos,sc)
	dn.append(n)
	if mat is ShaderMaterial and mat.shader.resource_path.ends_with("sprite.gdshader"):
		dm[l].append(mat)
	return n
func glow_(l,pos,sc,c,core=.2,rays=0.0):
	var m=sm("sprite")
	m.set_shader_parameter("col",Vector3(c.r,c.g,c.b))
	m.set_shader_parameter("core",core)
	m.set_shader_parameter("rays",rays)
	return dput(l,quad(2.0),m,pos,sc)
func deco(r):
	# put what you've built out there where you can see it
	for n in dn:
		if is_instance_valid(n):
			n.queue_free()
	dn=[]
	spinners=[]
	dm={1:[],2:[],3:[],4:[]}
	var cm=City.city_mat()
	cm.set_shader_parameter("tscale",.3)
	cm.set_shader_parameter("gain",1.3)
	cm.set_shader_parameter("glow",1.6)
	for p in planets:
		var lv=0
		var use=-1
		for s in g.sites:
			if s.tier==2 and s.name==p.name and s.o==0:
				lv=int(r.st(s).lv)
				use=int(r.st(s).use)
		if p.home:
			lv=mini(5,1+g.total_bubbles()/8)
		p.m.set_shader_parameter("lights",lv*.2 if not (p.name in ["Colossus","Halo"]) else lv*.07)
		if p.home:
			continue
		for i in mini(6,lv+int(lv>=4)):
			var pv=Node3D.new()
			L[1].add_child(pv)
			pv.position=p.p
			pv.rotation=Vector3(.25+i*.17,i*1.3,.1*i)
			dn.append(pv)
			spinners.append([pv,.05+.02*(i%3)])
			var ms="o_skim_0" if use==0 and p.name=="Colossus" and i%2==0 else "o_yard_0" if (use==1 and p.name in ["Colossus","Rustmoor"]) or i==2 else "o_ring_0"
			var n=MeshInstance3D.new()
			n.mesh=City.mesh(ms)
			n.material_override=cm
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.position=Vector3(p.r*(1.32+.16*i),0,0)
			n.scale=Vector3.ONE*(.16+p.r*.0042)
			pv.add_child(n)
			var gm=sm("sprite")
			gm.set_shader_parameter("col",Vector3(1,.7,.35))
			gm.set_shader_parameter("core",.12)
			var gq=MeshInstance3D.new()
			gq.mesh=quad(2.0)
			gq.material_override=gm
			gq.position=n.position
			gq.scale=Vector3.ONE*2.4
			pv.add_child(gq)
			dm[1].append(gm)
	dimk=1.0-.15*r.sun
	sun_m.set_shader_parameter("dim",1.0-.09*r.sun)
	if r.sun>0:
		var pm=City.city_mat()
		pm.set_shader_parameter("gain",1.6)
		pm.set_shader_parameter("glow",1.5)
		for sg in r.sun:
			var N=70+sg*34
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=City.mesh("o_panel_1")
			mm.instance_count=N
			var R=118.0+sg*17.0
			var rg=RandomNumberGenerator.new()
			rg.seed=sg+3
			for i in N:
				var a=TAU*i/N
				var d=Vector3(cos(a),rg.randf_range(-.06,.06),sin(a)).normalized()
				mm.set_instance_transform(i,Transform3D(Basis.looking_at(d,Vector3.UP).scaled(Vector3.ONE*(.95+.08*sg)),d*R))
			var mi=MultiMeshInstance3D.new()
			mi.multimesh=mm
			mi.material_override=pm
			var pv=Node3D.new()
			L[1].add_child(pv)
			pv.rotation=Vector3(.5*sg+.1,sg*1.1,.42*sg)
			pv.add_child(mi)
			dn.append(pv)
			spinners.append([pv,.03*(1 if sg%2 else -1)])
	for i in r.belt:
		var a=2.2+i*.22
		var n=dput(1,City.mesh("o_yard_0"),cm,Vector3(cos(a)*690,6,sin(a)*690),.7)
		n.rotation=Vector3(0,-a,0)
		glow_(1,n.position,5.0,Color(1,.75,.4),.1)
	for s in g.sites:
		if s.tier==3:
			var k=r.star(s)
			var c=Realm.STARC[k]
			glow_(2,s.p,[9.0,13.0,12.0,10.0,9.0,15.0,11.0][k],c,[.16,.14,.24,.16,.07,.34,.05][k],[.2,1.0,.2,.4,1.4,.1,0.0][k])
			if k==3:
				glow_(2,s.p+Vector3(3.2,.4,1.0),6.0,Color(1,.8,.5),.16)
			if k==6:
				var bh=dput(2,quad(2.0),sm("ring"),s.p,7.0)
				bh.rotation=Vector3(-1.2,.4,0)
		if s.tier==4 and s.o==0:
			glow_(3,s.p,46.0,Color(1,.78,.42),.07,.9)
		if s.tier==5 and s.o==0:
			glow_(4,s.p,9.0,Color(.75,.5,1),.10,.8)
	for b in r.bridges:
		var p0=r.pos(4,b[0])
		var p1=r.pos(4,b[1])
		var n=22
		for i in n:
			var t=(i+.5)/n
			glow_(3,p0.lerp(p1,t)+Vector3(0,sin(t*PI)*16.0,0),9.0+3.0*sin(i*1.7),Color(1,.62,.95),.16)
func slide_tick(dt):
	for q in spinners:
		if is_instance_valid(q[0]):
			q[0].rotate_object_local(Vector3.UP,dt*q[1])
	# glide from one home to another instead of jumping
	if slide.is_empty():
		return
	slide.t=min(1.0,slide.t+dt/1.7)
	var k=ss(0.0,1.0,slide.t)
	for j in range(1,6):
		home[j]=slide.a[j].lerp(slide.b[j],k)
	if slide.t>=1.0:
		slide={}
# where an area sits on a given zoom level, or null if that level doesn't show it on its own
func spot_of(i,t)->Variant:
	var a=Data.AREAS[i]
	var l=int(a.at[0])
	var k=int(a.at[1])
	if l!=t-1:
		return null
	if l==1:
		return world(1,h0[1]+Data.OFF.get(i,Vector3.ZERO)/40.0)
	return world(l,[null,null,gal_pts,uni_nodes,mul_nodes][l][k])
func update(cd,reach):
	var v1=1.0-lf(9e5,4e6,cd)
	L[1].visible=v1>.01
	var v2=lf(1.6e5,1.2e6,cd)*(1-lf(9e7,4e8,cd))
	L[2].visible=v2>.005
	var v3=lf(1.4e7,1.2e8,cd)*(1-lf(4e10,1.1e11,cd))
	L[3].visible=v3>.005
	var v4=lf(4.5e8,1.1e9,cd)*(1-lf(5e10,1.2e11,cd))
	L[4].visible=v4>.01
	var v5=lf(6e10,1.3e11,cd)
	L[5].visible=cd>2e10
	for m in mats[1]:
		m.set_shader_parameter("fade",v1)
	for q in [[1,v1],[2,v2],[3,v3],[4,v4]]:
		for m in dm[q[0]]:
			m.set_shader_parameter("fade",q[1])
	cor_m.set_shader_parameter("fade",v1*lerpf(sunk*.55,1.0,lf(12000,60000,cd))*dimk)
	var sh=1.0-.86*lf(1.2e7,1.2e8,cd)
	mats[2][0].set_shader_parameter("fade",v2*(.45+.55*lf(1e6,6e6,cd))*(1.0-.45*lf(1.5e7,1e8,cd)))
	mats[2][1].set_shader_parameter("fade",v2*sh)
	mats[2][2].set_shader_parameter("fade",v2*.35*sh)
	mats[3][0].set_shader_parameter("fade",v3*(1.0-.86*lf(1.6e9,1.2e10,cd)))
	mats[3][1].set_shader_parameter("fade",v3*(1.0-.5*lf(1.6e9,1e10,cd)))
	var mw=v4*(1.0-.88*lf(1.2e9,1.05e10,cd))
	for m in mats[4]:
		m.set_shader_parameter("fade",mw if m.shader.resource_path.ends_with("pts.gdshader") else v4*.35)
	var og=lf(2500,16000,cd)*v1
	for n in get_tree().get_nodes_in_group("orbits"):
		n.visible=og>.01
		n.material_override.albedo_color.a=.24*og
	for n in L[1].get_children():
		if n is MeshInstance3D and n.material_override is ShaderMaterial and n.mesh is SphereMesh:
			n.visible=v1>.25
	glow.visible=cd>7000
	glow.material_override.set_shader_parameter("fade",lf(7000,26000,cd)*v1*1.1)
	glow.scale=Vector3.ONE*lerpf(15,26,lf(3e4,2e5,cd))
	for i in range(0,L[5].get_child_count()):
		var n=L[5].get_child(i)
		if n!=flash:
			n.visible=v5>.25
	giant.set_shader_parameter("gain",v5)
	giant.set_shader_parameter("glow",.2+.8*v5)
	flash.material_override.set_shader_parameter("fade",lf(1.4e10,7e10,cd)*(1.0-lf(1.0e11,3.4e11,cd))*2.2)
	flash.scale=Vector3.ONE*lerpf(.25,1.6,lf(1.4e10,9e10,cd))
	if star_pm!=null:
		var sf=v2*(1.0-.7*lf(1.5e7,1e8,cd))
		star_pm.set_shader_parameter("fade",sf)
		star_mark.material_override.set_shader_parameter("fade",sf)
		ship_mark.material_override.set_shader_parameter("fade",sf)
		ring_n.material_override.albedo_color.a=.35*sf
		stars_tick()
	if terr_m:
		terr_m.set_shader_parameter("fade",v2*(1.0-.7*lf(1.5e7,1e8,cd)))
	for n in mul_roads:
		n.visible=v4>.6
	if g!=null and g.get("rc")!=null:
		reach_draw(g.rc,v3)
		reach_draw_mul(g.rc,v4)
	if route_m:
		route_m.set_shader_parameter("fade",v2*(1.0-.7*lf(1.5e7,1e8,cd)))
func tier(cd):
	for i in range(5,0,-1):
		if cd>=[0,62,9500,8e5,8e7,1.15e9][i]:
			return i
	return 0

# ---- your empire seen from the universe: held galaxies glow in your colour, lanes carry the arks' trade home
func reach_draw(rc,v3):
	if rc==null or rc.gal.is_empty():
		return
	var hs=[0]+rc.held.keys()
	while held_n.size()<hs.size():
		var q=put(3,quad(2),sm("sprite"),Vector3.ZERO,30.0)
		q.material_override.set_shader_parameter("col",Vector3(1,.6,.2))
		q.material_override.set_shader_parameter("core",.18)
		q.material_override.set_shader_parameter("rays",1.0)
		held_n.append(q)
	for i in held_n.size():
		held_n[i].visible=i<hs.size() and v3>.05
		if held_n[i].visible:
			var gi=hs[i]
			var n=stars.own.size() if gi==0 and stars!=null else rc.held[gi].n
			held_n[i].position=rc.gal[gi]
			held_n[i].scale=Vector3.ONE*(11.0+2.2*sqrt(float(n)))
			held_n[i].material_override.set_shader_parameter("fade",v3*.45)
	while ark_n.size()<rc.arks.size():
		var q=put(3,quad(2),sm("sprite"),Vector3.ZERO,9.0)
		q.material_override.set_shader_parameter("col",Vector3(.5,1,.8))
		q.material_override.set_shader_parameter("rays",1.0)
		ark_n.append(q)
	for i in ark_n.size():
		ark_n[i].visible=i<rc.arks.size() and v3>.05
		if ark_n[i].visible:
			ark_n[i].position=rc.ark_pos(rc.arks[i])
			ark_n[i].material_override.set_shader_parameter("fade",v3)
	if lane_n==null:
		lane_m=sm("route")
		lane_m.set_shader_parameter("speed",40.0)
		lane_n=put(3,ArrayMesh.new(),lane_m)
	lane_m.set_shader_parameter("fade",v3)
func reach_draw_mul(rc,v4):
	if rc==null or rc.uni.is_empty():
		return
	var hs=[0]+rc.uheld.keys()
	while uheld_n.size()<hs.size():
		var q=put(4,quad(2),sm("sprite"),Vector3.ZERO,12.0)
		q.material_override.set_shader_parameter("col",Vector3(1,.6,.2))
		q.material_override.set_shader_parameter("core",.2)
		q.material_override.set_shader_parameter("rays",1.0)
		uheld_n.append(q)
	for i in uheld_n.size():
		uheld_n[i].visible=i<hs.size() and v4>.05
		if uheld_n[i].visible:
			var ui=hs[i]
			var n=rc.held.size()+1 if ui==0 else rc.uheld[ui].n
			uheld_n[i].position=rc.uni[ui]
			uheld_n[i].scale=Vector3.ONE*(9.0+1.5*sqrt(float(n)))
			uheld_n[i].material_override.set_shader_parameter("fade",v4*.4)
	while rift_n.size()<rc.rifts.size():
		var q=put(4,quad(2),sm("sprite"),Vector3.ZERO,4.0)
		q.material_override.set_shader_parameter("col",Vector3(.8,.5,1))
		q.material_override.set_shader_parameter("rays",1.0)
		rift_n.append(q)
	for i in rift_n.size():
		rift_n[i].visible=i<rc.rifts.size() and v4>.05
		if rift_n[i].visible:
			rift_n[i].position=rc.rift_pos(rc.rifts[i])
			rift_n[i].material_override.set_shader_parameter("fade",v4)
func reach_lanes(rc):
	if rc==null or lane_n==null:
		return
	var V=PackedVector3Array()
	var UV=PackedVector2Array()
	var I=PackedInt32Array()
	var w=3.0
	for b in rc.held:
		var a=0
		var bd=1e18
		for c in [0]+rc.held.keys():
			if c!=b and rc.gal[c].distance_to(rc.gal[b])<bd:
				bd=rc.gal[c].distance_to(rc.gal[b])
				a=c
		var pa=rc.gal[b]
		var pb=rc.gal[a]
		var d=pb-pa
		var L_=d.length()
		var s_=d.cross(Vector3.UP).normalized()*w
		var k=V.size()
		V.append_array([pa-s_,pa+s_,pb+s_,pb-s_])
		UV.append_array([Vector2(0,0),Vector2(0,1),Vector2(L_,1),Vector2(L_,0)])
		I.append_array([k,k+1,k+2,k,k+2,k+3])
	var m=ArrayMesh.new()
	if V.size()>0:
		var arr=[]
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX]=V
		arr[Mesh.ARRAY_TEX_UV]=UV
		arr[Mesh.ARRAY_INDEX]=I
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	lane_n.mesh=m

