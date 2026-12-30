const $=id=>document.getElementById(id)
const FOND=[`#version 300 es
in vec2 p;uniform vec4 vue;out vec2 q;
void main(){q=vue.xy+vec2(p.x,1.-p.y)*vue.zw;gl_Position=vec4(p*2.-1.,0.,1.);}`,`#version 300 es
precision highp float;in vec2 q;uniform sampler2D decor;uniform vec2 dim;uniform float t;out vec4 o;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}
float seg(vec2 p,vec2 a,vec2 b){vec2 d=b-a;return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));}
void main(){
 vec3 c=texture(decor,q/dim).rgb;
 float bleu=smoothstep(.02,.16,c.b-c.r);
 // Cascade : des filets clairs qui descendent.
 float d=min(seg(q,vec2(344,145),vec2(322,263)),min(seg(q,vec2(320,263),vec2(290,335)),seg(q,vec2(290,335),vec2(267,396))));
 float eau=smoothstep(17.,6.,d)*smoothstep(.35,.62,c.b);
 float f=n(vec2((q.x+q.y*.3)*.22,q.y*.039-t*1.9))*.65+n(vec2((q.x+q.y*.3)*.56,q.y*.098-t*3.6))*.35;
 c+=eau*(f-.5)*vec3(.5,.52,.5);
 // Brume : elle ne glisse que sur les parties bleues du vide.
 float zone=max(smoothstep(415.,286.,q.x),smoothstep(382.,267.,q.y)*smoothstep(860.,681.,q.x));
 vec2 m=q*.0077+vec2(t*.028,-t*.008);
 float b=n(m)*.6+n(m*2.3+7.)*.4;
 c=mix(c,vec3(.80,.92,.92),zone*bleu*(1.-eau)*smoothstep(.45,.85,b)*.42);
 o=vec4(c,1.);
}`]
const HEROS=[`#version 300 es
in vec3 pos;in vec3 nor;in vec3 col;uniform vec4 vue;uniform vec4 pied;uniform vec2 rot;out vec3 c,no;out vec2 q;
void main(){
 vec3 v=pos/32.;v.z+=12.;
 vec3 a=vec3(rot.x*v.x+rot.y*v.z,912.-v.y,rot.x*v.z-rot.y*v.x);
 no=vec3(rot.x*nor.x+rot.y*nor.z,-nor.y,rot.x*nor.z-rot.y*nor.x);
 q=pied.xy+vec2(a.x,a.z*.42-a.y*.93)*pied.z;c=col;
 vec2 s=(q-vue.xy)/vue.zw;gl_Position=vec4(s.x*2.-1.,1.-s.y*2.,-(a.z*.9+a.y*.42)/2400.,1.);
}`,`#version 300 es
precision highp float;in vec3 c,no;in vec2 q;uniform sampler2D decor,devant;uniform vec2 dim;uniform vec4 pied;out vec4 o;
void main(){
 vec3 n=normalize(no);
 // Le héros prend la lumière peinte sous ses pieds.
 vec3 sol=textureLod(decor,pied.xy/dim,5.).rgb;float l=dot(sol,vec3(.3,.59,.11));
 float s=smoothstep(-.35,.8,dot(n,normalize(vec3(-.45,.8,.45))));
 vec3 k=mix(vec3(.64,.67,.72),vec3(1.14,1.06,.93),s)*mix(.74,1.1,smoothstep(.22,.66,l));
 vec2 d=texture(devant,q/dim).rg;float a=1.-max(pied.w*d.r,d.g);
 o=vec4(c*k*a,a);
}`]
const OMBRE=[`#version 300 es
in vec2 p;uniform vec4 vue;uniform vec4 pied;out vec2 r,q;
void main(){r=p*2.-1.;q=pied.xy+vec2(.16,.0)*pied.z*600.+r*vec2(330.,125.)*pied.z;vec2 s=(q-vue.xy)/vue.zw;gl_Position=vec4(s.x*2.-1.,1.-s.y*2.,0.,1.);}`,`#version 300 es
precision highp float;in vec2 r,q;uniform sampler2D devant;uniform vec2 dim;uniform vec4 pied;out vec4 o;
void main(){float a=.5*smoothstep(1.,.15,length(r))*(1.-max(pied.w*texture(devant,q/dim).r,texture(devant,q/dim).g));o=vec4(vec3(.10,.09,.05)*a,a);}`]
function launch(decor,devant,model,cycle){
const cv=document.querySelector('canvas'),gl=cv.getContext('webgl2',{alpha:false,antialias:true})
if(!gl)throw Error('WebGL 2 indisponible')
function programme(src){
 const p=gl.createProgram()
 src.forEach((s,i)=>{
  const sh=gl.createShader(i?gl.FRAGMENT_SHADER:gl.VERTEX_SHADER);gl.shaderSource(sh,s);gl.compileShader(sh)
  if(!gl.getShaderParameter(sh,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(sh))
  gl.attachShader(p,sh)
 })
 gl.linkProgram(p)
 if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p))
 const u={};for(const n of ['vue','dim','t','decor','devant','pied','rot'])u[n]=gl.getUniformLocation(p,n)
 gl.useProgram(p);gl.uniform2f(u.dim,DECOR.w,DECOR.h);gl.uniform1i(u.decor,0);gl.uniform1i(u.devant,1)
 return {p,u,a:n=>gl.getAttribLocation(p,n)}
}
const fond=programme(FOND),ombre=programme(OMBRE),heros=programme(HEROS)
;[decor,devant].forEach((im,i)=>{
 gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,gl.createTexture())
 gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,im);gl.generateMipmap(gl.TEXTURE_2D)
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR)
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE)
})
const carre=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,carre);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([0,0,1,0,0,1,1,1]),gl.STATIC_DRAW)
const plan=[fond,ombre].map(x=>{
 const v=gl.createVertexArray();gl.bindVertexArray(v);gl.bindBuffer(gl.ARRAY_BUFFER,carre)
 gl.enableVertexAttribArray(x.a('p'));gl.vertexAttribPointer(x.a('p'),2,gl.FLOAT,false,0,0);return v
})
// 61 poses du héros de Port-Écume : position et normale de chaque point.
const points=model.count,pose=points*6
const poses=new Int16Array(cycle,model.faces*2),corps=gl.createVertexArray(),forme=gl.createBuffer(),teinte=gl.createBuffer(),faces=gl.createBuffer()
const rvb=model.pal.map(([,c])=>[1,3,5].map(i=>parseInt(c.slice(i,i+2),16))),couleurs=new Uint8Array(points*3)
for(let i=0;i<points;i++)couleurs.set(rvb[model.types[i]],i*3)
gl.bindVertexArray(corps)
gl.bindBuffer(gl.ARRAY_BUFFER,forme);gl.bufferData(gl.ARRAY_BUFFER,poses,gl.STATIC_DRAW)
for(const n of ['pos','nor'])gl.enableVertexAttribArray(heros.a(n))
gl.bindBuffer(gl.ARRAY_BUFFER,teinte);gl.bufferData(gl.ARRAY_BUFFER,couleurs,gl.STATIC_DRAW)
gl.enableVertexAttribArray(heros.a('col'));gl.vertexAttribPointer(heros.a('col'),3,gl.UNSIGNED_BYTE,true,0,0)
gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,faces);gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,new Uint16Array(cycle,0,model.faces),gl.STATIC_DRAW)
gl.bindVertexArray(null)

