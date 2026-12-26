class_name Hangar
extends RefCounted
# ship parts, the people who fly them, and what happens when a ship is lost
const SLOTS={scout=["guns","shield","plate","engine","special"],scout2=["guns","guns","shield","plate","engine","special","special"],scout3=["guns","guns","guns","shield","plate","engine","special","special","special"],dart=["guns","shield","plate","engine","special"],lancer=["guns","shield","plate","engine","special"],destroyer=["guns","guns","shield","plate","engine","special","special"],tender=["shield","plate","engine","special"],monitor=["guns","shield","plate","engine","special"],carrier=["guns","guns","shield","plate","engine","special","special","special"],corvette=["guns","shield","plate","engine","special"],frigate=["guns","guns","shield","plate","engine","special"],cruiser=["guns","guns","shield","plate","engine","special","special"],flagship=["guns","guns","guns","shield","plate","engine","special","special","special"]}
const SNAME={guns="Guns",shield="Shield",plate="Plating",engine="Engine",special="Special"}
const MARK=["","I","II","III","IV","V","VI"]
const POW=[0.0,1.0,1.28,1.62,2.05,2.6,3.3]
const QUAL=["Worn","Standard","Fine","Rare","Relic"]
const QCOL=["9a9288","ece3d4","8fd07a","7fb0ff","f2a94c"]
const QK=[.90,1.0,1.06,1.13,1.20]
# what each kind of part is good at, and what it costs you. numbers multiply the ship's own
const KIND={
	guns={
		phaser=["Phaser","The starter gun: light, cheap and reliable.",{dmg=.88}],
		pulse=["Pulse guns","No surprises.",{dmg=1.0}],
		cannon=["Heavy cannon","Slow and hard. Best against big targets.",{dmg=1.0,big=1.22,small=.78}],
		repeater=["Repeaters","A wall of small shots. Best against small targets.",{dmg=1.0,big=.82,small=1.22}],
		lance=["Long lance","Reaches further, hits a little softer.",{dmg=.88,rng=1.32,from=2}],
		laser=["Laser","Never misses, burns through shields.",{dmg=.95,shp=1.35,hlp=.85,from=2,mesh="lance"}],
		rocket=["Rocket pods","Heavy bursts that chase their target.",{dmg=1.12,big=1.15,small=.9,from=3,mesh="repeater"}],
		plasma=["Plasma","Melts shields, splashes off armour.",{dmg=1.05,shp=1.7,hlp=.7,from=3,mesh="pulse"}],
		rail=["Rail driver","A long, slow shot that goes straight through plating.",{dmg=1.15,rng=1.45,shp=.75,hlp=1.45,from=5}],
		siege=["Siege battery","Huge hits on anything big, slow to swing round.",{dmg=1.25,big=1.35,small=.75,rng=1.1,from=5}],
		tesla=["Tesla coil","Arcs that jump from shield to shield.",{dmg=1.0,shp=1.5,small=1.25,from=4,mesh="pulse"}],
		breaker=["Hull breaker","Ancient work. Brutal against anything big.",{dmg=1.3,big=1.4,small=.7,hlp=1.3,rng=.9,from=5,mesh="cannon"}]},
	shield={
		bubble=["Bubble shield","Steady.",{cap=1.0,reg=1.0}],
		deep=["Deep shield","Holds more, refills slowly.",{cap=1.28,reg=.55}],
		quick=["Quick shield","Holds less, refills fast.",{cap=.78,reg=2.0}]},
	plate={
		layered=["Layered plating","Steady.",{hull=1.0}],
		heavy=["Heavy plating","Tougher and slower.",{hull=1.20,speed=.88}],
		light=["Light plating","Thinner and quicker.",{hull=.84,speed=1.10}]},
	engine={
		ion=["Ion drive","Steady.",{speed=1.0,turn=1.0}],
		burner=["Burner","Fast in a straight line, costs more to run.",{speed=1.14,turn=.86,run=1.6}],
		gyro=["Gyro drive","Slower, turns on a coin.",{speed=.93,turn=1.35}],
		twin=["Twin thrusters","Cheap to run, a little slower.",{speed=.95,turn=1.05,run=.6}],
		torch=["Fusion torch","Fast and nimble, but hungry.",{speed=1.22,turn=1.1,run=2.0,from=5}]},
	special={
		computer=["Targeting computer","Guns hit harder.",{dmg=1.07}],
		drones=["Repair drones","The hull slowly mends itself.",{mend=.0009}],
		scanner=["Wreck scanner","Finds more in wrecks, and sees further.",{salv=.22,see=1.25}],
		jammer=["Jammer","Enemies hit this ship less.",{dodge=.08}],
		quarters=["Good quarters","Needs fewer crew, and they learn faster.",{crew=.75,learn=.30}],
		bay=["Fighter bay","Two small fighters launch when there's trouble.",{bay=2}]}}
