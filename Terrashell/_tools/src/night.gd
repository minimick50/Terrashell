class_name Night
extends RefCounted
# the Long Night, after the Throne. its red lamps were keeping something out. places at the edges go dark, and the dark spreads along the lanes a tide at a time.
# a lantern in each galaxy stops it there. they're built in four stages from home, two lanterns at a time, out of what every galaxy makes. each one that's lit makes the night go for the next,
# and once all five are lit it has a middle, and it can be gone to
const STAGES=4
const SHARE=[.10,.13,.17,.22]      # how much of an expedition each stage costs
const SPARE=[1250.0,1700.0,2300.0,3000.0]      # or what can be spared in this many seconds, if that's less
const QUICK=[480.0,660.0,900.0,1200.0]      # the soonest a stage can be up, however full the stores are
const CREWS=2
const TIDE=[.42,.36,.31]      # how hard it comes at the least, against the fleet you have: one tide, two at once, three
const PAINT="1d1533"
const TRIM="7d5cff"
const NAMES=["The First Dark","The Hush","The Long Shadow","The Unlit","The Dark Between","The Cold Side of the Window","The Quiet","The Rest of It"]
const OPEN_=["Nobody asked why the Throne's lamps were red. Something has been leaning on the far side of that door for four hundred years, and there's nobody minding the light any more.",
	"Three places at the edge have gone dark. They aren't burning, and nobody has called for help. They're just dark."]
const HOW_="It spreads along the lanes, a tide at a time. It can't come into a galaxy that has a great lantern lit. Raise one in all five, two at a time, and hold what you can until then. Everything is under Empire."
const LIT=["You can see it from every bubble at home. Somebody has already hung washing in the light.",
	"The lantern is lit, and four people have confessed to being afraid of the dark all along.",
	"The lantern is lit. Things that had been standing at the edge of the light have thought better of it.",
	"The lantern is lit. The moths have come. Nobody knew there were moths out here.",
	"The lantern is lit, right where the Throne's shadow used to fall. The chair looks smaller."]
var g
var on=false
var done=false
var wait=-1.0        # until it begins
var D={}             # the places it holds
var L={}             # lanterns: galaxy -> {n stages up, at, all, need, on}
var tide=0.0         # until the next one
var tides=0
var heart=-1
var owed=0           # answers still to come, for lanterns that have been lit
var hw=-1.0
var t=0.0
var vt=0.0
var nd={}
var was_=""
func reset():
	on=false
	done=false
	wait=-1.0
	D={}
	L={}
	tide=0.0
	tides=0
	heart=-1
	owed=0
	hw=-1.0
	for i in nd: if is_instance_valid(nd[i]): nd[i].queue_free()
	nd={}
	was_=""
func dump(): return {on=on,done=done,w=wait,d=D.duplicate(),l=L.duplicate(true),t=tide,n=tides,h=heart,hw=hw,ow=owed}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	on=bool(d.on)
	done=bool(d.done)
	wait=float(d.w)
	for i in d.d: D[str(i)]=1
	for k in d.l:
		var q=d.l[k]
		q.n=int(q.n)
		q.at=int(q.at)
		L[str(k)]=q
	tide=float(d.t)
	tides=int(d.n)
	heart=int(d.h)
	hw=float(d.hw)
	owed=int(d.get("ow",0))
func gals(): return range(5).filter(func(k): return g.gal_known(k))
func lit(k): return L.has(str(k)) and int(L[str(k)].n)>=STAGES
func lit_n(): return gals().filter(func(k): return lit(k)).size()
func holds(i): return D.has(str(i))
func dark(k): return D.keys().map(func(i): return int(i)).filter(func(i): return Data.gal_of(i)==k)
func gifts(): return {out=.10,cap=20} if done else {}
func shade(k):
	# how much of a galaxy's light is left, for the galaxies view
	if not on: return 1.0
	return 1.0-.7*minf(1.0,2.5*dark(k).size()/maxf(1.0,Data.GAL[k].areas.size()))
# ---- how it goes
func tick(dt):
	if not Data.war or done or not g.won or g.eco.ending=="": return
	t+=dt
	while t>=1.0 and not done:
		t-=1.0
		second()
