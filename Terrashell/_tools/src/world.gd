class_name World
extends RefCounted
# one empire, and only part of it awake. W holds the places that are running: their cities, ships and roads, all at once.
# Z holds the ones asleep, as plain records with no models: they go on earning, and they wake when something happens there.
# which ones stay awake is up to two settings: how many places with your warships in them, and how long any other goes on running.
# the rest of the game always works on "the current area": enter(i) says which one that is
const KEYS=["cities","ships","signals","links","portals","deps","junk","hulks","rings","balls","tram_data","bolts","net","scen","sig_t","party","nest_t","local_rate","sv","gt","fa","rd2","rx","said"]
var g
var W={}
var acc={}
var Z={}              # asleep: {s=its record, t=when it dozed off, c=cities, h=ships, party, nest, sig, dug}
var seen={}           # when each place was last looked at, or last had something going on
var went={}           # when you were last there yourself
var zt=0.0
var nuid=1
var trip={}
var turn=0
func reset():
	raid_at=0.0
	for i in W:
		if is_instance_valid(W[i].net): W[i].net.queue_free()
	W={}
	acc={}
	Z={}
	seen={}
	went={}
	nuid=1
	trip={}
	make(0)
	load_(0)
	g.view=0
func make(i):
	var n=Node3D.new()
	g.add_child(n)
	var w={cities=[],ships=[],signals=[],links=[],portals=[],deps=[],junk=[],hulks=[],rings=[],balls=[],tram_data=[],bolts=[],net=n,scen=[],sig_t=200.0,party=240.0,nest_t=500.0,local_rate={},said=[]}
	w.sv=Salvage.new()
	w.gt=Gates.new()
	w.fa=Fauna.new()
	w.rd2=Roads.new()
	w.rx=Rocks.new()
	for k in ["sv","gt","fa","rd2","rx"]: w[k].g=g
	W[i]=w
	acc[i]=randf()*.2
	seen[i]=g.T
	if not went.has(i): went[i]=g.T
func load_(i):
	var w=W[i]
	for k in KEYS: g.set(k,w[k])
	g.cur=i
func store():
	if not W.has(g.cur): return
	var w=W[g.cur]
	for k in KEYS: w[k]=g.get(k)
func enter(i):
	if i==g.cur: return
	if Z.has(i): wake(i)
	if not W.has(i): return
	store()
	load_(i)
func live(): return W.keys()
func has(i): return W.has(i) or Z.has(i)
func opened(): return W.size()+Z.size()
func all(): return W.keys()+Z.keys()
# ---- sleeping and waking
func keep_n(): return int(g.op.v.keep_n)
func keep_t(): return float(g.op.v.keep_t)*60.0
func always(): return float(g.op.v.keep_t)>=30.0
var raid_at=0.0      # in a large empire raids on the places you aren't looking at come one at a time
func many(): return W.size()+Z.size()>8
func raid_gap(): return [170.0,130.0,105.0,85.0][g.diff] if many() else 0.0
func nap(i,t):
	# somebody only had to look in: it can go back to sleep in a moment
	if W.has(i) and i!=g.view and i!=0: seen[i]=g.T-keep_t()+t
var dq=[]             # sleeping places whose turn it is
func dreams(n):
	while n>0 and dq.size()>0:
		var i=dq.pop_front()
		n-=1
		if not Z.has(i): continue
		dream(i,float(Z[i].get("ec",.5)))
		Z[i].ec=0.0
