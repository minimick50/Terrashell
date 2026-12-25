class_name Finds
extends RefCounted
# what a survey ship comes back with. every kind is gone through before any of it comes round again.
# amounts are for the first hour and grow with everything else. strip= the plate off a wreck, sale= what a hold fetches, tow=1 brings the ship home (cost worked out in pick)
const STRIP="Strip her for parts"
const TOW="Tow her home and repair her"
const ALL={
derelict=[
	{h="Derelict {cl}",t="She's cold but she's whole. The air inside still smells of coffee.",o=[{l=STRIP,fx={strip=1.0},r="It takes a day. Somebody saves the ship's bell."},{l=TOW,tow=1,r="She'll fly again. She needs a dock first."},{l="Leave her be",fx={mood=3},r="The team says a few words and comes home."}]},
	{h="Derelict {cl}",t="Nobody aboard. The log stops halfway through a joke.",o=[{l="Work out the ending",fx={mood=6,rp=12},r="It's been going round the canteens all week. Nobody agrees which ending is right."},{l=STRIP,fx={strip=1.0},r="Good plate, well looked after. They were proud of her."},{l=TOW,tow=1,r="She'll fly again. She needs a dock first."}]},
	{h="Derelict {cl}",t="Her lamps came on when the team went in. Just for a moment.",o=[{l="Find out what lit them",p=.6,fx={rp=34,circuits=14},r="A very old battery and a very patient switch. Somebody built it to say hello.",bad={mood=-3},rb="Nothing did. They checked twice."},{l=STRIP,fx={strip=1.0},r="The lamps stayed off. Nobody could say they weren't watching."},{l=TOW,tow=1,r="The lamps came on again when she saw the glass."}]},
	{h="A ship that's still talking",t="The {cl}'s log never stopped. It has been describing an empty bridge, politely, for sixty years.",o=[{l="Read it to the end",fx={rp=30},r="The last entry is an apology for the length of it."},{l=STRIP,fx={strip=1.0},r="It described that as well. It was very fair about it."},{l=TOW,tow=1,r="It says it's looking forward to the company."}]},
	{h="The tomato ship",t="Everything aboard the {cl} is dead except the galley's tomato plant, which has reached the engine room.",o=[{l="Bring the plant home",fx={food=45,mood=6},r="It has a bubble of its own now, and a visitors' book."},{l="Strip her round it",fx={strip=.8,food=15},r="They ate well all the way back."},{l="Tow her home, plant and all",tow=1,r="The dockhands have been told not to touch it. They've been seen touching it."}]},
	{h="Two crews",t="Two crews died on this {cl}, forty years apart. The second had tidied up after the first.",o=[{l="Bury them all together",fx={mood=5,rel=4},r="It seemed like what they'd have done."},{l=STRIP,fx={strip=1.0},r="Nobody put the radio on while they worked."},{crew="voss",l="Let Voss say the words",fx={mood=9,ammo=25},r="He knew one of the names. He didn't say which."}]},
	{h="The painted ship",t="Somebody has painted every wall of the {cl}, floor to ceiling, with the same street.",o=[{l="Cut the best of it out",fx={cr=95,mood=3},r="One piece hangs in the council chamber. People stop talking when they pass it."},{l=STRIP,fx={strip=1.0},r="They left the last wall. It had the front door on it."},{l=TOW,tow=1,r="An old woman in the plaza says she knows the street."}]},
	{h="Welded shut",t="The {cl}'s hold has been welded shut. From the inside, which the team did not enjoy.",o=[{l="Cut it open",p=.6,fx={crystal=24,circuits=16},r="Crystal, in rows, and a chair facing the door.",bad={metal=10,raid=-40},rb="It was a beacon. It's awake now, and somebody has heard it."},{l="Leave it shut and strip the rest",fx={strip=.8},r="Nobody wanted to work at that end."},{crew="nyra",l="Let Nyra listen to it first",fx={crystal=30,circuits=20},r="She put her ear to it for an hour, then opened the other end."}]},
	{h="Soup",t="The {cl}'s boilers are warm and there's soup on. The boats are gone. They can't have left more than a day ago.",o=[{l="Go after the boats",c={energy=25},p=.7,fx={hands=3,mood=6},r="Eleven people in three boats, very glad of the soup.",bad={mood=-3},rb="Nothing. The team finished the soup and felt bad about it."},{l="Strip her before anyone comes back",fx={strip=1.1,rel=-3},r="Somebody did come back. Words were had."},{l="Tow her home with her lamps lit",tow=1,r="In case they're looking for her."}]},
	{h="Back to front",t="This {cl} was built backwards, with the bridge at the stern and the engines at the bow. It's very good work.",o=[{l=STRIP,fx={strip=1.0},r="Everything came off in the wrong order."},{l=TOW,tow=1,r="They had to tow her in reverse. Or didn't."},{crew="mara",l="Mara wants every drawing",fx={rp=44,circuits=14},r="She says it's better this way round. She says it most days."}]},
	{h="A course for home",t="The {cl}'s captain is still at the wheel. He set a course for home, tied it off and sat down. He missed by eleven light years.",o=[{l="Finish the trip for him",c={energy=30},fx={rel=8,mood=5},r="There's nobody left there who knew him. They came out to meet the ship all the same."},{l=STRIP,fx={strip=1.0},r="They left the wheel as it was."},{l=TOW,tow=1,r="Whoever flies her next has been told where the course was going."}]},
	{h="Nineteen cats",t="Nobody aboard the {cl} but cats. Nineteen of them. They've kept the rats down and the gun deck is theirs.",o=[{l="Take them all home",fx={mood=10,food=-15},r="Every bubble has one now. The rest chose the council chamber."},{l="Ask them for the ship",p=.5,fx={strip=1.3},r="They agreed to terms.",bad={metal=20,mood=-2},rb="They did not agree to terms."},{l="Tow her home, cats and all",tow=1,r="The yard has never been so quiet. Everybody's sitting very still."}]},
	{h="One of yours",t="The {cl} is one of yours. Same yard, same rivets, your mark on the keel. You've never built her.",o=[{l="Compare the drawings",fx={rp=40},r="They match, down to a mistake the yard only made last week."},{l=STRIP,fx={strip=1.0},r="It felt like robbing your own house."},{crew="orin",l="Orin would like her kept well away from the other one",fx={rp=55,crystal=10},r="He won't say what happens if they meet."}]},
	{h="The hospital ship",t="She was a hospital, once. The beds are made. The medicine went off years ago, but the bandages are still good.",o=[{l="Give away whatever's good",fx={rel=7,mood=4},r="It went to three bubbles that hadn't asked. They'd been too proud to."},{l=STRIP,fx={strip=1.0},r="The beds went to a school."},{l=TOW,tow=1,r="She'll want new paint. Not red."}]}],
anomaly=[
	{h="Something folded",t="It's a sphere with the inside on the outside. It hums when you're not listening.",o=[{l="Measure it from a distance",fx={rp=24},r="Careful work, and all of it true."},{l="Send somebody in",p=.6,fx={rp=52,crystal=26},r="They're back before they left, with a pocketful of crystal.",bad={crystal=6,mood=-4},rb="They won't talk about it. They've stopped using doors."},{crew="orin",l="Let Orin ask it a question",fx={rp=60},r="It answered a different one. He's delighted."}]},
	{h="Something folded",t="There's a smaller one inside. And one inside that.",o=[{l="Count them",fx={rp=26},r="They gave up at four hundred. It had started counting back."},{l="Open the smallest you can reach",p=.6,fx={crystal=40},r="It was full of crystal, very small and very bright.",bad={mood=-4},rb="There was a smaller team inside. They waved."},{crew="iona",l="Iona wants to fly round it",fx={rp=36,mood=7},r="She went round once and passed herself."}]},
	{h="A patch of yesterday",t="There's a patch of sky out there that's a day behind. The team could see themselves arriving.",o=[{l="Take notes",fx={rp=26},r="Yesterday's notes turned out to be the better set."},{l="Send a message through",p=.6,fx={all=[1.15,120],rp=20},r="A note came back in your own hand. It said to check the valves. You checked the valves.",bad={mood=-3},rb="It came back unopened."},{crew="rusk",l="Rusk would like yesterday's prices",fx={cr=130},r="He won't say what he bought. He's been humming."}]},
	{h="The slow place",t="Things fall slowly out there. The team dropped a cup and had time to discuss it.",o=[{l="Measure it",fx={rp=24},r="It took a while."},{l="Dig there",p=.55,fx={crystal=40},r="Slow crystal. It comes away if you're patient.",bad={crystal=8,energy=-15},rb="The drill is still on its way down."},{crew="iona",l="Iona wants to fly through it",fx={rp=30,mood=8},r="It took her four seconds, or an afternoon, depending on who you ask."}]},
	{h="A door",t="It's a door. There's no wall. It's locked, and somebody has been sending post to it.",o=[{l="Knock",p=.5,fx={rel=6,crystal=24},r="Somebody said \"one moment\" and pushed a box through the letterbox.",bad={mood=-2},rb="Somebody said \"not today, thank you\"."},{l="Take the post",fx={rp=30},r="Most of it is bills. Some of them haven't been invented yet."},{crew="nyra",l="Nyra has already got it open",fx={crystal=38,circuits=12},r="It was a cupboard. It's a very good cupboard."}]},
	{h="A warm rock",t="A rock the size of a house, warm on one side. It purrs if it's scratched.",o=[{l="Scratch it",fx={mood=8},r="It followed the team home. It's parked by the garden."},{l="Take a sample",p=.6,fx={rp=45,crystal=12},r="It didn't seem to mind.",bad={mood=-4,metal=-20},rb="It minded."},{l="Let it sleep",fx={rp=12,rel=2},r="They left it a blanket. Nobody has admitted whose idea that was."}]},
	{h="Four notes",t="The same four notes, every nine minutes, from nowhere. They're very slightly flat.",o=[{l="Record them",fx={rp=26},r="They're on every radio in the empire by the evening."},{l="Sing the fifth",p=.5,fx={reveal=3,mood=5},r="There was a pause, and then a great many more notes. One of them was a map.",bad={mood=-3},rb="It stopped. Everybody feels they've been rude."},{crew="orin",l="Orin says he has perfect pitch",fx={rp=58},r="He hasn't. It turned out not to matter."}]},
	{h="Rain",t="It's raining out there. From nothing, on to nothing, in a column a mile across.",o=[{l="Collect it",fx={water=110},r="It tastes of tin, and of somebody else's summer."},{l="Find out where it's falling from",c={energy=25},p=.6,fx={water=60,rp=44},r="Up. There's a cloud, a perfectly ordinary one, and it's lost.",bad={rp=10},rb="Up. It's falling from up. That's as far as anybody got."},{l="Stand in it for a while",fx={mood=9},r="The whole crew, in their suits, for an hour. Nobody said much."}]},
	{h="A hole with a fence round it",t="Somebody found this before you did and put a fence round it. The sign has worn away. The fence hasn't.",o=[{l="Leave the fence alone",fx={rel=4,rp=14},r="Somebody went to a lot of trouble over that fence."},{l="Look over it",p=.55,fx={rp=56,crystal=20},r="It goes a very long way down, and it has a handrail.",bad={mood=-5,raid=-30},rb="It looked back."},{crew="mara",l="Mara will mend the loose post",fx={mood=6,rp=26,metal=-15},r="She says a good fence is there for a reason."}]},
	{h="Twelve clocks",t="Twelve clocks in a ring, all telling different times. One of them is right.",o=[{l="Take the right one",fx={cr=95},r="It has gained a second since. The collector says that's the charm of it."},{l="Take all twelve",fx={cr=45,rp=30},r="They've stopped disagreeing. Now they're all wrong together."},{crew="orin",l="Let Orin wind them",fx={all=[1.2,120],rp=20},r="He set them all to teatime. Everybody got a great deal done."}]},
	{h="A small sun",t="It's a sun, about four feet across. It casts shadows, and it has brought three planets with it.",o=[{l="Study it",fx={rp=40},r="It rises in the laboratory at about seven. They've hung curtains."},{l="Bring it home in a bucket",p=.5,fx={energy=140},r="A large bucket. It's on a shelf at the reactor, and the tea is never cold.",bad={energy=30,metal=-40},rb="It went through the bucket."},{l="Leave them to it",fx={mood=6},r="One of the planets had a light on."}]},
	{h="Your own lamp",t="It's a lamp, and it's one of yours. By the maker's mark it was made next year.",o=[{l="Bring it home",fx={crystal=26},r="It's on a high shelf, with a note saying when to put it back."},{l="Leave it lit where it is",fx={mood=5,rel=3},r="Somebody's going to need it there."},{crew="mara",l="Mara wants to see how she did it",fx={circuits=24,rp=28},r="She says next year's Mara has got careless with the solder."}]},
	{h="An echo",t="Somebody out there is repeating everything you broadcast, eleven minutes late, in a better voice.",o=[{l="Send it something worth saying",fx={mood=7,rp=14},r="It read the whole poem. People pulled over to listen."},{l="Follow it back",c={energy=25},p=.6,fx={reveal=3,rp=20},r="It led past three things nobody had noticed.",bad={energy=-10},rb="It led back to you."},{crew="rusk",l="Rusk has written it an advertisement",fx={cr=120},r="It has been heard as far away as anyone can hear. Orders are up."}]}],
cache=[
	{h="A drifting freighter",t="No crew, no damage, and a full hold. The doors are sealed from outside.",o=[{l="Open the hold",p=.75,fx={sale=1.0,ammo=30,energy=40},r="Good cargo, properly packed. Whoever they were, they were tidy.",bad={cr=20,raid=-50},rb="Empty, except for a transmitter. It's still transmitting."},{l="Find the family it belonged to",fx={rel=5,mood=4},r="It takes some finding. They cry. Word gets round."},{crew="nyra",l="Let Nyra pick the lock",fx={sale=1.3,circuits=14},r="\"Two locks,\" she says. \"Everyone always stops at one.\""}]},
	{h="A drifting freighter",t="The cargo is addressed to somebody three hundred years ago.",o=[{l="Deliver it anyway",c={energy=25},fx={rel=9,mood=3},r="The house is still there. So is the name on the door. They've put the kettle on."},{l="Open it",fx={sale=1.0},r="Best china, and not a chip in it."},{crew="rusk",l="Rusk knows a man who collects late post",fx={sale=1.5},r="He paid by weight. Rusk had left the straw in."}]},
	{h="A wedding",t="The freighter's loaded for a wedding: forty tables, a marquee, and a cake that has outlived everybody.",o=[{l="Sell the lot",fx={sale=1.0},r="Nobody wanted the cake."},{l="Hold the wedding",fx={mood=11,food=-12},r="Two of the survey crew volunteered. They'd been meaning to say something."},{l="Find the couple",fx={rel=6,mood=3},r="They married anyway, two hundred years ago, in the rain. There's a photograph."}]},
	{h="Somebody's library",t="Nine thousand books and a librarian's stool. Every one of the books is overdue.",o=[{l="Keep them",fx={rp=40,mood=3},r="There's a queue. The stool was the first thing to go."},{l="Sell them",fx={sale=1.2},r="Every shelf in the Meridian Combine is suddenly very well read."},{crew="orin",l="Orin has asked not to be disturbed",fx={rp=62},r="He came out four days later with a beard and a theory."}]},
	{h="Sand",t="The manifest says sand. It's very heavy, for sand.",o=[{l="Sieve it",p=.7,fx={crystal=28,metal=40},r="There was some sand.",bad={glass=22},rb="It was sand. It makes perfectly good glass."},{l="Make glass of it",fx={glass=36},r="A little heavy, a little gold. The glaziers would like to know where there's more."},{crew="rusk",l="Rusk knows that trick",fx={crystal=26,cr=60},r="\"Nobody ever weighs sand,\" he says, weighing it."}]},
	{h="The circus",t="The posters are for a circus. The cages are open, and the hay has been slept in.",o=[{l="Look for whatever it was",p=.5,fx={mood=12},r="It was an elephant, asleep in the engine room. It's called Gerald. It lives in the garden now.",bad={mood=-3,food=-25},rb="It had already found the food stores."},{l="Sell the tent",fx={sale=1.0},r="Red and white, and big enough to cover a plaza. Somebody has covered a plaza."},{l="Close the cages and leave",fx={rp=10},r="From the outside. Just in case."}]},
	{h="Forty cells",t="A prison ship. All forty cells are unlocked, and there's a note on the warden's desk that says \"Sorry\".",o=[{l="Read the files",fx={rp=20,reveal=2},r="Most of them were in for things that aren't crimes any more. Two of them drew maps."},{l="Take the doors",fx={hull=60,metal=40},r="They're very good doors."},{crew="voss",l="Voss wants to find them",fx={hands=4,mood=3},r="He found four. They can all shoot."}]},
	{h="Seeds",t="Drawer after drawer of seeds, each with a name and a drawing of what it ought to look like.",o=[{l="Plant them",fx={food=110,mood=4},r="The drawings were hopeful. The beans are enormous."},{l="Share them round",fx={rel=9},r="Every bubble for a long way has something new on the windowsill."},{l="Sell them to a collector",fx={sale=1.1},r="He wanted the drawers."}]},
	{h="Old shells",t="Crates of shells, packed in straw and dated. They're older than the war they were for.",o=[{l="Take them, carefully",fx={ammo=100},r="Nobody spoke above a whisper until they were stowed."},{l="Take them, quickly",p=.6,fx={ammo=140,metal=30},r="Nobody spoke at all.",bad={metal=-45,mood=-3},rb="One of them wasn't as old as it looked."},{crew="voss",l="Voss will check every one",fx={ammo=125,mood=2},r="It took him all night. He'd named some of them."}]},
	{h="The late post",t="It's a mail ship. Eleven sacks, all of it late.",o=[{l="Deliver it",c={energy=30},fx={rel=10,mood=4},r="Some of it was for people's great-grandchildren. They read it aloud in the street."},{l="Read it",fx={rp=18,reveal=1,mood=-2},r="Mostly weather. One of them had a map in it."},{crew="iona",l="Iona will do the round herself",fx={rel=8,mood=9},r="She got a biscuit at every door."}]},
	{h="A shop",t="It isn't a freighter, it's a shop. The sign says \"Back in five minutes\".",o=[{l="Wait five minutes",fx={rel=5,mood=4},r="They did come back. They were very apologetic, and gave everybody a discount."},{l="Leave the money on the counter",c={cr=60},fx={circuits=22,glass=20,ammo=30},r="The till was honest to the penny. They left it that way."},{l="Help yourselves",fx={sale=1.0,mood=-3},r="Somebody turned the sign round on the way out. It didn't help."}]}]}
