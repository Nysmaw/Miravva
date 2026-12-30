const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const read=n=>fs.readFileSync(path.join(__dirname,'..',n),'utf8')
const src=read('port3d/carrefour/sol.js'),play=read('port3d/carrefour/play.js')
const {libre,derriere,marcheur,DECOR}=new Function(src+';return {libre,derriere,marcheur,DECOR}')()
// Les trois chemins, la pelouse et le creux derrière la racine sont ouverts.
for(const [x,y] of [[985,470],[1290,80],[680,760],[1850,740],[1100,680],[1290,322]])assert(libre(x,y),`fermé ${x},${y}`)
// Le vide, le grand arbre, les rochers et les fleurs sont fermés.
for(const [x,y] of [[200,400],[1650,200],[1430,240],[1780,420],[1330,800],[450,540]])assert(!libre(x,y),`ouvert ${x},${y}`)
assert(derriere(1290,322)&&!derriere(1290,430)&&!derriere(985,470))
for(let k=0;k<64;k++){
 const a=marcheur(985,470)
 for(let j=0;j<120;j++){a.move(Math.cos(k*Math.PI/32),Math.sin(k*Math.PI/32),.05);assert(libre(a.x,a.y)&&a.x>0&&a.x<DECOR.w)}
}
// On atteint chaque sortie à pied depuis le carrefour.
const vus=new Set(),file=[[985,470]]
while(file.length){const [x,y]=file.pop(),c=x+','+y;if(vus.has(c)||!libre(x,y))continue;vus.add(c);file.push([x+10,y],[x-10,y],[x,y+10],[x,y-10])}
for(const p of ['1285,40','625,810','1985,810','1285,320'])assert(vus.has(p),p)
const a=marcheur(985,470);a.move(0,0,.05);assert(!a.marche);a.move(1,0,.05);assert(a.marche&&a.x>985)
assert(!(src+play).match(/localStorage|sessionStorage|indexedDB|parent\.|postMessage/))
const jeu=read('jeu.js');assert(jeu.includes("data-a='carrefourTrial'")&&jeu.includes('"port3d/carrefour/index.html?v=385"'))
console.log('OK · Carrefour peint, 64 trajectoires, sorties, racine et bords.')
