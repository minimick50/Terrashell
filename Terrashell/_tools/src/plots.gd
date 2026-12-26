class_name Plots
extends RefCounted
# what the enemy in each galaxy but the last is up to, besides holding it. each has a way of its own of reaching into the places you already have,
# and an end you have to find. it begins once you hold a few places in the galaxy, while that galaxy is still the newest you've reached.
#   raiders  (galaxy one, on maps from 9.6 on) toll gates across your roads. fight them or pay them, read the ledgers, choose what to do with them, and the man himself comes
#   chair    what comes after the Toll King, while there are captains left to want his job: their convoys cross your roads, each offers you something against another, and they all meet to settle it
#   swarm    broods settle on your farms and spread to whoever is next door. burn enough of them out and their mother comes looking
#   undead   a procession walks through your places towards home, and everything stops while it passes. walk with it, or stop it
#   machines counting engines sit in your best places and take a share. drive them out, or cook the books, and the auditor comes
#   shard    copies of your strongest fleet turn up in your own space. break enough and there's glass to find what's casting them
#   abyss    something eats the convoys, one galaxy at a time. listen for it, then bait it
#   guests   what comes after any of those four: whoever it left behind, and homes for them all over (guests.gd)
# whoever comes to a place of yours is in V, and marches, lands and fights as the hosts of the Recall do (h.pl says whose they are)
const LATE=4            # places you hold before it begins
const T={
	raiders={n="The Toll King",ic="road",
		start="A man in a very good coat has put a barrier across the road in %s. He says it's one crate in three. He says it always has been.",
		how="A toll gate takes a third of what a place makes, and before long there's another next door. A fleet can shut one. Or you can pay him to go away, and he'll spend the money on guns. He won't open anywhere you keep a fleet. Either way he leaves his ledger behind. Five of those and you'll know who he works for."},
	chair={n="The Empty Chair",ic="star",
		start="Somebody has to be the Toll King, and there's only one chair. It's in %s, in a hut with the door off. Every captain who's left has written to you about it, on very good paper, and none of them has mentioned the others.",
		how="They're moving guns and glass about for the fight to come, and some of it comes through your places. Stop a convoy and you keep what's in it, and whoever sent it goes short. Or take his money and see nothing. Now and then one of them will offer to stand half his men down, if you'll take something off another. After four convoys they'll all sit down in one room to settle it."},
	swarm={n="The Migration",ic="warn",
		start="Something has come through the lanes in the night and settled in %s. It has eaten a terrace and a half. It doesn't seem angry. It seems hungry.",
		how="A nest halves what a place makes, and before long it sends a brood next door. A fleet can burn one out, or your people can smoke it out for a price, though smoke only moves some of them along."},
	undead={n="The Procession",ic="warn",
		start="A line of ships has come out of the dark, very slowly, with no lights on. They aren't answering. They aren't firing. They seem to be going to %s, and then on.",
		how="Everything stops in a place while they pass through it, and more of them join at every stop. They're heading for home. Leave a fleet where they're bound and it can walk with them, or stop them. You choose which."},
	machines={n="The Census",ic="warn",
		start="A counting engine has let itself into %s. It has counted the lamps, the spoons and the children, and it says the total is wrong. It's keeping a third of everything until that's sorted out.",
		how="Each place they're counting keeps a third of what it makes for them, and every garrison in their galaxy is 3% stronger for it. Drive the engine out with a fleet, or pay your laboratories to give it the wrong answers."},
	shard={n="The Refraction",ic="warn",
		start="A fleet has been seen near %s. It's yours. Your ships, your paint, your scratches. Yours is where you left it. This is another one.",
		how="They copy the strongest fleet you have in any one place, as it is when they look, and a little weaker. Meet a copy with more than it copied and it breaks. Keep your ships in smaller fleets and there's less to copy."},
	abyss={n="The Thing Below",ic="warn",
		start="A convoy has not come in from %s. Nor the one sent to look for it. There's no wreck, no signal and no fight. There's just less of the lane than there was.",
		how="It feeds on one galaxy's supply lines at a time, and next to nothing gets through while it does. Put a listening post in each galaxy. Once you've heard it four times you'll know what it wants."}}
const END={
	toll_kept=["The Keeper of the Roads","He starts on Monday. The roads have never been so well kept. The barriers go up for anybody with a lamp, and he still can't walk past one without giving it a pat.",{haul=.15,calm=.12,r_cr=.03}],
	toll_broken=["Firewood","The barriers burned for a week. The captains sent you a ham, with no card. Nobody has paid to cross a road in the Ember Reach since, and there are four songs about it, one of them clean.",{dmg=.05,hull=.03,mood=2}],
	chair_empty=["Nobody sits in it","They went out of the windows. The chair is in your front hall now, with a plant on it. What's left of the captains aren't speaking, and nobody in the Ember Reach has said the word 'king' since, not even at cards.",{dmg=.04,calm=.08,mood=2}],
	chair_yours=["Yours, in all but name","There was a speech. It was short, and you wrote it. A tenth comes every month in a box with a ribbon, with a note asking after your health in a way that suggests somebody is worried about their own.",{r_cr=.04,haul=.08,calm=.06}],
	chair_theirs=["Somebody sat in it","They argued until it got light, and then one of them simply sat down and the others found they were tired. Every garrison that's left in the Ember Reach is a tenth stronger. He has kept the coat. It doesn't fit.",{}],
	chair_none=["There's nobody left to want it","The hut in the road is empty, and the last of them says he never cared for it. The chair turned out to be somebody's kitchen chair. They'd like it back.",{mood=2,calm=.04}],
	swarm=["The Mother of All of It is dead","It turns out they weren't invading. They were being chased, by winter, and nobody had ever shown them a granary. The last of the broods have been given one. They're very good at weeding.",{r_food=.08,out=.03}],
	undead_kind=["The Long Grave","They've stopped. They went in one at a time, and the last of them turned round and did something with his hand that might have been a wave. Whatever your guns put down now stays down. It has somewhere to be.",{mood=4,calm=.12}],
	undead_hard=["The Procession is broken","That's the last of them. Nobody cheered. There's a great deal of good plate in it, and your gunners have asked not to be put on that watch again.",{dmg=.05,r_hull=.08}],
	machines=["The Auditor is overruled","It was found with its lamps out, still holding the pen. The last line in the ledger says: 'Remainder: one. Cannot be accounted for.' Your clerks have kept the ledger. It's a beautiful system, once you take out the menace.",{books=-.12,r_circuits=.08}],
	shard=["The Original","It was only ever one ship, very old, in a hall of mirrors, wondering why nobody came. The copies went out like lamps. Your laboratories have the mirrors. Two of them are already arguing with themselves.",{r_rp=.08,shield=.05}],
	abyss=["The Thing Below is dead","It took nine tugs to move it. Inside: forty-one convoys, a lighthouse, and a very surprised cat. The lanes have never run so well.",{haul=.25,sensor=.15}]}
const WALK=["Your crews fell in beside them with their lamps turned down. Nobody was asked to.","One of theirs dipped a flag that hasn't flown for six hundred years. Yours dipped back.","They went by for an hour. Somebody on the bridge knew the hymn.",
	"They've started leaving a gap in the line, about the size of one of your ships.","They showed your captain a chart. It has a place marked on it, and no name."]
const GATES=["The gate in %s is down. The ledger was under his chair: names, dates, and a column headed 'grateful'. That's %d.","The gate in %s is firewood. The clerk ran off and left his lunch. %d ledgers now.","They held the gate in %s a good deal longer than it was worth. %d ledgers. The same few names keep coming up.","%s is open again. That's %d ledgers, all in one hand. He dots his i's with little crowns."]
const PAID=["He counted it twice, tipped his hat, and left %s. He forgot his ledger. That's %d, and he has gone shopping for guns.","He'll be moving along from %s, then. He says you're his favourite. %d ledgers. More guns.","He has left %s, and left you a receipt with a ribbon on it. %d ledgers, and he can afford very good guns indeed."]
const GRAVE=[["metal","glass"],["cloth","brandy"],["instr","parts"]]
const GRAVEN=["cut out of the rock","lined and lit","finished, with room for more"]
const LENS=["crystal","glass","instr"]
var g
var Q={}               # galaxy -> how its story stands: {th, a act, n how far along, t until the next thing, ...}
var V=[]               # who is in your places, or on the way: hosts, with pl the galaxy and kd what sort
var hit={}             # place -> how much of its work still gets done
var fin={}             # theme -> how it ended
var nid=5000
var t=0.0
var was_=""
var nd={}
var gu=Guests.new()
func reset():
	Q={}
	V=[]
	hit={}
	fin={}
	nid=5000
	t=0.0
	was_=""
	for k in nd: for n in nd[k]: if is_instance_valid(n): n.queue_free()
	nd={}
