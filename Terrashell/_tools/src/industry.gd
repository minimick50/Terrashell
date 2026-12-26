class_name Industry
extends RefCounted
# what cities work on, what their people want, how much there's room for, what has to be delivered before anything is built,
# and the great shipments that open the way from one galaxy to the next
# ---- what a kind of bubble can work on. the first is what it does anyway. inputs and outputs are a second, before its level and the rest
const LINE={
	mining=[{n="Ore",d="Rock, broken small.",ic="ore"},
		{n="The local seam",d="What this galaxy has and no other does.",lv=2,out={nat=.16},use={energy=.10},nat=true}],
	foundry=[{n="Smelting",d="Ore in, metal out.",ic="metal"},
		{n="Glassworks",d="Sand, fire and a steady hand. Every bubble needs glass.",ic="glass",lv=1,out={glass=.50},use={ore=.50,energy=.20}},
		{n="Machine shop",d="Gears, valves, bearings. Cities can't grow without them.",ic="parts",lv=2,out={parts=.32},use={metal=.50,energy=.15}},
		{n="Engine works",d="Big ones. Heavy ships need them.",ic="engine",lv=5,out={engine=.10},use={parts=.30,circuits=.06,energy=.25}}],
	ice=[{n="Drilling",d="Water, and some blue crystal.",ic="water"},
		{n="Cutting hall",d="Never mind the water. Crystals only.",ic="crystal",lv=2,out={crystal=.38},use={energy=.14}},
		{n="The local seam",d="What this galaxy has and no other does, from under the ice.",lv=2,out={nat=.14},use={energy=.10},nat=true}],
	farm=[{n="Food",d="Glasshouses and terraces.",ic="food"},
		{n="Weavers",d="Flax on the terraces, looms underneath. People want new coats.",ic="cloth",lv=2,out={cloth=.34},use={water=.25}},
		{n="Stillhouse",d="It takes a lot of good food to make a little good brandy.",ic="brandy",lv=4,out={brandy=.20},use={food=.30,water=.10}}],
	energy=[{n="Power",d="A plasma column that runs everything else.",ic="energy"},
		{n="The local seam",d="What this galaxy has and no other does, drawn out of the dust.",lv=2,out={nat=.12},use={},nat=true}],
	research=[{n="Study",d="Research, and a few circuits.",ic="rp"},
		{n="Circuit hall",d="No more reading. Everybody solders.",ic="circuits",lv=2,out={circuits=.46},use={crystal=.12,metal=.12,energy=.20}},
		{n="Fine instruments",d="Lenses, clocks and compasses that never lie.",ic="instr",lv=4,out={instr=.13},use={glass=.20,circuits=.08}}]}
# what people come to want as their city grows: from which level, what, how much each bubble gets through a second, and why
const WANTS=[[3,"cloth",.010,"new coats"],[5,"brandy",.008,"a drink at the end of the week"],[7,"instr",.005,"clocks that keep time"],[9,"nat",.004,"things from far away"]]
# what it takes to provision an expedition out of each galaxy. "nat" is what that galaxy alone has
const CROSS=[
	{metal=1200,food=900,glass=450,cloth=220},
	{metal=16000,food=9000,glass=6000,parts=3000,cloth=3000,nat=1200},
	{metal=60000,water=26000,parts=16000,brandy=9000,instr=3500,nat=5000},
	{metal=150000,energy=80000,parts=45000,brandy=24000,instr=12000,engine=3500,nat=16000}]
# on the larger maps there's an empire three times the size to provision it from
const CROSSW=[
	{metal=1200,food=900,glass=450,cloth=220},
	{metal=60000,food=34000,glass=24000,parts=16000,cloth=26000,nat=14000},
	{metal=420000,water=160000,parts=190000,brandy=60000,instr=60000,nat=70000},
	{metal=950000,energy=600000,parts=400000,brandy=140000,instr=130000,engine=14000,nat=110000}]
# and with a longer beginning there's more to send, and more people to send it
const CROSSX=[
	{metal=42000,food=27000,water=18000,glass=12000,cloth=4500},
	{metal=190000,food=120000,energy=90000,glass=70000,parts=45000,cloth=55000,nat=36000}]
