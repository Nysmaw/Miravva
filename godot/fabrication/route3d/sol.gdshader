shader_type spatial;
render_mode unshaded,cull_disabled;
#include "lumiere.gdshaderinc"
uniform sampler2D vert:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ocre:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D humus:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 w;
varying vec3 climat;
void vertex(){w=VERTEX;
 float s=-w.z;
 float frais=1.-smoothstep(4.,15.,abs(s-90.-2.*sin(w.x*.14)));
 float tunnel=1.-smoothstep(2.5,6.1,abs(s-33.));
 climat=vec3(frais,tunnel*COLOR.r,.5+.28*sin(.67*w.x+.31*s)+.21*cos(.83*s-.35*w.x));}
void fragment(){
 vec2 p=w.xz;
 float n=vb(p*3.1),f=vb(p*12.),m=vb(p*.6);
 vec2 u=p+vec2(.27*m,.10*n)+vec2(.29,-.21)*climat.z;
 // Projections métriques sur les trois plans, indépendantes du bruit des ornières.
 vec3 poids=abs(normalize(cross(dFdx(w),dFdy(w))));
 poids*=poids;
 poids/=max(.001,poids.x+poids.y+poids.z);
 vec3 a=texture(vert,w.xz*.46).rgb;
 vec3 b=texture(vert,mat2(vec2(.18,.435),vec2(-.435,.18))*w.xz).rgb;
 vec3 g=mix(a,b,smoothstep(.19,.82,climat.z*.65+m*.35))*poids.y;
 g+=texture(vert,w.zy*.46).rgb*poids.x+texture(vert,w.xy*.46).rgb*poids.z;
 g*=mix(vec3(.71,.93,1.25),vec3(1.19,1.055,.88),climat.z);
 vec3 t=texture(ocre,mat2(vec2(.26,.073),vec2(-.073,.26))*u).rgb;
 float depot=COLOR.r*smoothstep(.26,.65,m*.6+n*.4);
 vec3 lit=texture(humus,mat2(vec2(.36,.15),vec2(-.15,.36))*u).rgb;
 t=mix(t,lit,depot*.82)*mix(vec3(.96,1.045,1.04),vec3(.49,.50,.63),climat.x*(.52+.48*m));
 t*=mix(vec3(.97,.91,.93),vec3(1.07,1.04,1.0),climat.z);
 float orniere=abs(abs(UV.y+.045*(n-.5)+.095*(m-.5))-.809);
 float sillon=(1.-smoothstep(.028,.128,orniere))*(.47+.48*m);
 t=t*vec3(1.02,1.04,1.06)*(.91+.12*f+.09*n-.24*sillon+.08*(1.-smoothstep(.06,.15,abs(orniere-.15))));
 float edge=UV.x+.96*(m-.5)+.6*(n-.5)+.34*(f-.5)+.42*(g.g-.5);
 float plaques=smoothstep(.64,.83,m*.65+n*.23+f*.12)*(1.-smoothstep(.1,2.8,edge));
 vec3 c=mix(t,g,smoothstep(-.44,.32,edge)*(1.-plaques));
 float sortie=(1.-smoothstep(.0,3.8,-p.y))*(1.-smoothstep(1.45,2.,abs(p.x)));
 c=mix(c,mix(t*.66,g*.8,smoothstep(.52,.79,m*.45+n*.35+f*.2)),sortie);
 float shade=COLOR.r*mix(canopee(n,f,m),.84,.64*climat.y);
 c*=mix(vec3(1.03,1.01,.99),vec3(.32,.44,.74),shade);
 c+=vec3(.014,.007,.035)*shade;
 c=mix(c,vec3(.99,.88,.66)*(.83+.12*n+.07*f),1.-smoothstep(-.62,mix(.32,-.32,smoothstep(-90.,-76.,p.x)),w.y+.15*n));
 c=mix(c,vec3(1.,.823,.568)*(.91+.14*n),smoothstep(.0,.6,COLOR.g+.24*(m-.5)));
 ALBEDO=c*ancrage(w);
}
