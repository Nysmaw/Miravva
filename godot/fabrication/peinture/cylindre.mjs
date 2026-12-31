// Fabrication hors jeu : node cylindre.mjs (nécessite ImageMagick).
// Déroulé du cylindre sur 360°. La dernière ligne de chaque secteur est
// prélevée juste au-dessus de la prairie, selon le relief de la peinture.
import {execFileSync} from "node:child_process";
import {fileURLToPath} from "node:url";
process.chdir(fileURLToPath(new URL(".",import.meta.url)));
const images=["fort","carriere","port","hameau"].map(n=>
  execFileSync("convert",["tour/"+n+".webp","-depth","8","rgb:-"],{maxBuffer:6000000}));
const hauteurs=[
 [196,207,214,216,218,219,218,214,212,208,204,201,197],
 [214,217,221,223,225,228,229,231,231,230,229,226,222],
 [206,210,214,216,219,222,221,220,218,217,213,211,206],
 [207,216,220,222,219,218,218,209,211,213,203,186,164]
];
const W=6144,H=626;
const pixels=Buffer.alloc(W*H*3);
function colonne(k,u){
  u=Math.max(0,Math.min(.99999,u));
  const i=Math.floor(u*12),t=u*12-i,h=hauteurs[k];
  return {a:images[k],x:Math.round(1671*u),y:(h[i]+t*(h[i+1]-h[i]))*941/338};
}
for(let x=0;x<W;x++){
  const a=4*x/W,k=Math.floor(a),t=a-k;
  const g=colonne(k,.5+t*.86),d=colonne((k+1)%4,.5+(t-1)*.86);
  for(let y=0;y<H;y++){
    const v=y/H;
    const u=Math.min(1,Math.max(0,(t-.466+.011*Math.sin(v*18)+.006*Math.sin(v*43))/.068));
    const w=u*u*(3-2*u);
    const l=3*(Math.floor(g.y*v)*1672+g.x),r=3*(Math.floor(d.y*v)*1672+d.x);
    for(let c=0;c<3;c++)pixels[(y*W+x)*3+c]=Math.round(g.a[l+c]*(1-w)+d.a[r+c]*w);
  }
}
execFileSync("convert",["-size",W+"x"+H,"-depth","8","rgb:-","-quality","96","tour/cylindre.webp"],{input:pixels});
