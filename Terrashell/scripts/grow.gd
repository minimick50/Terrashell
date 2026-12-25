class_name Grow
extends RefCounted
# everything that gets better over time. small steps, and nearly every step is a choice that closes another door.
# keys: out, out_<kind>, r_<resource>, use, hull, shield, dmg, speed, sensor, yard, build, up, upkeep, repair, salvage,
#       trade, mood, cap, mining, cityhp, cityguns, survey, trips, fly, xp
const WORD={haul="what supply lines carry",shed="room for goods in every place",books="the cost of running the empire",calm="fewer raids",out="output",use="what cities use up",hull="ship hull",shield="ship shields",dmg="ship damage",speed="ship speed",sensor="sensor range",yard="shipyard speed",build="building costs",up="upgrade costs",upkeep="fleet wages",repair="repair speed",salvage="salvage",trade="better market prices",mood="mood",room="room for goods",cap="berths",mining="mining speed",craft="better parts",hands="recruits",cityhp="bubble strength",cityguns="bubble guns",survey="survey speed",trips="expedition crews",fly="flying speed",xp="experience gained"}
const BRANCH=[["ind","Industry"],["fleet","Fleet"],["science","Science"],["civic","Cities"],["trade","Trade"]]
# id, tier, research cost, then two choices: name, what it means, effects
const TREE=[
	["ind1",1,40,["Bigger furnaces","More metal, hungrier foundries.",{r_metal=.05,use=.02}],["Closed loops","Nothing is thrown away.",{use=-.06}]],
	["ind2",2,220,["Deep shafts","Miners and quarries go further down.",{mining=.10,r_ore=.04}],["Assembly lines","Parts arrive in order.",{r_circuits=.05,r_hull=.03}]],
	["ind3",3,1500,["Three shifts","The lamps never go out, and people notice.",{out=.05,mood=-4}],["Pride of work","Slower, better, happier.",{out=.02,mood=3}]],
	["ind4",4,9000,["Standard parts","Everything fits everything.",{craft=.05,build=-.04}],["Master craftsmen","Nothing is quite the same twice.",{r_hull=.05,hull=.02}]],
	["ind5",5,17000,["The great engine","One machine to turn them all.",{out=.04,use=.04}],["A thousand workshops","No single thing to break.",{out=.02,cityhp=.10}]],
	["ind6",6,34000,["The unbroken line","From rock to ship without stopping.",{out=.05,r_metal=.08}],["Work worth doing","Nobody has to be asked.",{mood=6,r_circuits=.10}]],
	["fleet1",1,60,["Layered plate","Ships last longer.",{hull=.05}],["Linked batteries","Ships hit harder.",{dmg=.05}]],
	["fleet2",2,260,["Ion drives","Get there first.",{speed=.07}],["Bubble shields","Get there intact.",{shield=.08}]],
	["fleet3",3,1800,["Lean crews","Fewer hands, fewer wages.",{upkeep=-.12}],["Full complement","Every gun has a second crew.",{dmg=.04,cap=1,upkeep=.06}]],
	["fleet4",4,9500,["Field mechanics","Repairs take less time.",{repair=.20,hull=.02}],["Night gunnery","They never see it coming.",{dmg=.05}]],
	["fleet5",5,18000,["Wall of ships","The line holds.",{hull=.05,shield=.05,speed=-.03}],["Wolf packs","Never be where they aim.",{speed=.08,dmg=.03}]],
	["fleet6",6,36000,["A navy","Hundreds of names on the roll.",{cap=6,upkeep=-.05}],["The old guard","Fewer, and very much better.",{hull=.08,dmg=.08}]],
	["science1",1,45,["Deep sensors","See signals sooner.",{sensor=.20}],["Field notes","Survey teams work faster.",{survey=.20}]],
	["science2",2,240,["Open academies","Everyone may ask questions.",{r_rp=.06}],["Closed laboratories","Fewer questions, better parts.",{r_circuits=.05,r_crystal=.04}]],
	["science3",3,1700,["Second survey","More crews in the dark.",{trips=1}],["Long looks","The crews you have see more.",{sensor=.15,salvage=.10}]],
	["science4",4,9200,["Shared journals","Everyone learns from everyone.",{xp=.12}],["Private patents","Ideas are worth money.",{r_rp=.03,r_cr=.04}]],
	["science5",5,17500,["Ask the sky","It has started to answer.",{r_rp=.07}],["Mind the instruments","Ships benefit from good measurement.",{dmg=.03,sensor=.15}]],
	["science6",6,40000,["What the dark is made of","It turns out to be mostly questions.",{r_rp=.12,sensor=.2}],["A workshop in every school","The children keep improving things.",{craft=.10,r_crystal=.10}]],
	["civic1",1,45,["Street lamps","People walk home singing.",{mood=3}],["Work songs","People walk to work singing.",{out=.02}]],
	["civic2",2,230,["Thick glass","Bubbles take more punishment.",{cityhp=.15}],["Rooftop guns","Bubbles give more punishment.",{cityguns=.15}]],
	["civic3",3,1600,["Public kitchens","Nobody works hungry.",{mood=4,r_food=.03}],["Company stores","Nobody works for free.",{r_cr=.05,mood=-2}]],
	["civic4",4,9000,["Planned districts","Upgrades go up in order.",{up=-.08}],["Let it sprawl","New bubbles go up anywhere.",{build=-.08}]],
	["civic5",5,17000,["A night off","One in seven, for everyone.",{mood=8,out=-.02}],["Civic pride","Fly the flag.",{mood=2,out=.03}]],
	["civic6",6,34000,["Cities that outlast us","Built to be inherited.",{cityhp=.20,build=-.06}],["A lamp for everybody","No door is locked after dark.",{mood=9,r_food=.08}]],
	["trade1",1,50,["Honest scales","Traders come back.",{trade=.02}],["Full holds","Every hull carries something.",{r_cr=.03}]],
	["trade2",2,240,["Breaker's licence","Wrecks are yours by right.",{salvage=.12}],["Fuel contracts","Buy the dark in bulk.",{r_energy=.06}]],
	["trade3",3,1600,["Bulk haulage","More through the gates.",{trade=.02,r_ore=.03}],["Fine goods","Less, but better.",{r_crystal=.06}]],
	["trade4",4,9100,["Guild charters","Others do the worrying.",{upkeep=-.06,build=-.03}],["State monopoly","You do the worrying.",{r_cr=.06,mood=-3}]],
	["trade5",5,17000,["Open ports","Everyone is welcome.",{trade=.03,mood=2}],["Letters of marque","Everyone is fair game.",{salvage=.15,dmg=.02}]],
	["trade6",6,34000,["The great road","One lane from end to end of everything.",{trade=.05,speed=.05}],["An honest coin","The same everywhere, for the first time.",{r_cr=.12}]]]
