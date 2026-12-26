class_name Gates
extends RefCounted
# every wormhole is held by something old. beat it and the way is open, to you and to everybody else
const ORDER=["lock","mirror","choir","rib","cantor","unheard","cathedral"]
const INFO={
	lane=["Nobody","The lane is open.","","Nothing in particular."],
	lock=["The Keeper","A lighthouse at the end of a road nobody uses.","Its beam burns whatever it touches, so keep moving round with it. Put out all three lamps before the first relights, and the tower opens.","Split up and take the lamps together. Quick ships."],
	mirror=["The Mirror","It shows you yourself, and it doesn't like what it sees.","Every so often it copies some of your ships. While a copy lives, the Mirror is glass: it barely scratches, and it throws part of every hit back. Kill the copies first.","A big fleet makes big copies. Bring a few hard hitters rather than a crowd."],
	reed=["The Reed","One blade, very fast, with a taste for the weak.","It draws a line before it charges. Get off the line. If there's a rock on it, it will hit the rock.","Fight it among rocks. Repeaters, and nobody left on their own."],
	choir=["The Choir","A great bell and the five who sing to it.","Each singer does one thing: one guards, one mends, one calls, one slows your guns, one shouts. Silence them in the order you can bear. When the bell rings, put a rock between you and it.","Pick your order. Fast engines."],
	cantor=["The Cantor","One thing in two halves: the old Bell below, the Cantor above.","The Cantor sings one song at a time: guard, mend, call, slow or shout. While it lives the Bell cannot be finished. Silence the Cantor and it sings itself back in twenty seconds, so bring the Bell down before then. When the Bell rings alone, put a rock between you and it.","Two groups, or one fast one."],
	rib=["The Long Rib","It doesn't wait at the gate. It comes to you.","A spine with a furnace in its head. It winds round your city and squeezes. Break its ribs one by one: every one you break slows it and opens the head.","Heavy cannon on the ribs. Stay out of its mouth."],
	unheard=["The Unheard","There's nothing there. Keep telling yourself that.","Three shapes in the dark, and only one is real. The others burst. When it takes hold of a ship, hit it until it lets go.","Spread out and search. Interceptors. Long lances."],
	cathedral=["The Cathedral","Every window is lit and there is nobody inside.","Stay off its sides when the guns run out, and out from in front of the rose window when it glows. Stop the bell and it can be hurt. Then it starts to pull.","Heavy plating, torpedoes, and room to run."],
	throne=["The Crimson Throne","Where the red light comes from.","Five lamps and a fleet that won't leave it. Then it stands up.","Everything you have, and everything you've learned from the others."],
	fort=["A Dominion gatehouse","They beat what was here, and moved in.","Two generators keep its shield up. Put them out, then the core.","The same ships that beat a gatekeeper."],
	post=["Dominion outpost","A foot in your door.","Two generators keep its shield up.","Warships, before it's finished."]}
const KD={rib=2.4,reed=.70,choir=.72,cantor=.72,cathedral=.88,throne=.85,lock=.9,mirror=.85,unheard=.72}
const HP=[0,4000,10000,20000,34000,52000,78000]
const DPS=[0,15,35,65,105,150,210]
const REC=[0,1500,4200,8500,15000,24000,33000]
var g
static var st={}
var f=null
var sleepers=[]
static func key(a,b):
	return "%d-%d"%[mini(a,b),maxi(a,b)]
static var ed_=[]
static var ed_of=null
static func edges():
	# the same list until there's another map
	if not is_same(ed_of,Data.AREAS):
		ed_of=Data.AREAS
		ed_=[]
		next_={}
		for i in Data.AREAS.size():
			next_[i]=[]
		for i in Data.AREAS.size():
			for k in Data.AREAS[i].to:
				ed_.append([i,k])
				next_[i].append(k)
				next_[k].append(i)
	return ed_
static var next_={}
static func beside(i):
	edges()
	return next_[i]
const AT={"0-1":"lock","0-2":"mirror","0-3":"choir","1-4":"unheard","1-5":"cantor","2-5":"cathedral","2-6":"lock","3-6":"mirror","3-7":"rib","4-8":"cathedral","5-8":"mirror","5-9":"rib","6-9":"unheard","6-10":"cathedral","7-10":"lock","8-11":"choir","9-11":"lock","9-12":"unheard","10-12":"choir","11-13":"rib","12-13":"mirror"}
static func kind(a,b):
	return "lane" if Data.lane(a,b) else Data.GATE.get(key(a,b),"lock")
static func step(a,b):
	# how hard a gate is: one step up for each galaxy, and the door out of a galaxy one step harder again. the Throne is the last
	var k=mini(Data.gal_of(a),Data.gal_of(b))
	if a==13 or b==13:
		return 6
	return mini(6,k+2) if Data.is_exit(a,b) else mini(6,k+1)
func reset():
	st={}
	f=null
	sleepers=[]
func clear():
	f=null
	sleepers=[]
func dump():
	return {st=st,og=og}
func undump(d):
	st=d.get("st",{}) if not d.is_empty() else {}
	og=d.get("og",{t=0.0,n=0}) if not d.is_empty() else {t=0.0,n=0}
# the Old Gate by home: sealed by a hex field. Offer crystals at the toll collar and the glyph dials turn
var og={t=0.0,n=0}
func og_open():
	return g.T<float(og.get("t",0.0))
func og_cost():
	return {crystal=int((260+220*int(og.n))*g.pace),energy=int((400+300*int(og.n))*g.pace)}
func og_offer():
	var c=og_cost()
	if og_open() or not g.can(c):
		return
	g.pay(c)
	og.t=g.T+600.0
	og.n=int(og.n)+1
	g.play("victory")
	g.hud.big("The Old Gate opens")
	if og.n==1:
		g.hg.found(g.hg.relic(["lock","choir","rib","unheard","cathedral","cantor"].pick_random(),clampi(g.tier_()+1,1,6)),"Left behind in the Old Gate")
	g.notify("The glyph dials turn and the hex field parts. Traders will come through for ten minutes.","b9a8ff")
func og_income():
	return (6.0+3.0*g.tier_()) if og_open() else 0.0
# by: 0 you beat it, 1 the Dominion did and moved in, 2 you have since thrown them out
func open(a,b):
	if Data.lane(a,b):
		return true
	if g.ind.barred(a,b):
		return g.free
	var q=st.get(key(a,b),{})
	return g.free or (q.get("dead",false) and (int(q.by)!=1 or g.rv.over!=""))
func opened(a,b):
	return Data.lane(a,b) or g.free or st.get(key(a,b),{}).get("dead",false)
func holder(a,b):
	return kind(a,b) if g.ind.barred(a,b) else "fort" if opened(a,b) and not open(a,b) else kind(a,b)
# a beaten gate is yours. it can be made to pay its way, or to watch the lanes
const USE={toll=["Toll gate","Traders pay to come through. Credits every second, more for a harder gate."],watch=["Watch gate","Its old guns turn outward. Raids come 10% less often for each one, and the guns fire on anything hostile nearby."]}
func held(a):
	var o=[]
	for k in st:
		if st[k].get("dead",false) and int(st[k].get("by",0))!=1 and str(a) in k.split("-"):
			o.append(k)
	return o
func use_cost(k):
	var n=int(st[k].get("n",1))
	return {cr=int(900*pow(1.7,n)*g.pace),metal=int(300*pow(1.6,n)*g.pace)}
func set_use(k,u):
	var c=use_cost(k)
	if not g.can(c) or st[k].get("use","")!="":
		return
	g.pay(c)
	st[k].use=u
	g.play("build")
	g.notify("%s: the gate is now a %s."%[k,USE[u][0].to_lower()],"f2c46d")
func toll():
	var t=og_income()
	for k in st:
		if st[k].get("use","")=="toll":
			t+=1.2*(1.0+int(st[k].get("n",1)))
	return t
func watches():
	var t=0
	for k in st:
		if st[k].get("use","")=="watch":
			t+=1
	return t
func beaten():
	var n=0
	for k in st:
		if st[k].dead and int(st[k].by)!=1:
			n+=1
	return n
func strength(a,b):
	var s=step(a,b)
	return HP[s]
func door(a,b):
	# on maps with the longer beginning each guardian in the first galaxy is more of a fight than the last, and the one at the way out most of all
	if not Data.wide or mini(Data.gal_of(a),Data.gal_of(b))>0 or Data.lane(a,b):
		return 1.0
	return 2.2 if Data.is_exit(a,b) else 1.0+.8*g.wr.asks(a,b)
func rec(a,b):
	return int(REC[step(a,b)]*door(a,b)*g.fn.press()*[.85,1.0,1.1,1.22][g.diff]*(.75 if Data.is_exit(a,b) and mini(Data.gal_of(a),Data.gal_of(b))==0 else 1.0))
