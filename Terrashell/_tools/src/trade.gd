class_name Trade
extends RefCounted
# goods are somewhere, and ships move them. every place has its own stock: home's is g.res, an outpost's is areas[i].st, and the two
# neighbours have theirs. prices come from how much a place has. haulers buy where there's plenty, carry it, and sell where it's short
const MAKES=[["ore","metal","energy","ammo","parts","engine"],["food","water","circuits","crystal","glass","cloth","brandy","instr"]]   # what each neighbour turns out. it uses up the rest
const JOBS=[["Whatever's needed","Supplies your own places first, then trades."],["Your own places","Only ever carries between your places, and home."],["Trade","Only buys and sells with the neighbours."]]
const HOLD=120.0
var g
var st=[{},{}]        # the neighbours' stock
var far=[]            # ships crossing places that are asleep: {q=the ship, to, eta, back}
var inn={}            # what ships have been landing at home, a second, smoothed
var landed={}
var earned=0.0
var lost=0.0
var ct=0.0
func reset():
	st=[{},{}]
	far=[]
	ports={}
	past={}
	behind={}
	pt=0.0
	inn={}
	landed={}
	earned=0.0
	lost=0.0
	ct=0.0
	for f in 2: for k in Data.K: st[f][k]=level(k)*(1.5 if k in MAKES[f] else .5)
func dump(): return {pt=ports,st=st,far=far,e=earned,l=lost}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	for f in 2: for k in d.st[f]: st[f][k]=float(d.st[f][k])
	for p in d.get("pt",{}):
		ports[int(p)]={}
		for k in d.pt[p]: ports[int(p)][k]=float(d.pt[p][k])
	far=d.far
	for q in far: q.to=int(q.to)
	earned=float(d.e)
	lost=float(d.l)
# ---- stock and prices
func level(k): return 1400.0/Data.PRICE[k]*(g.eco.depth() if g!=null and g.started else 1.0)
func price(f,k): return Data.PRICE[k]*clampf(exp(.42*(1.0-st[f][k]/maxf(1.0,level(k)))),.45,2.0)
func deal(f,k,n):
	# the price of a whole load, bought (more than nothing) or sold (less). every ton moves it
	var L=maxf(1.0,level(k))
	var x=st[f][k]
	var p=0.0
	for i in 4: p+=Data.PRICE[k]*clampf(exp(.42*(1.0-maxf(0.0,x-n*(i+.5)/4.0)/L)),.45,2.0)
	return p/4.0
func store(i):
	if i==0: return g.res
	var a=g.areas[i]
	if not a.has("st"):
		a.st={}
		for k in Data.K: a.st[k]=0.0 if not k in Data.BAR else 120.0
	return a.st
func most(i): return (400.0+260.0*maxi(1,int(g.areas[i].n))*Data.PAY[Data.AREAS[i].t])*(1.0+g.gr.v("shed"))
# ---- what lies beyond. a place asks for its own needs and for those of everywhere supplied through it, or nothing would ever get further
# than the next place along
var past={}           # place -> what everywhere beyond it is short of
var behind={}         # place -> how many places are supplied through it, counting itself
var pt=0.0
func survey():
	past={}
	behind={0:1}
	var up_={}
	var q=[0]
	var n=0
	while n<q.size():
		var c=q[n]
		n+=1
		for o in Gates.beside(c):
			if o==0 or up_.has(o) or not g.wd.has(o) or g.wd.hub(o)==null or not g.gt.open(c,o): continue
			up_[o]=c
			behind[o]=1
			q.append(o)
	# what each place wants for itself is asked for several times over, so it's worked out once
	var own={}
	for i in q:
		if i==0: continue
		var w={}
		for k in Data.K:
			var x=own_want(i,k)
			if x>0.0: w[k]=x
		own[i]=w
	q.reverse()
	for i in q:
		if i==0: continue
		var b=up_[i]
		behind[b]+=behind[i]
		if not past.has(b): past[b]={}
		var S=store(i)
		var P=past.get(i,{})
		for k in Data.K:
			var s=maxf(0.0,own[i].get(k,0.0)-S.get(k,0.0))+P.get(k,0.0)
			if s>0.0: past[b][k]=past[b].get(k,0.0)+s
	# and what's wanted and what's over, everywhere, for the haulers to choose from: worked out once for all of them
	needs=[]
	overs=[]
	most_of={}
	hops={0:0}
	q.reverse()
	for i in q:
		if i==0: continue
		hops[i]=int(hops.get(up_[i],0))+1
		var S=store(i)
		var P=past.get(i,{})
		for k in Data.K:
			var left=S.get(k,0.0)-own[i].get(k,0.0)-P.get(k,0.0)
			if left<=-8.0: needs.append([i,k,-left])
			elif left>=28.0:
				overs.append([i,k,left-20.0])
				# whoever has most of it in each galaxy, so a neighbour in need can be sent there and not all the way home
				var gk=Data.gal_of(i)
				if not most_of.has(gk): most_of[gk]={}
				if not most_of[gk].has(k) or most_of[gk][k][1]<left: most_of[gk][k]=[i,left-20.0]
