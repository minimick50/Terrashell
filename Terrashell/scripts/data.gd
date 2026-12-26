class_name Data
const BAR=["cr","food","water","energy","ore","metal","crystal","circuits","hull","ammo","rp"]      # the ones along the top of the screen
const FINE=["glass","parts","cloth","brandy","instr","engine"]
const NATIVE={undead="oil",machines="cogs",swarm="chitin",shard="chime",abyss="pearl",dominion="black"}      # each galaxy has something no other does
static var RES=BAR+FINE
static var K=[]          # everything that takes up room: all but credits and research
static func an(s): return ("an " if s.substr(0,1).to_lower() in "aeiou" else "a ")+s      # an archive, a workshop
static func An(s): return ("An " if s.substr(0,1).to_lower() in "aeiou" else "A ")+s
static func sort_goods():
	RES=[]      # a new list each time: adding two fixed lists gives back the same one, and things pile up in it
	RES.append_array(BAR)
	RES.append_array(FINE)
	for G in GAL: if NATIVE.has(G.theme) and not NATIVE[G.theme] in RES: RES.append(NATIVE[G.theme])
	K=RES.filter(func(k): return not k in ["cr","rp"])
const RNAME={cr="Credits",food="Food",water="Water",energy="Energy",ore="Ore",metal="Metal",crystal="Crystal",circuits="Circuits",hull="Hull plates",ammo="Ammunition",rp="Research",glass="Glass",parts="Machine parts",cloth="Cloth",brandy="Brandy",instr="Instruments",engine="Engines",oil="Lamp oil",cogs="Clockwork",chitin="Chitin",chime="Singing glass",pearl="Deep pearl",black="Blacksteel"}
const RCOL={cr="f2c46d",food="a8cc5a",water="7cc6f0",energy="6fd3ff",ore="b08a70",metal="c3c8d0",crystal="7fa8ff",circuits="6fe0b8",hull="d0b48a",ammo="ff8a5c",rp="c79bff",glass="bfe6e0",parts="c9a26a",cloth="d99ab0",brandy="e0913f",instr="e6d27a",engine="a9b4c4",oil="9fe8b0",cogs="d8b060",chitin="b7c25a",chime="c8a8ff",pearl="bfe0ff",black="e0665a"}
# working mechs, one kind per biome. a bubble takes one at level 3 and a second at level 5
const MECHS={mining=["Digger","Output +10%."],farm=["Reaper","Food +10%, and mood +3."],garden=["Groundskeeper","Mood +6."],ice=["Ice walker","Output +10%."],
	energy=["Linesman","Mends cracked glass by itself, slowly, with no repair crew."],research=["Seeker","Research +10%."],military=["Warden","City guns hit 40% harder and reach further."],
	shipyard=["Rigger","Ships are built here 15% quicker."],foundry=["Smelter","Output +10%."]}
const CITY={
 home={name="Home City",scale=1.0,desc="Markets, reactors and workshops stacked round a sunken plaza. Anchors a cluster of specialists.",cost={cr=420,metal=220,crystal=60,circuits=30,glass=60},out={cr=2.1,ore=0.3,metal=0.44,glass=0.04},use={food=0.12,water=0.12}},
 mining={name="Mining World",scale=.58,desc="Terraced quarry. Supplies the ore that everything else is built from.",cost={cr=90,metal=40,glass=12},out={ore=0.85},use={energy=0.06}},
 foundry={name="Foundry",scale=.66,desc="Smelts ore into metal round an open crucible.",cost={cr=120,metal=45,glass=14},out={metal=1.20},use={ore=0.80,energy=0.12}},
 ice={name="Ice World",scale=.62,desc="Drills a living glacier for water and blue crystal.",cost={cr=110,metal=50,glass=14},out={water=0.45,crystal=0.16},use={energy=0.06}},
 farm={name="Agri World",scale=.58,desc="Glasshouse and terraces. Turns water into food.",cost={cr=90,metal=35,water=15,glass=16},out={food=0.55},use={water=0.2}},
 energy={name="Reactor World",scale=.58,desc="A plasma column that powers the whole network.",cost={cr=130,metal=60,crystal=8,glass=14},out={energy=0.9},use={}},
 garden={name="Garden World",scale=.66,desc="Waterfalls and a domed hall. Wealth, culture and happier cities.",cost={cr=180,metal=60,food=40,water=40,glass=24},out={cr=1.5},use={food=0.15,water=0.1}},
 research={name="Research World",scale=.58,desc="Observatory and labs. Produces research and circuits.",cost={cr=200,metal=80,crystal=30,glass=20},out={rp=0.36,circuits=0.24},use={energy=0.16,crystal=0.06}},
 shipyard={name="Shipyard",scale=.74,desc="Builds warships on the slip and presses hull plate.",cost={cr=260,metal=140,energy=40,glass=22},out={hull=0.42},use={metal=0.26,energy=0.14}},
 military={name="Citadel",scale=.62,desc="Turrets, silos and mech regiments. Raises fleet capacity and defends its neighbours.",cost={cr=240,metal=150,circuits=15,glass=16},out={ammo=0.3},use={metal=0.08,energy=0.1}},
 nemesis={name="Dominion Spire",scale=.75,desc="A conquered stronghold of the Crimson Dominion.",cost={},out={cr=2.4,ammo=0.2,hull=0.1},use={}}}
