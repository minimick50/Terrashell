class_name Guide
extends RefCounted
# the first twenty minutes, one step at a time, and after that: the one thing most worth doing next
var g
var step=0          # tutorial step; past the end means it's finished
var off=false       # the player turned the tutorial off
# text, what "Show me" opens, and when it counts as done
const STEPS=[
	["Build a Mining World","Everything is built from ore. Open Build and choose Mining World.","build"],
	["Build a Foundry","A Foundry turns ore into metal, which almost everything costs.","build"],
	["Feed your people","Build an Agri World and an Ice World, for food and water.","build"],
	["Put a building in Emberhold","Click Emberhold, then choose a Workshop under Buildings. Every city has room for three.","city"],
	["Look inside it","On Emberhold's panel, choose Look inside on the Workshop. Esc brings you out.","city"],
	["Choose a research project","Open Research and pick a project. The laboratories save up for it.","research"],
	["Look at your star system","Scroll out, or press System on the ladder at the top. Click a planet to see what it could be for.","system"],
	["Explore a signal","Signals are marked in the dark round your bubbles. Send the Wayfarer: select her, then right click a signal.","missions"],
	["Build a Shipyard and a warship","Raiders will come. A Shipyard builds warships, under Fleet.","build"],
	["Beat a gate guardian","Something old holds each gate. Open Empire to see what it is and how strong your fleet needs to be.","paths"],
	["Settle the place behind it","Once a gate is open, open Empire, pick the place behind it and send a colony ship.","paths"]]
var fell=[]         # when cities went dark lately, and what the fleet came to at the time
func reset(): step=0; off=false; fell=[]; rest={}; up_=""; up_was=""; up_t=0.0
func dump(): return {s=step,o=off,f=fell}
func undump(d): step=int(d.get("s",99)); off=d.get("o",false); fell=d.get("f",[])
func fallen():
	fell.append({t=g.T,s=warships()})
	if fell.size()>8: fell.pop_front()
func warships(): return int(g.hud.strength(g.all_ships().filter(func(s): return not s.cls in Data.CIV and s.drone==null and s.cls!="scout")))
func done(i)->bool:
	var m=g.mine(); var h=g.seat()
	match i:
		0: return m.any(func(c): return c.kind=="mining")
		1: return m.any(func(c): return c.kind=="foundry")
		2: return m.any(func(c): return c.kind=="farm") and m.any(func(c): return c.kind=="ice")
		3: return g.wd.bubbles().any(func(c): return c.blds.size()>0)
		4: return g.stats_.get("room_seen",0)>0
		5: return g.rp_target!="" or g.tech.size()>0
		6: return g.stats_.get("saw_system",0)>0
		7: return g.stats_.found>=1
		8: return g.hulls()>=1
		9: return g.gt.beaten()>=1
		10: return g.areas.filter(func(a): return a.won).size()>=2
	return true
func tick(dt):
	if g.cd>9500: g.stats_.saw_system=1
	if step>=STEPS.size() or off: patience(dt)
	if step>=STEPS.size(): return
	while step<STEPS.size() and done(step):
		step+=1; g.play("good")
		if step>=STEPS.size(): g.notify("That's the start done. From here the Next card says what's most worth doing.","f2c46d")
func show_me(what):
	match what:
		"build","research","missions","paths","fleet","market": g.hud.show_panel(what)
		"books": g.hud.ktab="books"; g.hud.show_panel("market")
		"city": var h=g.seat(); if h: g.select(h); g.focus(h)
		"system": g.hud.show_panel(""); g.follow=null; g.cd_g=Cosmos.VIEW[2]; g.cinematic=2.5
