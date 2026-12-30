#!/bin/bash
# Photos du duel : ./photo.sh dossier 780x1328   (il faut xvfb sur une machine sans écran)
cd "$(dirname "$0")"; mkdir -p "$1"; export SORTIE=$(cd "$1" && pwd); T=$(./projet.sh) || exit 1
printf '[gd_scene format=3]\n[ext_resource type="Script" path="res://photo.gd" id="1"]\n[node name="Photo" type="Node"]\nscript = ExtResource("1")\n' > "$T/photo.tscn"
timeout 100 xvfb-run -a -s "-screen 0 2600x1800x24" "${GODOT:-godot}" --path "$T" --rendering-driver opengl3 --resolution "${2:-780x1328}" res://photo.tscn 2>&1 | grep -E "ERROR|SHADER|at:"; rm -rf "$T"
