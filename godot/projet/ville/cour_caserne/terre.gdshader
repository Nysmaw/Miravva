shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "res://shaders/commun.gdshaderinc"
#include "res://ville/sol.gdshaderinc"
uniform sampler2D argile:source_color,repeat_enable,filter_linear_mipmap;
varying vec3 monde;
void vertex(){monde=VERTEX;}
float pas(vec2 p){
	vec2 id=floor(p);
	vec2 d=fract(p)-.5;
	d.x+=.12*sign(fract(id.y*.5)-.25)+.27*(hb(id)-.5);
	d.y+=.36*(hb(id+6.)-.5);
	float semelle=length((d-vec2(0.,.04))*vec2(8.,4.7));
	float talon=length((d+vec2(.0,.28))*vec2(9.,11.));
	return (1.-smoothstep(.72,1.1,min(semelle,talon)))*smoothstep(.3,.91,hb(id+1.));
}
void fragment(){
	vec2 p=monde.xz;
	vec2 d=p-vec2(13.,74.2);
	vec2 q=mat2(vec2(.894,-.447),vec2(.447,.894))*d;
	vec2 a=abs(q)-vec2(4.5,2.5);
	float bord=length(max(a,vec2(0.)))-1.5;
	float sente=length(d-vec2(clamp(d.x,-13.,0.),.18*d.x+.6*sin(.56*d.x)))-.61;
	float n=vb(p*1.6)+.52*vb(p*5.)+.35*vb(p*24.)-.94;
	float r=min(bord,sente)+n*.87;
	if(r>.18 || p.x<1.53)discard;
	visibilite=eclairage_sol(monde);
	float use=min(length(p-vec2(9.7,72.)),min(length(p-vec2(12.35,73.)),length(p-vec2(10.65,75.2))));
	vec3 terre=texture(argile,p*.19).rgb;
	vec3 c=mix(vec3(.325,.236,.145),vec3(.625,.515,.36),.47+.35*n+.36*(1.-smoothstep(.3,1.2,use)));
	c*=.805+terre*.38;
	c*=1.-.18*pas((q.yx+vec2(.31*sin(q.x*1.7),.56*sin(q.y*1.23)))*vec2(1.37,1.83))*(1.-smoothstep(.02,.13,fwidth(q.x)));
	float vert=smoothstep(-.76,.18,r);
	if(sente<bord)vert=max(vert,.36+.17*n);
	vert=max(vert,1.-smoothstep(1.53,2.52,p.x));
	ALBEDO=mix(c,vec3(.232,.40,.093)*(.98+.25*n),vert);
}
