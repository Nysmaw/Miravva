# Miravva — Mises à jour en attente

## Design général · 21 décembre 2026

Validations du design et du combat regroupées sur une branche GitHub dédiée. Publication uniquement sur demande explicite, avec toutes les validations en attente des autres sections.

- [ ] Eau, Feu, Terre et Air — remplacer les châteaux de fin de parcours par deux chemins distincts. Pour l’Eau, intégrer la bifurcation directement au décor.
- [ ] Brisevent — reprendre le style du village actuel sur tout le parcours aérien, avec falaises, pins, ponts suspendus et drapeaux blancs.
- [ ] Carrefour de Brisevent — à gauche, continuer vers le chapitre 3 du Vent. À droite, descendre par l’île céleste en contrebas jusqu’à la vallée, puis choisir un élément disponible. Adapter les choix du narrateur.
- [ ] Tous les parcours — réserver le départ au village au premier élément. Pour chaque élément suivant, effectuer quatre combats avant de découvrir le village à la cinquième étape.
- [ ] Air en 2e, 3e ou 4e position — intégrer l’aquarelle validée de la montée depuis la vallée (art/montee-brisevent.webp). Recaler les quatre combats et le personnage sur les sentiers et passerelles. Révéler Brisevent à la cinquième étape. Si l’Air est choisi en premier, conserver le départ au village.

Le build 263 propose déjà la bifurcation et la visite à la cinquième étape. Cette branche remplace les décors simplifiés par les aquarelles validées et recale le parcours.

Les tests du code ont couvert 320 états et les 24 ordres de choix des éléments. Le rendu en jeu reste à vérifier. Le village de Brisevent déjà publié est exclu de cette liste.

## Combat · 21 décembre 2026

- [ ] Ajouter « Recommencer le duel » dans les paramètres du combat. Demander confirmation, permettre l’annulation et relancer la même rencontre sans défaite ni changement de progression.

Tests locaux du bouton et des actions de redémarrage effectués. Affichage sur appareil à vérifier.
