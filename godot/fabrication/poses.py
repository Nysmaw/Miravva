"""Textures d'animation communes aux deux silhouettes."""
import numpy as np


def ecrire(prefixe, positions, normales):
    frames, n, axes = positions.shape
    assert axes == 3 and normales.shape == positions.shape
    lignes = (frames*n + 1023) // 1024
    for nom, valeurs, dtype, alpha in [
        ("pos", positions, "<f2", 1), ("nor", normales, "u1", 255)
    ]:
        image = np.zeros((lignes * 1024, 4), dtype=dtype)
        image[:frames*n, :3] = valeurs.reshape(-1, 3)
        image[:frames*n, 3] = alpha
        image.tofile(prefixe.parent / f"{prefixe.name}_{nom}.bin")
