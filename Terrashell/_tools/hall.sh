cd /home/claude/game; SZ=1200 xvfb-run -a -s "-screen 0 1600x1200x24" godot --path . --audio-driver Dummy res://shot.tscn -- "$@" 2>&1 | grep -iE "script error" | head
