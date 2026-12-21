class_name Stars
extends RefCounted
# The real galaxy: 2,000 stars made from the world seed. Each star and each of its bodies
# comes from a path like "g0/s1442/b3", so the same seed always gives the same place.
# Nothing here is saved except the seed; places are rebuilt whenever they are looked at.

const N=2000
# kind, weight, colour, size on the map, bodies min/max
const KINDS=[
	["Red dwarf",40.0,Color(1.0,.55,.42),.75,3,6],
	["Orange star",22.0,Color(1.0,.74,.5),.9,4,9],
	["Yellow star",14.0,Color(1.0,.92,.72),1.0,4,11],
	["White star",9.0,Color(.96,.96,1.0),1.1,3,10],
	["Blue-white star",6.0,Color(.78,.86,1.0),1.25,3,9],
	["Blue giant",3.0,Color(.6,.74,1.0),1.6,3,8],
	["Red giant",2.5,Color(1.0,.45,.3),1.8,3,7],
	["White dwarf",2.5,Color(.86,.9,1.0),.6,3,5],
	["Neutron star",.7,Color(.7,.9,1.0),.7,3,4],
	["Black hole",.3,Color(.85,.5,1.0),1.4,3,5],
]
# body kind, what it holds, weight
const BODIES=[
	["Rocky world",["ore","metal"],18.0],
	["Molten world",["metal","energy"],8.0],
	["Ocean world",["water","food"],6.0],
	["Ice world",["water","crystal"],10.0],
	["Gas giant",["energy"],12.0],
	["Ringed giant",["energy","crystal"],6.0],
	["Asteroid belt",["ore","crystal"],12.0],
	["Moon cluster",["ore","water"],7.0],
	["Wreck field",["metal","circuits"],4.0],
	["Old station",["circuits","rp"],2.0],
	["Garden world",["food","water"],1.5],
]
# the galaxy is split into reaches by angle; each has its own character
const REACH=[
	["Cinder Reach","old red suns and molten worlds",[1,6]],
	["The Shoals","shallow arms full of belts and ice",[6,3]],
	["Lantern Arm","bright young stars",[3,4,5]],
	["The Quiet","dim, scattered and half forgotten",[0,7]],
	["Glasswater","ocean and ice worlds",[2,3]],
	["The Narrows","tight clusters and wrecks",[8,7]],
]
const A=["Aud","Brae","Cal","Dra","Elm","Fen","Gry","Hal","Iv","Jor","Kae","Lys","Mor","Nev","Ost","Pry","Rha","Sav","Thal","Ush","Vey","Wen","Yse","Zar"]
const B=["amon","ella","holt","ira","lune","mar","nis","oth","quay","ren","stead","tess","valt","wyn","yr","zan"]
const ROMAN=["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII"]

var seed_=7
var P=PackedVector3Array()     # position in the galaxy layer (same space as the galaxy drawing)
var K=PackedByteArray()        # kind of star
var home=-1                    # the star nearest home
# what you know and where the Wayfarer's drive is
var at=-1                      # the star the Wayfarer is at, out here
var seen=PackedByteArray()     # 1 = you've seen it
var been={}                    # stars visited
var trip=null                  # {a,b,t,T}
var own={}                     # star -> {f=focus}
var raising=null               # {i,left}
var caps={}                    # sector capitals: star -> {auto=bool, t=seconds to next}
var building=[]                # outposts governors are raising: {i,left,cap}

static func seed_of(ws:int,path:String)->int:
	return hash(str(ws)+"/"+path)

func pick(r:RandomNumberGenerator,table,col:int):
	var tot=0.0
	for t in table: tot+=t[col]
	var x=r.randf()*tot
	for i in table.size():
		x-=table[i][col]
		if x<=0.0: return i
	return table.size()-1

