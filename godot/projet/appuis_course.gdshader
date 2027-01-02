shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float age = 0.0;
uniform float sens = 1.0;
uniform float force_effet = 1.0;
uniform int sol = 0;

// Garder la base de la touche au point de contact, même en vue plongeante.
void vertex(){
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.,0.,0.,1.)).xyz;
	vec2 decalage = vec2(VERTEX.x * sens, VERTEX.y + .5);
	POSITION = PROJECTION_MATRIX * vec4(centre + vec3(decalage * vec2(.75,.43) * force_effet,0.),1.);
}

// Trait courbe effilé aux deux extrémités, avec une arête de pinceau irrégulière.
float trait(vec2 p, vec2 a, vec2 b, float largeur, float courbe){
	vec2 d = b-a;
	float u = clamp(dot(p-a,d)/dot(d,d),0.,1.);
	float forme = 4.*u*(1.-u);
	float bord = largeur * forme * (1.1-.48*u+.12*sin(27.*u));
	vec2 q = p-a-u*d;
	q.y -= courbe*forme;
	return (1.-smoothstep(bord*.48,bord+.018,length(q))) * smoothstep(0.,.12,forme);
}

void fragment(){
	float t = age;
	vec2 p = vec2(UV.x-.5,1.-UV.y);
	float ouverture = 1.-(1.-t)*(1.-t);
	float alpha = 1.-smoothstep(.38,1.,t);
	vec3 teinte;
	if(sol==2){
		// Des brins projetés sur de petites trajectoires en cloche.
		float h = 2.45*t*(1.-t);
		vec2 a = vec2(.25*t,.06+h);
		vec2 b = vec2(-.34*t,.04+h*.69);
		vec2 c = vec2(.41*t,.02+h*.44);
		float vert = trait(p,a,a+vec2(.035+.09*t,.26-.25*t),.042,.02);
		vert += trait(p,b,b+vec2(-.12,.15-.26*t),.036,.042);
		float jaune = trait(p,c,c+vec2(.085,.12-.15*t),.035,.014);
		teinte = mix(vec3(.60,.81,.19),vec3(.99,.93,.40),clamp(jaune+.35*p.y,0.,1.));
		alpha *= min(1.,vert+jaune);
	}else{
		p.x /= .38+.62*ouverture;
		p.y -= .18*t;
		float voile = trait(p,vec2(-.29,.04),vec2(.39,.07+.22*t),.158,.09);
		float clair = trait(p,vec2(-.12,.09+.13*t),vec2(.31,.18+.32*t),.106,.076);
		float eclat = trait(p,vec2(-.16,.11+.11*t),vec2(-.43,.2+.32*t),.058,.033);
		eclat += trait(p,vec2(.26,.26+.14*t),vec2(.46,.29+.3*t),.046,.022);
		teinte = sol==0 ? vec3(1.,.975,.87) : vec3(.98,.71,.37);
		teinte = mix(teinte,vec3(1.,.94,.69),min(1.,.82*clair+.62*eclat));
		alpha *= min(.88,.55*voile+.78*clair+.8*eclat);
	}
	ALBEDO = teinte;
	ALPHA = alpha*force_effet;
}
