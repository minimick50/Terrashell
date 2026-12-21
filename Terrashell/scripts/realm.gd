class_name Realm
extends RefCounted
# the planets of every galaxy you reach. claim one, then give it up to three jobs, the way a city has buildings
var g
var S={}
var sites=[]
var sun=0
var sun_t=0.0
var belt=0
var comet=null
var next_=320.0
var sum={}
var flat={}
const SLOTS=3
const TYPES=["Molten world","Green world","Iron world","Gas giant","Ringed world","Ice world"]
const TYPED=["The ground is already molten. Somebody just has to point it.","Wet, warm and growing things nobody planted.","Mostly iron. It was asking for it.","Storms you could drop a city into.","A ring of ice and crystal round a cold rock.","Clean, deep and endless ice."]
# a planet's jobs. ty is the planet type it suits (-1 for any). fx is per level, x is per second per level.
const FAC={
	smelter={name="Smelters",d="Point the lava at the ore.",ty=0,fx={r_metal=.04},x={metal=.40},mesh="o_yard_0",c=[1,.5,.2]},
	mirrors={name="Mirror farms",d="Fields of glass, aimed at the sun.",ty=0,fx={r_energy=.04},x={energy=.50},mesh="o_panel_1",c=[1,.85,.4]},
	deep_lab={name="The deep lab",d="Questions you can only ask at four hundred degrees.",ty=0,fx={r_rp=.03},x={rp=.06},mesh="o_ring_0",c=[.8,.6,1]},
	farms={name="The long farms",d="One crop, horizon to horizon.",ty=1,fx={r_food=.05},x={food=.50},mesh="o_ring_0",c=[.6,1,.4]},
	wild={name="Leave it wild",d="A whole planet with no job. People visit, and come back kinder.",ty=1,fx={mood=2,xp=.03},x={},mesh="o_ring_0",c=[.5,1,.6]},
	harbour={name="Harbour world",d="Every ship stops here, and every ship spends.",ty=1,fx={r_cr=.03},x={cr=.70},mesh="o_yard_0",c=[1,.8,.4]},
	quarry={name="Quarries",d="Take the mountains down a level at a time.",ty=2,fx={r_ore=.05},x={ore=.60,metal=.10},mesh="o_yard_0",c=[1,.6,.3]},
	proving={name="Proving grounds",d="Somewhere to miss on purpose.",ty=2,fx={dmg=.02,xp=.04},x={},mesh="o_ring_0",c=[1,.4,.3]},
	old_city={name="The old city",d="Somebody lived here first. They were good with their hands.",ty=2,fx={craft=.02,r_circuits=.03},x={circuits=.05},mesh="o_ring_0",c=[.6,1,.85]},
	skimmers={name="Skimmers",d="Ships that breathe in storms and breathe out fuel.",ty=3,fx={r_energy=.05},x={energy=.60},mesh="o_skim_0",c=[.5,.85,1]},
	moon_yards={name="Moon yards",d="Eleven moons, eleven docks.",ty=3,fx={yard=.06,r_hull=.03},x={hull=.08},mesh="o_yard_0",c=[1,.75,.45]},
	storm_watch={name="Storm watch",d="The weather here has been trying to say something.",ty=3,fx={r_rp=.03},x={rp=.05},mesh="o_ring_0",c=[.7,.7,1]},
	ring_mines={name="Ring mines",d="Pick a piece. It's all crystal.",ty=4,fx={r_crystal=.05},x={crystal=.16},mesh="o_skim_0",c=[.6,.75,1]},
	promenade={name="The promenade",d="Best view in the system. Book early.",ty=4,fx={r_cr=.03,mood=1},x={cr=.40},mesh="o_ring_0",c=[1,.85,.5]},
	archive={name="The archive",d="Nothing rusts up here. They're keeping everything.",ty=4,fx={r_rp=.025,survey=.05},x={rp=.04},mesh="o_ring_0",c=[.85,.7,1]},
	ice_works={name="Ice works",d="Clean water, by the mountain.",ty=5,fx={r_water=.05},x={water=.50},mesh="o_yard_0",c=[.6,.9,1]},
	vaults={name="Cold vaults",d="Circuits like it cold.",ty=5,fx={r_circuits=.05},x={circuits=.07,crystal=.03},mesh="o_ring_0",c=[.6,1,.9]},
	listening={name="The listening field",d="Ten thousand dishes, and a man who makes tea.",ty=5,fx={sensor=.07,survey=.05},x={},mesh="o_ring_0",c=[.7,.9,1]},
	# any planet, once your people have worked out how
	dock={name="Orbital dock",d="A berth in the sky, and crews to mend what comes in. One more berth, repairs 8% faster.",ty=-1,fx={cap=1,repair=.08},x={},mesh="o_yard_0",c=[1,.8,.5],need="orbital_docks"},
	guns={name="Planet guns",d="Batteries dug into the rock, pointing out. Bubble guns hit 6% harder everywhere.",ty=-1,fx={cityguns=.06},x={ammo=.15},mesh="o_ring_0",c=[1,.45,.35],need="planet_guns"},
	trade={name="Trade station",d="A market in orbit that never closes.",ty=-1,fx={trade=.01},x={cr=.9},mesh="o_yard_0",c=[1,.85,.4],need="trade_stations"}}
