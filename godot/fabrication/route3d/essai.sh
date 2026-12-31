#!/usr/bin/env bash
# Export autonome. Le projet de l'histoire et monde/ ne sont jamais exportés ici.
set -eu
cd "$(dirname "$0")"
base=$(cd ../../.. && pwd)
src=$base/godot/projet
out=$base/route3d
godot=${GODOT:-godot}
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t"/{assets,shaders,histoire,route3d/art,route3d/essai}
cp "$src"/assets/{heros*,visage.png*,peint_bois.jpg*} "$t/assets/"
cp "$src"/shaders/{dessin.gd,mouvement.gdshaderinc,trait.gdshader,commun.gdshaderinc} "$t/shaders/"
cp "$src"/histoire/binome.{gd,bin} "$t/histoire/"
cp "$src"/{commandes.gd,export_presets.cfg} "$t/"
cp "$src"/route3d/{route.gd,sud.gd,pays_eau.gd,hameau.gd,paysage.scn,*.gdshader,*.gdshaderinc} "$t/route3d/"
cp "$src"/route3d/art/* "$t/route3d/art/"
cp "$src"/route3d/essai/{*.gd,*.tscn,*.gdshader} "$t/route3d/essai/"
sed 's/config\/version="7"/config\/version="8"/;s@res://route.tscn@res://route3d/essai/sud.tscn@' project.godot >"$t/project.godot"
"$godot" --headless --path "$t" --import
"$godot" --headless --path "$t" --script "$base/godot/tests/preparer_fort.gd"
test -s "$t/route3d/essai/camp.scn"
du -h "$t"/route3d/essai/*.scn
if [ -n "${VERIFIER:-}" ]; then "$godot" --headless --path "$t" --script "$VERIFIER"; fi
"$godot" --headless --path "$t" --export-pack Web "$t/jeu.pck"
hash=$(git hash-object "$t/jeu.pck")
sed "s/Miravva · Route 3D v[0-9]*/Miravva · Route 3D v8/g;s/pck:[0-9]*/pck:$(wc -c <"$t/jeu.pck")/;s/version='[^']*'/version='$hash'/" "$out/index.html" >"$t/page.html"
tail -c +15000001 "$t/jeu.pck" >"$out/fin.bin"
dd if="$t/jeu.pck" of="$out/suite.bin" bs=7500000 skip=1 count=1 status=none
head -c 7500000 "$t/jeu.pck" >"$out/jeu.bin"
mv "$t/page.html" "$out/index.html"
wc -c "$out"/{index.html,jeu.bin,suite.bin,fin.bin}
