class_name Econ
extends RefCounted
# the living economy: regional prices, market news, standing orders, contracts, policies and great works
const TAX=[["Light","Cities are happier, the treasury is not.",.90,6.0],["Fair","Nobody loves it, nobody riots.",1.0,0.0],["Heavy","The treasury fills while tempers shorten.",1.12,-9.0]]
const PLAN={
	none={name="No plan",desc="Every world works as it sees fit.",k={},mood=0.0},
	industry={name="Industry first",desc="Mining Worlds and Foundries +12%. Garden Worlds -10%, mood -4.",k={mining=1.12,foundry=1.12,garden=.90},mood=-4.0},
	war={name="War footing",desc="Shipyards and Citadels +14%, repairs +15%. Research and Garden Worlds -10%, mood -5.",k={shipyard=1.14,military=1.14,research=.90,garden=.90},mood=-5.0,repair=.15},
	science={name="Open academies",desc="Research Worlds +12%, everyone learns 10% faster. Shipyards and Foundries -8%.",k={research=1.12,shipyard=.92,foundry=.92},mood=0.0,xp=.10},
	plenty={name="Bread and water",desc="Agri and Ice Worlds +12%, mood +6. Home City income -10%.",k={farm=1.12,ice=1.12,home=.90},mood=6.0}}
const WORKS=[
	{id="halo",name="The Lantern Ring",need=2,mesh="halo_0",s=1.5,at=[150,46,-120],desc="A ring of light that keeps the whole network awake.",gain="Every world makes 10% more of everything",cost={cr=7000,metal=2000,energy=2000,ore=1800,glass=800}},
	{id="muster",name="The Muster Gate",need=3,mesh="portal_0",s=2.4,at=[-170,38,-60],desc="A gate wide enough for a whole navy to leave at once.",gain="+4 berths, and ships are built 20% quicker",cost={cr=20000,metal=6000,hull=2000,energy=4800,ore=4800,parts=900}},
	{id="spire",name="The Listening Spire",need=5,mesh="monolith_0",s=2.2,at=[60,60,-210],desc="It hears everything. Some of it answers.",gain="Research Worlds make 25% more, and sensors reach 25% further",cost={cr=52000,metal=9000,crystal=2400,water=6000,energy=8000,glass=3000,instr=400}},
	{id="forge",name="The Moon Forge",need=6,mesh="scaffold_1",s=.9,at=[-230,-50,140],desc="A foundry the size of a moon, built by people who live in jars.",gain="Foundries and Shipyards make 30% more metal, hull plates and circuits",cost={cr=150000,metal=17000,ore=22000,energy=17000,circuits=1800,parts=4000,engine=300}},
	{id="ark",name="The Glass Ark",need=8,mesh="isle_0",s=3.0,at=[210,20,170],desc="A world that can leave. It may never need to.",gain="Every world makes 15% more of everything, and mood +8",cost={cr=400000,metal=34000,food=15000,water=17000,crystal=7000,circuits=4000,glass=9000,cloth=5000,instr=1400}}]
const NEWS=[
	["circuits",1.9,"A circuit works has burned down. Circuits are dear everywhere."],["circuits",.6,"A salvage crew is dumping old circuits on the market."],
	["metal",1.7,"Three yards are bidding for the same steel. Metal is climbing."],["metal",.6,"A breaker's yard has gone bust. Metal is going cheap."],
	["food",1.9,"Blight in the Halcyon terraces. Food prices are up."],["food",.55,"A record harvest. Nobody can give food away."],
	["water",2.0,"An ice hauler was lost with all its cargo. Water is dear."],["energy",1.8,"A reactor is down for repairs. Energy is scarce."],
	["ore",1.9,"The Combine is building something large. They want ore, and they are paying."],["crystal",1.8,"Lens makers are buying every crystal they can find."],
	["hull",1.7,"War talk on the trade lanes. Hull plates are up."],["ammo",1.9,"Somebody is stockpiling ammunition."],["ammo",.55,"A ceasefire somewhere. Ammunition is cheap."]]
