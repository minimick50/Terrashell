class_name War
extends RefCounted
# the enemy past the first galaxy is a working power, not a row of garrisons. every place it holds has a job, and the others lean on it:
# take the works and the rest are weaker, take the yard and the attacks stop. a region has a lord, who sits in its keep.
# only on maps made from 8.7 on (Data.war): older ones have no jobs in them, and everything here answers as if nothing had changed
const USE={
	yard={n="Shipyard",ic="build",d="Attacks set out from here, lost ships are replaced, and every garrison in the region grows as your empire does.",w="Take the last one and all of that stops.",b="Room for two more warships."},
	works={n="Plate works",ic="tools",d="Every other garrison in the region is 12% stronger while it stands.",w="Take it and they all lose that.",b="Metal, parts and hull plates +3% everywhere."},
	store={n="Stores",ic="food",d="It feeds the region. Garrisons you've hurt mend while it stands.",w="Take the last one and every garrison in the region drops by a fifth.",b="Room at home for 5% more of everything."},
	watch={n="Watch post",ic="eye",d="Attack anywhere next door and it sends help.",w="Take it first and nobody is warned.",b="Attacks in this region are seen a minute and a half sooner, and come 15% weaker."},
	keep={n="Keep",ic="star",d="The lord of the region sits here. It's stronger for every yard, works, store and watch post still standing.",w="When it falls the others lose heart: a third weaker, no more attacks, and the weakest give up.",b="Everything in the region works 10% faster."}}
const ORDER=["keep","yard","works","store","watch"]
const LORD={
	raiders=["Captain",["Nan Splinter","Tolliver Vane","Dry Sully","Marsh Pellew"]],
	undead=["Abbess",["Orrel","Maudlin","Vesper","Tamsin Grey"]],machines=["Foreman",["Nine","Ratchet","Tally","Old Governor"]],
	swarm=["Broodmother",["Ixil","Sethra","Umm","Chirr"]],shard=["Lenswarden",["Pell","Isolde Quartz","Adamant","Sabine"]],
	abyss=["Captain",["Drownwell","Merrow","Fathom Jack","Lady Brack"]],dominion=["Marshal",["Kessler","Ottoline Rusk","Varga","Hesper Crane"]]}
# no two lords go about it the same way
const WAY={
	bold={n="Comes looking for you",d="Attacks are half as strong again and come more often, but the garrisons are a tenth weaker.",s="I shan't wait for you. I never do."},
	wall={n="Builds in stone",d="Never attacks. Every garrison is 15% stronger.",s="Knock as long as you like."},
	hoard={n="Keeps everything",d="Garrisons mend twice as fast. There's three times as much in the strongroom.",s="It's all counted. All of it. You'll not have a spoon."},
	web={n="Hears everything",d="Every place next door sends help, not only the watch posts.",s="You left port at six. You had eggs."},
	proud={n="Shares nothing",d="The keep is 40% stronger, and everybody else's garrison an eighth weaker.",s="They're decoration. I'm the war."},
	craven={n="Runs when it goes badly",d="Take half of the yards, works, stores and watch posts and the keep will be standing open.",s="I'd be very brave, if I were you. I'm not."},
	cruel={n="Drives them hard",d="Garrisons grow twice as fast while there's a yard. Take the last yard and they're a fifth weaker.",s="They'll hold. They know what I'm like."}}
const SAID=["You've come a long way to be buried.","Count your ships. I have.","The last one who came here is holding my door open.","Bring whoever you like. There's room."]
var g
var t=0.0
var t60=0.0
var fresh=true         # nothing has been looked at yet: what was so from the start is no news
var told={}           # lords who have had their say
var called={}         # watch post -> when it last sent help
var took={}           # places whose fall has been told
var downs={}          # regions whose lord has fallen
var cnt={}            # how many of each kind of place you have taken over
var gave={}           # region -> when somebody there last gave up
func reset():
	t=0.0
	t60=0.0
	called={}
	fresh=true
	told={}
	took={}
	downs={}
	cnt={}
	gave={}
func dump(): return {ca=called,tk=took.keys(),dn=downs.keys(),gv=gave}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	fresh=false
	for k in d.ca: called[int(k)]=float(d.ca[k])
	for k in d.tk: took[int(k)]=1
	for k in d.dn: downs[int(k)]=1
	for k in d.gv: gave[int(k)]=float(d.gv[k])
	tally()
