class_name Causeway
extends RefCounted
# the Lamp Road: a road of lit rings between the galaxies, built a pier at a time out of what both ends make.
# it has one end in each galaxy, wherever you choose to put it. each pier lifts everybody's work a little, and a whole span is a way through: ships step from one end to the other.
# lose the place at either end and the road is broken there until you have it back
const PIERS=6
const SHARE=[.10,.13,.17,.22,.28,.35]      # how much of an expedition each pier costs
const START=["Nobody has drawn this road before. The first ring goes up on Monday, says a man with a pencil behind each ear.",
	"The surveyors have come back with a map, a cold, and a list of everything it's going to take.",
	"They've stopped asking whether it can be built. They're asking who's bringing lunch.",
	"The last road. Somebody has painted the word \"home\" on the first ring, with an arrow pointing back."]
const HALF=["Three rings are lit. From the middle you can see both ends, and people have started stopping there to look.",
	"Three rings. The haulers have given them names, and none of them can be printed.",
	"Three rings. A tea stall has opened on the third. Nobody gave it permission, and nobody is going to close it.",
	"Three rings. The crews working on the far side say they can hear singing from the near one."]
const WHOLE=["The road is lit from end to end. A letter used to take a season. It takes an afternoon.",
	"The road is lit. The first thing across was a cat, and the second was somebody looking for it.",
	"The road is lit. Two families who hadn't met for four generations are having an argument about soup.",
	"The road is lit, all the way back to where you started. Somebody walked it end to end, and says it's further than it looks."]
var g
var K={}              # galaxy -> the place where the road comes out. always home in the first
var P={}              # span, by the nearer galaxy -> {n piers up, all, need, on}
var nd={}             # what's standing in each place: place -> node
var t=0.0
var was_=""
func reset():
	P={}
	K={}
	for i in nd: if is_instance_valid(nd[i]): nd[i].queue_free()
	nd={}
	was_=""
func dump(): return {p=P.duplicate(true),k=K.duplicate()}
func undump(d):
	reset()
	if not d is Dictionary or not d.has("p"): return
	for k in d.k: K[str(k)]=int(d.k[k])
	for k in d.p:
		var q=d.p[k]
		q.n=int(q.n)
		P[str(k)]=q
func head(k): return int(K.get(str(k),Data.GAL[k].areas[0])) if k>0 else int(Data.GAL[0].areas[0])
func deepest(k):
	# the place of yours that's furthest from where you come into the galaxy
	var h=int(Data.GAL[k].areas[0])
	var D={h:0}
	var q=[h]
	var o=h
	while q.size()>0:
		var c=q.pop_front()
		if g.areas[c].won and (D[c]>D[o] or not g.areas[o].won): o=c
		for x in Gates.beside(c):
			if D.has(x) or Data.gal_of(x)!=k: continue
			D[x]=D[c]+1
			q.append(x)
	return o
func why_move(i):
	var k=Data.gal_of(i)
	if k==0 or not K.has(str(k)): return "There's no road here"
	if head(k)==i: return "It comes out here already"
	if not g.areas[i].won: return "It has to be yours first"
	return ""
func move(i):
	if why_move(i)!="": return
	var k=Data.gal_of(i)
	K[str(k)]=i
	for j in [k-1,k]: if piers(j)>0: down(j)
	g.notify("The Lamp Road comes out at %s now. The nearest ring on each side has to go up again."%Data.AREAS[i].name,"f2c46d")
	g.play("good")
	g.gr.changed()
	draw_again()
func down(k):
	var q=P[str(k)]
	q.n=int(q.n)-1
	q.all=bill(k,q.n)
	q.need=q.all.duplicate()
func piers(k): return int(P[str(k)].n) if P.has(str(k)) else 0
func held(k): return g.areas[head(k)].won and g.areas[head(k+1)].won
func open_(k): return piers(k)>=PIERS and held(k)
func spans(): return range(4).filter(func(k): return piers(k)>=PIERS).size()
func can(k): return Data.big and k<4 and g.gal_known(k+1)
func why(k):
	if not can(k): return "Nobody has been that far yet"
	if not g.areas[head(k+1)].won and not g.areas[deepest(k+1)].won: return "You need a place of your own there first"
	if not g.areas[head(k)].won: return "%s has to be yours first"%Data.AREAS[head(k)].name
	return ""
func gifts():
	var n=0
	for k in 4: n+=piers(k) if held(k) else 0
	return {} if n==0 else {out=.006*n,cap=4*range(4).filter(func(k): return open_(k)).size()}
