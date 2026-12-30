// Moteur des duels de Miravva. Script classique chargé après les cartes et avant jeu.js.
// Les appels à l’interface et aux animations sont résolus quand la partie démarre.

// État du duel et préparation des mains
let uid=1,G,HB=null;
const newP=(els,cnt)=>({hp:20,lifeStart:20,els,lands:[],landDone:false,deck:mkDeck(els,cnt),hand:[],board:[],disc:[],hsz:7});
function dealHand(p){p.deck.push(...p.hand);p.hand=[];shuf(p.deck);for(let k=0;k<p.hsz;k++){const c=p.deck.pop();c.fx="drw";p.hand.push(c)}}
function mulligan(p){if(G&&p===G.p[1]&&!p.fm){p.fm=1;dealHand(p);return}p.hsz--;dealHand(p);if(G?.union&&p===G.p[0])unionHand(p)}
// Duels 8, 10 et 15 : l’adversaire qui doit montrer sa carte commence, sans piocher.
function keepHand(){G.mull=false;G.busy=false;G.lhp=null;if(G.discovery&&!G.intro&&[7,9,14].includes(G.map?.i)){G.foeFirst=true;return endTurn()}banner(tr("Ton tour"));G.msg=G.prof?tr("Pose ta première énergie d’Eau."):tr("À toi ! Pose d’abord une énergie, puis invoque avec l’énergie de son élément.");startTurn(0,true);r()}
function init(els,cnt,oe,ocnt,deferRender=false){forgetFight();PK=null;resetPairs();if(G){G.over=true;endBlock(null)}M.els=els;M.cnt=cnt||null;G={p:[newP(els,cnt),newP(oe||[...new Set(els.map(e=>OPP[e]))],ocnt)],turn:0,sel:[],att:null,over:false,msg:tr("Garde ta main de départ ou reprends-en une avec une carte de moins."),busy:true,mull:true};
 G.p.forEach(p=>dealHand(p));const e=G.p[1],nl=()=>e.hand.filter(c=>c.land).length;while(e.hsz>4&&(nl()<2||nl()>5))mulligan(e);
 document.documentElement.classList.add("duel256");$("home").style.display="none";$("ov").className="";$("ov").style.display="none";if(!deferRender)r();countPlay(false)}
function receiveCard(i,c,returned=false){
 const p=G.p[i];
 if(p.hand.length<8){
  if(!i&&!returned){(G.dq=G.dq||[]).push(c);(G.dh=G.dh||new Set()).add(c)}
  p.hand.push(c);return
 }
 p.disc.push(c);
 if(i){G.note=tr("L’adversaire a la main pleine : une carte part à sa défausse.");return}
 (G.lostCards=G.lostCards||[]).push(tr(c.name));
 (G.dq=G.dq||[]).push({...c,_burn:1})
}

// Énergies, coûts et paiements
// Paiement immédiat. La pulsation visuelle survit aux rendus successifs du plateau.
const energyFlashes=new WeakMap();
function spendEnergy(l){
 if(!l.t)energyFlashes.set(l,null);
 l.t=true;
}
const avail=(p,e)=>p.lands.filter(l=>l.el==e&&!l.t).length;
const canPay=(p,c)=>{const free=p.lands.filter(l=>!l.t);for(const e in c){if(e!="any"&&free.filter(l=>l.el==e).length<c[e])return false}return free.length>=Object.keys(c).reduce((s,e)=>s+c[e],0)};
function pay(p,c,previewFor=null,casting=null){for(const e in c){if(e=="any")continue;let n=c[e];for(const l of p.lands)if(n&&l.el==e&&!l.t){spendEnergy(l);n--}}
 let n=c.any||0;if(G&&(previewFor||p)===G.p[0]&&G.pp){for(const e in G.pp){let k=G.pp[e];for(const l of p.lands)if(k>0&&n>0&&l.el==e&&!l.t){spendEnergy(l);k--;n--}}if(!previewFor)G.pp=null}
 while(n>0){const free=p.lands.filter(l=>!l.t);if(!free.length)break;const need={},cnt={};p.hand.forEach(h=>{if(h===casting||h.land||h.mo)return;const co=costOf(h);for(const e in co)if(e!="any")need[e]=(need[e]||0)+co[e]});free.forEach(l=>{cnt[l.el]=(cnt[l.el]||0)+1});const sc=l=>(need[l.el]||0)-cnt[l.el];free.sort((a,b)=>sc(a)-sc(b));spendEnergy(free[0]);n--}}
const costOf=c=>c.cc||(c.neu?{any:c.cost}:c.cost>1?{[c.el]:1,any:c.cost-1}:{[c.el]:1});
function recycle(i,ix){if(!i&&G.intro)return false;const p=G.p[i],c=p.hand[ix];if(!c||!c.land||p.landDone)return false;p.hand.splice(ix,1);p.disc.push(c);p.landDone=true;draw(i);return true}
function playLand(i,ix){if(G.over)return false;if(i==0&&(!iOK("land")||!lessonCard(ix)))return false;const p=G.p[i],c=p.hand[ix];if(!c||!c.land||p.landDone)return false;p.hand.splice(ix,1);const nl={el:c.el,t:false};p.lands.push(nl);p.landDone=true;if(!i&&G.union?.t===1)unionFree();const pa=p.lands.find(l=>l!==nl&&!l.g&&l.el!=nl.el);if(!nl.g&&pa){p.gn=(p.gn||0)+1;nl.g=pa.g=p.gn;
 if([pa.el,nl.el].sort().join("+")==="air+eau"){
  pa.glacierArt=nl.glacierArt=glacierArts[Math.floor(Math.random()*glacierArts.length)]
 }
}return true}
function fusionPayment(p,c){
 if(!G?.map?.region||p!==G.p[1]||!c.mo)return null;
 const [a,b]=G.map.region.split("+"),n=pairForm(c.id)?2:c.cost;
 if(!avail(p,a)||!avail(p,b)||avail(p,a)+avail(p,b)<n)return null;
 let x=Math.min(avail(p,a),n-1);
 if(n>2&&2*x===n){if(avail(p,b)>x)x--;else return null}
 return {[a]:x,[b]:n-x}
}
const canPayC=(p,c)=>G?.map?.region&&G.p[1]===p&&c.mo&&G.eLrn===c.cid?!!fusionPayment(p,c):c.mo?p.lands.filter(l=>!l.t&&EL[l.el]).length>=c.cost:canPay(p,costOf(c));
function autoFormPayment(p,c){
 const mixed=fusionPayment(p,c);
 if(mixed)return mixed;
 const al=allocM(p,c.cost);
 if(Object.values(al).reduce((a,b)=>a+b,0)<c.cost){
  const pay={};
  for(const l of p.lands.filter(l=>!l.t&&EL[l.el]).slice(0,c.cost))pay[l.el]=(pay[l.el]||0)+1;
  return pay
 }
 return al
}
function allocM(p,n){const F={};p.lands.filter(l=>!l.t).forEach(l=>F[l.el]=(F[l.el]||0)+1);const es=Object.keys(F).sort((a,b)=>F[b]-F[a]),al={};for(const e of es){if(n<=0)break;const k=Math.min(n,F[e]);al[e]=k;n-=k;if(Object.keys(al).length>=2)break}return al}
function payAl(p,al){for(const e in al){let k=al[e];for(const l of p.lands)if(k>0&&l.el==e&&!l.t){spendEnergy(l);k--}}}
function pkFree(p,cost){const F={};p.lands.filter(l=>!l.t).forEach(l=>F[l.el]=(F[l.el]||0)+1);for(const e in cost)if(e!="any")F[e]=(F[e]||0)-cost[e];for(const e in F)if(F[e]<=0)delete F[e];return F}
function needPick(p,cost){if(cost.X)return false;const F=pkFree(p,cost),n=cost.any||0,els=Object.keys(F),tot=els.reduce((a,e)=>a+F[e],0);return n>0&&n<tot&&els.length>1}