# the only parts that are never for sale and can't be made. each comes from one kind of gatekeeper
const RELIC={
	lock=["The Keeper's lamp","Ships nearby get their shields back faster.",{aura=.02}],
	cathedral=["Cathedral rib","Guns hit bosses and bubbles much harder.",{siege=1.30}],
	reed=["The Reed's heart","Quicker, and it shows.",{speed=1.18,dmg=1.05}],
	mirror=["A piece of the Mirror","Some of what hits her goes back.",{dmg=1.06,hull=1.06}],
	choir=["A voice from the Choir","Three fighters that never tire.",{bay=3}],
	cantor=["The Cantor's tuning fork","Shields hold more, and guns hit a little harder.",{cap=1.12,dmg=1.05}],
	rib=["The Long Rib","A hull that remembers its shape.",{hull=1.18,mend=.0009}],
	unheard=["The Unheard's cloak","Hard to see. Harder to hit.",{dodge=.18}],
	throne=["A splinter of the Throne","Everything, a little.",{dmg=1.08,hull=1.08,cap=1.08,speed=1.05}]}
const BASE={guns={metal=46,circuits=8,cr=70},shield={crystal=20,energy=60,circuits=6,cr=60},plate={hull=60,metal=40,cr=40},engine={metal=40,energy=60,circuits=6,cr=60},special={circuits=14,crystal=14,metal=24,cr=110}}
const CK=[0.0,1.0,2.3,5.2,11.5,25.0,54.0]
const CREW={scout=3,dart=6,lancer=12,destroyer=34,tender=26,monitor=48,carrier=110,barge=8,surveyor=6,corvette=10,frigate=24,cruiser=60,flagship=150,miner=4,freighter=4,salvager=6,fighter=0}
const NEXT={freighter=["hauler"],hauler=["bulk"],miner=["quarry"],quarry=["barge"],dart=["corvette","destroyer"],corvette=["frigate","destroyer"],lancer=["frigate","monitor"],frigate=["cruiser","carrier"],destroyer=["cruiser","carrier"],monitor=["cruiser"],cruiser=["flagship"],carrier=["flagship"]}
static func slots(h):
	return SLOTS["scout%d"%(h.stage+1)] if h.cls=="scout" and h.stage>0 else SLOTS.get(h.cls,[])
const DIFF=[["Easy","Lost ships are towed home. Boss attacks give you longer warning, raids are smaller and rarely bring a signature ship, and guardians call less help."],["Normal","Lost ships must be rebuilt and may lose a part or two."],["Hard","Lost ships are gone, but you can fetch parts from the wreck if you're quick. Less warning before boss attacks, more signature ships, and guardians call for help sooner."],["Brutal","Lost ships are gone, with everyone aboard. The least warning, the dead rise in bigger waves, most raids bring a signature ship, and guardians call four."]]
var g
var stash=[]
var stock=[]
var stock_t=0.0
var queue=[]
var hands=30.0
var lost=[]
var pid=1
# ---- the refit programme: what a rich empire does with plate it has no ships for. every warship you have, and every one you build after, a little better each time
const REFIT=["Doubled frames","New rivets, all of them","Belt armour","Better glass in the gunsights","Backing plate","Quieter bearings","A second set of pumps","Hardened decks","Bigger magazines","Self-closing doors","Armoured cables","Spare everything"]
var refit=0
func refit_cost():
	var k=pow(1.42,refit)*g.pace
	var o={hull=int(1800*k),metal=int(2400*k),ammo=int(900*k),parts=int(140*k)}
	if refit>=3:
		o.engine=int(3.0*k)
	return o
func refit_why():
	if g.gals_reached()<2:
		return "The yards aren't big enough for it until you've reached a second galaxy."
	for k in refit_cost():
		if refit_cost()[k]>g.ind.room.get(k,1e9):
			return "It takes more %s than home has room for. More places and bigger Home Cities make more room."%Data.RNAME[k].to_lower()
	return ""
func refit_all():
	if refit_why()!="" or not g.can(refit_cost()):
		return false
	g.pay(refit_cost())
	refit+=1
	g.play("build")
	g.gr.changed()
	g.wd.apply_all()
	g.notify("%s. Every warship you have has been through the yards: hulls and guns are %d%% better than they were built."%[REFIT[(refit-1)%REFIT.size()],refit*2],"f2c46d")
	return true
func gifts():
	return {hull=.02*refit,dmg=.02*refit} if refit>0 else {}
func reset():
	keep=false
	keep_t=0.0
	fitted=0
	fitted_t=0.0
	refit=0
	stash=[]
	stock=[]
	stock_t=20.0
	queue=[]
	hands=34.0
	lost=[]
	pid=1
func dump():
	return {kp=keep,rf=refit,st=stash,sk=stock,t=stock_t,q=queue,h=hands,l=lost,p=pid}
func undump(d):
	if d.is_empty():
		return
	keep=d.get("kp",false)
	refit=int(d.get("rf",0))
	stash=d.st.map(fix)
	stock=d.sk.map(fix)
	stock_t=d.t
	hands=d.h
	pid=int(d.p)
	lost=d.l
	queue=d.q.map(func(q): return {p=fix(q.p),t=q.t,own=q.get("own",false)})
