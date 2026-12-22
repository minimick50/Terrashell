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
- [ ] **Rebuild the rest of the economy.** Still to do: longer production chains, places that can't supply themselves with everything, storage limits at home, materials that have to be delivered before anything is built, and prices at your own places. What was found before 8.4: The owner calls the balance awful, and the code agrees:
  - `res` is one pot for the whole empire. Ore mined in one galaxy is in every foundry at once, so distance, routes and freighters hardly matter
  - The market has endless goods. A price is a base figure plus random drift and random news (`econ.gd`, `tick`), tied to nobody making or using anything. It slides back by itself in minutes, and the bigger the empire the less a sale moves it (`depth`)
  - No limit on what can be stored, and almost no chains: ore to metal is about the longest
  - It has only ever been tested for whether a campaign finishes, never for whether trading or shortages are interesting
  What to take from other games. X4: each station sets its own price from its own stock, goods are really made, carried and used up, and stations and ships are built out of them. Anno 1800: people move up in tiers, each wants more complicated goods, and some of those can't be made where you are, so you have to expand and set up routes. Avorion: only nearby or busy sectors run.
  **Aim for X4** (the owner's choice). Haulers are the heart of it: trading was always meant to be ships carrying goods. Today a hauler is only a number that raises how fast standing orders sell (`haul()`); it carries nothing. Each one should buy where stock is high, load up, fly there, and sell where it's short, on its own or on a route you set, and lose the cargo if it's destroyed.
  So for this game: stock kept place by place, prices set by each place's own stock, chains three or four steps long, no galaxy able to supply itself with everything, storage that fills up, freighters that really carry it and can be raided. Do a fuller review of these games before writing any of it.
- [ ] Fleets of dozens, then hundreds, commanded in groups
- [ ] An empire that looks its size: busy traffic, whole regions to run
- [ ] A calmer interface: fewer cards and badges, more of the screen for the world. The owner says it feels like a mobile game
- [ ] 60+ hours, timed galaxy by galaxy after every change (`tests.sh road`)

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
- [ ] The people walking about in rooms all share a few faces and never sit down: seats in the theatre, somebody in the pool
- [ ] Planet jobs have no pictures or insides yet, unlike everything else you build
- [ ] Haulers and bulk carriers look like freighters, and the quarry ship looks like the miner: give each its own hull

Ideas that don't suit the game are not worth adding: no city-building chores, no long lists of tiny choices, no new galaxies.
