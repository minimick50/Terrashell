class_name Builds
extends RefCounted
# the buildings inside a bubble. every city has three places for one; research decides what can go in them
const SLOTS=3
# fx works like a district's: out, use, mood, cityhp, l_hp, x_<res> per second (scaled by how far out you are), and the
# worldwide keys (cap, xp, repair, survey, salvage, cityguns). gun: a turret, with its own way of shooting
const T={
	workshop={name="Workshop",d="Benches, lathes and people who mend things. Everything here is made 8% faster.",fx={out=.08},room="workshop",cost={cr=160,metal=90}},
	market={name="Market hall",d="Stalls under one roof, open till the lamps go out. Credits, and a happier street.",fx={x_cr=.55,mood=3},room="market",cost={cr=200,metal=80,food=30},need="market_halls"},
	lab={name="Laboratory",d="Glass, wires and somebody saying 'interesting'. Research from any bubble.",fx={x_rp=.16},room="lab",cost={cr=240,metal=110,crystal=25},need="laboratories"},
	greenhouse={name="Greenhouse",d="Trees under the glass, and tanks of everything else. Food, water and calm.",fx={x_food=.35,x_water=.25,mood=4},room="greenhouse",cost={cr=220,metal=90,water=40},need="greenhouses"},
	refinery={name="Refinery",d="Scrap in at one end, bright bar at the other. Metal and circuits.",fx={x_metal=.40,x_circuits=.06},room="refinery",cost={cr=320,metal=150,energy=60},need="refineries"},
	reactor={name="Reactor core",d="A small sun in a cage, and a crew who never look straight at it. Energy, and the city runs on less.",fx={x_energy=.65,use=-.15},room="reactor",cost={cr=380,metal=200,crystal=40},need="reactor_cores"},
	chapel={name="Chapel",d="Candles, a bell, and somewhere to be quiet. People are much happier, and the glass holds better.",fx={mood=9,l_hp=.15},room="chapel",cost={cr=420,metal=160,crystal=30},need="chapels"},
	archive={name="Archive",d="Every logbook ever kept here, and a lamp to read them by. Research, and crews everywhere learn faster.",fx={x_rp=.10,xp=.04},room="archive",cost={cr=520,metal=180,circuits=40},need="archives"},
	bathhouse={name="Bathhouse",d="A long warm pool under paper lanterns. Nobody has ever left one angry. Happier people, and crews who mend faster for it.",fx={mood=7,repair=.03},room="bathhouse",cost={cr=300,metal=110,water=90},need="bathhouses"},
	observatory={name="Observatory",d="A brass telescope on a gear as big as a house, and somebody asleep underneath it. Research, and surveys go quicker everywhere.",fx={x_rp=.12,survey=.05},room="observatory",cost={cr=460,metal=190,crystal=60},need="observatories"},
	theatre={name="Theatre",d="Red seats, brass lamps and a moon on a string. Two shows a night. Credits, and something to talk about.",fx={x_cr=.95,mood=4},room="theatre",cost={cr=560,metal=150,circuits=30},need="theatres"},
	# turrets: each galaxy teaches you its own
	battery={name="Gun battery",d="A heavy gun on a turntable, and a crew who love it.",fx={},gun="battery",room="battery",cost={cr=240,metal=150,ammo=40},need="turret_battery"},
	lantern={name="Lantern battery",d="Burning lamps on the glass. Double damage against the dead, and what it kills stays down.",fx={mood=2},gun="lantern",room="battery",cost={cr=900,metal=520,crystal=80},need="turret_lantern"},
	arc={name="Arc lance",d="Lightning that jumps from ship to ship, straight through their shields.",fx={},gun="arc",room="battery",cost={cr=900,metal=520,circuits=90},need="turret_arc"},
	flak={name="Flak bloom",d="Bursts that hit four ships at once. Made for crowds.",fx={},gun="flak",room="battery",cost={cr=900,metal=560,ammo=160},need="turret_flak"},
	prism={name="Prism array",d="A thin beam that reaches twice as far as any other bubble gun, and hits hard.",fx={},gun="prism",room="battery",cost={cr=900,metal=480,crystal=160},need="turret_prism"},
	depth={name="Depth gun",d="Slow, heavy shells. Raids come less often where one is watching.",fx={l_hp=.08},gun="depth",room="battery",cost={cr=900,metal=600,hull=80},need="turret_depth"},
	spire={name="Spire battery",d="Dominion guns, turned round. Long reach, and they hit like a hammer.",fx={},gun="spire",room="battery",cost={cr=2400,metal=1400,hull=300},need="turret_spire"}}
