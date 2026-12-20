#!/bin/bash
# tests.sh <runner dir or src> tests...
for t in $2; do if [ "$1" = src ]; then cd /home/claude/game; R="godot --path ."; else cd $1; R=./ts; fi
TS_TEST=$t MIN=8 timeout ${3:-170} xvfb-run -a -s "-screen 0 1600x900x24" $R --audio-driver Dummy > /tmp/q_$t.log 2>&1; echo "$t exit $? errors $(grep -cE 'SCRIPT ERROR|SHADER ERROR' /tmp/q_$t.log) done $(grep -c DONE /tmp/q_$t.log)"; done
