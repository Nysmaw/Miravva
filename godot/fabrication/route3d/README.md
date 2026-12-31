# Route 3D
Essai indépendant. Avec Godot 4.6, lancer `bash godot/fabrication/route3d/construire.sh` depuis la racine du dépôt. GODOT peut désigner le chemin absolu du binaire.
Le script assemble le projet dans un répertoire temporaire, récupère les deux héros et les ressources communes en lecture seule et génère paysage.scn à partir de route.gd et preparer.gd. Seuls les fichiers de route3d/ sont exportés. La page utilise le moteur Web déjà en place dans monde/.

## Contrôles de la v7

Le compteur de route est indépendant du jeu. Avant de mettre en ligne, contrôler que les trois fragments reconstituent le paquet Godot et que leur somme avec index.html reste sous 24 000 000 octets. Le moteur dans monde/ reste partagé et inchangé.

Pour rejouer les contrôles avec le projet temporaire, exécuter ces commandes après preparer.gd, avant la suppression du répertoire temporaire.

```bash
"$godot" --headless --path "$t" --script "$PWD/controle_route.gd"
"$godot" --path "$t" --audio-driver Dummy --resolution 640x360 --disable-vsync --script "$PWD/mesure.gd"
```

Pour les captures de mesure, définir R sur le chemin absolu du dossier de sortie et VERSION sur le préfixe souhaité. Utiliser le même moteur et le même matériel pour les deux versions. Le script mesure douze images après quatre images de stabilisation à chaque repère, avec la caméra basse. Le débit global correspond au nombre total d’images divisé par le temps cumulé.

Seules les ambiances sont synthétisées. Les pas utilisent les enregistrements ci-dessous. Tester dans un navigateur après un toucher. Le projet natif sert aux mesures graphiques sans Web Audio. Les pas suivent la phase de chaque personnage et passent au bois de 83 à 97 m. À 45 m tourner vers la mer pour écouter la houle. Sur le pont, la rivière prend le relais.

## Du pont à la carrière

La porte et le milieu du pont conservent leurs coordonnées de la v6. Les repères de la v7 se mesurent le long des axes en projection horizontale. Les sept derniers mètres du tablier font partie des 70 m entre le milieu du pont et le carrefour. La seconde courbe fait 80 m jusqu’au seuil. La somme théorique des trois tronçons vaut 240 m. Le premier tronçon, conservé, mesure 93,49 m en suivant ses virages.

Le fichier sud.gd fabrique le hameau, les bosquets, les voies et le chantier. Le mouvement passe par borne() pour les deux personnages. La limite du chantier permet de revenir immédiatement au carrefour. Les répliques n’interrompent pas les commandes et se réarment au rechargement de la scène. Aucun branchement à l’histoire.

Pour tester les deux sens, utiliser controle_sud.gd avec la même commande que controle_route.gd. Le script mesure_sud.gd reprend les trois repères historiques et en ajoute quatre après le pont. Prévoir un affichage pour les mesures et comparer les mêmes repères à la même résolution.

## Pièces du pays de l’Eau

Le module pays_eau.gd s’instancie avec le générateur du terrain en argument. Il construit hors ligne les chênes (Port.ANCIEN, FOURCHU, JEUNE, ETAGE), les touffes, les bordures du chemin par intervalle en mètres et les deux rives (sens -1 et 1). Le générateur fournit les lots de géométrie, l’altitude et les axes de la route et de l’eau. La coordonnée sud correspond à -Z. La graine locale isole les variations de végétation du placement des arbres.

## Banque de pas

Licence [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) sur chaque fiche Freesound. Ordre dans pas.pcm

- Terre, bottes, Joao_Janz — [504202](https://freesound.org/people/Joao_Janz/sounds/504202/), [504207](https://freesound.org/people/Joao_Janz/sounds/504207/), [504208](https://freesound.org/people/Joao_Janz/sounds/504208/), [504209](https://freesound.org/people/Joao_Janz/sounds/504209/), [504210](https://freesound.org/people/Joao_Janz/sounds/504210/), [504211](https://freesound.org/people/Joao_Janz/sounds/504211/).
- Bois, Nox_Sound — [543685](https://freesound.org/people/Nox_Sound/sounds/543685/). Extraits de bottes à 6,844 s, 7,852 s, 8,881 s puis de bottes militaires à 13,505 s, 14,668 s, 15,812 s.

Découpe aux attaques, filtrage des graves sous 68 Hz et des aigus au-dessus de 3 240 Hz sur terre et 2 310 Hz sur bois, niveaux ajustés, fin adoucie. Douze blocs mono PCM signés 16 bits little-endian de 4 400 échantillons à 16 kHz. La compilation les intègre en base64 dans la page. Le dernier tirage est exclu par surface pour les deux personnages ensemble. Les repères du cycle à 30 images sont 0 et 15 en marche, 3 et 18 en course.
