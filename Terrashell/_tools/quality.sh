#!/bin/bash
# quality.sh [COMMIT]     every model, picture and sound that has gone, or holds less than it did, since the published game (or since COMMIT).
# a file that is only smaller on disk is opened, and so is the old one: a model is worse if it has fewer points or triangles, a picture if it is less wide or tall. sounds, icons and the rest go by size.
# nothing cut down means exactly that. anything listed as CUT has to be put back, or be looked at beside the old one and be plainly better
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; need_godot; cd "$GAME"; O=${1:-origin/main}; n=0; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; P=()
while read -r _ _ a b s f _; do
  case $f in *meshes/*|*tex/*|*audio/*|*icons/*|*portraits/*|*shaders/*|*fonts/*) ;; *) continue;; esac
  x=$(git cat-file -s "$a" 2>/dev/null || echo 0); w="$REPO/$f"; if [ "$s" = D ]; then y=0; else y=$(stat -c %s "$w" 2>/dev/null || echo 0); fi
  if [ "$y" -lt "$x" ]; then case $f in
    *.res|*.webp|*.png) if [ "$y" -gt 0 ]; then o="$T/${#P[@]}_$(basename "$f")"; git cat-file blob "$a" > "$o"; P+=("$o" "$w"); continue; fi;; esac
    echo "CUT  $f  $x -> $y bytes"; n=$((n+1)); fi
done < <(git diff --raw --no-renames --abbrev=40 "$O" | tr -d ':')
if [ ${#P[@]} -gt 0 ]; then
  L=$("$GODOT" --headless --path "$GAME" --script "$TOOLS/points.gd" -- "${P[@]}" 2>/dev/null | grep ^HOLDS)
  for ((i=1;i<${#P[@]};i+=2)); do
    r=$(grep -F "HOLDS ${P[i]} " <<<"$L" | head -1); set -- ${r#"HOLDS ${P[i]} "}; f=${P[i]#"$REPO/"}
    if [ -z "${4:-}" ] || [ "$1" = 0 ] || [ "$3" -lt "$1" ] || [ "$4" -lt "$2" ]; then echo "CUT  $f  ${1:-?} x ${2:-?} -> ${3:-?} x ${4:-?}"; n=$((n+1)); else echo "same or more in it: $f  $1 x $2 -> $3 x $4"; fi
  done
fi
echo "$n cut down since $(git log -1 --format='%h %s' "$O" | cut -c1-70)"; [ $n = 0 ]
