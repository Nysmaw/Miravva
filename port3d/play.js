const clamp=(v,l,h)=>Math.max(l,Math.min(v,h)),el=document.querySelector('canvas'),out=document.querySelector('output'),msg=document.querySelector('#msg'),button=document.querySelector('button')
let yaw=.85,motion=0,cost=0,last=0,st=0,samples=[],elapsed=0,stickId,orbitId,orbit,scale0,level=0
step=.25
function clearInput(){active=null;stick=orbit=stickId=orbitId=null;keys.clear();fingers.clear();pinch=null}
function fit(){let r=Math.min(devicePixelRatio||1,1660/el.clientWidth,1024/el.clientHeight)
 el.width=Math.round(el.clientWidth*r);el.height=Math.round(el.clientHeight*r);clearInput();last=0}
const unit=1.68/780,walkLength=490,runLength=990,runSpeed=5.3/unit
let sprint=false,transition=0,runMix=0,rateBefore=1,active=null,autoBrake=false
const gentle=t=>t*t*(3-2*t)
let angular=0,bankAngle=0,lead=0,drive=1,pivot=0
function resetSteering(){
 angular=bankAngle=lead=pivot=0;drive=1
}
function steer(dt,desired,automatic=false){
 let diff=desired===null?0:Math.atan2(Math.sin(desired-yaw),Math.cos(desired-yaw))
 const amount=Math.abs(diff),sign=Math.sign(diff)
 if(!pivot&&amount>2.18)pivot=sign
 if(pivot&&amount<.42)pivot=0
 if(pivot&&amount>3.02)diff=pivot*amount
 const limit=pivot?18:13.8
 const wanted=clamp(diff*21,-limit,limit)
 angular+=(wanted-angular)*(1-Math.exp(-dt*38))
 let turn=angular*dt
 if(Math.sign(turn)!==Math.sign(diff))turn=0
 if(Math.abs(turn)>=amount){turn=diff;angular=0}
 yaw+=turn
 const corner=clamp(amount/1.65,0,1)
 const gain=pivot?0:1-.44*corner*corner
 drive+=(gain-drive)*(1-Math.exp(-dt*(gain<drive?36:17)))
 if(1-drive<.0005)drive=1
 const tilt=pivot?0:clamp(angular/12,-1,1)*(.046+.092*runMix)*motion*drive
 bankAngle+=(tilt-bankAngle)*(1-Math.exp(-dt*23))
 lead+=(clamp(diff*.26,-.21,.21)-lead)*(1-Math.exp(-dt*25))
 if(Math.abs(bankAngle)<.0001)bankAngle=0
 if(Math.abs(lead)<.0001)lead=0
 return automatic?Math.max(.15,drive)*Math.max(.1,Math.cos(diff-turn)):drive
}
function advance(dt,power,run,cap=Infinity,gain=1){
 const old=motion,mix=runMix
 transition=clamp(transition+(run?1:-1)*dt*5,0,1)
 runMix=gentle(transition)
 level=clamp(level+(power?1:-1)*dt*5,0,1)
 motion=gentle(level)
 if(!old&&!motion){step=.25;return 0}
 if(power)rateBefore=.46+.54*power
 const r=(runMix+mix)*.5
 const length=walkLength+(runLength-walkLength)*r
 const speed=walkLength*rateBefore*(1-r)+runSpeed*r
 const amount=(motion+old)*.5
 const delta=speed*dt*amount*gain/length
 // Same supporting foot and fore-aft anchor at both speeds.
 const mid=(step+delta*.5)%.5
 const bias=(runMix-mix)*(runLength-walkLength)*(mid-.25)*amount
 let distance=Math.min(cap,Math.max(0,unit*(delta*length+bias*gain)))
 step=(step+(distance/unit-bias*gain)/length+1)%1
 if(!motion){step=.25;rateBefore=1}
 return distance
}
function travel(dx,dy,slide){
 const n=Math.max(1,Math.ceil(Math.hypot(dx,dy)/.018))
 const a=x,b=y
 dx/=n;dy/=n
 for(let i=0;i<n;i++){
  if(free(x+dx,y+dy)){x+=dx;y+=dy}
  else if(slide&&free(x+dx,y))x+=dx
  else if(slide&&free(x,y+dy))y+=dy
  else break
 }
 return Math.hypot(x-a,y-b)
}
function settle(dt){
 // Finish the push, then settle over the supporting shoe, with both soles flat.
 const p=step%.5, length=walkLength+(runLength-walkLength)*runMix, heading=Math.sin(yaw), forward=Math.cos(yaw)
 let distance=0
 if(p>.25&&motion>.25&&drive>.4){
  const progress=Math.min(.5-p,dt*(490*rateBefore*(1-runMix)+runSpeed*runMix)/length)
  step=(step+progress)%1
  distance=progress*length*unit*motion
 }else{
  const prev=motion*Math.max(0,.25-p)*length
  level=Math.max(0,level-dt*5.8)
  motion=gentle(level)
  const phase=Math.min(.25,p+dt*(490*(1-runMix)+runSpeed*runMix)/length*.65)
  step=phase+(step>=.5?.5:0)
  distance=Math.max(0,prev-motion*(.25-phase)*length)*unit
 }
 const moved=travel(heading*distance,forward*distance,false)
 if(!motion||moved+.00001<distance){
  if(!motion){step=.25;transition=runMix=0;rateBefore=1}
  else {level=Math.max(0,level-dt*5.8);motion=gentle(level)}
 }
}
function stepGame(dt,u,v){
 const n=Math.max(1,Math.ceil(dt*120-1e-8))
 for(let i=0;i<n;i++)moveStep(dt/n,u,v)
}
function moveStep(dt,u,v){
 if(active)return approach(dt)
 const strength=Math.hypot(u,v),power=clamp((strength-.08)/.72,0,1)
 if(strength>.85)sprint=true
 else if(strength<.70)sprint=false
 time+=dt
 const gain=steer(dt,power?Math.atan2(u,v):null)
 if(!power&&motion>0&&!autoBrake)return settle(dt)
 if(power>0){
  autoBrake=false

 }
 const prev=step,before=level
 const distance=advance(dt,power,sprint,Infinity,gain)
 if(!distance)return
 const actual=travel(Math.sin(yaw)*distance,Math.cos(yaw)*distance,true)
 if(actual<distance-1e-8){
   if(motion)step=(prev+((step-prev+1)%1)*actual/distance)%1
   if(actual<1e-7){level=Math.max(0,before-dt*5);motion=gentle(level);if(!level)step=.25}
 }
}
function approach(dt){
 autoBrake=true
 time+=dt
 while(active.length&&Math.hypot(active[0][0]-x,active[0][1]-y)<1e-6)active.shift()
 if(!active.length){active=null;sprint=false;return}
 const [a,b]=active[0],d=Math.hypot(a-x,b-y)
 let left=d
 for(let i=1;i<active.length&&left<2.1;i++)left+=Math.hypot(active[i][0]-active[i-1][0],active[i][1]-active[i-1][1])
 const remain=left
 sprint=remain>1.25
 const gain=steer(dt,Math.atan2(a-x,b-y),true)
 const length=advance(dt,remain>.102?1:0,sprint,d,gain)
 const moved=travel((a-x)*length/d,(b-y)*length/d,false)
 if(length>0&&moved<length-1e-6||!motion||remain<=.001){active=null;sprint=false;report()}
}
// Caméra : vue large par défaut, zoom et inclinaison rejoints en douceur.
const lowest=.36,highest=1.046,nearest=2.1,farthest=.5,tilt0=.48
const wide=()=>el.clientHeight>el.clientWidth?.58:.74
let glide=null,pinch=null,pressed=0
const fingers=new Map()
function label(z){button.textContent=z>1.3?'Vue du jeu':'Vue rapprochée'}
function aim(z,p,a=angle){glide={zoom:z,pitch:p,angle:a};label(z)}
function moveCamera(dt){
 if(!glide)return
 const f=1-Math.exp(-dt*9),turn=Math.atan2(Math.sin(glide.angle-angle),Math.cos(glide.angle-angle))
 zoom*=Math.pow(glide.zoom/zoom,f);pitch+=(glide.pitch-pitch)*f;angle+=turn*f
 if(Math.abs(glide.zoom/zoom-1)+Math.abs(glide.pitch-pitch)+Math.abs(turn)<.002){zoom=glide.zoom;pitch=glide.pitch;angle=glide.angle;glide=null}
}
function spread(){const [a,b]=[...fingers.values()];return Math.max(20,Math.hypot(a.x-b.x,a.y-b.y))}
// Deux doigts à droite, ou posés presque ensemble avant toute marche : zoom.
function startPinch(){
 if(fingers.size!==2)return false
 const right=[...fingers.values()].every(f=>f.x>innerWidth*.5)
 const still=!stick||Math.hypot(stick.u,stick.v)<.3
 if(!right&&!(still&&performance.now()-pressed<90))return false
 stick=stickId=orbit=orbitId=null;glide=null
 pinch={spread:spread(),zoom}
 return true
}
function controls(){
 el.onpointerdown=e=>{
  el.setPointerCapture(e.pointerId);msg.hidden=true
  fingers.set(e.pointerId,{x:e.clientX,y:e.clientY})
  if(pinch||startPinch())return
  pressed=performance.now()
  if(active){active=null;report()}
  if(e.button===2||e.clientX>innerWidth*.5){
    orbit={x:e.clientX,y:e.clientY};orbitId=e.pointerId
  }else{stick={x:e.clientX,y:e.clientY,u:0,v:0};stickId=e.pointerId}
 }
 el.onpointermove=e=>{
  if(fingers.has(e.pointerId))fingers.set(e.pointerId,{x:e.clientX,y:e.clientY})
  if(pinch){if(fingers.size>1){zoom=clamp(pinch.zoom*spread()/pinch.spread,farthest,nearest);label(zoom)};return}
  if(e.pointerId===orbitId){glide=null;angle+=(e.clientX-orbit.x)*.006;pitch=clamp(pitch+(e.clientY-orbit.y)*.003,lowest,highest);orbit={x:e.clientX,y:e.clientY}}
  if(e.pointerId===stickId){let u=e.clientX-stick.x,v=e.clientY-stick.y,d=Math.max(44,Math.hypot(u,v));stick.u=u/d;stick.v=v/d}
 }
 el.onpointerup=el.onlostpointercapture=el.onpointercancel=e=>{
  fingers.delete(e.pointerId);if(fingers.size<2)pinch=null
  if(e.pointerId===stickId)stick=stickId=null
  if(e.pointerId===orbitId)orbit=orbitId=null
 }
 button.onclick=()=>{const z=glide?glide.zoom:zoom;z>1.3?aim(wide(),tilt0):aim(1.8,.44);msg.hidden=true}
 el.oncontextmenu=e=>e.preventDefault()
 window.onkeydown=e=>{active=null;keys.add(e.key);report()};window.onkeyup=e=>keys.delete(e.key)
 window.onresize=()=>{const kept=zoom<=1.3;fit();if(kept)aim(wide(),pitch)};window.onblur=clearInput;document.onvisibilitychange=clearInput
}
const targets={livre:[69.6,-29],academie:[69.6,-29],marche:[100,56.5],pecheur:[-13,-20],appel:[-29.4,1.5],mission:[-29.4,1.5],rapport:[-29.4,1.5],prospecteur:[32,58.5],binome:[-3.7,149.5],retour:[-3.7,149.5],sortie:[-3.7,149.5],libre:[-3.7,149.5]}
let exit=false,options,target,near=false,closed=false
function report(){options.change(near,!!active,exit)}
// Cases de 1 m, coordonnées signées décalées, bord extérieur non praticable.
const cols=281,rows=251,idOf=(a,b)=>(b+80)*cols+a+140
const backtrack=new Int32Array(cols*rows),queue=new Int32Array(cols*rows)
const links=new Uint8Array(cols*rows),dirs=[1,cols,cols+1,cols-1,-1,-cols,-cols-1,1-cols]
// Parcours de toutes les cellules touchées, y compris les coins en diagonale.
function clearLine(a,b,c,d){
 const dx=(c-a)*10,dy=(d-b)*10,s=Math.sign(dx),t=Math.sign(dy)
 let u=Math.round(a*10),v=Math.round(b*10),p=cell(u,v)
 const ex=Math.round(c*10),ey=Math.round(d*10)
 let ax=dx?(u+.5*s-a*10)/dx:Infinity,ay=dy?(v+.5*t-b*10)/dy:Infinity
 const sx=1/Math.abs(dx),sy=1/Math.abs(dy)
 while(u!==ex||v!==ey){
  if(v===ey||u!==ex&&ax<ay){
   if(Math.abs(ax-ay)<1e-8&&!mask[p+t*stride])return false
   u+=s;p+=s;ax+=sx
  }else{
   if(Math.abs(ax-ay)<1e-8&&!mask[p+s])return false
   v+=t;p+=t*stride;ay+=sy
  }
  if(!mask[p])return false
 }
 return true
}
function connect(){
 const offsets=[10,10*stride,10*stride+10,10*stride-10]
 for(let b=-72;b<=154;b++)for(let a=-130;a<=125;a++){
  const m=cell(10*a,10*b)
  if(!mask[m])continue
  const p=idOf(a,b)
  for(let i=0;i<4;i++){
   if(!mask[m+offsets[i]])continue
   const q=p+dirs[i],step=offsets[i]/10
   let j=m
   for(;j!==m+offsets[i];j+=step){
    if(!mask[j]||i>=2&&(!mask[j+stride]||!mask[j+step-stride]))break
   }
   if(j!==m+offsets[i])continue
   links[p]|=1<<i
   links[q]|=16<<i
  }
 }
}
// Un seul objectif actif par scène. Construire son arbre à l'entrée :
// toucher la mission ne parcourt plus toutes les cases de la ville.
let goalX,goalY
function prepareGoal(tx,ty){
 if(tx===goalX&&ty===goalY)return
 goalX=tx;goalY=ty
 backtrack.fill(0)
 let end=0
 for(let b=Math.ceil(ty-1);b<=ty+1;b++)for(let a=Math.ceil(tx-1);a<=tx+1;a++){
  const p=idOf(a,b)
  if(links[p]&&clearLine(tx,ty,a,b)){backtrack[p]=-1;queue[end++]=p}
 }
 for(let i=0;i<end;i++){
  const p=queue[i],bits=links[p]
  for(let j=0;j<8;j++){
   const q=p+dirs[j]
   if((bits&(1<<j))&&!backtrack[q]){backtrack[q]=p;queue[end++]=q}
  }
 }
}
function plan(sx,sy,[tx,ty]){
 if(!free(tx,ty)||!free(sx,sy))return null
 if(clearLine(sx,sy,tx,ty))return [[tx,ty]]
 prepareGoal(tx,ty)
 let next=0,best=Infinity
 for(let b=Math.floor(sy)-1;b<=sy+2;b++)for(let a=Math.floor(sx)-1;a<=sx+2;a++){
  const p=idOf(a,b),d=(a-sx)**2+(b-sy)**2
  if(backtrack[p]&&d<best&&clearLine(sx,sy,a,b)){next=p;best=d}
 }
 if(!next)return null
 const raw=[]
 for(let j=next;j>0;j=backtrack[j])raw.push([j%cols-140,Math.floor(j/cols)-80])
 raw.push([tx,ty])
 let result=[],from=[sx,sy]
 for(let j=0;j<raw.length;j++){
  // Recherche exponentielle, puis dichotomie pour éviter un coût quadratique.
  let stop=1
  while(j+stop<raw.length&&clearLine(...from,...raw[j+stop]))stop*=2
  let hi=Math.min(j+stop,raw.length)
  j+=stop>>1
  while(hi>j+1){
   const mid=(hi+j)>>1
   if(clearLine(...from,...raw[mid]))j=mid
   else hi=mid
  }
  from=raw[j];result.push(from)
 }
 return result
}
// Allonger la foulée sans étirer la chaussure. Translation rigide des bottes,
// pondération progressive sur le pantalon jusqu'à la hanche.
function stridePoses(meta,data){
 const start=meta.types.indexOf(32),poseSize=3+6*(meta.count-start),poses=new Int16Array(data)
 for(let j=start;j<meta.count;j++){
  const name=meta.pal[meta.types[j]][0]
  if(!/^(Botte|Semelle|Pantalon)/.test(name))continue
  for(let i=0;i<30;i++){
   const offset=i*poseSize+3+(j-start)*6
   const phase=(i+(name.endsWith('_G')?15:0))%30
   const t=(phase-12)/18
   const shift=6-phase+(phase<=12?0:30*gentle(t))
   const weight=name.startsWith('Pantalon')?gentle(clamp((poses[offset+1]/32-560)/175,0,1)):1
   poses[offset+2]+=Math.round(32*weight*shift*(runLength-735)/30)
  }
 }
}
function mark(){
 if(!target)return
 let [a,b]=project(...target,heightAt(...target)),dx=a-W/2,dy=b-H*.622
 let r=Math.min(1,W*.42/Math.max(1,Math.abs(dx)),H*(dy<0?.39:.12)/Math.max(1,Math.abs(dy)))
 G.save();G.translate(W/2+r*dx,H*.622+r*dy);G.scale(H/450,H/450)
 G.lineWidth=2;G.strokeStyle='#5e360d';G.fillStyle='#ffdd75'
 if(r===1){
  G.beginPath();G.ellipse(0,0,18,8,0,0,7);G.stroke();G.strokeStyle='#ffe28b';G.lineWidth=1.4;G.stroke()
  G.translate(0,-76);G.rotate(Math.PI)
 }else G.rotate(Math.atan2(dy,dx)+Math.PI/2)
 G.beginPath();G.moveTo(0,-13);G.lineTo(10,9);G.lineTo(0,5);G.lineTo(-10,9);G.closePath();G.stroke();G.fill();G.restore()
}
function frame(t){
 let delta=last?Math.min(.05,(t-last)/1000):1/60;last=t
 if(options.blocked()){clearInput();active=null;level=motion=transition=runMix=0;sprint=false;resetSteering();report();requestAnimationFrame(frame);return}
 update(delta);moveCamera(delta)
 const locked=Math.hypot(x+126,y-27)<5||Math.hypot(x-119,y-24.1)<5
 if(locked&&!closed){
  msg.textContent="Cette route n'est pas encore ouverte."
  msg.hidden=false;setTimeout(()=>{msg.hidden=true},2200)
 }
 closed=locked
 if(target){
  const at=Math.hypot(target[0]-x,target[1]-y)<(active ? .14 : 1.55)
  const doorway=y>=148.4&&Math.abs(x+3.7)<2.95&&options.gate
  if(at!==near||exit!==doorway){near=at;exit=doorway;if(near&&active){active=null;sprint=false};report()}
 }
 draw();mark();options.save({x,y,yaw,angle,pitch,zoom})
 requestAnimationFrame(frame)
}
async function enterPort(o){
 options=o
 x=6;y=8;yaw=.85;zoom=wide();pitch=tilt0
 target=o.code==='libre'&&!o.gate?null:targets[o.code]
 if(o.state&&free(o.state.x,o.state.y)){
  x=o.state.x;y=o.state.y;yaw=o.state.yaw??yaw;angle=o.state.angle??angle
  if(o.state.zoom){pitch=clamp(o.state.pitch,lowest,highest);zoom=clamp(o.state.zoom,farthest,nearest)}
 }
 const img=new Image()
 img.src=o.female?'../art/fille-212.webp':'face.png'
 const [meta,buffer,runData]=await Promise.all([o.female?null:fetch('model.json').then(r=>r.json()),o.female?null:fetch('cycle.bin').then(r=>r.arrayBuffer()),o.female?null:fetch("run.bin?v=360").then(r=>r.arrayBuffer()),img.decode()])
 if(meta)stridePoses(meta,runData)
 connect()
 if(target)prepareGoal(...target)
 fit()
 if(o.female)makeActor=()=>((g,u,v,h)=>{const w=h*img.width/img.height;g.drawImage(img,u-w/2,v-h,w,h);return 0})
 init(el,{...meta,buffer,img,runData},(w,h)=>Object.assign(document.createElement('canvas'),{width:w,height:h}))
 controls();msg.hidden=true;button.hidden=false;label(zoom)
 const reset=()=>aim(wide(),tilt0,.07)
 o.ready({reset,route(){if(!target)return reset();active=active?null:plan(x,y,target);report()}})
 requestAnimationFrame(frame)
}
