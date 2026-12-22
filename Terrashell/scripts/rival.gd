class_name Rival
extends RefCounted
# the Crimson Dominion: one other person with the same idea as you, at the other end of the map
const WHO="Castellan Vey"
const AT=[0,34,74,118,170,235]
const PW=[[0,400],[20,1500],[45,3800],[80,9000],[120,19000],[170,37000],[235,66000],[330,110000]]
const CL=["cruiser","frigate","corvette","fighter"]
const ALT={cruiser=["cruiser","cruiser","monitor"],frigate=["frigate","destroyer"],corvette=["corvette","lancer","dart"],fighter=["fighter"]}
const VAL={cruiser=2990.0,frigate=1060.0,corvette=390.0,fighter=70.0,flagship=8700.0}
var g
var P=0.0
var held={}
var rel=0.0
var stage=0
var met=false
var going=null
var wave=0
var next=0.0
var target=-1
var t=0.0
var at=-1
var here:
	get:
		return at>=0
	set(v):
		if not v:
			at=-1
var strength_=0.0
var beaten=0
var posts={}
var post_t=0.0
var scout_t=0.0
var buy_t=150.0
var truce=0.0
var over=""
var log_=[]
func reset():
	P=0.0
	held={13:0.0}
	rel=0.0
	stage=0
	met=false
	going=null
	wave=0
	next=2700.0
	target=-1
	t=0.0
	at=-1
	strength_=0.0
	beaten=0
	posts={}
	post_t=0.0
	scout_t=1500.0
	buy_t=600.0
	truce=0.0
	over=""
	log_=[]
func dump():
	return {P=P,held=held,rel=rel,stage=stage,met=met,going=going,w=wave,nx=next,tg=target,t=t,h=at,s=strength_,b=beaten,po=posts_(),pt=post_t,st=scout_t,bt=buy_t,tr=truce,ov=over,lg=log_}
func posts_():
	var o={}
	for i in posts:
		o[i]={left=posts[i].left,n=posts[i].n}
		if posts[i].has("pos"):
			o[i].pos=posts[i].pos
	return o
func undump(d):
	if not d.has("P"):
		return
	P=d.P
	held={}
	for k in d.held:
		held[int(k)]=d.held[k]
	rel=d.rel
	stage=int(d.stage)
	met=d.met
	going=d.going
	if going!=null:
		going.a=int(going.a)
		going.b=int(going.b)
	wave=int(d.w)
	next=d.nx
	target=int(d.tg)
	t=d.t
	at=int(d.h) if not d.h is bool else -1
	strength_=d.s
	beaten=int(d.b)
	posts={}
	for k in d.po:
		posts[int(k)]=d.po[k]
	post_t=d.pt
	scout_t=d.st
	buy_t=d.bt
	truce=d.tr
	over=d.ov
	log_=d.lg
func awake():
	return over=="" and stage>=3
func alive():
	return over==""
func pace():
	return [.72,1.0,1.18,1.38][g.diff]/g.pace
func power():
	for i in range(1,PW.size()):
		if P<PW[i][0]:
			return lerpf(PW[i-1][1],PW[i][1],(P-PW[i-1][0])/float(PW[i][0]-PW[i-1][0]))
	return PW[-1][1]*(1.0+(P-330.0)*.002)
func bubbles(i):
	return clampi(2+int((P-held.get(i,P))/9.0),2,9) if held.has(i) else 0
func total():
	var n=0
	for i in held:
		n+=bubbles(i)
	return n
func mine_(i):
	return g.areas[i].won
func tick(dt):
	if at>=0:
		var o=g.cur
		g.wd.enter(at)
		hunt(dt)
		g.wd.enter(o)
	if over!="":
		return
	# it lives or dies by what it holds. losing ground slows it down
	var want=1.0+float(AT.filter(func(x): return P>=x).size()-1)
	P+=dt/60.0*pace()*(.62+.38*min(1.3,held.size()/max(1.0,want)))*(1.06 if rel>30 else 1.0)
	truce=max(0.0,truce-dt)
	stages()
	gates(dt)
	market(dt)
	scouts(dt)
	waves(dt)
	outposts(dt)