func dump(): return {q=Q,f=fin,i=nid,v=V.map(func(h): var o=h.duplicate(); o.here=false; return o)}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	nid=int(d.i)
	fin=d.f
	for k in d.q:
		var q=d.q[k]
		for x in ["a","n","b","f","at"]: if q.has(x): q[x]=int(q[x])
		if q.has("posts"):
			var o={}
			for x in q.posts: o[int(x)]=float(q.posts[x])
			q.posts=o
		for y in ["low","up"]:
			if not q.has(y): continue
			var o={}
			for x in q[y]: o[int(x)]=int(q[y][x])
			q[y]=o
		for y in ["sent","asked","crown"]: if q.has(y): q[y]=int(q[y])
		if q.has("job"): for y in ["r","i"]: q.job[y]=int(q.job[y])
		if q.has("homes"): for h in q.homes: h.i=int(h.i)
		if q.has("home"): for y in ["i","rob"]: q.home[y]=int(q.home[y])
		if q.has("pick"): q.pick=q.pick.map(func(i): return int(i))
		Q[int(k)]=q
	for h in d.v:
		for x in ["id","k","at","to","took","pl"]: h[x]=int(h[x])
		for x in ["r","dst","left"]: if h.has(x): h[x]=int(h[x])
		V.append(h)
	sums()
func theme(k): return Data.GAL[k].theme
func on(k): return Q.has(k) and Q[k].a>0 and Q[k].a<9
func over(th): return fin.has(th)
func mine_(k,kd=""): return V.filter(func(h): return h.pl==k and (kd=="" or h.kd==kd))
func gifts():
	var o={}
	for th in fin:
		var fx=(END[fin[th]] if END.has(fin[th]) else Guests.END[fin[th]])[2]
		for x in fx: o[x]=o.get(x,0.0)+fx[x]
	gu.p=self
	var h_=gu.gifts()
	for x in h_: o[x]=o.get(x,0.0)+h_[x]
	return o
func pay_k(k): return Data.PAY[Data.GAL[k].t]*Data.COST[Data.GAL[k].t]**.5
# ---- what it does to you
func out(i): return hit.get(i,1.0)
static func looks(th): return "raiders" if th in ["chair","guests"] else th      # whose paint and colours a story's people wear
func kept(r):
	# a captain who has stopped sending anybody anywhere: you hold his debt, or you put him where he is
	if not Q.has(0) or r<0: return false
	return Q[0].th=="raiders" and on(0) and int(Q[0].get("who",-1))==r or Q[0].th=="chair" and int(Q[0].get("crown",-1))==r
func grip(k,r=-1):
	if Q.has(k) and Q[k].th=="chair" and Q[k].a>0:
		# every convoy he lost, and every one he got through, and how it came out in the end
		var q=Q[k]
		var m=clampf(1.0-.07*int(q.low.get(r,0))+.04*int(q.up.get(r,0)),.7,1.2)*float(q.get("lift",1.0))
		return m*(.7 if r>=0 and int(q.get("crown",-1))==r else 1.0)
	if on(k) and Q[k].th=="raiders":
		# a captain who owes you nothing any more, or all of them, once they've heard what the others pay
		return (.72 if int(Q[k].get("who",-1))==r and r>=0 else 1.0)*(.88 if int(Q[k].get("read",0))>0 else 1.0)
	# how much stronger the machines are for what they've taken off you, and weaker for what they've been told
	if not on(k) or Q[k].th!="machines": return 1.0
	return maxf(.7,1.0+.03*mine_(k,"count").size()-.04*int(Q[k].get("f",0)))
func lanes(k):
	# how much gets through on a galaxy's supply lines
	for x in Q: if Q[x].th=="abyss" and Q[x].a==1 and Q[x].at==k: return .3
	return 1.0
func sums():
	hit={}
	for h in V:
		if not sat(h): continue
		hit[h.to]=minf(hit.get(h.to,1.0),{toll=.66,nest=.5,count=.66,mirror=.6,walk=.0}.get(h.kd,1.0))
	gu.p=self
	for h in gu.homes(): if h[1]=="hands": hit[h[0]]=hit.get(h[0],1.0)*1.2
func sat(h): return h.kd in ["toll","nest","count","mirror","walk","moot"] and h.took>0      # it has got there, and stopped
# ---- how it goes
func tick(dt):
	gu.g=g
	gu.p=self
	if not Data.war or g.won: return
	t+=dt
	while t>=1.0:
		t-=1.0
		second()
func second():
	for k in [0,1,2,3] if Data.wide else [1,2,3]:
		if not Q.has(k):
			# not for a galaxy you left behind long ago
			if g.gal_known(k) and T.has(theme(k)) and held(k).size()>=(LATE if k>0 else 6) and (g.gals_reached()<=k+1 or g.gals_reached()==k+2 and held(k+1).size()<LATE): Q[k]={th=theme(k),a=0,n=0,t=420.0*lerpf(1.0,g.pace,.5)}
			continue
		var q=Q[k]
		if q.a==9:
			# he's gone, and there are still people who'd like to be him
			if k==0 and q.th=="raiders" and not fin.has("chair") and captains(0).size()>0: Q[0]={th="chair",a=0,n=0,b=0,sent=0,asked=0,low={},up={},t=300.0*lerpf(1.0,g.pace,.5)}
			# and whoever the monster of a middle galaxy left behind it has nowhere to go
			elif Guests.G.has(q.th) and fin.has(q.th) and not fin.has("guests_"+q.th) and held(k).size()>0: gu.start(k,q.th)
			continue
		q.t-=1.0
		if q.a==0:
			if q.t<=0.0: begin(k)
			continue
		call("do_"+q.th,k,q)
	for h in V.duplicate(): if V.has(h): visit(h)
	if int(g.T)%2==0: see()
func held(k): return Data.GAL[k].areas.filter(func(i): return i<g.areas.size() and g.fn.wild(i) and g.areas[i].won and g.pe.theirs(i)<=0)
func free_(L): return L.filter(func(i): return not V.any(func(h): return h.to==i) and int(g.areas[i].get("foe",0))==0)
func weigh(i): return g.fn.force(i)/maxf(.2,g.wr.mult(i))
func rim(k):
	var L=free_(held(k))
	if L.is_empty(): return -1
	L.sort_custom(func(a,b): return int(Data.AREAS[a].get("dep",1))>int(Data.AREAS[b].get("dep",1)))
	return L[randi()%mini(3,L.size())]
func add(k,kd,nm,to,v,tm,at=-1):
	nid+=1
	V.append({id=nid,nm=nm,v=v,k=Data.gal_of(to),at=at,to=to,t=tm,here=false,took=0,pl=k,kd=kd})
	was_=""
	return V[-1]
func begin(k):
	var q=Q[k]
	if q.th=="guests": return gu.begin(k,q)
	var i=rim(k)
	if i<0:
		q.t=60.0
		return
	q.a=1
	var x=T[q.th]
	match q.th:
		"raiders":
			q.f=0
			q.b=0
			sit(add(k,"toll","a toll gate",i,weigh(i)*.18,600.0))
			q.t=780.0
		"chair": q.t=90.0
		"swarm": sit(add(k,"nest","a nest",i,weigh(i)*.15,600.0)); q.t=420.0
		"undead":
			q.kind=true
			q.b=0
			add(k,"walk","The Procession",i,weigh(i)*.45,240.0)
		"machines": q.f=0; sit(add(k,"count","a counting engine",i,weigh(i)*.18,1e9)); q.t=300.0
		"shard": sit(add(k,"mirror","a reflection",i,copy(i),540.0)); q.t=480.0
		"abyss": q.at=k; q.posts={}; q.t=600.0
	sums()
	g.hud.big(x.n)
	g.notify(x.start%Data.AREAS[i].name,"ffb08a")
	g.notify(x.how,"f2c46d")
	g.play("alert")
	g.save()
func sit(h):
	h.took=1
	sums()
