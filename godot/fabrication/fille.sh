#!/bin/bash
# Godot 4.6.3 sur écran ou Xvfb, projet déjà importé. Python 3 et NumPy.
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export SORTIE="$tmp"
python3 -B fille.py "$tmp"
"${GODOT:-godot}" --path ../projet --resolution 1120x1000 --audio-driver Dummy --script "$PWD/fille.gd"
for vue in face dos profil marche course; do
  cp "$tmp/$vue.jpg" "comparaisons/fille-$vue.jpg"
done
