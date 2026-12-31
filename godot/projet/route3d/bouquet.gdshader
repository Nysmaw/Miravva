shader_type spatial;
render_mode unshaded,cull_disabled;
#include "vent.gdshaderinc"
void vertex(){VERTEX.xz+=vec2(.095,.035)*(1.-UV.y)*souffle(VERTEX.xz,TIME);}
uniform sampler2D feuille:source_color,filter_linear_mipmap,repeat_disable;
void fragment(){
 if(abs(dot(normalize(cross(dFdx(VERTEX),dFdy(VERTEX))),VIEW))<.32)discard;
 vec4 tex=texture(feuille,UV);
 if(tex.a<.29) discard;
 ALBEDO=tex.rgb*COLOR.rgb;
}
