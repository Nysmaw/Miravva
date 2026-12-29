# Miravva · Globe d’Avva

Dossier de conception indépendant du jeu. Le globe A définit le relief et les côtes de référence. Les couleurs indiquent une répartition géométrique provisoire des régions. Elles ne fixent ni les frontières jouables ni les routes.

![Les dix régions sous quatre angles](Avva-Globe-4-vues.png)

## Explorer le globe

- [Globe tactile](Avva-Globe-tactile.html) — télécharger le fichier brut puis l’ouvrir dans un navigateur compatible JavaScript. Le relief est intégré au fichier. Glisser pour tourner et décocher « Couleurs des régions » pour voir les côtes.
- [Terres et mers](Avva-A-Vues.png) · [Rotation MP4](Avva-A.mp4) · [Rotation GIF](Avva-A.gif)
- [Carrefour 21](Avva-Carrefour-21-Globe-A.png) — face Eau, Feu, Terre, opposée à l’Air.
- [Coordonnées des dix repères régionaux et du Carrefour 21](coordonnees.json) — positions sur la sphère, sans précision à l’échelle des rues.
- [Étude géométrique initiale](Avva-Globe.html) · [Vues](Avva-Quatre-Vues.png) · [MP4](Avva-Rotation.mp4) · [GIF](Avva-Rotation.gif)

## Repères techniques

Le rayon vaut 1. L’axe Y pointe vers le nord. La longitude en degrés est calculée avec atan2(z, x), la latitude avec asin(y). Les quatre sommets du tétraèdre correspondent à l’Eau, l’Air, le Feu et la Terre. Les six autres repères sont les milieux des arêtes projetés sur la sphère.

Le fichier binaire original plans/h contient 2 048 × 1 024 altitudes relatives en float32 little-endian, puis autant d’identifiants régionaux en uint8. Les lignes vont du nord au sud, les colonnes de −180° à +180°. Une altitude positive représente la terre émergée. Utiliser idRelief du JSON pour les correspondances, car l’ordre de Bois et Foudre diffère entre le rendu JavaScript et le générateur C++. Le Carrefour 21 est un repère indépendant.

## Reproduire les rendus

Travailler dans une copie du dossier. Les commandes remplacent les rendus de cette copie. Dépendances utilisées sous Linux avec Node.js, sharp 0.35.6 et @napi-rs/canvas 0.1.100. Les polices Lato, Cormorant Garamond et DejaVu influencent la typographie.

```sh
npm install --no-save sharp@0.35.6 @napi-rs/canvas@0.1.100
cat avmap.js avmake.cjs > avgen.cjs
node avgen.cjs
node avtouch.cjs
node plans/plate.cjs
node repere/vue.cjs
node plans/globe.cjs
```

Les sources plans/terre.cpp et plans/r.cpp construisent le relief et le rendu naturel. Conserver plans/h comme référence exacte car la graine initiale n’est pas documentée ici. plans/stills regroupe quatre vues RGB de 780 × 780 et repere/g une vue RGB de 1 240 × 1 240. Les fichiers bruts d’origine permettent de refaire les planches sans dépendre des arrondis du compilateur. plans/map.png donne un aperçu du relief. plans/rotate.cjs produit les images de la rotation géométrique initiale.

Pour vérifier les fichiers d’origine avant toute régénération, exécuter `sha256sum -c SHA256SUMS` depuis ce dossier.
