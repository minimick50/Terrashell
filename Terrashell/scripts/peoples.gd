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
# something each of them would only tell a friend. three parts: how much they have to trust you, what it's called, what they say, what it takes, and how it ends
const TALE=[[],
	[[40,"A boat that isn't ours","A boat has been working our route for two hundred years. It isn't one of ours. It's never late. We'd like to fit out something fast enough to ask it why.",["parts","cloth"],"It wouldn't stop. But it slowed down, which the old hands say is as good as hello."],
	[62,"The extra stop","It has a timetable. It's ours, from the year the Guild began, with one stop on it that nobody has heard of. We want to go and look.",["instr","food"],"The stop is a platform, a bench and a lamp. Somebody has been filling the lamp."],
	[82,"The far end of the line","We mean to put that stop back on the timetable, and build the other end of the line beside you.",["metal","glass","engine"],"The boat came in at nine minutes past. It tied up. It hasn't left."]],
	[[40,"The forty-first vote","We held a vote. Forty voters, forty-one papers. The extra one was right. We'd like to hold it again properly, with refreshments.",["brandy","cloth"],"Forty-one again. It voted for shorter meetings. It carried."],
	[62,"The empty chair","We've put out a chair for it. The library has found minutes in the same hand, from before there was a library. We need better glasses to read them.",["instr","crystal"],"The oldest page says: \"Proposed, that we leave the lamp on for whoever comes.\" Carried, with nobody present."],
	[82,"The lending library","We'd like to put the books where anybody can reach them, beside you, and leave the lamp on.",["glass","parts","instr"],"The first book borrowed was the minutes. It's been returned. There's a note in it that says thank you."]],
	[[40,"The unsigned weld","Every weld here is signed. There's a ship on slip nine with none signed at all, and nobody started her. Send plate. Let's see what she does.",["metal","parts"],"The plate was gone by morning and she's eleven feet longer. Very neat work. Annoyingly neat."],
	[62,"A gap the shape of an engine","She's left a hole in her side the shape of an engine. That's as close to a please as we've had.",["engine","circuits"],"She fitted it herself. Then she swept the slip."],
	[82,"Somewhere to go","She's finished, and she won't launch until there's somewhere to go to. We'd like to build her a berth beside you.",["metal","hull","glass"],"She went down the slip at dawn without a bottle or a speech. She's moored by your home now, and ships near her mend."]],
	[[40,"The bell that rang first","Our bell rings before trouble comes. This week it rang and nothing came. It's still ringing, very quietly. Sit up with us. Bring something warm.",["food","brandy"],"At four in the morning it stopped. Everybody had stayed. Somebody said perhaps that was what it was for."],
	[62,"The names inside","There are names cast inside the bell. We thought they were the founders'. The last one is yours. We'd like to clean it and read the rest.",["cloth","instr"],"It was cast three hundred years ago. We've decided to take it as an invitation."],
	[82,"A second bell","We'd like to cast another and hang it by you, so each can hear if the other's in trouble.",["metal","glass","hull"],"They rang together once, when it was hung. Nothing was coming. It was just to say so."]]]
const KEEP=[{},{n="The Long Ferry",fx={trade=.08,room=.08},g="Better prices, and more room at home for goods",mesh="y_exchange_0",at=[-205,46,95],s=40.0},
	{n="The Lending Library",fx={r_rp=.08,xp=.08},g="More research, and crews learn faster",mesh="y_orchard_0",at=[175,-38,-165],s=40.0},
	{n="The Unsigned Berth",fx={repair=.15,yard=.08,cap=4},g="Ships mend and are built faster, and four more berths",mesh="scaffold_1",at=[-95,-58,-215],s=52.0},
	{n="The Second Bell",fx={dmg=.04,mood=3},g="Ships hit harder, and people sleep better",mesh="b_bell_0",at=[225,62,65],s=30.0}]
const ASK=[["glass","cloth","food"],["cloth","parts","brandy","food"],["parts","brandy","instr","metal"],["instr","brandy","parts","circuits"],["instr","engine","brandy","hull"]]
var g
var P={}
var t=0.0
var towns={}
func reset():
	P={}
	t=0.0
	towns={}
	gifts_={}