func rest(dt,later=false):
	# who is awake, who should be, and what the sleepers are doing
	# a share of them each time, longest waiting first, so they never all do their sums in the same picture
	var due_=Z.keys().filter(func(i): return float(Z[i].get("ec",0.0))+dt>=10.0)
	var most=maxi(2,ceili(Z.size()*dt/8.0))
	if due_.size()>most:
		due_.sort_custom(func(x,y): return Z[x].ec>Z[y].ec)
		due_.resize(most)
	for i in Z.keys():
		var z=Z[i]
		var a=g.areas[i]
		if route(i,0)!=null: a.sup=maxf(float(a.get("sup",0.0)),g.T+330.0)
		a.fed=supplied(i)
		z.ec=float(z.get("ec",0.0))+dt
		z.party-=dt
		z.nest-=dt
		if z.party<=0.0 and int(a.n)>=3 and (g.T<raid_at or (many() and not g.fn.exposed(i) and randf()<.8)):
			# well inside your lines, or there's trouble enough elsewhere: their own guns see to it
			z.party=randf_range(280,460)
		elif z.party<=0.0 and int(a.n)>=3:
			raid_at=g.T+raid_gap()
			# raiders are at the door: that has to be seen to properly
			wake(i)
			W[i].party=0.0
			seen[i]=g.T-keep_t()+45.0
	for i in due_: if not i in dq: dq.append(i)
	if not later: dreams(9999)
	zt-=dt
	if zt>0.0 or always(): return
	zt=2.0
	went[g.view]=g.T
	seen[g.view]=g.T
	store()
	var garrison=[]
	for i in W.keys():
		if i==0 or i==g.view or i==g.cur: continue
		if busy(i):
			seen[i]=maxf(seen[i],g.T-maxf(0.0,keep_t()-30.0))
			continue
		if W[i].ships.any(func(s): return is_instance_valid(s) and s.side==0 and s.drone==null and not s.cls in Data.CIV): garrison.append(i)
	garrison.sort_custom(func(a,b): return went[a]>went[b])
	var held=garrison.slice(0,keep_n())
	for i in W.keys():
		if i==0 or i==g.view or i==g.cur or i in held or busy(i): continue
		if g.T-float(seen[i])<keep_t(): continue
		doze(i)
		return        # one at a time, so it never costs a visible moment
func busy(i):
	# somewhere that has to be watched: a fight, a guardian, a ship on an errand, something being built
	var w=W[i]
	if w.gt.f!=null or g.rv.at==i or (g.pilot!=null and is_instance_valid(g.pilot) and g.pilot.ar==i): return true
	if g.fn.on!=null and int(g.fn.on.i)==i and g.fn.on.here: return true
	if g.bj.on!=null and (int(g.bj.on.a)==i or int(g.bj.on.get("to",-1))==i): return true
	if g.sg.here!=null and int(g.sg.here.a)==i: return true
	if g.sg.sky!=null and int(g.sg.sky.a)==i: return true
	if g.sg.fest!=null:
		for c in w.cities: if c.id==int(g.sg.fest.c): return true
	for s in w.ships:
		if not is_instance_valid(s) or s.hp<=0: continue
		if s.sel or s.has_meta("feat"): return true
		if s.side in [1,2] and s.order=="raid": return true
		if s.side!=0 or s.drone!=null: continue
		if s.duty.get("k","") in ["colony","feat"] or (s.way.size()>0 and not s.cls in Data.FREIGHT): return true
		if s.duty.is_empty() and s.cls in Data.FREIGHT: continue
		if s.duty.is_empty() and not s.cls in Data.CIV and s.order in ["move","attack","survey","repair"]: return true
	for c in w.cities:
		if c.owner_id==0 and (c.queue.size()>0 or c.fix>0 or c.rep or g.T-c.hit_at<20.0): return true
	for q in g.bd.items:
		for c in w.cities: if c.id==int(q.c): return true
	return false
func doze(i):
	# write the place down, then put its models away
	if not W.has(i) or i==g.view: return
	var o=g.cur
	if o==i: o=g.view
	enter(i)
	sums(i)
	for s in g.ships:
		if is_instance_valid(s) and s.side==0: s.set_meta("uid",s.get_meta("uid",newid()))
	for s in g.ships.duplicate(): if is_instance_valid(s) and s.side==0 and s.hp>0 and s.cls in Data.FREIGHT and s.duty.is_empty(): g.tr.leave(s,i)
	var d=g.snap(g.ships.filter(func(s): return is_instance_valid(s) and s.hp>0))
	var z={s=d,t=g.T,party=g.party,nest=g.nest_t,sig=g.sig_t,dug={}}
	for k in W[i].get("dug",{}): z.dug[k]=W[i].dug[k][0]/maxf(60.0,g.T-float(W[i].dug[k][1]))*.8
	# convoys to and from here start afresh when somebody is about
	for j in W:
		for s in (g.ships if j==i else W[j].ships).duplicate():
			if is_instance_valid(s) and s.duty.get("k","")=="convoy" and (int(s.duty.a)==i or int(s.duty.b)==i):
				(g.ships if j==i else W[j].ships).erase(s)
				g.tr.drop(int(s.duty.a if s.duty.out else s.duty.b),s.duty.get("cg",{}))
				s.queue_free()
	store()
	var n=W[i].net
	W[i].sv.clear()
	W[i].gt.clear()
	W[i].fa.clear()
	enter(o)
	W.erase(i)
	acc.erase(i)
	n.queue_free()
	lay(i,z)
	nets()
