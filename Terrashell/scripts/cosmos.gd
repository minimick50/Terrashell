class_name Cosmos extends Node3D
# everything past the bubble network: your star system, and the galaxies around it. each layer has its own unit size;
# all are drawn relative to the camera distance, so one scroll runs from a street to the last galaxy
const U=[1.0,40.0,4000.0,4.0e5,4.0e7,1.3e10]
const VIEW=[34.0,390.0,1.0e5,8.6e6,8.8e8,1.05e10,4.42e11]
const NAMES=["City","Network","Star system","Galaxies"]
const PMAX=30000.0
# where the five galaxies sit round the middle of them, in units of 4,000. the order is the order you cross them in
const GPOS=[Vector3(-690,0,-250),Vector3(20,40,-640),Vector3(740,-30,-190),Vector3(420,50,480),Vector3(-430,-40,520)]
const GR=265.0
var g
var L=[null]
var home=[Vector3.ZERO,Vector3(-400,38,-275),Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var h0=[]
var sun_m
var cor_m
var sunk=1.0
var mats=[[],[],[],[],[],[]]
var planets=[]
var glow
var sunpos=Vector3.ZERO
var P=34.0
var F=Vector3.ZERO
var cdr=34.0
var slide={}
var gspot=[]
var gal_n=[]
var gal_k=-1
var lane_n=[]
var lane_m
var here_n
var dimk=1.0
var dn=[]
var dm={1:[],2:[],3:[],4:[]}
var spinners=[]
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
	for i in range(3,6):
		L[i].visible=false
	system()
	galaxies()
	h0=home.duplicate()
# ---- star system. units of 40
var big_=1.0
var moons=[]
var halo_ring
var disc_m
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
	co.material_override.set_shader_parameter("core",.05)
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
			halo_ring=rg
			rg.rotation=Vector3(-1.25,.3,0)
			mats[1].append(rg.material_override)
	var j_=0
	for q in planets:
		q.i=-1
		q.ty=-1
		if not q.home:
			q.i=j_
			q.ty=j_
			j_+=1
	for q in planets:
		if q.home:
			continue
		# a moon or two each, and a crowd round the giant
		var pv=Node3D.new()
		L[1].add_child(pv)
		pv.position=q.p
		moons.append(pv)
		for i in [1,2,1,4,2,1][q.i]:
			var ax=Node3D.new()
			pv.add_child(ax)
			ax.rotation=Vector3(r.randf_range(-.3,.3),r.randf()*TAU,r.randf_range(-.3,.3))
			var mm_=sm("planet")
			var c_=Color.from_hsv(r.randf_range(.04,.12) if i%2==0 else r.randf_range(.52,.62),.22,r.randf_range(.22,.4))
			mm_.set_shader_parameter("sea",Vector3(c_.r,c_.g,c_.b)*.6)
			mm_.set_shader_parameter("land",Vector3(c_.r,c_.g,c_.b)*.8)
			mm_.set_shader_parameter("land2",Vector3(c_.r,c_.g,c_.b))
			mm_.set_shader_parameter("air",Vector3(.1,.1,.12))
			mm_.set_shader_parameter("band",0.0)
			mm_.set_shader_parameter("clouds",0.0)
			mm_.set_shader_parameter("seed",r.randf()*50.0)
			mm_.set_shader_parameter("sun",-q.p.normalized())
			var mo=MeshInstance3D.new()
			mo.mesh=sp
			mo.material_override=mm_
			mo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mo.position=Vector3(q.r*(1.75+.42*i)*(1.25 if q.name=="Halo" else 1.0),0,0)
			mo.scale=Vector3.ONE*q.r*r.randf_range(.07,.15)*(.6 if q.r>40 else 1.3)
			ax.add_child(mo)
			mo.set_meta("spin",r.randf_range(.05,.16)/(i+1.0))
	var ds=sm("disc")
	var dq=PlaneMesh.new()
	dq.size=Vector2(2,2)
	put(1,dq,ds,Vector3(0,-3,0),1260.0)
	disc_m=ds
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
# ---- the galaxies. units of 4,000. each one is drawn in its own colours, with your way through them as a lit road
func arm(r_,k,sp,rg):
	var w=-log(r_/GR+.02)*3.1+PI*k+rg.randfn()*sp
	return Vector3(cos(w)*r_,0,sin(w)*r_)
func galaxies():
	for q in gal_n:
		for n in q.nodes:
			if is_instance_valid(n):
				n.queue_free()
	for n in lane_n:
		if is_instance_valid(n):
			n.queue_free()
	gal_n=[]
	lane_n=[]
	gspot=[]
	mats[2]=[]
	dark_k="?"
	deep_field()
	var r=RandomNumberGenerator.new()
	r.seed=21+maxi(0,Data.gseed)
	for k in 5:
		var T=Data.THEMES[Data.GAL[k].theme]
		var gc=T.glow
		var tilt=Basis.from_euler(Vector3(r.randf_range(-.35,.35),r.randf()*TAU,r.randf_range(-.3,.3)))
		var PP=PackedVector3Array()
		var CC=PackedColorArray()
		var n_=8000 if k==0 else 6500
		var R=GR*(1.0 if k==0 else r.randf_range(.75,.95))
		for i in n_:
			var d=R*pow(r.randf(),.75)
			var p
			if i%5==0:
				var a=r.randf()*TAU
				d*=.9
				p=Vector3(cos(a)*d,0,sin(a)*d)
			else:
				p=arm(maxf(7.0,d),i%2,.16+.10*r.randf(),r)*(R/GR)
			if i%9==0:
				var v=Vector3(r.randfn(),r.randfn()*.7,r.randfn())*R*.08
				p=v
				d=v.length()
			else:
				p.y=r.randfn()*(7.0*exp(-d/(R*.35))+1.6)
			var t=r.randf()
			var base=Color(1,.8,.58) if d<R*.23 or t<.3 else Color(.62,.76,1.0) if t<.9 else Color(1,.5,.5)
			var c=base.lerp(Color(gc[0],gc[1],gc[2]),.35 if k>0 else .0)
			c.a=(.10+.75*pow(r.randf(),4))*clampf(1.25-d/R,.15,1)
			PP.append(GPOS[k]+tilt*p)
			CC.append(c)
		var pm=sm("pts")
		pm.set_shader_parameter("size",1.7)
		var pn=put(2,points(PP,CC),pm)
		mats[2].append(pm)
		var cm=sm("sprite")
		cm.set_shader_parameter("col",Vector3(1,.72,.45).lerp(Vector3(gc[0],gc[1],gc[2]),.5 if k>0 else 0.0))
		cm.set_shader_parameter("core",.14)
		var cn=put(2,quad(2),cm,GPOS[k],R*.62)
		var sp=GPOS[k]+tilt*(arm(R*.55,0,0,r)+Vector3(0,1.2,0))
		gspot.append(sp)
		# the light and the dust between the stars
		var dm_=sm("galaxy")
		dm_.set_shader_parameter("look",Vector4(.13+k*.17,.9 if k==3 else .5,fposmod(k*.37,1.0),1.0))
		if k>0:
			dm_.set_shader_parameter("hue",Vector3(gc[0],gc[1],gc[2])*.8+Vector3(.12,.14,.2))
		var pl_=PlaneMesh.new()
		pl_.size=Vector2(2,2)
		var dn_=put(2,pl_,dm_,GPOS[k])
		dn_.transform=Transform3D(tilt.scaled(Vector3.ONE*R*1.32),GPOS[k])
		gal_n.append({nodes=[pn,cn,dn_],pm=pm,cm=cm,dm=dm_,tilt=tilt,R=R})
	# the road from one galaxy to the next: through the gate each galaxy's last guardian keeps
	lane_m=sm("route")
	lane_m.set_shader_parameter("speed",30.0)
	for k in 4:
		var V=PackedVector3Array()
		var UV=PackedVector2Array()
		var I=PackedInt32Array()
		var a=gspot[k]
		var b=gspot[k+1]
		var n=48
		var w=2.2
		var up=Vector3(0,(a.distance_to(b))*.12,0)
		var acc=0.0
		var prev=a
		for i in n+1:
			var t=float(i)/n
			var p=a.lerp(b,t)+up*sin(t*PI)
			acc+=p.distance_to(prev)
			prev=p
			var dd=(b-a).normalized()
			var s_=dd.cross(Vector3.UP).normalized()*w
			V.append_array([p-s_,p+s_])
			UV.append_array([Vector2(acc,0),Vector2(acc,1)])
			if i>0:
				var j=V.size()-4
				I.append_array([j,j+1,j+3,j,j+3,j+2])
		var arr=[]
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX]=V
		arr[Mesh.ARRAY_TEX_UV]=UV
		arr[Mesh.ARRAY_INDEX]=I
		var m=ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
		var lm=lane_m.duplicate()
		var ln=put(2,m,lm)
		ln.set_meta("k",k)
		lane_n.append(ln)
	if here_n==null:
		here_n=sm("sprite")
		here_n.set_shader_parameter("col",Vector3(.45,1.0,.75))
		here_n.set_shader_parameter("rays",1.0)
		here_n.set_shader_parameter("core",.09)
	var hn=put(2,quad(2),here_n,Vector3.ZERO,7.0)
	hn.name="here"
	gal_n[0].nodes.append(hn)
	if h0.size()>2:
		h0[2]=gspot[0]
	home[2]=gspot[0]
	lamps()
