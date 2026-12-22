class_name Jobs
extends RefCounted
# every area has its own chain of jobs, and finishing the chain leaves the whole network something for good
# goal kinds: have [city kind, n] | level [lv, n] | kills n | mined n | found n | world n | vets n | deals n | mood n | give {} | drift n | ships [class, n] | strong n | flown s
const CHAIN=[
	{perk=["cr",0.03,"Credits +3% everywhere"],j=[
		["Dig in","Build a Mining World. Everything starts as ore.",{have=["mining",1]},{metal=60}],
		["Light the crucible","Build a Foundry to turn that ore into metal.",{have=["foundry",1]},{cr=120}],
		["Out for some air","Press F and fly the Wayfarer for half a minute.",{flown=25},{energy=40,crystal=10}],
		["What's out there","Get close to two signals and see what they are.",{found=2},{circuits=20}],
		["Feed them, light them","Build an Agri World, an Ice World and a Reactor World.",{have3=["farm","ice","energy"]},{cr=200,metal=80}],
		["A yard of your own","Build a Shipyard.",{have=["shipyard",1]},{hull=90,ammo=60}],
		["Something with teeth","Have two warships.",{ships=["war",2]},{cr=250,circuits=30}],
		["Pick over the bones","Strip a wreck. Right-click one with a ship in hand, or build a Salvage ship.",{stat=["strips",1]},{circuits=24,crystal=20}],
		["Made to measure","Make a part in the workshop, or find one, and fit it to a ship. It's all under Fleet.",{stat=["fitted",1]},{metal=160,crystal=30}],
		["Move the neighbours along","Destroy eight raider ships.",{kills=8},{cr=300,hull=120}],
		["Knock","Something old holds every gate. Beat one of them.",{stat=["gates",1]},{cr=500,rp=40}]]},
	{perk=["water",0.09,"Water +9% everywhere"],j=[["Ice for everyone","Build two Ice Worlds here.",{have=["ice",2]},{crystal=60}],["Thaw","Bring two dead worlds back to life.",{world=2},{cr=600}],["The long thirst","Send 600 water home. The old colonies have been rationing.",{give={water=600}},{rp=160}]]},
	{perk=["hull",0.07,"Hull plates +7% everywhere"],j=[["Good bones","Search three signals in the graveyard.",{found=3},{hull=140}],["Dibs","Destroy fifteen ships belonging to the Barons.",{kills=15},{metal=600}],["Made from what's left","Mine 900 from the deposits here.",{mined=900},{circuits=120}]]},
	{perk=["food",0.10,"Food +10% everywhere"],j=[["Windfall","Build two Agri Worlds here.",{have=["farm",2]},{food=300}],["Wild company","Fly with the drifters when they pass.",{drift=1},{rp=220}],["Harvest home","Get the cities here to a mood of 75.",{mood=75},{cr=900}]]},
	{perk=["crystal",0.09,"Crystal +9% everywhere"],j=[["Mind your feet","Search four signals among the shards.",{found=4},{crystal=200}],["New glass","Raise three bubbles here to level 3.",{level=[3,3]},{rp=500}],["Put it back together","Restore three dead worlds.",{world=3},{cr=3000}]]},
	{perk=["rp",0.04,"Research +4% everywhere"],j=[["Say something","Build two Research Worlds here.",{have=["research",2]},{rp=400}],["Listen","Search five signals.",{found=5},{circuits=220}],["Answer them","Destroy twenty ships of the Hollow Fleet.",{kills=20},{hull=700}]]},
	{perk=["energy",0.09,"Energy +9% everywhere"],j=[["Catch the fire","Build two Reactor Worlds here.",{have=["energy",2]},{energy=500}],["Hot work","Build two Foundries here.",{have=["foundry",2]},{metal=1400}],["Forged","Have three ships that have earned a rank.",{vets=3},{hull=900}]]},
	{perk=["cr",0.04,"Credits +4% everywhere"],j=[["Good manners","Build two Garden Worlds here.",{have=["garden",2]},{cr=2200}],["Peace of mind","Get the cities here to a mood of 80.",{mood=80},{rp=700}],["Alms","Give away 1500 food and expect nothing.",{give={food=1500}},{cr=6000}]]},
	{perk=["energy",0.09,"Energy +9% everywhere"],j=[["In its shadow","Raise four bubbles here to level 3.",{level=[3,4]},{energy=1600}],["Small fry","Destroy thirty of the Undertow's ships.",{kills=30},{hull=1800}],["Tap the giant","Mine 2500 from the deposits here.",{mined=2500},{crystal=900}]]},
	{perk=["metal",0.05,"Metal +5% everywhere"],j=[["Pay your respects","Search six signals.",{found=6},{circuits=600}],["Bring them home","Have four ships that have earned a rank.",{vets=4},{ammo=2200}],["Rebuild the line","Have a cruiser.",{ships=["cruiser",1]},{hull=2600}]]},
	{perk=["rp",0.05,"Research +5% everywhere"],j=[["First light","Build three Research Worlds here.",{have=["research",3]},{rp=2200}],["Night market","Fill four contracts.",{deals=4},{cr=16000}],["Every lamp lit","Raise six bubbles here to level 4.",{level=[4,6]},{crystal=2200}]]},
	{perk=["all",0.02,"Every world +2%"],j=[["Same but different","Destroy forty ships. Some of them look like yours.",{kills=40},{hull=4200}],["Exchange of gifts","Send 6000 ore through the mirror.",{give={ore=6000}},{metal=9000}],["Two of everything","Have a flagship.",{ships=["flagship",1]},{rp=9000}]]},
	{perk=["metal",0.07,"Metal +7% everywhere"],j=[["Feed the machine","Give it 8000 energy.",{give={energy=8000}},{metal=12000}],["Overtime","Raise eight bubbles here to level 4.",{level=[4,8]},{circuits=4000}],["Stop the line","Destroy fifty ships belonging to the Rustbound.",{kills=50},{hull=7000}]]},
	{perk=["all",0.02,"Every world +2%"],j=[["Knock first","Destroy thirty ships.",{kills=30},{ammo=9000}],["Bring witnesses","Have five ships that have earned a rank.",{vets=5},{rp=14000}],["Enough","Get the fleet here to a strength of 30000.",{strong=30000},{cr=90000}]]}]
