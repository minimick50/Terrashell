#!/bin/bash
cd /home/claude/game; xvfb-run -a -s "-screen 0 1600x1200x24" /home/claude/tools/Godot_v4.4.1-stable_linux.x86_64 --path . --audio-driver Dummy res://shot.tscn -- "$@" 2>&1 | grep -iE "error|warn|shader" | head -20