var g
var auto={}
var deals=[]
var news=[]
var hist={}
var tax=1
var plan="none"
var plan_cd=0.0
var works={}
var deal_t=40.0
var news_t=150.0
var told=[]      # the last few stories, so the same one isn't back before the others have had a turn
var hist_t=0.0
var done_n=0
var nodes={}
var lot=20
var sold=0.0
const ENDS={free=["You gave it back","Every world +6% and mood +6, for good"],keep=["You kept it","Credits +10% and four more berths, mood -4, for good"],listen=["You listened","Research +8%, for good"],peace=["One map","Every world +3%, trade with the Dominion, and no more waves"],rule=["You took the fleet","Raids come half as often, for good"],crew=["You handed it on","Two more berths and repairs 25% faster, for good"],lamps=["You lit them all","Every world +8%, for good"],vey=["She put them out herself","Mood +4, ships hit 6% harder and three more berths, for good"]}
var ending=""
var refs={out=0,hull=0,guns=0}
const REF={out=["Finer tolerances","Every world",1],hull=["Denser plate","Ship hulls",1],guns=["Hotter coils","Ship damage",1]}
func reset():
	ending=""; refs={out=0,hull=0,guns=0}; auto={}; deals=[]; news=[]; told=[]; tax=1; plan="none"; plan_cd=0.0; works={}; deal_t=40.0; news_t=150.0; done_n=0; sold=0.0; lot=20
	hist={}
	for k in Data.K: hist[k]=[]
	for w in nodes.values(): w.queue_free()
	nodes={}
func dump(): return {ending=ending,refs=refs,auto=auto,deals=deals,news=news,tax=tax,plan=plan,works=works,dt=deal_t,nt=news_t,n=done_n,hist=hist}
func undump(d):
	if d.is_empty(): return
	ending=d.get("ending","")
	for k in refs: refs[k]=int(d.get("refs",{}).get(k,0))
	auto=d.auto; deals=d.deals; news=d.news; tax=int(d.tax); plan=d.plan; works=d.works; deal_t=d.dt; news_t=d.nt; done_n=int(d.n); hist=d.hist
	for k in Data.K: if not hist.has(k): hist[k]=[]
	for k in works: works[k].st=int(works[k].st)
	show_works()
# ---- prices
func base(k):
	var a=g.A_(); var m=a.mul.get(k,1.0)*a.mul.get("all",1.0); var r=1.0/pow(m,.6)*(1.0+.16*sin(g.cur*2.3+Data.K.find(k)*1.9))
	for n in news: if n.k==k: r*=n.m
	return Data.PRICE[k]*r
var dp=[-1.0,1.0]
func depth():
	# asked for with every price there is, so the counting is only done once a moment
	if dp[0]!=g.T: dp=[g.T,1.0+g.total_bubbles()/26.0*Data.PAY[g.tier_()]]
	return dp[1]
func push(k,n): g.tr.push(k,n)
func quote(k,buying):
	var edge=min(.11,(.04 if g.factions[0].get("join",false) else 0.0)+g.cf("rusk",.01)+g.gr.v("trade")+g.fm0("trade")*.5); return g.price[k]*(1.12*(1.0-edge) if buying else .88*(1.0+edge))
func haul(): return .5*depth()*(1.0+.4*g.fr.lines(0))      # the neighbours' own traders, who call by. everything past that needs ships of yours
# ---- the tick
func tick(dt):
	for k in Data.K: g.price[k]=(g.tr.price(0,k)+g.tr.price(1,k))*.5      # a price is what the neighbours' stock makes it
	hist_t-=dt
	if hist_t<=0:
		hist_t=8.0
		for k in Data.K:
			hist[k].append(snappedf(g.price[k]/Data.PRICE[k],.01))
			if hist[k].size()>40: hist[k].pop_front()
	for n in news: n.t-=dt
	news=news.filter(func(n): return n.t>0)
	news_t-=dt
	if news_t<=0 and g.mine().size()>=4:
		news_t=randf_range(170,330); var n=NEWS.filter(func(x): return not x[2] in told).pick_random()
		if not news.any(func(x): return x.k==n[0]): told.append(n[2]); told=told.slice(-6); news.append({k=n[0],m=n[1],s=n[2],t=randf_range(150,260)}); for f in 2: g.tr.st[f][n[0]]*=1.0/n[1] if n[1]>1.0 else 1.0+.9*(1.0-n[1])*2.0
			; g.quiet("Market: "+n[2],"f2c46d")
	plan_cd=max(0.0,plan_cd-dt)
	run_auto(dt)
	run_deals(dt)
	for id in works:
		var w=works[id]
		if w.left>0:
			w.left-=dt
			if w.left<=0: w.left=0.0; w.st+=1; finished_stage(id)
