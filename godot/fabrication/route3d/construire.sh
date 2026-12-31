#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
base=$(cd ../../.. && pwd)
src=$base/godot/projet
out=$base/route3d
godot=${GODOT:-godot}
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t"/{assets,shaders,histoire,ville,art} "$out"
cp "$src"/assets/{heros*,visage.png*} "$t/assets/"
cp "$src"/shaders/{dessin.gd,heros.gdshader,mouvement.gdshaderinc,trait.gdshader} "$t/shaders/"
cp "$src"/ville/soleil.gdshaderinc "$t/ville/"
cp "$src"/histoire/binome.{gd,bin} "$t/histoire/"
cp "$src"/{commandes.gd,export_presets.cfg} route.gd sud.gd pays_eau.gd route.tscn *.gdshader lumiere.gdshaderinc vent.gdshaderinc project.godot "$t/"
mv "$t/gouache.gdshader" "$t/shaders/"
cp "$src"/assets/peint_bois.jpg "$src"/shaders/commun.gdshaderinc art/* "$t/art/"
rm -f "$t/art/bouquet.webp" "$t/art/floraison.svg" "$t/art/terre.jpg"
"$godot" --headless --path "$t" --import
"$godot" --headless --path "$t" --script "$PWD/preparer.gd"
version=$(cut -d'"' -f2 < <(grep '^config/version=' project.godot))
"$godot" --headless --path "$t" --export-pack Web "$t/jeu.pck"
mv "$t/jeu.pck" "$out/jeu.bin"
hash=$(git hash-object "$out/jeu.bin")
sed "s/Miravva Duel/Miravva · Route 3D v$version/g;s/Chargement du duel/Chargement du trajet/;s/#2b1509/#16384a/g;s/pck:[0-9]*/pck:$(wc -c <"$out/jeu.bin" | tr -d ' ')/;s/version='[^']*'/version='$hash'/" "$base/duel/index.html" >"$out/index.html"

# Les trois parties sont chargées ensemble. Le cache et la taille gardent la valeur du paquet complet.
tail -c +15000001 "$out/jeu.bin" >"$out/fin.bin"
dd if="$out/jeu.bin" of="$out/suite.bin" bs=7500000 skip=1 count=1 status=none
head -c 7500000 "$out/jeu.bin" >"$t/debut.bin"
mv "$t/debut.bin" "$out/jeu.bin"
sed "s@return lire('jeu.bin?v='+version).then(b=>new Response(new Blob(b)))@return Promise.all(['jeu.bin','suite.bin','fin.bin'].map(n=>lire(n+'?v='+version))).then(b=>new Response(new Blob(b.flat())))@" "$out/index.html" >"$t/page.html"
mv "$t/page.html" "$out/index.html"
# Le geste utilisateur débloque AudioContext depuis la page elle-même.
# La banque est incluse pour ne pas attendre une seconde requête au premier pas.
test "$(wc -c <pas.pcm)" -eq 105600
base64 <pas.pcm | tr -d '\r\n' >"$t/pas.txt"
awk -v fichier="$t/pas.txt" 'BEGIN{getline audio < fichier} {sub(/__PAS_PCM__/,audio);print}' paysage.js >"$t/pas.js"
sed "/^<script>$/r $t/pas.js" "$out/index.html" >"$t/page.html"
mv "$t/page.html" "$out/index.html"
test "$(wc -c <"$out/index.html")" -gt 5000
test $(($(wc -c <"$out/index.html")+$(wc -c <"$out/jeu.bin")+$(wc -c <"$out/suite.bin")+$(wc -c <"$out/fin.bin"))) -le 24000000
