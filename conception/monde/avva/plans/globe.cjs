const sharp=require('sharp');(async()=>{
const {createCanvas}=require('@napi-rs/canvas'),document={querySelector:s=>s=='canvas'?createCanvas(840,840):{children:[],append(a){this.children.push(a)}},createElement:s=>({style:{setProperty(){}},classList:{toggle(){}}})}
const url=eval(require('fs').readFileSync('Avva-Globe.html','utf8').split('<script>')[1].split('</script>')[0]+`
for(let i=0;i<10;i++){select(i);console.log(info.textContent,V.filter(v=>dot(v,F)>.02).map(v=>names[V.indexOf(v)]))}
(()=>{let sheet=createCanvas(1740,1930);let c=sheet.getContext('2d')
c.fillStyle='#091322';c.fillRect(0,0,1740,1930);c.textAlign='center';c.fillStyle='#ffda98';c.font='bold 36px sans-serif';c.fillText('M I R A V V A     /     É T U D E   G É O G R A P H I Q U E',870,63);c.font='78px Georgia';c.fillStyle='white';c.fillText('Avva vue depuis les quatre départs',870,162)
for(let i=0;i<4;i++){select(i);c.putImageData(ctx.getImageData(0,0,840,840),15+870*(i%2),190+844*(i>>1))}
c.font='36px sans-serif';c.fillStyle='#c0d3e2';c.fillText('Chaque point représente un village. Les couleurs indiquent les régions.',870,1891)
return sheet.toDataURL()})()`);let s=sharp(Buffer.from(url.split(',')[1],'base64'));await s.toFile('Avva-Quatre-Vues.png');await s.resize(650).toFile('plans/test.png')
})()
