// Exécuter avec node tests/stabilite.cjs depuis le projet. Aucun réseau.
const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const html=fs.readFileSync(__dirname+"/../index.html","utf8");
const scripts=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1]);
scripts.forEach(s=>new vm.Script(s));
const noop=()=>{};
function session(api,store=new Map()){
 const el=()=>({classList:{add:noop,remove:noop,toggle:noop,contains:()=>false},addEventListener:noop,style:{setProperty:noop},dataset:{},appendChild:noop,querySelector:()=>null,querySelectorAll:()=>[],getContext:()=>null,setAttribute:noop});
 const nodes={},context=vm.createContext({console,assert,api,noop,URLSearchParams,URL,location:{hash:"",search:"",protocol:"https:"},navigator:{onLine:true},matchMedia:()=>({addEventListener:noop}),document:{...el(),body:el(),documentElement:el(),getElementById:k=>nodes[k]??=el(),createElement:el},
 localStorage:{getItem:k=>store.get(k)??null,setItem:(k,v)=>store.set(k,String(v)),removeItem:k=>store.delete(k)},confirm:()=>true,addEventListener:noop,setTimeout:noop,clearTimeout:noop,requestAnimationFrame:noop,fetch:()=>new Promise(noop),Image:class{},MutationObserver:class{observe(){}}});
 context.window=context;
 const run=x=>vm.runInContext(x,context,{timeout:4000});
 for(const s of scripts)run(s.split('welcome204();openRecovery();')[0]);
 run('sb=api;showHome=homeR=noop;AC={id:"test",exp:Infinity}');
 return run;
}
const run=session(noop);
run(`
assert(MIR_BACK.includes('class="mirBack"'));
assert(MIR_BACK.includes('dos-mir-bronze.webp'));
for(const e of LANDS)assert.equal(backFor([e]),MIR_BACK);
for(const k of Object.keys(CB)){
 const m=backFor(k.split("+"));
 assert(m.includes('mirBack fusionBack')&&m.includes('<svg')&&m.includes('stroke='))
}
`);
assert(html.includes(':root.duel256 .mirBack{border-width:0!important}'));
assert(!html.includes('.mirBack,.lstack .edg{border-color:var(--card-rim)'));
assert(html.includes(':root.duel256{--card-rim:#fff}'));
assert(html.includes('.lstack .edg{border-color:var(--card-rim)!important}'));
console.log("OK · MIR classique, six fusions, règle des dos en duel, rectos et terrains.");
assert(html.includes("#rw .mirBack{border-width:0!important}"));
assert(!html.includes("#rwb .mirBack{border-width:clamp"));
run(`
for(const preview of [true,false])for(const quiet of [true,false]){
 const flags=new Set(),handlers={};let now=0,awards=0;
 globalThis.performance={now:()=>now};
 const el={style:{setProperty:noop},getBoundingClientRect:()=>({left:0,top:0,width:20,height:30})};
 const root={...el,setAttribute:noop,focus:noop,classList:{add:k=>flags.add(k)},querySelector:s=>s==="#rwk img"?null:el,addEventListener:(k,fn)=>handlers[k]=fn};
 document.createElement=()=>root;
 showReward205({preview,back:MIR_BACK,front:"recto",name:"Test",sub:"Test",color:"#123"},()=>awards++,quiet);
 assert.equal(root.id,"rw");
 for(const id of ["rwb","rwd"])assert(root.innerHTML.includes("<div id='"+id+"'>"+MIR_BACK));
 handlers.click({stopPropagation:noop});assert(flags.has("open"));
 now=1000;handlers.click({stopPropagation:noop});assert(flags.has("flying"));assert.equal(awards,1);
}
`);
console.log("OK · Obtention, aperçu, animation normale et réduite, retournement et envol");
