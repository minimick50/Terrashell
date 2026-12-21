class_name Data
const RES=["cr","food","water","energy","ore","metal","crystal","circuits","hull","ammo","rp"]
const RNAME={cr="Credits",food="Food",water="Water",energy="Energy",ore="Ore",metal="Metal",crystal="Crystal",circuits="Circuits",hull="Hull plates",ammo="Ammunition",rp="Research"}
const RCOL={cr="f2c46d",food="a8cc5a",water="7cc6f0",energy="6fd3ff",ore="b08a70",metal="c3c8d0",crystal="7fa8ff",circuits="6fe0b8",hull="d0b48a",ammo="ff8a5c",rp="c79bff"}
# working mechs, one kind per biome. a bubble takes one at level 3 and a second at level 5
const MECHS={mining=["Digger","Output +10%."],farm=["Reaper","Food +10%, and mood +3."],garden=["Groundskeeper","Mood +6."],ice=["Ice walker","Output +10%."],
	energy=["Linesman","Mends cracked glass by itself, slowly, with no repair crew."],research=["Seeker","Research +10%."],military=["Warden","City guns hit 40% harder and reach further."],
	shipyard=["Rigger","Ships are built here 15% quicker."],foundry=["Smelter","Output +10%."]}
const CITY={
 home={name="Home City",scale=1.0,desc="Markets, reactors and workshops stacked round a sunken plaza. Anchors a cluster of specialists.",cost={cr=420,metal=220,crystal=60,circuits=30},out={cr=2.1,ore=0.3,metal=0.34},use={food=0.12,water=0.12}},
 mining={name="Mining World",scale=.58,desc="Terraced quarry. Supplies the ore that everything else is built from.",cost={cr=90,metal=40},out={ore=0.85},use={energy=0.06}},
 foundry={name="Foundry",scale=.66,desc="Smelts ore into metal round an open crucible.",cost={cr=120,metal=45},out={metal=0.88},use={ore=0.72,energy=0.12}},
 ice={name="Ice World",scale=.62,desc="Drills a living glacier for water and blue crystal.",cost={cr=110,metal=50},out={water=0.45,crystal=0.16},use={energy=0.06}},
 farm={name="Agri World",scale=.58,desc="Glasshouse and terraces. Turns water into food.",cost={cr=90,metal=35,water=15},out={food=0.55},use={water=0.2}},
 energy={name="Reactor World",scale=.58,desc="A plasma column that powers the whole network.",cost={cr=130,metal=60,crystal=8},out={energy=0.9},use={}},
 garden={name="Garden World",scale=.66,desc="Waterfalls and a domed hall. Wealth, culture and happier cities.",cost={cr=180,metal=60,food=40,water=40},out={cr=1.5},use={food=0.15,water=0.1}},
 research={name="Research World",scale=.58,desc="Observatory and labs. Produces research and circuits.",cost={cr=200,metal=80,crystal=30},out={rp=0.36,circuits=0.24},use={energy=0.16,crystal=0.06}},
 shipyard={name="Shipyard",scale=.74,desc="Builds warships on the slip and presses hull plate.",cost={cr=260,metal=140,energy=40},out={hull=0.42},use={metal=0.26,energy=0.14}},
 military={name="Citadel",scale=.62,desc="Turrets, silos and mech regiments. Raises fleet capacity and defends its neighbours.",cost={cr=240,metal=150,circuits=15},out={ammo=0.3},use={metal=0.08,energy=0.1}},
 nemesis={name="Dominion Spire",scale=.75,desc="A conquered stronghold of the Crimson Dominion.",cost={},out={cr=2.4,ammo=0.2,hull=0.1},use={}}}
