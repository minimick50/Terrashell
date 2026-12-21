# Shared by every script in this folder:  . "$(dirname "${BASH_SOURCE[0]}")/env.sh"
# Nothing here depends on where the repository sits. Override any of these from outside if you need to.
#   GODOT   the Godot 4.4.1 program          (default: godot on the PATH, or the copy setup.sh fetched)
#   PY      Python 3 with numpy and friends  (default: python3 or python)
#   TS_OUT  where logs, pictures and test saves go (default: /tmp/terrashell). Give every agent its own.
TOOLS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; GAME="$(dirname "$TOOLS")"; REPO="$(dirname "$GAME")"; BUILD="$REPO/build"
CACHE="${TERRASHELL_CACHE:-$HOME/.cache/terrashell}"
if [ -z "${GODOT:-}" ]; then if [ -x "$CACHE/godot" ]; then GODOT="$CACHE/godot"; else GODOT="$(command -v godot || true)"; fi; fi
if [ -z "${PY:-}" ]; then for p in python3 python; do "$p" -c "import sys; sys.exit(sys.version_info<(3,9))" >/dev/null 2>&1 && PY=$p && break; done; fi
MPY="$CACHE/py313/bin/python"; [ -x "$MPY" ] || MPY="${PY:-}"   # Python for the model tools: has Blender, numpy and the rest (setup.sh --models)
export TS_OUT="${TS_OUT:-${TMPDIR:-/tmp}/terrashell}"; mkdir -p "$TS_OUT"
export TS_SAVES="${TS_SAVES:-$TOOLS/saves/}"
need_godot(){ [ -n "$GODOT" ] || { echo "Godot 4.4.1 not found. Run _tools/setup.sh, or set GODOT to the program."; exit 1; }; }
# run something that opens a window: on the real screen if there is one, otherwise on a virtual one
windowed(){ if [ "$(uname -s)" = Linux ] && [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then xvfb-run -a -s "-screen 0 ${SCREEN:-1600x900}x24" "$@"; else "$@"; fi; }
# tests keep their saves and settings out of the real game's folder, so running them never touches anyone's save
sandbox(){ XDG_DATA_HOME="$TS_OUT/home" APPDATA="$TS_OUT/home" "$@"; }