func lay(i,z):
	z.c=z.s.c.map(func(e): return Mem.of_city(e,i))
	z.h=z.s.s.map(func(e): return Mem.of_ship(e,i))
	Z[i]=z
	for c in z.c: g.nid=maxi(g.nid,c.id+1)
	for h in z.h: nuid=maxi(nuid,h.uid+1)
func newid():
	nuid+=1
	return nuid-1
func wake(i):
	if not Z.has(i): return
	var z=Z[i]
	Z.erase(i)
	var o=g.cur
	make(i)
	store()
	load_(i)
	g.unsnap(z.s)
	g.party=maxf(1.0,z.party)
	g.nest_t=maxf(1.0,z.nest)
	g.sig_t=maxf(1.0,z.sig-(g.T-float(z.t)))
	g.areas[i].seen=true
	g.areas[i].gr=g.gr.area_fx()
	for c in g.cities: if c.owner_id==0: g.apply_city(c)
	g.wr.wake(i)
	g.fn.sweep()
	if g.rv.posts.has(i): g.rv.show_post()
	sums(i)
	store()
	seen[i]=g.T
	load_(o)
	nets()
func real(x)->Variant:
	# the thing itself, waking its place if it has to
	if not x is Mem: return x
	var i=x.ar
	wake(i)
	store()
	if not W.has(i): return null
	for q in (W[i].cities if x.city_ else W[i].ships):
		if not is_instance_valid(q): continue
		if x.city_ and q.id==x.id: return q
		if not x.city_ and int(q.get_meta("uid",0))==x.uid and x.uid>0: return q
	return null
func books(i,f):
	# do something to a sleeping place on paper: everything that asks about "here" is answered from its record, and nobody wakes
	var z=Z[i]
	var o=g.cur
	store()
	var none={cities=z.c,ships=[],signals=[],links=[],portals=[],deps=[],junk=[],hulks=[],rings=[],balls=[],tram_data=[],bolts=[],net=null,scen=[],sig_t=0.0,party=0.0,nest_t=0.0,local_rate={},said=[]}
	for k in KEYS: if not none.has(k): none[k]=W[o][k]
	for k in KEYS: g.set(k,none[k])
	g.cur=i
	var r=f.call()
	load_(o)
	return r
func dream(i,dt):
	# a sleeping place goes on working: the same sums as ever, done on its record
	var z=Z[i]
	var r=books(i,func(): return g.area_econ(dt,true))
	for k in z.dug: r[k]+=z.dug[k]
	g.areas[i].rate=r
func dug(i,k,n):
	# what the miners here have landed, so it can carry on while the place sleeps
	if not W.has(i): return
	if not W[i].has("dug"): W[i].dug={}
	var q=W[i].dug.get(k)
	if q==null or g.T-float(q[1])>600.0: q=[0.0,g.T-60.0]
	q[0]+=n
	W[i].dug[k]=q
func dump(): 
	var o={}
	for i in Z: o[str(i)]={t=Z[i].t,party=Z[i].party,nest=Z[i].nest,sig=Z[i].sig,dug=Z[i].dug}
	return o
func fleet():
	# every ship of yours, wherever it is
	store()
	var o=[]
	for i in W:
		for s in W[i].ships:
			if is_instance_valid(s) and s.side==0: o.append(s)
	for i in Z: for s in Z[i].h: if s.side==0: o.append(s)
	for s in g.tr.away(): o.append(s)
	return o
func bubbles():
	store()
	var o=[]
	for i in W:
		for c in W[i].cities:
			if c.owner_id==0: o.append(c)
	for i in Z: for c in Z[i].c: if c.owner_id==0: o.append(c)
	return o
func capital()->Variant:
	store()
	for c in W[0].cities:
		if c.owner_id==0: return c
	for c in bubbles(): return c
	return null
func city(id)->Variant:
	store()
	for i in W:
		for c in W[i].cities:
			if c.id==id: return c
	for i in Z: for c in Z[i].c: if c.id==id: return c
	return null
func area_of(c):
	if c is Mem: return c.ar
	store()
	for i in W:
		if c is City and c in W[i].cities: return i
		if c is Ship and c in W[i].ships: return i
	return g.cur