# ---- after the tutorial: what most wants doing now. [title, why, show]
func next():
	if step<STEPS.size() and not off:
		# a lesson waits if the lights have gone out somewhere, or there's nothing to drink
		var u=[]
		if step>=3:
			u=dark_word()
			if u.is_empty(): u=short_word()
		if u.size()>0: return [u[0],u[1],u[2],"Before step %d"%(step+1)]
		# a lesson that wants another bubble, when there's nowhere left to put one
		if step in [0,1,2,8] and full() and not (step==8 and g.mine().any(func(c): return c.kind=="shipyard")):
			var what={0:"a Mining World",1:"a Foundry",2:"an Agri World and an Ice World",8:"a Shipyard"}[step]
			return ["Build a second Home City","%s holds %d bubbles and has no room for more. Build another Home City, then %s beside it."%[g.seat().title,g.slots(g.seat()),what]+lacks(g.build_cost("home")),"build","Before step %d"%(step+1)]
		var w=guardian() if step==9 else settle() if step==10 else ""
		return [STEPS[step][0],w if w!="" else STEPS[step][1]+still(),STEPS[step][2],"Step %d of %d"%[step+1,STEPS.size()]]
	var later=[]
	for k in order():
		var w=call(k)
		if w.is_empty(): continue
		if k in ALWAYS or g.T>=float(rest.get(k,0.0)):
			up_=k
			return w
		if later.is_empty() or float(rest[k])<float(rest[later[0]]): later=[k,w]      # everything's been put aside: whichever has waited longest
	if later.size()>0:
		up_=later[0]
		return later[1]
	up_="w_grow"
	return w_grow()
# what there might be to say, the most pressing first. [title, why, where Show me goes, step]
const ALWAYS=["w_fight","dark_word","w_defend","w_host"]      # these don't wait for anybody
const SLOW=["w_story","w_night","w_settle","w_take","w_gate","w_cross"]      # these take a while to do, so they're given longer
const NEAR=["w_fight","dark_word","w_defend","w_host","w_night","w_story","short_word","guard_word","w_glass","w_study","w_put","w_home","w_house","w_cross","w_line","w_work","w_way","w_planet","w_job",
	"w_role","w_settle","w_steward","w_fleets","w_take","w_more","w_gate","w_goal","w_great","w_route","w_cut","w_road","w_skill"]
# once there's a war on, what can be won comes before tips about building
const FAR=["w_fight","dark_word","w_defend","w_host","w_night","w_story","short_word","guard_word","w_glass","w_study","w_role","w_settle","w_take","w_gate_sure","w_steward","w_fleets","w_more",
	"w_cross","w_work","w_house","w_line","w_put","w_home","w_way","w_planet","w_job","w_gate","w_goal","w_great","w_route","w_cut","w_road","w_skill"]
func order(): return FAR if g.gals_reached()>1 or g.eco.won_n()>=5 else NEAR
# an idea nobody takes up steps aside after a while and lets the next one have a turn
var rest={}         # idea -> when it may be said again
var up_=""          # what the card says now
var up_was=""
var up_t=0.0
func patience(dt):
	if up_!=up_was:
		up_was=up_
		up_t=0.0
	up_t+=dt
	if up_ in ALWAYS or up_=="" or up_t<(900.0 if up_ in SLOW else 300.0): return
	rest[up_]=g.T+(300.0 if up_ in SLOW else 900.0)
	up_t=0.0
func not_now():
	# sent away by hand: twenty minutes of peace
	rest[up_]=g.T+1200.0
	up_t=0.0
func can_wait(): return (step>=STEPS.size() or off) and not up_ in ALWAYS and up_!="w_grow"
func w_fight():
	if g.gt.f==null or not g.valid(g.gt.f.s): return []
	var b=g.gt.f
	var h=g.gt.hint(b)
	return ["Fight %s"%Gates.INFO[b.kind][0],h if h!="" else Gates.INFO[b.kind][3],"",""]
func w_defend():
	if g.fn.on==null: return []
	var i=int(g.fn.on.i)
	return ["Defend %s"%Data.AREAS[i].name,"%s want it back. %s. Send your warships from Empire."%[g.fn.who(i),g.fn.line(i)],"place_"+str(i),""]
func w_host(): return host_word()
func w_night(): return g.nt.word()
func w_story(): return g.plo.word()
func w_glass(): return g.ind.glass_word()
func w_cross(): return g.ind.word()
func w_house(): return g.asm.word()
func w_line(): return g.fr.word()
func w_road(): return g.cw.word()
func w_study():
	if g.rp_target!="" or not Data.TECH.keys().any(func(k): return not g.tech.has(k) and g.why_locked(k)==""): return []
	return ["Pick a research project","The laboratories have nothing to save up for.","research",""]
