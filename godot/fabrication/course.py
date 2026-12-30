"""Depuis le dépôt, lancer python3 godot/fabrication/course.py (NumPy et Node.js)."""
import json
from pathlib import Path
import subprocess

import numpy as np
from poses import ecrire

racine = Path(__file__).resolve().parents[2]
source = racine / "port3d"
assets = racine / "godot/projet/assets"

# Réutiliser le code original, y compris les arrondis et les écritures Int16 de JS.
# Aucun navigateur ni chargement de la scène web pendant la fabrication.
play = (source / "play.js").read_text()
actor = (source / "actor.js").read_text()
js = """
const lire = nom => new Uint8Array(require("fs").readFileSync(nom)).buffer
const meta = require("./model.json"), {count,faces,types} = meta
const buffer = lire("cycle.bin"), runData = lire("run.bin")
"""
js += play[:play.index(",el=document")] + "\n"
js += next(line for line in play.splitlines() if line.startswith("const gentle=")) + "\n"
js += next(line for line in play.splitlines() if line.startswith("const unit=")) + "\n"
js += play[play.index("function upperBody("):play.index("function mark(")]
js += "\nstridePoses(meta,runData,buffer)\n"
js += actor[actor.index(" const F="):actor.index(" const fa=")]
js += "\nprocess.stdout.write(Buffer.from(run.buffer))\n"
data = subprocess.check_output(["node", "-e", js], cwd=source)
n = json.loads((source / "model.json").read_text())["count"]
poses = np.frombuffer(data, "<i2").reshape(31, n, 6)
xyz = poses[:, :, :3] / 32
xyz[:, :, 1] = 911.836 - xyz[:, :, 1]
xyz[:, :, 2] += 12
xyz *= 1.55 / 912
repos = np.fromfile(assets / "heros_pos.bin", "<f2", count=n*4).reshape(n, 4)
np.testing.assert_allclose(xyz[0], repos[:, :3], atol=.001)

# Même disposition par sommet que la marche, sans répéter la pose neutre.
normales = poses[1:, :, 3:] * np.array([1., -1., 1.])
ecrire(assets / "heros_course", xyz[1:], np.clip(np.rint(127.5 + normales * (127.5 / 16000)), 0, 255))