var g
var at={}
var base={}
var c={mined=0.0,world=0,drift=0,flown=0.0}
func reset(): at={}; base={}; c={mined=0.0,world=0,drift=0,flown=0.0}
func dump(): return {at=at,base=base,c=c}
func undump(d):
	if d.is_empty(): return
	at={}; memo={}; for k in d.at: at[str(k)]=int(d.at[k])
	base=d.base; for k in d.c: c[k]=d.c[k]
func step(i=-1): return int(at.get(str(g.cur if i<0 else i),0))
const WILD={perk=["none",0.0,"Nothing more to do"],j=[
	["Make it a place","Build three bubbles here.",{level=[1,3]},{cr=400,metal=200}],
	["Clear the lanes","Destroy ten ships here.",{kills=10},{hull=160,ammo=120}],
	["Put down roots","Raise three bubbles here to level 3.",{level=[3,3]},{cr=1200,rp=120}]]}
static func chain(i): return CHAIN[i] if i<CHAIN.size() else WILD
func done(i): return step(i)>=chain(i).j.size()
func job(): var L=chain(g.cur).j; return L[step()] if step()<L.size() else null
var memo={}          # what the finished jobs add up to. emptied twice a second and whenever a job is done
func perk(k):
	if memo.has(k): return memo[k]
	var v=0.0
	for i in CHAIN.size(): if done(i) and CHAIN[i].perk[0]==k: v+=CHAIN[i].perk[1]
	memo[k]=v
	return v
	;return v
func totals(): return {kills=g.stats_.kills,found=g.stats_.found,deals=g.eco.done_n,mined=c.mined,world=c.world,drift=c.drift,flown=c.flown}
func war(k): return g.all_ships().filter(func(s): return s.side==0 and (s.cls==k or (k=="war" and not s.cls in Data.CIV and s.cls!="scout"))).size()
func progress():
	# [how far, how much is needed]
	var q=job(); if q==null: return [1,1]
	var m=q[2]; var k=m.keys()[0]; var v=m[k]; var M=g.mine()
	match k:
		"have": return [M.filter(func(x): return x.kind==v[0]).size(),v[1]]
		"have3": return [v.filter(func(w): return M.any(func(x): return x.kind==w)).size(),v.size()]
		"level": return [M.filter(func(x): return x.level>=v[0]).size(),v[1]]
		"stat": return [int(g.stats_.get(v[0],0)),v[1]]
		"mood": return [int(M.reduce(func(a,x): return a+x.mood,0.0)/max(1,M.size())),v]
		"ships": return [war(v[0]),v[1]]
		"vets": return [g.all_ships().filter(func(s): return s.side==0 and s.rk>0).size(),v]
		"strong": return [int(g.hud.strength(g.all_ships().filter(func(s): return s.side==0 and not s.cls in Data.CIV))),v]
		"give": var r=v.keys()[0]; return [int(min(g.res[r],v[r])),v[r]]
	var a=str(g.cur); if not base.has(a): base[a]=totals()
	# nothing left to fight or restore here counts as done, so a job can never be left hanging
	if k=="kills" and false: return [v,v]
	if k=="world" and not g.signals.any(func(s): return s.type=="world" and not s.done): return [v,v]
	return [int(totals()[k]-base[a].get(k,0)),v]
func tick(_dt):
	if g.started and not base.has(str(g.cur)): base[str(g.cur)]=totals()
	var q=job(); if q==null or not g.started: return
	var p=progress(); if p[0]>=p[1] and not q[2].has("give"): finish()
func hand_over():
	var q=job(); if q==null or not q[2].has("give") or not g.can(q[2].give): return
	g.pay(q[2].give); finish()
func finish():
	var q=job(); var b=[]; for k in q[3]: g.res[k]+=q[3][k]; b.append("%d %s"%[q[3][k],Data.RNAME[k].to_lower()])
	at[str(g.cur)]=step()+1; memo={}; g.play("good"); g.notify("%s: done. +%s."%[q[0],", ".join(b)],"f2c46d")
	if done(g.cur) and g.cur>=CHAIN.size(): g.quiet("Every job in %s is done."%g.A_().name,"8fd07a")
	elif done(g.cur): g.hud.big(g.A_().name+" remembers you"); g.notify("Every job here is done. %s, for good."%chain(g.cur).perk[2],"f2c46d"); g.play("work")
	g.hud.refresh()