func apply_all():
	var o=g.cur
	for i in W:
		enter(i)
		for s in g.ships: g.apply_ship(s)
	enter(o)
# ---- where things are
func off(i): return Data.off_of(i)
func near(a,b): return Data.same(a,b)
func nets():
	for j in W:
		var nd=W[j].net
		nd.visible=near(j,g.view)
		nd.position=off(j)-off(g.view) if near(j,g.view) else Vector3.ZERO
func look(i):
	# put another area on the screen
	if not has(i): return
	went[i]=g.T
	wake(i)
	seen[i]=g.T
	if i!=g.cur or i!=g.view:
		enter(i)
		g.view=i
		g.hud.floats=[]
	nets()
	g.theme()
	g.sel_city=g.seat()
	g.hov=null
	g.hud.sel_sig=null
	g.hud.refresh()
func nearest(p):
	var b=g.view
	var bd=p.length()
	for j in all():
		if j==g.view or not near(j,g.view): continue
		var d=p.distance_to(off(j)-off(g.view))*1.15
		if d<bd:
			bd=d
			b=j
	return b
func drift_view():
	# pan far enough and you are simply somewhere else
	if g.cd>9000.0: return
	var j=nearest(g.ct_g)
	if j==g.view: return
	var d=off(j)-off(g.view)
	g.ct-=d
	g.ct_g-=d
	look(j)
func go_look(i,d=170.0):
	if not has(i): return
	g.follow=null
	if g.pilot: g.leave_pilot()
	if i==g.view:
		g.ct_g=Vector3.ZERO
		g.cd_g=d
		return
	if near(i,g.view):
		g.ct_g=off(i)-off(g.view)
		g.cd_g=d
		g.cinematic=2.5
		return
	var t=1 if Data.same(i,g.view) else 2
	trip={to=i,ph=0,cd=Cosmos.VIEW[t+1]*.5,d=d}
	g.unlocked=maxi(g.unlocked,t+1)
	g.cinematic=9.0
func trip_tick(dt):
	if trip.is_empty(): return
	if trip.ph==0:
		g.cd_g=trip.cd
		g.cd=exp(lerpf(log(g.cd),log(trip.cd),1.0-exp(-dt*2.6)))
		if g.cd>trip.cd*.6:
			var a=g.cosmos.home.duplicate()
			look(trip.to)
			g.cosmos.slide={a=a,b=g.cosmos.home.duplicate(),t=0.0}
			g.ct=Vector3.ZERO
			g.ct_g=Vector3.ZERO
			trip.ph=1
	elif trip.ph==1:
		if g.cosmos.slide.is_empty():
			trip.ph=2
	else:
		g.cd_g=trip.d
		g.cd=exp(lerpf(log(g.cd),log(trip.d),1.0-exp(-dt*1.9)))
		if g.cd<trip.d*1.6:
			trip={}
			g.cinematic=0.0
# ---- opening a new part of the map
func open_area(i):
	if has(i): return
	var o=g.cur
	make(i)
	enter(i)
	g.areas[i].seen=true
	g.gen_area()
	store()
	enter(o)
	nets()
	g.unlocked=maxi(g.unlocked,int(Data.AREAS[i].at[0])+1)
	for e in Gates.edges():
		if i in e:
			var b=e[1] if e[0]==i else e[0]
			if has(b) and g.gt.opened(e[0],e[1]): quiet_gate(b,e[0],e[1])
func quiet_gate(i,a,b):
	# a gate beaten from one side is beaten from both
	var o=g.cur
	enter(i)
	var s=g.gt.for_gate(b if i==a else a)
	if s!=null:
		for q in s.parts:
			if g.valid(q):
				g.gone(q)
				q.queue_free()
		g.gt.sleepers.erase(s)
		if g.gt.f==s: g.gt.f=null
	enter(o)
func portal(i,to)->Variant:
	wake(i)
	var l=W[i].portals if i!=g.cur else g.portals
	for q in l:
		if q.to==to: return q
	return null
var rt_={}
var rt_t=-1.0
func tree(a):
	# every place that can be reached from a, and the step before it. good for this moment, or for a second while nothing has changed
	var now_=[W.size()+Z.size(),g.gt.beaten(),g.ind.cx.size(),g.rv.over,g.free,g.cw.stamp()]
	if absf(g.T-rt_t)>1.0 or rt_n!=now_:
		rt_={}
		rt_t=g.T
		rt_n=now_
	if rt_.has(a): return rt_[a]
	var from={a:-1}
	var q=[a]
	var n=0
	while n<q.size():
		var c=q[n]
		n+=1
		for o in Gates.beside(c):
			if from.has(o) or not has(o) or not g.gt.open(c,o): continue
			from[o]=c
			q.append(o)
		for o in g.cw.beside(c):
			if from.has(o) or not has(o): continue
			from[o]=c
			q.append(o)
	rt_[a]=from
	return from
