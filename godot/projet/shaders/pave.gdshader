shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
uniform sampler2D roche:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D ombre:filter_linear,repeat_disable;uniform sampler2D herbe:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 w;varying vec3 n;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=NORMAL;}
void fragment(){
	vec2 u=n.y>.5?w.xz:(abs(n.x)>.5?w.zy:w.xy);u+=.05*vec2(vb(u*1.3),vb(u*1.3+8.));
	vec2 q=u/vec2(.92,.62);float r=floor(q.y);q.x+=.5*mod(r,2.)+.2*hb(vec2(r,2.));vec2 i=floor(q),f=fract(q);
	vec2 d=min(f,1.-f)*vec2(.92,.62);float e=min(d.x,d.y)+.012*(vb(u*9.)-.5);
	float h=hb(i+3.);float t=dot(texture(roche,u*.33+h).rgb,vec3(.33));
	vec3 c=mix(vec3(.62,.53,.43),vec3(.80,.71,.59),h)*(.62+t*.85);c=mix(c,c*vec3(1.03,.93,.87),step(.8,hb(i+9.)));
	c*=1.+.12*smoothstep(.07,.03,e);float hz=smoothstep(.52,.78,vb(w.xz*.45+5.));vec3 jo=mix(vec3(.40,.29,.20),texture(herbe,w.xz/3.).rgb*.75,hz);c=mix(jo,c,smoothstep(.008+.02*hz,.026+.035*hz,e+.02*hz*(vb(w.xz*14.)-.5)));
	c*=mix(.82,1.05,vb(w.xz*.4+3.));
	if(n.y>.5){float o=texture(ombre,(w.xz-vec2(-8.,-7.6))/vec2(17.2)).r;c*=mix(vec3(.34,.27,.30),vec3(1.),smoothstep(.15,.92,o));}
	ALBEDO=c;ROUGHNESS=1.;
}
