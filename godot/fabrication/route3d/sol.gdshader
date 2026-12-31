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
 vec3 t=texture(ocre,p*.303).rgb;
 float orniere=abs(abs(UV.y+.045*(n-.5)+.095*(m-.5))-.809);
 float sillon=(1.-smoothstep(.028,.128,orniere))*(.47+.48*m);
 t=t*vec3(1.09,1.14,1.21)*(.91+.12*f+.09*n-.18*sillon+.08*(1.-smoothstep(.06,.15,abs(orniere-.15))));
 float edge=UV.x+.7*(m-.5)+.46*(n-.5)+.32*(f-.5)+.3*(g.g-.5);
 vec3 c=mix(t,g,smoothstep(-.40,.26,edge));
 float shade=COLOR.r*(1.-smoothstep(.49,.72,n*.37+m*.47+f*.16));
 c*=mix(vec3(1.03,1.01,.99),vec3(.34,.40,.63),shade);
 c+=vec3(.028,.009,.08)*shade;
 c=mix(c,vec3(.99,.88,.66)*(.83+.12*n+.07*f),1.-smoothstep(-.62,mix(.32,-.32,smoothstep(-90.,-76.,p.x)),w.y+.15*n));
 c*=1.-min(.82,pied(p-fille)+pied(p-garcon))*vec3(.76,.70,.46);
 c=mix(c,vec3(1.,.823,.568)*(.91+.14*n),smoothstep(.0,.6,COLOR.g+.24*(m-.5)));
 ALBEDO=c;
}
