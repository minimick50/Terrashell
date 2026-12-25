class_name Radio
extends RefCounted
# short calls from your ships. text and a click of static. nothing is said twice until everything else of its kind has been
const L={
	select=["Here.","Go ahead.","On the line.","Listening.","You called?","Kettle's on, but go ahead.","Yes?","Ready when you are.","Still here.","All hands awake. Mostly.","What do you need?","Say the word.","Bridge.","We were hoping you'd ask.","Loud and clear.","Nothing to report. What's up?"],
	select_big=["Flag bridge. Go ahead.","Every deck is standing by.","She's slow to turn, but she's listening.","Four hundred of us, all ears.","Captain's on the bridge.","The big one, answering.","Take your time. We do.","All guns manned. Where?"],
	select_small=["Quick as you like.","Engines are warm.","Small ship, big ideas. Go on.","We can be there before you've finished asking.","Three of us and a teapot. Go ahead.","Point us at something."],
	select_civil=["Cargo's strapped down. Mostly.","We're unarmed, if that matters.","Paperwork's all in order.","Hold's yours. What's it to be?","Nothing fragile aboard today. Go on.","As long as nobody shoots at us."],
	select_miner=["Drills are down for a minute. Go ahead.","Dust off the mouthpiece. There. Yes?","Good rock, this. Is it important?","Up to our elbows. Go on.","If it's about the noise, we know."],
	select_hurt=["Holding together. Just.","We've had better days.","There's a hole where the galley was.","Patched with what we had. Go ahead.","Please say home.","Half of her's rope at this point."],
	select_busy=["Bit busy!","Can it wait?","Talking and shooting. Go on.","Shouting over the guns. Say again?","Quickly, please."],
	select_way=["Wayfarer.","The old girl's listening.","Wayfarer here. Lamps lit.","Iona's got the wheel. Where to?","You know this one flies herself?","All the family's aboard. Go on."],
	move=["On our way.","Coming about.","Course laid in.","Moving.","Plotting it now.","That way. Understood.","Bringing her round.","Under way.","We'll be there.","Lamps ahead, and go.","Setting off.","Steady as she goes.","Making for it now.","Consider it done. Nearly.","Good. We were getting stiff.","Mind the rocks. Right.","Turning. Hold your tea.","No sooner said."],
	attack=["Guns hot.","We see them.","About time.","Closing in.","Permission to be rude?","Weapons free.","Going in.","Coming up on them now.","All guns, on my word.","They've seen us too. Good.","Shutters down. Here we go.","Picking our spot.","This one's ours.","Everybody hold on to something.","Let's go and introduce ourselves.","Straight down the middle.","Lamps out, guns up.","Right. Them."],
	attack_big=["That's a big one. Going in.","We'll be needing friends for this.","Aim for the engines. Aim for anything.","It fills the whole window.","Somebody write this one down."],
	attack_city=["Guns on the glass.","Going in on the city.","Mind the people. Take the guns.","They built it well. Pity."],
	attack_dominion=["Red sails ahead. Going in.","The Dominion's finest. We'll see.","They always did paint them well.","Compliments of Emberhold.","They've practised that formation. So have we."],
	attack_undead=["Half of them have already been sunk once.","No lamps. No voices. Going in.","They don't bleed air. There isn't any.","Make sure this time."],
	attack_swarm=["There's a lot of them.","They're hatching as we speak.","Don't count them. Shoot them.","Going in. Close every hatch."],
	attack_machines=["They've already worked out where we'll be.","Not a soul aboard. Good.","Do something stupid. They hate that.","They fly like a sum."],
	attack_shard=["Mind your eyes. Going in.","Shoot the bright part.","It sings when you hit it.","They look better in pieces."],
	attack_abyss=["Something's moving down there.","I don't like the quiet. Going in.","Lights on. All of them.","Whatever it is, it's cold."],
	hurt=["We're losing plate!","That one got through!","Fires on two decks!","Could use a hand here!","Shields are gone!","They've got our range!","We felt that one!","Hit amidships!","That was the good boiler!","Bulkheads shut. All of them!","Port side's taking it!","We're the only one they're shooting at!","That's the paint gone!","Somebody get them off us!","Leaking air on three!","It's getting loud in here!"],
	low=["We can't take another like that.","Hull's going. Orders?","Half the lamps are out.","She's coming apart.","We need to go. Now.","If there's a plan, now's the time.","I can see stars through the floor.","Boats are ready. Say when.","Pumps can't keep up.","Get us home and I'll never complain again."],
	kill=["She's breaking up.","Scratch one.","They're done.","That's for the paintwork.","One less.","Got her.","That's the last we'll hear from them.","And stay down.","She's gone. Next.","Clean through.","Mark it on the wall.","Good shooting, everybody.","That'll teach somebody.","Their lamps just went out.","Told you. Straight down the middle.","She won't be coming home."],
	kill_big=["The big one's going! Get clear!","Look at her go.","I didn't think we could.","That's a story for the grandchildren.","She's breaking her back!","Stand off, she's going up!"],
	kill_dominion=["That's one the Dominion won't get back.","Red paint all over the sky.","Send the Throne our regrets.","One less for the Crown."],
	kill_undead=["Now stay dead.","That's twice for that one.","Rest, whoever you were.","Burn what's left, or it'll be back."],
	kill_swarm=["That's one. Out of how many?","It popped.","There's more where that came from.","Wash the windows, somebody."],
	kill_machines=["It didn't see that coming. It sees everything coming.","Switched off.","It was still adding up when we hit it.","Nobody to mourn that one."],
	kill_shard=["Smashed it.","Seven years' bad luck.","Mind the pieces.","It rang like a glass."],
	kill_abyss=["It's gone back down.","I hope that was all of it.","Did anybody else hear that?","The sea can keep it."],
	hush=["I can't hear my own engines.","Who turned the music off?","They don't even answer the insults.","Keep talking. Please.","Is anybody else counting under their breath?","My watch has stopped.","I've forgotten the tune. All of it.","Say something. Anything.","It's like snow. But inside.","I can see the gunner shouting.","Everybody's whispering. Why is everybody whispering?","The kettle boiled and nobody heard it."],
	mine=["Hold's full. Heading in.","Good seam, this.","Dust in everything again.","Full to the hatches.","That rock won't argue any more.","Heavy load. Going slowly.","One more like that and we'll all have boots.","Coming home loaded.","Found somebody's old drill bit in this one.","Mind your toes, we're unloading."],
	home=["There's the old lamp.","Smell that? Foundry bread.","Good to see glass.","Home. Kettle on.","Somebody's waving. Wave back.","Count the lamps. All there.","They've hung the washing out for us.","That's our bridge. I'd know it anywhere.","Mind the trams.","First one off buys the pies.","You can hear the plaza from here.","Same old smoke. Lovely."],
	arrive=["Through. All here.","New sky.","We're out the other side.","Everybody still got their eyebrows?","Through, and nobody shooting. Yet.","I never get used to that.","Different stars. Same job.","Out. Give us a minute to find north.","Through the gate and all accounted for.","That tickled."],
	quiet=["Quiet out here. I'll take it.","Anybody know a song with more than one verse?","Cook's found an onion. An actual onion.","I make that eleven moons. You?","Somebody's knitting on the gun deck again.","Polishing the lamps, if anyone asks.","There's a cat aboard. Nobody will say whose.","We could do with post.","The stars are very good tonight. Whatever tonight is.","Cards after the watch. Bring something to lose.","That comet's been following us.","My mother says hello.","Two sugars, whoever's making it.","Checked the locks. Checked them again.","Nothing on the scope but us.","It's warmer by the boilers, if you're cold.","Whoever has my book, I've already read the end.","We painted her name again. Straight, this time.","The new lad's been sent for a tin of vacuum.","I can see our house from here."]}
