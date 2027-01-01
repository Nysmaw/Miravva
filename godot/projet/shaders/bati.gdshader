shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "commun.gdshaderinc"
uniform sampler2D roche:source_color,filter_linear_mipmap,repeat_enable;
uniform float neuf=0.;   // 1 = crépi entretenu, sans briques apparentes
uniform float grain=.25;uniform float brillant=0.;uniform float usure=1.;uniform float mur=0.;uniform float bois=0.;uniform float pierre=0.;
uniform float peint=0.;uniform sampler2D p_mur:filter_linear_mipmap_anisotropic,repeat_enable;uniform sampler2D p_bois:filter_linear_mipmap_anisotropic,repeat_enable;uniform sampler2D p_pierre:filter_linear_mipmap_anisotropic,repeat_enable;
// Matière peinte, ramenée à sa couleur moyenne : la teinte de chaque pièce est gardée.
vec3 lin(vec3 t){return pow(t,vec3(2.2));}
vec3 matiere(vec3 t,vec3 moyenne,float force){return pow(clamp(lin(t)/moyenne,.2,2.2),vec3(force));}
varying vec2 pose;
uniform float decale=0.;
varying vec3 l;varying vec3 n;varying vec3 c;varying float ao;
void vertex(){l=VERTEX;n=NORMAL;c=pow(COLOR.rgb,vec3(1.75));ao=COLOR.a;pose=UV;}
void fragment(){
	vec2 u=abs(n.x)>.6?l.zy:(abs(n.y)>.6?l.xz:l.xy);
	float t=dot(texture(roche,u*.45).rgb,vec3(.33)),g=vb(u*.9)*.6+vb(u*2.7+3.)*.4;
	vec3 k=c*mix(1.,.66+t*.9,grain*(1.-.8*peint));
	vec2 up=pose.x>5.?pose:u;
	k*=mix(vec3(1.),mix(vec3(.88,.84,.86),vec3(1.06,1.03,.97),g),usure);
	if(peint>.5){
		if(mur>.5)k*=matiere(texture(p_mur,u/3.4).rgb,vec3(.98,.80,.52),.9);
		if(pierre>.5)k*=matiere(texture(p_pierre,up/1.5).rgb,vec3(.90,.70,.48),.95);
		if(bois>.5){vec3 b=lin(texture(p_bois,up).rgb);float lb=dot(b,vec3(.3,.6,.1))/.45;k*=pow(lb,1.25);k=mix(k,b*.85,.6*step(c.b*2.2,c.r)*step(.12,c.r));}
	}
	if(mur>.5&&abs(n.y)<.5){
		// Crépi : grandes nuances ocre, coulures, et pierres qui réapparaissent par endroits.
		k*=mix(mix(vec3(1.03,.90,.74),vec3(1.02,.96,.88),peint),vec3(1.),smoothstep(.2,.62,vb(u*vec2(.55,.4)+9.)*.7+vb(u*1.9)*.3));
		k*=1.-.11*(1.-peint*.6)*smoothstep(.5,.85,vb(vec2(u.x*5.,u.y*.55)))*smoothstep(.35,.7,vb(u*.7+20.));
		float m=vb(u*.62+vec2(3.7,1.2)+decale)*.68+vb(u*3.1)*.2+vb(u*9.)*.12-.3*neuf;
		float p=smoothstep(.69,.71,m);
		vec2 q=u/vec2(.36,.17);
		float detail=1.-smoothstep(.12,.6,length(fwidth(q)));
		q.x+=.5*mod(floor(q.y),2.);vec2 f=fract(q);float j=min(min(f.x,1.-f.x)*.36,min(f.y,1.-f.y)*.17);
		vec3 b=mix(vec3(.50,.27,.15),vec3(.74,.48,.29),mix(.5,hb(floor(q)),detail))*(.6+t*.8);b=mix(vec3(.44,.34,.25),b,mix(.68,smoothstep(.008,.02,j),detail));
		k=mix(k*(1.-.35*smoothstep(.66,.69,m)*(1.-p)),b,p);
	}
	if(pierre>.5&&peint<.5){
		// Pierre : veines, éclats sombres, un peu de mousse vers le bas.
		float e=vb(u*3.3+l.z)*.6+vb(u*11.)*.4;k*=mix(vec3(.88,.84,.80),vec3(1.05,1.04,1.0),smoothstep(.2,.7,e));
		k=mix(k,k*vec3(.70,.80,.48),.6*smoothstep(.6,.8,vb(l.xz*2.1+l.y*1.7))*smoothstep(1.2,.1,l.y));
	}
	if(bois>.5&&peint<.5){float v=vb(vec2(u.x*34.,u.y*2.2))*.6+vb(vec2(u.x*80.,u.y*4.))*.4;k*=mix(.74,1.16,v);}
	k*=mix(1.,smoothstep(-.35,.75,l.y+.35*(g-.5))*.28+.72,usure);
	// Ombre douce calculée d'avance, tirant vers un brun violet.
	float o=clamp(ao*1.12,0.,1.);
	k*=mix(vec3(.40,.31,.33),vec3(1.),smoothstep(.0,.62,o));
	if(brillant>.5){vec3 r=reflect(-VIEW,NORMAL);k+=vec3(.20,.34,.38)*pow(1.-abs(dot(VIEW,NORMAL)),2.)+vec3(.24,.30,.30)*smoothstep(.55,.62,fract((u.x+u.y)*.55))*smoothstep(.80,.73,fract((u.x+u.y)*.55))*.3;}
	if(!FRONT_FACING)NORMAL=-NORMAL;
	// Lumière chaude renvoyée par les dalles.
	EMISSION=k*vec3(.20,.13,.07)*smoothstep(.5,-.6,n.y)*smoothstep(5.,0.,l.y)*o;
	ALBEDO=k;ROUGHNESS=1.;
}