# ---- what's what
func use(i): return str(Data.AREAS[i].get("use",""))
func reg(i): return int(Data.AREAS[i].get("rg",-1))
func stands(i): return g.pe.holds(i)<0 and not g.areas[i].won and not g.nt.holds(i) and float(g.areas[i].get("gar",1.0))>0.0
func left(r,u):
	var n=0
	for i in Data.REG[r].areas: if use(i)==u and stands(i): n+=1
	return n
const SHE={"he":"she","his":"her","him":"her","He":"She","His":"Her","Him":"Her","he'll":"she'll","he'd":"she'd","he's":"she's","He'll":"She'll","He'd":"She'd","He's":"She's"}
func say(r,t):
	# what's said about a captain, with the right word for whoever it is
	if not "Nan " in lord(r): return t
	var W=t.split(" ")
	for i in W.size():
		var end=""
		var w=W[i]
		while w!="" and w[-1] in ".,;:!?": end=w[-1]+end; w=w.left(-1)
		if SHE.has(w): W[i]=SHE[w]+end
	return " ".join(W)
func lord(r):
	var R=Data.REG[r]
	var L=LORD.get(Data.GAL[R.k].theme,LORD.dominion)
	return "%s %s"%[L[0],L[1][(r+absi(Data.gseed))%L[1].size()]]
func way(r):
	var K=WAY.keys()
	return K[(r*5+absi(Data.gseed)*3)%K.size()] if way_=="" else way_
var way_=""           # for trying them out
func rname(r): return "%s's ground"%lord(r)
func broken(r): return downs.has(r)
func mult(i):
	# how much stronger a garrison is for what's round it
	var r=reg(i)
	var hp_=(.9 if g.pe.sworn(Data.gal_of(i)) else 1.0)*g.plo.grip(Data.gal_of(i),reg(i))
	if r<0: return hp_
	var m=hp_+.12*left(r,"works")-(.12 if use(i)=="works" and stands(i) else 0.0)
	if left(r,"store")==0 and Data.REG[r].areas.any(func(q): return use(q)=="store"): m*=.8
	if use(i)=="keep": m*=1.5+.18*(left(r,"yard")+left(r,"works")+left(r,"store")+left(r,"watch"))
	match way(r):
		"bold": m*=.9
		"wall": m*=1.15
		"proud": m*=1.4 if use(i)=="keep" else .88
		"cruel": if left(r,"yard")==0: m*=.8
	if broken(r): m*=.66
	return m
func sends(i):
	# whether anybody can still attack this place: somebody in its region has to have a yard, and a lord to give the order
	var r=reg(i)
	return r<0 or (not broken(r) and left(r,"yard")>0 and way(r)!="wall" and not g.plo.kept(r))
func push(i):
	var r=reg(i)
	if r<0: return 1.0
	return (.75+.2*left(r,"yard"))*pow(.85,mine(r,"watch"))*(1.5 if way(r)=="bold" else 1.0)
func from_yard(i):
	var r=reg(i)
	if r<0: return -1
	var L=Data.REG[r].areas.filter(func(q): return use(q)=="yard" and stands(q))
	if L.is_empty(): return -1
	L.sort_custom(func(a,b): return Data.off_of(a).distance_to(Data.off_of(i))<Data.off_of(b).distance_to(Data.off_of(i)))
	return L[0]
func mine(r,u):
	var n=0
	for i in Data.REG[r].areas: if use(i)==u and g.areas[i].won: n+=1
	return n
func tally():
	cnt={}
	if not Data.war: return
	for i in Data.AREAS.size():
		if i<g.areas.size() and g.areas[i].won and use(i)!="": cnt[use(i)]=int(cnt.get(use(i),0))+1
func got(u): return int(cnt.get(u,0))
func works(i,k):
	# what taking their places over does for what yours make
	var m=0.0
	if k in ["metal","parts","hull"]: m+=.03*got("works")
	var r=reg(i)
	if r>=0 and g.areas[Data.REG[r].keep].won: m+=.10
	return m
func gate_ready(a,b):
	# the guardians inside a galaxy stay asleep until the lord on this side of them has fallen
	if not Data.war or Data.lane(a,b) or Data.gal_of(a)!=Data.gal_of(b): return true
	if Data.gal_of(a)==0: return not Data.wide or fallen_in(0)>=asks(a,b)
	return keeps(a,b).is_empty()
