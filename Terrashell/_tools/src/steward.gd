class_name Steward
extends RefCounted
# stewards. nobody should have to press "build" a thousand times: say what a galaxy ought to be known for and how freely to spend, and its steward
# builds the cities, grows them, chooses their districts, puts buildings in all but the Home Cities and says what each place is for. you can still do any of it yourself
const CH={
	any={n="A bit of everything",d="Whatever the empire is shortest of.",ic="city",k=[],g=[]},
	forge={n="Forge country",d="Mines, furnaces and reactors. Ore, metal and energy +10% there.",ic="metal",k=["mining","foundry","energy"],g=["ore","metal","energy"]},
	harvest={n="The breadbasket",d="Farms and ice. Food, water and crystal +10% there.",ic="food",k=["farm","ice"],g=["food","water","crystal"]},
	arsenal={n="The arsenal",d="Shipyards and Citadels. Hull plates, ammunition and circuits +10% there.",ic="sword",k=["shipyard","military"],g=["hull","ammo","circuits"]},
	learn={n="The university",d="Laboratories and gardens. Research +10% there.",ic="research",k=["research","garden"],g=["rp"]},
	trade={n="The free market",d="Gardens and the goods people pay for. Credits +10% there.",ic="market",k=["garden","foundry"],g=["cr"]}}
const PURSE=[["Nobody","You build everything there yourself.",0.0,0.0,0],["Careful","Only spends what you'd hardly miss.",5.0,2.6,1],["Free hand","Builds as fast as the haulers can carry.",1.7,1.15,3]]
const NAMES=["Amabel Tuck","Horace Pennyfeather","Sister Quill","Old Mattock","Ledger Ruth"]
const LEAN={works=["mining","foundry"],granary=["farm","ice"],academy=["research"],market=["garden"],bastion=["military"]}
var g
var S={}              # galaxy -> {p purse, ch charter, nb built, ng grown, tt when next, i whose turn}
var t=0.0
var ct=45.0
func reset():
	S={}
	t=0.0
func dump(): return S
func undump(d):
	reset()
	if not d is Dictionary: return
	for k in d:
		S[int(k)]=d[k]
		for q in ["p","nb","ng","i"]: S[int(k)][q]=int(S[int(k)][q])
func has(k): return S.has(k) and S[k].p>0
func can(k): return Data.big and held(k).size()>=4
func held(k): return Data.GAL[k].areas.filter(func(i): return i<g.areas.size() and g.areas[i].won and g.wd.has(i))
func hire(k,p):
	if not S.has(k): S[k]={p=0,ch="any",nb=0,ng=0,tt=2.0,i=0}
	S[k].p=p
	S[k].tt=2.0
	g.play("good" if p>0 else "click")
func charter(k,c):
	if not S.has(k): hire(k,0)
	S[k].ch=c
	g.play("click")
func bonus(i,q):
	var k=Data.gal_of(i)
	return .10 if has(k) and q in CH[S[k].ch].g else 0.0
func line(k):
	var s=S[k]
	return "%s has built %d cities and grown %d since you asked."%[NAMES[k],s.nb,s.ng] if s.nb+s.ng>0 else "%s is looking at the maps."%NAMES[k]
func tick(dt):
	if S.is_empty(): return
	t-=dt
	if t>0.0: return
	t=1.0
	ct-=1.0
	if ct<=0.0:
		ct=45.0
		if g.gr.stale: g.gr.changed()
	for k in S:
		if S[k].p<=0: continue
		S[k].tt-=1.0
		if S[k].tt>0.0: continue
		var did=act(k)
		# the more places there are to see to, the quicker they get round them
		S[k].tt=clampf(30.0-held(k).size()*.6,9.0,26.0) if did else 14.0
		return      # one place in one moment, so it's never felt
func cities(i): return ((g.cities if i==g.cur else g.wd.W[i].cities) if g.wd.W.has(i) else g.wd.Z[i].c if g.wd.Z.has(i) else []).filter(func(c): return c.owner_id==0)
func wants(i):
	# whether there's anything to do in a place, worked out without waking it
	if int(g.areas[i].get("foe",0))>0 or not g.wd.supplied(i): return false
	if g.fn.open_role(i): return true
	var L=cities(i)
	var top=g.level_max()
	var waiting=0
	for c in L: if not c.need.is_empty(): waiting+=1
	if waiting>=PURSE[S[Data.gal_of(i)].p][4]: return false
	var h=0
	var n=0
	for c in L:
		if c.dead: return true
		if c.kind=="home": h+=(9+maxi(0,c.level-6)) if i==0 else 2+c.level+maxi(0,g.fn.rank(i)-1)
		elif not c.extra: n+=1
		if g.gr.dist_open(c): return true
	if n<h: return true
	if g.T>=float(S[Data.gal_of(i)].get("ft",0.0)) and L.any(bare): return true
	return L.any(func(c): return c.level<top and c.need.is_empty() and g.ind.grow_why(c)=="")
