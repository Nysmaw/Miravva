// Ambiances locales. Aucun téléchargement, aucun son avant le premier geste.
(() => {
 let ctx, sortie, bruit, houle, courant, prochain=0, niveaux=0;
 const appuis=[0,0];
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
   const f=.89+hasard()*.21, v=i ? .59 : 1;
   souffle((bois?925:225)*f,bois?2:.73,false,t,frappe(t,.154,v*.92)).stop(t+.16);
   if(bois){
     cri(t,191*f,142*f,.153,.22*v);cri(t,412*f,365*f,.084,.085*v);
   }else{
     souffle(2700*f,.81,false,t+.017,frappe(t+.017,.14,v*.2)).stop(t+.16);
   }
 }
 window.paysageSonore={suivre(mer,rive,p,q,z,w,a,b){
   if(!ctx||ctx.state!=="running")return;
   const t=ctx.currentTime;
   if(t>=niveaux){
     houle.setTargetAtTime(.023+.38*mer,t,.34);
     courant.setTargetAtTime(.245*rive,t,.21);
     basses.setTargetAtTime(.245*rive,t,.21);
     niveaux=t+.08;
   }
   if(t>=prochain){
     const f=2350+940*hasard(), v=.018+.023*hasard();
     cri(t,f*.78,f*1.14,.167,v);cri(t+.163,f*1.22,f*.81,.124,v*.85);
     if(hasard()<.62)cri(t+.327,f*.92,f*1.27,.14,v*.7);
     prochain=t+3.4+hasard()*7.8;
   }
   for(let i=0;i<2;i++){
     const n=Math.floor(((i?q:p)-.296)*2);
     if(n>appuis[i]&&(i?b:a)>.08)pas(t,(i?w:z)>=83,i);
     appuis[i]=n;
   }
 }};
})();
