// Exécuter avec node tests/route-sud.cjs. Aucun navigateur requis.
const fs=require('node:fs'),assert=require('node:assert/strict')
const read=file=>fs.readFileSync(__dirname+'/../port3d/'+file,'utf8')
// Garder l'initialisation réelle des collisions, sans créer de contexte WebGL.
const source=read('south.js')
const world=source.replace(/paint\s*=\s*renderer\(document\.getElementById\('terrain'\)\)/,
 'Object.assign(south,{path,entry,start})')
assert.notEqual(world,source,'Point de remplacement du rendu WebGL introuvable')
function test(){
 options={change(){}}
 south.initWorld({zone:'sud',code:'carriere',cleared:false})
 assert.equal(target,south.entry)
 assert(!free(-101,187))
 assert(!south.path(-64,187,[-101,187]))
 for(let a=-140;a<=95;a+=.25){
  const b=90+3.1*Math.sin(a*.086)*gentle(Math.min(1,Math.abs(a)/15))
  assert.equal(free(a,b),Math.abs(a)<=2.1)
 }
 function trip(from,to,fps){
  ;[x,y]=from
  level=motion=runMix=transition=0;step=.25;resetSteering()
  target=to;active=south.route(x,y,target)
  assert(active)
  let frames=0
  while(active&&frames++<110*fps){
   const z=heightAt(x,y)
   stepGame(1/fps,0,0)
   assert(free(x,y))
   assert(Math.abs(heightAt(x,y)-z)<10/fps)
  }
  assert(Math.hypot(x-to[0],y-to[1])<.24)
  return frames/fps
 }
 for(const fps of [30,60,120]){
  const t=trip([0,4],south.entry,fps)
  assert(t>43&&t<49)
  trip(south.entry,south.start,fps)
 }
 south.initWorld({zone:'sud',code:'libre',cleared:true})
 assert.equal(target,south.start)
 assert(free(-101,187))
 assert.equal(heightAt(-101,187),-3)
 for(const fps of [30,60,120]){
  trip(south.entry,[-101,187],fps)
  trip([-101,187],south.start,fps)
 }
 console.log('OK · Rivière, accès après victoire, dénivelé et douze trajets à 30, 60 et 120 Hz')
}
new Function('assert','document',world+'\n'+read('play.js')+'\n('+test.toString()+')()')(assert,{querySelector(){return {}}})