func second():
	if not on:
		if g.gals_reached()<5: return
		if wait<0.0: wait=720.0*lerpf(1.0,g.pace,.5)
		wait-=1.0
		if wait<=0.0: start()
		return
	for i in D.keys(): if g.areas[int(i)].won: D.erase(i)
	for k in L: if int(L[k].n)<STAGES: load_up(int(k))
	vt-=1.0
	if vt<=0.0:
		vt=1.0
		for i in D: if g.wd.W.has(int(i)): veil(int(i))
		see()
	if heart>=0:
		if g.areas[heart].won: morning()
		return
	if lit_n()>=gals().size():
		if hw<0.0: hw=150.0
		hw-=1.0
		if hw<=0.0: middle()
		return
	if owed>0: answer()
	tide-=1.0
	if tide<=0.0: come()
func rim(k):
	var L_=g.hs.targets(k).filter(func(i): return i!=g.view)
	if L_.is_empty(): return -1
	L_.sort_custom(func(a,b): return int(Data.AREAS[a].get("dep",1))>int(Data.AREAS[b].get("dep",1)))
	return L_[randi()%mini(4,L_.size())]
func weight(i):
	# how hard it comes, for a place like this one
	return g.fn.force(i)/maxf(.2,g.wr.mult(i))*minf(.62,.26+.018*tides)*(1.0+.006*D.size())
func hard(i,lo,hi=.6):
	# never a walk, and never more than can be beaten with what you have left
	var S=g.hud.strength(g.wd.fleet())
	var w=weight(i)
	return clampf(w,S*lo,maxf(S*hi,w*.3))
func start():
	on=true
	g.hud.big("The Long Night")
	g.notify(OPEN_[0],"b79dff")
	var n=0
	for k in [4,3,2,1,0,4,3,2,1,0]:
		if n>=3 or not k in gals(): continue
		var i=rim(k)
		if i<0: continue
		put_out(i,weight(i)*.7)
		n+=1
	g.notify(OPEN_[1],"b79dff")
	g.notify(HOW_,"f2c46d")
	g.play("alert")
	tide=600.0*lerpf(1.0,g.pace,.5)
	g.save()
func put_out(i,v):
	# a place goes dark, and something sits down in it
	D[str(i)]=1
	g.fn.fall(i)
	var o=g.cur
	g.wd.enter(i)
	g.fn.dig_in(i,v)
	veil(i)
	g.wd.store()
	g.wd.enter(o)
func veil(i):
	for s in (g.ships if i==g.cur else g.wd.W[i].ships): if is_instance_valid(s) and s.side in [1,2] and s.has_meta("gar") and s.get_meta("paint","")!=PAINT: unlit(s)
func unlit(s):
	s.set_meta("trim",TRIM)
	s.repaint(PAINT)
	if not s.title.begins_with("The "): s.title="Unlit "+Data.SHIP[s.cls].name.to_lower()