var rt_n=[]
func route(a,b)->Variant:
	# over open gates only
	if a==b: return []
	if b==0 and a!=0:
		# nearly always it's the way home that's wanted, and one tree from home answers for everybody
		var h=tree(0)
		if not h.has(a): return null
		var o=[]
		var x=h[a]
		while x!=-1:
			o.append(x)
			x=h[x]
		return o
	var from=tree(a)
	if not from.has(b): return null
	var r=[b]
	while from[r[0]]!=a: r.push_front(from[r[0]])
	return r
func send(list,to,goal=null):
	var n=0
	for s_ in list:
		var s=real(s_)
		if not g.valid(s): continue
		var r=route(s.ar,to)
		if r==null: continue
		s.way=r
		s.fin=goal
		s.tgt=null
		s.guard=null
		s.sig=null
		s.wk=null
		s.order="move"
		var q=portal(s.ar,r[0]) if r.size() else null
		if q!=null: s.goal=q.pos
		elif r.size()>0 and g.cw.link(s.ar,r[0]): s.goal=g.cw.spot(s.ar)
		elif goal!=null:
			s.goal=goal
			s.home=goal
		n+=1
	if n==0 and list.size()>0: g.hud.toast("There's no open way there yet.","ff9a7a")
	return n
func travel(s):
	if g.cw.link(g.cur,s.way[0]):
		# the Lamp Road
		s.goal=g.cw.spot(g.cur)
		s.order="move"
		if s.position.distance_to(s.goal)<16.0+s.size()*.5: cross(s,s.way.pop_front())
		return
	var q=portal(g.cur,s.way[0])
	if q==null or not g.gt.open(g.cur,s.way[0]):
		s.way=[]
		s.order="idle"
		s.goal=null
		s.home=s.position
		return
	s.goal=q.pos
	s.order="move"
	if s.position.distance_to(q.pos)<13.0+s.size()*.5: cross(s,s.way.pop_front())
func cross(s,to):
	var a=g.cur
	if not has(to): return
	if Z.has(to) and s.cls in Data.FREIGHT and s.duty.is_empty(): return g.tr.afar(s,to)
	var dark_=Z.has(to)
	wake(to)
	var trade_=s.side==0 and (s.duty.get("k","")=="convoy" or s.cls in Data.FREIGHT)
	if (s.way.is_empty() or s.side!=0) and not trade_: seen[to]=g.T
	elif dark_: nap(to,30.0)      # only passing through. supply ships come and go all day, and must not keep anywhere awake
	var w=W[to]
	var q=portal(to,a)
	var p=q.pos if q!=null else g.cw.spot(to) if g.cw.link(a,to) else Vector3(-120,4,90)
	if a==g.view: g.ring(s.position,s.size()*1.4+3.0)
	g.gone(s)
	s.reparent(w.net,false)
	var inw=-p.normalized()
	var sd=Vector3(-inw.z,0,inw.x)
	s.position=p+inw*(15.0+s.size()*.6)+sd*randf_range(-9,9)+Vector3(0,randf_range(-4,4),0)
	s.vel=inw*6.0
	if absf(inw.y)<.95: s.quaternion=Basis.looking_at(-inw,Vector3.UP).get_rotation_quaternion()
	s.ar=to
	s.tgt=null
	s.guard=null
	s.shot=null
	if not s in w.ships: w.ships.append(s)
	if s.way.size()==0:
		s.goal=s.fin if s.fin!=null else p+inw*52.0+sd*randf_range(-16,16)
		s.home=s.goal
		s.order="move"
	else:
		var q2=portal(to,s.way[0])
		if q2!=null: s.goal=q2.pos
		elif g.cw.link(to,s.way[0]): s.goal=g.cw.spot(to)
	if to==g.view:
		g.ring(s.position,s.size()*1.4+3.0)
		if g.warship(s): g.rad.call_("home" if to==0 else "arrive",s)
