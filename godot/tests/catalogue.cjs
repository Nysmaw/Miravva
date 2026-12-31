// Exécute les définitions historiques, sans charger l'interface ni les comptes.
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
process.chdir(__dirname+'/../..')
const source=['cartes.js','combat.js'].map(x=>fs.readFileSync(x,'utf8')).join('\n')
const {SP,NEU,EL,ABS,moName,morphC,costOf}=vm.runInNewContext(source+'\n;({SP,NEU,EL,ABS,moName,morphC,costOf})',{CE:{}})
const ref={}
const parchemins=vm.runInNewContext('('+fs.readFileSync('jeu.js','utf8').match(/^const PNM=(\{[^}]+\})/m)[1]+')')
const aliases={mrl:'mur',pro:'prospecteur',cri:'cristal',sag:'parchemin',plu:'pluie',mar:'tourbillon',bdf:'boule',nue:'pluie_feu'}
function sort([id,nom,cout,cible,texte,court,cc],el=''){
 ref[id==='mur'?'benediction':aliases[id]||id]={type:'sort',nom,el,cout,cible:cible||'',texte,court,id,paiement:JSON.parse(JSON.stringify(costOf({el,neu:!el,cost:cout,cc:el?cc:null})))}
}
for(const row of NEU){
 const [id,nom,cout,,texte,court]=row
 if(row[7]!='c'){sort(row);continue}
 ref[aliases[id]||id]={type:'creature',nom,cout,texte,court,id,el:'',mots:[]}
}
for(const el of Object.keys(EL)){
 ref['energie_'+el]={type:'energie',nom:'Énergie '+el,el,cout:0}
 ref['parchemin_'+el]={...ref.parchemin,el,nom:parchemins[el]}
 for(const row of SP[el])sort(row,el)
 for(const [id,,cout] of NEU){
  const k=aliases[id]||id
  if(id==='tmp'){ref['tmp_'+el]={...ref.tmp,el,nom:moName(id,el)};continue}
  if(ref[k].type!=='creature')continue
  const m=morphC({id},el,{[el]:cout}),mots=[m.ab,m.dg,m.kw].filter(Boolean)
  ref[k+'_'+el]={type:'creature',nom:m.name,el,cout,a:m.a,h:m.h,mots,id,texte:mots.map(k=>ABS[k]).join('\n')}
 }
}
if(process.argv.includes('--generer')){
 fs.writeFileSync('godot/projet/duel/catalogue.gd','extends RefCounted\n# Généré par godot/tests/catalogue.cjs depuis cartes.js et combat.js.\nconst CARTES = {\n'+Object.entries(ref).map(([k,v])=>'\t"'+k+'": '+JSON.stringify(v)+',').join('\n')+'\n}\n')
}else{
 const gd=JSON.parse(fs.readFileSync('godot/projet/duel/catalogue.gd','utf8').split('const CARTES = ')[1].replace(/,\s*}/g,'}'))
 assert.deepEqual(gd,ref)
 assert.equal(Object.keys(gd).length,71)
 for(const el of Object.keys(EL)){
   assert.equal(gd['esp_'+el].a,3)
   assert.equal(gd['esp_'+el].h,3)
   assert.equal(gd['mur_'+el].nom,moName('mrl',el))
 }
 console.log(Object.keys(ref).length,'entrées conformes, dont les formes neutres')
}