var most_of={}
var needs=[]
var overs=[]
var hops={}
func busy(i): return (1.0+.6*(int(behind.get(i,1))-1))*g.fr.carry(Data.gal_of(i))      # a road with a whole galaxy at the end of it has more ships on it
func want(i,k): return own_want(i,k)+(float(past.get(i,{}).get(k,0.0)) if i!=0 else 0.0)
func own_want(i,k):
	# how much a place likes to have by: five minutes of whatever it uses
	var r=float(g.areas[i].get("rate",{}).get(k,0.0))
	var w=float(g.areas[i].get("wn",{}).get(k,0.0))      # what people there want counts, even while they have none
	return maxf(maxf(60.0*g.ind.size_of(k),-r*300.0) if r<-.005 else 0.0,maxf(12.0,w*400.0) if w>0.0 else 0.0)+(float(g.areas[i].get("nd",{}).get(k,0.0)) if i!=0 else 0.0)
func can_give(i,k):
	# what a place can let go of for somebody who needs it more
	return maxf(0.0,store(i).get(k,0.0)-maxf(own_want(i,k)*.5,g.fr.reserve(k) if i==0 else 0.0))
func spare(i,k): return maxf(0.0,store(i).get(k,0.0)-want(i,k)-20.0)
func short(i,k): return maxf(0.0,want(i,k)-store(i).get(k,0.0))
func bank(i,r,dt):
	# an outpost keeps what it makes, and lives on what it has, until a ship comes
	var S=store(i)
	var top=most(i)
	for k in Data.K: S[k]=clampf(S.get(k,0.0)+float(r.get(k,0.0))*dt,0.0,maxf(top*g.ind.size_of(k),S.get(k,0.0)))
func land(k,n):
	landed[k]=landed.get(k,0.0)+n
func push(k,n):
	# somebody has bought (or, below nothing, sold) at the exchange: it comes out of real stock
	var f=0 if (st[0][k]>st[1][k])==(n>0) else 1
	st[f][k]=maxf(0.0,st[f][k]-n)
func on_offer(k): return maxf(0.0,maxf(st[0][k],st[1][k])-level(k)*.12)
func tick(dt,later=null):
	# later: a list to leave the long parts in, so they can be done in another picture
	g.fr.look()
	for f in 2:
		for k in Data.K:
			var L=level(k)
			var goal=L*(1.7 if k in MAKES[f] else .32)
			st[f][k]=move_toward(st[f][k],goal,L/420.0*dt)
	for k in Data.K:
		inn[k]=inn.get(k,0.0)*exp(-dt/90.0)+landed.get(k,0.0)/90.0
		landed[k]=0.0
	port_tick(dt)
	pt-=dt
	if pt<=0.0:
		pt=3.0
		if later!=null: later.append(survey)
		else: survey()
	if later!=null: for n in range(0,g.wd.all().size(),36): later.append(func(): flows(dt,n,n+36))
	else: flows(dt)
	for q in far.duplicate():
		if g.T>=float(q.eta): arrive(q)
func flows(dt,from=0,to=9999):
	for i in g.wd.all().slice(from,to):
		if i==0 or g.wd.hub(i)==null: continue
		var b=g.wd.up(i)
		if b>=0 and (g.wd.Z.has(i) or g.wd.Z.has(b)): flow(i,b,dt)