func done(k,how):
	var q=Q[k]
	q.a=9
	fin[q.th]=how
	for h in V.duplicate(): if h.pl==k: clear_(h)
	sums()
	var e=END[how]
	var cr=int(snappedf(9000.0*pay_k(k),100)) if e[2].size()>0 else 0
	g.res.cr+=cr
	g.hud.big(e[0])
	g.notify(e[1],"f2c46d")
	if cr>0: g.notify("%s, for good. And %s credits."%[g.hud.up1(g.gr.fx_text(e[2])),g.hud.nice(cr)],"f2c46d")
	g.play("victory" if cr>0 else "alert")
	g.gr.gain("voss",80)
	for p in g.pe.P: g.pe.warm(p,6.0)
	g.gr.changed()
	g.save()
func clear_(h):
	for s in g.hs.crew(h,int(h.to)):
		s.remove_meta("host")
		s.order="flee"
		s.local=false
		s.fl=g.T+30.0
	V.erase(h)
	was_=""
# ---- somebody in a place of yours, or on the way to it
func visit(h):
	var i=int(h.to)
	if h.here: return fight(h,i)
	if not g.areas[i].won:
		if h.kd in ["toll","nest","count","mirror"]: V.erase(h); return sums()
		h.to=onward(h)
		h.t=maxf(h.t,120.0)
		return
	var near=g.wd.W.has(i) and g.wr.there(i)
	h.t-=1.0
	# whoever is waiting for them meets them as they come in, before they've done anything or gone on
	if near and (h.took>0 or h.t<=0.0) and not (h.kd=="walk" and Q[h.pl].kind):
		h.here=true
		h.ft=600.0
		g.hs.land(h,i)
		return
	if h.t<=0.0: call("at_"+h.kd,h,i,near)
func fight(h,i):
	var L=g.hs.crew(h,i)
	var v=0.0
	for s in L: v+=s.hp+s.sh
	h.v=v
	h.ft-=1.0
	if L.is_empty() or v<weigh(i)*.02:
		clear_(h)
		return beaten(h,i)
	var hub=g.wd.hub(i)
	for s in L:
		if s.order in ["idle","flee"]:
			s.order="raid"
			s.guard=hub
			s.goal=hub.position if hub!=null else Vector3.ZERO
			s.fl=g.T+400.0
	if hub==null or hub.dead or h.ft<=0.0 or not g.wr.there(i):
		# you've gone, or it has gone on too long: they settle down again where they were
		for s in L:
			g.gone(s)
			s.queue_free()
		h.here=false
		h.t=maxf(h.t,60.0) if h.t<1e8 else h.t
		if hub!=null and hub.dead: g.notify("%s couldn't hold. %s is still there."%[Data.AREAS[i].name,g.hud.up1(h.nm)],"ff7a5c")
func beaten(h,i):
	# broken by your ships, however it was done
	V.erase(h)
	sums()
	g.play("good")
	g.res.cr+=int(700.0*pay_k(h.pl))
	call("won_"+h.kd,h,i,Q[h.pl])
func home_way(h):
	# the next step on the road home
	var r=g.wd.route(int(h.to),0)
	return int(r[0]) if r!=null and r.size()>0 else 0
func onward(h):
	var L=free_(held(h.pl))
	return L.pick_random() if L.size()>0 else 0
func dress(s,h):
	var th=Data.THEMES[looks(Q[h.pl].th)]
	s.title="%s %s"%[{raiders="Toll",chair="Escort",swarm="Brood",undead="Silent",machines="Counting",shard="Mirrored",abyss="Drowned",guests="Hired"}[Q[h.pl].th],Data.SHIP[s.cls].name.to_lower()]
	if h.kd=="mirror": s.set_meta("trim","b48cff"); s.repaint("d8d2ee")
	elif th.paint!="": s.repaint(th.paint)
	if h.kd in ["mother","audit","beast","king"] and not h.has("lead"):
		h.lead=1
		s.title=h.nm
		s.scale*=2.2 if h.kd=="beast" else 1.7
# ---- the raiders
func do_raiders(k,q):
	match int(q.a):
		1:
			if q.n>=5: return ledgers(k,q)
			if q.t>0.0: return
			q.t=780.0*lerpf(1.0,g.pace,.5)
			if mine_(k,"toll").size()>=3: return
			var F=free_(held(k)).filter(unwatched)
			if F.is_empty(): return
			F.sort_custom(func(a,b): return worth(a)>worth(b))
			var i=F[randi()%mini(3,F.size())]
			sit(add(k,"toll","a toll gate",i,gate_v(i,q),600.0))
			g.notify("There's a barrier across the road in %s now. It's one crate in three."%Data.AREAS[i].name,"ffb08a")
		2: if q.t<=0.0: king(k,q,1.12)
		4: if q.t<=0.0: done(k,"toll_broken")
func unwatched(i): return not (g.wd.W.has(i) and g.wr.there(i))      # nobody opens a toll gate under the guns of a fleet
func gate_v(i,q): return weigh(i)*(.18+.03*int(q.get("f",0)))
func at_toll(h,i,_near):
	# business is good: another opens next door
	h.t=690.0*lerpf(1.0,g.pace,.5)
	h.v=minf(h.v*1.08,weigh(i)*.45)
	if mine_(h.pl,"toll").size()>=6: return
	var N=free_(Data.lanes(i).filter(func(o): return o!=0 and o<g.areas.size() and g.areas[o].won and g.fn.wild(o))).filter(unwatched)
	if N.is_empty(): return
	var j=N.pick_random()
	sit(add(h.pl,"toll","a toll gate",j,gate_v(j,Q[h.pl]),690.0))
	g.notify("Business is good in %s, so there's a second barrier in %s."%[Data.AREAS[i].name,Data.AREAS[j].name],"ff9a7a")
func won_toll(_h,i,q):
	q.n+=1
	q.b+=1
	g.notify(GATES[mini(q.b-1,3)]%[Data.AREAS[i].name,q.n],"8fd07a")
func pay_cost(h): return {cr=int(snappedf(550.0*pay_k(h.pl)*(1.0+.7*int(Q[h.pl].get("f",0)))*(1.0+.03*g.fn.ground())*g.pace,10))}
func pay_off(h):
	if not V.has(h) or h.here or not g.can(pay_cost(h)): return
	g.pay(pay_cost(h))
	var q=Q[h.pl]
	V.erase(h)
	sums()
	was_=""
	q.n+=1
	q.f+=1
	g.play("good")
	g.notify(PAID[mini(q.f-1,2)]%[Data.AREAS[int(h.to)].name,q.n],"f2c46d")
func captains(k): return range(Data.REG.size()).filter(func(r): return Data.REG[r].k==k and not g.wr.broken(r))
func claimants(k):
	# everybody who thinks the chair ought to be theirs: the captains who are left, and enough of those you've beaten to make an argument of it
	var C=captains(k)
	for x in range(Data.REG.size()): if C.size()<3 and Data.REG[x].k==k and not x in C: C.append(x)
	return C
func ledgers(k,q):
	q.a=2
	q.t=900.0*lerpf(1.0,g.pace,.5)
	for h in mine_(k): clear_(h)
	sums()
	was_=""
	if captains(k).is_empty(): return king(k,q,.9)
	g.hud.big("Five ledgers")
	g.notify("Laid side by side they make one book. The captains don't work for the Toll King. They owe him. Every one of them pays him for the road his own supplies come in on, and every one of them thinks he's the only one.","f2c46d")
	g.notify("You can buy one captain's debt, and he'll remember it. Or read the ledgers out on every frequency, and let them all hear. The choice is under Empire. He'll come for them himself in a quarter of an hour.","f2c46d")
	g.play("research")
	g.save()
func debt_cost(k): return {cr=int(snappedf(2600.0*pay_k(k)*(1.0+.05*g.fn.ground())*g.pace,50))}
func buy_debt(k,r):
	var q=Q[k]
	if q.a!=2 or q.has("who") or not r in captains(k) or not g.can(debt_cost(k)): return
	g.pay(debt_cost(k))
	q.who=r
	q.t=minf(q.t,240.0)
	g.play("good")
	g.notify("%s read it twice, asked who else had seen it, and sent half the garrison home. Nobody will set out from there again. The Toll King has heard, and he's coming."%g.wr.lord(r),"8fd07a")
	g.wr.steady()
	was_=""
func read_out(k):
	var q=Q[k]
	if q.a!=2 or q.has("who"): return
	q.read=1
	g.play("alert")
	g.notify("You read it all out, with the sums. By the third page two captains had stopped speaking to each other and one was crying. Every garrison in the Ember Reach is an eighth weaker. He's on his way, and he isn't wearing the coat.","f2c46d")
	g.wr.steady()
	king(k,q,1.0)