// Pioche, début de tour et points de vie
function draw(i){if(G.over)return;const p=G.p[i];
 if(!i&&G.union?.t===1)unionTop(p,c=>!unionHidden(c));
 if(!p.deck.length){if(G.intro||G.nofat||G.over)return;p.hp-=1;if(p.hp<=0){check();return}if(i==0)G.note=tr("Ta pioche est vide : tu perds 1 PV.");return}receiveCard(i,p.deck.pop())}
function startTurn(i,nd){const p=G.p[i];if(!i&&G.union)unionTurn(p);if(i===1&&G.discovery)prepareDraw(p);if(i==0&&!nd&&G.tut==8&&G.eCast&&!G.boost){G.boost=1;["n:pes","n:pel","n:pel"].forEach(id=>{const k=p.deck.findIndex(c=>c.cid==id);if(k>=0)p.deck.push(p.deck.splice(k,1)[0])})}if(i==0&&!nd&&(G.tut==8||G.tut==9)&&!p.board.length&&!p.hand.some(c=>!c.land&&!c.sp)){const k=p.deck.map(c=>!c.land&&!c.sp&&c.cid!=G.lsp).lastIndexOf(true);if(k>=0)p.deck.push(p.deck.splice(k,1)[0])}if(i==0&&G.intro!==4&&G.tut==9&&G.lsp&&!G.svh&&!nd&&G.p[1].board.some(c=>(c.src||[]).some(z=>z.cid=="n:ele"))){G.svq=G.lsp;const k=p.deck.findIndex(c=>c.cid==G.svq);if(k>=0){p.deck.push(p.deck.splice(k,1)[0]);G.svh=1}else if(p.hand.some(c=>c.cid==G.svq))G.svh=1}p.unb=false;if(i==0&&(G.mini||G.intro||G.rocaille||G.libre))G.mt=(G.mt||0)+1;if(i==0){G.phase=0;G.atkd=false;G.aa=0}p.lands.forEach(l=>{if(l.t)renewed.set(l,Date.now());l.t=false;energyFlashes.delete(l)});p.landDone=false;if(!nd&&!(G.nd1&&i==0&&G.mt==1))draw(i);p.board.forEach(c=>{freshCharge237.delete(c);c.can=!c.fz&&!c.def;if(c.resting&&c.can)awakened.set(c,Date.now());c.resting=false;c.fz=false;c.tp=false});G.p[1-i].board.forEach(c=>c.bk=false);check()}
function heroMaxHP(p){
 // Même référence pour les soins et la jauge, y compris les anciennes parties.
 const i=p===G.p[1]?1:0;
 const base=p.lifeStart??(!i?20:G.mini?2:G.intro===3?3:G.map?enemyHP207(G.map.e,G.map.i):20);
 return Math.max(1,base,p.hp,p.lifePeak||0)
}
function healHero(p,n){if(G.over||p.hp<=0)return;p.hp=Math.min(heroMaxHP(p),p.hp+n)}
// Gain de PV qui peut dépasser le maximum : le maximum suit alors les PV.
function boostHero(p,n){if(G.over||p.hp<=0)return;p.hp+=n;p.lifePeak=heroMaxHP(p)}

// Formes élémentaires et capacités
function typeOf(al){const es=Object.keys(al||{}).filter(e=>al[e]>0);if(es.length==1)return es[0];if(es.length!=2)return null;const k=key(es[0],es[1]),mj=al[es[0]]>al[es[1]]?es[0]:al[es[1]]>al[es[0]]?es[1]:null;if(!mj&&al[es[0]]!==1)return null;return Object.keys(TYP).find(t=>TYP[t].k==k)||null}
function moName(id,t){const T=TYP[t];if(id=="mrl")return({feu:"Mur de feu",eau:"Mur d’eau",terre:"Mur de pierre",air:"Mur de vent"})[t]||"Mur "+T.d;if(id=="drg")return CREA[t]?CREA[t][2][0]:"Dragon "+T.d;if(id=="pes")return({feu:"Petit esprit du feu",eau:"Petit esprit de l’eau",terre:"Petit esprit de la terre",air:"Petit esprit de l’air"})[t]||"Petit esprit "+T.d;if(id=="esp")return ESPN[t]||"Esprit "+T.d;if(id=="pel")return"Petit élémentaire "+T.d;if(id=="ele")return"Élémentaire "+T.d;if(id=="col")return T.cl||"Colosse "+T.d;return T.tp||"Tempête "+T.d}
function pairForm(id){return id==="pes"||id==="pel"||id==="mrl"}
function formCost(c,t){return TYP[t].k&&pairForm(c.id)?2:c.cost}
// Une forme pure demande 1 énergie de son élément, le reste au choix :
// un même paiement mixte peut donc donner une forme pure ou une fusion.
// Les Petits esprits et Petits élémentaires gardent leur coût à part.
const formSelection=new WeakMap(),openForm=id=>id!=="pes"&&id!=="pel";
function formOptions(al,n){
 const colors=Object.keys(al).filter(e=>EL[e]&&al[e]>0);
 if(Object.values(al).reduce((a,b)=>a+b,0)!==n)return [];
 const hybrid=typeOf(al);
 return hybrid&&TYP[hybrid]?.k?[hybrid,...colors]:colors
}
function affordableForm(p,c,al){
 let t=typeOf(al);
 if(openForm(c.id)){
  const options=formOptions(al,c.cost);
  t=formSelection.get(al)||options[0];
  if(!options.includes(t))return null
 }
 if(!t||!TYP[t]||Object.values(al).reduce((a,b)=>a+b,0)!==formCost(c,t))return null;
 return Object.entries(al).every(([e,n])=>Number.isInteger(n)&&n>=0&&n<=avail(p,e))?t:null
}
function formChoices(p,c){
 const options=[];
 for(const [t,T] of Object.entries(TYP)){
  const [a,b]=T.els,al=b?{[a]:1,[b]:1}:{[a]:c.cost};
  if(openForm(c.id)){
   // Un Mur pur se paie avec 2 énergies identiques, sinon avec 1 autre énergie.
   const other=LANDS.find(e=>e!==a&&avail(p,e));
   if(!b&&avail(p,a)<c.cost&&other){al[a]=1;al[other]=c.cost-1}
   formSelection.set(al,t)
  }
  if(affordableForm(p,c,al)===t)options.push({t,al})
 }
 return options
}
const pesSt=t=>TYP[t]?.k?[2,2]:PST[t]||MST.pes,pelSt=t=>PLT[t]||MST.pel,kwOf=t=>{const T=TYP[t];return T?(T.k?FKW[T.k]||null:KW[t]):null},fpOf=t=>{const T=TYP[t];return T&&T.k?FP[T.k]:null},shield=c=>{let h=c.h;c.sh=true;Object.defineProperty(c,"h",{get:()=>h,set:v=>{if(v<h&&c.sh){c.sh=false;return}h=v},enumerable:true,configurable:true});return c},kwAdj=(k,a,h)=>[a,h],kwSet=(m,t)=>{m.kw=kwOf(t);const q=kwAdj(m.kw,m.a,m.h);m.a=q[0];m.h=m.mh=m.lh=q[1];if(m.ab=="bcl")shield(m);return m};
const drgAb=t=>({ab:fpOf(t),dg:kwOf(t)=="vol"?undefined:"vol",kw:kwOf(t)});
function morphC(c,t,al){if(c.id=="mrl"){const T=TYP[t],m=mkC(moName("mrl",t),T.els,1,5,"def",[c],{...al});m.def=true;m.kw="por";m.ico="🧱";m.ty=t;m.rar=1;return m}if(c.id=="drg"){const T=TYP[t],nm=moName("drg",t),x=drgAb(t),m=mkC(nm,T.els,7,7,x.ab,[c],{...al});m.dg=x.dg;m.ico=CE[nm]||"🐉";m.ty=t;m.rar=4;return kwSet(m,t)}if(c.id=="pes"){const T=TYP[t],st=pesSt(t),m=mkC(moName("pes",t),T.els,st[0],st[1],"dra",[c],{...al});m.ico=PESI[t]||T.em;m.ty=t;m.rar=0;return m}if(c.id=="esp"){const T=TYP[t],nm=moName("esp",t),m=mkC(nm,T.els,3,3,"dra",[c],{...al});m.ico=CE[nm]||T.em;m.ty=t;m.rar=1;return m}const T=TYP[t],pl=c.id=="pel",st=pl?pelSt(t):MST[c.id],m=mkC(moName(c.id,t),T.els,st[0],st[1],fpOf(t),[c],{...al});m.ico=T.em;m.ty=t;m.rar=pl?0:c.id=="ele"?1:2;return pl&&!T.k?m:kwSet(m,t)}

