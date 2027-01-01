#!/usr/bin/env bash
# Lancer sur un affichage dédié après l'import des ressources avec Godot 4.6.3.
set -eu
ici="$(cd "$(dirname "$0")" && pwd)"
export TRACE="${2:?indiquer projet et chemin du CSV}"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
export XDG_DATA_HOME="$temp/sauvegarde"
mkdir "$temp/projet"
cp -a "$1"/. "$temp/projet/"
sed -i '/^func borne(p,avant):/a\	var instant=Time.get_ticks_usec()
/^\s*return pos(depart.x,depart.y)/i\	perf_col+=Time.get_ticks_usec()-instant
/^\s*terre.actualiser(distance_sol(p))/i\	var tic=Time.get_ticks_usec()
/^\s*terre.actualiser(distance_sol(p))/a\	perf_sol+=Time.get_ticks_usec()-tic
/^extends/a var perf_sol=0\nvar perf_col=0' "$temp/projet/route3d/sol_pays/sud.gd"
"${GODOT:-godot}" --path "$temp/projet" --fixed-fps 15 --resolution 256x118 --audio-driver Dummy --rendering-method gl_compatibility --script "$ici/profil.gd"
"${GODOT:-godot}" --headless --resolution 256x118 --path "$temp/projet" --script "$ici/premiere.gd"