const SPECIAL=["mining","foundry","ice","farm","energy","garden","research","shipyard","military"]
const SHIP={
 scout={name="Wayfarer",hp=430,sh=270,dmg=15,rng=42,cd=.5,spd=18,turn=1.5,cap=0,cost={}},
 fighter={name="Fighter wing (3)",hp=45,sh=15,dmg=3.2,rng=26,cd=.35,spd=24,turn=2.8,cap=0,cost={cr=60,hull=14,ammo=10},time=10},
 dart={name="Interceptor",desc="Nearly all engine. Hunts fighters, and nothing gets away from it.",hp=170,sh=95,dmg=7.5,rng=30,cd=.3,spd=25,turn=2.6,cap=1,small=1.4,big=.7,cost={cr=170,hull=34,circuits=12,ammo=18},time=18},
 lancer={name="Torpedo boat",desc="Two torpedoes at a time, from a long way back. Wasted on small ships.",hp=270,sh=130,dmg=64,rng=72,cd=4.4,spd=13,turn=1.2,cap=1,small=.35,big=1.35,gates=1,cost={cr=260,hull=52,circuits=18,ammo=60,parts=4},time=26},
 destroyer={name="Destroyer",desc="A wall of small guns. Fires at three things at once and keeps fighters off the others.",hp=880,sh=420,dmg=21,rng=42,cd=.55,spd=11,turn=.95,cap=2,small=1.35,big=.85,gates=1,cost={cr=700,hull=240,circuits=52,ammo=120,parts=14},time=62},
 tender={name="Tender",desc="Mends the rest of the fleet while they fight. Carries no guns.",hp=720,sh=520,dmg=0,rng=0,cd=9,spd=10,turn=1.0,cap=1,cost={cr=620,hull=160,circuits=60,energy=160,parts=12},time=60},
 monitor={name="Monitor",desc="One enormous gun with a very long reach. Slow to turn, slower to run.",hp=1550,sh=520,dmg=330,rng=118,cd=7.2,spd=5.2,turn=.35,cap=3,small=.3,big=1.3,cost={cr=2600,hull=820,circuits=150,ammo=520,parts=50,engine=3},time=140},
 carrier={name="Carrier",desc="Six fighters aboard, and room for more. Stay behind something sturdy.",hp=2700,sh=1700,dmg=20,rng=46,cd=.8,spd=6,turn=.4,cap=4,tech="capital",cost={cr=5200,hull=1600,circuits=420,ammo=500,crystal=260,parts=110,engine=8},time=220},
 barge={name="Rock breaker",desc="Chews whole rocks. Carries four times what a Mining ship can.",hp=900,sh=160,dmg=0,rng=0,cd=9,spd=8,turn=.8,cap=0,cost={cr=620,hull=120,metal=260,parts=10},time=45},
 surveyor={name="Survey ship",desc="Goes out and looks at signals by itself, and sees a long way.",hp=240,sh=160,dmg=0,rng=0,cd=9,spd=15,turn=1.5,cap=0,cost={cr=260,hull=30,circuits=30},time=24},
 corvette={name="Corvette",hp=230,sh=110,dmg=9,rng=36,cd=.6,spd=14,turn=1.5,cap=1,cost={cr=150,hull=42,circuits=8,ammo=20},time=18},
 frigate={name="Frigate",hp=620,sh=300,dmg=19,rng=46,cd=.8,spd=10,turn=.9,cap=2,cost={cr=480,hull=170,circuits=34,ammo=70,parts=8},time=50},
 cruiser={name="Cruiser",hp=1700,sh=900,dmg=42,rng=60,cd=.9,spd=7.5,turn=.5,cap=3,cost={cr=2400,hull=760,circuits=190,ammo=300,crystal=160,parts=36,engine=2},time=130,tech="capital"},
 flagship={name="Flagship",hp=5200,sh=2800,dmg=95,rng=78,cd=.8,spd=5.5,turn=.3,cap=5,cost={cr=9000,hull=2600,circuits=700,ammo=1100,crystal=700,parts=200,engine=16},time=300,tech="flagship"},
 salvager={name="Salvage ship",hp=380,sh=80,dmg=0,rng=0,cd=9,spd=9,turn=1.2,cap=0,cost={cr=170,hull=30,metal=70},time=18},
 core={name="Keeper",hp=1000,sh=0,dmg=10,rng=72,cd=1.5,spd=0,turn=.1,cap=0,cost={cr=0,hull=600,circuits=120}},
 node={name="Lamp",hp=300,sh=0,dmg=0,rng=0,cd=9,spd=0,turn=.1,cap=0,cost={cr=0,hull=90}},
 gun={name="Battery",hp=200,sh=0,dmg=10,rng=64,cd=1.1,spd=0,turn=2,cap=0,cost={cr=0,hull=60}},
 miner={name="Mining ship",hp=320,sh=80,dmg=0,rng=0,cd=9,spd=11,turn=1.3,cap=0,cost={cr=130,hull=18,metal=50},time=14},
 freighter={name="Freighter",hp=260,sh=60,dmg=0,rng=0,cd=9,spd=9,turn=.9,cap=0,cost={cr=180,hull=40,metal=40},time=16},
 hauler={name="Hauler",desc="A freighter with a second spine of cargo. Moves twice as much.",hp=620,sh=160,dmg=0,rng=0,cd=9,spd=8.5,turn=.75,cap=0,cost={cr=900,hull=220,metal=260,circuits=40,parts=14,engine=1},time=40,home=3},
 bulk={name="Bulk carrier",desc="A long train of holds. Moves four times as much, and nobody hurries her.",hp=1500,sh=380,dmg=0,rng=0,cd=9,spd=7.5,turn=.5,cap=0,cost={cr=3200,hull=760,metal=900,circuits=160,parts=40,engine=4},time=90,home=5},
 quarry={name="Quarry ship",desc="Bigger cutters and a bigger hold. Twice what a Mining ship carries.",hp=560,sh=130,dmg=0,rng=0,cd=9,spd=10,turn=1.0,cap=0,cost={cr=340,hull=60,metal=130},time=26,home=2}}
const CIV=["freighter","miner","salvager","barge","surveyor","hauler","bulk","quarry"]
const FREIGHT={freighter=1,hauler=2,bulk=4}   # how much each carries
const MINERS=["miner","quarry","barge"]
const WAY=[22.0,30.0,42.0]       # the Wayfarer's three hulls
const WAYK=[1.0,4.5,17.0]         # hull and shields: a grown Wayfarer is worth one and a half flagships
const WAYKD=[1.0,2.5,6.5]         # damage
const WAYN=["Wayfarer","Wayfarer, rebuilt","Wayfarer, crowned"]
const WAYC=[{},{cr=3200,hull=900,circuits=220,crystal=160},{cr=24000,hull=6200,circuits=1500,crystal=1200}]
const WAYH=[0,3,5]                # home city level each Wayfarer form needs
const WAYD=[1,3,5]                # Terrashells she can carry in each form
# a small bubble grown aboard the Wayfarer. each gives her something real, and the city kind has to be yours already
const WDOME={
	farm={n="Glasshouse",d="Her crew eat fresh. The hull mends itself slowly, even in a fight.",fx={mend=.004}},
	garden={n="Garden",d="Her people are happy aboard. Crew learn twice as fast, and every ship near her fights a little better.",fx={xp=1.0,aura=.04}},
	energy={n="Reactor",d="A second heart. Shields are stronger and come back quicker.",fx={cap=.25,regen=.6}},
	research={n="Observatory",d="She sees further, and her special is ready sooner.",fx={sense=.4,spec=.25}},
	military={n="Battery",d="Gunners live aboard. She hits harder.",fx={dmg=.18}},
	shipyard={n="Dry dock",d="Out of a fight she repairs herself quickly, and mends the ships near her.",fx={dock=.012,heal=.005}},
	foundry={n="Forge",d="Thicker plates, poured aboard.",fx={hull=.22}},
	mining={n="Assay",d="Mining by hand yields twice as much, and she carries more.",fx={mine=1.0}},
	ice={n="Coolant",d="Her engines run cold and hard. Quicker, and she turns better.",fx={speed=.12,turn=.15}}}