# ---- the part of every area's clock that always runs
func others(dt):
	var o=g.cur
	for i in W:
		if i==g.view: continue
		acc[i]+=dt
	# a few places in each picture, carrying on from where the last one left off so that nobody is passed over. more of them when pictures are slow
	var done=0
	var ks=W.keys()
	var most=maxi(3,ceili(ks.size()*dt/.2))
	for j in ks.size():
		if done>=most: break
		turn=(turn+1)%ks.size()
		var i=ks[turn]
		if i==g.view or acc[i]<.2: continue
		done+=1
		var left=minf(acc[i],1.2)
		acc[i]=0.0
		enter(i)
		while left>0.0:
			# no bigger than this: with half-second steps a ship flies past where it's going, turns round, and never gets there
			g.area_step(minf(left,.25))
			left-=.25
	enter(o)
func slow(dt):
	rest(dt)
	slow_awake(dt)
func slow_awake(dt):
	var o=g.cur
	for i in W.keys():
		if not W.has(i): continue
		enter(i)
		if g.ships.any(func(s): return not is_instance_valid(s)):
			g.ships=g.ships.filter(func(s): return is_instance_valid(s))
			if g.has_meta("dbg"): print("PURGED a lost ship in area ",i)
		g.explore()
		g.raiders_ai(dt)
		g.new_signals(dt)
		g.rd2.tick(dt)
		g.rx.tick(dt)
		g.hg.local(dt)
		lanes(i,dt)
		sums(i)
	enter(o)
func sums(i):
	var a=g.areas[i]
	var M=g.mine()
	a.n=M.size()
	a.cap=g.cap_here()
	a.used=g.used_by(g.ships)
	a.hulls=g.ships.filter(func(s): return g.warship(s)).size()
	for c in M:
		for q in c.queue:
			a.used+=Data.SHIP[q.c].cap
			a.hulls+=int(Hangar.SLOTS.has(q.c))
	a.pow=0.0
	a.foe=0
	for s in g.ships:
		if s.side==0 and not s.cls in Data.CIV: a.pow+=s.maxhp+s.maxsh
		elif s.side in [1,2] and s.order=="raid": a.foe+=1
	if g.fn.wild(i) and not a.won: g.fn.garrison(i)
	a.hub=M.any(func(c): return c.kind=="home" and not c.dead)
# ---- outposts and the lanes that feed them
func hub(i)->Variant:
	if Z.has(i):
		for c in Z[i].c: if c.owner_id==0 and c.kind=="home": return c
		return null
	if not W.has(i): return null
	var l=W[i].cities if i!=g.cur else g.cities
	for c in l:
		if c.owner_id==0 and c.kind=="home": return c
	return null
func up(i):
	# the next place of yours on the way home, which is where its supplies come from
	return int(homeward().get(i,-1))
var hw_={}
var hw_t=-9.0
func homeward():
	# every place of yours, nearest home first, and the one that supplies it. a friend's town is passed through: they wave the convoys on, and nothing is stored there.
	# enemy ground is never on the way, however short the road would be. good for a second
	if absf(g.T-hw_t)<=1.0 and not hw_.is_empty(): return hw_
	hw_={}
	hw_t=g.T
	var via={0:0}
	var q=[0]
	var n=0
	while n<q.size():
		var c=q[n]
		n+=1
		for o in Gates.beside(c):
			if via.has(o) or not has(o) or not g.gt.open(c,o): continue
			if hub(o)!=null:
				via[o]=o
				hw_[o]=via[c]
			elif g.pe.holds(o)>0: via[o]=via[c]
			else: continue
			q.append(o)
	return hw_
func supplied(i): return i==0 or g.T<float(g.areas[i].get("sup",0.0))
func found_cost(i):
	var k=Data.COST[Data.AREAS[i].t]*g.pace
	var c={cr=int(420*k),metal=int(260*k),food=int(60*k),hull=int(40*k),glass=int(30*k)}
	var gk=Data.gal_of(i)
	if not Data.war or gk==0: return c
	# the further from home and the larger the empire, the more it takes to start again from nothing: and what the galaxies behind you are good at
	k*=1.0+g.fn.ground()/12.0
	c={cr=int(420*k),metal=int(260*k),food=int(60*k),hull=int(40*k),glass=int(30*k),parts=int(10*k)}
	if gk>=2: c.cloth=int(8*k)
	if gk>=3: c.instr=int(4*k)
	for q in range(1,gk):
		var nv=Data.NATIVE.get(Data.GAL[q].theme,"")
		if nv!="": c[nv]=int(5*k)
	for q in c: if q!="cr": c[q]=mini(c[q],int(g.ind.room.get(q,1e9)*.6))
	return c
