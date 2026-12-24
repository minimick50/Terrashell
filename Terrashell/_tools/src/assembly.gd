class_name Assembly
extends RefCounted
# once you hold a second galaxy your empire is too big to be run from one table. every galaxy sends its seats to the Assembly, and every half an hour or so
# there's something to settle. each motion is a choice between two laws, both for good. galaxies lean the way their cities do, so what you build where decides who's for what.
# you can back a side (you count for a third of the house), promise people things to bring them round, or keep out of it and let them settle it themselves.
# a galaxy that gets its way works harder. one that never does stops trying
const LEAN={makers=["Makers","They want furnaces lit and quotas met.","e08a4a"],growers=["Growers","They want water, sleep and fair weather.","8fc36a"],thinkers=["Thinkers","They want time, quiet and more chalk.","b48cff"],
	traders=["Traders","They want open lanes and shorter queues.","f2c46d"],keepers=["Keepers","They want to know who's on watch.","7fb0e8"]}
const OF={mining="makers",foundry="makers",energy="makers",farm="growers",ice="growers",research="thinkers",garden="traders",home="traders",military="keepers",shipyard="keepers"}
const WHO=["Dame Orla Finch","Tobias Reek","Mother Anselm","Pell Harrow","The Member for Ash"]
# id, title, what it's about, then each side: name, what it means, effects, who's for it
const M=[
	["hours","The eight-hour bell","Somebody has hung a bell in the works and is threatening to ring it.",["Ring it","Eight hours, then home. People come back rested.",{mood=5,out=-.02},["growers","thinkers"]],["Take it down","The furnaces don't get tired, and neither should anybody else.",{r_metal=.08,r_ore=.05,mood=-3},["makers","traders"]]],
	["lanes","Who pays for the lanes","The convoys use them. The convoys break them. The convoys would like somebody else to mend them.",["A toll on every load","The lanes pay for themselves, slowly.",{haul=.15,trade=-.02},["makers","keepers"]],["Open lanes","No tolls and no gates. Everything costs a little less everywhere.",{trade=.06,r_cr=.03},["traders","growers"]]],
	["schools","A school in every bubble","There are eleven children in the audience, and they've brought a petition.",["Build them","It'll be years before it pays. It'll pay for years.",{r_rp=.08,xp=.06},["thinkers","growers"]],["Apprentice them","A trade by twelve and a wage by thirteen.",{build=-.05,up=-.04},["makers","traders"]]],
	["militia","Guns under the glass","Every city wants to feel safe. They don't agree about what from.",["Arm the cities","A gun on every roof, and somebody's uncle behind it.",{cityguns=.15,cityhp=.10},["keepers","makers"]],["Send them to the fleet","Better one good navy than a hundred nervous uncles.",{cap=5,dmg=.02},["traders","thinkers"]]],
	["water","The water question","One galaxy has it. Three want it. The fourth has started bottling it.",["Share it out","So much a head, wherever you live.",{r_water=.10,r_food=.06,mood=2},["growers","keepers"]],["Let it find its price","It'll go where it's wanted most.",{r_cr=.06,r_water=.03},["traders","makers"]]],
	["glass","Old glass","Some of the first bubbles are older than the people who tend them, and they creak.",["Mend it","Every pane, starting with the oldest.",{cityhp=.18},["keepers","growers"]],["Build new","Leave the old ones to the pigeons.",{build=-.10,cityhp=-.04},["makers","traders"]]],
	["letters","The lending post","Letters take a month from one end to the other. A novel arrived last week in the wrong order.",["Fast boats for letters","News, seed catalogues, and arguments, all while they're still fresh.",{r_rp=.05,mood=3},["thinkers","traders"]],["Fast boats for freight","People can shout.",{haul=.18},["makers","keepers"]]],
	["prizes","Prize money","The crews bring wrecks home. The crews would like to be thanked for it, in coin.",["Pay the crews","A tenth of everything they bring in.",{salvage=.18,xp=.05,upkeep=.05},["keepers","traders"]],["It belongs to everyone","Straight to the yards, every rivet.",{r_hull=.10,yard=.06},["makers","growers"]]],
	["feast","A day off","The proposal is one day a year with nothing in it. It has run to forty pages.",["Lantern Day","Everybody stops. Somebody will have to mind the reactors, and they'll be given cake.",{mood=6,out=-.01},["growers","traders"]],["Founders' Day","Everybody works, but with bunting.",{out=.03},["makers","keepers"]]],
	["clerks","How many clerks","There are more people counting the empire than living in some of it.",["Fewer clerks","Trust people. Lock the good spoons away first.",{books=-.12},["traders","makers"]],["Better clerks","If it's written down properly it only has to be done once.",{books=-.04,use=-.06},["thinkers","keepers"]]],
	["strangers","People at the door","They've come from places the Dominion put out. They've brought what they could carry.",["Let them in","Every house can find a chair.",{out=.03,mood=2,use=.02},["growers","thinkers"]],["Give them a ship","And a course, and a berth in the fleet if they'd like one.",{cap=4,hull=.02},["keepers","traders"]]],
	["mines","Deeper","The easy rock is gone. There is more, under where people live.",["Dig","They'll get used to the noise.",{r_ore=.14,r_crystal=.08,mood=-2},["makers","thinkers"]],["Let it lie","Some of it's holding the rest up.",{mood=3,room=.08},["growers","keepers"]]],
	["secrets","The sealed room","Your laboratories have a locked door, and everybody has seen the light under it.",["Open it","Anybody may read anything. Bring your own chair.",{r_rp=.10},["thinkers","growers"]],["Keep it shut","Some of what's in there goes off.",{dmg=.04,shield=.03},["keepers","makers"]]],
	["bread","The price of bread","It's gone up. Nobody can say who put it up. Everybody has a theory, and it's always the next galaxy along.",["Fix it","A loaf's a loaf.",{mood=5,r_cr=-.02},["growers","keepers"]],["Leave it","Dear bread makes busy bakers.",{r_food=.12},["traders","makers"]]],
	["yards","The great slip","One enormous slipway, or a great many small ones.",["One great slip","For the ships you only build once.",{yard=.12,hull=.02},["makers","keepers"]],["A slip in every place","Nothing grand. Nothing late, either.",{yard=.06,repair=.12},["traders","growers"]]],
	["night","Lights out","The lamps burn all night, everywhere, and nobody can remember why.",["Leave them on","Somebody might be coming home.",{calm=.12,mood=2},["keepers","growers"]],["Turn them down","The stars are quite good, if you let them.",{r_energy=.12,use=-.03},["thinkers","traders"]]],
	["song","The anthem","There are two. They don't scan together. They've been tried.",["The old one","It has a verse about the lamps. People stand up straighter.",{dmg=.03,cityhp=.05},["keepers","makers"]],["The new one","You can dance to it.",{mood=4,trade=.02},["traders","thinkers"]]],
	["seats","Who sits where","The Assembly would like to discuss the Assembly.",["More seats for the small places","It'll take longer. It'll be better.",{mood=3,books=-.05},["growers","thinkers"]],["More seats for the big ones","They pay for the hall.",{out=.03,mood=-1},["makers","traders"]]]]