func w_put():
	for c in g.mine():
		if c.kind!="home" and g.sd.has(Data.gal_of(g.cur)): continue      # the steward sees to the rest
		if c.blds.size()<Builds.SLOTS and Builds.T.keys().any(func(id): return g.bl.why(c,id)=="" and g.can(g.bl.cost(c,id)) and (c.kind=="home" or g.res.cr>g.bl.cost(c,id).get("cr",0)*2.2)):
			return ["Put a building in %s"%c.title,"It has room for %d more, and you can afford one."%(Builds.SLOTS-c.blds.size()),"city_"+str(c.id),""]
	return []
func w_home():
	if not full() or not g.can(g.build_cost("home")): return []
	return ["Build another Home City","The ones you have hold all the bubbles they've room for. Another gives you nine more places.","build",""]
func w_gate_sure(): return gate_word(true)
func w_gate(): return gate_word(false)
func w_goal():
	var k=Data.gal_of(g.view)
	for q in g.gal_goals(k): if q.n<q.of and not g.goal_done(k,q.id): return [q.t,"%d of %d. Pays: %s."%[mini(q.n,q.of),q.of,q.r],"galaxy",""]
	return []
func w_great():
	for k in 5: if g.rl.gp_why(k)=="" and g.can(g.rl.gp_cost(k)): return ["Build %s"%Realm.GPROJ[Data.GAL[k].theme][0],"Stage %d of 5 is ready to go up."%(int(g.rl.gp.get(k,0))+1),"galaxy_"+str(k),""]
	return []
func w_route():
	for k in 5:
		if g.route_why(k)!="" or not g.can(g.route_cost(k)): continue
		var r=g.route_pay(k)
		return ["Open a trade route from %s"%Data.GAL[k].name,"It would send home %s, %.1f a second."%[Data.RNAME[r[0]].to_lower(),r[1]],"galaxy_"+str(k),""]
	return []
func flush(c,k=2.5):
	# money to spare, and not only just enough
	return g.res.cr>=c.get("cr",0)*k
func w_work():
	# the five great works, in turn
	for w in Econ.WORKS:
		var st=g.eco.works.get(w.id,{st=0,left=0.0})
		if g.eco.won_n()<w.need or int(st.st)>=4 or float(st.left)>0.0: continue
		var c=g.eco.stage_cost(w)
		if not flush(c): return []
		return ["Build %s"%w.name.replace("The ","the "),"%s Once it stands: %s, for good. Stage %d of 4 costs %s credits.%s"%[w.desc,w.gain.left(1).to_lower()+w.gain.substr(1),int(st.st)+1,g.hud.nice(c.cr),lacks(c)],"works",""]
	return []
func w_way():
	# the Wayfarer grows with you: a Terrashell in every place she has for one, and then a bigger hull
	var L=g.all_ships().filter(func(s): return s.cls=="scout" and s.side==0)
	if L.is_empty() or L[0] is Mem: return []
	var h=L[0]
	var show="ship_"+str(h.get_instance_id())
	if g.hg.domes(h).has(""):
		var c=g.hg.dome_cost(h)
		if not flush(c) or not Data.WDOME.keys().any(func(k): return g.hg.dome_why(h,k) in ["","Bring her in to a Shipyard or a Home City."]): return []
		return ["Grow a Terrashell aboard the Wayfarer","She has a place for one, and each kind does something of its own for her. Bring her in to a Shipyard or a Home City and open her page.%s"%lacks(c),show,""]
	if h.stage>=2 or not g.hg.way_why(h) in ["","Bring her in to a Shipyard or a Home City."]: return []
	var c=g.hg.way_cost(h)
	if not flush(c,1.6): return []
	return ["Rebuild the Wayfarer","She's outgrown her hull. A bigger one carries more guns, and two more Terrashells. Bring her in to a Shipyard or a Home City and open her page.%s"%lacks(c),show,""]
func w_planet():
	# the first planet in each galaxy counts for most, so the ones with fewest come first
	var K=range(5).filter(func(k): return g.gal_known(k))
	K.sort_custom(func(a,b): return g.rl.owned_in(a)<g.rl.owned_in(b))
	for k in K:
		for s in g.rl.sites:
			if s.k!=k or g.rl.why(s)!="" or not flush(g.rl.cost(s)): continue
			var c=g.rl.cost(s)
			return ["Claim %s"%s.name,"A planet in %s, with room for three jobs. A claim ship costs %s credits.%s"%[Data.GAL[k].name,g.hud.nice(c.cr),lacks(c)],"planet_%d"%g.rl.sites.find(s),""]
	return []