# what a bubble can grow at levels 2, 4, 6 and 8. two to pick from each time. what starts with all_ is felt by the whole empire
const DIST={
	home=[[["Guild hall","People who argue for a living.",{r_cr=.06}],["Tram depot","Goods get there in time.",{out=.04}]],[["Night market","Open till the lamps go out.",{r_cr=.06,mood=3}],["Town foundry","A small fire of your own.",{r_metal=.08}]],[["The old lamp","Everyone knows where home is.",{mood=8}],["Counting house","Everyone knows what they owe.",{r_cr=.10,mood=-3}]],[["The long table","Nobody eats alone, anywhere.",{all_mood=1.0}],["Clearing house","One ledger for everybody.",{all_r_cr=.015}]]],
	mining=[[["Wide cut","More face to work.",{out=.07}],["Pit ponies","Small machines, small appetites.",{use=-.15}]],[["Blasting crews","Loud and quick.",{out=.08,mood=-4}],["Timbered shafts","Nobody gets hurt.",{out=.03,mood=5}]],[["Crystal seam","Follow the glitter.",{x_crystal=.05}],["Mother lode","Follow the weight.",{out=.10}]],[["School of mines","Every pit has somebody who trained here.",{all_r_ore=.02}],["Rail head","Straight from the face to the furnace.",{out=.15}]]],
	foundry=[[["Second crucible","Twice the glow.",{out=.07,use=.05}],["Slag recycling","Melt it again.",{use=-.12}]],[["Alloy shop","Harder metal, and plate.",{x_hull=.05}],["Open doors","Cooler, calmer.",{mood=6,out=.02}]],[["Everburning fire","It hasn't gone out since.",{out=.10}],["Pattern library","Every part ever made.",{x_circuits=.04}]],[["Standard gauge","One size of bolt, everywhere.",{all_r_metal=.02}],["Master moulds","New bubbles go up like clockwork.",{all_build=-.005}]]],
	ice=[[["Deep bore","Straight down.",{out=.07}],["Gentle melt","Let the sun do it.",{use=-.20}]],[["Blue gallery","Crystals first.",{r_crystal=.15}],["Cisterns","Water first.",{r_water=.12}]],[["Ice harbour","Ship it by the mountain.",{out=.08}],["Bath houses","Keep some for yourselves.",{mood=10}]],[["The great reservoir","Nobody rations a bath again.",{all_r_water=.025}],["Lens grinders","They send the good ones out.",{all_r_crystal=.02}]]],
	farm=[[["Third terrace","More green.",{out=.07}],["Drip lines","Less water.",{use=-.18}]],[["Orchards","Slow, sweet, popular.",{mood=8,out=.02}],["Night crops","Lamps all night.",{out=.09,mood=-3}]],[["Seed vault","Nothing is ever lost.",{out=.08}],["Brewery","Something is sometimes lost.",{x_cr=.35,mood=4}]],[["Seed library","Borrow a turnip, return two.",{all_r_food=.025}],["Harvest fair","It goes on tour in the autumn.",{all_mood=1.0}]]],
	energy=[[["Wider column","More light.",{out=.07}],["Double shielding","Nobody glows.",{mood=5,cityhp=.1}]],[["Spare coils","Runs through anything.",{cityhp=.25,out=.02}],["Overcharge","Runs hot.",{out=.10,mood=-4}]],[["Second sun","Best seen from a distance.",{out=.10}],["Ammunition press","Put the spare heat to use.",{x_ammo=.10}]],[["Grid exchange","What one city spares, another burns.",{all_r_energy=.02}],["Arsenal","Every gun is wound here.",{all_dmg=.005}]]],
	garden=[[["Concert steps","Somebody is always playing.",{mood=6}],["Glass bazaar","Somebody is always selling.",{out=.08}]],[["Healing springs","Crews come back rested.",{repair=.06}],["Grand hotel","Guests come back broke.",{out=.08}]],[["The long garden","Every neighbour can see it.",{mood=12}],["The society season","Every neighbour pays for it.",{out=.12}]],[["Touring company","Three nights in every town.",{all_mood=2.0}],["Letters of credit","Good in any port.",{all_r_cr=.02}]]],
	research=[[["Reading room","Quiet, please.",{r_rp=.07}],["Workshop floor","Mind the sparks.",{r_circuits=.09}]],[["Survey office","Better maps.",{survey=.06,r_rp=.03}],["Night school","Better people.",{xp=.04,r_rp=.03}]],[["The big dome","See further.",{r_rp=.10}],["Prototype yard","Build it first.",{r_circuits=.12}]],[["Open library","Anyone may read anything.",{all_r_rp=.02}],["Instrument makers","Every workbench has one.",{all_r_circuits=.02}]]],
	shipyard=[[["Second slip","Ships finish sooner.",{l_yard=.12}],["Plate mill","More hull plate.",{out=.07}]],[["Dry dock","Repairs go faster.",{l_repair=.25}],["Rivet gangs","Plate goes faster.",{out=.08}]],[["Launch rails","Out of the yard at a run.",{l_yard=.20}],["Breakers' yard","Old ships into new.",{salvage=.06}]],[["Class of their own","Other yards copy the drawings.",{all_hull=.006}],["Fitting-out basin","Nobody waits for a berth.",{all_yard=.03}]]],
	military=[[["Barracks","Room for more.",{cap=1}],["Gun deck","Reach for more.",{cityguns=.05}]],[["War college","Crews learn quicker.",{xp=.05}],["Magazines","More ammunition.",{out=.10}]],[["Fortress","It isn't going anywhere.",{l_hp=.5}],["Admiralty","They are.",{cap=2}]],[["Staff college","They teach the whole fleet.",{all_dmg=.008}],["Home fleet","It never really leaves.",{cap=2}]]]}
