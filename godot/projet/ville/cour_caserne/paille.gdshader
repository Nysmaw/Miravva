shader_type spatial;
render_mode cull_disabled,specular_disabled;
uniform sampler2D bois:filter_linear_mipmap,repeat_enable;
#include "res://shaders/commun.gdshaderinc"
varying vec3 monde;
void vertex(){monde=VERTEX;}
void fragment(){
	int nature=int(round(COLOR.a*10.));
	vec3 c=COLOR.rgb;
	if(nature==0){
		vec2 unite=fwidth(UV)/max(fwidth(UV2),vec2(.0001));
		c*=.37+.78*texture(bois,(unite.x>unite.y ? UV.yx : UV)*vec2(.92,.44)).r;
	}else if(nature==6){
		float d=min(distance(monde,vec3(17.3,1.26,74.6)),distance(monde,vec3(16.4,1.26,77.1)));
		c*=.89+.12*sin(330.*d+1.5*sin(monde.y*71.))+.16*hb(floor(monde.xy*93.));
	}else if(nature==5){
		c*=.73+.32*vb(monde.xz*81.+monde.y*14.)+.07*sin(monde.y*177.+monde.x*37.);
	}
	c*=1.-.19*(1.-smoothstep(.0,.012,min(UV.y,UV.x)))*(nature==0 ? 1. : 0.);
	if(!FRONT_FACING) NORMAL=-NORMAL;
	ALBEDO=c*mix(.59,.94,smoothstep(.0,.45,monde.y));
	ROUGHNESS=.88;
}
