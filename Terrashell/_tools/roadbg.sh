#!/bin/bash
cd /home/claude/game; for q in $1; do TS_TEST=road PACE=${q%:*} DIFF=${q#*:} nohup timeout 1500 godot --headless --path . --audio-driver Dummy > /tmp/r_$q.log 2>&1 & done