func colonise(k,s):
	# somewhere the enemy has been cleared out of, and nobody has moved in yet
	for i in Data.GAL[k].areas:
		if not g.wd.has(i) or g.safe(i) or g.wd.found_why(i)!="" or g.pe.can_give(i): continue
		var c=g.wd.found_cost(i)
		if not g.can(c) or g.res.cr<c.cr*(1.0+.25*PURSE[s.p][2]): continue
		g.wd.found(i)
		s.nb+=1
		return true
	return false
func ways(k,s):
	# better lines and a bigger counting house, when half the galaxy has nowhere to put things or the money's there to be saved
	if g.T<float(s.get("wy",0.0)): return false
	s.wy=g.T+40.0
	# better lines wherever they're wanted most, which is often nearer home than here
	var b=g.fr.due
	if b>=0 and g.can(g.fr.line_cost(b)) and g.res.cr>=g.fr.line_cost(b).cr*(1.6 if s.p<2 else 1.15): return g.fr.build_line(b)
	var c=g.fr.house_cost(k)
	if g.fr.house_why(k)=="" and afford(c,s) and c.cr<g.fr.gross[k]*.13*(.45+.06*k)*7200.0: return g.fr.build_house(k)
	return g.ind.busy_up(k,3)
func act(k):
	var P=held(k)
	if P.is_empty(): return false
	var s=S[k]
	if colonise(k,s): return true
	if ways(k,s): return true
	for n in mini(P.size(),12):
		s.i=(s.i+1)%P.size()
		var i=P[s.i]
		if not wants(i): continue
		var did=false
		g.hushed=true
		if g.wd.Z.has(i):
			# laying out a new city needs somebody there, so that's one place every half a minute. the rest is paperwork
			if room_(i) and g.T>=float(s.get("look",0.0)) and not cities(i).any(func(c): return not c.need.is_empty() and not c.up) and g.res.cr>3000.0*PURSE[s.p][2]:
				s.look=g.T+26.0
				did=visit(i,s)
				g.wd.nap(i,4.0)
			if not did: did=g.wd.books(i,func(): return paper(i,s)) if g.wd.Z.has(i) else did
		else: did=visit(i,s)
		g.hushed=false
		if did: return true
	return false
func room_(i):
	var h=0
	var n=0
	for c in cities(i):
		if c.kind=="home": h+=2+c.level+maxi(0,g.fn.rank(i)-1)
		elif not c.extra: n+=1
	return n<h
func visit(i,s):
	var o=g.cur
	g.wd.enter(i)
	var did=work(i,s)
	if did: g.gr.here(i)
	g.wd.sums(i)
	g.wd.enter(o)
	return did
func paper(i,s):
	var did=role(i,s)
	var L=g.mine()
	for c in L:
		while g.gr.dist_open(c):
			c.dist.append((c.id+c.dist.size())%2)
			c.q.ds=c.dist
			did=true
	var left=PURSE[s.p][4]-L.filter(func(c): return not c.need.is_empty()).size()
	for c in line_up(L):
		if left<=0: break
		var k=g.up_cost(c)
		if not afford(k,s): continue
		g.pay({cr=k.get("cr",0)})
		g.ind.order(c,k,true)
		c.q.nd=c.need
		c.q.na=c.all
		c.q.nu=true
		s.ng+=1
		left-=1
		did=true
		if c.need.is_empty(): g.ind.settle_up(c,i)
	for n in clampi(g.mine().filter(bare).size()/2,int(s.p),12): if furnish(i,s): did=true
	if did: g.gr.stale=true
	return did
func bare(c): return c.kind!="home" and not c.dead and c.need.is_empty() and c.level>=2 and c.blds.size()<Builds.SLOTS
func furnish(i,s):
	# buildings for the ordinary cities, one at a time. what goes in a Home City is for you to say
	if g.T<float(s.get("ft",0.0)): return false
	var L=g.mine().filter(bare)
	if L.is_empty(): return false
	L.sort_custom(func(a,b): return a.blds.size()<b.blds.size() if a.blds.size()!=b.blds.size() else a.level>b.level)
	for c in L.slice(0,3):
		var id=suits(c,i)
		if id=="": continue
		var k=g.bl.cost(c,id)
		if not afford(k,s): continue
		g.pay(k)
		c.blds=c.blds+[id]
		if c is Mem: c.q.bl=c.blds
		s.nf=int(s.get("nf",0))+1
		return true
	s.ft=g.T+60.0      # nothing they could pay for. they'll ask again in a minute
	return false