const WAIT={select=5.0,move=4.0,attack=7.0,hurt=22.0,kill=14.0,low=30.0,hush=26.0,mine=80.0,home=60.0,arrive=45.0,quiet=300.0}
var g
var now={}
var cd={}
var last=""
var bag={}
func reset():
	now={}
	cd={quiet=240.0}
	last=""
	bag={}
func draw(k):
	if bag.get(k,[]).is_empty():
		bag[k]=L[k].duplicate()
		bag[k].shuffle()
		if bag[k].size()>1 and bag[k][-1]==last:
			bag[k].reverse()
	return bag[k].pop_back()
func fits(k,s,o):
	# what suits who's talking and what's in front of them, if there's anything that does
	var O=[]
	var me=s if s!=null and is_instance_valid(s) and s is Ship else null
	var it=o if o!=null and is_instance_valid(o) else null
	match k:
		"select":
			if me==null:
				return k
			if me.hp<me.maxhp*.45:
				return "select_hurt"
			if g.valid(me.tgt):
				return "select_busy"
			if me.cls=="scout":
				O.append("select_way")
			elif me.cls in Data.MINERS:
				O.append("select_miner")
			elif me.cls in Data.FREIGHT:
				O.append("select_civil")
			elif me.size()>9.0:
				O.append("select_big")
			elif me.size()<5.0:
				O.append("select_small")
		"attack","kill":
			if it is City and k=="attack":
				return "attack_city"
			if it is Ship:
				var th=g.theme_here()
				if it.side==1:
					O.append(k+"_dominion")
				elif it.side==2 and L.has(k+"_"+th):
					O.append(k+"_"+th)
				if it.size()>9.0:
					O.append(k+"_big")
	return O.pick_random() if O.size()>0 and randf()<.5 else k
func call_(k,s=null,o=null):
	if not g.started or cd.get(k,0.0)>0 or (not now.is_empty() and k in ["move","select","quiet"] and now.k!="select"):
		return
	last=draw(fits(k,s,o))
	cd[k]=WAIT[k]
	# nobody makes small talk just after somebody has spoken
	if k!="quiet":
		cd.quiet=maxf(cd.get("quiet",0.0),90.0)
	var who="" if s==null or not is_instance_valid(s) else ("The "+s.nm.trim_prefix("The ") if s.nm!="" else s.title.split(" (")[0])
	now={t=last,w=who,l=maxf(3.2,1.6+last.length()*.055),k=k}
	now.of=now.l
	g.play("radio")
func tick(dt):
	for k in cd:
		cd[k]-=dt
	if not now.is_empty():
		now.l-=dt
		if now.l<=0:
			now={}
	if g.gt.f!=null:
		if cd.get("hush",0.0)<=0:
			speak("hush")
	elif cd.get("quiet",0.0)<=0:
		# a long spell with nothing happening, and somebody fills it
		if g.ships.any(func(s): return s.side in [1,2] and s.hp>0) or g.pilot!=null:
			cd.quiet=60.0
		else:
			speak("quiet")
			cd.quiet=randf_range(280.0,460.0)
func speak(k):
	var m=g.ships.filter(func(s): return s.side==0 and not s.cls in Data.CIV and s.drone==null)
	if m.size()>0:
		call_(k,m.pick_random())
	else:
		cd[k]=30.0

