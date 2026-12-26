class_name Admiral
extends RefCounted
# fleets. every warship can carry a number from 1 to 8 (ctrl and a number key), and a number with a name and an order is a fleet.
# you say what you want done: they choose what to go for next, wait for each other, mend, call the settlers in, and have their losses replaced
const NAMES=["","The Lamplighters","The Night Mail","Kettle Squadron","The Tidewalkers","The Long Watch","The Brass Company","The Quiet Guard","Last Orders"]
const COL=["","f2c46d","7fd0ff","ff9a7a","8fd07a","c79bff","ffd9a0","7fe0d0","ff8fb0"]
const HOW={careful={n="Careful",k=1.75,d="Only goes for what it's sure of."},steady={n="Steady",k=1.35,d="Goes when the odds are good."},bold={n="Bold",k=1.05,d="Goes as soon as it might win. Expect to lose ships."}}
const WORTH={keep=.5,yard=.6,works=.6,store=.75,watch=.8}
var g
var F={}              # number -> what it is and what it's doing
var t=0.0
var bt=5.0
func reset():
	F={}
	t=0.0
	bt=5.0
func dump(): return F
func undump(d):
	reset()
	if not d is Dictionary: return
	for k in d:
		var f=blank(int(k))
		for q in d[k]: f[q]=d[k][q]
		for q in ["at","r","k","want","post","h"]: f[q]=int(f[q])
		F[int(k)]=f
func blank(n): return {nm=NAMES[n],o="none",at=-1,r=-1,k=-1,how="steady",want=0,h=-1,set=true,st="",til=0.0,post=0,mend=false,won=0,tk=false}
# ---- who's in it
func ships(n): return g.wd.fleet().filter(func(s): return s.group==n and g.warship(s))
func loose(): return g.wd.fleet().filter(func(s): return g.warship(s) and not F.has(s.group) and s!=g.pilot and s.title!="Wayfarer")
func free_():
	for n in range(1,9): if not F.has(n): return n
	return 0
func form(list):
	var n=free_()
	if n==0 or list.is_empty(): return 0
	F[n]=blank(n)
	for s in list: put(s,n)
	F[n].post=where(n)
	g.play("good")
	return n
func put(s,n):
	s.group=n
	if s is Mem and s.q!=null: s.q.g=n
func guards():
	# somebody whose job is home, or nobody
	return F.keys().filter(func(n): return F[n].o=="guard" and F[n].k==0 and ships(n).size()>0)
func can_guard(): return free_()>0 and guards().is_empty() and g.wd.fleet().filter(func(s): return g.warship(s) and s.title!="Wayfarer").size()>=7
func home_guard():
	# a few of the smaller ones stay behind and see to raiders, so the rest can go and win the war
	if not can_guard(): return 0
	var L=g.wd.fleet().filter(func(s): return g.warship(s) and s!=g.pilot and s.title!="Wayfarer")
	L.sort_custom(func(a,b): return a.maxhp+a.maxsh<b.maxhp+b.maxsh)
	var all=full(L)
	var o=[]
	var v=0.0
	for s in L:
		if o.size()>=3 and v>=all*.16: break
		o.append(s)
		v+=s.maxhp+s.maxsh
	var n=form(o)
	if n==0: return 0
	F[n].nm="The Home Guard"
	F[n].how="careful"
	order(n,"guard",0)
	F[n].post=0
	return n
func part(n):
	# the fleet is stood down. the ships stay where they are
	for s in ships(n): put(s,0)
	F.erase(n)
func where(n):
	# where most of it is
	var c={}
	for s in ships(n): c[s.ar]=int(c.get(s.ar,0))+1
	var b=0
	var m=0
	for a in c: if c[a]>m: m=c[a]; b=a
	return b