# crew: what they do to earn experience, and what they pick from at each rank
const CREWX={
	iona=["Flying, surveys and rescues",[[["Hands on the stick","The ship you fly is quicker.",{fly=.10}],["Pathfinder","Surveys go faster.",{survey=.12}]],[["Wing leader","Fighters and corvettes hit harder.",{d_small=.06}],["Scout's eye","Signals show from further away.",{sensor=.12}]],[["Ace","Your own guns hit harder.",{fly=.10,d_pilot=.15}],["Guide","Ships travel faster.",{speed=.04}]],[["Nobody left behind","Damaged ships escape more often.",{hull=.03}],["First through the door","Wormholes open the fight your way.",{dmg=.03}]]]],
	mara=["Building, upgrades and repairs",[[["Spare parts","Repairs go faster.",{repair=.15}],["Measured twice","Upgrades cost less.",{up=-.04}]],[["Good bones","Bubbles are stronger.",{cityhp=.10}],["Tight seams","Ships are stronger.",{hull=.03}]],[["Efficiency","Worlds run on less.",{use=-.04}],["Overtime","Shipyards run on coffee.",{yard=.10}]],[["Her masterpiece","Everything works a little better.",{out=.03}],["Her apprentices","Everything costs a little less.",{build=-.05,up=-.03}]]]],
	rusk=["Trades and contracts",[[["Old friends","Better prices.",{trade=.02}],["Side business","More credits.",{r_cr=.03}]],[["Knows a man","Circuits, no questions.",{r_circuits=.04}],["Knows a yard","Wrecks, no questions.",{salvage=.10}]],[["Wages in kind","The fleet costs less.",{upkeep=-.08}],["Round on him","Everyone cheers up.",{mood=4}]],[["The big score","More credits.",{r_cr=.06}],["Going straight","Better prices.",{trade=.03}]]]],
	voss=["Battles your fleet wins",[[["Hold the line","Ships are tougher.",{hull=.03}],["Fire discipline","Ships hit harder.",{dmg=.03}]],[["Reserves","More ships.",{cap=1}],["Drill","Crews learn quicker.",{xp=.08}]],[["Screens forward","Better shields.",{shield=.06}],["Broadside","Cruisers and flagships hit harder.",{d_big=.06}]],[["He never lost a city","Bubbles fight back harder.",{cityguns=.20}],["He never lost a fight","Ships hit harder.",{dmg=.04}]]]],
	nyra=["Salvage and wrecks",[[["Crowbar","More salvage.",{salvage=.10}],["Lockpicks","Surveys go faster.",{survey=.10}]],[["Seams and cracks","Faster mining.",{mining=.08}],["Nose for it","Signals show from further away.",{sensor=.10}]],[["Second-hand hulls","Hull plate.",{r_hull=.05}],["Second-hand secrets","Research.",{r_rp=.04}]],[["Graveyard shift","More salvage.",{salvage=.15}],["Knows every wreck","Ships learn from the dead.",{xp=.08}]]]],
	orin=["Finished research and anomalies",[[["Chalk dust","More research.",{r_rp=.04}],["Tinkering","More circuits.",{r_circuits=.04}]],[["Talks to crystals","They talk back.",{r_crystal=.06}],["Talks to reactors","They calm down.",{r_energy=.05}]],[["Open questions","More research.",{r_rp=.04}],["Shield harmonics","Better shields.",{shield=.05}]],[["The theory","More research.",{r_rp=.06}],["The practice","Everything works a little better.",{out=.025}]]]]}
