cd /home/claude/game; TS_TEST=pace PACE=${1:-1} timeout ${2:-400} godot --headless --path . --audio-driver Dummy 2>&1 | grep -vE "^$|WARN|Godot Engine|     at|size,|still in use"
