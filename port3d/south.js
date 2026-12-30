// Route sud. Repère local en mètres, départ au seuil de Port-Écume.
let anchor=.622,recul=1
let x=0,y=0,time=0,step=0,angle=.07,pitch=.48,zoom=1
let W,H,k,ca,sa,sp,cp,ox,oy,hero,G,canvas,stick=null,gesture=null,keys=new Set()
const south=(()=>{
 const pi=Math.PI,tau=pi*2,{sin,cos,hypot,abs,min,max,floor,round}=Math
 let country,zone='sud',extended=false,place,lastNotice,lastAction
 const beyond=(a,b)=>extended&&(zone!=='sud'||b>=170&&(a>=-10||b>=282))
 const sat=t=>max(0,min(1,t)),ease=t=>sat(t)**2*(3-2*sat(t))
 const road=b=>b<90?7*sin(pi*b/90)**2:8*ease((b-105)/55)+3*sin((b-160)*.09)*ease((b-160)/25)
 const spur=a=>160+27*ease((6-a)/68)
 const river=a=>90+3.1*sin(a*.086)*ease(abs(a)/15)
 const width=a=>5-ease((-a-6)/9)*ease((a+34)/9)+ease((a-5)/48)
 const shore=b=>102+5*sin(b*.063)+2*sin(b*.14)
 const pit=[-101,187],entry=[-64,187],start=[0,1.5]
 const radius=(a,b)=>hypot(a+101,b-187)
 const direction=(a,b)=>Math.atan2(b-187,a+101)
 // Chaque couronne descend de quatre mètres. Le retour court est un escalier.
 function bench(n,t){
  const u=(t-n*pi/2+tau*2)%tau
  const stairs=5.8/(31-8*n)
  return 9-4*n-4*max(0,min(1,(u-.13)/(pi/2-.26),(tau-u-.13)/stairs))
 }
 function field(a,b){
  const dist=abs(b-river(a))-width(a)
  const valley=2.6*(1-ease((b-25)/58))+4.5*ease((b-98)/69)
  const hills=(.8*sin(a*.105)+.42*cos(b*.134)+.42*sin((a+b)*.08))*ease(dist/20)
  const slope=ease((3-a)/63)*ease((b-108)/47)
  const rock=ease((55-radius(a,b))/15)*ease((abs(b-187)-4)/10)
  const land=max(.42,.65+valley+hills)+slope*(4.1+rock*(5+1.6*sin(a*.32)+1.2*cos(b*.28)))
  const bank=min(dist,b-10,shore(b)-a)
  const base=-.7+1.1*ease((bank+2.5)/3.6)+(land-.4)*ease(bank/11)
  const ramp=(1-ease((abs(a)-3.5)/2))*(1-ease((b-13)/8))*ease((b-9)/3)
  const end=(1-ease((abs(a)-2.8)/2))*(1-ease((abs(b-90)-9)/3))*ease((abs(b-90)-6)/3)
  if(a>93&&b>115&&b<151){
   const beach=ease((a-93)/9)*ease((18-abs(b-133))/9)
   return base+beach*(.52*ease(bank+1)-.7*(1-ease(bank+1))-base)
  }
  return base*(1-ramp-end)+ramp*.53+end*.5
 }
 const bridge=b=>.5+.78*sin(pi*(b-81)/18)
 const pier=(a,b)=>a>=103&&a<=114.5&&abs(b-133)<=.92
 function height(a,b){
  if(beyond(a,b))return country.ground(a,b)
  if(pier(a,b))return .6
  if(abs(a)<=2.9&&b>=81&&b<=99)return bridge(b)
  if(abs(a)<=3.6&&b<=13)return 1.65-(b+3)*.07
  const r=radius(a,b)
  if(r<=35)return r<=11?-3:bench(min(2,floor((35-r)/8)),direction(a,b))
  return field(a,b)
 }
 const obstacles=[],tiles=new Map()
 let seed=2175,open=false
 const rnd=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296)
 function block(a,b,w,d=w){obstacles.push([a,b,w+.32,d+.32])}
 // Un masque de 25 cm. Les bords entre gradins sont ouverts uniquement
 // aux endroits où les deux niveaux se rejoignent.
 const nx=1101,ny=1025,mask=new Uint8Array(nx*ny)
 const cell=(a,b)=>round((b+4)*4)*nx+round((a+155)*4)
 function walkable(a,b){
  if(beyond(a,b))return country.valid(a,b)
  if(a< -152||a>115||b<0||b>246)return false
  return mask[cell(a,b)]===1
 }
 function bake(){
  for(let i=0;i<ny;i++)for(let j=0;j<nx;j++){
   const a=j/4-155,b=i/4-4,r=radius(a,b)
   if(!open&&b<=149&&b>river(a)&&(a>=48||a>=24&&abs(b-133)<6))continue
   if(pier(a,b)){mask[cell(a,b)]=1;continue}
   if(b<0||b>244||a< -150||a>shore(b)-.8)continue
   if(b<13&&abs(a)>2.94||abs(b-river(a))<=width(a)+.65&&abs(a)>2.1)continue
   if(b>169&&a> -12&&(!extended||a< -10))continue
   if(r<35.5&&!open)continue
   if(abs(r-35)<.55&&(abs(b-187)>2.15||a< -101))continue
   if(r>35&&r<50&&abs(b-187)>3.2&&a< -50)continue
   if(r<35){
    const t=direction(a,b)
    let wall=false
    for(let n=0;n<3;n++)if(abs(r-(27-n*8))<.55){
     const u=(t-(n+1)*pi/2+2*tau)%tau
     if(n<2?min(u,tau-u)>.11:bench(n,t)>-2.85)wall=true
    }
    if(wall)continue
   }
   mask[i*nx+j]=1
  }
  for(const [a,b,w,d] of obstacles)
   for(let q=Math.ceil((b-d)*4);q<=(b+d)*4;q++)
    for(let p=Math.ceil((a-w)*4);p<=(a+w)*4;p++)mask[cell(p/4,q/4)]=0
 }
 const size=551,queue=new Int32Array(size*513),parents=new Int32Array(queue.length)
 function clear(a,b,c,d){
  if(!walkable(a,b)||!walkable(c,d))return false
  let i=round(a*4),j=round(b*4)
  const u=round(c*4),v=round(d*4),dx=(c-a)*4,dy=(d-b)*4
  const s=Math.sign(dx),t=Math.sign(dy)
  let rx=dx?(i+.5*s-4*a)/dx:Infinity,ry=dy?(j+.5*t-4*b)/dy:Infinity
  while(i!==u||j!==v){
   if(abs(rx-ry)<1e-8&&(!walkable((i+s)/4,j/4)||!walkable(i/4,(j+t)/4)))return false
   if(j===v||i!==u&&rx<ry){i+=s;rx+=1/abs(dx)}
   else{j+=t;ry+=1/abs(dy)}
   if(!walkable(i/4,j/4))return false
  }
  return true
 }
 function path(a,b,[c,d]){
  if(clear(a,b,c,d))return [[c,d]]
  parents.fill(0)
  const id=(p,q)=>(round(q*2)+8)*size+round(p*2)+310
  const X=j=>(j%size-310)/2,Y=j=>(floor(j/size)-8)/2
  const end=id(c,d),moves=[1,-1,size,-size]
  let tail=1
  queue[0]=end;parents[end]=-1
  for(let i=0;i<tail;i++){
   const j=queue[i],u=X(j),v=Y(j)
   if(abs(u-a)<1&&abs(v-b)<1&&clear(a,b,u,v)){
    const raw=[]
    for(let l=j;l>0;l=parents[l])raw.push([X(l),Y(l)])
    raw.push([c,d])
    const result=[]
    for(let l=0;l<raw.length;l++){
     let h=min(l+48,raw.length-1)
     while(h>l&&!clear(a,b,...raw[h]))h--
     result.push(raw[h]);[a,b]=raw[h];l=h
    }
    return result
   }
   for(const k of moves){
    const p=j+k
    if(p>=0&&p<parents.length&&!parents[p]&&walkable(X(p),Y(p))&&walkable((X(p)+u)/2,(Y(p)+v)/2)){
     queue[tail++]=p;parents[p]=j
    }
   }
  }
  return null
 }
 function route(a,b,goal){
  if(beyond(a,b)){
   const back=country.back(a,b)
   if(!back||zone!=='sud')return back
   const rest=route(8,160,goal)
   return rest&&back.concat(rest)
  }
  // Conserver la grande route lors des déplacements guidés.
  const markers=[[0,12],[4,24],[7,45],[3,69],[0,81],[0,99],[.5,114],[4,133],[7,152],[8,160]]
  for(let a=1;a>=-63;a-=5)markers.push([a,spur(a)])
  if(goal===start)markers.reverse()
  if(radius(a,b)<35.5&&goal===start){
   const out=path(a,b,entry)
   if(!out)return null
   const roadBack=route(...entry,start)
   return roadBack&&out.concat(roadBack)
  }
  let best=Infinity,index=0
  markers.forEach(([u,v],j)=>{const d=hypot(a-u,b-v);if(d<best){best=d;index=j}})
  const out=[]
  for(const point of [...markers.slice(index),goal]){
   const segment=path(a,b,point)
   if(!segment)return path(x,y,goal)
   out.push(...segment);[a,b]=point
  }
  return out
 }
 // Maillage par lots de 16 mètres. Couleurs des faces calculées au chargement.
 function tri(a,b,c,color,mat=0){
  const u=floor((a[0]+b[0]+c[0])/48),v=floor((a[1]+b[1]+c[1])/48)
  const key=u+64*v
  if(!building&&!tiles.has(key))tiles.set(key,{a:u*16+8,b:v*16+8,data:[]})
  const tile=building||tiles.get(key)
  if(abs(a[0]-b[0])>17||abs(a[0]-c[0])>17||abs(a[1]-c[1])>17)tile.wide=true
  const r=(color>>16)/255,g=(color>>8&255)/255,l=(color&255)/255
  for(const p of [a,b,c])tile.data.push(...p,r,g,l,building?4:mat)
 }
 function quad(a,b,c,d,col,mat=0){tri(a,b,c,col,mat);tri(a,c,d,col,mat)}
 const wood=0x9b5932,oak=0xcf8848,light=0xffdaa0,iron=0x4d4644,stone=0xf5ebd3,blue=0x7f9cae
 function mixColor(n,f){
  return min(255,round((n>>16)*f))<<16|min(255,round((n>>8&255)*f))<<8|min(255,round((n&255)*f))
 }
 function box(a,b,z,w,d,h,col,rot=0){
  const pt=(i,r)=>{const u=(i===0||i===3?-1:1)*w/2,v=(i<2?-1:1)*d/2
   return [a+u*cos(rot)-v*sin(rot),b+u*sin(rot)+v*cos(rot),z+r]}
  for(let i=0;i<4;i++){const j=(i+1)%4;quad(pt(i,0),pt(j,0),pt(j,h),pt(i,h),mixColor(col,[.9,.68,.84,.96][i]))}
  quad(pt(0,h),pt(1,h),pt(2,h),pt(3,h),col)
 }
 function ring(a,b,z,w,r,h,col,n=7,mat=0){
  const at=(i,v)=>[a+cos(i*tau/n)*(v?r:w),b+sin(i*tau/n)*(v?r:w),z+v*h]
  for(let i=0;i<n;i++){
   const tone=mixColor(col,.88+.14*cos((i+.5)*tau/n+2.55))
   quad(at(i,0),at(i+1,0),at(i+1,1),at(i,1),tone,mat)
   if(r)tri(at(i,1),at(i+1,1),[a,b,z+h],col,mat)
  }
 }
 function shadow(a,b,r){
  const p=t=>[a+r*cos(t),b+r*.68*sin(t),field(a+r*cos(t),b+r*.68*sin(t))+.09]
  for(let i=0;i<9;i++)tri(p(i*tau/9),p((i+1)*tau/9),[a,b,field(a,b)+.09],0x508748,5)
 }
 function tree(a,b,s,pine){
  const z=field(a,b)
  // Consommer le même tirage pour conserver la forêt hors du chemin.
  if(extended&&b>=168&&a>=-10||a>48&&b>92&&b<149||a>18&&abs(b-133)<5){for(let i=0;i<(pine?1:7);i++)rnd();return}
  block(a,b,s*.2)
  shadow(a+.38*s,b+.24*s,s*1.65)
  ring(a,b,z-.3,.35*s,.13*s,3.8*s,0x845431,6)
  const green=rnd()
  if(pine){
   for(let j=0;j<4;j++){
    const r=(1.68-.28*j)*s
    ring(a,b,z+(1.15+j*1.15)*s,r,.12,2.38*s,mixColor([0x21644b,0x287a52,0x47934e,0x7cb454][j],.88+green*.22),8,4)
   }
  }else{
   for(let j=0;j<6;j++){
    const t=j*2.52,m=j===5?0:1.04*s
    const u=a+cos(t)*m,v=b+sin(t)*m,l=z+s*(2.1+j*.31),r=s*(1.15+.38*rnd())
    const color=mixColor(green<.55?0x80b73b:0x589f42,.85+.05*j)
    ring(u,v,l,r*.6,r,r*.75,mixColor(color,.77),6,4)
    ring(u,v,l+r*.75,r,r*.47,r*.8,color,6,4)
   }
  }
 }
 function wild(){
  for(let j=0;j<2700;j++){
   const a=rnd()*252-150,b=rnd()*230+14
   if(a>shore(b)-5||abs(b-river(a))<9||radius(a,b)<45||abs(a-road(b))<6||
      a<10&&abs(b-spur(a))<6||a>2&&abs(b-133)<7)continue
   if(rnd()>(b<87?.1:a< -10?.72:.19))continue
   tree(a,b,.72+.63*rnd(),rnd()<(a< -15?.67:.36))
  }
  for(let j=0;j<1450;j++){
   const b=rnd()*152+13,a=road(b)+(rnd()<.5?-1:1)*(3.6+12*rnd())
   if(abs(b-river(a))<width(a)+1||b>153&&a<6)continue
   const z=field(a,b)
   for(let i=0;i<6;i++){
    const t=i*2.4,r=.24+.37*rnd()
    tri([a-.09,b,z],[a+.09,b+.14,z],[a+r*cos(t),b+r*sin(t),z+.23+rnd()*.4],i%2?0x518236:0xaac849)
   }
   if(j%4===0)ring(a,b,z+.35,.1,.062,.1,j%8?0xffef9c:0xc196ee,5)
  }
 }
 function waterworks(){
  for(const a of [-2.5,2.5])for(let j=0;j<18;j++)
   box(a,81.5+j,bridge(81.5+j)-.47,.38,1.04,.28,wood)
  for(let i=0;i<45;i++){
   const b=81+i*.4
   box(0,b+.2,bridge(b+.2)-.24,5.48,.392,.24,i%3?oak:0xbc743e)
  }
  for(const s of [-1,1]){
   for(let i=0;i<=6;i++){
    const b=81+3*i,z=bridge(b)
    if(i===1||i===5)box(s*2.5,b,-1,1.15,1.4,z+.88,stone)
    box(s*2.62,b,z-.3,.24,.25,1.34,wood)
    box(s*2.62,b,z+1,.32,.32,.1,light)
    if(i===6)continue
    for(const h of [.46,.88]){
     const p=(u,v)=>[s*2.62+v,b+u,bridge(b+u)+h]
     quad(p(0,-.09),p(3,-.09),p(3,.09),p(0,.09),oak)
     for(const v of [-.09,.09])quad(p(0,v),p(3,v),[...p(3,v).slice(0,2),bridge(b+3)+h-.14],[...p(0,v).slice(0,2),z+h-.14],wood)
    }
   }
  }
  for(let i=-6;i<13;i++){
   box(0,i+.5,1.65-(i+3.5)*.07-.38,7,1,.38,stone)
   for(const s of [-1,1])box(s*3.35,i+.5,1.65-(i+3.5)*.07,.3,1,.62,0xdbc391)
  }
  for(let i=0;i<80;i++){
   const a=rnd()*230-135,b=river(a)+(i%2?1:-1)*(width(a)+rnd()*.85)
   if(abs(a)>4)ring(a,b,-.32,.42+rnd()*.58,.32,.72+rnd()*.36,blue)
  }
  for(let j=0;j<10;j++){
   const a=-15.7-rnd()*8.6
   ring(a,river(a)+rnd()*6-3,-.6,.74,.38,.96+rnd()*.54,blue)
  }
 }
 function cart(a,b,rot=0){
  const z=height(a,b)
  block(a,b,1.25,.78)
  if(radius(a,b)>35)shadow(a+.44,b+.2,1.52)
  box(a,b,z+.57,2.4,1.45,.21,wood,rot)
  for(const s of [-1,1]){
   for(let j=0;j<3;j++)box(a,b+s*.69,z+.76+j*.22,2.38,.1,.2,j===1?wood:oak,rot)
   box(a+s*1.14,b,z+.75,.12,1.4,.65,wood,rot)
   for(const u of [-.78,.78]){
    const p=t=>[a+u+.43*cos(t),b+s*.8,z+.46+.43*sin(t)]
    for(let i=0;i<10;i++)tri(p(tau*i/10),p(tau*(i+1)/10),[a+u,b+s*.8,z+.46],iron)
    for(let j=0;j<5;j++){
     const v=j*tau/5
     tri([a+u,b+s*.82,z+.46],[a+u+.34*cos(v-.25),b+s*.82,z+.46+.34*sin(v-.25)],[a+u+.34*cos(v+.25),b+s*.82,z+.46+.34*sin(v+.25)],oak)
    }
    box(a+u,b+s*.84,z+.34,.23,.15,.23,oak)
   }
  }
  for(let i=0;i<5;i++)box(a-.82+i*.41,b,z+1.23,.52,.7,.33+rnd()*.4,stone,rnd())
 }
 // Au bord nord du chemin, hors de la trajectoire guidée vers la carrière.
 const signX=8,signY=130.6
 function hamletSign(){
  if(zone!=='sud'||hypot(x-signX,y-signY)>20)return
  const [u,v]=project(signX,signY,field(signX,signY)+1.85)
  // Face lisible même en vue rasante. La flèche suit l'est projeté par la caméra.
  const scale=max(k/38,H/640,W/canvas.clientWidth*.8)
  G.save();G.translate(u,v);G.scale(scale,scale)
  G.fillStyle='#653a21';G.strokeStyle='#422819';G.lineWidth=2
  G.beginPath();G.roundRect(-47,-12,94,24,3);G.fill();G.stroke()
  G.fillStyle='#daa366';G.fillRect(-44,-10,88,1)
  G.font='bold 15px Georgia, serif';G.textAlign='center';G.textBaseline='middle'
  G.fillStyle='#fff3ce';G.fillText('Hameau',ca>=0?-10:10,1,66)
  G.translate(ca>=0?34:-34,0);G.rotate(Math.atan2(sa*sp,ca))
  G.beginPath();G.moveTo(-7,0);G.lineTo(7,0);G.moveTo(1,-5);G.lineTo(7,0);G.lineTo(1,5)
  G.strokeStyle='#ffd377';G.lineWidth=2.5;G.stroke();G.restore()
 }
 function roadwork(){
  block(signX,signY,.12)
  box(signX,signY,field(signX,signY)-.24,.19,.19,2.2,wood)
  for(let a=-65;a<=-1;a+=.75){
   const b=spur(a)+.52,t=Math.atan2(spur(a+.5)-spur(a-.5),1)
   box(a,b,height(a,b)+.015,.17,1.34,.075,wood,t)
   for(const s of [-.45,.45]){
    const u=a-s*sin(t),v=b+s*cos(t)
    box(u,v,height(u,v)+.085,.8/cos(t),.09,.095,iron,t)
   }
  }
  cart(-30,spur(-30)-3.3)
  // Traverse provisoire sur le prolongement vers le fort.
  for(const b of (extended?[]:open?[168]:[168,133])){
   const a=b===168?road(b):24,t=b===168?0:pi/2
   const z=field(a,b)
   for(const v of [-2.4,2.4])box(a+v*cos(t),b+v*sin(t),z-.5,.24,.24,1.9,wood)
   for(const h of [.46,1])box(a,b,z+h,5.5,.25,.23,oak,t)
  }
  const z=field(4,156)
  block(4,156,.2);box(4,156,z,.2,.2,2.45,wood)
  for(let i=0;i<2;i++){
   const h=z+1.38+i*.58,s=i?1:-1
   box(4,156,h,2.1,.15,.48,oak)
   for(const v of [155.91,156.09])tri([4+s*1.05,v,h],[4+s*1.05,v,h+.48],[4+s*1.48,v,h+.24],oak)
  }
 }
 function quarry(){
  // Front de taille de part et d’autre de la voie.
  for(const s of [-1,1])for(let i=0;i<5;i++){
   const a=-65+i*2.7,b=187+s*(4.55+.6*sin(i*.88))
   const h=4.8-.65*i
   const z=field(a,187)-1
   box(a,b,z,2.88,3.15,h*.2+1,blue)
   box(a,b,z+h*.2+1,2.91,3.14,h*.8,mixColor(stone,.94+.05*sin(i*7)),.03*sin(i))
   block(a,b,1.45,1.6)
  }
  const point=(r,t,z)=>[pit[0]+r*cos(t),pit[1]+r*sin(t),z]
  const top=(r,t)=>{const [a,b]=point(r,t,0);return field(a,b)}
  const N=144
  for(let n=0;n<3;n++)for(let i=0;i<N;i++){
   const a=tau*i/N,b=tau*(i+1)/N,r=35-n*8
   const high=t=>n?bench(n-1,t):top(r,t)+.04
   const A=high(a),B=high(b),C=bench(n,a),D=bench(n,b)
   const wet=(u,v)=>v+.2*(u-v)
   const tint=.83+.115*cos(a-.68)+.024*cos(floor(i/3)*17)
   function wall(l,m,h,k,color){
    quad(point(r,a,l),point(r,b,m),point(r,b,k),point(r,a,h),mixColor(color,tint),3)
   }
   wall(C,D,wet(A,C),wet(B,D),blue)
   wall(wet(A,C),wet(B,D),A,B,stone)
   const u=((a+b)*.5-n*pi/2+tau)%tau
   const stairs=u>tau-.13-5.8/(r-4)&&u<tau-.13
   const col=stairs?(i%2?0xe7d9c0:0xfff4dd):mixColor(0xfff4de,.98-.025*n)
   const e=stairs?max(C,D):C
   quad(point(r,a,e),point(r,b,stairs?e:D),point(r-8,b,stairs?e:D),point(r-8,a,e),col,3)
   if(stairs){
    quad(point(r,a,C),point(r-8,a,C),point(r-8,a,e),point(r,a,e),0xa7b0bb)
    for(const rim of [r,r-8])quad(point(rim,a,C),point(rim,b,D),point(rim,b,e),point(rim,a,e),stone)
   }
   if(!stairs){
    const dark=mixColor(0xb3c3cf,.95+.03*cos(a*3))
    const shade=(hi,lo)=>min(1.4,.28*max(0,hi-lo))
    quad(point(r,a,C+.018),point(r,b,D+.018),point(r-shade(B,D),b,D+.018),point(r-shade(A,C),a,C+.018),dark,3)
   }
   if(n===2){
    quad(point(11,a,-3),point(11,b,-3),point(11,b,-3+.2*(D+3)),point(11,a,-3+.2*(C+3)),blue,3)
    quad(point(11,a,-3+.2*(C+3)),point(11,b,-3+.2*(D+3)),point(11,b,D),point(11,a,C),mixColor(stone,tint),3)
    tri(point(11,a,-3),point(11,b,-3),[-101,187,-3],stone,3)
   }
  }
  for(let j=0;j<7;j++){
   const a=-108+(j%3)*1.9,b=184+floor(j/3)*1.35
   box(a,b,-3,1.78,1.24,1.02,stone);block(a,b,.9,.63)
   if(j<3)box(a,b,-1.96,1.68,1.16,.85,0xf3e7d0)
  }
  // Grue, cabestan et abri.
  const a=-97,b=190
  block(a,b,1)
  box(a,b,-3,1.82,1.82,.48,stone)
  box(a,b,-2.52,.55,.55,6.55,wood)
  box(a-1.6,b,3.55,6.35,.5,.4,oak)
  for(const v of [-.16,.16])quad([a,b+v,.9],[a-2.7,b+v,3.6],[a-2.27,b+v,3.6],[a,b+v,1.33],oak)
  box(a+.85,b,3.14,1.05,.86,.46,blue)
  for(const v of [-.28,.28])box(a-.04,b+v,-.2,.72,.15,.68,iron)
  box(a-4.46,b,-1.5,.07,.07,5.1,iron)
  box(a-4.46,b,-1.88,.5,.36,.4,oak)
  block(-98,181,2.4,1.5)
  for(const s of [-1,1])for(const v of [-1,1])box(-98+2*s,181+v,-3,.18,.18,2.6,wood)
  for(let i=0;i<13;i++)box(-100.4+i*.4,181,-.42,.39,3.4,.16,oak)
  box(-98,180,-3,4,.16,1.72,wood)
  cart(-105,192)
  for(const [a,b,w,d] of [[-106,185,3.8,2.1],[-97.5,181,3.05,1.7],[-96.6,190,1.3,1.2],[-104.5,192,1.5,.9]]){
   quad([a-w,b-d,-2.98],[a+w,b-d,-2.98],[a+w+.5,b+d,-2.98],[a-w+.6,b+d,-2.98],0xb8bcc3)
  }
  for(const v of [180.35,181.1,181.85])box(-97.7,v,-1.6,.18,.18,1.22,oak)
  // Petite flaque au pied du gradin humide.
  for(let i=0;i<22;i++){
   const p=t=>[-109.8+1.04*cos(t),189.7+1.63*sin(t),-2.95]
   tri(p(i*tau/22),p((i+1)*tau/22),[-109.8,189.7,-2.95],0x87bdc7)
  }
 }
 // Les bâtiments restent indivisibles au rendu, même à cheval sur deux lots.
 let building=null
 function cottage(a,b,roof,side,mill=false){
  const z=zone==="sud"?field(a,b):1,w=mill?4:2.65+(a%4)*.21,d=mill?3.5:2.5,h=mill?4:2.8+(b%3)*.28
  building={a,b,data:[],house:true}
  tiles.set('maison/'+a+'/'+b,building)
  block(a,b,w,d)
  box(a,b,z-1.6,2*w+.2,2*d+.2,2,blue)
  box(a,b,z+.4,2*w,2*d,h-.4,stone)
  for(const s of [-1,1]){
   const y=b+s*d
   for(const i of [-1,1]){
    box(a+i*(w-.08),y,z+.32,.21,.23,h-.26,wood)
    box(a+i*1.78,y,z+1.23,1.14,.18,1.24,roof)
    box(a+i*1.78,y,z+1.37,.68,.21,.95,0xffdd8a)
    box(a+i*1.78,y,z+1.31,.08,.23,1.1,wood)
    box(a+i*1.78,y,z+1.76,.81,.24,.08,wood)
   }
   box(a,y,z+h-.21,w*2,.24,.23,wood)
   if(s===side){
    box(a,y,z,1.38,.26,2.38,wood)
    box(a,y,z+.04,1.08,.29,2.13,roof)
    box(a+.36,y+s*.17,z+1,.12,.1,.12,light)
    box(a,y+s*.22,z+.04,1.72,.6,.16,blue)
   }
   const x=a+s*(w+.46)
   tri([x,b-d-.55,z+h],[x,b+d+.55,z+h],[x,b,z+h+2],light)
   box(x,b,z+h,.14,.15,1.94,wood)
   box(x,b,z+h-.06,.16,2*d+1.1,.16,wood)
   for(let j=0;j<4;j++){
    const p=(u,t)=>[a+u*(w+.51),b+s*t*(d+.64)/4,z+h+2.1-.5*t]
    quad(p(-1,j),p(1,j),p(1,j+1),p(-1,j+1),mixColor(roof,(s>0?.81:1)-j*.04))
   }
  }
  box(a,b,z+h+2,.28+2*(w+.5),.26,.24,roof)
  box(a+(a%2?1.69:-1.69),b+.94,z+h,.64,.65,2.31,stone)
  box(a+(a%2?1.69:-1.69),b+.94,z+h+2.3,.8,.82,.22,wood)
  building=null
 }
 function hamlet(){
  const sea=0x24778b,slate=0x365a83
  for(const [a,b,col,s] of [[57,113,sea,1],[72,110,slate,1],[85,114,sea,1],
   [64,125,slate,1],[83,125,0x378d99,1],[56,141,slate,-1],[72,142,sea,-1],[88,141,slate,-1]])
   cottage(a,b,col,s)
  cottage(62,98,0x885735,1,true)
  // Roue dans le courant. Le matériau 5 tourne autour de l'axe en Y.
  block(67,94.7,1.3,.55)
  box(65,94.7,1.77,5,.36,.32,iron)
  for(const a of [64.5,67.2])box(a,94.7,-.5,.26,.26,2.52,wood)
  box(67,93.65,1.77,.32,2.5,.32,iron)
  for(let i=0;i<16;i++){
   const p=(t,r,v)=>[67+r*cos(t*tau/16),93.15+v,1.93+r*sin(t*tau/16)]
   for(const v of [-.68,.68]){
    quad(p(i,1.84,v),p(i,2.06,v),p(i+1,2.06,v),p(i+1,1.84,v),wood,5)
    if(i%2===0)tri(p(i,0,v),p(i-.13,1.94,v),p(i+.13,1.94,v),oak,5)
   }
   quad(p(i,1.76,-.8),p(i,2.25,-.8),p(i,2.25,.8),p(i,1.76,.8),i%2?oak:wood,5)
  }
  for(let i=0;i<24;i++)box(103.25+i*.5,133,.4,.48,2.9,.2,i%3?oak:wood)
  for(const u of [104,107.5,111,114.8])for(const v of [131.62,134.38]){
   ring(u,v,-.8,.15,.14,1.8,wood)
   ring(u,v,.86,.16,.16,.09,light)
  }
  for(const [u,v,col] of [[109,130,sea],[112,136,slate],[110,124,wood]]){
   const p=(i,t)=>[u+2.26*cos(i*tau/10)*t,v+.87*sin(i*tau/10)*t,.05+(t-.7)*1.6]
   for(let i=0;i<10;i++){
    tri([u,v,.07],p(i,.7),p(i+1,.7),wood)
    quad(p(i,.7),p(i,1),p(i+1,1),p(i+1,.7),col)
    quad(p(i,.94),p(i,1),p(i+1,1),p(i+1,.94),light)
   }
   for(const s of [-1,1])box(u+s*.78,v,.43,.32,1.42,.09,oak)
  }
 }
 function build(){
  seed=2175;tiles.clear();obstacles.length=0;mask.fill(0)
  const p=(a,b)=>[a,b,field(a,b)]
  for(let a=-182;a<151;a+=2)for(let b=-36;b<282;b+=2){
   if(radius(a,b)<31||extended&&a>=-10&&b>=170)continue
   quad(p(a,b),p(a+2,b),p(a+2,b+2),p(a,b+2),0x92be55,1)
  }
  for(let a=-190;a<162;a+=16)for(let b=-40;b<280;b+=16)
   if(b<18||abs(b-90)<30||a>80&&(!extended||b<180))
    quad([a,b,0],[a+16,b,0],[a+16,b+16,0],[a,b+16,0],0x218fa2,2)
  waterworks();wild();roadwork();quarry();hamlet();bake()
 }
 const vertex=`
 attribute vec3 pos,col;
 attribute float mat;
 uniform vec3 eye;
 uniform vec4 axes;
 uniform vec2 scale;
 uniform float lineY,clock;
 varying highp vec3 P;
 varying vec3 C;
 varying float M;
 void main(){
  vec3 point=pos;
  if(mat>4.5&&mat<5.5){
   float t=clock*.48;
   point.xz=vec2(67.,1.93)+mat2(cos(t),sin(t),-sin(t),cos(t))*(pos.xz-vec2(67.,1.93));
  }
  vec3 d=point-eye;
  vec2 q=vec2(dot(d.xy,vec2(axes.x,-axes.y)),dot(d.xy,axes.yx));
  gl_Position=vec4(q.x*scale.x,lineY-(q.y*axes.z-d.z*axes.w)*scale.y,-(q.y*axes.w+d.z*axes.z)/240.,1.);
  P=point;C=col;M=mat;
 }`
 const fragment=`
 precision highp float;
 varying vec3 P,C;
 varying float M;
 uniform float clock;
 uniform vec3 focus;
 uniform sampler2D place21;
 uniform vec2 origin;
 uniform vec3 fog;
 float hash(vec2 p){vec3 q=fract(p.xyx*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
 float noise(vec2 p){vec2 i=floor(p),u=fract(p);u=u*u*(3.-2.*u);return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);}
 void main(){
  vec3 c=C;
  float a=P.x,b=P.y;
  vec2 p=P.xy;
  float r=distance(p,vec2(-101.,187.));
  if(M>.5&&M<1.5){
   if(r<35.)discard;
   float n=noise(p*.46),f=noise(p*4.);
   c=mix(vec3(.32,.55,.24),vec3(.71,.81,.34),.4*n+.3*f+.3*noise(p*.12));
   float coast=min(min(abs(b-90.-3.1*sin(a*.086)*smoothstep(0.,15.,abs(a)))-5.+smoothstep(6.,15.,-a)*(1.-smoothstep(-34.,-25.,a))-smoothstep(5.,53.,a),b-10.),102.+5.*sin(b*.063)+2.*sin(b*.14)-a);
   c=mix(vec3(.95,.83,.59),c,smoothstep(.85,2.8,coast+n*.94));
   float mainX=b<90.?7.*pow(max(0.,sin(3.141593*b/90.)),2.):8.*smoothstep(105.,160.,b)+3.*sin((b-160.)*.09)*smoothstep(160.,185.,b);
   float path=abs(a-mainX);
   float rail=abs(b-160.-27.*smoothstep(-6.,62.,-a));
   float edge=min(path-3.,a<8.&&a> -69.?rail-2.:100.);
   if(a>93.)c=mix(c,vec3(.97,.84,.59),smoothstep(93.,102.,a+n)*(1.-smoothstep(9.,18.,abs(b-133.))));
   if(a>3.&&a<104.)edge=min(edge,abs(b-133.-1.1*sin(a*.23))-1.55);
   if(a>54.&&a<89.)edge=min(edge,abs(b-119.)-1.25);
   if(b>101.&&b<134.)edge=min(edge,abs(a-61.-5.*smoothstep(103.,107.,b)-8.*smoothstep(116.,122.,b))-1.3);
   vec3 sand=mix(vec3(.78,.57,.34),vec3(1.,.88,.63),.45*n+.55*f);
   sand-=.085*(1.-smoothstep(.055,.175,abs(path-1.02)))*smoothstep(-.1,.65,n);
   if(f>.82)sand+=.085;
   c=mix(sand,c,smoothstep(-.27,.27,edge+.44*(f-.5)+.47*(n-.5)));
   if(r<51.)c=mix(c,vec3(.95,.91,.82),(1.-smoothstep(40.,51.,r+n*3.))*smoothstep(1.6,4.,abs(b-187.)));
   if(r<42.&&a< -65.)c=mix(c,vec3(.95,.91,.82),1.-smoothstep(35.,41.,r));
   c*=.93+.09*n;
   if(abs(a)<4.&&abs(b-90.)<10.)c*=.84;
  }else if(M>1.5&&M<2.5){
   vec2 flow=vec2(a-clock*.86,b);
   float ripple=noise(flow*vec2(.56,5.));
   float foam=smoothstep(.64,.89,ripple);
   float rapid=smoothstep(-25.,-23.,a)*(1.-smoothstep(-17.,-15.,a))*step(80.,b)*step(b,100.);
   c=mix(vec3(.065,.49,.59),vec3(.24,.76,.72),noise(flow*.36));
   c=mix(c,vec3(.89,1.,.99),foam*.28+rapid*.78*smoothstep(.42,.85,ripple));
   if(abs(a-.7)<2.78&&abs(b-90.)<9.)c*=.69;
  }else if(M>2.5&&M<3.5){
   c=mix(c,vec3(.54,.65,.79),.12+.1*noise(p*1.6));
   if(P.z< -1.6&&distance(p,vec2(-109.8,189.7))<1.75)c=mix(c,vec3(.4,.55,.68),.34);
  }else if(M>3.5&&M<4.5){
   vec2 q=gl_FragCoord.xy;
   if(distance(q,focus.xy)<focus.z&&gl_FragCoord.z<.499&&mod(floor(q.x)+floor(q.y)*2.,4.)>0.)discard;
  }

  if(M>7.5)c=texture2D(place21,(P.xy-origin)*36./vec2(2560.,2048.)).rgb;
  else if(M>6.5){
   float gravel=noise(p*4.);
   c*=.81+.16*gravel+.17*noise(p*.7);
   if(gravel>.82)c+=.09;
  }
  else if(M>5.5)c*=.76+.22*noise(p*.36)+.18*noise(p*2.7);
  if(fog.z>0.)c=mix(c,vec3(.87,.92,.9),smoothstep(fog.x,fog.x+18.,b*fog.y));
  gl_FragColor=vec4(c,1.);
 }`
 function renderer(screen){
  const gl=screen.getContext('webgl',{alpha:false,antialias:true})
  if(!gl)throw Error('WebGL indisponible')
  const program=gl.createProgram()
  for(const [type,src] of [[gl.VERTEX_SHADER,vertex],[gl.FRAGMENT_SHADER,fragment]]){
   const shader=gl.createShader(type)
   gl.shaderSource(shader,src);gl.compileShader(shader)
   if(!gl.getShaderParameter(shader,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(shader))
   gl.attachShader(program,shader)
  }
  gl.linkProgram(program)
  if(!gl.getProgramParameter(program,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(program))
  gl.useProgram(program);gl.enable(gl.DEPTH_TEST)
  const uniform=name=>gl.getUniformLocation(program,name)
  const lineY=uniform('lineY'),eye=uniform('eye'),axes=uniform('axes'),scale=uniform('scale'),clock=uniform('clock'),focus=uniform('focus')
  gl.bindTexture(gl.TEXTURE_2D,gl.createTexture())
  if(place)gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,place)
  else gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,1,1,0,gl.RGBA,gl.UNSIGNED_BYTE,new Uint8Array(4))
  for(const key of [gl.TEXTURE_WRAP_S,gl.TEXTURE_WRAP_T])gl.texParameteri(gl.TEXTURE_2D,key,gl.CLAMP_TO_EDGE)
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR)
  gl.uniform2f(uniform('origin'),...(country?.origin()||[0,0]))
  const limit=zone==='mer'?329:country?.route.at(-91)?.[1]+(zone==='sud'?19:6)
  gl.uniform3f(uniform('fog'),limit||0,zone==='mer'?-1:1,extended?1:0)
  const buf=gl.createBuffer()
  gl.bindBuffer(gl.ARRAY_BUFFER,buf)
  let length=0
  for(const t of tiles.values()){
   t.first=length/7;t.count=t.data.length/7;length+=t.data.length
  }
  const vertices=new Float32Array(length)
  for(const t of tiles.values()){vertices.set(t.data,t.first*7);delete t.data}
  gl.bufferData(gl.ARRAY_BUFFER,vertices,gl.STATIC_DRAW)
  for(const [key,n,off] of [['pos',3,0],['col',3,12],['mat',1,24]]){
   const attr=gl.getAttribLocation(program,key)
   gl.enableVertexAttribArray(attr);gl.vertexAttribPointer(attr,n,gl.FLOAT,false,28,off)
  }
  return ()=>{
   if(screen.width!==W||screen.height!==H){screen.width=W;screen.height=H;gl.viewport(0,0,W,H)}
   gl.clearColor(.39,.7,.76,1);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT)
   gl.uniform1f(lineY,1-2*anchor);gl.uniform3f(eye,x,y,height(x,y));gl.uniform4f(axes,ca,sa,sp,cp)
   gl.uniform2f(scale,2*k/W,2*k/H);gl.uniform1f(clock,time)
   gl.uniform3f(focus,W/2,H*(1-anchor)+.7*k,2.2*k)
   for(const t of tiles.values()){
    const u=t.a-x,v=t.b-y
    if(t.house&&u*u+v*v>48*48)continue
    if(abs(ca*u-sa*v)>W/(2*k)+(t.wide?85:16)||abs((sa*u+ca*v)*sp)>H/k+(t.wide?85:16)*sp+23)continue
    gl.drawArrays(gl.TRIANGLES,t.first,t.count)
   }
  }
 }
 let paint,friend,trail=[],racing=false,finish=false,runner=0,prior,notice
 function initWorld(o){
  open=o.cleared;zone=o.zone||'sud';extended=!!(open&&o.extended);place=o.place
  if(!extended)zone='sud'
  if(zone==='sud')build()
  if(extended){
   country=paysEau(zone,{box,tri,quad,ring,cottage,rnd,field})
   country.restore(o.state)
  }
  paint=renderer(document.getElementById('terrain'))
  target=o.code==='libre'?start:entry
  x=0;y=4;yaw=0
  if(zone==='mer'){target=null;y=0;yaw=pi}
  else if(zone!=='sud')target=[0,1]
  if(o.state&&walkable(o.state.x,o.state.y)){
   x=o.state.x;y=o.state.y;yaw=o.state.yaw
   angle=o.state.angle;setTilt(o.state.tilt??tilt0);zoom=o.state.zoom
  }
  if(o.mate){
   friend=new Image();friend.src=o.female?'../art/gars-212.webp':'../art/fille-212.webp'
   finish=open||o.state?.finished||y>=81;runner=o.state?.runner??y
   racing=!finish
  }
 }
 function tip(s){
  clearTimeout(notice);msg.textContent=s;msg.hidden=false
  notice=setTimeout(()=>msg.hidden=true,1900)
 }
 function tick(dt){
  if(friend&&racing){
   if(motion>.1||runner>2)runner=min(81,runner+4.55*dt)
   if(y>=81){finish=true;racing=false;tip(runner>=81?'Ton binôme est arrivé en premier !':'Tu as gagné la course !')}
  }
  if(extended){
   const label=country.status()
   if(label&&label!==lastNotice)tip(label)
   lastNotice=label
   if(zone==='mer'){
    const act=country.action()
    if(act!==lastAction){options.waterAction(act);lastAction=act}
    options.save({zone,x,y,yaw,angle,tilt,zoom,...country.state()})
    return
   }
  }
  if(!extended&&!prior&&y>166&&abs(x-road(y))<4)tip('La route du fort est fermée.')
  prior=y>165&&abs(x-road(y))<5
  const at=hypot(target[0]-x,target[1]-y)<(active ? .16 : 1.75)
  const doorway=y<2.8
  if(at!==near||exit!==doorway){
   near=at;exit=doorway
   if(near&&active){active=null;sprint=false}
   report()
  }
  options.save({zone,x,y,yaw,angle,tilt,zoom,runner,finished:finish})
 }
 function drawMate(){
  if(!friend||!friend.naturalWidth)return
  let a,b
  if(racing){a=road(runner)+1.16;b=runner}
  else{
   const last=trail.at(-1)
   if(!last||hypot(x-last[0],y-last[1])>.13)trail.push([x,y])
   if(trail.length>13)trail.shift()
   ;[a,b]=trail[0]
   if(hypot(a-x,b-y)<.9&&walkable(a+1.15,b))a+=1.15
  }
  const [u,v]=project(a,b,height(a,b)),h=k*1.6,w=h*friend.width/friend.height
  G.beginPath();G.ellipse(u,v,.42*k,.15*k,0,0,tau);G.fillStyle='#18244455';G.fill()
  G.drawImage(friend,u-w/2,v-h-(racing&&runner<81||!racing&&motion ? .05*k*abs(sin(time*10)):0),w,h)
 }
 return {board:()=>country?.board(),sail:()=>country?.sails(),get sailing(){return country?.sailing},initWorld,walkable,height,route,tick,hamletSign,drawMate,paint:()=>paint()}
})()
function free(a,b){return south.walkable(a,b)}
function heightAt(a,b){return south.height(a,b)}
function project(a,b,h=0){return [ox+k*(ca*a-sa*b),oy+k*((sa*a+ca*b)*sp-h*cp)]}
function init(screen,im,make){
 canvas=screen;G=canvas.getContext('2d');hero=makeActor(make,im)
}
function update(dt){
 const u=(stick?.u||0)+Number(keys.has('ArrowRight'))-Number(keys.has('ArrowLeft'))
 const v=(stick?.v||0)+Number(keys.has('ArrowDown'))-Number(keys.has('ArrowUp'))
 const c=Math.cos(angle),s=Math.sin(angle)
 if(south.sailing){
  time+=dt
  const dx=c*u+s*v,dy=c*v-s*u,p=Math.min(1,Math.hypot(dx,dy))
  if(p>.08){
   const turn=Math.atan2(dx,dy)-yaw
   yaw+=Math.atan2(Math.sin(turn),Math.cos(turn))*Math.min(1,dt*9)
   travel(dx*dt*7/Math.max(1,Math.hypot(dx,dy)),dy*dt*7/Math.max(1,Math.hypot(dx,dy)),true)
  }
 }else stepGame(dt,c*u+s*v,c*v-s*u)
}
function draw(){
 W=canvas.width;H=canvas.height;k=H*.12/1.68*zoom*recul
 sa=Math.sin(angle);ca=Math.cos(angle);sp=Math.sin(pitch);cp=Math.cos(pitch)
 ox=W/2-k*(ca*x-sa*y);oy=H*anchor-k*((sa*x+ca*y)*sp-heightAt(x,y)*cp)
 south.paint();G.clearRect(0,0,W,H);south.hamletSign();south.drawMate()
 if(!south.sail()){
 const u=W/2,v=H*anchor
 G.beginPath();G.ellipse(u,v,.44*k,k*.17,0,0,Math.PI*2);G.fillStyle='#28201862';G.fill()
 cost=hero(G,u,v,k*1.68,yaw-angle,step,motion,time)
 }
 if(stick){
  const s=W/canvas.clientWidth
  G.save();G.scale(s,s);G.lineWidth=1.5;G.strokeStyle='#fff9';G.fillStyle='#fffc'
  G.beginPath();G.arc(stick.x,stick.y,40,0,Math.PI*2);G.stroke()
  G.beginPath();G.arc(stick.x+stick.u*40,stick.y+stick.v*40,12,0,Math.PI*2);G.fill();G.restore()
 }
}
