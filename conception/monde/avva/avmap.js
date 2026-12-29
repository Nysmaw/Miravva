const names=['Eau','Air','Feu','Terre','Glace','Vapeur','Bois','Foudre','Sable','Lave'],colors='379fff 88d6c9 f35349 b47c48 99e9ff b68ae8 49bf66 ffca29 e6b875 ff7528'.split(' ').map(s=>'#'+s),rgb=colors.map(s=>s.slice(1).match(/../g).map(x=>parseInt(x,16)))
const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],unit=a=>a.map(v=>v/Math.sqrt(dot(a,a))),cross=([a,b,c],[x,y,z])=>[b*z-c*y,c*x-a*z,a*y-b*x],add=(a,b,m=1)=>a.map((v,i)=>v+m*b[i])
const V=[[1,1,1],[1,-1,-1],[-1,1,-1],[-1,-1,1]].map(unit)
for(let i=0;i<4;i++)for(let j=i+1;j<4;j++)V.push(unit(add(V[i],V[j])))
let F,R,U
function view(i){F=V[i].map(x=>-x);R=unit(cross(V[i===0?1:0],F));U=cross(F,R)}
function draw(g,n,map,w,regions=true){
let im=g.createImageData(n,n),d=im.data,r=n*.414,m=n/2
for(let j=0;j<n*n;j++){
let a=(j%n+.5-m)/r,b=(m-(j/n|0)-.5)/r,z=1-a*a-b*b
if(z<0){let l=Math.exp(z*7);d.set([7+10*l,18+39*l,33+57*l,255],j*4);continue}
z=Math.sqrt(z)
let x=a*R[0]+b*U[0]+z*F[0],y=a*R[1]+b*U[1]+z*F[1],q=a*R[2]+b*U[2]+z*F[2],s=(Math.atan2(q,x)/Math.PI+1)*w/2,t=Math.acos(Math.max(-1,Math.min(1,y)))/Math.PI*w/2,h=map[Math.min((w>>1)-1,t|0)*w+(s|0)%w],id=0,hi=-2,lo=-2
for(let k=0;k<10;k++){let v=V[k],l=x*v[0]+y*v[1]+q*v[2];if(l>hi){lo=hi;hi=l;id=k}else if(l>lo)lo=l}
let col=rgb[id],l=.68+.34*z+.15*b-.11*a,e=75*(1-z)**4,edge=regions?Math.max(0,1-(hi-lo)*r*.58)*123:0
for(let k=0;k<3;k++){
let sea=[9,44,79][k]+[26,113,113][k]*Math.exp((h-128)*.048)
let land=regions?col[k]*1.09+[18,19,17][k]:[102,165,102][k]
let c=h<128?sea:land*(.76+.35*Math.exp((128-h)/32))+Math.max(0,1-(h-128)/10)*(245-land)*.74
d[4*j+k]=c*l+e+edge*(h<128?.16:.86)}
d[4*j+3]=255}
g.putImageData(im,0,0);g.save();g.scale(n/1000,n/1000);g.textAlign='center'
function circle(x,y,r,c,s,l){g.beginPath();g.arc(x,y,r,0,7);g.fillStyle=c;g.fill();g.lineWidth=l;g.strokeStyle=s;g.stroke()}
circle(500,500,414,'transparent','#c5f3ff99',2)
V.concat([V[1].map(x=>-x)]).forEach((v,i)=>{
let z=dot(F,v);if(z<.13)return
let a=dot(R,v),b=dot(U,v),x=500+a*414,y=500-b*414
g.globalAlpha=Math.min(1,(z-.13)*5)
if(i===10){circle(x,y,31,'#081220','#ffe290',4);g.font='bold 34px Lato,sans-serif';g.fillStyle='#ffe290';g.fillText('21',x,y+12);return}
let major=i<4
circle(x,y,major?16:12,colors[i],'white',4)
g.font='bold '+(major?43:38)+'px Lato,sans-serif'
let w=g.measureText(names[i]).width+38,xx=Math.min(994-w/2,Math.max(w/2+6,x)),yy=y+(b>.67?-55:55)
g.beginPath();g.roundRect(xx-w/2,yy-30,w,60,17);g.fillStyle='#061320f2';g.fill();g.strokeStyle=colors[i];g.lineWidth=2;g.stroke();g.fillStyle='white';g.fillText(names[i],xx,yy+14)
});g.restore()
}
