const clamp=(v,l,h)=>Math.max(l,Math.min(v,h)),el=document.querySelector('canvas'),out=document.querySelector('output'),msg=document.querySelector('#msg'),button=document.querySelector('button')
let yaw=.85,motion=0,cost=0,last=0,st=0,samples=[],elapsed=0,stickId,orbitId,orbit,scale0,level=0
step=.25
function clearInput(){active=null;stick=orbit=stickId=orbitId=null;keys.clear()}
function fit(){let r=Math.min(devicePixelRatio||1,1660/el.clientWidth,1024/el.clientHeight)
 el.width=Math.round(el.clientWidth*r);el.height=Math.round(el.clientHeight*r);clearInput();last=0}
const unit=1.68/780,walkLength=490,runLength=735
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
 const speed=walkLength*rateBefore*(1-r)+1225*r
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
 const p=step%.5, length=490+245*runMix, heading=Math.sin(yaw), forward=Math.cos(yaw)
 let distance=0
 if(p>.25&&motion>.25&&drive>.4){
  const progress=Math.min(.5-p,dt*(490*rateBefore*(1-runMix)+1225*runMix)/length)
  step=(step+progress)%1
  distance=progress*length*unit*motion
 }else{
  const prev=motion*Math.max(0,.25-p)*length
  level=Math.max(0,level-dt*5.8)
  motion=gentle(level)
  const phase=Math.min(.25,p+dt*(490*(1-runMix)+1225*runMix)/length*.65)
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
 const remain=left-(target?1.05:0)
 sprint=remain>1.08
 const gain=steer(dt,Math.atan2(a-x,b-y),true)
 const length=advance(dt,remain>.102?1:0,sprint,d,gain)
 const moved=travel((a-x)*length/d,(b-y)*length/d,false)
 if(length>0&&moved<length-1e-6||!motion||remain<=.001){active=null;sprint=false;report()}
}
function controls(){
 el.onpointerdown=e=>{
  el.setPointerCapture(e.pointerId);msg.hidden=true
  if(active){active=null;report()}
  if(e.button===2||e.clientX>innerWidth*.5){
    orbit={x:e.clientX,y:e.clientY};orbitId=e.pointerId
  }else{stick={x:e.clientX,y:e.clientY,u:0,v:0};stickId=e.pointerId}
 }
 el.onpointermove=e=>{
  if(e.pointerId===orbitId){angle+=(e.clientX-orbit.x)*.012;pitch=clamp(pitch+(e.clientY-orbit.y)*.005,.03,1.046);orbit={x:e.clientX,y:e.clientY}}
  if(e.pointerId===stickId){let u=e.clientX-stick.x,v=e.clientY-stick.y,d=Math.max(44,Math.hypot(u,v));stick.u=u/d;stick.v=v/d}
 }
 el.onpointerup=el.onlostpointercapture=el.onpointercancel=e=>{
  if(e.pointerId===stickId)stick=stickId=null
  if(e.pointerId===orbitId)orbit=orbitId=null
 }
 button.onclick=()=>{zoom=zoom===1?3.0:1;pitch=zoom===1?.67:.14;button.textContent=zoom===1?'Vue rapprochée':'Vue du jeu';msg.hidden=true}
 el.oncontextmenu=e=>e.preventDefault()
 window.onkeydown=e=>{active=null;keys.add(e.key);report()};window.onkeyup=e=>keys.delete(e.key)
 window.onresize=fit;window.onblur=clearInput;document.onvisibilitychange=clearInput
}
const targets={livre:[10,21.5],academie:[10,21.5],marche:[10,.45],pecheur:[20,5.75],appel:[-10,-.5],mission:[-10,-.5],rapport:[-10,-.5],prospecteur:[-8,20.8],binome:[0,22.7],retour:[0,22.7],sortie:[0,22.7],libre:[0,22.7]}
let exit=false,options,target,near=false
function report(){options.change(near,!!active,exit)}
function plan(sx,sy,[tx,ty]){
 const q=[[Math.round(sx*2),Math.round(sy*2),null]],seen=new Set()
 for(let n=0;n<q.length;n++){
  let node=q[n], [a,b]=node
  if(Math.hypot(a/2-tx,b/2-ty)<.55){
   let path=[[tx,ty]]
   while(node){path.push([node[0]/2,node[1]/2]);node=node[2]}
   return path.reverse()
  }
  for(const [dx,dy] of [[1,0],[0,1],[0,-1],[-1,0],[1,1],[-1,1],[1,-1],[-1,-1]]){
   const u=a+dx,v=b+dy,id=u*256+v
   if(seen.has(id)||!free(u/2,v/2)||!free((a+u)/4,(b+v)/4))continue
   seen.add(id);q.push([u,v,q[n]])
  }
 }
 return null
}
function mark(){
 if(!target)return
 let [a,b]=project(...target),dx=a-W/2,dy=b-H*.622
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
 update(delta)
 if(target){
  const at=Math.hypot(target[0]-x,target[1]-y)<1.32
  const doorway=y>21.6&&Math.abs(x)<1.4&&options.gate
  if(at!==near||exit!==doorway){near=at;exit=doorway;if(near)active=null;report()}
 }
 draw();mark();options.save({x,y,yaw,angle,pitch,zoom})
 requestAnimationFrame(frame)
}
async function enterPort(o){
 options=o
 target=o.code==='libre'&&!o.gate?null:targets[o.code]
 if(o.state&&free(o.state.x,o.state.y)){
  x=o.state.x;y=o.state.y;yaw=o.state.yaw;angle=o.state.angle??angle;pitch=o.state.pitch??pitch;zoom=o.state.zoom??zoom
 }
 const img=new Image()
 img.src=o.female?'../art/fille-212.webp':'face.png'
 const [meta,buffer,runData]=await Promise.all([o.female?null:fetch('model.json').then(r=>r.json()),o.female?null:fetch('cycle.bin').then(r=>r.arrayBuffer()),o.female?null:fetch("run.bin?v=360").then(r=>r.arrayBuffer()),img.decode()])
 fit()
 if(o.female)makeActor=()=>((g,u,v,h)=>{const w=h*img.width/img.height;g.drawImage(img,u-w/2,v-h,w,h);return 0})
 init(el,{...meta,buffer,img,runData},(w,h)=>Object.assign(document.createElement('canvas'),{width:w,height:h}))
 controls();msg.hidden=true;button.hidden=false
 const reset=()=>{angle=.07;pitch=.67;zoom=1;button.textContent='Vue rapprochée'}
 o.ready({reset,route(){if(!target)return reset();active=active?null:plan(x,y,target);report()}})
 requestAnimationFrame(frame)
}
