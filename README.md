# Miravva

Jeu de cartes sur le continent d’Avva.

[fc62bcce6fc5b126d3d33a9e849236cbe95a0f85](https://github.com/Nysmaw/Miravva/tree/fc62bcce6fc5b126d3d33a9e849236cbe95a0f85) — dernier état avec l'ancien jeu (fusion de la v27).

## Jouer

- [Aventure Godot](https://nysmaw.github.io/Miravva/monde/)
- [Duel libre](https://nysmaw.github.io/Miravva/monde/?duel)
- [Essai de la route 3D](https://nysmaw.github.io/Miravva/route3d/)

La racine et `ancien.html` ouvrent directement `monde/`. Les anciens retours de connexion et de mot de passe perdent leurs paramètres et leur fragment. Aucun appel à Supabase n’est nécessaire. Le dossier `supabase/` reste conservé.

## Développer et vérifier

Le projet se trouve dans `godot/projet/`. Depuis la racine, avec Godot 4.6.3, Node.js et Bash sous Linux, lancer les commandes suivantes.

```sh
godot --headless --path godot/projet --import
bash godot/tests/lot1.sh
```

Si le binaire porte un autre nom, définir la variable `GODOT` avec son chemin absolu et utiliser ce même chemin pour l’import. Pour tester les pages locales, lancer `python3 -m http.server 8000` à la racine. Le moteur de la route et les illustrations du duel sont servis depuis le même site que le jeu.

Les fichiers de `godot/tests/v27/` figent les résultats de l’ancien moteur au commit indiqué plus haut. Le catalogue contient 131 entrées et les six paires. Les 3 072 cas de paiement couvrent huit familles de cartes et toutes les combinaisons de 0 à 7 énergies de chaque élément d’une paire. La suite compare le jeu à ces résultats indépendants. Toute évolution volontaire des règles demande une révision explicite des références.

## Fichiers à conserver

- `duel/index.html` sert de modèle aux scripts de fabrication de la peinture et de la route. Ouvert directement, il redirige vers le duel libre.
- `port3d/` conserve les sources de mouvement, les données du modèle et les ressources lues par ces scripts. Pour refaire la course, exécuter `godot/fabrication/course.py`, puis `godot/fabrication/normales_heros.py` avec le dossier des ressources en sortie. Le binôme utilise `godot/fabrication/binome.sh`.
- `art/avva-globe.webp` est l’original du globe. La copie du jeu se trouve dans `godot/projet/duel/livre/`. Le portrait `art/fille-212.webp` est référencé par `port3d/play.js`.
- `monde/`, `route3d/`, le manifeste, les icônes et les ressources Godot restent à leur emplacement. Le workflow iPhone utilise le sous-dossier `godot/`.
