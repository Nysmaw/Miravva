shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://route3d/lumiere.gdshaderinc"
uniform float soir=0.;
float portee(vec2 q,float longueur,float largeur){
 float t=clamp(dot(q,vec2(.54,1.))/1.2916,0.,longueur);
 return 1.-smoothstep(largeur*.55,largeur,length(q-t*vec2(.54,1.)));
}
uniform sampler2D vert:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ocre:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D humus:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 w;
varying vec3 climat;
uniform sampler2D relief: filter_nearest,repeat_disable;
uniform sampler2D zones: filter_nearest,repeat_disable;
uniform sampler2D routes: filter_linear,repeat_disable;
uniform sampler2D ombres: filter_linear,repeat_disable;
uniform sampler2D portee_b:filter_linear_mipmap,repeat_disable;
uniform vec4 repere_b;
varying vec2 coord;
void vertex(){
 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec2 i=vec2(529.,528.)-w.xz*.5;
 w.y=texelFetch(relief,ivec2(round(i)),0).r;
 float zone=textureLod(zones,(i+.5)/vec2(801.,831.),0.).r;
 if(zone>.2 && zone<.6) w.y=min(w.y,5.87);
 VERTEX.y=w.y;
 coord=(i+.5)/vec2(801.,831.);
 
 float s=-w.z;
 float frais=1.-smoothstep(4.,15.,abs(s-90.-2.*sin(w.x*.14)));
 float tunnel=1.-smoothstep(2.5,6.1,abs(s-33.));
 climat=vec3(frais,tunnel*textureLod(ombres,coord,0.).r,.5+.28*sin(.67*w.x+.31*s)+.21*cos(.83*s-.35*w.x));}