var flow={}   # what standing orders move each second, so the top bar tells the truth
func run_auto(dt):
	var v=haul()*dt; sold=0.0; flow={}
	for k in Data.K:
		var a=auto.get(k,["",0]); var keep=float(a[1]); var fair=1.0
		if a[0]=="":
			# nobody has said anything about it: once the warehouse is full, whoever calls by takes what's over
			keep=g.ind.room.get(k,1e9)*.94
			if g.res[k]<=keep: continue
			a=["sell",keep]
			fair=.5
		if a[0]=="sell" and g.res[k]>keep:
			var n=min(v*(3.0 if k in ["ore","water","energy","food"] else 1.0),g.res[k]-keep); var p=quote(k,false)*n*fair; g.res[k]-=n; g.res.cr+=p; sold+=p/dt; flow[k]=-n/dt; push(k,-n)
		elif a[0]=="buy" and g.res[k]<keep:
			var n=min(min(v,keep-g.res[k]),g.tr.on_offer(k)); var p=quote(k,true)*n
			if g.res.cr>p+150.0: g.res[k]+=n; g.res.cr-=p; sold-=p/dt; flow[k]=n/dt; push(k,n)
	flow.cr=sold
func cycle(k):
	var lv=level(k); var a=auto.get(k,["",0])
	if a[0]=="": auto[k]=["sell",lv]
	elif a[0]=="sell": auto[k]=["buy",lv]
	else: auto.erase(k)
func level(k): return int(max(100.0,snappedf(g.res[k]*.5,50.0)))
func nudge(k,m): if auto.has(k): auto[k][1]=int(clampf(auto[k][1]*m,50,100000))
# ---- contracts
func worth(k): return g.res[k]*Data.PRICE.get(k,1.0)
func run_deals(dt):
	for d in deals: d.t-=dt
	var late=deals.filter(func(d): return d.t<=0); deals=deals.filter(func(d): return d.t>0)
	for d in late: if d.get("took",false): g.notify("%s gave up waiting for your %s."%[d.who,Data.RNAME[d.k].to_lower()],"ff9a7a"); g.factions[d.f].rel=max(0.0,g.factions[d.f].rel-6.0)
	deal_t-=dt
	if deal_t<=0:
		deal_t=randf_range(70,120)
		if deals.size()<4 and g.mine().size()>=3: offer()
func offer():
	var pool=Data.K.filter(func(k): return not deals.any(func(d): return d.k==k) and (g.local_rate.get(k,0.0)>.05 or g.res[k]>80)); if pool.is_empty(): return
	pool.sort_custom(func(a,b): return worth(a)>worth(b)); var k=pool[min(pool.size()-1,int(abs(randfn(0,2.2))))]
	var q=max(30.0,g.res[k]*randf_range(.2,.45)+max(.15,g.rate.get(k,0.0))*randf_range(60,200)); q=snappedf(q,10.0); var val=q*Data.PRICE[k]*randf_range(1.15,1.5)
	var f=randi()%g.factions.size(); var d={k=k,q=int(q),f=f,who=g.factions[f].name,t=randf_range(260,460),rel=4+randi()%5}
	var sc=Data.K.filter(func(x): return x!=k and x in ["metal","circuits","hull","crystal"]); sc.sort_custom(func(a,b): return worth(a)<worth(b))
	if randf()<.5: d.pk=sc[0]; d.pq=int(max(1.0,val*.92/Data.PRICE[sc[0]]))
	else: d.pk="cr"; d.pq=int(val)
	deals.append(d); g.quiet("%s wants %d %s. See Missions."%[d.who,d.q,Data.RNAME[k].to_lower()],"9fd8ff",true)
func fill(d):
	if g.res[d.k]<d.q: return g.notify("You are %d %s short."%[ceil(d.q-g.res[d.k]),Data.RNAME[d.k].to_lower()],"ff9a7a")
	g.res[d.k]-=d.q; g.res[d.pk]+=d.pq; var f=g.factions[d.f]; f.rel=min(100.0,f.rel+d.rel); deals.erase(d); done_n+=1; g.gr.gain("rusk",16); g.play("trade"); g.notify("Delivered. %s pays %d %s."%[d.who,d.pq,Data.RNAME[d.pk].to_lower()],"8fd07a")
