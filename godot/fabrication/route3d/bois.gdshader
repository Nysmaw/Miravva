shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain:source_color,filter_linear_mipmap,repeat_enable;
#include "lumiere.gdshaderinc"
varying vec3 w;
void vertex(){w=VERTEX;}
void fragment(){
 vec3 g=texture(grain,UV).rgb;
 g*=.94+.14*sin(52.*UV.x+2.6*sin(UV.y*4.+UV.x*31.))+.09*sin(123.*UV.x+UV.y*5.);
 ALBEDO=COLOR.rgb*(.25+g*.94)*ancrage(w);
}