const GOVX=[[["Early riser","Out before the lamps.",{out=.03}],["Good listener","Knows everyone by name.",{mood=4}]],[["Penny wise","Upgrades here cost less.",{l_up=-.08}],["Safety first","The glass is checked twice.",{l_hp=.15}]],[["Beloved","They'd follow them anywhere.",{mood=7}],["Driven","They'd rather not.",{out=.06,mood=-3}]]]
const CAPX=[["Steady","Takes the hit.",{hull=.06}],["Sharp","Lands the hit.",{dmg=.06}],["Quick","Isn't there.",{speed=.08}]]
const XPN=[0,0,60,170,360,650]
const GXP=[0,0,240,720,1600]
var g
var pick={}
var xp={}
var perk={}
var sum={}
var retreat=true
func reset():
	study={}
	pick={}
	xp={}
	perk={}
	retreat=true
	raised=[]
	raised_t=60.0
	recount()
func dump():
	return {stu=study,pick=pick,xp=xp,perk=perk,ret=retreat}
func undump(d):
	pick={}
	xp={}
	perk={}
	study={}
	for k in d.get("stu",{}):
		study[k]=int(d.stu[k])
	if d.is_empty():
		# games from before version 6: keep the spirit of what was studied
		for q in [["logistics","ind1",0],["plating","fleet1",0],["engines","fleet2",0],["sensors","science1",0],["automation","ind2",1]]:
			if g.tech.has(q[0]):
				pick[q[1]]=q[2]
		for k in g.crew:
			xp[k]=XPN[mini(5,int(g.crew[k]))]
			perk[k]=[]
	else:
		for k in d.pick:
			pick[k]=int(d.pick[k])
		for k in d.xp:
			xp[k]=float(d.xp[k])
		for k in d.perk:
			perk[k]=d.perk[k].map(func(x): return int(x))
		retreat=d.get("ret",true)
	recount()