func might(L): return L.reduce(func(x,s): return x+s.hp+s.sh,0.0)
func full(L): return L.reduce(func(x,s): return x+s.maxhp+s.maxsh,0.0)
# ---- orders
func all_out(i):
	# everybody, together, but for whoever is minding the house
	var L=loose()
	var stay=guards()
	var out=F.keys().filter(func(n): return not n in stay)
	if L.size()>0:
		if out.is_empty(): form(L)
		else: for s in L: put(s,out[0])
	for n in F.keys(): if not n in stay: order(n,"take",i)
func order(n,o,x=-1):
	if not F.has(n): return
	var f=F[n]
	f.o=o
	f.hold=0.0
	f.free=g.T+15.0
	f.at=-1
	f.r=-1
	f.k=-1
	f.til=0.0
	f.mend=false
	f.st=""
	match o:
		"take": f.at=x
		"region": f.r=x
		"war","guard": f.k=x
		"hunt": f.h=x
	t=0.0
	g.play("click")
func foe_at(i): return g.fn.camped(i) or (g.areas[i].get("fallen",false) and g.fn.garrison(i)>0.0)      # theirs, or yours until lately
func aims(f):
	# everywhere this order takes in that's still theirs and can be reached
	var L=[]
	match f.o:
		"take": L=[f.at]
		"region": L=Data.REG[f.r].areas if f.r>=0 and f.r<Data.REG.size() else []
		"war": L=Data.GAL[f.k].areas if f.k>=0 else []
	return L.filter(func(i): return i>=0 and g.wd.has(i) and foe_at(i) and g.wd.route(0,i)!=null)
# ---- a fair comparison. strength is hull and shield, and that's only half of a fight: the other half is how hard each side hits for its size
var known_=.035        # what your ships hit for, for each point of strength, when none of them can be looked at
var est={}             # place -> [garrison, what it hits for], for the ones nobody has woken
func punch(L):
	# damage a second, for each point of strength
	var d=0.0
	var h=0.0
	for s in L:
		if s is Mem or not is_instance_valid(s): continue
		var D=Data.SHIP[s.cls]
		d+=D.dmg/maxf(.05,D.cd)*s.dmgk
		h+=s.maxhp+s.maxsh
	return d/h if h>0.0 else -1.0
func theirs(i):
	if g.wd.W.has(i):
		var p=punch(g.wr.gars(i) if i==g.cur else g.wd.W[i].ships.filter(func(s): return is_instance_valid(s) and s.has_meta("gar") and s.hp>0))
		if p>0.0: return p
	var v=g.fn.garrison(i)
	if not est.has(i) or absf(est[i][0]-v)>v*.25:
		var L=g.fn.muster(v)
		var k=1.0+.13*(g.tier_()-1)
		var h=0.0
		var d=0.0
		for c in L:
			h+=(Data.SHIP[c].hp+Data.SHIP[c].sh)*k
			d+=Data.SHIP[c].dmg/maxf(.05,Data.SHIP[c].cd)*k*[.8,1.0,1.1,1.25][g.diff]
		est[i]=[v,d*sqrt(clampf(v/maxf(1.0,h),.7,60.0))/maxf(1.0,v)] if h>0.0 else [v,.04]
	return est[i][1]
func edge(i,L=null):
	# how much more it takes to beat them than their strength says: 1 if they hit as hard for their size as you do, 1.4 if they hit twice as hard
	var p=punch(L if L!=null else g.wd.fleet().filter(func(s): return g.warship(s)))
	if p>0.0: known_=p
	return clampf(sqrt(theirs(i)/maxf(.001,known_)),.7,2.5)
const SAY=[[1.5,"You'd win this without much trouble."],[1.1,"You'd win, and lose some ships doing it."],[.8,"It would be close, and you'd lose most of the fleet either way."],[0.0,"You'd lose this one."]]
func verdict(i,me):
	var x=me/maxf(1.0,odds(i))
	for q in SAY: if x>=q[0]: return q[1]
	return SAY[-1][1]
func odds(i,L=null):
	# what it would take to match them, counting how hard they hit and whoever would come to help
	var v=g.fn.garrison(i)*edge(i,L)
	var r=g.wr.reg(i)
	if r>=0 and not g.wr.broken(r) and g.fn.near(i).any(func(q): return g.wr.listens(q) and g.wr.stands(q)): v*=1.2
	return v
