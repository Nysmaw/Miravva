# Le pont

Essai autonome sur la base de main 342bbde813dc97fc4a3333ded15e6f7ab9714242.
La page utilise le moteur de monde/ en lecture seule. La compilation reprend les modèles, les commandes, les shaders et le chargeur de duel/ dans un répertoire temporaire.

Depuis la racine du dépôt, avec Godot 4.6.3 et ses modèles Web installés, pour produire la page et tester le trajet sous affichage graphique dans un dossier temporaire neuf :

    export GODOT=godot ESSAI="$(mktemp -d)" R="$PWD"
    bash godot/fabrication/peinture/construire.sh
    "$GODOT" --path "$ESSAI" --resolution 1672x941 --script "$R/godot/fabrication/peinture/verifier.gd"

Le test écrit trois captures Pont-*.jpg dans R. Vérifier la sortie TEST OK et l'absence d'erreurs. Servir la racine du dépôt en HTTP pour ouvrir /peinture/. Le geste de direction commence dans la moitié gauche. Pousser plus loin pour courir.