static func fix(p):
	if p==null:
		return null
	for k in ["t","q","id"]:
		p[k]=int(p.get(k,1))
	return p
func make(s,k,t,q=1,dm=false):
	pid+=1
	return {s=s,k=k,t=clampi(t,1,6),q=q,id=pid,dm=dm}
func relic(b,t):
	pid+=1
	return {s="special",k=b,t=clampi(t,1,6),q=4,id=pid,dm=false}
func info(p):
	return RELIC[p.k] if p.q==4 and RELIC.has(p.k) else KIND[p.s][p.k]
func pname(p):
	return info(p)[0]+(" "+MARK[p.t] if not RELIC.has(p.k) else "")
func full(p):
	return "%s%s%s"%["" if p.q==1 or p.q==4 else QUAL[p.q]+" ",pname(p) if p.q==1 or p.q==4 else pname(p).left(1).to_lower()+pname(p).substr(1),", damaged" if p.get("dm",false) else ""]
func strength(p):
	return POW[p.t]*QK[p.q]*(.8 if p.get("dm",false) else 1.0)
# a short, plain list of what a part does
func lines(p):
	var i=info(p)[2]
	var o=[]
	var S=strength(p)
	match p.s:
		"guns":
			o.append("damage x%.2f"%(S*i.dmg))
			if i.has("big"):
				o.append("%+d%% against big ships"%roundi(i.big*100-100))
				o.append("%+d%% against small ones"%roundi(i.small*100-100))
				if i.has("shp") and i.shp!=1.0:
					o.append("%+d%% against shields"%roundi(i.shp*100-100))
			if i.has("hlp") and i.hlp!=1.0:
				o.append("%+d%% against hulls"%roundi(i.hlp*100-100))
			if i.has("rng"):
				o.append("range %+d%%"%roundi(i.rng*100-100))
		"shield":
			o.append("shields x%.2f"%(S*i.cap))
			if i.reg!=1.0:
				o.append("refills at %d%%"%roundi(i.reg*100))
		"plate":
			o.append("hull x%.2f"%(S*i.hull))
			if i.has("speed"):
				o.append("speed %+d%%"%roundi(i.speed*100-100))
		"engine":
			o.append("speed x%.2f"%(espeed(p)))
			if i.turn!=1.0:
				o.append("turning %+d%%"%roundi(i.turn*100-100))
			if i.has("run"):
				o.append("costs more to run" if i.run>1.0 else "cheap to run")
		"special":
			var f=sfac(p)
			for k in i:
				match k:
					"dmg":
						o.append("damage %+d%%"%roundi((i[k]-1)*100*f))
					"hull":
						o.append("hull %+d%%"%roundi((i[k]-1)*100*f))
					"cap":
						o.append("shields %+d%%"%roundi((i[k]-1)*100*f))
					"speed":
						o.append("speed %+d%%"%roundi((i[k]-1)*100*f))
					"mend":
						o.append("mends %.1f%% of the hull a minute"%(i[k]*6000*f))
					"salv":
						o.append("salvage %+d%%"%roundi(i[k]*100*f))
					"see":
						o.append("sees %d%% further"%roundi((i[k]-1)*100))
					"dodge":
						o.append("takes %d%% less damage"%roundi(i[k]*100*min(1.6,f)))
					"crew":
						o.append("needs %d%% fewer crew"%roundi((1-i[k])*100))
					"learn":
						o.append("crew learns %d%% faster"%roundi(i[k]*100))
					"bay":
						o.append("%d fighters"%i[k])
					"aura":
						o.append("shields nearby refill faster")
					"siege":
						o.append("%d%% more damage to bosses and bubbles"%roundi((i[k]-1)*100*f))
	return ", ".join(o)
func sfac(p):
	return (.8+.2*p.t)*(QK[p.q] if p.q<4 else 1.0)*(.7 if p.get("dm",false) else 1.0)
func espeed(p):
	return (1.0+.055*(p.t-1))*QK[p.q]*info(p)[2].speed*(.85 if p.get("dm",false) else 1.0)
# ---- ships
func standard(cls,t=1):
	var o=[]
	for s in SLOTS.get(cls,[]):
		o.append(make(s,{guns="pulse",shield="bubble",plate="layered",engine="ion",special=""}[s],t) if s!="special" else null)
	return o