const SUN=[["The first mirrors","Four hundred panels, and the first free light."],["The inner ring","You can see it from Emberhold now, as a thin bright line."],["The lattice","Children draw the sun with a net round it."],["The great weave","It's dimmer outside and much brighter inside."],["The lantern","A star with a shade on it. You can turn it down at night."]]
func reset():
	S={}
	sun=0
	sun_t=0.0
	belt=0
	comet=null
	next_=320.0
	sum={}
	flat={}
	make_sites()
	recount()
func make_sites():
	sites=[]
	if g==null or g.cosmos==null:
		return
	for k in 5:
		var T=Data.THEMES[Data.GAL[k].theme]
		for p in g.cosmos.planets:
			if p.home:
				continue
			sites.append({tier=2,k=k,i=p.i,ty=p.ty,name=T.planets[p.i%T.planets.size()],p=p.p,r=p.r,o=-1,left=0.0})
	g.sites=sites
func key(s):
	return "%d:%d"%[s.k,s.i]
func site(k,i):
	for s in sites:
		if s.k==k and s.i==i:
			return s
	return null
func nodes(k):
	return sites.filter(func(s): return s.k==k)
func st(s):
	var k=key(s)
	if not S.has(k):
		S[k]={f=[]}
	return S[k]
func built(s):
	return st(s).f
func dump():
	return {s=S,sun=sun,st=sun_t,belt=belt,nx=next_,ow=sites.map(func(q): return [q.o,q.left])}
func undump(d):
	make_sites()
	S={}
	if d.is_empty():
		recount()
		return
	var old=d.get("s",{})
	for k in old:
		var q=old[k]
		if q.has("use"):
			# a planet from before galaxies: what it was for becomes its first job, at a level to match
			var i=int(k.split(":")[1])
			if int(q.get("lv",0))<=0 or int(q.get("use",-1))<0 or not k.begins_with("2:"):
				continue
			var s=site(0,i)
			if s==null:
				continue
			var ids=options_native(s)
			S[key(s)]={f=[{id=ids[clampi(int(q.use),0,ids.size()-1)],lv=clampi(int(ceil(int(q.lv)/2.0)),1,3)}]}
			s.o=0
		else:
			var f=[]
			for x in q.get("f",[]):
				f.append({id=str(x.id),lv=int(x.lv)})
			S[k]={f=f}
	sun=int(d.get("sun",0))
	sun_t=float(d.get("st",0.0)) if typeof(d.get("st",0.0)) in [TYPE_FLOAT,TYPE_INT] else 0.0
	belt=int(d.get("belt",0))
	next_=float(d.nx) if typeof(d.get("nx")) in [TYPE_FLOAT,TYPE_INT] else 320.0
	var ow=d.get("ow",[])
	if ow.size()==sites.size() and ow.size()>0 and ow[0] is Array:
		for i in sites.size():
			sites[i].o=int(ow[i][0])
			sites[i].left=float(ow[i][1])
	else:
		for k in S:
			var a=k.split(":")
			var s=site(int(a[0]),int(a[1]))
			if s!=null:
				s.o=0
	recount()
# ---------------------------------------------------------------- what it adds up to
func put(fx,k=1.0):
	for q in fx:
		sum[q]=sum.get(q,0.0)+fx[q]*k
func recount():
	sum={}
	flat={}
	for s in sites:
		if s.o!=0:
			continue
		var pay=Data.PAY[Data.GAL[s.k].t]
		flat.cr=flat.get("cr",0.0)+.3*pay
		for f in built(s):
			var F=FAC[f.id]
			put(F.fx,f.lv)
			for x in F.x:
				flat[x]=flat.get(x,0.0)+F.x[x]*f.lv*pay
	if sun>0:
		put({r_energy=.09},sun)
	if sun>=5:
		put({out=.05})
	if belt>0:
		flat.ore=flat.get("ore",0.0)+2.2*belt
		flat.metal=flat.get("metal",0.0)+1.1*belt
		flat.crystal=flat.get("crystal",0.0)+.35*belt
	if g!=null and g.gr!=null:
		g.gr.recount()
# ---------------------------------------------------------------- claiming a planet
func owned_in(k):
	return sites.filter(func(s): return s.k==k and s.o==0).size()