func king(k,q,m):
	q.a=3
	for h in mine_(k,"toll"): clear_(h)
	var i=rim(k)
	if i<0: i=held(k)[0] if held(k).size()>0 else 0
	# what you paid him he has spent, and every gate you broke is one he can't call on
	add(k,"king","The Toll King",i,weigh(i)*clampf(.78*m*(1.0+.09*int(q.f)-.05*int(q.b)),.5,1.15),420.0)
	g.hud.big("The Toll King")
	g.notify("He's coming in person, with everybody who still owes him. He'll be in %s in seven minutes, and then he's going home by way of yours. Stop him on the road."%Data.AREAS[i].name,"ff7a5c")
	g.play("alert")
	was_=""
	g.save()
func at_king(h,i,_n):
	h.at=i
	if i==0:
		for x in Data.K: g.res[x]*=.88
		g.res.cr*=.85
		g.notify("The Toll King has been through Emberhold with a barrow. He took one crate in eight and a good deal of money, gave everybody a receipt, and he'll be round again.","ff7a5c")
		h.to=onward(h)
		h.t=600.0
		return
	var S=g.tr.store(i)
	for x in S: S[x]*=.5
	h.to=home_way(h)
	h.t=230.0
	g.notify("The Toll King has emptied half the sheds in %s, and he's bound for %s."%[Data.AREAS[i].name,Data.AREAS[int(h.to)].name],"ff7a5c")
func won_king(h,_i,q):
	q.a=4
	q.t=1500.0
	g.hud.big("The man in the good coat")
	g.notify("He's sitting on the deck of what's left with the coat folded on his knee. He'd like to know what happens now. He has run roads for thirty years, he says, and never once lost a crate that was paid for. It's for you to say, under Empire.","f2c46d")
	g.play("victory")
	was_=""
	g.save()
# ---- the captains, when he's gone
func do_chair(k,q):
	var C=claimants(k)
	if captains(k).is_empty() and q.a==1: return done(k,"chair_none")
	if q.a!=1: return
	if q.has("job"):
		q.job.t-=1.0
		if g.areas[q.job.i].won or not g.wr.stands(q.job.i): favour(k,q)
		elif q.job.t<=0.0:
			g.notify(g.wr.say(q.job.r,"%s has stopped waiting for %s. He says he'd half expected it."%[g.wr.lord(q.job.r),Data.AREAS[q.job.i].name]),"ffb08a")
			q.erase("job")
	if q.n>=4 and mine_(k).is_empty(): return moot(k,q)
	if q.t>0.0: return
	q.t=510.0*lerpf(1.0,g.pace,.5)
	if q.n<4 and mine_(k,"run").size()<2: run_(k,q,C)
	if not q.has("job") and q.asked<3 and q.sent>=1+q.asked: offer(k,q,C)
func run_(k,q,C):
	# somebody's guns, on their way to somebody else, by way of your places
	var F=free_(held(k))
	if F.is_empty(): return
	var r=C[q.sent%C.size()]
	q.sent+=1
	var N=F.filter(func(i): return Data.lanes(i).any(func(o): return g.wr.reg(o)==r and not g.areas[o].won))
	var i=N.pick_random() if N.size()>0 else F.pick_random()
	var far_=F.filter(func(o): return o!=i)
	far_.sort_custom(func(a,b): return way_(i,a).size()>way_(i,b).size())
	var h=add(k,"run","%s's convoy"%g.wr.lord(r),i,weigh(i)*(.30+.05*int(q.up.get(r,0))),240.0)
	h.r=r
	h.dst=far_[0] if far_.size()>0 else i
	h.left=3
	if g.wr.broken(r): g.notify(g.wr.say(r,"%s hasn't a yard to his name, but he still has friends, and he's sending something through %s to one of them."%[g.wr.lord(r),Data.AREAS[i].name]),"ffb08a")
	else: g.notify("%s is sending something through %s to a friend, with more guns round it than a friend would need."%[g.wr.lord(r),Data.AREAS[i].name],"ffb08a")
	g.play("alert")
func way_(a,b):
	var r=g.wd.route(int(a),int(b))
	return r if r!=null else []
func at_run(h,i,_near):
	h.at=i
	h.left-=1
	var L=way_(i,h.dst)
	if h.left<=0 or L.is_empty():
		# it has got where it was going
		V.erase(h)
		was_=""
		var q=Q[h.pl]
		q.n+=1
		q.up[int(h.r)]=int(q.up.get(int(h.r),0))+1
		g.notify(g.wr.say(int(h.r),"%s got through. He's sent you a bottle, to say thank you for not looking."%g.hud.up1(h.nm)),"ff9a7a")
		return g.wr.steady()
	h.to=int(L[0])
	h.t=180.0
func won_run(h,i,q):
	q.n+=1
	q.b+=1
	q.low[int(h.r)]=int(q.low.get(int(h.r),0))+1
	var o=loot(h.pl)
	for x in o: g.res[x]=g.res.get(x,0.0)+o[x]
	g.notify(g.wr.say(int(h.r),("%s is yours, at %s: %s. He says he'd given it up anyway." if g.wr.broken(int(h.r)) else "%s is yours, at %s: %s. Every garrison he has is weaker for it.")%[g.hud.up1(h.nm),Data.AREAS[i].name,", ".join(o.keys().map(func(x): return "%s %s"%[g.hud.nice(o[x]),Data.RNAME[x].to_lower()]))]),"8fd07a")
	g.wr.steady()
	g.save()
func loot(k):
	var x=pay_k(k)*(1.0+.05*g.fn.ground())
	return {glass=int(190*x),circuits=int(110*x),hull=int(160*x),parts=int(45*x)}
func hush_cost(h): return int(snappedf(900.0*pay_k(h.pl)*(1.0+.05*g.fn.ground()),50))
func let_by(h):
	# take his money, and see nothing
	if not V.has(h) or h.here: return
	var q=Q[h.pl]
	g.res.cr+=hush_cost(h)
	V.erase(h)
	was_=""
	q.n+=1
	q.up[int(h.r)]=int(q.up.get(int(h.r),0))+1
	g.play("good")
	g.notify(g.wr.say(int(h.r),"%s went by in the night, with its lamps off. There was a box on the step in the morning. %s credits.%s"%[g.hud.up1(h.nm),g.hud.nice(hush_cost(h)),"" if g.wr.broken(int(h.r)) else " His garrisons are a little better armed."]),"f2c46d")
	g.wr.steady()
func offer(k,q,C):
	# one of them would like you to take something off another
	var L=Data.GAL[k].areas.filter(func(i): return g.wd.has(i) and g.wr.reg(i) in captains(k) and g.wr.stands(i) and g.fn.garrison(i)>0.0 and g.wr.use(i) in ["yard","works","store","watch"])
	if L.is_empty(): return
	L.sort_custom(func(a,b): return g.fn.garrison(a)<g.fn.garrison(b))
	var i=L[randi()%mini(3,L.size())]
	var O=C.filter(func(r): return r!=g.wr.reg(i))
	if O.is_empty(): return
	q.asked+=1
	q.job={r=O.pick_random(),i=i,t=1500.0*lerpf(1.0,g.pace,.5)}
	g.notify(g.wr.say(q.job.r,"%s would take it as a kindness if %s stopped belonging to %s. Do it in the next %s and he'll send half his men home."%[g.wr.lord(q.job.r),Data.AREAS[i].name,g.wr.lord(g.wr.reg(i)),g.hud.mmss(q.job.t)]),"f2c46d")
	g.play("research")
func favour(k,q):
	var r=int(q.job.r)
	q.erase("job")
	if g.wr.broken(r): for x in captains(k): q.low[x]=int(q.low.get(x,0))+1
	q.low[r]=int(q.low.get(r,0))+3
	var cr=int(snappedf(2600.0*pay_k(k)*(1.0+.05*g.fn.ground()),50))
	g.res.cr+=cr
	g.play("good")
	g.notify(g.wr.say(r,"%s is as good as his word, which surprised everybody. %s There's %s credits with a note that just says 'neighbours'."%[g.wr.lord(r),"He has asked his old crews to go home, and a good many have." if g.wr.broken(r) else "His garrisons are a fifth weaker.",g.hud.nice(cr)]),"8fd07a")
	g.wr.steady()
	g.save()
