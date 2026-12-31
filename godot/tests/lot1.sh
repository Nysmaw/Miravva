#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
export MIRAVVA_PRIX=$(mktemp)
log=$(mktemp)
trap 'rm -f "$log" "$MIRAVVA_PRIX"' EXIT
node catalogue.cjs
for test in duels lecons livre; do
  timeout 240 "${GODOT:-godot}" --headless --path ../projet --fixed-fps 60 --script "../tests/$test.gd" >"$log" 2>&1 || { cat "$log"; exit 1; }
  cat "$log"
  if grep -q 'ERROR:' "$log"; then exit 1; fi
done
