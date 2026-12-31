# Route 3D
Essai indépendant. Avec Godot 4.6, lancer `bash godot/fabrication/route3d/construire.sh` depuis la racine du dépôt. GODOT peut désigner le chemin absolu du binaire.
Le script assemble le projet dans un répertoire temporaire, récupère les deux héros et les ressources communes en lecture seule et génère paysage.scn à partir de route.gd et preparer.gd. Seuls les fichiers de route3d/ sont exportés. La page utilise le moteur Web déjà en place dans monde/.

## Contrôles de la v5

Le compteur de route est indépendant du jeu. Avant de mettre en ligne, contrôler que les trois fragments reconstituent le paquet Godot et restent sous les 20 737 428 octets de la v4. Le moteur dans monde/ reste partagé et inchangé.

Pour rejouer les contrôles avec le projet temporaire, exécuter ces commandes après preparer.gd, avant la suppression du répertoire temporaire.

```bash
"$godot" --headless --path "$t" --script "$PWD/controle_route.gd"
"$godot" --path "$t" --audio-driver Dummy --resolution 640x360 --disable-vsync --script "$PWD/mesure.gd"
```

Pour les captures de mesure, définir R sur le chemin absolu du dossier de sortie et VERSION sur le préfixe souhaité. Utiliser le même moteur et le même matériel pour les deux versions. Le script mesure douze images après quatre images de stabilisation à chaque repère, avec la caméra basse. Le débit global correspond au nombre total d’images divisé par le temps cumulé.

Les sons sont synthétisés dans la page par paysage.js. Tester dans un navigateur après un toucher. Le projet natif sert aux mesures graphiques sans Web Audio. Les pas suivent la phase de chaque personnage et passent au bois à 83 m. À 45 m tourner vers la mer pour écouter la houle. Sur le pont, la rivière prend le relais.