func w_job():
	for s in g.rl.sites:
		if s.o!=0 or g.rl.built(s).size()>=Realm.SLOTS: continue
		for id in g.rl.options(s):
			if g.rl.fac_why(s,id)!="" or not flush(g.rl.fac_cost(s,id)): continue
			return ["Give %s a job"%s.name,"It's yours, and it has room for %d more. Every job there works for the whole empire."%(Realm.SLOTS-g.rl.built(s).size()),"planet_%d"%g.rl.sites.find(s),""]
	return []
func w_cut():
	for k in g.routes: if float(g.routes[k].cut)>0: return ["Clear the raid in %s"%Data.GAL[k].name,"Raiders have cut the trade route. Send the fleet, or wait %d seconds."%int(g.routes[k].cut),"galaxy_"+str(k),""]
	return []
func w_skill():
	if g.gr.waiting()<=0: return []
	return ["Choose what your people learned","Somebody has earned a new skill. Open People or a city to choose.","crew",""]
func w_grow(): return ["Grow","Upgrade your cities, claim a planet, or hire another crew under Fleet.","build",""]
func gate_word(sure):
	# the guardian on the way out of a finished galaxy: the one you're looking at first, and then any other. sure is only if your fleet would win
	# and before those, the ones inside a galaxy, on the way to a place you haven't seen
	if sure and off_to()>=0: return []
	for e in Gates.edges():
		var a=int(e[0]) if g.areas[int(e[0])].won else int(e[1])
		var b=int(e[1]) if a==int(e[0]) else int(e[0])
		if not g.areas[a].won or g.areas[b].won or Data.is_exit(a,b) or Data.lane(a,b) or b==13 or g.gt.open(a,b) or not g.exit_ready(a,b) or g.ind.barred(a,b): continue
		var v=g.gt.rec(a,b)
		if sure and warships()<v*1.15: continue
		return ["Beat %s"%Gates.INFO[Gates.kind(a,b)][0],"It keeps the way from %s to %s. Strength about %s, and you have %s. Open Empire and send the fleet."%[Data.AREAS[a].name,Data.AREAS[b].name,g.hud.nice(v),g.hud.nice(warships())],"place_"+str(b),""]
	var K=[Data.gal_of(g.view)]+range(5)
	for k in K:
		if Data.GAL[k].exit==null or g.gal_state(k)!=1: continue
		var e=Data.GAL[k].exit
		if g.ind.barred(e[0],e[1]): continue
		var v=g.gt.rec(e[0],e[1])
		if sure and warships()<v*1.15: continue
		return ["Beat %s"%Gates.INFO[Gates.kind(e[0],e[1])][0],"It keeps the way out of %s. Strength about %s."%[Data.GAL[k].name,g.hud.nice(v)],"paths",""]
	return []
func full():
	# every Home City here has all the bubbles round it that it can hold
	return g.cur==0 and not g.mine().any(func(c): return c.kind=="home" and not c.dead and g.slots(c)<g.slot_max(c))
func dark_word():
	for c in g.mine(): if c.dead and c.fix<=0 and (g.op.v.gov_fix>=10.0 or c.gw>g.op.v.gov_fix*60.0+20.0 or not g.can(g.relight_cost(c))): return ["Rebuild %s"%c.title,"It has gone dark. Open it and choose Rebuild."+lacks(g.relight_cost(c)),"city_"+str(c.id),""]
	return []
const FIX={food="an Agri World",water="an Ice World",energy="a Reactor World",ore="a Mining World",metal="a Foundry"}
func short_of(ahead=180.0):
	# what will run out within so many seconds, and what has: once it's gone the cities slow down and it stops falling, so that can't be told from the rate
	var L=[]
	for k in FIX:
		var have=g.res.get(k,0.0)
		var r=g.rate.get(k,0.0)
		if r<-.02 and have<-r*ahead or g.cur==0 and have<4.0 and g.mine().any(func(c): return c.eff<.8 and g.ind.uses(c).has(k)): L.append(k)
	return L
