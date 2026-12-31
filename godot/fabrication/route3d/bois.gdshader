shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D tronc:source_color,filter_linear_mipmap,repeat_enable;
#include "lumiere.gdshaderinc"
varying vec3 w;
void vertex(){w=VERTEX;}
void fragment(){
 vec3 g=texture(grain,UV).rgb;
 g*=.94+.14*sin(52.*UV.x+2.6*sin(UV.y*4.+UV.x*31.))+.09*sin(123.*UV.x+UV.y*5.);
 if(COLOR.a>.93 && w.z<-82.8)g*=.81+.26*vb(w.xz*vec2(1.6,18.));
 if(COLOR.a<.93){
  vec3 b=texture(tronc,UV).rgb;
  float mousse=smoothstep(.27,.73,COLOR.a+.29*(b.g-.36));
  g=mix(b*1.35,b*vec3(.69,1.52,.47)+vec3(.01,.04,.0),mousse);
 }
 ALBEDO=COLOR.rgb*(.25+g*.94)*ancrage(w);
}