func pick(n,me):
	var f=F[n]
	var L=aims(f)
	# two fleets don't go for the same place unless they're told to
	var taken_=[]
	for m in F: if m!=n and F[m].at>=0 and F[m].o in ["war","region"]: taken_.append(F[m].at)
	L=L.filter(func(i): return not i in taken_)
	if L.is_empty(): return [-1,-1]
	L.sort_custom(func(a,b): return odds(a)*WORTH.get(g.wr.use(a),1.0)<odds(b)*WORTH.get(g.wr.use(b),1.0))
	var least=L[0]
	for i in L:
		if odds(i)<odds(least): least=i
		if me>=odds(i)*HOW[f.how].k: return [i,least]
	return [-1,least]
# ---- what they do about it
func tick(dt):
	if F.is_empty(): return
	bt-=dt
	if bt<=0.0:
		bt=6.0
		build()
	t-=dt
	if t>0.0: return
	t=2.0
	for n in F.keys(): act(n)
func hurt_yard(n):
	# the nearest place that can mend them
	var a=where(n)
	if yard_at(a): return a
	var best=-1
	var bd=999
	for i in g.wd.all():
		if not yard_at(i): continue
		var r=g.wd.route(a,i)
		if r!=null and r.size()<bd:
			bd=r.size()
			best=i
	return best
func yard_at(i):
	if not g.areas[i].won: return g.pe.holds(i)>0 and g.pe.friend(g.pe.holds(i))
	var L=(g.cities if i==g.cur else g.wd.W[i].cities) if g.wd.W.has(i) else g.wd.Z[i].c if g.wd.Z.has(i) else []
	return L.any(func(c): return c.owner_id==0 and not c.dead and c.kind in ["shipyard","home"])
func go(L,i):
	var away=L.filter(func(s): return s.ar!=i and (s.way.is_empty() or s.way[-1]!=i) and s!=g.pilot and s.order!="repair")
	if away.size()>0:
		var b=randf()*TAU
		g.wd.send(away,i,Vector3(cos(b)*34.0,7.0,sin(b)*34.0))
	return L.filter(func(s): return s.ar!=i and s!=g.pilot).size()
func act(n):
	var f=F[n]
	var L=ships(n)
	if L.is_empty():
		f.st="No ships. "+("The yards are building." if f.want>0 else "Give it some, or tell the yards how many to keep it at.")
		return
	var me=might(L)
	var all=maxf(1.0,full(L))
	if g.T<float(f.get("hold",0.0)):
		# they've been sent at a guardian, and nothing else matters until that's over
		f.st="Fighting a guardian."
		return
	if f.o=="none":
		f.st="Standing by in %s."%Data.AREAS[where(n)].name
		return
	if f.o=="home" or f.mend: return mend(n,L,me,all)
	if f.o=="guard": return guard(n,L,me,all)
	if f.o=="hunt": return hunt(n,L,me,all)
	if f.o=="take" and not foe_at(f.at):
		return settle(n,f.at,L)
	if f.o=="take" and f.til<=0.0:
		# told to by hand. they still mend first, and still go together
		f.til=g.T+900.0
		f.post=gather(n)
		f.erase("form")
		if me<all*.8 and hurt_yard(n)>=0 and not L.any(func(s): return s.ar==f.at):
			f.mend=true
			return mend(n,L,me,all)
	if f.tk and f.at>=0 and not foe_at(f.at): return settle(n,f.at,L)
	if f.at<0 or not foe_at(f.at):
		f.at=-1
		if me<all*.72:
			f.mend=true
			return mend(n,L,me,all)
		var p=pick(n,me)
		if p[0]<0 and p[1]>=0:
			# not alone, then. anybody else with the same orders and nothing to do?
			var team=F.keys().filter(func(m): return F[m].o==f.o and F[m].k==f.k and F[m].r==f.r and F[m].at<0 and not F[m].mend and ships(m).size()>0)
			if team.size()>1:
				p=pick(n,team.reduce(func(x,m): return x+might(ships(m)),0.0))
				if p[0]>=0:
					f.at=p[0]
					var post_=gather(n)
					for m in team:
						F[m].at=p[0]
						F[m].tk=true
						F[m].til=g.T+900.0
						F[m].post=post_
					g.notify("%s are going for %s together."%[" and ".join(team.map(func(m): return F[m].nm)),Data.AREAS[p[0]].name],"f2c46d")
					return
		if p[0]<0:
			if p[1]<0:
				if aims(f).is_empty() and not left(f): return done(n)
				f.st="Waiting for a way through to the next one."
			else: f.st="Not strong enough yet. The weakest is %s, held with %s. This fleet has %s. Add ships, give another fleet the same orders, or make it bolder."%[Data.AREAS[p[1]].name,g.hud.nice(int(odds(p[1]))),g.hud.nice(int(me))]
			rally(n,L)
			return
		f.at=p[0]
		f.tk=true
		f.til=g.T+900.0
		# mustered first, so they don't arrive one at a time
		f.post=gather(n)
	assault(n,f.at,L,me,all)
