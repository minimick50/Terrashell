# Terrashell

A space game made in Godot 4.4.1 (GDScript): miniature industrial cities sealed in glass bubbles, joined by tram lines, growing from one home city into a network that takes back five galaxies. It has been built by Claude in chat up to version 8 and moved here to carry on. Carry on from what's there: don't restart it or redesign it.

## First time on a new machine
`Terrashell/_tools/setup.sh` fetches Godot, its export templates and a virtual screen (Ubuntu). Add `--models` if you'll be making models (Blender, numpy, node packages). Then `chk.sh`, then `tests.sh menu`.

## Everyday commands (all in `Terrashell/_tools/`, run from anywhere)
| | |
|---|---|
| `chk.sh` | Formats the source, imports anything new, parse-checks every script. No output means fine. **Run it after every code change and before any test**: tests run the formatted scripts, not the source. |
| `tests.sh "menu early"` | Runs tests in a real window (virtual if there's no screen). `--list` shows them all, `all` runs the standard list. Logs and pictures go to `$TS_OUT` (default `/tmp/terrashell`): `q_<test>.log`, `t_<picture>.png`. Look at the pictures: most faults in this game are things you see. |
| `HEADLESS=1 PACE=1 DIFF=1 tests.sh road 900` | Plays a whole campaign by itself, without a window, and prints when each galaxy falls. For balance. `SEED` changes the luck, `GSEED` the map. |
| `model.sh name ...` | Rebuilds models and puts them in the game. |
| `pack.sh` | Exports to `build/` beside this folder: a Windows zip and a Linux build. `tests.sh --exe PROGRAM "menu early"` tests an exported build. |

The standard list takes 30 to 60 minutes without a graphics card. Run long commands in the background.

## Layout
- `_tools/src/*.gd` is the source for most of the game, written compactly. `_tools/gdfmt.py` (run by `chk.sh`) expands it into `scripts/*.gd`. **Never edit a file in `scripts/` that also exists in `_tools/src/`**, it gets overwritten.
- Edited directly in `scripts/`: data, people, talk, stories, icons, sheet, shot, import_meshes, std_in, glb_in.
- main.gd runs everything and draws the network. hud.gd is all the interface. city.gd draws a bubble. econ.gd money and goods. world.gd the areas and which is live. gates.gd bosses. rival.gd the Dominion. ship.gd and flight.gd ships and flying. cosmos.gd the star system and galaxy views. realm.gd planets and their jobs. blds.gd city buildings, room.gd their interiors. jobs.gd, board.gd events and missions. guide.gd the tutorial and the Next card. hangar.gd, yard.gd ships and parts. roads.gd tram lines. audio.gd sound. saga.gd crew stories, captains, weather and deeds. test.gd every test. data.gd all the tables.
- `meshes/` finished models, `meshes/x_std/` the newer ones, which win when both exist. `README.txt` ships with the game: keep its "what's new" up to date, in plain words for players.

### The compact source has traps
- Everything after `if x:` on the same line, however many `;` follow, belongs to the `if`.
- A line that starts with `;` continues the line above at its own tab depth.
- An `else` on its own line must sit at the depth of its `if`.
- A missing `;` between two statements merges them, sometimes without an error.
- `trait` is a reserved word in Godot.

## Models are made three ways
1. **designs/** three.js scenes, most of the game's models. `designs/jobs.json` says which part of which scene, `designs/tf.json` the size and lighting. Exported .glb files are too big for git, so `model.sh` makes them when needed.
2. **blend/** Blender scripts using `bk.py`, for things made to match the designs. They take materials from the four .glb files kept in `designs/glb/`.
3. **forge/** the first home-made kit, still used for everything the other two don't cover (rooms, rocks, several cities, small things). `forge/plan/` holds each city's layout: without it a city can't be rebuilt the same.

**People are made on their own**, by `people/make.sh`, from Microsoft's Rocketbox library (MIT: keep `tex/people/LICENSE.txt` and the credit in README.txt). `make.py` says who they are (`WHO`), what their clothes are dyed (`C`) and how they move (`CLIPS`). `scripts/folk.gd` (`Folk`) owns them in the game: `MOVES` are the things somebody can be doing, `WORK`, `TOWN`, `LEARNED` and so on say who suits where. `person.gdshader` moves the bones from a table, so a crowd is one MultiMesh for each person with what each copy is doing in its custom data and what colour they wear in its colour. Small pictures are used in the streets, large ones only while a room is open (`close_up`, `far_off`). `Room.sit_down` says where people sit and stand, `MOOD` how each room's lamps fall on them, `SHOTS` how it is filmed. No real flags, badges or brands: paint them out. Look at them with the tests `people` (`ONLY=3,7`), `street`, `sitting` and `rooms`. **The owner called the old doll-like people ugly: never go back to that look.**

Models are baked with light by `forge/glbx.py`, which also applies `forge/tweaks.py` (corrections for things that blew out to white). `scripts/std_in.gd` turns them into game models.

Rules: change a model in place, keeping its size, footing and place. Nothing floats, clips or stands inside a wall. Wheels touch the road, things face the way they move. Blender models must be one object with everything applied (`export()` does this). After changing one, look at it in the game next to what it appears with, not just on its own.

## What the game should feel like
- The look to hit is a detailed, lived-in, warmly lit industrial miniature under glass. More detail is better everywhere; nothing should look like plain clay.
- The player is warm brass, copper, cream and rust. The Dominion is black and red. Ancient things are cold blue and violet. Nothing glows until it's white.
- Life in space must be inside a Terrashell. Leave plenty of room between bubbles.
- Start with one Home City and grow a network, with no fixed limit on bubbles. No fiddly city-building chores: a few meaningful choices, never lists of tiny ones.
- Upgrades have to be visible. Every boss is its own thing, with attacks you can see coming. Discoveries need a purpose. What people say should fit their world.
- The interface is brushed dark plate with brass edges. Use what hud.gd already has: `plate()` for boxes, `card()` for anything you can look at or do, `chip()` and `cost_chips()` for numbers, `tabs_row()`, `banner()`. Icons are line drawings in `scripts/icons.gd`. Photographs are in `icons/pic` and taken in the game by `pics.sh`: retake one when what it shows changes. The main menu keeps its own plainer look.
- The Foundry 2, Home City, Shipyards, Mining World 2 and hangar looks are settled: don't change them. Keep the menu's look and colours.
- Never paint, generate or alter character portraits. Voss, Nyra, Orin and the governors still need pictures supplied by the owner.
- Exactly five galaxies a game, no universe or multiverse. The first belongs to raiders, three come from undead, machines, swarm, shard and abyss at random, the Dominion is always last. A galaxy is finished by holding every place in it **and** beating its exit guardian, and everything built before keeps working.
- Each city has three building slots; research unlocks what can go in them, and each building has its own interior scene.
- Old saves must keep loading. `_tools/saves/` has one from each version and the `old` test loads them all. Seed -1 is the original map, for those saves.

## Where things stand (22 December 2026)
Version 8 is complete and playable from start to finish. The last work was a review of every model: 34 rebuilt in Blender, sizes and glows corrected.

Last measured campaign (8.7 to 8.9 rules), normal pace and danger, played to the end: second galaxy at 178 minutes, third 357, fourth 611, fifth 1043, won at 1781 (nearly 30 hours). 8.6 took under 10. **The owner wants 60+ hours.** A person takes longer than the test player, who never looks at anything, but nobody has timed one. Garrisons sit at about 1.4 to 1 against the fleet all the way through; much closer than that and every win costs half the fleet. Guardian tables in gates.gd: HP 4000, 10000, 20000, 34000, 52000, 78000 and DPS 15, 35, 65, 105, 150, 210.

**Version 8.1 (22 December)** fixed what the first picture review found and added crew stories, captains with a grudge, weather and deeds (`saga.gd`, words in `scripts/stories.gd`, test `saga`). **8.2** added big jobs, the battles you choose (`feats.gd`, `g.bj`, test `feats`; ships it sends carry the meta `feat`), the neighbours' stories (`neigh.gd`, `g.nb`, words in `Stories.NEAR`, models `y_*`, test `near`) and photo mode (`photo.gd`, `g.ph`, test `photo`). **8.3** rebuilt the interface and added Vey's letters and duel (`vey.gd`, `g.vy`, words in `Stories.VEY`, test `vey`), three buildings and events tied to buildings (`bld`, `then`, `wait` in people.gd, test `tales`). **8.4** made places sleep and haulers carry goods. `World.W` holds the places that are running and `World.Z` the ones asleep, as records. `wd.has(i)` is true for both, `wd.enter(i)` wakes one, and `wd.fleet()`, `wd.bubbles()`, `wd.city()` and `wd.hub()` return a `Mem` (mem.gd) for anything asleep: read from it freely, but call `wd.real(x)` before giving it orders. `trade.gd` (`g.tr`) keeps every stock: `g.res` is home's, `areas[i].st` an outpost's. Tests `sleep` and `haul`. What to build next is in `_tools/PLAN.md`.

**8.5** made the map 68 places (`Data.wilds`, `Data.big`; saves from before keep 14), with garrisons, attacks, ranks and roles in `front.gd` (`g.fn`, tests `front`, `garfight`), city levels to 10 with masteries (`DIST` fourth pair, keys that start `all_`, test `levels`), and made the game smaller and smoother:
- **Size.** `pack.sh` runs `_tools/slim.gd`, which packs `meshes/` and `tex/std/` whole into `packed/`, read back by `scripts/packed.gd`. Every number is kept exactly except tangents, which no shader reads. The `.res` files are the originals and the only ones in git. Always load models with `City.mesh()`, `City.plain()` or `City.model()`, never `load("res://meshes/…")`: a build doesn't have those files. `NAMES=list lineup` photographs every model, to compare two builds.
- **Drawing.** `meshes/far_*.res` (bubbles, scenery) and `meshes/mid_*.res` (ships, from about an inch long down to a speck) are one-piece versions made by `_tools/far.gd`. Run it again if one of their models changes (`-- ships` for only the ships). The mid ships carry their own coarser steps, each marked with how far it strays from the real shape, so the engine never shows one that's a pixel out. Test `midlook` lines each up under the full model, and `armada` says what two late fleets cost to draw and what each kind of thing adds.
- **Speed.** `beat()` spreads the twice-a-second work over several frames, `save(true)` writes in the background (`saved()` waits for it), and `sort_kin()` and `jb.memo` keep one pass over a place from searching it again for every bubble. Test `perf` measures it all.

**8.6** is the economy, in `industry.gd` (`g.ind`, test `chain`). Read the top of that file for the tables. `LINE` is what each kind of city can work on (`c.line`), `WANTS` what people want by level (`c.comf` is how many of them they get), `CROSS` what an expedition needs. Goods are `Data.BAR` (the top bar), `Data.FINE` and one `Data.NATIVE` for each enemy galaxy. `Data.K` is everything that's stored and `Data.RES` everything there is: both are rebuilt by `Data.make`, so never keep a copy. `room` is what home can store. Away from home a building or an upgrade waits on `c.need` until it's been delivered. `areas[i].wn` is what people there want, `areas[i].nd` what the building sites want, and `Trade.want()` adds both so that somebody brings it. Supply passes from place to place, so `Trade.survey()` works out what everywhere beyond each place is short of (`past`) and how many it feeds (`behind`): without that nothing gets more than one jump. Free ports are in trade.gd too: a stop is `["n",neighbour]`, `["p",galaxy]` or `["a",place]`, and `place_of()` says where it is. `one_more`, `one_fewer` and `arrange` (the guilds) change who does what across the whole empire.

**9.3** is how goods get home and what an empire costs to run, in `freight.gd` (`g.fr`, test `books`): `L[k]` is a galaxy's supply lines (`carry` multiplies what `Trade.busy` lets through), `H[k]` its counting house, `share(k)` the part of its credits that goes on running it, `pull(k)` how badly home wants a good. `Industry.busy_up` gives cities with full sheds other work. `bk` is every other line of the accounts, noted in `empire_econ`: anything new that adds or takes credits there needs a `note_` after it, or the Books page won't add up. A technology with `late` needs goods too (`mat`). In the `road` log, the `BOOKS` lines show idle cities, stocks and what comes home: before 9.3 three quarters of a late empire stood idle. Test `ledger` with `FROM=` a save prints everything made and used. The simulation moves goods as sums, so check anything about convoys in the real game too: test `ways` with `FROM=` a late save plays it with stewards at work and names every drop in home's metal. No ship may take home's stock below `reserve(k)`, and stewards may not spend what's in `saving`.

**9.4** filled the middle of the campaign. `plots.gd` (`g.plo`, test `plots`) is what each enemy of galaxies 2 to 4 gets up to: `Q[k]` is a galaxy's story (`a` the act, 9 when it's over), `V` holds whoever is in your places or on the way, as hosts like the Recall's with `pl` (whose) and `kd` (what sort). For a sort `x` there is `at_x` (its time has come) and `won_x` (your ships beat it), and `do_theme` runs once a second. `hit` is how much of a place's work still gets done. Read the top of the file first. `assembly.gd` (`g.asm`, test `assembly`) is the vote: `M` holds the motions, `votes` how a galaxy leans, `spirit` how hard it works for it.

**The wheel** goes from every galaxy to a face (test `wheel`): `zoom_at`, then `street_at` below 46, then `step_in` at `NEAREST`, then `Room.nearer` and `further`, which puts you back in the street. `solid.gd` (`g.sld`) knows where a city's walls are: it makes them on another core when you come close, in a physics space nothing else uses. Test `zoom` with `FROM=` a save and `ZOOM=e` photographs twenty even steps.

What makes a room look lived in is `_tools/forge/dress.py`: `tree`, `bush`, `tools`, `glassware`, `goods`, `stall`. Rebuild a room with `mk.py room_x 0` in `_tools/forge`, then `scripts/import_meshes.gd -- room_x_0`.

**Maps are made again from their seed when a save is loaded,** so never change `Data.wilds` for maps that already exist. `Data.make(seed, 2)` is a map from 8.6 on (`Data.open_end`: nothing is hidden behind the Throne), `1` is one from 8.5, and seed -1 is the old 14 places. A rule that asks for "every place" has to leave out what can't be reached yet (`this_side`, test `throne`).

**8.7** is the enemy as a working power, in `war.gd` (`g.wr`, test `war`), only on maps from `Data.make(seed, 3)` (`Data.war`: 138 places, `Data.WILDS_WAR`, regions in `Data.REG`). Each enemy place in galaxies 2 to 5 has a job in `AREAS[i].use` (yard, works, store, watch, keep). `mult(i)` is what its region adds to a garrison, `steady()` passes any change on to garrisons already dug in, asleep or awake (`stiffen`), and lets them grow towards `Front.force(i)` while a yard stands. `gate_ready` keeps the inner guardians asleep until the lord on that side falls. How hard later galaxies are is `Front.DEEPW` and the ground term in `force`: they were fitted to the fleets the `road` test has, so measure again after touching either. Studies are `Grow.STUDY`.

The other peoples are `peoples.gd` (`g.pe`, test `peoples`): `AREAS[i].pw` is whose place it was made as, `areas[i].pw` who has it now, and `g.safe(i)` means yours or theirs. Anything that asks "is this place still the enemy's?" must use `g.safe` or `Front.garrison`, not `won`.

Stewards are `steward.gd` (`g.sd`, test `stewards`). While one works `g.hushed` is on: no sounds, notices or journal, and `gr.changed()` waits. Roads are shaped on other cores: `lay(l)` queues one, `lay_tick` puts it down, and `g.laid()` waits for them all (pictures and tests).

A test that runs a long time must let a picture through now and then (`await breathe()`): what has been let go of is only given back between pictures, and without one a big battle eats 11 GB. Test `leaks` shows the game itself gives everything back.

The Long Night, after the Throne, is `night.gd` (`g.nt`, test `night`): `D` holds the places that are dark, `L` the lanterns, and its tides are hosts in `recall.gd` marked `ng`. `NIGHT=1 WON=1 FROM=save tests.sh road` plays the act as sums from the end of the war. Since 9.5 two lanterns go up at a time (`CREWS`), `QUICK` is the soonest a stage can be done and `SPARE` what it may cost, `hard()` sizes a tide against the fleet you have, and `answer()` sends one at the next lantern when one is lit. `Cosmos.darks()` and `dark.gdshader` draw it across the galaxies: test `darklook`.

**Never wait for another core outright.** `wait_for_task_completion` on work that touches a mesh or a picture can leave both sides waiting for each other: loop on `is_task_completed` with `RenderingServer.force_sync()`, as `Solid.clear()` does. The packed 9.4 froze on closing about once in thirty runs of the test `ending`; since `leave()` saves first and `clear()` waits this way, 185 runs in a row have closed cleanly. To hunt something that rare, run one short test over and over, several at once, on a busy machine. Test `closing` closes forty times on a city's doorstep.

The enemy's fortress, outpost and pylon are `_tools/blend/dominion.py` (`many()` makes hundreds of small boxes as one part). What stands where in an enemy place is `camp()` in `front.gd`: test `forts` photographs one of each. After `model.sh b_fort`, run `far.gd`.

**9.5** also has the refit programme (`Hangar.refit`, `gifts()`) and a cheaper battle: `crowd()` works out once a step who is where, `foes_of(side)` and `jostle()` read it, so never loop over all ships for every ship. `CELL` is the size of its squares. Test `brawl` fights the same battle every time and prints what each part costs (`SHIPS=` a side), test `sums` does the same for the economy with `FROM=` a save. `_process` cuts every step at a tenth of a second, so `run(6.0,.5)` is only 1.2 seconds: long tests use `fast()`, which is the player's own fast forward.

**9.6** is a longer beginning, only on maps from `Data.make(seed, 4)` (`Data.wide`, `WILDS_WIDE`: 160 places, 24 in the first galaxy and 36 in the second). The first galaxy has four regions, one round each stronghold, and `War.asks` says how many captains must fall before each inner guardian wakes. `Front.STIFF` is how much harder the first two galaxies are than `DEEPW` alone, `Gates.door` the same for guardians, `CROSSX` the first two expeditions. Technologies with `lords=n` open when that many captains and lords have fallen. The raiders' story is in `plots.gd` (theme `raiders`, sorts `toll` and `king`, test `toll`): `a` 1 the gates, 2 the ledgers, 3 the king on the road, 4 the choice. Test `maps` checks forty of the new maps and prints a number for each older kind: those numbers must never change, or old saves break. `Main.map_` is the kind a new game gets.

**10.0** is the first four hours as they're really played. The `road` campaign settles fights by arithmetic and does everything at once, so it never sees what a player sees: test `newcomer` plays the real game, real fights and all, and only does what the Next card says, reading the sentence and not just the title (`NEWMIN=600 SEED= GSEED=`; `AT` lines every twenty minutes with a save beside each, `nc_at_*.json`). **Play it on two maps after any change to war, ships, the economy or the guide**, and look for a number that stops moving. Whatever new thing the card can say, teach `act_` in that test to do it. `replay` (`FROM=` a save, `TAKE=` a place, or `x1.4` for the one nearest those odds) fights one real attack and prints it every few seconds; `stuck` says what's left and why. Fleets (`admiral.gd`): `form_up` gathers everybody at the gate, `losing` decides when to stop, `press(…, all_in)` sets them on the nearest; never send warships anywhere hostile with `wd.send` alone, or they arrive one at a time (`all_out` sends the lot). `edge` and `odds` compare how hard each side hits as well as hull and shield, and `SAY` holds the words, set by eighteen measured fights: check them with `replay` if either side's guns change. No nests in a place the enemy holds: `garrison` has to be everybody who'll fight you there. `Guide.next` goes through `NEAR` or `FAR` in order, each idea a function that returns [] or a card; `rest` is when a set-aside one may come back, and `stronger` is the one place that says what would make a fleet stronger. `Hangar.keep` is the standing order for parts (`behind`, `see_to_it`, test `fitted`). Trails are `wake.gd`, one instance written per stretch and faded by `wake.gdshader` (test `wakes`).

**9.9** is friends, and saying less. A place comes into view when you settle beside it (`Front.seen_from`) or when friends show you (`Peoples.guide_on`): anything that can hold ground without being you must do one or the other, or the road stops there and the galaxy can't be finished. Supplies come from `World.up(i)`, which is `homeward()`: it goes through friends' towns and never through enemy ground, and `Trade.survey` uses the same list. Test `stuck` (`FROM=` a save) prints everything left to take and what stands in the way of it; use it when a `road` log goes quiet. `peoples` checks the road past a friend's town. What people say over and over is in `say.gd`: `Say.one(pool)` uses a whole pool before any line comes round, and `Say.caller()` gives somebody in distress. Test `said` counts them. News of building work elsewhere goes through `Industry.tell`, governors' ranks through `Grow.tell`: a message across the screen is for something to decide, or something where you're looking. `main.struck` is the sparks on bare plate, sixty-four flat pictures used again and again (`shaders/hit.gdshader`), and `plate` finds the side of a ship that faces whoever fired. `MODEL=` names with test `portrait` photographs models by themselves. A city's glass is `City.glaze`: `broke` is how much has gone and `crk` how far the cracks have run, drawn by `glass_broken` and `glass_broken_in`, which share `glass_body.gdshaderinc` with whole glass; the panes that fly off are one mesh moved by `pieces.gdshader`. Test `citydown` films it all, and `boomlook` each part of an explosion alone. Things that are made once and shared (`_fq`, `_fm`, `_hm`) each need their own check that they exist: sparks made the quad first once, and every fireball came out as a black sheet. A `road` run prints `CARD` (how long the Next card said each thing), `SAID` (the commonest messages) and `STALLED`; `NEXT=1` prints the card every minute.

**9.8** is guardians, how ships die, and lessons that could never end. A lesson or a piece of advice has to say what stands in the way (`lacks()`, `full()`, `still()` in `guide.gd`): test it with `newcomer` on several maps, because on one map it may never come up. `Gates.sense(s)` is what an idle warship does by a guardian; `command()` takes the `gt` mark off, so a player's order wins. Test `guardians` fights every kind at level 1 with a fleet of the strength on its card and must win some of each. `takes` (`FROM=` a save, `LV=` the level) says how many times that strength each one really takes for a player who's got that far, and `gatesreal` fights the actual shut gates of a save. A big ship's death is `hulk()` and `hulk_tick()` in `main.gd` and `tear()`, `part()` and `dress()` in `salvage.gd`; the break is `shaders/breakup.gdshaderinc`, which both the full model and the distant one use (`broken.gdshader`, `broken_far.gdshader`). What a survey brings back is `finds.gd` (add to `ALL`, three choices each; test `finds` takes every one) and what ships say is `radio.gd` (`fits()` chooses the sort of line; test `radio`). Both go through everything they have before repeating. Sparks and smoke go by the frame, so pictures of them only tell the truth when every step is drawn: `film()` in `test.gd`, which `breakup` and `gunfight` use.

**9.7** is rooms and the first hour. A room's model says where its water, molten metal and coloured glass go, as `hard(k,'water',…)`, `fall`, `veil`, `melt`, `pour`, `spark`, `window`, `plasma`, `tank`, `scope`, `chart` and `shine` in `forge/rooms.py`, and `Room.pour()` makes them with `water`, `fall`, `melt`, `stained`, `shaft`, `plasma`, `tank` and `chart.gdshader`. Water shows what is under it, so whatever stands in it has to be dressed for it: `Folk.SWIM` are the only people who go in, and `make.py`'s `swim` gives them shorts. `frame(hole=…)` cuts the floor for something sunk into it, `basin()` tiles it, and `doors()` hangs the doors every room has. A room's file can get smaller though it has more in it, when less light leaks in: compare points before worrying.

`guide.gd` lets trouble interrupt a lesson: `dark_word`, `short_word` (`short_of` also knows when something has run out altogether), `guardian`, `settle`, and `lacks(cost)`, which says what's missing and who sells it. Test `newcomer` plays the first half hour doing what the Next card says and fails if the lessons can't be finished: `NEWMIN=70 GSEED=…` for longer, on other maps. Run it after touching the guide or the opening.

The raiders' second act is theme `chair` in `plots.gd` (sorts `run` and `moot`, test `chair`): it takes over `Q[0]` when the Toll King's story is done and two captains are left. `low` and `up` hold what each captain has lost and gained, `job` a favour one of them wants, `lift` and `crown` how it ended, and `grip` turns them all into garrisons, for good. `War.say(r, text)` puts the right word for a captain in a sentence.

**The simulation settles fights by arithmetic, so it can't show that a fight never starts.** Until 9.7 nobody could meet the Toll King, the Mother, the Auditor or the Thing Below. Test `meet` puts a real fleet in front of every sort of visitor: add any new one to it.

Save work with `save.sh "message"`: it won't commit if a script doesn't parse.

The test player in `road` saves up for glass and colony ships since 9.6 (`hold_`). Before that it spent every credit at once, stood still for an hour or two in the first galaxy, and made the beginning look longer than it was.

The Lamp Road is `causeway.gd` (`g.cw`, test `lamproad`): spans `P[k]` between galaxy k and k+1, and `K` says which place it comes out at in each galaxy. `World.tree` treats a whole span as one more way between two places, so anything that uses `route` or `send` uses it.

The Recall is `recall.gd` (`g.hs`, test `recall`): three hosts, each `H[i]` with where it's bound (`to`) and when (`t`). Its ships carry the meta `host` and are never saved; a host caught in a battle when the game is saved lands again a minute later.

Fleets are `admiral.gd` (`g.ad`, test `fleets`): a ship's `group` from 1 to 8 is its fleet, `F[n]` holds the standing order, and `act(n)` runs every two seconds.

**Nothing may wake a sleeping place without a good reason,** or in a large empire they all end up awake (test `bigplay` with `FROM=` a late save shows how many are, and why). Use `wd.books(i, f)` to do something to a place on paper, `Industry.settle_up` for a finished site, and `wd.nap(i, seconds)` after a visit that couldn't be avoided. `beat()` gives the twice-a-second work 2.6 ms of each picture.

To try out a later galaxy without playing up to it, `road` leaves a save at each new galaxy (`$TS_OUT/at_3.json`), and `FROM=that file` starts from there. `FULL=8 HUGE=1` with the `perf` test settles every place there is.

**The `road` test plays a whole campaign as sums.** Before 8.6 it let every outpost run out of supplies after seven minutes, so all the lengths measured up to 8.5 are for a crippled player. When its results look odd, print why (it logs GOODS, BASICS, OUTPOST and CROSSING every 20 minutes) before changing the game to suit.

**Never tested:** Windows, a real graphics card (so no real frame rates), the sound by ear, and whether it's fun. All of it was built on a machine with no screen, card or speakers.

**Known problems**
- Godot 4.4 can hang for ever when it closes with shaders still queued to build. Always close through `g.leave()`, never `get_tree().quit()` directly. `OLDWAY=1 tests.sh quit 60` shows the hang.
- Where fitted parts sit on the newer hulls is a table in ship.gd (`MOUNT`), measured from the models. If a hull changes shape, measure it again.
- A panel or node freed in a long loop isn't really gone until a frame passes: `await get_tree().process_frame` now and then or memory grows without end.

## Rules for this repository
- It's **public**. No private documents, reference pictures, personal details or keys. The owner's own design documents are deliberately not here.
- The playable download lives on one branch, `play` (`pack.sh`, then `publish.sh`), and each version replaces the last (owner's rule: GitHub must not fill up with old downloads). The owner keeps their own backups.
- Commit with a plain message saying what changed for the player. Builds and .glb files stay out of git (100 MB limit); see `.gitignore`.
- Only use art, sound and code that's made here or that the owner supplied.

## Picking up where somebody left off
`_tools/WORKLOG.md` says how the last session ended, how every session goes and what needs the most work. Read it first, and keep its state line true.

## Working with the owner
- Answer first, in plain words, then any detail. Explain changes in the message, not as comments in the code.
- Finish what was agreed before reporting back, and say plainly what wasn't tested. Stop at once when told to.
- No scheduled or recurring tasks unless asked for.
- Show pictures of visual changes.

## Several agents at once
- Give each its own git worktree and its own `TS_OUT`. Two Godot imports in one folder break each other.
- Without a graphics card a game window takes every processor core it can get. Run no more than two at a time.
- main.gd, hud.gd and data.gd are touched by almost everything. Have one agent own each of them at a time and merge often.
