shader_type spatial;
render_mode specular_disabled;
uniform sampler2D bois : filter_linear_mipmap,repeat_enable;
uniform sampler2D pierre : filter_linear_mipmap,repeat_enable;
uniform sampler2D mur : filter_linear_mipmap,repeat_enable;
// Demi-emprise des cinq façades de la rue du Héros. Zéro conserve l’enduit classique.
uniform vec2 demi_murs = vec2(0.);
instance uniform vec4 enduit = vec4(0.);
varying vec3 local;

float patine(vec2 uv) {
	return clamp(.60 + 2.8*(texture(mur,uv).b-.745),.05,1.);
}
void vertex(){
	local = VERTEX;
}
void fragment(){
	int nature = int(round(COLOR.a*10.));
	vec3 c = COLOR.rgb;
	if(enduit.a>.5){
		if(nature==4) c = mix(c,enduit.rgb,.88);
		if(nature==0 && c.b>c.r*1.35) c = mix(c,vec3(.16,.29,.45)*(.6+c.g),.85);
	}
	vec2 bord = min(UV2,1.-UV2)/max(fwidth(UV2),vec2(.0001));
	float ligne = 1.-smoothstep(.0,.97,min(bord.x,bord.y));
	if(nature==0){
		vec2 unite = fwidth(UV)/max(fwidth(UV2),vec2(.00001));
		vec2 uv = (unite.x>unite.y ? UV.yx : UV)*vec2(.93,.34);
		c *= .42+.98*texture(bois,uv).r;
	}else if(nature==1 || nature==6){
		// Les deux faîtages sont perpendiculaires. Arrondir les tuiles dans le sens de la pente.
		vec2 q = nature==1 ? local.xz : local.zx;
		q = vec2(q.x/.245,abs(q.y)/(nature==1 ? .27091 : .24143));
		vec2 f = fract(q);
		float bombe = sin(f.x*3.14159);
		// Lisser la marche entre deux rangs sur un pixel, puis estomper les
		// tuiles au loin : sans cela les toits scintillent quand la caméra bouge.
		vec2 pas = fwidth(q);
		float aa = clamp(pas.y*1.5,.015,.5);
		float ombre = smoothstep(.0,aa+.04,f.y);
		float reflet = smoothstep(.79,.98,f.y)*(1.-smoothstep(1.-aa,1.,f.y));
		float loin = .8*smoothstep(.28,.85,max(pas.x,pas.y));
		float fondu = f.y*(1.-smoothstep(1.-aa,1.,f.y));
		float relief = (.66+.44*bombe)*(.56+.44*ombre+.2*fondu);
		c *= mix(relief,1.03,loin);
		reflet *= 1.-loin*.8;
		c += vec3(.12,.22,.28)*reflet*bombe;
	}else if(nature==2){
		c *= .59+.54*texture(pierre,UV*.63).r;
	}else if(nature==4){
		if(demi_murs.x > 0.){
			// Projection en mètres, continue entre les étages.
			vec2 p = vec2(local.x - local.z, local.y);
			vec2 marge = demi_murs - abs(local.xz);
			float coin = 1.-smoothstep(.12,.68,max(marge.x,marge.y));
			float pied = 1.-smoothstep(.45,2.15,p.y);
			float grain = patine(p*.73);
			float voile = patine(p*.18+vec2(.31,.6));
			c *= clamp(1.125+.32*(voile-.60)+.21*(grain-.60),.77,1.30)*(1.-.15*pied);
			vec2 rang = p/vec2(.42,.19);
			float aa = max(fwidth(rang.x),fwidth(rang.y));
			rang.x += .5*mod(floor(rang.y),2.);
			vec2 joint = abs(fract(rang)-.5);
			float bloc = 1.-smoothstep(.41,.49,max(joint.x,joint.y));
			float usure = .54*grain+.46*voile-.09*coin-.07*pied;
			float eclat = (1.-smoothstep(.275,.39,usure))*(1.-smoothstep(.12,.55,aa));
			vec3 brique = mix(vec3(.84,.72,.56),vec3(.64,.39,.24),bloc);
			c = mix(c,brique*(.57+.56*grain),eclat*.67);
		}else{
			c *= .49+.65*texture(mur,UV*.29).r;
		}
		ligne = 0.;
	}else if(nature==5){
		c *= .92+.08*cos(UV.x*18.);
	}
	float au_sol = smoothstep(0.,.59,local.y);
	float rive = demi_murs.x > 0. ? 1. : 1.-.21*smoothstep(2.84,3.48,local.y)*(1.-smoothstep(3.48,3.78,local.y));
	ALBEDO = c*(1.-.41*ligne)*(.63+.37*au_sol)*rive*.85;
	ROUGHNESS = .91;
}