var field=[]
func deep_field():
	# what's behind them: a great many faint galaxies nobody will ever reach, and the stars between
	for n in field:
		if is_instance_valid(n):
			n.queue_free()
	field=[]
	var r=RandomNumberGenerator.new()
	r.seed=77
	var PP=PackedVector3Array()
	var CC=PackedColorArray()
	for i in 5200:
		var v=Vector3(r.randfn(),r.randfn(),r.randfn()).normalized()*r.randf_range(5200,7600)
		var c=Color(.62,.74,1.0).lerp(Color(1.0,.8,.6),r.randf())
		c.a=.16+.84*pow(r.randf(),5)
		PP.append(v)
		CC.append(c)
	var pm=sm("pts")
	pm.set_shader_parameter("size",1.5)
	var a=put(2,points(PP,CC),pm)
	var q=QuadMesh.new()
	q.size=Vector2(2,2)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=q
	mm.instance_count=150
	for i in 150:
		var v=Vector3(r.randfn(),r.randfn(),r.randfn()).normalized()
		var b=Basis.looking_at(v,Vector3.UP if absf(v.y)<.9 else Vector3.RIGHT)*Basis.from_euler(Vector3(r.randf_range(-1.1,1.1),r.randf_range(-.5,.5),r.randf()*TAU))
		mm.set_instance_transform(i,Transform3D(b.scaled(Vector3.ONE*r.randf_range(45,150)),v*r.randf_range(5000,7000)))
		mm.set_instance_custom_data(i,Color(r.randf(),r.randf(),r.randf(),.22+.5*pow(r.randf(),2.0)))
	var mi=MultiMeshInstance3D.new()
	mi.multimesh=mm
	mi.material_override=sm("galaxy")
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb=AABB(Vector3.ONE*-1e5,Vector3.ONE*2e5)
	L[2].add_child(mi)
	field=[a,mi]
