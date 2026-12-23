class_name Peoples
extends RefCounted
# the others who live out there. each later galaxy has one people with a few places of its own (AREAS[i].pw, and areas[i].pw once that changes).
# they ask for things, they're attacked, and once they trust you they take ground from the enemy too. what they hold counts as in good hands
const WHO=[{},
	{n="The Ferry Guild",s="They were moving other people's things before there were other people.",col="6fc3d8",ic="fleet",fx={trade=.10,speed=.05},g="Better prices everywhere, and faster ships",mesh="y_exchange_0",hi="You're expected. You're also late, but we shan't mention it."},
	{n="The Lamplit Cantons",s="Eleven towns, forty opinions, and one very good library.",col="e8c765",ic="research",fx={r_rp=.10,xp=.10},g="More research, and crews who learn faster",mesh="y_orchard_0",hi="We've voted to be pleased to see you. It was close."},
	{n="The Ironwrights",s="They build ships the way other people keep bees.",col="d98a5a",ic="build",fx={yard=.15,hull=.05},g="Faster yards and tougher hulls",mesh="y_exchange_0",hi="Who did that weld? No, don't tell me. Come in."},
	{n="The Last Parish",s="The Dominion has always meant to get round to them.",col="b7d18a",ic="heart",fx={dmg=.06,mood=4},g="Ships hit harder, and people sleep better",mesh="y_orchard_0",hi="We'd stopped setting a place for visitors. Sit down, sit down."}]
const STEP=[[85,"Sworn to you","They fly with you: every garrison in this galaxy is a tenth weaker, and attacks on you here come a fifth weaker."],[65,"Allied","They go to war beside you, and take ground from the enemy themselves."],[45,"Friendly","Your fleets can mend in their docks, and they share what they're good at."],[0,"Wary","They keep their distance. Send what they ask for, and come when they're attacked."]]
const ASK=[["glass","cloth","food"],["cloth","parts","brandy","food"],["parts","brandy","instr","metal"],["instr","brandy","parts","circuits"],["instr","engine","brandy","hull"]]
var g
var P={}
var t=0.0
var towns={}
func reset():
	P={}
	t=0.0
	towns={}
func dump():
	return P
func undump(d):
	reset()
	if not d is Dictionary:
		return
	for k in d:
		P[int(k)]=d[k]
		if P[int(k)].sg!=null:
			P[int(k)].sg.i=int(P[int(k)].sg.i)
func holds(i):
	# which people live there, or -1
	if not Data.war:
		return -1
	return int(g.areas[i].get("pw",Data.AREAS[i].get("pw",-1))) if i<g.areas.size() and not g.areas[i].won else -1
func places(k):
	return Data.GAL[k].areas.filter(func(i): return holds(i)==k)
func met(k):
	return P.has(k)
func rel(k):
	return float(P[k].rel) if P.has(k) else 0.0
func friend(k):
	return rel(k)>=45.0
func ally(k):
	return rel(k)>=65.0
func sworn(k):
	return rel(k)>=85.0
func step(k):
	for q in STEP:
		if rel(k)>=q[0]:
			return q
	return STEP[-1]
func sieged(i):
	return P.values().any(func(p): return p.sg!=null and p.sg.here and int(p.sg.i)==i)
func warm(k,n):
	var was=step(k)[1]
	P[k].rel=clampf(rel(k)+n,0.0,100.0)
	if step(k)[1]!=was:
		g.gr.changed()
		if n>0:
			g.hud.big("%s: %s"%[WHO[k].n,step(k)[1].to_lower()])
			g.notify("%s are %s now. %s"%[WHO[k].n,step(k)[1].to_lower(),step(k)[2]],"f2c46d")
			g.play("victory")
func gifts():
	var o={}
	for k in P:
		var m=1.0 if ally(k) else .5 if friend(k) else 0.0
		if m>0.0 and places(k).size()>0:
			for q in WHO[k].fx:
				o[q]=o.get(q,0.0)+WHO[k].fx[q]*m
	return o
# ---- time
func tick(dt):
	if not Data.war:
		return
	t-=dt
	if t>0.0:
		return
	t=2.0
	for k in range(1,5):
		if not P.has(k):
			if places(k).any(func(i): return g.wd.has(i)):
				meet(k)
			continue
		if places(k).is_empty() and P[k].sg==null:
			continue
		live(k,2.0)
func meet(k):
	P[k]={rel=30.0,str=0.0,want={},wt=60.0,till=0.0,sg=null,st=1500.0,ex=700.0,took=0,lost=0,kept=0}
	P[k].str=g.fn.force(places(k)[0])*.6
	g.hud.big(WHO[k].n)
	g.notify("Somebody lives here. %s \"%s\""%[WHO[k].s,WHO[k].hi],"f2c46d")
	g.play("good")
