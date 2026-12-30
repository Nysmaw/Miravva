# Le petit duel Godot

Un duel Eau contre Feu, avec les règles et les valeurs du jeu web. Il est séparé de la ville et s'essaie sur la page `duel/`.

| Fichier | Rôle |
|---|---|
| `cartes.gd` | Les cartes et les deux decks de 30 cartes |
| `regles.gd` | Les règles, sans image (repris de `combat.js`) |
| `adversaire.gd` | Les choix de l'adversaire |
| `duel.gd` | L'écran, le toucher et l'ordre des actions |
| `carte.gd`, `hud.gd`, `effets.gd`, `style.gd` | Le dessin |

Dans `godot/fabrication/duel/` :

- `./essai.sh` : vérifie les règles, puis joue des parties entières en touchant l'écran.
- `./photo.sh dossier 780x1328` : images du duel.
- `./publier.sh` : refabrique la page `duel/`. Elle utilise le moteur rangé dans `monde/` : si Godot change de version là-bas, refabriquer aussi le duel.

Pas encore là : les fusions, Air et Terre, Dragon, Colosse, Prospecteur, Parchemin, Cristal, et le choix de la répartition des dégâts contre deux bloqueurs (faite automatiquement).
