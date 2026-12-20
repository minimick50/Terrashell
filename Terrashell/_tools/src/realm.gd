class_name Realm
extends RefCounted
# everything past the bubbles: planets with a purpose, a galaxy with borders, galaxies to join up, and universes with other rules
var g
var S={}             # "t:i" -> {lv,use,fort,pop,t}
var sun=0            # stages built round the sun
var sun_t=0.0
var belt=0
var laws=[]          # the rules you've brought home
var bridges=[]       # [i,j] galaxies joined, -1 is home
var br_t=null        # {a,b,left}
var siege=null       # {i,left,v}
var comet=null       # {a,b,t,T,got}
var next_={2:300.0,3:260.0,4:420.0,5:520.0}
var move_t=150.0
var lanes={3:[],4:[]}
var sum={}
var flat={}
var leak=null        # {i,t} a rule that has got out
const LV=["","Outpost","Colony","Settlement","World","Jewel"]
# what a planet can be for. you choose once, and it grows into it
const USE={
	Cinder=[["Smelters","The ground is already molten. Somebody just has to point it.",{r_metal=.05}],["Mirror farms","Fields of glass, aimed at the sun.",{r_energy=.06}],["The deep lab","The questions you can only ask at four hundred degrees.",{r_rp=.035}]],
	Verdance=[["The long farms","One crop, horizon to horizon.",{r_food=.07}],["Leave it wild","A whole planet with no job. People visit, and come back kinder.",{mood=2,xp=.03}],["Harbour world","Every ship stops here, and every ship spends.",{r_cr=.035}]],
	Rustmoor=[["Quarries","It's mostly iron. It was asking for it.",{r_ore=.07,r_metal=.02}],["Proving grounds","Somewhere to miss on purpose.",{dmg=.02,xp=.05}],["The old city","Somebody lived here first. They were good with their hands.",{craft=.02,r_circuits=.04}]],
	Colossus=[["Skimmers","Ships that breathe in storms and breathe out fuel.",{r_energy=.08}],["Moon yards","Eleven moons, eleven docks.",{yard=.07,r_hull=.04}],["Storm watch","The weather here has been trying to say something.",{r_rp=.035}]],
	Halo=[["Ring mines","Pick a piece. It's all crystal.",{r_crystal=.08}],["The promenade","Best view in the system. Book early.",{r_cr=.03,mood=1}],["The archive","Nothing rusts up here. They're keeping everything.",{r_rp=.03,survey=.05}]],
	Lull=[["Ice works","Clean, deep and endless.",{r_water=.08}],["Cold vaults","Circuits like it cold.",{r_circuits=.06,r_crystal=.02}],["The listening field","Ten thousand dishes, and a man who makes tea.",{sensor=.07,survey=.05}]]}