func moot(k,q):
	var i=rim(k)
	if i<0: return
	q.a=2
	q.at=i
	q.erase("job")
	add(k,"moot","The Moot",i,weigh(i)*clampf(.5+.13*claimants(k).size()-.04*int(q.b),.45,1.05),600.0)
	g.hud.big("The Moot")
	g.notify("They've agreed on a room, at least. It's in %s. They know it's yours. They say it's neutral, because that's where the chair is. They'll all be there in ten minutes, with everybody they trust, which means everybody they don't."%Data.AREAS[i].name,"ff9a7a")
	g.notify("Have a fleet waiting and you could break it up. Or back one of them, with enough brandy, and he'll owe you for it. It's under Empire. Do neither and they'll settle it themselves.","f2c46d")
	g.play("alert")
	g.save()
func at_moot(h,i,_near):
	if h.took==0:
		sit(h)
		h.t=420.0
		was_=""
		return g.notify("They're all in the hut in %s. You can hear it from the road. They'll have settled it in seven minutes."%Data.AREAS[i].name,"ff7a5c")
	Q[h.pl].lift=1.1
	V.erase(h)
	was_=""
	done(h.pl,"chair_theirs")
	g.wr.steady()
func won_moot(h,_i,q):
	q.lift=.8
	done(h.pl,"chair_empty")
	g.notify("Every garrison the captains have left is a fifth weaker.","8fd07a")
	g.wr.steady()
func crown_cost(k):
	var x=pay_k(k)*(1.0+.05*g.fn.ground())*g.pace
	return {cr=int(snappedf(3800.0*x,50)),glass=int(260*x),circuits=int(150*x)}
func crown(k,r):
	var q=Q[k]
	if q.a!=2 or not r in claimants(k) or not g.can(crown_cost(k)) or mine_(k,"moot").any(func(h): return h.here): return
	g.pay(crown_cost(k))
	q.crown=r
	done(k,"chair_yours")
	g.notify(g.wr.say(r,"%s sat down, looked round for the others, and found that nobody minded much. He has no garrisons left to send home, so he has sent you the coat."%g.wr.lord(r)) if g.wr.broken(r) else g.wr.say(r,"%s sat down, and the others looked at the crates, and then at each other. His garrisons are nearly a third weaker, and nobody sets out from his ground again."%g.wr.lord(r)),"8fd07a")
	g.wr.steady()
# ---- whoever is left
func do_guests(k,q): gu.tick(k,q)
func at_hunt(h,i,_near): gu.at_hunt(h,i)
func won_hunt(h,i,q): gu.won_hunt(h,i,q)
# ---- the Swarm
func do_swarm(k,q):
	if q.a==1:
		if q.n>=6: return mother(k,q)
		if q.t<=0.0:
			q.t=480.0*lerpf(1.0,g.pace,.5)
			var L=mine_(k,"nest")
			if L.size()<3:
				# they go where the food is
				var F=[]
				for j in range(1,k+1): F.append_array(free_(held(j)))
				if F.size()>0:
					F.sort_custom(func(a,b): return rate_(a,"food")>rate_(b,"food"))
					var i=F[randi()%mini(3,F.size())]
					sit(add(k,"nest","a nest",i,weigh(i)*.16,600.0))
					g.notify("A brood has settled in %s, on the best of the terraces."%Data.AREAS[i].name,"ffb08a")
func rate_(i,x): return float(g.areas[i].get("rate",{}).get(x,0.0))
func at_nest(h,i,_near):
	# it's ripe: a brood goes next door
	h.t=660.0*lerpf(1.0,g.pace,.5)
	h.v=minf(h.v*1.12,weigh(i)*.4)
	if mine_(h.pl,"nest").size()>=9: return
	var N=free_(Data.lanes(i).filter(func(o): return o!=0 and o<g.areas.size() and g.areas[o].won and g.fn.wild(o)))
	if N.is_empty(): return
	var j=N.pick_random()
	sit(add(h.pl,"nest","a nest",j,weigh(j)*.15,660.0))
	g.notify("The nest in %s has spread to %s."%[Data.AREAS[i].name,Data.AREAS[j].name],"ff9a7a")
func won_nest(h,i,q):
	q.n+=1
	g.notify("The nest in %s is burned out. That's %d. They're going back towards something each time, and the lines are starting to cross."%[Data.AREAS[i].name,q.n],"8fd07a")
func smoke_cost(h): var x=pay_k(h.pl)*g.pace; return {energy=int(900*x),cloth=int(120*x)}
func smoke(h):
	if not V.has(h) or h.here or not g.can(smoke_cost(h)): return
	g.pay(smoke_cost(h))
	var i=int(h.to)
	V.erase(h)
	sums()
	was_=""
	Q[h.pl].n+=1
	g.play("build")
	var N=free_(Data.lanes(i).filter(func(o): return o!=0 and o<g.areas.size() and g.areas[o].won and g.fn.wild(o)))
	if N.size()>0 and randf()<.35:
		var j=N.pick_random()
		sit(add(h.pl,"nest","a nest",j,h.v,660.0))
		g.notify("%s is clear, and smells of it. Some of them only went as far as %s."%[Data.AREAS[i].name,Data.AREAS[j].name],"ffb08a")
	else: g.notify("%s is clear, and smells of it."%Data.AREAS[i].name,"8fd07a")
func mother(k,q):
	q.a=2
	var i=rim(k)
	if i<0: i=held(k)[0] if held(k).size()>0 else 0
	add(k,"mother","The Mother of All of It",i,weigh(i)*.72,420.0)
	g.hud.big("The Mother of All of It")
	g.notify("With her broods gone, she has come to look for them herself. She'll be in %s in seven minutes, and she'll leave a nest everywhere she stops. Meet her."%Data.AREAS[i].name,"ff7a5c")
	g.play("alert")
func at_mother(h,i,_n):
	if not V.any(func(x): return x.kd=="nest" and x.to==i): sit(add(h.pl,"nest","a nest",i,weigh(i)*.15,660.0))
	h.at=i
	h.to=onward(h)
	h.t=330.0
	h.v*=1.04
	g.notify("The Mother has been through %s and left some of them behind. She's bound for %s."%[Data.AREAS[i].name,Data.AREAS[h.to].name],"ff7a5c")
func won_mother(h,_i,_q): done(h.pl,"swarm")
# ---- the Dead
func do_undead(k,q):
	if q.a==1 and mine_(k,"walk").is_empty() and q.t<=0.0:
		var i=rim(k)
		if i<0: q.t=60.0; return
		add(k,"walk","The Procession",i,weigh(i)*.45*(1.0+.25*q.b),240.0)
		g.notify("They've come out of the dark again, and they're bound for %s."%Data.AREAS[i].name,"ffb08a")
	if q.a==2 and q.has("need"): load_up(k,q)
func at_walk(h,i,near):
	var q=Q[h.pl]
	if h.took==0:
		# they've arrived. everybody puts down what they're doing
		sit(h)
		h.t=200.0
		if i==0: g.notify("The Procession is passing through Emberhold. Nobody is working. Nobody has told them not to.","ffb08a")
		return
	if near and q.kind:
		g.notify("%s"%WALK[mini(q.n,WALK.size()-1)],"8fd07a")
		q.n+=1
		if q.n>=5: return grave(h.pl,q)
	h.v*=1.06
	h.at=i
	if i==0:
		V.erase(h)
		sums()
		q.t=600.0
		g.notify("They went all the way through, and out of the other side. They'll be back. They haven't found it yet.","ffb08a")
		return
	h.to=home_way(h)
	h.took=0
	h.t=100.0
	sums()
	was_=""
	g.quiet("The Procession has left %s for %s."%[Data.AREAS[i].name,Data.AREAS[int(h.to)].name],"ffb08a")
func won_walk(_h,i,q):
	q.b+=1
	q.t=480.0
	if q.b>=3: return done(_h.pl,"undead_hard")
	g.notify("The line is broken in %s. They didn't fire until you did. There are more of them coming, and they've stopped being quiet."%Data.AREAS[i].name,"ffb08a")
func grave(k,q):
	q.a=2
	for h in mine_(k): V.erase(h)
	sums()
	was_=""
	var L=held(k)
	q.at=L[0] if L.size()>0 else 0
	q.n=0
	stage(k,q,GRAVE[0])
	g.hud.big("The place on the chart")
	g.notify("It's a grave. They've been looking for it for six hundred years because nobody ever dug it. It would be a kindness to. They'll wait at %s while you do."%Data.AREAS[q.at].name,"b8e0c0")
	g.play("good")
