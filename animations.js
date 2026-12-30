// Miravva — Effets visuels. Les fonctions sont appelées par le jeu après son initialisation.

// Délais et animation des cartes
const SPD=false;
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
function flyIn(el,fr){try{if(!el||!el.animate||!fr)return;el.classList.remove("fxin");const r2=el.getBoundingClientRect();const dx=fr.x-(r2.x+r2.width/2),dy=fr.y-(r2.y+r2.height/2),sc=Math.max(.4,Math.min(2,fr.w/(r2.width||1)));el.animate([{transform:"translate("+dx+"px,"+dy+"px) scale("+sc+") rotate(-4deg)"},{transform:"none"}],{duration:320,easing:"cubic-bezier(.2,.9,.25,1)"})}catch(e){}}
function shakeCard(k){setTimeout(()=>{const el=document.querySelector('[data-k="'+k+'"]');if(el&&el.classList){el.classList.add("shk");setTimeout(()=>el.classList.remove("shk"),450)}},20)}
function deRev(a,cb){const e=a.dataset.e,s=a.querySelector('span'),pa=a.parentNode;if(!s||!s.animate){cb();return}pa.style.pointerEvents='none';a.style.zIndex=5;s.animate([{transform:'scale(1) rotate(0)',opacity:1},{transform:'scale(0) rotate(180deg)',opacity:0}],{duration:380,easing:'ease-in',fill:'forwards'}).onfinish=()=>{s.innerHTML=icoS(e);s.animate([{transform:'scale(0)',opacity:0},{transform:'scale(1.4)',opacity:1,offset:.6},{transform:'scale(1)',opacity:1}],{duration:480,easing:'ease-out',fill:'forwards'});a.style.borderColor=LZC[e];a.animate([{boxShadow:'0 0 0 0 '+LZC[e]},{boxShadow:'0 0 26px 8px '+LZC[e]},{boxShadow:'0 3px 8px #0004'}],{duration:900});const r=document.createElement('div');r.className='lzr';r.style.borderColor=LZC[e];a.appendChild(r);setTimeout(()=>r.remove(),700)};setTimeout(()=>{pa.style.pointerEvents='';cb()},1250)}

// Dépense d’énergie et transfert de mana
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
function recent(map,item){return map.has(item)&&Date.now()-map.get(item)<900}

// Formation des terrains et annonces de fusion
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

