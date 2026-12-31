shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/commun.gdshaderinc"
void fragment(){
 vec2 p=UV;
 float x=p.x+.019*sin(2.8*p.y+p.x*4.)+.026*vb(p*2.);
 float meche=vb(vec2(x*6.,p.y*.9));
 float fin=vb(vec2(x*57.,p.y*2.7));
 float brin=vb(vec2(x*26.,p.y*1.6));
 float orge=.4*meche+.29*brin+.31*fin;
 vec3 ton=mix(vec3(.56,.347,.129),vec3(1.,.861,.527),smoothstep(.15,.83,orge));
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 float lumiere=.88+.12*dot(n,mat3(VIEW_MATRIX)*normalize(vec3(-.57,.82,.34)));
 ALBEDO=ton*lumiere*COLOR.r;
}