func short_word():
	var L=short_of()
	if L.is_empty(): return []
	var k=L[0]
	var nm=Data.RNAME[k].to_lower()
	var kind={food="farm",water="ice",energy="energy",ore="mining",metal="foundry"}[k]
	var t=("Out of %s" if g.res.get(k,0.0)<4.0 else "Running short of %s")%nm
	var room_=not full()
	var N=g.mine().filter(func(c): return c.kind==kind and not c.dead)
	var low=N.filter(func(c): return c.level<g.level_max())
	low.sort_custom(func(a,b): return a.level<b.level)
	var one=int(ceilf(g.eco.quote(k,true)*100.0))
	var buy=" The Market sells 100 for %d credits."%one if g.res.cr>one else ""
	if N.is_empty() or room_ and low.is_empty(): return [t,"Build %s."%FIX[k]+buy+lacks(g.build_cost(kind)),"build",""]
	if room_: return [t,"Build another %s, or raise the one you have."%Data.CITY[kind].name+buy+lacks(g.build_cost(kind)),"build",""]
	if low.size()>0: return [t,"There's no room for another bubble here, so raise %s to level %d, or build another Home City."%[low[0].title,low[0].level+1]+buy+lacks(g.up_cost(low[0])),"city_"+str(low[0].id),""]
	return [t,"There's no room for another bubble here."+buy,"market",""]
func guard_word():
	# cities that keep going dark want something standing in the way
	var L=fell.filter(func(q): return g.T-float(q.t)<1500.0)
	if L.size()<2: return []
	var have=warships()
	if have>int(L[-1].s)*1.4+250 and not (L.size()>=4 and g.ad.can_guard()): return []
	var say="%d of your cities have gone dark in the last %d minutes. "%[L.size(),maxi(5,int(ceilf((g.T-float(L[0].t))/60.0)))]
	if g.ad.can_guard(): return ["Leave a guard at home",say+"Raiders come when the fleet is away. Open Fleet and leave a few ships behind to see to them.","fleets",""]
	if not full() and not g.mine().any(func(c): return c.kind=="military"): return ["Build a Citadel",say+"A Citadel fires on raiders and makes room for more warships."+lacks(g.build_cost("military")),"build",""]
	var q=stronger()
	return [q[0],say+"Your fleet comes to %s. "%g.hud.nice(have)+q[1],q[2],""]