func come():
	# a tide: one galaxy at first, two before long, and three by the end. never one with a lantern
	tides+=1
	tide=maxf(330.0,540.0-12.0*tides)*lerpf(1.0,g.pace,.5)
	var G=gals().filter(func(k): return not lit(k))
	G.shuffle()
	var all_=0
	var got=0
	for k in gals():
		all_+=Data.GAL[k].areas.size()
		got+=dark(k).size()
	# past a third of everything it's in no hurry
	if got>all_*.33: tide*=1.8
	var n=0
	for k in G:
		if n>=(1 if tides<4 else 2 if tides<10 else 3): break
		var T=g.hs.targets(k)
		# it keeps clear of a lantern, even one that isn't lit yet, while there's anywhere else to go
		var site=int(L[str(k)].at) if L.has(str(k)) else -1
		if T.size()>1: T=T.filter(func(i): return i!=site)
		if T.is_empty(): continue
		var S=dark(k)
		var from=-1
		var to=-1
		if S.size()>0:
			from=S.pick_random()
			var N=T.filter(func(i): return Data.lanes(i).any(func(o): return o in S))
			if N.size()>0:
				to=N.pick_random()
				from=S.filter(func(i): return i in Data.lanes(to))[0]
			else:
				T.sort_custom(func(a,b): return Data.off_of(a).distance_to(Data.off_of(from))<Data.off_of(b).distance_to(Data.off_of(from)))
				to=T[0]
		elif randf()<.55: to=rim(k)
		if to<0 or to==site and T.size()>0 and not site in T: continue
		# a people who like you keep their own windows lit, and it comes in thinner past them
		var pals=Data.lanes(to).map(func(o): return g.pe.holds(o)).filter(func(p): return p>0 and g.pe.met(p) and g.pe.friend(p))
		if pals.size()>0: g.quiet("%s have lit every window they have. It's thinner on that side."%Peoples.WHO[pals[0]].n,"8fd07a")
		g.hs.H.append({id=1000+tides*10+n,nm=NAMES[(tides*3+n)%NAMES.size()],v=hard(to,TIDE[mini(G.size(),1 if tides<4 else 2 if tides<10 else 3)-1]+.04*lit_n())*(1.0 if pals.is_empty() else .65),k=k,at=from,to=to,t=360.0,here=false,took=0,ng=true})
		n+=1
	if n>0:
		var h=g.hs.H[-1]
		g.notify("The night is moving: %s for %s%s. They'll be there in six minutes."%[h.nm,Data.AREAS[int(h.to)].name,"" if n==1 else ", and %s more"%["one","two","three"][n-2]],"b79dff")
		g.play("alert")
func took(h,i): put_out(i,minf(float(h.v)*.85,weight(i)*1.3))      # however hard it came, winning the place back is no harder than winning it was
func turned(h,i):
	var pay=int(snappedf(900.0*Data.PAY[Data.GAL[h.k].t]*Data.COST[Data.GAL[h.k].t]**.5,100))
	g.res.cr+=pay
	g.notify("%s came to %s and found the lamps on. %d credits, and some very quiet wreckage."%[h.nm,Data.AREAS[i].name,pay],"8fd07a")
	for k in g.pe.P: g.pe.warm(k,1.5)
# ---- the lanterns
func bill(k,n):
	var o={}
	var C=Industry.CROSSW[3]
	for q in C: if q!="nat": o[q]=g.cw.fair(q,C[q]*SHARE[n]*g.pace,SPARE[n],.5)
	for j in gals():
		var nv=Data.NATIVE.get(Data.GAL[j].theme,"")
		if nv!="": o[nv]=g.cw.fair(nv,C.nat*SHARE[n]*g.pace*(.6 if j==k else .1),SPARE[n],.5)
	for x in o.keys(): if o[x]<=0: o.erase(x)
	return o
func why(k):
	if not on: return "There's no need of one"
	if not g.gal_known(k): return "Nobody has been there"
	if not Data.GAL[k].areas.any(func(i): return g.areas[i].won): return "You need a place of your own there first"
	if raising().size()>=CREWS: return "The lamplighters can only raise two at a time"
	return ""
func raising(): return L.keys().filter(func(k): return int(L[k].n)<STAGES)
func stand(k):
	# where it goes: where the Lamp Road comes out, if it's yours, and otherwise the first place that is
	var h=g.cw.head(k)
	if g.areas[h].won: return h
	for i in Data.GAL[k].areas: if g.areas[i].won: return int(i)
	return h
func begin(k):
	if L.has(str(k)) or why(k)!="": return
	L[str(k)]={n=0,at=stand(k),all={},need={},on=true}
	L[str(k)].all=bill(k,0)
	L[str(k)].need=L[str(k)].all.duplicate()
	g.notify("They've started on the lantern for %s. It'll stand over %s."%[Data.GAL[k].name,Data.AREAS[int(L[str(k)].at)].name],"f2c46d")
	g.play("good")
	was_=""
func ready(k):
	var q=L[str(k)]
	var s=0.0
	for x in q.all: s+=1.0-float(q.need.get(x,0.0))/maxf(1.0,q.all[x])
	return s/maxf(1.0,q.all.size())