func suits(c,i):
	# the building a city could do with most: what the empire is short of, calm if people are unhappy, and a gun or two where there are enemies about
	var armed=g.mine().filter(func(q): return not g.bl.guns(q).is_empty()).size()
	var want_=2 if g.fn.exposed(i) else 1
	var b=""
	var bv=0.0
	var n=0
	for id in Builds.T:
		n+=1
		if g.bl.why(c,id)!="": continue
		var F=Builds.T[id]
		var v=0.0
		if F.has("gun"): v=1.2+n*.01 if armed<want_ and g.bl.guns(c).is_empty() else -1.0
		for x in F.fx:
			if x=="out": v+=.5
			elif x=="mood": v+=clampf((72.0-c.mood)/34.0,0.0,1.0)*F.fx[x]/8.0
			elif x.begins_with("x_"):
				var k=x.substr(2)
				if k in ["cr","rp"]: v+=.45
				else: v+=.8*(1.0-g.res.get(k,0.0)/maxf(1.0,g.ind.room.get(k,400.0)))+(.3 if g.rate.get(k,0.0)<0.0 else 0.0)-(.9 if i!=0 and g.ind.full(i,k) else 0.0)
		v-=.08*g.mine().filter(func(q): return id in q.blds).size()
		if v>bv:
			bv=v
			b=id
	return b
func line_up(M):
	# the home city first, since everything else hangs on it, and then whichever is furthest behind
	var L=M.filter(func(c): return not c.dead and c.level<g.level_max() and c.need.is_empty() and not g.gr.dist_open(c) and g.ind.grow_why(c)=="")
	L.sort_custom(func(a,b): return a.level-(2 if a.kind=="home" else 0)<b.level-(2 if b.kind=="home" else 0))
	return L
func role(i,s):
	if not g.fn.open_role(i): return false
	var any_=["works","granary","academy","market","bastion"]
	g.fn.set_role(i,{forge="works",harvest="granary",arsenal="bastion",learn="academy",trade="market"}.get(s.ch,any_[(i*7+g.fn.waiting())%5]) if (i*13)%10<6 else any_[i%5])
	return true
func afford(c,s):
	var q=PURSE[s.p]
	for x in c:
		# what's being put by for better supply lines isn't theirs to spend
		if g.res.get(x,0.0)-g.fr.saving.get(x,0.0)<c[x]*(q[2] if x=="cr" else q[3]): return false
	return g.can_here(c)
func work(i,s):
	var did=role(i,s)
	var M=g.mine()
	for c in M:
		if c.dead:
			if c.fix<=0.0 and afford(g.relight_cost(c),s): g.relight(c); did=true
		while g.gr.dist_open(c): g.gr.grow(c,(c.id+c.dist.size())%2); did=true
	var left=PURSE[s.p][4]-M.filter(func(c): return not c.need.is_empty()).size()
	for h in M.filter(func(c): return c.kind=="home" and not c.dead):
		while left>0 and g.slots(h)<g.slot_max(h):
			var q=best(i,h,s)
			if q=="" or not afford(g.build_cost(q),s): break
			var c=g.build(q,h)
			if c==null: break
			s.nb+=1
			left-=1
			did=true
	if i==0 and s.p>=2 and left>0 and M.filter(func(c): return c.kind=="home").all(func(h): return g.slots(h)>=g.slot_max(h)) and afford(g.build_cost("home"),s):
		if g.build("home",M.filter(func(c): return c.kind=="home")[-1])!=null: s.nb+=1; left-=1; did=true
	for c in line_up(g.mine()):
		if left<=0: break
		if not afford(g.up_cost(c),s): continue
		g.upgrade(c)
		s.ng+=1
		left-=1
		did=true
	for n in clampi(g.mine().filter(bare).size()/2,int(s.p),12): if furnish(i,s): did=true
	return did
func best(i,h,s):
	# which kind of city this place could do with most
	var ks=Data.SPECIAL if i==0 else Data.place(i).kinds
	var have=g.specialists(h).map(func(c): return c.kind)
	var b=""
	var bv=-9.0
	for q in ks:
		var k=Data.CITY[q].out.keys()[0]
		var v=.5 if k in ["cr","rp"] else 1.0-g.res.get(k,0.0)/maxf(1.0,g.ind.room.get(k,400.0))
		if k!="cr" and k!="rp" and g.rate.get(k,0.0)<0.0: v+=.35
		# no use in another one if this place already makes more than anybody can carry away
		if k!="cr" and k!="rp" and i!=0 and g.ind.full(i,k): v-=.9
		if q in CH[s.ch].k: v+=.4
		if q in LEAN.get(g.fn.role(i),[]): v+=.2
		if q in ["military","shipyard"] and s.ch!="arsenal": v-=.45
		v-=.14*have.count(q)
		if not q in have: v+=.12      # a new kind beside a home city helps all the rest
		if v>bv:
			bv=v
			b=q
	return b
