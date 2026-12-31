#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
export MIRAVVA_PRIX="$PWD/v27/paiements.json"
log=$(mktemp)
dossier=$(mktemp -d)
trap 'rm -f "$log"; rm -rf "$dossier"' EXIT
export XDG_DATA_HOME="$dossier" MIRAVVA_TEST_PLUIE="$dossier"
node catalogue.cjs
for test in duels lecons livre pluie detour; do
  timeout 240 "${GODOT:-godot}" --headless --path ../projet --fixed-fps 60 --script "../tests/$test.gd" >"$log" 2>&1 || { cat "$log"; exit 1; }
  cat "$log"
  if grep -q 'ERROR:' "$log"; then exit 1; fi
done
