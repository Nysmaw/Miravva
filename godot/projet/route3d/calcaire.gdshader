shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D pierre:source_color,repeat_enable;
varying vec3 w;
void vertex(){w=VERTEX;}
void fragment(){
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 vec3 sun=mat3(VIEW_MATRIX)*normalize(vec3(-.57,.82,.34));
 float l=.74+.25*dot(n,sun);
 vec3 g=texture(pierre,vec2(w.x+.61*w.z,w.y+.26*w.z)*.41).rgb;
 float lits=.94+.06*sin(w.y*8.+sin(w.z*2.)+.6*sin(w.x*2.));
 ALBEDO=mix(COLOR.rgb,vec3(.99,.953,.92),.27)*(.75+g*.68)*l*lits;
}
