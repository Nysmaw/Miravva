shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 u=w.xz;float t=TIME;
	float a=vb(u*vec2(.55,1.5)+vec2(t*.35,t*.12)),b=vb(u*vec2(1.2,3.1)-vec2(t*.4,-t*.15)),f=a*.6+b*.4;
	vec3 c=mix(vec3(.01,.20,.29),vec3(.04,.42,.46),smoothstep(.25,.75,f));
	float x=abs(a-.5+.25*(b-.5));c=mix(c,vec3(.40,.86,.84),.14*smoothstep(.10,.0,x));
	c+=vec3(.9,.9,.8)*smoothstep(.80,.9,f)*.6;
	vec2 d=abs(u-vec2(.6,1.))-vec2(8.6,8.6);float m=length(max(d,0.))+min(max(d.x,d.y),0.);
	c=mix(c,vec3(.85,.97,.95),smoothstep(.55,.0,m+.35*(a-.5))*.8);
	ALBEDO=c;ROUGHNESS=1.;
}