const SPECIAL=["mining","foundry","ice","farm","energy","garden","research","shipyard","military"]
const SHIP={
 scout={name="Wayfarer",hp=430,sh=270,dmg=15,rng=42,cd=.5,spd=18,turn=1.5,cap=0,cost={}},
 fighter={name="Fighter wing (3)",hp=45,sh=15,dmg=3.2,rng=26,cd=.35,spd=24,turn=2.8,cap=0,cost={cr=60,hull=14,ammo=10},time=10},
 dart={name="Interceptor",desc="Nearly all engine. Hunts fighters, and nothing gets away from it.",hp=170,sh=95,dmg=7.5,rng=30,cd=.3,spd=25,turn=2.6,cap=1,small=1.4,big=.7,cost={cr=170,hull=34,circuits=12,ammo=18},time=18},
 lancer={name="Torpedo boat",desc="Two torpedoes at a time, from a long way back. Wasted on small ships.",hp=270,sh=130,dmg=64,rng=72,cd=4.4,spd=13,turn=1.2,cap=1,small=.35,big=1.35,gates=1,cost={cr=260,hull=52,circuits=18,ammo=60},time=26},
 destroyer={name="Destroyer",desc="A wall of small guns. Fires at three things at once and keeps fighters off the others.",hp=880,sh=420,dmg=21,rng=42,cd=.55,spd=11,turn=.95,cap=2,small=1.35,big=.85,gates=1,cost={cr=700,hull=240,circuits=52,ammo=120},time=62},
 tender={name="Tender",desc="Mends the rest of the fleet while they fight. Carries no guns.",hp=720,sh=520,dmg=0,rng=0,cd=9,spd=10,turn=1.0,cap=1,cost={cr=620,hull=160,circuits=60,energy=160},time=60},
 monitor={name="Monitor",desc="One enormous gun with a very long reach. Slow to turn, slower to run.",hp=1550,sh=520,dmg=330,rng=118,cd=7.2,spd=5.2,turn=.35,cap=3,small=.3,big=1.3,cost={cr=2600,hull=820,circuits=150,ammo=520},time=140},
 carrier={name="Carrier",desc="Six fighters aboard, and room for more. Stay behind something sturdy.",hp=2700,sh=1700,dmg=20,rng=46,cd=.8,spd=6,turn=.4,cap=4,tech="capital",cost={cr=5200,hull=1600,circuits=420,ammo=500,crystal=260},time=220},
 barge={name="Rock breaker",desc="Chews whole rocks. Carries four times what a Mining ship can.",hp=900,sh=160,dmg=0,rng=0,cd=9,spd=8,turn=.8,cap=0,cost={cr=620,hull=120,metal=260},time=45},
 surveyor={name="Survey ship",desc="Goes out and looks at signals by itself, and sees a long way.",hp=240,sh=160,dmg=0,rng=0,cd=9,spd=15,turn=1.5,cap=0,cost={cr=260,hull=30,circuits=30},time=24},
 corvette={name="Corvette",hp=230,sh=110,dmg=9,rng=36,cd=.6,spd=14,turn=1.5,cap=1,cost={cr=150,hull=42,circuits=8,ammo=20},time=18},
 frigate={name="Frigate",hp=620,sh=300,dmg=19,rng=46,cd=.8,spd=10,turn=.9,cap=2,cost={cr=480,hull=170,circuits=34,ammo=70},time=50},
 cruiser={name="Cruiser",hp=1700,sh=900,dmg=42,rng=60,cd=.9,spd=7.5,turn=.5,cap=3,cost={cr=2400,hull=760,circuits=190,ammo=300,crystal=160},time=130,tech="capital"},
 flagship={name="Flagship",hp=5200,sh=2800,dmg=95,rng=78,cd=.8,spd=5.5,turn=.3,cap=5,cost={cr=9000,hull=2600,circuits=700,ammo=1100,crystal=700},time=300,tech="flagship"},
 salvager={name="Salvage ship",hp=380,sh=80,dmg=0,rng=0,cd=9,spd=9,turn=1.2,cap=0,cost={cr=170,hull=30,metal=70},time=18},
 core={name="Keeper",hp=1000,sh=0,dmg=10,rng=72,cd=1.5,spd=0,turn=.1,cap=0,cost={cr=0,hull=600,circuits=120}},
 node={name="Lamp",hp=300,sh=0,dmg=0,rng=0,cd=9,spd=0,turn=.1,cap=0,cost={cr=0,hull=90}},
 gun={name="Battery",hp=200,sh=0,dmg=10,rng=64,cd=1.1,spd=0,turn=2,cap=0,cost={cr=0,hull=60}},
 miner={name="Mining ship",hp=320,sh=80,dmg=0,rng=0,cd=9,spd=11,turn=1.3,cap=0,cost={cr=130,hull=18,metal=50},time=14},
 freighter={name="Freighter",hp=260,sh=60,dmg=0,rng=0,cd=9,spd=9,turn=.9,cap=0,cost={cr=180,hull=40,metal=40},time=16},
 hauler={name="Hauler",desc="A freighter with a second spine of cargo. Moves twice as much.",hp=620,sh=160,dmg=0,rng=0,cd=9,spd=8.5,turn=.75,cap=0,cost={cr=900,hull=220,metal=260,circuits=40},time=40,home=3},
 bulk={name="Bulk carrier",desc="A long train of holds. Moves four times as much, and nobody hurries her.",hp=1500,sh=380,dmg=0,rng=0,cd=9,spd=7.5,turn=.5,cap=0,cost={cr=3200,hull=760,metal=900,circuits=160},time=90,home=5},
 quarry={name="Quarry ship",desc="Bigger cutters and a bigger hold. Twice what a Mining ship carries.",hp=560,sh=130,dmg=0,rng=0,cd=9,spd=10,turn=1.0,cap=0,cost={cr=340,hull=60,metal=130},time=26,home=2}}
