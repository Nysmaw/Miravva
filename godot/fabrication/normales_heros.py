"""Refaire les normales des mèches du héros, qui étaient retournées ou nulles.

Usage : python3 normales_heros.py dossier_de_sortie
"""
from pathlib import Path
import json
import sys
import numpy as np

racine = Path(__file__).resolve().parents[2]
assets = racine / "godot/projet/assets"
types = np.array(json.loads((racine / "port3d/model.json").read_text())["types"])
n = len(types)

with (assets / "heros.glb").open("rb") as f:
    f.seek(12)
    taille = int.from_bytes(f.read(4), "little")
    f.read(4)
    gltf = json.loads(f.read(taille))
    f.read(8)
    bloc = f.read()
primitive = gltf["meshes"][0]["primitives"][0]


def lire(index, largeur, code):
    a = gltf["accessors"][index]
    offset = gltf["bufferViews"][a["bufferView"]].get("byteOffset", 0) + a.get("byteOffset", 0)
    return np.frombuffer(bloc, code, a["count"]*largeur, offset).reshape(-1, largeur)


ids = np.rint(lire(primitive["attributes"]["TEXCOORD_0"], 2, "<f4") @ [1, 1024]).astype(int)
faces = ids[lire(primitive["indices"], 1, "<u4").reshape(-1, 3)]


def recalculer(suffixe, poses):
    pos = np.fromfile(assets / f"heros{suffixe}_pos.bin", "<f2").reshape(-1, 4)[:poses*n, :3].reshape(poses, n, 3).astype(float)
    brut = np.fromfile(assets / f"heros{suffixe}_nor.bin", "u1").reshape(-1, 4).copy()
    nor = brut[:poses*n].reshape(poses, n, 4)
    for k in range(8, 33):
        qui = np.where(types == k)[0]
        # Souder les sommets confondus au repos, pour un arrondi continu.
        _, soude = np.unique(REPOS[qui].round(4), axis=0, return_inverse=True)
        soude = soude.ravel()
        table = np.full(n, -1)
        table[qui] = np.arange(len(qui))
        f = table[faces[(types[faces] == k).all(1)]]
        p = REPOS[qui]-REPOS[qui].mean(0)
        # Le volume signé dit si les triangles regardent dehors.
        if np.einsum("ij,ij->i", p[f[:, 0]], np.cross(p[f[:, 1]], p[f[:, 2]])).sum() < 0:
            f = f[:, ::-1]
        for i in range(poses):
            q = pos[i, qui]
            face = np.cross(q[f[:, 1]]-q[f[:, 0]], q[f[:, 2]]-q[f[:, 0]])
            somme = np.zeros((soude.max()+1, 3))
            for c in f.T:
                np.add.at(somme, soude[c], face)
            somme = somme[soude]
            somme /= np.maximum(1e-12, np.linalg.norm(somme, axis=1, keepdims=True))
            nor[i, qui, :3] = np.rint(127.5*(1+somme))
    brut.tofile(Path(sys.argv[1]) / f"heros{suffixe}_nor.bin")


REPOS = np.fromfile(assets / "heros_pos.bin", "<f2").reshape(-1, 4)[:n, :3].astype(float)
recalculer("", 31)
recalculer("_course", 30)