// Invocation, jeu des cartes et fusions
function key(a,b){return[a,b].sort().join("+")}
const freshCharge237=new WeakSet();
function arrivalCharge255(c){
 if([c.kw,c.ab,c.dg].some(k=>k==="cha"||k==="dga")){
  freshCharge237.add(c);
  if(c.dg==="dga"||!c.def)c.can=true
 }
}
function summon(i,c,charged=false){
 if([c.kw,c.ab,c.dg].some(k=>k==="cha"||k==="dga"))freshCharge237.add(c);
 if(!i&&G.intro===207&&c.src?.some(x=>x.cid==="n:pel")){
  G.intro=0;G.tut=G.map.e===SV.ord[2]?3:0;G.allow=null;G.tcur=null;G.note="À toi de jouer librement !"
 }
 if(i===1&&G.discovery&&c.src?.some(x=>x.cid===G.discovery))delete G.discovery;const p=G.p[i],o=G.p[1-i];p.board.push(c);if(!charged)energyTransfer(i,c);
 const dg=c.dg||c.ab;
 if(dg=="dgf"){o.board.forEach(x=>x.h-=2);cleanup()}
 if(dg=="dge"){healHero(p,5);p.board.forEach(x=>x.h=x.mh)}
 if(dg=="dgt")p.board.forEach(x=>{if(x!==c){x.h+=2;x.mh+=2}})
 if(dg=="dga"){c.can=true;const t=o.board.slice().sort((a,b)=>(b.a+b.h)-(a.a+a.h))[0];if(t){o.board=o.board.filter(x=>x!==t);(t.src||[]).forEach(z=>{receiveCard(1-i,z,true)})}}if((c.ab=="cha"||c.kw=="cha")&&!c.def)c.can=true;c.resting=!c.can&&!c.def;if(c.ab=="elc"){const ek=o.board.map(x=>(i?"b":"e")+x.id);if(ek.length==1||(i==1&&ek.length))zap(i,ek[i==1?resBest(i,ek):0]);else if(ek.length>1){G.stg={ab:"elc",id:c.id,ks:ek};G.note=null}}if(c.ab=="vap"||c.ab=="dra")draw(i);if(c.ab=="veg")healHero(p,2);
 if(c.ab=="etn"){o.hp-=1;G.note=tr(i?"Étincelle : 1 dégât à ton héros.":"Étincelle : 1 dégât au héros adverse.");check()}
 if(c.ab=="raf"||c.ab=="ave"){const t=o.board.slice().sort((a,b)=>c.ab=="ave"?b.a-a.a||b.h-a.h:(b.a+b.h)-(a.a+a.h))[0];if(t){if(c.ab=="raf"){t.nob=1;G.note=tr(i?"Rafale : {0} ne pourra pas bloquer pendant ce tour adverse.":"Rafale : {0} ne pourra pas bloquer ce tour.",tr(t.name))}else{const d=Math.min(2,t.a);t.a-=d;t.bln=(t.bln||0)+d;G.note=tr("Aveuglement : {0} perd {1} attaque jusqu’à la fin de son prochain tour.",tr(t.name),d)}}}
 if(c.ab=="res"){const ek=o.board.map(x=>(i?"b":"e")+x.id);if(!ek.length)resHeal(i,c);else if(i==1||ek.length==1){resDmg(i,ek[i==1?resBest(i,ek):0]);const n1=G.note;resHeal(i,c);G.note=[n1,G.note].filter(Boolean).join(" ")}else{G.stg={ab:"resd",id:c.id,ks:ek,c};G.note=null}}
 if(c.ab=="rac"){const ks=efxT(i,c);if(ks.length==1||(i==1&&ks.length))efxDo(i,c.ab,ks[i==1?efxBest(i,c.ab,ks):0]);else if(ks.length>1){G.stg={ab:c.ab,id:c.id,ks};G.note=null}}}