const SUN=[["The first mirrors","Four hundred panels, and the first free light."],["The inner ring","You can see it from Emberhold now, as a thin bright line."],["The lattice","Children draw the sun with a net round it."],["The great weave","It's dimmer outside and much brighter inside."],["The lantern","A star with a shade on it. You can turn it down at night."]]
const STAR=[["Yellow star","Steady, ordinary, useful.",{r_cr=.012},{cr=1.2}],["Blue giant","Young, furious and very bright.",{r_energy=.03},{cr=.8}],["Red giant","Old. Its planets have already been cooked.",{r_metal=.025},{cr=.8}],["Twin suns","Two of them, arguing.",{r_crystal=.03},{cr=1.4}],["Pulsar","Keeps better time than you do.",{r_rp=.02},{cr=.6}],["Star nursery","Hundreds of them, none of them old enough to vote.",{r_water=.03,r_food=.02},{cr=.9}],["Black hole","Don't.",{r_rp=.03,speed=.008},{cr=.4}]]
const STARC=[Color(1,.85,.5),Color(.5,.72,1),Color(1,.42,.25),Color(1,.72,.85),Color(.75,1,1),Color(.9,.55,1),Color(.35,.3,.55)]
const NATURE=[["Spiral","Still making stars. It's noisy, and there's work for everybody.",{out=.018},{cr=14.0}],["Elliptical","Finished a long time ago. It remembers everything.",{r_rp=.05},{cr=8.0}],["Irregular","Nobody can agree what shape it is. Things turn up there.",{craft=.03,salvage=.06},{cr=10.0}],["Quasar","A lamp you could see from the edge of everything.",{r_energy=.10},{cr=12.0}],["Ring galaxy","Something went straight through the middle, once.",{r_crystal=.08,r_hull=.04},{cr=11.0}],["Sleeper","No light at all. It's full of people who like it that way.",{mood=2,r_circuits=.06},{cr=16.0}]]
const LAWS=[
	["Time runs a little quick","Everything is made 8% faster.",{out=.08}],
	["Nothing rusts","Repairs go twice as fast, and cost less to keep up.",{repair=1.0,upkeep=-.12}],
	["Numbers round in your favour","Everything costs 9% less to build and to raise.",{build=-.09,up=-.09}],
	["Distance is a suggestion","Ships are 16% quicker, and sensors reach half as far again.",{speed=.16,sensor=.5}],
	["Glass is the strongest thing there is","Bubbles are 60% tougher, and every shield holds 12% more.",{cityhp=.6,shield=.12}],
	["Everybody remembers","Crews, captains and governors learn half as fast again.",{xp=.5}],
	["Light has weight","Guns hit 14% harder.",{dmg=.14}],
	["Luck is real","Better parts from the workshop and from every wreck.",{craft=.10,salvage=.25}],
	["Nobody is ever alone","Every city is happier, and more people want to fly.",{mood=12,hands=.6}],
	["There's always room for one more","Three more berths, and two more expeditions at once.",{cap=3,trips=2}]]
const MILE=[[3,"The Night Market","Three galaxies share one market. Credits +10%.",{r_cr=.10}],[6,"The Long Table","Six galaxies eat together once a year. Every city is happier.",{mood=8,hands=.4}],[9,"The Loom","Nine galaxies, one thread. Everything +8%.",{out=.08}]]
const WHO=["You","The Crimson Dominion","Meridian Combine","Halcyon Accord"]
const WCOL=[Color("f0d09a"),Color("ff5a45"),Color("e0b560"),Color("8fd07a")]
func reset():
	S={}
	sun=0
	sun_t=0.0
	belt=0
	laws=[]
	bridges=[]
	br_t=null
	siege=null
	comet=null
	leak=null
	next_={2:300.0,3:260.0,4:420.0,5:520.0}
	move_t=150.0
	sum={}
	flat={}
	setup()
func key(s): return "%d:%d"%[s.tier,s.i]
func st(s):
	var k=key(s)
	if not S.has(k): S[k]={lv=0,use=-1,fort=0}
	return S[k]
func dump(): return {s=S,sun=sun,st=sun_t,belt=belt,laws=laws,br=bridges,bt=br_t,sg=siege,nx={"2":next_[2],"3":next_[3],"4":next_[4],"5":next_[5]},mv=move_t,lk=leak,ow=g.sites.map(func(q): return q.o)}
func undump(d):
	setup()
	if d.is_empty():
		# from before the outer levels meant anything: what you held becomes a first settlement
		for s in g.sites:
			if s.o==0:
				var q=st(s)
				q.lv=2
				q.use=0
		recount()
		return
	S=d.s
	for k in S:
		for f in ["lv","use","fort"]: S[k][f]=int(S[k].get(f,0))
	sun=int(d.sun)
	sun_t=d.st
	belt=int(d.belt)
	laws=d.laws.map(func(x): return int(x))
	bridges=d.br.map(func(x): return [int(x[0]),int(x[1])])
	br_t=d.bt
	siege=d.sg
	for k in d.nx: next_[int(k)]=d.nx[k]
	move_t=d.mv
	var ow=d.get("ow",[])
	for i in mini(ow.size(),g.sites.size()): g.sites[i].o=int(ow[i])
	recount()
