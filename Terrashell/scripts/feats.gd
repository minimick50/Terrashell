class_name Feats
extends RefCounted
# big jobs: three kinds of battle you choose to take on. offered under Missions, never forced on anybody
const KIND={
	convoy={n="The great convoy",btn="Set them moving",keep={r_cr=.02},kn="credits",
		t=["Five freighters are loaded for %s, and everybody with a gun between here and there has heard about it. They leave when you say so.","%s has been waiting a year for this cargo. There are five ships, forty families' savings, and one road."],
		win="They come in with their lamps lit and their horns going.",lose="Nothing comes in. People stand at the dock for a long time anyway."},
	siege={n="Hold %s",btn="Stand and hold",keep={cityhp=.03},kn="bubble strength",
		t=["They've sent a letter, which is new. It says they'll have %s by tonight, and would we mind leaving the lamps on. You could empty it, or you could be there when they come.","Scouts count four waves of them, all pointed at %s. The people there have been asked to leave. They've put the kettle on."],
		win="The last of them turns round. Somebody in there is ringing a bell.",lose="The lamps go out, one street at a time. It can be relit. It'll take longer to forget."},
	yard={n="The hidden yard",btn="Send them in",keep={dmg=.02},kn="ship damage",
		t=["A survey crew came home very quiet. There's a Dominion yard half built out past %s, with the lights off. It isn't finished. It will be.","Something out past %s has been buying every rivet on the market. It's a yard, it's red, and there's a fleet's worth of keels in it."],
		win="It comes apart along the seams, the way unfinished things do.",lose="By the time you get there it's folded up and gone. All that's left is a very tidy patch of nothing."}}
var g
var offer=null
var on=null
var next=1500.0
var done={convoy=0,siege=0,yard=0}
var lost=0
var ot=0.0
func reset():
	offer=null
	on=null
	next=1500.0
	done={convoy=0,siege=0,yard=0}
	lost=0
	ot=0.0
func dump():
	return {nx=next if on==null else 60.0,dn=done,ls=lost}
func undump(d):
	reset()
	if d.is_empty():
		return
	next=d.nx
	lost=int(d.ls)
	for k in d.dn:
		done[k]=int(d.dn[k])
func total():
	return done.convoy+done.siege+done.yard
func gifts():
	var o={}
	for k in KIND:
		for f in KIND[k].keep:
			o[f]=o.get(f,0.0)+KIND[k].keep[f]*mini(5,done[k])
	return o
func budget():
	# how much to send: what you can field, but never less than this galaxy would throw at you. the Wayfarer explores, so she isn't counted
	var me=g.hud.strength(g.wd.fleet().filter(func(s): return not s.cls in Data.CIV and s.drone==null and s.cls!="scout"))
	var rec=float(Gates.REC[clampi(g.tier_(),1,6)])
	return maxf(me*.5,rec*.35)*[.75,1.0,1.15,1.3][g.diff]
func prize(k):
	# paid by how far you have got, not by where the job happens to be
	var t=1
	for q in Data.GAL:
		if g.gal_known(q.i):
			t=maxi(t,int(q.t))
	var P=Data.PAY[t]
	var c=pow(Data.COST[t],.7)*g.pace
	return {convoy={cr=int(1500*P*c),food=int(120*P)},siege={cr=int(1000*P*c),rp=int(160*P)},yard={cr=int(700*P*c),hull=int(260*P*c),circuits=int(60*P*c)}}[k]
