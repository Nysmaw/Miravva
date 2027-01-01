# Miravva Godot

La version 3D de Miravva, faite avec **Godot 4.6.3**. Elle est séparée du jeu actuel : ne rien changer en dehors de `godot/` et `monde/`.

But final : une app iOS. La page `monde/` ne sert qu'à tester sur iPhone.

## Où est quoi

| Dossier | Contenu |
|---|---|
| `godot/projet/` | Le projet à ouvrir dans Godot |
| `godot/projet/socle.tscn` | Commun à toutes les scènes : héros, caméra, gestes du pouce, ciel, mer, lumière |
| `godot/projet/maison.scn` | Modèle 1 : la grande maison fleurie, avec galerie et annexe |
| `godot/projet/maison_tour.scn` | Modèle 2 : la petite maison-tour carrée, environ 4 m sur 4 m |
| `godot/projet/decor.scn` | Cyprès, oranger, pieux et barque du quai d'essai |
| `godot/projet/maison_seule.tscn` | Le quai d'essai : montre les modèles un par un. À prendre comme exemple |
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
3. Poser les maisons modèles (`maison.scn`, `maison_tour.scn`), en les mélangeant. On peut les tourner. Ne pas les déformer. Leur ombre au sol est déjà dedans : le sol doit être plat et à la hauteur de la maison.
4. Une unité vaut un mètre. Le haut des quais est à la hauteur 0, la mer à -1,05. La maison mesure environ 8 m sur 7 m. Sa façade regarde vers +Z.
5. Le héros marche sur tout ce qui a un `StaticBody3D` avec une forme. Un escalier ou un pont bombé doit avoir une **pente** invisible comme forme, pas des marches.
6. La caméra s'arrête devant les murs placés sur la **couche de collision 2** (les maisons l'ont déjà). Pour un nouveau grand bâtiment, mettre son `StaticBody3D` sur les couches 1 et 2. Ne pas le faire pour les murs invisibles, les pots ou les colonnes.
7. Tout bord d'eau a besoin d'un mur invisible. En secours, un héros tombé à l'eau revient au dernier endroit sûr.

Chaque maison passe seule en version légère à plus de 23 m de la caméra (11 000 à 26 000 triangles au lieu de 60 000 à 125 000). Ne pas enlever ce réglage.

## Pour que ça reste fluide sur iPhone

- Pas de `discard` ni de transparence dans les décors : ils restent fixes, et le héros peut être caché derrière.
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
./maison.sh maison_tour                                    # refabrique un modèle (sans nom : tous)
./publier.sh                                               # refabrique monde/ (Claude seulement)
```

Une nouvelle maison est un fichier `fabrication/maison_xxx.py` : prendre `maison_tour.py` comme exemple. Les outils communs sont dans `atelier.py`. L'ajouter ensuite à la liste de `projet/maison_seule.gd`.

Chaque vue de `photo.sh` s'écrit `[x, z, tour de caméra, hauteur de caméra, tour du héros]`, avec en option la hauteur du sol en sixième. Il faut `xvfb` sur une machine sans écran.

Toujours regarder les photos de près **et** de loin avant de dire que c'est fini.

## Le phare et les dialogues
- `projet/phare/quartier.tscn` : l'îlot, la digue, le phare et la maison du gardien. `phare.tscn` a une case `allume`.
- Les trois pontons sont fermés. Le gardien est accessible par le chantier et la digue ouest.
- Pour faire parler un lieu : ajouter un `Node3D` avec `dialogue/parler.gd` devant la porte, choisir le texte du bouton et un fichier `.json` sur le modèle de `dialogue/gardien.json`. Aucun code à écrire.

## Plan de Port-Écume v31

Les coordonnées X/Z et les tracés sont dans `projet/ville/plan.gd`. Les rues sont intégrées au matériau du sol. Après modification du tracé ou des collisions, depuis godot/ et avec Godot 4.6.3, lancer dans cet ordre

```bash
godot --headless --path projet --script "$PWD/fabrication/chemins.gd"
godot --headless --path projet --import
godot --headless --path projet --script "$PWD/fabrication/navigation.gd"
```

La grille de détour est précalculée au demi-mètre. Pour contrôler le parcours dans un profil temporaire, depuis godot/

```bash
for test in iles reprises_iles parcours_ville; do
  profil=$(mktemp -d)
  XDG_DATA_HOME="$profil" TEST_ILES="$profil" godot --headless --fixed-fps 60 --path projet --script "../tests/$test.gd" || exit 1
done
```

## Ombres de Port-Écume

Le bouton **Ombres : fixes** n'apparaît que si le projet est lancé depuis Godot, jamais dans le jeu en ligne. Il indique le mode actif. Toucher ce bouton près du compteur pour revenir aux anciennes ombres, puis le toucher à nouveau pour comparer sans déplacer la caméra. Le changement est temporaire. Le quai de maison seule conserve son éclairage habituel.

Après avoir déplacé un bâtiment, modifié sa silhouette `Portee`, un parapet ou l’orientation de `Socle/Lumiere`, enregistrer la scène et relancer depuis la racine du dépôt :

```bash
./godot/fabrication/ombres.sh
```

Utiliser Godot 4.6.3, Python 3, NumPy et Pillow. Si nécessaire, définir `GODOT` avec le chemin absolu de l’exécutable. Sous Linux sans écran, installer Xvfb et xauth. Le passage de projection utilise le pilote Compatibility, car le pilote sans rendu ne restitue pas les transformations des MultiMesh.

Le script ouvre la ville, lit la direction du soleil, projette les triangles fixes sur le plan du quai et adoucit les silhouettes. Vérifier puis versionner le masque unique `projet/ville/soleil_ville.png` (2048 × 2048), X de −80 à 80, Z de −75 à 95. Les emprises en mètres sont dans `projet/ville/projection.gd`. Les ajuster si une île s’étend au-delà de son cadre. Le script ne reconstruit pas le site Web.

Le shader des dalles corrige la projection selon la hauteur du sol, y compris sur le pont. Le héros reçoit la lumière échantillonnée à ses pieds et son ombre douce est calculée dans le sol. Les ombres de contact `Ombre` des maisons restent présentes. Ce masque à une seule hauteur ne représente ni les ombres sur les façades ni deux étages superposés. La voûte sous le pont est exclue de la projection. Contrôler en particulier la façade nord, le pied de l’atelier, le pont sud, le phare, le pont nord-est, l’escalier et la cour de l’Académie après chaque fabrication.

## La taverne
`projet/taverne/taverne.tscn` : maison et enseigne qui se balance. `taverne/essai.tscn` la montre seule. Façade et terrasse vers +Z. À poser vers (-52.5, 0, 2.5) quand le nouveau sol de la ville sera fini. Modèle dans `fabrication/taverne.py` ; `chaud=1.` allume les vitres.

### La caserne

`fabrication/caserne.py` fabrique `projet/caserne.scn` : un triangle autour d'une cour, une entrée semblable par corps. Forces spéciales côté rue, éclaireurs à droite, Sentinelles à gauche, comme les trois traits des emblèmes ; drapeau des commandants dans la cour. Les emblèmes sont calqués sur l'image de Pierre par `fabrication/emblemes.py`. Réglages propres à un bâtiment : `atelier.GRAIN` (finesse du maillage), `usure` et `neuf` (crépi sans briques), et un septième nombre dans `solides` pour tourner une collision. Après avoir déplacé un bâtiment, relancer `fabrication/ombres.sh` puis `fabrication/navigation.gd`.
