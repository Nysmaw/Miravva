shader_type spatial;
render_mode specular_disabled;
#include "res://shaders/commun.gdshaderinc"
#include "res://ville/sol.gdshaderinc"
uniform sampler2D roche:source_color,filter_linear_mipmap,repeat_enable;
uniform bool feuillage = false;
varying vec3 p;
void vertex(){
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(feuillage){
		VERTEX *= .90 + .22 * hb(floor(p.xz*32.)+p.y);
	}
}
void fragment(){
	visibilite = !feuillage && abs(p.y)<.01 ? eclairage_sol(p) : 1.;
	vec3 c = COLOR.rgb;
	if(feuillage){
		vec2 u = p.xz + vec2(p.y*.51,-p.y*.82);
		float t = vb(u*14.)*.5+vb(u*29.)*.35+vb(u*61.)*.15;
		c *= mix(vec3(.32,.43,.42),vec3(1.11,1.08,.72),smoothstep(.26,.65,t));
		c += vec3(.16,.18,.035)*smoothstep(.69,.82,t);
	}else{
		vec2 uv = p.xz+vec2(.48,.75)*p.y;
		float grain = texture(roche,uv*.55).r;
		c *= .66+.47*grain;
	}
	ALBEDO = c;
	ROUGHNESS = .91;
}
