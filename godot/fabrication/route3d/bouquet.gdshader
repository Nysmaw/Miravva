shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D feuille:source_color,filter_linear_mipmap,repeat_disable;
void vertex(){}
void fragment(){
 if(abs(dot(normalize(cross(dFdx(VERTEX),dFdy(VERTEX))),VIEW))<.13)discard;
 vec4 tex=texture(feuille,UV);
 if(tex.a<.39) discard;
 ALBEDO=tex.rgb*COLOR.rgb;
}
