#!/bin/bash
# blend/out/<name>.glb -> forge/xout (baked) -> game/meshes/x_std/<name>.res
cd /home/claude/forge && python3 glbx.py /home/claude/blend/out /home/claude/forge/xout /home/claude/blend/tf.json "$@" 2>&1 | grep -v "^$" | tail -n 40
cd /home/claude/game && timeout 600 godot --headless --path . --script scripts/std_in.gd -- "$@" 2>&1 | grep -E "^ok|ERROR"