func live(k,dt):
	var p=P[k]
	var L=places(k)
	if L.size()>0:
		p.str=minf(g.fn.force(L[0])*(.5+.01*p.rel),p.str+g.fn.force(L[0])*.02*dt/60.0*L.size()**.5)
	# what they'd like
	if p.want.is_empty():
		p.wt-=dt
		if p.wt<=0.0 and L.size()>0:
			ask(k)
	elif g.T>float(p.till):
		p.want={}
		p.wt=randf_range(300,500)
		warm(k,-3.0)
		g.quiet("%s found what they needed somewhere else."%WHO[k].n,"ffb08a")
	# who's after them
	if p.sg!=null:
		siege(k,dt)
	else:
		p.st-=dt
		if p.st<=0.0 and L.size()>1:
			p.st=randf_range(1300,2100)*lerpf(1.0,g.pace,.5)
			threaten(k)
	if ally(k) and L.size()>0:
		p.ex-=dt
		if p.ex<=0.0:
			p.ex=randf_range(900,1400)*lerpf(1.0,g.pace,.5)
			advance(k)
func ask(k):
	var q=ASK[k].filter(func(x): return g.ind.can_make(x) or x in Data.BAR)
	var x=q.pick_random()
	var v=(900.0+130.0*g.fn.ground())*Data.PAY[Data.GAL[k].t]
	var n=int(snappedf(minf(v/Data.PRICE[x],g.ind.room.get(x,1e6)*.6),5))
	P[k].want={k=x,n=maxi(20,n),cr=int(snappedf(v*1.4,50)),rp=int(snappedf(v*.12,10))}
	P[k].till=g.T+1500.0
	g.notify("%s are asking for %s %s. They'll pay %d credits, and remember it."%[WHO[k].n,g.hud.nice(P[k].want.n),Data.RNAME[x].to_lower(),P[k].want.cr],WHO[k].col)
func why_send(k):
	var w=P[k].want
	return "You have %s of %s."%[g.hud.nice(int(g.res.get(w.k,0.0))),g.hud.nice(w.n)] if g.res.get(w.k,0.0)<w.n else ""
func send(k):
	var p=P[k]
	if p.want.is_empty() or why_send(k)!="":
		return false
	g.res[p.want.k]-=p.want.n
	g.res.cr+=p.want.cr
	g.res.rp+=p.want.rp
	p.want={}
	p.wt=randf_range(420,760)
	g.play("trade")
	warm(k,11.0)
	return true
# ---- they are attacked
func threaten(k):
	# only while there's a lord with a yard anywhere in the galaxy to send somebody
	var R=range(Data.REG.size()).filter(func(r): return Data.REG[r].k==k and not g.wr.broken(r) and g.wr.left(r,"yard")>0)
	if R.is_empty():
		return
	var L=places(k).filter(func(i): return g.wd.has(i))
	if L.is_empty():
		return
	var i=L.pick_random()
	var v=g.fn.force(i)*randf_range(.45,.75)
	P[k].sg={i=i,v=v,t=240.0,here=false,r=R.pick_random()}
	g.notify("%s is sending ships against %s at %s. Strength about %d. They'll be there in four minutes, and they're asking for help."%[g.wr.lord(P[k].sg.r),WHO[k].n,Data.AREAS[i].name,int(snappedf(v,50))],"ff9a7a")
	g.play("alert")
func siege(k,dt):
	var p=P[k]
	var i=int(p.sg.i)
	p.sg.t-=dt
	if not p.sg.here:
		if p.sg.t>0.0:
			return
		var mine_=g.wd.W.has(i) and g.wr.there(i)
		if mine_:
			p.sg.here=true
			p.sg.t=480.0
			g.wr.more(i,p.sg.v,g.fn.way_in(i))
			g.areas[i].gf=p.sg.v
			g.notify("They're in %s, and so are you."%Data.AREAS[i].name,"ff7a5c")
			g.play("alert")
			return
		# nobody came. they do what they can
		var hold=randf()<p.str/(p.str+p.sg.v*1.1)
		p.sg=null
		if hold:
			p.str*=.8
			p.kept+=1
			g.notify("%s have held %s by themselves."%[WHO[k].n,Data.AREAS[i].name],"8fd07a")
		else:
			lose(k,i)
		return
	var v=g.fn.garrison(i)
	if v<=p.sg.v*.06:
		g.wr.quit_(i)
		p.sg=null
		p.kept+=1
		warm(k,16.0)
		g.notify("%s is safe. %s won't forget who came."%[Data.AREAS[i].name,WHO[k].n],"8fd07a")
		g.play("good")
	elif p.sg.t<=0.0 or not g.wr.there(i):
		p.sg=null
		lose(k,i,v)
