"""Silhouettes en haute résolution, puis filtrage des pénombres en mètres."""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

source, cible = map(Path, sys.argv[1:])
faces = np.fromfile(source / "triangles", dtype="<f4").reshape(-1, 3, 2)
for nom, (x, z, largeur, profondeur) in json.loads((source / "iles.json").read_text()).items():
    masque = Image.new("L", (2048, 2048), 255)
    plume = ImageDraw.Draw(masque)
    uv = (faces - [x, z]) / [largeur, profondeur]
    visibles = ((uv.max(axis=1) >= 0) & (uv.min(axis=1) <= 1)).all(axis=1)
    if not visibles.any():
        raise ValueError(f"Aucune ombre sur {nom}")
    for triangle in (2048 * uv[visibles]).astype(int).reshape(-1, 6).tolist():
        plume.polygon(triangle, fill=0)
    masque = masque.filter(ImageFilter.GaussianBlur(2048 * .052 / largeur))
    masque.resize((1024, 1024), Image.Resampling.LANCZOS).save(cible / f"soleil_{nom}.png")