func v(k):
	return sum.get(k,0.0)
func recount():
	sum={}
	if g:
		for k in ["repair","xp"]:
			if Econ.PLAN[g.eco.plan].has(k):
				sum[k]=Econ.PLAN[g.eco.plan][k]
	for t in TREE:
		if pick.has(t[0]):
			add(t[3+pick[t[0]]][2])
	for q in STUDY:
		for n in int(study.get(q[0],0)):
			add(q[3])
	for k in perk:
		for i in perk[k].size():
			add(CREWX[k][1][i][perk[k][i]][2])
	if g:
		if g.areas.size()>g.cur:
			g.areas[g.cur].gr=area_fx()
		for i in g.areas.size():
			var a=g.areas[i]
			for k in a.get("gr",{}):
				sum[k]=sum.get(k,0.0)+a.gr[k]
			if float(a.get("uq",0.0))>=1.0:
				add(Data.place(i).fx)
		add(g.rl.sum)
		for k in g.tech:
			if Data.TECH.has(k) and Data.TECH[k].has("fx"):
				add(Data.TECH[k].fx)
		if g.cities.any(func(c): return c.owner_id==0 and c.kind=="home" and c.level>=3):
			add({r_rp=.05,build=-.04})
		if g.eco.has("muster"):
			add({yard=.20})
		if g.eco.has("spire"):
			add({sensor=.25})
		add(g.st.recount())
		add(g.sg.gifts())
		add(g.bj.gifts())
		add(g.nb.gifts())
		add(g.fn.gifts())
		add(g.pe.gifts())
		add(g.hs.gifts())
		add(g.cw.gifts())
		add(g.nt.gifts())
		add(g.plo.gifts())
		add(g.asm.gifts())
		add(g.hg.gifts())
		if g.eco.ending=="vey":
			add({dmg=.06})
func add(fx):
	for k in fx:
		sum[k]=sum.get(k,0.0)+fx[k]
# districts whose effect reaches past their own glass
const WORLDWIDE=["cap","xp","survey","repair","salvage","cityguns"]
func city_fx(c):
	var o=[]
	for i in c.dist.size():
		o.append(DIST[c.kind][i][c.dist[i]][2])
	var gp=c.gov.get("pk",[])
	for i in gp.size():
		o.append(GOVX[i][int(gp[i])][2])
	if g!=null and not c.dead:
		o.append_array(g.bl.fx_of(c))
	return o
func area_fx():
	var o={}
	for c in g.cities:
		if c.owner_id!=0 or c.dead:
			continue
		for e in city_fx(c):
			for k in e:
				if k in WORLDWIDE:
					o[k]=o.get(k,0.0)+e[k]
				elif k.begins_with("all_"):
					o[k.substr(4)]=o.get(k.substr(4),0.0)+e[k]
		# the finest of its kind: every other one works a little better for it
		if c.level>=10:
			o["out_"+c.kind]=o.get("out_"+c.kind,0.0)+.02
	return o
var hold=null
var held_={}
func keep(c):
	# while one bubble's sums are being done its bonuses are added up once, not for every question
	hold=c
	held_={}
	if c!=null:
		for e in city_fx(c):
			for k in e:
				held_[k]=held_.get(k,0.0)+e[k]
func cv(c,k):
	if c==hold:
		return held_.get(k,0.0)
	var s=0.0
	for e in city_fx(c):
		s+=e.get(k,0.0)
	return s
