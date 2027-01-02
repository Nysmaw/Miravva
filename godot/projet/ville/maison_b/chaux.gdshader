shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D crepi:filter_linear_mipmap,repeat_enable;
uniform sampler2D bois:filter_linear_mipmap,repeat_enable;
#include "res://shaders/commun.gdshaderinc"
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	int t=int(round(COLOR.a*10.));
	vec3 c=COLOR.rgb;
	vec2 u=vec2(p.x-p.z,p.y);
	if(t==4 || t==7){
		float grain=texture(crepi,u*.29).r;
		float lavis=vb(u*3.1)*.055+vb(u*.65)*.08;
		c*=.48+.28*grain+lavis+.112*texture(crepi,u*1.53).g+.037*(vb(u*43.)-.5);
		c*=mix(vec3(.78,.68,.59),vec3(1.),smoothstep(.0,.56,p.y+.09*grain));
		if(t==7){
			EMISSION=c*vec3(.54,.51,.5);
			c*=.61;
		}
	}else if(t==0){
		c*=.48+.85*texture(bois,u*vec2(1.7,.58)).r;
	}else if(t==1){
		c*=1.04+.08*vb(u*3.)+.08*vb(p.xz*4.);
	}else if(t==6){
		EMISSION=c*.68;
	}else if(t==5){
		c*=.8+.24*UV2.y;
		EMISSION=c*.23;
	}
	if(!FRONT_FACING)NORMAL=-NORMAL;
	ALBEDO=c;
	ROUGHNESS=.88;
}