var g
var room={}           # how much home has room for, by good
var cx={}             # the crossings under way: galaxy -> {to, from, all, need, on, t}
var keep=0            # how many haulers to keep, replacing any that are lost
var kt=0.0
var ct=0.0
var full_said={}
var guilds=false     # they decide who works on what
var gt_=0.0
var stale={}         # sleeping places whose books need doing again
func reset():
	opened=[]
	taller=[]
	told_t=60.0
	room={}
	cx={}
	keep=0
	kt=0.0
	ct=0.0
	full_said={}
	stale={}
	guilds=false
	gt_=0.0
func dump(): return {cx=cx,keep=keep,gu=guilds}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	keep=int(d.keep)
	guilds=d.get("gu",false)
	for k in d.cx:
		var q=d.cx[k]
		q.to=int(q.to)
		q.from=int(q.from)
		cx[str(k)]=q
# ---- lines
func native(i):
	# the good that only this place's galaxy has
	return Data.NATIVE.get(Data.GAL[Data.gal_of(i)].theme,"")
func natives():
	# the ones this game has, in the order you come to them
	var o=[]
	for G in Data.GAL: if Data.NATIVE.has(G.theme): o.append(Data.NATIVE[G.theme])
	return o
func lines(c): return LINE.get(c.kind,[])
func line(c):
	var L=lines(c)
	return L[c.line] if c.line>0 and c.line<L.size() else {}
func outs(c,i=-1):
	var l=line(c)
	if not l.has("out"): return Data.CITY[c.kind].out
	if not l.has("nat"): return l.out
	var nv=native(g.cur if i<0 else i)
	return {nv:l.out.nat} if nv!="" else {}
func uses(c):
	var l=line(c)
	return l.use if l.has("use") else Data.CITY[c.kind].use
func line_why(c,j):
	var l=lines(c)[j]
	if l.has("nat") and native(g.wd.area_of(c))=="": return "There's nothing of that sort in this galaxy."
	if c.level<int(l.get("lv",1)): return "From level %d."%l.lv
	return ""
func line_cost(): return {cr=int(120*g.cost_k()*g.pace)}
func set_line(c,j):
	if c.line==j or line_why(c,j)!="" or not g.can(line_cost()): return
	g.pay(line_cost())
	c.line=j
	c.fit=40.0
	g.play("build")
	g.notify("%s is changing over to %s. Give them a minute."%[c.title,lines(c)[j].n.to_lower()],"f2c46d")
func makers(k):
	# who makes a good, in words
	var o=[]
	for b in Data.CITY: if b!="nemesis" and Data.CITY[b].out.has(k): o.append(Data.CITY[b].name)
	for b in LINE:
		for l in LINE[b]:
			if l.has("out") and (l.out.has(k) or (l.has("nat") and k in natives())): o.append("%s (%s)"%[l.n if not l.has("nat") else "The local seam",Data.CITY[b].name])
	return o
func how(k):
	# what to do about having none, as the end of a sentence
	for b in LINE:
		for l in LINE[b]:
			if l.has("out") and l.out.has(k): return "Set %s %s to %s"%["an" if Data.CITY[b].name[0] in "AIEOU" else "a",Data.CITY[b].name,l.n.to_lower()]
	if k in natives(): return "Set a Mining World in its own galaxy to the local seam"
	for b in Data.CITY: if b!="nemesis" and b!="home" and Data.CITY[b].out.has(k): return "Build %s %s"%["an" if Data.CITY[b].name[0] in "AIEOU" else "a",Data.CITY[b].name]
	return "Look for some"
# ---- the whole empire's work at once: how many cities make a thing, one more, one fewer
func maker(c,k,i):
	# which of its lines makes k, or none
	var L=lines(c)
	for j in range(1,L.size()):
		if L[j].has("nat"):
			if native(i)==k: return j
		elif L[j].out.has(k): return j
	return -1
func each(f,dark=false):
	# every city of yours, awake or not: f(city, place)
	for i in g.wd.all():
		for c in ((g.cities if i==g.cur else g.wd.W[i].cities) if g.wd.W.has(i) else g.wd.Z[i].c): if c.owner_id==0 and (dark or not c.dead): f.call(c,i)
func made_by(k): return int(made().get(k,0))
func made():
	# how many cities are on each finer good, counted in one go
	var o={}
	each(func(c,i):
		if c.line<=0: return
		var l=lines(c)[c.line]
		if l.has("nat"): o[native(i)]=int(o.get(native(i),0))+1
		else: for k in l.out: o[k]=int(o.get(k,0))+1)
	return o