const WDC={cr=600,metal=260,crystal=60}
const SHOTS={fighter=1,scout=2,dart=2,corvette=1,lancer=2,frigate=2,destroyer=3,monitor=1,cruiser=3,carrier=2,flagship=4}
const DRESS={corvette=1.0,dart=.85,lancer=.9}
const LEN={dart=7.0,lancer=11.0,destroyer=18.0,tender=16.0,monitor=22.0,carrier=34.0,barge=18.0,surveyor=11.0,salvager=10.0,core=30.0,node=7.0,gun=6.0,miner=8.0,fighter=3.2,scout=22.0,corvette=8.0,frigate=14.0,cruiser=24.0,flagship=40.0,freighter=12.0,hauler=17.4,bulk=24.6,quarry=10.8}
const SS=.5
const SP=2.6    # how far apart everything in an area is
const BS=2.4    # how far apart bubbles are
const SPV=1.7   # ships move this much quicker to cover it
const FORMS=["farm","garden","energy","research","military","mining","shipyard","foundry","ice"]   # kinds with a second design
# research projects. "reach" is how many galaxies in you must be; "theme" ties it to one galaxy's enemy, and opens when you get there
static var TECH=_tech()
static func _tech()->Dictionary:
	var T={
	 mark2={name="Mark II works",desc="Your Shipyards can make Mark II parts.",cost=110},
	 mark3={name="Mark III works",desc="Your Shipyards can make Mark III parts.",cost=800,need="mark2"},
	 mark4={name="Mark IV works",desc="Your Shipyards can make Mark IV parts.",cost=3200,need="mark3",reach=1},
	 mark5={name="Mark V works",desc="Your Shipyards can make Mark V parts. Anything better has to be found.",cost=8500,need="mark4",reach=2},
	 capital={name="Capital hulls",desc="Your yards can lay down cruisers.",cost=150,when=[0,8]},
	 flagship={name="Flagship doctrine",desc="Your yards can lay down flagships, and the fleet gets two more berths.",cost=380,need="capital"},
	 market_halls={name="Market halls",desc="Cities can build a Market hall: credits, and a happier street.",cost=90,when=[0,3],bld="market"},
	 laboratories={name="Laboratories",desc="Cities can build a Laboratory: research from any bubble.",cost=160,when=[0,4],bld="lab"},
	 greenhouses={name="Greenhouses",desc="Cities can build a Greenhouse: food, water and somewhere green to sit.",cost=220,when=[0,5],bld="greenhouse"},
	 bathhouses={name="Bathhouses",desc="Cities can build a Bathhouse: a warm pool, happier people and quicker repairs.",cost=300,when=[0,7],bld="bathhouse"},
	 observatories={name="Observatories",desc="Cities can build an Observatory: research, and faster surveys everywhere.",cost=560,reach=1,bld="observatory"},
	 theatres={name="Theatres",desc="Cities can build a Theatre: credits, and a night out.",cost=760,reach=1,bld="theatre"},
	 refineries={name="Refineries",desc="Cities can build a Refinery: metal and circuits from scrap.",cost=420,reach=1,bld="refinery"},
	 reactor_cores={name="Reactor cores",desc="Cities can build a Reactor core: energy, and the city runs on less.",cost=650,reach=1,bld="reactor"},
	 chapels={name="Chapels",desc="Cities can build a Chapel: much happier people, and glass that holds.",cost=900,reach=2,bld="chapel"},
	 archives={name="Archives",desc="Cities can build an Archive: research, and crews who learn faster.",cost=1400,reach=2,bld="archive"},
	 orbital_docks={name="Orbital docks",desc="Any planet you hold can take an Orbital dock: a berth, and faster repairs.",cost=600,reach=1,fac="dock"},
	 planet_guns={name="Planet guns",desc="Any planet you hold can take Planet guns: harder-hitting bubbles everywhere.",cost=1200,reach=2,fac="guns"},
	 trade_stations={name="Trade stations",desc="Any planet you hold can take a Trade station: credits, all day.",cost=2200,reach=3,fac="trade"},
	 signal_books={name="Captured signal books",desc="They were writing everything down. Everything. Sensors see 12% further, and raids come less often.",cost=1100,lords=1,late=true,fx={sensor=.12,calm=.10},mat={metal=300}},
	 riveted_keels={name="Riveted keels",desc="Their shipwrights had a trick with hot rivets and no sense of humour. Hulls are 6% stronger.",cost=2400,lords=1,late=true,fx={hull=.06},mat={metal=900,hull=60}},
	 night_shift={name="The night shift",desc="There's no night out here, so somebody had to decide when it was. Everything your cities make +5%.",cost=5200,lords=2,late=true,fx={out=.05},mat={metal=1200,glass=250}},
	 proving_grounds={name="Proving grounds",desc="A captain's old gunnery range, still set up, with his face on the target. Ships hit 6% harder.",cost=8200,lords=2,need="riveted_keels",late=true,fx={dmg=.06},mat={ammo=250,metal=1600}},
	 long_cellars={name="Long cellars",desc="They'd been stealing for forty years and never thrown anything out. Room for 15% more of everything at home.",cost=13000,lords=3,late=true,fx={room=.15},mat={metal=2600,glass=500}},
	 captains_charts={name="The captains' charts",desc="Four charts of the same sky, and none of them agree. Between them they're right. Room for four more warships, and all of them 6% faster.",cost=21000,lords=4,need="signal_books",late=true,fx={cap=4,speed=.06},mat={glass=900,hull=300}},
	 two_ways={name="Double track",desc="One line out and one line back, and nobody waits in a siding singing. Supply lines carry a fifth more.",cost=46000,lords=5,late=true,fx={haul=.20},mat={metal=6000,parts=300}},
	 tempered={name="Tempered panes",desc="Heated, cooled, and hit with a hammer by a man named Osric. Your bubbles are 12% stronger and ships' shields 5%.",cost=70000,lords=6,late=true,fx={cityhp=.12,shield=.05},mat={glass=3500,crystal=2500}},
	 slip_foremen={name="Slip foremen",desc="Somebody whose whole job is knowing where the spanner is. Shipyards work a fifth faster.",cost=105000,lords=7,late=true,fx={yard=.20},mat={parts=1500,metal=9000}},
	 weights={name="Common weights",desc="A pound is a pound now, from the Ember Reach outward. Two people have resigned over it. Credits +5%, and the empire costs 8% less to run.",cost=150000,lords=8,late=true,fx={r_cr=.05,books=-.08},mat={parts=2500,cloth=1500}},
	 gauge={name="Standard gauge",desc="Every track, dock and crate the same width, from here to the far galaxies. Supply lines carry a third more.",cost=420000,reach=3,late=true,fx={haul=.35},mat={metal=9000,parts=2500}},
	 cold_stores={name="Cold stores",desc="Insulated sheds in every place you hold. They keep half as much again before anybody has to stop work.",cost=300000,reach=3,late=true,fx={shed=.5},mat={glass=5000,metal=6000}},
	 reckoners={name="Reckoning engines",desc="Brass, gears and punched cards, one in every counting house. The empire costs 15% less to run.",cost=700000,reach=3,late=true,fx={books=-.15},mat={instr=1200,parts=3000}},
	 long_slips={name="Long slips",desc="Slipways you can build two hulls on, end to end. Shipyards work 30% faster and press 15% more plate.",cost=900000,reach=3,late=true,fx={yard=.3,r_hull=.15},mat={metal=14000,engine=150}},
	 through_trains={name="Through trains",desc="They don't stop at every place on the way any more. Supply lines carry half as much again.",cost=1900000,reach=4,need="gauge",late=true,fx={haul=.5},mat={engine=900,parts=9000}},
	 streets_up={name="Streets in the air",desc="Build up, not out, and use the same crane twice. Cities cost 15% less to grow.",cost=2300000,reach=4,late=true,fx={up=-.15},mat={metal=30000,glass=20000}},
	 thick_glass={name="Annealed glass",desc="Cooled over a month, in the dark. Your bubbles are a quarter stronger.",cost=1700000,reach=4,need="cold_stores",late=true,fx={cityhp=.25},mat={glass=30000,crystal=20000}},
	 clockwork_fleet={name="The clockwork fleet",desc="Every ship knows what every other is about to do. Room for ten more, and 6% more damage from all of them.",cost=3200000,reach=4,need="long_slips",late=true,fx={cap=10,dmg=.06},mat={instr=4000,engine=1200}},
	 quiet_machines={name="Quiet machines",desc="They use less and nobody minds living next to them. Everything your cities run on goes 15% further.",cost=2800000,reach=4,need="reckoners",late=true,fx={use=-.15,mood=3},mat={parts=14000,instr=2500}},
	 empty_chair={name="What the Throne knew",desc="It was never magic. It was notes, thousands of years of them. Everything your cities make +8%, and ships hit 8% harder.",cost=6000000,won=true,late=true,fx={out=.08,dmg=.08},mat={instr=8000,brandy=12000}},
	 last_lamps={name="Lamps that never go out",desc="No oil, no wick, no keeper. Ships and bubbles are 10% stronger, and raiders think twice about anything lit by one.",cost=8000000,won=true,late=true,fx={hull=.10,cityhp=.10,calm=.15},mat={crystal=60000,engine=2500}}}
	const TUR={battery=["Gun batteries","A second gun under the glass, heavier than the first.",80],lantern=["Lantern batteries","Burning lamps the dead won't come near. Double damage on the dead, and what it kills stays down.",1800],arc=["Arc lances","Lightning that jumps from ship to ship and goes straight through shields.",1800],flak=["Flak blooms","Bursts that hit four ships at once. Made for crowds.",1800],prism=["Prism arrays","A thin beam that reaches twice as far as any other bubble gun, and hits hard.",1800],depth=["Depth guns","Slow, heavy shells. Raids on a place with one come less often.",1800],spire=["Spire batteries","Dominion guns, turned round. Long reach, and they hit like a hammer.",5000]}
	for th in THEMES:
		var tu=THEMES[th].turret
		T["turret_"+tu]={name=TUR[tu][0],desc="Cities can build a %s. %s"%[TUR[tu][0].trim_suffix("s").to_lower().capitalize() if tu!="battery" else "Gun battery",TUR[tu][1]],cost=TUR[tu][2],theme=th,bld=tu}
		for q in THEMES[th].learn: T[q[0]]={name=q[1],desc=q[2],cost=q[4],theme=th,fx=q[3]}
	return T