func stronger():
	# what would make the fleet stronger today. first whatever could be done now, and if there's nothing, what's closest and what it still needs
	var P=[]
	var can_=func(k): return g.can(k)
	# the ones you've lost keep their places aboard until they're rebuilt, for half of what they cost
	var gone=g.hg.lost.filter(func(q): return q.has("need") and q.t!="Wayfarer")
	if gone.size()>0:
		gone.sort_custom(func(a,b): return Data.SHIP[a.c].cap>Data.SHIP[b.c].cap)
		var q=gone[0]
		for z in gone: if g.can(g.hg.rebuild_cost(z)): q=z; break
		P.append(["Rebuild the ships you've lost","%d of them can be rebuilt for half of what they cost, with their crews and their parts. Until then nobody else can have their places. Open Fleet, Ships."%gone.size() if gone.size()>1 else "She can be rebuilt for half of what she cost, with her crew and her parts. Until then nobody else can have her place. Open Fleet, Ships.","ships",g.hg.rebuild_cost(q)])
	var room_=g.cap_max()-g.cap_used()
	var crews=g.hull_max()-g.hulls()
	var yard=g.wd.bubbles().any(func(c): return c.owner_id==0 and c.kind=="shipyard" and c.hp>0)
	if not yard: return ["Build a Shipyard","There's nowhere to build a warship."+lacks(g.build_cost("shipyard")),"build"]
	if room_>=1 and crews>=1:
		# the biggest there's a berth for and you can pay for, and if there's none of those, the smallest
		var b=""
		for k in ["flagship","cruiser","frigate","corvette"]: if g.why_ship(k)=="" and Data.SHIP[k].cap<=room_ and (b=="" and g.can(Data.SHIP[k].cost)): b=k
		P.append(["Build more warships","There's a berth and a crew waiting for %s."%Data.An(Data.SHIP[b if b!="" else "corvette"].name.to_lower()).to_lower(),"yard",Data.SHIP[b if b!="" else "corvette"].cost])
	# somebody ready for a bigger ship
	var S=g.all_ships().filter(func(x): return g.warship(x) and x.drone==null and Hangar.NEXT.has(x.cls))
	S.sort_custom(func(x,y): return x.kl>y.kl)
	for x in S:
		var to=Hangar.NEXT[x.cls].filter(func(n): return g.hg.grow_why(x,n)=="")
		if to.is_empty(): continue
		P.append(["Give %s a bigger hull"%g.hud.sname(x),"She's %s, and her crew are ready for %s. It costs no more crew, and she hits a good deal harder. Open Fleet, choose her, and look at the bottom."%[Data.An(Data.SHIP[x.cls].name.to_lower()).to_lower(),Data.An(Data.SHIP[to[0]].name.to_lower()).to_lower()],"ship_%d"%x.get_instance_id(),g.hg.grow_cost(x,to[0])])
		break
	if g.gals_reached()>1 and g.hg.refit_why()=="": P.append(["Refit the whole fleet","Another 2% on every warship's hull and guns, for good, and on every one you build from now on.","yard",g.hg.refit_cost()])
	if room_<1:
		var C=g.wd.bubbles().filter(func(c): return c.owner_id==0 and c.kind=="military" and not c.dead and c.level<g.level_max() and c.need.is_empty())
		C.sort_custom(func(a,b): return a.level<b.level)
		if g.mine().has(C[0] if C.size()>0 else null): P.append(["Make room for more warships","Every berth is taken. Raise %s to level %d."%[C[0].title,C[0].level+1],"city_"+str(C[0].id),g.up_cost(C[0])])
		elif not full(): P.append(["Build a Citadel","Every berth is taken. Each Citadel makes room for more.","build",g.build_cost("military")])
		elif g.cur==0: P.append(["Build another Home City","Every berth is taken. A Citadel would make some, but there's nowhere to put it until you have another Home City.","build",g.build_cost("home")])
	if crews<1 or room_<1: P.append(["Hire another crew","%s Every second crew you raise can man one more warship, and each brings a berth."%("Every crew you have is aboard something." if crews<1 else "Every berth is taken."),"yard",g.hire_cost()])
	# parts: a mark better than most of them carry
	if not g.hg.keep:
		var bh=g.hg.behind()
		if bh.size()>=3: P.append(["Have your ships fitted properly","%d parts in the fleet are older than the best you can make. Open Fleet, Ships, and have the yards see to it. They'll make what's needed and fit it, and carry on."%bh.size(),"ships",{}])
	for p in P: if can_.call(p[3]): return [p[0],p[1],p[2]]
	if P.is_empty(): return ["Build more warships","Take more places, and there'll be crews and berths for more.","fleet"]
	return [P[0][0],P[0][1]+lacks(P[0][3]),P[0][2]]
func still():
	# what a lesson about building something is still waiting for
	var k={0:"mining",1:"foundry",2:"farm",8:"shipyard"}.get(step,"")
	if k=="farm" and g.mine().any(func(c): return c.kind=="farm"): k="ice"
	if k=="shipyard" and g.mine().any(func(c): return c.kind==k):
		# the yard is up. what the first ship is waiting for
		if g.mine().any(func(c): return c.kind==k and not c.queue.is_empty()): return " Your first ship is on the slip."
		var why=g.why_ship("corvette")
		return " The yard is ready."+(" "+why if why!="" else " Open Fleet and order a Corvette.")+lacks(Data.SHIP.corvette.cost)
	if k=="" or g.mine().any(func(c): return c.kind==k): return ""
	return lacks(g.build_cost(k))
func lacks(c):
	# what can't be paid for yet, and where to get it
	var L=[]
	var buy=[]
	for q in c:
		if g.res.get(q,0.0)>=c[q]: continue
		L.append("%d %s"%[ceili(c[q]-g.res.get(q,0.0)),Data.RNAME[q].to_lower()])
		if q!="cr": buy.append(q)
	if L.is_empty(): return ""
	return " Still needed: %s.%s%s"%[", ".join(L),"" if buy.is_empty() else " The Market sells %s."%(Data.RNAME[buy[0]].to_lower() if buy.size()==1 else "both" if buy.size()==2 else "all of it")," A second Foundry can make it too." if buy.size()==1 and "glass" in buy else ""]
