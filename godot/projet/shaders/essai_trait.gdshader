shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
uniform float epais=.006;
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
varying vec3 c;varying float peau;varying vec2 fv;
ivec2 ou(int p){return ivec2(p%1024,p/1024);}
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
	// Largeur presque constante à l'écran, bornée pour ne pas manger le visage de loin.
	vec4 vue=MODELVIEW_MATRIX*vec4(VERTEX,1.);
	float loin=PROJECTION_MATRIX[3][3]>.5?1./PROJECTION_MATRIX[1][1]:-vue.z/PROJECTION_MATRIX[1][1];
	VERTEX+=NORMAL*clamp(loin*epais,.0018,.009);
	// Reculer le trait : seules les silhouettes ressortent, pas les petits reliefs.
	VERTEX-=normalize((inverse(MODELVIEW_MATRIX)*vec4(PROJECTION_MATRIX[3][3]>.5?vec4(0.,0.,1.,0.):vec4(0.,0.,0.,1.))).xyz-(PROJECTION_MATRIX[3][3]>.5?vec3(0.):VERTEX))*(COLOR.a>.5?.05:.014);
	c=COLOR.a>.2&&COLOR.a<.4?vec3(.05,.035,.035):COLOR.rgb*COLOR.rgb*.28;
}
void fragment(){ALBEDO=c;}
