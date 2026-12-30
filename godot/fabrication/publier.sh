#!/bin/bash
# Fabrique la page web dans /monde. Augmenter d'abord config/version dans projet/project.godot.
cd "$(dirname "$0")/../projet"; G=${GODOT:-godot}; command -v $G >/dev/null || { echo "Godot introuvable : donner son chemin dans GODOT"; exit 1; }; M=$PWD/../../monde; V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
timeout 90 $G --headless --import 2>&1 | grep -E "^ERROR"; timeout 90 $G --headless --export-pack Web $M/jeu.pck 2>&1 | grep -E "^ERROR"; mv $M/jeu.pck $M/jeu.bin
sed -i "s/pck:[0-9]*/pck:$(stat -c%s $M/jeu.bin)/;s/version='[^']*'/version='$V'/" $M/index.html; echo "version $V, $(stat -c%s $M/jeu.bin) octets"
