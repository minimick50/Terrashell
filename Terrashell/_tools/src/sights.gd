class_name Sights
extends RefCounted
# Strange places to find. Nine kinds, each a story told in pieces across the empire.
var g
var found={}          # "area:slot" -> which of the two things you did there
var nodes=[]
var at_=-1
var sum={}
const HERE=[["v_light","v_market"],["v_train","v_chapel"],["v_chapel","v_tree"],["v_whale","v_light"],["v_hand","v_ring"],["v_market","v_train"],["v_tree","v_market"],["v_ring","v_hand"],["v_whale","v_ring"],["v_chapel","v_train"],["v_market","v_tree"],["v_hand","v_whale"],["v_ring","v_light"],["v_light","v_tree"]]
const LIFE=["v_light","v_hand","v_whale","v_market","v_chapel","v_train","v_tree"]   # people and trees only live under glass
const SCALE={v_light=.9,v_hand=1.5,v_whale=1.3,v_ring=1.5,v_market=.8,v_clock=1.4,v_chapel=.9,v_train=.95,v_tree=1.0}
const KIND={
	v_light={set="The Lamplighters",did="Three lighthouses, one keeper. Every lamp you own burns a little truer.",gift={r_energy=.05,sensor=.1},o=[["Mend the lamp",{sensor=.05}],["Invite the keeper to supper",{mood=1.0}]],n=["A lighthouse","Another lighthouse","The third lighthouse","The fourth lighthouse"],t=["A lighthouse, a very long way from any sea. The lamp is lit. The stairs have been swept this morning.","It's the same lighthouse. Same cracked step, same kettle. The keeper says he's never moved.","This one is dark until you arrive. Then the lamp comes on, and the other two answer it.","There shouldn't be a fourth. The keeper is here too, and he's very glad of the company."]},
	v_hand={set="The Giant",did="That's a hand, a hand and a hand. Nobody wants to do the sum.",gift={cityhp=.10,build=-.04},o=[["Polish the stone",{mood=1.0}],["Measure it properly",{r_rp=.02}]],n=["A stone hand","The other hand","A third hand"],t=["A stone hand holding a lamp. Somebody has built a shed in the palm and rents it out.","The left one, going by the thumb. It's holding its lamp a little higher, as if it had heard something.","Also a left. Orin has gone to lie down."]},
	v_whale={set="The Long Swim",did="Laid end to end, they were all going the same way. You've started to see where.",gift={r_water=.05,speed=.03},o=[["Leave the bones alone",{mood=1.0}],["Ask the people living in it",{r_food=.02}]],n=["Bones","More bones","The last of them"],t=["The bones of something enormous. A few families have strung lanterns along the spine and call it Vertebra Street.","Another one, facing the same way. The lanterns here are older than the first lot's grandmothers.","This one is smaller, and it's facing back."]},
	v_ring={set="The Broken Wheel",did="Three halves of one city. You have the keys to all of it, for what it's worth.",gift={r_metal=.05,salvage=.08},o=[["Strip what's loose",{r_metal=.02}],["Put the names on a wall",{mood=1.0}]],n=["Half a wheel","The other half","A spare half","The last piece"],t=["Half a wheel that used to be a city. The lights on the far side come on at six every evening.","It's the other half. The lights come on at six here as well, and somebody in both halves waves.","There were only ever two halves. This one has your address on the door.","The bit with the controls. Somebody has kept the seats warm."]},
	v_market={set="The Moving Market",did="You're a regular now. They keep your chair.",gift={r_cr=.05,out=.03},o=[["Buy something you don't need",{r_cr=.02}],["Try the soup",{mood=1.0}]],n=["Forty boats and a fire","The market again","The market, waiting for you","The market, moving on"],t=["Forty boats tied together round a fire. You can buy rope, teeth, weather, and a very good soup.","The same forty boats. They say they haven't seen you before, and charge you the regular's price.","They've saved you a seat. The soup is named after you and tastes of engine.","They're packing up as you arrive. They wait, because you're a regular."]},
	v_clock={set="The Timekeepers",did="All three agree. It is exactly now.",gift={r_rp=.05,build=-.04},o=[["Wind it",{build=-.02}],["Write down what it says",{r_rp=.02}]],n=["A clock","A clock that disagrees","The clock that's right"],t=["It has been keeping time for something. It isn't for us, and it's running late.","This one is four minutes ahead of the last. The man who winds it says that's the other one's fault.","It stopped the moment you came in sight. It looks relieved."]},
	v_chapel={set="The Congregation",did="They sang it all the way through this time.",gift={mood=4.0,hull=.03},o=[["Sit at the back",{mood=1.0}],["Dig out the door",{r_water=.02}]],n=["A frozen chapel","The choir stalls","The last verse"],t=["Frozen in the middle of a service. The doors are open, the candles are still going, and nobody has sat down.","The same hymn, the same page. They're one verse further on.","They've reached the last verse and they're holding the note. They've been waiting for somebody to come in."]},
	v_train={set="The 6.15",did="You have a season ticket. It's stamped for a date that hasn't been agreed yet.",gift={out=.03,r_cr=.04},o=[["Wait on the platform",{mood=1.0}],["Check the timetable",{r_cr=.02}]],n=["The 6.15","The 6.15, earlier","The 6.15, at last"],t=["A train on a piece of track that doesn't go anywhere. The people on the platform say it's only a little late.","It's the same train, and they've only just started waiting. One of them recognises you.","It pulls in as you get there. It's 6.15. Everyone's very polite about it."]},
	v_tree={set="The Orchard",did="Four trees. There was an orchard here once, or there's going to be.",gift={r_food=.06,mood=3.0},o=[["Take a cutting home",{r_food=.02}],["Climb it",{mood=1.0}]],n=["A tree","A second tree","A third tree","The last tree"],t=["Nobody planted it. Somebody has put houses in it all the same.","An apple, from the taste. There's a swing, and the rope is new.","This one has a door in the trunk. It leads to the other side of the trunk.","It's tiny, up close, when you think how far you've come. It has exactly one apple on it."]}}

