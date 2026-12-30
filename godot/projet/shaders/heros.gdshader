shader_type spatial;
render_mode specular_disabled,cull_disabled;
#include "res://ville/soleil.gdshaderinc"
global uniform vec3 heros;
varying float exposition;
uniform sampler2D poses:filter_nearest;uniform sampler2D normales:filter_nearest;uniform sampler2D visage:source_color,filter_linear_mipmap,repeat_disable;
uniform float pose=0.;uniform float marche=0.;
varying vec3 c;varying float peau;varying vec2 fv;
ivec2 ou(int p){return ivec2(p%1024,p/1024);}
void vertex(){
	int id=int(round(UV.x))+1024*int(round(UV.y));
	float k=fract(pose)*30.;int a=int(k)%30,b=(a+1)%30;float f=fract(k);
	vec3 p=mix(texelFetch(poses,ou(id+(1+a)*10758),0).xyz,texelFetch(poses,ou(id+(1+b)*10758),0).xyz,f);
	vec3 n=texelFetch(normales,ou(id+(1+a)*10758),0).xyz*2.-1.;
	VERTEX=mix(texelFetch(poses,ou(id),0).xyz,p,marche);
	NORMAL=normalize(mix(texelFetch(normales,ou(id),0).xyz*2.-1.,n,marche));
	vec3 z=texelFetch(poses,ou(id),0).xyz*912./1.55;fv=vec2((600.+12.*z.x)/1200.,(-2664.+12.*(912.-z.y))/1100.);
	c=pow(COLOR.rgb,vec3(1.75));peau=COLOR.a>.5&&NORMAL.z>.02?1.:0.;
}
void fragment(){
	exposition = fixes ? soleil(heros) : 1.;
	vec3 k=c;
	if(peau>.99&&fv.x>0.&&fv.x<1.&&fv.y>0.&&fv.y<1.){vec4 v=texture(visage,fv);k=mix(k,v.rgb,v.a);}
	ALBEDO=k;ROUGHNESS=1.;RIM=.4;
}

// À rugosité 1, le terme de contour du héros est constant.
void light(){
	DIFFUSE_LIGHT += LIGHT_COLOR * (max(dot(NORMAL,LIGHT),0.) / PI + .4) * ATTENUATION * exposition;
}