const CREW={
 iona={name="Iona",role="Adventurous, impulsive pilot",fx="The ship you fly is 4% quicker for each rank."},
 mara={name="Mara",role="Practical, exacting engineer",fx="Repairs go 6% faster for each rank."},
 rusk={name="Rusk",role="Charming opportunist and trader",fx="Prices 1% better and trade income 4% higher for each rank."},
 voss={name="Voss",role="Disgraced commander",fx="Ships hit 2% harder for each rank, and every second rank finds a berth."},
 nyra={name="Nyra",role="Secretive salvager",fx="10% more salvage for each rank."},
 orin={name="Orin",role="Eccentric scientist",fx="Research Worlds make 3% more for each rank."}}
const PRICE={food=3.0,water=2.5,energy=2.5,ore=2.0,metal=4.0,crystal=9.0,circuits=14.0,hull=9.0,ammo=5.0,glass=6.0,parts=13.0,cloth=7.0,brandy=12.0,instr=36.0,engine=80.0,oil=22.0,cogs=22.0,chitin=22.0,chime=22.0,pearl=22.0,black=26.0}

# ---- the areas and how they connect. Beating an area unseals the wormholes to everything in "to".
const DIFF=["","Easy","Medium","Medium","Hard","Hard","Deadly"]
const DCOL=["","8fd07a","e8c05a","e8a050","ff7a50","ff5a45","ff3a5c"]
const NEED=["","","array1","array2","array3","array4","array4"]
# ships waiting in each tier: fighters, corvettes, frigates, cruisers, flagships
# fleet strength that won simulated battles with some ships to spare
const REC=[0,2600,8000,20000,32000,65000,110000]
const PAY=[0.0,1.0,1.2,1.4,1.7,2.1,2.6]
const COST=[0.0,1.0,1.65,2.6,4.2,7.2,11.0]
const BASE=[
 {name="Emberhold Reach",t=1,x=1.5,to=[1,2,3],foe="Ashjaw Raiders",rule="Home. A quiet corner with a raider problem.",mul={},planet=2,at=[1,-1],sun=[1.0,.28,.05,1.0,.78,.42],neb=[.016,.024,.045],hot=[.42,.055,.045]},
 {name="The Frost Shelf",t=2,x=0,to=[4,5],foe="Palewind Corsairs",rule="Ice everywhere. Water and crystal +60%, food -30%.",mul={water=1.6,crystal=1.6,food=.7},planet=6,at=[1,-1],sun=[.25,.5,1.0,.8,.93,1.0],neb=[.012,.040,.062],hot=[.05,.22,.34]},
 {name="The Rust Belt",t=2,x=1.5,to=[5,6],foe="Scrap Barons",rule="A graveyard of ships. Ore and metal +50%, and far more wrecks to salvage.",mul={ore=1.5,metal=1.5},wreck=5,planet=3,at=[1,-1],sun=[.9,.16,.03,1.0,.5,.22],neb=[.040,.022,.012],hot=[.42,.15,.04]},
 {name="Verdant Drift",t=2,x=3,to=[6,7],foe="Thornwake Clans",rule="Warm and wild. Food and credits +40%, and more dead worlds to restore.",mul={food=1.4,cr=1.4},worlds=3,planet=1,at=[1,-1],sun=[.95,.6,.12,1.0,.95,.6],neb=[.012,.038,.024],hot=[.12,.30,.10]},
 {name="Glasswake",t=3,x=0,to=[8],foe="The Shardborn",rule="Broken bubbles as far as you can see. Crystal and research +60%.",mul={crystal=1.6,rp=1.6},planet=5,at=[2,3],sun=[.45,.3,1.0,.85,.8,1.0],neb=[.030,.024,.062],hot=[.26,.12,.42]},
 {name="The Long Quiet",t=3,x=1,to=[8,9],foe="Hollow Fleet",rule="Nobody answers. Signals are rich here, but output is 15% lower.",mul={all=.85},rich=1.8,planet=6,at=[2,5],sun=[.4,.4,.5,.85,.88,1.0],neb=[.012,.013,.019],hot=[.08,.09,.14]},
 {name="Forge Nebula",t=3,x=2,to=[9,10],foe="Furnace Lords",clouds=2,rule="Burning gas. Energy and hull plates +60%.",mul={energy=1.6,hull=1.6},planet=0,at=[2,6],sun=[1.0,.2,.02,1.0,.7,.3],neb=[.062,.024,.010],hot=[.62,.20,.05]},
 {name="Saint's Orchard",t=3,x=3,to=[10],foe="The Penitents",rule="Holy ground to somebody. Cities are happier and credits +50%.",mul={cr=1.5},mood=12,planet=2,at=[2,7],sun=[1.0,.65,.2,1.0,.95,.75],neb=[.038,.028,.030],hot=[.38,.22,.20]},
 {name="Colossus Deep",t=4,x=.5,to=[11],foe="The Undertow",rule="Another galaxy, in the shadow of a giant. Energy +80%.",mul={energy=1.8},planet=4,at=[3,0],sun=[1.0,.4,.1,1.0,.8,.5],neb=[.034,.020,.034],hot=[.40,.10,.10]},
 {name="The Shipwreck Sea",t=4,x=1.5,to=[11,12],foe="The Grave Robbers",rule="The last great battle happened here. Wrecks everywhere, some of them large.",mul={hull=1.5},wreck=8,planet=3,at=[3,1],sun=[.7,.5,.4,1.0,.85,.7],neb=[.020,.028,.034],hot=[.30,.10,.06]},
 {name="Lantern Cluster",t=4,x=2.5,to=[12],foe="The Moth Cartel",stars=90,rule="A thousand young stars. Research and credits +60%.",mul={rp=1.6,cr=1.6},planet=5,at=[3,3],sun=[.9,.5,1.0,1.0,.9,1.0],neb=[.052,.026,.056],hot=[.45,.15,.40]},
 {name="The Cold Mirror",t=5,x=1,to=[13],foe="The Other Raiders",rule="A place you'd swear you've been before, the wrong way round. Everything costs 20% less.",mul={},cheap=.8,planet=2,at=[4,0],sun=[.2,.8,.9,.8,1.0,1.0],neb=[.010,.048,.048],hot=[.05,.36,.34]},
 {name="The Iron Age",t=5,x=2,to=[13],foe="The Rustbound",rule="Nobody here ever stopped building. Metal, hull and ammunition +80%.",mul={metal=1.8,hull=1.8,ammo=1.8},planet=0,at=[4,1],sun=[1.0,.35,.12,1.0,.65,.35],neb=[.048,.030,.018],hot=[.50,.20,.08]},
 {name="The Crimson Throne",t=6,x=1.5,to=[],foe="The Red Deserters",rule="Where the red light comes from.",mul={},planet=4,at=[4,2],sun=[1.0,.04,.03,1.0,.32,.2],neb=[.062,.008,.012],hot=[.90,.06,.06]}]