func fx_text(fx):
	var o=[]
	for k in fx:
		var x=fx[k]
		var n=""
		if k.begins_with("all_"):
			o.append((fx_text({k.substr(4):x}) if absf(x)*100.0==roundf(absf(x)*100.0) or k=="all_mood" else "%+.1f%% %s"%[x*100,fx_text({k.substr(4):.5}).split("% ",true,1)[-1]])+", everywhere")
			continue
		if k in ["cap","trips"]:
			n="%+d %s"%[x,WORD[k] if absf(x)!=1 else WORD[k].trim_suffix("s")]
		elif k=="mood":
			n="mood %+d"%x
		elif k.begins_with("r_"):
			n="%+d%% %s"%[roundi(x*100),Data.RNAME[k.substr(2)].to_lower()]
		elif k.begins_with("x_"):
			n="+%.2f %s a second"%[x,Data.RNAME[k.substr(2)].to_lower()]
		elif k.begins_with("out_"):
			n="%+d%% %s output"%[roundi(x*100),Data.CITY[k.substr(4)].name]
		else:
			n="%+d%% %s"%[roundi(x*100),{l_up="upgrade costs here",l_hp="strength here",l_yard="shipyard speed here",l_repair="repair speed here",d_small="fighter and corvette damage",d_big="cruiser and flagship damage",d_pilot="damage from the ship you fly"}.get(k,WORD.get(k,k))]
		o.append(n)
	return ", ".join(o)
# ---- studies: small things that can always be got a little better. they never run out, and each step costs a third more than the last
const STUDY=[
	["plate","Tougher plate","Ship hulls",{hull=.03},9000],["fields","Steadier fields","Ship shields",{shield=.03},9000],
	["guns","Truer guns","Ship damage",{dmg=.03},11000],["berths","More berths","Room to command a larger fleet",{cap=3},14000],
	["slips","Faster slipways","Shipyards",{yard=.05},7000],["glass","Stronger glass","Your bubbles",{cityhp=.05},6000],
	["deep","Deeper mines","Ore and metal",{r_ore=.03,r_metal=.03},10000],["fine","Finer work","Everything your cities make",{out=.015},16000],
	["sheds","Bigger warehouses","Room at home for goods",{room=.05},6000],["roads","Better roads","What trade brings in",{trade=.03},8000]]
var study={}
func scost(k):
	return int(k[4]*pow(1.32,int(study.get(k[0],0)))*g.pace)
func studies_open():
	return g.gals_reached()>=2 or Data.wide and g.wr.downs.size()>=2
func grant():
	return maxi(20000,int(snappedf(g.res.cr*.25,1000)))
func grant_rp():
	return int(grant()/12)
func endow():
	# money can't think, but it can pay people who do
	var c=grant()
	if not studies_open() or g.res.cr<c:
		return
	var r=grant_rp()
	g.res.cr-=c
	g.res.rp+=r
	g.play("trade")
	return true
func work_on(id):
	for k in STUDY:
		if k[0]!=id or not studies_open() or g.res.rp<scost(k):
			continue
		g.res.rp-=scost(k)
		study[id]=int(study.get(id,0))+1
		g.play("research")
		changed()
		return true
	return false
# ---- technology
func node(id)->Variant:
	for t in TREE:
		if t[0]==id:
			return t
	return null
func tcost(t):
	return int(t[2]*g.pace)
func locked(t):
	if t[1]>1:
		var p=t[0].substr(0,t[0].length()-1)+str(t[1]-1)
		if not pick.has(p):
			return "Needs the choice above it first"
	if t[1]>g.gals_reached()+1:
		return "Opens when you reach the %s galaxy"%["","","","second","third","fourth","fifth"][t[1]]
	return ""
func learn(id,i):
	var t=node(id)
	if t==null or pick.has(id) or locked(t)!="":
		return
	if g.res.rp<tcost(t):
		return g.notify("That needs %d research."%tcost(t),"ff9a7a")
	g.res.rp-=tcost(t)
	pick[id]=i
	g.play("research")
	changed()
	gain("orin",14+6*t[1])
	g.notify("%s. %s."%[t[3+i][0],fx_text(t[3+i][2]).capitalize()],"c79bff")
var stale=false
func here(i):
	# what's new in one place, without going round the whole empire. that's done for everybody a little later
	g.areas[i].gr=area_fx()
	recount()
	for c in g.cities:
		if c.owner_id==0:
			g.apply_city(c)
	stale=true
func changed():
	if g.hushed:
		return
	stale=false
	var o=g.cur
	for i in g.wd.live():
		g.wd.enter(i)
		g.areas[i].gr=area_fx()
	g.wd.enter(o)
	recount()
	for i in g.wd.live():
		g.wd.enter(i)
		for s in g.ships:
			g.apply_ship(s)
		for c in g.cities:
			if c.owner_id==0:
				g.apply_city(c)
	g.wd.enter(o)
