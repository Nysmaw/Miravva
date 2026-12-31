# Route 3D
Essai indépendant. Avec Godot 4.6, lancer `bash godot/fabrication/route3d/construire.sh` depuis la racine du dépôt. GODOT peut désigner le chemin absolu du binaire.
Le script assemble le projet dans un répertoire temporaire, récupère les deux héros et les ressources communes en lecture seule et génère paysage.scn à partir de route.gd et preparer.gd. Seuls les fichiers de route3d/ sont exportés. La page utilise le moteur Web déjà en place dans monde/.
