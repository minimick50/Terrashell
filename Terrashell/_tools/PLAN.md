# What to build next
Biggest gain for a player first. Finish one completely (build, test, look at pictures) before starting the next. Tick things off here.

## First: size and scale (the owner's direction, 22 December 2026)
The game is meant to be about size and scale, with 60+ hours in a campaign. Measured in 8.4: 14 places, about 8 warships to start with, under 6 hours. 8.5 has 68 places. Until this is done, add no small extras.

- [x] (8.4) **Sectors that sleep, as in Avorion. Do this before anything else here: it is what makes the rest fast enough.** What the owner asked for: a sector is kept alive either by how long ago you visited it or by how many places are kept at once, set with a slider in Settings. Before 8.4 nothing slept.
  How Avorion does it, two limits working together: a count (`aliveSectorsPerPlayer`: how many sectors with your ships in them stay running, 5 online and 500 alone) and a time (`sectorUpdateTimeLimit`: how long any other sector stays in memory, 300 seconds). Copy that: one slider for the count, one for the time.
  Suggested, to confirm with the owner: a sleeping sector is stored as plain numbers with its ships and models freed, and when you come back its income, building and raids are worked out for the time you were away. The sector you're in, and any with a battle or your ships under orders, never sleep.
- Settled: five galaxies, no universes or multiverse. They were dropped because each level came out as a simple place with nothing to do with the others. The scale goes inside the five galaxies instead.
- **The test for every new place:** it must affect the others. What it makes, what it needs, who attacks it and what is lost with it should change things elsewhere. A place that would not be missed does not count towards the size.
- [x] (8.5) Many more places in each galaxy, with fronts to hold and ground that can be lost and retaken (`front.gd`, `Data.wilds`, test `front`)
- [x] (8.5) Places that grow in rank and take on a role their neighbours lean on; city levels to 10; a sixth step of research (test `levels`)
- [x] (8.5) No fixed limit on bubbles. Price per extra bubble is 16% on the big map, was 26%. What follows is how it stood before. The 150 in `main.gd` (`build`) is per place, not for the whole empire. Once sectors sleep, take it out and let the place you're in be limited only by what runs smoothly. What really keeps empires small is the price: each bubble in a place adds 26% to the next (`build_cost`), and a home city takes nine (`slot_max`). Rework both or lifting the limit changes nothing
- [x] (8.4) Haulers that carry real goods, stock kept place by place, neighbours with real stock, prices made by stock (`trade.gd`)
- [x] (8.6) **The rest of the economy** (`industry.gd`): chains three and four steps long, a good from each galaxy, people's wants, storage limits, materials delivered before anything is built away from home, expeditions to provision, haulers' orders, the guilds. What the review of other games gave it:
  - X4: goods go raw, refined, parts, ships. A full store stops the works. Building sites wait for deliveries. Its players complain that haulers need too much looking after and that war is the only thing that uses goods up, so here haulers look after themselves and cities use goods too
  - Anno 1800: people move up a tier at a time and want finer things each time, some of them only found far away
  - Patrician: a town that's short pays more and does worse
  - Satisfactory: each new stage opens with one big delivery, and each needs a longer chain than the last
