shader_type spatial;
render_mode specular_disabled;
uniform sampler2D bois : filter_linear_mipmap,repeat_enable;
uniform sampler2D pierre : filter_linear_mipmap,repeat_enable;
uniform sampler2D mur : filter_linear_mipmap,repeat_enable;
varying vec3 local;
void vertex(){
	local = VERTEX;
}
void fragment(){
	int nature = int(round(COLOR.a*10.));
	vec3 c = COLOR.rgb;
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
		float aa = clamp(fwidth(q.y),.015,.3);
		float ombre = smoothstep(.0,aa+.04,f.y);
		float reflet = smoothstep(.79,.98,f.y);
		c *= (.66+.44*bombe)*(.56+.44*ombre+.2*f.y);
		c += vec3(.12,.22,.28)*reflet*bombe;
	}else if(nature==2){
		c *= .59+.54*texture(pierre,UV*.63).r;
	}else if(nature==4){
		c *= .49+.65*texture(mur,UV*.29).r;
		ligne = 0.;
	}else if(nature==5){
		c *= .92+.08*cos(UV.x*18.);
	}
	float au_sol = smoothstep(0.,.59,local.y);
	float rive = 1.-.21*smoothstep(2.84,3.48,local.y)*(1.-smoothstep(3.48,3.78,local.y));
	ALBEDO = c*(1.-.41*ligne)*(.63+.37*au_sol)*rive*.85;
	ROUGHNESS = .91;
}
