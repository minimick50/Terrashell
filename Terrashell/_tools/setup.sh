#!/bin/bash
# setup.sh            everything needed to check, test and export the game: Godot 4.4.1, its export templates, a virtual screen
# setup.sh --models   also what the model tools need: Blender as a Python module, numpy and friends, the design exporter's node packages
# Safe to run again, it only fetches what's missing. Made for Ubuntu 24.04 (Claude Code on the web). Not tried on Windows or macOS.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; set -e
if [ "$(uname -s)" != Linux ]; then echo "This script is for Linux. On Windows or macOS install Godot 4.4.1 (standard, not .NET), its export templates and Python 3, then set GODOT to the program. The other scripts should then run from Git Bash, but nobody has tried."; exit 1; fi
V=4.4.1; SUDO=""; [ "$(id -u)" = 0 ] || SUDO=sudo; mkdir -p "$CACHE"; REL="https://github.com/godotengine/godot/releases/download/$V-stable"
if ! command -v xvfb-run >/dev/null || ! ls /usr/share/vulkan/icd.d/lvp_icd* >/dev/null 2>&1; then
  $SUDO apt-get update -qq || true; A=libasound2t64; apt-cache show $A >/dev/null 2>&1 || A=libasound2
  $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq xvfb xauth mesa-vulkan-drivers libvulkan1 libgl1 libx11-6 libxcursor1 libxinerama1 libxrandr2 libxi6 libxrender1 libxext6 libxkbcommon0 libfontconfig1 $A >/dev/null
fi
if [ -z "$GODOT" ] || ! "$GODOT" --version 2>/dev/null | grep -q "^$V.stable"; then
  "$PY" "$TOOLS/fetch.py" "$REL/Godot_v$V-stable_linux.x86_64.zip" "$CACHE" "Godot_v$V-stable_linux.x86_64=godot"; chmod +x "$CACHE/godot"; GODOT="$CACHE/godot"
fi
D="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$V.stable"
[ -s "$D/windows_release_x86_64.exe" ] && [ -s "$D/linux_release.x86_64" ] || "$PY" "$TOOLS/fetch.py" "$REL/Godot_v$V-stable_export_templates.tpz" "$D" templates/version.txt=version.txt templates/linux_release.x86_64=linux_release.x86_64 templates/windows_release_x86_64.exe=windows_release_x86_64.exe
if [ "$1" = --models ]; then
  command -v uv >/dev/null || "$PY" -m pip install -q --break-system-packages uv
  if ! "$CACHE/py313/bin/python" -c "import bpy,cv2,scipy" >/dev/null 2>&1; then
    uv venv -q --clear --python 3.13 "$CACHE/py313"; uv pip install -q --python "$CACHE/py313/bin/python" bpy==5.3.1 numpy scipy shapely mapbox_earcut opencv-python-headless pillow soundfile
  fi
  [ -d "$TOOLS/designs/node_modules" ] || (cd "$TOOLS/designs" && npm ci --silent)
fi
echo "Ready. Godot: $("$GODOT" --version)"