func chapter(i,j):
	# which piece of the story this one is
	var k=HERE[i][j]
	var n=0
	for a in HERE.size():
		for b in 2:
			if a==i and b==j:
				return n
			if HERE[a][b]==k:
				n+=1
	return n

func spot(i,j):
	var r=RandomNumberGenerator.new()
	r.seed=i*313+j*71+5
	var a=r.randf()*TAU
	for tr in 40:
		a=r.randf()*TAU
		var d=r.randf_range(150,215)*Data.SP
		var p=Vector3(cos(a)*d,r.randf_range(26,74)*Data.SP*(1 if r.randf()<.5 else -1),sin(a)*d)
		var ok=true
		for q in g.wd.W[i].portals if g.wd.W.has(i) and i!=g.cur else g.portals:
			if q.pos.distance_to(p)<70.0*Data.SP:
				ok=false
		if j==1 and p.distance_to(spot(i,0))<120.0*Data.SP:
			ok=false
		if ok:
			return p
	return Vector3(cos(a)*190.0,50.0,sin(a)*190.0)*Data.SP

func clear():
	for q in nodes:
		if is_instance_valid(q.n):
			q.n.queue_free()
	nodes=[]
	at_=-1

func put():
	clear()
	at_=g.view
	for j in 2:
		var k=HERE[at_][j]
		var n=MeshInstance3D.new()
		n.mesh=City.mesh(k+"_0")
		var m=City.city_mat()
		m.set_shader_parameter("tscale",.16)
		m.set_shader_parameter("gain",.95)
		m.set_shader_parameter("glow",1.1)
		City.skin(n,m)
		City.figures(n,n.mesh.get_meta("info",{}),at_*31+j,SCALE[k])
		n.position=spot(at_,j)
		n.scale=Vector3.ONE*SCALE[k]
		City.twin(n,k)
		n.rotation.y=randf()*TAU
		g.net.add_child(n)
		if k in LIFE: City.glass_on(n,n.mesh.get_aabb())
		nodes.append({n=n,j=j,k=k,p=n.position,r=13.0*SCALE[k]})