func gal_at(k,i):
	# where one of a galaxy's places lies inside it
	var o=Data.off_of(i)
	return world(2,GPOS[k]+gal_n[k].tilt*(Vector3(o.x,o.y*.4,o.z)*(.86*gal_n[k].R/8300.0)))
func gal_spot(k):
	return world(2,gspot[k])
func gal_centre(k):
	return world(2,GPOS[k])
func gal_edge(k,a_):
	return world(2,GPOS[k]+gal_n[k].tilt*(Vector3(cos(a_),0,sin(a_))*gal_n[k].R*.72))
func theme_planets(k):
	# every galaxy has its own system: the same orbits, different worlds
	gal_k=k
	var T=Data.THEMES[Data.GAL[k].theme]
	var j=0
	for q in planets:
		q.m.set_shader_parameter("seed",q.s+k*3.7)
		if q.home:
			q.n.visible=k==0
			continue
		q.name=T.planets[j%T.planets.size()]
		j+=1
func ss(a,b,x):
	var t=clampf((x-a)/(b-a),0.0,1.0)
	return t*t*(3-2*t)
func lf(a,b,c):
	return ss(log(a),log(b),log(c))
func set_area(i):
	var a=Data.AREAS[i]
	var k=Data.gal_of(i)
	home=h0.duplicate()
	home[1]=h0[1]+Data.off_of(i)/40.0
	home[2]=gspot[k]
	var gw_=Data.THEMES[Data.GAL[k].theme].glow
	disc_m.set_shader_parameter("hue",Vector3(.30,.48,.95).lerp(Vector3(gw_[0],gw_[1],gw_[2]),0.0 if k==0 else .6))
	sunk=clampf(pow(home[1].length()/520.0,2.0),.06,1.0)
	glow.position=home[1]
	var s=Data.AREAS[Data.GAL[k].areas[0]].sun
	sun_m.set_shader_parameter("a0",Vector3(s[0],s[1],s[2]))
	sun_m.set_shader_parameter("a1",Vector3(s[3],s[4],s[5]))
	cor_m.set_shader_parameter("col",Vector3(s[0],s[1],s[2])*.6+Vector3(s[3],s[4],s[5])*.35)
	if k!=gal_k:
		theme_planets(k)
	var hn=L[2].get_node_or_null("here")
	if hn:
		hn.position=gspot[k]
	if g!=null and g.rl!=null:
		g.rl.deco()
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
	# what you've built round the planets of this galaxy, where you can see it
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
	var k=gal_k
	for p in planets:
		if p.home:
			p.m.set_shader_parameter("lights",mini(5,1+g.total_bubbles()/8)*.2 if k==0 else 0.0)
			continue
		var s=r.site(k,p.i)
		var q=r.st(s)
		var F_=r.built(s)
		p.m.set_shader_parameter("lights",(.15+.17*F_.size())*(1.0 if s.o==0 else 0.0)*(.35 if p.name in ["Colossus"] or p.ty==3 else 1.0))
		for i in F_.size():
			var f=Realm.FAC[F_[i].id]
			var pv=Node3D.new()
			L[1].add_child(pv)
			pv.position=p.p
			pv.set_meta("pl",1)
			pv.scale=Vector3.ONE*big_
			pv.rotation=Vector3(.25+i*.37,i*2.1,.1*i)
			dn.append(pv)
			spinners.append([pv,.05+.02*(i%3)])
			for j in int(F_[i].lv):
				var n=MeshInstance3D.new()
				n.mesh=City.mesh(f.mesh)
				City.skin(n,cm)
				n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var a_=j*2.09
				n.position=Vector3(cos(a_),0,sin(a_))*p.r*(1.35+.18*i)
				n.rotation.y=-a_
				n.scale=Vector3.ONE*(.16+p.r*.0042)*(1.0+.15*j)
				pv.add_child(n)
				var gm=sm("sprite")
				gm.set_shader_parameter("col",Vector3(f.c[0],f.c[1],f.c[2]))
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
	if r.sun>0 and k==0:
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
	if k==0:
		for i in r.belt:
			var a=2.2+i*.22
			var n=dput(1,City.mesh("o_yard_0"),cm,Vector3(cos(a)*690,6,sin(a)*690),.7)
			n.rotation=Vector3(0,-a,0)
			glow_(1,n.position,5.0,Color(1,.75,.4),.1)
