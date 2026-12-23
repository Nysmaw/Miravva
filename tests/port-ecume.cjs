// Exécuter avec node tests/port-ecume.cjs depuis le projet. Aucun réseau.
const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const html=fs.readFileSync(__dirname+"/../index.html","utf8");
const scripts=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1]);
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
AC=null;
for(const order of [["eau"],["air","eau"],["feu","air","eau"],["feu","terre","air","eau"]]){
 SV.ord=order;
 for(const el of order)for(let i=0;i<9;i++){
  const out=atlas209(el,i,"");
  assert.equal(out.includes("data-coast="),el==="eau"&&order.length>1&&i<4,el+" "+i);
  if(el==="eau"&&i===4&&order.length>1)assert(out.includes("villagePin"));
 }
}
console.log("OK · 90 cartes, arrivée uniquement aux rangs 2 à 4, étapes 0 à 3.");
innerWidth=390;innerHeight=844;document.hidden=false;
let queue=new Map(),seq=0,now=1,keys={};window.addEventListener=(k,f)=>keys[k]=f;
requestAnimationFrame=f=>{queue.set(++seq,f);return seq};cancelAnimationFrame=id=>queue.delete(id);
MutationObserver=class{observe(){}disconnect(){}};
document.createElement=()=>({dataset:{},setAttribute:noop,style:{},firstElementChild:{style:{}},remove:noop});
function frames(n){for(let i=0;i<n;i++){now+=16;const tasks=[...queue.values()];queue.clear();tasks.forEach(f=>f(now))}}
function rig(step,w=390,h=844){
 const hero={style:{}},listeners={},root={querySelector:()=>null,append:noop};
 const road={offsetHeight:w*2,getBoundingClientRect:()=>({top:100-panel.scrollTop,left:0,width:w,height:w*2})};
 let count=0;
 const panel={isConnected:true,clientHeight:h,scrollTop:0,parentNode:root,dataset:{coast:String(step)},getBoundingClientRect:()=>({top:0}),querySelector:q=>q===".hero209"?hero:road,addEventListener:(k,fn)=>listeners[k]=fn,setPointerCapture:noop};
 mountCoast(panel,{click:()=>count++});
 const event=(type,y,x=55)=>listeners[type]({clientX:x,clientY:y,isPrimary:true,button:0,pointerId:1,target:{closest:()=>false}});
 return {panel,event,hero,road,hits:()=>count,y:()=>Math.round((parseFloat(hero.style.top)-84.375)*15.36)}
}
for(const [w,h] of [[320,568],[390,844],[640,900],[440,360]]){
 coastMemory=null;
 for(let d=0;d<4;d++){
  const a=rig(d,w,h);assert.equal(a.y(),Math.round(coastLimit(d-1)));
  a.event("pointerdown",250);a.event("pointermove",180);frames(410);
  assert.equal(a.hits(),1);assert.equal(a.y(),Math.round(coastLimit(d)));assert.equal(queue.size,0);
  assert(Math.abs(parseFloat(a.hero.style.left)*5.12-coastPoint(a.y())[0])<0.1)
 }
}
console.log("OK · 4 duels sur 4 formats, arrêt sans franchissement, une ouverture par étape.");
coastMemory=null;
const a=rig(3),initial=a.y();
a.event("pointerdown",400);a.event("pointermove",380);frames(50);a.event("pointerup",380);frames(30);
const half=a.y();assert(half<initial&&half>initial-40);
a.event("pointerdown",400);a.event("pointermove",455);frames(40);
assert(a.y()>half);a.event("pointercancel",455);const frozen=a.y();frames(50);assert.equal(a.y(),frozen);
keys.keydown({key:"ArrowUp",preventDefault:noop,target:{closest:()=>false}});frames(24);keys.keyup({key:"ArrowUp"});frames(40);assert(a.y()<frozen);
const dest=a.y()-32,x=coastPoint(dest)[0]*390/512,ty=a.road.getBoundingClientRect().top+dest*390/512;
a.event("pointerdown",ty,x);a.event("pointerup",ty,x);frames(120);assert.equal(a.y(),dest);
a.panel.coastWalk();frames(12);keys.blur();assert.equal(queue.size,0);
a.panel.coastWalk();frames(300);assert.equal(a.hits(),1);
console.log("OK · Vitesse, retour, relâchement, annulation, clavier, toucher, interruption et marche automatique.");
`)
session(noop)(`
let visual=null;const hero={style:{left:"50%",top:"100%"},isConnected:true,after:s=>visual=s};
document.createElement=()=>({dataset:{},setAttribute:noop,style:{}});
globalThis.Image=class{set src(s){this.naturalWidth=960;this.naturalHeight=1200;this.onload()}};
SV.avatar="m";DVOFF=false;
const showPose=coastAnimator(hero);
showPose(0,0);assert.equal(visual.dataset.gait,"idle");
for(const [gait,rate,length] of [["walk",43,40],["run",90,61]]){
 const frames=new Set();
 for(let i=0;i<8;i++){showPose(length/8,rate);frames.add(visual.style.backgroundPosition);assert.equal(visual.dataset.gait,gait)}
 assert.equal(frames.size,8)
}
showPose(0,0);assert.equal(visual.dataset.gait,"idle");
DVOFF=true;showPose(0,0);assert(visual.hidden);assert.equal(hero.style.opacity,"");
SV.avatar="f";assert.equal(coastAnimator(hero),null);
console.log("OK · Repos, 8 poses par allure, retour au repos, mouvement réduit, second avatar");
`)
