class_name Talk
extends RefCounted
# What people say in the streets. Lines are picked so the same one isn't heard twice in a long while.
# {city} {founder} {gov} are filled in. Pairs are two people talking: the second answers a moment later.

const ANY=[
	"Did you hear a tap on the glass?","Back on shift.","My gran remembers when there was only one bubble.","Mind the cart!",
	"Somebody owes me a drink.","The stars look close tonight.","They say the glass hums before a storm.","New road went up last week. Did you see?",
	"I've lived under glass all my life and I still look up.","If the tram's late again I'm walking. Well. I'm not walking.",
	"Who keeps leaving boots on the steps?","Smell that? Somebody's frying onions.","There's a crack in my window shaped like a fish.",
	"Third shift's the best shift. Nobody talks to you.","I heard {founder} eats standing up. Never sits down.","My lad wants to be a pilot. I want him to be anything else.",
	"Pass us that spanner. No, the other one. No. Never mind.","You can see the next bubble from my roof if you squint.","Lamps are on. Must be evening somewhere.",
	"Water tastes different this week.","I counted the trams once. Lost count at the second one.","Somebody painted a sun on the dome. Nice of them.",
	"Is it Tuesday? It feels like a Tuesday.","Keep your elbows in on the stairs.","The air's sweet today. Somebody's fixed the scrubbers.",
	"I've got a cousin out in the far bubbles. Writes once a year.","Don't look at the gap between the stars too long.","Kettle's on, if anyone's asking.",
	"My boots have walked to every bubble on the line.","That light out there's been blinking all week.","Somebody's whistling the same four notes again.",
	"Old Marrin says the glass remembers everyone who touched it.","I traded a song for a sandwich. Good deal.","Watch the drip by the lamp. It's been dripping since spring.",
	"Have you seen the size of the new freighter?","One day I'm going to sleep for a week.","Mind your head on the pipe. Everyone hits the pipe.",
	"There's always somebody singing somewhere in {city}.","Bread's up again. Everything's up. Except me.","I keep a pebble from the first bubble in my pocket.",
	"Shift bell's in ten. I can hear it already.","Somebody's dog has learned to ride the tram on its own.","If you stand very still you can feel {city} turning.",
	"The best seat on the tram is the back left. Don't tell anyone.","Did you sign the petition? I don't know what it's for either.","Every bubble smells different. Ours smells of toast.",
]
const HOME=[
	"Hot noodles! Last bowl!","That mech's been polishing the same bolt all day.","Number two reactor's purring.","Campfire's for everyone. Budge up.",
	"Crane's stuck again.","Market's busy. Somebody's selling actual oranges.","Emberhold was just a lamp and a tent once. Look at it now.",
	"Who left a goat by the campfire?","Two for one on dumplings, ten minutes only!","They're hanging a new banner on the hall.",
	"The fire's never gone out. Not once. Somebody always feeds it.","I sell lamp oil and gossip. The gossip's free.","Stall seven's got the good thread.",
	"Watch the crane. Watch it. Watch... no, it's fine.","The founder's lamp is in the hall. Go and look sometime.","Market's open late. Lanterns for sale!",
	"Fresh bread, and only slightly squashed!","My stall's the one with the red cloth. Can't miss it.","They say every road starts here.",
	"I've seen the trams go out full and come back full.","Mind the sparks off the forge, love.","Old reactor hum sends the babies to sleep.",
	"The square's for dancing on feast days. Tonight, maybe.","Somebody's teaching the mech to wave.","I can name every stall in this market with my eyes shut.",
]
const MINING=[
	"Blue seam on level four!","Hard hats, people.","The drill's singing today.","Ore carts coming through!","Shore up that wall before lunch.",
	"Found a fossil. Or a very old sandwich.","Down a level, down a level!","Lamp check! Everybody got a lamp?","That's not rock, that's metal. Good metal.",
	"Dust in my teeth again.","Level six is wet. Nobody likes level six.","The mech found a crystal the size of my head.",
	"Mind the edge, it's a long way down.","Blast in two minutes! Ears covered!","We dig, they build. Fair trade.",
	"Smell the stone after a blast? Like rain.","Crane's lifting, keep clear!","Seam goes on forever, I reckon.",
	"I've worn out three shovels this month.","Who keeps eating my biscuits in the shaft?","When I dream, I dream in strata.",
	"Ore's up. Pay's not. Funny, that.","The quarry's deeper than the bubble is wide, they say.","Tap it twice and listen. That's how you know.",
]
const FOUNDRY=[
	"Pour's in five minutes!","You get used to the heat.","That's good steel, that is.","Crucible's glowing nicely.","Gloves on. Both of them.",
	"I can tell the temperature by the colour. Cherry red. Good.","Somebody bring water, my throat's a desert.","Slag cart! Clear the way!",
	"This ingot's going into a warship. Fancy that.","Watch your eyebrows near the furnace.","Hammer, cool, hammer, cool. All day.",
	"The bell rings when the metal's ready. Listen.","My apron's older than my apprentice.","Every girder in {city} came through here.",
	"Smell that? Hot iron and coffee. Perfect morning.","The new mould's a beauty.","Molten metal waits for nobody.",
	"Sparks are free. Burns cost extra.","I've made rails, plates and once a very nice gate.","Furnace never sleeps, so neither do we.",
	"Keep the bellows going!","They want more metal. They always want more metal.","Steady hands, steady pour.",
]
const ICE=[
	"My eyebrows are frozen.","The big crystal glows when you sing to it.","Mind the meltwater.","Cut it square, cut it clean.",
	"I've got four jumpers on and I'm still cold.","The glacier creaked last night. Talking to itself.","Saw's blunt again. Somebody fetch the file.",
	"Blue ice is the oldest. Older than the bubbles.","Hot soup in the igloo! Queue up!","Slip once and you'll never hear the end of it.",
	"There's something frozen down there. Big, and quiet.","Breathe out. See it? That's how cold it is.","Crystal's up this week. Good crop.",
	"The aurora's back. Look up!","My fingers don't work until noon.","Water for the whole network, one block at a time.",
	"Somebody built a snowman with a hard hat.","Listen to the ice sing when the saw stops.","Never lick the railings. Never.",
	"I like the quiet here. Ice keeps secrets.","Hoist's moving, mind your feet!","We're the reason everyone has a bath.",
]
const FARM=[
	"Look at the size of that marrow.","Rain's on at six. Bring a hat.","The bees like you.","Harvest's early this year.",
	"The sprinklers are on a timer. Mostly.","Somebody's been at the strawberries.","Grow lights up, everybody smile.","Turn the soil, turn the soil.",
	"That's the third pumpkin contest I've lost.","Smell the tomatoes? That's summer, that is.","The reaper mech's very gentle with the lettuce.",
	"We feed the whole network from these terraces.","Worms are good. Be nice to the worms.","My hands smell of basil. I'm not complaining.",
	"Fresh eggs! Who wants eggs?","Weeds don't care how far from home you are.","Carrots are sweet this year.",
	"The bees have their own bubble now, near enough.","I named the tractor. Don't laugh.","Watering can's leaking again.",
	"Sow, wait, worry, harvest. That's farming.","Apple blossom on the top terrace. Go and see.","More water, less talking!",
]
const ENERGY=[
	"Don't touch the blue bit.","My hair won't lie flat.","Output's steady.","Core's humming a nice low note today.",
	"Everything you see lit up, we did that.","Static's bad today. Don't shake hands.","Rings are spinning true.","Coolant's green. Green is good.",
	"I can feel it in my fillings.","Plasma column's tall today.","If the lights flicker, it's not us. It's never us.",
	"Somebody touched the blue bit.","Switching to the night load.","The linesman's mending the glass again.",
	"Watts in, watts out. Simple.","Every tram on the line runs on this.","My radio picks up the core. It sings.",
	"Keep your tools insulated, please.","Reactor's happy. I'm happy.","The ring makes a lovely sound at full turn.",
]
const GARDEN=[
	"Concert in the dome tonight.","I come here just for the waterfall.","Somebody proposed by the pool.","The lanterns are lit. Isn't it lovely?",
	"I could sit by this water all day.","The birds came back. I don't know where from.","Picnic on the lawn later!",
	"Somebody planted a tree for every new bubble.","Smell the jasmine after dark.","The fountain plays a different tune on feast days.",
	"Walk the long path. It's the only way to walk it.","I painted the waterfall. It came out green.","Quiet, the musicians are tuning.",
	"Kids are feeding the fish again.","We're the reason people smile on the trams.","The moss on the arch is older than me.",
	"Somebody's reading poetry by the pond. Loudly.","There's a bench with my name on it. Well, my grandad's.","Mist's lovely this morning.",
]
const RESEARCH=[
	"It moved. I swear it moved.","Who drank from the beaker?","Carry the two.","The telescope's found another one.",
	"I've been awake for thirty hours. I've never felt better. Or worse.","Don't sit on the experiment.","If it glows, write it down.",
	"The numbers are lovely today.","Somebody's left the dish pointed at the canteen.","Hypothesis: lunch. Testing it now.",
	"We measured the stars. They're further than we thought.","The circuit boards are warm. Good sign.","Nobody's allowed in lab four. Not even me.",
	"I wrote the answer on my hand. Then I washed my hands.","The orrery's a minute fast.","Science doesn't sleep. Scientists do. Sometimes.",
	"There's a pattern in the noise. Or I'm tired.","New results! Old coffee!","Who keeps rearranging the periodic table?",
	"The dome opens at night. Best view in the network.","Every answer makes two questions.","Mind the cables, they're expensive.",
]
const SHIPYARD=[
	"She'll fly. Probably.","Rivets! More rivets!","They're naming this one after the foreman.","Hull's sealed. Knock on it, go on.",
	"Paint's still wet, don't lean.","The slip's clear. Next keel up!","Welders, goggles down!","Launch is at dawn. Bring flags.",
	"Every ship out there started as a sketch on that wall.","The carrier deck's longer than our street.","Measure twice, weld once.",
	"Somebody dropped a wrench in the engine. Again.","I sign my name inside every hull. Small. Behind a panel.","Crane's moving the bow section.",
	"That one's for the Wayfarer. Look at her.","Plates stacked, bolts counted.","She's got good lines, that frigate.",
	"Engines tested! Ears ringing!","We build them. Somebody else gets to fly them.","Hull plates in, warships out.",
]
const MILITARY=[
	"Eyes front!","Quiet night. I don't like it.","Silo three, all green.","Guns oiled, guns checked.",
	"Watch the red side.","Drill at oh-six-hundred. Again.","Radar's clear. For now.","Boots polished, chin up.",
	"If the raiders come, they come here first.","Turret two's still a bit sticky.","I've counted every star on the red side.",
	"Shift change! Look sharp!","The warden mech never blinks.","Somebody's playing cards in the bunker.",
	"Keep your helmet on, it's not a hat stand.","Signal lamp's flashing. Just a freighter.","We sleep in our boots here.",
	"Peace is a long watch.","Flares stocked, shells stacked.","Stay sharp. The dark has teeth.",
]
const NEMESIS=["We kept the lights red. Habit.","It was worse before you came.","Nobody tells us anything.","The red banners came down last week.","They say your people share their food."]
const BY_KIND={home=HOME,mining=MINING,foundry=FOUNDRY,ice=ICE,farm=FARM,energy=ENERGY,garden=GARDEN,research=RESEARCH,shipyard=SHIPYARD,military=MILITARY,nemesis=NEMESIS}

