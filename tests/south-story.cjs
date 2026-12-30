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

// Simuler les vrais boutons et lire l'état transmis à l'iframe de la ville.
const read3D=name=>fs.readFileSync(__dirname+'/../port3d/'+name+'.js','utf8')
const {free,surface}=new Function(read3D('world')+';return {free,surface}')()
const layout=new Function(read3D('pays')+';return seaMapLayout')()
const town=session(noop,new Map(),"port")
town(`
SV.ord=['eau'];SV.ex={eau:2};SV.st=7;SV.pr=1;SV.mate="Ana"
let opts
const bar={querySelector:()=>({})}
const frame={contentWindow:{enterPort(o){opts=o;o.ready({});return Promise.resolve()}}}
const root={isConnected:true,querySelector:s=>s==="iframe"?frame:s===".mission"?bar:s===".portContact"?null:{}}
const originalNode=document.getElementById
document.getElementById=id=>/^(centre|expedition)/.test(id)?root:originalNode(id)
window.setTimeout=(f,delay)=>{if(delay===0)f()}
function roundTrip(zone){
 H.out=zone;southMemo={zone};port3DMemo=null
 capitalMap();frame.onload()
 assert.equal(opts.zone,zone)
 if(zone==="mer")opts.waterAction("Rentrer à Port-Écume")
 else opts.change(false,false,true)
 bar.onclick()
 assert.equal(H.out,0);assert.equal(southMemo,null)
 capitalMap();frame.onload()
 return opts.state
}
window.ResizeObserver=class{observe(){}}
frame.getBoundingClientRect=()=>({top:0,height:400})
const query=root.querySelector
root.querySelector=s=>s===".tools209"||s===".avvaDock"?{getBoundingClientRect:()=>({bottom:60,top:320})}:query(s)
`)
for(const [zone,a,b] of [['est',119,24.1],['ouest',-126,27],['mer',-4.5,-53]]){
 const {x,y,yaw}=town('roundTrip("'+zone+'")')
 const dist=Math.hypot(x-a,y-b)
 assert(dist>5&&dist<7)
 if(zone==='mer'){assert.equal(surface(x,y),17);assert(y>=-48)}
 assert(Math.sin(yaw)*x+Math.cos(yaw)*y<0)
 for(let t=0;t<=3;t+=.1)assert(free(x+t*Math.sin(yaw),y+t*Math.cos(yaw)))
}
const space=town('seaMapSpace(root,frame).space')
for(const [w,h] of [[390,844],[844,390],[640,225],[1024,768]]){
 const {y,scale}=layout(w,h,{top:72/h,bottom:1-92/h})
 assert(scale>0&&y-50.75*scale>=72&&y+50.75*scale<=h-92)
}
assert.equal(space.top,72/400);assert.equal(space.bottom,308/400)
console.log("OK · Retours est, ouest et ponton, déplacements et marges de la carte marine")