# ---- putting them at their gates
func place():
	clear()
	for q in g.portals:
		if not open(g.cur,q.to) and not g.ind.barred(g.cur,q.to) and (g.exit_ready(g.cur,q.to) or opened(g.cur,q.to)):
			wake_body(holder(g.cur,q.to),key(g.cur,q.to),step(g.cur,q.to),q.pos-q.pos.normalized()*30.0,q)
	# the thing at the door out of a galaxy wears that galaxy's colours
	for b in sleepers:
		if b.p==null or b.kind=="fort" or not Data.is_exit(g.cur,b.p.to):
			continue
		var k=mini(Data.gal_of(g.cur),Data.gal_of(b.p.to))
		b.final=k
		var T=Data.THEMES[Data.GAL[k].theme]
		if k==0:
			for s_ in b.parts:
				if g.valid(s_):
					s_.maxhp*=.75
					s_.hp=s_.maxhp
		if k==0:
			b.dps*=.8
		if T.paint!="":
			for s_ in b.parts:
				if g.valid(s_):
					s_.repaint(T.paint)
		if g.valid(b.s):
			# a halo in the galaxy's colour, so you know this one is the door out
			var m=ShaderMaterial.new()
			m.shader=load("res://shaders/sprite.gdshader")
			m.set_shader_parameter("col",Vector3(T.glow[0],T.glow[1],T.glow[2]))
			m.set_shader_parameter("core",.06)
			m.set_shader_parameter("rays",.6)
			m.set_shader_parameter("fade",.55)
			var q=QuadMesh.new()
			q.size=Vector2(2,2)
			var n=MeshInstance3D.new()
			n.mesh=q
			n.material_override=m
			n.scale=Vector3.ONE*b.s.size()*2.2
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			b.s.add_child(n)
const BL={n_flagship=60.0,b_mirror=46,b_cbell=26.0,b_cvoice=10.0,b_post=40,b_fort=36,b_pylon=10.0,nemesis=34.0,b_keeper=44.0,b_lamp=8.0,b_reed=38.0,b_bell=26.0,b_voice=10.0,b_riba=26.0,b_ribs=15.0,b_ribt=20.0,b_manta=38.0,b_cath=78.0,b_throne=70.0}
func part(b,cls,role,hp,off,vis=1.0,side=4,body=""):
	var s=g.add_ship(cls,side,b.c+off,true)
	if body!="":
		s.body=body
		s.blen=BL[body]
		s.remodel()
	s.boss=b
	s.role=role
	s.vis=vis
	s.mi.scale*=vis
	s.off=off
	s.maxhp=hp
	s.hp=hp
	s.maxsh=0.0
	s.sh=0.0
	s.home=s.position
	b.parts.append(s)
	if side==1 and not City.std(s.mi.mesh):
		s.mi.material_override=red()
	return s
static var _red
static func red():
	if _red==null:
		_red=City.city_mat()
		_red.set_shader_parameter("tscale",.3)
		_red.set_shader_parameter("gain",1.1)
		_red.set_shader_parameter("tint",Color(1.25,.42,.36))
	return _red
func wake_body(k,key_,n,c,portal):
	var D=[.8,1.0,1.15,1.35][g.diff]*g.ng_k()
	var H=HP[n]*D*(.9 if k=="throne" else 1.0)
	var b={kind=k,key=key_,n=n,c=c,parts=[],on=false,t=0.0,p=portal,dps=DPS[n]*D*KD.get(k,1.0)*(.8 if n==1 else 1.0),quiet=0.0,hid=false,adds=0,cnt=0,H=H,ph=0,open=0.0,ang=randf()*TAU,n2=0,say=""}
	match k:
		"lock":
			b.s=part(b,"core","core",H*.42,Vector3.ZERO,1.7,4,"b_keeper")
			for i in 3:
				part(b,"node","lamp",H*.095,Vector3(cos(i*TAU/3)*34,(i-1)*9.0,sin(i*TAU/3)*34),1.5,4,"b_lamp")
		"mirror":
			b.s=part(b,"core","core",H*.50,Vector3.ZERO,1.0,4,"b_mirror")
		"reed":
			b.s=part(b,"corvette","core",H*.44,Vector3.ZERO,.95,4,"b_reed")
			b.s.maxsh=H*.10
			b.s.sh=b.s.maxsh
		"choir":
			b.s=part(b,"cruiser","core",H*.40,Vector3(0,6,0),1.7,4,"b_bell")
			for i in 5:
				var v=part(b,"node","voice",H*.066,Vector3(cos(i*TAU/5)*30,-2,sin(i*TAU/5)*30),1.7,4,"b_voice")
				v.song=SONG[i]
		"cantor":
			b.s=part(b,"cruiser","core",H*.40,Vector3(0,6,0),1.7,4,"b_cbell")
			var v=part(b,"node","voice",H*.30,Vector3(0,24,0),4.2,4,"b_cvoice")
			v.song="mend"
			b.sg=0
			b.sgt=9.0
			b.rv=-1.0
		"rib":
			b.s=part(b,"flagship","core",H*.50,Vector3.ZERO,1.15,4,"b_riba")
			for i in 7:
				part(b,"gun","rib",H*.072,Vector3(0,0,-13.0-i*8.6),1.15,4,"b_ribs")
			part(b,"gun","tail",H*.06,Vector3(0,0,-76.0),1.15,4,"b_ribt")
		"unheard":
			b.s=part(b,"frigate","core",H*.64,Vector3.ZERO,1.25,4,"b_manta")
			hide(b)
		"cathedral":
			b.s=part(b,"flagship","core",H*.54,Vector3.ZERO,1.35,4,"b_cath")
			part(b,"gun","port",H*.10,Vector3(9.6,-6.0,0),1.5)
			part(b,"gun","star",H*.10,Vector3(-9.6,-6.0,0),1.5)
			part(b,"node","heart",H*.14,Vector3(0,8.5,11.6),1.3,4,"b_lamp")
			part(b,"node","rose",H*.12,Vector3(0,2.5,13.6),1.0,4,"b_lamp")
		"throne":
			b.s=part(b,"core","core",H*.56,Vector3.ZERO,2.6,1,"b_throne")
			if g.vy.duel() and key_=="":
				# she has had the lamps put out, and come to meet you herself
				b.duel=true
				var v=part(b,"flagship","duel",H*.36,Vector3(0,6,64),1.0,1,"n_flagship")
				v.nm="Red Argument"
			else:
				for i in 5:
					part(b,"node","lamp",H*.07,Vector3(cos(i*TAU/5)*72,(i%3-1)*16.0,sin(i*TAU/5)*72),2.4,1,"b_lamp")
		"fort":
			b.s=part(b,"core","core",H*.40,Vector3.ZERO,1.9,1,"b_fort")
			for i in 2:
				part(b,"node","lamp",H*.15,Vector3(30 if i else -30,2,0),1.4,1,"b_pylon")
			for i in 4:
				part(b,"gun","gun",H*.065,[Vector3(14,5.4,6),Vector3(-6,5.4,14),Vector3(-14,5.4,-6),Vector3(6,5.4,-14)][i],1.1,1)
		"post":
			b.s=part(b,"core","core",H*.5,Vector3.ZERO,1.5,1,"b_post")
			for i in 2:
				part(b,"node","lamp",H*.14,Vector3(24 if i else -24,2,0),1.1,1,"b_pylon")
			for i in 3:
				part(b,"gun","gun",H*.07,[Vector3(-8,6.6,0),Vector3(7.5,5.8,7.5),Vector3(-1,6.0,-9)][i],.9,1)
	for s in b.parts:
		s.title=INFO[k][0] if s.role=="core" else {lamp="Shield generator" if k in ["post","fort"] else "Lamp",gun="Battery",heart="The great bell",rose="The rose window",port="Port guns",star="Starboard guns",rib="Rib",tail="Tail",voice="Voice",duel="Castellan Vey"}[s.role] if s.role!="voice" else ("The Cantor" if k=="cantor" else "The voice that "+{guard="guards",mend="mends",call="calls",slow="slows",shout="shouts"}[s.song])
		s.face(-c if c.length()>1 else Vector3.FORWARD,1,99)
	b.full=b.parts.map(func(s): return s.maxhp).reduce(func(a,x): return a+x,0.0)
	sleepers.append(b)
	shut(b)
	return b
func alive(b,role):
	return b.parts.filter(func(s): return g.valid(s) and s.role==role)
const SONG=["guard","mend","call","slow","shout"]
func sing(b,k):
	return alive(b,"voice").any(func(v): return v.song==k)
func shut(b):
	# what can be hurt right now, and by how much
	if not g.valid(b.s):
		return
	var o=b.get("open",0.0)>0.0
	b.s.res=1.0
	match b.kind:
		"post","fort":
			if alive(b,"lamp").size()>0:
				b.s.res=0.0
		"lock":
			b.s.res=1.35 if o else 1.0 if b.ph>=2 else 0.0
		"throne":
			b.s.res=1.3 if o else 1.0 if b.ph>=1 else 0.0
		"reed":
			b.s.res=1.8 if o else .85
		"mirror":
			b.s.res=.35 if alive(b,"copy").size()>0 else 1.4 if o else 1.0
		"choir":
			b.s.res=0.0 if sing(b,"guard") else 1.15 if alive(b,"voice").size()==0 else .7
		"cantor":
			b.s.res=0.0 if sing(b,"guard") else 1.15 if alive(b,"voice").size()==0 else (.12 if b.s.hp<b.s.maxhp*.12 else .7)
		"cathedral":
			b.s.res=.35 if alive(b,"heart").size()>0 else 1.5 if o else 1.0
		"rib":
			b.s.res=.30+.11*(8-alive(b,"rib").size()-alive(b,"tail").size())
		"unheard":
			b.s.res=1.25 if o else 1.0
# what has to go first, so the fleet isn't left shooting at something it can't hurt
const KEY={post="lamp",fort="lamp",lock="lamp",throne="lamp",mirror="copy",cathedral="heart",choir="voice",cantor="voice",rib="rib"}
func sense(s):
	# what a captain who's had no orders ought to be shooting at
	var b=f
	if b.get("hid",false):
		look_for(b,s)
		return null
	match b.kind:
		"lock":
			# all the lamps have to go out together, so the fleet shares itself out between them, the big ships first
			var L=alive(b,"lamp").filter(func(q): return not q.get_meta("out",false))
			if b.ph<2 and b.get("open",0.0)<=0.0 and L.size()>1:
				if s.tgt in L:
					return s.tgt
				return L[maxi(0,rank(s))%L.size()]
		"cantor":
			# the Bell can't be finished while the Cantor sings, so it's silenced when the Bell is nearly done, and then everybody turns on the Bell
			var V=alive(b,"voice")
			if V.is_empty():
				return b.s
			if sing(b,"guard") or hpf(b)<.24:
				return V[0]
	if s.order=="attack" and g.valid(s.tgt) and s.tgt.res>0.0 and not s.tgt.cloak:
		return s.tgt
	var best=null
	var bd=1e9
	for q in b.parts:
		if not g.valid(q) or q.res<=0.0 or q.cloak:
			continue
		var d=q.position.distance_to(s.position)
		if d<bd:
			bd=d
			best=q
	return best
