#!/bin/bash
# copy the current game into the GitHub folder and push it
set -e
cd /home/claude; python3 gdfmt.py >/dev/null
R=/home/claude/games/Terrashell; rm -rf $R; mkdir -p $R/_tools
tar --exclude=.godot -cf - -C game . | tar -xf - -C $R
cp -r src gdfmt.py *.sh board.py $R/_tools/ 2>/dev/null; mkdir -p $R/_tools/forge; cp forge/*.py forge/*.c $R/_tools/forge/; mkdir -p $R/_tools/blend; cp blend/*.py blend/*.sh blend/tf.json $R/_tools/blend/; mkdir -p $R/_tools/designs; cp -r rpw/export.html rpw/exp.js rpw/jobs rpw/lib.js rpw/scenes $R/_tools/designs/
cp dist/w8/Terrashell/README.txt $R/ 2>/dev/null || true
cd /home/claude/games; git add -A >/dev/null; git -c user.name=minimick50 -c user.email=minimick50@users.noreply.github.com commit -qm "$1" || true
git -c push.negotiate=true push -q origin HEAD 2>&1 | tail -2
