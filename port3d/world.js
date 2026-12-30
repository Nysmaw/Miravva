let x=6,y=8,time=0,step=0,angle=.07,pitch=.67,zoom=1,overview=0
// Hauteur du héros à l'écran : plus elle est basse, plus on voit haut.
let anchor=.622,recul=1
let W,H,k,ca,sa,sp,cp,ox,oy,hero,G,tex,canvas
const blocks=[{x:10,z:-3.65,w:2.5,d:2.5,h:4.85},{x:15,z:-3.65,w:2.5,d:3.2,h:6.53},{x:20,z:-3.65,w:2.5,d:2.5,h:4.85}]
// Plan en mètres. Même courbe échantillonnée pour le rendu et la navigation.
function curve(str,loop=false){
 const p=str.split(' ').map(s=>s.split(',').map(Number)),n=p.length,out=[]
 const get=i=>p[loop?(i+n)%n:Math.max(0,Math.min(n-1,i))]
 for(let i=0;i<n-!loop;i++){
  const a=get(i-1),b=p[i],c=get(i+1),d=get(i+2)
  for(let j=0;j<8;j++){
   const t=j/8
   out.push(b.map((v,l)=>v+t*((c[l]-a[l])*(1-t)**2-(d[l]-v)*t*(1-t))*.5+(c[l]-v)*t*t*(3-2*t)))
  }
 }
 out.push(loop?p[0]:p[n-1])
 return out
}
const islands=[
'-35.3,-27.3 -38.7,-23.9 -47.8,-6.3 -47.2,-1.8 -43.5,6.2 -41.7,19 -39.6,22.6 -33.5,25.1 -21,24.4 7.4,29.7 23.2,24.8 29.3,19.4 34.8,10.1 35.7,3.1 31.7,-17.4 23.5,-31.4 17.2,-32.5 -3.5,-26.2 -18.6,-29 -31,-28.8',
'-88.4,-61.2 -95.3,-55.7 -99.7,-45.6 -107.2,-36.3 -113.3,-21.6 -112.9,-17.8 -92.1,-13 -75.7,-20.1 -65.6,-21 -55.3,-19.6 -47.5,-22.9 -40.5,-32.3 -39.2,-37.6 -45.2,-47.2 -45.5,-56.8 -52.6,-68.2 -55.9,-70 -60.4,-69.9 -79.1,-65.9',
'47.1,-64.4 42.9,-52.9 38.2,-44.8 37.1,-36.6 38.3,-27.8 43.6,-17.1 45.6,-7.9 47.9,-4.1 53.7,-0.7 62.1,0.5 72.8,-0.9 86.7,-0.4 102.6,-3.5 107,-5.7 109.5,-11.6 106.4,-27.8 100,-38.8 95.6,-41.3 88.4,-43.2 85.8,-45.5 85.1,-48.5 86.6,-56.2 83.7,-61 74.8,-66.6 69.7,-68.1 53.4,-68 49.8,-66.9',
'-112.5,5.9 -116.9,15.6 -124,24.7 -127,40.5 -123.7,51.6 -124.1,61.4 -123.1,65.6 -114.3,75.8 -108.2,79.6 -95.4,71 -78.2,62.5 -68.1,53.4 -59.5,43 -51.9,30.8 -50.3,16.1 -52.7,6.1 -55.1,1.2 -71.6,-8.7 -76.7,-8.3 -106.7,2.2',
'-101.8,82 -102.4,84.3 -98.4,91.3 -87.3,98.8 -76.8,113.1 -32.9,99.4 -19.7,92.2 -7.4,82.4 -6.4,68.2 -3.1,51.9 -4.3,37.2 -6.1,36.1 -13.9,38.7 -28.7,38.2 -47.6,34.9 -57.1,48.9 -70.8,63.7',
'-70.2,117.1 -71.5,118.6 -70.9,120.3 -60.3,125.6 -50.8,135.4 -24.5,140.8 -12.2,145.7 -3.3,143.9 9.9,144.6 25.1,142.2 34.4,133.8 46,129.3 52.4,123.2 51.5,121.5 44,117.4 24.4,109.2 11.4,102.3 -4.9,88.5 -19.1,98.3 -32,105',
'-1.7,82.2 6.1,91.4 14.3,97.6 58.3,118.9 67.5,112 79.4,108.8 97.4,91.4 96.3,89.4 74.6,79.2 65.2,72.1 49.4,55.4 33.2,33.4 26.6,37.1 13.3,39.2 9.2,39.1 3.9,37.1 2,37.8 2.3,52.4 -1,68.9',
'39.2,27.5 38.4,30.1 49.2,46.3 70.9,69.9 79.7,75.7 103.1,86.6 107.5,84.1 109.7,79.2 110.3,68.2 122.4,45 121.8,34.5 123,24.3 121.7,20.5 118.7,17 109.9,11.8 98.9,10.3 90.1,7.1 86.3,7 75.8,9.7 64.5,8.7 49.1,13.2 46.1,16.6 43.7,23.9'
].map(s=>curve(s,true))
const terrace=curve('54.8,-54 52.2,-48.3 49.8,-33.1 51.3,-26.4 54.7,-21.1 61.2,-16.9 77.2,-14.9 82.7,-15.3 87.6,-18.1 92.2,-24 93.7,-29.3 85.2,-49.4 75.4,-56.7 69.7,-59 60.5,-57.5',true)
const streets=[
'-122.9,26.5 -106.8,23.3 -85.7,17.1 -63.1,15.7 -32.4,10.7 0,0',
'0,0 25.9,9.5 51.8,20.1 79.3,25.2 116.5,24.1',
'0,0 6.5,28.1 10.5,47.6 13.4,71.8 6.5,92.8 0.8,110.6 -2.4,128.4 -3.7,153',
'0,0 25.9,-12.3 50.1,-26 69.6,-29',
'-83.3,16.8 -79.3,33 -64.7,50 -42.1,63.1 -16.2,70.5 13.7,72.8 35.6,69.9 59.8,57.6 75.2,42.7 79.3,24.9 76.8,-1 71.2,-20.4 69.6,-29',
'-83.8,-33.3 -83.8,-7.4 -83.3,16.8','0,0 -2.3,-26','-35.6,-22.8 -21,-24.9 -2.3,-24.9 14.6,-27.7'
].map(s=>curve(s))
const jetties=[curve('-69.2,-63.7 -71.2,-78.6 -63.1,-94.8 -45.3,-102.6 -23.1,-102.9'),curve('63.1,-64.9 64.4,-78.6 56.6,-94.8 38.8,-102.1 16,-102.9')]
const gates=[[-126,27],[119,24.1],[-3.7,153.5]]
const decks=[
 [-53.1,14.5,-40.2,12.4],[6.2,27.1,9.5,41.6],[30,-14.5,43.6,-22.8],[7.6,89.6,4,100.1],
 [-154.6,32.7,-122,26.4],[116.3,24.4,146.5,21.4],[-3.7,138,-3.7,163.4],
 [-67,48.2,-58.5,54.6],[-9.4,71.6,1.3,72.5],[52.1,62.5,61.2,56.7],[78.7,11.9,76.5,-3.4],[31,11.7,48,19],[-83.8,-19.2,-83.7,-2.4],
 ...[-21.7,-4.5,12.6].map(a=>[a,-24,a,-53]),[45,-23.8,52.5,-26.8],[73.9,-8,72.3,-16.5]
].map(([a,b,c,d],i)=>{
 const l=Math.hypot(c-a,d-b),u=(c-a)/l,v=(d-b)/l
 return {a,b,c,d,l,u,v,i,w:i<7||i>=16?3.5:i<13?2.5:1.5,
  along:(p,q)=>(p-a)*u+(q-b)*v,side:(p,q)=>(q-b)*u-(p-a)*v,
  rise:t=>i>=16?3*t:i>=13?.06*Math.min(1,t*12):(i<7?1.05:.17)*Math.sin(Math.PI*t)}
})
const buildings=[
 ['lou',-15.75,20.5,3.4,1.85,1],
 ['council',-29.4,-6.5,8.7,5.9,2],['academy',69.6,-37.9,15,6.4,2],['market',100,50,6.2,4.4,1.5],
 ['house',-95,6,5.25,3.5,1.4],['house',-75.7,-47.6,6.75,4.5,1.8],['house',-19.4,118.7,6.75,4.5,1.8],
 ['house',-39.5,80.6,3.75,2.5,1],['house',32,54,3.75,2.5,1]
].map(([type,a,b,w,d,s])=>({type,a,b,w,d,s,z:type==='academy'?3:0}))
// Masque décimétrique compact. 0 obstacle, 1 terre, 2 terrasse, 3+ ouvrages.
const stride=3201,mask=new Uint8Array(stride*2401)
const cell=(p,q)=>(q+800)*stride+p+1600
function raster(points,code){
 const rows=[]
 for(let i=1;i<points.length;i++){
  const [a,b]=points[i-1],[c,d]=points[i]
  for(let j=Math.ceil(10*Math.min(b,d));j<10*Math.max(b,d);j++){
   const row=rows[j+800]??=[]
   row.push(Math.ceil(10*(a+(c-a)*(j/10-b)/(d-b))))
  }
 }
 rows.forEach((xs,j)=>{
  xs.sort((a,b)=>a-b)
  for(let i=0;i<xs.length;i+=2)mask.fill(code,cell(xs[i],j-800),cell(xs[i+1],j-800))
 })
 for(let i=1;i<points.length;i++){
  const [a,b]=points[i-1],[c,d]=points[i],n=Math.ceil(25*Math.hypot(c-a,d-b))
  for(let j=0;j<=n;j++){
   const u=10*(a+(c-a)*j/n),v=10*(b+(d-b)*j/n)
   for(let q=Math.ceil(v-5);q<=v+5;q++){
    const r=Math.sqrt(25-(q-v)**2)
    mask.fill(0,cell(Math.ceil(u-r),q),cell(Math.floor(u+r)+1,q))
   }
  }
 }
}
function bake(){
 for(const p of islands)raster(p,1)
 raster(terrace,2)
 for(const t of decks){
  const {a,b,c,d,w,l,i}=t
  for(let p=Math.floor((Math.min(a,c)-4)*10);p<=(Math.max(a,c)+4)*10;p++)
   for(let q=Math.floor((Math.min(b,d)-4)*10);q<=(Math.max(b,d)+4)*10;q++){
    const along=t.along(p/10,q/10),side=Math.abs(t.side(p/10,q/10))
    if(along<0||along>l+.001||side>w)continue
    const gate=gates[i-4]
    const beyond=gate&&(along-t.along(...gate))*(i===4?-1:1)>-.46
    if(beyond||gate&&Math.abs(along-t.along(...gate))<.95&&side>2.05)mask[cell(p,q)]=0
    else if(side<=w-.45)mask[cell(p,q)]=3+i
    else if(along>.25&&along<l-.25)mask[cell(p,q)]=0
   }
 }
 for(const {a,b,w,d,type} of [...buildings,{a:0,b:0,w:3.4,d:3.4}]){
  for(let p=Math.floor((a-w-.36)*10);p<=(a+w+.36)*10;p++)
   for(let q=Math.floor((b-d-.36)*10);q<=(b+d+(type==='market'?1.42:.36))*10;q++)
    if(type||p*p+q*q<=1156)mask[cell(p,q)]=0
 }
}
bake()
function surface(a,b){
 if(!Number.isFinite(a)||!Number.isFinite(b)||a< -130||a>125||b< -72||b>154)return 0
 return mask[cell(Math.round(a*10),Math.round(b*10))]
}
function free(a,b){return !!surface(a,b)}
function heightAt(a,b){
 const s=surface(a,b)
 if(s<3)return s===2?3:0
 const t=decks[s-3]
 return t.rise(Math.min(1,Math.max(0,t.along(a,b)/t.l)))
}
// Calcaire de Port-Écume. Deux motifs générés une seule fois par scène.
const limestone={
 road:['#ecdaba','#f0dfc1','#e6d3b4','#eadac2','#e1cfae','#f3e5cd','#e5d7c3'],
 ground:['#ceb998','#d9c6a9','#c9b698','#dfceb1','#d2bfa5'],
 joint:'#ad9c84',trim:'#947855',band:'#f9edce',inlay:'#418285'
}
function limestoneTiles(make){
 let state=481,rand=()=>((state=Math.imul(state,1664525)+1013904223>>>0)/4294967296)
 function paving(main){
  const n=512,cv=make(n,n),g=cv.getContext('2d'),colors=main?limestone.road:limestone.ground
  g.fillStyle=limestone.joint;g.fillRect(0,0,n,n)
  function poly(p,c,t){
   g.beginPath();for(const [x,y] of p)g.lineTo(x,y)
   if(t){g.strokeStyle=c;g.lineWidth=t;g.stroke()}else{g.fillStyle=c;g.fill()}
  }
  function block(p){
   const color=colors[Math.floor(rand()*colors.length)],wear=rand(),moss=rand()
   const cx=p.reduce((s,v)=>s+v[0],0)/p.length,cy=p.reduce((s,v)=>s+v[1],0)/p.length
   const outline=[]
   for(let j=0;j<p.length;j++){
    const [x,y]=p[j]
    for(const dir of [-1,1]){
     const [a,b]=p[(j+dir+p.length)%p.length],d=(.65+rand()*1.5)/Math.hypot(a-x,b-y)
     outline.push([x+(a-x)*d+(cx-x)*.038,y+(b-y)*d+(cy-y)*.06])
    }
   }
   for(const dx of cx<50?[0,n]:cx>n-50?[0,-n]:[0])for(const dy of cy<50?[0,n]:cy>n-50?[0,-n]:[0]){
    g.save();g.translate(dx,dy)
    poly(outline,color)
    poly(outline.slice(0,4),'#ffffef99',.95)
    poly(outline.slice(4,8),'#60482e33',.9)
    if(wear<.15)poly([outline[1],[outline[1][0]+2,outline[1][1]+2.4],[outline[1][0]+4,outline[1][1]]],'#70675048')
    if(moss<(main ? .012 : .057))poly(outline.slice(5,7),'#74763788',1.45)
    g.restore()
   }
  }

  const rows=main?28:34,h=n/rows
  for(let j=0;j<rows;j++){
   const count=Math.floor(14+rand()*6)+(main?0:4),w=n/count
   const offset=(j%2)*w*.47
   let left=offset
   for(let i=1;i<=count;i++){
    const right=offset+i*w+(i===count?0:(rand()-.5)*w*.36),y=j*h
    block([[left,y],[right,y],[right,y+h],[left,y+h]])
    left=right
   }
  }
  for(let i=0;i<15000;i++){
   g.fillStyle=rand()<.5?'#5c44231c':'#ffffff33';g.fillRect(rand()*n,rand()*n,rand()*2.9,.8)
  }
  return G.createPattern(cv,'repeat')
 }
 return {road:paving(true),ground:paving(false)}
}
// Même état aléatoire qu’au Build 377 avant la génération de la mer et des façades.
let seed=3623893628
function rnd(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}
function textures(make){
 function paint(w,h,fn){
  const c=make(w,h),g=c.getContext('2d')
  function rect(x,y,w,h,col){g.fillStyle=col;g.fillRect(x,y,w,h)}
  function grad(y,h,a,b){let d=g.createLinearGradient(0,y,0,y+h);d.addColorStop(0,a);d.addColorStop(1,b);return d}
  function path(points,col,width){
   g.beginPath();points.forEach(([a,b],i)=>i?g.lineTo(a,b):g.moveTo(a,b))
   if(width){g.lineJoin='round';g.lineCap='round';g.strokeStyle=col;g.lineWidth=width;g.stroke()}else{g.fillStyle=col;g.fill()}
  }
  function dot(x,y,r,col){g.fillStyle=col;g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fill()}
  fn(g,rect,grad,path,dot)
  for(let i=0;i<w*h*.035;i++)rect(rnd()*w,rnd()*h,1+rnd()*3,1,rnd()<.5?'#ffedbc2a':'#3e2d3720')
  return c
 }
 const {ground,road}=limestoneTiles(make)
 const sea=G.createPattern(paint(256,256,(g,r,d,p)=>{
  r(0,0,256,256,'#168eaa')
  for(let j=0;j<16;j++)for(let i=-1;i<8;i++){
   const u=rnd()*244,v=rnd()*250
   p([[u,v],[u+5,v-2],[u+11,v]],i%2===0?'#68e0db77':'#00597e55',1.3)
  }
 }),'repeat')
 const clock=paint(320,320,(g,r,d,p,o)=>{
  r(0,0,320,320,'#e28d78')
  for(let a of [0,295])r(a,0,25,320,'#ffe5bc')
  for(let [radius,color] of [[132,'#733928'],[126,'#fdb64f'],[114,'#184468'],[108,'#fff1cc']])o(160,160,radius,color)
  for(let i=0;i<12;i++){let t=i*Math.PI/6;o(160+91*Math.sin(t),160-91*Math.cos(t),7,'#764633')}
  p([[110,118],[160,160],[220,105]],'#23354d',12);o(160,160,12,'#d89238')
  for(let a of [0,302])r(0,a,320,18,'#ffdc97')
 })
 const stalls=paint(600,288,(g,r,d,p,o)=>{
  r(0,0,600,288,'#673c32')
  for(let j=0;j<3;j++){
   let a=200*j
   r(a+12,0,176,278,d(0,288,'#52303a','#b97846'))
   r(a,0,24,288,'#ffe6b7');r(a,0,5,288,'#b67952')
   for(let q=0;q<7;q++){r(a+28+q*24,130,21,89,'#8e4a23')}
   for(let i=0;i<82;i++)o(a+35+rnd()*139,161+rnd()*33,7,['#e85b33','#8ec44d','#ffbf44'][j])
   r(a+20,186,170,15,'#ffcf70');r(a+20,199,170,8,'#5d3523')
  }
  r(577,0,23,288,'#ffe6b7');r(0,0,600,28,'#ffebca')
 })
 const cloth=paint(600,140,(g,r,d,p,o)=>{
  for(let i=0;i<30;i++)r(i*20,0,20,140,i%2?'#fff5cd':i<10||i>=20?'#dd4938':'#119e9c')
  r(0,130,600,10,'#763b3244')
 })
 const glass=paint(440,200,(g,r,d,p,o)=>{
  r(0,0,440,200,d(0,200,'#4298b8','#bfe6dc'))
  for(let i=0;i<4;i++)r(0,64*i,440,8,'#ffd991')
  for(let i=0;i<7;i++)r(72*i,0,8,200,'#fff0ba')
 })
 function wall(side,front){
  const w=side?500:750,h=side?530:325,top=h-325
  return paint(w,h,(g,r,d,p,o)=>{
   if(side){g.beginPath();g.moveTo(0,205);g.lineTo(250,0);g.lineTo(500,205);g.lineTo(500,h);g.lineTo(0,h);g.closePath();g.clip()}
   r(0,0,w,h,d(top,325,'#d3a075','#fff2ce'))
   r(0,top,w,35,d(top,35,'#7441339c','#74383300'))
   for(let row=0;row<2;row++)for(let i=-1;i<w/60;i++){
    let a=i*60+row*30,v=h-48+row*24
    r(a,v,60,24,'#866250');r(a+2,v+2,57,20,rnd()<.5?'#b99978':'#c6a889');r(a+3,v+2,55,3,'#e3c899')
   }
   function beam(a,b,c,e,n){p([[a,b],[c,e]],'#482a25',n+4);p([[a,b],[c,e]],'#8e4d2a',n);p([[a-2,b-2],[c-2,e-2]],'#cd8350',n*.2)}
   for(let a of [9,w-9]){beam(a,top,a,h-48,17);beam(a,top+95,a+(a===9?85:-85),top+9,12)}
   beam(0,top+8,w,top+8,15)
   if(side){
    beam(0,205,250,0,16);beam(250,0,500,205,16)
    for(let [rad,col] of [[47,'#743c23'],[40,'#eba753'],[34,'#233d4b'],[28,'#60aabb']])o(250,123,rad,col)
    beam(250,92,250,154,5);beam(219,123,281,123,5)
   }
   function arch(cx,bottom,width,height,col){
    g.beginPath();g.moveTo(cx-width/2,bottom);g.arc(cx,bottom-height+width/2,width/2,Math.PI,2*Math.PI);g.lineTo(cx+width/2,bottom);g.closePath();g.fillStyle=col;g.fill()
   }
   function windowPane(a){
    let b=h-103
    for(let s of [-1,1]){
     let start=a+s*73-18
     r(start,b-106,36,103,'#163d59');r(start+3,b-102,30,95,'#357599')
     for(let j=0;j<7;j++)r(start+4,b-98+j*13,28,3,'#67acbb')
    }
    arch(a,b,110,153,'#f8e6bf');arch(a,b,98,147,'#683a27');arch(a,b-6,80,130,d(b-138,124,'#1c344b','#78bac9'))
    r(a-4,b-134,8,131,'#8e552c');r(a-40,b-85,80,8,'#9b6031')
    r(a-61,b,122,16,'#7a452a');r(a-65,b-3,130,9,'#ffd392')
    p([[a+13,b-100],[a+28,b-116]],'#fff9cd99',4)
   }
   for(let a of side?[135,365]:[144,606])windowPane(a)
   if(front){
    arch(375,h,174,263,'#edc68d');arch(375,h,154,255,'#60341f')
    arch(375,h,130,242,d(98,205,'#d28a43','#995028'))
    for(let i=-3;i<=3;i++)r(374+i*17,153,3,170,'#71391b')
    arch(375,146,111,53,'#284955');r(310,145,130,10,'#542f1d')
    for(let v of [180,286]){r(313,v,48,8,'#472e25');o(359,v+4,6,'#492d24')}
    o(413,228,12,'#603520');o(413,226,8,'#ffd164');o(411,223,3,'#fff6b8')
    r(285,h-11,180,11,'#e9c390')
   }else if(!side)windowPane(375)
  })
 }
 const roof=paint(824,378,(g,r,d,p,o)=>{
  r(0,0,824,378,'#112947')
  for(let j=8;j>=0;j--)for(let i=-1;i<21;i++){
   let a=i*42+(j%2)*21,v=j*39
   let c=['#2263a7','#2264b7','#367dbf','#2b73af','#327ac3'][rnd()*5|0]
   p([[a,v],[a+41,v],[a+41,v+44],[a+35,v+50],[a+6,v+50],[a,v+44]],'#102c59')
   p([[a+2,v],[a+39,v],[a+39,v+42],[a+34,v+47],[a+7,v+47],[a+2,v+42]],d(v,46,'#133c70',c))
   p([[a+4,v+40],[a+8,v+45],[a+33,v+45]],'#7cc5ed',2)
   r(a+3,v+5,3,35,'#71bff58c')
  }
  r(0,0,824,19,d(0,19,'#9ae3ff','#1d4e92'))
  for(let a=0;a<824;a+=58)r(a,0,2,18,'#113969')
  for(let a of [0,810])r(a,0,14,378,'#18395d')
  r(0,365,824,13,'#0e284c');r(0,362,824,3,'#66b4e2')
 })
 function gallery(entry=false){
  return paint(500,500,(g,r,d,p,o)=>{
   r(0,0,500,500,d(0,500,'#de856f','#ffe4c5'))
   function band(y,h){r(0,y,500,h,d(y,h,'#fff2dc','#b57954'));r(0,y+h,500,4,'#814837')}
   function arch(x,y,w,h,fill){
    g.beginPath();g.moveTo(x-w/2,y);g.arc(x,y-h+w/2,w/2,Math.PI,2*Math.PI);g.lineTo(x+w/2,y);g.closePath();g.fillStyle=fill;g.fill()
   }
   band(0,23);band(181,16);band(467,29)
   for(let i=0;i<5;i++){
    let a=50+100*i
    arch(a,164,77,122,'#fff3da');arch(a,159,68,111,'#a9623b');arch(a,155,56,100,d(50,103,'#172950','#61b6d6'))
    r(a-3,60,6,98,'#ffc77a');r(a-27,99,54,5,'#ffc77a');r(a-40,158,80,7,'#ad6843')
   }
   function column(a){
    r(a-13,299,26,171,'#7c4638');r(a-10,307,20,163,'#d7986e');r(a-7,309,11,156,'#fff1c8')
    for(let b of [299,456]){r(a-19,b,38,16,'#a25a39');r(a-18,b,36,9,'#ffdea7')}
   }
   for(let i=0;i<3;i++){
    let a=90+160*i
    arch(a,467,160,254,'#a9664a');arch(a,467,153,250,'#fff1d2')
    arch(a,467,137,239,'#a66a4e');arch(a,467,125,231,d(236,230,'#331c2a','#ab6440'))
    arch(a,467,82,192,d(275,192,'#263554','#30678b'))
    r(a-3,280,6,187,'#f5c074');r(a-40,331,80,5,'#f4c27a')
    o(a,222,7,'#ce8842')
   }
   for(let a of [10,170,330,490])column(a)
   if(entry){
    arch(250,500,262,347,'#84472e');arch(250,500,250,341,'#ffe7ba')
    arch(250,500,218,320,'#ae6944');arch(250,500,204,310,'#482429')
    arch(250,500,163,285,d(225,264,'#a9582f','#662c22'))
    for(let a=183;a<330;a+=16)r(a,302,3,198,'#552824')
    r(246,227,8,273,'#4e231b')
    for(let a of [233,267])o(a,389,8,'#ffc462')
    for(let a of [132,368])column(a)
    for(let i=0;i<3;i++){r(125-i*14,466+i*12,250+i*28,12,'#b17f65');r(125-i*14,466+i*12,250+i*28,7,'#ffe4b2')}
    p([[87,179],[250,50],[413,179]],'#814429');p([[105,173],[250,64],[395,173]],'#fff0d1')
    o(250,130,35,'#c68539');o(250,130,29,'#164d89')
    p([[250,106],[258,130],[274,139],[256,140],[250,154],[244,140],[226,139],[242,130]],'#ffdd83')
   }
  })
 }
 // L'atelier est dessiné une seule fois à l'initialisation, sans modifier
 // le générateur aléatoire du décor des autres quartiers.
 function atelier(tour,devant){
  const c=make(384,tour?570:384),g=c.getContext('2d')
  const rect=(x,y,w,h,col)=>{g.fillStyle=col;g.fillRect(x,y,w,h)}
  const rond=(x,y,r,col)=>{g.fillStyle=col;g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fill()}
  const or='#ffbc4a',bois='#a3542e',bleu='#153555',pierre='#d59356',creme='#ffebbd'
  const H=c.height
  rect(0,0,384,H,'#f8d59a')
  for(let i=0;i<2;i++){
   for(let j=0;j<H;j+=32)rect(i?359:0,j,25,30,creme)
   rect(0,H-30-i*30,384,28,pierre)
   for(let j=0;j<390;j+=59)rect(j+i*30,H-30-i*30,56,25,creme)
  }
  rect(0,0,384,27,bois);rect(0,28,384,9,or)
  if(tour&&devant){
   for(const [w,col] of [[112,pierre],[102,creme],[83,bois],[73,bleu]]){
    rond(192,298,w,col);rect(192-w,298,2*w,570-298,col)
   }
   for(let j=-2;j<=2;j++){
    const h=Math.sqrt(69**2-(j*26)**2)
    rect(181+j*26,308-h,21,h,'#4eafc5')
    rect(181+j*26,324,21,230,j%2?'#be6631':'#d78344')
   }
   for(const y of [318,370,504])rect(121,y,142,11,bois)
   for(const x of [167,216])rond(x,436,8,or)
   for(const x of [72,312]){
    rect(x-12,283,24,280,creme);rect(x-25,288,50,21,pierre)
    rect(x-20,505,40,65,pierre);rect(x-7,313,14,190,'#fff2cb')
   }
   for(const x of [37,347]){
    rect(x-19,495,38,53,bois);rect(x-25,490,50,12,pierre)
    for(let i=0;i<42;i++){
     const a=i*2.4,r=Math.sqrt(i)*4.5
     rond(x+Math.sin(a)*r,463+Math.cos(a)*r,9,['#355632','#55843a','#92ae3b','#ec4244','#dd2770'][i%5])
    }
   }
   rect(75,61,234,86,or);rect(82,68,220,72,bleu)
   g.font='bold 59px Georgia';g.textAlign='center';g.fillStyle=creme;g.fillText('L O U',192,124)
  }else if(!tour&&devant){
   rect(15,46,354,260,bois);rect(23,54,338,244,or);rect(29,60,326,232,bleu)
   rect(10,302,364,25,bois)
  }else{
   for(const y of tour?[138,371]:[160]){
    for(const x of [111,273]){
     for(const [w,col] of [[62,pierre],[55,creme],[46,bois],[40,'#28688c']]){
      rond(x,y,w,col);rect(x-w,y,w*2,113,col)
     }
     rect(x-4,y-42,8,155,bois);rect(x-43,y+8,86,8,bois)
     rect(x-62,y+103,124,20,bois)
     for(let j=0;j<29;j++)rond(x+52*Math.sin(j*2.7),y+90+10*Math.cos(j*2.3),9,['#468037','#c51d56','#ff8195','#67932d'][j%4])
    }
   }
  }
  return c
 }
 const lou={porte:atelier(true,true),tour:atelier(true,false),carte:atelier(false,true),aile:atelier(false,false)}
 const planLou=new Image()
 planLou.onload=()=>lou.carte.getContext('2d').drawImage(planLou,40,64,304,228)
 planLou.src='../godot/projet/ville/atlas.svg'
 return {lou,clock,glass,stalls,cloth,ground,road,sea,roof,front:wall(false,true),back:wall(false,false),side:wall(true,false),hall:gallery(),gate:gallery(true)}
}
function project(a,b,h=0){return [ox+k*(ca*a-sa*b),oy+k*((sa*a+ca*b)*sp-h*cp)]}
function face(img,a,b,d,shade=0){
 const A=project(...a),B=project(...b),D=project(...d)
 G.save();G.transform((B[0]-A[0])/img.width,(B[1]-A[1])/img.width,(D[0]-A[0])/img.height,(D[1]-A[1])/img.height,...A)
 G.drawImage(img,0,0)
 if(shade){G.fillStyle='rgba(29,36,64,'+shade+')';G.fillRect(0,0,img.width,img.height)}
 G.restore()
}
function shadow(pts,color){
 G.beginPath();pts.forEach(([a,b],i)=>G[i?'lineTo':'moveTo'](...project(a,b)));G.closePath();G.fillStyle=color;G.fill()
}
// La tour de Lou fait face à la rue ouest, au nord de son quai.
function atelierLou(){
 const L=tex.lou
 function mur(l,r,b,t,h,avant,cote){
  if(ca>=0)face(avant,[l,b,h],[r,b,h],[l,b,0])
  else face(cote,[r,t,h],[l,t,h],[r,t,0],.17)
  const X=sa>0?r:l,F=sa>0?b:t
  face(cote,[X,F,h],[X,b+t-F,h],[X,F,0],.14)
 }
 function galerie(){
  mur(-3.4,-.31,1.85,-1.21,3.55,L.carte,L.aile)
  face(tex.roof,[-3.63,-1.44,3.88],[-.1,-1.44,3.88],[-3.63,2.52,3.25])
  if(ca>0)poly([[-3.63,2.52,3.25],[-.1,2.52,3.25],[-.1,2.52,3.07],[-3.63,2.52,3.07]],'#ae6028','#ffc361')
 }
 function tour(){
  mur(-.3,3.4,1.85,-1.85,5.5,L.porte,L.tour)
  const a=1.55,V=[a,0,7.77]
  const pans=[[[-.7,2.25],[3.8,2.25],ca],[[3.8,2.25],[3.8,-2.25],sa],[[3.8,-2.25],[-.7,-2.25],-ca],[[-.7,-2.25],[-.7,2.25],-sa]]
  for(const [[l,m],[r,n],dot] of pans.sort((a,b)=>a[2]-b[2])){
   if(dot*cp+sp<0)continue
   const P=[l,m,5.46],Q=[r,n,5.46]
   G.save();G.beginPath();G.moveTo(...project(...P));G.lineTo(...project(...Q));G.lineTo(...project(...V));G.closePath();G.clip()
   face(tex.roof,[a+(l-r)/2,(m-n)/2,7.77],[a+(r-l)/2,(n-m)/2,7.77],P,m===n&&m>0?0:.14)
   G.restore();G.strokeStyle='#1d5794';G.lineWidth=k*.055;G.stroke()
  }
  // Armille, méridien et écliptique autour du globe turquoise.
  function trait(points,c,w){
   G.beginPath();points.forEach((v,i)=>G[i?'lineTo':'moveTo'](...project(...v)))
   G.strokeStyle=c;G.lineWidth=k*w;G.stroke()
  }
  trait([[a,0,7.72],[a,0,10.3]],'#be732c',.12)
  const [u,v]=project(a,0,9.12)
  const sphere=G.createRadialGradient(u-.15*k,v-.2*k,.01*k,u,v,.43*k)
  sphere.addColorStop(0,'#cdfafb');sphere.addColorStop(.5,'#21cbd3');sphere.addColorStop(1,'#0e577d')
  G.fillStyle=sphere;G.beginPath();G.arc(u,v,k*.43,0,2*Math.PI);G.fill()
  for(let j=0;j<3;j++){
   const arc=[]
   for(let i=0;i<=36;i++){
    const r=.97-.13*j,t=i*Math.PI/18,p=r*Math.cos(t),q=r*Math.sin(t)
    arc.push([a+(j===2?.56:1)*p,j===1?.89*q:j===2?-.83*p:0,9.12+(j===1?.45:1)*q])
   }
   trait(arc,'#804824',.095);trait(arc,'#ffd56a',.054)
  }
 }
 ca=-ca;sa=-sa
 try{
  if(sa>=0){galerie();tour()}else{tour();galerie()}
 }finally{ca=-ca;sa=-sa}
}
function house(){
 if(ca>=0)face(tex.front,[-3.75,.85,3.25],[3.75,.85,3.25],[-3.75,.85,0])
 else face(tex.back,[3.75,-4.15,3.25],[-3.75,-4.15,3.25],[3.75,-4.15,0],.17)
 let sign=sa>0?1:-1,A=3.75*sign,B=-1.65+sign*2.5
 face(tex.side,[A,B,5.3],[A,-3.3-B,5.3],[A,B,0])
 for(let s of [-Math.sign(ca||1),Math.sign(ca||1)]){
  if(sp*2.83+cp*ca*s*2.32<.001)continue
  face(tex.roof,[-4.12,-1.65,5.3],[4.12,-1.65,5.3],[-4.12,-1.65+s*2.83,2.98],s<0?.21:0)
 }
}
function poly(pts,color,edge){
 G.beginPath();pts.forEach((v,i)=>G[i?'lineTo':'moveTo'](...project(...v)));G.closePath()
 G.fillStyle=color;G.fill();G.strokeStyle=edge||color;G.lineWidth=.85;G.stroke()
}
function dome(){
 const rings=[[0,1.98],[.14,2.07],[.23,1.99],[.33,1.94],[.78,1.86],[1.23,1.63],[1.62,1.29],[1.95,.8],[2.12,.36],[2.21,.32],[2.29,.21],[2.52,.3],[2.72,.15],[3.22,.01]]
 const sides=32
 for(let j=1;j<rings.length;j++){
  const [v,r]=rings[j-1],[u,q]=rings[j]
  let panels=[]
  function at(t,h,b){return [15+Math.sin(t)*b,-3.65+Math.cos(t)*b,6.53+h]}
  for(let i=0;i<sides;i++){
   const t=i*Math.PI/16,n=t+Math.PI/16,mid=(t+n)/2
   if(Math.cos(mid-angle)*cp*(u-v)+sp*(r-q)<0)continue
   let f=(1+Math.cos(mid+.96))/2
   let color=j<=2||j>=9?'hsl(39,81%,'+(36+f*39)+'%)':'hsl(214,74%,'+(23+f*29+j*.68)+'%)'
   panels.push([Math.cos(mid-angle),[at(t,v,r),at(n,v,r),at(n,u,q),at(t,u,q)],color,i])
  }
  for(let [,pts,col,i] of panels.sort((a,b)=>a[0]-b[0])){
   poly(pts,col)
   if(j>2&&j<9&&i%2===0){
    G.beginPath();G.moveTo(...project(...pts[0]));G.lineTo(...project(...pts[3]));G.strokeStyle=i%4?'#a1dfff':'#ffe1a0';G.lineWidth=k*.036;G.stroke()
   }
  }
 }
}
function academy(){
 for(const block of [...blocks].sort((a,b)=>(a.x-b.x)*sa)){
  const {x:a,z:b,w,h,d}=block,L=a-w,R=a+w,T=b-d,B=b+d
  if(ca>=0)face(a===15?tex.gate:tex.hall,[L,B,h],[R,B,h],[L,B,0])
  else face(tex.hall,[R,T,h],[L,T,h],[R,T,0],.17)
  if(sa>0)face(tex.hall,[R,B,h],[R,T,h],[R,B,0],.2)
  else face(tex.hall,[L,T,h],[L,B,h],[L,T,0],.1)
  if(a===15){
   poly([[L,T,h],[R,T,h],[R,B,h],[L,B,h]],'#2867a7','#17385a')
   dome()
  }else{
   const sides=[[[L,B],[R,B],ca],[[R,B],[R,T],sa],[[R,T],[L,T],-ca],[[L,T],[L,B],-sa]]
   for(let [[l,m],[r,n],dot] of sides.sort((a,b)=>a[2]-b[2])){
    if(dot*cp*1.52+sp*2.35<0)continue
    let P=[l,m,h],Q=[r,n,h],V=[a,b,h+1.52]
    G.save();G.beginPath();G.moveTo(...project(...P));G.lineTo(...project(...Q));G.lineTo(...project(...V));G.closePath();G.clip()
    face(tex.roof,[a+(l-r)/2,b+(m-n)/2,h+1.52],[a+(r-l)/2,b+(n-m)/2,h+1.52],P,m===n&&m===B?0:.16)
    G.restore();G.beginPath();G.moveTo(...project(...P));G.lineTo(...project(...V));G.lineTo(...project(...Q));G.strokeStyle='#184477';G.lineWidth=k*.075;G.stroke()
   }
  }
 }
}
function rectangle(a,b,w,d,h,col){
 poly([[a-w,b-d,h],[a+w,b-d,h],[a+w,b+d,h],[a-w,b+d,h]],col)
}
function landmark(t){
 const {a,b,w,d,h,type}=t,market=type==='market'
 let sign=ca>=0?1:-1,side=sa>=0?1:-1,B=b+sign*d,L=a-sign*w,R=a+sign*w
 let lateral=a+side*w
 face(market?tex.stalls:tex.hall,[lateral,b+side*d,h],[lateral,b-side*d,h],[lateral,b+side*d,0],.17)
 if(market){
  face(tex.stalls,[L,B,h],[R,B,h],[L,B,0])
  face(tex.cloth,[L,B,3.55],[R,B,3.55],[L,B+sign*1.03,2.52])
  face(tex.cloth,[L,B+sign*1.03,2.52],[R,B+sign*1.03,2.52],[L,B+sign*1.03,2.15],.09)
  if(ca>=0){
   for(let j=0;j<3;j++){
    const l=L+.3+j*2*w/3,r=l+2.18
    poly([[l,B+.68,0],[r,B+.68,0],[r,B+.68,.83],[l,B+.68,.83]],'#ae6636','#62352a')
    for(let i=1;i<5;i++){const u=l+i*.43;poly([[u,B+.682,0],[u+.04,B+.682,0],[u+.04,B+.682,.8],[u,B+.682,.8]],'#834827')}
    poly([[l,B,.85],[r,B,.85],[r,B+.68,.85],[l,B+.68,.85]],'#703d2a','#fdc572')
    for(let i=0;i<20;i++){const [px,py]=project(l+.15+i%10*.206,B+.22+.26*(i%2),.96+.06*Math.sin(i));G.beginPath();G.arc(px,py,k*.112,0,Math.PI*2);G.fillStyle=['#cf4d29','#8da529','#ffb627'][j];G.fill()}
   }
  }
  for(let col of [L,(L*2+R)/3,(R*2+L)/3,R]){
   const n=.07*sign
   poly([[col-n,B,0],[col+n,B,0],[col+n,B,3.75],[col-n,B,3.75]],'#ffdbac')
  }
 }else{
  for(let i=0;i<3;i++){
   const l=L+(R-L)*i/3,r=L+(R-L)*(i+1)/3
   face(i===1?tex.gate:tex.hall,[l,B,h],[r,B,h],[l,B,0])
   poly([[l,B,h],[r,B,h],[r,B,h-.25],[l,B,h-.25]],'#cc7366')
  }
 }
 const rise=market?1.64:1.75,ridge=w-1.65
 const sides=[[[a-w,b+d],[a+w,b+d],ca],[[a+w,b+d],[a+w,b-d],sa],[[a+w,b-d],[a-w,b-d],-ca],[[a-w,b-d],[a-w,b+d],-sa]]
 for(let [[l,m],[r,n],dot] of sides.sort((a,b)=>a[2]-b[2])){
  let end=m!==n
  if(dot*cp*rise+sp*(end?1.65:d)<.002)continue
  let V=[a+Math.sign(l-a)*ridge,b,h+rise],U=[a+Math.sign(r-a)*ridge,b,h+rise]
  let P=[l,m,h],Q=[r,n,h]
  G.save();G.beginPath();[P,Q,U,V].forEach((z,i)=>G[i?'lineTo':'moveTo'](...project(...z)));G.closePath();G.clip()
  face(tex.roof,end?[V[0],m,h+rise]:[l,b,h+rise],end?[V[0],n,h+rise]:[r,b,h+rise],P,end?.18:m<b?.12:0)
  G.restore()
  if(market&&!end){
   let s=Math.sign(m-b)
   face(tex.glass,[a-1.65*s,b+.48*s,h+rise*.85],[a+1.65*s,b+.48*s,h+rise*.85],[a-1.65*s,b+2.35*s,h+rise*.21])
  }
 }
 if(!market){
  let base=h+1.46,top=base+2.45
  for(let j of [1,-1]){
   let t0=j===1?sign:side
   function f(i,v){return j===1?[a+i*t0,b+1.22*t0,v]:[a+1.22*t0,b-i*t0,v]}
   face(tex.clock,f(-1.22,top),f(1.22,top),f(-1.22,base-.68),j===1?0:.15)
  }
  rectangle(a,b,1.34,1.34,top,'#eab373')
  for(let i=0;i<4;i++){
   const v=n=>[a+1.88*Math.sin(n*Math.PI/2+.7854),b+1.88*Math.cos(n*Math.PI/2+.7854),top]
   if(Math.cos((i+1)*Math.PI/2-angle)*cp*2.85+1.33*sp>0)poly([v(i),v(i+1),[a,b,top+2.85]],['#1f5ba6','#163e80','#2c6cb9','#458ad5'][i],'#f4c875')
  }
  let [u,v]=project(a,b,top+2.85);G.fillStyle='#ffbd45';G.beginPath();G.arc(u,v,k*.14,0,7);G.fill()
 }
}
function fountain(){
 const [u,v]=project(0,0)
 function ring(r,h,color,line,width=.045){
  G.beginPath();G.ellipse(u,v-k*cp*h,k*r,k*r*sp,0,0,Math.PI*2);G.fillStyle=color;G.fill()
  if(line){G.strokeStyle=line;G.lineWidth=k*width;G.stroke()}
 }
 function drum(r,b,h){
  const grad=G.createLinearGradient(u-r*k,0,u+r*k,0)
  grad.addColorStop(0,'#a56542');grad.addColorStop(.37,'#ffdea4');grad.addColorStop(.8,'#c68653');grad.addColorStop(1,'#744235')
  ring(r,b,grad,'#814526')
  G.fillStyle=grad;G.fillRect(u-r*k,v-(b+h)*cp*k,2*r*k,h*cp*k)
  ring(r,b+h,'#ffeac4','#c4854a')
 }
 function stream(radius,high,low,front){
  for(let i=0;i<44;i++){
   const a=i*Math.PI/22,c=Math.cos(a-angle)
   if((c>0)!==front)continue
   const pt=(r,h)=>project(r*Math.sin(a),r*Math.cos(a),h)
   const start=pt(radius,high),end=pt(radius+.22,low),mid=pt(radius+.26,high+.04)
   G.beginPath();G.moveTo(...start);G.quadraticCurveTo(...mid,...end);G.lineWidth=k*.045;G.strokeStyle='rgba(194,255,255,'+(.57+.32*Math.sin(i*17-time*6))+')';G.stroke()
   G.beginPath();G.ellipse(...end,k*(.074+.025*Math.cos(i+time*5)),k*.04,0,0,7);G.fillStyle='#e7ffffba';G.fill()
  }
 }
 let previous=.42
 for(let [r,h] of [[2.03,.42],[1.21,1.25],[.69,2.03],[.39,2.62]]){
  if(r<2){stream(r,h,previous,false);drum(r*.49,previous,h-previous-.15)}
  drum(r,r>2?0:h-.16,r>2?h:.16)
  ring(r*.88,h,'#149bac','#f7ca85')
  ring(r*.77,h,'#3ed3d9','#8debec')
  if(r<2)stream(r,h,previous,true)
  previous=h
 }
 G.lineCap='round'
 for(let i=-1;i<=1;i++){
  G.beginPath();G.moveTo(u,v-2.62*k*cp);G.quadraticCurveTo(u+i*.1*k,v-(3.4+.06*Math.sin(time*4))*k*cp,u+i*.22*k,v-2.62*k*cp)
  G.strokeStyle='#c2ffff';G.lineWidth=.043*k;G.stroke()
 }
}

