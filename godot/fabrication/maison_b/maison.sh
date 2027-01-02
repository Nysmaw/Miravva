#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
export MAISON_TMP=$(mktemp -d)
trap 'rm -rf "$MAISON_TMP"' EXIT
python3 volumes.py "$MAISON_TMP" ../../projet/ville/maison_b
"${GODOT:-godot}" --headless --path ../../projet --script "$PWD/assembler.gd"
"${GODOT:-godot}" --headless --path ../../projet --import
