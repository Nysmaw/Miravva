#!/bin/bash
# Fabrique la page web dans /duel. Augmenter d'abord config/version dans projet.godot et VERSION dans duel.gd.
cd "$(dirname "$0")"; G=${GODOT:-godot}; M=$PWD/../../../duel; V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' projet.godot)
grep -q "Duel Godot $V\"" ../../projet/duel/duel.gd || { echo "VERSION dans duel.gd ne correspond pas à $V"; exit 1; }
T=$(./projet.sh) || exit 1; rm -f "$T"/*.gd
timeout 100 "$G" --headless --path "$T" --export-pack Web "$T/jeu.pck" 2>&1 | grep -E "^ERROR"; mv "$T/jeu.pck" "$M/jeu.bin"; rm -rf "$T"
sed -i "s/pck:[0-9]*/pck:$(stat -c%s "$M/jeu.bin")/;s/version='[^']*'/version='$V'/" "$M/index.html"; echo "version $V, $(stat -c%s "$M/jeu.bin") octets"
