shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://shaders/commun.gdshaderinc"
varying vec3 p;
void vertex(){p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	if(cache(VERTEX,(VIEW_MATRIX*vec4(heros+vec3(0,.8,0),1.)).xyz,FRAGCOORD.xy)) discard;
	float d = length(p.xz);
	float n = vb(p.xz*8.+TIME*.9);
	float r = sin(d*31.-TIME*3.+4.*n);
	float jet = smoothstep(.05,.4,abs(NORMAL.x))*.36+.44*vb(vec2(d*27.,p.y*9.+TIME*4.));
	float ecume = smoothstep(.8,1.,r)*.36+smoothstep(.61,.8,n)*.29;
	vec3 c = mix(vec3(.01,.25,.38),vec3(.02,.72,.74),n);
	c = mix(c,vec3(.84,1.,1.),clamp(jet+ecume,0.,1.));
	ALBEDO = c;
	EMISSION = c*.14;
}
