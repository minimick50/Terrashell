class_name Rocks
extends RefCounted
# every loose rock is a real one: it has something in it, it can be mined down to nothing, and a day later there is another
const DAY=1440.0          # seconds of play. one game day
const KINDS=["ore","ore","ore","metal","metal","water","crystal","energy"]
const TINT={ore=Color(1.15,.86,.62),metal=Color(1.02,1.04,1.12),water=Color(.72,1.02,1.42),crystal=Color(.66,.80,1.75),energy=Color(1.7,.72,.95)}
const FINDS=["part","relicore","pod","nest","void"]
var g
var R=[]            # {p,s,k,left,max,b,i,gone,find,hp}
var grp=[]          # multimesh instances
var grid={}
var back=0.0
func clear():
	for m in grp:
		if is_instance_valid(m): m.queue_free()
	R=[]
	grp=[]
	grid={}
static var mats_={}
static func mat_(k):
	if not mats_.has(k):
		var m=City.city_mat()
		m.set_shader_parameter("tscale",.8)
		m.set_shader_parameter("gain",.62)
		var c=TINT[k]
		m.set_shader_parameter("tint",Color(c.r,c.g,c.b)*.85)
		mats_[k]=m
	return mats_[k]
func build(area,st={}):
	# the same rocks every time for the same place, minus the ones you've mined
	clear()
	var a=Data.AREAS[area]
	var r=RandomNumberGenerator.new()
	r.seed=4100+area*37
	var K=KINDS.duplicate()
	for k in a.mul:
		if k in ["ore","metal","crystal","water","energy"]: K+=[k,k,k]
	var belts=[[78,24,1.0],[118,26,1.0],[172,30,1.1],[235,34,1.2],[300,36,1.3],[370,40,1.4]]
	for q in belts: q[0]*=Data.SP; q[1]=int(q[1]*1.8)
	var ok=func(p,s): return not g.cities.any(func(c): return c.position.distance_to(p)<c.radius()+9.0+s) and not g.portals.any(func(q): return q.pos.distance_to(p)<34.0+s) and not g.signals.any(func(q): return q.pos.distance_to(p)<16.0+s)
	for b in belts.size():
		var a0=r.randf()*TAU
		var arc=r.randf_range(.8,1.9)
		var y0=r.randf_range(-26,26)*Data.SP
		var vein=K[r.randi()%K.size()]
		for i in belts[b][1]:
			var an=a0+r.randfn()*arc*.42
			var d=belts[b][0]+r.randfn()*13.0*Data.SP*.7
			var p=Vector3(cos(an)*d,y0+r.randfn()*8.0*Data.SP*.6+sin(an*2.0)*10.0*Data.SP,sin(an)*d)
			var s=(.55+pow(r.randf(),3.0)*4.6)*belts[b][2]
			var k=vein if r.randf()<.55 else K[r.randi()%K.size()]
			var f=""
			if s>3.4 and r.randf()<.34: f=FINDS[r.randi()%FINDS.size()]
			var rb=Basis.from_euler(Vector3(r.randf()*6.0,r.randf()*6.0,r.randf()*6.0))
			var mx=float(int(26.0*pow(s,2.1)*Data.PAY[a.t]*(.55 if k=="crystal" else 1.0)))
			if not ok.call(p,s): continue
			R.append({p=p,s=s,k=k,left=mx,max=mx,b=rb,gone=0.0,find=f,id=R.size(),sh=0.0})
	for id in st:
		var i=int(id)
		if i>=R.size(): continue
		R[i].left=float(st[id][0])
		R[i].gone=float(st[id][1])
		if st[id].size()>2 and st[id][2]: R[i].find=""
	for k in TINT:
		for v in 3:
			var l=R.filter(func(q): return q.k==k and int(q.id)%3==v)
			if l.is_empty(): continue
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=City.mesh("rock%d_0"%v if ResourceLoader.exists("res://meshes/rock%d_0.res"%v) else "asteroid_1")
			mm.instance_count=l.size()
			var mi=MultiMeshInstance3D.new()
			mi.multimesh=mm
			# the designed rocks keep their own colours, washed toward the kind of rock
			if City.std(mm.mesh): var c=TINT[k]; mi.set_instance_shader_parameter("tint",Vector3.ONE.lerp(Vector3(c.r,c.g,c.b),.65))
			else: mi.material_override=mat_(k)
			mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb=AABB(Vector3.ONE*-700,Vector3.ONE*1400)
			g.net.add_child(mi)
			grp.append(mi)
			for j in l.size():
				l[j].mm=mm
				l[j].j=j
	for q in R:
		put(q)
		var c=cell(q.p)
		if not grid.has(c): grid[c]=[]
		grid[c].append(q)