const CIV=["freighter","miner","salvager","barge","surveyor","hauler","bulk","quarry"]
const FREIGHT={freighter=1,hauler=2,bulk=4}   # how much each carries
const MINERS=["miner","quarry","barge"]
const ALIAS={hauler=["freighter",1.45],bulk=["freighter",2.05],quarry=["miner",1.35]}   # until they have their own designs
const WAY=[22.0,30.0,42.0]       # the Wayfarer's three hulls
const WAYK=[1.0,4.5,17.0]         # hull and shields: a grown Wayfarer is worth one and a half flagships
const WAYKD=[1.0,2.5,6.5]         # damage
const WAYN=["Wayfarer","Wayfarer, rebuilt","Wayfarer, crowned"]
const WAYC=[{},{cr=3200,hull=900,circuits=220,crystal=160},{cr=24000,hull=6200,circuits=1500,crystal=1200}]
const WAYG=[0,2,5]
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
const TECH={
 mark2={name="Mark II works",desc="Your Shipyards can make Mark II parts.",cost=110},
 mark3={name="Mark III works",desc="Your Shipyards can make Mark III parts.",cost=800,need="mark2"},
 mark4={name="Mark IV works",desc="Your Shipyards can make Mark IV parts.",cost=3200,need="mark3"},
 mark5={name="Mark V works",desc="Your Shipyards can make Mark V parts. Anything better has to be found.",cost=8500,need="mark4"},
 capital={name="Capital hulls",desc="Your yards can lay down cruisers.",cost=150,when=[0,8]},
 flagship={name="Flagship doctrine",desc="Your yards can lay down flagships, and the fleet gets two more berths.",cost=380,need="capital"},
 array1={name="Long-range array",desc="See your whole star system, and send expeditions to its planets.",cost=200,tier=2,when=[0,5]},
 array2={name="Stellar cartography",desc="See the galaxy.",cost=1700,need="array1",tier=3,when=[2,4]},
 array3={name="Deep field mirror",desc="See the universe.",cost=11000,need="array2",tier=4,when=[3,10]},
 array4={name="The far lens",desc="See past the edge of everything.",cost=17000,need="array3",tier=5,when=[4,3]}}