func fallen_in(k): return downs.keys().filter(func(r): return Data.REG[r].k==k).size()
func asks(a,b):
	# in the first galaxy the guardians wake one after another: the first at once, the next when a captain has fallen, and the last when two have
	return maxi(0,Data.GAL[0].areas.find(maxi(a,b))-1) if maxi(a,b)<14 else 0
func keeps(a,b):
	var m=int(Data.GAL[Data.gal_of(a)].areas[0])
	if a!=m and b!=m: return []
	return range(Data.REG.size()).filter(func(r): return Data.REG[r].m==m and not broken(r))
func why_gate(a,b):
	if Data.gal_of(a)==0:
		var n=asks(a,b)-fallen_in(0)
		return "The guardian sleeps while the captains are about. %s, and it wakes."%("Beat one more of them" if n==1 else "Beat two of them") if Data.wide and n>0 else ""
	var K=keeps(a,b)
	return "The guardian sleeps while %s holds %s. Take the keep and it wakes."%[lord(K[0]),Data.AREAS[Data.REG[K[0]].keep].name] if K.size()>0 else ""
# ---- what they do about it
func tick(dt):
	if not Data.war: return
	t-=dt
	if t>0.0: return
	t=2.0
	g.wd.store()
	for i in g.wd.W.keys():
		if not g.fn.camped(i): continue
		var here=there(i)
		if here: help(i)
		else: mend(i)
	if fresh:
		fresh=false
		for i in g.wd.all():
			if use(i)=="" or stands(i): continue
			took[i]=1
			if use(i)=="keep": downs[reg(i)]=1
		tally()
	for i in g.wd.all(): if use(i)!="" and not took.has(i) and not stands(i): taken(i)
	t60-=2.0
	if t60<=0.0:
		t60=60.0
		steady(true)
		bolt()
		yield_()
func bolt():
	# a lord who runs
	for r in Data.REG.size():
		if broken(r) or way(r)!="craven" or g.areas[int(Data.REG[r].keep)].get("fallen",false): continue
		var J=Data.REG[r].areas.filter(func(i): return use(i)!="" and use(i)!="keep")
		var kp=int(Data.REG[r].keep)
		if J.is_empty() or J.filter(func(i): return stands(i)).size()*2>J.size() or not stands(kp): continue
		if g.wd.has(kp):
			if g.wd.W.has(kp) and there(kp): continue
			quit_(kp)
		g.areas[kp].gar=0.0
		g.notify("%s has gone. The keep at %s is standing open, and there's still soup on the table."%[lord(r),Data.AREAS[kp].name],"f2c46d")
		if not took.has(kp): taken(kp)
func there(i): return (g.ships if i==g.cur else g.wd.W[i].ships).any(func(s): return is_instance_valid(s) and s.hp>0 and g.warship(s))
func gars(i): return (g.ships if i==g.cur else g.wd.W[i].ships).filter(func(s): return is_instance_valid(s) and s.hp>0 and s.has_meta("gar"))
func taken(i):
	took[i]=1
	var u=use(i)
	var r=reg(i)
	tally()
	if u=="keep":
		fell(r)
		return
	steady()
	var L=left(r,u)
	var w={yard="No more ships will come out of it." if L==0 else "They have %d more."%L,works="Every garrison round here is weaker for it.",store="They're down to what's in their pockets. Every garrison in the region is a fifth weaker." if L==0 else "They have %d more."%L,watch="Nobody next door will be warned."}[u]
	g.notify("Their %s at %s %s out of the war. %s"%[USE[u].n.to_lower(),Data.AREAS[i].name,"are" if u in ["store","works"] else "is",w],"8fd07a")
	g.gr.changed()
