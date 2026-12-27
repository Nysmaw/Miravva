// Tests sans réseau de deux sessions et du moteur de combat.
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
 const run=x=>vm.runInContext(x,context,{timeout:60000});
 for(const s of scripts)run(s.split("welcome204();openRecovery();")[0]);
 run("showHome=homeR=r=noop=()=>{};");
 return run
}
async function main(){
 for(const map of ["0","1"])for(const combat of ["0","1"]){
  const store=new Map([["elAnimations",combat],["elMapAnimations",map]]);
  assert.equal(session(store)("MAPOFF"),map==="0");
  assert.equal(session(store)("motion204()"),combat==="1")
 }
 const prefs=new Map([["elAnimations","0"]]);
 assert.equal(session(prefs)("MAPOFF"),true);
 prefs.set("elAnimations","1");
 assert.equal(session(prefs)("MAPOFF"),true);
 console.log("OK · Animations indépendantes et conservation des préférences.");
 let profile=null,writes=0,broken=false;
 async function api(url,opts){
  if(!opts.method)return broken?{}:profile?[structuredClone(profile)]:[];
  const row=JSON.parse(opts.body);
  if(opts.method==="PATCH"){
   assert(url.includes("id=eq.u&ex->>_rev="));
   if(!profile||!url.endsWith(profile.ex._rev==null?"is.null":"eq."+profile.ex._rev))return []
  }else{assert.equal(opts.method,"POST");assert(!profile)}
  writes++;profile=row;return [{id:"u"}]
 }
 const tab=()=>{const run=session(new Map(),api);run('sb=api;AC={id:"u",exp:Infinity};SV.ord=["eau"];SV.cr=1;SV.st=2.5');return run};
 const a=tab(),b=tab();
 await a('pull()');await b('pull()');
 await assert.rejects(a('push(true)'));assert.equal(writes,2);
 await a('pull()');await a('SV.st=2.7;push(true)');
 await assert.rejects(b('push(true)'));assert.equal(profile.ex._st,2.7);
 await a('wipeSV();syncQueue');assert(profile.ex._rewind>0);assert.equal(profile.ex._st,0);
 await assert.rejects(b('push(true)'));await b('pull()');
 b('assert(!SV.cr&&!SV.st&&!SV.ord.length&&!SV.pr)');
 assert.equal(profile.ex._o.length,0);
 broken=true;const count=writes;await assert.rejects(a('pull()'));assert.equal(writes,count);
 console.log("OK · Concurrence, réinitialisation, lecture incomplète.");
 const run=session();
 run(`
 disc=()=>{};let wins=0;miniEnd=()=>wins++;
 const unit=(kw="",ab="",a=3,h=3)=>({kw,ab,a,h,mh:h,els:["eau"],name:"test"});
 function duel(x,y){G={p:[x,y].map(m=>({board:[m],hp:5,disc:[],deck:[],lands:[],hand:[]})),mini:true,discovery:"n:pel"}}
 const one=unit("ini"),two=unit();duel(one,two);attack(0,one,two);assert.equal(one.h,3);assert.equal(two.h,0);
 const dead=unit("vdv"),opp=unit();duel(dead,opp);attack(0,dead,opp);assert.equal(dead.h,0);
 const live=unit("vdv","",2,4),other=unit();duel(live,other);attack(0,live,other);assert.equal(live.h,3);
 const tank=unit(),toxic=unit("","tox",1,2);shield(tank);duel(toxic,tank);attack(0,toxic,tank);assert.equal(tank.h,3);assert(!tank.sh);
 const pierce=unit("pie","",8);duel(pierce,unit());attack(0,pierce,G.p[1].board[0]);assert(G.over);assert.equal(G.p[1].hp,0);check();assert.equal(wins,1);
 duel(unit(),unit());G.p[1].hp=1;draw(1);assert(G.over);assert.equal(wins,2);
 duel(unit(),unit());G.p[1].hp=2;attack(0,G.p[0].board[0],"hero");assert(G.over);assert.equal(wins,3);
 duel(unit(),unit());G.p[0].hp=1;eff(0,{id:"sve"});assert(G.over);assert.equal(G.p[0].hp,0);assert.equal(wins,4);
 const multi=unit("ini","",4),bs=[unit("","",2,2),unit("","",2,3)];duel(multi,bs[0]);G.p[1].board=bs;
 attackMulti(0,multi,bs,[2,2]);assert.equal(multi.h,1);assert.equal(bs[0].h,0);
 duel(unit(),unit());G.mini=false;G.tut=1;M.els=["eau"];checkpoint();G=null;restoreFight();assert(G);G=null;localWrite("rewind",100);restoreFight();assert(!G);
 `);
 console.log("OK · Fin à zéro PV, pioche, initiative d’attaque, bouclier, toxicité, lien de vie, piétinement, blocage multiple et reprise.");
}
main().catch(e=>{console.error(e);process.exitCode=1})
