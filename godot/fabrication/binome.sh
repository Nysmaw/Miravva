#!/bin/bash
# Préparer les données de la fille sans toucher aux ressources du héros.
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 -B fille.py "$tmp"
python3 - "$tmp" <<'PY'
import zlib, struct, pathlib, sys
with open("../projet/histoire/binome.bin","wb") as out:
    for nom in ["fille.meshbin","fille_pos.bin","fille_nor.bin","fille_course_pos.bin","fille_course_nor.bin"]:
        data = (pathlib.Path(sys.argv[1])/nom).read_bytes()
        blob = zlib.compress(data,9)
        out.write(struct.pack("<II",len(data),len(blob)))
        out.write(blob)
PY