// Attaques, dégâts et retour des cartes
function damageLabel(rect,n){
 const el=document.createElement("b");el.className="damage203";
 const previous=[...document.querySelectorAll(".damage203")].filter(n=>n.style.left===rect.left+rect.width/2+"px");
 if(previous.length)el.style.marginLeft=(previous.length%2?1:-1)*Math.min(26,rect.width*.32)+"px";el.textContent="−"+Math.max(0,n);
 el.style.left=rect.left+rect.width/2+"px";el.style.top=rect.top+rect.height/2+"px";document.body.appendChild(el);setTimeout(()=>el.remove(),1250)
}
function wa(el,kf,o){return new Promise(res=>{let d=false;const f=()=>{if(!d){d=true;res()}};try{el.animate(kf,o).onfinish=f}catch(e){}setTimeout(f,(o.duration||0)+60)})}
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
function tornado(a,tg,D,paired=false){return new Promise(res=>{try{const r1=a.getBoundingClientRect(),r2=tg.getBoundingClientRect(),w=66,h=92,x0=r1.x+r1.width/2-w/2,y0=r1.y+r1.height/2-h/2,dx=r2.x+r2.width/2-w/2-x0,dy=r2.y+r2.height/2-h/2-y0,t=document.createElement("div");t.className="tnd";t.style.left=x0+"px";t.style.top=y0+"px";let q="";for(let k=0;k<9;k++){const ww=64-k*6.2;q+="<i style='width:"+ww+"px;margin-left:"+(-ww/2)+"px;top:"+(k*9.5)+"px;animation-delay:-"+(k*.07)+"s'></i>"}t.innerHTML=q+"<b></b><b></b><b></b>";document.body.appendChild(t);const dur=D(720);t.animate([{transform:"translate(0,0) scale(.3)",opacity:0},{transform:"translate("+dx*.12+"px,"+dy*.12+"px) scale(1)",opacity:1,offset:.2},{transform:"translate("+(dx*.45+14)+"px,"+dy*.45+"px) scale(1.05) rotate(6deg)",offset:.5},{transform:"translate("+(dx*.8-12)+"px,"+dy*.8+"px) scale(1.15) rotate(-6deg)",opacity:1,offset:.82},{transform:"translate("+dx+"px,"+dy+"px) scale(1.5)",opacity:0}],{duration:dur,easing:"ease-in-out",fill:"forwards"});if(!paired)setTimeout(()=>{if(tg.animate)tg.animate([{transform:"none"},{transform:"rotate(-7deg) translateX(-4px)"},{transform:"rotate(6deg) translateX(4px)"},{transform:"none"}],{duration:300})},dur*.8);setTimeout(()=>{t.remove()},dur+40);setTimeout(res,dur*.62)}catch(e){res()}})}
function fxGeo(a,tg){const r1=a.getBoundingClientRect(),r2=tg.getBoundingClientRect(),x0=r1.x+r1.width/2,y0=r1.y+r1.height/2;return{x0,y0,dx:r2.x+r2.width/2-x0,dy:r2.y+r2.height/2-y0}}
function flame(a,tg,D){return new Promise(res=>{try{const{x0,y0,dx,dy}=fxGeo(a,tg),ang=Math.atan2(dy,dx)*180/Math.PI+90,dur=D(560),f=document.createElement("div");f.className="pfl";f.style.left=x0+"px";f.style.top=y0+"px";f.innerHTML="<i></i><i></i>";document.body.appendChild(f);f.animate([{transform:"translate(-50%,-50%) rotate("+ang+"deg) scale(.2)",opacity:0},{transform:"translate(-50%,-50%) rotate("+ang+"deg) scale(1)",opacity:1,offset:.25},{transform:"translate(calc(-50% + "+dx*.4+"px),calc(-50% + "+dy*.4+"px)) rotate("+ang+"deg) scale(1.05)",offset:.5},{transform:"translate(calc(-50% + "+dx+"px),calc(-50% + "+dy+"px)) rotate("+ang+"deg) scale(1.3)",opacity:1,offset:.9},{transform:"translate(calc(-50% + "+dx+"px),calc(-50% + "+dy+"px)) rotate("+ang+"deg) scale(2.2)",opacity:0}],{duration:dur,easing:"cubic-bezier(.5,0,.8,.6)",fill:"forwards"});
for(let k=1;k<9;k++)setTimeout(()=>{const t=k/9,e=document.createElement("b");e.className="pem";const q=t<.25?0:(t-.25)/.65,ox=dx*(q<.5?q*.8:.4+(q-.5)*1.2),oy=dy*(q<.5?q*.8:.4+(q-.5)*1.2);e.style.left=(x0+ox+(Math.random()*14-7))+"px";e.style.top=(y0+oy+(Math.random()*14-7))+"px";document.body.appendChild(e);e.animate([{transform:"translate(-50%,-50%) scale(1)",opacity:1},{transform:"translate(-50%,calc(-50% - 14px)) scale(.2)",opacity:0}],{duration:D(420),fill:"forwards"});setTimeout(()=>e.remove(),D(460))},dur*k/9);
setTimeout(()=>{if(tg.animate)tg.animate([{filter:"none"},{filter:"brightness(1.6) sepia(1) saturate(4) hue-rotate(-20deg)"},{filter:"none"}],{duration:380})},dur*.85);setTimeout(()=>f.remove(),dur+40);setTimeout(res,dur*.62)}catch(e){res()}})}
function bubbles(a,tg,D){return new Promise(res=>{try{const{x0,y0,dx,dy}=fxGeo(a,tg),dur=D(720),n=13;for(let k=0;k<n;k++){const b=document.createElement("b"),sz=12+Math.random()*14,dl=k*D(40),wv=(Math.random()*2-1)*26,ex=(Math.random()*2-1)*18,ey=(Math.random()*2-1)*14;b.className="pbu";b.style.width=b.style.height=sz+"px";b.style.left=(x0+(Math.random()*20-10))+"px";b.style.top=y0+"px";b.style.opacity=0;document.body.appendChild(b);const d2=dur-dl;setTimeout(()=>{b.style.opacity="";b.animate([{transform:"translate(-50%,-50%) scale(.3)"},{transform:"translate(calc(-50% + "+(dx*.33+wv)+"px),calc(-50% + "+dy*.33+"px)) scale(1)",offset:.33},{transform:"translate(calc(-50% + "+(dx*.66-wv)+"px),calc(-50% + "+dy*.66+"px)) scale(1.05)",offset:.66},{transform:"translate(calc(-50% + "+(dx+ex)+"px),calc(-50% + "+(dy+ey)+"px)) scale(1.1)",opacity:1,offset:.88},{transform:"translate(calc(-50% + "+(dx+ex)+"px),calc(-50% + "+(dy+ey)+"px)) scale(1.9)",opacity:0}],{duration:d2,easing:"ease-in-out",fill:"forwards"});setTimeout(()=>b.remove(),d2+40)},dl)}
setTimeout(()=>{if(tg.animate)tg.animate([{transform:"none",filter:"none"},{transform:"translateY(-3px)",filter:"brightness(1.3) hue-rotate(160deg) saturate(1.6)"},{transform:"translateY(2px)"},{transform:"none",filter:"none"}],{duration:420})},dur*.8);setTimeout(res,dur*.62)}catch(e){res()}})}
function lring(el){try{if(!el||!el.getBoundingClientRect||!document.body.appendChild)return;const rc=el.getBoundingClientRect();if(!rc.width)return;const d=document.createElement("div");d.className="lring";d.style.cssText="left:"+rc.x+"px;top:"+rc.y+"px;width:"+rc.width+"px;height:"+rc.height+"px";document.body.appendChild(d);d.onanimationend=()=>d.remove();setTimeout(()=>d.remove(),2500)}catch(e){}}
function hurtV(){try{if(!document.body.appendChild)return;const o=document.getElementById("hurtv");if(o)o.remove();const d=document.createElement("div");d.id="hurtv";document.body.appendChild(d);d.onanimationend=()=>d.remove();setTimeout(()=>d.remove(),2500)}catch(e){}}
function impact(tg,kill,hero){cue("hit");try{const m=kill?1.8:1;if(tg&&tg.animate)tg.animate([{transform:"none"},{transform:"translate("+(-6*m)+"px,"+(hero?-3:3)*m+"px) scale("+(kill?.9:.97)+")",filter:"brightness(2.2)"},{transform:"translate("+(5*m)+"px,0)"},{transform:"translate("+(-2*m)+"px,0)"},{transform:"none"}],{duration:kill?320:260});const b=$("board");if(b&&b.animate&&(kill||hero))b.animate([{transform:"none"},{transform:"translate("+(-4*m)+"px,"+(2*m)+"px)"},{transform:"translate("+(4*m)+"px,"+(-2*m)+"px)"},{transform:"translate("+(-2*m)+"px,"+m+"px)"},{transform:"none"}],{duration:kill?340:240});HAP(kill?2:1)}catch(e){}}
function fxR(){if(!G)return;const R=G.ret;G.ret=null;if(R){const el=document.querySelector('[data-k="'+R.k+'"]');if(R.tf!=="none"&&el&&el.animate){el.style.zIndex=40;el.animate([{transform:R.tf},{transform:"none"}],{duration:Math.round(420*(SPD?.6:1)),easing:"cubic-bezier(.45,.05,.35,1)"}).onfinish=()=>{el.style.zIndex=""}}present219(G,el)}}
function poseFx(){if(!G)return;const me=G.p[0],nl=me.lands.length,ids=me.board.map(c=>c.id);if(G.mull||!G.lps){G.lps={nl,ids};return}const o=G.lps,nw=ids.filter(x=>!o.ids.includes(x));G.lps={nl,ids};if(nl>o.nl||nw.length){HAP(1);setTimeout(()=>{if(!G)return;nw.forEach(id=>lring(document.querySelector('#pb .c[data-k="b'+id+'"]')));if(nl>o.nl)lring(document.querySelector('#pl .lstack[data-ixs*=",'+(nl-1)+',"] .c'))},300)}}
function fxPost(){if(!G)return;poseFx();if(!G.lhp||G.mull)G.lhp=[G.p[0].hp,G.p[1].hp];[["eh",1],["ph",0]].forEach(([id,i])=>{const hp=G.p[i].hp,d=hp-G.lhp[i];if(d<0){const el=$(id);if(el.classList)el.classList.add("hit");if(i==0){hurtV();HAP(2)}}if(d&&document.body.appendChild){const el=$(id),rc=el.getBoundingClientRect?el.getBoundingClientRect():null;if(rc&&rc.width){const f=document.createElement("span");f.className="hfl"+(d>0?" g":"");f.textContent=(d>0?"+":"")+d;f.style.left=(rc.x+rc.width*.3)+"px";f.style.top=(i==1?rc.y+rc.height-4:rc.y-30)+"px";document.body.appendChild(f);setTimeout(()=>f.remove(),1150)}}G.lhp[i]=hp});
 (G.gh||[]).forEach(g=>{try{if(!g.el||!g.rc||!g.rc.width||!document.body.appendChild)return;const n=g.el;n.removeAttribute("data-k");n.classList.remove("rdy","sel","tg","fxin","hit");n.style.cssText="position:fixed;left:"+g.rc.x+"px;top:"+g.rc.y+"px;width:"+g.rc.width+"px;height:"+g.rc.height+"px;margin:0;z-index:56;pointer-events:none";document.body.appendChild(n);const t=g.i==0?document.querySelector("#piles .dp"):$("eh"),tr2=t&&t.getBoundingClientRect?t.getBoundingClientRect():{x:innerWidth-40,y:g.i?0:innerHeight,width:30,height:30};const dx=tr2.x+tr2.width/2-(g.rc.x+g.rc.width/2),dy=tr2.y+tr2.height/2-(g.rc.y+g.rc.height/2);if(n.animate){n.animate([{transform:"none",filter:"none"},{transform:"translateY(-10px) scale(1.05) rotate(-4deg)",filter:"grayscale(.6) brightness(1.3)",offset:.25},{transform:"translate("+dx+"px,"+dy+"px) scale(.22) rotate(25deg)",opacity:.2,filter:"grayscale(1)"}],{duration:700,easing:"ease-in",fill:"forwards"});setTimeout(()=>n.remove(),720)}else n.remove()}catch(e){}});G.gh=[]}

