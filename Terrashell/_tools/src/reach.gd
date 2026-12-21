class_name Reach
extends RefCounted
# The empire past your own galaxy. Each galaxy you reach with an ark becomes a foothold whose governor
# settles it star by star, on its own, paying from the same stores you do. Zoomed all the way out,
# it is still your empire: it grows, it pays, and you can see it working.

var g
var gal=[]             # galaxy positions in the universe layer (index 0 is home)
var held={}            # galaxy -> {n=stars held, t=seconds to next, f=focus}
var arks=[]            # {a,b,t,T}
var uni=[]             # universe positions in the multiverse layer (index 0 is home)
var uheld={}           # universe -> {n=galaxies held, t}
var rifts=[]           # {a,b,t,T}
const RIFT_T=420.0
const ARK_T=240.0
const FOCUS={grow=["Grow","Settles a new star every minute or so."],mine=["Mine","Grows slowly, sends half as much again."],guard=["Guard","Hardly grows, but nothing out there bothers it."]}

func setup(cos):
	gal=cos.uni_all; uni=cos.mul_all

func name(i:int)->String:
	if i==0: return "Home galaxy"
	for q in g.sites: if q.tier==4 and q.p.distance_to(gal[i])<1.0: return q.name
	var r=RandomNumberGenerator.new(); r.seed=hash("gal%d"%i)
	var A=["Veil","Ember","Ashen","Silver","Lantern","Hollow","Tide","Crown","Briar","Cinder","Gloam","Lark","Mire","Quill","Rook","Thistle"]
	var B=["Reach","Wheel","Drift","Spiral","Cloud","Shoal","Wake","Hearth","Fold","Bloom"]
	return "The %s %s"%[A[r.randi()%A.size()],B[r.randi()%B.size()]]

func kind(i:int)->String:
	return ["spiral","barred spiral","elliptical","ring","irregular"][hash("k%d"%i)%5]

func range_()->float:
	# arks reach further with research and with how much of your own galaxy you hold
	var S_=g.cosmos.stars; var n=S_.own.size() if S_!=null else 1
	return 260.0+12.0*n+40.0*float(g.gt.beaten())

func ark_cost()->Dictionary:
	var k=1.0+.6*held.size()
	return {cr=int(4000*k),metal=int(1500*k),hull=int(600*k),crystal=int(400*k),circuits=int(200*k)}

func why_not_ark(b:int)->String:
	var S_=g.cosmos.stars
	if S_==null or S_.own.size()<10: return "An ark needs a strong home: hold at least 10 stars in your own galaxy first."
	if b==0 or held.has(b): return "Already yours."
	if arks.any(func(q): return q.b==b): return "An ark is already on its way."
	if arks.size()>=2: return "Two arks at a time is all the yards can manage."
	var src=from_for(b)
	if src<0: return "Too far for an ark: it reaches %d from a galaxy you hold."%roundi(range_())
	return ""

func from_for(b:int)->int:
	# the nearest galaxy you hold that is within an ark's reach
	var best=-1; var bd=1e18; var R=range_()
	for a in [0]+held.keys():
		var d=gal[a].distance_to(gal[b])
		if d<=R and d<bd: bd=d; best=a
	return best

func launch(b:int):
	arks.append({a=from_for(b),b=b,t=0.0,T=ARK_T})

func income()->Dictionary:
	# what the far galaxies send home each second
	var out={}
	for i in held:
		var q=held[i]; var k=float(q.n)*(1.5 if q.f=="mine" else 1.0)
		out.cr=out.get("cr",0.0)+.35*k; out.ore=out.get("ore",0.0)+.06*k; out.metal=out.get("metal",0.0)+.05*k
		out.crystal=out.get("crystal",0.0)+.04*k; out.energy=out.get("energy",0.0)+.05*k; out.rp=out.get("rp",0.0)+.02*k
	return out

func tick(dt)->Array:
	# returns galaxies reached this tick
	var got=[]
	for q in arks: q.t+=dt
	for q in arks.filter(func(q): return q.t>=q.T): held[q.b]={n=1,t=60.0,f="grow"}; got.append(q.b)
	arks=arks.filter(func(q): return q.t<q.T)
	for i in held:
		var q=held[i]; q.t-=dt*(1.0 if q.f=="grow" else .4 if q.f=="mine" else .1)
		if q.t<=0.0 and q.n<400:
			q.t=60.0+q.n*1.5; var c={cr=200+q.n*12,metal=60+q.n*4}
			if g.can(c): g.pay(c); q.n+=1
	return got