func flow(i,b,dt):
	# the supply run between two places when nobody is there to watch it
	if not g.wd.has(b): return
	var v=1.8*(1.0+.5*Data.AREAS[i].t)*busy(i)*dt
	var A=store(i)
	var B=store(b)
	for k in Data.K:
		var n=minf(short(i,k),minf(v,can_give(b,k)))
		if n>0.0:
			B[k]-=n
			A[k]+=n
	for k in by_worth(i):
		var n=minf(spare(i,k),v)
		n=minf(n,takes(b,k))
		if n<=0.0: continue
		A[k]-=n
		v-=n
		B[k]=B.get(k,0.0)+n
		if b==0: land(k,n)
func takes(b,k):
	# how much more of a thing the next place will have: home until it's full, and anywhere on the way a good deal more than it holds
	return g.ind.space(k) if b==0 else maxf(0.0,most(b)*g.ind.size_of(k)*1.5-store(b).get(k,0.0))
func by_worth(i):
	var L=Data.K.duplicate()
	# the dearest first, ton for ton, and before that whatever home is waiting for
	var w={}
	for k in L:
		w[k]=0.0 if spare(i,k)<1.0 else Data.PRICE[k]*g.fr.pull(k)*(3.0 if g.ind.waiting(k) else 1.0)
	L.sort_custom(func(a,c): return w[a]>w[c])
	return L
func by_need(i):
	var L=Data.K.duplicate()
	var w={}
	for k in L: w[k]=short(i,k)*Data.PRICE[k]
	L.sort_custom(func(a,c): return w[a]>w[c])
	return L
# ---- free ports. each galaxy past the first has one, at the first place in it, open for business once that place is yours. they have their own
# good to sell and pay well for what comes from anywhere else. only haulers can get to them
var ports={}          # galaxy -> its stock
const PNAME=["","Saltlight Quay","The Hollow Market","Farthing Dock","Last Lamp"]
func port_at(k): return int(Data.GAL[k].areas[0])
func open_ports():
	var o=[]
	for k in range(1,5):
		var i=port_at(k)
		if i<g.areas.size() and g.areas[i].won and g.wd.has(i) and g.wd.hub(i)!=null: o.append(k)
	return o
func port_makes(k):
	# its galaxy's own good, and two finer ones that change from game to game
	var o=[]
	var nv=Data.NATIVE.get(Data.GAL[k].theme,"")
	if nv!="": o.append(nv)
	for j in 2: o.append(Data.FINE[(k*2+j*3+absi(Data.gseed))%Data.FINE.size()])
	return o
func port_level(k): return 1100.0/Data.PRICE[k]*(g.eco.depth() if g.started else 1.0)
func port_stock(p):
	if not ports.has(p):
		ports[p]={}
		var mk=port_makes(p)
		for k in Data.K: ports[p][k]=port_level(k)*(1.6 if k in mk else .3)
	return ports[p]
func port_price(p,k,n=0.0):
	# as with the neighbours, but further from anywhere, so further from the usual price
	var L=maxf(1.0,port_level(k))
	var x=port_stock(p).get(k,0.0)
	var v=0.0
	for i in 4: v+=Data.PRICE[k]*clampf(exp(.8*(1.0-maxf(0.0,x-n*(i+.5)/4.0)/L)),.4,2.4)
	return v/4.0
func port_tick(dt):
	for p in open_ports():
		var S=port_stock(p)
		var mk=port_makes(p)
		for k in Data.K:
			var L=port_level(k)
			S[k]=move_toward(S.get(k,0.0),L*(1.8 if k in mk else .15),L/500.0*dt)
func place_of(t): return 0 if t[0]=="n" else port_at(int(t[1])) if t[0]=="p" else int(t[1])
# ---- the supply convoys carry real goods too
func fill(from,to,cap):
	# what somebody going from here to there ought to take
	var o={}
	var A=store(from)
	for k in by_need(to):
		if cap<=0.0: break
		var n=minf(cap,minf(short(to,k),can_give(from,k)))
		if n>1.0:
			A[k]-=n
			o[k]=n
			cap-=n
	return o
