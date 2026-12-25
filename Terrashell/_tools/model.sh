#!/bin/bash
# model.sh name [name ...]    rebuild models and put them in the game (needs setup.sh --models once). Each model is made one of three ways and this finds which:
#   blender   a script in blend/ (Hush ships, boss bodies, props, building decks)          -> meshes/x_std/
#   design    a three.js scene in designs/ (cities, ships, people, vehicles, most things)  -> meshes/x_std/
#   kit       the home-made kit in forge/ (everything else)                                -> meshes/<name>_<level>
# The game uses x_std when a model is there and falls back to the kit's version otherwise.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; need_godot; set -e; F="$TOOLS/forge"; mkdir -p "$F/xout/tex"
bake(){ "$MPY" "$F/glbx.py" "$1" "$F/xout" "$2" "$3"; "$GODOT" --headless --path "$GAME" --script scripts/std_in.gd -- "$3" 2>&1 | grep -E "^ok|ERROR"; }
for n in "$@"; do
  case $n in
    h_fighter|h_frigate|h_cruiser) s="hush $n";;  b_riba) s="rib head";;  b_ribt) s="rib tail";;
    b_manta|b_brood|b_lamp|b_prism) s="bosses2 ${n#b_}";;  b_fort|b_post|b_pylon|b_toll) s="dominion ${n#b_}";;
    o_skim) s="props skim";;  p_lantern|p_cart|p_dish|p_drone|p_wheel|p_ring2) s="props ${n#p_}";;  ax_*) s="annex2 ${n#ax_}";;  y_*) s="neighbours ${n#y_}";;  *) s="";;
  esac
  src=$n; [ "$n" = b_cbell ] && src=b_bell; [ "$n" = b_cvoice ] && src=b_voice
  if [ -n "$s" ]; then echo "$n: blender"; set -- $s; "$MPY" "$TOOLS/blend/$1.py" "$2" 2>&1 | grep -E "^EXPORTED|Error"; bake "$TOOLS/blend/out" "$TOOLS/blend/tf.json" "$n"
  elif grep -q "^ \"$src\":" "$TOOLS/designs/jobs.json"; then echo "$n: design"; node "$TOOLS/designs/exp.js" "$src"; bake "$TOOLS/designs/glb" "$TOOLS/designs/tf.json" "$n"
  else
    L=$(ls "$GAME/meshes" | sed -nE "s/^${n}_([0-9])\.res$/\1/p" | paste -sd,); [ -n "$L" ] || { echo "$n: no such model"; exit 1; }
    echo "$n: kit, levels $L"; "$MPY" "$F/mk.py" "$n" "$L"; "$GODOT" --headless --path "$GAME" --script scripts/import_meshes.gd -- $(for l in ${L//,/ }; do echo "${n}_$l"; done) 2>&1 | grep -E "^${n}|ERROR"
  fi
done