const DEP={ore="Ore asteroid",metal="Metal-rich asteroid",crystal="Crystal cluster",water="Ice body",energy="Plasma geode"}
# scenery: mesh, how many, smallest and largest scale, light level
const LAND=[[],[["berg",11,.8,3.2,.75]],[["hulk",6,1.0,1.9,.45]],[["isle",10,.9,2.8,.8]],[["shard",11,.8,2.6,.7]],[["shard",5,.9,2.4,.7]],[["scaffold",1,1.2,1.2,.5],["hulk",2,.8,1.1,.5]],[["halo",4,.7,2.0,.8],["isle",4,.8,1.6,.7]],[["hulk",4,.8,1.6,.5],["halo",1,2.4,2.4,.4]],[["hulk",14,.6,2.4,.5]],[["shard",3,.8,1.4,.7],["isle",3,.8,1.6,.8]],[["berg",6,.8,2.4,.8],["halo",2,1.0,1.9,.7]],[["scaffold",3,.8,1.6,.6],["hulk",2,.8,1.2,.5]],[["monolith",9,.8,2.8,.5],["hulk",4,.9,1.5,.45]]]

# the first four places share one star, so you can see one from another
const SLOT=[Vector3(0,0,0),Vector3(2990,180,-1820),Vector3(-650,-260,3510),Vector3(-3330,180,-940)]
# what each place is for. kinds: what can be built there. the great work is one of a kind and felt everywhere
const PLACE={
	1:{kinds=["ice","research","energy","mining"],nm="The Deep Well",d="Water and crystal +30% everywhere, and shields hold 8% more.",fx={r_water=.30,r_crystal=.30,shield=.08},cost={cr=500,metal=420,energy=160},mesh="p_bigring_0",sc=2.2},
	2:{kinds=["mining","foundry","energy","military","shipyard"],nm="The Breakers' Yard",d="Salvage +30%. Your yards can build Monitors and Rock breakers.",fx={salvage=.30},hulls=["monitor","barge"],cost={cr=450,metal=520,hull=120},mesh="scaffold_1",sc=.35},
	3:{kinds=["farm","garden","ice","research"],nm="The Orchard Ring",d="Food +30% and every city happier. Your yards can build Tenders.",fx={r_food=.30,mood=6},hulls=["tender"],cost={cr=600,metal=360,food=200},mesh="p_bigring_0",sc=2.6},
	4:{kinds=["research","ice","garden","energy"],nm="The Shard Lens",d="Research +15% everywhere, and better parts from the workshop.",fx={r_rp=.15,craft=.06},cost={cr=700,crystal=260,metal=400},mesh="shard_0",sc=1.3},
	5:{kinds=["research","military","energy","garden"],nm="The Listening Post",d="Your sensors reach half as far again, and surveys are quicker.",fx={sensor=.5,survey=.35},cost={cr=700,circuits=160,metal=420},mesh="monolith_0",sc=1.3},
	6:{kinds=["foundry","shipyard","energy","mining","military"],nm="The Great Forge",d="Hull plates +30%. Your yards can build Flagships and Carriers.",fx={r_hull=.30},hulls=["flagship","carrier"],cost={cr=900,metal=900,hull=260},mesh="halo_0",sc=1.0},
	7:{kinds=["garden","farm","research","foundry"],nm="The Pilgrims' Market",d="Credits +18% everywhere.",fx={r_cr=.18},cost={cr=900,food=360,metal=420},mesh="p_bigring_0",sc=2.8},
	8:{kinds=["energy","mining","shipyard","military","research"],nm="The Tide Engine",d="Energy +40% everywhere, and every ship 6% quicker.",fx={r_energy=.40,speed=.06},cost={cr=1000,metal=900,crystal=240},mesh="halo_0",sc=1.2},
	9:{kinds=["shipyard","mining","military","foundry","energy"],nm="The Bone Dock",d="Every hull 10% stronger, and repairs 25% faster.",fx={hull=.10,repair=.25},cost={cr=1000,hull=420,metal=800},mesh="scaffold_1",sc=.4},
	10:{kinds=["research","garden","energy","ice"],nm="The Star Choir",d="Research +20% everywhere, and one more expedition at a time.",fx={r_rp=.20,trips=1},cost={cr=1200,crystal=380,circuits=200},mesh="p_bigring_0",sc=3.0},
	11:{kinds=["mining","foundry","energy","ice","farm","research","garden","shipyard","military"],nm="The Second Emberhold",d="Every upgrade costs 10% less.",fx={up=-.10},cost={cr=1400,metal=1100,crystal=300},mesh="halo_0",sc=1.1},
	12:{kinds=["foundry","shipyard","military","mining","energy"],nm="The Endless Line",d="Guns hit 10% harder, and two more berths.",fx={dmg=.10,cap=2},cost={cr=1500,metal=1500,hull=500},mesh="scaffold_1",sc=.45},
	13:{kinds=["garden","research","energy","mining","military"],nm="",d="",fx={},cost={}}}

# what each raider band flies. the more often it is written, the more often you see it
const BAND=[["fighter","fighter","corvette"],["fighter","dart","corvette"],["fighter","lancer","corvette","corvette"],["dart","dart","fighter","corvette"],["dart","lancer","corvette"],["lancer","corvette","destroyer"],["fighter","corvette","lancer","frigate"],["dart","corvette","destroyer"],["corvette","frigate","destroyer","dart"],["lancer","frigate","corvette","destroyer"],["dart","dart","frigate","lancer"],["frigate","destroyer","corvette","monitor"],["monitor","frigate","lancer","destroyer"],["destroyer","frigate","dart","cruiser"]]

