cd /home/claude/game; TS_TEST=$1 timeout ${2:-150} xvfb-run -a -s "-screen 0 1600x900x24" godot --path . --audio-driver Dummy 2>&1 | grep -vE "^$|Vulkan|Godot Engine|V-Sync" | head -70