func can_make(k):
	for b in LINE: for l in LINE[b]: if l.has("out") and (l.out.has(k) or (l.has("nat") and k in natives())): return true
	return false
func plain():
	# how many of each kind are still on what they do anyway
	var o={}
	each(func(c,_i): if c.line==0: o[c.kind]=o.get(c.kind,0)+1)
	return o
func one_more(k):
	# the best city that can be spared: a high level, and not the last of its kind on the basics
	var P=plain()
	var best={s=-1.0}
	each(func(c,i):
		var j=maker(c,k,i)
		if j<0 or c.line!=0 or c.fit>0.0 or not c.need.is_empty() or c.level<int(lines(c)[j].get("lv",1)): return
		var s=c.level*Data.PAY[Data.AREAS[i].t]*(1.0 if P.get(c.kind,0)>1 else .1)
		if s>best.s:
			best.s=s
			best.id=c.id
			best.i=i
			best.j=j)
	if best.s<=0.0: return false
	return put_on(best.i,best.id,best.j)
func one_fewer(k):
	var worst={s=1e9}
	each(func(c,i):
		if c.line==0 or maker(c,k,i)!=c.line: return
		var s=c.level*Data.PAY[Data.AREAS[i].t]
		if s<worst.s:
			worst.s=s
			worst.id=c.id
			worst.i=i)
	if worst.s>=1e9: return false
	return put_on(worst.i,worst.id,0)
func put_on(i,id,j):
	if g.wd.Z.has(i):
		# asleep: it's changed in the books, and what the place makes is worked out again, without waking anybody
		for c in g.wd.Z[i].c:
			if c.id!=id or c.line==j: continue
			var k={cr=int(120*Data.COST[Data.AREAS[i].t]*g.pace)}
			if c.level<int(lines(c)[j].get("lv",1)) or not g.can(k): return false
			g.pay(k)
			c.line=j
			c.q.ln=j
			stale[i]=1
			return true
		return false
	var o=g.cur
	var ok=false
	g.wd.enter(i)
	for c in g.cities:
		if c.id==id:
			set_line(c,j)
			ok=c.line==j
	g.wd.enter(o)
	return ok
func aim(k):
	# glass is what bubbles are made of, so there's always a use for it
	# how much of a fine good it's wise to have by: something for the people, and whatever the expedition is short of
	var a=room.get(k,400.0)*.12
	for q in cx.values(): a+=minf(q.need.get(k,0.0),room.get(k,1e6)*.8)
	return a
func arrange():
	# the guilds: see what's short, spare a city for it, and let it go when there's plenty. a couple of changes at a time
	for f in guild_work(): f.call()
func guild_work(): return [let_go,basics,look_short,find_work]      # in four parts, so a big empire can do each in a picture of its own
func let_go():
	var M=made()
	for k in Data.K:
		if not can_make(k): continue
		var have=g.res.get(k,0.0)
		if have>maxf(aim(k)*1.6,room.get(k,1e6)*.5) and g.rate.get(k,0.0)>0.0 and int(M.get(k,0))>0: one_fewer(k)
func basics():
	# the basics come first
	var M=made()
	for q in [["metal","foundry"],["food","farm"],["water","ice"],["energy","energy"],["ore","mining"]]:
		if g.res.get(q[0],0.0)<room.get(q[0],400.0)*.03 and g.rate.get(q[0],0.0)<.2:
			for k in Data.K:
				if can_make(k) and int(M.get(k,0))>0 and LINE[q[1]].any(func(l): return l.has("out") and l.out.has(k)) and g.res.get(k,0.0)>30.0:
					one_fewer(k)
					break
	# and nobody makes gears out of the last of the metal
	if bare_() and int(M.get("parts",0))>0: one_fewer("parts")
func bare_(): return g.res.get("metal",0.0)<room.get("metal",400.0)*.02 and g.res.get("parts",0.0)>40.0
func look_short():
	var P=plain()
	var bare=bare_()
	var L=[]
	for k in Data.K:
		if k=="parts" and bare: continue
		if not can_make(k) or k in ["crystal","circuits"] and g.res.get(k,0.0)>room.get(k,400.0)*.1: continue
		var a=maxf(1.0,aim(k))
		var lack=1.0-g.res.get(k,0.0)/a-g.rate.get(k,0.0)*180.0/a
		if lack>.1: L.append([lack,k])
	L.sort_custom(func(x,y): return x[0]>y[0])
	var n=0
	for q in L:
		if n>=2: break
		# somebody who can be spared, that is: not the last one doing the basics
		var ok=false
		for b in LINE:
			var bk=Data.CITY[b].out.keys()[0]
			if (P.get(b,0)>1 or g.res.get(bk,0.0)>room.get(bk,1e6)*.4) and LINE[b].any(func(l): return l.has("out") and (l.out.has(q[1]) or (l.has("nat") and q[1] in natives()))): ok=true
		if ok and one_more(q[1]): n+=1
