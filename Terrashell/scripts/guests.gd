class_name Guests
extends RefCounted
# what comes after the monster of a middle galaxy is beaten: whoever it left behind, and nowhere for them to go.
# you find them four homes, in as many galaxies as you've reached. each home is a place of yours. it wants goods out of your stores, a little at a time,
# and keeping safe from whoever is after them. every one makes its place better and draws the galaxies a little closer together, and when the last has settled they'd like to do something for you.
# the story sits in Plots.Q like the others: th "guests", of the enemy it follows, n homes made, homes [{i, kd}], and while one is being made home {i, kd, hunted, rob}, need and all
const HOMES=4
const WORK={hands={n="Work",d="Everything this place makes, it makes 20% more of",ic="tools"},eyes={n="Keep watch",d="Raiders come here half as often",ic="eye"},heads={n="Teach",d="Research +2% everywhere",ic="research"}}
const G={
	swarm={n="The Long Table",ic="food",who="the broods",good=["food","cloth","brandy"],hunt="The Exterminators",
		start="She's gone, and there are nine broods in the lanes with nobody to tell them what to do. One of them has knocked. It used the knocker. It would like to know if there's anywhere to sit.",
		pick="The broods have been round to look, and there are three places they like. They've wiped their feet, all of them, which took some time.",
		hunted="The Exterminators are on their way to %s. They were paid in advance, before the winter, and they're the kind that finish a job.",
		robbed="The Exterminators have been through %s with a hose. Half of what had come is spoiled. The brood is under the floor, and says it's used to it.",
		safe="The Exterminators have given up on %s. One of them has asked if there's a position.",
		home=["They've settled in %s. They were up before anybody, and the terraces have never been so straight.","The brood in %s has learned to queue. It's very proud of it.","There's a brood in %s now, and the children have given every one of them a name.","%s has a brood of its own. It has asked for a calendar, so as not to miss the harvest festival."],
		last="Every brood has a roof. They've had a meeting about you, which was mostly humming, and they'd like to do something in return.",
		a=["Keep the table","They'll cook for everybody, once a year, in the lanes."],b=["Let them pull","They've had a look at your freighters, and they think they could do better."]},
	undead={n="The Names",ic="clock",who="the late ones",good=["metal","glass","cloth"],hunt="The Grave Robbers",
		start="Some of them weren't in the line. They've turned up since, one at a time, holding their hats. They've remembered who they were, and they'd like to go home, if it's still there. They've made a list.",
		pick="The late ones have found three places with something familiar about them. In one it's only a doorstep, but they're sure about the doorstep.",
		hunted="The Grave Robbers are on their way to %s. They say it can't be robbery if the owner's still wearing it.",
		robbed="The Grave Robbers have been through %s, and taken half of what had come, and somebody's hat. He says he'd rather have the hat.",
		safe="The Grave Robbers have run from %s, faster than they came. Somebody had only asked them in.",
		home=["The house in %s has its lamps lit. Somebody next door took round a pie, and got the dish back washed.","They've moved into %s. They keep odd hours, but they've mended everybody's clocks.","%s has a new street, very quiet, with very good gardens.","An old woman in %s found her own grandmother on the doorstep, looking about thirty. They've had a great deal to say."],
		last="That's everybody on the list. They've asked, very politely, whether there's anything they could do for you, as they seem to have the time.",
		a=["Leave them be","They've earned a quiet life, or whatever it is."],b=["Ask them to sit up","They don't sleep, and somebody ought to keep an eye on things."]},
	machines={n="Something to Count",ic="cogs",who="the engines",good=["circuits","energy","instr"],hunt="The Recount",
		start="The engines have stopped. They're standing about in the lanes with their lamps on and nothing to add up. One has started on your windows again, but its heart isn't in it. It says they'd be grateful for some work.",
		pick="The engines have drawn up a list of everywhere, in order, with reasons. The first three are underlined.",
		hunted="The Recount is on its way to %s. It's what's left of the ones who don't accept the total.",
		robbed="The Recount has been through %s and taken half of what had come, for checking. The engine has written it all down, and would like it back in the same order.",
		safe="The Recount has been shown its own working at %s. It went very quiet, and then it went away.",
		home=["The engine in %s has found the town hall's missing year. It was behind a radiator.","There's an engine keeping the school register in %s. Nobody has dared be late.","The engine in %s counts the stars every night, to be sure. So far there are the right number.","%s has an engine at the end of the pier, counting the boats in. It gets upset about fog."],
		last="All of them are in work. They've added up what they owe you, twice, and got the same answer, and they'd like to settle it.",
		a=["Let them keep the books","All of them, in ink, with a margin."],b=["Let them see the yards","They've been looking at the way you build things, and wincing."]},
	shard={n="The Other Ones",ic="glass",who="the other crews",good=["glass","crystal","instr"],hunt="The Collectors",
		start="Not all of them went out. There's a crew in the lane with your crew's faces, in a ship with your ship's dents, and they've been talking it over. They don't want to be anybody else. They'd just like to be somewhere else.",
		pick="The other crews have found three places where nobody knows them, or where nobody has met both.",
		hunted="The Collectors are on their way to %s. They've heard there are two of some people, and they only want the one.",
		robbed="The Collectors have been through %s, and left with half of what had come and a very good likeness of the cook.",
		safe="The Collectors have gone from %s with nothing. They were shown two of everything until they lost count.",
		home=["They've taken the top floor in %s, and grown beards so as to be told apart. So have the others.","The baker in %s has met the other baker. They've gone into business.","%s has two captains with the same name. They play chess by post, from opposite ends of the street.","The crew that settled in %s have sent yours a photograph. It's very like."],
		last="They're all somewhere, and all of them somebody. They remember everything your crews do, up to a certain Thursday, and they'd like to be useful.",
		a=["Send them to the laboratories","Two of the same person ought to settle a good many arguments."],b=["Take them on","Every ship could do with somebody aboard who's done it all before."]},
	abyss={n="Forty-One Convoys",ic="fleet",who="the lost crews",good=["food","parts","cloth"],hunt="The Insurers",
		start="They've opened the last of the forty-one convoys, and there were people in it. They think it's a Tuesday, two hundred years ago. They have parcels to deliver. Somebody is going to have to tell them.",
		pick="The lost crews have looked at a chart, and turned it round, and looked again. There are three places where the coast is still the right shape.",
		hunted="The Insurers are on their way to %s. They paid out on every one of these ships, long since, and they'd like them back.",
		robbed="The Insurers have been through %s with a clipboard, and taken half of what had come against the premium.",
		safe="The Insurers have left %s. Somebody read them the small print, out loud, from a height.",
		home=["The crew of the nineteenth convoy have moved into %s. One of them asked who won. Nobody knew what to say, so they said you did.","They've delivered a parcel in %s, two hundred years late. It was socks. Somebody cried.","The lighthouse they found inside is standing in %s now, with the keeper still in it. He says it's nice to see a ship that isn't inside anything.","%s has taken in a whole crew, and the cat. The cat has chosen the mayor's chair."],
		last="That's all of them ashore. They've been talking to your pilots about the lanes, and they've gone rather quiet, and asked for a pencil.",
		a=["Deliver the parcels","There are eleven thousand of them, and they've promised."],b=["Let them draw it","They know roads that nobody has used since before there were maps."]}}