func load_up(k):
	var q=L[str(k)]
	if not q.on or not g.areas[int(q.at)].won: return
	var quick=QUICK[int(q.n)]*lerpf(1.0,g.pace,.5)
	for x in q.need.keys():
		var n=g.cw.take(x,q.all[x],float(q.need[x]),1.0,.5,quick*2.5,quick)
		if n<=0.0: continue
		g.res[x]=maxf(0.0,g.res[x]-n)
		q.need[x]-=n
		if q.need[x]<=.01: q.need.erase(x)
	if q.need.is_empty(): raise(k)
func raise(k):
	var q=L[str(k)]
	q.n=int(q.n)+1
	was_=""
	if q.n<STAGES:
		q.all=bill(k,q.n)
		q.need=q.all.duplicate()
		g.notify("The lantern in %s is %s."%[Data.GAL[k].name,["","standing, with nothing in it","glazed. It took eleven people to carry each pane","filled. It only wants lighting"][q.n]],"f2c46d")
		g.play("good")
		return
	q.all={}
	g.hud.big("%s has its lantern"%Data.GAL[k].name)
	g.notify(LIT[k],"f2c46d")
	g.play("victory")
	for h in g.hs.H.duplicate(): if h.get("ng",false) and h.k==k and not h.here: g.hs.H.erase(h)
	for i in dark(k): thin(i,.5)
	if g.cosmos!=null: g.cosmos.lamps()
	owed+=1
	if lit_n()>=gals().size(): g.notify("That's all of them. Everything that was spread along the edges is going back the way it came, and from here you can see where that is.","b79dff")
	g.save()
func answer():
	# what was leaning on a galaxy that's lit now goes for the next lantern, as soon as there's one that's standing
	if g.hs.H.any(func(h): return h.nm=="The Answer"): return
	var K=raising().filter(func(k): return int(L[k].n)>0 and g.areas[int(L[k].at)].won and not g.hs.H.any(func(h): return int(h.to)==int(L[k].at)))
	if K.is_empty(): return
	owed-=1
	K.sort_custom(func(a,b): return int(L[a].n)+ready(int(a))>int(L[b].n)+ready(int(b)))
	var k=int(K[0])
	var to=int(L[K[0]].at)
	var S=dark(k)
	g.hs.H.append({id=1000+tides*10+8,nm="The Answer",v=hard(to,.55,.75),k=k,at=S.pick_random() if S.size()>0 else -1,to=to,t=480.0,here=false,took=0,ng=true})
	tide=maxf(tide,540.0*lerpf(1.0,g.pace,.5))
	g.notify("The night has seen it. Everything that was leaning on that galaxy is going for the next lantern, over %s. It'll be there in eight minutes. Be there first."%Data.AREAS[to].name,"ff7a5c")
	g.play("alert")
func thin(i,f):
	# the light reaches a dark place, and some of what's in it can't stay
	var o=g.cur
	g.wd.enter(i)
	var G=g.ships.filter(func(s): return g.valid(s) and s.has_meta("gar") and s.side in [1,2])
	for j in G.size():
		if int((j+1)*(1.0-f)+.001)<=int(j*(1.0-f)+.001): continue      # spread through them, great and small alike
		g.gone(G[j])
		g.ships.erase(G[j])
		G[j].queue_free()
	g.wd.store()
	g.wd.enter(o)
	g.fn.garrison(i)
func broke(i):
	# somewhere has fallen. a lantern that isn't lit yet loses the stage they were on, and keeps the rest
	for k in L:
		var q=L[k]
		if int(q.at)!=i or int(q.n)>=STAGES: continue
		q.all=bill(int(k),q.n)
		q.need=q.all.duplicate()
		was_=""
		g.notify("The lantern in %s was standing over %s. Win it back, and they can carry on."%[Data.GAL[int(k)].name,Data.AREAS[i].name],"ff7a5c")