void fragment(){
 vec2 p=w.xz;
 float dist=texture(routes,coord).r*12.;
 float shadeMap=texture(ombres,coord).r;
 float calcaire=smoothstep(18.,76.,p.x)*(1.-smoothstep(4.,20.,abs(p.y+159.46+24.*smoothstep(-7.5,68.,p.x))))*(1.-smoothstep(89.,105.,p.x));
 float detail=(1.-smoothstep(318.,343.,-p.y)) * smoothstep(-8.,1.,-p.y)*(1.-smoothstep(166.,193.,abs(p.x)));
 // Les Écluses reçoivent la même herbe peinte et la même route que le sud.
 detail=max(detail,1.-smoothstep(62.,86.,distance(p,vec2(284.,208.))));
 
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
 float depot=shadeMap*smoothstep(.26,.65,m*.6+n*.4);
 vec3 lit=texture(humus,mat2(vec2(.36,.15),vec2(-.15,.36))*u).rgb;
 t=mix(t,lit,depot*.82)*mix(vec3(.96,1.045,1.04),vec3(.49,.50,.63),climat.x*(.52+.48*m));
 t*=mix(vec3(.97,.91,.93),vec3(1.07,1.04,1.0),climat.z);
 float orniere=abs(abs(dist+.066*(n-.5)+.144*(m-.5))-.809);
 g*=mix(vec3(1.),vec3(1.19,.97,.79),smoothstep(.59,.89,climat.z*.64+m*.36));
 t*=.87+.26*f;
 float sillon=(1.-smoothstep(.028,.128,orniere))*(.46+.47*m)*smoothstep(.23,.71,.56*climat.z+.44*m);
 t=t*vec3(1.02,1.04,1.06)*(.91+.12*f+.09*n-.24*sillon+.08*(1.-smoothstep(.06,.15,abs(orniere-.15))));
 float edge=(dist-2.45)+.96*(m-.5)+.6*(n-.5)+.34*(f-.5)+.42*(g.g-.5);
	edge=min(edge,length((p-vec2(-137.,-125.))*vec2(.79,1.))-5.1+.65*(m+n-1.));
 edge=min(edge,max(abs(p.x+134.)-25.75,abs(p.y+298.)-19.85)+.22*(n-.5));
 float plaques=smoothstep(.57,.79,m*.65+n*.23+f*.12)*(1.-smoothstep(.1,2.8,edge));
 float touffes=smoothstep(.57,.84,.52*m+.30*n+.18*f)*smoothstep(-1.6,-.46,edge);
 vec3 c=mix(t,g,max(touffes,smoothstep(-.53,.29,edge)*(1.-plaques)));
 float sortie=(1.-smoothstep(.0,3.8,-p.y))*(1.-smoothstep(1.45,2.,abs(p.x)));
 c=mix(c,mix(t*.66,g*.8,smoothstep(.52,.79,m*.45+n*.35+f*.2)),sortie);
 float shade=shadeMap*mix(canopee(n,f,m),.84,.64*climat.y);
 c*=mix(vec3(1.03,1.01,.99),vec3(.32,.44,.74),shade);
 c+=vec3(.014,.007,.035)*shade;
 float talus=w.y+.53*(m-.5)+.31*(n-.5);
 vec3 berge=mix(t*.56,g*.74,smoothstep(-.77,.08,talus));
 c=mix(c,berge,(1.-smoothstep(-.33,.27,talus))*smoothstep(-93.,-78.,p.x));
 c=mix(c,vec3(1.,.823,.568)*(.91+.14*n),smoothstep(.0,.6,(1.-smoothstep(-.85,-.32,w.y))+.24*(m-.5)));
 if(calcaire>0.)c=mix(c,vec3(.86,.75,.615)*(.71+.17*f+.18*n)*ancrage(w)*(1.-.33*shade),smoothstep(.0,1.1,calcaire+.32*(m-.5)));
 float source=0.;
 if(source>.0){
  float sec=smoothstep(.03,.72,source+.19*(n-.5));
  vec3 argile=mix(g*vec3(1.58,1.,.67),t*vec3(.86,.85,.85),smoothstep(.3,.84,source+.25*m));
  c=mix(c,argile,sec);
  c=mix(c,vec3(.78,.515,.295)+.12*(m-.5)+.07*(n-.5),smoothstep(.88,1.,source)*smoothstep(20.,57.,length(VERTEX)));
 }
 vec3 simple=mix(vec3(.94,.80,.54),vec3(.32,.55,.24),smoothstep(-.8,-.12,w.y));
 simple=mix(simple,vec3(.49,.46,.43),smoothstep(.06,.32,1.-poids.y));
 simple=mix(simple,vec3(.93,.97,1.),smoothstep(42.,56.,w.y));
 simple=mix(simple,vec3(.96,.75,.49),1.-smoothstep(2.2,2.7,dist));
 vec3 base=mix(simple,c,detail);
 float zone=texture(zones,coord).r;
 if(zone>.65){
  float fond=1.-smoothstep(.0,5.,w.y);
  vec3 roche=vec3(.39,.34,.31)*(.76+.3*m+.13*f);
  base=mix(roche,vec3(.086,.076,.085)+.055*vb(p*.28+TIME*.021),fond);
 }else if(zone>.2)base=vec3(.67,.46,.24);
 if(soir>0.){
  base*=mix(vec3(1.),vec3(1.,.72,.59),soir);
  vec2 q=w.xz+vec2(134.,298.);
  if(max(abs(q.x),abs(q.y))<26.){
   float ombre=max(portee(q+vec2(4.55,-.32),5.,.53),portee(q+vec2(4.55,-1.68),4.6,.48));
   ombre=max(ombre,max(portee(w.xz-heros.xz,4.,.44),portee(w.xz-partenaire.xz,4.,.44)));
   ombre=max(ombre,portee(q+vec2(26.,20.),39.,3.2));
   ombre=max(ombre,smoothstep(-20.,-19.8,q.y)*(1.-smoothstep(-2.,-.8,q.y))*(1.-smoothstep(22.,23.,abs(q.x-.54*(q.y+20.))))*smoothstep(2.6,3.,abs(q.x-.54*(q.y+20.))));
   base*=mix(vec3(1.),vec3(.45,.51,.75),soir*ombre);
   base+=vec3(.48,.16,.022)*exp(-.59*length(q+vec2(7.,-1.)))*soir;
  }
 }
 vec2 decal_b=w.xz-repere_b.xy;
 if(max(abs(decal_b.x),abs(decal_b.y))<11. && repere_b.w!=0.){
  vec2 uv_b=vec2(dot(decal_b,repere_b.zw),dot(decal_b,vec2(-repere_b.w,repere_b.z)))*.05+.5;
  base*=mix(vec3(1.),vec3(.55,.63,.83),texture(portee_b,uv_b).r);
 }
 ALBEDO=base*ancrage(w);
}