func stage(k,q,L):
	q.all={}
	for x in L:
		var n=float({metal=22000,glass=9000,cloth=6000,brandy=3000,instr=1200,parts=5000,crystal=9000}[x])*[0.0,.45,1.0,2.4][k]*g.pace
		q.all[x]=maxi(20,g.cw.fair(x,n,900.0,.4))
	q.need=q.all.duplicate()
func load_up(k,q):
	for x in q.need.keys():
		var n=g.cw.take(x,q.all[x],float(q.need[x]),1.0,.45,1500.0)
		if n<=0.0: continue
		g.res[x]=maxf(0.0,g.res[x]-n)
		q.need[x]-=n
		if q.need[x]<=.01: q.need.erase(x)
	if not q.need.is_empty(): return
	q.erase("need")
	was_=""
	if q.th=="undead":
		q.n+=1
		if q.n>=3: return done(k,"undead_kind")
		g.notify("The Long Grave is %s."%GRAVEN[q.n-1],"f2c46d")
		stage(k,q,GRAVE[q.n])
	else: found(k,q)
func ready(q):
	var s=0.0
	for x in q.all: s+=1.0-float(q.need.get(x,0.0))/maxf(1.0,q.all[x])
	return s/maxf(1.0,q.all.size())
# ---- the Machines
func do_machines(k,q):
	if q.a==1:
		if q.n>=6: return auditor(k,q)
		if q.t<=0.0:
			q.t=420.0*lerpf(1.0,g.pace,.5)
			if mine_(k,"count").size()>=8: return
			var F=[]
			for j in range(1,k+1): F.append_array(free_(held(j)))
			if F.is_empty(): return
			F.sort_custom(func(a,b): return worth(a)>worth(b))
			var i=F[randi()%mini(2,F.size())]
			sit(add(k,"count","a counting engine",i,weigh(i)*.19,1e9))
			g.notify("A counting engine has let itself into %s. It would like to see the receipts."%Data.AREAS[i].name,"ffb08a")
func worth(i):
	var r=g.areas[i].get("rate",{})
	var v=0.0
	for x in r: if r[x]>0.0: v+=r[x]*Data.PRICE.get(x,1.0)
	return v
func at_count(h,_i,_n): h.t=1e9
func won_count(_h,i,q):
	q.n+=1
	g.notify("The engine in %s has stopped counting. It got as far as four thousand and six."%Data.AREAS[i].name,"8fd07a")
func lie_cost(h): return {rp=int(1400.0*Data.PAY[Data.GAL[h.pl].t]*[0.0,1.0,3.0,8.0][h.pl]*(1.0+.35*int(Q[h.pl].get("f",0)))*g.pace)}
func lie(h):
	if not V.has(h) or h.here or not g.can(lie_cost(h)): return
	g.pay(lie_cost(h))
	var q=Q[h.pl]
	V.erase(h)
	sums()
	was_=""
	q.n+=1
	q.f+=1
	g.play("research")
	g.notify(["The engine in %s has been told that a dozen is eleven. It has gone away to check.","The engine in %s has accepted a very detailed account of some cows.","It has left %s with a receipt for the lane.","The engine in %s now believes you owe yourself money.","It has left %s in tears, or oil."][mini(q.f-1,4)]%Data.AREAS[int(h.to)].name,"8fd07a")
func auditor(k,q):
	q.a=2
	var i=rim(k)
	if i<0: i=held(k)[0] if held(k).size()>0 else 0
	add(k,"audit","The Auditor",i,weigh(i)*maxf(.45,.95-.09*int(q.f)),420.0)
	g.hud.big("The Auditor")
	g.notify("The figures have been sent up, and they've sent somebody down. It's bound for %s, and then for home, to go through the books in person.%s"%[Data.AREAS[i].name," It keeps stopping to check its own arithmetic." if int(q.f)>=3 else ""],"ff7a5c")
	g.play("alert")
func at_audit(h,i,_n):
	h.at=i
	if i==0:
		for x in Data.K: g.res[x]*=.85
		g.notify("The Auditor has been through the warehouses at home and found several errors in its own favour. It has taken a seventh of everything, and it'll be back.","ff7a5c")
		h.to=onward(h)
		h.t=600.0
		return
	h.to=home_way(h)
	h.t=210.0
	g.notify("The Auditor has finished with %s. It's bound for %s."%[Data.AREAS[i].name,Data.AREAS[int(h.to)].name],"ff7a5c")
func won_audit(h,_i,_q): done(h.pl,"machines")
# ---- the Shardborn
func strongest():
	# the most warships you have in any one place, as something looking for something to copy would see it
	var by={}
	for s in g.all_ships():
		if s.side!=0 or s.cls in Data.CIV or s.drone!=null or s.cls=="scout": continue
		var i=s.ar if s is Mem or "ar" in s else g.cur
		by[i]=by.get(i,0.0)+s.maxhp+s.maxsh
	return by.values().max() if by.size()>0 else 0.0
func copy(i): return clampf(strongest()*.82,weigh(i)*.10,weigh(i)*.9)
func do_shard(k,q):
	if q.a==1:
		if q.n>=4: return lens(k,q)
		if q.t<=0.0:
			q.t=510.0*lerpf(1.0,g.pace,.5)
			if mine_(k,"mirror").size()>=4: return
			var F=[]
			for j in range(1,k+1): F.append_array(free_(held(j)))
			if F.is_empty(): return
			var i=F.pick_random()
			sit(add(k,"mirror","a reflection",i,copy(i),540.0))
			g.notify("There's another of your fleets in %s. You haven't got one there."%Data.AREAS[i].name,"ffb08a")
	elif q.a==2: if q.has("need"): load_up(k,q)
	elif q.a==3 and g.areas[q.at].won: done(k,"shard")
func at_mirror(h,i,_n):
	h.t=540.0
	var N=free_(Data.lanes(i).filter(func(o): return o!=0 and o<g.areas.size() and g.areas[o].won and g.fn.wild(o)))
	if N.is_empty(): return
	h.at=i
	h.to=N.pick_random()
	h.k=Data.gal_of(h.to)
	sums()
	was_=""
	g.quiet("The reflection in %s has moved to %s."%[Data.AREAS[i].name,Data.AREAS[h.to].name],"ffb08a")
func won_mirror(_h,i,q):
	q.n+=1
	g.notify("It broke, all at once, like a plate. They've swept up a good deal of glass in %s. %s"%[Data.AREAS[i].name,"Four sorts, and they fit." if q.n>=4 else "It's part of something."],"8fd07a")
func lens(k,q):
	q.a=2
	for h in mine_(k): clear_(h)
	sums()
	stage(k,q,LENS)
	g.hud.big("The pieces fit")
	g.notify("Put together, it's a lens. Your laboratories want to finish grinding it and look back along the light, to see what's standing at the other end.","f2c46d")
	g.play("research")
func found(k,q):
	var L=Data.GAL[k].areas.filter(func(i): return g.wd.has(i) and g.fn.camped(i))
	if L.is_empty(): return done(k,"shard")
	L.sort_custom(func(a,b): return g.fn.garrison(a)>g.fn.garrison(b))
	q.a=3
	q.at=int(L[0])
	g.nt.thin(q.at,.45)
	g.hud.big("There it is")
	g.notify("It's in %s: one very old ship, in a hall of mirrors. Now that you've looked at it, half of what was guarding it isn't there any more. Take the place."%Data.AREAS[q.at].name,"f2c46d")
	g.play("good")
# ---- the Deep
func do_abyss(k,q):
	if q.a==1:
		for x in q.posts:
			if q.posts[x]>0.0:
				q.posts[x]-=1.0
				if q.posts[x]<=0.0: g.quiet("The listening post in %s is working. It can hear a pin, and wishes it couldn't."%Data.GAL[x].name,"8fd07a")
		if q.t<=0.0:
			# a post only hears it while it's feeding there
			if q.posts.get(q.at,1.0)<=0.0:
				q.n+=1
				g.notify(["The post in %s heard it feeding. It's bigger than the convoy was.","%s again. It breathes about once an hour.","It called, from under %s, and waited, and called again. Nothing answered.","That's enough. From %s they could follow it all the way down, and they know what brings it up."][mini(q.n-1,3)]%Data.GAL[q.at].name,"8fd07a")
				if q.n>=4:
					q.a=2
					was_=""
					g.hud.big("It wants feeding")
					g.notify("Fill a convoy with everything it likes, send it round in circles somewhere your fleet can lie in wait, and up it comes. Choose where under Empire.","f2c46d")
					return
			var L=range(0,g.gals_reached()).filter(func(j): return j!=q.at)
			q.at=L.pick_random()
			q.t=600.0*lerpf(1.0,g.pace,.5)
			g.notify("The convoys have stopped coming in from %s."%Data.GAL[q.at].name,"ffb08a")