func dump():
	return P
func undump(d):
	reset()
	if not d is Dictionary:
		return
	for k in d:
		P[int(k)]=d[k]
		P[int(k)].tale=int(P[int(k)].get("tale",0))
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
	for k in P:
		if part_(k)>=3:
			for q in KEEP[k].fx:
				o[q]=o.get(q,0.0)+KEEP[k].fx[q]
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
func guide_on(k):
	# they know what lies past their own towns, and tell a friend. if there's nowhere else to go they'll tell anybody, or their good nature would shut the road
	if not friend(k) and Data.GAL[k].areas.any(func(i): return g.wd.has(i) and not g.safe(i)):
		return
	for i in places(k):
		if not g.wd.has(i):
			continue
		var L=Data.lanes(i).filter(func(j): return not g.wd.has(j))
		for j in L:
			g.wd.open_area(j)
		if L.size()>0:
			g.notify("%s have shown you the way on from %s, to %s."%[WHO[k].n,Data.AREAS[i].name," and ".join(L.map(func(j): return Data.AREAS[j].name))],WHO[k].col)
func live(k,dt):
	var p=P[k]
	var L=places(k)
	guide_on(k)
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
func part_(k):
	return int(P[k].get("tale",0))
func tale(k):
	# the next part of what they'd like to tell you, if they trust you that far
	if not met(k) or part_(k)>=3 or places(k).is_empty():
		return null
	var q=TALE[k][part_(k)]
	return q if rel(k)>=q[0] else null
func tale_cost(k):
	var q=TALE[k][part_(k)]
	var v=(2600.0+230.0*g.fn.ground())*Data.PAY[Data.GAL[k].t]*[1.0,1.7,2.8][part_(k)]
	var o={}
	for x in q[3]:
		o[x]=int(snappedf(minf(v/q[3].size()/Data.PRICE[x],g.ind.room.get(x,1e6)*.7),5))
	return o
func tell(k):
	var q=tale(k)
	if q==null or not g.can(tale_cost(k)):
		return false
	g.pay(tale_cost(k))
	P[k].tale=part_(k)+1
	g.hud.big(q[1])
	g.notify(q[4],WHO[k].col)
	g.play("victory" if part_(k)==3 else "good")
	warm(k,7.0)
	if part_(k)==3:
		g.notify("%s stands beside your home. %s."%[KEEP[k].n,KEEP[k].g],"f2c46d")
		g.gr.changed()
	return true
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
var gifts_={}
func pitch():
	for k in P:
		# what a finished story leaves beside your home
		if part_(k)<3 or not g.wd.W.has(0) or (gifts_.has(k) and is_instance_valid(gifts_[k])):
			continue
		var m=MeshInstance3D.new()
		m.mesh=City.mesh(KEEP[k].mesh)
		if m.mesh==null:
			continue
		var mt=City.city_mat()
		mt.set_shader_parameter("tscale",.12)
		mt.set_shader_parameter("glow",1.5)
		City.skin(m,mt)
		m.scale=Vector3.ONE*KEEP[k].s/maxf(.5,m.mesh.get_aabb().size.length())
		m.position=Vector3(KEEP[k].at[0],KEEP[k].at[1],KEEP[k].at[2])
		m.rotation.y=k*1.3
		g.wd.W[0].net.add_child(m)
		gifts_[k]=m
		if k==3:
			# and there she is, with nobody's name on her
			var sh=MeshInstance3D.new()
			sh.mesh=City.mesh("h_cruiser_0")
			if sh.mesh==null:
				continue
			var sm=City.city_mat()
			sm.set_shader_parameter("tscale",.3)
			sm.set_shader_parameter("glow",1.6)
			City.skin(sh,sm)
			m.add_child(sh)
			sh.top_level=true
			sh.global_transform=Transform3D(Basis.from_euler(Vector3(0,k*1.3,0)).scaled(Vector3.ONE*58.0/maxf(.5,sh.mesh.get_aabb().size.length())),m.position+Vector3(0,2,0))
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

