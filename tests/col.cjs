const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const read=name=>fs.readFileSync(path.join(__dirname,'../port3d/col',name))
const src=['scene.js','motion.js','play.js'].map(n=>read(n).toString())
const {scene,decodeRock,trunkGeometry,makeGround,walker}=new Function(src[0]+src[1]+';return {scene,decodeRock,trunkGeometry,makeGround,walker}')()
const rock=decodeRock(read('Miravva-Rocher.glb')),tree=read('Miravva-Arbre.glb')
scene(rock)
const free=makeGround(rock,trunkGeometry(tree.subarray(28+tree.readUInt32LE(12))))
assert(free(0,0))
assert(!free(6.38,-3.87))
for(let i=0;i<7*6;i+=6)assert(!free(scene.rocks[i],scene.rocks[i+2]))
for(let z=-9;z<=7.5;z+=.1)assert(!free(scene.edge(z)+.1,z))
for(let k=0;k<64;k++){
 const a=walker(free)
 for(let j=0;j<90;j++){
  a.move(1,0,k*Math.PI/32,.1)
  assert(free(a.x,a.z))
 }
}
const a=walker(free)
a.move(0,-1,Math.PI/2,.016)
assert(a.x>0&&Math.abs(a.z)<1e-6&&a.walking)
a.move(0,0,0,.016);assert(!a.walking)
const game=fs.readFileSync(path.join(__dirname,'../jeu.js'),'utf8')
const button={},frame={},panel={style:{},setAttribute(){},querySelector:k=>k==='iframe'?frame:button,
 showModal(){this.open=true},close(){this.onclose()},remove(){this.open=false}}
const open=new Function('$','document',game.slice(game.indexOf('function openColTrial('),game.indexOf('function setTab()'))+';return openColTrial')(()=>null,{createElement:()=>panel,body:{appendChild(){}}})
assert(!frame.src)
open({focus(){}})
assert(panel.open&&frame.src.startsWith('port3d/col/'))
button.onclick()
assert(!panel.open)
assert(!src.join('').match(/localStorage|sessionStorage|indexedDB|parent\.|postMessage/))
console.log('OK · Col, 64 trajectoires, arbre, rochers, falaise, entrée et retour.')
