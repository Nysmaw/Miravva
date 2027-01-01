#!/usr/bin/env bash
# Ne toucher au jeu livré qu'après validation du paquet indépendant.
set -euo pipefail
cd "$(dirname "$0")/../projet"
G=${GODOT:-godot}
command -v "$G" >/dev/null || { echo "Godot introuvable : donner son chemin dans GODOT" >&2; exit 1; }
M=$PWD/../../monde
V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
controle=$PWD/../fabrication/controle_monde.gd

executer() {
  if ! timeout 180 "$G" --headless "$@" >"$T/log" 2>&1 || grep -Eq '^(SCRIPT )?ERROR:' "$T/log"; then
    cat "$T/log" >&2
    exit 1
  fi
}
executer --import
# Les conversions des scènes héritées ne suivent pas toujours le parent.
rm -rf -- .godot/exported
executer --export-pack Web "$T/jeu.pck"
# Profil vierge pour ne pas dépendre des réglages et sauvegardes du joueur.
export XDG_DATA_HOME="$T/profil"
executer --path "$PWD" --script "$controle" -- source "$T/positions"
cat "$T/log"
grep -qx CONTROLE_MONDE_OK "$T/log"
(
  cd "$T"
  executer --main-pack "$T/jeu.pck" --script "$controle" -- paquet "$T/positions"
  cat "$T/log"
  grep -qx CONTROLE_MONDE_OK "$T/log"
)
mv "$T/jeu.pck" "$M/jeu.bin"
sed -i "s/pck:[0-9]*/pck:$(stat -c%s "$M/jeu.bin")/;s/version='[^']*'/version='$V'/" "$M/index.html"
echo "version $V, $(stat -c%s "$M/jeu.bin") octets"