func clear_out(i,cap):
	var o={}
	var A=store(i)
	var b=g.wd.up(i)
	for k in by_worth(i):
		if cap<=0.0: break
		var n=minf(cap,spare(i,k))
		if b>=0: n=minf(n,takes(b,k))
		if n>1.0:
			A[k]-=n
			o[k]=n
			cap-=n
	return o
func drop(i,cg):
	var A=store(i)
	for k in cg:
		A[k]=A.get(k,0.0)+float(cg[k])
		if i==0: land(k,float(cg[k]))
func convoy_hold(i): return 260.0*(1.0+.5*Data.AREAS[i].t)*busy(i)
# ---- haulers
func note(s,k): return s.get_meta(k) if s.has_meta(k) else null
func hold(s): return HOLD*Data.FREIGHT[s.cls]*Data.PAY[Data.AREAS[0].t]*(1.0+g.gr.v("trade")+.06*g.fn.count("market"))*g.fm("haul")
func mine_(): return g.wd.fleet().filter(func(s): return s.cls in Data.FREIGHT and s.duty.is_empty() and s.drone==null)
func spot(t):
	# a stop is ["n",neighbour] or ["a",place]
	var c=g.wd.city(int(g.factions[int(t[1])].cities[0])) if t[0]=="n" else g.wd.hub(place_of(t))
	return c
func name_(t): return g.factions[int(t[1])].name if t[0]=="n" else PNAME[int(t[1])] if t[0]=="p" else Data.AREAS[int(t[1])].name if int(t[1])!=0 else "home"
func ai(s,dt):
	# true while it has the ship in hand
	if s.order=="move" and s.goal!=null and s.has_meta("tg") and s.goal!=s.get_meta("tg") and s.way.is_empty(): return
	if s.order=="move" and not s.has_meta("tg"): return      # you've told her to go somewhere yourself
	var j=note(s,"jb")
	if j==null:
		var w=float(s.get_meta("tw",0.0))-dt
		s.set_meta("tw",w)
		if w>0.0: return
		s.set_meta("tw",2.0+randf())
		j=plan(s)
		if j==null:
			if s.ar!=0 and s.way.is_empty(): g.wd.send([s],0,null); s.set_meta("tg",s.goal)
			return
		s.set_meta("jb",j)
	var t=j.a if int(j.ph)==0 else j.b
	var to=place_of(t)
	if s.ar!=to:
		if s.way.is_empty():
			if g.wd.send([s],to,Vector3(randf_range(-20,20),4,40))==0: quit(s)
		s.set_meta("tg",s.goal)
		return
	var c=spot(t)
	if c==null or c is Mem or (t[0]!="n" and c.dead): return quit(s)
	var d=s.position-c.position
	if d.length()>c.radius()+9.0+s.size()*.6:
		var p=c.position+d.normalized()*(c.radius()+5.0+s.size()*.4)
		if s.goal==null or s.goal.distance_to(p)>14.0 or s.order!="move":
			s.goal=p
			s.order="move"
			s.set_meta("tg",p)
		return
	s.goal=null
	s.order="idle"
	j.w=float(j.get("w",0.0))+dt
	if j.w<3.0: return
	j.w=0.0
	if int(j.ph)==0: buy(s,j)
	else: sell(s,j)
func quit(s):
	# whatever she's carrying goes to the nearest place of yours
	s.remove_meta("jb")
	var cg=note(s,"cg")
	if cg!=null:
		s.set_meta("jb",{a=["a",0],b=["a",0],k=cg.k,n=cg.n,ph=1})
func take(j,cap):
	if j.a[0]!="a" and j.b[0]!="a" and float(j.n)>5.0: cap=minf(cap,float(j.n))
	# load up at the first stop. returns the cargo, or nothing if it has gone since
	var k=j.k
	var n=0.0
	var paid=0.0
	if j.a[0]=="n":
		var f=int(j.a[1])
		n=minf(cap,maxf(0.0,st[f][k]-level(k)*.12))
		n=minf(n,maxf(0.0,g.res.cr-60.0)/deal(f,k,n))
		if n<5.0: return null
		paid=deal(f,k,n)*n
		g.res.cr-=paid
		st[f][k]-=n
	elif j.a[0]=="p":
		var p=int(j.a[1])
		n=minf(cap,maxf(0.0,port_stock(p).get(k,0.0)-port_level(k)*.12))
		n=minf(n,maxf(0.0,g.res.cr-60.0)/port_price(p,k,n))
		if n<5.0: return null
		paid=port_price(p,k,n)*n
		g.res.cr-=paid
		port_stock(p)[k]-=n
	else:
		var i=int(j.a[1])
		n=minf(cap,home_spare(k) if i==0 and j.b[0]!="a" else can_give(0,k) if i==0 else maxf(0.0,store(i).get(k,0.0)-want(i,k)))
		if n<5.0: return null
		store(i)[k]-=n
	return {k=k,n=n,c=paid}
