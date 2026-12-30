shader_type spatial;
render_mode specular_disabled,cull_disabled;
#include "commun.gdshaderinc"
varying vec3 c;varying vec3 g;
void vertex(){
	vec3 o=MODEL_MATRIX[3].xyz;c=pow(COLOR.rgb,vec3(1.5));g=MODEL_NORMAL_MATRIX*vec3(0,1,0);
	VERTEX.x+=.012*sin(TIME*1.7+o.x*3.+o.z*4.);VERTEX.y+=.01*sin(TIME*1.3+o.z*5.);
}
void fragment(){
	if(cache(VERTEX,(VIEW_MATRIX*vec4(heros+vec3(0,.8,0),1.)).xyz,FRAGCOORD.xy))discard;
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(g+vec3(0,.35,0)),0.)).xyz);ALBEDO=c;ROUGHNESS=1.;BACKLIGHT=vec3(.25,.2,.2);EMISSION=c*.06;
}