const HOW="Find them homes, one at a time, in as many galaxies as you can. Each wants a place of yours and a good deal of %s out of your stores, a little at a time, and somebody to keep %s off until it's done. Every home makes its place better, and your supply lines carry a little more for each galaxy that has one."
const END={
	guests_swarm_a=["The Long Table","There's a supper in the lanes once a year now, with a chair for every brood and one left over, for her. Nobody says who it's for. They all pass it the salt.",{r_food=.10,mood=3}],
	guests_swarm_b=["In harness","A freighter with a brood in the traces gets there before the letter saying it has left. They won't take money. They'd like a bell.",{haul=.12,speed=.04}],
	guests_undead_a=["The Names","They've pinned the list up in the hall, with a line through every name and a cup of tea beside each one. Nobody has told them about the tea.",{mood=4,calm=.06}],
	guests_undead_b=["The night watch","Nothing has got past them yet. They wave to it, and it goes away.",{calm=.10,dmg=.03}],
	guests_machines_a=["In good order","Every one of them has a ledger, a stool and a window. They send each other the totals on Sundays, for company. Nothing has been lost since, except once, and it was found.",{books=-.08,out=.03}],
	guests_machines_b=["Two benches and a kettle","That's all they moved. Every ship comes out sooner, and nobody can say why. The kettle seems to be important.",{yard=.12,r_circuits=.05}],
	guests_shard_a=["Both of you","There are two of some people now, and everybody has got used to it. Your laboratories say it's impossible, and have asked both of them to come in.",{r_rp=.08,xp=.05}],
	guests_shard_b=["Relief crews","There's somebody aboard every ship who has done this before, in a manner of speaking, and a hand to spare at four in the morning.",{repair=.12,shield=.04}],
	guests_abyss_a=["Delivered","Every parcel has been handed to somebody. There was one with no name on it. They gave it to you. It's a lamp.",{haul=.08,mood=3}],
	guests_abyss_b=["The old roads","It's all there, on the back of a timetable: every lane there used to be, before people forgot. Half of them are still open.",{speed=.05,sensor=.12}]}