func nodes(t): return g.sites.filter(func(s): return s.tier==t)
func node(t,i):
	for s in g.sites:
		if s.tier==t and s.i==i: return s
	return null
func pos(t,i):
	if i<0: return g.cosmos.h0[t-1]
	return [null,null,null,g.cosmos.gal_pts,g.cosmos.uni_nodes][t][i]
func setup():
	if g==null or g.sites.is_empty(): return
	if lanes[3].is_empty():
		for t in [3,4]:
			var P={-1:pos(t,-1)}
			for s in nodes(t): P[s.i]=s.p
			var L=[]
			for a in P:
				var o=P.keys().filter(func(b): return b!=a)
				o.sort_custom(func(x,y): return P[x].distance_to(P[a])<P[y].distance_to(P[a]))
				for b in o.slice(0,3 if a==-1 else 2):
					var e=[mini(a,b),maxi(a,b)]
					if not e in L: L.append(e)
			lanes[t]=L
	var far=nodes(3)
	far.sort_custom(func(a,b): return a.p.distance_to(pos(3,-1))>b.p.distance_to(pos(3,-1)))
	for s in nodes(3): s.o=-1
	for s in far.slice(0,3): s.o=1
	var mid=far.slice(10,far.size()-6).filter(func(s): return not s.has("area"))
	if mid.size()>6:
		mid[1].o=2
		mid[4].o=3
func link(t,i):
	var o=[]
	for e in lanes[t]:
		if e[0]==i: o.append(e[1])
		elif e[1]==i: o.append(e[0])
	return o
func mine(t,i): return i==-1 or (node(t,i)!=null and node(t,i).o==0)
func star(s): return (s.i*5+s.i/3)%STAR.size()
func nat(s): return (s.i*5+2)%NATURE.size()
func power_(): return g.power(0)
# ---------------------------------------------------------------- what it all adds up to
func put(fx,k=1.0):
	for q in fx: sum[q]=sum.get(q,0.0)+fx[q]*k
func recount():
	sum={}
	flat={}
	for s in g.sites:
		if s.o!=0 or s.has("area"): continue
		var q=st(s)
		match s.tier:
			2:
				if q.use>=0 and USE.has(s.name): put(USE[s.name][q.use][2],q.lv)
				flat.cr=flat.get("cr",0.0)+.35*q.lv
			3:
				put(STAR[star(s)][2],1.0+.35*q.lv)
				flat.cr=flat.get("cr",0.0)+STAR[star(s)][3].cr*(1.0+.4*q.lv)
			4:
				var k=2.0 if joined(s.i) else 1.0
				put(NATURE[nat(s)][2],k)
				flat.cr=flat.get("cr",0.0)+NATURE[nat(s)][3].cr*k
			5: flat.cr=flat.get("cr",0.0)+30.0
	if sun>0: put({r_energy=.09},sun)
	if sun>=5: put({out=.05})
	if belt>0:
		flat.ore=2.2*belt
		flat.metal=1.1*belt
		flat.crystal=.35*belt
	for i in laws: put(LAWS[i][2])
	if leak!=null: put(LAWS[int(leak.i)][2],.6)
	var n=joins()
	for m in MILE:
		if n>=m[0]: put(m[3])
	if g.gr!=null: g.gr.recount()
func joins(): return bridges.size()
func joined(i):
	# does this galaxy have an unbroken bridge home?
	var seen={-1:1}
	var q=[-1]
	while q.size()>0:
		var c=q.pop_front()
		if c==i: return true
		for b in bridges:
			var o=b[1] if b[0]==c else b[0] if b[1]==c else -9
			if o!=-9 and not seen.has(o):
				seen[o]=1
				q.append(o)
	return false
# ---------------------------------------------------------------- claiming
func count(t): return nodes(t).filter(func(s): return s.o==0 and not s.has("area")).size()
func cost(s,up=false):
	var n=count(s.tier)+g.sites.filter(func(q): return q.tier==s.tier and q.left>0).size()
	var o=g.raw_cost(s.tier,n)
	for k in o: o[k]=int(o[k]*g.pace*g.fm("trip")*(1.0 if not up else {2:.55,3:.5,4:.6,5:1.0}[s.tier]*(1.0+.5*st(s).lv)))
	return o
