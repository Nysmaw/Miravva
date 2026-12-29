const sharp=require('sharp');(async()=>{
const {createCanvas}=require('@napi-rs/canvas'),document={querySelector:s=>s=='canvas'?createCanvas(840,840):{children:[],append(a){this.children.push(a)}},createElement:s=>({style:{setProperty(){}},classList:{toggle(){}}})}
const url=eval(require('fs').readFileSync('Avva-Globe.html','utf8').split('<script>')[1].split('</script>')[0]+`
for(let i=0;i<240;i++){
let a=i/60, k=Math.floor(a),t=Math.min(1,Math.max(0,(a-k-.11)/.78)),p=t*t*(3-2*t),seq=[0,1,2,3,0]
F=unit(add(V[seq[k]],V[seq[k+1]],p/(1.00000001-p)))
R=unit(cross([0,1,0],F));U=cross(F,R)
render()
ctx.globalAlpha=1;ctx.globalCompositeOperation='destination-over';ctx.fillStyle='#091322';ctx.fillRect(0,0,840,840);ctx.globalCompositeOperation='source-over'
require('fs').writeSync(1,ctx.getImageData(0,0,840,840).data)
}
`)
})()
