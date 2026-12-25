# Worklog

State: IN PROGRESS. 9.6 (a longer beginning) is built from commit 7f47895 and is going through the full test list on the packed game. Not published yet.

## Every session
1. **Did the last one finish?** Read the state line above and the newest entry below. Then look for yourself: `git status`, `git log origin/next..next`, does `chk.sh` say anything, is a test or a simulation still running, does the version in `project.godot` match what the play link gives (`publish.sh` prints it, and README's first line in the download says it). If a piece of work was cut off, finish it or take it out: never build on something half done. If the folder has gone, clone the repository, check out `next` and run `setup.sh`.
2. Change the state line to IN PROGRESS with what you're about to do, and push it.
3. **Find what needs the most work, by looking and not by guessing.** Take pictures of a part of the game you haven't looked at lately (`tests.sh`, then `sheet.py` to see many at once), read a simulated campaign's log for places where nothing happens or one thing runs out, play the first hour through step by step. Compare the weakest thing you find with the best thing in the game. The list below is where to start. Worst first, biggest gain for a player first.
4. **Polish what is there before adding anything new.** One thing at a time, finished: build it, `chk.sh`, test it, look at the pictures, commit in plain words, push to `next`.
5. **Watch the size.** The 9.6 zip is 238 MB. A release should not grow by more than a few MB without a good reason, and anything that isn't used comes out. Never make the game look or sound worse to save space.
6. **Release** when there's enough for a player to notice: README's "what's new", version number, `pack.sh`, the full list on the packed game (`tests.sh --exe`, two or three lanes with `lane.sh`), everything passing, then push the commit to `main` and run `publish.sh`, which downloads it back and compares. If there isn't time for the whole list, leave the published game alone and leave the rest for the next session.
7. **Stop in good time.** Before usage runs low, stop starting things. Push everything, set the state line to FINISHED (or say exactly what is half done and how to carry on), and add an entry: what changed, what was tested, what wasn't, what to do next.

Rules that don't change are in `CLAUDE.md`: old saves load, five galaxies, no new galaxies, the settled looks stay as they are, no portraits painted, nothing personal in the repository.

## What needs the most work (worst first, as things look now)
- [ ] The first hour, as a new player sees it. Nobody has looked at it step by step since the map grew. Is there always something to do, does every message make sense, is anything on screen before it means anything?
- [ ] The middle of the first galaxy: the test player goes 20 to 30 minutes between captains. Is there enough else going on?
- [ ] Rooms: bathhouse (flat grey water, six-sided lanterns), chapel, refinery and archive next to the greenhouse and the new gun battery. The lower half of several rooms is very dark.
- [ ] The enemy's shield pylon and the Dominion's own strongholds (`nemesis`) beside the new fortresses. Raider toll gates use the Dominion's outpost in black: they could be the raiders' own.
- [ ] Battles close to: hits, wrecks, engine trails, how a big ship dies.
- [ ] The fifth galaxy is ten hours, and its last places are fought at even odds half an hour apart.
- [ ] Half the cities in a late empire stand idle because their sheds are full (`BOOKS` lines in a `road` log).
- [ ] Words: read every message, event and tooltip once for sense, length and repeats.
- [ ] Sound: never checked by ear, but levels, clipping and silences can be measured.
- [ ] Speed late in the game, with everything settled (`perf`, `sums`, `brawl`).
- [ ] Dead code and unused models or sounds, for size.
- [ ] Windows and a real graphics card have never been tried, and can't be from here.

## Entries (newest first)
### 25 December, before the first session
9.5 published. 9.6 written: 160 places in new games, four captains, the Toll King, ten technologies, stiffer first two galaxies, and a fix for expeditions that stopped every ship leaving home. Three campaigns simulated on different maps: second galaxy at 4.2 to 4.8 hours, third at 8.9 to 9.9. On the old map the same test player took 5.3 hours to the third.