# ---- crew: experience from work, never from a purse
func gain(k,n):
	if not g.crew.has(k):
		return
	xp[k]=xp.get(k,0.0)+n*(1.0+v("xp"))
	var r=rank_of(xp[k])
	if r>g.crew[k]:
		g.crew[k]=r
		g.notify("%s has earned rank %d. Choose what it taught them, under People."%[Data.CREW[k].name,r],"f2c46d")
		g.play("good")
		g.wd.apply_all()
func rank_of(x):
	var r=1
	for i in range(2,6):
		if x>=XPN[i]:
			r=i
	return r
func open_picks(k):
	return mini(4,g.crew.get(k,0)-1)-perk.get(k,[]).size()
func take(k,i):
	if open_picks(k)>0:
		var l=perk.get(k,[])
		l.append(i)
		perk[k]=l
		g.play("good")
		changed()
# ---- governors: time and good management
func gov_tick(c,dt):
	var q=c.gov
	q.xp=float(q.get("xp",0.0))+dt*(.35+.9*c.mood/100.0)*(1.3 if c.eff>.95 else .6)*(1.0+v("xp"))
	var r=gov_rank(c)
	if r>int(q.get("rk",1)):
		q.rk=r
		raised.append([q.n,c.title,r])
	if g.op.v.gov_t<30.0 and gov_open(c)>0:
		own_mind(c,dt)
func own_mind(c,dt):
	# somebody running a city doesn't wait for ever to be told what they're good at
	var q=c.gov
	q.wait=float(q.get("wait",0.0))+dt
	if q.wait<g.op.v.gov_t*60.0:
		return
	q.wait=0.0
	var l=q.get("pk",[])
	match l.size():
		0:
			l.append(int(c.mood<50.0))
		1:
			l.append(int(c.level>=g.level_max() or c.hp<c.maxhp*.6))
		_:
			l.append(int(c.mood>=55.0))
	q.pk=l
	stale=true
var raised=[]
var raised_t=60.0
var stale_t=45.0
func tell(dt):
	# an empire has hundreds of them, so the good news is saved up and told together
	raised_t-=dt
	stale_t-=dt
	if stale and stale_t<=0.0:
		# what they've chosen starts to count, once every so often and not for each of them
		stale_t=45.0
		changed()
	if raised_t>0.0 or raised.is_empty():
		return
	raised_t=240.0
	raised.sort_custom(func(a,b): return a[2]>b[2])
	var b=raised[0]
	if raised.size()==1:
		g.quiet("%s, governor of %s, has earned rank %d."%b,"f2c46d")
	elif raised.size()==2:
		g.quiet("%s of %s has earned rank %d as governor, and %s of %s has earned rank %d."%(b+raised[1]),"f2c46d")
	else:
		g.quiet("%d governors have earned a new rank. %s of %s is the best of them, at rank %d."%([raised.size()]+b),"f2c46d")
	raised=[]
func gov_rank(c):
	var r=1
	for i in range(2,5):
		if c.gov.get("xp",0.0)>=GXP[i]:
			r=i
	return r
func gov_open(c):
	return gov_rank(c)-1-c.gov.get("pk",[]).size()
func gov_take(c,i):
	if gov_open(c)>0:
		var l=c.gov.get("pk",[])
		l.append(i)
		c.gov.pk=l
		g.play("good")
		changed()
# ---- bubbles
func slots(c):
	return c.level/2
func dist_open(c):
	return DIST.has(c.kind) and c.dist.size()<mini(4,slots(c))
func grow(c,i):
	if dist_open(c):
		c.dist.append(i)
		g.play("build")
		gain("mara",6)
		changed()
# ---- captains of named ships
func cap_open(s):
	return s.nm!="" and s.rk>=2 and s.tr<0
func cap_take(s,i):
	s=g.wd.real(s)
	if s==null:
		return
	s.tr=i
	g.play("good")
	g.apply_ship(s)
func waiting():
	var n=0
	for k in g.crew:
		n+=maxi(0,open_picks(k))
	for c in g.mine():
		n+=int(dist_open(c))+mini(1,gov_open(c))
	for s in g.all_ships():
		if cap_open(s):
			n+=1
	return n