func find_work():
	# one galaxy a time, so nobody ever feels it
	turn=(turn+1)%5
	busy_up(turn,clampi(1+g.wd.all().size()/8,2,9))
var turn=0
func busy_up(gal,most_):
	# anybody whose sheds are full could be making something else, if home is short of it and there's room for it where they are. gal -1 is everywhere
	var L=[]
	for i in g.wd.all():
		if i==0 or gal>=0 and Data.gal_of(i)!=gal: continue
		var S=g.tr.store(i)
		var nv=native(i)
		for c in g.sd.cities(i):
			if c.dead or c.fit>0.0 or not c.need.is_empty() or not idle(c,i): continue
			var ls=lines(c)
			var bj=-1
			var bk=""
			var bv=0.0
			for j in ls.size():
				var l=ls[j]
				if j==c.line or c.level<int(l.get("lv",1)): continue
				var k=nv if l.has("nat") else l.out.keys()[0] if l.has("out") else Data.CITY[c.kind].out.keys()[0]
				if k=="" or k in ["cr","rp"]: continue
				var f=g.res.get(k,0.0)/maxf(1.0,room.get(k,1e6))
				if f>.45 or full(i,k): continue
				var v=1.0-f
				# not much good without something to make it from
				for u in l.get("use",{}): if S.get(u,0.0)<40.0: v*=.3
				if v>bv:
					bv=v
					bj=j
					bk=k
			if bj>=0 and bv>.25: L.append([bv*c.level*Data.PAY[Data.AREAS[i].t],i,c.id,bj,bk])
	L.sort_custom(func(a,b): return a[0]>b[0])
	var n=0
	# spread over the goods, or everybody would turn to the same one
	var by={}
	for q in L:
		if n>=most_: break
		if int(by.get(q[4],0))>most_/3: continue
		if put_on(q[1],q[2],q[3]):
			n+=1
			by[q[4]]=int(by.get(q[4],0))+1
	return n>0
# ---- people
func wants(c):
	# what this city's people have come to want: [good, how much a second, why]
	var o=[]
	if c.owner_id!=0 or not Data.big and g.T<0.0: return o
	var ts=g.fr.taste()
	for w in WANTS:
		if c.level<w[0]: break
		var k=w[1]
		if k=="nat":
			k=foreign(c)
			if k=="": continue
		o.append([k,w[2]*ts*(3.0 if c.kind=="home" else 1.0)*(1.0+.1*(c.level-w[0])),w[3]])
	return o
func foreign(c):
	# something from another galaxy than their own. not the same for every city
	var i=g.cur if g.wd.area_of(c)<0 else g.wd.area_of(c)
	var own=native(i)
	var L=[]
	for k in 5: if g.gal_known(k) and Data.NATIVE.has(Data.GAL[k].theme) and Data.NATIVE[Data.GAL[k].theme]!=own: L.append(Data.NATIVE[Data.GAL[k].theme])
	return L[c.id%L.size()] if L.size()>0 else ""
func content(c): return c.comf>=wants(c).size()-.4
func grow_why(c):
	# a city won't grow past the third level until its people have what they want
	var L=wants(c)
	if L.is_empty() or content(c): return ""
	var miss=L.slice(int(c.comf+.4)).map(func(w): return Data.RNAME[w[0]].to_lower())
	return "Its people want %s first."%" and ".join(miss)
func serve(c,r,S,dt):
	# called once a turn for each bubble: they take what they want if it's there
	var n=0.0
	var all_=true
	for w in wants(c):
		wish[w[0]]=wish.get(w[0],0.0)+w[1]
		if S.get(w[0],0.0)>w[1]*dt*4.0:
			r[w[0]]=r.get(w[0],0.0)-w[1]
			if all_: n+=1.0
		else: all_=false
	c.comf=move_toward(c.comf,n,dt*.05)