func ours():
	return g.ships.filter(func(x): return x.side==0 and x.drone==null and x.hp>0 and x!=g.pilot and Data.SHIP[x.cls].dmg>0 and x.position.distance_to(f.c)<190.0 and not x.order in ["repair","flee"])
func rank(s):
	var W=ours()
	W.sort_custom(func(a,c): return a.size()>c.size() if a.size()!=c.size() else a.get_instance_id()<c.get_instance_id())
	return W.find(s)
func look_for(b,s):
	# somebody has to go and see which of the shapes is real. the sturdiest ships, one to each, because the others go off
	if not b.has("fake") or s.order!="idle":
		return
	var W=ours()
	W.sort_custom(func(a,c): return a.hp+a.sh>c.hp+c.sh)
	var i=W.find(s)
	var P=[b.s.position]+b.fake
	P.sort_custom(func(a,c): return a.x+a.z*.37<c.x+c.z*.37)
	if i<0 or i>=P.size():
		return
	s.order="move"
	s.goal=P[i]
	s.home=P[i]
	s.tgt=null
func key_parts(b):
	var l=alive(b,"duel" if b.get("duel",false) else KEY.get(b.kind,"")).filter(func(q): return not q.get_meta("out",false))
	if b.kind in ["choir","cantor"]:
		var gd=l.filter(func(v): return v.get("song")=="guard")
		if gd.size()>0:
			return gd
	return l
func hint(b)->String:
	if b.get("open",0.0)>0.0:
		return ""
	var n=key_parts(b).size()
	var weak=g.valid(b.s) and b.s.res<.6
	if not weak or n==0:
		if b.kind=="rib" and alive(b,"rib").size()>0:
			return "Break its ribs: %d left. Each one opens the head a little more."%(alive(b,"rib").size()+alive(b,"tail").size())
		if b.kind=="reed":
			return "It charges along the line it draws: get off the line, and hit it while it turns."
		if b.kind=="unheard":
			return "Only one shape is real. The others burst when you hit them." if b.get("hid",false) else "Hit whatever it has hold of until it lets go."
		return ""
	match b.kind:
		"post","fort":
			return "Shielded: put out the %d generator%s first."%[n,"" if n==1 else "s"]
		"lock":
			return "Put out all the lamps together: %d still lit."%n
		"throne":
			return "She draws a line before she lunges. Get off it, and hit her while she turns." if b.get("duel",false) else "Put out the lamps first: %d still lit."%n
		"mirror":
			return "Glass while its copies live: kill the %d cop%s first."%[n,"y" if n==1 else "ies"]
		"cathedral":
			return "Stop the great bell first."
		"rib":
			return "Break its ribs: %d left. Each one opens the head a little more."%(n+alive(b,"tail").size())
		"choir":
			return "The guard singer is shielding it: silence her first."
		"cantor":
			return "The Cantor sings guard: silence it, then hit the Bell before it sings back."
	return ""
func steer(b):
	# ships told to hit the boss go for what must break first, then come back to it
	if not g.valid(b.s) or b.s.res>=.6 or b.get("open",0.0)>0.0:
		return
	var K=key_parts(b)
	if K.is_empty():
		return
	for h in g.ships:
		if h.side!=0 or h==g.pilot or not g.valid(h):
			continue
		if h.tgt==b.s:
			var best=K[0]
			var bd=1e18
			for q in K:
				var d=q.position.distance_squared_to(h.position)
				if d<bd:
					bd=d
					best=q
			h.tgt=best
func left(b):
	var v=0.0
	for s in b.parts:
		if g.valid(s):
			v+=max(0.0,s.hp)
	return v/b.full
func near(p):
	var o=null
	var bd=1e9
	for b in sleepers:
		if g.valid(b.s):
			var d=b.s.position.distance_to(p)
			if d<bd:
				bd=d
				o=b
	return [o,bd]
func for_gate(to):
	for b in sleepers:
		if b.p!=null and b.p.to==to and g.valid(b.s):
			return b
	return null
func hold(L,sec):
	# whatever these ships' fleets had been told to do can wait
	for s in L:
		if not g.ad.F.has(s.group):
			continue
		var f=g.ad.F[s.group]
		if g.T>=float(f.get("free",0.0)) or sec>60.0:
			f.hold=maxf(float(f.get("hold",0.0)),g.T+sec)
func challenge(to):
	var b=for_gate(to)
	if b==null:
		return
	var l=g.fleet_for("all").filter(func(s): return s.order!="repair")
	if l.is_empty():
		return
	if b.kind=="rib":
		wake(b)
		return
	hold(l,90.0)
	g.select(null)
	for s in l:
		g.sel.append(s)
		s.sel=true
	for i in l.size():
		l[i].order="move"
		l[i].tgt=null
		l[i].goal=b.c-b.c.normalized()*36.0+g.formation(i,l.size(),l[i])
		l[i].home=l[i].goal
	g.hud.toast("The fleet is on its way to the gate.","9fd8ff")
	g.hud.refresh()
func near_(b):
	b.warned=true
	g.notify("%s is close. It sleeps until you come nearer."%INFO[b.kind][0],"b9a8ff")
	g.play("sonar")
func wake(b):
	if not b.has("pk"):
		# it has been watching you take ground all this while
		var pk=g.fn.press()
		var e_=str(b.key).split("-")
		if e_.size()==2:
			pk*=door(int(e_[0]),int(e_[1]))
		b.pk=pk
		b.H*=pk
		b.dps*=sqrt(pk)
		if b.has("full"):
			b.full*=pk
		for s in b.parts:
			if not is_instance_valid(s):
				continue
			s.maxhp*=pk
			s.hp*=pk
			s.maxsh*=pk
			s.sh*=pk
	if b.on:
		return
	b.on=true
	b.t=0.0
	b.quiet=0.0
	b.ph=0
	b.open=0.0
	b.say=""
	f=b
	if g.cur==g.view and g.pilot==null:
		g.follow=null
		g.ct_g=b.c
		g.cd_g=clampf(g.cd_g,110.0,170.0)
		g.cinematic=1.6
	g.hud.big(((AFF[aff_of(b)[0]][0]+" ") if aff_of(b).size()>0 and b.kind!="lock" else "")+INFO[b.kind][0])
	if aff_of(b).size()>0 and b.kind!="lock":
		g.notify(AFF[aff_of(b)[0]][1],"b9a8ff")
		g.notify(INFO[b.kind][2],"b9a8ff" if b.kind not in ["throne","post","fort"] else "ff9a7a")
		g.play("hush")
		g.rad.call_("hush",null)
	if b.kind=="rib":
		g.notify("%s is coming for %s."%[INFO.rib[0],g.mine()[0].title if g.mine().size()>0 else "you"],"ff7a5c")
		g.alert_p=b.c
		g.alert_t=g.T
func rest(b):
	# you left. it goes back to its place and mends
	b.on=false
	f=null
	wipe()
	g.dark=1.0
	for s in g.ships.duplicate():
		if s.side==4 and s.boss==null:
			g.gone(s)
			s.queue_free()
	for s in b.parts:
		if g.valid(s):
			s.hp=s.maxhp
			s.sh=s.maxsh
			s.position=b.c+s.off
			s.home=s.position
			s.visible=true
			s.cloak=false
	if b.kind=="unheard":
		hide(b)
	g.quiet("%s has gone back to its gate, and mended."%INFO[b.kind][0],"b9a8ff")
func foes(p,r=1e9):
	var o=g.ships.filter(func(s): return s.side==0 and s.hp>0 and s.position.distance_to(p)<r and not s.cls in Data.CIV)
	o.sort_custom(func(a,b): return a.position.distance_to(p)<b.position.distance_to(p))
	return o
func tick(dt):
	for b in sleepers.duplicate():
		if not g.valid(b.s):
			continue
		if not b.on:
			b.t+=dt
			for s in b.parts:
				if g.valid(s) and s.role!="core":
					s.position=seat_(b,s) if fixed(b,s) else b.c+s.off.rotated(Vector3.UP,b.t*.05)
			if g.valid(b.s):
				b.s.rotate_y(dt*.04 if b.s.cls=="core" else 0.0)
			if foes(b.c,50.0).size()>0:
				wake(b)
			elif not b.get("warned",false) and foes(b.c,90.0).size()>0:
				near_(b)
			continue
		b.t+=dt
		b.open=maxf(0.0,b.get("open",0.0)-dt)
		marks_tick(dt)
		var N=foes(b.s.position,230.0)
		if b.kind!="rib":
			N=N.filter(func(s): return s.position.distance_to(b.c)<185.0)
		b.quiet=0.0 if N.size()>0 else b.quiet+dt
		b.hd=float(b.get("hd",0.0))-dt
		if b.hd<=0.0:
			b.hd=1.0
			hold(N.filter(func(s): return s is Ship and s.side==0),6.0)
		if b.quiet>14.0 and b.kind!="rib":
			rest(b)
			continue
		if b.has("final") and not b.get("called",false) and g.valid(b.s) and b.s.hp<b.s.maxhp*[.4,.5,.6,.65][g.diff]:
			# half beaten, a galaxy's guardian calls its own people
			b.called=true
			var T_=Data.THEMES[Data.GAL[int(b.final)].theme]
			say(b,"%s calls for help: %s are coming."%[INFO[b.kind][0],T_.who.to_lower()],T_.col)
			for i in [2,3,3,4][g.diff]:
				var p_=b.s.position+Vector3(randf_range(-1,1),.2,randf_range(-1,1)).normalized()*60.0
				var q=g.spawn_sig(p_,null)
				if q==null:
					q=g.add_ship(["corvette","frigate","dart","frigate"][i],2,p_)
				q.order="idle"
				q.home=p_
				q.tgt=N.pick_random() if N.size()>0 else null
		shut(b)
		steer(b)
		call("do_"+{post="fort"}.get(b.kind,b.kind),b,dt,N)
		affix_tick(b,dt,N)
		blink_tick(b,dt)
		for q in alive(b,"add"):
			if g.valid(q.tgt) and q.tgt.hp>0:
				go(q,q.tgt.position,dt,22.0,2.0)
				if q.cd<=0.0 and q.position.distance_to(q.tgt.position)<30.0:
					q.cd=1.2
					g.fire(q,q.tgt,b.dps*.04,0)
			else:
				q.tgt=N.pick_random() if N.size()>0 else null
		for s in b.parts:
			if g.valid(s):
				s.cd-=dt
				s.sh=min(s.maxsh,s.sh)
