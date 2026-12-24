class_name Recall
extends RefCounted
# the Recall. when you reach the last galaxy the Throne calls home everything that still answers to it, and three hosts march through the ones you hold.
# a host goes from place to place. where your warships are waiting there's a battle. where they aren't, the place does what it can by itself
const NAMES=["The Ninth Host","The Grey Host","The Host of Lanterns","The Long Host","The Host That Forgot","The Last Host"]
const SAID=["A bell has been rung in the last galaxy that nobody has rung for four hundred years. Everything that still answers to the Throne is going home, and you are standing in the way.",
	"The bell again. This time they know the road, and they know you're on it.","The bell hasn't stopped since morning. Whatever is left is coming, all of it."]
var g
var wave=0            # how many times the bell has rung
var next=-1.0         # until it rings again
var H=[]              # the hosts on the road: {id, nm, v how many, k galaxy, at the last place it took, to where it's bound, t until it gets there, here, took}
var beat=0            # hosts broken
var wb=0              # and how many of this time's
var turned=0          # whole Recalls turned back
var t=0.0
func reset():
	wave=0
	next=-1.0
	H=[]
	beat=0
	turned=0
	wb=0
	t=0.0
func dump(): return {w=wave,n=next,b=beat,u=turned,wb=wb,h=H.map(func(h): var o=h.duplicate(); o.here=false; o.t=60.0 if h.here else o.t; return o)}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	wave=int(d.w)
	next=float(d.n)
	beat=int(d.b)
	turned=int(d.u)
	wb=int(d.wb)
	for h in d.h:
		for k in ["id","k","at","to","took"]: h[k]=int(h[k])
		H.append(h)
func on(): return H.size()>0
func all(): return H+g.plo.V      # and whoever is about on the business of one of the middle galaxies
func host(id):
	for h in all(): if h.id==id: return h
	return null
func gifts(): return {} if turned==0 else {out=.04*mini(3,turned),cap=8*mini(3,turned)}
func tick(dt):
	if not Data.war: return
	# a second at a time, however long it's been: on a slow machine this can come round late
	t+=dt
	while t>=1.0:
		t-=1.0
		second()
func second():
	if g.rv.over!="" or g.won:
		# nobody left to answer to. whatever is on the road now is the night's
		for h in H.duplicate():
			if h.get("ng",false): march(h)
			else:
				if h.here: for s in crew(h,int(h.to)): s.remove_meta("host"); s.order="flee"; s.local=false; s.fl=g.T+30.0
				H.erase(h)
		return
	if H.is_empty():
		if g.gals_reached()<5 or wave>=3: return
		if next<0.0: next=[900.0,5400.0,6000.0][wave]*lerpf(1.0,g.pace,.5)
		next-=1.0
		if next<=0.0: ring()
		return
	for h in H.duplicate(): march(h)
func ring():
	# the bell
	next=-1.0
	wb=0
	var G=[1,2,3].filter(func(k): return targets(k).size()>0)
	if G.is_empty(): return
	for n in 3:
		var k=G[n%G.size()]
		var L=targets(k)
		# they come in at the edges
		L.sort_custom(func(a,b): return int(Data.AREAS[a].dep)>int(Data.AREAS[b].dep))
		var i=L[randi()%maxi(1,mini(4,L.size()))]
		H.append({id=wave*3+n,nm=NAMES[(wave*3+n)%NAMES.size()],v=g.fn.force(i)*[.55,.65,.75][n]*[1.0,1.2,1.4][wave],k=k,at=-1,to=i,t=600.0+150.0*n,here=false,took=0})
	g.hud.big("The Recall")
	g.notify(SAID[mini(wave,2)],"ff9a7a")
	g.notify("Three hosts are on the road. They'll reach %s first, in ten minutes. Open Empire to see where each is bound, and send your fleets to meet them."%Data.AREAS[H[0].to].name,"ffb08a")
	g.play("alert")
	wave+=1
func targets(k): return Data.GAL[k].areas.filter(func(i): return i<g.areas.size() and g.fn.wild(i) and g.areas[i].won and g.pe.theirs(i)<=0 and not H.any(func(h): return h.to==i))
func bound(h):
	# where it goes next: somewhere beside the last place if there is one, and otherwise the nearest that's left
	var L=targets(h.k)
	if L.is_empty():
		for k in [1,2,3]:
			L=targets(k)
			if L.size()>0:
				h.k=k
				break
	if L.is_empty(): return -1
	if h.at<0: return L.pick_random()
	var N=L.filter(func(i): return i in Data.lanes(h.at))
	if N.size()>0: return N.pick_random()
	L.sort_custom(func(a,b): return Data.off_of(a).distance_to(Data.off_of(h.at))<Data.off_of(b).distance_to(Data.off_of(h.at)))
	return L[0]
func march(h):
	var i=int(h.to)
	if not g.areas[i].won and not h.here:
		# somebody else got there first
		h.to=bound(h)
		h.t=maxf(h.t,120.0)
		if h.to<0: gone(h)
		return
	h.t-=1.0
	if h.here: return fight(h,i)
	if h.t>0.0: return
	if g.wd.W.has(i) and g.wr.there(i):
		h.here=true
		h.t=600.0
		land(h,i)
		return
	# nobody of yours is there. they hold as long as they can
	var stand=g.fn.force(i)*.16*g.fn.tough(i)
	if stand>=h.v:
		h.v=0.0
		return broken(h,i)
	h.v-=stand*.6
	lose(h,i)
