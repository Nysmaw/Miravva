shader_type spatial;
render_mode unshaded;
#include "art/commun.gdshaderinc"
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 u=w.xz;float t=TIME;
	float a=vb(u*vec2(.55,1.5)+vec2(t*.35,t*.12)),b=vb(u*vec2(1.2,3.1)-vec2(t*.4,-t*.15)),f=a*.6+b*.4;
	vec3 c=mix(vec3(.01,.34,.43),vec3(.08,.70,.65),smoothstep(.25,.75,f));
	float x=abs(a-.5+.25*(b-.5));c=mix(c,vec3(.40,.86,.84),.14*smoothstep(.10,.0,x));
	c+=vec3(.9,.9,.8)*smoothstep(.80,.9,f)*.6;
	float d=abs(u.y+90.+2.*sin(u.x*.14)*smoothstep(3.,16.,abs(u.x)));
	float riv=1.-smoothstep(3.6,4.65,d);float plage=1.-smoothstep(1.1,4.6,abs(u.x+99.-2.5*sin(u.y*.09)));
	c=mix(c,vec3(.88,1.,.98),smoothstep(.37,.77,max((1.-riv)*smoothstep(-88.,-78.,u.x),plage)*(.35+a*.62+b*.24))*smoothstep(-105.,-101.,u.x));
	ALBEDO=c;ROUGHNESS=1.;
}