function resHeal(i,c){G.note=null;const ks=efxT(i,c);if(ks.length==1||(i==1&&ks.length))efxDo(i,"res",ks[i==1?efxBest(i,"res",ks):0]);else if(ks.length>1){G.stg={ab:"res",id:c.id,ks}}}
function zap(i,k){const o=G.p[1-i],x=o.board.find(z=>z.id==+k.slice(1));if(!x)return;x.h-=1;G.note=tr("Éclair : {0} subit 1 dégât.",tr(x.name));cleanup();check()}
function resDmg(i,k){const o=G.p[1-i],x=o.board.find(z=>z.id==+k.slice(1));if(!x)return;x.h-=1;G.note=tr("Ressac : {0} subit 1 dégât.",tr(x.name));cleanup();check()}
function resBest(i,ks){const o=G.p[1-i],sc=k=>{const x=o.board.find(z=>z.id==+k.slice(1));return !x?-1:x.h<=1?100+x.a:x.a};let b=0;ks.forEach((k,j)=>{if(sc(k)>sc(ks[b]))b=j});return b}
function efxT(i,c){const p=G.p[i],pk=i?"e":"b";if(c.ab=="res"){const ks=p.board.filter(x=>x!==c&&x.h<x.mh).map(x=>pk+x.id);if(p.hp<heroMaxHP(p))ks.push(i?"eh":"ph");return ks}return p.board.filter(x=>x!==c).map(x=>pk+x.id)}
function efxBest(i,ab,ks){const p=G.p[i],sc=k=>{if(k=="eh"||k=="ph")return heroMaxHP(p)-p.hp;const x=p.board.find(z=>z.id==+k.slice(1));return x?(ab=="res"?x.mh-x.h:x.a+x.h):-1};let b=0;ks.forEach((k,j)=>{if(sc(k)>sc(ks[b]))b=j});return b}
function efxDo(i,ab,k){const p=G.p[i];if(k=="eh"||k=="ph"){healHero(p,1);G.note=tr("Ressac : ton héros regagne 1 PV.");if(i)G.note=tr("Ressac : le héros adverse regagne 1 PV.");return}const x=p.board.find(z=>z.id==+k.slice(1));if(!x)return;if(ab=="eini"){x.tini=1;G.note=tr("⚡ {0} gagne Initiative ce tour.",tr(x.name));return}if(ab=="res"){x.h=Math.min(x.mh,x.h+1);G.note=tr("Ressac : {0} récupère 1 PV.",tr(x.name))}else{x.h+=1;x.mh+=1;G.note=tr("Racines : {0} gagne +1 PV.",tr(x.name))}}
function mkC(name,els,a,h,ab,src,pc){return{id:uid++,name,els,a,h,mh:h,can:false,fz:false,ab,src,fx:"fxin",lh:h,pc}}
function play(i,ix){if(G.over)return false;if(i==0&&!lessonCard(ix))return false;const p=G.p[i],c=p.hand[ix];if(!c||c.land||c.sp||!canPayC(p,c)||p.board.length>=5)return false;if(c.mo){const al=(i==0&&G.pp)?G.pp:autoFormPayment(p,c);G.pp=null;const t=affordableForm(p,c,al);if(!t)return false;p.hand.splice(ix,1);payAl(p,al);summon(i,morphC(c,t,al));return true}p.hand.splice(ix,1);pay(p,costOf(c));summon(i,(m=>{if(c.dg)m.dg=c.dg;return m})(mkC(c.name,c.els||[c.el],c.a,c.h,c.ab||null,[c],costOf(c))));return true}
function fprev(x,y){if(!x||!y||x.land||y.land||x.sp||y.sp||x.hyb||y.hyb||x.el==y.el)return null;const k=key(x.el,y.el),b=CB[k],cc={[x.el]:1,[y.el]:1};if(x.cost+y.cost>3)cc.any=x.cost+y.cost-3;return{name:FUSN[k],cc,a:x.a+y.a-1,h:x.h+y.h-1,ab:b[4],els:[x.el,y.el]}}
function fuse(i,a,b){if(G.over)return false;const p=G.p[i],src=[p.hand[a],p.hand[b]],f=fprev(p.hand[a],p.hand[b]);if(!f||!canPay(p,f.cc)||p.board.length>=5)return false;p.hand.splice(Math.max(a,b),1);p.hand.splice(Math.min(a,b),1);pay(p,f.cc);summon(i,mkC(f.name,f.els,f.a,f.h,f.ab,src,f.cc));return true}

// Actions disponibles, cibles et sorts
function noUse(p,c){const o=G.p[p===G.p[0]?1:0],hurt=p.board.some(x=>x.h<x.mh);
 switch(c.id){case"ren":return !hurt&&p.hp>=heroMaxHP(p)?"Rien à soigner : ni toi ni tes créatures n’êtes blessés.":"";case"plu":return (G.prof&&p===G.p[0])||hurt||(G.p[0]===p?G.p[1]:G.p[0]).board.length?"":"Aucune cible : pas de créature adverse ni d’allié blessé.";
 case"car":case"fou":case"mur":case"tem":return p.board.length?"":"Tu n’as aucune créature en jeu.";
 case"nue":case"cou":case"cyc":case"tmp":case"gel":case"bou":case"eru":return o.board.length?"":"L’adversaire n’a aucune créature en jeu.";}return""}
function canDo(){const me=G.p[0];if(!G.atkd&&me.board.some(c=>c.can&&c.h>0))return true;return canPlay()}
function okC(me,c){if(G.turn||G.mull||G.over)return false;if(c.land)return!me.landDone;if(!canPayC(me,c))return false;if(c.sp)return!noUse(me,c)&&!(c.tg=="ec"&&!G.p[1].board.length)&&!(c.tg=="mc"&&!me.board.length);return me.board.length<5}
function canPlay(){const me=G.p[0];if(!me.landDone&&me.hand.some(c=>c.land))return true;
 for(let i=0;i<me.hand.length;i++){const c=me.hand[i];if(c.land)continue;if(c.sp){if(canPayC(me,c)&&!noUse(me,c)&&!(c.tg=="ec"&&!G.p[1].board.length)&&!(c.tg=="mc"&&!me.board.length))return true}else if(canPayC(me,c)&&me.board.length<5)return true;}return false}
const tgs=()=>{if(G.stg)return G.stg.ab=="resd"||G.stg.ab=="elc"?"ec":G.stg.ab=="res"?"mch":"mc";const c=G.cast&&G.p[0].hand[G.cast.idx];return c?c.tg:""};
function eff(i,c,t,receipt){if(G.over)return;const me=G.p[i],o=G.p[1-i],hero=x=>x=="foe"?o:me;
 switch(c.id){
 case"bdf":if(typeof t=="string")hero(t).hp-=3;else t.h-=3;break;
 case"fou":t.a+=2;t.tb=(t.tb||0)+2;break;
 case"nue":o.board.forEach(x=>x.h-=2);break;
 case"plu":o.board.forEach(x=>x.h-=1);me.board.forEach(x=>x.h=Math.min(x.mh,x.h+1));break;
 case"sou":me.board.forEach(x=>{x.h+=2;x.mh+=2});boostHero(me,2);break;
 case"mar":if(typeof t=="string")hero(t).hp-=3;else t.h-=3;break;
 case"tsu":o.board.forEach(x=>x.h-=4);me.board.forEach(x=>x.h=x.mh);healHero(me,4);break;
 case"inc":o.board.forEach(x=>x.h-=6);o.hp-=4;break;
 case"sei":{const X=receipt?.quakeX??(1+me.lands.filter(l=>!l.t).length);if(receipt?.quakeX==null)me.lands.forEach(spendEnergy);o.board.forEach(x=>x.h-=X);o.hp-=X;G.lx=X;break}
 case"cyc":{const bs=o.board;o.board=[];bs.forEach(t=>(t.src||[]).forEach(s=>{receiveCard(1-i,s,true)}));break}
 case"tmp":{o.board.forEach(x=>x.h-=4);break}
 case"car":t.h+=4;t.mh+=4;break;
 case"mur":me.board.forEach(x=>{x.h+=2;x.mh+=2});break;
 case"ebo":if(t==="foe")o.hp-=5;else t.h-=5;break;
 case"cou":o.board.forEach(x=>x.h-=1);break;
 case"svf":case"sve":case"svt":case"sva":draw(i);boostHero(me,2);break;
 case"bou":o.board=o.board.filter(x=>x!==t);(t.src||[]).forEach(s=>{receiveCard(1-i,s,true)});break;
 case"ven":if(typeof t=="string")hero(t).hp-=3;else t.h-=3;break;
 case"gel":o.board.forEach(x=>x.fz=true);break;
 case"bro":me.board.forEach(x=>x.h-=2);o.board.forEach(x=>x.h-=2);draw(i);break;
 case"eru":t.h-=5;o.hp-=2;break;
 case"ecl":{if(typeof t=="string")hero(t).hp-=3;else t.h-=3;const ks=me.board.filter(x=>x.h>0).map(x=>(i?"e":"b")+x.id);if(i==1){const b=me.board.filter(x=>x.h>0&&x.can).sort((a,b)=>b.a-a.a)[0];if(b)b.tini=1}else if(ks.length==1)efxDo(0,"eini",ks[0]);else if(ks.length>1){G.stg={ab:"eini",ks};G.note=null}break}
 case"ren":me.board.forEach(x=>x.h=Math.min(x.mh,x.h+4));healHero(me,4);break;
 case"tem":me.board.forEach(x=>{x.h+=3;x.mh+=3});break;
 case"cri":{
  let ix=-1;
  if(i===0&&G.learn&&!G.gotN&&seenN(G)){
   G.gotN=1;
   // Au premier parcours, la leçon introduit une carte encore absente du deck.
   if(SV.ord.indexOf(G.map?.e)<=0){receiveCard(i,cardById(G.learn));break}
   // Ensuite, le Cristal ne peut rapporter qu'une carte de la pioche.
   ix=me.deck.findIndex(x=>x.cid===G.learn&&!x.land&&!x.sp&&x.cost<=2)
  }
  if(ix<0)ix=me.deck.findIndex(x=>!x.land&&!x.sp&&x.cost<=2);
  if(ix>=0)receiveCard(i,me.deck.splice(ix,1)[0]);
  break
 }
 case"sag":draw(i);draw(i);break;
 case"pro":{const u=!i&&G.union,ix=me.deck.findIndex(x=>x.land&&(!u||x.el===u.b));if(u)u.got=true;if(ix>=0){const cd=me.deck.splice(ix,1)[0];if(!i&&me.hand.length<8)firstEnergy215(me,cd);receiveCard(i,cd)}break}}}
