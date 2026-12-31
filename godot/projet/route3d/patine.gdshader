shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain:source_color,repeat_enable;
void fragment(){
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 vec3 sun=mat3(VIEW_MATRIX)*normalize(vec3(-.57,.82,.34));
 float l=.71+.29*dot(n,sun);
 vec3 g=texture(grain,UV).rgb;
 ALBEDO=COLOR.rgb*(.58+g*1.01)*l+vec3(.024,.022,.031);
}
