#!/bin/bash
# usage: road.sh "pace:diff pace:diff"
cd /home/claude/game
for q in $1; do (TS_TEST=road PACE=${q%:*} DIFF=${q#*:} timeout ${2:-570} godot --headless --path . --audio-driver Dummy > /tmp/r_$q.log 2>&1 &) ; done
sleep 2; while pgrep -f "audio-driver Dummy" >/dev/null; do sleep 2; done
for q in $1; do echo "== $q"; grep -E "min|STALL|ERROR|at:|end|hit" /tmp/r_$q.log | grep -v "_set_size\|cleanup\|clear (\|resources still" | cut -c1-${3:-330} | awk '!s[$0]++' | head -${4:-40}; done
