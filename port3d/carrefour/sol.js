// Le décor est un dessin de 2036 × 825. Toutes les positions sont en pixels du dessin.
const DECOR={w:2036,h:825}
// Contour de la zone où l'on marche : chemins, carrefour, pelouse et creux derrière la racine.
const SOL=[[1243,-17],[1374,-17],[1330,78],[1257,195],[1282,214],[1358,225],[1355,293],[1322,338],[1232,366],[1211,393],[1290,419],[1385,458],[1479,493],[1595,535],[1679,592],[1836,671],[1957,760],[2052,823],[2052,865],[1458,865],[1453,760],[1311,734],[1227,792],[1206,865],[586,865],[628,771],[655,655],[691,592],[681,540],[628,493],[660,445],[691,398],[796,366],[933,324],[1070,204],[1175,78]]
function libre(x,y){
 if(y<34||y>DECOR.h-8||x>DECOR.w-26)return false
 let dedans=false
 for(let i=0,j=SOL.length-1;i<SOL.length;j=i++){
  const [a,b]=SOL[i],[c,d]=SOL[j]
  if((b>y)!==(d>y)&&x<(c-a)*(y-b)/(d-b)+a)dedans=!dedans
 }
 return dedans
}
// La racine (devant.png) passe devant le héros seulement s'il est derrière elle.
const derriere=(x,y)=>y<372&&(x<1217||y<375-(x-1217)*.33)
// Le héros rapetisse un peu vers le fond.
const taille=y=>130*(.8+.4*y/DECOR.h)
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
