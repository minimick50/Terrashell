#!/bin/bash
# tests.sh "names" [seconds each]             run tests on the project
# tests.sh --exe PROGRAM "names" [seconds]    run them on an exported build
# tests.sh --list                             what there is
# HEADLESS=1 tests.sh "road"                   no window: for the long simulations (road, soak, pace), which take PACE, DIFF, SEED and MIN
# FPS=20                                       every frame counts as a twentieth of a second, so sparks and smoke move as they do in play. breakup and gunfight always run like that
# Each test prints what it found to $TS_OUT/q_<name>.log and saves pictures as $TS_OUT/t_<picture>.png.
# A test passes when its log has DONE and no script or shader errors (nor two materials of one model at odds over what they share); read the log to see whether the numbers make sense.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
ALL="menu early world econ late gal rooms cine bosses foes guide snd annex ending tour held old reskin roads lines review bay domes fly sights mech saga feats near photo vey tales sleep haul front levels convoy perf chain native throne war fleets peoples stewards warstart recall lamproad sitting night people street books plots wheel assembly closeup closing maps toll newcomer chair meet chase bigjobs bigjobsearly guardians errands breakup radio finds said governors citydown wakes fitted homeguard guests raids outfit pad mash"
if [ "$1" = --list ]; then echo "standard run: $ALL"; echo "everything:   $(grep -oE '"[a-z0-9_]+" in want' "$TOOLS/src/test.gd" | sort -u | sed 's/ in want//; s/"//g' | tr '\n' ' ')"; exit; fi
EXE=""; if [ "$1" = --exe ]; then EXE="$2"; shift 2; else need_godot; fi
[ "$1" = all ] && set -- "$ALL" "$2"
cd "$GAME"; bad=0
for t in $1; do
  if [ -n "$EXE" ]; then R=("$EXE"); else R=("$GODOT" --path .); fi
  # long fights, and anything else that never takes a picture, have no need of a window
  h=${HEADLESS:-}; case $t in chase|meet|bigjobs|bigjobsearly|guardians|errands|takes|gatesreal|governors|mash) h=1;; esac
  W=windowed; [ -n "$h" ] && W=env && R+=(--headless)
  f=${FPS:-}; case $t in breakup|gunfight) f=${f:-20};; esac
  [ -n "$f" ] && R+=(--fixed-fps "$f")
  grep -q "\"$t\" in want" "$TOOLS/src/test.gd" || { echo "FAIL  $t  there's no such test"; bad=1; continue; }
  s=$(date +%s); TS_TEST=$t MIN=${MIN:-8} sandbox $W timeout "${2:-600}" "${R[@]}" --audio-driver Dummy >"$TS_OUT/q_$t.log" 2>&1; x=$?
  e=$(grep -cE 'SCRIPT ERROR|SHADER ERROR|same instance shader uniform' "$TS_OUT/q_$t.log"); d=$(grep -c '^DONE' "$TS_OUT/q_$t.log")
  if [ "$d" -gt 0 ] && [ "$e" = 0 ]; then r=pass; else r=FAIL; bad=1; fi
  echo "$r  $t  $(( $(date +%s)-s ))s  errors $e  exit $x"
done
exit $bad