function visible(a,b,r,h=0){
 const u=ox+k*(ca*a-sa*b),v=oy+k*sp*(sa*a+ca*b)
 return u>=-k*r&&u<=W+k*r&&v>=-k*(sp*r+1)&&v<=H+k*(sp*r+h*cp)
}
function bounds(p){
 const a=p.map(v=>v[0]),b=p.map(v=>v[1])
 const u=(Math.min(...a)+Math.max(...a))/2,v=(Math.min(...b)+Math.max(...b))/2
 return [u,v,Math.max(...p.map(([l,m])=>Math.hypot(l-u,m-v)))+4,4]
}
for(const p of [...streets,...islands,...jetties,terrace])p.box=bounds(p)
function flat(z=0){
 G.save()
 G.setTransform(k*ca/32,k*sa*sp/32,-k*sa/32,k*ca*sp/32,ox,oy-z*cp*k)
 G.lineJoin=G.lineCap='round'
}
function trace(p){
 G.beginPath();G.moveTo(p[0][0]*32,p[0][1]*32)
 for(let i=1;i<p.length;i++)G.lineTo(p[i][0]*32,p[i][1]*32)
}
function stroke(c,w){G.lineWidth=32*w;G.strokeStyle=c;G.stroke()}
function fill(c){G.fillStyle=c;G.fill()}
// Dalles locales de 16 mètres, avec fond perdu pour les rotations.
// Cache LRU borné, partagé entre le quai et le plateau.
let makeTile
const tiles=new Map()
function paintTile(a,b,z,side,size){
 const key=[a,b,z,side,size].join('/')
 let tile=tiles.get(key)
 if(tile){tiles.delete(key);tiles.set(key,tile);return tile}
 if(tiles.size>=44){
  const first=tiles.keys().next().value
  tile=tiles.get(first);tiles.delete(first)
  tile.width=tile.height=side+4
 }else tile=makeTile(side+4,side+4)
 const ctx=tile.getContext('2d'),scale=side/(32*size)
 ctx.setTransform(scale,0,0,scale,2-a*side,2-b*side)
 ctx.lineJoin=ctx.lineCap='round'
 function path(p){
  ctx.beginPath();ctx.moveTo(p[0][0]*32,p[0][1]*32)
  for(let i=1;i<p.length;i++)ctx.lineTo(p[i][0]*32,p[i][1]*32)
 }
 function line(c,w){ctx.lineWidth=32*w;ctx.strokeStyle=c;ctx.stroke()}
 const near=p=>Math.hypot(p.box[0]-size*(a+.5),p.box[1]-size*(b+.5))<p.box[2]+size*.71
 const land=(z?[terrace]:islands).filter(near)
 ctx.beginPath()
 for(const p of land){
  ctx.moveTo(p[0][0]*32,p[0][1]*32)
  for(let i=1;i<p.length;i++)ctx.lineTo(p[i][0]*32,p[i][1]*32)
  ctx.closePath()
 }
 ctx.fillStyle=tex.ground;ctx.fill();ctx.save();ctx.clip()
 for(const [color,width] of [[limestone.trim,7.88],[limestone.band,7.73],[limestone.trim,7.12],[tex.road,7]]){
  for(const p of streets)if(near(p)){path(p);line(color,width)}
 }
 if(!z&&Math.abs(a+.5)<2&&Math.abs(b+.5)<2){
  ctx.beginPath();ctx.arc(0,0,16*32,0,Math.PI*2)
  ctx.fillStyle=tex.road;ctx.fill()
  const circle=(r,w,c)=>{ctx.beginPath();ctx.arc(0,0,r*32,0,Math.PI*2);line(c,w)}
  for(const r of [5.8,15.4]){
   circle(r,.88,limestone.trim);circle(r,.78,limestone.band)
   const count=Math.round(2*Math.PI*r/.82)
   for(let i=0;i<count;i++){
    let t=i*Math.PI*2/count
    ctx.beginPath();ctx.moveTo((r-.4)*32*Math.cos(t),(r-.4)*32*Math.sin(t));ctx.lineTo((r+.4)*32*Math.cos(t),(r+.4)*32*Math.sin(t));line(limestone.trim,.038)
   }
   if(r>6)circle(r-.59,.09,limestone.inlay)
   if(r<6){
    circle(r-.95,.5,limestone.inlay)
    for(let i=0;i<48;i++){
     ctx.save();ctx.rotate(i*Math.PI/24);ctx.translate(0,(r-.95)*32);ctx.rotate(Math.PI/4);ctx.fillStyle=limestone.band;ctx.fillRect(-4,-4,8,8);ctx.restore()
    }
   }
  }
 }
 ctx.restore()
 for(const p of land){
  path(p);line('#936b50',.58);line('#ffe5b5',.44)
  const coast=coasts[islands.indexOf(p)]
  if(coast){path(p.slice(coast[0]*8,coast[1]*8+1));line('#eed19c',.85)}
 }
 tiles.set(key,tile)
 return tile
}
function pavement(z){
 const depth=(z-heightAt(x,y))*cp/sp
 const cx=x+sa*depth,cy=y+ca*depth
 const rx=(Math.abs(ca)*W+Math.abs(sa)*H*2.17*anchor/sp)/(2*k)
 const ry=(Math.abs(sa)*W+Math.abs(ca)*H*2.17*anchor/sp)/(2*k)
 // Vue rasante : élargir les dalles distantes plutôt que vider le cache.
 const size=sp<.09?64:sp<.32||k<34?32:16,side=512,unitSize=size*32
 flat(z)
 for(let a=Math.floor((cx-rx)/size);a<=(cx+rx)/size;a++)
  for(let b=Math.floor((cy-ry)/size);b<=(cy+ry)/size;b++){
   const m=(a+.5)*size,n=(b+.5)*size,r=.71*size
   if(m< -128-r||m>124+r||n< -72-r||n>146+r||z&&(m<49-r||m>94+r||n< -60-r||n>r))continue
   const [u,v]=project(m,n,z)
   if(u< -k*r||u>W+k*r||v< -k*sp*r||v>H+k*sp*r)continue
   const pad=32*.55/k
   G.drawImage(paintTile(a,b,z,side,size),2,2,side,side,a*unitSize-pad,b*unitSize-pad,unitSize+2*pad,unitSize+2*pad)
  }
 G.restore()
}
const coasts=[null,[0,6],[11,24],[0,9],[1,4],[1,12],[3,6],[5,14]]
function sea(){
 flat(-.65)
 const radius=W/k+H/(sp*k)+5
 G.translate(Math.sin(time*.6)*9,time*5%256)
 G.fillStyle=tex.sea;G.fillRect((x-radius)*32,(y-radius)*32,radius*64,radius*64)
 G.restore()
 for(const p of islands)if(visible(...p.box)){
  flat(-.65);trace(p);stroke('#3ddcc650',5);stroke('#70e5ce73',2.4);stroke('#fffbd4b0',.85+.22*Math.sin(time*2));G.restore()
 }
 for(const p of jetties)if(visible(...p.box)){
  flat(-.45);trace(p);stroke('#64574b',5.3);G.restore()
  flat();trace(p);stroke('#ffebc5',5);stroke(tex.ground,4.35);G.restore()
  const [a,b]=p.at(-1)
  if(visible(a,b,3,7)){
   for(let j=0;j<=5;j++){
    const [u,v]=project(a,b,j),r=k*(j===5?.96:1.55-j*.15)
    G.fillStyle=['#856650','#fff1c8','#cf5233','#fff1c8','#315771','#ffdf77'][j]
    G.fillRect(u-r,v-k*cp,r*2,k*cp+1)
    G.beginPath();G.ellipse(u,v-k*cp,r,r*sp,0,0,7);G.fill()
   }
   poly([[a-ca,b+sa,6],[a+ca,b-sa,6],[a,b,7]],'#a74327')
  }
 }
 for(const [a,b] of [[-25.3,-45],[-18,-38],[-8,-47],[9,-42],[16.4,-46]]){
  if(!visible(a,b,5,5))continue
  const h=-.16+Math.sin(time*1.6+a)*.07
  const hull=(w,l,z)=>[[a,b-l,z],[a+w,b-1,z],[a+w*.8,b+l,z],[a-w*.8,b+l,z],[a-w,b-1,z]]
  poly(hull(1.6,4,h-.36),'#553628')
  poly(hull(1.6,4,h),'#c57b43','#512f26')
  poly(hull(1.3,3.55,h),'#74412b')
  poly([[a-.09,b,h],[a+.09,b,h],[a+.09,b,h+5],[a-.09,b,h+5]],'#573728')
  poly([[a,b,h+4.9],[a+1.25,b+2.7,h+1],[a,b,h+1]],'#fff4cc','#9a6446')
  poly([[a,b,h+4.5],[a-1.25,b-2,h+1.35],[a,b,h+1.35]],'#dc6c41')
 }
}
function bank(p,index){
 // Segments exposés à la mer, entre les sommets du contour initial.
 const coast=coasts[index]
 const high=p===terrace,z=high?3:0
 for(let j=1;j<p.length;j++){
  const [a,b]=p[j-1],[c,d]=p[j]
  if(!visible(a,b,6,z))continue
  const natural=coast&&j>coast[0]*8&&j<=coast[1]*8
  if(high&&decks.slice(16).some(t=>Math.abs(t.side(a,b))<3.65&&Math.abs(t.along(a,b)-t.l)<3.4))continue
  const low=high?0:-.71
  poly([[a,b,low],[c,d,low],[c,d,z],[a,b,z]],natural?'#b88750':j%2?'#a58060':'#b79271')
  if(high)for(let h=1;h<3;h++)poly([[a,b,h],[c,d,h],[c,d,h+.06],[a,b,h+.06]],'#815f4e')
 }
}
function span(t){
 const {a,b,c,d,u,v,i,l,w,rise}=t,wood=i>=7&&i<16,stairs=i>=16,pier=i>=13&&i<16
 if(!visible((a+c)/2,(b+d)/2,l/2+w,4))return
 const pt=(s,r,h=rise(s/l))=>[a+s*u-r*v,b+s*v+r*u,h]
 const n=stairs?16:Math.ceil(l/(wood?.4:.9))
 const front=ca*u-sa*v>0?1:-1
 for(let j=0;j<n;j++){
  const s=j*l/n,e=(j+1)*l/n,h=rise(s/l),z=rise(e/l)
  const r=w*front
  poly([pt(s,r,h-.38),pt(e,r,z-.38),pt(e,r),pt(s,r)],wood?'#673820':'#9f7756')
  if(stairs)poly([pt(s,w,h),pt(s,-w,h),pt(s,-w,z),pt(s,w,z)],'#a58164')
  poly([pt(s,-w,stairs?z:h),pt(s,w,stairs?z:h),pt(e,w),pt(e,-w)],wood?j%2?'#d89452':'#e5a667':j%2?'#f6dfb4':'#fbe8c5',wood?'#955329':'#c6a379')
 }
 if(!pier&&!stairs)for(const r of [-w+.13,w-.13]){
  for(let j=0;j<n;j++){
   const s=j*l/n,e=(j+1)*l/n,h=rise(s/l),z=rise(e/l)
   if(!wood||j%5===0)poly([pt(s,r),pt(wood?s+.16:e,r),pt(wood?s+.16:e,r,z+.6),pt(s,r,h+.6)],wood?'#784128':'#ac8767')
   poly([pt(s,r-.13,h+.61),pt(e,r-.13,z+.61),pt(e,r+.13,z+.61),pt(s,r+.13,h+.61)],wood?'#f1ae61':'#fff0c9','#815438')
  }
 }
 if(i>=4&&i<=6){
  const s=t.along(...gates[i-4]),h=rise(s/l)
  const arch=(r,z,l=(u*sa+v*ca>0?.55:-.55))=>pt(s+l,r,h+z)
  for(const r of [-3.45,2.4]){
   for(const side of [r,r+1.05])poly([arch(side,0,-.55),arch(side,0,.55),arch(side,3,.55),arch(side,3,-.55)],'#a9886b','#78533e')
  }
  for(let j=0;j<13;j++){
   const arc=(m,l)=>arch(Math.cos(Math.PI*m/13)*3.45,3+3.45*Math.sin(Math.PI*m/13),l)
   poly([arc(j,-.55),arc(j,.55),arc(j+1,.55),arc(j+1,-.55)],'#bd9876','#805538')
  }
  for(const r of [-3.45,2.4])poly([arch(r,0),arch(r+1.05,0),arch(r+1.05,3),arch(r,3)],'#d9b686','#78533e')
  for(let j=0;j<13;j++){
   const ray=(m,r)=>arch(Math.cos(Math.PI*m/13)*r,3+r*Math.sin(Math.PI*m/13))
   poly([ray(j,2.4),ray(j+1,2.4),ray(j+1,3.45),ray(j,3.45)],j===6?'#ffc963':'#f8deb4','#936b49')
  }
 }
}
function draw(){
 W=canvas.width;H=canvas.height
 const scale=zoom*recul*(1-.405*overview)
 k=H*.12/1.68*scale;sa=Math.sin(angle);ca=Math.cos(angle);sp=Math.sin(pitch);cp=Math.cos(pitch)
 let elevation=heightAt(x,y)
 ox=W/2-k*(ca*x-sa*y)
 oy=H*(anchor+.09*overview)-k*((sa*x+ca*y)*sp-elevation*cp)
 sea()
 islands.forEach((p,i)=>{if(visible(...p.box))bank(p,i)})
 pavement(0)
 if(visible(...terrace.box)){bank(terrace);pavement(3)}
 decks.forEach(span)
 const [u,v]=project(x,y,elevation)
 const all=[...buildings,{type:'fountain',a:0,b:0,w:3,d:3,z:0,s:1.5}]
 for(const t of all.sort((a,b)=>(a.a-b.a)*sa+(a.b-b.b)*ca)){
  const {type,a,b,w,d,s,z}=t
  if(!visible(a,b,w+d,12*s+z))continue
  const [px,py]=project(a,b,z)
  const oldX=ox,oldY=oy,oldK=k
  ox=px;oy=py;k*=s
  if(type!=='fountain'){
   const l=w/s,r=d/s
   shadow([[-l,r],[-l,-r],[-l+1.6,-r-1.3],[l+1.9,-r-1.3],[l+1.9,r-.98],[l,r]],'#56372c44')
  }
  G.save()
  const top=z+s*({lou:10.3,house:5.3,council:11.2,academy:9.75,market:5.65,fountain:2.6}[type])
  for(let f=0;f<w+d+22;f+=.2){
   if(Math.abs(x+sa*f-a)<w+.15&&Math.abs(y+ca*f-b)<d+.15&&f*sp/cp+elevation+.12<top){G.globalAlpha=.28;break}
  }
  if(type==='lou')atelierLou()
  else if(type==='house'||type==='academy'){
   const [m,n]=type==='house'?project(0,1.65):project(-15,3.65)
   ox=m;oy=n
   if(type==='house')house();else academy()
  }else if(type==='fountain')fountain()
  else landmark({a:0,b:0,w:w/s,d:d/s,h:type==='market'?4:6.1,type})
  G.restore();ox=oldX;oy=oldY;k=oldK
 }
 G.beginPath();G.ellipse(u,v,.44*k,k*.17,0,0,Math.PI*2);G.fillStyle='#28201862';G.fill()
 cost=hero(G,u,v,k*1.68,yaw-angle,step,motion,time)
 if(stick&&!stick.orbit){
  let scale=W/canvas.clientWidth
  G.save();G.scale(scale,scale);G.lineWidth=1.5;G.strokeStyle='#fff9';G.fillStyle='#fffc'
  G.beginPath();G.arc(stick.x,stick.y,40,0,Math.PI*2);G.stroke()
  G.beginPath();G.arc(stick.x+stick.u*40,stick.y+stick.v*40,12,0,Math.PI*2);G.fill();G.restore()
 }
}
function init(screen,im,make){
 makeTile=make;tiles.clear()
 canvas=screen;G=canvas.getContext('2d',{alpha:false})
 tex=textures(make);hero=makeActor(make,im)
}
let stick=null,gesture=null,points=new Map(),keys=new Set()
function manual(){zoom=clamp(zoom*(1-.405*overview),.65,4.2);overview=0}
function update(dt){
 let u=(stick?.u||0)+Number(keys.has('ArrowRight'))-Number(keys.has('ArrowLeft'))
 let v=(stick?.v||0)+Number(keys.has('ArrowDown'))-Number(keys.has('ArrowUp'))
 const c=Math.cos(angle),s=Math.sin(angle)
 if(Math.hypot(u,v)>.09||overview<1)overview=Math.max(0,overview-dt*.91)
 stepGame(dt,c*u+s*v,c*v-s*u)
}