func give(j,cg):
	# and hand it over at the second. returns what it made
	var k=cg.k
	var n=float(cg.n)
	if j.b[0]=="n":
		var f=int(j.b[1])
		var got=deal(f,k,-n)*n
		st[f][k]+=n
		g.res.cr+=got
		g.factions[f].rel=minf(100.0,g.factions[f].rel+.06)
		return got-float(cg.c)
	if j.b[0]=="p":
		var p=int(j.b[1])
		var got=port_price(p,k,-n)*n
		port_stock(p)[k]=port_stock(p).get(k,0.0)+n
		g.res.cr+=got
		return got-float(cg.c)
	var i=int(j.b[1])
	store(i)[k]=store(i).get(k,0.0)+n
	if i==0: land(k,n)
	return 0.0
func buy(s,j):
	var cg=take(j,hold(s))
	if cg==null:
		s.remove_meta("jb")
		return
	s.set_meta("cg",cg)
	j.ph=1
	j.n=cg.n
	if s.ar==g.view: g.hud.float_text(s.position,"%d %s aboard"%[cg.n,Data.RNAME[cg.k].to_lower()],Color(Data.RCOL[cg.k]))
func sell(s,j):
	var cg=note(s,"cg")
	if cg!=null:
		var made=give(j,cg)
		if j.b[0]!="a": earned+=made
		s.set_meta("made",float(s.get_meta("made",0.0))+made)
		if s.ar==g.view: g.hud.float_text(s.position,"+%d credits"%(made+float(cg.c)) if j.b[0]!="a" else "+%d %s"%[cg.n,Data.RNAME[cg.k].to_lower()],Color("f2c46d") if j.b[0]!="a" else Color(Data.RCOL[cg.k]))
		s.remove_meta("cg")
	s.remove_meta("jb")
	s.set_meta("tw",0.0)
func home_spare(k):
	# you say what may be sold from home, with a standing order
	var a=g.eco.auto.get(k,["",0])
	if a[0]=="sell": return maxf(0.0,g.res[k]-float(a[1]))
	# nothing said: what there's hardly room for may go
	return maxf(0.0,g.res[k]-g.ind.room.get(k,1e9)*.85) if a[0]=="" else 0.0
func home_short(k):
	var a=g.eco.auto.get(k,["",0])
	return maxf(0.0,float(a[1])-g.res[k]) if a[0]=="buy" else 0.0
