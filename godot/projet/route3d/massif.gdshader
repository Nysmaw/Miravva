shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "vent.gdshaderinc"
global uniform vec3 heros;
global uniform vec3 partenaire;
vec2 ecart(vec2 v){return v*(1.-smoothstep(.38,1.26,length(v)))*.71;}
uniform sampler2D feuille:source_color,filter_linear_mipmap,repeat_disable;
uniform vec3 guide;
uniform vec3 ami;
varying float opacite;
// Même centre pour les deux faces de la plante entière. Fondu sur 55 cm.
float masque(vec3 p,vec3 cible) {
 float u=clamp(dot(p,cible)/max(.01,dot(cible,cible)),0.,1.);
 float ecart=length((p-u*cible)*vec3(1.,.72,1.));
 return (1.-smoothstep(.58,1.13,ecart))*smoothstep(-.35,.18,p.z-cible.z);
}
void vertex(){
 vec3 centre=(VIEW_MATRIX*vec4(UV2.x,COLOR.a*20.-2.,UV2.y,1.)).xyz;
 opacite=1.-max(masque(centre,guide),masque(centre,ami));
 VERTEX.xz+=(1.-UV.y)*(ecart(UV2-heros.xz)+ecart(UV2-partenaire.xz)+vec2(.09,.03)*souffle(UV2,TIME));
}
void fragment(){
 vec4 tex=texture(feuille,UV);
 ALBEDO=tex.rgb*COLOR.rgb;
 ALPHA=tex.a*opacite;
}
