# Duel libre

Ouvrir `monde/?duel` ou lancer `godot --path godot/projet -- --duel` depuis la racine.
La scène d’entrée choisit la scène à charger avant toute lecture de la progression.
Le menu permet de sélectionner deux éléments. Rejouer ramène au choix.

Les decks de test ont 40 cartes chacun, dont 18 énergies, 17 cartes neutres et les cinq sorts de l’élément. Seule la prévisualisation utilise l’élément du deck. Le paiement fixe la forme sur le plateau. Un renvoi restitue la carte d’origine. Pour les futurs decks mixtes, invoquer et lancer acceptent une forme et une sélection explicite d’énergies. Dans un duel à deux éléments, les formes sont choisies avant paiement.

## Sources et vérification

- `node godot/tests/catalogue.cjs --generer` reconstruit le catalogue depuis les définitions historiques. Les formes sont calculées avec morphC, sans reprendre les statistiques périmées de CREA.
- `bash godot/tests/lot1.sh` compare le catalogue, teste les effets, simule 40 parties pour chacune des 16 paires puis joue les deux leçons. Lancer après l’import du projet avec Godot 4.6.3.
- `bash godot/projet/export_monde.sh` fabrique les fichiers de monde. Le preset Web exclut les illustrations supplémentaires du paquet. Servir aussi `godot/projet/duel/illustrations/` sur la même origine. Le duel ne télécharge que les formes utilisées par les deux decks. Cristal, Prospecteur et Parchemin des eaux réutilisent des fichiers déjà présents.
- Les images proviennent de art/full-art/ ou de art/list.json, sans modification des originaux. Les énergies utilisent les symboles dessinés par le jeu.

## Monde 26

Toucher un deuxième élément ajoute sa couleur, toucher l'un des deux le retire. Chaque deck mixte contient 9 énergies de chaque élément, 14 cartes neutres, trois sorts de chaque élément et deux exemplaires du sort de fusion. Le menu présente un paiement valable par forme. Les petites cartes et le Mur suivent formChoices, les coûts plus hauts suivent formOptions puis affordableForm. Le terrain payé ne consomme jamais deux cartes neutres. La priorité de Foudre est offensive uniquement.

Lancer bash godot/tests/lot1.sh pour les deux lots. La suite compare les choix de 3 072 situations avec les fonctions de combat.js et joue 40 duels par confrontation, pour les 16 simples puis les 36 mixtes.

Le Dragon de vapeur est référencé dans jeu.js par portraits210 et présent dans art/dragon-de-vapeur.webp. Les dessins absents utilisent les images neutres du jeu avec les deux couleurs. Aucun visuel de dragon neutre n'existe, les cinq dragons manquants utilisent donc le dos de carte.

- Glace — Dragon
- Vapeur — Tempête
- Lave, Foudre, Bois, Sable — Mur, Colosse, Dragon, Tempête
