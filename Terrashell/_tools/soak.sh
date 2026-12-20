#!/bin/bash
# soak.sh minutes "seeds" diff
cd /home/claude/game; for s in $2; do (SEED=$s MIN=$1 DIFF=${3:-1} TS_TEST=soak timeout 540 godot --headless --path . --audio-driver Dummy > /tmp/soak_$s.log 2>&1 &); done; sleep 2; while pgrep -f "audio-driver Dummy" >/dev/null; do sleep 2; done
for s in $2; do echo "=== $s"; grep -v "^$\|Godot\|_set_size\|Nodes with\|set size\|leaked\|cleanup\|clear (\|still in use" /tmp/soak_$s.log | cut -c1-300 | awk '{k=$0; gsub(/[0-9#@]+/,"",k); if(c[k]++<2) print}' | grep -v "^   [0-9]" | head -${4:-60}; done
