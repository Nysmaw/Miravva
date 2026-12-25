// Exécuter avec node tests/ile.cjs depuis le projet. Aucun réseau.
// L'île : premier élément au centre, première fusion obligatoire, puis ordre libre jusqu'au retour.
const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const html=fs.readFileSync(__dirname+"/../index.html","utf8");
const scripts=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1]);
const noop=()=>{};
function session(store=new Map(),api=()=>new Promise(noop)){
 const el=()=>({classList:{add:noop,remove:noop,toggle:noop,contains:()=>false},addEventListener:noop,style:{setProperty:noop},dataset:{},appendChild:noop,querySelector:()=>null,querySelectorAll:()=>[],getContext:()=>null,setAttribute:noop});
 const nodes={},context=vm.createContext({console,assert,api,AbortController,URLSearchParams,URL,location:{hash:"",search:"",protocol:"https:"},navigator:{onLine:true},matchMedia:()=>({addEventListener:noop}),
  document:{...el(),body:el(),documentElement:el(),getElementById:k=>nodes[k]??=el(),createElement:el,createElementNS:el},
  localStorage:{getItem:k=>store.get(k)??null,setItem:(k,v)=>store.set(k,String(v)),removeItem:k=>store.delete(k)},confirm:()=>true,addEventListener:noop,setTimeout:noop,clearTimeout:noop,requestAnimationFrame:noop,fetch:()=>new Promise(noop),Image:class{},MutationObserver:class{observe(){}}});
 context.window=context;
 const run=x=>vm.runInContext(x,context,{timeout:20000});
 for(const s of scripts)run(s.split("welcome204();openRecovery();")[0]);
 run("showHome=homeR=r=noop=()=>{};");
 return run
}
const helpers=`
const pick=l=>l[Math.random()*l.length|0];
function fresh(e){SV.ord=[e];SV.ex={feu:0,eau:0,terre:0,air:0};SV.ex[e]=9;SV.adk={};SV.q={};SV.cr=1;SV.fu=0;H.me=null;H.powerPath=null;G=null}
function learn(e,side){const s=isleData();SV.ord.push(e);if(side&&!s.spot[side])SV.adk.isle={...s,spot:{...s.spot,[side]:e}};goTo(e)}
function reload(){SV.adk=JSON.parse(JSON.stringify(SV.adk));H.me=null}
function clear(){
 const k=isleAt();
 if(!k.includes("+")){for(let i=SV.ex[k];i<9;i++){assert.equal(isleChoices().any,false);SV.ex[k]=i+1}return k}
 assert.equal(isleChoices().any,false);
 saveFusion({visited:true});assert.equal(isleAt(),k);
 const deck=fusionDeck();assert.equal(dkN(deck),40);assert(withinAdventureLimits(deck));
 for(const e of k.split("+"))assert.equal(deck["l:"+e],8);
 fusionStart();assert.equal(G.map.region,k);assert.deepEqual([...G.p[0].els].sort(),k.split("+"));
 assert.equal(!!G.union,SV.ord.length===2);
 for(let i=0;i<9;i++){assert.equal(fusionState().step,i);assert.equal(isleAt(),k);saveFusion({step:i+1})}
 G=null;return k
}
function drawn(){const m=avvaOverview();assert(!/undefined|NaN/.test(m.svg+m.label),m.svg.match(/.{60}(undefined|NaN).{20}/)?.[0]);return m}`;
session()(helpers+`
const islands=new Set;let crossed=0;
for(let n=0;n<240;n++){
 fresh(LANDS[n%4]);const start=SV.ord[0],seen=[start];
 for(let guard=0;;guard++){
  assert(guard<12);const c=isleChoices();drawn();
  if(seen.length===10){
   assert(c.home&&!c.fusions.length&&!c.unknown.length);goTo(start,true);reload();
   assert.equal(isleAt(),start);const end=isleChoices();
   assert(!end.any);assert.equal(end.visit.length,9);drawn();
   for(const k of end.visit){goTo(k);assert.equal(isleAt(),k)}
   break
  }
  if(seen.length===2){assert.equal(isleAt(),key(...SV.ord))}
  else{
   assert(c.any);
   for(const f of c.fusions)assert(f.split("+").every(e=>SV.ex[e]>=9)&&!seen.includes(f));
   if(seen.length===3)assert.equal(c.fusions.length,0);
   const to=pick([...c.fusions,...c.unknown]);
   if(c.unknown.includes(to))learn(to,pick(Object.keys(isleSides).filter(s=>!isleData().spot[s])));
   else{const m=avvaOverview({to});crossed+=!!m.crossed.length;assert(islePanel({to},m.crossed).includes("data-leave"));goTo(to)}
  }
  if(n%3===0)reload();
  seen.push(clear());
  assert.deepEqual([...isleData().walk],seen)
 }
 const {spot}=isleData();islands.add([start,spot.T,spot.L,spot.R].join());
 assert.equal(new Set(seen).size,10)
}
assert.equal(islands.size,24);
console.log("OK · 240 parcours complets, 24 îles, retours par un village visité :",crossed);
// Le chapitre 3 commencé sur place ferme la suite jusqu'à sa fin.
fresh("air");H.powerPath="air";assert(!isleChoices().any);SV.ex.air=12;assert(!isleChoices().any);SV.ex.air=19;assert(isleChoices().any);H.powerPath=null;
// Anciennes sauvegardes.
fresh("air");SV.ord=["air","eau"];SV.ex.eau=9;assert.equal(isleAt(),"air+eau");
SV.adk={region:{pair:"air+eau",visited:true,step:4,stamp:1}};assert.equal(isleAt(),"air+eau");assert.equal(fusionState().step,4);
SV.adk={region:{pair:"air+eau",visited:true,step:9,stamp:1}};assert.equal(isleAt(),"air+eau");assert.equal([...isleChoices().unknown].sort().join(),"feu,terre");
SV.adk.region.back="eau";assert.equal(isleAt(),"eau");SV.ex.eau=13;assert.equal(isleAt(),"eau");assert(isleChoices().any);
SV.ord=["air","eau","feu"];SV.ex.feu=4;assert.equal(isleAt(),"feu");assert(!isleChoices().any);
assert.equal([...isleData().walk].join(),"air,eau,air+eau,feu");
SV.ex.feu=9;assert.equal([...isleChoices().fusions].sort().join(),"air+feu,eau+feu");drawn();
fresh("air");SV.ord=["air","eau"];SV.ex.eau=12;assert.equal(isleAt(),"eau");assert(!isleChoices().any);
SV.ex.eau=19;assert.equal(isleChoices().fusions.join(),"air+eau");assert(!isleChoices().unknown.length);
fresh("air");SV.ord=[...LANDS];for(const e of LANDS)SV.ex[e]=19;assert.equal(isleChoices().fusions.length,6);drawn();
// Retour au premier carrefour : l'île repart de zéro.
rewindFork();assert.equal(SV.ord.length,1);assert.equal(isleData().walk.length,1);assert.equal(isleChoices().unknown.length,3);
console.log("OK · Chapitre 3 en cours, anciennes sauvegardes et retour au carrefour.");
`);
// Un autre appareil retrouve la même île.
(async()=>{
 const run=session(new Map(),async(path,opts)=>opts?.method==="POST"?null:[{xp:0,pseudo:"Test",ex:remote}]);
 const remote={_v:2,air:9,eau:9,feu:9,terre:0,_o:["air","eau","feu"],_s:[],_a:{region:{pair:"air+eau",visited:true,started:true,step:9,stamp:5},regions:{"air+feu":{pair:"air+feu",visited:true,started:true,step:3,stamp:6}},isle:{spot:{R:"eau",T:"feu"},walk:["air","eau","air+eau","feu","air+feu"],at:"air+feu",stamp:7}}};
 await run('sb=api;AC={id:"test",exp:Infinity};loadProfile()');
 run(`assert.equal(isleAt(),"air+feu");assert.equal(fusionState().step,3);assert.equal(isleData().spot.R,"eau");assert.equal(regionOf("air+eau").step,9);
 assert.equal([...isleData().walk].join(),"air,eau,air+eau,feu,air+feu");console.log("OK · Même île sur un autre appareil.")`)
})().catch(e=>{console.error(e);process.exit(1)});