func tell(s,c="ff9a7a",loud=true):
	log_.push_front({t=g.T,s=s})
	if log_.size()>30:
		log_.pop_back()
	if loud:
		g.notify(s,c)
	else:
		g.quiet(s,c)
func stages():
	if stage==0 and P>7:
		stage=1
		tell("Freighter crews say lights are coming on at the far end of the map.","ffb08a",false)
	if stage==1 and P>17:
		stage=2
		g.bd.add("event",LETTER,g.seat(),900.0)
		g.quiet("A letter has come from a very long way off. See Missions.","ffb08a",true)
	if stage==2 and P>30:
		stage=3
		tell("They call themselves the Crimson Dominion. They want what you want, and they've started at the other end.","ff9a7a")
		g.known_nem=true
		g.hud.refresh()
	if not met:
		if reach().size()>0:
			met=true
		if met:
			g.hud.big("Two sets of lamps")
			tell("Your land and the Dominion's now share a gate. Expect company.","ff7a5c")
			g.play("alert")
			next=min(next,420.0)
			post_t=520.0
const LETTER={id="vey1",who="vey",h="A letter from the far end",t="It's handwritten, in red. \"I'm told there is another lamp at your end. I'm so pleased. There'll be room for both of us, I expect, for a while. Castellan Vey.\"",o=[{l="Write back warmly",fx={vrel=12},r="You send a drawing of Emberhold. A drawing of something larger comes back."},{l="Ask what \"for a while\" means",fx={vrel=-2,rp=12},r="The reply is one line. \"You'll see. So will I.\""},{l="Don't answer",fx={vrel=-6},r="A second letter arrives. It just says: \"Noted.\""}]}
func name_(i):
	return Data.AREAS[i].name
func gates(dt):
	if going!=null:
		going.left-=dt*pace()
		if going.left>0:
			return
		var k=Gates.key(going.a,going.b)
		var a=going.a
		var b=going.b
		going=null
		if not g.gt.st.get(k,{}).get("dead",false):
			g.gt.st[k]={dead=true,by=1}
			tell("The Dominion has beaten %s and opened the gate to %s."%[Gates.INFO[Gates.kind(a,b)][0],name_(b)],"ff9a7a",stage>=2)
			for i in [a,b]:
				if g.wd.has(i):
					take_gate(i,a,b,k)
		if not mine_(b) and not held.has(b):
			held[b]=P
		g.hud.refresh()
		return
	var n=held.size()-1
	var pool=[]
	for i in held.keys():
		for e in Gates.edges():
			if not i in e:
				continue
			var o=e[1] if e[0]==i else e[0]
			if held.has(o):
				continue
			if g.gt.opened(i,o):
				if Data.lane(i,o):
					continue
				if not mine_(o) and not g.free:
					held[o]=P
					tell("The Dominion has settled in %s."%name_(o),"ff9a7a",stage>=2)
				continue
			pool.append([i,o])
	if pool.is_empty():
		return
	var opened=0
	for k in g.gt.st:
		if int(g.gt.st[k].by)>0:
			opened+=1
	var need=AT[mini(5,1+mini(opened,n))]+maxi(0,opened-5)*28.0
	if P<need:
		return
	# it prefers empty land, and it doesn't come straight at you until it has some
	pool.sort_custom(func(a,b): return (9 if mine_(a[1]) else 0)+(4 if a[1]==0 else 0)+Data.AREAS[a[1]].t*.5<(9 if mine_(b[1]) else 0)+(4 if b[1]==0 else 0)+Data.AREAS[b[1]].t*.5)
	var q=pool[mini(pool.size()-1,randi()%2)] if pool.size()>1 and not mine_(pool[1][1]) else pool[0]
	if q[1]==0 and P<190:
		return
	going={a=q[0],b=q[1],left=240.0}
	tell("The Dominion is fighting for the gate between %s and %s."%[name_(q[0]),name_(q[1])],"ffb08a",met)
