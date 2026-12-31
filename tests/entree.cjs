const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const read = file => fs.readFileSync(__dirname + '/../' + file, 'utf8');
const script = read('index.html').match(/<script>([\s\S]*?)<\/script>/)[1];
const base = 'https://example.test/Miravva/';
function destination(path) {
  const location = new URL(path, base);
  let cible;
  location.replace = url => { cible = new URL(url, location).href };
  vm.runInNewContext(script, {location, URLSearchParams});
  return cible;
}
for (const path of ['./', 'index.html', '?v=395', '?source=icone#menu'])
  assert.equal(destination(path), base + 'monde/');
for (const suffix of ['#access_token=a%2Bb&refresh_token=abc&type=recovery',
  '?code=123&state=aa%2Fb#abc', '?token_hash=abc&type=signup',
  '?lang=fr#type=recovery&access_token=q%3D%3D', '#error_code=otp_expired&error_description=Lien+expir%C3%A9',
  '?error=access_denied', '#type=magiclink', '#access_token=123'])
  for (const path of ['./', 'index.html'])
    assert.equal(destination(path + suffix), base + 'ancien.html' + suffix);
const manifest = JSON.parse(read('manifest.json'));
assert.equal(new URL(manifest.id, base).href, base);
assert.equal(new URL(manifest.start_url, base).href, destination('./'));
assert.equal(manifest.orientation, 'landscape');
assert.match(read('ancien.html'), /Ancienne version, plus mise à jour/);
assert.match(read('monde/index.html'), /href="\.\.\/manifest\.json/);
console.log('OK · Entrée Godot, retours de compte et manifeste.');