func lose(k,i,v=0.0):
	var p=P[k]
	p.lost+=1
	g.areas[i].pw=-1
	if v<=0.0:
		var o=g.cur
		g.wd.enter(i)
		g.fn.dig_in(i,g.fn.force(i)*.7)
		g.wd.store()
		g.wd.enter(o)
	warm(k,-4.0)
	g.notify("%s have lost %s. Drive them out and you can give it back, or keep it."%[WHO[k].n,Data.AREAS[i].name],"ff7a5c")
	g.play("alert")
func theirs(i):
	return int(Data.AREAS[i].get("pw",-1))
func can_give(i):
	return Data.war and theirs(i)>0 and holds(i)<0 and not g.areas[i].won and g.wd.has(i) and g.fn.garrison(i)<=0.0 and met(theirs(i))
func give(i):
	if not can_give(i):
		return
	var k=theirs(i)
	g.areas[i].pw=k
	warm(k,22.0)
	g.notify("%s is theirs again. %s are putting the kettle on for everybody."%[Data.AREAS[i].name,WHO[k].n],"f2c46d")
# ---- and once they trust you, they take ground themselves
func advance(k):
	var L=[]
	for i in places(k):
		for q in g.fn.near(i):
			if q in L or not g.fn.wild(q) or g.areas[q].won or holds(q)>=0 or g.wr.use(q)=="keep":
				continue
			if not g.wd.has(q):
				g.wd.open_area(q)
			if g.fn.camped(q) and not (g.wd.W.has(q) and g.wr.there(q)):
				L.append(q)
	if L.is_empty():
		return
	L.sort_custom(func(a,b): return g.fn.garrison(a)<g.fn.garrison(b))
	var i=L[0]
	var p=P[k]
	if p.str<g.fn.garrison(i)*.9:
		return
	p.str*=.6
	p.took+=1
	g.wr.quit_(i)
	g.areas[i].gar=0.0
	g.areas[i].pw=k
	g.hud.big("%s have taken %s"%[WHO[k].n,Data.AREAS[i].name])
	g.notify("%s have thrown the enemy out of %s, and mean to stay."%[WHO[k].n,Data.AREAS[i].name],"8fd07a")
	g.play("good")
# ---- what their places look like
func pitch():
	for i in g.wd.W:
		var k=holds(i)
		var c=towns.get(i)
		var there=c!=null and is_instance_valid(c)
		if k>0 and not there:
			towns[i]=town(i,k,g.wd.W[i].net)
		elif k<=0 and there:
			c.queue_free()
			towns.erase(i)
func town(i,k,net):
	var c=Node3D.new()
	net.add_child(c)
	var r=RandomNumberGenerator.new()
	r.seed=9100+i
	var L=[[WHO[k].mesh,Vector3.ZERO,64.0,0.0]]
	for n in 3+r.randi()%2:
		var b=n*TAU/4+r.randf()*.6
		L.append([["y_orchard_0","y_exchange_0"][(n+k)%2],Vector3(cos(b),r.randf_range(-.22,.22),sin(b))*r.randf_range(58,86),r.randf_range(22,34),r.randf()*TAU])
	var ring=Node3D.new()
	c.add_child(ring)
	c.set_meta("ring",ring)
	for n in 26:
		var b=n*TAU/26
		L.append(["p_lantern_0",Vector3(cos(b)*50,-4+sin(b*4)*4.5,sin(b)*50),3.4 if n%2 else 2.6,b,ring])
	for q in L:
		var m=MeshInstance3D.new()
		m.mesh=City.mesh(q[0])
		if m.mesh==null:
			continue
		var mt=City.city_mat()
		mt.set_shader_parameter("tscale",.12)
		mt.set_shader_parameter("glow",1.5)
		City.skin(m,mt)
		m.scale=Vector3.ONE*q[2]/maxf(.5,m.mesh.get_aabb().size.length())
		m.position=q[1]
		m.rotation.y=q[3]
		(c if q.size()<5 else q[4]).add_child(m)
	var col=Color(WHO[k].col)
	for q in [[Vector3(0,24,0),Color(1.0,.78,.5),3.0,95.0],[Vector3(0,-20,0),col,2.0,80.0]]:
		var l=OmniLight3D.new()
		l.light_color=q[1]
		l.light_energy=q[2]
		l.omni_range=q[3]
		l.position=q[0]
		c.add_child(l)
	return c
func spin(dt):
	var c=towns.get(g.view)
	if c!=null and is_instance_valid(c) and c.has_meta("ring"):
		c.get_meta("ring").rotate_y(dt*.05)

