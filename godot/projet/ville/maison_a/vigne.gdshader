shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
#include "res://route3d/vent.gdshaderinc"
#include "res://shaders/commun.gdshaderinc"
#include "lumiere.gdshaderinc"
uniform sampler2D feuille:source_color,filter_linear_mipmap,repeat_disable;
void vertex(){
	pos=VERTEX;dessus=NORMAL;
	float bas=1.-UV.y;
	VERTEX+=NORMAL*.022*bas*souffle(VERTEX.xz*2.3+VERTEX.y,TIME*1.2);
}
void fragment(){
	vec4 f=texture(feuille,UV);
	if(f.a<.45)discard;
	vec3 n=normalize(dessus);
	vec3 c=f.rgb*COLOR.rgb;
	// Lumière enveloppante : une feuille à contre-jour reste verte et vive.
	jour=UV2.x;
	ALBEDO=c;
	EMISSION=c*(ombre(n,UV2.y)*1.05+vec3(.10,.15,.02)*UV2.y);
}
void light(){
	DIFFUSE_LIGHT+=(.42+.58*abs(dot(NORMAL,LIGHT)))*ATTENUATION*LIGHT_COLOR/PI*jour*force;
}
