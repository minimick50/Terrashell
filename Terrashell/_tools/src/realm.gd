class_name Realm
extends RefCounted
# the planets of every galaxy you reach. claim one, then give it up to three jobs, the way a city has buildings
var g
var S={}             # "k:i" -> {o=true, f=[{id,lv}, ...]}
var sites=[]         # {tier=2,k,i,name,p,r,ty,o,left}
var sun=0            # stages built round the home sun
var sun_t=0.0
var belt=0
var comet=null       # {a,b,t,T,got}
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
# one great project for each galaxy you finish: five stages, each dearer than the last. built from that galaxy's spoils
const GPROJ={
	raiders=["Emberhold's Charter","Trade charters for every lane in the galaxy. Credits +6% for each stage.",{r_cr=.06}],
	undead=["The Ossuary Lamps","A lamp on every grave, so nothing gets up again. Raids everywhere come 8% less often for each stage.",{calm=.08}],
	machines=["The Great Assembly","Their factories, running for you. Everything is made 5% faster for each stage.",{out=.05}],
	swarm=["The Hive Granary","Their hives, full of your harvest. Food +12%, water +8% and mood +2 for each stage.",{r_food=.12,r_water=.08,mood=2}],
	shard=["The Prism Array","Their lenses, pointed at the sky. Research +8% and ship shields +3% for each stage.",{r_rp=.08,shield=.03}],
	abyss=["The Deep Harbour","Docks in the dark for a bigger navy. Two berths and ship hulls +3% for each stage.",{cap=2,hull=.03}],
	dominion=["The Red Throne Room","Their seat of power, now yours. Everything +4% and ship damage +4% for each stage.",{out=.04,dmg=.04}]}
var gp={}            # galaxy -> stages built
var gp_t={}          # galaxy -> seconds left on the stage being built
func gp_cost(k):
	var n=int(gp.get(k,0)); var c=Data.COST[Data.GAL[k].t]*g.pace*pow(1.7,n)
	return {cr=int(36000*c),metal=int(900*c),crystal=int(200*c),circuits=int(100*c)}
func gp_why(k):
	if int(gp.get(k,0))>=5: return "All five stages are built."
	if gp_t.has(k): return "A stage is being built."
	if not g.gal_done(k): return "Hold every place in %s first."%Data.GAL[k].name
	return ""
func gp_build(k):
	var c=gp_cost(k)
	if gp_why(k)!="" or not g.can(c): return
	g.pay(c); gp_t[k]=(120.0+60.0*int(gp.get(k,0)))*g.pace; g.play("build")
	g.notify("%s: stage %d has begun."%[GPROJ[Data.GAL[k].theme][0],int(gp.get(k,0))+1],"f2c46d"); g.hud.refresh()
const SUN=[["The first mirrors","Four hundred panels, and the first free light."],["The inner ring","You can see it from Emberhold now, as a thin bright line."],["The lattice","Children draw the sun with a net round it."],["The great weave","It's dimmer outside and much brighter inside."],["The lantern","A star with a shade on it. You can turn it down at night."]]
func reset():
	S={}; sun=0; sun_t=0.0; belt=0; comet=null; next_=320.0; sum={}; flat={}; gp={}; gp_t={}
	make_sites()
	recount()
func make_sites():
	sites=[]
	if g==null or g.cosmos==null: return
	for k in 5:
		var T=Data.THEMES[Data.GAL[k].theme]
		for p in g.cosmos.planets:
			if p.home: continue
			sites.append({tier=2,k=k,i=p.i,ty=p.ty,name=T.planets[p.i%T.planets.size()],p=p.p,r=p.r,o=-1,left=0.0})
	g.sites=sites
func key(s): return "%d:%d"%[s.k,s.i]
func site(k,i):
	for s in sites:
		if s.k==k and s.i==i: return s
	return null
func nodes(k): return sites.filter(func(s): return s.k==k)
func st(s):
	var k=key(s)
	if not S.has(k): S[k]={f=[]}
	return S[k]
