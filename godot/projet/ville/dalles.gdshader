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
// Empreintes en mètres dans le plan XZ. Le quai reste ouvert entre les piliers.
float pied(vec2 p, vec2 demi){
	return length(max(abs(p)-demi,vec2(0.)));
}
vec2 local_xz(vec2 p, vec2 axe){
	return vec2(dot(p,axe),dot(p,vec2(-axe.y,axe.x)));
}
float murs_place(vec2 p){
	vec2 atelier = local_xz(p-vec2(-14.3,9.),vec2(-.4161,-.9093));
	float mur = min(pied(atelier,vec2(1.85)),pied(atelier-vec2(-3.39,.48),vec2(1.56,1.71)));
	vec2 mairie = local_xz(p-vec2(-18.,-5.),vec2(.2677,-.9635));
	mairie.x = abs(mairie.x);
	return min(mur,min(pied(mairie-vec2(3.59,-.91),vec2(1.58,2.42)),pied(mairie-vec2(0.,-.59),vec2(2.16,2.78))));
}
float murs_quai(vec2 p){
	vec2 halle = p-vec2(-47.,-29.);
	float mur = min(pied(halle+vec2(7.52,0.),vec2(.27,5.15)),pied(halle+vec2(0.,5.),vec2(7.715,.27)));
	halle.x -= 3.75*clamp(round(halle.x/3.75),-2.,2.);
	mur = min(mur,pied(vec2(halle.x,abs(halle.y)-5.),vec2(.41)));
	mur = min(mur,pied(local_xz(p-vec2(-50.35,-17.65),vec2(.9759,-.2182)),vec2(3.12,2.625)));
	return min(mur,pied(local_xz(p-vec2(-59.4,-16.3),vec2(.9916,-.1296)),vec2(3.12,2.625)));
}