func settle():
	# the first place behind an open gate, and what still stands between you and it
	for i in [1,2,3]:
		if g.cur!=0 or g.areas[i].won or not g.gt.open(0,i): continue
		var nm=Data.AREAS[i].name
		var n=int(g.fn.garrison(i))
		if n>0: return "The way to %s is open, but %s hold it with %d. You have %d. Clear them out first: open Empire and send the fleet."%[nm,g.fn.who(i),n,int(g.hud.strength(g.fleet_for("all")))]
		return "The way to %s is open. Open Empire, choose it and send a colony ship."%nm+lacks(g.wd.found_cost(i))
	return ""
func guardian():
	# the weakest thing awake at a gate, how strong it is, and what the fleet comes to beside it
	var best=-1
	for i in [1,2,3]:
		if g.gt.open(0,i) or not g.exit_ready(0,i): continue
		if best<0 or g.gt.rec(0,i)<g.gt.rec(0,best): best=i
	if best<0 or g.cur!=0: return ""
	var need=int(g.gt.rec(0,best))
	var have=int(g.hud.strength(g.fleet_for("all")))
	var t="%s keeps the way to %s: strength about %d. You have %d."%[Gates.INFO[Gates.kind(0,best)][0],Data.AREAS[best].name,need,have]
	if have>=need: return t+" Open Empire and send the fleet."
	var w=stronger()
	return t+" "+("Order another warship under Fleet."+lacks(Data.SHIP.corvette.cost) if w[0]=="Build more warships" else w[1])
func host_word():
	# the Recall comes before anything else
	if not g.hs.on(): return []
	var L=g.hs.H.duplicate()
	L.sort_custom(func(a,b): return a.t<b.t)
	for h in L:
		if g.ad.F.values().any(func(f): return f.o=="hunt" and f.h==h.id): continue
		return ["Meet %s"%h.nm,"%s Send a fleet to wait for it."%g.hs.line(h),"hosts",""]
	return []
func front_word():
	# what the frontier wants, before anything else is thought of
	for k in ["w_role","w_settle","w_steward","w_fleets","w_take","w_more"]:
		var w=call(k)
		if w.size()>0: return w
	return []
func w_role():
	if Data.big: for i in g.wd.all(): if g.fn.open_role(i): return ["Decide what %s is for"%Data.AREAS[i].name,"It has grown big enough to be known for something.","place_"+str(i),""]
	return []
func wants_taking(i): return i!=0 and not g.areas[i].won and not (g.areas[i].get("fallen",false) and g.fn.garrison(i)<=0.0) and not (g.pe.holds(i)>0 and not g.pe.sieged(i))
func w_settle():
	if Data.big: for i in g.wd.all(): if wants_taking(i) and g.wd.found_why(i)=="" and g.can(g.wd.found_cost(i)): return ["Settle %s"%Data.AREAS[i].name,"%s Nobody is left to stop you."%Data.AREAS[i].rule,"place_"+str(i),""]
	return []
func w_steward():
	for k in 5: if g.sd.can(k) and not g.sd.S.has(k) and g.sd.held(k).size()>=6: return ["Give %s a steward"%Data.GAL[k].name,"Say what it should be known for, and its steward builds it up while you see to the war.","steward_%d"%k,""]
	return []
func w_fleets():
	if g.ad.F.is_empty() and Data.big and g.ad.loose().size()>=6: return ["Give your warships one order","Put them in a fleet, tell it whose ground to take, and it sees to the rest.","fleets",""]
	return []
func weakest():
	# the next garrison to beat, and what it comes to
	if not Data.big: return []
	var best=-1
	var bv=1e12
	for i in g.wd.all():
		if not wants_taking(i): continue
		var v=g.fn.garrison(i)
		if v>0.0 and v<bv:
			bv=v
			best=i
	if best<0: return []
	# past the first galaxy, one that others lean on is worth more than one that's merely weak
	if Data.war:
		for i in g.wd.all():
			if g.areas[i].won or not g.wr.use(i) in ["yard","works","keep"] or not g.fn.camped(i): continue
			var v=g.fn.garrison(i)
			if v<bv*1.35 and not g.wr.use(best) in ["yard","works","keep"]:
				best=i
				bv=v
	return [best,bv]