function doCast(i,idx,t){
 if(i===0)HAP(1);cue("card");
 if(i===1&&G.discovery&&G.p[1].hand[idx]?.cid===G.discovery)delete G.discovery;
 if(i===0&&G.intro===4){
  if(!lessonCard(idx)||G.p[0].hand[idx].cid!==G.lsp||!t||(fourthLocked()&&t!==fourthTarget()))return;
  G.intro=0;G.tut=0;G.allow=null;G.tcur=null;
  tip("À présent, c’est toi qui décides ! Tu peux jouer tes cartes dans l’ordre que tu souhaites et recycler tes énergies.",null,true)
 }
 if(i==0&&G.intro&&(!lessonCard(idx)||!G.p[0].hand[idx].sp))return;const p=G.p[i],c=p.hand[idx],q=paid230.get(c);if(q){paid230.delete(c);if(c.mo)c.ty=q.ty;c.name=spellName230(c,q);p.hand.splice(idx,1);p.disc.push(c);eff(i,c,t,q);cleanup();return}if(c.mo){const al=(i==0&&G.pp)?G.pp:autoFormPayment(p,c);G.pp=null;c.ty=formSelection.get(al)||typeOf(al)||Object.keys(al)[0];c.name=moName(c.id,c.ty);p.hand.splice(idx,1);p.disc.push(c);payAl(p,al);eff(i,c,t);cleanup();return}p.hand.splice(idx,1);p.disc.push(c);const fr=p.lands.map(l=>l.t);pay(p,costOf(c));if(c.id=="sag"){const es=[...new Set(p.lands.filter((l,j)=>l.t&&!fr[j]).map(l=>l.el))].sort();c.name=PNM[es.join("+")]||"Parchemin"}eff(i,c,t);cleanup()}

// Dégâts, initiative et capacités au contact
const dmg=(a,t)=>a.a+(a.els.some(e=>t.els&&t.els.some(x=>ADV[e]==x))?1:0);
function risky(c){if(G.p[0].unb)return null;return G.p[1].board.filter(b=>canBlkA(b,c)).find(b=>dmg(b,c)>=c.h)}
function firstStrike(c){return c.kw==="ini"||!!c.tini}
function lifeLink259(c,n){
 if(c.kw==="vdv"&&c.h>0&&c.h<c.mh&&n>0)c.h=Math.min(c.mh,c.h+n)
}
// Attendre toutes les ripostes et les effets mortels avant de soigner les survivants.
function onHit(src,tgt,dl,heals){
 if(dl<=0)return;
 if(src.kw==="vdv")heals.set(src,(heals.get(src)||0)+dl);
 if(src.ab=="tox"&&tgt.h>0)tgt.h=0
}
function attack(i,c,t,hit){if(G.over||c.h<=0)return;c.can=false;if(i==0)G.atkd=true;const o=G.p[1-i];if(t=="hero"){const dealt=Math.min(o.hp,c.a);o.hp-=c.a;lifeLink259(c,dealt);G.msg=tr(i?"{0} frappe ton héros : −{1} PV.":"{0} frappe le héros adverse : −{1} PV.",tr(c.name),c.a)}else{const d1=dmg(c,t),d2=dmg(t,c),h0=t.h,s0=t.sh,c0=c.h,ci=firstStrike(c),ti=false;if(ci&&!ti){t.h-=d1;if(t.h>0)c.h-=d2}else if(ti&&!ci){c.h-=d2;if(c.h>0)t.h-=d1}else{t.h-=d1;c.h-=d2}const dealt=h0-t.h,returned=c0-c.h;const heals=new Map();onHit(c,t,Math.min(h0,dealt),heals);onHit(t,c,Math.min(c0,returned),heals);hit?.(c,t,dealt);hit?.(t,c,returned);heals.forEach((n,src)=>lifeLink259(src,n));if(c.kw=="pie"&&!s0&&t.h<=0&&d1>h0)o.hp-=d1-h0;if(G.intro&&!G.clash){G.firstDefence=!!i;G.clash=[[c0,c.h],[h0,t.h]];if(i)G.clash.reverse()}if(t.h<=0)G.kill=1;if(c.ab=="gel"&&t.h>0&&dealt>0)t.fz=true;if(t.ab=="gel"&&c.h>0&&returned>0)c.fz=true;G.msg=tr("{0} ⚔ {1} ({2} dégâts{3}).",tr(c.name),tr(t.name),d1,d1>c.a?tr(", avantage élémentaire"):"")}cleanup()}
function cleanup(){for(let i=0;i<2;i++){const p=G.p[i];p.board=p.board.filter(c=>{if(c.h>0)return true;if(c.ab=="mag")G.p[1-i].hp-=3;{const el=document.querySelector&&document.querySelector('[data-k="'+(i?"e":"b")+c.id+'"]');(G.gh=G.gh||[]).push({i,c,el:el&&el.cloneNode?el.cloneNode(true):null,rc:el&&el.getBoundingClientRect?el.getBoundingClientRect():null})}(c.src||[]).forEach(z=>p.disc.push(z));return false})}check()}

// Blocages et répartition des dégâts
const canBlk=b=>!b.fz&&b.h>0&&!b.bk&&!b.nob,canBlkA=(b,a)=>canBlk(b)&&(!a||a.ab!="cam"&&(!(a.kw=="vol"||a.dg=="vol")||b.kw=="vol"||b.dg=="vol"||b.kw=="por"));
function endBlock(b){if(!G)return;if(b)b.bk=true;const f=G.blockRes;G.block=null;G.blockRes=null;if(f)f(b)}
function aiBlock(c,t,lethal){const en=G.p[1],cand=en.board.filter(b=>canBlkA(b,c));if(!cand.length||c.ab=="cam")return null;
 const surv=cand.filter(b=>dmg(c,b)<b.h),best=a=>a.sort((x,y)=>(dmg(y,c)>=c.h)-(dmg(x,c)>=c.h)||(y.a+y.h)-(x.a+x.h))[0];
 if(t=="hero"){if(lethal||en.hp<=c.a)return best(surv.length?surv:cand);const k=surv.filter(b=>dmg(b,c)>=c.h);return k.length?best(k):null}
 if(dmg(c,t)>=t.h){const k=surv.filter(b=>dmg(b,c)>=c.h);if(k.length)return best(k);return surv.length?best(surv):null}
 return null}
