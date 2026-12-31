# Duel libre

Ouvrir `monde/?duel` ou lancer `godot --path godot/projet -- --duel` depuis la racine.
La scène d’entrée choisit la scène à charger avant toute lecture de la progression.
Le menu permet de sélectionner deux éléments. Rejouer ramène au choix.

Les decks de test ont 40 cartes chacun, dont 18 énergies, 17 cartes neutres et les cinq sorts de l’élément. Seule la prévisualisation utilise l’élément du deck. Le paiement fixe la forme sur le plateau. Un renvoi restitue la carte d’origine. Pour les futurs decks mixtes, invoquer et lancer acceptent une forme et une sélection explicite d’énergies. Les fusions ne sont pas incluses.

## Sources et vérification

- `node godot/tests/catalogue.cjs --generer` reconstruit le catalogue depuis les définitions historiques. Les formes sont calculées avec morphC, sans reprendre les statistiques périmées de CREA.
- `bash godot/tests/lot1.sh` compare le catalogue, teste les effets, simule 40 parties pour chacune des 16 paires puis joue les deux leçons. Lancer après l’import du projet avec Godot 4.6.3.
- `bash godot/projet/export_monde.sh` fabrique les fichiers de monde. Le preset Web exclut les illustrations supplémentaires du paquet. Servir aussi `godot/projet/duel/illustrations/` sur la même origine. Le duel ne télécharge que les formes utilisées par les deux decks. Cristal, Prospecteur et Parchemin des eaux réutilisent des fichiers déjà présents.
- Les images proviennent de art/full-art/ ou de art/list.json, sans modification des originaux. Les énergies utilisent les symboles dessinés par le jeu.