var g
var p
func goods(q):
	return G[q.of].good
func how(q):
	var L=goods(q).map(func(x): return Data.RNAME[x].to_lower())
	return HOW%["%s, %s and %s"%L,G[q.of].hunt]
func homes():
	# every home there is, whichever story it belongs to: [place, what they do, whose]
	var o=[]
	for k in p.Q:
		if p.Q[k].th=="guests":
			for h in p.Q[k].homes:
				o.append([int(h.i),h.kd,p.Q[k].of])
	return o
func at(i):
	for h in homes():
		if h[0]==i:
			return h
	return null
func gifts():
	var L=homes()
	if L.is_empty():
		return {}
	var gals={}
	for h in L:
		gals[Data.gal_of(h[0])]=1
	var o={haul=.02*gals.size()}
	var n=L.filter(func(h): return h[1]=="heads").size()
	if n>0:
		o.r_rp=.02*n
	return o
# ---- how it goes
func start(k,th):
	# once the monster's gone, and people have had time to sweep up
	p.Q[k]={th="guests",of=th,a=0,n=0,t=240.0*lerpf(1.0,g.pace,.5),homes=[],need={},all={}}
func begin(k,q):
	q.a=1
	q.t=20.0
	g.hud.big(G[q.of].n)
	g.notify(G[q.of].start,"ffb08a")
	g.notify(how(q),"f2c46d")
	g.play("research")
	g.save()
func tick(k,q):
	if q.a!=1:
		return
	if q.has("home"):
		return build(k,q)
	if q.n>=HOMES:
		q.a=2
		g.notify(G[q.of].last,"f2c46d")
		return g.play("victory")
	if q.t>0.0:
		return
	if not q.has("pick"):
		q.pick=three(q)
		if q.pick.is_empty():
			q.erase("pick")
			q.t=60.0
			return
		q.wait=720.0
		g.notify(G[q.of].pick+" The choice is under Empire.","f2c46d")
		return g.play("good")
	q.wait-=1.0
	q.pick=q.pick.filter(func(i): return fit(i))
	if q.pick.is_empty():
		q.erase("pick")
	elif q.wait<=0.0:
		choose(k,q.pick[0],"hands")
func fit(i):
	return i<g.areas.size() and g.areas[i].won and int(g.areas[i].get("foe",0))==0 and at(i)==null and not p.V.any(func(h): return int(h.to)==i)
func three(q):
	# three places, in whichever galaxy has had the fewest of them so far
	var n={}
	for k in g.gals_reached():
		n[k]=q.homes.filter(func(h): return Data.gal_of(int(h.i))==k).size()
	var K=n.keys()
	K.shuffle()
	K.sort_custom(func(a,b): return n[a]<n[b])
	for k in K:
		var L=p.held(k).filter(func(i): return fit(i))
		if L.is_empty():
			continue
		L.shuffle()
		return L.slice(0,3)
	return []
func choose(k,i,kd):
	var q=p.Q[k]
	if q.a!=1 or q.has("home") or not fit(i):
		return
	q.erase("pick")
	q.home={i=i,kd=kd,hunted=false,rob=0}
	q.all={}
	q.need={}
	# about ten minutes' loading, and a good part of what home has room for
	for x in goods(q):
		var n=float(int(snappedf(minf(g.ind.room.get(x,400.0)*.30,(420.0+60.0*g.fn.ground())*p.pay_k(k)/Data.PRICE[x]*3.0),5)))
		q.all[x]=maxf(40.0,n)
		q.need[x]=q.all[x]
	p.was_=""
	g.play("build")
	g.notify("%s are moving into %s. It wants %s, and it loads from home as you make things."%[g.hud.up1(G[q.of].who),Data.AREAS[i].name," and ".join(q.all.keys().map(func(x): return "%s %s"%[g.hud.nice(int(q.all[x])),Data.RNAME[x].to_lower()]))],"f2c46d")
	g.save()
