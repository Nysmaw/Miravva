// Exécuter avec node tests/south-story.cjs depuis le projet. Aucun réseau.
const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const scripts=require('./scripts.cjs');
scripts.forEach(s=>new vm.Script(s));
const noop=()=>{};
function session(api,store=new Map(),world="full"){
 const el=()=>({classList:{add:noop,remove:noop,toggle:noop,contains:()=>false},addEventListener:noop,style:{setProperty:noop},dataset:{},appendChild:noop,querySelector:()=>null,querySelectorAll:()=>[],getContext:()=>null,setAttribute:noop});
 const nodes={},context=vm.createContext({console,assert,api,noop,touchPlace,AbortController,URLSearchParams,URL,location:{hash:"",search:"",protocol:"https:"},navigator:{onLine:true},matchMedia:()=>({addEventListener:noop}),document:{...el(),body:el(),documentElement:el(),getElementById:k=>nodes[k]??=el(),createElement:el},
 localStorage:{getItem:k=>store.get(k)??null,setItem:(k,v)=>store.set(k,String(v)),removeItem:k=>store.delete(k)},confirm:()=>true,addEventListener:noop,setTimeout:noop,clearTimeout:noop,requestAnimationFrame:noop,fetch:()=>new Promise(noop),Image:class{},MutationObserver:class{observe(){}}});
 context.window=context;context.document.documentElement.dataset={world};
 // Toucher une étape : rend le nombre d'ouvertures sur place, ou le bouton qui s'ouvrira à l'arrivée.
function touchPlace(root,a){
 const k={opened:0,held:false},button={dataset:{a},click:()=>k.opened++};
 root.click({isTrusted:true,timeStamp:1e6,target:{closest:()=>button},preventDefault(){k.held=true},stopPropagation:noop});
 return k
}
const run=x=>vm.runInContext(x,context,{timeout:240000});
 for(const s of scripts)run(s.split('welcome204();openRecovery();')[0]);
 run('sb=api;showHome=homeR=noop;AC={id:"test",exp:Infinity}');
 return run;
}
session(noop,new Map(),"port")(`
SV.ord=['eau'];SV.ex={eau:0};SV.q={eau:1};SV.cr=1;SV.pr=1;SV.st=2.7;
SV.mate="Ana";portCross(1)
assert.equal(portId(),"carriere")
assert(mapTab().includes('<iframe title="Pays de l’Eau"'))
southMemo={zone:"sud",x:-64,y:187,yaw:0}
act('mnode',{dataset:{e:'eau',i:'0'}})
assert(mapTab().includes("data-a='mgo'"))
H.bub=0;SV.ex.eau=1;H.quarry=1;H.out=0
assert(mapTab().includes("Retour à Port-Écume"))
speak242=noop;quarryEnd()
assert(mapTab().includes("Retour à Port-Écume"))
portCross(0)
assert.equal(portId(),"rapport")
assert.equal(port3DMemo.state.y,136)
assert(!southMemo)
portNext();portCross(1);assert.equal(portId(),'sentinelles')
assert(mapTab().includes("Va jusqu’à la carrière"))
console.log("OK · Binôme, duel, chantier, rapport, Sentinelles")
`)
