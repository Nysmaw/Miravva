#include "res://shaders/commun.gdshaderinc"
global uniform vec3 partenaire;
float ombre_pieds(vec2 p) {
 vec2 q=(p-vec2(.26,.08))*vec2(1.48,2.77);
 return .48*exp(-dot(q,q))+.53*exp(-14.*dot(p,p));
}
vec3 ancrage(vec3 p) {
 vec2 a=p.xz-heros.xz,b=p.xz-partenaire.xz;
 float ombre=min(.94,ombre_pieds(a)+ombre_pieds(b));
 return vec3(1.)-ombre*vec3(.87,.84,.64);
}
float canopee(float n,float f,float m) {
 return 1.-smoothstep(.48,.696,n*.38+m*.46+f*.16);
}
