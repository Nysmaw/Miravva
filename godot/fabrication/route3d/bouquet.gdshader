shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D feuille:source_color,filter_linear_mipmap,repeat_disable;
uniform vec3 guide;
uniform vec3 ami;
bool devant(vec3 p,vec3 cible){
 if(p.z<=cible.z+.16 || cible.z>-.2)return false;
 vec2 delta=p.xy*(cible.z/p.z)-cible.xy;
 return dot(delta*vec2(1.45,.88),delta*vec2(1.45,.88))<1.;
}
void fragment(){
 if(abs(dot(normalize(cross(dFdx(VERTEX),dFdy(VERTEX))),VIEW))<.32)discard;
 vec4 tex=texture(feuille,UV);
 if(tex.a<.39 || devant(VERTEX,guide) || devant(VERTEX,ami)) discard;
 ALBEDO=tex.rgb*COLOR.rgb;
}
