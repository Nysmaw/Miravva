shader_type spatial;
render_mode unshaded,cull_disabled;
#include "lumiere.gdshaderinc"
uniform sampler2D pierre:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 w;
varying float plat;
void vertex(){w=VERTEX;plat=step(.9,abs(NORMAL.y));}
void fragment(){
 if(COLOR.a<.01){
  vec3 grain=texture(pierre,w.xz*1.21).rgb;
  float eclat=smoothstep(.04,.31,min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y)));
  ALBEDO=ancrage(w)*COLOR.rgb*(.54+.72*grain)*(.85+.21*eclat+.11*vb(w.xz*49.));
 }else if(COLOR.a<.35){
  ALBEDO=COLOR.rgb*(.96+.08*vb(w.xz*.85));
 }else if(COLOR.a<.75){
  ALBEDO=COLOR.rgb*(.94+.08*vb(vec2(w.x+w.z,w.y*3.)*9.));
 }else{
 vec2 uv=mix(vec2(w.x+.57*w.z,w.y*2.),w.xz*vec2(.8,1.25)+.17,plat);
 uv.x+=.5*mod(floor(uv.y),2.);
 vec2 joint=abs(fract(uv)-.5);
 float t=1.-.21*smoothstep(.454,.50,max(joint.x,joint.y));
 vec3 c=COLOR.rgb*(.85+.17*hb(floor(uv))+.08*vb(w.xy*6.));
 ALBEDO=ancrage(w)*c*(.96+.08*vb(w.xz*15.))*(COLOR.b>COLOR.r?1.:t);
 }
}