func left(f):
	var A=Data.REG[f.r].areas if f.o=="region" else Data.GAL[f.k].areas if f.k>=0 else []
	return A.any(func(i): return g.fn.wild(i) and not g.safe(i))
func done(n):
	var f=F[n]
	g.notify("%s have finished: %s. They're standing by."%[f.nm,"%s's ground is yours"%g.wr.lord(f.r) if f.o=="region" else "nobody is left to fight in %s"%Data.GAL[f.k].name],"f2c46d")
	g.play("victory")
	f.o="none"
	f.at=-1
	f.tk=false
func gather(n):
	# the last place of yours on the way
	var r=g.wd.route(where(n),F[n].at)
	if r==null: return where(n)
	var a=where(n)
	for i in r:
		if g.areas[i].won: a=i
	return a
func rally(n,L):
	var f=F[n]
	if not g.areas[f.post].won: f.post=0
	go(L,f.post)
func assault(n,i,L,me,all):
	var f=F[n]
	var nm=Data.AREAS[i].name
	var there=L.filter(func(s): return s.ar==i)
	# everybody together at the last friendly place, then in
	if there.is_empty() and f.post!=i and f.post>=0 and g.areas[f.post].won:
		var near_=L.filter(func(s): return s.ar==f.post or s==g.pilot)
		# by what they're worth, not by how many: the one that's late may be the one that matters. after five minutes most of them will do
		var here_=full(near_)/all
		if g.T<f.til and (here_<.6 or here_<.88 and g.T<f.til-600.0):
			go(L,f.post)
			f.st="Gathering in %s to go for %s: %d of %d there."%[Data.AREAS[f.post].name,nm,near_.size(),L.size()]
			return
		if form_up(f,i,near_): return
		# and one more look at it, now it's certain who's here
		if me<all*.9 and might(near_)<odds(i,near_)*1.1 and hurt_yard(n)>=0 and g.T>float(f.get("look",0.0)):
			f.look=g.T+240.0
			f.mend=true
			return mend(n,L,me,all)
	if there.size()>0 and (losing(f,i,me,all) or me<all*.38 and me<g.fn.garrison(i)*.9):
		# it's going badly
		f.mend=true
		f.at=-1
		f.tk=false
		g.notify("%s have had to pull back from %s."%[f.nm,nm],"ff9a7a")
		for s in there: if s.order=="attack": s.order="idle"; s.tgt=null
		return mend(n,L,me,all)
	var out=go(L,i)
	f.st="On the way to %s."%nm if there.is_empty() else "Fighting in %s. %s of them left, %s of us."%[nm,g.hud.nice(int(g.fn.garrison(i))),g.hud.nice(int(me))]
	press(i,there,out==0)
