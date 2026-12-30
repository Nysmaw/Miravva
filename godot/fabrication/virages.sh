#!/bin/bash
# Argument facultatif pour mesurer une ancienne version importée de projet/.
set -eu
cd "$(dirname "$0")"
profil=$(mktemp -d)
trap 'rm -rf "$profil"' EXIT
for taille in 844x390 390x844; do
  for cadence in 30 60; do
    export XDG_DATA_HOME="$profil/$taille-$cadence" CADENCE=$cadence
    export MIRAVVA_TEST="$XDG_DATA_HOME/godot/app_userdata/Miravva Godot"
    timeout 110 "${GODOT:-godot}" --path "${1:-../projet}" --audio-driver Dummy --resolution "$taille" --fixed-fps "$cadence" --quit-after 5000 --script "$PWD/virages.gd" >"$profil/log" 2>&1 || { tail "$profil/log"; exit 1; }
    cat "$profil/log"
    ! grep -q 'ERROR:' "$profil/log" || exit 1
    grep -Eq 'VIRAGES OK|AVANT OK' "$profil/log"
  done
done
