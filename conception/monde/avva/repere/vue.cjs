const fs=require('fs'),sharp=require('sharp'),h=fs.readFileSync('plans/h')
const size=1240,r=1240*.457,c=620,pt=(x,y,z)=>[c+r*(z-y)/Math.sqrt(2),c-r*(2*x+y+z)/Math.sqrt(6)]
let s='<svg width="1240" height="1440" xmlns="http://www.w3.org/2000/svg"><g font-family="DejaVu Sans" text-anchor="middle" fill="#ffffff">'
const text=(x,y,t,n,color='#ffffff')=>s+='<text x="'+x+'" y="'+y+'" font-size="'+n+'" font-weight="bold" fill="'+color+'">'+t+'</text>'
text(620,54,'AVVA   /   GLOBE A',28,'#ebcf98');text(620,117,'Carrefour 21',54)
let a=1/Math.sqrt(3)
for(let [n,v,col,dy,w] of [['Eau',[a,a,a],'#459cff',-36,112],['Feu',[-a,a,-a],'#ff684f',54,108],['Terre',[-a,-a,a],'#d99e6e',54,132],['Vapeur',[0,1,0],'#c4a4ff',53,151],['Bois',[0,0,1],'#59dc85',53,113],['Lave',[-1,0,0],'#ff8641',54,110],['21',[-a,a,a],'#ffdf76',0,0]]){
let [x,y]=pt(...v);y+=100
let j=Math.floor(Math.acos(v[1])*1024/Math.PI),i=Math.floor((Math.atan2(v[2],v[0])/Math.PI+1)*1024);console.log(n,x,y,h.readFloatLE((2048*j+i)*4))
if(w){s+='<circle cx="'+x+'" cy="'+y+'" r="13" fill="'+col+'" stroke="white" stroke-width="4"/><rect x="'+(x-w/2)+'" y="'+(y+dy-26)+'" width="'+w+'" height="52" rx="18" fill="#071221" opacity=".92"/>';text(x,y+dy+10,n,29)}
else{s+='<circle cx="620" cy="720" r="52" fill="none" stroke="#ffe498" stroke-width="3"/><circle cx="620" cy="720" r="40" fill="#071221" stroke="#ffd167" stroke-width="6"/>';text(620,733,'21',36,'#ffe498')}
}
text(620,1370,'Emplacement proposé  •  Eau, Feu et Terre',32,'#ffe498')
text(620,1414,'Vue centrée sur la face opposée à l’Air',25,'#b4c9d9')
sharp(fs.readFileSync('repere/g'),{raw:{width:size,height:size,channels:3}}).extend({top:100,bottom:100,left:0,right:0,background:'#071221'}).composite([{input:Buffer.from(s+'</g></svg>')}]).png().toFile('Avva-Carrefour-21-Globe-A.png')