func take_gate(i,a,b,k):
	var o=g.cur
	g.wd.enter(i)
	var sl=g.gt.for_gate(b if i==a else a)
	if sl!=null:
		for s in sl.parts:
			if g.valid(s):
				g.gone(s)
				s.queue_free()
		g.gt.sleepers.erase(sl)
		if g.gt.f==sl:
			g.gt.f=null
		g.gt.wake_body("fort",k,Gates.step(a,b),sl.c,sl.p)
	g.wd.enter(o)
func market(dt):
	# it shops where you shop
	buy_t-=dt
	if buy_t>0 or stage<2:
		return
	buy_t=randf_range(170,300)
	var k=["metal","circuits","hull","ammo","crystal"][randi()%5]
	g.eco.push(k,260.0+P*9.0*g.eco.depth())
	g.eco.news.append({k=k,m=1.0+min(.55,.12+P*.003),s="Somebody a long way off is buying %s by the shipload."%Data.RNAME[k].to_lower(),t=190.0})
func scouts(dt):
	if stage<2 or truce>0:
		return
	scout_t-=dt
	if scout_t>0:
		return
	scout_t=randf_range(700,1050)*g.pace
	if g.gt.f!=null:
		return
	var own=g.wd.live().filter(func(i): return mine_(i))
	if own.is_empty():
		return
	var o=g.cur
	g.wd.enter(own.pick_random())
	spy()
	g.wd.enter(o)
func spy():
	var M=g.mine()
	if M.is_empty():
		return
	var a=randf()*TAU
	var s=g.add_ship("corvette",1,Vector3(cos(a),.12,sin(a))*230.0*Data.SP)
	s.title="Dominion scout"
	s.order="scout"
	s.home=s.position
	s.goal=M.pick_random().position+Vector3(0,26,0)
	s.fl=g.T+110.0
	power_up(s)
	s.loot=g.hg.roll(g.hg.drop_tier(),.1) if randf()<.5 else null
	g.quiet("A red ship is having a look at you.","ffb08a")
func power_up(s):
	var k=1.0+.12*(g.tier_()-1)+min(1.2,P*.0045)
	s.maxhp*=k
	s.hp=s.maxhp
	s.maxsh*=k
	s.sh=s.maxsh
	s.dmgk=1.0+(k-1.0)*.8
# ---- waves: seldom, announced, and sized to what it can spare
func reach():
	var o=[]
	for i in held:
		for e in Gates.edges():
			if not i in e:
				continue
			var q=e[1] if e[0]==i else e[0]
			if mine_(q) and g.gt.opened(i,q) and not held.has(q) and not q in o:
				o.append(q)
	return o
func guard_of(i):
	return g.areas[i].pow+g.areas[i].n*150.0*Data.PAY[Data.AREAS[i].t]
func waves(dt):
	if here:
		return
	if target>=0:
		t-=dt
		if t<=0:
			land()
		return
	if stage<3 or here or truce>0:
		return
	next-=dt
	if next>0:
		return
	var R=reach().filter(func(i): return g.wd.has(i))
	var far=R.is_empty()
	if far:
		R=g.wd.live().filter(func(i): return mine_(i))
	if R.is_empty():
		return
	R.sort_custom(func(a,b): return guard_of(a)<guard_of(b))
	target=R[0] if randf()<.5 else R.pick_random()
	wave+=1
	next=randf_range(900,1320)*g.pace*(1.35 if far else 1.0)*(1.4 if rel>25 else 1.0)
	strength_=power()*(randf_range(.10,.16) if far else randf_range(.26,.42))*(1.2 if posts.values().any(func(p): return p.left<=0) else 1.0)
	t=170.0
	tell("A Dominion fleet is %son its way to %s. Strength about %d. It arrives in %d seconds."%["slipping past the gates, " if far else "",name_(target),strength_,t],"ff7a5c")
	g.play("alert")
	g.hud.ring_tab()
