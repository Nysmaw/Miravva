#!/bin/bash
# Godot 4.6.3, sous Linux avec écran ou Xvfb. Lancer après l'import du projet.
set -eu
cd "$(dirname "$0")"
profil=$(mktemp -d)
trap 'rm -rf "$profil"' EXIT
export XDG_DATA_HOME="$profil"
export MIRAVVA_TEST="$profil/godot/app_userdata/Miravva Godot"
export LC_ALL=C.UTF-8
essai() {
  timeout 150 "${GODOT:-godot}" --path ../../projet --audio-driver Dummy --resolution "$1" --fixed-fps 10 --quit-after 950 --script "$PWD/essai.gd" >"$profil/log" 2>&1 || { cat "$profil/log"; exit 1; }
  cat "$profil/log"
  ! grep -q 'ERROR:' "$profil/log" || exit 1
  grep -q "$2" "$profil/log"
}
for taille in 844x390 390x844; do
  essai "$taille" 'OK GARDIEN'
  essai "$taille" 'RESTART OK'
done
# Une fin V10, une sortie au milieu de la leçon, puis une reprise.
printf '[ouverture]\netape="termine"\nprenom="Éloïse"\n' >"$MIRAVVA_TEST/histoire.cfg"
ROTATION=1 INTERROMPRE=1 essai 844x390 'ARRÊT lecon'
grep -q 'REPRISE retour Éloïse' "$profil/log"
ROTATION=1 essai 844x390 'OK GARDIEN'
grep -q 'REPRISE lecon Éloïse' "$profil/log"
essai 390x844 'RESTART OK'
# Les versions 12 et 13 ont exactement la même sauvegarde de fin.
for paire in 'termine retour' 'punition punition' 'trajet trajet' 'salle salle' 'rangement salle' 'decouverte salle' 'carte_avva carte_avva' 'fin fin'; do
  set -- $paire
  printf '[ouverture]\netape="%s"\nprenom="Éloïse"\nmur_appris=true\n' "$1" >"$MIRAVVA_TEST/histoire.cfg"
  if [ "$1" = carte_avva ] || [ "$1" = fin ]; then
    printf 'parchemin_eaux=true\ncarte_avva=true\n' >>"$MIRAVVA_TEST/histoire.cfg"
  fi
  ETAPE="$2" essai 390x844 "REPRISE OK $2"
done