func stats(h):
	# everything the fitted parts do, as one set of numbers
	var o={dmg=0.0,big=0.0,small=0.0,rng=1.0,shp=1.0,hlp=1.0,cap=1.0,reg=1.0,hull=1.0,speed=1.0,turn=1.0,mend=0.0,salv=0.0,see=1.0,dodge=0.0,crew=1.0,learn=0.0,bay=0,bayt=1,aura=0.0,siege=1.0,run=0.0}
	var n=0
	for s in slots(h):
		if s=="guns":
			n+=1
	if h.cls=="carrier":
		o.bay=6
		o.bayt=maxi(1,g.gt.beaten())
	for p in h.parts:
		if p==null:
			continue
		var i=info(p)[2]
		var S=strength(p)
		o.run+=p.t*(i.get("run",1.0))
		match p.s:
			"guns":
				o.dmg+=S*i.dmg/n
				o.big+=i.get("big",1.0)/n
				o.small+=i.get("small",1.0)/n
				o.rng+=(i.get("rng",1.0)-1.0)/n
				o.shp+=(i.get("shp",1.0)-1.0)/n
				o.hlp+=(i.get("hlp",1.0)-1.0)/n
			"shield":
				o.cap*=S*i.cap
				o.reg*=i.reg
			"plate":
				o.hull*=S*i.hull
				o.speed*=i.get("speed",1.0)
			"engine":
				o.speed*=espeed(p)
				o.turn*=i.turn*(1.0+.04*(p.t-1))
	for p in h.parts:
		if p==null or p.s!="special":
			continue
		var i=info(p)[2]
		var f=sfac(p)
		for k in i:
			match k:
				"dmg","hull","cap","speed","siege":
					o[k]*=1.0+(i[k]-1.0)*f
				"mend","salv","aura","learn":
					o[k]+=i[k]*f
				"see":
					o.see=max(o.see,i[k])
				"crew":
					o.crew*=i[k]
				"dodge":
					o.dodge=min(.35,o.dodge+i[k]*min(1.6,f))
				"bay":
					o.bay+=i[k]
					o.bayt=max(o.bayt,p.t)
	return o
func need(h):
	return int(ceil(CREW.get(h.cls,0)*([1.0,9.0,30.0][h.stage] if h.cls=="scout" else 1.0)*(h.fx.crew if h.fx.has("crew") else 1.0)))
func manned(h):
	var n=need(h)
	return 1.0 if n<=0 else clampf(float(h.crew)/n,0.0,1.0)
func fit(h,i,p):
	while h.parts.size()<slots(h).size():
		h.parts.append(null)
	# swap slot i for part p from the stash (or take it out with null, specials only)
	if p!=null and (p.s!=slots(h)[i] or not p in stash):
		return
	if p==null and slots(h)[i]!="special":
		return
	if not g.docked_near(h):
		return g.notify("Bring the ship to a Shipyard or a Home City to change its parts.","ff9a7a")
	if p!=null:
		swap(h,i,p)
	elif h.parts[i]!=null:
		stash.append(h.parts[i])
		var f0=h.hp/h.maxhp
		h.parts[i]=null
		g.apply_ship(h)
		h.hp=h.maxhp*f0
	g.play("build")
func best_for(h,i):
	var s=slots(h)[i]
	var l=stash.filter(func(p): return p.s==s)
	l.sort_custom(func(a,b): return score(a)>score(b))
	return l
func score(p):
	return (strength(p) if p.s!="special" else sfac(p)+(2.0 if p.q==4 else 0.0))
func worth(p):
	# in credits, from what it would take to make
	var c=cost(p.s,p.t)
	var v=0.0
	for k in c:
		v+=c[k]*(1.0 if k=="cr" else Data.PRICE[k])
	return v*QK[p.q]*(1.0+.35*max(0,p.q-1))*(.5 if p.get("dm",false) else 1.0)
func cost(s,t):
	var o={}
	for k in BASE[s]:
		o[k]=int(BASE[s][k]*CK[t]*(1.0 if k=="cr" else .8))
	return o
func top_tier():
	var n=1
	for i in range(2,6):
		if g.tech.has("mark%d"%i):
			n=i
	return n
func craft(s,k,t):
	var c=cost(s,t)
	if not g.wd.bubbles().any(func(y): return y.kind=="shipyard" and y.hp>0):
		return g.notify("Parts are made at a Shipyard.","ff9a7a")
	if queue.size()>=3:
		return g.notify("The workshop already has three jobs waiting.","ff9a7a")
	if not g.can(c):
		return g.notify("Not enough materials.","ff9a7a")
	g.pay(c)
	queue.append({p=make(s,k,t),t=12.0+9.0*t})
	g.play("click")
func break_down(p):
	if not p in stash:
		return
	var c=cost(p.s,p.t)
	var o=[]
	stash.erase(p)
	for k in c:
		if k!="cr":
			var n=int(c[k]*.45*(.6 if p.get("dm",false) else 1.0))
			g.res[k]+=n
			o.append("%d %s"%[n,Data.RNAME[k].to_lower()])
	g.play("salvage")
	g.hud.toast("Broken down: "+", ".join(o)+".","d0b48a")
