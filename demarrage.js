
document.getElementById("vr").textContent=document.getElementById("gameVersion").textContent;
let testMode=false,checkingUnlock=false;
const ownerDigest="ba82924a3edcc26c82e991aa1bf1df270a2ac7488b464ebe8b7b8a93606c5976";
const sandboxData=new Map();
const gameStore={
 getItem(k){return testMode?(sandboxData.get(k)??null):localStorage.getItem(k)},
 setItem(k,v){if(testMode)sandboxData.set(k,String(v));else localStorage.setItem(k,v)},
 removeItem(k){if(testMode)sandboxData.delete(k);else localStorage.removeItem(k)}
};
async function matchesOwner(email){
 if(!email||typeof email!=="string")return false;
 const bytes=await crypto.subtle.digest("SHA-256",new TextEncoder().encode("miravva/unlock/"+email.trim().toLowerCase()));
 return Array.from(new Uint8Array(bytes),b=>b.toString(16).padStart(2,"0")).join("")===ownerDigest
}
// Reconnaît le compte de Pierre sans réseau, pour le bouton « Gagner » des duels.
let ownerSeen={mail:null,ok:false};
function isOwner(){
 const mail=testMode?null:AC?.email;
 if(!mail)return false;
 if(ownerSeen.mail!==mail){
  const seen=ownerSeen={mail,ok:false};
  matchesOwner(mail).then(ok=>{seen.ok=ok;if(ok&&ownerSeen===seen&&H.tab==="map"&&$("home").style.display==="flex")homeR()}).catch(()=>{})
 }
 return ownerSeen.ok
}
async function ownerSession(){
 const session=AC;
 try{
  if(testMode||!session?.id||!session.tok||!await matchesOwner(session.email))return null;
  await syncQueue;
  if(AC!==session||testMode)return null;
  if(Date.now()>=AC.exp)await ensure();
  const current=AC;
  if(current?.id!==session.id||!current.tok)return null;
  const token=current.tok;
  const u=await sb("/auth/v1/user",{cache:"no-store"},token);
  if(!u?.email_confirmed_at||u.id!==current.id||!await matchesOwner(u.email))return null;
  return AC===current&&AC.tok===token&&Date.now()<AC.exp?current:null
 }catch{return null}
}
// Compteur anonyme : le téléphone garde seulement la date du dernier jour compté, rien n'identifie le joueur.
const COUNT_HOST="nysmaw.github.io";
const parisDay=(d=new Date())=>{const p=Object.fromEntries(new Intl.DateTimeFormat("en",{timeZone:"Europe/Paris",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(d).map(x=>[x.type,x.value]));return p.year+"-"+p.month+"-"+p.day};
let countQueue=Promise.resolve();
function countOff(){try{return localStorage.getItem("miravvaCount")==="off"}catch(e){return true}}
function countPlay(finished){
 if(testMode||location.hostname!==COUNT_HOST||countOff())return;
 countQueue=countQueue.then(async()=>{
  if(testMode||countOff()||await matchesOwner(AC?.email))return;
  const last=localStorage.getItem("miravvaCount"),day=parisDay(),player=last!==day;
  if(!player&&!finished)return;
  const r=await fetch(SB+"/rest/v1/rpc/compter",{method:"POST",keepalive:true,headers:{apikey:SK,"Content-Type":"application/json"},body:JSON.stringify({joueur:player,nouveau:!last,partie:!!finished})});
  if(r.ok&&!countOff())localStorage.setItem("miravvaCount",day)
 }).catch(()=>{})
}
function countSettings(){
 const off=countOff();
 return "<div class='pn'><h3>Compteur anonyme</h3><small>Le jeu compte les joueurs et les duels terminés par jour, sans nom ni identifiant. "+(off?"Tu n’es pas compté.":"Tu peux refuser.")+"</small><p class='bt'><button class='g' data-a='countToggle'>"+(off?"Participer au compteur":"Ne pas me compter")+"</button></p></div>"
}
function toggleCount(){
 // Au retour, la date du jour évite de recompter ce téléphone comme nouveau joueur.
 try{localStorage.setItem("miravvaCount",countOff()?parisDay():"off")}catch(e){}
 homeR()
}
async function showCounts(slot){
 let text;
 try{
  const rows=await sb("/rest/v1/rpc/lire_compteur",{method:"POST",body:"{}"},AC.tok);
  const day=parisDay(),t=rows.find(x=>x.jour===day)||{joueurs:0,parties:0};
  const sum=k=>rows.reduce((n,x)=>n+x[k],0);
  text="<b>Aujourd’hui</b> : "+t.joueurs+" joueur(s), "+t.parties+" duel(s)<br><b>Depuis le début</b> : "+sum("nouveaux")+" joueur(s), "+sum("parties")+" duel(s)"+
   rows.filter(x=>x.jour!==day).slice(0,7).map(x=>"<br>"+x.jour.slice(8)+"/"+x.jour.slice(5,7)+" : "+x.joueurs+" joueur(s), "+x.parties+" duel(s)").join("")
 }catch(e){text="Compteur indisponible pour le moment."}
 if(slot===$("ownerTool")&&H.tab==="set")slot.insertAdjacentHTML("beforeend","<div id='counts312'><h3>Joueurs</h3><small>"+text+"</small></div>")
}
async function showOwnerTool(){
 if(testMode||!AC||H.tab!=="set")return;
 const slot=$("ownerTool");
 if(!slot||!await ownerSession()||slot!==$("ownerTool")||H.tab!=="set")return;
 slot.innerHTML="<p class='bt'><button data-a='unlockAccount'>Tout débloquer</button></p><small>Mode test temporaire · Ta sauvegarde reste intacte.</small>";
 showCounts(slot)
}
async function startOwnerTest(){
 const slot=$("ownerTool");
 if(checkingUnlock||testMode||H.busy||!AC||H.tab!=="set"||!slot)return;
 checkingUnlock=true;
 try{
  const owner=await ownerSession();
  if(H.tab!=="set"||slot!==$("ownerTool"))return;
  if(!owner||owner!==AC){slot.textContent="Session non vérifiée. Reconnecte-toi pour réessayer.";return}
  if(!confirm("Ouvrir une partie de test avec toutes les cartes et les quatre parcours terminés ? Les changements du test seront perdus en quittant ce mode."))return;
  if(G&&!G.over)checkpoint();
  const nickname=gameStore.getItem("elpn")||owner.pseudo||"";
  testMode=true;
  AC=null;loadedProfile=null;G=null;
  gameStore.setItem("elpn",nickname);
  SV.ord=[...new Set([...SV.ord,...LANDS])];
  SV.ex=Object.fromEntries(LANDS.map(e=>[e,19]));
  SV.xp=76;SV.fu=1;SV.cr=1;SV.pr=1;SV.ct=1;SV.q={};
  SV.sn=new Set(ALLIDS());SV.adk={};unread.clear();
  Object.assign(H,{me:SV.ord[0],mi:null,bub:0,card:null,reset:false,ed:null,dopen:null,dt:"mine",gate:0});
  showHome("cards");$("hb").scrollTop=0
 }finally{checkingUnlock=false}
}

const LANDS=["feu","eau","terre","air"];
const systemReduced208=()=>window.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches===true;
let DVOFF=false,mode208="auto";
try{
 const saved=gameStore.getItem("elAnimations");
 if(saved==="0"||saved==="1")mode208=saved;
 else if(saved===null&&gameStore.getItem("eldv")==="0"){mode208="0";gameStore.setItem("elAnimations","0")}
}catch(e){}
let mapMode208=mode208,MAPOFF=false;
try{
 const saved=gameStore.getItem("elMapAnimations");
 if(["0","1","auto"].includes(saved))mapMode208=saved;
 else gameStore.setItem("elMapAnimations",mapMode208)
}catch(e){}
if(mode208==="1"||(mode208==="auto"&&!systemReduced208())){
 const sky=document.getElementById("avvaSky");
 sky.muted=true;
 sky.src="art/avva-10.mp4"
}