func time(s): return g.site_time(s)
func why(s):
	if s.tier>g.unlocked: return "You can't see that far yet."
	if s.left>0: return "On the way."
	if s.o==1 and s.tier!=3: return "The Dominion has it."
	if s.tier==3 and not link(3,s.i).any(func(o): return mine(3,o)): return "No lane to it from your stars. Claim the ones between."
	if s.tier==3 and s.o in [2,3] and not g.factions[s.o-2].pact: return "%s hold it. They'd only sell to somebody they have a pact with."%WHO[s.o]
	if s.tier==5 and count(4)<2: return "Reach two other galaxies first."
	if g.trips()>=g.trip_max(): return "All %d expedition crews are out."%g.trip_max()
	var need=guard(s)
	if need>0 and power_()<need: return "Defended. It needs a fleet strength of %d. Yours is %d."%[need,power_()]
	return ""
func guard(s):
	if s.tier==3 and s.o==1: return int(1800+g.rv.power()*.45*(1.0+.25*st(s).fort))
	if s.tier==3 and s.o in [2,3]: return 0
	return int(s.guard*.6) if s.o==-1 else 0
func claim(s,use=-1):
	var c=cost(s)
	if s.o in [2,3]:
		for k in c: c[k]=int(c[k]*2.2)
	if why(s)!="" or not g.can(c): return
	g.pay(c)
	s.left=time(s)
	st(s).want=use
	g.play("click")
	g.notify({2:"Ships are on their way to %s.",3:"A survey fleet has left for %s.",4:"An ark has left for the %s. It's a long way.",5:"The door to %s is being opened, slowly."}[s.tier]%s.name.trim_prefix("The "),"9fd8ff")
	g.hud.refresh()
func arrive(s):
	s.left=0.0
	var was=s.o
	s.o=0
	var q=st(s)
	q.lv=maxi(1,int(q.lv)) if s.tier==2 else int(q.lv)
	if int(q.get("want",-1))>=0: q.use=int(q.want)
	if s.tier==3 and was==1:
		g.rv.P=maxf(0.0,g.rv.P-2.5)
		g.rv.rel-=4
	recount()
	g.notify({2:"%s is yours. The first lamps are lit on the night side.",3:"%s is yours. One more star on your side of the line.",4:"The ark has reached the %s. They've lit the beacon.",5:"%s is open. The rules are different there. You can bring one home."}[s.tier]%s.name.trim_prefix("The "),"f2c46d")
	g.play("build")
	deco()
	g.hud.refresh()
func raise(s):
	var c=cost(s,true)
	var q=st(s)
	if not g.can(c) or q.lv>=(5 if s.tier==2 else 3): return
	g.pay(c)
	if s.tier==3: q.fort=int(q.fort)+1
	q.lv=int(q.lv)+1
	recount()
	deco()
	g.play("build")
	g.notify("%s is a %s now."%[s.name,LV[q.lv].to_lower()] if s.tier==2 else "%s is fortified, level %d."%[s.name,q.lv],"f2c46d")
	g.hud.refresh()
func sun_cost():
	var k=[1.0,2.6,6.5,15.0,34.0][mini(4,sun)]*g.pace
	return {metal=int(1400*k),crystal=int(260*k),circuits=int(150*k),energy=int(500*k)}
func build_sun():
	var c=sun_cost()
	if sun>=5 or sun_t>0.0 or not g.can(c): return
	g.pay(c)
	sun_t=70.0+35.0*sun
	g.play("build")
	g.notify("%s: the tugs have left for the sun."%SUN[sun][0],"f2c46d")
func belt_cost():
	var k=pow(2.1,belt)*g.pace
	return {cr=int(700*k),metal=int(420*k),circuits=int(50*k)}
