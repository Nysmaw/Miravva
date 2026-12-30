#!/bin/bash
# Refabrique maison.scn et decor.scn. Besoin de : pip install numpy opencv-python-headless mapbox_earcut trimesh embreex triangle
cd "$(dirname "$0")"; G=${GODOT:-godot}; export PIECES=$PWD/pieces; mkdir -p pieces
python3 maison.py > /tmp/maison.log 2>&1 & A=$!; python3 maison.py loin > /tmp/maison_loin.log 2>&1 || { tail -3 /tmp/maison_loin.log; exit 1; }; wait $A || { tail -3 /tmp/maison.log; exit 1; }
cp fabrique.gd ../projet/; cd ../projet; timeout 90 $G --headless --import 2>&1 | grep -E "^ERROR" | grep -v "\.scn"; timeout 60 $G --headless --script fabrique.gd 2>&1 | grep -E "scene|ERROR|Parse"; rm -f fabrique.gd fabrique.gd.uid