# ---- what a pier takes: some of what an expedition across did, and what each galaxy alone has
func bill(k,n):
	var o={}
	var C=(Industry.CROSSW if Data.war else Industry.CROSS)[k]
	var m=SHARE[n]*(12.0 if k==0 else 1.0)*g.pace
	for q in C:
		if q=="nat": continue
		o[q]=fair(q,C[q]*m,840.0*SHARE[n]/.2,.34)
	for j in [k,k+1]:
		var nv=Data.NATIVE.get(Data.GAL[j].theme,"")
		if nv!="": o[nv]=fair(nv,[300,4000,12000,26000][k]*m*2.0,840.0*SHARE[n]/.2,.34)
	for x in o.keys(): if o[x]<=0: o.erase(x)
	return o
func fair(x,n,secs,part):
	# what's asked for is what the job needs, or what can be spared in about that many seconds if that's less: nobody waits all day for one thing they're short of
	var had=maxf(0.0,g.rate.get(x,0.0))*part*secs+maxf(0.0,float(g.res.get(x,0.0)))*.25/maxi(1,crews()+(0 if g.nt.on else 1))
	# nobody is asked for what they neither have nor make
	if had<4.0: return 0
	return maxi(4,int(clampf(had,n*.05,n)))
func begin(k):
	if P.has(str(k)) or why(k)!="": return
	for j in [k,k+1]: if j>0 and not K.has(str(j)): K[str(j)]=deepest(j)
	P[str(k)]={n=0,all=bill(k,0),need={},on=true}
	P[str(k)].need=P[str(k)].all.duplicate()
	g.hud.big("The Lamp Road")
	g.notify(START[k],"f2c46d")
	g.play("good")
func ready(k):
	var q=P[str(k)]
	var s=0.0
	for x in q.all: s+=1.0-float(q.need.get(x,0.0))/maxf(1.0,q.all[x])
	return s/maxf(1.0,q.all.size())
func busy(k): return P.has(str(k)) and piers(k)<PIERS
func load_up(k,dt):
	var q=P[str(k)]
	if not q.on or not held(k): return
	for x in q.need.keys():
		var n=take(x,q.all[x],float(q.need[x]),dt)
		if n<=0.0: continue
		g.res[x]=maxf(0.0,g.res[x]-n)
		q.need[x]-=n
		if q.need[x]<=.01: q.need.erase(x)
	if q.need.is_empty(): raise(k)
func waiting(): return g.nt.on and g.nt.L.values().any(func(q): return int(q.n)<Night.STAGES and q.on)      # everybody is on the lanterns
func crews():
	# how many things are being built this way at once
	var n=0
	if waiting(): n=0
	else: for k in P: if busy(int(k)) and P[k].on and held(int(k)): n+=1
	for k in g.nt.L: if int(g.nt.L[k].n)<Night.STAGES and g.nt.L[k].on: n+=1
	return n
func take(x,of,left,dt,part=.34,slow=3000.0,quick=300.0):
	# up to a third of what's coming in, shared between everything being built, and a little of whatever has piled up. never the last of anything
	var have=float(g.res.get(x,0.0))-least(x)
	var r=maxf(0.0,g.rate.get(x,0.0))*part/maxi(1,crews())+maxf(0.0,have)*.003
	if float(g.res.get(x,0.0))<=1.0 and g.rate.get(x,0.0)<=.01: return minf(left,of/(slow*1.5)*dt)      # it has run out for good. they make do without
	# what is used up as fast as it is made shows as nothing coming in. they still get a trickle, so nothing takes for ever
	return clampf(clampf(r,of/slow,of/quick)*dt,0.0,minf(left,maxf(0.0,float(g.res.get(x,0.0)))*.5))
func least(x): return maxf(minf(g.ind.room.get(x,400.0)*.02,800.0),g.ind.shelf(x))      # what always stays on the shelf
func raise(k):
	var q=P[str(k)]
	q.n=int(q.n)+1
	if q.n<PIERS:
		q.all=bill(k,q.n)
		q.need=q.all.duplicate()
	else: q.all={}
	g.gr.changed()
	if q.n>=PIERS:
		g.hud.big("The road to %s is whole"%Data.GAL[k+1].name)
		g.notify(WHOLE[k],"f2c46d")
		g.notify("Ships can go straight from %s to %s now. Four more berths."%[Data.AREAS[head(k)].name,Data.AREAS[head(k+1)].name],"f2c46d")
		g.play("victory")
		for p in g.pe.P: g.pe.warm(p,3.0)
	else:
		g.notify(HALF[k] if q.n==3 else "Another ring is lit on the road to %s. %d of %d."%[Data.GAL[k+1].name,q.n,PIERS],"f2c46d")
		g.play("good")
	draw_again()
