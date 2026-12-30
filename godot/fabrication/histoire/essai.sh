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
  timeout 150 "${GODOT:-godot}" --path ../../projet --audio-driver Dummy --resolution "$1" --fixed-fps 10 --quit-after 3400 --script "$PWD/essai.gd" >"$profil/log" 2>&1 || { cat "$profil/log"; exit 1; }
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
for paire in 'termine retour' 'punition punition' 'trajet trajet' 'salle salle' 'rangement salle' 'decouverte salle' 'carte_avva carte_avva' 'fin fin' 'v14 retour' 'invitation invitation' 'lecon_pluie lecon_pluie' 'apres_pluie apres_pluie' 'carte_pluie carte_pluie'; do
  set -- $paire
  etape=$1
  if [ "$1" = v14 ]; then etape=termine; fi
  printf '[ouverture]\netape="%s"\nprenom="Éloïse"\nmur_appris=true\n' "$etape" >"$MIRAVVA_TEST/histoire.cfg"
  if [[ "$1" =~ ^(v14|carte_avva|fin|invitation|.*_pluie)$ ]]; then
    printf 'parchemin_eaux=true\ncarte_avva=true\n' >>"$MIRAVVA_TEST/histoire.cfg"
  fi
  if [ "$1" = fin ]; then printf 'rapport_fait=true\nelementaire_gagne=true\npluie_apprise=true\ncristal_appel=true\nbinome="Léa"\n' >>"$MIRAVVA_TEST/histoire.cfg"; fi
  ETAPE="$2" essai 390x844 "REPRISE OK $2"
done
# Une fin V17 doit rouvrir le trajet vers le marché. Vérifier ensuite chaque reprise.
for etape in termine marche maison enveloppe lettre lettre_suite prospecteur accueil explication remise cristal; do
  printf '[ouverture]\netape="%s"\nprenom="Éloïse"\nmur_appris=true\nparchemin_eaux=true\ncarte_avva=true\npluie_apprise=true\n' "$etape" >"$MIRAVVA_TEST/histoire.cfg"
  if [ "$etape" = cristal ]; then printf 'cristal_appel=true\n' >>"$MIRAVVA_TEST/histoire.cfg"; fi
  if [ "$etape" = termine ]; then etape=marche; fi
  ETAPE="$etape" SUD_REPRISE=1 essai 390x844 "REPRISE OK $etape"
done
# Fin V19 et sauvegardes intermédiaires de la reconnaissance.
for etape in termine binome rencontre course_pont presentation passage chemin elementaire; do
  printf '[ouverture]\netape="%s"\nprenom="Éloïse"\nmur_appris=true\nparchemin_eaux=true\ncarte_avva=true\npluie_apprise=true\ncristal_appel=true\n' "$etape" >"$MIRAVVA_TEST/histoire.cfg"
  case "$etape" in
    termine) etape=binome ;;
    passage|chemin|elementaire) printf 'binome="Léa"\n' >>"$MIRAVVA_TEST/histoire.cfg" ;;
  esac
  ETAPE="$etape" essai 390x844 "REPRISE OK $etape"
done
# Partie terminée en V20, combat interrompu, dialogue après victoire et carte.
for etape in termine combat victoire gain; do
  printf '[ouverture]\netape="%s"\nprenom="Éloïse"\nmur_appris=true\nparchemin_eaux=true\ncarte_avva=true\npluie_apprise=true\ncristal_appel=true\nbinome="Léa"\n' "$etape" >"$MIRAVVA_TEST/histoire.cfg"
  if [ "$etape" = termine ]; then etape=elementaire; fi
  ETAPE="$etape" essai 390x844 "REPRISE OK $etape"
done
# Fin en version 21, guidage en ville et chacune des répliques du Conseil.
for etape in termine rapport rapport_1 rapport_2 rapport_3; do
  printf '[ouverture]\netape="%s"\nprenom="Éloïse"\nmur_appris=true\nparchemin_eaux=true\ncarte_avva=true\npluie_apprise=true\ncristal_appel=true\nbinome="Léa"\nelementaire_gagne=true\n' "$etape" >"$MIRAVVA_TEST/histoire.cfg"
  if [ "$etape" = termine ]; then
    essai 390x844 'REPRISE V21 OK'
  else
    ETAPE="$etape" essai 390x844 "REPRISE OK $etape"
  fi
done