func owned():
	return sites.filter(func(s): return s.o==0).size()
func cost(s):
	var n=owned()+sites.filter(func(q): return q.left>0).size()
	var t=Data.GAL[s.k].t
	var c=Data.COST[t]
	return {cr=int(900*c*pow(1.22,n)*g.pace),metal=int(160*c*pow(1.2,n)*g.pace),energy=int(80*c*pow(1.15,n)*g.pace)}
func time(s):
	return (40.0+12.0*Data.GAL[s.k].t)*g.pace
func why(s):
	if s.o==0:
		return "It's yours."
	if s.left>0:
		return "On the way."
	if not g.gal_known(s.k):
		return "You haven't reached that galaxy."
	if not Data.GAL[s.k].areas.any(func(a): return g.areas[a].won):
		return "Settle one of the places in this galaxy first. The planets are worked from there."
	if sites.filter(func(q): return q.left>0).size()>=1+int(g.gr.v("trips")):
		return "A claim ship is already out."
	return ""
func claim(s):
	var c=cost(s)
	if why(s)!="" or not g.can(c):
		return
	g.pay(c)
	s.left=time(s)
	g.play("click")
	g.notify("A claim ship has left for %s."%s.name,"9fd8ff")
	g.hud.refresh()
func arrive(s):
	s.left=0.0
	s.o=0
	st(s)
	recount()
	deco()
	g.play("build")
	g.notify("%s is yours. Choose what it's for: it has room for three jobs."%s.name,"f2c46d")
	g.hud.refresh()
# ---------------------------------------------------------------- what a planet is for
func options_native(s):
	var o=[]
	for k in FAC:
		if FAC[k].ty==s.ty:
			o.append(k)
	return o
func options(s):
	var o=options_native(s)
	for k in FAC:
		if FAC[k].ty==-1:
			o.append(k)
	return o
func fac_cost(s,id,lv=1):
	var n=0
	for q in sites:
		if q.o==0:
			n+=built(q).size()
	var c=Data.COST[Data.GAL[s.k].t]*g.pace*pow(1.12,n)*(1.0 if lv<=1 else pow(2.3,lv-1))
	return {cr=int(900*c),metal=int(180*c),crystal=int(40*c),circuits=int(20*c) if lv>1 else 0}
func fac_why(s,id):
	if s.o!=0:
		return "Claim the planet first."
	if built(s).size()>=SLOTS:
		return "All three slots are taken."
	if built(s).any(func(f): return f.id==id):
		return "It already has one."
	var F=FAC[id]
	if F.has("need") and not g.tech.has(F.need):
		return "Research %s first."%Data.TECH[F.need].name
	return ""
func build(s,id):
	var c=fac_cost(s,id)
	if fac_why(s,id)!="" or not g.can(c):
		return
	g.pay(c)
	built(s).append({id=id,lv=1})
	recount()
	deco()
	g.gr.changed()
	g.play("build")
	g.gr.gain("mara",6)
	g.notify("%s: %s are working."%[s.name,FAC[id].name.to_lower()],"f2c46d")
	g.hud.refresh()
func up_cost(s,j):
	var f=built(s)[j]
	return fac_cost(s,f.id,int(f.lv)+1)
func upgrade(s,j):
	var f=built(s)[j]
	if int(f.lv)>=3:
		return
	var c=up_cost(s,j)
	if not g.can(c):
		return
	g.pay(c)
	f.lv=int(f.lv)+1
	recount()
	deco()
	g.gr.changed()
	g.play("build")
	g.notify("%s: %s, level %d."%[s.name,FAC[f.id].name.to_lower(),f.lv],"f2c46d")
	g.hud.refresh()
func fac_text(id,lv=1):
	var F=FAC[id]
	var o=[]
	var pct=g.gr.fx_text(mul(F.fx,lv))
	if pct!="":
		o.append(pct)
	for x in F.x:
		o.append("+%.2f %s a second"%[F.x[x]*lv,Data.RNAME[x].to_lower()])
	return ", ".join(o)
func mul(fx,k):
	var o={}
	for x in fx:
		o[x]=fx[x]*k
	return o
# ---------------------------------------------------------------- the home sun and the belt
func sun_cost():
	var k=[1.0,2.6,6.5,15.0,34.0][mini(4,sun)]*g.pace
	return {metal=int(1400*k),crystal=int(260*k),circuits=int(150*k),energy=int(500*k)}
func build_sun():
	var c=sun_cost()
	if sun>=5 or sun_t>0.0 or not g.can(c):
		return
	g.pay(c)
	sun_t=70.0+35.0*sun
	g.play("build")
	g.notify("%s: the tugs have left for the sun."%SUN[sun][0],"f2c46d")