func losing(f,i,me,all):
	# which side runs out first, going by the last quarter of a minute. there's no sense in finding out
	var v=g.fn.garrison(i)
	if not f.has("tab") or f.tab.i!=i or g.T-float(f.tab.t)>60.0: f.tab={i=i,t=g.T,me=me,v=v}
	if me<all*{careful=.95,steady=.88,bold=.7}.get(f.how,.88) and me<v*edge(i)*{careful=.75,steady=.6,bold=.45}.get(f.how,.6): return true      # never in it
	if g.T-float(f.tab.t)<14.0: return false
	var a=float(f.tab.me)-me
	var b=float(f.tab.v)-v
	f.tab={i=i,t=g.T,me=me,v=v}
	if a<=me*.04 or me>all*{careful=.85,steady=.72,bold=.5}.get(f.how,.72): return false
	return b<=0.0 or me/a<v/b*{careful=1.1,steady=.9,bold=.65}.get(f.how,.9)
func form_up(f,i,L):
	# everybody close to the gate before anybody goes through it, or the first ones there fight alone
	if not f.has("form") or f.form.to!=i: f.form={to=i,t=g.T+80.0}
	if g.T>f.form.t: return false
	var r_=g.wd.route(f.post,i)
	if r_==null or r_.is_empty(): return false
	var S_=[]
	for x in L:
		var s=g.wd.real(x)
		if s!=null and s!=g.pilot and s.order!="repair": S_.append(s)
	var q=g.wd.portal(f.post,r_[0])
	if q==null or S_.size()<2: return false
	var at=q.pos-q.pos.normalized()*30.0
	var here=0
	var w=0.0
	var ww=0.0
	for k in S_.size():
		var s=S_[k]
		var to=at+g.formation(k,S_.size(),s)
		ww+=s.maxhp+s.maxsh
		if s.position.distance_to(to)<16.0:
			here+=1
			w+=s.maxhp+s.maxsh
		elif s.order!="move" or s.goal==null or s.goal.distance_to(to)>6.0 or not s.way.is_empty():
			s.way=[]
			s.tgt=null
			s.order="move"
			s.goal=to
			s.home=to
	if w>=ww*.9: return false
	f.st="Forming up at the gate to %s: %d of %d."%[Data.AREAS[i].name,here,S_.size()]
	return true
func press(i,there,all_in=false):
	# nobody stands about: each goes for whoever is nearest
	if there.is_empty() or not g.wd.W.has(i): return
	var foe=(g.ships if i==g.cur else g.wd.W[i].ships).filter(func(s): return is_instance_valid(s) and s.hp>0 and s.side in [1,2] and (s.has_meta("gar") or s.has_meta("host") or s.has_meta("fr")))
	if foe.is_empty(): return
	for s in there:
		if s is Mem or s.order=="repair" and s.hp<s.maxhp*.8: continue      # she's in dock for a reason. she can still shoot from there
		if s is Mem or s==g.pilot or s.order in ["repair","move"] and s.goal!=null and s.position.distance_to(s.goal)>30.0 and not (all_in and s.order=="move"): continue
		if s.tgt!=null and g.valid(s.tgt): continue
		var b=null
		var bd=1e12
		for q in foe:
			var d=s.position.distance_squared_to(q.position)
			if d<bd:
				bd=d
				b=q
		s.tgt=b
		s.order="attack"
		s.goal=null
func settle(n,i,L):
	# it's empty. hold it until somebody lives there
	var f=F[n]
	go(L,i)
	var nm=Data.AREAS[i].name
	if not f.tk or g.areas[i].won or g.wd.hub(i)!=null or (f.til>0.0 and g.T>f.til):
		if f.tk: f.won+=1
		f.tk=false
		f.til=0.0
		if f.o=="take":
			f.o="none"
			f.post=i if g.areas[i].won else 0
			g.notify("%s have taken %s."%[f.nm,nm],"8fd07a")
		else:
			f.at=-1
			if g.areas[i].won: f.post=i
		return
	if f.get("em",-1)!=i:
		f.em=i
		f.til=g.T+420.0
	if f.set and g.wd.found_why(i)=="" and g.can(g.wd.found_cost(i)): g.wd.found(i)
	f.st="Holding %s until %s."%[nm,"the settlers arrive" if g.wd.fleet().any(func(s): return s.duty.get("k","")=="colony" and int(s.duty.to)==i) else "you can afford to settle it. It takes more "+lacks(i) if f.set else "you settle it"]