# ---- galaxies. one game crosses five of them, each with its own enemy, look and things to learn.
# finish one by holding every place in it, then beat what guards the way out.
const THEMES={
	raiders={who="Raiders",names=["The Ember Reach"],foes=["Ashjaw Raiders","Palewind Corsairs","Scrap Barons","Thornwake Clans"],col="e8a050",paint="",glow=[1.0,.45,.15],
		quirk="Ordinary raiders. They want what you have, and they're not clever about it.",boss="cantor",turret="battery",
		planets=["Cinder","Verdance","Rustmoor","Colossus","Halo","Lull"],sky=[0,0,0],
		learn=[["salvage_rights","Salvage rights","Every wreck in your space is yours by law. Salvage +12%.",{salvage=.12},90],["militia","The militia","Every bubble keeps a few guns. Bubble guns +12%.",{cityguns=.12},140]]},
	undead={who="The Dead",names=["The Ossuary","Gravelight","The Pale Choir"],foes=["The Hollow Host","The Unburied","The Lantern Dead","The Long Watch"],col="9fe8b0",paint="c9d4b4",glow=[.4,1.0,.55],
		quirk="Their dead don't stay dead. A wrecked ship of theirs can rise again at half strength.",boss="cathedral",turret="lantern",
		planets=["Pyre","Mourning","Gravemoor","The Shroud","Bonering","Stillwater"],sky=[.01,.03,.015],
		learn=[["grave_salt","Grave salt","Rounds packed with salt. What you shoot stays down. Ship damage +5%, salvage +8%.",{dmg=.05,salvage=.08},2600],["bone_yards","Bone yards","Their hulls make good plate once you've burned them clean. Hull plates +10%.",{r_hull=.10},3400]]},
	machines={who="The Machines",names=["The Clockwork Deep","Iron Meridian","The Winding Room"],foes=["The Engine Legion","The Rustbound","The Calculators","The Iron Choir"],col="ff7a5a",paint="8f969e",glow=[1.0,.2,.12],
		quirk="Heavy armour. Their ships take 40% more to bring down, but they're slow to turn and slow to fly.",boss="rib",turret="arc",
		planets=["Crucible","Copse Seven","Ironfield","Dynamo","Gearwheel","Coldstore"],sky=[.03,.012,.008],
		learn=[["servos","Captured servos","Their joints, in your machines. Everything is made 5% faster.",{out=.05},2600],["reactive_plate","Reactive plating","Plate that hits back when it's hit. Ship hulls +6%.",{hull=.06},3400]]},
	swarm={who="The Swarm",names=["The Hive Tide","The Brood Drift","Chitin Reach"],foes=["The Brood","The Hungry","The Mother's Own","The Chittering"],col="e8c040",paint="b08f40",glow=[1.0,.8,.15],
		quirk="Twice as many of them, each about half as strong. Crowds, not fleets.",boss="choir",turret="flak",
		planets=["Kiln","Mothergreen","Husk","Broodheart","The Comb","Frostnest"],sky=[.025,.02,.004],
		learn=[["brood_harvest","Brood harvest","What they grow, you can eat. Food +10%, water +5%.",{r_food=.10,r_water=.05},2600],["swarm_drill","Swarm drill","Fly like they do. Ship speed +6%, and small ships hit 8% harder.",{speed=.06,d_small=.08},3400]]},
	shard={who="The Shardborn",names=["The Shattered Lens","Glass Deep","The Refraction"],foes=["The Shardborn","The Prism Court","The Lensmen","The Bright Ones"],col="b48cff",paint="a596e0",glow=[.7,.5,1.0],
		quirk="Crystal shields. Every one of them carries a heavy shield that grows back.",boss="mirror",turret="prism",
		planets=["Glassfire","Prismwood","Facet","Lumen","The Lens","Rime"],sky=[.02,.012,.035],
		learn=[["lens_grinding","Lens grinding","Their glass, ground the right way. Research +8%, crystal +6%.",{r_rp=.08,r_crystal=.06},2600],["refraction","Refractive shields","Shields that bend a hit round the hull. Ship shields +8%.",{shield=.08},3400]]},
	abyss={who="The Deep",names=["The Deep Black","Fathom","The Undertow Reach"],foes=["The Undertow","The Drowned Fleet","The Deep Ones","The Lightless"],col="4ad8e0",paint="2f5468",glow=[.2,.9,1.0],
		quirk="They come out of the dark. Their ships hit 25% harder, and you see them later.",boss="unheard",turret="depth",
		planets=["Vent","Kelpworld","Wreckbed","Leviathan","Maelstrom","The Trench"],sky=[.004,.02,.035],
		learn=[["pressure_hulls","Pressure hulls","Built for the deep. Ship hulls +5%, bubbles 10% stronger.",{hull=.05,cityhp=.10},2600],["sonar","Sonar nets","Listen instead of look. Sensors +25%, surveys 15% faster.",{sensor=.25,survey=.15},3400]]},
	dominion={who="The Crimson Dominion",names=["The Crimson Dominion"],foes=["The Red Deserters","The Crimson Guard","The Throne's Own"],col="ff4a3a",paint="",glow=[1.0,.15,.1],
		quirk="Their home ground. Everything they have, and the Throne at the end of it.",boss="throne",turret="spire",
		planets=["Brand","Redfield","Forge Rex","The Crimson Eye","The Crown","Exile"],sky=[.04,.004,.006],
		learn=[["turncoats","Turncoat crews","Some of them would rather fly for you. Two more berths.",{cap=2},6000],["red_forges","The red forges","Their furnaces, your plate. Hull plates +10%, ship damage +4%.",{r_hull=.10,dmg=.04},7500]]}}
const POOL=["undead","machines","swarm","shard","abyss"]
const GKINDS=["lock","mirror","choir","rib","unheard","cathedral","cantor"]
static var GAL=[]
static var GATE={}
static var gseed=-1
# ---- the frontier: the places between the strongholds. what each kind of ground is good for, and what can be built on it
const GROUND={
	ore={rule="Rich rock, right through. Ore +80%.",mul={ore=1.8},kinds=["mining","foundry","energy","military"],planet=3},
	ice={rule="Old ice. Water +70% and crystal +20%.",mul={water=1.7,crystal=1.2},kinds=["ice","farm","research","energy"],planet=6},
	glow={rule="The dust burns here. Energy +80%.",mul={energy=1.8},kinds=["energy","research","shipyard","foundry"],planet=0},
	soil={rule="Good soil, and nobody knows how it got here. Food +80%.",mul={food=1.8},kinds=["farm","ice","garden","energy"],planet=1},
	shard={rule="Everything rings. Crystal +90%.",mul={crystal=1.9},kinds=["ice","research","energy","garden"],planet=5},
	scrap={rule="A breaker's field. Metal +50%, and a great many wrecks.",mul={metal=1.5},wreck=4,kinds=["foundry","mining","shipyard","energy"],planet=3},
	cross={rule="Everybody passes through. Credits +60%.",mul={cr=1.6},kinds=["garden","military","shipyard","farm"],planet=2},
	fort={rule="Somebody dug in here once. Ammunition and hull plates +60%.",mul={ammo=1.6,hull=1.6},kinds=["military","shipyard","energy","foundry"],planet=4},
	quiet={rule="You can hear yourself think. Research +70%.",mul={rp=1.7},kinds=["research","garden","energy","ice"],planet=6},
	storm={rule="It never stops. Energy +120%, everything else 10% slower.",mul={energy=2.4,all=.9},clouds=3,kinds=["energy","research","mining","military"],planet=0}}
const NAME1=["Tallow","Cinder","Pewter","Lantern","Hollow","Saltwind","Marrow","Quill","Ember","Thimble","Gantry","Candle","Bellows","Copper","Kestrel","Rook","Anvil","Harrow","Wick","Soot","Brine","Gallow","Tinker","Velvet","Moth","Plumb","Needle","Grist","Flint","Ledger","Sexton","Barrow","Cobble","Drover","Fettle","Garnet","Heron","Inkwell","Jackdaw","Kettle","Linnet","Mallow","Nettle","Osier","Pepper","Rushlight","Sable","Tansy","Umber","Whistle","Yarrow","Bramble","Clinker","Dapple","Fallow","Gimlet","Hasp","Larder","Mortar","Oriel"]
const NAME2=["Reach","Shoal","Hollow","Cross","Stair","Narrows","Landing","Gap","Deep","Watch","Field","Rest","Shelf","Moor","Sound","Drift","Steps","Bank"]
const NAME3=["ford","wick","stead","haven","gate","holm","bury","ham"]
const WILDS=[10,11,11,11,11]      # how many frontier places each galaxy has
const WILDS_WAR=[10,21,27,31,35]      # and on maps made from 8.7 on
const WILDS_WIDE=[20,33,27,31,35]      # and from 9.6 on, when the first two galaxies were made half as large again
const NAME1B=["Aster","Bobbin","Cassock","Dovetail","Eddy","Foxglove","Gudgeon","Hawser","Isinglass","Juniper","Knapweed","Lodestar","Mullion","Nutmeg","Oxbow","Pumice","Quoin","Rowan","Shuttle","Teasel","Undercroft","Verdigris","Windlass","Yeoman","Almanac","Brindle","Cresset","Damson","Escapement","Furlong","Gossamer","Hobnail","Ironwort","Kiln","Lacquer","Mizzen","Nightjar","Orchard","Pilchard","Quarry","Ratline","Sorrel","Tamarisk","Vellum","Wherry","Bulwark","Capstan","Dimity","Elder","Fallstaff","Girder","Halyard","Jetsam","Lichen","Magpie","Pennant","Rampion","Sedge","Turnstile","Withy","Axle","Bracken","Corbel","Driftwood"]
const NAME1C=["Alder","Bracket","Chantry","Elbow","Fennel","Hollin","Inkcap","Jetty","Kerbstone","Parish","Rennet","Scullery","Thatch","Vestry","Wicket","Aglet","Dimple","Gannet","Mattock","Bodkin","Quillet","Umbel","Samphire","Thimblerig","Pinafore","Larkspur","Trivet","Porridge","Mangle","Pippin"]      # and the longer beginning needs more of them
const WILDS_FAR=[20,33,39,46,51]      # and from 10.1 on, when the last three were as well
const NAME1D=["Bannister","Bellwether","Bittern","Burdock","Calico","Candlewick","Caraway","Chandler","Cinnamon","Clapper","Coracle","Cowslip","Curlew","Doorstep","Dormouse","Farthing","Feverfew","Gaslight","Gooseberry","Haberdash","Hatpin","Hedgerow","Hollyhock","Jamjar","Kipper","Lamplight","Lantana","Marigold","Medlar","Mothball","Oatmeal","Paraffin","Parsnip","Periwinkle","Pewit","Ploughshare","Quince","Rigmarole","Saffron","Sixpence","Snuffbox","Sparrow","Spindle","Tallyman","Teacup","Thistle","Tollgate","Turnpike","Wainscot","Woodbine"]
static var big=false
static var wide=false          # maps made from 9.6 on: four captains in the first galaxy, and five or six lords in the second
static var far=false           # maps made from 10.1 on: the last three galaxies half as large again
static var open_end=false      # maps made from 8.6 on hide nothing behind the Throne. a map is made again from its seed, so older saves keep theirs
static var war=false      # maps made from 8.7 on: more places, and every one the enemy holds has a job (war.gd)
static var REG=[]         # their regions: {k galaxy, m stronghold, keep, areas}
static var laneof={}
static func peoples(A,own,r):
	# in each later galaxy a branch of three to five places belongs to somebody else entirely
	for k in range(1,5):
		var best=[]
		for m in GAL[k].areas:
			for i in own.keys():
				if own[i]!=m or int(A[i].dep)<2: continue
				var L=[i]
				var n=0
				while n<L.size():
					for o in A[L[n]].to: if own.get(o,-1)==m and not o in L and int(A[o].dep)>int(A[L[n]].dep): L.append(o)
					n+=1
				if L.size()<2 or L.size()>6: continue
				if best.is_empty() or absi(L.size()-4)<absi(best.size()-4) or (absi(L.size()-4)==absi(best.size()-4) and r.randf()<.4): best=L
		for i in best:
			A[i].pw=k
			own.erase(i)
