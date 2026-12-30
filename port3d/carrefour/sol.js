// Le décor est un dessin de 1659 × 948. Toutes les positions sont en pixels du dessin.
const DECOR={w:1659,h:948}
// Contour de la zone où l'on marche : chemins, carrefour, pelouse et creux derrière la racine.
const SOL=[[1003,131],[1006,60],[1094,60],[1093,131],[1061,199],[1009,283],[1027,297],[1082,304],[1080,353],[1056,385],[992,406],[977,425],[1033,444],[1102,471],[1169,496],[1252,526],[1313,567],[1426,624],[1513,687],[1581,732],[1660,800],[1660,850],[1500,850],[1430,790],[1290,775],[1185,760],[1151,688],[1049,670],[989,711],[960,740],[890,735],[830,740],[770,775],[715,830],[680,880],[640,960],[430,960],[480,880],[530,790],[545,740],[559,697],[578,614],[604,569],[596,532],[558,498],[581,463],[603,430],[679,406],[777,376],[875,290],[950,199]]
function libre(x,y){
 if(y<72||y>DECOR.h-14||x>1565)return false
 let dedans=false
 for(let i=0,j=SOL.length-1;i<SOL.length;j=i++){
  const [a,b]=SOL[i],[c,d]=SOL[j]
  if((b>y)!==(d>y)&&x<(c-a)*(y-b)/(d-b)+a)dedans=!dedans
 }
 return dedans
}
// devant.png : la racine (rouge) ne cache le héros que s'il est derrière elle, la branche (vert) toujours.
const derriere=(x,y)=>y<410&&(x<981||y<412-(x-981)*.33)
// Le héros rapetisse un peu vers le fond.
const taille=y=>93*(.8+.4*(y-145)/592)
function marcheur(x,y){
 const a={x,y,yaw:0,phase:0,marche:false}
 a.move=(u,v,dt)=>{
  const m=Math.hypot(u,v),X=a.x,Y=a.y
  a.marche=false
  if(m<.11)return
  const h=taille(a.y),pas=1.5*h*Math.min(1,m)*Math.min(.08,dt)/m
  // Le sol est vu de biais : on avance moins vite vers le fond.
  const dx=u*pas,dy=v*pas*.62,n=Math.max(1,Math.ceil(Math.hypot(dx,dy)/2))
  for(let i=0;i<n;i++){
   if(libre(a.x+dx/n,a.y))a.x+=dx/n
   if(libre(a.x,a.y+dy/n))a.y+=dy/n
  }
  const l=Math.hypot(a.x-X,(a.y-Y)/.62)
  if(l>.01){a.marche=true;a.yaw=Math.atan2(a.x-X,(a.y-Y)/.62);a.phase=(a.phase+l/(.87*h))%1}
 }
 return a
}