# ---- policy
func set_tax(i): tax=i
func set_plan(p):
	if plan_cd>0 or plan==p: return
	plan=p; plan_cd=90.0; g.gr.changed(); g.notify("New plan: %s."%PLAN[p].name,"f2c46d")
func out_k(c): return {lamps=1.08,free=1.06,peace=1.03}.get(ending,1.0)*PLAN[plan].k.get(c.kind,1.0)*(1.0+g.jb.perk("all")+(.10 if has("halo") else 0.0)+(.15 if has("ark") else 0.0)+(.25 if has("spire") and c.kind=="research" else 0.0)+(.30 if has("forge") and c.kind in ["foundry","shipyard"] else 0.0)+.01*refs.out+(.06 if ending=="free" else .03 if ending=="peace" else 0.0))
func res_k(k): return (1.0+g.jb.perk(k))*(TAX[tax][2] if k=="cr" else 1.0)*(1.08 if k=="rp" and ending=="listen" else 1.1 if k=="cr" and ending=="keep" else 1.0)
func mood(): return {free=6.0,keep=-4.0,vey=4.0}.get(ending,0.0)+(4.0 if g.factions[1].get("join",false) else 0.0)+TAX[tax][3]+PLAN[plan].mood+(8.0 if has("ark") else 0.0)
func cap(): return (4 if has("muster") else 0)+(4 if ending=="keep" else 0)+(3 if ending=="vey" else 2 if ending=="crew" else 0)
# ---- great works
func has(id): return works.has(id) and works[id].st>=4
func upkeep(): return g.hg.upkeep()
func ref_cost(k): return int(700.0*pow(1.35,refs[k])*g.pace)
func refine(k):
	if g.res.rp<ref_cost(k): return
	g.res.rp-=ref_cost(k); refs[k]+=1; g.play("research"); g.notify("%s, level %d. %s +%d%% in all."%[REF[k][0],refs[k],REF[k][1],REF[k][2]*refs[k]],"c79bff")
	g.wd.apply_all()
func won_n(): return g.areas.filter(func(a): return a.won).size()
func work(id): return WORKS.filter(func(w): return w.id==id)[0]
func stage_cost(w): var o={}; for k in w.cost: o[k]=int(w.cost[k]*[.16,.22,.28,.34][min(3,works.get(w.id,{st=0}).st)]*g.pace)
	;return o
func start(w):
	var c=stage_cost(w); if won_n()<w.need or not g.can(c) or (works.has(w.id) and (works[w.id].left>0 or works[w.id].st>=4)): return
	g.pay(c); if not works.has(w.id): works[w.id]={st=0,left=0.0}
	works[w.id].left=90.0+60.0*works[w.id].st; g.play("build"); g.notify("%s: stage %d begins."%[w.name,works[w.id].st+1],"f2c46d"); show_works()
func finished_stage(id):
	var w=work(id); show_works()
	if works[id].st>=4: g.hud.big(w.name+" is finished"); g.play("work"); g.notify("%s stands complete. %s."%[w.name,w.gain],"f2c46d"); g.wd.apply_all()
	else: g.notify("%s: stage %d of 4 is done."%[w.name,works[id].st],"f2c46d"); g.play("research")
func show_works():
	for n in nodes.values(): n.queue_free()
	nodes={}
	if g.cur!=0: return
	for id in works:
		var w=work(id); var st=works[id].st; var n=Node3D.new(); g.net.add_child(n); n.position=Vector3(w.at[0],w.at[1],w.at[2]); nodes[id]=n
		if st>0 or works[id].left>0:
			var mi=MeshInstance3D.new(); mi.mesh=City.mesh(w.mesh); var m=City.city_mat(); m.set_shader_parameter("tscale",.1); m.set_shader_parameter("gain",.35+.15*st); m.set_shader_parameter("glow",.25*st); City.skin(mi,m); mi.scale=Vector3.ONE*w.s*(.46+.135*st); mi.rotation=Vector3(.12,.6,.05); n.add_child(mi)
		if st<4:
			var f=MeshInstance3D.new(); f.mesh=City.mesh("scaffold_1"); var fm=City.city_mat(); fm.set_shader_parameter("tscale",.1); fm.set_shader_parameter("gain",.6); f.material_override=fm; f.scale=Vector3.ONE*.45; f.position=Vector3(0,-6,0); n.add_child(f)
func spin(dt): for id in nodes: if works.has(id) and works[id].st>=4 and id!="spire": nodes[id].rotate_y(dt*.03)