func gun(s,b,share,cdn,rng,list,n=2):
	if s.cd>0 or list.is_empty():
		return
	var t=null
	for q in list:
		if q.position.distance_to(s.position)<rng:
			t=q
			break
	if t==null:
		return
	s.cd=cdn*randf_range(.85,1.15)
	for i in n:
		g.fire(s,t,b.dps*share*cdn/n*t.dk,i)
func fixed(b,s):
	return g.valid(b.s) and (b.kind=="cathedral" or s.role=="gun")
func seat_(b,s):
	return b.s.position+b.s.global_basis.orthonormalized()*s.off
func spin(b,dt,w):
	for s in b.parts:
		if g.valid(s) and s.role!="core":
			s.position=seat_(b,s) if fixed(b,s) else b.s.position+s.off.rotated(Vector3.UP,b.t*w)
# ---------------------------------------------------------------- marks: you always see it coming
# {k:"ball"|"line"|"cone"|"wave", p, d, r, w, t (until it lands), T, dmg, n (node), fx}
var marks=[]
static var _mksh
static func mkmat(c,k):
	if _mksh==null:
		_mksh=load("res://shaders/mark.gdshader")
	var m=ShaderMaterial.new()
	m.shader=_mksh
	m.set_shader_parameter("col",Vector3(c.r,c.g,c.b))
	m.set_shader_parameter("kind",{ball=0.0,line=1.0,cone=1.0,wave=2.0}[k])
	return m
func wipe():
	for m in marks:
		if m.n!=null and is_instance_valid(m.n):
			m.n.queue_free()
	marks=[]
func mark(k,p,t,dmg,o={}):
	t*=[1.4,1.0,.85,.75][g.diff]
	var m={k=k,p=p,t=t,T=t,dmg=dmg,d=o.get("d",Vector3.FORWARD),r=o.get("r",10.0),w=o.get("w",4.0),n=null,fx=o.get("fx",""),hit={},stay=o.get("stay",0.0),b=o.get("b",f)}
	if g.cur==g.view:
		var n=MeshInstance3D.new()
		var col=o.get("c",Color(1.0,.36,.22))
		match k:
			"ball","wave":
				var q=SphereMesh.new()
				q.radius=1.0
				q.height=2.0
				q.radial_segments=40
				q.rings=20
				n.mesh=q
			"line":
				var q=CylinderMesh.new()
				q.top_radius=1.0
				q.bottom_radius=1.0
				q.height=1.0
				q.radial_segments=18
				q.cap_top=false
				q.cap_bottom=false
				n.mesh=q
			"cone":
				var q=CylinderMesh.new()
				q.top_radius=1.0
				q.bottom_radius=.04
				q.height=1.0
				q.radial_segments=30
				q.cap_bottom=false
				n.mesh=q
		n.material_override=mkmat(col,k)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.net.add_child(n)
		m.n=n
		pose(m)
	marks.append(m)
	return m
func pose(m):
	if m.n==null:
		return
	var f_=1.0-clampf(m.t/maxf(.01,m.T),0.0,1.0)
	match m.k:
		"ball":
			m.n.position=m.p
			m.n.scale=Vector3.ONE*m.r
		"wave":
			m.n.position=m.p
			m.n.scale=Vector3.ONE*maxf(.1,m.r*f_)
		"line","cone":
			var d=m.d.normalized()
			m.n.position=m.p+d*m.r*.5
			var up=Quaternion(Vector3.UP,d) if absf(d.y)<.999 else Quaternion.IDENTITY
			m.n.basis=Basis(up)*Basis.from_scale(Vector3(m.w,m.r,m.w))
	m.n.material_override.set_shader_parameter("charge",f_)
func inside(m,p,r=0.0):
	match m.k:
		"ball":
			return p.distance_to(m.p)<m.r+r
		"line":
			var d=m.d.normalized()
			var q=p-m.p
			var a=q.dot(d)
			return a>-r and a<m.r+r and (q-d*a).length()<m.w+r
		"cone":
			var d=m.d.normalized()
			var q=p-m.p
			var a=q.dot(d)
			return a>0 and a<m.r+r and (q-d*a).length()<m.w*(a/m.r)+r
	return false
func out_of(p,r):
	# which way is out, for anybody standing in one
	for m in marks:
		if m.k=="wave" or m.t<=0.0 or m.dmg<=0.0 or not inside(m,p,r+1.0):
			continue
		var q=p-m.p
		if m.k=="ball":
			return (q+Vector3(.01,.2,0)).normalized()
		var d=m.d.normalized()
		var s=q-d*q.dot(d)
		return s.normalized() if s.length()>.2 else d.cross(Vector3.UP).normalized()
	return null
func marks_tick(dt):
	for m in marks.duplicate():
		m.t-=dt
		if m.k=="wave":
			var f_=1.0-clampf(m.t/m.T,0.0,1.0)
			var R=m.r*f_
			for s in foes(m.p,R+3.0):
				if m.hit.has(s) or s.position.distance_to(m.p)<R-9.0:
					continue
				m.hit[s]=1
				if not sheltered(m.p,s):
					g.hurt(s,m.dmg*s.dk,null)
				elif g.cur==g.view:
					g.hud.float_text(s.position,"sheltered",Color("8fd07a"))
		elif m.t<=0.0 and not m.has("done"):
			m.done=1
			land(m)
		pose(m)
		if m.t<=-m.stay:
			if m.n!=null and is_instance_valid(m.n):
				m.n.queue_free()
			marks.erase(m)
		elif m.t<0.0 and m.stay>0.0:
			for s in foes(m.p,m.r+30.0):
				if inside(m,s.position,s.size()*.2):
					g.hurt(s,m.dmg*.5*dt*s.dk,null)
func sheltered(p,s):
	# a rock between you and the noise
	var d=s.position-p
	var L=d.length()
	if L<6.0:
		return false
	d/=L
	for q in g.rx.near(s.position-d*minf(L*.5,24.0),26.0):
		var v=q.p-p
		var a=v.dot(d)
		if a>4.0 and a<L and (v-d*a).length()<g.rx.size(q)*1.05+1.0:
			return true
	return false
func land(m):
	for s in foes(m.p,m.r+40.0):
		if inside(m,s.position,s.size()*.28):
			if m.fx=="frost":
				s.set_meta("frz",g.T+4.0)
				g.hud.float_text(s.position,"Frozen",Color(.6,.85,1.0))
			elif m.dmg>0:
				g.hurt(s,m.dmg*s.dk,null)
	if g.cur!=g.view:
		return
	match m.k:
		"ball":
			g.boom(m.p,m.r*.45)
			g.ring(m.p,m.r)
		"line":
			var d=m.d.normalized()
			for i in 5:
				g.boom(m.p+d*m.r*(i+.5)/5.0,m.w*.55,true)
			g.play("cannon")
		"cone":
			var d=m.d.normalized()
			for i in 4:
				g.boom(m.p+d*m.r*(i+1.0)/4.5,m.w*.22,true)
			g.play("cannon")
func say(b,t,c="b9a8ff"):
	# a word about what it's doing, once each
	if b.say==t:
		return
	b.say=t
	g.notify(t,c)
func phase(b,n,t):
	if b.ph>=n:
		return
	b.ph=n
	say(b,t)
	g.play("hush")
	if g.cur==g.view:
		g.ring(b.s.position,b.s.size()*1.4)
		g.shake=minf(1.0,g.shake+.5)
func opened_(b,t,why):
	if b.open<=0.0:
		say(b,why,"f2c46d")
	b.open=maxf(b.open,t)
	if g.cur==g.view:
		g.play("good")
func hpf(b):
	return b.s.hp/b.s.maxhp
func flat_dir(v):
	v.y*=.35
	return v.normalized() if v.length()>.01 else Vector3.FORWARD
# ---------------------------------------------------------------- the Keeper: a beam, three lamps, and a tower that opens
func beam(b,dt,N,n,len_,w,c=Color(1.0,.86,.55)):
	b.lines=[]
	for i in n:
		var a=b.ang+i*TAU/n
		var d=Vector3(cos(a),sin(b.t*.31+i)*.12,sin(a)).normalized()
		b.lines.append([b.s.position+Vector3(0,9.5 if b.kind=="lock" else 0.0,0),b.s.position+d*len_,w,c])
		for s in N:
			var q=s.position-b.s.position
			var t=q.dot(d)
			if t>6.0 and t<len_ and (q-d*t).length()<w+s.size()*.3:
				g.hurt(s,b.dps*1.2*dt*s.dk,null)
				s.sh=maxf(0.0,s.sh-s.maxsh*.10*dt)