var wish={}          # all that the people of the place in hand want, whether it's there or not, so that somebody brings it
# ---- room for things
func size_of(k): var p=Data.PRICE.get(k,4.0); return 1.3 if p<=4.0 else 1.0 if p<=9.0 else .7 if p<=14.0 else .35 if p<=40.0 else .15
func measure():
	var n=0.0
	var sum_=[0.0]
	# the warehouses are under the Home Cities at home. everywhere else adds a shed or two
	each(func(c,i): sum_[0]+=700.0*(1.0+.5*(c.level-1)) if c.kind=="home" and i==0 else 60.0+15.0*c.level,true)
	n=sum_[0]
	n*=1.0+.05*g.wr.got("store")+g.gr.v("room")
	for k in Data.K: room[k]=(700.0+n)*size_of(k)
func space(k): return maxf(0.0,room.get(k,1e9)-g.res.get(k,0.0))
func full(i,k):
	if k in ["cr","rp"]: return false
	if i==0: return g.res.get(k,0.0)>=room.get(k,1e9)
	return g.tr.store(i).get(k,0.0)>=g.tr.most(i)*size_of(k)*.995
func idle(c,i):
	# nowhere to put it, so nobody makes it
	var o=outs(c)
	if c.kind=="home" or o.is_empty(): return false
	for k in o: if not full(i,k): return false
	return true
# ---- building away from home: the credits are paid at once, the rest has to get there
func order(c,cost,up):
	var nd={}
	for k in cost: if k!="cr" and cost[k]>0: nd[k]=float(cost[k])
	c.need=nd
	c.all=nd.duplicate()
	c.up=up
	deliver(c,g.cur)
func left(c):
	var a=0.0
	var b=0.0
	for k in c.all:
		a+=c.need.get(k,0.0)*Data.PRICE.get(k,1.0)
		b+=c.all[k]*Data.PRICE.get(k,1.0)
	return a/maxf(1.0,b)
func deliver(c,i):
	var S=g.tr.store(i)
	for k in c.need.keys():
		var n=minf(c.need[k],S.get(k,0.0))
		if n<=0.0: continue
		S[k]-=n
		c.need[k]-=n
		if c.need[k]<=.01: c.need.erase(k)
	return c.need.is_empty()
func finish(c):
	var up=c.up
	c.all={}
	c.up=false
	if up: g.grown(c)
	else:
		if g.cur==g.view:
			g.play("build")
			g.notify("Everything has arrived. %s is open."%c.title,"f2c46d")
		else: opened.append([c.title,g.cur])
		g.gr.changed()
func settle_up(c,i):
	var up=c.up
	c.need={}
	c.all={}
	c.up=false
	for k in ["nd","na"]: c.q[k]={}
	c.q.nu=false
	if up:
		c.level+=1
		c.q.l=c.level
		c.maxhp*=1.12
		c.hp*=1.12
		c.q.hp=c.hp
		g.gr.gain("mara",5+2*c.level)
	stale[i]=1
	g.gr.stale=true
	if g.sd.has(Data.gal_of(i)): return
	(taller if up else opened).append([c.title,i])
# ---- news of building work somewhere else. an empire opens something every minute, so it's saved up and told together, in the journal and not across the screen
var opened=[]
var taller=[]
var told_t=0.0
func risen(c):
	if g.cur==g.view: g.notify("%s reached level %d."%[c.title,c.level],"f2c46d")
	else: taller.append([c.title,g.cur])
func clock(c):
	if g.stats_.get("clocks",0)<1: g.notify("The Timekeepers have hung their clock under your glass. Research +5%, and new bubbles cost 4% less.","c79bff")
	else: g.quiet("The Timekeepers have hung a clock in %s as well."%c.title,"c79bff")
	g.stats_.clocks=int(g.stats_.get("clocks",0))+1
func where_(L):
	# the places it happened in: two by name, and how many more
	var P=[]
	for q in L: if not q[1] in P: P.append(q[1])
	var N=P.map(func(i): return Data.AREAS[i].name)
	if N.size()==1: return N[0]
	if N.size()==2: return "%s and %s"%N
	return "%s, %s and %d other places"%[N[0],N[1],N.size()-2] if N.size()>3 else "%s, %s and %s"%N