func key(q):
	return "%d:%d"%[at_,q.j]

func known(q):
	return found.has(key(q))

func name_of(q):
	return KIND[q.k].n[chapter(at_,q.j)] if known(q) else "Something out there"

func tick(_dt):
	if g.cur!=g.view:
		return
	if g.view>=HERE.size():
		if nodes.size()>0: clear()
		return
	if at_!=g.view or nodes.is_empty() or not is_instance_valid(nodes[0].n):
		put()
	for q in nodes:
		if known(q) or g.bd.items.any(func(x): return x.e.get("sight","")==key(q)):
			continue
		for s in g.ships:
			if s.side==0 and s.drone==null and s.position.distance_to(q.p)<q.r+20.0:
				met(q)
				break

func view(cp):
	for q in nodes:
		if is_instance_valid(q.n):
			q.n.mesh=City.mesh(q.k+("_0" if cp.distance_to(q.p)<190.0*Data.SP else "_1"))

# who each place belongs to, and what it can do for you
const WHO={v_hand="the Wake",v_whale="the Wake",v_ring="the Unmended",v_market="the Moving Market"}
var allies={}         # "area:slot" of Unmended you helped
var stock={}          # market stock by place
var met_t={}
func met(q):
	var K=KIND[q.k]
	var c=chapter(at_,q.j)
	var o=[]
	for i in 2:
		o.append({l=K.o[i][0],fx={},r="",sight=i})
	var k_=key(q); var T=int(Data.AREAS[at_].t)
	match q.k:
		"v_ring":
			# the Unmended shoot first. you can fight them off, or help them mend what they've forgotten how to
			if not allies.has(k_): defenders(q)
			o=[{l="Help them rebuild",c={metal=int(500*Data.PAY[T]),hull=int(160*Data.PAY[T]),circuits=int(60*Data.PAY[T])},fx={},r="",sight=0},{l="Leave them to it",fx={},r="",sight=1}]
		"v_market":
			o=[{l="See what they're selling",fx={},r="",sight=0,shop=k_},{l="Buy the soup",c={cr=int(40*Data.PAY[T])},fx={},r="",sight=1}]
		"v_hand","v_whale":
			o=[{l="Trade crystal for something old",c={crystal=int(160*Data.PAY[T])},fx={},r="",sight=0},{l="Leave an offering",c={food=int(120*Data.PAY[T])},fx={},r="",sight=1}]
		"v_chapel":
			o[0].l="Search the vestry"; o[1].l="Sit at the back"
	var e={id="sight",h=K.n[c],t=K.t[c],o=o,sight=key(q)}
	var it=g.bd.add("report",e,g.seat(),99999.0)
	# show it there and then, unless something else is already open
	if g.ev==null and g.pilot==null: g.bd.open(it.id)
	g.quiet("%s. %s Missions has the rest."%[K.n[c],K.t[c].split(". ")[0]+"."],"ffd9a0",true)
	g.hud.toast("You've found something: %s."%K.n[c].to_lower(),"ffd9a0")
	g.play("research")

func defenders(q):
	var n=2+mini(3,int(Data.AREAS[at_].t)); for i in n: var s=g.add_ship("corvette" if i%2 else "frigate",2,q.p+Vector3(randf_range(-20,20),randf_range(4,12),randf_range(-20,20))); s.title="Unmended"; s.mi.material_override=Gates.glassy() if false else s.mi.material_override; s.order="attack"
	g.notify("The Unmended don't know who you are, and don't want to. They're shooting.","ff9a7a")