# spares that nothing in the fleet would swap for. the rare and the one-offs are always kept
func outclassed():
	var low={}
	for h in g.all_ships():
		if h.side!=0 or h.drone!=null or not SLOTS.has(h.cls):
			continue
		for i in h.parts.size():
			var k=slots(h)[i]
			var v=score(h.parts[i]) if h.parts[i]!=null else -1.0
			low[k]=min(low.get(k,1e9),v)
	return stash.filter(func(p): return p.q<3 and p.s!="special" and low.has(p.s) and score(p)<=low[p.s])
func clear_spares(hush=false):
	var l=outclassed()
	var got={}
	for p in l:
		var c=cost(p.s,p.t)
		stash.erase(p)
		for k in c:
			if k!="cr":
				var n=int(c[k]*.45*(.6 if p.get("dm",false) else 1.0))
				g.res[k]+=n
				got[k]=got.get(k,0)+n
	if hush:
		return
	var o=[]
	for k in got:
		o.append("%d %s"%[got[k],Data.RNAME[k].to_lower()])
	g.play("salvage")
	g.hud.toast("%d spares broken down: %s."%[l.size(),", ".join(o)],"d0b48a")
func sell(p):
	if p in stash and p.q<4:
		stash.erase(p)
		var v=int(worth(p)*.45)
		g.res.cr+=v
		g.play("trade")
		g.hud.toast("Sold for %d credits."%v,"8fd07a")
		g.gr.gain("rusk",6)
func mend_cost(p):
	var c=cost(p.s,p.t)
	var o={}
	for k in c:
		o[k]=int(c[k]*.28)
	return o
func mend(p):
	var c=mend_cost(p)
	if not g.can(c):
		return g.notify("Not enough materials.","ff9a7a")
	g.pay(c)
	p.dm=false
	g.play("build")
	g.gr.gain("mara",8)
	for h in g.all_ships():
		if h.side==0 and p in h.parts:
			g.apply_ship(h)
func price(q):
	return int(worth(q)*1.7*(1.0-min(.25,g.gr.v("trade")*2.0+g.cf("rusk",.01))))
func buy(p):
	var c=price(p)
	if not p in stock or g.res.cr<c:
		return g.notify("Not enough credits.","ff9a7a")
	g.res.cr-=c
	stock.erase(p)
	stash.append(p)
	g.play("trade")
	g.gr.gain("rusk",6)
# ---- what turns up, and where
func roll(t,luck=0.0,boss=false):
	var s=["guns","shield","plate","engine","special"].pick_random()
	var ks=KIND[s].keys().filter(func(x): return int(KIND[s][x][2].get("from",1))<=t+int(boss))
	var k=ks.pick_random()
	var r=randf()-luck
	var q=3 if r<.07 else 2 if r<.30 else 1 if r<.80 else 0
	return make(s,k,clampi(t+(1 if randf()<.15+luck*.5 else 0),1,6),max(q,2) if boss else q,not boss and randf()<.45)
func found(p,where=""):
	stash.append(p)
	g.notify("%s: %s. It's in the hangar."%[where if where!="" else "Found",full(p)],QCOL[p.q])
	g.play("good")
func drop_tier():
	return clampi(g.tier_()+(1 if randf()<.2 else 0)-(1 if randf()<.35 else 0),1,6)
# ---- time passing
# ---- the yards see to it: whatever is furthest behind is made, and fitted when a ship is by a yard
var keep=false
var keep_t=0.0
var fitted=0
var fitted_t=0.0
func behind():
	# every slot on every warship that carries something older than the best that can be made, the worst first: [ship, slot, mark]
	var top=top_tier()
	var o=[]
	for h in g.all_ships():
		if h.side!=0 or h.drone!=null or not SLOTS.has(h.cls) or not g.warship(h):
			continue
		var sl=slots(h)
		for i in sl.size():
			var p=h.parts[i] if i<h.parts.size() else null
			if p!=null and p.q>=4 or p==null and sl[i]=="special":
				continue
			# a fine old one can be as good as a plain new one, and then there's nothing to put right
			if p!=null and score(p)>=score({s=sl[i],k=p.k,t=top,q=1,dm=false})-.02:
				continue
			o.append([h,i,0 if p==null else int(p.t)-int(p.get("dm",false))])
	o.sort_custom(func(a,b): return a[2]<b[2])
	return o