func fell(r):
	downs[r]=1
	var R=Data.REG[r]
	var P=Data.PAY[Data.GAL[R.k].t]*Data.COST[Data.GAL[R.k].t]**.5
	var rich=3.0 if way(r)=="hoard" else 1.0
	var pay=int(snappedf(4200.0*P*rich,100))
	var rp=int(snappedf(1500.0*P*rich,100))
	g.res.cr+=pay
	g.res.rp+=rp
	var nv=Data.NATIVE.get(Data.GAL[R.k].theme,"")
	if nv!="": g.res[nv]=minf(g.ind.room.get(nv,1e9),g.res.get(nv,0.0)+400.0*R.k)
	steady()
	g.hud.big("%s has fallen"%lord(r))
	g.notify("The keep at %s is empty. Everybody still holding out nearby is a third weaker, and nobody is giving them orders. In the strongroom: %d credits and notes worth %d research."%[Data.AREAS[R.keep].name,pay,rp],"f2c46d")
	g.play("victory")
	g.gr.gain("voss",40)
	g.gr.changed()
	for m in [int(R.m)] if R.k>0 else [0]:
		if not g.wd.has(m): continue
		var o=g.cur
		g.wd.enter(m)
		if g.portals.any(func(q): return not g.gt.open(m,q.to) and g.exit_ready(m,q.to)):
			g.gt.place()
			if keeps(m,-1).is_empty() or R.k==0: g.notify("Something has woken at the gates of %s."%Data.AREAS[m].name,"c9b8ff")
		g.wd.enter(o)
func steady(minute=false):
	# a garrison is as strong as what stands behind it. when that changes, so does everybody already dug in
	for i in g.wd.all():
		if reg(i)<0 or not stands(i) or not g.fn.wild(i): continue
		var a=g.areas[i]
		var m=mult(i)
		var was=float(a.get("wm",0.0))
		a.wm=m
		var by=m/was if was>0.0 else 1.0
		if a.has("gf") and minute and not broken(reg(i)):
			# while there's a yard working they build as you do
			var Y=left(reg(i),"yard")
			var full=g.fn.force(i)
			var now_=float(a.gf)*by
			if Y>0 and full>now_*1.01: by*=lerpf(now_,full,minf(.4,.03*Y*(2.0 if way(reg(i))=="cruel" else 1.0)))/now_
		if absf(by-1.0)>.004: stiffen(i,by)
func stiffen(i,k):
	var a=g.areas[i]
	if a.has("gf"): a.gf=float(a.gf)*k
	if g.wd.Z.has(i):
		for x in g.wd.Z[i].h:
			if int(x.q.get("gar",0))==0: continue
			var h=float(x.q.get("hk",0.0))
			x.q.hk=(h if h>0.0 else 1.0)*k
			for w in ["hp","sh"]: x.q[w]=float(x.q[w])*k
			for w in ["mm","mx"]:
				if x.q.get(w,null) is Array:
					x.q[w][0]*=k
					x.q[w][1]*=k
			x.hp*=k
			x.maxhp*=k
			x.sh*=k
			x.maxsh*=k
		if a.has("gar"): a.gar=float(a.gar)*k
		return
	# what a ship is worth depends on the place it's in, so go there to work it out
	var o=g.cur
	g.wd.enter(i)
	for s in gars(i):
		var f=s.hp/maxf(1.0,s.maxhp)
		var e=s.sh/maxf(1.0,s.maxsh)
		s.set_meta("hk",k*float(s.get_meta("hk",1.0)))
		g.apply_ship(s)
		s.hp=s.maxhp*f
		s.sh=s.maxsh*e
	g.wd.enter(o)
func more(i,v,pos=null):
	# a few more of them arrive. how many, and then as tough as it takes
	var o=g.cur
	g.wd.enter(i)
	var L=[]
	for cl in g.fn.muster(v):
		var b=randf()*TAU
		var p=pos+Vector3(randf_range(-16,16),randf_range(-6,6),randf_range(-16,16)) if pos!=null else Vector3(cos(b),randf_range(-.2,.2),sin(b))*randf_range(26,70)
		var s=g.add_ship(cl,g.fn.side(i),p)
		s.home=Vector3(cos(b),randf_range(-.2,.2),sin(b))*randf_range(26,60)
		s.local=true
		s.set_meta("gar",1)
		L.append(s)
	g.fn.harden(L,v)
	g.wd.store()
	g.wd.enter(o)
