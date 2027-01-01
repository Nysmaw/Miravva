shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://shaders/commun.gdshaderinc"
varying vec3 p;
void vertex(){p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float d = length(p.xz);
	vec2 grille = p.xz*8.;
	float n = mix(vb(grille+TIME*.9),.5,smoothstep(.45,1.3,length(fwidth(grille))));
	float phase = d*31.-TIME*3.+4.*n;
	float r = sin(phase);
	vec2 chute = vec2(d*27.,p.y*9.+TIME*4.);
	float jet = smoothstep(.05,.4,abs(NORMAL.x))*.36+.44*mix(vb(chute),.5,smoothstep(.5,1.5,length(fwidth(chute))));
	float ecume = mix(smoothstep(.8,1.,r),.14,smoothstep(.45,3.14,fwidth(phase)))*.36+smoothstep(.61,.8,n)*.29;
	vec3 c = mix(vec3(.01,.25,.38),vec3(.02,.72,.74),n);
	c = mix(c,vec3(.84,1.,1.),clamp(jet+ecume,0.,1.));
	ALBEDO = c;
	EMISSION = c*.14;
}
