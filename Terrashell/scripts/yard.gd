class_name Yard
extends RefCounted
# fittings per ship class, fleet colours, ship names and veterans
const FIT={std=["Standard","As the yard draws it",1.0,1.0,1.0,1.0],guns=["Gunnery","+12% damage, -10% hull",1.12,.90,1.0,1.0],plate=["Heavy plate","+15% hull, -10% speed",1.0,1.15,1.0,.90],screen=["Deep shields","+20% shields, -6% damage",.94,1.0,1.2,1.0],swift=["Stripped","+15% speed, -10% hull",1.0,.90,1.0,1.15]}
const LIV=[["Emberhold bronze",Color(1,1,1)],["Deep water",Color(.62,.86,1.22)],["Signal red",Color(1.35,.62,.52)],["Moss",Color(.78,1.12,.66)],["Bone",Color(1.5,1.46,1.36)],["Night shift",Color(.52,.52,.62)],["Marigold",Color(1.45,1.06,.45)]]
const RANK=["","Seasoned","Veteran","Elite"]
const NEED=[0.0,1.5,5.0,12.0]
const A=["Patient","Crooked","Borrowed","Last","Second","Unlikely","Quiet","Brass","Singing","Stubborn","Honest","Late","Glass","Lucky","Tired","Bright","Northern","Improper","Gentle","Hungry"]
const B=["Kettle","Lantern","Argument","Promise","Anvil","Orchard","Winter","Sparrow","Margin","Cathedral","Apology","Harvest","Compass","Umbrella","Verdict","Thimble","Hour","Bellows","Teapot","Horizon"]
var g
var fit={}
var livery=0
func reset():
	fit={}
	livery=0
	paint()
func dump():
	return {fit=fit,liv=livery}
func undump(d):
	if d.is_empty():
		return
	fit=d.fit
	livery=int(d.liv)
	paint()
func paint():
	if Ship.mats.has("b"):
		Ship.mats.b.set_shader_parameter("tint",LIV[livery][1])
func set_livery(i):
	livery=i
	paint()
func f(_c):
	return FIT.std
func refit_cost(c):
	var n=g.all_ships().filter(func(s): return s.side==0 and s.cls==c).size()/(3.0 if c=="fighter" else 1.0)
	return {cr=int(Data.SHIP[c].cost.cr*.10*n),hull=int(Data.SHIP[c].cost.hull*.06*n)}
func refit(c,k):
	var q=refit_cost(c)
	if fit.get(c,"std")==k:
		return
	if not g.can(q):
		return g.notify("A refit of every %s costs %s."%[Data.SHIP[c].name.to_lower(),g.hud.costs(q)],"ff9a7a")
	g.pay(q)
	fit[c]=k
	g.play("build")
	g.notify("%s: %s."%[Data.SHIP[c].name,FIT[k][0]],"7fd0ff")
	g.wd.apply_all()
func christen(s):
	if s.side==0 and Hangar.SLOTS.has(s.cls) and s.cls!="scout" and s.nm=="" and s.drone==null:
		s.nm="%s %s"%[A.pick_random(),B.pick_random()]
func credit(s,t):
	if s==null or not is_instance_valid(s) or not s is Ship or s.side!=0:
		return
	if s.drone!=null:
		if is_instance_valid(s.drone):
			credit(s.drone,t)
		return
	s.kl+=1
	earn(s,(t.maxhp+t.maxsh)/float(s.maxhp+s.maxsh))
func earn(s,x):
	s.xp+=x*(1.0+g.gr.v("xp")+s.fx.get("learn",0.0))
	var r=rank(s)
	if r>s.rk:
		s.rk=r
		g.apply_ship(s)
		if s.nm!="" or r>=3:
			g.quiet("%s is now %s, with %d kills."%["The "+s.nm.trim_prefix("The ") if s.nm!="" else "A "+Data.SHIP[s.cls].name.to_lower(),RANK[r].to_lower(),s.kl],"f2c46d",g.gr.cap_open(s))
func rank(s):
	var r=0
	for i in 4:
		if s.xp>=NEED[i]:
			r=i
	return r
func best():
	var l=g.all_ships().filter(func(s): return s.side==0 and s.rk>0)
	l.sort_custom(func(a,b): return a.xp*Data.LEN[a.cls]>b.xp*Data.LEN[b.cls])
	return l.slice(0,6)