func built(s): return st(s).f
func dump(): return {s=S,sun=sun,st=sun_t,belt=belt,nx=next_,ow=sites.map(func(q): return [q.o,q.left]),gp=gp,gpt=gp_t}
func undump(d):
	make_sites()
	S={}
	if d.is_empty(): recount(); return
	var old=d.get("s",{})
	for k in old:
		var q=old[k]
		if q.has("use"):
			# a planet from before galaxies: what it was for becomes its first job, at a level to match
			var i=int(k.split(":")[1])
			if int(q.get("lv",0))<=0 or int(q.get("use",-1))<0 or not k.begins_with("2:"): continue
			var s=site(0,i)
			if s==null: continue
			var ids=options_native(s)
			S[key(s)]={f=[{id=ids[clampi(int(q.use),0,ids.size()-1)],lv=clampi(int(ceil(int(q.lv)/2.0)),1,3)}]}
			s.o=0
		else:
			var f=[]
			for x in q.get("f",[]): f.append({id=str(x.id),lv=int(x.lv)})
			S[k]={f=f}
	sun=int(d.get("sun",0)); sun_t=float(d.get("st",0.0)) if typeof(d.get("st",0.0)) in [TYPE_FLOAT,TYPE_INT] else 0.0; belt=int(d.get("belt",0)); next_=float(d.nx) if typeof(d.get("nx")) in [TYPE_FLOAT,TYPE_INT] else 320.0
	gp={}; gp_t={}; for k in d.get("gp",{}): gp[int(k)]=int(d.gp[k])
	for k in d.get("gpt",{}): gp_t[int(k)]=float(d.gpt[k])
	var ow=d.get("ow",[])
	if ow.size()==sites.size() and ow.size()>0 and ow[0] is Array:
		for i in sites.size(): sites[i].o=int(ow[i][0]); sites[i].left=float(ow[i][1])
	else:
		for k in S:
			var a=k.split(":"); var s=site(int(a[0]),int(a[1]))
			if s!=null: s.o=0
	recount()
# ---------------------------------------------------------------- what it adds up to
func put(fx,k=1.0):
	for q in fx: sum[q]=sum.get(q,0.0)+fx[q]*k
func recount():
	sum={}; flat={}
	for s in sites:
		if s.o!=0: continue
		var pay=Data.PAY[Data.GAL[s.k].t]
		flat.cr=flat.get("cr",0.0)+.3*pay
		for f in built(s):
			var F=FAC[f.id]; put(F.fx,f.lv)
			for x in F.x: flat[x]=flat.get(x,0.0)+F.x[x]*f.lv*pay
	for k in gp: put(GPROJ[Data.GAL[int(k)].theme][2],int(gp[k]))
	if sun>0: put({r_energy=.09},sun)
	if sun>=5: put({out=.05})
	if belt>0:
		flat.ore=flat.get("ore",0.0)+2.2*belt; flat.metal=flat.get("metal",0.0)+1.1*belt; flat.crystal=flat.get("crystal",0.0)+.35*belt
	if g!=null and g.gr!=null: g.gr.recount()
# ---------------------------------------------------------------- claiming a planet
func owned_in(k): return sites.filter(func(s): return s.k==k and s.o==0).size()
func owned(): return sites.filter(func(s): return s.o==0).size()
func cost(s):
	var n=owned()+sites.filter(func(q): return q.left>0).size(); var t=Data.GAL[s.k].t; var c=Data.COST[t]
	return {cr=int(900*c*pow(1.22,n)*g.pace),metal=int(160*c*pow(1.2,n)*g.pace),energy=int(80*c*pow(1.15,n)*g.pace)}
func time(s): return (40.0+12.0*Data.GAL[s.k].t)*g.pace
func why(s):
	if s.o==0: return "It's yours."
	if s.left>0: return "On the way."
	if not g.gal_known(s.k): return "You haven't reached that galaxy."
	if not Data.GAL[s.k].areas.any(func(a): return g.areas[a].won): return "Settle one of the places in this galaxy first. The planets are worked from there."
	if sites.filter(func(q): return q.left>0).size()>=1+int(g.gr.v("trips")): return "A claim ship is already out."
	return ""
func claim(s):
	var c=cost(s)
	if why(s)!="" or not g.can(c): return
	g.pay(c); s.left=time(s); g.play("click")
	g.notify("A claim ship has left for %s."%s.name,"9fd8ff"); g.hud.refresh()
func arrive(s):
	s.left=0.0; s.o=0; st(s)
	recount(); deco(); g.play("build")
	g.notify("%s is yours. Choose what it's for: it has room for three jobs."%s.name,"f2c46d"); g.hud.refresh()
# ---------------------------------------------------------------- what a planet is for
func options_native(s): var o=[]; for k in FAC: if FAC[k].ty==s.ty: o.append(k)
	return o
func options(s):
	var o=options_native(s)
	for k in FAC: if FAC[k].ty==-1: o.append(k)
	return o