const GAP=1900.0        # between one sitting and the next
const SIT=900.0         # how long they'll wait for you before they settle it without you
var g
var on=false
var law={}             # motion -> which side passed, 0 or 1
var now=""             # the motion on the table
var t=600.0            # until the next one, or until they stop waiting
var back=-1            # the side you're backing
var P=[0.0,0.0,0.0,0.0,0.0]      # what each galaxy thinks of how things have gone, from -100 to 100
var won=[0,0,0,0,0]
var paid={}            # galaxy -> 1, this sitting: somebody has been promised something
var strike={}          # galaxy -> until when nobody's working very hard
var ct=0.0
var seats_=[]
func reset():
	on=false
	law={}
	now=""
	t=600.0
	back=-1
	P=[0.0,0.0,0.0,0.0,0.0]
	won=[0,0,0,0,0]
	paid={}
	strike={}
	seats_=[]
	ct=0.0
func dump(): return {o=on,l=law,n=now,t=t,b=back,p=P,w=won,d=paid.keys(),s=strike}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	on=d.o
	for k in d.l: law[k]=int(d.l[k])
	now=d.n
	t=float(d.t)
	back=int(d.b)
	for k in 5: P[k]=float(d.p[k]); won[k]=int(d.w[k])
	for k in d.d: paid[int(k)]=1
	for k in d.s: strike[int(k)]=float(d.s[k])