func make(k=""):
	# find somewhere for one of these to happen
	if k=="":
		k=["convoy","siege","yard"].pick_random()
	var L=g.wd.live().filter(func(i): return g.wd.hub(i)!=null and not g.wd.hub(i).dead)
	if L.is_empty():
		return
	var O={k=k,i=randi()%2,a=0,c=-1,to=0,nm=""}
	var o=g.cur
	match k:
		"convoy":
			var far_=L.filter(func(i): return i!=0 and g.wd.route(0,i)!=null and g.wd.route(0,i).size()<=3)
			if far_.size()>0:
				O.to=far_.pick_random()
				O.c=g.wd.hub(O.to).id
				O.nm=g.wd.hub(O.to).title
			else:
				var f=g.factions.pick_random()
				O.c=int(f.cities[0])
				O.nm=f.name
		"siege":
			# only somewhere that has a city to stand in front of
			var M=[]
			L.shuffle()
			if g.view in L and randf()<.6:
				L.push_front(g.view)
			for i in L:
				g.wd.enter(i)
				M=g.mine().filter(func(c): return not c.dead and c.kind!="home")
				O.a=i
				if not M.is_empty():
					break
			g.wd.enter(o)
			if M.is_empty():
				return
			var c=M.pick_random()
			O.c=c.id
			O.nm=c.title if c.title!=Data.CITY[c.kind].name else "the %s near %s"%[c.title,g.wd.hub(O.a).title]
		"yard":
			O.a=g.view if g.view in L and randf()<.6 else L.pick_random()
			O.nm=g.wd.hub(O.a).title
	offer=O
	ot=720.0
func title(O):
	return KIND[O.k].n%O.nm if "%s" in KIND[O.k].n else KIND[O.k].n
func text(O):
	return KIND[O.k].t[O.i]%O.nm
func take():
	if offer==null or on!=null or g.gt.f!=null:
		return
	var O=offer
	offer=null
	on=O
	on.t=0.0
	on.wave=0
	on.nx=6.0
	on.v=budget()
	var o=g.cur
	match O.k:
		"convoy":
			g.wd.enter(0)
			var h=g.wd.hub(0)
			on.s=[]
			on.home=0
			for i in 5:
				var s=g.add_ship("freighter" if i%2==0 or g.tier_()<3 else "hauler",0,h.position+Vector3((i-2)*9.0,8,h.radius()+14+absf(i-2)*5.0))
				s.title="Convoy ship"
				s.duty={k="feat"}
				s.maxhp*=2.6+1.6*g.tier_()
				s.hp=s.maxhp
				s.spdk*=.8
				on.s.append(s)
			var d=g.wd.city(on.c)
			if on.to==0:
				for s in on.s:
					s.order="move"
					s.goal=d.position+(s.position-d.position).normalized()*(d.radius()+8.0)
			else:
				g.wd.send(on.s,on.to,d.position+Vector3(0,3,d.radius()+9))
		"siege":
			# time to bring the ships over, if they're somewhere else
			var F=g.wd.fleet().filter(func(s): return g.warship(s))
			on.nx=30.0 if F.filter(func(s): return s.ar==on.a).size()*2>=F.size() else 90.0
			g.alert_p=g.wd.city(on.c).position
			g.alert_t=g.T
			g.alert_a=on.a
		"yard":
			g.wd.enter(on.a)
			var h=g.wd.hub(on.a)
			var p=null
			for tr in 80:
				var b=randf()*TAU
				var q=h.position+Vector3(cos(b),randf_range(-.12,.12),sin(b))*randf_range(300,420)
				if g.cities.any(func(c): return c.position.distance_to(q)<90.0) or g.portals.any(func(x): return x.pos.distance_to(q)<110.0):
					continue
				p=q
				break
			if p==null:
				p=h.position+Vector3(340,20,0)
			var c=g.add_city("nemesis",p,1,1)
			c.title="Hidden yard"
			c.maxhp=300.0+on.v*.28
			c.hp=c.maxhp
			on.c=c.id
			on.p=p
			on.T=420.0
			crowd(on.v*.75,p,1,null,p)
	g.wd.enter(o)
	g.hud.big(title(on))
	g.notify("%s. %s"%[title(on),{convoy="Stay with them.",siege="They'll be here in %s, so get your warships there."%("half a minute" if on.nx<60.0 else "a minute and a half"),yard="You have seven minutes before it packs up and goes."}[on.k]],"f2c46d")
	g.play("alert")
