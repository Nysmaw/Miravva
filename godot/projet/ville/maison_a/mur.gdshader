shader_type spatial;
render_mode ambient_light_disabled,specular_disabled;
#include "res://shaders/commun.gdshaderinc"
#include "lumiere.gdshaderinc"
uniform sampler2D lumieres:filter_linear_mipmap,repeat_disable;
uniform sampler2D crepi:filter_linear_mipmap,repeat_enable;
void vertex(){pos=VERTEX;dessus=NORMAL;}
void fragment(){
	vec3 n=normalize(dessus);
	vec2 l=mix(UV2,texture(lumieres,UV).rg,COLOR.r);
	vec3 a=abs(n);
	vec2 u=a.z>.6?pos.xy:(a.x>.6?pos.zy:pos.xz);
	float grain=texture(crepi,u*.33).r;
	float lavis=vb(u*1.3+7.)*.6+vb(u*4.1)*.4;
	vec3 c=vec3(.93,.955,1.)*(.72+.27*grain+.08*lavis);
	// Chaux lavée : bleutée par plaques, terre et sable au pied du mur.
	c=mix(c,c*vec3(.93,.93,1.02),smoothstep(.55,.8,lavis)*.6);
	float pied=1.-smoothstep(.0,.5,pos.y+.30*lavis-.13);
	c=mix(c,vec3(.80,.62,.44)*(.8+.3*grain),pied*.50);
	// Coulures discrètes sous les tuiles et l'appui.
	float coulure=smoothstep(.62,.9,vb(vec2(u.x*6.5,u.y*.7)))*smoothstep(1.7,2.8,pos.y);
	c*=1.-.10*coulure*a.z;
	c*=1.-.13*max(n.y,0.);
	jour=l.x;
	ALBEDO=c;
	EMISSION=c*ombre(n,l.y);
}
void light(){
	DIFFUSE_LIGHT+=clamp(dot(NORMAL,LIGHT),0.,1.)*ATTENUATION*LIGHT_COLOR/PI*jour;
}
