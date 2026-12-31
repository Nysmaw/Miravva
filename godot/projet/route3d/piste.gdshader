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
 vec3 poids=abs(cross(dFdx(w),dFdy(w)));
 poids*=poids;
 poids/=max(1e-20,poids.x+poids.y+poids.z);
 vec3 a=texture(vert,w.xz*.46).rgb;
 vec3 b=texture(vert,mat2(vec2(.18,.435),vec2(-.435,.18))*w.xz).rgb;
 vec3 g=mix(a,b,smoothstep(.19,.82,climat.z*.65+m*.35))*poids.y;
 // Une projection auxiliaire suffit sur les talus, presque horizontale ailleurs.
 vec2 pente=vec2(w.x+w.z,w.y);
 g+=texture(vert,pente*.46).rgb*(poids.x+poids.z);
 g*=mix(vec3(.71,.93,1.25),vec3(1.19,1.055,.88),climat.z);
 vec3 t=texture(ocre,mat2(vec2(.26,.073),vec2(-.073,.26))*u).rgb;
 float depot=COLOR.r*smoothstep(.26,.65,m*.6+n*.4);
 vec3 lit=texture(humus,mat2(vec2(.36,.15),vec2(-.15,.36))*u).rgb;
 t=mix(t,lit,depot*.82)*mix(vec3(.96,1.045,1.04),vec3(.49,.50,.63),climat.x*(.52+.48*m));
 t*=mix(vec3(.97,.91,.93),vec3(1.07,1.04,1.0),climat.z);
 float orniere=abs(abs(UV.y+.066*(n-.5)+.144*(m-.5))-.809);
 g*=mix(vec3(1.),vec3(1.19,.97,.79),smoothstep(.59,.89,climat.z*.64+m*.36));
 t*=.87+.26*f;
 float sillon=(1.-smoothstep(.028,.128,orniere))*(.46+.47*m)*smoothstep(.23,.71,.56*climat.z+.44*m);
 t=t*vec3(1.02,1.04,1.06)*(.91+.12*f+.09*n-.24*sillon+.08*(1.-smoothstep(.06,.15,abs(orniere-.15))));
 float edge=UV.x+.96*(m-.5)+.6*(n-.5)+.34*(f-.5)+.42*(g.g-.5);
	edge=min(edge,length((p-vec2(-72.,-125.))*vec2(.79,1.))-5.1+.65*(m+n-1.));
 float plaques=smoothstep(.57,.79,m*.65+n*.23+f*.12)*(1.-smoothstep(.1,2.8,edge));
 float touffes=smoothstep(.57,.84,.52*m+.30*n+.18*f)*smoothstep(-1.6,-.46,edge);
 vec3 c=mix(t,g,max(touffes,smoothstep(-.53,.29,edge)*(1.-plaques)));
 float sortie=(1.-smoothstep(.0,3.8,-p.y))*(1.-smoothstep(1.45,2.,abs(p.x)));
 c=mix(c,mix(t*.66,g*.8,smoothstep(.52,.79,m*.45+n*.35+f*.2)),sortie);
 float shade=COLOR.r*mix(canopee(n,f,m),.84,.64*climat.y);
 c*=mix(vec3(1.03,1.01,.99),vec3(.32,.44,.74),shade);
 c+=vec3(.014,.007,.035)*shade;
 float talus=w.y+.53*(m-.5)+.31*(n-.5);
 vec3 berge=mix(t*.56,g*.74,smoothstep(-.77,.08,talus));
 c=mix(c,berge,(1.-smoothstep(-.33,.27,talus))*smoothstep(-93.,-78.,p.x));
 c=mix(c,vec3(1.,.823,.568)*(.91+.14*n),smoothstep(.0,.6,COLOR.g+.24*(m-.5)));
 if(COLOR.b>0.)c=mix(c,vec3(.86,.75,.615)*(.71+.17*f+.18*n)*ancrage(w)*(1.-.33*shade),smoothstep(.0,1.1,COLOR.b+.32*(m-.5)));
 float source=1.-COLOR.a;
 if(source>.0){
  float sec=smoothstep(.03,.72,source+.19*(n-.5));
  vec3 argile=mix(g*vec3(1.58,1.,.67),t*vec3(.86,.85,.85),smoothstep(.3,.84,source+.25*m));
  c=mix(c,argile,sec);
  c=mix(c,vec3(.78,.515,.295)+.12*(m-.5)+.07*(n-.5),smoothstep(.88,1.,source)*smoothstep(20.,57.,length(VERTEX)));
 }
 ALBEDO=c*ancrage(w);
}
