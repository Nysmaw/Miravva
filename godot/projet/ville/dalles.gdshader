shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://shaders/commun.gdshaderinc"
#include "res://ville/sol.gdshaderinc"
uniform sampler2D roche : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D chemins : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform bool prairie = false;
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
	float radial = fwidth(d);
	float aa = clamp(radial*.55,.002,.06);
	// Dérivée de l’angle sans le saut de atan à ±pi.
	vec2 tangente = vec2(-p.y,p.x)/max(.001,d*d);
	float angulaire = abs(dot(tangente,dFdx(p))) + abs(dot(tangente,dFdy(p)));
	float a = atan(p.y,p.x);
	vec2 q = uv/vec2(.88,.52);
	// Mesure sur la grille continue, avant le décalage des rangées.
	vec2 pixel = fwidth(q);
	if(sol && d<7.45){
		float rang = floor(d*2.);
		float nb = max(24.,8.*floor(rang*.64));
		pixel = vec2(angulaire*nb/6.2831853,radial*2.);
		q = vec2(a*nb/6.2831853,d*2.);
	}
	q.x += .5*mod(floor(q.y),2.);
	float empreinte = max(pixel.x,pixel.y);
	float h = mix(hb(floor(q)),.5,smoothstep(.35,1.,empreinte));
	vec2 f = abs(fract(q)-.5);
	float bord = min((.5-f.x)*.88,(.5-f.y)*.52);
	float t = texture(roche,uv*.31).r;
	vec3 c = mix(vec3(.54,.43,.34),vec3(.79,.68,.54),h);
	if(sol){
		vec3 bleu = vec3(.025,.25,.46);
		vec3 or = vec3(.98,.57,.13);
		if(d>7.){
			float masque = texture(chemins,(p+vec2(80.,40.))*12./2048.).r;
			float l = max(.035, fwidth(masque)*.5);
			bool gazon = prairie && p.y > -42.;
			vec3 fond = gazon ? mix(vec3(.18,.34,.09),vec3(.39,.52,.15),t) : c;
			c = mix(fond,vec3(.67,.37,.13),smoothstep(.25-l,.25+l,masque));
			c = mix(c,mix(vec3(.95,.83,.62),vec3(.84,.72,.56),h),smoothstep(.42-l,.42+l,masque));
			if(gazon) bord=mix(.3,bord,smoothstep(.22,.32,masque));
		}
		c = mix(c,bleu,bande(d,7.,.34,aa));
		c = mix(c,or,bande(abs(d-7.),.27,.035,aa));
		float vague = .11*sin(32.*a);
		c = mix(c,vec3(.54,.91,.95),bande(d,7.+vague,.044,aa));
		// Rose des vents en mosaïque, pointes alternées.
		float angle = mod(a+.392699,.785398)-.392699;
		float rayon = mix(4.65,6.35,step(0.,cos(4.*a)));
		float pointe = d*(cos(angle)+abs(sin(angle))*3.6);
		float bord_rose = max(.045,.5*fwidth(pointe));
		float milieu = max(.00001,.5*angulaire);
		c = mix(c,or,1.-smoothstep(rayon+.045-bord_rose,rayon+.045+bord_rose,pointe));
		c = mix(c,mix(bleu,vec3(.06,.57,.64),smoothstep(-milieu,milieu,angle)),1.-smoothstep(rayon-.27-max(.05,bord_rose),rayon-.27+max(.05,bord_rose),pointe));
		c = mix(c,bleu,bande(d,2.9,.13,aa));
		c = mix(c,or,bande(d,2.9,.041,aa));
		c *= mix(.64,1.,smoothstep(2.25,2.8,d));
	}else{
		c *= .74 + .26*smoothstep(-1.,0.,monde.y);
	}
	c *= .81+.43*t;
	float joint = smoothstep(.006,.021+aa*.35,bord+.008*(t-.5));
	joint = mix(joint,1.,smoothstep(.055,.28,empreinte));
	ALBEDO = c*mix(.56,1.,joint);
	ROUGHNESS = 1.;
}
