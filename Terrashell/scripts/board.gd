class_name Board
extends RefCounted
# the missions board. nothing here interrupts: things arrive, wait a while, and can be dealt with when it suits
var g
var items=[]
var nid=1
var open_id=-1
var told={}
func reset():
	items=[]
	nid=1
	open_id=-1
	told={}
func leave():
	for q in items:
		if q.k=="report":
			free_sig(q)
	items=items.filter(func(q): return q.k!="report")
func dump():
	return {i=items.filter(func(q): return q.k!="report").map(func(q): return {id=q.id,k=q.k,c=q.c,t=q.t,eid=q.e.id,e=q.e}),n=nid,told=told}
func undump(d):
	items=[]
	told=d.get("told",{})
	nid=int(d.get("n",1))
	open_id=-1
	for q in d.get("i",[]):
		items.append({id=int(q.id),k=q.k,c=int(q.c),t=q.t,e=q.e})
func add(kind,e,c,t):
	items.append({id=nid,k=kind,e=e,c=c.id if c!=null else -1,t=t})
	nid+=1
	return items[-1]
func tick(dt):
	for q in items:
		if q.id!=open_id:
			q.t-=dt
	for q in items:
		if q.t<=0 and q.id!=open_id:
			free_sig(q)
	items=items.filter(func(q): return q.t>0 or q.id==open_id)
	recruits()
func free_sig(q):
	# a report that goes unanswered lets its signal go, so it can be looked at again
	var sg=q.get("sig")
	if sg!=null and not sg.done:
		sg.held=false
		sg.prog=0.0
func place(q):
	var c=g.wd.city(q.c)
	return c if c!=null and is_instance_valid(c) else g.seat()
func open(id):
	for q in items:
		if q.id==id:
			open_id=id
			g.ev={e=q.e,c=place(q),done="",id=id}
			g.hud.show_event()
			g.play("click")
			return
func done(id):
	items=items.filter(func(q): return q.id!=id)
	open_id=-1
func text(q):
	return g.fill(q.e.t,place(q))
func has(id):
	return items.any(func(q): return q.e.id==id)
# crew are met, not bought
const MEET={
	iona=["A pilot with no ship","She talks like the engines are already running. She's counted your signals, and says you missed one.","Give her the Wayfarer's spare key","Found three signals"],
	mara=["Forty-one faults","A woman with a notebook has walked round {city} once. She's found forty-one faults. She has already mended six.","Give her the other thirty-five","Built four bubbles"],
	rusk=["A man with an offer","He would like to sell you your own freighter. He has the papers. They're very good papers.","Hire him before someone else does","Filled a contract or traded"],
	voss=["The officer in the old coat","He watched your last battle from the dock and didn't say a word. Then he drew what you should have done.","Ask him to stay","Beaten a raider nest"],
	nyra=["Somebody else's wreck","The wreck you found had been opened already, neatly, from the inside. She's sitting on your dock, eating your bread.","Offer her the next one","Searched a wreck"],
	orin=["A letter in chalk","Somebody has corrected your equations. On the wall. Of the council chamber. He's still up the ladder.","Give him a room with more walls","Finished two studies"]}
func ready(k):
	match k:
		"iona":
			return g.stats_.found>=3
		"mara":
			return g.stats_.built>=4
		"rusk":
			return g.eco.done_n>=1 or g.stats_.get("trades",0)>=3
		"voss":
			return g.stats_.get("nests",0)>=1 or g.stats_.get("gates",0)>=1
		"nyra":
			return g.stats_.get("wrecks",0)>=1
		"orin":
			return g.gr.pick.size()>=2
	return false
func recruits():
	for k in MEET:
		if g.crew.has(k) or has("meet_"+k) or told.get(k,0.0)>g.T or not ready(k):
			continue
		var M=MEET[k]
		told[k]=g.T+600.0
		add("crew",{id="meet_"+k,who="stranger",face=k,h=M[0],t=M[1],o=[{l=M[2],fx={join=k},r="%s is with you. They'll learn by doing: %s."%[Data.CREW[k].name,Grow.CREWX[k][0].to_lower()]},{l="Not today",fx={},r="They shrug. They'll be about."}]},g.seat(),600.0)
		g.quiet("Someone is asking for you. See Missions.","f2c46d",true)
# what a survey team sends back
func report(s,ship):
	var n=ship.title.to_lower() if ship and is_instance_valid(ship) else "survey"
	var k=(1.0+g.gr.v("salvage")+g.cf("nyra",.1))*Data.PAY[g.tier_()]
	var e=null
	s.held=true
	match s.type:
		"derelict","anomaly","cache":
			e=Finds.pick(g,s.type,s.v,k)
		"ruin":
			var rb=g.rebuild_cost()
			e={id="rep",h="What's left of "+s.get("nm","a stronghold"),t="The fires are out. Some of the glass is still standing, and so are some of the people. They're waiting to see what you are.",o=[{l="Salvage what you can",fx={metal=int(90*k),hull=int(40*k),circuits=int(8*k)},r="It fills two holds. Nobody sings on the way back."},{l="Rebuild it, with them",c=rb,fx={rebuild=1},r="It'll take time. They've started without you."},{l="Feed them and move on",c={food=int(50*g.cost_k())},fx={rel=6,mood=5},r="They remember it. So do the neighbours."}]}
	if e:
		var q=add("report",e,g.seat(),900.0)
		q.sig=s
		g.quiet("%s: report from the %s. See Missions."%[e.h,n],"9fd8ff",true)

