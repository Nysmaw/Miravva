#!/bin/bash
# Tous les essais du duel : les règles, puis des parties entières en hauteur et en largeur.
cd "$(dirname "$0")"; G=${GODOT:-godot}; T=$(./projet.sh) || exit 1
printf '[gd_scene format=3]\n[ext_resource type="Script" path="res://essai_partie.gd" id="1"]\n[node name="Essai" type="Node"]\nscript = ExtResource("1")\n' > "$T/essai.tscn"
F='alsa|vsync|status < 0|audio_server|^$|^Godot'
timeout 60 "$G" --headless --path "$T" -s essai_regles.gd 2>&1 | grep -vE "$F"
for t in "1 390x660" "2 390x844" "3 844x340" "4 932x430"; do set -- $t
 (GRAINE=$1 timeout 130 "$G" --headless --path "$T" --resolution $2 res://essai.tscn 2>&1 | grep -vE "$F" | sed "s/^/[$2] /") & done; wait; rm -rf "$T"
