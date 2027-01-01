shader_type spatial;
render_mode specular_disabled,cull_disabled;
#include "commun.gdshaderinc"
uniform vec4 corolle : source_color = vec4(0.);
varying vec3 c;varying float coeur;varying float clair;varying vec3 g;
void vertex(){
	vec3 o=MODEL_MATRIX[3].xyz;c=pow(COLOR.rgb,vec3(1.5));coeur=1.-COLOR.a;clair=smoothstep(.05,.10,max(COLOR.r-COLOR.g,0.))*smoothstep(.02,.09,length(VERTEX));g=MODEL_NORMAL_MATRIX*vec3(0,1,0);
	if(corolle.a > .5 && c.r > c.g){ c = mix(c,corolle.rgb*c.r,.84); }
	VERTEX.x+=.012*sin(TIME*1.7+o.x*3.+o.z*4.);VERTEX.y+=.01*sin(TIME*1.3+o.z*5.);
}
void fragment(){
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(g+vec3(0,.35,0)),0.)).xyz);vec3 k=mix(c,vec3(1.,.66,.10),step(.5,coeur));k=mix(k,k*1.3+vec3(.03,.015,.02),smoothstep(.2,.9,clair));ALBEDO=k;ROUGHNESS=1.;BACKLIGHT=vec3(.25,.2,.2);EMISSION=k*(.06+.14*clair);
}