// Seuls les dessus des deux îles sont concernés. Les motifs fins s'effacent
// avec leur empreinte à l'écran, sans toucher au calcul des joints.
vec3 patine(vec3 c, vec2 p, vec2 q, float bord, float chemin, float grain, float pixel, bool quai){
	float mur = quai ? murs_quai(p) : murs_place(p);
	float zone = vb(p*.29+3.);
	float usure = smoothstep(.44,.8,chemin);
	float libre = 1.-smoothstep(.10,.25,chemin);
	float detail = 1.-smoothstep(.025,.105,pixel);
	float bruit = zone*.6+grain*.4;
	c *= mix(vec3(.89,.88,.92),vec3(1.08,1.05,.99),zone);
	c = mix(c,vec3(1.,.92,.78),usure*(.10+.25*bruit));

	// Quelques cassures anguleuses qui s'amenuisent au milieu de la pierre.
	float graine = hb(floor(q)+vec2(73.,29.));
	if(graine<.047 && detail>0.){
		vec2 f = fract(q);
		if(graine<.0235) f.y=1.-f.y;
		float x = f.x-.19-fract(graine*83.)*.58;
		float trait = abs(x+.45*f.y-.93*max(0.,f.y-.24)+.84*max(0.,f.y-.41)+.034*(grain-.5));
		c *= 1.-.44*detail*libre*(1.-smoothstep(.28,.79,f.y))*(1.-smoothstep(.003,.012+pixel*.48,trait));
	}

	// Joints végétalisés, surtout le long des soubassements.
	float abri = 1.-smoothstep(.1,2.1,mur);
	if(libre>0. && detail>0. && bord<.105){
		// De petites colonies discontinues, sans quadrillage vert.
		float pousse = vb(p*3.8)*.46+bruit*.54+.13*abri;
		float mousse = smoothstep(.53,.73,pousse);
		float touffe = smoothstep(.69,.86,pousse+.13*(grain-.5));
		float brins = smoothstep(.32,.72,vb(p*15.)*.7+grain*.3);
		float rayon = .012+.04*mousse+(.04*touffe+.01*mousse)*brins*detail;
		float plante = 1.-smoothstep(.006,rayon,bord);
		vec3 vert = mix(vec3(.17,.22,.07),vec3(.46,.59,.19),.5*grain+.5*touffe);
		c = mix(c,vert,plante*mousse*libre*detail*.88);
	}
	c *= 1.-.38*(1.-smoothstep(.0,.68,mur))-.09*abri;

	// Quais sud et est du chantier, pontons au nord de la place.
	float rive = quai ? min(-11.7-.077*(p.x+47.)-p.y,-27.5-p.x) : p.y+17.1+.08*p.x;
	float humide = 1.-smoothstep(.45,4.7,rive+2.6*(bruit-.5));
	c *= mix(vec3(1.),vec3(.62,.71,.79),humide*libre);
	if(rive<5. && libre>0.){
		vec2 bassin = quai ? p-vec2(-35.35,-15.05) : p-vec2(-4.2,-15.8);
		vec2 petit = quai ? p-vec2(-30.1,-17.8) : p-vec2(3.9,-16.1);
		float contour = min(length(bassin*vec2(.68,1.92)),length(petit*vec2(1.6,.93)));
		contour += .69*(vb(p*2.35)-.5)+.28*(grain-.5);
		float flaque = (1.-smoothstep(.81-pixel,.86+pixel,contour))*(1.-smoothstep(4.,5.,rive));
		float reflet = smoothstep(.42,.88,grain+.24*sin(p.y*6.+zone));
		c *= 1.-.24*(1.-smoothstep(.82,1.3,contour));
		c = mix(c,mix(vec3(.20,.29,.32),vec3(.55,.68,.70),reflet),flaque*libre*.63);
	}
	return c;
}
float bande(float x, float r, float l, float aa){
	return 1. - smoothstep(l-aa,l+aa,abs(x-r));
}
// Lots de quai : alpha 0 sur le sol, 1 sur les parapets, 0,5 sur le bois.
// Les dalles classiques (sans attribut de couleur) ont un blanc pur.
void fragment(){
	if(COLOR.a>.2 && COLOR.b<.99){
		visibilite = abs(monde.y)<.01 ? eclairage_sol(monde) : 1.;
		vec3 pierre = COLOR.rgb;
		if(COLOR.a>.8){
			float filtre=clamp(fwidth(monde.y),.004,.08);
			pierre=mix(pierre,vec3(.07,.45,.78),1.-smoothstep(.024,.024+filtre,abs(monde.y-.56)));
			pierre*=.77+.23*smoothstep(-.15,-.11,monde.y);
		}
		vec2 motif = monde.xz+vec2(.48,.75)*monde.y;
		ALBEDO = pierre*(.66+.47*texture(roche,motif*.55).r);
		ROUGHNESS=.91;
	}else{
	vec2 p = monde.xz;
	bool sol = normale.y > .7;
	visibilite = sol ? eclairage_sol(monde) : 1.;
	vec2 uv = sol ? p : vec2(monde.x + monde.z, monde.y);
	float pixel_sol = length(fwidth(p));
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
		// Usure circulaire avant la pose des incrustations de la rose.
		if(d<7.45){
			float passage = 1.-smoothstep(.22,1.44,abs(d-5.22));
			c *= 1.+.14*passage+.18*(vb(p*.29+3.)-.5);
		}
		vec3 bleu = vec3(.025,.25,.46);
		vec3 or = vec3(.98,.57,.13);
		if(d>7.){
			float masque = texture(chemins,(p+vec2(80.,40.))*12./2048.).r;
			float l = max(.035, fwidth(masque)*.5);
			bool gazon = prairie && p.y > -42.;
			vec3 fond = gazon ? mix(vec3(.18,.34,.09),vec3(.39,.52,.15),t) : c;
			c = mix(fond,vec3(.65,.55,.44),smoothstep(.34-l,.34+l,masque));
			c = mix(c,mix(vec3(.95,.83,.62),vec3(.84,.72,.56),h),smoothstep(.42-l,.42+l,masque));
			bool quai = p.x < -26.5 && p.y < -7. && p.y > -40. && p.x+p.y < -40.;
			bool place = p.x > -29.5 && p.x < 22.5 && p.y > -21. && p.y < 19.;
			if(!prairie && d>=7.45 && (place || quai)){
				c = patine(c,p,q,bord,masque,t,pixel_sol,quai);
			}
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
}
