const $=id=>document.getElementById(id)
function launch({rock,treeRaw,shadow,background,sprig,tuftImg,model,cycle,rockTexture,bark}){
const cv=document.querySelector('canvas'),gl=cv.getContext('webgl2',{alpha:false,antialias:false})
if(!gl)throw Error('WebGL 2 indisponible. Ouvre le fichier dans un navigateur compatible.')
const pr=gl.createProgram()
for(const [type,src] of [[gl.VERTEX_SHADER,vertex],[gl.FRAGMENT_SHADER,fragment]]){
 const sh=gl.createShader(type);gl.shaderSource(sh,src);gl.compileShader(sh)
 if(!gl.getShaderParameter(sh,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(sh))
 gl.attachShader(pr,sh)
}
gl.linkProgram(pr)
if(!gl.getProgramParameter(pr,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(pr))
gl.useProgram(pr);gl.enable(gl.DEPTH_TEST)
const mesh=scene(rock),count=scene.tree,start=mesh.length/7-count
gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,mesh,gl.STATIC_DRAW)
for(const [name,n,k] of [['pos',3,0],['col',3,12],['mat',1,24]]){
 const i=gl.getAttribLocation(pr,name);gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,n,gl.FLOAT,false,28,k)
}
let loc=n=>gl.getUniformLocation(pr,n)
for(const [i,name,n,buf] of [[0,'grain',256,textureData()],[1,'shadow',1024,shadow]]){
 gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,gl.createTexture());gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR)
 gl.texImage2D(gl.TEXTURE_2D,0,gl.R8,n,n,0,gl.RED,gl.UNSIGNED_BYTE,buf);gl.uniform1i(loc(name),i)
}
gl.clearColor(.68,.84,.86,1)
gl.activeTexture(gl.TEXTURE2);gl.bindTexture(gl.TEXTURE_2D,gl.createTexture())
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR)
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.MIRRORED_REPEAT)
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE)
gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,gl.RGB,gl.UNSIGNED_BYTE,background)
gl.uniform1i(loc('panorama'),2)
const vao=gl.createVertexArray()
gl.bindVertexArray(vao)
function upload(target,data,step,attrs){
 gl.bindBuffer(target,gl.createBuffer());gl.bufferData(target,data,gl.STATIC_DRAW)
 for(const [name,n,k,divisor] of attrs){
  const i=gl.getAttribLocation(pr,name)
  gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,n,gl.FLOAT,false,step,k)
  if(divisor)gl.vertexAttribDivisor(i,divisor)
 }
}
upload(gl.ARRAY_BUFFER,rock.vertices,32,[['pos',3,0],['col',3,12],['texcoord',2,24]])
upload(gl.ELEMENT_ARRAY_BUFFER,rock.indices,0,[])
const visible=new Float32Array(scene.rocks.length)
upload(gl.ARRAY_BUFFER,scene.rocks,24,[['placement',4,0,1],['spin',2,16,1]])
const instanceBuffer=gl.getParameter(gl.ARRAY_BUFFER_BINDING)
gl.bindVertexArray(null)
gl.activeTexture(gl.TEXTURE3)
gl.bindTexture(gl.TEXTURE_2D,gl.createTexture())
gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,gl.RGB,gl.UNSIGNED_BYTE,rockTexture)
gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR)
gl.generateMipmap(gl.TEXTURE_2D)
gl.uniform1i(loc('rockMap'),3)
const instanced=loc('instanced')
const trunkVAO=gl.createVertexArray();gl.bindVertexArray(trunkVAO)
const body=trunkGeometry(treeRaw)
upload(gl.ARRAY_BUFFER,body.vs,32,[['pos',3,0],['col',3,12],['texcoord',2,24]])
upload(gl.ELEMENT_ARRAY_BUFFER,body.idx,0,[])
gl.bindVertexArray(null)
for(const [i,name,img] of [[4,'barkMap',bark],[5,'sprigMap',sprig],[6,'tuftMap',tuftImg]]){
 gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,gl.createTexture())
 gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,img)
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR)
 gl.generateMipmap(gl.TEXTURE_2D);gl.uniform1i(loc(name),i)
}
function drawOak(){
 gl.bindVertexArray(trunkVAO);gl.uniform1f(instanced,2);gl.drawElements(gl.TRIANGLES,body.idx.length,gl.UNSIGNED_SHORT,0)
 gl.bindVertexArray(null);gl.uniform1f(instanced,0);gl.drawArrays(gl.TRIANGLES,start,count)
}
function drawRocks(w,h,eye,y0,z0){
 const P=scene.rocks,s=Math.sin(r),c=Math.cos(r),cp=Math.sqrt(1-tilt*tilt)
 let n=0
 for(let j=0;j<P.length;j+=6){
   const x=P[j]-eye,z=P[j+2]-z0,rad=1.38*P[j+3]
   if(Math.abs(x*c+z*s)>w*.5+rad||Math.abs((P[j+1]-y0)*cp-tilt*(z*c-x*s)-.07*h)>.5*h+rad)continue
   if(P[j]<-11.8&&P[j+2]< -4&&P[j+2]> -9&&12.23*s-6.5*c>3)continue
   for(let i=0;i<6;i++)visible[n++]=P[j+i]
 }
 gl.bindBuffer(gl.ARRAY_BUFFER,instanceBuffer)
 if(!n)return
 gl.bufferSubData(gl.ARRAY_BUFFER,0,visible,0,n)

 gl.bindVertexArray(vao);gl.uniform1f(instanced,1)
 gl.drawElementsInstanced(gl.TRIANGLES,rock.count,gl.UNSIGNED_SHORT,0,n/6)
 gl.uniform1f(instanced,0);gl.bindVertexArray(null)
}
const oak=loc('oak')
const actor=walker(makeGround(rock,body))
const stride=model.count*6,indices=new Uint16Array(cycle,0,model.faces)
const poses=new Int16Array(cycle,model.faces*2)
const points=new Float32Array(model.count*7)
const avatarVAO=gl.createVertexArray()
gl.bindVertexArray(avatarVAO)
const palette=model.pal.map(([,color])=>[1,3,5].map(i=>parseInt(color.slice(i,i+2),16)/255))
for(let i=0;i<model.count;i++){
 points.set(palette[model.types[i]],i*7+3);points[i*7+6]=10
}
upload(gl.ARRAY_BUFFER,points,28,[['pos',3,0],['col',3,12],['mat',1,24]])
const actorBuffer=gl.getParameter(gl.ARRAY_BUFFER_BINDING)
upload(gl.ELEMENT_ARRAY_BUFFER,indices,0,[])
gl.bindVertexArray(null)
let previous=''
function drawHero(y){
 const step=actor.walking?1+Math.floor(actor.phase*60):0
 const key=[step,actor.x,actor.z,actor.yaw].join('/')
 gl.bindVertexArray(avatarVAO)
 if(key!==previous){
  const c=Math.cos(actor.yaw),s=Math.sin(actor.yaw)
  for(let i=0,j=step*stride;i<points.length;i+=7,j+=6){
   const x=poses[j]/32,z=poses[j+2]/32+12
   points[i]=actor.x+.00212*(c*x+s*z)
   points[i+1]=y+.01+.00212*(912-poses[j+1]/32)
   points[i+2]=actor.z+.00212*(c*z-s*x)
  }
  gl.bindBuffer(gl.ARRAY_BUFFER,actorBuffer)
  gl.bufferSubData(gl.ARRAY_BUFFER,0,points)
  previous=key
 }
 gl.drawElements(gl.TRIANGLES,model.faces,gl.UNSIGNED_SHORT,0)
 gl.bindVertexArray(null)
}
let stickX=0,stickZ=0,owner=null,drag=null,frames=0,since=0
const pad=$('stick'),knob=$('knob')
function steer(e){
 if(e.pointerId!==owner)return
 const b=pad.getBoundingClientRect(),x=e.clientX-b.left-b.width/2,z=e.clientY-b.top-b.height/2
 const radius=Math.max(36,Math.hypot(x,z))
 stickX=x/radius;stickZ=z/radius
 knob.style.transform='translate('+36*stickX+'px,'+36*stickZ+'px)'
}
function stop(){owner=null;stickX=stickZ=0;knob.style.transform=''}
pad.onpointerdown=e=>{
 if(owner!==null)return
 owner=e.pointerId;pad.setPointerCapture(owner);steer(e)
}
pad.onpointermove=steer
pad.onpointerup=pad.onpointercancel=pad.onlostpointercapture=e=>{if(owner===e.pointerId)stop()}
window.addEventListener('blur',()=>{stop();drag=null})
document.addEventListener('visibilitychange',()=>{stop();drag=null;last=since=frames=0})
let limit=1440,slow=0,last=0,pending=false,r=-.15,tilt=.57
function render(t){
 pending=false
 const elapsed=last?t-last:0
 last=t
 actor.move(stickX,stickZ,r,elapsed/1000)
 if(!since)since=t
 if(++frames&&t-since>=750){
  $('fps').textContent=Math.round(1000*(frames-1)/(t-since))+' FPS'
  since=t;frames=1
 }
 if(elapsed>39&&elapsed<180&&++slow>6&&limit>900){limit=Math.max(900,limit-180);slow=0;resize()}
 const aspect=cv.width/cv.height,h=Math.min(16,Math.max(10.3,21/aspect))
 const y=scene.height(actor.x,actor.z)
 const x0=actor.x-(aspect<1?0:1.62),z0=actor.z
 gl.uniform3f(loc('avatar'),actor.x,y,actor.z)
 gl.uniform4f(loc('axes'),Math.cos(r),Math.sin(r),tilt,Math.sqrt(1-tilt*tilt))
 gl.uniform3f(loc('eye'),x0,y,z0)
 gl.uniform2f(loc('scale'),2/h/aspect,2/h)
 gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT)
 gl.uniform1f(oak,0);gl.drawArrays(gl.TRIANGLES,0,start)
 drawRocks(h*aspect,h,x0,y,z0)
 drawHero(y)
 request()
  gl.colorMask(false,false,false,false);gl.uniform1f(oak,2);drawOak()
  gl.colorMask(true,true,true,true);gl.depthFunc(gl.EQUAL);gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA)
  gl.uniform1f(oak,1);drawOak()
  gl.disable(gl.BLEND);gl.depthFunc(gl.LESS)
}
function request(){if(!pending){pending=true;requestAnimationFrame(render)}}
function resize(){
 let d=Math.min(devicePixelRatio||1,limit/Math.max(cv.clientWidth,cv.clientHeight))
 cv.width=Math.round(cv.clientWidth*d);cv.height=Math.round(cv.clientHeight*d)
 gl.viewport(0,0,cv.width,cv.height);request()
}
cv.onpointerdown=e=>{
 if(drag)return
 cv.setPointerCapture(e.pointerId)
 drag=[e.clientX,e.clientY,r,tilt,e.pointerId]
}
cv.onpointermove=e=>{
 if(!drag||drag[4]!==e.pointerId)return
 r=drag[2]+(e.clientX-drag[0])*.008
 tilt=Math.min(.83,Math.max(.49,drag[3]+(e.clientY-drag[1])*.0016))
}
cv.onlostpointercapture=e=>{if(drag&&drag[4]===e.pointerId)drag=null}
window.addEventListener('resize',resize);resize()
$('msg').hidden=true
}
async function load(){
 async function get(path){
  const res=await fetch(path)
  if(!res.ok)throw Error(path)
  return res
 }
 const bytes=async path=>new Uint8Array(await (await get(path+'?v=384')).arrayBuffer())
 const img=async src=>{
  const im=new Image()
  im.src=src
  await im.decode()
  return im
 }
 const jpeg=async data=>{
  const uri=URL.createObjectURL(new Blob([data],{type:'image/jpeg'}))
  try{return await img(uri)}finally{URL.revokeObjectURL(uri)}
 }
 const [raw,tree,shadow,background,sprig,tuftImg,model,cycle]=await Promise.all([
  bytes('Miravva-Rocher.glb'),bytes('Miravva-Arbre.glb'),bytes('shadows'),
  img('pano.jpg?v=384'),img('Miravva-Rameau.png?v=384'),img('tuft.png?v=384'),
  get('../model.json').then(r=>r.json()),get('../cycle.bin').then(r=>r.arrayBuffer())
 ])
 const rock=decodeRock(raw),treeRaw=tree.subarray(28+new DataView(tree.buffer).getUint32(12,true))
 const [rockTexture,bark]=await Promise.all([jpeg(rock.image),jpeg(treeRaw.subarray(222176,468791))])
 launch({rock,treeRaw,shadow,background,sprig,tuftImg,model,cycle,rockTexture,bark})
}
load().catch(error=>{console.error(error);$('msg').textContent='Col indisponible. Reviens aux paramètres et réessaie.'})