function aiBlocks(A){const en=G.p[1],pairs=A.map(a=>({a,bs:[]}));if(G.intro||G.bs1){const bl=en.board.filter(canBlk);pairs.forEach((p,k)=>{if(bl[k])p.bs=[bl[k]]});return pairs}const ord=[...pairs].sort((x,y)=>(y.a.a+y.a.h)-(x.a.a+x.a.h));let ub=0,later=A.reduce((u,a)=>u+a.a,0);
 for(const pr of ord){later-=pr.a.a;if(pr.a.ab=="cam"){ub+=pr.a.a;continue}const lethal=ub+pr.a.a+later>=en.hp,bl=aiBlock(pr.a,"hero",lethal);if(bl){bl.bk=true;pr.bs=[bl]}else ub+=pr.a.a}
 for(const pr of ord){if(pr.bs.length||pr.a.ab=="cam")continue;const a=pr.a,c=en.board.filter(b=>canBlkA(b,a));if(a.a+a.h<6||c.length<2)continue;let best=null;
  for(let x=0;x<c.length;x++)for(let y=x+1;y<c.length;y++){const b1=c[x],b2=c[y];if(dmg(b1,a)+dmg(b2,a)<a.h)continue;const lost=[b1,b2].filter(b=>dmg(a,b)>=b.h).sort((p,q)=>(p.a+p.h)-(q.a+q.h)),v=lost.length?lost[0].a+lost[0].h:0;if(v<a.a+a.h&&(!best||v<best.v))best={v,bs:[b1,b2]}}
  if(best){best.bs.forEach(b=>b.bk=true);pr.bs=best.bs}}
 return pairs}
function bestDist(a,bs){const left={v:a.a},d=bs.map(()=>0),o=bs.map((b,j)=>j).sort((x,y)=>(bs[y].a+bs[y].h)-(bs[x].a+bs[x].h));for(const j of o){const bonus=dmg(a,bs[j])-a.a,need=Math.max(1,bs[j].h-bonus);if(left.v>=need){d[j]=need;left.v-=need}}if(left.v>0){const j=o.find(j=>d[j]<bs[j].h)??o[0];d[j]+=left.v}return d}

// Résolution des attaques
function attackMulti(i,a,bs,d,hit){if(G.over||a.h<=0)return;let gelled=false;a.can=false;if(i==0)G.atkd=true;const ai=firstStrike(a),o=G.p[1-i];const heals=new Map();const alive=a.h>0;if(alive)bs.forEach((b,j)=>{const dl=d[j]>0?d[j]+(dmg(a,b)-a.a):0,h0=b.h,s0=b.sh;b.h-=dl;const dealt=h0-Math.max(0,b.h);onHit(a,b,dealt,heals);hit?.(a,b,h0-b.h);if(a.kw=="pie"&&!s0&&b.h<=0&&dl>h0)o.hp-=dl-h0;if(a.ab=="gel"&&dl>0&&b.h>0&&b.h<h0)b.fz=true});bs.forEach(b=>{if(!ai||b.h>0){const a0=a.h;const amount=dmg(b,a);a.h-=amount;onHit(b,a,a0-Math.max(0,a.h),heals);hit?.(b,a,a0-a.h);if(b.ab=="gel"&&a.h<a0)gelled=true}});if(gelled&&a.h>0)a.fz=true;heals.forEach((n,c)=>lifeLink259(c,n));if(bs.some(b=>b.h<=0))G.kill=1;G.msg=tr("{0} ⚔ {1}",tr(a.name),bs.map((b,j)=>tr(b.name)+" ("+d[j]+")").join(", "));cleanup()}
async function resolveCombat(i,pairs){const g=G;G.busy=true;try{for(const pr of pairs){if(G!==g||g.over)return;const a=pr.a,me=G.p[i],o=G.p[1-i];if(!me.board.includes(a)||a.h<=0)continue;const bs=(pr.bs||[]).filter(b=>o.board.includes(b)&&b.h>0);
 if(bs.length>1){const d=i==0?await distUI(a,bs):bestDist(a,bs);if(G!==g||g.over)return;await combatFx(i,a,bs[0],hit=>{attackMulti(i,a,bs,d,hit);G.msg=tr("{0} bloquent !",bs.map(b=>tr(b.name)).join(" + "))+" "+G.msg})}
 else await combatFx(i,a,bs[0]||"hero",hit=>{attack(i,a,bs[0]||"hero",hit);if(bs[0])G.msg=tr("{0} bloque ! {1}",tr(bs[0].name),G.msg)});if(G!==g)return;r();await sleepA(750)}}finally{if(G===g){G.busy=false;G.show=null;G.fxd=null;r()}}}
async function playerAttack(){if(!G||G.turn||G.busy||!G.decl)return;HAP(1);if(G.intro&&iOK("atk")&&!fullAttack()){tip("Sélectionne toutes les créatures prêtes.");return}if(!iOK("atk")){tip("Termine d’abord l’action indiquée.");G.decl=null;r();return}const me=G.p[0],A=me.board.filter(c=>G.decl.has(c.id)&&c.can&&c.h>0);G.decl=null;if(!A.length){r();return}G.atkd=true;G.busy=true;
 const pairs=me.unb?A.map(a=>({a,bs:[]})):aiBlocks(A),bk=pairs.filter(x=>x.bs.length);G.show=pairs;G.msg=bk.length?tr("L’adversaire bloque : {0}.",bk.map(x=>x.bs.map(b=>tr(b.name)).join(" + ")+" → "+tr(x.a.name)).join(", ")):tr("Aucun blocage : toutes tes créatures frappent le héros !");r();await sleepA(1400);if(!G||G.over)return;await resolveCombat(0,pairs)}
function askBlocks(att){G.block={att:att.map(c=>c.id),by:{},sel:null};G.msg=att.length===1?"Touche une créature en vert pour bloquer, puis « Valider ».":"Touche une de tes créatures, puis un attaquant en rouge. Termine avec « Valider ».";r();return new Promise(res=>{G.blockRes=res})}
function endBlocks(ok){if(!G||!G.block)return;const B=G.block,f=G.blockRes,res={};if(ok)for(const bid in B.by){const b=G.p[0].board.find(x=>x.id==+bid);if(b){b.bk=true;(res[B.by[bid]]=res[B.by[bid]]||[]).push(b)}}G.block=null;G.blockRes=null;if(f)f(res)}
async function doAtk(c){const bl=aiBlock(c,"hero");if(bl)bl.bk=true;G.att=null;G.busy=true;const g=G;await combatFx(0,c,bl||"hero",hit=>{attack(0,c,bl||"hero",hit);if(bl)G.msg=tr("{0} bloque ! {1}",tr(bl.name),G.msg)});if(G!==g)return;G.busy=false;r()}

