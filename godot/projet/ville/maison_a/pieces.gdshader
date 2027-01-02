shader_type spatial;
render_mode ambient_light_disabled,specular_disabled;
#include "res://shaders/commun.gdshaderinc"
#include "lumiere.gdshaderinc"
uniform sampler2D bois:filter_linear_mipmap,repeat_enable;
void vertex(){pos=VERTEX;dessus=NORMAL;}
void fragment(){
	vec3 n=normalize(dessus);
	int t=int(round(COLOR.a*10.));
	vec3 c=COLOR.rgb;
	float eclat=0.;
	if(t==0){
		float g=texture(bois,UV*vec2(1.9,.5)).r;
		float fil=vb(vec2(UV.x*58.,UV.y*2.6));
		float fente=smoothstep(.70,.80,vb(vec2(UV.x*41.+9.,UV.y*1.7+4.)));
		c*=.60+.50*g+.24*fil;
		c*=1.-.42*fente*step(c.b,c.r);
	}else if(t==1){
		float v=vb(pos.xz*7.)*.5+vb(pos.xz*23.)*.5;
		c*=.84+.30*v;
		float bord=smoothstep(.72,1.,UV.y);
		c=mix(c,c*1.16+vec3(.02,.03,.05),bord*.6);
		// Reflet vernissé, posé comme un trait de pinceau.
		c*=1.-.45*smoothstep(.955,.985,UV.y)*step(UV.y,.9995);
		eclat=1.35*smoothstep(.11,.03,abs(UV.x-.36))*smoothstep(.10,.3,UV.y)*smoothstep(.98,.7,UV.y)*(.45+.55*v);
	}else if(t==2){
		float v=vb(vec2(UV.x*26.,UV.y*9.))*.5+vb(pos.xy*5.+pos.z)*.5;
		c*=.74+.46*v;
		float tour=smoothstep(.016,.004,abs(UV.y-.735))+smoothstep(.014,.004,abs(UV.y-.665));
		c*=1.-.28*tour;
		c=mix(c,vec3(.95,.80,.66),smoothstep(.56,.76,vb(vec2(UV.x*9.,UV.y*17.))*.45+vb(vec2(UV.x*31.,UV.y*34.))*.55)*.42);
	}else if(t==3){
		float r=smoothstep(.10,.03,abs(fract((pos.x+pos.z-pos.y*.8)*1.5)-.5));
		c+=vec3(.10,.17,.27)*r;
		eclat=-1.;
	}
	jour=UV2.x;
	ALBEDO=c;
	EMISSION=c*ombre(n,UV2.y)+(eclat<0.?c*.55:vec3(.42,.55,.72)*eclat*jour*.42);
}
void light(){
	DIFFUSE_LIGHT+=clamp(dot(NORMAL,LIGHT),0.,1.)*ATTENUATION*LIGHT_COLOR/PI*jour*force;
}