func build_belt():
	var c=belt_cost()
	if belt>=5 or not g.can(c): return
	g.pay(c)
	belt+=1
	recount()
	deco()
	g.play("build")
	g.notify("The belt works has %d line%s running."%[belt,"" if belt==1 else "s"],"f2c46d")
func bridge_cost():
	var k=pow(1.5,bridges.size())*g.pace
	return {cr=int(60000*k),metal=int(22000*k),energy=int(16000*k),crystal=int(3000*k)}
func build_bridge(a,b):
	var c=bridge_cost()
	if br_t!=null or not mine(4,a) or not mine(4,b) or has_bridge(a,b) or not g.can(c): return
	g.pay(c)
	br_t={a=a,b=b,left=140.0*g.pace}
	g.play("work")
	g.notify("The first strand is out. A bridge between galaxies takes about %d seconds."%br_t.left,"c79bff")
func has_bridge(a,b): return bridges.any(func(x): return x==[mini(a,b),maxi(a,b)])
func slots(): return 1+count(5)/3
func known(i): var s=node(5,i%10); return nodes(5).any(func(q): return q.o==0 and not q.has("area") and q.i%LAWS.size()==i)
func toggle(i):
	if i in laws: laws.erase(i)
	elif laws.size()<slots(): laws.append(i)
	else: return g.notify("You can live under %d of them at a time."%slots(),"ff9a7a")
	recount()
	g.wd.apply_all()
	g.gr.changed()
	g.play("research")
	g.hud.refresh()
# ---------------------------------------------------------------- time passing
func tick(dt):
	for s in g.sites:
		if s.left>0.0:
			s.left-=dt
			if s.left<=0.0: arrive(s)
	if sun_t>0.0:
		sun_t-=dt
		if sun_t<=0.0:
			sun+=1
			recount()
			deco()
			g.hud.big(SUN[sun-1][0])
			g.notify("%s. %s"%SUN[sun-1],"f2c46d")
			g.play("work")
	if br_t!=null:
		br_t.left-=dt
		if br_t.left<=0.0:
			bridges.append([mini(int(br_t.a),int(br_t.b)),maxi(int(br_t.a),int(br_t.b))])
			br_t=null
			recount()
			deco()
			g.hud.big("Two galaxies, one road")
			g.play("work")
			for m in MILE:
				if joins()==m[0]: g.notify("%s. %s"%[m[1],m[2]],"c79bff")
	if leak!=null:
		leak.t-=dt
		if leak.t<=0.0:
			leak=null
			recount()
	if comet!=null:
		comet.t+=dt
		if comet.t>comet.T: comet=null
	if g.unlocked>=3: borders(dt)
	for t in next_:
		if g.unlocked<t: continue
		next_[t]-=dt
		if next_[t]<=0.0:
			next_[t]=randf_range([0,0,300,340,460,560][t],[0,0,480,560,760,900][t])*lerpf(1.0,g.pace,.5)
			happen(t)
func borders(dt):
	# the stars change hands whether you're looking or not
	if siege!=null:
		siege.left-=dt
		if siege.left<=0.0: lose()
	move_t-=dt
	if move_t>0.0: return
	move_t=randf_range(80,140)*lerpf(1.0,g.pace,.6)
	var D=nodes(3).filter(func(s): return s.o==1)
	if g.rv.alive() and g.rv.over!="peace" and D.size()<3+int(g.rv.P/11.0):
		var c=[]
		for s in D:
			for o in link(3,s.i):
				var n=node(3,o) if o>=0 else null
				if n!=null and n.o!=1 and not n.has("area"): c.append(n)
		if c.size()>0:
			var n=c.pick_random()
			if n.o==-1:
				n.o=1
				st(n).lv=0
				deco()
			elif n.o in [2,3] and randf()<.45:
				g.quiet("The Dominion has taken %s from %s."%[n.name,WHO[n.o]],"ffb08a")
				n.o=1
				deco()
			elif n.o==0 and siege==null and g.rv.truce<=0.0 and g.rv.rel<55:
				var v=int(900+g.rv.power()*.30)
				if int(st(n).fort)*2200+800>v:
					g.quiet("The Dominion tried the walls at %s, and went away again."%n.name,"8fd07a")
				else:
					siege={i=n.i,left=170.0,v=v}
					g.notify("The Dominion is laying siege to %s, out in the galaxy. Less than three minutes."%n.name,"ff7a5c")
					g.play("alert")
	for w in [2,3]:
		var M=nodes(3).filter(func(s): return s.o==w)
		if M.size()>=5 or randf()<.6: continue
		var c=[]
		for s in M:
			for o in link(3,s.i):
				var n=node(3,o) if o>=0 else null
				if n!=null and n.o==-1 and not n.has("area") and n.left<=0: c.append(n)
		if c.size()>0:
			c.pick_random().o=w
			deco()