func post_cost(k): var x=pay_k(k)*g.pace; return {instr=int(60*x),parts=int(240*x),energy=int(600*x)}
func post(k,j):
	var q=Q[k]
	if q.posts.has(j) or not g.can(post_cost(k)): return
	g.pay(post_cost(k))
	q.posts[j]=240.0
	was_=""
	g.play("build")
	g.notify("They're putting a listening post out in %s. Four minutes."%Data.GAL[j].name,"f2c46d")
func bait_cost(k): var x=pay_k(k)*g.pace; return {food=int(2600*x),brandy=int(260*x)}
func bait_why(k,i):
	if not g.areas[i].won or not g.fn.wild(i): return "Choose a place of yours on the map, out among the lanes."
	if mine_(k,"beast").size()>0: return "It's already on its way."
	return ""
func bait(k,i):
	if bait_why(k,i)!="" or not g.can(bait_cost(k)): return
	g.pay(bait_cost(k))
	add(k,"beast","The Thing Below",i,weigh(i)*.95,300.0)
	g.play("good")
	g.notify("The convoy is going round %s in circles, very slowly, with its doors open. Five minutes. Have everybody waiting."%Data.AREAS[i].name,"f2c46d")
func at_beast(h,i,_n):
	V.erase(h)
	was_=""
	var S=g.tr.store(i)
	for x in S: S[x]*=.4
	g.notify("It came up under %s, ate the convoy and most of what was in the sheds, and went down again. There was nobody there to stop it."%Data.AREAS[i].name,"ff7a5c")
func won_beast(h,_i,_q): done(h.pl,"abyss")
# ---- what's said about it
func line(h):
	var nm=Data.AREAS[int(h.to)].name
	var v=g.hud.nice(int(h.v))
	if h.here: return "Fighting in %s. %s of them left."%[nm,v]
	match h.kd:
		"toll": return "In %s, taking one crate in three. Strength %s. Another opens in %s."%[nm,v,g.hud.mmss(h.t)]
		"nest": return "In %s, which makes half what it did. Strength %s. It spreads in %s."%[nm,v,g.hud.mmss(h.t)]
		"count": return "In %s, keeping a third of everything. Strength %s."%[nm,v]
		"mirror": return "In %s, where nobody can get past it. Strength %s."%[nm,v]
		"walk": return ("Passing through %s. They'll move on in %s."%[nm,g.hud.mmss(h.t)] if h.took>0 else "Bound for %s, there in %s."%[nm,g.hud.mmss(h.t)])+" %s of them."%v
		"run": return "%s %s, there in %s. Strength %s."%["Bound for" if h.at<0 else "Passing through, bound for",nm,g.hud.mmss(h.t),v]
		"moot": return ("In %s, arguing. They'll have settled it in %s."%[nm,g.hud.mmss(h.t)] if h.took>0 else "They'll all be in %s in %s."%[nm,g.hud.mmss(h.t)])+" Strength %s."%v
		"beast": return "Coming up under %s in %s. Strength %s."%[nm,g.hud.mmss(h.t),v]
	return "Bound for %s, there in %s. Strength %s."%[nm,g.hud.mmss(h.t),v]
func state(k):
	var q=Q[k]
	if q.a==9: return "Over."
	if q.th=="guests": return gu.state(q)
	match q.th:
		"raiders": return ["","%d ledgers of five."%q.n,"The ledgers are on the table. He'll come for them in %s."%g.hud.mmss(q.t),"He's on the road, with everybody who still owes him. Stop him before he gets to Emberhold.","He's beaten, and waiting to hear what happens to him."][int(q.a)]
		"chair":
			if q.a==2: return "They're meeting to settle it. Break it up, back one of them, or leave them to it."
			return "Convoys dealt with: %d of 4. After the fourth they'll meet to settle it."%mini(4,int(q.n))+(" %s wants %s taken off %s, within %s."%[g.wr.lord(q.job.r),Data.AREAS[q.job.i].name,g.wr.lord(g.wr.reg(q.job.i)),g.hud.mmss(q.job.t)] if q.has("job") else "")
		"swarm": return "%d nests burned out. Six should be enough to find where they come from."%q.n if q.a==1 else "She's here. Break her and it's over."
		"undead": return ("Walked with them %d times. Five, and they might say where they're going."%q.n if q.kind else "Broken %d times. A third would end it."%q.b) if q.a==1 else "The Long Grave is being dug at %s."%Data.AREAS[q.at].name
		"machines": return "%d engines sent away. After six they'll send somebody important."%q.n if q.a==1 else "The Auditor is on the road. Stop it before it gets to Emberhold."
		"shard": return "%d broken. Four should be enough to see what the glass is for."%q.n if q.a==1 else "The lens is being ground." if q.a==2 else "What's casting them is in %s. Take it."%Data.AREAS[q.at].name
		"abyss": return "Feeding on the lines out of %s. Heard %d times of four."%[Data.GAL[q.at].name,q.n] if q.a==1 else "You know what brings it up."
	return ""
func word():
	for k in Q:
		var q=Q[k]
		if q.a==0 or q.a==9: continue
		var show="plot_"+str(k)
		# nobody's on their way to it yet, and there's somebody who could go
		var busy=not g.ad.F.is_empty() and g.ad.F.keys().all(func(n): return (g.ad.F[n].o in ["hunt","take"] or g.ad.F[n].nm=="The Home Guard" or g.T<float(g.ad.F[n].get("hold",0.0))) or g.ad.ships(n).is_empty()) and g.ad.loose().size()<3
		var free=func(h): return not busy and not g.ad.F.values().any(func(f): return f.o=="hunt" and int(f.h)==h.id or f.o=="guard" and int(f.k)==int(h.k))
		for h in mine_(k):
			if h.kd in ["mother","audit","beast","king"] and free.call(h): return ["Meet %s"%h.nm,"%s Send a fleet."%line(h),show,""]
		if q.th=="guests":
			var w=gu.word(k,q,show,free)
			if w.size()>0: return w
			continue
		if q.th=="raiders" and q.a==2 and not q.has("who"): return ["Decide what to do with the ledgers","Buy one captain's debt, or read them out to everybody.",show,""]
		if q.th=="raiders" and q.a==4: return ["Decide what becomes of the Toll King","He's waiting to hear.",show,""]
		if q.th=="chair":
			for h in mine_(k): if free.call(h): return ["Break up the Moot, or back somebody",line(h),show,""] if h.kd=="moot" else ["Stop %s"%h.nm,g.wr.say(int(h.r),"%s Send a fleet, or take his money and let it by."%line(h)),show,""]
			if q.has("job") and not g.ad.F.values().any(func(f): return f.o=="take" and int(f.at)==int(q.job.i)): return ["Take %s for %s"%[Data.AREAS[q.job.i].name,g.wr.lord(q.job.r)],g.wr.say(q.job.r,"He'll stand half his men down if it's done in %s."%g.hud.mmss(q.job.t)),"place_"+str(q.job.i),""]
		if q.th=="abyss" and q.a==1:
			if not range(0,g.gals_reached()).all(func(j): return q.posts.has(j)) and q.posts.size()<4: return ["Put out listening posts","Something is eating the convoys. A post in each galaxy would hear where it is.",show,""]
		if q.th=="abyss" and q.a==2 and mine_(k,"beast").is_empty(): return ["Bait the Thing Below","Choose where, and have your fleets waiting there.",show,""]
		if q.th=="undead" and q.a==1:
			for h in mine_(k,"walk"): if free.call(h): return ["Meet the Procession",line(h)+" Send a fleet to walk with them, or to stop them.",show,""]
		for h in mine_(k):
			if h.kd in ["toll","nest","count","mirror"] and free.call(h): return ["%s in %s"%[{toll="Shut the toll gate",nest="Burn the nest",count="Drive out the engine",mirror="Break the reflection"}[h.kd],Data.AREAS[int(h.to)].name],"%s Send a fleet, or set one to guard the galaxy."%line(h),show,""]
	return []
