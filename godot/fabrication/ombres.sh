#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
G=${GODOT:-godot}
export OMBRES_TMP=$(mktemp -d)
trap 'rm -rf "$OMBRES_TMP"' EXIT
"$G" --headless --path ../projet --import
runner=()
if [[ "$(uname)" == Linux && -z "${DISPLAY:-}" ]]; then runner=(xvfb-run -a); fi
"${runner[@]}" "$G" --rendering-driver opengl3 --audio-driver Dummy --disable-render-loop --path ../projet --script "$PWD/ombres.gd"
python3 ombres.py "$OMBRES_TMP" ../projet/ville
"$G" --headless --path ../projet --import