func plan(s):
	var cap=hold(s)
	var sp=maxf(4.0,Data.SHIP[s.cls].spd*s.spdk*Data.SPV)*2.2
	var others={}
	for o in mine_():
		if o==s or o is Mem: continue
		var q=note(o,"jb")
		if q!=null: others[str(q.a)+q.k]=others.get(str(q.a)+q.k,0)+1
	var top={j=null,v=.02}
	var try_=func(a,b,k,n,v,time):
		if n<8.0 or v<=0.0: return
		var x=v/time/(1.0+.9*others.get(str(a)+k,0))
		if x>top.v:
			top.v=x
			top.j={a=a,b=b,k=k,n=n,ph=0}
	if hops.is_empty(): survey()
	var job=int(s.get_meta("hj",0))
	var here=s.ar
	if here!=0:
		# never go home empty from a port if there's something there that sells
		for p in (open_ports() if job!=1 else []):
			if port_at(p)!=here: continue
			for k in port_makes(p):
				var sn=minf(cap,maxf(0.0,port_stock(p).get(k,0.0)-port_level(k)*.12))
				for f in 2: if sn>=8.0: try_.call(["p",p],["n",f],k,sn,(deal(f,k,-sn)*.96-port_price(p,k,sn)*1.04)*sn,80.0)
		for k in Data.K: try_.call(["a",here],["a",0],k,minf(cap,spare(here,k)),minf(cap,spare(here,k))*Data.PRICE[k],60.0)
		return top.j
	var P=[]
	for f in 2:
		var c=spot(["n",f])
		P.append(c.position if c!=null else Vector3.ZERO)
	var h=g.wd.hub(0)
	if h==null: return top.j
	for k in Data.K if job!=1 else []:
		for f in 2:
			var o=1-f
			var n=minf(cap,maxf(0.0,st[f][k]-level(k)*.12))
			var full=n
			# a smaller load can be worth more than one that floods the place
			var bp=0.0
			for q in [.25,.5,.75,1.0]:
				var y=full*q
				var z=(deal(o,k,-y)*.96-deal(f,k,y)*1.04)*y
				if z>bp:
					bp=z
					n=y
			try_.call(["n",f],["n",o],k,n,(deal(o,k,-n)*.96-deal(f,k,n)*1.04)*n,(s.position.distance_to(P[f])+P[f].distance_to(P[o]))/sp+8.0)
			var hn=minf(cap,home_spare(k))
			try_.call(["a",0],["n",f],k,hn,deal(f,k,-hn)*hn*1.3,(s.position.distance_to(h.position)+h.position.distance_to(P[f]))/sp+8.0)
			var bn=minf(full,home_short(k))
			try_.call(["n",f],["a",0],k,bn,(Data.PRICE[k]*2.4-price(f,k))*bn*1.5,(s.position.distance_to(P[f])+h.position.distance_to(P[f]))/sp+8.0)
	# the long hauls: out to a free port with something it hasn't got, or back with what it has
	for p in (open_ports() if job!=1 else []):
		if not hops.has(port_at(p)): continue
		var tm=50.0+80.0*hops[port_at(p)]
		for k in Data.K:
			var hn=minf(cap,home_spare(k))
			if hn>=8.0: try_.call(["a",0],["p",p],k,hn,port_price(p,k,-hn)*hn*1.3,tm)
			var sn=minf(cap,maxf(0.0,port_stock(p).get(k,0.0)-port_level(k)*.12))
			var bn=minf(sn,home_short(k))
			if bn>=8.0: try_.call(["p",p],["a",0],k,bn,(Data.PRICE[k]*2.4-port_price(p,k,bn))*bn*1.5,tm*2.0)
			for f in 2:
				# from a neighbour to the port, and the other way about
				var n1=minf(cap,maxf(0.0,st[f][k]-level(k)*.12))
				if n1>=8.0: try_.call(["n",f],["p",p],k,n1,(port_price(p,k,-n1)*.96-deal(f,k,n1)*1.04)*n1,tm+20.0)
				if sn>=8.0: try_.call(["p",p],["n",f],k,sn,(deal(f,k,-sn)*.96-port_price(p,k,sn)*1.04)*sn,tm*2.0+20.0)
	if job!=2:
		for q in needs:
			var sn=minf(cap,minf(q[2],can_give(0,q[1])-60.0))
			if sn>=8.0: try_.call(["a",0],["a",q[0]],q[1],sn,Data.PRICE[q[1]]*sn*4.0,30.0+80.0*hops[q[0]])
			var z=most_of.get(Data.gal_of(q[0]),{}).get(q[1],null)
			if z!=null and z[0]!=q[0]:
				sn=minf(cap,minf(q[2],z[1]))
				if sn>=8.0: try_.call(["a",z[0]],["a",q[0]],q[1],sn,Data.PRICE[q[1]]*sn*4.0,30.0+80.0*(hops[z[0]]+maxi(1,absi(hops[z[0]]-hops[q[0]]))))
		for q in overs:
			var up_=minf(minf(cap,q[2]),g.ind.space(q[1]))
			if up_>=8.0: try_.call(["a",q[0]],["a",0],q[1],up_,Data.PRICE[q[1]]*up_*1.6*(2.0 if g.ind.waiting(q[1]) else 1.0),(30.0+80.0*hops[q[0]])*1.6)
	return top.j