func slide_tick(dt):
	for q in spinners:
		if is_instance_valid(q[0]):
			q[0].rotate_object_local(Vector3.UP,dt*q[1])
	for q in moons:
		if q.visible:
			for a in q.get_children():
				a.rotate_object_local(Vector3.UP,dt*float(a.get_child(0).get_meta("spin")))
	# glide from one home to another instead of jumping
	if slide.is_empty():
		return
	slide.t=min(1.0,slide.t+dt/1.7)
	var k=ss(0.0,1.0,slide.t)
	for j in range(1,6):
		home[j]=slide.a[j].lerp(slide.b[j],k)
	if slide.t>=1.0:
		slide={}
var lamp_n=[]
var way_m=[]
func ribbon(R):
	# lit roads, all in one mesh: [points, colour, how many lamps along it]. the shader turns each to face you, and says how wide
	var V=PackedVector3Array()
	var N=PackedVector3Array()
	var UV=PackedVector2Array()
	var C=PackedColorArray()
	var I=PackedInt32Array()
	for q in R:
		var P_=q[0]
		for i in P_.size():
			var d=(P_[mini(i+1,P_.size()-1)]-P_[maxi(i-1,0)]).normalized()
			var u=q[2]*i/maxf(1.0,P_.size()-1.0)
			V.append_array([P_[i],P_[i]])
			N.append_array([d,d])
			UV.append_array([Vector2(u,0),Vector2(u,1)])
			C.append_array([q[1],q[1]])
			if i>0:
				var j=V.size()-4
				I.append_array([j,j+1,j+3,j,j+3,j+2])
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=V
	arr[Mesh.ARRAY_NORMAL]=N
	arr[Mesh.ARRAY_TEX_UV]=UV
	arr[Mesh.ARRAY_COLOR]=C
	arr[Mesh.ARRAY_INDEX]=I
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	return m
# ---- between one place and the next: the lanes you've opened, lit, and a glow over everywhere anybody lives
var ways_n=[]
var ways_k=""
var ways_t=0.0
var ways_mat=null
func ways():
	var k=Data.gal_of(g.view)
	var A=Data.GAL[k].areas.filter(func(i): return i<g.areas.size() and (g.wd.has(i) or g.areas[i].won))
	var key=str(k)+str(A.map(func(i): return [i,g.areas[i].won,g.nt.holds(i)]))+str(g.gt.beaten())
	if key==ways_k:
		return
	ways_k=key
	for n in ways_n:
		if is_instance_valid(n):
			n.queue_free()
	ways_n=[]
	var R=[]
	for i in A:
		for o in Data.AREAS[i].to:
			if not o in A or not g.gt.open(i,o):
				continue
			var a=h0[1]+Data.off_of(i)/40.0
			var b=h0[1]+Data.off_of(o)/40.0
			var d=a.distance_to(b)
			var both=g.areas[i].won and g.areas[o].won
			var P_=PackedVector3Array()
			for n in 17:
				P_.append(a.lerp(b,n/16.0)+Vector3(0,sin(PI*n/16.0)*d*.06,0))
			R.append([P_,Color(1.0,.68,.32,1.0) if both else Color(1.0,.30,.18,.8) if g.areas[i].won or g.areas[o].won else Color(.5,.45,.6,.4),clampf(d/9.0,4.0,16.0)])
	if R.size()>0:
		ways_mat=sm("way")
		ways_n.append(put(1,ribbon(R),ways_mat))
	var tc=Color(Data.THEMES[Data.GAL[k].theme].col)
	for i in A:
		if i==g.view:
			continue
		var gm=sm("sprite")
		var c=Color(1.0,.66,.32) if g.safe(i) else Color(.42,.26,1.0) if g.nt.holds(i) else tc
		gm.set_shader_parameter("col",Vector3(c.r,c.g,c.b)*(.75 if g.areas[i].won or g.nt.holds(i) else .45))
		gm.set_shader_parameter("core",.09)
		var n=put(1,quad(2),gm,h0[1]+Data.off_of(i)/40.0)
		n.set_meta("glow",1)
		ways_n.append(n)