func land():
	var i=target
	var o=g.cur
	g.wd.enter(i)
	spawn(strength_)
	at=i
	g.wd.enter(o)
	tell("The Dominion fleet is in %s."%name_(i),"ff7a5c")
	g.play("alert")
func ships_():
	return g.ships.filter(func(s): return s.side==1 and s.boss==null and s.order!="scout" and not s.local)
func hush_ships():
	return ships_()
func spawn(v):
	var a=randf()*TAU
	var gate=g.portals.filter(func(q): return held.has(q.to) and g.gt.opened(g.cur,q.to))
	var o=gate[0].pos if gate.size()>0 else Vector3(cos(a),.12,sin(a))*250.0*Data.SP
	g.alert_p=o
	g.alert_t=g.T
	g.alert_a=g.cur
	var n=0
	var k=1.0+.12*(g.tier_()-1)+min(1.2,P*.0045)
	if v>26000:
		one("flagship",o,n)
		n+=1
		v-=VAL.flagship*k
	var left=v
	for i in 4:
		var share=left*[.45,.5,.6,1.0][i]
		while share>=VAL[CL[i]]*k and n<36:
			one(CL[i],o,n)
			n+=1
			share-=VAL[CL[i]]*k
			left-=VAL[CL[i]]*k
	if n==0:
		one("corvette",o,0)
	var W=ships_()
	W.sort_custom(func(x,y): return x.size()>y.size())
	var L=W[0] if W.size() else null
	for i in range(1,W.size()):
		if W[i].size()<L.size()*.7:
			W[i].order="guard"
			W[i].guard=L
			W[i].off=g.formation(i,W.size(),W[i])*1.1+Vector3(0,3,8)
func one(k0,o,n):
	var k=ALT[k0].pick_random() if ALT.has(k0) else k0
	var s=g.add_ship(k,1,o+Vector3(randf_range(-26,26),randf_range(-9,9),randf_range(-26,26)))
	s.title="Dominion "+Data.SHIP[k].name.to_lower().replace("fighter wing (3)","fighter")
	power_up(s)
	if randf()<.12 and k!="fighter":
		s.loot=g.hg.roll(g.hg.drop_tier(),.12)
	send(s)
	return s
func send(s):
	var m=g.mine().filter(func(c): return c.hp>0)
	if m.is_empty():
		return
	m.sort_custom(func(a,b): return a.position.distance_to(s.position)<b.position.distance_to(s.position))
	var q=m[randi()%min(4,m.size())]
	s.order="raid"
	s.guard=q
	s.goal=q.position
func hunt(_dt):
	if ships_().is_empty():
		repelled()
		return
	if g.mine().is_empty() or g.mine().all(func(c): return c.dead):
		overrun()
		return
	if fmod(g.T,6.0)<_dt:
		for s in ships_():
			if s.order=="idle" or s.guard==null or not is_instance_valid(s.guard) or s.guard.hp<=0:
				send(s)
func overrun():
	# a place with every lamp out is theirs now. you can come back for it
	var i=g.cur
	if i==0:
		return
	for c in g.mine():
		g.cities.erase(c)
		c.queue_free()
	for l in g.links.duplicate():
		if l.a.owner_id==0 or l.b.owner_id==0:
			l.node.queue_free()
			g.links.erase(l)
	g.tram_data=[]
	g.areas[i].won=false
	g.areas[i].uq=0.0
	held[i]=P
	at=-1
	target=-1
	for s in ships_():
		s.local=true
		s.order="idle"
		s.home=s.position
	settle()
	g.hud.big(name_(i)+" is lost")
	tell("%s belongs to the Dominion now. Beat them there and you can settle it again."%name_(i),"ff7a5c")
	g.play("alert")
	g.gr.changed()
func repelled():
	at=-1
	target=-1
	beaten+=1
	P=max(0.0,P-1.6)
	g.hud.big("They've had enough")
	tell("The Dominion fleet is broken. That will cost them.","f2c46d")
	g.play("victory")
	g.gr.gain("voss",16)
