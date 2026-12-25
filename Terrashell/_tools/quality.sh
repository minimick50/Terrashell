#!/bin/bash
# quality.sh [COMMIT]     every model, picture and sound that has gone, or holds less than it did, since the published game (or since COMMIT).
# nothing listed means nothing was cut down. anything listed has to be looked at beside the old one, and put back if it's in any way worse
cd "$(dirname "${BASH_SOURCE[0]}")/.."; O=${1:-origin/main}; n=0
while read -r _ _ a b s f _; do
  case $f in *meshes/*|*tex/*|*audio/*|*icons/*|*portraits/*|*shaders/*|*fonts/*) ;; *) continue;; esac
  x=$(git cat-file -s "$a" 2>/dev/null || echo 0); if [ "$s" = D ]; then y=0; else y=$(stat -c %s "$(git rev-parse --show-toplevel)/$f" 2>/dev/null || echo 0); fi
  [ "$y" -lt "$x" ] && { echo "$f  $x -> $y"; n=$((n+1)); }
done < <(git diff --raw --no-renames --abbrev=40 "$O" | tr -d ':')
echo "$n cut down since $(git log -1 --format='%h %s' "$O" | cut -c1-70)"; [ $n = 0 ]
