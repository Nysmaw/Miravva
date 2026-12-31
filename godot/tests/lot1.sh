#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
node catalogue.cjs
log=$(mktemp)
trap 'rm -f "$log"' EXIT
for test in duels lecons; do
  timeout 120 "${GODOT:-godot}" --headless --path ../projet --fixed-fps 60 --script "../tests/$test.gd" >"$log" 2>&1 || { cat "$log"; exit 1; }
  cat "$log"
  if grep -q 'ERROR:' "$log"; then exit 1; fi
done