func ark_pos(q)->Vector3:
	var k=clampf(q.t/q.T,0.0,1.0); k=k*k*(3.0-2.0*k)
	return gal[q.a].lerp(gal[q.b],k)

func dump(): return {held=held.keys().map(func(k): return [k,held[k].n,held[k].f]),arks=arks,uheld=uheld.keys().map(func(k): return [k,uheld[k].n]),rifts=rifts}
func undump(d):
	held={}; arks=[]
	for q in d.get("held",[]): held[int(q[0])]={n=int(q[1]),t=60.0,f=str(q[2])}
	for q in d.get("arks",[]): arks.append({a=int(q.a),b=int(q.b),t=float(q.t),T=float(q.T)})
	uheld={}; rifts=[]
	for q in d.get("uheld",[]): uheld[int(q[0])]={n=int(q[1]),t=180.0}
	for q in d.get("rifts",[]): rifts.append({a=int(q.a),b=int(q.b),t=float(q.t),T=float(q.T)})

# ---------------------------------------------------------------- the multiverse: other universes, reached through rifts
const LAWS=["Glass is stronger here: every bubble mends itself.","Light is slow here: ships arrive late but arrive rich.","Metal grows here, like coral.","Here nobody forgets: crews learn twice as fast.","The stars are close together: arks need no fuel.","Time runs warm here: everything grows faster.","Here the dark listens. Be polite."]
func uname(i:int)->String:
	if i==0: return "Your universe"
	var r=RandomNumberGenerator.new(); r.seed=hash("uni%d"%i)
	return "Universe %s"%["Aster","Brume","Corvid","Dun","Elder","Fathom","Gilt","Heron","Isle","Juniper","Kestrel","Loom","Marrow","Nadir"][r.randi()%14]+["","-2","-3","-7"][r.randi()%4]
func law(i:int)->String: return LAWS[hash("law%d"%i)%LAWS.size()]
func rift_cost()->Dictionary:
	var k=1.0+.8*uheld.size()
	return {cr=int(30000*k),metal=int(8000*k),crystal=int(4000*k),circuits=int(2000*k),rp=int(3000*k)}
func why_not_rift(b:int)->String:
	if held.size()<4: return "A rift ship needs a reach across galaxies first: hold at least 4 other galaxies."
	if b==0 or uheld.has(b): return "Already yours."
	if rifts.size()>=1: return "One rift ship at a time. The first one is still out there."
	return ""
func launch_rift(b:int):
	var a=0; var bd=1e18
	for c in [0]+uheld.keys(): if uni[c].distance_to(uni[b])<bd: bd=uni[c].distance_to(uni[b]); a=c
	rifts.append({a=a,b=b,t=0.0,T=RIFT_T})
func rift_pos(q)->Vector3:
	var k=clampf(q.t/q.T,0.0,1.0); k=k*k*(3.0-2.0*k)
	return uni[q.a].lerp(uni[q.b],k)
func tick_mul(dt)->Array:
	var got=[]
	for q in rifts: q.t+=dt
	for q in rifts.filter(func(q): return q.t>=q.T): uheld[q.b]={n=1,t=180.0}; got.append(q.b)
	rifts=rifts.filter(func(q): return q.t<q.T)
	for i in uheld:
		var q=uheld[i]; q.t-=dt
		if q.t<=0.0 and q.n<300:
			q.t=180.0+q.n*6.0; var c={cr=3000+q.n*200,metal=800+q.n*40}
			if g.can(c): g.pay(c); q.n+=1
	return got
func income_mul()->Dictionary:
	var out={}
	for i in uheld:
		var k=float(uheld[i].n)*12.0
		out.cr=out.get("cr",0.0)+.35*k; out.metal=out.get("metal",0.0)+.05*k; out.crystal=out.get("crystal",0.0)+.04*k; out.rp=out.get("rp",0.0)+.03*k
	return out
