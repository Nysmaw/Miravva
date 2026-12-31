shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/commun.gdshaderinc"
void fragment(){
 vec2 p=UV;
 float n=vb(p*.7), f=vb(p*3.9);
 vec2 q=p+vec2(n-.5,vb(p*.42)-.5)*1.32+.31*(f-.5);
 // Caldeiras décalées, ellipses orientées et déformées par les croûtes.
 vec2 grid=q/7.;
 float dist=4.;
 for(int i=-1;i<=1;i++){
  for(int j=-1;j<=1;j++){
   vec2 cell=floor(grid)+vec2(float(i),float(j));
   float r=hb(cell+7.13);
   vec2 d=grid-cell-.2-.6*vec2(hb(cell),hb(cell+2.6));
   float a=6.28*hb(cell+1.6);
   d=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*d;
   dist=min(dist,length(d*vec2(.79,1.21))-(.195+.288*r));
  }
 }
 // Ruban d'eau continu au bord de la collision, prolongé par les évents.
 float b=max(.68+.9*n-p.x,-7.*dist);
 for(int i=0;i<2;i++){
  float k=round((p.y-8.*float(i))/18.);
  vec2 source=vec2(4.+float(i)*6.+1.5*cos(k*8.),18.*k+sin(k*3.2)*3.+8.*float(i));
  b=max(b,1.74-length(q-source));
 }
 b=min(min(p.x,24.-p.x),b)+.12*(f-.5);
 float ride=vb(p*vec2(4.,8.)+vec2(TIME,-.85*TIME));
 vec3 eau=mix(vec3(.32,.89,.73),vec3(.008,.53,.59),smoothstep(.13,1.37,b))*(.87+.28*ride);
 vec2 cellule=floor(p*2.6);
 float cycle=fract(TIME*.75+hb(cellule));
 eau+=.48*(1.-smoothstep(.01,.064,abs(length(fract(p*2.6)-.5)-.39*cycle)))*(1.-cycle)*step(.58,hb(cellule));
 vec3 sol=mix(vec3(.34,.16,.071),vec3(.88,.64,.34),n*.6+f*.4);
 sol=mix(sol,vec3(.91,.42,.09)*(.72+.37*f),smoothstep(-.83,-.35,b));
 sol=mix(sol,vec3(.99,.94,.79)*(.87+.16*f),smoothstep(-.34,-.065,b));
 ALBEDO=mix(sol,eau,smoothstep(.01,.14,b));
}
