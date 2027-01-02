# Comptes Miravva pour Godot

Essai isolé de la v67. Le démarrage passe par comptes/menu.tscn. L'entrée technique duel/entree.tscn reste disponible pour les reprises et le duel libre. Le compte est accessible depuis les réglages pendant l'exploration. La partie reprend au dernier point enregistré par le jeu, sans sauvegarde au milieu d'un duel.

## Avant toute mise en service

L'accès réseau est désactivé dans comptes/service.gd. Aucun courriel ne part de cet essai. La préparation du serveur et la publication du jeu sont deux opérations distinctes.

1. Faire relire installation.sql avant toute intervention sur le projet. La table de parties est indépendante des anciens profils. La suppression du compte Auth supprime aussi l'ancien profil par cascade. Vérifier les dépendances et la politique de conservation avant activation. Garder prive_miravva hors des schémas exposés. Les fonctions publiques utilisent le contexte de la session et aucune clé secrète côté client.
2. Sur un environnement de test autorisé, appliquer la migration. Configurer les modèles de confirmation et de connexion Supabase avec le code {{ .Token }} et vérifier le service d'envoi. Garder les liens existants nécessaires aux autres clients. Vérifier que les sessions par code fournissent bien une preuve OTP récente avant de tester la suppression sur un compte jetable.
3. Activer ACTIF dans une construction de test seulement après ces contrôles. Tester les deux appareils, la reconnexion, les courriels expirés, un ancien compte, deux parties divergentes et la suppression. Vérifier la saisie sur Safari et iOS, le retour au jeu et le stockage persistant. Puis demander la validation pour publier.

## Conservation des données

Le dossier invité v67 reste en place. Les données de chaque compte sont isolées par identifiant. Le transfert proposé à la première connexion copie la progression Godot, les decks, le livre et les préférences. Aucun ancien deck du moteur web n'est importé. Le zoom reste local.

Les jetons restent en mémoire. Un code est redemandé au lancement pour synchroniser. La case de jeu hors ligne permet de rouvrir localement le dernier profil sans code sur cet appareil. La déconnexion retire cet accès mais conserve les fichiers pour ne pas perdre de progression non envoyée. L'effacement du compte retire les copies locales sur l'appareil utilisé, sans effacement à distance des autres appareils hors ligne.

En cours de partie, le client contrôle les modifications toutes les cinq secondes et réessaie après une erreur. La révision attendue est vérifiée dans la même requête que l'écriture. En cas de conflit, la copie locale est conservée et le choix se fait dans Réglages → Compte. Avant de changer d'appareil, vérifier la mention « Partie synchronisée » dans cet écran.

## Tests locaux

Utiliser un dossier utilisateur jetable pour chaque test depuis la racine du dépôt.

```sh
for test in comptes menu_comptes livre portes detour reprises_fort chapitre_eau
do
  profil=$(mktemp -d)
  TEST_ILES="$profil" MIRAVVA_TEST_PLUIE="$profil" XDG_DATA_HOME="$profil" godot --headless --fixed-fps 60 --path godot/projet --script "$PWD/godot/tests/$test.gd" || exit 1
done
```

Le test menu_comptes utilise un service simulé. Le test SQL utilise PostgreSQL en mémoire avec des utilisateurs et sessions fictifs. Lancer node godot/tests/comptes.mjs avec @electric-sql/pglite disponible. Ces tests ne valident ni la livraison réelle des mails ni le fonctionnement du serveur de production.