# ---- the end of it
func middle():
	var T=[]
	var G=gals()
	G.reverse()
	for k in G:
		# in the furthest galaxy there is, as deep as it goes
		if T.size()>0: break
		T=g.hs.targets(k).filter(func(i): return i!=int(L[str(k)].at) and i!=0)
		T.append_array(dark(k))
	if T.is_empty(): return morning()
	T.sort_custom(func(a,b): return int(Data.AREAS[a].get("dep",1))>int(Data.AREAS[b].get("dep",1)))
	heart=int(T[0])
	# a little more than what you have left, within reason: worth getting everybody together for, and not an hour's wait
	var F=g.fn.force(heart)/maxf(.2,g.wr.mult(heart))
	var v=clampf(g.hud.strength(g.wd.fleet())*1.15,F*.12,F*.75)
	if g.areas[heart].won: put_out(heart,v)
	else:
		thin(heart,0.0)
		put_out(heart,v)
	var o=g.cur
	g.wd.enter(heart)
	var big=null
	for s in g.ships: if g.valid(s) and s.has_meta("gar") and (big==null or s.maxhp>big.maxhp): big=s
	if big!=null: big.title="The Middle of the Night"
	g.wd.store()
	g.wd.enter(o)
	g.hud.big("The middle of the night")
	g.notify("It's all in one place now: %s. Everything that went out along the lanes has come back and sat down there. Send everybody."%Data.AREAS[heart].name,"b79dff")
	g.play("alert")
func morning():
	done=true
	on=false
	for h in g.hs.H.duplicate(): if h.get("ng",false): g.hs.H.erase(h)
	for i in D.keys(): if not g.areas[int(i)].won: thin(int(i),0.0)
	D={}
	g.fn.retaken()
	g.hud.big("Morning")
	g.notify("It isn't gone. It's just the ordinary dark again, the kind you put a lamp in. Every lantern in five galaxies is still lit, and nobody wants to be the one to turn them off.","f2c46d")
	g.notify("Every city works 10% harder, for good, and there are twenty more berths.","f2c46d")
	g.play("victory")
	for k in g.pe.P: g.pe.warm(k,20.0)
	g.gr.changed()
	if g.cosmos!=null: g.cosmos.lamps()
	g.save()
	g.hud.epilogue()
# ---- what's said about it
func line():
	if heart>=0: return "It's all in %s. Strength %s."%[Data.AREAS[heart].name,g.hud.nice(int(g.fn.garrison(heart)))]
	var a="%d places are dark."%D.size() if D.size()!=1 else "One place is dark."
	a+=" %d of %d lanterns lit."%[lit_n(),gals().size()]
	return a+(" The next tide goes out in %s."%g.hud.mmss(tide) if lit_n()<gals().size() else " It's drawing back.")
func word():
	if not on: return []
	if heart>=0: return ["Go to the middle of the night","%s Send every fleet there is."%line(),"place_"+str(heart),""]
	for k in gals(): if not L.has(str(k)) and why(k)=="": return ["Raise a lantern in %s"%Data.GAL[k].name,"The night can't come into a galaxy with a great lantern lit in it.","night_"+str(k),""]
	return []
# ---- what you see
func see():
	var now_=str([L.keys().map(func(k): return [k,L[k].n,g.wd.W.has(int(L[k].at)),g.areas[int(L[k].at)].won])])
	if now_==was_ and not nd.values().any(func(n): return not is_instance_valid(n)): return
	was_=now_
	for i in nd: if is_instance_valid(nd[i]): nd[i].queue_free()
	nd={}
	for k in L:
		var i=int(L[k].at)
		var n_=int(L[k].n)
		if n_==0 or not g.wd.W.has(i): continue
		var net=g.net if i==g.cur else g.wd.W[i].net
		if not is_instance_valid(net): continue
		var n=Node3D.new()
		net.add_child(n)
		n.position=Vector3(0,165.0 if i==0 else 128.0,0)
		nd[i]=n
		n.add_child(g.cw.piece("p_lantern_0",74.0,1.7 if n_>=STAGES else .03))
		if n_<STAGES:
			var s=g.cw.piece("scaffold_1",92.0,.8)
			n.add_child(s)
			continue
		var m=ShaderMaterial.new()
		m.shader=load("res://shaders/sprite.gdshader")
		m.set_shader_parameter("col",Vector3(1.0,.66,.30)*.42)
		m.set_shader_parameter("core",.012)
		m.set_shader_parameter("rays",.35)
		var q=QuadMesh.new()
		q.size=Vector2(2,2)
		var gl=MeshInstance3D.new()
		gl.mesh=q
		gl.material_override=m
		gl.scale=Vector3.ONE*120.0
		gl.position=Vector3(0,-4,0)
		n.add_child(gl)