func do_lock(b,dt,N):
	if b.kind in ["post","fort"]:
		return do_fort(b,dt,N)
	var s=b.s
	var L=b.parts.filter(func(x): return is_instance_valid(x) and x.role=="lamp")
	for i in L.size():
		var q=L[i]
		q.position=s.position+q.off.rotated(Vector3.UP,b.t*.10)
	s.rotate_y(dt*.16)
	var lit=L.filter(func(x): return not x.get_meta("out",false)).size()
	if b.ph<2:
		if lit==0 and b.open<=0.0 and not b.get("was",false):
			b.was=true
			b.lines=[]
			opened_(b,24.0,"All three are out. The tower is open.")
		if b.open<=0.0 and b.get("was",false):
			b.was=false
			for q in L:
				relight_lamp(q,.55)
			say(b,"The lamps are lit again.")
		if lit>0:
			for q in L:
				if q.get_meta("out",false):
					var t=float(q.get_meta("t",0.0))-dt
					q.set_meta("t",t)
					if t<=0.0:
						relight_lamp(q,.7)
						g.quiet("A lamp has relit.","b9a8ff")
			b.ang+=dt*(.30+.10*(3-lit))*(1 if lit%2 else -1)
			beam(b,dt,N,1,105.0,3.4)
		if hpf(b)<.5:
			phase(b,2,"The tower has cracked. It doesn't need the lamps any more.")
			for q in L:
				q.set_meta("out",true)
				q.res=0.0
				dim(q,true)
	else:
		b.ang+=dt*.52
		beam(b,dt,N,2,115.0,3.8,Color(1.0,.6,.3))
		b.cnt-=dt
		if b.cnt<=0.0 and N.size()>0:
			b.cnt=7.0
			for x in N.slice(0,2):
				mark("ball",x.position+x.vel*1.2,1.7,b.dps*3.0,{r=13.0})
	b.cnt2=b.get("cnt2",0.0)-dt
	if b.cnt2<=0.0 and N.size()>0:
		b.cnt2=1.6
		g.fire(s,N[0],b.dps*.75*N[0].dk,0)
func dim(q,on):
	q.mi.material_override=dark_() if on else Ship.mats["c" if q.side!=1 else "r"]
static var _dark
static func dark_():
	if _dark==null:
		_dark=City.city_mat()
		_dark.set_shader_parameter("gain",.25)
		_dark.set_shader_parameter("glow",0.0)
	return _dark
func relight_lamp(q,f_):
	q.set_meta("out",false)
	q.hp=q.maxhp*f_
	q.res=1.0
	dim(q,false)
	if g.cur==g.view:
		g.ring(q.position,7.0)
# ---------------------------------------------------------------- the Reed: a line, a charge, and whatever is in the way
func do_reed(b,dt,N):
	var s=b.s
	if N.is_empty():
		return
	if hpf(b)<.6 and b.ph<1:
		phase(b,1,"There are three of it. Two of them will break if you touch them.")
		for i in 2:
			var e=part(b,"corvette","ghost",b.H*.02,Vector3.ZERO,.95,4,"b_reed")
			e.title="The Reed"
			e.position=s.position+Vector3(randf_range(-20,20),randf_range(-8,8),randf_range(-20,20))
	if hpf(b)<.28:
		phase(b,2,"It's bleeding light. Don't fly through what it leaves.")
	for q in b.parts.filter(func(x): return g.valid(x) and x.role in ["core","ghost"]):
		blade_(b,q,dt,N)
func blade_(b,s,dt,N):
	var st=s.get_meta("st","pick")
	var t=float(s.get_meta("tm",0.0))-dt
	match st:
		"pick":
			N.sort_custom(func(a,c): return (a.hp+a.sh)/(a.maxhp+a.maxsh)*(.6+a.size()*.03)<(c.hp+c.sh)/(c.maxhp+c.maxsh)*(.6+c.size()*.03))
			var x=N[0] if s.role=="core" else N.pick_random()
			var d=x.position+x.vel*.8-s.position
			if d.length()>95.0 or d.length()<14.0:
				go(s,x.position-d.normalized().rotated(Vector3.UP,.7)*50.0,dt,24.0)
				gun(s,b,.35,1.0,46.0,[x],2)
				if t>-3.0:
					s.set_meta("tm",t)
					return
			d=d.normalized()
			s.set_meta("d",d)
			s.set_meta("st","aim")
			t=1.35 if b.ph<2 else 1.0
			mark("line",s.position,t,0.0,{d=d,r=115.0,w=3.0,c=Color(.45,1.0,.95) if s.role=="core" else Color(.4,.7,.75)})
		"aim":
			s.face(s.get_meta("d"),dt,9.0)
			s.vel=s.vel.lerp(Vector3.ZERO,minf(1.0,dt*5.0))
			if t<=0.0:
				s.set_meta("st","dash")
				s.set_meta("hit",{})
				s.set_meta("p0",s.position)
				t=1.05
				if g.cur==g.view:
					g.play("bigboom")
		"dash":
			var d=s.get_meta("d")
			var H=s.get_meta("hit")
			s.vel=d*110.0
			s.position+=s.vel*dt
			s.face(d,dt,20.0)
			for x in foes(s.position,s.size()*.5+8.0):
				if not H.has(x):
					H[x]=1
					g.hurt(x,b.dps*(2.0 if s.role=="core" else .3)*x.dk,s)
			for q in g.rx.near(s.position,s.size()*.22):
				if q.s>2.0:
					g.rx.take(q,q.max*.35)
					if g.cur==g.view:
						g.boom(s.position,6.0)
						g.shake=1.0
					s.set_meta("st","stun")
					t=5.5
					if s.role=="core":
						opened_(b,5.5,"It has hit a rock. Now.")
					else:
						s.hp=0.01
						g.hurt(s,99.0,null)
					break
			if t<=0.0 and s.get_meta("st")=="dash":
				if b.ph>=2:
					mark("line",s.get_meta("p0"),.05,b.dps*.6,{d=d,r=115.0,w=3.0,stay=5.0,c=Color(.5,1.0,.9)})
				b.n2+=int(s.role=="core")
				if b.n2>=2 and s.role=="core":
					b.n2=0
					s.set_meta("st","stun")
					t=5.0
					opened_(b,5.0,"It's out of breath.")
				else:
					s.set_meta("st","pick")
					t=.6
		"stun":
			s.vel=s.vel.lerp(Vector3.ZERO,minf(1.0,dt*3.0))
			s.position+=s.vel*dt
			s.rotate_object_local(Vector3.BACK,dt*.7)
			if t<=0.0:
				s.set_meta("st","pick")
				t=.4
	if is_instance_valid(s):
		s.set_meta("tm",t)
# ---------------------------------------------------------------- the Choir: five voices, each with one job
func do_choir(b,dt,N):
	var s=b.s
	var V=alive(b,"voice")
	var lone=1.0+.22*(5-V.size())
	for v in b.parts:
		if not g.valid(v) or v.role!="voice":
			continue
		v.position=s.position+Vector3(0,-6,0)+v.off.rotated(Vector3.UP,b.t*.14)+Vector3(0,sin(b.t*1.3+v.off.x)*2.0,0)
		v.face(v.position-s.position,dt,2.0)
	if N.size()>0:
		var d=N[0].position.distance_to(s.position)
		if d<46.0 and s.position.distance_to(b.c)<110.0:
			s.position+=((s.position-N[0].position).normalized()*4.0)*dt
	s.rotate_y(dt*.2)
	var M=g.ships.filter(func(q): return q.side==4 and q.boss==null).size()
	for v in V:
		v.cd-=0.0
		match v.song:
			"mend":
				for x in V+[s]:
					x.hp=minf(x.maxhp,x.hp+x.maxhp*.0013*lone*dt)
			"call":
				b.cnt-=dt
				if b.cnt<=0 and M<5+b.n*2:
					b.cnt=12.0/lone
					for i in 2+int(b.n>2):
						var e=g.add_ship("fighter" if i or b.n<3 else "dart",4,v.position+Vector3(randf_range(-5,5),-4,randf_range(-5,5)),true) if i or b.n<3 else g.add_ship("fighter",4,v.position,true)
						e.title="An echo"
						var k=Hangar.POW[mini(6,b.n)]
						e.maxhp*=k
						e.hp=e.maxhp
						e.dmgk=b.dps*.055/10.0
						e.home=s.position
						if N.size():
							e.tgt=N.pick_random()
							e.order="attack"
			"slow":
				for x in N:
					if x.position.distance_to(v.position)<75.0:
						x.cd+=dt*.24
			"shout":
				b.sh_=b.get("sh_",4.0)-dt
				if b.sh_<=0.0 and N.size()>0:
					b.sh_=6.5/lone
					var x=N.pick_random()
					mark("cone",v.position,1.6,b.dps*1.7*lone,{d=x.position-v.position,r=80.0,w=20.0,c=Color(.75,.6,1.0)})
	if V.size()==0 or (hpf(b)<.45 and not sing(b,"guard")):
		phase(b,1,"Now it rings by itself. Get behind something.")
	if b.ph>=1:
		b.bl=b.get("bl",2.5)-dt
		if b.bl<=0.0:
			b.bl=7.5
			mark("wave",s.position,3.2,b.dps*2.2,{r=125.0,c=Color(.75,.6,1.0)})
			if g.cur==g.view:
				g.play("hush")
	gun(s,b,.32,1.4,64.0,N,3)
