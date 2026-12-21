#!/bin/bash
set -e
cd /home/claude/game; python3 ../gdfmt.py; timeout 120 godot --headless --path . --import >/dev/null 2>&1
godot --headless --path . --export-release Windows ../dist/w8/Terrashell/Terrashell.exe 2>&1 | grep -iE "error" | head -5 || true
godot --headless --path . --export-release Linux ../dist/l8/ts 2>&1 | grep -iE "error" | head -5 || true
ls -la ../dist/w8/Terrashell ../dist/l8
