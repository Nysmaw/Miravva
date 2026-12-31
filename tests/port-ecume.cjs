// Exécuter avec node tests/port-ecume.cjs depuis le projet. Aucun réseau.
const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const html=fs.readFileSync(__dirname+"/../ancien.html","utf8");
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
 const hero={isConnected:true,style:{},after:s=>hero.visual=s},listeners={},root={querySelector:()=>null,append:noop,addEventListener:(k,f)=>root[k]=f};
 const port=data("coast")==="port",above=out.includes("past262"),paper={style:{}},past=above?{style:{}}:null;
 const road={parentNode:paper,getBoundingClientRect:()=>({top:100+(port?0:lands[el].top*w/512)-panel.scrollTop+(parseFloat(paper.style.transform?.split(",")[1])||0),left:0,width:w})};
 let count=0;
 const panel={isConnected:true,clientHeight:h,scrollTop:0,parentNode:root,dataset:{coast:data("coast"),later:data("later"),land:data("land"),goal:data("goal"),from:data("from")},getBoundingClientRect:()=>({top:0}),contains:()=>false,querySelector:q=>({".hero209":hero,".past262":past,".mist209":null})[q]===undefined?road:({".hero209":hero,".past262":past})[q],addEventListener:(k,fn)=>listeners[k]=fn,setPointerCapture:noop};
 const action=out.match(/<button id='goal209' data-a='(.*?)'/)[1];
 mountCoast(panel,{dataset:{a:action},click:()=>count++});
 const event=(type,y,x=55)=>listeners[type]({clientX:x,clientY:y,isPrimary:true,button:0,pointerId:1,target:{closest:()=>false}});
 const route=coastRoute(data("land"),order.indexOf(el)>0,above),px=k=>panel.dataset[k].split(",").map((v,i)=>v*(i?tall/100:5.12));
 const at=()=>[parseFloat(hero.style.left)*5.12,parseFloat(hero.style.top.replace("calc(",""))*tall/100];
 const tap=()=>touchPlace(root,action);
 return {tap,panel,event,hero,road,route,action,at,hits:()=>count,s:()=>coastNear(route,...at()).s,goal:coastPlace(route,...px("goal")),end:coastPlace(route,...px("goal")).s}
}
const nearly=(a,b,gap=3)=>assert(Math.abs(a-b)<gap,a+" / "+b);
const swipe=(a,x,y,n)=>{a.event("pointerdown",300,200);a.event("pointermove",300+y,200+x);frames(n)};
{
 // De loin, le bandeau du bas fait marcher. Il n'ouvre qu'à l'arrivée, une seule fois, et tout de suite une fois sur place.
 for(const a of [(coastMemory=null,rig(1)),(coastMemory=null,rig(6)),(coastMemory=null,rig(9,390,844,["eau","feu"]))]){
  const k=a.tap();assert(k.held);frames(10);assert.equal(k.opened,0);frames(1200);
  assert.equal(k.opened,1);assert.equal(a.hits(),0);assert.equal(queue.size,0);assert(!a.tap().held)
 }
 coastMemory=null;const b=rig(1),k=b.tap();frames(10);swipe(b,0,70,20);b.event("pointerup",300,270);frames(600);assert.equal(k.opened,0);
 coastMemory=null
}
console.log("OK · Rien ne s’ouvre de loin sur les sentiers.");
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
  // Au départ de l'Eau, le premier duel se joue sur le carrefour sud, vérifié plus bas.
  if(!d&&order[0]===el&&el==="eau"){well=true;continue}
  coastMemory=null;
  const a=rig(d,390,844,order,{},el);
  const there=()=>{const p=coastAt(a.goal.lane,a.end);return Math.hypot(a.at()[0]-p.x,a.at()[1]-p.y)};
  if(d&&d!==9&&!well)assert(Math.abs(a.s()-last)<4,order+" "+el+" "+d+" départ "+a.s()+" / "+last);
  swipe(a,0,-70,2600);
  assert.equal(a.hits(),a.action==="mel"||a.action==="npick"?0:1,order+" "+el+" "+d+" "+a.action);
  assert(there()<4,order+" "+el+" "+d+" arrivée");assert.equal(queue.size,0);last=d===8?0:a.end;well=!!a.goal.lane.visit
 }
}
for(const el of ["feu","air","terre"])for(const cr of [0,1]){coastMemory=null;const a=rig(0,390,844,[el],{cr,pr:0},el);swipe(a,0,-70,1400);assert.equal(a.hits(),1);const p=coastAt(a.goal.lane,a.end);assert(Math.hypot(a.at()[0]-p.x,a.at()[1]-p.y)<4,el+" "+cr)}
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
session(noop)(`
// Port-Écume en plein écran, au départ de l'Eau.
let queue=new Map(),seq=0,now=1,keys={};window.addEventListener=(k,f)=>keys[k]=f;
requestAnimationFrame=f=>{queue.set(++seq,f);return seq};cancelAnimationFrame=id=>queue.delete(id);
MutationObserver=class{observe(){}disconnect(){}};
const box=(l,t,w,h)=>({left:l,top:t,width:w,height:h,right:l+w,bottom:t+h});
const node=()=>({dataset:{},style:{setProperty:noop},hidden:false,getContext:()=>null,setAttribute:noop,append:noop,remove:noop,addEventListener(k,f){this[k]=f}});
document.createElement=node;document.hidden=false;
let beat=16;function frames(n){for(let i=0;i<n;i++){now+=beat;const tasks=[...queue.values()];queue.clear();tasks.forEach(f=>f(now))}}
const net=streetNet(lands.portN),inside=q=>streetSnap(net,q.x,q.y).gap<1e-6;
function city(cr,w=390,h=844,land="portN"){
 SV.ord=["eau"];SV.ex={feu:0,eau:0,terre:0,air:0};SV.cr=cr;if(land==="portN"&&!SV.st)SV.pr=0;
 const {wide=512,tall}=lands[land],net=streetNet(lands[land]);
 const out=atlas209("eau",0,""),data=k=>out.match(new RegExp("data-"+k+"='(.*?)'"))?.[1],side=Math.max(h*1.07,Math.min(w*3.5,1750))*wide/512,deep=side*tall/wide;
 assert.equal(data("land"),land);
 const listeners={},added=[],dock={getBoundingClientRect:()=>box(9,h-92,w-18,72)};
 const root={querySelector:q=>q===".avvaDock"?dock:null,append:k=>added.push(k),addEventListener:(k,f)=>root[k]=f};
 const shift=()=>(paper.style.transform.match(/-?[\\d.]+(?=px)/g)||[0,0]).map(Number);
 const paper={style:{transform:""},clientWidth:side,append:noop,getBoundingClientRect:()=>box(shift()[0],shift()[1],side,deep)};
 const hero={isConnected:true,style:{},insertAdjacentHTML:(_,t)=>assert.equal(t.split("#8a5427").length-1,land==="sudN"?0:["sortie","binome","retour"].includes(portId())?5:6),after:noop};
 let count=0;const pin={dataset:{a:"mvil"},click:()=>count++};
 const panel={isConnected:true,clientWidth:w,clientHeight:h,parentNode:root,dataset:{land:data("land"),goal:data("goal"),from:data("from")},getBoundingClientRect:()=>box(0,0,w,h),querySelector:q=>q===".paper209"?paper:hero,addEventListener:(k,f)=>listeners[k]=f,setPointerCapture:noop};
 mountCity(panel,pin);
 const at=()=>({x:parseFloat(hero.style.left)*wide/100,y:parseFloat(hero.style.top)*tall/100});
 const event=(type,x,y)=>listeners[type]({clientX:x,clientY:y,isPrimary:true,button:0,pointerId:1,target:{closest:()=>null}});
 const push=(x,y,n)=>{event("pointerdown",195,400);event("pointermove",195+x*50,400+y*50);frames(n*2);event("pointerup",195+x*50,400+y*50);frames(40)};
 const seen=()=>{const [x,y]=shift(),q=at(),u=side/wide;return q.x*u+x>=0&&q.x*u+x<=w&&q.y*u+y>90&&q.y*u+y<=h-92&&x<=.01&&y<=110&&x>=w-side-.01};
 return {tap:()=>touchPlace(root,"mvil"),at,event,push,panel,seen,within:()=>streetSnap(net,at().x,at().y).gap<1e-6,notes:()=>added.map(k=>k.textContent).filter(Boolean),hits:()=>count}
}
{
 const known=new Set([net.nodes[0]]),todo=[net.nodes[0]];
 while(todo.length)for(const [k] of todo.pop().links)if(!known.has(k)){known.add(k);todo.push(k)}
 assert.equal(known.size,net.nodes.length);
 // Aucun trajet automatique ne coupe hors des rues.
 for(const [x,y] of lands.portN.gates.map(k=>k.at).concat([[342,132],[155,281],[368,280],[482,148],[51,258],[457,257],[330,57],[226,334],[209,368],[200,343],[410,390],[20,418]])){
  let a={x:256,y:279};
  for(const b of streetWay(net,a,{x,y})){
   const n=Math.ceil(Math.hypot(b.x-a.x,b.y-a.y));
   for(let i=0;i<=n;i++)assert(streetSnap(net,a.x+(b.x-a.x)*i/(n||1),a.y+(b.y-a.y)*i/(n||1)).gap<3,x+" "+y);
   a=b
  }
  assert(Math.hypot(a.x-x,a.y-y)<4,x+" "+y+" arrivée "+a.x+" "+a.y)
 }
 // On fait le tour de la maison fleurie, jamais à travers.
 for(const [x,y] of [[214,352],[221,356],[222,364],[230,358],[237,358]])assert(!inside({x,y}),"maison fleurie "+x+" "+y);
}
// Chaque raccord entre deux rues reste praticable.
const clear=(a,b)=>{const n=Math.ceil(Math.hypot(b.x-a.x,b.y-a.y)*2)||1;let worst=0;for(let i=0;i<=n;i++)worst=Math.max(worst,streetSnap(net,a.x+(b.x-a.x)*i/n,a.y+(b.y-a.y)*i/n).gap);return worst};
{
 const bad=[];for(const n of net.nodes)for(const [k] of n.links)if(clear(n,k)>1.5)bad.push([n.x,n.y,k.x,k.y,clear(n,k).toFixed(1)].join(" "));
 assert.equal(bad.join(" | "),"");

}
console.log("OK · Rues de Port-Écume reliées, six portes, académie, hôtel de ville, marché, quais, phares et chantier.");
// Chaque porte s'atteint au doigt depuis la place, et reste fermée.
for(const [k,x,y,n] of [[1,0,-1,900],[0,-.8,-.6,900],[2,.8,-.6,900],[3,-.8,.6,900],[4,.7,.7,900],[5,0,1,700]]){
 cityMemory=null;const a=city(0);a.push(x,y,n);
 const [gx,gy]=lands.portN.gates[k].at,q=a.at();
 assert(Math.hypot(q.x-gx,q.y-gy)<9,"porte "+k+" "+q.x+" "+q.y);assert(a.notes().includes("La porte est fermée pour l’instant."));assert(a.seen());assert.equal(queue.size,0)
}
// Des gestes au hasard : le voyageur reste dans les rues et à l'écran, sur trois tailles.
let random=7;const dice=()=>(random=random*16807%2147483647)/2147483647;
for(const [w,h] of [[320,568],[390,844],[820,1180]]){
 cityMemory=null;const a=city(0,w,h);
 for(let i=0;i<120;i++){const t=dice()*Math.PI*2;a.push(Math.cos(t),Math.sin(t),30+dice()*60);assert(inside(a.at()));assert(a.seen(),w+" "+JSON.stringify(a.at()))}
}
console.log("OK · Portes atteintes au doigt, gestes au hasard sans sortir des rues ni de l’écran.");
{
 cityMemory=null;const a=city(0);a.panel.coastWalk();frames(1500);assert.equal(a.hits(),1);assert.equal(queue.size,0);
 assert(!a.tap().held);
 cityMemory=null;{const far=city(0);assert(far.tap().held);frames(10);assert.equal(far.hits(),0);frames(2200);assert.equal(far.hits(),0)}
 // Rester sur place ne rouvre pas la fiche. S'éloigner puis revenir la rouvre.
 a.push(1,0,3);assert.equal(a.hits(),1);a.push(-1,0,220);a.panel.coastWalk();frames(1100);assert.equal(a.hits(),2);
 SV.st=2.5;SV.q={vu_place:1,vu_maison:1,vu_ecole:1};
 const left=a.at(),b=city(1);assert(Math.hypot(b.at().x-left.x,b.at().y-left.y)<.01);
 b.panel.coastWalk();frames(20);keys.blur();assert.equal(queue.size,0);b.panel.coastWalk();frames(2200);assert.equal(b.hits(),1);
 SV.st=0;SV.q={};
 const c=city(0);assert(Math.hypot(c.at().x-256,c.at().y-279.5)<2)
}
// Un trajet automatique arrive toujours, de n'importe où, sur un écran à 60 ou à 120 images par seconde.
{
 const lost=[];let trips=0;
 for(const [ms,start] of [[16,0],[8,2]])for(let step=0;step<5;step++)for(let i=start+step;i<net.nodes.length;i+=211){
  beat=ms;const n=net.nodes[i];cityMemory={key:["portN",SV.ord.join("/"),SV.avatar,SV.ms||0].join("-"),step:0,x:n.x,y:n.y};
  SV.st=[0,.5,1,2.5,2.7][step];SV.q={vu_place:1,vu_marche:1,vu_ecole:1};
  const c=city(+(step>1)),from=c.at();if(Math.hypot(from.x-n.x,from.y-n.y)>1){lost.push("départ "+i);continue}
  c.panel.coastWalk();for(let k=0;k<48000/ms&&queue.size&&!c.hits();k+=20)frames(20);trips++;if(c.hits()!==1)lost.push(ms+" ms, étape "+step+", nœud "+i+" "+JSON.stringify(c.at()))
 }
 beat=16;cityMemory=null;assert(trips>20);
 assert.equal(lost.length,0,lost.slice(0,4).join(" ; "));
}
// Le carrefour sud : la porte ouverte, la carrière, les deux routes dans la brume et le retour en ville.
{
 const opened=[],go=portCross;portCross=out=>{opened.push(out);go(out)};
 SV.q={eau:1};SV.st=2.7;SV.pr=1;cityMemory=null;H.town=0;
 const a=city(1);a.panel.coastWalk();frames(2200);assert.equal(a.hits(),1);assert.equal(portId(),"binome");
 act("mvil",{});assert.deepEqual(opened,[]);
 assert($("ovb").innerHTML.includes("mateName"));
 $("mateName").focus=noop;$("mateName").value="  ";portNext();
 assert.equal(portId(),"binome");assert.deepEqual(opened,[]);
 $("mateName").value="  Ana  ";portNext();
 assert.equal(SV.mate,"Ana");assert.equal(localRead("mate"),"Ana");
 assert.deepEqual(opened,[1]);assert.equal(portId(),"carriere");
 const b=city(1,390,844,"sudN");b.panel.coastWalk();frames(2800);assert.equal(b.hits(),1);assert.equal(queue.size,0);
 b.push(0,1,300);
 for(const x of [-1,1]){
  cityMemory=null;const c=city(1,390,844,"sudN");c.push(0,1,300);c.push(x*.72,.69,1000);
  const [gx,gy]=lands.sudN.gates[x<0?1:2].at,q=c.at();
  assert(Math.hypot(q.x-gx,q.y-gy)<9,"brume "+x+" "+q.x+" "+q.y);assert(c.notes().includes("La brume est trop épaisse pour l’instant."));assert(c.seen())
 }
 // Le ponton du hameau et le tour du donjon s'atteignent, sans quitter les chemins.
 for(const [x,y] of [[60.5,67],[254,423.5],[14,498.5],[498.5,499]]){
  const south=streetNet(lands.sudN);let a={x:255.5,y:31};
  for(const b of streetWay(south,a,{x,y})){
   const n=Math.ceil(Math.hypot(b.x-a.x,b.y-a.y))||1;
   for(let i=0;i<=n;i++)assert(streetSnap(south,a.x+(b.x-a.x)*i/n,a.y+(b.y-a.y)*i/n).gap<3,"carrefour "+x+" "+y);
   a=b
  }
  assert(Math.hypot(a.x-x,a.y-y)<4,"arrivée "+a.x+" "+a.y)
 }
 cityMemory=null;const e=city(1,390,844,"sudN");e.push(0,-1,60);assert.deepEqual(opened,[1,0]);
 const f=city(1);assert(Math.hypot(f.at().x-256,f.at().y-414)<9);assert.equal(f.hits(),0);f.push(0,1,120);assert.equal(f.hits(),1);act("mvil",{});assert.deepEqual(opened,[1,0,1]);
 for(const [w,h] of [[320,568],[390,844],[820,1180],[1180,820]]){
  cityMemory=null;const g=city(1,w,h,"sudN");
  for(let i=0;i<120;i++){const t=dice()*Math.PI*2;g.push(Math.cos(t),Math.sin(t),30+dice()*60);if(H.town)break;assert(g.within());assert(g.seen(),w+" "+JSON.stringify(g.at()))}
  H.town=0
 }
 // Une fois le prospecteur rencontré, le premier duel attend à la carrière. Après la victoire, retour en ville, puis l'ancienne carte après la rencontre.
 const m=atlas209("eau",0,"");assert(m.includes("data-land='sudN'")&&m.includes("data-a='mnode' data-e='eau' data-i='0'"));
 SV.ex.eau=1;assert(atlas209("eau",1,"").includes("data-land='portN'"));SV.st=6;assert(atlas209("eau",1,"").includes("Retourne à la carrière"));SV.ex.eau=2;assert(atlas209("eau",2,"").includes("data-land='eau'"));SV.ex.eau=1;
 portCross=go;SV.st=SV.pr=0;SV.q={};SV.ex.eau=0;cityMemory=null
}
console.log("OK · Porte sud ouverte, carrefour jusqu’à la carrière, les deux routes fermées par la brume, retour en ville et premier duel.");
console.log("OK · Marché puis porte de la carrière, une ouverture par passage, reprise sur place et nouvelle partie.");
`)
session(noop)(`
// Les scènes de Port-Écume se suivent, et une ancienne partie reprend au bon endroit.
const won=[];rwShow=(c,done,sub,after)=>{won.push(c.name);done();after?.()};speak242=noop;
SV.ord=["eau"];SV.ex={feu:0,eau:0,terre:0,air:0};SV.st=SV.cr=SV.pr=0;SV.q={};
const order=["mur","livre","academie","visites","lettre","prospecteur","binome","carriere"];
order.forEach((id,i)=>{
 const land=cityLand("eau",0),{wide=512,tall}=lands[land],s=portScenes.find(k=>k.id===id);assert.equal(land,id==="carriere"?"sudN":"portN");
 assert.equal(portId(),id);assert.equal(portScenes[portStep()],s);
 assert(streetSnap(streetNet(lands[land]),s.at[0]*wide/100,s.at[1]*tall/100).gap<2,"étape "+id);
 const m=atlas209("eau",0,"");
 assert(!/arrival213|mist209|breeze209|enter209|soon209|won209|approachRoad|place209/.test(m),id);
 assert.equal(m.includes("data-land='"+land+"'"),true);
 if(id==="carriere"){assert(m.includes("data-a='mnode' data-e='eau' data-i='0'"));return}
 assert(m.includes(s.quest));assert.equal(m.includes("class='avvaGPS'"),i>1);
 if(id==="visites"){
  portChat("marche");
  assert($("ovb").innerHTML.includes("Rien de Braiseval")&&$("ovb").innerHTML.includes("Il se passe quelque chose, dehors."));
  portChat("marche");portChat("pecheur");assert.equal(portId(),"visites");
  portChat("chantier");assert.equal(portId(),"lettre");assert.equal(SV.q.voiles,1);
  portChat("capitaine");assert.equal(SV.q.ancre,1);assert.equal(portId(),"lettre");return
 }
 if(id!=="sortie")portScene();
 if(s.inside){assert($("ovb").innerHTML.includes("data-a='portOpen'"));portScene("inside");assert($("ovb").innerHTML.includes(s.inside.button)&&$("ovb").innerHTML.includes(id==="mur"?"data-a='portDuel'":s.inside.next?"data-a='portOpen' data-p='"+s.inside.next+"'":"data-a='portNext'"))}
 if(s.inside?.next){portScene(s.inside.next);assert($("ovb").innerHTML.includes("data-a='portNext'"))}
 if(id==="mur"){
  // Le prénom est obligatoire, puis le professeur s'en sert. Le Mur prend le coup, et ne s'apprend qu'à la fin.
  $("inm").focus=noop;$("inm").value=" ";act("portOpen",{});assert(!gameStore.getItem("elpn"));
  $("inm").value="Zoé <b>";SV.avatar="f";act("portOpen",{});assert.equal(gameStore.getItem("elpn"),"Zoé <b>");
  assert($("ovb").innerHTML.includes("Zoé &#60;b")&&$("ovb").innerHTML.includes("la dernière arrivée"));
  assert(!heroDeckAt("eau",1)["n:mrl"]&&lkOf("n:mrl")===2);
  const seen=SV.sn.size,keep=keepHand;keepHand=noop;startWall();keepHand=keep;
  assert.equal(G.prof,2);assert.deepEqual(G.p[0].hand.map(c=>c.cid),["l:eau","l:eau","n:mrl"]);assert.deepEqual(G.p[1].hand.map(c=>c.cid),["l:eau","n:pel"]);disc();assert.equal(SV.sn.size,seen);
  profEnd(true);assert($("ovb").innerHTML.includes("Apprendre le Mur")&&!SV.st);G=null;
  portNext();assert.equal(SV.st,.5);assert.equal(heroDeckAt("eau",1)["n:mrl"],2);assert.equal(lkOf("n:mrl"),0);assert.equal(dkN(heroDeckAt("eau",9)),40);assert(SV.sn.has("n:mrl"));
  assert.equal(portId(),"livre");assert($("ovb").innerHTML.includes("File ranger la bibliothèque"));return
 }
 if(id==="academie"){
  // Le duel d'entraînement : la Pluie ne s'apprend qu'après la victoire, et les cartes prêtées ne sont pas découvertes.
  assert($("ovb").innerHTML.includes("data-a='portDuel'"));const seen=SV.sn.size;keepHand=noop;startProf();
  assert(G.prof);assert.deepEqual(G.p[0].hand.map(c=>c.cid),["l:eau","l:eau","s:eau:plu"]);assert.equal(G.p[0].deck.length,0);assert.equal(G.p[1].hand.length,0);assert.deepEqual([...G.p[0].board,...G.p[1].board].map(c=>[c.name,c.h,c.mh]),[["Mur d’eau",3,5],["Petit élémentaire d’eau",3,3]]);disc();assert.equal(SV.sn.size,seen);
  profEnd(false);assert.equal(portId(),id);assert($("ovb").innerHTML.includes("Recommencer"));
  profEnd(true);assert($("ovb").innerHTML.includes("Apprendre la Pluie")&&SV.st===1);G=null
 }
 if(id==="binome"){
  assert($("ovb").innerHTML.includes("mateName"));
  $("mateName").value=" Un prénom beaucoup trop long ";
 }
 portNext()
});
assert(!crW("eau")&&SV.cr&&SV.pr&&SV.st===3&&SV.q.eau===1);assert.equal(won.join(),"Mur d’eau,Parchemin,Pluie,Cristal d’appel,Prospecteur");
// Le binôme nommé avant le premier duel accompagne déjà le héros au rapport.
SV.ex.eau=1;H.out=0;const deck=JSON.stringify(deckAt("eau",1)),size=dkN(advDeck("eau"));
assert.equal(portId(),"rapport");
assert(atlas209("eau",1,"").includes("data-land='portN'"));
const report=portScenes[portStep()];
assert(streetSnap(streetNet(lands.portN),report.at[0]*5.12,report.at[1]*5.12).gap<2);
portScene();portNext();
assert.equal(SV.mate,"Un prénom beauco");assert.equal(localRead("mate"),SV.mate);assert.equal(SV.st,6);
// L'enquête en binôme : la porte sud, les deux Sentinelles, puis la porte nord-est et le deuxième duel.
const see=(id,land)=>{assert.equal(portId(),id);const i=portStep();const m=atlas209("eau",1,"");assert(m.includes("data-land='"+land+"'")&&m.includes(portScenes[i].quest)&&m.includes("id='goal209' data-a='mvil'"),i);const {wide=512,tall}=lands[land],[x,y]=portScenes[i].at;assert(streetSnap(streetNet(lands[land]),x*wide/100,y*tall/100).gap<20)};
see("retour","portN");act("mvil",{});see("sentinelles","sudN");portCross(0);see("retour","portN");portCross(1);
portScene();assert($("ovb").innerHTML.includes("data-a='portOpen'"));portScene("inside");assert($("ovb").innerHTML.includes(SV.mate)&&$("ovb").innerHTML.includes("data-a='portNext'"));portNext();
assert.equal(SV.st,7);see("nordest","portN");assert(cityMemory.y>370);portScene();let duel=0;const home=homeR;homeR=()=>duel++;portNext();homeR=home;assert.equal(duel,1);assert.equal(H.mi,1);H.bub=0;
assert.equal(advDeck("eau")["s:eau:plu"],2);assert.equal(dkN(advDeck("eau")),size);assert.equal(JSON.stringify(deckAt("eau",1)),deck);
assert.equal(prizeC("eau",8),null);assert.equal(newC("eau",8),"s:eau:plu");for(let i=1;i<20;i++)assert.equal(heroDeckAt("eau",i)["s:eau:plu"],2);assert.equal(dkN(heroDeckAt("eau",9)),40);
SV.st=2;assert.equal(prizeC("eau",8),"s:eau:plu");assert(!heroDeckAt("eau",1)["s:eau:plu"]);SV.st=5;assert.equal(portId(),"retour");SV.st=3;SV.ex.eau=2;assert.equal(cityLand("eau",2),"");SV.ex.eau=0;
// Une partie sortie de la ville sans avoir vu le prospecteur revient chez lui, puis repasse la porte sud.
SV.pr=0;H.town=0;assert.equal(portId(),"prospecteur");assert.equal(cityLand("eau",0),"portN");portNext();assert.equal(portId(),"sortie");portCross(1);assert.equal(portId(),"carriere");
SV.st=0;assert.equal(portId(),"carriere");
 portCross(0);assert.equal(portId(),"sortie");assert.equal(cityLand("eau",0),"portN");
 portCross(1);assert.equal(portId(),"carriere");assert.equal(SV.st,0);assert(!rainEarly("eau"));
 SV.pr=0;assert.equal(portId(),"academie");
SV.q={};assert.equal(portId(),"academie");
// Au départ de l'Eau, les hameçons sont une surprise pour le pêcheur.
SV.q={eau:1};assert(questCards().includes("Une surprise pour le pêcheur"));SV.ord=["feu","eau"];assert(!questCards().includes("surprise"));SV.ord=["eau"];SV.q={};
H.town=1;cityMemory={step:0};wipeSV();assert.equal(H.town,0);assert.equal(cityMemory,null);assert.equal(portId(),"mur");assert.equal(SV.st,0);assert.equal(SV.mate,"");assert.equal(localRead("mate"),null);
console.log("OK · Académie, bibliothèque, Pluie, exploration libre, lettre du Conseil, prospecteur et porte sud dans l'ordre, rapport en binôme, enquête jusqu'à la porte nord-est et reprise d'une ancienne partie.");
`)
session(noop)(`
AC=null;SV.ord=["eau"];SV.q={};
const plain=()=>missionList().map(m=>m.title+" "+(m.done?"terminée":m.steps.filter(i=>i<=m.now).length)).join(" | ");
const journey=[[0,0,0,0,""],[2,1,0,0,""],[2.5,1,0,0,""],[2.7,1,0,0,"Mission de reconnaissance 1"],[2.7,1,1,0,"Mission de reconnaissance 2"],[3,1,1,0,"Mission de reconnaissance 4"],[3,1,1,1,"Mission de reconnaissance 5"],
 [4,1,1,1,"Le silence de la carrière 1 | Mission de reconnaissance terminée"],[6,1,1,1,"Le silence de la carrière 1 | Mission de reconnaissance terminée"],[7,1,1,1,"Le silence de la carrière 3 | Mission de reconnaissance terminée"],
 [7,1,1,2,"Le silence de la carrière terminée | Mission de reconnaissance terminée"],[0,1,1,9,""]];
for(const [st,cr,pr,ex,want] of journey){
 SV.st=st;SV.cr=cr;SV.pr=pr;H.town=0;SV.ex={eau:ex};SV.q=cr&&st>=1?{eau:1}:{};H.out=0;
 assert.equal(plain(),want,"étape "+st+", duel "+ex);
 assert.equal(questsTab().includes("missionCard"),!!want);
 if(want&&!want.startsWith("Le silence de la carrière terminée"))assert(questsTab().includes("class='now'"),"étape en cours visible, étape "+st);
}
SV.ord=["feu","eau"];SV.st=7;assert.equal(missionList().length,0);
`);
console.log("OK · Missions du Conseil : elles s'ouvrent, avancent et se terminent sans rien dévoiler.");