const SITE_WORD={2:"planets",3:"star systems",4:"galaxies",5:"universes"}
const CREW={
 iona={name="Iona",role="Adventurous, impulsive pilot",fx="The ship you fly is 4% quicker for each rank."},
 mara={name="Mara",role="Practical, exacting engineer",fx="Repairs go 6% faster for each rank."},
 rusk={name="Rusk",role="Charming opportunist and trader",fx="Prices 1% better and trade income 4% higher for each rank."},
 voss={name="Voss",role="Disgraced commander",fx="Ships hit 2% harder for each rank, and every second rank finds a berth."},
 nyra={name="Nyra",role="Secretive salvager",fx="10% more salvage for each rank."},
 orin={name="Orin",role="Eccentric scientist",fx="Research Worlds make 3% more for each rank."}}
const PRICE={food=3.0,water=2.5,energy=2.5,ore=2.0,metal=4.0,crystal=9.0,circuits=14.0,hull=9.0,ammo=5.0}

# ---- the areas and how they connect. Beating an area unseals the wormholes to everything in "to".
const DIFF=["","Easy","Medium","Medium","Hard","Hard","Deadly"]
const DCOL=["","8fd07a","e8c05a","e8a050","ff7a50","ff5a45","ff3a5c"]
const NEED=["","","array1","array2","array3","array4","array4"]
# ships waiting in each tier: fighters, corvettes, frigates, cruisers, flagships
const FLEET=[[],[6,2,0,0,0],[12,7,3,0,0],[14,11,8,2,0],[18,14,13,5,0],[22,16,17,9,2],[26,18,20,14,4]]
const HOLDS=[0,2,3,4,5,6,8]
const RAID=[0,2,4,6,9,12,16]
# fleet strength that won simulated battles with some ships to spare
const REC=[0,2600,8000,20000,32000,65000,110000]
const PAY=[0.0,1.0,1.2,1.4,1.7,2.1,2.6]
const COST=[0.0,1.0,1.65,2.6,4.2,7.2,11.0]
const AREAS=[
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
 {name="The Cold Mirror",t=5,x=1,to=[13],foe="The Other Raiders",rule="Another universe, and almost yours. Everything costs 20% less.",mul={},cheap=.8,planet=2,at=[4,0],sun=[.2,.8,.9,.8,1.0,1.0],neb=[.010,.048,.048],hot=[.05,.36,.34]},
 {name="The Iron Age",t=5,x=2,to=[13],foe="The Rustbound",rule="A universe that never stopped building. Metal, hull and ammunition +80%.",mul={metal=1.8,hull=1.8,ammo=1.8},planet=0,at=[4,1],sun=[1.0,.35,.12,1.0,.65,.35],neb=[.048,.030,.018],hot=[.50,.20,.08]},
 {name="The Crimson Throne",t=6,x=1.5,to=[],foe="The Red Deserters",rule="Where the red light comes from.",mul={},planet=4,at=[4,2],sun=[1.0,.04,.03,1.0,.32,.2],neb=[.062,.008,.012],hot=[.90,.06,.06]}]

const DEP={ore="Ore asteroid",metal="Metal-rich asteroid",crystal="Crystal cluster",water="Ice body",energy="Plasma geode"}
# scenery: mesh, how many, smallest and largest scale, light level
const LAND=[[],[["berg",11,.8,3.2,.75]],[["hulk",6,1.0,1.9,.45]],[["isle",10,.9,2.8,.8]],[["shard",11,.8,2.6,.7]],[["shard",5,.9,2.4,.7]],[["scaffold",1,1.2,1.2,.5],["hulk",2,.8,1.1,.5]],[["halo",4,.7,2.0,.8],["isle",4,.8,1.6,.7]],[["hulk",4,.8,1.6,.5],["halo",1,2.4,2.4,.4]],[["hulk",14,.6,2.4,.5]],[["shard",3,.8,1.4,.7],["isle",3,.8,1.6,.8]],[["berg",6,.8,2.4,.8],["halo",2,1.0,1.9,.7]],[["scaffold",3,.8,1.6,.6],["hulk",2,.8,1.2,.5]],[["monolith",9,.8,2.8,.5],["hulk",4,.9,1.5,.45]]]

# the first four places share one star, so you can see one from another
const OFF={0:Vector3(0,0,0),1:Vector3(2990,180,-1820),2:Vector3(-650,-260,3510),3:Vector3(-3330,180,-940)}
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
