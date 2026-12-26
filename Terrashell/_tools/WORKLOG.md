# Worklog

State: IN PROGRESS, stopped by the usage limit on 26 December until 31 December, 12:00. Session 8: 10.2 (the controller and Steam Deck, `pad.gd`) is finished and packed from commit 58dcb981e11bd08b4a6fa808228b32f3e527ebb4, and NOT PUBLISHED. Every test run on the packed game has passed; not yet run: native war peoples warstart lamproad sitting people street books plots wheel assembly closeup closing maps toll newcomer chair meet chase bigjobs bigjobsearly guardians errands radio finds said wakes homeguard . To finish: check out that commit, `pack.sh`, run those on the packed game, push that commit to `main`, `publish.sh`, then the owner's design board (`_tools/board`, its Deck page wants pad_world, pad_chart and pad_fly from `SteamDeck=1 SCREEN=1280x800 tests.sh pad`). Then the list below.

## Quality comes first, always
The owner's words: "quality is mandatory", the whole time. Nothing may ever look, sound or play worse than it did: not the people, their faces, the rooms, cities, ships, space or sound, and not for the sake of size, speed or a deadline.
- Before every release run `quality.sh`. It lists every model, picture and sound that has gone or got smaller since the published game. Anything it lists is looked at beside the old one, and put back if it's in any way worse.
- Before every release, put new pictures of people close to, a few rooms, a city, a ship and the galaxies beside the same pictures from the published game (`sheet.py`), and look at them.
- If a change makes one thing better and another worse, it isn't finished.
- If you can't tell whether something got worse, leave it as it was.