# ---- outposts: the slow way in
func outposts(dt):
	for i in posts:
		var p=posts[i]
		if p.left<=0:
			continue
		p.left-=dt
		if p.has("b") and g.valid(p.b.s):
			for q in p.b.parts:
				if g.valid(q):
					q.mi.scale=Vector3.ONE*Data.SS*q.vis*(.45+.55*(1.0-clampf(p.left/420.0,0,1)))
		if p.left<=0:
			p.left=0.0
			tell("The Dominion's outpost in %s is finished. It's taking a quarter of what you make there."%name_(i),"ff7a5c")
			g.play("alert")
	if not met or truce>0:
		return
	post_t-=dt
	if post_t>0:
		return
	post_t=randf_range(1000,1500)*g.pace
	var R=reach().filter(func(i): return not posts.has(i))
	if R.is_empty() or posts.size()>=2:
		return
	var i=R.pick_random()
	posts[i]={left=420.0,n=clampi(1+int(P/55.0),1,5)}
	tell("The Dominion is building an outpost in %s. You have about seven minutes before it's finished."%name_(i),"ff7a5c")
	g.play("alert")
	g.hud.ring_tab()
	post_in(i)
func post_in(i):
	if not g.wd.has(i):
		return
	var o=g.cur
	g.wd.enter(i)
	show_post()
	g.wd.enter(o)
func show_post():
	var q=posts[g.cur]
	if not q.has("pos"):
		var gate=g.portals.filter(func(x): return held.has(x.to))
		var d=gate[0].pos.normalized() if gate.size()>0 else Vector3(1,0,0)
		q.pos=g.v3(d*150.0+Vector3(0,14,0))
	var c=Vector3(q.pos[0],q.pos[1],q.pos[2])
	var b=g.gt.wake_body("post","",maxi(1,int(q.n)-1),c,null)
	q.b=b
	var k=.45
	b.dps*=.8
	for s in b.parts:
		s.maxhp*=k
		s.hp=s.maxhp
	b.full*=k
	for i in 2+int(q.n):
		var s=g.add_ship("corvette" if i%3 else "frigate" if q.n>2 else "corvette",1,c+Vector3(randf_range(-22,22),randf_range(-6,9),randf_range(-22,22)))
		s.home=s.position
		s.local=true
		power_up(s)
func post_down(p):
	var n=posts[g.cur].n if posts.has(g.cur) else 1
	posts.erase(g.cur)
	P=max(0.0,P-4.0)
	rel-=6
	g.sv.add(p,"cruiser",Vector3.ZERO,1,[g.hg.roll(clampi(int(n),1,5),.2,true)])
	g.hud.big("Not on your land")
	tell("The outpost is gone. That has set them back.","f2c46d")
	g.play("victory")
	g.gr.gain("voss",25)
func tax(i):
	return .75 if posts.has(i) and posts[i].left<=0 else 1.0
# ---- meeting it on its own ground
func settle():
	# you've walked into land it holds
	if not held.has(g.cur) or over!="":
		return
	var r=RandomNumberGenerator.new()
	r.seed=randi()
	var q=g.portals.filter(func(x): return held.has(x.to))
	var d=q[0].pos.normalized() if q.size()>0 else Vector3(cos(1.0),0,sin(1.0))
	var c0=null
	if g.cur==13:
		g.gt.wake_body("throne","",5 if P<250 else 6,d*-230.0+Vector3(0,20,0),null)
		d=-d
		if g.vy.duel():
			tell("One ship has come out in front of the Throne with its lamps lit. It's the Red Argument. She's waiting.","ffb08a")
	for i in mini(6,bubbles(g.cur)):
		var p=d*190.0*Data.SP+Vector3(0,r.randf_range(-20,30)*Data.SP,0) if c0==null else g.spot(c0 if i<4 else g.nem_cities()[1],38.0)
		if p==null:
			continue
		var c=g.add_city("nemesis",p,1,1+int(g.tier_()>3))
		c.title="Dominion "+["Seat","Yard","Spire","Forge","Garden","Watch"][i]
		if c0==null:
			c0=c
		else:
			c.parent_i=c0.id
			g.add_link(c0,c)
	var v=power()*(.55 if g.cur==13 else .22)
	var k=1.0+.12*(g.tier_()-1)+min(1.2,P*.0045)
	var n=0
	for i in 4:
		var sh=v*[.4,.3,.2,.1][i]
		while sh>=VAL[CL[i]]*k and n<22 and c0:
			var s=g.add_ship(ALT[CL[i]].pick_random(),1,c0.position+Vector3(r.randf_range(-40,40),r.randf_range(-8,14),r.randf_range(-40,40)))
			s.home=s.position
			s.local=true
			power_up(s)
			sh-=VAL[CL[i]]*k
			n+=1
