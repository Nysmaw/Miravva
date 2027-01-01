#!/usr/bin/env bash
# Exécuter après avoir augmenté config/version. Le chargeur accepte également
# le fichier unique généré par fabrication/publier.sh lors d'une publication classique.
set -eu
cd "$(dirname "$0")"
bash ../fabrication/publier.sh
python3 - <<'PY'
from pathlib import Path
import re
d=Path('../../monde')
p=d/'jeu.bin'
b=p.read_bytes()
html=d/'index.html'
s=html.read_text()
assert len(b)==int(re.search('pck:([0-9]+)',s)[1]) and b[:4]==b'GDPC'
if 'ambiance.js' not in s:
 s=s.replace('<script src="moteur.js">','<script src="ambiance.js"></script>\n<script src="moteur.js">')
 ancien="return lire('jeu.bin?v='+version).then(b=>new Response(new Blob(b)))"
 assert ancien in s
 s=s.replace(ancien,'return paquet()').replace('// Le moteur est rangé',"""async function paquet(){
 const morceaux=await lire('jeu.bin?v='+version);
 const n=morceaux.reduce((a,b)=>a+b.length,0);
 if(n<tailles.pck){
  const suite=await Promise.all(Array.from({length:Math.ceil(tailles.pck/n)-1},(_,i)=>lire('jeu-'+(i+1)+'.bin?v='+version)));
  for(const bloc of suite)morceaux.push(...bloc);
 }
 const fichier=new Blob(morceaux);
 if(fichier.size!==tailles.pck)throw Error('Téléchargement incomplet. Recharge la page.');
 return new Response(fichier);
}
// Le moteur est rangé""")
html.write_text(s)
for i,j in enumerate(range(0,len(b),7500000)):
 (d/(f'jeu-{i}.bin' if i else 'jeu.bin')).write_bytes(b[j:j+7500000])
# Contrôler que le navigateur réassemble exactement le paquet validé.
if b"".join((d/(f"jeu-{i}.bin" if i else "jeu.bin")).read_bytes() for i in range((len(b)+7499999)//7500000))!=b:
 raise SystemExit("Découpage du paquet web incorrect")
PY
