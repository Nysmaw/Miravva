shader_type spatial;
render_mode unshaded,cull_disabled;
#include "art/commun.gdshaderinc"
uniform sampler2D vert:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ocre:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec2 fille; uniform vec2 garcon;
varying vec3 w;
void vertex(){w=VERTEX;}
float pied(vec2 p){
 vec2 a=(p-vec2(.31,.09))*vec2(1.48,3.8);
 return .48*exp(-dot(a,a))+.45*exp(-22.*dot(p,p));}
void fragment(){
 vec2 p=w.xz;
 float n=vb(p*3.1),f=vb(p*12.),m=vb(p*.6);
 vec3 g=texture(vert,p*.28).rgb;
 g=mix(g,texture(vert,p*.109+vec2(.25)).rgb,.29)*vec3(1.08,1.04,.94);
 vec3 t=texture(ocre,abs(fract(p*.153+.035*m)-.5)*1.98+.005).rgb;
 t=mix(t,texture(ocre,abs(fract(p.yx*.264+.16*m)-.5)*1.98+.005).rgb,.38);
 t*=.86+.17*vb(p*28.);
 t=t*vec3(1.03,1.01,1.02)*(.90+.14*f+.09*n);
 float edge=UV.x+.7*(m-.5)+.46*(n-.5)+.32*(f-.5)+.3*(g.g-.5);
 vec3 c=mix(t,g,smoothstep(-.26,.19,edge));
 float shade=COLOR.r*(1.-smoothstep(.49,.72,n*.37+m*.47+f*.16));
 c*=mix(vec3(1.03,1.01,.99),vec3(.34,.40,.63),shade);
 c+=vec3(.028,.009,.08)*shade;
 c=mix(c,t*vec3(1.12,1.18,1.38),1.-smoothstep(-.69,-.32,w.y+.16*n));
 c*=1.-min(.82,pied(p-fille)+pied(p-garcon))*vec3(.76,.70,.46);
 ALBEDO=c;
}