func tell(dt):
	told_t-=dt
	if told_t>0.0 or opened.is_empty() and taller.is_empty(): return
	told_t=150.0
	if opened.size()==1: g.say("%s has opened, in %s. Everything it needed has arrived."%[opened[0][0],Data.AREAS[opened[0][1]].name],"f2c46d")
	elif opened.size()>1: g.say("%d new bubbles have opened, in %s."%[opened.size(),where_(opened)],"f2c46d")
	if taller.size()==1: g.say("%s, in %s, has grown a level."%[taller[0][0],Data.AREAS[taller[0][1]].name],"f2c46d")
	elif taller.size()>1: g.say("%d bubbles have grown a level, in %s."%[taller.size(),where_(taller)],"f2c46d")
	opened=[]
	taller=[]
func sites():
	# every place's building sites take what has come in
	for i in g.wd.all():
		if i==0: continue
		var L=(g.cities if i==g.cur else g.wd.W[i].cities) if g.wd.W.has(i) else g.wd.Z[i].c
		var need={}
		for c in L:
			if c.owner_id!=0 or c.need.is_empty(): continue
			if deliver(c,i) and c is Mem:
				# asleep: it's written down, and the lamps are lit when somebody next looks
				settle_up(c,i)
				continue
			if c.need.is_empty():
				# the lamps are lit by hand, so somebody has to be awake for it
				var o=g.cur
				var id=c.id
				g.wd.enter(i)
				g.hushed=g.sd.has(Data.gal_of(i))
				for x in g.cities: if x.id==id: x.need={}; finish(x)
				g.hushed=false
				g.wd.enter(o)
				break
			for k in c.need: need[k]=need.get(k,0.0)+c.need[k]
		g.areas[i].nd=need
# ---- the crossings
func barred(a,b):
	for k in cx: if Data.gkey(a,b)==Data.gkey(cx[k].from,cx[k].to): return true
	return false
func begin(k,from,to):
	if cx.has(str(k)): return
	var all={}
	var C=CROSSX[k] if Data.wide and k<2 else (CROSSW if Data.war else CROSS)[k]
	for q in C:
		var n=maxi(20,int(C[q]*g.pace*(1.0 if Data.big or k==0 else .12)))      # the small map from before 8.5 has a fifth of the places
		if q=="nat":
			var nv=Data.NATIVE.get(Data.GAL[k].theme,"")
			if nv!="": all[nv]=n
		else: all[q]=n
	var nd={}
	for q in all: nd[q]=float(all[q])
	cx[str(k)]={from=from,to=to,all=all,need=nd,on=true}
	g.hud.big("The way is clear")
	g.notify("Nobody has been to %s in living memory. An expedition that size needs provisions: they're listed under Empire, and ships load them at home as you make them."%Data.GAL[k+1].name,"c9b8ff")
func ready(k):
	# how far along, from none to all of it, each good counting the same
	var q=cx[str(k)]
	var s=0.0
	for x in q.all: s+=1.0-q.need.get(x,0.0)/maxf(1.0,q.all[x])
	return s/maxf(1.0,q.all.size())
func waiting(k):
	# home is nearly out of it, or an expedition wants it
	if g.res.get(k,0.0)<room.get(k,400.0)*.05: return true
	for q in cx.values(): if q.need.has(k): return true
	return false
func shelf(k):
	# what big jobs at home always leave: a little, and over what no ship may touch, enough for every building site that's waiting for some.
	# without that an expedition takes the stock below the ships' own limit, and nothing leaves home for anybody until it has sailed
	var n=0.0
	for a in g.areas: n+=float(a.get("nd",{}).get(k,0.0))
	return maxf(minf(80.0,room.get(k,400.0)*.1),g.fr.reserve(k)*1.1+minf(n,room.get(k,400.0)*.1))
const DEAR=1.6      # outfitters pay over the odds, and so do you
func purse(): return 1500.0*g.pace+g.hg.upkeep()*120.0      # what they always leave you with
func outfit(q,dt):
	# they buy what home is short of, from whoever has it, and bring it straight aboard. a little of everything at a time, and the price goes up as they ask for more
	q.bill=0.0
	var most=g.eco.haul()*4.0*dt
	for x in q.need.keys():
		var n=minf(q.need[x],most*clampf(3.0/Data.PRICE.get(x,3.0),.15,1.5))
		var p=g.eco.quote(x,true)*DEAR*n
		if g.res.cr-p<purse(): continue
		g.res.cr-=p
		q.need[x]-=n
		q.bill+=p/maxf(.001,dt)
		q.paid=float(q.get("paid",0.0))+p
		g.eco.push(x,n*.25)
		if q.need[x]<=.01: aboard(q,x)