func see_to_it(dt):
	if not keep:
		return
	keep_t-=dt
	fitted_t-=dt
	if fitted_t<=0.0:
		fitted_t=300.0
		if fitted>0:
			g.say("The yards have fitted %d better part%s to the fleet."%[fitted,"" if fitted==1 else "s"],"8fd07a")
		fitted=0
		if stash.size()>60:
			tidy()
	if keep_t>0.0:
		return
	keep_t=2.0
	var L=behind()
	# what's on the shelves goes to whoever is in reach and worst off
	var n=0
	for q in L:
		if n>=6:
			break
		var h=q[0]
		if h is Mem or not is_instance_valid(h) or h==g.pilot or not g.docked_near(h):
			continue
		var b=best_for(h,q[1]).filter(func(p): return not p.get("dm",false))
		if b.is_empty() or (h.parts[q[1]]!=null and score(b[0])<=score(h.parts[q[1]])+.02):
			continue
		swap(h,q[1],b[0])
		n+=1
		fitted+=1
	# and the next one is made, of the kind she already has, if it leaves enough by for everything else
	if queue.size()>=2:
		return
	var want={}
	for q in L:
		want[slots(q[0])[q[1]]]=int(want.get(slots(q[0])[q[1]],0))+1
	for q in stash+queue.map(func(x): return x.p):
		if int(q.t)>=top_tier() and not q.get("dm",false) and want.has(q.s):
			want[q.s]-=1
	if not g.wd.bubbles().any(func(y): return y.kind=="shipyard" and y.hp>0):
		return
	for q in L:
		var s=slots(q[0])[q[1]]
		if want.get(s,0)<=0:
			continue
		var c=cost(s,top_tier())
		if c.keys().any(func(k): return g.res.get(k,0.0)<c[k]*2.5):
			continue
		g.pay(c)
		var p=q[0].parts[q[1]] if q[1]<q[0].parts.size() else null
		queue.append({p=make(s,p.k if p!=null and KIND[s].has(p.k) else KIND[s].keys()[0],top_tier()),t=12.0+9.0*top_tier(),own=true})
		return
func swap(h,i,p):
	stash.erase(p)
	while h.parts.size()<slots(h).size():
		h.parts.append(null)
	if h.parts[i]!=null:
		stash.append(h.parts[i])
	var f0=h.hp/h.maxhp
	h.parts[i]=p
	g.stats_.fitted=g.stats_.get("fitted",0)+1
	g.apply_ship(h)
	h.hp=h.maxhp*f0
func tidy():
	# the old ones, broken down for what's in them
	if outclassed().size()>0:
		clear_spares(true)
func tick(dt):
	see_to_it(dt)
	if queue.size()>0:
		var y=g.wd.bubbles().filter(func(c): return c.kind=="shipyard" and c.hp>0)
		if y.size()>0:
			queue[0].t-=dt*(1.0+.10*(y.map(func(c): return c.level).max()-1)+g.gr.v("yard"))*(1.0+.4*(y.size()-1))
			if queue[0].t<=0:
				var p=queue[0].p
				var own_=queue[0].get("own",false)
				queue.pop_front()
				var r=randf()-g.cf("mara",.015)-g.gr.v("craft")
				p.q=3 if r<.04 else 2 if r<.22 else 1
				stash.append(p)
				g.gr.gain("mara",5)
				if not own_:
					g.quiet("%s is ready in the hangar."%full(p),QCOL[p.q],p.q>1)
	stock_t-=dt
	if stock_t<=0:
		restock()
	# people sign on when life in the cities is good
	var room=40.0+12.0*g.total_bubbles()
	var md=0.0
	var M=g.wd.bubbles()
	for c in M:
		md+=c.mood
	md=md/max(1,M.size())
	if hands<room:
		hands+=dt*(.035+.010*M.size())*(md/60.0)*(1.0+g.gr.v("hands"))*(.4 if g.res.food<5 else 1.0)
	for q in lost:
		if q.get("tow",0.0)>0:
			q.tow-=dt
			if q.tow<=0:
				bring_back(q)
	lost=lost.filter(func(q): return not q.get("done",false))
func local(dt):
	# crews and repair drones, in whichever area is current
	for h in g.ships:
		if h.side!=0 or h.cls=="fighter" or not h.duty.is_empty():
			continue
		var n=need(h)
		if h.crew<n and hands>=1.0 and g.near_home(h):
			var t=min(min(n-h.crew,hands),dt*3.0)
			h.cacc+=t
			hands-=t
			if h.cacc>=1.0:
				h.crew=min(n,h.crew+int(h.cacc))
				h.cacc=fmod(h.cacc,1.0)
				if h.crew>=n:
					g.apply_ship(h)
		if h.fx.get("mend",0.0)>0 and h.hp>0 and h.hp<h.maxhp and g.T-h.hitT>3.0:
			h.hp=min(h.maxhp,h.hp+h.maxhp*h.fx.mend*dt)
func restock():
	stock_t=randf_range(260,380)
	var n=3+int(g.mine().size()>6)+int(g.factions[0].pact)
	var t=progress()
	stock=[]
	for i in n:
		var p=roll(clampi(t-(1 if randf()<.4 else 0),1,5))
		p.q=mini(p.q,2 if not g.factions[0].ally else 3)
		p.t=mini(p.t,5)
		stock.append(p)
	if g.factions[1].ally:
		var p=make("shield",["deep","quick"].pick_random(),mini(5,t+1),2)
		stock.append(p)
func progress():
	var m=1
	for i in g.areas.size():
		if g.areas[i].seen and g.areas[i].won:
			m=max(m,Data.AREAS[i].t)
	return m
func upkeep():
	var v=0.0
	for h in g.all_ships():
		if h.side==0 and h.cls in SLOTS:
			v+=.024*h.crew+.016*h.fx.get("run",5.0)*Data.SHIP[h.cls].cap
	return v
