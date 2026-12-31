// Ambiances locales. Aucun téléchargement, aucun son avant le premier geste.
(() => {
 let ctx, sortie, bruit, houle, courant, prochain=0, niveaux=0;
 const appuis=[null,null], precedents=[-1,-1], banque=[];
 function chargerPas(){
   const data=atob("__PAS_PCM__");
   for(let k=0;k<12;k++){
     const piste=ctx.createBuffer(1,4400,16000), a=piste.getChannelData(0);
     for(let j=0;j<a.length;j++){
       const i=(k*4400+j)*2;
       const v=data.charCodeAt(i)+256*data.charCodeAt(i+1);
       a[j]=(v>=32768?v-65536:v)/32768;
     }
     banque.push(piste);
   }
 }
 const hasard=Math.random;
 function gain(niveau,cible=sortie){
   const g=ctx.createGain();g.gain.value=niveau;g.connect(cible);return g;
 }
 function souffle(freq,q,continu,debut,volume){
   const source=ctx.createBufferSource(), filtre=ctx.createBiquadFilter();
   source.buffer=bruit;source.loop=continu;
   filtre.type="bandpass";filtre.frequency.value=freq;filtre.Q.value=q;
   source.connect(filtre);filtre.connect(volume);
   source.start(debut,hasard()*2.5);
   return source;
 }
 function eau(freq,q,duree,amplitude){
   const niveau=gain(0), onde=gain(.65,niveau);
   souffle(freq,q,true,0,onde);
   const oscillation=ctx.createOscillator(), modul=gain(amplitude,onde.gain);
   oscillation.frequency.value=1/duree;oscillation.connect(modul);oscillation.start();
   return niveau.gain;
 }
 function toucher(){
   if(!ctx){
     const Audio=window.AudioContext||window.webkitAudioContext;
     if(!Audio)return;
     ctx=new Audio();
     chargerPas();
     sortie=gain(.71,ctx.destination);
     bruit=ctx.createBuffer(1,ctx.sampleRate*3,ctx.sampleRate);
     const data=bruit.getChannelData(0);
     for(let i=0;i<data.length;i++)data[i]=hasard()*2-1;
     houle=eau(405,.55,5.3,.33);
     courant=eau(1550,.52,1.31,.1);
     const grave=gain(0);
     basses=grave.gain;
     souffle(480,.85,true,0,gain(.75,grave));
     prochain=ctx.currentTime+.65;
   }
   if(ctx.state!=="running")ctx.resume().catch(()=>{});
 }
 let basses;
 for(const ev of ["pointerdown","touchstart","touchend","mousedown"])
   window.addEventListener(ev,toucher,{capture:true,passive:true});
 document.addEventListener("visibilitychange",()=>{
   if(!ctx)return;
   if(document.hidden)ctx.suspend();else ctx.resume().catch(()=>{});
 });
 function frappe(t,d,v){
   const e=gain(0);
   e.gain.setValueAtTime(0,t);
   e.gain.linearRampToValueAtTime(v,t+Math.min(.012,d*.08));
   e.gain.exponentialRampToValueAtTime(.0001,t+d);
   return e;
 }
 function cri(t,a,b,d,v){
   const o=ctx.createOscillator();
   o.frequency.setValueAtTime(a,t);o.frequency.exponentialRampToValueAtTime(b,t+d*.65);
   o.frequency.exponentialRampToValueAtTime(b*.84,t+d);
   o.connect(frappe(t,d,v));o.start(t);o.stop(t+d);
 }
 function pas(t,bois,i){
   const sol=bois?1:0;
   let k=Math.floor(hasard()*(precedents[sol]<0?6:5));
   if(precedents[sol]>=0 && k>=precedents[sol])k++;
   precedents[sol]=k;
   const source=ctx.createBufferSource();
   source.buffer=banque[6*sol+k];
   source.connect(gain(i ? .026 : .111));
   source.start(t);
 }
 window.paysageSonore={suivre(mer,rive,p,q,z,w,a,b,oiseaux=1){
   if(!ctx||ctx.state!=="running")return;
   const t=ctx.currentTime;
   if(t>=niveaux){
     houle.setTargetAtTime(.023+.38*mer,t,.34);
     courant.setTargetAtTime(.245*rive,t,.21);
     basses.setTargetAtTime(.245*rive,t,.21);
     niveaux=t+.08;
   }
   if(t>=prochain && oiseaux>.01){
     const f=2350+940*hasard(), v=(.018+.023*hasard())*oiseaux;
     cri(t,f*.78,f*1.14,.167,v);cri(t+.163,f*1.22,f*.81,.124,v*.85);
     if(hasard()<.62)cri(t+.327,f*.92,f*1.27,.14,v*.7);
     prochain=t+3.4+hasard()*7.8;
   }
   for(let i=0;i<2;i++){
     const n=i?q:p;
     if(appuis[i]!==null && n>appuis[i] && (i?b:a)>.08)pas(t,Math.abs((i?w:z)-90)<=7,i);
     appuis[i]=n;
   }
 }};
})();