func build(ws:int,home_p:Vector3):
	seed_=ws; P.resize(0); K.resize(0)
	var r=RandomNumberGenerator.new(); r.seed=seed_of(ws,"g0")
	var tries=0
	while P.size()<N and tries<N*20:
		tries+=1
		var d=lerpf(60.0,960.0,pow(r.randf(),.8)); var p:Vector3
		if r.randf()<.2: var a=r.randf()*TAU; p=Vector3(cos(a)*d,0,sin(a)*d)
		else:
			var k=r.randi()%2; var w=-log(d/1000.0+.02)*3.1+PI*k+r.randfn()*(.12+.08*r.randf())
			p=Vector3(cos(w)*d,0,sin(w)*d)
		p.y=r.randfn()*(20.0*exp(-d/350.0)+4.0)
		# keep stars apart so each can be clicked
		var ok=true
		for j in range(maxi(0,P.size()-40),P.size()):
			if P[j].distance_squared_to(p)<36.0: ok=false; break
		if not ok: continue
		P.append(p); K.append(pick(r,KINDS,1))
	# the star you start at sits where home is drawn
	home=0; var bd=1e18
	for i in P.size():
		var dd=P[i].distance_squared_to(home_p)
		if dd<bd: bd=dd; home=i
	P[home]=home_p; K[home]=2

func rng(path:String)->RandomNumberGenerator:
	var r=RandomNumberGenerator.new(); r.seed=seed_of(seed_,path); return r

func name(i:int)->String:
	if i==home: return "Emberhold's sun"
	var r=rng("g0/s%d/n"%i); var n=A[r.randi()%A.size()]+B[r.randi()%B.size()]
	if r.randf()<.25: n+=" "+["Minor","Major","Deep","Far","Old"][r.randi()%5]
	return n

func reach(i:int)->int:
	var p=P[i]; var a=fposmod(atan2(p.z,p.x),TAU)
	return int(a/TAU*REACH.size())%REACH.size()

func ring(i:int)->int:
	# rings out from home: further out is richer and harder
	return clampi(int(P[i].distance_to(P[home])/160.0),0,6)

func system(i:int)->Array:
	var k=KINDS[K[i]]; var r=rng("g0/s%d"%i); var n=r.randi_range(k[4],k[5])
	var fav=REACH[reach(i)][2]; var out=[]; var orb=1.0
	for b in n:
		var t=pick(r,BODIES,2)
		if r.randf()<.3: t=fav[r.randi()%fav.size()]
		if K[i]==9 and t==10: t=6   # nothing green round a black hole
		var res=BODIES[t][1][r.randi()%BODIES[t][1].size()]
		orb*=r.randf_range(1.35,1.9)
		var rich=["poor","fair","rich","very rich"][clampi(int(r.randf()*2.2+ring(i)*.35),0,3)]
		out.append({name="%s %s"%[name(i),ROMAN[b]],kind=BODIES[t][0],res=res,rich=rich,orbit=orb,size=r.randf_range(.4,1.6) if t not in [4,5] else r.randf_range(2.0,3.5)})
	return out

func nearest(screen_pos:Vector2,cam:Camera3D,to_world:Callable,max_px:=14.0)->int:
	var best=-1; var bd=max_px
	for i in P.size():
		var w:Vector3=to_world.call(P[i])
		if cam.is_position_behind(w): continue
		var d=cam.unproject_position(w).distance_to(screen_pos)
		if d<bd: bd=d; best=i
	return best

# ---------------------------------------------------------------- fog, scouting and jumps
const SEE=120.0     # how far you see round a star you visit
func reset():
	at=home; seen.resize(0); seen.resize(P.size()); been={}; trip=null; own={home:{f="mine"}}; raising=null; caps={home:{auto=false,t=60.0}}; building=[]; visit(home)
func visit(i):
	been[i]=1; reveal(P[i],SEE*see_k)
func reveal(c:Vector3,r:float):
	var r2=r*r
	for j in P.size(): if P[j].distance_squared_to(c)<r2: seen[j]=1
var see_k=1.0
var range_=80.0
func set_ship(h):
	# range comes from the Wayfarer's engine: each mark reaches further. The wreck scanner sees further.
	range_=70.0; see_k=1.0
	if h==null: return
	for p in h.parts:
		if p==null: continue
		if p.s=="engine": range_=70.0+28.0*(p.t-1)+(25.0 if p.k=="torch" else 10.0 if p.k=="burner" else 0.0)
		if p.s=="special" and p.k=="scanner": see_k=1.35
