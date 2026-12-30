// Grille de 10 cm calculée à partir des triangles au-dessus du terrain.
// Les racines gardent leur silhouette, y compris les espaces entre elles.
function makeGround(rock,body){
 const grid=new Uint8Array(200*200)
 function raster(v,idx,x,y,z,s,c,b){
  const vertices=new Float32Array(v.length/8*3)
  for(let i=0,k=0;i<v.length;i+=8){
   vertices[k++]=x+s*(c*v[i]+b*v[i+2])
   vertices[k++]=y+s*v[i+1]
   vertices[k++]=z+s*(c*v[i+2]-b*v[i])
  }
  for(let i=0;i<idx.length;i+=3){
   const a=3*idx[i],j=3*idx[i+1],k=3*idx[i+2],p=vertices
   const x0=p[a],z0=p[a+2],y0=p[a+1]
   if(Math.min(y0,p[j+1],p[k+1])>4||Math.max(y0,p[j+1],p[k+1])< -1.5)continue
   const dx=p[j]-x0,dz=p[j+2]-z0,ex=p[k]-x0,ez=p[k+2]-z0
   const n=Math.max(1,Math.ceil(13*Math.max(Math.abs(dx),Math.abs(dz),Math.abs(ex),Math.abs(ez))))
   for(let u=0;u<=n;u++)for(let w=0;w<=n-u;w++){
    const X=x0+(u*dx+w*ex)/n,Z=z0+(u*dz+w*ez)/n
    if(X< -8||X>9||Math.abs(Z)>9.7)continue
    const id=Math.round(X*10)+100+200*(Math.round(Z*10)+100)
    if(grid[id])continue
    const h=y0+(u*(p[j+1]-y0)+w*(p[k+1]-y0))/n-scene.height(X,Z)
    if(h>=-.025&&h<2.1)grid[id]=1
   }
  }
 }
 raster(body.vs,body.idx,0,0,0,1,1,0)
 const v=new Float32Array(rock.vertices.buffer,rock.vertices.byteOffset,rock.vertices.byteLength/4)
 const ix=new Uint16Array(rock.indices.buffer,rock.indices.byteOffset,rock.count)
 for(let i=0;i<scene.rocks.length;i+=6){
  const [x,y,z,s,c,b]=scene.rocks.subarray(i,i+6)
  if(x+s< -7.5||Math.abs(z)-s>9.6||y+s*.5< -1.5)continue
  raster(v,ix,x,y,z,s,c,b)
 }
 function free(x,z){
  if(!(z>=-9&&z<=7.5&&x<=8&&x>=scene.edge(z)+.57))return false
  const id=Math.round(x*10)+100+200*(Math.round(z*10)+100)
  for(let j=-4;j<=4;j++)for(let i=-4;i<=4;i++)
   if(i*i+j*j<=16&&grid[id+i+200*j])return false
  return true
 }
 return free
}
function walker(free){
 const actor={x:0,z:0,yaw:-.607,phase:0,walking:false}
 actor.move=(u,v,r,dt)=>{
  const mag=Math.hypot(u,v)
  actor.walking=false
  if(mag<.11)return
  const speed=2.85*Math.min(1,mag)*Math.min(.08,dt)/mag
  const dx=(u*Math.cos(r)-v*Math.sin(r))*speed,dz=(v*Math.cos(r)+u*Math.sin(r))*speed
  const steps=Math.ceil(Math.hypot(dx,dz)/.045)
  const {x,z}=actor
  for(let i=0;i<steps;i++){
   const X=actor.x+dx/steps,Z=actor.z+dz/steps
   if(free(X,actor.z))actor.x=X
   if(free(actor.x,Z))actor.z=Z
  }
  const length=Math.hypot(actor.x-x,actor.z-z)
  if(length>.00001){
   actor.walking=true
   actor.yaw=Math.atan2(actor.x-x,actor.z-z)
   actor.phase=(actor.phase+length/1.65)%1
  }
 }
 return actor
}
