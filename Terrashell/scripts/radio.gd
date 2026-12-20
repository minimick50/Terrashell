class_name Radio
extends RefCounted
# short calls from your ships. text, a click of static, and no two the same in a row
const L={
	select=["Here.","Go ahead.","On the line.","Listening.","You called?","Kettle's on, but go ahead."],
	move=["On our way.","Coming about.","Course laid in.","Moving.","Plotting it now.","That way. Understood."],
	attack=["Guns hot.","We see them.","About time.","Closing in.","Permission to be rude?","Weapons free."],
	hurt=["We're losing plate!","That one got through!","Fires on two decks!","Could use a hand here!"],
	kill=["She's breaking up.","Scratch one.","They're done.","That's for the paintwork."],
	low=["We can't take another like that.","Hull's going. Orders?","Half the lamps are out."],
	hush=["I can't hear my own engines.","Who turned the music off?","They don't even answer the insults.","Keep talking. Please."],
	mine=["Hold's full. Heading in.","Good seam, this.","Dust in everything again."],
	home=["There's the old lamp.","Smell that? Foundry bread.","Good to see glass."]}
var g
var now={}
var cd={}
var last=""
func reset():
	now={}
	cd={}
	last=""
func call_(k,s=null):
	if not g.started or cd.get(k,0.0)>0 or (not now.is_empty() and k in ["move","select"] and now.k!="select"):
		return
	var t=L[k].pick_random()
	if t==last:
		t=L[k][(L[k].find(t)+1)%L[k].size()]
	last=t
	cd[k]={"select":5.0,"move":4.0,"attack":7.0,"hurt":22.0,"kill":14.0,"low":30.0,"hush":26.0,"mine":80.0,"home":60.0}[k]
	var who="" if s==null or not is_instance_valid(s) else ("The "+s.nm.trim_prefix("The ") if s.nm!="" else s.title.split(" (")[0])
	now={t=t,w=who,l=3.2,k=k}
	g.play("radio")
func tick(dt):
	for k in cd:
		cd[k]-=dt
	if not now.is_empty():
		now.l-=dt
		if now.l<=0:
			now={}
	if (g.gt.f!=null) and cd.get("hush",0.0)<=0:
		var m=g.ships.filter(func(s): return s.side==0 and not s.cls in Data.CIV)
		if m.size():
			call_("hush",m.pick_random())

