# Miravva · Globe d’Avva

Carte du monde validée par Pierre le 30 décembre 2026. Elle remplace le globe A et ses frontières géométriques. Dossier de conception indépendant du jeu.

![Le globe sous cinq angles](Avva-Globe-5-vues.png)

## Ce que montre la carte

- **Dix pays** d’un seul tenant (hors petites îles), entre 6,5 % et 7,8 % du globe chacun. La mer couvre 26 %.
- **Eau** : une mer intérieure avec une grande île à l’ouest et un groupe de petites îles à l’est. Elle rejoint à pied les trois carrefours.
- **Glace** : côte déchiquetée et fjords sur la Mer froide.
- **Mers** : la Mer froide rejoint le Grand Océan. La Mer chaude est fermée par le passage de terre entre la Foudre et le Feu. La Mer verte est fermée.
- **Carrefour 15** : Eau, Bois, Sable. **Carrefour 18** : Eau, Glace, Foudre. **Carrefour 21** : Eau, Vapeur, Lave.
- **Île mystérieuse** (« ? ») : au milieu du Grand Océan, à l’opposé de l’Eau, accessible seulement en bateau. Son nom reste à trouver.

Les noms des mers sont provisoires. Il n’y a pas encore de montagnes, de rivières ni de villes.

## Fichiers

- `Avva-Globe-5-vues.png` : la carte de référence.
- `Avva-Carte-plate.png` : le globe déplié, 2 048 × 1 024.
- `regions.u8` : mêmes dimensions, un octet par point. 0 Eau, 1 Air, 2 Feu, 3 Terre, 4 Glace, 5 Vapeur, 6 Foudre, 7 Bois, 8 Sable, 9 Lave, 10 île mystérieuse, 255 mer.
- `coordonnees.json` : un point à l’intérieur de chaque pays, l’île, et les trois carrefours.

Le rayon vaut 1 et l’axe Y pointe vers le nord technique. Latitude = asin(y), longitude = atan2(z, x). Les lignes vont du nord au sud, les colonnes de −180° à +180°.

## Refaire la carte

```sh
pip install numpy scipy pillow
python3 sources/globe.py 1
```

La police DejaVu Sans Bold est nécessaire. `sources/pays.npy` contient les frontières ajustées et `sources/carrefours.json` la position des carrefours.

L’ancien globe reste consultable dans l’historique Git, au commit e8792a4.
