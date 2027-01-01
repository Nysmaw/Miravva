#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
base=$(cd ../../.. && pwd)
src=$base/godot/projet
out=$base/peinture
godot=${GODOT:-godot}
if [ -n "${ESSAI:-}" ]; then
 t=$ESSAI
else
 t=$(mktemp -d)
 trap 'rm -rf "$t"' EXIT
fi
mkdir -p "$t"/{assets,shaders,histoire,ville} "$out"
cp "$src"/assets/{heros*,visage.png*} "$t/assets/"
cp "$src"/shaders/{dessin.gd,heros.gdshader,mouvement.gdshaderinc,trait.gdshader} "$t/shaders/"
cp "$src"/ville/soleil.gdshaderinc "$t/ville/"
cp "$src"/histoire/binome.{gd,bin} "$t/histoire/"
cp "$src"/{commandes.gd,export_presets.cfg} pont.gd pont.tscn "$t/"
cp sud/route.webp "$t/decor.bin"
cp sud/rameau.png "$t/feuilles.bin"
cp gouache.gdshader "$t/shaders/"
sed 's|^config/version=.*|config/version="24"|;s|^run/main_scene=.*|run/main_scene="res://pont.tscn"|;s/^config\/name=.*/config\/name="Miravva Peinture"/;s/^common\/physics_interpolation=true/common\/physics_interpolation=false/' "$src/project.godot" >"$t/project.godot"
"$godot" --headless --path "$t" --import
rm -rf -- "${t:?}/.godot/exported"
"$godot" --headless --path "$t" --export-pack Web "$t/jeu.pck"
mv "$t/jeu.pck" "$out/jeu.bin"
hash=$(git hash-object "$out/jeu.bin")
sed "s/Miravva Duel/Miravva · Route du sud v24/g;s/Chargement du duel/Chargement du trajet/;s/#2b1509/#16384a/g;s/pck:[0-9]*/pck:$(wc -c <"$out/jeu.bin" | tr -d ' ')/;s/version='[^']*'/version='$hash'/" "$base/duel/index.html" >"$out/index.html"

# Les trois parties sont chargées ensemble. Le cache et la taille gardent la valeur du paquet complet.
tail -c +15000001 "$out/jeu.bin" >"$out/fin.bin"
dd if="$out/jeu.bin" of="$out/suite.bin" bs=7500000 skip=1 count=1 status=none
head -c 7500000 "$out/jeu.bin" >"$t/debut.bin"
mv "$t/debut.bin" "$out/jeu.bin"
sed "s@return lire('jeu.bin?v='+version).then(b=>new Response(new Blob(b)))@return Promise.all(['jeu.bin','suite.bin','fin.bin'].map(n=>lire(n+'?v='+version))).then(b=>new Response(new Blob(b.flat())))@" "$out/index.html" >"$t/page.html"
mv "$t/page.html" "$out/index.html"
