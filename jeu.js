
(()=>{const d=document.documentElement,f=()=>{let pw=false;try{pw=navigator.standalone||matchMedia("(display-mode: standalone)").matches}catch(e){}if(!pw)return;d.classList.add("pwa");const h=Math.max(innerHeight,innerWidth<innerHeight?screen.height:screen.width);d.style.setProperty("--fh",h+"px")};f();addEventListener("resize",f);addEventListener("orientationchange",()=>setTimeout(f,300))})();
const EL={feu:["Feu","🔥","#e5533d"],eau:["Eau","💧","#3b8fe0"],terre:["Terre","🪨","#9a7440"],air:["Air","☁️","#5fb5bd"]};
const CB={"air+eau":["Glace","❄️","#5cc7ee","gèle la cible touchée (elle saute son prochain tour)","gel"],"eau+feu":["Vapeur","♨️","#a692d1","camouflage : ne peut pas être bloquée","cam"],"feu+terre":["Lave","🌋","#d6451f","toxique : toute créature qu’elle blesse meurt","tox"],"air+feu":["Foudre","⚡","#e6b800","initiative : frappe en premier","ini"],"eau+terre":["Bois","🌱","#3fae55","régénération : récupère tous ses PV à la fin de chaque tour","reg"],"air+terre":["Sable","🏜️","#c9a15a","bouclier : ignore les premiers dégâts qu’elle reçoit","bcl"]};
const ADV={eau:"feu",feu:"air",air:"terre",terre:"eau"};
function canRewind(){
 const e=SV.ord[0];
 return LANDS.includes(e)&&SV.ex[e]>=9&&(SV.ord.length>1||SV.ex[e]>9||powerChosen(e)||!!G?.map)
}
function rewindSettings(){
 if(PORT_ONLY||!canRewind())return "";
 return "<div class='pn'><h3>Premier carrefour</h3><small>Reviens après le boss du chapitre 2 avec ton élément de départ ("+EL[SV.ord[0]][0]+").</small><p class='bt'><button data-a='rewindFork'>Revenir au carrefour</button></p></div>"
}
function clearLaterPaths(){
 H.powerPath=null;H.fkq=null;H.mi=null;H.bub=0;H.reset=false;
 for(const x of LANDS){
  localWrite("power-"+x,null);
  try{gameStore.removeItem("elfk3"+x)}catch(_){}
 }
 if(G){G.over=true;endBlock(null);G=null;clearTimeout(AE);clearTimeout(AA)}
 forgetFight();M.sel=[];M.dk=null;PK=null;
 unread.clear();saveUnread()
}
function rewindFork(){
 if(!canRewind())return;
 const e=SV.ord[0];
 if(!window.confirm("Revenir au premier carrefour après le boss du chapitre 2 ? Ton élément de départ reste "+EL[e][0]+". Les choix, combats, cartes gagnées et modifications du deck d’aventure après ce point seront effacés de ta sauvegarde. Ce retour est définitif."))return;
 const stamp=Math.max(Date.now(),rewindStamp()+1);
 if(!localWrite("rewind",stamp)){window.alert("Sauvegarde indisponible. Retour annulé.");return}
 clearLaterPaths();
 SV.ord=[e];SV.ex=Object.fromEntries(LANDS.map(x=>[x,x===e?9:0]));
 SV.fu=0;SV.adk={};SV.q=SV.q[e]?{[e]:1}:{};H.me=e;H.el=e;
 SV.sn=new Set([...Object.keys(deckAt(e,9)),"n:mrl","n:tmp",...FMS(e).filter(id=>!id.startsWith("fm:drg:"))]);
 localWrite("pro215",[e]);
 saveXp(false);saveSV();showHome("map")
}
function rewindStamp(){return Number(localRead("rewind"))||0}

const CREA={feu:[["Flammèche",1,2,1],["Esprit du feu",3,3,3,"dra"],["Dragon de feu",7,7,7,"dgf"]],eau:[["Écume",1,1,3],["Esprit de l’eau",3,2,4,"dra"],["Dragon des eaux",7,7,7,"dge"]],terre:[["Gravillon",1,1,2],["Esprit de la terre",3,2,4,"dra"],["Dragon de terre",7,7,7,"dgt"]],air:[["Souffle",1,1,2],["Esprit de l’air",3,3,3,"dra"],["Dragon des vents",7,7,7,"dga"]]};
const SP={feu:[["bdf","Boule de feu",2,"ech","3 dégâts à une créature ou au héros adverse","3 dégâts à une cible"],["fou","Fournaise",1,"mc","+2 attaque à une de tes créatures jusqu’à la fin du tour","+2 attaque ce tour"],["nue","Pluie de feu",3,null,"2 dégâts à toutes les créatures adverses","2 dégâts aux ennemis"],["inc","Incendie",8,null,"6 dégâts à toutes les créatures adverses et 4 dégâts au héros adverse","6 dégâts aux ennemis + 4 au héros"],["svf","Braises du savoir",2,null,"pioche 1 carte et gagne 2 PV","Pioche 1 carte, +2 PV au héros"]],eau:[["plu","Pluie",2,null,"1 dégât à toutes les créatures adverses et soigne 1 PV à toutes tes créatures","1 dégât aux ennemis, soigne 1 PV aux créatures alliées"],["sou","Source de vie",2,null,"+2 PV permanents à toutes tes créatures, et +2 PV à ton héros","+2 PV permanents aux créatures alliées, +2 PV au héros"],["mar","Tourbillon",3,"ech","3 dégâts à une créature ou au héros adverse","3 dégâts à une cible"],["tsu","Raz de marée",8,null,"4 dégâts à toutes les créatures adverses ; tes créatures sont entièrement soignées et tu regagnes 4 PV","4 dégâts aux ennemis, soin total"],["sve","Eaux claires",2,null,"pioche 1 carte et gagne 2 PV","Pioche 1 carte, +2 PV au héros"]],terre:[["car","Carapace",2,"mc","+4 PV permanents à une de tes créatures","+4 PV permanents à un allié"],["mur","Bénédiction de la terre",3,null,"+2 PV permanents à toutes tes créatures","+2 PV permanents à tes alliés"],["ebo","Éboulement",4,"ech","5 dégâts à une créature adverse ou au héros adverse","5 dégâts à une cible adverse"],["sei","Séisme",3,null,"coûte 🪨🪨 + X : X dégâts à toutes les créatures adverses et au héros adverse. X = toute l’énergie qu’il te reste après avoir payé 🪨🪨","X dégâts à tous les adversaires",{terre:2,any:1}],["svt","Souffle de la terre",2,null,"pioche 1 carte et gagne 2 PV","Pioche 1 carte, +2 PV au héros"]],air:[["cou","Vent",2,null,"1 dégât à toutes les créatures adverses","1 dégât aux créatures ennemies"],["bou","Bourrasque",4,"ec","renvoie une créature adverse dans sa main","Renvoie un ennemi en main"],["ven","Tornade",3,"ech","3 dégâts à une créature ou au héros adverse","3 dégâts à une cible"],["cyc","Cyclone",7,null,"toutes les créatures adverses retournent dans la main de l’adversaire","Ennemis renvoyés en main"],["sva","Souffle d’inspiration",2,null,"pioche 1 carte et gagne 2 PV","Pioche 1 carte, +2 PV au héros"]]};
const LN={feu:"Énergie feu",eau:"Énergie eau",terre:"Énergie terre",air:"Énergie air"},OPP={feu:"terre",terre:"feu",eau:"air",air:"eau"};
let uid=1,G,HB=null;
const $=i=>document.getElementById(i),sleep=t=>new Promise(r=>setTimeout(r,t));
const shuf=a=>{for(let i=a.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[a[i],a[j]]=[a[j],a[i]]}return a};
const tr=(s,...a)=>{let x=s;a.forEach((v,i)=>{x=x.split("{"+i+"}").join(v)});return x};
const NEU=[["pes","Petit esprit",1,null,"Pioche 1 carte à l’invocation. Prend l’élément payé : 🔥☁️ 1/1 · 💧🪨 1/2. Fusion 2/2 pour 2 énergies différentes.","Pioche 1 carte","🌱","c"],["pel","Petit élémentaire",1,null,"Prend l’élément payé : 🔥☁️ 2/1 · 💧🪨 1/3. Fusion 1/1 pour 2 énergies différentes.","🔥☁️ 2/1 · 💧🪨 1/3","✨","c"],["ele","Élémentaire",3,null,"","","🌟","c"],["esp","Esprit",3,null,"pioche 1 carte à l’invocation","Pioche 1 carte","💫","c"],["col","Colosse",5,null,"","","🗿","c"],["mrl","Mur",2,null,"Défenseur : ne peut pas attaquer. Portée : peut bloquer les créatures qui volent. Coûte 2 énergies. Deux énergies différentes peuvent aussi donner une fusion.","Défenseur · Portée","🧱","c"],["drg","Dragon",7,null,"Légendaire. Vol. Prend la forme de l’énergie dépensée : un dragon pur, ou un dragon hybride si tu mélanges deux énergies.","Dragon de l’énergie payée","🐉","c"],["tmp","Tempête",5,null,"Inflige 4 dégâts à toutes les créatures adverses.","4 dégâts à tous les ennemis","⛈️"],["cri","Cristal d’appel",1,null,"pioche une créature de coût 1 ou 2 de ton deck","Pioche une petite créature","🔮"],["sag","Parchemin",2,null,"pioche 2 cartes","Pioche 2 cartes","📜"],["pro","Prospecteur",1,null,"pioche une énergie de ton deck","Pioche une énergie","⛏️"]];
const HY={"air+eau": ["gel", "Gel", {"eau": 1, "air": 1, "any": 1}, null, "gèle toutes les créatures adverses : elles sautent leur prochain tour", "Gèle toutes les créatures ennemies"], "eau+feu": ["bro", "Brouillard brûlant", {"eau": 1, "feu": 1, "any": 1}, null, "2 dégâts à toutes les créatures, puis tu pioches 1 carte", "2 dégâts à toutes les créatures, pioche 1"], "feu+terre": ["eru", "Éruption", {"feu": 1, "terre": 1, "any": 2}, "ec", "5 dégâts à une créature adverse et 2 dégâts au héros adverse", "5 dégâts à une créature + 2 au héros"], "air+feu": ["ecl", "Éclair", {"air": 1, "feu": 1, "any": 1}, "ech", "3 dégâts à une cible, et une de tes créatures gagne Initiative ce tour", "3 dégâts + Initiative à une créature"], "eau+terre": ["ren", "Floraison", {"eau": 1, "terre": 1, "any": 1}, null, "soigne 4 PV à toutes tes créatures et à ton héros", "Soigne 4 PV à toi et tes créatures"], "air+terre": ["tem", "Rempart de sable", {"air": 1, "terre": 1, "any": 1}, null, "+3 PV permanents à toutes tes créatures", "+3 PV permanents à tes alliés"]};
const HC={"air+eau": [["Esprit de glace", 3, 3, 3], ["Colosse de glace", 5, 5, 6], ["Petit élémentaire de glace", 2, 2, 2]], "eau+feu": [["Esprit de vapeur", 3, 3, 3], ["Colosse de vapeur", 5, 5, 6], ["Petit élémentaire de vapeur", 2, 1, 3]], "feu+terre": [["Esprit de lave", 3, 3, 4], ["Colosse de lave", 5, 6, 5], ["Petit élémentaire de lave", 2, 2, 2]], "air+feu": [["Esprit de foudre", 3, 4, 2], ["Colosse de foudre", 5, 6, 5], ["Petit élémentaire de foudre", 2, 3, 1]], "eau+terre": [["Esprit de la forêt", 3, 3, 4], ["Colosse de bois", 5, 5, 7], ["Petit élémentaire de bois", 2, 1, 3]], "air+terre": [["Esprit de sable", 3, 3, 4], ["Colosse de sable", 5, 4, 7], ["Petit élémentaire de sable", 2, 1, 4]]};
const hyc=(k,m)=>{const [nm,co,a,h]=HC[k][m],e=k.split("+");return{hyb:true,name:nm,els:e,cc:{[e[0]]:1,[e[1]]:1,...(co>2?{any:co-2}:{})},cost:co,a,h,ab:CB[k][4]}};
function cardById(id){let c=null;try{c=cardById0(id)}catch(e){}if(c)c.cid=id;return c}
const FX={"air+eau":["Blizzard","Neige"],"eau+feu":["Dissolution","Brume acide"],"eau+terre":["Pluie de boue","Croissance"],"air+feu":["Orage","Fumée"],"feu+terre":["Coulée de lave","Pluie de cendres"],"air+terre":["Sables mouvants","Nuage de poussière"]};
function cardById0(id){const [t,a,b]=id.split(":");if(t=="fx"){const n=(FX[a]||[])[+b];return n?{sp:true,hyb:true,fx:1,id:"fx",name:n,els:a.split("+"),cost:null,txt:"Effet à venir",short:"Effet à venir"}:null}
 if(t=="l")return{land:true,el:a,name:LN[a]};
 if(t=="c"){const [name,cost,at,h,ab]=CREA[a][+b];return{name,el:a,cost,a:at,h,ab:ab||null}}
 if(t=="s"){const r=SP[a].find(x=>x[0]==b),o={sp:true,id:r[0],name:r[1],el:a,cost:r[2],tg:r[3],txt:r[4],short:r[5]};if(r[6]){o.cc={...r[6]};Object.defineProperty(o.cc,"X",{value:1})}return o}
 if(t=="n"){const r=NEU.find(x=>x[0]==a);if(!r)return null;if(r[7]=="c"){const st=MST[r[0]];return{neu:true,mo:"c",id:r[0],name:r[1],el:null,els:[],cost:r[2],a:st[0],h:st[1],txt:r[4],short:r[5],sx:r[5],ic:r[6],rar:r[0]=="drg"?4:undefined}}return{sp:true,neu:true,mo:r[0]=="tmp"?"s":null,id:r[0],name:r[1],el:null,cost:r[2],tg:r[3],txt:r[4],short:r[5],ic:r[6]}}
 if(t=="dr"){const T=TYP[a];if(!T||!T.k)return null;const mi=T.els.find(e=>e!=T.maj);return{name:"Dragon "+T.d,els:T.els,cc:{[T.maj]:2,[mi]:1,any:4},cost:7,a:7,h:7,ab:T.ab||T.cf||null,dg:DGK[T.maj],rar:4,dr:1}}
 if(t=="ty"){const T=TYP[a];if(!T)return null;return{tyc:1,ty:a,name:"Élémentaire "+T.d,els:T.els,a:kwAdj(kwOf(a),3,3)[0],h:kwAdj(kwOf(a),3,3)[1],kw:kwOf(a),ab:fpOf(a),ico:T.em,rar:1,tyd:tyHow(a)}}
 // Les récompenses fm:ele et les fiches ty partagent les mêmes capacités.
 if(t=="fm"&&a=="ele")return cardById0("ty:"+b);
 if(t=="fm"){const T=TYP[b];if(!T||!MST[a]&&a!="tmp")return null;const nm=moName(a,b);if(a=="tmp"){const tx="4 dégâts à toutes les créatures adverses";return{tyc:1,sp:true,ty:b,name:nm,els:T.els,ico:T.em,rar:3,txt:tx,short:tx,tyd:tyHow(b,a)}}if(a=="mrl")return{tyc:1,ty:b,name:nm,els:T.els,a:1,h:5,ab:"def",kw:"por",ico:"🧱",rar:1,tyd:tyHow(b,a)};if(a=="drg"){const x=drgAb(b),q=kwAdj(x.kw,7,7);return{tyc:1,ty:b,name:nm,els:T.els,a:q[0],h:q[1],ab:x.ab,dg:x.dg,kw:x.kw,ico:CE[nm]||"🐉",rar:4,tyd:tyHow(b,a)}}const st0=a=="pes"?pesSt(b):a=="pel"?pelSt(b):MST[a],st=a=="col"?kwAdj(kwOf(b),st0[0],st0[1]):st0;return{tyc:1,ty:b,name:nm,els:T.els,a:st[0],h:st[1],kw:a=="col"||a==="pel"&&T.k?kwOf(b):null,ab:a=="pes"||a=="esp"?"dra":fpOf(b),ico:a=="pes"?(PESI[b]||T.em):a=="esp"?(CE[nm]||T.em):T.em,rar:{pes:0,pel:0,esp:1,col:2}[a],tyd:tyHow(b,a)}}
 if(t=="hs"){const h=HY[a];return{sp:true,hyb:true,id:h[0],name:h[1],els:a.split("+"),cc:h[2],cost:Object.values(h[2]).reduce((u,v)=>u+v,0),tg:h[3],txt:h[4],short:h[5]}}
 if(t=="hc")return hyc(a,+b);
 if(t=="fc")return{fus:1,name:FUSN[a],els:a.split("+"),a:"?",h:"?",ab:CB[a][4],rar:2};
 if(t=="dl")return{land:1,dbl:1,name:DL[a][0],ico:DL[a][1],els:a.split("+"),rar:0};return null}
function baseCounts(els){const n=els.length,cnt={},add=(id,k)=>{cnt[id]=(cnt[id]||0)+(k==null?1:k)};
 ["pes","pel","ele","esp","col","cri","sag","pro"].forEach(x=>add("n:"+x,2));if(n==2)add("hs:"+key(els[0],els[1]),2);
 els.forEach(e=>SP[e].filter(r=>!LK["s:"+e+":"+r[0]]).forEach(r=>add("s:"+e+":"+r[0],n==2?1:2)));
 const nl=40-Object.values(cnt).reduce((a,b)=>a+b,0);els.forEach((e,ei)=>add("l:"+e,Math.floor(nl/n)+(ei<nl%n?1:0)));return cnt}
function upL(c,els,id,k,fl){const ls=els.map(e=>"l:"+e);let t=0;while(t<k){const tot=ls.reduce((a,l)=>a+(c[l]||0),0);if(tot<=fl)break;const l=ls.slice().sort((x,y)=>(c[y]||0)-(c[x]||0))[0];c[l]--;if(!c[l])delete c[l];t++}if(t)c[id]=(c[id]||0)+t;return c}
function buildDeck(cnt){const out=[];for(const id in cnt)for(let k=0;k<cnt[id];k++){const c=cardById(id);if(c)out.push(c)}return shuf(out)}
const mkDeck=(els,cnt)=>buildDeck(cnt||baseCounts(els));
let DK=[];try{DK=JSON.parse(gameStore.getItem("eld"))||[]}catch(e){}
{const FU6={neige:"glace",brume:"vapeur",poussiere:"sable",fumee:"foudre",metal:"lave",boue:"bois"};DK.forEach(d=>{if(!d||!d.cnt)return;const n={};for(const id in d.cnt){const p=id.split(":");const t=p[p.length-1];if((p[0]=="dr"||p[0]=="ty"||p[0]=="fm")&&FU6[t])p[p.length-1]=FU6[t];const k=p.join(":");n[k]=(n[k]||0)+d.cnt[id]}d.cnt=n})}
// Les decks créés appartiennent au compte connecté, ou à la partie sans compte.
const saveDk=()=>localWrite("decks",DK);
function readDecks(id=AC?AC.id:"guest"){
 try{const v=JSON.parse(gameStore.getItem("elementia202:decks:"+id)||"[]");return Array.isArray(v)?v:[]}catch(e){return []}
}
const joinDecks=(a,b)=>[...new Map([...a,...b].map(d=>[d.id,d])).values()];
function moveOldDecks(){
 // Avant le Build 276, tous les comptes de l’appareil partageaient la même liste.
 if(gameStore.getItem("eld")===null){DK=readDecks();return}
 DK=joinDecks(readDecks(),DK);
 if(saveDk())gameStore.removeItem("eld")
}
function openAccountDecks(){
 // À la connexion, les decks créés sans compte suivent la progression.
 const guest=AC?readDecks("guest"):[];
 DK=joinDecks(readDecks(),guest);
 if(guest.length&&saveDk())gameStore.removeItem("elementia202:decks:guest");
 H.ed=null;H.dopen=null;H.ddel=null
}
let SV={xp:0,ex:{feu:0,eau:0,terre:0,air:0},ord:[],fu:0,sn:new Set(),nt:0,adk:{}};try{SV.nt=gameStore.getItem("elnt")=="1"?1:0;SV.ms=+gameStore.getItem("elms")||0}catch(e){}try{SV.xp=+gameStore.getItem("elx")||0;Object.assign(SV.ex,JSON.parse(gameStore.getItem("elxm"))||{})}catch(e){}try{if(gameStore.getItem("elxv")!="2"){for(const e in SV.ex){const v=+SV.ex[e]||0;SV.ex[e]=v>1?Math.min(19,v+1):v}gameStore.setItem("elxm",JSON.stringify(SV.ex));gameStore.setItem("elxv","2")}}catch(e){}
const TH=[0,100,250,450,700];for(let i=5;i<100;i++)TH.push(TH[i-1]+Math.min(100+50*(i-1),600));const maxEl=L=>L>=5?2:1,M={oe:(()=>{try{return gameStore.getItem("eloe")||null}catch(e){return null}})(),sel:[],els:["feu"],dk:null,cnt:null},H={tab:"play",df:null,ed:null,dt:"base",dopen:null,ddel:null,el:"feu",card:null,reset:false,msg:"",em:"",busy:false};
const pname=()=>{let n="";try{n=gameStore.getItem("elpn")||""}catch(e){}return n||(AC&&(AC.pseudo||(AC.email||"").split("@")[0]))||tr("Toi")};
const lvl=x=>TH.filter(t=>x>=t).length;
const SB="https://zxixmcclmloiqwkteygy.supabase.co",SK="sb_publishable_YLhgJXdBKcdg6McrPVQLIg_TvjHfVv5";
let AC=null;try{AC=JSON.parse(gameStore.getItem("elac"))}catch(e){}
const saveAc=()=>{try{if(AC)gameStore.setItem("elac",JSON.stringify(AC));else gameStore.removeItem("elac")}catch(e){}};
const esc=t=>String(t==null?"":t).replace(/[&<>"']/g,c=>"&#"+c.charCodeAt(0)+";");
async function sb(p,o,tok){if(testMode)throw Error("Mode test");const r=await fetch(SB+p,{...o,headers:{apikey:SK,"Content-Type":"application/json",Authorization:"Bearer "+(tok||SK),...((o&&o.headers)||{})}});let j={};try{j=await r.json()}catch(e){}if(!r.ok)throw new Error(j.msg||j.error_description||j.message||j.error||"HTTP "+r.status);return j}
function setSess(j,ps){AC={tok:j.access_token,rt:j.refresh_token,id:j.user.id,email:j.user.email,pseudo:ps||(j.user.user_metadata&&j.user.user_metadata.pseudo)||(AC&&AC.pseudo)||"",exp:Date.now()+(j.expires_in||3600)*1000-60000};saveAc()}
let refreshing=null,revision=null,profileExists=false;
async function ensure(){
 const account=AC;
 if(!account)throw Error("Session fermée.");
 if(Date.now()<account.exp)return;
 if(refreshing?.account===account)return refreshing.promise;
 const promise=(async()=>{
  const j=await sb("/auth/v1/token?grant_type=refresh_token",{method:"POST",body:JSON.stringify({refresh_token:account.rt})});
  if(AC!==account||j.user?.id!==account.id)throw Error("Compte modifié.");
  setSess(j)
 })();
 refreshing={account,promise};
 try{await promise}finally{if(refreshing?.promise===promise)refreshing=null}
}
// Les écritures sont ordonnées. Une lecture incomplète ne doit jamais écraser le profil.
let syncQueue=Promise.resolve(), syncSeq=0, syncState="En attente", loadedProfile=null;
function statusText(){if(testMode)return "Mode test · Sans sauvegarde";
 return AC?(navigator.onLine===false?"Hors ligne":syncState):"Sur cet appareil";
}
function paintStatus(){
 document.querySelectorAll(".sync202").forEach(n=>{n.textContent=statusText();n.dataset.warn=AC&&(syncState=="À synchroniser"||navigator.onLine===false)?"1":"0"});
}
function syncLabel(){return "<span role='status' class='sync202' data-warn='"+(AC&&(syncState=="À synchroniser"||navigator.onLine===false)?1:0)+"'>"+statusText()+"</span>"}
function syncJob(read,strict){if(testMode)return Promise.resolve();
 if(!AC)return Promise.resolve();
 const id=AC.id,seq=++syncSeq;
 syncState="Synchronisation…";paintStatus();
 const job=syncQueue.then(async()=>{
  if(!AC||AC.id!==id)return;
  await ensure();
  if(AC?.id!==id)return;
  if(read||loadedProfile!==id){
   loadedProfile=null;
   await loadProfile();
   loadedProfile=id;
  }
  if(!AC||AC.id!==id)return;
  const next=(revision??0)+1;
  const ex={...SV.ex,_v:2,_rev:next,_rewind:rewindStamp(),_avatar:SV.avatar||null,_pro215:localRead("pro215")||[],_o:SV.ord,_f:SV.fu?1:0,_s:[...SV.sn],_a:SV.adk||{},_m:SV.ms||0,
   _cr:+!!SV.cr,_pr:+!!SV.pr,_ct:+!!SV.ct,_st:SV.st||0,_mate:SV.mate||"",_q:SV.q};
  // Création sans écrasement. Une mise à jour doit encore trouver la révision lue.
  const match=revision===null?"is.null":"eq."+revision;
  const path="/rest/v1/profiles?select=id"+(profileExists?"&id=eq."+encodeURIComponent(id)+"&ex->>_rev="+match:"");
  const rows=await sb(path,{method:profileExists?"PATCH":"POST",headers:{Prefer:"return=representation"},
   body:JSON.stringify({id,pseudo:AC.pseudo,xp:SV.xp,lang:"fr",ex})},AC.tok);
  if(AC?.id!==id)return;
  if(!Array.isArray(rows)||rows.length!==1||rows[0].id!==id){
   throw Error("Une autre sauvegarde existe. Synchronise le compte avant de continuer.")
  }
  profileExists=true;revision=next;
  if(seq===syncSeq){syncState="Synchronisé";paintStatus()}
 });
 syncQueue=job.catch(()=>{if(seq===syncSeq){syncState="À synchroniser";paintStatus()}});
 return strict?job:syncQueue;
}
const push=strict=>syncJob(false,strict),pull=()=>syncJob(true,true);
addEventListener("offline",paintStatus);
addEventListener("online",()=>{paintStatus();if(AC&&syncState=="À synchroniser")push()});
// Reprise locale. Ne jamais sérialiser une animation ni une promesse de blocage.
const localKey=kind=>"elementia202:"+kind+":"+(AC?AC.id:"guest");
let localError=false;
function localRead(kind){
 try{return JSON.parse(gameStore.getItem(localKey(kind))||"null")}catch(e){return null}
}
function localWrite(kind,obj){
 try{if(obj==null)gameStore.removeItem(localKey(kind));else gameStore.setItem(localKey(kind),JSON.stringify(obj));return true}
 catch(e){return false}
}
function forgetFight(){localError=!localWrite("duel",null)}
function pauseCheckpoint(){if(!testMode)checkpoint()}
addEventListener("pagehide",pauseCheckpoint);
document.addEventListener("visibilitychange",()=>{if(document.hidden)pauseCheckpoint()});
function checkpoint(){
 if(!G||G.over||G.mini||G.turn||G.block||G.show||G.fxd||PK||G.cast||G.decl||G.p.some(p=>p.hp<=0))return;
 if(G.busy&&!G.mull&&!G.opening202)return;
 const state={...G,sel:[],decl:null,att:null,cast:null,pp:null,dh:null,dq:[],lgo:false,lrc:null,atkE:null,blockRes:null};
 localError=!localWrite("duel",{v:1,epoch:rewindStamp(),state,uid,els:M.els,cnt:M.cnt});
}
function restoreFight(){
 const rec=localRead("duel"),g=rec&&rec.state;
 if(!g||rec.v!==1||(rec.epoch||0)!==rewindStamp()||g.over||g.turn||!Array.isArray(g.p)||g.p.length!==2||
    !g.p.every(p=>p&&Number.isFinite(p.hp)&&p.hp>0&&["hand","lands","board","deck","disc"].every(k=>Array.isArray(p[k])&&p[k].every(c=>c&&typeof c==="object")))||
    !Array.isArray(rec.els)||!Number.isSafeInteger(rec.uid))return;
 if(!g.map&&!g.tut)return;
 if(g.map&&((PORT_ONLY&&!(southUnlocked()&&!SV.ex.eau&&g.map.e==="eau"&&g.map.i===0&&!g.map.region))||!Number.isInteger(g.map.i)||g.map.i<0||!SV.ord.includes(g.map.e)||g.map.i>SV.ex[g.map.e]&&!g.map.region))return;
 if(g.map?.region&&(!fusionActive()||g.map.region!==fusionPair()||g.map.i!==fusionState().step))return;
 // Une ancienne main de départ proposait le Prospecteur gratuitement.
 if(g.intro===1&&g.mt<=1){
  const p=g.p[0],pro=p.hand.find(c=>c.cid==="n:pro"&&c.cc?.any===0);
  if(pro){
   delete pro.cc;
   const i=p.hand.findIndex(c=>c.cid==="n:sag"),j=p.deck.findLastIndex(c=>c.land);
   if(i>=0&&j>=0&&!p.lands.length)[p.hand[i],p.deck[j]]=[p.deck[j],p.hand[i]];
   g.allow=g.tcur=null
  }
 }
 // Les sauvegardes du premier duel de Rocaille conservent le tour et les cartes en cours.
 if(g.intro===3&&g.map?.e==="terre"&&g.map.i===2){g.rocaille=true;g.intro=0;g.allow=null;g.tcur=null}
 // Rétablir les capacités des anciennes invocations et le bouclier après désérialisation.
 for(const p of g.p)for(const m of p.board){
  if(m.src?.[0]?.id==="pel"&&TYP[m.ty]?.k){
   m.ab=fpOf(m.ty);m.kw=kwOf(m.ty)
  }
  if(m.ab==="bcl"&&m.sh!==false)shield(m)
 }
 // Les duels sauvegardés contiennent aussi le texte et les cibles des cartes.
 for(const p of g.p)for(const c of [...p.hand,...p.deck,...p.disc]){
  if(c.cid==="s:terre:ebo"||c.cid==="s:terre:sei")Object.assign(c,cardById(c.cid))
 }
 G=g;uid=Math.max(uid,rec.uid);M.els=rec.els;M.cnt=rec.cnt;H.me=g.map?g.map.e:H.me;
}
// Seuls les badges des cartes non consultées restent dans le stockage local.
let unread=new Set(),syncDiscoveries;
function loadUnread(){
 const choice=localRead("helpChoice");
 H.helpAnswered=choice===0||choice===1;
 if(H.helpAnswered)SV.nt=choice;
 const old=localRead("journal"),ids=localRead("fresh")??old?.fresh;
 unread=new Set(Array.isArray(ids)?ids:[]);
 if(old&&localWrite("fresh",[...unread]))localWrite("journal",null);
}
function saveUnread(){localWrite("fresh",[...unread])}
function discover(id){
 if(!id||SV.sn.has(id))return;
 SV.sn.add(id);
 if(ALLIDS().includes(id)){unread.add(id);saveUnread()}
}
function readCard(id){
 if(!cardById(id))return;
 if(unread.delete(id)){
  saveUnread();
  document.querySelectorAll(".fresh202").forEach(n=>{if(n.dataset.k==="cc"+id)n.classList.remove("fresh202")});
 }
 zoom("dk"+id);LPdone=false;spinCard(id)
}
// Carte de la collection en grand : elle tourne sous le doigt, sur un tour complet.
function spinCard(id){
 const c=cardById(id),face=$("ovb").querySelector(".zc");
 if(!c||!face||$("home").style.display!=="flex")return;
 const stage=document.createElement("div");
 stage.className="spinStage";
 stage.innerHTML="<div class='spinBody' tabindex='0' role='group' aria-label='"+esc(tr(c.name))+". Flèches gauche et droite pour retourner la carte.'><div class='spinFace'><i class='spinShine'></i></div><div class='spinFace spinBack'>"+playerBack(c.els)+"<i class='spinShine'></i></div></div>";
 face.replaceWith(stage);
 const body=stage.firstElementChild,[front,back]=body.children;
 front.prepend(face);
 back.querySelector("svg")?.setAttribute("preserveAspectRatio","none");
 stage.insertAdjacentHTML("afterend","<p class='spinHint'>Fais glisser pour tourner la carte</p>");
 $("ov").className="spin279";
 const spin=spinDrag(stage,body,{alive:()=>stage.isConnected&&$("ov").style.display!=="none"});
 stage.onclick=()=>{if(!spin.dragged())closeZoom()};
 body.onkeydown=e=>{if(spin.key(e.key))e.preventDefault()}
}
// Rotation au doigt, commune à la Bibliothèque et à la carte gagnée.
// zone reçoit le doigt, body tourne et contient le recto puis le verso.
function spinDrag(zone,body,{alive,ready=()=>true}){
 const [front,back]=body.children;
 let angle=0,speed=0,target=0,frame=0,drag=null,moved=false;
 // Une seule face est affichée à la fois : l'échange se fait quand la carte est de profil.
 function paint(){
  const rad=angle*Math.PI/180,recto=Math.cos(rad)>=0;
  body.style.transform="rotateY("+angle+"deg)";
  front.style.visibility=recto?"inherit":"hidden";
  back.style.visibility=recto?"hidden":"inherit";
  const side=Math.sin(rad)*(recto?1:-1);
  body.style.setProperty("--glint",50-side*75+"%");
  body.style.setProperty("--shine",Math.min(1,Math.abs(side)*1.8))
 }
 function settle(){
  cancelAnimationFrame(frame);
  if(!motion204()){angle=target;speed=0;paint();return}
  let last=performance.now();
  const step=now=>{
   if(!alive())return;
   // Pas fixes : même mouvement à 60 et à 120 images par seconde.
   for(let left=Math.min(.05,Math.max(0,now-last)/1000);left>0;left-=.004){
    const dt=Math.min(.004,left);
    speed+=(-60*(angle-target)-14*speed)*dt;angle+=speed*dt
   }
   last=now;
   if(Math.abs(angle-target)<.1&&Math.abs(speed)<2){angle=target;speed=0;paint();return}
   paint();frame=requestAnimationFrame(step)
  };
  frame=requestAnimationFrame(step)
 }
 zone.onpointerdown=e=>{
  if(drag)return;
  // Toucher une carte lancée l'arrête, sans la fermer.
  moved=Math.abs(angle-target)>8;
  cancelAnimationFrame(frame);
  zone.setPointerCapture(e.pointerId);
  drag={id:e.pointerId,x:e.clientX,start:e.clientX,time:e.timeStamp};speed=0
 };
 zone.onpointermove=e=>{
  if(!drag||e.pointerId!==drag.id)return;
  if(Math.abs(e.clientX-drag.start)>8)moved=true;
  if(!ready()){drag.x=e.clientX;drag.time=e.timeStamp;return}
  const turn=(e.clientX-drag.x)*.8,dt=Math.max(1,e.timeStamp-drag.time)/1000;
  angle+=turn;speed=speed*.6+turn/dt*.4;
  drag.x=e.clientX;drag.time=e.timeStamp;paint()
 };
 const release=e=>{
  if(!drag||e.pointerId!==drag.id)return;
  // Un doigt immobile avant de lâcher ne donne pas d'élan.
  if(e.type==="pointercancel"||e.timeStamp-drag.time>90)speed=0;
  speed=Math.max(-2200,Math.min(2200,speed));
  drag=null;target=Math.round((angle+speed*.3)/180)*180;settle()
 };
 zone.onpointerup=zone.onpointercancel=release;
 paint();
 return {
  // Un glissement ne compte pas comme un toucher.
  dragged(){const was=moved;moved=false;return was},
  key(name){
   const way={ArrowLeft:-180,ArrowRight:180}[name];
   if(!way||!ready())return false;
   target+=way;settle();return true
  }
 }
}
function closeZoom(){$("ov").style.display="none";$("ov").classList.remove("spin279")}
function fixOrd(){const o=SV.ord;if(o.length<2||o.slice(0,-1).every(e=>(SV.ex[e]||0)>=9))return false;const k=o.reduce((a,e)=>(SV.ex[e]||0)>(SV.ex[a]||0)?e:a,o[0]);o.forEach(e=>{if(e!=k){SV.ex[e]=0;if(SV.adk)delete SV.adk[e]}});SV.ord=[k];if(H.me!=k)H.me=k;H.mi=null;return true}
function wipeSV(logout=false,fromServer=false){
 if(!logout&&!fromServer&&!localWrite("rewind",Math.max(Date.now(),rewindStamp()+1))){
  H.msg="Stockage indisponible. Réinitialisation annulée.";return false
 }
 port3DMemo=null;SV.avatar=null;if(!logout){localWrite("avatar",null);localWrite("mate",null);localWrite("pro215",null)}SV.mate="";H.powerPath=null;H.fkq=null;if(!logout)LANDS.forEach(e=>localWrite("power-"+e,null));H.helpElement=null;H.helpAnswered=false;if(!logout){localWrite("helpChoice",null);localWrite("lessons",null);forgetFight()}if(G){G.over=true;endBlock(null);G=null;clearTimeout(AE);clearTimeout(AA)}unread.clear();if(!logout)saveUnread();H.sgS=0;H.out=H.town=0;cityMemory=null;H.helpNext=null;H.quarry=0;SV.st=0;SV.cr=0;SV.pr=0;SV.ct=0;SV.q={};try{gameStore.removeItem("elq");gameStore.removeItem("elcr");gameStore.removeItem("elpr");gameStore.removeItem("elct");gameStore.removeItem("elst")}catch(x){}LANDS.forEach(e=>SV.ex[e]=0);SV.ord=[];SV.fu=0;SV.sn=new Set();SV.adk={};SV.ms=0;try{gameStore.removeItem("elms")}catch(e){}saveXp(false);saveSV(!fromServer);H.reset=false;M.sel=[];M.dk=null;H.me=null;H.mi=null;try{gameStore.removeItem("ellv");gameStore.removeItem("elnt")}catch(e){}SV.nt=0;return true}
function loginGate(){const rr=H.gate==1;H.gate=1;$("ovb").classList.toggle("gq",rr);$("ov").className="intro";$("ovb").innerHTML="<h2>"+tr(AC?"Mon compte":"Retrouver ma progression")+"</h2>"+(AC?"":"<p>Connecte-toi ou crée un compte pour sauvegarder ta progression.</p>")+"<div class='gpn'>"+accPanel().replace("<div class='pn'>","<div>")+"</div><p class='bt'><button class='g' data-a='back204'>"+tr("Retour à l’accueil")+"</button></p>";if(H.busy)$("ovb").querySelectorAll("button,input").forEach(el=>el.disabled=true);$("ov").style.display="flex"}
async function loadProfile(){
 const owner=AC.id;
 const r=await sb("/rest/v1/profiles?id=eq."+encodeURIComponent(owner)+"&select=xp,pseudo,ex",{cache:"no-store"},AC.tok);
 if(AC?.id!==owner)throw Error("Compte modifié.");
 if(!Array.isArray(r)||r.length>1||r.length===1&&!r[0]||r[0]&&(!r[0].ex&&r[0].xp>0||r[0].ex!=null&&(typeof r[0].ex!="object"||Array.isArray(r[0].ex))))throw Error("Profil incomplet, synchronisation suspendue.");
 const version=r[0]?.ex?._rev??null;
 if(version!==null&&(!Number.isSafeInteger(version)||version<0||version>=Number.MAX_SAFE_INTEGER))throw Error("Version de profil invalide.");
 profileExists=!!r[0];revision=version;
 if(r[0]){if(r[0].pseudo&&!AC.pseudo)AC.pseudo=r[0].pseudo;saveAc();const x=r[0].ex;if(x&&typeof x=="object"){
 const remote=Number(x._rewind??0);
 if(!Number.isSafeInteger(remote)||remote<0)throw Error("Historique de sauvegarde invalide.");
 if(remote<rewindStamp())return;
 if(remote>rewindStamp()){
  if(!Array.isArray(x._o)||!Array.isArray(x._s)||!localWrite("rewind",remote))throw Error("Retour au carrefour non synchronisé.");
  clearLaterPaths();wipeSV(false,true);
  H.me=x._o[0]||null;H.el=H.me;localWrite("pro215",null)
 }
 if(Array.isArray(x._pro215))localWrite("pro215",LANDS.filter(e=>x._pro215.includes(e)||seenProspector215(e)));
 if(x._avatar==="f"||x._avatar==="m"){SV.avatar=x._avatar;localWrite("avatar",SV.avatar)}
 LANDS.forEach(e=>{{let v=+x[e]||0;if(x._v!=2&&v>1)v++;if(v<=19)SV.ex[e]=Math.max(SV.ex[e]||0,v)}});if(Array.isArray(x._o))x._o.forEach(e=>{if(LANDS.includes(e)&&!SV.ord.includes(e))SV.ord.push(e)});if(x._f)SV.fu=1;
 for(const k of ["cr","pr","ct"])if(x["_"+k]===1){SV[k]=1;try{gameStore.setItem("el"+k,"1")}catch(e){}}
 SV.st=Math.max(SV.st||0,Math.min(7,+x._st||0));if(typeof x._mate==="string"&&x._mate&&!SV.mate){SV.mate=x._mate.slice(0,16);localWrite("mate",SV.mate)}try{gameStore.setItem("elst",SV.st)}catch(e){}
 const quests=cleanQuests(x._q);
 for(const e in quests)SV.q[e]=Math.max(SV.q[e]||0,quests[e]);
 try{gameStore.setItem("elq",JSON.stringify(SV.q))}catch(e){}
 if(Array.isArray(x._a?.terrainSeen)){
  SV.adk.terrainSeen=Object.keys(DL).filter(k=>SV.adk.terrainSeen?.includes(k)||x._a.terrainSeen.includes(k))
 }
 for(const region of [x._a?.region,...Object.values(x._a?.regions||{})]){
  if(!islePairs().includes(region?.pair)||!Number.isInteger(region.step)||region.step<0||region.step>9)continue;
  const cur=regionOf(region.pair);
  if(region.step>cur.step||region.step===cur.step&&region.stamp>(cur.stamp||0))setRegion(region.pair,region)
 }
 if(Array.isArray(x._a?.isle?.walk)&&(x._a.isle.stamp||0)>(SV.adk.isle?.stamp||0))SV.adk.isle=x._a.isle;
 if(+x._m){SV.ms=+x._m;try{gameStore.setItem("elms",SV.ms)}catch(e){}}if(Array.isArray(x._s))x._s.forEach(i=>SV.sn.add(M3(i)));if(x._a&&typeof x._a=="object")for(const e in x._a)if(LANDS.includes(e)&&!SV.adk[e]&&x._a[e]&&typeof x._a[e]=="object")SV.adk[e]=x._a[e].cnt?{els:x._a[e].els,cnt:M3c(x._a[e].cnt)}:M3c(x._a[e]);fixOrd();try{gameStore.setItem("eladk",JSON.stringify(SV.adk));gameStore.setItem("elord",JSON.stringify(SV.ord));gameStore.setItem("elfu",SV.fu?"1":"0")}catch(e){}saveSn()}saveXp(false)}}
async function auth(mode){if(H.busy)return;const em=$("acm").value.trim(),pw=$("acp").value,ps=(($("acn")||{}).value||"").trim();H.em=em;if(!em||pw.length<6){H.msg=tr("E-mail et mot de passe (6 caractères min.) requis.");homeR();if(H.gate)loginGate();return}
 let go=false;H.busy=true;H.msg=tr("Connexion…");homeR();if(H.gate)loginGate();
 try{const j=mode=="up"?await sb("/auth/v1/signup",{method:"POST",body:JSON.stringify({email:em,password:pw,data:{pseudo:ps}})}):await sb("/auth/v1/token?grant_type=password",{method:"POST",body:JSON.stringify({email:em,password:pw})});
  if(!j.access_token)H.msg=tr("Compte créé. Confirme ton e-mail puis connecte-toi.");else{setSess(j,ps);loadedProfile=null;loadUnread();openAccountDecks();await pull();if(!G)restoreFight();else if(!G.over){checkpoint();if(!localError)try{gameStore.removeItem("elementia202:duel:guest")}catch(e){}};H.msg=tr("Connecté. Progression synchronisée.");if(mode=="up")go=true}}
 catch(e){H.msg=tr("Erreur : {0}",e.message)+(/fetch|network/i.test(e.message)?" "+tr("(connexion bloquée ou hors ligne)"):"")}
 H.busy=false;if(H.gate&&AC&&syncState=="À synchroniser"){loginGate();return}if(H.gate){if(AC){H.gate=0;$("ovb").classList.remove("gq");H.msg="";$("ov").style.display="none";$("ov").className="";homeR();if(!SV.ord.length&&!G)tutIntro(0)}else loginGate();return}homeR();if(go&&!SV.ord.length)tutIntro(0)}
// Le lien reçu par e-mail revient ici avec un jeton temporaire dans l’adresse.
let recoverToken=null;
async function forgotPassword(){
 if(H.busy)return;
 const em=$("acm").value.trim();H.em=em;
 if(!/^\S+@\S+$/.test(em)){H.msg="Écris d’abord ton e-mail, puis touche à nouveau ce bouton.";loginGate();return}
 H.busy=true;H.msg="Envoi de l’e-mail…";loginGate();
 try{
  await sb("/auth/v1/recover?redirect_to="+encodeURIComponent(location.origin+location.pathname.replace(/index\.html$/,"")),{method:"POST",body:JSON.stringify({email:em})});
  H.msg="Si un compte existe avec cet e-mail, tu vas recevoir un lien pour choisir un nouveau mot de passe. Regarde aussi dans les indésirables."
 }catch(e){H.msg=recoverError(e)}
 H.busy=false;loginGate()
}
function recoverError(e){
 const m=e.message||"";
 if(/rate limit|security purposes|too many/i.test(m))return "Trop de demandes. Attends quelques minutes avant de réessayer.";
 if(/different from the old/i.test(m))return "Choisis un mot de passe différent de l’ancien.";
 if(/expired|invalid|jwt|session/i.test(m))return "Ce lien n’est plus valable. Demande un nouvel e-mail.";
 if(/fetch|network|load failed/i.test(m))return "Connexion impossible. Vérifie ta connexion Internet.";
 return "Erreur : "+m
}
function recoverPanel(){
 $("ovb").classList.toggle("gq",!!H.msg);
 $("ov").className="intro";
 $("ovb").innerHTML="<h2>Nouveau mot de passe</h2><p>Choisis un nouveau mot de passe pour ton compte.</p><div class='gpn'><div><input id='rcp' type='password' autocomplete='new-password' placeholder='Nouveau mot de passe'><input id='rcq' type='password' autocomplete='new-password' placeholder='Confirme le mot de passe'><p class='bt'><button data-a='lrecover'>Enregistrer</button><button class='g' data-a='lrecno'>Annuler</button></p>"+(H.msg?"<small role='status'>"+esc(H.msg)+"</small>":"")+"</div></div>";
 if(H.busy)$("ovb").querySelectorAll("button,input").forEach(el=>el.disabled=true);
 $("ov").style.display="flex"
}
async function savePassword(){
 if(H.busy||!recoverToken)return;
 const pw=$("rcp").value;
 if(pw.length<6||pw!==$("rcq").value){H.msg=pw.length<6?"6 caractères minimum.":"Les deux mots de passe sont différents.";recoverPanel();return}
 H.busy=true;H.msg="Enregistrement…";recoverPanel();
 try{
  const u=await sb("/auth/v1/user",{method:"PUT",body:JSON.stringify({password:pw})},recoverToken);
  recoverToken=null;H.em=u.email||H.em;H.busy=false;
  H.msg="Mot de passe changé. "+(AC?"":"Tu peux te connecter ici ou dans l’app sur ton écran d’accueil.");loginGate()
 }catch(e){
  H.busy=false;H.msg=recoverError(e);
  if(/expired|invalid|jwt|session/i.test(e.message)&&!/password/i.test(e.message)){recoverToken=null;loginGate()}else recoverPanel()
 }
}
function openRecovery(){
 const q=new URLSearchParams(location.hash.slice(1)),failed=q.get("error_code")||q.get("error");
 if(!failed&&q.get("type")!=="recovery")return;
 history.replaceState(null,"",location.pathname+location.search);
 if(title204.close)title204.close();else title204.removeAttribute("open");
 if(!failed&&q.get("access_token")){recoverToken=q.get("access_token");H.msg="";recoverPanel()}
 else{H.msg="Ce lien n’est plus valable. Demande un nouvel e-mail.";loginGate()}
}
function accPanel(){let h="<div class='pn'><h3>"+tr("Compte")+"</h3>";
 if(AC)h+=syncLabel()+"<small>"+tr("Connecté : {0}",esc(AC.pseudo||AC.email))+"</small><p class='bt'><button class='g' data-a='lout'>"+tr("Se déconnecter")+"</button><button data-a='sync'>"+tr("Synchroniser")+"</button></p>";
 else h+="<small>"+tr("Crée un compte pour sauvegarder ta progression sur tous tes appareils.")+"</small><input id='acn' autocomplete='nickname' placeholder='"+esc(tr("Pseudo (à la création)"))+"'><input id='acm' type='email' autocomplete='email' value='"+esc(H.em)+"' placeholder='"+esc(tr("E-mail"))+"'><input id='acp' type='password' autocomplete='current-password' placeholder='"+esc(tr("Mot de passe"))+"'><p class='bt'><button data-a='lin'>"+tr("Se connecter")+"</button><button class='g' data-a='lup'>"+tr("Créer un compte")+"</button></p><p class='bt'><button class='g' data-a='lforgot'>"+tr("Mot de passe oublié ?")+"</button></p>";
 if(H.msg)h+="<small>"+esc(H.msg)+"</small>";return h+"</div>"}
const saveXp=(send=true)=>{SV.xp=Object.values(SV.ex).reduce((a,b)=>a+b,0);try{gameStore.setItem("elx",SV.xp);gameStore.setItem("elxm",JSON.stringify(SV.ex))}catch(e){}if(send)push()};
const lvAt=x=>{x=Math.min(19,x||0);return x<3?1:x<9?2+((x-3)>>1):Math.min(10,5+((x-9)>>1))},elv=e=>lvAt(SV.ex[e]),isBoss=i=>i>=2&&i%2==0,bossK=i=>(i-2)/2,chOf=i=>i<3?1:i<9?2:3,CHO=[0,0,3,9],CHN=[0,3,6,10],elW=e=>ADV[e],elS=e=>Object.keys(ADV).find(k=>ADV[k]==e),elN=e=>LANDS.find(x=>x!=e&&x!=ADV[e]&&x!=elS(e)),oppEl=(e,i)=>i==0&&e==SV.ord[2]?elW(e):e,BN={feu:["Cendrelle","Pyros","Magmar","Dragon-Roi","Salamandre","Brasier","Ignis","Phénix","Seigneur des flammes"],eau:["Marée","Maëlstrom","Abyssia","Léviathan","Ondine","Kraken","Néréide","Hydre","Reine des marées"],terre:["Rocaille","Granitor","Gaïa-Mère","Titan ancien","Golem","Basalte","Gargouille","Béhémoth","Cœur de la montagne"],air:["Zéphyr","Éole","Cyclona","Roc suprême","Sylphe","Harpie","Griffon","Oiseau-tonnerre","Souverain des vents"]},BH=[20,26,28,28,32,34,36,38,40];
const bossN=(e,k)=>"👹 "+tr(BN[e][k]),rewOf=(e,k)=>{const id=Object.keys(LK).filter(i=>i.split(":")[1]==e&&LK[i]==k+2)[0];return"🏆 "+tr("Niveau {0}",k+2)+(id?" · 🔓 "+tr(cardById(id).name):"")+(k==3?" · 🔓 "+tr("Tempête"):"")+(k==0?" · 🔓 "+tr("Mur"):"")+(k==8?" · 🔓 "+tr("Dragon"):"")};
const LK={"s:feu:inc":8,"s:eau:tsu":8,"s:terre:sei":8,"s:air:cyc":8};
SV.q=(()=>{try{return cleanQuests(JSON.parse(gameStore.getItem("elq")))}catch(e){return {}}})();SV.st=(()=>{try{return Math.min(7,+gameStore.getItem("elst")||0)}catch(e){return 0}})();SV.cr=(()=>{try{return gameStore.getItem("elcr")=="1"?1:0}catch(e){return 0}})();SV.ct=(()=>{try{return gameStore.getItem("elct")=="1"?1:0}catch(e){return 0}})();SV.pr=(()=>{try{return gameStore.getItem("elpr")=="1"?1:0}catch(e){return 0}})();const crW=x=>x==SV.ord[0]&&!(SV.ex[x]||0)&&(!SV.cr||!SV.pr),VIL={air:"Brisevent",eau:"Port-Écume",terre:"Rochemine",feu:"Braiseval"},introDk=e=>{const c={["l:"+e]:4};if(e!=="eau"||SV.st||SV.cr)c["n:sag"]=1;if(SV.pr)c["n:pro"]=1;if(SV.cr)c["n:cri"]=1;return c};
const LSP={feu:["bdf","fou","nue"],eau:["mar","sou","plu"],terre:["ebo","car","mur"],air:["ven","bou","cou"]},svI=e=>"s:"+e+":sv"+e[0],RW=e=>{const A="s:"+e+":"+LSP[e][0],S=svI(e);return["n:pes",A,"n:ele",S,"n:esp","s:"+e+":"+LSP[e][1],"n:col","s:"+e+":"+LSP[e][2],"n:tmp"]},newC=(e,i)=>i>=1&&i<=9?RW(e)[i-1]:null,cpM=n=>n=="n:drg"?1:2,
 // Les neutres du premier parcours restent disponibles sur les trois branches du carrefour.
 second207=e=>!!e&&e===SV.ord[1],
 enemyHP207=(e,i)=>second207(e)?([13,15,16,16,17,17,18,18,19,19,20,20,21,22,23,24,25,27,30][i]||20):(EHP[i]||20),
 deckAt=(e,i)=>{
 if(second207(e)&&i<9){
  const c=deckAt(e,9);
  for(let j=1;j<=8;j++){
   const id=newC(e,j);
   if(j>=i&&id.startsWith("s:")){delete c[id];c["l:"+e]--}
  }
  return c
 }
 if(i===0&&e===SV.ord[0])return {["l:"+e]:5,"n:pro":1,"n:sag":1,"n:cri":2,"n:pel":2};const L="l:"+e,c={"n:pro":2,"n:sag":2,"n:cri":2,"n:pel":2,[L]:7};for(let j=1;j<Math.min(i,9);j++){const n=newC(e,j);c[n]=(c[n]||0)+2;c[L]++}if(i>=9)c[L]+=40-dkN(c);return c},
 // Départ Eau : Pluie s'apprend à l'académie avant le premier duel, au lieu du neuvième.
 rainEarly=e=>e==="eau"&&SV.ord[0]===e&&SV.st>2,
 prizeC=(e,i)=>{const id=newC(e,i);return id==="s:eau:plu"&&rainEarly(e)?null:id},
 heroDeckAt=(e,i)=>{const c=deckAt(e,i);if(i<9&&rainEarly(e)&&!c["s:eau:plu"]){c["s:eau:plu"]=2;c["l:eau"]++}return c},
 compF=e=>(SV.ex[e]||0)>=10,dkN=c=>Object.values(c).reduce((a,b)=>a+b,0),
 EHP=[1,1,5,4,6,7,9,10,12,13,15,16,18,19,21,22,24,25,30],oppAt=(e,i,route=e)=>{
  const c=deckAt(e,i),n=newC(e,i);
  if(n)c[n]=Math.min(cpM(n),(c[n]||0)+(isBoss(i)?2:1));
  // Le premier adversaire du troisième parcours peut jouer un autre élément.
  if(SV.ord.indexOf(route)>0&&chOf(i)===1){
   // Conserver la taille du deck, ses énergies et au moins un exemplaire de chaque sort.
   if(c["n:col"]>1)c["n:sag"]+=c["n:col"]-1;
   if(!c["n:col"])c[c["n:sag"]>1?"n:sag":"n:cri"]--;
   c["n:col"]=1
  }
  return c
 },
 mpInf=(e,i,bs,t0)=>{if(t0&&e==SV.ord[0])return quarryText(e);const n=prizeC(e,i),nm=n?tr(cardById(n).name):"";let s=(t0?tr("Affronte l’élément que le tien domine et découvre l’avantage élémentaire.")+"<br>":"")+tr(bs?"PV du boss : {0}":"PV de l’adversaire : {0}",enemyHP207(e,i));if(n&&!(second207(e)&&n.startsWith("n:")&&i<9))s+=" · "+tr("Carte à apprendre : {0}",nm)+(n=="n:tmp"?" · "+tr("ouvre « Mon deck »"):"");if(!compF(e))s+="<br>"+tr("Ton deck : {0} cartes",dkN(heroDeckAt(e,i)));return s};
const fpOk=()=>SV.ord.some(e=>(SV.ex[e]||0)>=9),deckOk=els=>els.every(e=>(SV.ex[e]||0)>=9)&&(els.length<2||SV.ord.length!==2||hasFusionDeck());
const quarryText=e=>e==="eau"&&SV.mate?esc(SV.mate)+" <br>« Un Petit élémentaire bloque l’entrée ! Je surveille le chemin. Tu t’occupes de lui ? »":tr(e==="eau"?"Un Petit élémentaire bloque l’entrée de la carrière. Chasse-le pour que le chantier reprenne.":"Un Petit élémentaire bloque l’entrée de la carrière. Chasse-le pour permettre au prospecteur de continuer son chemin.");
const M3=id=>/^c:\w+:1$/.test(id)?"n:esp":/^c:\w+:0$/.test(id)?"n:pes":/^c:\w+:2$/.test(id)||/^dr:/.test(id)?"n:drg":id,M3s=id=>/^c:\w+:2$/.test(id)?"fm:drg:"+id.split(":")[1]:/^dr:/.test(id)?"fm:drg:"+id.slice(3):M3(id),M3c=c=>{const n={};let t0=0;for(const id in c){t0+=c[id];const k=M3(id),cd=cardById(k);if(!cd)continue;n[k]=Math.min((n[k]||0)+c[id],k[0]=="l"?99:rarOf(cd)>=4?1:2)}const ls=Object.keys(n).filter(k=>k[0]=="l");let t=Object.values(n).reduce((a,b)=>a+b,0),q=0;while(ls.length&&t<Math.min(40,t0)){n[ls[q++%ls.length]]++;t++}return n};
const saveSn=()=>{try{gameStore.setItem("elsn",JSON.stringify([...SV.sn]))}catch(e){}};
const saveSV=(send=true)=>{try{gameStore.setItem("elord",JSON.stringify(SV.ord));gameStore.setItem("eladk",JSON.stringify(SV.adk||{}));gameStore.setItem("elfu",SV.fu?"1":"0");gameStore.setItem("elq",JSON.stringify(SV.q))}catch(e){}saveSn();if(send)push()};
const FMS=t=>["fm:pes:"+t,"fm:pel:"+t,"ty:"+t,"fm:esp:"+t,"fm:col:"+t,"fm:tmp:"+t,"fm:mrl:"+t,"fm:drg:"+t];
const ALLIDS=()=>{const a=[];LANDS.forEach(e=>{a.push(...FMS(e));SP[e].forEach(r=>a.push("s:"+e+":"+r[0]));a.push("l:"+e)});NEU.forEach(x=>a.push("n:"+x[0]));Object.keys(CB).forEach(k=>{Object.keys(TYP).filter(t=>TYP[t].k==k).forEach(t=>a.push(...FMS(t)));a.push("hs:"+k,"dl:"+k)});return a};
const ELD={feu:"Attaque rapide et dégâts directs.",eau:"Soins et résistance.",terre:"Créatures robustes et protection.",air:"Agilité, pioche et renvoi en main."};
// Les cartes prêtées par le professeur ne comptent pas dans la collection.
function disc(){if(!G||G.prof)return;let n=0;const add=id=>{if(id&&!SV.sn.has(id)){discover(id);n++}};G.p[0].hand.forEach(c=>add(c.cid));
 G.p.forEach((p,i)=>{if(i===1&&G.map?.region)return;p.board.forEach(b=>{(b.src||[]).forEach(x=>add(x.cid));if(b.ty){const sid=((b.src||[])[0]||{}).id;add(sid&&sid!="ele"&&MST[sid]?"fm:"+sid+":"+b.ty:"ty:"+b.ty)}});p.disc.forEach(c=>{add(c.cid);if(c.ty&&c.id=="tmp")add("fm:tmp:"+c.ty)});const gs={};p.lands.forEach(l=>{add("l:"+l.el);if(l.g)(gs[l.g]=gs[l.g]||[]).push(l.el)});Object.values(gs).forEach(x=>{if(x.length==2)add("dl:"+key(x[0],x[1]))})});
 if(n){saveSn();if(AC){clearTimeout(syncDiscoveries);syncDiscoveries=setTimeout(()=>push(),1200)}}}
const lkOf=id=>{if(id=="n:tmp")return fpOk()?0:5;if(id=="n:drg")return SV.ord.some(e=>elv(e)>=10)?0:10;if(id=="n:mrl")return SV.ord.some(e=>elv(e)>=2)?0:2;if(id.slice(0,3)=="dr:"){const T=TYP[id.slice(3)];return T&&T.els.every(e=>elv(e)>=10)?0:10}const m=LK[id];return m&&elv(id.split(":")[1])<m?m:0},elOk=els=>els.length<2||els.every(e=>elv(e)>=5);
function elBars(els){return"<div class='ebs'>"+els.map(e=>{const L=elv(e),x=SV.ex[e]||0,d=x<9?x/9*8:Math.min(8,(x-9)/10*8);return"<div class='eb' style='--c:"+EL[e][2]+"'><span class='ei'>"+EL[e][1]+"</span><div class='er'><b>"+tr("Niv. {0}",L)+"</b><i><b style='width:"+Math.round(d/8*100)+"%'></b></i></div></div>"}).join("")+"</div>"}
const FUSN={"air+eau":"Élémentaire de glace","eau+feu":"Élémentaire de vapeur","feu+terre":"Élémentaire de lave","air+feu":"Élémentaire de foudre","eau+terre":"Élémentaire de bois","air+terre":"Élémentaire de sable"};
const DL={"air+eau":["Glacier","🧊"],"eau+feu":["Geyser","♨️"],"feu+terre":["Volcan","🌋"],"air+feu":["Nuage","⛈️"],"eau+terre":["Forêt","🌲"],"air+terre":["Désert","🏜️"]};
const glacierArts=["b","c","e"];
function glacierClass(c){
 if(!c.land||!c.dbl||c.els?.slice().sort().join("+")!=="air+eau")return "";
 // Collection and older saves without a recorded draw use a stable cover.
 return " glacier267 ice267-"+(glacierArts.includes(c.glacierArt)?c.glacierArt:"e")
}
const landCard=(p,ix)=>{const l=p.lands[ix];if(!l)return null;if(l.g){const m=p.lands.filter(x=>x.g==l.g),d=DL[m.map(x=>x.el).sort().join("+")];return{name:d[0],els:m.map(x=>x.el),land:1,dbl:1,ico:d[1],rar:0,glacierArt:l.glacierArt,tapped:m.every(x=>x.t)}}return{name:LN[l.el],els:[l.el],land:1,rar:0,tapped:!!l.t}};
// Paiement immédiat. La pulsation visuelle survit aux rendus successifs du plateau.
const energyFlashes=new WeakMap();
function spendEnergy(l){
 if(!l.t)energyFlashes.set(l,null);
 l.t=true;
}
const SPEND_MS=2000;
const spendTint={feu:"#ff4810",terre:"#ffad12",eau:"#008aff",air:"#ffffff"};
function settleEnergy(){
 document.querySelectorAll(".lstack.paid203").forEach(stack=>{
  const colors=stack.dataset.lit.split(" ");
  let remaining=colors.length;
  for(const el of colors){
   const delay=Math.max(0,Number(stack.dataset["until"+el])-Date.now());
   setTimeout(()=>{
    if(!stack.isConnected)return;
    stack.dataset.lit=stack.dataset.lit.split(" ").filter(e=>e!==el).join(" ");
    if(!--remaining)stack.classList.remove("paid203")
   },delay)
  }
 })
}
function spentStyle(p,stack){
 const now=Date.now(),ages=new Map();
 for(const group of stack)for(const ix of group.ixs){
  const land=p.lands[ix];
  if(!land.t||!energyFlashes.has(land))continue;
  if(energyFlashes.get(land)===null)energyFlashes.set(land,now);
  const age=Math.max(0,now-energyFlashes.get(land));
  if(age>=SPEND_MS)energyFlashes.delete(land);
  else ages.set(land.el,Math.min(ages.get(land.el)??SPEND_MS,age));
 }
 if(!ages.size)return "'";
 // Un terrain de fusion s’allume en entier, même si une seule de ses énergies part.
 const quick=ages.size===1&&ages.has("eau")?" quick":"";
 if(stack[0].k.startsWith("d:")){
  const age=Math.min(...ages.values());
  for(const ix of stack[0].ixs)ages.set(p.lands[ix].el,age);
 }
 const colors=[...ages.keys()];

 const times=colors.map(e=>"data-until"+e+"='"+(now+SPEND_MS-ages.get(e))+"'").join(" ");
 return " paid203"+quick+"' data-lit='"+colors.join(" ")+"' "+times+" style='--spend-time:"+SPEND_MS+"ms;"+colors.map(e=>"--delay-"+e+":-"+ages.get(e)+"ms").join(";")+"'";

}
const lh=(p,pi)=>{const U=[];p.lands.forEach((l,ix)=>{if(l.g){const m=p.lands.filter(x=>x.g==l.g);if(m[0]!==l)return;U.push({ix,k:"d:"+m.map(x=>x.el).sort().join("+"),f:m.some(x=>!x.t)?1:0,ixs:m.map(x=>p.lands.indexOf(x))})}else U.push({ix,k:"s:"+l.el,f:l.t?0:1,ixs:[ix]})});
 const cls=k=>"ld le-"+k.replace(/[:+]/g,"-"),S=[];
 U.forEach(u=>{if(S.length<5){S.push([u]);return}let b=null;S.forEach(s=>{if(s[0].k==u.k&&(!b||s.length<b.length))b=s});if(b){b.push(u);return}
  const byK={};S.forEach((s,j)=>{(byK[s[0].k]=byK[s[0].k]||[]).push(j)});let mk=null;for(const k in byK)if(byK[k].length>1&&(!mk||byK[k].length>byK[mk].length))mk=k;
  if(mk){const js=byK[mk],fr=js[js.length-1];let to=null;js.forEach(j=>{if(j!=fr&&(to==null||S[j].length<S[to].length))to=j});S[to].push(...S[fr]);S[fr]=[u]}else S.push([u])});
 return S.map(s=>{const n=s.length,f=s.reduce((a,u)=>a+u.f,0),top=s.find(u=>u.f)||s[0],c=landCard(p,top.ix),te=f?n-f:n-1;let ed="";for(let j=Math.min(n-1,3);j>=1;j--)ed+="<i class='edg"+(j<=te?" t":"")+"' style='--k:"+j+";--c:"+col(c)+"'></i>";
  return"<div class='lstack"+(n>1?" m":"")+spentStyle(p,s)+" data-ixs=',"+s.flatMap(u=>u.ixs).join(",")+",'>"+ed+cardH(c,"l"+pi+"_"+top.ix,cls(top.k)+(f?"":" t"))+(n>1?"<span class='lstk'>×"+n+"</span>":"")+"</div>"}).join("")};
function landInfo(pi,ix){const p=G.p[pi],l=p.lands[ix];if(!l)return;let t,b;
 if(l.g){const m=p.lands.filter(x=>x.g==l.g),d=DL[m.map(x=>x.el).sort().join("+")];t=d[1]+" "+tr(d[0])+" · Terrain";b=tr("Donne chaque tour 1 énergie {0} + 1 énergie {1}.",EL[m[0].el][1]+" "+tr(EL[m[0].el][0]).toLowerCase(),EL[m[1].el][1]+" "+tr(EL[m[1].el][0]).toLowerCase())}
 else{t=EL[l.el][1]+" "+tr(LN[l.el]);b=tr("Donne chaque tour 1 énergie {0}.",EL[l.el][1]+" "+tr(EL[l.el][0]).toLowerCase())}b+=" "+tr("Recyclage : dès que tu as 5 énergies en jeu, tu peux défausser une énergie de ta main au lieu de la jouer pour piocher 1 carte.");
 $("ov").className="";$("ovb").innerHTML="<h2>"+t+"</h2><p>"+(pi?tr("Terrain de l’adversaire.")+" ":"")+b+"</p><p class='bt'><button data-a='resume'>"+tr("Fermer")+"</button></p>";$("ov").style.display="flex"}
const barH=()=>"";
const lvCard=()=>H.tab=="play"&&SV.ord.length?"<div class='pn pb'>"+elBars(SV.ord)+"</div>":"";
// Périmètre jouable pendant la construction des routes d’Avva.
const PORT_ONLY=document.documentElement?.dataset?.world==="port";
const cdOk=()=>!!SV.ord.length&&((SV.ex[SV.ord[0]]||0)>=1||(PORT_ONLY&&SV.ord[0]==="eau"&&SV.st>=2.5));
const TABS=[["map","🗺️","Aventure"],["decks","📚","Mes decks"],["cards","🃏","Bibliothèque"],["set","⚙️","Paramètres"]];
const TUS=[["mull",(g,me,en)=>g.mull,"hand","t","🃏 Ta main de départ","Voici tes 7 premières cartes. Si elle te plaît, garde-la. Sinon, reprends-en une avec une carte de moins. Une bonne main contient 2 à 4 cartes Énergie."],
["land",(g,me,en)=>!g.turn&&!g.mull&&!me.landDone&&me.hand.some(c=>c.land)&&!me.lands.length,"hand","t","⚡ Les énergies","Les cartes Énergie sont ton carburant. Fais glisser une carte Énergie vers le haut (ou touche-la, puis « Poser l’énergie »). Une seule par tour : chacune te donne 1 énergie à chaque tour."],
["cost",(g,me,en)=>!g.turn&&!g.mull&&me.lands.length&&!me.board.length&&me.hand.some(c=>!c.land&&!c.sp&&canPayC(me,c)),"hand","t","💎 Le coût des cartes","Le coût d’invocation figure en haut à gauche des créatures. « 🔥 ① » = 1 énergie de feu + 1 énergie au choix. Dans ta main, les cartes grisées sont trop chères pour ce tour. Fais glisser une créature jouable vers le haut pour l’invoquer. Ton énergie disponible est affichée sous ton nom (💎)."],
["morph",(g,me,en)=>!g.turn&&!g.mull&&me.hand.some(c=>c.mo=="c"&&canPayC(me,c)),"hand","t","🌟 Les élémentaires","Les élémentaires sont neutres (⚪) : ils prennent l’élément de l’énergie que tu dépenses pour eux. Payé en énergie de ton élément, un Élémentaire devient un élémentaire de ton élément, avec son effet."],
["pass",(g,me,en)=>!g.turn&&!g.mull&&me.landDone&&!me.board.length&&!me.hand.some(c=>!c.land&&canPayC(me,c))&&!g.tt.cost,"side","t","⏭️ Pas encore assez d’énergie","Tu ne peux rien jouer pour l’instant, ce n’est pas grave. Quand il n’y a plus rien à faire, ton tour se termine tout seul. Chaque tour, tu auras une énergie de plus à dépenser."],
["stats",(g,me,en)=>!g.turn&&!g.cast&&me.board.length&&!me.board.some(c=>c.can),"pb","b","🐾 Ta première créature","Le premier chiffre est son attaque, le second ses points de vie. Une créature ne peut pas attaquer le tour où elle arrive : elle attaquera au prochain tour."],
["effect",(g,me,en)=>!g.turn&&me.board.some(c=>(c.kw||c.ab&&ABS[c.ab])&&c.ab!="rob"),"pb","b","✨ Les effets","Certaines créatures ont un effet, écrit sur la carte. Touche longuement une carte pour la voir en grand et lire son effet."],
["attack",(g,me,en)=>!g.turn&&!g.cast&&me.board.some(c=>c.can),"pb","b","🗡️ À l’attaque !","Tes créatures prêtes ont un bord vert. Fais-les glisser vers le haut (ou touche-les), puis « Attaquer ». L’adversaire choisit ensuite ses bloqueurs. Quand deux créatures se battent, elles se blessent toutes les deux. Un attaquant non bloqué frappe le héros."],
["block",(g,me,en)=>g.block,"pb","b","🛡️ Bloquer","L’adversaire déclare ses attaquants (bord rouge). Fais glisser une de tes créatures sur l’attaquant qu’elle doit bloquer (ou touche-la, puis l’attaquant). Plusieurs créatures peuvent bloquer le même attaquant : il répartira ses dégâts. Puis « Valider », ou « Ne pas bloquer »."],
["spell",(g,me,en)=>!g.turn&&!g.mull&&me.hand.some(c=>c.sp&&!c.neu&&canPayC(me,c)),"hand","t","✨ Les sorts","Un sort a un effet immédiat. Touche longuement la carte pour le lire. Fais-le glisser vers le haut, ou directement sur sa cible : une confirmation s’affiche."],
["neu",(g,me,en)=>!g.turn&&!g.mull&&me.hand.some(c=>c.neu&&c.sp&&canPayC(me,c)),"hand","t","⚪ Les cartes neutres","Les cartes neutres se paient avec n’importe quelle énergie. Le Parchemin, le Cristal d’appel et le Prospecteur te font piocher des cartes utiles."],
["hurt",(g,me,en)=>g.p.some(p=>p.board.some(c=>c.h<c.mh)),"pb","b","🩸 Points de vie","La barre sous une créature montre ses points de vie restants : verte, puis orange, puis rouge. À 0, la créature rejoint la pile de défausse."],
["recy",(g,me,en)=>!g.turn&&!g.mull&&!me.landDone&&me.lands.length>=5&&me.hand.some(c=>c.land),"hand","t","♻️ Le recyclage","Tu as 5 énergies en jeu. Quand tu poses une énergie, tu peux maintenant la recycler : elle part à la défausse et tu pioches 1 carte. Utile quand tu as déjà assez d’énergie."]];
const TUS2=[...TUS.filter(s=>['mull','toatk','attack','block','hurt'].includes(s[0])),["dland",(g,me,en)=>!g.turn&&!g.mull&&me.hand.some(c=>c.land)&&!me.landDone&&me.lands.length<3,"hand","t","🔀 Deux éléments, un terrain","Pose une énergie de chaque élément : dès que tu as deux énergies d’éléments différents, elles fusionnent en un terrain. Touche un terrain pour voir ce qu’il donne."],["mix",(g,me,en)=>!g.turn&&!g.mull&&new Set(me.lands.filter(l=>!l.t).map(l=>l.el)).size>1&&me.hand.some(c=>c.mo=="c"&&canPayC(me,c)),"hand","t","⚗️ Mélange tes énergies","Joue un Élémentaire en payant avec tes deux énergies… et observe ce qui se passe."],["hyb",(g,me,en)=>me.board.some(c=>c.els.length>1),"pb","b","🌟 Une créature hybride est née !","Chaque mélange donne naissance à un type différent, avec son propre pouvoir. À toi de tous les découvrir."],["hspell",(g,me,en)=>!g.turn&&!g.mull&&me.hand.some(c=>c.hyb&&canPayC(me,c)),"hand","t","✨ Sort hybride","Cette carte n’existe que si tu joues les deux éléments, et ses effets sont plus puissants. Touche-la, puis « Lancer »."],["pass2",(g,me,en)=>!g.turn&&!g.mull&&me.landDone&&!me.board.length&&!me.hand.some(c=>!c.land&&canPayC(me,c)),"side","t","⏭️ Prépare ta fusion","Rien à jouer ce tour ? Passe-le. Il te faut des énergies des deux éléments pour créer un élémentaire hybride : garde tes cartes, tu les joueras plus tard."]];
const TUS0=[["goal",(g,me,en)=>!g.turn&&g.mt==1,"eh","c","🎯 Le but du jeu","En haut, ton adversaire. Fais tomber ses points de vie à 0 pour gagner. Pour cet entraînement, il n’en a que 2."],
["board",(g,me,en)=>!g.turn&&g.mt==1,"board","c","🟫 Le plateau","En haut, le camp de l’adversaire ; en bas, le tien. Chaque camp a une ligne d’énergies (au bord) et une ligne de créatures (vers le centre)."],
["hand",(g,me,en)=>!g.turn&&g.mt==1,"hand","c","🃏 Ta main","Ce sont tes cartes. Touche longuement une carte pour la voir en grand et lire son effet."],
["deck",(g,me,en)=>!g.turn&&g.mt==1,"dkb","c","📚 Ta pioche","Ton deck est posé à côté de tes énergies. Au début de chacun de tes tours, tu pioches 1 carte (sauf au tout premier tour). Le chiffre indique combien il en reste."],
["info",(g,me,en)=>!g.turn&&g.mt==1,"ph","c","📊 Ta barre d’informations","La barre indique tes points de vie. S’ils tombent à 0, tu perds. À côté du symbole de ton élément : l’énergie que tu peux encore dépenser, puis ton total. L’adversaire a la même barre en haut, avec en plus ses cartes en main 🃏 et sa pioche 📚."],
["land",(g,me,en)=>!g.turn&&g.mt==1&&!me.landDone,"hand","c","⚡ Pose une énergie","Fais glisser une carte Énergie vers le haut. Tu peux en poser une seule par tour.","a"],
["mana",(g,me,en)=>!g.turn&&g.mt==1&&me.landDone,"ph","c","💎 Ton énergie","Ta barre affiche 🔥1/1 : tu as 1 énergie de feu à dépenser ce tour. Chaque énergie posée se recharge à chaque tour."],
["play",(g,me,en)=>!g.turn&&g.mt==1&&!me.board.length,"hand","c","🔥 Invoque une créature","Le chiffre en haut à gauche de ta créature indique son coût d’invocation. Le Petit esprit est neutre (⚪) : payé avec 1 énergie de feu, il devient un Petit esprit du feu. Fais-le glisser vers le haut.","a"],
["stats",(g,me,en)=>!g.turn&&g.mt==1&&me.board.length,"pb","t","🐾 Ta créature","Le badge en bas de la carte indique 1/1 : 1 point d’attaque, 1 point de vie. Comme tous les esprits, il t’a fait piocher 1 carte en arrivant. 💤 Ta créature attend ton prochain tour pour attaquer. Elle peut déjà bloquer une attaque."],
["end",(g,me,en)=>!g.turn&&g.mt==1&&me.board.length,"#side [data-a=end]","c","⏭️ Fin du tour","Tu as tout fait pour ce tour. Touche « Fin de tour » : l’adversaire va jouer à son tour.","a"],
["drew",(g,me,en)=>!g.turn&&g.mt==2,"dkb","c","🃏 Tu as pioché","Nouveau tour : tu as pioché 1 carte, ta pioche a diminué de 1. Pendant son tour, l’adversaire a posé une énergie et invoqué un Petit esprit de l’air."],
["land2",(g,me,en)=>!g.turn&&g.mt==2&&!me.landDone,"hand","c","⚡ Une deuxième énergie","Pose une nouvelle énergie : tu en auras 2 à dépenser ce tour.","a"],
["foe",(g,me,en)=>!g.turn&&g.mt==2&&me.landDone&&en.board.length,"eb","l","🛡️ Un bloqueur","Le Petit esprit de l’air adverse peut bloquer ton Petit esprit du feu quand il attaque. Débarrasse-t’en d’abord !"],
["spell",(g,me,en)=>!g.turn&&g.mt==2&&me.landDone&&en.board.length&&me.hand.some(c=>c.id=="bdf"),"hand","l","✨ Lance un sort","La Boule de feu inflige 3 dégâts. Fais-la glisser directement sur le Petit esprit adverse, puis confirme.","a"],
["disc",(g,me,en)=>!g.turn&&g.mt==2&&!en.board.length&&me.disc.length,"piles","c","🗑 La défausse","Ta Boule de feu a servi : elle est dans ta pile de défausse, en bas à droite. Le Petit esprit détruit est parti dans la défausse de l’adversaire."],
["atk",(g,me,en)=>!g.turn&&g.mt==2&&!en.board.length&&!g.atkd&&me.board.some(c=>c.can),"pb","t","🗡️ Attaque le héros","Plus rien ne bloque ! Fais glisser ton Petit esprit vers le haut (ou touche-le), puis « Attaquer ». Une créature non bloquée frappe directement le héros adverse.","a"],
["log",(g,me,en)=>!g.turn&&g.mt==2&&g.atkd,"#eh [data-a=lg]","c","📜 Le journal","Touche 📜 en haut pour revoir toutes les actions de la partie : les tiennes et celles de l’adversaire."],
["end2",(g,me,en)=>!g.turn&&g.mt==2&&g.atkd,"#side [data-a=end]","c","⏭️ Termine ton tour","Touche « Fin de tour ».","a"],
["drew3",(g,me,en)=>!g.turn&&g.mt==3,"eb","l","🛡️ Un nouveau Petit esprit","L’adversaire n’a plus que 1 PV. Il a invoqué un autre Petit esprit pour se protéger."],
["land3",(g,me,en)=>!g.turn&&g.mt==3&&!me.landDone&&me.hand.some(c=>c.land),"hand","c","⚡ Pose une énergie","Comme à chaque tour, commence par poser une énergie.","a"],
["play2",(g,me,en)=>!g.turn&&g.mt==3&&me.board.length<2&&me.hand.some(c=>c.cid=="n:pes"),"hand","c","🔥 Invoque ton deuxième Petit esprit","Il ne pourra attaquer qu’au prochain tour, mais il sera prêt à finir le travail.","a"],
["atk3",(g,me,en)=>!g.turn&&g.mt==3&&!g.atkd&&me.board.some(c=>c.can),"pb","t","🗡️ Attaque avec ton premier Petit esprit","Fais-le glisser vers le haut, puis « Attaquer ». Cette fois, l’adversaire va bloquer avec son Petit esprit.","a"],
["fight",(g,me,en)=>!g.turn&&g.mt==3&&g.atkd&&!g.busy,"piles","c","💥 Le combat","Le Petit esprit de l’air a bloqué : les deux créatures se sont frappées. Ton Petit esprit du feu (1 d’attaque, +1 car le Feu domine l’Air) l’a détruit, mais il a reçu 1 dégât. Les deux créatures rejoignent leur défausse."],
["end3",(g,me,en)=>!g.turn&&g.mt==3&&g.atkd&&!g.busy,"#side [data-a=end]","c","⏭️ Fin du tour","Touche « Fin de tour ».","a"],
["esp",(g,me,en)=>!g.turn&&g.mt==4&&en.board.length,"eb","l","🌬️ Un Esprit de l’air","L’adversaire a invoqué un Esprit de l’air : 3 points d’attaque et 3 points de vie. Ta Boule de feu inflige exactement 3 dégâts…"],
["spell4",(g,me,en)=>!g.turn&&g.mt==4&&en.board.length&&me.hand.some(c=>c.id=="bdf"),"hand","l","✨ Détruis-le","Fais glisser la Boule de feu sur l’Esprit de l’air, puis confirme.","a"],
["fin",(g,me,en)=>!g.turn&&g.mt==4&&!en.board.length&&!g.atkd&&me.board.some(c=>c.can),"pb","t","🏁 Le coup final","Plus rien ne protège l’adversaire : attaque avec ton deuxième Petit esprit pour faire tomber ses points de vie à 0 !","a"],
["blk",(g,me,en)=>g.block,"pb","t","🛡️ Défends-toi","L’adversaire attaque (bord rouge) ! Fais glisser une de tes créatures sur l’attaquant à bloquer, puis « Valider ». Ou « Ne pas bloquer »."]];
const TUS3=[["adv",(g,me,en)=>!g.mull,"eh","t","🌀 Forces et faiblesses","Chaque élément en domine un autre : 💧 Eau > 🔥 Feu > ☁️ Air > 🪨 Terre > 💧 Eau. Quand une créature combat une créature de l’élément qu’elle domine, elle lui inflige +1 dégât."],["adv2",(g,me,en)=>!g.turn&&!g.mull&&me.board.length&&en.board.length,"pb","b","🎯 Profite de ton avantage","Ton adversaire joue l’élément que le tien domine : dans chaque combat entre vos créatures, les tiennes infligent +1 dégât. Les siennes n’ont pas ce bonus contre toi."]];
const hasC=(me,id,pay)=>me.hand.some(c=>c.cid==id&&(!pay||canPayC(me,c))),hS=(me,f)=>{const ix=me.hand.findIndex(f);return ix<0?null:'#hand .c[data-k="h'+ix+'"]'},hC=id=>(g,me)=>hS(me,c=>c.cid==id),hL=(g,me)=>hS(me,c=>c.land),
elN0=e=>tr(EL[e][0]).toLowerCase(),
iOK=k=>!G||!G.intro||!!k&&G.allow===k,
TUS5=[["goal",(g,me,en)=>g.mt==1,"eh","e",()=>SV.st>2?"🎯 Un vrai duel":"🎯 Ton premier duel","Pour gagner, ramène les points de vie du héros ennemi à zéro. Il ne lui reste qu’un point de vie ! Tu peux gagner même si des créatures ennemies sont encore en jeu."],
["ownGoal",g=>g.mt==1,"ph","e","Ton héros","Tes points de vie sont ici. Si tu les perds tous, le duel est perdu. Tes créatures peuvent te protéger en bloquant les attaques."],
["board",(g,me,en)=>!g.turn&&g.mt==1,"board","e","🟫 Le plateau","En haut, le camp de l’adversaire ; en bas, le tien. Chaque camp a une ligne d’énergies (au bord) et une ligne de créatures (vers le centre)."],
["info",(g,me,en)=>!g.turn&&g.mt==1,"ph","e","📊 Ta barre d’informations","La barre indique tes points de vie. S’ils tombent à 0, tu perds. À côté du symbole de ton élément : l’énergie que tu peux encore dépenser, puis ton total. L’adversaire a la même barre en haut."],
["hand",(g,me,en)=>!g.turn&&g.mt==1,"hand","e","🃏 Ta main","Tu commences avec une énergie, le Prospecteur et le Cristal d’appel. Touche longuement une carte pour la voir en grand."],
["deck",(g,me,en)=>{if(!g.turn&&g.mt==1&&g.nodk){g.nodk=0;setTimeout(r,0)}return!g.turn&&g.mt==1&&hasC(me,"n:pro")},"dkb","e","📚 Voici ton deck","Ton deck est ta réserve de cartes. Piocher, c’est prendre la carte du dessus pour l’ajouter à ta main. Au début de chacun de tes tours, tu pioches une carte. Le chiffre indique combien il en reste."],
lesson("lookLand",c=>c.land),
["land",(g,me,en)=>!g.turn&&g.mt==1&&!me.landDone&&me.hand.some(c=>c.land),"hand","e","⚡ Pose ton énergie","Fais glisser ton énergie vers le haut. Elle te donne 1 mana par tour. Tu peux poser une seule énergie par tour.","a",hL,"land"],
["pro",(g,me,en)=>!g.turn&&g.mt==1&&hasC(me,"n:pro",1),"hand","e","⛏️ Joue le Prospecteur","Fais glisser le Prospecteur sur le plateau. Pour 1 mana, il va chercher une énergie dans ton deck.","a",hC("n:pro"),"n:pro"],
["end",(g,me,en)=>!g.turn&&g.mt==1,"#side [data-a=end]","e","⏭️ Fin du tour","Tu as tout fait pour ce tour. Touche « Fin de tour » : l’ennemi va jouer.","a",null,"end"],
["seen0",(g,me,en)=>!g.turn&&g.mt==2&&en.board.length,"eb","e","👀 Le premier tour de l’ennemi",(g,me,en)=>tr("Il a posé une énergie {0}, puis il a invoqué : {1}.",EL[en.els[0]][1]+" "+elN0(en.els[0]),"<b>"+tr(en.board[0].name)+"</b>")],
["drew",(g,me,en)=>!g.turn&&g.mt==2,"hand","e","🃏 Ta première pioche","Au début de ton tour, tu as pioché une carte."],
["land2",(g,me,en)=>!g.turn&&g.mt==2&&!me.landDone&&me.hand.some(c=>c.land),"hand","e","⚡ Une deuxième énergie","Pose ton Énergie : tu en auras 2 à dépenser ce tour.","a",hL,"land"],
lesson("lookSpell",c=>c.cid==="n:cri",2),
["cri",(g,me,en)=>!g.turn&&g.mt==2&&hasC(me,"n:cri",1),"hand","e","🔮 Le Cristal d’appel","Utilise ton énergie pour obtenir une créature qui protégera ton héros. Fais-le glisser sur le plateau.","a",hC("n:cri"),"n:cri"],
lesson("lookCreature",c=>c.cid==="n:pel",2),
["got",(g,me,en)=>!g.turn&&g.mt==2&&hasC(me,"n:pel"),"hand","e","✨ Un Petit élémentaire !","Le Cristal t’a donné un Petit élémentaire. Il te reste 1 mana pour l’invoquer.",null,hC("n:pel")],
["play",(g,me,en)=>!g.turn&&g.mt==2&&hasC(me,"n:pel",1),"hand","e","🐾 Invoque ta créature","Comme ton adversaire, tu peux invoquer un Petit élémentaire avec une énergie. C’est le coût d’invocation indiqué par ① en haut à gauche. Fais glisser le Petit élémentaire sur le plateau pour lui donner la forme de ton élément.","a",hC("n:pel"),"n:pel"],
["stats",(g,me,en)=>!g.turn&&g.mt==2&&me.board.length,"pb","e","🐾 Ta créature","Le premier chiffre est son attaque, le second ses points de vie. 💤 Ta créature attend ton prochain tour pour attaquer. Elle peut déjà bloquer une attaque."],
["end2",(g,me,en)=>!g.turn&&g.mt==2,"#side [data-a=end]","e","⏭️ Fin du tour","Tu as tout fait pour ce tour. Touche « Fin de tour ».","a",null,"end"],
["blk",g=>!!g.block,"pb","e","🛡️ Protège ton héros","L’ennemi en rouge attaque ton héros. Touche ta créature entourée de vert pour qu’elle intercepte l’attaque.","a",null,"block"],
["blkd",(g,me,en)=>!g.turn&&g.mt==3&&g.tt.blk,"pb","e","💥 Le combat",clashText],
["cri2",(g,me,en)=>!g.turn&&g.mt==3&&hasC(me,"n:cri",1),"hand","e","🔮 Un autre Cristal","Tu as pioché un autre Cristal d’appel. Utilise-le pour appeler un deuxième Petit élémentaire.","a",hC("n:cri"),"n:cri"],
["play3",(g,me,en)=>!g.turn&&g.mt==3&&hasC(me,"n:pel",1),"hand","e","🐾 Ton deuxième élémentaire","Ton énergie encore en couleur est disponible. Invoque ton deuxième élémentaire avec elle.","a",hC("n:pel"),"n:pel"],
["atk3",(g,me,en)=>!g.turn&&g.mt==3&&!g.atkd&&me.board.some(c=>c.can),"pb","e","🗡️ À l’attaque !","Ton premier élémentaire est prêt, entouré en vert. Clique dessus, puis sur « Attaquer » en bas à droite. Observe la réaction de l’ennemi.","a",null,"atk"],
["hero",(g,me,en)=>!g.turn&&g.mt==3&&g.atkd&&!g.busy&&en.hp>0,"pb","e","🛡️ L’ennemi a bloqué !",g=>"Sa créature protège son héros. "+(g.tt.blkd?"Avec plus d’attaquants que de bloqueurs, tu pourras le toucher.":clashText(g))],
["plan3",(g,me,en)=>!g.turn&&g.mt==3&&g.atkd&&!g.busy&&me.board.length,"pb","e","🧠 Le plan",(g,me,en)=>en.board.length?tr("Ton nouvel élémentaire attaquera au prochain tour. L’ennemi n’a qu’1 bloqueur : avec 2 attaquants, l’un passera et frappera son héros !"):tr("L’ennemi n’a plus de bloqueur : au prochain tour, ton élémentaire frappera son héros !")],
["end3",(g,me,en)=>!g.turn&&g.mt==3&&!g.busy&&(g.atkd||!me.board.some(c=>c.can)),"#side [data-a=end]","e","⏭️ Fin du tour","Touche « Fin de tour ».","a",null,"end"],
["land4",(g,me,en)=>!g.turn&&g.mt>=4&&!me.landDone&&me.hand.some(c=>c.land),"hand","e","⚡ Pose ton énergie","Commence par poser ton Énergie : tu en as maintenant 3.","a",hL,"land"],
["sag4",(g,me,en)=>!g.turn&&g.mt>=4&&hasC(me,"n:sag",1),"hand","e","📜 Le Parchemin","Avant l’attaque finale, essaie ton Parchemin : il te fait piocher 2 cartes. Il coûte 2 énergies.","a",hC("n:sag"),"n:sag"],
["fin",(g,me,en)=>!g.turn&&g.mt>=4&&!g.atkd&&me.board.some(c=>c.can),"pb","e","🏁 Le coup final",(g,me,en)=>{
 const n=me.board.filter(c=>c.can).length,chosen=g.decl?.size||0;
 if(chosen===n)return "Tout est prêt ! Clique sur « Attaquer » en bas à droite pour lancer l’attaque.";
 if(chosen)return "Sélectionne aussi les autres créatures entourées de vert, puis clique sur « Attaquer » en bas à droite.";
 return "Sélectionne tes attaquants en cliquant dessus, puis valide avec « Attaquer » en bas à droite. Tu peux aussi les faire glisser jusqu’à la barre d’informations de l’ennemi avant de valider.";
},"a",null,"atk"]];
const rdy=me=>me.board.filter(c=>c.can).length,
TUS7=[["c2",(g,me,en)=>!g.turn&&g.mt==1,"eh","e","⚔️ Deuxième duel","Un deuxième ennemi est sur ton chemin. Lui aussi a l’air faible : il n’a qu’1 point de vie."],
["land",(g,me,en)=>!g.turn&&g.mt==1&&!me.landDone,"hand","e","⚡ Pose ton énergie","Comme d’habitude, commence par poser ton Énergie.","a",hL,"land"],
["cost",(g,me,en)=>!g.turn&&g.mt==1&&hasC(me,"n:pel",1),"hand","e","💎 Le coût d’une carte","Le coût d’invocation est en haut à gauche. ① signifie une énergie de ton choix. Pour ce duel, joue la carte éclairée à chaque étape. Invoque ton Petit élémentaire.","a",hC("n:pel"),"n:pel"],
["morph",(g,me,en)=>!g.turn&&g.mt==1&&me.board.length,"pb","e","⚪ Les cartes neutres","Le Petit élémentaire est neutre (⚪) : il prend l’élément de l’énergie que tu dépenses pour lui. Payé avec ton énergie, il est devenu un élémentaire de ton élément."],
["end",(g,me,en)=>!g.turn&&g.mt==1,"#side [data-a=end]","e","⏭️ Fin du tour","Touche « Fin de tour » : l’ennemi va jouer.","a",null,"end"],
["seenp",(g,me,en)=>!g.turn&&g.mt==2&&seenN(g),"eb","e","😮 Surprise !",(g,me,en)=>{const c=en.board.find(x=>(x.src||[]).some(z=>z.cid==g.learn));return tr("L’ennemi a invoqué {0} ! En arrivant en jeu, un Petit esprit fait piocher une carte. Essayons d’en invoquer un nous aussi : ton Cristal peut l’appeler !","<b>"+tr(c?c.name:"Petit esprit")+"</b>")}],
["drew",(g,me,en)=>!g.turn&&g.mt==2,"dkb","e","🃏 Tu as pioché","Au début de ton tour, tu as pioché 1 carte : regarde, ta pioche a diminué de 1."],
["land2",(g,me,en)=>!g.turn&&g.mt==2&&!me.landDone,"hand","e","⚡ Pose ton énergie","Pose ton Énergie.","a",hL,"land"],
["mana",(g,me,en)=>!g.turn&&g.mt==2&&me.landDone,"ph","e","💎 Tes énergies se rechargent","En bas du plateau, les deux énergies en couleur sont disponibles. Chaque énergie dépensée devient grise et se recharge au début de ton prochain tour."],
["cri",(g,me,en)=>!g.turn&&g.mt==2&&hasC(me,"n:cri",1),"hand","e","🔮 Appelle le Petit esprit","Joue ton Cristal : comme tu as vu l’ennemi jouer un Petit esprit, le Cristal t’en apporte un.","a",hC("n:cri"),"n:cri"],
["pplay",(g,me,en)=>!g.turn&&g.mt==2&&hasC(me,"n:pes",1),"hand","e","🌱 Invoque ton Petit esprit","Regarde tes énergies en bas du plateau. La grise est dépensée. Celle en couleur est disponible. Invoque ton Petit esprit avec elle pour piocher une carte.","a",hC("n:pes"),"n:pes"],
["learned",(g,me,en)=>!g.turn&&g.mt==2&&!g.busy&&me.board.length>1,"pb","e","📚 Carte apprise","Tu as joué le Petit esprit, et il t’a fait piocher une carte."],
["atk2",(g,me,en)=>!g.turn&&g.mt==2&&!g.atkd&&rdy(me),"pb","e","🗡️ Attaque !","Ton Petit élémentaire est prêt, entouré en vert. Attaque avec lui : l’ennemi n’a qu’1 point de vie, il va devoir bloquer avec son Petit esprit.","a",null,"atk"],
["res2",(g,me,en)=>!g.turn&&g.mt==2&&g.atkd&&!g.busy,"piles","e","💥 Le combat",clashText],
["end2",(g,me,en)=>!g.turn&&g.mt==2&&g.atkd&&!g.busy,"#side [data-a=end]","e","⏭️ Fin du tour","Touche « Fin de tour ».","a",null,"end"],
["seen3",(g,me,en)=>!g.turn&&g.mt==3,"eb","e","🛡️ L’ennemi se renforce","L’ennemi a joué un Prospecteur pour piocher une Énergie, puis il a invoqué un Petit élémentaire. Il garde ses créatures pour bloquer tes attaques."],
["land3",(g,me,en)=>!g.turn&&g.mt==3&&!me.landDone,"hand","e","⚡ Pose ton énergie","Pose ton Énergie : tu en auras 3.","a",hL,"land"],
["sag",(g,me,en)=>!g.turn&&g.mt==3&&hasC(me,"n:sag",1),"hand","e","📜 Le Parchemin","Joue le Parchemin : tu pioches 2 cartes.","a",hC("n:sag"),"n:sag"],
["play3",(g,me,en)=>!g.turn&&g.mt==3&&hasC(me,"n:pel",1),"hand","e","🐾 Renforce-toi aussi","Il te reste une énergie en couleur. Utilise-la pour invoquer ton Petit élémentaire.","a",hC("n:pel"),"n:pel"],
["zoom",(g,me,en)=>!g.turn&&g.mt==3&&!g.busy,"pb","e","🔍 Voir une carte en grand","Touche longuement une carte, dans ta main ou sur le plateau, pour la voir en grand et lire son effet."],
["log",(g,me,en)=>!g.turn&&g.mt==3&&!g.busy,"#eh [data-a=lg]","e","📜 Le journal","Touche 📜 en haut pour revoir toutes les actions de la partie : les tiennes et celles de l’ennemi."],
["atk3",(g,me,en)=>!g.turn&&g.mt==3&&!g.busy&&!g.atkd&&rdy(me),"pb","e","🗡️ À l’attaque !",(g,me,en)=>tr(rdy(me)>1?"Clique sur chaque créature entourée de vert, puis sur « Attaquer » en bas à droite. L’ennemi va bloquer… mais l’un de ses bloqueurs est déjà blessé.":"Clique sur ton Petit esprit entouré de vert, puis sur « Attaquer » en bas à droite. L’ennemi va bloquer avec son Petit élémentaire."),"a",null,"atk"],
["res3",(g,me,en)=>!g.turn&&g.mt==3&&g.atkd&&!g.busy,"#side [data-a=end]","e","🗑 Un bloqueur de moins",(g,me,en)=>tr(en.board.length?"Un des bloqueurs ennemis a perdu tous ses points de vie : il est parti dans la défausse. Au prochain tour, tu auras plus d’attaquants qu’il n’a de bloqueurs. Touche « Fin de tour ».":"Le bloqueur ennemi est parti dans la défausse : l’ennemi n’a plus de créature. Au prochain tour, ton nouvel élémentaire finira le combat. Touche « Fin de tour »."),"a",null,"end"],
["land4",(g,me,en)=>!g.turn&&g.mt>=4&&!me.landDone&&me.hand.some(c=>c.land),"hand","e","⚡ Pose ton énergie","Commence par poser ton Énergie.","a",hL,"land"],
TUS5[TUS5.length-1]];
const TUS10=[["nen",(g,me,en)=>!g.turn&&en.lands.length&&!me.lands.length,"el","e","👀 Regarde !",(g,me,en)=>tr("Une énergie différente : {0} ! Essaie de l’invoquer, toi aussi !",EL[en.els[0]][1]+" "+elN0(en.els[0]))],
["nland",(g,me,en)=>!g.turn&&!me.lands.length&&!me.landDone&&me.hand.some(c=>c.land),"hand","e","⚡ Ta nouvelle énergie","Tu viens de la piocher ! Pose-la : elle te permettra d’invoquer les créatures de ce nouvel élément.","a",hL]];
function firstSpell208(g){
 const spell=cardById(g.eCast);
 const action={ebo:"provoquer un <b>éboulement</b>",bdf:"lancer une <b>boule de feu</b>",mar:"créer un <b>tourbillon</b>",ven:"déclencher une <b>tornade</b>"}[spell.id];
 const target=g.spellHero208?"ton héros":"ta créature";
 return "L’ennemi vient de "+action+", ce qui a infligé "+(spell.id==="ebo"?5:3)+" dégâts à "+target+"."
}
const thirdSteps=[
 ["spell3",g=>!g.turn&&!!g.eCast,"eh","e","✨ Le premier sort",g=>firstSpell208(g)+" Remporte ce duel pour obtenir ce sort et l’essayer au duel suivant."],
 ...[1,2,3,4,5].flatMap(n=>{
 const turn=g=>!g.turn&&g.mt===n&&!g.busy,id=n%2?"n:pel":"n:pes",steps=[];
 if(n<5)steps.push(
 ["energy3_"+n,(g,p)=>turn(g)&&!p.landDone,"hand","e","⚡ Pose ton énergie","Fais glisser l’énergie éclairée sur le plateau.","a",hL,"land"],
 ["ally3_"+n,(g,p)=>turn(g)&&hasC(p,id,1),"hand","e","Renforce ton équipe",n%2?"Invoque ton Petit élémentaire.":"Invoque ton Petit esprit pour piocher une carte.","a",hC(id),id]);
 if([2,3,5].includes(n))steps.push(["attack3_"+n,(g,p)=>turn(g)&&!g.atkd&&rdy(p),"pb","e","⚔️ À l’attaque",TUS5[TUS5.length-1][5],"a",null,"atk"]);
 if(n<5)steps.push(["end3_"+n,turn,"#side [data-a=end]","e","Fin de tour",n===4?"Ton Petit esprit pourra attaquer au prochain tour. Touche « Fin de tour ».":"Touche « Fin de tour » et observe ton adversaire.","a",null,"end"]);
 return steps
 })];
// Premier sort : le joueur choisit l’ordre de ses actions, mais il ne peut pas finir son tour sans avoir joué et attaqué.
const freeAlly=(p,c)=>!c.land&&!c.sp&&canPayC(p,c);
function mustPlay(){
 if(!G||!(G.libre||G.rocaille)||G.turn||G.over)return "";
 const p=G.p[0];
 if(!p.landDone&&p.hand.some(c=>c.land))return "Pose d’abord ton énergie.";
 if(p.board.length<5&&p.hand.some(c=>freeAlly(p,c)))return "Invoque d’abord ta créature.";
 if(!G.atkd&&rdy(p))return "Attaque avant de finir ton tour.";
 return ""
}
// Bulles du même duel, valables quel que soit l’ordre des actions.
function freeSteps(g){
 const n=g.mt,turn=x=>!x.turn&&!x.busy&&!x.mull,ally=c=>freeAlly(g.p[0],c);
 return [thirdSteps[0],
 ["energyL_"+n,(x,p)=>turn(x)&&!p.landDone&&p.hand.some(c=>c.land),"hand","e","⚡ Pose ton énergie","Fais glisser l’énergie éclairée sur le plateau.","a",hL,"land"],
 ["allyL_"+n+"_"+g.p[0].board.length,(x,p)=>turn(x)&&p.board.length<5&&p.hand.some(ally),"hand","e","Renforce ton équipe","Invoque la créature éclairée.","a",(x,p)=>hS(p,ally),"ally"],
 ["attackL_"+n,(x,p)=>turn(x)&&!x.atkd&&rdy(p),"pb","e","⚔️ À l’attaque",TUS5[TUS5.length-1][5],"a",null,"atk"],
 ["endL_"+n,turn,"#side [data-a=end]","e","Fin de tour","Touche « Fin de tour » et observe ton adversaire.","a",null,"end"]]
}
const TUS8=[["bwarn",(g,me,en)=>!g.turn&&!g.mull,"eh","e","⚠️ Attention","À toi de choisir tes actions. Je reviendrai pour t’expliquer les nouveautés, comme les sorts de ton adversaire."],["esv",(g,me,en)=>en.disc.some(c=>c.cid==g.lsp),"eh","e","😮 Oh ! Regarde",(g,me,en)=>tr("L’ennemi a lancé un sort : {0}. Il inflige des dégâts à une créature ou à un héros.","<b>"+tr(cardById(g.lsp).name)+"</b>")]],
TUS9=[["svh",(g,me,en)=>!g.turn&&!g.mull&&!!g.svh&&hasC(me,g.svq),"hand","e","🔮 Tu te souviens ?",(g,me,en)=>{const c=cardById(g.svq);return tr("Cet Élémentaire 3/3 bloque le passage… Tu te souviens du sort que l’on a vu lors de notre dernier combat ? {0} nécessite {1} énergies pour être lancé. Tu viens de le piocher : fais glisser le sort sur la créature ennemie pour la choisir comme cible, puis confirme.","<b>"+tr(c.name)+"</b>",c.cost)},"a",(g,me)=>hS(me,c=>c.cid==g.svq)]];
function coach(g,me,en){const K=(k,t,x,h,tg,al)=>[k,()=>1,tg||"hand","e",t,x,"a",h?()=>h:null,al];
 if(g.block){const at=en.board.filter(c=>g.block.att.includes(c.id)),n=Object.keys(g.block.by).length;if(n)return K("k_bok","🛡️ Valide ton blocage","Touche « Valider » : les créatures vont se frapper.",null,"#side [data-a=bok]","block");
  if(at.length>=2&&me.board.length>=2){const a=at[0],S=me.board.slice(0,2).reduce((u,b)=>u+b.a,0);return K("k_dbl","🛡️ Bloque à deux !",tr("L’ennemi attaque avec ses deux créatures. Tu peux bloquer le même attaquant avec deux de tes cartes : fais glisser chacune sur lui. Ensemble, elles lui infligent {0} dégâts{1}, et lui répartit ses {2} dégâts entre elles. Puis touche « Valider ».",S,S>=a.h?tr(" et le détruisent"):"",a.a),null,"pb","block")}
  return K("k_blk","🛡️ Bloque !","L’ennemi attaque (bord rouge). Fais glisser ta créature sur l’attaquant pour le bloquer : les deux créatures se frappent en même temps. Puis touche « Valider ».",null,"pb","block")}
 if(g.decl&&g.decl.size&&g.decl.size>=me.board.filter(c=>c.can).length)return K("k_dgo","🗡️ Lance l’attaque","Touche « Attaquer » pour envoyer ta créature.",null,"#side [data-a=dgo]","atk");
 if(g.turn||g.busy||g.cast||g.stg||g.mull||g.over)return null;
 const P=id=>hasC(me,id,1);
 if(!me.landDone&&me.hand.some(c=>c.land))return K("k_land","⚡ Pose ton énergie","Comme à chaque tour, commence par poser l’Énergie entourée en vert.",hL(g,me),0,"land");
 if(P("n:pel")&&me.board.length<5)return K("k_pel","🐾 Invoque","Tu as assez d’énergie : invoque le Petit élémentaire entouré en vert.",hS(me,c=>c.cid=="n:pel"),0,"n:pel");
 if(P("n:cri")&&me.deck.some(c=>!c.land&&!c.sp&&c.cost<=2))return K("k_cri","🔮 Le Cristal d’appel","Joue le Cristal : il t’apporte un Petit élémentaire de ton deck.",hS(me,c=>c.cid=="n:cri"),0,"n:cri");
 if(P("n:sag")&&me.deck.length)return K("k_sag","📜 Le Parchemin","Joue le Parchemin pour piocher 2 cartes.",hS(me,c=>c.cid=="n:sag"),0,"n:sag");
 if(P("n:pro")&&me.deck.some(c=>c.land))return K("k_pro","⛏️ Le Prospecteur","Joue le Prospecteur : il t’apporte une Énergie de ton deck.",hS(me,c=>c.cid=="n:pro"),0,"n:pro");
 if(!g.atkd&&me.board.some(c=>c.can)){const n=me.board.filter(c=>c.can).length,b=en.board.filter(canBlk).length;return K("k_atk","🗡️ À l’attaque !",n>1?tr("Clique sur tes {0} créatures entourées de vert, puis sur « Attaquer » en bas à droite. L’ennemi a {1} bloqueur(s) : s’il en manque, un attaquant frappera son héros.",n,b):"Ta créature entourée en vert est prête. Fais-la glisser vers le haut (ou touche-la), puis « Attaquer ». Si l’ennemi ne la bloque pas, elle frappe son héros.",null,"pb","atk")}
 return K("k_end","⏭️ Fin du tour","Tu as tout fait pour ce tour. Touche « Fin de tour ».",null,"#side [data-a=end]","end")}
const seenN=g=>!!g.learn&&g.p[1].board.concat(g.p[1].disc).some(c=>c.cid==g.learn||(c.src||[]).some(z=>z.cid==g.learn)),
TUS6=[["pes",(g,me,en)=>!g.turn&&!g.mull&&seenN(g),"eb","e","🌱 Un Petit esprit",(g,me,en)=>{const c=en.board.find(x=>(x.src||[]).some(z=>z.cid==g.learn));return tr("L’adversaire a joué {0}. En arrivant, il lui a fait piocher une carte. Dès que tu le peux, joue ton Cristal d’appel : il t’apportera un Petit esprit, que tu pourras invoquer à ton tour.","<b>"+tr(c?c.name:"Petit esprit")+"</b>")}],
["pcri",(g,me,en)=>!g.turn&&!g.mull&&!g.cast&&seenN(g)&&!g.gotN&&hasC(me,"n:cri",1),"hand","e","🔮 Joue le Cristal d’appel","Fais glisser le Cristal entouré en vert vers le haut : il t’apporte un Petit esprit.","a",hC("n:cri")],
["pgot",(g,me,en)=>!g.turn&&g.gotN&&hasC(me,"n:pes"),"hand","e","🌱 Ton Petit esprit","Le voilà ! Invoque-le avec 1 énergie : en arrivant, il te fait piocher une carte.",null,hC("n:pes")]];
const TI=[["✨ Bienvenue sur le continent d’Avva", "Il y a très longtemps, quatre forces ont façonné le monde : le Feu 🔥, l’Eau 💧, la Terre 🪨 et l’Air ☁️.", "Aujourd’hui, leurs esprits et leurs créatures s’affrontent en duels. Toi, tu es un Invocateur : tu maîtrises les éléments et tu les appelles au combat."], ["⚔️ Les éléments s’affrontent", "Chaque élément en domine un autre : 💧 Eau > 🔥 Feu > ☁️ Air > 🪨 Terre > 💧 Eau. L’élément fort inflige +1 dégât à l’élément faible.", "Mêlés, ils donnent naissance à des créatures hybrides : glace, vapeur, lave, foudre, bois et sable. Tu les découvriras en montant de niveau."], ["🎯 Ton objectif", "Réduis les points de vie de l’adversaire de 20 à 0 avant qu’il ne fasse de même avec toi. Pour cela, tu poses des énergies, tu invoques des créatures et tu lances des sorts.", "Pas de panique : je te guide pas à pas pendant ta première partie."], ["🌟 Choisis ton premier élément", "Il t’accompagnera sur la première carte de l’aventure, et ta première partie sera guidée pas à pas. Tu apprendras les autres éléments ensuite.", ""]];
// next : la suite après la réponse. Sans elle, le premier duel commence.
function chooseHelp(e,next=null){
 H.helpElement=e;H.helpNext=next;
 $("ov").className="intro guide203";
 $("ovb").innerHTML="<h2>As-tu besoin d’aide pour le début de l’aventure ?</h2><p class='bt col'><button class='big' data-a='guideYes'>Oui, guide-moi pas à pas</button><button class='g' data-a='guideNo'>Non, sans les explications</button></p><small>Les dialogues de l’histoire restent visibles dans les deux cas. Tu peux modifier ce choix dans les paramètres.</small>";
 $("ov").style.display="flex";
}
// Sans tutoriel, le narrateur rassure le joueur avant le premier village.
function farewellHelp(){
 $("ov").className="intro guide203 fork206";
 $("ovb").innerHTML="<p class='words206'>« "+(SV.ord[0]==="eau"?"Alors je te laisse découvrir.":"Je te laisse découvrir, mais je reste à côté de toi au cas où.")+" »</p><p class='bt'><button class='big' data-a='guideGo'>En route !</button></p>";
 $("ov").style.display="flex"
}
function setHelp(disabled){
 SV.nt=disabled?1:0;
 try{gameStore.setItem("elnt",String(SV.nt))}catch(e){}
}
function guidanceOff(){return !!SV.nt&&!G?.practice203&&(!G?.mini||!!G.prof)}
let arrowEpoch=0;
function clearArrow(){
 arrowEpoch++;
 document.querySelectorAll(".trace203").forEach(el=>el.remove());
}
function tutorialArrow(st){
 if(st[6]!=="a"||!G||G.over||guidanceOff())return;
 const epoch=arrowEpoch;
 // Attendre que le plateau et les cartes aient pris leur place.
 setTimeout(()=>{
  if(epoch!==arrowEpoch||!G||G.over||guidanceOff()||$("home").style.display==="flex"||$("ov").style.display==="flex")return;
  const first=(s)=>document.querySelector(s);
  let from=first("#hand .hlg,#pb .hlg"),to=null;
  if(st[8]==="block"&&G.block){
   if(Object.keys(G.block.by).length)from=first("#side [data-a=bok]");
   else if(G.block.att.length===1){
    const enemy=first('#eb [data-k="e'+G.block.att[0]+'"]');
    from=from||first("#pb .rdy");to=enemy;
   }
  }else if(st[8]==="atk"){
   from=first("#pb .hlg")||first("#side [data-a=dgo]");
  }else if(st[2]==="hand"&&from)to=fourthLocked()&&st[8]===G.lsp?first("#eb .hlg"):$(st[8]==="land"?"pl":"pb");
  else if(st[2].startsWith("#side"))from=first(st[2]);
  if(st[9])from=first(st[9]);if($("pv").style.display==="block"||!from||!from.getBoundingClientRect)return;
  const a=from.getBoundingClientRect(),b=to&&to.getBoundingClientRect();
  if(!a.width||!a.height)return;
  const x=a.left+a.width/2,y=a.top+a.height*.46,dx=b?b.left+b.width/2-x:0,dy=b?b.top+b.height/2-y:0;
  const svg=document.createElementNS("http://www.w3.org/2000/svg","svg");
  svg.setAttribute("class","trace203");svg.setAttribute("aria-hidden","true");
  svg.style.setProperty("--gx",dx+"px");svg.style.setProperty("--gy",dy+"px");
  const flip=x>innerWidth-34?-1:1,up=!b&&y>innerHeight-42?-1:1;
  const dist=Math.hypot(dx,dy);
  const line=dist>36?'<g transform="rotate('+Math.atan2(dy,dx)*180/Math.PI+')"><path d="M10 0 H'+(dist-12)+'" stroke="#573412" stroke-width="6" stroke-linecap="round"/><path d="M10 0 H'+(dist-12)+'" stroke="#ffe884" stroke-width="3" stroke-dasharray="6 5"/><path d="M'+dist+' 0 l-16 -9 v18 z" fill="#ffe884" stroke="#573412" stroke-width="2"/></g>':"";
  svg.innerHTML='<g transform="translate('+x+' '+y+')">'+line+'<g class="finger203"><circle r="8" fill="#ffdf6044" stroke="#ffe884" stroke-width="2"/><path transform="scale('+flip+' '+up+')" d="M-3 15V2a3 3 0 016 0v9q3-4 6 0q4-2 6 2q6-1 6 5l-3 13H3L-9 19q-4-7 6-4Z" fill="#fff2cb" stroke="#59300e" stroke-width="2" stroke-linejoin="round"/></g></g>';
  document.body.appendChild(svg);
 },340);
}
// Une trajectoire par énergie réellement payée. Les effets ne modifient pas le combat.
function manaTiming236(index,sources){
 const pure=sources.length>0&&sources.every(([,e])=>e==="eau");
 return {pure,delay:(pure?150:620)+index*55,flight:pure?650:800,orbit:pure?550:860,lapMs:pure?250:420}
}
// Water follows the live position of the receiving card, including during its lift.
function water239(ctx,x,y,end,edge,r,dir,elapsed,flight,idx,count,finish){
 const hit=elapsed-flight,cl=v=>Math.max(0,Math.min(1,v)),pi=Math.PI,S=Math.sin,C=Math.cos;
 const seed=j=>{let v=S(43.259*j+9.3+idx)*34354.545;return v-Math.floor(v)};
 const scale=Math.min(1.05,Math.max(.38,r.width/216)),mid=r.left+r.width/2;
 function glow(a,b,radius,power,flat=1){
  if(power<=0)return;
  ctx.save();ctx.translate(a,b);ctx.scale(1,flat);ctx.globalAlpha*=cl(power);
  const v=ctx.createRadialGradient(0,0,0,0,0,radius);
  v.addColorStop(0,"#5feaff");v.addColorStop(.33,"#16bfff82");v.addColorStop(1,"#049dff00");
  ctx.fillStyle=v;ctx.fillRect(-radius,-radius,2*radius,2*radius);ctx.restore()
 }
 function dot(a,b,size,color){
  ctx.fillStyle=color;ctx.beginPath();ctx.arc(a,b,size,0,2*pi);ctx.fill()
 }
 function oval(a,b,w,h,color,width){
  ctx.strokeStyle=color;ctx.lineWidth=width;ctx.beginPath();ctx.ellipse(a,b,w,h,0,0,2*pi);ctx.stroke()
 }
 function drop(a,b,size){
  dot(a,b,size,"#1fa5e2bc");oval(a,b,size,size,"#8df6ff",.85);dot(a-size*.32,b-size*.35,size*.32,"white")
 }
 ctx.save();ctx.shadowBlur=0;ctx.globalCompositeOperation="lighter";ctx.globalAlpha=1/Math.sqrt(count);
 if(elapsed<260){
  const u=cl((elapsed+150)/150);
  glow(x,y,122*scale,u*cl(1-elapsed/260));glow(x,y,42*scale,u*cl(1-elapsed/160));
  for(let j=0;j<20;j++){
   const k=cl((elapsed+150-50*seed(j))/200),angle=j*2.4+k*.88,rad=(45+seed(j+77)*56)*(1-k)*scale;
   if(k>0&&k<1)dot(x+C(angle)*rad,y+S(angle)*rad,3*scale*S(k*pi),"#d8ffff")
  }
 }
 if(elapsed>=0&&hit<220){
  ctx.save();ctx.globalAlpha*=cl(1-hit/220);
  const travel=cl(elapsed/flight),head=travel*(.56+.44*travel),tail=Math.max(0,head-.48+cl(hit/220)*.48);
  const dx=end-x,dy=edge-y,len=Math.hypot(dx,dy)||1;
  function point(u,d=0){
   const bend=(idx%2?1:-1)*S(pi*u)*(-18+37*S(u*5.3+.6))*Math.min(scale,len/240)+d;
   return [x+dx*u-dy/len*bend,y+dy*u+dx/len*bend]
  }
  const [a,b]=point(head);
  glow(a,b,210*scale,.45);glow(a,b,56*scale,.94);
  for(let j=0;j<5;j++){
   ctx.beginPath();
   for(let k=0;k<=32;k++){
    const v=k/32,u=tail+(head-tail)*v,[px,py]=point(u,j?scale*12*S(pi*v)*S(u*14-elapsed*.013+j*1.35):0);
    if(k)ctx.lineTo(px,py);else ctx.moveTo(px,py)
   }
   ctx.lineWidth=Math.max(1,scale*[23,7,2,2,1.5][j]);ctx.strokeStyle=["#008bfa51","#16d9ffbd","#a7ffffbc","#5acfffcc","#ffffffb0"][j];ctx.stroke()
  }
  for(let j=0;j<Math.max(14,48/count);j++){
   const v=seed(j+40),[px,py]=point(tail+(head-tail)*v,(seed(j+20)-.5)*63*S(pi*v)*scale);
   if(j%3===0)drop(px,py,(1.8+seed(j)*4)*scale);else dot(px,py,(1+seed(j)*1.6)*scale,"#bdffff")
  }
  drop(a,b,9*scale);ctx.restore()
 }
 if(hit>=0&&hit<320){
  const v=hit/320;ctx.save();ctx.globalAlpha*=1-v;
  glow(end,edge,140*scale,1,.28);oval(end,edge,100*v*scale,21*v*scale,"#98ffff",1.3);
  for(let j=0;j<22;j++){
   const a=seed(j)*pi;
   drop(end+C(a)*v*(30+seed(j+36)*109)*scale,edge+dir*(S(a)*v*(75+seed(j+88)*123)-125*v*v)*scale,(2+seed(j+77)*3)*scale)
  }
  ctx.restore()
 }
 // Only one set of reflected ripples, even when several mana cards were spent.
 if(finish&&hit>=0){
  const up=cl(hit/130)*cl((1140-hit)/290),u=cl((hit-660)/480);
  ctx.globalAlpha=1;
  glow(mid,edge+dir*r.height/2,r.width*1.85,.29*up);
  for(const sign of [-1,1]){
   const px=mid+sign*r.width*1.09;
   glow(px,edge+dir*r.height*.52,r.width*.86,.31*up);
   ctx.save();ctx.globalAlpha=.16*up;ctx.lineWidth=2*scale;ctx.strokeStyle="#66eeff";
   for(let j=1;j<=6;j++){
    ctx.beginPath();
    for(let i=0;i<=22;i++){
     const a=i/22,b=px+(a-.5)*r.width*.85,h=edge+dir*r.height*(j/7+.04*S(a*7+j+hit*.008)+.023*C(a*13-hit*.01));
     if(i)ctx.lineTo(b,h);else ctx.moveTo(b,h)
    }
    ctx.stroke()
   }
   ctx.restore()
  }
  glow(mid,edge+dir*r.height,130*scale,cl(1-Math.abs(hit-550)/115),.24);
  if(u>0&&u<1){
   ctx.globalAlpha=S(pi*u)*.8;
   for(const base of [33,60])oval(mid,edge,(base+270*u)*scale,(9+66*u)*scale,"#83efff",1.4);
   for(let j=0;j<27;j++){
    const angle=j*2.4,rad=(.56+seed(j)*.25+.32*u)*r.width;
    dot(mid+C(angle)*rad,edge+dir*r.height*.5+S(angle)*rad*1.22,scale*(1+seed(j+3)*2.6),"#ddffff")
   }
  }
 }
 ctx.restore()
}

function energyTransfer(side,creature,locate,paid){
 const match=G,sources=[];
 if(paid)sources.push(...paid);else match.p[side].lands.forEach((l,i)=>{if(l.t&&energyFlashes.get(l)===null)sources.push([i,l.el])});
 if(!sources.length||!motion204())return;
 const find=locate||(()=>document.querySelector('[data-k="'+(side?"e":"b")+creature.id+'"]'));
 requestAnimationFrame(()=>{
  if(G!==match||G.over||!find())return;
  const startTime=performance.now();
  sources.forEach(([i,el],idx)=>{
   const stack=document.querySelector((side?"#el":"#pl")+' .lstack[data-ixs*=",'+i+',"]');
   if(!stack)return;
   const box=(stack.querySelector('.esy svg')||stack).getBoundingClientRect();
   const x=box.left+box.width/2,y=box.top+box.height/2;
   const tint=spendTint[el],canvas=document.createElement("canvas");
   canvas.setAttribute("aria-hidden","true");canvas.className="mana227";canvas.style.zIndex=locate?121:75;
   const ctx=canvas.getContext("2d");if(!ctx)return;
   document.body.appendChild(canvas);
   const {pure,delay,flight,orbit,lapMs}=manaTiming236(idx,sources);
   const ratio=Math.min(sources.length>3?1:2,window.devicePixelRatio||1);
   const water=el==="eau"&&typeof ctx.createRadialGradient==="function",last=idx===sources.length-1;
   function step(now){
    const target=find();
    if(match!==G||match.over||!target||!motion204()||$("home").style.display==="flex"){canvas.remove();return}
    const elapsed=now-startTime-delay;
    if(elapsed<(water?-150:0)){requestAnimationFrame(step);return}
    const w=innerWidth,h=innerHeight;
    if(canvas.width!==Math.round(w*ratio)||canvas.height!==Math.round(h*ratio)){
     canvas.width=Math.round(w*ratio);canvas.height=Math.round(h*ratio);ctx.scale(ratio,ratio)
    }
    ctx.clearRect(0,0,w,h);
    const r=target.getBoundingClientRect(),edge=side?r.top:r.bottom,dir=side?1:-1;
    const end=r.left+r.width*(idx+1)/(sources.length+1),mid=r.left+r.width/2;
    const travel=elapsed/flight,run=(elapsed-flight)/orbit;
    ctx.lineJoin=ctx.lineCap="round";
    function stroke(color=tint){
     ctx.shadowColor=color;ctx.shadowBlur=9*ratio;ctx.strokeStyle=color;ctx.lineWidth=4;ctx.stroke();
     ctx.shadowBlur=3*ratio;ctx.strokeStyle="#fff";ctx.lineWidth=1.5;ctx.stroke()
    }
    ctx.globalAlpha=1;
    if(water)water239(ctx,x,y,end,edge,r,dir,elapsed,flight,idx,sources.length,pure&&last);
    else if(travel<1.38){
     ctx.beginPath();
     for(let j=0;j<=28;j++){
      const u=Math.min(1,Math.max(0,travel-.38*(1-j/28)));
      const a=x+(end-x)*u+Math.sin(Math.PI*u)*(idx%2?1:-1)*18;
      const b=y+(edge-y)*u;
      if(j)ctx.lineTo(a,b);else ctx.moveTo(a,b)
     }
     stroke()
    }
    if(run>=0){
     ctx.globalAlpha=Math.min(1,Math.max(0,(1.24-run)/.24));
     const rad=Math.min(8,r.width/5,r.height/5,end-r.left,r.right-end);
     for(const sign of [-1,1]){
      const corner=mid+sign*r.width/2,far=edge+dir*r.height;
      const pts=[[end,edge],[corner-sign*rad,edge],[corner-sign*rad*.29,edge+dir*rad*.29],[corner,edge+dir*rad],[corner,far-dir*rad],[corner-sign*rad*.29,far-dir*rad*.29],[corner-sign*rad,far],[mid,far]];
      let remaining=0;const lengths=pts.slice(1).map(([a,b],k)=>Math.hypot(a-pts[k][0],b-pts[k][1]));
      remaining=lengths.reduce((a,b)=>a+b,0)*Math.min(1,run);
      ctx.beginPath();ctx.moveTo(end,edge);
      for(let j=0;j<lengths.length&&remaining>0;j++){
       const u=Math.min(1,remaining/(lengths[j]||1));
       ctx.lineTo(pts[j][0]+u*(pts[j+1][0]-pts[j][0]),pts[j][1]+u*(pts[j+1][1]-pts[j][1]));remaining-=lengths[j]
      }
      stroke()
     }
    }
    // One fast orbit after the last pair of branches meets.
    const lap=(elapsed-flight-orbit)/lapMs;
    if(last&&lap>=0){
     const a=r.left,b=r.right,u=edge+dir*r.height,v=edge;
     const radius=Math.min(8,r.width/5,r.height/5),k=radius*.29;
     const ring=[[mid,u],[b-radius,u],[b-k,u-dir*k],[b,u-dir*radius],
      [b,v+dir*radius],[b-k,v+dir*k],[b-radius,v],[a+radius,v],
      [a+k,v+dir*k],[a,v+dir*radius],[a,u-dir*radius],[a+k,u-dir*k],[a+radius,u],[mid,u]];
     const length=[0];
     for(let j=1;j<ring.length;j++)length.push(length[j-1]+Math.hypot(ring[j][0]-ring[j-1][0],ring[j][1]-ring[j-1][1]));
     const perimeter=length[length.length-1];
     const colors=[...new Set(sources.map(s=>spendTint[s[1]]))];
     function arc(lo,hi,color,alpha){
      if(hi<=lo||!perimeter)return;
      ctx.globalAlpha=alpha;ctx.beginPath();
      for(let j=1;j<length.length;j++){
       const start=length[j-1],len=length[j]-start;
       if(len<=0||start>=hi||length[j]<=lo)continue;
       const [x0,y0]=ring[j-1],[x1,y1]=ring[j];
       const l=Math.max(0,(lo-start)/len),h=Math.min(1,(hi-start)/len);
       if(start<=lo)ctx.moveTo(x0+l*(x1-x0),y0+l*(y1-y0));
       ctx.lineTo(x0+h*(x1-x0),y0+h*(y1-y0))
      }
      stroke(color)
     }
     const head=Math.min(lap,1)*perimeter;
     const fade=Math.max(0,1-Math.max(0,lap-1)*5);
     for(let j=5;j>=0;j--){
      const step=perimeter*.052;
      arc(Math.max(0,head-(j+1)*step),head-j*step,colors[Math.floor(j*colors.length/6)],fade*(1-j/6))
     }
    }
    if(last?(pure?elapsed-flight<1140:lap<1.2):run<1.24)requestAnimationFrame(step);
    else canvas.remove();
    if(lap>=1&&last&&!canvas.awake){
     canvas.awake=true;target.animate?.([{filter:"brightness(1)"},{filter:"brightness(1.55)"},{filter:"brightness(1)"}],{duration:280})
    }
   }
   requestAnimationFrame(step)
  })
 })
}
const renewed=new WeakMap(),awakened=new WeakMap();
function energyMeter(p){
 return LANDS.filter(e=>p.els.includes(e)).map(e=>{
 const ls=p.lands.filter(l=>l.el===e),n=avail(p,e);
 return "<span class='meter' style='--gem:"+EL[e][2]+"'>"+EL[e][1]+n+"/"+ls.length+
 (ls.length<=5?ls.map(l=>"<i class='"+(l.t?"empty":recent(renewed,l)?"spark":"")+"'></i>").join(""):"")+"</span>"
 }).join(" ")
}
function recent(map,item){return map.has(item)&&Date.now()-map.get(item)<900}
function lesson(key,match,turn=1){
 return [key,(g,p)=>!g.turn&&g.mt===turn&&p.hand.some(match)&&!localRead("lessons")?.[key],"hand","e","",""]
}
function readLesson(key,p,bx){
 const land=key==="lookLand",spell=key==="lookSpell";
 const c=land?p.hand.find(c=>c.land):spell?p.hand.find(c=>c.cid==="n:cri"):cardById("fm:pel:"+p.els[0]);
 if(!land&&!spell){c.pc={any:p.hand.find(c=>c.cid==="n:pel").cost};delete c.tyd}
 const pages=land?[["zn","Voici ta première carte Énergie. Son nom indique sa source."],["zart","Pose-la pour disposer d’une énergie à chaque tour. Les symboles colorés sont disponibles, les gris se rechargent au prochain tour."]]:
 spell?[["zn","Le Cristal d’appel est un sort. Tu le joues une fois, puis il rejoint la défausse, la pile des cartes utilisées ou détruites."],["cost","Ce chiffre indique combien d’énergies tu dois dépenser. Ici, une seule suffit."],["ztx","Voici l’effet du sort. Il te donne une créature en main. Tu devras ensuite l’invoquer pour la mettre en jeu."]]:
 [["zn","Voici la forme que prendra ton Petit élémentaire avec ton énergie."],["cost","Le coût d’invocation indique combien d’énergies il faut pour poser cette créature."],["ga","Son attaque indique les dégâts qu’elle inflige quand elle frappe."],["gh","Ce sont ses points de vie (PV). À zéro, elle rejoint la défausse."]];
 const i=G.readPage<pages.length?G.readPage||0:0,[zone,msg]=pages[i];
 G.pageCount=pages.length;
 bx.classList.add("reading");bx.style.display="block";bx.style.pointerEvents="auto";
 bx.innerHTML="<b class='h'>Tutoriel · "+(i+1)+" / "+pages.length+(spell&&zone==="cost"?" · Coût du sort":spell&&zone==="ztx"?" · Effet du sort":"")+"</b><div class='"+(spell?"crystalGuide ":"")+"focus-"+zone+"'>"+zoom(null,false,c,true)+"</div><div>"+msg+"</div><button data-a='tuok'>"+(i+1===pages.length?"Compris":"Suite")+"</button>"+(i+1<pages.length?"<button class='g' data-a='skipRead'>Passer la fiche</button>":"");
 bx.scrollTop=0
}
function clashText(g){
 const a=g.clash;if(!a)return "Les créatures se sont affrontées. Regarde celles qui restent en jeu.";
 return (g.firstDefence?"Ton blocage a protégé ton héros. ":"")+a.map(([before,after],i)=>(i?"La créature ennemie":"Ta créature")+" a perdu "+Math.max(0,before-Math.max(0,after))+" PV et "+(after<=0?"rejoint la défausse.":"reste en jeu avec "+after+" PV.")).join(" ")
}
function damageLabel(rect,n){
 const el=document.createElement("b");el.className="damage203";
 const previous=[...document.querySelectorAll(".damage203")].filter(n=>n.style.left===rect.left+rect.width/2+"px");
 if(previous.length)el.style.marginLeft=(previous.length%2?1:-1)*Math.min(26,rect.width*.32)+"px";el.textContent="−"+Math.max(0,n);
 el.style.left=rect.left+rect.width/2+"px";el.style.top=rect.top+rect.height/2+"px";document.body.appendChild(el);setTimeout(()=>el.remove(),1250)
}
let hintStep=null,idleSince=Date.now(),hintLevel=0,tipNode=null;
function resetIdle(keepTip=false){
 idleSince=Date.now();hintLevel=0;clearArrow();if(keepTip!==true){tipNode?.remove();tipNode=null}
 document.querySelectorAll(".pulse203").forEach(el=>el.classList.remove("pulse203"))
}
// Masquer la réplique sans interrompre son texte si le geste est annulé.
function syncProspectorGuide(){
 const active=G?.allow==="n:pro"&&(D?.k[0]==="h"||G.busy);
 $("tu").classList.toggle("proInUse",!!active)
}
function resetGuide(){
 resetIdle(true);hintStep=null;$("tu").classList.remove("reading");$("tu").classList.remove("story216","proInUse");
 for(const id of ["ph","eh"])$(id).classList.remove("spot203")
}
function tip(msg,k,force){
 if(!G||G.over||!force&&guidanceOff())return;
 if(k)shakeCard(k);
 tipNode?.remove();const el=tipNode=document.createElement("div");el.className="tip203";el.setAttribute("role","status");el.textContent=msg;document.body.appendChild(el);
 setTimeout(()=>el.remove(),4200)
}
function shortage(p,c){
 const co=costOf(c),free=p.lands.filter(l=>!l.t);
 if(c.mo){const n=c.cost-LANDS.reduce((n,e)=>n+avail(p,e),0);return "Il te manque "+n+" énergie"+(n>1?"s":"")+"."}
 const missing=Object.keys(co).filter(e=>e!=="any"&&co[e]>avail(p,e));
 const need=Object.values(co).reduce((a,b)=>a+b,0)-free.length;
 return "Il te manque "+(missing.length?missing.map(e=>(co[e]-avail(p,e))+" "+EL[e][1]).join(" + ")+(need>missing.reduce((n,e)=>n+co[e]-avail(p,e),0)?" et "+(need-missing.reduce((n,e)=>n+co[e]-avail(p,e),0))+" au choix":""):need+" énergie"+(need>1?"s":""))
}
function targetAdvice(t){return ({ec:"Choisis une créature adverse.",ech:"Choisis une créature adverse ou le héros ennemi.",mc:"Choisis une de tes créatures.",mch:"Choisis une de tes créatures ou ton héros."})[t]||"Touche une cible éclairée."}
function idleAction(){
 const p=G.p[0],side=a=>"#side [data-a="+a+"]";
 if(G.stg?.ks?.length)return ['[data-k="'+G.stg.ks[0]+'"]',stgTxt()];
 if(fourthLocked()&&G.cast)return ["#eb .hlg","Touche l’Élémentaire 3/3 pour le cibler."];
 if(fourthLocked()&&G.allow===G.lsp)return [hC(G.lsp)(G,p),"Fais glisser ton sort sur l’Élémentaire 3/3."];
 if(G.cast){const t=p.hand[G.cast.idx]?.tg;return [t==="ech"?"#eh":t==="mch"?"#ph":t==="ec"?"#eb .tg":"#pb .rdy",targetAdvice(t)]}
 if(G.block){
 const b=G.block;if(!b.by)return ["#pb .rdy","Choisis une créature pour bloquer."];if(Object.keys(b.by).length)return [side("bok"),"Valide le blocage pour protéger ton héros."];
 if(b.sel!=null)return ['#eb [data-k="e'+b.att[0]+'"]',"Touche l’attaquant à bloquer."];
 return ["#pb .rdy","Choisis une créature pour bloquer l’attaque."]
 }
 if(G.decl?.size&&G.intro&&G.allow==="atk"&&G.decl.size<p.board.filter(c=>c.can).length)return ["#pb .hlg","Touche aussi les autres créatures prêtes avant de valider."];
 if(G.decl?.size)return [side("dgo"),"Touche « Attaquer » pour envoyer les créatures choisies."]
 if(hintStep){
 const st=hintStep,sel=st[7]?.(G,p,G.p[1]);
 return [sel|| (st[8]==="atk"?"#pb .hlg":st[2][0]==="#"?st[2]:".hlg"),st[8]==="land"?"Fais glisser l’énergie vers le haut pour la poser.":st[8]==="atk"?"Touche une créature prête, puis « Attaquer ».":st[8]==="end"?"Touche « Fin de tour » pour laisser jouer l’ennemi.":"Fais glisser la carte éclairée sur le plateau."]
 }
 let i=p.landDone?-1:p.hand.findIndex(c=>c.land);
 if(i<0)i=p.hand.findIndex(c=>!c.land&&canPayC(p,c)&&(c.sp?!noUse(p,c):p.board.length<5));
 if(i>=0){const c=p.hand[i];return ['#hand [data-k="h'+i+'"]',c.land?"Pose une énergie pour augmenter tes ressources.":c.sp?"Tu peux lancer ce sort. Maintiens la carte pour lire son effet.":"Invoque cette créature pour renforcer ton plateau."]}
 if(!G.atkd&&p.board.some(c=>c.can))return ["#pb .rdy","Touche une créature prête pour la choisir comme attaquante."]
 return [side("end"),"Tu peux terminer ton tour. Tes énergies seront de nouveau disponibles au prochain tour."]
}
function hintTick(){
 if($("launch204").open===true||!G||G.over||guidanceOff()||document.hidden===true||G.mull||G.lgo||DRW||D||((G.turn||G.busy)&&!G.block)||$("home").style.display==="flex"||$("ov").style.display==="flex"||$("pv").style.display==="block"||($("tu").style.display==="block"&&!hintStep)){
 if(hintLevel)resetIdle();else idleSince=Date.now();return
 }
 const later=G.map&&(G.map.i>=3||G.map.e!==SV.ord[0]);
 const elapsed=Date.now()-idleSince;
 const next=later?(elapsed>=15000?3:0):Math.min(3,Math.floor(elapsed/10000));if(next<=hintLevel)return;
 const [selector,msg]=idleAction(),el=selector&&document.querySelector(selector);if(!el||!el.getBoundingClientRect().width)return;
 el.classList.add("pulse203");
 if(next>=2&&hintLevel<2)tutorialArrow(hintStep&&["land","block"].includes(hintStep[8])||hintStep?.[2]==="hand"&&!G.cast?hintStep:[null,null,selector,null,null,null,"a",null,null,selector]);
 if(next===3)tip(msg);hintLevel=next
}
if(typeof setInterval==="function")setInterval(hintTick,500);
for(const ev of ["pointerdown","keydown","visibilitychange"])document.addEventListener(ev,resetIdle,true);

function lessonCard(ix){
 if(!G?.intro)return true;
 if(G.intro===207&&G.dh?.size)return false;
 const p=G.p[0];
 if(G.turn||G.over||G.busy||!G.allow||ix<0||!p.hand[ix])return false;
 if(G.intro===2&&G.allow==="n:cri"&&!seenN(G))return false;
 if(G.intro===1&&G.mt===2&&G.allow==="n:cri"&&!G.p[1].board.some(c=>c.src?.some(x=>x.cid==="n:pel")))return false;
 const other=G.union?.t===2&&G.union.b;
 return ix===p.hand.findIndex(c=>c.land?G.allow==="land"&&(!other||c.el===other):c.cid===G.allow)
}
function fullAttack(){return G.allow==="atk"&&!!G.decl?.size&&G.p[0].board.every(c=>!c.can||G.decl.has(c.id))}
function markLesson(){
 if(!G.intro)return;
 document.querySelectorAll("#hand .c[data-k]").forEach(el=>el.classList.toggle("lessonWait",!lessonCard(+el.dataset.k.slice(1))));
 document.querySelectorAll("#side button").forEach(el=>{
 const a=el.dataset.a;
 if(a==="end"||a==="dgo"){el.disabled=a==="end"?!iOK("end"):!fullAttack();el.classList.toggle("hlg",!el.disabled)}
 });
 if(fourthLocked()&&G.allow===G.lsp)document.querySelector('#eb [data-k="e'+fourthTarget()?.id+'"]')?.classList.add("hlg");
 if(!iOK("atk")&&!G.block)document.querySelectorAll("#pb .rdy").forEach(el=>el.classList.remove("rdy"))
}
function speak242(host,text,help=""){
 const prior=host.querySelector(".talk242");
 if(prior&&prior.speaker242===G&&prior.message242===text+help){
  if(!motion204())prior.finish242();
  return
 }
 const animate=motion204();
 host.innerHTML="<div class='talk242"+(animate?" enter242 typing242":"")+"'><div class='face242'><img alt='' src='art/prospecteur-215.webp'></div><div class='speech242'><strong>Le Prospecteur</strong><span class='words242'></span><span class='rest242'>"+esc(text)+"</span>"+help+"</div></div>";
 const panel=host.firstElementChild,box=panel.querySelector(".speech242"),words=panel.querySelector(".words242"),rest=panel.querySelector(".rest242");
 panel.speaker242=G;panel.message242=text+help;
 let timer,pos=0;
 function finish(){
  clearTimeout(timer);
  words.textContent=text;rest.textContent="";
  panel.classList.remove("typing242");
  box.removeAttribute("role");box.removeAttribute("tabindex");box.removeAttribute("aria-label");
  box.onclick=box.onkeydown=null
 }
 panel.finish242=finish;
 if(!animate){finish();return}
 box.setAttribute("role","button");box.tabIndex=0;
 box.setAttribute("aria-label","Le Prospecteur. "+text+" Afficher toute la réplique.");
 box.onclick=event=>{event.stopPropagation();finish()};
 box.onkeydown=event=>{if(event.key==="Enter"||event.key===" "){event.preventDefault();box.onclick(event)}};
 function advance(){
  if(!panel.isConnected)return;
  if(host.style.display==="none"||!motion204()||++pos>=text.length){finish();return}
  words.textContent=text.slice(0,pos);rest.textContent=text.slice(pos);
  timer=setTimeout(advance,/[.!?…]/.test(text[pos-1])?185:text[pos-1]===","?85:24)
 }
 timer=setTimeout(advance,360)
}
function tut(){resetGuide();const bx=$("tu");document.querySelectorAll(".hl,.hlg").forEach(x=>x.classList.remove("hl","hlg"));
 if(!G||!G.tut||G.over||$("ov").style.display=="flex"||$("home").style.display=="flex"||(guidanceOff()&&!G.intro&&!G.libre&&!G.rocaille)){bx.style.display="none";return}
 if(G.union?.talk){unionBubble(bx);return}
 const me=G.p[0],en=G.p[1];G.tt=G.tt||{};const TL=G.rocaille||G.libre?freeSteps(G):G.intro===310?unionSteps(G,me):G.intro===207?routeLesson207(G,me):G.intro===4?fourthLesson(G,me):G.intro===320?profSteps(G,me):G.intro===3?thirdSteps:G.tut==10?TUS10.concat(TUS):G.tut==8?TUS8.concat(TUS):G.tut==9?TUS9.concat(TUS):G.tut==7?TUS7:G.tut==6?TUS6.concat(TUS):G.tut==5?TUS5:G.tut==4?TUS0:G.tut==2?TUS2:G.tut==3?TUS3:TUS;
 if(G.tcur){const c0=TL.find(s=>s[0]==G.tcur);if(c0&&c0[6]=="a"&&!c0[1](G,me,en))G.tt[G.tcur]=1}
 // Sans tutoriel, passer les explications. Les bulles qui imposent une action restent affichées.
 const silent=guidanceOff();
 let st=TL.find(s=>{
  if(G.tt[s[0]]||!s[1](G,me,en))return false;
  if(silent&&s[6]!=="a"&&s[0]!=="unionDone"){G.tt[s[0]]=1;return false}
  return true;
 })||(G.intro&&![4,207,310,320].includes(G.intro)?coach(G,me,en):null);
 if(G.block&&G.tut===5&&G.block.att?.length===1){
  const ready=Object.keys(G.block.by).length>0;
  st=ready?["blk",null,"#side [data-a=bok]","e","🛡️ Blocage prêt","Le bouclier indique que ta créature protège ton héros. Touche « Valider » en bas à droite. Les deux créatures se frapperont en même temps.","a",null,"block"]:
    TUS5.find(s=>s[0]==="blk").slice();
  if(!ready)st[7]=()=>{const c=me.board.find(canBlk);return c?'#pb .c[data-k="b'+c.id+'"]':null};
 }
 if(st&&(G.intro||G.libre||G.rocaille)&&st[8]==="atk"&&G.decl?.size===me.board.filter(c=>c.can).length)st=st.map((v,i)=>i===2?"#side [data-a=dgo]":v);
 if(!st){bx.style.display="none";G.tcur=null;G.allow=null;markLesson();return}
 G.tcur=st[0];G.allow=st[6]=="a"?st[8]||null:null;syncProspectorGuide();markLesson();const h=/^[#.\[]/.test(st[2])?document.querySelector(st[2]):$(st[2]);if(h)h.classList.add("hl");if(st[7]){const z=st[7](G,me,en),ze=z&&document.querySelector(z);if(ze)ze.classList.add("hlg")}if(st[8]=="atk")me.board.filter(c=>c.can&&!(G.decl&&G.decl.has(c.id))).forEach(c=>{const ze=document.querySelector('#pb .c[data-k="b'+c.id+'"]');if(ze)ze.classList.add("hlg")})
 // La pioche est d’abord en attente, puis en animation même quand la file est vide.
 if((st[0]==="hit2"||st[0]==="drew")&&(G.dq?.length||DRW)){
  bx.style.display="none";bx.innerHTML="";G.tcur=null;return
 }
 if(G.intro===4&&(!st[5]||G.cast)){
  hintStep=silent?null:st;bx.style.display="none";bx.innerHTML="";
  if(h&&st[2]==="hand")h.classList.remove("hl");
  return
 }
 // Le dialogue accompagne la carte jouable, même lorsque les conseils sont coupés.
 const story=(st[0]==="pro"||st[0]==="localPro")&&awaitsEnergy221(me);
 if(story||G.intro===207){
  bx.style.pointerEvents="none";bx.style.top="auto";bx.style.transform="";
  bx.style.bottom=Math.max(8,innerHeight-$("hand").getBoundingClientRect().top+8)+"px";
  if(story)bx.classList.add("story216");
  const help=G.intro===1?"<small class='help216'>Fais glisser le Prospecteur sur le plateau.</small>":"";
  bx.style.display=story&&!G.dh?.size?"block":"none";
  if(bx.style.display==="block")speak242(bx,"« "+prospectorStory221(G.map.e)+" »",help);
  else bx.innerHTML="";
  return
 }
 if(silent)G.readPage=0;
 if(st[0].startsWith("look")){readLesson(st[0],me,bx);return}
 if(st[0]==="goal"||st[0]==="ownGoal")h?.classList.add("spot203");
 const ps=st[3],hd=$("hand"),hb=hd&&hd.getBoundingClientRect?Math.max(8,Math.round(innerHeight-hd.getBoundingClientRect().top+6)):8;
 const elT=ps=="e"&&$("el")?Math.max(8,Math.round($("el").getBoundingClientRect().top)):0;bx.style.top=ps=="e"?elT+"px":ps=="t"?"56px":ps=="m"?"30%":ps=="c"?"50%":ps=="l"?"52%":"auto";bx.style.bottom=ps=="b"?"8px":ps=="h"?hb+"px":"auto";bx.style.transform=ps=="c"?"translateY(-50%)":"";
 const ac=st[6]=="a";bx.style.pointerEvents=ac?"none":"";
 const msg202=typeof st[5]=="function"?st[5](G,me,en):tr(st[5]);

 bx.innerHTML="<b class='h'>"+(silent?"":"Tutoriel · ")+tr(typeof st[4]==="function"?st[4]():st[4]).replace(/^⚡/,nrgI())+"</b>"+msg202+(ac?"":"<button data-a='tuok'>"+tr("Compris")+"</button>");bx.style.display="block";if(fourthLocked()&&G.allow===G.lsp)tuPlace(bx,[document.querySelector("#eb .hlg")]);
 else if(!(ac&&st[2]=="hand"))tuPlace(bx,[h,document.querySelector(".hlg")]);hintStep=ac?st:null}
function tuPlace(bx,els){const R=els.filter(Boolean).map(e=>e.getBoundingClientRect()).filter(r=>r.width&&r.height);if(!R.length)return;const t=Math.min(...R.map(r=>r.top)),b=Math.max(...R.map(r=>r.bottom)),bh=bx.offsetHeight,H=innerHeight,m=8,top0=52,dn=H-b-m,up=t-top0-m;
 let y;if(dn>=bh)y=b+m;else if(up>=bh)y=t-bh-m;else y=dn>up?Math.max(top0,H-bh-m):top0;bx.style.top=Math.round(Math.max(top0,Math.min(H-bh-m,y)))+"px";bx.style.bottom="auto";bx.style.transform=""}
const ELA={feu:"le Feu",eau:"l’Eau",terre:"la Terre",air:"l’Air"};
function walker212(){return SV.avatar==="f"?"art/fille-212.webp":"art/gars-212.webp"}
function askAvatar212(){
 $("ov").className="intro";
 $("ovb").innerHTML="<h2>À quoi ressembles-tu ?</h2><div class='pair212'>"+
 [["m","avatar210","Aventurier"],["f","portrait-212","Aventurière"]].map(([id,file,name])=>"<button data-a='portrait212' data-v='"+id+"'><img src='art/"+file+".webp' alt='"+name+"'></button>").join("")+
 "</div>";
 $("ov").style.display="flex"
}
function introName(){
 const value=($("inm")?.value||"").trim().slice(0,16);
 return /[^\s\u200B-\u200F\u2060]/.test(value)?value:""
}
function tutIntro(n,e0){const nm=esc(pname()==tr("Toi")?tr("voyageur"):pname()),e=e0||SV.ord[0];let h="";
 if(n==0){
  h="<p><label for='inm'>"+tr("Quel est ton nom ?")+"</label></p><input id='inm' required maxlength='16' autocomplete='off' placeholder='"+esc(tr("Ton prénom"))+"'><p class='bt'><button id='introContinue' data-a='inx' disabled>"+tr("Continuer")+"</button></p>"}
 else if(n==1)h="<div class='ie ie4'>"+["feu","eau","terre","air"].map(e=>unkI([e])).join("")+"</div><h2>"+tr("Voici Avva, {0}.",nm)+"</h2><p>"+tr("Il y a bien longtemps, quatre forces ont façonné ce monde : le Feu, l’Eau, la Terre et l’Air. Aujourd’hui, leur équilibre vacille.")+"</p><p class='bt'><button data-a='tnext' data-n='2'>"+tr("En avant !")+"</button></p>";
 else if(n===2&&PORT_ONLY)h="<h2>Port-Écume</h2><p>« C’est dans la cité de l’Eau que commence ton aventure. »</p><p class='bt'><button class='big' data-a='tel' data-e='eau'>Entrer à Port-Écume</button></p>";
 else if(n==2)h="<h2>"+tr("Dis-moi, {0}… quel est ton élément ?",nm)+"</h2><p>"+tr("Choisis celui qui t’appelle. Tu apprendras les autres plus tard.")+"</p>"+elPick("tel");
 else if(e){
  const scroll=SV.ord.length===1&&e===SV.ord[0]&&!SV.ex[e]&&!SV.cr&&!H.sgS;
  const home=scroll&&e==="eau",name=ELA[e][0].toUpperCase()+ELA[e].slice(1);
  h=(scroll?"<p>« "+name+"… Alors ton histoire commence "+(home?"chez toi, ":"")+"à <b>"+VIL[e]+"</b>. »</p>"+
     // Au départ de l'Eau, la carte et le parchemin attendent tous les deux à l’Académie.
     (home?"<p>« Les apprentis de dernière année du village sont attendus à l’Académie aujourd’hui. Un cours théorique aura lieu à la bibliothèque. »</p>":"<p>« Prends cette carte d’Avva. Elle ne montre que les chemins que tu es prêt à emprunter. »</p>")+
     (home?"":"<p>« Et garde ce parchemin, il t’aidera pendant ta quête. »</p>"):
     "<h2>"+VIL[e]+"</h2><p>« "+name+" t’attend. À toi d’apprendre à le maîtriser. »</p>".replace("à le maîtriser",["eau","terre"].includes(e)?"à la maîtriser":"à le maîtriser")+
     (!SV.nt&&e===SV.ord[2]?"<p><small>Ta première partie t’apprendra les forces et les faiblesses des éléments.</small></p>":""))+
    "<p class='bt'><button class='big' data-a='igo'>"+(scroll&&!home?"Prendre la carte":"En route !")+"</button></p>"
 }
 $("ov").className="intro";$("ovb").innerHTML=h;$("ov").style.display="flex";
 if(n==0)$("inm").oninput=()=>{$("introContinue").disabled=!introName()}
}
function lvlQ(n){let h="";
 if(n==0)h="<div class='ie'>🃏</div><h2>"+tr("Avant de commencer…")+"</h2><p>"+tr("As-tu déjà joué à des jeux de cartes ?")+"</p><p class='bt col'><button data-a='lvq' data-n='1'>🌱 "+tr("Je débute")+"</button><button data-a='lvq' data-n='2'>🃏 "+tr("J’ai quelques notions")+"</button><button data-a='lvq' data-n='3'>🏆 "+tr("Je suis expert")+"</button></p>";
 else if(n==1)h="<div class='ie'>🌱</div><h2>"+tr("Parfait !")+"</h2><p>"+tr("Je vais te montrer les bases en une petite partie d’entraînement, avec un deck de 20 cartes. Ça ne prend que quelques minutes.")+"</p><p class='bt'><button class='big' data-a='mini'>"+tr("C’est parti\u00a0!")+"</button></p>";
 else if(n==2)h="<div class='ie'>🃏</div><h2>"+tr("Très bien !")+"</h2><p>"+tr("Veux-tu une petite partie d’entraînement pour voir les règles, ou partir directement à l’aventure ? Ta première partie d’aventure sera guidée.")+"</p><p class='bt col'><button data-a='mini'>"+tr("Petit entraînement")+"</button><button class='g' data-a='advgo'>"+tr("Partir à l’aventure")+"</button></p>";
 else h="<div class='ie'>🏆</div><h2>"+tr("Bienvenue, expert !")+"</h2><p>"+tr("Ta première partie d’aventure est guidée pas à pas. Tu préfères garder ces explications, ou jouer directement ?")+"</p><p class='bt col'><button data-a='advgo'>"+tr("Garder le tutoriel")+"</button><button class='g' data-a='advnt'>"+tr("Jouer sans tutoriel")+"</button></p><p><small>"+tr("Tu pourras réactiver les bulles d’aide dans les Paramètres.")+"</small></p>";
 $("ov").className="intro";$("ovb").innerHTML=h;$("ov").style.display="flex"}
function startMini(){$("ov").style.display="none";init(["feu"],null,["air"]);const me=G.p[0],en=G.p[1],mk=L=>L.map(id=>cardById(id));
 me.hand=mk(["l:feu","l:feu","n:pes","s:feu:bdf","n:pes"]);me.deck=mk(["l:feu","l:feu","n:pel","n:pel","n:pel","n:pel","s:feu:fou","n:sag","l:feu","n:ele","n:ele","l:feu","s:feu:bdf","l:feu","l:feu"]);me.hsz=5;me.disc=[];me.hand.forEach(c=>c.fx="drw");
 en.hand=mk(["l:air","l:air","n:pes","n:pes"]);en.deck=mk(["l:air","n:pes","l:air","n:pel","n:pes","l:air","n:pel","l:air","n:pes","l:air","l:air","n:esp","l:air"]);en.hsz=4;en.disc=[];en.hp=en.lifeStart=2;
 G.mini=1;G.mt=0;G.tut=4;G.tt={};G.tcur=null;keepHand()}
function miniEnd(w){$("ov").className="intro";$("ovb").innerHTML="<div class='ie'>"+(w?"🎉":"🌱")+"</div><h2>"+tr(w?"Bravo !":"Pas grave !")+"</h2><p>"+tr(w?"Tu connais maintenant les bases : le plateau, la pioche, les énergies, les créatures, les sorts, la défausse et l’attaque.":"L’important, c’est d’avoir vu les bases : énergies, créatures, attaques, blocages et sorts.")+"</p><p class='bt col'><button class='big' data-a='minidone'>"+tr("Partir à l’aventure")+"</button><button class='g' data-a='mini'>"+tr("Recommencer l’entraînement")+"</button></p>";$("ov").style.display="flex"}
const tutDone=()=>{try{gameStore.setItem("elt","1")}catch(e){}};
const T2=[["⚗️ L’art de la fusion", "Tu maîtrises maintenant deux éléments. Une fusion combine deux créatures compatibles de ta main en une seule créature. À toi de découvrir ce qui naît de ces mélanges…", ""]];
const FAM=[["air+eau","❄️ Glace"],["eau+feu","♨️ Vapeur"],["feu+terre","🌋 Lave"],["air+feu","⚡ Foudre"],["eau+terre","🌱 Bois"],["air+terre","🏜️ Sable"]];
function tutIntro2(){const s=T2[0];$("ov").className="";
 $("ovb").innerHTML="<h2>"+tr(s[0])+"</h2><p>"+tr(s[1])+"</p><p>"+tr(SV.nt?"Ta prochaine partie se joue avec tes deux éléments : {0}.":"Ta prochaine partie se joue avec tes deux éléments : {0}. Je te guide pas à pas.",SV.ord.slice(0,2).map(e=>EL[e][1]+" "+tr(EL[e][0])).join(" + "))+"</p><p class='bt'><button class='g' data-a='tskip'>"+tr("Plus tard")+"</button><button data-a='fgo'>"+tr("Commencer")+"</button></p>";
 $("ov").style.display="flex"}
function showHome(tab){$("lossNotice").hidden=true;document.documentElement.classList.remove("duel256");resetGuide();tipNode?.remove();const changed=tab&&tab!==H.tab;
 if(tab)H.tab=tab;
 if(changed&&!DVOFF)$("hb").animate?.([{opacity:.55},{opacity:1}],{duration:165,easing:"ease-out"});
 resetPairs();if($("pv").classList.contains("rv")){pvHide();document.body.classList.remove("rvl")}$("ov").style.display="none";$("home").style.display="flex";homeR()}
function bookHeader(){
 const editing=H.tab==="decks"&&H.dt==="new",draft=H.ed&&!H.ed.adv;
 const label=H.tab==="cards"?"Bibliothèque":H.tab==="set"?"Paramètres":editing?(draft?"Modifier le deck":"Créer un deck"):"Mes decks";
 const create=H.tab==="decks"&&fpOk()&&!editing?"<button data-a='dtab' data-t='new'>"+(draft?"Reprendre":"+ Créer")+"</button>":"";
 return "<div><h1>"+label+"</h1></div>"+create
}
function bookTile(action,els,name,total,tag,label){
 const type=els.length===2?Object.keys(TYP).find(t=>TYP[t].k===key(...els)):els[0];
 const file=type&&ART[slug(moName("esp",type))]||"dos-mir-bronze.webp?b=295";
 return "<button class='book' "+action+"><span class='bookArt' style='--cover:url(art/"+file+")'>"+(tag?"<em>"+tag+"</em>":"")+"<strong>"+esc(name)+"</strong><small>"+total+(total===40?" cartes":" / 40 cartes")+"</small></span><span>"+label+" ›</span></button>"
}
function myShelf(){
 const fusion=hasFusionDeck(),books=[];
 if(fusion)books.push(bookTile("data-a='dopen' data-k='fusion'",fusionEls(),CB[fusionPair()][0],dkN(fusionDeck()),"AVENTURE",fusionExtras().length?"Modifier":"Voir"));
 for(const e of SV.ord){
  if(fusion&&usesFusionDeck(e))continue;
  books.push(bookTile("data-a='advdk' data-e='"+e+"'",advEls(e),EL[e][0],dkN(advDeck(e)),fusion?"":"AVENTURE",compF(e)?"Modifier":"Voir"))
 }
 for(const d of DK)books.push(bookTile("data-a='dopen' data-k='m"+d.id+"'",d.els,d.name,dsum(d.cnt).tot,"","Modifier"));
 const resume=H.ed&&!H.ed.adv;
 return "<div class='shelf'>"+books.join("")+"<button class='blankBook' data-a='dtab' data-t='new'><span>"+(resume?"↗":"+")+"</span><b>"+(resume?"Reprendre":"Créer un deck")+"</b><small>"+(resume?"Continuer la modification":"Choisir mes éléments")+"</small></button></div><button class='textLink' data-a='dtab' data-t='base'>Ou partir d’un modèle ›</button>"
}

function homeR(){if(H.tab==="play")H.tab="map";const paper=["cards","set","decks"].includes(H.tab);$("home").classList.toggle("folio",paper);$("hh").innerHTML=paper?bookHeader():lvCard();$("hb").innerHTML=H.tab=="cards"?collectionPage():H.tab=="map"?mapTab():H.tab=="set"?setTab():H.tab=="decks"?decksTab():mapTab();$("tabs").innerHTML=TABS.filter(([k])=>k=="map"||k=="set"||(k=="cards"&&cdOk())||(k=="decks"&&cdOk())).map(([k,i,n])=>"<button data-a='tab' data-t='"+k+"' class='"+(H.tab==k?"on":"")+"'><span>"+i+"</span>"+tr(n)+"</button>").join("");if(testMode&&H.tab!=="set")$("hh").insertAdjacentHTML("beforeend",testExit());else if(H.tab==="set")showOwnerTool()}
function deckList(){const out=[];
 LANDS.forEach(e=>out.push({t:"base",k:e,name:tr("Deck")+" "+tr(EL[e][0]),els:[e]}));
 Object.keys(CB).forEach(k=>out.push({t:"base",k,name:tr("Deck")+" "+tr(CB[k][0]),els:k.split("+")}));
 DK.forEach(d=>out.push({t:"mine",k:String(d.id),name:d.name,els:d.els,cnt:d.cnt}));
 out.forEach(d=>{d.lock=!deckOk(d.els);d.ic=elIc(d.els)});return out}
// ----- map tab
function deRev(a,cb){const e=a.dataset.e,s=a.querySelector('span'),pa=a.parentNode;if(!s||!s.animate){cb();return}pa.style.pointerEvents='none';a.style.zIndex=5;s.animate([{transform:'scale(1) rotate(0)',opacity:1},{transform:'scale(0) rotate(180deg)',opacity:0}],{duration:380,easing:'ease-in',fill:'forwards'}).onfinish=()=>{s.innerHTML=icoS(e);s.animate([{transform:'scale(0)',opacity:0},{transform:'scale(1.4)',opacity:1,offset:.6},{transform:'scale(1)',opacity:1}],{duration:480,easing:'ease-out',fill:'forwards'});a.style.borderColor=LZC[e];a.animate([{boxShadow:'0 0 0 0 '+LZC[e]},{boxShadow:'0 0 26px 8px '+LZC[e]},{boxShadow:'0 3px 8px #0004'}],{duration:900});const r=document.createElement('div');r.className='lzr';r.style.borderColor=LZC[e];a.appendChild(r);setTimeout(()=>r.remove(),700)};setTimeout(()=>{pa.style.pointerEvents='';cb()},1250)}
function elPick(act){const P={eau:[50,13],feu:[87,50],air:[50,87],terre:[13,50]},R=36,pt=g=>(50+R*Math.cos(g*Math.PI/180)).toFixed(1)+" "+(50+R*Math.sin(g*Math.PI/180)).toFixed(1),arc=(a,b)=>"<path d='M"+pt(a)+" A"+R+" "+R+" 0 0 1 "+pt(b)+"' fill='none' stroke='#9a6a2a' stroke-width='2.2' marker-end='url(#ah)'/>";
 return"<div class='dia'><svg viewBox='0 0 100 100'><defs><marker id='ah' viewBox='0 0 10 10' refX='6' refY='5' markerWidth='4' markerHeight='4' orient='auto'><path d='M0 0L10 5L0 10z' fill='#9a6a2a'/></marker></defs>"+arc(-66,-24)+arc(24,66)+arc(114,156)+arc(204,246)+"</svg><small class='dl'>"+tr("La flèche part de l’élément qui domine.")+"</small>"+LANDS.map(e=>{const q=P[e],dn=SV.ord.includes(e)&&act!="tel";return"<button class='g de' data-a='"+act+"' data-e='"+e+"'"+(dn?" disabled":"")+" style='left:"+q[0]+"%;top:"+q[1]+"%'><span>"+(dn?icoS(e):unkI([e]))+"</span><b>"+tr(EL[e][0])+"</b>"+(dn?"<i>✔</i>":"")+"</button>"}).join("")+"</div>"}
function firstFork(e){
 return SV.ord.length===1&&SV.ord[0]===e&&SV.ex[e]===9&&forkOk(e)
}
// Coordonnées des épingles, en pourcentage de chaque planche.
// Port-Écume V46 — centres des rencontres et positions du voyageur en % du parchemin.
const port46={
 route:[[61,60],[34,54.8],[55,45.4],[23,42],[68,36],[23,29.8],[61,24.5],[26,20],[49,16.9]],
 walk:[[58,65],[56,57.4],[80,51],[38,45.7],[45,39.6],[48,33.2],[39,27],[45,22.4],[30,18.9]],
 later:[[35.5,73.6],[61,60],[55,45.4],[61,24.5],[49,16.9]],
 returnWalk:[[72,95.6],[59,70],[79,51],[23,29.8],[26,20]]
};
// Coordonnées de la V89 dans la grille 512 × 1536 de la carte annotée.
const braise89=(()=>{
 const point=(x,y)=>[x*100/512,y*100/1536];
 const route=[[292,971],[205,858],[365,793],[463,687],[247,606],[196,503],[432,390],[99,304],[255,209]].map(([x,y])=>point(x,y));
 const forge=point(186,1281),entry=point(104,1490),gate=point(249,1126);
 const walk=[[202,1000],[344,934],[282,824],[350,753],[393,654],[61,548],[294,468],[255,344],[174,270]].map(([x,y])=>point(x,y));
 return {route,forge,entry,gate,walk,prospector:point(183,1016),cross:point(244,263),exit:point(169,272),
  later:[forge,route[0],route[2],route[6],route[8]],returnWalk:[entry,gate,walk[2],walk[6],walk[8]]};
})();
// Repères mesurés sur la carte de Brisevent (724 × 2172).
const briseVent=(()=>{
 const pt=([x,y])=>[x/7.24,y/21.72];
 const route=[[415,1160],[451,1048],[335,951],[225,850],[505,741],[200,654],[473,511],[222,421],[357,257]].map(pt);
 const walk=[[499,1247],[360,1113],[430,1023],[339,916],[368,800],[363,703],[313,613],[389,473],[291,372]].map(pt);
 const mill=pt([211,1510]),entry=pt([353,2089]),gate=pt([406,1354]);
 return {route,walk,mill,entry,gate,prospector:pt([338,1262]),cross:pt([368,337]),exit:pt([261,394]),
  later:[mill,route[0],route[2],route[6],route[8]],returnWalk:[entry,gate,walk[2],walk[6],walk[8]]};
})();
// Repères de Rochemine mesurés sur une réduction de 520 × 1560 de la carte C14-B.
const rochemine=(()=>{
 const pt=(x,y)=>[x/5.2,y/15.6],points=list=>list.map(([x,y])=>pt(x,y));
 const route=points([[155,793],[329,726],[185,675],[128,550],[316,519],[193,480],[56,343],[155,278],[260,218]]);
 const walk=points([[255,820],[240,752],[265,697],[195,605],[238,545],[260,490],[106,397],[98,300],[216,277]]);
 const mine=pt(248,1126),entry=pt(344,1480),gate=pt(265,894);
 return {route,walk,mine,entry,gate,prospector:pt(218,818),cross:route[8],exit:walk[8],replay:pt(350,237),
 later:[mine,route[0],route[2],route[5],route[8]],returnWalk:[entry,gate,walk[2],walk[5],walk[8]]};
})();
const routes209={
 feu:braise89.route,
 eau:port46.route,
 terre:rochemine.route,
 air:briseVent.route
};
function airVillage211(){
 if(MAPOFF)return "";
 const mills=[[187,1006,52,13,-16],[526,928,42,11,26],[337,1199,53,15,0],[178,1371,96,19,45]];
 const blade="<path d='M0 0V-97 M-5 -17L-14 -96H14L5 -17Z' fill='#fff2d5' stroke='#713b1c' stroke-width='3'/><path d='M0 -17V-96 M-13 -79H13 M-11 -62H11 M-9 -45H9 M-7 -29H7' stroke='#b37642' stroke-width='1.3'/>";
 const vanes=[0,90,180,270].map(a=>"<g transform='rotate("+a+")'>"+blade+"</g>").join("");
 const rotor=([x,y,r,d,a])=>"<g transform='translate("+x+" "+y+") scale("+r/100+") rotate("+a+")'><g class='sails210' style='--turn:"+d+"s'>"+vanes+"</g><circle r='8' fill='#c28f50' stroke='#512d19' stroke-width='3'/><circle r='3' fill='#482919'/></g>";
 const flag=(x,y,d)=>"<g transform='translate("+x+" "+y+")'><path fill='#fff9ed' stroke='#936345' stroke-width='1.3'><animate attributeName='d' dur='"+d+"s' repeatCount='indefinite' values='M0 0 Q26 -6 50 6 T98 10 Q74 22 50 14 T0 21Z;M0 0 Q26 6 50 3 T98 16 Q74 24 50 17 T0 21Z;M0 0 Q26 -6 50 6 T98 10 Q74 22 50 14 T0 21Z'/></path></g>";
 const flock="<g fill='#573f32'><animateTransform attributeName='transform' type='translate' values='-60 870;810 522' dur='32s' repeatCount='indefinite'/><path d='M0 0q8 1 11 6q6 -5 14 -4q-9 2 -14 8Q7 4 0 0M-18 17q6 0 9 4q6 -4 11 -3l-11 6z'/></g>";
 return "<svg class='wind210' viewBox='0 0 724 2172' aria-hidden='true'><image href='art/brisevent-moulins.webp' y='860' width='724' height='724'/>"+mills.map(rotor).join("")+flag(237,1866,3.2)+flag(467,1867,3.8)+flock+"</svg>"
}
function paint209(e){
 return "--atlas:url(art/atlas-"+(["feu","eau"].includes(e)?"87c728":"2e70a")+".webp);--side:"+(["eau","air"].includes(e)?"100%":"0%")+";--tone:"+EL[e][2]
}
function crest209(e){
 return "<svg viewBox='0 0 100 100' aria-hidden='true'><path d='"+ENS[e]+"' stroke='currentColor' stroke-width='10' stroke-linejoin='round' stroke-linecap='round' fill='none'/></svg>"
}
// Le premier élément garde sa visite et ses duels d'initiation.
const villageLessons={
 feu:{
  place:"la forge",action:"Lire les braises",
  scene:"Le forgeron écarte les cendres avec sa pince. Des signes apparaissent sur les braises.",
  words:"Approche. Ici, on apprend à lire dans le feu. Suis ces signes du doigt et laisse la chaleur te rendre tes forces.",
  again:"Le forgeron te salue. Dans le foyer, les braises dessinent encore les signes de ton sort."
 },
 eau:{
  place:"le puits",action:"Puiser de l’eau",
  scene:"Sur la place, un pêcheur remonte un seau du puits. L’eau est douce et claire, à deux pas de la mer.",
  words:"Laisse l’eau se calmer. Quand elle redevient claire, regarde le fond. Tu vois le signe ? Trace-le à la surface avant de boire.",
  again:"Le pêcheur te fait signe depuis la place. Au fond du puits, l’eau est toujours aussi claire."
 },
 terre:{
  place:"la galerie des racines",action:"Toucher les racines",
  scene:"Un mineur abaisse sa lampe. Une racine épaisse traverse la galerie et fend la roche.",
  words:"Pose la main ici. Tu sens cette pulsation ? Suis-la jusqu’au bout de tes doigts. C’est comme ça qu’on retrouve ses forces sous la montagne.",
  again:"Le mineur a dégagé un passage autour de la racine. Tu reconnais sa pulsation sous ta paume."
 },
 air:{
  place:"le moulin",action:"Suivre le souffle",
  scene:"La meunière ouvre un volet. Chaque tour des ailes fait chanter une flûte suspendue à la fenêtre.",
  words:"Écoute bien. Entre deux notes, le vent reprend son souffle. Respire avec lui. Tu entendras la mélodie avant même que les ailes tournent.",
  again:"La meunière ouvre le volet en te voyant. Tu fredonnes les premières notes avant que la flûte se mette à chanter."
 }
};
// Quêtes des villages. Chaque villageois attend une denrée d'un autre village.
// Les indices restent sans explication : ne jamais dire au joueur pourquoi les routes sont vides.
// {x|y} : accord selon le personnage choisi, aventurier ou aventurière.
// SV.q[e] : 0 inconnue, 1 promise, 2 denrée en poche, 3 rapportée.
const QUESTS={
 feu:{
  place:"la forge",who:"Le forgeron",to:"au forgeron",gift:"Donné par le forgeron",
  from:"air",item:"Du blé",icon:"ble",
  note:"« Même les livraisons de blé mettent du temps à arriver. »",
  ask:["« Salut {l’ami|l’amie} ! Tu voyages ? Par les temps qui courent, tu es bien {courageux|courageuse}… »","« Même les livraisons de blé mettent du temps à arriver. Si tu passes par les moulins, rapporte-nous-en. »"],
  crystal:["« Tiens, prends ce petit cristal avec toi, il te sera utile dehors. »"],
  give:["« Des hameçons pour Port-Écume ? J’en ai une boîte toute prête. Quelqu’un devait venir la chercher, mais personne n’est passé… »"],
  back:["« Te revoilà, {l’ami|l’amie} ! Et avec le blé ! Tu n’as pas eu d’ennuis en route, au moins ? »"],
  wait:["« Toujours sur les routes, {l’ami|l’amie} ? Fais bien attention à toi. »"],
  done:["« Sers-toi, {l’ami|l’amie}, le pain est encore chaud ! »"]
 },
 air:{
  place:"le grand moulin",who:"La meunière",to:"à la meunière",gift:"Donné par la meunière",
  from:"terre",item:"Une meule en pierre",icon:"meule",
  note:"« Ma meule s’est fendue, et la nouvelle devait arriver de Rochemine. »",
  ask:["« Oh, bonjour ! On ne voit plus grand monde monter jusqu’ici… »","« Ma meule s’est fendue, et la nouvelle devait arriver de Rochemine. Si tu passes par la mine, tu me la rapportes ? »"],
  crystal:["« Tiens, prends ce cristal. Je serai plus tranquille si tu l’as avec toi. »"],
  give:["« Du blé pour Braiseval ? Prends ce sac, va ! J’en ai de côté depuis un moment, plus personne ne passe le chercher… »"],
  back:["« Ma meule ! Oh, écoute, le moulin tourne de nouveau… Et toi, tu n’as rien ? Montre-moi tes mains. »"],
  wait:["« Toujours pas de meule… Ne prends pas de risques pour moi, surtout. »"],
  done:["« Entre, entre ! Il y a toujours un bol pour toi, ici. »"]
 },
 terre:{
  place:"la mine",who:"Le mineur",to:"au mineur",gift:"Donné par le mineur",
  from:"eau",item:"Du poisson séché",icon:"poisson",
  note:"« Le poisson séché de Port-Écume n’arrive plus. »",
  ask:["« Tiens, de la visite ! Ici, c’est soupe tous les soirs : le poisson séché de Port-Écume n’arrive plus. »","« Si tu vas jusqu’à la côte, pense à nous ! »"],
  crystal:["« Et prends ce cristal, on ne sait jamais sur qui on tombe. »"],
  give:["« La meule de Brisevent ? Elle est prête depuis des semaines ! On n’a trouvé personne pour la livrer… »"],
  back:["« Du poisson ! Les gars, venez voir ! … Et tu as fait toute la route {seul|seule} ? »"],
  wait:["« Encore de la soupe, ce soir. Tu en veux un bol avant de repartir ? »"],
  done:["« Ce soir, ce n’est pas de la soupe ! Assieds-toi avec nous. »"]
 },
 eau:{
  place:"le port",who:"Le pêcheur",to:"au pêcheur",gift:"Donné par le pêcheur",
  from:"feu",item:"Des hameçons",icon:"hamecon",
  note:"« J’attends mes hameçons de Braiseval, et rien n’arrive. »",
  // Au départ de l’Eau, il n’a rien demandé : lui en apporter est une surprise.
  surprise:{note:"Une surprise pour le pêcheur : trouver des hameçons à la forge de Braiseval.",back:["« Des hameçons ? Pour moi ? Mais je ne t’avais rien demandé ! »","« Bon… Je sortirai demain. Ou après-demain, on verra. »"]},
  ask:["« Ohé ! Tu viens de loin ? Moi, je reste à quai. »","« J’attends mes hameçons de Braiseval, et rien n’arrive. Si tu passes par la forge, rapporte-les-moi ! »"],
  crystal:["« Prends ce cristal, va. Mieux vaut ne pas partir les mains vides. »"],
  give:["« Du poisson séché pour Rochemine ? Sers-toi, j’en ai plein l’auvent ! La charrette ne vient plus… »"],
  back:["« Mes hameçons ! Je n’y croyais plus. Bon… Je sortirai demain. Ou après-demain, on verra. »"],
  wait:["« Toujours à quai, comme tu vois. Il y a pire, hein ? »"],
  done:["« De beaux hameçons, vraiment ! Je sors bientôt. Dès que ça se calme, au large. »"]
 }
};
// Villages de fusion : un habitant enseigne le sort de la région, puis demande un objet.
// Le village d'où vient l'objet reste à décider : la quête s'ouvre, sans indiquer où chercher.
const CRAFTS={
 "eau+terre":{
  who:"La menuisière",to:"à la menuisière",gift:"Appris à la menuiserie",item:"Une pierre à aiguiser",icon:"pierre",
  note:"« Mes lames ne coupent plus rien. »",
  scene:"Au centre du village, une odeur de bois frais s’échappe de la menuiserie.",
  ask:["« Entre, entre, marche sur les copeaux ! Ça fait du bien d’entendre quelqu’un. »","« Mes lames ne coupent plus rien. Si tu trouves une pierre à aiguiser en chemin, pense à moi. »"],
  spell:"« Tiens, garde ça avec toi. Ici, même le bois coupé refleurit. »"
 },
 "air+eau":{
  who:"Le tailleur de glace",to:"au tailleur de glace",gift:"Appris à l’atelier de taille",item:"Un cordage",icon:"cordage",
  note:"« J’ai de beaux blocs, là-haut, mais plus de cordage pour les descendre. »",
  scene:"Au centre du village, on taille de grands blocs bleus devant l’atelier.",
  ask:["« Attention où tu mets les pieds, ça glisse ! Tiens, donne-moi la main. »","« J’ai de beaux blocs, là-haut, mais plus de cordage pour les descendre. Si tu en trouves un, je suis preneur. »"],
  spell:"« En attendant, prends ça. Le froid rend service, quand on sait lui parler. »"
 },
 "eau+feu":{
  who:"La gardienne des bains",to:"à la gardienne des bains",gift:"Appris aux bains",item:"Un chaudron",icon:"chaudron",
  note:"« Mon grand chaudron est percé, et les bassins refroidissent. »",
  scene:"Au centre du village, les bains fument entre les maisons.",
  ask:["« Oh, un visage ! Avec toute cette vapeur, je t’ai {pris|prise} pour un rideau. »","« Mon grand chaudron est percé, et les bassins refroidissent. Si tu en vois un solide, pense à moi. »"],
  spell:"« Prends ça avec toi. Et quand le brouillard monte, recule d’un pas. »"
 },
 "feu+terre":{
  who:"Le fondeur",to:"au fondeur",gift:"Appris à la fonderie",item:"Du minerai",icon:"minerai",
  note:"« Le feu est prêt, les moules aussi. Il ne manque que le minerai. »",
  scene:"Au centre du village, le métal coule en rigoles dans la fonderie.",
  ask:["« Parle plus fort ! Avec les fourneaux, on ne s’entend pas ! »","« Le feu est prêt, les moules aussi. Il ne manque que le minerai. Si tu en trouves, je t’attends. »"],
  spell:"« Tiens, c’est pour toi. Ne le fais pas tomber sur tes pieds. »"
 },
 "air+feu":{
  who:"La veilleuse",to:"à la veilleuse",gift:"Appris à la tour de cuivre",item:"Des rivets",icon:"rivets",
  note:"« La tour bouge quand le vent se lève, il me manque des rivets. »",
  scene:"Au centre du village, une tour de cuivre bourdonne doucement.",
  ask:["« Ne touche pas la rampe ! … Voilà, maintenant tu peux. »","« La tour bouge quand le vent se lève, il me manque des rivets. Si tu en trouves une poignée, garde-la-moi. »"],
  spell:"« Prends ça. J’en attrape un chaque soir, celui-là est pour toi. »"
 },
 "air+terre":{
  who:"Le verrier",to:"au verrier",gift:"Appris à la verrerie",item:"Une grande toile",icon:"toile",
  note:"« Il me faudrait une bonne toile pour la porte, sinon tout mon verre finit rayé. »",
  scene:"Au centre du village, un four rougeoie au fond de la verrerie.",
  ask:["« Baisse la tête, et ferme vite derrière toi ! Le sable entre partout. »","« Il me faudrait une bonne toile pour la porte, sinon tout mon verre finit rayé. Si tu en vois une sur ta route… »"],
  spell:"« Prends ça, {l’ami|l’amie}. Le sable, autant l’avoir de ton côté. »"
 }
};
// Lue dès le chargement de la sauvegarde, avant CRAFTS : partir des paires déjà définies.
function questKeys(){return [...LANDS,...Object.keys(CB)]}
const questIcons={
 pierre:"<path d='M10 62L62 34L90 48V62L38 90L10 76ZM10 62L38 76L90 48M38 76V90M24 30L34 18M40 24L46 10M14 42L4 34'/>",
 cordage:"<circle cx='46' cy='52' r='36'/><circle cx='46' cy='52' r='24'/><circle cx='46' cy='52' r='12'/><path d='M82 52C82 70 84 80 94 88'/>",
 chaudron:"<path d='M14 40H86M20 40C16 74 32 88 50 88C68 88 84 74 80 40M30 86L24 96M70 86L76 96M14 40V30M86 40V30M38 28C32 20 44 16 38 6M60 28C54 20 66 16 60 6'/>",
 minerai:"<path d='M8 78L22 44L44 34L58 50L66 80L40 90ZM22 44L34 60L58 50M34 60L40 90M66 80L62 58L78 44L94 60L90 82Z'/>",
 rivets:"<path d='M14 34C14 18 44 18 44 34ZM22 34V74H36V34M56 48C56 32 86 32 86 48ZM64 48V88H78V48'/>",
 toile:"<path d='M10 16H90M18 16V74C28 84 38 66 50 76C62 86 72 66 82 76V16M34 16V72M50 16V76M66 16V73M18 44H82'/>",
 ble:"<path d='M50 90V34M50 34C42 26 42 16 50 8C58 16 58 26 50 34ZM50 52C38 52 32 44 32 34C43 35 50 41 50 52ZM50 52C62 52 68 44 68 34C57 35 50 41 50 52ZM50 71C38 71 32 63 32 53C43 54 50 60 50 71ZM50 71C62 71 68 63 68 53C57 54 50 60 50 71Z'/>",
 meule:"<circle cx='50' cy='50' r='38'/><circle cx='50' cy='50' r='9'/><path d='M50 41V12M59 50H88M50 59V88M41 50H12M57 44L77 23M57 57L77 77M43 57L23 77M43 44L23 23'/>",
 poisson:"<path d='M10 50C26 24 56 24 72 50C56 76 26 76 10 50ZM72 50L91 32V68ZM35 34C43 44 43 56 35 66'/><circle cx='25' cy='46' r='2.5'/>",
 hamecon:"<circle cx='62' cy='16' r='8'/><path d='M62 24V62C62 80 50 90 38 90C24 90 16 78 18 60L30 70M18 60L10 74'/>"
};
function questIcon(e){return "<svg viewBox='0 0 100 100' aria-hidden='true'>"+questIcons[(QUESTS[e]||CRAFTS[e]).icon]+"</svg>"}
function cleanQuests(q){
 const out={};
 if(q&&typeof q==="object")for(const e of questKeys()){const n=Math.floor(Number(q[e]));if(n>=1)out[e]=Math.min(3,n)}
 return out
}
function questOpen(e){
 const k=SV.ord.indexOf(e);
 return k===0?!!SV.cr&&(SV.ex[e]||0)>=1:k>0&&SV.ex[e]>4
}
// Dans chaque village : rendre la denrée attendue, recevoir celle d'un autre, puis entendre la demande.
function questNext(e){
 if(!questOpen(e))return null;
 if(SV.q[e]===2)return {kind:"back",quest:e};
 const client=LANDS.find(x=>QUESTS[x].from===e&&SV.q[x]===1);
 if(client)return {kind:"give",quest:client};
 return SV.q[e]?null:{kind:"ask",quest:e}
}
function questLines(lines){
 return lines.map(t=>"<p"+(t[0]==="«"?"":" class='stage277'")+">"+t.replace(/{(.*?)\|(.*?)}/g,SV.avatar==="f"?"$2":"$1").replace(/« | (?=[»?!])/g,x=>x.replace(" ","\u00a0")).replace(/-(?=(le|la|moi|nous|en)\b)/g,"\u2011")+"</p>").join("")
}
// Un quartier de Port-Écume ou du carrefour, centré sur un point de la carte. Le cadre montre 40 % de la largeur.
function portView([x,y],low,land="portN"){
 const {wide=512,tall}=lands[land],at=(v,part,full)=>Math.max(0,Math.min(100,(v/100*full-part/2)/(full-part)*100)).toFixed(1)+"%";
 return "<div class='town209 "+land+"' style='background-position:"+at(x,1,2.5)+" "+at(y,low?.4:.74,2.5*tall/wide)+(low?";height:min(19dvh,125px)":"")+"'></div>"
}
function townView(e){
 if(e==="eau"&&SV.ord[0]==="eau")return "<div class='town209 portN'></div>";
 return "<div class='town209"+(e==="air"?" airTown":e==="eau"?" port46":e==="feu"?" braise89":e==="terre"?" rochemine":"")+"' style='"+paint209(e)+"'>"+(e==="air"?airVillage211():"")+"</div>"
}
// En attendant leurs illustrations, les villages de fusion montrent le symbole de leur région.
function craftView(pair){
 return "<div class='town209 craft311' style='--region:"+CB[pair][2]+"'>"+unkI(pair.split("+"))+"</div>"
}
// La version surprise d’une quête, quand l’habitant n’a rien demandé au joueur.
function questGift(e){return SV.ord[0]===e?QUESTS[e]?.surprise:null}
function questScene(e){
 const next=questNext(e),q=QUESTS[e];
 let words,note="",button="<button class='big' data-a='close'>Retour à la carte</button>";
 if(next){
  const label={back:"Continuer",give:"Merci",ask:"J’irai"}[next.kind];
  words=(next.kind==="back"&&questGift(e)||q)[next.kind];
  if(next.kind==="give")note=questIcon(next.quest)+QUESTS[next.quest].item+" · à rapporter à "+VIL[next.quest];
  if(next.kind==="ask")note="Nouvelle quête sur la carte d’Avva, dans l’onglet Quêtes";
  if(next.kind==="back")note="Quête terminée";
  button="<button class='big' data-a='questStep' data-e='"+e+"' data-k='"+next.kind+"' data-q='"+next.quest+"'>"+label+"</button>"
 }else words=SV.q[e]===3?q.done:q.wait;
 H.bub=0;
 $("ov").className="intro quest277";
 const view=e==="eau"&&SV.ord[0]==="eau"?portView(portScenes.find(s=>s.id==="pecheur").view):townView(e);
 $("ovb").innerHTML=view+"<h2>"+q.who+"</h2><div class='lines277'>"+questLines(words)+"</div>"+
  (note?"<p class='note277'><small>"+note+"</small></p>":"")+"<p class='bt'>"+button+"</p>";
 $("ovb").scrollTop=0;$("ov").style.display="flex"
}
function questStep(e,kind,quest){
 const next=questNext(e);
 if(!next||next.kind!==kind||next.quest!==quest)return;
 SV.q[quest]={ask:1,give:2,back:3}[kind];saveSV();
 if(H.tab==="map")homeR();
 if(questNext(e))questScene(e);
 else{$("ov").style.display="none";$("ov").className=""}
}
function canTravel(e){return !PORT_ONLY&&questOpen(e)&&!(fusionActive()&&fusionState().step<9)}
function questTravel(e){
 if(!canTravel(e))return;
 goTo(e);
 H.me=e;H.mi=null;H.bub=0;showHome("map");focus209();
 const pin=document.querySelector("#scroll209 .quest277[data-e='"+e+"']");
 if(pin)$("scroll209").coastArrive?.(pin);
 questScene(e)
}
function questPin(e,style){
 const next=!!questNext(e);
 return "<button class='won209 quest277"+(next?" due277":"")+"' style='"+style+"' data-a='questVisit' data-e='"+e+"' aria-label='"+esc("Retour à "+VIL[e]+(next?" · on t’attend":""))+"'>"+(next?"!":"<svg viewBox='0 0 40 40' aria-hidden='true'><path d='M6 20L20 7L34 20M10 17V33H30V17M17 33V24H23V33'/></svg>")+"</button>"
}
// Les missions du Conseil, au-dessus des quêtes. Leurs étapes sont celles de portScenes qui portent leur nom (mission), la première ouvre la mission.
const missions=[
 {key:"enquete",title:"Mission de reconnaissance",note:"Partir en binôme à la carrière et faire un rapport au Conseil."},
 {key:"reconnaissance",title:"Le silence de la carrière",note:"Retourner à la carrière en binôme et découvrir pourquoi personne n’a repris le travail."}
];
// L'étape où en est le voyageur. Le deuxième duel termine la dernière mission. Une partie plus ancienne que ces missions n'en montre aucune.
function missionStep(){
 return SV.ord[0]!=="eau"?-1:SV.ex.eau>1?SV.st<7?-1:portScenes.length:portStep()
}
function missionList(){
 const now=missionStep();
 return missions.map(m=>{
  const steps=portScenes.flatMap((s,i)=>s.mission===m.key?[i]:[]);
  return {...m,now,steps,done:now>steps.at(-1)}
 }).filter(m=>m.steps[0]<=now).reverse()
}
// Seules les étapes déjà connues sont écrites.
function missionsTab(){
 return missionList().map(m=>"<article class='questCard missionCard state"+(m.done?3:1)+"'><header><i><svg viewBox='0 0 100 100' aria-hidden='true'><path d='M28 16H82C74 16 74 30 74 30V74C74 84 68 86 62 86H20C28 86 28 76 28 76V28C28 20 22 16 16 18C10 20 10 30 16 30H28M40 36H62M40 50H62M40 64H54'/></svg></i><div><h3>"+m.title+"</h3><small>Le Conseil · "+VIL.eau+"</small></div><em>"+(m.done?"Terminée":PORT_ONLY&&portId()==="nordest"?"En attente":"En cours")+"</em></header>"+
  "<p>"+m.note+"</p><ul>"+m.steps.filter(i=>i<=m.now).map(i=>"<li class='"+(i<m.now?"ok":"now")+"'><b>"+(i<m.now?"✓":"")+"</b>"+(PORT_ONLY&&portScenes[i].id==="nordest"?"La porte nord-est reste fermée.":portScenes[i].quest)+"</li>").join("")+"</ul></article>").join("")
}
function questsTab(){
 const tasks=missionsTab(),quests=questCards();
 return tasks?"<h3 class='journalPart'>Missions</h3>"+tasks+(questKeys().some(e=>SV.q[e])?"<h3 class='journalPart'>Quêtes</h3>"+quests:""):quests
}
function questCards(){
 const list=questKeys().filter(e=>SV.q[e]).sort((a,b)=>[0,2,1,3][SV.q[a]]-[0,2,1,3][SV.q[b]]||SV.ord.indexOf(a)-SV.ord.indexOf(b));
 if(!list.length)return "<div class='questCard'><h3>Aucune quête pour l’instant</h3><small>Rends visite aux villageois que tu connais.</small></div>";
 return list.map(e=>{
  const craft=CRAFTS[e],q=craft||QUESTS[e],n=SV.q[e],target=craft?null:n===1?q.from:e;
  if(PORT_ONLY&&n<3)return "<article class='questCard state1'><header><i>"+questIcon(e)+"</i><div><h3>"+q.item+"</h3><small>"+q.who+"</small></div><em>En attente</em></header><p>"+(e==="eau"&&n===1?"Les hameçons du pêcheur attendront la réouverture de la route vers Braiseval.":"Cette quête reprendra à la réouverture des routes d’Avva.")+"</p></article>";
  const step=(done,text)=>"<li class='"+(done?"ok":"")+"'><b>"+(done?"✓":"")+"</b>"+text+"</li>";
  return "<article class='questCard state"+n+"'><header><i>"+questIcon(e)+"</i><div><h3>"+q.item+"</h3><small>"+q.who+" · "+(craft?fusionVillages[e]:VIL[e])+"</small></div><em>"+["","En attente","À rapporter","Terminée"][n]+"</em></header>"+
   "<p>"+(questGift(e)||q).note+"</p><ul>"+step(n>1,craft?"À trouver en chemin":"À trouver à "+VIL[q.from])+step(n>2,"À rapporter "+q.to)+"</ul>"+
   (target&&n<3&&canTravel(target)?"<button data-a='questTravel' data-e='"+target+"'>Aller à "+VIL[target]+"</button>":"")+"</article>"
 }).join("")
}
function villageStep(e,i){
 return i===4&&SV.ord.indexOf(e)>0
}
function villagePlace(e){
 return villageLessons[e].place+" de "+VIL[e]
}
function visitVillage(e){
 if(!villageStep(e,4)||!(SV.ex[e]>=4))return;
 if(questNext(e)){questScene(e);return}
 const visited=SV.ex[e]>4,lesson=villageLessons[e],place=villagePlace(e);
 H.bub=0;
 $("ov").className="intro";
 $("ovb").innerHTML=townView(e)+
  "<h2>"+place[0].toUpperCase()+place.slice(1)+"</h2>"+
  (visited?"<p>"+lesson.again+"</p>"+questLines((SV.q[e]===3?QUESTS[e].done:QUESTS[e].wait).slice(-1)):"<p>"+lesson.scene+"</p><p>« "+lesson.words+" »</p>")+
  "<p class='bt'><button class='big' data-e='"+e+"' data-a='"+(visited?"close":"villageGift")+"'>"+(visited?"Retour à la carte":lesson.action)+"</button></p>";
 $("ovb").scrollTop=0;$("ov").style.display="flex"
}
function learnVillageSpell(e){
 if(!villageStep(e,4)||SV.ex[e]!==4)return;
 const id=svI(e),spell=cardById(id);
 SV.ex[e]=5;discover(id);saveXp(false);saveSV();
 H.me=e;H.mi=null;H.bub=0;
 $("ov").style.display="none";$("ov").className="";
 rwShow(spell,()=>showHome("map"),("Appris à "+villagePlace(e)).replace("à le ","au "),()=>{if(H.tab==="map"&&questNext(e))questScene(e)})
}
function encounter209(e,i){
 if(villageStep(e,i))return {name:villagePlace(e),art:null};
 const x=oppEl(e,i),id=newC(x,i)||"n:pel",c=cardById(id);
 const name=isBoss(i)?BN[x][bossK(i)]:c.mo?moName(id.split(":")[1],x):c.name;
 return {name,art:!isBoss(i)&&ART[slug(name)]}
}
// Pieds du voyageur dans le repère 512 × 1024 de la côte, du sud au nord.
const coastPath=[[268,1013],[262,989],[247,969],[223,954],[169,933],[144,919],[133,903],[138,886],[166,857],[174,840],[171,824],[159,802],[164,786],[194,756],[202,738],[196,721],[180,703],[176,689],[184,673],[211,649],[221,638],[247,611],[262,572],[268,549],[260,515],[260,492],[268,470],[282,449],[320,405],[332,381],[337,351]];
// Port-Écume V46 dans le même repère (512 × 1536), de la porte du port au chemin de gauche du carrefour.
// Un troisième nombre raccourcit le trajet caché qui mène à ce point : passage sous une porte.
const portPath=[[388,1531],[387,1485],[385,1449],[384,1425],[385,1355,.35],[389,1321],[383,1300],[374,1280],[340,1260],[317,1244],[310,1229],[322,1213],[348,1201],[373,1188],[389,1172],[392,1152],[379,1137],[353,1121],[328,1106],[310,1091],[306,1077],[306,1064],[306,1014,.35],[301,1003],[302,983],[311,952],[317,922],[316,906],[307,891],[292,878],[266,865],[233,852],[197,842],[177,832],[179,822],[210,814],[256,811],[307,806],[358,799],[399,786],[425,773],[433,758],[425,742],[410,730],[358,713],[307,700],[256,695],[215,689],[179,677],[148,665],[128,638],[136,630],[159,618],[205,606],[256,594],[307,583],[343,571],[353,548],[344,532],[320,520],[276,507],[225,496],[179,489],[154,482],[123,468],[113,453],[123,440],[154,426],[205,416],[256,404],[297,392],[315,379],[310,366],[276,353],[230,339],[179,328],[143,313],[129,302],[136,292],[164,283],[205,273],[241,259],[261,246],[256,225],[254,210],[250,202],[225,194],[205,190],[169,175],[141,159],[137,143],[124,128],[105,115],[77,100],[44,84],[42,82],[51,69],[82,61]];
const coastBridge=[[344,330],[355,305],[364,285],[367,260],[366,235],[368,210],[375,190],[383,170],[385,150],[385,129]];
const portTop=1536;
// Chemins de traverse. Le premier point touche le sentier. visit : une étape de l'aventure s'y trouve.
const portSpurs=[
 {visit:true,path:[[308,1225],[299,1227],[288,1229],[274,1230.5],[262,1227],[250,1223],[238,1219],[226,1213],[212,1208],[196,1204],[180,1199],[168,1193],[161,1184],[156,1175],[157,1167],[160,1160]]},
 {path:[[385,1308],[365,1309],[347,1310],[335,1313],[330,1322],[327,1340],[325,1358],[320,1371],[308,1375],[290,1374],[270,1372],[250,1370],[230,1367],[212,1365],[200,1366],[188,1370],[174,1377],[156,1385],[137,1392],[118,1403],[101,1414],[86,1424],[74,1431]]}
];
// Approche commune à Braiseval et Rochemine : les deux dessins ont le même chemin (repère 512 × 1024).
const plainPath=[[238,1017],[262,998],[287,970],[296,945],[288,920],[261,895],[215,870],[168,845],[130,820],[104,795],[100,773],[125,745],[165,720],[235,695],[320,670],[395,645],[425,620],[427,595],[405,570],[355,545],[300,525],[255,508],[172,483],[100,458],[74,438],[82,416],[125,396],[190,376],[265,356],[345,333],[400,308],[416,285],[392,258],[335,238],[265,221],[200,206],[145,183],[120,158],[142,133],[190,113],[252,93],[305,73],[322,53],[300,33],[252,13]];
const windClimb=[[415,1017],[434,988],[436,972],[425,960],[380,942],[340,926],[300,913],[250,897],[210,882],[177,867],[168,852],[180,832],[193,814],[191,799],[170,784],[135,767],[100,750],[65,732],[49,717],[48,704],[65,684],[100,662],[135,649],[160,648],[190,648],[225,646],[255,632],[276,618],[300,597],[330,575],[370,557],[410,539],[428,524],[432,512],[415,502],[380,497],[345,492],[315,490],[290,490],[262,484],[235,471],[212,451],[195,434],[180,420],[155,400],[125,382],[100,365],[80,347],[80,334],[95,318],[125,306],[160,299],[200,299],[230,292],[260,279],[300,265],[350,245],[400,221],[445,202],[455,190],[440,177],[400,173],[350,173],[300,173],[260,173],[220,173],[185,167],[155,150],[135,132],[115,117],[85,100],[55,77],[30,52],[8,33]];
const braisePath=[[72,1531],[90,1505],[108,1480],[130,1460],[140,1448],[160,1364,.35],[164,1350],[160,1336],[146,1324],[128,1315],[116,1308],[110,1295],[105,1284],[96,1270],[92,1255],[99,1241],[106,1228],[118,1215],[130,1205],[137,1192],[135,1176],[135,1160],[142,1148],[153,1141],[168,1136],[183,1129],[202,1126],[225,1126],[252,1125],[235,1042,.35],[212,1026],[195,1018],[191,1014],[199,1002],[220,992],[255,983],[295,974],[330,960],[352,944],[355,928],[340,911],[305,897],[267,889],[230,879],[208,867],[203,857],[212,846],[237,837],[275,829],[317,819],[355,809],[375,798],[375,786],[361,776],[345,765],[355,756],[385,748],[435,736],[470,724],[480,711],[468,696],[430,676],[385,655],[345,638],[305,626],[255,619],[205,612],[155,598],[105,581],[71,563],[61,551],[80,536],[140,517],[205,509],[255,499],[285,487],[293,476],[307,464],[335,452],[395,438],[440,424],[457,412],[450,399],[405,379],[355,363],[305,351],[255,343],[205,335],[155,326],[112,317],[100,311],[110,302],[155,290],[205,281],[255,269],[276,259],[271,249],[245,241],[205,229],[155,216],[105,205],[55,193],[15,184]];
const windPath=[[245,1531],[247,1490],[245,1460],[246,1440],[245,1343,.35],[235,1324],[228,1304],[235,1284],[250,1269],[270,1251],[295,1235],[320,1220],[345,1204],[354,1188],[345,1174],[320,1159],[295,1144],[280,1129],[268,1115],[285,1106],[305,1098],[325,1087],[345,1076],[365,1062],[385,1048],[400,1036],[418,1022],[435,1010],[448,996],[312,963,.4],[298,956],[286,946],[278,935],[277,923],[286,911],[300,901],[315,893],[335,885],[355,880],[374,876],[304,830,.4],[285,823],[270,815],[266,804],[280,789],[310,767],[326,752],[320,737],[295,721],[265,708],[240,697],[231,688],[240,677],[262,665],[235,655],[212,638],[197,625],[187,613],[188,601],[205,588],[240,576],[280,566],[320,556],[352,544],[363,533],[353,521],[330,511],[300,508],[280,508],[255,504],[240,496],[215,486],[185,476],[162,464],[165,451],[190,444],[215,438],[237,430],[257,415],[270,400],[295,389],[325,377],[338,366],[329,355],[300,348],[270,348],[240,345],[215,334],[196,320],[190,306],[200,294],[235,283],[260,271],[264,258],[255,245],[235,236],[200,229],[155,216],[122,206],[112,194],[95,180],[65,171],[35,164],[27,154],[45,146]];
const minePath=[[333,1531],[333,1490],[333,1455],[335,1366,.35],[322,1346],[298,1332],[268,1321],[235,1308],[205,1291],[182,1270],[170,1246],[168,1226],[158,1213],[135,1213],[108,1213],[92,1201],[83,1184],[71,1118,.4],[72,1096],[72,1080],[75,1062],[80,1045],[84,1030],[78,1012],[213,950,.35],[225,932],[244,918],[260,906],[262,880],[256,812,.35],[232,804],[200,797],[165,797],[145,795],[132,795],[144,785],[174,772],[224,757],[274,742],[319,729],[339,717],[329,706],[299,696],[249,684],[211,674],[181,662],[175,649],[185,635],[203,622],[189,611],[164,604],[145,588],[134,573],[125,559],[149,547],[199,540],[259,536],[309,527],[331,511],[344,492],[353,481],[324,481],[269,481],[221,481],[194,478],[181,466],[167,450],[154,434],[139,418],[131,402],[121,384],[55,358,.5],[47,346],[55,330],[79,316],[124,301],[174,290],[214,280],[245,267],[259,255],[255,244],[244,235],[219,225],[184,205],[149,182],[99,150],[49,120],[9,97]];
// Fontbrume F109, coordonnées du sentier dans le repère 512 × 1536.
const steamPath=[[256,1531],[256,1475],[255,1390,0.35],[242,1362],[232,1321],[228,1280],[236,1247],[271,1206],[291,1181],[297,1158],[283,1114],[260,1079],[261,1059],[288,1023],[294,1004],[284,984],[259,960],[251,938],[259,908],[261,828,0.35],[261,795],[275,785],[343,765],[403,742],[439,716],[470,667],[489,616],[489,579],[476,548],[445,518],[398,493],[339,479],[253,472],[152,468],[84,456],[47,438],[44,421],[56,402],[106,383],[172,370],[223,356],[244,337],[248,316],[256,301]];
// Fendreciel J, coordonnées du sentier dans le repère 512 × 1536.
const lightningPath=[[254,1531],[254,1477],[253,1395,.35],[240,1370],[232,1349],[235,1327],[253,1302],[263,1282],[261,1267],[249,1248],[232,1230],[226,1214],[232,1197],[256,1177],[285,1160],[304,1139],[310,1114],[302,1092],[272,1069],[249,1050],[244,1030],[249,1011],[269,993],[310,967],[327,947],[332,930],[324,909],[289,884],[277,871],[279,855],[303,835],[331,815],[340,799],[339,783],[327,768],[297,755],[264,740],[254,725],[255,704],[253,652,.35],[274,631],[279,617],[269,607],[225,592],[166,576],[148,563],[147,550],[161,536],[201,521],[273,504],[296,492],[302,481],[293,470],[256,455],[171,433],[135,419],[129,406],[135,395],[163,381],[213,369],[268,359],[325,347],[364,328],[373,312],[368,297],[341,285],[278,269],[254,254],[252,237],[256,216]];
// Cendrefer Z, coordonnées du chemin dans le repère 512 × 1536.
const lavaPath=[[256,1531],[256,1475],[256,1386,0.35],[254,1331],[237,1291],[208,1257],[202,1235],[213,1211],[259,1173],[270,1153],[275,1128],[288,1109],[319,1094],[383,1078],[412,1064],[425,1046],[446,1019],[463,998],[461,977],[447,961],[409,937],[349,913],[282,892],[255,880],[245,866],[246,851],[254,828,0.35],[253,793],[236,775],[177,752],[157,736],[150,716],[160,695],[184,681],[239,659],[255,643],[253,629],[238,615],[184,598],[111,577],[79,562],[68,545],[72,530],[95,515],[151,499],[257,458],[357,438],[395,423],[409,407],[400,390],[370,378],[278,359],[235,345],[219,332],[218,316],[232,298],[247,286]];
// Souffledune T, coordonnées de la piste dans le repère 512 × 1536.
const sandPath=[[256,1531],[256,1475],[256,1374,0.35],[252,1344],[235,1307],[184,1260],[146,1213],[131,1180],[133,1151],[148,1123],[175,1100],[216,1080],[255,1054],[271,1033],[276,1014],[271,981],[250,937],[249,916],[256,892],[256,850,0.35],[250,830],[256,808],[285,787],[350,765],[385,746],[399,727],[394,706],[375,689],[331,671],[244,650],[116,622],[68,603],[48,585],[50,567],[74,547],[124,527],[236,499],[362,466],[416,442],[427,424],[421,404],[395,387],[348,370],[238,349],[129,329],[82,313],[65,297],[74,278],[108,262],[186,244],[267,224],[294,207],[291,192],[274,179],[255,169]];
// Chantesève, du portail à la source de l’arbre ancestral (512 × 1536).
const woodPath=[[258,1531],[254,1490],[254,1382,0.35],[262,1348],[289,1321],[310,1293],[326,1253],[323,1221],[304,1191],[276,1161],[272,1142],[285,1120],[310,1092],[322,1062],[314,1042],[283,1014],[234,994],[219,982],[224,970],[261,947],[265,933],[252,904],[251,879,0.35],[244,846],[261,823],[287,800],[306,776],[312,749],[303,727],[276,705],[228,687],[132,669],[101,654],[88,635],[95,614],[121,596],[152,581],[196,560],[239,548],[272,552],[324,545],[382,525],[412,507],[421,486],[402,463],[353,444],[245,418],[135,393],[89,376],[71,357],[75,336],[102,316],[158,297],[237,278],[266,263],[271,245],[249,222]];
const icePath=[[245,1531],[245,1500],[246,1475],[262,1395,.35],[285,1387],[315,1374],[340,1360],[347,1343],[345,1322],[336,1299],[325,1274],[310,1249],[287,1224],[268,1199],[263,1179],[270,1154],[297,1130],[311,1110],[306,1090],[290,1069],[275,1049],[271,1030],[277,1017],[302,997],[312,978],[307,957],[291,937],[272,917],[257,897],[251,878],[253,862],[254,842],[250,789,.35],[256,764],[273,745],[307,733],[370,715],[410,700],[440,678],[450,653],[443,632],[420,613],[390,601],[350,592],[300,587],[250,585],[200,583],[150,577],[110,568],[82,553],[72,535],[86,520],[125,507],[175,499],[250,493],[300,489],[350,481],[390,466],[403,450],[390,433],[350,418],[300,410],[250,401],[200,393],[150,383],[118,371],[101,353],[97,339],[108,325],[140,315],[180,305],[220,295],[250,283],[265,268],[262,251],[245,237],[230,230],[190,220],[160,208],[135,191],[90,173],[57,158],[47,145],[60,132],[95,124]];
// Col de Clairgivre C15, sur une carte plus courte (512 × 1024).
const passPath=[[215,1020],[205,1004],[185,984],[155,967],[120,954],[85,929],[56,907],[37,882],[27,859],[28,836],[40,814],[70,796],[105,779],[150,764],[200,751],[250,742],[300,736],[350,727],[400,716],[432,706],[454,692],[457,676],[444,659],[410,644],[370,631],[330,623],[305,618],[285,614],[265,612],[245,612],[225,610],[200,602],[170,591],[130,574],[90,561],[55,546],[33,529],[26,512],[25,496],[34,473],[55,453],[90,437],[130,425],[175,414],[210,404],[235,392],[246,377],[243,359],[230,342],[205,325],[170,307],[135,289],[100,271],[65,249],[43,229],[35,212],[40,194],[58,177],[90,166],[140,158],[190,154],[230,147],[255,134],[256,117]];
// Un pays (ou une région de fusion, sans approche) : son approche et la hauteur où elle commence, son sentier, ses chemins de traverse, son village et le prospecteur.
// skip : premiers points de la carte recouverts par l'approche. seam : fondu entre deux dessins dont les chemins ne se touchent pas.
// Départ Eau : les étapes de Port-Écume, dans l'ordre. at : où aller, en % de la carte. view : ce que montre la scène. mission : la mission du Conseil à laquelle appartient l’étape.
const portScenes=[
 {id:"livre",at:[66.8,25.4],view:[70,20],quest:"Passe à l’Académie",who:"L’Académie",button:"Ouvrir le livre",
  words:["Un vieux livre dépasse de l’étagère. Son titre est presque effacé."],
  inside:{who:"Un vieux livre",button:"Prendre les deux",note:"Le parchemin rejoint ta collection.<br>La carte d’Avva s’ouvre en bas à gauche.",
   words:["Il parle des parchemins d’Avva. Les pages sont vides, sauf une : le Parchemin des eaux.","Une carte d’Avva en tombe. La plupart des chemins n’y sont pas tracés."]}},
 {id:"marche",at:[72,54.4],view:[74,46],quest:"Passe au marché",who:"La marchande",button:"Bon courage !",
  words:["« Rien de Braiseval, encore une fois. Et plus une pierre de la carrière depuis trois jours. »","« Il se passe quelque chose, dehors. »"]},
 {id:"pecheur",at:[90.5,29.4],view:[90,34],quest:"Rejoins le pêcheur au port est",who:"Le pêcheur",button:"Bonne journée !",note:"Nouvelle quête sur la carte d’Avva, dans l’onglet Quêtes.",
  words:["« Tiens, {un apprenti|une apprentie} ! Pas de leçon, aujourd’hui ? »","« Moi, j’attends mes hameçons. Ils viennent de la forge de Braiseval, et rien n’arrive. »"]},
 {id:"appel",at:[29.3,54.8],view:[27,46],quest:"Va à l’hôtel de ville au centre",who:"Le Conseil",button:"Compris",
  words:["« Nos Éclaireurs sont tous dehors, et nous avons une mission à confier. »","« Il faut cependant maîtriser le sort de Pluie. Par les temps qui courent, c’est trop risqué de confier une telle mission à un novice. »","« Passe à l’Académie, puis reviens nous voir. »"]},
 // Leçon de Pluie, puis remise du sort.
 {id:"academie",at:[66.8,25.4],view:[70,20],quest:"Va à l’Académie",who:"Le professeur",button:"Commencer la leçon",
  words:["« Le Conseil t’envoie ? Prends ces deux énergies d’Eau. Voyons si tu arrives à faire tomber la pluie. »"],
  after:{who:"Le professeur",button:"Apprendre la Pluie",note:"Pluie rejoint ton deck.",view:[70,20],words:["« Tu entends les gouttes sur le toit ? C’est toi qui les as fait tomber. En combat, ta Pluie inflige 1 dégât à chaque créature adverse et rend 1 PV à chacune des tiennes. »"]}},
 {id:"mission",at:[29.3,54.8],view:[27,46],quest:"Retourne à l’hôtel de ville",who:"Le Conseil",button:"Continuer",
  words:["« Tu as maîtrisé le sort de Pluie aussi vite ? Tu as peut-être l’étoffe {d’un éclaireur|d’une éclaireuse}… »","« Ta première mission de reconnaissance se fera en binôme. Allez voir ce qui se passe à la carrière et revenez nous faire votre rapport. »"],
  inside:{view:[27,46],who:"Le Conseil",button:"J’y vais",words:["« Si nous envoyons les Sentinelles, toute la ville saura qu’il y a un problème. Deux apprentis passeront plus facilement inaperçus. »","« Passe d’abord chez le prospecteur, puis retrouve ton binôme à la porte sud. »"]}},
 {id:"prospecteur",mission:"enquete",at:[50.8,81.5],view:[57,80],quest:"Va chez le prospecteur",who:"Chez le prospecteur",button:"Prendre le cristal",
  words:[],
  talk:"« Le Conseil t’envoie ? Entre, entre. Un élémentaire s’est installé à l’entrée de la carrière. Depuis, plus personne n’ose y travailler. Prends ce petit cristal. Il réagit à l’énergie, mais je n’ai jamais su m’en servir. Pour trouver de l’énergie, tu peux compter sur moi. File, ton binôme t’attend à la porte sud ! »"},
 {id:"binome",mission:"enquete",at:[50,85.5],view:[57,83],quest:"Retrouve ton binôme à la porte sud",who:"Une rencontre",button:"Partir ensemble",mate:true,
  words:["« Tu viens de chez le prospecteur ? Alors c’est avec toi que je pars en reconnaissance ! »","« La carrière, c’est par là. On fait la course jusqu’au pont ? Au fait, moi c’est… »"]},
 {id:"sortie",mission:"enquete",at:[50,85.5],quest:"Sors par la porte sud"},
 {id:"carriere",mission:"enquete",at:[68.6,28.4],view:[74,24],land:"sudN",quest:"Rejoins la carrière avec ton binôme"},
 {id:"rapport",mission:"enquete",at:[29.3,54.8],view:[27,46],quest:"Fais ton rapport à l’hôtel de ville",who:"Le Conseil",button:"Continuer",
  words:["« Un élémentaire bloquait l’entrée de la carrière ? Vous avez bien fait de dégager le passage. »","« Pourtant, on vient de nous l’apprendre : personne n’a repris le travail. »"],
  inside:{view:[27,46],who:"Le Conseil",button:"J’y vais",words:["« Retournez ensemble à la carrière. Cette fois, interrogez les Sentinelles. »"]}},
 // L'enquête, à deux. friend : le binôme est là, et c'est lui qui parle quand la scène n'a pas de nom.
 {id:"retour",mission:"reconnaissance",at:[50,85.5],quest:"Retourne à la carrière"},
 {id:"sentinelles",mission:"reconnaissance",at:[68.6,28.4],view:[74,24],land:"sudN",quest:"Va jusqu’à la carrière",who:"Deux Sentinelles",button:"Continuer",
  words:["Le chantier est vide. Deux Sentinelles gardent l’entrée.","« Halte ! Ah, c’est vous que le Conseil envoie. Les ouvriers ont trop peur pour revenir. »","« L’un d’eux jure avoir vu une lueur bleue, la nuit, à la porte nord-est. Mais nous ne pouvons pas quitter notre poste. »"],
  inside:{view:[74,24],land:"sudN",friend:true,button:"En route !",words:["« La porte nord-est ? On y va. »"]}},
 {id:"nordest",mission:"reconnaissance",at:[88.7,12.4],view:[80,8],quest:"Va à la porte nord-est",friend:true,button:"S’approcher",
  words:["« Attends. Le sol est mouillé, et il n’a pas plu depuis des jours. »","Une lueur bleue bouge derrière la porte."]}
];
// SV.st : 1 le livre, 2 l'appel du Conseil, 2.5 la Pluie, 2.7 la mission, 3 la porte sud, 4 le rapport, 6 le retour en binôme, 7 la rumeur de la porte nord-est. Le 5 vient d'anciennes parties.
// L'étape suit ce que le joueur possède déjà : une partie commencée avant ces scènes reprend au bon endroit.
function portId(){
 const st=SV.st;
 if(!SV.ex.eau&&SV.pr&&st<2.7)return H.town?"sortie":"carriere";
 if(!SV.cr)return st?"marche":"livre";
 if(!SV.q.eau)return "pecheur";
 if(SV.ex.eau)return st<4?"rapport":st<7?H.out?"sentinelles":"retour":"nordest";
 return st<2?"appel":st<2.5?"academie":st<2.7?"mission":!SV.pr?"prospecteur":st<3&&!SV.mate?"binome":st<3||H.town?"sortie":"carriere"
}
function portStep(){const id=portId();return portScenes.findIndex(s=>s.id===id)}
// La carte en plein écran à montrer : la ville, puis le carrefour sud jusqu'à la fin du premier duel.
function cityLand(e,d){
 if(e!=="eau"||SV.ord[0]!=="eau")return "";
 // Après le premier duel, le retour en ville, puis l'enquête en binôme jusqu'au deuxième duel.
 if(d||!crW(e)&&SV.ex.eau)return d===1&&SV.ex.eau===1&&SV.st>2?portId()==="sentinelles"?"sudN":"portN":"";
 return portId()==="carriere"?"sudN":"portN"
}
// Passer la porte sud, dans un sens ou dans l'autre.
function southUnlocked(){
 return SV.ord[0]==="eau"&&!!SV.pr
}
function portCross(out){
 if(PORT_ONLY&&!southUnlocked())return;
 if(out&&needsMate())return portScene();
 H.bub=0;
 port3DMemo=out?null:{key:JSON.stringify([SV.ord,SV.avatar,SV.ms,SV.mate&&SV.st<2]),index:0,state:{x:0,y:21,yaw:Math.PI}};
 cityMemory=null;H.town=out||SV.ex.eau?0:1;H.out=out;
 // Pendant l'enquête, on revient en ville par la porte sud.
 if(!out&&SV.ex.eau)cityMemory={key:["portN",SV.ord.join("/"),SV.avatar,SV.ms||0].join("-"),step:portStep(),x:256,y:414};
 if(out&&SV.st>=2.7&&SV.st<3){SV.st=3;try{gameStore.setItem("elst",3)}catch(e){}saveSV()}
 H.me="eau";H.mi=null;showHome("map")
}
// inside : la deuxième page de la scène, « inside » ou « after ».
function needsMate(step=portId()){
 // Les parties qui ont déjà passé la carrière sans binôme le rencontrent au retour.
 return step==="binome"||(step==="retour"&&!SV.mate)
}
function portScene(inside){
 if(PORT_ONLY&&portFree())return;
 const scene=portScenes[portStep()],s=needsMate(scene.id)?portScenes.find(k=>k.id==="binome"):inside?scene[inside]:scene;
 $("ov").className="intro quest277";
 const view=!s.view?"<div class='town209 book342'></div>":portView(s.view,s.talk,s.land),friend="<img alt='' src='art/"+(SV.avatar==="f"?"gars":"fille")+"-212.webp'>";
 $("ovb").innerHTML=(s.mate||s.friend?view.replace(/(portN|sudN)'/,"$1 mate340'").replace("></div>",">"+friend+"</div>"):view)+"<h2>"+(s.who||esc(SV.mate||tr("Ton binôme")))+"</h2><div class='lines277'>"+questLines(s.words)+"</div>"+
  (s.mate?"<input id='mateName' maxlength='16' autocomplete='off' aria-label='"+esc(tr("Choisis son prénom"))+"' placeholder='"+esc(tr("Choisis son prénom"))+"'>":"")+(s.talk?"<div id='meet242'></div>":"")+
  (s.note?"<p class='note277'><small>"+s.note+"</small></p>":"")+"<p class='bt'><button class='big' data-a='"+(s.inside?"portOpen":s.after?"portDuel":"portNext")+"'>"+s.button+"</button></p>";
 $("ovb").scrollTop=0;$("ov").style.display="flex";
 if(s.talk)speak242($("meet242"),s.talk)
}
function portNext(){
 if(PORT_ONLY&&portFree())return;
 const step=portId(),map=()=>{H.me="eau";H.mi=null;showHome("map")};
 if(step==="sortie"||step==="retour"&&!needsMate(step))return portCross(1);
 // Le deuxième duel s'ouvre devant la porte nord-est.
 if(step==="nordest"){$("ov").style.display="none";$("ov").className="";H.me="eau";H.mi=1;H.bub=1;return homeR()}
 // Le prospecteur confie le cristal, puis se joint au voyageur.
 if(step==="prospecteur"){
  // Une ancienne partie déjà sortie de la ville y revient pour le rencontrer : elle repasse par la porte sud.
  if(SV.st>=3)H.town=1;
  $("ov").style.display="none";$("ov").className="";
  return rwShow(cardById("n:cri"),()=>{},"Donné par le prospecteur",()=>act("mvil3",{}))
 }
 if(step==="livre")SV.st=1;
 if(step==="marche")SV.cr=1;
 if(step==="pecheur")SV.q.eau=1;
 if(step==="appel")SV.st=2;
 if(step==="academie")SV.st=2.5;
 if(step==="mission")SV.st=2.7;
 if(step==="rapport")SV.st=SV.mate?6:4;
 if(step==="sentinelles"){SV.st=7;portCross(0)}
 if(needsMate(step)){
  const field=$("mateName"),name=(field?.value||"").trim().slice(0,16);
  if(!name){field?.focus();return}
  SV.mate=name;localWrite("mate",name);if(step==="retour")SV.st=6
 }
 try{gameStore.setItem("elst",SV.st);gameStore.setItem("elcr",SV.cr?"1":"0")}catch(e){}
 saveSV();$("ov").style.display="none";$("ov").className="";
 if(step==="livre")rwShow(cardById("n:sag"),map,"Trouvé dans un vieux livre");
 else if(step==="academie"){discover("s:eau:plu");saveSn();rwShow(cardById("s:eau:plu"),map,"Apprise à l’Académie")}
 // La rencontre a lieu à la porte sud : le binôme et le voyageur sortent ensemble.
 else if(step==="binome"||step==="retour")portCross(1);
 else map()
}
// Après la victoire à la carrière, une fois la carte gagnée rangée.
function quarryEnd(){
 if($("rw")){setTimeout(quarryEnd,150);return}
 if(!H.quarry)return;
 H.quarry=0;
 $("ov").className="intro quest277";
 $("ovb").innerHTML=portView([74,24],0,"sudN")+"<h2>La carrière</h2><div id='meet242'></div><p class='bt'><button class='big' data-a='close'>Continuer</button></p>";
 $("ovb").scrollTop=0;$("ov").style.display="flex";
 speak242($("meet242"),"« Eh bien ! La voie est libre. Je vais prévenir les autres. »")
}
// Exercice sans adversaire actif. Une énergie par tour, aucune pioche.
function startProf(){
 init(["eau"],null,["eau"],null,true);
 const [me,en]=G.p;
 me.hand=["l:eau","l:eau","s:eau:plu"].map(cardById);
 me.deck=[];me.hsz=3;
 en.hand=[];en.deck=[];en.hsz=0;
 Object.assign(G,{mini:1,prof:1,intro:320,nofat:1,mt:0,tut:1,tt:{},tcur:null});
 keepHand()
}
function profSteps(g,p){
 if(g.turn||g.mull||!g.mt)return [];
 if(!p.landDone)return [["land"+g.mt,()=>true,"hand","e","⚡ Énergie d’Eau",
  g.mt===1?"Pose ta première énergie d’Eau. Tu peux en poser une par tour.":"Pose ta deuxième énergie d’Eau pour pouvoir lancer Pluie.","a",hL,"land"]];
 if(g.mt===1)return [["end1",()=>true,"#side [data-a=end]","e","⏭️ Fin du tour","Touche « Fin de tour ». Je te laisse la main.","a",null,"end"]];
 const id="s:eau:plu";
 return [["plu2",()=>hasC(p,id),"hand","e","🌧️ À toi de jouer","Utilise tes deux énergies pour lancer Pluie. Pour cet exercice, tu peux la lancer sur le plateau vide.","a",hC(id),id]]
}
function finishRainLesson(){
 document.documentElement.classList.remove("duel256");
 G.over=true;countPlay(true);forgetFight();tutDone();r();profEnd(true)
}
// Une ancienne partie ou une fermeture en plein duel recommence simplement la leçon.
function profEnd(won){
 if(won&&portId()==="academie"){H.tab="map";H.me="eau";H.mi=null;$("home").style.display="flex";homeR();return portScene("after")}
 $("ov").className="";$("ovb").innerHTML="<h2>Encore une fois ?</h2><p>« Ce n’est qu’une leçon. Reprends depuis le début. »</p><p class='bt'><button class='big' data-a='portDuel'>Recommencer</button><button class='g' data-a='tomap'>Retour à la carte</button></p>";$("ov").style.display="flex"
}
const lands={
 // Départ Eau : Port-Écume en plein écran, dans un repère de 512 × 512. Étapes et départ en % de l'image.
 // streets : l'axe de chaque rue et sa demi-largeur praticable. gates : où le voyageur s'arrête, puis l'arche à fermer.
 // fronts : décors qui le cachent quand il passe derrière eux, c'est-à-dire au-dessus de base.
 portN:{tall:512,start:[50,54.6],
  streets:[
   // La place.
   {r:5.3,path:[[304,246.5],[300,259],[295,264.5],[289.5,270],[282,273.5],[274,277],[265,278.5],[255.5,279.5],[246,278.5],[237,277],[229,273.5],[221.5,270],[216,264.5],[211,259],[207,246.5],[211,233.5],[216,228],[221.5,223],[229,219],[237,215.5],[246,214],[255.5,213],[265,214],[274,215.5],[282,219],[289.5,223],[295,228],[300,233.5],[304,246.5]]},
   // L’avenue nord.
   {r:4.5,path:[[254.5,57.5],[255.5,66.5],[255.5,77],[255.5,87],[254,100],[252.5,113],[251.5,125.5],[251.5,135],[248.5,147],[247.5,160],[248,168],[248.5,176],[251,187.5],[253,199.5],[254.5,211.5]]},
   // La cascade.
   {r:2.9,path:[[256,82],[243,80],[236.5,76],[230,72],[223.5,69],[217.5,69.5],[208.5,67],[199.5,69],[195.5,63.5],[186,54.5],[179.5,50.5],[170,50],[160,48.5],[150,46.5],[136.5,46],[123.5,49],[115,54],[106.5,59],[98,69.5],[96,78.5],[96,82],[101.5,92],[105.5,96.5],[112,101],[118,106],[124,109],[135,117.5],[138,119],[150.5,120.5],[160,126],[166,134.5]]},
   {r:3.2,path:[[201.5,70],[195.5,74],[189,78],[184.5,87],[184,90],[185,100],[187.5,106.5],[194,115],[199,120],[208.5,123.5],[219.5,129.5],[226.5,130.5],[236.5,130],[248,132.5]]},
   {r:3.3,path:[[153.5,162.5],[155,152.5],[160.5,142],[166.5,138],[172,133.5],[176.5,128.5],[179,127],[187.5,124.5],[196,121.5]]},
   // De la porte nord-ouest à la place.
   {r:4,path:[[54.5,57],[57.5,61.5],[58,65],[55.5,72.5],[53,80],[53.5,90],[57.5,100],[62,105],[69.5,111],[77,116.5],[84.5,122],[93,126.5],[100,131],[107,135.5],[115.5,140],[124,145],[132.5,149.5],[141,155.5],[149.5,161.5],[155,166.5],[161.5,174],[172,182.5],[177,191],[182.5,197.5],[188,204.5],[193.5,209.5],[202.5,210],[211,214.5],[216.5,222.5]]},
   {r:2.8,path:[[183.5,192],[192.5,184],[203,182],[214,177.5],[225,173.5],[235,173.5],[248.5,172]]},
   {r:2.8,path:[[250,139],[263,134.5],[273.5,133],[284,131]]},
   {r:2.8,path:[[252.5,196.5],[264,189.5],[273,188],[282,186],[290.5,184],[293.5,184],[303,188],[311,189],[319,190],[322,192],[326.5,201]]},
   // Vers l’académie, puis le tour par l’arrière.
   {r:3,path:[[256.5,84],[267.5,83.5],[274,73.5],[282,64.5],[291,60],[298,58.5],[307.5,58.5],[316.5,57]]},
   {r:3.8,path:[[268.5,80.5],[273,89.5],[272,100],[273.5,108.5],[275,117],[282,128],[287,134.5],[292.5,141],[300.5,146.5],[305.5,151.5],[311,154.5],[320,158.5],[329,162],[338,166]]},
   {r:4.1,path:[[345,134.5],[339,146.5],[339,153.5],[342,162]]},
   // De la porte nord-est à la place.
   {r:4,path:[[456,57.5],[453,61.5],[453.5,69],[455.5,76.5],[457.5,83.5],[456.5,90],[455,97],[450.5,106.5],[441.5,113.5],[436.5,123],[427.5,131],[418.5,138.5],[410,146.5],[401,154.5],[394.5,158],[388.5,162],[383,166.5],[377.5,171],[372,176.5],[366,182.5],[362.5,184],[352,185.5],[345.5,188.5],[339,194],[332.5,199.5],[326.5,205.5],[321,211],[309.5,219],[298.5,227]]},
   {r:2.8,path:[[417,60.5],[426.5,64],[431.5,70],[436.5,76],[439.5,84.5],[440,96],[440.5,107],[443,111]]},
   // Le quai ouest.
   {r:3.8,path:[[110.5,140.5],[104,147],[98,153],[91,164],[84.5,171],[84,180],[81,191],[78,201.5],[78,210],[78,218.5],[79.5,232],[81.5,245],[84.5,256.5],[87.5,267.5],[92,278],[96,288],[100,298],[104.5,308],[106,311],[112.5,317.5],[119,324],[126,333.5],[133,342.5]]},
   {r:3,path:[[21.5,146.5],[32,147.5],[41,144],[44.5,144.5],[53.5,148],[60,147.5],[64,149],[68.5,154],[76.5,160],[81,167],[85.5,174]]},
   {r:2.8,path:[[81.5,248.5],[71.5,251],[64,256],[56.5,258.5],[50.5,257.5]]},
   // De la porte sud-ouest à la place.
   {r:4,path:[[216,266.5],[209,272.5],[202,278.5],[195,290],[184.5,298.5],[178,306],[171.5,313.5],[163,321],[154.5,329],[145.5,336.5],[137,344.5],[128.5,352],[126.5,355],[122.5,365.5],[118.5,370.5],[115.5,372.5],[104.5,376],[97,384],[87.5,388],[80.5,393.5],[73.5,398.5],[66.5,406.5],[62.5,416],[56.5,426.5],[50.5,436.5],[49,442]]},
   // De la place à la porte sud-est.
   {r:4.1,path:[[295.5,266],[304,270.5],[309,275.5],[314,280.5],[323.5,285],[330.5,291.5],[338,296.5],[346.5,306],[354.5,315.5],[359,324],[363,333],[366,342],[367,349],[371,356],[376,361],[381.5,366],[390,369.5],[396,376.5],[408.5,380.5],[418,388],[427.5,396],[435,405.5],[442.5,414.5],[450,421.5],[453.5,427.5],[460.5,434.5],[463.5,442.5]]},
   // Le quai est.
   {r:4.4,path:[[395.5,159],[403.5,164],[411.5,169],[414.5,172],[416.5,178.5],[419.5,184.5],[420.5,195],[423.5,208.5],[426.5,221.5],[429.5,235],[428,248.5],[424,257],[423,265.5],[422,274],[418.5,281],[415.5,288],[409,299.5],[403,305.5],[397,311.5],[391.5,319.5],[386,327.5],[377.5,334.5],[369.5,341.5]]},
   {r:2.8,path:[[492,148],[482,149],[472.5,150],[464,152.5],[453.5,154.5],[445,161],[439,164],[431,170.5],[426.5,176.5],[422.5,182]]},
   {r:2.9,path:[[429,249.5],[440.5,252.5],[449,257.5],[452.5,258.5],[456,258.5],[461.5,253.5]]},
   // L’avenue sud.
   {r:4.5,path:[[256,286],[259.5,296.5],[261.5,306.5],[263,316.5],[262,325],[261,333.5],[258,341.5],[255.5,350],[254,356.5],[254,366.5],[254,376.5],[253.5,386.5],[255,396.5],[257,406.5],[257.5,413.5],[256.5,423],[255.5,433],[253,442]]},
   // Le long du rempart sud.
   {r:3.6,path:[[63.5,418.5],[68.5,424],[73,429.5],[76.5,437],[83,443.5],[95.5,447],[101,450],[107,452.5],[115,452],[123.5,451.5],[136.5,455.5],[146.5,455.5],[156.5,455.5],[170.5,454],[184,452.5],[198,450.5],[208,448],[218.5,445.5],[229.5,441.5],[241,437],[248.5,436],[256.5,434.5]]},
   {r:4.5,path:[[256.5,434],[266.5,437.5],[277,439],[287,440.5],[299.5,445],[305.5,445],[314,442],[323,442.5],[336.5,440.5],[350,441.5],[363.5,442.5],[376.5,442.5],[383.5,440.5],[393.5,440],[400,438],[410,439.5],[423.5,436],[430,433.5],[439.5,431.5],[448.5,427.5],[456,427]]},
   // Les canaux du sud.
   {r:3.5,path:[[263,315],[272,312],[283.5,310.5],[287,311.5],[295,317.5],[300,322],[304,331],[308,340.5],[309.5,351.5],[306.5,363.5],[301.5,374],[299,376.5],[289.5,383.5],[280,390],[270,397],[261,405]]},
   {r:3.8,path:[[302,371.5],[311.5,376],[321,381],[331,389],[337.5,390.5],[345,390.5],[353,390.5],[364,395.5],[374.5,396],[385,396.5],[397,396],[405,393.5],[412.5,390.5]]},
   {r:3.8,path:[[333.5,389],[334.5,401],[335,413],[336.5,420],[339,426.5],[345,436],[350.5,439.5]]},
   {r:3,path:[[132.5,344.5],[143,350],[153.5,352],[164,354],[176.5,354.5],[189,355]]},
   {r:4.2,path:[[163.5,319.5],[173.5,313],[176.5,313],[186.5,316.5],[196.5,319.5],[206,323],[211.5,326]]},
   {r:3.8,path:[[163,354],[157.5,364],[151.5,374],[149,383.5],[151.5,394.5],[158.5,404.5],[165,415],[171.5,425],[176.5,436.5],[178.5,445.5],[182,451.5]]},
   {r:2.9,path:[[119,367],[128,368.5],[137,370],[141.5,373],[147,380.5]]},
   // L’hôtel de ville, le marché et les places.
   {r:3.9,path:[[124,287],[135.5,284],[147,281.5],[158.5,278.5],[171.5,276],[185,273.5],[194,277.5],[199,281]]},
   {r:3.3,path:[[322.5,284.5],[325.5,280.5],[331,275],[340,273.5],[351.5,276.5],[363.5,281.5],[376.5,283.5],[390,281.5]]},
   {r:1.9,path:[[390,281.5],[398.5,275],[404,266.5],[413.5,261.5],[424,260]]},
   {r:3.3,path:[[211.5,326],[214.5,328.5],[220,331],[226.5,334],[232.5,339],[236.5,342.5],[240.5,345],[246.5,347.5],[256,350]]},
   {r:3.6,path:[[189,355.5],[199,361],[209,368],[220.5,376],[233,380.5],[244,382],[255,383]]},
   {r:2.6,path:[[189,355.5],[196,348],[200,343],[205,337.5],[210,332.5],[214.5,328.5]]},
   {r:3.9,path:[[313.5,57],[323.5,56.5],[333.5,56],[343.5,55.5],[354.5,55.5],[365.5,55.5],[376.5,55.5],[386.5,56],[396.5,57],[406.5,57.5],[416.5,60.5]]},
   {r:2.9,path:[[55,429],[44,426.5],[33.5,424],[23.5,421],[18.5,413.5]]},
   {r:2.9,path:[[457,431.5],[466.5,432],[478.5,428],[490,424],[497.5,416.5]]},
   {r:2.6,path:[[415,386.5],[414,379],[415.5,371.5],[416.5,364]]},
   // Passage de l'Académie, derrière la maison et le cyprès, jusqu'à la rue du pont.
   {r:2.35,turnRadius:1.5,path:[[339,146.5],[350.5,147.8],[360,150],[368,152.4],[377.5,155.4],[388.5,162]]}
  ],
  gates:[
   {at:[53.5,57.5],out:[-.6,-.8],arch:[46.8,58.2,54,54.8,45.5,40]},
   {at:[256.2,57.5],out:[0,-1],arch:[247.5,264.5,55,55,42,33.7]},
   {at:[456.3,57.5],out:[.6,-.8],arch:[453.7,463.8,54,55.3,46.7,40.3],open:()=>!PORT_ONLY&&portId()==="nordest",go:()=>portScene()},
   {at:[48.7,441.7],out:[-.5,.85],arch:[42.8,55.8,462,465.8,453.7,446.7]},
   {at:[462.5,443.3],out:[.5,.85],arch:[456.2,469,465.8,461.5,453,446.7]},
   {at:[255.8,442.5],out:[0,1],arch:[248.3,262.8,478,478,463,454.2],open:()=>PORT_ONLY?southUnlocked():["sortie","binome","retour"].includes(portId()),go:()=>portCross(1)}
  ],
  fronts:[
   {base:245,shape:[[228.5,250],[228.5,240],[233.5,232.5],[239.5,229],[242.5,222.5],[248.5,220.5],[248,214],[251.5,212],[255,210.5],[256.5,206.5],[258.5,210.5],[263.5,212.5],[264.5,215.5],[262.5,220],[268.5,222.5],[269.5,228],[276.5,231.5],[283.5,240],[283.5,250],[276.5,260],[256,263.5],[235,260]]},
   {base:83,shape:[[109.5,59],[111.5,64],[113,70],[113.5,77],[112,82],[107.5,82],[105.5,77],[106.5,70],[108,64]]},
   {base:71.5,shape:[[116.5,54],[118,57.5],[119,62],[119.5,67],[118.5,70.5],[114.5,70.5],[113,67],[113.5,62],[115,57.5]]},
   {base:73.5,shape:[[303.5,46.5],[305,52],[306.5,59],[307.5,67],[305.5,72.5],[301,72.5],[299.5,67],[300,59],[301.5,52]]},
   {base:101.5,shape:[[426.5,72],[428,78],[429,85.5],[429.5,94.5],[428.5,100.5],[425,100.5],[423.5,94.5],[424,85.5],[425.5,78]]},
   {base:111,shape:[[433,76.5],[434.5,83],[436,92],[436.5,102.5],[435,110],[431,110],[429.5,102.5],[430,92],[431.5,83]]},
   {base:161,shape:[[259,135.5],[260.5,140.5],[262,147],[262.5,155],[261,160],[257,160],[256,155],[256.5,147],[257.5,140.5]]},
   {base:134.5,shape:[[198.5,120.5],[199.5,123.5],[200.5,127],[201,131.5],[200,133.5],[196.5,133.5],[195.5,131.5],[196,127],[197,123.5]]},
   {base:151,shape:[[232.5,127.5],[234,132.5],[235,138.5],[235.5,145],[234.5,150],[230.5,150],[229.5,145],[230,138.5],[231,132.5]]},
   {base:155,shape:[[237.5,130],[239,135],[240.5,141.5],[241,149],[239.5,154],[235.5,154],[234,149],[234.5,141.5],[236,135]]},
   {base:129.5,shape:[[130.5,116.5],[131.5,119.5],[133,122.5],[133,126.5],[132,128.5],[129,128.5],[128,126.5],[128,122.5],[129.5,119.5]]},
   {base:302.5,shape:[[133,277.5],[135,282.5],[136.5,289],[137,296.5],[135.5,301.5],[130,301.5],[128.5,296.5],[129,289],[131,282.5]]},
   {base:416,shape:[[148,395.5],[149.5,400],[151,405],[151.5,411],[150,415],[146,415],[144.5,411],[145,405],[146.5,400]]},
   {base:392,shape:[[306,375.5],[307,379],[308.5,383],[309,388],[307.5,391],[304,391],[303,388],[303.5,383],[304.5,379]]},
   {base:424,shape:[[327.5,395.5],[329.5,401.5],[331,409],[332,417],[330,423],[325,423],[323,417],[324,409],[325.5,401.5]]},
   {base:373.5,shape:[[316.5,346.5],[318.5,352],[320.5,359],[321,367],[319,372.5],[314,372.5],[312,367],[312.5,359],[314.5,352]]},
   {base:236.5,shape:[[416.5,199.5],[419,207],[420.5,216.5],[421.5,227.5],[419.5,235.5],[414,235.5],[412,227.5],[412.5,216.5],[414.5,207]]},
   {base:311,shape:[[383.5,279],[385.5,285.5],[387.5,293.5],[388,303],[386,310],[380.5,310],[378.5,303],[379.5,293.5],[381,285.5]]},
   {base:372.5,shape:[[243.5,344],[245.5,349.5],[247,357],[247.5,365.5],[246,371.5],[241,371.5],[239.5,365.5],[240,357],[241.5,349.5]]},
   {base:453,shape:[[431.5,433.5],[433,437.5],[434.5,442.5],[435,448],[433.5,452],[429.5,452],[428.5,448],[429,442.5],[430,437.5]]},
   {base:68.5,shape:[[151.5,54.5],[151.5,64.5],[156.5,66.5],[160.5,66.5],[168,63.5],[168,53.5],[162.5,50.5],[158,50.5]]},
   {base:78.5,shape:[[168,57.5],[168,68],[173.5,70.5],[178,70.5],[181,67],[186,67],[186,57.5],[180,53.5],[177,53.5],[177,51.5],[175,51.5],[174.5,54]]},
   {base:130,shape:[[110.5,110.5],[110.5,124.5],[117.5,127.5],[122.5,127.5],[127,125.5],[127,111.5],[120.5,109],[120,107.5]]},
   {base:155,shape:[[208,137],[208,145.5],[219.5,152.5],[224,152.5],[235,148.5],[235,140.5],[229,136],[223.5,135.5],[219.5,133.5],[214.5,133.5]]},
   {base:116.5,shape:[[305.5,61.5],[305.5,75],[313.5,79.5],[318,79.5],[338.5,71],[349.5,72.5],[350,68],[369.5,70],[377,69],[378.5,66.5],[382,66.5],[379.5,69],[379.5,83],[409,94.5],[413,94.5],[425,89.5],[425,80],[427,79],[427,65.5],[424,63.5],[419,63.5],[416.5,65],[416.5,71.5],[410,70.5],[416,68],[415.5,54.5],[409.5,50],[397,51.5],[389.5,49],[383.5,49],[383.5,43.5],[380.5,39],[375.5,36],[371,36],[370.5,40],[364,39.5],[363.5,36],[358.5,36],[350.5,42],[348,50],[335,48.5]]},
   {base:131.5,shape:[[444,114],[444,127.5],[451,131],[455.5,131],[464,127.5],[464,114],[456,109.5],[451.5,109.5]]},
   // Maison et cyprès devant le passage de l'Académie.
   {base:181.5,shape:[[346.7,150.5],[355.3,145.3],[356.8,145.9],[359.6,145.7],[365.5,150.8],[365.4,151.5],[364.8,151.5],[364.8,162.6],[366.7,165.4],[366,166.3],[366,178.5],[356.5,182.2],[352,181.6],[339.5,175.8],[339.5,166],[338.3,165.1],[347.2,160.2],[347.1,151.6]]},
   {base:162.7,shape:[[369.6,143],[370.6,145.7],[371.5,149.5],[372.2,153.6],[372.6,158.6],[372,161.4],[369.5,162.7],[367,161.5],[365.9,158.5],[366.2,154.6],[367.3,149.8],[368.6,145.5]]},
   {base:193.5,shape:[[397,165],[389.5,170.5],[389.5,184],[397,187.5],[401.5,187.5],[406,183],[409.5,183],[409.5,169.5],[401.5,165]]},
   {base:210,shape:[[276.5,190.5],[276.5,200],[283,200],[287.5,204.5],[294,207.5],[298.5,207.5],[306,204],[306,194.5],[300.5,191.5],[300,188.5],[297.5,188.5],[292.5,185],[281.5,186.5]]},
   {base:343.5,shape:[[104,317.5],[95.5,322.5],[95.5,339],[103.5,342],[108,342],[115,337.5],[115,321.5],[108.5,317.5]]},
   {base:446.5,shape:[[156,408],[151.5,408],[134,414],[134,427.5],[143,433],[148,433],[163,428],[163,414.5]]},
   {base:450,shape:[[151,428],[151,442],[158,445.5],[163,445.5],[172,442.5],[172,429],[162.5,424],[157,424]]},
   {base:461.5,shape:[[306,447.5],[306,456],[311,458],[316,458],[323.5,455.5],[323.5,447],[318,443.5],[312.5,443.5]]},
   {base:463.5,shape:[[332,447],[332,456.5],[336,458.5],[345,458],[347,461],[352,461],[358,459],[358,449],[347.5,442.5],[344.5,442],[344.5,438.5],[342,438.5],[342,442],[339,442]]},
   {base:465,shape:[[413.5,446],[406,440.5],[400.5,440.5],[394,443.5],[394,441.5],[391,441.5],[390.5,444.5],[379,443.5],[372.5,450.5],[372.5,460.5],[397,464],[413.5,456]]},
   {base:458.5,shape:[[419,438],[414.5,441],[414,454.5],[417.5,456],[422,456],[425.5,453.5],[428.5,453.5],[428.5,441],[423.5,438]]},
   {base:411.5,shape:[[344,389.5],[336,394.5],[336,408.5],[347,413],[351.5,413],[355,409],[358.5,409],[358.5,395.5],[349,390]]},
   {base:416.5,shape:[[357.5,399],[357.5,403.5],[355.5,407],[355.5,415.5],[361.5,416.5],[367,409.5],[369,409.5],[369,401.5],[362,399]]},
   {base:415,shape:[[272.5,398],[272.5,411.5],[278.5,414.5],[283.5,414.5],[287,411],[293.5,411],[293,396.5],[285,392.5],[280.5,392.5]]},
   {base:335,shape:[[336.5,309],[336,311],[330,314],[330,329.5],[340.5,333],[345.5,333],[352.5,328.5],[352.5,313.5],[344.5,309.5]]},
   {base:345,shape:[[344.5,331],[344.5,343],[355,346],[361,345.5],[361,333.5],[355.5,327.5],[351,327.5]]},
   {base:315,shape:[[291.5,288],[291.5,302],[296.5,307.5],[311,312.5],[321,311.5],[323.5,313],[328,313],[331.5,308.5],[337.5,308.5],[337.5,295],[328.5,290],[320,290],[303,286],[298.5,286]]},
   {base:358.5,shape:[[462,304.5],[453.5,299],[446,296.5],[439,296.5],[438.5,295.5],[424,297.5],[410.5,303.5],[403.5,308.5],[393,319.5],[393,342.5],[406.5,348],[411,348],[423,334],[433,328],[444,325],[462,327.5]]},
   {base:346.5,shape:[[165.5,325.5],[165.5,339],[172,342],[176.5,342],[178.5,339.5],[186.5,340.5],[192.5,338.5],[192.5,324.5],[182,318],[176.5,318]]},
   {base:386.5,shape:[[187,361],[180.5,357.5],[174.5,356.5],[164.5,364],[164.5,378],[176,379.5],[187,374.5]]},
   {base:395,shape:[[203.5,367.5],[193.5,362.5],[191,362.5],[180,368],[180,377.5],[188.5,381.5],[192.5,381.5],[203,377.5]]},
   {base:405,shape:[[189.5,376.5],[189.5,393],[200,398],[205,398],[219,393.5],[219,377.5],[206.5,370.5],[202,370.5]]},
   {base:313.5,shape:[[143,286],[136,291],[136,305],[145.5,308.5],[150,308.5],[153,304.5],[156.5,304.5],[156.5,291],[147,286]]},
   {base:310,shape:[[118.5,283.5],[106.5,288.5],[106.5,302],[109,302],[112,307],[117,307],[127.5,303],[127.5,289],[121.5,284.5],[118.5,284.5]]},
   {base:305,shape:[[394.5,277.5],[394,280.5],[385.5,284.5],[385.5,298],[393.5,301.5],[398,301.5],[406,296],[406,282],[401,279],[397.5,279],[397.5,277.5]]},
   {base:405,shape:[[110,376],[101,381.5],[101,395],[109.5,398.5],[114.5,398.5],[121.5,393.5],[121.5,380],[114.5,376]]},
   {base:393.5,shape:[[368.5,381.5],[368.5,371],[370.5,368.5],[370.5,365.5],[371.5,364.5],[373,365.5],[372.5,368.5],[375,371],[375,381.5]]},
   {base:428.5,shape:[[427,403.5],[425,407.5],[420,410.5],[413.5,411.5],[407,410.5],[402,407.5],[400,403.5],[402,399.5],[407,396.5],[413.5,395.5],[420,396.5],[425,399.5]]},
   {base:338,shape:[[210.5,331],[209,334.5],[205.5,337],[200.5,337.5],[196,337],[192.5,334.5],[191,331],[192.5,327.5],[196,325],[200.5,324.5],[205.5,325],[209,327.5]]},
   // La maison fleurie de la placette, puis le cyprès de l’avenue.
   {base:355,shape:[[205,339],[214,332.5],[215.5,332.5],[226,336.5],[234,343.5],[232.5,344.5],[232.5,350],[239.5,353.5],[239,362.5],[230,365],[220.5,370],[217.5,368],[217.5,367.5],[214.5,366],[212,365.5],[212,363.5],[208.5,362.5],[208.5,360.5],[206,359.5],[205,355.5],[205.5,353],[205.5,340]]},
   {base:410,shape:[[243.3,379.7],[245.5,387],[247,394.5],[247.5,403],[246,409],[241,409],[239.5,403],[240,394.5],[241.5,387]]},
   {base:185,shape:[[395.5,172.5],[394.5,175.5],[392,177.5],[388.5,178.5],[385,177.5],[382.5,175.5],[381.5,172.5],[382.5,169.5],[385,167.5],[388.5,166.5],[392,167.5],[394.5,169.5]]},
   {base:297.5,shape:[[174.5,285],[173.5,288],[170,290],[165.5,291],[161,290],[157.5,288],[156.5,285],[157.5,282],[161,280],[165.5,279],[170,280],[173.5,282]]},
   {base:281.5,shape:[[417.5,270.5],[416.5,273.5],[413,276],[408.5,276.5],[404,276],[401,273.5],[399.5,270.5],[401,267],[404,265],[408.5,264],[413,265],[416.5,267]]},
   {base:465,shape:[[86.5,454],[86,457],[83.5,459],[80.5,460],[77.5,459],[75.5,457],[74.5,454],[75.5,451],[77.5,449],[80.5,448.5],[83.5,449],[86,451]]},
   {base:466,shape:[[98,454.5],[97,457],[94.5,459.5],[91,460],[87,459.5],[84.5,457],[83.5,454.5],[84.5,452],[87,449.5],[91,449],[94.5,449.5],[97,452]]},
   {base:160,shape:[[38.5,148.5],[39,146.5],[40.5,146.5],[41,147.5],[46.5,147],[52.5,148],[49.5,151.5],[41,151.5],[41.5,160],[37.5,160]]},
   {base:160,shape:[[470.5,150],[470.5,147.5],[472.5,147.5],[473.5,148.5],[477,148],[483,151.5],[477.5,153],[473.5,152.5],[474.5,161.5],[469.5,161.5]]},
   {base:476.5,shape:[[64,418.5],[66.5,418.5],[67.5,426.5],[72,433.5],[76.5,439.5],[77,443.5],[75,447.5],[74.5,466.5],[56.5,466.5],[55.5,447.5],[54,443.5],[54.5,439.5],[58.5,433.5],[63.5,426.5]]},
   {base:471.5,shape:[[35,411],[37.5,411],[38.5,420],[42,427],[45.5,433.5],[46,437.5],[44.5,441],[43.5,460.5],[29,460.5],[28.5,441],[26.5,437.5],[27,433.5],[30.5,427],[34.5,420]]},
   {base:483.5,shape:[[237.5,423.5],[240,423.5],[240.5,426.5],[245.5,433.5],[249.5,439.5],[250,443.5],[248,447.5],[247.5,466.5],[230,466.5],[229.5,447.5],[227.5,443.5],[228,439.5],[232,433.5],[236.5,426.5]]},
   {base:483.5,shape:[[272,423.5],[274.5,423.5],[275.5,426.5],[280,433.5],[284,439.5],[284.5,443.5],[282.5,447.5],[282,466.5],[264.5,466.5],[264,447.5],[262,443.5],[262.5,439.5],[266.5,433.5],[271.5,426.5]]},
   {base:476.5,shape:[[446,418.5],[448,418.5],[449,426.5],[453.5,433.5],[457.5,439.5],[458,443.5],[456.5,447.5],[455.5,466.5],[438.5,466.5],[437.5,447.5],[436,443.5],[436.5,439.5],[440.5,433.5],[445,426.5]]},
   {base:471.5,shape:[[475,411.5],[477,411.5],[478,419.5],[482,426.5],[486,432.5],[486.5,436.5],[484.5,440.5],[484,459.5],[468,459.5],[467.5,440.5],[465.5,436.5],[466,432.5],[470,426.5],[474,419.5]]},
   {base:476.5,shape:[[66,422],[73.5,423.5],[79.5,425.5],[74,427.5],[66,427.5]]},
   {base:476.5,shape:[[446,421.5],[446,427],[436.5,427],[432.5,425.5],[440,423.5]]},
   {base:476.5,shape:[[238.5,421.5],[238.5,427],[231.5,427.5],[226.5,425],[233.5,423.5]]},
   {base:476.5,shape:[[273,421.5],[273,427],[266.5,427.5],[262.5,425],[268.5,423.5]]},
   {base:483.5,shape:[[248.5,451],[248.5,448.5],[252.5,447.5],[255.5,441.5],[258,447.5],[262.5,448.5],[262.5,451]]},
   {base:471.5,shape:[[43.5,450],[43.5,442],[50,443.5],[55.5,448.5],[50,445.5],[43.5,448.5]]},
   {base:471.5,shape:[[456.5,448.5],[456.5,446.5],[462.5,443.5],[468.5,442.5],[468.5,448.5],[462.5,445.5]]}
  ]},
 // Carrefour sud, juste sous la ville et à la même échelle : le pont en haut, le hameau à l'ouest, la carrière à l'est, le fort des Sentinelles au sud.
 // Les deux routes du bas partent vers Braiseval et Rochemine. Le brouillard couvre tout ce qui n'a pas été exploré.
 // seen : dégagé dès l'arrivée, depuis l'entrée. sight : la carrière se découvre à mesure qu'on s'approche de near.
 sudN:{tall:512,start:[49.9,6],fog:{seen:[253.5,257.5],sight:[400,115],near:[346,147.5],reach:125},
  streets:[
   // Du pont à la place ronde.
   {r:6.3,path:[[255.5,6],[255,20],[255,36.5],[256.5,53.5],[259,68.5],[262.5,85],[266.5,102],[269,116.5],[269.5,133],[268.5,150],[265.5,165],[262,180.5],[256.5,194.5],[252.5,209.5],[250.5,224.5],[251,238.5],[252.5,248.5],[253.5,257.5]]},
   {r:14,path:[[253.5,256],[253.5,258.5]]},
   // Le hameau : le chemin, le pont de pierre, puis le ponton.
   {r:4,path:[[268.5,131.5],[260,128.5],[250,123],[241,117],[232.5,111],[221.5,107.5],[212,105]]},
   {r:2.2,path:[[212,105],[203.5,102.5],[195.5,101],[187.5,102.5],[180,105.5]]},
   {r:3.9,path:[[180,105.5],[166.5,108],[150,110],[133.5,112],[116.5,113],[100,113.5],[83.5,113.5],[71.5,110.5],[62.5,105],[60.5,96.5]]},
   {r:2.6,path:[[60.5,96.5],[60.5,83.5],[60.5,66.5]]},
   // Le chemin s'arrête à l'entrée de la carrière.
   {r:4.8,path:[[267.5,176],[278.5,174.5],[291.5,173.5],[303,170],[314.5,165],[325.5,158],[336.5,153.5],[346,147.5]]},
   // Vers Braiseval, puis vers Rochemine.
   {r:5,path:[[253.5,257.5],[246,270.5],[237.5,280],[226.5,287.5],[213,293],[200,298],[186.5,304],[173,312.5],[162,322.5],[152,333.5],[144,346],[137.5,359.5],[131,372.5],[123.5,386],[115,398],[103.5,409.5],[89.5,419.5],[76.5,430.5],[63.5,442],[50,454],[36.5,468.5],[23.5,485],[14,498.5]]},
   {r:5,path:[[253.5,257.5],[261.5,270.5],[270.5,280],[281.5,287.5],[294,296.5],[307,303.5],[320,312],[332.5,322],[343,334.5],[351.5,347.5],[359.5,361.5],[369,374.5],[378.5,388],[390,401],[403.5,412.5],[418.5,425],[433.5,437.5],[448.5,450],[463.5,463.5],[476.5,476.5],[488.5,489],[498.5,499]]},
   // Le fort : la porte, puis le tour du donjon.
   {r:4.6,path:[[253.5,257.5],[253.5,273.5],[253,290],[253.5,310],[253.5,330],[253.5,346.5],[254,361.5],[254,374]]},
   {r:3.5,path:[[254,377],[240,381],[233,390],[232,405],[234,417],[242,422.5],[254,423.5],[264,422.5],[270.5,417],[272,405],[271.5,390],[266,381],[254,377]]}
  ],
  gates:[
   {at:[255.5,6],reach:14,out:[0,-1],open:()=>true,go:()=>portCross(0)},
   {at:[14,498.5],out:[-.7,.7],note:"La brume est trop épaisse pour l’instant."},
   {at:[498.5,499],out:[.7,.7],note:"La brume est trop épaisse pour l’instant."}
  ],
  // La porte du fort, le donjon et le parapet du pont de pierre.
  fronts:[
   {base:372,shape:[[241,347.5],[267,347.5],[267,372],[264,372],[263.5,363.5],[260,360.5],[248,360.5],[244.5,363.5],[244,372],[241,372]]},
   {base:413.5,shape:[[243.5,388.5],[244,385.5],[253,380.5],[253,374.5],[260.5,375],[260.5,379],[254.5,379.5],[263.5,385.5],[263.5,413.5],[243.5,413.5]]},
   {base:108,shape:[[180,105.5],[183.5,104.5],[189,103],[193.5,102.5],[198.5,102.5],[202.5,103.5],[207.5,105.5],[212,107.5],[212,109.5],[208.5,109],[202.5,106.5],[193.5,105.5],[185,106.5],[180.5,108.5]]}
  ]},
 eau:{approach:coastPath.concat(coastBridge),top:1296,skip:4,path:portPath,spurs:portSpurs,village:[59,85],prospector:[58,70]},
 feu:{approach:plainPath,top:portTop,seam:.15,path:braisePath,spurs:[],village:braise89.forge,prospector:braise89.prospector},
 air:{approach:windClimb,top:portTop,seam:.12,path:windPath,village:briseVent.mill,prospector:briseVent.prospector,
  spurs:[{visit:true,path:[[268,1115],[256,1106],[243,1099],[225,1096],[202,1096]]}]},
 terre:{approach:plainPath,top:portTop,seam:.3,path:minePath,village:rochemine.mine,prospector:rochemine.prospector,
  spurs:[{visit:true,path:[[170,1246],[183,1236],[190,1220],[193,1200],[196,1182],[199,1162]]}]},
 "feu+terre":{top:portTop,path:lavaPath,spurs:[]},
 "air+terre":{top:portTop,path:sandPath,spurs:[]},
 "air+feu":{top:portTop,path:lightningPath,spurs:[]},
 "eau+terre":{top:portTop,path:woodPath,spurs:[]},
 "eau+feu":{top:portTop,path:steamPath,spurs:[]},
 "air+eau":{top:portTop,path:icePath,spurs:[]},
 col:{top:portTop,tall:1024,path:passPath,spurs:[]}
};
// Itinéraire du bas vers le haut. s mesure la distance parcourue, virages compris.
function coastRoute(e,later,upper,gap=0){
 const land=lands[e],[start,...path]=land.path;
 const past=later?land.approach.map(([x,y])=>[x,y+land.top]).concat(land.skip?land.path.slice(land.skip):[[...start,land.seam]].concat(path)):land.path;
 // Le chapitre 3 reprend la carte au-dessus de celle du premier passage : le chemin de gauche y mène.
 const all=upper?past.map(([x,y,k])=>[x,y+portTop+gap,k]).concat([[...start,0]],path):past;
 let s=0,floor=0;
 const nodes=all.map(([x,y,k],i)=>{
  if(i){const a=all[i-1];s+=k===0?25:Math.hypot(x-a[0],y-a[1])*(k||1)}
  if(k===0)floor=s;
  return {x,y,s,veil:k!==undefined}
 });
 const route={nodes,floor,length:s};
 route.spurs=(upper?[0,portTop+gap]:[0]).flatMap(down=>land.spurs.map(({path,visit})=>{
  let length=0;
  const points=path.map(([x,y],i)=>{if(i)length+=Math.hypot(x-path[i-1][0],y-path[i-1][1]);return {x,y:y+down,s:length,veil:false}});
  return {nodes:points,floor:0,length,visit,at:coastNear(route,points[0].x,points[0].y).s}
 }));
 return route
}
function coastAt(route,s){
 const n=route.nodes;let j=1;
 while(j<n.length-1&&n[j].s<s)j++;
 const a=n[j-1],b=n[j],t=Math.max(0,Math.min(1,(s-a.s)/(b.s-a.s)));
 return {x:a.x+(b.x-a.x)*t,y:a.y+(b.y-a.y)*t,veil:b.veil&&t>0&&t<1}
}
// Direction du sentier vers l'avant, adoucie dans les virages.
function coastHeading(route,s){
 let x=0,y=0;const n=route.nodes;
 for(let j=1;j<n.length;j++){
  const a=n[j-1],b=n[j],part=Math.min(b.s,s+7)-Math.max(a.s,s-7);
  if(part>0&&!b.veil){const k=part/(b.s-a.s);x+=(b.x-a.x)*k;y+=(b.y-a.y)*k}
 }
 const size=Math.hypot(x,y);
 return size?[x/size,y/size]:[0,-1]
}
function coastNear(route,x,y,from=0){
 let best=from,away=Infinity;const n=route.nodes;
 for(let j=1;j<n.length;j++){
  const a=n[j-1],b=n[j];
  if(b.veil||b.s<=from)continue;
  const vx=b.x-a.x,vy=b.y-a.y,t=Math.max(0,Math.min(1,((x-a.x)*vx+(y-a.y)*vy)/(vx*vx+vy*vy)));
  const d=Math.hypot(a.x+vx*t-x,a.y+vy*t-y);
  if(d<away){away=d;best=a.s+(b.s-a.s)*t}
 }
 return {s:best,away}
}
// Le voyageur s'arrête devant l'épingle, sans la recouvrir.
function coastStop(route,x,y){
 const from=route.at===undefined&&y<portTop?route.floor:0,room=route.visit?28:y>portTop?91:60;
 let {s}=coastNear(route,x,y,from);
 for(;s>from;s--){const p=coastAt(route,s);if(!p.veil&&Math.hypot(p.x-x,p.y-y)>=room)break}
 return s
}
// Sentier principal ou chemin de traverse où se trouve une étape.
function coastPlace(route,x,y){
 const lane=route.spurs.find(k=>k.visit&&coastNear(k,x,y).away<72)||route;
 return {lane,s:coastStop(lane,x,y)}
}
let coastMemory=null,coastHint=true;
// Un cycle couvre la distance parcourue le long du sentier, virages compris.
// Seuil de la foulée courue, puis allure normale et plus vive de la course, en unités de carte par seconde.
const coastPace=32,coastRun=84,coastSprint=135;
// En ville, le voyageur est plus petit et la vue plus proche : la même vitesse paraîtrait bien plus grande.
const cityWalk=7.5,cityRun=23;
function coastGait(rate,previous){
 if(rate<2)return "idle";
 return rate>=coastPace*(previous==="run" ? .70 : .75)?"run":"walk"
}
// Repère de l'illustration : quatre unités par pixel de carte, point de contact (72,120).
function coastPose(){
 return {lean:0,cloth:-.20,clothSpeed:0,views:[1,0,0,0,0,0],pivot:0,stopTime:0,p:.28,j:0,e:0,strike:null,r:0,w:0,turn:0,front:false,dx:0,dy:0,offsets:[null,null],feet:[null,null],t:0}
}
// Longueur d'un cycle, et part du cycle où chaque pied touche le sol.
function coastReach(s){return (14.8+6.6*s.r+1.9*s.j+15*s.e)/(1+.055*s.j)}
function coastSupport(s){return .546-.217*s.r-.082*s.j-.075*s.e}
function coastStep(s,dist,rate,dy,slope,dt,dx){
 const {abs,sign,hypot,min,max,exp,cos,PI}=Math;
 const mix=(a,b,k)=>a+(b-a)*(1-exp(-dt*k));
 const target=dy?-sign(dy)*slope:s.turn;
 const prev=s.turn;
 if(dy){
  if(s.front!==(dy>0)){s.offsets=[null,null];s.feet=[null,null];s.front=dy>0;s.pivot=.22;s.pivotSign=Math.sign(target||prev||1)}
  s.turn=mix(s.turn,target,13)
 }
 s.t+=dt;
 const curve=(Math.atan(s.turn)-Math.atan(prev))/max(.001,dt);
 s.lean=mix(s.lean,s.pivot>0?0:max(-.095,min(.095,curve*.034))*s.w,10);
 s.pivot=max(0,s.pivot-dt);
 const side=abs(s.turn)/hypot(1,s.turn);
 const oblique=s.pivot>0?s.pivotSign:(side>.47-.12*s.j?sign(s.turn):0);
 const index=Number(s.front)+(oblique<0?4:oblique>0?2:0);
 for(let i=0;i<6;i++)s.views[i]=mix(s.views[i],Number(i===index),s.pivot>0?23:19);
 s.r=mix(s.r,min(1,max(0,(rate-18)/10)),11);
 s.w=mix(s.w,min(1,rate/10),rate>2?16:21);
 // La cadence de course se règle sans modifier le déplacement sur la côte.
 const jogging=rate>=coastPace*(s.j>.1 ? .70 : .75);
 s.j=mix(s.j,jogging?1:0,jogging?14:22);
 if(!jogging&&s.j<.005)s.j=0;
 // L'élan allonge la foulée et le temps passé en l'air. Les jambes restent lisibles à pleine vitesse.
 s.e=mix(s.e,jogging?min(1.4,max(0,(rate-30)/70)):0,jogging?8:20);s.strike=null;
 // La marche conserve son rythme. En course, compenser la nouvelle échelle du dessin.
 const units=4+s.j;
 s.dx+=dx*units;s.dy+=dy*units;
 const length=coastReach(s);
 s.p=(s.p+dist/length)%1;
 const f=s.front?1:-1,ux=s.turn/hypot(1,s.turn),uz=1/hypot(1,s.turn);
 const support=coastSupport(s);
 for(let j=0;j<2;j++){
  const q=(s.p+j*.5)%1,leg=j?1:-1;
  if(q>=support||s.w<.55){
   // Au décollage dans un virage, conserver la position acquise et rejoindre la trajectoire.
   if(s.feet[j]&&s.j>.1&&s.w>.55){
    const z=length*units*(support*.5-q)-2.1*s.j;
    s.offsets[j]=[s.feet[j][0]-s.dx-leg*6*uz-ux*z,s.feet[j][1]-s.dy-f*(uz*z-ux*leg*3.6)]
   }
   s.feet[j]=null;continue
  }
  s.offsets[j]=null;
  if(!s.feet[j]){
   const z=length*units*(support*.5-q)-2.1*s.j;
   s.feet[j]=[s.dx+leg*6*uz+ux*z,s.dy+f*(uz*z-ux*leg*3.6)];
   if(s.j>.6)s.strike=[s.feet[j][0]-s.dx,s.feet[j][1]-s.dy]
  }
 }
}
// L'arrêt n'avance jamais la position de jeu au-delà d'un duel.
function coastFinish(s){
 if(!s.stopTime)return;
 const t=minOne(s.stopTime/.52);
 function minOne(x){return Math.min(1,x)}
 const smooth=x=>x*x*(3-2*x);
 const cut=.43;
 const step=t<cut?s.stopSpan*smooth(t/cut):s.stopSpan+.5*smooth((t-cut)/(1-cut));
 s.p=(s.stopPhase+step)%1;
 s.w=t<cut?1-.47*smooth(t/cut):.53*(1-smooth((t-cut)/(1-cut)));
 s.j=s.stopRun*(1-smooth(minOne(t/.39)));
 s.r=s.stopRate*(1-smooth(minOne(t/.52)));
 s.e=s.stopPush*(1-smooth(minOne(t/.3)));
 s.feet=[null,null];s.offsets=[null,null];
 if(t>=1)s.stopTime=0
}
function coastCloth(s,dt){
 const wave=Math.sin(4*Math.PI*s.p-.5);
 const aim=-.20+.22*s.w+.29*s.j+.08*s.e+(.135+.03*s.e)*wave*s.w-.65*s.lean;
 for(let left=dt;left>0;left-=.008){
  const h=Math.min(.008,left);
  s.clothSpeed+=h*(265*(aim-s.cloth)-23*s.clothSpeed);
  s.cloth+=h*s.clothSpeed
 }
}
// Découpes du buste, sans les bras, que le code redessine. Vues : dos, face, trois quarts dos, trois quarts face.
const girlBust=[
 [[82,36],[81,48],[84,54],[88,69],[60,69],[62,50],[62,44]],
 [[83,36],[82,48],[83,54],[87,69],[59,69],[62,54],[63,44]],
 [[80,36],[79,48],[81,54],[84,69],[60,69],[62,50],[62,44]],
 [[81,36],[80,48],[82,54],[84,69],[61,69],[64,52],[64,44]]
];
function coastFigure(c,img,s,girl=false){
 const {sin,cos,hypot,PI,atan2,sqrt,min,max,abs}=Math, tau=2*PI;
 const {r,p,w,front,turn,e}=s,f=front?1:-1;
 const U=turn/hypot(turn,1),V=1/hypot(turn,1),side=abs(U)>.47-.12*s.j;
 const jog=s.j, mix=(a,b)=>a+(b-a)*jog;
 const reach=coastReach(s)*(4+jog),contact=coastSupport(s),span=reach*contact;
 // Hermite. Vitesse du talon identique de part et d'autre du contact.
 function arc(t,nodes){
  for(let i=1;i<nodes.length;i++){
   const [l,a,da]=nodes[i-1],[h,b,db]=nodes[i];
   if(t>h)continue;
   const d=h-l,u=(t-l)/d;
   return a+(b-a)*u*u*(3-2*u)+d*u*(1-u)*((1-u)*da-u*db)
  }
  return nodes.at(-1)[1]
 }
 const wave=sin(p*tau),roll=sin((p-.025)*tau);
 const rise=w*mix((2.1+2.7*r)*(.5-.5*cos(2*tau*(p-.055-.08*r)))-2.5-2*r,
   -.70+1.6*e-(3.65+2.6*e)*cos(2*tau*(p-.112))-.24*cos(4*tau*(p-.112)));
 const hip=62-rise-1.6*w*(1-r),mid=72+V*(1.55-.75*r)*roll*w;
 const project=(x,y,z)=>[mid+V*x+U*z,y+f*(V*z-U*x)*.52];
 const ink='#482815';
 function oval(x,y,a,b,color,stroke=false){
  c.beginPath();c.ellipse(x,y,a,b,0,0,tau);c.fillStyle=color;c.fill();if(stroke){c.strokeStyle=ink;c.lineWidth=.85;c.stroke()}
 }
 function piece(x,y,sw,sh,a,b,width,color,flip=1){
  const h=hypot(b[1]-a[1],b[0]-a[0]);
  c.save();c.translate(...a);c.rotate(-atan2(b[0]-a[0],b[1]-a[1]));c.scale(flip,1);
  c.fillStyle=color;c.beginPath();c.roundRect(-width*.36,-2,width*.72,h+4,width*.32);c.fill();
  c.drawImage(img,x,y,sw,sh,-width/2,-2.5,width,h+5);c.restore()
 }
 c.save();c.lineJoin='round';c.lineCap='round';
 const flight=p%.5>contact?jog*sin(PI*((p%.5)-contact)/(.5-contact)):0;
 oval(72,120,15+2*flight,2.4+.55*flight,'rgba(63,31,9,'+(.16-.085*flight)+')');
 const legs=[],arms=[];
 for(const a of [-1,1]){
  const j=a>0?1:0,q=(p+j*.5)%1,u=max(0,(q-contact)/(1-contact));
  const sinU=sin(PI*u);
  const release=-span*.5-2.1,land=span*.5-2.1,v=-reach*(1-contact);
  const ahead=q<contact?span/2-reach*q-2.1*jog:mix(-span/2+span*u-reach/tau*sin(tau*u),
    arc(u,[[0,release,v],[.17,release-15,0],[.48,-9,109],[.78,land+14,0],[1,land,v]]));
  const heel=q<contact?arc(q/contact,[[0,0,0],[.52,0,0],[1,5,21]]):
    arc(u,[[0,5,21*(1-contact)/contact],[.18,14+3*e,59],[.39,26+7*e,0],[.63,19+3*e,-49],[.81,10.5,-45],[1,0,0]]);
  const lastStep=s.stopTime?max(0,(s.stopTime/.52-.43)/.57):0;
  const lift=w*mix((3.8+10.2*r)*sinU*sinU*(1+.49*cos(PI*u)),heel)+(j===s.lastFoot?3.6*sin(PI*min(1,lastStep))**2:0);
  const lock=s.feet[j],lateral=a*(7-w);
  let gx=lateral*V+U*ahead,gy=f*(V*ahead-U*lateral*.60);
  if(lock){gx=lock[0]-s.dx;gy=lock[1]-s.dy}
  if(!lock&&s.offsets[j]&&jog){const k=jog*(1-u)**3;gx+=k*s.offsets[j][0];gy+=k*s.offsets[j][1]}
  gx=a*8*V*(1-w)+gx*w;gy=-f*U*a*4*(1-w)+gy*w;
  const drift=jog*sinU*sinU;
  // Raccourci de perspective pendant le vol, sans déplacer le point de contact.
  const airBlend=jog*min(1,sinU*4);
  gy*=1-.50*airBlend;
  const strideX=U*ahead*airBlend*.23;
  const ankle=[72+gx+strideX,113+gy*(1-.56*drift)-lift*(1-f*V*.29*jog)],H=project(a*6.6,hip,-a*1.1*w*wave);
  const toeRoll=jog*(q<contact?heel/5:arc(u,[[0,1,.6],[.32,1.45,0],[.8,-.24,0],[1,0,0]]));
  ankle[0]+=U*toeRoll*2.7;
  const z=mix((gx*U+gy*V*f)*1.13,ahead);
  const down=113-lift-hip;
  const len=hypot(z,down),bend=sqrt(max(0,mix(26.75,26.3)**2-len**2/4));
  const kneeZ=z*.5+bend*down/len;
  const kneeY=hip+down*.5-bend*z/len;
  const K=[(H[0]+ankle[0])/2+U*(kneeZ-z/2+drift*4)+a*.65,kneeY+(gy+H[1]-hip)/2+f*V*(kneeZ-z*.5)*.49];
  if(front&&jog&&lift>0){
   const fold=max(0,K[1]-ankle[1]+6)*jog*min(1,lift/5);
   K[1]-=fold*.62;
   ankle[1]+=fold*.38
  }
  const draw=()=>{
   const upper=()=>piece(74,girl?69:64,15,girl?20:25,H,K,15,'#774826',a);
   const lower=()=>piece(75,86,13,28,K,ankle,12.4,'#653817',a);
   const boot=()=>{
    c.save();c.translate(...ankle);
    const dir=abs(U)<.16?a:Math.sign(U);
    c.scale(dir,1);
    const pitch=w*(mix(.52*sinU+.27*sin(tau*u)-.14*cos(tau*q),0)+toeRoll*.76)*abs(U);
    c.rotate(pitch);
    const toe=abs(U)*6.5;
    oval(toe*.5,4,5.5+toe*.5,2.4,'#351e15');
    oval(toe*.5,2,5.4+toe*.5,3.8,'#774122',true);
    c.drawImage(img,front?203:78,108,front?13:15,12,-5.7,-5,12+toe,11);
    c.strokeStyle='#482615';c.lineWidth=1.5;c.beginPath();c.moveTo(-4,5);c.quadraticCurveTo(0,6,4+toe,5);c.stroke();
    if(!front&&lift>1){c.globalAlpha=min(1,(lift-1)*.18)*V;oval(.4,4,4.7,3+min(4,lift*.3),'#512813',true);c.strokeStyle='#996337';c.lineWidth=.8;for(let t of [1,4,7]){c.beginPath();c.moveTo(-3,t);c.lineTo(3,t);c.stroke()}}
    c.restore()
   };
   if(front){lower();upper();boot()}else{upper();lower();boot()}
   
  };
  if(lift<4)oval(72+gx,120+gy,6.5,1.35,'rgba(61,29,6,'+(.35*(1-lift/4))+')');
  legs.push({draw,depth:f*(V*z*.42-U*a*15)});
  const swing=-cos(tau*(q-.035+.143*jog))*w;
  const theta=mix(-.13,-.27)*w+mix(r*.16+.38,.86+.24*e)*swing;
  const fore=theta+.15+w*mix(.26+.89*r,1.49+.12*swing);
  const az=3*w*U*U+(2.1+1.6*jog)*swing+5.65*jog;
  const shoulderDrop=jog*(2.5+V*1.6);
  const shoulder=project(a*12.3,hip-29.5+shoulderDrop+.45*swing,az);
  const elbow=project(a*15.3,hip-29.5+shoulderDrop+16*cos(theta),az+16*sin(theta));
  const hand=project(a*(16.6-2.6*r*w*(1+swing)),hip-29.5+shoulderDrop+16*cos(theta)+14*cos(fore),az+16*sin(theta)+14*sin(fore));
  
  if(jog){
   const damp=.38*jog*V;
   elbow[1]-=damp*f*(az+16*sin(theta))*.52;
   hand[1]-=damp*f*(az+16*sin(theta)+14*sin(fore))*.52;
   if(front)hand[0]-=a*jog*V*max(0,swing)*4
  }
  arms.push({near:side?-a*f*U>0:front,paint(){
   function sleeve(a,b,w,colors,cuff){
    c.save();c.translate(...a);c.rotate(-atan2(b[0]-a[0],b[1]-a[1]));
    const h=max(3,hypot(b[1]-a[1],b[0]-a[0])),grad=c.createLinearGradient(-w,0,w,0);
    colors.forEach((v,i)=>grad.addColorStop(i/(colors.length-1),v));
    c.beginPath();c.roundRect(-w,-3.6,w*2,h+5,w*.8);c.fillStyle=grad;c.fill();c.strokeStyle=ink;c.lineWidth=.9;c.stroke();
    if(cuff){c.beginPath();c.roundRect(-w-.2,h-4,2*w+.4,4.7,1.3);c.fillStyle='#edcd97';c.fill();c.stroke();c.strokeStyle='#ad7743';c.beginPath();c.moveTo(-w,h-1);c.lineTo(w-1,h-2);c.stroke()}
    c.restore()
   }
   sleeve(shoulder,elbow,4.7,s.g3?['#202036','#3c425f','#545a7a','#282742']:['#443113','#837138','#a99952','#574829'],true);
   sleeve(elbow,hand,3.35,['#895130','#f1c38c','#ad7445'],false);
   oval(hand[0],hand[1],4,5,'#69371c',true);oval(hand[0]-1.15,hand[1]-1,1.8,2.1,'#a46b36');
   c.drawImage(img,girl?214:212,57,9,12,hand[0]-4,hand[1]-5,8,10);
  }})
 }
 for(const arm of arms)if(!arm.near)arm.paint();
 oval(mid,hip+1,13,7,s.g3?'#35354a':'#714529',true);
 legs.sort((a,b)=>a.depth-b.depth).forEach(l=>l.draw());
 c.save();c.translate(mid,hip);c.rotate(U*mix(.055+.16*r,.365+.13*e)*w-.026*wave*w+s.lean);
 const peak=max(...s.views),facing=s.views.indexOf(peak);
 const layers=s.views.map((alpha,k)=>({alpha,k})).filter(v=>v.alpha>.004).sort((a,b)=>a.alpha-b.alpha);
 const fold=1-Math.abs(1-2*(s.views[4]+s.views[5]));
 for(const {alpha,k} of layers){
 c.save();c.globalAlpha=k===facing?1:alpha*.50;
 if(k>=4)c.scale(-1,1);
 const id=k>=4?k-2:k;
 c.scale(1-.24*(1-peak),1-jog*V*(.085+.05*e));c.translate(-72,-62);
 c.save();c.beginPath();c.moveTo(23,0);c.lineTo(100,0);c.lineTo(100,32);
 if(girl){for(const [x,y] of girlBust[id])c.lineTo(x,y);c.lineTo(53,44);c.lineTo(47,50);c.lineTo(44,69-13*e);c.lineTo(12,69-13*e)}
 else{c.lineTo(85,33);c.lineTo(83,65);c.lineTo(61,65);c.lineTo(60,40);c.lineTo(53-2*jog,42);c.lineTo(49-9*jog,66-10*jog);c.lineTo(12,69-9*jog);}
 c.closePath();c.clip();
 c.save();c.beginPath();c.rect(53,0,75,70);c.clip();c.drawImage(img,id*128,0,128,70,0,0,128,70);c.restore();
 if(k===facing){
 c.save();c.beginPath();c.rect(0,0,53.35,70);c.clip();
 c.translate(53,39);c.scale(1-.94*fold,1);c.rotate(s.cloth);c.translate(-53,-39);
 c.drawImage(img,id*128,0,128,70,0,0,128,70);c.restore();}
 c.restore();
 c.restore()
 }
 c.restore();
 for(const arm of arms)if(arm.near)arm.paint();
 c.restore()
}

function coastAnimator(hero,port=false){
 const girl=SV.avatar==="f";
 const sprite=document.createElement("canvas"),sheet=new Image(),s=coastPose();
 sprite.width=sprite.height=160;
 const c=sprite.getContext("2d");
 if(!c)return null;
 sprite.className="coastBoy";sprite.setAttribute("aria-hidden","true");
 let ready=false,gait="idle",veil=false;
 // G3 : sud (face) = 0, est = 4, nord = 8, ouest = 12.
 // 16 vues au repos ; 9 rangées de marche puis 9 de course, avec symétrie gauche.
 let g3=port&&!girl,heading=8,angle=null,cycle=0;
 function drawG3(){
  const moving=gait!=="idle",mirror=moving&&heading>8;
  const row=moving?(gait==="run"?10:1)+(mirror?16-heading:heading):0;
  const frame=moving?Math.floor(16*cycle):heading;
  c.save();
  c.translate(72,120);
  if(mirror)c.scale(-1,1);
  c.drawImage(sheet,128*frame,128*row,128,128,-64,-120,128,128);
  c.restore()
 }
 function advanceG3(distance,rate,dx,dy,dt){
  if(dx||dy){
   const target=Math.atan2(dx,dy)*8/Math.PI;
   if(angle===null)angle=target;
   // Tourner par le chemin le plus court, sans oscillation près des limites de secteur.
   const delta=(target-angle+24)%16-8,step=Math.min(1,dt*40);
   angle=(angle+Math.max(-step,Math.min(step,delta))+16)%16;
   if(Math.abs((angle-heading+24)%16-8)>.57)heading=Math.round(angle)%16
  }
  gait=distance?coastGait(rate,gait):"idle";
  // Le trajet est mesuré dans le repère du héros de la côte.
  const length=(gait==="run"?cityRun*.64:cityWalk*.96)*(6.25/2.25);
  if(gait!=="idle")cycle=(cycle+distance/length)%1
 }
 function paint(){
  const show=ready&&!MAPOFF;
  hero.style.opacity=show||veil?"0":"";
  sprite.hidden=!show;sprite.style.opacity=veil?"0":"";
  sprite.style.left=hero.style.left;sprite.style.top=hero.style.top;
  sprite.dataset.gait=gait;
  sprite.dataset.view=g3?(heading<4||heading>12?"front":"back"):s.front?"front":"back";
  if(!show)return;
  if(port){
   const frame=g3?cycle:s.p;
   const lift=gait==="idle"?0:Math.abs(Math.sin(frame*2*Math.PI))*(gait==="run"?1:.45);
   sprite.style.setProperty("--lift",lift.toFixed(2)+"px");
  }
  c.setTransform(1,0,0,1,16,16);c.clearRect(-16,-16,160,160);
  if(g3)drawG3();
  else coastFigure(c,sheet,s,girl)
 }
 // Chaque appui soulève un peu de poussière, qui reste sur le chemin derrière le voyageur.
 const dust=[];let next=0;
 function puff([x,y],dx,dy){
  if(!hero.animate)return;
  const road=hero.parentNode,i=next++%8,dot=dust[i]||=document.createElement("i");
  if(!dot.isConnected){dot.className="coastDust";dot.setAttribute("aria-hidden","true");hero.before(dot)}
  const k=sprite.clientWidth/160,size=Math.hypot(dx,dy)||1,back=sprite.clientWidth*.34;
  dot.style.left=hero.style.left;dot.style.top=hero.style.top;
  const at=(drift,scale)=>"translate("+(x*k-dx/size*drift)+"px,"+(y*k-dy/size*drift-drift*.35)+"px) translate(-50%,-60%) scale("+scale+")";
  dot.getAnimations().forEach(a=>a.cancel());
  dot.animate([{transform:at(0,.35),opacity:.45+.5*s.e},{transform:at(back*.7,.8),opacity:.4+.4*s.e,offset:.4},{transform:at(back,1),opacity:0}],{duration:420+140*s.e,easing:"ease-out"})
 }
 sheet.onload=()=>{
  if(!hero.isConnected)return;
  if(g3&&(sheet.naturalWidth!==2048||sheet.naturalHeight!==2432)){sheet.onerror();return}
  if(!g3&&(sheet.naturalWidth!==512||sheet.naturalHeight!==128))return;
  ready=true;hero.after(sprite);paint()
 };
 if(g3)sheet.onerror=()=>{sheet.onerror=null;g3=false;sheet.src="art/foulee.webp"};
 sheet.src=g3?"art/g3-port-360-v2.webp":girl?"art/foulee-fille.webp":"art/foulee.webp";
 return (distance,rate,dy=0,slope=0,dt=0,dx=0,release=false,hidden=false)=>{
  veil=hidden;
  if(g3){advanceG3(distance,rate,dx,dy,dt);paint();return false}
  if(!dt||MAPOFF||!release)s.stopTime=0;
  if(release&&dt&&!MAPOFF&&!s.stopTime&&s.j>.55){
   s.stopTime=.0001;s.stopPhase=s.p;s.stopRun=s.j;s.stopRate=s.r;s.stopPush=s.e;
   s.stopSpan=.5-s.p%.5;if(s.stopSpan<.12)s.stopSpan+=.5;
   s.lastFoot=Math.round(2*(s.stopPhase+s.stopSpan))%2
  }
  // Dans les virages presque horizontaux, conserver le dernier profil.
  if(port&&girl&&dx&&Math.abs(dy)<.12*Math.abs(dx)){
   dy=(s.front?1:-1)*.001;slope=(s.front?-1:1)*Math.sign(dx)*4
  }
  coastStep(s,distance,rate,dy,slope,dt||.016,dx);
  if(s.stopTime){s.stopTime+=dt;coastFinish(s)}
  else if(!rate&&!distance){s.w=0;s.r=0;s.j=0;s.e=0;s.feet=[null,null]}
  coastCloth(s,dt||.016);
  gait=s.stopTime?"walk":coastGait(rate,gait);
  paint();
  if(s.strike&&ready&&!MAPOFF&&!veil&&rate>coastPace)puff(s.strike,dx,dy)
  return !MAPOFF&&release&&(s.stopTime>0||Math.abs(s.cloth+.20)>.002||Math.abs(s.clothSpeed)>.04||Math.abs(s.lean)>.001||s.pivot>0||Math.max(...s.views)<.995)
 }
}
function mountCoast(panel,pin){
 if(panel.coastFocus)return panel.coastFocus();
 const root=panel.parentNode,road=panel.querySelector(panel.dataset.coast==="port"?".scene209":".approachRoad"),hero=panel.querySelector(".hero209");
 if(!road||!hero)return;
 const past=panel.querySelector(".past262"),port=panel.dataset.coast==="port",e=panel.dataset.land,land=lands[e],tall=land.tall||portTop,top=port?0:land.top,line=past?4:0;
 const place=k=>k&&k.split(",").map((v,i)=>v*(i?tall/100:5.12));
 const route=coastRoute(e,panel.dataset.later==="1",!!past),goal=place(panel.dataset.goal),from=place(panel.dataset.from);
 const stage=coastPlace(route,...goal),origin=from?coastPlace(route,...from):{lane:route,s:route.floor};
 // Le sentier s'arrête à l'étape en cours, ou à l'embranchement qui y mène.
 const last209=stage.lane===route?stage.s:stage.lane.at;
 if(origin.lane===route)origin.s=Math.min(origin.s,last209);
 const spurs=route.spurs.filter(k=>k.at<=last209);
 const limit=k=>k===route?last209:k===stage.lane?stage.s:k.length;
 const main=k=>k.lane===route?k.s:k.lane.at,side=k=>k.lane===route?0:k.s;
 const leg=origin.lane===stage.lane?Math.abs(stage.s-origin.s):Math.abs(main(stage)-main(origin))+side(stage)+side(origin);
 // Les longues étapes se courent plus vite, pour ne pas devenir une attente.
 // Un petit geste fait marcher. Au-delà, l'allure monte jusqu'à la course.
 const allure=force=>force<.35?force/.35*22:22+(force-.35)/.65*(pace-22);
 const swift=leg=>Math.max(coastRun,Math.min(coastSprint,leg/3.7));
 let pace=swift(leg);
 const key=[SV.ord.join("/"),e,panel.dataset.coast,panel.dataset.goal,!!past,SV.avatar,SV.ms||0].join("-");
 // Au carrefour et au bout du chemin, le choix reste au joueur.
 const opens=!["mel","npick"].includes(pin.dataset.a);
 const kept=coastMemory?.key===key?coastMemory:null;
 let lane=kept?[route,...route.spurs][kept.lane]:origin.lane,s=kept?kept.s:origin.s;
 let push=null,latch=null,speed=0,target=null,then=null,raf=0,last=0,stride=0,face=1;
 const hint=document.createElement("div");
 hint.className="coastGuide";hint.textContent="Maintiens et glisse le long du chemin";
 const bubble=()=>{const b=root.querySelector(".abub");return !!b&&b.style.display!=="none"};
 if(coastHint&&!bubble()&&!root.querySelector(".extra262"))root.append(hint);
 const blocked=()=>!panel.isConnected||!panel.clientHeight||document.hidden||!!document.querySelector("dialog[open]")||bubble()||$("ov")?.style.display==="flex";
 const clip=(v,a,b)=>Math.max(a,Math.min(b,v));
 const animateBoy=coastAnimator(hero);
 const paper=road.parentNode;
 let base=0,unit=0,camera=null;
 function shift(value){for(const sheet of [paper,past])if(sheet)sheet.style.transform=value}
 function measure(){
  if(!paper)return;
  shift("none");panel.scrollTop=0;
  const rect=road.getBoundingClientRect();
  unit=rect.width/512;
  base=rect.top-panel.getBoundingClientRect().top-top*unit;camera=null
 }
 const mist=panel.querySelector(".mist209"),clear=!mist||mist.style.bottom==="100%";
 let settling=false;
 const depth=(route.nodes[0].y>portTop*(past?2:1)?land.top+1024:tall)+(past?portTop:0);
 function draw(moving=false,distance=0,rate=0,dx=0,dy=0,dt=0,release=false){
  const {x,y,veil}=coastAt(lane,s),bounce=moving&&!MAPOFF?Math.abs(Math.sin(stride))*2:0;
  const [hx,hy]=coastHeading(lane,s),along=dx*hx+dy*hy<0?-1:1;
  // Pente vue par l'animation : vers la droite ou la gauche, que le chemin monte ou descende.
  const slope=(dy>0?-1:1)*along*Math.max(-4,Math.min(4,hx/Math.max(.05,Math.abs(hy))));
  hero.style.left=x/5.12+"%";
  hero.style.top=y>portTop&&line?"calc("+y*100/tall+"% + "+line+"px)":y*100/tall+"%";
  hero.style.transform="translate(-50%,-100%) translateY(-"+bounce+"px) scaleX("+face+")";
  if(veil)hero.style.opacity="0";else if(!animateBoy)hero.style.opacity="";
  if(animateBoy)settling=animateBoy(distance,rate,dy,slope,dt,dx,release,veil);
  if(!paper||!unit)return;
  const height=panel.clientHeight;
  // Sans brume au-dessus de l'étape, la vue s'arrête au bord haut du parchemin.
  const aim=clip(base+y*unit-height*.61,clear?Math.max(0,base):0,Math.max(0,base+depth*unit+Math.min(height*.33,165)-height));
  camera=camera===null||MAPOFF?aim:camera+(aim-camera)*(1-Math.exp(-dt*14));
  shift("translate3d(0,"+(-camera)+"px,0)");
 }
 function resetCoastGesture(){release();push=null;latch=null}
 function stop(){
  resetCoastGesture();target=then=null;speed=0;last=0;cancelAnimationFrame(raf);raf=0;
  if(panel.isConnected)draw()
 }
 // Le doigt choisit un sens sur le sentier. Ce sens tient dans les virages, tant que le doigt ne change pas de direction.
 function demandOf(){
  if(target){
   if(target.lane===lane)return Math.sign(target.s-s)*.82;
   if(lane!==route)return -.82;
   return fork(target.lane)?0:Math.sign(target.lane.at-s)*.82
  }
  if(!push)return 0;
  const [x,y,force]=push;
  if(coastAt(lane,s).veil&&latch)return latch.way*force;
  const [hx,hy]=coastHeading(lane,s),along=x*hx+y*hy;
  if(lane===route)for(const k of spurs){
   // Près d'un embranchement, le doigt choisit le chemin le plus proche de sa direction.
   const [kx,ky]=coastHeading(k,0),aside=x*kx+y*ky,led=k===stage.lane&&s>=last209&&aside>-.35;
   if(Math.abs(k.at-s)<Math.max(16,Math.abs(speed)*.27)&&(led||aside>.7&&aside>Math.abs(along)+.12))return fork(k)?force:Math.sign(k.at-s)*force
  }
  // Au bout d'un chemin de traverse déjà visité, tout nouveau geste ramène au sentier.
  if(!latch&&lane!==route&&lane!==stage.lane&&s>=lane.length-3)latch={x,y,way:-1,free:true};
  if(!latch||x*latch.x+y*latch.y<.85){
   const way=Math.abs(along)>.15?Math.sign(along):latch?.way||(y<=0?1:-1);
   latch={x,y,way}
  }
  return !latch.free&&along*latch.way<-.35?0:latch.way*force
 }
 // Passe du sentier au chemin de traverse une fois l'embranchement atteint.
 function fork(k){
  if(Math.abs(k.at-s)>Math.max(1.5,Math.abs(speed)*.03))return false;
  lane=k;s=0;latch=push?{x:push[0],y:push[1],way:1}:null;return true
 }
 function tick(t){
  raf=0;
  if(blocked()){stop();return}
  const dt=last?Math.min(.045,(t-last)/1000):.016;last=t;
  const here=lane,demand=demandOf(),wanted=Math.sign(demand)*allure(Math.abs(demand));
  speed+= (wanted-speed)*(1-Math.exp(-dt*(demand?13:24)));
  if(!demand&&Math.abs(speed)<1)speed=0;
  const before=s,old=coastAt(lane,s),end=limit(lane);let reached=false;
  s=clip(s+speed*dt,0,end);
  if(target?.lane===lane&&(before-target.s)*(s-target.s)<=0){s=target.s;target=null;speed=0;reached=!!then}
  const now=coastAt(lane,s),jump=now.veil||old.veil,dx=jump?0:now.x-old.x,dy=jump?0:now.y-old.y;
  const back=lane!==route&&s===0&&speed<0;
  if(back){s=lane.at;lane=route;latch=null}
  if(s!==before||lane!==here){
   stride+=Math.abs(s-before)*.26;
   if(Math.abs(dx)>.02)face=dx>0?1:-1;
   coastMemory={key,s,lane:lane===route?0:route.spurs.indexOf(lane)+1}
  }
  const traveled=Math.hypot(dx,dy);
  draw(speed!==0,traveled,speed&&dt>0?traveled/dt:0,dx,dy,dt,!demand);
  if(reached){const button=then;stop();button.click();return}
  if(lane===stage.lane&&!back&&s===end&&(before<end||demand>0)){
   stop();
   if(opens&&!root.querySelector('[data-a="resume"]'))pin.click();
   return
  }
  const stuck=lane===route&&s===0&&demand<0;
  if(stuck||lane!==stage.lane&&s===end&&demand>0&&!back&&lane!==route){speed=0;draw()}
  if(settling||speed||target||(push&&!stuck))raf=requestAnimationFrame(tick);
  else last=0
 }
 function run(){hint.remove();coastHint=false;if(!raf)raf=requestAnimationFrame(tick)}
 // Le point du sentier le plus proche d'un endroit de l'écran.
 function nearest(x,y){
  const b=road.getBoundingClientRect(),zoom=b.width/512,ty=(y-b.top)/zoom+top,tx=(x-b.left)/zoom;
  return [route,...spurs].map(k=>({lane:k,...coastNear(k,tx,ty,k===route&&ty<portTop?route.floor:0)})).sort((a,b)=>a.away-b.away)[0]
 }
 function placeOf(button){
  const b=button.getBoundingClientRect(),near=nearest(b.left+b.width/2,b.top+b.height/2);
  return {lane:near.lane,s:clip(near.s,0,limit(near.lane))}
 }
 // Un voyage depuis l'onglet Quêtes dépose directement devant le village.
 panel.coastArrive=button=>{
  stop();({lane,s}=placeOf(button));
  coastMemory={key,s,lane:lane===route?0:route.spurs.indexOf(lane)+1};
  camera=null;draw()
 };
 panel.coastFocus=()=>{measure();stop()};
 panel.coastWalk=()=>{if(blocked())return;stop();if(lane===stage.lane&&s>=stage.s)return pin.click();target=stage;run()};
 const release=coastControls(panel,pin,{blocked,stop,focus:panel.coastFocus,end:resetCoastGesture,gone:()=>cancelAnimationFrame(raf),
  steer(v){push=v;if(v){target=then=null;run()}},
  visit(button){
   const place=button!==pin&&panel.contains(button)?placeOf(button):stage;
   const gap=lane===place.lane?Math.abs(place.s-s):Math.abs(main(place)-main({lane,s}))+side(place)+side({lane,s});
   if(gap<12)return false;
   stop();target=place;then=button;pace=swift(gap);run();return true
  },
  tap(e){
   const near=nearest(e.clientX,e.clientY);
   if(near.away<40){target={lane:near.lane,s:clip(near.s,0,limit(near.lane))};run()}
  }
 });
 measure();draw()
}
// Gestes communs aux sentiers et à la ville : maintenir et glisser, toucher, flèches du clavier, interruptions.
// steer reçoit [x, y, force], ou null au centre. La fonction rendue oublie le geste en cours.
const coastPlaces=new Set(["mnode","mvil","mvil2","npick","questVisit","regionPass","regionNext","regionIceInfo","regionFight"]);
function coastControls(panel,pin,{blocked,stop,focus,steer,end,tap,visit,gone}){
 let pointer=null,held=null;
 // Un geste peut partir de l'épingle : un appui l'ouvre, un glissement dirige le voyageur.
 let pinDrag=-Infinity; // Le premier appui n’est pas la fin d’un glissement.
 panel.addEventListener("click",e=>{if(e.isTrusted&&e.timeStamp-pinDrag<400){e.preventDefault();e.stopPropagation()}},true);
 // En ville, le bandeau ne rouvre une rencontre que sur place.
 panel.parentNode.addEventListener("click",e=>{
  const button=e.isTrusted&&e.timeStamp-pinDrag>=400&&e.target.closest("#scroll209 [data-a],.scrollBar209 button:first-child");
  if(!button||!coastPlaces.has(button.dataset.a))return;
  if(!blocked()&&!visit(button))return;
  e.preventDefault();e.stopPropagation()
 },true);
 panel.addEventListener("pointerdown",e=>{
  const button=e.target.closest("button,[data-a]"),onPin=button===pin;
  if(blocked()||pointer||!e.isPrimary||e.button!==0||button&&!onPin)return;
  stop();if(!onPin)panel.setPointerCapture(e.pointerId);
  pointer={id:e.pointerId,x:e.clientX,y:e.clientY,drag:false,pin:onPin};
 });
 panel.addEventListener("pointermove",e=>{
  if(e.pointerId!==pointer?.id)return;
  const dx=e.clientX-pointer.x,dy=e.clientY-pointer.y,len=Math.hypot(dx,dy);
  if(pointer.pin&&!pointer.drag){if(len<=12)return;panel.setPointerCapture(e.pointerId)}
  if(len>6)pointer.drag=true;
  steer(len>6?[dx/len,dy/len,Math.min(1,(len-6)/42)]:null)
 });
 panel.addEventListener("pointerup",e=>{
  if(e.pointerId!==pointer?.id)return;
  const short=!pointer.drag&&!pointer.pin;
  if(pointer.pin&&pointer.drag)pinDrag=e.timeStamp;
  end();
  if(short)tap(e)
 });
 for(const type of ["pointercancel","lostpointercapture"])panel.addEventListener(type,e=>{
  // L'épingle cède le doigt au panneau : ce n'est pas la fin du geste.
  if(pointer?.id===e.pointerId&&!(type==="lostpointercapture"&&pin.contains?.(e.target)))stop()
 });
 const events=new AbortController(),opts={signal:events.signal};
 window.addEventListener("blur",stop,opts);
 window.addEventListener("resize",focus,opts);
 document.addEventListener("visibilitychange",stop,opts);
 const arrows={ArrowUp:[0,-1,1],ArrowDown:[0,1,1],ArrowLeft:[-1,0,1],ArrowRight:[1,0,1]};
 window.addEventListener("keydown",e=>{
  if(!arrows[e.key]||blocked()||pointer||e.altKey||e.ctrlKey||e.metaKey||e.target.closest("input,textarea,select,[contenteditable]"))return;
  e.preventDefault();held=arrows[e.key];steer(held)
 },opts);
 window.addEventListener("keyup",e=>{if(!pointer&&held&&held===arrows[e.key])end()},opts);
 const observer=new MutationObserver(()=>{
  if(!panel.isConnected){events.abort();observer.disconnect();gone()}
 });
 observer.observe(document.body,{childList:true,subtree:true});
 return ()=>{pointer=null;held=null}
}
// Le plan d'une ville : des tronçons où marcher, et les croisements qui les relient.
function streetNet(land){
 if(land.net)return land.net;
 const parts=[],nodes=[],streets=land.streets.concat((land.alleys||[]).map(path=>({r:2.2,path,alley:true})));
 // Un trajet automatique préfère les rues aux ruelles.
 const link=(a,b)=>{const d=Math.hypot(a.x-b.x,a.y-b.y)*(streets[a.street].alley||streets[b.street].alley?1.6:1);a.links.push([b,d]);b.links.push([a,d])};
 streets.forEach(({r,path},street)=>path.forEach(([x,y],i)=>{
  const n={x,y,street,turnRadius:streets[street].turnRadius,links:[]},before=nodes.at(-1);
  if(i){link(before,n);parts.push({a:before,b:n,r,alley:streets[street].alley})}
  nodes.push(n)
 }));
 // Deux chemins se rejoignent là où ils se touchent. Une ruelle ne coupe pas à travers une maison.
 const open=(a,b)=>[.2,.35,.5,.65,.8].every(t=>streetSnap({parts},a.x+(b.x-a.x)*t,a.y+(b.y-a.y)*t).gap<1);
 nodes.forEach((n,i)=>{for(const k of nodes.slice(0,i))if(k.street!==n.street&&Math.hypot(k.x-n.x,k.y-n.y)<11&&(!streets[n.street].alley||open(k,n)))link(k,n)});
 // Une rue qui se referme entoure un obstacle. On garde son centre.
 const loops=streets.map(({path})=>path[0].join()===path.at(-1).join()&&{x:path.reduce((n,k)=>n+k[0],0)/path.length,y:(Math.min(...path.map(k=>k[1]))+Math.max(...path.map(k=>k[1])))/2});
 // Une ruelle se prend par ses deux bouts, et de plus près qu'une rue.
 const lane=([[x,y],to,far=to],street,near)=>{const d=Math.hypot(far[0]-x,far[1]-y);return {street,near,alley:near<15,at:{x,y},to:{x:to[0],y:to[1]},way:[(far[0]-x)/d,(far[1]-y)/d]}};
 const lanes=streets.flatMap(({path,alley},street)=>alley?[lane(path,street,9),lane(path.slice().reverse(),street,9)]:[lane(path,street,15),lane(path.slice().reverse(),street,15)]).filter(k=>!loops[k.street]);
 return land.net={parts,nodes,loops,lanes,rings:loops.map((k,i)=>k&&{parts:parts.filter(n=>n.a.street===i)}),main:{parts:parts.filter(k=>!k.alley)}}
}
// Point praticable le plus proche. Dans une rue, c'est le point demandé.
function streetSnap(net,x,y){
 let best={gap:Infinity};
 for(const part of net.parts){
  const {a,b,r}=part,vx=b.x-a.x,vy=b.y-a.y,t=Math.max(0,Math.min(1,((x-a.x)*vx+(y-a.y)*vy)/(vx*vx+vy*vy)));
  const px=a.x+vx*t,py=a.y+vy*t,d=Math.hypot(x-px,y-py),gap=Math.max(0,d-r);
  if(gap<best.gap)best={gap,part,x:gap?px+(x-px)*r/d:x,y:gap?py+(y-py)*r/d:y};
  if(gap<1e-6)break
 }
 return best
}
// Un pas. Contre un bord, le voyageur glisse le long de la rue sans perdre son allure.
function streetStep(net,p,dx,dy){
 const step=Math.hypot(dx,dy),a=streetSnap(net,p.x+dx,p.y+dy),gx=a.x-p.x,gy=a.y-p.y,g=Math.hypot(gx,gy);
 if(!step||g<step*.25)return p;
 const b=streetSnap(net,p.x+gx/g*step,p.y+gy/g*step);
 return {x:b.x,y:b.y}
}
// Le plus court chemin par les rues, jusqu'au point praticable le plus proche de la destination.
function streetWay(net,from,to){
 const end=streetSnap(net,to.x,to.y),here=streetSnap(net,from.x,from.y);
 if(end.part===here.part)return [end];
 const cost=new Map(),back=new Map(),todo=new Set(net.nodes);
 for(const n of [here.part.a,here.part.b])cost.set(n,Math.hypot(n.x-from.x,n.y-from.y));
 while(todo.size){
  let n=null;for(const k of todo)if(cost.has(k)&&(!n||cost.get(k)<cost.get(n)))n=k;
  if(!n)break;todo.delete(n);
  for(const [k,d] of n.links)if(cost.get(n)+d<(cost.get(k)??Infinity)){cost.set(k,cost.get(n)+d);back.set(k,n)}
 }
 const far=n=>(cost.get(n)??Infinity)+Math.hypot(n.x-end.x,n.y-end.y),{a,b}=end.part,way=[end];
 for(let n=far(a)<far(b)?a:b;n;n=back.get(n))way.unshift(n);
 return way
}
// Bruitages très courts générés localement. Pas de piste de fond.
const feedback={sound:false,haptic:true};
for(const key of Object.keys(feedback)){
 try{const value=gameStore.getItem("mir-"+key);if(value==="1"||value==="0")feedback[key]=value==="1"}catch{}
}
let fxAudio,lastFoot=-Infinity;
function wakeAudio(){
 if(!feedback.sound||document.hidden)return;
 try{
  fxAudio??=new (window.AudioContext||window.webkitAudioContext)();
  if(fxAudio.state==="suspended")fxAudio.resume().catch(()=>{})
 }catch{}
}
document.addEventListener("pointerdown",wakeAudio,{passive:true});
document.addEventListener("keydown",wakeAudio);
function cue(kind){
 const a=fxAudio;
 if(!feedback.sound||!a||a.state!=="running"||document.hidden)return;
 const t=a.currentTime;
 if(kind==="step"){if(t-lastFoot<.125)return;lastFoot=t}
 const [freq,span,volume]={step:[340,.055,.034],card:[2900,.09,.045],hit:[145,.14,.085],fusion:[950,.28,.05],reveal:[3200,.18,.04],tap:[600,.04,.03]}[kind];
 try{
  const b=a.createBuffer(1,Math.ceil(a.sampleRate*span),a.sampleRate),data=b.getChannelData(0);
  for(let i=0;i<data.length;i++)data[i]=Math.random()*2-1;
  const src=a.createBufferSource(),filter=a.createBiquadFilter(),gain=a.createGain();
  src.buffer=b;filter.type="bandpass";filter.frequency.setValueAtTime(freq,t);
  filter.frequency.exponentialRampToValueAtTime(freq*(kind==="fusion"?3:.44),t+span);
  gain.gain.setValueAtTime(0,t);gain.gain.linearRampToValueAtTime(volume,t+.004);
  gain.gain.exponentialRampToValueAtTime(.0001,t+span);
  src.connect(filter).connect(gain).connect(a.destination);src.start()
 }catch{}
}
function feedbackSettings(){
 return "<div class='pn'><h3>Sons et vibrations</h3><div class='chips'>"+[["sound","Bruitages"],["haptic","Vibrations"]].map(([key,title])=>
  "<button data-a='feedback' data-k='"+key+"' aria-pressed='"+feedback[key]+"' class='"+(feedback[key]?"on":"")+"'>"+title+" · "+(feedback[key]?"Oui":"Non")+"</button>").join("")+"</div></div>"
}
// Calques locaux dans le repère du dessin. Les quais et le fond restent fixes.
function portLife(scene,blocked){
 if(!scene)return;
 const canvas=document.createElement("canvas"),c=canvas.getContext("2d");
 if(!c)return;
 canvas.setAttribute("aria-hidden","true");canvas.className="portLife";scene.append(canvas);
 const image=new Image();image.src="art/port-ecume-capitale.webp";
 const flags=[[717,17,36],[188,28,37],[1348,28,-37],[122,60,37],[1414,59,-36],[35,342,27],[1502,342,-29],[113,1250,35],[1424,1252,-31],[199,1273,38],[1340,1274,-40],[713,1273,-32],[820,1273,-30]];
 const boats=[
 [139,531,[[55,561],[78,516],[114,438],[160,441],[183,450],[207,534],[222,522],[220,544],[196,587],[140,611],[77,616]]],
 [166,905,[[72,925],[113,850],[145,818],[161,829],[199,824],[225,826],[262,915],[243,961],[206,978],[80,991]]],
 [1392,533,[[1304,547],[1368,463],[1414,449],[1450,455],[1482,554],[1454,603],[1348,604]]]
 ];
 const trees=[[271,38,76,25],[571,38,87,27],[1029,45,79,24],[1176,39,73,23]];
 const {sin,cos,PI}=Math;
 let ox=0,oy=0,w=0,h=0,scale=0,t=0,last=0,timer=0,raf=0,dead=false;
 function near(x,y,r){return x+r>ox&&x-r<ox+w&&y+r>oy&&y-r<oy+h}
 // Tuiles à la résolution de la peinture. Le masque mesure la distance aux contours fixes.
 const tiles=new Map(),N=256,P=N+32;
 let buffer,brush,disabled=false;
 function tile(X,Y){
  const k=image.naturalWidth/1536;
  brush.clearRect(0,0,P,P);brush.drawImage(image,16-X,16-Y);
  const src=brush.getImageData(0,0,P,P).data,mask=new Uint8Array(P*P),surf=new Uint8Array(P*P);
  for(let j=0,i=0;j<P;j++)for(let l=0;l<P;l++,i++){
   const x=(X+l-16)/k,y=(Y+j-16)/k,r=src[4*i],g=src[4*i+1],b=src[4*i+2];
   if(y<410&&!(x>252&&x<563&&y<407)||y>1200&&y<1450&&x>75&&x<1460)continue;
   // L'écume presque blanche ne satisfait pas le critère turquoise.
   // Limiter le ressac aux deux îlots, au front de mer et aux bassins de chute.
   const pool=(x>270&&x<410&&y>65&&y<145)||(x>345&&x<527&&y>176&&y<278)||(x>414&&x<545&&y>298&&y<369)||(x>379&&x<470&&y>384&&y<433);
   const shore=y>1440||(y>697&&y<869&&(x<221||x>1305));
   if(pool||shore){
    if(b>157&&b>=r-4&&b>=g-14&&g>=r-9)mask[i]=1;
    const margin=pool?Math.min(y<150?y-65:y<290?y-176:y<380?y-298:y-384,y<150?145-y:y<290?278-y:y<380?369-y:433-y)
     :y>1440?Math.min(y-1440,1540-y):Math.min(y-697,869-y,x<221?221-x:x-1305);
    surf[i]=Math.round(100*Math.min(1,margin/18))+(pool?128:0)
   }
   if(g-r>38&&b-r>41&&b-g<56&&g-b<42&&g>62)mask[i]=1;
  }
  // Inclure les reflets clairs et l'écume entourés d'eau.
  for(let i=8*P;i<P*(P-8);i++){
   if(mask[i]||src[4*i+1]<147)continue;
   if((mask[i-7]===1&&mask[i+7]===1)||(mask[i-7*P]===1&&mask[i+7*P]===1))mask[i]=2
  }
  for(let i=P;i<P*P;i++)if(mask[i])mask[i]=1+Math.min(15,mask[i-1],mask[i-P]);
  const list=[];
  for(let i=P*(P-1)-1;i>=0;i--)if(mask[i]){
   const d=mask[i]=Math.min(mask[i],1+mask[i+1],1+mask[i+P]),u=i%P-16,v=(i/P|0)-16;
   if(d>2&&u>=0&&u<N&&v>=0&&v<N)list.push(i)
  }
  if(!list.length)return null;
  return {src,mask,surf,list:new Uint32Array(list),out:brush.createImageData(P,P)}
 }
 function flow(X,Y,z){
  const {src,mask,surf,list,out}=z,dst=out.data;
  const k=image.naturalWidth/1536;
  // Houle lente, indépendante des chutes et du vent.
  const tide=t*.48,rapid=t*.64;
  let row=-1,y,delta,crest,coast;
  for(let n=0;n<list.length;n++){
   const i=list[n],j=i/P|0,x=X+i-j*P-16;
   if(j!==row){
    row=j;y=Y+j-16;
    coast=Math.max(0,Math.min(1,(y/k-434)/28));
    delta=sin(y*.072-tide*2.7);crest=sin(y*.041+tide*1.6)
   }
   const edge=Math.min(1,(mask[i]-2)*.08);
   const falls=y<330*k&&x>252*k&&x<563*k;
   const sea=Math.min(1,Math.max(0,(246-x/k)/54,(x/k-1280)/54,(y/k-1450)/40));
   let a=sin(.029*x+.062*y-tide*2.32+.53*crest);
   let b=sin(.042*x-.091*y+tide*3.1+.46*delta);
   let f=sin(.018*x+.117*y-tide*3.48+.69*a);
   let ripple=delta,swell=crest;
   if(coast<1){
    const d=sin(y*.072-rapid*2.7),v=sin(y*.041+rapid*1.6);
    const fast=sin(.029*x+.062*y-rapid*2.32+.53*v);
    a=coast*a+(1-coast)*fast;
    b=coast*b+(1-coast)*sin(.042*x-.091*y+rapid*3.1+.46*d);
    f=coast*f+(1-coast)*sin(.018*x+.117*y-rapid*3.48+.69*fast);
    ripple=coast*delta+(1-coast)*d;
    swell=coast*crest+(1-coast)*v
   }
   const m=edge*(.37+.18*sea)*(1-.35*coast);
   let dx=m*(4.1*a+2.25*ripple+1.15*b),dy=m*(2.5*b+1.8*swell+1.25*f),light=m*(.11*f+.085*a+.045*ripple);
   if(falls){
    const jet=sin(y*.14-t*8+x*.05+sin(.22*x));
    dx=edge*(.85*b+.85*jet);dy=edge*5*jet;light=edge*(.14*jet+.12*sin(y*.26-t*13+.2*x))
   }
   const zone=surf[i],strength=(zone&127)*.01;
   let wash=0;
   if(strength){
    const pool=zone>127;
    let nx=0,ny=1;
    if(!pool&&y<880*k){
     const vx=x-(x<768*k?139:1397)*k,vy=(y-767*k)*2.1,dist=Math.max(1,Math.hypot(vx,vy));
     nx=vx/dist;ny=vy/dist
    }
    const phase=pool?y*.15-t*6+.53*a:x*.023-t*1.27+.23*b+.28*sin(.043*x+t*.72);
    const pulse=sin(phase),roll=sin(x*.072+y*.126-t*(pool?6.5:1.95)+a*.75);
    const advance=pool?3.6*pulse+1.1*roll:3.65*pulse+.69*roll;
    const lateral=(pool?1.45:.95)*f;
    const radius=Math.min(1,(mask[i]-2)/14),safe=radius*radius*(3-2*radius);
    const mix=strength*(pool?1:Math.min(1,Math.max(0,(y/k-697)/40)));
    dx+=mix*(safe*(nx*advance+ny*lateral)-dx);
    dy+=mix*(safe*(ny*advance-nx*lateral)-dy);
    wash=mix*(pool ? .35:.24)*(1+roll)*(.5+.5*pulse);
    light*=1-.74*mix
   }
   const l=Math.floor(dx),h=Math.floor(dy),s=4*(i+l+P*h),u=dx-l,v=dy-h;
   const aa=(1-u)*(1-v),ab=u*(1-v),ba=(1-u)*v,bb=u*v;
   for(let q=0;q<3;q++){
    const p=s+q;
    dst[4*i+q]=(aa*src[p]+ab*src[p+4]+ba*src[p+4*P]+bb*src[p+4*P+4])*(1+light)
   }
   if(wash>0){
    // Laisser le turquoise revenir entre les crêtes qui se défont.
    const p=i*4,alpha=wash*Math.max(0,(dst[p+1]-174)/81)*.73;
    dst[p]+=alpha*(12-dst[p]);dst[p+1]+=alpha*(173-dst[p+1]);dst[p+2]+=alpha*(190-dst[p+2])
   }
   dst[4*i+3]=Math.min(255,(mask[i]-2)*56)
  }
  brush.putImageData(out,0,0);
  c.drawImage(buffer,16,16,N,N,X/k,Y/k,N/k,N/k)
 }
 function water(){
  if(disabled||!image.complete||!image.naturalWidth)return;
  if(!buffer){
   buffer=document.createElement("canvas");buffer.width=buffer.height=P;
   brush=buffer.getContext("2d",{willReadFrequently:true})
  }
  const k=image.naturalWidth/1536,keep=new Set();
  for(let Y=Math.max(0,Math.floor(oy*k/N)*N);Y<Math.min(image.naturalHeight,(oy+h)*k);Y+=N)
   for(let X=Math.max(0,Math.floor(ox*k/N)*N);X<Math.min(image.naturalWidth,(ox+w)*k);X+=N){
    const key=Y*image.naturalWidth+X;keep.add(key);
    if(!tiles.has(key)){
     try{tiles.set(key,tile(X,Y))}catch(e){if(e.name!=="SecurityError")throw e;disabled=true;return}
    }
    const z=tiles.get(key);if(z)flow(X,Y,z)
   }
  for(const key of tiles.keys())if(!keep.has(key))tiles.delete(key)
 }
 function paint(){
  if(!scale||MAPOFF||blocked()){canvas.hidden=true;return}
  canvas.hidden=false;
  const sx=canvas.width/w,sy=canvas.height/h;
  c.setTransform(sx,0,0,sy,-ox*sx,-oy*sy);c.clearRect(ox,oy,w,h);
  const k=image.naturalWidth/1536,gust=.55+.23*sin(t*1.35)+.16*sin(t*2.83);
  c.globalAlpha=1;
  if(k&&image.complete){

   // La coque et son gréement forment un seul corps en roulis autour de la ligne de flottaison.
   for(const [x,y,points] of boats){
    if(!near(x,y,120))continue;
    const wave=sin(t*1.55+x),swell=sin(t*2.1+y);
    c.save();c.beginPath();for(const [a,b] of points)c.lineTo(a,b);c.closePath();c.clip();
    c.translate(x,y+47+1.6*wave+.4*swell);c.rotate(.009*swell+.003*wave);
    c.drawImage(image,(x-114)*k,(y-113)*k,228*k,226*k,-114,-160,228,226);c.restore()
   }
   for(const [x,y,l] of flags){
    if(!near(x,y,44))continue;
    const L=Math.abs(l);
    for(let j=1;j<L+3;j++){
     const a=x+(l>0?j:-j-1),u=j/L,d=(1+3*gust)*u*sin(6*u-t*4.4+x*.018);
     const strip=(lo,hi,p,q)=>c.drawImage(image,a*k,(y+lo)*k,1.3*k,(hi-lo)*k,a,y+lo+p,1.3,hi-lo+q-p);
     strip(-13,-7,0,d);strip(-7,7,d,d);strip(7,13,d,0)
    }
   }
   for(const [x,y,rx,ry] of trees){
    if(!near(x,y,rx))continue;
    c.save();c.beginPath();c.ellipse(x,y,rx,ry,0,0,2*PI);c.clip();c.translate(x,y+ry);
    c.transform(1,0,-.041*gust*sin(t*2+x),1,0,0);
    c.drawImage(image,(x-rx-4)*k,(y-ry-3)*k,(rx*2+8)*k,(ry*2+6)*k,-rx-4,-2*ry-3,rx*2+8,ry*2+6);c.restore()
   }
  }
  water();
  // Courants continus calés sur les lèvres et les pieds des chutes.
  c.save();c.lineCap="round";
  for(const [x,y,width,height,drift] of [[266,12,53,79,27],[367,167,47,32,14],[413,218,49,26,12],[436,278,57,38,12],[764,654,6,27,0],[758,693,8,24,-3],[787,693,8,24,3],[721,720,19,30,-5],[789,720,19,30,5]]){
   if(!near(x,y,width+height))continue;
   const small=width<22;
   for(let j=0;j<width*.68;j++){
    const u=(j*.618)%1,ax=x+width*u,ay=y+(small?0:4*sin(PI*u));
    const f=(t*(1.35+.19*sin(j*4))+j*.381)%1;
    const pos=s=>[ax+drift*(1-(1-s)**3)+.48*sin(t*4+j+s*3),ay+height*(.45*s+.55*s*s)];
    const [a,b]=pos(f),[d,e]=pos(Math.min(1,f+.24));
    c.globalAlpha=(small?.45:.54)*sin(PI*f)**2;
    c.strokeStyle=j%3?"#e1ffff":"#37e5ff";c.lineWidth=.6+.65*u;
    c.beginPath();c.moveTo(a,b);c.quadraticCurveTo(...pos(Math.min(1,f+.12)),d,e);c.stroke();
    if(j%2===0){
     const [px,py]=pos(1);
     c.globalAlpha=.44*sin(PI*f);c.strokeStyle="#f2ffff";c.lineWidth=.8;
     c.beginPath();c.ellipse(px,py+f*3,1+f*3,.55+f*.65,0,.2,PI-.2);c.stroke()
    }
   }
  }
  c.restore();
  for(const [x,y] of [[141,641],[1398,638]]){
   if(!near(x,y,31))continue;
   const glow=c.createRadialGradient(x,y,0,x,y,27);glow.addColorStop(0,"#fffde2");glow.addColorStop(1,"#ffbe2500");
   c.fillStyle=glow;c.globalAlpha=.16+.72*Math.max(0,cos(t*1.85+x))**6;c.fillRect(x-27,y-27,54,54)
  }
 }
 function frame(now){
  if(dead||!canvas.isConnected)return;
  if(!MAPOFF&&!blocked()){
   // Environ 30 images/s sur les écrans 60, 90 et 120 Hz, sans rattrapage après une pause.
   if(!last||now-last>=32){
    if(last)t+=Math.min(.045,(now-last)/1000);
    last=now;paint()
   }
   raf=requestAnimationFrame(frame)
  }else{
   canvas.hidden=true;last=0;
   timer=setTimeout(()=>{if(!dead)raf=requestAnimationFrame(frame)},300)
  }
 }
 raf=requestAnimationFrame(frame);
 return {
  view(x,y,side,width,height){
   if(!side||!height||!width){canvas.hidden=true;return}
   const pad=40;
   if(scale===side/1536&&Math.abs(w*scale-width-2*pad)<.01&&Math.abs(h*scale-height-2*pad)<.01&&Math.abs(ox*scale+pad-x)<pad&&Math.abs(oy*scale+pad-y)<pad)return;
   x-=pad;y-=pad;width+=2*pad;height+=2*pad;scale=side/1536;
   ox=x/scale;oy=y/scale;w=width/scale;h=height/scale;
   const ratio=Math.min(1.7,devicePixelRatio||1,Math.sqrt(1000000/(width*height)));
   const cw=Math.floor(width*ratio),ch=Math.floor(height*ratio);
   if(canvas.width!==cw||canvas.height!==ch){canvas.width=cw;canvas.height=ch}
   Object.assign(canvas.style,{width:width+"px",height:height+"px",transform:"translate("+x+"px,"+y+"px)"});paint()
  },
  stop(){dead=true;cancelAnimationFrame(raf);clearTimeout(timer);canvas.remove()}
 }
}
let cityMemory=null;
// Une ville où l'on marche librement, avec la vue qui suit dans les deux sens. Même voyageur et mêmes gestes que sur les sentiers.
function academyGuide(paper,net,goal,reach){
 const arrow=document.createElement("div");
 arrow.className="academyGuide";
 arrow.innerHTML='<svg viewBox="0 0 20 20" aria-hidden="true"><path d="M10 1 18 18 10 14 2 18Z" fill="#63efef" stroke="#103f55" stroke-width="2" stroke-linejoin="round"/><path d="M10 4 10 13 5 15Z" fill="#fff9dc"/></svg>';
 paper.append(arrow);
 let last,target;
 return (p,hero,near)=>{
  arrow.hidden=near<=reach;
  if(arrow.hidden)return;
  // Suivre les rues sans recalculer le trajet à chaque image.
  if(!last||Math.hypot(last.x-p.x,last.y-p.y)>=3){
   const route=streetWay(net,p,goal);
   target=route.find(n=>Math.hypot(n.x-p.x,n.y-p.y)>=9)||route.at(-1)||goal;
   last={x:p.x,y:p.y}
  }
  arrow.style.left=hero.style.left;arrow.style.top=hero.style.top;
  arrow.style.transform="translate(-50%,-50%) rotate("+Math.atan2(target.x-p.x,p.y-target.y)+"rad)"
 }
}
function mountCity(panel,pin){
 if(panel.coastFocus)return panel.coastFocus();
 const root=panel.parentNode,paper=panel.querySelector(".paper209"),hero=panel.querySelector(".hero209"),land=lands[panel.dataset.land];
 if(!paper||!hero)return;
 const {wide=512,tall}=land,net=streetNet(land),place=k=>{const [x,y]=k.split(",");return {x:x*wide/100,y:y*tall/100}};
 const free=panel.dataset.free==="1",goal=place(panel.dataset.goal),key=[panel.dataset.land,SV.ord.join("/"),SV.avatar,SV.ms||0].join("-");
 // D'une étape à l'autre, le voyageur reste où il était. Une nouvelle partie repart du début.
 const kept=cityMemory?.key===key&&cityMemory.step<=portStep()?cityMemory:null,from=kept||place(panel.dataset.from||land.start.join());
 let p=(({x,y})=>({x,y}))(streetSnap(net,from.x,from.y));
 let push=null,way=null,over=null,ground=net,speed=0,raf=0,last=0,face=1,dir=[0,1],settling=false,view=null,aim=null,unit=1,foot=0,noted=0;
 const clip=(v,a,b)=>Math.max(a,Math.min(b,v)),away=()=>Math.hypot(p.x-goal.x,p.y-goal.y);
 // L'étape s'ouvre une fois devant le lieu, pas depuis la rue d'à côté.
 const door=streetSnap(net,goal.x,goal.y),reach=Math.min(26,Math.hypot(door.x-goal.x,door.y-goal.y)+10);
 const guide=!free&&land===lands.portN&&portId()==="livre"?academyGuide(paper,net,goal,reach):null;
 let armed=away()>reach;
 const blocked=()=>!panel.isConnected||!panel.clientHeight||document.hidden||!!document.querySelector("dialog[open]")||$("ov")?.style.display==="flex";
 const hint=document.createElement("div");hint.className="coastGuide";hint.textContent=tr("Maintiens et glisse pour marcher");
 if(coastHint)root.append(hint);
 hero.insertAdjacentHTML("beforebegin",cityGates(land.gates.filter(k=>k.arch&&!k.open?.())));
 // Un décor n'est qu'un petit morceau du dessin, montré quand le voyageur passe derrière.
 const fronts=land.fronts.map(({base,shape})=>{
  const el=document.createElement("div"),xs=shape.map(k=>k[0]),ys=shape.map(k=>k[1]),l=Math.min(...xs),t=Math.min(...ys),w=Math.max(...xs)-l,h=Math.max(...ys)-t;
  el.className="cityFront";el.hidden=true;
  paper.append(el);return {base,el,shape,l,t,r:l+w,b:t+h}
 });
 // Tout en haut, la vue monte encore un peu : la ville se fond dans la brume, le carrefour montre les remparts.
 const sky=document.createElement("div");
 sky.className=land===lands.portN?"citySky":"cityNorth";paper.append(sky);
 // Un petit dessin agrandi suffit : le brouillard est flou. Il dépasse en haut et en bas de la carte.
 const fog=land.fog&&document.createElement("canvas"),mist=fog?.getContext("2d"),grain=.25,rim=tall/8;
 let lit=null;
 if(fog){fog.className="cityFog";fog.width=wide*grain;fog.height=(tall+rim*2)*grain;paper.append(fog)}
 if(mist){
  mist.fillStyle="#eef0ec";mist.fillRect(0,0,fog.width,fog.height);
  for(let i=0;i<90;i++){
   const x=i*61.8%fog.width,y=i*37.7%fog.height,r=12+i*7%16,puff=mist.createRadialGradient(x,y,0,x,y,r);
   puff.addColorStop(0,i%2?"#ffffff88":"#c9d3d455");puff.addColorStop(1,i%2?"#ffffff00":"#c9d3d400");
   mist.fillStyle=puff;mist.fillRect(x-r,y-r,r*2,r*2)
  }
  mist.globalCompositeOperation="destination-out"
 }
 function clear({x,y}){
  if(!mist||lit&&Math.hypot(lit.x-x,lit.y-y)<10)return;
  lit={x,y};lift(x,y-12,115);
  const {sight:[sx,sy],near:[nx,ny],reach}=land.fog,close=clip((175-Math.hypot(x-nx,y-ny))/90,0,1);
  if(close)lift(nx+(sx-nx)*close,ny+(sy-ny)*close,reach*close)
 }
 function lift(x,y,r){
  x*=grain;y=(y+rim)*grain;r*=grain;
  const hole=mist.createRadialGradient(x,y,0,x,y,r);
  hole.addColorStop(0,"#000");hole.addColorStop(.5,"#000");hole.addColorStop(.75,"#0005");hole.addColorStop(1,"#0000");
  mist.fillStyle=hole;mist.fillRect(x-r,y-r,r*2,r*2)
 }
 // Le centre se voit dès l'arrivée, et le chemin déjà fait reste dégagé.
 if(mist){
  const [x,y]=land.fog.seen;
  let a=place(land.start.join());clear(a);
  for(const b of [{x,y},...streetWay(net,{x,y},p)]){
   const n=Math.ceil(Math.hypot(b.x-a.x,b.y-a.y)/10);
   for(let i=1;i<=n;i++)clear({x:a.x+(b.x-a.x)*i/n,y:a.y+(b.y-a.y)*i/n});
   a=b
  }
 }
 // Le carrefour s'affiche sans attendre quand la porte s'ouvre.
 if((!PORT_ONLY||southUnlocked())&&land===lands.portN&&SV.st>2)new Image().src="art/carrefour-sud-v2.webp";
 const animate=coastAnimator(hero,land===lands.portN);
 const life=land===lands.portN&&portLife(panel.querySelector(".scene209"),blocked);
 let walkDistance=0;
 // Plus petit que sur les sentiers (2,25 % au lieu de 6,25 %), il fait plus de pas pour la même distance.
 const stride=6.25/2.25;
 function measure(){
  // Un côté en pixels entiers, pour que les décors et la ville tombent sur les mêmes points.
  if(wide===tall){paper.style.width=paper.style.height="";paper.style.width=paper.style.height=paper.clientWidth+"px"}
  unit=paper.clientWidth/wide;
  const dock=root.querySelector(".avvaDock");
  foot=dock?Math.max(0,panel.getBoundingClientRect().bottom-dock.getBoundingClientRect().top):0;
  view=aim=null;
  // En pixels entiers, un décor retombe exactement sur la ville : la maison ne bouge pas quand il apparaît.
  for(const {el,shape,l,t,r,b} of fronts){
   const x=Math.floor(l*unit),y=Math.floor(t*unit);
   Object.assign(el.style,{left:x+"px",top:y+"px",width:Math.ceil(r*unit)-x+"px",height:Math.ceil(b*unit)-y+"px",backgroundSize:wide*unit+"px "+tall*unit+"px",backgroundPosition:-x+"px "+-y+"px",
    clipPath:"polygon("+shape.map(k=>(k[0]*unit-x).toFixed(2)+"px "+(k[1]*unit-y).toFixed(2)+"px").join()+")"})
  }
 }
 function look(dt){
  const w=panel.clientWidth,h=panel.clientHeight,side=wide*unit,deep=tall*unit;
  // La vue ignore les petits écarts du voyageur : elle ne se balance pas à chaque courbe de la rue.
  const calm=4.5*unit,near=(v,k)=>aim&&!MAPOFF?clip(aim[k],v-calm,v+calm):v;
  aim=[near(p.x*unit,0),near(p.y*unit,1)];
  const x=side<w?(side-w)/2:clip(aim[0]-w/2,0,side-w),y=deep+foot<h?(deep+foot-h)/2:clip(aim[1]-h*.52,Math.min(0,p.y*unit-110),deep+foot-h);
  const k=!view||MAPOFF?1:1-Math.exp(-dt*10);
  view=view?[view[0]+(x-view[0])*k,view[1]+(y-view[1])*k]:[x,y];
  paper.style.transform="translate3d("+(-view[0]).toFixed(2)+"px,"+(-view[1]).toFixed(2)+"px,0)";
  life?.view?.(view[0],view[1],side,w,h);
  return Math.abs(x-view[0])+Math.abs(y-view[1])>.5
 }
 function draw(distance=0,rate=0,dx=0,dy=0,dt=0,still=false){
  hero.style.left=p.x/wide*100+"%";hero.style.top=p.y/tall*100+"%";
  hero.style.transform="translate(-50%,-100%) scaleX("+face+")";
  const slope=(dir[1]>0?-1:1)*clip(dir[0]/Math.max(.05,Math.abs(dir[1])),-4,4);
  if(distance&&sky){
   walkDistance+=distance;
   const pace=rate>cityWalk*1.35?cityRun*.32:cityWalk*.48;
   if(walkDistance>=pace){walkDistance%=pace;cue("step")}
  }else if(!distance)walkDistance=0;
  if(animate)settling=animate(distance*stride,rate*stride,dy,slope,dt,dx,still,false);
  for(const {base,el,l,t,r,b} of fronts){
   const hide=p.y>=base||p.x<l-14||p.x>r+14||p.y<t-4||p.y>b+28;
   if(el.hidden!==hide)el.hidden=hide
  }
  if(guide)guide(p,hero,away());
  clear(p);
  return look(dt)
 }
 function end(){release();push=null}
 function stop(){end();way=null;speed=0;last=0;cancelAnimationFrame(raf);raf=0;if(panel.isConnected)draw()}
 function run(){if(coastHint){coastHint=false;hint.remove()}if(!raf)raf=requestAnimationFrame(tick)}
 // Autour d'une place, un geste contre la fontaine en fait le tour, et un geste vers l'extérieur mène à la rue visée.
 function skirt([x,y],step){
  const loop=net.loops[streetSnap(net,p.x,p.y).part.a.street];
  if(!loop)return p;
  const ox=p.x-loop.x,oy=p.y-loop.y,off=x*oy-y*ox,out=x*ox+y*oy>0;
  if(out&&Math.abs(off)<4)return p;
  const side=(off<0?-1:1)*(out?-1:1);
  return streetStep(ground,p,(x*.34-y*.94*side)*step,(y*.34+x*.94*side)*step)
 }
 // Un geste à peu près dans le sens de la rue la suit, sans racler ses bords ni partir dans une rue de côté.
 function follow(x,y){
  let best=.8,way=[x,y];
  for(const {a,b,r} of net.main.parts){
   const vx=b.x-a.x,vy=b.y-a.y,l=Math.hypot(vx,vy),t=clip(((p.x-a.x)*vx+(p.y-a.y)*vy)/(l*l),0,1),cx=a.x+vx*t-p.x,cy=a.y+vy*t-p.y;
   if(Math.hypot(cx,cy)>r+.1)continue;
   const dot=(x*vx+y*vy)/l;
   if(Math.abs(dot)>best){best=Math.abs(dot);const s=Math.sign(dot)/l,off=(cx*vy-cy*vx)/(l*l)*.12,wx=vx*s+vy*off,wy=vy*s-vx*off,n=Math.hypot(wx,wy);way=[wx/n,wy/n]}
  }
  return way
 }
 // À l'entrée d'une rue, un geste dans son sens y conduit, même si le voyageur n'est pas tout à fait en face.
 // Depuis une rue, une ruelle ne s'ouvre que si le geste va vers elle : on ne s'y perd pas en longeant le bord.
 function enter([x,y]){
  const road=streetSnap(net.main,p.x,p.y),off=road.gap>.01,here=(off?streetSnap(net,p.x,p.y):road).part.a.street;
  const lane=net.lanes.find(({street,near,alley,at,to,way})=>street!==here&&x*way[0]+y*way[1]>(alley?.7:net.loops[here]?.9:.82)&&Math.hypot(p.x-at.x,p.y-at.y)<near&&x*(to.x-p.x)+y*(to.y-p.y)>0);
  // Autour d'une place, on reste sur la place tant que le geste ne vise pas une rue.
  ground=lane?.alley||off?net:!lane&&net.rings[here]||net.main;
  if(!lane)return off||net.loops[here]?[x,y]:follow(x,y);
  const dx=lane.to.x-p.x,dy=lane.to.y-p.y,d=Math.hypot(dx,dy);
  return [dx/d,dy/d]
 }
 // Le voyageur pousse une porte : ouverte, il passe. Fermée, un mot l'explique.
 function knock(){
  const gate=push&&land.gates.find(({at,out,reach=12})=>Math.hypot(p.x-at[0],p.y-at[1])<reach&&push[0]*out[0]+push[1]*out[1]>.3);
  if(!gate)return;
  if(gate.go&&gate.open()){stop();gate.go();return}
  hint.textContent=tr(gate.note||"La porte est fermée pour l’instant.");root.append(hint);
  clearTimeout(noted);noted=setTimeout(()=>hint.remove(),2400)
 }
 function tick(t){
  raf=0;
  if(blocked()){stop();return}
  const dt=last?Math.min(.045,(t-last)/1000):.016;last=t;
  // Dans les passages étroits, approche le virage avant de viser le point suivant.
  while(way?.length&&Math.hypot(way[0].x-p.x,way[0].y-p.y)<(way.length>1?(way[0].turnRadius??5):1.5))way.shift();
  if(way&&!way.length)way=null;
  const lead=way?[way[0].x-p.x,way[0].y-p.y,.82]:push&&[...enter(push),push[2]],size=lead&&Math.hypot(lead[0],lead[1]);
  if(lead)dir=[lead[0]/size,lead[1]/size];
  const force=lead?lead[2]:0,wanted=force<.35?force/.35*cityWalk:cityWalk+(force-.35)/.65*(cityRun-cityWalk);
  speed+=(wanted-speed)*(1-Math.exp(-dt*(lead?13:24)));
  if(!lead&&speed<1)speed=0;
  if(way)ground=net;
  const old=p,ahead=()=>({x:p.x+dir[0]*speed*dt,y:p.y+dir[1]*speed*dt});
  // Un trajet automatique qui bute à un croisement coupe tout droit jusqu'au point suivant.
  if(way&&over===way[0])p=ahead();
  else{
   p=streetStep(ground,p,dir[0]*speed*dt,dir[1]*speed*dt);
   if(lead&&p===old){if(way){over=way[0];p=ahead()}else p=skirt(dir,speed*dt)}
  }
  const dx=p.x-old.x,dy=p.y-old.y,moved=Math.hypot(dx,dy),stuck=!!lead&&speed>2&&moved<speed*dt*.1;
  if(moved){dir=[dx/moved,dy/moved];if(Math.abs(dx)>.02)face=dx>0?1:-1;cityMemory={key,step:portStep(),...p}}
  if(stuck){speed=0;knock();way=null;if(!panel.isConnected)return}
  const panning=draw(moved,moved/dt,dx,dy,dt,!lead||stuck),near=away();
  if(near>reach+8)armed=true;
  if(!free&&armed&&near<reach){
   armed=false;stop();
   if(!root.querySelector('[data-a="resume"]'))pin.click();
   return
  }
  if(settling||panning||speed||way||(push&&!stuck))raf=requestAnimationFrame(tick);else last=0
 }
 panel.coastFocus=()=>{measure();stop()};
 panel.coastWalk=()=>{if(free||blocked())return;stop();if(away()<reach)return pin.click();armed=true;way=streetWay(net,p,goal);run()};
 const release=coastControls(panel,pin,{blocked,stop,end,focus:panel.coastFocus,gone(){life?.stop?.();cancelAnimationFrame(raf);clearTimeout(noted)},
  steer(v){push=v;if(v){way=null;run()}},
  visit(){return away()>=reach},
  tap(e){
   const b=paper.getBoundingClientRect(),to={x:(e.clientX-b.left)/unit,y:(e.clientY-b.top)/unit};
   if(streetSnap(net,to.x,to.y).gap<24){way=streetWay(net,p,to);run()}
  }
 });
 measure();draw()
}
// Portes de bois dans les arches : gauche, droite, pied gauche, pied droit, naissance de l'arc, sommet.
function cityGates(gates){
 return "<svg class='cityGates' viewBox='0 0 512 512' aria-hidden='true'>"+gates.map(({arch:[l,r,bl,br,s,t]})=>{
  const m=(l+r)/2,b=(bl+br)/2,plank=x=>"M"+x+" "+(bl+(br-bl)*(x-l)/(r-l))+"V"+(s-(s-t)*Math.sqrt(Math.max(0,1-((x-m)/(r-m))**2))),w=(r-l)/6;
  return "<path d='M"+l+" "+bl+"V"+s+"Q"+l+" "+t+" "+m+" "+t+"Q"+r+" "+t+" "+r+" "+s+"V"+br+"Z' fill='#8a5427' stroke='#4b260d' stroke-width='1.1'/>"+
   "<path d='"+[l+w,l+2*w,r-2*w,r-w].map(plank).join("")+"' stroke='#6b3c17' stroke-width='.5' fill='none'/><path d='"+plank(m)+"' stroke='#3f1f0a' stroke-width='.9'/>"+
   "<path d='M"+l+" "+(s+(bl-s)*.15)+"L"+r+" "+(s+(br-s)*.15)+"M"+l+" "+(s+(bl-s)*.72)+"L"+r+" "+(s+(br-s)*.72)+"' stroke='#d9a441' stroke-width='1'/>"+
   "<path d='M"+(m-1.3)+" "+(s+(b-s)*.45)+"h.01M"+(m+1.3)+" "+(s+(b-s)*.45)+"h.01' stroke='#ffd977' stroke-width='1.3' stroke-linecap='round'/>"
 }).join("")+"</svg>"
}
function focus209(smooth=false){
 const panel=$("scroll209"),pin=$("goal209");
 if(panel?.parentNode.classList.contains("firstPaths")){
  if(smooth&&!MAPOFF)panel.scrollTo({top:0,behavior:"smooth"});else panel.scrollTop=0;
  return
 }
 if(panel&&pin&&panel.hasAttribute("data-coast"))return lands[panel.dataset.land].streets?mountCity(panel,pin):mountCoast(panel,pin);
 if(!panel||!pin||panel.parentNode.classList.contains("arrival213"))return;
 const y=pin.parentNode.offsetTop+pin.offsetTop-panel.clientHeight*(pin.dataset.a==="mvil" ? (panel.parentNode.classList.contains("air") ? .39 : .43) : pin.dataset.a==="mvil2" ? .31 : .38);
 if(smooth&&!MAPOFF)panel.scrollTo({top:y,behavior:"smooth"});else panel.scrollTop=y
}
// Clairgivre B16 (724 × 2172) : village puis neuf duels, en % de la carte.
const iceStopsGPS=[[52,82],[43,68],[50,54],[87,43],[44,37],[12,34.5],[78,29],[56,25.5],[19,22.5],[50,13]];
const steamStopsGPS=[[45,84],[57,76],[56,66.5],[51,52],[79,48.3],[92,39],[66,31],[10,28.5],[32,24.2],[50,19.6]];
const lightningStopsGPS=[[45,79],[60,72.5],[65,60.5],[53,41.3],[44,38.5],[59,31.3],[26,26],[54,23.2],[71,19.5],[50,14.1]];
const sandStopsGPS=[[34.18,71.61],[52.93,63.87],[48.83,54.04],[77.93,47.33],[22.66,40.49],[24.22,34.31],[83.4,27.6],[25.2,21.42],[36.33,15.89],[49.8,11]];
const lavaStopsGPS=[[56.25,72.2],[90.43,64.97],[47.85,56.38],[29.3,46.61],[49.8,41.86],[13.28,35.48],[50.2,29.82],[79.88,26.5],[45.9,22.46],[48.24,18.62]];
const woodStopsGPS=[[63.67,81.58],[60.55,71.09],[43.75,63.15],[50.98,53.58],[59.18,47.33],[18.55,39.97],[46.68,35.68],[82.23,31.64],[17.38,24.48],[48.63,14.45]];
const fusionRoutes={
 "feu+terre":{stops:lavaStopsGPS,start:[50,96],symbol:"🌋"},
 "air+terre":{stops:sandStopsGPS,start:[50,96],symbol:"⏳"},
 "air+feu":{stops:lightningStopsGPS,start:[50,96],symbol:"⚡"},
 "eau+terre":{stops:woodStopsGPS,start:[49.6,97],symbol:"🌿"},
 "air+eau":{stops:iceStopsGPS,start:[55,90],symbol:"❄"},
 "eau+feu":{stops:steamStopsGPS,start:[50,96],symbol:"♨"}
};
function avvaGPS(e){
 const label=PORT_ONLY?"Carte d’Avva · Port-Écume":"Ouvrir la carte d’Avva · "+(fusionActive()?(onIcePass(fusionState())?"Le Col de Clairgivre":fusionVillages[fusionPair()]+" "+fusionState().step+"/9"):EL[e][0]+" "+Math.min(19,SV.ex[e]||0)+"/19");
 return "<button type='button' class='avvaGPS' data-a='avvaOverview' aria-label='"+esc(label)+"' title='"+esc(label)+"'>"+"<svg aria-hidden=\"true\" focusable=\"false\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"><g opacity=\".36\" stroke=\"#794219\" fill=\"none\"><circle cx=\"50\" cy=\"50\" r=\"31\"/><circle cx=\"50\" cy=\"50\" r=\"34\" stroke-width=\".6\"/><path transform=\"rotate(0 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(11.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(22.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(33.75 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(45 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(56.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(67.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(78.75 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(90 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(101.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(112.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(123.75 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(135 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(146.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(157.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(168.75 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(180 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(191.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(202.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(213.75 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(225 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(236.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(247.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(258.75 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(270 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(281.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(292.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(303.75 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(315 50 50)\" d=\"M50 16V21\"/><path transform=\"rotate(326.25 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(337.5 50 50)\" d=\"M50 16V18\"/><path transform=\"rotate(348.75 50 50)\" d=\"M50 16V18\"/><g transform=\"rotate(0 50 50)\"><path d=\"M42 43L50 6V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 6V50Z\" fill=\"#ffefbe\"/></g><g transform=\"rotate(45 50 50)\"><path d=\"M42 43L50 21V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 21V50Z\" fill=\"#ffefbe\"/></g><g transform=\"rotate(90 50 50)\"><path d=\"M42 43L50 6V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 6V50Z\" fill=\"#ffefbe\"/></g><g transform=\"rotate(135 50 50)\"><path d=\"M42 43L50 21V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 21V50Z\" fill=\"#ffefbe\"/></g><g transform=\"rotate(180 50 50)\"><path d=\"M42 43L50 6V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 6V50Z\" fill=\"#ffefbe\"/></g><g transform=\"rotate(225 50 50)\"><path d=\"M42 43L50 21V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 21V50Z\" fill=\"#ffefbe\"/></g><g transform=\"rotate(270 50 50)\"><path d=\"M42 43L50 6V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 6V50Z\" fill=\"#ffefbe\"/></g><g transform=\"rotate(315 50 50)\"><path d=\"M42 43L50 21V50Z\" fill=\"#723c17\"/><path d=\"M58 43L50 21V50Z\" fill=\"#ffefbe\"/></g></g><path d=\"M20 71Q26 59 39 64T54 53\" fill=\"none\" stroke=\"#2d6159\" stroke-width=\"4\" stroke-linecap=\"round\" stroke-dasharray=\"3 7\"/><path d=\"M53 59C50 54 37 41 37 33A16 16 0 1 1 69 33C69 41 56 54 53 59Z\" fill=\"#ac361f\" stroke=\"#fff1ca\" stroke-width=\"2.2\"/><circle cx=\"53\" cy=\"33\" r=\"6\" fill=\"#ffedc8\"/></svg>"+"</button>"
}
function mapTools221(e){
 const tool=(action,label,icon,attrs="")=>"<button class='g' data-a='"+action+"' "+attrs+" aria-label='"+esc(tr(label))+"'>"+icon+"<span>"+tr(label)+"</span></button>";
 const next=PORT_ONLY?{visit:[]}:isleChoices();
 return (next.any||next.visit.length?tool("regionHub","Destinations","🧭"):"")+

        (compF(e)?tool("advdk","Mon deck","🃏","data-e='"+e+"'"):"")+
        // Avant le premier duel, la Bibliothèque et son menu n'existent pas encore : les paramètres prennent sa place.
        (cdOk()?tool("ctv","Bibliothèque","📚"):tool("tab","Paramètres","⚙️","data-t='set'"))
}
// Les quatre premiers duels précèdent le village pour tout élément découvert ensuite.
// Coordonnées en pourcentage du panneau d'approche, du bas vers le haut.
const approachRoutes={
 air:{steps:[[16,68],[79,52],[18,33],[78,18]],walk:[[83,94],[47,62],[48,46],[46,28],[19,92],[73,81],[83,62],[76,45],[55,28]]},
 // Positions sur la page 512 × 1024, du hameau abandonné aux pêcheurs.
 eau:{top:84.375,steps:[[154,842],[184,674],[267,537],[328,352]].map(([x,y])=>[x/5.12,y/10.24]),
      walk:[[232,926],[164,758],[218,597],[264,429]].map(([x,y])=>[x/5.12,y/10.24])},
 feu:{steps:[[20,75],[82,58],[16,43],[82,28]],walk:[[50,94],[45,67],[51,51],[48,36],[50,88],[55,70],[41,55],[67,40],[40,26]]},
 terre:{steps:[[20,75],[82,58],[16,43],[82,28]],walk:[[50,94],[46,67],[50,51],[49,36],[50,88],[57,74],[35,58],[66,44],[37,28]]}
};
function forkLines(e){
 return e==="air"
  ?["Le chemin de gauche continue vers les hauteurs de Brisevent. Celui de droite rejoint la terre ferme au-delà des nuages.","Quel chemin veux-tu prendre ?","Continuer vers le chapitre 3 du Vent","Redescendre sur la terre ferme"]
  :["Regarde, le chemin se sépare en deux. D’un côté, je sens une grande puissance… De l’autre, le chemin a l’air différent.","Où souhaites-tu aller ?","Vers la grande puissance","Vers la nouveauté"]
}
function narratorDock(e){
 const [words,question,left,right]=forkLines(e);
 return "<div class='avvaDock'><div class='forkTools'><button data-a='locate209' aria-label='Recentrer la carte'>⌖</button>"+avvaGPS(e)+"</div>"+
 "<details open class='forkBubble' id='forkStory'><summary><span>Choix du chemin</span></summary>"+
 "<blockquote>« "+esc(tr(words))+" »</blockquote><div class='forkAnswers' role='group' aria-label='"+esc(tr(question))+"'>"+
 "<button data-a='fk3'>"+esc(tr(left))+"</button><button data-a='fkn'>"+esc(tr(right))+"</button></div></details></div>"
}
function atlas209(e,d,dialog){
 const fork=d===9&&forkOk(e),locked=d>=9&&ch3Lk(e),done=d===19,upper=d>9||d===9&&!fork&&!locked;
 const first=fork&&firstFork(e)&&!(G&&!G.over);
 const cross={feu:braise89.cross,eau:[49,12.9],terre:rochemine.cross,air:briseVent.cross}[e];
 const later=SV.ord.indexOf(e)>0,approach=approachRoutes[e];
 const onApproach=([x,y])=>[x,(approach.top??100)+y*2/3];
 const stops={air:briseVent.later,feu:braise89.later,eau:port46.later,terre:rochemine.later};
 const firstRoad=later?approach.steps.map(onApproach).concat(stops[e]):routes209[e];
 const trail=firstRoad.concat([e==="air"?briseVent.mill:e==="eau"?[73,75]:e==="feu"?braise89.forge:rochemine.mine],routes209[e],[cross]);
 const other=brTo(e),more=done&&forkOk(e);
 const city=cityLand(e,d),stage=city?portScenes[portStep()]:null,town=city&&stage.id!=="carriere";
 const village=!city&&crW(e)&&!SV.cr,prospector=!city&&crW(e)&&!!SV.cr,road=trail,air=e==="air",goal=city?stage.at:e==="feu"&&village?braise89.forge:e==="feu"&&prospector?braise89.prospector:e==="eau"&&village?[59,85]:e==="eau"&&prospector?[58,70]:village?(air?briseVent.mill:rochemine.mine):prospector?(air?briseVent.prospector:rochemine.prospector):upper?road[d]:fork||locked?cross:road[d];
 const pos=([x,y])=>"left:"+x+"%;top:"+y+"%";
 const lesson=villageStep(e,d);
 const quest=locked?"Atteindre le niveau 5 en "+EL[other][0]:done?(more?"Choisir la suite":other?"Poursuivre en "+EL[other][0]:"Rejouer le dernier duel"):fork?"Choisir un chemin":lesson?"Visite "+villagePlace(e):city?stage.quest:village?"Visite "+QUESTS[e].place+" de "+VIL[e]:prospector?"Rejoins le prospecteur":encounter209(e,d).name;
 const badge=locked?"Chemin fermé":done?(e==="terre"?"Sommet de Rochemine":"Sanctuaire du dragon"):fork?(later?"Carrefour":"Premier carrefour"):lesson?"Chapitre 2":village||prospector||town?"Chapitre 1":"Duel "+(d+1)+(isBoss(d)?" · Boss":"");
 const attrs=locked||done&&other?"data-a='mel' data-e='"+other+"'":more?"data-a='npick'":done?"data-a='mnode' data-e='"+e+"' data-i='18'":fork?"data-a='npick'":town||village?"data-a='mvil'":prospector?"data-a='mvil2'":"data-a='mnode' data-e='"+e+"' data-i='"+d+"'";
 const paused=G&&!G.over;
 const approaching=later&&d<4;
 let pins="",earlier="";
 for(let i=0;i<d&&!city;i++){
  const label=villageStep(e,i)?("Retour à "+villagePlace(e)).replace("à le ","au "):"Rejouer le duel "+(i+1)+" · "+encounter209(e,i).name;
  const replay=e==="terre"&&(fork||locked||done)&&i===d-1?rochemine.replay:road[i];
 const pin=villageStep(e,i)&&questNext(e)?questPin(e,pos(replay)):"<button class='won209' style='"+pos(replay)+"' data-a='mnode' data-i='"+i+"' data-e='"+e+"' aria-label='"+esc(label)+"'>✓</button>";
  if(upper&&i<9)earlier+=pin;else pins+=pin
 }
 // Le phare du port attend sa quête : un simple repère, sans action.
 if(e==="eau"&&!approaching&&!city){
  const sign="<span class='soon209' style='"+pos([16.5,88.3])+"'>Quête en attente</span>";
  pins+=sign;if(upper)earlier+=sign
 }
 // Le premier village reste ouvert après le départ.
 if(!later&&!city&&questOpen(e)){
  const pin=questPin(e,pos(air?briseVent.mill:e==="feu"?braise89.forge:e==="eau"?[59,85]:rochemine.mine));
  if(upper)earlier+=pin;else pins+=pin
 }
 const {art}=town||fork||locked||done?{}:encounter209(e,d);
 const face=locked?"🔒":done?"🐉":fork?"<svg viewBox='0 0 40 40' fill='none' stroke='currentColor' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'><path d='M20 34V22L7 9M7 18V9h9M20 22L33 9M24 9h9v9'/></svg>":lesson?"<i class='villagePin'></i>":village||prospector||town?"!":isBoss(d)?(d<9?bossPortrait209(e,d):crest209(e)):art?"<img alt='' src='art/"+art+"'>":crest209(oppEl(e,d));
 const mark=fork||locked||done?"":lesson?"!":village||prospector||town?"":isBoss(d)?"♛":"⚔";
 const waterHero=city?lands[city].start:e!=="eau"?null:village?[75,97]:prospector?[60,79]:fork||locked?[34,18.6]:d<9?(!later?port46.walk[d]:d>=4?port46.returnWalk[d-4]:null):d===9?[69,79]:d===10?[59,70]:d<19?port46.walk[d-10]:[34,18.6];
 const fireHero=e!=="feu"?null:village?braise89.entry:prospector?braise89.gate:fork||locked||done?braise89.exit:
  d<9?(later?(d<4?onApproach(approach.walk[d]):braise89.returnWalk[d-4]):braise89.walk[d]):
  d===9?braise89.entry:d===10?braise89.gate:braise89.walk[d-10];
 const airHero=!air?null:village?briseVent.entry:prospector?briseVent.gate:fork||locked||done?briseVent.exit:
  d<9?(later?(d<4?onApproach(approach.walk[d]):briseVent.returnWalk[d-4]):briseVent.walk[d]):
  d===9?briseVent.entry:d===10?briseVent.gate:briseVent.walk[d-10];
 const earthHero=e!=="terre"?null:village?rochemine.entry:prospector?rochemine.gate:fork||locked||done?rochemine.exit:
  d<9?(later?(d<4?onApproach(approach.walk[d]):rochemine.returnWalk[d-4]):rochemine.walk[d]):
  d===9?rochemine.entry:d===10?rochemine.gate:rochemine.walk[d-10];
 const hero=earthHero||airHero||fireHero||waterHero||(later&&d<9?(d<4?onApproach(approach.walk[d]):approach.walk[d]):upper&&d===9?[goal[0],goal[1]+8]:village||prospector?[50,90]:d?[(road[d-1][0]+goal[0])/2,(road[d-1][1]+goal[1])/2+1]:({feu:[49,68],eau:[61,68],air:[22,79],terre:[42,71]})[e]);
 const choices=SV.ord.map(x=>"<button aria-label='"+EL[x][0]+" niveau "+elv(x)+"' aria-pressed='"+(x===e)+"' data-a='mel' data-e='"+x+"' style='--tone:"+EL[x][2]+"'>"+crest209(x)+(x===e?"Niv. "+elv(x):"")+(questNext(x)?"<b class='due277' aria-label='On t’attend au village'>!</b>":"")+"</button>").join("");
 const arrival=!city&&d===0&&!later&&(e!=="terre"||village);
 const fog=city?0:upper&&!done&&d<17?goal[1]-6:arrival?goal[1]-6:d>=8?0:goal[1]-(village?4:5);
 const offset=city?"":first?"margin-top:0":upper?"margin-bottom:0;margin-top:calc(38dvh - var(--w)*"+(fog*.03)+")":arrival?"":"margin-top:calc(38dvh - var(--w)*"+(fog*.03)+")";
 // Ne jamais réutiliser les coordonnées de la carrière dans la capitale.
 const prev=city&&portScenes[portStep()-1];
 const before=city==="sudN"?null:city?(H.town||prev?.land==="sudN"?[50,80.8]:prev?.at):village||upper&&d===9?null:prospector?lands[e].village:d?road[d-1]:later?null:lands[e].prospector;
 const coastTitle=approaching&&e==="eau"?"<span class='coastTitle'>Littoral de Port-Écume<small>Pays de l’Eau</small></span>":"";
 const coastAttr=first?"":" data-land='"+(city||e)+"' data-coast='"+(approaching?d:"port")+"' data-later='"+(later?1:0)+"' data-goal='"+goal+"'"+(before?" data-from='"+before+"'":"");
 const villageName=approaching||city?"":"<div class='place209' style='top:"+(e==="terre"?92:96)+"%'>"+VIL[e]+"</div>";
 const where=upper?"<div class='place209' style='top:96%'>Chapitre 3</div>":villageName;
 const scene="<div class='scene209'>"+(air?airVillage211():"")+"</div>";
 const landscape=approaching?"":scene;
 const weather=city?"":"<div class='mist209' style='bottom:"+(100-fog)+"%'></div><div class='breeze209'></div>";
 const extension=later?"<div class='approachRoad' aria-hidden='true'></div>":"";
 const sign263=(x,y,label,action)=>"<"+(fork?"button data-a='"+action+"'":"span")+" class='sign263' style='left:"+x+"%;top:"+y+"%'>"+label+"</"+(fork?"button":"span")+">";
 const forkHeight=e==="terre"?10.6:air?10:6;
 const directions=SV.ord[0]!==e&&(fork||locked)?sign263(23,forkHeight,"↖ Chapitre 3","fk3")+sign263(77,forkHeight,air?"Terre ferme ↗":"Autre village ↗","fkn"):"";
 const previous=upper?"<div class='paper209 past262"+(later?" withApproach":"")+"'>"+landscape+extension+villageName+earlier+"</div>":"";
 const extra=(SV.ord.length>=2&&!fusionLearned()&&d>=9?"<button data-a='fus'>Apprendre la fusion</button>":"")+
  (d===10&&forkOk(e)?"<button data-a='npick'>Carrefour</button>":"");
 const nav="<div class='tools209'>"+mapTools221(e)+"</div>";
 setTimeout(()=>focus209(),0);
 return "<div id='adv' class='atlas209 "+e+(city?" "+city:"")+(first?" firstPaths":"")+(arrival?" arrival213":"")+"' style='"+paint209(e)+"'><div id='scroll209'"+coastAttr+"><div class='paper209"+(later&&!upper?" withApproach":"")+(upper?" above262":"")+"' style='"+offset+"'>"+
 (upper?scene:landscape+extension)+weather+(village&&!city?"<button class='enter209' data-a='mvil' aria-label='Entrer à "+VIL[e]+"'></button>":"")+where+pins+
 "<img class='hero209' src='"+walker212()+"' alt='' style='"+pos(hero)+"'>"+
 (first?"":city?"<button id='goal209' "+attrs+" hidden style='display:none'></button>":"<button id='goal209' "+attrs+" class='"+(mark==="♛"?"royal209":mark?"":"quest209")+"' aria-label='"+esc(quest)+"' style='"+pos(goal)+"'>"+face+(mark?"<span>"+mark+"</span>":"")+"</button>")+directions+
 "</div>"+previous+"</div>"+(extra?"<div class='extra262'>"+extra+"</div>":"")+"<div class='nav209'><div>"+choices+"</div>"+nav+coastTitle+"</div>"+
 (first?narratorDock(e):"<div class='avvaDock'>"+(city&&!portStep()?"":avvaGPS(e))+"<div class='scrollBar209'><button "+(paused?"data-a='resume'":attrs)+"><i>"+crest209(e)+"</i><span>"+(paused?"Combat en pause<br>Reprendre":badge+"<br>"+esc(quest))+"</span></button><button data-a='locate209' aria-label='Recentrer la carte'>⌖</button></div></div>")+
 syncLabel()+dialog+"</div>"
}
function bossPortrait209(e,i){
 const row=["feu","eau","terre","air"].indexOf(e);
 return "<i class='boss209' aria-hidden='true' style='background-position:"+bossK(i)*100/3+"% "+row*100/3+"%'></i>"
}
function dialog209(e,sl,d,tu){let h="";
 const o=CHO[chOf(sl)],bs=isBoss(sl),k=bossK(sl),X=oppEl(e,sl),st=sl<d?tr("Terminé"):tr("À faire"),t0=sl==0&&tu,ox="<br><small>"+tr("Adversaire : {0}",EL[X][1]+" "+tr(EL[X][0]))+"</small>";
 {const nL=newC(X,sl)||(sl==0?"n:pel":null),cL=nL&&cardById(nL),nm=bs?bossN(X,k).replace("👹 ",""):cL?(cL.mo?moName(nL.split(":")[1],X):cL.name):tr("Étape {0}",sl-o+1);
 const af=!bs&&ART[slug(nm)];if(H.bub)h+="<div class='abub' data-a='bubx'><div class='abc' data-a='bubin' style='--c:"+EL[X][2]+"'>"+(bs&&sl<9?bossPortrait209(X,sl):af?"<img src='art/"+af+"' alt=''>":"<div class='aem'>"+(bs?"👹":"⚔️")+"</div>")+"<b>"+tr(nm)+(sl<d?" <small>✔</small>":"")+"</b>"+(sl==0&&e==SV.ord[0]?"<p class='abt'>"+quarryText(e)+"</p>":sl>=d?"<p class='abt'>"+(bs?tr("{0} t’attend sur le chemin. Commencer le combat ?",tr(nm)):cL&&!cL.sp?tr("{0} {1} est sur le chemin. Commencer le combat ?",/^Tempête/.test(nm)?tr("Une"):tr("Un"),tr(nm)):tr("Un adversaire est sur le chemin. Commencer le combat ?"))+"</p>":"")+"<button class='big' data-a='mgo' data-i='"+sl+"'>▶ "+(sl<d?tr("Rejouer"):tr("Jouer"))+"</button>"+(sl>=d&&isOwner()?"<button class='win331' data-a='ownerWin' data-i='"+sl+"'>🏆 Gagner</button>":"")+"</div></div>"}
 return h}
// La première région de fusion ne dépend pas de l'ordre des deux éléments.
// Sauvegarde avec les decks d'aventure pour suivre les retours au premier carrefour.
function firstPair(){
 const [a,b]=SV.ord;
 return a&&b&&a!==b?key(a,b):null
}
// La région de fusion où se trouve le joueur, sinon la dernière qu'il a ouverte.
function fusionPair(){
 const at=isleAt();
 return at?.includes("+")?at:isleData().walk.findLast(k=>k.includes("+"))||firstPair()
}
// La première région garde son ancienne place dans la sauvegarde, les autres sont rangées par paire.
function regionOf(pair){
 const s=SV.adk?.region?.pair===pair?SV.adk.region:SV.adk?.regions?.[pair];
 return pair&&s?s:{pair,step:0}
}
function setRegion(pair,state){
 if(pair===firstPair())SV.adk.region=state;else SV.adk.regions={...SV.adk.regions,[pair]:state}
}
function fusionState(){return regionOf(fusionPair())}
function fusionEls(pair=fusionPair()){return SV.ord.filter(e=>pair?.split("+").includes(e))}
// Une région de fusion visitée remplace l’ancienne leçon.
function fusionLearned(){return !!SV.fu||islePairs().some(p=>regionOf(p).visited)}
function saveFusion(change){
 const pair=fusionPair();
 if(!pair)return;
 const here=fusionActive();
 setRegion(pair,{...regionOf(pair),...change,stamp:Date.now()});
 if(here)goTo(pair);else saveSV()
}
function fusionActive(){return !!isleAt()?.includes("+")}
// L'île : le premier élément au centre (C), les trois autres au bout des routes (T en haut, L à gauche, R à droite).
// Chaque village de fusion se trouve entre ses deux éléments. Les carrefours x… relient les fusions voisines.
const isleSpots={C:[300,420],T:[300,172],L:[146,560],R:[454,560],CT:[300,296],CL:[220,493],CR:[380,493],TL:[128,340],TR:[472,340],LR:[304,652],xTL:[206,384],xTR:[394,384],xLR:[301,560]};
const isleSides={T:"En haut",L:"À gauche",R:"À droite"};
const isleRoads=["CT","CL","CR","TL","TR","LR"].flatMap(f=>[...f].map(e=>[e,f])).concat(["TL","TR","LR"].flatMap(f=>["C"+f[0],"C"+f[1],f].map(m=>["x"+f,m])));
const isleCurves={"T-TL":"M300 172C210 172 146 250 128 340","L-TL":"M146 560C116 500 112 420 128 340","T-TR":"M300 172C400 172 455 250 472 340","R-TR":"M454 560C482 500 490 420 472 340","L-LR":"M146 560C180 620 240 652 304 652","R-LR":"M454 560C420 625 370 652 304 652"};
function islePairs(){return SV.ord.flatMap((a,i)=>SV.ord.slice(i+1).map(b=>key(a,b)))}
// Où est le joueur : un élément ou une paire. La première fusion suit toujours les deux premiers éléments.
function isleAt(){
 const o=SV.ord,at=SV.adk?.isle?.at;
 if(!o.length)return null;
 if(o.every(e=>SV.ex[e]>=9)){
  const first=firstPair(),begun=islePairs().find(p=>regionOf(p).visited&&regionOf(p).step<9);
  if(begun)return begun;
  // Ne pas faire reculer les anciennes parties déjà engagées dans le chapitre 3.
  if(o.length===2&&SV.ex[o[1]]===9&&regionOf(first).step<9)return first;
  if(islePairs().includes(at))return at;
  // Anciennes sauvegardes : le retour choisi après la première région était rangé avec elle.
  const {step,back}=regionOf(first),returned=o.includes(back);
  if(!at&&o.length===2&&step>=9&&!(returned&&o.includes(H.me)))return returned?back:first
 }
 return o.includes(H.me)?H.me:o.includes(at)?at:o.at(-1)
}
// Places et ordre de visite. Une ancienne sauvegarde est complétée avec l'ordre de ses éléments.
function isleData(){
 const [first,...others]=SV.ord,s=SV.adk?.isle||{},spot={};
 for(const side in isleSides){
  const e=s.spot?.[side];
  if(others.includes(e)&&!Object.values(spot).includes(e))spot[side]=e
 }
 for(const e of others)if(!Object.values(spot).includes(e))spot[Object.keys(isleSides).find(side=>!spot[side])]=e;
 const seen=islePairs().filter(p=>p===s.at||regionOf(p).visited||regionOf(p).step>0);
 const known=[...SV.ord.slice(0,2),...seen.filter(p=>p===firstPair()),...SV.ord.slice(2),...seen];
 const walk=[...new Set([...(Array.isArray(s.walk)?s.walk:[]).filter(k=>known.includes(k)),...known])];
 return {spot,walk,at:s.at,home:!!s.home}
}
function isleNode(k,spot=isleData().spot){
 return k.split("+").map(e=>e===SV.ord[0]?"C":Object.keys(spot).find(side=>spot[side]===e)).sort((a,b)=>"CTLR".indexOf(a)-"CTLR".indexOf(b)).join("")
}
function goTo(k,home=false){
 const s=isleData();
 SV.adk.isle={...s,walk:s.walk.includes(k)?s.walk:[...s.walk,k],at:k,home:s.home||home,stamp:Date.now()};
 if(SV.ord.includes(k))H.me=k;
 saveSV()
}
// Suites possibles : fusions ouvertes, éléments inconnus, retour au centre, puis visites libres une fois la boucle fermée.
function isleChoices(){
 const none={fusions:[],unknown:[],home:false,visit:[],any:false},o=SV.ord,at=isleAt();
 if(!o.length||o.some(e=>!(SV.ex[e]>=9))||at.includes("+")&&regionOf(at).step<9)return none;
 const pairs=islePairs(),done=p=>regionOf(p).step>=9,last=o.at(-1);
 // Un chapitre 3 commencé sur place se termine avant de repartir.
 if(SV.ex[last]<19&&(SV.ex[last]>10||powerChosen(last))&&!pairs.some(p=>p.split("+").includes(last)&&done(p)))return none;
 const fusions=pairs.filter(p=>!done(p)),unknown=o.length===2&&fusions.length?[]:LANDS.filter(e=>!o.includes(e));
 if(fusions.length||unknown.length)return {...none,fusions,unknown,any:true};
 const s=isleData();
 return s.home?{...none,visit:s.walk.filter(k=>k!==at)}:{...none,home:true,any:true}
}
// Chemin le plus court, en évitant autant que possible de retraverser un village déjà visité.
function isleRoute(from,to,seen){
 const cost={[from]:0},back={},todo=new Set(Object.keys(isleSpots));
 while(todo.size){
  const n=[...todo].reduce((a,b)=>(cost[b]??Infinity)<(cost[a]??Infinity)?b:a);
  todo.delete(n);
  if(n===to)break;
  for(const [a,b] of isleRoads){
   const m=a===n?b:b===n?a:null;
   if(!m||!todo.has(m))continue;
   const c=cost[n]+(m[0]==="x"?.9:1)+(m!==to&&seen.includes(m)?100:0);
   if(c<(cost[m]??Infinity)){cost[m]=c;back[m]=n}
  }
 }
 const path=[to];
 while(path[0]!==from)path.unshift(back[path[0]]);
 return path
}
function fusionType(pair=fusionPair()){return Object.keys(TYP).find(t=>TYP[t].k===pair)}
const fusionVillages={"air+eau":"Clairgivre","eau+feu":"Fontbrume","feu+terre":"Cendrefer","air+feu":"Fendreciel","eau+terre":"Chantesève","air+terre":"Souffledune"};
function fusionTitle(pair=fusionPair()){
 return ({"air+eau":"de la Glace","air+feu":"de la Foudre","eau+feu":"de la Vapeur","feu+terre":"de la Lave","air+terre":"du Sable","eau+terre":"du Bois"})[pair]
}
function fusionPath(){
 const t=fusionType();
 return ["pel","pes","mrl","ele","esp","col","col","tmp","drg"].map((id,i)=>({
  id:"n:"+id,name:i===2?"Gardien "+fusionTitle():i===5?"Sentinelle "+fusionTitle():moName(id,t),
  boss:[2,5,8].includes(i),hp:[14,15,18,16,17,21,19,20,25][i]
 }))
}
// Le deck de fusion apparaît au lancement du premier duel du troisième village.
// Avant, chaque région se joue avec son propre deck.
function hasFusionDeck(){
 const s=fusionState();
 return !!s.visited&&(!!s.started||s.step>0)
}
function usesFusionDeck(e,i=SV.ex[e]){
 return SV.ord.length===2&&hasFusionDeck()&&!!fusionState().deck&&((second207(e)&&i>=3&&i<9)||i===9)
}
function withinAdventureLimits(cards){
 return Object.entries(cards).every(([id,n])=>{
  if(!Number.isInteger(n)||n<0)return false;
  const c=cardById(id);
  return !!c&&(c.land||n<=(rarOf(c)>=4?1:MAXC))
 })
}
function fusionDeck(){
 const [a,b]=fusionEls(),s=fusionState();
 if(s.deck&&withinAdventureLimits(s.deck)&&dkN(s.deck)===40&&s.deck["l:"+a]===8&&s.deck["l:"+b]===8)return {...s.deck};
 // Garder les 24 cartes du deck d'aventure, adapter uniquement ses sources d'énergie.
 const e=SV.ex[b]>=9?b:a,base=SV.adk[e];
 const cards=advOk(base,e)?{...(base.cnt||base)}:deckAt(e,9);
 for(const id in cards)if(id.startsWith("l:"))delete cards[id];
 return {...(dkN(cards)===24?cards:Object.fromEntries(Object.entries(deckAt(e,9)).filter(([id])=>!id.startsWith("l:")))),["l:"+a]:8,["l:"+b]:8}
}
function fusionReserve(){
 const pool={},s=fusionState();
 const add=(id,q)=>{
  if(!/^(n|s|hs):/.test(id)||lkOf(id))return;
  const c=cardById(id);if(!c||c.land||c.tyc)return;
  pool[id]=Math.max(pool[id]||0,Math.min(q,rarOf(c)>=4?1:MAXC))
 };
 for(const e of fusionEls()){
  const d=SV.ex[e]||0;
  if(!d)continue;
  for(const [id,q] of Object.entries(heroDeckAt(e,d)))add(id,q);
  for(const id of SV.sn)if(id.startsWith("s:"+e+":")||id.startsWith("n:"))add(id,1)
 }
 for(const [id,q] of Object.entries(fusionDeck()))add(id,q);
 if(s.visited)add("hs:"+s.pair,1);
 return pool
}
function fusionExtras(){
 if(!hasFusionDeck())return [];
 const deck=fusionDeck(),pool=fusionReserve();
 if(dkN(deck)!==40||dkN(pool)<25)return [];
 return Object.keys(pool).filter(id=>pool[id]>(deck[id]||0))
}
function openDeckShelf(){
 if(!fpOk())return;
 H.dt="mine";H.dopen=null;H.ddel=null;H.card=null;H.reset=false;
 $("ov").className="";showHome("decks");$("hb").scrollTop=0
}
function fusionSwap(incoming){
 const extras=fusionExtras(),deck=fusionDeck(),choose=extras.includes(incoming);
 const ids=choose?Object.keys(deck).filter(id=>!id.startsWith("l:")):extras;
 $("ov").className="";
 $("ovb").innerHTML="<h2>Mon deck · "+CB[fusionPair()][0]+"</h2><p>16 énergies · 24 cartes</p><p>"+(choose?"Quelle carte remplacer par <b>"+esc(cardById(incoming).name)+"</b> ?":"Choisis une carte de ta réserve.")+"</p><div class='bt col'>"+
 ids.map(id=>"<button class='g' data-a='regionSwap' data-id='"+id+"' data-in='"+(choose?incoming:"")+"'>"+esc(cardById(id).name)+(choose?" × "+deck[id]:"")+"</button>").join("")+
 "</div><button data-a='regionClose'>Fermer</button>";
 $("ovb").scrollTop=0;$("ov").style.display="flex"
}
// C15 : progression indépendante des duels et de la visite de Clairgivre.
const icePassStops=[
 ["Hameau abandonné",[25,83],[40,94]],
 ["Ancienne scierie",[68,67],[47,73]],
 ["Relais commercial",[31,50],[55,59]],
 ["Hameau de pêcheurs",[58,30],[43,39]]
];
function onIcePass(s){
 return s.pair==="air+eau"&&!s.visited&&s.step===0&&(s.passStop??0)<icePassStops.length
}
function illustratedFusionMap(s,path,heading,words,controls,paused){
 const route=fusionRoutes[s.pair];
 const pass=onIcePass(s),i=s.passStop??0;
 if(pass)heading=icePassStops[i][0];
 const stops=pass?icePassStops.map(p=>p[1]):route.stops;
 const walk=pass?icePassStops.map(p=>p[2]):s.pair!=="air+eau"?[route.start,...route.stops]:[[55,90],[52,73],[59,60],[70,46],[67,37],[27,37],[59,31],[72,27.5],[33,25],[42,18.5]];
 const end=s.step===path.length,n=pass?i:!s.visited?0:end?9:s.step+1;
 const from=end?stops[9]:n?stops[n-1]:null;
 const pos=([x,y])=>"left:"+x+"%;top:"+y+"%";
 const action=pass?"regionPass":end?"regionNext":!s.visited?"regionIceInfo":"regionFight";
 const label=pass?(i===3?"Rejoindre Clairgivre":"Poursuivre la route"):end?"Choisir la suite":!s.visited?"Visiter le village":paused?"Reprendre le duel":words;
 const symbol=pass?i+1:end?"✓":!s.visited?"⌂":path[s.step].boss?"♛":n;
 const pins=stops.slice(0,n).map(p=>"<span aria-hidden='true' class='won209' style='"+pos(p)+"'>✓</span>").join("");
 const tools="<button data-a='ctv' aria-label='Bibliothèque'>📚</button>";
 // Arriver à une étape de fusion ouvre sa fiche. Au col, le voyageur poursuit sa route.
 const info=pass?"":"<div id='iceInfo' class='abub' style='display:none'><section role='dialog' aria-modal='true' aria-labelledby='iceTitle' class='regionMap' style='--region:#80cce8;max-height:85dvh;overflow:auto'><h2 id='iceTitle'>"+heading+"</h2><div class='regionStory'><p>"+words+"</p></div><div class='regionBtns'>"+controls+"<button data-a='regionIceClose'>Retour à la carte</button></div></section></div>";
 setTimeout(()=>focus209(),0);
 return "<div id='adv' class='atlas209 glaceMap' style='--tone:#71c5df'><div id='scroll209' data-land='"+(pass?"col":s.pair)+"' data-coast='port' data-later='0' data-goal='"+stops[n]+"'"+(from?" data-from='"+from+"'":"")+"><div class='paper209"+(pass?" icePass":"")+"'><div class='scene209'></div>"+pins+
 "<img class='hero209' src='"+walker212()+"' alt='' style='"+pos(walk[n])+"'><button id='goal209' data-a='"+(pass?action:"regionIceInfo")+"' aria-label='"+esc(heading)+"' style='"+pos(stops[n])+"'>"+symbol+"</button></div></div>"+
 "<div class='nav209'><div><strong>"+(pass?"Le Col de Clairgivre · "+(i+1)+"/4":fusionVillages[s.pair]+" · "+s.step+"/9")+"</strong></div><div class='tools209'>"+tools+"</div></div>"+
 "<div class='avvaDock'>"+avvaGPS(SV.ord.at(-1))+"<div class='scrollBar209'><button data-a='"+action+"'><i>"+route.symbol+"</i><span>"+heading+"<br>"+label+"</span></button><button data-a='locate209' aria-label='Recentrer la carte'>⌖</button></div></div>"+info+"</div>"
}
function fusionMap(){
 const s=fusionState(),pair=s.pair,t=CB[pair],path=fusionPath(),finished=s.step===path.length;
 const btn=(v,label,attr="")=>"<button data-a='region"+v+"' "+attr+">"+label+"</button>";
 const village=fusionVillages[pair];
 const heading=finished?"Où souhaites-tu aller ?":!s.visited?village:path[s.step].name;
 const words=!s.visited?(pair==="air+eau"?"Bienvenue à Clairgivre, le village de la Glace.":"Bienvenue à "+village+"."):
 finished?"Le Dragon est vaincu. Ouvre la carte d’Avva : ton île continue.":
 (path[s.step].boss?"Boss · ":"")+"Duel "+(s.step+1)+" sur 9 · "+path[s.step].hp+" PV";
 const paused=G&&!G.over&&G.map?.region===pair;
 const controls=finished?btn("Next",isleChoices().any?"Choisir la suite":"Voir la carte"):
 !s.visited?btn("Visit","Entrer dans le village"):btn("Fight",paused?"Reprendre le duel":"Commencer le duel")+(isOwner()?btn("Win","🏆 Gagner"):"");
 if(fusionRoutes[pair])return illustratedFusionMap(s,path,heading,words,controls,paused);
 const rows=[village,...path.map(p=>p.name)].map((name,i)=>{
  const cleared=i===0?s.visited:i<=s.step,here=!cleared&&i===(s.visited?s.step+1:0);
  return "<li "+(here?"aria-current='step'":"")+"><b>"+(cleared?"✓":i===0?"⌂":path[i-1].boss?"♛":i)+"</b>"+name+"</li>"
 }).join("");
 return "<section class='regionMap' style='--region:"+t[2]+"'><small>"+t[1]+" RÉGION "+fusionTitle().toUpperCase()+" · "+s.step+"/9</small><h2>"+heading+"</h2><div class='regionStory'><p>"+words+"</p></div><div class='regionBtns'>"+controls+"</div><div class='regionTools'><button data-a='ctv'>Bibliothèque</button></div><ol>"+rows+"</ol></section><div class='regionDock'>"+avvaGPS(SV.ord.at(-1))+"</div>"
}
// Premier duel de fusion : la main et les pioches du tour 1 ne donnent que l’énergie de la région
// qui vient d’être terminée (a). Au tour 2, le Prospecteur apporte l’autre énergie (b).
// tour 1 : pose obligatoire, puis jeu libre · tour 2 : Prospecteur, énergie, fusion, puis jeu libre.
function unionDeck(){
 const deck=fusionDeck();
 if(deck["n:pro"])return deck;
 const id=Object.keys(deck).filter(k=>!k.startsWith("l:")).sort((x,y)=>deck[y]-deck[x])[0];
 if(!--deck[id])delete deck[id];
 return {...deck,"n:pro":1}
}
function unionHidden(c){return c.cid==="n:pro"||!!c.land&&c.el!==G.union.a}
function unionTop(p,ok){
 const k=p.deck.map(ok).lastIndexOf(true);
 if(k>=0)p.deck.push(p.deck.splice(k,1)[0])
}
function unionHand(p){
 const swap=(k,ok)=>{
  const j=p.deck.map(ok).lastIndexOf(true);
  if(j<0)return;
  [p.hand[k],p.deck[j]]=[p.deck[j],p.hand[k]];p.hand[k].fx="drw"
 };
 p.hand.forEach((c,k)=>{if(unionHidden(c))swap(k,x=>!unionHidden(x))});
 if(!p.hand.some(c=>c.land))swap(Math.floor(Math.random()*p.hand.length),c=>!!c.land&&!unionHidden(c))
}
function unionTurn(p){
 const u=G.union;
 u.t++;G.intro=G.tut=310;G.tt={};G.tcur=null;
 if(u.t===2)unionTop(p,c=>c.cid==="n:pro")
}
function unionFree(){G.intro=G.tut=0;G.allow=G.tcur=null}
function unionSteps(g,p){
 const u=g.union;
 if(!u||g.turn||!g.busy&&g.dh?.size)return [];
 const step=(id,title,text,target,allow)=>[[id,()=>true,"hand","e",title,text,"a",target,allow]];
 if(u.t===1)return step("unionLand","⚡ Pose ton énergie","Fais glisser l’énergie éclairée sur le plateau.",hL,"land");
 if(!u.got)return step("unionPro","⛏️ Joue le Prospecteur","Il va chercher une énergie dans ton deck.",hC("n:pro"),"n:pro");
 if(!p.landDone)return step("unionLand2","⚡ Pose ta nouvelle énergie","Le Prospecteur t’a trouvé une énergie "+EL[u.b][0]+". Fais-la glisser sur le plateau.",(x,q)=>hS(q,c=>c.land&&c.el===u.b),"land");
 if(g.busy)return [];
 const t=landCard(p,p.lands.findIndex(l=>l.g));
 return [["unionDone",()=>true,"pl","e",t.ico+" Un nouveau terrain","Tu as fusionné deux énergies et créé un terrain : "+(t.name==="Forêt"?"la ":"le ")+t.name+". À chaque tour, "+(t.name==="Forêt"?"elle":"il")+" te donne 1 énergie "+SV.ord.map(e=>EL[e][1]+" "+EL[e][0]).join(" et 1 énergie ")+"."]]
}
// Les deux énergies restent séparées pendant la réplique du Prospecteur. La fusion s’anime ensuite.
let unionNext=null;
async function unionTalk(g,fresh){
 const id=fresh.g,pair=g.p[0].lands.filter(l=>l.g===id);
 pair.forEach(l=>delete l.g);
 g.busy=g.union.talk=true;r();
 await new Promise(done=>{unionNext=done});
 pair.forEach(l=>{l.g=id});
 g.busy=g.union.talk=false;
 return G===g&&!g.over
}
function unionBubble(bx){
 bx.className="story216";
 // Garder les deux énergies visibles sous la bulle.
 bx.style.cssText="display:block;top:auto;bottom:"+Math.max(8,innerHeight-$("pl").getBoundingClientRect().top+8)+"px";
 if(!$("unionTalk"))bx.innerHTML="<div id='unionTalk'></div><button data-a='unionGo'>Continuer</button>";
 speak242($("unionTalk"),"« Tu as appris à maîtriser "+SV.ord.map(e=>ELA[e]).join(" et ")+". Regarde ce qui se passe quand les énergies fusionnent ! »")
}
function fusionStart(){
 const s=fusionState();
 if(!fusionActive()||!s.visited||s.step>=9)return;
 if(!s.started)saveFusion({started:true});
 discover("hs:"+s.pair); // villages visités avant que chaque région donne son sort
 // La leçon de fusion n'accompagne que la toute première région.
 const lesson=!s.step&&SV.ord.length===2;
 const [a,b]=fusionEls(),enc=fusionPath()[s.step],deck=lesson?unionDeck():fusionDeck();
 const enemy={["l:"+a]:8,["l:"+b]:8,"n:pel":2,"n:pes":2,"n:ele":2,"n:esp":2,"n:col":1,"n:sag":2,"n:pro":2,"n:cri":2,"n:mrl":2};
 enemy[enc.id]=Math.max(1,enemy[enc.id]||0);
 init([a,b],deck,[a,b],enemy,true);
 G.map={e:b,i:s.step,region:s.pair};G.eLrn=enc.id;G.nofat=false;
 const en=G.p[1];en.hp=en.lifeStart=enc.hp;
 // Préparer le véritable adversaire et ses deux énergies sans créer de cartes.
 const pool=shuf(en.deck.concat(en.hand));
 const take=id=>pool.splice(pool.findIndex(c=>c.cid===id),1)[0];
 en.hand=[take("l:"+a),take("l:"+b),take(enc.id),take("l:"+a),take("l:"+b)];
 const top=Array.from({length:Math.max(0,cardById(enc.id).cost-4)},(_,j)=>take("l:"+(j%2?b:a)));
 while(en.hand.length<7)en.hand.push(pool.pop());
 en.hsz=en.hand.length;en.deck=pool.concat(top.reverse());
 if(enc.id==="n:tmp")G.eOnce=[enc.id];
 if(lesson){G.union={a:b,b:a,t:0};unionHand(G.p[0])}
 r()
}
function fusionPayment(p,c){
 if(!G?.map?.region||p!==G.p[1]||!c.mo)return null;
 const [a,b]=G.map.region.split("+"),n=pairForm(c.id)?2:c.cost;
 if(!avail(p,a)||!avail(p,b)||avail(p,a)+avail(p,b)<n)return null;
 let x=Math.min(avail(p,a),n-1);
 if(n>2&&2*x===n){if(avail(p,b)>x)x--;else return null}
 return {[a]:x,[b]:n-x}
}
function fusionAction(v,a){
 if(v==="regionIceInfo"||v==="regionIceClose"){
  const panel=$("iceInfo");if(!panel)return;
  const open=v==="regionIceInfo";panel.style.display=open?"flex":"none";
  (open?panel.querySelector("button"):$("goal209"))?.focus({preventScroll:true});return
 }
 const s=fusionState(),d=a.dataset||{};
 if(v==="regionClose"){$("ov").style.display="none";return}
 if(v==="regionDeck"||v==="regionSwap"){
  if(!fusionExtras().length)return;
  if(!d.in)return fusionSwap(d.id);
  const deck=fusionDeck();
  if(!fusionExtras().includes(d.in)||!deck[d.id]||d.id.startsWith("l:"))return;
  if(!--deck[d.id])delete deck[d.id];
  deck[d.in]=(deck[d.in]||0)+1;
  saveFusion({deck});homeR();return fusionSwap()
 }
 if(v==="regionNext"||v==="regionHub")return openAvvaOverview();
 if(!fusionActive())return;
 if(v==="regionPass"){
  if(onIcePass(s)){saveFusion({passStop:(s.passStop??0)+1});homeR()}
  return
 }
 if(v==="regionVisit"&&!s.visited){
  const q=CRAFTS[s.pair];
  $("ov").className="intro quest277";
  $("ovb").innerHTML=craftView(s.pair)+"<h2>"+q.who+"</h2><div class='lines277'>"+questLines([q.scene,...q.ask,q.spell])+"</div><p class='note277'><small>Nouvelle quête sur la carte d’Avva, dans l’onglet Quêtes.</small></p><p class='bt'><button class='big' data-a='regionSpell'>Apprendre le sort</button></p>";
  $("ovb").scrollTop=0;$("ov").style.display="flex";
  return
 }
 if(v==="regionSpell"&&!s.visited){
  const id="hs:"+s.pair;
  discover(id);SV.q[s.pair]=Math.max(1,SV.q[s.pair]||0);
  saveFusion({visited:true});
  $("ov").style.display="none";$("ov").className="";showHome("map");
  rwShow(cardById(id),()=>{},CRAFTS[s.pair].gift);
  return
 }
 if(v==="regionWin"&&s.visited&&s.step<9){
  if(!isOwner()||G&&!G.over&&!confirm("Remplacer le combat en pause ?"))return;
  fusionStart();return winNow()
 }
 if(v==="regionFight"&&s.visited&&s.step<9){
  if(G&&!G.over){if(G.map?.region===s.pair)return act("resume",{});
   if(!confirm("Remplacer le combat en pause ?"))return}
  return fusionStart()
 }
}
// Les sauvegardes déjà parties de la capitale peuvent la visiter sans rejouer les récompenses.
function portFree(){
 if(southUnlocked())return SV.ex.eau>1||portId()==="nordest"||(SV.ex.eau===1&&SV.st<3);
 return SV.ord[0]!=="eau"||!!SV.ex.eau
}
let port3DOff=false,port3DMemo=null
function centre3D(free,stage,paused){
 const code=free?"libre":stage.id,gate=southUnlocked(),key=JSON.stringify([SV.ord,SV.avatar,SV.ms,SV.mate&&SV.st<2])
 const back=cityMemory?.x===256&&cityMemory?.y===414||!!H.quarry
 if(back)cityMemory=null
 const state=back?{x:0,y:21,yaw:Math.PI}:port3DMemo?.key===key&&port3DMemo.index<=portStep()?port3DMemo.state:null
 const token="centre"+Math.random().toString(36).slice(2)
 setTimeout(()=>{
  const root=$(token)
  if(!root)return
  const frame=root.querySelector("iframe"),button=root.querySelector(".mission"),text=button.querySelector(".missionText")
  let api=null,here=false,atGate=false
  const fail=()=>{if(root.isConnected){port3DOff=true;homeR()}}
  let timeout=setTimeout(fail,25000)
  const obs=new MutationObserver(()=>{if(!root.isConnected){clearTimeout(timeout);obs.disconnect()}})
  obs.observe($("hb"),{childList:true})
  const label=free?"Port-Écume":tr(stage.quest)
  const show=(near,auto,exit=false)=>{
   atGate=exit&&gate&&!near&&!auto
   here=near
   text.textContent=paused?tr("Reprendre le combat"):atGate?"Franchir la porte sud":near?(free||code==="sortie"?"Franchir la porte sud":code==="retour"&&!needsMate()?"Retour à la carrière":"Interagir · "+label):auto?"Arrêter le trajet":label
  }
  frame.onload=()=>{
   try{
    frame.contentWindow.enterPort({
     code,gate,state,female:SV.avatar==="f",blocked:()=>!root.isConnected||!root.getClientRects().length||$("ov").style.display==="flex"||!!$("rw")||!!document.querySelector("dialog[open]"),
     save:p=>{if(root.isConnected)port3DMemo={key,index:portStep(),state:p}},
     change:show,ready:a=>{clearTimeout(timeout);api=a;button.disabled=false;show(false,false)}
    }).catch(fail)
   }catch(e){fail()}
  }
  button.onclick=()=>{
   if(!api||!root.isConnected)return
   if(paused)return act("resume",button)
   if(atGate&&southUnlocked())return portCross(1)
   if(!here)return api.route()
   if(free){if(gate&&southUnlocked())portCross(1);return}
   if(portId()===code&&!portFree())act("mvil",button)
  }
  root.querySelector(".centreCam").onclick=()=>api?.reset()
  frame.src="port3d/index.html?v=360"
 },0)
 return `<div id="adv" class="atlas209 eau" style="${paint209("eau")}">
 <div id="${token}" style="position:absolute;inset:0">
 <iframe title="Port-Écume en 3D" style="border:0;width:100%;height:100%;display:block"></iframe>
 <div class="nav209"><div></div><div class="tools209">${mapTools221("eau")}</div></div>
 <div class="avvaDock">${free||portStep()?avvaGPS("eau"):""}<div class="scrollBar209">
 <button class="mission" disabled><i>${crest209("eau")}</i><span class="missionText">Port-Écume…</span></button><button class="centreCam" aria-label="Recentrer la caméra">⌖</button>
 </div></div></div>${syncLabel()}</div>`
}

function capitalMap(){
 const south=southUnlocked()&&H.out&&!!SV.ex.eau&&portId()!=="sentinelles";
 const land=south?"sudN":"portN",free=south||portFree(),step=portStep(),stage=free?null:portScenes[step];
 if(!free&&stage.land==="sudN")return atlas209("eau",SV.ex.eau||0,stage.id==="carriere"&&H.bub?dialog209("eau",0,0,true):"");
 if(!south&&!port3DOff)return centre3D(free,stage,G&&!G.over);
 const goal=stage?.at||lands[land].start,from=south?goal:free||H.town||portScenes[step-1]?.land==="sudN"?[50,80.8]:portScenes[step-1]?.at||lands.portN.start;
 const paused=G&&!G.over,action=paused?"resume":free?"locate209":"mvil";
 const label=paused?"Combat en pause<br>Reprendre":free?(south?"Carrefour sud":"Port-Écume")+"<br>Exploration libre":"Chapitre 1<br>"+esc(stage.quest);
 const pin=free?"disabled":"data-a='mvil'";
 setTimeout(()=>focus209(),0);
 return `<div id="adv" class="atlas209 eau ${land}" style="${paint209("eau")}">
 <div id="scroll209" data-land="${land}" data-coast="port" data-free="${+free}" data-from="${from}" data-goal="${goal}">
 <div class="paper209"><div class="scene209"></div><img class="hero209" src="${walker212()}" alt="">
 <button id="goal209" hidden style="display:none" ${pin}></button></div></div>
 <div class="nav209"><div></div><div class="tools209">${mapTools221("eau")}</div></div>
 <div class="avvaDock">${free||step?avvaGPS("eau"):""}<div class="scrollBar209">
 <button data-a="${action}"><i>${crest209("eau")}</i><span>${label}</span></button><button data-a="locate209" aria-label="Recentrer la carte">⌖</button>
 </div></div>${syncLabel()}</div>`
}
function mapTab(){
 if(PORT_ONLY&&SV.ord.length)return capitalMap();
 if(!PORT_ONLY&&fusionActive())return fusionMap();
 if(!SV.ord.length)return "<div class='pn'><h3>Aventure</h3><button data-a='tutr'>Commencer l’aventure</button></div>";
 const e=isleAt(),d=Math.min(19,SV.ex[e]||0);
 if(d<9&&!crW(e)&&!cityLand(e,d)&&cdOk()&&!SV.ct)setTimeout(cdTip,600);
 const sl=H.mi??d;
 return atlas209(e,d,H.bub&&!crW(e)&&sl>=0&&sl<=d&&sl<19?dialog209(e,sl,d,e===SV.ord[0]||e===SV.ord[2]):"")
}
const rngM=a=>()=>{a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296};
const brTo=x=>{const k=SV.ord.indexOf(x);return k>=0?SV.ord[k+1]:undefined},ch3Lk=x=>{const y=brTo(x),d=SV.ex[x]||0;return!!y&&(SV.ex[y]||0)<9&&d>=9&&d<19},forkOk=x=>!fusionActive()&&x==SV.ord[SV.ord.length-1]&&isleChoices().any&&((SV.ex[x]||0)>=19||([9,10].includes(SV.ex[x])&&!powerChosen(x)));
function powerChosen(e){
 if(H.powerPath===e||localRead("power-"+e))return true;
 if(SV.ex[e]!==10)return false;
 try{return gameStore.getItem("elfk3"+e)==="1"}catch(_){return false}
}
function mapDeck(e){return mapDeckL(e,elv(e))}
function mapDeckL(e,L){const c=baseCounts([e]),E=[e];if(L>=5)upL(c,E,"n:tmp",2,12);
 if(L>=8){const lg=Object.keys(LK).find(i=>i.split(":")[1]==e&&LK[i]==8);if(lg)upL(c,E,lg,1,10)}if(L>=10)upL(c,E,"n:drg",1,10);return c}
const advOk=(v,e)=>{if(!v||typeof v!="object")return false;const c=v.cnt||v,els=v.els||[e];if(SV.ord.length>=2&&!withinAdventureLimits(c))return false;if(els.length>1&&!els.every(x=>elv(x)>=5))return false;let t=0;for(const id in c){const cd=cardById(id);if(!cd||lkOf(id))return false;const ce=cd.land?[cd.el]:cd.neu?[]:(cd.els||[cd.el]);if(ce.some(x=>x&&!els.includes(x)))return false;t+=c[id]}return t==40},advDeck=(e,i)=>{if(usesFusionDeck(e,i))return fusionDeck();const d=SV.ex[e]||0;if(i==null&&!d&&e==SV.ord[0])return introDk(e);if(!compF(e))return heroDeckAt(e,i==null?d:i);const v=SV.adk[e];return advOk(v,e)?{...(v.cnt||v)}:deckAt(e,99)},advEls=e=>{if(usesFusionDeck(e))return SV.ord.slice();if(!compF(e))return[e];const v=SV.adk[e];return advOk(v,e)&&v.els?v.els.slice():[e]},advIc=e=>advEls(e).map(x=>EL[x][1]).join("");
// Réserver la découverte et les énergies nécessaires lors de la première rencontre.
function prepareDiscovery(e,i){
 if((SV.ex[G.map.e]||0)!==i||i===3)return;
 const id=newC(e,i)||(i===0?"n:pel":i===18?"n:drg":i===14?Object.keys(LK).find(k=>k.split(":")[1]===e):null);
 if(!id)return;
 const en=G.p[1],card=cardById(id);
 G.discovery=id;
 if(card.sp)G.eOnce=[id];else G.eLrn=id;
 function reserve(cid){
  if(en.hand.some(c=>c.cid===cid))return;
  const j=en.deck.findIndex(c=>c.cid===cid);
  let k=en.hand.findIndex(c=>c.cid!==id&&!c.land);
  if(k<0)k=en.hand.findIndex(c=>c.cid!==id);
  if(j<0)en.hand[k]=cardById(cid);
  else [en.deck[j],en.hand[k]]=[en.hand[k],en.deck[j]]
 }
 reserve(id);
 if(card.tg==="mc")reserve("n:pel");
 // Les terrains restent dans la pioche jusqu'au tour où ils sont nécessaires.
}
function prepareDraw(p){
 const id=G.discovery;
 if(!id)return;
 const c=cardById(id);
 const need=c.cost+(c.tg==="mc"?1:0);
 if(c.tg==="mc"&&!p.board.length&&!p.hand.some(x=>x.cid==="n:pel")){
  const ix=p.deck.findIndex(x=>x.cid==="n:pel"),k=p.hand.findIndex(x=>x.cid!==id&&!x.land);
  if(ix>=0&&k>=0)[p.deck[ix],p.hand[k]]=[p.hand[k],p.deck[ix]]
 }
 if(p.lands.length>=need||p.hand.some(x=>x.land))return;
 const ix=p.deck.findIndex(x=>x.land);
 if(ix<0)return;
 if(p.hand.length>=8){
  const k=p.hand.findIndex(x=>x.cid!==id&&x.cid!=="n:pel");
  if(k<0)return;
  [p.hand[k],p.deck[ix]]=[p.deck[ix],p.hand[k]]
 }else p.deck.push(p.deck.splice(ix,1)[0])
}
function seenProspector215(e){return localRead("pro215")?.includes(e)}
function awaitsEnergy221(me){
 const e=G.map?.e;
 return !G.practice203&&G.map?.i===0&&!SV.ex[e]&&[1,207].includes(G.intro)&&
  (G.intro===1?me.lands.length===1:!me.lands.length)&&!me.hand.some(c=>c.land)&&!G.pro215&&!seenProspector215(e)
}
function prospectorStory221(e){
 const clue={
  feu:"Tu vois cette braise dans la roche ? Elle brûle depuis que j’ai creusé cette galerie. C’est l’énergie du Feu.",
  eau:"Tu entends ce ruisseau sous nos pieds ? Il traverse la roche depuis la source. Il porte l’énergie de l’Eau.",
  terre:"Pose la main sur ce rocher. Tu sens ce battement ? C’est l’énergie de la Terre qui remonte des profondeurs.",
  air:"Écoute le vent dans les failles. Même au fond de la carrière, il fait chanter la pierre. C’est l’énergie de l’Air."
 }[e];
 return G.intro===1?clue+" Donne-moi 1 mana et je te trouverai une autre énergie pour le prochain tour.":
  "Tu as remarqué ? Les élémentaires de cette région sont différents. "+clue+" Tiens, prends ça !"
}
function firstEnergy215(me,cd){
 const e=G.map?.e;
 if(cd.cid!=="l:"+e||!awaitsEnergy221(me))return;
 G.pro215=true;
 localWrite("pro215",LANDS.filter(x=>x===e||seenProspector215(x)));
 if(AC)push()
}
function arrival207(e){
 // Les découvertes sont inscrites dans la collection dès le combat.
 // Garder les cartes encore inconnues au départ, y compris après une reprise.
 G.arrivalUnknown=["l:"+e,...FMS(e)].filter(id=>!SV.sn.has(id));
 const p=G.p[0],pool=shuf(p.hand.concat(p.deck));
 const take=id=>pool.splice(pool.findIndex(c=>c.cid===id),1)[0];
 // La première pioche est le Prospecteur lui-même. Il doit pouvoir agir sans énergie.
 p.hand=(second207(e)?["n:pel","n:pes","n:cri","n:esp","n:col"]:["n:pel","n:sag","n:cri","n:cri","n:sag"]).map(take);
 const guide=take("n:pro");guide.cc={any:0};
 const next=take("l:"+e);
 p.hsz=p.hand.length;p.deck=pool.concat(next,guide);
 G.intro=207;G.tut=207;G.mt=0;G.tt={};G.mull=false;G.busy=false;
 G.restart202=e;r();delete G.restart202;return endTurn()
}
function routeLesson207(g,p){
 if(g.turn||!g.mt)return [];
 if(p.lands.length)return [["localPel",()=>true,"hand","e","","","a",hC("n:pel"),"n:pel"]];
 if(p.hand.some(c=>c.land))return [["localLand",()=>true,"hand","e","","","a",hL,"land"]];
 return [["localPro",()=>true,"hand","e","Le Prospecteur","","a",hC("n:pro"),"n:pro"]]
}
// Bouton « Gagner » de Pierre : prépare le duel sans le jouer, puis passe par la victoire habituelle.
function winNow(){
 G.mull=false;G.busy=false;G.union=null;G.intro=G.intro===1?1:0;
 r();G.p[1].hp=0;check()
}
function winMap(e,i){
 if(villageStep(e,i)){visitVillage(e);return}
 const X=oppEl(e,i),first=e===SV.ord[0],start=i===0&&!SV.ex[e];
 init(advEls(e),advDeck(e,i),[X],oppAt(X,i,e),true);G.map={e,i,x:X};
 if(start&&!first)G.arrivalUnknown=["l:"+e,...FMS(e)].filter(id=>!SV.sn.has(id));
 if(start&&first)G.intro=1;
 if(first&&i<4)tutDone();
 winNow()
}
function startMap(e,i){if(villageStep(e,i)){visitVillage(e);return}const t3=i==0&&e==SV.ord[2],X=oppEl(e,i);if(e===SV.ord[0]&&i<3&&(SV.ex[e]||0)===i){
 if(i===0){startIntro(e);return}
 init([e],deckAt(e,i),[e],oppAt(e,i),i===2&&e==="terre");G.map={e,i,x:e};G.easy=true;G.nofat=1;
 if(i===1){G.learn="n:pes";scr2(e)}else scr3(e);
 return
}const dk=advDeck(e,i),arrival=i===0&&e!==SV.ord[0]&&!SV.ex[e];init(advEls(e),dk,[X],oppAt(X,i,e),arrival);G.map={e,i,x:X};G.easy=i<3&&!second207(e);G.p[1].hp=G.p[1].lifeStart=enemyHP207(e,i);G.nofat=dkN(dk)<40;{const n=newC(X,i)||(i==0?"n:pel":null),en=G.p[1];if(n){const c0=cardById(n);if(c0&&!c0.sp&&!c0.land&&c0.cost<=2)G.learn=n;const dx=en.deck.findIndex(c=>c.cid==n),hx=en.hand.findIndex(c=>!c.land&&c.cid!=n);if(dx>=0&&hx>=0&&!en.hand.some(c=>c.cid==n)){const t=en.hand[hx];en.hand[hx]=en.deck[dx];en.deck[dx]=t}{const k=Math.min(c0?c0.cost:0,5);let nl=en.hand.filter(c=>c.land).length;for(let z=0;z<en.hand.length&&nl<k;z++){const c=en.hand[z];if(c.land||c.cid==n)continue;const d=en.deck.findIndex(q=>q.land);if(d<0)break;en.hand[z]=en.deck[d];en.deck[d]=c;nl++}}if(c0&&c0.sp)G.eOnce=[n];else G.eLrn=n}}prepareDiscovery(X,i);if(arrival)return arrival207(e);if(!second207(e)&&(SV.ex[e]||0)===i&&i===3){G.tut=9;G.tt={land:1,stats:1,attack:1,block:1,neu:1,hurt:1,cost:1,morph:1};G.lsp=newC(e,2);return scrFourth(e)}if(t3){G.tut=3;G.tt={}}r()}
function scrFourth(e){
 const [p,en]=G.p,l="l:"+e;
 // Distribuer les cartes du deck sans créer de cartes supplémentaires.
 function deal(q,opening,next){
  const pool=q.hand.concat(q.deck);
  function take(id){const ix=pool.findIndex(c=>c.cid===id);return ix<0?cardById(id):pool.splice(ix,1)[0]}
  q.hand=opening.map(take);q.hsz=q.hand.length;
  const top=next.map(take);q.deck=pool.concat(top.reverse())
 }
 deal(p,[l,l,"n:pel","n:pes","n:cri"],[l,"n:pel",l,G.lsp,l]);
 deal(en,[l,"n:pel",l,"n:ele"],[l,l,l,l,"n:pes"]);
 G.intro=4;G.mt=0;G.tcur=null;G.busy=false;G.mull=false;
 G.restart202=e;r();delete G.restart202;return endTurn()
}
function fourthLocked(){return G.intro===4&&G.lsp!=="s:terre:ebo"}
function fourthTarget(){
 return G.p[1].board.find(b=>b.src?.some(c=>c.cid==="n:ele"))
}
function fourthLesson(g,p){
 if(g.turn||!g.mt)return [];
 const n=g.mt,S=g.lsp,c=cardById(S);
 const step=(key,hi,title="",txt="")=>[[key+n,()=>true,key==="end"?"#side [data-a=end]":"hand","e",title,txt,"a",hi,key]];
 if(!p.landDone){
  if(n===3&&fourthTarget())return step("land",hL,"L’Élémentaire 3/3","Voilà un adversaire plus imposant… Tu te souviens du sort que tu viens d’apprendre ?");
  return step("land",hL)
 }
 if(n<3){
  const id=n===1?"n:pel":"n:pes";
  if(hasC(p,id,1))return step(id,hC(id))
 }
 if(n<3||!canPayC(p,c))return step("end",null);
 if(c.id==="ebo")return step(S,hC(S),"✨ Éboulement","Inflige 5 dégâts à une créature adverse ou au héros adverse. Choisis ta cible.");
 const damage=3;
 return step(S,hC(S),"✨ "+tr(c.name),"Ce sort inflige "+damage+" dégâts. Fais-le glisser sur l’Élémentaire 3/3 et confirme pour l’éliminer.")
}
function scr3(e){
 const l="l:"+e,S=newC(e,2),[me,en]=G.p,mk=ids=>ids.map(id=>cardById(id));
 me.hand=mk([l,l,"n:pel","n:pes","n:sag"]);
 me.deck=mk([l,"n:pel",l,"n:pes",l,l,l,l,"n:cri","n:cri","n:pro","n:pro","n:sag"]).reverse();
 me.hsz=5;me.disc=[];
 en.hand=mk([l,"n:pel",l,l]);en.deck=mk([...Array(2).fill(l),S,...Array(14).fill(l)]).reverse();
 en.disc=[];en.hp=en.lifeStart=3;G.eOnce=[S];G.lsp=S;G.boost=1;
 G.mt=0;G.tut=8;G.tt={};G.tcur=null;
 if(e==="terre"){
  // Rocaille ouvre sans piocher, puis pioche deux énergies et Éboulement.
  // Les 5 PV annoncés suffisent même si les quatre premières attaques passent.
  en.hp=en.lifeStart=enemyHP207(e,2);
  G.rocaille=true;G.intro=0;G.mull=false;G.busy=false;G.lhp=null;
  return endTurn()
 }
 // L’adversaire a son sort en main et le lance dès que ses énergies suffisent, avant que ses 3 PV puissent tomber.
 // Les bulles conseillent sans bloquer : le joueur agit librement.
 en.hand=mk([l,"n:pel",l,S]);en.deck=mk(Array(17).fill(l));
 G.libre=true;G.intro=0;
 // Boule de feu coûte 2. Les sorts d’Eau et d’Air coûtent 3 : l’adversaire commence pour garder un tour d’avance.
 if(cardById(S).cost<=2)return keepHand();
 G.mull=false;G.busy=false;G.lhp=null;G.foeFirst=true;return endTurn()
}
function scr2(e){const l="l:"+e,me=G.p[0],en=G.p[1],mk=L=>L.map(id=>cardById(id)).reverse(),
 rest=(c,u)=>{const o=[];for(const id in c)for(let k=0;k<c[id];k++)o.push(id);u.forEach(x=>{const j=o.indexOf(x);if(j>=0)o.splice(j,1)});return o},
 H=[l,l,"n:pel","n:cri","n:sag"],T=[l,"n:pel",l,l,"n:pro",l],EH=[l,"n:pes","n:pro"],ET=[l,"n:pel",l,l,l,l];
 me.hand=mk(H).reverse();me.deck=mk(T.concat(rest(deckAt(e,1),H.concat(T))));me.disc=[];
 en.hand=mk(EH);en.deck=mk(ET.concat(rest(oppAt(e,1),EH.concat(ET)).filter(x=>x[0]=="l")));en.disc=[];en.hp=en.lifeStart=EHP[1];
 me.hsz=5;G.intro=2;G.ecast={2:["n:pro"]};G.mt=0;G.tut=7;G.tt={};G.tcur=null;keepHand()}
const FKH={
 air:"Par là, le vent souffle si fort que j’ai du mal à avancer…",
 feu:"Par ici, je sens une chaleur intense. Même les pierres sont brûlantes…",
 eau:"De ce côté, tu entends les vagues se briser contre les rochers ?",
 terre:"Sous nos pieds, le sol tremble. Le grondement vient de cette caverne…"
};
function crossroads206(words,question,options,extra=""){
 $("ov").className="intro guide203 fork206";
 $("ovb").innerHTML="<p class='words206'>« "+words+" »</p><h2>"+question+"</h2><div class='bt col'>"+options+"</div>"+extra;
 $("ovb").scrollTop=0;$("ov").style.display="flex"
}
function fork0(){
 if(fusionActive())return openAvvaOverview();
 const e=SV.ord.at(-1);
 if(!forkOk(e))return;
 if(SV.ex[e]>=19){act("fkn",{});return}
 const bubble=$("forkStory");
 if(firstFork(e)&&bubble){
  $("ov").style.display="none";$("ov").className="";
  bubble.open=true;bubble.scrollTop=0;focus209(true);
  bubble.querySelector("summary").focus({preventScroll:true});return
 }
 const [words,question,left,right]=forkLines(e);
 crossroads206(words,question,"<button data-a='fk3'>"+left+"</button><button data-a='fkn'>"+right+"</button>")
}
function startIntro(e,practice=false){const l="l:"+e;init([e],deckAt(e,0),[e],deckAt(e,0),true);const me=G.p[0],en=G.p[1],mk=L=>L.map(id=>cardById(id)).reverse();
 me.hand=[l,"n:pro","n:cri"].map(cardById);me.deck=mk(["n:sag","n:cri",l,l,l,"n:pel","n:pel",l]);me.disc=[];me.hsz=3;
 en.hand=mk([l,"n:pel"]);en.deck=mk(Array(10).fill("n:sag"));en.disc=[];en.hsz=2;en.hp=en.lifeStart=EHP[0];
 G.map={e,i:0,x:e};G.intro=1;G.practice203=practice;G.nofat=1;G.easy=true;G.mt=0;G.tut=5;G.tt={};G.tcur=null;G.nodk=1;G.nd1=1;G.mull=false;G.opening202=true;G.busy=true;G.msg="";r();startHand()}
function enNm(){if(G.map.region)return fusionPath()[G.map.i].name;const X=G.map.x||G.map.e,n=newC(X,G.map.i)||"n:pel",id=n.split(":")[1],c=cardById(n);return["pel","pes","esp","ele","col","tmp","mrl","drg"].includes(id)?moName(id,X):c&&!c.sp?c.name:"Adversaire"}
function startHand(){const C=G.p[0].hand,d=document.createElement("div");d.id="shz";d.innerHTML="<h2>🎒 "+tr("Tes cartes de départ")+"</h2><p class='lesson283'>Tu joues en premier. J’ai préparé ta main et ta pioche pour t’apprendre les bases. Plus tard, tes cartes seront mélangées avant chaque combat.</p><div class='shc'>"+C.map(c=>cardH(mini(c),"",c.sp?"sp":"",c.land?"":guideCost283(c))).join("")+"</div><button class='big'>"+tr("Commencer")+"</button>";d.querySelector("button").onclick=e=>{e.stopPropagation();d.remove();G.opening202=false;G.busy=false;banner(tr("Ton tour"));G.msg=tr("Tu commences. Pose ton énergie.");startTurn(0,true);r()};document.body.appendChild(d)}
function fusStart(){const pr=SV.ord.slice(0,2);M.sel=pr;init(pr);G.tut=2;G.tt={};r()}
// ----- decks tab
const MAXC=2;
function dsum(cnt){const r={tot:0,l:0,c:0,s:0,n:0};for(const id in cnt){const q=cnt[id],t=id.split(":")[0];r.tot+=q;if(t=="l")r.l+=q;else if(t=="c"||t=="hc"||t=="dr"||id=="n:mrl"||id=="n:pes"||id=="n:pel"||id=="n:ele"||id=="n:col"||id=="n:esp")r.c+=q;else if(t=="n")r.n+=q;else r.s+=q}return r}
function dpool(ed,f){const els=ed.els,ids=[];
 if(f=="neu")return NEU.map(x=>"n:"+x[0]);
 if(f=="lands")return els.map(e=>"l:"+e);
 if(f=="hyb"){if(els.length<2)return[];const k=[...els].sort().join("+");return["hs:"+k]}
 const e=f.slice(2);[...SP[e]].sort((x,y)=>x[2]-y[2]).forEach(r=>ids.push("s:"+e+":"+r[0]));return ids}
function drow(id,q,ro){const c=cardById(id),r=rarOf(c),els=c.land?[c.el]:c.neu?[]:(c.els||[c.el]);
 const ico2=c.land?EL[c.el][1]:c.neu?c.ic:els.length>1?CB[key(els[0],els[1])][1]:EL[els[0]][1],col2=c.neu?"#8a93a5":els.length>1?CB[key(els[0],els[1])][2]:EL[els[0]][2];
 const info=c.land?tr("Énergie"):c.sp?tr(c.short):c.a+"/"+c.h+(c.hyb?" · "+tr(CB[key(c.els[0],c.els[1])][3]).split(" ").slice(0,4).join(" ")+"…":"");
 const tot=ro?0:dsum(H.ed.cnt).tot,lk=ro?0:lkOf(id);
 return"<div class='dr' style='--c:"+col2+"'><span class='dn' data-a='dkz' data-id='"+id+"'>"+ico2+" <b>"+tr(c.name)+"</b><small>"+(c.land||c.fus?"":inlineCost(printedCost(c))+" · ")+info+"</small></span>"+(ro?"<b class='dq1'>×"+q+"</b>":lk&&!q?"<span class='dq lk'>🔒 "+tr("Niv. {0}",lk)+"</span>":"<span class='dq'><button class='g' data-a='dkm' data-id='"+id+"'"+(q?"":" disabled")+">−</button><b>"+q+"</b><button class='g' data-a='dkp' data-id='"+id+"'"+(tot>=40||lk||(!c.land&&q>=(rarOf(c)>=4?1:MAXC))?" disabled":"")+">+</button></span>")+"</div>"}
function dkList(cnt){const ids=Object.keys(cnt).sort((a,b)=>{const A=cardById(a),B=cardById(b),o=x=>x.mo=="c"?1:x.land?0:x.neu?3:x.sp?2:1;return o(A)-o(B)||(A.cost||0)-(B.cost||0)});return"<div class='gc dkg'>"+ids.map(i=>{const c=cardById(i);if(!c)return"";return cardH({...mini(c),tyc:c.tyc,els:c.els||(c.el?[c.el]:[]),ico:c.ico,dbl:c.dbl,fus:c.fus},"cc"+i,(c.sp?"sp":"")+(H.ctip&&i=="n:cri"?" hlg":""),printedCost(c)).replace(/<\/div>$/,"<b class='dqn'>×"+cnt[i]+"</b></div>")}).join("")+"</div>"}
function decksTab(){const ct=H.ctip&&H.dt=="adv"?"<div class='pn wtip'><b>🔮 "+tr("Le Cristal d’appel rejoint ton deck !")+"</b><br><small>"+tr("Voici ton deck : tes énergies, le Prospecteur, le Parchemin… et maintenant le Cristal d’appel, entouré en vert. Tu pourras revoir ton deck à tout moment avec le bouton « Mon deck » sur la carte.")+"</small><p class='bt'><button class='big' data-a='ctgo'>"+tr("Continuer l’aventure")+"</button></p></div>":"";if(ct)return ct+decksTab0();const wt=H.wtip&&H.ed&&H.ed.adv?"<div class='pn wtip'><b>🧱 "+tr("Nouvelle carte : le Mur !")+"</b><br><small>"+tr("Il bloque très bien (1/5), mais ne peut jamais attaquer. Pour l’ajouter à ton deck, retire 2 cartes (par exemple tes 2 Petits élémentaires avec −) puis ajoute 2 Murs avec +. Tu peux aussi garder ton deck tel quel.")+"</small>"+(H.wmsg?"<br><small class='bad'>"+tr("Ton deck doit contenir exactement 40 cartes.")+"</small>":"")+"<p class='bt'><button class='big' data-a='wcont'>"+tr("Continuer l’aventure")+"</button></p></div>":"";return wt+decksTab0()}
function decksTab0(){
 const fo=fpOk(),sub=fo?[["adv","Aventure"],["mine","Mes decks"],["base","Modèles"]]:[["adv","Aventure"]];
 if(!fo)H.dt="adv";
 let h="<div class='shelfNav'>"+sub.map(([k,n])=>"<button data-a='dtab' data-t='"+k+"' aria-pressed='"+(H.dt===k)+"' class='"+(H.dt===k?"on":"")+"'>"+tr(n)+"</button>").join("")+"</div>";
 const SUMM=cnt=>{const sm=dsum(cnt);return"<small>"+tr("Énergies : {0} · Créatures : {1} · Sorts : {2} · Neutres : {3}",sm.l,sm.c,sm.s,sm.n)+"</small>"},TL=(k,ic,nm,sub)=>"<button class='dt g"+(H.dopen==k?" on":"")+"' data-a='dopen' data-k='"+k+"'><span>"+ic+"</span><b>"+esc(nm)+"</b><small>"+sub+"</small></button>";
 if(H.dt=="adv"&&!(H.ed&&H.ed.adv)){h+="<div class='pn'><small>"+tr("Le deck que tu joues sur la carte de chaque élément. Modifie-le avec tes cartes de base et celles que tu découvres pendant l’aventure.")+"</small></div>";

  if(!SV.ord.length)h+="<div class='pn'><small>"+tr("Commence l’aventure pour recevoir ton premier deck.")+"</small></div>";
  h+="<div class='dgk'>"+SV.ord.map(e=>TL("a"+e,advIc(e),tr(EL[e][0]),dkN(advDeck(e))+(advEls(e).length>1?" · "+tr("fusion"):advOk(SV.adk[e],e)?" · "+tr("perso"):""))).join("")+"</div>";
  const e=SV.ord.find(x=>H.dopen=="a"+x);if(e){const cu=advOk(SV.adk[e],e),cnt=advDeck(e),els=advEls(e),ot=elv(e)>=5&&(SV.ex[e]||0)>=19?SV.ord.filter(x=>x!=e&&elv(x)>=5&&!els.includes(x)):[];
   h+="<div class='pn'><b>"+advIc(e)+" "+tr("Deck d’aventure")+" · "+tr(EL[e][0])+(els.length>1?" + "+tr(EL[els[1]][0]):"")+"</b><br>"+SUMM(cnt)+(!compF(e)?"<p><small>🌱 "+tr("Ton deck grandit à chaque victoire, jusqu’à 40 cartes. Tu pourras le modifier dès que tu gagneras une carte de plus.")+"</small></p>":"<p class='bt'>"+(cu?"<button class='g' data-a='areset' data-e='"+e+"'>"+tr("Revenir au deck de base")+"</button>":"")+"<button data-a='aedit' data-e='"+e+"'>"+tr("Modifier")+"</button></p>")
   +(ot.length?"<small>⚗️ "+tr("Tu maîtrises plusieurs éléments : crée un deck fusion pour cette carte.")+"</small><p class='bt'>"+ot.map(o=>"<button class='g' data-a='afus' data-e='"+e+"' data-o='"+o+"'>⚗️ "+EL[e][1]+" + "+EL[o][1]+" "+tr(EL[o][0])+"</button>").join("")+"</p>":els.length<2&&elv(e)<5?"<small>⚗️ "+tr("Atteins le niveau 5 dans cet élément et dans un autre pour créer un deck fusion.")+"</small>":"")+dkList(cnt)+"</div>"}
  if(!fo)h+="<div class='pn'><small>🔒 "+tr("La création de decks se débloque après 9 victoires dans un même élément.")+"</small></div>"}
 else if(H.dt=="base"){const L=deckList().filter(d=>d.t=="base"&&!d.lock);h+="<div class='pn'><small>"+tr("16 énergies + 24 cartes. Touche un deck pour voir son contenu.")+"</small></div><div class='dgk'>"+L.map(d=>TL(d.k,d.ic,d.name.replace(tr("Deck")+" ",""),"40")).join("")+"</div>";
  const d=L.find(x=>H.dopen==x.k);if(d){const cnt=baseCounts(d.els);h+="<div class='pn'><b>"+d.ic+" "+esc(d.name)+"</b><br>"+SUMM(cnt)+"<p class='bt'><button data-a='dcopy' data-k='"+d.k+"'>"+tr("Copier pour modifier")+"</button></p>"+dkList(cnt)+"</div>"}}
 else if(H.dt=="mine"){const fusion=hasFusionDeck(),pair=fusion&&CB[fusionPair()];
  if(!(fusion&&H.dopen==="fusion")&&!DK.some(d=>H.dopen==="m"+d.id))return h+myShelf();
  h+="<button class='textLink' data-a='dtab' data-t='mine'>‹ Tous mes grimoires</button>";
  if(fusion&&H.dopen==="fusion"){
   const cnt=fusionDeck(),swap=fusionExtras().length>0;
   h+="<div class='pn'><b>"+pair[1]+" Deck de fusion · "+pair[0]+"</b><br>"+SUMM(cnt)+
    (swap?"<p class='bt'><button data-a='regionDeck'>Échanger une carte</button></p>":"<p><small>Aucune carte disponible dans ta réserve.</small></p>")+dkList(cnt)+"</div>"
  }
  const d=DK.find(x=>H.dopen=="m"+x.id);if(d){const ok=dsum(d.cnt).tot==40;h+="<div class='pn'><b>"+elIc(d.els)+" "+esc(d.name)+"</b><br>"+SUMM(d.cnt)+(H.ddel==d.id?"<small>"+tr("Supprimer ce deck ?")+"</small><p class='bt'><button class='g' data-a='ddno'>"+tr("Annuler")+"</button><button data-a='ddyes' data-id='"+d.id+"'>"+tr("Supprimer")+"</button></p>":"<p class='bt'><button class='g' data-a='dedit' data-id='"+d.id+"'>"+tr("Modifier")+"</button><button class='g' data-a='ddel' data-id='"+d.id+"'>🗑</button></p>")+dkList(d.cnt)+"</div>"}}
 else if(!H.ed){H.nw=H.nw||{els:[],name:""};
  h+="<div class='pn'><h3>"+tr("Créer un deck")+"</h3><small>"+tr("Choisis ton élément. Les decks à deux éléments demandent le niveau 5 dans les deux éléments.")+"</small><div class='chips'>"+LANDS.filter(e=>deckOk([e])).map(e=>"<button data-a='dnel' data-e='"+e+"' class='"+(H.nw.els.includes(e)?"on":"")+"'>"+EL[e][1]+" "+tr(EL[e][0])+"</button>").join("")+"</div><small>"+tr("Le deck démarre avec la composition du deck de base : tu pourras tout modifier.")+"</small><p class='bt'><button class='big' data-a='dnew'"+(H.nw.els.length?"":" disabled")+">"+tr("Commencer")+"</button></p></div>"}
 else{const ed=H.ed,sm=dsum(ed.cnt),f=H.df||("e:"+ed.els[0]);
  h+="<div class='pn'>"+(ed.adv?"<b>"+ed.els.map(x=>EL[x][1]).join("")+" "+tr("Deck d’aventure")+" · "+ed.els.map(x=>tr(EL[x][0])).join(" + ")+"</b><br>":"<input id='dkn' maxlength='24' value='"+esc(ed.name)+"' placeholder='"+esc(tr("Nom du deck"))+"'>")+(ed.adv?"":"<small>"+ed.els.map(e=>EL[e][1]+" "+tr(EL[e][0])).join(" + ")+"</small>")+"<div class='dtot "+(sm.tot==40?"ok":"")+"'>"+sm.tot+" / 40</div><small>"+tr("Énergies : {0} · Créatures : {1} · Sorts : {2} · Neutres : {3}",sm.l,sm.c,sm.s,sm.n)+"</small>"+(sm.l<12||sm.l>22?"<small>⚠️ "+tr("Une bonne partie des decks contient environ 14 à 20 énergies.")+"</small>":"")+"</div>";
  h+="<div class='chips'>"+ed.els.map(e=>"<button data-a='dfl' data-f='e:"+e+"' class='"+(f=="e:"+e?"on":"")+"'>"+EL[e][1]+"</button>").join("")+"<button data-a='dfl' data-f='lands' class='"+(f=="lands"?"on":"")+"'>"+nrgI()+"</button>"+(ed.els.length>1?"<button data-a='dfl' data-f='hyb' class='"+(f=="hyb"?"on":"")+"'>⚗️</button>":"")+"<button data-a='dfl' data-f='neu' class='"+(f=="neu"?"on":"")+"'>⚪</button></div>";
  h+=dpool(ed,f).filter(i=>SV.sn.has(i)||ed.cnt[i]).map(i=>drow(i,ed.cnt[i]||0,false)).join("");
  h+="<p class='bt'><button class='g' data-a='dcancel'>"+tr("Annuler")+"</button><button data-a='dsave'"+(sm.tot==40?"":" disabled")+">"+tr("Enregistrer")+"</button></p>"+(sm.tot==40?"":"<small>"+tr("Il faut exactement 40 cartes pour enregistrer.")+"</small>")}
 return h}
function cdTip(){if(SV.nt)return;if(document.getElementById("rw")){setTimeout(cdTip,800);return}if(SV.ct||H.quarry||$("ov").style.display=="flex"||H.tab!="map")return;SV.ct=1;try{gameStore.setItem("elct","1")}catch(x){}saveSV();$("ov").className="intro";$("ovb").innerHTML="<div class='ie'>🃏</div><h2>"+tr("Tes cartes")+"</h2><p>"+tr("« Bravo ! Un nouveau bouton est apparu en haut de la carte : « Bibliothèque ». Tu y retrouves toutes les cartes que tu as débloquées, avec leurs effets. »")+"</p><p class='bt'><button class='g' data-a='close'>"+tr("Plus tard")+"</button><button class='big' data-a='ctv'>🃏 "+tr("Voir mes cartes")+"</button></p>";$("ov").style.display="flex"}
let LZK=.6;const lzM=S=>{const x=(LZP[S[0]][0]+LZP[S[1]][0])/2,y=(LZP[S[0]][1]+LZP[S[1]][1])/2;return[x+(x-50)*LZK,y+(y-50)*LZK]},LZP={eau:[50,14],feu:[86,50],air:[50,86],terre:[14,50]},LZC={feu:"#ff6a3d",eau:"#3aa6ff",terre:"#b5793f",air:"#9fb8d6"},lzEl=S=>!S.length?"neu":S.length==1?S[0]:"fus",lzTy=k=>Object.keys(TYP).find(t=>TYP[t].k==k),lzKn=k=>{const t=lzTy(k);return["hs:"+k,"dl:"+k,...(t?FMS(t):[])].some(i=>SV.sn.has(i))};
let ICU=0;const icG=(p,a,b,x2,y2)=>"<linearGradient id='"+p+"' x1='0' y1='0' x2='"+(x2||0)+"' y2='"+(y2==null?1:y2)+"'><stop offset='0' stop-color='"+a+"'/><stop offset='1' stop-color='"+b+"'/></linearGradient>",icH=(cx,cy,rx,ry,r)=>"<ellipse cx='"+cx+"' cy='"+cy+"' rx='"+rx+"' ry='"+ry+"' transform='rotate("+r+" "+cx+" "+cy+")' fill='#fff' opacity='.55'/>";
const ICO={eau:p=>"<path d='M50,8 C64,30 80,46 80,64 A30,30 0 0 1 20,64 C20,46 36,30 50,8Z' fill='#1f86e0'/><path d='M50,8 C36,30 20,46 20,64 A30,30 0 0 0 50,94Z' fill='#6cc4ff'/>",air:p=>"<circle cx='32' cy='58' r='20' fill='#e4edf8'/><circle cx='54' cy='42' r='28' fill='#e4edf8'/><circle cx='74' cy='60' r='18' fill='#9fb8d6'/><rect x='12' y='62' width='80' height='18' rx='9' fill='#9fb8d6'/>",terre:p=>"<g transform='translate(50 50) scale(.95) translate(-50 -56)'><path d='M10,84 L22,50 L46,28 L74,34 L90,84Z' fill='#8a6648'/><path d='M22,50 L46,28 L74,34 L60,58 L34,62Z' fill='#c9a982'/></g>",feu:p=>"<path d='M50,6 C60,26 82,38 80,62 A30,30 0 0 1 20,62 C18,46 32,38 34,22 C42,30 44,38 48,42 C52,30 52,18 50,6Z' fill='#ef4a24'/><path d='M50,48 C58,58 66,62 64,72 A14,14 0 0 1 36,72 C35,64 44,60 50,48Z' fill='#ffc23d'/>",glace:p=>"<g stroke-width='9' stroke-linecap='round'><path d='M50,10 V90' stroke='#4fb3f0'/><path d='M15,30 L85,70 M15,70 L85,30' stroke='#a9dcff'/></g>",vapeur:p=>"<g stroke-width='9' stroke-linecap='round' fill='none'><path d='M30,86 C18,72 42,60 30,46 C20,32 38,24 32,14' stroke='#ff7a4d'/><path d='M50,86 C38,72 62,60 50,46 C40,32 58,24 52,14' stroke='#b48fd0'/><path d='M70,86 C58,72 82,60 70,46 C60,32 78,24 72,14' stroke='#3aa6ff'/></g>",bois:p=>"<path d='M47,90 V50 H53 V90Z' fill='#2f8f3a'/><path d='M50,56 C26,58 12,42 14,20 C38,18 52,34 50,56Z' fill='#2f8f3a'/><path d='M50,48 C64,48 84,38 86,18 C66,16 52,28 50,48Z' fill='#8fdc5f'/>",foudre:p=>"<path d='M60,6 L22,56 H50 Z' fill='#ffe14d'/><path d='M50,56 L36,94 L80,40 H52Z' fill='#ffb300'/><path d='M60,6 L50,56 H52 L56,40Z' fill='#ffe14d'/>",lave:p=>"<path d='M10,88 L38,34 H62 L90,88Z' fill='#6e5a50'/><path d='M38,34 H62 L50,62Z' fill='#ef4a24'/>",sable:p=>"<path d='M24,12 H76 L50,46Z' fill='#ecd3a0'/><path d='M50,54 L76,88 H24Z' fill='#c9954f'/><rect x='18' y='4' width='64' height='6' rx='3' fill='#8a6a4a'/><rect x='18' y='90' width='64' height='6' rx='3' fill='#8a6a4a'/>"};
const nrgI=()=>"<svg class='ico' viewBox='0 0 100 100'><path d='M50,4 C54,40 60,46 96,50 C60,54 54,60 50,96 C46,60 40,54 4,50 C40,46 46,40 50,4Z' fill='#ffd23d'/><path d='M50,4 C54,40 60,46 96,50 H50Z M50,96 C46,60 40,54 4,50 H50Z' fill='#ffb300'/></svg>";
const unkI=els=>{const o=[...new Set(els)].sort((x,y)=>DBO.indexOf(x)-DBO.indexOf(y)),k=[...o].sort().join("+"),S=o.length>1?DBS[k]||[DBK[o[0]],DBK[o[1]]]:[LZC[o[0]],LZC[o[0]]],id="uk"+(ICU++);return"<svg class='ico' viewBox='0 0 100 100'><defs><linearGradient id='"+id+"' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='"+S[0]+"'/><stop offset='1' stop-color='"+S[1]+"'/></linearGradient></defs>"+o.map(e=>"<path d='"+ENS[e]+"' fill='none' stroke='url(#"+id+")' stroke-width='9' stroke-linejoin='round' stroke-linecap='round'/>").join("")+"</svg>"};
const elI=e=>SV.ord.includes(e)?icoS(e):unkI([e]);
const ARTP={"mur-de-glace.webp":"center 33%","tempete-de-neige.webp":"center 46%","tempete-des-vents.webp":"center 46%","tempete-des-eaux.webp":"center 38%","tempete-tellurique.webp":"center 35%","tempete-neutre.webp":"center 28%","mur-neutre.webp":"center 25%","mur-de-pierre.webp":"center bottom","fournaise.webp?v=5424a9ab":"center 50%","boule-de-feu.webp":"12% top","tourbillon219.webp":"center top","souffle-de-la-terre.webp":"center bottom","elementaire-air-colibri.webp?v=09bc51eb":"50% 50%","elementaire-feu-salamandre.webp":"42% 82%","petit-elementaire-232.webp":"50% 34%","prospecteur-228.webp":"65% 72%"};
const icoS=k=>ICO[k]?"<svg class='ico' viewBox='0 0 100 100'>"+ICO[k]("ic"+(ICU++))+"</svg>":(EL[k]?EL[k][1]:TYP[k]?TYP[k].em:"");
let LZX=1,LZO=0;const lzArcs=()=>{const R=36,pr=[["eau","feu"],["feu","air"],["air","terre"],["terre","eau"]];return LZO==2?"<circle cx='50' cy='50' r='36' fill='none' stroke='#b9bec8' stroke-width='1.6'/>":"<defs>"+pr.map(([a,b],i)=>"<linearGradient id='lza"+i+"' gradientUnits='userSpaceOnUse' x1='"+LZP[a][0]+"' y1='"+LZP[a][1]+"' x2='"+LZP[b][0]+"' y2='"+LZP[b][1]+"'><stop offset='0' stop-color='"+LZC[a]+"'/><stop offset='1' stop-color='"+LZC[b]+"'/></linearGradient>").join("")+"</defs>"+pr.map(([a,b],i)=>"<path d='M"+LZP[a][0]+","+LZP[a][1]+" A"+R+","+R+" 0 0 1 "+LZP[b][0]+","+LZP[b][1]+"' fill='none' stroke='url(#lza"+i+")' stroke-width='1.8' stroke-linecap='round'/>").join("")};
const lzLines=()=>{if(LZO)return lzArcs()+lzL0();return lzL0()},lzL0=()=>{const pr=[["eau","feu"],["feu","air"],["air","terre"],["terre","eau"]].concat(LZX?[["eau","air"],["terre","feu"]]:[]);return"<defs>"+pr.map(([a,b],i)=>"<linearGradient id='lzg"+i+"' gradientUnits='userSpaceOnUse' x1='"+LZP[a][0]+"' y1='"+LZP[a][1]+"' x2='"+LZP[b][0]+"' y2='"+LZP[b][1]+"'><stop offset='0' stop-color='"+LZC[a]+"'/><stop offset='1' stop-color='"+LZC[b]+"'/></linearGradient>").join("")+"</defs>"+pr.map(([a,b],i)=>"<line x1='"+LZP[a][0]+"' y1='"+LZP[a][1]+"' x2='"+LZP[b][0]+"' y2='"+LZP[b][1]+"' pathLength='100' stroke-dasharray='64 100' stroke-dashoffset='-18' stroke='url(#lzg"+i+")' stroke-width='"+(i>3?1.8:2.4)+"' stroke-linecap='round'/>").join("")};
function lzSync(){if(!Array.isArray(H.sel)||lzEl(H.sel)!=H.el||(H.el=="fus"&&[...H.sel].sort().join("+")!=H.fam))H.sel=H.el=="fus"&&H.fam?H.fam.split("+"):H.el=="neu"?[]:LANDS.includes(H.el)?[H.el]:[]}
function lzTap(e){lzSync();let S=H.sel.slice();if(e=="neu")S=[];else if(S.includes(e))S=S.filter(x=>x!=e);else{S.push(e);if(S.length>2)S.shift()}H.sel=S;H.el=lzEl(S);if(S.length==2)H.fam=[...S].sort().join("+");H.card=null;homeR();if(S.length==2)lzFx()}
function lzFx(){const z=document.getElementById("lz");if(!z)return;const W=z.clientWidth,f=z.querySelector(".lzf"),k=H.fam,t=lzTy(k),col=t&&DBM[k]||"#a46ad6";const M=lzM(H.sel),rr=W*.14,sv=z.querySelector('svg');if(sv)H.sel.forEach(e=>{const p=LZP[e],L=Math.hypot(M[0]-p[0],M[1]-p[1]),ns='http://www.w3.org/2000/svg';[[LZC[e],10,.45],["#fff",4,1]].forEach(([c,w,o])=>{const l=document.createElementNS(ns,'line');l.setAttribute('x1',p[0]);l.setAttribute('y1',p[1]);l.setAttribute('x2',M[0]);l.setAttribute('y2',M[1]);l.setAttribute('stroke',c);l.setAttribute('stroke-width',w);l.setAttribute('stroke-linecap','round');l.setAttribute('opacity',o);l.setAttribute('stroke-dasharray','16 '+(L+30));sv.appendChild(l);l.animate([{strokeDashoffset:16},{strokeDashoffset:-L}],{duration:650,easing:'ease-in',fill:'forwards'}).onfinish=()=>l.remove()})});const SS=H.sel.slice();setTimeout(()=>SS.forEach((e,k)=>{const d=document.createElement("div");d.className="lzp lzo";d.style.background=LZC[e];d.style.left=M[0]+"%";d.style.top=M[1]+"%";z.appendChild(d);d.animate(Array.from({length:13},(_,j)=>{const a=k*Math.PI+j*.75,r=rr*(1-j/12);return{transform:"translate("+Math.cos(a)*r+"px,"+Math.sin(a)*r+"px)",background:j>9?col:LZC[e]}}),{duration:800,easing:"ease-in",fill:"forwards"}).onfinish=()=>d.remove()}),560);setTimeout(()=>{const r=document.createElement("div");r.className="lzr";r.style.borderColor=col;r.style.left=M[0]+"%";r.style.top=M[1]+"%";z.appendChild(r);setTimeout(()=>r.remove(),700)},1340);if(f)f.animate([{opacity:0,transform:"translate(-50%,-50%) scale(.2)"},{opacity:0,transform:"translate(-50%,-50%) scale(.2)",offset:.6},{opacity:1,transform:"translate(-50%,-50%) scale(1.4)",offset:.8},{opacity:1,transform:"translate(-50%,-50%) scale(1)"}],{duration:1250,delay:560,fill:"backwards",easing:"ease-out"})}
// Parchemin du narrateur : l'île se dessine autour du premier élément, au fil des choix.
const isleCoast="M118 170C150 95 235 105 300 88C375 68 470 95 505 165C540 230 520 290 540 355C562 430 550 520 515 585C480 655 420 665 360 700C300 735 215 730 160 690C110 655 120 610 85 560C50 505 45 430 62 365C78 300 88 240 118 170Z";
const isleName=k=>VIL[k]||fusionVillages[k];
const isleIcon=k=>(EL[k]||CB[k])[1];
function avvaOverview(pick={}){
 const art={eau:SV.ord[0]==="eau"?["port-ecume-capitale",-124,167]:["port-ecume-v47",-641],air:["brisevent-carriere",-531],terre:["rochemine-c14b",-603],feu:["braiseval-v89",-603],"air+eau":["clairgivre-b16",-655],"eau+feu":["fontbrume-f109",-500],"air+feu":["fendreciel-j",-570],"feu+terre":["cendrefer-z",-532],"air+terre":["souffledune-t",-597],"eau+terre":["chanteseve",-614]};
 const {spot,walk,home}=PORT_ONLY?{spot:{},walk:["eau"]}:isleData(),at=PORT_ONLY?"eau":isleAt(),places={},rand=rngM(SV.ms||1);
 if(PORT_ONLY){places.C="eau";art.eau=["port-ecume-capitale",-124,167]}
 else for(const k of [...SV.ord,...islePairs()])places[isleNode(k,spot)]=k;
 const free=Object.keys(isleSides).filter(side=>!spot[side]);
 const nodes=PORT_ONLY?["C"]:walk.map(k=>isleNode(k,spot)),used=[];
 const travel=(from,to,seen)=>{const path=isleRoute(from,to,seen);return path.slice(1).map((n,i)=>[path[i],n])};
 nodes.forEach((n,i)=>{if(i)used.push(...travel(nodes[i-1],n,nodes.slice(0,i)))});
 if(home)used.push(...travel(nodes.at(-1),"C",nodes));
 const same=([a,b])=>([x,y])=>a===x&&b===y||a===y&&b===x;
 const line=([a,b])=>isleCurves[a+"-"+b]||`M${isleSpots[a]}L${isleSpots[b]}`;
 const target=!PORT_ONLY&&pick.to?isleNode(pick.to,spot):null,trip=target?travel(isleNode(at,spot),target,nodes):[];
 let svg=`<defs>
 <clipPath id="isleCoast"><path d="${isleCoast}"/></clipPath><clipPath id="isleRound"><circle r="46"/></clipPath>
 <g id="avvaRange" stroke="#875326" stroke-linejoin="round" fill="none">
 <path d="M0 56L23 35 31 37 57 7 70 29 82 22 107 49 116 46 132 58M24 50L57 7 47 35 64 25 79 48M61 44L82 22 76 41 87 36 99 53"/>
 <path fill="#ad7440" stroke="none" d="M57 7L24 50 42 39 48 34ZM82 22L61 44 76 41Z"/></g>`;
 for(const [n,k] of Object.entries(places))svg+=`<radialGradient id="soil${n}"><stop offset=".35" stop-color="${(EL[k]||CB[k])[2]}" stop-opacity=".5"/><stop offset="1" stop-color="${(EL[k]||CB[k])[2]}" stop-opacity="0"/></radialGradient>`;
 svg+=`</defs><path d="${isleCoast}" fill="none" stroke="#6fa3b0" stroke-opacity=".28" stroke-width="44"/><path d="${isleCoast}" fill="none" stroke="#6fa3b0" stroke-opacity=".3" stroke-width="22"/><path d="${isleCoast}" fill="#fbe9c0" stroke="#75441e" stroke-width="4"/><g clip-path="url(#isleCoast)">`;
 for(let i=0;i<16;i++)svg+=`<use href="#avvaRange" opacity=".3" transform="translate(${rand()*470+30} ${i*42+80}) scale(${.5+rand()*.5})"/>`;
 for(const n in places)svg+=`<circle cx="${isleSpots[n][0]}" cy="${isleSpots[n][1]}" r="${n.length>1?92:118}" fill="url(#soil${n})"/>`;
 svg+='</g><g transform="translate(76 92) scale(.72)" opacity=".8" stroke="#845022" fill="none"><circle r="35"/><circle r="31"/>';
 for(let a=0;a<360;a+=45)svg+=`<g transform="rotate(${a}) scale(${a%90?.58:1})"><path d="M-6 -6L0 -43 6 -6 0 0Z" fill="#fff1cb"/><path d="M0 0V-43L-6 -6Z" fill="#875326"/></g>`;
 svg+='</g><g fill="none" stroke-linecap="round">';
 for(const road of isleRoads){
  const [a,b]=road,done=used.some(same(road)),next=trip.some(same(road)),cross=a[0]==="x";
  const ends=cross?isleRoads.filter(r=>r[0]===a).map(r=>r[1]):[a,b];
  if(!done&&!next&&!ends.every(n=>places[n]))continue;
  const ink=cross?"#3c7a45":"#a4501f",d=line(road);
  svg+=`<path d="${d}" stroke="#fff5da" stroke-width="${done||next?13:8}"/><path d="${d}" stroke="${next?"#b12f1c":ink}" stroke-width="${done||next?7:4}" ${next?'stroke-dasharray="14 12"':done?"":'stroke-dasharray="2 9"'}/>`
 }
 for(const side of free)svg+=`<path d="M${isleSpots.C}L${isleSpots[side]}" stroke="#a4501f" stroke-width="4" stroke-dasharray="2 10" opacity=".7"/>`;
 svg+='</g>';
 for(const x of ["xTL","xTR","xLR"])if(isleRoads.filter(r=>r[0]===x).every(r=>places[r[1]]))svg+=`<circle cx="${isleSpots[x][0]}" cy="${isleSpots[x][1]}" r="9" fill="#fff6dc" stroke="#3c7a45" stroke-width="4"/>`;
 for(const side of free){
  const [x,y]=isleSpots[side],on=pick.side===side;
  svg+=`<g data-side="${side}" transform="translate(${x} ${y})"><circle r="42" fill="${on?"#ffd57a":"#f3dcae"}" stroke="${on?"#45250f":"#a4501f"}" stroke-width="${on?6:3}" stroke-dasharray="7 7"/><text y="14" font-size="40" font-weight="bold">?</text></g>`
 }
 for(const [n,k] of Object.entries(places)){
  const [x,y]=isleSpots[n],seen=walk.includes(k),small=n.length>1,scale=n==="C"?1.08:small?.78:.96,[file,top,artHeight=501]=art[k]||[];
  const mark=VIL[k]&&questNext(k);
  svg+=`<g data-place="${k}" transform="translate(${x} ${y})"><g transform="scale(${scale})">`;
  svg+=file&&seen?`<g clip-path="url(#isleRound)"><image href="art/${file}.webp" x="-83" y="${Math.round(top*.62)}" width="167" height="${artHeight}"/></g><circle r="46" fill="none" stroke="${(EL[k]||CB[k])[2]}" stroke-width="6"/><circle cx="33" cy="33" r="19" fill="#fff6dc" stroke="#75441e" stroke-width="2"/><text x="33" y="41" font-size="23">${isleIcon(k)}</text>`:
   `<circle r="46" fill="#fff6dc" stroke="${(EL[k]||CB[k])[2]}" stroke-width="6" ${seen?"":'stroke-dasharray="9 7"'}/><text y="18" font-size="50" ${seen?"":'opacity=".55"'}>${isleIcon(k)}</text>`;
  if(pick.to===k)svg+='<circle r="54" fill="none" stroke="#b12f1c" stroke-width="5"/>';
  if(mark)svg+='<g transform="translate(-36 -30)"><circle r="16" fill="#ffd46a" stroke="#643614" stroke-width="3"/><text y="9" font-size="27" font-weight="bold">!</text></g>';
  svg+=`</g><text y="${46*scale+21}" font-size="${small?19:22}" font-weight="bold" stroke="#fff3d3" stroke-width="5" stroke-linejoin="round" paint-order="stroke">${isleName(k)}</text>`;
  // Au centre de l’île, le repère se penche pour ne pas couvrir le nom du village au-dessus.
  if(k===at)svg+='<g transform="'+({C:"translate(34 -4) rotate(40)",CT:"translate(34 -4) rotate(60)"}[n]||"translate(24 -8)")+'"><path d="M0 -20C-5 -30 -18 -41 -18 -53A18 18 0 1 1 18 -53C18 -41 5 -30 0 -20Z" fill="#b12f1c" stroke="#fff4d8" stroke-width="3"/><circle cy="-53" r="6" fill="#fff4d8"/></g>';
  svg+='</g>'
 }
 const crossed=[...new Set(trip.slice(0,-1).map(r=>r[1]))].filter(n=>nodes.includes(n)).map(n=>places[n]);
 return {svg,crossed,box:{x:302,y:398,w:560,h:680},current:isleSpots[PORT_ONLY?"C":isleNode(at,spot)],
  label:`Carte de l’île. Villages visités : ${walk.map(isleName).join(", ")}. Tu es à ${isleName(at)}.`}
}
// Choix de la suite, sous la carte.
function islePanel(pick,crossed){
 const {fusions,unknown,home,visit}=isleChoices(),spot=isleData().spot,free=Object.keys(isleSides).filter(side=>!spot[side]);
 const go=(k,label)=>"<button data-to='"+k+"' aria-pressed='"+(pick.to===k)+"'>"+isleIcon(k)+" "+label+"</button>";
 const names=list=>list.map(isleName).join(" et ").replace(/ et (?=.* et )/g,", ");
 if(pick.side)return "<p>"+(unknown.length>1?"Des sentiers s’ouvrent devant nous. Écoute bien…":"Il nous reste un dernier sentier à explorer…")+"</p>"+
  (free.length>1?"<div class='isleRow'>"+free.map(side=>"<button data-side='"+side+"' aria-pressed='"+(side===pick.side)+"'>"+isleSides[side]+"</button>").join("")+"</div>":"")+
  "<div class='isleTrails'>"+unknown.map((e,i)=>"<button data-a='nel' data-e='"+e+"' data-side='"+pick.side+"'><span class='trail206'>"+(i+1)+"</span>"+FKH[e]+"</button>").join("")+"</div>"+
  (fusions.length?"<button data-back>Revenir aux autres choix</button>":"");
 if(home)return "<p>Tu as visité les dix villages. Il est temps de rentrer là où tout a commencé.</p><div class='isleRow'><button data-leave>Rentrer à "+isleName(pick.to)+"</button></div>";
 if(pick.to)return "<p>"+(crossed.length?"Le chemin repasse par "+names(crossed)+", sans rien y rejouer.":"Le chemin est libre.")+"</p><div class='isleRow'><button data-back>Revenir</button><button data-leave>"+"Partir pour "+isleName(pick.to)+"</button></div>";
 if(visit.length)return "<p>La boucle est fermée. Touche un village pour y retourner.</p>";
 return "<p>Où souhaites-tu aller ?</p><div class='isleRow'>"+fusions.map(p=>go(p,isleName(p))).join("")+(unknown.length?"<button data-side='"+free[0]+"'>Vers l’inconnu</button>":"")+"</div>"
}
function isleHome(){
 const e=SV.ord[0];
 $("ov").className="intro";
 $("ovb").innerHTML=townView(e)+"<h2>Te voilà de retour à "+VIL[e]+"</h2><p>Dix villages, une seule boucle. Le chemin que tu as tracé n’appartient qu’à toi.</p><p class='bt'><button class='big' data-a='close'>Retour à la carte</button></p>";
 $("ovb").scrollTop=0;$("ov").style.display="flex"
}
// Globe d’Avva : six faces d’un cube dans art/avva-globe.webp, dessinées par la carte graphique.
// Source : conception/monde/avva, branche conception-avva. Positions sur une sphère de rayon 1.
const avvaPlaces=[["pays","Eau",.693,.706,.148],["pays","Air",.648,-.429,-.63],["pays","Feu",-.537,.679,-.5],["pays","Terre",-.544,-.536,.645],["pays","Glace",.787,.415,-.457],["pays","Vapeur",-.226,.956,.185],["pays","Foudre",.136,-.002,-.991],["pays","Bois",.023,-.16,.987],["pays","Sable",.236,-.905,.355],["pays","Lave",-.932,.324,.16],["ile","?",-.577,-.577,-.577],["carrefour","15",.824,-.338,.455],["carrefour","18",.37,.831,-.417],["carrefour","21",-.356,.437,.826],["mer","Mer froide",.897,.312,.312],["mer","Mer chaude",.337,.92,.202],["mer","Mer verte",.165,.385,.908],["mer","Grand Océan",-.791,-.433,-.433]];
function avvaGlobe(panel){
 // Vue de départ : l’Eau de face, le carrefour 21 vers le bas. [droite, haut, vers nous]
 const home=[[.0916,-.6568,.7485],[.8332,-.3611,-.4189],[.5454,.662,.5142]];
 const canvas=panel.querySelector("canvas"),gl=canvas.getContext("webgl",{antialias:false,alpha:true,premultipliedAlpha:true});
 const names=avvaPlaces.map(([kind,name])=>{const s=document.createElement("span");s.className=kind;s.textContent=name;panel.appendChild(s);return s});
 let axes=home.map(v=>[...v]),zoom=1,frame=0,ready=false,closed=false,at={};
 if(gl){
  const shader=(type,code)=>{const s=gl.createShader(type);gl.shaderSource(s,code);gl.compileShader(s);return s};
  const program=gl.createProgram();
  gl.attachShader(program,shader(gl.VERTEX_SHADER,"attribute vec2 p;void main(){gl_Position=vec4(p,0.,1.);}"));
  gl.attachShader(program,shader(gl.FRAGMENT_SHADER,`precision highp float;uniform samplerCube map;uniform vec2 size;uniform float radius;uniform mat3 axes;
void main(){vec2 q=(gl_FragCoord.xy-size*.5)/radius;float d=length(q),edge=1.5/radius;
 float glow=exp(-max(d-1.,0.)*22.)*.75;vec4 sky=vec4(vec3(.14,.42,.66)*glow,glow);
 float z=sqrt(max(0.,1.-d*d));vec3 c=textureCube(map,axes*vec3(q,z)).rgb*(.64+.4*z);
 float shine=pow(clamp(dot(vec3(q,z),vec3(-.42,.5,.76)),0.,1.),9.);c+=(1.-c)*shine*.14;
 gl_FragColor=mix(vec4(c,1.),sky,smoothstep(1.-edge,1.,d));}`));
  gl.linkProgram(program);gl.useProgram(program);
  gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0);gl.bindAttribLocation(program,0,"p");gl.linkProgram(program);gl.useProgram(program);gl.vertexAttribPointer(0,2,gl.FLOAT,false,0,0);
  for(const u of ["size","radius","axes"])at[u]=gl.getUniformLocation(program,u);
 }
 const image=new Image();
 image.onload=()=>{
  if(closed||!gl)return;
  const face=document.createElement("canvas"),side=face.width=face.height=image.width/3,pen=face.getContext("2d");
  gl.bindTexture(gl.TEXTURE_CUBE_MAP,gl.createTexture());
  for(let i=0;i<6;i++){
   pen.drawImage(image,i%3*side,(i/3|0)*side,side,side,0,0,side,side);
   gl.texImage2D(gl.TEXTURE_CUBE_MAP_POSITIVE_X+i,0,gl.RGB,gl.RGB,gl.UNSIGNED_BYTE,face)
  }
  gl.generateMipmap(gl.TEXTURE_CUBE_MAP);
  gl.texParameteri(gl.TEXTURE_CUBE_MAP,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);
  ready=true;paint()
 };
 image.src="art/avva-globe.webp";
 const radius=()=>Math.min(panel.clientWidth,panel.clientHeight)*.475*zoom;
 function draw(){
  frame=0;
  const w=panel.clientWidth,h=panel.clientHeight,R=radius(),dpr=Math.min(3,window.devicePixelRatio||1);
  if(closed||!w||!h)return;
  if(gl){
   const W=Math.round(w*dpr),H=Math.round(h*dpr);
   if(canvas.width!==W||canvas.height!==H){canvas.width=W;canvas.height=H}
   gl.viewport(0,0,W,H);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);
   if(ready){gl.uniform2f(at.size,W,H);gl.uniform1f(at.radius,R*dpr);gl.uniformMatrix3fv(at.axes,false,axes.flat());gl.drawArrays(gl.TRIANGLES,0,3)}
  }
  avvaPlaces.forEach(([kind,,...p],i)=>{
   const [x,y,z]=axes.map(v=>v[0]*p[0]+v[1]*p[1]+v[2]*p[2]);
   const seen=Math.max(0,Math.min(1,(z-(kind==="mer"?.45:.2))*6));
   names[i].style.opacity=seen;
   names[i].style.transform=`translate(${w/2+x*R}px,${h/2-y*R}px) translate(-50%,-50%)`
  })
 }
 function paint(){if(!frame&&!closed)frame=requestAnimationFrame(draw)}
 // Tourne un axe vers un autre, puis redresse les trois axes pour éviter toute dérive.
 function spin(i,angle){
  const c=Math.cos(angle),s=Math.sin(angle),a=axes[i],f=axes[2];
  axes[i]=a.map((v,n)=>v*c+f[n]*s);axes[2]=f.map((v,n)=>v*c-a[n]*s);
  const unit=v=>{const l=Math.hypot(...v);return v.map(n=>n/l)},without=(v,u)=>{const d=v[0]*u[0]+v[1]*u[1]+v[2]*u[2];return v.map((n,k)=>n-d*u[k])};
  axes[2]=unit(axes[2]);axes[0]=unit(without(axes[0],axes[2]));axes[1]=unit(without(without(axes[1],axes[2]),axes[0]))
 }
 return {
  turn(a,b,ratio=1){
   const R=radius();
   spin(0,(b.x-a.x)/R);spin(1,(a.y-b.y)/R);
   zoom=Math.max(1,Math.min(5,zoom*ratio));paint()
  },
  view(size=1){axes=home.map(v=>[...v]);zoom=size;paint()},
  paint,
  close(){closed=true;cancelAnimationFrame(frame);gl?.getExtension("WEBGL_lose_context")?.loseContext()}
 }
}
function openAvvaOverview(){
 if($("avvaScroll")||!SV.ord.length)return;
 $("ov").style.display="none";$("ov").className="";
 const choices=PORT_ONLY?{visit:[],unknown:[],fusions:[]}:isleChoices(),direct=choices.unknown.length&&!choices.fusions.length;
 const start=direct?{side:Object.keys(isleSides).find(side=>!isleData().spot[side])}:choices.home?{to:SV.ord[0]}:{};
 let pick=start,map=avvaOverview(pick);
 const dlg=document.createElement("dialog");
 dlg.id="avvaScroll";dlg.setAttribute("aria-labelledby","avvaTitle");
 const pending=questKeys().filter(e=>SV.q[e]===1||SV.q[e]===2).length+missionList().filter(m=>!m.done).length;
 dlg.innerHTML="<div class='avvaTop'><header><div><h2 id='avvaTitle'>Carte d’Avva</h2></div><button data-close>Fermer</button></header>"+
 "<div class='avvaTabs' role='group' aria-label='Pages de la carte'><button data-page='map' aria-pressed='true'>Carte</button><button data-page='quests' aria-pressed='false'>Quêtes"+(pending?" · "+pending:"")+"</button></div></div>"+
 "<div class='avvaQuests' hidden tabindex='0' aria-label='Journal des quêtes'>"+questsTab()+"</div>"+
 (PORT_ONLY?"<section class='globe' tabindex='0' role='application' aria-label='Globe d’Avva : dix pays, trois mers, le Grand Océan et une île inconnue. Tourne-le avec les flèches et utilise plus ou moins pour zoomer.'><canvas></canvas></section>":"<section tabindex='0' aria-label='Carte de l’île. Déplace la carte avec les flèches et utilise plus ou moins pour zoomer.'><svg xmlns='http://www.w3.org/2000/svg' role='img' text-anchor='middle' font-family='Georgia,serif' fill='#49250f'></svg></section>")+
 (choices.any||choices.visit.length?"<div class='islePanel' aria-live='polite'></div>":"")+
 "<footer><button data-zoom='0.7' aria-label='Réduire'>−</button><button data-fit>Vue d’ensemble</button><button data-locate aria-label='Recentrer sur "+(PORT_ONLY?"l’Eau":"ma région")+"'>⌖</button><button data-zoom='1.45' aria-label='Agrandir'>+</button></footer>";
 const panel=dlg.querySelector("section"),svg=panel.querySelector("svg"),points=new Map(),globe=PORT_ONLY?avvaGlobe(panel):null;
 let x,y,scale,minimum,tap=null;
 function choose(next){
  if(globe)return;
  pick=next;map=avvaOverview(pick);
  svg.innerHTML=map.svg;svg.setAttribute("aria-label",map.label);
  const box=dlg.querySelector(".islePanel");
  if(box)box.innerHTML=islePanel(pick,map.crossed)
 }
 function leave(k){
  const home=choices.home;
  goTo(k,home);H.mi=null;H.bub=0;dlg.close();showHome("map");
  if(home)isleHome()
 }
 // Toucher un village ou un point d'interrogation de la carte vaut le bouton correspondant.
 function touch(node){
  const {side,place}=node?.dataset||{};
  if(side&&choices.unknown.length)choose({side});
  else if(choices.fusions.includes(place)||choices.visit.includes(place))choose({to:place})
 }
 function paint(){
  const w=panel.clientWidth/scale,h=panel.clientHeight/scale;
  const clamp=(a,b,n)=>Math.max(b-n/2,Math.min(b+n/2,a));
  x=clamp(x,map.box.x,Math.max(0,map.box.w-w*.76));
  y=clamp(y,map.box.y,Math.max(0,map.box.h-h*.76));
  svg.setAttribute("viewBox",[x-w/2,y-h/2,w,h].join(" "))
 }
 function fit(){
  if(globe){globe.view();return}
  const b=map.box;
  minimum=Math.min(panel.clientWidth/b.w,panel.clientHeight/b.h);
  if(!minimum)return;
  scale=minimum;x=b.x;y=b.y;paint()
 }
 function move(a,b,ratio){
  if(globe){globe.turn(a,b,ratio);return}
  const r=panel.getBoundingClientRect(),cx=r.left+r.width/2,cy=r.top+r.height/2;
  const old=scale;scale=Math.max(minimum,Math.min(Math.max(1.6,minimum*10),scale*ratio));
  x+=(a.x-cx)/old-(b.x-cx)/scale;y+=(a.y-cy)/old-(b.y-cy)/scale;
  if(scale===minimum){fit();return}paint()
 }
 function zoom(mult){const r=panel.getBoundingClientRect(),p={x:r.left+r.width/2,y:r.top+r.height/2};move(p,p,mult)}
 function gesture(){
  const [a,b=a]=points.values();
  return {x:(a.x+b.x)/2,y:(a.y+b.y)/2,d:Math.max(1,Math.hypot(a.x-b.x,a.y-b.y))}
 }
 panel.onpointerdown=ev=>{panel.setPointerCapture(ev.pointerId);tap=points.size?null:{x:ev.clientX,y:ev.clientY,node:ev.target.closest?.("[data-side],[data-place]")};points.set(ev.pointerId,{x:ev.clientX,y:ev.clientY})};
 panel.onpointermove=ev=>{
  if(!points.has(ev.pointerId))return;
  const a=gesture();points.set(ev.pointerId,{x:ev.clientX,y:ev.clientY});const b=gesture();move(a,b,b.d/a.d);
  if(tap&&Math.hypot(ev.clientX-tap.x,ev.clientY-tap.y)>9)tap=null
 };
 panel.onpointerup=ev=>{points.delete(ev.pointerId);const node=tap?.node;tap=null;if(node)touch(node)};
 panel.onpointercancel=panel.onlostpointercapture=ev=>points.delete(ev.pointerId);
 panel.addEventListener("wheel",ev=>{ev.preventDefault();const p={x:ev.clientX,y:ev.clientY};move(p,p,ev.deltaY<0?1.15:1/1.15)},{passive:false});
 panel.onkeydown=ev=>{
  const dir={ArrowUp:[0,-1],ArrowDown:[0,1],ArrowLeft:[-1,0],ArrowRight:[1,0]}[ev.key];
  if(dir&&globe){ev.preventDefault();globe.turn({x:0,y:0},{x:-dir[0]*40,y:-dir[1]*40})}
  else if(dir){ev.preventDefault();x+=dir[0]*52/scale;y+=dir[1]*52/scale;paint()}
  if(ev.key==="+"||ev.key==="=")zoom(1.45);
  if(ev.key==="-")zoom(.7);
  if(ev.key==="Home")fit()
 };
 dlg.onclick=ev=>{
  const b=ev.target.closest("button");if(!b)return;
  if(b.dataset.page){
   const journal=b.dataset.page==="quests";
   dlg.classList.toggle("journal",journal);
   dlg.querySelector(".avvaQuests").hidden=!journal;
   dlg.querySelectorAll("[data-page]").forEach(t=>t.setAttribute("aria-pressed",String(t===b)));
   points.clear();
   if(!journal)globe?globe.paint():fit();
  }else if(b.dataset.a==="questTravel"){
   ev.stopPropagation();dlg.close();questTravel(b.dataset.e)
  }else if(b.dataset.a==="nel")return;
  else if(b.dataset.side)choose({side:b.dataset.side});
  else if(b.dataset.to)choose({to:b.dataset.to});
  else if(b.hasAttribute("data-back"))choose({});
  else if(b.hasAttribute("data-leave"))leave(pick.to);
  else if(b.hasAttribute("data-close"))dlg.close();
  else if(b.hasAttribute("data-fit"))fit();
  else if(b.hasAttribute("data-locate")){if(globe){globe.view(2);return}if(scale===minimum){fit();return}[x,y]=map.current;paint()}
  else if(b.dataset.zoom)zoom(+b.dataset.zoom)
 };
 const observer=new ResizeObserver(()=>{if(dlg.open&&panel.clientWidth)globe?globe.paint():fit()});
 dlg.onclose=()=>{observer.disconnect();globe?.close();dlg.remove()};
 document.body.appendChild(dlg);dlg.showModal();choose(start);fit();observer.observe(panel)
}
// Un choix par profil local, y compris pour les parties invitées.
const backStyles={auto:"Auto",mir:"MIR",...Object.fromEntries(Object.entries(CB).map(([k,v])=>[k,v[0]]))};
function appearance(){
 const p=localRead("appearance");
 return {back:Object.hasOwn(backStyles,p?.back)?p.back:"auto"}
}

function playerBack(els,choice=appearance().back){
 if(choice==="mir")return MIR_BACK;
 return backFor(choice==="auto"?els:choice.split("+"))
}
function collectionPage(){
 const looks=H.collectionPage==="looks";
 return "<div class='shelfNav' role='group' aria-label='Bibliothèque'>"+[["cards","Cartes"],["looks","Plateau de jeu"]].map(([key,title])=>{
  const selected=looks===(key==="looks");
  return "<button data-a='collectionPage' data-t='"+key+"' aria-pressed='"+selected+"' class='"+(selected?"on":"")+"'>"+title+"</button>"
 }).join("")+"</div>"+(looks?appearancePage():cardsTab())
}
function appearancePage(){
 const p=appearance();
 function choices(kind,styles){
  return Object.entries(styles).map(([key,name])=>{
   const cover=playerBack(M.els,key);
   return "<button data-a='chooseLook' data-kind='"+kind+"' data-t='"+key+"' aria-pressed='"+(p[kind]===key)+"'><span aria-hidden='true' style='display:contents'>"+cover+"</span>"+name+"</button>"
  }).join("")
 }
 return "<div class='looks'><h2>Dos de carte</h2><p>Ce dos s’affiche dans ta collection et sur ta pioche. En mode Auto, il suit les éléments de la carte ou du deck.</p><div class='lookGrid' role='group' aria-label='Dos de carte'>"+choices("back",backStyles)+"</div><div role='status'>Choix enregistrés sur cet appareil.</div></div>"
}
function chooseLook(kind,key){
 const styles=kind==="back"?backStyles:null;
 if(!styles||!Object.hasOwn(styles,key))return;
 const hb=$("hb"),top=hb.scrollTop;
 if(!localWrite("appearance",{...appearance(),[kind]:key})){
  const status=hb.querySelector(".looks [role=status]");
  if(status)status.textContent="Impossible d’enregistrer ce choix sur cet appareil.";
  return
 }

 hb.innerHTML=collectionPage();
 hb.scrollTop=top;
 hb.querySelector("[data-kind='"+kind+"'][data-t='"+key+"']")?.focus({preventScroll:true})
}

function cardsTab(){const coverChoice=appearance().back;lzSync();const S=H.sel,k2=S.length==2?[...S].sort().join("+"):null,t2=k2&&lzTy(k2);let h="<div id='lz'><svg viewBox='0 0 100 100'>"+lzLines()+(k2&&lzM(S)[0]==50&&lzM(S)[1]==50?"":"<circle cx='50' cy='50' r='3.3' fill='#e8ebf0' stroke='#1d2029' stroke-width='1.7'/>")+"</svg>"+LANDS.map(e=>"<button aria-label='"+tr(EL[e][0])+"' aria-pressed='"+S.includes(e)+"' data-a='cel' data-e='"+e+"' class='lze"+(S.includes(e)?" on":"")+"' style='left:"+LZP[e][0]+"%;top:"+LZP[e][1]+"%;--c:"+LZC[e]+"'>"+elI(e)+"</button>").join("")+(S.length<2?"":"<div class='lzf' style='left:"+lzM(S)[0]+"%;top:"+lzM(S)[1]+"%'>"+(t2&&lzKn(k2)?icoS(t2):unkI(S))+"</div>")+"</div>";
 const it=id=>{if(!SV.sn.has(id)){return"<div class='c cbk bka'>"+playerBack(cardById(id)?.els,coverChoice)+"</div>"}const c=cardById(id),lk=lkOf(id);return cardH({...mini(c),tyc:c.tyc,els:c.els||(c.el?[c.el]:[]),ico:c.ico,dbl:c.dbl,fus:c.fus},"cc"+id,(unread.has(id)?"fresh202 ":"")+(c.sp?"sp ":"")+(lk?"lkd":""),printedCost(c))};

 const all=ALLIDS(),seen=all.filter(i=>SV.sn.has(i)).length;
 const kind=k2?(lzKn(k2)?"Fusion":"Famille inconnue"):S.length?EL[S[0]][0]:"Cartes neutres";
 h="<div class='inventory'><b>Cartes découvertes</b><strong>"+seen+" / "+all.length+"</strong><progress value='"+seen+"' max='"+all.length+"'></progress></div>"+
 "<div class='compass'>"+h+"<div><b aria-live='polite'>"+tr(kind)+"</b><small>Choisis un élément ou associe deux éléments pour voir leur fusion.</small><button class='g' data-a='cel' data-e='neu' aria-pressed='"+(!S.length)+"'>Neutres</button></div></div>"+
 "<div class='fh'><b>Collection</b> <small>"+tr("Touche une carte pour la voir en grand.")+"</small></div>";
 const fh=t=>{const ids=FMS(t),T=TYP[t];return"<div class='fh'><b>"+(ids.some(i=>SV.sn.has(i))?(T.k?icoS(t):T.em)+" "+tr(T.d.replace(/^d(e |’)/,"").replace(/^./,z=>z.toUpperCase())):unkI(T.els||T.k.split("+")))+"</b></div><div class='gc'>"+ids.map(it).join("")+"</div>"};
 if(H.el=="fus"){const ks=Object.keys(CB),fk=ks.includes(H.fam)?H.fam:ks[0],fam=k=>{const tys=Object.keys(TYP).filter(t=>TYP[t].k==k),ids=["hs:"+k,"dl:"+k,...tys.flatMap(FMS)];return{tys,ids,kn:ids.some(i=>SV.sn.has(i))}};
  const f=fam(fk),b=CB[fk],[x,y]=fk.split("+");
  h+="<div class='fh'>"+(f.kn?"<b>"+elI(H.sel[0]||x)+" + "+elI(H.sel[1]||y)+" = "+f.tys.map(t=>icoS(t)+" "+tr(TYP[t].d.replace(/^d(e |’)/,"").replace(/^./,z=>z.toUpperCase()))).join(" / ")+"</b> <small>· "+tr(b[3])+"</small>":"<b>"+elI(H.sel[0]||x)+" + "+elI(H.sel[1]||y)+" = "+unkI(fk.split("+"))+" "+tr("Famille inconnue")+"</b>")+"</div><div class='gc'>"+["hs:"+fk,"dl:"+fk].map(it).join("")+(FX[fk]||[]).map((n,j)=>{const id="fx:"+fk+":"+j,c=cardById(id);return f.kn?cardH({...mini(c),els:c.els},"cc"+id,"sp",""):"<div class='c cbk bka'>"+playerBack(c.els,coverChoice)+"</div>"}).join("")+"</div><div class='fh'><b>"+tr("Formes")+"</b></div>"+f.tys.map(fh).join("");
  return h}
 const e=H.el,ids=e=="neu"?NEU.map(x=>"n:"+x[0]):[...[...SP[e]].sort((u,v)=>u[2]-v[2]).map(r=>"s:"+e+":"+r[0]),"l:"+e];
 return h+"<div class='gc'>"+ids.map(it).join("")+"</div>"+(e=="neu"?"":"<div class='fh'><b>"+tr("Formes")+"</b> <small>"+tr("Ce que deviennent les cartes neutres payées avec cette énergie.")+"</small></div><div class='gc'>"+FMS(e).map(it).join("")+"</div>")}

function motionText208(map){
 const mode=map?mapMode208:mode208;
 const off=map?MAPOFF:DVOFF;
 const hint=map?(off?"Décor fixe. Tu peux toujours déplacer ton personnage.":"Eau, vent et déplacements animés."):(off?"Animations de combat et de menus réduites.":"Animations de combat et de menus activées.");
 return (mode==="auto"?"Selon ton appareil. ":"")+hint
}
function animationSettings207(){
 function group(map){
  const key=map?"map":"combat",mode=map?mapMode208:mode208,title=map?"Animations de la carte":"Animations des combats et menus";
  const option=(value,label)=>"<button data-a='dvt' data-scope='"+key+"' data-v='"+value+"' class='"+(mode===value?"on":"")+"' aria-pressed='"+(mode===value)+"'>"+label+"</button>";
  return "<div class='pn'><h3>"+title+"</h3><div class='chips' role='group' aria-label='"+title+"' style='flex-wrap:wrap'>"+option("auto","Automatique")+option("1","Activées")+option("0",map?"Désactivées":"Réduites")+"</div><small data-scope='"+key+"' class='motionInfo208' aria-live='polite'>"+motionText208(map)+"</small>"+(map?"":"<p class='bt'><button class='g' data-a='preview208'>Tester l’animation</button></p>")+"</div>"
 }
 return group(true)+group(false)
}
function helpSettings209(){return "<div class='pn'><h3>"+tr("Tutoriel")+"</h3><small>"+tr(SV.nt?"Explications : désactivées. Les actions demandées et":"Bulles d’aide : activées.")+(SV.nt?" les":" Les")+" dialogues de l’histoire restent visibles.</small><p class='bt'><button class='g' data-a='ntog'>"+tr(SV.nt?"Activer":"Désactiver")+"</button></p></div>"}
function fightSettings209(keep=false){
 const box=$("ovb"),y=keep?box.scrollTop:0;
 box.innerHTML="<h2>Paramètres</h2><p class='bt'><button class='g' data-a='pause'>← Menu</button><button data-a='resume'>Reprendre</button></p><p class='bt'><button class='g' data-a='askRestartDuel'>"+tr("Recommencer le duel")+"</button></p>"+animationSettings207()+feedbackSettings()+helpSettings209();
 box.scrollTop=y
}
function askRestartDuel(){
 if(!G||G.over)return;
 const box=$("ovb");
 box.innerHTML="<h2>"+tr("Recommencer le duel ?")+"</h2><p>"+tr("Le duel en cours sera remis à zéro. Ta progression sera conservée et aucune défaite ne sera comptée.")+"</p><p class='bt'><button class='g' data-a='fightSettings'>"+tr("Annuler")+"</button><button data-a='restartDuel'>"+tr("Recommencer")+"</button></p>";
 box.scrollTop=0;
 box.querySelector("[data-a='restartDuel']").duel=G
}
function restartDuel(button){
 if(!G||G.over||button.duel!==G)return;
 delete button.duel;
 const {mini,practice203,map,tut}=G;
 $("shz")?.remove();
 if(G.prof)return startProf();
 if(mini)return startMini();
 if(practice203&&map)return startIntro(map.e,true);
 if(map?.region)return fusionStart();
 if(map)return startMap(map.e,map.i);
 if(tut===2){
  const pair=G.p[0].els.slice();
  M.sel=pair;init(pair);G.tut=2;G.tt={};return r()
 }
 init(M.els,M.cnt,G.p[1].els)
}
function refreshSettings209(a){
 if($("ovb").contains(a))fightSettings209(true);
 else homeR()
}
function testExit(){return "<button class='testExit' data-a='exitOwnerTest'>Mode test · Retrouver ma partie</button>"}
function setTab(){
 if(testMode)return "<div class='pn'><h3>Mode test</h3><p>Toutes les cartes sont disponibles. La progression et les decks de test disparaîtront à la fermeture.</p>"+testExit()+"</div>"+animationSettings207()+feedbackSettings()+helpSettings209();
 const group=(title,body)=>"<section class='prefGroup'><h2>"+tr(title)+"</h2>"+body+"</section>";
 return group("Préférences",animationSettings207()+feedbackSettings()+helpSettings209()+countSettings())+
 group("Mon profil",""+"<div class='pn'><h3>"+tr("Nom du joueur")+"</h3><input id='pn' maxlength='16' value='"+esc((()=>{try{return gameStore.getItem("elpn")||""}catch(e){return""}})())+"' placeholder='"+esc(tr("Ton nom en partie"))+"'><p class='bt'><button data-a='nsave'>"+tr("Enregistrer")+"</button></p>"+(H.nameSaved?"<small role='status'>Nom enregistré.</small>":"")+"</div>")+
 group("Aventure",rewindSettings()+"<div class='pn'><h3>"+tr("Progression")+"</h3>"+(H.reset?"<small>"+tr("Remettre le niveau à zéro ? Cette action est définitive.")+"</small><p class='bt'><button class='g' data-a='rno'>"+tr("Annuler")+"</button><button data-a='ryes'>"+tr("Réinitialiser")+"</button></p>":"<div id='ownerTool'></div>"+"<p class='bt'><button class='g' data-a='rask'>"+tr("Réinitialiser la progression")+"</button></p>")+"</div>")+
 "<button class='g startLink' data-a='back204'>← Écran de démarrage</button>"
}
function pauseMenu(){checkpoint();$("ov").className="";$("ovb").innerHTML="<h2>"+tr("Menu")+"</h2>"+syncLabel()+(testMode?testExit():"<small>"+(localError?"Reprise locale indisponible.":G.mini?"Entraînement temporaire.":"Reprise sur cet appareil au dernier point de sauvegarde.")+"</small>")+"<p class='bt'><button data-a='resume'>"+tr("Reprendre")+"</button></p><p class='bt'><button class='g' data-a='fightSettings'>⚙ Paramètres</button></p><p class='bt'><button class='g' data-a='home'>"+tr("Menu principal")+"</button></p><p class='bt'><button class='g' data-a='regles2'>"+tr("Comment jouer")+"</button></p><p class='bt'><button class='g' data-a='quit'>"+tr("Abandonner")+"</button></p>";$("ov").style.display="flex"}
function quitMenu(){$("ovb").innerHTML="<h2>"+tr("Abandonner ?")+"</h2><p>"+tr("La partie compte comme une défaite, sans XP.")+"</p><p class='bt'><button class='g' data-a='pause'>"+tr("Annuler")+"</button><button data-a='quit2'>"+tr("Abandonner")+"</button></p>"}
const newP=(els,cnt)=>({hp:20,lifeStart:20,els,lands:[],landDone:false,deck:mkDeck(els,cnt),hand:[],board:[],disc:[],hsz:7});
const avail=(p,e)=>p.lands.filter(l=>l.el==e&&!l.t).length;
const canPay=(p,c)=>{const free=p.lands.filter(l=>!l.t);for(const e in c){if(e!="any"&&free.filter(l=>l.el==e).length<c[e])return false}return free.length>=Object.keys(c).reduce((s,e)=>s+c[e],0)};
function pay(p,c,previewFor=null,casting=null){for(const e in c){if(e=="any")continue;let n=c[e];for(const l of p.lands)if(n&&l.el==e&&!l.t){spendEnergy(l);n--}}
 let n=c.any||0;if(G&&(previewFor||p)===G.p[0]&&G.pp){for(const e in G.pp){let k=G.pp[e];for(const l of p.lands)if(k>0&&n>0&&l.el==e&&!l.t){spendEnergy(l);k--;n--}}if(!previewFor)G.pp=null}
 while(n>0){const free=p.lands.filter(l=>!l.t);if(!free.length)break;const need={},cnt={};p.hand.forEach(h=>{if(h===casting||h.land||h.mo)return;const co=costOf(h);for(const e in co)if(e!="any")need[e]=(need[e]||0)+co[e]});free.forEach(l=>{cnt[l.el]=(cnt[l.el]||0)+1});const sc=l=>(need[l.el]||0)-cnt[l.el];free.sort((a,b)=>sc(a)-sc(b));spendEnergy(free[0]);n--}}
const costOf=c=>c.cc||(c.neu?{any:c.cost}:c.cost>1?{[c.el]:1,any:c.cost-1}:{[c.el]:1});
const elIc=els=>els.length==2&&CB[key(els[0],els[1])]?CB[key(els[0],els[1])][1]:els.map(e=>EL[e][1]).join("");
const inlineCost=html=>html.replaceAll("class='amount252'","class='cc'");
const costTxt=c=>inlineCost(boardCost252(c));
const mn=energyMeter;
function recycle(i,ix){if(!i&&G.intro)return false;const p=G.p[i],c=p.hand[ix];if(!c||!c.land||p.landDone)return false;p.hand.splice(ix,1);p.disc.push(c);p.landDone=true;draw(i);return true}
function landAsk(ix){const c=G.p[0].hand[ix];if(!c)return;G.lrc=c;$("ov").className="";$("ovb").innerHTML="<h2>"+EL[c.el][1]+" "+tr(c.name)+"</h2><p>"+tr("Tu as déjà 5 énergies en jeu. Joue-la, ou recycle-la : elle part à la défausse et tu pioches 1 carte.")+"</p><p class='bt'><button class='g' data-a='lcan'>"+tr("Annuler")+"</button><button class='g' data-a='lrec'>♻️ "+tr("Recycler")+"</button><button data-a='lply'>"+tr("Jouer")+"</button></p>";$("ov").style.display="flex"}
function announceTerrain(g,i,terrain){
 if(i!==0||G!==g||g.over||!terrain?.dbl)return;
 const pair=terrain.els.slice().sort().join("+");
 if(!DL[pair])return;
 // Pendant le premier duel de fusion, la bulle du tutoriel remplace cette présentation.
 if(g.union){if(!SV.adk.terrainSeen?.includes(pair)){SV.adk.terrainSeen=[...(SV.adk.terrainSeen||[]),pair];saveSV()}return}
 if(SV.adk.terrainSeen?.includes(pair))return;
 const line={
  "air+eau":"Regarde ces cristaux ! L’Air a figé l’Eau. Tu viens de former ton premier Glacier !",
  "eau+feu":"Un peu de recul ! Le Feu a chauffé l’Eau sous nos pieds. Voilà ton premier Geyser !",
  "feu+terre":"Tu sens la terre trembler ? Le Feu et la Terre viennent de former ton premier Volcan !",
  "air+feu":"Tu entends ce grondement ? Le Feu et l’Air ont formé ton premier Nuage !",
  "eau+terre":"Des pousses, déjà ! Avec un peu d’Eau et de Terre, tu as fait naître ta première Forêt !",
  "air+terre":"Du sable jusque dans mes bottes ! L’Air et la Terre ont formé ton premier Désert !"
 }[pair];
 const [a,b]=terrain.els;
 $("ov").className="intro";
 $("ovb").innerHTML="<h2>"+DL[pair][1]+" "+tr(terrain.name)+"</h2><div id='terrainTalk'></div><p>"+tr("Ce terrain fournit chaque tour 1 énergie {0} et 1 énergie {1}.",EL[a][1]+" "+tr(EL[a][0]),EL[b][1]+" "+tr(EL[b][0]))+"</p><p class='bt'><button class='big' data-a='resume'>"+tr("Continuer")+"</button></p>";
 $("ov").style.display="flex";
 speak242($("terrainTalk"),"« "+tr(line)+" »");
 SV.adk.terrainSeen=[...(SV.adk.terrainSeen||[]),pair];
 saveSV()
}
// The two resources are already paired by playLand. Animate only the new pair.
async function placeTerrain(i,ix){
 const g=G,p=g.p[i],busy=g.busy;
 if(!playLand(i,ix)){if(!i)g.sel=[];r();return}
 if(!i){g.sel=[];g.msg=tr("Énergie posée.")}
 const fresh=p.lands[p.lands.length-1];
 if(!fresh.g)cue("card");
 if(!fresh.g){r();return}
 const lesson=!i&&!!g.union;
 if(lesson&&!await unionTalk(g,fresh))return;
 if(G!==g||g.over)return;
 cue("fusion");if(!i)HAP(1);
 if(!motion204()||!document.body.animate){r();announceTerrain(g,i,landCard(p,p.lands.length-1));return}
 const j=p.lands.findIndex(l=>l!==fresh&&l.g===fresh.g),first=p.lands[j];
 const row=$(i?"el":"pl"),slot=()=>row.querySelector('.lstack[data-ixs*=",'+j+',"] .c');
 const origin=slot()?.getBoundingClientRect();
 const source=(i?$("eh"):lesson?row.querySelector('.lstack[data-ixs*=",'+(p.lands.length-1)+',"] .c'):$("gh")||document.querySelector('#hand .c[data-k="h'+ix+'"]'))?.getBoundingClientRect();
 const terrain=landCard(p,j);
 const layer=document.createElement("div");
 layer.setAttribute("aria-hidden","true");
 layer.style.cssText="position:fixed;inset:0;pointer-events:none;z-index:110;overflow:hidden";
 g.busy=true;
 try{
  r();
  const target=slot(),box=target?.getBoundingClientRect();
  if(!box?.width||!box.height)return;
  const w=box.width,h=box.height,cx=box.left+w/2,cy=box.top+h/2;
  const scale=Math.min(1.65,110/w,innerWidth/(3*w),innerHeight/(3*h));
  const pad=w*scale*1.14,py=h*scale*.58+20;
  const x=Math.max(pad,Math.min(innerWidth-pad,cx)),y=Math.max(py,Math.min(innerHeight-py,cy+(i?1:-1)*h*.56));
  const duration=SPD?820:1180,colors=[spendTint[first.el],spendTint[fresh.el]];
  const pose=(X,Y,k,a=0)=>"translate("+X+"px,"+Y+"px) rotate("+a+"deg) scale("+k+")";
  const animate=(el,frames)=>el.animate(frames,{duration,fill:"both",easing:"linear"});
  const face=c=>{
   const wrap=document.createElement("div");
   wrap.innerHTML=cardH(c,"","ld le-"+(c.dbl?"d-":"s-")+c.els.slice().sort().join("-"),"");
   const el=wrap.firstElementChild;
   el.removeAttribute("data-k");
   el.style.cssText+=";position:absolute;left:"+(-w/2)+"px;top:"+(-h/2)+"px;width:"+w+"px;height:"+h+"px;max-width:none;margin:0";
   layer.appendChild(el);return el
  };
  document.body.appendChild(layer);
  target.style.visibility="hidden";
  for(const [k,l] of [first,fresh].entries()){
   const start=k?source:origin,dir=k?1:-1;
   const sx=start?.width?start.left+start.width/2:cx,sy=start?.height?start.top+start.height/2:cy;
   const el=face({name:LN[l.el],els:[l.el],land:1,rar:0});
   animate(el,[
    {offset:0,transform:pose(sx,sy,k ? .88 : 1),easing:"cubic-bezier(.2,.8,.25,1)"},
    {offset:.29,transform:pose(x+dir*w*scale*.56,y,scale,dir*5),filter:"drop-shadow(0 0 7px "+colors[k]+")",easing:"ease-in"},
    {offset:.47,transform:pose(x,y,scale*.86),opacity:1,filter:"brightness(2)"},
    {offset:.51,transform:pose(x,y,scale*.7),opacity:0},{offset:1,opacity:0}
   ])
  }
  const result=face(terrain);
  const reveal=animate(result,[
   {offset:0,transform:pose(x,y,scale*.65),opacity:0},
   {offset:.45,transform:pose(x,y,scale*.65),opacity:0,filter:"brightness(2.4)",easing:"ease-out"},
   {offset:.59,transform:pose(x,y,scale*1.06),opacity:1,filter:"brightness(1.15)"},
   {offset:.78,transform:pose(x,y,scale),opacity:1,filter:"none",easing:"ease-in-out"},
   {transform:pose(cx,cy,1),opacity:1}
  ]);
  const title=document.createElement("strong");
  title.textContent=tr(terrain.name);
  title.style.cssText="position:absolute;left:"+x+"px;top:"+(y+h*scale*.54+3)+"px;transform:translateX(-50%);font:700 15px system-ui;color:#fff4ce;text-shadow:0 2px 4px #000,0 0 6px #000";
  layer.appendChild(title);
  animate(title,[{opacity:0,offset:0},{opacity:0,offset:.49},{opacity:1,offset:.59},{opacity:1,offset:.77},{opacity:0,offset:.86},{offset:1,opacity:0}]);
  for(let n=0;n<16;n++){
   const spark=document.createElement("i"),a=n*Math.PI/8,d=w*scale*(.78+.22*(n%3));
   spark.style.cssText="position:absolute;left:-2px;top:-2px;width:4px;height:4px;border-radius:50%;background:white;box-shadow:0 0 6px 2px "+colors[n%2];
   layer.appendChild(spark);
   animate(spark,[{opacity:0,offset:0},{offset:.46,opacity:1,transform:pose(x,y,1),easing:"ease-out"},{offset:.75,opacity:0,transform:pose(x+Math.cos(a)*d,y+Math.sin(a)*d,.2)},{offset:1,opacity:0}])
  }
  await Promise.race([reveal.finished.catch(()=>{}),sleep(duration+120)])
 }catch(err){console.warn("Fusion des énergies",err)}
 finally{
  layer.remove();g.busy=busy;
  if(G===g){if(!g.over)g.msg=tr(terrain.name);r();announceTerrain(g,i,terrain)}
 }
}
function playLand(i,ix){if(G.over)return false;if(i==0&&(!iOK("land")||!lessonCard(ix)))return false;const p=G.p[i],c=p.hand[ix];if(!c||!c.land||p.landDone)return false;p.hand.splice(ix,1);const nl={el:c.el,t:false};p.lands.push(nl);p.landDone=true;if(!i&&G.union?.t===1)unionFree();const pa=p.lands.find(l=>l!==nl&&!l.g&&l.el!=nl.el);if(!nl.g&&pa){p.gn=(p.gn||0)+1;nl.g=pa.g=p.gn;
 if([pa.el,nl.el].sort().join("+")==="air+eau"){
  pa.glacierArt=nl.glacierArt=glacierArts[Math.floor(Math.random()*glacierArts.length)]
 }
}return true}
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
let lossTimer;
function notifyLoss(g){
 if(g!==G||!g.lostCards?.length)return;
 const box=$("lossNotice"),names=g.lostCards.splice(0);
 box.textContent=tr("Main pleine (8 cartes) : {0} → défausse.",names.join(", "));
 box.hidden=false;clearTimeout(lossTimer);
 lossTimer=setTimeout(()=>{box.hidden=true},5500)
}
function draw(i){if(G.over)return;const p=G.p[i];
 if(!i&&G.union?.t===1)unionTop(p,c=>!unionHidden(c));
 if(!p.deck.length){if(G.intro||G.nofat||G.over)return;p.hp-=1;if(p.hp<=0){check();return}if(i==0)G.note=tr("Ta pioche est vide : tu perds 1 PV.");return}receiveCard(i,p.deck.pop())}
function startTurn(i,nd){const p=G.p[i];if(!i&&G.union)unionTurn(p);if(i===1&&G.discovery)prepareDraw(p);if(i==0&&!nd&&G.tut==8&&G.eCast&&!G.boost){G.boost=1;["n:pes","n:pel","n:pel"].forEach(id=>{const k=p.deck.findIndex(c=>c.cid==id);if(k>=0)p.deck.push(p.deck.splice(k,1)[0])})}if(i==0&&!nd&&(G.tut==8||G.tut==9)&&!p.board.length&&!p.hand.some(c=>!c.land&&!c.sp)){const k=p.deck.map(c=>!c.land&&!c.sp&&c.cid!=G.lsp).lastIndexOf(true);if(k>=0)p.deck.push(p.deck.splice(k,1)[0])}if(i==0&&G.intro!==4&&G.tut==9&&G.lsp&&!G.svh&&!nd&&G.p[1].board.some(c=>(c.src||[]).some(z=>z.cid=="n:ele"))){G.svq=G.lsp;const k=p.deck.findIndex(c=>c.cid==G.svq);if(k>=0){p.deck.push(p.deck.splice(k,1)[0]);G.svh=1}else if(p.hand.some(c=>c.cid==G.svq))G.svh=1}p.unb=false;if(i==0&&(G.mini||G.intro||G.rocaille||G.libre))G.mt=(G.mt||0)+1;if(i==0){G.phase=0;G.atkd=false;G.aa=0}p.lands.forEach(l=>{if(l.t)renewed.set(l,Date.now());l.t=false;energyFlashes.delete(l)});p.landDone=false;if(!nd&&!(G.nd1&&i==0&&G.mt==1))draw(i);p.board.forEach(c=>{freshCharge237.delete(c);c.can=!c.fz&&!c.def;if(c.resting&&c.can)awakened.set(c,Date.now());c.resting=false;c.fz=false;c.tp=false});G.p[1-i].board.forEach(c=>c.bk=false);check()}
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
const dmg=(a,t)=>a.a+(a.els.some(e=>t.els&&t.els.some(x=>ADV[e]==x))?1:0);
function risky(c){if(G.p[0].unb)return null;return G.p[1].board.filter(b=>canBlkA(b,c)).find(b=>dmg(b,c)>=c.h)}
function wa(el,kf,o){return new Promise(res=>{let d=false;const f=()=>{if(!d){d=true;res()}};try{el.animate(kf,o).onfinish=f}catch(e){}setTimeout(f,(o.duration||0)+60)})}
function firstStrike(c){return c.kw==="ini"||!!c.tini}
async function creatureCombatFx(i,a,apply){
 const g=G,slow=g.intro&&!g.clash&&!guidanceOff(),hits=[];
 const D=ms=>Math.round(ms*(slow?1.65:SPD?.6:1));
 const key=c=>(c===a?(i?"e":"b"):(i?"b":"e"))+c.id;
 const node=c=>document.querySelector('[data-k="'+key(c)+'"]');
 const board=$("board"),attacker=node(a);
 attacker?.classList.remove("atk","atkE");
 (g.fxd=g.fxd||new Set).add(a.id);
 // Resolve once. Keep the current board visible until all strikes have played.
 g.kill=0;
 resolving219.add(g);
 try{apply((from,to,amount)=>{if(amount>0)hits.push({from,to,amount,lethal:to.h<=0})})}
 finally{resolving219.delete(g);g.kill=0}
 const compact=hits.length>2,charged=new Set();
 const together=hits.length===2&&hits[0].from===hits[1].to&&hits[0].to===hits[1].from&&!firstStrike(a);
 const rounds=together?[hits]:hits.map(hit=>[hit]);
 const effects={"Petit élémentaire d’air":tornado,"Petit élémentaire de feu":flame,"Petit élémentaire d’eau":bubbles};
 board?.classList.add("cfx");
 clearTimeout(board?._cfx);
 try{
  for(const round of rounds){
   if(G!==g)return;
   const moves=round.map(hit=>({...hit,src:node(hit.from),dst:node(hit.to)}));
   if(moves.some(m=>!m.src?.animate||!m.dst))continue;
   await Promise.all(moves.map(({from,src,dst})=>{
    const fx=effects[from.name];
    if(!fx||charged.has(from))return;
    charged.add(from);
    return fx(src,dst,D,together)
   }));
   if(G!==g)return;
   // Measure both resting positions before either card starts to move.
   const paths=moves.map(({src,dst})=>{
    const r=src.getBoundingClientRect(),t=dst.getBoundingClientRect();
    const x=t.left-r.left+(t.width-r.width)/2,y=t.top-r.top+(t.height-r.height)/2;
    const length=Math.hypot(x,y)||1,ux=x/length,uy=y/length;
    const edge=Math.min((r.width+t.width)/2/Math.abs(ux||.001),(r.height+t.height)/2/Math.abs(uy||.001));
    const reach=together?Math.max(0,length-edge*.94)/2:Math.max(length*.38,length-edge*.84);
    const pose=(d,k,angle)=>"translate("+ux*d+"px,"+uy*d+"px) scale("+k+") rotate("+angle+"deg)";
    const tilt=ux*6+uy*3,contact=pose(reach,1.04,0);
    return {src,t,length,reach,pose,tilt,contact,z:src.style.zIndex}
   });
   const duration=D((compact?185:270)+Math.min(85,paths[0].length*.16));
   try{
    for(const path of paths){
     const {src,pose,tilt,contact}=path;
     src.style.zIndex=45;
     path.motion=src.animate([
      {transform:"none"},
      {offset:.4,transform:pose(-10,1.12,-tilt),filter:"drop-shadow(0 10px 7px #0008)",easing:"cubic-bezier(.58,0,.92,.57)"},
      {transform:contact}
     ],{duration,fill:"forwards"})
    }
    await Promise.race([Promise.all(paths.map(p=>p.motion.finished.catch(()=>{}))),sleep(duration+80)]);
    if(G!==g)return;
    const lethal=round.some(h=>h.lethal);
    // One board impact. In a duel each recoil is part of the return motion.
    impact(together?null:moves[0].dst,lethal,false);
    moves.forEach(({dst,amount},j)=>damageLabel(together?dst.getBoundingClientRect():paths[j].t,amount));
    await Promise.all(paths.map(({src,contact,pose,reach,tilt})=>wa(src,[
     {transform:contact},
     {offset:.22,transform:pose(together?reach*.7-6:reach*.85,1.01,tilt*.6),filter:together?"brightness(1.9)":"none"},
     {transform:"none",filter:"none"}
    ],{duration:Math.max(lethal?340:260,D(compact?215:310)),easing:"ease-out"})))
   }finally{
    for(const p of paths){p.motion?.cancel();p.src.style.zIndex=p.z}
   }
  }
  if(slow)await sleep(550)
 }finally{
  board?.classList.remove("cfx");
  if(G===g)g.ret={k:key(a),tf:"none"}
 }
}
async function combatFx(i,c,t,apply){
 if(!G||G.over)return;
 if(DVOFF){apply();return}
 if(t!=="hero")return creatureCombatFx(i,c,apply);
 let a=null,tg=null;try{if(!G.mull&&!G.block){const ft=$("foot");if(ft&&ft.classList)ft.classList.remove("mul")}}catch(e){}try{a=document.querySelector('[data-k="'+(i?"e":"b")+c.id+'"]');tg=t=="hero"?$(i?"ph":"eh"):document.querySelector('[data-k="'+(i?"b":"e")+t.id+'"]')}catch(e){}if(!a||!tg||!a.animate||!a.getBoundingClientRect){apply();return}
const g=G,D=x=>Math.round(x*(SPD?.6:1)),s=i?1:-1,r1=a.getBoundingClientRect(),r2=tg.getBoundingClientRect(),cx=r2.x+r2.width/2-(r1.x+r1.width/2);let dx=cx,dy=r2.y+r2.height/2-(r1.y+r1.height/2);if(t=="hero"){dx=cx*.25;dy=(i?r2.y:r2.y+r2.height)-(r1.y+r1.height/2)-s*r1.height*.2}
const was=a.classList&&(a.classList.contains("atk")||a.classList.contains("atkE"));if(a.classList)a.classList.remove("atk","atkE");(G.fxd=G.fxd||new Set).add(c.id);const sh="drop-shadow(0 18px 12px rgba(0,0,0,.5))",T=(x,y,k,rt)=>"translate("+x+"px,"+y+"px) scale("+k+") rotate("+rt+"deg)",L=T(0,s*14,1.28,s*5);a.style.zIndex=40;const bd=$("board");if(bd&&bd.classList){bd.classList.add("cfx");clearTimeout(bd._cfx)}
await wa(a,[{transform:was?"translateY("+s*12+"px)":"none",filter:"none"},{transform:L,filter:sh}],{duration:D(300),easing:"cubic-bezier(.2,.8,.3,1)",fill:"forwards"});{const fx={"Petit élémentaire d’air":tornado,"Petit élémentaire de feu":flame,"Petit élémentaire d’eau":bubbles}[c.name];if(fx)await fx(a,tg,D);else await sleep(D(150))}if(G!==g)return;
if(G!==g||g.over)return;
G.kill=0;resolving219.add(g);
 try{apply()}finally{resolving219.delete(g)}
 const kill=G.kill;G.kill=0;let E;
if(kill){const H=T(dx*.9,dy*.55,1.55,-s*9);await wa(a,[{transform:L,filter:sh},{transform:H,filter:"drop-shadow(0 30px 16px rgba(0,0,0,.45))"}],{duration:D(260),easing:"cubic-bezier(.2,.7,.3,1)",fill:"forwards"});await sleep(D(90));E=T(dx,dy,.96,0);await wa(a,[{transform:H,filter:sh},{transform:E,filter:"none"}],{duration:D(120),easing:"cubic-bezier(.7,0,1,.6)",fill:"forwards"})}
else{E=T(dx*(t=="hero"?1:.88),dy*(t=="hero"?1:.88),1.08,0);await wa(a,[{transform:L,filter:sh},{transform:E,filter:"none"}],{duration:D(Math.min(330,150+Math.hypot(dx,dy)*.3)),easing:"cubic-bezier(.55,0,.9,.6)",fill:"forwards"})}
if(G!==g)return;impact(tg,kill,t=="hero");if(bd&&bd.classList)bd._cfx=setTimeout(()=>bd.classList.remove("cfx"),D(700));G.ret={k:(i?"e":"b")+c.id,tf:E};await sleep(D(kill?170:150))}
const SFX={bdf:1,tsu:1,ebo:1,cyc:1,fou:1,nue:1,inc:1,svf:1,sve:1,svt:1,sva:1,plu:1,sou:1,mar:1,car:1,mur:1,sei:1,cou:1,bou:1,ven:1,gel:1,bro:1,eru:1,ecl:1,ren:1,tem:1,tmp:1,cri:1,sag:1,pro:1};const WAVE=(()=>{const L=(y,a,w)=>{let d="M-200 "+y;for(let x=-200;x<600;x+=w)d+=" q"+(w/4)+" "+(-a)+" "+(w/2)+" 0 t"+(w/2)+" 0";return d};const layer=(y,a,w,fill,op,dur,dir)=>"<g><animateTransform attributeName='transform' type='translate' from='0 0' to='"+(dir*w)+" 0' dur='"+dur+"s' repeatCount='indefinite'/><path d='"+L(y,a,w)+" V220 H-200Z' fill='"+fill+"' opacity='"+op+"'/><path d='"+L(y,a,w)+"' fill='none' stroke='#fff' stroke-width='"+(y<40?4:2)+"' stroke-linecap='round' opacity='"+(y<40?.95:.55)+"'/></g>";return"<svg viewBox='0 0 400 220' preserveAspectRatio='none' width='100%' height='100%'><defs><linearGradient id='wg1' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='#d8f4ff'/><stop offset='.3' stop-color='#4fb3ef'/><stop offset='1' stop-color='#0f4c9a'/></linearGradient><linearGradient id='wg2' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='#9fdcff'/><stop offset='1' stop-color='#1d63b8'/></linearGradient></defs>"+layer(58,12,70,"url(#wg2)",.55,.9,-1)+layer(40,16,90,"url(#wg1)",.7,1.2,1)+layer(26,20,120,"url(#wg1)",.6,.8,-1)+"</svg>"})();
function ROCK(){const n=8,pts=[];for(let k=0;k<n;k++){const a=k/n*6.283+Math.random()*.4,r=40+Math.random()*9;pts.push([50+Math.cos(a)*r,50+Math.sin(a)*r*.9])}const P=pts.map(p=>p.map(v=>v.toFixed(1)).join(",")).join(" "),c=[48+Math.random()*8,44+Math.random()*8],f1=[pts[5],pts[6],pts[7],c].map(p=>p.join(",")).join(" "),f2=[pts[1],pts[2],pts[3],c].map(p=>p.join(",")).join(" ");return"<svg viewBox='0 0 100 100' width='100%' height='100%'><polygon points='"+P+"' fill='#7d6449' stroke='#3b2c1e' stroke-width='3' stroke-linejoin='round'/><polygon points='"+f1+"' fill='#b39a78' opacity='.9'/><polygon points='"+f2+"' fill='#4d3b2a' opacity='.7'/><polyline points='"+c.join(",")+" "+(c[0]+14)+","+(c[1]+10)+" "+(c[0]+10)+","+(c[1]+22)+"' fill='none' stroke='#2a1e13' stroke-width='2'/></svg>"}
function SPIRAL(){let q="<svg viewBox='-50 -50 100 100' width='100%' height='100%'><defs><radialGradient id='wpg'><stop offset='0' stop-color='#0b2f6b'/><stop offset='.4' stop-color='#1f6fc4' stop-opacity='.85'/><stop offset='1' stop-color='#6cc6ff' stop-opacity='0'/></radialGradient></defs><circle r='48' fill='url(#wpg)'/>";for(let a=0;a<4;a++){let d="";for(let t=0;t<=1.0001;t+=.05){const r=4+t*44,an=a*Math.PI/2+t*4.2;d+=(t?" L":"M")+(Math.cos(an)*r).toFixed(1)+" "+(Math.sin(an)*r).toFixed(1)}q+="<path d='"+d+"' fill='none' stroke='"+(a%2?"#e8f7ff":"#9fdcff")+"' stroke-width='"+(a%2?3:4.5)+"' stroke-linecap='round' opacity='.9'/>"}return q+"</svg>"}
function sfxEl(i,t){if(t=="foe")return $(i?"ph":"eh");if(t=="me")return $(i?"eh":"ph");if(t&&t.id!=null)return document.querySelector('[data-k="'+((G.p[i].board.includes(t))?(i?"e":"b"):(i?"b":"e"))+t.id+'"]');return null}
function sfxDiv(cls,x,y,html){const d=document.createElement("div");d.className=cls;d.style.left=x+"px";d.style.top=y+"px";if(html)d.innerHTML=html;document.body.appendChild(d);return d}
function rc(el){const r=el.getBoundingClientRect();return{x:r.x+r.width/2,y:r.y+r.height/2,w:r.width,h:r.height,t:r.y,b:r.bottom}}
function shake(el,m,d){if(el&&el.animate)el.animate([{transform:"none"},{transform:"translate("+(-5*m)+"px,"+(2*m)+"px)"},{transform:"translate("+(5*m)+"px,"+(-2*m)+"px)"},{transform:"translate("+(-3*m)+"px,"+m+"px)"},{transform:"none"}],{duration:d||300})}
function sfxP(cls,x,y,kf,o,sz){const e=sfxDiv(cls,x,y);if(sz){e.style.width=sz+"px";e.style.height=sz+"px"}e.animate(kf,Object.assign({fill:"forwards"},o));setTimeout(()=>e.remove(),(o.duration||500)+(o.delay||0)+40);return e}
function aura(els,col,kind,du){du=du||900;els.forEach(el=>{if(!el)return;const r=rc(el),o=sfxDiv("pau",r.x,r.y);o.style.width=r.w+16+"px";o.style.height=r.h+16+"px";o.style.setProperty("--k",col);o.animate([{transform:"translate(-50%,-50%) scale(.85)",opacity:0},{transform:"translate(-50%,-50%) scale(1.05)",opacity:1,offset:.3},{transform:"translate(-50%,-50%) scale(1)",opacity:.9,offset:.7},{transform:"translate(-50%,-50%) scale(1.15)",opacity:0}],{duration:du,fill:"forwards"});setTimeout(()=>o.remove(),du+40);
 for(let k=0;k<7;k++){const x=r.x+(Math.random()*2-1)*r.w*.45,y=r.y+r.h*.35;sfxP(kind,x,y,[{transform:"translate(-50%,-50%) scale(.4)",opacity:0},{transform:"translate(-50%,calc(-50% - 12px)) scale(1)",opacity:1,offset:.3},{transform:"translate(-50%,calc(-50% - "+(r.h*.7)+"px)) scale(.5)",opacity:0}],{duration:du*.9,delay:k*70,easing:"ease-out"})}})}
function rowEls(row){return row?[...row.querySelectorAll(".c")]:[]}
function bolt(x0,y0,x1,y1){const n=7,pts=[];for(let k=0;k<=n;k++){const q=k/n;pts.push([x0+(x1-x0)*q+(k&&k<n?(Math.random()*2-1)*18:0),y0+(y1-y0)*q])}const sv=document.createElementNS("http://www.w3.org/2000/svg","svg");sv.setAttribute("class","pbo");sv.setAttribute("width",innerWidth);sv.setAttribute("height",innerHeight);const pl=pts.map(p=>p.join(",")).join(" ");sv.innerHTML="<polyline points='"+pl+"' fill='none' stroke='#fff7b0' stroke-width='7' stroke-linejoin='round' opacity='.55'/><polyline points='"+pl+"' fill='none' stroke='#fff' stroke-width='3' stroke-linejoin='round'/>";document.body.appendChild(sv);sv.animate([{opacity:1},{opacity:.3,offset:.3},{opacity:1,offset:.5},{opacity:0}],{duration:380,fill:"forwards"});setTimeout(()=>sv.remove(),400);sfxP("pfh",x1,y1,[{transform:"translate(-50%,-50%) scale(.3)",opacity:1},{transform:"translate(-50%,-50%) scale(2.4)",opacity:0}],{duration:380})}
function proj(cls,x0,y0,x1,y1,du,trail){return new Promise(res=>{const f=sfxDiv(cls,x0,y0,"<i></i><i></i>"),dx=x1-x0,dy=y1-y0,ang=Math.atan2(dy,dx)*180/Math.PI+90;if(trail)for(let k=1;k<10;k++)setTimeout(()=>{const q=k/10;sfxP(trail,x0+dx*q+(Math.random()*14-7),y0+dy*q+(Math.random()*14-7),[{transform:"translate(-50%,-50%) scale(1.2)",opacity:1},{transform:"translate(-50%,calc(-50% - 14px)) scale(.2)",opacity:0}],{duration:450})},du*k/10);f.animate([{transform:"translate(-50%,-50%) rotate("+ang+"deg) scale(.3)"},{transform:"translate(-50%,-50%) rotate("+ang+"deg) scale(1.4)",offset:.2},{transform:"translate(calc(-50% + "+dx+"px),calc(-50% + "+dy+"px)) rotate("+ang+"deg) scale(1.6)"}],{duration:du,easing:"cubic-bezier(.5,0,.85,.7)",fill:"forwards"}).onfinish=()=>{f.remove();res()};setTimeout(()=>{f.remove();res()},du+100)})}
function burst(cls,x,y,n,r0){for(let k=0;k<n;k++){const a=Math.random()*6.28,r=r0*(.5+Math.random()*.7);sfxP(cls,x,y,[{transform:"translate(-50%,-50%) scale(1.4)",opacity:1},{transform:"translate(calc(-50% + "+Math.cos(a)*r+"px),calc(-50% + "+Math.sin(a)*r+"px)) scale(.2)",opacity:0}],{duration:520,easing:"ease-out"})}}
function fireball(x0,y0,x1,y1,du,k){return new Promise(res=>{const f=sfxDiv("pfb",x0,y0,"<em></em><i></i><i></i><i></i><b></b>"),dx=x1-x0,dy=y1-y0,ang=Math.atan2(dy,dx)*180/Math.PI-90;f.style.setProperty("--s",k||1);const n=Math.max(8,Math.round(du/45));for(let q=1;q<n;q++)setTimeout(()=>{const t=q/n,x=x0+dx*t,y=y0+dy*t;sfxP("pst sm",x+(Math.random()*10-5),y,[{transform:"translate(-50%,-50%) scale(.4)",opacity:.7},{transform:"translate(-50%,calc(-50% - 16px)) scale(1.6)",opacity:0}],{duration:650});sfxP("pem",x+(Math.random()*16-8),y+(Math.random()*16-8),[{transform:"translate(-50%,-50%) scale(1.3)",opacity:1},{transform:"translate(-50%,calc(-50% + 10px)) scale(.2)",opacity:0}],{duration:420})},du*t0(q,n));
 f.animate([{transform:"translate(-50%,-50%) rotate("+ang+"deg) scale(.2)"},{transform:"translate(calc(-50% + "+dx*.1+"px),calc(-50% + "+dy*.1+"px)) rotate("+ang+"deg) scale(1)",offset:.15},{transform:"translate(calc(-50% + "+dx+"px),calc(-50% + "+dy+"px)) rotate("+ang+"deg) scale(1.15)"}],{duration:du,easing:"cubic-bezier(.45,0,.9,.65)",fill:"forwards"}).onfinish=()=>{f.remove();res()};setTimeout(()=>{if(f.isConnected){f.remove();res()}},du+120)})}
function t0(q,n){return q/n}
function explode(x,y,k){k=k||1;sfxP("pex",x,y,[{transform:"translate(-50%,-50%) scale(.2)",opacity:1},{transform:"translate(-50%,-50%) scale("+2.8*k+")",opacity:0}],{duration:480,easing:"ease-out"});sfxP("psw",x,y,[{transform:"translate(-50%,-50%) scale(.2)",opacity:1},{transform:"translate(-50%,-50%) scale("+3.4*k+")",opacity:0}],{duration:520,easing:"ease-out"});burst("pem",x,y,Math.round(14*k),70*k);for(let q=0;q<Math.round(5*k);q++){const a=Math.random()*6.28;sfxP("pst",x+Math.cos(a)*14,y+Math.sin(a)*14,[{transform:"translate(-50%,-50%) scale(.5)",opacity:.8},{transform:"translate(calc(-50% + "+Math.cos(a)*30+"px),calc(-50% - 30px)) scale(2)",opacity:0}],{duration:900,delay:120})}
 if(k>=1){const fl=sfxDiv("pfx",0,0);fl.animate([{opacity:.55},{opacity:0}],{duration:260,fill:"forwards"});setTimeout(()=>fl.remove(),280)}}
function fxCanvas(du,step){return new Promise(res=>{const cv=document.createElement("canvas"),dpr=Math.min(2,window.devicePixelRatio||1),W=innerWidth,H=innerHeight;cv.width=W*dpr;cv.height=H*dpr;cv.className="pcv";document.body.appendChild(cv);const x=cv.getContext("2d");x.scale(dpr,dpr);let t0=null,last=0;const P=[];const f=ts=>{if(t0==null){t0=ts;last=ts}const t=(ts-t0)/1000,dt=Math.min(.05,(ts-last)/1000);last=ts;x.clearRect(0,0,W,H);step(x,t,dt,P);if(t<du/1000||P.length&&t<du/1000+1.2)requestAnimationFrame(f);else{cv.remove();res()}};requestAnimationFrame(f)})}
function fireP(x,P,dt){for(let k=P.length-1;k>=0;k--){const p=P[k];p.l+=dt;if(p.l>p.L){P.splice(k,1);continue}p.x+=p.vx*dt;p.y+=p.vy*dt;p.vx+=(Math.random()*2-1)*60*dt;p.vy-=40*dt}
 x.globalCompositeOperation="source-over";P.forEach(p=>{const q=p.l/p.L;if(q<.7)return;const a=(1-q)*.22,r=p.s*(1.2+q*1.8);x.fillStyle="rgba(60,50,45,"+a.toFixed(3)+")";x.beginPath();x.arc(p.x,p.y,r,0,6.283);x.fill()});
 x.globalCompositeOperation="lighter";P.forEach(p=>{const q=p.l/p.L;if(q>.8)return;const r=p.s*(1.15-q*.7),g=x.createRadialGradient(p.x,p.y,0,p.x,p.y,r);const c=q<.18?[255,245,200]:q<.4?[255,190,60]:q<.6?[255,120,25]:[220,55,12],a=(q<.08?q*12.5:1)*(1-q/.8)*.95;g.addColorStop(0,"rgba("+c+","+a.toFixed(3)+")");g.addColorStop(1,"rgba("+c+",0)");x.fillStyle=g;x.beginPath();x.arc(p.x,p.y,r,0,6.283);x.fill()});x.globalCompositeOperation="source-over"}
function twistP(x,P,dt,cx,by,Ht,R0,t,n){while(P.length<n){const k=Math.random();P.push({h:Math.random(),a:Math.random()*6.283,w:4+Math.random()*3,ty:k<.62?0:k<.9?1:2,s:.7+Math.random()*.7})}
 const pos=p=>{const hh=p.h,r=R0*(.22+Math.pow(hh,1.4)*.95),bend=Math.sin(hh*3+t*3.5)*R0*.3,y=by-hh*Ht;return{x:cx+bend+Math.cos(p.a)*r,y:y+Math.sin(p.a)*r*.2,z:Math.sin(p.a),r}};
 P.forEach(p=>{p.a+=p.w*dt*(1.8-p.h*.8);p.h+=dt*(p.ty==2?.5:.28);if(p.h>1){p.h=0;p.a=Math.random()*6.283}});
 const sorted=P.slice().sort((a,b)=>Math.sin(a.a)-Math.sin(b.a));x.lineCap="round";
 sorted.forEach(p=>{const q=pos(p),fade=Math.min(1,p.h*8)*Math.min(1,(1-p.h)*5);if(p.ty==0){const rr=(8+p.h*22)*p.s,g=x.createRadialGradient(q.x,q.y,0,q.x,q.y,rr),sh=q.z>0?200:120;g.addColorStop(0,"rgba("+sh+","+(sh+8)+","+(sh+20)+","+(.32*fade).toFixed(3)+")");g.addColorStop(1,"rgba("+sh+","+(sh+8)+","+(sh+20)+",0)");x.fillStyle=g;x.beginPath();x.arc(q.x,q.y,rr,0,6.283);x.fill()}
  else if(p.ty==1){const a2=p.a-.35,hh=p.h,r=q.r,bend=Math.sin(hh*3+t*3.5)*R0*.3,y=by-hh*Ht,px=cx+bend+Math.cos(a2)*r,py=y+Math.sin(a2)*r*.2;x.strokeStyle="rgba(255,255,255,"+((q.z>0?.6:.25)*fade).toFixed(2)+")";x.lineWidth=2*p.s;x.beginPath();x.moveTo(px,py);x.lineTo(q.x,q.y);x.stroke()}
  else{x.fillStyle=q.z>0?"#5e4630":"#3e2f20";x.save();x.translate(q.x,q.y);x.rotate(p.a*2);x.fillRect(-2.5*p.s,-1.5*p.s,5*p.s,3*p.s);x.restore()}});
 const g=x.createRadialGradient(cx,by,0,cx,by,R0);g.addColorStop(0,"rgba(170,150,120,.55)");g.addColorStop(1,"rgba(170,150,120,0)");x.fillStyle=g;x.beginPath();x.ellipse(cx,by,R0,R0*.3,0,0,6.283);x.fill()}
async function spellFx(i,c,t){let cd=null;try{cd=await cardOn(i,c)}catch(e){}try{await spellFx0(i,c,t)}catch(e){}try{if(cd)await cardOff(i,cd)}catch(e){}if(G&&G.dh)G.dh.delete(c)}
// Track the energy actually spent for each animation.
const paid230=new WeakMap();
function payment230(i,c,al){
 const p=G.p[i],before=p.lands.map(l=>l.t);
 if(al){payAl(p,al);if(!i)G.pp=null}
 else pay(p,costOf(c),null,c.sp&&!c.neu?c:null);
 let quakeX;
 if(c.id==="sei"){
  // Séisme spends all remaining energy before its damage resolves.
  quakeX=1+p.lands.filter(l=>!l.t).length;
  p.lands.forEach(spendEnergy)
 }
 const spent=p.lands.flatMap((l,j)=>l.t&&!before[j]?[[j,l.el]]:[]);
 const els=[...new Set(spent.map(x=>x[1]))].sort();
 return {spent,els,quakeX,ty:al&&(formSelection.get(al)||typeOf(al)||els[0])}
}
function refresh230(){
 const [me,en]=G.p;
 $("el").innerHTML=lh(en,1)+"<div class='pile dkb enemyDeck' id='enemyDeck' aria-label='Pioche adverse'><div class='stk'>"+(en.deck.length?MIR_BACK:"")+"</div><b>"+en.deck.length+"</b></div>";$("pl").innerHTML=lh(me,0)+"<div class='pile dkb' id='dkb' data-a='deckinfo'"+(G.nodk?" style='visibility:hidden'":"")+"><div class='stk'>"+(me.deck.length?playerBack(M.els):"")+"</div><b>"+me.deck.length+"</b></div>";
 settleEnergy()
}
async function charge230(i,find,receipt){
 const {spent}=receipt;
 if(!spent.length)return;
 if(motion204())energyTransfer(i,null,find,spent);
 refresh230();
 if(motion204()){const {delay,flight}=manaTiming236(spent.length-1,spent);await sleep(delay+flight)}
}
async function reveal230(i,el,face,els){
 if(!el||!els.length)return;
 const tone=spendTint[els[0]],other=spendTint[els[1]]||tone;
 const wrap=document.createElement("div");wrap.innerHTML=face;
 const next=wrap.firstElementChild;
 if(!next)return;
 next.style.maxWidth="none";next.style.minWidth="0";next.style.margin="0";
 next.style.width="100%";next.style.height="100%";
 next.style.position="absolute";next.style.inset="0";next.style.zIndex=8;
 next.style.pointerEvents="none";
 next.style.boxShadow="0 0 12px "+tone+", inset 0 0 8px "+other;
 const old=el.cloneNode(true);
 el.style.overflow="visible";el.style.background="transparent";el.style.borderColor="transparent";
 old.removeAttribute("data-k");next.removeAttribute("data-k");old.style.pointerEvents="none";
 el.replaceChildren(old,next);
 fitN();
 old.style.cssText="max-width:none;min-width:0;position:absolute;inset:0;width:100%;height:100%;margin:0";
 // The new face dissolves over the opaque original. Both sides use the same timeline.
 const timing={duration:1320,fill:"both",easing:"ease-in-out"};
 const light=document.createElement("div");
 light.style.cssText="position:absolute;inset:0;pointer-events:none;border-radius:inherit;z-index:10;opacity:0;"+
  "background:radial-gradient(ellipse at 50% 44%,#ffffffa6,transparent 71%),linear-gradient(115deg,"+tone+"80,"+other+"70);"+
  "box-shadow:-4px 0 15px "+tone+",4px 0 15px "+other;
 el.appendChild(light);
 const labels=".hd,.ty,.bx,.stats237,.title213,.kind213,.mana213,.disc213,.note213";
 try{
  if(motion204()&&next.animate){
   light.animate([{opacity:0},{opacity:1,offset:.5},{opacity:0}],timing);
   for(const node of old.querySelectorAll(labels))
    node.animate([{opacity:1},{opacity:0,offset:.45},{opacity:0}],timing);
   for(const node of next.querySelectorAll(labels))
    node.animate([{opacity:0},{opacity:0,offset:.52},{opacity:1}],timing);
   await next.animate([{opacity:0},{opacity:1}],timing).finished
  }
 }finally{
  light.remove();old.remove()
 }
 if(motion204())await sleep(250)
}
// Render the board face without summoning, drawing or running effects early.
function arrivalFace255(i,m){
 const face={...m,fx:null};
 arrivalCharge255(face);
 return cardH(face,(i?"e":"b")+m.id,"","")
}
// Attend l’illustration de la forme, pour ne jamais dévoiler une carte vide.
function artReady(src){
 if(!src||typeof Image!=="function")return Promise.resolve();
 const img=new Image();img.src=src;
 return Promise.race([img.decode?.().catch(()=>{}),sleep(2500)])
}
async function place230(i,ix){
 const g=G,p=g.p[i],c=p.hand[ix];
 if(!c?.neu||c.sp||!motion204()||!document.body.animate)return play(i,ix);
 if((!i&&!lessonCard(ix))||!canPayC(p,c)||p.board.length>=5)return false;
 const al=(!i&&g.pp)||autoFormPayment(p,c),t=affordableForm(p,c,al);
 if(!t)return false;
 const row=$(i?"eb":"pb"),hand=i?$("eh"):document.querySelector('#hand .c[data-k="h'+ix+'"]');
 const box=hand?.getBoundingClientRect(),busy=g.busy;
 const m=morphC(c,t,al),key=(i?"e":"b")+m.id;
 const find=()=>row.querySelector('[data-k="'+key+'"]');
 // Use the hand face until the energy reaches this neutral creature.
 const stage=cardH(mini(c),key,"",boardCost252(costOf(c)));
 const ready=artReady(cardH({...m,fx:null},key,"","").match(/src='(art\/[^']+)'/)?.[1]);
 g.busy=true;
 const active=()=>G===g&&!g.over&&p.hand[ix]===c;
 try{
  g.stage230={i,stage};
  row.insertAdjacentHTML("beforeend",stage);
  if(!i){(g.dh=g.dh||new Set()).add(c);if(hand)hand.style.visibility="hidden"}
  if(box)flyIn(find(),{x:box.left+box.width/2,y:box.top+box.height/2,w:box.width});
  await sleep(400);
  if(!active())return false;
  const receipt=payment230(i,c,al);
  m.fx=null;
  try{
   await charge230(i,find,receipt);
   await ready;
   if(active()&&motion204()&&receipt.spent.length){
    const face=arrivalFace255(i,m);
    await reveal230(i,find(),face,m.els);
    if(active())g.stage230.stage=face
   }
  }catch(err){console.warn("Animation de la créature",err)}
  if(!active())return false;
  p.hand.splice(ix,1);summon(i,m,true);return true
 }finally{
  delete g.stage230;g.busy=busy;g.dh?.delete(c);find()?.remove();
  if(hand&&!i)hand.style.visibility=""
 }
}
function spellName230(c,q){
 if(c.id==="sag")return PNM[q.els.join("+")]||"Parchemin";
 return c.mo&&q.ty?moName(c.id,q.ty):c.name
}
function spellView254(c,q){
 const els=c.mo&&q.ty?TYP[q.ty].els:q.els,view={...mini(c),name:spellName230(c,q),neu:false,els,el:els[0]};
 if(c.id==="tmp"&&q.ty==="eau"){
  const form=cardById("fm:tmp:eau");
  view.sx=form.short;view.ico=form.ico
 }
 return view
}
async function spellCharge230(i,c,el){
 const g=G,p=g.p[i];
 if(!p.hand.includes(c)||g.over)return;
 const q=payment230(i,c,c.mo?(!i&&g.pp)||autoFormPayment(p,c):null);
 paid230.set(c,q);
 if(!q.spent.length)return;
 const art232=ART[slug(spellName230(c,q))];
 const ready=artReady(art232&&"art/"+art232);
 await charge230(i,()=>el.isConnected?el:null,q);
 if(c.neu)await ready;
 if(G!==g||g.over)return;
 // Only neutral cards change their face after payment.
 if(!c.neu){
  const {pure,orbit,lapMs}=manaTiming236(q.spent.length-1,q.spent);
  if(motion204())await sleep(pure?1140:orbit+lapMs*1.2);
  return
 }
 const view=spellView254(c,q);
 const cost=c.mo&&q.ty?fmCost("fm:"+c.id+":"+q.ty):printedCost(c);
 await reveal230(i,el,cardH(view,"fx","sp",cost),q.els)
}
async function cardOn(i,c){if(!document.body.animate||(c.neu&&!motion204()))return null;const bd=$("board");if(!bd)return null;const B=bd.getBoundingClientRect(),p=G.p[i],ix=p.hand.indexOf(c),he=i==0&&ix>=0?document.querySelector('#hand .c[data-k="h'+ix+'"]'):null;let el;
 if(he){el=he.cloneNode(true);he.style.visibility="hidden";(G.dh=G.dh||new Set()).add(c)}else{const w=document.createElement("div");w.innerHTML=cardH({...mini(c),els:c.els||(c.el?[c.el]:[]),ico:c.ico},"fx",c.sp?"sp":"",boardCost252(costOf(c)));el=w.firstChild}
 const s0=he?he.getBoundingClientRect():(()=>{const r=$("eh").getBoundingClientRect();return{left:r.left+r.width/2-35,top:r.bottom,width:70,height:98}})(),W=s0.width,Hh=s0.height,tx=B.left+B.width*.2-W/2,ty=B.top+B.height/2-Hh/2;
 const d=document.createElement("div");d.className="cfly";d.style.cssText="position:fixed;left:"+s0.left+"px;top:"+s0.top+"px;width:"+W+"px;height:"+Hh+"px;z-index:120;pointer-events:none";el.style.margin="0";el.style.width="100%";el.style.height="100%";d.appendChild(el);document.body.appendChild(d);
 await d.animate([{transform:"translate(0,0) scale(1)"},{transform:"translate("+(tx-s0.left)+"px,"+(ty-s0.top)+"px) scale(1.35)"}],{duration:380,easing:"cubic-bezier(.2,.8,.3,1)",fill:"forwards"}).finished;
 if(motion204()){try{await spellCharge230(i,c,el)}catch(err){console.warn("Animation du sort",err)}}else await d.animate([{filter:"brightness(1)"},{filter:"brightness(1.6) drop-shadow(0 0 14px #ffd54a)"},{filter:"brightness(1) drop-shadow(0 0 8px #ffd54a)"}],{duration:420,fill:"forwards"}).finished;d._t=[tx-s0.left,ty-s0.top];return d}
async function cardOff(i,d){const r=d.getBoundingClientRect(),pe=i==0?document.querySelector("#piles .dp"):$("eh"),q=pe?pe.getBoundingClientRect():{left:innerWidth-40,top:innerHeight-60,width:30,height:30},dx=q.left+q.width/2-(r.left+r.width/2),dy=q.top+q.height/2-(r.top+r.height/2),[a,b]=d._t;
 await d.animate([{transform:"translate("+a+"px,"+b+"px) scale(1.35)",opacity:1},{transform:"translate("+(a+dx)+"px,"+(b+dy)+"px) scale(.3) rotate(25deg)",opacity:.2}],{duration:450,easing:"ease-in",fill:"forwards"}).finished;d.remove()}
async function spellFx0(i,c,t){try{if(!SFX[c.id]||!document.body.animate)return;const g=G,src=rc($(i?"eh":"ph")),bd=$("board"),rowO=$(i?"pb":"eb");if(bd&&bd.classList)bd.classList.add("cfx");
 if(c.id=="bdf"){const tg=sfxEl(i,t);if(!tg)return;const d=rc(tg);await fireball(src.x,src.y,d.x,d.y,700,1.25);explode(d.x,d.y,1.2);shake(tg,1.8,340);shake(bd,1,300);await sleep(300)}
 else if(c.id=="ebo"){const tg=sfxEl(i,t);if(!tg)return;const d=rc(tg);for(let k=0;k<4;k++){const big=k==3,sz=big?70:34+Math.random()*14,ox=big?0:(Math.random()*2-1)*d.w*.35,dl=k*170,fall=big?520:380;
  const sh=sfxDiv("pshd",d.x+ox,d.y+d.h*.3);sh.style.width=sz+"px";sh.style.height=sz*.35+"px";sh.animate([{transform:"translate(-50%,-50%) scale(.2)",opacity:0},{transform:"translate(-50%,-50%) scale(1)",opacity:.6}],{duration:fall,delay:dl,fill:"forwards"});setTimeout(()=>sh.remove(),dl+fall+30);
  const rk=sfxDiv("prk",d.x+ox,d.y,ROCK());rk.style.width=sz+"px";rk.style.height=sz*.9+"px";rk.style.opacity=0;const st=-(d.y+80),rot=Math.random()*200-100;
  setTimeout(()=>{rk.style.opacity=1;rk.animate([{transform:"translate(-50%,"+st+"px) rotate(0) scale(.7)"},{transform:"translate(-50%,-50%) rotate("+rot+"deg) scale(1)"}],{duration:fall,easing:"cubic-bezier(.5,0,1,.6)",fill:"forwards"}).onfinish=()=>{shake(tg,big?2.2:1.2,big?380:200);shake(bd,big?1.6:.6,big?340:180);burst("prk2",d.x+ox,d.y+d.h*.2,big?14:6,big?70:40);const du=sfxDiv("pdu",d.x+ox,d.y+d.h*.25);du.animate([{transform:"translate(-50%,-50%) scale(.3)",opacity:.9},{transform:"translate(-50%,-50%) scale("+(big?3.2:2)+")",opacity:0}],{duration:600,fill:"forwards"});setTimeout(()=>du.remove(),620);rk.animate([{transform:"translate(-50%,-50%) rotate("+rot+"deg) scale(1)",opacity:1},{transform:"translate(-50%,-40%) rotate("+rot+"deg) scale(.9,.8)",opacity:0}],{duration:450,delay:big?250:120,fill:"forwards"});setTimeout(()=>rk.remove(),800)}},dl)}await sleep(1350)}
 else if(c.id=="tsu"){const ro=rc(rowO),Hh=ro.h+100,wv=sfxDiv("pwv",0,0,WAVE);wv.style.height=Hh+"px";wv.style.width=innerWidth+"px";if(i)wv.classList.add("dn");const Y0=i?src.y:src.y-Hh,Y1=i?ro.b+30-Hh:ro.t-30,Y2=Y1+(i?70:-70);
  await wa(wv,[{transform:"translateY("+Y0+"px) scaleY(.15)",opacity:.2},{transform:"translateY("+((Y0+Y1)/2)+"px) scaleY(.8)",opacity:1,offset:.4},{transform:"translateY("+Y1+"px) scaleY(1)",opacity:1,offset:.78},{transform:"translateY("+Y2+"px) scaleY(.7)",opacity:0}],{duration:1150,easing:"ease-in-out",fill:"forwards"});
  wv.remove();rowO.querySelectorAll(".c").forEach(e=>shake(e,1.4,320));for(let k=0;k<22;k++){const x=ro.x+(Math.random()*2-1)*ro.w*.55,y=i?ro.b:ro.t,up=i?1:-1;sfxP("pwd",x,y,[{transform:"translate(-50%,-50%) scale(1.3)",opacity:1},{transform:"translate(calc(-50% + "+(Math.random()*40-20)+"px),calc(-50% + "+up*(20+Math.random()*50)+"px)) scale(.3)",opacity:0}],{duration:600,easing:"ease-out"})}shake(bd,.8,260);for(let k=0;k<14;k++){const x=ro.x+(Math.random()*2-1)*ro.w*.5,b=sfxDiv("pbu",x,ro.y);const sz=8+Math.random()*12;b.style.width=b.style.height=sz+"px";b.animate([{transform:"translate(-50%,-50%) scale(.4)",opacity:1},{transform:"translate(-50%,calc(-50% - "+(30+Math.random()*40)+"px)) scale(1.3)",opacity:0}],{duration:600,fill:"forwards"});setTimeout(()=>b.remove(),620)}await sleep(200)}
 else if(c.id=="cyc"){const ro=rc(rowO),tn=sfxDiv("ptint wd",0,0);tn.animate([{opacity:0},{opacity:1,offset:.2},{opacity:1,offset:.8},{opacity:0}],{duration:2300,fill:"forwards"});setTimeout(()=>tn.remove(),2320);const up=i?1:-1,els=[...rowO.querySelectorAll(".c")];
  setTimeout(()=>els.forEach((e,k)=>{const r=rc(e),dx=ro.x-r.x;e.style.zIndex=50;e.animate([{transform:"none"},{transform:"translate("+dx*.7+"px,"+(-r.h*.15)+"px) rotate(180deg) scale(.85)",offset:.3},{transform:"translate("+(dx*.7-40)+"px,"+(-r.h*.4)+"px) rotate(400deg) scale(.7)",offset:.5},{transform:"translate("+(dx*.7+40)+"px,"+(-r.h*.65)+"px) rotate(620deg) scale(.55)",offset:.7},{transform:"translate("+dx+"px,"+(up*innerHeight*.65)+"px) rotate(1000deg) scale(.15)",opacity:0}],{duration:1400,delay:k*90,easing:"ease-in",fill:"forwards"})}),550);
  await fxCanvas(2200,(x,t,dt,P)=>{const sc=Math.min(1,t/.4)*(t>1.9?Math.max(0,1-(t-1.9)/.3):1);if(sc>0)twistP(x,P,dt,ro.x+Math.sin(t*3)*10,ro.b+ro.h*.25,ro.h*2.4*sc,ro.w*.45*sc,t,480)})}
 else{const id=c.id,ownRow=$(i?"eb":"pb"),own=rowEls(ownRow),foe=rowEls(rowO),tg=t?sfxEl(i,t):null,foeH=$(i?"ph":"eh"),meH=$(i?"eh":"ph");
  if(id=="fou"&&tg){aura([tg],"#ff7a1a","pem",1000);shake(tg,.8,300);await sleep(900)}
  else if(id=="car"&&tg){aura([tg],"#a38a66","prk2",1000);await sleep(900)}
  else if(id=="mur"||id=="tem"){aura(own,id=="mur"?"#a38a66":"#e0c27a",id=="mur"?"prk2":"psd",1000);await sleep(950)}
  else if(id=="sou"||id=="ren"){aura(own.concat([meH]),id=="sou"?"#4fb3ff":"#5fd36a",id=="sou"?"pbu":"plf",1000);await sleep(950)}
  else if(id=="svf"||id=="sve"||id=="svt"||id=="sva"||id=="cri"||id=="sag"||id=="pro"){const col=paid230.get(c)?.els.length?spendTint[paid230.get(c).els[0]]:{svf:"#ff7a1a",sve:"#4fb3ff",svt:"#8fbf4a",sva:"#dff3ff"}[id]||"#c08cff";aura([meH],col,{svf:"pem",sve:"pbu",svt:"plf",sva:"pwd"}[id]||"psp",900);await sleep(800)}
  else if(id=="nue"){const ro=rc(rowO),tn=sfxDiv("ptint",0,0);tn.animate([{opacity:0},{opacity:1,offset:.2},{opacity:1,offset:.8},{opacity:0}],{duration:1500,fill:"forwards"});setTimeout(()=>tn.remove(),1520);const tg2=foe.length?foe:[rowO];const ps=[];tg2.forEach((e,k)=>{const d=rc(e);for(let q=0;q<2;q++){const x1=d.x+(q?-1:1)*d.w*.18,y1=d.y+(q?.12:-.1)*d.h;ps.push(sleep(k*140+q*260).then(()=>fireball(x1-140,-40,x1,y1,480,.6)).then(()=>{explode(x1,y1,.55);shake(e,1.3,240);shake(bd,.5,160)}))}});await Promise.all(ps);await sleep(250)}
  else if(id=="nue"||id=="plu"){const ro=rc(rowO);for(let k=0;k<26;k++){const x=ro.x+(Math.random()*2-1)*ro.w*.55,y1=ro.y+(Math.random()*2-1)*ro.h*.3;sfxP(id=="nue"?"pem":"prn",x,y1,[{transform:"translate(-50%,"+(-(y1+40))+"px)",opacity:1},{transform:"translate(-50%,-50%)",opacity:1,offset:.9},{transform:"translate(-50%,-50%) scale(1.8)",opacity:0}],{duration:520,delay:k*35,easing:"ease-in"})}await sleep(800);foe.forEach(e=>shake(e,1,260));if(id=="plu")aura(own,"#5fd36a","plf",800);await sleep(id=="plu"?500:200)}
  else if(id=="inc"){const em=foe.map(e=>rc(e)),tn=sfxDiv("ptint",0,0);tn.style.opacity=.5;tn.animate([{opacity:0},{opacity:.6,offset:.2},{opacity:.6,offset:.8},{opacity:0}],{duration:1900,fill:"forwards"});setTimeout(()=>tn.remove(),1920);foe.forEach(e=>e.animate([{filter:"none"},{filter:"brightness(1.2) sepia(.5) saturate(2.2) hue-rotate(-18deg)",offset:.3},{filter:"brightness(1.15) sepia(.4) saturate(2)",offset:.75},{filter:"none"}],{duration:1900}));
  await fxCanvas(1700,(x,t,dt,P)=>{const on=t<1.4?Math.min(1,t/.3):0;em.forEach(r=>{const n=on*150*dt*(r.w/60);for(let k=0;k<n;k++)P.push({x:r.x+(Math.random()*2-1)*r.w*.45,y:r.b-6-Math.random()*r.h*.15,vx:(Math.random()*2-1)*12,vy:-(95+Math.random()*110),l:0,L:.6+Math.random()*.45,s:13+Math.random()*10})});fireP(x,P,dt)});
  const ro=rc(rowO),h=rc(foeH);await fireball(ro.x,ro.y,h.x,h.y,420,.8);explode(h.x,h.y,.6);shake(foeH,1.2,300);await sleep(250)}
  else if(id=="sei"){const ro=rc(rowO),gy=i?ro.t:ro.b,cards=foe.map(e=>({e,r:rc(e)}));const kf=[{transform:"none"}];for(let k=0;k<12;k++){const a=(1-k/12)*4;kf.push({transform:"translate("+((k%2?1:-1)*a).toFixed(1)+"px,"+((k%3-1)*a*.5).toFixed(1)+"px)"})}kf.push({transform:"none"});document.body.animate(kf,{duration:1600});
  cards.forEach(({e,r})=>{const dl=Math.abs(r.x-ro.x)/ro.w*500;e.style.zIndex=50;e.animate([{transform:"none"},{transform:"translateY("+(i?14:-14)+"px) rotate("+(r.x<ro.x?-4:4)+"deg)",offset:.25},{transform:"translateY("+(i?-3:3)+"px)",offset:.5},{transform:"translateY("+(i?6:-6)+"px) rotate("+(r.x<ro.x?2:-2)+"deg)",offset:.7},{transform:"none"}],{duration:900,delay:250+dl,easing:"ease-out"})});setTimeout(()=>shake(foeH,1.6,500),600);
  await fxCanvas(1700,(x,t,dt,P)=>{const R=Math.min(1,t/1.1)*ro.w*.75,a=Math.max(0,1-t/1.3);if(a>0){x.strokeStyle="rgba(205,170,120,"+(a*.8).toFixed(2)+")";x.lineWidth=6*a+1;x.beginPath();x.ellipse(ro.x,gy,R,R*.18,0,0,6.283);x.stroke();x.strokeStyle="rgba(90,60,30,"+(a*.6).toFixed(2)+")";x.lineWidth=3;x.beginPath();x.ellipse(ro.x,gy,R*.8,R*.14,0,0,6.283);x.stroke()}
   cards.forEach(c=>{const hit=Math.abs(c.r.x-ro.x)/ro.w*.5+.25;if(!c.done&&t>hit){c.done=1;for(let k=0;k<26;k++)P.push({x:c.r.x+(Math.random()*2-1)*c.r.w*.5,y:gy,vx:(Math.random()*2-1)*70,vy:-(40+Math.random()*90)*(i?-1:1),l:0,L:.7+Math.random()*.6,s:8+Math.random()*10,d:1});for(let k=0;k<8;k++)P.push({x:c.r.x+(Math.random()*2-1)*c.r.w*.4,y:gy,vx:(Math.random()*2-1)*90,vy:-(120+Math.random()*120)*(i?-1:1),l:0,L:.9,s:3+Math.random()*3,rk:1})}});
   for(let k=P.length-1;k>=0;k--){const p=P[k];p.l+=dt;if(p.l>p.L){P.splice(k,1);continue}p.x+=p.vx*dt;p.y+=p.vy*dt;if(p.rk)p.vy+=(i?-1:1)*520*dt;else{p.vx*=.97;p.vy*=.95}const q=p.l/p.L;if(p.rk){x.fillStyle="#6b5238";x.fillRect(p.x-p.s/2,p.y-p.s/2,p.s,p.s*.8)}else{x.fillStyle="rgba(185,160,125,"+((1-q)*.55).toFixed(3)+")";x.beginPath();x.arc(p.x,p.y,p.s*(1+q*1.6),0,6.283);x.fill()}}});await sleep(100)}
  else if(id=="cou"){const ro=rc(rowO);for(let k=0;k<12;k++){const y=ro.y+(Math.random()*2-1)*ro.h*.5;sfxP("pwl",-60,y,[{transform:"translateX(0)",opacity:0},{transform:"translateX("+innerWidth*.5+"px)",opacity:1,offset:.5},{transform:"translateX("+(innerWidth+60)+"px)",opacity:0}],{duration:600,delay:k*50,easing:"ease-in-out"})}foe.forEach(e=>e.animate([{transform:"none"},{transform:"skewX(-6deg) translateX(4px)"},{transform:"none"}],{duration:500,delay:200}));await sleep(700);foe.forEach(e=>shake(e,1,260));await sleep(300)}
  else if(id=="bou"&&tg){const r=rc(tg);for(let k=0;k<10;k++){const y=r.y+(Math.random()*2-1)*r.h*.5;sfxP("pwl",r.x-120,y,[{transform:"translateX(0)",opacity:0},{transform:"translateX(120px)",opacity:1,offset:.5},{transform:"translateX(240px)",opacity:0}],{duration:450,delay:k*40})}await sleep(300);tg.style.zIndex=50;await wa(tg,[{transform:"none"},{transform:"translate(20px,"+(i?20:-20)+"px) rotate(20deg)",offset:.3},{transform:"translate(80px,"+(i?1:-1)*innerHeight*.5+"px) rotate(400deg) scale(.3)",opacity:0}],{duration:700,easing:"ease-in",fill:"forwards"})}
  else if(id=="mar"&&tg){const d=rc(tg),sz=Math.max(d.w,d.h)*1.05,ms=rc(meH);for(let k=0;k<3;k++){const st=sleep(k*90).then(()=>proj("pdr",ms.x+(k-1)*20,ms.y,d.x,d.y,420))}await sleep(470);const wp=sfxDiv("pwp",d.x,d.y,SPIRAL());wp.style.width=wp.style.height=sz+"px";wp.animate([{transform:"translate(-50%,-50%) scale(.1) rotate(0)",opacity:0},{transform:"translate(-50%,-50%) scale(1) rotate(-540deg)",opacity:1,offset:.35},{transform:"translate(-50%,-50%) scale(.95) rotate(-1260deg)",opacity:1,offset:.8},{transform:"translate(-50%,-50%) scale(.2) rotate(-1700deg)",opacity:0}],{duration:1500,easing:"linear",fill:"forwards"});setTimeout(()=>wp.remove(),1520);
  tg.style.zIndex=50;tg.animate([{transform:"none"},{transform:"rotate(-200deg) scale(.85)",offset:.3},{transform:"rotate(-560deg) scale(.7)",offset:.65},{transform:"rotate(-720deg) scale(.85)",offset:.85},{transform:"rotate(-720deg)"}],{duration:1450,easing:"ease-in-out"});for(let k=0;k<16;k++)sfxP("pbu",d.x+(Math.random()*2-1)*sz*.35,d.y+(Math.random()*2-1)*sz*.35,[{transform:"translate(-50%,-50%) scale(.3)",opacity:0},{transform:"translate(-50%,-50%) scale(1)",opacity:1,offset:.3},{transform:"translate(-50%,calc(-50% - 30px)) scale(1.4)",opacity:0}],{duration:700,delay:200+k*60},10+Math.random()*8);await sleep(1350);shake(tg,1.2,260)}
  else if(id=="ven"&&tg){const d=rc(tg),m=rc(meH),hit={v:0};await fxCanvas(1500,(x,t,dt,P)=>{const q=Math.min(1,t/1.05),e=q<.5?2*q*q:1-Math.pow(-2*q+2,2)/2,cx=m.x+(d.x-m.x)*e+Math.sin(t*7)*14,by=m.y+(d.y-m.y)*e+d.h*.35,sc=Math.min(1,t/.25)*(t>1.25?Math.max(0,1-(t-1.25)/.25):1);if(q>=1&&!hit.v){hit.v=1;tg.style.zIndex=50;tg.animate([{transform:"none"},{transform:"translateY(-26px) rotate(200deg) scale(.9)",offset:.5},{transform:"translateY(-6px) rotate(360deg)",offset:.85},{transform:"none"}],{duration:700,easing:"ease-in-out"});shake(bd,1,300)}if(sc>0)twistP(x,P,dt,cx,by,d.h*1.7*sc,d.w*.6*sc,t,260)})}
  else if(id=="gel"){foe.forEach((e,k)=>{const r=rc(e),o=sfxDiv("pic",r.x,r.y);o.style.width=r.w+6+"px";o.style.height=r.h+6+"px";o.animate([{transform:"translate(-50%,-50%) scale(.6)",opacity:0},{transform:"translate(-50%,-50%) scale(1)",opacity:1,offset:.35},{opacity:1,offset:.8},{transform:"translate(-50%,-50%) scale(1)",opacity:0}],{duration:1100,delay:k*80,fill:"forwards"});setTimeout(()=>o.remove(),1250);burst("pwd",r.x,r.y,8,45)});await sleep(1100)}
  else if(id=="bro"){[...own,...foe].forEach((e,k)=>{const r=rc(e);for(let q=0;q<3;q++)sfxP("pst",r.x+(q-1)*14,r.y,[{transform:"translate(-50%,-50%) scale(.3)",opacity:0},{transform:"translate(-50%,-60%) scale(1.4)",opacity:.9,offset:.4},{transform:"translate(-50%,-110%) scale(2)",opacity:0}],{duration:1000,delay:k*50+q*80})});await sleep(700);[...own,...foe].forEach(e=>shake(e,.8,260));await sleep(300)}
  else if((id=="eru")&&tg){const d=rc(tg);await proj("pfl big mg",src.x,src.y,d.x,d.y,550,"pem");burst("pem",d.x,d.y,12,60);burst("prk2",d.x,d.y,6,50);shake(tg,1.8,320);shake(bd,1.2,300);await sleep(250);const h=rc(foeH);await proj("pfl mg",d.x,d.y,h.x,h.y,300,"pem");shake(foeH,1.4,300);await sleep(200)}
  else if(id=="ecl"&&tg){const d=rc(tg);bolt(d.x+(Math.random()*40-20),0,d.x,d.y);shake(tg,1.8,300);shake(bd,1,260);await sleep(450);aura(own,"#ffe14d","pwd",700);await sleep(500)}
  else if(id=="tmp"){foe.forEach((e,k)=>setTimeout(()=>{const d=rc(e);bolt(d.x+(Math.random()*40-20),0,d.x,d.y);shake(e,1.8,300);shake(bd,.8,200)},k*220));await sleep(foe.length*220+450)}
 }
 if(bd&&bd.classList)setTimeout(()=>bd.classList.remove("cfx"),400);if(G!==g)return}catch(e){}}
function tornado(a,tg,D,paired=false){return new Promise(res=>{try{const r1=a.getBoundingClientRect(),r2=tg.getBoundingClientRect(),w=66,h=92,x0=r1.x+r1.width/2-w/2,y0=r1.y+r1.height/2-h/2,dx=r2.x+r2.width/2-w/2-x0,dy=r2.y+r2.height/2-h/2-y0,t=document.createElement("div");t.className="tnd";t.style.left=x0+"px";t.style.top=y0+"px";let q="";for(let k=0;k<9;k++){const ww=64-k*6.2;q+="<i style='width:"+ww+"px;margin-left:"+(-ww/2)+"px;top:"+(k*9.5)+"px;animation-delay:-"+(k*.07)+"s'></i>"}t.innerHTML=q+"<b></b><b></b><b></b>";document.body.appendChild(t);const dur=D(720);t.animate([{transform:"translate(0,0) scale(.3)",opacity:0},{transform:"translate("+dx*.12+"px,"+dy*.12+"px) scale(1)",opacity:1,offset:.2},{transform:"translate("+(dx*.45+14)+"px,"+dy*.45+"px) scale(1.05) rotate(6deg)",offset:.5},{transform:"translate("+(dx*.8-12)+"px,"+dy*.8+"px) scale(1.15) rotate(-6deg)",opacity:1,offset:.82},{transform:"translate("+dx+"px,"+dy+"px) scale(1.5)",opacity:0}],{duration:dur,easing:"ease-in-out",fill:"forwards"});if(!paired)setTimeout(()=>{if(tg.animate)tg.animate([{transform:"none"},{transform:"rotate(-7deg) translateX(-4px)"},{transform:"rotate(6deg) translateX(4px)"},{transform:"none"}],{duration:300})},dur*.8);setTimeout(()=>{t.remove()},dur+40);setTimeout(res,dur*.62)}catch(e){res()}})}
function fxGeo(a,tg){const r1=a.getBoundingClientRect(),r2=tg.getBoundingClientRect(),x0=r1.x+r1.width/2,y0=r1.y+r1.height/2;return{x0,y0,dx:r2.x+r2.width/2-x0,dy:r2.y+r2.height/2-y0}}
function flame(a,tg,D){return new Promise(res=>{try{const{x0,y0,dx,dy}=fxGeo(a,tg),ang=Math.atan2(dy,dx)*180/Math.PI+90,dur=D(560),f=document.createElement("div");f.className="pfl";f.style.left=x0+"px";f.style.top=y0+"px";f.innerHTML="<i></i><i></i>";document.body.appendChild(f);f.animate([{transform:"translate(-50%,-50%) rotate("+ang+"deg) scale(.2)",opacity:0},{transform:"translate(-50%,-50%) rotate("+ang+"deg) scale(1)",opacity:1,offset:.25},{transform:"translate(calc(-50% + "+dx*.4+"px),calc(-50% + "+dy*.4+"px)) rotate("+ang+"deg) scale(1.05)",offset:.5},{transform:"translate(calc(-50% + "+dx+"px),calc(-50% + "+dy+"px)) rotate("+ang+"deg) scale(1.3)",opacity:1,offset:.9},{transform:"translate(calc(-50% + "+dx+"px),calc(-50% + "+dy+"px)) rotate("+ang+"deg) scale(2.2)",opacity:0}],{duration:dur,easing:"cubic-bezier(.5,0,.8,.6)",fill:"forwards"});
for(let k=1;k<9;k++)setTimeout(()=>{const t=k/9,e=document.createElement("b");e.className="pem";const q=t<.25?0:(t-.25)/.65,ox=dx*(q<.5?q*.8:.4+(q-.5)*1.2),oy=dy*(q<.5?q*.8:.4+(q-.5)*1.2);e.style.left=(x0+ox+(Math.random()*14-7))+"px";e.style.top=(y0+oy+(Math.random()*14-7))+"px";document.body.appendChild(e);e.animate([{transform:"translate(-50%,-50%) scale(1)",opacity:1},{transform:"translate(-50%,calc(-50% - 14px)) scale(.2)",opacity:0}],{duration:D(420),fill:"forwards"});setTimeout(()=>e.remove(),D(460))},dur*k/9);
setTimeout(()=>{if(tg.animate)tg.animate([{filter:"none"},{filter:"brightness(1.6) sepia(1) saturate(4) hue-rotate(-20deg)"},{filter:"none"}],{duration:380})},dur*.85);setTimeout(()=>f.remove(),dur+40);setTimeout(res,dur*.62)}catch(e){res()}})}
function bubbles(a,tg,D){return new Promise(res=>{try{const{x0,y0,dx,dy}=fxGeo(a,tg),dur=D(720),n=13;for(let k=0;k<n;k++){const b=document.createElement("b"),sz=12+Math.random()*14,dl=k*D(40),wv=(Math.random()*2-1)*26,ex=(Math.random()*2-1)*18,ey=(Math.random()*2-1)*14;b.className="pbu";b.style.width=b.style.height=sz+"px";b.style.left=(x0+(Math.random()*20-10))+"px";b.style.top=y0+"px";b.style.opacity=0;document.body.appendChild(b);const d2=dur-dl;setTimeout(()=>{b.style.opacity="";b.animate([{transform:"translate(-50%,-50%) scale(.3)"},{transform:"translate(calc(-50% + "+(dx*.33+wv)+"px),calc(-50% + "+dy*.33+"px)) scale(1)",offset:.33},{transform:"translate(calc(-50% + "+(dx*.66-wv)+"px),calc(-50% + "+dy*.66+"px)) scale(1.05)",offset:.66},{transform:"translate(calc(-50% + "+(dx+ex)+"px),calc(-50% + "+(dy+ey)+"px)) scale(1.1)",opacity:1,offset:.88},{transform:"translate(calc(-50% + "+(dx+ex)+"px),calc(-50% + "+(dy+ey)+"px)) scale(1.9)",opacity:0}],{duration:d2,easing:"ease-in-out",fill:"forwards"});setTimeout(()=>b.remove(),d2+40)},dl)}
setTimeout(()=>{if(tg.animate)tg.animate([{transform:"none",filter:"none"},{transform:"translateY(-3px)",filter:"brightness(1.3) hue-rotate(160deg) saturate(1.6)"},{transform:"translateY(2px)"},{transform:"none",filter:"none"}],{duration:420})},dur*.8);setTimeout(res,dur*.62)}catch(e){res()}})}
const HAP=(()=>{let L=null;const tick=()=>{if(!L){const i=document.createElement("input");i.type="checkbox";i.setAttribute("switch","");i.id="hapx";L=document.createElement("label");L.htmlFor="hapx";L.setAttribute("aria-hidden","true");L.style.cssText="position:fixed;left:-200px;top:0;width:1px;height:1px;opacity:0;pointer-events:none";L.appendChild(i);document.body.appendChild(L)}L.click()};return n=>{if(!feedback.haptic||document.hidden)return;try{n=n||1;if(navigator.vibrate){navigator.vibrate(n>1?[12,35,16]:9);return}tick();if(n>1)setTimeout(tick,90)}catch(e){}}})();
function lring(el){try{if(!el||!el.getBoundingClientRect||!document.body.appendChild)return;const rc=el.getBoundingClientRect();if(!rc.width)return;const d=document.createElement("div");d.className="lring";d.style.cssText="left:"+rc.x+"px;top:"+rc.y+"px;width:"+rc.width+"px;height:"+rc.height+"px";document.body.appendChild(d);d.onanimationend=()=>d.remove();setTimeout(()=>d.remove(),2500)}catch(e){}}
function hurtV(){try{if(!document.body.appendChild)return;const o=document.getElementById("hurtv");if(o)o.remove();const d=document.createElement("div");d.id="hurtv";document.body.appendChild(d);d.onanimationend=()=>d.remove();setTimeout(()=>d.remove(),2500)}catch(e){}}
function impact(tg,kill,hero){cue("hit");try{const m=kill?1.8:1;if(tg&&tg.animate)tg.animate([{transform:"none"},{transform:"translate("+(-6*m)+"px,"+(hero?-3:3)*m+"px) scale("+(kill?.9:.97)+")",filter:"brightness(2.2)"},{transform:"translate("+(5*m)+"px,0)"},{transform:"translate("+(-2*m)+"px,0)"},{transform:"none"}],{duration:kill?320:260});const b=$("board");if(b&&b.animate&&(kill||hero))b.animate([{transform:"none"},{transform:"translate("+(-4*m)+"px,"+(2*m)+"px)"},{transform:"translate("+(4*m)+"px,"+(-2*m)+"px)"},{transform:"translate("+(-2*m)+"px,"+m+"px)"},{transform:"none"}],{duration:kill?340:240});HAP(kill?2:1)}catch(e){}}
function aiBlocks(A){const en=G.p[1],pairs=A.map(a=>({a,bs:[]}));if(G.intro||G.bs1){const bl=en.board.filter(canBlk);pairs.forEach((p,k)=>{if(bl[k])p.bs=[bl[k]]});return pairs}const ord=[...pairs].sort((x,y)=>(y.a.a+y.a.h)-(x.a.a+x.a.h));let ub=0,later=A.reduce((u,a)=>u+a.a,0);
 for(const pr of ord){later-=pr.a.a;if(pr.a.ab=="cam"){ub+=pr.a.a;continue}const lethal=ub+pr.a.a+later>=en.hp,bl=aiBlock(pr.a,"hero",lethal);if(bl){bl.bk=true;pr.bs=[bl]}else ub+=pr.a.a}
 for(const pr of ord){if(pr.bs.length||pr.a.ab=="cam")continue;const a=pr.a,c=en.board.filter(b=>canBlkA(b,a));if(a.a+a.h<6||c.length<2)continue;let best=null;
  for(let x=0;x<c.length;x++)for(let y=x+1;y<c.length;y++){const b1=c[x],b2=c[y];if(dmg(b1,a)+dmg(b2,a)<a.h)continue;const lost=[b1,b2].filter(b=>dmg(a,b)>=b.h).sort((p,q)=>(p.a+p.h)-(q.a+q.h)),v=lost.length?lost[0].a+lost[0].h:0;if(v<a.a+a.h&&(!best||v<best.v))best={v,bs:[b1,b2]}}
  if(best){best.bs.forEach(b=>b.bk=true);pr.bs=best.bs}}
 return pairs}
function bestDist(a,bs){const left={v:a.a},d=bs.map(()=>0),o=bs.map((b,j)=>j).sort((x,y)=>(bs[y].a+bs[y].h)-(bs[x].a+bs[x].h));for(const j of o){const bonus=dmg(a,bs[j])-a.a,need=Math.max(1,bs[j].h-bonus);if(left.v>=need){d[j]=need;left.v-=need}}if(left.v>0){const j=o.find(j=>d[j]<bs[j].h)??o[0];d[j]+=left.v}return d}
function distUI(a,bs){return new Promise(res=>{const d=bestDist(a,bs);const draw=()=>{const sm=d.reduce((u,v)=>u+v,0);$("ov").className="dist";$("ovb").innerHTML="<h2>⚔️ "+tr("Répartis les dégâts")+"</h2><p>"+tr("{0} est bloqué par plusieurs créatures. Répartis ses {1} points de dégâts.",tr(a.name),a.a)+"</p>"+bs.map((b,j)=>"<div class='pk'><span class='pe'>"+ico(b)+"</span><small>"+tr(b.name)+" ("+b.h+" PV)</small><button class='g' data-dd='m"+j+"'>−</button><b>"+d[j]+"</b><button class='g' data-dd='p"+j+"'>+</button></div>").join("")+"<p class='bt'><button data-dd='ok'"+(sm!=a.a?" disabled":"")+">"+tr("Valider")+" ("+sm+"/"+a.a+")</button></p>";$("ov").style.display="flex"};
 const h=e=>{const t=e.target.closest&&e.target.closest("[data-dd]");if(!t)return;e.stopPropagation();const v=t.dataset.dd,sm=d.reduce((u,x)=>u+x,0);if(v=="ok"){if(sm!=a.a)return;document.removeEventListener("click",h,true);$("ov").style.display="none";$("ov").className="";res(d);return}const j=+v.slice(1);if(v[0]=="m"&&d[j]>0)d[j]--;else if(v[0]=="p"&&sm<a.a)d[j]++;draw()};document.addEventListener("click",h,true);draw()})}
function attackMulti(i,a,bs,d,hit){if(G.over||a.h<=0)return;let gelled=false;a.can=false;if(i==0)G.atkd=true;const ai=firstStrike(a),o=G.p[1-i];const heals=new Map();const alive=a.h>0;if(alive)bs.forEach((b,j)=>{const dl=d[j]>0?d[j]+(dmg(a,b)-a.a):0,h0=b.h,s0=b.sh;b.h-=dl;const dealt=h0-Math.max(0,b.h);onHit(a,b,dealt,heals);hit?.(a,b,h0-b.h);if(a.kw=="pie"&&!s0&&b.h<=0&&dl>h0)o.hp-=dl-h0;if(a.ab=="gel"&&dl>0&&b.h>0&&b.h<h0)b.fz=true});bs.forEach(b=>{if(!ai||b.h>0){const a0=a.h;const amount=dmg(b,a);a.h-=amount;onHit(b,a,a0-Math.max(0,a.h),heals);hit?.(b,a,a0-a.h);if(b.ab=="gel"&&a.h<a0)gelled=true}});if(gelled&&a.h>0)a.fz=true;heals.forEach((n,c)=>lifeLink259(c,n));if(bs.some(b=>b.h<=0))G.kill=1;G.msg=tr("{0} ⚔ {1}",tr(a.name),bs.map((b,j)=>tr(b.name)+" ("+d[j]+")").join(", "));cleanup()}
async function resolveCombat(i,pairs){const g=G;G.busy=true;try{for(const pr of pairs){if(G!==g||g.over)return;const a=pr.a,me=G.p[i],o=G.p[1-i];if(!me.board.includes(a)||a.h<=0)continue;const bs=(pr.bs||[]).filter(b=>o.board.includes(b)&&b.h>0);
 if(bs.length>1){const d=i==0?await distUI(a,bs):bestDist(a,bs);if(G!==g||g.over)return;await combatFx(i,a,bs[0],hit=>{attackMulti(i,a,bs,d,hit);G.msg=tr("{0} bloquent !",bs.map(b=>tr(b.name)).join(" + "))+" "+G.msg})}
 else await combatFx(i,a,bs[0]||"hero",hit=>{attack(i,a,bs[0]||"hero",hit);if(bs[0])G.msg=tr("{0} bloque ! {1}",tr(bs[0].name),G.msg)});if(G!==g)return;r();await sleepA(750)}}finally{if(G===g){G.busy=false;G.show=null;G.fxd=null;r()}}}
async function playerAttack(){if(!G||G.turn||G.busy||!G.decl)return;HAP(1);if(G.intro&&iOK("atk")&&!fullAttack()){tip("Sélectionne toutes les créatures prêtes.");return}if(!iOK("atk")){tip("Termine d’abord l’action indiquée.");G.decl=null;r();return}const me=G.p[0],A=me.board.filter(c=>G.decl.has(c.id)&&c.can&&c.h>0);G.decl=null;if(!A.length){r();return}G.atkd=true;G.busy=true;
 const pairs=me.unb?A.map(a=>({a,bs:[]})):aiBlocks(A),bk=pairs.filter(x=>x.bs.length);G.show=pairs;G.msg=bk.length?tr("L’adversaire bloque : {0}.",bk.map(x=>x.bs.map(b=>tr(b.name)).join(" + ")+" → "+tr(x.a.name)).join(", ")):tr("Aucun blocage : toutes tes créatures frappent le héros !");r();await sleepA(1400);if(!G||G.over)return;await resolveCombat(0,pairs)}
function askBlocks(att){G.block={att:att.map(c=>c.id),by:{},sel:null};G.msg=att.length===1?"Touche une créature en vert pour bloquer, puis « Valider ».":"Touche une de tes créatures, puis un attaquant en rouge. Termine avec « Valider ».";r();return new Promise(res=>{G.blockRes=res})}
function endBlocks(ok){if(!G||!G.block)return;const B=G.block,f=G.blockRes,res={};if(ok)for(const bid in B.by){const b=G.p[0].board.find(x=>x.id==+bid);if(b){b.bk=true;(res[B.by[bid]]=res[B.by[bid]]||[]).push(b)}}G.block=null;G.blockRes=null;if(f)f(res)}
async function doAtk(c){const bl=aiBlock(c,"hero");if(bl)bl.bk=true;G.att=null;G.busy=true;const g=G;await combatFx(0,c,bl||"hero",hit=>{attack(0,c,bl||"hero",hit);if(bl)G.msg=tr("{0} bloque ! {1}",tr(bl.name),G.msg)});if(G!==g)return;G.busy=false;r()}
let NW=false;try{NW=gameStore.getItem("elnw")=="1"}catch(e){}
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
function fxR(){if(!G)return;const R=G.ret;G.ret=null;if(R){const el=document.querySelector('[data-k="'+R.k+'"]');if(R.tf!=="none"&&el&&el.animate){el.style.zIndex=40;el.animate([{transform:R.tf},{transform:"none"}],{duration:Math.round(420*(SPD?.6:1)),easing:"cubic-bezier(.45,.05,.35,1)"}).onfinish=()=>{el.style.zIndex=""}}present219(G,el)}}
function cleanup(){for(let i=0;i<2;i++){const p=G.p[i];p.board=p.board.filter(c=>{if(c.h>0)return true;if(c.ab=="mag")G.p[1-i].hp-=3;{const el=document.querySelector&&document.querySelector('[data-k="'+(i?"e":"b")+c.id+'"]');(G.gh=G.gh||[]).push({i,c,el:el&&el.cloneNode?el.cloneNode(true):null,rc:el&&el.getBoundingClientRect?el.getBoundingClientRect():null})}(c.src||[]).forEach(z=>p.disc.push(z));return false})}check()}
// Réserver la place du titre même avec un nom long ou un écran bas.
function rewardFace(c){
 const cost=c.tyc?fmCost(c.cid):"";
 const face=zoom(null,false,{...c,tyd:null},true);
 return cost&&!elementalFace213(c)&&!face.includes("class='cost'")?face.replace("<span class='zn'>","<b class='cost'>"+cost+"</b><span class='zn'>"):face
}
// Dos commun. Les cartes à deux éléments gardent leur propre dos, voir backFor.
const MIR_BACK='<span class="mirBack"><img src="art/dos-mir-bronze.webp?b=295" alt="MIR" draggable="false"></span>';
function rwShow(c0,done,sub,after,preview=false){
 const c={...mini(c0),els:c0.els||(c0.el?[c0.el]:[])};
 showReward205({preview,name:c0.name,color:col(c),front:rewardFace(c0),back:playerBack(c0.els),sub:sub||"Récompense du combat"},done,!motion204(),after)
}
function showReward205(card,done,quiet,after){
 const d=document.createElement("div");d.id="rw";d.tabIndex=0;
 d.setAttribute("role","button");d.setAttribute("aria-label","Révéler la nouvelle carte");
 d.style.setProperty("--aura",card.color);
 if(quiet)d.classList.add("quiet");
 // Les éclats suivent les quatre bords de la carte, quelle que soit sa taille.
 const stars=quiet?Array.from({length:12},(_,i)=>"<i style='left:"+(i%2?104:-4)+"%;top:"+(5+18*Math.floor(i/2))+"%;--size:"+(i%3?16:22)+"px'>✦</i>").join(""):Array.from({length:28},(_,i)=>{
  const side=i%4,offset=(Math.floor(i/4)-3)*14;
  const x=side<2?(side?50:-50):offset,y=side<2?offset:(side===2?-50:50);
  const reach=1.48+(i*7%11)*.035;
  const style="--x:"+x+"cqw;--y:"+y+"cqh;--dx:"+x*reach+"cqw;--dy:"+y*reach+"cqh;--size:"+(21+(i*5)%19)+"px;--delay:"+(245+i%5*45)+"ms;--duration:"+(1080+i%4*120)+"ms";
  return "<i style='"+style+"'>"+(i%3?"✦":"✧")+"</i>"
 }).join("");
 d.innerHTML="<div id='rwt'>"+(card.preview?"Test de l’animation":"Nouvelle carte !")+"<small></small></div>"+
 "<div id='rwstage'><div id='rwh'></div><div id='rwc'><div aria-hidden='true' class='rwDust'>"+stars+"</div><div id='rwb'>"+card.back+"</div><div id='rwk'><div class='spinBody'><div class='spinFace'>"+card.front+"<i class='spinShine'></i></div><div class='spinFace spinBack'>"+card.back+"<i class='spinShine'></i></div></div></div></div></div>"+
 "<div id='rwcaption'><div id='rwn' role='status'></div><div id='rwhint'>Touche la carte pour la révéler</div><div id='rwspin'>Glisse pour la tourner<br>"+(card.preview?"Touche l’écran pour fermer":"Touche l’écran pour l’envoyer dans Mes decks")+"</div></div>"+
 "<div id='rwd'>"+card.back+(card.preview?"Aperçu<span id='rwplus'>✦":"Mes decks<span id='rwplus'>+1")+"</span></div>";
 const q=s=>d.querySelector(s);
 q("#rwt small").textContent=card.sub;q("#rwn").textContent=card.name;
 document.body.appendChild(d);d.focus({preventScroll:true});
 const img=q("#rwk img");
 if(img){img.fetchPriority="high";img.decoding="async";img.onerror=()=>img.remove();img.decode?.().catch(()=>{})}
 let state="back",sent=false,unlock=0;
 function notify(){if(sent)return;sent=true;try{done()}catch(err){console.error(err)}}
 function fly(){
  if(state!=="face")return;
  state="flight";
  const el=q("#rwc"),a=el.getBoundingClientRect(),b=q("#rwd").getBoundingClientRect();
  const dx=b.left+b.width/2-a.left-a.width/2,dy=b.top+b.height/2-a.top-a.height/2;
  el.style.setProperty("--dx",dx+"px");el.style.setProperty("--dy",dy+"px");el.style.setProperty("--mx",dx*.3+"px");
  d.classList.add("flying");notify();
  setTimeout(()=>{d.classList.add("award");setTimeout(()=>{d.remove();after?.()},quiet?60:620)},quiet?0:600)
 }
 // La carte révélée tourne sous le doigt. Elle attend un toucher, sur elle ou à côté, pour rejoindre les decks.
 q("#rwk .spinBack svg")?.setAttribute("preserveAspectRatio","none");
 const spin=spinDrag(d,q("#rwk .spinBody"),{
  alive:()=>d.isConnected,
  ready:()=>state==="face"&&performance.now()>=unlock
 });
 function advance(e){
  e.stopPropagation();
  if(e.type==="click"&&spin.dragged())return;
  if(state==="back"){
   state="face";cue("reveal");HAP(1);d.classList.add("open");d.setAttribute("aria-label",card.name+(card.preview?". Fermer l’aperçu":". Envoyer dans Mes decks"));
   unlock=performance.now()+(quiet?250:800);
  }else if(state==="face"&&performance.now()>=unlock)fly()
 }
 d.addEventListener("click",advance);
 d.addEventListener("keydown",e=>{if(spin.key(e.key))e.preventDefault();else if(!e.repeat&&(e.key==="Enter"||e.key===" ")){e.preventDefault();advance(e)}});
 // Préparer la suite pendant la pause, jamais en plein retournement.
 setTimeout(()=>{if(state==="back")notify()},500);
 setTimeout(notify,1250)
}
// Enregistrer immédiatement le résultat, montrer la fenêtre après le retour de la carte.
const resolving219=new WeakSet(),results219=new WeakMap();
function result219(show){if(resolving219.has(G))results219.set(G,show);else show()}
function present219(g,el){
 const show=results219.get(g);if(!show)return;
 results219.delete(g);
 const finish=()=>{if(G===g&&g.over)show()};
 const animations=[el,$("eh"),$("ph"),...document.querySelectorAll(".hfl")].flatMap(n=>n?.getAnimations?.()||[]).filter(a=>a.playState==="running"&&Number.isFinite(a.effect?.getTiming().iterations));
 Promise.race([Promise.allSettled(animations.map(a=>a.finished)),new Promise(resolve=>setTimeout(resolve,1600))]).then(finish)
}
// Le neuvième duel termine la première barre. Le suivant commence la seconde.
function victory222(action,e,before,after){
 const stage=e&&before>=9?9:0,total=e?(stage?10:9):LANDS.length*19;
 const value=x=>Math.min(total,Math.max(0,x-stage));
 const from=value(before),to=value(after),gain=to-from;
 const move=gain>0&&motion204();
 const reward=action!=="home"&&G?.rwc;
 const next=reward?(G.arrivalRewards?.length>1?"Voir mes récompenses":"Voir ma récompense"):action==="wallgo"?"Voir mon deck":action==="home"?"Menu principal":H.fkq&&!firstFork(H.fkq)?"Choisir mon chemin":"Retour à la carte";
 const location=G?.map?.region?CB[G.map.region][0]+" · "+fusionPath()[before].name:e?tr(EL[e][0])+" · "+tr("Combat {0}",(G?.map?.i??before)+1):tr("Duel remporté");
 const crest="<svg class='crest257' viewBox='0 0 158 68' aria-hidden='true'>"+
 "<defs><linearGradient id='gold257' x2='0' y2='1'><stop stop-color='#fff9ce'/><stop offset='1' stop-color='#e59f36'/></linearGradient>"+
 "<g id='leaf257'><path d='M64 60Q32 51 31 16' fill='none' stroke='currentColor' stroke-width='1.5'/>"+
 "<path d='M32 25Q23 19 31 6Q36 16 32 25M36 36Q21 33 19 21Q32 25 36 36M43 47Q28 48 22 38Q35 38 43 47M58 57Q42 63 33 54Q46 51 58 57M36 34Q34 22 44 17Q44 27 36 34M44 46Q39 34 50 28Q51 38 44 46M57 55Q48 48 55 38Q62 47 57 55'/></g></defs>"+
 "<g fill='url(#gold257)'><use href='#leaf257'/><use href='#leaf257' transform='translate(158 0) scale(-1 1)'/>"+
 "<path d='M79 1L86 23L104 29L86 36L79 59L72 36L54 29L72 23Z'/></g>"+
 "<path fill='#b87428' d='M79 12L83 29L79 47L75 29Z'/><path fill='#fffde1' d='M79 12L79 29L75 29Z'/>"+
 "<path fill='currentColor' d='M6 22l2 5 5 2-5 2-2 5-2-5-4-2 4-2zm146 0 2 5 4 2-4 2-2 5-2-5-5-2 5-2z'/></svg>";
 const progress=to+" / "+total+(G?.map?.region?" duels":" XP");
 $("ov").className="";
 $("ovb").innerHTML="<section class='win257' role='dialog' aria-modal='true' aria-labelledby='winTitle257' aria-describedby='winWhere257 track257'>"+
 crest+"<h2 id='winTitle257'>"+tr("Victoire")+"</h2><p class='where257' id='winWhere257'>"+esc(location)+"</p>"+
 "<div class='track257' id='track257'><div class='line257'><span>"+tr("Progression")+"</span><b>"+progress+"</b></div>"+
 "<span aria-hidden='true' class='xp222"+(move?" gain222":"")+"' style='--start:"+from/total*100+"%;--end:"+to/total*100+"%'><i></i></span>"+
 (gain>0&&!G?.map?.region?"<span class='gain257'>+"+gain+" XP</span>":"")+"</div>"+
 "<button type='button' class='continue257' data-a='"+action+"'>"+tr(next)+
 "<svg width='20' height='20' viewBox='0 0 20 20' fill='none' aria-hidden='true'><path d='M2 10H17M11 4L17 10L11 16' stroke='currentColor' stroke-width='2.2' stroke-linejoin='round' stroke-linecap='round'/></svg></button></section>";
 $("ov").style.display="flex";
 $("ovb").scrollTop=0;
 $("ovb").querySelector(".continue257")?.focus({preventScroll:true})
}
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

const CE={"Dragon de glace":"🐉","Dragon de vapeur":"🐲","Dragon de sable":"🐲","Dragon de foudre":"🐉","Dragon de lave":"🐲","Dragon de bois":"🐉","Dragon de feu":"🐉","Dragon des eaux":"🐲","Dragon de terre":"🐉","Dragon des vents":"🐲","Flammèche":"🕯️","Petit élémentaire de feu":"🎇","Esprit du feu":"🏮","Élémentaire de feu":"💥","Colosse de flammes":"☄️","Écume":"🫧","Petit élémentaire d’eau":"💦","Esprit de l’eau":"💠","Élémentaire d’eau":"🌊","Colosse des abysses":"🐙","Gravillon":"🥌","Petit élémentaire de terre":"🧱","Esprit de la terre":"💎","Élémentaire de terre":"🗿","Colosse de granit":"🏔️","Souffle":"🍃","Petit élémentaire d’air":"🎐","Esprit de l’air":"🪶","Élémentaire d’air":"🌀","Colosse des vents":"💨",
"Petit élémentaire de glace":"🌨️","Esprit de glace":"🥶","Colosse de glace":"☃️","Petit élémentaire de vapeur":"💭","Esprit de vapeur":"👻","Colosse de vapeur":"🌫️","Petit élémentaire de foudre":"✨","Esprit de foudre":"🌩️","Colosse de foudre":"⛈️","Petit élémentaire de sable":"⏳","Esprit de sable":"🫥","Colosse de sable":"🏺"};
function col(c){if(c.neu)return"#8a93a5";return c.els.length>1?CB[key(c.els[0],c.els[1])][2]:EL[c.els[0]][2]}
function ico(c){if(c.ico)return c.ico;if(!c.land&&!c.sp&&c.a!=null&&CE[c.name])return CE[c.name];if(c.neu)return c.ic;return c.els.length>1?CB[key(c.els[0],c.els[1])][1]:EL[c.els[0]][1]}
const mini=c=>c.mo=="c"?{name:c.name,els:[],neu:1,ic:c.ic,mo:1,sx:c.short,a:c.a,h:c.h,rar:rarOf(c)}:c.land?{name:c.name,els:c.els||[c.el],land:1,dbl:c.dbl,ico:c.ico,rar:0}:c.sp?{name:c.name,els:c.neu?[]:(c.els||[c.el]),neu:c.neu,ic:c.ic,sp:1,sx:c.short,rar:rarOf(c)}:{name:c.name,els:c.els||[c.el],a:c.a,h:c.h,kw:c.kw,ab:c.ab,dg:c.dg,rar:rarOf(c)};
const RN=["Commune","Intermédiaire","Rare","Épique","Légendaire"],RC=["#b0703a","#b8bec8","#e2b33c","#a855f7","#ff5a1f"];
const slug=n=>String(n).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g,"").replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"");
const portraits210=Object.fromEntries(["de-feu","de-terre","d-air","d-eau"].map(e=>{const k="petit-elementaire-"+e;return [k,k+".jpg?v=210"]}));
portraits210["petit-esprit"]="petit-esprit-216.webp";
portraits210["petit-esprit-de-l-eau"]="petit-esprit-eau-grotte.webp";
Object.assign(portraits210,{
 "petit-elementaire-de-glace": "petit-elementaire-de-glace.webp",
 "petit-elementaire-de-vapeur": "petit-elementaire-de-vapeur.webp",
 "petit-elementaire-de-bois": "petit-elementaire-de-bois.webp",
 "petit-elementaire-de-foudre": "petit-elementaire-de-foudre.webp",
 "petit-elementaire-de-lave": "petit-elementaire-de-lave.webp",
 "petit-elementaire-de-sable": "petit-elementaire-de-sable.webp",
 "petit-esprit-de-la-terre": "petit-esprit-terre-217.webp",
 "petit-esprit-de-l-air": "petit-esprit-air-217.webp",
 "petit-esprit-du-feu": "petit-esprit-feu-217.webp",
 "petit-esprit-de-glace": "petit-esprit-glace-217.webp",
 "petit-esprit-de-vapeur": "petit-esprit-vapeur-217.webp",
 "petit-esprit-de-bois": "petit-esprit-bois-217.webp",
 "petit-esprit-de-foudre": "petit-esprit-foudre-217.webp",
 "petit-esprit-de-lave": "petit-esprit-lave-217.webp",
 "petit-esprit-de-sable": "petit-esprit-sable-217.webp"
});
Object.assign(portraits210,{"cristal-d-appel":"cristal219.webp","tourbillon":"tourbillon219.webp"});
portraits210["prospecteur"]="prospecteur-228.webp";
const PNM={feu:"Parchemin de feu",eau:"Parchemin des eaux",terre:"Parchemin de terre",air:"Parchemin de vent","air+eau":"Parchemin de glace","eau+feu":"Parchemin de vapeur","feu+terre":"Parchemin de lave","air+feu":"Parchemin de foudre","eau+terre":"Parchemin de bois","air+terre":"Parchemin de sable"};
portraits210["petit-elementaire"]="petit-elementaire-232.webp";
portraits210["colosse"]="colosse-neutre.webp";
portraits210["elementaire"]="elementaire-neutre-vortex.webp";
portraits210["elementaire-d-air"]="elementaire-air-colibri.webp?v=09bc51eb";
portraits210["elementaire-d-eau"]="elementaire-eau-233.webp";
portraits210["elementaire-de-feu"]="elementaire-feu-salamandre.webp";
portraits210["elementaire-de-terre"]="elementaire-terre-235.webp";
portraits210["elementaire-de-glace"]="elementaire-de-glace.webp";
portraits210["elementaire-de-bois"]="elementaire-de-bois.webp";
portraits210["elementaire-de-foudre"]="elementaire-de-foudre.webp";
portraits210["elementaire-de-lave"]="elementaire-de-lave.webp";
portraits210["elementaire-de-sable"]="elementaire-de-sable.webp";
portraits210["elementaire-de-vapeur"]="elementaire-de-vapeur.webp";
portraits210.vent="vent.webp";
portraits210.tornade="tornade.webp";
portraits210.cyclone="cyclone.webp";
portraits210.bourrasque="bourrasque.webp";
portraits210.eboulement="eboulement.webp";
portraits210["benediction-de-la-terre"]="muraille.webp";
portraits210["mur-de-pierre"]="mur-de-pierre.webp";
portraits210["mur-de-feu"]="mur-de-feu.webp";
portraits210["mur-d-eau"]="mur-d-eau.webp";
portraits210["mur-de-vent"]="mur-de-vent.webp";
portraits210["mur-de-glace"]="mur-de-glace.webp";
portraits210["mur"]="mur-neutre.webp";
portraits210["tempete"]="tempete-neutre.webp";
portraits210["tempete-de-feu"]="tempete-de-feu.webp";
portraits210["tempete-tellurique"]="tempete-tellurique.webp";
portraits210["tempete-des-eaux"]="tempete-des-eaux.webp";
portraits210["tempete-des-vents"]="tempete-des-vents.webp";
portraits210["tempete-de-neige"]="tempete-de-neige.webp";
portraits210["colosse-de-flammes"]="colosse-de-flammes.webp";
portraits210["colosse-des-abysses"]="colosse-des-abysses.jpg?v=685fd794";
portraits210["colosse-de-granit"]="colosse-de-granit.jpg?v=406e3102";
portraits210["colosse-des-vents"]="colosse-des-vents.jpg?v=83bc7b45";
portraits210["colosse-de-glace"]="colosse-de-glace.jpg?v=97afec82";
portraits210.carapace="carapace.webp";
portraits210.seisme="seisme.webp";
portraits210.pluie="pluie.webp";
portraits210["source-de-vie"]="source-de-vie.webp";
portraits210["raz-de-maree"]="raz-de-maree.webp";
portraits210["eaux-claires"]="eaux-claires.webp";
portraits210["boule-de-feu"]="boule-de-feu.webp";
portraits210.fournaise="fournaise.webp?v=5424a9ab";
portraits210["pluie-de-feu"]="pluie-de-feu.webp";
portraits210.incendie="incendie.webp";
portraits210["braises-du-savoir"]="braises-du-savoir.webp";
portraits210["souffle-de-la-terre"]="souffle-de-la-terre.webp";
portraits210.parchemin="parchemin-230.webp";
for(const [payment,name] of Object.entries(PNM)){
 const theme=payment.includes("+")?slug(CB[payment][0]):payment;
 portraits210[slug(name)]=theme==="eau"?"parchemin-eau-229.webp":"parchemin-"+theme+"-232.webp";
}
// Load the existing Spirit artwork immediately, even before the art manifest arrives.
Object.assign(portraits210,{
 "esprit": "esprit-neutre.webp",
 "esprit-du-feu": "esprit-feu.webp",
 "esprit-de-l-eau": "esprit-eau.webp?v=7c737458",
 "esprit-de-l-air": "esprit-air.webp",
 "esprit-de-la-terre": "esprit-terre.webp",
 "esprit-de-glace": "esprit-glace.webp",
 "esprit-de-vapeur": "esprit-vapeur.webp",
 "esprit-de-la-foret": "esprit-foret.webp",
 "esprit-de-foudre": "esprit-foudre.webp",
 "esprit-de-lave": "esprit-lave.webp",
 "esprit-de-sable": "esprit-sable.webp",
 "esprit-de-bois": "esprit-foret.webp"
});
// Même cadrage dans la main, la présentation adverse, le zoom et la récompense.
for(const file of Object.values(portraits210)){
 if(file.startsWith("esprit-"))ARTP[file]="center top";
 else if(file.startsWith("petit-esprit-"))ARTP[file]="center center"
}
let ART={...portraits210};
const RARN={"Flammèche":0,"Petit élémentaire de feu":0,"Esprit du feu":1,"Élémentaire de feu":1,"Colosse de flammes":2,"Fournaise":0,"Boule de feu":1,"Braises du savoir":1,"Pluie de feu":2,"Incendie":4,
"Écume":0,"Petit élémentaire d’eau":0,"Esprit de l’eau":1,"Élémentaire d’eau":1,"Colosse des abysses":2,"Pluie fine":0,"Source de vie":1,"Eaux claires":1,"Pluie":2,"Raz de marée":4,
"Gravillon":0,"Petit élémentaire de terre":0,"Esprit de la terre":1,"Élémentaire de terre":1,"Colosse de granit":2,"Carapace":0,"Bénédiction de la terre":1,"Souffle de la terre":1,"Éboulement":2,"Séisme":4,
"Souffle":0,"Petit élémentaire d’air":0,"Esprit de l’air":1,"Esprit":1,"Élémentaire d’air":1,"Colosse des vents":2,"Bourrasque":0,"Tornade":1,"Souffle d’inspiration":1,"Vent":1,"Cyclone":4,
"Cristal d’appel":0,"Dragon de feu":4,"Dragon des eaux":4,"Dragon de terre":4,"Dragon des vents":4,"Petit élémentaire":0,"Élémentaire":1,"Colosse":2,"Tempête":3,"Prospecteur":0,"Parchemin":1};
const rarOf=c=>{if(c.rar!=null)return c.rar;if(RARN[c.name]!=null)return RARN[c.name];if(c.hyb)return c.sp?1:c.cost>=5?2:c.cost>=3?1:0;if(c.els&&c.els.length>1&&c.a!=null)return 2;if(c.land||c.t=="e"||c.neu)return 0;if(c.a!=null&&c.h!=null){const t=c.a+(c.mh||c.h);return t>=12?4:t>=10?3:t>=8?2:t>=6?1:0}const co=c.cost||0;let r=co>=5?3:co==4?2:co==3?1:0;if(c.hyb)r=Math.min(4,r+1);return r};
const ABSS0={etn:"Étincelle : 1 dégât au héros",res:"Ressac : 1 dégât à un ennemi, soigne 1 PV",rac:"Racines : +1 PV à un allié",raf:"Rafale : un ennemi ne bloque plus",ave:"Aveuglement : un ennemi −2 ATQ",rob:"Robuste : +1 PV",dgf:"Invocation : 2 dégâts aux ennemis",dge:"Invocation : +5 PV, soin total",dgt:"Invocation : +2 PV aux alliés",dga:"Charge, renvoie le plus fort ennemi"};
Object.assign(ABSS0,{def:"Défenseur",cha:"Charge",ini:"Initiative d’attaque",pie:"Piétinement",reg:"Régénération",gel:"Gel",cam:"Camouflage",elc:"Éclair : 1 dégât",mag:"Éruption : 3 dégâts au héros",bcl:"Bouclier",dra:"Pioche 1 carte",vdv:"Lien de vie",vol:"Vol",tox:"Toxique",por:"Portée"});const ABSS=ABSS0;
const TPX={gel:"et gèle les survivants",vap:"et tu pioches 1 carte",mag:"et 2 dégâts au héros adverse",cha:"et tes créatures peuvent attaquer ce tour",veg:"et soigne 2 PV à tes créatures et à ton héros"};
const ABS={etn:"Étincelle : à l’invocation, 1 dégât au héros adverse",res:"Ressac : à l’invocation, 1 dégât à une créature adverse, puis soigne 1 PV à une de tes créatures ou à ton héros",rac:"Racines : à l’invocation, +1 PV à une autre de tes créatures",raf:"Rafale : à l’invocation, la plus forte créature adverse ne peut pas bloquer ce tour",ave:"Aveuglement : à l’invocation, la plus forte créature adverse perd 2 attaque jusqu’à la fin de son prochain tour",rob:"Robuste : +1 PV",dgf:"À l’invocation : 2 dégâts à toutes les créatures adverses",dge:"À l’invocation : tu regagnes 5 PV et tes créatures sont soignées",dgt:"À l’invocation : +2 PV à tes autres créatures",dga:"Charge. À l’invocation : renvoie en main la plus forte créature adverse",dra:"Pioche 1 à l’invocation",gel:"Gèle la cible",vap:"Pioche 1",mag:"2 dégâts en rejoignant la défausse",cha:"Charge",veg:"Soigne 2",pro:"Gardien"};Object.assign(ABS,{def:"Défenseur : ne peut pas attaquer",cha:"Charge : peut attaquer le tour où elle arrive",ini:"Initiative d’attaque : quand elle attaque, elle frappe en premier ; si elle détruit son adversaire, elle ne subit aucun dégât",pie:"Piétinement : les dégâts en trop sur un bloqueur passent au héros adverse",reg:"Régénération : récupère tous ses PV à la fin de chaque tour",gel:"Gel : la créature qu’elle blesse est gelée et saute son prochain tour",cam:"Camouflage : ne peut pas être bloquée",elc:"Éclair : à l’invocation, 1 dégât à une créature adverse",mag:"Éruption : quand elle rejoint la défausse, 3 dégâts au héros adverse",bcl:"Bouclier : ignore les premiers dégâts qu’elle reçoit",vdv:"Lien de vie : après les dégâts, si cette créature survit, elle regagne autant de PV qu’elle a infligé de dégâts, sans dépasser ses PV maximum",vol:"Vol : ne peut être bloquée que par une créature qui vole ou qui a Portée",tox:"Toxique : toute créature qu’elle blesse meurt",por:"Portée : peut bloquer les créatures qui volent"});

function markedText(els,txt){
 const paths=[...new Set(els)].filter(e=>ENS[e]);
 if(!txt||!paths.length)return txt;
 return "<svg class='elementMark' aria-hidden='true' viewBox='0 0 100 100'>"+paths.map(e=>"<path d='"+ENS[e]+"'/>").join("")+"</svg>"+txt
}
function spiritType(c){
 if(c.ab!=="dra"||c.neu||c.fus||c.sp||c.land||c.a==null)return null;
 const t=c.ty||Object.keys(TYP).find(k=>moName("esp",k)===c.name);
 return t&&TYP[t]&&moName("esp",t)===c.name?t:null
}
function battlefieldArt(c){
 return ART[slug(c.name)]
}
function spiritFace(c){
 if(c.a==null||c.neu||c.fus||c.sp||c.land||!battlefieldArt(c))return false;
 if(c.src?.[0]?.cid==="n:pes"||Object.keys(TYP).some(t=>moName("pes",t)===c.name))return true;
 return !!(spiritType(c)||c.src?.[0]?.id==="ele")&&
  ![c.kw,c.ab,c.dg,c.tini&&"ini"].some(code=>ability237(c,code,true))
}
// Le coût imprimé reste celui de la fiche, quelle que soit la répartition payée.
function printedCost(c){
 if(c.land||c.fus)return "";
 if(c.tyc&&c.cid)return fmCost(c.cid);
 const source=c.src?.[0];
 if(source?.mo&&c.ty)return fmCost("fm:"+source.id+":"+c.ty);
 const st=spiritType(c);
 if(st)return spiritCost(st);
 // Le cercle compte les énergies au choix : une forme pure à 5 énergies s’écrit ④💧.
 if(c.pc){const paid=Object.keys(c.pc).filter(e=>c.pc[e]>0),n=c.pc[paid[0]];return boardCost252(paid.length===1&&EL[paid[0]]&&n>1?{any:n-1,[paid[0]]:1}:c.pc)}
 return c.cost!=null||c.cc?guideCost283(c):""
}
function spiritCost(t){
 const T=TYP[t];
 return T.k?boardCost252({[T.els[0]]:1,[T.els[1]]:1,any:1}):boardCost252({any:2,[t]:1})
}
function elementalFace213(c){
 if(c.neu&&c.a!=null&&!c.sp&&["elementaire","colosse","mur"].includes(slug(c.name)))return "neutre";
 return c.a!=null&&!c.sp&&!c.land&&({'petit-elementaire-de-feu':'feu','petit-elementaire-d-air':'air','petit-elementaire-d-eau':'eau','petit-elementaire-de-terre':'terre'})[slug(c.name)]
}
function stat237(c,attack){
 const value=attack?c.a:c.h,damaged=attack?c.bln:c.h<c.mh;
 return "<div class='disc213 "+(attack?"atk213":"hp213")+(value>=10?" double237":"")+(damaged?" dm":"")+"'>"+value+"</div>"
}
function cardStats(c){
 return "<div class='stats237' role='img' aria-label='Attaque "+c.a+" · Défense "+c.h+"'>"+stat237(c,true)+stat237(c,false)+"</div>"
}
function creatureType(c,els){
 const element=els.length>1?CB[key(...els)]?.[0]:EL[els[0]]?.[0];
 const kind=c.fus?"Créature de fusion":rarOf(c)>=4?"Créature légendaire":"Créature";
 return tr(kind)+(element?" — "+tr(element):c.neu?" — "+tr("Neutre"):"")
}
// Les cartes classiques gardent leur illustration d’origine.
const fullArtFiles={
  "colosse-neutre.webp": "full-art/colosse-neutre.webp",
  "elementaire-de-glace.webp": "full-art/elementaire-de-glace.webp",
  "elementaire-de-vapeur.webp": "full-art/elementaire-de-vapeur.webp",
  "elementaire-de-sable.webp": "full-art/elementaire-de-sable.webp",
  "elementaire-de-foudre.webp": "full-art/elementaire-de-foudre.webp",
  "elementaire-de-lave.webp": "full-art/elementaire-de-lave.webp",
  "elementaire-de-bois.webp": "full-art/elementaire-de-bois.webp",
  "petit-elementaire-de-glace.webp": "full-art/petit-elementaire-de-glace.webp",
  "petit-elementaire-de-vapeur.webp": "full-art/petit-elementaire-de-vapeur.webp",
  "petit-elementaire-de-sable.webp": "full-art/petit-elementaire-de-sable.webp",
  "petit-elementaire-de-foudre.webp": "full-art/petit-elementaire-de-foudre.webp",
  "petit-elementaire-de-lave.webp": "full-art/petit-elementaire-de-lave.webp",
  "petit-elementaire-de-bois.webp": "full-art/petit-elementaire-de-bois.webp",
  "elementaire-terre-235.webp": "full-art/elementaire-terre-235.webp",
  "elementaire-eau-233.webp": "full-art/elementaire-eau-233.webp",
  "petit-elementaire-d-air.jpg": "full-art/petit-elementaire-d-air.webp",
  "petit-elementaire-de-terre.jpg": "full-art/petit-elementaire-de-terre.webp",
  "petit-elementaire-de-feu.jpg": "full-art/petit-elementaire-de-feu.webp",
  "petit-elementaire-d-eau.jpg": "full-art/petit-elementaire-d-eau.webp",
  "petit-esprit-eau-grotte.webp": "full-art/petit-esprit-eau-grotte.webp",
  "petit-esprit-216.webp": "full-art/petit-esprit-216.webp",
  "esprit-air.webp": "full-art/esprit-air.webp",
  "esprit-eau.webp": "full-art/esprit-eau.webp?v=7c737458",
  "esprit-feu.webp": "full-art/esprit-feu.webp",
  "esprit-terre.webp": "full-art/esprit-terre.webp",
  "esprit-glace.webp": "full-art/esprit-glace.webp",
  "esprit-lave.webp": "full-art/esprit-lave.webp",
  "esprit-vapeur.webp": "full-art/esprit-vapeur.webp",
  "esprit-foudre.webp": "full-art/esprit-foudre.webp",
  "esprit-foret.webp": "full-art/esprit-foret.webp",
  "esprit-sable.webp": "full-art/esprit-sable.webp",
  "esprit-neutre.webp": "full-art/esprit-neutre.webp",
  "petit-esprit-air-217.webp": "full-art/petit-esprit-air-217.webp",
  "petit-esprit-bois-217.webp": "full-art/petit-esprit-bois-217.webp",
  "petit-esprit-feu-217.webp": "full-art/petit-esprit-feu-217.webp",
  "petit-esprit-foudre-217.webp": "full-art/petit-esprit-foudre-217.webp",
  "petit-esprit-glace-217.webp": "full-art/petit-esprit-glace-217.webp",
  "petit-esprit-lave-217.webp": "full-art/petit-esprit-lave-217.webp",
  "petit-esprit-sable-217.webp": "full-art/petit-esprit-sable-217.webp",
  "petit-esprit-terre-217.webp": "full-art/petit-esprit-terre-217.webp",
  "petit-esprit-vapeur-217.webp": "full-art/petit-esprit-vapeur-217.webp",
  "elementaire-air-colibri.webp": "full-art/elementaire-air-colibri.webp?v=34467ad9",
  "elementaire-feu-salamandre.webp": "full-art/elementaire-feu-salamandre.webp",
  "elementaire-neutre-vortex.webp": "full-art/elementaire-neutre-vortex.webp",
  "mur-neutre.webp": "mur-neutre.webp",
  "mur-de-feu.webp": "mur-de-feu.webp",
  "mur-d-eau.webp": "mur-d-eau.webp",
  "mur-de-pierre.webp": "mur-de-pierre.webp",
  "mur-de-vent.webp": "mur-de-vent.webp",
  "mur-de-glace.webp": "mur-de-glace.webp"
};
const fullArtFocus={"mur-d-eau.webp":"30% top"};
// Portraits réservés au plateau pour les formes sans illustration classique.
const combatPortraits={
  "colosse-de-flammes": "full-art/colosse-de-flammes.webp?v=k10",
  "colosse-des-abysses": "full-art/colosse-des-abysses.webp?v=685fd794",
  "colosse-de-granit": "full-art/colosse-de-granit.webp?v=406e3102",
  "colosse-des-vents": "full-art/colosse-des-vents.webp?v=83bc7b45",
  "colosse-de-glace": "full-art/colosse-de-glace.webp?v=97afec82",
  "colosse-de-vapeur": "full-art/colosse-de-vapeur.webp",
  "colosse-de-sable": "full-art/colosse-de-sable.webp",
  "colosse-de-foudre": "full-art/colosse-de-foudre.webp",
  "colosse-de-lave": "full-art/colosse-de-lave.webp",
  "colosse-de-bois": "full-art/colosse-de-bois.webp",
  "dragon-des-vents": "full-art/dragon-des-vents.webp"
};
const singleKeywords=new Set(["vol","vdv","cha","pie","ini","reg","gel","cam","bcl","tox","por","def"]);
// Un Mur porte toujours ses deux mots-clés entre l’attaque et la défense.
const isWall=c=>c.a!=null&&!c.sp&&(c.neu?slug(c.name)==="mur":c.kw==="por"&&c.ab==="def");
function keywordFace(c){
 if(isWall(c))return {file:fullArtFiles[battlefieldArt(c)?.split("?")[0]],effect:tr(ABSS.por)+" · "+tr(ABSS.def)};
 if(c.neu||c.sp||c.land||c.fus||c.mo||c.a==null)return null;
 const effects=[...new Set([c.kw,c.ab,c.dg,c.tini&&"ini"].filter(Boolean))];
 if(effects.length!==1||!singleKeywords.has(effects[0]))return null;
 const file=fullArtFiles[battlefieldArt(c)?.split("?")[0]]||combatPortraits[slug(c.name)];
 if(!file)return null;
 // Une charge terminée ou un bouclier consommé laisse réapparaître le type.
 const active=ability237(c,effects[0],true);
 return {file,effect:active?tr(active):""}
}
function face213(c,e,txt,spirit,mana,keyword){
 const neutral=e==="neutre";
 const type=neutral?["Neutre"]:spirit&&c.els?.length>1?CB[key(...c.els)]:EL[e];

 const base=battlefieldArt(c);
 const src=keyword?.file||fullArtFiles[base?.split("?")[0]]||base;
 const effect=keyword?.effect||"";
 const label=esc(c.name+' · Créature — '+type[0]+(effect?' · '+effect:'')+' · Attaque '+c.a+' · PV '+c.h);
 let body="<img class='pic213' alt='' decoding='sync' src='art/"+src+"'"+(fullArtFocus[src]?" style='object-position:"+fullArtFocus[src]+"'":"")+"><div class='faceHead'><div class='mana213'>"+mana+"</div><div class='title213'>"+esc(c.name)+"</div></div>";
 body+=stat237(c,true)+"<div class='kind213"+(effect?" keywordLine":"")+"'>"+(effect?effect.split(" · ").map(esc).join("<br>"):creatureType(c,neutral?[]:c.els||[e]))+"</div>"+stat237(c,false)
 if(txt)body+="<div class='note213'>"+markedText(c.els||[e],txt.replace(/^(<br>)+/,""))+"</div>";
 return "<div class='full213' role='img' aria-label='"+label+"'>"+body+"</div>"
}
// Place à gauche du nom, en centièmes de la largeur de la carte.
const costRoom=cost=>3+11*(cost.split("amount252").length-1)+10*(cost.split("symbol252").length-1);
function paperClass223(c,els,fullArt){
 const finish=fullArt||c.fus||c.hyb||els.length>1?"":" finish243";
 if(c.neu)return " paper219 neutral219"+finish;
 const tone=els.length>1?slug(CB[key(els[0],els[1])][0]):els[0]||c.el;
 return " paper219 "+tone+"223"+finish
}
// Summon actions resolve before the board redraw, except while a target is pending.
const onEntry237=new Set(["rob","dra","vap","veg","etn","raf","ave","res","rac","elc","dgf","dge","dgt"]);
function ability237(c,code,board){
 if(!code)return "";
 if(board){
  if(code==="cha"||code==="dga")return c.can&&freshCharge237.has(c)?ABSS.cha:"";
  if(code==="bcl"&&c.sh===false)return "";
  if(onEntry237.has(code)&&G?.stg?.id!==c.id)return "";
 }
 return ABSS[code]||ABS[code]
}
function spellType238(c,hybrid){
 if(c.neu)return "Sort";
 return hybrid?"Sort hybride":"Sort"
}
function guideCost283(c){
 return boardCost252(costOf(c))
}
function boardCost252(pc){
 const disc=n=>"<span class='amount252' data-n='"+n+"'>"+n+"</span>";
 const generic=pc.X?"":pc.any!=null?disc(pc.any):"";
 return generic+Object.keys(EL).filter(e=>pc[e]>0).map(e=>
  (pc[e]>1&&!generic&&!pc.X?disc(pc[e]):"")+("<span class='symbol252'>"+EL[e][1]+"</span>").repeat(generic||pc.X?pc[e]:1)
 ).join("")+(pc.X?disc("X"):"")
}
function cardH(c,k,cls,cost){let fx="",fl="";
 if(c.id!=null&&c.a!=null){if(c.lh!=null&&c.h<c.lh){fx+=" hit";fl="<span class='fl'>-"+(c.lh-c.h)+"</span>"}else if(c.lh!=null&&c.h>c.lh){fx+=" heal";fl="<span class='fl g'>+"+(c.h-c.lh)+"</span>"}if(c.fx)fx+=" "+c.fx;c.lh=c.h;c.fx=null}
 const r=rarOf(c),f=ART[slug(c.name)],dm=c.mh&&c.h<c.mh,els=c.els||[],hy=els.length>1;
 const ty=r>=4&&!c.land?(c.sp?"Rituel légendaire":"Créature légendaire"):c.land?(c.dbl?"Terrain":"Énergie"):c.sp?spellType238(c,hy):c.fus?"Fusion":(hy?"Hybride":"Créature");
 const board=!c.neu&&c.a!=null&&!c.sp&&!c.land&&/^[be]\d+$/.test(k);
 if(board)cost=printedCost(c);
 const txt=c.sp?tr(c.sx||""):c.land?"":c.mo?tr(c.sx||""):[c.kw,c.ab,c.dg,c.tini&&"ini"].map(code=>ability237(c,code,board)).filter(Boolean).map(x=>tr(x)).join(" · ");
 const keyword=(board||c.neu&&isWall(c))&&keywordFace(c);
 const spirit=board&&(!!keyword||spiritFace(c));
 const pel=elementalFace213(c),noText=!c.land&&!c.sp&&!String(txt).trim();
 if(spirit)cls+=" pel213 spirit247";else if(pel)cls+=" pel213";else if(!c.land)cls+=paperClass223(c,els,noText&&!(board&&(c.ab||c.kw||c.dg)));
 const beside=!pel&&!spirit&&!c.land&&!!cost;
 if(beside)cls+=" costTop";
 return"<div class='c "+cls+fx+(c.land?" en"+(dblSt(els)?" dbl":"")+glacierClass(c):"")+(noText?" nt":"")+" r"+r+(c.land?" e227-"+els.slice().sort().join("-"):"")+"' data-k='"+k+"' style='--c:"+(c.land&&els.length==1&&els[0]=="feu"?"#e0281c":col(c))+";--r:"+RC[r]+";--d:"+(c.d||0)+"s"+(c.land?dblSt(els):"")+(beside?";--cost-room:"+costRoom(cost)+"cqw":"")+"'>" + (pel||spirit?face213(c,pel||els[0],keyword?"":txt,!!spirit,cost,keyword)+(c.fz?"<span class='ab'>❄️</span>":""):"<div class='hd'>"+(cost?"<b class='cost'>"+cost+"</b>":"")+"<span class='n'>"+(tr(c.name).length>16?"<i class='sm'>"+tr(c.name)+"</i>":tr(c.name))+"</span></div>"+(c.fz?"<span class='ab'>❄️</span>":"")+
 "<div class='art'>"+(c.land?enSym(glacierClass(c)?["eau","air"]:c.els&&c.els.length?c.els:[c.el],cls.startsWith("ld ")):f?"":"<i>"+ico(c)+"</i>")+(f?"<img class='im' decoding='sync' src='art/"+f+"'"+(ARTP[f]?" style='object-position:"+ARTP[f]+"'":"")+" alt=''>":"")+"</div><div class='ty'>"+(!c.land&&!c.sp?creatureType(c,els):(c.neu?"":elIc(els)+" ")+tr(ty))+"</div><div class='bx'>"+(c.land?"":markedText(c.neu?[]:els.length?els:[c.el],txt))+"</div>"+
 (c.sp||c.land||(c.mo&&!c.ty)?"":(dm?"<span class='hpb'><b style='width:"+Math.max(8,Math.round(c.h/c.mh*100))+"%;background:"+(c.h/c.mh>.6?"var(--ok)":c.h/c.mh>.3?"#e0a030":"var(--bad)")+"'></b></span>":"")+cardStats(c)))+(c.nob||c.bln||c.sh?"<span class='cst'>"+(c.sh?"🛡️":"")+(c.nob?"💨":"")+(c.bln?"🙈":"")+"</span>":"")+fl+"</div>"}
function detail(k){if(k.slice(0,2)=="dk")return cardById(k.slice(2));if(k.slice(0,2)=="xd"&&G){const [sd,ix]=k.slice(2).split("_");return G.p[+sd].disc[+ix]||null}if(k.slice(0,2)=="cc")return cardById(k.slice(2));if(k[0]=="l"&&G){const q=k.slice(1).split("_");return landCard(G.p[+q[0]],+q[1])}if(!G)return null;const me=G.p[0],en=G.p[1];
 if(k[0]=="h")return me.hand[+k.slice(1)]||null;if(k[0]=="b")return me.board.find(x=>x.id==k.slice(1))||null;if(k[0]=="e"&&k!="eh")return en.board.find(x=>x.id==k.slice(1))||null;return null}
function zoom(k,pv,obj,asHtml){const c=obj||detail(k);if(!c)return;if(!pv&&!asHtml)LPdone=true;
 const els=c.neu?[]:c.els||(c.el?[c.el]:[]),hy=els.length>1,k2=hy?key(els[0],els[1]):null,isL=c.land||c.t=="e",isSp=c.sp||c.t=="s",r=rarOf(c);
 const colr=c.neu?"#8a93a5":hy?CB[k2][2]:EL[els[0]][2],icon=isL?enSym(els):c.ico||(!isL&&!isSp&&CE[c.name])||(c.neu?c.ic:hy?CB[k2][1]:EL[els[0]][1]);
 const ty=r>=4&&!isL?tr(isSp?"Rituel légendaire":"Créature légendaire"):isL?tr("Énergie"):isSp?tr(spellType238(c,c.hyb)):c.fus?tr("Créature de fusion"):(hy?tr("Créature hybride"):tr("Créature"));
 let tx="";if(isL)tx="";else if(isSp)tx=tr(c.txt||c.sx||"");else if(c.ab&&ABS[c.ab])tx=tr(ABS[c.ab]);else if(hy)tx=tr(CB[k2][3]);else tx=c.mo?tr(c.txt):c.ab&&ABS[c.ab]?tr(ABS[c.ab]):"";
 const waterBoard254=els.length===1&&els[0]==="eau"&&!c.neu&&(/^[be]\d+$/.test(k)||G?.p?.some(p=>p.board?.includes(c)));
 const onBoard=/^[be]\d+$/.test(k)||G?.p?.some(p=>p.board?.includes(c));
 const keyword=(onBoard||c.neu&&isWall(c))&&keywordFace(c);
 const spiritZoom=onBoard&&(!!keyword||spiritFace(c));
 if((spiritZoom||waterBoard254)&&c.ab==="dra")tx="";
 if(c.kw&&!c.mo)tx=[ABS[c.kw],c.ab&&ABS[c.ab]].filter(Boolean).map(x=>tr(x)).join("<br>");const fa=!isL&&!isSp&&!c.fus&&!String(tx).trim();if(c.dg)tx+="<br>"+tr(ABS[c.dg]||"");if(c.sh)tx+="<br>🛡️ "+tr("Bouclier encore actif");
 if(spiritZoom)tx="";
 if(c.tyd&&(!fa||hy)&&!spiritZoom)tx+=(tx?"<br>":"")+"<small>"+c.tyd+"</small>";
 if(c.mh&&c.h<c.mh)tx+="<span class='zhp'><i style='width:"+Math.max(4,Math.round(c.h/c.mh*100))+"%;background:"+(c.h/c.mh>.6?"var(--ok)":c.h/c.mh>.3?"#e0a030":"var(--bad)")+"'></i></span><b>❤ "+tr("{0} PV sur {1}",c.h,c.mh)+"</b>";
 if(c.fz)tx+="<br>❄️ "+tr("Gelée : saute son prochain tour");
 if(c.bln)tx+="<br>🙈 "+tr("Aveuglée : −{0} attaque jusqu’à la fin de son prochain tour",c.bln);
 if(c.nob)tx+="<br>💨 "+tr("Rafale : ne peut pas bloquer pour l’instant");
 if(c.fus)tx+="<br><small>"+tr("Naît de la fusion de 2 créatures de ta main ({0} + {1}) : attaque et PV = somme des deux − 1.",EL[els[0]][1],EL[els[1]][1])+"</small>";
 if(k&&k.slice(0,2)=="dk"&&lkOf(k.slice(2)))tx+="<br>🔒 "+tr("Se débloque au niveau {0} de cet élément.",lkOf(k.slice(2)));
 const co=printedCost(c),f=ART[slug(c.name)];
 if(isL){
  const face="<div class='zc zen e227-"+els.slice().sort().join("-")+(hy?" dbl":"")+glacierClass(c)+"' style='--c:"+colr+"'><span class='zn'>"+tr(c.name)+"</span><span class='zart'>"+(glacierClass(c)?enSym(["eau","air"]):icon)+"</span><span class='ztx'>"+(hy?"<em>Terrain</em>"+tr("Donne chaque tour 1 énergie {0} et 1 énergie {1}.",EL[els[0]][0],EL[els[1]][0]):"<em>Recyclage</em>Avec 5 énergies en jeu, défausse cette carte pour en piocher une.")+"</span></div>";
  if(asHtml)return face;
  if(pv){$("pv").innerHTML=face;$("pv").style.display="block";return}
  $("ov").className="";$("ovb").innerHTML=face+"<p class='bt'><button data-a='zclose'>"+tr("Fermer")+"</button></p>";$("ov").style.display="flex";return
 }
 const beside=!!co;
 let h0="<div class='zc"+(isL?"":paperClass223(c,els,fa))+(beside?" costTop":"")+(fa?" fa":"")+(isL?(dblSt(els)?" dbl":" zen"):"")+"' style='--c:"+(isL&&els.length==1&&els[0]=="feu"?"#e0281c":colr)+";--r:"+(r>=4?RC[4]:"rgba(0,0,0,.45)")+(isL?dblSt(els):"")+(beside?";--cost-room:"+costRoom(co)+"cqw":"")+"'>"+(co?"<b class='cost'>"+co+"</b>":"")+"<span class='zn'>"+tr(c.name)+"</span><span class='zart'>"+(f?"":icon)+(f?"<img src='art/"+f+"'"+(ARTP[f]?" style='object-position:"+ARTP[f]+"'":"")+" alt=''>":"")+"</span><span class='zty'>"+(isSp?ty+(els.length?" · "+els.map(e=>EL[e][1]+" "+tr(EL[e][0])).join(" + "):""):creatureType(c,els))+"</span>"+(fa&&!String(tx).replace(/^(<br>)+/,"").trim()?"":"<span class='ztx'>"+markedText(els,tx)+"</span>")+(c.a!=null&&!isSp&&!(c.neu&&c.mo)?cardStats(c):"")+"</div><p class='bt'><button data-a='zclose'>"+tr("Fermer")+"</button></p>";const pel=elementalFace213(c);
 if(spiritZoom)h0="<div class='zc fa pel213 spirit247' style='--c:"+colr+"'>"+face213(c,els[0],tx,true,co,keyword)+"</div>"+h0.slice(h0.indexOf("<p class='bt'>"));
 else if(pel)h0="<div class='zc fa pel213' style='--c:"+colr+"'>"+face213(c,pel,tx,false,co,keyword)+"</div>"+h0.slice(h0.indexOf("<p class='bt'>"));
 if(asHtml)return h0.split("<p class='bt'>")[0];if(pv){$("pv").innerHTML=h0.slice(0,h0.indexOf("<p class='bt'>"));$("pv").style.display="block";return}$("ov").className="";$("ovb").innerHTML=h0;$("ov").style.display="flex"}
function sideR(){if(!G)return;const me=G.p[0];
 let b="<small class='phl'>"+(G.turn?"🤖 "+tr("Tour adverse"):G.phase==1?"⚔️ "+tr("Phase d’attaque"):"🃏 "+tr(G.phase==2?"Phase principale 2":"Phase principale"))+"</small>";
 const wide=!!(G.block||(G.decl&&G.decl.size&&!G.turn));
 if(G.block&&!G.over){const n=Object.keys(G.block.by).length;if(!(G.intro&&G.tut===5))b+="<button class='g' data-a='noblock'>"+tr("Ne pas bloquer")+"</button>";b+="<button data-a='bok'"+(n?"":" disabled")+">🛡️ "+tr("Valider ({0})",n)+"</button>"}
 else if(G.decl&&G.decl.size&&!G.turn&&!G.over){if(!G.intro)b+="<button class='g' data-a='dno'>"+tr("Annuler")+"</button>";b+="<button data-a='dgo'>⚔️ "+tr("Attaquer ({0})",G.decl.size)+"</button>"}
 else if(G.stg&&!G.over){b+="<button class='g' data-a='stgno'>"+tr("Passer l’effet")+"</button>"}
 else if(!G.turn&&!G.over&&!G.mull&&!G.cast&&!G.busy){b+="<button data-a='end'"+(mustPlay()?" class='wait3' aria-disabled='true'":idleNow()?" class='endp'":"")+">"+tr("Fin de tour")+"</button>"}
 if(G.mull&&!G.over)b+="<button data-a='keep'>"+tr("Garder la main")+"</button><button class='g' data-a='mull'"+(me.hsz<=3?" disabled":"")+">"+tr("Reprendre {0} cartes",me.hsz-1)+"</button>";$("side").innerHTML=b;{const ft=$("foot");if(ft&&ft.classList)ft.classList.toggle("mul",!!((G.mull||wide)&&!G.over))}{const big=!G.turn&&!G.over&&!G.att&&!G.block&&!G.cast,hn=me.hand.length,w=big?68:44,av=($("hand").clientWidth||364)-42,ov=hn>1?Math.min(0,(av-hn*w-(hn-1)*4)/(hn-1)):0;if(G.cast||G.att||G.turn||G.block||G.over||G.stg)HU=false;$("hand").className="row"+(big?" big":"")+(HU||G.mull?" up":"");$("hand").style.cssText="--ov:"+ov.toFixed(1)+"px";[...($("hand").children||[])].forEach((ch,i)=>{if(!ch.style||!ch.style.setProperty)return;const o=i-(hn-1)/2,stp=hn>1?Math.min(4,26/(hn-1)):0;ch.style.setProperty("--rt",(o*stp).toFixed(1)+"deg");ch.style.setProperty("--ty",(o*o*1.5).toFixed(1)+"px")});{const m=Math.max(3,G.p[0].board.length,G.p[1].board.length),bd=$("board"),W=(bd.clientWidth||360)-6;
 const setC=c=>{window.CWV=c;if(bd.style&&bd.style.setProperty)bd.style.setProperty("--cw",c+"px");["el","pl"].forEach(id=>{const e=$(id),n=[...(e.children||[])].filter(x=>x.id!="dkb"&&x.id!="enemyDeck").length+(id=="pl"?1:2);e.style.cssText="--lw:"+Math.min(Math.round(c*.74),Math.floor(((e.clientWidth||360)-10-(n-1)*3)/Math.max(n,1)))+"px"})};
 let c=Math.max(40,Math.min(120,Math.floor((W-(m-1)*3)/m)));setC(c);
 if(bd.scrollHeight!=null&&bd.clientHeight){let g=0;while(c>40&&bd.scrollHeight>bd.clientHeight+1&&g++<60){c-=2;setC(c)}}}}}
function pilesR(){if(!G)return;const me=G.p[0];
 $("piles").innerHTML="<button class='pile dp' data-a='disc' aria-label='Défausse ("+me.disc.length+")'><svg aria-hidden='true' viewBox='0 0 26 28' fill='#26170e' stroke='#ecc677' stroke-width='1.5' stroke-linejoin='round'><rect x='3' y='3' width='15' height='21' rx='2.5' transform='rotate(-12 10 14)'/><rect x='8' y='4' width='15' height='21' rx='2.5' transform='rotate(7 15 14)'/><path d='M15.5 9v10m-4-4 4 4 4-4' fill='none' stroke-linecap='round'/></svg></button>"}
function showDisc(sd){if(!G)return;const L=G.p[sd].disc;$("ov").className="";
 $("ovb").innerHTML="<h2>"+tr("Défausse")+"</h2><div class='chips'><button data-a='discs' data-s='0' class='"+(sd==0?"on":"")+"'>"+tr("La mienne")+" ("+G.p[0].disc.length+")</button><button data-a='discs' data-s='1' class='"+(sd==1?"on":"")+"'>"+tr("Adverse")+" ("+G.p[1].disc.length+")</button></div>"+(L.length?"<div class='gc'>"+[...L.keys()].reverse().map(i=>{const c=L[i];return cardH(mini(c),"xd"+sd+"_"+i,(c.sp?"sp ":""),c.land?"":guideCost283(c))}).join("")+"</div>":"<p>"+tr("La défausse est vide.")+"</p>")+"<p class='bt'><button data-a='zclose'>"+tr("Fermer")+"</button></p>";$("ov").style.display="flex"}
/* ===== plateau vivant : chaque énergie Feu, Air, Terre, Eau ajoute sa couche ; deux éléments fusionnent (désert, orage, terre brûlée, vapeur, givre, forêt). ===== */
const fitN=()=>{document.querySelectorAll(".c .hd .n,.zc.paper219 .zn,.full213 .title213").forEach(n=>{if(n.dataset.fw===n.textContent+"|"+n.clientWidth)return;n.style.fontSize="";const w=n.clientWidth;if(!w)return;const b=parseFloat(getComputedStyle(n).fontSize);let f=b;if(n.scrollWidth>w){f=Math.max(b*.45,b*w/n.scrollWidth*.95);n.style.fontSize=f+"px";while(n.scrollWidth>w&&f>b*.45){f-=.25;n.style.fontSize=f+"px"}}n.dataset.fw=n.textContent+"|"+n.clientWidth})};
let fitQ=0;new MutationObserver(()=>{if(fitQ)return;fitQ=requestAnimationFrame(()=>{fitQ=0;try{fitN()}catch(e){}})}).observe(document.documentElement,{childList:true,subtree:true});addEventListener("resize",()=>requestAnimationFrame(fitN));
const fmCost=id=>{const p=String(id).split(":"),src=p[0]=="ty"?"ele":p[0]=="fm"?p[1]:null,t=p[0]=="ty"?p[1]:p[2],n=src&&cardById("n:"+src),T=TYP[t];if(!n||!T)return"";if(src==="esp")return spiritCost(t);const k=formCost(n,t)||0;if(!T.k)return boardCost252(k>1?{any:k-1,[t]:1}:{[t]:1});const o=T.k?{[T.maj]:1,[T.els.find(e=>e!=T.maj)]:1}:{[t]:1},r=k-Object.keys(o).length;if(r>0)o.any=r;return boardCost252(o)};
const ENS={feu:"M50,14 L88,82 L12,82Z",eau:"M12,18 L88,18 L50,86Z",air:"M50,14 L88,82 L12,82Z M22,56 H78",terre:"M12,18 L88,18 L50,86Z M22,44 H78"};
const DBK={feu:"#ff6a3d",eau:"#3aa6ff",terre:"#b5793f",air:"#e9f1fa"},DBO=["feu","eau","terre","air"],DBM={"eau+feu":"#b66ad6","feu+terre":"#d8502c","air+feu":"#ffd60a","eau+terre":"#7ea548","air+eau":"#97dcf7","air+terre":"#c9a15a"},DBN={"eau+feu":"#7a3a8c","feu+terre":"#8a3018","air+feu":"#ffd000","eau+terre":"#46602a","air+eau":"#4f9cc0","air+terre":"#a8823f"};
const dblSt=els=>{if(!els||els.length<2||els[0]==els[1])return"";const o=[...els].sort((x,y)=>DBO.indexOf(x)-DBO.indexOf(y));return";--x:"+DBK[o[0]]+";--y:"+DBK[o[1]]+";--m:"+(DBM[[...els].sort().join("+")]||"#fff")+";--n:"+(DBN[[...els].sort().join("+")]||"#4a4258")+([...els].sort().join("+")=="air+feu"?";--k1:75%;--k2:40%":"")};
function enSym(els,board=false){
 const elements=DBO.filter(e=>els.includes(e));
 // Les deux tracés partagent le même repère. Les animations passent devant les deux contours.
 const shape=(e,width=elements.length>1?8:9)=>" d='"+ENS[e]+"' fill='none' stroke-width='"+width+"' stroke-linejoin='round' stroke-linecap='round'/>";
 const contours=elements.map(e=>"<path data-energy='"+e+"' stroke='#f7f9ff'"+shape(e)).join("");
 // Foudre et Bois : même triangle pour les deux éléments. Tracé large dessous, fin dessus, pour voir les deux couleurs.
 const same=["feu+air","eau+terre"].includes(elements.join("+"));
 const pulses=board?elements.map((e,i)=>"<path class='pulse227 "+e+"' pathLength='1' style='stroke:"+spendTint[e]+"'"+(same?shape(e,i?6:13):shape(e))).join(""):"";
 return "<span class='esy'><svg viewBox='0 0 100 100' preserveAspectRatio='xMidYMid meet'>"+contours+pulses+"</svg></span>"
}
// La séparation suit l’espace disponible entre les deux lignes de créatures.
function placeDivider(){
 const a=$("eb").getBoundingClientRect(),b=$("pb").getBoundingClientRect();
 const board=$("board");
 board.style.setProperty("--duel-mid",Math.round((a.bottom+b.top)/2)+"px");
 board.style.setProperty("--duel-gap",Math.max(0,Math.min(30,b.top-a.bottom-2))+"px")
}
addEventListener("resize",()=>{if(G)placeDivider()});

// Annonces de fusion indépendantes du décor du plateau.
const fusionLabels={TA:"Fusion : désert",AF:"Fusion : orage",TF:"Fusion : terre brûlée",EF:"Fusion : vapeur",EA:"Fusion : givre",ET:"Fusion : forêt"};
const previousPairs=[null,null];
function resetPairs(){previousPairs.fill(null)}
function showFusionNotice(i,p){
 let b=$("dvban");
 if(!b){b=document.createElement("div");b.id="dvban";document.body.appendChild(b)}
 const r=$(i?"eb":"pb").getBoundingClientRect();
 b.textContent=tr(fusionLabels[p]);b.style.top=(r.top+r.height/2)+"px";
 b.className="";void b.offsetWidth;b.className="go"
}
function updateFusionNotices(){
 if(!G)return;
 placeDivider();
 G.p.forEach((player,i)=>{
  if(!i&&G.union?.talk)return; // L’annonce attend la fin de la réplique, comme l’animation.
  const elements=new Set(player.lands.map(l=>l.el));
  const [t,a,f,e]=["terre","air","feu","eau"].map(k=>elements.has(k));
  const now=[t&&a&&"TA",t&&f&&"TF",a&&f&&"AF",e&&f&&"EF",e&&a&&"EA",e&&t&&"ET"].filter(Boolean);
  const old=previousPairs[i];
  previousPairs[i]=now;
  if(!old)return;
  const added=now.find(p=>!old.includes(p)&&!(p==="TF"&&a)&&(!e||p.startsWith("E")));
  if(added)showFusionNotice(i,added)
 })
}
function poseFx(){if(!G)return;const me=G.p[0],nl=me.lands.length,ids=me.board.map(c=>c.id);if(G.mull||!G.lps){G.lps={nl,ids};return}const o=G.lps,nw=ids.filter(x=>!o.ids.includes(x));G.lps={nl,ids};if(nl>o.nl||nw.length){HAP(1);setTimeout(()=>{if(!G)return;nw.forEach(id=>lring(document.querySelector('#pb .c[data-k="b'+id+'"]')));if(nl>o.nl)lring(document.querySelector('#pl .lstack[data-ixs*=",'+(nl-1)+',"] .c'))},300)}}
function fxPost(){if(!G)return;poseFx();if(!G.lhp||G.mull)G.lhp=[G.p[0].hp,G.p[1].hp];[["eh",1],["ph",0]].forEach(([id,i])=>{const hp=G.p[i].hp,d=hp-G.lhp[i];if(d<0){const el=$(id);if(el.classList)el.classList.add("hit");if(i==0){hurtV();HAP(2)}}if(d&&document.body.appendChild){const el=$(id),rc=el.getBoundingClientRect?el.getBoundingClientRect():null;if(rc&&rc.width){const f=document.createElement("span");f.className="hfl"+(d>0?" g":"");f.textContent=(d>0?"+":"")+d;f.style.left=(rc.x+rc.width*.3)+"px";f.style.top=(i==1?rc.y+rc.height-4:rc.y-30)+"px";document.body.appendChild(f);setTimeout(()=>f.remove(),1150)}}G.lhp[i]=hp});
 (G.gh||[]).forEach(g=>{try{if(!g.el||!g.rc||!g.rc.width||!document.body.appendChild)return;const n=g.el;n.removeAttribute("data-k");n.classList.remove("rdy","sel","tg","fxin","hit");n.style.cssText="position:fixed;left:"+g.rc.x+"px;top:"+g.rc.y+"px;width:"+g.rc.width+"px;height:"+g.rc.height+"px;margin:0;z-index:56;pointer-events:none";document.body.appendChild(n);const t=g.i==0?document.querySelector("#piles .dp"):$("eh"),tr2=t&&t.getBoundingClientRect?t.getBoundingClientRect():{x:innerWidth-40,y:g.i?0:innerHeight,width:30,height:30};const dx=tr2.x+tr2.width/2-(g.rc.x+g.rc.width/2),dy=tr2.y+tr2.height/2-(g.rc.y+g.rc.height/2);if(n.animate){n.animate([{transform:"none",filter:"none"},{transform:"translateY(-10px) scale(1.05) rotate(-4deg)",filter:"grayscale(.6) brightness(1.3)",offset:.25},{transform:"translate("+dx+"px,"+dy+"px) scale(.22) rotate(25deg)",opacity:.2,filter:"grayscale(1)"}],{duration:700,easing:"ease-in",fill:"forwards"});setTimeout(()=>n.remove(),720)}else n.remove()}catch(e){}});G.gh=[]}
const mixH=(a,b,p)=>{const h=x=>[1,3,5].map(i=>parseInt(x.substr(i,2),16)),A=h(a),B=h(b);return"#"+A.map((v,i)=>Math.round(v*p+B[i]*(1-p)).toString(16).padStart(2,"0")).join("")};
// Dos des cartes à deux éléments : dégradé diagonal et symbole de la fusion.
let backSerial=0;
const backFor=els=>{const u=[...new Set(els||[])];if(u.length!=2)return MIR_BACK;const o=u.sort((x,y)=>DBO.indexOf(x)-DBO.indexOf(y)),k=[...u].sort().join("+"),K="fb"+(++backSerial),S=DBS[k]||[DBK[o[0]],DBK[o[1]]];const P=o.map(e=>"<path d='"+ENS[e]+"' transform='translate(10.5 21) scale(.19)' fill='none' stroke='url(#"+K+"s)' stroke-width='9' stroke-linejoin='round' stroke-linecap='round'/>").join("");return"<span class='mirBack fusionBack'><svg viewBox='0 0 40 56'><defs><linearGradient id='"+K+"g' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='"+DBK[o[0]]+"'/><stop offset='1' stop-color='"+DBK[o[1]]+"'/></linearGradient><linearGradient id='"+K+"r' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='"+mixH(DBK[o[0]],"#15171e",.45)+"'/><stop offset='1' stop-color='"+mixH(DBK[o[1]],"#15171e",.45)+"'/></linearGradient><linearGradient id='"+K+"s' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='"+S[0]+"'/><stop offset='1' stop-color='"+S[1]+"'/></linearGradient></defs><rect x='.9' y='.9' width='38.2' height='54.2' rx='5' fill='url(#"+K+"r)' stroke='url(#"+K+"g)' stroke-width='1.8'/><rect x='.3' y='.3' width='39.4' height='55.4' rx='5.5' fill='none' stroke='#00000040' stroke-width='.5'/>"+P+"<text x='20' y='10' font-size='5' text-anchor='middle' fill='#f3e3b0' font-family='Georgia'>MIR</text></svg></span>"};
const DBS={"air+feu":["#fff27a","#ffb300"],"eau+terre":["#9be37a","#2f8f3a"]};
function heroMaxHP(p){
 // Même référence pour les soins et la jauge, y compris les anciennes parties.
 const i=p===G.p[1]?1:0;
 const base=p.lifeStart??(!i?20:G.mini?2:G.intro===3?3:G.map?enemyHP207(G.map.e,G.map.i):20);
 return Math.max(1,base,p.hp,p.lifePeak||0)
}
function healHero(p,n){if(G.over||p.hp<=0)return;p.hp=Math.min(heroMaxHP(p),p.hp+n)}
// Gain de PV qui peut dépasser le maximum : le maximum suit alors les PV.
function boostHero(p,n){if(G.over||p.hp<=0)return;p.hp+=n;p.lifePeak=heroMaxHP(p)}
function lifeBar225(i){
 const p=G.p[i],hp=Math.max(0,p.hp),old=Math.max(0,G.lhp?.[i]??hp);
 // Les anciennes sauvegardes ne stockaient pas les PV de départ.
 const base=p.lifeStart??(!i?20:G.mini?2:G.intro===3?3:G.map?enemyHP207(G.map.e,G.map.i):20);
 const max=heroMaxHP(p);p.lifePeak=max;
 p.lifeStart=base;
 const ratio=hp/max;
 const color=ratio<=.25?"#c32625":ratio<=.5?"#c4780c":"#22864a";
 const move=old!==hp&&!G.mull&&motion204();
 const label=i?"Points de vie adverses":"Tes points de vie";
 return "<b class='ehp"+(move?" lifeMove225":"")+"' role='meter' aria-label='"+label+"' aria-valuemin='0' aria-valuemax='"+max+"' aria-valuenow='"+hp+"' aria-valuetext='"+hp+" PV sur "+max+"' style='--life:"+color+";--old:"+Math.min(1,old/max)+";--ratio:"+ratio+"'>"+hp+" PV"+"</b>"
}
function r(){const me=G.p[0],en=G.p[1];$("mb").textContent="☰ "+tr("Menu");$("xp").innerHTML=barH();$("el").innerHTML=lh(en,1)+"<div class='pile dkb enemyDeck' id='enemyDeck' aria-label='Pioche adverse'><div class='stk'>"+(en.deck.length?MIR_BACK:"")+"</div><b>"+en.deck.length+"</b></div>";$("pl").innerHTML=lh(me,0)+"<div class='pile dkb' id='dkb' data-a='deckinfo'"+(G.nodk?" style='visibility:hidden'":"")+"><div class='stk'>"+(me.deck.length?playerBack(M.els):"")+"</div><b>"+me.deck.length+"</b></div>";
 $("eh").className="hero"+((G.decl&&G.decl.size&&!G.over)||tgs()=="ech"&&!fourthLocked()?" tg":"");$("ph").className="hero"+(SV.avatar==="f"?" f212":"")+(tgs()=="mch"?" tg":"");
 const boss210=G.map&&!G.map.region&&isBoss(G.map.i),x210=G.map&&(G.map.x||G.map.e)||en.els[0],name210=boss210?bossN(x210,bossK(G.map.i)).replace("👹 ",""):G.map?tr(enNm()):G.prof?"Le professeur":tr("Adversaire");
 const src210=ART[slug(name210)]||ART[slug(moName("pel",en.els[0]))]||portraits210["petit-elementaire-d-air"];
 const face210=boss210&&G.map.i<9?bossPortrait209(x210,G.map.i):"<img draggable='false' alt='' src='art/"+src210+"'>";
 $("eh").innerHTML="<button class='mn' data-a='pause' aria-label='Menu'>☰</button><button class='mn' data-a='lg' aria-label='Journal'>📜</button>"+lifeBar225(1)+"<div class='face210'>"+face210+"</div><span class='enm'>"+esc(name210)+"</span><small><div class='mana210'>"+mn(en)+"</div><i class='handBack' aria-label='Cartes en main'>"+MIR_BACK+"</i>"+en.hand.length+"</small>";
 $("ph").innerHTML="<div class='player210'><span>"+esc(pname())+"</span>"+lifeBar225(0)+"</div><small>"+mn(me)+"</small>";
 const BAD=(h,t)=>t?h.replace(/<\/div>$/,"<span class='cbad'>"+t+"</span></div>"):h,SH=G.show||[],AT=G.block?G.block.att:G.atkE?[...G.atkE]:[];
 $("eb").innerHTML=en.board.map(c=>{const ai=AT.indexOf(c.id),si=SH.findIndex(x=>(x.bs||[]).includes(c)),bb=false;return BAD(cardH(c,"e"+c.id,(recent(awakened,c)?"awake203 ":"")+(c.fz?"fz ":"")+(ai>=0&&!(G.fxd&&G.fxd.has(c.id))?"atkE ":"")+(si>=0?"blkE ":"")+((tgs()=="ec"||tgs()=="ech")&&(!fourthLocked()||c===fourthTarget())||(G.block&&G.block.sel!=null&&ai>=0&&!bb)?"tg":""),""),ai>=0?"⚔️"+(AT.length>1?ai+1:""):si>=0?"🛡️"+(SH.length>1?si+1:"") :c.resting&&!c.fz?"💤":"")}).join("");
 $("pb").innerHTML=me.board.map(c=>{const dc=G.decl&&G.decl.has(c.id),si=SH.findIndex(x=>x.a===c),ba=G.block&&G.block.by[c.id]!=null?G.block.by[c.id]:null,bi=ba!=null?AT.indexOf(+ba):-1;return BAD(cardH(c,"b"+c.id,(recent(awakened,c)?"awake203 ":"")+(c.fz?"fz ":"")+((c.can&&!G.turn&&!G.cast&&!G.atkd&&!dc)||(G.block&&canBlk(c)&&ba==null)||tgs()=="mc"||tgs()=="mch"?"rdy ":"")+((dc||si>=0)&&!(G.fxd&&G.fxd.has(c.id))?"atk ":"")+(ba!=null?"blk ":"")+(G.block&&G.block.sel==c.id?"sel":""),""),dc?"⚔️"+(!NW&&risky(c)?"⚠️":""):si>=0?"⚔️"+(SH.length>1?si+1:""):ba!=null?"🛡️"+(AT.length>1?bi+1:"") :c.resting&&!c.fz?"💤":"")}).join("");
 if(G.stage230)$(G.stage230.i?"eb":"pb").insertAdjacentHTML("beforeend",G.stage230.stage);
 $("hand").innerHTML=me.hand.map((c,i)=>cardH({...mini(c),d:c.fx?+(i*.07).toFixed(2):0},"h"+i,(c.fx?"drw ":"")+(G.dh&&G.dh.has(c)?"hid ":"")+(c.sp?"sp ":"")+(!G.mull&&(c.land?me.landDone:!canPayC(me,c)||(c.sp&&noUse(me,c)))?"off ":okC(me,c)?"ok ":"")+(G.sel.includes(i)?"sel":""),c.land?"":guideCost283(c))).join("");me.hand.forEach(c=>c.fx=null);
 me.hand.forEach(c=>c.fx=null);
 let b="";G.sel=G.sel.filter(i=>me.hand[i]);const s=G.sel;
 if(s.length==1){const c=me.hand[s[0]];b+="<button class='g' data-a='desel'>"+tr("Annuler")+"</button>";b+=c.land?"<button data-a='land'"+(me.landDone?" disabled":"")+">"+tr("Poser l’énergie")+"</button>":c.sp?"<button data-a='cast'"+(!canPayC(me,c)?" disabled":"")+">"+tr("Lancer ({0})",costTxt(costOf(c)))+"</button>":"<button data-a='play'"+(!canPayC(me,c)||me.board.length>=5?" disabled":"")+">"+(pairForm(c.id)&&new Set(me.lands.filter(l=>!l.t).map(l=>l.el)).size>1?"Choisir la forme":tr("Jouer ({0})",costTxt(costOf(c))))+"</button>"}
 if(G.cast)b="<button class='g' data-a='nocast'>"+tr("Annuler")+"</button>";if(G.mull)b="";$("bar").innerHTML=b;$("msg").textContent=(G.turn&&!G.block)?tr("Tour de l’adversaire…"):G.msg}
const canBlk=b=>!b.fz&&b.h>0&&!b.bk&&!b.nob,canBlkA=(b,a)=>canBlk(b)&&(!a||a.ab!="cam"&&(!(a.kw=="vol"||a.dg=="vol")||b.kw=="vol"||b.dg=="vol"||b.kw=="por"));
function endBlock(b){if(!G)return;if(b)b.bk=true;const f=G.blockRes;G.block=null;G.blockRes=null;if(f)f(b)}
function aiBlock(c,t,lethal){const en=G.p[1],cand=en.board.filter(b=>canBlkA(b,c));if(!cand.length||c.ab=="cam")return null;
 const surv=cand.filter(b=>dmg(c,b)<b.h),best=a=>a.sort((x,y)=>(dmg(y,c)>=c.h)-(dmg(x,c)>=c.h)||(y.a+y.h)-(x.a+x.h))[0];
 if(t=="hero"){if(lethal||en.hp<=c.a)return best(surv.length?surv:cand);const k=surv.filter(b=>dmg(b,c)>=c.h);return k.length?best(k):null}
 if(dmg(c,t)>=t.h){const k=surv.filter(b=>dmg(b,c)>=c.h);if(k.length)return best(k);return surv.length?best(surv):null}
 return null}
function noUse(p,c){const o=G.p[p===G.p[0]?1:0],hurt=p.board.some(x=>x.h<x.mh);
 switch(c.id){case"ren":return !hurt&&p.hp>=heroMaxHP(p)?"Rien à soigner : ni toi ni tes créatures n’êtes blessés.":"";case"plu":return (G.prof&&p===G.p[0])||hurt||(G.p[0]===p?G.p[1]:G.p[0]).board.length?"":"Aucune cible : pas de créature adverse ni d’allié blessé.";
 case"car":case"fou":case"mur":case"tem":return p.board.length?"":"Tu n’as aucune créature en jeu.";
 case"nue":case"cou":case"cyc":case"tmp":case"gel":case"bou":case"eru":return o.board.length?"":"L’adversaire n’a aucune créature en jeu.";}return""}
const drawTxt=n=>n>0?" "+tr(n>1?"Tu pioches {0} cartes.":"Tu pioches 1 carte.",n):"";
function canDo(){const me=G.p[0];if(!G.atkd&&me.board.some(c=>c.can&&c.h>0))return true;return canPlay()}
function okC(me,c){if(G.turn||G.mull||G.over)return false;if(c.land)return!me.landDone;if(!canPayC(me,c))return false;if(c.sp)return!noUse(me,c)&&!(c.tg=="ec"&&!G.p[1].board.length)&&!(c.tg=="mc"&&!me.board.length);return me.board.length<5}
function canPlay(){const me=G.p[0];if(!me.landDone&&me.hand.some(c=>c.land))return true;
 for(let i=0;i<me.hand.length;i++){const c=me.hand[i];if(c.land)continue;if(c.sp){if(canPayC(me,c)&&!noUse(me,c)&&!(c.tg=="ec"&&!G.p[1].board.length)&&!(c.tg=="mc"&&!me.board.length))return true}else if(canPayC(me,c)&&me.board.length<5)return true;}return false}
const idleNow=()=>!!(G&&!G.turn&&!G.over&&!G.mull&&!G.busy&&!G.cast&&!G.block&&!G.stg&&!G.decl&&!PK&&!canDo());
const aaNow=()=>false&&!!(G&&!G.turn&&!G.over&&!G.mull&&!G.busy&&!G.cast&&!G.block&&!G.stg&&!G.decl&&!G.show&&!PK&&!G.atkd&&!G.aa&&!G.tut&&!G.mini&&G.p[0].board.some(c=>c.can&&c.h>0)&&(G.p[0].unb||!G.p[1].board.some(canBlk))&&!canPlay());
let AA=null;function autoAtk(){clearTimeout(AA);AA=null;if(!aaNow())return;AA=setTimeout(()=>{AA=null;if(!aaNow())return;if($("ov").style.display=="flex"||$("tu").style.display=="block"||$("home").style.display=="flex"||$("pv").style.display==="block"||D){autoAtk();return}const me=G.p[0];G.aa=1;G.decl=new Set(me.board.filter(c=>c.can&&c.h>0).map(c=>c.id));G.msg=tr(me.unb?"Tes créatures sont imblocables : attaque automatique !":"Aucun bloqueur adverse : attaque automatique !");r();setTimeout(()=>{if(G&&G.decl&&!G.turn&&!G.over)playerAttack()},1100)},1200)}
let AE=null;function autoEnd(){clearTimeout(AE);AE=null;if(G&&(G.mini||G.intro))return;if(!idleNow())return;AE=setTimeout(()=>{AE=null;if(!idleNow())return;if($("ov").style.display=="flex"||$("tu").style.display=="block"||$("home").style.display=="flex"||$("pv").style.display==="block"||D){autoEnd();return}endTurn()},3500)}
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
const DGK={feu:"dgf",eau:"dge",terre:"dgt",air:"dga"};
const MST={mrl:[1,5],drg:[7,7],pes:[1,1],pel:[1,1],ele:[3,3],col:[5,5],esp:[3,3]},ESPN={bois:"Esprit de la forêt",feu:"Esprit du feu",eau:"Esprit de l’eau",terre:"Esprit de la terre",air:"Esprit de l’air"};
const TYP={feu:{d:"de feu",els:["feu"],cf:"etn",em:"💥",cl:"Colosse de flammes",tp:"Tempête de feu"},eau:{d:"d’eau",els:["eau"],cf:"res",em:"🌊",cl:"Colosse des abysses",tp:"Tempête des eaux"},terre:{d:"de terre",els:["terre"],cf:"rac",em:"🗿",cl:"Colosse de granit",tp:"Tempête tellurique"},air:{d:"d’air",els:["air"],cf:"raf",em:"🌀",cl:"Colosse des vents",tp:"Tempête des vents"},
 glace:{d:"de glace",k:"air+eau",maj:"eau",ab:"gel",em:"🧊",tp:"Tempête de neige"},vapeur:{d:"de vapeur",k:"eau+feu",maj:"feu",ab:"vap",em:"♨️"},sable:{d:"de sable",k:"air+terre",maj:"terre",ab:null,cf:"ave",em:"⏳"},
 foudre:{d:"de foudre",k:"air+feu",maj:"air",ab:"cha",em:"⚡"},lave:{d:"de lave",k:"feu+terre",maj:"feu",ab:"mag",em:"🌋",tp:"Tempête de cendres"},bois:{d:"de bois",k:"eau+terre",maj:"terre",ab:"veg",em:"🪵",tp:"Tempête de boue"}};
Object.keys(TYP).forEach(t=>{const T=TYP[t];if(T.k)T.els=T.k.split("+")});
function typeOf(al){const es=Object.keys(al||{}).filter(e=>al[e]>0);if(es.length==1)return es[0];if(es.length!=2)return null;const k=key(es[0],es[1]),mj=al[es[0]]>al[es[1]]?es[0]:al[es[1]]>al[es[0]]?es[1]:null;if(!mj&&al[es[0]]!==1)return null;return Object.keys(TYP).find(t=>TYP[t].k==k)||null}
function tyHow(t,id){const T=TYP[t];if(!T.k&&openForm(id)){const n=(id?cardById("n:"+id).cost:3)-1;return tr("Une énergie {0} et "+({1:"une énergie",2:"deux énergies",4:"quatre énergies",6:"six énergies"})[n]+" au choix.",EL[t][1])}if(!T.k)return tr("Obtenu en payant uniquement avec de l’énergie {0}.",EL[t][1]);const [a,b]=T.els;if(pairForm(id))return tr("Fusion avec le terrain {0} ({1} + {2}).",DL[T.k][0],EL[a][1],EL[b][1]);return tr("Obtenu en payant avec les énergies {0} et {1}, l’une majoritaire : par exemple {2} ou {3}.",EL[a][1],EL[b][1],EL[a][1]+EL[a][1]+EL[b][1],EL[b][1]+EL[b][1]+EL[a][1])}
function moName(id,t){const T=TYP[t];if(id=="mrl")return({feu:"Mur de feu",eau:"Mur d’eau",terre:"Mur de pierre",air:"Mur de vent"})[t]||"Mur "+T.d;if(id=="drg")return CREA[t]?CREA[t][2][0]:"Dragon "+T.d;if(id=="pes")return({feu:"Petit esprit du feu",eau:"Petit esprit de l’eau",terre:"Petit esprit de la terre",air:"Petit esprit de l’air"})[t]||"Petit esprit "+T.d;if(id=="esp")return ESPN[t]||"Esprit "+T.d;if(id=="pel")return"Petit élémentaire "+T.d;if(id=="ele")return"Élémentaire "+T.d;if(id=="col")return T.cl||"Colosse "+T.d;return T.tp||"Tempête "+T.d}
// Une forme sans illustration reprend celle de sa carte neutre en attendant la sienne.
function withForms(art){
 for(const t of Object.keys(TYP))for(const [id,base] of [["mrl","mur"],["tmp","tempete"]])art[slug(moName(id,t))]??=art[base];
 return art
}
withForms(ART);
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
const PESI={feu:"🕯️",eau:"🫧",terre:"🥌",air:"🍃"},PST={feu:[1,1],air:[1,1],eau:[1,2],terre:[1,2]},PLT={feu:[2,1],air:[2,1],eau:[1,3],terre:[1,3]},pesSt=t=>TYP[t]?.k?[2,2]:PST[t]||MST.pes,pelSt=t=>PLT[t]||MST.pel,KW={feu:"cha",air:"vol",terre:"pie",eau:"vdv"},FKW={"air+feu":"ini","eau+terre":"reg"},FP={"air+eau":"gel","eau+feu":"cam","air+terre":"bcl","feu+terre":"tox"},kwOf=t=>{const T=TYP[t];return T?(T.k?FKW[T.k]||null:KW[t]):null},fpOf=t=>{const T=TYP[t];return T&&T.k?FP[T.k]:null},shield=c=>{let h=c.h;c.sh=true;Object.defineProperty(c,"h",{get:()=>h,set:v=>{if(v<h&&c.sh){c.sh=false;return}h=v},enumerable:true,configurable:true});return c},kwAdj=(k,a,h)=>[a,h],kwSet=(m,t)=>{m.kw=kwOf(t);const q=kwAdj(m.kw,m.a,m.h);m.a=q[0];m.h=m.mh=m.lh=q[1];if(m.ab=="bcl")shield(m);return m};
const drgAb=t=>({ab:fpOf(t),dg:kwOf(t)=="vol"?undefined:"vol",kw:kwOf(t)});
function morphC(c,t,al){if(c.id=="mrl"){const T=TYP[t],m=mkC(moName("mrl",t),T.els,1,5,"def",[c],{...al});m.def=true;m.kw="por";m.ico="🧱";m.ty=t;m.rar=1;return m}if(c.id=="drg"){const T=TYP[t],nm=moName("drg",t),x=drgAb(t),m=mkC(nm,T.els,7,7,x.ab,[c],{...al});m.dg=x.dg;m.ico=CE[nm]||"🐉";m.ty=t;m.rar=4;return kwSet(m,t)}if(c.id=="pes"){const T=TYP[t],st=pesSt(t),m=mkC(moName("pes",t),T.els,st[0],st[1],"dra",[c],{...al});m.ico=PESI[t]||T.em;m.ty=t;m.rar=0;return m}if(c.id=="esp"){const T=TYP[t],nm=moName("esp",t),m=mkC(nm,T.els,3,3,"dra",[c],{...al});m.ico=CE[nm]||T.em;m.ty=t;m.rar=1;return m}const T=TYP[t],pl=c.id=="pel",st=pl?pelSt(t):MST[c.id],m=mkC(moName(c.id,t),T.els,st[0],st[1],fpOf(t),[c],{...al});m.ico=T.em;m.ty=t;m.rar=pl?0:c.id=="ele"?1:2;return pl&&!T.k?m:kwSet(m,t)}

function doCast(i,idx,t){
 if(i===0)HAP(1);cue("card");
 if(i===1&&G.discovery&&G.p[1].hand[idx]?.cid===G.discovery)delete G.discovery;
 if(i===0&&G.intro===4){
  if(!lessonCard(idx)||G.p[0].hand[idx].cid!==G.lsp||!t||(fourthLocked()&&t!==fourthTarget()))return;
  G.intro=0;G.tut=0;G.allow=null;G.tcur=null;
  tip("À présent, c’est toi qui décides ! Tu peux jouer tes cartes dans l’ordre que tu souhaites et recycler tes énergies.",null,true)
 }
 if(i==0&&G.intro&&(!lessonCard(idx)||!G.p[0].hand[idx].sp))return;const p=G.p[i],c=p.hand[idx],q=paid230.get(c);if(q){paid230.delete(c);if(c.mo)c.ty=q.ty;c.name=spellName230(c,q);p.hand.splice(idx,1);p.disc.push(c);eff(i,c,t,q);cleanup();return}if(c.mo){const al=(i==0&&G.pp)?G.pp:autoFormPayment(p,c);G.pp=null;c.ty=formSelection.get(al)||typeOf(al)||Object.keys(al)[0];c.name=moName(c.id,c.ty);p.hand.splice(idx,1);p.disc.push(c);payAl(p,al);eff(i,c,t);cleanup();return}p.hand.splice(idx,1);p.disc.push(c);const fr=p.lands.map(l=>l.t);pay(p,costOf(c));if(c.id=="sag"){const es=[...new Set(p.lands.filter((l,j)=>l.t&&!fr[j]).map(l=>l.el))].sort();c.name=PNM[es.join("+")]||"Parchemin"}eff(i,c,t);cleanup()}
function endTemp(i){G.p.forEach(p=>p.board.forEach(c=>{if(c.kw=="reg"&&c.h>0&&c.h<c.mh)c.h=c.mh}));G.p[i].board.forEach(c=>{delete c.tini;if(c.tb){c.a-=c.tb;c.tb=0}if(c.bln){c.a+=c.bln;c.bln=0}});G.p[1-i].board.forEach(c=>{if(c.nob){c.nob--;if(!c.nob)delete c.nob}})}
function castStart(){if(G.intro&&!lessonCard(G.sel[0])){tip("Joue d’abord la carte éclairée.","h"+G.sel[0]);G.sel=[];r();return}const me=G.p[0],idx=G.sel[0],c=me.hand[idx];G.sel=[];if(!c||!c.sp||!canPayC(me,c))return;const nu=noUse(me,c);if(nu){G.msg=tr("{0} : rien à faire pour l’instant.",tr(c.name))+" "+tr(nu);return}
 if(!c.tg){const go=()=>{const h0=me.hand.length;doCast(0,idx,null);G.msg=tr("Tu lances {0}.",tr(c.name))+(c.id=="sei"?" X = "+G.lx:"")+drawTxt(me.hand.length-(h0-1))};{const g=G;G.busy=true;syncProspectorGuide();spellFx(0,c,null).then(()=>{if(G!==g)return;G.busy=false;go();
  if(g.prof&&c.id==="plu"&&me.disc.includes(c))return finishRainLesson();
  r()});return}}
 const ok=c.tg=="ec"?G.p[1].board.length:c.tg=="mc"?me.board.length:1;if(!ok){G.msg=tr("Aucune cible pour {0}.",tr(c.name));return}
 G.cast={idx};G.msg=tr("Choisis la cible de {0} (cibles entourées).",tr(c.name))}
function castConfirm(tk){if(fourthLocked()&&tk!=="e"+fourthTarget()?.id){tip("Vise l’Élémentaire 3/3.");return}const me=G.p[0],en=G.p[1],c=me.hand[G.cast.idx];if(!c)return;const tn=tk=="eh"?tr("le héros adverse"):tk=="ph"?tr("ton héros"):tr(((tk[0]=="e"?en:me).board.find(x=>x.id==+tk.slice(1))||{}).name||"");G.ctk=tk;
 $("ov").className="";$("ovb").innerHTML="<h2>"+tr("Lancer {0} ?",tr(c.name))+"</h2><p>"+tr("Cible : {0}",tn)+"</p><p class='bt'><button class='g' data-a='cno'>"+tr("Annuler")+"</button><button data-a='cok'>"+tr("Lancer")+"</button></p>";$("ov").style.display="flex"}
function castAt(k){if(fourthLocked()&&k!=="e"+fourthTarget()?.id){tip("Vise l’Élémentaire 3/3.");return}const me=G.p[0],en=G.p[1],c=me.hand[G.cast.idx],tg=c.tg;let t=null;
 if(k=="eh"&&tg=="ech")t="foe";else if(k=="ph"&&tg=="mch")t="me";
 else if(k[0]=="e"&&k!="eh"&&(tg=="ec"||tg=="ech"))t=en.board.find(x=>x.id==k.slice(1));
 else if(k[0]=="b"&&(tg=="mc"||tg=="mch"))t=me.board.find(x=>x.id==k.slice(1));
 if(!t){G.msg=targetAdvice(tg);tip(G.msg,k);return}
 const idx=G.cast.idx;G.cast=null;if(1){const g=G;G.busy=true;spellFx(0,c,t).then(()=>{if(G!==g)return;G.busy=false;doCast(0,idx,t);G.msg=G.stg?stgTxt():tr("Tu lances {0}.",tr(c.name))+(G.note?" "+G.note:"");G.note=null;r()});return}doCast(0,idx,t);G.msg=tr("Tu lances {0}.",tr(c.name))}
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
function click(k){if(G.stg){const S=G.stg;if(S.ks.includes(k)){G.stg=null;if(S.ab=="elc"){zap(0,k);G.msg=G.note}else if(S.ab=="resd"){resDmg(0,k);const n1=G.note;resHeal(0,S.c);G.msg=G.stg?[n1,stgTxt()].filter(Boolean).join(" "):[n1,G.note].filter(Boolean).join(" ")}else{efxDo(0,S.ab,k);G.msg=G.note}G.note=null;r()}else{G.msg=tr(S.ab=="resd"||S.ab=="elc"?"Touche une créature adverse.":S.ab=="res"?"Ressac : touche une créature blessée ou ton héros.":S.ab=="eini"?"Éclair : touche une de tes créatures.":"Racines : touche une autre de tes créatures.");r()}return}
 if(G.block){const B=G.block,me=G.p[0],an=id=>tr((G.p[1].board.find(x=>x.id==id)||{}).name||"");
  if(k[0]=="b"){const b=me.board.find(x=>x.id==+k.slice(1));if(!b||!canBlk(b)){tip("Choisis une créature entourée de vert pour bloquer.",k);return}if(B.by[b.id]!=null){delete B.by[b.id];B.sel=null;G.msg=tr("{0} ne bloque plus.",tr(b.name))}else if(B.att.length==1){const a1=G.p[1].board.find(x=>x.id==B.att[0]);if(!canBlkA(b,a1)){G.msg=tr("{0} ne peut pas bloquer une créature qui vole.",tr(b.name));r();return}B.by[b.id]=B.att[0];B.sel=null;G.msg=tr("{0} bloquera {1}.",tr(b.name),an(B.att[0]))}else{B.sel=b.id;G.msg=tr("Touche maintenant l’attaquant que {0} doit bloquer.",tr(b.name))}r();return}
  if(k[0]=="e"&&k!="eh"&&B.sel!=null){const aid=+k.slice(1);if(B.att.includes(aid)){const b=me.board.find(x=>x.id==B.sel),a1=G.p[1].board.find(x=>x.id==aid);if(b&&!canBlkA(b,a1)){B.sel=null;G.msg=tr("{0} ne peut pas bloquer une créature qui vole.",tr(b.name));r();return}B.by[B.sel]=aid;B.sel=null;G.msg=tr("{0} bloquera {1}.",tr(b?b.name:""),an(aid));r()}}return}
 if(G.over||G.turn||G.busy){if(G.turn)tip("L’ennemi joue. Attends ton tour.",k);return}const me=G.p[0],en=G.p[1];
 if(G.intro&&((k[0]==="h"&&!lessonCard(+k.slice(1)))||(k[0]==="b"&&!iOK("atk")))){tip("Suis l’action éclairée.",k);return}
 if(G.cast){if(k[0]=="h"){G.cast=null;G.pp=null}else{castAt(k);r();return}}
 if(k[0]=="h"){const i=+k.slice(1),x=G.sel.indexOf(i);G.att=null;G.decl=null;if(x>=0)G.sel.splice(x,1);else G.sel=[i]
  const c=me.hand[i];G.msg=G.sel.length==1?(c.land?tr("Énergie : donne 1 énergie {0} par tour. Une seule par tour.",tr(EL[c.el][0]).toLowerCase()):c.sp?tr("{0} (sort) : {1}.",tr(c.name),tr(c.txt)):c.mo?tr(c.name)+(c.txt?" : "+tr(c.txt):""):c.hyb?tr("{0} : {1} attaque, {2} PV. {3}",tr(c.name),c.a,c.h,tr(CB[key(c.els[0],c.els[1])][3])):tr("{0} : {1} attaque, {2} PV.",tr(c.name),c.a,c.h)):G.msg}
 else if(k[0]=="b"){const c=me.board.find(x=>x.id==+k.slice(1));G.sel=[];if(c&&c.can&&!G.atkd){G.decl=G.decl||new Set();if(G.decl.has(c.id)){if(!G.intro)G.decl.delete(c.id)}else G.decl.add(c.id);if(!G.decl.size)G.decl=null;const rk=G.decl&&!NW?[...G.decl].map(id=>me.board.find(x=>x.id==id)).filter(x=>x&&risky(x)):[];G.msg=G.decl?tr("Attaquants : {0}. Touche d’autres créatures prêtes ou « Attaquer ».",G.decl.size)+(rk.length?" ⚠️ "+tr("{0} risque de rejoindre la défausse s’il est bloqué.",rk.map(x=>tr(x.name)).join(", ")):""):tr("Aucun attaquant choisi.")}else if(c){G.msg=tr(c.fz?"{0} est gelé.":G.atkd&&c.can?"Tu as déjà attaqué ce tour.":"{0} ne peut pas encore attaquer.",tr(c.name));tip(c.resting?"Cette créature pourra attaquer à ton prochain tour.":G.msg,k)}}
 else if(G.decl&&k=="eh"){playerAttack();return}
 r()}
async function endTurn(){if(G?.intro&&G.mt&&(!iOK("end")||G.turn||G.busy))return;if(G.prof){
  if(G.over||G.mt!==1||!G.p[0].landDone)return;
  G.sel=[];G.pp=null;endTemp(0);startTurn(0,true);
  G.msg=tr("Pose ta deuxième énergie d’Eau.");banner(tr("Ton tour"));r();return
 }
 const g=G;G.pp=null;G.decl=null;endTemp(0);G.cast=null;G.sel=[];G.att=null;G.turn=1;G.msg=tr("Tour de l’adversaire…");banner(tr("Tour adverse"));r();await sleepA(900);if(G!==g||g.over)return;{const first=!!g.foeFirst;delete g.foeFirst;startTurn(1,first||!!g.rocaille&&g.mt===0)}r();await sleepA(500);if(G!==g||g.over)return;await ai();if(G!==g)return;endTemp(1);if(g.over)return;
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
const SPD=false;
function syncMotion208(){
 DVOFF=mode208==="0"||(mode208==="auto"&&systemReduced208());
 document.documentElement.classList.toggle("dvoff",DVOFF);
 MAPOFF=mapMode208==="0"||(mapMode208==="auto"&&systemReduced208());
 document.documentElement.classList.toggle("mapoff",MAPOFF);
 document.querySelectorAll(".motionInfo208").forEach(info=>info.textContent=motionText208(info.dataset.scope==="map"))
}
syncMotion208();
window.matchMedia?.("(prefers-reduced-motion: reduce)")?.addEventListener?.("change",syncMotion208);
const sleepA=t=>sleep(SPD?Math.round(t*.45):Math.round(t*1.3));
function banner(t){try{const o=document.getElementById("ban");if(o)o.remove();const b=document.createElement("div");b.id="ban";b.textContent=t;document.body.appendChild(b);setTimeout(()=>b.remove(),1300)}catch(e){}}
let DRW=false;
async function drawFx(){if(DRW||!G)return;DRW=true;const g=G;try{await sleep(60);while(typeof D!="undefined"&&D)await sleep(80);await sleep(160);if(document.getElementById("ban"))await sleep(1000);while(G===g&&G.dq&&G.dq.length){const c=G.dq.shift(),many=G.dq.length>0;await flyDraw(c,many);if(G.dh)G.dh.delete(c);const ix=G.p[0].hand.indexOf(c),el=document.querySelector('#hand .c[data-k="h'+ix+'"]');if(el&&el.classList)el.classList.remove("hid")}}finally{DRW=false;if(G===g&&G.dh)G.dh.clear();notifyLoss(g);if(G===g)r()}}
function drawFace(c){
 if(!c.land)return zoom("",true,c);
 const v=$("pv"),els=c.els||[c.el],kind=c.dbl?"d-"+els.slice().sort().join("-"):"s-"+els[0];
 v.innerHTML="<div class='ln drawEnergy' inert><div class='lstack'>"+cardH({...c,els},"","ld le-"+kind,"")+"</div></div>";
 v.style.display="block"
}
function flyDraw(c,many){return new Promise(res=>{try{if(G.over||$("home").style.display=="flex"){res();return}const pile=document.getElementById("dkb");if(pile&&pile.classList){pile.classList.add("pls");setTimeout(()=>pile.classList.remove("pls"),500)}
 drawFace(c);const v=$("pv");v.classList.add("rv");v.insertAdjacentHTML("beforeend","<div class='pvc"+(c._burn?" brn":"")+"'>"+(c._burn?"🗑 "+tr("Main pleine : cette carte part à la défausse"):"🃏 "+tr("Tu pioches"))+"</div>");document.body.classList.add("rvl");const z=v.querySelector(".drawEnergy .ld, .zc");
 if(!z||!z.animate){setTimeout(()=>{pvHide();document.body.classList.remove("rvl");res()},700);return}
 const zr=z.getBoundingClientRect(),pr=pile?pile.getBoundingClientRect():{x:innerWidth-60,y:innerHeight-60,width:40,height:60};
 z.animate([{transform:"translate("+(pr.x+pr.width/2-(zr.x+zr.width/2))+"px,"+(pr.y+pr.height/2-(zr.y+zr.height/2))+"px) scale(.18) rotate(18deg)",opacity:.3},{transform:"none",opacity:1}],{duration:330,easing:"cubic-bezier(.2,.9,.25,1)"});
 setTimeout(()=>{const ix=G.p[0].hand.indexOf(c),h=c._burn?document.querySelector('#piles .dp'):document.querySelector('#hand .c[data-k="h'+ix+'"]'),hr=h?h.getBoundingClientRect():{x:innerWidth/2,y:innerHeight-40,width:50,height:70};const cap=v.querySelector(".pvc");if(cap)cap.style.opacity=0;
  z.animate([{transform:"none"},{transform:"translate("+(hr.x+hr.width/2-(zr.x+zr.width/2))+"px,"+(hr.y+hr.height/2-(zr.y+zr.height/2))+"px) scale("+(hr.width/zr.width)+")",opacity:.6}],{duration:300,easing:"ease-in",fill:"forwards"});
  setTimeout(()=>{pvHide();document.body.classList.remove("rvl");delete c._burn;res()},290)},330+(many?380:650)+(c._burn?900:0))}catch(e){pvHide();document.body.classList.remove("rvl");res()}})}

async function reveal(c,cap,ms){drawFace(c);document.body.classList.add("rvl");const v=$("pv");v.classList.add("rv");v.insertAdjacentHTML("beforeend","<div class='pvc'>"+cap+"</div>");await sleepA(ms);document.body.classList.remove("rvl");if(typeof pvHide=="function")pvHide()}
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
 {const me=G.p[0],bls=p.unb?[]:me.board.filter(canBlk),tot=p.board.filter(x=>x.can&&x.h>0).reduce((u,x)=>u+x.a,0),att=p.board.filter(c=>c.can&&c.h>0&&!(me.hp>tot&&bls.some(b=>dmg(b,c)>=c.h&&dmg(c,b)<b.h)));if(((G.rocaille||G.libre)&&!G.eCast)||(G.intro&&!(G.intro==1&&(G.mt==2||G.nd1))))att.length=0;if(G.nd1&&G.p[0].board.length&&p.board.some(c=>c.h<=1))att.length=0;if(G.bs1)att.length=0;
  if(att.length&&!dead()){G.atkE=new Set(att.map(c=>c.id));G.msg=tr("L’adversaire déclare ses attaquants : {0}.",att.map(c=>tr(c.name)).join(", "));r();await sleepA(1300);if(dead())return;
   const bla=att.filter(c=>me.board.some(b=>canBlkA(b,c))),asg=!p.unb&&bla.length?await askBlocks(bla):{};if(dead())return;G.atkE=null;
   await resolveCombat(1,att.map(a=>({a,bs:asg[a.id]||[]})))}}}
const HELP=["<b>But du jeu</b> : fais tomber les points de vie du héros adverse à 0.", "<b>Ton tour</b> : tu pioches 1 carte (sauf si tu commences le duel), tu poses 1 énergie, tu joues tes cartes, puis tu attaques. Quand il ne te reste plus rien à faire, ton tour se termine tout seul.", "<b>Énergies</b> : une carte Énergie posée te donne 1 énergie de son élément à chaque tour. Le coût d’une carte est écrit en haut à gauche : ①💧 = 1 énergie au choix + 1 énergie eau.", "<b>Recyclage</b> : dès que tu as 5 énergies en jeu, tu peux recycler une carte Énergie de ta main au lieu de la poser : elle part à la défausse et tu pioches 1 carte.", "<b>Créatures</b> : le premier chiffre est l’attaque, le second les points de vie. Une créature attend le tour suivant pour attaquer. Certaines ont un effet, écrit sur la carte : touche longuement une carte pour la voir en grand.", "<b>Cartes neutres</b> (⚪) : elles se paient avec n’importe quelle énergie. Le Petit esprit, le Petit élémentaire, l’Élémentaire, l’Esprit, le Colosse et la Tempête prennent l’élément de l’énergie que tu dépenses : payé en 🔥, l’Élémentaire devient un Élémentaire de feu, avec son effet. Et si tu mélanges deux énergies… à toi de découvrir ce qui se passe ! Pour fusionner un Petit esprit, un Petit élémentaire ou un Mur, paie 1 énergie de chaque élément. Tes découvertes apparaissent dans la Bibliothèque.", "<b>Attaquer</b> : fais glisser tes créatures prêtes (bord vert) vers le haut, ou touche-les, puis « Attaquer ». L’adversaire choisit ensuite ses bloqueurs. Un attaquant non bloqué frappe le héros. Un seul combat par tour.", "<b>Bloquer</b> : quand l’adversaire attaque (bord rouge), fais glisser une de tes créatures sur l’attaquant à bloquer (ou touche-la, puis l’attaquant), puis « Valider ». Une créature ne bloque qu’un attaquant, mais plusieurs créatures peuvent bloquer le même : l’attaquant répartit alors ses dégâts.", "<b>Sorts</b> (cartes en pointillés ✦) : effet immédiat. Touche longuement la carte pour le lire. Fais glisser le sort vers le haut, ou directement sur sa cible : une confirmation s’affiche.", "<b>Forces et faiblesses</b> : 💧 Eau > 🔥 Feu > ☁️ Air > 🪨 Terre > 💧 Eau. Une créature inflige +1 dégât à une créature de l’élément qu’elle domine.", "<b>Deck</b> : 40 cartes, 2 exemplaires maximum par carte (1 seul pour les légendaires). Tu commences avec 7 cartes et tu peux les rendre pour en reprendre une de moins. Main pleine à 8 cartes. Pioche vide : tu perds 1 PV à chaque carte que tu ne peux pas piocher.", "Une créature à 0 PV rejoint la pile de défausse : personne ne meurt en Avva."];
function help(){$("ov").className="";$("ovb").innerHTML="<h2>"+tr("Comment jouer")+"</h2>"+HELP.map(s=>"<p>"+tr(s)+"</p>").join("")+"<p class='bt'><button data-a='close'>"+tr("Compris")+"</button></p>";$("ov").style.display="flex"}
function dkName(){const i=$("dkn");if(i&&H.ed)H.ed.name=i.value}

function pkFree(p,cost){const F={};p.lands.filter(l=>!l.t).forEach(l=>F[l.el]=(F[l.el]||0)+1);for(const e in cost)if(e!="any")F[e]=(F[e]||0)-cost[e];for(const e in F)if(F[e]<=0)delete F[e];return F}
function needPick(p,cost){if(cost.X)return false;const F=pkFree(p,cost),n=cost.any||0,els=Object.keys(F),tot=els.reduce((a,e)=>a+F[e],0);return n>0&&n<tot&&els.length>1}
let PK=null;
function chooseForm217(c,v){
 const options=formChoices(G.p[0],c);
 PK={c,v,options};
 $("ov").className="";
 $("ovb").innerHTML="<h2>"+tr(c.name)+"</h2><p>Choisis la forme à invoquer.</p><div class='forms217'>"+options.map(({t,al},i)=>{
  const price=Object.keys(al).map(e=>EL[e][1].repeat(al[e])).join(" + ");
  return "<button data-a='pkform' data-i='"+i+"'><span>"+moName(c.id,t)+"</span><b>"+price+"</b></button>"
 }).join("")+"</div><p><small>Fusion · 1 terrain formé de 2 énergies différentes</small></p><button class='g' data-a='pkno'>Annuler</button>";
 $("ov").style.display="flex"
}
function pickUI(cost,v,c){if(c&&pairForm(c.id))return chooseForm217(c,v);const F=pkFree(G.p[0],cost),al={};let n=cost.any;for(const e of Object.keys(F).sort((a,b)=>F[b]-F[a])){if(n<=0)break;const k=Math.min(n,F[e]);al[e]=k;n-=k}PK={cost,v,F,al,n:cost.any,c};pickR()}
function pickR(){const{F,al,n,c}=PK,sm=Object.values(al).reduce((a,b)=>a+b,0),choices=c?.mo&&sm===n?formOptions(al,n):[],mt=choices[0];$("ov").className="";
 $("ovb").innerHTML="<h2>"+tr("Choisis l’énergie à dépenser")+"</h2><p>"+tr("À payer : {0}",costTxt(PK.cost))+"</p>"+Object.keys(F).map(e=>"<div class='pk'><span class='pe'>"+EL[e][1]+"</span><small>"+tr(EL[e][0])+" ("+F[e]+")</small><button class='g' data-a='pkm' data-e='"+e+"'>−</button><b>"+(al[e]||0)+"</b><button class='g' data-a='pkp' data-e='"+e+"'>+</button></div>").join("")+(choices.length===1?"<p>→ <b>"+TYP[mt].em+" "+tr(moName(c.id,mt))+"</b></p>":"")+"<p class='bt'><button data-a='pkok'"+(sm!=n?" disabled":"")+">"+tr("Payer")+" ("+sm+"/"+n+")</button><button class='g' data-a='pkno'>"+tr("Annuler")+"</button></p>";
 if(c?.mo){
  PK.options=choices.map(t=>{
   const payment={...al};formSelection.set(payment,t);
   return {t,al:payment}
  });
  if(choices.length>1){
   const confirm=$("ovb").querySelector("[data-a='pkok']");
   confirm.closest(".bt").insertAdjacentHTML("beforebegin","<p>Choisis la forme à invoquer.</p><div class='forms217'>"+choices.map((t,i)=>
    "<button data-a='pkform' data-i='"+i+"'><span>"+moName(c.id,t)+"</span><b>"+fmCost("fm:"+c.id+":"+t)+"</b></button>").join("")+"</div>");
   confirm.remove()
  }
 }
 $("ov").style.display="flex"
}
function act(v,a){
 if(v==="feedback"){
  const k=a.dataset.k;
  if(!["sound","haptic"].includes(k))return;
  feedback[k]=!feedback[k];
  try{gameStore.setItem("mir-"+k,feedback[k]?"1":"0")}catch{}
  if(k==="sound"){wakeAudio();cue("tap")}else HAP(1);
  refreshSettings209(a);return
 }
 if(v==="collectionPage"){
  H.collectionPage=a.dataset.t==="looks"?"looks":"cards";
  homeR();$("hb").scrollTop=0;
  $("hb").querySelector("[data-a='collectionPage'][aria-pressed='true']")?.focus({preventScroll:true});return
 }
 if(v==="chooseLook")return chooseLook(a.dataset.kind,a.dataset.t);
 if(v==="unlockAccount")return startOwnerTest();
 if(testMode&&["exitOwnerTest","back204"].includes(v)){location.reload();return}
 if(testMode&&["lin","lup","lforgot","lrecover","lout","sync"].includes(v))return;
 if(v==="deckShelf")return openDeckShelf();
 if(PORT_ONLY){
  if(v==="mnode"||v==="mgo"){
   if(!southUnlocked()||portId()!=="carriere"||+a.dataset.i!==0||(v==="mnode"?a.dataset.e:H.me)!=="eau")return
  }
  if(["nel","npick","mel","mgo3","mfork","fk3","fkn","questTravel","rewindFork","ownerWin","ownerWin3"].includes(v))return;
  if(v.startsWith("region")&&!["regionDeck","regionSwap","regionClose"].includes(v))return;
  if(portFree()&&["mvil","portOpen","portDuel","portNext"].includes(v))return
 }
 if(v.startsWith("region"))return fusionAction(v,a);
 if(fusionActive()&&fusionState().step<9&&["mgo","mgo3","ownerWin","ownerWin3","mfork","fk3","fkn","nel","npick"].includes(v))return showHome("map");
 if(v==='avvaOverview'){openAvvaOverview();return}
 if(v==="rewindFork"){rewindFork();return}
 if(v==="countToggle"){toggleCount();return}
 if(v==="questStep"){questStep(a.dataset.e,a.dataset.k,a.dataset.q);return}
 if(v==="questVisit"){questScene(a.dataset.e);return}
 if(v==="questTravel"){questTravel(a.dataset.e);return}
 if(v==="villageGift"){learnVillageSpell(a.dataset.e);return}
 if(v==="mnode"&&villageStep(a.dataset.e,+a.dataset.i)){visitVillage(a.dataset.e);return}
 if(G?.busy&&["play","cast","land","fuse","end","atkph","atkend","pkok"].includes(v))return;
 if(v==="back204"){if(H.busy)return;H.gate=0;H.msg="";$("ovb").classList.remove("gq");showHome("map");welcome204();return}
 if(["guideYes","guideNo","guideGo"].includes(v)){
  const e=H.helpElement;
  if(!e||e!==SV.ord[0])return;
  if(v!=="guideGo"){H.helpAnswered=true;setHelp(v==="guideNo");localWrite("helpChoice",SV.nt)}
  if(v==="guideNo"){farewellHelp();return}
  H.helpElement=null;
  $("ov").style.display="none";$("ov").className="";H.mi=null;H.bub=0;
  const next=H.helpNext;H.helpNext=null;
  if(next)next();else startMap(e,0);
  return;
 }
 if(G&&!G.over&&["mgo","ownerWin","go","mini","tel2"].includes(v)&&!confirm("Un combat est en pause. Le remplacer par une nouvelle partie ?"))return;

 if((v=="tomap"||v=="wallgo")&&G&&G.rwc){const c=G.rwc;G.rwc=null;$("ov").style.display="none";const after=()=>act(v,a);
 if(G.arrivalRewards?.length){
  const cards=G.arrivalRewards;delete G.arrivalRewards;
  // Le premier rappel prépare la suite avant la révélation. Attendre la fin du vol.
  const reveal=i=>rwShow(cards[i],()=>{},"Découverte · "+(i+1)+" / "+cards.length,
   ()=>i+1<cards.length?reveal(i+1):after());
  reveal(0);return
 }
 if(H.fkq||fusionActive())rwShow(c,()=>{},undefined,after);else rwShow(c,after);return}
 if(v=="pkm"||v=="pkp"){const e=a.dataset.e,sm=Object.values(PK.al).reduce((x,y)=>x+y,0);if(v=="pkm"&&(PK.al[e]||0)>0)PK.al[e]--;else if(v=="pkp"&&(PK.al[e]||0)<PK.F[e]&&sm<PK.n)PK.al[e]=(PK.al[e]||0)+1;pickR();return}
 if(v=="lg"){if(G){G.lgo=!G.lgo;lgR()}return}
 if(v=="pkno"){PK=null;$("ov").style.display="none";return}
 if(v=="pkform"){
  const option=PK?.options?.[Number(a.dataset.i)];
  if(!option||!G||G.turn||G.over||G.p[0].hand[G.sel[0]]!==PK.c||!affordableForm(G.p[0],PK.c,option.al))return;
  const vv=PK.v;PK=null;$("ov").style.display="none";G.pp=option.al;act(vv,a);return
 }
 if(v=="pkok"){if(PK.c?.mo&&(PK.options?.length!==1||!affordableForm(G.p[0],PK.c,PK.al)))return;const al=PK.al,vv=PK.v;PK=null;$("ov").style.display="none";G.pp=al;act(vv,a);return}
 if(G&&!G.turn&&!G.over&&!G.pp&&(v=="play"||v=="cast"||v=="fuse")){const me=G.p[0];let cs=null;if(v=="fuse"){const f=fprev(me.hand[G.sel[0]],me.hand[G.sel[1]]);cs=f&&f.cc}else{const c=me.hand[G.sel[0]];if(c&&c.mo){if(canPayC(me,c)&&!(c.sp&&noUse(me,c))&&new Set(me.lands.filter(l=>!l.t).map(l=>l.el)).size>1){pickUI(costOf(c),v,c);return}}else cs=c?.neu&&c.sp?costOf(c):null}if(cs&&canPay(me,cs)&&needPick(me,cs)){pickUI(cs,v);return}}
 if(v=="stgno"){if(G){G.stg=null;G.msg=tr("Effet passé.");r()}return}
 if(v=="lply"||v=="lrec"||v=="lcan"){$("ov").style.display="none";if(G&&!G.turn&&!G.over){const me=G.p[0],ix=me.hand.indexOf(G.lrc);G.lrc=null;if(ix>=0&&!me.landDone){if(v=="lply")return placeTerrain(0,ix);else if(v=="lrec"&&recycle(0,ix))G.msg=tr("Énergie recyclée.")+" "+tr("Tu pioches 1 carte.")}r()}return}
 if(v=="cok"||v=="cno"){$("ov").style.display="none";if(G){const tk=G.ctk;G.ctk=null;if(v=="cok"&&G.cast&&tk)click(tk);else{G.cast=null;G.pp=null;G.msg=tr("Sort annulé.");r()}}return}
 if(v=="noblock"&&!iOK("noblock"))return;if(v=="bok"&&(!iOK("block")||G?.intro&&!Object.keys(G.block?.by||{}).length))return;
 if(v=="noblock"){if(G&&G.block)endBlocks(false);else endBlock(null)}
 else if(v=="bok"){endBlocks(true)}
 else if(v=="dgo"){playerAttack()}
 else if(v=="dno"){if(G){G.decl=null;G.msg=tr("Attaque annulée.");r()}}
 else if(v=="atkok"||v=="atkno"||v=="atkoff"){$("ov").style.display="none";if(v=="atkoff"){NW=true;try{gameStore.setItem("elnw","1")}catch(e){}}const c=G&&G.p[0].board.find(x=>x.id==G.pa);G.pa=null;if(c&&c.can&&v!="atkno")doAtk(c);else if(v=="atkno")G.msg=tr("Tu gardes ta créature pour défendre.");r()}
 else if(v=="tab"){H.collectionPage="cards";if(a.dataset.t==="decks"&&fpOk()&&!H.wtip&&!H.ctip&&!H.ed)return openDeckShelf();H.tab=a.dataset.t;H.card=null;H.reset=false;homeR();$("hb").scrollTop=0}
 else if(v=="dtab"){dkName();H.dt=a.dataset.t;if(H.ed&&H.ed.adv&&H.dt!="adv")H.ed=null;H.dopen=null;H.ddel=null;homeR();$("hb").scrollTop=0}
 else if(v=="afus"){const e=a.dataset.e,o=a.dataset.o,c=baseCounts([e,o]);for(const id in c)if(lkOf(id))delete c[id];const n=40-dsum(c).tot;if(n>0)c["l:"+e]=(c["l:"+e]||0)+n;H.ed={adv:e,id:null,name:"",els:[e,o],cnt:c};H.df=null;H.dt="adv";homeR();window.scrollTo&&window.scrollTo(0,0)}
else if(v=="aedit"){const e=a.dataset.e;H.ed={adv:e,id:null,name:"",els:advEls(e),cnt:advDeck(e)};H.df=null;H.dt="adv";homeR();window.scrollTo&&window.scrollTo(0,0)}
else if(v=="areset"){delete SV.adk[a.dataset.e];saveSV();homeR()}
else if(v=="advdk"){H.tab="decks";H.dt="adv";H.ed=null;H.dopen="a"+a.dataset.e;homeR();$("hb").scrollTop=0}
else if(v=="dopen"){H.dopen=H.dopen==a.dataset.k?null:a.dataset.k;H.ddel=null;homeR();$("hb").scrollTop=0}
 else if(v=="dcopy"){const d=deckList().find(x=>x.t=="base"&&x.k==a.dataset.k);H.ed={id:null,name:tr("Copie de {0}",d.name),els:d.els.slice(),cnt:baseCounts(d.els)};H.df=null;H.dt="new";homeR();$("hb").scrollTop=0}
 else if(v=="dnel"){const e=a.dataset.e,x=H.nw.els,i=x.indexOf(e);if(i>=0)x.splice(i,1);else{x.push(e);if(!deckOk(x))x.splice(0,x.length-1)}homeR()}
 else if(v=="dnew"){const els=H.nw.els.slice();H.ed={id:null,name:tr("Mon deck {0}",DK.length+1),els,cnt:baseCounts(els)};H.df=null;H.nw=null;homeR();$("hb").scrollTop=0}
 else if(v=="dedit"){const d=DK.find(x=>x.id==a.dataset.id);H.ed={id:d.id,name:d.name,els:d.els.slice(),cnt:{...d.cnt}};H.df=null;H.dt="new";homeR();$("hb").scrollTop=0}
 else if(v=="dfl"){dkName();H.df=a.dataset.f;homeR()}
 else if(v=="dkp"||v=="dkm"){dkName();const id=a.dataset.id,c=H.ed.cnt,q=c[id]||0;if(v=="dkp"){if(dsum(c).tot<40&&!lkOf(id)&&SV.sn.has(id)&&(id[0]=="l"||q<(rarOf(cardById(id))>=4?1:MAXC)))c[id]=q+1}else if(q>0){c[id]=q-1;if(!c[id])delete c[id]}homeR()}
 else if(v=="dkz"){zoom("dk"+a.dataset.id);LPdone=false}
 else if(v=="dcancel"){H.dt=H.ed&&H.ed.adv?"adv":"mine";H.ed=null;homeR();$("hb").scrollTop=0}
 else if(v=="dsave"&&H.ed&&H.ed.adv){const ed=H.ed;if(dsum(ed.cnt).tot==40){SV.adk[ed.adv]=ed.els.length>1?{els:ed.els.slice(),cnt:{...ed.cnt}}:{...ed.cnt};saveSV();H.dopen="a"+ed.adv;H.ed=null;H.dt="adv"}homeR()}
else if(v=="dsave"){dkName();const ed=H.ed;if(dsum(ed.cnt).tot==40){if(ed.id){const d=DK.find(x=>x.id==ed.id);d.name=ed.name||d.name;d.cnt=ed.cnt}else{DK.push({id:Date.now(),name:ed.name||tr("Mon deck {0}",DK.length+1),els:ed.els,cnt:ed.cnt})}saveDk();H.ed=null;H.dt="mine";H.dopen=null}homeR()}
 else if(v=="ddel"){H.ddel=+a.dataset.id;homeR()}
 else if(v=="ddno"){H.ddel=null;homeR()}
 else if(v=="ddyes"){DK=DK.filter(x=>x.id!=a.dataset.id);saveDk();H.ddel=null;H.dopen=null;if(M.dk&&M.dk.t=="mine"&&M.dk.k==a.dataset.id)M.dk=null;homeR()}
 else if(v=="pick"){const e=a.dataset.e,i=M.sel.indexOf(e);if(i>=0)M.sel.splice(i,1);else{M.sel.push(e);if(!deckOk(M.sel))M.sel.splice(0,M.sel.length-1)}homeR()}
 else if(v=="cel"){lzTap(a.dataset.e)}
else if(v=="cfam"){H.fam=a.dataset.k;homeR()}
 else if(v=="lin")auth("in");else if(v=="gnew"){H.gate=0;$("ovb").classList.remove("gq");H.msg="";if(SV.ord.length){$("ov").style.display="none";$("ov").className="";homeR()}else tutIntro(0)}else if(v=="lup")auth("up");else if(v=="lforgot")forgotPassword();else if(v=="lrecover")savePassword();else if(v=="lrecno"){recoverToken=null;H.msg="";loginGate()}else if(v=="lout"){if(H.busy)return;H.busy=true;H.msg=tr("Sauvegarde…");clearTimeout(syncDiscoveries);loginGate();push(1).then(()=>{H.busy=false;AC=null;loadedProfile=null;saveAc();wipeSV(true);loadUnread();openAccountDecks();try{gameStore.removeItem("elpn")}catch(e){}H.msg="";showHome("map");loginGate()}).catch(e=>{H.busy=false;H.msg=tr("Erreur : {0}",e.message)+" "+tr("Ta progression n’a pas pu être sauvegardée : tu restes connecté.");loginGate()})}
 else if(v=="sync"){if(H.busy)return;H.busy=true;H.msg=tr("Synchronisation…");loginGate();pull().then(()=>{H.busy=false;if(!G)restoreFight();H.msg=tr("Synchronisé : {0} XP enregistrés.",SV.xp);loginGate()}).catch(e=>{H.busy=false;H.msg=tr("Erreur : {0}",e.message);loginGate()})}

 else if(v=="rask"){H.reset=true;homeR()}
 else if(v=="rno"){H.reset=false;homeR()}
 else if(v=="ryes"){if(!wipeSV()){alert(H.msg);return}showHome("map");tutIntro(0)}
 else if(v=="regles"){HB=null;help()}
 else if(v=="regles2"){HB=pauseMenu;help()}
 else if(v=="close"){if(HB){const f=HB;HB=null;f()}else $("ov").style.display="none"}
 else if(v=="linfo"){if(G)landInfo(+a.dataset.p,+a.dataset.i)}
 else if(v=="tuok"||v=="skipRead"){if(G&&G.tcur){
 if(G.tcur.startsWith("look")){
 if(v==="tuok"&&(G.readPage||0)+1<G.pageCount){G.readPage=(G.readPage||0)+1;tut();return}
 localWrite("lessons",{...localRead("lessons"),[G.tcur]:1});G.readPage=0}
 if(G.tcur==="unionDone"){unionFree();delete G.union;r();return}
 G.tt[G.tcur]=1;tut()}}
 else if(v=="unionGo"){const next=unionNext;unionNext=null;next?.()}
 else if(v=="tnext")tutIntro(+a.dataset.n);
 else if(v=="lvq"){const n=+a.dataset.n;try{gameStore.setItem("ellv",["","deb","not","exp"][n])}catch(e){}lvlQ(n)}
 else if(v=="mini"){if(SV.ord[0])startIntro(SV.ord[0],true);else startMini()}
 else if(v=="minidone"){$("ov").style.display="none";$("ov").className="";if(G)G.over=true;showHome("map");if(!SV.ord.length)tutIntro(0)}
 else if(v=="advgo")tutIntro(0);
 else if(v=="advnt"){SV.nt=1;try{gameStore.setItem("elnt","1")}catch(e){}tutIntro(0)}
 else if(v==="preview208"){
  rwShow(cardById("n:sag"),()=>{},"Aperçu · Aucune carte ajoutée",()=>a.focus?.({preventScroll:true}),true)
 }
 else if(v=="dvt"){
  if(!["auto","0","1"].includes(a.dataset.v))return;
  const map=a.dataset.scope==="map";
  if(map)mapMode208=a.dataset.v;else mode208=a.dataset.v;
  try{gameStore.setItem(map?"elMapAnimations":"elAnimations",a.dataset.v)}catch(e){}
  syncMotion208();
  for(const btn of document.querySelectorAll("[data-a='dvt']")){
   if(btn.dataset.scope!==a.dataset.scope)continue;
   const chosen=btn.dataset.v===a.dataset.v;btn.classList.toggle("on",chosen);btn.setAttribute("aria-pressed",String(chosen))
  }}
 else if(v=="ntog"){setHelp(!SV.nt);if(H.helpAnswered||localRead("helpChoice")!==null)localWrite("helpChoice",SV.nt);refreshSettings209(a)}
 else if(v==="portrait212"){
  if(!["f","m"].includes(a.dataset.v))return;
  SV.avatar=a.dataset.v;localWrite("avatar",SV.avatar);push();refresh204();tutIntro(1)
 }
 else if(v=="inx"){const v2=introName();if(!v2)return;try{gameStore.setItem("elpn",v2)}catch(e){}if(SV.ord.length)tutIntro(1);else askAvatar212()}
 else if(v=="igo"){
  const e=SV.ord[0];
  const openMap=()=>{if(SV.ord.length===1)H.me=e;H.mi=null;showHome("map")};
  if(!H.sgS&&SV.ord.length===1&&!SV.cr&&!SV.ex[e]){
   H.sgS=1;$("ov").style.display="none";$("ov").className="";
   // Au départ de l'Eau, le Parchemin attend à l’Académie.
   const begin=e==="eau"?openMap:()=>rwShow(cardById("n:sag"),openMap,"Cadeau de départ",()=>{
    if(SV.ord[0]!==e||SV.cr||SV.ex[e])return;
    $("ov").className="intro guide203";
    $("ovb").innerHTML="<p>« Regarde, juste là, le village de <b>"+tr(VIL[e])+"</b> ! "+(e==="feu"?"Passons à la forge avant de partir.":e==="air"?"Passons au grand moulin avant de partir.":"Passons à la mine avant de partir.")+" »</p>"+
     (SV.nt?"":"<p class='help216'><small><b>Tutoriel</b> · Fais glisser la carte pour l’explorer et "+(e==="feu"?"touche la forge pour y entrer.":e==="air"?"touche le grand moulin pour y entrer.":"touche la mine pour y entrer.")+"</small></p>")+
     "<p class='bt'><button class='big' data-a='close'>Voir la carte</button></p>";
    $("ov").style.display="flex"
   });
   if(!H.helpAnswered&&localRead("helpChoice")===null)chooseHelp(e,begin);else begin();
   return
  }
  openMap()
 }
 else if(v==="locate209")focus209(true);
 else if(v==="portOpen"){if(cityLand("eau",SV.ex.eau))portScene("inside")}
 else if(v==="portDuel"){if(cityLand("eau",SV.ex.eau)&&portId()==="academie")startProf()}
 else if(v==="portNext"){if(cityLand("eau",SV.ex.eau))portNext()}
 else if(v=="mvil"){
  if(SV.ord[0]==="eau"){if(["sortie","retour"].includes(portId()))portCross(1);else portScene();return}
  const e0=SV.ord[0],q=QUESTS[e0];
  $("ov").className="intro quest277";
  $("ovb").innerHTML=townView(e0)+"<h2>"+q.who+"</h2><div class='lines277'>"+questLines(q.ask.concat(q.crystal))+"</div><p class='note277'><small>Le Cristal d’appel rejoint ton deck.<br>Nouvelle quête sur la carte d’Avva, dans l’onglet Quêtes.</small></p><p class='bt'><button class='big' data-a='mvc'>Prendre le cristal</button></p>";
  $("ovb").scrollTop=0;$("ov").style.display="flex"
 }
  else if(v=="ctv"){H.collectionPage="cards";$("ov").style.display="none";$("ov").className="";if(SV.ord[0])H.el=SV.ord[0];showHome("cards")}
  else if(v=="mvc"){SV.cr=1;SV.q[SV.ord[0]]=Math.max(1,SV.q[SV.ord[0]]||0);try{gameStore.setItem("elcr","1")}catch(x){}saveSV();$("ov").style.display="none";$("ov").className="";rwShow(cardById("n:cri"),()=>{H.me=SV.ord[0];H.mi=null;showHome("map")},QUESTS[SV.ord[0]].gift)}
  else if(v=="mvil2"){$("ov").className="intro";$("ovb").innerHTML="<div class='ie'>⛏️</div><h2>"+tr("Une silhouette sur le chemin")+"</h2><p>"+tr("À la sortie du village, un prospecteur, assis sur un rocher, regarde le chemin avec inquiétude.")+"</p><div id='meet242'></div><p><small>⛏️ "+tr("Le Prospecteur rejoint ton deck.")+"</small></p><p class='bt'><button class='big' data-a='mvil3'>"+tr("En route !")+"</button></p>";$("ov").style.display="flex";speak242($("meet242"),tr("« Un élémentaire bloque l’entrée de la carrière, je ne peux plus aller creuser. Ton cristal a besoin d’énergie, et moi, je sais où en trouver. Je viens avec toi. »"))}
  else if(v=="mvil3"){SV.cr=1;SV.pr=1;try{gameStore.setItem("elcr","1");gameStore.setItem("elpr","1")}catch(x){}saveSV();$("ov").style.display="none";$("ov").className="";rwShow(cardById("n:pro"),()=>{H.me=SV.ord[0];H.mi=null;showHome("map")},"Le Prospecteur te rejoint")}
  else if(v=="mpro"){$("ov").className="intro";$("ovb").innerHTML="<div class='ie'>⛏️</div><h2>"+tr("Une silhouette sur le chemin")+"</h2><p>"+tr("Un vieux prospecteur fatigué lève les yeux vers toi.")+"</p><div id='meet242'></div><p><small>⛏️ "+tr("Le Prospecteur rejoint ton deck : il te fait piocher une Énergie.")+"</small></p><p class='bt'><button class='big' data-a='mprok'>"+tr("Continuer")+"</button></p>";$("ov").style.display="flex";speak242($("meet242"),tr("« Prends ma pioche, elle t’aidera à trouver de l’énergie. »"))}
 else if(v=="mprok"){SV.pr=1;try{gameStore.setItem("elpr","1")}catch(x){}saveSV();$("ov").style.display="none";$("ov").className="";homeR()}
 else if(v=="mcr"){$("ov").className="intro";$("ovb").innerHTML="<div class='ie'>🔮</div><h2>"+tr("Un cristal étrange")+"</h2><p>"+tr("Tu as trouvé un cristal étrange sur le chemin.")+"</p><p class='bt'><button class='big' data-a='mcrdk'>"+tr("Continuer")+"</button></p>";$("ov").style.display="flex"}
 else if(v=="mcrdk"){SV.cr=1;try{gameStore.setItem("elcr","1")}catch(x){}saveSV();$("ov").style.display="none";$("ov").className="";H.me=SV.ord[0];H.mi=null;showHome("map")}
 else if(v=="ctgo"){H.ctip=0;H.me=SV.ord[0];H.mi=null;showHome("map")}
 else if(v=="tskip"){tutDone();if(!SV.ord.length)tutIntro(2);else{$("ov").style.display="none";showHome("map")}}
 else if(v=="tut2"||v=="tutr2")tutIntro2();
 else if(v=="tel2"){const pr=a.dataset.k.split("+");tutDone();M.sel=pr;init(pr);G.tut=2;G.tt={};r()}
 else if(v=="tutr")tutIntro(0);
 else if(v=="tel"){const e=PORT_ONLY?"eau":a.dataset.e;deRev(a,()=>{if(!SV.ord.includes(e))SV.ord.push(e);saveSV();H.me=e;H.mi=null;$("home").style.display="flex";homeR();tutIntro(3)})}
 else if(v=="deckinfo"){if(G){G.msg=tr("Pioche : {0} cartes.",G.p[0].deck.length);r()}}
 else if(v=="disc"){showDisc(0)}
 else if(v=="discs"){showDisc(+a.dataset.s)}
 else if(v=="nsave"){const v2=($("pn").value||"").trim().slice(0,16);try{if(v2)gameStore.setItem("elpn",v2);else gameStore.removeItem("elpn")}catch(e){}H.nameSaved=true;homeR();H.nameSaved=false}
 else if(v=="zclose")closeZoom()
 else if(v=="resume"&&G&&!G.over){document.documentElement.classList.add("duel256");H.bub=0;$("ov").className="";$("ov").style.display="none";$("home").style.display="none";if(G.restart202){delete G.restart202;endTurn();return}r();if(G.opening202)startHand()}
 else if(v=="home"){checkpoint();showHome("map")}
 else if(v=="replay"){if(G&&G.tut==2)fusStart();else if(G?.map?.region)fusionStart();else if(G&&G.map)startMap(G.map.e,G.map.i);else showHome("map")}
 else if(v=="mel"){H.me=a.dataset.e;H.mi=null;H.bub=0;homeR()}

 else if(v=="bubx"){H.bub=0;homeR()} else if(v=="mnode"){if(+a.dataset.i===9&&firstFork(a.dataset.e)){fork0();return}H.bub=1;H.mi=+a.dataset.i;if(a.dataset.e)H.me=a.dataset.e;homeR()}


 else if(["mgo","mgo3","ownerWin","ownerWin3"].includes(v)){const win=v.startsWith("ownerWin");if(win&&!isOwner())return;if(win)v=v==="ownerWin"?"mgo":"mgo3";H.bub=0;const e=SV.ord.includes(H.me)?H.me:SV.ord[SV.ord.length-1],i=+a.dataset.i;if(ch3Lk(e)&&i>=SV.ex[e])return;
 if(!win&&v==="mgo"&&i===0&&e===SV.ord[0]&&!SV.ex[e]&&!H.helpAnswered&&localRead("helpChoice")===null){chooseHelp(e);return}
 if(v==="mgo"&&i===9&&SV.ex[e]===9&&forkOk(e)){fork0();return}
 if(v=="mgo"&&i==10&&forkOk(e)&&(SV.ex[e]||0)==10){$("ov").className="intro";$("ovb").innerHTML="<div class='ie'>🔀</div><h2>"+tr("Continuer tout droit ?")+"</h2><p>"+tr("Tu pars vers le chapitre 3 de {0} et les cartes légendaires. Le chemin du nouvel élément restera fermé jusqu’à la fin de ce chapitre.",EL[e][1]+" "+tr(EL[e][0]))+"</p><p class='bt'><button class='g' data-a='close'>"+tr("Revenir")+"</button><button data-a='"+(win?"ownerWin3":"mgo3")+"' data-i='"+i+"'>"+tr("Continuer tout droit")+"</button></p>";$("ov").style.display="flex";return}$("ov").style.display="none";H.mi=null;win?winMap(e,i):startMap(e,i)}
 else if(v=="advq"){showHome("map")}
 else if(v=="mfork"){fork0()}
 else if(v=="nel"){const e=a.dataset.e;if(!isleChoices().unknown.includes(e))return;
  deRev(a,()=>{
   if(SV.ord.includes(e))return;
   const s=isleData(),side=a.dataset.side;
   SV.ord.push(e);
   if(isleSides[side]&&!s.spot[side])SV.adk.isle={...s,spot:{...s.spot,[side]:e}};
   goTo(e);H.mi=null;$("avvaScroll")?.close();homeR();tutIntro(3,e)
  })}
 else if(v=="fus")tutIntro2();
 else if(v=="npick"){fork0()}
 else if(v=="fgo")fusStart();
 else if(v=="wallgo"){const e=G&&G.map?G.map.e:SV.ord[0];H.me=e;H.mi=null;H.ed={adv:e,id:null,name:"",els:advEls(e),cnt:advDeck(e)};H.df="neu";H.dt="adv";H.wtip=e;showHome("decks");window.scrollTo&&window.scrollTo(0,0)}
 else if(v=="wcont"){const ed=H.ed;if(ed&&ed.adv){if(dsum(ed.cnt).tot!=40){H.wmsg=1;homeR();return}SV.adk[ed.adv]=ed.els.length>1?{els:ed.els.slice(),cnt:{...ed.cnt}}:{...ed.cnt};saveSV()}H.ed=null;H.wtip=null;H.wmsg=null;H.mi=null;showHome("map")}
 else if(v=="tomap"){
  if(G?.map)H.me=G.map.e;
  H.mi=null;H.bub=0;
  const fork=H.fkq;H.fkq=null;
  
  showHome("map");
  if(H.quarry){quarryEnd();return}
  if(fork&&!firstFork(fork))fork0()
 }
 else if(v=="fk3"){
 const e=SV.ord.at(-1);H.powerPath=e;localWrite("power-"+e,true);
 H.me=e;H.mi=null;H.bub=0;$("ov").style.display="none";$("ov").className="";homeR()
 }
 else if(v=="fkn"){$("ov").style.display="none";openAvvaOverview()}
 else if(v=="askRestartDuel")askRestartDuel();
 else if(v=="restartDuel")restartDuel(a);
 else if(v=="fightSettings"){if(G&&!G.over)fightSettings209()}
 else if(v=="pause"){if(G&&!G.over){pauseMenu();$("ovb").scrollTop=0}}
 else if(v=="keep"){if(G&&G.mull)keepHand()}
 else if(v=="mull"){if(G&&G.mull&&G.p[0].hsz>3){mulligan(G.p[0]);G.msg=tr("Nouvelle main de {0} cartes.",G.p[0].hsz);r()}}
 else if(v=="quit")quitMenu();
 else if(v=="quit2"){forgetFight();G.over=true;G.cast=null;endBlock(null);showHome("map")}
 else if(G&&!G.turn&&!G.over){
  if(["land","play","cast"].includes(v)&&G.sel.length){
   const p=G.p[0],ix=G.sel[0],c=p.hand[ix];
   if(c){
    const why=c.land&&p.landDone?"Une seule énergie par tour. Tu pourras en poser une autre au prochain tour.":!c.land&&!canPayC(p,c)?shortage(p,c):!iOK(c.land?"land":c.cid)?"Termine d’abord l’action indiquée.":"";
    if(why){tip(why,"h"+ix);return}
   }
  }
  if(false&&["land","play","cast","fuse"].includes(v)){G.msg=tr("Pas pendant la phase d’attaque. Touche « Fin de l’attaque ».")}
  else if(v=="atkph"){G.phase=1;G.sel=[];G.cast=null;G.att=null;G.msg=tr("Phase d’attaque : touche une créature prête (bord vert), puis le héros adverse.")}
  else if(v=="atkend"){G.phase=2;G.att=null;G.msg=tr("Phase principale 2 : tu peux encore jouer des cartes.")}
  else if(v=="land"){const me=G.p[0],lc=me.hand[G.sel[0]];if(lc&&lc.land&&!me.landDone&&me.lands.length>=5){const ix=G.sel[0];G.sel=[];r();landAsk(ix);return}return placeTerrain(0,G.sel[0])}
  else if(v=="play"){const g=G,h0=g.p[0].hand.length,ix=g.sel[0];if(g.p[0].hand[ix]?.neu&&motion204()&&document.body.animate){g.sel=[];place230(0,ix).then(ok=>{if(G!==g)return;if(ok)G.msg=G.stg?stgTxt():tr("Créature invoquée.")+drawTxt(G.p[0].hand.length-(h0-1));r()});return}if(play(0,ix))G.msg=G.stg?stgTxt():tr("Créature invoquée.")+drawTxt(G.p[0].hand.length-(h0-1));G.sel=[]}
  else if(v=="cast"){castStart()}
  else if(v=="nocast"){G.cast=null;G.pp=null;G.msg=tr("Sort annulé.")}
  else if(v=="desel"){G.sel=[]}
  else if(v=="fuse"&&!G.intro){const h0=G.p[0].hand.length;if(fuse(0,G.sel[0],G.sel[1]))G.msg=tr("Fusion réussie !")+drawTxt(G.p[0].hand.length-(h0-2));G.sel=[]}
  else if(v=="end"&&!iOK("end")){tip("Termine d’abord l’action indiquée.");return}
  else if(v=="end"&&mustPlay()){tip(mustPlay(),null,true);return}
  else if(v=="end"){endTurn();return}
  r()}}
let SKP=0,LPt=null,LPdone=false,LPx=0,LPy=0;
const lpStart=e=>{LPdone=false;const el=e.target.closest&&e.target.closest(".c[data-k]");if(!el||el.closest("#hand"))return;const t=e.touches?e.touches[0]:e;LPx=t.clientX;LPy=t.clientY;clearTimeout(LPt);const k=el.dataset.k;LPt=setTimeout(()=>{zoom(k);if(k.slice(0,2)==="cc")spinCard(k.slice(2))},450)};
const lpEnd=()=>clearTimeout(LPt),lpMove=e=>{const t=e.touches?e.touches[0]:e;if(Math.abs(t.clientX-LPx)>10||Math.abs(t.clientY-LPy)>10)clearTimeout(LPt)};
document.addEventListener("touchstart",lpStart,{passive:true});document.addEventListener("touchmove",lpMove,{passive:true});document.addEventListener("touchend",lpEnd);document.addEventListener("touchcancel",lpEnd);document.addEventListener("mousedown",lpStart);document.addEventListener("mouseup",lpEnd);
document.addEventListener("contextmenu",e=>{if(e.target.closest&&e.target.closest(".c"))e.preventDefault()});
document.addEventListener("click",e=>{if(Date.now()<SKP)return;if(LPdone){LPdone=false;return}if(e.target===$("ov")&&$("ov").classList.contains("spin279")){closeZoom();return}const a=e.target.closest("[data-a]");if(a){act(a.dataset.a,a);return}
 const k=e.target.closest("[data-k]");if(!k)return;const kk=k.dataset.k;if(kk[0]=="x"||kk[0]=="g")return;
 if(kk[0]=="l"){if(G){zoom(kk);LPdone=false}return}if(kk.slice(0,2)=="cc"){readCard(kk.slice(2))}else if(G)click(kk)});
/* ===== gestes : zoom au glissement, glisser-déposer ===== */
window.addEventListener("resize",()=>{if(G&&typeof sideR=="function")sideR()});
document.addEventListener("touchmove",e=>{let n=e.target;while(n&&n.nodeType==1&&n!==document.body){const st=getComputedStyle(n);if(/(auto|scroll)/.test(st.overflowY)&&n.scrollHeight>n.clientHeight+1)return;n=n.parentNode}if(e.cancelable)e.preventDefault()},{passive:false});
let D=null,HU=false;const RAISE=76;
const dok=()=>G&&!G.turn&&!G.busy&&!G.over&&!G.mull&&!G.block&&!G.stg;
const dragTarget210=e=>D&&D.k[0]==="b"&&keyAt(e.clientX,e.clientY)?.dataset.k==="eh"?$("eh"):keyAt(...dropPt(e));
const dropPt=e=>{const g=document.getElementById("gh");if(g&&g.getBoundingClientRect){const r=g.getBoundingClientRect();if(r.width)return[r.x+r.width/2,r.y+r.height*.55]}return[e.clientX,e.clientY]};
const keyAt=(x,y)=>{const g=document.getElementById("gh");if(g)g.style.display="none";const el=document.elementFromPoint(x,y);if(g)g.style.display="";const t=el&&el.closest&&el.closest("[data-k]");return t?t:null};
function dragMark(){if(!G)return;const me=G.p[0],en=G.p[1],k=D.k,add=el=>{if(el&&el.classList)el.classList.add("vt")},zone=id=>{const z=$(id);if(z&&z.classList)z.classList.add("dz")};D.no="";
 if(k[0]=="b"){if(G.block)G.block.att.forEach(id=>add(document.querySelector('[data-k="e'+id+'"]')));else add($("eh"));return}const c=me.hand[+k.slice(1)];if(!c)return;
 if(c.land){if(me.landDone)D.no=tr("Tu as déjà posé une énergie ce tour.");else zone("pl");return}
 if(!canPayC(me,c)){D.no=shortage(me,c);return}
 if(!c.sp){if(me.board.length>=5)D.no=tr("Ton plateau est plein (5 créatures).");else zone("pb");return}
 const nu=noUse(me,c);if(nu){D.no=tr(nu);return}
 const tg=c.tg;if(!tg){zone("pb");return}
 if(fourthLocked()){add(document.querySelector('[data-k="e'+fourthTarget()?.id+'"]'));return}
 if(tg=="ec"||tg=="ech")en.board.forEach(x=>add(document.querySelector('[data-k="e'+x.id+'"]')));if(tg=="ech")add($("eh"));
 if(tg=="mc"||tg=="mch")me.board.forEach(x=>add(document.querySelector('[data-k="b'+x.id+'"]')));if(tg=="mch")add($("ph"))}
function arwUp(){const sv=document.getElementById("arw");if(!sv||!D||!D.el)return;const r1=D.el.getBoundingClientRect(),l=sv.querySelector("#arl");l.setAttribute("x1",r1.x+r1.width/2);l.setAttribute("y1",r1.y+r1.height*.35);l.setAttribute("x2",D.lx);l.setAttribute("y2",D.ly)}
function flyIn(el,fr){try{if(!el||!el.animate||!fr)return;el.classList.remove("fxin");const r2=el.getBoundingClientRect();const dx=fr.x-(r2.x+r2.width/2),dy=fr.y-(r2.y+r2.height/2),sc=Math.max(.4,Math.min(2,fr.w/(r2.width||1)));el.animate([{transform:"translate("+dx+"px,"+dy+"px) scale("+sc+") rotate(-4deg)"},{transform:"none"}],{duration:320,easing:"cubic-bezier(.2,.9,.25,1)"})}catch(e){}}
function shakeCard(k){setTimeout(()=>{const el=document.querySelector('[data-k="'+k+'"]');if(el&&el.classList){el.classList.add("shk");setTimeout(()=>el.classList.remove("shk"),450)}},20)}
const clearHt=()=>document.querySelectorAll(".ht").forEach(x=>x.classList.remove("ht"));
const pvHide=()=>{const v=document.getElementById("pv");if(v){v.style.display="none";v.classList.remove("rv")}};
const dEnd=()=>{if(!D)return;clearTimeout(D.pt);pvHide();const g=document.getElementById("gh");if(g)g.remove();const aw=document.getElementById("arw");if(aw)aw.remove();document.querySelectorAll(".vt,.dz").forEach(x=>x.classList.remove("vt","dz"));clearHt();document.querySelectorAll(".foc,.dg").forEach(x=>x.classList.remove("foc","dg"));D=null;syncProspectorGuide()};
const gDown=e=>{if(G?.tcur?.startsWith("look")&&!guidanceOff())return;if(D||!G||!e.target.closest)return;if(HU&&!G.mull&&!e.target.closest("#hand,#bar,#mid,#pv,#ov")){HU=false;$("hand").classList.remove("up")}const el=e.target.closest("#hand .c[data-k],#pb .c[data-k]");if(!el)return;
 D={k:el.dataset.k,el:el,x0:e.clientX,y0:e.clientY,m:null,id:e.pointerId};if(D.k[0]=="h"){syncProspectorGuide();if(!HU){HU=true;D.raise=1;$("hand").classList.add("up")}el.classList.add("foc");D.pt=setTimeout(()=>{if(D&&D.m!="drag"&&G){D.pv=1;zoom(D.k,true)}},280)}};
const startDrag=()=>{D.m="drag";const f=document.querySelector("#hand .c.foc");if(D.k[0]=="h"&&f&&f!==D.el){D.el=f;D.k=f.dataset.k}document.querySelectorAll(".foc").forEach(x=>x.classList.remove("foc"));pvHide();
 dragMark();
 if(D.k[0]=="b"){const sv=document.createElementNS("http://www.w3.org/2000/svg","svg");sv.id="arw";sv.innerHTML="<defs><marker id='arh' viewBox='0 0 10 10' refX='5' refY='5' markerWidth='5' markerHeight='5' orient='auto'><path d='M0 0L10 5L0 10z' fill='#ffd54a'/></marker></defs><line id='arl' stroke='#ffd54a' stroke-width='6' stroke-linecap='round' stroke-dasharray='2 12' marker-end='url(#arh)'/>";document.body.appendChild(sv);arwUp();D.el.classList.add("dg");SKP=Date.now()+600;return}
 const g=D.el.cloneNode(true);g.id="gh";if(D.no)g.classList.add("no");g.className=g.className.replace(/\b(sel|foc|drw|rdy|dg)\b/g,"");g.style.width=D.el.offsetWidth+"px";g.style.height=D.el.offsetHeight+"px";g.style.flex="none";g.style.margin="0";g.style.left=D.lx+"px";g.style.top=D.ly+"px";document.body.appendChild(g);D.el.classList.add("dg");SKP=Date.now()+600};
const gMove=e=>{if(!D||e.pointerId!=D.id)return;D.lx=e.clientX;D.ly=e.clientY;const dx=e.clientX-D.x0,dy=e.clientY-D.y0,hand=D.k[0]=="h";
 if(!D.m){if(G&&G.block&&!hand&&Math.hypot(dx,dy)>14&&(()=>{const c=G.p[0].board.find(x=>x.id==D.k.slice(1));return c&&canBlk(c)})()){startDrag()}
  else if(-dy>18&&-dy>Math.abs(dx)&&dok()&&(hand||(()=>{const c=G.p[0].board.find(x=>x.id==D.k.slice(1));return c&&c.can&&!G.atkd})())){startDrag()}
  else if(hand&&Math.abs(dx)>8&&Math.abs(dx)>Math.abs(dy)){D.m="fan";SKP=Date.now()+600}}
 if(D.m=="fan"&&dok()&&e.clientY<$("hand").getBoundingClientRect().top-RAISE-6)startDrag();
 if(D.m=="fan"){const hr=$("hand").getBoundingClientRect(),f0=document.querySelector("#hand .c"),cr=f0?f0.getBoundingClientRect():hr,t=document.elementFromPoint(Math.max(hr.left+2,Math.min(hr.right-2,e.clientX)),Math.max(cr.top+12,Math.min(cr.bottom-12,e.clientY))),c=t&&t.closest&&t.closest("#hand .c[data-k]");if(c&&!c.classList.contains("foc")){document.querySelectorAll(".foc").forEach(x=>x.classList.remove("foc"));c.classList.add("foc");D.k=c.dataset.k;D.el=c;zoom(D.k,true)}}
 if(D.m=="drag"){const g=document.getElementById("gh");if(g){g.style.left=e.clientX+"px";g.style.top=e.clientY+"px"}arwUp();clearHt();const t=dragTarget210(e);if(t&&t!==D.el&&t.classList.contains("vt")){t.classList.add("ht")}}};
const dDrop=e=>{const d=D,hand=d.k[0]=="h",me=G.p[0],en=G.p[1],t=dragTarget210(e),tk=t?t.dataset.k:null,hr=$("hand").getBoundingClientRect();SKP=Date.now()+600;
 if(hand){const i=+d.k.slice(1),c=me.hand[i];if(!c)return;
  if(tk&&tk[0]=="h")return;
  if(e.clientY>hr.top-RAISE-6&&!(c.land&&(()=>{const q=dropPt(e),pr=$("pl").getBoundingClientRect();return q[1]>=pr.top-6&&q[1]<=pr.bottom})()))return;
  if(!d.no&&!lessonCard(i))d.no="Suis d’abord l’action éclairée sur le plateau.";
  if(d.no){G.msg=d.no;r();tip(d.no,d.k);return}
  const gh=document.getElementById("gh"),gr=gh?gh.getBoundingClientRect():null,fr=gr?{x:gr.x+gr.width/2,y:gr.y+gr.height/2,w:gr.width}:null,nl=me.lands.length,nb=me.board.length;
  setTimeout(()=>{if(!G)return;if(c.land&&me.lands.length>nl&&!me.lands[nl].g){flyIn(document.querySelector('#pl .lstack[data-ixs*=",'+(me.lands.length-1)+',"] .c'),fr)}else if(!c.sp&&me.board.length>nb){flyIn(document.querySelector("#pb .c.fxin")||document.querySelector("#pb .c:last-child"),fr)}},0);
  G.sel=[i];G.att=null;
  if(c.land){if(me.landDone){G.sel=[];G.msg=tr("Impossible pour l’instant.");r()}else act("land")}
  else if(c.sp){if(!canPayC(me,c)){G.sel=[];G.msg=tr("Impossible pour l’instant.");r();return}act("cast");if(G.cast&&tk&&tk!=d.k&&tk[0]!="h"&&t&&t.classList&&t.classList.contains("vt"))castConfirm(tk)}
  else{if(!canPayC(me,c)||me.board.length>=5){G.sel=[];G.msg=tr("Impossible pour l’instant.");r()}else act("play")}
 }else{const id=+d.k.slice(1),c=me.board.find(x=>x.id==id);if(!c)return;
  if(G.block){if(tk&&tk[0]=="e"&&tk!="eh"&&G.block.att.includes(+tk.slice(1))&&canBlkA(c,G.p[1].board.find(x=>x.id==+tk.slice(1)))){delete G.block.by[id];G.block.sel=id;click(tk)}return}
  if(!iOK("atk")||!c.can||e.clientY>d.y0-30)return;G.decl=G.decl||new Set();G.decl.add(id);if(tk==="eh"){r();return playerAttack()}G.msg=tr("Attaquants : {0}. Touche d’autres créatures prêtes ou « Attaquer ».",G.decl.size);r()}};
const pUp=e=>{if(!D||e.pointerId!=D.id)return;const d=D;try{
 if(!d.m&&G&&!G.mull&&!G.block&&e.clientY<d.y0-32){
 const c=d.k[0]==="b"&&G.p[0].board.find(x=>x.id==d.k.slice(1));
 if(G.turn)tip("L’ennemi joue. Attends ton tour.",d.k);
 else if(c&&!c.can)tip(c.resting?"Cette créature pourra attaquer à ton prochain tour.":c.def?"Cette créature sert uniquement à défendre.":"Cette créature ne peut plus attaquer ce tour.",d.k)
 }
 if(d.m=="drag"){if(d.k[0]=="h")HU=false;if(G&&(dok()||G.block))dDrop(e)}}finally{dEnd();$("hand").classList.toggle("up",!!(HU||(G&&G.mull)));SKP=d.m?Date.now()+500:((d.raise||d.pv)?Date.now()+450:SKP)}};
const PE=e=>{const t=(e.touches&&e.touches[0])||(e.changedTouches&&e.changedTouches[0])||e;return{target:e.target,clientX:t.clientX,clientY:t.clientY,pointerId:1}};
let TT=0;["gesturestart","gesturechange","gestureend"].forEach(n=>document.addEventListener(n,e=>{e.preventDefault()},{passive:false}));document.addEventListener("dblclick",e=>{e.preventDefault()},{passive:false});document.addEventListener("touchstart",e=>{if(e.touches&&e.touches.length>1)e.preventDefault()},{passive:false});
document.addEventListener("touchstart",e=>{TT=Date.now();gDown(PE(e))},{passive:true});
document.addEventListener("touchmove",e=>{TT=Date.now();gMove(PE(e))},{passive:false});
document.addEventListener("touchend",e=>{TT=Date.now();pUp(PE(e))});
document.addEventListener("touchcancel",e=>{TT=Date.now();if(D){if(D.m)SKP=Date.now()+500;dEnd()}});
document.addEventListener("mousedown",e=>{if(Date.now()-TT>800)gDown(PE(e))});
document.addEventListener("mousemove",e=>{if(Date.now()-TT>800)gMove(PE(e))});
document.addEventListener("mouseup",e=>{if(Date.now()-TT>800)pUp(PE(e))});

function logR(){if(!G)return;const L=G.log=G.log||[];const m=G.msg;if(m&&m!==G.lm&&!G.mull){G.lm=m;const who=G.turn?1:0;if(G.lw!==who){G.lw=who;L.push({h:1,t:who?"🤖 "+tr("Tour adverse"):"🧙 "+tr("Ton tour")})}L.push({t:m});if(L.length>120)L.splice(0,L.length-120)}if(G.lgo)lgR()}
function lgR(){const L=G.log||[],p=$("lgp");p.style.display=G.lgo?"block":"none";if(!G.lgo)return;p.innerHTML="<div class='lgh'><b>📜 "+tr("Journal")+"</b><button class='g' data-a='lg'>✕</button></div><div class='lgl'>"+L.map(x=>x.h?"<div class='lgs'>"+esc(x.t)+"</div>":"<div class='lgi'>"+esc(x.t)+"</div>").join("")+"</div>";const l=p.querySelector(".lgl");if(l)l.scrollTop=l.scrollHeight}
let MT=null,ML="";const stgTxt=()=>!G||!G.stg?"":tr(G.stg.ab=="elc"?"⚡ Éclair : touche une créature adverse pour lui infliger 1 dégât.":G.stg.ab=="resd"?"💧 Ressac : touche une créature adverse pour lui infliger 1 dégât.":G.stg.ab=="res"?"💧 Ressac : touche une de tes créatures blessées ou ton héros pour le soigner de 1 PV.":G.stg.ab=="eini"?"⚡ Éclair : touche une de tes créatures pour lui donner Initiative ce tour.":"🌱 Racines : touche une autre de tes créatures pour lui donner +1 PV.");
function msgR(){const m=$("msg");if(!m||!m.classList)return;const t=m.textContent||"";if(G&&(G.mull||G.turn||G.stg)&&!G.over){m.classList.add("show");ML=t;clearTimeout(MT);return}if(t!==ML){ML=t;m.classList.add("show");clearTimeout(MT);MT=setTimeout(()=>m.classList.remove("show"),2600)}if(!t)m.classList.remove("show")}
r=(f=>function(){if(G&&G.note){G.msg=(G.msg&&G.msg!=tr("À toi !")?G.msg+" ":"")+G.note;G.note=null}if(G&&!G.turn)G.phase=G.decl||G.show?1:G.atkd?2:0;if(idleNow()&&!G.mini&&!G.intro){const IDL=tr("Plus rien à jouer : ton tour se termine.");if(!(G.msg||"").includes(IDL))G.msg=(G.msg&&G.msg!=tr("À toi !")?G.msg+" ":"")+IDL}f();settleEnergy();fxPost();sideR();pilesR();msgR();logR();tut();disc();autoEnd();autoAtk();updateFusionNotices();fxR();if(G&&G.dq&&G.dq.length&&!DRW)drawFx();checkpoint()})(r);
try{fetch("art/list.json").then(x=>x.json()).then(j=>{ART=withForms({...(j||{}),...portraits210});if(G&&!G.over)r();else homeR()}).catch(()=>{})}catch(e){}
const MIG=id=>{const m=id.match(/^c:(\w+):(\d)$/);if(m){const i=+m[2];return i==0?id:i==1?"n:pel":i==2?"c:"+m[1]+":1":i==3?"n:ele":"n:col"}if(/^(hc|fc):/.test(id))return null;return id};
try{const dv0=gameStore.getItem("eldv");if(!dv0||+dv0<2){DK.forEach(d=>{const n={};for(const id in d.cnt){const k=MIG(id);if(k&&cardById(k))n[k]=Math.min((n[k]||0)+d.cnt[id],k[0]=="l"?99:3)}d.cnt=n});saveDk();const sn=JSON.parse(gameStore.getItem("elsn"));if(Array.isArray(sn))gameStore.setItem("elsn",JSON.stringify(sn.map(MIG).filter(Boolean)));gameStore.setItem("eldv","2")}}catch(e){}
try{const o=JSON.parse(gameStore.getItem("elord"));if(Array.isArray(o))SV.ord=o.filter(e=>LANDS.includes(e));else SV.ord=LANDS.filter(e=>SV.ex[e]>0).sort((a,b)=>SV.ex[b]-SV.ex[a]);SV.fu=gameStore.getItem("elfu")=="1"?1:0;{const ad=JSON.parse(gameStore.getItem("eladk"));if(ad&&typeof ad=="object")SV.adk=ad}const sn=JSON.parse(gameStore.getItem("elsn"));if(Array.isArray(sn))SV.sn=new Set(sn);else{SV.ord.forEach(e=>{Object.keys(mapDeck(e)).forEach(i=>SV.sn.add(i));Object.keys(LK).filter(i=>i.split(":")[1]==e&&!lkOf(i)).forEach(i=>SV.sn.add(i))});if(!lkOf("n:esp"))SV.sn.add("n:esp");saveSn()}}catch(e){}
try{if(gameStore.getItem("eldv")=="2"){DK.forEach(d=>d.cnt=M3c(d.cnt));saveDk();for(const e in SV.adk)SV.adk[e]=M3c(SV.adk[e]);SV.sn=new Set([...SV.sn].map(M3));if(SV.ord.some(e=>elv(e)>=2))SV.sn.add("n:esp");gameStore.setItem("eladk",JSON.stringify(SV.adk));saveSn();gameStore.setItem("eldv","3")}}catch(e){}
try{if(gameStore.getItem("eldv")=="3"){DK.forEach(d=>d.cnt=M3c(d.cnt));saveDk();for(const e in SV.adk){const v=SV.adk[e];if(v&&v.cnt)v.cnt=M3c(v.cnt);else SV.adk[e]=M3c(v)}SV.sn=new Set([...SV.sn].map(M3));gameStore.setItem("eladk",JSON.stringify(SV.adk));saveSn();gameStore.setItem("eldv","4")}}catch(e){}
try{if(gameStore.getItem("eldv")=="4"){DK.forEach(d=>d.cnt=M3c(d.cnt));saveDk();for(const e in SV.adk){const v=SV.adk[e];if(v&&v.cnt)v.cnt=M3c(v.cnt);else SV.adk[e]=M3c(v)}const sn=[...SV.sn];if(sn.some(i=>/^c:\w+:2$|^dr:/.test(i))&&SV.ord.some(e=>elv(e)>=10))sn.push("n:drg");SV.sn=new Set(sn.map(M3s).filter(i=>i!="n:drg"||SV.ord.some(e=>elv(e)>=10)));gameStore.setItem("eladk",JSON.stringify(SV.adk));saveSn();gameStore.setItem("eldv","5")}}catch(e){}
try{$("foot").insertBefore($("mid"),$("piles"))}catch(e){}
moveOldDecks();loadUnread();if(fixOrd()){saveXp();saveSV()}restoreFight();showHome("map");
SV.mate=String(localRead("mate")||"").slice(0,16);
SV.avatar=localRead("avatar")==="f"?"f":localRead("avatar")==="m"?"m":null;
const title204=$("launch204"),play204=$("play204"),account204=$("account204"),pet204=$("pet204");
let departing204=false,nap204;
const motion204=()=>!DVOFF&&(mode208==="1"||!systemReduced208());
const avvaSky=$("avvaSky"),avvaFrame=$("avvaFrame");
const skyActive=()=>title204.open&&!departing204&&!document.hidden&&motion204();
let skyAttempt=0;
function stopSky(){
 ++skyAttempt;
 avvaSky.autoplay=false;
 avvaSky.pause();
 avvaFrame.classList.remove("running")
}
function syncAvvaSky(gesture=false){
 if(!skyActive()){stopSky();return}
 avvaSky.muted=true;
 avvaSky.defaultMuted=true;
 avvaSky.playsInline=true;
 avvaSky.autoplay=true;
 if(!avvaSky.hasAttribute("src"))avvaSky.src="art/avva-10.mp4";
 if(avvaSky.paused===false&&!avvaSky.error&&(gesture!==true||avvaFrame.classList.contains("running")))return;
 const attempt=++skyAttempt;
 avvaSky.play()?.catch(err=>{
  if(attempt!==skyAttempt||!skyActive())return;
  avvaFrame.classList.remove("running");
  if(err.name!=="NotAllowedError"&&err.name!=="AbortError")console.warn("Lecture de l’accueil",err.name)
 })
}
function showSky(){
 if(skyActive()&&!avvaSky.paused&&avvaSky.readyState>=2)avvaFrame.classList.add("running")
}
avvaSky.addEventListener("playing",showSky);
avvaSky.addEventListener("timeupdate",showSky);
avvaSky.addEventListener("error",()=>{
 avvaFrame.classList.remove("running");
 console.warn("Chargement de l’accueil",avvaSky.error?.code)
});
avvaSky.addEventListener("canplay",()=>{if(skyActive()&&avvaSky.paused)syncAvvaSky()});
// Appeler play directement dans le geste, sans retarder les commandes du jeu.
function retrySky(){
 if(!skyActive())return;
 if(avvaSky.error)avvaSky.load();
 syncAvvaSky(true)
}
for(const event of ["touchend","click","keydown"])title204.addEventListener(event,retrySky,{capture:true,passive:true});
document.addEventListener("visibilitychange",syncAvvaSky);
title204.addEventListener("close",syncAvvaSky);
addEventListener("pagehide",stopSky);
window.matchMedia?.("(prefers-reduced-motion: reduce)")?.addEventListener?.("change",syncAvvaSky);
function refresh204(){
 $("walker212").src=walker212();
 play204.textContent=G&&!G.over?"Reprendre le duel":SV.ord.length||AC?"Continuer":"Jouer";
 play204.classList.toggle("long212",!!(G&&!G.over));
 account204.textContent=AC?"Mon compte":"Retrouver ma progression";
}
function wake204(){
 clearTimeout(nap204);pet204.classList.remove("sleep204");
 nap204=setTimeout(()=>{if(title204.open&&motion204())pet204.classList.add("sleep204")},30000)
}
function welcome204(){if(testMode)return;
 departing204=false;title204.classList.remove("leaving204");refresh204();
 if(!title204.open){if(title204.showModal)title204.showModal();else title204.setAttribute("open","")}
 $("scene204").focus?.({preventScroll:true});wake204();syncAvvaSky()
}
function enter204(action){
 if(departing204)return;
 departing204=true;stopSky();clearTimeout(nap204);title204.classList.add("leaving204");
 const finish=()=>{
  if(title204.close)title204.close();else title204.removeAttribute("open");
  title204.classList.remove("leaving204");
  if(action==="account"){H.msg="";loginGate();return}
  if(G&&!G.over){act("resume",{});return}
  if(SV.ord.length){showHome("map");return}
  if(!AC){act("gnew",{});return}
  H.busy=true;H.msg="Synchronisation…";loginGate();
  pull().then(()=>{H.busy=false;H.gate=0;$("ovb").classList.remove("gq");H.msg="";restoreFight();showHome("map");if(!SV.ord.length&&!G)tutIntro(0)}).catch(()=>{H.busy=false;H.msg="Synchronisation indisponible. Réessaie avant de commencer une nouvelle aventure.";loginGate()})
 };
 if(action==="play"&&motion204())setTimeout(finish,SV.ord.length||G?320:650);else finish()
}
title204.addEventListener("cancel",e=>e.preventDefault());
play204.onclick=()=>enter204("play");
account204.onclick=()=>enter204("account");

title204.addEventListener("pointerdown",wake204);
pet204.onclick=()=>{
 wake204();if(!motion204())return;
 for(let i=0;i<10;i++){
  const el=document.createElement("i");el.className="spark204 ember204";
  pet204.appendChild(el);
  el.animate([{left:"50%",top:"50%",opacity:1},{left:(-40+Math.random()*180)+"%",top:"-45%",opacity:0}],{duration:540+i*22,easing:"ease-out"});
  setTimeout(()=>el.remove(),850)
 }
};
// Prologue V03. Les coordonnées suivent celles de l'accueil animé (512 × 656).
function startMirIntro(){
 const skip=$("skipMir"),canvas=$("mirIntro"),actions=$("actions204"),party=$("party212");
 if(!title204.open||!motion204()||!canvas.getContext)return;
 const ctx=canvas.getContext("2d");
 if(!ctx)return;
 let active=true,started=false,raf=0,elapsed=0,last=null,limit;
 const paper=new Image(),rose=new Image(),logo=new Image(),spark=document.createElement("canvas");
 spark.width=spark.height=64;
 const light=spark.getContext("2d"),halo=light.createRadialGradient(32,32,0,32,32,32);
 halo.addColorStop(0,"#fff9ce");halo.addColorStop(.24,"#ffdd8aa0");halo.addColorStop(1,"#ffcb5400");
 light.fillStyle=halo;light.fillRect(0,0,64,64);
 const clamp=x=>Math.max(0,Math.min(1,x)),smooth=x=>clamp(x)**2*(3-2*clamp(x));
 const dust=Array.from({length:68},()=>[Math.random(),Math.random(),Math.random()*6.28,6+17*Math.random()]);
 const symbols=[[96,163,222,39,"#790f06","#cc2914"],[202,223,168,36,"#431e10","#895123"],
  [310,223,168,36,"#102657","#1852bc"],[416,163,222,38,"#7e756d","#b0aaa2"]];
 function finish(){
  if(!active)return;
  active=false;clearTimeout(limit);cancelAnimationFrame(raf);
  skip.hidden=true;party.inert=actions.inert=false;
  skip.removeEventListener("click",finish);
  title204.removeEventListener("cancel",finish);
  title204.removeEventListener("close",finish);
  document.removeEventListener("visibilitychange",visibility);
  window.removeEventListener("pagehide",finish);
  canvas.width=canvas.height=1;
  if(title204.open&&!departing204){$("scene204").focus({preventScroll:true});syncAvvaSky()}
 }
 function visibility(){last=null}
 function glint(x,y,r,a){
  ctx.globalAlpha=clamp(a);ctx.drawImage(spark,x-r,y-r,2*r,2*r);
  ctx.fillStyle="#fff8d5";ctx.fillRect(x-.45,y-r*.36,.9,r*.72);ctx.fillRect(x-r*.25,y-.45,r*.50,.9);
  ctx.globalAlpha=1
 }
 const gold=document.createElement("canvas");
 gold.width=504;gold.height=216;
 const ink=gold.getContext("2d");
 function gild(t){
  ink.clearRect(0,0,504,216);ink.drawImage(logo,0,0,504,216);
  const x=525*(t-1.40);
  const sheen=ink.createLinearGradient(x-48,0,x+48,31);
  sheen.addColorStop(0,"#fff4aa00");sheen.addColorStop(.5,"#fff4aa99");sheen.addColorStop(1,"#fff4aa00");
  ink.globalCompositeOperation="source-atop";ink.fillStyle=sheen;ink.fillRect(0,0,504,216);
  ink.globalCompositeOperation="source-over";return gold
 }
 function paint(t){
  const w=skip.clientWidth,h=skip.clientHeight,b=avvaFrame.getBoundingClientRect(),box=skip.getBoundingClientRect();
  if(!w||!h||!b.width)return;
  const scale=Math.min(devicePixelRatio||1,2,1920/Math.max(w,h)),k=b.width/512;
  if(canvas.width!==Math.round(w*scale)||canvas.height!==Math.round(h*scale)){
   canvas.width=Math.round(w*scale);canvas.height=Math.round(h*scale)
  }
  ctx.setTransform(scale,0,0,scale,0,0);
  ctx.drawImage(paper,0,0,w,h);
  const diameter=Math.min(w*402/512,h*402/1108);
  if(rose.naturalWidth)ctx.drawImage(rose,(w-diameter)/2,h*608/1108-diameter/2,diameter,diameter);
  ctx.save();ctx.translate(b.left-box.left,b.top-box.top);ctx.scale(k,k);
  for(const [x,y,phase,speed] of dust){
   const f=.5+.5*Math.sin(phase+t*2.7);
   ctx.globalAlpha=f*.55;
   ctx.drawImage(spark,(x*w-b.left+box.left)/k+7*Math.sin(phase+t),y*h/k-t*speed,5,5)
  }
  ctx.globalAlpha=1;
  ctx.save();
  ctx.beginPath();ctx.rect(88,10,336,144*clamp((t-.3)/2.1));ctx.clip();
  ctx.shadowColor="#43180099";ctx.shadowBlur=5;ctx.shadowOffsetY=3;
  ctx.drawImage(t>1.3&&t<2.65?gild(t):logo,88,10,336,144);ctx.restore();
  glint(247,38,28,Math.exp(-(((t-2.02)/.24)**2)));
  for(const [x,tip,edge,r,dark,bright] of symbols){
   function draw(x1,y1,x2,y2,begin,duration){
    if(t<begin)return;
    const a=clamp((t-begin)/duration),px=x1+a*(x2-x1),py=y1+a*(y2-y1);
    ctx.beginPath();ctx.moveTo(x1,y1);ctx.lineTo(px,py);
    ctx.lineWidth=3.2;ctx.strokeStyle=dark;ctx.stroke();
    ctx.lineWidth=1.6;ctx.strokeStyle=bright;ctx.stroke();
    if(a<1)glint(px,py,14,Math.min(1,(t-2.4)*5,(7.5-t)*4))
   }
   draw(x-r,edge,x,tip,2.4,1.7);
   draw(x,tip,x+r,edge,4.1,1.7);
   draw(x+r,edge,x-r,edge,5.8,1.7);
   if(x===202||x===416){const y=x===202?193:194;draw(x+22,y,x-22,y,6.2,1.3)}
  }
  ctx.restore();
  if(t<.51){ctx.fillStyle="rgba(22,13,8,"+(.76*(1-smooth(t/.51)))+")";ctx.fillRect(0,0,w,h)}
  if(t>7.5){
   const fade=ctx.createLinearGradient(0,0,0,h);
   for(let j=0;j<=12;j++)fade.addColorStop(j/12,"rgba(0,0,0,"+smooth((t-7.5-1.35*j/12)/4.65)+")");
   ctx.globalCompositeOperation="destination-out";ctx.fillStyle=fade;ctx.fillRect(0,0,w,h);ctx.globalCompositeOperation="source-over"
  }
 }
 function tick(now){
  if(!active)return;
  if(!motion204()||!title204.open||departing204)return finish();
  if(!document.hidden){
   if(last!==null)elapsed+=(now-last)/1000;
   last=now;
   if(elapsed>=13.5)return finish();
   try{paint(elapsed);canvas.style.background="transparent"}catch(error){console.warn("Introduction",error);return finish()}
  }
  raf=requestAnimationFrame(tick)
 }
 function ready(){
  if(!active||started||!paper.naturalWidth||!logo.naturalWidth)return;
  started=true;clearTimeout(limit);raf=requestAnimationFrame(tick)
 }
 party.inert=actions.inert=true;skip.hidden=false;
 skip.addEventListener("click",finish);
 title204.addEventListener("cancel",finish);
 title204.addEventListener("close",finish);
 document.addEventListener("visibilitychange",visibility);
 window.addEventListener("pagehide",finish);
 canvas.style.background="#27160c";
 limit=setTimeout(finish,3500);
 paper.onload=logo.onload=ready;paper.onerror=logo.onerror=finish;
 rose.src="art/intro-v03-rose.webp";paper.src="art/intro-v03-parchemin.webp";logo.src="art/intro-v03-mir.webp"
}
welcome204();openRecovery();addEventListener("hashchange",openRecovery);
startMirIntro();
if(AC&&SV.ord.length)pull().then(()=>{if($("home").style.display==="flex")homeR();refresh204()}).catch(()=>{});
addEventListener("pageshow",e=>{if(e.persisted&&!title204.open)welcome204();else syncAvvaSky()});
