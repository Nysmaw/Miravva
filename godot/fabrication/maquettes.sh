#!/usr/bin/env bash
# Générer uniquement après modification de la géométrie statique de la ville.
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
g=${GODOT:-godot}
"${CXX:-c++}" -std=c++17 -O3 maquettes.cpp -o "$tmp/tri"
"$g" --headless --path ../projet -s ../fabrication/maquettes.gd -- "$tmp/source"
"$tmp/tri" <"$tmp/source" >"$tmp/indices"
"$g" --headless --path ../projet -s ../fabrication/maquettes.gd -- "$tmp/indices" produire
