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
# WebP original dans le pack, sans seconde compression à l'import.
cp film/retour_carriere.{gd,ogv} "$t/histoire/"
cp trajet/chemins.json "$t/"
for image in trajet/*.webp; do
 test "$(wc -c <"$image")" -lt 1000000
 cp "$image" "$t/$(basename "$image" .webp).bin"
done
sed 's|^run/main_scene=.*|run/main_scene="res://pont.tscn"|;s/^config\/name=.*/config\/name="Miravva Peinture"/;s/^common\/physics_interpolation=true/common\/physics_interpolation=false/' "$src/project.godot" >"$t/project.godot"
"$godot" --headless --path "$t" --import
"$godot" --headless --path "$t" --export-pack Web "$t/jeu.pck"
mv "$t/jeu.pck" "$out/jeu.bin"
hash=$(git hash-object "$out/jeu.bin")
sed "s/Miravva Duel/Miravva · Vers la carrière/g;s/Chargement du duel/Chargement du trajet/;s/#2b1509/#16384a/g;s/pck:[0-9]*/pck:$(wc -c <"$out/jeu.bin" | tr -d ' ')/;s/version='[^']*'/version='$hash'/" "$base/duel/index.html" >"$out/index.html"