# ---- crossing places that are asleep
func afar(s,to):
	# there's nobody to see her go by, so she's a line in a book until she's somewhere awake again
	var j=note(s,"jb")
	var goal=s.way[-1] if s.way.size()>0 else to
	s.set_meta("uid",s.get_meta("uid",g.wd.newid()))
	var q=g.pack(s)
	q.way=[]
	far.append({q=q,to=int(goal),eta=g.T+(45.0+45.0*s.way.size())/maxf(.5,s.spdk),from=g.cur})
	g.gone(s)
	s.hp=0.0
	s.queue_free()
func leave(s,i):
	# the place she's in is about to sleep. she's between jobs or on her way, so she goes on without it
	var j=note(s,"jb")
	var to=0
	if j!=null:
		var t=j.a if int(j.ph)==0 else j.b
		to=place_of(t)
	if to==i:
		# she was here on business: let her finish it before she goes
		if j!=null and int(j.ph)==0:
			var got=take(j,hold(s))
			if got==null: s.remove_meta("jb")
			else:
				s.set_meta("cg",got)
				j.ph=1
		elif j!=null and note(s,"cg")!=null:
			give(j,s.get_meta("cg"))
			s.remove_meta("cg")
			s.remove_meta("jb")
		to=0
	s.way=[]
	afar(s,to)
func arrive(e):
	var i=int(e.to)
	var q=e.q
	var j=q.get("jbo",null)
	if g.wd.Z.has(i) and j!=null:
		# she does her business there and turns for home
		var cg=q.get("cgo",null)
		if int(j.ph)==1 and cg!=null and j.b[0]!="n" and place_of(j.b)==i:
			give(j,cg)
			q.cgo=null
			q.jbo=null
			j=null
		var cap=HOLD*Data.FREIGHT[q.c]*(1.0+g.gr.v("trade"))*g.fm("haul")
		if j!=null and int(j.ph)==0:
			var got=take(j,cap)
			if got!=null:
				q.cgo=got
				j.ph=1
			else: q.jbo=null
		elif j==null:
			var k=by_worth(i)[0]
			if spare(i,k)>10.0:
				j={a=["a",i],b=["a",0],k=k,n=0,ph=0}
				var got=take(j,cap)
				if got!=null:
					j.ph=1
					q.cgo=got
					q.jbo=j
		var r=g.wd.route(i,0)
		e.to=0
		e.eta=g.T+45.0*maxi(1,r.size() if r!=null else 1)+10.0
		return
	far.erase(e)
	var o=g.cur
	g.wd.enter(i)
	var from=null
	var r2=g.wd.route(i,int(e.get("from",0)))
	if r2!=null and r2.size()>0: from=g.wd.portal(i,r2[0])
	if from==null and g.portals.size()>0: from=g.portals[0]
	var p=from.pos if from!=null else Vector3(120,5,90)
	q.p=g.v3(p-p.normalized()*22.0)
	q.h=q.p
	var s=g.add_ship(q.c,0,Vector3(q.p[0],q.p[1],q.p[2]))
	s.title=q.t
	s.group=int(q.g)
	g.vet(s,q)
	s.hp=minf(s.maxhp,float(q.hp))
	g.wd.enter(o)
func away():
	return far.map(func(e): return Mem.of_ship(e.q,int(e.to)))
func sunk(s):
	# a hauler has been destroyed, and everything in her
	var cg=note(s,"cg")
	if cg==null: return
	lost+=float(cg.n)*Data.PRICE[cg.k]
	g.notify("%s has been lost, with %d %s aboard."%[Data.An(Data.SHIP[s.cls].name.to_lower()),cg.n,Data.RNAME[cg.k].to_lower()],"ff9a7a")
func doing(s):
	# one line for the list
	if s is Mem: return "On the way to %s"%Data.AREAS[s.ar].name if far.any(func(e): return int(e.q.get("uid",0))==s.uid) else "Asleep in %s"%Data.AREAS[s.ar].name
	var j=note(s,"jb")
	if j==null: return "Waiting. Nothing's worth the trip just now"
	var k=Data.RNAME[j.k].to_lower()
	return "Fetching %s from %s, for %s"%[k,name_(j.a),name_(j.b)] if int(j.ph)==0 else "Carrying %d %s to %s"%[j.n,k,name_(j.b)]