func mend(i):
	# nobody is shooting at them, so they put themselves back together. it goes on while the place sleeps, and is made up when it wakes
	var a=g.areas[i]
	var r=reg(i)
	if r<0 or not a.has("gf"): return
	var el=clampf(g.T-float(a.get("mt",g.T)),0.0,3600.0)
	a.mt=g.T
	if broken(r) or el<=0.0: return
	var S=left(r,"store")*(2 if way(r)=="hoard" else 1)
	if S>0:
		for s in gars(i): s.hp=minf(s.maxhp,s.hp+s.maxhp*.03*S*el/60.0)
	var Y=left(r,"yard")
	var gone=float(a.gf)-g.fn.garrison(i)
	if Y==0 or gone<float(a.gf)*.08 or gars(i).size()>=36:
		a.mk=0.0
		return
	a.mk=float(a.get("mk",0.0))+float(a.gf)*.04*Y*el/60.0
	if a.mk<minf(gone,float(a.gf)*.12): return
	more(i,minf(gone,a.mk))
	a.mk=0.0
func wake(i):
	if Data.war and g.fn.camped(i): mend(i)
func listens(i): return use(i)=="watch" or (reg(i)>=0 and way(reg(i))=="web")
func help(i):
	g.areas[i].mt=g.T
	if use(i)=="keep" and not told.has(i):
		told[i]=1
		g.notify("%s: \"%s\""%[lord(reg(i)),(WAY[way(reg(i))].s if randf()<.75 else SAID[(i+absi(Data.gseed))%SAID.size()])],"ff9a7a")
	var a=g.areas[i]
	if g.fn.garrison(i)>float(a.get("gf",1e12))*.96: return
	for q in g.fn.near(i):
		if not listens(q) or not stands(q) or reg(q)!=reg(i) or broken(reg(q)) or g.T-float(called.get(q,-9e9))<600.0: continue
		called[q]=g.T
		var p=null
		for x in g.wd.W[i].portals: if x.to==q: p=x.pos-x.pos.normalized()*20.0
		var v=float(a.get("gf",g.fn.force(i)))*.2
		more(i,v,p)
		g.notify((("The watch post at %s has seen you." if use(q)=="watch" else "Somebody in %s heard you coming.")+" Help is coming through to %s, strength %d.")%[Data.AREAS[q].name,Data.AREAS[i].name,int(snappedf(v,50))],"ff9a7a")
		g.play("alert")
		return
func yield_():
	# with their lord gone, and a fleet three times their size about, the weakest place in the region hands over the keys
	if downs.is_empty(): return
	var me=-1.0
	for r in downs:
		if g.T-float(gave.get(r,0.0))<240.0: continue
		var best=-1
		var bv=1e12
		for i in Data.REG[r].areas:
			if not g.wd.has(i) or not g.fn.camped(i) or (g.wd.W.has(i) and there(i)): continue
			var v=g.fn.garrison(i)
			if v<bv:
				bv=v
				best=i
		if best<0: continue
		if me<0.0: me=g.hud.strength(g.wd.fleet().filter(func(s): return g.warship(s)))
		if me<bv*3.0: continue
		gave[r]=g.T
		quit_(best)
		g.notify("%s has given up. They left the lamps on, and a list of what needs mending."%Data.AREAS[best].name,"8fd07a")
		g.play("good")
func quit_(i):
	if g.wd.Z.has(i):
		var z=g.wd.Z[i]
		z.h=z.h.filter(func(x): return int(x.q.get("gar",0))==0)
		z.s.s=z.s.s.filter(func(q): return int(q.get("gar",0))==0)
		g.areas[i].gar=0.0
		return
	for s in gars(i):
		s.remove_meta("gar")
		s.local=false
		s.tgt=null
		s.order="flee"
		s.fl=g.T+30.0
	g.fn.garrison(i)
# ---- words for the screens
func word(i): return USE[use(i)].n.to_lower() if use(i)!="" else ""
func line(r):
	var o=[]
	for u in ["yard","works","store","watch"]:
		var n=left(r,u)
		if n>0: o.append("%d %s"%[n,{yard="shipyard",works="plate works",store="store",watch="watch post"}[u]+("" if n==1 or u=="works" else "s")])
	return ", ".join(o)
func advice(r):
	# what to go for next, and why
	if broken(r): return "%s is gone. What's left will fall quickly, or give up."%lord(r)
	var k=Data.REG[r].keep
	var n=left(r,"yard")+left(r,"works")+left(r,"store")+left(r,"watch")
	if n==0: return "Nothing is left to help the keep at %s. Go and knock."%Data.AREAS[k].name
	return "Behind the keep at %s: %s. Each one you take makes it weaker."%[Data.AREAS[k].name,line(r)]