func land(h,i):
	var o=g.cur
	g.wd.enter(i)
	var from=g.fn.way_in(i)
	var hub=g.wd.hub(i)
	var L=[]
	for cl in g.fn.muster(h.v):
		var s=g.add_ship(cl,1,from+Vector3(randf_range(-26,26),randf_range(-10,10),randf_range(-26,26)))
		s.home=from
		s.order="raid"
		s.guard=hub
		s.goal=hub.position if hub!=null else Vector3.ZERO
		s.fl=g.T+700.0
		s.set_meta("host",h.id)
		s.title="Dominion "+Data.SHIP[cl].name.to_lower()
		if h.get("ng",false): g.nt.unlit(s)
		elif h.has("pl"): g.plo.dress(s,h)
		L.append(s)
	g.fn.harden(L,h.v)
	g.alert_p=hub.position if hub!=null else from
	g.alert_t=g.T
	g.alert_a=i
	g.wd.store()
	g.wd.enter(o)
	if h.has("pl"): g.notify("Your ships have found %s in %s. Strength %d."%[h.nm,Data.AREAS[i].name,int(snappedf(h.v,100))],"ff7a5c")
	else: g.notify("%s has reached %s, and you're waiting for it. Strength %d."%[h.nm,Data.AREAS[i].name,int(snappedf(h.v,100))],"ff7a5c")
	g.play("alert")
func crew(h,i): return (g.ships if i==g.cur else g.wd.W[i].ships if g.wd.W.has(i) else []).filter(func(s): return is_instance_valid(s) and s.hp>0 and s.has_meta("host") and int(s.get_meta("host"))==h.id)
func fight(h,i):
	var L=crew(h,i)
	var v=0.0
	for s in L: v+=s.hp+s.sh
	h.v=v
	var hub=g.wd.hub(i)
	if L.is_empty() or v<g.fn.force(i)*.03:
		for s in L:
			s.remove_meta("host")
			s.order="flee"
			s.local=false
			s.fl=g.T+30.0
		return broken(h,i)
	for s in L:
		if s.order in ["idle","flee"]:
			s.order="raid"
			s.guard=hub
			s.goal=hub.position if hub!=null else Vector3.ZERO
			s.fl=g.T+400.0
	if hub==null or hub.dead or hub.hp<=0 or h.t<=0.0 or not g.wr.there(i) and h.t<540.0:
		for s in L:
			g.gone(s)
			s.queue_free()
		lose(h,i)
func lose(h,i):
	# the place goes dark. some of them stay to hold it, and the rest go on
	h.here=false
	h.took+=1
	if h.get("ng",false):
		H.erase(h)
		return g.nt.took(h,i)
	g.fn.fall(i)
	var o=g.cur
	g.wd.enter(i)
	g.fn.dig_in(i,maxf(800.0,h.v*.18))
	g.wd.store()
	g.wd.enter(o)
	h.v*=.8
	h.at=i
	if h.v<g.fn.force(i)*.09:
		H.erase(h)
		g.notify("%s has nobody left to march. What there was of it is sitting in %s."%[h.nm,Data.AREAS[i].name],"ffb08a")
		return over()
	h.to=bound(h)
	h.t=randf_range(300,420)
	if h.to<0: return gone(h)
	g.notify("%s has taken %s and is marching on %s. It'll be there in %s."%[h.nm,Data.AREAS[i].name,Data.AREAS[h.to].name,g.hud.mmss(h.t)],"ff7a5c")
func broken(h,i):
	H.erase(h)
	if h.get("ng",false): return g.nt.turned(h,i)
	beat+=1
	wb+=1
	var P=Data.PAY[Data.GAL[h.k].t]*Data.COST[Data.GAL[h.k].t]**.5
	var pay=int(snappedf(3600.0*P,100))
	g.res.cr+=pay
	g.hud.big("%s is broken"%h.nm)
	g.notify("%s got as far as %s, and no further. %d credits in what it left behind."%[h.nm,Data.AREAS[i].name,pay],"f2c46d")
	g.play("victory")
	g.gr.gain("voss",60)
	for k in g.pe.P: g.pe.warm(k,4.0)
	over()
func gone(h):
	H.erase(h)
	if h.get("ng",false): return
	g.notify("%s has gone home. There was nothing left in its way."%h.nm,"ffb08a")
	over()
func over():
	if H.size()>0: return
	if wb>=2:
		turned+=1
		g.hud.big("The Recall is turned back")
		g.notify("Nobody has ever stopped one before. Every city you have works 4% harder for knowing it, and crews are signing on: eight more berths.","f2c46d")
		g.gr.changed()
	else: g.notify("The roads are quiet again. Some of your lamps are out, and they can be lit again.","ffb08a")
func line(h): return "Fighting in %s. %s of them left."%[Data.AREAS[int(h.to)].name,g.hud.nice(int(h.v))] if h.here else "Bound for %s, there in %s. Strength %s."%[Data.AREAS[int(h.to)].name,g.hud.mmss(h.t),g.hud.nice(int(h.v))]
