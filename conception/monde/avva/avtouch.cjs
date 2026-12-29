const fs=require('fs'),h=fs.readFileSync('plans/h'),map=Buffer.alloc(1024*512)
for(let j=0;j<map.length;j++)map[j]=Math.min(255,Math.max(0,128+Math.floor(h.readFloatLE(((j>>10)*4096+(j%1024)*2)*4)*105)))
const html=`<!doctype html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Avva · Globe A</title><style>
*{box-sizing:border-box}body{margin:0;display:grid;place-items:center;min-height:100svh;background:#071221;color:#faf3e6;font:16px system-ui;text-align:center}canvas{touch-action:none;width:min(100vw,61svh);cursor:grab}h1{font:32px Georgia;margin:6px}small{color:#ecc888;letter-spacing:3px}section{padding:10px}p{color:#c6d9e8;margin:8px}button{border:1px solid #53677d;background:#11263b;color:white;padding:11px 15px;border-radius:20px;margin:4px;font:bold 16px system-ui}button.active{background:#ffde9e;color:#071221}label{display:block;padding:10px}input{accent-color:#ffc876}@media(orientation:landscape){body{grid-template-columns:1fr 1fr}canvas{width:min(53vw,100svh)}}
</style><canvas aria-label="Globe tactile d’Avva"></canvas><section><small>MIRAVVA</small><h1>Les dix régions d’Avva</h1><p>Fais tourner le globe au doigt.</p><nav></nav><label><input type="checkbox" checked> Couleurs des régions</label><p>21 · Carrefour entre Eau, Feu et Terre</p></section><script>
${fs.readFileSync('avmap.js','utf8')}
const map=Uint8Array.from(atob('${map.toString('base64')}'),x=>x.charCodeAt(0)),c=document.querySelector('canvas'),g=c.getContext('2d'),toggle=document.querySelector('input'),nav=document.querySelector('nav')
let last=null
function paint(){let n=last?320:1000;c.width=c.height=n;draw(g,n,map,1024,toggle.checked)}
function active(k){Array.from(nav.children).forEach((el,j)=>el.classList.toggle('active',k===j))}
;[1,0,2,3].forEach((i,j)=>{let b=document.createElement('button');b.textContent='Vue '+(j+1);b.onclick=()=>{view(i);active(j);paint()};nav.append(b)})
toggle.onchange=paint
c.onpointerdown=e=>{if(last)return;c.setPointerCapture(e.pointerId);last=e}
c.onpointermove=e=>{if(!last||last.pointerId!==e.pointerId)return;let k=2.6/c.clientWidth;F=unit(add(add(F,R,(last.clientX-e.clientX)*k),U,(e.clientY-last.clientY)*k));R=unit(cross(U,F));U=cross(F,R);last=e;active(-1);paint()}
c.onpointerup=c.onpointercancel=e=>{if(last&&last.pointerId===e.pointerId){last=null;paint()}}
nav.children[0].click()
</script></html>`
new Function(html.split('<script>')[1].split('</script>')[0])
fs.writeFileSync('Avva-Globe-tactile.html',html)
