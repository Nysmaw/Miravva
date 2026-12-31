// Exécute les définitions historiques, sans charger l'interface ni les comptes.
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
process.chdir(__dirname+'/../..')
const source=['cartes.js','combat.js'].map(x=>fs.readFileSync(x,'utf8')).join('\n')
const {SP,NEU,EL,TYP,HY,formCost,ABS,moName,morphC,costOf}=vm.runInNewContext(source+'\n;({SP,NEU,EL,TYP,HY,formCost,ABS,moName,morphC,costOf})',{CE:{}})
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
const paires={}
for(const [el,T] of Object.entries(TYP)){
 if(!T.k)continue
 paires[el]=T.els
 const [sid,snom,cc,...suite]=HY[T.k]
 sort([sid,snom,Object.values(cc).reduce((a,b)=>a+b),...suite,cc],el)
 ref['parchemin_'+el]={...ref.parchemin,el,nom:parchemins[T.k]}
 for(const [id,,cost] of NEU){
  const k=aliases[id]||id,cout=formCost({id,cost},el)
  if(id==='tmp'){ref['tmp_'+el]={...ref.tmp,el,nom:moName(id,el)};continue}
  if(ref[k].type!=='creature')continue
  const m=morphC({id},el,{[T.els[0]]:1,[T.els[1]]:cout-1}),mots=[m.ab,m.dg,m.kw].filter(Boolean)
  ref[k+'_'+el]={type:'creature',nom:m.name,el,cout,a:m.a,h:m.h,mots,id,texte:mots.map(k=>ABS[k]).join('\n')}
 }
}
if(process.argv.includes('--generer')){
 fs.writeFileSync('godot/projet/duel/catalogue.gd','extends RefCounted\n# Généré par godot/tests/catalogue.cjs depuis cartes.js et combat.js.\nconst PAIRES = ' + JSON.stringify(paires) + '\nconst CARTES = {\n'+Object.entries(ref).map(([k,v])=>'\t"'+k+'": '+JSON.stringify(v)+',').join('\n')+'\n}\n')
}else{
 const gd=JSON.parse(fs.readFileSync('godot/projet/duel/catalogue.gd','utf8').split('const CARTES = ')[1].replace(/,\s*}/g,'}'))
 assert.deepEqual(gd,ref)
 assert.deepEqual(JSON.parse(fs.readFileSync('godot/projet/duel/catalogue.gd','utf8').match(/^const PAIRES = (.*)$/m)[1]),JSON.parse(JSON.stringify(paires)))
 assert.equal(Object.keys(gd).length,131)
 for(const el of Object.keys(EL)){
   assert.equal(gd['esp_'+el].a,3)
   assert.equal(gd['esp_'+el].h,3)
   assert.equal(gd['mur_'+el].nom,moName('mrl',el))
 }
 console.log(Object.keys(ref).length,'entrées conformes, dont les formes neutres')
}

// Comparaison des menus exacts de combat.js. Pour les grandes formes le
// jeu web passe par un paiement, puis formOptions et affordableForm.
if(process.env.MIRAVVA_PRIX){
 const moteur=vm.runInNewContext(source+'\n;({formChoices,formOptions,affordableForm,formSelection})',{CE:{},LANDS:Object.keys(TYP).slice(0,4)})
 const cas=[]
 for(const [a,b] of Object.values(paires)){
  for(let x=0;x<=7;x++)for(let y=0;y<=7;y++){
   const p={lands:[...Array(x).fill({el:a}),...Array(y).fill({el:b})]}
   for(const id of ['pes','pel','mrl','ele','esp','col','drg','tmp']){
    const k=aliases[id]||id,c={id,cost:ref[k].cout}
    const formes=new Set()
    if(['pes','pel','mrl'].includes(id)){
      for(const f of moteur.formChoices(p,c))formes.add(f.t)
    }else{
      for(let n=0;n<=c.cost;n++){
       const al={[a]:n,[b]:c.cost-n}
       for(const t of moteur.formOptions(al,c.cost)){
        moteur.formSelection.set(al,t)
        if(moteur.affordableForm(p,c,al)===t)formes.add(t)
       }
      }
    }
    cas.push([a,b,x,y,k,[...formes].sort()])
   }
  }
 }
 fs.writeFileSync(process.env.MIRAVVA_PRIX,JSON.stringify(cas))
}