// Projectiles, particules et effets des sorts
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

// Guidage du tutoriel et effets de collection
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
function lzFx(){const z=document.getElementById("lz");if(!z)return;const W=z.clientWidth,f=z.querySelector(".lzf"),k=H.fam,t=lzTy(k),col=t&&DBM[k]||"#a46ad6";const M=lzM(H.sel),rr=W*.14,sv=z.querySelector('svg');if(sv)H.sel.forEach(e=>{const p=LZP[e],L=Math.hypot(M[0]-p[0],M[1]-p[1]),ns='http://www.w3.org/2000/svg';[[LZC[e],10,.45],["#fff",4,1]].forEach(([c,w,o])=>{const l=document.createElementNS(ns,'line');l.setAttribute('x1',p[0]);l.setAttribute('y1',p[1]);l.setAttribute('x2',M[0]);l.setAttribute('y2',M[1]);l.setAttribute('stroke',c);l.setAttribute('stroke-width',w);l.setAttribute('stroke-linecap','round');l.setAttribute('opacity',o);l.setAttribute('stroke-dasharray','16 '+(L+30));sv.appendChild(l);l.animate([{strokeDashoffset:16},{strokeDashoffset:-L}],{duration:650,easing:'ease-in',fill:'forwards'}).onfinish=()=>l.remove()})});const SS=H.sel.slice();setTimeout(()=>SS.forEach((e,k)=>{const d=document.createElement("div");d.className="lzp lzo";d.style.background=LZC[e];d.style.left=M[0]+"%";d.style.top=M[1]+"%";z.appendChild(d);d.animate(Array.from({length:13},(_,j)=>{const a=k*Math.PI+j*.75,r=rr*(1-j/12);return{transform:"translate("+Math.cos(a)*r+"px,"+Math.sin(a)*r+"px)",background:j>9?col:LZC[e]}}),{duration:800,easing:"ease-in",fill:"forwards"}).onfinish=()=>d.remove()}),560);setTimeout(()=>{const r=document.createElement("div");r.className="lzr";r.style.borderColor=col;r.style.left=M[0]+"%";r.style.top=M[1]+"%";z.appendChild(r);setTimeout(()=>r.remove(),700)},1340);if(f)f.animate([{opacity:0,transform:"translate(-50%,-50%) scale(.2)"},{opacity:0,transform:"translate(-50%,-50%) scale(.2)",offset:.6},{opacity:1,transform:"translate(-50%,-50%) scale(1.4)",offset:.8},{opacity:1,transform:"translate(-50%,-50%) scale(1)"}],{duration:1250,delay:560,fill:"backwards",easing:"ease-out"})}

// Animation du voyageur sur les cartes illustrées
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

// Décor animé de Port-Écume sur la carte illustrée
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

// Cinématique de démarrage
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