static func regions(A,own,r):
	# each stronghold's ground is a region, or two or three if there's a lot of it. the place furthest in is the keep, and the rest are given jobs
	REG=[]
	# a small one in the first galaxy, to learn on: a captain in a keep, a yard and a works
	var first=[]
	var fm=-1
	for m in GAL[0].areas if not wide else []:
		var L=own.keys().filter(func(i): return own[i]==m)
		if L.size()>first.size():
			first=L
			fm=m
	if first.size()>=3:
		first.sort_custom(func(a,b): return A[a].dep<A[b].dep if A[a].dep!=A[b].dep else a<b)
		var kp0=first[-1]
		for x in first.size():
			A[first[x]].rg=0
			if first[x]!=kp0: A[first[x]].use=["yard","works","","watch"][x%4] if x<4 else ""
		A[kp0].use="keep"
		REG.append({k=0,m=fm,keep=kp0,areas=first})
	for k in range(0 if wide else 1,5):
		for m in GAL[k].areas:
			var all=own.keys().filter(func(i): return own[i]==m)
			if all.is_empty(): continue
			var par={}
			var q=[m]
			while q.size()>0:
				var c=q.pop_front()
				for o in A[c].to: if o in all and not par.has(o) and not A[o].has("pw"):
					par[o]=c
					q.append(o)
			# cut the tree from its far ends inward: seven or more hanging together is a region of its own
			var deep_=all.duplicate()
			deep_.sort_custom(func(a,b): return A[a].dep>A[b].dep if A[a].dep!=A[b].dep else a<b)
			var hang={}
			var groups=[]
			for i in all: hang[i]=[i]
			for i in deep_:
				if hang[i].size()>=(5 if wide and k==1 else 7):
					groups.append(hang[i])
					continue
				if par[i]!=m: hang[par[i]].append_array(hang[i])
			var over=all.filter(func(i): return not groups.any(func(L): return i in L))
			if over.size()>=(4 if wide and k==1 else 5) or groups.is_empty(): groups.append(over)
			elif over.size()>0:
				var best=groups[0]
				for L in groups: if L.any(func(i): return par[i] in over) and (L.size()<best.size() or not best.any(func(i): return par[i] in over)): best=L
				best.append_array(over)
			for L in groups:
				var kp=L[0]
				for i in L: if A[i].dep>A[kp].dep or (A[i].dep==A[kp].dep and A[i].o.length()>A[kp].o.length()): kp=i
				var rest=L.filter(func(i): return i!=kp)
				for i in range(rest.size()-1,0,-1):
					var j=r.randi_range(0,i)
					var t_=rest[i]; rest[i]=rest[j]; rest[j]=t_
				var jobs=["yard","works","store","watch","","works","yard","","watch","store","","works","yard","watch","","store"]
				for x in rest.size(): A[rest[x]].use=jobs[x%jobs.size()]
				A[kp].use="keep"
				for i in L: A[i].rg=REG.size()
				REG.append({k=k,m=m,keep=kp,areas=L})
static func lane(a,b): return laneof.has(gkey(a,b))
static func lanes(i):
	var o=[]
	if not big: return o
	for k in AREAS[i].get("ln",[]): o.append(k)
	return o