# ---- what you see of it, in the places that are awake
func see():
	var now_=str(V.map(func(h): return [h.id,h.to,h.took,g.wd.W.has(h.to)]))+str(Q.keys().map(func(k): return [Q[k].a,Q[k].n,Q[k].get("at",-1)]))+str(gu.homes().map(func(h): return [h[0],g.wd.W.has(h[0])]))
	if now_==was_ and not nd.values().any(func(L): return L.any(func(n): return not is_instance_valid(n))): return
	was_=now_
	for k in nd: for n in nd[k]: if is_instance_valid(n): n.queue_free()
	nd={}
	for h in V: if sat(h): put(h.id,h.to,h.kd,h.pl)
	for h in gu.homes(): put(-100-h[0],h[0],"home_"+h[2],0)
	for k in Q:
		var q=Q[k]
		if q.a==9 or q.a==0: continue
		if q.th=="undead" and q.a==2: put(-k,q.at,"grave",k)
func put(id,i,kd,k):
	if not g.wd.W.has(i): return
	var net=g.net if i==g.cur else g.wd.W[i].net
	if not is_instance_valid(net): return
	nd[id]=[]
	var r=RandomNumberGenerator.new()
	r.seed=absi(id)*77+i
	var hub=g.wd.hub(i)
	var c=hub.position if hub!=null else Vector3.ZERO
	var R=hub.radius() if hub!=null else 14.0
	var L=[]      # [model, its longest side, where, how much it glows, which way it faces, or null for any]
	match kd:
		"toll":
			# a barge with a hut on it, moored where the road comes in, lamps either side, and a few of his friends
			L=[["b_toll_0",R*2.1,Vector3(R*2.15,-R*.18,R*1.05),1.0,Vector3.UP]]
			for n in 5: L.append([["n_corvette_0","n_frigate_0","n_corvette_0","n_corvette_0","n_frigate_0"][n],R*[.34,.5,.32,.34,.46][n],Vector3(R*1.75,R*(.25+.1*(n%3)),R*.75)+around(r,R*.9,R*1.5),.3,null])
		"moot":
			# the hut with the chair in it, and everybody's ships round it, all facing the middle so as not to turn their backs
			L=[["b_toll_0",R*1.6,Vector3(R*1.9,R*.1,R*1.0),1.0,Vector3.UP]]
			for n in 3: L.append(["p_lantern_0",R*.24,Vector3(R*1.7,R*(.75+.02*n),R*.9)+Vector3(cos(n*2.1),0,sin(n*2.1))*R*.55,.9,Vector3.UP])
			for n in 11:
				var a=TAU*n/11.0
				L.append([["n_cruiser_0","n_frigate_0","n_corvette_0"][n%3],R*[.78,.5,.34][n%3],Vector3(R*1.7,R*(.1+.16*(n%3)),R*.9)+Vector3(cos(a),0,sin(a))*R*(1.25+.18*(n%2)),.35,null])
		"nest":
			# they crawl over the glass, thickest round the top
			for n in 46:
				var d=Vector3(r.randf_range(-1,1),r.randf_range(-.25,1.1),r.randf_range(-1,1)).normalized()
				L.append(["b_brood_0",r.randf_range(.20,.44)*R,d*R*1.10,.10,d])
			for n in 16: L.append(["b_brood_0",r.randf_range(.14,.3)*R,around(r,R*1.3,R*2.1),.10,null])
		"count":
			L=[["b_pylon_0",R*1.15,Vector3(R*1.55,R*.1,R*.7),.35,Vector3.UP]]
			for n in 5: L.append(["p_drone_0",R*.12,Vector3(R*1.55,R*(.1+.16*n),R*.7)+around(r,R*.25,R*.7),.5,null])
		"mirror":
			for n in 18:
				var a=TAU*n/18.0
				L.append(["b_prism_0",R*r.randf_range(.34,.72),Vector3(cos(a),r.randf_range(-.16,.16),sin(a))*R*r.randf_range(1.6,1.95),.22,null])
		"walk": for n in 16: L.append([["n_corvette_0","n_frigate_0","n_cruiser_0","n_lancer_0"][n%4],R*[.55,.8,1.05,.6][n%4],Vector3((n-7.5)*R*.72,R*(.95+.07*sin(n*1.7)),R*(1.35+.10*cos(n*2.1))),-1.0,null])
		"home_swarm":
			# a few on the glass, in a row, keeping out of the way, and lamps by the door
			for n in 7:
				var a=.5+n*.34
				var d=Vector3(cos(a)*.62,.72,sin(a)*.62).normalized()
				L.append(["b_brood_0",R*(.24+.04*(n%3)),d*R*1.07,.10,d])
			for n in 3: L.append(["p_lantern_0",R*.2,Vector3(R*(1.15+.1*n),R*(.5-.16*n),R*(.55-.5*n)),.8,Vector3.UP])
		"home_undead":
			L=[["monolith_0",R*.8,Vector3(-R*1.25,-R*.25,R*.6),.25,Vector3.UP]]
			for n in 6: L.append(["p_lantern_0",R*.17,Vector3(-R*1.25,R*(.12+.05*(n%2)),R*.6)+Vector3(cos(n*TAU/6),0,sin(n*TAU/6))*R*.42,.9,Vector3.UP])
		"home_machines":
			for n in 9: L.append(["p_drone_0",R*.13,Vector3(cos(n*TAU/9),.16*sin(n*2.0),sin(n*TAU/9))*R*1.32,.6,null])
		"home_shard":
			for n in 7:
				var a=TAU*n/7.0
				L.append(["b_prism_0",R*(.22+.05*(n%3)),Vector3(cos(a)*R*1.3,R*(.62+.06*(n%2)),sin(a)*R*1.3),.35,Vector3.UP])
		"home_abyss":
			# the lighthouse, and the ship it came out of the thing in
			L=[["p_lantern_0",R*.62,Vector3(R*1.35,R*.42,R*.5),1.2,Vector3.UP],["s_freighter_0",R*1.15,Vector3(R*1.5,-R*.10,R*.35),.7,Vector3.UP,1.15]]
			for n in 3: L.append(["p_lantern_0",R*.14,Vector3(R*(1.1+.28*n),R*.02,R*(.95-.1*n)),.9,Vector3.UP])
		"grave": L=[["monolith_0",R*2.6,Vector3(0,-R*.3,-R*2.2),.2,Vector3.UP],["p_lantern_0",R*.45,Vector3(-R*.8,R*.2,-R*1.9),.5,Vector3.UP],["p_lantern_0",R*.45,Vector3(R*.8,R*.2,-R*1.9),.5,Vector3.UP]]
	var many={}      # a crowd of one model is drawn all at once
	for q in L:
		var m=g.cw.piece(q[0],1.0,maxf(0.0,q[3]))
		var bx=m.mesh.get_aabb().size
		m.scale=Vector3.ONE*q[1]/maxf(.01,maxf(bx.x,maxf(bx.y,bx.z)))
		m.position=c+q[2]
		if q[3]<0.0:
			# in line, all facing the way they're going, with their lamps out and no colours left
			m.rotation.y=PI/2
			m.set_instance_shader_parameter("paint",Color(Color("8f9a88"),.95))
			m.set_instance_shader_parameter("trim",Color(Color("5c6058"),.9))
			m.set_instance_shader_parameter("tint",Vector3(.62,.70,.66))
		elif q.size()>5: m.rotation.y=q[5]
		elif q[4]==null: m.rotation=Vector3(r.randf_range(-.4,.4),r.randf()*TAU,r.randf_range(-.4,.4))
		elif q[4]!=Vector3.UP:
			var up=q[4]
			var sd=up.cross(Vector3(r.randf_range(-1,1),r.randf_range(-1,1),r.randf_range(-1,1))).normalized()
			m.basis=Basis(sd,up,sd.cross(up)).scaled(m.scale)
		if kd in ["nest","mirror"]:
			if not many.has(q[0]): many[q[0]]=[m,[]]
			many[q[0]][1].append(m.transform)
			if many[q[0]][0]!=m: m.free()
			continue
		net.add_child(m)
		nd[id].append(m)
	for x in many:
		var one=many[x][0]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=one.mesh
		mm.instance_count=many[x][1].size()
		for n in mm.instance_count: mm.set_instance_transform(n,many[x][1][n])
		var mi=MultiMeshInstance3D.new()
		mi.multimesh=mm
		mi.material_override=one.material_override
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_instance_shader_parameter("glow",.12)
		mi.lod_bias=3.0
		one.free()
		net.add_child(mi)
		nd[id].append(mi)
func around(r,a,b):
	var x=r.randf()*TAU
	return Vector3(cos(x),r.randf_range(-.35,.5),sin(x)).normalized()*r.randf_range(a,b)