func cell(p): return Vector3i(int(floor(p.x/40.0)),int(floor(p.y/40.0)),int(floor(p.z/40.0)))
func near(p,r):
	var o=[]
	var c=cell(p)
	var n=int(ceil(r/40.0))
	for x in range(-n,n+1):
		for y in range(-n,n+1):
			for z in range(-n,n+1):
				for q in grid.get(c+Vector3i(x,y,z),[]):
					if q.left>0.0 and q.p.distance_to(p)<r+q.s: o.append(q)
	return o
func size(q): return q.s*(.38+.62*pow(maxf(0.0,q.left/maxf(1.0,q.max)),.45))
func put(q):
	if not q.has("mm"): return
	var s=size(q) if q.left>0.0 else 0.0001
	q.mm.set_instance_transform(q.j,Transform3D(q.b.scaled(Vector3.ONE*s),q.p))
func snap():
	var o={}
	for q in R:
		if q.left<q.max: o[str(q.id)]=[snappedf(q.left,.1),snappedf(q.gone,.1),q.find==""]
	return o
func take(q,v):
	var x=minf(v,q.left)
	q.left-=x
	put(q)
	if q.left<=0.0: done(q)
	elif q.find!="" and q.left<q.max*.45: crack(q)
	return x
func done(q):
	q.gone=g.T+DAY
	if g.cur==g.view:
		g.boom(q.p,q.s*.6,true)
		g.wreckage(q.p,q.s*.7,Vector3.ZERO)
	g.stats_.rocks=g.stats_.get("rocks",0)+1
func crack(q):
	# some of the big ones aren't only rock
	var f=q.find
	q.find=""
	var k=Data.PAY[g.tier_()]
	if g.cur==g.view:
		g.boom(q.p,q.s*.5)
		g.ring(q.p,q.s*2.2)
	match f:
		"part": g.hg.found(g.hg.roll(g.hg.drop_tier(),.1),"Inside the rock")
		"relicore":
			var n=int(40*k)
			g.res.crystal+=n
			g.res.rp+=int(18*k)
			g.notify("A geode, bigger than a house. +%d crystal, +%d research."%[n,18*k],"9fb8ff")
		"pod":
			g.hg.hands+=6.0
			g.notify("There was a sleeper pod in the rock. Six people, very confused, asking for breakfast.","8fd07a")
		"nest":
			g.notify("Something was living in that one. It isn't pleased.","ff9a7a")
			for i in 2+g.tier_()/2:
				var s=g.add_ship("fighter" if i else "corvette",2,q.p+Vector3(randf_range(-6,6),randf_range(-3,3),randf_range(-6,6)))
				s.home=q.p
				s.title="Rock dweller"
		"void":
			g.add_signal({type="anomaly",pos=q.p+Vector3(0,q.s*3.0,0),seen=true,done=false,sub="home",v=randi()%3})
			g.notify("The rock was folded round something. It's still folding.","c79bff")
func tick(dt):
	back-=dt
	if back>0.0: return
	back=4.0
	for q in R:
		if q.left<=0.0 and q.gone>0.0 and g.T>q.gone:
			# it drifts in from further out, and it's a different rock
			if g.ships.any(func(s): return s.position.distance_to(q.p)<q.s+9.0) or g.cities.any(func(c): return c.position.distance_to(q.p)<c.radius()+6.0+q.s): continue
			q.gone=0.0
			q.left=q.max
			if q.s>3.4 and randf()<.30: q.find=FINDS.pick_random()
			put(q)
func pick(mp):
	if g.cd>520.0 and g.pilot==null: return null
	var best=null
	var bd=1e9
	for q in R:
		if q.left<=0.0 or g.cam.is_position_behind(q.p): continue
		var p=g.cam.unproject_position(q.p)
		var r=maxf(9.0,g.cam.unproject_position(q.p+g.cam.global_basis.x*size(q)).distance_to(p)+4.0)
		var d=p.distance_to(mp)
		if d<r and d/r<bd:
			bd=d/r
			best=q
	return best
func best_for(s,k=""):
	# what a mining ship would choose: near, big, and not somebody else's
	var b=null
	var bs=1e9
	for q in R:
		if q.left<=0.0 or (k!="" and q.k!=k): continue
		if s.cls=="miner" and q.s>4.6: continue
		var d=q.p.distance_to(s.position)+q.p.length()*.5-minf(40.0,q.left*.06)*(2.5 if s.cls=="barge" else 1.0)
		d+=90.0*g.ships.filter(func(o): return o!=s and o.rk_==q).size()
		if g.gt.sleepers.any(func(b2): return g.valid(b2.s) and b2.c.distance_to(q.p)<70.0): d+=400.0
		if d<bs:
			bs=d
			b=q
	return b
func push(p,r):
	# the way out of any rock this sphere is touching
	var o=Vector3.ZERO
	for q in near(p,r):
		var d=p-q.p
		var m=size(q)*1.05+r
		var L=d.length()
		if L<m and L>.01: o+=d/L*(m-L)
	return o
func name_of(q): return ("Great " if q.s>3.4 else "")+{ore="ore rock",metal="metal rock",water="ice rock",crystal="crystal rock",energy="plasma rock"}[q.k]
