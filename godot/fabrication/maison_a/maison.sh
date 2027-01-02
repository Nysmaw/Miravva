#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
G=${GODOT:-godot}
export MAISON_TMP=$(mktemp -d)
trap 'rm -rf "$MAISON_TMP"' EXIT
python3 maison.py "$MAISON_TMP" ../../projet/ville/maison_a
"$G" --headless --path ../../projet --script "$PWD/assembler.gd"
"$G" --headless --path ../../projet --import