func do_cantor(b,dt,N):
	var s=b.s
	var V=alive(b,"voice")
	var lone=1.0 if V.size() else 1.6
	# the Cantor changes its song; guard is short, the others longer
	if V.size():
		b.sgt-=dt
		if b.sgt<=0.0:
			b.sg=(b.sg+1+randi()%(SONG.size()-1))%SONG.size()
			V[0].song=SONG[b.sg]
			b.sgt=4.5 if V[0].song=="guard" else 9.0
			say(b,"The Cantor "+{guard="guards the Bell",mend="sings the Bell whole",call="calls its echoes",slow="slows your guns",shout="draws breath to shout"}[V[0].song]+".")
		for v in V:
			v.position=s.position+Vector3(0,22+sin(b.t*.9)*2.5,0)
			v.rotate_y(dt*.5)
	elif b.rv>=0.0:
		b.rv-=dt
		if b.rv<=0.0:
			b.rv=-1.0
			var v=part(b,"node","voice",b.s.maxhp*.30/.55*.5,Vector3(0,24,0),4.2,4,"b_cvoice")
			v.song="mend"
			v.title="The Cantor"
			v.position=s.position+Vector3(0,22,0)
			shut(b)
			say(b,"The Choir sings itself whole. The Cantor is back.")
	if N.size()>0:
		var d=N[0].position.distance_to(s.position)
		if d<46.0 and s.position.distance_to(b.c)<110.0:
			s.position+=((s.position-N[0].position).normalized()*4.0)*dt
	s.rotate_y(dt*.2)
	var M=g.ships.filter(func(q): return q.side==4 and q.boss==null).size()
	for v in V:
		v.cd-=0.0
		match v.song:
			"mend":
				for x in V+[s]:
					x.hp=minf(x.maxhp,x.hp+x.maxhp*.0013*lone*dt)
			"call":
				b.cnt-=dt
				if b.cnt<=0 and M<5+b.n*2:
					b.cnt=12.0/lone
					for i in 2+int(b.n>2):
						var e=g.add_ship("fighter" if i or b.n<3 else "dart",4,v.position+Vector3(randf_range(-5,5),-4,randf_range(-5,5)),true) if i or b.n<3 else g.add_ship("fighter",4,v.position,true)
						e.title="An echo"
						var k=Hangar.POW[mini(6,b.n)]
						e.maxhp*=k
						e.hp=e.maxhp
						e.dmgk=b.dps*.055/10.0
						e.home=s.position
						if N.size():
							e.tgt=N.pick_random()
							e.order="attack"
			"slow":
				for x in N:
					if x.position.distance_to(v.position)<75.0:
						x.cd+=dt*.24
			"shout":
				b.sh_=b.get("sh_",4.0)-dt
				if b.sh_<=0.0 and N.size()>0:
					b.sh_=6.5/lone
					var x=N.pick_random()
					mark("cone",v.position,1.6,b.dps*1.7*lone,{d=x.position-v.position,r=80.0,w=20.0,c=Color(.75,.6,1.0)})
	if V.size()==0 and b.ph<1:
		phase(b,1,"The Bell rings alone. Get behind something, and finish it before the Cantor returns.")
	if V.size()==0:
		b.bl=b.get("bl",2.5)-dt
		if b.bl<=0.0:
			b.bl=7.5
			mark("wave",s.position,3.2,b.dps*2.2,{r=125.0,c=Color(.75,.6,1.0)})
			if g.cur==g.view:
				g.play("hush")
	gun(s,b,.32,1.4,64.0,N,3)
# ---------------------------------------------------------------- the Long Rib: a spine that winds round your city
func do_rib(b,dt,N):
	var s=b.s
	# it winds round the city, or round nothing at all if nobody lives here yet
	var H=g.mine()[0] if g.mine().size()>0 else null
	var hp_=H.position if H!=null else Vector3.ZERO
	var hr_=H.radius() if H!=null else 14.0
	var chain=b.parts.filter(func(x): return g.valid(x) and x.role in ["rib","tail"])
	var broke=8-chain.size()
	var sp=(6.4+.3*b.n)*(1.0-.07*broke)
	if hpf(b)<.35 or broke>=7:
		phase(b,2,"It has let go of the city. It wants you now.")
	var d=s.position.distance_to(hp_)
	var R=hr_+13.0
	var to
	if b.ph>=2 and N.size()>0:
		var x=N[0]
		for q in N:
			if q.size()>x.size():
				x=q
		to=x.position
		sp*=1.9
	elif d>R+14.0:
		to=hp_
	else:
		# coil
		phase(b,1,"It's winding round %s. Break the ribs."%(H.title if H!=null else "where a city ought to be"))
		b.ang+=dt*sp/R
		to=hp_+Vector3(cos(b.ang)*R,sin(b.ang*1.7)*9.0,sin(b.ang)*R)
		if H!=null:
			H.hp-=H.maxhp*.0058*dt*(chain.size()+2)/10.0
			H.mute=g.T+3.0
			H.hit_at=g.T
			H.hit_t=1.0
	go(s,to,dt,sp*1.6,1.5 if b.ph>=1 else .7)
	for q in alive(b,"loose"):
		var t=N[0] if N.size()>0 else null
		if t!=null:
			go(q,t.position+(q.position-t.position).normalized()*25.0,dt,5.0,.8)
			gun(q,b,.05,2.2,60.0,[t],1)
	# every rib follows the one in front
	var lead=s
	var gap=10.5
	for q in chain:
		var v=lead.position-q.position
		var m=gap if lead==s else 8.4
		if v.length()>.01:
			q.position=lead.position-v.normalized()*m if v.length()>m or v.length()<m*.7 else q.position
			var z=v.normalized()
			if absf(z.y)<.98:
				q.quaternion=q.quaternion.slerp(Basis.looking_at(-z,Vector3.UP).get_rotation_quaternion(),minf(1.0,dt*6.0))
		q.position+=Vector3(0,sin(b.t*1.8+chain.find(q)*.8)*.6*dt,0)
		lead=q
		if q.cd<=0.0 and N.size()>0 and q.role=="rib":
			gun(q,b,.15,1.5,48.0,N,1)
	b.cnt-=dt
	if b.cnt<=0.0 and N.size()>0:
		var x=N[0]
		if x.position.distance_to(s.position)<62.0:
			b.cnt=6.5 if b.ph<2 else 4.2
			mark("cone",s.position+s.basis.z*9.0,1.5,b.dps*4.2,{d=x.position-s.position,r=58.0,w=17.0,c=Color(1.0,.5,.15)})
			if g.cur==g.view:
				g.play("hush")
	if H!=null and H.hp<=H.maxhp*.12:
		H.hp=H.maxhp*.12
		g.notify("It has broken %s, and it's going home."%H.title,"ff7a5c")
		rest(b)
# ---------------------------------------------------------------- the Unheard: three shapes, one of them real
func do_unheard(b,dt,N):
	var s=b.s
	g.dark=.42 if b.hid else .75
	if hpf(b)<.5:
		phase(b,1,"It has started leaving things behind it.")
	if b.hid:
		if not b.has("fake"):
			deal(b)
		b.cnt-=dt
		if b.cnt<=0:
			b.cnt=3.4
			for q in [s.position]+b.fake:
				g.hud.ping(q+Vector3(randfn(0,1),randfn(0,.4),randfn(0,1))*6.0,Color(.72,.64,1))
			g.play("sonar")
			if N.size()>0:
				g.fire(s,N.pick_random(),b.dps*1.3,0)
		for q in b.fake.duplicate():
			for x in N:
				if x.position.distance_to(q)<24.0+x.size()*.4:
					b.fake.erase(q)
					mark("ball",q,1.1,b.dps*3.2,{r=21.0,c=Color(.5,.55,1.0)})
					say(b,"Not that one. Run.","ff9a7a")
					break
		for x in N:
			if x.position.distance_to(s.position)<34.0+x.size()*.5:
				b.hid=false
				s.cloak=false
				s.visible=true
				b.adds=27.0
				b.erase("fake")
				g.ring(s.position,20.0)
				opened_(b,5.0,"There. That's the real one.")
				g.play("hush")
				break
		return
	b.adds-=dt
	var held=b.get("held")
	if held!=null and g.valid(held):
		# it has somebody
		b.ht-=dt
		s.vel=s.vel.lerp((b.c-s.position).normalized()*9.0,minf(1.0,dt))
		s.position+=s.vel*dt
		held.position=held.position.lerp(s.position-s.basis.z*2.0+Vector3(0,-s.size()*.22,0),minf(1.0,dt*3.0))
		held.goal=null
		b.lines=[[s.position,held.position,1.2,Color(.5,.6,1.0)]]
		if b.hh-s.hp>s.maxhp*.032:
			say(b,"It let go.","8fd07a")
			b.held=null
			b.lines=[]
			opened_(b,4.0,"It let go, and it's reeling.")
		elif b.ht<=0.0:
			g.hurt(held,held.maxhp*.55+held.sh,s)
			b.held=null
			b.lines=[]
	elif N.size()>0:
		b.lines=[]
		var t=N[0]
		var o=s.position-t.position
		go(s,t.position+o.normalized().rotated(Vector3.UP,.7)*26.0,dt,15.0)
		gun(s,b,1.0,1.0,60.0,N,3)
		b.ht=b.get("ht",6.0)-dt
		if b.ht<=0.0:
			var l=N.filter(func(x): return x.position.distance_to(s.position)<48.0 and x!=g.pilot)
			if l.size()>0:
				l.sort_custom(func(x,y): return x.size()<y.size())
				b.held=l[0]
				b.ht=7.5
				b.hh=s.hp
				say(b,"It has hold of %s. Hit it until it lets go."%g.hud.sname(l[0]),"ff9a7a")
		if b.ph>=1:
			b.mine=b.get("mine",2.0)-dt
			if b.mine<=0.0:
				b.mine=2.6
				mark("ball",s.position-s.basis.z*10.0,3.0,b.dps*2.4,{r=12.0,c=Color(.5,.55,1.0)})
	if b.adds<=0 and b.get("held")==null:
		hide(b)
		say(b,"It's gone again.")
func deal(b):
	b.fake=[]
	for i in 2+int(b.n>=4):
		var a=randf()*TAU
		b.fake.append(b.c+Vector3(cos(a),randf_range(-.3,.3),sin(a))*randf_range(34,80))
func hide(b):
	b.hid=true
	b.cnt=3.0
	b.lines=[]
	b.erase("fake")
	var a=randf()*TAU
	b.s.position=b.c+Vector3(cos(a),randf_range(-.4,.4),sin(a))*randf_range(34,80)
	b.s.cloak=true
	b.s.visible=false
	for s in g.ships:
		if s.tgt==b.s:
			s.tgt=null
			s.order="idle"
			s.home=s.position
