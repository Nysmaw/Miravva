#!/usr/bin/env bash
# Usage : maison.sh [a longue miroir terrasse]. Sans argument, refait les quatre maisons.
set -euo pipefail
cd "$(dirname "$0")"
G=${GODOT:-godot}
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
V=../../projet/ville/maison_a
[ $# -gt 0 ] || set -- a longue miroir terrasse
for n in "$@"; do
	d=$V; [ "$n" = a ] || d=$V/$n
	mkdir -p "$d" "$T/$n"
	python3 maison.py "$T/$n" "$d" "$n"
	s=res://ville/maison_a; [ "$n" = a ] || s=$s/$n
	MAISON_TMP="$T/$n" MAISON_SORTIE="$s" "$G" --headless --path ../../projet --script "$PWD/assembler.gd"
done
"$G" --headless --path ../../projet --import
