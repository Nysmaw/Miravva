// Charger les scripts classiques du jeu dans l'ordre déclaré par la page.
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const html = fs.readFileSync(path.join(root, 'ancien.html'), 'utf8');
const scripts = Array.from(html.matchAll(/<script src="([^"?]+)(?:\?[^"]*)?"><\/script>/g),
  ([, file]) => fs.readFileSync(path.join(root, file), 'utf8'));
if (scripts.length !== 5) throw Error('Vérifier le chargement des scripts de Miravva');
module.exports = scripts;