func dist(a,b)->float: return P[a].distance_to(P[b])
func cost(j)->int: return int(12+dist(at,j)*.45)
func why_not(j)->String:
	if trip!=null: return "The Wayfarer is already jumping."
	if j==at: return "The Wayfarer is here."
	if seen.size()==0 or seen[j]==0: return "Nobody has seen this star yet. Jump closer to it."
	if dist(at,j)>range_: return "Too far for the drive: %d away, it reaches %d. A better engine reaches further."%[roundi(dist(at,j)),roundi(range_)]
	return ""
func jump(j):
	trip={a=at,b=j,t=0.0,T=3.0+dist(at,j)/30.0}
func tick(dt)->int:
	# returns the star arrived at, or -1
	if trip==null: return -1
	trip.t+=dt
	if trip.t<trip.T: return -1
	var b=int(trip.b); at=b; trip=null; var first=not been.has(b); visit(b)
	return b if first else -1
func ship_pos()->Vector3:
	if trip==null: return P[at]
	var k=clampf(trip.t/trip.T,0.0,1.0); k=k*k*(3.0-2.0*k)
	return P[int(trip.a)].lerp(P[int(trip.b)],k)+Vector3(0,sin(k*PI)*6.0,0)
func seen_n()->int:
	var n=0
	for v in seen: n+=v
	return n
func dump(): return {at=at,seen=Marshalls.raw_to_base64(seen),been=been.keys(),trip=trip,own=own.keys().map(func(k): return [k,own[k].f]),raising=raising,caps=caps.keys().map(func(k): return [k,caps[k].auto]),bld=building}
func undump(d):
	reset()
	if d.is_empty(): return
	at=int(d.get("at",home)); var sb=Marshalls.base64_to_raw(d.get("seen",""))
	if sb.size()==P.size(): seen=sb
	been={}; for b in d.get("been",[]): been[int(b)]=1
	if not been.has(home): been[home]=1
	trip=d.get("trip",null)
	if trip!=null: trip={a=int(trip.a),b=int(trip.b),t=float(trip.t),T=float(trip.T)}
	for o in d.get("own",[]): own[int(o[0])]={f=str(o[1])}
	if not own.has(home): own[home]={f="mine"}
	raising=d.get("raising",null)
	if raising!=null: raising={i=int(raising.i),left=float(raising.left)}
	caps={home:{auto=false,t=60.0}}
	for c in d.get("caps",[]): caps[int(c[0])]={auto=bool(c[1]),t=60.0}
	building=[]; for q in d.get("bld",[]): building.append({i=int(q.i),left=float(q.left),cap=int(q.cap)})

# ---------------------------------------------------------------- settling and territory
const CLAIM=60.0     # how far a settled star's claim spreads on the map
const SUPPLY=110.0   # settled stars further apart than this can't pass goods along
const RICH={"poor":.06,"fair":.12,"rich":.20,"very rich":.30}
const FOCUS={mine=["Mine","Its bodies are worked for what they hold."],trade=["Trade","It sells what it digs: credits instead, and a little more of them."],guard=["Guard","Watches the space round it: half the goods, and it sees twice as far."]}
func admin(bubbles:int)->int: return 3+bubbles/4+3*(caps.size()-1)
func outpost_cost()->Dictionary:
	var k=1.0+.3*maxf(0,own.size()-1); return {metal=int(120*k),hull=int(40*k),cr=int(220*k)}
func why_not_settle()->String:
	if trip!=null: return "The Wayfarer has to arrive first."
	if own.has(at): return "Already yours."
	if raising!=null: return "An outpost is already being raised at %s."%name(raising.i)
	return ""
func settle():
	raising={i=at,left=40.0}
func linked()->Dictionary:
	# stars that can pass goods home, hop by hop
	var out={home:1}; var todo=[home]
	while not todo.is_empty():
		var a=todo.pop_back()
		for b in own:
			if not out.has(b) and dist(a,b)<=SUPPLY: out[b]=1; todo.append(b)
	return out