static func place(i): return PLACE[i] if i<14 and PLACE.has(i) else {kinds=GROUND[AREAS[i].gd].kinds,nm="",d="",fx={},cost={}} if i>=14 else {}
static func like(i): return i if i<14 else int(AREAS[i].like)
static func wilds(A,r):
	# scatter them through each galaxy, then hang each one on a stronghold, so the guardians still hold the way
	laneof={}
	var n1=NAME1.duplicate()
	if war: n1.append_array(NAME1B)
	if wide: n1.append_array(NAME1C)
	if far: n1.append_array(NAME1D)
	var owned={}
	REG=[]
	for i in range(n1.size()-1,0,-1):
		var j=r.randi_range(0,i)
		var t_=n1[i]; n1[i]=n1[j]; n1[j]=t_
	var gk=GROUND.keys()
	for k in 5:
		var G=GAL[k]
		var majors=G.areas.duplicate()
		var pts=[]
		for m in majors: pts.append([m,A[m].o])
		var fresh=[]
		var open_=war and (k>0 or wide)
		for q in (WILDS_FAR if far else WILDS_WIDE if wide else WILDS_WAR if war else WILDS)[k]:
			var p=Vector3.ZERO
			var gap_=-1.0
			var gp_=Vector3.ZERO
			for tr in 200:
				var a=r.randf()*TAU
				var d=r.randf_range(1700,8300 if open_ else 7600)
				p=Vector3(cos(a)*d,r.randf_range(-420,420),sin(a)*d)
				if pts.all(func(x): return Vector2(x[1].x-p.x,x[1].z-p.z).length()>((1180.0 if far and k>2 else 1280.0 if wide and k==1 or far and k>1 else 1420.0) if open_ else 1750.0)): break
				if wide:
					# if there's no gap wide enough, the widest there was
					var cl_=pts.map(func(x): return Vector2(x[1].x-p.x,x[1].z-p.z).length()).min()
					if cl_>gap_:
						gap_=cl_
						gp_=p
					if tr==199: p=gp_
			var i=A.size()
			var gd=gk[(q+k*3+r.randi()%2)%gk.size()]
			var Q=GROUND[gd]
			var nm=n1[(i-14)%n1.size()]
			A.append({name=nm+" "+NAME2[r.randi()%NAME2.size()],hm=nm+NAME3[r.randi()%NAME3.size()],t=G.t,x=0,to=[],foe="",rule=Q.rule,mul=Q.mul,planet=Q.planet,at=[1,-1],gal=k,xi=majors.size()+q,o=p,fr=true,gd=gd,dep=1,ln=[]})
			if Q.has("wreck"): A[i].wreck=Q.wreck
			if Q.has("clouds"): A[i].clouds=Q.clouds
			pts.append([i,p])
			fresh.append(i)
		# each belongs to the nearest stronghold, except that home always has a few of its own
		var own={}
		for i in fresh:
			var best=majors[0]
			for m in majors: if (m!=13 or not open_end) and A[m].o.distance_to(A[i].o)<A[best].o.distance_to(A[i].o): best=m
			if open_:
				# no stronghold has much more than its share
				var most=ceili(1.25*fresh.size()/maxf(1.0,majors.filter(func(m): return m!=13).size()))
				var L=majors.filter(func(m): return m!=13 and own.values().count(m)<most)
				L.sort_custom(func(x,y): return A[x].o.distance_to(A[i].o)<A[y].o.distance_to(A[i].o))
				if L.size()>0: best=L[0]
			own[i]=best
		var near0=fresh.duplicate()
		near0.sort_custom(func(a,b): return A[a].o.length()<A[b].o.length())
		for i in near0.slice(0,3): own[i]=majors[0]
		if wide and k==0:
			# four captains, and none of them with so little that he isn't worth the trouble
			for n in 24:
				var few=majors[0]
				var many=majors[0]
				for m in majors:
					if own.values().count(m)<own.values().count(few): few=m
					if own.values().count(m)>own.values().count(many): many=m
				if own.values().count(few)>=4: break
				var L=fresh.filter(func(i): return own[i]==many)
				L.sort_custom(func(x,y): return A[x].o.distance_to(A[few].o)<A[y].o.distance_to(A[few].o))
				own[L[0]]=few
		for m in majors:
			var inn=[m]
			var todo=fresh.filter(func(i): return own[i]==m)
			while todo.size()>0:
				var bi=-1; var bo=-1; var bd=1e12
				for i in todo:
					for o in inn:
						if A[o].get("ln",[]).size()>=(3 if o==m else 4): continue
						var d=A[i].o.distance_to(A[o].o)
						if d<bd: bd=d; bi=i; bo=o
				if bi<0: bi=todo[0]; bo=inn[-1]
				if m==majors[0] and A[m].get("ln",[]).size()<2:
					# home, and wherever you first arrive, always has more than one way to go
					bo=m
					for i in todo: if A[i].o.distance_to(A[m].o)<A[bi].o.distance_to(A[m].o): bi=i
				join(A,bo,bi)
				A[bi].dep=int(A[bo].get("dep",0))+1
				A[bi].like=m
				var s=A[m]
				A[bi].foe=s.foe
				A[bi].t=s.t if k>0 or m!=0 else mini(2,int(A[bi].dep))
				A[bi].sun=s.sun; A[bi].neb=s.neb; A[bi].hot=s.hot
				inn.append(bi); todo.erase(bi)
			# and a second way round, where two of them lie close
			for i in inn:
				for o in inn:
					if i>=o or i==m or o==m or lane(i,o) or A[i].o.distance_to(A[o].o)>2900.0: continue
					if A[i].ln.size()<3 and A[o].ln.size()<3: join(A,i,o)
		G.areas=G.areas+fresh
		owned.merge(own)
	if war:
		peoples(A,owned,r)
		regions(A,owned,r)
static func join(A,a,b):
	A[a].to.append(b)
	if not A[a].has("ln"): A[a].ln=[]
	if not A[b].has("ln"): A[b].ln=[]
	A[a].ln.append(b); A[b].ln.append(a)
	laneof[gkey(a,b)]=1
static func make(seed_:int,big_=false)->Array:
	big=int(big_)>=1 and seed_>=0
	open_end=big and int(big_)>=2
	war=big and int(big_)>=3
	wide=big and int(big_)>=4
	far=big and int(big_)>=5
	# seed -1 is the old fixed map, for games saved before galaxies
	gseed=seed_
	var r=RandomNumberGenerator.new()
	r.seed=seed_ if seed_>=0 else 12345
	var A=[]
	for a in BASE: A.append(a.duplicate(true))
	var mid=[4,5,6,7,8,9,10,11,12]
	if seed_>=0:
		for i in range(mid.size()-1,0,-1):
			var j=r.randi_range(0,i)
			var t_=mid[i]; mid[i]=mid[j]; mid[j]=t_
	var groups=[[0,1,2,3],mid.slice(0,3),mid.slice(3,6),mid.slice(6,8),[mid[8],13]]
	var th=POOL.duplicate()
	if seed_>=0:
		for i in range(th.size()-1,0,-1):
			var j=r.randi_range(0,i)
			var t_=th[i]; th[i]=th[j]; th[j]=t_
	else: th=["shard","undead","machines"]
	var themes=["raiders",th[0],th[1],th[2],"dominion"]
	GAL=[]
	GATE={}
	for k in 5:
		var T=THEMES[themes[k]]
		var G={i=k,theme=themes[k],name=T.names[r.randi()%T.names.size()] if k>0 else "The Ember Reach",areas=groups[k],t=[1,3,4,5,6][k],exit=null,col=T.col}
		GAL.append(G)
		for x in groups[k].size():
			var i=groups[k][x]; var a=A[i]
			a.gal=k; a.xi=x; a.o=SLOT[x]; a.at=[1,-1]
			a.t=G.t if not (k==0 and x>0) else 2
			a.to=[]
			if k>0: a.foe=T.foes[(x+r.randi())%T.foes.size()] if i!=13 else "The Throne's Own"
			if k>0 and k<4:
				# the place keeps its nature, but its sky takes on the galaxy's colours
				var c=Color(T.col)
				for f in ["neb","hot"]: a[f]=[lerpf(a[f][0],c.r*(.05 if f=="neb" else .42),.45),lerpf(a[f][1],c.g*(.05 if f=="neb" else .42),.45),lerpf(a[f][2],c.b*(.05 if f=="neb" else .42),.45)]
		var L=groups[k]
		for x in range(1,L.size()): A[L[0]].to.append(L[x])
	# the way out of each galaxy: from its last place to the next galaxy's first
	for k in 4:
		var a=GAL[k].areas[-1]; var b=GAL[k+1].areas[0]
		A[a].to.append(b); GAL[k].exit=[a,b]
		GATE[gkey(a,b)]=THEMES[GAL[k].theme].boss
	# the gates inside a galaxy: the home ones are always the same three
	var left=GKINDS.duplicate()
	for k in 5:
		var L=GAL[k].areas
		for x in range(1,L.size()):
			var e=gkey(L[0],L[x])
			if k==0: GATE[e]=["lock","mirror","choir"][x-1]
			else: GATE[e]=GKINDS[(r.randi()+x)%GKINDS.size()] if GATE.get(e,"")=="" else GATE[e]
			if L[x]==13: GATE[e]="rib"
	laneof={}
	if big: wilds(A,r)
	AREAS=A
	sort_goods()
	return A
static var AREAS=make(-1)
static func gkey(a,b): return "%d-%d"%[mini(a,b),maxi(a,b)]
static func gal_of(i): return int(AREAS[i].get("gal",0))
static func same(a,b): return a==b or gal_of(a)==gal_of(b)
static func off_of(i): return AREAS[i].get("o",Vector3.ZERO)
static func is_exit(a,b):
	for G in GAL:
		if G.exit!=null and ((G.exit[0]==a and G.exit[1]==b) or (G.exit[0]==b and G.exit[1]==a)): return true
	return false