func crowd(v,p,side,tg,home):
	# as many ships as that strength buys, the big ones first
	var W=[]
	var VAL=Rival.VAL
	var k=1.0+.13*(g.tier_()-1)
	for i in 3:
		var share=v*[.4,.6,1.0][i]
		var cl=["cruiser","frigate","corvette"][i]
		while share>=VAL[cl]*k and W.size()<14:
			share-=VAL[cl]*k
			v-=VAL[cl]*k
			W.append(cl)
	if W.is_empty():
		W.append("corvette")
	for i in W.size():
		var c=W[i]
		if side==2 and randf()<.4:
			c={cruiser=["cruiser","monitor"],frigate=["frigate","destroyer"],corvette=["dart","lancer"]}[c].pick_random()
		var s=g.add_ship(c,side,p+Vector3(randf_range(-26,26),randf_range(-9,9),randf_range(-26,26)))
		if side==1:
			s.title="Dominion "+Data.SHIP[c].name.to_lower()
		s.home=home if home!=null else s.position
		if tg!=null:
			s.order="raid"
			s.guard=tg
			s.goal=tg.position
			s.fl=g.T+150.0
		else:
			s.local=true
		s.set_meta("feat",1)
func from_(p,d):
	var b=randf()*TAU
	return p+Vector3(cos(b),randf_range(-.15,.2),sin(b)).normalized()*d
func tick(dt):
	if on==null:
		if offer!=null:
			ot-=dt
			var c=g.wd.city(offer.c) if offer.c>=0 else null
			if ot<=0.0 or (offer.k=="siege" and (c==null or c.dead)):
				offer=null
				next=randf_range(200,400)
			return
		next-=dt
		if next>0.0 or g.total_bubbles()<5 or g.wd.fleet().filter(func(s): return g.warship(s)).size()<2:
			return
		make()
		if offer==null:
			next=60.0
			return
		g.quiet("A big job has come up: %s. See Missions."%title(offer).to_lower(),"f2c46d",true)
		g.hud.toast("A big job has come up. See Missions.","f2c46d")
		return
	on.t+=dt
	on.nx-=dt
	var o=g.cur
	call("do_"+on.k,dt)
	g.wd.enter(o)
func alive():
	return on.s.filter(func(s): return is_instance_valid(s) and s.hp>0)
func do_convoy(_dt):
	var L=alive()
	var d=g.wd.city(on.c)
	for s in L:
		if d!=null and s.ar==on.to and s.position.distance_to(d.position)<d.radius()+24.0:
			on.home+=1
			g.wd.enter(s.ar)
			g.gone(s)
			s.hp=0.0
			s.queue_free()
			g.quiet("A convoy ship is in: %d so far."%on.home,"8fd07a")
		elif s.order=="idle" and s.way.is_empty() and d!=null:
			# nudged off course
			if s.ar==on.to:
				s.order="move"
				s.goal=d.position+(s.position-d.position).normalized()*(d.radius()+8.0)
			else:
				g.wd.send([s],on.to,d.position+Vector3(0,3,d.radius()+9))
	L=alive()
	if L.is_empty() or d==null or on.t>900.0:
		return finish(on.home>0)
	if on.nx<=0.0 and on.wave<4+int(on.to>0)*2:
		on.wave+=1
		on.nx=24.0
		var s=L[0]
		g.wd.enter(s.ar)
		var ahead=(s.goal-s.position).normalized() if s.goal!=null else Vector3.FORWARD
		crowd(on.v*(.2+.05*on.wave),s.position+ahead*95.0+Vector3(randf_range(-50,50),randf_range(-15,15),randf_range(-50,50)),2,L.pick_random(),null)
		g.alert_p=s.position
		g.alert_t=g.T
		g.alert_a=s.ar
		if on.wave==1:
			g.notify("They've found the convoy.","ff9a7a")
		g.play("alert")
func do_siege(_dt):
	var c=g.wd.city(on.c)
	if c==null or c.dead or c.hp<=0:
		return finish(false)
	g.wd.enter(on.a)
	for s in g.ships:
		if s.has_meta("feat") and s.side==2 and s.order=="flee" and s.hp<s.maxhp*.36:
			# broken, and running for it. he isn't coming back
			s.remove_meta("feat")
			s.local=true
			s.fl=minf(s.fl,g.T+25.0)
	var F=g.ships.filter(func(s): return s.has_meta("feat") and s.hp>0)
	for s in F:
		if s.order=="idle" and s.tgt==null:
			s.order="raid"
			s.guard=c
			s.goal=c.position
	if on.wave>=4 and F.is_empty():
		return finish(true)
	if on.t>540.0:
		return finish(true)
	if on.wave<4 and (on.nx<=0.0 or (on.wave>0 and F.is_empty() and on.nx>6.0)):
		if on.nx>6.0:
			# beaten early: a breath, and then the next
			on.nx=6.0
			return
		on.wave+=1
		on.nx=52.0
		var p=from_(c.position,190.0)
		crowd(on.v*[.45,.65,.85,1.1][on.wave-1],p,2,c,null)
		if on.wave==4:
			var q=g.spawn_sig(p,c)
			if q!=null:
				q.set_meta("feat",1)
		g.alert_p=c.position
		g.alert_t=g.T
		g.alert_a=on.a
		g.hud.ping(p,Color(1,.4,.3))
		g.notify("Wave %d of 4 is coming in on %s."%[on.wave,on.nm],"ff9a7a")
		g.play("alert")