# how each turret shoots: damage per shot (before level and research), seconds between shots, reach past the glass, targets per shot, bolt colour
const GUN={
	battery=[26.0,1.6,40.0,1,Color(1.0,.78,.35,1)],
	lantern=[30.0,1.4,44.0,1,Color(.55,1.0,.6,1)],
	arc=[20.0,1.2,38.0,3,Color(.55,.8,1.0,1)],
	flak=[11.0,.9,34.0,4,Color(1.0,.85,.4,1)],
	prism=[52.0,2.4,86.0,1,Color(.8,.6,1.0,1)],
	depth=[60.0,3.2,52.0,1,Color(.3,.95,1.0,1)],
	spire=[95.0,2.6,92.0,1,Color(1.0,.35,.25,1)]}
var g
func list(c):
	return c.blds
func set_list(c,L):
	c.blds=L
func fx_of(c):
	var o=[]
	for b in list(c):
		if T.has(b):
			o.append(T[b].fx)
	return o
func known(id):
	return not T[id].has("need") or g.tech.has(T[id].need)
func cost(c,id):
	var t=Data.AREAS[g.wd.area_of(c)].t
	var n=list(c).size()
	var k=Data.COST[t]*g.pace*pow(1.35,n)*g.cost_k()
	var o={}
	for q in T[id].cost:
		o[q]=int(T[id].cost[q]*k*(2.6 if q=="cr" else 1.0))
	return o
func why(c,id):
	if c.owner_id!=0 or c.dead:
		return "Not yours to build in."
	if list(c).size()>=SLOTS:
		return "All three places are taken. Pull one down first."
	if id in list(c):
		return "It already has one."
	if not known(id):
		return "Research %s first."%Data.TECH[T[id].need].name
	return ""
func build(c,id):
	var k=cost(c,id)
	if why(c,id)!="" or not g.can(k):
		return
	g.pay(k)
	var L=list(c).duplicate()
	L.append(id)
	set_list(c,L)
	g.play("build")
	g.gr.gain("mara",5)
	g.gr.changed()
	g.notify("%s: %s is open."%[c.title,Data.an(T[id].name.to_lower())],"f2c46d")
	if g.hud:
		g.hud.refresh()
func pull(c,i):
	var L=list(c).duplicate()
	if i<0 or i>=L.size():
		return
	var id=L[i]
	L.remove_at(i)
	set_list(c,L)
	g.play("click")
	g.gr.changed()
	g.quiet("%s: the %s is closed. Its place is free."%[c.title,T[id].name.to_lower()])
	if g.hud:
		g.hud.refresh()
func guns(c):
	return list(c).filter(func(b): return T.has(b) and T[b].has("gun"))
func text(id):
	var F=T[id]
	var o=[]
	var fx={}
	for k in F.fx:
		if not k.begins_with("x_"):
			fx[k]=F.fx[k]
	var p=g.gr.fx_text(fx)
	if p!="":
		o.append(p)
	for k in F.fx:
		if k.begins_with("x_"):
			o.append("+%.2f %s a second"%[F.fx[k],Data.RNAME[k.substr(2)].to_lower()])
	if F.has("gun"):
		var G=GUN[F.gun]
		o.append("a turret: %d damage every %.1f seconds, reach %d%s"%[G[0],G[1],G[2],", %d at once"%G[3] if G[3]>1 else ""])
	return ", ".join(o)
func dump(cities):
	var o={}
	for c in cities:
		if list(c).size()>0:
			o[str(c.id)]=list(c)
	return o

