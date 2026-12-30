// Distances en mètres le long de l'axe. Chaque route possède son repère local.
function seaMapLayout(w,h,space){
 const top=h*(space?.top??.2),bottom=h*(space?.bottom??.78)
 const scale=Math.max(0,Math.min(w/490,h/395,(bottom-top)/102))
 return {x:w-69*scale,y:top+51*scale,scale}
}
function paysEau(zone,{box,tri,quad,ring,cottage,rnd,field}){
 const {abs,sin,cos,hypot,min,max,floor,PI}=Math
 const sud=zone==='sud',est=zone==='est',mer=zone==='mer'
 const length=sud?560:est?740:790,fort=sud?330:est?622:650
 const river=sud?430:est?-100:356
 const rock=0xc4b698,cream=0xffefce,wood=0x875332,blue=0x23587a
 const blocks=new Map(),route=[],islands=[],berths=[]
 let boat=mer,land=-1,notice='',junction,landing=null
 function solid(x,y,w,d=w){
  for(let i=floor(y-d-1);i<=y+d+1;i++){
   if(!blocks.has(i))blocks.set(i,[])
   blocks.get(i).push([x,y,w+.34,d+.34])
  }
 }
 function hit(x,y){
  return blocks.get(floor(y))?.some(([u,v,w,d])=>abs(u-x)<w&&abs(v-y)<d)
 }
 function obstacle(x,y,z,w,d,h,c){
  box(x,y,z,w,d,h,c);solid(x,y,w/2,d/2)
 }
 function pine(x,y,size,oak=false,z=1){
  solid(x,y,.23*size)
  ring(x,y,z-.2,.32*size,.19*size,2.7*size,wood,5)
  if(oak){
   ring(x,y,z+1.6*size,1.35*size,2.4*size,1.55*size,0x386938,7,4)
   ring(x,y,z+3.15*size,2.4*size,1.69*size,1.8*size,0x548a39,7,4)
   ring(x,y,z+4.95*size,1.69*size,.22*size,1.12*size,0x83aa43,7,4)
  }else for(let i=0;i<3;i++)ring(x,y,z+(1.15+i*1.58)*size,(1.93-.29*i)*size,.04,3.54*size,[0x225342,0x317354,0x529055][i],6,4)
 }
 function link(a,b,w,c,h=1.04){
  const u=b[0]-a[0],v=b[1]-a[1],l=hypot(u,v)
  if(!l)return
  const p=([x,y],s)=>[x+s*v*w/l,y-s*u*w/l,h]
  quad(p(a,1),p(a,-1),p(b,-1),p(b,1),c)
 }
 function water(l,r,t,b){
  for(let x=l;x<r;x+=16)for(let y=t;y<b;y+=16)
   quad([x,y,0],[x+16,y,0],[x+16,y+16,0],[x,y+16,0],0x2698a4,2)
 }
 function gate(x,y){
  for(const s of [-1,1]){
   obstacle(x+s*10,y,1,14,1.6,4.7,rock)
   for(let j=0;j<7;j++)box(x+s*(4+2*j),y,5.7,1,1.65,.85,cream)
   obstacle(x+s*3,y,1,.6,2,6,cream)
   box(x+s*3,y-1.08,4,.65,.16,2,blue)
   box(x+s*3,y+1.08,4,.65,.16,2,blue)
  }
  box(x,y,6,6,1.9,1,wood)
  box(x,y,7,7,2.3,.36,blue)
 }
 function castle(){
  const [x,y]=route[fort]
  for(const s of [-1,1]){
   obstacle(x+s*17,y+25,1,1.5,50,5,rock)
   for(let j=2;j<49;j+=2)box(x+s*17,y+j,6,1.65,1,.8,cream)
   for(const v of [y,y+50]){
    const a=x+s*17
    obstacle(a,v,1,5,5,8,cream)
    box(a,v,8.5,5.6,5.6,.6,rock)
    ring(a,v,9.1,4.4,.15,4,blue,8)
    for(const t of [-1,1])box(a,v+t*2.52,6,.45,.09,1.55,0x453731)
    ring(a,v,13,.1,.08,2,wood)
    box(a+.85,v,14,1.7,.1,.85,0xf3bb45)
   }
  }
  gate(x,y);gate(x,y+50)
  cottage(x-10,y+28,blue,-1)
  solid(x-10,y+28,3.4,2.6)
  for(let i=0;i<4;i++)obstacle(x+12,y+16+i*2,1,1.8,1.8,1.4,wood)
  for(let j=0;j<50;j+=5)box(x,y+j+2.5,.88,32,5,.14,0xd3c6a5)
 }
 function stop(x,y,t){
  for(const s of [-1,1])box(x+cos(t)*s*3,y+sin(t)*s*3,.9,.3,.3,1.8,wood)
  for(const z of [1.46,2.12])box(x,y,z,6.4,.22,.24,wood,t)
 }
 // Position des arbres et sol issus du Carrefour 21 V0.9.
 const plants=[[2373,742,186,5,false],[959,1961,210,3,false],[2168,88,266,0,false],[1490,808,192,2,false],[491,921,240,2,false],[2416,1573,194,5,false],[2122,625,280,0,true],[1917,176,251,5,true],[2497,1151,210,3,true],[1530,179,291,4,false],[9,1289,219,3,false],[1720,105,190,5,false],[5,1536,213,5,true],[1728,1873,220,5,false],[2500,1906,275,4,true],[792,135,261,5,false],[204,42,256,3,true],[2444,192,283,0,false],[62,1804,245,1,false],[396,144,233,4,true],[617,1912,270,4,true],[1952,480,274,1,true],[2155,1976,201,4,true],[260,1319,245,0,false],[177,1634,194,4,false],[1638,873,190,4,false],[382,1998,212,0,true],[808,1813,229,2,false],[2547,1346,288,1,false],[1004,101,200,2,true],[2449,877,189,2,false],[1961,2039,258,5,true],[2298,364,248,0,false],[466,715,222,5,true],[9,2045,209,3,true],[1322,611,203,4,true],[2560,385,234,4,false],[1762,2048,206,3,true],[1034,2038,67,8,false],[895,2078,91,7,true],[2423,642,86,6,true],[849,1932,101,8,false],[2591,1102,101,6,false],[1788,211,93,6,true],[-82,1492,53,6,false],[1640,1937,81,7,false],[875,242,106,6,false],[833,338,66,7,false],[1829,131,64,6,false],[1610,1861,102,6,false],[2307,143,68,7,false],[354,251,74,8,true],[105,256,106,7,false],[2354,1303,71,8,true],[1562,634,50,8,false],[976,16,72,7,false],[165,1439,79,7,true],[303,25,72,8,true],[2205,826,80,6,true],[1832,47,64,7,false],[-59,1844,93,6,false],[2178,753,81,8,true],[672,191,88,6,true],[1326,144,104,8,false],[2277,664,105,6,true],[2429,1387,88,8,true],[1779,28,94,6,true],[1567,761,50,7,true],[2431,1323,61,8,false],[1854,1989,103,7,true],[2496,1715,54,8,true],[1790,827,101,8,true],[319,1937,68,6,false],[756,2063,98,7,true],[20,157,54,8,true],[521,-9,94,8,true],[6,50,75,8,true],[1539,938,61,6,true],[283,217,50,6,true],[2518,1484,60,7,true],[665,2012,78,6,true],[63,1957,67,7,true],[566,152,66,6,false],[2254,500,53,8,true],[1699,0,88,6,true],[651,977,83,8,false],[1523,737,48,6,false],[923,176,49,7,true],[1398,697,85,7,false],[77,1711,65,6,false],[-49,1408,95,8,false],[1707,350,54,8,false],[997,198,102,7,true],[1021,1812,94,8,false],[1493,575,52,8,true],[1494,717,69,6,false],[122,1509,64,8,true],[2309,45,54,6,true],[1783,1969,52,8,false],[552,1063,87,8,false],[566,2100,62,6,true],[249,2038,64,8,true],[1868,2097,49,6,true],[105,1230,82,6,true],[379,892,77,8,true],[2107,320,81,7,false],[2295,95,83,8,true],[826,4,78,6,true],[715,265,104,6,false],[2572,1734,76,7,true],[1765,275,78,7,true],[2290,2047,72,7,false],[919,1805,64,8,true],[907,1712,60,6,true],[1554,337,92,7,true],[2289,1643,90,8,true],[2445,1689,78,6,false],[2433,351,99,6,false],[2534,488,74,7,false],[2268,200,71,6,true],[2246,594,96,8,false],[2022,677,81,8,false],[38,1448,66,7,false],[385,965,85,8,true],[60,133,71,7,true],[475,1900,77,8,true],[1679,782,96,8,false],[75,1656,53,7,true],[1464,36,58,8,true],[460,262,59,7,true],[104,1435,90,7,true],[591,-26,53,8,false],[121,179,83,6,false],[735,1890,72,6,false],[305,1492,93,6,false],[1802,2134,88,7,false],[570,802,71,6,false],[2383,590,89,8,true],[2085,2123,98,6,true],[2566,10,64,8,false],[2152,247,89,6,true],[544,88,105,8,false],[2067,2049,85,8,true],[2518,59,82,7,false],[-52,-28,105,6,true],[1446,90,75,6,false],[2508,1445,58,8,false],[1731,749,107,6,false],[2051,5,80,7,true],[1586,14,80,8,true],[2086,957,102,8,true],[1366,744,48,7,false],[2371,-57,74,6,true],[534,771,59,6,true],[2302,2146,105,8,false],[243,1503,48,6,false],[2527,605,102,8,false],[2588,784,79,7,false],[1826,903,79,8,false],[1844,1835,51,8,true],[692,119,76,7,true],[2636,873,89,7,true],[584,1153,93,7,false],[245,2137,50,7,true],[2512,1797,89,8,true],[2525,919,88,7,true]]
 function square(){
  const [x,y]=route[length],c=1/36
  junction=[x-787*c,y-1075*c]
  const p=(u,v)=>[junction[0]+u*c,junction[1]+v*c,1.08]
  for(let i=0;i<2560;i+=256)for(let j=0;j<2048;j+=256)
   quad(p(i,j),p(i+256,j),p(i+256,j+256),p(i,j+256),cream,8)
  for(const [u,v,h,k] of plants){
   const [a,b]=p(u,v)
   if(u<0||v<0||v>2048||u>2560||abs(a-axis(b))<3&&b<y+2||hypot(a-x,b-y)<5)continue
   if(k<6)pine(a,b,h/216,true)
   else ring(a,b,1,h/124,.16,h/135,0x658842,6,4)
  }
  // Place ronde au point de rencontre des trois branches.
  ring(x,y,1.083,4.7,4.7,.025,0xd4b68a,40)
  for(const r of [4.5,3.8,2.1])ring(x,y,1.115-r*.001,r,r-.23,.009,0xf6e2b9,40)
  for(const [u,v,t] of [[225,1780,.6],[2170,1880,-.8]]){
   const [a,b]=p(u,v)
   stop(a,b,t);solid(a,b,2.7,1.7)
  }
 }
 function avenue(){
  // Un pas d'arc de 1 m, portes du fort séparées par 50 pas rectilignes.
  let x=sud?8:0,y=sud?160:0
  for(let i=0;i<=length+90;i++){
   route.push([x,y])
   let dx=.28*sin(i*.029)+.14*sin(i*.067)
   if(sud&&i<12)dx=.265
   if(abs(i-river)<10||i>=fort-10&&i<fort+60||i>=length-60)dx=0
   if(sud&&i>=length-50&&i<length-30)dx=.53
   if(sud&&i>=length-30&&i<length)dx=-.37
   x+=dx;y+=Math.sqrt(1-dx*dx)
  }
 }
 function station(y){
  let l=0,r=route.length-1
  while(r-l>1){let i=(l+r)>>1;if(route[i][1]>y)r=i;else l=i}
  return l+(y-route[l][1])/(route[r][1]-route[l][1])
 }
 function axis(y){
  const s=station(y),i=min(route.length-2,max(0,floor(s)))
  return route[i][0]+(s-i)*(route[i+1][0]-route[i][0])
 }
 const village=est?495:462
 function coast(s){
  if(sud)return 62+6*sin(s*.056)-36*Math.exp(-(((s-190)/24)**2))-25*Math.exp(-(((s-560)/46)**2))
  return 42+10*sin(s*.036)+14*sin(s*.014)
 }
 function riverY(a){
  const [x,y]=route[river]
  return y+3*sin((a-x)*.095)
 }
 function wet(a,b,s){
  if(est||abs(s-river)>17)return false
  const dx=a-route[river][0]
  return abs(b-riverY(a))<2.8||sud&&hypot(dx+32,b-route[river][1])<10
 }
 function valid(a,b){
  if(mer)return marine(a,b)
  const s=station(b),dx=a-axis(b)
  if(s<0||s>length+(sud?25:9.25)||hit(a,b))return false
  if(sud&&a< -9-max(0,b-282)*1.5)return false
  if(!sud&&s>length+9&&abs(dx)>3)return false
  if(dx>coast(s)-1||dx< -(sud?54:est?39:45))return false
  if(wet(a,b,s)&&abs(dx)>2.05)return false
  if(sud&&s>=length-29&&s<=length+25){
   const u=(a-junction[0])*36,v=(b-junction[1])*36
   if(u<24||u>2510||v>2000||u<360&&v>1700||u>2120&&v>1810)return false
  }
  return true
 }
 // Décor derrière la limite de marche. Le retour en ville reste géré à y < 2,8.
 function portGate(){
  const iron=0x354554,gold=0xe3aa50
  box(0,-18,.04,94,36,.95,0xd5c29f)
  // Silhouettes des toitures, sans intérieurs ni collisions.
  for(const [a,b,w,h] of [[-15,-7,3.8,4.3],[-7,-7,3.1,4.6],[1,-9,3.7,3.9],[9,-6.8,3.8,4.1],[17,-7,3.6,4.6]]){
   const u=est?a:-a
   box(u,b,.96,2*w-.8,5.4,h-.96,cream)
   for(const s of [-1,1]){
    for(let i=0;i<4;i++){
     const p=(v,j)=>[u+v*w,b+s*j*.8,h+3-j*.75]
     quad(p(-1,i),p(1,i),p(1,i+1),p(-1,i+1),[0x3684af,0x307ba6,0x2a719c,0x246893][i])
    }
    const l=u+s*w
    tri([l,b-3.2,h],[l,b+3.2,h],[l,b,h+3],cream)
   }
   box(u,b,h+2.9,w*2+.12,.32,.28,blue)
   box(u+w*.55,b-.6,h,.62,.7,3.36,rock)
   box(u+w*.55,b-.6,h+3.36,.84,.9,.24,cream)
   box(u-.8,b+2,h+.3,1.35,1.25,1.42,cream)
   box(u-.8,b+2.65,h+.6,.62,.08,.92,blue)
   box(u-.8,b+2,h+1.72,1.7,1.65,.23,blue)
  }
  box(0,-2,1,5.1,.64,5.5,0x452a20)
  for(const s of [-1,1]){
   box(s*17,-2,1,28,2,4.7,rock)
   box(s*17,-2,5.7,28,2.25,.25,cream)
   box(s*4,-2,1,3,3,7,cream)
   box(s*4,-2,7.55,3.45,3.45,.46,rock)
   ring(s*4,-2,8,2.7,.1,3,blue,8)
   box(s*4,-.48,5.65,.32,.1,1.15,iron)
   for(let j=0;j<6;j++)
    box(s*(.23+.405*j),-1.6,1,.384,.26,5.22,[0x9e5c30,0xb36d38,0xa36134][j%3])
   box(s*.1,-1.42,1,.16,.17,5.3,wood)
   for(const h of [1.45,3.46,5.65]){
    box(s*1.35,-1.36,h,2.23,.14,.19,iron)
    for(const a of [.45,1.46,2.24])box(s*a,-1.26,h+.05,.09,.08,.09,gold)
   }
   box(s*.43,-1.35,2.66,.3,.2,.48,iron)
   box(s*.43,-1.21,2.79,.16,.18,.18,gold)
  }
  box(0,-1.9,6.2,5.3,1.9,.56,cream)
  box(0,-1.9,6.76,5.5,2.15,.25,blue)
 }
 function roadMesh(){
  const first=sud?10:0
  water(-145,165,sud?180:-65,route[length][1]+90)
  function row(b){
   const s=station(b),x=axis(b),r=x+coast(s),l=sud?-85:x-(est?42:49)
   const z=a=>sud&&b<185?1+(field(a,170)-1)*max(0,(185-b)/15):1
   const pt=(a,h=z(a))=>[a,b,h]
   const left=sud?max(l,-10-max(0,b-268)*1.5):l
   return [pt(left,sud?z(left):-.6),pt(left+3),pt(x-2.8),pt(x+2.8),pt(r-2),pt(r),pt(r+2,-.8)]
  }
  let prev=row(sud?170:0)
  for(let b=sud?171:1;b<route[length][1]+70;b++){
   const next=row(b)
   for(let j=0;j<6;j++){
    const path=j===2&&b<=route[length][1]+(sud?0:11)
    quad(prev[j],next[j],next[j+1],prev[j+1],path?0xe7be82:j>=4?0xf6da97:0x84b85a,path?7:j>=4?0:6)
   }
   prev=next
  }
  if(!est){
   const [x,y]=route[river]
   for(let i=sud?-32:-54;i<coast(river)+2;i++){
    const p=(u,v)=>[x+u,riverY(x+u)+v,1.025]
    quad(p(i,-2.7),p(i,2.7),p(i+1,2.7),p(i+1,-2.7),blue,2)
   }
   if(sud){
    ring(x-32,y,1.018,10,10,.012,0x368f9f,36,2)
    for(let i=0;i<44;i++){
     const a=i*2.4,u=x-32+10*cos(a),v=y+10*sin(a)
     ring(u,v,1,.08,.04,.68+rnd(),0x69833c,4)
    }
   }
   for(let j=-6;j<=6;j++){
    box(x,y+j,.94,5.6,1,.22,j%2?rock:cream)
    for(const t of [-1,1])box(x+t*2.49,y+j,1.16,.52,.99,.73,rock)
   }
   for(const t of [-1,1])solid(x+t*2.49,y,.26,6.5)
  }
  if(!sud){
   const [x,y]=route[village]
   link([x,y],[x-24,y],1.6,0xe3bd81)
   for(const [u,v] of [[-10,-7],[-20,-9],[-27,5],[-16,8],[-8,6]]){
    cottage(x+u,y+v,est?0x42755c:0x925434,-Math.sign(v))
    solid(x+u,y+v,3.4,2.6)
   }
  }
  castle()
  if(!sud){
   portGate()
   for(let j=0;j<20;j++){
    const [u,v]=route[village]
    const b=v-15+j*1.6
    ring(u-31,b,1,.49,.19,.68,0x508141,6)
   }
  }
  for(let i=first+4;i<length-(sud?34:12);i+=2){
   const [x,y]=route[i]
   if(i>=fort-5&&i<=fort+55||abs(i-river)<12)continue
   for(const t of [-1,1]){
    if(sud&&t>0&&abs(i-190)<23||!sud&&t<0&&abs(i-village)<23)continue
    for(let j=0;j<2;j++){
     const u=x+t*(6+rnd()*min(33,coast(i)-9)),v=y+rnd()*2
     if(sud&&i<120&&u< -6||!valid(u,v)||abs(u-axis(v))<5||hit(u+1,v))continue
     pine(u,v,.76+rnd()*.69,i<(sud?220:est?260:310),sud&&v<185?ground(u,v):1)
    }
   }
  }
  // Fossés fleuris, souches et galets, hors du passage central.
  for(let i=first+12;i<length-32;i+=2){
   if(abs(i-river)<10||i>=fort-7&&i<=fort+57||!sud&&abs(i-village)<18)continue
   const [u,v]=route[i],side=rnd()<.5?-1:1
   const a=u+side*(3.7+rnd()*1.7)
   for(let j=0;j<4;j++){
    const x=a+rnd()*.82,y=v+rnd(),h=.18+rnd()*.4
    tri([x-.12,y,1],[x+.12,y,1],[x+.19,y+.08,1+h],j%2?0x527b35:0x9abb42)
    if(j===0&&i%3===0)ring(x+.19,y+.08,1+h,.105,.05,.09,i%4?0xffdd73:0xfff3cf,4)
   }
   if(i%5===0){
    const x=u+coast(i)-1.4
    ring(x,v,.92,.35+rnd()*.55,.27,.39,rock,6)
   }
  }
  if(!est&&!sud)for(let i=365;i<570;i+=17){
   const [x,y]=route[i],h=25+rnd()*26
   ring(x-69,y,-1,31,9,h,0x817766,8)
   ring(x-69,y,h-1,9,0,h*.38,0xfffcf6,8)
  }
  if(sud){
   square()
   for(let i=0;i<4;i++){
    const [x,y]=route[310+i*30]
    ring(x+87+i%2*13,y,-1,9,6,2,0xf4dfa3,12)
    ring(x+87+i%2*13,y,1,6,4,.6,0x85ac4e,12)
   }
  }else{
   const [x,y]=route[length]
   ring(x,y,1.02,10,10,.05,rock,40)
   for(const r of [9,6,3])ring(x,y,1.08-r*.002,r,r-.42,.005,0xebd2a4,36)
   stop(x,y+10,0)
  }
 }
 function ground(a,b){
  if(mer)return boat?0:1
  if(sud&&b<185)return 1+(field(a,170)-1)*max(0,(185-b)/15)
  if(!est&&abs(b-route[river][1])<6.5&&abs(a-route[river][0])<2.5)return 1.16
  return sud&&b>route[length][1]-29?1.08:1
 }
 function island(x,y,r,trees=0){
  islands.push([x,y,r])
  ring(x,y,-1,r+3,r,1.96,0xf2da9b,32)
  ring(x,y,.96,r,r-1.6,.04,0x85b052,32)
  for(let i=0;i<trees;i++){
   const t=i*2.4,u=x+cos(t)*r*.69,v=y+sin(t)*r*.69
   if(abs(u-x)>3&&v<y+r*.6&&r<60)pine(u,v,.78+rnd()*.55,x<0)
  }
 }
 function basin(){
  water(-320,320,-510,120)
  // Les deux mouillages sont à 150 et 160 mètres du départ.
  berths.push([0,0],[-42,-144],[96,-128],[45,-209],[133,-245],[62,-269],[139,-191],[32,-106])
  for(const [i,[x,y]] of berths.entries()){
   const r=[22,41,14,12,16,24,10,8][i],d=i?-1:1
   const c=y+d*(r+7)
   island(x,c,r,i===2?0:r)
   for(let j=2;j<=11;j++)box(x,y+d*j,.72,3,.97,.28,j%2?wood:0xc08550)
   for(const a of [-1.4,1.4])for(const v of [2,6,9])ring(x+a,y+d*v,-1,.15,.13,2.4,wood)
   if(i===2){
    solid(x,c,3.8)
    for(let j=0;j<5;j++)ring(x,c,1+j*3,3.8-j*.4,3.4-j*.4,3,j%2?0xc64e35:cream,16)
    ring(x,c,16,3,3,.55,blue,16);ring(x,c,16.55,1.9,1.9,2.6,0xffdb71,12)
    ring(x,c,19.15,2.7,.1,3,blue,12)
   }
   if(i===1){
    link([x,y-9],[x,c],1.6,0xe4c793)
    ring(x,c,1,13,13,.08,rock,32)
    for(let j=0;j<10;j++){
     const a=x+10*cos(j*.628),b=c+10*sin(j*.628)
     if(abs(a-x)<4&&b>c)continue
     const h=2+j%4*1.6
     solid(a,b,1.2)
     ring(a,b,1,1.45,1.45,.6,rock)
     ring(a,b,1.6,1,.85,h,cream)
     box(a,b,1.6+h,2.5,2.5,.55,rock,j*.628)
    }
   }
  }
  for(const s of [-1,1])for(let i=0;i<12;i++)
   island(s*(i>=9?97:263+18*sin(i)),30-40*i,67,13)
  for(let i=-3;i<=3;i++)ring(i*9,-340,0,.62,.48,1.44,0xd95636)
 }
 function marine(a,b){
  if(boat)return b<=4&&b>=-337&&abs(a)<223&&
    !islands.some(([x,y,r])=>hypot(a-x,b-y)<r+2.6)&&
    !berths.some(([x,y],i)=>abs(a-x)<2.4&&(b-y)*(i?-1:1)>1)
  const [x,y,r]=islands[land],dock=berths[land]
  return !hit(a,b)&&(hypot(a-x,b-y)<r-.6||abs(a-x)<.96&&abs(b-dock[1])<11&&abs(b-dock[1])>2)
 }
 function action(){
  if(!mer)return ''
  if(boat){
   landing=berths.findIndex(([a,b])=>hypot(x-a,y-b)<5)
   return landing<0?'':landing===0?'Rentrer à Port-Écume':landing===1?'Grande île · Accoster':landing===2?'Phare · Accoster':'Accoster'
  }
  return hypot(x-berths[land][0],y-berths[land][1])<6?'Embarquer':''
 }
 function board(){
  if(!action())return
  if(boat)land=landing
  boat=!boat
  ;[x,y]=berths[land]
  if(!boat)y-=3.5
  else land=-1
  active=null;motion=level=0;stick=null
 }
 function sails(){
  if(!mer)return false
  if(!boat){
   // La barque reste amarrée pendant la visite.
   const [u,v]=berths[land],p=(a,b,h)=>project(u+a,v+b,h)
   G.beginPath()
   for(const [a,b] of [[-.64,1],[.64,1],[.8,-.4],[0,-1.7],[-.8,-.4]])G.lineTo(...p(a,b,.38))
   G.closePath();G.fillStyle='#b57640';G.fill()
   G.strokeStyle='#754427';G.lineWidth=.09*k;G.stroke()
   return false
  }
  // Carte marine orientée comme la caméra, avec les mouillages.
  G.save()
  const map=seaMapLayout(W,H,options.chart)
  G.translate(map.x,map.y);G.scale(map.scale,map.scale)
  G.fillStyle='#103a47dd';G.beginPath();G.arc(0,0,50,0,PI*2);G.fill()
  G.strokeStyle='#ffedb9';G.lineWidth=1.5;G.stroke();G.clip()
  G.rotate(angle);G.scale(.161,.161);G.translate(0,166)
  for(const [a,b,r] of islands){
   G.fillStyle='#99b774';G.beginPath();G.arc(a,b,r,0,PI*2);G.fill()
  }
  for(const [a,b] of berths){G.fillStyle='#ffdf86';G.fillRect(a-7,b-7,14,14)}
  G.translate(x,y);G.rotate(-yaw);G.fillStyle='#fff'
  G.beginPath();G.moveTo(0,23);G.lineTo(-14,-14);G.lineTo(14,-14);G.closePath();G.fill()
  G.restore()
  const p=(u,v,h)=>project(x+u*cos(yaw)+v*sin(yaw),y-u*sin(yaw)+v*cos(yaw),h+.08*sin(time*2))
  const face=(c,...points)=>{
   G.fillStyle=c;G.beginPath()
   for(const q of points)G.lineTo(...q)
   G.closePath();G.fill()
  }
  const hull=[[-.62,-1.47],[.62,-1.47],[.86,.47],[0,2],[-.86,.47]]
  face('#673c29',...hull.map(([u,v])=>p(u,v,.09)))
  face('#bd8249',...hull.map(([u,v])=>p(u,v,.43)))
  face('#684627',p(-.066,0,.38),p(.066,0,.38),p(.066,0,3.95),p(-.066,0,3.95))
  face('#ffefc5',p(0,0,3.8),p(1.43,-.65,1.1),p(0,0,1.03))
  face('#287790',p(0,0,3.6),p(-.97,.41,1.25),p(0,0,1.25))
  return true
 }
 function status(){
  if(mer)return boat?y< -320?'Passe fermée · Mer Froide':action():['','Ruines de la grande île','Île du phare'][land]||'Archipel'
  const s=station(y)
  if(abs(s-length)<14)return 'Carrefour '+(sud?21:est?15:18)+' · Routes fermées'
  if(s>fort-8&&s<fort+50)return 'Fort des Sentinelles'
  if(!sud&&abs(s-village)<18)return est?'Village de la forêt':'Village de montagne'
  if(sud&&abs(s-190)<12)return 'Clairière · Mer Verte'
  return ''
 }
 // Rejoindre le centre du chemin en évitant les obstacles proches.
 function back(a,b){
  const q=[[a,b,-1]],seen=new Set()
  for(let i=0;i<q.length&&i<30000;i++){
   const [u,v]=q[i],j=roundIndex(v)
   if(hypot(u-route[j][0],v-route[j][1])<.8){
    const result=[]
    for(let k=i;k>0;k=q[k][2])result.push(q[k].slice(0,2))
    result.reverse()
    for(let k=j;k>=(sud?12:0);k--)result.push(route[k])
    if(sud)result.push([10,170],[8,160])
    else result.push([0,1])
    return result
   }
   for(const [du,dv] of [[.5,0],[-.5,0],[0,.5],[0,-.5]]){
    const A=u+du,B=v+dv,key=Math.round(2*A)+4096*Math.round(2*B)
    if(seen.has(key)||!valid(A,B)||!valid(u+du/2,v+dv/2))continue
    seen.add(key);q.push([A,B,i])
   }
  }
  return null
 }
 function roundIndex(v){return max(sud?11:1,min(length,Math.round(station(v))))}
 if(mer)basin()
 else {avenue();roadMesh()}
 return {valid,ground,back,action,board,sails,status,route,berths,
  origin:()=>junction||[0,0],state:()=>({boat,land}),
  restore(p){if(mer&&p?.boat===false&&p.land>0&&berths[p.land]){boat=false;land=p.land}},
  get sailing(){return mer&&boat}}
}
