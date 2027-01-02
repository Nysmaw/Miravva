shader_type spatial;
render_mode ambient_light_disabled,specular_disabled;
#include "res://shaders/commun.gdshaderinc"
#include "lumiere.gdshaderinc"
uniform sampler2D lumieres:filter_linear_mipmap,repeat_disable;
uniform sampler2D chaux:filter_linear_mipmap_anisotropic,repeat_enable;
void vertex(){pos=VERTEX;dessus=NORMAL;}
void fragment(){
	vec3 n=normalize(dessus);
	vec2 l=mix(UV2,texture(lumieres,UV).rg,COLOR.r);
	vec3 a=abs(n);
	// Chaque pan reçoit la planche de chaux dans son plan, avec le relief dans le même repère.
	vec3 q=a.z>=max(a.x,a.y)?texture(chaux,pos.xy*.47).rgb:(a.x>=a.y?texture(chaux,pos.zy*.47+.37).rgb:texture(chaux,pos.xz*.47+.71).rgb);
	vec2 g=q.rg*2.-1.;
	vec3 creux=a.z>=max(a.x,a.y)?vec3(g,0.):(a.x>=a.y?vec3(0.,g.y,g.x):vec3(g.x,0.,g.y));
	vec3 r=normalize(n-creux*.55);
	vec2 u=a.z>.6?pos.xy:(a.x>.6?pos.zy:pos.xz);
	float lavis=vb(u*1.3+7.)*.6+vb(u*4.1)*.4;
	vec3 c=vec3(.95,.965,.99)*(.84+.20*q.b+.05*lavis);
	// Éclats : le mortier sable apparaît sous la chaux.
	c=mix(c,vec3(.80,.66,.50),smoothstep(.36,.14,q.b)*.5);
	c=mix(c,c*vec3(.94,.94,1.02),smoothstep(.55,.8,lavis)*.6);
	float pied=1.-smoothstep(.0,.5,pos.y+.34*lavis+.25*(q.b-.6)-.12);
	c=mix(c,vec3(.78,.62,.43)*(.72+.4*q.b),pied*.42);
	float coulure=smoothstep(.62,.9,vb(vec2(u.x*6.5,u.y*.7)))*smoothstep(1.7,2.8,pos.y);
	c*=1.-.10*coulure*a.z;
	c*=1.-.10*max(n.y,0.);
	c=mix(c,vec3(.36,.22,.15),trait(n,pos)*.52);
	jour=l.x;
	ALBEDO=c;
	// À l'ombre, le relief se lit par un jour doux venu du haut et de la gauche.
	float modele=dot(r-n,vec3(-.45,.8,.2));
	EMISSION=c*ombre(n,l.y)*(1.+.55*modele);
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(r,0.)).xyz);
}
void light(){
	DIFFUSE_LIGHT+=clamp(dot(NORMAL,LIGHT),0.,1.)*ATTENUATION*LIGHT_COLOR/PI*jour*force;
}