## Every session
1. **Did the last one finish?** Read the state line above and the newest entry below. Then look for yourself: `git status`, `git log origin/next..next`, does `chk.sh` say anything, is a test or a simulation still running, does the version in `project.godot` match what the play link gives (`publish.sh` prints it, and README's first line in the download says it). If a piece of work was cut off, finish it or take it out: never build on something half done. If the folder has gone, clone the repository, check out `next` and run `setup.sh`.
2. Change the state line to IN PROGRESS with what you're about to do, and push it.
3. **Find what needs the most work, by looking and not by guessing.** Take pictures of a part of the game you haven't looked at lately (`tests.sh`, then `sheet.py` to see many at once), read a simulated campaign's log for places where nothing happens or one thing runs out, play the first hour through step by step. Compare the weakest thing you find with the best thing in the game. The list below is where to start. Worst first, biggest gain for a player first.
4. **Polish what is there before adding anything new.** One thing at a time, finished: build it, `chk.sh`, test it, look at the pictures, commit in plain words, push to `next`.
5. **Don't waste space.** Take out what nothing uses, and don't store the same thing twice. There is no size limit and there must never be one: if something good needs the room, it gets the room. Never reduce a model, picture, sound or person to save space.
6. **Release** when there's enough for a player to notice: README's "what's new", version number, `pack.sh`, the full list on the packed game (`tests.sh --exe`, two or three lanes with `lane.sh`), everything passing and the quality checks above done, then push the commit to `main` and run `publish.sh`, which puts up Windows and Linux, downloads both back and compares. If there isn't time for the whole list, leave the published game alone and leave the rest for the next session.
   Give commits by their full number when pushing to `main` (`git push origin <commit>:refs/heads/main`), never through a variable that might be empty: an empty one asks GitHub to delete the branch. Compare the zip with the one that was tested and stop if they differ.
7. **Stop in good time.** Before usage runs low, stop starting things. Push everything, set the state line to FINISHED (or say exactly what is half done and how to carry on), and add an entry: what changed, what was tested, what wasn't, what to do next.

Rules that don't change are in `CLAUDE.md`: old saves load, five galaxies, no new galaxies, the settled looks stay as they are, no portraits painted, nothing personal in the repository.

## What needs the most work (worst first, as things look now)
- [ ] **Play it as it's played.** `newcomer` on two maps after everything. In session 7 it finished the first galaxy for the first time (200 to 220 minutes) and fought its way into the second: 29 places at six hours. Its logs are the best list of faults there is: read what the card says in order, and look for the same two lines taking turns. Next: from six hours on, the stories of the middle galaxies, and the third galaxy.
- [x] Cities went dark ten times in twenty minutes because raiders never went home (10.1). Now about five in forty minutes. Test `raids`, with `FROM=` a saved game, says who did it.
- [ ] **Length.** The owner wants 60 hours. A campaign by arithmetic on the old map was won at 29 and wastes no time; the new map (10.1, 203 places) was at 984 minutes with the fourth galaxy half done when it was last looked at (`road`, carry on with `FROM=`). A real player takes 3 h 20 min for the first galaxy. See where the new map ends, and whether the later galaxies hold up.
- [x] Credits piled up because the card never mentioned the great works, planets, planet jobs or the Wayfarer's rebuilds (10.1). Outfitters take the rest when an expedition is loading.
- [x] The first hour, as a new player sees it (9.7: test `newcomer`). In 9.8 it was played for 80 minutes on six maps (`NEWMIN=80 SEED= GSEED=`), which found lessons that could never end and a card that never said to build warships. A newcomer now ends with about twice the bubbles and fleet. Left: 10,000 credits still pile up by then with little to spend them on, because glass and circuits are what everything waits for.
- [x] The middle of the first galaxy: The Empty Chair fills it from about 1 h 40 to 3 h 15 (9.7). From there to the second galaxy, at 4 h or so, is still mostly captains.
- [x] Rooms: all of them have been rebuilt or refurnished now (the theatre's set and the gun battery in 9.9).
- [x] The enemy's shield pylon and the raiders' toll gate have models worth looking at (9.9). The strongholds (`nemesis`) were looked at and are fine.
- [x] Battles close to: how a big ship dies, wrecks, debris and bars (9.8: tests `breakup`, `gunfight`, `armada`). Hits on bare plate throw sparks, and a falling city's glass shatters (9.9). Engine trails (10.0).
- [ ] The fifth galaxy: in the 9.9 campaign its first thirty places fall ten to sixteen minutes apart with six hosts between them, which is much better. See whether the end of it still slows down.
- [ ] Half the cities in a late empire stand idle because their sheds are full (`BOOKS` lines in a `road` log).
- [ ] Words: every text has been checked by rule for grammar and spelling (9.7), and the first hour's messages read. The rest still want reading for sense and repeats.
- [x] Lines and letters that come round too often: radio and finds (9.8), raids, distress, market and frontier, and news of building work (9.9). `said.json` from a `road` run shows what's left: "is changing over to" is next.
- [ ] Sound: never checked by ear, but levels, clipping and silences can be measured.
- [ ] Speed late in the game, with everything settled (`perf`, `sums`, `brawl`).
- [ ] Models or sounds that nothing uses. (Code nothing uses was taken out in 9.9.)
- [ ] Neighbours can hold a road or a place for ever. The road past them was fixed in 9.9; look for anything else that can only be done on ground of your own.
- [ ] Windows and a real graphics card have never been tried, and can't be from here.

## Entries (newest first)
### 26 December, session 7 (11:05 to 15:00)
The owner's design board made again for 10.0 (19 pages, 66 pictures), then 10.1.
- **Raiders never went home.** One rule had five ways round it. Every time a ship is told to `flee` without `local`, it ends up idle where it stands: use `send_off`. Found by replaying a saved game and printing who was near each city as it fell (test `raids`).
- **The card undid itself:** two ideas that each send the fleet somewhere took turns every 25 seconds, and it never arrived. `off_to()` stops that. Any new idea that sends ships has to ask it.
- **What the card doesn't mention, nobody finds.** It never spoke of five great works, planets or the Wayfarer. When there's a new system, give it an idea in `guide.gd`.
- **Stewards furnish cities** now, all but the Home Cities.
- The new map: old kinds proved the same by hash. Tests that set up a few places by hand can find them with no neighbours on another map.
Published: all 80 tests pass on the packed game, `quality.sh` finds nothing cut down, pictures the same or better. The machine restarted during the list; what had been running was run again.
Next: `newcomer` from six hours on (saves in a session's scratch folder don't last, so play from the start with `SEED=8 GSEED=4141`), and `road` to the end of the new map.
Not tested: Windows, a real graphics card, sound by ear, anything past six hours of real play on the new map.
### 26 December, asked for by the owner (11:00)
Linux version of 10.0 published on `play-linux`, run from the public download as far as the menu. `publish.sh` now does both systems every time: they must always be the same version.
### 26 December, session 6 (08:45 to 09:15)
The second act for the middle galaxies, `guests.gd`: whoever the monster left behind, four homes in as many galaxies, people who are after them, and what they do for you. All five sorts tested from beginning to end with a real battle, and photographed. Not published yet.
Next, in this order: play `newcomer` on past the first galaxy (it has only been watched to three hours); larger later galaxies; how often raids knock cities out; credits with nothing to spend them on. Then the full list and a release.
### 26 December, session 5 (00:45 to 08:45)
Published 10.0. All 77 tests pass on the packed game, `quality.sh` finds nothing cut down, pictures the same or better.
- **The newcomer was taught to do everything the Next card says and left to play for hours.** Before: five places after four hours, and no fleet. After: fourteen to seventeen after three. What it found, in order: advice that couldn't be followed (more ships with no crew for them); hurt ships dragged out of dock; nests nobody counted; fleets arriving a ship at a time; no word on whether you'd win; lost ships keeping their crews' places; guardians two and three never mentioned; fleets called away from a guardian; the biggest ship left behind because heads were counted and not guns.
- **Prove the cause before believing the cure.** A control run was no control because the file the game really runs still had the line in it. Edit `scripts/` as well as `_tools/src` in a copy, or run `chk.sh` there.
- **Tests that fail only on the packed game** were both the tests: one quit outright and crashed the engine on its way out, one played five minutes without a picture and took half a minute to clear up. A log ends early when the packed game is killed, so DONE is lost.
Not tested: Windows, a real graphics card, sound by ear.
### 25 December, session 4 (19:35 to 23:55)
Published 9.9. All 74 tests pass on the packed game, `quality.sh` lists only the two glass shaders whose text moved into a shared file, and the pictures were compared with 9.8's: the same or better.
- **A galaxy that couldn't be finished.** A simulated campaign on 9.8 took nothing for five hours in the third galaxy. The Cantons had taken the last places themselves, and nobody could see past them. The save goes on now, into the fifth galaxy. A quiet `road` log is worth stopping for: `STALLED` lines say so by themselves now, and `stuck` says why.
- **The Next card** told an empire of a thousand cities to build another Home City for most of three hours. The simulation never reads the card, so it prints it now (`CARD`, `NEXT=1`). Read it for every galaxy: this has only been done for the fourth and fifth.
- The toll barge, the pylon, sparks, the glass of a falling city, the gun battery and the theatre, three hundred lines in `say.gd`, and quieter news.
- **Two faults that never got out,** found by filming a city falling: sparks stopped every fireball from being drawn, and whited out the screen in a big one. The full list was stopped, both were mended, and it was run again from the start. Film anything that shares a picture or a material with something else.
Next: read the Next card's history for the first three galaxies (`NEXT=1`, from the beginning); idle cities; engine trails; anything else that needs ground of your own to happen.
Not tested: Windows, a real graphics card, sound by ear.
### 25 December, sessions 2 and 3 (09:15 to 16:20)
Published 9.8. How it was found and what was done:
- **Guardians.** Fighting each with a fleet of the strength on its card (tests `guardians`, `takes`, `gatesreal`) showed the Mirror and the Unheard couldn't be beaten like that. Fixed, and idle ships now know how to fight them. The Throne takes about 1.9 times its base strength; the game gives no number for it, and a real campaign's fleet is about three times it.
- **How ships die.** See 9.8 in `CLAUDE.md`. Fire and debris have to be filmed with every step drawn (`film()`), or the pictures lie.
- **Fleets from afar** are about a quarter less work (test `armada`). The first way of doing it broke gun barrels and domes; only putting the ships under one another at the size they're used (test `midlook`) showed that.
- **The first eighty minutes** on six maps found a lesson that could never end.
- **Words.** 30 radio lines became 264, and 3 survey reports became 38.
Tested: 71 tests on the packed game. `night` failed once: the fleet lost a fight it loses about one time in four in the published game too. The test now sends it in time, and it passed on the packed game when run again. `quality.sh` lists 39: 36 crude far-off ships replaced by the `mid_` ones, and three shaders whose text moved into shared files.
The owner's design board (`boards/terrashell.pdf` in their page repository, attached here as `/home/user/minimick50.github.io`) says which version it shows and counts places, technologies and so on. After a release make it again with `_tools/board/board.py`: check the counts first, look at the pages, and set its size in `games.js`.
When the version goes up, README's first line has to change too: `publish.sh` stops if it hasn't.
A test that finds a loser by luck should give the fleet time to arrive, or try more than once. The scratch clock only runs while commands do, so writing words costs nothing while tests wait.
### 25 December, session 1 (04:10 to 07:05)
Published 9.7. All 63 tests pass on the packed game, `quality.sh` finds nothing cut down, and pictures of people, streets, cities, a fleet, the galaxies and rooms were compared with 9.6: the same or better.
- **The worst fault yet, there since 9.4: nobody could stop the Toll King, the Mother, the Auditor or the Thing Below,** because they moved on in the same moment they arrived. The simulation settles fights by arithmetic and the tests called them beaten without meeting them. Test `meet` sends a real fleet at every sort of visitor.
- The first hour, played by a test player who only does what the Next card says (`newcomer`). Before, it was stuck in one place at 70 minutes for want of glass nobody had mentioned. Now it has beaten the first guardian by about 23 minutes and holds three to five places at 70.
- The Empty Chair, the raiders' second act, for the empty stretch after the Toll King (100 to 210 minutes).
- The bathhouse, chapel, refinery, reactor, laboratory, workshop and archive rebuilt, the observatory refurnished, a fountain, a pond, and doors on every room.
- A campaign on the 9.6 map was played to the end as sums: won, Long Night and all, at 32.3 hours. That is still well short of the 60 the owner wants.
Next, in this order: 9.8 with the beaten captains; look for more faults of the same kind, where the simulation and the tests skip what a player really does (big jobs, duels, the Recall, the Moot from the player's side); the toll gate's own model; the galaxies' length.
Watch out: stop test lanes before starting others, never remove files with a pattern as loose as `fin*`, and don't build models while tests run (four cores: it triples the time).
Not tested: Windows, a real graphics card, sound by ear.
### 25 December, 04:10
Published 9.6. All 60 tests pass on the packed game: 59 in one run, and `native` after its test was corrected, on the final build with nine others. `quality.sh` finds nothing cut down. Pictures of people, rooms, streets, cities, a fleet and the galaxies compared with 9.5: the same. Old saves load.
Found on the way: the Toll King could open a gate under the guns of a fleet (he won't now), and an expedition used to stop every ship leaving home.
Not finished: the campaign on the new map, played as sums, got to 28.3 hours, well into the fifth galaxy, before the machine ran out of memory. It hasn't been seen to the end on the new map. Carry on with `NIGHT=1 FROM=<its last.json>`, with no more than one test beside it.
Not tested: Windows, a real graphics card, sound by ear.
### 25 December, before the first session
9.5 published. 9.6 written: 160 places in new games, four captains, the Toll King, ten technologies, stiffer first two galaxies, and a fix for expeditions that stopped every ship leaving home. Three campaigns simulated on different maps: second galaxy at 4.2 to 4.8 hours, third at 8.9 to 9.9. On the old map the same test player took 5.3 hours to the third.
