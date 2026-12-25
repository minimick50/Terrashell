class_name Say
extends RefCounted
# the things a long game says over and over, said differently. each set is gone through before any of it comes round again.
# facts first, then the colour. %s are filled in by whoever asks, in the order given
static var bag={}
static func caller():
	return CALLS.keys()[turn("calls",CALLS.size())]
static func turn(k,n):
	# whose turn it is, out of n
	if bag.get(k,[]).is_empty():
		bag[k]=range(n)
		bag[k].shuffle()
	return bag[k].pop_back()
static func one(k):
	if bag.get(k,[]).is_empty():
		bag[k]=range(L[k].size())
		bag[k].shuffle()
		if bag[k].size()>2 and bag[k][-1]==bag.get(k+"_was",-1):
			bag[k].push_front(bag[k].pop_back())
	bag[k+"_was"]=bag[k].pop_back()
	return L[k][bag[k+"_was"]]
const L={
# raiders, who they are and what they're after
raid_ship=["%s are after %s.","%s have their eye on %s.","%s are closing on %s.","%s want %s, and they've brought friends.","%s have picked out %s.","%s are running down %s."],
raid_road=["%s are after %s.","%s are waiting along %s.","%s mean to cut %s.","%s are on %s, and nothing's getting past.","%s have come for %s.","%s are pulling up %s."],
raid_city=["%s are after %s.","%s are coming for %s.","%s have come to see what %s has got.","%s have set their course for %s.","%s are making for %s with their lamps out.","%s fancy their chances at %s.","%s want whatever isn't bolted down at %s.","%s have been seen on the approach to %s."],
raid_captain=["%s is leading a raid on %s. They carry good parts.","%s has come for %s in person. There'll be good parts in the wreck.","%s wants %s, and has brought the good guns.","%s is out in front of a raid on %s. Worth catching: captains carry the best parts."],
nest=["%s are setting up somewhere near.","%s have made a nest somewhere in the rocks.","Somebody's lit a stove out there. %s have moved in.","%s have found a quiet spot near here, and they're unpacking.","There's smoke out by the rocks. %s are staying."],
# places taken, held and lost
back=["%s are gathering to take %s back. Strength about %d. They'll be there in two and a half minutes.","%s want %s back. Strength about %d, and they'll be there in two and a half minutes.","%s are on their way back to %s. Strength about %d. You have two and a half minutes.","%s have been counting your ships at %s. They're coming with about %d, in two and a half minutes."],
there=["They're in %s.","They've come through at %s.","Guns at %s. They're here.","They're through the gate at %s.","%s has company."],
held=["%s has held. The people there won't forget it. +%d credits.","%s is still yours. They're ringing every bell they've got. +%d credits.","%s stood. Somebody has already chalked the date on the gate. +%d credits.","They've gone from %s, and they left in a hurry. +%d credits.","%s has held. The canteen is giving away soup. +%d credits.","%s is still lit. That's all anybody there wanted. +%d credits.","They tried %s and thought better of it. +%d credits.","%s has held. They're arguing about what to call the battle. +%d credits.","Every lamp at %s is still on. +%d credits, from the people under them."],
empty=["What's left of them have run for it. %s is empty.","The last of them have gone from %s. They left the kettle on.","%s is empty. You can hear your own engines.","They've given up on %s. Nobody's shooting for the first time in years.","That's the last of them out of %s.","%s is quiet now. There are plates still on the tables."],
relit=["The lamps are lit in %s. Somebody had hidden the kettle.","%s is lit again. They've already got the trams running.","The lamps are back on in %s. People came out to look at them.","%s has its lamps back. A few people cried, and then they started on the windows.","There's light in %s again. You can see it from the gate.","%s is home again. The first thing they did was sweep up."],
shut=["%s has given up. They left the lamps on, and a list of what needs mending.","%s has given up. Somebody has left the keys on the step.","%s has given up. The garrison walked out in a line, with their hats off.","%s has given up. They'd run out of everything but tea.","%s has given up. They say they only stayed because nobody told them to stop."],
seen_watch=["The watch post at %s has seen you.","They've seen you from %s, and lit the beacon.","Somebody awake at the post in %s.","The post at %s has your number."],
seen_word=["Somebody in %s heard you coming.","Word has got to %s.","%s has noticed.","They're ringing the bell in %s."],
help=["Help is coming through to %s, strength %d.","More of them are on their way to %s, strength %d.","They're sending ships to %s, strength %d."],
# ships and the scope
mended=["%s is repaired.","%s is out of dock, and good as new.","%s is mended.","The yard's finished with %s.","%s is patched, painted and ready.","%s is fit to fly again."],
scope=["New signal on the scope.","There's something new on the scope.","A new mark on the scope. Nobody knows what it is yet.","The scope's picked something up.","Something out there wasn't there yesterday. It's on the scope.","One more light on the scope than there was."],
gone=["The distress call has stopped.","The distress call has stopped. Nobody got there.","The channel's gone quiet. Whoever it was, they stopped calling."],
# what the neighbours want it for. after "for"
for_food=["a wedding with four hundred guests","a school that has just opened","the lambing season","a long winter","a new canteen","a harvest that didn't come","a bakery that never shuts"],
for_water=["the public baths","a garden that's having a bad year","a brewery","new orchards","a fountain nobody will admit to ordering","the laundries"],
for_energy=["the night trams","a hospital","a lighthouse","the winter lamps","a theatre with a very large sign","a new ring of streets"],
for_ore=["a bridge","something large they won't describe","a new crucible","the foundation of a tower","a statue","a sea wall, though there isn't a sea"],
for_metal=["new rails","a crane","a bandstand","the roof of a station","forty thousand spoons","a clock tower","a set of gates"],
for_crystal=["the lens of a telescope","a chandelier for the opera","a lens grinder with a deadline","a crown somebody's paid for in advance","signal lamps","a very good pair of spectacles"],
for_circuits=["a telephone exchange","a machine that plays chess","the lifts","a new switchboard","a census","an organ with nine thousand pipes"],
for_hull=["a lifeboat","three freighters","a ship they've been building in secret, badly","a dry dock","the keel of a liner","mending a dome"],
for_ammo=["the night watch","a border they don't talk about","a twenty-one gun salute","somebody's private navy","practice","keeping something in a crater"],
for_glass=["a new dome","the windows of a school","a greenhouse","somebody's conservatory","lamps, thousands of them","a bubble with a crack in it"],
for_parts=["the trams","a mill","a great many sewing machines","lifts that stick","a printing press","the bearings on a very big door"],
for_cloth=["uniforms","sails, though they won't say what for","the circus","curtains for a town hall","coats before the cold comes","a flag nobody has agreed on"],
for_brandy=["a peace conference","medicinal purposes","a retirement","a launch","a birthday that's lasting a week","a toast to somebody they won't name"],
for_instr=["an orchestra","a survey","an observatory","a surgeon","a navigator who's lost hers","a school of music"],
for_engine=["a ferry","a race they mean to win","a liner that's been waiting a year","a fire service","their fastest courier","a ship with somebody's name already on it"],
for_any=["reasons of their own","a collector","a project they're being careful not to describe","an old debt","somebody important","a festival"]}
# good, how the price moves, and why
const NEWS=[
["food",1.9,"Blight in the Halcyon terraces. Food prices are up."],["food",1.6,"A grain ship has gone missing. Food is up until somebody finds it."],["food",1.7,"Three bubbles have opened in a month, and everybody in them wants dinner. Food is dear."],["food",.55,"A record harvest. Nobody can give food away."],["food",.62,"Somebody has planted marrows on every roof in the Combine. Food is very cheap."],
["water",2.0,"An ice hauler was lost with all its cargo. Water is dear."],["water",1.6,"The baths have reopened. Water is up."],["water",1.7,"A main has burst somewhere important. Water's short."],["water",.6,"A comet went by close enough to catch. Water is cheap."],["water",.6,"It's been a wet year in the gardens. Nobody's buying water."],
["energy",1.8,"A reactor is down for repairs. Energy is scarce."],["energy",1.6,"Everybody has put their winter lamps up at once. Energy is dear."],["energy",1.7,"A very large machine has been switched on. Energy is short, and nobody will say what it does."],["energy",.58,"A new reactor has come on early. Energy is going for next to nothing."],["energy",.62,"The night trams aren't running. There's energy to spare."],
["ore",1.9,"The Combine is building something large. They want ore, and they are paying."],["ore",1.6,"A mine has flooded. Ore is up."],["ore",1.7,"Two foundries have relit on the same day. Ore is climbing."],["ore",.6,"Somebody has found a moon made of it. Ore is cheap."],["ore",.62,"The miners have been paid by the ton all month. There's ore everywhere."],
["metal",1.7,"Three yards are bidding for the same steel. Metal is climbing."],["metal",1.6,"New rails for the whole Accord. Metal is up."],["metal",1.6,"A foundry's lost its fire. Metal is dear until they get it back."],["metal",.6,"A breaker's yard has gone bust. Metal is going cheap."],["metal",.6,"They've melted down an old fleet. Metal is cheap, and slightly haunted."],
["crystal",1.8,"Lens makers are buying every crystal they can find."],["crystal",1.6,"Chandeliers are back in fashion. Crystal is dear."],["crystal",1.7,"An observatory has dropped its mirror. Crystal is up."],["crystal",.6,"Chandeliers are out of fashion again. Crystal is cheap."],["crystal",.6,"A new vein, right under somebody's kitchen. Crystal is coming in by the bucket."],
["circuits",1.9,"A circuit works has burned down. Circuits are dear everywhere."],["circuits",1.6,"The exchange is being rewired. Circuits are up."],["circuits",1.7,"Everybody wants one of those chess machines. Circuits are short."],["circuits",.6,"A salvage crew is dumping old circuits on the market."],["circuits",.62,"The chess machines keep winning. People are selling them for parts. Circuits are cheap."],
["hull",1.7,"War talk on the trade lanes. Hull plates are up."],["hull",1.6,"A liner's on the slip. She's eating hull plate."],["hull",1.5,"The rocks have been bad this season. Everybody needs plate."],["hull",.62,"An order for a warship has been cancelled. There's plate going spare."],["hull",.6,"A yard has built the same ship twice by mistake. Hull plate is cheap."],
["ammo",1.9,"Somebody is stockpiling ammunition."],["ammo",1.6,"Raiders on three roads this week. Ammunition is up."],["ammo",1.6,"The Accord has started firing salutes on the hour. Ammunition's short."],["ammo",.55,"A ceasefire somewhere. Ammunition is cheap."],["ammo",.6,"An old fort has cleared its cellars. Ammunition is cheap, if you're careful with it."],
["glass",1.8,"A dome has cracked, and everybody's looking at theirs. Glass is dear."],["glass",1.6,"Greenhouses, all of a sudden. Glass is up."],["glass",1.7,"Hail, of all things. Glass is short."],["glass",.6,"A glassworks has made ten thousand windows the wrong size. Glass is cheap."],["glass",.62,"The new dome's finished and they over-ordered. Glass is going cheap."],
["parts",1.7,"The trams are off the rails in two cities. Machine parts are up."],["parts",1.6,"Somebody has invented a better loom. Machine parts are short."],["parts",1.6,"Every lift in the Combine failed on the same morning. Parts are dear."],["parts",.6,"A factory has closed and sold its stock. Machine parts are cheap."],["parts",.62,"It turns out the old size of bolt was fine. Machine parts are being sold off."],
["cloth",1.7,"The Accord is changing its uniforms. Cloth is up."],["cloth",1.6,"Cold weather, for once. Cloth is dear."],["cloth",1.6,"The circus needs a new tent. It's a very big tent. Cloth is short."],["cloth",.6,"Last year's colour. Cloth is cheap."],["cloth",.62,"They've changed their minds about the uniforms. Cloth is cheap."],
["brandy",1.7,"Two weddings and a funeral, all in the same family. Brandy is up."],["brandy",1.6,"Peace talks. Brandy is very dear."],["brandy",1.6,"The best year in forty, and there wasn't much of it. Brandy is dear."],["brandy",.62,"Peace has broken out and everyone has a headache. Brandy is cheap."],["brandy",.6,"Somebody's cellar has been found, and it goes on for a mile. Brandy is cheap."],
["instr",1.6,"The orchestra's instruments went to the wrong planet. Instruments are dear."],["instr",1.7,"Every navigator wants the new compass. Instruments are short."],["instr",.62,"A survey has been called off. Instruments are going cheap."],["instr",.62,"The orchestra has found its instruments. Now there are two sets."],
["engine",1.6,"There's a race on, and nobody will admit to entering. Engines are dear."],["engine",1.5,"The ferries are being refitted. Engines are up."],["engine",.65,"The race was won by a coal barge. Engines are cheap."],["engine",.62,"A yard's gone quiet with its shelves full. Engines are cheap."]]
# distress: who's calling, what the card says, and what comes of it. t= cr, rel, ship, gun, rp, hands, mood, map, or a good and how many
const CALLS={
freighter={c="a freighter is burning",d="A freighter is burning.",e=[["cr","Crew safe. They insist on paying."],["rel","Crew safe. Their families tell everyone."],["ship","Crew safe. They patch her up and sign on with you."],["gun","Crew safe, and angry. They want a gun deck."]]},
school={c="a school ship has lost her engines",d="A school ship, no engines, and forty children who think it's wonderful.",e=[["mood","All forty safe. They've drawn you a picture. It's of the rescue ship. It has legs."],["rel","All safe. Forty sets of parents have written to thank you, and they've written to everybody else as well."]]},
liner={c="a liner is losing air",d="A liner's losing air. The orchestra is still playing.",e=[["cr","Everybody off, in evening dress. The line pays up, and pays well."],["mood","Everybody off. The orchestra came last, still playing. They've taken rooms by the plaza."]]},
survey={c="a survey ship has flown into something and stuck",d="A survey ship has flown into something she can't describe, and stuck.",e=[["rp","Free, with everything she wrote down while she waited. She'd had time to write a lot."],["map","Free. She's shared her charts, and there's more on them than you had."]]},
prospector={c="a prospector is out of air",d="One prospector, one rock, and about two and a half minutes of air.",e=[["crystal",60,"She's safe, and so is her sack. She won't take no for an answer about the crystal."],["ore",220,"Safe. He's given you the rock. All of it."]]},
fighter={c="a lone pilot is spinning and can't stop",d="A lone pilot, spinning, being very polite about it.",e=[["hands",2,"Stopped, and sick, and very grateful. She'd like to fly for you, once the room stops moving."],["gun","Stopped. He's got a gunship, a grudge and nobody to work for."]]},
hospital={c="a hospital ship has lost her lamps",d="A hospital ship in the dark, in the middle of an operation.",e=[["rel","They finished by your searchlights. The patient's fine. Everybody's heard about it."],["mood","The lamps are back and so's the patient. The surgeon sends her compliments to whoever held the light steady."]]},
smuggler={c="somebody who won't give a name needs a tow",d="Somebody who won't give a name needs a tow. They'd like it kept quiet.",e=[["cr","Towed in, no questions. They left a very fat envelope."],["circuits",40,"Towed in. They were gone by morning, and so was the ship, and they'd forgotten a crate of circuits. On purpose."]]},
miners={c="a mining barge is breaking up",d="A mining barge has caught a rock the wrong way. Nine aboard.",e=[["hands",4,"All nine off. Four of them have had enough of mining, and want to know what else you've got."],["metal",260,"All nine off, and they went back for the metal."]]},
priest={c="a chapel ship is falling into the sun",d="A chapel ship is falling into the sun, slowly. They've started on the last hymn.",e=[["mood","Pulled clear at the last verse. They finished it anyway. You could hear it on every radio."],["rel","Pulled clear. They're saying it was a miracle. Your captain says it was a cable."]]},
circus={c="a circus ship has lost its pilot",d="The circus ship has lost its pilot. The lion's at the wheel. He's doing quite well.",e=[["mood","Everybody safe. There's a free show in the plaza, and the lion takes a bow."],["cr","Everybody safe. They sold out four nights running and gave you the takings."]]},
ice={c="an ice hauler is on fire, which nobody can explain",d="An ice hauler is on fire. They'd like to talk about how later.",e=[["water",240,"Fire's out. They've left you the cargo, now that it's melted."],["rp","Fire's out. The laboratories have asked for a piece of the ice, very quietly."]]},
courier={c="a courier is adrift with a sealed case",d="A courier, adrift, holding on to a sealed case.",e=[["map","Safe, and so's the case. There was a chart in it, and she's let you copy it."],["cr","Safe. The case got there. So did a reward, by return."]]},
family={c="a family's out there in a boat that was never meant for it",d="Two grown-ups, five children and a dog, in a boat that was never meant for this.",e=[["hands",2,"All safe, and staying. The eldest two want to fly. The dog wants to as well."],["mood","All safe. They've been given a flat with a view of the glass, and the dog has been given a hat."]]},
musicians={c="a band's tour ship has run out of fuel",d="A band on tour has run out of fuel, and most of its luck.",e=[["mood","Safe, and playing the plaza tonight. They've written one about you. It isn't very good. Everybody knows it already."],["cr","Safe. They've insisted you take the door money."]]}}

