shader_type spatial;
render_mode specular_disabled,cull_disabled,ambient_light_disabled;
#include "res://ville/soleil.gdshaderinc"
global uniform vec3 heros;
varying float exposition;
uniform sampler2D poses:filter_nearest;uniform sampler2D normales:filter_nearest;uniform sampler2D visage:source_color,filter_linear_mipmap,repeat_disable;
uniform int sommets = 10758; // Maillage historique par défaut, surcharge par matériau.
uniform float pose=0.;uniform float marche=0.;
uniform sampler2D course_pos:filter_nearest;
uniform sampler2D course_nor:filter_nearest;
uniform float phase_course=0.;
uniform float course=0.;
uniform float inclinaison=0.;
varying vec3 c;varying vec3 vn;varying float meche;varying float peau;varying vec2 fv;
ivec2 ou(int p){return ivec2(p%1024,p/1024);}
// Dessiner une mèche : c = (ton, largeur, longueur). Traits et reflet aux bords nets.
vec3 cheveu(vec3 m){
	float w=m.g*2.-1.,v=m.b;
	if(m.r>.9)return vec3(.105,.080,.080);
	vec3 k=vec3(.190,.152,.148)*(.90+.22*m.r);
	float fin=fwidth(w)*.7+.004;
	// Reflet en arc, brisé en dents d'une mèche à l'autre.
	float arc=.335+.05*w*w+.035*sin(w*9.+m.r*20.);
	float ep=.050*(1.-w*w*1.25)*(.75+.5*abs(sin(w*5.+m.r*11.)));
	float fv2=fwidth(v)*.7+.002;
	k=mix(k,vec3(.40,.325,.315),smoothstep(-fv2,fv2,ep-abs(v-arc)));
	// Deux longs traits de pinceau suivent la mèche.
	for(int i=0;i<2;i++){
		float x=(i==0?-.42:.30)+.10*sin(v*5.+m.r*30.+float(i)*2.)+.12*(m.r-.5);
		float l=.045*smoothstep(.40+.12*float(i),.62,v)*(1.-smoothstep(.86,.98,v));
		k=mix(k,vec3(.085,.062,.062),1.-smoothstep(l-fin,l+fin,abs(w-x)+(l<.002?1.:0.)));
	}
	return k;
}
void vertex(){
	int id=int(round(UV.x))+1024*int(round(UV.y));
	vec3 repos = texelFetch(poses,ou(id),0).xyz;
	vec3 p = repos;
	vec3 n = texelFetch(normales,ou(id),0).xyz;
	if(marche>0.){
		if(course<1.){
			float k=fract(pose)*30.;
			int a=int(k)%30;
			ivec2 u=ou(id+(1+a)*sommets), v=ou(id+(1+(a+1)%30)*sommets);
			p=mix(texelFetch(poses,u,0).xyz,texelFetch(poses,v,0).xyz,fract(k));
			n=mix(texelFetch(normales,u,0).xyz,texelFetch(normales,v,0).xyz,fract(k));
		}
		if(course>0.){
			float k=fract(phase_course)*30.;
			int a=int(k)%30;
			ivec2 u=ou(id+a*sommets), v=ou(id+(a+1)%30*sommets);
			p=mix(p,mix(texelFetch(course_pos,u,0).xyz,texelFetch(course_pos,v,0).xyz,fract(k)),course);
			n=mix(n,mix(texelFetch(course_nor,u,0).xyz,texelFetch(course_nor,v,0).xyz,fract(k)),course);
		}
	}
	VERTEX=mix(repos,p,marche);
	NORMAL=normalize(mix(texelFetch(normales,ou(id),0).xyz,n,marche)*2.-1.);
	// Incliner le buste autour des hanches, sans déplacer les appuis.
	float angle=-inclinaison*clamp((repos.y*912./1.55-363.836)/112.,0.,1.);
	mat2 virage=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
	vec2 pivot=vec2(0.,398.*1.55/912.);
	VERTEX.xy=pivot+virage*(VERTEX.xy-pivot);
	NORMAL.xy=virage*NORMAL.xy;
	vec3 z=repos*912./1.55;fv=vec2((600.+12.*z.x)/1200.,(-2664.+12.*(912.-z.y))/1100.);
	c=COLOR.rgb;
	meche=COLOR.a>.2&&COLOR.a<.4?1.:0.;
	peau=COLOR.a>.5&&NORMAL.z>.02?1.:0.;
	vn=MODELVIEW_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	NORMAL=normalize(vn); // Certaines mèches ont leurs triangles retournés.
	exposition = fixes ? soleil(heros) : 1.;
	vec3 k=meche>.5?cheveu(c):c;
	if(peau>.99&&fv.x>0.&&fv.x<1.&&fv.y>0.&&fv.y<1.){vec4 v=texture(visage,fv);k=mix(k,v.rgb,v.a);}
	ALBEDO=k;ROUGHNESS=1.;
}
uniform float seuil=.05;
// Deux tons nets, comme sur le dessin.
void light(){
	float jour=smoothstep(seuil-.02,seuil+.02,dot(NORMAL,LIGHT)+2.*peau)*smoothstep(.4,.6,ATTENUATION*exposition);
	vec3 teinte=mix(vec3(1.),LIGHT_COLOR/max(LIGHT_COLOR.r,max(LIGHT_COLOR.g,LIGHT_COLOR.b)),.25);
	DIFFUSE_LIGHT+=1.1*teinte*mix(vec3(.71,.65,.62),vec3(1.),jour);
}
