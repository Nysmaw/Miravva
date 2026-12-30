// Exécuter avec node tests/port-ecume.cjs depuis le projet. Aucun réseau.
const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const scripts=require('./scripts.cjs');
scripts.forEach(s=>new vm.Script(s));
const noop=()=>{};
function session(api,store=new Map()){
 const el=()=>({classList:{add:noop,remove:noop,toggle:noop,contains:()=>false},addEventListener:noop,style:{setProperty:noop},dataset:{},appendChild:noop,querySelector:()=>null,querySelectorAll:()=>[],getContext:()=>null,setAttribute:noop});
 const nodes={},context=vm.createContext({console,assert,api,noop,AbortController,URLSearchParams,URL,location:{hash:"",search:"",protocol:"https:"},navigator:{onLine:true},matchMedia:()=>({addEventListener:noop}),document:{...el(),body:el(),documentElement:el(),getElementById:k=>nodes[k]??=el(),createElement:el},
 localStorage:{getItem:k=>store.get(k)??null,setItem:(k,v)=>store.set(k,String(v)),removeItem:k=>store.delete(k)},confirm:()=>true,addEventListener:noop,setTimeout:noop,clearTimeout:noop,requestAnimationFrame:noop,fetch:()=>new Promise(noop),Image:class{},MutationObserver:class{observe(){}}});
 context.window=context;
 const run=x=>vm.runInContext(x,context,{timeout:4000});
 for(const s of scripts)run(s.split('welcome204();openRecovery();')[0]);
 run('sb=api;showHome=homeR=noop;AC={id:"test",exp:Infinity}');
 return run;
}
session(noop)(`
AC=null;r=()=>{};endTurn=()=>{};forgetFight=()=>{};endBlock=()=>{};
SV.ord=["feu","eau"];SV.ex={feu:9,eau:1,air:0,terre:0};SV.adk={};
startMap("eau",1);
function copies(id){const p=G.p[0];return [...p.hand,...p.deck,...p.disc].filter(c=>c.cid===id).length}
const crystal=cardById("n:cri");
function useCrystal(id){
 const p=G.p[0];p.deck.push(...p.hand);p.hand=[];
 const i=p.deck.findIndex(c=>c.cid==="n:cri");assert(i>=0);p.disc.push(p.deck.splice(i,1)[0]);
 G.p[1].board=[{src:[cardById(id)]}];eff(0,crystal);
}
assert.equal(G.learn,"n:pes");assert.equal(copies("n:pes"),2);
useCrystal("n:pes");console.log("Eau deuxième, après Cristal",copies("n:pes"));assert.equal(copies("n:pes"),2);
assert.equal(G.p[0].hand[0].cid,"n:pes");assert.equal(G.p[0].deck.filter(c=>c.cid==="n:pes").length,1);
for(const first of LANDS){
 SV.ord=[first];SV.ex[first]=1;
 startMap(first,1);assert.equal(copies("n:pes"),0);useCrystal("n:pes");assert.equal(copies("n:pes"),1);
}
let n=0, combats=0;
function perm(order){
 if(order.length<4){for(const e of LANDS)if(!order.includes(e))perm([...order,e]);return}
 for(let k=1;k<=3;k++){
  const e=order[k];SV.ord=order.slice(0,k+1);SV.adk={};SV.ex=Object.fromEntries(order.map((x,j)=>[x,j<k?19:0]));
  for(let i=0;i<20;i++){SV.ex[e]=i;let c=advDeck(e);assert(withinAdventureLimits(c),JSON.stringify(c));n++}
  SV.ex[e]=1;startMap(e,1);let before=copies("n:pes");useCrystal("n:pes");assert.equal(copies("n:pes"),before);combats++;
  if(k===1){
   SV.ex[e]=9;const valid=fusionDeck();assert.equal(dkN(valid),40);assert(withinAdventureLimits(valid));
   const bad={...valid,"n:pes":3,"n:sag":1};SV.adk.region={pair:fusionPair(),deck:bad};
   assert.equal(fusionDeck()["n:pes"],2);assert.equal(dkN(fusionDeck()),40);assert.equal(bad["n:pes"],3);
   SV.adk={};SV.ex[e]=10;const legal=deckAt(e,10);assert(advOk(legal,e));SV.adk[e]={...legal,"n:pes":3,"n:sag":1};
   assert(!advOk(SV.adk[e],e));assert.equal(advDeck(e)["n:pes"],2);assert.equal(dkN(advDeck(e)),40)
  }
 }
}
perm([]);console.log("OK",n,"compositions,",combats,"combats, initiation, personnalisation et fusion");
SV.ord=["feu","eau"];SV.ex.eau=1;SV.adk={};startMap("eau",1);
const p=G.p[0];p.disc.push(...p.deck,...p.hand);p.hand=[];p.deck=[cardById("n:cri"),cardById("n:pel")];
useCrystal("n:pes");assert.equal(p.hand[0].cid,"n:pel");assert.equal(copies("n:pes"),2);
// Premier duel de l'Eau : la main et la pioche contiennent exactement les cartes annoncées, plus deux Petits élémentaires.
SV.ord=["eau"];SV.ex.eau=0;SV.st=3;SV.cr=1;SV.pr=1;startHand=()=>{};startIntro("eau");
const duel={};for(const c of [...G.p[0].hand,...G.p[0].deck])duel[c.cid]=(duel[c.cid]||0)+1;
assert.equal(duel["n:pel"],2);delete duel["n:pel"];
const sorted=o=>JSON.stringify(Object.entries(o).sort());assert.equal(sorted(duel),sorted(advDeck("eau")));assert(duel["n:mrl"]&&duel["s:eau:plu"]);
// Le Cristal et le Prospecteur n'entrent dans le deck qu'une fois remis par le prospecteur.
SV.st=2.7;SV.pr=0;assert(!advDeck("eau")["n:cri"]&&!advDeck("eau")["n:pro"]);SV.pr=1;assert(advDeck("eau")["n:cri"]&&advDeck("eau")["n:pro"]);
SV.st=.5;SV.cr=SV.pr=0;assert(!advDeck("eau")["n:sag"]&&advDeck("eau")["n:mrl"]);
SV.ord=["air"];startIntro("air");assert(!G.city);
console.log("OK · Premier duel de l'Eau avec le Mur et la Pluie")
`)
