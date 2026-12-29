const clamp=(v,l,h)=>Math.max(l,Math.min(v,h)),el=document.querySelector('canvas'),out=document.querySelector('output'),msg=document.querySelector('#msg'),button=document.querySelector('button')
let yaw=.85,motion=0,cost=0,last=0,st=0,samples=[],elapsed=0,stickId,orbitId,orbit,scale0,level=0
step=.25
function clearInput(){stick=orbit=stickId=orbitId=null;keys.clear()}
function fit(){let r=Math.min(devicePixelRatio||1,1660/el.clientWidth,1024/el.clientHeight)
 el.width=Math.round(el.clientWidth*r);el.height=Math.round(el.clientHeight*r);clearInput();last=0}
function stepGame(dt,u,v){
 let strength=Math.hypot(u,v),power=clamp((strength-.08)/.72,0,1)
 time+=dt
 if(power>0){
  const turn=Math.atan2(u,v)-yaw
  yaw+=Math.atan2(Math.sin(turn),Math.cos(turn))*(1-Math.exp(-dt*21))
 }
 const before=motion
 level=clamp(level+(power?1:-1)*dt*5,0,1)
 motion=level*level*(3-2*level)
 const amount=(motion+before)/2
 if(!amount){step=.25;return}
 const rate=power?.46+.54*power:1
 let distance=dt*rate*amount*490*1.68/780
 let dx=Math.sin(yaw)*distance,dy=Math.cos(yaw)*distance
 if(!free(x+dx,y+dy)){if(free(x+dx,y))dy=0;else if(free(x,y+dy))dx=0;distance=Math.hypot(dx,dy)}
 if(free(x+dx,y+dy)){x+=dx;y+=dy;step=(step+distance*780/(1.68*490))%1}
 else {level=Math.max(0,level-(power?10:0)*dt);motion=level*level*(3-2*level);if(!level)step=.25}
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
let exit=false,active=null,options,target,near=false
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
function approach(dt){
 const [a,b]=active[0],d=Math.hypot(a-x,b-y),length=Math.min(dt*490*1.68/780,d)
 if(d>0){
  let dx=(a-x)*length/d,dy=(b-y)*length/d
  if(!free(x+dx,y+dy)){active=null;report();return}
  x+=dx;y+=dy;time+=dt;level=Math.min(1,level+dt*5);motion=level*level*(3-2*level)
  step=(step+length*780/(1.68*490))%1
  let turn=Math.atan2(dx,dy)-yaw;yaw+=Math.atan2(Math.sin(turn),Math.cos(turn))*(1-Math.exp(-dt*17))
 }
 if(d<=length+.001)active.shift()
 if(!active.length)active=null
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
 if(options.blocked()){clearInput();active=null;level=motion=0;report();requestAnimationFrame(frame);return}
 if(active)approach(delta);else update(delta)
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
 const [meta,buffer]=await Promise.all([o.female?null:fetch('model.json').then(r=>r.json()),o.female?null:fetch('cycle.bin').then(r=>r.arrayBuffer()),img.decode()])
 fit()
 if(o.female)makeActor=()=>((g,u,v,h)=>{const w=h*img.width/img.height;g.drawImage(img,u-w/2,v-h,w,h);return 0})
 init(el,{...meta,buffer,img},(w,h)=>Object.assign(document.createElement('canvas'),{width:w,height:h}))
 controls();msg.hidden=true;button.hidden=false
 const reset=()=>{angle=.07;pitch=.67;zoom=1;button.textContent='Vue rapprochée'}
 o.ready({reset,route(){if(!target)return reset();active=active?null:plan(x,y,target);report()}})
 requestAnimationFrame(frame)
}
