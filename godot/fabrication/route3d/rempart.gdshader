shader_type spatial;
render_mode unshaded,cull_disabled;
#include "lumiere.gdshaderinc"
varying vec3 w;
void vertex(){w=VERTEX;}
void fragment(){
 vec2 uv=vec2(w.x+.57*w.z,w.y*2.);
 uv.x+=.5*mod(floor(uv.y),2.);
 vec2 joint=abs(fract(uv)-.5);
 float t=1.-.21*smoothstep(.454,.50,max(joint.x,joint.y));
 vec3 c=COLOR.rgb*(.85+.17*hb(floor(uv))+.08*vb(w.xy*6.));
 ALBEDO=ancrage(w)*c*(.96+.08*vb(w.xz*15.))*(COLOR.b>COLOR.r?1.:t);
}
