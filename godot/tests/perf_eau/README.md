# Archives de l’essai avant la v45

Les relevés ci-dessous concernent la version privée. Pour reproduire le test v45 et sa référence v44, utiliser `comparaison.gd` dans chaque projet importé, avec Godot 4.6.3, Compatibility, une fenêtre de 256 × 118 et le même affichage. Définir BASE=1 pour la v44, BASE=0 pour la v45. Les résultats sont exprimés en microsecondes. Le script mesure 100 images par lieu après huit images de démarrage, hors chargements.

# Mesure du trajet sud

Ordinateur, Godot 4.6.3 Compatibility, Xvfb et Mesa llvmpipe 25.0.7 (rendu logiciel). Aucune mesure sur iPhone. La fenêtre réduite à 256 × 118 concerne uniquement ce banc de test. Temps réels entre deux signaux de fin de dessin, hors 12 images de lancement. Ce ne sont ni des temps GPU isolés, ni des mesures de présentation Safari.

Après import des deux projets, lancer sur chaque révision depuis un affichage dédié et un profil neuf, en utilisant le même script de cette branche. La révision avant correction est 2f166bae26822ed0ce5ff437eb750d77fb087ff4.

```sh
bash godot/tests/perf_eau/mesurer.sh godot/projet trajet.csv
```

Exploration sans dialogues, pas de simulation fixe de 1/15 s. Le binôme suit la route par le pont, fait les deux détours du hameau et de la carrière, passe par les bois jusqu’au fort puis revient par le trajet inverse. Chaque image correspond aux mêmes coordonnées arrondies au centimètre dans les deux fichiers. La colonne lieu indique le segment visé.

Les CSV compressés contiennent le numéro de l’image, le sens, le segment, X, Z et les durées en microsecondes. Terrain et collisions sont inclus dans le temps de jeu. Rendu mesure la durée entre la fin du traitement du joueur et la fin du dessin, y compris les autres tâches du moteur et les attentes du système.

| Série | Images | Médiane ms | 99e centile ms | Max ms | >33 ms |
|---|---:|---:|---:|---:|---:|
|Avant A|2340|61.19|146.15|749.81|2339|
|Avant R|2336|62.92|129.49|220.90|2335|
|Après A|2340|64.05|125.38|199.80|2340|
|Après R|2336|66.67|128.72|179.12|2336|

## Avant — dix images les plus longues

| Image | Sens | Segment | X | Z | Total ms | Terrain ms | Collisions ms | Rendu ms | Même image dans l’autre série (ms) |
|---|---|---|---|---|---|---|---|---|---|
|1147|A|Fourche|3.67|235.67|749.810|0.202|0.054|748.933|62.257|
|293|A|Pont|-1.81|198.63|561.327|0.005|0.051|560.570|91.387|
|318|A|Fourche|-0.95|207.42|535.350|0.005|0.178|534.490|69.977|
|1905|A|Bois|38.49|329.56|518.551|0.005|0.066|517.709|64.406|
|1725|A|Fourche|6.41|280.04|496.820|0.005|0.046|496.147|51.361|
|397|A|hameau|9.84|225.48|458.021|0.005|0.054|457.371|38.308|
|1216|A|carriere|2.75|256.47|253.653|0.005|0.060|252.977|116.714|
|1218|A|carriere|2.06|256.31|221.870|0.005|0.058|221.076|107.268|
|3041|R|carriere|-2.45|256.22|220.898|0.005|0.055|220.157|109.215|
|3755|R|hameau|72.64|225.19|218.169|0.005|0.046|217.500|55.159|

## Après — dix images les plus longues

| Image | Sens | Segment | X | Z | Total ms | Terrain ms | Collisions ms | Rendu ms | Même image dans l’autre série (ms) |
|---|---|---|---|---|---|---|---|---|---|
|896|A|hameau|82.18|225.19|199.798|0.082|0.066|198.833|60.274|
|1041|A|hameau|30.96|224.72|181.316|0.005|0.056|180.592|77.608|
|3809|R|hameau|91.72|225.2|179.121|0.007|0.226|178.069|48.987|
|929|A|hameau|70.52|225.18|160.917|0.006|0.054|160.164|138.610|
|4495|R|Pont|0.32|160.1|160.644|0.245|0.366|159.312|67.052|
|3183|R|carriere|-48.9|274.85|158.546|0.005|2.567|153.379|75.688|
|3137|R|carriere|-34.04|268.29|158.037|0.005|0.124|157.210|81.451|
|3617|R|hameau|23.91|224.36|155.357|0.017|0.054|151.449|48.402|
|3116|R|carriere|-27.33|265.11|154.229|0.008|0.087|153.033|84.012|
|3067|R|carriere|-11.34|258.51|153.538|0.005|0.064|152.647|92.975|

## Attribution des pics

Le rejeu géométrique de la caméra dans premiere.gd donne une estimation de la première apparition par famille de matières. Une coïncidence à une image près suivie d’une forte baisse après préparation signale un coût probable de premier rendu. Le test ne distingue pas la compilation du programme, la mise en mémoire des textures et le coût du pilote.

| Image aller | Première apparition estimée | Avant ms | Après ms |
|---|---|---:|---:|
|293|Patine|561.33|91.39|
|318|Calcaire (détecté à 317)|535.35|69.98|
|397|Chaume|458.02|38.31|
|1147|Les deux inscriptions du panneau à 28 m|749.81|62.26|
|1725|Vapeur|496.82|51.36|
|1905|Matière standard avec couleur de sommets|518.55|64.41|

Les autres pics ne permettent pas d’isoler une matière ou un objet précis. Les valeurs dépendent de la charge de la machine, des caches et de l’ordonnancement. Les huit maillages du terrain et le décor sont déjà créés au démarrage. Aucun calcul de relief ni chargement de fichier à chaque frontière. Une marge de sortie limite les bascules de visibilité. La préparation initiale déplace une partie du travail au démarrage, hors chronométrage de la course. La résolution, les matières et les seuils de première apparition du jeu sont conservés.