# ---- losing a ship
func ship_lost(h,by):
	var rec={c=h.cls,nm=h.nm,t=h.title,xp=h.xp,kl=h.kl,rk=h.rk,tr=h.tr,crew=h.crew,parts=h.parts.duplicate(),off=h.officer,ar=h.ar}
	if h.officer!="":
		g.quiet(Data.CREW[h.officer].name+" got out in the last pod.","ffb08a")
	var D=g.diff
	var name="The "+h.nm.trim_prefix("The ") if h.nm!="" else "Your "+h.title.to_lower()
	if h.title=="Wayfarer":
		rec.tow=45.0
		rec.crew=3
		lost.append(rec)
		g.notify("The Wayfarer is crippled. She's being towed home.","ff9a7a")
		return
	if h.cls in ["miner","freighter","salvager","fighter"]:
		return
	match D:
		0:
			rec.tow=90.0
			rec.crew=int(h.crew*.8)
			lost.append(rec)
			g.notify(name+" is crippled, and under tow.","ff9a7a")
		1:
			rec.crew=int(h.crew*.4)
			hands+=h.crew*.3
			var idx=range(rec.parts.size()).filter(func(i): return rec.parts[i]!=null)
			idx.shuffle()
			for i in mini(idx.size(),randi()%3):
				var p=rec.parts[idx[i]]
				rec.parts[idx[i]]=null if p.s=="special" else make(p.s,standard_kind(p.s),1)
			for p in rec.parts:
				if p!=null and randf()<.35:
					p.dm=true
			rec.need=1
			lost.append(rec)
			g.notify(name+" is lost. What's left can be rebuilt from the Fleet page.","ff7a5c")
		2:
			hands+=h.crew*.25
			g.sv.add(h.position,h.cls,h.vel,0,rec.parts.filter(func(p): return p!=null and (p.t>1 or p.q>1) and randf()<.75),name)
			g.notify(name+" is gone. Her parts are still in the wreck, if you hurry.","ff7a5c")
		3:
			g.notify(name+" is gone, with everyone aboard.","ff7a5c")
func standard_kind(s):
	return {guns="pulse",shield="bubble",plate="layered",engine="ion"}[s]
func rebuild_cost(q):
	var o={}
	for k in Data.SHIP[q.c].cost:
		o[k]=int(Data.SHIP[q.c].cost[k]*.5)
	return o
func rebuild(q):
	var c=rebuild_cost(q)
	if not g.can(c):
		return g.notify("Not enough materials.","ff9a7a")
	if g.cap_used()+Data.SHIP[q.c].cap>g.cap_max():
		return g.notify("There's no berth free for her.","ff9a7a")
	g.pay(c)
	q.erase("need")
	q.tow=25.0+Data.SHIP[q.c].time*.4
	g.play("build")
func rebuild_all():
	# the biggest first, for as long as there's enough
	var L=lost.filter(func(q): return q.has("need"))
	L.sort_custom(func(a,b): return Data.SHIP[a.c].cap>Data.SHIP[b.c].cap)
	var n=0
	for q in L:
		if not g.can(rebuild_cost(q)) or g.cap_used()+Data.SHIP[q.c].cap>g.cap_max():
			continue
		rebuild(q)
		n+=1
	return n
func bring_back(q):
	var o=g.cur
	g.wd.enter(int(q.get("ar",0)))
	if g.yards().is_empty():
		g.wd.enter(0)
	bring_(q)
	g.wd.enter(o)
func bring_(q):
	q.done=true
	var y=g.yards()
	var c=y[0] if y.size() else g.seat()
	var h=g.add_ship(q.c,0,c.position+Vector3(0,3,c.radius()+9))
	h.title=q.t
	h.nm=q.nm
	h.xp=q.xp
	h.kl=q.kl
	h.rk=q.rk
	h.tr=q.tr
	h.crew=q.crew
	h.parts=q.parts
	g.apply_ship(h)
	h.hp=h.maxhp*(.5 if g.diff==0 or q.t=="Wayfarer" else .8)
	g.notify("%s is back in dock."%("The "+h.nm.trim_prefix("The ") if h.nm!="" else "The "+h.title),"8fd07a")
# ---- a bigger hull for a ship you like
func grow_cost(h,n):
	var o={}
	for k in Data.SHIP[n].cost:
		o[k]=int(max(0.0,Data.SHIP[n].cost[k]-Data.SHIP[h.cls].cost.get(k,0)*.6))
	return o
func grow_why(h,n):
	var w=g.why_ship(n)
	if w!="":
		return w
	if h.rk<1 and Data.SHIP[n].cap>2:
		return "Her crew need to be seasoned first."
	if g.cap_used()-Data.SHIP[h.cls].cap+Data.SHIP[n].cap>g.cap_max():
		return "No berth big enough. Build or upgrade a Citadel."
	if not g.wd.bubbles().any(func(y): return y.kind=="shipyard"):
		return "Needs a Shipyard."
	return ""