- [x] (8.6) Somebody to trade with in the later galaxies: free ports (`Trade.open_ports`)
- [x] (8.7) Research piled up unspent: studies with no last step (`Grow.STUDY`)
- [x] (8.7) **Galaxies two to five were a sweep:** a place every four minutes with a fleet three times too strong, and none mattered more than another. Now 138 places, and an enemy whose places have jobs that the others lean on, with regions, lords and keeps (`war.gd`)
- [x] (8.7) Other peoples in the later galaxies, who ask for things, are attacked, take ground and take sides (`peoples.gd`)
- [x] (8.7) One small region with a keep in the first galaxy, to learn on
- [x] (8.7) Stewards who build up whole galaxies (`steward.gd`)
- [x] (8.7) Fleets with standing orders (`admiral.gd`)
- [x] (9.0) The star system view: moons, lit dust (`disc.gdshader`), planets drawn larger from far away (`Cosmos.big_`)
- [x] (9.1) The Long Night: a last act after the Throne, with a lantern to raise in every galaxy (`night.gd`)
- [x] (9.0) The Lamp Road: a road between the galaxies, built out of what is to spare, that comes out where you choose (`causeway.gd`)
- [x] (9.0) The Recall: hosts that march through what you hold once you reach the last galaxy (`recall.gd`)
- [x] (8.9) Lords who each fight in their own way (`War.WAY`)
- [ ] On cards so old that they need OpenGL (before about 2013) only 4,096 things can have colours of their own, so a very large place can still show red patches there
- [x] (8.8) A large empire stays asleep: raids, building sites, stewards and convoys no longer wake places
- [x] (8.8) An empire that looks its size: traffic on the roads and lanes, and the whole of it drawn inside the galaxies
- [x] (8.8) A story in three parts from each of the other peoples (`Peoples.TALE`)
- [x] (8.8) The Long War sandbox (`saves/war.dat`, made by the test `mkwar` from a `road` save: make it again if saves change shape)
- [x] (9.0) A calmer interface: the side bar folds to pictures, the top bar shows only credits and what is running out (`bar_fit`), the Next card and the job card are one line until you point at them
- [ ] 60+ hours, timed galaxy by galaxy after every change (`tests.sh road`). 8.9: nearly 30 to the Throne for the test player, who never stops to look at anything. 9.1: about three more after it, in the Long Night (`NIGHT=1 WON=1`). Not yet timed from start to finish with the Recall, the Lamp Road and the Long Night all in **9.5: the first campaign played from start to finish with everything in (`road`, map GSEED=77), 33.7 hours for the test player: second galaxy at 3.2, third at 7.1, fourth at 11.9, fifth at 20.5, the Throne at 30.5, morning at 33.7.** The fifth galaxy is ten of those hours, and its last few places are fought at even odds, half an hour apart: if it needs to be shorter anywhere it's there, and if it needs to be longer it's in the first two.

## Done, and smaller things for later
- [x] Faults from the first picture review
- [x] Crew stories, captains with a grudge, weather, deeds (8.1)
- [x] Look over the city close-ups and rooms
- [x] Greenhouse plants (`forge/rooms.py`) are plain green boxes: give them leaves. The building decks outside cities (`annex` pictures) and the wide space views still need a look
- [x] Festivals: twice an hour or so a city puts on a night of its own (lantern night, launch day, the harvest). Something to see in the city, a small choice, a bonus while it lasts
- [x] Set-piece battles you can choose: escort a great convoy through three places, hold a bubble through a siege, or raid a Dominion yard. Offered on the missions board, each with its own prize
- [x] Neighbours worth knowing: the Meridian Combine and the Halcyon Accord each get three requests in a row that change what they are, ending in something built in your own space
- [x] More to the last galaxy: letters from Castellan Vey that follow on from Voss's story, and a different first phase at the Throne if you've finished it
- [x] A quiet hour: a photo mode with no interface, slow time and a few lenses

- [x] New interface: side bar, icons, photographs, tabs, key pages (8.3)
- [x] Bathhouse, observatory, theatre; events tied to buildings and events in two parts (8.3)
- [x] (9.5) The Long Night made a proper last act (two lanterns at a time, tides sized to the fleet, an answer to every lantern lit, the dark drawn across the galaxies), the refit programme, cheaper battles
- [x] (9.4) A story for every enemy of the middle galaxies (`plots.gd`), the Assembly (`assembly.gd`), one wheel from every galaxy to a face, lit lanes, real trees and dressed rooms
- [x] (9.3) Supply lines, running costs, the Books, late technologies, and cities that don't stand idle (`freight.gd`)
- [x] (9.2) Real people, with motion capture, in every room, street and the hangar (`_tools/people`, `folk.gd`)
- [x] (9.0) Planet jobs have pictures (`fac_scene` in test.gd, `pics.sh f_`). No insides yet
- [x] (9.0) Haulers, bulk carriers and the quarry ship have their own hulls

Ideas that don't suit the game are not worth adding: no city-building chores, no long lists of tiny choices, no new galaxies.
