shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://shaders/commun.gdshaderinc"
#include "res://ville/sol.gdshaderinc"
uniform sampler2D roche : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 monde;
varying vec3 normale;
void vertex(){
	monde = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	normale = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
float bande(float x, float r, float l, float aa){
	return 1. - smoothstep(l-aa,l+aa,abs(x-r));
}
void fragment(){
	vec2 p = monde.xz;
	bool sol = normale.y > .7;
	visibilite = sol ? eclairage_sol(monde) : 1.;
	vec2 uv = sol ? p : vec2(monde.x + monde.z, monde.y);
	float d = length(p);
	float aa = clamp(fwidth(d)*.55,.002,.06);
	float a = atan(p.y,p.x);
	vec2 q = uv/vec2(.88,.52);
	if(sol && d<7.45){
		float rang = floor(d*2.);
		float nb = max(24.,8.*floor(rang*.64));
		q = vec2(a*nb/6.2831853,d*2.);
	}
	q.x += .5*mod(floor(q.y),2.);
	float h = hb(floor(q));
	vec2 f = abs(fract(q)-.5);
	float bord = min((.5-f.x)*.88,(.5-f.y)*.52);
	float t = texture(roche,uv*.31).r;
	vec3 c = mix(vec3(.54,.43,.34),vec3(.79,.68,.54),h);
	if(sol){
		vec3 bleu = vec3(.025,.25,.46);
		vec3 or = vec3(.98,.57,.13);
		// Filets de céramique, interrompus à la couronne de la place.
		vec2 sud = vec2(.223106,.974794);
		float route = mix(abs(dot(p,vec2(sud.y,-sud.x))), abs(p.x-7.), smoothstep(25.,30.,p.y));
		if(dot(p,sud)>6.8 && route<1.89){
			c = mix(c,vec3(.87,.75,.56),.27);
			c = mix(c,bleu,bande(route,1.74,.092,aa));
			c = mix(c,or,bande(route,1.57,.026,aa));
		}
		if(p.y< -6.8 && abs(p.x)<1.9){
			c = mix(c,bleu,bande(abs(p.x),1.74,.092,aa));
			c = mix(c,or,bande(abs(p.x),1.57,.026,aa));
		}
		c = mix(c,bleu,bande(d,7.,.34,aa));
		c = mix(c,or,bande(abs(d-7.),.27,.035,aa));
		float vague = .11*sin(32.*a);
		c = mix(c,vec3(.54,.91,.95),bande(d,7.+vague,.044,aa));
		// Rose des vents en mosaïque, pointes alternées.
		float angle = mod(a+.392699,.785398)-.392699;
		float rayon = mix(4.65,6.35,step(0.,cos(4.*a)));
		float pointe = d*(cos(angle)+abs(sin(angle))*3.6);
		c = mix(c,or,1.-smoothstep(rayon,rayon+.09,pointe));
		c = mix(c,mix(bleu,vec3(.06,.57,.64),step(0.,angle)),1.-smoothstep(rayon-.32,rayon-.22,pointe));
		c = mix(c,bleu,bande(d,2.9,.13,aa));
		c = mix(c,or,bande(d,2.9,.041,aa));
		c *= mix(.64,1.,smoothstep(2.25,2.8,d));
	}else{
		c *= .74 + .26*smoothstep(-1.,0.,monde.y);
	}
	c *= .81+.43*t;
	float joint = smoothstep(.006,.021+aa*.35,bord+.008*(t-.5));
	ALBEDO = c*mix(.56,1.,joint);
	ROUGHNESS = 1.;
}