func found_why(i):
	if not has(i): return "Its gate is still held." if Data.lanes(i).is_empty() or Gates.edges().any(func(e): return i in e and not Data.lane(e[0],e[1]) and has(e[1] if e[0]==i else e[0])) else "Nobody has seen that far yet. Settle the place beside it, or make friends of whoever lives there."
	if hub(i)!=null: return "You're already there."
	if g.pe.holds(i)>0: return "%s live here."%Peoples.WHO[g.pe.holds(i)].n
	if g.fn.garrison(i)>0.0: return "%s hold it. Clear them out first."%g.fn.who(i)
	if route(0,i)==null: return "There's no open way there."
	for s in fleet():
		if s.duty.get("k","")=="colony" and int(s.duty.to)==i: return "A colony ship is on its way."
	return ""
func found(i):
	var c=found_cost(i)
	if found_why(i)!="" or not g.can(c): return
	g.pay(c)
	var r=route(0,i)
	var from=0
	for a in r:
		if hub(a)!=null: from=a
	var o=g.cur
	enter(from)
	var h=hub(from)
	var s=g.add_ship("freighter",0,h.position+Vector3(0,4,h.radius()+10))
	s.title="Colony ship"
	s.duty={k="colony",to=i}
	s.maxhp*=4.0
	s.hp=s.maxhp
	s.vis=1.5
	s.mi.scale*=1.5
	store()
	enter(o)
	send([s],i,Vector3.ZERO)
	g.notify("A colony ship has left for %s. Keep her safe."%Data.AREAS[i].name,"f2c46d")
	g.play("build")
func settle(i,lv=1):
	# inflate the first bubble in a new place
	var o=g.cur
	enter(i)
	var h=g.add_city("home",Vector3.ZERO,0,lv)
	h.title=g.home_name(i)
	h.extra=false
	g.areas[i].won=true
	if g.fn.wild(i): g.nest_t=randf_range(100,260)      # a few of them got away
	g.areas[i].sup=g.T+420.0
	g.stats_.areas=g.stats_.get("areas",0)+1
	g.rebonus()
	for s in g.ships:
		if s.side==2: s.home=s.position
	store()
	enter(o)
	g.hud.big(Data.AREAS[i].name)
	g.notify("%s stands. %s is part of your empire."%[g.home_name(i),Data.AREAS[i].name],"f2c46d")
	g.play("work")
	g.gr.changed()
	if Data.big: g.fn.seen_from(i)
	g.gal_check()
func duty(s):
	match s.duty.k:
		"colony":
			var i=int(s.duty.to)
			if g.cur==i and s.position.length()<16.0:
				g.gone(s)
				s.hp=0.0
				s.queue_free()
				if hub(i)==null: settle(i)
				return true
			if s.way.is_empty() and s.order!="move": send([s],i,Vector3.ZERO)
		"convoy":
			var i=int(s.duty.a)
			var b=int(s.duty.b)
			var there=i if s.duty.out else b
			if g.cur==there:
				var h=hub(there)
				if h==null: return false
				var d=s.position.distance_to(h.position)-h.radius()
				if d<9.0:
					s.duty.wait=s.duty.get("wait",0.0)+.5
					s.goal=null
					if s.duty.wait<5.0: return false
					s.duty.wait=0.0
					# hand over what she brought, and load what the other end needs
					g.tr.drop(there,s.duty.get("cg",{}))
					var hn=g.tr.convoy_hold(i)
					s.duty.cg=g.tr.clear_out(i,hn) if s.duty.out else g.tr.fill(b,i,hn)
					if s.duty.out:
						if not supplied(i): g.quiet("Supplies have reached %s."%h.title,"8fd07a")
						g.areas[i].sup=g.T+330.0
					s.duty.out=not s.duty.out
				elif s.way.is_empty():
					s.order="move"
					s.goal=h.position+(s.position-h.position).normalized()*(h.radius()+5.0)
			if s.way.is_empty() and g.cur!=(i if s.duty.out else b):
				if send([s],i if s.duty.out else b,Vector3(0,3,0))==0: s.order="idle"
	return false
