#!/bin/bash
# Godot 4.6.3, après l'import. PHOTOS=/chemin pour conserver les vues.
set -eu
cd "$(dirname "$0")"
profil=$(mktemp -d)
trap 'rm -rf "$profil"' EXIT
export XDG_DATA_HOME="$profil"
export MIRAVVA_TEST="$profil/godot/app_userdata/Miravva Godot"
dossier=${PHOTOS:-"$profil/vues"}
unset PHOTOS
essai() {
  timeout 200 "${GODOT:-godot}" --path ../projet --audio-driver Dummy --fixed-fps 30 --resolution "$1" --quit-after 4500 --script "$PWD/marche.gd" >"$profil/log" 2>&1 || { cat "$profil/log"; exit 1; }
  cat "$profil/log"
  ! grep -q 'ERROR:' "$profil/log" || exit 1
  grep -q 'MARCHE OK' "$profil/log"
}
for taille in 844x390 390x844; do essai "$taille"; done
for taille in 1280x720 540x960; do
  mkdir -p "$dossier/$taille"
  PHOTOS="$dossier/$taille" essai "$taille"
done