func lacks(i):
	var c=g.wd.found_cost(i)
	var L=c.keys().filter(func(k): return g.res.get(k,0.0)<c[k]).map(func(k): return Data.RNAME[k].to_lower())
	return " and ".join([", ".join(L.slice(0,-1)),L[-1]]) if L.size()>1 else str(L[0]) if L.size()==1 else "time"
func mend(n,L,me,all):
	var f=F[n]
	var y=hurt_yard(n)
	if y<0:
		f.mend=false
		f.st="Nowhere to mend."
		return
	var out=go(L,y)
	var there=L.filter(func(s): return s.ar==y and s!=g.pilot)
	if g.wd.W.has(y):
		var o=g.cur
		g.wd.enter(y)
		if g.pe.holds(y)>0:
			# in a friend's dock
			for s in there: if not s is Mem: s.hp=minf(s.maxhp,s.hp+s.maxhp*.012*2.0)
		else: for s in there: if not s is Mem and s.hp<s.maxhp*.97 and s.order!="repair" and s.way.is_empty(): g.send_repair(s,true)
		g.wd.enter(o)
	var hp=L.reduce(func(x,s): return x+s.hp,0.0)/maxf(1.0,L.reduce(func(x,s): return x+s.maxhp,0.0))
	f.st="Mending in %s: %d%%."%[Data.AREAS[y].name,int(hp*100)] if out<L.size() else "Going back to %s to mend."%Data.AREAS[y].name
	if hp>.93 and out==0:
		f.mend=false
		if f.o=="home": f.o="none"; f.post=y
		if f.o=="take": f.til=0.0      # and forms up again from here
func hunt(n,L,me,all):
	# one of the hosts of the Recall: get to where it's bound before it does, and break it
	var f=F[n]
	var h=g.hs.host(f.h)
	if h==null:
		f.o="none"
		f.at=-1
		f.post=where(n)
		f.st="Standing by."
		return
	if me<all*.3:
		f.mend=true
		return mend(n,L,me,all)
	f.at=int(h.to)
	if g.plo.V.has(h) and g.plo.sat(h) and not L.any(func(s): return s.ar==f.at):
		# it isn't going anywhere, so there's time to go together
		if f.til<=0.0:
			f.til=g.T+300.0
			f.post=where(n)
			f.erase("form")
		if g.T<f.til:
			var near_=L.filter(func(s): return s.ar==f.post or s==g.pilot)
			if full(near_)<all*.85:
				go(L,f.post)
				f.st="Gathering in %s to go for %s: %d of %d there."%[Data.AREAS[f.post].name,h.nm,near_.size(),L.size()]
				return
			if form_up(f,f.at,near_): return
	var out=go(L,f.at)
	press(f.at,L.filter(func(s): return s.ar==f.at),out==0)
	if g.plo.V.has(h) and not h.here and g.plo.sat(h):
		f.st="On the way to %s."%Data.AREAS[f.at].name if out>0 else "In %s, with %s."%[Data.AREAS[f.at].name,h.nm]
		return
	f.st="Fighting %s in %s. %s of them left, %s of us."%[h.nm,Data.AREAS[f.at].name,g.hud.nice(int(h.v)),g.hud.nice(int(me))] if h.here else "%s in %s for %s, due in %s."%["Waiting" if out==0 else "On the way to wait",Data.AREAS[f.at].name,h.nm,g.hud.mmss(h.t)]