func off_to():
	# somewhere a fleet is already on its way to, and can win. whatever else there is to fight for waits until that's done, or they'd be turned round for ever
	for n in g.ad.F:
		var f=g.ad.F[n]
		if f.nm=="The Home Guard": continue
		if f.o=="hunt": return 0
		for i in g.ad.aims(f): if warships()>=g.ad.odds(i): return i
	return -1
func w_take():
	var q=weakest()
	if q.is_empty() or off_to()>=0: return []
	var mine_=warships()
	var i=int(q[0])
	if mine_<g.ad.odds(i)*1.2: return []
	return ["Take %s"%Data.AREAS[i].name,"%s hold it with %s. You have %s. %s%s"%[g.fn.who(i),g.hud.nice(q[1]),g.hud.nice(mine_),g.ad.verdict(i,mine_)," "+War.USE[g.wr.use(i)].w if g.wr.use(i)!="" else ""],"place_"+str(i),""]
func w_more():
	var q=weakest()
	if q.is_empty(): return []
	var mine_=warships()
	var i=int(q[0])
	var need=g.ad.odds(i)*1.2
	if mine_>=need: return []
	var w=stronger()
	return [w[0],"The weakest place on the front is %s, held with %s. You have %s, and about %s would do it%s. %s"%[Data.AREAS[i].name,g.hud.nice(q[1]),g.hud.nice(mine_),g.hud.nice(snappedf(need,50)),", because they hit hard" if g.ad.edge(i)>1.25 else "",w[1]],w[2],""]
func go(what):
	if what.begins_with("night_") or what.begins_with("plot_"):
		g.hud.gsel=int(what.get_slice("_",1))
		g.hud.show_panel("paths")
		return
	if what=="road":
		for k in 4:
			if g.cw.can(k) and not g.cw.P.has(str(k)):
				g.hud.gsel=k
				break
		g.hud.show_panel("paths")
		return
	if what=="works":
		g.hud.ctab="works"
		g.hud.show_panel("council")
		return
	if what.begins_with("planet_"):
		var s=g.rl.sites[int(what.substr(7))]
		if g.cosmos.gal_k!=s.k: for i in Data.GAL[s.k].areas: if g.areas[i].won and g.wd.has(i): g.wd.look(i); break
		g.sel_gal=-1
		g.hud.sel_x=""
		g.cinematic=2.5
		g.follow=null
		g.cd_g=g.view_d(2)
		g.sel_site=s
		g.hud.show_panel("site")
		return
	if what=="assembly":
		g.hud.ctab="assembly"
		g.hud.show_panel("council")
		return
	if what=="hosts":
		g.hud.gsel=int(g.hs.H[0].k) if g.hs.on() else 1
		g.hud.sel_area=int(g.hs.H[0].to) if g.hs.on() else g.view
		g.hud.show_panel("paths")
		return
	if what.begins_with("steward_"):
		g.hud.gsel=int(what.substr(8))
		g.hud.sel_area=int(Data.GAL[g.hud.gsel].areas[0])
		g.hud.show_panel("paths")
		return
	if what in ["yard","shop","ships"]:
		g.hud.ftab=what
		g.hud.hship=null
		g.hud.show_panel("fleet")
		return
	if what.begins_with("ship_"):
		for x in g.all_ships():
			if str(x.get_instance_id())!=what.substr(5): continue
			g.hud.ftab="ships"
			g.hud.hship=x
			g.hud.show_panel("fleet")
		return
	if what=="fleets":
		g.hud.ftab="fleets"
		g.hud.fsel=0
		g.hud.show_panel("fleet")
		return
	if what.begins_with("place_"):
		g.hud.sel_area=int(what.substr(6))
		g.hud.gsel=Data.gal_of(g.hud.sel_area)
		g.hud.show_panel("paths")
		return
	if what.begins_with("city_"): var c=g.wd.city(int(what.substr(5))); if c: g.select(c); g.focus(c)
	elif what.begins_with("galaxy_"): g.sel_gal=int(what.substr(7)); g.hud.sel_x="gal"; g.cd_g=g.view_d(3); g.hud.show_panel("site")
	elif what=="galaxy": g.sel_gal=Data.gal_of(g.view); g.hud.sel_x="gal"; g.cd_g=g.view_d(3); g.hud.show_panel("site")
	elif what=="crew": g.hud.show_panel("crew")
	elif what!="": show_me(what)
