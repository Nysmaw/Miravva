shader_type spatial;
render_mode specular_disabled,cull_disabled,ambient_light_disabled;
#include "res://route3d/lumiere.gdshaderinc"
uniform float couvert;
varying vec2 feuille_uv;
varying vec3 local;
varying float exposition;
#include "res://shaders/mouvement.gdshaderinc"
uniform sampler2D visage:source_color,filter_linear_mipmap,repeat_disable;
uniform bool cheveux_mats=false;
uniform bool visage_clair=false;
varying float machoire;
varying vec3 c;varying vec3 vn;varying float meche;varying float peau;varying vec2 fv;
// Dessiner une mèche : c = (ton, largeur, longueur). Traits et reflet aux bords nets.
vec3 cheveu(vec3 m){
	float w=m.g*2.-1.,v=m.b;
	if(m.r>.9)return vec3(.105,.080,.080);
	vec3 k=vec3(.188,.143,.133)*(.80+.44*m.r+.12*cos(w*3.1));
	float fin=fwidth(w)*.7+.004;
	// Les cheveux mats conservent le modelé, les traits et les ombres.
	if(!cheveux_mats){
		float arc=.302+.046*sin(m.r*24.)+.034*w*w+.015*sin(w*9.+m.r*20.);
		float ep=.022*(1.-w*w*1.25)*(.75+.5*abs(sin(w*5.+m.r*11.)));
		float fv2=fwidth(v)*.7+.002;
		k=mix(k,vec3(.314,.249,.220),smoothstep(-fv2,fv2,ep-abs(v-arc)));
	}
	// Deux longs traits de pinceau suivent la mèche.
	for(int i=0;i<2;i++){
		float x=(i==0?-.42:.30)+.10*sin(v*5.+m.r*30.+float(i)*2.)+.12*(m.r-.5);
		float l=.045*smoothstep(.40+.12*float(i),.62,v)*(1.-smoothstep(.86,.98,v));
		k=mix(k,vec3(.085,.062,.062),1.-smoothstep(l-fin,l+fin,abs(w-x)+(l<.002?1.:0.)));
	}
	if(!cheveux_mats) k+=vec3(.043,.029,.017)*smoothstep(.42,.95,cos(14.*w+sin(v*9.+m.r)))*smoothstep(.09,.27,v)*(1.-smoothstep(.58,.93,v));
	return k;
}
void vertex(){
	vec3 repos;
	animer(UV,VERTEX,NORMAL,repos);
	vec3 z=repos*912./1.55;fv=vec2((600.+12.*z.x)/1200.,(-2664.+12.*(912.-z.y))/1100.);
	local=repos;
	vec3 monde=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	feuille_uv=monde.xz-vec2(.63,.24)*(monde.y-MODEL_MATRIX[3].y);
	c=COLOR.rgb;
	meche=COLOR.a>.2&&COLOR.a<.4?1.:0.;
	peau=COLOR.a>.5&&NORMAL.z>.02?1.:0.;
	machoire=visage_clair&&COLOR.a>.5?1.-smoothstep(1.09,1.125,repos.y):0.;
	vn=MODELVIEW_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	NORMAL=normalize(vn); // Certaines mèches ont leurs triangles retournés.
	float shade=couvert*canopee(vb(feuille_uv*3.1),vb(feuille_uv*12.),vb(feuille_uv*.6));
	exposition=.86-.74*shade;
	vec3 k=meche>.5?cheveu(c):c;
	if(peau>.99&&fv.x>0.&&fv.x<1.&&fv.y>0.&&fv.y<1.){vec4 v=texture(visage,fv);k=mix(k,v.rgb,v.a);}
	// Quelques plis et variations de pigment ancrés sur le modèle au repos.
	float tissu=smoothstep(.02,.13,k.g-k.r);
	float plis=sin(local.y*58.+local.x*17.+sin(local.x*30.)*1.6);
	float grain=sin(local.y*163.+local.z*53.+sin(local.x*85.));
	k*=1.+.034*grain+tissu*(.073*plis-.09);
	ALBEDO=k*mix(vec3(1.),vec3(.69,.75,.93),shade);ROUGHNESS=1.;
}

// Ombres violettes et lumière ocre échantillonnée au sol.
void light(){
	float d=dot(NORMAL,LIGHT);
	float jour=.68*smoothstep(-.4,.85,d)+.32*smoothstep(.06,.22,d);
	vec3 ton=mix(vec3(.43,.45,.52),vec3(1.28,1.13,.91),jour);
	float bord=pow(1.-max(0.,dot(NORMAL,VIEW)),3.)*smoothstep(.2,.8,d);
	DIFFUSE_LIGHT+=ton*mix(.76,1.09,exposition)+bord*vec3(.75,.49,.21);
}
