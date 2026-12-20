#!/bin/bash
cd /home/claude/game
(STEP=$1 TS_TEST=bwar timeout 560 godot --headless --path . --audio-driver Dummy > /tmp/bw1.log 2>&1) & (STEP=$2 TS_TEST=bwar timeout 560 godot --headless --path . --audio-driver Dummy > /tmp/bw2.log 2>&1) & wait
grep -h "^S\|ERROR" /tmp/bw1.log /tmp/bw2.log | sort | uniq -c | cut -c8-200