# ---------------------------------------------------------------- the Cathedral: broadsides, a window, a bell, and then the pull
func do_cathedral(b,dt,N):
	var s=b.s
	var B=s.global_basis.orthonormalized()
	if b.get("heart",true) and alive(b,"heart").is_empty():
		b.heart=false
		phase(b,1,"The bell has stopped. Every stone of it can be hurt. Now it pulls.")
	for q in b.parts:
		if g.valid(q) and q!=s:
			q.position=s.position+B*q.off
			q.quaternion=s.quaternion
	if N.is_empty():
		return
	var t=N[0]
	var pull=b.get("pull",0.0)
	if pull>0.0:
		# everything that isn't running goes in
		b.pull=pull-dt
		for x in N:
			var v=s.position-x.position
			var L=v.length()
			if L<105.0 and L>8.0:
				x.position+=v/L*(11.0*(1.0-L/130.0))*dt
		if b.pull<=0.0:
			opened_(b,6.0,"The doors are open.")
	elif t.position.distance_to(s.position)>44.0:
		go(s,t.position,dt,5.5,.30)
	else:
		s.face(t.position-s.position,dt,.22)
	# broadsides
	b.cnt-=dt
	if b.cnt<=0.0:
		b.cnt=5.4
		for q in [["port",1.0],["star",-1.0]]:
			if alive(b,q[0]).size()>0:
				mark("cone",s.position+B.x*q[1]*7.0,1.9,b.dps*2.7,{d=B.x*q[1],r=72.0,w=34.0})
	# the rose window
	b.rz=b.get("rz",6.0)-dt
	if b.rz<=0.0 and alive(b,"rose").size()>0:
		b.rz=11.0
		mark("line",s.position+B.z*26.0,2.6,b.dps*5.2,{d=B.z,r=140.0,w=8.0,c=Color(1.0,.7,.3)})
		say(b,"The rose window is glowing.","ff9a7a")
	if b.ph>=1 and pull<=0.0:
		b.pl=b.get("pl",3.0)-dt
		if b.pl<=0.0:
			b.pl=17.0 if hpf(b)>.3 else 12.0
			b.pull=5.0
			mark("ball",s.position,5.0,b.dps*5.5,{r=36.0,c=Color(1.0,.5,.25)})
			say(b,"It's pulling everything in. Run.","ff7a5c")
	gun(s,b,.32,2.0,62.0,N,4)
# ---------------------------------------------------------------- the Dominion's own: a gatehouse, an outpost, and the Throne
func do_fort(b,dt,N):
	spin(b,dt,.16)
	b.s.rotate_y(dt*.12)
	var G=alive(b,"gun")
	var L=alive(b,"lamp").size()
	for s in G:
		if N.size():
			s.face(N[0].position-s.position,dt,1.6)
		gun(s,b,(.75 if L>0 else 1.2)/(3.0 if b.kind=="post" else 4.0),1.1,64.0,N)
	b.cnt+=dt
	if b.cnt>8.0 and N.size()>0:
		b.cnt=0.0
		for x in N.slice(0,1+b.n/2):
			mark("ball",x.position+x.vel,1.8,b.dps*2.2,{r=11.0})
	if L==0:
		gun(b.s,b,.55,1.6,72.0,N,3)
func do_throne(b,dt,N):
	var s=b.s
	for q in b.parts:
		if g.valid(q) and q.role=="lamp":
			q.position=s.position+q.off.rotated(Vector3.UP,b.t*.12)
	var L=alive(b,"lamp").size()
	if b.ph<1 and b.get("duel",false):
		return do_duel(b,dt,N)
	if b.ph<1:
		b.ang+=dt*.26
		beam(b,dt,N,1+int(L<4),120.0,4.0,Color(1.0,.25,.15))
		if L==0:
			phase(b,1,"The lamps are out, and it has stood up.")
			opened_(b,7.0,"The lamps are out. Hit it while it's rising.")
	else:
		if hpf(b)<.3:
			phase(b,2,"It isn't holding anything back now.")
		b.lines=[]
		if N.size()>0:
			go(s,N[0].position,dt,7.0 if b.ph<2 else 10.0,.5)
			b.cnt-=dt
			if b.cnt<=0.0:
				# it has watched everything you fought on the way here
				b.cnt=4.6 if b.ph<2 else 3.1
				match randi()%5:
					0:
						for i in 4:
							var a=b.t+i*TAU/4.0
							mark("line",s.position,1.7,b.dps*3.0,{d=Vector3(cos(a),0,sin(a)),r=130.0,w=5.0})
					1:
						for x in N.slice(0,4):
							mark("ball",x.position+x.vel*1.2,1.8,b.dps*3.0,{r=15.0})
					2:
						mark("wave",s.position,3.0,b.dps*3.2,{r=130.0})
						say(b,"It's ringing, like the Choir did. Find a rock.","ff9a7a")
					3:
						mark("cone",s.position,1.7,b.dps*4.0,{d=N[0].position-s.position,r=95.0,w=32.0})
					4:
						b.pull=3.6
						mark("ball",s.position,3.6,b.dps*5.0,{r=38.0})
		var pull=b.get("pull",0.0)
		if pull>0.0:
			b.pull=pull-dt
			for x in N:
				var v=s.position-x.position
				var d=v.length()
				if d<110.0 and d>8.0:
					x.position+=v/d*9.0*dt
			if b.pull<=0.0:
				opened_(b,4.0,"It's off balance.")
	gun(s,b,.5,1.4,74.0,N,3)
	if fmod(b.t,24.0)<dt and g.ships.filter(func(x): return x.side==1 and x.boss==null).size()<14:
		for i in 3:
			var e=g.add_ship(["frigate","corvette","lancer"][i],1,s.position+Vector3(randf_range(-30,30),12,randf_range(-30,30)))
			e.order="idle"
			e.home=s.position
func do_duel(b,dt,N):
	# ship to ship: she circles, draws the line, lunges down it, and is slow to turn afterwards. that's when to hit her
	var D=alive(b,"duel")
	if D.is_empty():
		phase(b,1,"The Red Argument is gone. Behind her, the Throne has stood up.")
		opened_(b,6.0,"The Throne is open. Hit it while it's rising.")
		return
	var v=D[0]
	var f_=v.hp/v.maxhp
	if f_<.22:
		b.parts.erase(v)
		v.boss=null
		v.role=""
		v.side=3
		v.res=0.0
		v.order="move"
		v.goal=b.s.position+(v.position-b.s.position).normalized()*230.0
		v.home=v.goal
		for x in g.ships:
			if x.tgt==v:
				x.tgt=null
		for m in marks.duplicate():
			if m.n:
				m.n.queue_free()
			marks.erase(m)
		g.vy.stood_aside()
		phase(b,1,"She has stood aside. The Throne hasn't.")
		opened_(b,8.0,"The Throne is open. Hit it while it's rising.")
		return
	if N.is_empty():
		return
	b.dt=b.get("dt",2.5)-dt
	match b.get("dk","circle"):
		"circle":
			v.res=.55
			b.ang+=dt*.5
			go(v,N[0].position+Vector3(cos(b.ang)*46.0,5.0,sin(b.ang)*46.0),dt,15.0,1.8)
			gun(v,b,.45,1.1,64.0,N,3)
			if b.dt<=0.0:
				# the further she's pushed, the more lines she draws. only the last is the one she takes
				var t=N[randi()%mini(3,N.size())]
				b.ld=flat_dir(t.position+t.vel*.7-v.position)
				var n=1 if f_>.66 else 2
				for i in n:
					var a=0.0 if i==n-1 else [-.5,.5].pick_random()
					mark("line",v.position,1.5,b.dps*(3.6 if i==n-1 else 1.6),{d=b.ld.rotated(Vector3.UP,a),r=105.0,w=7.0,c=Color(1.0,.2,.14)})
				b.dk="line"
				b.dt=1.5*[1.4,1.0,.85,.75][g.diff]
				if n>1 and not b.get("said",false):
					b.said=true
					say(b,"She's drawing two. Watch both.","ff9a7a")
		"line":
			v.res=.35
			v.face(b.ld,dt,6.0)
			v.vel*=1.0-minf(1.0,dt*4.0)
			if b.dt<=0.0:
				b.dk="lunge"
				b.dt=.75
				g.play("warp")
		"lunge":
			v.res=.35
			v.position+=b.ld*dt*112.0
			v.face(b.ld,dt,9.0)
			if b.dt<=0.0:
				b.dk="turn"
				b.dt=3.4 if f_>.4 else 2.6
				say(b,"She's off balance. Now.","f2c46d")
		"turn":
			v.res=1.7
			go(v,N[0].position,dt,3.0,.45)
			if b.dt<=0.0:
				b.dk="circle"
				b.dt=randf_range(2.4,3.6)
func go(s,p,dt,sp,turn=1.6):
	var w=p-s.position
	if w.length()<1.0:
		return
	s.face(w,dt,turn)
	var fw=s.basis.z
	s.vel=s.vel.lerp((w.normalized()*.5+fw*.5)*sp*clampf(w.length()/14.0,.15,1.0),min(1.0,dt*1.4))
	s.position+=s.vel*dt
# ---- damage on its way in
func soften(t,d,by):
	var b=t.boss
	var k=t.res
	if t.get_meta("out",false):
		return 0.0
	if t!=b.s and b.kind in ["choir","cantor"] and sing(b,"guard") and t.song!="guard":
		k*=.75
	if b.kind=="cathedral" and t==b.s and by!=null and is_instance_valid(by) and by is Ship:
		var a=(by.position-t.position).normalized().dot(t.basis.z)
		if a<-.55:
			k*=1.35
	if by!=null and is_instance_valid(by) and by is Ship and by.side==0:
		k*=by.fx.get("siege",1.0)
	if b.kind=="lock" and t.role=="lamp" and t.hp+t.sh-d*k<=0.0:
		# a lamp doesn't die. it goes out, for a while
		t.hp=t.maxhp*.02
		t.set_meta("out",true)
		t.set_meta("t",26.0)
		t.res=0.0
		dim(t,true)
		g.boom(t.position,3.0)
		g.gr.gain("voss",4)
		for x in g.ships:
			if x.tgt==t:
				x.tgt=null
		var n=b.parts.filter(func(x): return is_instance_valid(x) and x.role=="lamp" and not x.get_meta("out",false)).size()
		if n>0:
			g.hud.toast("A lamp goes out. %d to go, before it relights."%n,"f2c46d")
		return 0.0
	return d*k
