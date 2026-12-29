let x=4.95,y=4.95,time=0,step=0,angle=.07,pitch=.67,zoom=1,overview=0
let W,H,k,ca,sa,sp,cp,ox,oy,hero,G,tex,canvas
const buildings=[
 ['council',-9.95,-4.55,4.35,2.95,6.1],['market',9.95,-4.55,4.15,2.95,4],
 ['house',-19.35,-4,3.75,2.5,3.25],['house',19.35,-4,3.75,2.5,3.25],
 ['house',-10,-14,3.75,2.5,3.25],['house',0,-14,3.75,2.5,3.25],['house',10,-14,3.75,2.5,3.25],
 ['house',-8,17.1,3.75,2.5,3.25],['academy',10,17.1,7.5,3.2,6.53],
 ['house',-18,17.1,3.75,2.5,3.25]
].map(([type,a,b,w,d,h])=>({type,a,b,w,d,h}))
const blocks=[{x:10,z:-3.65,w:2.5,d:2.5,h:4.85},{x:15,z:-3.65,w:2.5,d:3.2,h:6.53},{x:20,z:-3.65,w:2.5,d:2.5,h:4.85}]
function free(a,b){
 if(Math.abs(a)>23.55||b< -19.55||b>23.55||Math.hypot(a,b)<2.33)return false
 if(b>6.70&&b<12.30&&Math.abs(a)>1.64)return false
 if(b>6.12&&b<12.88&&Math.abs(Math.abs(a)-2.01)<.37)return false
 if(b>=-1.6&&b<-.68&&Math.abs(a-9.95)<4.22)return false
 return buildings.every(t=>Math.hypot(Math.max(0,Math.abs(a-t.a)-t.w),Math.max(0,Math.abs(b-t.b)-t.d))>.32)
}
const heightAt=(a,b)=>Math.abs(a)<2.13&&b>=6&&b<=13?.68*Math.sin(Math.PI*(b-6)/7):0
let seed=876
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
 const ground=paint(1920,1760,(g,r,d,p,o)=>{
  g.scale(40,40);g.translate(24,20)
  r(-24,-20,48,44,'#ba9b81')
  const stone=['#f3d9b7','#f2d6b3','#e9caa4','#efcfad','#f4ddbf','#f5d8b8']
  for(let j=0;j<88;j++)for(let i=-1;i<60;i++){
   let a=i*.8-24+j%2*.4,b=j*.5-20
   r(a,b,.78,.48,stone[Math.floor(rnd()*6)]);r(a,b,.78,.032,'#fff0d4')
  }
  for(const z of [6.65,12.35]){
   r(-24,z-.26,48,.52,'#965342');r(-24,z-.18,48,.36,'#fff0cb')
   for(let i=-24;i<24;i+=.8)r(i,z-.18,.04,.36,'#c49371')
  }
  for(let s of [-1,1]){
   for(let z of [2.85,21.8]){
    r(-24,z+s*1.1,48,.19,'#bf885a');r(-24,z+s*1.1+.05,48,.08,'#fff1c8')
   }
   for(let a of [-15,0,15]){
    r(a+1.6*s,-20,.19,44,'#bf885a');r(a+1.6*s+.05,-20,.08,44,'#fff1c8')
   }
  }
  g.save();g.scale(.94,.94);for(let [rad,col] of [[5.58,'#995e40'],[5.49,'#ffedcb'],[5.22,'#cd995d'],[5.12,'#165f93'],[4.76,'#ebdbb9'],[4.67,'#fff1d8']])o(0,0,rad,col)
  for(let i=0;i<64;i++){
   g.rotate(Math.PI/32)
   p([[0,4.81],[.14,4.97],[0,5.08],[-.14,4.97]],i%2?'#75ddd9':'#ffe19d')
   p([[0,2],[0,4.68]],'#dfc79c',.018)
   if(i%4===0){
    const l=i%8?3.78:4.6
    p([[-.53,2.15],[0,l],[.53,2.15]],'#155683')
    p([[0,2.15],[0,l],[.48,2.15]],'#55b5cf')
   }
  }
  for(let i=0;i<5;i++){
   g.beginPath();g.arc(0,0,2.45+i*.46,0,Math.PI*2);g.strokeStyle='#c3986344';g.lineWidth=.024;g.stroke()
  }
  g.restore()
  for(let a of [-18,-8,10]){
   for(let i=0;i<3;i++){r(a-1.6-i*.12,19.5+i*.32,3.2+i*.24,.32,'#b5784a');r(a-1.6-i*.12,19.5+i*.32,3.2+i*.24,.26,'#ffebc1')}
  }
  for(let [a,z] of [[-19.35,-4],[19.35,-4],[-8,17],[10,17],[-18,17],[-10,-14],[0,-14],[10,-14]]){
   r(a-4.1,z-2.85,8.2,5.7,'#ad845c');r(a-4,z-2.75,8,5.5,'#adc978')
  }
  g.setTransform(1,0,0,1,0,0)
 })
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
 return {clock,glass,stalls,cloth,ground,roof,front:wall(false,true),back:wall(false,false),side:wall(true,false),hall:gallery(),gate:gallery(true)}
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
function crossing(){
 const low=heightAt
 for(let i=0;i<22;i++){
  let b=6+i*7/22,d=b+7/22,h=low(0,b),j=low(0,d)
  const strip=(a,c,l,col)=>poly([[a,b,h+l],[c,b,h+l],[c,d,j+l],[a,d,j+l]],col)
  strip(-2.1,2.1,0,i%2?'#f9dbaf':'#eecb98')
  for(let a of [-1.52,1.46])strip(a,a+.055,.01,'#a37849')
 }
}
function rail(s){
 const a=2.02*s
 for(let i=0;i<22;i++){
  let b=6+i*7/22,d=b+7/22,h=heightAt(0,b),j=heightAt(0,d)
  let bottom=t=>-.88+.91*Math.sqrt(Math.max(0,1-((t-9.5)/2.54)**2))
  poly([[a,b,bottom(b)],[a,d,bottom(d)],[a,d,j+.63],[a,b,h+.63]],i%2?'#d9a270':'#e1b081','#b77f54')
  poly([[a-.16,b,h+.64],[a+.16,b,h+.64],[a+.16,d,j+.64],[a-.16,d,j+.64]],'#fff1d2')
 }
}
function draw(){
 W=canvas.width;H=canvas.height
 const scale=zoom*(1-.405*overview)
 k=H*.12/1.68*scale;sa=Math.sin(angle);ca=Math.cos(angle);sp=Math.sin(pitch);cp=Math.cos(pitch)
 let elevation=heightAt(x,y)
 ox=W/2-k*(ca*x-sa*y)
 oy=H*(.622+.09*overview)-k*((sa*x+ca*y)*sp-elevation*cp)
 G.fillStyle='#194655';G.fillRect(0,0,W,H)
 face(tex.ground,[-24,-20],[24,-20],[-24,24])
 rectangle(0,9.5,24,2.5,0,'#189eaf')
 for(let j=0;j<20;j++){
  const z=7.1+j*.245
  rectangle(0,z,23.98,.123,0,['#279bb0','#1babb8','#20babe','#32bfbd'][Math.min(3,j,19-j)])
  G.beginPath()
  for(let i=0;i<18;i++){
   let a=-23+2.58*i+Math.sin(j*223+i*17+time*.65)*.55,b=z+.07*Math.sin(i+time)
   G.moveTo(...project(a,b));G.lineTo(...project(a+.28+.21*Math.sin(i+j*231+time*2),b))
  }
  G.strokeStyle='#cbffff85';G.lineWidth=Math.max(.65,k*.029);G.stroke()
 }
 shadow([[-2,7],[2,7],[3,8],[3,12],[-2,12]],'#103f6655')
 rail(sa>0?-1:1);crossing();rail(sa>0?1:-1)
 let [u,v]=project(x,y,elevation)
 const visible=buildings.filter(t=>{
  const [a,b]=project(t.a,t.b)
  return a>-k*10&&a<W+k*10&&b>-k*9&&b<H+k*17
 })
 for(let t of visible){
  const {a,b,w,d}=t
  shadow([[a-w,b+d],[a-w,b-d],[a-w+1.6,b-d-1.3],[a+w+1.9,b-d-1.3],[a+w+1.9,b+d-.98],[a+w,b+d]],'#56372c44')
 }
 const all=[...visible,{type:'fountain',a:0,b:0,w:2,d:2,h:3}]
 for(let t of all.sort((a,b)=>(a.a-b.a)*sa+(a.b-b.b)*ca)){
  let {a,b,w,d,type}=t
  const depth=sa*(a-x)+ca*(b-y)
  let fade=false
  for(let f=0;f<=13;f+=.15){
   const dx=Math.abs(x+sa*f-a),dz=Math.abs(y+ca*f-b)
   if(dx>w+.15||dz>d+.15)continue
   let top=type==='house'?5.3-dz*.82:type==='council'&&dx<1.4&&dz<1.4?11.2:type==='fountain'?(Math.hypot(dx,dz)<1.32?2.54:.42):t.h+1.65
   if(f*sp/cp+elevation+.12<top){fade=true;break}
  }
  G.save();G.globalAlpha=fade?.28:1
  if(type==='house'||type==='academy'){
   const [px,py]=project(a-(type==='academy'?15:0),b+(type==='academy'?3.65:1.65))
   G.translate(px-ox,py-oy)
   if(type==='house')house();else academy()
  }else if(type==='fountain')fountain();else landmark(t)
  G.restore()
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
 canvas=screen;G=canvas.getContext('2d',{alpha:false})
 tex=textures(make);hero=makeActor(make,im)
}
let stick=null,gesture=null,points=new Map(),keys=new Set()
function manual(){zoom=clamp(zoom*(1-.405*overview),.65,4.2);overview=0}
function pair(){
 const [a,b]=points.values()
 return {a:Math.atan2(b.y-a.y,b.x-a.x),d:Math.max(12,Math.hypot(b.x-a.x,b.y-a.y)),h:(b.y+a.y)/2}
}
function down(e){
 if(points.size>=2)return
 canvas.setPointerCapture(e.pointerId)
 let q={x:e.clientX,y:e.clientY}
 points.set(e.pointerId,q)
 if(points.size===1){stick={...q,u:0,v:0,orbit:e.button===2};return}
 stick=null;manual();gesture=pair()
}
function move(e){
 let old=points.get(e.pointerId);if(!old)return
 let q={x:e.clientX,y:e.clientY};points.set(e.pointerId,q)
 if(gesture){
  let cur=pair()
  angle+=cur.a-gesture.a;zoom=clamp(zoom*cur.d/gesture.d,.65,4.2)
  pitch=clamp(pitch+(cur.h-gesture.h)*.004,.03,1.046);gesture=cur
 }else if(stick){
  if(stick.orbit){angle+=(q.x-old.x)*.012;pitch=clamp(pitch+(q.y-old.y)*.005,.03,1.046);return}
  let a=q.x-stick.x,b=q.y-stick.y,d=Math.max(44,Math.hypot(a,b));stick.u=a/d;stick.v=b/d
 }
}
function up(e){
 if(!points.delete(e.pointerId))return
 stick=null;gesture=null
 if(points.size){const q=points.values().next().value;stick={...q,u:0,v:0}}
}
function update(dt){
 let u=(stick?.u||0)+Number(keys.has('ArrowRight'))-Number(keys.has('ArrowLeft'))
 let v=(stick?.v||0)+Number(keys.has('ArrowDown'))-Number(keys.has('ArrowUp'))
 const c=Math.cos(angle),s=Math.sin(angle)
 if(Math.hypot(u,v)>.09||overview<1)overview=Math.max(0,overview-dt*.91)
 stepGame(dt,c*u+s*v,c*v-s*u)
}