// Tour adverse et changements de tour
async function aiCast(){const g=G,p=G.p[1],me=G.p[0],val=(a,b)=>(b.a+b.h)-(a.a+a.h);
 for(let n=0;n<4&&!g.over;n++){let pick=null;const pc=me.board.filter(x=>x.h>0);
  for(let i=0;i<p.hand.length&&!pick;i++){const c=p.hand[i];if(!c.sp||!canPayC(p,c)||(c.id==="ren"&&noUse(p,c)))continue;
   const hurt=p.board.filter(x=>x.h<x.mh),att=p.board.filter(x=>x.can&&x.h>0);
   switch(c.id){
   case"bdf":{const k=pc.filter(x=>x.h<=3).sort(val)[0];if(k)pick={i,t:k};else if(me.hp<=3)pick={i,t:"foe"};break}
   case"ebo":{const k=pc.filter(x=>x.h<=5).sort(val)[0];pick={i,t:me.hp<=5?"foe":k||"foe"};break}
   case"nue":if(pc.filter(x=>x.h<=2).length>=1||pc.length>=2)pick={i,t:null};break;
   case"plu":if(hurt.length>=2||pc.filter(x=>x.h<=1).length)pick={i,t:null};break;
   case"sou":if(p.board.length>=2||p.hp<=14)pick={i,t:null};break;
   case"mar":{const k=pc.filter(x=>x.h<=3).sort(val)[0];if(k)pick={i,t:k};else if(me.hp<=3)pick={i,t:"foe"};break}
   case"tsu":if(pc.filter(x=>x.h<=4).length>=2)pick={i,t:null};break;
   case"inc":if(pc.filter(x=>x.h<=5).length>=2||pc.some(x=>x.a+x.h>=10))pick={i,t:null};break;
   case"cyc":if(pc.length>=3||pc.reduce((u,x)=>u+x.a+x.h,0)>=15)pick={i,t:null};break;
   case"tmp":if(pc.filter(x=>x.h<=3).length>=2)pick={i,t:null};break;
   case"sei":{const X=p.lands.filter(l=>!l.t).length-2;if(X>=2&&pc.filter(x=>x.h<=X).length>=2)pick={i,t:null};break}
   case"cou":if(pc.filter(x=>x.h<=1).length||pc.length>=3)pick={i,t:null};break;
   case"car":if(p.board.length)pick={i,t:p.board.slice().sort(val)[0]};break;
   case"mur":if(p.board.length>=2)pick={i,t:null};break;
   case"fou":if(att.length)pick={i,t:att.sort(val)[0]};break;
   case"ven":{const k=pc.filter(x=>x.h<=3).sort(val)[0];if(k)pick={i,t:k};else if(me.hp<=3)pick={i,t:"foe"};break}
   case"bou":{const k=pc.filter(x=>x.a+x.h>=7)[0];if(k)pick={i,t:k};break}
   case"gel":if(me.board.filter(x=>x.h>0).length>=2)pick={i,t:null};break;
   case"bro":if(pc.length>=2&&p.board.length<pc.length)pick={i,t:null};break;
   case"eru":{const k=pc.sort(val)[0];if(k)pick={i,t:k};break}
   case"ecl":{const k=pc.filter(x=>x.h<=3).sort(val)[0];if(k)pick={i,t:k};else if(me.hp<=3)pick={i,t:"foe"};break}
   case"ren":if(hurt.length>=2||p.hp<=10)pick={i,t:null};break;
   case"tem":if(p.board.length>=2)pick={i,t:null};break;
   case"cri":if(p.hand.length<=5&&p.deck.some(x=>!x.land&&!x.sp&&x.cost<=2))pick={i,t:null};break;
   case"sag":if(p.hand.length<=5)pick={i,t:null};break;
   case"svf":case"sve":case"svt":case"sva":if(p.hand.length<=5)pick={i,t:null};break;
   case"pro":if(p.hand.filter(x=>x.land).length<2&&p.deck.some(x=>x.land))pick={i,t:null};break;
   }}
  if(!pick)break;const c=p.hand[pick.i],cv=c;G.msg=tr("L’adversaire lance {0}.",tr(cv.name));r();await reveal(cv,tr("L’adversaire lance {0}.",tr(cv.name)),3200);if(G!==g||g.over)return;await spellFx(1,c,pick.t);if(G!==g||g.over)return;doCast(1,pick.i,pick.t);G.msg=tr("L’adversaire lance {0}.",tr(c.name))+" "+G.msg;r();await sleepA(1300);if(G!==g||g.over)return}}
async function ai(){const g=G,p=G.p[1],dead=()=>G!==g||g.over;
 {const L=p.hand.map((c,i)=>({c,i})).filter(x=>x.c.land);if(L.length){L.sort((x,y)=>p.lands.filter(l=>l.el==x.c.el).length-p.lands.filter(l=>l.el==y.c.el).length);const rc=!G.discovery&&p.lands.length>=5&&p.hand.filter(c=>!c.land).every(c=>(c.cost||0)<=p.lands.length);{const lc=p.hand[L[0].i],mt=tr(rc?"L’adversaire recycle une énergie et pioche 1 carte.":"L’adversaire pose une énergie.");G.msg=mt;r();await reveal(lc,mt,2000);if(dead())return}if(rc){recycle(1,L[0].i);r()}else await placeTerrain(1,L[0].i);if(dead())return;await sleepA(700);if(dead())return}}
 {const L=(G.ecast&&G.ecast[G.mt])||[],O=G.eOnce||[];for(const id of L.concat(O)){const ix=p.hand.findIndex(c=>c.cid==id);if(ix<0||!canPayC(p,p.hand[ix]))continue;const c=p.hand[ix];let tg;if(c.tg){const me=G.p[0],k=(c.tg[0]=="m"?p:me).board.filter(x=>x.h>0).sort((a,b)=>(b.a+b.h)-(a.a+a.h))[0];tg=k||(c.tg=="ech"?"foe":null);if(!tg)continue}const mt=tr("L’adversaire lance {0}.",tr(c.name));G.msg=mt;r();await reveal(c,mt,2500);if(dead())return;{await spellFx(1,c,tg);if(dead())return}doCast(1,ix,tg);if(O.includes(id)){G.eOnce=O.filter(x=>x!=id);G.eCast=id;G.spellHero208=tg==="foe"}r();await sleepA(700);if(dead())return}}
 for(let n=0;n<8&&!G.over;n++){let best=null;if(G.discovery&&cardById(G.discovery).tg==="mc"&&!p.board.length){
  const k=p.hand.findIndex(c=>c.cid==="n:pel"&&canPayC(p,c));
  if(k>=0)best={t:"p",a:k}
 }
 if(G.eLrn&&p.board.length<5){const k=p.hand.findIndex(c=>c.cid==G.eLrn&&canPayC(p,c));if(k>=0){best={t:"p",a:k};G.eLrn=null}}
  if(!best&&G.discovery&&cardById(G.discovery).tg==="mc"&&p.board.length)break;
  if(!best&&G.discovery&&!cardById(G.discovery).sp&&p.board.length>=4)break;
  if(!best){let m=-1;p.hand.forEach((c,i)=>{if(!c.land&&!c.sp&&canPayC(p,c)&&p.board.length<5&&c.cost>m){m=c.cost;best={t:"p",a:i}}})}
  if(!best)break;if(best.t=="f"){fuse(1,best.a,best.b);const nc=p.board[p.board.length-1];G.msg=tr("L’adversaire fusionne : {0}.",tr(nc.name));r();await reveal(nc,tr("L’adversaire fusionne : {0}.",tr(nc.name)),3000)}else{const pc=p.hand[best.a];G.msg=tr("L’adversaire invoque {0}.",tr(pc.name));r();await reveal(pc,tr("L’adversaire invoque {0}.",tr(pc.name)),3000);if(dead())return;await place230(1,best.a);if(dead())return;r()}await sleepA(700);if(dead())return}
 if(!dead()&&G.discovery&&cardById(G.discovery).tg==="mc"&&p.board.length){
  const ix=p.hand.findIndex(x=>x.cid===G.discovery&&canPayC(p,x));
  if(ix>=0){
   const c=p.hand[ix],tg=p.board[0];G.msg="L’adversaire lance "+tr(c.name)+".";r();
   await reveal(c,G.msg,2500);if(dead())return;await spellFx(1,c,tg);if(dead())return;doCast(1,ix,tg);r()
  }
 }
 if(!dead()&&!G.intro)await aiCast();
 {const me=G.p[0],bls=p.unb?[]:me.board.filter(canBlk),tot=p.board.filter(x=>x.can&&x.h>0).reduce((u,x)=>u+x.a,0),att=p.board.filter(c=>c.can&&c.h>0&&!(me.hp>tot&&bls.some(b=>dmg(b,c)>=c.h&&dmg(c,b)<b.h)));if(((G.rocaille||G.libre)&&!G.eCast)||(G.intro&&!(G.intro==1&&(G.mt==2||G.nd1))&&!(G.prof===2&&G.mt===2)))att.length=0;if(G.nd1&&G.p[0].board.length&&p.board.some(c=>c.h<=1))att.length=0;if(G.bs1)att.length=0;
  if(att.length&&!dead()){G.atkE=new Set(att.map(c=>c.id));G.msg=tr("L’adversaire déclare ses attaquants : {0}.",att.map(c=>tr(c.name)).join(", "));r();await sleepA(1300);if(dead())return;
   const bla=att.filter(c=>me.board.some(b=>canBlkA(b,c))),asg=!p.unb&&bla.length?await askBlocks(bla):{};if(dead())return;G.atkE=null;
   await resolveCombat(1,att.map(a=>({a,bs:asg[a.id]||[]})))}}}