func lost_ground():
	# the last of its bubbles here has gone out
	if not held.has(g.cur) or g.cur==13:
		return
	held.erase(g.cur)
	P=max(0.0,P-9.0)
	rel-=12
	g.hud.big(name_(g.cur)+" is yours")
	tell("The Dominion has been pushed out of %s."%name_(g.cur),"f2c46d")
	g.play("victory")
func fallen():
	over="fallen"
	here=false
	target=-1
	posts={}
	g.won=true
	tell("The Throne is dark. It's over.","f2c46d")
	g.hud.big("The throne falls")
	g.play("victory")
	g.ev={e=g.throne_choice(),c=g.seat(),done=""}
	g.hud.show_panel("")
	g.hud.show_event()
# ---- talking
func mood_():
	return "would like to be friends" if rel>60 else "polite" if rel>25 else "watching you" if rel>-15 else "annoyed" if rel>-45 else "finished with you"
func why(a):
	match a:
		"gift":
			return "" if g.res.cr>=gift() else "Not enough credits."
		"trade":
			return "Already agreed." if g.stats_.get("vtrade",0) else "They want to like you more first (20)." if rel<20 else ""
		"truce":
			return "There's a truce for another %s."%g.hud.mmss(truce) if truce>0 else "They see no reason to (30, or beat two of their fleets)." if rel<30 and beaten<2 else ""
		"peace":
			return "You haven't met yet." if not met else "They'd need to trust you (70)." if rel<70 else "They'd want you to hold five areas first." if g.eco.won_n()<5 else ""
	return ""
func gift():
	return int(snappedf(220*(1.0+g.total_bubbles()/10.0),10))
func act(a):
	if why(a)!="":
		return g.notify(why(a),"ff9a7a")
	match a:
		"gift":
			g.res.cr-=gift()
			rel=min(100.0,rel+9)
			P+=.6
			g.notify("%s sends back a lamp. It's a very good lamp."%WHO,"8fd07a")
		"trade":
			g.stats_.vtrade=1
			rel+=6
			g.notify("A trade agreement with the Dominion. Income for you, and for them.","8fd07a")
		"truce":
			truce=1200.0*g.pace
			rel+=4
			target=-1
			g.notify("Twenty quiet minutes, signed in red.","8fd07a")
		"peace":
			over="peace"
			here=false
			target=-1
			posts={}
			g.won=true
			g.eco.ending="peace"
			for s in ships_():
				s.side=3
				s.order="move"
				s.goal=s.position.normalized()*460.0
			g.hud.big("One map")
			tell("You and %s hang a lamp at the gate where you met. Nobody will ever have to fight for it again."%WHO,"f2c46d")
			g.play("victory")
			g.save()
			g.hud.epilogue()
	g.hud.refresh()
func line():
	if over=="peace":
		return "The Dominion are your neighbours now."
	if over=="fallen":
		return ""
	if here:
		return "A Dominion fleet is in this area. %d ships left."%ships_().size()
	if target>=0:
		return "A Dominion fleet reaches %s in %s. Strength %d, guarded by %d."%[name_(target),g.hud.mmss(t),strength_,guard_of(target)]
	if going!=null and stage>=3:
		return "They are fighting for the gate to %s."%name_(going.b)
	if truce>0:
		return "Truce. %s left."%g.hud.mmss(truce)
	return ""