const LOW=[
	"When does it get better?","I'm tired of this.","Somebody should tell the founder.","Rations again.","The glass has a crack and nobody's fixed it.",
	"Third double shift this week.","I miss the old days. I don't remember them, but I miss them.","Nobody laughs any more.",
	"My kid asked why the lights are dim.","The soup's mostly water now.","We work and work and for what?","Somebody's leaving on the next freighter.",
	"Is anyone listening up there?","I used to like it here.","Even the mechs look sad.",
]
const HIGH=[
	"Best year we've had!","Free dumplings in the square!","Somebody's started a band. They're not bad.","I love this bubble.",
	"Have you seen the new lights? Gorgeous.","Pay went up. Drinks are on me.","Everyone's singing tonight.","Feels like the start of something.",
	"I'm not even tired. Weird.","We should name a street after the founder.","Nobody's moved out in a year.","Good food, good work, good glass.",
]
const DANGER=[
	"Did you hear that? Guns.","Everybody inside!","Raiders on the scope!","Kids, in, now.","Lights down, lights down!",
	"I can see the flashes from here.","Is the glass going to hold?","Get to the shelters!","Our ships are out there. Come on, come on.",
	"Somebody ring the bell!","Stay away from the windows.","Not again. Not again.",
]
const NIGHT=[
	"Night shift's quiet. I like quiet.","Lamps on. Doors shut. Kettle on.","Can't sleep. The stars are too loud.",
	"Somebody's still playing the fiddle. It's three in the morning.","Night market's opening!","The glass goes dark blue this late.",
]
# two people talking; the second line answers the first
const PAIRS=[
	["Is the tram late?","The tram is always late. That's how you know it's the tram."],
	["Did you lock the door?","We live in a glass bubble in space. Who's coming in?"],
	["Fancy a drink after shift?","I fancy six."],
	["Looks like rain.","It's always going to rain. The sprinklers are on a timer."],
	["What's for dinner?","Same as yesterday, but with more hope."],
	["Have you seen my hat?","You're wearing it."],
	["How's the new job?","Same as the old job, but further from home."],
	["I heard the founder's coming.","They said that last week."],
	["Is that a new coat?","It's the old coat. I washed it."],
	["Who painted that?","Nobody knows. It just appeared."],
	["My back's killing me.","Lift with your legs."],
	["Can you hear that?","It's the reactor. Or my stomach."],
	["Where were you last night?","Fixing the crane. Again."],
	["Think we'll get another bubble?","At this rate, we'll get ten."],
	["Did the post come?","The freighter's two days late."],
	["What's the news from the red side?","Nothing good, and not much of it."],
	["You've got grease on your face.","That's my face. The grease is somewhere else."],
	["Who's on the night bell?","You are. Surprise."],
	["Does the glass ever break?","Only when you're not looking."],
	["They're building a road to the new bubble.","Good. My feet are tired."],
	["I saw a comet.","Make a wish."],
	["Is the market open?","The market's always open. It's the stallholders that close."],
	["Want to see something?","Is it another fossil?"],
	["Are you singing?","Humming. There's a difference."],
	["Lend us a credit?","You still owe me two from last month."],
	["My mech won't start.","Have you tried asking it nicely?"],
	["How far's the next bubble?","Three trams and a sandwich."],
	["Who left the light on?","Everybody leaves the light on. It's a city."],
	["Did you see the Wayfarer go out?","Flew right over the market. Lost my hat."],
	["Is it true about the big wreck?","Truer than you'd like."],
]

const KEEP=140   # how many recent lines are kept out of the pool
static var said=[]

static func pick(kind:String,mood:float,danger:bool,night:bool)->String:
	var pool:Array=[]
	if danger: pool=DANGER.duplicate()
	elif mood<35.0: pool=LOW.duplicate()+BY_KIND.get(kind,[]).slice(0,4)
	else:
		pool=ANY+BY_KIND.get(kind,[])+BY_KIND.get(kind,[])
		if mood>75.0: pool+=HIGH
		if night: pool+=NIGHT
	var fresh=pool.filter(func(x): return not x in said)
	# if every line has been heard lately, use the one heard longest ago
	var t=fresh.pick_random() if not fresh.is_empty() else said[said.map(func(x): return x in pool).find(true)]
	remember(t); return t

static func pair()->Array:
	var fresh=PAIRS.filter(func(p): return not p[0] in said)
	if fresh.is_empty(): fresh=[PAIRS[0]]; for q in said: var m_=PAIRS.filter(func(x): return x[0]==q); if m_.size()>0: fresh=m_; break
	var p=fresh.pick_random(); remember(p[0]); return p

static func remember(t):
	said.erase(t); said.append(t)
	if said.size()>KEEP: said.pop_front()