session(noop)(`
SV.ord=["eau"];SV.cr=SV.pr=1;SV.st=4;SV.q={eau:1};SV.ex={eau:1};H.out=0;
lands.portN.gates[5].go();assert($("ovb").innerHTML.includes("mateName"));assert(!H.out);
questScene("eau");assert($("ovb").innerHTML.includes(portView([90,34])));
SV.ex.eau=2;const trail=atlas209("eau",2,"");
assert(trail.includes("data-land='eau'")&&trail.includes("mist209")&&trail.includes("breeze209"));
SV.ord=["feu","eau"];SV.ex.eau=0;
assert(atlas209("eau",0,"").includes("approachRoad"));assert(townView("eau").includes("port46"));
console.log("OK · Accès au binôme, pêcheur, sentier après le deuxième duel et littoral préservés.");
`);

// Même périmètre que la page livrée. Les scénarios précédents couvrent aussi les routes en chantier.
session(noop,new Map(),html.match(/data-world="([^"]+)"/)[1])(`
assert(PORT_ONLY);
SV.ord=["eau"];SV.cr=SV.pr=SV.st=SV.ex.eau=0;SV.q={};
tutIntro(0);assert($("ovb").innerHTML.includes("ont façonné Avva")&&!$("ovb").innerHTML.includes("inm"));tutIntro(2);assert($("ovb").innerHTML.includes("portrait212"));
assert(mapTab().includes("Port-Écume en 3D"));
port3DOff=true; // Vérifier aussi les objectifs affichés sur la carte de secours.
assert(!cdOk());assert(mapTab().includes("Cours à l’Académie !"));SV.st=.5;assert(mapTab().includes("Retourne à l’Académie"));SV.st=0;
assert(mapTab().includes('id="goal209" hidden'));
assert(portScenes[1].find.note.includes("Le parchemin rejoint ta collection."));
assert(!portScenes.some(s=>s.id==="appel"||s.id==="mission"));
SV.st=2.5;SV.cr=1;assert(cdOk());assert(mapTab().includes("Explorer Port-Écume"));
portChat("maison");portChat("place");portChat("place");assert.equal(portId(),"visites");
portChat("marche");assert.equal(portId(),"lettre");assert(!SV.q.eau&&!SV.q.voiles&&!SV.q.ancre);
assert(mapTab().includes("Une lettre t’attend chez toi"));
portScene();act("portOpen",{});assert($("ovb").innerHTML.includes("Lettre du Conseil"));
portNext();assert.equal(SV.st,2.7);assert(mapTab().includes("Va chez le prospecteur"));
portChat("pecheur");assert.equal(SV.q.eau,1);
const gates=lands.portN.gates,south=gates[5],onlySouth=()=>assert.deepEqual(gates.filter(g=>g.open?.()),[south]);
assert(gates.every(g=>!g.open?.()));portCross(1);assert.equal(portId(),"prospecteur");
let accept;rwShow=(card,done,sub,after)=>{done();if(after)accept=after};
portNext();assert(!south.open());accept();onlySouth();assert(questCards().includes("réouverture"));
assert(mapTab().includes("Retrouve ton binôme"));assert(!missionsTab().includes("en construction"));
south.go();assert(!H.out);assert($("ovb").innerHTML.includes("mateName"));
$("mateName").value="Lou";portNext();assert.equal(SV.mate,"Lou");assert(mapTab().includes("data-land='sudN'"));assert.equal(portId(),"carriere");
assert(lands.sudN.gates.slice(1).every(g=>!g.open?.()));
lands.sudN.gates[0].go();assert(mapTab().includes("Sors par la porte sud"));onlySouth();
act("mvil",{});act("mnode",{dataset:{e:"eau",i:"0"}});assert(mapTab().includes("data-a='mgo'"));
H.helpAnswered=true;let fights=0;startMap=(e,i)=>{assert.equal(e,"eau");assert.equal(i,0);fights++};
act("mgo",{dataset:{i:"1"}});assert.equal(fights,0);act("mgo",{dataset:{i:"0"}});assert.equal(fights,1);
SV.ex.eau=1;H.out=0;assert(mapTab().includes("Fais ton rapport"));onlySouth();
portNext();assert.equal(portId(),"retour");south.go();assert.equal(SV.mate,"Lou");assert.equal(portId(),"sentinelles");assert(mapTab().includes("Va jusqu’à la carrière"));
portNext();assert.equal(portId(),"nordest");onlySouth();assert(mapTab().includes("Exploration libre"));
south.go();assert(mapTab().includes('data-land="sudN"'));portCross(0);
for(const first of ["eau","air","terre","feu"]){
 SV.ord=[first];SV.pr=first==="eau"?1:0;
 for(const d of (first==="eau"?[2,9,19]:[0,1,2,9,19])){
  SV.ex[first]=d;
  const previous=JSON.stringify(SV),out=mapTab();
  assert(out.includes('data-land="portN"')&&out.includes("Exploration libre"));
  assert(!/regionHub|data-a=.mel|data-a=.mvil|sudN|approachRoad|mnode/.test(out));
  if(first==="eau")onlySouth();else assert(gates.every(g=>!g.open?.()));
  assert(!/NaN|undefined|port-ecume-v47/.test(avvaOverview().svg));
  portCross(1);assert.equal(JSON.stringify(SV),previous);portCross(0)
 }
}
console.log("OK · Seule la porte sud ouvre après la remise du cristal, aller-retour, carrière et binôme.");
`);
