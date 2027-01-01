#!/bin/bash
# Refabrique une ou plusieurs maisons : ./maison.sh maison maison_tour   (sans rien : toutes)
# Besoin de : pip install numpy opencv-python-headless mapbox_earcut trimesh embreex triangle shapely matplotlib
cd "$(dirname "$0")"; G=${GODOT:-godot}; command -v $G >/dev/null || { echo "Godot introuvable : donner son chemin dans GODOT"; exit 1; }; export PIECES=$PWD/pieces; mkdir -p pieces
if [ $# = 0 ]; then set -- $(ls maison*.py phare.py ilot.py | sed 's/\.py$//'); fi; export NOMS="$*"; P=()
for n in "$@"; do python3 $n.py > /tmp/$n.log 2>&1 & P+=($!); python3 $n.py loin > /tmp/${n}_loin.log 2>&1 & P+=($!); done
for p in "${P[@]}"; do wait $p || { echo "Une maison n'a pas pu être fabriquée, voir /tmp/*.log"; exit 1; }; done
trap 'rm -f "$PIECES"/{maison,maison_tour,taverne}_{distance,proche}.bin' EXIT
python3 compacte.py "$@" || exit 1
cp fabrique.gd ../projet/; cd ../projet; timeout 90 $G --headless --import 2>&1 | grep -E "^ERROR" | grep -v "\.scn"; timeout 60 $G --headless --script fabrique.gd 2>&1 | grep -E "scene|ERROR|Parse"; rm -f fabrique.gd fabrique.gd.uid
