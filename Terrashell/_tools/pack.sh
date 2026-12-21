#!/bin/bash
# pack.sh [version]    export the game into build/ (next to the Terrashell folder): the Windows zip to give to someone, and a Linux build for testing
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; need_godot; set -e; cd "$GAME"
V="${1:-$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)}"; "$PY" "$TOOLS/gdfmt.py"; "$GODOT" --headless --path . --import >"$TS_OUT/import.log" 2>&1
one(){ mkdir -p "$BUILD/$1/Terrashell/portraits"; rm -f "$BUILD/$1/Terrashell/$3"; "$GODOT" --headless --path . --export-release "$2" "$BUILD/$1/Terrashell/$3" >"$TS_OUT/export_$1.log" 2>&1 || true
  [ -s "$BUILD/$1/Terrashell/$3" ] || { echo "The $2 export failed, see $TS_OUT/export_$1.log"; exit 1; }; cp README.txt "$BUILD/$1/Terrashell/"; cp portraits/*.png "$BUILD/$1/Terrashell/portraits/"; }
one windows Windows Terrashell.exe; one linux Linux terrashell; chmod +x "$BUILD/linux/Terrashell/terrashell"
Z="$BUILD/Terrashell_v${V}_Windows.zip"; rm -f "$Z"; cd "$BUILD/windows"; "$PY" -m zipfile -c "$Z" Terrashell; ls -la "$Z" "$BUILD/linux/Terrashell/terrashell"
