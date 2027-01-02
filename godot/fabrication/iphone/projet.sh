#!/bin/bash
# Fabrique le projet Xcode de l'application iPhone dans le dossier donné. Demande Godot 4.6.3 et ses modèles d'export.
# Travaille sur une copie : godot/projet et monde/ ne sont jamais modifiés.
# EQUIPE = identifiant d'équipe Apple (factice pour un essai sans signature), ENVOI = numéro d'envoi à Apple.
set -euo pipefail
F=$(cd "$(dirname "$0")" && pwd); G=${GODOT:-godot}; EQUIPE=${EQUIPE:-ABCDE12345}; ENVOI=${ENVOI:-1}
mkdir -p "$1"; SORTIE=$(cd "$1" && pwd); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp -R "$F/../../projet/." "$T/"; rm -rf "$T/.godot"; cp "$F/icone.png" "$T/"
VERSION=$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$T/project.godot")
awk -v numero="$ENVOI" '{print} /^\[application\]$/{print "config/envoi=" numero}' "$T/project.godot" > "$T/p" && mv "$T/p" "$T/project.godot"
sed "s/@EQUIPE@/$EQUIPE/;s/@VERSION@/$VERSION/;s/@ENVOI@/$ENVOI/" "$F/reglage.cfg" >> "$T/export_presets.cfg"
# L'export iPhone exige ce format d'images. Réglé ici seulement, le jeu web n'en a pas besoin.
sed -e 's/import_etc2_astc=false/import_etc2_astc=true/' -e 's/^config\/name=.*/config\/name="Miravva"/' "$T/project.godot" > "$T/p" && mv "$T/p" "$T/project.godot"
"$G" --headless --path "$T" --import
"$G" --headless --path "$T" --export-"${MODE:-release}" iPhone "$SORTIE/Miravva.ipa"
test -d "$SORTIE/Miravva.xcodeproj"
echo "Projet Xcode prêt, version 0.$VERSION, envoi $ENVOI"
