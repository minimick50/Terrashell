#!/bin/bash
# Format src into scripts, let Godot import anything new, then parse-check every script. No output = all fine. About 1 to 2 minutes.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; need_godot; cd "$GAME"
"$PY" "$TOOLS/gdfmt.py"
timeout 600 "$GODOT" --headless --path . --import >"$TS_OUT/import.log" 2>&1
one(){ timeout 60 "$GODOT" --headless --path . --check-only --script "scripts/$1.gd" 2>&1 | grep -A1 "SCRIPT ERROR" | paste - - | sed 's/ *at: GDScript::reload//'; }
export -f one; export GODOT
# as many at once as there are processors
L="$(ls scripts/*.gd | xargs -n1 basename | sed 's/\.gd$//' | grep -vE '^(_|glb_in$|std_in$|import_meshes$|shot$|sheet$)')"
echo "$L" | xargs -P "$( (nproc || echo 2) 2>/dev/null )" -I{} bash -c 'one {}'
