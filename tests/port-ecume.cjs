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
 const run=x=>vm.runInContext(x,context,{timeout:15000});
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
  const mode=out.match(/data-coast='(.*?)'/)?.[1];
  assert.equal(mode,order.indexOf(el)>0&&i<4?String(i):"port",el+" "+i);
  if(el==="eau"&&i===4&&order.length>1)assert(out.includes("villagePin"));
 }
}
console.log("OK · 90 cartes, joystick dans les quatre pays, approche aux rangs 2 à 4.");
innerWidth=390;innerHeight=844;document.hidden=false;
let queue=new Map(),seq=0,now=1,keys={};window.addEventListener=(k,f)=>keys[k]=f;
requestAnimationFrame=f=>{queue.set(++seq,f);return seq};cancelAnimationFrame=id=>queue.delete(id);
MutationObserver=class{observe(){}disconnect(){}};
document.createElement=()=>({dataset:{},getContext:()=>null,setAttribute:noop,style:{setProperty(k,v){this[k]=v}},firstElementChild:{style:{}},remove:noop});
function frames(n){for(let i=0;i<n;i++){now+=16;const tasks=[...queue.values()];queue.clear();tasks.forEach(f=>f(now))}}
// Une carte simulée, à partir de la vraie page de l'étape.
function rig(d,w=390,h=844,order=["feu","eau"],state={},el="eau",ice=null){
 SV.ord=order;SV.cr=state.cr??1;SV.pr=state.pr??1;SV.ex={feu:19,eau:19,terre:19,air:19};SV.ex[el]=d;
 if(ice)SV.adk={region:{pair:"air+eau",...ice}};
 const out=ice?fusionMap():atlas209(el,d,""),data=k=>out.match(new RegExp("data-"+k+"='(.*?)'"))?.[1];
 const tall=lands[data("land")].tall||1536;
 const hero={isConnected:true,style:{},after:s=>hero.visual=s},listeners={},root={querySelector:()=>null,append:noop};
 const port=data("coast")==="port",above=out.includes("past262"),paper={style:{}},past=above?{style:{}}:null;
 const road={parentNode:paper,getBoundingClientRect:()=>({top:100+(port?0:lands[el].top*w/512)-panel.scrollTop+(parseFloat(paper.style.transform?.split(",")[1])||0),left:0,width:w})};
 let count=0;
 const panel={isConnected:true,clientHeight:h,scrollTop:0,parentNode:root,dataset:{coast:data("coast"),later:data("later"),land:data("land"),goal:data("goal"),from:data("from")},getBoundingClientRect:()=>({top:0}),querySelector:q=>({".hero209":hero,".past262":past,".mist209":null})[q]===undefined?road:({".hero209":hero,".past262":past})[q],addEventListener:(k,fn)=>listeners[k]=fn,setPointerCapture:noop};
 const action=out.match(/<button id='goal209' data-a='(.*?)'/)[1];
 mountCoast(panel,{dataset:{a:action},click:()=>count++});
 const event=(type,y,x=55)=>listeners[type]({clientX:x,clientY:y,isPrimary:true,button:0,pointerId:1,target:{closest:()=>false}});
 const route=coastRoute(ice?data("land"):el,order.indexOf(el)>0,above),px=k=>panel.dataset[k].split(",").map((v,i)=>v*(i?tall/100:5.12));
 const at=()=>[parseFloat(hero.style.left)*5.12,parseFloat(hero.style.top.replace("calc(",""))*tall/100];
 return {panel,event,hero,road,route,action,at,hits:()=>count,s:()=>coastNear(route,...at()).s,goal:coastPlace(route,...px("goal")),end:coastPlace(route,...px("goal")).s}
}
const nearly=(a,b,gap=3)=>assert(Math.abs(a-b)<gap,a+" / "+b);
const swipe=(a,x,y,n)=>{a.event("pointerdown",300,200);a.event("pointermove",300+y,200+x);frames(n)};
for(const [w,h] of [[320,568],[390,844],[640,900],[440,360]]){
 coastMemory=null;
 for(let d=0;d<4;d++){
  const a=rig(d,w,h);swipe(a,0,-70,560);
  assert.equal(a.hits(),1);nearly(a.s(),a.end);assert.equal(queue.size,0)
 }
}
console.log("OK · 4 duels sur 4 formats, arrêt sans franchissement, une ouverture par étape.");
// Pousser vers le haut suffit pour chaque étape de la carte, virages compris.
for(const el of ["eau","feu","air","terre"])for(const order of [[el,el==="feu"?"eau":"feu"],[el==="feu"?"eau":"feu",el]]){
 let last=0,well=false;
 for(let d=0;d<19;d++){
  coastMemory=null;
  const a=rig(d,390,844,order,{},el);
  const there=()=>{const p=coastAt(a.goal.lane,a.end);return Math.hypot(a.at()[0]-p.x,a.at()[1]-p.y)};
  if(d&&d!==9&&!well)assert(Math.abs(a.s()-last)<4,order+" "+el+" "+d+" départ "+a.s()+" / "+last);
  swipe(a,0,-70,2600);
  assert.equal(a.hits(),a.action==="mel"||a.action==="npick"?0:1,order+" "+el+" "+d+" "+a.action);
  assert(there()<4,order+" "+el+" "+d+" arrivée");assert.equal(queue.size,0);last=d===8?0:a.end;well=!!a.goal.lane.visit
 }
}
for(const el of ["eau","feu","air","terre"])for(const cr of [0,1]){coastMemory=null;const a=rig(0,390,844,[el],{cr,pr:0},el);swipe(a,0,-70,1400);assert.equal(a.hits(),1);const p=coastAt(a.goal.lane,a.end);assert(Math.hypot(a.at()[0]-p.x,a.at()[1]-p.y)<4,el+" "+cr)}
// Clairgivre : le village, puis les neuf duels. Arriver ouvre la fiche, sans lancer le duel.
{
 let last=0;
 for(let k=0;k<11;k++){
  coastMemory=null;const a=rig(0,390,844,["air","eau"],{},"air+eau",{visited:k>0,step:Math.max(0,k-1),passStop:4});
  assert(Math.abs(a.s()-last)<4,"Clairgivre "+k+" départ "+a.s()+" / "+last);assert.equal(a.action,"regionIceInfo");
  swipe(a,0,-70,2600);assert.equal(a.hits(),1,"Clairgivre "+k);nearly(a.s(),a.end);assert.equal(queue.size,0);last=a.end
 }
 SV.adk=null
}
{
 let last=0;
 for(let k=0;k<4;k++){
  coastMemory=null;const a=rig(0,390,844,["air","eau"],{},"air+eau",{step:0,passStop:k});
  assert(Math.abs(a.s()-last)<4,"Col "+k+" départ "+a.s()+" / "+last);assert.equal(a.action,"regionPass");
  swipe(a,0,-70,2600);assert.equal(a.hits(),1,"Col "+k);nearly(a.s(),a.end);assert.equal(queue.size,0);last=a.end
 }
 SV.adk=null
}
console.log("OK · Col de Clairgivre en quatre étapes, puis le village et les neuf duels.");
console.log("OK · Les quatre pays, du village au dragon, première région ou non, chaque étape reprend où finit la précédente.");
// Le sentier monte toujours, pour que le voyageur ne se retourne jamais en avançant.
for(const route of [coastRoute("air+eau",false,false),coastRoute("col",false,false),...["eau","feu","air","terre"].flatMap(k=>[coastRoute(k,false,false),coastRoute(k,true,true)])])route.nodes.forEach((n,i)=>assert(!i||n.y<=route.nodes[i-1].y&&n.s>route.nodes[i-1].s,i));
{
 coastMemory=null;const a=rig(5,390,844,["eau"]),from=a.s();
 swipe(a,70,0,46);const east=a.s();assert(east>from+20,"vers la droite");a.event("pointerup",300,270);frames(60);
 swipe(a,-70,0,23);assert(a.s()<east,"vers la gauche, demi-tour");a.event("pointerup",300,130);frames(60);
 // Contre le sentier, le voyageur attend au lieu d'osciller dans le virage.
 swipe(a,70,0,1500);const held=a.s();frames(60);nearly(a.s(),held,1);assert(held<a.end-20);a.event("pointerup",300,270);frames(60);
 // Redescendre du chapitre 3 jusqu'à l'ancienne carte, puis au port.
 coastMemory=null;const b=rig(9,390,844,["eau","feu"]);b.event("pointerdown",300,200);b.event("pointermove",370,200);frames(200);
 assert(b.at()[1]>1536);b.event("pointerup",370,200)
}
{
 // Le puits ne se trouve que sur la visite du chapitre 2. Le quai mène au phare, sans rien ouvrir.
 coastMemory=null;const w=rig(4);assert(w.goal.lane.visit);
 swipe(w,0,-70,2600);assert.equal(w.hits(),1);assert(w.at()[0]<190);
 coastMemory=null;const a=rig(1,390,844,["eau"]),spur=a.route.spurs[1],box=()=>a.road.getBoundingClientRect(),z=390/512,end=spur.nodes.at(-1);
 assert(!a.goal.lane.visit);
 a.event("pointerdown",box().top+end.y*z,end.x*z);a.event("pointerup",box().top+end.y*z,end.x*z);frames(2600);
 assert(Math.hypot(a.at()[0]-end.x,a.at()[1]-end.y)<4,"phare "+a.at());assert.equal(a.hits(),0);assert.equal(queue.size,0);
 // La position au bout du quai est gardée, puis le doigt ramène au sentier.
 const b=rig(1,390,844,["eau"]);assert(Math.hypot(b.at()[0]-end.x,b.at()[1]-end.y)<4);
 swipe(b,-20,70,1400);b.event("pointerup",280,370);frames(60);assert(b.at()[0]>300,"retour "+b.at());
 swipe(b,0,-70,2600);assert.equal(b.hits(),1);
 for(const route of ["eau","feu","air","terre"].flatMap(k=>[coastRoute(k,true,true),coastRoute(k,false,false)]))for(const k of route.spurs){const p=coastAt(route,k.at);assert(Math.hypot(p.x-k.nodes[0].x,p.y-k.nodes[0].y)<6)}
}
{
 // Carrefour 21 : ouvert à la sortie de Port-Écume tant que Braiseval et Rochemine restent inconnus.
 const go=(ord,ex)=>{SV.ord=ord;SV.ex={feu:0,eau:0,terre:0,air:0,...ex};SV.adk={};H.me=ord.at(-1);return cross21Open()};
 assert(go(["eau"],{eau:9}));assert(!go(["eau"],{eau:8}));assert(!go(["air"],{air:9}));assert(!go(["eau","feu"],{eau:9,feu:9}));
 const r=coastRoute("carrefour21",false,false);assert.equal(r.spurs.length,2);
 for(const k of r.spurs)assert.equal(Math.round(k.at),Math.round(r.length));
 SV.ord=["eau"];SV.ex={eau:9};const map=cross21Map();
 for(const [,g] of map.matchAll(/data-(?:goal|way)='(.*?)'/g)){const [x,y]=g.split(",");assert(coastPlace(r,x*5.12,y*15.36).lane.visit,g)}
 SV.adk={}
}
console.log("OK · Puits du chapitre 2, quai jusqu’au phare sans action, retour au sentier.");
console.log("OK · Gauche, droite, attente dans les virages et retour vers l’ancienne carte.");
coastMemory=null;
const a=rig(3),initial=a.s();
a.event("pointerdown",400);a.event("pointermove",380);frames(50);a.event("pointerup",380);frames(30);
const half=a.s();assert(half>initial&&half<initial+45);
a.event("pointerdown",400);a.event("pointermove",455);frames(40);
assert(a.s()<half);a.event("pointercancel",455);const frozen=a.s();frames(50);assert.equal(a.s(),frozen);
keys.keydown({key:"ArrowUp",preventDefault:noop,target:{closest:()=>false}});frames(24);keys.keyup({key:"ArrowUp"});frames(40);assert(a.s()>frozen);
const dest=coastAt(a.route,a.s()+32),box=a.road.getBoundingClientRect(),ty=box.top+(dest.y-1296)*390/512,x=dest.x*390/512,want=a.s()+32;
a.event("pointerdown",ty,x);a.event("pointerup",ty,x);frames(160);nearly(a.s(),want);
a.panel.coastWalk();frames(12);keys.blur();assert.equal(queue.size,0);
a.panel.coastWalk();frames(680);assert.equal(a.hits(),1);
console.log("OK · Vitesse, retour, relâchement, annulation, clavier, toucher, interruption et marche automatique.");
`)
session(noop)(`
const state=coastPose();
let contacts=0, poses=new Set();
for(let i=0;i<240;i++){
 const y=-32/60;
 coastStep(state,-y,32,y,0,1/60,0);
 poses.add(state.p);
 for(let j=0;j<2;j++)if(state.feet[j]){
   const pin=state.feet[j][1];if(i>0&&prev[j]!=null){assert(Math.abs(pin-prev[j])<.00001);contacts++}
 }
 var prev=state.feet.map(f=>f?.[1])
}
assert(contacts>100);assert(poses.size>120);
assert.equal(state.front,false);coastStep(state,.4,20,.4,0,.02,0);assert.equal(state.front,true);
coastStep(state,0,0,0,0,.02,0);assert.equal(state.front,true);
const sheets=[];Image=class{set src(v){sheets.push(v)}};
document.createElement=()=>({dataset:{},style:{},setAttribute:noop,getContext:()=>({})});
for(const avatar of ["m","f"]){SV.avatar=avatar;assert.equal(typeof coastAnimator({style:{}}),"function")}
assert.equal(sheets.join(),"art/foulee.webp,art/foulee-fille.webp");
console.log("OK · Appuis continus vérifiés",contacts,"positions. Demi-tour, arrêt et les deux voyageurs.")
`)