func shop_of(k_):
	# their stock changes every visit after a day away
	var day=int(g.T/1440.0); if stock.has(k_) and stock[k_].day==day: return stock[k_]
	var a=int(k_.split(":")[0]); var T=clampi(int(Data.AREAS[a].t)+1,1,6); var L=[]
	for i in 4: var p=g.hg.roll(T,.25); L.append({p=p,c={cr=int(260*pow(1.7,p.t)*(1.0+.5*p.q))}})
	for r in ["crystal","circuits","hull","ammo"]: if randf()<.6: L.append({r=r,n=int(80*Data.PAY[T]),c={cr=int(80*Data.PAY[T]*Data.PRICE.get(r,4.0)*.8)}})
	stock[k_]={day=day,L=L}; return stock[k_]
func buy(k_,i):
	var it=shop_of(k_).L[i]; if not g.can(it.c): return
	g.pay(it.c); if it.has("p"): g.hg.found(it.p,"Bought at the market")
	else: g.res[it.r]+=it.n
	shop_of(k_).L.remove_at(i); g.play("click")
func choose(k,i):
	# what you did there stays done
	found[k]=i
	var a_=k.split(":"); var kd_=HERE[int(a_[0])][int(a_[1])]; var T_=clampi(int(Data.AREAS[int(a_[0])].t)+1,1,6)
	match kd_:
		"v_ring": if i==0: allies[k]=true; g.hg.found(g.hg.roll(T_,.4),"The Unmended remember you"); for s in g.ships: if s.side==2 and s.title=="Unmended": s.side=3; s.order="idle"
		"v_market": if i==0: g.hud.shop=k; g.hud.show_panel("market_boats")
		"v_hand","v_whale": if i==0: g.hg.found(g.hg.relic(["lock","choir","rib","unheard","cathedral"].pick_random(),T_),"The Wake")
		"v_chapel": if i==0: g.hg.found(g.hg.roll(T_,.6,true),"Hidden in the vestry")
	var a=k.split(":")
	var kd=HERE[int(a[0])][int(a[1])]
	var had=count(kd)
	var K=KIND[kd]
	var all=K.n.size()
	g.gr.recount()
	var pay=int(60*Data.PAY[clampi(int(Data.AREAS[int(a[0])].at[0]),0,5)]) if Data.AREAS[int(a[0])].has("at") else 60
	# something you can see straight away, as well as the lasting change
	var rk="cr"
	for f in [K.o[i][1],K.gift]:
		for x in f: if x.begins_with("r_") and rk=="cr": rk=x.substr(2)
	var got=int(pay*(2.5 if rk!="cr" else 4.0)); var rp_=int(pay*.6)
	g.res[rk]=g.res.get(rk,0.0)+got; g.res.rp+=rp_
	var say="You bring back %d %s and %d research. Every place: %s."%[got,Data.RNAME.get(rk,rk).to_lower(),rp_,g.gr.fx_text(K.o[i][1])]
	if had>=all:
		g.notify("%s is complete. %s"%[K.set,K.did],"ffd9a0")
		g.play("victory")
		say+=" And for finding all of them: %s."%g.gr.fx_text(K.gift)
	else:
		say+=" There are %d more like it somewhere."%(all-had)
	return say

func count(kd):
	var n=0
	for k in found:
		var a=k.split(":")
		if HERE[int(a[0])][int(a[1])]==kd:
			n+=1
	return n

func recount():
	sum={}
	for k in found:
		var a=k.split(":")
		var fx=KIND[HERE[int(a[0])][int(a[1])]].o[int(found[k])][1]
		for x in fx:
			sum[x]=sum.get(x,0.0)+fx[x]
	for kd in KIND:
		if count(kd)>=KIND[kd].n.size():
			for x in KIND[kd].gift:
				sum[x]=sum.get(x,0.0)+KIND[kd].gift[x]
	return sum

func pick(mp):
	for q in nodes:
		if not g.cam.is_position_behind(q.p) and g.cam.unproject_position(q.p).distance_to(mp)<30.0:
			return q
	return null