var dark_n=[]
var dark_m=[]
var dark_k=""
func darks():
	# the Long Night, lying across the galaxies it has got into
	var key=str(g.nt.D.keys())+str(g.nt.heart) if g.nt.on else ""
	if key==dark_k and dark_n.all(func(n): return is_instance_valid(n)):
		return
	dark_k=key
	for n in dark_n:
		if is_instance_valid(n):
			n.queue_free()
	dark_n=[]
	dark_m=[]
	if key=="" or gal_n.size()<5:
		return
	for s in g.nt.D:
		var i=int(s)
		var k=Data.gal_of(i)
		var o=Data.off_of(i)
		var m=sm("dark")
		m.render_priority=8
		m.set_shader_parameter("seed",float((i*37)%101)*.71)
		m.set_shader_parameter("deep",1.0 if i==g.nt.heart else 0.0)
		dark_m.append(m)
		dark_n.append(put(2,quad(2),m,GPOS[k]+gal_n[k].tilt*(Vector3(o.x,o.y*.4,o.z)*(.86*gal_n[k].R/8300.0)),gal_n[k].R*(.80 if i==g.nt.heart else .50)))
func lamps():
	# the Lamp Road, as far as it's built
	for n in lamp_n:
		if is_instance_valid(n):
			n.queue_free()
	lamp_n=[]
	way_m=[]
	if g==null or gspot.size()<5:
		return
	for k in 5:
		if not g.nt.lit(k):
			continue
		# a lantern big enough to see from here
		var bm=sm("sprite")
		bm.set_shader_parameter("col",Vector3(1.0,.74,.38))
		bm.set_shader_parameter("core",.07)
		bm.set_shader_parameter("rays",1.0)
		bm.render_priority=9
		lamp_n.append(put(2,quad(2),bm,gspot[k]+Vector3(0,14,0),105.0))
	for k in 4:
		var n_=g.cw.piers(k)
		if n_==0:
			continue
		var a=gspot[k]
		var b=gspot[k+1]
		var up=Vector3(0,a.distance_to(b)*.12,0)
		var end_=1.0 if n_>=Causeway.PIERS else (n_-.5)/Causeway.PIERS
		var T_=PackedVector3Array()
		for i in 49:
			var t_=end_*i/48.0
			T_.append(a.lerp(b,t_)+up*sin(t_*PI)+Vector3(0,.4,0))
		var rm=sm("way")
		rm.set_shader_parameter("pace",.22)
		var c_=Color(1.0,.70,.32,1.0 if g.cw.held(k) else .25)
		lamp_n.append(put(2,ribbon([[T_,c_,24.0*end_]]),rm))
		way_m.append(rm)
		for i in n_:
			var t_=(i+.5)/Causeway.PIERS
			var lm_=sm("sprite")
			lm_.set_shader_parameter("col",Vector3(1.0,.70,.32) if g.cw.held(k) else Vector3(.5,.16,.10))
			lm_.set_shader_parameter("core",.13)
			lm_.set_shader_parameter("rays",.7)
			lamp_n.append(put(2,quad(2),lm_,a.lerp(b,t_)+up*sin(t_*PI)+Vector3(0,.6,0),30.0))