func income(bubbles:int)->Dictionary:
	# per second, from every linked outpost. Past the admin limit each one gives half
	var L=linked(); var out={}; var n=0
	for i in own:
		if i==home or not L.has(i): continue
		n+=1; var k=(1.0 if n<=admin(bubbles) else .5)*(1.0+.12*ring(i))*(.5 if own[i].f=="guard" else 1.0)
		for b in system(i):
			var v=RICH[b.rich]*k
			if own[i].f=="trade": out["cr"]=out.get("cr",0.0)+v*6.0
			else: out[b.res]=out.get(b.res,0.0)+v
	return out
func claimed(j)->int:
	# 2 = yours, 1 = inside your claim, 0 = nobody's
	if own.has(j): return 2
	for i in own: if P[i].distance_squared_to(P[j])<CLAIM*CLAIM: return 1
	return 0
func raise_tick(dt)->int:
	if raising==null: return -1
	raising.left-=dt
	if raising.left>0: return -1
	var i=int(raising.i); raising=null; own[i]={f="mine"}; reveal(P[i],SEE*see_k*1.2)
	return i

# ---------------------------------------------------------------- sectors and governors (as in Stellaris: you run the frontier, governors run the rest)
const SECTOR=200.0   # how far a capital's sector reaches
func sector_of(i)->int:
	var best=home; var bd=1e18
	for c in caps:
		var d=P[c].distance_squared_to(P[i])
		if d<bd and d<SECTOR*SECTOR: bd=d; best=c
	return best
func members(c)->Array: return own.keys().filter(func(i): return sector_of(i)==c)
func cap_cost()->Dictionary: var n=caps.size(); return {cr=500*n,circuits=30*n,rp=60*n}
func why_not_cap(i)->String:
	if not own.has(i): return "Only one of your own stars can be a capital."
	if caps.has(i): return "Already a sector capital."
	for c in caps: if P[c].distance_to(P[i])<SECTOR*.6: return "Too close to %s. Capitals need room for a sector of their own."%name(c)
	return ""
func richness(i)->float:
	var v=0.0
	for b in system(i): v+=RICH[b.rich]
	return v
func gov_pick(c):
	# the governor's choice: the richest star they can see within reach of the sector, not already taken
	var M=members(c); var best=-1; var bv=-1.0; var L_=linked()
	for j in P.size():
		if seen[j]==0 or own.has(j) or building.any(func(q): return q.i==j) or (raising!=null and raising.i==j): continue
		if P[j].distance_to(P[c])>SECTOR: continue
		var near_=false
		for m in M: if L_.has(m) and P[m].distance_to(P[j])<=SUPPLY*.95: near_=true; break
		if not near_: continue
		var v=richness(j)-P[j].distance_to(P[c])*.002
		if v>bv: bv=v; best=j
	return best
func gov_tick(dt,can_pay:Callable,pay:Callable)->Array:
	# returns stars settled this tick
	var done=[]
	for q in building: q.left-=dt
	for q in building.filter(func(q): return q.left<=0): own[q.i]={f="mine"}; reveal(P[q.i],SEE*see_k); done.append(q.i)
	building=building.filter(func(q): return q.left>0)
	for c in caps:
		if not caps[c].auto: continue
		caps[c].t-=dt
		if caps[c].t>0 or building.any(func(q): return q.cap==c): continue
		caps[c].t=45.0
		var j=gov_pick(c); if j<0: continue
		var cost=outpost_cost(); if not can_pay.call(cost): continue
		pay.call(cost); building.append({i=j,left=50.0,cap=c})
	return done
func routes()->Array:
	# each linked star sends its goods one hop towards home: pairs [from, to]
	var L_=linked(); var par={home:-1}; var todo=[home]; var out=[]
	while not todo.is_empty():
		var a=todo.pop_front()
		for b in own:
			if L_.has(b) and not par.has(b) and dist(a,b)<=SUPPLY: par[b]=a; todo.append(b); out.append([b,a])
	return out
