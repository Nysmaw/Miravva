#!/bin/bash
# Fabrique un projet Godot temporaire qui ne contient que le duel, et affiche son dossier.
# Le vrai projet (godot/projet) n'est jamais modifié, sauf les fichiers .import et .uid du duel.
F=$(cd "$(dirname "$0")" && pwd); P=$F/../../projet; T=$(mktemp -d); G=${GODOT:-godot}
command -v "$G" >/dev/null || { echo "Godot introuvable : donner son chemin dans GODOT" >&2; exit 1; }
cp -r "$P/duel" "$T/duel"; cp "$F/projet.godot" "$T/project.godot"; cp "$P/export_presets.cfg" "$T/"; cp "$F"/*.gd "$T/" 2>/dev/null
timeout 110 "$G" --headless --path "$T" --import 2>&1 | grep -E "ERROR|Parse" >&2
(cd "$T/duel" && find . -name '*.import' -o -name '*.uid') | while read -r f; do cp "$T/duel/$f" "$P/duel/$f"; done
echo "$T"
