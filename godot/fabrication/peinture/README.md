# Du pont à la carrière

Essai autonome sur la base de main 3a5d5a0df102f58197f84f0a17d212db5ac5e9fb.
La page utilise le moteur de monde/ en lecture seule. La compilation reprend les modèles, les commandes, les shaders et le chargeur de duel/ dans un répertoire temporaire.

Les décors et chemins.json proviennent uniquement du dossier trajet de 4f20cf207a396613aec851a81f55595171078fb3. Les trois images WebP sont les conversions des PNG à qualité 94. Seuls chemins.json et les WebP sont embarqués pour le décor. Le lecteur et le film proviennent de la PR 114 (810fbd30635b1bc4055e99fb33855a1acb166279). Ils sont copiés sous histoire/ uniquement dans le répertoire temporaire.

Depuis la racine du dépôt, avec Godot 4.6.3 et ses modèles Web installés, pour produire la page et tester le trajet sous affichage graphique dans un dossier temporaire neuf :

    export GODOT=godot ESSAI="$(mktemp -d)" R="$PWD"
    bash godot/fabrication/peinture/construire.sh
    "$GODOT" --path "$ESSAI" --resolution 844x390 --script "$R/godot/fabrication/peinture/verifier.gd"

Le test simule un seul appui par traversée et écrit des captures Trajet-*.jpg dans R. Vérifier les deux lignes Paysage OK et Portrait OK et l'absence d'erreurs. Servir la racine du dépôt en HTTP pour ouvrir /peinture/. Le geste de direction commence dans la moitié gauche. Pousser plus loin pour courir.