func relieve():
	# break the siege with what you have
	if siege==null: return
	var n=node(3,int(siege.i))
	var c={ammo=int(siege.v*.10),energy=int(siege.v*.06)}
	if not g.can(c) or power_()<siege.v: return
	g.pay(c)
	siege=null
	g.rv.P=maxf(0.0,g.rv.P-1.5)
	g.gr.gain("voss",20)
	var m=int(60*Data.PAY[4])
	g.res.hull+=m
	g.notify("The siege of %s is broken. +%d hull plates from what they left."%[n.name,m],"f2c46d")
	g.play("victory")
	g.hud.refresh()
func lose():
	var n=node(3,int(siege.i))
	siege=null
	n.o=1
	st(n).lv=0
	st(n).fort=0
	recount()
	deco()
	g.notify("%s has fallen to the Dominion."%n.name,"ff7a5c")
	g.play("alert")
# things that happen out there, for you to deal with when you like
func happen(t):
	var own=nodes(t).filter(func(s): return s.o==0 and not s.has("area"))
	var P=own.pick_random().name if own.size()>0 else ["","","Verdance","the next star over","the galaxy next door","the universe next door"][t]
	var k=Data.PAY[mini(6,t+1)]
	if t==2 and comet==null and randf()<.45:
		var a=randf()*TAU
		comet={a=Vector3(cos(a),.05,sin(a))*1150.0,b=Vector3(cos(a+2.3),-.04,sin(a+2.3))*1150.0,t=0.0,T=150.0,got=false}
		g.notify("A comet is crossing the system. Zoom out and catch it before it leaves.","9fd8ff")
		return
	if t==5 and leak==null and randf()<.5:
		leak={i=randi()%LAWS.size(),t=300.0}
		recount()
		g.notify("Something has leaked through. For five minutes: %s"%LAWS[leak.i][0].to_lower()+".","c79bff")
		return
	var E={
	2:[["Letters from %s"%P,"They've sent a map with their own name on it. They'd like you to use it.",[["Use their name",{mood=6,rel=2},"It's a better name. It takes a week to learn to spell it."],["Keep yours, and send a band",{mood=3,cr=int(-60*k)},"They keep the band. They use both names."]]],
		["The slow plague","A ship from %s is asking to dock. Everyone aboard is yawning."%P,[["Quarantine it, and send food",{food=int(-80*k),hands=6},"They sleep for a fortnight and wake up grateful. Several join the fleet."],["Let them in. It's only yawning",{all=[.92,150.0],mood=8},"It's only yawning. It's extremely catching."]]],
		["The argument over the moon","Two towns on %s both say the small moon is theirs. It's a very small moon."%P,[["Give it to the children",{mood=9},"There's a playground on it now. Nobody argues with a playground."],["Sell it",{cr=int(150*k)},"The buyer wants to paint it."]]]],
	3:[["A star that's late","%s should have risen over its own colony an hour ago. Everyone is very calm about it."%P,[["Send the clever ones",{rp=int(70*k),energy=int(-60*k)},"It had stopped to let something past. They have measurements of the something."],["Send lamps",{mood=7,cr=int(-80*k)},"It comes up again by itself on Thursday. They keep the lamps."]]],
		["The toll","Somebody has put a gate across the lane to %s and is charging for it. Politely."%P,[["Pay it",{cr=int(-120*k),rel=5},"They give you a receipt, and a season ticket."],["Open it with a frigate",{metal=int(90*k),raid=-60},"It was a good gate. It's good scrap too."]]],
		["A song on all channels","Every radio in the arm is playing the same eight notes. It's catchy.",[["Find out who",{rp=int(90*k)},"It's a star. It has always been a star. You were just never on the right channel."],["Add a verse",{mood=10},"By evening there are eleven verses, and one of them is rude."]]]],
	4:[["The collision","Two galaxies near %s will meet in four billion years. The people there would like to plan ahead."%P,[["Start a committee",{mood=8,cr=int(-200*k)},"It's the longest agenda ever written. They've already had lunch."],["Sell the view",{cr=int(420*k)},"Tickets are valid for one visit."]]],
		["The ark that came back","An ark you never sent has arrived from %s. It says it's yours. It has your name on it."%P,[["Let them in",{hands=20,part=1},"They're from a you that tried something else. It went well, mostly."],["Ask them questions first",{rp=int(260*k)},"They answer all of them. You wish you'd asked fewer."]]]],
	5:[["The other you","In %s there's another founder, with your face and better boots. They'd like to swap notes."%P,[["Swap notes",{rp=int(520*k)},"You taught them about frigates. They taught you about sleep."],["Swap boots",{mood=12,cr=int(200*k)},"You're both very pleased."]]],
		["Two plus two","In %s it has started coming out as five. The banks have noticed."%P,[["Trade there, quickly",{cr=int(900*k)},"You buy four of something and bring five home. By evening they've fixed it."],["Help them fix it",{rel=10,rp=int(300*k)},"It was a smudge on the original."]]]]}[t]
	var e=E.pick_random()
	if g.bd.has("rl_"+e[0]): return
	var o=[]
	for q in e[2]:
		var c={}
		var fx={}
		for x in q[1]:
			if g.res.has(x) and q[1][x] is int and q[1][x]<0: c[x]=-q[1][x]
			else: fx[x]=q[1][x]
		var it={l=q[0],fx=fx,r=q[2]}
		if c.size()>0: it.c=c
		o.append(it)
	g.bd.add("event",{id="rl_"+e[0],who="stranger",h=e[0],t=e[1],o=o},g.seat(),600.0)
	g.quiet("%s. See Missions."%e[0],"9fd8ff",true)