func fac_cost(s,id,lv=1):
	var n=0
	for q in sites: if q.o==0: n+=built(q).size()
	var c=Data.COST[Data.GAL[s.k].t]*g.pace*pow(1.12,n)*(1.0 if lv<=1 else pow(2.3,lv-1))
	return {cr=int(900*c),metal=int(180*c),crystal=int(40*c),circuits=int(20*c) if lv>1 else 0}
func fac_why(s,id):
	if s.o!=0: return "Claim the planet first."
	if built(s).size()>=SLOTS: return "All three slots are taken."
	if built(s).any(func(f): return f.id==id): return "It already has one."
	var F=FAC[id]
	if F.has("need") and not g.tech.has(F.need): return "Research %s first."%Data.TECH[F.need].name
	return ""
func build(s,id):
	var c=fac_cost(s,id)
	if fac_why(s,id)!="" or not g.can(c): return
	g.pay(c); built(s).append({id=id,lv=1})
	recount(); deco(); g.gr.changed(); g.play("build"); g.gr.gain("mara",6)
	g.notify("%s has a new job: %s."%[s.name,FAC[id].name.to_lower()],"f2c46d"); g.hud.refresh()
func up_cost(s,j): var f=built(s)[j]; return fac_cost(s,f.id,int(f.lv)+1)
func upgrade(s,j):
	var f=built(s)[j]
	if int(f.lv)>=3: return
	var c=up_cost(s,j)
	if not g.can(c): return
	g.pay(c); f.lv=int(f.lv)+1
	recount(); deco(); g.gr.changed(); g.play("build")
	g.notify("%s: %s, level %d."%[s.name,FAC[f.id].name.to_lower(),f.lv],"f2c46d"); g.hud.refresh()
func fac_text(id,lv=1):
	var F=FAC[id]; var o=[]
	var pct=g.gr.fx_text(mul(F.fx,lv))
	if pct!="": o.append(pct)
	for x in F.x: o.append("+%.2f %s a second"%[F.x[x]*lv,Data.RNAME[x].to_lower()])
	return ", ".join(o)
func mul(fx,k): var o={}; for x in fx: o[x]=fx[x]*k
	return o
# ---------------------------------------------------------------- the home sun and the belt
func sun_cost():
	var k=[1.0,2.6,6.5,15.0,34.0][mini(4,sun)]*g.pace
	return {metal=int(1400*k),crystal=int(260*k),circuits=int(150*k),energy=int(500*k)}
func build_sun():
	var c=sun_cost()
	if sun>=5 or sun_t>0.0 or not g.can(c): return
	g.pay(c); sun_t=70.0+35.0*sun; g.play("build")
	g.notify("%s: the tugs have left for the sun."%SUN[sun][0],"f2c46d")
func belt_cost():
	var k=pow(2.1,belt)*g.pace
	return {cr=int(700*k),metal=int(420*k),circuits=int(50*k)}
func build_belt():
	var c=belt_cost()
	if belt>=5 or not g.can(c): return
	g.pay(c); belt+=1; recount(); deco(); g.play("build")
	g.notify("The belt works has %d line%s running."%[belt,"" if belt==1 else "s"],"f2c46d")
# ---------------------------------------------------------------- time passing
func tick(dt):
	for s in sites:
		if s.left>0.0:
			s.left-=dt
			if s.left<=0.0: arrive(s)
	if sun_t>0.0:
		sun_t-=dt
		if sun_t<=0.0:
			sun+=1; recount(); deco(); g.hud.big(SUN[sun-1][0]); g.notify("%s. %s"%SUN[sun-1],"f2c46d"); g.play("work")
	for k in gp_t.keys():
		gp_t[k]-=dt
		if gp_t[k]<=0.0:
			gp_t.erase(k); gp[k]=int(gp.get(k,0))+1; recount(); g.gr.changed(); g.play("victory"); g.hud.big(GPROJ[Data.GAL[k].theme][0])
			g.notify("%s, stage %d of 5, is finished. %s"%[GPROJ[Data.GAL[k].theme][0],gp[k],GPROJ[Data.GAL[k].theme][1]],"f2c46d")
	if comet!=null:
		comet.t+=dt
		if comet.t>comet.T: comet=null
	next_-=dt
	if next_<=0.0:
		next_=randf_range(300,480)*lerpf(1.0,g.pace,.5)
		happen()
