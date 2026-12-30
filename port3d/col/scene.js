function scene(rock){
const {cos:C,sin:S,PI,hypot:H,max,min,exp:E}=Math,T=2*PI
let seed=843, R=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296),ran=(a,b)=>a+(b-a)*R(),pick=a=>a[Math.floor(R()*a.length)]
let data=new Float32Array(4000000),len=0
function vertex(p,c,m){if(len+7>data.length){let d=new Float32Array(data.length*1.6);d.set(data);data=d}
 data[len++]=p[0];data[len++]=p[1];data[len++]=p[2];data[len++]=c[0];data[len++]=c[1];data[len++]=c[2];data[len++]=m}
function tri(a,b,c,k,m){vertex(a,k,m);vertex(b,k,m);vertex(c,k,m)}
function quad(a,b,c,d,k,m){tri(a,b,c,k,m);tri(a,c,d,k,m)}
const mul=(a,s)=>a.map(v=>v*s),add=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),unit=a=>mul(a,1/H(...a)),cross=([a,b,c],[d,e,f])=>[b*f-c*e,c*d-a*f,a*e-b*d],rgb=k=>[(k>>16)/255,(k>>8&255)/255,(k&255)/255]
const edge=z=>-5.62+.68*S(z*.65)+.39*C(z*1.8)+.22*S(z*3)-.12*z*z/(1+Math.abs(z))-.75*max(0,z-7)
const path=z=>-.7-.41*z-.57*max(0,-z-3.8)+1.15*S(.43*z+.42)
const dist=(x,z)=>min(Math.abs(x-path(z))*.92,x>-.8?Math.abs(z-.42*x-.58*S(x*.75)):H(x+.8,z))
const height=(x,z)=>.12*S(x*.81+z*.5)+.07*C(z*1.4-x*.45)-.061*z+.05*S(2*x+z)*S(z)+min(1,dist(x,z)*.35)**2*(.32+.26*C(x*.78)*S(z*.75)+.53*E(-((x-5)**2+(z+2)**2)/14)+.13*S(2*x-.6*z))
const ground=(x,z,h=0)=>[x,height(x,z)+h,z]
for(let j=0;j<109;j++){
 function p(i,k){let z=-19+k*.33;return ground(edge(z)+.33*i,z)}
 for(let i=0;i<85;i++)quad(p(i,j),p(i+1,j),p(i+1,j+1),p(i,j+1),[1,1,1],1)
}
function paving(x,y,z,w,h,d,m=2,col=0xa4927a,n=8){
 let a=ran(0,T),pts=Array.from({length:n},(_,i)=>{let b=a+T*(i+R()*.33)/n,r=ran(.82,1.14);return [C(b)*w*r,S(b)*d*r]}),prev,tilt=ran(-.25,.25),k=mul(rgb(col),ran(.83,1.14))
 for(let [s,t] of [[.82,-1.6],[1,.54],[.87,.91],[.59,1]]){
 if((m===2||m===7)&&h>2)tilt=.018;let ring=pts.map(([u,v])=>[x+u*s+(t*.11*w),y+h*(t+tilt*u/w+R()*(m===7?.025:.09)),z+v*s])
 if(prev)for(let i=0;i<n;i++){let j=(i+1)%n;quad(prev[i],prev[j],ring[j],ring[i],k,m)}
 prev=ring
 }
 for(let i=1;i<n-1;i++)tri(prev[0],prev[i],prev[i+1],k,m)
}
// The cliff is a continuous extension of the terrain, with the same rim vertices.
const placements=[
 [-3.59,.48,1.18,1.06,.165],
 [-4.96,-4.21,1.38,1.63,.19],
 [-4.85,4.72,.79,2.15,.135],
 [-5.16,-10.65,.91,1.14,.12],
 [3.86,-5.67,1.02,-1.49,.18],
 [4.72,5.08,1.21,.40,.16],
 [-.18,9.25,.78,-1.96,.14]
]
const ledges=[[-8.031309040805903,1.3177622601813008,-19,1.2608255083067343],[-8.741309040805902,0.011540192854993414,-19,1.12],[-6.949800436036148,1.1319968471274287,-18.28,1.1867028222372755],[-7.659800436036148,0.24186238635038393,-18.28,1.12],[-6.685732377219159,1.1468195143278173,-17.560000000000002,1.260033843028359],[-7.395732377219159,-0.8065664626721807,-17.560000000000002,1.12],[-6.658216771075714,1.321349301631191,-16.840000000000003,1.2979412398999557],[-7.368216771075714,0.4708835498938351,-16.840000000000003,1.12],[-6.860245680280568,1.466998413705618,-16.120000000000005,1.1174140150798486],[-7.570245680280568,-0.09259497577568787,-16.120000000000005,1.12],[-7.416843079302883,1.3541963739791962,-15.400000000000004,1.483452035053633],[-8.126843079302883,0.3996024105051612,-15.400000000000004,1.12],[-7.024806722247954,1.3110424984127156,-14.680000000000003,0.905335561814718],[-7.734806722247954,0.5342694827049836,-14.680000000000003,1.12],[-6.767242728749054,1.2641277384542904,-13.960000000000003,1.4210197841143235],[-7.477242728749054,-0.24266381847029095,-13.960000000000003,1.12],[-7.6178824470098645,0.9677340542185289,-13.240000000000002,1.4696543487114833],[-8.327882447009864,0.4311929876017553,-13.240000000000002,1.12],[-7.897056713472362,0.9978470362615559,-12.520000000000001,1.4022278916230426],[-8.607056713472362,-0.04317145676493883,-12.520000000000001,1.12],[-7.6447665506145475,0.9082380292765504,-11.8,1.1903375693736598],[-8.354766550614547,-0.24196322386938274,-11.8,1.12],[-7.344204594102246,0.7746903063398691,-11.08,1.2830835902458058],[-8.054204594102247,-1.0462319263774065,-11.08,1.12],[-6.525412043725931,0.8035214552278247,-10.36,1.5020887455297633],[-7.235412043725931,-0.6052233310048853,-10.36,1.12],[-6.4254738017518145,0.7010642701613672,-9.639999999999999,0.8946429407736286],[-7.1354738017518144,-0.23877346677305678,-9.639999999999999,1.12],[-6.781630230530644,0.72260432444661,-8.919999999999998,1.4649727270333097],[-7.491630230530644,-0.16024605236799427,-8.919999999999998,1.12],[-5.988428613139136,0.65892203288512,-8.199999999999998,1.183635832122527],[-6.698428613139136,0.03813456626968037,-8.199999999999998,1.12],[-5.330730887807388,0.537754172945546,-7.479999999999998,1.0950406918628142],[-6.0407308878073875,-0.08513006288356895,-7.479999999999998,1.12],[-5.469215986601343,0.5007710537738985,-6.759999999999998,0.9730909813335166],[-6.179215986601343,-0.41571032892392257,-6.759999999999998,1.12],[-5.592922399916763,0.5100313181342981,-6.039999999999998,1.0449551461217925],[-6.302922399916763,-0.1488687560794446,-6.039999999999998,1.12],[-6.206488744182635,0.6711000439703909,-5.3199999999999985,1.0229609335726126],[-6.916488744182635,0.26178309785132114,-5.3199999999999985,1.12],[-6.474897115007858,0.590891652864697,-4.599999999999999,1.5546149240387606],[-7.184897115007858,-0.10974745004129183,-4.599999999999999,1.12],[-5.841107055843543,0.502064282145835,-3.879999999999999,1.5207470621308312],[-6.551107055843543,-1.2093148356708516,-3.879999999999999,1.12],[-6.105113546775796,0.4878476553350408,-3.1599999999999993,1.4017801879672334],[-6.815113546775796,-0.34968237750831044,-3.1599999999999993,1.12],[-6.749803306810167,0.16082250577847867,-2.4399999999999995,1.0321245684241875],[-7.459803306810167,-0.8036178529496922,-2.4399999999999995,1.12],[-6.483260517206784,0.24640895288593745,-1.7199999999999995,1.2326974283857273],[-7.193260517206784,-0.39228012207739393,-1.7199999999999995,1.12],[-6.141181974603981,0.37922450595260315,-0.9999999999999996,1.2915674819936975],[-6.851181974603981,-0.9607361238384176,-0.9999999999999996,1.12],[-5.502742820135695,0.4819548364611079,-0.2799999999999996,1.0527244638977573],[-6.212742820135695,-0.9709651037423201,-0.2799999999999996,1.12],[-4.887231421282888,0.40349274052357975,0.4400000000000004,1.0429736605053768],[-5.5972314212828875,-0.5355946514191601,0.4400000000000004,1.12],[-5.425127541846504,0.33449517582260135,1.1600000000000004,1.3669554412318394],[-6.135127541846504,-0.3742186636785423,1.1600000000000004,1.12],[-5.568754977987735,0.26601665833446786,1.8800000000000003,1.5602897897502408],[-6.278754977987735,-1.2266389477863573,1.8800000000000003,1.12],[-4.893108808533212,0.08652321948034247,2.6000000000000005,1.4008458352414892],[-5.603108808533212,-0.5277262643136318,2.6000000000000005,1.12],[-5.030545961003174,-0.005013391755169572,3.3200000000000003,1.218136383644305],[-5.740545961003174,-1.0662011250179475,3.3200000000000003,1.12],[-5.483932602176286,-0.11177110629475928,4.04,0.9708374489052221],[-6.193932602176286,-0.9691641903141823,4.04,1.12],[-6.02732446482676,-0.0677240086521067,4.76,1.0124327842285856],[-6.73732446482676,-1.2026177429582043,4.76,1.12],[-6.883675712769941,-0.1002358784141335,5.4799999999999995,0.894983413326554],[-7.593675712769941,-1.0059342295291218,5.4799999999999995,1.12],[-6.708889866373701,-0.17480664769284893,6.199999999999999,1.3210221616690978],[-7.418889866373701,-1.1084777178811338,6.199999999999999,1.12],[-6.344925142349431,-0.20955216291194612,6.919999999999999,1.2135731877340004],[-7.054925142349431,-0.9159586589301174,6.919999999999999,1.12],[-7.048614346315178,-0.5119254325873857,7.639999999999999,0.8542965142568573],[-7.758614346315178,-1.8190301344342235,7.639999999999999,1.12],[-7.2762288391092484,-0.5839560330160221,8.36,0.8697575594810769],[-7.986228839109248,-1.9704022626824935,8.36,1.12],[-6.9091221108482905,-0.6377232470669436,9.08,1.4458216684078797],[-7.6191221108482905,-1.2721903372862036,9.08,1.12],[-6.618873667543166,-0.694146018879128,9.8,1.0401736440462992],[-7.328873667543166,-1.8465797818765166,9.8,1.12],[-5.924471947249194,-0.5909193551425957,10.520000000000001,1.1629622786631808],[-6.634471947249194,-2.515637551385643,10.520000000000001,1.12],[-5.971690538860314,-0.5396397164652349,11.240000000000002,1.1655698850331828],[-6.681690538860314,-1.3303125234136584,11.240000000000002,1.12],[-6.75879881509819,-0.6586309409671212,11.960000000000003,1.287506827688776],[-7.46879881509819,-1.375136421822825,11.960000000000003,1.12],[-6.519751212574975,-0.7439739728652484,12.680000000000003,1.5514310541702434],[-7.229751212574975,-1.911128545322324,12.680000000000003,1.12],[-6.262600656441957,-0.7894348313302628,13.400000000000004,0.886292626275681],[-6.972600656441957,-2.567598736324989,13.400000000000004,1.12],[-6.811475461844892,-0.800337879416297,14.120000000000005,0.8586032513109967],[-7.521475461844892,-1.5278956498771414,14.120000000000005,1.12],[-7.2582069047477065,-0.7526821255211096,14.840000000000005,0.8718308133399114],[-7.968206904747706,-1.3603980551187265,14.840000000000005,1.12],[-8.018652803136304,-0.8134521037903082,15.560000000000006,0.8939189044339582],[-8.728652803136303,-1.8107007156875383,15.560000000000006,1.12]],bushes=[[-6.675951975578557,-3.2270170513178025,-7.619623323203996],[-7.995017588442089,-1.1916196856832242,-9.487111442023888],[-7.272281304596533,-1.308664313737459,-5.509091977030039],[-7.95594952641042,-1.6943700258722898,-9.654360457090661],[-6.719060891445333,-2.0471427792698296,-3.391927291173488],[-6.2501542439480495,-1.0934231385200897,-7.377965446095914],[-6.822895396114219,-2.0558598348064283,-7.112754319095984],[-6.721683185441174,-3.447012213976727,-8.123381525278091],[-6.708117331577245,-3.189320569175163,1.0719196249265224],[-8.20405353134809,-3.453719456760853,-8.662747284164652],[-7.138569941990418,-1.2090868821579044,-3.4055663268081844],[-6.707873781451985,-3.241406705846727,-0.18901379429735243],[-7.22110980872635,-1.527520921461296,-3.676896031945944],[-6.547058895055878,-3.106782090331983,1.8086884962394834],[-6.756492287017493,-2.9755896150183707,3.5817458911333233],[-7.0066464743958345,-2.7825695402158686,-6.74645947245881],[-6.252114483418177,-3.142283960106484,0.048224512254819274],[-7.882144335845528,-2.8171241738505657,5.478846953017637],[-7.921468275199623,-2.5213368659160724,6.861691364087164],[-6.789360399739854,-2.903457212414522,4.601446824381128],[-6.977523780127808,-0.9601842137077573,-3.311884507071227],[-6.451439049202085,-1.6878658324190425,2.321341478731483],[-6.23197382257809,-2.299657988028163,3.0610886856447905],[-7.292181003307563,-2.0938184484303486,-5.330190974287689],[-6.810121315250289,-3.0867045541793066,3.881295090774074],[-5.760121530581789,-2.044595943334286,2.6244406655896455],[-6.9017527427480685,-1.8927292396117714,3.8302821195684373],[-5.952256886256962,-3.706565406292146,0.6968680254649371],[-8.071481655923602,-2.628962221021694,-9.096533103846014],[-7.876909802754082,-2.5713499553638117,-2.7481878977268934],[-7.260006807174353,-1.2173092258199685,-9.671639934880659],[-7.530930517745833,-4.07119017650863,4.90293321153149]]
const rocks=placements.flatMap(([x,z,s,a,bury])=>[x,height(x,z)+s*.488833-bury,z,s,C(a),S(a)])
function block(x,y,z,s,a){rocks.push(x,y,z,s,C(a),S(a))}
// Top surfaces positioned relative to the old steps. Placement coordinates are
// the centres of the GLB, whose local vertical extent is [-.489,.425].
for(let i=0;i<ledges.length;i+=2){
 const [x,y,z,w]=ledges[i],[X,Y,,W]=ledges[i+1],j=i/2
 const b=1.14*w+.13+.13*C(j*1.72)
 const shift=min(0,edge(z)-(x-.45))
 block(x+shift,y-.232*b+.15*S(j*1.5),z,b,1.52+1.66*S(3.83*j+.35))
 const s=1.94+.49*C(j*2.7)+.12*S(j)
 block(X+shift,Y-.355*s,z,s,.29+1.75*C(j*2.2))
 if(j%2===0){
 const t=2.88+.48*S(j*1.7)
 block(X+shift-.14,height(x,z)-2.94,z,t,-1.23+1.42*C(j*.79))
 }
 if(j%4===1)block(X+shift-.4,height(x,z)-5.02,z,4.05+.43*C(j),.25+j*1.67)
}
for(let [x,y,z] of bushes)block(x+.55,y-.68,z,1.86+.33*C(z*5),z*2.66)
// A descending stack behind the stream.
for(let i=0;i<11;i++)block(-13.85-.24*S(i),3.15-1.38*i,-6.5+.32*C(4*i),3.42+.4*C(i),1.46+i*2.23)
scene.rocks=new Float32Array(rocks)
// Preserve the original paving and vegetation seeds independently of the rocks.
seed=3305347634
for(let i=-13;i<14;i++){
 let z=i*.96,x=path(z)+ran(-.38,.38)
 if(R()>.22)paving(x,height(x,z)-.09,z,ran(.39,.75),.16,ran(.29,.49),3,0xdbc0a0)
 if(i>1){x=i;z=.42*x+.58*S(x*.75)+ran(-.32,.32);paving(x,height(x,z)-.11,z,.55,.18,.39,3,0xd7b899)}
}
function tube(points,radii,col,n=9,m=4){
 let prev,u=[1,0,0]
 for(let i=0;i<points.length;i++){
 let axis=unit(sub(points[min(i+1,points.length-1)],points[max(i-1,0)]))
 if(Math.abs(axis[0])>.98&&!i)u=[0,0,1]
 let v=unit(cross(axis,u));u=unit(cross(v,axis))
 let ring=[]
 for(let j=0;j<n;j++){
 let t=j*T/n,r=radii[i]*(1+.1*S(5*t+i*.27)+.05*S(8*t))
 ring.push(add(points[i],add(mul(u,r*C(t)),mul(v,r*S(t)))))
 }
 if(prev)for(let j=0;j<n;j++){let l=(j+1)%n;quad(prev[j],prev[l],ring[l],ring[j],mul(col,.9+.14*S(j*34)),m)}
 prev=ring
 }
}
const tx=6.38,tz=-3.87,scaleTree=6.18
const ramp=t=>{t=min(1,max(0,t));return t*t*(3-2*t)}
const transform=([x,y,z],normal=false)=>{
 if(normal)return [x,y,z]
 let r=H(x,z),f=ramp((-y-.12)/.28)*ramp((r-.19)/.39)
 let X=tx+x*scaleTree,Z=tz+z*scaleTree
 let shrink=f*.20*ramp((3.72-dist(X,Z))/3.34)
 X-=x*scaleTree*shrink;Z-=z*scaleTree*shrink
 let Y=height(tx,tz)+(y+.54)*scaleTree
 if(f>0){
 const base=height(X,Z),offset=(y+.546)*scaleTree
 let buried=offset*(1-.38*ramp((r-.42)/.42))-.055
 Y+=f*(base+buried-Y)
 }
 return [X,Y,Z]
}
let leafSeed=123
function rand(){leafSeed=(Math.imul(leafSeed,1664525)+1013904223)>>>0;return leafSeed/4294967296}
function spray(p,r,bright,mat,rad){
 let a=rand()*T,lean=(rand()-.41)*2.65
 let side=[C(a),0,S(a)],up=[S(a)*S(lean),C(lean),-C(a)*S(lean)]
 let roll=(rand()-.5)*1.99
 let h=add(mul(side,C(roll)),mul(up,S(roll))),v=add(mul(up,C(roll)),mul(side,-S(roll)))
 let size=r*(.71+.52*rand())
 function put(i,j){
 let q=add(p,add(mul(h,(i-.5)*size),mul(v,(.5-j)*size*.6124)))
 vertex(q,[i,j,bright*(1.12-.29*j)],mat)
 }
 put(0,0);put(1,0);put(0,1);put(0,1);put(1,0);put(1,1)
}
function mass(point,rx,ry,rz,count,width,mat){
 for(let i=0;i<count;i++){
 let t=rand()*T,s=rand()*2-1,k=Math.sqrt(1-s*s),radius=rand()**.34
 let p=add(point,[rx*radius*k*C(t),ry*radius*s,rz*radius*k*S(t)])
 let b=(mat===16?.79:.87)+.28*s*radius+.15*(rand()-.5)-.12*radius*k*C(t)
 spray(p,width,b,mat)
 }
}
const beginTree=len
const caps=[
 [-.29,.521,.125,1.31,.84,1.06],[-.275,.56,-.276,1.28,.86,1.02],[.285,.68,-.258,1.72,1.14,1.44],
 [-.62,.54,.19,1.34,.66,.82],[-.65,.66,-.39,1.44,.89,1.23],
 [.54,.62,-.13,1.56,.94,1.3],[.185,.79,-.56,1.18,.67,.91],
 [-.44,.55,.44,1.05,.62,.82]
]
for(let [x,y,z,a,b,c] of caps){
 let p=transform([x,y,z])
 mass(p,a,b,c,885,.35,16)
 for(let j=0;j<6;j++){
 const t=j*2.4+x*6
 mass(add(p,[a*C(t)*.85,b*(rand()-.48),c*S(t)*.84]),.44+rand()*.32,.23+rand()*.32,.48,161,.32,16)
 }
}
const endTree=len
scene.height=height;scene.edge=edge;scene.transform=transform
for(let [x,z,h] of [[-11.65,-6.35,3.8]]){
 seed=1793559119
 for(let i=0;i<20;i++){
 let a=x+ran(.82,.92)+(i-10)*.048,b=z-.91+i*.089,w=ran(.115,.155)
 let col=mul(rgb(0xc8faff),ran(.74,1))
 let curve=t=>[a-1.8+1.8*(1-Math.exp(-t*12))+t*(.84+i*.02),h+.41-(h+17)*t*t,b+.06*S(i*5)*t]
 for(let j=0;j<14;j++){
 let l=curve(j/14),k=curve((j+1)/14)
 quad(l,add(l,[.126,0,w*1.45]),add(k,[.126,0,w*1.45]),k,col,8)
 }
 }
}
function tuft(x,z,w,h,a){
 let dx=C(a)*w*.5,dz=S(a)*w*.5
 let lean=(rand()-.5)*.24
 function put(i,j){
 let X=x+dx*(2*i-1)+lean*(1-j),Z=z+dz*(2*i-1)
 vertex(ground(X,Z,h*(1-j)-.035),[i,j,h],19)
 }
 put(0,0);put(1,0);put(0,1);put(0,1);put(1,0);put(1,1)
}
for(let i=0;i<5800;i++){
 let z=ran(-10,9),x=ran(-6.5,11),d=dist(x,z)
 if(x<edge(z)||d<ran(1.19,1.98))continue
 let l=ran(.07,.25)*min(1,d-.8)
 for(let j=0;j<25;j++)R()
 tuft(x,z,.22+l,l+.06,rand()*T)
}
for(let i=0;i<16500;i++){
 const x=rand()*20-6,z=rand()*23-12,d=dist(x,z),r=H(x-tx,z-tz)
 if(x<edge(z)+.24||d<1.12)continue
 if(d<1.67||r>2&&r<5.7&&rand()<.26){
 let w=.22+.32*rand(),a=rand()*T
 tuft(x,z,w,w*(.38+.32*rand()),a)
 if(rand()<.44)tuft(x,z,w*.81,w*.52,a+1.57)
 }
}
for(let i=0;i<2700;i++){let a=rand()*T,r=2.15+rand()*3.24,x=tx+r*C(a),z=tz+r*S(a);if(dist(x,z)>1.35)tuft(x,z,.35+.28*rand(),.22+.22*rand(),rand()*T)}
leafSeed=1984976525
let beds=[[-4.8,1.4],[-4.1,1.55],[-3.4,1.98],[-5.3,-4.6],[-4.9,-4.1],[-1.95,-3.4],[-2.2,-4.2],[1.84,-2.8],[2.25,-3.7],[3.3,-6.2],[4,-6.7],[.3,4.3],[.6,4.85],[.95,5.25],[5.3,4.45],[6,4.68],[7,4.9],[8.1,-.38],[-1,7.2],[-1.65,7.7],[-5.3,5.9],[6.8,-6.9],[6.3,-7.3],[7.2,-7.8]]
for(let i=0;i<beds.length;i++){
 let [x,z]=beds[i]
 let p=ground(x,z),c=rgb(pick([0xfffaf1,0xfffcdd,0xffc526,0xf091ad,0xfff9d1]))
 if(i%4===0)for(let j=0;j<17;j++){
 let a=j*2.4,l=ran(.36,.96),dir=[C(a)*l,0,S(a)*l],k=rgb(pick([0x558322,0x99ac25,0x85a631]))
 function tip(f,w){return add(p,add(mul(dir,f),[-S(a)*w,l*(1.9*f-1.6*f*f),C(a)*w]))}
 for(let f=.05;f<.98;f+=.105)for(let side of [-1,1])tri(tip(f,0),tip(f+.14,0),tip(f+.13,side*.18*(1-f*f)),mul(k,.52+f*.79+side*.12),6)
 }
 for(let j=0;j<10;j++){
 let b=ground(x+ran(-.46,.46),z+ran(-.64,.64)),q=add(b,[ran(-.11,.11),ran(.19,.42),.04])
 quad(b,add(b,[.022,0,0]),add(q,[.016,0,0]),q,rgb(0x526d21),6)
 for(let a=0;a<6;a++){
 let t=a*T/6,r=.082
 let pt=(s,l,h)=>add(q,[C(t+l)*r*s,h-S(t+l)*r*s*.25,S(t+l)*r*s])
 quad(q,pt(.74,-.49,.02),pt(1,0,.03),pt(.74,.49,.02),c,9)
 }
 tri(add(q,[-.04,.04,.01]),add(q,[.05,.05,.01]),add(q,[0,.02,.05]),rgb(0xffa500),9)
 }
}
// Pick a vertex on the outer face of the actual transformed GLB at each
// attachment. All child tufts overlap the central tuft, which intersects it.
const vs=new Float32Array(rock.vertices.buffer,rock.vertices.byteOffset,rock.vertices.byteLength/4)
function anchor(y,z){
 let best=Infinity,at
 for(let i=42;i<rocks.length-66;i+=6){
 const [x,h,b,s,c,t]=rocks.slice(i,i+6)
 if(Math.abs(b-z)>s+.52||Math.abs(h-y)>.52*s+.52)continue
 for(let j=0;j<vs.length;j+=8){
 const Z=b+s*(c*vs[j+2]-t*vs[j]),Y=h+s*vs[j+1]
 if(Math.abs(Z-z)>.52||Math.abs(Y-y)>.53)continue
 const X=x+s*(c*vs[j]+t*vs[j+2]),score=X+2.6*((Z-z)**2+(Y-y)**2)
 if(score<best){best=score;at=[X,Y,Z]}
 }
 }
 return at
}
function clump(p,r,k){
 mass(p,r*.86,r*.72,r*.88,Math.ceil(36*r+8),r*1.52,17)
}
seed=81378
const used=[]
for(let [x,y,z] of bushes){
 let p=anchor(y*.76,z)
 if(!p||used.some(q=>H(...sub(q,p))<1.28))continue
 used.push(p.slice())
 let r=ran(.27,.47),k=rgb(pick([0x708931,0x597927,0x537a39,0x78972c]))
 const wood=rgb(0x684d34),root=add(p,[.06,0,0]),joint=add(p,[.06*r,.21*r,.08*r])
 p=add(p,[.17*r,.53*r,.14*r])
 tube([root,joint,p],[.19*r,.126*r,.068*r],wood,7)
 clump(p,r*.86,k)
 for(let i=0;i<6;i++){
 let a=i*2.4
 const tip=add(p,[r*(ran(-.54,.18)+.51*S(a)),.52*r*S(2*a),.81*r*C(a)])
 tube([joint,add(joint,mul(sub(tip,joint),.57)),tip],[.085*r,.055*r,.03*r],wood,6)
 clump(tip,r*ran(.48,.73),mul(k,ran(.83,1.14)))
 }
}
scene.anchors=used
 quad([-1,-1,0],[1,-1,0],[1,1,0],[-1,1,0],[1,1,1],11)
 const sorted=new Float32Array(len)
 sorted.set(data.subarray(0,beginTree))
 sorted.set(data.subarray(endTree,len),beginTree)
 sorted.set(data.subarray(beginTree,endTree),len-endTree+beginTree)
 scene.tree=(endTree-beginTree)/7
 return sorted
}
function decodeRock(raw){
 const view=new DataView(raw.buffer,raw.byteOffset,raw.byteLength)
 const size=view.getUint32(12,true),meta=JSON.parse(new TextDecoder().decode(raw.subarray(20,20+size)))
 const bin=28+size,bytes=k=>{const b=meta.bufferViews[k];return raw.subarray(bin+b.byteOffset,bin+b.byteOffset+b.byteLength)}
 return {vertices:bytes(2),indices:bytes(1),image:bytes(0),count:meta.accessors[0].count}
}
function trunkGeometry(bin){
 const vs=new Float32Array(bin.buffer,bin.byteOffset+48000,5443*8).slice()
 for(let i=0;i<vs.length;i+=8){
  vs.set(scene.transform(vs.subarray(i,i+3)),i)
  vs.set(scene.transform(vs.subarray(i+3,i+6),true),i+3)
 }
 return {vs,idx:new Uint16Array(bin.buffer,bin.byteOffset,24000)}
}
const vertex=`#version 300 es
in vec3 pos,col;
in vec2 texcoord,spin;
in vec4 placement;
uniform float instanced;
out vec2 uvRock;
in float mat;
uniform vec4 axes;
uniform vec2 scale;
uniform vec3 eye;
out vec2 screen;out vec3 p,c;
out float m,depth;
void main(){
 screen=pos.xy;p=pos;c=col;m=mat;
 if(mat==11.){gl_Position=vec4(pos.xy,.999,1.);depth=-48.;return;}
 uvRock=texcoord;
 if(instanced>1.5){m=18.;}else if(instanced>.5){
 mat3 rot=mat3(spin.x,0.,-spin.y,0.,1.,0.,spin.y,0.,spin.x);
 p=placement.xyz+placement.w*(rot*pos);c=rot*col;m=(placement.x< -11.8&&placement.z< -4.&&placement.z> -9.)?15.:13.;
 }
 vec3 q=p-eye;
 vec2 r=vec2(dot(q.xz,axes.xy),dot(q.xz,vec2(-axes.y,axes.x)));
 depth=r.y*axes.w+q.y*axes.z;
 gl_Position=vec4(vec2(r.x,q.y*axes.w-r.y*axes.z)*scale+vec2(0,-.14),-depth*.019,1.);screen=gl_Position.xy;
}`
const fragment=`#version 300 es
precision highp float;
in vec2 screen;in vec3 p,c;
in vec2 uvRock;
uniform sampler2D rockMap,barkMap,sprigMap,tuftMap;
in float m,depth;
out vec4 outColor;
uniform vec4 axes;
uniform sampler2D panorama;
uniform float oak;
uniform vec3 avatar;
uniform vec2 scale;
uniform sampler2D grain;
uniform sampler2D shadow;
float N(vec2 uv){return texture(grain,uv/256.).r;}
float f(vec2 u){return .5*N(u)+.27*N(u*2.35)+.15*N(u*5.)+.08*N(u*13.);}
float sat(float v){return clamp(v,0.,1.);}
vec3 distant(vec2 coord){
 float u=.796+atan(axes.y,axes.x)/3.14159265+coord.x*.027/scale.x;
 float ysky=clamp(.52-coord.y*.068/scale.y+(axes.z-.57)*.8,.002,.998);
 float w=fract(u)*.88;
 vec3 sky=mix(texture(panorama,vec2(w+.12,ysky)).rgb,texture(panorama,vec2(w-.76,ysky)).rgb,smoothstep(.76,.88,w));
 vec3 mountains=mix(sky*vec3(.79,.88,.92),vec3(.73,.88,.86),smoothstep(.06,1.2,-coord.y)*.8);
 return mix(mountains,vec3(.70,.854,.844),.105+.045*smoothstep(.15,.83,ysky));
}
void main(){
 if(m==11.){outColor=vec4(distant(screen),1.);
 return;
 }
 if((m==15.||m==8.)&&dot(vec2(-12.23,-6.5),vec2(-axes.y,axes.x))>3.)discard;
 if(depth>4.99&&(m==7.||m==8.||p.x< -9.85&&m!=13.&&m!=14.&&m!=17.))discard;
 vec4 blade=vec4(0.);
 if(m>18.5){
 blade=texture(tuftMap,c.xy);
 if(blade.a<.42)discard;
 }
 vec4 sprig=vec4(0.);
 if(m>15.5&&m<17.5){
 sprig=texture(sprigMap,c.xy);
 if(sprig.a<.42)discard;
 }
 if(oak>1.5){outColor=vec4(0.);return;}
 float alpha=1.;
 vec3 rel=p-avatar;
 float front=dot(rel.xz,vec2(-axes.y,axes.x))*axes.w+rel.y*axes.z;
 if(oak>.5&&front>1.5){
 float radius=length(vec2(dot(rel.xz,axes.xy),rel.y*axes.w-dot(rel.xz,vec2(-axes.y,axes.x))*axes.z-.75));
 alpha=mix(1.,smoothstep(1.22,3.32,radius),smoothstep(1.5,2.,front));
 
 }
 vec3 n=normalize(cross(dFdx(p),dFdy(p)));
 vec2 a=p.xz,b=a+vec2(.31,1.3)*p.y;
 float x=p.x,z=p.z,y=p.y;
 float sun=dot(n,normalize(vec3(-.6,.89,.24)));
 float l=f(b*2.2),fine=f(b*18.),g=f(a*.57);
 float dap=f(a*.91+vec2(.13,.41));
 float shade=smoothstep(.37,.658,g*.42+dap*.58+.083*exp(-dot(a,a)*.048));
 float road=0.;
 float foot=1.-.6*exp(-dot(rel.xz*vec2(1.7,3.8),rel.xz*vec2(1.7,3.8)));
 vec3 v=c;
 if(m<1.5||m>18.5){
 float d=min(abs(x+.7+.41*z+.57*max(0.,-z-3.8)-1.15*sin(.43*z+.42))*.92,x>-.8?abs(z-.42*x-.58*sin(x*.75)):length(a+vec2(.8,0)));
 d+=.56*(l-.5)+.39*(fine-.5)+.31*(g-.5);
 vec3 dirt=mix(vec3(.73,.586,.444),vec3(.976,.862,.707),sat(1.03-.42*d+.88*(l-.5)+.54*(fine-.5)));
 vec3 grass=mix(vec3(.25,.414,.186),vec3(.73,.786,.265),sat(.285+.95*(g-.5)+.54*(fine-.5)+l*.48));
 v=mix(dirt,grass,smoothstep(1.34,1.46,d))*(.84+.27*l+.2*(fine-.5));
 road=1.-smoothstep(1.29,1.49,d); v*=foot;
 if(m>18.5){
 float t=smoothstep(.04,.71,1.-c.y);
 sun=.78;
 v=mix(v,mix(grass,blade.rgb,.69)*(.87+.16*l),t);
 road*=1.-t;
 }
 }else if(m>17.5){
 v=texture(barkMap,uvRock).rgb;
 sun=dot(normalize(c),normalize(vec3(-.6,.89,.24)));
 }else if(m>15.5){
 v=sprig.rgb*c.z*vec3(.87,.96,1.)*(m==16.?mix(.76,1.05,smoothstep(6.,8.8,p.y)):1.);
 sun=.84;
 }else if(m==13.||m==15.){
 v=texture(rockMap,uvRock).rgb;
 v*=mix(vec3(1.),vec3(1.14,1.085,1.022),smoothstep(.38,.93,normalize(c).y));
 sun=dot(normalize(c),normalize(vec3(-.6,.89,.24)));
 }else if(m==14.){
 float leaf=f(p.xz*13.+p.y*6.);
 v*=.65+.54*leaf+.48*smoothstep(.43,.64,fine);
 sun=.65+.1*sun;
 }else if(m==2.||m==7.){
 float edge=sin(z*4.4+x*.6+y*.23+.57*l)*.5+.5;
 float seam=smoothstep(.94,1.,edge);
 float stripe=f(vec2(2.4*z+.25*y+.31*l, y*.91+x));
 v=mix(vec3(.345,.34,.402),vec3(.813,.656,.49),smoothstep(.2,.8,stripe+.16*(l-.5)));
 v*=.85+.22*fine-.25*seam;
 v=mix(v,vec3(.52,.61,.143)*(.61+fine*.66),smoothstep(.72,.93,.53*l+.39*fine+.36*n.y+.18*step(-.22,y)+.26*step(.97,c.b)));
 }else if(m==3.){
 vec2 st=vec2(x+z*.6,y+z*.26);
 float streak=f(st*vec2(4.,1.2)+l);
 v*=.64+.5*l+.46*(fine-.5)+.29*streak;
 v*=1.-.35*smoothstep(.72,.83,streak);
 if(m==3.){v*=.975;road=.92;} 
 }else if(m==12.){
 vec2 root=a-vec2(5.39,-1.75);
 float t=length(root),j=atan(root.y,root.x)*9.+.34*sin(t*4.)+.7*l;
 float grainy=f(vec2(j*2.7,t*1.6));
 float moss=smoothstep(.83,1.14,.76*c.g+.48*l+.46*fine+.08*sin(3.*t+j*.34));v.g=v.r*.68;
 v*=.49+grainy*.96+.43*(fine-.5);
 v=mix(v,mix(vec3(.24,.364,.088),vec3(.69,.76,.192),sat(l*.88+fine-.46)),moss);
 shade=.3+.65*shade;
 }else if(m==4.){
 float bark=f(vec2((x+z*.79)*8.+sin(y*2.)+.82*l,y*1.6));
 v*=.41+bark*1.21+.53*(fine-.5);
 v=mix(v,vec3(.42,.54,.11)*(.5+l),smoothstep(.72,1.17,n.y*.51+l*.7+.32*fine));
 }else if(m==5.){
 v*=.51+l*.87+.66*(fine-.5);
 }else if(m==6.||m==9.){
 sun=.62+(.5-l)*.4;v*=.86+.33*l;
 }else if(m==8.){
 v*=.82+.31*N(vec2((x+z)*17.,y*.4));sun=.9;
 }else if(m==10.){sun=.46+.42*sun;shade=1.;}
 vec2 uv=(vec2(512.5)+36.*(a+vec2(.67,-.26)*y))/1024.;
 if((m<7.||m>18.5) && min(uv.x,uv.y)>.01&&max(uv.x,uv.y)<.99){
 float occ=0.;
 for(int i=-1;i<=1;i+=2)for(int j=-1;j<=1;j+=2){
 float dh=(texture(shadow,uv+vec2(float(i),float(j))*.0022).r*255.-75.)/18.-y;
 occ+=smoothstep(.056,.2,dh);
 }
 shade*=1.-occ*.164;
 }
 float ambient=.72+.3*max(0.,sun);
 shade=mix(shade,.43+.57*shade,road*.67);
 v*=mix(vec3(.58,.706,.88),vec3(1.085,1.023,.925),shade)*ambient;
 v+=vec3(.077,.059,.028)*pow(max(sun,0.),3.)*shade;
 if(m==10.)v*=vec3(.97,.92,.89);
 if(m==8.)v=mix(vec3(.31,.67,.68),vec3(.87,.968,.95),.5+.34*N(vec2((x+z)*14.,y*.32))+.23*l);
 float fog=.062*max(0.,-depth-5.)+.32*max(0.,-y-.72)+.079*max(0.,-x-7.5);
 if(m==8.)fog*=.47; float mist=1.-exp(-fog);
 v=mix(v,mix(vec3(.32,.649,.702),vec3(.756,.909,.88),mist)+.064*(g-.5),mist);
 if((x< -8.&&m!=13.&&m!=14.&&m!=17.)||m==8.||m==7.||m==15.){
 float fade=max(smoothstep(-1.,5.,depth),smoothstep(3.2,11.,-y+.48*g));
 vec3 base=distant(screen);
 v=mix(v,base,(m==7.||m==8.?1.:smoothstep(8.,9.85,-x))*max(fade,m==8.?.02:.23));
 }
 outColor=vec4(v,alpha);
}`
function textureData(){
 let s=453
 return Uint8Array.from({length:65536},()=>((s=Math.imul(s,1664525)+1013904223>>>0)>>>24))
}
