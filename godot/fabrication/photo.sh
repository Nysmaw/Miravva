#!/bin/bash
# Photos d'une scène : ./photo.sh maison_seule.tscn '[[-1.8,5.8,-0.7,0.2,0.6]]'   (images dans photos/)
cd "$(dirname "$0")"; G=${GODOT:-godot}; command -v $G >/dev/null || { echo "Godot introuvable : donner son chemin dans GODOT"; exit 1; }; export SCENE=$1 VUES=$2 SORTIE=$PWD/photos PIECES=$PWD/pieces; mkdir -p photos
T=$(mktemp -d); cp -r ../projet/. $T/; cp photo.gd $T/; printf '[gd_scene format=3]\n[ext_resource type="Script" path="res://photo.gd" id="1"]\n[node name="Photo" type="Node"]\nscript = ExtResource("1")\n' > $T/photo.tscn
cd $T; timeout 90 $G --headless --import 2>&1 | grep -E "ERROR|Parse"
timeout 90 xvfb-run -a -s "-screen 0 1700x900x24" $G --rendering-driver opengl3 --resolution ${TAILLE:-1266x585} res://photo.tscn 2>&1 | grep -E "^vue|SCRIPT|SHADER|ERROR"; rm -rf "$T"
