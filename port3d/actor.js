function makeActor(make,{pal,count,faces,types,buffer,img,runData}){
 const F=new Uint16Array(buffer,0,faces),walk=new Int16Array(buffer,faces*2),n=count*6
 const first=types.indexOf(32),compressed=new Int16Array(runData),run=new Int16Array(n*31),temp=new Float32Array(n*2)
 temp.set(walk.subarray(0,n))
 run.set(walk.subarray(0,n))
 for(let i=0,pos=0;i<30;i++){
  let start=(i+1)*n
  for(let j=0;j<first*6;j+=6)for(let k=0;k<6;k++)run[start+j+k]=walk[j+k]+(k<3?compressed[pos+k]:0)
  pos+=3
  run.set(compressed.subarray(pos,pos+n-first*6),start+first*6)
  pos+=n-first*6
 }
 const fa=make(1200,1100).getContext('2d');fa.drawImage(img,0,0)
 const skin=fa.getImageData(0,0,1200,1100).data
 const frame=make(1,1),ctx=frame.getContext('2d')
 let pixels,D,buf,id,w,h
 const allocated=()=>new Float32Array(count)
 const upper=allocated(),neck=allocated(),X=allocated(),Y=allocated(),Z=allocated(),L=allocated(),ao=allocated(),col=pal.map(([k,m])=>[1,3,5].map(i=>parseInt(m.slice(i,i+2),16)))
 for(let i=0;i<count;i++){
  const m=pal[types[i]][0],y=walk[6*i+1]/32,x=Math.abs(walk[6*i]/32),s=t=>Math.max(0,Math.min(1,t))
  upper[i]=/^(Bras|Pouce|Doigt)/.test(m)?1:s((548-y)/112)
  neck[i]=s((356-y)/30)
  ao[i]=m.startsWith('Bras')?.24*s((467-y)/26):m.startsWith('Pantalon')?.2*s((626-y)/25)+.15*s((31-x)/29):m.startsWith('Botte')?.21*s((807-y)/21):m==='Tunique'?.16*s((369-y)/27)*s((47-x)/28):m.endsWith('Cou')?.17*s((349-y)/30):0
 }
 return function actor(g,u,v,size,yaw,phase,blend,time,mix=runMix){
 const start=performance.now()
 const {min,max,sin,cos,floor,ceil}=Math
 const bank=bankAngle*blend,head=lead*blend,bc=cos(bank)-1,bs=sin(bank),hc=cos(head)-1,hs=sin(head)
 const C=cos(yaw),S=sin(yaw),c=cos(pitch),s=sin(pitch)
 let target=Math.min(448,Math.max(192,Math.ceil(size*2.3/32)*32))
 if(h!==target){
  h=target;w=h*3/4;frame.width=w;frame.height=h
  pixels=ctx.createImageData(w,h);buf=pixels.data;D=new Float32Array(w*h);id=new Uint8Array(w*h)
 }
 const q=h/1080,base=h*.803
 let A=mix===1?run:walk,p=phase*60,l=floor(p),a=(1+l)*n,b=(1+(l+1)%60)*n,wb=(p-l)*blend,wa=blend-wb,wr=1-blend,breath=1.55*sin(time*2.1)*wr
 if(mix>0){
  const rp=((phase+.904)%1)*30,rl=floor(rp),ra=(1+rl)*n,rb=(1+(rl+1)%30)*n
  if(mix===1){a=ra;b=rb;wb=(rp-rl)*blend;wa=blend-wb}
  else{
   const f=p-l,r=rp-rl
   for(let j=0;j<n;j++)temp[n+j]=((1-f)*walk[a+j]+f*walk[b+j])*(1-mix)+((1-r)*run[ra+j]+r*run[rb+j])*mix
   A=temp;a=b=n;wb=0;wa=blend
  }
 }
 D.fill(-999);buf.fill(0)
 for(let i=0,j=0;i<count;i++,j+=6){
  let x=(wr*A[j]+wa*A[a+j]+wb*A[b+j])/32,y=(wr*A[j+1]+wa*A[a+j+1]+wb*A[b+j+1])/32-911.836,z=(wr*A[j+2]+wa*A[a+j+2]+wb*A[b+j+2])/32+12
  if(bank||head){
   const f=neck[i],t=upper[i],dz=z-(2+51*mix)*blend
   const xx=x+f*(hc*x+hs*dz)
   z+=f*(hc*dz-hs*x)
   x=xx+t*(bc*xx-bs*(y+398))
   y+=t*(bs*xx+bc*(y+398))
  }
  const d=C*z-S*x,yy=y+breath*min(1,max(0,(-y-370)/230))
  X[i]=w*.5+(C*x+S*z)*q;Y[i]=base+(c*yy+s*d)*q;Z[i]=c*d-s*yy
  let nx=wr*A[j+3]+wa*A[a+j+3]+wb*A[b+j+3],ny=wr*A[j+4]+wa*A[a+j+4]+wb*A[b+j+4],nz=wr*A[j+5]+wa*A[a+j+5]+wb*A[b+j+5]
  if(bank||head){
   const f=neck[i],t=upper[i],xx=nx+f*(hc*nx+hs*nz)
   nz+=f*(hc*nz-hs*nx)
   nx=xx+t*(bc*xx-bs*ny)
   ny+=t*(bs*xx+bc*ny)
  }
  const nd=C*nz-S*nx,nz2=c*nd-s*ny
  L[i]=types[i]>=7&&types[i]<=32?ny/16000:(-.37*(C*nx+S*nz)-.64*(c*ny+s*nd)+.68*nz2)*(nz2<0?-1:1)/16000
 }
 for(let f=0;f<F.length;f+=3){
  let i=F[f],j=F[f+1],k=F[f+2],x=X[i],y=Y[i],xx=X[j],yy=Y[j],xxx=X[k],yyy=Y[k]
  let left=ceil(min(x,xx,xxx)),right=floor(max(x,xx,xxx)),top=ceil(min(y,yy,yyy)),bottom=floor(max(y,yy,yyy))
  if(left>right||top>bottom)continue
  let dx=xx-x,dy=yy-y,ex=xxx-x,ey=yyy-y,det=dx*ey-dy*ex
  if(!det)continue
  const m=types[i],rgb=col[m]
  for(let r=top;r<=bottom;r++)for(let t=left;t<=right;t++){
   let U=((t-x)*ey-(r-y)*ex)/det,V=((r-y)*dx-(t-x)*dy)/det,W=1-U-V
   if(min(U,V,W)<-1e-6)continue
   let index=r*w+t,d=Z[i]*W+Z[j]*U+Z[k]*V
   if(d<D[index])continue
   D[index]=d;id[index]=m
   let z=L[i]*W+L[j]*U+L[k]*V,o=index*4
   if(m>=7&&m<=32){
    let dark=m===7||z<-.39;buf[o]=dark?104:146;buf[o+1]=dark?53:82;buf[o+2]=dark?31:50
   }else{
    let soft=max(0,min(1,(z+.12)/.58)),sh=(m>=33?.78+.13*soft+.135*z:.84+.12*soft+.06*z)-ao[i]*W-ao[j]*U-ao[k]*V
    buf[o]=rgb[0]*(sh+.08*(1-soft));buf[o+1]=rgb[1]*sh;buf[o+2]=rgb[2]*sh
    if(!m&&A[6*i+2]>512){
     let tx=floor(600+(A[6*i]*W+A[6*j]*U+A[6*k]*V)*.375),ty=floor(-2664+(A[6*i+1]*W+A[6*j+1]*U+A[6*k+1]*V)*.375)
     if(tx>=0&&tx<1200&&ty>=0&&ty<1100){let idx=4*(ty*1200+tx),weight=skin[idx+3]/255
      if(weight)for(let l=0;l<3;l++)buf[o+l]+=weight*(skin[idx+l]-buf[o+l])}
    }
   }
   buf[o+3]=255
  }
 }
 for(let j=w;j<D.length-w;j++)if(D[j]>-999){
  let dep=D[j]-min(D[j-1],D[j+1],D[j-w],D[j+w])
  const m=id[j],hair=m>=7&&m<=32
  if(dep>65||hair&&(id[j-1]<m||id[j-w]<m)){
   let alpha=dep>500?.74:hair?.43:.37
   let o=j*4
   buf[o]+=(78-buf[o])*alpha;buf[o+1]+=(40-buf[o+1])*alpha;buf[o+2]+=(25-buf[o+2])*alpha
  }
 }
 ctx.putImageData(pixels,0,0)
 let ratio=size/(780*q)
 g.drawImage(frame,u-w*ratio/2,v-base*ratio,w*ratio,h*ratio)
 return performance.now()-start
 }
}