func aboard(q,x):
	q.need.erase(x)
	g.quiet("The expedition has all the %s it needs."%Data.RNAME[x].to_lower(),"8fd07a")
func load_up(dt):
	for k in cx.keys():
		var q=cx[k]
		if not q.on: continue
		if q.get("buy",false): outfit(q,dt)
		for x in q.need.keys():
			# they never strip the shelves bare
			var n=minf(q.need[x],minf(q.all[x]/200.0*dt,maxf(0.0,g.res.get(x,0.0)-shelf(x))))
			if n<=0.0: continue
			g.res[x]-=n
			q.need[x]-=n
			if q.need[x]<=.01: aboard(q,x)
		if q.need.is_empty():
			cx.erase(k)
			g.wd.open_area(q.to)
			g.hud.unveil(q.to)
			g.gal_won(int(k))
			g.play("victory")
			g.hud.refresh()
			g.save(true)
			return
# ---- twice a second
func tick(dt):
	ct-=dt
	load_up(dt)
	if ct>0.0: return
	ct=2.0
	if stale.size()>0:
		var i=stale.keys()[0]
		stale.erase(i)
		if g.wd.Z.has(i): g.wd.dream(i,.5)
	measure()
	sites()
	gt_-=2.0
	if guilds and gt_<=0.0:
		gt_=24.0
		if g.beating: g.todo.append_array(guild_work())
		else: arrange()
	kt-=2.0
	if kt<=0.0:
		kt=12.0
		hire_haulers()
	for k in Data.K:
		var f=g.res.get(k,0.0)>=room.get(k,1e9)*.94
		if f and not full_said.has(k):
			full_said[k]=1
			g.quiet("There's hardly room at home for more %s. What's over goes cheaply to whoever calls by. Use it, make something finer of it, or grow your Home Cities."%Data.RNAME[k].to_lower(),"ffb08a")
		elif not f and g.res.get(k,0.0)<room.get(k,1e9)*.8: full_said.erase(k)
func hire_haulers():
	if keep<=0 or g.tr.mine_().size()+g.tr.far.size()+coming()>=keep: return
	if not g.can(Data.SHIP.freighter.cost) or g.res.cr<Data.SHIP.freighter.cost.cr*2.0: return
	var o=g.cur
	g.wd.enter(0)
	if g.mine().any(func(c): return c.kind=="shipyard" and c.hp>0 and c.queue.is_empty()): g.order_ship("freighter")
	g.wd.enter(o)
func coming():
	var n=0
	for c in g.wd.bubbles(): for q in c.queue: n+=int(Data.FREIGHT.has(q.c))
	return n
# ---- what the Next card says about all this
func glass_word():
	if g.cur==0 and g.res.get("glass",0.0)<24.0 and g.rate.get("glass",0.0)<.25 and g.total_bubbles()<60: return ["You're nearly out of glass","Every new bubble is made of it. Buy some at the Market, or put a second Foundry on the Glassworks.","market",""]
	return []
func word():
	for k in cx:
		var q=cx[k]
		var rich=q.on and not q.get("buy",false) and g.res.cr>purse()*5.0
		var miss=q.need.keys().filter(func(x): return g.res.get(x,0.0)<minf(q.need[x],60.0) and g.rate.get(x,0.0)<.05)
		if miss.size()>0:
			return ["Provision the expedition","It needs %d more %s, and there's hardly any coming in. %s, or %s"%[q.need[miss[0]],Data.RNAME[miss[0]].to_lower(),how(miss[0]),"have the outfitters buy it. Open Empire and send for them." if rich else "buy some."],"paths",""]
	for c in g.mine():
		if c.level<g.level_max() and c.level>=3 and not content(c):
			var w=wants(c)[mini(wants(c).size()-1,int(c.comf+.4))]
			if g.res.get(w[0],0.0)<5.0:
				return ["People want %s"%Data.RNAME[w[0]].to_lower(),"%s has grown enough to want %s, and won't grow further without. %s, or buy some."%[c.title,w[2],how(w[0])],"city_"+str(c.id),""]
	for k in cx:
		var rich=not cx[k].get("buy",false) and cx[k].on and g.res.cr>purse()*5.0
		return ["Provision the expedition","%d%% aboard, bound for %s. "%[int(100*ready(k)),Data.GAL[int(k)+1].name]+("You can afford to have what's missing bought. Open Empire and send for the outfitters." if rich else "It loads at home as you make things."),"paths",""]
	return []