const a=marcheur(815,480)
let sx=0,sy=0,doigt=null,images=0,depuis=0,avant=0,camX=null,camY=0
const pad=$('stick'),knob=$('knob')
const lacher=()=>{doigt=null;sx=sy=0;knob.style.transform=''}
function guider(e){
 if(e.pointerId!==doigt)return
 const b=pad.getBoundingClientRect(),x=e.clientX-b.left-b.width/2,y=e.clientY-b.top-b.height/2,r=Math.max(36,Math.hypot(x,y))
 sx=x/r;sy=y/r;knob.style.transform=`translate(${36*sx}px,${36*sy}px)`
}
pad.onpointerdown=e=>{if(doigt!==null)return;doigt=e.pointerId;pad.setPointerCapture(doigt);guider(e)}
pad.onpointermove=guider
pad.onpointerup=pad.onpointercancel=pad.onlostpointercapture=e=>{if(doigt===e.pointerId)lacher()}
addEventListener('blur',lacher)
document.addEventListener('visibilitychange',()=>{lacher();avant=depuis=images=0})
const borne=(v,m)=>Math.max(0,Math.min(m,v))
function image(t){
 const dt=avant?Math.min(100,t-avant)/1000:0;avant=t
 a.move(sx,sy,dt)
 if(!depuis)depuis=t
 if(++images&&t-depuis>=750){$('fps').textContent=Math.round(1000*(images-1)/(t-depuis))+' FPS';depuis=t;images=1}
 // La caméra suit le héros sans jamais montrer le bord du dessin.
 const ratio=cv.width/cv.height,vh=Math.min(DECOR.h,ratio<1?760:520,DECOR.w/ratio),vw=vh*ratio
 const x=borne(a.x-vw*.5,DECOR.w-vw),y=borne(a.y-vh*.58,DECOR.h-vh),k=camX===null?1:1-Math.exp(-dt*6)
 camX=camX===null?x:borne(camX+(x-camX)*k,DECOR.w-vw);camY=borne(camY+(y-camY)*k,DECOR.h-vh)
 const h=taille(a.y)/912
 gl.clear(gl.DEPTH_BUFFER_BIT);gl.disable(gl.DEPTH_TEST);gl.disable(gl.BLEND)
 gl.useProgram(fond.p);gl.uniform4f(fond.u.vue,camX,camY,vw,vh);gl.uniform1f(fond.u.t,t/1000%600);gl.bindVertexArray(plan[0]);gl.drawArrays(gl.TRIANGLE_STRIP,0,4)
 gl.enable(gl.BLEND);gl.blendFunc(gl.ONE,gl.ONE_MINUS_SRC_ALPHA)
 const cache=derriere(a.x,a.y)?1:0
 for(const g of [ombre,heros]){gl.useProgram(g.p);gl.uniform4f(g.u.vue,camX,camY,vw,vh);gl.uniform4f(g.u.pied,a.x,a.y,h,cache)}
 gl.useProgram(ombre.p);gl.bindVertexArray(plan[1]);gl.drawArrays(gl.TRIANGLE_STRIP,0,4)
 gl.enable(gl.DEPTH_TEST);gl.useProgram(heros.p);gl.uniform2f(heros.u.rot,Math.cos(a.yaw),Math.sin(a.yaw))
 gl.bindVertexArray(corps);gl.bindBuffer(gl.ARRAY_BUFFER,forme)
 const debut=(a.marche?1+Math.floor(a.phase*60)%60:0)*pose*2
 gl.vertexAttribPointer(heros.a('pos'),3,gl.SHORT,false,12,debut);gl.vertexAttribPointer(heros.a('nor'),3,gl.SHORT,false,12,debut+6)
 gl.drawElements(gl.TRIANGLES,model.faces,gl.UNSIGNED_SHORT,0);gl.bindVertexArray(null)
 requestAnimationFrame(image)
}
function resize(){
 const d=Math.min(devicePixelRatio||1,1900/Math.max(cv.clientWidth,cv.clientHeight))
 cv.width=Math.round(cv.clientWidth*d);cv.height=Math.round(cv.clientHeight*d);gl.viewport(0,0,cv.width,cv.height)
}
addEventListener('resize',resize);resize()
$('msg').hidden=true
window.essai=a
requestAnimationFrame(image)
}
async function load(){
 const get=async p=>{const r=await fetch(p);if(!r.ok)throw Error(p);return r}
 const img=async s=>{const i=new Image();i.src=s;await i.decode();return i}
 launch(...await Promise.all([img('decor.jpg?v=386'),img('devant.png?v=386'),get('../model.json').then(r=>r.json()),get('../cycle.bin').then(r=>r.arrayBuffer())]))
}
load().catch(e=>{console.error(e);$('msg').textContent='Carrefour indisponible. Reviens aux paramètres et réessaie.'})
