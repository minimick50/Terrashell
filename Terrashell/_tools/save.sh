#!/bin/bash
# save.sh "what changed for the player"     check every script, and only if they're all sound commit everything and push it to `next`. TRAILER= adds lines at the end of the message
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd "$GAME"
E=$("$TOOLS/chk.sh" 2>&1 | grep -v "^wrote"); [ -z "$E" ] || { echo "NOT SAVED:"; head -12 <<<"$E" | cut -c1-260; exit 1; }
git add -A; git diff --cached --quiet && { echo "nothing to save"; exit 0; }
git commit -q -m "$1${TRAILER:+

$TRAILER}" && git push -q origin next 2>&1 | grep -iE "rejected|error"; git log --oneline -1; git status -sb | head -1
