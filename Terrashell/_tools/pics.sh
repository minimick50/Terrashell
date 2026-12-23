#!/bin/bash
# pics.sh [c_mining s_frigate b_chapel ...]   retake the photographs on the interface's cards (icons/pic). No names: all of them.
#   c_ bubbles   s_ ships   b_ buildings   f_ planet jobs   w_ great works ("f_" or "w_" alone takes all of those).   Run it after changing how one of them looks.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; need_godot
if [ $# -gt 0 ]; then PICS="$(IFS=,; echo "$*")" "$TOOLS/tests.sh" pics 900; else
  "$TOOLS/tests.sh" pics 900; fi
"$GODOT" --headless --path "$GAME" --import 2>&1 | grep -E "ERROR" | head -3
