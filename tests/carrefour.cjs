const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const read=n=>fs.readFileSync(path.join(__dirname,'..',n),'utf8')
const src=read('port3d/carrefour/sol.js'),play=read('port3d/carrefour/play.js')
const {libre,derriere,marcheur,DECOR}=new Function(src+';return {libre,derriere,marcheur,DECOR}')()
// Les trois chemins, la pelouse et le creux derrière la racine sont ouverts.
for(const [x,y] of [[815,480],[1045,90],[560,900],[1540,780],[900,640],[1032,376]])assert(libre(x,y),`fermé ${x},${y}`)
// Le vide, le grand arbre, les rochers et les fleurs sont fermés.
for(const [x,y] of [[200,400],[1300,280],[1140,310],[1370,420],[1070,720],[430,540],[380,800],[1080,860]])assert(!libre(x,y),`ouvert ${x},${y}`)
assert(derriere(1032,376)&&!derriere(1032,455)&&!derriere(815,480))
for(let k=0;k<64;k++){
 const a=marcheur(815,480)
 for(let j=0;j<120;j++){a.move(Math.cos(k*Math.PI/32),Math.sin(k*Math.PI/32),.05);assert(libre(a.x,a.y)&&a.x>0&&a.x<DECOR.w)}
}
// On atteint chaque sortie à pied depuis le carrefour.
const vus=new Set(),file=[[815,480]]
while(file.length){const [x,y]=file.pop(),c=x+','+y;if(vus.has(c)||!libre(x,y))continue;vus.add(c);file.push([x+10,y],[x-10,y],[x,y+10],[x,y-10])}
for(const p of ['1045,80','505,930','1555,800','1035,370'])assert(vus.has(p),p)
const a=marcheur(815,480);a.move(0,0,.05);assert(!a.marche);a.move(1,0,.05);assert(a.marche&&a.x>815)
assert(!(src+play).match(/localStorage|sessionStorage|indexedDB|parent\.|postMessage/))
const jeu=read('jeu.js');assert(jeu.includes("data-a='carrefourTrial'")&&jeu.includes('"port3d/carrefour/index.html?v=386"'))
console.log('OK · Carrefour peint, 64 trajectoires, sorties, racine et bords.')