func do_yard(_dt):
	g.wd.enter(on.a)
	var c=null
	for x in g.cities:
		if x.id==on.c:
			c=x
	if c==null or c.hp<=0:
		return finish(true)
	if on.t>on.T:
		g.cities.erase(c)
		if g.cur==g.view:
			g.ring(c.position,30.0)
		c.queue_free()
		return finish(false)
	if on.nx<=0.0:
		# it goes on building while you're thinking about it
		on.nx=75.0
		if g.ships.filter(func(s): return s.has_meta("feat") and s.hp>0).size()<16:
			crowd(on.v*.08,c.position,1,null,c.position)
func finish(ok):
	var k=on.k
	var K=KIND[k]
	var J=on
	on=null
	next=randf_range(420,700)*lerpf(1.0,g.pace,.5)
	for i in g.wd.live():
		g.wd.enter(i)
		for s in g.ships:
			if s.has_meta("feat"):
				s.remove_meta("feat")
				s.order="flee"
				s.local=true
				s.tgt=null
				s.fl=g.T+30.0
				s.goal=s.position.normalized()*460.0 if s.position.length()>1.0 else Vector3(460,0,0)
				if s.side==1:
					s.hp=minf(s.hp,s.maxhp*.3)
	if not ok:
		lost+=1
		g.notify(K.lose,"ff9a7a")
		g.play("click")
		return
	var share=1.0
	if k=="convoy":
		share=J.home/5.0
	done[k]+=1
	var p=prize(k)
	var a=[]
	for r in p:
		var x=int(p[r]*share)
		g.res[r]=g.res.get(r,0.0)+x
		a.append("+%d %s"%[x,Data.RNAME[r].to_lower()])
	g.hud.big("Well held" if k=="siege" else "All home" if k=="convoy" and J.home==5 else "Done")
	g.notify("%s%s %s."%[K.win," %d of 5 made it."%J.home if k=="convoy" else "",", ".join(a)],"f2c46d")
	g.hg.found(g.hg.roll(clampi(g.tier_()+1,1,6),.45,true),"For the big job")
	if k=="convoy" and J.to==0:
		for f in g.factions:
			if int(f.cities[0])==J.c:
				f.rel=minf(100.0,f.rel+18.0)
	for s in g.wd.fleet():
		if g.warship(s):
			g.yd.earn(s,.8)
	g.gr.gain("voss",25)
	g.gr.changed()
	g.play("victory")
func where():
	# somewhere for Show me to go
	if on==null:
		return null
	if on.k=="convoy":
		var L=alive()
		return [L[0].ar,L[0].position,L[0]] if L.size()>0 else null
	var c=g.wd.city(on.c) if on.k=="siege" else null
	if on.k=="yard":
		return [on.a,on.p,null]
	return [on.a,c.position,c] if c!=null else null
func show():
	var w=where()
	if w==null:
		return
	if w[2] is Ship:
		return g.focus(w[2],110.0)
	g.wd.look(w[0])
	g.follow=null
	g.ct_g=w[1]
	g.cd_g=150.0
func words():
	if on==null:
		return ""
	match on.k:
		"convoy":
			return "Convoy: %d on the road, %d home"%[alive().size(),on.home]
		"siege":
			return ("Holding %s: wave %d of 4"%[on.nm,on.wave] if on.wave>0 else "They reach %s in %d"%[on.nm,ceili(maxf(0.0,on.nx))])
		"yard":
			return "The hidden yard: %s left"%g.hud.mmss(maxf(0.0,on.T-on.t))
	return ""