const RAW=["mood","rel","raid","reveal","hands","all","tow"]
static func pick(g,ty,v,k):
	# one that hasn't been heard lately, with its amounts worked out. what's been told is kept with the save
	var L=ALL[ty]
	var told=g.stats_.get("finds",{})
	var had=told.get(ty,[]).map(func(x): return int(x))
	var left=range(L.size()).filter(func(i): return not i in had)
	if left.is_empty():
		had=had.slice(-2)
		left=range(L.size()).filter(func(i): return not i in had)
	var n=left.pick_random()
	had=had+[n]
	told[ty]=had
	g.stats_.finds=told
	var F=L[n]
	var ck=g.wreck_class(v)
	var cl=Data.SHIP[ck].name.to_lower()
	var e={id="rep",h=F.h.replace("{cl}",cl),t=F.t.replace("{cl}",cl),o=[]}
	for q in F.o:
		var o=q.duplicate(true)
		if o.has("tow"):
			var tc={corvette=1.0,frigate=2.6,cruiser=8.0}[ck]
			o.erase("tow")
			o.c={metal=int(60*tc*pow(g.cost_k(),.5)),circuits=int(10*tc*pow(g.cost_k(),.5))}
			o.fx={tow=1}
		elif o.has("c"):
			for x in o.c:
				o.c[x]=int(o.c[x]*g.cost_k())
		o.fx=sized(g,o.fx,v,k)
		if o.has("bad"):
			o.bad=sized(g,o.bad,v,k)
		e.o.append(o)
	return e
static func sized(g,fx,v,k):
	var o={}
	for x in fx:
		var n=fx[x]
		if x in RAW:
			o[x]=n
		elif x=="strip":
			o.hull=o.get("hull",0)+int((34+34*v)*k*n)
			o.metal=o.get("metal",0)+int(45*k*n)
			o.circuits=o.get("circuits",0)+int((9+6*v)*k*n)
		elif x=="sale":
			o.cr=o.get("cr",0)+int((90+50*v)*k*n)
		else:
			o[x]=o.get(x,0)+int(n*(k if n>0 else minf(k,g.cost_k())))
	return o