static func motion_(id)->Variant:
	for q in M: if q[0]==id: return q
	return null
func motion(id)->Variant: return motion_(id)
func gifts():
	var o={}
	for id in law:
		var fx=motion(id)[3+law[id]][2]
		for x in fx: o[x]=o.get(x,0.0)+fx[x]
	return o
func spirit(k):
	# how hard a galaxy works for how it feels about things
	if not on: return 1.0
	if strike.get(k,0.0)>g.T: return .7
	return 1.06 if P[k]>=60.0 else 1.03 if P[k]>=25.0 else .92 if P[k]<=-60.0 else .96 if P[k]<=-25.0 else 1.0
# ---- who sits in it
func count():
	# seats by how many live there, and leanings by what they do all day
	seats_=[]
	for k in 5:
		var n=0
		var by={}
		if g.gal_known(k):
			for i in Data.GAL[k].areas:
				if i>=g.areas.size() or not g.wd.has(i): continue
				for c in g.sd.cities(i):
					n+=1
					var l=OF.get(c.kind,"traders")
					by[l]=by.get(l,0.0)+(1.0 if c.kind!="energy" else .5)
		if n<6:
			seats_.append(null)
			continue
		var S=1+int(n/9.0)
		# each leaning gets its share of the seats, and the odd ones go to whoever there's most of
		var L=by.keys()
		L.sort_custom(func(a,b): return by[a]>by[b])
		var all_=by.values().reduce(func(a,b): return a+b,0.0)
		var o={}
		var left=S
		for l in L:
			var m=mini(left,int(round(S*by[l]/all_)))
			if m>0: o[l]=m
			left-=m
		if left>0: o[L[0]]=int(o.get(L[0],0))+left
		seats_.append({n=S,by=o,top=L[0]})
func seats():
	if seats_.is_empty(): count()
	return seats_
func votes(k,id):
	# how one galaxy would vote if it were left alone: [for the first side, for the second]
	var S=seats()[k]
	if S==null: return [0,0]
	var q=motion(id)
	var a=0
	var b=0
	for l in S.by:
		if l in q[3][3]: a+=S.by[l]
		elif l in q[4][3]: b+=S.by[l]
		else:
			a+=S.by[l]/2
			b+=S.by[l]-S.by[l]/2
	if back>=0 and paid.has(k):
		# they've been promised something. most of them can be brought round
		var m=int(ceil((b if back==0 else a)*.7))
		if back==0: b-=m; a+=m
		else: a-=m; b+=m
	return [a,b]
func total(): return seats().reduce(func(x,s): return x+(s.n if s!=null else 0),0)
func yours(): return maxi(2,int(round(total()*.34)))
func tally(id):
	var a=0
	var b=0
	for k in 5:
		var v=votes(k,id)
		a+=v[0]
		b+=v[1]
	if back==0: a+=yours()
	elif back==1: b+=yours()
	return [a,b]
# ---- how it goes
func tick(dt):
	if not Data.big: return
	ct-=dt
	t-=dt
	if not on:
		if g.gals_reached()<2 or g.total_bubbles()<110: t=maxf(t,240.0); return
		if t>0.0: return
		on=true
		count()
		g.hud.big("The Assembly")
		g.notify("Your galaxies have hired a hall, elected people to sit in it, and sent you a chair. They'd like to be asked about things from now on. It's under Council.","f2c46d")
		g.play("good")
		call_()
		return
	if ct<=0.0:
		ct=20.0
		count()
		for k in 5: P[k]=move_toward(P[k],0.0,.12)
	if t>0.0: return
	if now=="": call_()
	else: settle()