# things that happen out there, for you to deal with when you like
# each galaxy's own troubles. %s is the galaxy's name
const THEV={
	undead=[["The bell in the wreck","A wreck near %s is ringing its own bell. Nobody has been aboard for two hundred years.",[["Send the chaplain",{mood=8,raid=180},"He rings back. It stops. Nobody asks what he said."],["Tow it into the sun",{energy=-160,rp=220},"It rang all the way down. The instruments learned something."]]],
		["Candles on the hulls","Somebody keeps lighting candles on the dead ships round %s. The crews say it helps.",[["Let them",{mood=10},"The candles are still burning. So far, nothing has got up."],["Stop it, it's wasting wax",{cr=320},"The wax sells. The crews are very quiet for a week."]]],
		["The volunteer","A man walked out of a wreck in %s and asked for work. He's very pale and very good at it.",[["Hire him",{hands=12,part=1},"He brought friends, and a crate of parts nobody can date."],["Send him back",{rp=180},"He went. He left his notes, written very small."]]]],
	machines=[["The surrendering factory","A whole machine foundry in %s has stopped and is flashing a white light.",[["Take it over",{metal=900,circuits=-120},"It works for you now. It still flashes white sometimes."],["Take it apart",{circuits=260,rp=120},"Inside, someone had built a smaller factory, and inside that, a smaller one."]]],
		["Clockwork pilgrims","Small machines are walking in a line through %s, one after another, towards nothing in particular.",[["Follow them",{rp=300,raid=-120},"They lead you to a cache, and to a lot of their friends."],["Let them pass",{mood=4},"It takes eleven days. Everybody watches."]]],
		["A spare part","One of their ships has docked by mistake and is waiting to be fixed.",[["Fix it, and keep it",{part=2},"It didn't mind. It seems pleased to be useful."],["Melt it",{metal=600},"It was mostly very good steel."]]]],
	swarm=[["Eggs in the grain","Something has laid eggs in the stores at %s. They're warm.",[["Burn the stores",{food=-300,raid=200},"Nothing hatched. The raids slacken for a while."],["Keep them warm",{hands=8,rp=160},"They hatched into something that likes people. Several crews adopted one."]]],
		["The humming moon","A moon in %s has started humming. It's full of them.",[["Seal it",{metal=-400,raid=240},"Quiet again. For now."],["Study it",{rp=320,mood=-5},"Fascinating, and very loud."]]],
		["Honey","The swarm leaves something sweet wherever it goes. It's edible. Probably.",[["Sell it",{cr=700},"It goes for a fortune at the night markets."],["Eat it",{food=500,mood=6},"Everybody feels wonderful and nobody can explain why."]]]],
	shard=[["A singing lens","A lens the size of a town has drifted into %s. It hums one note.",[["Mount it",{rp=360,crystal=-120},"It points at the sky now. The sky answers, sometimes."],["Cut it up",{crystal=700},"Every piece still hums, a little higher."]]],
		["The mirror trader","Someone who looks exactly like your trader wants to trade with your trader.",[["Let them trade",{cr=600,rel=4},"Both of them claim they got the better deal."],["Refuse",{mood=3},"They leave politely, and look back the whole way."]]],
		["Light storm","The stars over %s are bending. Shields are flickering everywhere.",[["Ride it out",{all=[.9,120.0]},"Two slow minutes. Then it's beautiful."],["Bottle some",{crystal=360,energy=-200},"It's in a jar now. Nobody can look at it."]]]],
	abyss=[["The thing under the lane","The freighters crossing %s say something big follows them, underneath.",[["Arm the freighters",{ammo=-200,raid=200},"Something big hit a mine and went away."],["Change the route",{cr=-250,mood=4},"Longer trips. Nobody complains."]]],
		["The drowned beacon","A beacon is calling from deep in %s, on a frequency you stopped using years ago.",[["Answer it",{rp=280,part=1},"It was one of yours, from a fleet nobody remembers sending."],["Jam it",{raid=160},"Whatever was listening for it stopped looking."]]],
		["Pressure","Hulls in %s keep creaking at night, as if something leaned on them.",[["Reinforce them",{hull=-180,metal=-200,mood=8},"Quiet nights again."],["Ignore it",{mood=-6,rp=120},"The engineers keep notes. The notes get stranger."]]]],
	dominion=[["A deserter","A Dominion captain wants to come over, with her ship and her crew.",[["Take her in",{hands=16,part=1},"She knows things. Some of them are useful."],["Send her back",{rel=6},"The Dominion noticed. They were almost polite about it."]]],
		["Red banners","Someone has hung Dominion banners all over a city in %s.",[["Take them down",{mood=6},"Kindling, for the winter."],["Leave them, and listen",{rp=260,mood=-4},"Somebody always talks, under a banner."]]]],
	raiders=[["Ransom note","Raiders say they have one of your freighters. They want a payment.",[["Pay",{cr=-260,hands=4},"The crew came back hungry and grateful."],["Go and get it",{ammo=-80,metal=260},"You got the freighter back, and theirs as well."]]],
		["The old raider","An old raider captain wants to retire somewhere quiet in %s.",[["Let her",{rp=120,raid=200},"She tells everybody else where not to raid."],["Turn her away",{cr=200},"She paid you to go away. It was odd."]]]]}