func build(k,q):
	var H=q.home
	if not g.areas[int(H.i)].won:
		# they've been driven out along with everybody else
		q.erase("home")
		q.need={}
		q.all={}
		q.t=90.0
		for h in p.mine_(k):
			p.clear_(h)
		return g.notify("%s got out of %s in time. They'd like to try somewhere else."%[g.hud.up1(G[q.of].who),Data.AREAS[int(H.i)].name],"ffb08a")
	var F=p.mine_(k,"hunt")
	if not F.any(func(h): return h.here):
		for x in q.need.keys():
			var n=minf(q.need[x],minf(q.all[x]/480.0,maxf(0.0,g.res.get(x,0.0)-g.ind.shelf(x))))
			if n<=0.0:
				continue
			g.res[x]-=n
			q.need[x]-=n
			if q.need[x]<=.01:
				q.need.erase(x)
	if not H.hunted and p.ready(q)>.4:
		H.hunted=true
		p.add(k,"hunt",G[q.of].hunt,int(H.i),p.weigh(int(H.i))*(.42+.08*q.n),240.0)
		g.notify(G[q.of].hunted%Data.AREAS[int(H.i)].name+" They'll be there in four minutes.","ff9a7a")
		g.play("alert")
	if q.need.is_empty() and F.is_empty():
		settled(k,q)
func settled(k,q):
	var H=q.home
	q.homes.append({i=int(H.i),kd=H.kd})
	q.erase("home")
	q.all={}
	q.n+=1
	q.t=200.0*lerpf(1.0,g.pace,.5)
	p.sums()
	p.was_=""
	g.hud.big("A home in %s"%Data.AREAS[int(H.i)].name)
	g.notify(G[q.of].home[(q.n-1)%4]%Data.AREAS[int(H.i)].name,"8fd07a")
	g.notify("%s. %d of %d."%[WORK[H.kd].d,q.n,HOMES],"8fc8e8")
	g.play("victory")
	g.gr.changed()
	g.save()
func at_hunt(h,i):
	# nobody met them
	var k=int(h.pl)
	var q=p.Q[k]
	p.V.erase(h)
	p.was_=""
	if not q.has("home"):
		return
	q.home.rob=int(q.home.rob)+1
	for x in q.all:
		q.need[x]=minf(q.all[x],q.need.get(x,0.0)+q.all[x]*.5)
	# twice is enough for anybody. after that they don't come back
	q.home.hunted=int(q.home.rob)>=2
	g.notify(G[q.of].robbed%Data.AREAS[i].name,"ff7a5c")
	g.play("alert")
func won_hunt(h,i,q):
	g.res.cr+=int(1500.0*p.pay_k(int(h.pl)))
	g.notify(G[q.of].safe%Data.AREAS[i].name,"8fd07a")
	g.save()
func finish(k,e):
	# what they do for you, for good
	var q=p.Q[k]
	if q.a!=2:
		return
	var id="guests_%s_%s"%[q.of,e]
	q.a=9
	p.fin["guests_"+q.of]=id
	p.was_=""
	var E=END[id]
	g.hud.big(E[0])
	g.notify(E[1],"f2c46d")
	g.notify("%s, for good."%g.hud.up1(g.gr.fx_text(E[2])),"f2c46d")
	g.play("victory")
	for x in g.pe.P:
		g.pe.warm(x,8.0)
	g.gr.changed()
	g.save()
# ---- what's said about it
func state(q):
	if q.a==2:
		return "They all have homes. They'd like to do something for you."
	if q.has("home"):
		return "Moving into %s: %d%%. %d of %d homes made."%[Data.AREAS[int(q.home.i)].name,int(100*p.ready(q)),q.n,HOMES]
	if q.has("pick"):
		return "Choosing where to live. %d of %d homes made. If you don't say, they'll pick one themselves in %s."%[q.n,HOMES,g.hud.mmss(q.wait)]
	return "%d of %d homes made."%[q.n,HOMES]
func word(k,q,show,free):
	for h in p.mine_(k,"hunt"):
		if free.call(h):
			return ["Stop %s"%h.nm,"%s They're after %s. Send a fleet."%[p.line(h),G[q.of].who],show,""]
	if q.a==2:
		return ["Decide what %s do next"%G[q.of].who,"They all have homes now, and they'd like to do something for you.",show,""]
	if q.has("pick"):
		return ["Find a home for %s"%G[q.of].who,"There are three places they like. Choose one, and what they'll do there.",show,""]
	if q.has("home"):
		for x in q.need:
			if g.res.get(x,0.0)<g.ind.shelf(x)+5.0 and g.rate.get(x,0.0)<.05:
				return ["%s need %s"%[g.hud.up1(G[q.of].who),Data.RNAME[x].to_lower()],"%s more for their home in %s, and there's hardly any coming in. %s, or buy some."%[g.hud.nice(int(q.need[x])),Data.AREAS[int(q.home.i)].name,g.ind.how(x)],show,""]
	return []