function endTemp(i){G.p.forEach(p=>p.board.forEach(c=>{if(c.kw=="reg"&&c.h>0&&c.h<c.mh)c.h=c.mh}));G.p[i].board.forEach(c=>{delete c.tini;if(c.tb){c.a-=c.tb;c.tb=0}if(c.bln){c.a+=c.bln;c.bln=0}});G.p[1-i].board.forEach(c=>{if(c.nob){c.nob--;if(!c.nob)delete c.nob}})}
async function endTurn(){if(G?.intro&&G.mt&&(!iOK("end")||G.turn||G.busy))return;if(G.prof===1){
  if(G.over||G.mt!==1||!G.p[0].landDone)return;
  G.sel=[];G.pp=null;endTemp(0);startTurn(0,true);
  G.msg=tr("Pose ta deuxième énergie d’Eau.");banner(tr("Ton tour"));r();return
 }
 const g=G;G.pp=null;G.decl=null;endTemp(0);G.cast=null;G.sel=[];G.att=null;G.turn=1;G.msg=tr("Tour de l’adversaire…");banner(tr("Tour adverse"));r();await sleepA(900);if(G!==g||g.over)return;{const first=!!g.foeFirst;delete g.foeFirst;startTurn(1,first||!!g.rocaille&&g.mt===0)}r();await sleepA(500);if(G!==g||g.over)return;await ai();if(G!==g)return;endTemp(1);if(g.over)return;
 // Le Mur a tenu : la leçon s'arrête là.
 if(g.prof===2&&g.mt===2){r();await sleep(900);if(G===g&&!g.over)finishLesson();return}
 const firstHit=g.tut===5&&g.mt===1&&g.p[0].hp<20&&!g.tt?.hit2&&!guidanceOff();
 if(firstHit){
  banner(tr("Aïe !"));
  await sleep(1300);
  if(G!==g||g.over)return
 }
 G.turn=0;
 if(!firstHit)banner(tr("Ton tour"));
 startTurn(0);G.msg=tr("À toi !");r()
}

// Fin du duel et attribution des résultats
function check(){
 const a=G.p[0].hp<=0,b=G.p[1].hp<=0;if((a||b)&&!G.over){document.documentElement.classList.remove("duel256");G.over=true;countPlay(true);forgetFight();if(G.tut)tutDone();disc();if(G.mini){result219(()=>G.prof?profEnd(!a):miniEnd(!a));return}const w=!a,mp=G.map;
 if(mp?.region&&w){
  if(mp.region===fusionPair()&&mp.i===fusionState().step)saveFusion({step:mp.i+1});
  result219(()=>victory222("tomap",mp.e,mp.i,mp.i+1));return
 }
 const before=mp?(SV.ex[mp.e]||0):SV.xp;
 if(mp&&w&&SV.ex[mp.e]==mp.i){SV.ex[mp.e]=mp.i+1;saveXp();if(mp.e==="eau"&&mp.e===SV.ord[0]&&!mp.i){H.quarry=1;H.out=0}const earned207=prizeC(mp.e,mp.i),nc=second207(mp.e)&&mp.i<9&&earned207?.startsWith("n:")?null:earned207;G.rwc=nc?cardById(nc.slice(0,2)=="n:"?"fm:"+nc.slice(2)+":"+mp.e:nc)||cardById(nc):G.intro==1?cardById("fm:pel:"+mp.e)||cardById("n:pel"):null;["l:"+mp.e,"n:pel","n:pro","n:sag","n:cri"].forEach(discover);if(nc)discover(nc);if(mp.i==18){discover("n:tmp");discover("n:drg");Object.keys(LK).filter(x=>x.split(":")[1]==mp.e).forEach(discover)}
  if(mp.i===0&&G.arrivalUnknown){
   G.arrivalRewards=G.arrivalUnknown.filter(id=>SV.sn.has(id)).map(cardById).filter(Boolean);
   G.rwc=G.arrivalRewards[0]||null;
  }
  if(SV.ex[mp.e]===9){
   H.powerPath=null;localWrite("power-"+mp.e,null);
   try{gameStore.removeItem("elfk3"+mp.e)}catch(_){}
   if(fusionActive())H.fkq=null;else if(forkOk(mp.e))H.fkq=mp.e;
  }
 }
 if(G.tut==2&&w&&!SV.fu)SV.fu=1;
 saveSV();const adv=mp||G.tut==2;
 if(w){
  const next=adv?(G.wnew?"wallgo":"tomap"):"home",after=mp?(SV.ex[mp.e]||0):SV.xp;
  result219(()=>victory222(next,mp?.e,before,after));return
 }
 result219(()=>{$("ovb").innerHTML="<h2>"+tr("Défaite")+"</h2><p>"+tr(G.p[0].els.length>1?"L’adversaire a été plus rapide. Réessaie avec d’autres fusions.":"L’adversaire a été plus rapide. Garde des créatures pour bloquer et retente ta chance.")+"</p>"+(adv?"<p><small>"+tr("Réessaie pour avancer dans l’aventure.")+"</small></p>":"")+(mp?elBars([mp.e]):"")+"<p class='bt'>"+(adv?"<button data-a='replay'>"+tr("Réessayer")+"</button><button class='g' data-a='tomap'>🗺️ "+tr("Aventure")+"</button>":"<button class='g' data-a='home'>"+tr("Menu principal")+"</button>")+"</p>";$("ov").className="";$("ov").style.display="flex"})}}
