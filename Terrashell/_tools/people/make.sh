#!/bin/bash
# make.sh    build the game's people again: fetches who and what it needs from Microsoft's Rocketbox library (about 1.5 GB, kept in ~/.cache/terrashell/people), then take.py, moves.py, make.py, build.gd
# needs setup.sh --models. who's in it, their clothes and their movements are the lists WHO, C and CLIPS in make.py
. "$(dirname "${BASH_SOURCE[0]}")/../env.sh"; set -e; need_godot
D="$CACHE/people"; H="$TOOLS/people"; B="$CACHE/py313/bin/python"; L=https://github.com/microsoft/Microsoft-Rocketbox; mkdir -p "$D/x" "$D/mv" "$D/out"; cd "$D"
[ -d list ] || GIT_LFS_SKIP_SMUDGE=1 git clone -q --depth 1 --filter=blob:none --no-checkout $L list; git -C list ls-tree -r HEAD --name-only | grep ^Assets > all.txt
N=$(sed -n "s/^ ('\([A-Za-z]*_[A-Za-z]*_[0-9]*\)',\[.*/\1/p" "$H/make.py" | sort -u); M=$(sed -n '/^CLIPS=/,/\]$/p' "$H/make.py" | grep -oE "'[a-z_]+_?[a-z0-9_]*'" | tr -d "'" | grep _ | sort -u)
for n in $N; do grep -E "^Assets/Avatars/.*/$n/(Export/$n\.fbx|Textures/.*_color(_a)?\.tga)$" all.txt; done > want.txt; for m in $M; do grep -E "/[mf]_$m\.max\.fbx$" all.txt | grep -v _xyz/ || true; done >> want.txt
xargs -P 10 -I{} sh -c 'mkdir -p "src/$(dirname {})"; [ -s "src/{}" ] || curl -sS --retry 3 -o "src/{}" "https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/HEAD/{}"' < want.txt
"$B" "$H/take.py" src x $N | grep TOOK; "$B" "$H/moves.py" src mv $(for m in $M; do echo m_$m f_$m; done) | grep MOVE; "$B" "$H/make.py" src x mv out | grep -E "MADE|MOVES|nothing"
cp out/hi/*.webp "$GAME/tex/people/hi/"; cp out/lo/*.webp "$GAME/tex/people/lo/"; for f in "$GAME"/tex/people/??/*.webp; do [ -f "$f.import" ] || printf '[remap]\n\nimporter="keep"\n' > "$f.import"; done
"$GODOT" --headless --path "$GAME" --script "$H/build.gd" -- "$D/out" | grep -E "people|moves"