func broke(i):
	# a place at one end has fallen. the ring nearest to it goes with it
	for k in 4:
		if piers(k)==0 or i!=head(k) and i!=head(k+1): continue
		down(k)
		g.notify("The road to %s is broken. One ring is down, and nothing crosses until %s is yours again."%[Data.GAL[k+1].name,Data.AREAS[i].name],"ff7a5c")
	g.gr.changed()
	draw_again()
# ---- finding the way
func stamp(): return range(4).map(func(k): return open_(k)) if P.size()>0 else []
func link(a,b):
	for k in 4: if piers(k)>=PIERS and (a==head(k) and b==head(k+1) or b==head(k) and a==head(k+1)): return held(k)
	return false
func beside(i):
	var o=[]
	if P.is_empty(): return o
	for k in 4:
		if not open_(k): continue
		if i==head(k): o.append(head(k+1))
		if i==head(k+1): o.append(head(k))
	return o
func spot(i):
	# the end of the road, high up and well away from the gates
	var l=(g.portals if i==g.cur else g.wd.W[i].portals if g.wd.W.has(i) else []).map(func(q): return atan2(q.pos.z,q.pos.x))
	if i==0: for w in Econ.WORKS: l.append(atan2(w.at[2],w.at[0]))
	var best=0.0
	var ba=0.0
	for j in 16:
		var a=j*TAU/16
		var d=9e9
		for q in l: d=minf(d,absf(angle_difference(a,q)))
		if d>best:
			best=d
			ba=a
	return Vector3(cos(ba)*190.0,104.0,sin(ba)*190.0)
# ---- what you see
func draw_again():
	was_=""
	if g.cosmos!=null: g.cosmos.lamps()
func see():
	# the clockwork at the end of the road, and the rings leading away from it, in every place that has one and is awake
	var now_=str([P.keys().map(func(k): return [k,piers(int(k))]),g.wd.W.keys().filter(func(i): return is_end(i)),range(5).map(func(k): return g.areas[head(k)].won if head(k)<g.areas.size() else false)])
	var lost_=nd.keys().any(func(i): return not is_instance_valid(nd[i]))
	if now_==was_ and not lost_: return
	was_=now_
	for i in nd: if is_instance_valid(nd[i]): nd[i].queue_free()
	nd={}
	for i in g.wd.W:
		if not is_end(i): continue
		var net=g.net if i==g.cur else g.wd.W[i].net
		if not is_instance_valid(net): continue
		var n=Node3D.new()
		net.add_child(n)
		nd[i]=n
		var at=spot(i)
		var out_=Vector3(at.x,0,at.z).normalized()
		n.position=at
		var c=piece("v_clock_0",34.0,.7)
		n.add_child(c)
		c.quaternion=Basis.looking_at(out_,Vector3.UP).get_rotation_quaternion()
		var side_=out_.cross(Vector3.UP)
		var ways=[]
		for k in 4: if piers(k)>0 and (i==head(k) or i==head(k+1)): ways.append(k)
		for w in ways.size():
			# one road goes one way, the next the other, where two meet
			var lean=(out_+side_*(0.0 if ways.size()==1 else -.75 if w==0 else .75)).normalized()
			for j in piers(ways[w]):
				var r=piece("p_ring2_0",25.0)
				n.add_child(r)
				r.position=lean*(58.0+j*52.0)+Vector3.UP*(pow(j+1.0,1.7)*3.4)
				var on_=lean*52.0+Vector3.UP*(pow(j+2.0,1.7)-pow(j+1.0,1.7))*3.4
				r.quaternion=Basis.looking_at(on_.normalized(),Vector3.UP).get_rotation_quaternion()
func is_end(i):
	for k in 4: if piers(k)>0 and (i==head(k) or i==head(k+1)): return true
	return false
func piece(m,size_,gl=1.0):
	var k=MeshInstance3D.new()
	k.mesh=City.mesh(m)
	var mt=City.city_mat()
	mt.set_shader_parameter("tscale",.12)
	mt.set_shader_parameter("glow",gl)
	mt.set_shader_parameter("gain",1.15)
	City.skin(k,mt)
	if City.std(k.mesh): k.set_instance_shader_parameter("glow",gl)
	k.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.scale=Vector3.ONE*size_/maxf(.5,k.mesh.get_aabb().size.y)
	return k
func tick(dt):
	if not Data.big: return
	if not waiting(): for k in P: if busy(int(k)): load_up(int(k),dt)
	t-=dt
	if t>0.0: return
	t=1.0
	if P.size()>0: see()
func word():
	# for the Next card
	for k in 4: if can(k) and not P.has(str(k)) and why(k)=="": return ["Build a road to %s"%Data.GAL[k+1].name,"Six lit rings, made a little at a time out of what you have at home. When it's whole, ships step straight across.","road",""]
	return []