func happen():
	var own=sites.filter(func(s): return s.o==0)
	if comet==null and randf()<.45:
		var a=randf()*TAU
		comet={a=Vector3(cos(a),.05,sin(a))*1150.0,b=Vector3(cos(a+2.3),-.04,sin(a+2.3))*1150.0,t=0.0,T=150.0,got=false}
		g.notify("A comet is crossing the system. Zoom out and catch it before it leaves.","9fd8ff")
		return
	var gk=Data.gal_of(g.view); var th=Data.GAL[gk].theme
	if THEV.has(th) and randf()<.65:
		var e=THEV[th].pick_random(); var kk=Data.PAY[Data.GAL[gk].t]
		if g.bd.has("rl_"+e[0]): return
		return post_ev(e,Data.GAL[gk].name,kk)
	if own.is_empty(): return
	var P=own.pick_random().name; var k=Data.PAY[2]
	var E=[["Letters from %s"%P,"They've sent a map with their own name on it. They'd like you to use it.",[["Use their name",{mood=6,rel=2},"It's a better name. It takes a week to learn to spell it."],["Keep yours, and send a band",{mood=3,cr=int(-60*k)},"They keep the band. They use both names."]]],
		["The slow plague","A ship from %s is asking to dock. Everyone aboard is yawning."%P,[["Quarantine it, and send food",{food=int(-80*k),hands=6},"They sleep for a fortnight and wake up grateful. Several join the fleet."],["Let them in. It's only yawning",{all=[.92,150.0],mood=8},"Everyone has a lovely long sleep. Very little gets done."]]],
		["The argument over the moon","Two towns on %s both say the small moon is theirs. It's a very small moon."%P,[["Give it to the children",{mood=9},"There's a playground on it now. Nobody argues with a playground."],["Sell it",{cr=int(150*k)},"The buyer wants to paint it."]]]]
	var e=E.pick_random()
	if g.bd.has("rl_"+e[0]): return
	post_ev(e,P,1.0)
func post_ev(e,P,kk):
	var o=[]
	for q in e[2]:
		var c={}; var fx={}
		for x in q[1]:
			var v=q[1][x]; if v is int and g.res.has(x): v=int(v*kk)
			if g.res.has(x) and v is int and v<0: c[x]=-v
			else: fx[x]=v
		var it={l=q[0],fx=fx,r=q[2]}
		if c.size()>0: it.c=c
		o.append(it)
	var tx=e[1]%P if "%s" in e[1] else e[1]
	g.bd.add("event",{id="rl_"+e[0],who="stranger",h=e[0],t=tx,o=o},g.seat(),600.0)
	g.quiet("%s. See Missions."%e[0],"9fd8ff",true)
func catch_():
	var c={energy=int(60*Data.PAY[2])}
	if comet==null or comet.got or not g.can(c): return
	g.pay(c); comet.got=true
	var k=Data.PAY[clampi(g.tier_(),1,6)]; var w=int(160*k); var x=int(70*k)
	g.res.water+=w; g.res.crystal+=x; g.res.rp+=int(30*k)
	g.notify("Caught. +%d water, +%d crystal, +%d research, and a very cold tail."%[w,x,30*k],"9fd8ff")
	g.play("victory"); comet.T=comet.t+6.0; g.hud.refresh()
func comet_p(): return comet.a.lerp(comet.b,comet.t/comet.T)+Vector3(0,30.0*sin(comet.t*.1),0) if comet!=null else Vector3.ZERO
func deco(): if g!=null and g.cosmos!=null and g.cosmos.gal_k>=0: g.cosmos.deco(self)
# ---------------------------------------------------------------- words
func line(s):
	if s.left>0: return "A claim ship is on its way"
	if s.o!=0: return TYPES[s.ty]+", nobody's"
	var b=built(s)
	if b.is_empty(): return TYPES[s.ty]+", yours, waiting for a job"
	return ", ".join(b.map(func(f): return FAC[f.id].name+(" %d"%f.lv if f.lv>1 else "")))