func lanes(i,dt):
	if i==0 or hub(i)==null: return
	var a=g.areas[i]
	if not a.has("sup"): a.sup=g.T+420.0
	var was=a.get("fed",true)
	a.fed=supplied(i)
	if was and not a.fed: g.notify("Supplies have stopped reaching %s. Everything there runs at half pace."%hub(i).title,"ff7a5c")
	a.ct=float(a.get("ct",20.0))-dt
	if a.ct>0: return
	a.ct=10.0
	for s in fleet():
		if s.duty.get("k","")=="convoy" and int(s.duty.a)==i: return
	var b=up(i)
	if b<0 or hub(b)==null: return
	if Z.has(b):
		# the next place along is asleep, so nobody needs to see the convoy make the trip
		a.sup=g.T+330.0
		return
	if a.get("cv",0)>0 and g.T<float(a.cv): return
	var o=g.cur
	enter(b)
	var h=hub(b)
	var s=g.add_ship("freighter",0,h.position+Vector3(randf_range(-6,6),4,h.radius()+8))
	s.title="Supply convoy"
	s.duty={k="convoy",a=i,b=b,out=true,cg=g.tr.fill(b,i,g.tr.convoy_hold(i))}
	s.maxhp*=1.0+.5*Data.AREAS[i].t
	s.hp=s.maxhp
	store()
	enter(o)
func convoy_lost(s):
	if s.duty.k=="feat": return g.quiet("A convoy ship is lost.","ff9a7a")
	if s.duty.k=="colony" and g.has_meta("dbg"): print("COLONY LOST in area ",g.cur," at ",s.position," foes ",g.ships.filter(func(q): return q.side!=0 and q.position.distance_to(s.position)<120.0).map(func(q): return q.title))
	if s.duty.k=="colony": return g.notify("The colony ship is lost, and everyone who wanted to live in %s."%Data.AREAS[int(s.duty.to)].name,"ff7a5c")
	var i=int(s.duty.a)
	g.areas[i].cv=g.T+90.0
	for k in s.duty.get("cg",{}): g.tr.lost+=float(s.duty.cg[k])*Data.PRICE[k]
	g.notify("The convoy to %s has been destroyed. Another will try in a minute and a half."%Data.AREAS[i].name,"ff9a7a")
# ---- one great work in every place, felt everywhere
func work_why(i):
	var h=hub(i)
	var p=Data.place(i)
	if p.get("nm","")=="": return "no"
	if float(g.areas[i].get("uq",0.0))>0: return "done"
	if h==null: return "Needs an outpost here first."
	if h.level<3: return "Needs %s at level 3."%h.title
	if not supplied(i): return "Needs supplies to be getting through."
	return ""
func work_cost(i):
	var k=Data.COST[Data.AREAS[i].t]*g.pace
	var o={}
	for q in Data.place(i).cost: o[q]=int(Data.place(i).cost[q]*k)
	return o
func work(i):
	var c=work_cost(i)
	if work_why(i)!="" or not g.can(c): return
	g.pay(c)
	g.areas[i].uq=.001
	g.play("build")
func works_tick(dt):
	for i in W:
		var u=float(g.areas[i].get("uq",0.0))
		if u<=0.0 or u>=1.0: continue
		u=minf(1.0,u+dt/150.0)
		g.areas[i].uq=u
		if u>=1.0:
			g.hud.big(Data.place(i).nm)
			g.notify("%s is finished. %s"%[Data.place(i).nm,Data.place(i).d],"f2c46d")
			g.play("work")
			g.gr.changed()
			var o=g.cur
			enter(i)
			show_work(i)
			enter(o)
func built(i): return float(g.areas[i].get("uq",0.0))>=1.0
func show_work(i):
	if not built(i) or g.net.has_node("uq"): return
	var p=Data.place(i)
	var n=MeshInstance3D.new()
	n.name="uq"
	n.mesh=City.mesh(p.get("mesh","p_bigring_0"))
	var m=City.city_mat()
	m.set_shader_parameter("tscale",.2)
	m.set_shader_parameter("glow",1.3)
	n.material_override=m
	n.position=Vector3(0,34,0)
	n.scale=Vector3.ONE*float(p.get("sc",2.0))
	n.set_meta("spin",.04)
	g.net.add_child(n)
	g.scen.append(n)
func place_for(cls):
	# the place whose great work lets you build this hull, if it needs one
	for i in Data.PLACE:
		if cls in Data.place(i).get("hulls",[]): return i
	return -1
