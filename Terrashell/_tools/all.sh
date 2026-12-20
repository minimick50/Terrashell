#!/bin/bash
# every test on the exported Linux build: all.sh <folder>
cd $1; D=~/.local/share/godot/app_userdata/Terrashell/terrashell_claude.json
r(){ TS_TEST=$1 timeout ${2:-170} xvfb-run -a -s "-screen 0 1600x900x24" ./ts --audio-driver Dummy > /tmp/q_$1$3.log 2>&1; echo "$1 $3 exit $? errors $(grep -cE 'SCRIPT ERROR|SHADER ERROR' /tmp/q_$1$3.log) $(grep -E 'old save|home again|CANNOT|fight over|captured|saved|events |kept|previous' /tmp/q_$1$3.log | head -3 | tr '\n' '|' | cut -c1-150)"; }
for v in "" _v2 _v3; do cp /tmp/oldsave$v.json $D; r old 60 $v; done
for t in menu founder early late zoom econ yard fauna jobs evs lev feel faces end prof; do r $t; done; r hush 200; r nem 200; r area 220; date