# where an area sits on the system map, or null if it's in another galaxy
func spot_of(i,t)->Variant:
	if t!=2 or g==null or not Data.same(i,g.view):
		return null
	return world(1,h0[1]+Data.off_of(i)/40.0)
func update(cd,reach):
	var v1=1.0-lf(9e5,4e6,cd)
	L[1].visible=v1>.01
	var v2=lf(1.6e5,1.2e6,cd)
	L[2].visible=v2>.005
	for m in mats[1]:
		m.set_shader_parameter("fade",v1)
	for q in [[1,v1],[2,v2]]:
		for m in dm[q[0]]:
			m.set_shader_parameter("fade",q[1])
	disc_m.set_shader_parameter("fade",v1*.72*lf(9000,40000,cd))
	cor_m.set_shader_parameter("fade",v1*lerpf(sunk*.26,.8,lf(12000,60000,cd))*dimk)
	var gk=Data.gal_of(g.view) if g!=null else 0
	var far_=lf(2.2e6,7e6,cd)
	for k in gal_n.size():
		var q=gal_n[k]
		var known=g==null or g.gal_known(k)
		var me=k==gk
		q.pm.set_shader_parameter("fade",v2*(.45+.55*lf(1e6,6e6,cd))*(1.0 if me else .8 if known else .4))
		q.cm.set_shader_parameter("fade",v2*(1.0-.75*far_)*(.6 if me else .45 if known else .22))
	for k in gal_n.size():
		var sh_=g.nt.shade(k) if g!=null else 1.0
		gal_n[k].dm.set_shader_parameter("fade",v2*(.25+.5*far_)*(1.0 if g==null or g.gal_known(k) else .55)*sh_)
		if sh_<1.0:
			gal_n[k].pm.set_shader_parameter("fade",v2*(.45+.55*lf(1e6,6e6,cd))*sh_)
	for n in field:
		if is_instance_valid(n):
			n.material_override.set_shader_parameter("fade",far_*v2)
	if here_n:
		here_n.set_shader_parameter("fade",v2*(.6+.4*sin(Time.get_ticks_msec()*.004)))
	for n in lane_n:
		var k=int(n.get_meta("k"))
		var st=g.gal_state(k) if g!=null else 0
		n.material_override.set_shader_parameter("fade",v2*([.12,.45,1.0][st]))
		n.material_override.set_shader_parameter("col",[Vector3(.5,.45,.4),Vector3(1.0,.45,.3),Vector3(1.0,.75,.35)][st])
	# the Lamp Road keeps its width on the screen, near enough, however far off it is
	for m in dark_m:
		m.set_shader_parameter("fade",v2*(.35+.65*far_))
	for m in way_m:
		m.set_shader_parameter("wide",clampf(cd/1.0e7,.02,1.6)*11.0)
		m.set_shader_parameter("fade",v2)
	if g!=null and cd>900.0:
		if Time.get_ticks_msec()*.001-ways_t>1.5:
			ways_t=Time.get_ticks_msec()*.001
			darks()
			ways()
		var wf=lf(1100,2600,cd)*(1.0-lf(5e4,1.6e5,cd))
		if ways_mat!=null:
			ways_mat.set_shader_parameter("wide",cd*.00012)
			ways_mat.set_shader_parameter("fade",wf*lerpf(.8,.5,lf(9000,20000,cd)))
		for n in ways_n:
			if not is_instance_valid(n):
				continue
			n.visible=wf>.01
			if n.has_meta("glow"):
				n.scale=Vector3.ONE*cd*.00085
				n.material_override.set_shader_parameter("fade",wf)
	else:
		for n in ways_n:
			if is_instance_valid(n):
				n.visible=false
	var og=lf(2500,16000,cd)*v1
	for n in get_tree().get_nodes_in_group("orbits"):
		n.visible=og>.01
		n.material_override.albedo_color.a=.24*og
	for n in L[1].get_children():
		if n is MeshInstance3D and n.material_override is ShaderMaterial and n.mesh is SphereMesh:
			n.visible=v1>.25 and (n.visible or true)
	for q in planets:
		if q.home:
			q.n.visible=v1>.25 and gal_k==0
	var bg_=lerpf(1.0,1.85,lf(14000,42000,cd))
	if absf(bg_-big_)>.002 or bg_!=big_ and (bg_==1.0 or bg_==1.85):
		big_=bg_
		for q in planets:
			if not q.home:
				q.n.scale=Vector3.ONE*q.r*big_
		if halo_ring!=null:
			halo_ring.scale=Vector3.ONE*118.0*big_
		for q in dn:
			if is_instance_valid(q) and q.has_meta("pl"):
				q.scale=Vector3.ONE*big_
	for q in moons:
		q.visible=v1>.25
		q.scale=Vector3.ONE*big_
	glow.visible=cd>7000
	glow.material_override.set_shader_parameter("fade",lf(7000,26000,cd)*v1*1.1)
	glow.scale=Vector3.ONE*lerpf(15,26,lf(3e4,2e5,cd))
func tier(cd):
	for i in range(3,0,-1):
		if cd>=[0,62,9500,8e5][i]:
			return i
	return 0