func regear(old,sl):
	# move what fits into the new slots, keep the rest
	var np=[]
	for s in sl:
		var p=null
		for q in old:
			if q!=null and q.s==s:
				p=q
				break
		if p!=null:
			old.erase(p)
		elif s!="special":
			p=make(s,standard_kind(s),1)
		np.append(p)
	for q in old:
		if q!=null:
			stash.append(q)
	return np
func grow(h,n):
	var c=grow_cost(h,n)
	if grow_why(h,n)!="" or not g.can(c):
		return
	if not g.docked_near(h):
		return g.notify("Bring her to a Shipyard first.","ff9a7a")
	g.pay(c)
	var s2=g.add_ship(n,0,h.position)
	for k in ["nm","xp","kl","rk","tr","crew","group","officer"]:
		s2.set(k,h.get(k))
	if s2.nm=="":
		g.yd.christen(s2)
	s2.parts=regear(h.parts.duplicate(),SLOTS[n])
	s2.quaternion=h.quaternion
	g.apply_ship(s2)
	s2.hp=s2.maxhp
	s2.sh=s2.maxsh
	g.gone(h)
	g.sel.erase(h)
	h.queue_free()
	g.sel.append(s2)
	s2.sel=true
	g.hud.hship=s2
	g.play("good")
	g.notify("The %s has a new hull. She's %s now."%[s2.nm.trim_prefix("The "),Data.an(Data.SHIP[n].name.to_lower())],"f2c46d")
# ---- the Wayfarer is rebuilt, never replaced
func way_cost(h):
	var o={}
	for k in Data.WAYC[h.stage+1]:
		o[k]=int(Data.WAYC[h.stage+1][k]*lerpf(1.0,g.pace,.7))
	return o
func way_why(h):
	if h.stage>=2:
		return "done"
	var n=Data.WAYH[h.stage+1]
	var hl=0
	for c in g.wd.bubbles():
		if c.owner_id==0 and c.kind=="home":
			hl=maxi(hl,c.level)
	if hl<n:
		return "Home City has to reach level %d first. It's level %d."%[n,hl]
	if domes(h).has(""):
		return "Grow a Terrashell in every place she has for one first."
	if not g.docked_near(h):
		return "Bring her in to a Shipyard or a Home City."
	return ""
func way_up(h):
	var c=way_cost(h)
	if way_why(h)!="" or not g.can(c):
		return
	g.pay(c)
	restage(h,h.stage+1)
	h.hp=h.maxhp
	h.sh=h.maxsh
	g.play("work")
	g.hud.big(Data.WAYN[h.stage])
	g.notify("The Wayfarer has been rebuilt. People came out onto the glass to watch her leave the dock.","f2c46d")
func domes(h):
	var d=h.get_meta("domes",[]) if h.has_meta("domes") else []
	while d.size()<Data.WAYD[h.stage]:
		d.append("")
	h.set_meta("domes",d)
	return d
func dome_cost(h):
	var o={}
	for k in Data.WDC:
		o[k]=int(Data.WDC[k]*[1.0,2.6,6.0][h.stage]*lerpf(1.0,g.pace,.7)*g.cost_k())
	return o
func dome_why(h,k):
	if not g.wd.bubbles().any(func(c): return c.owner_id==0 and c.kind==k):
		return "You need %s of your own first."%Data.an(Data.CITY[k].name)
	if k in domes(h):
		return "She already carries one."
	if not g.docked_near(h):
		return "Bring her in to a Shipyard or a Home City."
	return ""
func plant(h,i,k):
	var c=dome_cost(h)
	if dome_why(h,k)!="" or not g.can(c):
		return
	g.pay(c)
	domes(h)[i]=k
	g.apply_ship(h)
	h.kit=""
	h.dress(slots(h))
	g.play("build")
	g.notify("%s is growing aboard the Wayfarer."%Data.An(Data.WDOME[k].n.to_lower()),"9fe0a8")
func wfx(h,k):
	var v=0.0
	if h.cls!="scout" or h.side!=0:
		return v
	for d in domes(h):
		if d!="" and Data.WDOME[d].fx.has(k):
			v+=Data.WDOME[d].fx[k]
	return v
func restage(h,st):
	var old=h.parts.duplicate()
	h.stage=st
	domes(h)
	h.parts=regear(old,slots(h))
	h.remodel()
	g.apply_ship(h)
# ---- officers
const OFF={iona="Quicker and turns better",mara="Repairs faster, and her own crew patch the hull",rusk="Finds more in every wreck",voss="Hits harder",nyra="Takes less damage",orin="Stronger shields"}
func post(h,k):
	h=g.wd.real(h)
	for s in g.all_ships():
		if s.side==0 and s.officer==k:
			s.officer=""
			g.apply_ship(s)
	if h!=null:
		h.officer=k
		g.apply_ship(h)
	g.play("click")