const FALL={duel="The Red Argument breaks in two.",lamp="A lamp goes out.",gun="One battery gone.",heart="The great bell has stopped.",rose="The rose window is dark.",port="The port guns are gone.",star="The starboard guns are gone.",rib="A rib breaks. It's slower now.",tail="The tail is gone.",voice="One voice fewer.",ghost="That one was only light."}
func part_down(t):
	var b=t.boss
	g.boom(t.position,t.size()*.8)
	g.ring(t.position,t.size()*1.6)
	shut(b)
	if t.role=="voice" and b.kind=="cantor":
		b.rv=20.0
		say(b,"The Cantor is silent. Twenty seconds until it sings again.")
	if t.role=="rib":
		# the spine comes apart: everything behind the broken rib drifts loose and fights on its own
		var i=b.parts.find(t)
		var n=0
		for q in b.parts.slice(i+1):
			if g.valid(q) and q.role in ["rib","tail"]:
				q.role="loose"
				q.title="Loose segment"
				n+=1
		if n>0:
			say(b,"The spine has broken. %d pieces have come loose."%n)
	if t.role!="core":
		g.hud.toast(FALL.get(t.role,""),"b9a8ff")
		if t.role=="lamp" and alive(b,"lamp").is_empty():
			g.notify("The last lamp is out. The core is open.","f2c46d")
			g.play("good")
		return
	wipe()
	g.dark=1.0
	for q in b.parts:
		if g.valid(q) and q!=t:
			g.boom(q.position,q.size()*.7)
			g.gone(q)
			q.queue_free()
	for q in g.ships.duplicate():
		if q.side==4 and q.boss==null:
			g.boom(q.position,1.0,true)
			g.gone(q)
			q.queue_free()
	if g.cur==g.view:
		for i in 7:
			g.boom(t.position+Vector3(randfn(0,1),randfn(0,1),randfn(0,1))*t.size()*.3,t.size()*.35)
	sleepers.erase(b)
	if f==b:
		f=null
	if b.kind=="throne":
		g.rv.fallen()
		return
	if b.kind=="post":
		g.rv.post_down(t.position)
		return
	won(b,t.position)
func do_mirror(b,dt,N):
	var s=b.s
	s.rotate_object_local(Vector3.FORWARD,dt*.25)
	if N.size()>0:
		go(s,b.c+(N[0].position-b.c).normalized()*20.0,dt,4.0,.6)
	if hpf(b)<.5:
		phase(b,1,"It has cracked, and now it copies twice as many.")
	b.cnt-=dt
	# when the last of them breaks it's left facing you alone for a while, however long that took
	var copies=alive(b,"copy").size()
	if copies==0 and b.get("had",0)>0:
		b.cnt=maxf(b.cnt,11.0-2.0*b.ph)
		say(b,"The reflections are gone. Hit it now.","8fd07a")
	b.had=copies
	if b.cnt<=0.0 and N.size()>0 and copies==0:
		b.cnt=18.0-4.0*b.ph
		var L=N.duplicate()
		L.sort_custom(func(x,y): return x.size()>y.size())
		for x in L.slice(0,2+b.ph*2):
			var c=part(b,x.cls,"copy",minf(x.maxhp*.30,b.H*.035),x.position-s.position+Vector3(randf_range(-9,9),6,randf_range(-9,9)),1.0,4)
			c.position=x.position+Vector3(randf_range(-14,14),8,randf_range(-14,14))
			c.title="Your reflection"
			c.tgt=x
			c.set_meta("die",g.T+26.0)
			c.mi.material_override=glassy()
		say(b,"It has copied %d of your ships. Kill the copies and it breaks."%alive(b,"copy").size())
		g.ring(s.position,40.0)
		g.play("hush")
	for c in alive(b,"copy"):
		if g.T>c.get_meta("die",1e9):
			g.boom(c.position,c.size()*.6)
			c.hp=0.0
			g.gone(c)
			c.queue_free()
			continue
		var t=c.tgt if g.valid(c.tgt) and c.tgt.hp>0 else (N[0] if N.size()>0 else null)
		if t==null:
			continue
		c.tgt=t
		go(c,t.position+(c.position-t.position).normalized()*18.0,dt,Data.SHIP[c.cls].spd*Data.SPV,1.4)
		if c.cd<=0.0 and c.position.distance_to(t.position)<Data.SHIP[c.cls].rng*1.5:
			c.cd=Data.SHIP[c.cls].cd*1.6
			g.fire(c,t,b.dps*.10,0)
	if N.size()>0 and b.get("cnt2",0.0)<=0.0:
		b.cnt2=5.0
		mark("line",s.position,1.8,b.dps*1.5,{d=(N.pick_random().position-s.position).normalized(),r=150.0,w=4.0,c=Color(.6,.85,1.0)})
	b.cnt2=b.get("cnt2",0.0)-dt
static var _glassy
static func glassy():
	if _glassy==null:
		_glassy=City.city_mat()
		_glassy.set_shader_parameter("tint",Color(.55,.8,1.3))
		_glassy.set_shader_parameter("gain",1.3)
	return _glassy
func reflect(b,d,by):
	# while a copy lives, part of every hit comes back
	if b.kind=="mirror" and alive(b,"copy").size()>0 and by!=null and is_instance_valid(by) and by is Ship and by.side==0:
		g.hurt(by,d*.15,b.s)
# ---- variants: the second time you meet a kind of keeper it has learned something
const AFF={frost=["Frozen","It throws ice. Anything caught in the blue is frozen for a few seconds."],blink=["Restless","It doesn't stay where you left it."],brood=["Mother","Things come out of it when it's hurt."]}
func aff_of(b):
	if b.has("aff"):
		return b.aff
	var n=0
	for k in AT:
		if AT[k]==b.kind and k<b.key:
			n+=1
	var A=AFF.keys()
	b.aff=[] if n==0 else [A[(n-1+b.kind.length())%3]]
	if b.kind=="lock":
		b.aff=["frost","blink"]
	return b.aff
func affix_tick(b,dt,N):
	var A=aff_of(b)
	if A.is_empty() or N.is_empty():
		return
	b.at_=b.get("at_",4.0)-dt
	if b.at_>0.0:
		return
	if "frost" in A and (b.kind!="lock" or b.ph>=2):
		b.at_=9.0
		for x in N.slice(0,2):
			mark("ball",x.position+x.vel*1.4,1.9,0.0,{r=14.0,fx="frost",c=Color(.45,.8,1.0)})
	if "blink" in A and (b.kind!="lock" or b.ph>=2) and randf()<.5:
		b.at_=minf(b.at_,14.0) if b.at_>0 else 14.0
		var to=b.c+Vector3(randf_range(-1,1),randf_range(-.3,.3),randf_range(-1,1)).normalized()*randf_range(30,70)
		mark("ball",to,1.8,b.dps*2.5,{r=16.0})
		g.ring(b.s.position,30.0)
		b.blink_to=to
		b.blink_t=1.8
	if "brood" in A and hpf(b)<1.0-.34*(b.get("brood_n",0)+1):
		b.brood_n=b.get("brood_n",0)+1
		b.at_=6.0
		for i in 3+b.n:
			var a=part(b,"fighter","add",b.H*.012,Vector3(randf_range(-12,12),randf_range(-6,6),randf_range(-12,12)),1.0,4)
			a.title="Brood"
			a.tgt=N.pick_random()
		say(b,"Something has come out of it.")
	if b.at_<=0.0:
		b.at_=6.0
func blink_tick(b,dt):
	if not b.has("blink_t"):
		return
	b.blink_t-=dt
	if b.blink_t<=0.0:
		var d=b.blink_to-b.s.position
		for q in b.parts:
			if g.valid(q):
				q.position+=d
		g.ring(b.blink_to,30.0)
		g.boom(b.blink_to,6.0)
		b.erase("blink_t")
func won(b,p):
	st[b.key]={dead=true,by=2 if b.kind=="fort" else 0,n=b.n,use=""}
	var to_=int(b.p.to)
	var fresh=not g.wd.has(to_)
	var n=b.n
	if b.kind=="fort":
		g.rv.P=max(0.0,g.rv.P-3.0)
		g.rv.rel-=5
	g.gr.gain("voss",40)
	g.gr.gain("iona",15)
	g.stats_.gates=g.stats_.get("gates",0)+1
	var T=clampi(n+1,1,6)
	var w=g.sv.add(p,"frigate" if n<3 else "cruiser",Vector3.ZERO,1,[g.hg.relic(b.kind,T) if Hangar.RELIC.has(b.kind) else g.hg.roll(T,.35,true),g.hg.roll(T,.3,true)])
	w.nm=INFO[b.kind][0]
	w.no=false
	for k in w.res:
		w.res[k]=int(w.res[k]*(.6+.5*n))
	var cr=int(260*pow(1.9,n))
	var rp=int(34*pow(2.0,n))
	g.res.cr+=cr
	g.res.rp+=rp
	g.play("victory")
	g.hud.big("The way is open")
	g.notify("%s is beaten. The gate to %s is yours to use. +%d credits, +%d research, and something in the wreck."%[INFO[b.kind][0],Data.AREAS[b.p.to].name,cr,rp],"f2c46d")
	for s in g.ships:
		if s.side==0 and s.hp>0 and s.position.distance_to(p)<200:
			g.yd.earn(s,1.2)
	var away=fresh and Data.is_exit(g.cur,to_) and b.kind!="fort" and not g.free
	if away:
		g.ind.begin(mini(Data.gal_of(g.cur),Data.gal_of(to_)),g.cur,to_)
	elif fresh:
		g.wd.open_area(to_)
		g.hud.unveil(to_)
	else:
		g.wd.quiet_gate(to_,g.cur,to_)
	if Data.is_exit(g.cur,to_) and b.kind!="fort" and not away:
		g.gal_won(mini(Data.gal_of(g.cur),Data.gal_of(to_)))
	g.hud.refresh()
	g.save()

