shader_type spatial;
render_mode specular_disabled;
uniform sampler2D bois : filter_linear_mipmap,repeat_enable;
uniform sampler2D pierre : filter_linear_mipmap,repeat_enable;
varying vec3 p;
void vertex(){
	p=VERTEX;
}
void fragment(){
	int nature=int(round(COLOR.a*10.));
	vec3 c=COLOR.rgb;
	vec2 bord=min(UV2,1.-UV2)/max(fwidth(UV2),vec2(.0001));
	float ligne=1.-smoothstep(.0,.88,min(bord.x,bord.y));
	if(nature==0){
		vec2 unite=fwidth(UV)/max(fwidth(UV2),vec2(.00001));
		vec2 uv=(unite.x>unite.y ? UV.yx : UV)*vec2(.95,.36);
		c*=.47+.96*texture(bois,uv).r;
	}else if(nature==1){
		// Rangées décalées, léger relief arrondi de chaque tuile vernissée.
		vec2 q=vec2(p.x/.32,abs(p.z)/.31);
		float aa=max(fwidth(q.x),fwidth(q.y));
		q.x+=.5*mod(floor(q.y),2.);
		vec2 f=fract(q);
		float joint=min(min(f.x,1.-f.x),min(f.y,1.-f.y));
		float relief=.62+.28*sin(f.x*3.14159)+.22*f.y;
		relief+=.45*smoothstep(.78,.97,f.y);
		c*=mix(relief*(.38+.62*smoothstep(.0,aa+.025,joint)),.94,smoothstep(.18,.65,aa));
	}else if(nature==2){
		c*=.66+.48*texture(pierre,UV*.63).r;
	}else if(nature==4){
		EMISSION=vec3(1.,.51,.075);
	}else if(nature==5){
		c*=.76+.3*texture(pierre,UV*1.6).r;
		ligne=0.;
	}
	c*=1.-.44*ligne;
	// Charpente abritée et contact au pied des objets.
	float abri=smoothstep(0.,2.8,min(7.85-abs(p.x),5.25-abs(p.z)))*(1.-smoothstep(4.5,6.1,p.y));
	c*=mix(vec3(1.),vec3(.74,.69,.65),abri);
	c*=.84;
	c*=.71+.29*smoothstep(0.,.32,p.y);
	ALBEDO=c;
	ROUGHNESS=.88;
}