func left(): return M.filter(func(q): return not law.has(q[0]))
func call_():
	# something new to talk about
	var L=left()
	paid={}
	back=-1
	if L.is_empty():
		# everything's been settled once. now and then they think again
		var id=M.pick_random()[0]
		now=id
	else: now=L[randi()%mini(4,L.size())][0]
	t=SIT
	var q=motion(now)
	g.notify("The Assembly is sitting: %s. %s"%[q[1].to_lower(),q[2]],"e8d5a0")
	g.play("click")
func side(s): back=-1 if back==s else s
func promise_cost(k):
	var S=seats()[k]
	var x=Data.PAY[Data.GAL[k].t]*g.pace*(S.n if S!=null else 1)
	return {brandy=int(6*x)+4,cloth=int(9*x)+6}
func promise(k):
	if now=="" or back<0 or paid.has(k) or not g.can(promise_cost(k)): return
	g.pay(promise_cost(k))
	paid[k]=1
	P[k]=minf(100.0,P[k]+6.0)
	g.play("trade")
func settle():
	# hands up
	if now=="": return
	var q=motion(now)
	var v=tally(now)
	var s=0 if v[0]>v[1] or v[0]==v[1] and back!=1 else 1
	var was=law.get(now,-1)
	for k in 5:
		if seats()[k]==null: continue
		var b0=back
		var p0=paid
		back=-1
		paid={}
		var w=votes(k,now)
		back=b0
		paid=p0
		var for_=w[s]/maxf(1.0,w[0]+w[1])
		if for_>.55: P[k]=minf(100.0,P[k]+14.0+20.0*(for_-.55)); won[k]+=1
		elif for_<.45: P[k]=maxf(-100.0,P[k]-(12.0+20.0*(.45-for_))*(.5 if paid.has(k) else 1.0))
	law[now]=s
	var L=q[3+s]
	g.hud.big(L[0])
	g.notify("%s, by %d to %d%s. %s %s."%[q[1],maxi(v[0],v[1]),mini(v[0],v[1]),"" if back<0 else ", as you asked" if back==s else ", in spite of you",L[1],g.hud.up1(g.gr.fx_text(L[2]))],"f2c46d")
	if was>=0 and was!=s: g.notify("They've changed their minds. It used to be the other way.","ffb08a")
	g.play("good" if back<0 or back==s else "alert")
	now=""
	back=-1
	paid={}
	t=GAP*lerpf(1.0,g.pace,.5)*randf_range(.85,1.15)
	g.gr.changed()
	for k in 5:
		if P[k]<=-70.0 and strike.get(k,0.0)<g.T:
			strike[k]=g.T+720.0
			g.notify("%s has had enough of losing. They've put their tools down, all of them, very neatly. Promise them something, or wait twelve minutes."%Data.GAL[k].name,"ff7a5c")
			g.play("alert")
func sorry_cost(k):
	var c=promise_cost(k)
	for x in c: c[x]*=2
	c.cr=int(2500*Data.PAY[Data.GAL[k].t]*Data.COST[Data.GAL[k].t]**.5*g.pace)
	return c
func sorry(k):
	if strike.get(k,0.0)<=g.T or not g.can(sorry_cost(k)): return
	g.pay(sorry_cost(k))
	strike.erase(k)
	P[k]=-20.0
	g.notify("%s is back at work. The kettle was still warm."%Data.GAL[k].name,"8fd07a")
	g.play("good")
func feel(k):
	var p=P[k]
	return "On strike" if strike.get(k,0.0)>g.T else "Delighted" if p>=60.0 else "Pleased" if p>=25.0 else "Furious" if p<=-60.0 else "Grumbling" if p<=-25.0 else "Content"
func word():
	if not on: return []
	for k in 5: if strike.get(k,0.0)>g.T: return ["%s is on strike"%Data.GAL[k].name,"They've lost one vote too many. Promise them something, under Council.","assembly",""]
	if now=="" or back>=0: return []
	return ["The Assembly is sitting",motion(now)[1]+". Say which side you're on, or they'll settle it without you in %s."%g.hud.mmss(t),"assembly",""]