func belt_cost():
	var k=pow(2.1,belt)*g.pace
	return {cr=int(700*k),metal=int(420*k),circuits=int(50*k)}
func build_belt():
	var c=belt_cost()
	if belt>=5 or not g.can(c):
		return
	g.pay(c)
	belt+=1
	recount()
	deco()
	g.play("build")
	g.notify("The belt works has %d line%s running."%[belt,"" if belt==1 else "s"],"f2c46d")
# ---------------------------------------------------------------- time passing
func tick(dt):
	for s in sites:
		if s.left>0.0:
			s.left-=dt
			if s.left<=0.0:
				arrive(s)
	if sun_t>0.0:
		sun_t-=dt
		if sun_t<=0.0:
			sun+=1
			recount()
			deco()
			g.hud.big(SUN[sun-1][0])
			g.notify("%s. %s"%SUN[sun-1],"f2c46d")
			g.play("work")
	if comet!=null:
		comet.t+=dt
		if comet.t>comet.T:
			comet=null
	next_-=dt
	if next_<=0.0:
		next_=randf_range(300,480)*lerpf(1.0,g.pace,.5)
		happen()
# things that happen out there, for you to deal with when you like
func happen():
	var own=sites.filter(func(s): return s.o==0)
	if comet==null and randf()<.45:
		var a=randf()*TAU
		comet={a=Vector3(cos(a),.05,sin(a))*1150.0,b=Vector3(cos(a+2.3),-.04,sin(a+2.3))*1150.0,t=0.0,T=150.0,got=false}
		g.notify("A comet is crossing the system. Zoom out and catch it before it leaves.","9fd8ff")
		return
	if own.is_empty():
		return
	var P=own.pick_random().name
	var k=Data.PAY[2]
	var E=[["Letters from %s"%P,"They've sent a map with their own name on it. They'd like you to use it.",[["Use their name",{mood=6,rel=2},"It's a better name. It takes a week to learn to spell it."],["Keep yours, and send a band",{mood=3,cr=int(-60*k)},"They keep the band. They use both names."]]],
		["The slow plague","A ship from %s is asking to dock. Everyone aboard is yawning."%P,[["Quarantine it, and send food",{food=int(-80*k),hands=6},"They sleep for a fortnight and wake up grateful. Several join the fleet."],["Let them in. It's only yawning",{all=[.92,150.0],mood=8},"Everyone has a lovely long sleep. Very little gets done."]]],
		["The argument over the moon","Two towns on %s both say the small moon is theirs. It's a very small moon."%P,[["Give it to the children",{mood=9},"There's a playground on it now. Nobody argues with a playground."],["Sell it",{cr=int(150*k)},"The buyer wants to paint it."]]]]
	var e=E.pick_random()
	if g.bd.has("rl_"+e[0]):
		return
	var o=[]
	for q in e[2]:
		var c={}
		var fx={}
		for x in q[1]:
			if g.res.has(x) and q[1][x] is int and q[1][x]<0:
				c[x]=-q[1][x]
			else:
				fx[x]=q[1][x]
		var it={l=q[0],fx=fx,r=q[2]}
		if c.size()>0:
			it.c=c
		o.append(it)
	g.bd.add("event",{id="rl_"+e[0],who="stranger",h=e[0],t=e[1],o=o},g.seat(),600.0)
	g.quiet("%s. See Missions."%e[0],"9fd8ff",true)
func catch_():
	var c={energy=int(60*Data.PAY[2])}
	if comet==null or comet.got or not g.can(c):
		return
	g.pay(c)
	comet.got=true
	var k=Data.PAY[clampi(g.tier_(),1,6)]
	var w=int(160*k)
	var x=int(70*k)
	g.res.water+=w
	g.res.crystal+=x
	g.res.rp+=int(30*k)
	g.notify("Caught. +%d water, +%d crystal, +%d research, and a very cold tail."%[w,x,30*k],"9fd8ff")
	g.play("victory")
	comet.T=comet.t+6.0
	g.hud.refresh()
func comet_p():
	return comet.a.lerp(comet.b,comet.t/comet.T)+Vector3(0,30.0*sin(comet.t*.1),0) if comet!=null else Vector3.ZERO
func deco():
	if g!=null and g.cosmos!=null and g.cosmos.gal_k>=0:
		g.cosmos.deco(self)
# ---------------------------------------------------------------- words
func line(s):
	if s.left>0:
		return "A claim ship is on its way"
	if s.o!=0:
		return TYPES[s.ty]+", nobody's"
	var b=built(s)
	if b.is_empty():
		return TYPES[s.ty]+", yours, waiting for a job"
	return ", ".join(b.map(func(f): return FAC[f.id].name+(" %d"%f.lv if f.lv>1 else "")))

