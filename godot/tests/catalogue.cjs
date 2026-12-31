// Références v27 produites par le moteur historique avant sa fermeture.
const fs = require('node:fs')
const assert = require('node:assert/strict')
const {cartes, paires} = require('./v27/catalogue.json')
const source = fs.readFileSync(__dirname + '/../projet/duel/catalogue.gd', 'utf8')
const gd = JSON.parse(source.split('const CARTES = ')[1].replace(/,\s*}/g, '}'))
assert.deepStrictEqual(gd, cartes)
assert.deepStrictEqual(JSON.parse(source.match(/^const PAIRES = (.*)$/m)[1]), paires)
assert.equal(Object.keys(gd).length, 131)
assert.equal(Object.keys(paires).length, 6)
for (const el of ['eau','feu','terre','air']) {
  assert.equal(gd['esp_'+el].a, 3)
  assert.equal(gd['esp_'+el].h, 3)
}
console.log('131 entrées et 6 fusions conformes à la v27')