func catch_():
	var c={energy=int(60*Data.PAY[2])}
	if comet==null or comet.got or not g.can(c): return
	g.pay(c)
	comet.got=true
	var k=Data.PAY[g.unlocked]
	var w=int(160*k)
	var x=int(70*k)
	g.res.water+=w
	g.res.crystal+=x
	g.res.rp+=int(30*k)
	g.notify("Caught. +%d water, +%d crystal, +%d research, and a very cold tail."%[w,x,30*k],"9fd8ff")
	g.play("victory")
	comet.T=comet.t+6.0
	g.hud.refresh()
func comet_p(): return comet.a.lerp(comet.b,comet.t/comet.T)+Vector3(0,30.0*sin(comet.t*.1),0) if comet!=null else Vector3.ZERO
func deco(): if g.cosmos!=null: g.cosmos.deco(self)
# ---------------------------------------------------------------- words
func line(s):
	var q=st(s)
	match s.tier:
		2: return "%s, %s"%[LV[q.lv],USE[s.name][q.use][0].to_lower()] if s.o==0 and q.use>=0 else "Nobody lives there"
		3: return STAR[star(s)][0]+{-1:"",0:", yours",1:", Dominion",2:", Combine",3:", Accord"}[s.o]
		4: return NATURE[nat(s)][0]+(", yours" if s.o==0 else "")+(", joined" if s.o==0 and joined(s.i) else "")
		5: return LAWS[s.i%LAWS.size()][0] if s.o==0 else "The rules are different there"
	return ""
