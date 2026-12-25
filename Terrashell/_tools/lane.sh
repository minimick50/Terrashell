#!/bin/bash
# lane.sh GAMEDIR OUTPREFIX TIMEOUT LANE : one worker on the list in OUTPREFIX.queue. start as many as the machine has room for
G="$1"; O="$2"; TMO="$3"; Q="$O.queue"; R="$O.results"
next(){ ( flock 9; head -1 "$Q"; sed -i 1d "$Q" ) 9>"$Q.lock"; }
mkdir -p "$O$4"; while t=$(next); [ -n "$t" ]; do
  if [ -n "${EXE:-}" ]; then l=$(TS_OUT="$O$4" "$G/_tools/tests.sh" --exe "$EXE" "$t" "$TMO" 2>&1 | tail -1); else l=$(TS_OUT="$O$4" "$G/_tools/tests.sh" "$t" "$TMO" 2>&1 | tail -1); fi
  echo "lane$4  $l" >> "$R"; done; echo "lane$4 finished" >> "$R"