func guard(n,L,me,all):
	# they keep to your side of the line, and go wherever there's trouble in the galaxy they've been given
	var f=F[n]
	var to=-1
	if g.fn.on!=null and Data.gal_of(int(g.fn.on.i))==f.k and float(g.fn.on.v)<me*1.5: to=int(g.fn.on.i)      # not one that would simply roll over them
	if to<0 and g.pe.met(f.k) and g.pe.P[f.k].sg!=null: to=int(g.pe.P[f.k].sg.i)
	if to<0: for h in g.hs.all(): if h.k==f.k and to<0: to=int(h.to)
	if to<0:
		for i in Data.GAL[f.k].areas: if i<g.areas.size() and g.areas[i].won and int(g.areas[i].get("foe",0))>0 and (to<0 or i==f.at): to=i
	if to>=0 and me>all*.35:
		f.at=to
		var out=go(L,to)
		press(to,L.filter(func(s): return s.ar==to))
		f.st="%s %s."%["Defending" if out<L.size() else "On the way to defend",Data.AREAS[to].name]
		return
	f.at=-1
	if me<all*.8:
		f.mend=true
		return mend(n,L,me,all)
	if not g.areas[f.post].won or Data.gal_of(f.post)!=f.k:
		var A=Data.GAL[f.k].areas.filter(func(i): return i<g.areas.size() and g.areas[i].won)
		if A.is_empty():
			f.st="None of %s is yours to guard."%Data.GAL[f.k].name
			return
		f.post=A[0]
	go(L,f.post)
	f.st="On guard over %s, waiting in %s."%[Data.GAL[f.k].name,Data.AREAS[f.post].name]
# ---- losses made good
func coming(n):
	var c=0
	for b in g.wd.bubbles(): for q in b.queue: if int(q.get("fl",0))==n: c+=1
	return c
func stuck(n):
	# why the yards aren't making good what a fleet has lost, if they aren't
	var f=F[n]
	if f.want<=0 or ships(n).size()+coming(n)>=f.want: return ""
	if g.hulls()>=g.hull_max(): return "You have as many warships as you can crew. More ground, more crews or a Bastion make room for more."
	if not g.wd.bubbles().any(func(c): return c.kind=="shipyard" and c.hp>0 and not c.dead): return "There's no Shipyard to build them."
	if g.cap_used()+Data.SHIP.corvette.cap>g.cap_max(): return "There are no berths left. Citadels, ground and studies give more."
	if not ["flagship","cruiser","frigate","corvette"].any(func(k): return g.why_ship(k)=="" and g.can(Data.SHIP[k].cost)): return "The yards are waiting for materials."
	return ""
func build():
	# one ship at a time, the biggest there's room and metal for
	for n in F:
		var f=F[n]
		if f.want<=0: continue
		if ships(n).size()+coming(n)>=f.want: continue
		if g.hulls()>=g.hull_max(): return
		for k in ["flagship","cruiser","frigate","corvette"]:
			var d=Data.SHIP[k]
			if (d.has("tech") and not g.tech.has(d.tech)) or g.why_ship(k)!="" or g.cap_used()+d.cap>g.cap_max() or not g.can(d.cost) or g.res.cr<d.cost.cr*1.5: continue
			var Y=g.wd.bubbles().filter(func(c): return c.kind=="shipyard" and c.hp>0 and not c.dead and c.queue.size()<2)
			if Y.is_empty(): return
			var at=where(n)
			Y.sort_custom(func(a,b): return a.queue.size()<b.queue.size() if a.queue.size()!=b.queue.size() else int(g.wd.area_of(a)==at)>int(g.wd.area_of(b)==at))
			var y=g.wd.real(Y[0]) if Y[0] is Mem else Y[0]
			if y==null: return
			g.pay(d.cost)
			y.queue.append({c=k,t=float(d.time),fl=n})
			return
# ---- for the maps: where each is, and where it's bound
func marks():
	var o=[]
	for n in F:
		var L=ships(n)
		if L.is_empty(): continue
		o.append({n=n,a=where(n),to=F[n].at if F[n].at>=0 else -1,col=Color(COL[n]),c=L.size()})
	return o
