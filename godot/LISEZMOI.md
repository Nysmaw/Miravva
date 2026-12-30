# Miravva Godot

La version 3D de Miravva, faite avec **Godot 4.6.3**. Elle est séparée du jeu actuel : ne rien changer en dehors de `godot/` et `monde/`.

But final : une app iOS. La page `monde/` ne sert qu'à tester sur iPhone.

## Où est quoi

| Dossier | Contenu |
|---|---|
| `godot/projet/` | Le projet à ouvrir dans Godot |
| `godot/projet/socle.tscn` | Commun à toutes les scènes : héros, caméra, joystick, ciel, mer, lumière |
| `godot/projet/maison.scn` | La maison modèle, à poser autant de fois qu'on veut |
| `godot/projet/decor.scn` | Cyprès, oranger, pieux et barque du quai d'essai |
| `godot/projet/maison_seule.tscn` | La scène actuelle : la maison sur son quai. À prendre comme exemple |
| `godot/fabrication/` | Les programmes qui fabriquent la maison, les photos et la page web |
| `monde/` | La page web fabriquée. Ne jamais la modifier à la main |

## Qui fait quoi

- **Lou** : les images peintes et la ville, c'est-à-dire `godot/projet/ville/` (îles, rues, canaux, ponts, placement des maisons).
- **Claude** : le socle, la maison, la fluidité, les commandes, et la fabrication de `monde/`.
- **Pierre** décide et teste sur iPhone.

Chacun reste dans sa partie. Pour changer celle de l'autre, le demander à Pierre. Avant de commencer, reprendre la dernière version de `main`. Travailler sur une branche, puis ouvrir une pull request.

## Construire une scène

1. Créer `godot/projet/ville/port_ecume.tscn`, avec un nœud `Node3D` à la racine.
2. Y poser `socle.tscn`, en gardant le nom `Socle`, et régler `depart` (la position du héros).
3. Poser les `maison.scn`. On peut les tourner. Ne pas les déformer.
4. Une unité vaut un mètre. Le haut des quais est à la hauteur 0, la mer à -1,05. La maison mesure environ 8 m sur 7 m. Sa façade regarde vers +Z.
5. Le héros marche sur tout ce qui a un `StaticBody3D` avec une forme. Un escalier ou un pont bombé doit avoir une **pente** invisible comme forme, pas des marches.
6. Tout bord d'eau a besoin d'un mur invisible. En secours, un héros tombé à l'eau revient au dernier endroit sûr.

La maison passe seule en version légère à plus de 20 m de la caméra (environ 17 000 triangles au lieu de 125 000). Ne pas enlever ce réglage.

## Pour que ça reste fluide sur iPhone

- Rendu **Compatibility** seulement, et une seule lumière avec ombres.
- Moins de 150 dessins et de 1 000 000 de triangles par vue, ombres comprises. `photo.sh` affiche ces deux nombres.
- Ce qui se répète (pavés, rambardes, fleurs) passe par un `MultiMesh`.
- Images peintes : 1024 px de côté au plus, sans ombre ni lumière peintes dessus, et sans raccord visible pour les murs et les sols.
- Le style est celui du dessin de Port-Écume : toits bleu vif, murs crème, bois orangé, fleurs roses et rouges.

## Commandes

`GODOT` doit donner le chemin de Godot 4.6.3 si la commande `godot` n'existe pas.

```
cd godot/fabrication
./photo.sh maison_seule.tscn '[[-1.8,5.8,-0.7,0.2,0.6]]'   # images dans photos/
./maison.sh                                                # refabrique la maison
./publier.sh                                               # refabrique monde/ (Claude seulement)
```

Chaque vue de `photo.sh` s'écrit `[x, z, tour de caméra, hauteur de caméra, tour du héros]`, avec en option la hauteur du sol en sixième. Il faut `xvfb` sur une machine sans écran.

Toujours regarder les photos de près **et** de loin avant de dire que c'est fini.
