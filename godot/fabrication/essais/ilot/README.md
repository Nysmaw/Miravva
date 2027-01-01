# Jardin derrière la Loggia

 
Archive de travail, non intégrée. Sur une copie propre de main au commit 48d1dc41, appliquer depuis la racine du dépôt la commande `git apply godot/fabrication/essais/ilot/essai.patch`. Regénérer les ombres et la grille de détour avant le test. La table de masquage et les fichiers générés de la ville restent ceux de la v41.
Essai indépendant sur la v41, sans le pont couvert. Ouvrir la scène ville/port_ecume.tscn dans Godot 4.6.3. Depuis la rue du Héros, passer sous la travée de gauche de la Loggia.

![Rue](Rue.jpg)
![Jardin](Jardin.jpg)
![Canal](Canal.jpg)

Le test godot/tests/jardin.gd contrôle les traversées à pied, en courant et avec demi-tour, les emprises et la fermeture du jardin.
Pour le jardin, copier facades.webp à côté de facades.webp.import avant l’import Godot. Désactiver le masquage des maisons pour voir à travers la Loggia avec la table de la v41.
